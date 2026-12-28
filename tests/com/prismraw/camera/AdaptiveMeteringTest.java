package com.prismraw.camera;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.EnumSet;
import java.util.HashSet;
import java.util.Set;
import java.util.concurrent.atomic.AtomicLong;
import static com.prismraw.camera.ExposureMetering.*;
import static com.prismraw.camera.ExposureMetering.Prediction.Source;

/** The oracle counts generated sensor codes directly, independently of scan(), rank and Search. */
public final class AdaptiveMeteringTest {
    private static final int WHITE = 4000, SITES = 10000, MIN_ISO = 50, MAX_TIME = 512;
    private static final class Scene {
        final RawLayout layout;
        final ByteBuffer raw = ByteBuffer.allocate(2 * SITES).order(ByteOrder.LITTLE_ENDIAN);
        final int spots, boundary, line, gainStep, ceiling, noise;

        Scene(int boundary, int spots, RawLayout.Cfa cfa, int line, int gainStep, int ceiling, int noise)
                throws IOException {
            this.boundary = boundary;
            this.spots = spots;
            this.line = line;
            this.gainStep = gainStep;
            this.ceiling = ceiling;
            this.noise = noise;
            layout = new RawLayout(RawLayout.Format.RAW_SENSOR, cfa, 100, 100, 200, 2,
                    0, 0, 100, 100, WHITE, 4095);
        }

        AutoExposure deliver(AutoExposure request) {
            return new AutoExposure(Math.max(1, request.shutterNs / line * line),
                    request.iso / gainStep * gainStep);
        }

        int count(AutoExposure actual, boolean write) {
            long energy = actual.shutterNs * actual.iso;
            int clipped = 0;
            for (int i = 0; i < SITES; i++) {
                int c = ((i & 1) | ((i / 100 & 1) << 1)) ^ layout.cfa.redPhase;
                int black = 32 + c * 11;
                double radiance = i >= spots ? 0.16 : i == 0 ? 1.22 : 1 - c * 0.04;
                int jitter = noise == 0 ? 0 : (int) ((31 * i + 7 * energy) % (noise * 2 + 1)) - noise;
                int code = Math.min(ceiling, black + jitter + (int) Math.round(
                        (WHITE - black) * radiance * energy / (boundary * (double) MIN_ISO)));
                if (code >= WHITE) clipped++;
                if (write) raw.putShort(i * 2, (short) code);
            }
            return clipped;
        }

        long exhaustive(ExposureMetering policy, int maxIso) {
            long best = 0;
            for (int i = 1; i <= MAX_TIME + maxIso - MIN_ISO; i++) {
                AutoExposure actual = deliver(new AutoExposure(Math.min(i, MAX_TIME),
                        MIN_ISO + Math.max(i - MAX_TIME, 0)));
                if (count(actual, false) <= (policy == STRICT ? 0 : 1))
                    best = Math.max(best, actual.shutterNs * actual.iso);
            }
            return best;
        }
    }

    private static final class Run {
        int probes;
        long best;
        final StringBuilder trace = new StringBuilder();
        final EnumSet<Source> sources = EnumSet.noneOf(Source.class);
    }

    private static Run sweep(Scene scene, ExposureMetering policy, int seed, int maxIso, boolean adaptive)
            throws IOException {
        return sweep(scene, policy, seed, maxIso, adaptive, null);
    }

    private static Run sweep(Scene scene, ExposureMetering policy, int seed, int maxIso, boolean adaptive,
                             ProcessingPolicy settings) throws IOException {
        Search search = settings == null ? new Search(1, MAX_TIME, MIN_ISO, maxIso)
                : new Search(1, MAX_TIME, MIN_ISO, maxIso, Long.MAX_VALUE, () -> 0L, settings);
        Run run = new Run();
        Set<Long> seen = new HashSet<>();
        AutoExposure request = search.start(new AutoExposure(seed, MIN_ISO));
        while (request != null) {
            assert request.shutterNs >= 1 && request.shutterNs <= MAX_TIME;
            assert request.iso >= MIN_ISO && request.iso <= maxIso;
            assert request.iso == MIN_ISO || request.shutterNs == MAX_TIME;
            assert seen.add(request.shutterNs * request.iso) : "repeated request";
            Prediction prediction = search.prediction();
            assert Double.isFinite(prediction.offsetEv);
            run.sources.add(prediction.source);
            AutoExposure actual = scene.deliver(request);
            int clips = scene.count(actual, true);
            RawHighlightMeter.Stats stats = RawHighlightMeter.scan(scene.raw, scene.layout, policy);
            boolean safe = clips <= (policy == STRICT ? 0 : 1);
            assert stats.clipped == clips && policy.accepts(stats) == safe;
            run.trace.append(prediction.source).append('/').append(request.shutterNs).append('@')
                    .append(request.iso).append('=').append(clips).append(' ');
            boolean improved = adaptive ? search.observe(actual.shutterNs, actual.iso, stats)
                    : search.observe(actual.shutterNs, actual.iso, safe);
            long energy = actual.shutterNs * actual.iso;
            assert improved == (safe && energy > run.best);
            if (improved) {
                run.best = energy;
                assert search.best().frame == search.frames() && search.best().requested == request;
            }
            assert (search.best() == null ? 0 : search.best().actual.shutterNs * search.best().actual.iso) == run.best;
            request = adaptive ? search.next() : search.next(stats.normalizedRank());
        }
        run.probes = search.frames();
        assert run.probes <= 12;
        return run;
    }

    private static void comparisons() throws IOException {
        int adaptive = 0, original = 0, cases = 0;
        int[] probes = new int[ProcessingPolicy.values().length];
        double[] worstEv = new double[probes.length];
        EnumSet<Source> used = EnumSet.noneOf(Source.class);
        Scene[] scenes = {
            new Scene(276, 1, RawLayout.Cfa.RGGB, 1, 1, WHITE, 0),
            new Scene(363, 2, RawLayout.Cfa.GRBG, 1, 1, 65535, 0),
            new Scene(295, 39, RawLayout.Cfa.GBRG, 2, 1, WHITE, 3),
            new Scene(255, 6000, RawLayout.Cfa.BGGR, 4, 1, WHITE, 7),
            new Scene(876, 512, RawLayout.Cfa.RGGB, 4, 5, 65535, 0)
        };
        for (Scene scene : scenes) for (ExposureMetering mode : new ExposureMetering[]{STRICT, HIGHLIGHT}) {
            int maxIso = scene.boundary > MAX_TIME ? 100 : MIN_ISO;
            long optimum = scene.exhaustive(mode, maxIso);
            for (int seed : new int[]{80, 510}) {
                Run run = sweep(scene, mode, seed, maxIso, true);
                Run baseline = sweep(scene, mode, seed, maxIso, false);
                for (ProcessingPolicy p : ProcessingPolicy.values()) {
                    Run measured = sweep(scene, mode, seed, maxIso, true, p);
                    assert measured.probes <= p.maxProbes() && measured.best > 0 && measured.best <= optimum;
                    if (p == ProcessingPolicy.BALANCED) assert run.trace.toString().equals(measured.trace.toString());
                    if (p == ProcessingPolicy.QUALITY) assert measured.best >= run.best;
                    probes[p.ordinal()] += measured.probes;
                    double gap = Math.log((double) optimum / measured.best) / Math.log(2);
                    worstEv[p.ordinal()] = Math.max(worstEv[p.ordinal()], gap);
                }
                assert run.best > 0 && run.best <= optimum;
                assert optimum <= run.best * Math.pow(2, 1.0 / 32) + scene.line * MIN_ISO
                        : mode + " " + run.best + "/" + optimum + " " + run.trace;
                used.addAll(run.sources);
                adaptive += run.probes;
                original += baseline.probes;
                cases++;
            }
        }
        assert used.containsAll(EnumSet.of(Source.ABOVE_WHITE, Source.TAIL, Source.CLIP_FRACTION, Source.BISECTION));
        assert adaptive < original : adaptive + " vs " + original;
        System.out.println("Adaptive RAW " + cases + " sweeps: " + adaptive + " probes vs " + original + " normalized-only");
        for (ProcessingPolicy p : ProcessingPolicy.values())
            System.out.printf(java.util.Locale.ROOT, "%s: %d probes, worst exposure gap %.5f EV%n",
                    p, probes[p.ordinal()], worstEv[p.ordinal()]);
    }

    private static void extremes() throws IOException {
        Scene dark = new Scene(1000000, 0, RawLayout.Cfa.GBRG, 1, 1, WHITE, 0);
        Run a = sweep(dark, STRICT, 1, 100, true);
        assert a.best == MAX_TIME * 100 && a.sources.contains(Source.BISECTION) : a.trace;
        assert a.trace.toString().equals(sweep(dark, STRICT, 1, 100, true).trace.toString());
        Scene saturated = new Scene(1, SITES, RawLayout.Cfa.GBRG, 1, 1, WHITE, 0);
        for (int i = 0; i < SITES * 2; i += 2) saturated.raw.putShort(i, (short) WHITE);
        RawHighlightMeter.Stats clipped = RawHighlightMeter.scan(saturated.raw, saturated.layout, STRICT);
        Search all = new Search(1, MAX_TIME, 50, 100);
        AutoExposure p = all.start(new AutoExposure(MAX_TIME, 100));
        long minimum = Long.MAX_VALUE;
        while (p != null) {
            minimum = p.shutterNs * p.iso;
            assert !all.observe(p.shutterNs, p.iso, clipped);
            p = all.next();
        }
        assert minimum == 50 && all.best() == null && all.frames() <= 5;

        AtomicLong clock = new AtomicLong();
        Search noisy = new Search(1, MAX_TIME, 50, 50, 5, clock::get);
        noisy.start(new AutoExposure(100, 50));
        dark.raw.putShort(0, (short) 1900);
        assert noisy.observe(100, 50, RawHighlightMeter.scan(dark.raw, dark.layout, STRICT));
        assert noisy.next().shutterNs > 100;
        dark.raw.putShort(0, (short) 800);
        assert !noisy.observe(97, 50, RawHighlightMeter.scan(dark.raw, dark.layout, STRICT));
        assert noisy.next() != null && noisy.prediction().source == Source.BISECTION;
        clock.set(5);
        assert !noisy.observe(390, 50, clipped);
        assert noisy.next() == null && noisy.best().actual.shutterNs == 100;
    }

    public static void main(String[] args) throws Exception {
        comparisons();
        extremes();
        System.out.println("AdaptiveMeteringTest passed");
    }
}
