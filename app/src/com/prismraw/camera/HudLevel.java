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
import android.view.View;
import java.lang.ref.WeakReference;
import java.util.Locale;
import java.util.WeakHashMap;

/**
 * Foreground-only Fighter-Jet HUD dual-axis level & vertical-singularity circular bullseye overlay.
 * Automatically registers gravity/accelerometer sensors only while resumed and enabled.
 */
final class HudLevel implements SensorEventListener {
    static final String PREF_ENABLED = "hudLevel";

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
    private final LevelMath.State state = new LevelMath.State();
    private final Paint strokePaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint casingPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint fillPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint textPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path waterlinePath = new Path();

    private WeakReference<View> gridRef;
    private WeakReference<View> buttonRef;
    private boolean enabled;
    private boolean resumed;
    private boolean registered;
    private long lastTimestampNs;

    private HudLevel(Context context) {
        this.context = context;
        this.sensorManager = (SensorManager) context.getSystemService(Context.SENSOR_SERVICE);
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
    }

    static void destroy(MainActivity activity) {
        ReferenceMenu.dismiss(activity);
        if (activity == null) return;
        HudLevel level = INSTANCES.remove(activity);
        if (level != null) {
            level.resumed = false;
            level.unregister();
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
    }

    private void syncRegistration() {
        if (resumed && enabled && sensorManager != null && sensor != null) {
            if (!registered) {
                lastTimestampNs = 0L;
                registered = sensorManager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_GAME);
            }
        } else {
            unregister();
        }
    }

    private void unregister() {
        if (registered && sensorManager != null) {
            sensorManager.unregisterListener(this);
        }
        registered = false;
        lastTimestampNs = 0L;
    }

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (!enabled || !resumed || event == null || event.values == null || event.values.length < 3) return;
        float dtSec = 0f;
        if (lastTimestampNs != 0L && event.timestamp > lastTimestampNs) {
            dtSec = (event.timestamp - lastTimestampNs) * 1e-9f;
        }
        lastTimestampNs = event.timestamp;
        if (state.update(event.values[0], event.values[1], event.values[2], dtSec, filteredSensor)) {
            View grid = gridRef != null ? gridRef.get() : null;
            if (grid != null) grid.invalidate();
        }
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {
        // Not needed for visual horizon indicator.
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
        String angle = String.format(Locale.US, "%.1f\u00b0", state.tiltFromVerticalDeg);
        canvas.drawText(angle, 0f, outerR + 18f * dp, textPaint);
        canvas.restore();
    }

    private void drawCasedLine(Canvas canvas, float x1, float y1, float x2, float y2,
                               float strokeWidth, int color, int casingColor, float dp) {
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
