package com.prismraw.camera;

public final class LevelMathTest {
    private static final float G = 9.81f;

    public static void main(String[] args) {
        // 1. Portrait upright, strictly level: roll=0, pitch=0, HUD mode, both axes locked.
        LevelMath.State s = new LevelMath.State();
        assert s.update(0f, G, 0f, 0f, true);
        assert s.initialized;
        near(s.horizonDeg, 0f, 0.05f);
        near(s.cardinalDeg, 0f, 0.05f);
        near(s.rollErrorDeg, 0f, 0.05f);
        near(s.pitchDeg, 0f, 0.05f);
        assert !s.bullseye;
        near(s.bullseyeBlend, 0f, 0.01f);
        assert s.rollLevel && s.pitchLevel;

        // 2. Clockwise tilt by 15 deg -> real horizon rotates CCW (-15 deg) in Canvas coords.
        s.reset();
        float rad15 = (float) Math.toRadians(15.0);
        assert s.update(-G * (float) Math.sin(rad15), G * (float) Math.cos(rad15), 0f, 0f, true);
        near(s.horizonDeg, -15f, 0.1f);
        near(s.rollErrorDeg, -15f, 0.1f);
        assert !s.rollLevel && s.pitchLevel;

        // 3. Landscape-left (phone rotated 90 deg CCW -> +X points up): cardinal snaps to +90, rollError=0.
        s.reset();
        assert s.update(G, 0f, 0f, 0f, true);
        near(s.horizonDeg, 90f, 0.1f);
        near(s.cardinalDeg, 90f, 0.1f);
        near(s.rollErrorDeg, 0f, 0.1f);
        assert s.rollLevel && s.pitchLevel;

        // 4. Pitch nose-up +20 deg (optical axis -Z tilts toward sky -> az < 0).
        s.reset();
        float rad20 = (float) Math.toRadians(20.0);
        assert s.update(0f, G * (float) Math.cos(rad20), -G * (float) Math.sin(rad20), 0f, true);
        near(s.pitchDeg, 20f, 0.1f);
        assert s.rollLevel && !s.pitchLevel;
        assert !s.bullseye;

        // 5. Pitch singularity hysteresis: enter at >= 68 deg, stay in bullseye at 64 deg, exit at <= 60 deg.
        s.reset();
        assert s.update(0f, G, 0f, 0f, true);
        assert !s.bullseye;

        // Converge to 72 deg pitch down (az > 0, nadir).
        feedSteady(s, 0f, G * (float) Math.cos(Math.toRadians(72.0)), G * (float) Math.sin(Math.toRadians(72.0)), 40);
        assert s.bullseye;
        assert s.bullseyeBlend > 0.9f;
        assert s.facingDown;

        // Relax to 64 deg (inside hysteresis band 60..68): MUST remain in bullseye without jitter.
        feedSteady(s, 0f, G * (float) Math.cos(Math.toRadians(64.0)), G * (float) Math.sin(Math.toRadians(64.0)), 40);
        assert s.bullseye;

        // Relax further to 55 deg (below 60 deg exit threshold): MUST smoothly exit back to HUD mode.
        feedSteady(s, 0f, G * (float) Math.cos(Math.toRadians(55.0)), G * (float) Math.sin(Math.toRadians(55.0)), 50);
        assert !s.bullseye;
        assert s.bullseyeBlend < 0.05f;

        // 6. Flat face-up nadir (camera straight down): bullseye centered & locked vertical.
        s.reset();
        assert s.update(0f, 0f, G, 0f, true);
        assert s.bullseye;
        near(s.bullseyeBlend, 1f, 0.01f);
        near(s.pitchDeg, -90f, 0.1f);
        near(s.tiltFromVerticalDeg, 0f, 0.1f);
        near(s.bubbleX, 0f, 0.01f);
        near(s.bubbleY, 0f, 0.01f);
        assert s.verticalLevel;
        assert s.facingDown;

        // 7. Flat face-down zenith (camera straight up at sky): bullseye centered & locked vertical.
        s.reset();
        assert s.update(0f, 0f, -G, 0f, true);
        assert s.bullseye;
        near(s.pitchDeg, 90f, 0.1f);
        near(s.tiltFromVerticalDeg, 0f, 0.1f);
        assert s.verticalLevel;
        assert !s.facingDown;

        // 8. Slight right-side-up tilt when flat face-up -> bubble floats right (+X).
        s.reset();
        float tilt10 = (float) Math.toRadians(10.0);
        assert s.update(G * (float) Math.sin(tilt10), 0f, G * (float) Math.cos(tilt10), 0f, true);
        assert s.bullseye;
        near(s.tiltFromVerticalDeg, 10f, 0.15f);
        assert s.bubbleX > 0.35f && s.bubbleX < 0.45f;
        near(s.bubbleY, 0f, 0.02f);
        assert !s.verticalLevel;

        // 9. Roll lock hysteresis: enters at <= 0.8 deg, holds at 1.0 deg, releases at > 1.25 deg.
        s.reset();
        assert s.update(0f, G, 0f, 0f, true);
        assert s.rollLevel;
        feedSteady(s, -G * (float) Math.sin(Math.toRadians(1.0)), G * (float) Math.cos(Math.toRadians(1.0)), 0f, 40);
        assert s.rollLevel;
        feedSteady(s, -G * (float) Math.sin(Math.toRadians(1.6)), G * (float) Math.cos(Math.toRadians(1.6)), 0f, 40);
        assert !s.rollLevel;

        // 10. Reject NaN / near-zero freefall readings cleanly.
        assert !s.update(Float.NaN, G, 0f, 0.02f, true);
        assert !s.update(0f, 0f, 0f, 0.02f, true);

        // 11. Adaptive smoothing keeps high-rate gravity responsive and accel fallback calmer.
        float tau144 = LevelMath.adaptiveSmoothingTau(1f / 144f, true);
        float tau60 = LevelMath.adaptiveSmoothingTau(1f / 60f, true);
        assert tau144 < tau60;
        assert LevelMath.adaptiveSmoothingTau(Float.NaN, true) > 0f;
        assert LevelMath.adaptiveSmoothingTau(1f / 120f, false)
                > LevelMath.adaptiveSmoothingTau(1f / 120f, true);

        // 12. Sensor request order is current display, then 120, 72, and 60 Hz.
        assert LevelMath.sensorRateCandidateHz(144f, 0) == 144;
        assert LevelMath.sensorRateCandidateHz(144f, 1) == 120;
        assert LevelMath.sensorRateCandidateHz(144f, 2) == 72;
        assert LevelMath.sensorRateCandidateHz(144f, 3) == 60;
        assert LevelMath.sensorRateCandidateHz(Float.NaN, 0) == 0;
        assert LevelMath.sensorRateCandidateHz(240f, 0) == LevelMath.MAX_DISPLAY_HZ;
        assert !LevelMath.sensorRateSupported(144, 8333);
        assert LevelMath.sensorRateSupported(120, 8333);
        assert LevelMath.chooseSensorPeriodUs(144f, 8333) == 8333;
        assert LevelMath.chooseSensorPeriodUs(144f, 14000) == 16667;
        assert LevelMath.chooseSensorPeriodUs(144f, 20000) == 20000;
        assert LevelMath.chooseSensorPeriodUs(240f, 0) == 5000;

        // 13. Preferred display mode is highest same-resolution mode at or below 200 Hz.
        int[] modeIds = {60, 120, 144, 240, 90};
        int[] modeWidths = {1080, 1080, 1080, 1080, 1440};
        int[] modeHeights = {2400, 2400, 2400, 2400, 2560};
        float[] modeHz = {60f, 120f, 144f, 240f, 90f};
        assert LevelMath.highestSameResolutionModeId(1080, 2400,
                modeIds, modeWidths, modeHeights, modeHz) == 144;
        assert LevelMath.highestSameResolutionModeId(1440, 2560,
                modeIds, modeWidths, modeHeights, modeHz) == 90;
        assert LevelMath.highestSameResolutionModeId(720, 1600,
                modeIds, modeWidths, modeHeights, modeHz) == -1;

        System.out.println("LevelMathTest PASS");
    }

    private static void feedSteady(LevelMath.State s, float ax, float ay, float az, int steps) {
        for (int i = 0; i < steps; i++) {
            assert s.update(ax, ay, az, 0.02f, true);
        }
    }

    private static void near(float actual, float expected, float tol) {
        if (Math.abs(actual - expected) > tol) {
            throw new AssertionError("Expected " + expected + " +/- " + tol + ", got " + actual);
        }
    }
}
