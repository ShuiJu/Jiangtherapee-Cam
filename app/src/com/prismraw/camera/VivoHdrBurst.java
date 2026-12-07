package com.prismraw.camera;

import android.content.Context;
import android.graphics.ImageFormat;
import android.graphics.Rect;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CaptureRequest;
import android.hardware.camera2.CaptureResult;
import android.hardware.camera2.DngCreator;
import android.hardware.camera2.params.BlackLevelPattern;
import android.media.Image;
import android.os.SystemClock;
import android.util.LongSparseArray;
import android.util.Pair;
import android.util.Rational;
import android.util.Size;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.ByteBuffer;
import java.nio.channels.FileChannel;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/** File-backed Camera2 bracket with timestamp-checked metadata and sensor-native CFA normalization. */
final class VivoHdrBurst implements AutoCloseable {
    private static final int[] EXPOSURE_MARKERS = {0, -100, -200};
    private static final int NR_FRAME_LIMIT = 4;
    final CameraCharacteristics characteristics;
    final int orientation;
    final boolean superRaw;
    final boolean night;
    final int[] markers;
    final long[] timestamps;
    final List<CaptureRequest> requests;
    final CaptureResult[] results;
    final Frame[] frames;
    final File job;
    final long shutterAt;
    final long startedAt = SystemClock.elapsedRealtime();
    private final LongSparseArray<Frame> pending = new LongSparseArray<>();
    private final long discardThrough;
    int received;

    VivoHdrBurst(Context context, CameraCharacteristics characteristics, int orientation,
                 long discardThrough, int[] markers, boolean superRaw, boolean night, long shutterAt,
                 List<CaptureRequest> requests) throws IOException {
        this.superRaw = superRaw;
        this.night = night;
        if (markers.length == 0 || markers.length > 16) throw new IOException("无效的 HDR 拍摄计划");
        this.characteristics = characteristics;
        this.orientation = orientation;
        this.discardThrough = discardThrough;
        this.shutterAt = shutterAt;
        this.requests = requests;
        this.markers = markers.clone();
        timestamps = new long[markers.length];
        results = new CaptureResult[markers.length];
        frames = new Frame[markers.length];
        job = Files.createTempDirectory(context.getCacheDir().toPath(), "vivo-hdr-").toFile();
    }

    static String modeName(boolean superRaw, boolean night) {
        return night ? "夜景" : superRaw ? "SuperRAW" : "AIHDR";
    }

    static boolean supports(CameraCharacteristics characteristics, int format, int width, int height) {
        if (width < 256 || height < 256 || width % 2 != 0 || height % 2 != 0) return false;
        if (format != ImageFormat.RAW_SENSOR && (format != ImageFormat.RAW10 || width % 4 != 0)) return false;
        try {
            cfa(characteristics);
            activeArea(characteristics, width, height);
            return (long) width * height * 2 <= Integer.MAX_VALUE;
        } catch (IOException unavailable) {
            return false;
        }
    }

    void image(Image image) throws IOException {
        long timestamp = image.getTimestamp();
        if (timestamp <= discardThrough || pending.get(timestamp) != null) return;
        for (int i = 0; i < frames.length; i++) {
            if (timestamps[i] != timestamp) continue;
            if (frames[i] == null) {
                frames[i] = new Frame(job, image);
                received++;
            }
            return;
        }
        if (pending.size() + received >= frames.length) throw new IOException("收到额外的 HDR RAW 帧");
        pending.put(timestamp, new Frame(job, image));
    }

    void result(int index, CaptureResult result) throws IOException {
        Long timestamp = result.get(CaptureResult.SENSOR_TIMESTAMP);
        if (timestamp == null || timestamp <= discardThrough || results[index] != null
                || !Double.isFinite(exposure(result))) throw new IOException("HDR RAW 缺少有效的拍摄结果");
        for (long other : timestamps) {
            if (other == timestamp) throw new IOException("HDR RAW 时间戳重复");
        }
        timestamps[index] = timestamp;
        results[index] = result;
        Frame frame = pending.get(timestamp);
        if (frame != null) {
            pending.remove(timestamp);
            frames[index] = frame;
            received++;
        }
    }

    private static double exposure(CaptureResult result) {
        Long time = result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
        Integer iso = result.get(CaptureResult.SENSOR_SENSITIVITY);
        return time != null && time > 0 && iso != null && iso > 0 ? (double) time * iso : Double.NaN;
    }

    static final class Inputs {
        final File[] files;
        final int[] counts, capturedCounts;
        final int[] modelFrameIndices;
        final float[] exposures, exposureSeconds, shot, read, whiteBalance;
        final int reference, width, height;
        final String cfa;
        final int[] clarity;

        Inputs(File[] files, int[] counts, int[] capturedCounts, int[] modelFrameIndices, float[] exposures, float[] exposureSeconds,
               float[] shot, float[] read, float[] whiteBalance, int reference, int width, int height,
               String cfa, int[] clarity) {
            this.files = files;
            this.counts = counts;
            this.capturedCounts = capturedCounts;
            this.modelFrameIndices = modelFrameIndices;
            this.exposures = exposures;
            this.exposureSeconds = exposureSeconds;
            this.shot = shot;
            this.read = read;
            this.whiteBalance = whiteBalance;
            this.reference = reference;
            this.width = width;
            this.height = height;
            this.cfa = cfa;
            this.clarity = clarity;
        }
    }

    Inputs prepare() throws IOException {
        if (received != frames.length) throw new IOException("HDR RAW 帧组尚未接收完整");
        ArrayList<File> files = new ArrayList<>();
        int[] counts = new int[3], capturedCounts = new int[3];
        int[] modelFrameIndices = new int[markers.length];
        float[] exposures = new float[3], seconds = new float[3], shot = new float[3], read = new float[3];
        int groups = 0, reference = -1;
        double referenceExposure = 0;
        Frame first = frames[0];
        Rect area = activeArea(characteristics, first.width, first.height);
        String sensorCfa = cfa(characteristics);
        StringBuilder croppedCfa = new StringBuilder(4);
        for (int y = 0; y < 2; y++) for (int x = 0; x < 2; x++)
            croppedCfa.append(sensorCfa.charAt(((y + area.top) & 1) * 2 + ((x + area.left) & 1)));
        // An even-sized mirror toggles the corresponding Bayer phase without moving samples off-grid.
        int bayerFlip = night ? VivoNight.bayerFlip(croppedCfa.toString()) : 0;
        for (Frame frame : frames) {
            if (frame.width != first.width || frame.height != first.height || frame.format != first.format)
                throw new IOException("HDR RAW 帧几何发生变化");
        }
        int selectedEv0 = -1;
        int ev0Count = 0;
        int[] clarity = new int[markers.length];
        for (int marker : markers) if (marker == 0) ev0Count++;
        if (ev0Count > 1) {
            int phase = VivoHdrReference.greenPhase(sensorCfa);
            for (int i = 0; i < markers.length; i++) {
                if (markers[i] != 0) continue;
                Frame frame = frames[i];
                int bits = 32 - Integer.numberOfLeadingZeros(white(characteristics, results[i], frame.format));
                clarity[i] = VivoHdrReference.clarity(frame.packed(), frame.format == ImageFormat.RAW10,
                        frame.rowBytes, frame.width, frame.height, bits, phase);
            }
            selectedEv0 = VivoHdrReference.ordinaryEv0(markers, clarity);
        }
        int inputLimit = night ? VivoNight.FRAME_COUNT : superRaw ? 1 : NR_FRAME_LIMIT;
        for (int marker : EXPOSURE_MARKERS) {
            int count = 0;
            double groupExposure = 0, groupShot = 0, groupRead = 0;
            int groupReference = marker == 0 ? selectedEv0 : -1;
            for (int order = groupReference >= 0 ? -1 : 0; order < markers.length; order++) {
                int i = order < 0 ? groupReference : order;
                if ((order >= 0 && i == groupReference) || markers[i] != marker) continue;
                double actual = exposure(results[i]);
                if (count == 0) {
                    groupExposure = actual;
                    seconds[groups] = (float) (results[i].get(CaptureResult.SENSOR_EXPOSURE_TIME) * 1e-9);
                }
                count++;
                if (Math.abs(actual / groupExposure - 1) > .01)
                    throw new IOException("HDR 同档曝光不一致");
                if (reference < 0) {
                    reference = i;
                    referenceExposure = actual;
                }
                if (count > inputLimit) continue;
                Frame frame = frames[i];
                double[] noise = noise(results[i], sensorCfa);
                groupShot += noise[0];
                groupRead += noise[1];
                File normalized = new File(job, "normalized-" + i + ".u16");
                frame.normalize(normalized, area, black(characteristics, results[i]),
                        white(characteristics, results[i], frame.format), night ? VivoNight.INPUT_PEDESTAL : 0,
                        bayerFlip);
                modelFrameIndices[files.size()] = i;
                files.add(normalized);
            }
            if (count == 0) continue;
            float ratio = (float) (groupExposure / referenceExposure);
            if (groups > 0 && !(ratio < exposures[groups - 1]))
                throw new IOException("传感器曝光边界无法区分 HDR 档位");
            int modelCount = Math.min(count, inputLimit);
            counts[groups] = modelCount;
            capturedCounts[groups] = count;
            exposures[groups] = ratio;
            shot[groups] = (float) (groupShot / modelCount);
            read[groups] = (float) (groupRead / modelCount);
            groups++;
        }
        if (reference < 0 || groups == 0 || markers[reference] != 0)
            throw new IOException("HDR 拍摄计划缺少基准曝光");
        return new Inputs(files.toArray(new File[0]), Arrays.copyOf(counts, groups),
                Arrays.copyOf(capturedCounts, groups), Arrays.copyOf(modelFrameIndices, files.size()),
                Arrays.copyOf(exposures, groups), Arrays.copyOf(seconds, groups),
                Arrays.copyOf(shot, groups), Arrays.copyOf(read, groups),
                whiteBalance(results[reference]), reference, area.width(), area.height(), croppedCfa.toString(), clarity);
    }

    void writeDng(int index, OutputStream output) throws Exception {
        Frame frame = frames[index];
        try (DngCreator dng = new DngCreator(characteristics, results[index])) {
            dng.setOrientation(orientation);
            dng.setDescription("JCam original Camera2 HDR bracket");
            dng.writeByteBuffer(output, new Size(frame.width, frame.height), frame.unpacked(), 0);
        }
    }

    static String cfa(CameraCharacteristics characteristics) throws IOException {
        Integer layout = characteristics.get(CameraCharacteristics.SENSOR_INFO_COLOR_FILTER_ARRANGEMENT);
        if (layout == null || layout < 0 || layout > 3) throw new IOException("需要标准 Bayer RAW");
        return new String[]{"RGGB", "GRBG", "GBRG", "BGGR"}[layout];
    }

    static Rect activeArea(CameraCharacteristics characteristics, int width, int height) throws IOException {
        Rect active = characteristics.get(CameraCharacteristics.SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE);
        if (active == null) active = characteristics.get(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE);
        if (active != null) {
            if (active.width() == width && active.height() == height
                    && (active.left & 1) == 0 && (active.top & 1) == 0)
                return new Rect(0, 0, width, height);
            Size sensor = characteristics.get(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE);
            if (sensor != null && sensor.getWidth() == width && sensor.getHeight() == height
                    && active.left >= 0 && active.top >= 0 && active.right <= width && active.bottom <= height
                    && active.width() >= 256 && active.height() >= 256
                    && active.width() % 2 == 0 && active.height() % 2 == 0)
                return new Rect(active);
        }
        throw new IOException("无法确定 HDR RAW 的有效传感器区域");
    }

    static float[] black(CameraCharacteristics characteristics, CaptureResult result) throws IOException {
        float[] actual = result.get(CaptureResult.SENSOR_DYNAMIC_BLACK_LEVEL);
        if (actual == null) {
            BlackLevelPattern pattern = characteristics.get(CameraCharacteristics.SENSOR_BLACK_LEVEL_PATTERN);
            if (pattern == null) throw new IOException("缺少 HDR RAW 黑电平");
            actual = new float[4];
            for (int i = 0; i < 4; i++) actual[i] = pattern.getOffsetForIndex(i % 2, i / 2);
        }
        if (actual.length != 4) throw new IOException("HDR RAW 黑电平格式无效");
        return actual;
    }

    static int white(CameraCharacteristics characteristics, CaptureResult result, int format) throws IOException {
        Integer white = result.get(CaptureResult.SENSOR_DYNAMIC_WHITE_LEVEL);
        if (white == null) white = characteristics.get(CameraCharacteristics.SENSOR_INFO_WHITE_LEVEL);
        if (white == null || white <= 0 || white > (format == ImageFormat.RAW10 ? 1023 : 65535))
            throw new IOException("HDR RAW 白电平无效");
        return white;
    }

    private static double[] noise(CaptureResult result, String cfa) throws IOException {
        Pair<Double, Double>[] profile = result.get(CaptureResult.SENSOR_NOISE_PROFILE);
        if (profile == null || profile.length != 4) throw new IOException("HDR RAW 缺少传感器噪声标定");
        double shot = 0, read = 0;
        for (int i = 0; i < 4; i++) {
            if (cfa.charAt(i) != 'G') continue;
            Pair<Double, Double> channel = profile[i];
            if (channel == null || channel.first == null || channel.second == null
                    || !Double.isFinite(channel.first) || channel.first <= 0
                    || !Double.isFinite(channel.second) || channel.second < 0)
                throw new IOException("HDR RAW 噪声标定无效");
            shot += channel.first * .5;
            read += channel.second * .5;
        }
        return new double[]{shot, read};
    }

    private static float[] whiteBalance(CaptureResult result) throws IOException {
        Rational[] neutral = result.get(CaptureResult.SENSOR_NEUTRAL_COLOR_POINT);
        if (neutral == null || neutral.length != 3) throw new IOException("HDR RAW 缺少原生白平衡");
        float[] gains = new float[3];
        for (int i = 0; i < gains.length; i++) {
            gains[i] = (float) (neutral[1].doubleValue() / neutral[i].doubleValue());
            if (!(gains[i] > 0) || !Float.isFinite(gains[i])) throw new IOException("HDR RAW 白平衡无效");
        }
        return gains;
    }

    static final class Frame {
        final File path;
        final int width, height, format, rowBytes;

        Frame(File job, Image image) throws IOException {
            width = image.getWidth();
            height = image.getHeight();
            format = image.getFormat();
            rowBytes = format == ImageFormat.RAW10 ? width / 4 * 5 : width * 2;
            Image.Plane plane = image.getPlanes()[0];
            int stride = plane.getRowStride();
            ByteBuffer source = plane.getBuffer().slice();
            if ((format != ImageFormat.RAW10 && format != ImageFormat.RAW_SENSOR)
                    || stride < rowBytes || (long) (height - 1) * stride + rowBytes > source.remaining()
                    || (format == ImageFormat.RAW_SENSOR && plane.getPixelStride() != 2))
                throw new IOException("HDR RAW 行格式不完整");
            path = File.createTempFile("capture-", ".raw", job);
            try (FileOutputStream output = new FileOutputStream(path)) {
                FileChannel channel = output.getChannel();
                if (stride == rowBytes) {
                    source.limit(rowBytes * height);
                    while (source.hasRemaining()) channel.write(source);
                } else {
                    for (int y = 0; y < height; y++) {
                        source.limit(y * stride + rowBytes);
                        source.position(y * stride);
                        while (source.hasRemaining()) channel.write(source);
                    }
                }
            } catch (IOException error) {
                path.delete();
                throw error;
            }
        }

        ByteBuffer packed() throws IOException {
            try (FileInputStream input = new FileInputStream(path)) {
                return input.getChannel().map(FileChannel.MapMode.READ_ONLY, 0, path.length());
            }
        }

        ByteBuffer unpacked() throws IOException {
            ByteBuffer source = packed();
            return format == ImageFormat.RAW10 ? RawStore.unpackRaw10(source, width, height, rowBytes) : source;
        }

        void normalize(File target, Rect area, float[] black, int white, int pedestal, int bayerFlip) throws IOException {
            short[][] lut = new short[4][white + 1];
            for (int phase = 0; phase < 4; phase++) {
                if (!Float.isFinite(black[phase]) || black[phase] < 0 || black[phase] >= white)
                    throw new IOException("HDR RAW 黑白电平不一致");
                for (int value = 0; value <= white; value++) {
                    lut[phase][value] = (short) (pedestal + Math.round(Math.max(0f, (value - black[phase])
                            / (white - black[phase])) * (VivoAihdr.WHITE_LEVEL - pedestal)));
                }
            }
            ByteBuffer input = packed();
            byte[] row = new byte[rowBytes], output = new byte[area.width() * 2];
            int xStep = (bayerFlip & 1) == 0 ? 1 : -1;
            int yStep = (bayerFlip & 2) == 0 ? 1 : -1;
            int xStart = xStep > 0 ? area.left : area.right - 1;
            int yStart = yStep > 0 ? area.top : area.bottom - 1;
            try (FileOutputStream stream = new FileOutputStream(target)) {
                for (int i = 0, y = yStart; i < area.height(); i++, y += yStep) {
                    input.position(y * rowBytes);
                    input.get(row);
                    for (int x = xStart, j = 0; j < output.length; x += xStep) {
                        int code;
                        if (format == ImageFormat.RAW10) {
                            int group = (x / 4) * 5, phase = x % 4;
                            code = ((row[group + phase] & 255) << 2) | ((row[group + 4] >> (phase * 2)) & 3);
                        } else {
                            code = (row[2 * x] & 255) | ((row[2 * x + 1] & 255) << 8);
                        }
                        short value = lut[(y & 1) * 2 + (x & 1)][Math.min(code, white)];
                        output[j++] = (byte) value;
                        output[j++] = (byte) (value >> 8);
                    }
                    stream.write(output);
                }
            }
        }
    }

    @Override public void close() {
        File[] contents = job.listFiles();
        if (contents != null) for (File file : contents) file.delete();
        job.delete();
    }
}
