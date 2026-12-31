package com.prismraw.camera;

import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.hardware.display.DisplayManager;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.Choreographer;
import android.view.Display;
import android.view.View;
import android.view.Window;
import android.view.WindowManager;
import java.lang.ref.WeakReference;
import java.util.Locale;
import java.util.WeakHashMap;

/**
 * Foreground-only Fighter-Jet HUD dual-axis level & vertical-singularity circular bullseye overlay.
 * Automatically registers gravity/accelerometer sensors only while resumed and enabled.
 */
final class HudLevel implements SensorEventListener {
    static final String PREF_ENABLED = "hudLevel";
    private static final String LOG_TAG = "Phase10";
    private static final long METRIC_LOG_PERIOD_NS = 2_000_000_000L;

    private static final int COLOR_WHITE = 0xEEF3F4EF;
    private static final int COLOR_LADDER = 0xB8F3F4EF;
    private static final int COLOR_LOCK = 0xFF4CE68A;
    private static final int COLOR_LOCK_FILL = 0x2C4CE68A;
    private static final int COLOR_CASING = 0x8E000000;
    private static final int COLOR_RING_SUBTLE = 0x7AFFFFFF;

    private static final WeakHashMap<Context, HudLevel> INSTANCES = new WeakHashMap<>();

    private final Context context;
    private final SensorManager sensorManager;
    private final Sensor sensor;
    private final boolean filteredSensor;
    private final DisplayManager displayManager;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final LevelMath.State state = new LevelMath.State();
    private final Paint strokePaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint casingPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint fillPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint textPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path waterlinePath = new Path();
    private final DisplayManager.DisplayListener displayListener = new DisplayManager.DisplayListener() {
        @Override
        public void onDisplayAdded(int displayId) {
            // The view remains on its original display. A later resume resolves it again.
        }

        @Override
        public void onDisplayRemoved(int displayId) {
            if (displayId == trackedDisplayId) refreshDisplayState();
        }

        @Override
        public void onDisplayChanged(int displayId) {
            if (!resumed || !enabled) return;
            Display current = resolveDisplay();
            if (current == null || current.getDisplayId() != displayId) return;
            float oldHz = activeDisplayHz;
            if (!refreshDisplayState()) return;
            applyPreferredWindowMode();
            if (Math.abs(activeDisplayHz - oldHz) >= 0.25f) registerSensorForDisplay();
        }
    };
    private final Choreographer.FrameCallback frameCallback = new Choreographer.FrameCallback() {
        @Override
        public void doFrame(long frameTimeNanos) {
            frameScheduled = false;
            View grid = gridRef != null ? gridRef.get() : null;
            if (!resumed || !enabled || !registered || grid == null || sampleNs == 0L) return;
            // Gravity samples and VSYNC drift in and out of phase. Integrate toward the
            // latest sample on the display clock, including one short gap between samples.
            if (frameTimeNanos - sampleNs > requestedSensorIntervalUs * 2000L) return;
            float dt = lastFrameNs == 0L ? 0f : (frameTimeNanos - lastFrameNs) * 1e-9f;
            lastFrameNs = frameTimeNanos;
            if (state.update(ax, ay, az, dt, filteredSensor)) grid.invalidate();
            scheduleVsyncInvalidate();
        }
    };

    private WeakReference<View> gridRef;
    private WeakReference<View> buttonRef;
    private Window window;
    private Display trackedDisplay;
    private int trackedDisplayId = Display.INVALID_DISPLAY;
    private int activeDisplayModeId;
    private int activeDisplayWidth;
    private int activeDisplayHeight;
    private float activeDisplayHz;
    private boolean displayListening;
    private boolean windowModeOverridden;
    private int savedPreferredModeId = -1;
    private int selectedPreferredModeId = -1;
    private boolean enabled;
    private boolean resumed;
    private boolean registered;
    private boolean frameScheduled;
    private int requestedSensorIntervalUs;
    private long sampleNs, lastFrameNs;
    private float ax, ay, az;

    private long metricWindowStartNs;
    private long metricLastLogNs;
    private int sensorCallbackCount;
    private long sensorFirstTimestampNs;
    private long sensorLastTimestampNs;
    private long callbackFirstNs;
    private long callbackLastNs;
    private int drawCount;
    private long drawFirstNs;
    private long drawLastNs;

    private HudLevel(Context context) {
        this.context = context;
        this.sensorManager = (SensorManager) context.getSystemService(Context.SENSOR_SERVICE);
        this.displayManager = (DisplayManager) context.getSystemService(Context.DISPLAY_SERVICE);
        Sensor g = sensorManager != null ? sensorManager.getDefaultSensor(Sensor.TYPE_GRAVITY) : null;
        if (g != null) {
            this.sensor = g;
            this.filteredSensor = true;
        } else {
            this.sensor = sensorManager != null ? sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) : null;
            this.filteredSensor = false;
        }
        strokePaint.setStyle(Paint.Style.STROKE);
        strokePaint.setStrokeCap(Paint.Cap.ROUND);
        strokePaint.setStrokeJoin(Paint.Join.ROUND);

        casingPaint.setStyle(Paint.Style.STROKE);
        casingPaint.setStrokeCap(Paint.Cap.ROUND);
        casingPaint.setStrokeJoin(Paint.Join.ROUND);

        fillPaint.setStyle(Paint.Style.FILL);

        textPaint.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        textPaint.setFontFeatureSettings("tnum");
        textPaint.setTextAlign(Paint.Align.CENTER);
    }

    private static HudLevel of(Context context) {
        if (context == null) return null;
        HudLevel level = INSTANCES.get(context);
        if (level == null) {
            level = new HudLevel(context);
            INSTANCES.put(context, level);
        }
        return level;
    }

    static boolean isEnabled(Context context) {
        if (context == null) return false;
        SharedPreferences prefs = context.getSharedPreferences("preferences", 0);
        return prefs.getBoolean(PREF_ENABLED, false);
    }

    static void resume(MainActivity activity, View gridView, View gridButton) {
        if (activity == null) return;
        HudLevel level = of(activity);
        level.gridRef = gridView != null ? new WeakReference<>(gridView) : null;
        level.buttonRef = gridButton != null ? new WeakReference<>(gridButton) : null;
        level.window = activity.getWindow();
        level.enabled = isEnabled(activity);
        level.resumed = true;
        int gridMode = activity.grid != null ? activity.grid.mode : CompositionFrame.OFF;
        CompositionGrid.applyButton(gridButton, gridMode, level.enabled);
        level.syncRegistration();
        if (gridView != null) gridView.invalidate();
    }

    static void pause(MainActivity activity) {
        ReferenceMenu.dismiss(activity);
        if (activity == null) return;
        HudLevel level = INSTANCES.get(activity);
        if (level == null) return;
        level.resumed = false;
        level.syncRegistration();
        level.window = null;
    }

    static void destroy(MainActivity activity) {
        ReferenceMenu.dismiss(activity);
        if (activity == null) return;
        HudLevel level = INSTANCES.remove(activity);
        if (level != null) {
            level.resumed = false;
            level.unregister();
            level.unregisterDisplayListener();
            level.restoreWindowMode();
            level.cancelFrameCallback();
            level.window = null;
        }
    }

    static void setEnabled(Context context, View gridView, View gridButton, int gridMode, boolean enable) {
        if (context == null) return;
        context.getSharedPreferences("preferences", 0).edit()
                .putBoolean(PREF_ENABLED, enable)
                .apply();
        HudLevel level = of(context);
        if (gridView != null) level.gridRef = new WeakReference<>(gridView);
        if (gridButton != null) level.buttonRef = new WeakReference<>(gridButton);
        level.enabled = enable;
        if (!enable) level.state.reset();
        level.syncRegistration();
        CompositionGrid.applyButton(gridButton, gridMode, enable);
        if (gridView != null) gridView.invalidate();
    }

    static void draw(View gridView, Canvas canvas, RectF bounds) {
        if (gridView == null || canvas == null || bounds == null || bounds.isEmpty()) return;
        HudLevel level = INSTANCES.get(gridView.getContext());
        if (level == null || !level.enabled || !level.state.initialized) return;
        float dp = gridView.getResources().getDisplayMetrics().density;
        level.drawState(canvas, bounds, dp);
        level.recordDraw(System.nanoTime());
    }

    private void syncRegistration() {
        if (resumed && enabled) {
            refreshDisplayState();
            registerDisplayListener();
            applyPreferredWindowMode();
            registerSensorForDisplay();
        } else {
            unregister();
            unregisterDisplayListener();
            restoreWindowMode();
            cancelFrameCallback();
        }
    }

    private void unregister() {
        if (registered && sensorManager != null) {
            sensorManager.unregisterListener(this);
        }
        registered = false;
        requestedSensorIntervalUs = 0;
        sampleNs = lastFrameNs = 0L;
    }

    private void registerDisplayListener() {
        if (displayListening || displayManager == null) return;
        try {
            displayManager.registerDisplayListener(displayListener, mainHandler);
            displayListening = true;
        } catch (RuntimeException ignored) {
            // Some vendor display services reject listeners during a window transition.
        }
    }

    private void unregisterDisplayListener() {
        if (!displayListening || displayManager == null) return;
        displayManager.unregisterDisplayListener(displayListener);
        displayListening = false;
    }

    private Display resolveDisplay() {
        View grid = gridRef != null ? gridRef.get() : null;
        Display display = grid != null ? grid.getDisplay() : null;
        if (display != null) return display;
        if (displayManager != null) {
            display = displayManager.getDisplay(Display.DEFAULT_DISPLAY);
            if (display != null) return display;
        }
        WindowManager manager = (WindowManager) context.getSystemService(Context.WINDOW_SERVICE);
        return manager != null ? manager.getDefaultDisplay() : null;
    }

    private boolean refreshDisplayState() {
        Display display = resolveDisplay();
        if (display == null) return false;
        Display.Mode mode = display.getMode();
        float hz = display.getRefreshRate();
        if (!Float.isFinite(hz) || hz <= 0f) hz = 0f;
        int modeId = mode != null ? mode.getModeId() : 0;
        int width = mode != null ? mode.getPhysicalWidth() : display.getWidth();
        int height = mode != null ? mode.getPhysicalHeight() : display.getHeight();
        boolean changed = display.getDisplayId() != trackedDisplayId
                || Math.abs(hz - activeDisplayHz) >= 0.01f
                || modeId != activeDisplayModeId
                || width != activeDisplayWidth || height != activeDisplayHeight;
        trackedDisplay = display;
        trackedDisplayId = display.getDisplayId();
        activeDisplayModeId = modeId;
        activeDisplayWidth = width;
        activeDisplayHeight = height;
        activeDisplayHz = hz;
        return changed;
    }

    private void applyPreferredWindowMode() {
        if (window == null || trackedDisplay == null || activeDisplayWidth <= 0 || activeDisplayHeight <= 0) {
            return;
        }
        Display.Mode[] modes = trackedDisplay.getSupportedModes();
        if (modes == null || modes.length == 0) return;
        int[] ids = new int[modes.length];
        int[] widths = new int[modes.length];
        int[] heights = new int[modes.length];
        float[] refreshRates = new float[modes.length];
        for (int i = 0; i < modes.length; i++) {
            Display.Mode mode = modes[i];
            ids[i] = mode.getModeId();
            widths[i] = mode.getPhysicalWidth();
            heights[i] = mode.getPhysicalHeight();
            refreshRates[i] = mode.getRefreshRate();
        }
        int bestId = LevelMath.highestSameResolutionModeId(activeDisplayWidth, activeDisplayHeight,
                ids, widths, heights, refreshRates);
        selectedPreferredModeId = bestId;
        if (bestId < 0) return;

        int currentPreferred = window.getAttributes().preferredDisplayModeId;
        if (currentPreferred == bestId) return;
        if (!windowModeOverridden) savedPreferredModeId = currentPreferred;
        try {
            WindowManager.LayoutParams attributes = window.getAttributes();
            attributes.preferredDisplayModeId = bestId;
            window.setAttributes(attributes);
            windowModeOverridden = true;
        } catch (RuntimeException ignored) {
            // Unsupported vendor window implementations keep their current mode.
        }
    }

    private void restoreWindowMode() {
        if (!windowModeOverridden || window == null) {
            windowModeOverridden = false;
            savedPreferredModeId = -1;
            selectedPreferredModeId = -1;
            return;
        }
        try {
            WindowManager.LayoutParams attributes = window.getAttributes();
            attributes.preferredDisplayModeId = Math.max(0, savedPreferredModeId);
            window.setAttributes(attributes);
        } catch (RuntimeException ignored) {
            // The window may already be detached during activity teardown.
        }
        windowModeOverridden = false;
        savedPreferredModeId = -1;
        selectedPreferredModeId = -1;
    }

    private void registerSensorForDisplay() {
        if (!resumed || !enabled || sensorManager == null || sensor == null) return;
        int minDelayUs = Math.max(0, sensor.getMinDelay());
        int desiredUs = LevelMath.chooseSensorPeriodUs(activeDisplayHz, minDelayUs);
        if (registered && requestedSensorIntervalUs == desiredUs) return;
        unregister();

        for (int slot = 0; slot < 4; slot++) {
            int requestedHz = LevelMath.sensorRateCandidateHz(activeDisplayHz, slot);
            if (!LevelMath.sensorRateSupported(requestedHz, minDelayUs)) continue;
            int intervalUs = LevelMath.sensorPeriodUsForHz(requestedHz, minDelayUs);
            try {
                if (sensorManager.registerListener(this, sensor, intervalUs, 0, mainHandler)) {
                    requestedSensorIntervalUs = intervalUs;
                    registered = true;
                    return;
                }
            } catch (RuntimeException ignored) {
                // Continue through the documented current -> 120 -> 72 -> 60 fallback.
            }
        }

        // A sensor with a very large hardware minimum can be slower than 60 Hz.
        if (minDelayUs > 0) {
            try {
                if (sensorManager.registerListener(this, sensor, minDelayUs, 0, mainHandler)) {
                    requestedSensorIntervalUs = minDelayUs;
                    registered = true;
                }
            } catch (RuntimeException ignored) {
                // Leave the HUD idle when the hardware refuses registration.
            }
        }
    }

    private void cancelFrameCallback() {
        if (!frameScheduled) return;
        try {
            Choreographer.getInstance().removeFrameCallback(frameCallback);
        } catch (RuntimeException ignored) {
            // No UI looper is available during teardown.
        }
        frameScheduled = false;
    }

    private void scheduleVsyncInvalidate() {
        if (!resumed || !enabled || frameScheduled) return;
        try {
            frameScheduled = true;
            Choreographer.getInstance().postFrameCallback(frameCallback);
        } catch (RuntimeException ignored) {
            frameScheduled = false;
            View grid = gridRef != null ? gridRef.get() : null;
            if (grid != null) grid.postInvalidateOnAnimation();
        }
    }

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (!enabled || !resumed || event == null || event.values == null || event.values.length < 3) return;
        long callbackNs = System.nanoTime();
        recordSensorMetric(event.timestamp, callbackNs);
        sampleNs = callbackNs;
        ax = event.values[0];
        ay = event.values[1];
        az = event.values[2];
        scheduleVsyncInvalidate();
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {
        // Not needed for visual horizon indicator.
    }

    private void recordSensorMetric(long sensorTimestampNs, long callbackNs) {
        if (metricWindowStartNs == 0L) metricWindowStartNs = callbackNs;
        sensorCallbackCount++;
        if (sensorTimestampNs > 0L) {
            if (sensorFirstTimestampNs == 0L) sensorFirstTimestampNs = sensorTimestampNs;
            sensorLastTimestampNs = sensorTimestampNs;
        }
        if (callbackFirstNs == 0L) callbackFirstNs = callbackNs;
        callbackLastNs = callbackNs;
        maybeLog(callbackNs);
    }

    private void recordDraw(long drawNs) {
        if (metricWindowStartNs == 0L) metricWindowStartNs = drawNs;
        drawCount++;
        if (drawFirstNs == 0L) drawFirstNs = drawNs;
        drawLastNs = drawNs;
        maybeLog(drawNs);
    }

    private void maybeLog(long nowNs) {
        if (metricWindowStartNs == 0L || nowNs - metricWindowStartNs < METRIC_LOG_PERIOD_NS) return;
        if (metricLastLogNs != 0L && nowNs - metricLastLogNs < METRIC_LOG_PERIOD_NS) return;
        metricLastLogNs = nowNs;
        if (Log.isLoggable(LOG_TAG, Log.DEBUG)) {
            float sensorHz = rateFromTimestamps(sensorCallbackCount, sensorFirstTimestampNs,
                    sensorLastTimestampNs);
            float callbackHz = rateFromTimestamps(sensorCallbackCount, callbackFirstNs, callbackLastNs);
            float drawHz = rateFromTimestamps(drawCount, drawFirstNs, drawLastNs);
            Log.d(LOG_TAG, String.format(Locale.US,
                    "sensorTsHz=%.1f callbacksHz=%.1f drawHz=%.1f displayHz=%.1f reqUs=%d state=%s",
                    sensorHz, callbackHz, drawHz, activeDisplayHz, requestedSensorIntervalUs,
                    measurementState()));
        }
        metricWindowStartNs = nowNs;
        sensorCallbackCount = 0;
        sensorFirstTimestampNs = 0L;
        sensorLastTimestampNs = 0L;
        callbackFirstNs = 0L;
        callbackLastNs = 0L;
        drawCount = 0;
        drawFirstNs = 0L;
        drawLastNs = 0L;
    }

    private static float rateFromTimestamps(int count, long firstNs, long lastNs) {
        if (count < 2 || firstNs <= 0L || lastNs <= firstNs) return 0f;
        return (count - 1) * 1_000_000_000f / (lastNs - firstNs);
    }

    private String measurementState() {
        if (!enabled) return "off";
        if (!resumed) return "paused";
        if (!registered) return "sensor-missing";
        return "on";
    }

    private void drawState(Canvas canvas, RectF bounds, float dp) {
        float cx = bounds.centerX();
        float cy = bounds.centerY();
        float minDim = Math.min(bounds.width(), bounds.height());
        if (minDim < 80f * dp) return;

        float bullAlpha = state.bullseyeBlend;
        float hudAlpha = 1f - bullAlpha;
        if (hudAlpha > 0.01f) {
            drawFighterHud(canvas, cx, cy, minDim, dp, hudAlpha);
        }
        if (bullAlpha > 0.01f) {
            drawBullseye(canvas, cx, cy, dp, bullAlpha);
        }
    }

    private void drawFighterHud(Canvas canvas, float cx, float cy, float minDim, float dp, float masterAlpha) {
        float pxPerDeg = 3.2f * dp;
        float pitchWindow = Math.min(76f * dp, minDim * 0.25f);
        float horizonHalf = Math.min(74f * dp, minDim * 0.23f);
        float centerGap = 24f * dp;
        float ladderOuter = Math.min(44f * dp, horizonHalf * 0.62f);
        float ladderInner = 24f * dp;
        float hookLen = 4.0f * dp;

        // Layer 1: Conformal pitch ladder & artificial horizon rotated to match real-world horizon.
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(state.horizonDeg);

        float ladderStroke = Math.max(1f, 1.15f * dp);
        float labelSize = 9.0f * dp;
        textPaint.setTextSize(labelSize);
        textPaint.setTextAlign(Paint.Align.LEFT);

        for (int deg = -60; deg <= 60; deg += 10) {
            if (deg == 0) continue;
            float y = (state.pitchDeg - deg) * pxPerDeg;
            float absY = Math.abs(y);
            if (absY > pitchWindow) continue;
            float fade = absY <= pitchWindow * 0.68f
                    ? 1f
                    : LevelMath.clamp((pitchWindow - absY) / (pitchWindow * 0.32f), 0f, 1f);
            float alpha = masterAlpha * fade;
            if (alpha < 0.04f) continue;

            int color = withAlpha(COLOR_LADDER, alpha);
            int casing = withAlpha(COLOR_CASING, alpha * 0.85f);
            // Hooks always point toward the 0-degree horizon line (aviation HUD convention).
            float hookDir = deg > 0 ? hookLen : -hookLen;

            if (deg > 0) {
                // Solid positive-pitch rungs above horizon.
                drawCasedLine(canvas, -ladderOuter, y, -ladderInner, y, ladderStroke, color, casing, dp);
                drawCasedLine(canvas, ladderInner, y, ladderOuter, y, ladderStroke, color, casing, dp);
            } else {
                // Dashed negative-pitch rungs below horizon.
                float mid = (ladderInner + ladderOuter) * 0.5f;
                float dashGap = 2.0f * dp;
                drawCasedLine(canvas, -ladderOuter, y, -mid - dashGap, y, ladderStroke, color, casing, dp);
                drawCasedLine(canvas, -mid + dashGap, y, -ladderInner, y, ladderStroke, color, casing, dp);
                drawCasedLine(canvas, ladderInner, y, mid - dashGap, y, ladderStroke, color, casing, dp);
                drawCasedLine(canvas, mid + dashGap, y, ladderOuter, y, ladderStroke, color, casing, dp);
            }
            drawCasedLine(canvas, -ladderOuter, y, -ladderOuter, y + hookDir, ladderStroke, color, casing, dp);
            drawCasedLine(canvas, ladderOuter, y, ladderOuter, y + hookDir, ladderStroke, color, casing, dp);

            // Compact pitch degree numeral outside right wing tip.
            String tag = Integer.toString(Math.abs(deg));
            float tx = ladderOuter + 5.0f * dp;
            float ty = y + labelSize * 0.34f;
            textPaint.setColor(color);
            textPaint.setShadowLayer(2.2f * dp, 0f, 0.7f * dp, withAlpha(0xD0000000, alpha));
            canvas.drawText(tag, tx, ty, textPaint);
        }

        // Primary artificial horizon wings (0-degree line).
        float y0 = state.pitchDeg * pxPerDeg;
        float horizonLimit = pitchWindow + 10f * dp;
        if (Math.abs(y0) <= horizonLimit) {
            float fade = Math.abs(y0) <= pitchWindow * 0.8f
                    ? 1f
                    : LevelMath.clamp((horizonLimit - Math.abs(y0)) / (horizonLimit - pitchWindow * 0.8f), 0f, 1f);
            float alpha = masterAlpha * fade;
            if (alpha > 0.04f) {
                boolean rollLocked = state.rollLevel;
                boolean bothLocked = state.rollLevel && state.pitchLevel;
                int mainColor = withAlpha(rollLocked ? COLOR_LOCK : COLOR_WHITE, alpha);
                int casing = withAlpha(COLOR_CASING, alpha);
                float hStroke = Math.max(1.2f, (rollLocked ? 1.75f : 1.5f) * dp);

                drawCasedLine(canvas, -horizonHalf, y0, -centerGap, y0, hStroke, mainColor, casing, dp);
                drawCasedLine(canvas, centerGap, y0, horizonHalf, y0, hStroke, mainColor, casing, dp);

                // Downward outer horizon end-ticks.
                float endTick = 4.5f * dp;
                drawCasedLine(canvas, -horizonHalf, y0, -horizonHalf, y0 + endTick, hStroke, mainColor, casing, dp);
                drawCasedLine(canvas, horizonHalf, y0, horizonHalf, y0 + endTick, hStroke, mainColor, casing, dp);

                // Crisp inner alignment brackets when locked level in both axes.
                if (bothLocked) {
                    float lockTick = 3.2f * dp;
                    drawCasedLine(canvas, -centerGap, y0 - lockTick, -centerGap, y0 + lockTick, hStroke, mainColor, casing, dp);
                    drawCasedLine(canvas, centerGap, y0 - lockTick, centerGap, y0 + lockTick, hStroke, mainColor, casing, dp);
                }
            }
        }
        canvas.restore();

        // Layer 2: Fixed center aircraft boresight waterline ("W-mark"), upright to photographer's cardinal grip.
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(state.cardinalDeg);

        boolean bothLocked = state.rollLevel && state.pitchLevel;
        int wColor = withAlpha(bothLocked ? COLOR_LOCK : COLOR_WHITE, masterAlpha);
        int wCasing = withAlpha(COLOR_CASING, masterAlpha);
        float wStroke = Math.max(1.3f, 1.65f * dp);

        waterlinePath.reset();
        waterlinePath.moveTo(-20f * dp, 0f);
        waterlinePath.lineTo(-9.5f * dp, 0f);
        waterlinePath.lineTo(-5.0f * dp, 5.2f * dp);
        waterlinePath.lineTo(0f, 0f);
        waterlinePath.lineTo(5.0f * dp, 5.2f * dp);
        waterlinePath.lineTo(9.5f * dp, 0f);
        waterlinePath.lineTo(20f * dp, 0f);

        casingPaint.setColor(wCasing);
        casingPaint.setStrokeWidth(wStroke + 2.1f * dp);
        canvas.drawPath(waterlinePath, casingPaint);

        strokePaint.setColor(wColor);
        strokePaint.setStrokeWidth(wStroke);
        canvas.drawPath(waterlinePath, strokePaint);

        if (bothLocked) {
            fillPaint.setColor(wCasing);
            canvas.drawCircle(0f, 0f, 2.8f * dp, fillPaint);
            fillPaint.setColor(wColor);
            canvas.drawCircle(0f, 0f, 1.7f * dp, fillPaint);
        }
        canvas.restore();
    }

    private void drawBullseye(Canvas canvas, float cx, float cy, float dp, float masterAlpha) {
        float outerR = 44f * dp;
        float fixedR = 11.5f * dp;
        float bubbleR = 8.2f * dp;
        float maxTravel = outerR - bubbleR - 2.5f * dp;
        boolean locked = state.verticalLevel;

        int ringColor = withAlpha(locked ? COLOR_LOCK : COLOR_WHITE, masterAlpha);
        int subtleColor = withAlpha(locked ? COLOR_LOCK : COLOR_RING_SUBTLE, masterAlpha * (locked ? 0.72f : 1f));
        int casing = withAlpha(COLOR_CASING, masterAlpha);

        // Outer reference compass circle + 4 cardinal ticks.
        float outerStroke = Math.max(1f, 1.0f * dp);
        casingPaint.setColor(withAlpha(COLOR_CASING, masterAlpha * 0.75f));
        casingPaint.setStrokeWidth(outerStroke + 1.8f * dp);
        canvas.drawCircle(cx, cy, outerR, casingPaint);
        strokePaint.setColor(subtleColor);
        strokePaint.setStrokeWidth(outerStroke);
        canvas.drawCircle(cx, cy, outerR, strokePaint);

        float tickOut = outerR + 5.0f * dp;
        drawCasedLine(canvas, cx, cy - outerR, cx, cy - tickOut, outerStroke, subtleColor, casing, dp);
        drawCasedLine(canvas, cx, cy + outerR, cx, cy + tickOut, outerStroke, subtleColor, casing, dp);
        drawCasedLine(canvas, cx - outerR, cy, cx - tickOut, cy, outerStroke, subtleColor, casing, dp);
        drawCasedLine(canvas, cx + outerR, cy, cx + tickOut, cy, outerStroke, subtleColor, casing, dp);

        // Fixed center target circle.
        float fixedStroke = Math.max(1.2f, 1.6f * dp);
        if (locked) {
            fillPaint.setColor(withAlpha(COLOR_LOCK_FILL, masterAlpha));
            canvas.drawCircle(cx, cy, fixedR, fillPaint);
        }
        casingPaint.setColor(casing);
        casingPaint.setStrokeWidth(fixedStroke + 2.1f * dp);
        canvas.drawCircle(cx, cy, fixedR, casingPaint);
        strokePaint.setColor(ringColor);
        strokePaint.setStrokeWidth(fixedStroke);
        canvas.drawCircle(cx, cy, fixedR, strokePaint);

        // Moving tilt indicator circle + center pip.
        float bx = cx + state.bubbleX * maxTravel;
        float by = cy + state.bubbleY * maxTravel;
        float bubbleStroke = Math.max(1.3f, 1.7f * dp);

        casingPaint.setColor(casing);
        casingPaint.setStrokeWidth(bubbleStroke + 2.1f * dp);
        canvas.drawCircle(bx, by, bubbleR, casingPaint);
        strokePaint.setColor(ringColor);
        strokePaint.setStrokeWidth(bubbleStroke);
        canvas.drawCircle(bx, by, bubbleR, strokePaint);

        fillPaint.setColor(casing);
        canvas.drawCircle(bx, by, 2.7f * dp, fillPaint);
        fillPaint.setColor(ringColor);
        canvas.drawCircle(bx, by, 1.7f * dp, fillPaint);

        // Subtle numeric tilt readout below the outer ring.
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(state.cardinalDeg);
        float readoutSize = 10.5f * dp;
        textPaint.setTextSize(readoutSize);
        textPaint.setTextAlign(Paint.Align.CENTER);
        textPaint.setColor(ringColor);
        textPaint.setShadowLayer(2.5f * dp, 0f, 0.8f * dp, withAlpha(0xD8000000, masterAlpha));
        String angle = formatAngle(state.tiltFromVerticalDeg);
        canvas.drawText(angle, 0f, outerR + 18f * dp, textPaint);
        canvas.restore();
    }

    private static String formatAngle(float degrees) {
        int tenths = Math.max(0, Math.round(degrees * 10f));
        return (tenths / 10) + "." + (tenths % 10) + "\u00b0";
    }

    private void drawCasedLine(Canvas canvas, float x1, float y1, float x2, float y2,
                               float strokeWidth, int color, int casingColor, float dp) {
        if (((color >>> 24) | (casingColor >>> 24)) == 0) return;
        casingPaint.setColor(casingColor);
        casingPaint.setStrokeWidth(strokeWidth + 2.0f * dp);
        canvas.drawLine(x1, y1, x2, y2, casingPaint);

        strokePaint.setColor(color);
        strokePaint.setStrokeWidth(strokeWidth);
        canvas.drawLine(x1, y1, x2, y2, strokePaint);
    }

    private static int withAlpha(int argb, float factor) {
        int base = (argb >>> 24) & 0xff;
        int scaled = Math.max(0, Math.min(255, Math.round(base * LevelMath.clamp(factor, 0f, 1f))));
        return (scaled << 24) | (argb & 0x00ffffff);
    }
}
