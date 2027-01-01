package com.prismraw.camera;

import java.io.Closeable;
import java.io.IOException;
import java.io.InputStream;
import java.util.concurrent.*;
import java.util.function.LongSupplier;

/** Blocking helpers for processing threads only. All timing uses monotonic elapsed time. */
final class BoundedWait {
    enum Stage {
        HTP_COMPILE(240, 240), WARM(90, 90), BACKEND(120, 120), DECODE(180, 30), ALIGNMENT(120, 120),
        DNG(180, 180), JTL_START(120, 60), JTL_COMMAND(600, 90), EXIT(2, 2);
        final long limit, idle;
        Stage(int seconds, int idleSeconds) {
            limit = TimeUnit.SECONDS.toNanos(seconds);
            idle = TimeUnit.SECONDS.toNanos(idleSeconds);
        }
    }

    static final class Deadline {
        final Stage stage;
        private final LongSupplier clock;
        private final long start;
        private long progress;

        Deadline(Stage stage) { this(stage, System::nanoTime); }
        Deadline(Stage stage, LongSupplier clock) {
            this.stage = stage;
            this.clock = clock;
            start = progress = clock.getAsLong();
        }

        long remaining() throws IOException { return remaining(clock.getAsLong()); }

        private long remaining(long now) throws IOException {
            long left = Math.min(stage.limit - (now - start), stage.idle - (now - progress));
            if (left <= 0) throw timeout();
            return left;
        }

        void advanced() throws IOException {
            long now = clock.getAsLong();
            remaining(now);
            progress = now;
        }

        IOException timeout() { return new IOException("Timeout: " + stage.name()); }

        <T> T get(Future<T> task) throws IOException, InterruptedException, ExecutionException {
            try {
                if (Thread.currentThread().isInterrupted()) throw new InterruptedException();
                T result = task.get(remaining(), TimeUnit.NANOSECONDS);
                remaining();
                return result;
            } catch (TimeoutException timeout) {
                task.cancel(true);
                throw timeout();
            } catch (IOException | InterruptedException error) {
                task.cancel(true);
                if (error instanceof InterruptedException) Thread.currentThread().interrupt();
                throw error;
            }
        }

        <T> T take(CompletionService<T> tasks) throws IOException, InterruptedException, ExecutionException {
            try {
                Future<T> done = tasks.poll(remaining(), TimeUnit.NANOSECONDS);
                if (done == null) throw timeout();
                T result = get(done);
                advanced();
                return result;
            } catch (InterruptedException error) {
                Thread.currentThread().interrupt();
                throw error;
            }
        }
    }

    static ThreadPoolExecutor lane(String name) {
        return new ThreadPoolExecutor(0,1,30,TimeUnit.SECONDS,new ArrayBlockingQueue<>(1),
                r -> daemon(name,r),new ThreadPoolExecutor.AbortPolicy());
    }

    static Thread daemon(String name, Runnable task) {
        Thread thread = new Thread(task, name);
        thread.setDaemon(true);
        return thread;
    }

    // Native backend creation can ignore interruption. Transfer ownership only if
    // the original waiter receives the resource. Close an abandoned late result.
    static <T extends AutoCloseable> T open(ExecutorService executor, Callable<T> create,
                                            Deadline deadline) throws Exception {
        deadline.remaining();
        if (Thread.currentThread().isInterrupted()) throw new InterruptedException();
        CompletableFuture<T> value = new CompletableFuture<>();
        Future<?> worker = executor.submit(() -> {
            try {
                T resource = create.call();
                if (!value.complete(resource)) resource.close();
            } catch (Throwable error) { value.completeExceptionally(error); }
        });
        try {
            return deadline.get(value);
        } catch (IOException | InterruptedException error) {
            worker.cancel(true);
            // Completion could have won just as the wait expired.
            if (!value.isCancelled() && !value.isCompletedExceptionally()) {
                T resource = value.getNow(null);
                if (resource != null) daemon("JCam-late-close", () -> {
                    try { resource.close(); } catch (Exception ignored) {}
                }).start();
            }
            throw error;
        } catch (ExecutionException error) {
            Throwable cause = error.getCause();
            if (cause instanceof Exception) throw (Exception) cause;
            if (cause instanceof Error) throw (Error) cause;
            throw error;
        }
    }

    // Never delete a decoder's working files while it still has a native read in flight.
    static final class Readers {
        private int active;
        private boolean sealed;
        private Runnable retirement;

        synchronized void checkOpen() {
            if (sealed || Thread.currentThread().isInterrupted()) throw new CancellationException();
        }

        <T> T use(Callable<T> action) throws Exception {
            synchronized (this) {
                checkOpen();
                active++;
            }
            try { return action.call(); }
            finally {
                Runnable release;
                synchronized (this) {
                    release = --active == 0 ? retirement : null;
                    if (release != null) retirement = null;
                }
                if (release != null) release.run();
            }
        }

        synchronized boolean seal() { sealed = true; return active == 0; }

        void retire(Runnable release) {
            synchronized (this) {
                sealed = true;
                if (active != 0) {
                    retirement = release;
                    return;
                }
            }
            release.run();
        }
    }

    static void cancel(ExecutorService workers) {
        workers.shutdownNow();
        try { workers.awaitTermination(2, TimeUnit.SECONDS); }
        catch (InterruptedException interrupted) { Thread.currentThread().interrupt(); }
    }

    static int alignment(Process child) throws IOException, InterruptedException {
        return process(child, new Deadline(Stage.ALIGNMENT));
    }

    static int dng(Process child) throws IOException, InterruptedException {
        return process(child, new Deadline(Stage.DNG));
    }

    // JsrSfProcessor.engine merges stderr into the job log. Drain any residual pipes
    // too, so an alternate launcher cannot wedge a verbose one-shot worker.
    static int process(Process child, Deadline deadline) throws IOException, InterruptedException {
        try {
            drain(child.getInputStream());
            drain(child.getErrorStream());
            daemon("JCam-stdin-close", () -> close(child.getOutputStream())).start();
            return exit(child, deadline);
        } finally { stop(child); }
    }

    static int exit(Process child, Deadline deadline) throws IOException, InterruptedException {
        try {
            if (Thread.currentThread().isInterrupted()) throw new InterruptedException();
            if (!child.waitFor(deadline.remaining(), TimeUnit.NANOSECONDS)) throw deadline.timeout();
            deadline.remaining();
            return child.exitValue();
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
            throw interrupted;
        }
    }

    static void drain(InputStream pipe) {
        daemon("JCam-pipe", () -> {
            try (InputStream input = pipe) {
                byte[] discard = new byte[8192];
                while (input.read(discard) != -1) { /* drain until exit */ }
            } catch (IOException ignored) {}
        }).start();
    }

    private static void close(Closeable stream) {
        try { stream.close(); } catch (IOException ignored) {}
    }

    static void stop(Process child) {
        if (child == null) return;
        boolean interrupted = Thread.interrupted();
        try {
            if (child.isAlive()) {
                // Some Process implementations also close pipes inside destroy().
                // A writer blocked in flush must not prevent the forced kill.
                daemon("JCam-terminate", child::destroy).start();
                try { child.waitFor(250, TimeUnit.MILLISECONDS); }
                catch (InterruptedException e) { interrupted = true; }
                if (child.isAlive()) {
                    daemon("JCam-kill", child::destroyForcibly).start();
                    try { child.waitFor(1, TimeUnit.SECONDS); }
                    catch (InterruptedException e) { interrupted = true; }
                }
            }
        } finally {
            // Process stream implementations can synchronize close with a blocked pipe read.
            daemon("JCam-pipe-close", () -> {
                close(child.getOutputStream());
                close(child.getInputStream());
                close(child.getErrorStream());
            }).start();
            if (interrupted) Thread.currentThread().interrupt();
        }
    }
}
