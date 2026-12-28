package com.prismraw.camera;

import java.io.ByteArrayInputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;

public final class DngCaptureTest {
    private static void tag(ByteBuffer b, int id, int type, int count, int value) {
        b.putShort((short) id).putShort((short) type).putInt(count);
        if (type == 3) b.putShort((short) value).putShort((short) 0);
        else b.putInt(value);
    }

    public static void main(String[] args) throws Exception {
        for (ByteOrder order : new ByteOrder[]{ByteOrder.BIG_ENDIAN, ByteOrder.LITTLE_ENDIAN}) {
            ByteBuffer b = ByteBuffer.allocate(128).order(order);
            b.putShort((short) (order == ByteOrder.LITTLE_ENDIAN ? 0x4949 : 0x4d4d));
            b.putShort((short) 42).putInt(8).putShort((short) 6);
            tag(b, 33434, 5, 1, 86);
            tag(b, 33437, 5, 1, 94);
            tag(b, 34855, 3, 1, 838);
            tag(b, 36867, 2, 20, 102);
            tag(b, 37386, 5, 1, Integer.MAX_VALUE);
            tag(b, 42036, 2, 6, 122);
            b.putInt(0).putInt(14108173).putInt(1000000000).putInt(240).putInt(100);
            b.put("2026:12:28 21:28:52\0Tele1\0".getBytes(StandardCharsets.US_ASCII));
            DngCapture capture = DngCapture.read(new ByteArrayInputStream(b.array()));
            assert capture.numerator == 14108173 && capture.denominator == 1000000000;
            assert "838".equals(capture.attributes.get("ISOSpeedRatings"));
            assert "2.4".equals(capture.attributes.get("FNumber"));
            assert "2026:12:28 21:28:52".equals(capture.attributes.get("DateTimeOriginal"));
            assert "Tele1".equals(capture.attributes.get("LensModel"));
            assert !capture.attributes.containsKey("FocalLength");
            b.putInt(90, 0).putShort(42, (short) 0);
            capture = DngCapture.read(new ByteArrayInputStream(b.array()));
            assert !capture.attributes.containsKey("ExposureTime");
            assert !capture.attributes.containsKey("ISOSpeedRatings");
            for (int size = 0; size < 86; size++)
                assert DngCapture.read(new ByteArrayInputStream(Arrays.copyOf(b.array(), size))).attributes.isEmpty();
        }
    }
}
