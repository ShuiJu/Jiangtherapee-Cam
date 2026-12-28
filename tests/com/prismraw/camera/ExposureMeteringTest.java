package com.prismraw.camera;

import java.util.concurrent.atomic.AtomicLong;

public final class ExposureMeteringTest {
    private static void check(boolean condition, String reason) {
        if (!condition) throw new AssertionError(reason);
    }

    private static void search() {
        ExposureMetering.Search exposure = new ExposureMetering.Search(100, 60000, 50, 50);
        AutoExposure candidate = exposure.start(new AutoExposure(30000, 50));
        long brightest = 0;
        while (candidate != null) {
            check(candidate.iso == 50, "force native sensitivity across all probes");
            // Approximate a sensor that quantizes shutter down to its line time.
            long actual = candidate.shutterNs / 100 * 100;
            if (exposure.observe(actual, 50, actual < 10100)) brightest = actual;
            candidate = exposure.next(Math.min(1, actual / 10100.0));
        }
        check(brightest >= 9800 && brightest < 10100, "find safe actual exposure near saturation");

        exposure = new ExposureMetering.Search(100, 60000, 50, 3200);
        candidate = exposure.start(new AutoExposure(60000, 3200));
        long darkest = Long.MAX_VALUE;
        while (candidate != null) {
            darkest = Math.min(darkest, candidate.shutterNs * candidate.iso);
            check(!exposure.observe(candidate.shutterNs, candidate.iso, false), "never select a clipped probe");
            candidate = exposure.next(1);
        }
        check(darkest == 5000 && exposure.frames() <= ExposureMetering.Search.MAX_FRAMES, "test physical minimum before refusing");

        exposure = new ExposureMetering.Search(20, 100, 25, 30);
        candidate = exposure.start(new AutoExposure(100, 30));
        int bestIso = 0;
        while (candidate != null) {
            if (exposure.observe(candidate.shutterNs, candidate.iso, candidate.iso < 28)) bestIso = candidate.iso;
            candidate = exposure.next(Math.min(1, candidate.iso / 28.0));
        }
        check(bestIso == 27, "rounded ISO must not repeat a bound or stop before the last safe step");
    }

    private static void limitsAndMeasurements() {
        AtomicLong clock = new AtomicLong(1000);
        ExposureMetering.Search search = new ExposureMetering.Search(10, 1000, 50, 400, 25, clock::get);
        AutoExposure first = search.start(new AutoExposure(120, 50));
        check(search.observe(110, 50, true), "first safe measurement");
        AutoExposure second = search.next(0.5);
        check(second.shutterNs > first.shutterNs, "grow exposure while safe");
        clock.addAndGet(25);
        check(!search.observe(100, 50, true), "a brighter request may deliver a darker result");
        check(search.expired() && search.next(0.5) == null, "deadline blocks new probes");
        ExposureMetering.Measurement best = search.best();
        check(best.requested == first && best.actual.shutterNs == 110 && best.frame == 1,
                "retain requested and measured values together");

        search = new ExposureMetering.Search(1, 1000000, 50, 50);
        AutoExposure p = search.start(new AutoExposure(1, 50));
        while (p != null) {
            search.observe(p.shutterNs, p.iso, true);
            p = search.next(1);
        }
        check(search.frames() == 12, "progressive search must stop at the frame budget");

        search = new ExposureMetering.Search(1, 100000, 50, 50);
        p = search.start(new AutoExposure(50000, 50));
        while (p != null) {
            search.observe(p.shutterNs, p.iso, p.shutterNs < 50500);
            p = search.next(1);
        }
        check(search.frames() < 12 && search.best().actual.shutterNs >= 50000,
                "stop refining within 1/32 EV");
    }

    public static void main(String[] args) {
        search();
        limitsAndMeasurements();
        ExposureMetering.Options options = new ExposureMetering.Options("STRICT", true);
        check(options.mode == ExposureMetering.STRICT && options.forceBaseIso, "stored options");
        check(ExposureMetering.read(null) == ExposureMetering.STANDARD
                && ExposureMetering.read("unknown") == ExposureMetering.STANDARD, "safe default");
        check(ExposureMetering.HIGHLIGHT.allowedClipped(9999) == 0
                && ExposureMetering.HIGHLIGHT.allowedClipped(19999) == 1
                && ExposureMetering.STRICT.allowedClipped(1000000) == 0, "clipping limits");
        System.out.println("ExposureMeteringTest passed");
    }
}
