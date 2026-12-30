package com.prismraw.camera;

import android.content.SharedPreferences;
import android.graphics.ImageFormat;
import android.graphics.Rect;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CaptureRequest;
import android.hardware.camera2.CaptureResult;
import android.hardware.camera2.params.BlackLevelPattern;
import android.media.Image;
import android.os.Build;
import android.os.Handler;
import android.util.Log;
import android.util.Range;
import android.util.Size;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/** Boundary between the camera worker and the Android-independent metering transaction. */
final class Camera2Metering {
    static ExposureMetering.Options.Store preferences(SharedPreferences prefs) {
        return new ExposureMetering.Options.Store() {
            @Override public Map<String, ?> read() { return prefs.getAll(); }
            @Override public void write(String key, String mode, String lockKey, boolean locked) {
                prefs.edit().putString(key, mode).putBoolean(lockKey, locked).apply();
            }
        };
    }

    static MeteredCapture.Worker worker(Handler handler) {
        return new MeteredCapture.Worker() {
            @Override public boolean post(Runnable task) { return handler.post(task); }
            @Override public boolean postDelayed(Runnable task, long ms) { return handler.postDelayed(task, ms); }
            @Override public void remove(Runnable task) { handler.removeCallbacks(task); }
        };
    }

    static MeteredCapture.Limits limits(CameraCharacteristics camera, long shutterLimitNs) {
        Range<Long> times = camera.get(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE);
        Range<Integer> iso = camera.get(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        int[] capabilities = camera.get(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES);
        boolean manual = false;
        if (capabilities != null) for (int capability : capabilities)
            if (capability == CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES_MANUAL_SENSOR) manual = true;
        List<CaptureRequest.Key<?>> keys = camera.getAvailableCaptureRequestKeys();
        if (!manual || times == null || iso == null || shutterLimitNs < times.getLower()
                || !keys.contains(CaptureRequest.CONTROL_AE_MODE)
                || !keys.contains(CaptureRequest.SENSOR_EXPOSURE_TIME)
                || !keys.contains(CaptureRequest.SENSOR_SENSITIVITY))
            throw new IllegalArgumentException("Manual sensor exposure unavailable");
        return new MeteredCapture.Limits(times.getLower(), Math.min(shutterLimitNs, times.getUpper()),
                iso.getLower(), iso.getUpper(), camera.get(CameraCharacteristics.SENSOR_MAX_ANALOG_SENSITIVITY));
    }

    static long acquisitionMs(CameraEngine e) {
        return CaptureDeadline.acquisitionMs(e.manual ? e.exposure : 0);
    }

    static long burstMs(List<CaptureRequest> requests) {
        long total=0;
        for (CaptureRequest r:requests) {
            Long time=r.get(CaptureRequest.SENSOR_EXPOSURE_TIME);
            Long frame=r.get(CaptureRequest.SENSOR_FRAME_DURATION);
            total+=Math.max(time==null ? 0 : time,frame==null ? 0 : frame);
        }
        return CaptureDeadline.acquisitionMs(total);
    }

    static void frameDuration(CaptureRequest.Builder still,long time) {
        Long frame=still.get(CaptureRequest.SENSOR_FRAME_DURATION);
        if (frame!=null && frame<time) still.set(CaptureRequest.SENSOR_FRAME_DURATION,time);
    }

    // Apply to a fresh still request after normal template setup. An existing explicit
    // frame duration must accommodate the shutter. Preview AE remains untouched.
    static void applyExposure(CaptureRequest.Builder still, CaptureExposurePlan plan) {
        still.set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_OFF);
        still.set(CaptureRequest.SENSOR_EXPOSURE_TIME, plan.requested.shutterNs);
        still.set(CaptureRequest.SENSOR_SENSITIVITY, plan.requested.iso);
        frameDuration(still,plan.requested.shutterNs);
    }

    static void requireResult(MeteredCapture.Outcome outcome, CaptureResult result) {
        Long time = result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
        Integer iso = result.get(CaptureResult.SENSOR_SENSITIVITY);
        try {
            outcome.requireResult(time, iso);
        } catch (IllegalArgumentException invalid) {
            AutoExposure requested = outcome.plan == null ? null : outcome.plan.requested;
            AutoExposure measured = outcome.diagnostics.best == null
                    ? null : outcome.diagnostics.best.actual;
            Log.e("JCamExposure", "RESULT_VERIFY failed requestedNs="
                    + (requested == null ? null : requested.shutterNs)
                    + " requestedIso=" + (requested == null ? null : requested.iso)
                    + " probeNs=" + (measured == null ? null : measured.shutterNs)
                    + " probeIso=" + (measured == null ? null : measured.iso)
                    + " returnedNs=" + time + " returnedIso=" + iso
                    + " lockedIso=" + (outcome.plan == null ? null : outcome.plan.lockedIso)
                    + " reason=" + invalid.getMessage(), invalid);
            throw invalid;
        }
    }

    static final class RawFrame extends MeteredCapture.Frame {
        final Image image;
        final CaptureResult result;

        private RawFrame(Image image, CaptureResult result, Image.Plane plane, RawLayout layout) {
            super(layout, plane.getBuffer(), image.getTimestamp(), result.get(CaptureResult.SENSOR_TIMESTAMP),
                    result.get(CaptureResult.SENSOR_EXPOSURE_TIME), result.get(CaptureResult.SENSOR_SENSITIVITY));
            this.image = image;
            this.result = result;
        }

        @Override public void close() { image.close(); }
    }

    // Takes ownership of image even if metadata cannot be mapped. Use the active
    // physical sensor's characteristics and result, never a different logical owner.
    static void deliver(MeteredCapture capture, CaptureExposurePlan token, Image image,
                        CameraCharacteristics camera, CaptureResult result) {
        RawFrame frame;
        try {
            Image.Plane[] planes = image.getPlanes();
            if (planes.length != 1) throw new IOException("Expected one RAW plane");
            RawLayout.Cfa sensor=sensorCfa(camera);
            RawLayout layout = layout(image, planes[0], camera, result,sensor);
            frame = new RawFrame(image, result, planes[0], layout);
            if (capture.spatial && layout.format==RawLayout.Format.RAW_SENSOR)
                frame.black=black(camera,result,sensor,layout.white);
        } catch (IOException | RuntimeException invalid) {
            image.close();
            capture.probeFailed(token, MeteredCapture.Failure.INVALID_RAW);
            return;
        }
        capture.deliver(token, frame);
    }

    // Both Camera2 black vectors use the sensor's 2x2 row order, even for an active-only plane.
    static RawClipping.Black black(CameraCharacteristics camera,CaptureResult result,
                                          RawLayout.Cfa sensor,int white) {
        try {
            RawClipping.Black dynamic=RawClipping.Black.from(sensor,white,
                    result.get(CaptureResult.SENSOR_DYNAMIC_BLACK_LEVEL),true);
            if (dynamic!=null) return dynamic;
        } catch (RuntimeException missing) { /* Optional metadata must not fail the probe. */ }
        try {
            BlackLevelPattern pattern=camera.get(CameraCharacteristics.SENSOR_BLACK_LEVEL_PATTERN);
            if (pattern==null) return null;
            float[] values=new float[4];
            for (int i=0;i<4;i++) values[i]=pattern.getOffsetForIndex(i&1,i>>1);
            return RawClipping.Black.from(sensor,white,values,false);
        } catch (RuntimeException missing) { return null; }
    }

    static RawLayout.Cfa sensorCfa(CameraCharacteristics camera) throws IOException {
        Integer pattern=camera.get(CameraCharacteristics.SENSOR_INFO_COLOR_FILTER_ARRANGEMENT);
        if (pattern==null) throw new IOException("Missing sensor CFA");
        switch (pattern) {
            case CameraCharacteristics.SENSOR_INFO_COLOR_FILTER_ARRANGEMENT_RGGB: return RawLayout.Cfa.RGGB;
            case CameraCharacteristics.SENSOR_INFO_COLOR_FILTER_ARRANGEMENT_GRBG: return RawLayout.Cfa.GRBG;
            case CameraCharacteristics.SENSOR_INFO_COLOR_FILTER_ARRANGEMENT_GBRG: return RawLayout.Cfa.GBRG;
            case CameraCharacteristics.SENSOR_INFO_COLOR_FILTER_ARRANGEMENT_BGGR: return RawLayout.Cfa.BGGR;
            default: throw new IOException("Unsupported sensor CFA");
        }
    }

    static RawLayout layout(Image image, Image.Plane plane, CameraCharacteristics camera,
                                    CaptureResult result, RawLayout.Cfa cfa) throws IOException {
        if (Build.VERSION.SDK_INT >= 31) {
            Integer mode = result.get(CaptureResult.SENSOR_PIXEL_MODE);
            if (mode != null && mode != CaptureResult.SENSOR_PIXEL_MODE_DEFAULT)
                throw new IOException("Unsupported sensor pixel mode");
        }
        RawLayout.Format format;
        switch (image.getFormat()) {
            case ImageFormat.RAW_SENSOR: format = RawLayout.Format.RAW_SENSOR; break;
            case ImageFormat.RAW10: format = RawLayout.Format.RAW10; break;
            case ImageFormat.RAW12: format = RawLayout.Format.RAW12; break;
            default: throw new IOException("Unsupported RAW format");
        }
        Size sensor = camera.get(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE);
        Rect active = camera.get(CameraCharacteristics.SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE);
        if (sensor == null || active == null) throw new IOException("Missing sensor geometry");
        RawLayout raw = RawLayout.sensorPlane(format, cfa, image.getWidth(), image.getHeight(),
                plane.getRowStride(), plane.getPixelStride(), sensor.getWidth(), sensor.getHeight(),
                active.left, active.top, active.right, active.bottom,
                result.get(CaptureResult.SENSOR_DYNAMIC_WHITE_LEVEL),
                camera.get(CameraCharacteristics.SENSOR_INFO_WHITE_LEVEL));
        if (!image.getCropRect().contains(raw.left, raw.top, raw.right, raw.bottom))
            throw new IOException("RAW crop excludes active photosites");
        return raw;
    }
}
