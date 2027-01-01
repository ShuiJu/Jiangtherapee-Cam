package com.prismraw.camera;

import static com.prismraw.camera.NightMemoryPlan.*;

public final class NightMemoryPlanTest {
    private static NightMemoryPlan plan(long available, int compact, boolean live, long cached) {
        return new NightMemoryPlan(4000, 3000, compact, available, live, cached);
    }

    private static void invalid(int w, int h, int compact, long available, long cached) {
        try {
            new NightMemoryPlan(w, h, compact, available, false, cached);
            throw new AssertionError("Invalid Night memory plan accepted");
        } catch (IllegalArgumentException expected) {}
    }

    private static long peak(long working) { return working + (working + 7) / 8 + (64L << 20); }

    public static void main(String[] args) {
        assert OUTPUT == 328 * 328 * 12 * 4 && INPUT == 20 * OUTPUT;
        assert SINGLE == INPUT + OUTPUT && DOUBLE == SINGLE + INPUT;
        assert SCRATCH == 22_740_480 && WORKSPACE == SCRATCH + 6_291_456;
        long n = 12_000_000;
        long fixed = 20 * n + 20 + 160L * 250 * 188 + WORKSPACE + ARENA + 8 * n;
        long one = peak(fixed + SINGLE), two = peak(fixed + DOUBLE);
        NightMemoryPlan p = plan(two, 0, false, 0);
        assert p.singlePeak == one && p.doublePeak == two && p.mode == Mode.DOUBLE;
        assert plan(two - 1, 0, false, 0).mode == Mode.SINGLE;
        assert plan(one, 0, false, 0).mode == Mode.SINGLE;
        assert plan(one - 1, 0, false, 0).mode == Mode.REFUSE;
        // One FP32 reference, 19 compact helpers, and one live ARGB bitmap.
        long remaining = fixed - 8 * n - 4 * n;
        assert mapped(n, 19) == 12 * n && mapped(n, 20) == 10 * n;
        assert mapped(n, 15) == 20 * n && mapped(n, 16) == 18 * n;
        assert ARENA + SINGLE >= CPU_ARENA + 21L * output(CPU_SIDE);
        assert new NightMemoryPlan(4000,3000,19,Long.MAX_VALUE,true,0,true).singlePeak
                == peak(remaining - ARENA + 2 * SINGLE);
        p = plan(peak(remaining), 19, true, SINGLE);
        assert p.mode == Mode.SINGLE && p.singlePeak == peak(remaining);
        assert p.doublePeak == peak(remaining + INPUT);
        p = plan(peak(remaining), 19, true, DOUBLE);
        assert p.mode == Mode.DOUBLE && p.singlePeak == p.doublePeak;
        assert plan(p.singlePeak - 1, 19, true, DOUBLE).mode == Mode.REFUSE;
        assert new NightMemoryPlan(8000, 8000, 0, Long.MAX_VALUE, false, 0).singlePeak > 1L << 31;
        assert new NightMemoryPlan(16, 16384, 0, 0, true, 0).mode == Mode.REFUSE;
        invalid(14, 16, 0, 0, 0);
        invalid(64, 65, 0, 0, 0);
        invalid(16386, 16, 0, 0, 0);
        invalid(8000, 8002, 0, 0, 0);
        invalid(64, 64, -1, 0, 0);
        invalid(64, 64, 21, 0, 0);
        invalid(64, 64, 0, -1, 0);
        invalid(64, 64, 0, 0, INPUT);
        System.out.println("NightMemoryPlanTest passed");
    }
}
