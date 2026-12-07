package com.prismraw.camera;

import android.content.Context;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CaptureRequest;
import android.hardware.camera2.CaptureResult;
import android.os.SystemClock;
import android.util.Log;
import android.util.Range;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.TimeUnit;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

/** Native fusion, sensor-profile-preserving Classic DNG and gallery publishing. */
final class VivoHdrProcessor {
    private VivoHdrProcessor() {}

    static RawStore.Saved merge(Context context, VivoHdrBurst batch) throws Exception {
        long prepareStartedAt = SystemClock.elapsedRealtime();
        VivoHdrBurst.Inputs inputs = batch.prepare();
        long profileStartedAt = SystemClock.elapsedRealtime();
        File job = batch.job;
        CaptureResult reference = batch.results[inputs.reference];
        Integer referenceIso = reference.get(CaptureResult.SENSOR_SENSITIVITY);
        Range<Integer> isoRange = batch.characteristics.get(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        float referenceGain = referenceIso != null && referenceIso > 0 && isoRange != null
                && isoRange.getLower() > 0 ? (float) referenceIso / isoRange.getLower() : 1f;
        try (FileOutputStream stream = new FileOutputStream(new File(job, "reference.dng"))) {
            batch.writeDng(inputs.reference, stream);
        }
        long fusionStartedAt = SystemClock.elapsedRealtime();
        VivoAihdr.Result merged = null;
        if (batch.night) VivoNight.merge(context, batch, inputs);
        else merged = VivoAihdr.merge(context, job, inputs.width, inputs.height, inputs.cfa,
                inputs.files, inputs.counts, inputs.exposures, inputs.exposureSeconds,
                inputs.shot, inputs.read, inputs.whiteBalance, batch.superRaw, referenceGain);
        long exportStartedAt = SystemClock.elapsedRealtime();
        for (File frame : inputs.files) frame.delete();
        JSONObject spec = new JSONObject().put("width", inputs.width).put("height", inputs.height)
                .put("cfa", inputs.cfa).put("orientation", batch.orientation)
                .put("linearWhite", batch.night ? 1 : merged.linearWhite)
                .put("iso", referenceIso)
                .put("exposureNs", reference.get(CaptureResult.SENSOR_EXPOSURE_TIME));
        if (batch.night) spec.put("rawCodeWhite", VivoAihdr.WHITE_LEVEL);
        Float aperture = reference.get(CaptureResult.LENS_APERTURE);
        if (aperture != null) spec.put("aperture", aperture);
        Files.write(new File(job, "job.json").toPath(), spec.toString().getBytes(StandardCharsets.UTF_8));
        File runtime = JtlWorker.install(context);
        File script = new File(job, "runtime");
        if (!script.mkdir()) throw new IOException("无法准备 HDR 显影");
        Process process = null;
        try {
            try (ZipInputStream archive = new ZipInputStream(context.getAssets().open("jsr-sf-runtime.zip"))) {
                ZipEntry entry;
                while ((entry = archive.getNextEntry()) != null) {
                    String name = entry.getName();
                    if (!name.matches("[a-zA-Z0-9_]+\\.(py|wgsl|json)")) throw new IOException("HDR 资源路径无效");
                    Files.copy(archive, new File(script, name).toPath());
                }
            }
            String lib = context.getApplicationInfo().nativeLibraryDir;
            File log = new File(job, "export.log");
            ProcessBuilder command = new ProcessBuilder(lib + "/libjtlrunner.so", "-BusS",
                    new File(script, "vivo_hdr_export.py").getPath(), job.getPath());
            command.directory(job).redirectErrorStream(true).redirectOutput(log);
            Map<String, String> env = command.environment();
            env.put("LD_LIBRARY_PATH", lib + ":" + runtime + "/links");
            env.put("JTL_LIB", lib);
            env.put("PYTHONHOME", runtime.getPath());
            env.put("PYTHONPATH", script + ":" + runtime + "/stdlib.zip:" + runtime + "/python:" + runtime + "/jtl");
            env.put("HOME", job.getPath());
            env.put("TMPDIR", job.getPath());
            env.put("OPENBLAS_NUM_THREADS", "1");
            process = command.start();
            File request = new File(job, "preview-request.json");
            long deadline = SystemClock.elapsedRealtime() + 180000;
            boolean previewDone = false;
            while (!process.waitFor(50, TimeUnit.MILLISECONDS)) {
                if (!previewDone && request.isFile()) {
                    JsrSfProcessor.renderPreviews(job, request, false, process, deadline);
                    previewDone = true;
                }
                if (SystemClock.elapsedRealtime() >= deadline) throw new IOException("HDR DNG 显影超时");
            }
            if (log.length() > 0 && log.length() < 64 * 1024)
                Log.i("JCamVivoHdr", new String(Files.readAllBytes(log.toPath()), StandardCharsets.UTF_8).trim());
            File dng = new File(job, "merged.dng"), jpg = new File(job, "merged.jpg");
            if (process.exitValue() != 0 || !dng.isFile() || !jpg.isFile())
                throw new IOException("HDR 全分辨率 DNG 导出失败");
            String name = outputName(batch);
            spec.put("capture", batch.night ? "Night Camera2 RAW burst" :
                    batch.superRaw ? "SuperRAW experimental CFA exposure bracket" : "AIHDR exposure bracket")
                    .put("rawUnmodified", false).put("groupCounts", new JSONArray(inputs.capturedCounts))
                    .put("modelGroupCounts", new JSONArray(inputs.counts))
                    .put("modelFrameIndices", new JSONArray(inputs.modelFrameIndices))
                    .put("measuredExposures", new JSONArray(inputs.exposures))
                    .put("shotNoise", new JSONArray(inputs.shot)).put("readVariance", new JSONArray(inputs.read));
            if (merged != null) spec.put("modelSeconds", merged.modelSeconds).put("fusionSeconds", merged.wallSeconds)
                    .put("tiles", merged.tiles);
            else spec.put("backend", "PD2547MA CPU RAWNR");
            long publishStartedAt = SystemClock.elapsedRealtime();
            RawStore.Saved saved = batch.night
                    ? RawStore.publishFiles(context, new File[]{jpg, dng}, new String[]{name + ".jpg", name + ".dng"}, spec)
                    : RawStore.publishFiles(context, new File[]{dng, jpg}, new String[]{name + ".dng", name + ".jpg"}, spec);
            long publishedAt = SystemClock.elapsedRealtime();
            JSONObject stages = new JSONObject().put("focusMeteringAndScheduleMs", batch.startedAt - batch.shutterAt)
                    .put("captureMs", prepareStartedAt - batch.startedAt)
                    .put("prepareMs", profileStartedAt - prepareStartedAt)
                    .put("referenceDngMs", fusionStartedAt - profileStartedAt)
                    .put("fusionWrapperMs", exportStartedAt - fusionStartedAt);
            if (merged != null) stages.put("assetSeconds", merged.assetSeconds)
                    .put("setupSeconds", merged.setupSeconds).put("rawReadSeconds", merged.rawReadSeconds)
                    .put("registrationSeconds", merged.registrationSeconds).put("referenceRgbSeconds", merged.referenceRgbSeconds)
                    .put("packingSeconds", merged.packingSeconds).put("stitchingSeconds", merged.stitchingSeconds)
                    .put("exposureAlignmentSeconds", merged.exposureAlignmentSeconds)
                    .put("mergeSeconds", merged.mergeSeconds).put("mosaicOutputSeconds", merged.outputSeconds);
            stages.put("exportMs", publishStartedAt - exportStartedAt).put("publishMs", publishedAt - publishStartedAt);
            spec.put("shutterToPublishMs", publishedAt - batch.shutterAt)
                    .put("captureToPublishMs", publishedAt - batch.startedAt)
                    .put("stages", stages)
                    .put("requestedMarkers", new JSONArray(batch.markers))
                    .put("referenceFrame", inputs.reference);
            JSONArray requestedFrames = new JSONArray(), actualFrames = new JSONArray();
            for (int i = 0; i < batch.results.length; i++) {
                CaptureRequest cameraRequest = batch.requests.get(i);
                CaptureResult result = batch.results[i];
                requestedFrames.put(new JSONObject()
                        .put("exposureNs", cameraRequest.get(CaptureRequest.SENSOR_EXPOSURE_TIME))
                        .put("iso", cameraRequest.get(CaptureRequest.SENSOR_SENSITIVITY)));
                actualFrames.put(new JSONObject()
                        .put("timestampNs", batch.timestamps[i])
                        .put("exposureNs", result.get(CaptureResult.SENSOR_EXPOSURE_TIME))
                        .put("iso", result.get(CaptureResult.SENSOR_SENSITIVITY)));
            }
            spec.put("requestedFrames", requestedFrames).put("actualFrames", actualFrames);
            RawStore.audit(context, batch.night ? "vivo-night-last-capture.json" :
                    batch.superRaw ? "vivo-superraw-last-capture.json" : "vivo-hdr-last-capture.json", spec);
            Log.i("JCamVivoHdr", spec.toString());
            return saved;
        } finally {
            if (process != null && process.isAlive()) {
                process.destroyForcibly();
                try { process.waitFor(); }
                catch (InterruptedException interrupted) { Thread.currentThread().interrupt(); }
            }
            JsrSfProcessor.deleteJob(script);
        }
    }

    static RawStore.Saved recover(Context context, VivoHdrBurst batch) throws Exception {
        String name = outputName(batch);
        RawStore.Saved last = null;
        for (int i = 0; i < batch.frames.length; i++) {
            if (batch.frames[i] == null || batch.results[i] == null) continue;
            File source = new File(batch.job, "original-" + i + ".dng");
            try {
                try (FileOutputStream stream = new FileOutputStream(source)) { batch.writeDng(i, stream); }
                last = RawStore.publishFiles(context, new File[]{source},
                        new String[]{String.format(Locale.US, "%s_%02d.dng", name, i + 1)},
                        new JSONObject().put("capture", batch.night ? "Night fallback" :
                                batch.superRaw ? "SuperRAW fallback" : "AIHDR fallback").put("rawUnmodified", true)
                                .put("timestampNs", batch.timestamps[i]));
            } finally {
                source.delete();
            }
        }
        return last;
    }

    private static String outputName(VivoHdrBurst batch) {
        String prefix = batch.night ? "JCam_Night_" : batch.superRaw ? "JCam_SuperRAW_" : "JCam_AIHDR_";
        return prefix + new SimpleDateFormat("yyyyMMdd_HHmmss_SSS", Locale.US).format(new Date());
    }
}
