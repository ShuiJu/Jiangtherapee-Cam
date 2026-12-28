package com.prismraw.camera;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.Map;
import java.util.TreeMap;

/** Image-free, immutable job snapshot. A builder belongs to a single stage owner. */
final class CaptureProvenance {
    static final int MAX_BYTES = 2048;
    private static final String VERSION = "JCP1";
    enum Compute { CPU, GPU, HTP, NPU, MIXED }
    enum NoiseMethod { ISO, TEMPORAL, NEIF, MIXED }

    final String job, physical, route, output, reason;
    final CaptureBudget.Mode mode;
    final AutoExposure requested, actual, probeRequested, probeActual;
    final ExposureMetering policy;
    final ProcessingPolicy processingPolicy;
    final Boolean locked;
    final Sensor raw, probe;
    final Integer probes, bestFrame, jumps, passed, fallbacks;
    final ExposureMetering.Prediction.Source firstJump;
    final Double firstEv;
    final Integer captured, accepted, used;
    final Double overlap, residualPx, sharpness;
    final Integer referenceIndex, geometryReferenceIndex;
    final Double motionP95Px, medianResidual, inlierFraction, exposureEv;
    final NoiseMethod noiseMethod;
    final Double noiseLevel, noiseVariance, noiseExpected, noiseError;
    final CaptureBudget.Backend backend;
    final CaptureBudget.Input input;
    final Compute compute;
    final Boolean cpuFallback;
    final Long negative, highlight, meterNs, captureNs, processNs, exportNs, elapsedNs;
    final Double negativeLoss, highlightLoss;
    private final Map<String, String> fields;

    /** Optional tail of the native processing metrics shared by Nano and Night. */
    static final class Raster {
        static final int LEGACY = 33, EXTENDED = 37;
        final long negative, highlight;
        final double negativeLoss, highlightLoss;

        static Raster read(double[] values) {
            check(values != null && (values.length == LEGACY || values.length == EXTENDED));
            return values.length == LEGACY ? null : new Raster(values);
        }

        private Raster(double[] values) {
            negative = count(values[33]);
            highlight = count(values[34]);
            check(negative + highlight == count(values[16]));
            negativeLoss = values[35];
            highlightLoss = values[36];
            check(Double.isFinite(negativeLoss) && negativeLoss >= 0 && (negativeLoss == 0) == (negative == 0));
            check(Double.isFinite(highlightLoss) && highlightLoss >= 0 && (highlightLoss == 0) == (highlight == 0));
        }

        private static long count(double n) {
            check(n >= 0 && n <= (1L << 53) && n == Math.rint(n));
            return (long) n;
        }
    }

    static final class Sensor {
        final RawLayout.Cfa cfa;
        final Integer white;
        final Long samples;
        private final long[] clips;
        private final double[] black;

        private Sensor(RawLayout.Cfa cfa, Integer white, Long samples, long[] clips, double[] black) {
            this.cfa = cfa;
            this.white = white;
            this.samples = samples;
            this.clips = clips;
            this.black = black;
        }

        Long clipped(RawHighlightMeter.Channel c) { return clips == null ? null : clips[c.ordinal()]; }
        Double black(RawHighlightMeter.Channel c) { return black == null ? null : black[c.ordinal()]; }
    }

    static Builder begin(CaptureIdentity id, String route, String output, CaptureBudget.Mode mode) {
        return new Builder().put("job", id.generation + "." + id.openRequest + "." + id.shot)
                .text("physical", id.physicalId).text("route", route).text("output", output).put("mode", mode);
    }

    Builder toBuilder() {
        Builder b = new Builder();
        b.values.putAll(fields);
        return b;
    }

    static final class Builder {
        private final Map<String, String> values = new TreeMap<>();

        private Builder put(String key, Object value) {
            if (value == null) values.remove(key);
            else values.put(key, value.toString());
            return this;
        }

        private Builder text(String key, String value) {
            if (value == null) return put(key, null);
            check(!value.isEmpty() && value.length() <= 256 && StandardCharsets.UTF_8.newEncoder().canEncode(value));
            return put(key, Base64.getUrlEncoder().withoutPadding().encodeToString(value.getBytes(StandardCharsets.UTF_8)));
        }

        private Builder exposure(String key, AutoExposure e) {
            return put(key, e == null ? null : e.shutterNs + "," + e.iso);
        }

        Builder capture(AutoExposure requested, AutoExposure actual) {
            return exposure("request", requested).exposure("actual", actual);
        }

        Builder policy(ExposureMetering mode, Boolean locked) {
            return put("policy", mode).put("lock", locked);
        }

        Builder processingPolicy(ProcessingPolicy selected) {
            return put(ProcessingPolicy.KEY, selected);
        }

        Builder raw(RawLayout.Cfa cfa, Integer white, Long samples, long[] clips, double[] black) {
            return sensor("raw", cfa, white, samples, clips, black);
        }

        Builder raw(RawHighlightMeter.Stats stats, double[] black) {
            return sensor("raw", stats, black);
        }

        private Builder sensor(String prefix, RawHighlightMeter.Stats stats, double[] black) {
            long[] counts = new long[4];
            for (RawHighlightMeter.Channel c : RawHighlightMeter.Channel.values())
                counts[c.ordinal()] = stats.clipped(c);
            return sensor(prefix, stats.cfa, stats.white, stats.samples, counts, black);
        }

        private Builder sensor(String prefix, RawLayout.Cfa cfa, Integer white, Long samples,
                               long[] clips, double[] black) {
            check((clips == null || clips.length == 4) && (black == null || black.length == 4));
            put(prefix + "Cfa", cfa).put(prefix + "White", white).put(prefix + "Sites", samples);
            put(prefix + "Clips", clips == null ? null : clips[0]+","+clips[1]+","+clips[2]+","+clips[3]);
            return put(prefix + "Black", black == null ? null : black[0]+","+black[1]+","+black[2]+","+black[3]);
        }

        // A burst can reproduce a probe exposure without reproducing its clipping counts.
        Builder metering(MeteredCapture.Diagnostics d) {
            policy(d.options.mode, d.options.forceBaseIso).processingPolicy(d.policy);
            put("meterNs", d.elapsedNs).put("probes", d.probes.size());
            int jumps = 0, passed = 0, fallbacks = 0;
            ExposureMetering.Prediction first = null;
            for (MeteredCapture.Probe p : d.probes) {
                if (p.prediction.adaptive()) {
                    if (first == null) first = p.prediction;
                    jumps++;
                    if (p.accepted) passed++;
                } else if (p.prediction.source != ExposureMetering.Prediction.Source.SEED) fallbacks++;
            }
            put("jumps", jumps).put("passed", passed).put("fallbacks", fallbacks);
            put("firstJump", first == null ? null : first.source).put("firstEv", first == null ? null : first.offsetEv);
            put("best", d.best == null ? null : d.best.frame);
            exposure("probeRequest", d.best == null ? null : d.best.requested);
            exposure("probeActual", d.best == null ? null : d.best.actual);
            if (d.best != null) {
                MeteredCapture.Probe winner=d.probes.get(d.best.frame-1);
                double[] black=winner.black==null ? null : new double[4];
                if (black!=null) for (int i=0;i<4;i++) black[i]=winner.black.levels[i];
                sensor("probe",winner.stats,black);
            } else sensor("probe", null, null, null, null, null);
            if (d.failure != null) reason(d.failure.name());
            return this;
        }

        Builder registration(Integer captured, Integer accepted, Integer used,
                             Double overlap, Double residualPx, Double sharpness) {
            return put("captured", captured).put("accepted", accepted).put("used", used)
                    .put("overlap", overlap).put("residualPx", residualPx).put("sharpness", sharpness);
        }

        Builder quality(Integer referenceIndex, Integer geometryReferenceIndex, Double motionP95Px,
                        Double medianResidual, Double inlierFraction, Double exposureEv) {
            return put("referenceIndex", referenceIndex).put("geometryReferenceIndex", geometryReferenceIndex)
                    .put("motionP95Px", motionP95Px).put("medianResidual", medianResidual)
                    .put("inlierFraction", inlierFraction).put("exposureEv", exposureEv);
        }

        Builder noise(NoiseMethod method, Double level, Double variance, Double expected) {
            return put("noiseMethod", method).put("noiseLevel", level)
                    .put("noiseVariance", variance).put("noiseExpected", expected);
        }

        Builder processing(CaptureBudget.Backend backend, CaptureBudget.Input input,
                           Compute compute, Boolean cpuFallback) {
            return put("backend", backend).put("input", input).put("compute", compute).put("cpuFallback", cpuFallback);
        }

        Builder raster(Long negative, Long highlight) {
            return put("negative", negative).put("highlight", highlight)
                    .put("negativeLoss", null).put("highlightLoss", null);
        }

        Builder raster(double[] nativeMetrics) {
            Raster r = Raster.read(nativeMetrics);
            if (r == null) return raster(null, null);
            return raster(r.negative, r.highlight).put("negativeLoss", r.negativeLoss)
                    .put("highlightLoss", r.highlightLoss);
        }

        Builder timings(Long captureNs, Long processNs, Long exportNs, Long elapsedNs) {
            return put("captureNs", captureNs).put("processNs", processNs)
                    .put("exportNs", exportNs).put("elapsedNs", elapsedNs);
        }

        Builder reason(String reason) { return text("reason", reason); }
        CaptureProvenance build() { return new CaptureProvenance(new Reader(values)); }
    }

    private CaptureProvenance(Reader r) {
        job = r.get("job");
        if (job != null) {
            String[] parts = job.split("\\.", -1);
            check(parts.length == 3);
            Integer.parseInt(parts[0]);
            Integer.parseInt(parts[1]);
            Long.parseLong(parts[2]);
        }
        physical = r.text("physical");
        route = r.text("route");
        output = r.text("output");
        reason = r.text("reason");
        mode = r.choice("mode", CaptureBudget.Mode.class);
        requested = r.exposure("request");
        actual = r.exposure("actual");
        policy = r.choice("policy", ExposureMetering.class);
        processingPolicy = r.choice(ProcessingPolicy.KEY, ProcessingPolicy.class);
        locked = r.flag("lock");
        raw = r.sensor("raw");
        probe = r.sensor("probe");
        probeRequested = r.exposure("probeRequest");
        probeActual = r.exposure("probeActual");
        int max = ExposureMetering.Search.MAX_FRAMES;
        probes = r.integer("probes", 0, max);
        bestFrame = r.integer("best", 1, max);
        jumps = r.integer("jumps", 0, max - 1);
        passed = r.integer("passed", 0, max - 1);
        fallbacks = r.integer("fallbacks", 0, max - 1);
        firstJump = r.choice("firstJump", ExposureMetering.Prediction.Source.class);
        firstEv = r.number("firstEv", -128, 128);
        check(atMost(bestFrame, probes) && atMost(passed, jumps));
        if (probes != null && jumps != null && fallbacks != null)
            check(jumps + fallbacks == Math.max(0, probes - 1));
        captured = r.integer("captured", 0, Integer.MAX_VALUE);
        accepted = r.integer("accepted", 0, Integer.MAX_VALUE);
        used = r.integer("used", 0, Integer.MAX_VALUE);
        check(atMost(used, accepted) && atMost(accepted, captured) && atMost(used, captured));
        overlap = r.number("overlap", 0, 1);
        residualPx = r.number("residualPx", 0, Double.MAX_VALUE);
        sharpness = r.number("sharpness", 0, Double.MAX_VALUE);
        int last = captured == null ? Integer.MAX_VALUE : captured - 1;
        referenceIndex = r.integer("referenceIndex", 0, last);
        geometryReferenceIndex = r.integer("geometryReferenceIndex", 0, last);
        motionP95Px = r.number("motionP95Px", 0, Double.MAX_VALUE);
        medianResidual = r.number("medianResidual", 0, 1);
        inlierFraction = r.number("inlierFraction", 0, 1);
        exposureEv = r.number("exposureEv", -128, 128);
        noiseMethod = r.choice("noiseMethod", NoiseMethod.class);
        noiseLevel = r.number("noiseLevel", 0, 1);
        noiseVariance = r.number("noiseVariance", 0, Double.MAX_VALUE);
        noiseExpected = r.number("noiseExpected", 0, Double.MAX_VALUE);
        noiseError = noiseVariance == null || noiseExpected == null ? null : noiseVariance - noiseExpected;
        backend = r.choice("backend", CaptureBudget.Backend.class);
        input = r.choice("input", CaptureBudget.Input.class);
        compute = r.choice("compute", Compute.class);
        cpuFallback = r.flag("cpuFallback");
        negative = r.count("negative");
        highlight = r.count("highlight");
        negativeLoss = r.number("negativeLoss", 0, Double.MAX_VALUE);
        highlightLoss = r.number("highlightLoss", 0, Double.MAX_VALUE);
        check(negativeLoss == null || (negative != null && (negativeLoss == 0) == (negative == 0)));
        check(highlightLoss == null || (highlight != null && (highlightLoss == 0) == (highlight == 0)));
        meterNs = r.count("meterNs");
        captureNs = r.count("captureNs");
        processNs = r.count("processNs");
        exportNs = r.count("exportNs");
        elapsedNs = r.count("elapsedNs");
        fields = r.known;
        check(encode().length() <= MAX_BYTES);
    }

    private static boolean atMost(Integer a, Integer b) { return a == null || b == null || a <= b; }

    private static void check(boolean valid) {
        if (!valid) throw new IllegalArgumentException("Invalid capture provenance");
    }

    /** Sorted ASCII fields and a mandatory end marker for detection of truncated records. */
    String encode() {
        StringBuilder line = new StringBuilder(VERSION);
        fields.forEach((k, v) -> line.append('|').append(k).append('=').append(v));
        return line.append("|end").toString();
    }

    static CaptureProvenance decode(String line) {
        check(line != null && line.length() <= MAX_BYTES && line.startsWith(VERSION + "|") && line.endsWith("|end"));
        Map<String, String> values = new TreeMap<>();
        String[] parts = line.split("\\|", -1);
        for (int i = 1; i < parts.length - 1; ++i) {
            int eq = parts[i].indexOf('=');
            check(eq > 0);
            String key = parts[i].substring(0, eq), value = parts[i].substring(eq + 1);
            check(key.matches("[A-Za-z][A-Za-z0-9_]*") && value.matches("[!-~]+"));
            check(values.put(key, value) == null);
        }
        return new CaptureProvenance(new Reader(values));
    }

    // Decode only known keys. The snapshot never aliases the builder's mutable map or a caller's arrays.
    private static final class Reader {
        final Map<String, String> source, known = new TreeMap<>();
        Reader(Map<String, String> source) { this.source = source; }
        String get(String key) {
            String value = source.get(key);
            if (value != null) known.put(key, value);
            return value;
        }
        String text(String key) {
            String value = get(key);
            if (value == null) return null;
            String decoded = new String(Base64.getUrlDecoder().decode(value), StandardCharsets.UTF_8);
            check(decoded.length() <= 256 && Base64.getUrlEncoder().withoutPadding()
                    .encodeToString(decoded.getBytes(StandardCharsets.UTF_8)).equals(value));
            return decoded;
        }
        <E extends Enum<E>> E choice(String key, Class<E> type) {
            String value = get(key);
            return value == null ? null : Enum.valueOf(type, value);
        }
        Boolean flag(String key) {
            String value = get(key);
            if (value == null) return null;
            check(value.equals("true") || value.equals("false"));
            return Boolean.valueOf(value);
        }
        Long count(String key) {
            String value = get(key);
            if (value == null) return null;
            long n = Long.parseLong(value);
            check(n >= 0);
            return n;
        }
        Integer integer(String key, int min, int max) {
            Long n = count(key);
            if (n == null) return null;
            check(n >= min && n <= max);
            return n.intValue();
        }
        Double number(String key, double min, double max) {
            String value = get(key);
            if (value == null) return null;
            double n = Double.parseDouble(value);
            check(Double.isFinite(n) && n >= min && n <= max);
            return n;
        }
        AutoExposure exposure(String key) {
            String value = get(key);
            if (value == null) return null;
            String[] pair = value.split(",", -1);
            check(pair.length == 2);
            long time = Long.parseLong(pair[0]);
            int iso = Integer.parseInt(pair[1]);
            check(time > 0 && iso > 0);
            return new AutoExposure(time, iso);
        }
        Sensor sensor(String prefix) {
            RawLayout.Cfa cfa = choice(prefix + "Cfa", RawLayout.Cfa.class);
            Integer white = integer(prefix + "White", 1, 65535);
            Long samples = count(prefix + "Sites");
            check(samples == null || samples > 0);
            String counts = get(prefix + "Clips"), levels = get(prefix + "Black");
            if (cfa == null && white == null && samples == null && counts == null && levels == null) return null;
            long[] clips = null;
            double[] black = null;
            if (counts != null) {
                String[] parts = counts.split(",", -1);
                check(parts.length == 4);
                clips = new long[4];
                long remaining = samples == null ? Long.MAX_VALUE : samples;
                for (int i = 0; i < 4; ++i) {
                    clips[i] = Long.parseLong(parts[i]);
                    check(clips[i] >= 0 && clips[i] <= remaining);
                    remaining -= clips[i];
                }
            }
            if (levels != null) {
                String[] parts = levels.split(",", -1);
                check(parts.length == 4);
                black = new double[4];
                for (int i = 0; i < 4; ++i) {
                    black[i] = Double.parseDouble(parts[i]);
                    check(Double.isFinite(black[i]) && black[i] >= 0 && black[i] < (white == null ? 65536 : white));
                }
            }
            return new Sensor(cfa, white, samples, clips, black);
        }
    }
}
