package com.prismraw.camera;

import android.graphics.ImageFormat;
import android.hardware.camera2.*;
import android.media.Image;
import android.media.ImageReader;
import android.os.SystemClock;
import android.view.Surface;
import java.io.IOException;
import java.util.Arrays;
import java.util.concurrent.CompletableFuture;
import org.json.JSONObject;

/** One foreground operation. All camera fields and callbacks belong to CameraEngine.worker. */
final class FlashCapture {
    static final class Frame implements AutoCloseable {
        final Image image;
        final Runnable release;
        Frame(Image image,Runnable release) { this.image=image; this.release=release; }
        private boolean closed;

        public synchronized void close() { if (closed) return; closed=true; try { image.close(); } finally { release.run(); } }
    }

    final CameraEngine e;
    final CameraPower p;
    final CameraPower.Opened owner;
    final FlashUsb usb;
    final Object link;
    final CaptureStyles.Shot style;
    private ImageReader reader;
    private volatile FlashShot active;
    private volatile boolean stopped;
    private CompletableFuture<Void> settling;
    private final PhoneAssist assist;
    private final boolean manualFocus,autoFocus,continuous;
    private boolean holdAfLock;
    private final Runnable focusTimeout=this::finishFocus;
    private CaptureRequest cleanup;
    private float distance=Float.NaN;
    private long request;
    private int iso;
    final FlashRoute route;
    final FlashArm arm;
    volatile String settleIssue="等待手动预览稳定超时";
    volatile Long previewSkew;
    volatile long previewExposure,previewSpacing,previewDuration;

    FlashCapture(CameraEngine engine,FlashUsb transport,CaptureStyles.Shot style,FlashArm arm,boolean manualFocus) {
        e=engine; p=e.power; route=new FlashRoute(e); owner=route.opened; usb=transport; link=usb.identity(); this.style=style;
        this.arm=arm;
        this.manualFocus=manualFocus;
        CameraCharacteristics camera=owner.lens.ownerCharacteristics;
        if (camera==null) camera=route.sensor;
        int[] modes=route.sensor.get(CameraCharacteristics.CONTROL_AF_AVAILABLE_MODES);
        continuous=!route.fixed && modes!=null && Arrays.stream(modes).anyMatch(m->
                m==CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE ||
                m==CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_VIDEO);
        boolean hasAuto=!continuous && !route.fixed && modes!=null &&
                Arrays.stream(modes).anyMatch(m->m==CaptureRequest.CONTROL_AF_MODE_AUTO);
        this.autoFocus=hasAuto;
        boolean auto=continuous || hasAuto && owner.af!=null && owner.af.trigger;
        boolean allowAssist=e.context.getSharedPreferences("preferences",0).getBoolean(PhoneAssist.PREF,true);
        assist=new PhoneAssist(arm!=null && allowAssist,manualFocus,
                Boolean.TRUE.equals(camera.get(CameraCharacteristics.FLASH_INFO_AVAILABLE)),auto);
    }

    static long now() { return SystemClock.elapsedRealtimeNanos(); }

    private boolean current() {
        return !stopped && p.flash==this && p.current(owner) && reader==e.reader && e.busy &&
                route.revision==owner.physicalRevision && java.util.Objects.equals(route.physical,p.physical);
    }
    private boolean owns(FlashShot s) {
        return current() && active==s && s.sequence==e.captureSequence;
    }
    void disarm() {
        synchronized (FlashGate.LOCK) {
            stopped=true;
            FlashShot s=active;
            if (s!=null) s.permit.cancel();
        }
    }

    void cancel() {
        disarm();
        e.worker.post(()->{
            stopAssist();
            if (settling!=null) fail(settling,"已取消");
            if (active!=null) failed(active,"已取消");
        });
    }

    private void claim() throws IOException {
        if (arm!=null && !SingleDng.reserve(e,true)) throw new IOException(SingleDng.BUSY);
        p.flash=this;
        e.busy=true;
    }

    CompletableFuture<Void> settle(long exposure,int sensitivity) {
        CompletableFuture<Void> ready=new CompletableFuture<>();
        e.worker.post(()->{
            if (stopped || !p.current(owner)) { fail(ready,"相机会话已变更"); return; }
            Runnable begin=()->{
                if (stopped || ready.isDone()) return;
                try {
                    if (p.flash!=this) {
                        String problem=FlashRoute.problem(e);
                        if (problem!=null) throw new IOException(problem);
                        if (p.flash!=null || p.shot!=null || e.busy || e.n7CapturePending || e.burstWriting ||
                                p.single!=null || p.leases.inUse(e.reader) || e.pendingImage!=null ||
                                e.pendingResult!=null) throw new IOException("相机忙");
                        reader=e.reader;
                        if (reader.getImageFormat()!=ImageFormat.RAW_SENSOR || reader.getWidth()!=owner.stream.raw.getWidth() ||
                                reader.getHeight()!=owner.stream.raw.getHeight()) throw new IOException("RAW 通道不匹配");
                        if (assist.focusing()) {
                            p.snapshot=null;
                            claim();
                            request=exposure; iso=sensitivity; settling=ready;
                            assist.observe(p.previewDistance);
                            startFocus();
                            return;
                        }
                        if (route.fixed) distance=0;
                        if (!Float.isFinite(distance)) {
                            Float d=e.repeating.get(CaptureRequest.LENS_FOCUS_DISTANCE);
                            if (!Integer.valueOf(0).equals(e.repeating.get(CaptureRequest.CONTROL_AF_MODE))
                                    || d==null) d=p.previewDistance;
                            if (d==null || !Float.isFinite(d) || d<0) throw new IOException("请先合焦");
                            holdAfLock=PhoneAssist.holdAfLock(arm!=null,manualFocus,autoFocus,false,d,route.minFocus);
                            distance=holdAfLock?d:route.clampFocus(d);
                        }
                        claim();
                    }
                    if (!route.accepts(exposure,sensitivity)) throw new IOException("快门或 ISO 超出传感器范围");
                    settleIssue="等待手动预览稳定超时";
                    previewSkew=null;
                    request=exposure; iso=sensitivity; settling=ready;
                    startPreview(ready);
                } catch (Exception ex) { stopAssist(); ready.completeExceptionally(ex); }
            };
            if (p.flash==this || assist.focusing()) begin.run(); else e.flashFocus(begin);
        });
        return ready;
    }

    private void startFocus() throws CameraAccessException,IOException {
        if (!route.accepts(request,iso)) throw new IOException("快门或 ISO 超出传感器范围");
        // Never mutate the normal repeating builder. Prepare the escape request before enabling TORCH.
        CaptureRequest.Builder b=e.powerRequest(CameraDevice.TEMPLATE_PREVIEW);
        b.addTarget(e.previewSurface);
        e.powerApply(b);
        b.set(CaptureRequest.CONTROL_MODE,CaptureRequest.CONTROL_MODE_AUTO);
        b.set(CaptureRequest.CONTROL_AE_MODE,CaptureRequest.CONTROL_AE_MODE_ON);
        b.set(CaptureRequest.CONTROL_AF_MODE,continuous ? e.repeating.get(CaptureRequest.CONTROL_AF_MODE)
                : CaptureRequest.CONTROL_AF_MODE_AUTO);
        if (continuous || p.focus.selection()!=null)
            b.set(CaptureRequest.CONTROL_AF_REGIONS,e.repeating.get(CaptureRequest.CONTROL_AF_REGIONS));
        b.set(CaptureRequest.FLASH_MODE,CaptureRequest.FLASH_MODE_OFF);
        b.set(CaptureRequest.CONTROL_AF_TRIGGER,CaptureRequest.CONTROL_AF_TRIGGER_IDLE);
        cleanup=b.build();
        b.set(CaptureRequest.FLASH_MODE,CaptureRequest.FLASH_MODE_TORCH);
        CaptureRequest lit=b.build();
        CaptureRequest trigger;
        if (continuous) trigger=null;
        else {
            b.set(CaptureRequest.CONTROL_AF_TRIGGER,CaptureRequest.CONTROL_AF_TRIGGER_START);
            trigger=b.build();
        }
        CameraCaptureSession.CaptureCallback callback=new CameraCaptureSession.CaptureCallback() {
            long start=Long.MAX_VALUE;
            int litFrames;
            boolean triggered,sawActive;
            @Override public void onCaptureStarted(CameraCaptureSession session,CaptureRequest r,long ns,long frame) {
                if (r==trigger) start=frame;
            }
            @Override public void onCaptureCompleted(CameraCaptureSession session,CaptureRequest r,TotalCaptureResult result) {
                if (!current() || !assist.focusing() || session!=owner.session) return;
                CaptureResult sensor=e.powerPhysical(result);
                if (!route.matches(result,sensor)) {
                    stopAssist(); fail(settling,"对焦期间活动镜头改变"); return;
                }
                if (continuous) {
                    if (r!=lit || ++litFrames<3) return;
                    if (Integer.valueOf(CaptureResult.CONTROL_AF_STATE_PASSIVE_FOCUSED)
                            .equals(sensor.get(CaptureResult.CONTROL_AF_STATE)) &&
                            Integer.valueOf(CaptureResult.LENS_STATE_STATIONARY)
                            .equals(sensor.get(CaptureResult.LENS_STATE))) {
                        Float distance=sensor.get(CaptureResult.LENS_FOCUS_DISTANCE);
                        if (distance!=null && Float.isFinite(distance) && distance>=0) {
                            assist.observe(distance);
                            finishFocus();
                        }
                    }
                    return;
                }
                if (!triggered) {
                    if (r==lit) litFrames++;
                    if (litFrames>=2) {
                        triggered=true;
                        try { owner.session.capture(trigger,this,e.worker); }
                        catch (Exception ex) { stopAssist(); settling.completeExceptionally(ex); }
                    }
                    return;
                }
                if (result.getFrameNumber()<start) return;
                Float d=sensor.get(CaptureResult.LENS_FOCUS_DISTANCE);
                Integer af=sensor.get(CaptureResult.CONTROL_AF_STATE);
                if (af==null) af=result.get(CaptureResult.CONTROL_AF_STATE);
                if (Integer.valueOf(CaptureResult.CONTROL_AF_STATE_ACTIVE_SCAN).equals(af)) sawActive=true;
                boolean locked=Integer.valueOf(CaptureResult.CONTROL_AF_STATE_FOCUSED_LOCKED).equals(af) ||
                        Integer.valueOf(CaptureResult.CONTROL_AF_STATE_NOT_FOCUSED_LOCKED).equals(af);
                if (!Integer.valueOf(CaptureResult.LENS_STATE_MOVING).equals(sensor.get(CaptureResult.LENS_STATE))) {
                    assist.observe(d);
                    if (locked && (sawActive || result.getFrameNumber()>=start+2)
                            && d!=null && Float.isFinite(d) && d>=0) finishFocus();
                }
            }
        };
        e.worker.postDelayed(focusTimeout,PhoneAssist.TIMEOUT_MS);
        owner.session.setRepeatingRequest(lit,callback,e.worker);
    }

    private void finishFocus() {
        if (!assist.focusing()) return;
        e.worker.removeCallbacks(focusTimeout);
        float rawDistance=assist.finish();
        if (!current() || !Float.isFinite(rawDistance)) {
            stopAssist(); fail(settling,"未获得有效对焦距离"); return;
        }
        holdAfLock=PhoneAssist.holdAfLock(arm!=null,manualFocus,autoFocus,true,rawDistance,route.minFocus);
        distance=holdAfLock?rawDistance:route.clampFocus(rawDistance);
        try {
            settleIssue="未确认手机闪光灯关闭";
            startPreview(settling);
        } catch (Exception failure) { stopAssist(); settling.completeExceptionally(failure); }
    }

    private void stopAssist() {
        e.worker.removeCallbacks(focusTimeout);
        if (!assist.cancel() || cleanup==null || p.flash!=this) return;
        try { owner.session.setRepeatingRequest(cleanup,null,e.worker); }
        catch (Exception closed) {
            try { owner.session.stopRepeating(); } catch (Exception ignored) { /* session closing */ }
        }
    }

    private void startPreview(CompletableFuture<Void> ready) throws CameraAccessException {
        CaptureRequest preview=build(ready,false);
        owner.session.setRepeatingRequest(preview,new CameraCaptureSession.CaptureCallback() {
            long prev=-1,previousStart,previousFrame; Long skew;
            @Override public void onCaptureCompleted(CameraCaptureSession session,CaptureRequest r,
                                                      TotalCaptureResult result) {
                if (settling!=ready || !current() || session!=owner.session || r!=preview) return;
                CaptureResult sensor=e.powerPhysical(result);
                if (!route.matches(result,sensor)) {
                    fail(ready,"活动镜头改变或缺少物理镜头结果"); disarm(); return;
                }
                if (arm!=null && cleanup!=null) {
                    Integer mode=result.get(CaptureResult.FLASH_MODE);
                    Integer state=result.get(CaptureResult.FLASH_STATE);
                    boolean off=Integer.valueOf(CaptureResult.FLASH_MODE_OFF).equals(mode);
                    boolean idle=state==null || state==CaptureResult.FLASH_STATE_READY ||
                            state==CaptureResult.FLASH_STATE_UNAVAILABLE;
                    if (!off || !idle) {
                        if (assist.permitsBurst()) disarm();
                        assist.offFrame(false,false); prev=-1; return;
                    }
                    assist.offFrame(off,idle);
                    settleIssue="等待手动预览稳定超时";
                }
                Long time=sensor.get(CaptureResult.SENSOR_EXPOSURE_TIME);
                Integer actual=sensor.get(CaptureResult.SENSOR_SENSITIVITY);
                Long readout=sensor.get(CaptureResult.SENSOR_ROLLING_SHUTTER_SKEW);
                String why=time==null?"预览缺少传感器曝光时间":
                        actual==null?"预览缺少传感器 ISO":
                        Math.abs(time-request)>FlashScanPolicy.Q?"预览曝光时间与请求不符："+time+" ns":
                        actual!=iso?"预览 ISO 与请求不符："+actual:
                        readout!=null && readout<0?"预览滚动快门偏斜无效":null;
                if (why!=null) {
                    settleIssue=why; prev=-1;
                    if (ready.isDone()) disarm();
                    return;
                }
                // Some HALs omit keys from the catalog or preview. Probe only with dry RAW.
                if (ready.isDone()) {
                    if (time!=prev || !java.util.Objects.equals(readout,skew) ||
                            arm!=null && !Long.valueOf(arm.duration).equals(sensor.get(CaptureResult.SENSOR_FRAME_DURATION)))
                        disarm();
                    return;
                }
                Long start=sensor.get(CaptureResult.SENSOR_TIMESTAMP);
                Long duration=sensor.get(CaptureResult.SENSOR_FRAME_DURATION);
                if (assist.permitsBurst() && prev==time && java.util.Objects.equals(skew,readout)) {
                    if (arm!=null) {
                        if (start==null || duration==null || readout==null || previousStart<=0 ||
                                result.getFrameNumber()!=previousFrame+1 ||
                                !arm.preview(time,readout,duration,start-previousStart)) {
                            settleIssue="预览时序与确认值不符";
                            prev=-1;
                            return;
                        }
                        previewSpacing=start-previousStart;
                        previewDuration=duration;
                    }
                    previewExposure=time;
                    previewSkew=readout;
                    ready.complete(null);
                }
                previousStart=start==null?0:start;
                previousFrame=result.getFrameNumber();
                prev=time; skew=readout;
            }
        },e.worker);
    }

    private CaptureRequest build(Object tag,boolean raw) throws CameraAccessException {
        CaptureRequest.Builder b=e.powerRequest(CameraDevice.TEMPLATE_PREVIEW);
        b.addTarget(e.previewSurface);
        if (raw) b.addTarget(reader.getSurface());
        e.powerApply(b);
        CameraPower.still(e,b);
        b.set(CaptureRequest.CONTROL_MODE,CaptureRequest.CONTROL_MODE_AUTO);
        b.set(CaptureRequest.CONTROL_AE_MODE,CaptureRequest.CONTROL_AE_MODE_OFF);
        b.set(CaptureRequest.SENSOR_EXPOSURE_TIME,request);
        b.set(CaptureRequest.SENSOR_SENSITIVITY,iso);
        b.set(CaptureRequest.SENSOR_FRAME_DURATION,route.frameNs(request));
        if (holdAfLock) {
            b.set(CaptureRequest.CONTROL_AF_MODE,CaptureRequest.CONTROL_AF_MODE_AUTO);
            b.set(CaptureRequest.CONTROL_AF_TRIGGER,CaptureRequest.CONTROL_AF_TRIGGER_IDLE);
            if (p.focus.selection()!=null)
                b.set(CaptureRequest.CONTROL_AF_REGIONS,e.repeating.get(CaptureRequest.CONTROL_AF_REGIONS));
        } else {
            b.set(CaptureRequest.CONTROL_AF_MODE,CaptureRequest.CONTROL_AF_MODE_OFF);
            if (!route.fixed) b.set(CaptureRequest.LENS_FOCUS_DISTANCE,route.clampFocus(distance));
        }
        if (android.os.Build.VERSION.SDK_INT>=30 &&
                route.sensor.getAvailableCaptureRequestKeys().contains(CaptureRequest.CONTROL_ZOOM_RATIO))
            b.set(CaptureRequest.CONTROL_ZOOM_RATIO,1f);
        b.set(CaptureRequest.FLASH_MODE,CaptureRequest.FLASH_MODE_OFF);
        b.set(CaptureRequest.CONTROL_ENABLE_ZSL,false);
        b.setTag(tag);
        return b.build();
    }

    void capture(FlashShot s,FlashShot base) {
        e.worker.post(()->{
            try {
                if (!current() || !assist.permitsBurst() || s.requestedE!=request || s.iso!=iso || !s.permit.active(now()))
                    throw new IOException("会话失效");
                if (s.sync) {
                    if (link==null || link!=usb.identity() || previewSkew==null)
                        throw new IOException("引闪连接或时序无效");
                    if (arm!=null) {
                        if (!arm.matches(owner,route.revision,route.physical,link,request,iso,(int)(s.latency/FlashScanPolicy.Q)) ||
                                !arm.preview(previewExposure,previewSkew,previewDuration,previewSpacing))
                            throw new IOException("引闪参数已变化");
                    } else if (base==null || base.link!=link || !route.same(base) || previewSkew!=base.skew ||
                            base.iso!=iso || base.requestedE!=request || distance!=base.focus)
                        throw new IOException("扫描基准失效");
                }
                active=s; s.sequence=++e.captureSequence;
                s.focus=distance; s.owner=owner; s.link=link; s.physical=route.physical;
                s.revision=route.revision;
                Burst burst=new Burst(s,base);
                owner.session.captureBurst(Arrays.asList(burst.a,burst.b,burst.target),burst,e.worker);
            } catch (Exception ex) { failed(s,ex.toString()); }
        });
    }

    private final class Burst extends CameraCaptureSession.CaptureCallback {
        final FlashShot shot,cal;
        final CaptureRequest a,b,target;
        Burst(FlashShot s,FlashShot base) throws CameraAccessException {
            shot=s; cal=base;
            a=build(s.id+"/A",false); b=build(s.id+"/B",false); target=build(s.id+"/RAW",true);
        }
        private boolean valid(CameraCaptureSession session) { return owner.session==session && owns(shot); }
        @Override public void onCaptureStarted(CameraCaptureSession session,CaptureRequest r,long ns,long frame) {
            long arrival=now();
            if (!valid(session)) return;
            FlashShot s=shot;
            if (ns<=0 || ns>arrival) { failed(s,"传感器时钟错误"); return; }
            if (r==a && s.lead==0) {
                s.lead=ns; s.leadArrival=arrival; s.leadFrame=frame;
                if (!s.sync) return;
                s.predicted=ns+s.calibratedLead;
                s.plan=new FlashTiming(s.predicted,arm==null?cal.exposure:arm.exposure,
                        arm==null?cal.skew:arm.skew,s.latency);
                s.scheduled=true;
                usb.send(s.plan,s.permit,()->owns(s) && link==usb.identity() && s.permit.active(now()),s.tx::complete);
            } else if (r==b && s.second==0 && frame==s.leadFrame+1 && ns>s.lead) {
                s.second=ns; s.secondArrival=arrival;
                if (arm!=null && Math.abs(2*(ns-s.lead)-arm.lead)>FlashScanPolicy.Q)
                    s.permit.cancel();
            } else if (r==target && s.start==0 && frame==s.leadFrame+2 && s.second>0 && ns>s.second) {
                s.start=ns; s.arrival=arrival; s.frameNumber=frame;
                e.latestCaptureTimestamp=Math.max(e.latestCaptureTimestamp,ns);
            } else failed(s,"预测序列错误");
        }
        @Override public void onCaptureCompleted(CameraCaptureSession session,CaptureRequest r,TotalCaptureResult result) {
            if (!valid(session)) return;
            CaptureResult sensor=e.powerPhysical(result);
            if (!route.matches(result,sensor)) { failed(shot,"活动镜头已改变"); return; }
            Long duration=sensor.get(CaptureResult.SENSOR_FRAME_DURATION);
            if (duration==null || duration<=0) { failed(shot,"拍摄结果缺少有效帧时长"); return; }
            Long timestamp=sensor.get(CaptureResult.SENSOR_TIMESTAMP);
            long expected=r==a?shot.lead:r==b?shot.second:shot.start;
            if (timestamp==null || timestamp!=expected) { failed(shot,"拍摄结果传感器时间戳缺失或不匹配"); return; }
            if (r==a) shot.firstDuration=duration;
            else if (r==b) shot.secondDuration=duration;
            else if (r==target && shot.start>0 && result.getFrameNumber()==shot.frameNumber &&
                    shot.firstDuration>0 && shot.secondDuration>0 && shot.result==null) {
                shot.result=e.pendingResult=sensor;
                e.powerWrite();
            } else failed(shot,"目标帧不匹配");
        }
        @Override public void onCaptureFailed(CameraCaptureSession c,CaptureRequest r,CaptureFailure f) {
            if (valid(c)) failed(shot,"请求失败 "+f.getReason());
        }
        @Override public void onCaptureSequenceAborted(CameraCaptureSession c,int id) {
            if (valid(c)) failed(shot,"序列中止");
        }
        @Override public void onCaptureBufferLost(CameraCaptureSession c,CaptureRequest r,Surface surface,long frame) {
            if (valid(c)) failed(shot,"丢失图像");
        }
    }

    private static void fail(CompletableFuture<?> future,String reason) {
        future.completeExceptionally(new IOException(reason));
    }
    private void failed(FlashShot s,String reason) {
        s.permit.cancel();
        if (!s.scheduled) s.tx.complete(new FlashUsb.Transfer("CANCELLED",reason));
        fail(s.frame,reason);
    }

    boolean pair() {
        Image image=e.pendingImage;
        CaptureResult result=e.pendingResult;
        e.pendingImage=null; e.pendingResult=null;
        FlashShot s=active;
        if (s==null || !owns(s) || result!=s.result) { image.close(); return true; }
        s.imageTime=image.getTimestamp();
        Frame f=new Frame(image,p.leases.retain(reader));
        if (!s.frame.complete(f)) f.close();
        return true;
    }

    // The controller waits only for the copy here. Its evidence remains pending until commit.
    CompletableFuture<RawStore.Saved> publish(FlashShot s,Frame frame) throws Exception {
        CompletableFuture<CompletableFuture<RawStore.Saved>> accepted=new CompletableFuture<>();
        if (!e.worker.post(()->{
            // A timeout may also close the lease on the controller thread.
            synchronized (frame) {
                if (frame.closed || !owns(s)) { fail(accepted,"已取消保存"); return; }
                try {
                    e.captureStyle=style;
                    CaptureColor.snapshot(e,style);
                    e.pendingResult=s.result;
                    Processing.single(e);
                    if (!Processing.writing(e)) { fail(accepted,"无法开始写入"); return; }
                    CompletableFuture<RawStore.Saved> save=SingleDng.enqueue(e,frame.image,null);
                    frame.close();
                    accepted.complete(save);
                } catch (Exception | OutOfMemoryError error) {
                    accepted.completeExceptionally(error);
                }
            }
        })) throw new IOException("相机已关闭");
        return accepted.get(3,java.util.concurrent.TimeUnit.SECONDS);
    }

    JSONObject audit() { return active.summary(); }

    void retire() {
        disarm();
        stopAssist();
        if (settling!=null) fail(settling,"相机已关闭");
        if (active!=null) failed(active,"相机已关闭");
        if (p.flash==this) p.flash=null;
    }

    CompletableFuture<Boolean> restore(Runnable released) {
        disarm();
        CompletableFuture<Boolean> restored=new CompletableFuture<>();
        e.worker.post(()->{
            if (p.flash==this) {
                retire();
                if (e.pendingImage!=null) e.pendingImage.close();
                e.pendingImage=null; e.pendingResult=null;
                Processing.cleared(e);
                e.captureStyle=null; e.busy=false;
            }
            if (!p.current(owner) || e.busy) { restored.complete(false); return; }
            p.restorePhysical=route.physical;
            p.restored=restored;
            p.restoreAfter=now();
            e.powerUpdate();
            if (released!=null) e.main.post(released);
        });
        return restored;
    }
}
