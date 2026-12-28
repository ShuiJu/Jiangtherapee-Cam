package com.prismraw.camera;

import java.io.IOException;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.BooleanSupplier;

import static com.prismraw.camera.CaptureLifecycle.*;
import static com.prismraw.camera.CaptureLifecycleTest.*;
import static com.prismraw.camera.RawTransferQueue.*;

public final class RawTransferQueueTest {
    private static final class Image implements AutoCloseable {
        final Lease<Image> lease = new Lease<>(this);
        final AtomicInteger closes = new AtomicInteger();
        volatile boolean borrowed;
        volatile Thread closer;

        @Override public void close() {
            check(!borrowed && closes.incrementAndGet() == 1, "close while borrowed or duplicate close");
            closer = Thread.currentThread();
        }

        void released() { check(closes.get() == 1 && !borrowed, "leaked image"); }
    }

    private static final class Blocked implements Sink<Image> {
        final Thread camera = Thread.currentThread();
        final CountDownLatch entered = new CountDownLatch(1), resume = new CountDownLatch(1);
        final AtomicInteger runs = new AtomicInteger();
        volatile boolean sawCancellation;

        @Override public void stage(Image image, long stamp, BooleanSupplier cancelled) throws Exception {
            check(Thread.currentThread() != camera && !cancelled.getAsBoolean(), "off-worker, live staging");
            runs.incrementAndGet();
            image.borrowed = true;
            entered.countDown();
            try {
                await(resume);
                sawCancellation = cancelled.getAsBoolean();
            } finally {
                image.borrowed = false;
            }
        }
    }

    private static void normal(boolean cancelPublish) throws Exception {
        Shot s = new Shot(1);
        Blocked sink = new Blocked();
        Image image = new Image(), duplicate = new Image(), stale = new Image();
        CountDownLatch drained = new CountDownLatch(1);
        try (RawTransferQueue<Image> q = new RawTransferQueue<>(s.tx, 1, 2, 0, sink)) {
            s.begin();
            check(q.offer(s.old, 42, stale.lease) == Admission.STALE, "old sequence");
            stale.released();
            check(stale.closer == sink.camera, "producer closes refused image");
            check(q.offer(s.id, 42, image.lease) == Admission.ACCEPTED, "offer");
            await(sink.entered);
            image.lease.close(); // a late clearPending can no longer release the transferred image
            check(q.offer(s.id, 42, image.lease) == Admission.DUPLICATE && image.closes.get() == 0,
                    "same lease cannot be handed off twice");
            check(q.offer(s.id, 42, duplicate.lease) == Admission.DUPLICATE, "duplicate timestamp");
            duplicate.released();
            s.tx.result(s.id, "84", 0, 42);
            check(!s.tx.complete(s.id) && s.ready.getCount() == 1, "still borrowed");
            sink.resume.countDown();
            await(s.ready);
            image.released();
            check(image.closer != sink.camera && s.tx.publishing(s.id), "writer released before ready");
            if (cancelPublish) {
                q.close();
                check(!s.tx.complete(s.id), "no publication after cancellation");
            } else check(s.tx.complete(s.id), "commit");
            q.whenDrained(drained::countDown);
            await(drained);
            s.ended(cancelPublish ? State.CANCELLED : State.COMPLETED);
            check(s.terminal.written == 1 && s.terminal.received == 1 && s.terminal.results == 1, "audit");
        } finally { sink.resume.countDown(); }
    }

    private static void blocked(State terminal) throws Exception {
        Shot s = new Shot(3);
        Blocked sink = new Blocked();
        Image active = new Image(), queued = new Image(), refused = new Image();
        CountDownLatch retired = new CountDownLatch(1);
        try (RawTransferQueue<Image> q = new RawTransferQueue<>(s.tx, 2, 5, 2, sink)) {
            s.begin();
            q.whenDrained(() -> {
                active.released();
                queued.released();
                check(!Thread.holdsLock(q) && !Thread.holdsLock(s.tx), "drain outside locks");
                retired.countDown();
            });
            check(q.offer(s.id, 1, active.lease) == Admission.ACCEPTED, "running");
            await(sink.entered);
            check(q.offer(s.id, 2, queued.lease) == Admission.ACCEPTED, "queued");
            if (terminal == State.FAILED) {
                check(q.offer(s.id, 3, refused.lease) == Admission.FULL, "active counts against capacity");
                check(s.terminal.failure == Failure.QUEUE_FULL, "backpressure diagnostic");
            } else {
                if (terminal == State.CANCELLED) q.close();
                if (terminal == State.TIMED_OUT) s.clock.expire();
                if (terminal == State.BUFFER_LOST) s.tx.bufferLost(s.id, s.target, null, 99);
                check(q.offer(s.id, 3, refused.lease) == Admission.CLOSED, "late delivery");
            }
            refused.released();
            queued.released();
            check(active.borrowed && active.closes.get() == 0 && retired.getCount() == 1,
                    "terminal never waits for or force-closes the writer");
            s.ended(terminal);
            sink.resume.countDown();
            await(retired);
            check(sink.sawCancellation && sink.runs.get() == 1 && s.ready.getCount() == 1
                    && s.terminal.written == 0 && s.notifications == 1, "late return cannot publish");
        } finally { sink.resume.countDown(); }
    }

    private static void failure() throws Exception {
        Shot s = new Shot(1);
        Image image = new Image();
        CountDownLatch retired = new CountDownLatch(1);
        try (RawTransferQueue<Image> q = new RawTransferQueue<>(s.tx, 1, 2, 0,
                (frame, stamp, cancelled) -> { throw new IOException("injected"); })) {
            s.begin();
            q.whenDrained(retired::countDown);
            check(q.offer(s.id, 20, image.lease) == Admission.ACCEPTED, "writer failure handoff");
            await(s.ended);
            await(retired);
            image.released();
            s.ended(State.FAILED);
            check(s.terminal.failure == Failure.WRITER && IOException.class.getName().equals(s.terminal.errorType),
                    "writer diagnostic");
        }
    }

    public static void main(String[] args) throws Exception {
        check(capacity(5, 5, 2) == 2 && capacity(1, 10, 0) == 1, "reader reserves");
        for (int held : new int[]{0, 2, Integer.MAX_VALUE}) {
            try {
                capacity(1, held == 0 ? 1 : 3, held);
                throw new AssertionError("overcommit");
            } catch (IllegalArgumentException expected) { /* no acquisition slot */ }
        }
        normal(false);
        normal(true);
        for (State state : new State[]{State.CANCELLED, State.TIMED_OUT, State.BUFFER_LOST, State.FAILED})
            blocked(state);
        failure();
        System.out.println("RawTransferQueueTest passed");
    }
}
