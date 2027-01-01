package com.prismraw.camera;

import static java.lang.Math.addExact;
import static java.lang.Math.multiplyExact;

/** Per-job byte accounting. No camera, disk or OpenCL calls on the selection path. */
final class CaptureBudget {
    enum Mode { SINGLE_RAW, JSR_SF, NANO, NIGHT }
    enum Backend { FULL_ONLY, WINDOWED_V1 }
    enum Input { NONE, FULL, WINDOWED }
    enum Reason {
        OK, NO_ROUTE, NO_STREAM, UNSUPPORTED_BACKEND, MANUAL_REQUIRED, UNSUPPORTED_COMBINATION,
        STREAM_LIMIT, TARGET_MISMATCH, LARGE_BURST_UNVERIFIED, NIGHT_ROUTE,
        INVALID_RESOURCES, FRAME_COUNT, INVALID_GEOMETRY, FORMAT, PLANE_LIMIT,
        DIS_LIMIT, NIGHT_LIMIT, FULL_DECODER_UNVERIFIED, BITMAP_LIMIT, TIFF_LIMIT,
        LEGACY_HEAP, TEMP_STORAGE, OPENCL_ALLOCATION, PEAK_MEMORY, WINDOWED_INPUT_REQUIRED, OVERFLOW
    }

    static final long MIB = 1L << 20;
    private static final int CORE = 512, TILE_HALO = 64;
    private static final long FIXED_RESERVE = 64 * MIB;
    // Two 1600-square ARGB buffers (19.54 MiB) plus stride, JPEG and row scratch.
    private static final long PREVIEW_OUTPUT = 64 * MIB;

    static final class Size {
        final int width, height;

        Size(int width, int height) { this.width = width; this.height = height; }
        long sites() { return multiplyExact((long) width, height); }
        boolean matches(Size other) { return width == other.width && height == other.height; }
        @Override public String toString() { return width + "x" + height; }
    }

    /** One advertised RAW + preview pair. Decoded size comes from the validated active area. */
    static final class Geometry {
        final RawLayout.Format format;
        final Size raw, decoded, preview;
        final int rowStride, readerBuffers;

        Geometry(RawLayout.Format format, Size raw, Size decoded, Size preview,
                 int rowStride, int readerBuffers) {
            this.format = format;
            this.raw = raw;
            this.decoded = decoded;
            this.preview = preview;
            this.rowStride = rowStride;
            this.readerBuffers = readerBuffers;
        }
    }

    static final class Job {
        final Mode mode;
        final int captured, used, maxShiftPx;
        final boolean largeDngFirst, compact;

        // Before registration use captured == used. Re-evaluate with accepted indices
        // and ceil(max absolute DIS component in sensor pixels) before uploading.
        Job(Mode mode, int captured, int used, int maxShiftPx) {
            this(mode, captured, used, maxShiftPx, false);
        }

        Job(Mode mode, int captured, int used, int maxShiftPx, boolean largeDngFirst) {
            this(mode,captured,used,maxShiftPx,largeDngFirst,false);
        }

        Job(Mode mode, int captured, int used, int maxShiftPx, boolean largeDngFirst, boolean compact) {
            this.compact = compact;
            this.mode = mode;
            this.captured = captured;
            this.used = used;
            this.maxShiftPx = maxShiftPx;
            this.largeDngFirst = largeDngFirst;
        }

        boolean valid() {
            if (used < 1 || used > captured || maxShiftPx < 0) return false;
            switch (mode) {
                case SINGLE_RAW: return captured == 1;
                case JSR_SF: return captured == 10 && used == 10;
                case NIGHT: return captured == 20 && used == 20;
                case NANO: return captured <= 100;
                default: return false;
            }
        }
    }

    static final class Resources {
        final long memory, disk, heap, maxAllocation, rawAllocation, rawAggregate;
        final boolean largeDecodeVerified;
        final Backend backend;

        // memory is available job headroom. rawAllocation bounds individual buffers.
        // WINDOWED_V1 callers must also provide Brpx.rawAggregateBudget().
        Resources(long memory, long disk, long heap, long maxAllocation, long rawAllocation,
                  boolean largeDecodeVerified, Backend backend) {
            this(memory, disk, heap, maxAllocation, rawAllocation,
                    backend == Backend.WINDOWED_V1 ? 0 : Long.MAX_VALUE, largeDecodeVerified, backend);
        }

        Resources(long memory, long disk, long heap, long maxAllocation, long rawAllocation,
                  long rawAggregate, boolean largeDecodeVerified, Backend backend) {
            this.memory = memory;
            this.disk = disk;
            this.heap = heap;
            this.maxAllocation = maxAllocation;
            this.rawAllocation = rawAllocation;
            this.rawAggregate = rawAggregate;
            this.largeDecodeVerified = largeDecodeVerified;
            this.backend = backend;
        }
    }

    static final class Decision {
        final Reason reason;
        final Estimate estimate; // null for failures before memory estimation
        final long required, available;

        Decision(Reason reason, Estimate estimate, long required, long available) {
            this.reason = reason;
            this.estimate = estimate;
            this.required = required;
            this.available = available;
        }

        boolean accepted() { return reason == Reason.OK; }
    }

    static Decision refuse(Reason reason) { return new Decision(reason, null, 0, 0); }

    private static long sum(long... terms) {
        long total = 0;
        for (long n : terms) total = addExact(total, n);
        return total;
    }

    private static long ceilDiv(long n, long d) { return n / d + (n % d == 0 ? 0 : 1); }

    static long peak(long working) {
        return sum(working, FIXED_RESERVE, ceilDiv(working, 8));
    }

    private static long largest(long... terms) {
        long peak = 0;
        for (long n : terms) peak = Math.max(peak, n);
        return peak;
    }

    static Decision evaluate(Job job, Geometry g, Resources r) {
        try {
            return checked(job, g, r);
        } catch (ArithmeticException overflow) {
            return refuse(Reason.OVERFLOW);
        }
    }

    private static boolean invalidResources(Job job, Resources r) {
        return r.memory < 0 || r.disk < 0 || r.heap < 0 || (job.mode == Mode.NANO &&
                (r.backend == null || r.rawAllocation <= 0 || r.rawAggregate <= 0
                        || r.maxAllocation < r.rawAllocation));
    }

    // The memory/free-space snapshot is taken after decode, bitmap creation and DIS.
    // Account only for remaining work. Capture/session checks belong before the shutter.
    static Decision afterDis(Job job, Size decoded, Resources r, ProcessingPolicy policy) {
        // Preserve even a refusal that a cheaper window might otherwise avoid.
        Decision original = afterDis(job, decoded, r);
        long limit = policy.rawLimit(r.rawAggregate);
        if (!original.accepted() || original.estimate.rawBytes <= limit) return original;
        return afterDis(job, decoded, new Resources(r.memory, r.disk, r.heap, r.maxAllocation,
                r.rawAllocation, limit, r.largeDecodeVerified, r.backend));
    }

    static Decision afterDis(Job job, Size decoded, Resources r) {
        if (job.mode != Mode.NANO || r.backend != Backend.WINDOWED_V1 || invalidResources(job, r))
            return refuse(Reason.INVALID_RESOURCES);
        if (!job.valid()) return refuse(Reason.FRAME_COUNT);
        if (decoded.width < 64 || decoded.height < 64 || ((decoded.width | decoded.height) & 1) != 0)
            return refuse(Reason.INVALID_GEOMETRY);
        if (decoded.width > 16384 || decoded.height > 16384 || decoded.sites() > 128_000_000)
            return refuse(Reason.DIS_LIMIT);
        try {
            Size output = new Size(2 * decoded.width, 2 * decoded.height);
            return plan(job, null, decoded, r, 0, output);
        } catch (ArithmeticException overflow) {
            return refuse(Reason.OVERFLOW);
        }
    }

    private static Decision checked(Job job, Geometry g, Resources r) {
        if (invalidResources(job, r)) return refuse(Reason.INVALID_RESOURCES);
        if (!job.valid()) return refuse(Reason.FRAME_COUNT);
        Size raw = g.raw, d = g.decoded;
        boolean single = job.mode == Mode.SINGLE_RAW;
        int min = single ? 32 : 256;
        if (raw.width < min || raw.height < min || ((raw.width | raw.height) & 1) != 0
                || d.width < (single ? 1 : 64) || d.height < (single ? 1 : 64)
                || d.width > raw.width || d.height > raw.height || (!single && ((d.width | d.height) & 1) != 0)
                || g.preview.width <= 0 || g.preview.height <= 0 || g.readerBuffers <= 0)
            return refuse(Reason.INVALID_GEOMETRY);
        if (g.format == null || (!single && g.format == RawLayout.Format.RAW12)
                || (g.format != RawLayout.Format.RAW_SENSOR && raw.width % 4 != 0))
            return refuse(Reason.FORMAT);
        long row = multiplyExact((long) raw.width, g.format.bits) / 8;
        if (raw.sites() > 0x3fffffffL || g.rowStride < row
                || addExact(multiplyExact((long) g.rowStride, raw.height - 1), row) > Integer.MAX_VALUE)
            return refuse(Reason.PLANE_LIMIT);
        long packed = multiplyExact(row, raw.height);
        if (job.mode == Mode.JSR_SF) {
            long burst = multiplyExact(packed, job.captured);
            long cap = Math.min(320 * MIB, r.heap / 2);
            if (burst > cap) return new Decision(Reason.LEGACY_HEAP, null, burst, cap);
        }
        boolean fusion = job.mode == Mode.NANO || job.mode == Mode.NIGHT;
        if (fusion) {
            if (d.width > 16384 || d.height > 16384 || d.sites() > 128_000_000)
                return refuse(Reason.DIS_LIMIT);
            if (job.mode == Mode.NIGHT && d.sites() > 64_000_000) return refuse(Reason.NIGHT_LIMIT);
            // compact() can decline a frame. NativeRaw must be proven at this size.
            if ((raw.width > 12000 || raw.height > 12000 || raw.sites() > 64_000_000)
                    && !r.largeDecodeVerified) return refuse(Reason.FULL_DECODER_UNVERIFIED);
        }
        Size out = single ? raw : job.mode == Mode.NANO
                ? new Size(multiplyExact(d.width, 2), multiplyExact(d.height, 2)) : d;
        if (fusion && addExact(16384L, multiplyExact(out.sites(), 6)) >= (1L << 32))
            return refuse(Reason.TIFF_LIMIT);
        if (fusion && multiplyExact(out.sites(), 4) > Integer.MAX_VALUE)
            return refuse(Reason.BITMAP_LIMIT);

        return plan(job, g, d, r, packed, out);
    }

    private static Decision plan(Job job, Geometry g, Size d, Resources r, long packed, Size out) {
        Estimate e = new Estimate(job, g, d, r, packed, out, job.compact);
        // Only the paired backend honors the smaller native scratch limit. Its
        // >20-frame lookahead may stage every frame, so retain that budget.
        if (!e.compact && (job.mode == Mode.NIGHT ||
                job.mode == Mode.NANO && job.used > 4 && job.used <= 20)
                && r.backend == Backend.WINDOWED_V1 && e.peakBytes > r.memory)
            e = new Estimate(job, g, d, r, packed, out, true);
        return admit(e, d, r);
    }

    private static Decision admit(Estimate e, Size d, Resources r) {
        if (e.diskBytes > r.disk) return new Decision(Reason.TEMP_STORAGE, e, e.diskBytes, r.disk);
        if (e.input != Input.NONE && e.largestAllocation > r.maxAllocation)
            return new Decision(Reason.OPENCL_ALLOCATION, e, e.largestAllocation, r.maxAllocation);
        if (e.input == Input.WINDOWED && r.backend != Backend.WINDOWED_V1) {
            if (4 * d.sites() > r.rawAllocation)
                return new Decision(Reason.WINDOWED_INPUT_REQUIRED, e, 4 * d.sites(), r.rawAllocation);
            return new Decision(Reason.WINDOWED_INPUT_REQUIRED, e, e.fullRawBytes, e.rawHeadroom);
        }
        if (e.input != Input.NONE && e.chunkFrames == 0)
            return new Decision(Reason.OPENCL_ALLOCATION, e, e.planeBytes, r.rawAllocation);
        if (e.rawBytes > r.rawAggregate)
            return new Decision(Reason.PEAK_MEMORY, e, e.rawBytes, r.rawAggregate);
        if (e.peakBytes > r.memory) return new Decision(Reason.PEAK_MEMORY, e, e.peakBytes, r.memory);
        return new Decision(Reason.OK, e, 0, 0);
    }

    /** All byte fields are aggregate unless explicitly a plane or single allocation. */
    static final class Estimate {
        final Size output, window;
        final Input input;
        final boolean boundedPreview, compact;
        final int halo, chunkFrames, residentFrames;
        final long cameraBytes, transferBytes, decodeBytes, tensorBytes, registrationBytes,
                reconstructionBytes, outputBytes, reserveBytes, peakBytes, spoolBytes, diskBytes;
        final long fullRawBytes, windowRawBytes, fullPeakBytes, windowPeakBytes;
        final long rawHeadroom, rawBytes, planeBytes, largestAllocation;

        private Estimate(Job j, Geometry g, Size decoded, Resources r, long packed, Size output, boolean compact) {
            this.compact = compact;
            int capacity = Math.min(compact ? 4 : 20, j.used);
            this.output = output;
            boolean nano = j.mode == Mode.NANO, night = j.mode == Mode.NIGHT;
            boolean fusion = nano || night;
            // checked() bounds p to 2^30-1, fusion n to 128M and F to 100.
            // Products of those bounded counts below fit a long. Check unbounded
            // dimensions, caller-provided buffer counts and all aggregate sums.
            boolean remaining = g == null;
            long n = decoded.sites(), p = remaining ? n : g.raw.sites(), o = output.sites();
            // Charge three RGBA preview buffers in addition to every RAW reader slot.
            cameraBytes = remaining ? 0 : sum(multiplyExact((long) g.rowStride * g.raw.height, g.readerBuffers),
                    multiplyExact(g.preview.sites(), 12L));
            spoolBytes = fusion ? multiplyExact(packed, j.captured) : 0;
            // Full fallback files (float, kind, u16) and existing 58-byte export allowance.
            // Disk is charged for captures, not the smaller accepted subset.
            diskBytes = sum(spoolBytes, remaining ? 58 * n : fusion ? multiplyExact(p, 7L * j.captured + 58) : 2 * p,
                    FIXED_RESERVE);
            // After DIS reserve the mapped FP32 reference and one further export copy.
            decodeBytes = remaining ? 4 * n : fusion ? multiplyExact(p, 7L * Math.min(3, j.captured)) : 2 * p;
            // The paired tile writer streams RGB16 rows. Only the deferred Nano
            // preflight replaces the full bitmap pair. Keep the live export reserve.
            boundedPreview = !remaining && nano && r.backend == Backend.WINDOWED_V1
                    && j.largeDngFirst && DngFirstStore.large(output.width, output.height);
            outputBytes = boundedPreview ? PREVIEW_OUTPUT :
                    remaining ? 4 * o : fusion ? multiplyExact(o, 8) : 2 * o;
            long grid = ceilDiv(decoded.width, 16) * ceilDiv(decoded.height, 16);
            long flow = grid * 8 * j.captured;
            // Night's mapped motion is one of the three flow copies, plus its frame flags.
            registrationBytes = fusion ? sum(2 * n, 3 * flow, night ? j.captured : 0) : 0;

            // Core 512, graph halo 64, FrameCheck + lowpass 16, displacement in Bayer cells.
            halo = nano ? addExact(TILE_HALO + 16, multiplyExact(2, addExact(j.maxShiftPx / 2, 3))) : 0;
            int side = nano ? addExact(CORE, multiplyExact(2, halo)) : 0;
            window = new Size(Math.min(side, decoded.width), Math.min(side, decoded.height));
            long win = window.sites();
            // The packed transfer and the P0.5 single-frame upload scratch never overlap.
            transferBytes = Math.max(5 * win, multiplyExact(packed, j.mode == Mode.JSR_SF ? j.captured : 1));
            // Legacy binaries upload before DIS. WINDOWED_V1 always waits for accepted indices.
            boolean early = nano && r.backend == Backend.FULL_ONLY && j.captured <= 20 && n * j.captured <= 260_000_000
                    && n * j.captured * 4 <= r.rawAllocation;
            fullRawBytes = nano ? n * 5 * (early ? j.captured : j.used) : 0;
            windowRawBytes = nano ? win * 5 * j.used : 0;
            long largestWorkspace;
            if (nano) {
                // RawBurst chunks bound both lowpass planes and alternating FrameCheck inputs.
                long stats = 320L * 320 * 16 * 18 * 4;
                long aux = 320L * 320 * 24 * 4, delta = 320L * 320 * 16 * 3 * 4;
                long frameCheck = 328L * 328 * 17 * 4;
                long frameSlots = Math.max(2L * capacity, j.used > 20 && j.used <= 50 ? j.used : 0);
                // A failed host map retains one copy per tensor in Pipeline::stage.
                long fallback = sum(stats, aux, delta, capacity * frameCheck);
                tensorBytes = sum(2 * (stats + aux), delta, frameSlots * frameCheck, fallback);
                long lowH = capacity * 8L * win, lowV = (capacity + 1L) * 4 * win;
                long rgb = 640L * 640 * 12 * 4;
                long motion = (j.used - 1L) * 328 * 328 * 8 * 4;
                long availability = j.used * 320L * 320 * 4 * 4;
                // Full guide, lowpass, moments, unfold, rendering and motion workspaces.
                reconstructionBytes = sum(4 * n, lowH, lowV, 12 * rgb, 2 * motion, 3 * availability);
                largestWorkspace = largest(4 * n, flow, stats, capacity * frameCheck,
                        lowH, lowV, 4 * rgb, motion, availability);
            } else {
                // NightJob keeps the FP32 reference. On the paired path only the
                // auxiliaries can be compact. Both live gates recount actual files
                // before committing the bitmap, tensors or mappings.
                reconstructionBytes = night ? sum(NightMemoryPlan.WORKSPACE, NightMemoryPlan.ARENA,
                        NightMemoryPlan.mapped(n, compact ? NightMemoryPlan.FRAMES - 1 : 0)) : 0;
                tensorBytes = !night ? 0 : NightMemoryPlan.doublePeak(sum(cameraBytes, transferBytes,
                        registrationBytes, reconstructionBytes, outputBytes), 0) <= r.memory
                        ? NightMemoryPlan.DOUBLE : NightMemoryPlan.SINGLE;
                largestWorkspace = 0;
            }

            // decodeBurst drains all readers before checkBitmap. Keep the camera,
            // transfer, DIS and warm interpreter allowance across the boundary.
            long fixed = sum(cameraBytes, transferBytes, registrationBytes, night
                    ? Math.max(sum(decodeBytes, NightMemoryPlan.SINGLE),
                               sum(tensorBytes, reconstructionBytes, outputBytes))
                    : sum(decodeBytes, tensorBytes, reconstructionBytes, outputBytes));
            // peak = working + ceil(working/8) + 64 MiB. Invert without multiplying RAM by 8.
            long usable = Math.max(0, r.memory - FIXED_RESERVE);
            rawHeadroom = Math.min(r.rawAggregate, Math.max(0, usable - ceilDiv(usable, 9) - fixed));
            fullPeakBytes = peak(addExact(fixed, fullRawBytes));
            windowPeakBytes = peak(addExact(fixed, windowRawBytes));
            boolean fullFits = fullRawBytes <= rawHeadroom && 4 * n <= r.rawAllocation;
            // FULL_ONLY may report a viable upgrade, but checked() always rejects it.
            boolean tryWindow = !fullFits && (r.backend == Backend.WINDOWED_V1
                    || (windowRawBytes <= rawHeadroom && 4 * win <= r.rawAllocation));
            input = !nano ? Input.NONE : tryWindow ? Input.WINDOWED : Input.FULL;
            residentFrames = !nano ? 0 : input == Input.FULL && early ? j.captured : j.used;
            rawBytes = input == Input.WINDOWED ? windowRawBytes : fullRawBytes;
            planeBytes = !nano ? 0 : 4 * (input == Input.WINDOWED ? win : n);
            chunkFrames = !nano ? 0 : (int) Math.min(Math.min(compact ? 4 : 20, residentFrames), r.rawAllocation / planeBytes);
            largestAllocation = Math.max(largestWorkspace, planeBytes * chunkFrames);
            peakBytes = input == Input.WINDOWED ? windowPeakBytes : fullPeakBytes;
            reserveBytes = peakBytes - fixed - rawBytes;
        }
    }
}
