package com.prismraw.camera;

import android.content.*;
import android.graphics.ImageFormat;
import android.hardware.camera2.*;
import android.media.Image;
import android.net.Uri;
import android.os.*;
import android.provider.MediaStore;
import android.util.*;
import java.io.*;
import java.nio.ByteBuffer;
import java.security.MessageDigest;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.zip.CRC32;
import org.json.JSONObject;
import static android.hardware.camera2.CameraCharacteristics.*;

/** One process writer. Only the producer reads CameraEngine state or borrows an Image. */
final class SingleDng {
    static final String BUSY="照片保存队列已满，请稍后再拍";
    private static final int DEPTH=3;
    private static final RawSaveQueue queue=new RawSaveQueue(
            new ThreadPoolExecutor(1,1,0,TimeUnit.MILLISECONDS,new ArrayBlockingQueue<>(DEPTH),
                    r->new Thread(r,"JCam-single-DNG")),DEPTH,
            Math.min(96L<<20,Runtime.getRuntime().maxMemory()/4));
    private static final Executor syncer=new ThreadPoolExecutor(0,1,20,TimeUnit.SECONDS,
            new ArrayBlockingQueue<>(1),r->new Thread(r,"JCam-DNG-sync"));

    // The serial renderer holds URIs and recipes, never sensor buffers. Bound its
    // backlog at admission as well, without discarding any accepted JPEG exports.
    private static final AtomicInteger renders=new AtomicInteger();
    static boolean rendering() { return renders.get()>0; }
    // Only the renderer produces work. An outstanding permit covers the entire
    // encode, including publication and service completion. Never queue bitmaps.
    private static final Semaphore publishing=new Semaphore(1);
    private static final Executor encoder=new ThreadPoolExecutor(0,1,20,TimeUnit.SECONDS,
            new ArrayBlockingQueue<>(1),r->new Thread(()->{
                try { android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_FOREGROUND); }
                catch (SecurityException denied) { /* Use the inherited priority. */ }
                r.run();
            },"JCam-JPEG"));
    private static final ThreadLocal<String> currentRender=new ThreadLocal<>();
    private static boolean overlap(Context context,long bitmapBytes) {
        if (bitmapBytes>64L<<20) return false;
        android.app.ActivityManager.MemoryInfo info=new android.app.ActivityManager.MemoryInfo();
        context.getSystemService(android.app.ActivityManager.class).getMemoryInfo(info);
        return !info.lowMemory && info.availMem-info.threshold >= (512L<<20)+bitmapBytes*2;
    }
    static void encode(Context context,long bitmapBytes,Runnable task) {
        String id=currentRender.get();
        if (id==null) { task.run(); return; } // synchronous editor export
        publishing.acquireUninterruptibly();
        boolean transferred=false;
        try {
            if (overlap(context,bitmapBytes)) {
                try {
                    encoder.execute(()->{
                        try { task.run(); }
                        finally {
                            try { finishRender(id); }
                            finally { publishing.release(); }
                        }
                    });
                    transferred=true;
                    currentRender.remove();
                    return;
                } catch (RejectedExecutionException rejected) { /* drain inline */ }
            }
            task.run();
        } finally { if (!transferred) publishing.release(); }
    }
    static void postJpeg(Handler renderer,Runnable export,Context context) {
        String id="jpeg-"+UUID.randomUUID();
        ProcessingService.begin(context.getApplicationContext(),id,ProcessingModel.Kind.JPEG);
        int depth=renders.incrementAndGet();
        long queued=SystemClock.elapsedRealtime();
        Log.d("RawTime","enqueue depth="+depth);
        ShutterProgress.changed();
        boolean accepted=false;
        try {
            accepted=renderer.post(()->{
                currentRender.set(id);
                try {
                    if (publishing.availablePermits()==0 && !overlap(context,64L<<20)) {
                        publishing.acquireUninterruptibly();
                        publishing.release();
                    }
                    Log.d("RawTime","render waitMs="+(SystemClock.elapsedRealtime()-queued)+" depth="+renders.get());
                    export.run();
                } finally {
                    if (currentRender.get()!=null) {
                        currentRender.remove();
                        finishRender(id);
                    }
                }
            });
        } finally { if (!accepted) finishRender(id); }
    }
    private static void finishRender(String id) {
        renders.decrementAndGet();
        ProcessingService.finish(id);
    }

    // Main-thread shutter dispatch and the actual setEnabled transition, on the sensor clock.
    private static boolean waiting;
    private static long pressNs;
    static void pressed() { waiting=true; pressNs=SystemClock.elapsedRealtimeNanos(); mark("press"); }
    // Consumed synchronously on the main thread, before the single-shot worker post.
    static long takePress() {
        long at=pressNs;
        pressNs=0;
        return at;
    }
    static void controls(boolean enabled) {
        if (waiting && enabled) { waiting=false; mark("ready"); }
    }
    static void submitting() { mark("submit"); }
    static void received() { mark("image"); }
    private static void mark(String event) { Log.d("RawTime",event+" "+SystemClock.elapsedRealtimeNanos()); }

    // Reserve before exposure (and before any SYNC burst). Oversize captures retain the
    // low-memory inline route. A transient lack of space must never fall back to it.
    static boolean hasCapacity(CameraEngine e) {
        android.media.ImageReader reader=e.reader;
        if (e.jpegMode || reader==null || e.output!=null && e.output.profile!=null &&
                e.output.profile.dualGain!=null) return true;
        long bytes=2L*reader.getWidth()*reader.getHeight();
        return renders.get()<8 && (!queue.fits(bytes) || queue.available(bytes));
    }

    static boolean reserve(CameraEngine e,boolean sync) {
        if (!sync && (e.jpegMode || e.reader==null ||
                e.output.profile!=null && e.output.profile.dualGain!=null)) return true;
        if (renders.get()>=8) return false;
        long bytes=2L*e.reader.getWidth()*e.reader.getHeight();
        if (!queue.fits(bytes)) return !sync;
        if (e.power.saveSlot!=null) return false;
        e.power.saveSlot=queue.reserve(bytes,e.reader.getImageFormat()==ImageFormat.RAW_SENSOR);
        return e.power.saveSlot!=null;
    }

    // Called after timestamp pairing, exposure verification and Processing.writing().
    static boolean handoff(CameraEngine e,NdkCaptureSession.Frame ndk) {
        if (e.power.saveSlot==null) return false;
        try {
            long start=SystemClock.elapsedRealtime();
            enqueue(e,e.pendingImage,ndk);
            Log.d("RawTime","handoff ms="+(SystemClock.elapsedRealtime()-start));
        } catch (Exception | OutOfMemoryError failure) {
            Log.e("JCamRAW","RAW handoff",failure);
            e.powerFail(Processing.reason(failure,"无法保存原始 DNG"));
            return true;
        }
        e.powerClear();
        mark("clear");
        e.powerUpdate();
        e.powerStatus("准备就绪",e.ready);
        return true;
    }

    static CompletableFuture<RawStore.Saved> enqueue(CameraEngine e,Image image,NdkCaptureSession.Frame ndk)
            throws Exception {
        mark("copy");
        SingleDng frame=new SingleDng(e,image,ndk);
        ProcessingModel.Job task=Objects.requireNonNull(e.power.single);
        Context app=frame.app;
        CaptureStyles.Shot style=frame.style;
        String preset=frame.preset;
        double ev=frame.ev;
        CompletableFuture<RawStore.Saved> result=e.power.saveSlot.submit(frame::write);
        e.power.saveSlot=null;
        e.power.single=null;
        result.whenComplete((saved,error)->{
            if (error!=null) {
                Log.e("JCamRAW","DNG save failed",error);
                String message=Processing.reason(error,"保存 DNG 失败");
                task.finish(ProcessingModel.State.FAILED,message);
                e.main.post(()->StatusNotify.warn(app,"保存失败："+message));
                return;
            }
            if (preset==null) DngFirst.single(app,task,saved);
            task.finish(ProcessingModel.State.DONE,"");
            e.main.post(()->e.deliverRaw(saved,style,preset,ev));
        });
        return result;
    }

    private final Context app;
    private final CameraEngine.Lens lens;
    private final CaptureResult result;
    private final NdkCaptureSession.Frame ndk;
    private final CaptureStyles.Shot style;
    private final String preset;
    private final double ev;
    private final int w,h,angle;
    private final Integer white;
    private final ByteBuffer pixels;
    private final SavedRaw preview;
    private final JSONObject data=new JSONObject();
    private final Date captured=new Date();

    private SingleDng(CameraEngine e,Image image,NdkCaptureSession.Frame frame) throws Exception {
        app=e.context;
        lens=e.lens;
        ndk=frame;
        result=ndk==null ? e.pendingResult : null;
        if (result!=null) CameraPower.traceExposure(e,result.getRequest(),result,"still");
        style=e.captureStyle;
        preset=ndk==null ? CaptureStyles.instantPreset(style.style) : null;
        Rational step=lens.sensor(CONTROL_AE_COMPENSATION_STEP);
        Integer actualIso=ndk==null ? result.get(CaptureResult.SENSOR_SENSITIVITY) : Integer.valueOf(ndk.iso);
        Long actualNs=ndk==null ? result.get(CaptureResult.SENSOR_EXPOSURE_TIME) : Long.valueOf(ndk.exposureNs);
        style.jpegBoostEv=actualIso!=null && actualNs!=null ? LiveExposure.jpegBoostEv(e,actualIso,actualNs) : 0;
        ev=e.manual ? Double.NaN : step!=null && step.isFinite() ? e.ev*step.doubleValue() : 0;
        w=image.getWidth(); h=image.getHeight(); angle=e.powerOrientation();
        Long timestamp=ndk==null ? result.get(CaptureResult.SENSOR_TIMESTAMP) : Long.valueOf(ndk.timestamp);
        if (timestamp==null || timestamp!=image.getTimestamp() ||
                w!=e.reader.getWidth() || h!=e.reader.getHeight())
            throw new IOException("RAW 与拍摄结果不匹配");
        boolean high=e.activeStream.highResolution();
        if (ndk==null && Build.VERSION.SDK_INT>=31) {
            Boolean binned=result.get(CaptureResult.SENSOR_RAW_BINNING_FACTOR_USED);
            if ((high || Integer.valueOf(SENSOR_PIXEL_MODE_MAXIMUM_RESOLUTION).equals(
                    result.get(CaptureResult.SENSOR_PIXEL_MODE))) && Boolean.TRUE.equals(binned))
                throw new IOException("无法标记非标准 Bayer 排列");
            data.put("rawBinningFactorUsed",binned)
                    .put("sensorBinningFactor",String.valueOf(lens.characteristics.get(SENSOR_INFO_BINNING_FACTOR)));
        }

        Integer fixed=lens.sensor(SENSOR_INFO_WHITE_LEVEL);
        Integer dynamic=ndk==null ? result.get(CaptureResult.SENSOR_DYNAMIC_WHITE_LEVEL)
                : ndk.whiteLevel>0 ? Integer.valueOf(ndk.whiteLevel) : null;
        white=dynamic==null ? fixed : dynamic;
        Image.Plane plane=image.getPlanes()[0];
        int format=image.getFormat(),stride=plane.getRowStride(),pixel=plane.getPixelStride();
        if (format==ImageFormat.RAW_SENSOR) {
            pixels=e.power.saveSlot.copy(plane.getBuffer(),w,h,stride,pixel);
        } else {
            int bits=format==ImageFormat.RAW10 ? 10 : format==ImageFormat.RAW12 ? 12 : 0;
            if (bits==0 || white==null || white<=0 || white>=(1<<bits))
                throw new IOException("打包 RAW 格式或白电平不一致");
            pixels=RawStore.unpackPacked(plane.getBuffer(),w,h,stride,bits);
        }
        preview=SavedRaw.begin(image,lens.characteristics,result,ndk==null?null:lens,ndk,angle);
        data.put("timestampNs",timestamp).put("width",w).put("height",h).put("orientationExif",angle)
                .put("format",format).put("whiteLevelStatic",fixed).put("whiteLevelDynamic",dynamic)
                .put("cfa",lens.sensor(SENSOR_INFO_COLOR_FILTER_ARRANGEMENT))
                .put("blackStatic",lens.characteristics==null ? Arrays.toString(lens.staticBlackLevels())
                        : String.valueOf(lens.sensor(SENSOR_BLACK_LEVEL_PATTERN)))
                .put("blackDynamic",Arrays.toString(ndk==null ? result.get(CaptureResult.SENSOR_DYNAMIC_BLACK_LEVEL)
                        : ndk.blackLevels))
                .put("neutral",ndk==null ? Arrays.toString(result.get(CaptureResult.SENSOR_NEUTRAL_COLOR_POINT))
                        : Arrays.toString(ndk.neutral))
                .put("colorTransform1",String.valueOf(lens.sensor(SENSOR_COLOR_TRANSFORM1)))
                .put("colorTransform2",String.valueOf(lens.sensor(SENSOR_COLOR_TRANSFORM2)))
                .put("forwardMatrix1",String.valueOf(lens.sensor(SENSOR_FORWARD_MATRIX1)))
                .put("forwardMatrix2",String.valueOf(lens.sensor(SENSOR_FORWARD_MATRIX2)))
                .put("sensorRowStride",stride).put("sensorPixelStride",pixel)
                .put("rawUnmodified",true).put("renderedColorSpace",JSONObject.NULL)
                .put("rawCompression",ndk==null ? "Camera2 uncompressed DNG" : "NDK uncompressed DNG");
        if (ndk==null) e.singleMetadata(data,preset);
        else {
            if (white==null || white<=0) throw new IOException("缺少 RAW 白电平");
            data.put("iso",ndk.iso).put("exposureNs",ndk.exposureNs);
            RawStore.addNdkRawFrameMetadata(data,ndk);
            e.ndkMetadata(data);
        }
        RawTransaction.metadata(e,data);
        if (high && RawStore.emptyRawTail(pixels.duplicate(),2*w,2*w,h))
            throw new IOException("高像素 RAW 末尾为空，未保存不完整读出");
    }

    private void inspect() throws Exception {
        CRC32 crc=new CRC32();
        MessageDigest sha=MessageDigest.getInstance("SHA-256");
        byte[] row=new byte[2*w];
        ByteBuffer src=pixels.duplicate();
        for (int y=0;y<h;y++) {
            src.get(row);
            SavedRaw.row(preview,row,y);
            crc.update(row);
            sha.update(row);
        }
        StringBuilder hex=new StringBuilder(64);
        for (byte b:sha.digest()) hex.append(Character.forDigit((b&255)>>>4,16)).append(Character.forDigit(b&15,16));
        data.put("sensorSha256LE",hex.toString()).put("sensorBufferCrc32LE",String.format(Locale.US,"%08x",crc.getValue()));
    }

    private void encode(OutputStream out) throws IOException {
        if (ndk==null) {
            try (DngCreator creator=new DngCreator(lens.characteristics,result)) {
                creator.setOrientation(angle);
                creator.setDescription("JCam 11.3: original Camera2 sensor capture; no app pixel processing");
                DngGuard.writeByteBuffer(creator,out,new Size(w,h),pixels.duplicate(),0);
            }
        } else {
            out.write(NdkBayerDng.header(lens,ndk,w,h,white,angle,captured));
            byte[] chunk=new byte[128*1024];
            ByteBuffer src=pixels.duplicate();
            while (src.hasRemaining()) {
                int n=Math.min(src.remaining(),chunk.length);
                src.get(chunk,0,n);
                out.write(chunk,0,n);
            }
        }
    }

    private RawStore.Saved write() throws Exception {
        mark("insert");
        String name="JCam_"+new SimpleDateFormat("yyyyMMdd_HHmmss_SSS",Locale.US).format(captured)+".dng";
        ContentResolver resolver=app.getContentResolver();
        ContentValues values=new ContentValues();
        values.put(MediaStore.Images.Media.DISPLAY_NAME,name);
        values.put(MediaStore.Images.Media.MIME_TYPE,"image/x-adobe-dng");
        values.put(MediaStore.Images.Media.RELATIVE_PATH,Environment.DIRECTORY_DCIM+"/JCam");
        values.put(MediaStore.Images.Media.IS_PENDING,1);
        Uri uri=resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,values);
        if (uri==null) throw new IOException("无法创建 DNG");
        boolean published=false;
        RawStore.Saved saved;
        try {
            ParcelFileDescriptor fd=resolver.openFileDescriptor(uri,"w");
            if (fd==null) throw new IOException("无法打开 DNG");
            try (FileOutputStream file=new ParcelFileDescriptor.AutoCloseOutputStream(fd);
                 BufferedOutputStream out=new BufferedOutputStream(file,256*1024)) {
                mark("encode");
                encode(out);
                out.flush();
                mark("sync");
                // The stream is complete and still pending. Both the durable write
                // and the audit must succeed before closing the file and publishing.
                try (RawSaveQueue.Sync pending=RawSaveQueue.Sync.start(syncer,file.getFD()::sync)) {
                    mark("rows");
                    inspect();
                }
                long bytes=file.getChannel().size();
                if (bytes<=pixels.remaining()) throw new IOException("DNG 写入不完整");
                data.put("camera2DngBytes",bytes);
            }
            saved=new RawStore.Saved(uri,name,data.put("name",name).put("uri",uri.toString()));
            mark("publish");
            values.clear();
            values.put(MediaStore.Images.Media.IS_PENDING,0);
            if (resolver.update(uri,values,null,null)!=1) throw new IOException("DNG 发布失败");
            published=true;
        } finally {
            if (!published) resolver.delete(uri,null,null);
        }
        mark("published");
        SavedRaw.published(preview,saved,style.calibration);
        mark("saved");
        try {
            Log.i("JCamCapture","SAVED "+saveSummary(data));
            RawStore.audit(app,"last-capture.json",data);
        } catch (RuntimeException | OutOfMemoryError unavailable) {
            Log.w("JCamRAW","Published without capture audit",unavailable);
        }
        return saved;
    }

    // A long bracket overflows logcat's ~4 KiB entry and drops the hashes
    // and file name. Keep the full per-probe report in last-capture.json.
    private static String saveSummary(JSONObject data) {
        String text=data.toString();
        if (data.has("rawMetering") && text.getBytes(java.nio.charset.StandardCharsets.UTF_8).length>3800) {
            try {
                JSONObject copy=new JSONObject(text);
                copy.getJSONObject("rawMetering").remove("probes");
                return copy.toString();
            } catch (org.json.JSONException invalid) { /* Preserve the original diagnostic. */ }
        }
        return text;
    }
}
