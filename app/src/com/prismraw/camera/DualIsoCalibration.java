package com.prismraw.camera;

import android.content.SharedPreferences;
import android.graphics.ImageFormat;
import android.graphics.Rect;
import android.hardware.camera2.*;
import android.media.Image;
import android.util.Log;
import android.util.Range;
import android.view.Surface;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.*;
import java.util.concurrent.*;
import static com.prismraw.camera.DualIsoProbe.*;

/** Owns only the active session's RAW stream, between shutters. No flash or save pipeline. */
final class DualIsoCalibration {
    private static final String TAG="JCamExposure";
    interface Listener {
        void progress(String text);
        void finished(Result result,String error,boolean reopen);
    }

    static DualIsoStore store(CameraEngine e) {
        CameraPower.Opened o=e.power.opened;
        if (o==null || o.lens.characteristics==null) return null;
        CameraCharacteristics c=o.lens.characteristics;
        Range<Integer> range=c.get(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        if (range==null) return null;
        Integer analog=c.get(CameraCharacteristics.SENSOR_MAX_ANALOG_SENSITIVITY);
        String key=DualIsoStore.key(o.lens.openId,o.lens.id,e.power.physical);
        SharedPreferences prefs=e.context.getSharedPreferences("preferences",0);
        return new DualIsoStore(prefs.getAll(),key,range.getLower(),
                analog==null ? 0 : Math.min(analog,range.getUpper()));
    }

    private final CameraEngine e;
    private final CameraPower.Opened owner;
    private final DualIsoStore store;
    private final long revision;
    private final Listener listener;
    private volatile boolean cancelled;
    private Pair pending;
    private int count;
    private long timestamp=-1;
    private boolean failed;
    private boolean finished;
    private boolean settle;

    DualIsoCalibration(CameraEngine e,DualIsoStore store,Listener listener) {
        this.e=e;
        this.owner=e.power.opened;
        this.store=store;
        this.listener=listener;
        revision=owner==null ? -1 : owner.physicalRevision;
    }

    private boolean current() {
        return e.power.current(owner) && owner.physicalRevision==revision &&
                !e.power.external && e.power.flash==null;
    }

    private String problem() {
        if (!current() || !owner.previewSeen || !store.key.equals(store(e).key))
            return "请关闭外部引闪并等待镜头就绪";
        if (e.busy || e.n7CapturePending || e.burstWriting || e.shotAfterFocus!=null ||
                e.focusHold!=null || e.power.shot!=null || e.power.leases.inUse(e.reader))
            return "相机正在拍摄，请稍后再试";
        if (owner.session==null || owner.jpeg || e.reader==null || owner.stream==null ||
                owner.stream.format!=ImageFormat.RAW_SENSOR || owner.output==null ||
                PowerInventory.path(owner.stream,owner.output)!=RawOutputCatalog.Path.REGULAR ||
                !owner.lens.manual()) return "请使用支持手动曝光的普通 Camera2 单帧 RAW 镜头";
        if (store.ceiling<=store.minimum) return "此镜头缺少可用的模拟 ISO 范围";
        return null;
    }

    void start() {
        e.worker.post(()->{
            if (cancelled) return;
            try {
                String why=problem();
                if (why!=null) { finish(null,why); return; }
                MeteredCapture.Limits limits=Camera2Metering.limits(owner.lens.characteristics,owner.lens.maxShutter());
                e.power.calibration=this;
                e.busy=true;
                owner.session.stopRepeating();
                new Thread(()->scan(limits),"JCam-ISO").start();
            } catch (Exception | OutOfMemoryError error) {
                Log.w(TAG,"start",error);
                finish(null,"此镜头无法启动手动 RAW 测量");
            }
        });
    }

    void cancel() { cancelled=true; }

    // Worker only. Wake the measurement thread immediately when retiring a session.
    void retire() {
        cancel();
        if (pending!=null) pending.frames.cancel(false);
        finish(null,"相机会话已关闭");
    }

    private void scan(MeteredCapture.Limits limits) {
        try {
            Result result;
            try {
                result=DualIsoProbe.run(this::read,store.minimum,store.ceiling,limits.minTime,limits.maxTime);
            } catch (StaleControls stale) {
                // Some HALs use the first still's settings until preview has advanced.
                // Restart the entire sweep so both sides of every edge use the same path.
                settle=true;
                Log.i(TAG,store.key+" restarting with manual preview settling");
                result=DualIsoProbe.run(this::read,store.minimum,store.ceiling,limits.minTime,limits.maxTime);
            }
            Result done=result;
            e.worker.post(()->finish(done,null));
        } catch (Exception | OutOfMemoryError error) {
            if (!cancelled) Log.w(TAG,"dual ISO scan stopped: "+error);
            String text=error instanceof StaleControls ? "相机未按请求改变曝光，无法确认第二档 ISO" :
                    error instanceof IllegalArgumentException ? error.getMessage() :
                    error instanceof TimeoutException ? "等待 RAW 超时，请重试" : "RAW 帧或实际曝光不符合要求，请重试";
            e.worker.post(()->finish(null,text));
        }
    }

    private static final class StaleControls extends Exception {}

    private Point read(String phase,int iso,long ns) throws Exception {
        if (cancelled) throw new CancellationException();
        String step=phase+" · ISO "+iso+" · 第 "+(++count)+" 组";
        e.main.post(()->{ if (!cancelled) listener.progress(step); });
        Pair pair=new Pair(iso,ns);
        if (!e.worker.post(pair::capture)) throw new CancellationException();
        // Drain the current two frames even on Back. No late probe may enter a still transaction.
        pair.frames.get(4500,TimeUnit.MILLISECONDS);
        if (cancelled) throw new CancellationException();
        if (Math.abs(pair.actual-iso)>.25*iso || Math.abs(pair.time-ns)>Math.max(10_000,ns*.05))
            throw new StaleControls();
        Point point=measure(iso,pair.actual,pair.samples[0],pair.samples[1],pair.black,pair.white);
        Log.i(TAG,String.format(Locale.US,"%s %s actual=%d ns=%d sigma=%.4f hf=%.3f rx=%.3f ry=%.3f flash=off",
                store.key,step,point.iso,pair.time,point.sigma,point.hf,point.rx,point.ry));
        return point;
    }

    private void finish(Result result,String error) {
        if (finished) return;
        finished=true;
        boolean reopen=false;
        if (e.power.calibration==this) {
            if (pending!=null) {
                pending.frames.cancel(false);
                pending=null;
                failed=true;
            }
            e.power.calibration=null;
            e.busy=false;
            if (e.power.current(owner)) {
                try {
                    if (failed) reopen=true;
                    else e.powerPreview();
                } catch (Exception invalid) { reopen=true; }
            }
        }
        boolean valid=!cancelled && current() && result!=null;
        boolean reset=reopen;
        String message=valid ? result.message : cancelled ? "测量已取消" :
                error==null ? "镜头已切换，请重新测量" : error;
        Log.i(TAG,store.key+" "+message);
        e.main.post(()->listener.finished(valid ? result : null,message,reset));
    }

    // Called immediately after acquireNextImage, before SingleDng or burst dispatch.
    static boolean image(CameraEngine e,Image image) {
        DualIsoCalibration scan=e.power.calibration;
        if (scan==null) return false;
        Pair pair=scan.pending;
        try (Image raw=image) {
            if (pair!=null) pair.image(raw);
        } catch (RuntimeException | OutOfMemoryError bad) {
            if (pair!=null) pair.fail(bad);
        }
        return true;
    }

    private final class Pair extends CameraCaptureSession.CaptureCallback {
        final int iso;
        final long ns;
        final CompletableFuture<Void> frames=new CompletableFuture<>();
        final short[][] samples=new short[2][PIXELS];
        final long[] stamps=new long[2];
        final CaptureResult[] results=new CaptureResult[2];
        int images,metadata,actual,white;
        double black;
        long time;

        Pair(int iso,long ns) { this.iso=iso; this.ns=ns; }

        void capture() {
            if (cancelled || e.power.calibration!=DualIsoCalibration.this || !current()) {
                frames.cancel(false);
                return;
            }
            pending=this;
            try {
                CaptureRequest.Builder b=e.powerRequest(settle ?
                        CameraDevice.TEMPLATE_PREVIEW : CameraDevice.TEMPLATE_STILL_CAPTURE);
                b.set(CaptureRequest.CONTROL_MODE,CaptureRequest.CONTROL_MODE_AUTO);
                b.set(CaptureRequest.CONTROL_AE_MODE,CaptureRequest.CONTROL_AE_MODE_OFF);
                b.set(CaptureRequest.FLASH_MODE,CaptureRequest.FLASH_MODE_OFF);
                b.set(CaptureRequest.CONTROL_ENABLE_ZSL,false);
                b.set(CaptureRequest.SENSOR_SENSITIVITY,iso);
                b.set(CaptureRequest.SENSOR_EXPOSURE_TIME,ns);
                int[] modes=owner.lens.characteristics.get(CameraCharacteristics.NOISE_REDUCTION_AVAILABLE_NOISE_REDUCTION_MODES);
                if (modes!=null) for (int mode:modes) if (mode==CaptureRequest.NOISE_REDUCTION_MODE_OFF)
                    b.set(CaptureRequest.NOISE_REDUCTION_MODE,mode);
                if (settle) {
                    b.addTarget(e.previewSurface);
                    b.set(CaptureRequest.SENSOR_FRAME_DURATION,Math.max(ns,33_333_333L));
                    owner.session.setRepeatingRequest(b.build(),new CameraCaptureSession.CaptureCallback() {
                        int seen;
                        @Override public void onCaptureCompleted(CameraCaptureSession s,CaptureRequest r,TotalCaptureResult t) {
                            if (pending!=Pair.this || ++seen!=3) return;
                            try { burst(b); }
                            catch (Exception error) { fail(error); }
                        }
                    },e.worker);
                } else burst(b);
            } catch (Exception | OutOfMemoryError error) { fail(error); }
        }

        private void burst(CaptureRequest.Builder b) throws CameraAccessException {
            b.addTarget(e.reader.getSurface());
            if (e.discardedYuv!=null) b.addTarget(e.discardedYuv.getSurface());
            CaptureRequest r=b.build();
            owner.session.captureBurst(Arrays.asList(r,r),this,e.worker);
        }

        void fail(Throwable error) {
            if (pending!=this) return;
            failed=true;
            frames.completeExceptionally(error);
        }

        @Override public void onCaptureFailed(CameraCaptureSession s,CaptureRequest r,CaptureFailure f) {
            fail(new IllegalStateException("RAW capture failed"));
        }
        @Override public void onCaptureSequenceAborted(CameraCaptureSession s,int id) {
            fail(new IllegalStateException("Sequence aborted"));
        }
        @Override public void onCaptureBufferLost(CameraCaptureSession s,CaptureRequest r,Surface target,long frame) {
            fail(new IllegalStateException("RAW buffer lost"));
        }
        @Override public void onCaptureCompleted(CameraCaptureSession s,CaptureRequest r,TotalCaptureResult total) {
            if (pending!=this) return;
            try {
                CaptureResult sensor=e.powerPhysical(total);
                if (!current() || sensor==null || !Objects.equals(e.power.physical,
                        sensor.get(CaptureResult.LOGICAL_MULTI_CAMERA_ACTIVE_PHYSICAL_ID)) ||
                        !FlashSelection.identity(owner.lens.openId,owner.lens.id,e.power.physical,
                                sensor!=total && total.getPhysicalCameraResults().containsKey(owner.lens.id)))
                    throw new IllegalStateException("Physical sensor changed");
                Integer mode=total.get(CaptureResult.FLASH_MODE),state=total.get(CaptureResult.FLASH_STATE);
                if (mode!=null && mode!=CaptureResult.FLASH_MODE_OFF || state!=null &&
                        (state==CaptureResult.FLASH_STATE_FIRED || state==CaptureResult.FLASH_STATE_PARTIAL))
                    throw new IllegalStateException("Unexpected flash state");
                results[metadata++]=sensor;
                complete();
            } catch (RuntimeException invalid) { fail(invalid); }
        }

        // Copy only nine interior patches. Close each Image immediately, including
        // on readers with maxImages=1. Image and result delivery may interleave.
        void image(Image raw) {
            Image.Plane plane=raw.getPlanes()[0];
            Rect area=raw.getCropRect();
            int stride=plane.getRowStride();
            if (raw.getFormat()!=ImageFormat.RAW_SENSOR || plane.getPixelStride()!=2 ||
                    area.width()<4*SIDE || area.height()<4*SIDE || stride<raw.getWidth()*2)
                throw new IllegalStateException("Invalid RAW geometry");
            ByteBuffer data=plane.getBuffer().slice().order(ByteOrder.LITTLE_ENDIAN);
            short[] dest=samples[images];
            int pos=0;
            for (int row=1;row<=3;row++) for (int col=1;col<=3;col++) {
                int left=area.left+area.width()*col/4-SIDE/2,top=area.top+area.height()*row/4-SIDE/2;
                for (int y=top;y<top+SIDE;y++) {
                    int offset=y*stride+left*2;
                    for (int x=0;x<SIDE;x++) dest[pos++]=data.getShort(offset+x*2);
                }
            }
            stamps[images++]=raw.getTimestamp();
            complete();
        }

        private void complete() {
            if (metadata!=2 || images!=2) return;
            CameraCharacteristics c=owner.lens.characteristics;
            white=c.get(CameraCharacteristics.SENSOR_INFO_WHITE_LEVEL);
            for (int i=0;i<2;i++) {
                CaptureResult r=results[i];
                long stamp=r.get(CaptureResult.SENSOR_TIMESTAMP);
                int gain=r.get(CaptureResult.SENSOR_SENSITIVITY);
                long t=r.get(CaptureResult.SENSOR_EXPOSURE_TIME);
                // Some HALs map several neighbouring requests to a single discrete gain.
                // Check exact repetition here and exact request equality at final selection.
                if (stamp!=stamps[i] || stamp<=timestamp || gain<store.minimum || gain>store.ceiling ||
                        t<=0 ||
                        i==1 && (gain!=actual || t!=time)) throw new IllegalStateException(
                                "RAW pair mismatch: ISO "+gain+"/"+iso+" ns "+t+"/"+ns+" stamp "+stamp+"/"+stamps[i]);
                timestamp=stamp;
                actual=gain;
                time=t;
                RawClipping.Black levels;
                try { levels=Camera2Metering.black(c,r,Camera2Metering.sensorCfa(c),white); }
                catch (java.io.IOException bad) { throw new IllegalStateException("Missing black level",bad); }
                if (levels==null) throw new IllegalStateException("Missing black level");
                for (float level:levels.levels) black+=level/8.0;
            }
            pending=null;
            frames.complete(null);
        }
    }
}
