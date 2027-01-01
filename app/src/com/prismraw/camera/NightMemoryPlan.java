package com.prismraw.camera;

/** All terms are bytes. Keep the model shape independent of the number of input slots. */
final class NightMemoryPlan {
    enum Mode { DOUBLE, SINGLE, REFUSE }
    static final int SIDE = 328, CPU_SIDE = 168, FRAMES = 20, LANES = 5;
    static final int OUTPUT = SIDE * SIDE * 12 * Float.BYTES, INPUT = OUTPUT * FRAMES;
    static final long SINGLE = INPUT + OUTPUT, DOUBLE = SINGLE + INPUT;
    static final long SCRATCH = 5L * 376 * (380 + 376) * 4 * Float.BYTES;
    static final long WORKSPACE = SCRATCH + 2L * 512 * 512 * 3 * Float.BYTES;
    // XNNPACK on SM8450 allocated ~2.45 GiB at 328². At 168² allow
    // 672 MiB plus the common peak margin. Direct tensors below are charged
    // at the larger HTP size, so reserve only the difference here.
    static final long CPU_ARENA = 672L << 20;
    static final long ARENA = Math.max(SINGLE, CPU_ARENA + (FRAMES+1L)*output(CPU_SIDE) - SINGLE);
    static int output(int side) { return side * side * 12 * Float.BYTES; }
    final long singlePeak, doublePeak, available;
    final Mode mode;

    NightMemoryPlan(int w, int h, int compact, long available, boolean bitmapLive, long reusable) {
        this(w,h,compact,available,bitmapLive,reusable,false);
    }

    NightMemoryPlan(int w, int h, int compact, long available, boolean bitmapLive, long reusable,
                    boolean interpreterLive) {
        if (w < 16 || h < 16 || w > 16384 || h > 16384 || ((w | h) & 1) != 0
                || (long) w * h > 64_000_000 || compact < 0 || compact > FRAMES || available < 0
                || (reusable != 0 && reusable != SINGLE && reusable != DOUBLE))
            throw new IllegalArgumentException("Night memory geometry");
        this.available = available;
        long n = (long) w * h;
        long motion = 20 + 8L * FRAMES * ((w + 15) / 16) * ((h + 15) / 16);
        long fixed = mapped(n, compact) + motion + WORKSPACE + (interpreterLive ? SINGLE : ARENA)
                + (bitmapLive ? 4 : 8) * n;
        singlePeak = CaptureBudget.peak(fixed + Math.max(0, SINGLE - reusable));
        doublePeak = doublePeak(fixed, reusable);
        mode = available >= doublePeak ? Mode.DOUBLE : available >= singlePeak ? Mode.SINGLE : Mode.REFUSE;
    }

    static long mapped(long sites, int compact) {
        // Each pack lane holds at most one map. Budget the heaviest possible group.
        return sites * (2L * LANES + 2L * Math.min(LANES, FRAMES - compact));
    }
    static long doublePeak(long fixed, long reusable) {
        return CaptureBudget.peak(Math.addExact(fixed, DOUBLE - reusable));
    }
}
