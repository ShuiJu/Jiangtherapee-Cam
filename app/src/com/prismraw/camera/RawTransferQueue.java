package com.prismraw.camera;

import java.util.Objects;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;
import java.util.function.BooleanSupplier;

import static com.prismraw.camera.CaptureLifecycle.Failure;

/** One shot, one storage thread. Admission includes the active write. */
final class RawTransferQueue<T extends AutoCloseable> implements AutoCloseable {
    enum Admission { ACCEPTED, STALE, DUPLICATE, CLOSED, FULL, UNAVAILABLE }

    interface Sink<T> {
        // Borrow only until return. Stage privately, never close or publish the image here.
        void stage(T image, long timestampNs, BooleanSupplier cancelled) throws Exception;
    }

    /** The producer, scanner or pending slot can surrender this handle only once. */
    static final class Lease<T extends AutoCloseable> implements AutoCloseable {
        private final AtomicReference<T> owned;

        Lease(T image) { owned = new AtomicReference<>(Objects.requireNonNull(image)); }
        private T take() { return owned.getAndSet(null); }

        @Override public void close() throws Exception {
            T image = take();
            if (image != null) image.close();
        }
    }

    // Reserve one acquisition for explicit backpressure, plus other simultaneous owners
    // (preview, scanner, retained best, timestamp pairing, etc.). One image/reader per entry.
    static int capacity(int requested, int maxImages, int otherOwners) {
        if (requested < 1 || maxImages < 1 || otherOwners < 0)
            throw new IllegalArgumentException("Invalid reader capacity");
        long free = (long) maxImages - otherOwners - 1;
        if (free < 1) throw new IllegalArgumentException("Insufficient reader slots");
        return (int) Math.min(requested, free);
    }

    private final CaptureLifecycle shot;
    private final Sink<T> sink;
    private final int capacity;
    private final ThreadPoolExecutor writer;
    private int inFlight, offering;
    private boolean closed, registered;
    private Runnable drained;

    RawTransferQueue(CaptureLifecycle shot, int requested, int maxImages, int otherOwners, Sink<T> sink) {
        this.shot = Objects.requireNonNull(shot);
        this.sink = Objects.requireNonNull(sink);
        capacity = capacity(Math.min(requested, 100), maxImages, otherOwners);
        writer = new ThreadPoolExecutor(1, 1, 0, TimeUnit.MILLISECONDS, new ArrayBlockingQueue<>(capacity),
                r -> new Thread(r, "JCam-RAW-writer"), new ThreadPoolExecutor.AbortPolicy());
        shot.attachWriter(this::stop);
    }

    /** Consumes the lease on every return. Refusals close on the producer side. */
    Admission offer(CaptureIdentity who, long timestampNs, Lease<T> lease) {
        Objects.requireNonNull(lease);
        synchronized (this) { offering++; }
        T image = lease.take();
        boolean slot = false, handedOff = false;
        try {
            if (image == null) return Admission.DUPLICATE;
            if (!shot.id.sameShot(who)) return Admission.STALE;
            if (!shot.reserve(who, timestampNs)) {
                if (shot.outcome() != null) return Admission.CLOSED;
                return shot.state() == CaptureLifecycle.State.WRITING ? Admission.DUPLICATE : Admission.STALE;
            }
            synchronized (this) {
                if (closed) return Admission.CLOSED;
                if (inFlight < capacity) {
                    inFlight++;
                    slot = true;
                }
            }
            if (!slot) {
                shot.fail(who, Failure.QUEUE_FULL, null);
                return Admission.FULL;
            }
            try {
                writer.execute(new Transfer(image, timestampNs));
                handedOff = true;
                return Admission.ACCEPTED;
            } catch (RejectedExecutionException | OutOfMemoryError unavailable) {
                if (shot.outcome() != null) return Admission.CLOSED;
                shot.fail(who, Failure.WRITER_UNAVAILABLE, unavailable);
                return Admission.UNAVAILABLE;
            }
        } finally {
            try {
                if (!handedOff && image != null) release(image, who);
            } finally {
                returned(true, slot && !handedOff);
            }
        }
    }

    private boolean release(T image, CaptureIdentity who) {
        try {
            image.close();
            return true;
        } catch (Exception | OutOfMemoryError error) {
            shot.fail(who, Failure.RELEASE, error);
            return false;
        }
    }

    private final class Transfer implements Runnable {
        final T image;
        final long timestampNs;

        Transfer(T image, long timestampNs) {
            this.image = image;
            this.timestampNs = timestampNs;
        }

        @Override public void run() {
            boolean staged = false;
            try {
                if (shot.writing()) {
                    sink.stage(image, timestampNs, () -> !shot.writing());
                    staged = true;
                }
            } catch (Exception | OutOfMemoryError error) {
                shot.fail(shot.id, Failure.WRITER, error);
            } finally {
                try {
                    if (release(image, shot.id) && staged) shot.written(timestampNs);
                } finally {
                    returned(false, true);
                }
            }
        }
    }

    // The terminal transition has already closed the writing gate. Polling removes only
    // unstarted tasks, whose run() can now only release. A running sink keeps its lease.
    private void stop() {
        synchronized (this) { closed = true; }
        writer.shutdown();
        Runnable pending;
        while ((pending = writer.getQueue().poll()) != null) pending.run();
        returned(false, false);
    }

    @Override public void close() { shot.cancel(); }

    // One retirement hook. It may run on the producer, watchdog or writer thread.
    void whenDrained(Runnable release) {
        synchronized (this) {
            if (registered) throw new IllegalStateException("Already retiring reader");
            drained = Objects.requireNonNull(release);
            registered = true;
        }
        returned(false, false);
    }

    private void returned(boolean producer, boolean slot) {
        Runnable hook = null;
        synchronized (this) {
            if (producer) offering--;
            if (slot) inFlight--;
            if (closed && offering == 0 && inFlight == 0) {
                hook = drained;
                drained = null;
            }
        }
        if (hook != null) hook.run();
    }
}
