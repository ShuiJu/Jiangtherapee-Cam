package com.prismraw.camera;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Matrix;
import android.hardware.camera2.CaptureResult;
import android.os.ParcelFileDescriptor;
import android.os.SystemClock;
import android.util.Log;

import org.json.JSONObject;
import org.json.JSONArray;

import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Date;
import java.util.Locale;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.function.Consumer;
import java.util.ArrayList;
import java.util.List;

/** Produces a full-resolution N7 V5 linear DNG and JPEG from the selected RAW frames. */
final class N7Job {
    private static final String TAG = "JCamN7";
    private static final String WEIGHTS = "N7-N20 Fast-steered noise-mismatch EMA 24800";
    private static final String[] STAGES = {"setupAndRegistrationMs", "frameCheckMs", "featuresMs",
        "priorMs", "renderMs", "nativeMs", "peakRssKiB", "tiles", "graphCells", "haloCells",
        "frameInferenceMs", "mappedInputs", "copiedInputs", "lookaheadSubmitMs", "registeredFrames",
        "dngRasterWriteMs", "dngClippedSamples", "dngOffset", "dngBlack", "dngScale", "dngWhite",
        "renderExposureScale", "lensShadingMaps", "darktableEv", "meterSamples", "renderCpuMs", "renderWaitMs",
        "lookaheadWaitMs", "rawUploadMs"};

    interface Progress { void update(int done, int total); }

    private final Progress listener;
    private final File alignmentLog;
    private Process matcher;
    private boolean alignmentReady;

    private N7Job(Progress listener, File job) {
        this.listener = listener;
        alignmentLog = new File(job, "alignment.log");
    }

    static boolean available(Context context) {
        return new File(context.getApplicationInfo().nativeLibraryDir, "libJCamN7.so").isFile();
    }

    void progress(int done, int total) {
        listener.update(done, total);
        if (done == 1 || done == total || done % 8 == 0) Log.i(TAG, "Prior tile " + done + "/" + total);
    }

    static RawStore.Saved merge(Context context, JsrSfBurst capture, int[] selectedIndices, Progress progress,
                                Consumer<N7Htp.Fallback> onFallback) throws Exception {
        long started = SystemClock.elapsedRealtime();
        try {
            System.loadLibrary("JCamN7");
        } catch (UnsatisfiedLinkError error) {
            throw new IOException("无法加载 N7 V5 引擎", error);
        }
        File job = Files.createTempDirectory(context.getCacheDir().toPath(), "n7-").toFile();
        N7Job worker = new N7Job(progress, job);
        Bitmap bitmap = null;
        try {
            JsrSfBurst batch = capture.select(selectedIndices);
            long needed=(long) batch.frames[0].width*batch.frames[0].height*(7*batch.frames.length+30);
            if(job.getUsableSpace()<needed) throw new IOException("N7 临时存储空间不足");
            Decoded[] inputs;
            try {
                inputs = decodeBurst(batch, job);
            } finally {
                capture.close();
            }
            Decoded first=inputs[0];
            int width=first.width, height=first.height, flip=first.flip;
            int[] phase=first.phase;
            float[] noise = new float[batch.frames.length * 8];
            boolean measureNoise = temporalNoiseEnabled(context);
            noiseProfile(batch, noise);
            double[] color=DngColor.cameraToSrgb(first.metadata,new EditRecipe());
            for(Decoded next:inputs) {
                if(width!=next.width || height!=next.height || flip!=next.flip)
                    throw new IOException("连拍 RAW 的尺寸或方向发生变化");
                if(!Arrays.equals(phase,next.phase)) throw new IOException("连拍 RAW 的 CFA 发生变化");
            }
            worker.startAlignment(context.getApplicationContext(), batch, inputs, color, job, measureNoise);
            long inputMs = SystemClock.elapsedRealtime() - started;
            boolean rotate = flip == 5 || flip == 6;
            int jpegWidth = 2 * (rotate ? height : width);
            int jpegHeight = 2 * (rotate ? width : height);
            Log.i(TAG, "Input ready: " + batch.frames.length + " x " + width + "x" + height + " in " + inputMs + " ms");
            bitmap = Bitmap.createBitmap(jpegWidth, jpegHeight, Bitmap.Config.ARGB_8888);
            long acceleratorStart = SystemClock.elapsedRealtime();
            N7Htp.Job htp = N7Htp.openJob(context, onFallback);
            File kernel = new File(job, "kernels.cl");
            try (java.io.InputStream source = context.getAssets().open("n7v5/kernels.cl")) {
                Files.copy(source, kernel.toPath());
            }
            long acceleratorMs = SystemClock.elapsedRealtime() - acceleratorStart;
            JSONObject temporalNoise = worker.temporalNoise(job, first, batch.frames.length, noise, measureNoise);
            double[] values = worker.runNative(htp, kernel.getPath(), job.getPath(), width, height,
                flip, phase, noise, color, batch.n7PreviewExposureScale, bitmap, 320);
            for (int i = 0; i < inputs.length; i++) {
                new File(job, i+".f32").delete();
                new File(job, i+".u8").delete();
                new File(job, i+".u16").delete();
            }
            long previewStart = SystemClock.elapsedRealtime();
            writeDngPreview(job, bitmap, flip);
            long previewMs = SystemClock.elapsedRealtime() - previewStart;
            File encoded = new File(job, "encoded.jpg");
            File jpeg = new File(job, "result.jpg");
            long packStart = SystemClock.elapsedRealtime();
            Process pack = worker.startDng(context.getApplicationContext(), job, batch, 2 * width, 2 * height, values);
            long packLaunchMs = SystemClock.elapsedRealtime() - packStart;
            long jpegMs, dngWaitMs;
            File dng;
            try {
                long encodeStart = SystemClock.elapsedRealtime();
                encodeJpeg(bitmap, encoded, 95);
                bitmap.recycle();
                bitmap = null;
                try (FileInputStream in = new FileInputStream(encoded);
                     BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(jpeg))) {
                    JpegProfile.replace(in, out, FilmEngine.asset(context, "srgb.icc"));
                }
                jpegMs = previewMs + SystemClock.elapsedRealtime() - encodeStart;
                long waitStart = SystemClock.elapsedRealtime();
                dng = worker.finishDng(job, pack);
                dngWaitMs = packLaunchMs + SystemClock.elapsedRealtime() - waitStart;
            } finally {
                stopProcess(pack);
            }
            long publishStart = SystemClock.elapsedRealtime();
            String stamp = new SimpleDateFormat("yyyyMMdd_HHmmss_SSS", Locale.US).format(new Date());
            String name = "JCam_N7V5_" + stamp + "_" + jpegWidth + "x" + jpegHeight;
            RawStore.Saved saved = RawStore.publishFiles(context, new File[]{jpeg, dng}, new String[]{name+".jpg", name+".dng"},
                new JSONObject().put("capture", WEIGHTS));
            JSONObject metrics = new JSONObject().put("name", name).put("frames", batch.frames.length)
                .put("inputWidth", width).put("inputHeight", height).put("width", jpegWidth).put("height", jpegHeight)
                .put("referenceIso", batch.results[0].get(CaptureResult.SENSOR_SENSITIVITY))
                .put("referenceExposureNs", batch.results[0].get(CaptureResult.SENSOR_EXPOSURE_TIME))
                .put("inputMs", inputMs).put("acceleratorSetupMs", acceleratorMs).put("jpegMs", jpegMs)
                .put("dngFinalizeMs", dngWaitMs).put("dngBytes", dng.length())
                .put("previewExposureScale", batch.n7PreviewExposureScale)
                .put("publishMs", SystemClock.elapsedRealtime() - publishStart)
                .put("processingMs", SystemClock.elapsedRealtime() - started)
                .put("networkBackend", htp.backend()).put("weights", WEIGHTS)
                .put("registration", "Classic ARM NEON").put("noisePrior", "ISO calibration")
                .put("temporalNoise", temporalNoise);
            for (int i = 0; i < STAGES.length; i++) metrics.put(STAGES[i], values[i]);
            Log.i(TAG, metrics.toString());
            RawStore.audit(context, "n7-processing.json", metrics);
            return saved;
        } catch (OutOfMemoryError error) {
            throw new IOException("内存不足，无法完成 N7 全分辨率输出", error);
        } finally {
            if (bitmap != null) bitmap.recycle();
            worker.stopAlignment();
            JsrSfProcessor.deleteJob(job);
        }
    }

    private static void encodeJpeg(Bitmap image, File file, int quality) throws IOException {
        try (BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(file))) {
            if (!image.compress(Bitmap.CompressFormat.JPEG, quality, out)) throw new IOException("N7 JPEG 编码失败");
        }
    }

    private static void writeDngPreview(File job, Bitmap upright, int flip) throws IOException {
        int w = upright.getWidth(), h = upright.getHeight();
        float scale = Math.min(1f, 1600f / Math.max(w, h));
        Bitmap small = Bitmap.createScaledBitmap(upright, Math.max(1, Math.round(w * scale)),
            Math.max(1, Math.round(h * scale)), true);
        Bitmap preview = small;
        try {
            int degrees = flip == 6 ? -90 : flip == 5 ? 90 : flip == 3 ? 180 : 0;
            if (degrees != 0) {
                Matrix rotation = new Matrix();
                rotation.setRotate(degrees);
                preview = Bitmap.createBitmap(small, 0, 0, small.getWidth(), small.getHeight(), rotation, true);
            }
            encodeJpeg(preview, new File(job, "dng-preview.jpg"), 92);
        } finally {
            if (preview != small) preview.recycle();
            if (small != upright) small.recycle();
        }
    }

    private Process startDng(Context context, File job, JsrSfBurst batch, int width, int height, double[] nativeMetrics)
            throws Exception {
        CaptureResult result = batch.results[0];
        JSONObject spec = new JSONObject().put("width", width).put("height", height)
            .put("orientation", batch.orientation)
            .put("iso", result.get(CaptureResult.SENSOR_SENSITIVITY))
            .put("exposureNs", result.get(CaptureResult.SENSOR_EXPOSURE_TIME))
            .put("aperture", result.get(CaptureResult.LENS_APERTURE))
            .put("offset", (int) nativeMetrics[17]).put("black", (int) nativeMetrics[18])
            .put("scale", (int) nativeMetrics[19]).put("white", (int) nativeMetrics[20])
            .put("renderExposureScale", nativeMetrics[21]).put("darktableAuto", nativeMetrics[24] > 0);
        Files.write(new File(job, "n7-dng.json").toPath(), spec.toString().getBytes(StandardCharsets.UTF_8));
        return JsrSfProcessor.engine(context, job, "n7_dng.py", new File(job, "dng.log")).start();
    }

    private File finishDng(File job, Process pack) throws IOException, InterruptedException {
        int status = pack.waitFor();
        File log = new File(job, "dng.log");
        if (log.length() > 0 && log.length() < 64 * 1024) {
            for (String line : Files.readAllLines(log.toPath(), StandardCharsets.UTF_8)) Log.i(TAG, line);
        }
        if (status != 0) throw new IOException("N7 DNG 封装失败，退出码 " + status);
        return new File(job, "result.dng");
    }

    private void startAlignment(Context app, JsrSfBurst batch, Decoded[] inputs, double[] color, File job,
                                boolean measureNoise) throws Exception {
        Decoded reference = inputs[0];
        Integer iso = batch.results[0].get(CaptureResult.SENSOR_SENSITIVITY);
        JSONArray frameSpecs = new JSONArray();
        for (Decoded frame : inputs) frameSpecs.put(frame.classic);
        JSONObject spec = new JSONObject().put("width", reference.width).put("height", reference.height)
            .put("iso", iso == null || iso <= 0 ? 100 : iso)
            .put("cfa", new JSONArray(reference.phase)).put("frames", frameSpecs)
            .put("renderExposureScale", batch.n7PreviewExposureScale)
            .put("measureNoise", measureNoise);
        if (batch.n7AutoEv != null) {
            spec.put("autoEv", batch.n7AutoEv).put("cameraToSrgb", new JSONArray(color));
        }
        Files.write(new File(job, "n7-classic.json").toPath(), spec.toString().getBytes(StandardCharsets.UTF_8));
        matcher = JsrSfProcessor.engine(app, job, "n7_align.py", alignmentLog).start();
    }

    void awaitAlignment() throws IOException, InterruptedException {
        if (alignmentReady) return;
        int status = matcher.waitFor();
        if (alignmentLog.length() > 0 && alignmentLog.length() < 64 * 1024) {
            for (String line : Files.readAllLines(alignmentLog.toPath(), StandardCharsets.UTF_8)) Log.i(TAG, line);
        }
        if (status != 0) throw new IOException("Classic NEON 配准失败，退出码 " + status);
        alignmentReady = true;
    }

    private void stopAlignment() {
        stopProcess(matcher);
    }

    private static void stopProcess(Process process) {
        if (process == null || !process.isAlive()) return;
        process.destroyForcibly();
        boolean interrupted = false;
        while (process.isAlive()) {
            try { process.waitFor(); }
            catch (InterruptedException stopping) { interrupted = true; }
        }
        if (interrupted) Thread.currentThread().interrupt();
    }

    private static void noiseProfile(JsrSfBurst batch, float[] values) {
        for (int f = 0; f < batch.frames.length; ++f) {
            Integer iso = batch.results[f].get(CaptureResult.SENSOR_SENSITIVITY);
            writeNoise(values, 8*f, iso);
        }
    }

    private JSONObject temporalNoise(File job, Decoded reference, int frames, float[] noise,
                                     boolean measureNoise) throws Exception {
        JSONObject summary = new JSONObject();
        if (!measureNoise) return summary.put("mode", "iso_calibration");
        awaitAlignment();
        long started = SystemClock.elapsedRealtime();
        double black = 0;
        for (int p = 0; p < 4; p++) black += reference.classic.getJSONArray(p).getDouble(0) / 4;
        // The f32 plane is already normalized per pixel. This span only scales the statistics.
        double span = reference.metadata.getDouble("white") - black;
        JSONObject neif = readNeif(job);
        JSONArray neifPhases = neif.optJSONArray("phases");
        summary.put("neif", neif);
        double[] neifRead = new double[4], neifShot = new double[4];
        boolean needsFallback = false;
        for (int p = 0; p < 4; p++) {
            JSONObject phase = neifPhases == null ? null : neifPhases.optJSONObject(p);
            if (phase != null) {
                neifRead[p] = positiveVariance(phase.optDouble("readVariance", 0));
                neifShot[p] = positiveVariance(phase.optDouble("shot", 0));
            }
            needsFallback |= neifRead[p] == 0 || neifShot[p] == 0;
        }
        N7TemporalNoise.Estimate estimate = new N7TemporalNoise.Estimate();
        if (needsFallback) {
            try {
                estimate = N7TemporalNoise.estimate(job, reference.width, reference.height, frames, span, noise);
            } catch (IOException error) {
                Log.w(TAG, "N7 temporal noise could not read the aligned RAW samples", error);
            }
        }
        N7TemporalNoise.Phase[] phases = estimate.phases;
        JSONArray measurements = new JSONArray();
        int reads = 0, shots = 0;
        for (int p = 0; p < phases.length; p++) {
            N7TemporalNoise.Phase sample = phases[p];
            double read = neifRead[p] > 0 ? neifRead[p] : sample.read;
            double shot = neifShot[p] > 0 ? neifShot[p] : sample.shot;
            JSONObject phase = new JSONObject().put("phase", p).put("stableTiles", sample.tiles)
                .put("darkTiles", sample.dark).put("brightTiles", sample.bright)
                .put("rowVariance", sample.row).put("fallbackShot", noise[p])
                .put("fallbackReadVariance", noise[p + 4]);
            if (read > 0) {
                reads++;
                phase.put("readSource", neifRead[p] > 0 ? "NEIF" : "N7")
                    .put("readVariance", read).put("readSigmaDn", Math.sqrt(read) * span);
                for (int f = 0; f < frames; f++) noise[8 * f + 4 + p] = (float) read;
            }
            if (shot > 0) {
                shots++;
                phase.put("shotSource", neifShot[p] > 0 ? "NEIF" : "N7").put("shot", shot);
                for (int f = 0; f < frames; f++) noise[8 * f + p] = (float) shot;
            }
            measurements.put(phase);
        }
        summary.put("mode", "aligned_temporal").put("frames", frames)
            .put("alignedFrames", neif.optInt("alignedFrames", estimate.alignedFrames)).put("spanDn", span)
            .put("readPhases", reads).put("shotPhases", shots).put("phases", measurements)
            .put("ms", SystemClock.elapsedRealtime() - started);
        Log.i(TAG, "N7_TEMPORAL_NOISE " + summary);
        return summary;
    }

    private static double positiveVariance(double value) {
        return value > 0 && Double.isFinite(value) ? value : 0;
    }

    private static boolean temporalNoiseEnabled(Context context) {
        return context.getSharedPreferences("preferences", Context.MODE_PRIVATE)
            .getBoolean(N7TemporalNoise.PREFERENCE, true);
    }

    private static JSONObject readNeif(File job) {
        File report = new File(job, "n7-neif.json");
        if (!report.isFile()) return new JSONObject();
        try {
            return new JSONObject(new String(Files.readAllBytes(report.toPath()), StandardCharsets.UTF_8));
        } catch (IOException | org.json.JSONException error) {
            Log.w(TAG, "Could not read the NEIF estimate", error);
            return new JSONObject();
        }
    }

    private static void writeNoise(float[] values, int offset, Integer iso) {
        // Same electron-domain curve as mobile-jsr-sf/run.py, expressed in normalized RAW units.
        int sensitivity = iso == null || iso <= 0 ? 100 : iso;
        double fullwell = 43900.0 * 50.0 / sensitivity;
        double stops = Math.log(sensitivity / 50.0) / Math.log(2.0);
        double read = 20.0 * Math.pow(0.25, Math.max(0.0, Math.min(1.0, stops / 5.0)));
        Arrays.fill(values, offset, offset + 4, (float) (1.0 / fullwell));
        Arrays.fill(values, offset + 4, offset + 8, (float) Math.pow(read / fullwell, 2));
    }

    private static final class Decoded {
        final int width, height, flip;
        final int[] phase;
        final JSONObject metadata;
        final JSONArray classic;

        Decoded(JSONObject metadata, int[] phase, JSONArray classic) throws Exception {
            this.metadata=metadata;
            this.phase=phase;
            this.classic=classic;
            width=metadata.getInt("width");
            height=metadata.getInt("height");
            flip=metadata.getInt("flip");
        }
    }

    private static Decoded[] decodeBurst(JsrSfBurst batch, File job) throws Exception {
        ExecutorService workers=Executors.newFixedThreadPool(3);
        List<Future<Decoded>> tasks=new ArrayList<>(batch.frames.length);
        try {
            for(int i=0;i<batch.frames.length;i++) {
                final int index=i;
                tasks.add(workers.submit(() -> decodeFrame(batch, index, job)));
            }
            Decoded[] inputs=new Decoded[tasks.size()];
            for(int i=0;i<inputs.length;i++) inputs[i]=tasks.get(i).get();
            return inputs;
        } catch(ExecutionException failed) {
            Throwable error=failed.getCause();
            if(error instanceof Exception) throw (Exception)error;
            if(error instanceof OutOfMemoryError) throw (OutOfMemoryError)error;
            throw failed;
        } finally {
            workers.shutdownNow();
            // Finish native readers before the job owner removes their files.
            boolean interrupted=false;
            for(;;) {
                try {
                    if(workers.awaitTermination(1,TimeUnit.SECONDS)) break;
                } catch(InterruptedException stopping) {
                    interrupted=true;
                }
            }
            if(interrupted) Thread.currentThread().interrupt();
        }
    }

    private static Decoded decodeFrame(JsrSfBurst batch, int index, File job) throws Exception {
        File input = new File(job, index + ".dng");
        try {
            try (BufferedOutputStream stream = new BufferedOutputStream(new FileOutputStream(input))) {
                RawStore.writeBurstFrame(batch, index, stream);
            }
            try (ParcelFileDescriptor fd = ParcelFileDescriptor.open(input, ParcelFileDescriptor.MODE_READ_ONLY)) {
                long handle = NativeRaw.open(fd.getFd());
                try {
                    JSONObject meta = new JSONObject(NativeRaw.metadata(handle));
                    int[] phase = NativeRaw.n7Mosaic(handle, new File(job, index+".f32").getPath(),
                        new File(job, index+".u8").getPath(), new File(job, index+".u16").getPath());
                    return new Decoded(meta, phase, new JSONArray(NativeRaw.classicSpec(handle)));
                } finally {
                    NativeRaw.close(handle);
                }
            }
        } finally {
            // DNG export reads the camera profile from the reference after fusion.
            if (index != 0) input.delete();
        }
    }

    native double[] runNative(N7Htp.Job htp, String kernels, String directory, int width, int height, int flip,
        int[] phase, float[] noise, double[] color, float previewExposureScale, Bitmap bitmap, int cells)
        throws IOException;
}
