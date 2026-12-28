package com.prismraw.camera;

import java.io.IOException;

/** A single RAW plane. Coordinates and CFA are relative to the first byte of the buffer slice. */
final class RawLayout {
    enum Format {
        RAW_SENSOR(16, 1, 2), RAW10(10, 4, 0), RAW12(12, 2, 0);

        final int bits, group, pixelStride;
        Format(int bits, int group, int pixelStride) {
            this.bits = bits;
            this.group = group;
            this.pixelStride = pixelStride;
        }
    }

    enum Cfa {
        RGGB(0), GRBG(1), GBRG(2), BGGR(3);

        final int redPhase;
        Cfa(int redPhase) { this.redPhase = redPhase; }

        Cfa shifted(int left, int top) {
            return values()[redPhase ^ (left & 1) ^ ((top & 1) << 1)];
        }
    }

    final Format format;
    final Cfa cfa;
    final int width, height, rowStride, left, top, right, bottom, white, requiredBytes;

    // Dynamic white and row padding may vary between frames.
    boolean sameSensorArea(RawLayout other) {
        return format == other.format && cfa == other.cfa && width == other.width && height == other.height
                && left == other.left && top == other.top && right == other.right && bottom == other.bottom;
    }

    // Only accept geometry we can map exactly. A binned or remosaiced stream needs
    // its own validated sensor metadata before it can participate in metering.
    static RawLayout sensorPlane(Format format, Cfa cfa, int width, int height, int rowStride,
                                 int pixelStride, int sensorWidth, int sensorHeight,
                                 int left, int top, int right, int bottom,
                                 Integer dynamicWhite, Integer staticWhite) throws IOException {
        if (cfa == null || left < 0 || top < 0 || right <= left || bottom <= top
                || right > sensorWidth || bottom > sensorHeight)
            throw new IOException("Invalid sensor array metadata");
        if (width == sensorWidth && height == sensorHeight)
            return new RawLayout(format, cfa, width, height, rowStride, pixelStride,
                    left, top, right, bottom, dynamicWhite, staticWhite);
        if (width == right - left && height == bottom - top)
            return new RawLayout(format, cfa.shifted(left, top), width, height, rowStride, pixelStride,
                    0, 0, width, height, dynamicWhite, staticWhite);
        throw new IOException("RAW plane does not match sensor or active array");
    }

    RawLayout(Format format, Cfa cfa, int width, int height, int rowStride, int pixelStride,
              int left, int top, int right, int bottom,
              Integer dynamicWhite, Integer staticWhite) throws IOException {
        if (format == null || cfa == null || width <= 0 || height <= 0 || width % format.group != 0
                || pixelStride != format.pixelStride || left < 0 || left >= right || right > width
                || top < 0 || top >= bottom || bottom > height)
            throw new IOException("Invalid RAW format, dimensions, stride or active array");
        long rowBytes = (long) width * format.bits / 8;
        // Image.Plane need not expose the final row's trailing padding.
        long required = (long) (height - 1) * rowStride + rowBytes;
        if (rowStride < rowBytes || required > Integer.MAX_VALUE)
            throw new IOException("RAW rows do not fit the plane");
        this.format = format;
        this.cfa = cfa;
        this.width = width;
        this.height = height;
        this.rowStride = rowStride;
        this.left = left;
        this.top = top;
        this.right = right;
        this.bottom = bottom;
        this.white = normalizeWhite(format.bits, dynamicWhite, staticWhite);
        this.requiredBytes = (int) required;
    }

    private static int normalizeWhite(int bits, Integer dynamicWhite, Integer staticWhite) throws IOException {
        Integer white = dynamicWhite != null ? dynamicWhite : staticWhite;
        if (white == null || white <= 0 || white > 65535) throw new IOException("Invalid RAW white level");
        if (white < (1 << bits)) return white;
        // Some HALs report native sensor codes even for a narrower packed stream.
        // Use the static ceiling to retain the code width if the dynamic level fell
        // below a power of two. Project the threshold into the retained high bits.
        int ceiling = staticWhite != null && staticWhite <= 65535 ? Math.max(white, staticWhite) : white;
        int sensorBits = Integer.SIZE - Integer.numberOfLeadingZeros(ceiling);
        return white >>> (sensorBits - bits);
    }
}
