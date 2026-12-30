package com.prismraw.camera;

/**
 * Pure JVM attitude math for the Fighter-Jet HUD dual-axis level and vertical-singularity bullseye.
 * Uses Android portrait-locked sensor coordinates (+X right, +Y up, +Z out of screen toward user),
 * where TYPE_GRAVITY / TYPE_ACCELEROMETER reports the upward support vector (-g).
 */
final class LevelMath {
    static final float BULLSEYE_ENTER_DEG = 68f;
    static final float BULLSEYE_EXIT_DEG = 60f;
    static final float ROLL_LOCK_ENTER_DEG = 0.8f;
    static final float ROLL_LOCK_EXIT_DEG = 1.25f;
    static final float PITCH_LOCK_ENTER_DEG = 1.0f;
    static final float PITCH_LOCK_EXIT_DEG = 1.5f;
    static final float VERTICAL_LOCK_ENTER_DEG = 1.2f;
    static final float VERTICAL_LOCK_EXIT_DEG = 1.8f;
    static final float CARDINAL_SWITCH_DEG = 52f;
    static final float BULLSEYE_MAX_TILT_DEG = 25f;

    static final class State {
        boolean initialized;
        float gx, gy, gz;
        /** Angle in degrees for Canvas.rotate() so local +X is parallel to the real-world horizon. */
        float horizonDeg;
        /** Nearest cardinal grip angle (0, 90, -90, 180) with hysteresis for keeping HUD reticle upright. */
        float cardinalDeg;
        /** Signed roll error in degrees relative to the nearest cardinal horizon. */
        float rollErrorDeg;
        /** Pitch in degrees: 0 horizontal, +90 looking straight up (zenith), -90 straight down (nadir). */
        float pitchDeg;
        /** Tilt angle away from strict vertical (0 at ±90° pitch) for bullseye mode. */
        float tiltFromVerticalDeg;
        /** Normalized bullseye bubble offset in Canvas coordinates (+X right, +Y down), radius <= 1. */
        float bubbleX, bubbleY;
        /** True when inside pitch-singularity vertical bullseye mode. */
        boolean bullseye;
        /** Smooth transition blend: 0 = Fighter-Jet HUD, 1 = Vertical Circular Bullseye. */
        float bullseyeBlend;
        boolean rollLevel;
        boolean pitchLevel;
        boolean verticalLevel;
        /** True when pointing downward (nadir, flat face-up), false when pointing upward (zenith). */
        boolean facingDown;

        void reset() {
            initialized = false;
            gx = 0f;
            gy = 1f;
            gz = 0f;
            horizonDeg = 0f;
            cardinalDeg = 0f;
            rollErrorDeg = 0f;
            pitchDeg = 0f;
            tiltFromVerticalDeg = 90f;
            bubbleX = 0f;
            bubbleY = 0f;
            bullseye = false;
            bullseyeBlend = 0f;
            rollLevel = false;
            pitchLevel = false;
            verticalLevel = false;
            facingDown = true;
        }

        boolean update(float ax, float ay, float az, float dtSec, boolean filteredSensor) {
            if (!Float.isFinite(ax) || !Float.isFinite(ay) || !Float.isFinite(az)) return false;
            float mag = (float) Math.sqrt(ax * ax + ay * ay + az * az);
            if (mag < 0.5f) return false;

            float nx = ax / mag;
            float ny = ay / mag;
            float nz = az / mag;

            boolean snap = !initialized || !Float.isFinite(dtSec) || dtSec <= 0f || dtSec > 0.5f;
            if (snap) {
                gx = nx;
                gy = ny;
                gz = nz;
            } else {
                float tau = filteredSensor ? 0.065f : 0.14f;
                float alpha = clamp(1f - (float) Math.exp(-dtSec / tau), 0.05f, 1f);
                gx += (nx - gx) * alpha;
                gy += (ny - gy) * alpha;
                gz += (nz - gz) * alpha;
                float gMag = (float) Math.sqrt(gx * gx + gy * gy + gz * gz);
                if (gMag > 1e-5f) {
                    gx /= gMag;
                    gy /= gMag;
                    gz /= gMag;
                }
            }

            pitchDeg = (float) Math.toDegrees(Math.asin(clamp(-gz, -1f, 1f)));
            float horiz = (float) Math.hypot(gx, gy);
            float absPitch = Math.abs(pitchDeg);

            if (snap) {
                bullseye = absPitch >= BULLSEYE_ENTER_DEG;
                bullseyeBlend = bullseye ? 1f : 0f;
            } else {
                if (!bullseye && absPitch >= BULLSEYE_ENTER_DEG) {
                    bullseye = true;
                } else if (bullseye && absPitch <= BULLSEYE_EXIT_DEG) {
                    bullseye = false;
                }
                float target = bullseye ? 1f : 0f;
                float blendStep = clamp(dtSec / 0.16f, 0.08f, 1f);
                bullseyeBlend += (target - bullseyeBlend) * blendStep;
                if (Math.abs(target - bullseyeBlend) < 0.005f) bullseyeBlend = target;
            }

            if (horiz > 0.08f) {
                horizonDeg = (float) Math.toDegrees(Math.atan2(gx, gy));
            }
            if (snap && horiz > 0.25f) {
                cardinalDeg = nearestCardinal(horizonDeg);
            } else if (!bullseye && horiz > 0.25f) {
                float err = wrap180(horizonDeg - cardinalDeg);
                if (Math.abs(err) > CARDINAL_SWITCH_DEG) {
                    cardinalDeg = nearestCardinal(horizonDeg);
                }
            }

            rollErrorDeg = wrap180(horizonDeg - cardinalDeg);
            rollLevel = hysteresis(rollLevel, Math.abs(rollErrorDeg), ROLL_LOCK_ENTER_DEG, ROLL_LOCK_EXIT_DEG);
            pitchLevel = hysteresis(pitchLevel, absPitch, PITCH_LOCK_ENTER_DEG, PITCH_LOCK_EXIT_DEG);

            tiltFromVerticalDeg = (float) Math.toDegrees(Math.asin(clamp(horiz, 0f, 1f)));
            float rFrac = Math.min(1f, tiltFromVerticalDeg / BULLSEYE_MAX_TILT_DEG);
            if (horiz > 1e-5f) {
                bubbleX = (gx / horiz) * rFrac;
                bubbleY = (-gy / horiz) * rFrac;
            } else {
                bubbleX = 0f;
                bubbleY = 0f;
            }
            verticalLevel = hysteresis(verticalLevel, tiltFromVerticalDeg, VERTICAL_LOCK_ENTER_DEG, VERTICAL_LOCK_EXIT_DEG);
            facingDown = gz >= 0f;
            initialized = true;
            return true;
        }
    }

    static boolean hysteresis(boolean current, float value, float enter, float exit) {
        return current ? value <= exit : value <= enter;
    }

    static float wrap180(float deg) {
        float r = deg % 360f;
        if (r > 180f) r -= 360f;
        if (r <= -180f) r += 360f;
        return r;
    }

    static float nearestCardinal(float deg) {
        float w = wrap180(deg);
        if (w >= -45f && w < 45f) return 0f;
        if (w >= 45f && w < 135f) return 90f;
        if (w >= -135f && w < -45f) return -90f;
        return 180f;
    }

    static float clamp(float value, float min, float max) {
        return Math.max(min, Math.min(max, value));
    }
}
