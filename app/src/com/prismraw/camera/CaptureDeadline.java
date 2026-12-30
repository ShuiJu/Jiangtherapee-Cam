package com.prismraw.camera;

import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.ScheduledThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

/** A single monotonic budget across probes, submission, transfer and publication. */
final class CaptureDeadline {
    static final long MAX_MS = 3_600_000;
    final int frames;
    final long exposureMs, readoutMs, writeMs, probeMs, totalMs;

    CaptureDeadline(long exposureNs, int frames, long readoutNs, long bytesPerFrame, long probeBudgetMs) {
        if (frames < 1 || frames > 100 || exposureNs <= 0 || readoutNs < 0
                || bytesPerFrame < 0 || probeBudgetMs < 0)
            throw new IllegalArgumentException("Invalid capture workload");
        this.frames = frames;
        // Clamp each term before multiplication, including malformed Long.MAX_VALUE hints.
        exposureMs = Math.min(MAX_MS, ceil(exposureNs, 1_000_000));
        readoutMs = Math.min(5_000, Math.max(100, ceil(readoutNs, 1_000_000)));
        writeMs = Math.min(15_000, 250 + ceil(bytesPerFrame, 8192));
        probeMs = Math.min(MAX_MS, probeBudgetMs);
        totalMs = Math.min(MAX_MS, 10_000 + probeMs + frames * (exposureMs + readoutMs + writeMs));
    }

    private static long ceil(long n, long d) { return n / d + (n % d == 0 ? 0 : 1); }

    // The camera watchdog ends at image/result pairing, before asynchronous publication.
    // Keep the existing short-shot floor and the burst path's readout margin.
    static long acquisitionMs(long totalExposureNs) {
        return Math.min(MAX_MS, Math.max(20_000L, 10_000L + 2 * ceil(totalExposureNs, 1_000_000L)));
    }

    interface Scheduler {
        long nowNs();
        Runnable schedule(Runnable expiry, long delayNs); // returns a non-blocking cancellation
    }

    /** Share per engine. Keep alive until all transactions have terminated. */
    static final class Watchdog implements Scheduler, AutoCloseable {
        private final ScheduledThreadPoolExecutor timer = new ScheduledThreadPoolExecutor(1,
                r -> new Thread(r, "JCam-capture-watchdog"));

        Watchdog() {
            timer.setRemoveOnCancelPolicy(true);
            timer.setExecuteExistingDelayedTasksAfterShutdownPolicy(false);
        }

        @Override public long nowNs() { return System.nanoTime(); }

        @Override public Runnable schedule(Runnable expiry, long delayNs) {
            ScheduledFuture<?> task = timer.schedule(expiry, delayNs, TimeUnit.NANOSECONDS);
            return () -> task.cancel(false);
        }

        @Override public void close() { timer.shutdown(); }
    }
}
