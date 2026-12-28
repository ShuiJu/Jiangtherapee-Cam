package com.prismraw.camera;

import java.io.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;
import static com.prismraw.camera.BoundedWait.*;
import static java.util.concurrent.TimeUnit.SECONDS;

public final class BoundedWaitTest {
    interface Action { void run() throws Exception; }

    static void timeout(Stage stage, Action test) throws Exception {
        try { test.run(); throw new AssertionError("Missing timeout " + stage); }
        catch (IOException expected) { assert expected.getMessage().contains(stage.name()); }
    }

    private static void deadlines() throws Exception {
        AtomicLong clock = new AtomicLong(Long.MAX_VALUE - 10);
        Deadline d = new Deadline(Stage.DECODE, clock::get);
        for (int i = 0; i < 6; ++i) {
            clock.addAndGet(SECONDS.toNanos(29));
            d.advanced();
        }
        assert d.remaining() == SECONDS.toNanos(6);
        clock.addAndGet(SECONDS.toNanos(6));
        timeout(Stage.DECODE, d::advanced);
        CompletableFuture<Integer> pending = new CompletableFuture<>();
        timeout(Stage.DECODE, () -> d.get(pending));
        assert pending.isCancelled();

        Deadline idle = new Deadline(Stage.DECODE, clock::get);
        CompletionService<Integer> completed = new ExecutorCompletionService<>(Runnable::run);
        completed.submit(() -> 7);
        clock.addAndGet(SECONDS.toNanos(20));
        assert idle.take(completed) == 7;
        assert idle.remaining() == SECONDS.toNanos(30);
        clock.addAndGet(SECONDS.toNanos(30));
        timeout(Stage.DECODE, () -> idle.take(completed));

        CompletableFuture<Integer> warm = new CompletableFuture<>();
        Thread.currentThread().interrupt();
        try { new Deadline(Stage.WARM).get(warm); throw new AssertionError(); }
        catch (InterruptedException expected) { assert Thread.interrupted() && warm.isCancelled(); }
    }

    private static void backend() throws Exception {
        ExecutorService lane = Executors.newSingleThreadExecutor(r -> daemon("test-backend", r));
        CountDownLatch started = new CountDownLatch(1), release = new CountDownLatch(1);
        AtomicInteger closed = new AtomicInteger();
        AtomicBoolean cancelled = new AtomicBoolean();
        Thread waiter = daemon("test-waiter", () -> {
            try {
                open(lane, () -> {
                    started.countDown();
                    for (;;) {
                        try { release.await(); break; }
                        catch (InterruptedException ignored) {} // simulate an uninterruptible driver
                    }
                    return (AutoCloseable) closed::incrementAndGet;
                }, new Deadline(Stage.BACKEND));
            } catch (InterruptedException expected) {
                cancelled.set(Thread.currentThread().isInterrupted());
            } catch (Exception unexpected) { throw new AssertionError(unexpected); }
        });
        try {
            waiter.start();
            assert started.await(2, SECONDS);
            waiter.interrupt();
            waiter.join(2000);
            assert !waiter.isAlive() && cancelled.get() && closed.get() == 0;
            release.countDown();
            AutoCloseable owned = open(lane, () -> closed::incrementAndGet, new Deadline(Stage.BACKEND));
            assert closed.get() == 1; // only the abandoned result
            owned.close();
            assert closed.get() == 2;
            try {
                open(lane, () -> { throw new IOException("backend refused"); }, new Deadline(Stage.BACKEND));
                throw new AssertionError();
            } catch (IOException expected) { assert expected.getMessage().equals("backend refused"); }
        } finally { release.countDown(); cancel(lane); }
    }

    private static void retirement() throws Exception {
        Readers readers = new Readers();
        AtomicInteger closed = new AtomicInteger();
        try {
            readers.use(() -> {
                assert !readers.seal();
                readers.retire(closed::incrementAndGet);
                assert closed.get() == 0;
                throw new IOException("decode");
            });
        } catch (IOException expected) { assert expected.getMessage().equals("decode"); }
        assert closed.get() == 1 && readers.seal();
        try { readers.use(() -> 1); throw new AssertionError(); }
        catch (CancellationException expected) {}
    }

    // Refuse graceful exit. The timed waits exercise the actual escalation path.
    static class Child extends Process {
        final CountDownLatch killed = new CountDownLatch(1);
        volatile boolean terminated;
        public InputStream getInputStream() { return new ByteArrayInputStream(new byte[0]); }
        public InputStream getErrorStream() { return new ByteArrayInputStream(new byte[0]); }
        public OutputStream getOutputStream() { return new ByteArrayOutputStream(); }
        public int waitFor() { throw new AssertionError("Unbounded process wait"); }
        public boolean waitFor(long t, TimeUnit unit) throws InterruptedException {
            return killed.await(t, unit);
        }
        public int exitValue() {
            if (killed.getCount() != 0) throw new IllegalThreadStateException();
            return 17;
        }
        public void destroy() { terminated = true; }
        public Process destroyForcibly() { killed.countDown(); return this; }
    }

    private static void processes() throws Exception {
        Child done = new Child();
        done.killed.countDown();
        assert dng(done) == 17 && !done.terminated;
        Child stalled = new Child();
        AtomicLong clock = new AtomicLong();
        Deadline deadline = new Deadline(Stage.ALIGNMENT, clock::get);
        clock.set(Stage.ALIGNMENT.limit - 1);
        timeout(Stage.ALIGNMENT, () -> process(stalled, deadline));
        assert stalled.terminated && !stalled.isAlive();
        Child interrupted = new Child();
        Thread.currentThread().interrupt();
        try { alignment(interrupted); throw new AssertionError(); }
        catch (InterruptedException expected) { assert Thread.interrupted() && !interrupted.isAlive(); }
    }

    public static void main(String[] args) throws Exception {
        deadlines();
        backend();
        retirement();
        processes();
        System.out.println("BoundedWaitTest passed");
    }
}
