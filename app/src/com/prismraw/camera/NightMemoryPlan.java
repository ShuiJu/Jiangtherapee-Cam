package com.prismraw.camera;

/** All terms are bytes. Keep the model shape independent of the number of input slots. */
final class NightMemoryPlan {
    enum Mode { DOUBLE, SINGLE, REFUSE }
    static final int SIDE = 328, FRAMES = 20;
    static final int OUTPUT = SIDE * SIDE * 12 * Float.BYTES, INPUT = OUTPUT * FRAMES;
    static final long SINGLE = INPUT + OUTPUT, DOUBLE = SINGLE + INPUT;
    static final long SCRATCH = 5L * 376 * (380 + 376) * 4 * Float.BYTES;
    static final long WORKSPACE = SCRATCH + 2L * 512 * 512 * 3 * Float.BYTES;
    static final long ARENA = SINGLE; // reserve one internal interpreter input/output pair
    final long singlePeak, doublePeak, available;
    final Mode mode;

    NightMemoryPlan(int w, int h, int compact, long available, boolean bitmapLive, long reusable) {
        if (w < 16 || h < 16 || w > 16384 || h > 16384 || ((w | h) & 1) != 0
                || (long) w * h > 64_000_000 || compact < 0 || compact > FRAMES || available < 0
                || (reusable != 0 && reusable != SINGLE && reusable != DOUBLE))
            throw new IllegalArgumentException("Night memory geometry");
        this.available = available;
        long n = (long) w * h;
        long motion = 20 + 8L * FRAMES * ((w + 15) / 16) * ((h + 15) / 16);
        long fixed = mapped(n, compact) + motion + WORKSPACE + ARENA + (bitmapLive ? 4 : 8) * n;
        singlePeak = CaptureBudget.peak(fixed + Math.max(0, SINGLE - reusable));
        doublePeak = doublePeak(fixed, reusable);
        mode = available >= doublePeak ? Mode.DOUBLE : available >= singlePeak ? Mode.SINGLE : Mode.REFUSE;
    }

    static long mapped(long sites, int compact) { return sites * (4L * FRAMES - 2L * compact); }
    static long doublePeak(long fixed, long reusable) {
        return CaptureBudget.peak(Math.addExact(fixed, DOUBLE - reusable));
    }
}
