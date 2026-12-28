package com.prismraw.camera;

import static com.prismraw.camera.PointAfController.*;
import static com.prismraw.camera.PointAfController.Event.*;
import static com.prismraw.camera.PointAfController.Mode.*;
import static com.prismraw.camera.PointAfController.State.*;

public final class PointAfControllerTest {
    private static void check(boolean value, String reason) {
        if (!value) throw new AssertionError(reason);
    }

    public static void main(String[] args) {
        check(chooseMode(1, true, true, false, true, true, true) == CONTINUOUS_PICTURE,
                "continuous picture does not require an AF trigger");
        check(chooseMode(1, true, true, true, false, true, true) == CONTINUOUS_VIDEO, "video fallback");
        check(chooseMode(1, true, true, true, false, false, true) == AUTO, "AUTO fallback");
        check(chooseMode(1, true, true, false, false, false, true) == OFF
                && chooseMode(0, true, true, true, true, true, true) == OFF
                && chooseMode(1, false, true, true, true, true, true) == OFF, "missing capabilities");

        Region point = Region.fromTap(100, 50, 1100, 850, 1, 0, 2);
        check(point.left == 1040 && point.top == 170 && point.size == 60, "letterbox crop and edge clamp");
        PointAfController af = new PointAfController();
        Object owner = new Object();
        Selection tap = af.select(owner, 8, point, CONTINUOUS_PICTURE, 100);
        check(!af.observe(owner, 7, tap, 105, PASSIVE_FOCUSED, false, 3f)
                && !af.observe(new Object(), 8, tap, 105, PASSIVE_FOCUSED, false, 3f)
                && !af.observe(owner, 8, tap, 99, PASSIVE_FOCUSED, false, 3f), "stale owner/generation/frame");
        af.observe(owner, 8, tap, 100, PASSIVE_FOCUSED, true, 3f);
        check(af.state() == SEARCHING, "moving lens cannot settle");
        try {
            af.snapshot(true);
            throw new AssertionError("captured during scanning");
        } catch (IllegalStateException expected) { }
        af.observe(owner, 8, tap, 101, PASSIVE_FOCUSED, false, 2.25f);
        Capture frozen = af.snapshot(true);
        check(af.state() == FOCUSED && frozen.fixedDiopters == 2.25f
                && af.snapshot(false).fixedDiopters == null, "capture-only distance");
        check(!af.observe(owner, 8, tap, 101, SCANNING, true, null), "duplicate frame");
        af.observe(owner, 8, tap, 102, SCANNING, true, 4f);
        check(af.timeout(tap) && af.state() == UNFOCUSED && af.snapshot(true).fixedDiopters == null,
                "timeout releases capture wait and drops stale distance");
        af.observe(owner, 8, tap, 103, PASSIVE_FOCUSED, false, 0f);
        check(af.selection() == tap && af.snapshot(true).fixedDiopters == 0f && frozen.fixedDiopters == 2.25f,
                "AF-C keeps tracking through infinity without changing the shot");

        Selection next = af.select(owner, 8, point, AUTO, 104);
        check(!af.timeout(tap) && !af.observe(owner, 8, tap, 107, PASSIVE_FOCUSED, false, 9f),
                "old tap in the same session");
        af.observe(owner, 8, next, 104, PASSIVE_FOCUSED, false, 1f);
        check(af.state() == SEARCHING, "AUTO requires locked result");
        af.observe(owner, 8, next, 105, FOCUSED_LOCKED, false, 1f);
        check(af.state() == FOCUSED && af.snapshot(true).fixedDiopters == null,
                "retain one-shot hardware lock");
        af.clear();
        check(af.state() == IDLE && af.snapshot(true) == null
                && !af.observe(owner, 8, next, 108, FOCUSED_LOCKED, false, 8f), "cleared session");
        System.out.println("PointAfControllerTest passed");
    }
}
