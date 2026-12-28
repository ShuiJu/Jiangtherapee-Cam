package com.prismraw.camera;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.function.BooleanSupplier;

/** Measures active photosites without changing the buffer subsequently used for DNG export. */
final class RawHighlightMeter {
    enum Channel { RED, GREEN_RED_ROW, GREEN_BLUE_ROW, BLUE }

    static final class Stats {
        final long clipped, samples;
        final int white, rank, tailCode, maxCode;
        final ExposureMetering policy;
        final RawLayout.Cfa cfa; // phase at the active top-left, even for a full sensor plane
        final RawClipping.Grid grid;
        private final long[] counts, clips;

        private Stats(long clipped, long samples, RawLayout layout, ExposureMetering policy,
                      int tailCode, long[] counts, long[] clips, RawClipping.Grid grid) {
            this.clipped = clipped;
            this.samples = samples;
            this.policy = policy;
            cfa = layout.cfa.shifted(layout.left, layout.top);
            white = layout.white;
            maxCode = (1 << layout.format.bits) - 1;
            this.tailCode = tailCode;
            rank = Math.min(white, tailCode);
            this.counts = counts;
            this.clips = clips;
            this.grid = grid;
        }

        long samples(Channel channel) { return counts[channel.ordinal()]; }
        long clipped(Channel channel) { return clips[channel.ordinal()]; }
        double normalizedRank() { return rank / (double) white; }
    }

    static Stats scan(ByteBuffer source, RawLayout layout, ExposureMetering mode) throws IOException {
        return scan(source, layout, mode, () -> false);
    }

    static Stats scan(ByteBuffer source, RawLayout layout, ExposureMetering mode,
                      BooleanSupplier cancelled) throws IOException {
        return scan(source,layout,mode,cancelled,false);
    }

    static Stats scan(ByteBuffer source, RawLayout layout, ExposureMetering mode,
                      BooleanSupplier cancelled, boolean spatial) throws IOException {
        if (source.remaining() < layout.requiredBytes) throw new IOException("Truncated RAW plane");
        ByteBuffer input = source.slice().order(ByteOrder.LITTLE_ENDIAN);
        long samples = (long) (layout.right - layout.left) * (layout.bottom - layout.top);
        long allowed = mode.allowedClipped(samples);
        int white = layout.white;
        RawClipping.Grid grid=spatial && mode!=ExposureMetering.STANDARD
                ? new RawClipping.Grid(layout.right-layout.left,layout.bottom-layout.top) : null;
        // Keep above-white codes for prediction. The exact rule still counts every site >= white.
        int[] histogram = allowed > 0 ? new int[1 << layout.format.bits] : null;
        long[] counts = new long[4], clips = new long[4];
        int group = layout.format.group;
        int tailBits = layout.format.bits - 8;
        int tailMask = (1 << tailBits) - 1;
        long clipped = 0;
        int peak = 0;
        for (int y = layout.top; y < layout.bottom; y++) {
            if (cancelled.getAsBoolean()) throw new IOException("RAW scan cancelled");
            int row = y * layout.rowStride;
            int phase = ((y & 1) << 1) ^ layout.cfa.redPhase;
            for (int x = layout.left; x < layout.right; x++) {
                int value;
                if (layout.format == RawLayout.Format.RAW_SENSOR) {
                    value = input.getShort(row + 2 * x) & 0xffff;
                } else {
                    int lane = x & (group - 1);
                    int base = row + (x / group) * (group + 1);
                    value = ((input.get(base + lane) & 255) << tailBits)
                            | ((input.get(base + group) >>> (lane * tailBits)) & tailMask);
                }
                int channel = phase ^ (x & 1);
                counts[channel]++;
                if (value >= white) {
                    clipped++;
                    clips[channel]++;
                    if (grid!=null) grid.hit(x-layout.left,y-layout.top,channel);
                }
                if (histogram != null) {
                    histogram[value]++;
                } else if (value > peak) {
                    peak = value;
                }
            }
        }
        // Rank immediately below the permitted tail, including already-clipped sites.
        if (histogram != null) {
            long skip = allowed;
            for (peak = histogram.length - 1; peak > 0 && skip >= histogram[peak]; peak--) skip -= histogram[peak];
        }
        return new Stats(clipped, samples, layout, mode, peak, counts, clips,grid);
    }
}
