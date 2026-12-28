package com.prismraw.camera;

/** Immutable per-shutter or per-inspection settings. No stored numeric overrides. */
enum ProcessingPolicy {
    QUALITY("质量优先", 64, 95),
    BALANCED("均衡", 32, 92),
    RESOURCE_SAVER("省资源", 32, 85);

    static final String KEY = "processingPolicy";
    static final int MAX_METER_MS = 12_000;
    static final long SAVER_RAW_BYTES = 256 * CaptureBudget.MIB;
    final String label;
    final int bracketDenominator, previewQuality;
    final double bracketRatio;

    ProcessingPolicy(String label, int bracketDenominator, int previewQuality) {
        this.label = label;
        this.bracketDenominator = bracketDenominator;
        this.previewQuality = previewQuality;
        bracketRatio = Math.pow(2.0, 1.0 / bracketDenominator);
    }

    static ProcessingPolicy resolve(Object stored) {
        for (ProcessingPolicy p : values()) if (p.name().equals(stored)) return p;
        return BALANCED;
    }

    int maxProbes() { return this == RESOURCE_SAVER ? 6 : ExposureMetering.Search.MAX_FRAMES; }
    int meterMs() { return this == RESOURCE_SAVER ? 6000 : MAX_METER_MS; }
    int cacheBytes() { return this == RESOURCE_SAVER ? RegionModel.CACHE / 2 : RegionModel.CACHE; }
    int shortEdge() { return this == RESOURCE_SAVER ? 640 : RegionModel.SHORT; }
    int longEdge() { return this == RESOURCE_SAVER ? 1024 : RegionModel.LONG; }

    long rawLimit(long aggregate) {
        return this == RESOURCE_SAVER ? Math.min(aggregate, SAVER_RAW_BYTES) : aggregate;
    }

    NightMemoryPlan.Mode nightMode(NightMemoryPlan admitted) {
        return this == RESOURCE_SAVER && admitted.mode == NightMemoryPlan.Mode.DOUBLE
                ? NightMemoryPlan.Mode.SINGLE : admitted.mode;
    }
}
