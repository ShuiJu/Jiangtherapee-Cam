package com.prismraw.camera;

import java.util.concurrent.CountDownLatch;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.TimeUnit;

import static com.prismraw.camera.CaptureLifecycle.*;

public final class CaptureLifecycleTest {
    static void check(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }

    static void await(CountDownLatch latch) throws InterruptedException {
        check(latch.await(5, TimeUnit.SECONDS), "missing callback");
    }

    static final class Clock implements CaptureDeadline.Scheduler {
        volatile long now = Long.MAX_VALUE - 100; // cross nanoTime wrap during the shot
        long due;
        Runnable timer;
        volatile boolean cancelled;
        boolean unavailable;

        @Override public long nowNs() { return now; }
        @Override public Runnable schedule(Runnable expiry, long ns) {
            if (unavailable) throw new RejectedExecutionException();
            check(timer == null, "one timer");
            timer = expiry;
            due = now + ns;
            return () -> cancelled = true;
        }
        void expire() { now = due; timer.run(); }
    }

    static final class Shot implements Listener {
        final Object session = new Object(), target = new String("raw"), second = new Object();
        final CaptureIdentity id = token(7, 8, session, "84", 9, 10, 11);
        final CaptureIdentity old = token(7, 8, session, "84", 9, 9, 11);
        final Clock clock = new Clock();
        final CaptureLifecycle tx;
        final CountDownLatch ready = new CountDownLatch(1), ended = new CountDownLatch(1);
        volatile Outcome terminal;
        int notifications;

        Shot(int frames) {
            tx = new CaptureLifecycle(id, new CaptureDeadline(5_000_000, frames, 0, 1, 0),
                    clock, this, target, second);
        }
        void begin() { check(tx.start() && tx.capture(id), "begin capture"); }
        @Override public void ready(CaptureIdentity current) {
            check(!Thread.holdsLock(tx) && id.sameShot(current) && ready.getCount() == 1, "ready once outside lock");
            ready.countDown();
        }
        @Override public void terminal(Outcome outcome) {
            check(!Thread.holdsLock(tx) && ++notifications == 1, "one terminal signal outside lock");
            terminal = outcome;
            ended.countDown();
        }
        void ended(State state) {
            check(terminal != null && terminal.state == state && notifications == 1 && tx.outcome() == terminal,
                    "terminal " + state);
            check(clock.cancelled || clock.unavailable, "watchdog cancelled");
            check(!tx.complete(id) && !tx.fail(id, Failure.CAPTURE, null) && !tx.cancel()
                    && !tx.result(id, "84", 0, 1) && !tx.bufferLost(id, target, null, 77)
                    && !tx.probe(id, new Object()) && !tx.written(1), "ignore late events");
            if (clock.timer != null) clock.expire();
            check(notifications == 1, "late watchdog");
        }
    }

    private static CaptureIdentity token(int gen, int open, Object session, String lens, long rev, long seq, int version) {
        return new CaptureIdentity(gen, open, session, lens, rev, seq, version);
    }

    private static void identity() {
        Shot s = new Shot(1);
        s.begin();
        CaptureIdentity id = s.id;
        check(id.current(7, 8, 8, s.session, "84", 9) && !id.current(7, 9, 8, s.session, "84", 9)
                && !id.current(7, 8, 7, s.session, "84", 9), "pending open invalidates old callback");
        for (CaptureIdentity other : new CaptureIdentity[] {
                token(6, 8, s.session, "84", 9, 10, 11), token(7, 6, s.session, "84", 9, 10, 11),
                token(7, 8, new Object(), "84", 9, 10, 11), token(7, 8, s.session, "0", 9, 10, 11),
                token(7, 8, s.session, "84", 7, 10, 11), s.old}) {
            check(!id.acceptsObservation(other) && !s.tx.result(other, "84", 0, 100)
                    && !s.tx.bufferLost(other, s.target, null, 1)
                    && !s.tx.fail(other, Failure.CAPTURE, null), "reject stale route or shot");
        }
        CaptureIdentity tap = token(7, 8, s.session, "84", 9, 10, 12);
        check(!id.acceptsObservation(tap) && id.sameShot(tap) && id.acceptsObservation(id), "UI version");
        check(!s.tx.result(id, "0", 0, 100) && !s.tx.result(id, null, 0, 100), "physical result");
        check(s.tx.cancel(), "invalidate before replacing session");
        s.ended(State.CANCELLED);
    }

    private static void callbackOrder() {
        for (boolean imageFirst : new boolean[]{false, true}) {
            Shot s = new Shot(2);
            CaptureLifecycle tx = s.tx;
            check(!tx.capture(s.id) && tx.start() && !tx.start(), "arm once");
            Object first = new Object(), next = new Object();
            check(tx.probe(s.id, first) && tx.probe(s.id, next)
                    && !tx.bufferLost(s.id, s.target, first, 5), "probe ownership");
            check(tx.capture(s.id) && !tx.probe(s.id, first)
                    && !tx.bufferLost(s.id, s.target, next, 6), "final request supersedes probe");
            for (int step = 0; step < 2; step++) {
                if ((step == 0) == imageFirst) {
                    check(tx.reserve(s.id, 200) && tx.written(200) && !tx.written(200)
                            && tx.reserve(s.id, 100) && tx.written(100), "out-of-order images");
                } else {
                    check(tx.result(s.id, "84", 0, 100) && !tx.result(s.id, "84", 0, 100)
                            && tx.result(s.id, "84", 1, 200), "result index protection");
                }
                if (step == 0) check(s.ready.getCount() == 1 && !tx.complete(s.id), "premature publish");
            }
            check(s.ready.getCount() == 0 && tx.publishing(s.id) && !tx.complete(s.old)
                    && tx.complete(s.id), "publish exactly once");
            s.ended(State.COMPLETED);
        }
        Shot mismatch = new Shot(1);
        mismatch.begin();
        mismatch.tx.reserve(mismatch.id, 11);
        check(!mismatch.tx.result(mismatch.id, "84", 0, 12), "mismatched image and result");
        mismatch.ended(State.FAILED);
        check(mismatch.terminal.failure == Failure.TIMESTAMP_MISMATCH, "timestamp diagnostic");
    }

    private static void loss() {
        for (boolean resultFirst : new boolean[]{true, false}) {
            Shot s = new Shot(1);
            s.begin();
            if (resultFirst) s.tx.result(s.id, "84", 0, 3);
            check(!s.tx.bufferLost(s.id, new String("raw"), null, 2), "target reference identity");
            check(s.tx.bufferLost(s.id, resultFirst ? s.target : s.second, null, 3), "loss is immediate");
            s.ended(State.BUFFER_LOST);
            check(s.terminal.lostFrame == 3 && s.terminal.elapsedMs == 0
                    && s.terminal.results == (resultFirst ? 1 : 0), "loss diagnostic");
        }
        Shot s = new Shot(1);
        Object plan = new Object();
        check(s.tx.start() && s.tx.probe(s.id, plan) && s.tx.bufferLost(s.id, s.target, plan, 42),
                "lost probe");
        s.ended(State.BUFFER_LOST);
    }

    private static void deadlines() throws InterruptedException {
        long slow=30_000_000_000L;
        check(CaptureDeadline.acquisitionMs(62_500_000)==20_000 &&
                CaptureDeadline.acquisitionMs(slow)==70_000 &&
                CaptureDeadline.acquisitionMs(12*slow)>360_000,"single and burst acquisition watchdogs");
        check(new CaptureDeadline(slow,12,0,0,42_000).totalMs>402_000,
                "all exposures and the preceding long probe fit before publication");
        CaptureDeadline small = new CaptureDeadline(1, 1, 0, 0, 0);
        CaptureDeadline burst = new CaptureDeadline(2_000_000_001L, 19, 200_000_000, 8193, 500);
        check(small.totalMs == 10_351 && burst.totalMs == 10_500 + 19 * (2001 + 200 + 252),
                "round up shutter, readout, bytes, probes and count");
        CaptureDeadline max = new CaptureDeadline(Long.MAX_VALUE, 100, Long.MAX_VALUE, Long.MAX_VALUE, Long.MAX_VALUE);
        check(max.totalMs == CaptureDeadline.MAX_MS && max.readoutMs == 5000 && max.writeMs == 15000,
                "saturate safely");
        Shot s = new Shot(1);
        s.begin();
        Thread watchdog = new Thread(s.clock::expire);
        watchdog.start();
        await(s.ended); // camera owner does not run a callback or pump a worker queue
        watchdog.join();
        s.ended(State.TIMED_OUT);
        check(s.terminal.elapsedMs == s.terminal.budgetMs, "monotonic wrap");
        Shot late = new Shot(1);
        late.begin();
        late.clock.now = late.clock.due;
        check(!late.tx.result(late.id, "84", 0, 2), "deadline before timer dispatch");
        late.ended(State.TIMED_OUT);
        Shot rejected = new Shot(1);
        rejected.clock.unavailable = true;
        check(!rejected.tx.start(), "reject unprotected shot");
        rejected.ended(State.FAILED);
        check(rejected.terminal.failure == Failure.WATCHDOG_UNAVAILABLE, "timer diagnostic");
    }

    public static void main(String[] args) throws Exception {
        identity();
        callbackOrder();
        loss();
        deadlines();
        System.out.println("CaptureLifecycleTest passed");
    }
}
