package com.prismraw.camera;

import com.prismraw.camera.RawHighlightMeter.Channel;
import com.prismraw.camera.RawHighlightMeter.Stats;
import com.prismraw.camera.RawLayout.Cfa;
import com.prismraw.camera.RawLayout.Format;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;

public final class RawHighlightMeterTest {
    private static void check(boolean condition, String reason) {
        if (!condition) throw new AssertionError(reason);
    }

    private static void raw16() throws IOException {
        ByteBuffer buffer = ByteBuffer.allocate(9 + 12 * 8).order(ByteOrder.LITTLE_ENDIAN);
        buffer.position(9);
        buffer.putShort(9, (short) 65535); // Outside the active array.
        buffer.putShort(9 + 12 + 2, (short) 1022);
        buffer.putShort(9 + 12 + 4, (short) 1023);
        buffer.putShort(9 + 12 + 6, (short) 65535);
        buffer.putShort(9 + 12 + 8, (short) 65535); // Row padding.
        buffer.limit(buffer.capacity() - 4); // Last row has no trailing padding.
        RawLayout layout = new RawLayout(Format.RAW_SENSOR, Cfa.RGGB, 4, 8, 12, 2,
                1, 1, 4, 8, 1023, 4095);
        Stats stats = RawHighlightMeter.scan(buffer, layout, ExposureMetering.STRICT);
        check(stats.clipped == 2 && stats.samples == 21 && stats.white == 1023, "unsigned RAW and crop");
        check(stats.cfa == Cfa.BGGR && stats.tailCode == 65535 && stats.maxCode == 65535,
                "active origin and maximum code for an odd sensor crop");
        check(stats.clipped(Channel.GREEN_BLUE_ROW) == 1 && stats.clipped(Channel.BLUE) == 1
                && stats.samples(Channel.BLUE) == 8, "odd crop retains original Bayer phase");
        check(buffer.position() == 9 && buffer.limit() == buffer.capacity() - 4, "preserve DNG buffer");
        buffer.limit(buffer.limit() - 1);
        try {
            RawHighlightMeter.scan(buffer, layout, ExposureMetering.STRICT);
            throw new AssertionError("accepted a truncated RAW plane");
        } catch (IOException expected) { }
    }

    private static void packed() throws IOException {
        // RAW10 lanes 0..3 have tails 0,1,2,3. Clip only lane 3 of the active row.
        ByteBuffer raw10 = ByteBuffer.wrap(new byte[]{
                -1, -1, -1, -1, -1, -1, -1,
                -1, -1, -1, -1, (byte) 0xe4
        });
        RawLayout ten = new RawLayout(Format.RAW10, Cfa.BGGR, 4, 2, 7, 0,
                1, 1, 4, 2, null, 4095);
        Stats stats = RawHighlightMeter.scan(raw10, ten, ExposureMetering.STRICT);
        check(stats.white == 1023 && stats.samples == 3 && stats.clipped == 1
                && stats.clipped(Channel.RED) == 1 && !ExposureMetering.STRICT.accepts(stats),
                "RAW10 static white, low bits and isolated red clipping");

        // RAW12 low nibble belongs to the first lane. Dynamic white 16000 >> 2 = 4000.
        ByteBuffer raw12 = ByteBuffer.wrap(new byte[]{
                (byte) 249, (byte) 250, 0x0f, -1, -1,
                0, 0, 0
        });
        RawLayout twelve = new RawLayout(Format.RAW12, Cfa.GRBG, 2, 2, 5, 0,
                0, 0, 2, 2, 16000, 16383);
        stats = RawHighlightMeter.scan(raw12, twelve, ExposureMetering.STRICT);
        check(stats.white == 4000 && stats.samples == 4 && stats.clipped == 1
                && stats.clipped(Channel.RED) == 1, "RAW12 dynamic white and padding");
        raw12.put(0, (byte) 255).put(1, (byte) 255).put(2, (byte) 0xfe);
        twelve = new RawLayout(Format.RAW12, Cfa.GRBG, 2, 2, 5, 0, 0, 0, 2, 2, 4095, 16383);
        stats = RawHighlightMeter.scan(raw12, twelve, ExposureMetering.STRICT);
        check(stats.white == 4095 && stats.clipped == 1 && stats.clipped(Channel.RED) == 1,
                "packed-domain threshold and both four-bit tails");
    }

    private static void priority() throws IOException {
        ByteBuffer raw = ByteBuffer.allocateDirect(20000).order(ByteOrder.LITTLE_ENDIAN);
        raw.putShort(0, (short) 1023);
        raw.putShort(2, (short) 1000);
        RawLayout layout = new RawLayout(Format.RAW_SENSOR, Cfa.RGGB, 100, 100, 200, 2,
                0, 0, 100, 100, null, 1023);
        Stats stats = RawHighlightMeter.scan(raw, layout, ExposureMetering.HIGHLIGHT);
        check(stats.rank == 1000 && ExposureMetering.HIGHLIGHT.accepts(stats)
                && !ExposureMetering.STRICT.accepts(stats), "priority excludes permitted tail");
        raw.putShort(2, (short) 1023);
        stats = RawHighlightMeter.scan(raw, layout, ExposureMetering.HIGHLIGHT);
        check(stats.normalizedRank() == 1 && !ExposureMetering.HIGHLIGHT.accepts(stats),
                "one extra clipped site exceeds the limit");
        raw.putShort(0, (short) 4095);
        raw.putShort(2, (short) 1400);
        stats = RawHighlightMeter.scan(raw, layout, ExposureMetering.HIGHLIGHT);
        check(stats.tailCode == 1400 && stats.rank == 1023 && stats.clipped == 2,
                "exclude the allowed brightest site without losing measured excess above white");
    }

    public static void main(String[] args) throws IOException {
        raw16();
        packed();
        priority();
        RawLayout active = RawLayout.sensorPlane(Format.RAW_SENSOR, Cfa.RGGB, 4, 4, 8, 2,
                6, 6, 1, 1, 5, 5, null, 4095);
        check(active.left == 0 && active.top == 0 && active.cfa == Cfa.BGGR,
                "an active-only buffer starts at the cropped Bayer phase");
        try {
            RawLayout.sensorPlane(Format.RAW_SENSOR, Cfa.RGGB, 2, 2, 4, 2,
                    6, 6, 1, 1, 5, 5, null, 4095);
            throw new AssertionError("silently assumed a binned geometry");
        } catch (IOException expected) { }
        try {
            new RawLayout(Format.RAW10, Cfa.RGGB, 4, 2, 4, 0, 0, 0, 4, 2, null, 1023);
            throw new AssertionError("accepted a short packed stride");
        } catch (IOException expected) { }
        System.out.println("RawHighlightMeterTest passed");
    }
}
