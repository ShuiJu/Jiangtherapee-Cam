package com.prismraw.camera;

import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CaptureRequest;
import android.hardware.camera2.CaptureResult;
import android.hardware.camera2.params.MeteringRectangle;

import java.util.List;

/** Per-lens Camera2 translation. Only preview requests carry Selection as their tag. */
final class Camera2PointAf {
    final PointAfController.Mode mode;
    final boolean trigger, canSetDistance;
    private final float maxDistance;

    Camera2PointAf(CameraCharacteristics camera) {
        Integer count = camera.get(CameraCharacteristics.CONTROL_MAX_REGIONS_AF);
        int[] modes = camera.get(CameraCharacteristics.CONTROL_AF_AVAILABLE_MODES);
        List<CaptureRequest.Key<?>> keys = camera.getAvailableCaptureRequestKeys();
        trigger = keys.contains(CaptureRequest.CONTROL_AF_TRIGGER);
        mode = PointAfController.chooseMode(count == null ? 0 : count,
                keys.contains(CaptureRequest.CONTROL_AF_REGIONS), keys.contains(CaptureRequest.CONTROL_AF_MODE),
                trigger, has(modes, CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE),
                has(modes, CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_VIDEO),
                has(modes, CaptureRequest.CONTROL_AF_MODE_AUTO));
        Float max = camera.get(CameraCharacteristics.LENS_INFO_MINIMUM_FOCUS_DISTANCE);
        maxDistance = max == null || !Float.isFinite(max) ? 0 : max;
        canSetDistance = maxDistance > 0 && has(modes, CaptureRequest.CONTROL_AF_MODE_OFF)
                && keys.contains(CaptureRequest.LENS_FOCUS_DISTANCE);
    }

    private static boolean has(int[] modes, int wanted) {
        if (modes != null) for (int mode : modes) if (mode == wanted) return true;
        return false;
    }

    private void region(CaptureRequest.Builder request, PointAfController.Selection tap) {
        if (mode != tap.mode || mode == PointAfController.Mode.OFF)
            throw new IllegalArgumentException("Point AF unavailable");
        PointAfController.Region r = tap.region;
        request.set(CaptureRequest.CONTROL_AF_MODE, mode == PointAfController.Mode.CONTINUOUS_PICTURE
                ? CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE
                : mode == PointAfController.Mode.CONTINUOUS_VIDEO
                ? CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_VIDEO : CaptureRequest.CONTROL_AF_MODE_AUTO);
        request.set(CaptureRequest.CONTROL_AF_REGIONS, new MeteringRectangle[]{
                new MeteringRectangle(r.left, r.top, r.size, r.size, MeteringRectangle.METERING_WEIGHT_MAX)});
        if (trigger) request.set(CaptureRequest.CONTROL_AF_TRIGGER, CaptureRequest.CONTROL_AF_TRIGGER_IDLE);
    }

    void preview(CaptureRequest.Builder repeating, PointAfController.Selection tap) {
        region(repeating, tap);
        repeating.setTag(tap);
    }

    // Call once after installing the region. AUTO needs START, AF-C must never receive START.
    CaptureRequest triggerOnce(CaptureRequest.Builder repeating, PointAfController.Selection tap) {
        preview(repeating, tap);
        if (!trigger) return null;
        try {
            repeating.set(CaptureRequest.CONTROL_AF_TRIGGER, tap.continuous()
                    ? CaptureRequest.CONTROL_AF_TRIGGER_CANCEL : CaptureRequest.CONTROL_AF_TRIGGER_START);
            return repeating.build();
        } finally {
            repeating.set(CaptureRequest.CONTROL_AF_TRIGGER, CaptureRequest.CONTROL_AF_TRIGGER_IDLE);
        }
    }

    boolean observe(PointAfController controller, Object owner, long generation,
                    CaptureRequest request, CaptureResult result) {
        Object tag = request.getTag();
        if (!(tag instanceof PointAfController.Selection)) return false;
        Integer action = request.get(CaptureRequest.CONTROL_AF_TRIGGER);
        if (action != null && action == CaptureRequest.CONTROL_AF_TRIGGER_CANCEL) return false;
        Integer af = result.get(CaptureResult.CONTROL_AF_STATE);
        PointAfController.Event event;
        switch (af == null ? -1 : af) {
            case CaptureResult.CONTROL_AF_STATE_PASSIVE_FOCUSED:
                event = PointAfController.Event.PASSIVE_FOCUSED; break;
            case CaptureResult.CONTROL_AF_STATE_PASSIVE_UNFOCUSED:
                event = PointAfController.Event.PASSIVE_UNFOCUSED; break;
            case CaptureResult.CONTROL_AF_STATE_FOCUSED_LOCKED:
                event = PointAfController.Event.FOCUSED_LOCKED; break;
            case CaptureResult.CONTROL_AF_STATE_NOT_FOCUSED_LOCKED:
                event = PointAfController.Event.NOT_FOCUSED_LOCKED; break;
            default: event = PointAfController.Event.SCANNING;
        }
        Integer lens = result.get(CaptureResult.LENS_STATE);
        Float distance = result.get(CaptureResult.LENS_FOCUS_DISTANCE);
        return controller.observe(owner, generation, (PointAfController.Selection) tag, result.getFrameNumber(),
                event, lens != null && lens == CaptureResult.LENS_STATE_MOVING,
                distance != null && distance <= maxDistance ? distance : null);
    }

    void still(CaptureRequest.Builder still, PointAfController.Capture capture) {
        if (capture == null) return;
        if (capture.fixedDiopters == null) {
            region(still, capture.selection);
            return;
        }
        if (!canSetDistance || capture.fixedDiopters > maxDistance)
            throw new IllegalArgumentException("Focus distance unavailable on this lens");
        still.set(CaptureRequest.CONTROL_AF_MODE, CaptureRequest.CONTROL_AF_MODE_OFF);
        still.set(CaptureRequest.LENS_FOCUS_DISTANCE, capture.fixedDiopters);
        if (trigger) still.set(CaptureRequest.CONTROL_AF_TRIGGER, CaptureRequest.CONTROL_AF_TRIGGER_IDLE);
    }
}
