package com.prismraw.camera;

/** All clock readings are elapsedRealtimeNanos. Durations and offsets are ns. */
final class FlashTiming {
    static final long MARGIN = 1_000_000L; // Reserve 1 ms at each optical edge.
    final long send, latest;
    final boolean usable;

    FlashTiming(long start, long exposure, long skew, long latency) {
        send = start + (exposure + skew) / 2 - latency;
        // Never deliberately catch up by firing at the end of a long exposure.
        latest = Math.min(start + exposure - latency - MARGIN, send + MARGIN);
        usable = start > 0 && skew >= 0 && latency >= 0 && exposure > skew + 2*MARGIN
                && send > start && send < latest;
    }

    boolean canSchedule(long now) { return usable && now <= send; }
    boolean canSubmit(long now) { return usable && now >= send && now <= latest; }
}
