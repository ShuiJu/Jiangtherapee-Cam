package com.prismraw.camera;

import android.content.Context;
import android.hardware.camera2.CaptureResult;
import android.os.SystemClock;
import android.os.ParcelFileDescriptor;
import android.util.Log;

import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.ByteBuffer;
import java.nio.file.Files;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Arrays;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.concurrent.TimeUnit;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

final class JsrSfProcessor {
    private JsrSfProcessor() {}

    static RawStore.Saved merge(Context context, JsrSfBurst batch) throws Exception {
        Context app = context.getApplicationContext();
        File job = Files.createTempDirectory(app.getCacheDir().toPath(), "jsr-sf-").toFile();
        Process process = null;
        try {
            long preparation = SystemClock.elapsedRealtime();
            boolean direct = compatibleSensorMetadata(batch);
            int dngCount = direct ? 1 : JsrSfBurst.FRAME_COUNT;
            for (int i = 0; i < dngCount; i++) {
                String filename = String.format(Locale.US, "%02d.dng", i);
                try (FileOutputStream out = new FileOutputStream(new File(job, filename))) {
                    RawStore.writeBurstFrame(batch, i, out);
                }
            }
            if (direct) {
                try (FileOutputStream out = new FileOutputStream(new File(job, "camera.raw"))) {
                    for (int i = 1; i < JsrSfBurst.FRAME_COUNT; i++) {
                        ByteBuffer bytes = batch.frames[i].unpacked();
                        while (bytes.hasRemaining()) out.getChannel().write(bytes);
                    }
                }
            }
            JSONObject jobSpec = new JSONObject().put("iso", batch.results[0].get(CaptureResult.SENSOR_SENSITIVITY))
                .put("exposureNs", batch.results[0].get(CaptureResult.SENSOR_EXPOSURE_TIME))
                .put("aperture", batch.results[0].get(CaptureResult.LENS_APERTURE))
                .put("tca", batch.tca).put("advancedArtifact", batch.artifact)
                .put("direct", direct).put("sensorWidth", batch.frames[0].width).put("sensorHeight", batch.frames[0].height);
            Files.write(new File(job, "job.json").toPath(), jobSpec.toString().getBytes(StandardCharsets.UTF_8));
            File log = new File(job, "engine.log");
            ProcessBuilder command = engine(app, job, "run.py", log);
            Log.i("JCamJsrSf", "JSR_STAGE cameraInputMs=" + (SystemClock.elapsedRealtime() - preparation));
            process = command.start();
            File previewRequest = new File(job, "preview-request.json");
            long deadline = SystemClock.elapsedRealtime() + 180000;
            boolean previewDone = false;
            while (!process.waitFor(50, TimeUnit.MILLISECONDS)) {
                if (!previewDone && previewRequest.isFile()) {
                    renderPreviews(job, previewRequest, batch.artifact, process, deadline);
                    previewDone = true;
                }
                if (SystemClock.elapsedRealtime() >= deadline) throw new IOException("本机融合超时");
            }
            if (log.length() > 0 && log.length() < 64 * 1024) {
                Log.i("JCamJsrSf", new String(Files.readAllBytes(log.toPath()), StandardCharsets.UTF_8).trim());
            }
            File merged = new File(job, "merged.dng");
            if (process.exitValue() != 0 || !merged.isFile()) throw new IOException("本机融合失败");
            File jpeg = new File(job, "merged.jpg");
            if (!jpeg.isFile()) throw new IOException("本机融合未生成 JPEG");
            File advanced = batch.artifact ? new File(job, "artifact.dng") : null;
            File advancedJpeg = batch.artifact ? new File(job, "artifact.jpg") : null;
            if (batch.artifact && (!advanced.isFile() || !advancedJpeg.isFile())) {
                throw new IOException("高级去伪影输出不完整");
            }
            String stamp = new SimpleDateFormat("yyyyMMdd_HHmmss_SSS", Locale.US).format(new Date());
            String prefix = "JCam_JSR_SF_" + stamp + "_2x";
            long publishing = SystemClock.elapsedRealtime();
            RawStore.Saved saved = RawStore.publishJsrSf(app,
                    batch.artifact ? new File[]{merged, jpeg, advanced, advancedJpeg} : new File[]{merged, jpeg},
                    batch.artifact ? new String[]{prefix + "_Standard.dng", prefix + "_Standard.jpg",
                            prefix + "_Deartifact.dng", prefix + "_Deartifact.jpg"} :
                            new String[]{prefix + ".dng", prefix + ".jpg"});
            Log.i("JCamJsrSf", "JSR_STAGE publishMs=" + (SystemClock.elapsedRealtime() - publishing));
            return saved;
        } finally {
            if (process != null && process.isAlive()) {
                process.destroyForcibly();
                try { process.waitFor(); }
                catch (InterruptedException interrupted) { Thread.currentThread().interrupt(); }
            }
            deleteJob(job);
        }
    }

    static ProcessBuilder engine(Context app, File job, String script, File log) throws Exception {
        File runtime = JtlWorker.install(app);
        File source = new File(job, "runtime");
        if (!source.isDirectory()) {
            if (!source.mkdir()) throw new IOException("无法准备 JSR-SF");
            try (ZipInputStream archive = new ZipInputStream(app.getAssets().open("jsr-sf-runtime.zip"))) {
                ZipEntry entry;
                while ((entry = archive.getNextEntry()) != null) {
                    String name = entry.getName();
                    if (name.equals("NEIF-LICENSE.txt")) continue;
                    if (!name.matches("[a-zA-Z0-9_]+\\.(py|wgsl|json)")) throw new IOException("JSR-SF 资源路径无效");
                    Files.copy(archive, new File(source, name).toPath());
                }
            }
        }
        String lib = app.getApplicationInfo().nativeLibraryDir;
        ProcessBuilder command = new ProcessBuilder(lib + "/libjtlrunner.so", "-BusS",
            new File(source, script).getPath(), job.getPath());
        command.directory(job).redirectErrorStream(true).redirectOutput(log);
        Map<String, String> environment = command.environment();
        environment.put("LD_LIBRARY_PATH", runtime + "/links");
        environment.put("JTL_LIB", lib);
        environment.put("PYTHONHOME", runtime.getPath());
        environment.put("PYTHONPATH", source + ":" + runtime + "/stdlib.zip:" + runtime + "/python:" + runtime + "/jtl");
        environment.put("HOME", job.getPath());
        environment.put("TMPDIR", job.getPath());
        environment.put("OPENBLAS_NUM_THREADS", "1");
        return command;
    }

    static void renderPreviews(File job, File request, boolean dual, Process engine, long deadline) throws Exception {
        JSONObject shape = new JSONObject(new String(Files.readAllBytes(request.toPath()), StandardCharsets.UTF_8));
        int width = shape.getInt("width"), height = shape.getInt("height");
        int redPhase = shape.getInt("redPhase");
        double[] matrix = new double[9];
        for (int i = 0; i < matrix.length; i++) matrix[i] = shape.getJSONArray("matrix").getDouble(i);
        double unit = shape.getDouble("unit");
        for (String variant : dual ? new String[]{"merged", "artifact"} : new String[]{"merged"}) {
            File mosaic = new File(job, variant + ".u16");
            while (!mosaic.isFile()) {
                if (!engine.isAlive() || SystemClock.elapsedRealtime() >= deadline) throw new IOException("本机融合未生成 RAW");
                Thread.sleep(15);
            }
            long started = SystemClock.elapsedRealtime();
            File staging = new File(job, variant + ".rgb.partial");
            String backend;
            try (ParcelFileDescriptor raw = ParcelFileDescriptor.open(mosaic, ParcelFileDescriptor.MODE_READ_ONLY);
                 ParcelFileDescriptor lut = ParcelFileDescriptor.open(new File(job, "preview-lut.f32"), ParcelFileDescriptor.MODE_READ_ONLY);
                 ParcelFileDescriptor out = ParcelFileDescriptor.open(staging, ParcelFileDescriptor.MODE_CREATE |
                         ParcelFileDescriptor.MODE_TRUNCATE | ParcelFileDescriptor.MODE_READ_WRITE)) {
                backend = NativeRaw.jsrPreview(raw.getFd(), lut.getFd(), out.getFd(), width, height, redPhase, matrix, unit);
            }
            Files.move(staging.toPath(), new File(job, variant + ".rgb").toPath());
            Log.i("JCamJsrSf", "JSR_STAGE preview_" + variant + "Ms=" + (SystemClock.elapsedRealtime()-started) + " backend=" + backend);
        }
    }

    private static boolean compatibleSensorMetadata(JsrSfBurst batch) {
        CaptureResult first = batch.results[0];
        JsrSfBurst.Frame reference = batch.frames[0];
        if (reference.format != android.graphics.ImageFormat.RAW_SENSOR) return false;
        for (int i = 1; i < JsrSfBurst.FRAME_COUNT; i++) {
            CaptureResult next = batch.results[i];
            JsrSfBurst.Frame frame = batch.frames[i];
            if (frame.width != reference.width || frame.height != reference.height || frame.format != reference.format
                || !Objects.equals(first.get(CaptureResult.SENSOR_DYNAMIC_WHITE_LEVEL), next.get(CaptureResult.SENSOR_DYNAMIC_WHITE_LEVEL))
                || !Arrays.equals(first.get(CaptureResult.SENSOR_DYNAMIC_BLACK_LEVEL), next.get(CaptureResult.SENSOR_DYNAMIC_BLACK_LEVEL))
                || !Arrays.equals(first.get(CaptureResult.SENSOR_NEUTRAL_COLOR_POINT), next.get(CaptureResult.SENSOR_NEUTRAL_COLOR_POINT))) {
                return false;
            }
        }
        return true;
    }

    static void deleteJob(File file) {
        if (!Files.isSymbolicLink(file.toPath()) && file.isDirectory()) {
            File[] children = file.listFiles();
            if (children != null) for (File child : children) deleteJob(child);
        }
        file.delete();
    }
}
