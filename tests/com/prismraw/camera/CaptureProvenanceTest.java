package com.prismraw.camera;

import java.nio.charset.StandardCharsets;
import java.util.Collections;
import static com.prismraw.camera.CaptureProvenance.*;
import static com.prismraw.camera.RawHighlightMeter.Channel.*;

public final class CaptureProvenanceTest {
    private static void reject(Runnable action) {
        try { action.run(); throw new AssertionError("Invalid record accepted"); }
        catch (IllegalArgumentException expected) {}
    }

    private static void roundTrip() {
        String physical = "84|=\u591c\n", route = "CAMERA2.1:0" + physical;
        CaptureIdentity id = new CaptureIdentity(7, 3, new Object(), physical, 81, 12345678901L, 9);
        long[] clips = {0, 7, 23, 1};
        double[] black = {64.25, 63.5, 65, 66};
        Builder admission = begin(id, route, "large/50 MP", CaptureBudget.Mode.NANO)
                .policy(ExposureMetering.HIGHLIGHT, true);
        CaptureProvenance early = admission.build();
        CaptureProvenance measured = admission.capture(new AutoExposure(10005000, 50), new AutoExposure(10000000, 50))
                .raw(RawLayout.Cfa.GRBG, 4095, 50000000L, clips, black).build();
        clips[2] = -1;
        black[0] = Double.NaN;
        admission.reason("later failure");
        CaptureProvenance end = measured.toBuilder().registration(20, 18, 16, 0.97, 1.25, 41.75)
                .quality(7, 0, 3.5, .017, .88, -.12)
                .noise(NoiseMethod.NEIF, .18, 2.1e-5, 2e-5)
                .processing(CaptureBudget.Backend.WINDOWED_V1, CaptureBudget.Input.FULL, Compute.CPU, true)
                .raster(3L, 0L).timings(31L, 44L, 25L, 100L).build();
        String line = end.encode();
        CaptureProvenance copy = decode(line);
        assert copy.encode().equals(line) && copy.toBuilder().build().encode().equals(line);
        assert line.indexOf('\n') < 0 && line.getBytes(StandardCharsets.UTF_8).length == line.length();
        assert line.length() < MAX_BYTES;
        assert copy.job.equals("7.3.12345678901") && copy.physical.equals(physical) && copy.route.equals(route);
        assert copy.output.equals("large/50 MP") && copy.mode == CaptureBudget.Mode.NANO;
        assert copy.requested.shutterNs == 10005000 && copy.actual.shutterNs == 10000000 && copy.actual.iso == 50;
        assert copy.policy == ExposureMetering.HIGHLIGHT && copy.locked;
        assert copy.raw.cfa == RawLayout.Cfa.GRBG && copy.raw.white == 4095 && copy.raw.samples == 50000000;
        assert copy.raw.clipped(RED) == 0 && copy.raw.clipped(GREEN_RED_ROW) == 7
                && copy.raw.clipped(GREEN_BLUE_ROW) == 23 && copy.raw.clipped(BLUE) == 1;
        assert copy.raw.black(RED) == 64.25 && copy.raw.black(GREEN_RED_ROW) == 63.5;
        assert copy.captured == 20 && copy.accepted == 18 && copy.used == 16;
        assert copy.overlap == 0.97 && copy.residualPx == 1.25 && copy.sharpness == 41.75;
        assert copy.referenceIndex == 7 && copy.geometryReferenceIndex == 0 && copy.motionP95Px == 3.5;
        assert copy.medianResidual == .017 && copy.inlierFraction == .88 && copy.exposureEv == -.12;
        assert copy.noiseMethod == NoiseMethod.NEIF && copy.noiseLevel == .18 && copy.noiseVariance == 2.1e-5;
        assert copy.noiseExpected == 2e-5 && Math.abs(copy.noiseError - 1e-6) < 1e-18;
        assert copy.compute == Compute.CPU && copy.cpuFallback && copy.backend == CaptureBudget.Backend.WINDOWED_V1
                && copy.input == CaptureBudget.Input.FULL;
        assert copy.negative == 3 && copy.highlight == 0 && copy.captureNs == 31 && copy.processNs == 44
                && copy.exportNs == 25 && copy.elapsedNs == 100 && copy.reason == null;
        assert early.raw == null && early.actual == null && measured.used == null && measured.reason == null;
        assert decode(line.replace("|end", "|futureMetric=3.5|end")).encode().equals(line);
        for (int i = 0; i < line.length(); ++i) {
            String truncated = line.substring(0, i);
            reject(() -> decode(truncated));
        }
    }

    private static void rasterMetrics() {
        double[] values = new double[37];
        values[16] = 5;
        values[33] = 2;
        values[34] = 3;
        values[35] = .375;
        values[36] = 1.375;
        CaptureProvenance end = decode(new Builder().raster(values).build().encode());
        assert end.negative == 2 && end.highlight == 3 && end.negativeLoss == .375 && end.highlightLoss == 1.375;
        CaptureProvenance legacy = end.toBuilder().raster(java.util.Arrays.copyOf(values, 33)).build();
        assert legacy.negative == null && legacy.highlight == null && legacy.negativeLoss == null && legacy.highlightLoss == null;
        assert new Builder().raster(new double[37]).build().negativeLoss == 0;
        reject(() -> new Builder().raster(new double[36]));
        for (int i = 33; i < 37; i++) {
            double[] broken = values.clone();
            broken[i] = Double.NaN;
            reject(() -> new Builder().raster(broken));
        }
        values[16] = 4;
        reject(() -> new Builder().raster(values));
        values[33] = 1.5;
        values[34] = 2.5;
        reject(() -> new Builder().raster(values));
    }

    private static void sparseAndInvalid() {
        CaptureProvenance empty = decode("JCP1|end");
        assert empty.mode == null && empty.job == null && empty.probe == null && empty.raw == null
                && empty.locked == null && empty.negative == null && empty.probes == null;
        CaptureProvenance night = decode("JCP1|mode=NIGHT|compute=HTP|lock=false|end");
        assert night.compute == Compute.HTP && !night.locked && night.cpuFallback == null && night.input == null;
        assert night.referenceIndex == null && night.medianResidual == null && night.noiseMethod == null;
        assert night.toBuilder().noise(NoiseMethod.ISO, .18, 1e-4, null).build().noiseError == null;
        String refusal = "PEAK_MEMORY | required=1000\navailable=2";
        assert decode(night.toBuilder().reason(refusal).build().encode()).reason.equals(refusal);
        reject(() -> decode(null));
        for (String bad : new String[]{"", "JCP2|end", "JCP1|mode=NIGHT", "JCP1|end\n", "JCP1||end",
                "JCP1|mode=NANO|mode=NIGHT|end", "JCP1|lock=1|end", "JCP1|mode=UNKNOWN|end",
                "JCP1|rawWhite=0|end", "JCP1|rawBlack=0,1,2,NaN|end", "JCP1|probes=13|end",
                "JCP1|overlap=Infinity|end", "JCP1|passed=2|jumps=1|end", "JCP1|actual=100,0|end",
                "JCP1|captured=20|referenceIndex=20|end", "JCP1|geometryReferenceIndex=-1|end",
                "JCP1|medianResidual=1.2|end", "JCP1|inlierFraction=NaN|end", "JCP1|motionP95Px=-1|end",
                "JCP1|noiseVariance=-1|end", "JCP1|noiseMethod=X|end", "JCP1|noiseLevel=2|end",
                "JCP1|highlightLoss=1|end", "JCP1|negative=0|negativeLoss=0.1|end",
                "JCP1|elapsedNs=-1|end", "JCP1|reason=_w|end", "JCP1|rawClips=1,2,3|end",
                "JCP1|rawClips=9223372036854775807,1,0,0|end", "JCP1|rawSites=3|rawClips=1,2,1,0|end"})
            reject(() -> decode(bad));
        reject(() -> new Builder().registration(10, 9, 10, null, null, null).build());
        reject(() -> new Builder().raw(null, 100, null, null, new double[]{0, 1, 2, 100}).build());
        reject(() -> new Builder().raster(-1L, 0L).build());
        String padding = String.join("", Collections.nCopies(MAX_BYTES - "JCP1|extra=|end".length(), "a"));
        assert decode("JCP1|extra=" + padding + "|end").encode().equals("JCP1|end");
        reject(() -> decode("JCP1|extra=" + padding + "a|end"));
        reject(() -> new Builder().reason(padding));
        String wide = String.join("", Collections.nCopies(256, "\u591c"));
        reject(() -> begin(new CaptureIdentity(0, 1, new Object(), wide, 1, 1, 1),
                wide, wide, CaptureBudget.Mode.SINGLE_RAW).build());
    }

    public static void main(String[] args) {
        roundTrip();
        rasterMetrics();
        sparseAndInvalid();
        System.out.println("CaptureProvenanceTest passed");
    }
}
