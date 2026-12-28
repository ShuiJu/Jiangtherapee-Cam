package com.prismraw.camera;

/** A still request and the ISO constraint to check against the sensor's result. */
final class CaptureExposurePlan {
    final AutoExposure requested;
    final int lockedIso; // Zero when unlocked.

    private CaptureExposurePlan(AutoExposure requested, int lockedIso) {
        this.requested = requested;
        this.lockedIso = lockedIso;
    }

    static CaptureExposurePlan plan(AutoExposure target, boolean forceBaseIso,
                                    long minTime, long maxTime, int minIso, int maxIso,
                                    Integer analogMaximum) {
        if (minTime <= 0 || minTime > maxTime || minIso <= 0 || minIso > maxIso
                || target.shutterNs <= 0 || target.iso <= 0)
            throw new IllegalArgumentException("Invalid exposure or sensor limits");
        if (!forceBaseIso) {
            if (target.iso < minIso || target.iso > maxIso
                    || target.shutterNs < minTime || target.shutterNs > maxTime)
                throw new IllegalArgumentException("Exposure outside sensor limits");
            return new CaptureExposurePlan(target, 0);
        }
        int fixed = AutoExposure.baseIso(minIso, analogMaximum);
        if (fixed == 0) throw new IllegalArgumentException("Minimum analog ISO unavailable");
        long time = AutoExposure.shutterAtIso(target.shutterNs, target.iso, fixed, minTime, maxTime);
        return new CaptureExposurePlan(new AutoExposure(time, fixed), fixed);
    }

    boolean accepts(Long actualTime, Integer actualIso) {
        return actualTime != null && actualTime > 0 && actualIso != null && actualIso > 0
                && (lockedIso == 0 || actualIso == lockedIso);
    }

    // HAL line-time quantization is allowed in the probe. Every burst result must
    // reproduce that measured exposure, even if it differs from the request.
    boolean matchesProbe(Long actualTime, Integer actualIso, AutoExposure measured) {
        return accepts(actualTime, actualIso) && measured != null
                && actualTime == measured.shutterNs && actualIso == measured.iso;
    }
}
