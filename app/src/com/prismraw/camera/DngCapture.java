package com.prismraw.camera;

import java.io.IOException;
import java.io.InputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;

/** Camera2 DngCreator writes some Exif tags in IFD0, outside the framework's Exif directory. */
final class DngCapture {
    final Map<String, String> attributes = new HashMap<>();
    long numerator, denominator;

    static DngCapture read(InputStream input) throws IOException {
        DngCapture capture = new DngCapture();
        byte[] header = new byte[64 * 1024];
        int size = 0;
        while (size < header.length) {
            int n = input.read(header, size, header.length - size);
            if (n <= 0) break;
            size += n;
        }
        ByteBuffer b = ByteBuffer.wrap(header, 0, size);
        if (size < 10) return capture;
        if (b.getShort(0) == 0x4949) b.order(ByteOrder.LITTLE_ENDIAN);
        else if (b.getShort(0) != 0x4d4d) return capture;
        if (b.getShort(2) != 42) return capture;
        int root = b.getInt(4);
        if (root < 8 || root > size - 6) return capture;
        int count = b.getShort(root) & 0xffff;
        if (count > (size - root - 6) / 12) return capture;
        for (int i = 0; i < count; i++) capture.entry(b, root + 2 + 12 * i);
        return capture;
    }

    private void entry(ByteBuffer b, int at) {
        int tag = b.getShort(at) & 0xffff, type = b.getShort(at + 2);
        int count = b.getInt(at + 4), offset = b.getInt(at + 8);
        if (tag == 34855 && count == 1) {
            int iso = type == 3 ? b.getShort(at + 8) & 0xffff : type == 4 ? offset : 0;
            if (iso > 0 && iso < 65535) attributes.put("ISOSpeedRatings", Integer.toString(iso));
        } else if ((tag == 36867 || tag == 42036) && type == 2 && count > 1 && count <= 160) {
            int start = count <= 4 ? at + 8 : offset;
            if (start < 8 || start > b.limit() - count || b.get(start + count - 1) != 0) return;
            for (int i = start; i < start + count - 1; i++)
                if (b.get(i) < 32 || b.get(i) > 126) return;
            attributes.put(tag == 36867 ? "DateTimeOriginal" : "LensModel",
                    new String(b.array(), start, count - 1, StandardCharsets.US_ASCII));
        } else if ((tag == 33434 || tag == 33437 || tag == 37386) && type == 5 && count == 1) {
            if (offset < 8 || offset > b.limit() - 8) return;
            long n = b.getInt(offset) & 0xffffffffL, d = b.getInt(offset + 4) & 0xffffffffL;
            if (n == 0 || d == 0) return;
            if (tag == 33434) {
                numerator = n;
                denominator = d;
                attributes.put("ExposureTime", Double.toString((double) n / d));
            } else if (tag == 33437) {
                attributes.put("FNumber", Double.toString((double) n / d));
            } else {
                attributes.put("FocalLength", n + "/" + d);
            }
        }
    }
}
