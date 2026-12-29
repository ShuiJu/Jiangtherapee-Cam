package com.prismraw.camera;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Matrix;
import android.os.CancellationSignal;

import java.io.EOFException;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.channels.FileChannel;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;

/** Read the single JPEG strip in IFD0 of a JCam N7 DNG. */
final class N7DngPreview {
    private static final byte[] SOFTWARE = "JCam N7 V5\0".getBytes(StandardCharsets.US_ASCII);

    private N7DngPreview() {}

    static final class Unavailable extends IOException {
        Unavailable() { super("原片未嵌入预览，请从 DNG 显影"); }
    }

    static Bitmap read(FileChannel file, int edge, CancellationSignal signal) throws IOException {
        long size = file.size();
        if (size < 8) return null;
        ByteBuffer header = read(file, 0, 8);
        if (header.getInt(0) != 0x002a4949) return null;
        long ifd = Integer.toUnsignedLong(header.getInt(4));
        if (ifd < 8 || ifd > size - 2) return null;
        int count = Short.toUnsignedInt(read(file, ifd, 2).getShort());
        if (count == 0 || count > 256 || size - ifd < 6L + 12L * count) return null;

        ByteBuffer tags = read(file, ifd + 2, 12 * count);
        long offset = 0, length = 0, softwareOffset = 0;
        int orientation = 1;
        boolean reduced = false, jpeg = false, dng = false;
        for (int p = 0; p < tags.limit(); p += 12) {
            int tag = Short.toUnsignedInt(tags.getShort(p));
            int type = Short.toUnsignedInt(tags.getShort(p + 2));
            int n = tags.getInt(p + 4);
            long value = Integer.toUnsignedLong(tags.getInt(p + 8));
            if (n == 1 && type == 4) {
                if (tag == 254) reduced = value == 1;
                else if (tag == 273) offset = value;
                else if (tag == 279) length = value;
            } else if (n == 1 && type == 3) {
                int scalar = Short.toUnsignedInt(tags.getShort(p + 8));
                if (tag == 259) jpeg = scalar == 7;
                else if (tag == 274) orientation = scalar;
            } else if (tag == 305 && type == 2 && n == SOFTWARE.length) {
                softwareOffset = value;
            } else if (tag == 50706 && type == 1 && n == 4) {
                dng = true;
            }
        }
        if (!dng || !jpeg || softwareOffset < 8 || softwareOffset > size - SOFTWARE.length
                || !Arrays.equals(read(file, softwareOffset, SOFTWARE.length).array(), SOFTWARE)) return null;
        // A previewless JCam LinearRaw IFD0 must never trigger a full LibRaw
        // unpack on the gallery / editor first-look thread.
        if (!reduced) throw new Unavailable();
        if (length < 4 || length > 8 * 1024 * 1024L || offset < 8 || offset > size - length) return null;

        signal.throwIfCanceled();
        byte[] data = read(file, offset, (int) length).array();
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inJustDecodeBounds = true;
        BitmapFactory.decodeByteArray(data, 0, data.length, options);
        int longest = Math.max(options.outWidth, options.outHeight);
        if (longest < 1 || longest > 4096 || !"image/jpeg".equals(options.outMimeType)) return null;
        options.inJustDecodeBounds = false;
        options.inSampleSize = 1;
        while (longest / (2 * options.inSampleSize) >= Math.max(1, edge)) options.inSampleSize *= 2;
        Bitmap preview = BitmapFactory.decodeByteArray(data, 0, data.length, options);
        return orient(preview, orientation);
    }

    static Bitmap orient(Bitmap preview, int orientation) {
        if (preview == null || orientation < 2 || orientation > 8) return preview;
        Matrix transform = new Matrix();
        switch (orientation) {
            case 2: transform.setScale(-1, 1); break;
            case 3: transform.setRotate(180); break;
            case 4: transform.setScale(1, -1); break;
            case 5: transform.setRotate(90); transform.postScale(-1, 1); break;
            case 6: transform.setRotate(90); break;
            case 7: transform.setRotate(90); transform.postScale(1, -1); break;
            case 8: transform.setRotate(-90); break;
        }
        Bitmap upright = Bitmap.createBitmap(preview, 0, 0, preview.getWidth(), preview.getHeight(), transform, true);
        if (upright != preview) preview.recycle();
        return upright;
    }

    private static ByteBuffer read(FileChannel file, long offset, int length) throws IOException {
        ByteBuffer data = ByteBuffer.allocate(length).order(ByteOrder.LITTLE_ENDIAN);
        while (data.hasRemaining()) {
            if (file.read(data, offset + data.position()) <= 0) throw new EOFException("Truncated DNG preview");
        }
        data.flip();
        return data;
    }
}
