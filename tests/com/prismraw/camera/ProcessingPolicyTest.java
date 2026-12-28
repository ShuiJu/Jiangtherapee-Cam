package com.prismraw.camera;

import static com.prismraw.camera.CaptureBudget.*;
import static com.prismraw.camera.ProcessingPolicy.*;

public final class ProcessingPolicyTest {
    private static void settings() {
        for (Object bad : new Object[]{null, "", "quality", "QUALITY ", "unknown", true, 1, new StringBuilder("QUALITY")})
            assert resolve(bad) == BALANCED;
        assert CaptureProvenance.decode("JCP1|policy=STRICT|end").processingPolicy == null;
        for (ProcessingPolicy p : values()) {
            assert resolve(p.name()) == p;
            assert p.maxProbes() == (p == RESOURCE_SAVER ? 6 : 12);
            assert p.meterMs() == (p == RESOURCE_SAVER ? 6000 : 12000);
            assert p.previewQuality == (p == QUALITY ? 95 : p == BALANCED ? 92 : 85);
            assert p.bracketDenominator == (p == QUALITY ? 64 : 32);
            assert p.shortEdge() == (p == RESOURCE_SAVER ? 640 : 1024);
            assert p.longEdge() == (p == RESOURCE_SAVER ? 1024 : 1728);
            assert p.cacheBytes() == (p == RESOURCE_SAVER ? 16 : 32) * MIB;
            ProcessingModel.Job job = new ProcessingModel.Job("0123456789ab", ProcessingModel.Kind.NANO,
                    () -> 0L, row -> {}, p);
            assert job.commit(ProcessingModel.Stage.PUBLISH);
            ProcessingModel.Row row = job.snapshot().restart().files("cache", true, false, true);
            assert row.policy == p && row.describe().contains(p.label);
            assert row.state == ProcessingModel.State.UNCERTAIN && row.retry == ProcessingModel.Retry.NONE;

            // A 1.5% safe/clipped bracket lies between 1/64 and 1/32 EV.
            ExposureMetering.Search search = new ExposureMetering.Search(1, 1015, 50, 50,
                    Long.MAX_VALUE, () -> 0L, p);
            search.start(new AutoExposure(1000, 50));
            search.observe(1000, 50, true);
            assert search.next(.5).shutterNs == 1015;
            search.observe(1015, 50, false);
            assert (search.next(1) != null) == (p == QUALITY);
        }
        assert DngFirstStore.EDGE == 1600 && !DngFirstStore.large(8000, 6000);
        assert 4L * DngFirstStore.EDGE * DngFirstStore.dimension(6144, 8192) == 7_680_000;
    }

    private static void nano() {
        Size decoded = new Size(4000, 3000);
        Job job = new Job(Mode.NANO, 20, 12, 32);
        Resources live = new Resources(16L << 30, 8L << 30, 0, 512*MIB, 256*MIB,
                1024*MIB, false, Backend.WINDOWED_V1);
        Decision original = afterDis(job, decoded, live);
        assert original.accepted() && original.estimate.input == Input.FULL;
        for (ProcessingPolicy p : values()) {
            assert p.rawLimit(-1) == -1 && p.rawLimit(128*MIB) == 128*MIB;
            assert p.rawLimit(1024*MIB) == (p == RESOURCE_SAVER ? 256 : 1024) * MIB;
            Decision result = afterDis(job, decoded, live, p);
            Estimate e = result.estimate;
            assert result.accepted() && e.residentFrames == 12 && e.rawBytes <= p.rawLimit(live.rawAggregate);
            if (p == RESOURCE_SAVER) {
                assert e.input == Input.WINDOWED && e.rawBytes == 5L * 748 * 748 * 12;
                assert e.peakBytes < original.estimate.peakBytes;
            } else {
                assert e.input == Input.FULL && e.rawBytes == 720_000_000;
                assert e.peakBytes == original.estimate.peakBytes;
            }
            assert e.diskBytes == original.estimate.diskBytes && e.diskBytes == 58L * decoded.sites() + 64*MIB;
            assert afterDis(job, decoded, CaptureBudgetTest.FULL, p).reason == Reason.INVALID_RESOURCES;
            assert afterDis(new Job(Mode.NANO, 20, 21, 0), decoded, live, p).reason == Reason.FRAME_COUNT;
            Resources shortDisk = new Resources(live.memory, e.diskBytes - 1, 0, live.maxAllocation,
                    live.rawAllocation, live.rawAggregate, false, live.backend);
            assert afterDis(job, decoded, shortDisk, p).reason == Reason.TEMP_STORAGE;
            Resources pressure = new Resources(0, live.disk, 0, live.maxAllocation,
                    live.rawAllocation, live.rawAggregate, false, live.backend);
            assert afterDis(job, decoded, pressure, p).reason == Reason.PEAK_MEMORY;
            System.out.println(p + " Nano " + e.input + " grant=" + e.rawBytes + " peak=" + e.peakBytes);
        }
        Job many = new Job(Mode.NANO, 100, 100, 32);
        assert afterDis(many, decoded, live).accepted();
        Decision refused = afterDis(many, decoded, live, RESOURCE_SAVER);
        assert refused.reason == Reason.PEAK_MEMORY && refused.required == 5L*748*748*100
                && refused.available == 256*MIB;
    }

    private static void night() {
        NightMemoryPlan cold = new NightMemoryPlan(4000, 3000, 0, Long.MAX_VALUE, false, 0);
        for (long cached : new long[]{0, NightMemoryPlan.SINGLE, NightMemoryPlan.DOUBLE}) {
            NightMemoryPlan high = new NightMemoryPlan(4000, 3000, 0, Long.MAX_VALUE, false, cached);
            NightMemoryPlan low = new NightMemoryPlan(4000, 3000, 0, high.singlePeak, false, cached);
            NightMemoryPlan below = new NightMemoryPlan(4000, 3000, 0, high.singlePeak - 1, false, cached);
            for (ProcessingPolicy p : values()) {
                assert p.nightMode(high) == (p == RESOURCE_SAVER ? NightMemoryPlan.Mode.SINGLE : NightMemoryPlan.Mode.DOUBLE);
                if (low.singlePeak < low.doublePeak) assert p.nightMode(low) == NightMemoryPlan.Mode.SINGLE;
                assert p.nightMode(below) == NightMemoryPlan.Mode.REFUSE;
            }
        }
        assert !new Job(Mode.NIGHT, 20, 19, 0).valid() && NightMemoryPlan.FRAMES == 20;
        System.out.println("Night cold thresholds SINGLE=" + cold.singlePeak + " DOUBLE=" + cold.doublePeak);
    }

    private static void inspection() throws Exception {
        int peak = 0;
        for (int band : new int[]{64, 256}) for (int o = 1; o <= 8; o++) {
            RegionModel.Geometry g = new RegionModel.Geometry(8192, 6144,
                    new RegionModel.Box(0, 0, 8192, 6144), o, 16, RegionModel.Domain.CAMERA, band);
            for (int i = 0; i < 256; i++) {
                int w = RESOURCE_SAVER.shortEdge(), h = RESOURCE_SAVER.longEdge();
                RegionModel.Viewport v = new RegionModel.Viewport(g, w, h, 4096+i, 3072+i, 1);
                int bytes = 0;
                for (RegionModel.Box b : g.tiles(v.visible())) bytes += 10 * b.width() * b.height();
                peak = Math.max(peak, bytes);
            }
        }
        assert peak == 15*MIB && peak <= RESOURCE_SAVER.cacheBytes();
        System.out.println("Saver peak visible tile bytes=" + peak);
    }

    public static void main(String[] args) throws Exception {
        settings();
        nano();
        night();
        inspection();
        System.out.println("ProcessingPolicyTest passed");
    }
}
