package com.prismraw.camera;

import com.prismraw.camera.RawLayout.Format;
import static com.prismraw.camera.CaptureBudget.*;

public final class CaptureBudgetTest {
    static final long GIB = 1024 * MIB;
    static final Job NANO = new Job(Mode.NANO, 20, 19, 32);
    static final Job NIGHT = new Job(Mode.NIGHT, 20, 20, 0);
    static final Job SINGLE = new Job(Mode.SINGLE_RAW, 1, 1, 0);
    static final Job LEGACY = new Job(Mode.JSR_SF, 10, 10, 0);
    static final Resources FULL = resources(16 * GIB, Backend.FULL_ONLY);

    private static Resources resources(long ram, Backend backend) {
        return new Resources(ram, 24 * GIB, 512 * MIB, 512 * MIB, 256 * MIB,
                backend == Backend.WINDOWED_V1 ? GIB : Long.MAX_VALUE, true, backend);
    }

    static Geometry stream(int w, int h, Format format) {
        Size size = new Size(w, h);
        return new Geometry(format, size, size, new Size(1920, 1080), w * format.bits / 8, 3);
    }

    private static void check(boolean value, String reason) {
        if (!value) throw new AssertionError(reason);
    }

    private static Estimate expect(Job job, Geometry g, Resources r, Reason reason) {
        Decision decision = evaluate(job, g, r);
        check(decision.reason == reason, g.raw + " " + job.mode + " expected " + reason + ", got " + decision.reason);
        return decision.estimate;
    }

    private static void nano(int w, int h) {
        Geometry g = stream(w, h, Format.RAW_SENSOR);
        Estimate full = expect(NANO, g, FULL, Reason.OK);
        long p = (long) w * h;
        check(full.input == Input.FULL && full.fullRawBytes == p * 19 * 5 && full.spoolBytes == p * 20 * 2,
                "captured and registered frames have separate costs");
        check(full.output.matches(new Size(w * 2, h * 2)) && full.window.matches(new Size(748, 748)),
                "use doubled output and haloed sensor window");
        check(full.chunkFrames == Math.min(19, FULL.rawAllocation / (4 * p)), "per-buffer RAW cap");
        expect(NANO, g, resources(full.peakBytes, Backend.FULL_ONLY), Reason.OK);
        long below = full.peakBytes - 1;
        expect(NANO, g, resources(below, Backend.FULL_ONLY), Reason.WINDOWED_INPUT_REQUIRED);
        Estimate window = expect(NANO, g, resources(below, Backend.WINDOWED_V1), Reason.OK);
        check(window.input == Input.WINDOWED && window.rawBytes == 748L * 748 * 19 * 5,
                "windowed input must replace, not supplement, full-res planes");
        Estimate small = expect(NANO, g, resources(window.peakBytes - 1, Backend.WINDOWED_V1), Reason.OK);
        check(small.compact && small.chunkFrames == 4 && small.rawBytes == window.rawBytes
                && small.peakBytes < window.peakBytes && small.tensorBytes < window.tensorBytes,
                "compact scratch preserves all registered planes");
        expect(NANO, g, resources(small.peakBytes - 1, Backend.WINDOWED_V1), Reason.PEAK_MEMORY);
        System.out.printf(java.util.Locale.ROOT,
                "Nano %s MiB: input %.1f, full peak %.1f, window peak %.1f, disk %.1f%n",
                g.raw, full.rawBytes / (double) MIB, full.peakBytes / (double) MIB,
                window.peakBytes / (double) MIB, full.diskBytes / (double) MIB);
    }

    private static Resources runtime(long ram, long disk, long perBuffer, long aggregate) {
        return new Resources(ram, disk, 0, 512 * MIB, perBuffer, aggregate, false, Backend.WINDOWED_V1);
    }

    private static void registration() {
        Size d = new Size(9248, 6944);
        Resources live = runtime(16 * GIB, 8 * GIB, 256 * MIB, GIB);
        check(afterDis(NANO, d, runtime(16 * GIB, 8 * GIB, 256 * MIB, 0)).reason == Reason.INVALID_RESOURCES,
                "missing aggregate budget");
        Decision result = afterDis(NANO, d, live);
        Estimate e = result.estimate;
        check(result.accepted() && e.input == Input.WINDOWED && e.residentFrames == 19
                && e.rawBytes == 748L * 748 * 19 * 5 && e.chunkFrames == 19, "post-DIS aggregate cap");
        check(e.diskBytes == 58 * d.sites() + 64 * MIB && e.cameraBytes == 0 && e.spoolBytes == 0,
                "already allocated outputs and decoded files must not be charged twice");
        Resources exact = runtime(e.peakBytes, e.diskBytes, e.planeBytes, e.rawBytes);
        check(afterDis(NANO, d, exact).accepted(), "exact single-plane, aggregate and peak limits");
        Decision small = afterDis(NANO, d, runtime(e.peakBytes - 1, e.diskBytes, e.planeBytes, e.rawBytes));
        check(small.accepted() && small.estimate.compact && small.estimate.chunkFrames == 1,
                "compact DIS respects the device allocation limit");
        check(afterDis(NANO, d, runtime(small.estimate.peakBytes - 1, e.diskBytes, e.planeBytes, e.rawBytes)).reason
                == Reason.PEAK_MEMORY, "reject one byte below compact peak");
        check(afterDis(NANO, d, runtime(16 * GIB, e.diskBytes - 1, e.planeBytes, e.rawBytes)).reason
                == Reason.TEMP_STORAGE, "remaining export storage");
        check(afterDis(NANO, d, runtime(16 * GIB, e.diskBytes, e.planeBytes - 1, e.rawBytes)).reason
                == Reason.OPENCL_ALLOCATION, "one plane must fit");
        check(afterDis(NANO, d, runtime(16 * GIB, e.diskBytes, e.planeBytes, e.rawBytes - 1)).reason
                == Reason.PEAK_MEMORY, "per-buffer chunking cannot fix aggregate overflow");
        Job subset = new Job(Mode.NANO, 20, 3, 33);
        Estimate few = afterDis(subset, d, live).estimate;
        check(few.input == Input.FULL && few.chunkFrames == 1 && few.rawBytes == 15 * d.sites()
                && few.halo == 118 && few.residentFrames == 3, "accepted subset restores full path");
        check(afterDis(subset, d, runtime(16 * GIB, 8 * GIB, 256 * MIB, few.rawBytes - 1)).estimate.input
                == Input.WINDOWED, "aggregate boundary independent of RAM");
        check(afterDis(new Job(Mode.NANO, 20, 21, 0), d, live).reason == Reason.FRAME_COUNT, "invalid subset");
        check(afterDis(NANO, new Size(16384, 8192), live).reason == Reason.DIS_LIMIT, "DIS limit");
        check(afterDis(new Job(Mode.NANO, 100, 100, 1), new Size(4000, 3000), live).accepted(),
                "bounded hundred-frame input");
        System.out.printf(java.util.Locale.ROOT,
                "Nano post-DIS %s MiB: window RAW %.1f, remaining peak %.1f, remaining disk %.1f%n",
                d, e.rawBytes / (double) MIB, e.peakBytes / (double) MIB, e.diskBytes / (double) MIB);
    }

    private static void pairedWindowedPreflight() {
        Geometry g = stream(4032, 3024, Format.RAW_SENSOR);
        Resources paired = new Resources(3 * GIB, 24 * GIB, 512 * MIB,
                3 * GIB, 3 * GIB, ProcessingPolicy.SAVER_RAW_BYTES, false,
                Backend.WINDOWED_V1);
        Estimate e = expect(NANO, g, paired, Reason.OK);
        check(e.input == Input.WINDOWED && e.rawBytes == 748L * 748 * 19 * 5,
                "paired preflight must select the window grant");
        check(e.rawBytes < ProcessingPolicy.SAVER_RAW_BYTES,
                "paired preflight aggregate must retain the Saver bound");
        Estimate small = expect(NANO, g, new Resources(e.peakBytes - 1, 24 * GIB, 512 * MIB,
                3 * GIB, 3 * GIB, ProcessingPolicy.SAVER_RAW_BYTES, false,
                Backend.WINDOWED_V1), Reason.OK);
        check(small.compact && small.input == Input.WINDOWED && small.rawBytes == e.rawBytes,
                "compact preflight must retain the Saver bound");
    }

    private static void nanoDngFirst() {
        Job original = new Job(Mode.NANO, 20, 20, 0);
        Job enabled = new Job(Mode.NANO, 20, 20, 0, true);
        Size raw = new Size(4032, 3024);
        Geometry g = new Geometry(Format.RAW_SENSOR, raw, raw, new Size(1920, 1440), 8064, 2);
        long cap = ProcessingPolicy.SAVER_RAW_BYTES;
        Resources paired = runtime(3 * GIB, 8 * GIB, cap, cap);
        Estimate old = expect(original, g, paired, Reason.OK);
        Estimate off = expect(new Job(Mode.NANO, 20, 20, 0, false), g, paired, Reason.OK);
        Estimate e = expect(enabled, g, paired, Reason.OK);
        check(!off.boundedPreview && off.peakBytes == old.peakBytes && old.peakBytes == 2695353088L
                && off.outputBytes == 8 * old.output.sites(), "original and opt-out costs");
        check(e.boundedPreview && e.output.matches(old.output) && e.outputBytes == 64 * MIB
                && e.outputBytes >= 8L * DngFirstStore.EDGE * DngFirstStore.EDGE + 40 * MIB,
                "preview pair plus codec allowance");
        long saved = old.outputBytes - e.outputBytes;
        check(e.peakBytes == 2331910912L && old.peakBytes - e.peakBytes == saved + saved / 8
                && old.reserveBytes - e.reserveBytes == saved / 8, "same reserve formula");
        check(e.input == Input.WINDOWED && e.rawBytes == old.rawBytes && e.diskBytes == old.diskBytes
                && e.cameraBytes == old.cameraBytes && e.transferBytes == old.transferBytes
                && e.decodeBytes == old.decodeBytes && e.tensorBytes == old.tensorBytes
                && e.registrationBytes == old.registrationBytes && e.reconstructionBytes == old.reconstructionBytes
                && e.largestAllocation == old.largestAllocation, "only output cost changes");
        Resources exact = runtime(e.peakBytes, e.diskBytes, cap, cap);
        expect(enabled, g, exact, Reason.OK);
        Estimate normalSmall = expect(original, g, exact, Reason.OK);
        Estimate compact = expect(enabled, g, runtime(e.peakBytes - 1, e.diskBytes, cap, cap), Reason.OK);
        check(normalSmall.compact && compact.compact && compact.boundedPreview
                && normalSmall.peakBytes - compact.peakBytes == saved + saved / 8, "independent savings");
        expect(original, g, runtime(compact.peakBytes, e.diskBytes, cap, cap), Reason.PEAK_MEMORY);
        Decision low = evaluate(enabled, g, runtime(compact.peakBytes - 1, e.diskBytes, cap, cap));
        check(low.reason == Reason.PEAK_MEMORY && low.required == compact.peakBytes
                && low.available == compact.peakBytes - 1, "one byte below compact preview peak");
        expect(enabled, g, runtime(e.peakBytes, e.diskBytes - 1, cap, cap), Reason.TEMP_STORAGE);
        expect(enabled, g, runtime(e.peakBytes, e.diskBytes, e.planeBytes - 1, cap), Reason.OPENCL_ALLOCATION);
        expect(enabled, g, runtime(e.peakBytes, e.diskBytes, cap, e.rawBytes - 1), Reason.PEAK_MEMORY);
        expect(enabled, stream(9248, 6944, Format.RAW_SENSOR), paired, Reason.FULL_DECODER_UNVERIFIED);
        for (int w : new int[]{3998, 4000, 4002}) {
            Geometry crop = new Geometry(g.format, raw, new Size(w, 3000), g.preview, g.rowStride, 2);
            Estimate before = expect(original, crop, paired, Reason.OK);
            Estimate after = expect(enabled, crop, paired, Reason.OK);
            check(after.boundedPreview == (w > 4000) && (w > 4000 ? after.outputBytes == 64 * MIB :
                    before.peakBytes == after.peakBytes && before.outputBytes == after.outputBytes),
                    "strict cutoff uses decoded axes " + w);
        }
        check(expect(enabled, g, FULL, Reason.OK).peakBytes == expect(original, g, FULL, Reason.OK).peakBytes,
                "unpaired guard");
        check(afterDis(enabled, raw, paired).estimate.peakBytes == 2125702282L,
                "post-DIS keeps the full remaining export allowance");
        Geometry large = stream(8192, 6144, Format.RAW_SENSOR);
        Resources ample = resources(16 * GIB, Backend.WINDOWED_V1);
        for (Job other : new Job[]{NIGHT, SINGLE}) {
            Job on = new Job(other.mode, other.captured, other.used, 0, true);
            check(expect(on, large, ample, Reason.OK).peakBytes == expect(other, large, ample, Reason.OK).peakBytes,
                    "unchanged " + other.mode);
        }
        System.out.println("Nano 4032x3024 preflight bytes: original " + old.peakBytes + ", DNG-first " + e.peakBytes);
    }

    private static void nightAdmission() {
        Geometry g = stream(8192, 6144, Format.RAW_SENSOR);
        long n = g.raw.sites();
        Estimate e = expect(NIGHT, g, FULL, Reason.OK);
        NightMemoryPlan live = new NightMemoryPlan(8192, 6144, 0, FULL.memory, false, 0);
        long flow = 160L * 512 * 384;
        long extra = e.cameraBytes + e.transferBytes + 2 * n + 2 * flow;
        check(e.input == Input.NONE && e.rawBytes == 0 && e.outputBytes == 8 * n
                && e.reconstructionBytes == 20 * n + NightMemoryPlan.WORKSPACE + NightMemoryPlan.ARENA,
                "mapped frames, workspace and arena are separate from direct tensors");
        // All terms in extra are multiples of eight for this geometry.
        long single = live.singlePeak + extra + extra / 8;
        long dual = live.doublePeak + extra + extra / 8;
        check(e.peakBytes == dual && expect(NIGHT, g, resources(dual, Backend.FULL_ONLY),
                Reason.OK).tensorBytes == NightMemoryPlan.DOUBLE, "exact DOUBLE admission");
        check(expect(NIGHT, g, resources(dual - 1, Backend.FULL_ONLY), Reason.OK).tensorBytes
                == NightMemoryPlan.SINGLE, "fall back by one input");
        check(expect(NIGHT, g, resources(single, Backend.FULL_ONLY), Reason.OK).peakBytes == single,
                "exact SINGLE admission");
        expect(NIGHT, g, resources(single - 1, Backend.FULL_ONLY), Reason.PEAK_MEMORY);
        long paired = new NightMemoryPlan(8192, 6144, 19, FULL.memory, false, 0).singlePeak
                + extra + extra / 8;
        Estimate reduced = expect(NIGHT, g, resources(paired, Backend.WINDOWED_V1), Reason.OK);
        check(reduced.compact && reduced.peakBytes == paired && reduced.tensorBytes == NightMemoryPlan.SINGLE
                && reduced.diskBytes == e.diskBytes, "Night compact fallback preserves full spool allowance");
        expect(NIGHT, g, resources(paired - 1, Backend.WINDOWED_V1), Reason.PEAK_MEMORY);
        System.out.println("Night " + g.raw + " pre-capture bytes: single " + single + ", double " + dual);
    }

    public static void main(String[] args) {
        nightAdmission();
        pairedWindowedPreflight();
        nanoDngFirst();
        nano(4000, 3000);
        nano(4624, 3472);
        nano(8192, 6144);
        nano(9248, 6944);
        registration();
        Geometry tele = stream(4624, 3472, Format.RAW_SENSOR);
        expect(LEGACY, stream(4000, 3000, Format.RAW_SENSOR), FULL, Reason.OK);
        expect(LEGACY, tele, FULL, Reason.LEGACY_HEAP);
        Resources hugeHeap = new Resources(16 * GIB, 24 * GIB, 4 * GIB, 0, 0, false, Backend.FULL_ONLY);
        expect(LEGACY, stream(6000, 4000, Format.RAW_SENSOR), hugeHeap, Reason.LEGACY_HEAP);
        expect(NANO, stream(4624, 3472, Format.RAW10), FULL, Reason.OK);
        expect(NANO, stream(4622, 3472, Format.RAW10), FULL, Reason.FORMAT);
        Geometry twelve = stream(4624, 3472, Format.RAW12);
        expect(NANO, twelve, FULL, Reason.FORMAT);
        expect(NIGHT, twelve, FULL, Reason.FORMAT);
        expect(SINGLE, twelve, FULL, Reason.OK);

        Geometry large = stream(9248, 6944, Format.RAW_SENSOR);
        Resources unverified = new Resources(16 * GIB, 24 * GIB, 512 * MIB,
                512 * MIB, 256 * MIB, false, Backend.FULL_ONLY);
        expect(NANO, large, unverified, Reason.FULL_DECODER_UNVERIFIED);
        expect(NIGHT, large, FULL, Reason.NIGHT_LIMIT);
        Estimate night = expect(NIGHT, stream(8000, 8000, Format.RAW_SENSOR), FULL, Reason.OK);
        check(night.tensorBytes == 328L * 328 * 12 * 41 * 4 && night.output.width == 8000,
                "Night has fixed tensors and sensor-sized output");
        expect(new Job(Mode.NIGHT, 20, 19, 0), tele, FULL, Reason.FRAME_COUNT);
        expect(NANO, stream(16386, 3000, Format.RAW_SENSOR), FULL, Reason.DIS_LIMIT);
        expect(NANO, stream(12000, 11000, Format.RAW_SENSOR), FULL, Reason.DIS_LIMIT);
        expect(NANO, tele, new Resources(16 * GIB, MIB, 0, 512 * MIB, 256 * MIB,
                true, Backend.FULL_ONLY), Reason.TEMP_STORAGE);
        expect(NANO, tele, new Resources(16 * GIB, 24 * GIB, 0, 32 * MIB, 32 * MIB, GIB,
                true, Backend.WINDOWED_V1), Reason.OPENCL_ALLOCATION);
        Resources early = new Resources(16 * GIB, 24 * GIB, 0, GIB, GIB, true, Backend.FULL_ONLY);
        Estimate beforeDis = expect(NANO, stream(4000, 3000, Format.RAW_SENSOR), early, Reason.OK);
        check(beforeDis.residentFrames == 20 && beforeDis.rawBytes == 1_200_000_000L, "early upload retained");

        Geometry padded = new Geometry(Format.RAW_SENSOR, tele.raw, tele.decoded, tele.preview,
                tele.rowStride + 64, tele.readerBuffers);
        Estimate a = expect(NANO, tele, FULL, Reason.OK), b = expect(NANO, padded, FULL, Reason.OK);
        check(b.spoolBytes == a.spoolBytes && b.cameraBytes - a.cameraBytes == 64L * 3472 * 3,
                "reader padding must not inflate packed disk bytes");
        expect(NANO, new Geometry(Format.RAW_SENSOR, tele.raw, tele.decoded, tele.preview, 100, 3),
                FULL, Reason.PLANE_LIMIT);
        expect(NANO, new Geometry(Format.RAW_SENSOR, tele.raw, tele.decoded,
                new Size(Integer.MAX_VALUE, Integer.MAX_VALUE), tele.rowStride, 3), FULL, Reason.OVERFLOW);
        expect(new Job(Mode.NANO, 20, 19, Integer.MAX_VALUE), tele, FULL, Reason.OVERFLOW);
        System.out.println("CaptureBudgetTest passed");
    }
}
