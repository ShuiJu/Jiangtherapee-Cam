package com.prismraw.camera;

public final class CaptureExposurePlanTest {
    private static void check(boolean condition, String reason) {
        if (!condition) throw new AssertionError(reason);
    }

    public static void main(String[] args) {
        check(AutoExposure.baseIso(50, 800) == 50 && AutoExposure.baseIso(100, null) == 0
                && AutoExposure.baseIso(100, 80) == 0, "analog metadata required");
        AutoExposure target = new AutoExposure(125, 200);
        CaptureExposurePlan plan = CaptureExposurePlan.plan(target, true, 10, 1000, 50, 3200, 800);
        check(plan.requested.iso == 50 && plan.requested.shutterNs == 500, "preserve exposure at ISO floor");
        check(plan.accepts(490L, 50) && !plan.accepts(500L, 51) && !plan.accepts(500L, null)
                && !plan.accepts(null, 50), "verify returned ISO and exposure");
        AutoExposure measured = new AutoExposure(490, 50);
        check(plan.matchesProbe(490L, 50, measured) && !plan.matchesProbe(500L, 50, measured)
                && !plan.matchesProbe(490L, 51, measured), "burst must reproduce measured probe");
        check(CaptureExposurePlan.plan(target, true, 10, 400, 50, 3200, 800).requested.shutterNs == 400,
                "clamp compensated shutter at the sensor limit");
        check(CaptureExposurePlan.plan(target, false, 10, 1000, 50, 3200, null).requested == target,
                "ordinary capture requires no analog metadata");
        try {
            CaptureExposurePlan.plan(target, true, 10, 1000, 50, 3200, null);
            throw new AssertionError("silently ignored unsupported ISO lock");
        } catch (IllegalArgumentException expected) { }
        System.out.println("CaptureExposurePlanTest passed");
    }
}
