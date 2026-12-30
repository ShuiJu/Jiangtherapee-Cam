package com.prismraw.camera;

import java.util.Map;
import java.util.function.LongSupplier;

/** A bounded search over requested exposure, ranked by exposure actually delivered by the HAL. */
enum ExposureMetering {
    STANDARD("系统自动", "沿用预览自动测光；拍摄时优先使用快门、再提高 ISO。"),
    HIGHLIGHT("高光优先", "逐帧检查 RAW，允许最多 0.01% 的感光点达到白电平。"),
    STRICT("严格保护高光", "只接受没有感光点达到白电平的实测曝光。");

    static final String PREFERENCE = "exposureMetering";
    static final String FORCE_BASE_ISO = "forceBaseIso";
    static final int PRIORITY_DIVISOR = 10_000; // 0.01% of active RAW samples.
    final String label;
    final String description;

    ExposureMetering(String label, String description) {
        this.label = label;
        this.description = description;
    }

    static ExposureMetering read(String name) {
        for (ExposureMetering mode : values()) if (mode.name().equals(name)) return mode;
        return STANDARD;
    }

    long allowedClipped(long samples) {
        if (samples <= 0) throw new IllegalArgumentException("Empty RAW sample");
        return this == HIGHLIGHT ? samples / PRIORITY_DIVISOR : 0;
    }

    boolean accepts(RawHighlightMeter.Stats stats) {
        return this == STANDARD || stats.clipped <= allowedClipped(stats.samples);
    }

    static final class Options {
        interface Store {
            Map<String, ?> read();
            void write(String modeKey, String mode, String lockKey, boolean locked);
        }

        final ExposureMetering mode;
        final boolean forceBaseIso;

        Options(String preference, boolean forceBaseIso) {
            this.mode = read(preference);
            this.forceBaseIso = forceBaseIso;
        }

        static Options load(Store store) {
            Map<String, ?> values = store.read();
            Object mode = values.get(PREFERENCE), lock = values.get(FORCE_BASE_ISO);
            if ((mode != null && !(mode instanceof String)) || (lock != null && !(lock instanceof Boolean)))
                throw new IllegalArgumentException("Invalid metering preferences");
            return new Options((String) mode, Boolean.TRUE.equals(lock));
        }

        void save(Store store) {
            store.write(PREFERENCE, mode.name(), FORCE_BASE_ISO, forceBaseIso);
        }
    }

    static final class Measurement {
        final AutoExposure requested, actual;
        final int frame;
        final long elapsedNs;

        Measurement(AutoExposure requested, AutoExposure actual, int frame, long elapsedNs) {
            this.requested = requested;
            this.actual = actual;
            this.frame = frame;
            this.elapsedNs = elapsedNs;
        }
    }

    /** How this request was chosen. Its result is recorded separately on MeteredCapture.Probe. */
    static final class Prediction {
        enum Source { SEED, TAIL, ABOVE_WHITE, CLIP_FRACTION, BISECTION, MINIMUM }
        final Source source;
        final double offsetEv; // bounded request relative to the previous delivered exposure

        Prediction(Source source, double offsetEv) {
            this.source = source;
            this.offsetEv = offsetEv;
        }

        boolean adaptive() {
            return source == Source.TAIL || source == Source.ABOVE_WHITE || source == Source.CLIP_FRACTION;
        }
    }

    static final class Search {
        static final int MAX_FRAMES = 12;
        private static final double MIN_JUMP = Math.pow(2.0, 1.0 / 32.0);
        private final ProcessingPolicy policy;
        private final long minTime, maxTime;
        private final int minIso, maxIso;
        private final double minimum, maximum;
        private final long shutterSteps, lastStep;
        private long safeStep = -1, clippedStep;
        private double bestExposure;
        private long requestedStep;
        private int frames;
        private final LongSupplier clock;
        private volatile long budgetNs;
        private long startNs;
        private AutoExposure pending;
        private Measurement best;
        private Prediction prediction = new Prediction(Prediction.Source.SEED, 0);
        private RawHighlightMeter.Stats lastStats;
        private double delivered;
        private long observedStep;
        private boolean inconsistent;

        Search(long minTime, long maxTime, int minIso, int maxIso) {
            this(minTime, maxTime, minIso, maxIso, Long.MAX_VALUE);
        }

        Search(long minTime, long maxTime, int minIso, int maxIso, long budgetNs) {
            this(minTime, maxTime, minIso, maxIso, budgetNs, System::nanoTime);
        }

        Search(long minTime, long maxTime, int minIso, int maxIso, long budgetNs, LongSupplier clock) {
            this(minTime, maxTime, minIso, maxIso, budgetNs, clock, ProcessingPolicy.BALANCED);
        }

        Search(long minTime, long maxTime, int minIso, int maxIso, long budgetNs, LongSupplier clock,
               ProcessingPolicy policy) {
            if (minTime <= 0 || maxTime < minTime || minIso <= 0 || maxIso < minIso || budgetNs <= 0
                    || maxTime - minTime >= Long.MAX_VALUE - (maxIso - minIso))
                throw new IllegalArgumentException("Invalid search bounds");
            this.policy = policy;
            this.budgetNs = Math.min(budgetNs, policy.meterMs() * 1_000_000L);
            this.clock = clock;
            this.minTime = minTime;
            this.maxTime = maxTime;
            this.minIso = minIso;
            this.maxIso = maxIso;
            minimum = minTime * (double) minIso;
            maximum = maxTime * (double) maxIso;
            shutterSteps = maxTime - minTime;
            lastStep = shutterSteps + ((long) maxIso - minIso);
            clippedStep = lastStep + 1;
        }

        AutoExposure start(AutoExposure seed) {
            if (frames != 0 || pending != null) throw new IllegalStateException("Search already started");
            if (seed.shutterNs <= 0 || seed.iso <= 0) throw new IllegalArgumentException("Invalid seed");
            startNs = clock.getAsLong();
            return at(stepFor(seed.shutterNs * (double) seed.iso));
        }

        Measurement best() { return best; }
        Prediction prediction() { return prediction; }
        boolean expired() { return clock.getAsLong() - startNs >= budgetNs; }
        // Charge only long exposures actually submitted. Never restart the scan budget
        // or reserve the worst case for every potential bracket.
        long allowExposure(long timeNs) {
            if (timeNs>125_000_000L) budgetNs+=AutoExposure.manualLimit(timeNs);
            else if (frames>0) return 0;
            return Math.max(1,budgetNs-(clock.getAsLong()-startNs));
        }
        int frames() { return frames; }

        boolean observe(long actualTime, int actualIso, RawHighlightMeter.Stats stats) {
            if (stats.policy == STANDARD || (lastStats != null &&
                    (stats.policy != lastStats.policy || stats.samples != lastStats.samples || stats.cfa != lastStats.cfa)))
                throw new IllegalArgumentException("Inconsistent RAW metering probe");
            boolean improved = observe(actualTime, actualIso, stats.policy.accepts(stats));
            double actual = actualTime * (double) actualIso;
            if (lastStats != null) {
                int direction = Long.compare(requestedStep, observedStep);
                // Repeated line times, inverted delivery or a moving highlight invalidate extrapolation.
                double before = lastStats.normalizedRank(), now = stats.normalizedRank();
                if (direction * (actual - delivered) <= 0 || direction * (now - before) < -0.005)
                    inconsistent = true;
                if (before > 0.05 && now > 0.05 && before < 1 && now < 1) {
                    double response = (now / before) / (actual / delivered);
                    if (response < 0.8 || response > 1.25 || now == before) inconsistent = true;
                }
            }
            lastStats = stats;
            delivered = actual;
            observedStep = requestedStep;
            return improved;
        }

        boolean observe(long actualTime, int actualIso, boolean allowed) {
            if (pending == null) throw new IllegalStateException("No outstanding probe");
            // MeteredCapture validates the native ISO lock. User ISO requests may be quantized.
            if (actualTime <= 0 || actualIso <= 0)
                throw new IllegalArgumentException("Missing exposure");
            AutoExposure requested = pending;
            pending = null;
            frames++;
            if (!allowed) {
                clippedStep = Math.min(clippedStep, requestedStep);
                return false;
            }
            safeStep = Math.max(safeStep, requestedStep);
            double actual = actualTime * (double) actualIso;
            if (actual <= bestExposure) return false;
            bestExposure = actual;
            best = new Measurement(requested, new AutoExposure(actualTime, actualIso),
                    frames, clock.getAsLong() - startNs);
            return true;
        }

        // Retain the normalized-only path for callers without full RAW statistics.
        AutoExposure next(double normalizedRank) { return next(normalizedRank, null); }

        AutoExposure next() {
            if (lastStats == null) throw new IllegalStateException("Missing measured RAW statistics");
            return next(lastStats.normalizedRank(), lastStats);
        }

        private AutoExposure next(double normalizedRank, RawHighlightMeter.Stats stats) {
            if (pending != null || frames == 0) throw new IllegalStateException("Observe the current probe first");
            // An in-flight frame can still win, but never submit another after the deadline.
            if (frames >= MAX_FRAMES || frames >= policy.maxProbes() || expired()) return null;
            if (!Double.isFinite(normalizedRank) || normalizedRank < 0 || normalizedRank > 1)
                throw new IllegalArgumentException("Invalid normalized RAW rank");
            if (safeStep >= 0) {
                long high = Math.min(lastStep, clippedStep - 1);
                if (high <= safeStep) return null;
                double lower = budget(safeStep);
                if (clippedStep <= lastStep && budget(clippedStep) <= lower * policy.bracketRatio) return null;
                if (stats != null) return adaptive(stats, safeStep + 1, high);
                if (clippedStep <= lastStep) return bisect(safeStep + 1, high);
                // RAW rank gives a useful first jump; even that estimate must pass a real capture.
                double growth = Math.max(1.125, 0.999 / Math.max(0.001, normalizedRank));
                return at(Math.min(high, Math.max(safeStep + 1, stepFor(lower * growth))));
            }
            if (requestedStep == 0) return null;
            if (stats != null) {
                if (frames >= 4) return propose(0, Prediction.Source.MINIMUM);
                return adaptive(stats, 0, clippedStep - 1);
            }
            return at(frames >= 4 ? 0 : Math.min(requestedStep - 1, stepFor(budget(requestedStep) * 0.25)));
        }

        private AutoExposure adaptive(RawHighlightMeter.Stats s, long low, long high) {
            if (inconsistent || s.white < 64 || s.tailCode < s.white / 32.0 || s.clipped == s.samples)
                return bisect(low, high);
            boolean safe = s.policy.accepts(s);
            Prediction.Source source;
            double factor;
            if (safe || (s.tailCode > s.white && s.tailCode < s.maxCode)) {
                // Linear RAW in the measured code domain. Leave a small margin for quantization.
                factor = 0.995 * (s.white - 1.0) / s.tailCode;
                factor = safe ? Math.min(8, Math.max(MIN_JUMP, factor))
                              : Math.max(0.125, Math.min(1 / MIN_JUMP, factor));
                source = safe ? Prediction.Source.TAIL : Prediction.Source.ABOVE_WHITE;
            } else {
                // White plateaus hide the excess radiance. Use the worst affected channel
                // only to find a first safe bound. The clipping allowance is always global.
                if (safeStep >= 0) return bisect(low, high);
                double worst = 0;
                for (RawHighlightMeter.Channel c : RawHighlightMeter.Channel.values())
                    if (s.samples(c) != 0) worst = Math.max(worst, s.clipped(c) / (double) s.samples(c));
                factor = worst <= 0.001 ? Math.sqrt(0.5) : worst <= 0.01 ? 0.5 : worst <= 0.25 ? 0.25 : 0.125;
                source = Prediction.Source.CLIP_FRACTION;
            }
            long step = stepFor(delivered * factor);
            if (step < low || step > high) return bisect(low, high);
            return propose(step, source);
        }

        private AutoExposure bisect(long low, long high) {
            double lower = budget(Math.max(0, safeStep)), upper = budget(Math.min(lastStep, clippedStep));
            long middle = stepFor(Math.sqrt(lower * upper));
            return propose(Math.max(low, Math.min(high, middle)), Prediction.Source.BISECTION);
        }

        private AutoExposure propose(long step, Prediction.Source source) {
            prediction = new Prediction(source, delivered == 0 ? 0 : Math.log(budget(step) / delivered) / Math.log(2));
            return at(step);
        }

        // Total order: increase shutter at minimum ISO, then ISO at the shutter limit.
        private long stepFor(double budget) {
            double clamped = Math.max(minimum, Math.min(maximum, budget));
            if (clamped >= maximum) return lastStep;
            if (clamped <= maxTime * (double) minIso)
                return Math.max(0, Math.min(shutterSteps, Math.round(clamped / minIso) - minTime));
            return shutterSteps + (Math.round(clamped / maxTime) - minIso);
        }

        private double budget(long step) {
            return step <= shutterSteps ? (minTime + step) * (double) minIso
                    : maxTime * (double) (step - shutterSteps + minIso);
        }

        private AutoExposure at(long step) {
            requestedStep = step;
            pending = step <= shutterSteps ? new AutoExposure(minTime + step, minIso)
                    : new AutoExposure(maxTime, (int) (step - shutterSteps + minIso));
            return pending;
        }
    }
}
