package com.prismraw.camera;

import android.content.Context;
import android.hardware.camera2.CaptureResult;
import android.graphics.Bitmap;
import android.graphics.Matrix;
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
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.Arrays;
import java.util.Locale;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorCompletionService;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.Semaphore;
import java.util.function.Consumer;
import java.util.ArrayList;
import java.util.List;

/** Produces a full-resolution N7 V5 linear DNG and JPEG from the selected RAW frames. */
final class NightJob {
    private static final String TAG = "JCamNight";
    // A decoder in JNI can outlive its job. Bound concurrent native reads across retries.
    private static final Semaphore decodeSlots = new Semaphore(3);
    private static final String WEIGHTS = "Night20 BEST 601750 JDD";
    private static final String[] STAGES = {"setupAndRegistrationMs", "frameCheckMs", "featuresMs",
        "priorMs", "renderMs", "nativeMs", "peakRssKiB", "tiles", "graphCells", "haloCells",
        "frameInferenceMs", "mappedInputs", "copiedInputs", "lookaheadSubmitMs", "registeredFrames",
        "dngRasterWriteMs", "dngClippedSamples", "dngOffset", "dngBlack", "dngScale", "dngWhite",
        "renderExposureScale", "lensShadingMaps", "darktableEv", "meterSamples", "renderCpuMs", "renderWaitMs",
        "lookaheadWaitMs", "rawUploadMs", "mappedRawChunks", "prepareWaitMs", "earlyUpload", "mappedResiduals"};

    

    private final N7Job.Progress listener;
    private final File alignmentLog;
    private final N7CaptureDiagnostics diagnostics;
    private final BoundedWait.Readers readers = new BoundedWait.Readers();
    private JsrSfBurst deferredCapture;
    private Process matcher, packer;
    private String streamToken;
    private static final boolean COMPACT=loadCompact();
    private static boolean loadCompact(){
        try {System.loadLibrary("JCamN7Raw");return true;}
        catch(LinkageError e){Log.w(TAG,"N7 compact decoder unavailable",e);return false;}
    }
    private static String compactRaw(String path,String prefix)throws Exception {
        java.lang.reflect.Method decoder=N7Job.class.getDeclaredMethod("compactRaw",String.class,String.class);
        decoder.setAccessible(true);
        return (String)decoder.invoke(null,path,prefix);
    }
    private JSONObject measurements;
    private Decoded noiseReference;
    private float[] shotProfile;
    private int noiseFrames;
    private boolean measureEnabled;
    private void finishPreparation() throws Exception {
        awaitAlignment();
        if (noiseReference!=null && measurements==null) {
            measurements=temporalNoise(alignmentLog.getParentFile(),noiseReference,noiseFrames,shotProfile,measureEnabled);
        }
    }
    private void startPacker(Context app,File job) {
        try{
            if (!app.getSharedPreferences("preferences", Context.MODE_PRIVATE)
                    .getBoolean("n7NightDngStreaming", false)) return;
            String token = N7DngStream.begin(job);
            if (token == null) return;
            packer=DngFirst.engine(app,job,"n7_dng.py",new File(job,"dng.log")).start();
            streamToken = token;
        }catch(Exception e){Log.w(TAG,"DNG streaming unavailable",e);new File(job,"n7-stream").delete();}
    }
    private boolean alignmentReady;

    private NightJob(N7Job.Progress listener, File job, N7CaptureDiagnostics diagnostics) {
        this.listener = listener;
        this.diagnostics = diagnostics;
        diagnostics.folder(job);
        alignmentLog = new File(job, "alignment.log");
    }

    static boolean available(Context context) {
        return new File(context.getApplicationInfo().nativeLibraryDir, "libJCamN7.so").isFile();
    }

    void progress(int done, int total) {
        listener.update(done, total);
        if (done == 1 || done == total || done % 8 == 0) {
            Log.i(TAG, "Prior tile " + done + "/" + total);
            diagnostics.stage("重建块完成 " + done + "/" + total);
        }
    }

    void nativeCheckpoint(String message) { diagnostics.stage(message); }

    static RawStore.Saved merge(Context context, JsrSfBurst capture, int[] selectedIndices,
                                N7CaptureDiagnostics diagnostics, N7Job.Progress progress,
                                Consumer<N7Htp.Fallback> onFallback) throws Exception {
        long started = SystemClock.elapsedRealtime();
        diagnostics.stage("加载 Night 原生库");
        try {
            System.loadLibrary("JCamNight");
        } catch (UnsatisfiedLinkError error) {
            throw new IOException("无法加载 Night 引擎", error);
        }
        File job = Files.createTempDirectory(context.getCacheDir().toPath(), "n7-").toFile();
        NanoArchive archive = capture.nanoArchive;
        NightJob worker = new NightJob(progress, job, diagnostics);
        Bitmap bitmap = null;
        NightNet htp = null;
        try {
            JsrSfBurst batch = capture.select(selectedIndices);
            if (batch.frames.length != NightMemoryPlan.FRAMES) throw new IOException("Night requires 20 RAWs");
            new File(job,"night.flag").createNewFile();
            NightNet.warm(context);
            long sites=(long)batch.frames[0].width*batch.frames[0].height;
            // Worst simultaneous usage includes RGB16 raster + lossless strips and JPEG.
            // If a non-compact frame is encountered a second check runs before fusion.
            long needed=sites*(COMPACT?Math.max(74,2*batch.frames.length+62):7*batch.frames.length+58);
            diagnostics.stage("解码 RAW  临时空间可用=" + job.getUsableSpace() + "  预计所需=" + needed + " 字节");
            if(job.getUsableSpace()<needed) throw new IOException("Night 临时存储空间不足");
            Decoded[] inputs;
            try {
                // Classic can consume completed frames while later frames are decoding.
                worker.matcher=JsrSfProcessor.engine(context.getApplicationContext(),job,"n7_align.py",
                                                      worker.alignmentLog).start();
                inputs = worker.decodeBurst(batch, job, archive, selectedIndices);
            } finally {
                worker.releaseCapture(capture);
            }
            Decoded first=inputs[0];
            int width=first.width, height=first.height;
            int[] phase=first.phase;
            diagnostics.stage("RAW 准备完成  " + width + "×" + height + "  CFA=" + Arrays.toString(phase)
                + "  flip=" + first.flip + "  DIS ARM NEON 配准中");
            float[] noise = new float[batch.frames.length * 8];
            noiseProfile(batch, noise);
            if (archive != null) archive.initial(noise);
            double[] color=DngColor.cameraToSrgb(first.metadata,new EditRecipe());
            int compact=0;
            for(int i=1;i<inputs.length;i++)if(new File(job,i+".levels").isFile())++compact;
            diagnostics.stage("Night 紧凑辅助帧="+compact+" / "+(inputs.length-1));
            if(job.getUsableSpace()<sites*52)throw new IOException("Night DNG 及预览所需的剩余空间不足");
            // Keep measureNoise and flip out of the compact loop. The two release
            // callbacks need the NightJob receiver in v17 across load and measureEnabled.
            boolean measureNoise = temporalNoiseEnabled(context);
            publishAlignment(batch, inputs, color, job, measureNoise);
            long inputMs = SystemClock.elapsedRealtime() - started;
            // Keep the bitmap allocation and merge finally shape stable for the v17 release overlay.
            NightNet.checkBitmap(context, width, height, compact);
            int flip=first.flip;
            boolean rotate = flip == 5 || flip == 6;
            int jpegWidth = (rotate ? height : width);
            int jpegHeight = (rotate ? width : height);
            Log.i(TAG, "Input ready: " + batch.frames.length + " x " + width + "x" + height + " in " + inputMs + " ms");
            bitmap = DngFirst.bitmap(jpegWidth, jpegHeight, context);
            long acceleratorStart = SystemClock.elapsedRealtime();
            htp = NightNet.load(context,diagnostics);
            diagnostics.stage("后端 " + htp.backend() + "  跨帧估噪=" + measureNoise);
            long acceleratorMs = SystemClock.elapsedRealtime() - acceleratorStart;
            worker.noiseReference=first;
            worker.noiseFrames=batch.frames.length;
            worker.shotProfile=noise;
            worker.measureEnabled=measureNoise;
            diagnostics.stage("开始原生融合及等待配准");
            if (archive != null || diagnostics.enabled()) {
                try { new File(job, "n7-diagnostics").createNewFile(); }
                catch (IOException error) { diagnostics.stage("无法启用热力图  " + error); }
            }
            worker.finishPreparation();
            worker.startPacker(context.getApplicationContext(), job);
            double[] values=htp.run(job,width,height,flip,phase,noise,color,batch.n7PreviewExposureScale,bitmap,progress);
            JSONObject temporalNoise=worker.measurements;
            diagnostics.stage("融合噪声系数="+Arrays.toString(noise));

            diagnostics.stage("原生融合完成  " + Math.round(values[5]) + " ms  峰值 RSS=" + (long) values[6] + " KiB");
            for (int i = 0; i < inputs.length; i++) {
                new File(job, i+".f32").delete();
                new File(job, i+".u8").delete();
                new File(job, i+".u16").delete();
                new File(job, i+".levels").delete();
            }
            long previewStart = SystemClock.elapsedRealtime();
            if (DngFirst.reserve(diagnostics,job,bitmap,width,height)) DngFirst.thumbnail(diagnostics,job,bitmap,flip);
            else {
                diagnostics.stage("编码 JPEG 及封装线性 RGB DNG");
                writeDngPreview(job,bitmap,flip);
            }
            long previewMs = SystemClock.elapsedRealtime() - previewStart;
            File encoded = new File(job, "encoded.jpg");
            File jpeg = new File(job, "result.jpg");
            long packStart = SystemClock.elapsedRealtime();
            Process pack = worker.startDng(context.getApplicationContext(), job, batch, capture.frames.length, width, height, values);
            long packLaunchMs = SystemClock.elapsedRealtime() - packStart;
            long jpegMs, dngWaitMs;
            File dng;
            try {
                long encodeStart = SystemClock.elapsedRealtime();
                if (!DngFirst.deferred(job)) {
                    diagnostics.calibrate(bitmap);
                    encodeJpeg(bitmap, encoded, 95);
                    addExif(encoded, new File(job,"0.dng"), batch.results[0]);
                }
                if (bitmap!=null) bitmap.recycle();
                bitmap = null;
                if (!DngFirst.deferred(job)) try (FileInputStream in = new FileInputStream(encoded);
                     BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(jpeg))) {
                    JpegProfile.replace(in, out, FilmEngine.asset(context, "srgb.icc"));
                }
                jpegMs = previewMs + SystemClock.elapsedRealtime() - encodeStart;
                long waitStart = SystemClock.elapsedRealtime();
                try { dng=worker.finishDng(job,pack); }
                catch(IOException e){
                    // Never race a timed-out packer against a second writer.
                    if(pack!=worker.packer || pack.isAlive() || !new File(job,"result.dng").isFile())throw e;
                    diagnostics.stage("DNG 流式封装失败，使用完整光栅重新封装");
                    Files.deleteIfExists(new File(job,"n7-stream").toPath());
                    pack=DngFirst.engine(context.getApplicationContext(),job,"n7_dng.py",new File(job,"dng-retry.log")).start();
                    dng=worker.finishDng(job,pack);
                }
                dngWaitMs = packLaunchMs + SystemClock.elapsedRealtime() - waitStart;
            } finally {
                BoundedWait.stop(pack);
            }
            long publishStart = SystemClock.elapsedRealtime();
            String name = diagnostics.photoName(jpegWidth, jpegHeight).replace("N7V5","Night");
            diagnostics.publishing("发布 " + name + (DngFirst.deferred(job)?".dng":".jpg / .dng"));
            RawStore.Saved saved = DngFirst.publish(context, new File[]{jpeg, dng}, new String[]{name+".jpg", name+".dng"},
                new JSONObject().put("capture", WEIGHTS));
            JSONObject metrics = new JSONObject().put("name", name).put("frames", batch.frames.length)
                .put("capturedFrames", capture.frames.length)
                .put("inputWidth", width).put("inputHeight", height).put("width", jpegWidth).put("height", jpegHeight)
                .put("referenceIso", batch.results[0].get(CaptureResult.SENSOR_SENSITIVITY))
                .put("referenceExposureNs", batch.results[0].get(CaptureResult.SENSOR_EXPOSURE_TIME))
                .put("inputMs", inputMs).put("acceleratorSetupMs", acceleratorMs).put("jpegMs", jpegMs)
                .put("dngFinalizeMs", dngWaitMs).put("dngBytes", dng.length())
                .put("previewExposureScale", batch.n7PreviewExposureScale)
                .put("publishMs", SystemClock.elapsedRealtime() - publishStart)
                .put("processingMs", SystemClock.elapsedRealtime() - started)
                .put("networkBackend", htp.backend()).put("backendHistory", htp.backend()).put("weights", WEIGHTS)
                .put("registration", "DIS ARM NEON").put("noisePrior", "ISO calibration")
                .put("temporalNoise", temporalNoise).put("motionDeghost", false);
            for (int i = 0; i < STAGES.length; i++) metrics.put(STAGES[i], values[i]);
            diagnostics.appendRaster(metrics, values);
            Log.i(TAG, metrics.toString());
            diagnostics.stage(metrics.toString(2));
            if (archive != null) archive.processed(metrics);
            diagnostics.publishHeatmap(new File(job, "n7-drop-map.bin"), flip, name);
            RawStore.audit(context, "n7-processing.json", metrics);
            return saved;
        } catch (OutOfMemoryError error) {
            throw new IOException("内存不足，无法完成 Night 全分辨率输出", error);
        } finally {
            try {
                BoundedWait.stop(worker.matcher);
                BoundedWait.stop(worker.packer);
                if (bitmap != null) bitmap.recycle();
                if (htp != null) htp.closeBounded();
            } catch (Exception | OutOfMemoryError error) {
                Log.w(TAG,"Night cleanup",error);
            } finally { worker.retire(job, archive); }
        }
    }

    private void releaseCapture(JsrSfBurst capture) {
        if (readers.seal()) capture.close();
        else deferredCapture = capture;
    }

    private void retire(File job, NanoArchive archive) {
        readers.retire(() -> {
            try {
                if (deferredCapture != null) deferredCapture.close();
                if (archive != null) archive.collect(job, shotProfile, measurements);
            } catch (Exception | OutOfMemoryError ex) {
                Log.w(TAG,"Night sidecar collection failed",ex);
            } finally { DngRecovery.retire(job); }
        });
    }

    static void addExif(File encoded, File raw, CaptureResult capture) {
        try {
            android.media.ExifInterface out = new android.media.ExifInterface(encoded.getPath());
            out.setAttribute("Orientation","1"); // rendered bitmap is upright
            out.setAttribute("Software","JCam 11.3 Night");
            out.setAttribute("Make", android.os.Build.MANUFACTURER);
            out.setAttribute("Model",android.os.Build.MODEL);
            if (capture != null) {
                Long t=capture.get(CaptureResult.SENSOR_EXPOSURE_TIME);
                Integer iso=capture.get(CaptureResult.SENSOR_SENSITIVITY);
                Float f=capture.get(CaptureResult.LENS_FOCAL_LENGTH), a=capture.get(CaptureResult.LENS_APERTURE);
                if (t!=null && t>0) out.setAttribute("ExposureTime",Double.toString(t*1e-9));
                if (iso!=null && iso>0) out.setAttribute(android.media.ExifInterface.TAG_ISO_SPEED_RATINGS,String.valueOf(iso));
                if (f!=null && f>0) out.setAttribute("FocalLength",Math.round(f*1000)+"/1000");
                if (a!=null && a>0) out.setAttribute("FNumber",String.valueOf(a));
            }
            try {
                android.media.ExifInterface ref=new android.media.ExifInterface(raw.getPath());
                DngGuard.copyTags(out,ref);
            }catch(Exception e){Log.w(TAG,"Optional RAW EXIF unavailable",e);}
            out.saveAttributes();
        }catch(Exception e){Log.w(TAG,"JPEG EXIF unavailable",e);}
    }

    private static void encodeJpeg(Bitmap image, File file, int quality) throws IOException {
        try (BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(file))) {
            if (!image.compress(Bitmap.CompressFormat.JPEG, quality, out)) throw new IOException("Night JPEG 编码失败");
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

    private Process startDng(Context context, File job, JsrSfBurst batch, int captureCount, int width, int height, double[] nativeMetrics)
            throws Exception {
        JSONObject spec = new JSONObject().put("width", width).put("height", height).put("night",true)
            .put("streamToken", streamToken)
            .put("orientation", batch.orientation).put("frames", captureCount)
            .put("iso", batch.results[0].get(CaptureResult.SENSOR_SENSITIVITY))
            .put("exposureNs", batch.results[0].get(CaptureResult.SENSOR_EXPOSURE_TIME))
            .put("aperture", batch.results[0].get(CaptureResult.LENS_APERTURE))
            .put("offset", (int) nativeMetrics[17]).put("black", (int) nativeMetrics[18])
            .put("scale", (int) nativeMetrics[19]).put("white", (int) nativeMetrics[20])
            .put("renderExposureScale", nativeMetrics[21]).put("darktableAuto", nativeMetrics[24] > 0);
        File tmp=new File(job,"n7-dng.tmp");
        Files.write(tmp.toPath(), spec.toString().getBytes(StandardCharsets.UTF_8));
        android.system.Os.rename(tmp.getPath(),new File(job,"n7-dng.json").getPath());
        if(packer!=null)return packer;
        return DngFirst.engine(context, job, "n7_dng.py", new File(job, "dng.log")).start();
    }

    private File finishDng(File job, Process pack) throws IOException, InterruptedException {
        // engine() redirects merged output to dng.log. The enclosing JPEG finally owns stop().
        int status = DngRecovery.waitFor(diagnostics,job,pack,packer);
        File log = new File(job, "dng.log");
        if (log.length() > 0 && log.length() < 64 * 1024) {
            for (String line : Files.readAllLines(log.toPath(), StandardCharsets.UTF_8)) Log.i(TAG, line);
        }
        if (status != 0) throw new IOException("Night DNG 封装失败，退出码 " + status);
        return new File(job, "result.dng");
    }

    private static void publishAlignment(JsrSfBurst batch, Decoded[] inputs, double[] color, File job,
                                boolean measureNoise) throws Exception {
        Decoded reference = inputs[0];
        Integer iso = batch.results[0].get(CaptureResult.SENSOR_SENSITIVITY);
        JSONArray frameSpecs = new JSONArray();
        for (Decoded frame : inputs) frameSpecs.put(frame.classic);
        JSONObject spec = new JSONObject().put("width", reference.width).put("height", reference.height)
            .put("iso", iso==null?100:iso)
            .put("cfa", new JSONArray(reference.phase)).put("frames", frameSpecs)
            .put("renderExposureScale", batch.n7PreviewExposureScale)
            .put("measureNoise", measureNoise);
        if (batch.n7AutoEv != null) {
            spec.put("autoEv", batch.n7AutoEv).put("cameraToSrgb", new JSONArray(color));
        }
        File tmp=new File(job, "n7-classic.tmp");
        Files.write(tmp.toPath(),spec.toString().getBytes(StandardCharsets.UTF_8));
        android.system.Os.rename(tmp.getPath(),new File(job,"n7-classic.json").getPath());
    }

    void awaitAlignment() throws IOException, InterruptedException {
        if (alignmentReady) return;
        Process child = matcher;
        matcher = null;
        int status = BoundedWait.alignment(child);
        if (alignmentLog.length() > 0 && alignmentLog.length() < 64 * 1024) {
            List<String> lines = Files.readAllLines(alignmentLog.toPath(), StandardCharsets.UTF_8);
            for (String line : lines) Log.i(TAG, line);
            diagnostics.stage("DIS ARM NEON 退出码 " + status + "\n" + String.join("\n", lines));
        }
        if (status != 0) throw new IOException("Classic NEON 配准失败，退出码 " + status);
        alignmentReady = true;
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

    // Readiness is advisory. The complete, validated request remains the commit point.
    private static void decodedReady(File job,int index,int count,int width,int height,int iso,
                                     int[] phase,JSONArray classic) {
        if(count<2)return;
        try {
            JSONObject info=new JSONObject().put("frame",classic);
            if(index==0) info.put("width",width).put("height",height).put("count",count)
                .put("cfa",new JSONArray(phase)).put("iso",iso);
            File tmp=new File(job,index+".ready.tmp");
            Files.write(tmp.toPath(),info.toString().getBytes(StandardCharsets.UTF_8));
            android.system.Os.rename(tmp.getPath(),new File(job,index+".ready").getPath());
        } catch(Exception error) {
            Log.w(TAG,"Classic will use the final request for frame "+index,error);
        }
    }

    private Decoded[] decodeBurst(JsrSfBurst batch, File job, NanoArchive archive, int[] selectedIndices) throws Exception {
        BoundedWait.Deadline deadline = new BoundedWait.Deadline(BoundedWait.Stage.DECODE);
        ExecutorService workers=Executors.newFixedThreadPool(3, r -> BoundedWait.daemon("night-decode", r));
        ExecutorCompletionService<Integer> completed=new ExecutorCompletionService<>(workers);
        List<Future<Integer>> tasks=new ArrayList<>(batch.frames.length);
        try {
            Decoded[] inputs=new Decoded[batch.frames.length];
            boolean[] ready=new boolean[inputs.length];
            for(int i=0;i<batch.frames.length;i++) {
                final int index=i;
                tasks.add(completed.submit(() -> readers.use(() -> {
                    decodeSlots.acquire();
                    try {
                        inputs[index]=decodeFrame(batch, index, job, archive, selectedIndices[index]);
                        return index;
                    } finally { decodeSlots.release(); }
                })));
            }
            Integer iso=batch.results[0].get(CaptureResult.SENSOR_SENSITIVITY);
            // Any completed frame advances idle time. Only publish a validated, ordered prefix.
            int next=0;
            while(next<inputs.length) {
                ready[deadline.take(completed)]=true;
                while(next<inputs.length && ready[next]) {
                    Decoded d=inputs[next], ref=inputs[0];
                    if(d.width!=ref.width || d.height!=ref.height || d.flip!=ref.flip ||
                       !Arrays.equals(d.phase,ref.phase)) throw new IOException("连拍 RAW 的尺寸、方向或 CFA 发生变化");
                    decodedReady(job,next,inputs.length,d.width,d.height,iso==null?100:iso,d.phase,d.classic);
                    next++;
                }
            }
            return inputs;
        } catch(ExecutionException failed) {
            Throwable error=failed.getCause();
            if(error instanceof Exception) throw (Exception)error;
            if(error instanceof OutOfMemoryError) throw (OutOfMemoryError)error;
            throw failed;
        } finally {
            readers.seal();
            for(Future<?> task:tasks) task.cancel(true);
            BoundedWait.cancel(workers);
        }
    }

    private Decoded decodeFrame(JsrSfBurst batch, int index, File job, NanoArchive archive, int original) throws Exception {
        File scratch = new File(job, index + ".dng");
        File input = null;
        try {
            if (archive != null) {
                try { input = archive.input(original, scratch, index == 0); }
                catch(IOException | SecurityException error) { Log.w(TAG,"Recreate working DNG",error); }
            }
            if(input == null) {
                readers.checkOpen();
                input = scratch;
                try(BufferedOutputStream stream=new BufferedOutputStream(new FileOutputStream(input),256*1024)) {
                    RawStore.writeBurstFrame(batch,index,stream);
                }
            }
            readers.checkOpen();
            if(index>0 && COMPACT){
                String raw=compactRaw(input.getPath(),new File(job,Integer.toString(index)).getPath());
                if(raw!=null){
                    JSONObject meta=new JSONObject(raw);
                    JSONArray p=meta.getJSONArray("phase");
                    return new Decoded(meta,new int[]{p.getInt(0),p.getInt(1),p.getInt(2),p.getInt(3)},meta.getJSONArray("classic"));
                }
                Files.deleteIfExists(new File(job,index+".levels").toPath());
                readers.checkOpen();
            }
            try (ParcelFileDescriptor fd = ParcelFileDescriptor.open(input, ParcelFileDescriptor.MODE_READ_ONLY)) {
                long handle = NativeRaw.open(fd.getFd());
                try {
                    readers.checkOpen();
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
            if (index != 0) scratch.delete();
        }
    }

}
