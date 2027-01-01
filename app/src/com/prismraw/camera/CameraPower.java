package com.prismraw.camera;

import android.graphics.Rect;
import android.hardware.camera2.*;
import android.os.HandlerThread;
import android.util.Size;
import java.util.concurrent.ExecutorService;
import java.util.function.Consumer;

/** Worker-owned state. The UI only reads the volatile session snapshot. */
final class CameraPower {
    static final class Opened {
        final CameraCaptureSession session;
        final CameraEngine.Lens lens;
        final CameraCatalog.Stream stream;
        final CameraCatalog.Output output;
        final int generation, request, depth;
        final boolean jpeg;
        final Camera2PointAf af;
        final boolean areaSupported;
        volatile String flashRefusal;
        volatile long physicalRevision;
        volatile boolean previewSeen;

        Opened(CameraEngine e) {
            session=e.session;
            lens=e.lens;
            stream=e.activeStream;
            output=e.output;
            generation=e.generation;
            request=e.currentOpen;
            depth=e.reader==null ? 0 : e.reader.getMaxImages();
            jpeg=e.jpegMode;
            Camera2PointAf adapter=null;
            if (session!=null && lens.javaAvailable()) {
                try { adapter=new Camera2PointAf(lens.characteristics); }
                catch (RuntimeException missing) { /* optional camera metadata */ }
            }
            af=adapter;
            areaSupported=adapter!=null ? adapter.mode!=PointAfController.Mode.OFF :
                    session==null && nativeAreaAvailable(lens);
        }
    }

    final CameraEngine e;
    final PreviewPolicy previewPolicy=new PreviewPolicy();
    RawRing ring;
    Object shutterArm;
    volatile BurstArm burstArm;
    private Boolean armFocused;

    static void arm(CameraEngine e,Opened owner,Object token) {
        e.worker.post(()->{
            CameraPower p=e.power;
            if (!p.current(owner) || p.external || e.busy) return;
            p.shutterArm=token;
            p.armFocused=null;
            RawRing.cadence(e,true);
        });
    }

    static void disarm(CameraEngine e,Object token) {
        e.worker.post(()->{
            if (token!=e.power.shutterArm) return;
            e.power.shutterArm=null;
            RawRing.cadence(e,false);
        });
    }

    // Require a fresh tagged AF-C result. No trigger pulse or distance override.
    private void confirm(CaptureRequest request,CaptureResult result) {
        Object token=shutterArm;
        PowerPanel.Target point=target;
        PowerPanel panel=ui;
        if (token==null || panel==null || request.getTag()!=focus.selection() || e.focusHold!=null) return;
        boolean focused=Integer.valueOf(CaptureResult.CONTROL_AF_STATE_PASSIVE_FOCUSED)
                .equals(result.get(CaptureResult.CONTROL_AF_STATE)) &&
                Camera2PointAf.continuous(request,result) &&
                Integer.valueOf(CaptureResult.LENS_STATE_STATIONARY).equals(result.get(CaptureResult.LENS_STATE));
        if (armFocused!=null && armFocused==focused) return;
        armFocused=focused;
        e.main.post(()->panel.shutter.confirm(token,point,focused));
    }
    final LiveExposure live=new LiveExposure();
    volatile NanoHdr hdr;
    volatile AfAreaMode area=AfAreaMode.WIDE_AUTO;
    final PointAfController focus=new PointAfController();
    volatile Opened opened;
    volatile PowerPanel ui;
    volatile CameraTopology.OpeningBackend backend;
    volatile ExposureMetering.Options options;
    volatile boolean clipping;
    boolean shotClipping;
    ExposureMetering.Options shotOptions;
    ProcessingPolicy shotPolicy=ProcessingPolicy.BALANCED;
    volatile RawOutputCatalog.Candidate desired;
    CaptureBudget.Job burstJob;
    CaptureBudget.Estimate burstEstimate;
    int stride;
    long capturedBytes;
    PointAfController.Capture snapshot;
    private PowerPanel.Target target;
    private PointAfController.State nativeState;
    private long lastFrame=-1;
    private Runnable timeout;
    private Runnable waiting;
    RawTransaction shot;
    DualIsoCalibration calibration;
    volatile boolean external;
    volatile FlashCapture flash;
    volatile long appliedNs;
    static long manualLimit(CameraEngine e,CameraEngine.Lens lens) {
        if (!e.power.external) return lens.maxShutter();
        return Math.min(lens.maxShutter(),Math.max(AutoExposure.PREVIEW_NS,e.power.appliedNs));
    }
    volatile boolean flashPinned;
    volatile String physical;
    volatile Float previewDistance;
    long restoreAfter;
    String restorePhysical;
    java.util.concurrent.CompletableFuture<Boolean> restored;
    ProcessingModel.Job single;
    RawSaveQueue.Slot saveSlot;
    ExecutorService scanner;
    final ReaderLeases leases=new ReaderLeases();

    CameraPower(CameraEngine engine) { e=engine; }

    // Match the first repeating request so its FPS does not reconfigure the streams.
    // Limited lenses override the template in apply(). Keep their existing startup policy.
    static android.util.Range<Integer> previewFps(CameraEngine e,CameraCatalog.Stream stream) {
        CameraEngine.Lens lens=e.lens;
        if (e.power.flashPinned || !lens.id.equals(lens.openId) || !lens.manual() ||
                e.output.profile!=null || e.output.dcg!=null || stream.highResolution() ||
                stream.rawViewfinder() || stream.remosaic || lens.ownerCharacteristics==null) return null;
        try {
            java.util.List<CaptureRequest.Key<?>> keys=lens.ownerCharacteristics.getAvailableSessionKeys();
            if (keys!=null && keys.contains(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE))
                return PreviewPolicy.startup(e,e.powerRequest(CameraDevice.TEMPLATE_PREVIEW)
                        .get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE));
        } catch (CameraAccessException | RuntimeException unavailable) {
            // Optional hint. The normal startup range and retry without parameters still apply.
        }
        return null;
    }

    static void opened(CameraEngine e) {
        CameraPower p=e.power;
        p.clear();
        p.restored=null; p.lastFrame=-1; p.physical=null; p.previewDistance=null;
        p.opened=new Opened(e);
        RawRing.retire(e);
        p.ring=new RawRing(e);
    }

    boolean current(Opened o) {
        return o!=null && o==opened && o.session==e.session && o.lens==e.lens &&
                o.generation==e.generation && o.request==e.requestedOpen && e.ready;
    }

    static boolean tap(CameraEngine e, Consumer<Boolean> listener) {
        if (!(listener instanceof PowerPanel.Target)) return false;
        e.power.select((PowerPanel.Target)listener);
        return true;
    }

    private void select(PowerPanel.Target next) {
        Opened o=opened;
        if (!current(o) || next.owner!=o || e.busy || e.focusHold!=null || e.shotAfterFocus!=null ||
                e.n7CapturePending || o.session!=null && e.repeating==null) return;
        clear();
        target=next;
        try {
            if (!o.areaSupported) throw new IllegalStateException();
            if (o.session==null) {
                next.show(PointAfController.State.SEARCHING,true);
                e.powerUpdate();
                return;
            }
            Rect r=e.focusCrop;
            if (r==null || r.isEmpty()) r=o.lens.characteristics.get(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE);
            Size size=o.stream.preview;
            if (r==null || size==null) throw new IllegalStateException();
            PointAfController.Region region=PointAfController.Region.fromTap(r.left,r.top,r.right,r.bottom,
                    next.x,next.y,(float)size.getWidth()/size.getHeight(),next.area.fraction);
            PointAfController.Selection selection=focus.select(o.session,o.generation,region,o.af.mode,lastFrame+1);
            o.af.preview(e.repeating,selection);
            e.powerPreview();
            notifyTarget();
            arm(selection);
        } catch (Exception unsupported) {
            clear();
            next.show(PointAfController.State.IDLE,false);
            e.powerUpdate();
        }
    }

    private void notifyTarget() {
        if (target!=null && focus.selection()!=null) target.show(focus.state(),focus.selection().continuous());
    }

    private void arm(PointAfController.Selection original) {
        if (timeout!=null) return;
        timeout=()->{
            timeout=null;
            if (current(opened) && focus.timeout(original)) settled();
        };
        e.worker.postDelayed(timeout,1500);
    }

    static void observe(CameraEngine e, CaptureRequest request, CaptureResult result) {
        CameraPower p=e.power;
        Opened o=p.opened;
        if (!p.current(o)) return;
        if (result.getFrameNumber()%8==0) traceExposure(e,request,result,"preview");
        String active=result.get(CaptureResult.LOGICAL_MULTI_CAMERA_ACTIVE_PHYSICAL_ID);
        boolean changed=!java.util.Objects.equals(p.physical,active);
        if (changed) {
            p.physical=active;
            o.physicalRevision++;
        }
        p.live.frame(e,result,changed || !o.previewSeen);
        PreviewPolicy.observe(e,request,result);
        RawRing.observe(e,request,result);
        if (changed || !o.previewSeen) {
            o.previewSeen=true;
            PowerPanel panel=p.ui;
            if (panel!=null) e.main.post(panel::physicalChanged);
        }
        Integer af=result.get(CaptureResult.CONTROL_AF_STATE);
        if (af==null || af==0 || af==2 || af==4) p.previewDistance=result.get(CaptureResult.LENS_FOCUS_DISTANCE);
        if (p.restored!=null) {
            Long ns=result.get(CaptureResult.SENSOR_TIMESTAMP);
            if (ns!=null && ns>p.restoreAfter && e.repeating!=null &&
                    java.util.Objects.equals(p.physical,p.restorePhysical) &&
                    java.util.Objects.equals(request.get(CaptureRequest.CONTROL_AE_MODE),
                        e.repeating.get(CaptureRequest.CONTROL_AE_MODE))) {
                p.restored.complete(true); p.restored=null;
            }
        }
        if (o.af==null) return;
        p.lastFrame=Math.max(p.lastFrame,result.getFrameNumber());
        PointAfController.State before=p.focus.state();
        if (p.focus.selection()==null) {
            p.confirm(request,result);
            return;
        }
        if (!o.af.observe(p.focus,o.session,o.generation,request,result)) return;
        p.confirm(request,result);
        if (before==p.focus.state()) return;
        if (p.focus.state()==PointAfController.State.SEARCHING) {
            p.notifyTarget();
            p.arm(p.focus.selection());
        } else p.settled();
    }

    static void traceExposure(CameraEngine e,CaptureRequest q,CaptureResult r,String kind) {
        if (q==null || !android.util.Log.isLoggable("JCamExposure",android.util.Log.DEBUG)) return;
        CameraEngine.Lens l=e.lens;
        StringBuilder s=new StringBuilder(kind).append(" id=").append(l.id).append(" mm=").append(l.equivalent)
                .append(" time=").append(l.sensor(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE))
                .append(" iso=").append(l.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE))
                .append(" analog=").append(l.sensor(CameraCharacteristics.SENSOR_MAX_ANALOG_SENSITIVITY))
                .append(" boost=").append(l.sensor(CameraCharacteristics.CONTROL_POST_RAW_SENSITIVITY_BOOST_RANGE))
                .append(" step=").append(l.sensor(CameraCharacteristics.CONTROL_AE_COMPENSATION_STEP))
                .append(" range=").append(l.sensor(CameraCharacteristics.CONTROL_AE_COMPENSATION_RANGE))
                .append(" locks=").append(e.exposureLocks).append(" ev=").append(e.ev)
                .append(" target=").append(e.iso).append("/").append(e.exposure)
                .append(" req=").append(q.get(CaptureRequest.SENSOR_SENSITIVITY)).append("/")
                .append(q.get(CaptureRequest.SENSOR_EXPOSURE_TIME)).append("/")
                .append(q.get(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST)).append("/")
                .append(q.get(CaptureRequest.CONTROL_AE_MODE)).append("/")
                .append(q.get(CaptureRequest.CONTROL_AE_EXPOSURE_COMPENSATION)).append("/")
                .append(q.get(CaptureRequest.CONTROL_MODE)).append("/").append(q.get(CaptureRequest.TONEMAP_MODE))
                .append(" res=").append(r.get(CaptureResult.SENSOR_SENSITIVITY)).append("/")
                .append(r.get(CaptureResult.SENSOR_EXPOSURE_TIME)).append("/")
                .append(r.get(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST)).append("/")
                .append(r.get(CaptureResult.CONTROL_AE_MODE)).append("/")
                .append(r.get(CaptureResult.CONTROL_AE_EXPOSURE_COMPENSATION)).append("/")
                .append(r.get(CaptureResult.CONTROL_MODE)).append("/").append(r.get(CaptureResult.TONEMAP_MODE))
                .append(" frame=").append(r.getFrameNumber()).append(" dt=").append(r.get(CaptureResult.SENSOR_FRAME_DURATION));
        s.append(" fpsReq=").append(q.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE))
                .append(" fpsRes=").append(r.get(CaptureResult.CONTROL_AE_TARGET_FPS_RANGE))
                .append(" active=").append((Object)l.sensor(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE))
                .append(" pixels=").append((Object)l.sensor(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE))
                .append(" cropReq=").append(q.get(CaptureRequest.SCALER_CROP_REGION))
                .append(" cropRes=").append(r.get(CaptureResult.SCALER_CROP_REGION))
                .append(" focal=").append(r.get(CaptureResult.LENS_FOCAL_LENGTH))
                .append(" skewNs=").append(r.get(CaptureResult.SENSOR_ROLLING_SHUTTER_SKEW))
                .append(" afMode=").append(q.get(CaptureRequest.CONTROL_AF_MODE)).append("/")
                .append(r.get(CaptureResult.CONTROL_AF_MODE)).append(" trigger=").append(q.get(CaptureRequest.CONTROL_AF_TRIGGER))
                .append(" afRegions=").append(java.util.Arrays.toString(q.get(CaptureRequest.CONTROL_AF_REGIONS)))
                .append(" sensorNs=").append(r.get(CaptureResult.SENSOR_TIMESTAMP));
        if (android.os.Build.VERSION.SDK_INT>=30) s.append(" zoom=").append(r.get(CaptureResult.CONTROL_ZOOM_RATIO));
        if (android.os.Build.VERSION.SDK_INT>=31) s.append(" pixelMode=").append(r.get(CaptureResult.SENSOR_PIXEL_MODE))
                .append(" binned=").append(r.get(CaptureResult.SENSOR_RAW_BINNING_FACTOR_USED));
        android.util.Log.d("JCamExposure",s.toString());
    }

    private void settled() {
        if (timeout!=null) e.worker.removeCallbacks(timeout);
        timeout=null;
        notifyTarget();
        Runnable run=waiting;
        if (run!=null && e.shotAfterFocus==run) e.shotAfterFocus=null;
        else run=null;
        waiting=null;
        if (!focus.selection().continuous() && focus.state()==PointAfController.State.UNFOCUSED) {
            clear();
            e.powerUpdate();
        }
        if (run!=null && current(opened)) {
            freeze();
            run.run();
        }
    }

    private void freeze() {
        snapshot=focus.selection()==null ? null : e.burstOutput ? focus.snapshot(opened.af.canSetDistance) : focus.tracking();
    }

    static void beginBurst(CameraEngine e) {
        e.power.snapshot=null;
        e.power.shotOptions=null;
        e.power.burstJob=null;
    }

    static void resolve(CameraEngine e,BurstArm shot,boolean cancel) {
        e.worker.post(()->{
            if (e.power.burstArm!=shot || !e.n7CapturePending) return;
            if (cancel) e.power.waiting=null;
            e.resolveBurst(cancel);
            if (cancel) trimBurstReader(e);
            if (cancel && android.util.Log.isLoggable("Phase10",android.util.Log.DEBUG))
                android.util.Log.d("Phase10","burst retired busy="+e.busy+" pending="+e.n7CapturePending+
                        " image="+(e.pendingImage!=null)+" lease="+e.power.leases.inUse(e.reader)+
                        " transaction="+(e.power.shot!=null));
        });
    }

    // The burst reader does not feed the repeating preview. Its free slots can
    // be returned once the spool is complete or the sequence has been aborted.
    static void trimBurstReader(CameraEngine e) {
        if (e.reader==null || !e.burstOutput) return;
        try { e.reader.discardFreeBuffers(); }
        catch (IllegalStateException closed) { /* Reader already retired. */ }
    }

    // Called at the existing image/result join, after every Image has been closed.
    static boolean deferBurst(CameraEngine e) {
        BurstArm shot=e.power.burstArm;
        if (shot==null) return false;
        e.worker.removeCallbacks(e.captureTimeout);
        return !shot.claimFusion(android.os.SystemClock.elapsedRealtime());
    }

    static boolean beforeShot(CameraEngine e,Runnable run) {
        CameraPower p=e.power;
        if (e.busy || e.requestedOpen!=e.currentOpen) {
            if (e.n7CapturePending) e.powerFailN7("相机忙或会话已更换");
            return true;
        }
        // A timed-out scan may still own a slot after busy has been cleared.
        if (p.leases.inUse(e.reader)) {
            String why="正在释放上一张 RAW，请稍后再试";
            if (e.n7CapturePending) e.powerFailN7(why);
            e.powerStatus(why,e.ready);
            return true;
        }
        // A preview readback for the same Nano shutter re-enters captureAfterFocus.
        if (e.n7CapturePending && p.shotOptions!=null) return false;
        p.shotOptions=p.options;
        p.shotPolicy=e.n7CapturePending && e.n7Diagnostics!=null
                ? e.n7Diagnostics.policy : Processing.policy(e.context);
        p.shotClipping=p.clipping;
        if (p.focus.selection()==null) { p.snapshot=null; return false; }
        if (!p.current(p.opened)) {
            if (e.n7CapturePending) e.powerFailN7("对焦会话已更换，请重试");
            return true;
        }
        if (e.n7CapturePending && p.focus.selection().continuous()) {
            p.snapshot=p.focus.tracking();
            return false;
        }
        if (RawRing.dispatching(e) && p.focus.selection().continuous() && !p.external &&
                !e.burstOutput && !e.n7CapturePending && p.options!=null && !CameraAdvice.active(p.options)) {
            p.snapshot=p.focus.tracking();
            return false;
        }
        if (p.focus.state()==PointAfController.State.SEARCHING) {
            p.waiting=e.shotAfterFocus=run;
            p.arm(p.focus.selection());
            return true;
        }
        p.freeze();
        return false;
    }

    static void preview(CameraEngine e,CaptureRequest.Builder b) {
        PreviewPolicy.apply(e,b);
        if (b==e.repeating) RawRing.refresh(e);
        CameraPower p=e.power;
        if (b!=e.repeating || !p.current(p.opened)) return;
        if (p.focus.selection()!=null) p.opened.af.preview(b,p.focus.selection());
        else p.defaultArea(b);
    }

    private static boolean nativeAreaAvailable(CameraEngine.Lens lens) {
        Integer count=lens.sensor(CameraCharacteristics.CONTROL_MAX_REGIONS_AF);
        int[] modes=lens.sensor(CameraCharacteristics.CONTROL_AF_AVAILABLE_MODES);
        if (count!=null && count>0 && modes!=null) for (int mode:modes)
            if (mode==CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE ||
                    mode==CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_VIDEO) return true;
        return false;
    }

    // NDK sessions carry their own revision instead of a Camera2 request tag.
    static int[] nativeArea(CameraEngine e) {
        CameraPower p=e.power;
        Opened o=p.opened;
        if (!p.current(o) || !o.areaSupported || e.focusHold!=null || o.stream==null) return null;
        Rect crop=e.focusCrop;
        if (crop==null || crop.isEmpty()) crop=o.lens.sensor(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE);
        Size size=o.stream.preview==null ? o.stream.raw : o.stream.preview;
        if (crop==null || crop.isEmpty() || size==null) return null;
        float aspect=(float)size.getWidth()/size.getHeight();
        PowerPanel.Target t=p.target;
        PointAfController.Region r=t==null ?
                p.area.initial(crop.left,crop.top,crop.right,crop.bottom,aspect) :
                PointAfController.Region.fromTap(crop.left,crop.top,crop.right,crop.bottom,t.x,t.y,aspect,t.area.fraction);
        return r==null ? null : new int[]{r.left,r.top,r.left+r.size,r.top+r.size,1000};
    }

    static void nativeFrame(CameraEngine e,int state,int lensState,int mode) {
        CameraPower p=e.power;
        Opened o=p.opened;
        if (!p.current(o)) return;
        if (!o.previewSeen) {
            o.previewSeen=true;
            if (p.ui!=null) e.main.post(p.ui::physicalChanged);
        }
        if (!o.areaSupported || e.focusHold!=null || mode!=CaptureResult.CONTROL_AF_MODE_CONTINUOUS_PICTURE &&
                mode!=CaptureResult.CONTROL_AF_MODE_CONTINUOUS_VIDEO) return;
        boolean focused=state==CaptureResult.CONTROL_AF_STATE_PASSIVE_FOCUSED &&
                lensState==CaptureResult.LENS_STATE_STATIONARY;
        PointAfController.State next=focused ? PointAfController.State.FOCUSED :
                state==CaptureResult.CONTROL_AF_STATE_PASSIVE_UNFOCUSED ? PointAfController.State.UNFOCUSED :
                PointAfController.State.SEARCHING;
        PowerPanel.Target point=p.target;
        if (point!=null && next!=p.nativeState) point.show(next,true);
        p.nativeState=next;
        Object token=p.shutterArm;
        PowerPanel panel=p.ui;
        if (token!=null && panel!=null && !Boolean.valueOf(focused).equals(p.armFocused)) {
            p.armFocused=focused;
            e.main.post(()->panel.shutter.confirm(token,point,focused));
        }
    }

    private void defaultArea(CaptureRequest.Builder b) {
        Opened o=opened;
        if (!current(o) || o.af==null || o.af.mode==PointAfController.Mode.OFF ||
                e.focusHold!=null || o.stream==null || o.stream.preview==null) return;
        Rect r=e.focusCrop;
        if (r==null || r.isEmpty()) r=o.lens.characteristics.get(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE);
        Size size=o.stream.preview;
        if (r!=null && !r.isEmpty()) o.af.area(b,area.initial(r.left,r.top,r.right,r.bottom,
                (float)size.getWidth()/size.getHeight()));
    }

    static void still(CameraEngine e,CaptureRequest.Builder b) {
        CameraPower p=e.power;
        PreviewPolicy.capture(e,b);
        PointAfController.Capture locked=p.snapshot;
        if (locked==null) { p.defaultArea(b); return; }
        if (!p.current(p.opened) || locked.selection.owner!=e.session ||
                locked.selection.generation!=e.generation || locked.selection!=p.focus.selection())
            throw new IllegalStateException("对焦目标已失效，请重试");
        p.opened.af.still(b,locked);
    }

    private void clear() {
        if (timeout!=null) e.worker.removeCallbacks(timeout);
        timeout=null;
        // Manual focus/reset hands a queued shot back to runShotAfterFocus.
        // closeWorker and fallbackNdkToJava explicitly discard that queue.
        waiting=null;
        PointAfController.Selection old=focus.selection();
        if (old!=null && old.owner==e.session && e.repeating!=null) {
            CaptureRequest.Builder b=e.repeating;
            try {
                if (!old.continuous() && current(opened)) {
                    b.set(CaptureRequest.CONTROL_AF_TRIGGER,CaptureRequest.CONTROL_AF_TRIGGER_CANCEL);
                    e.session.capture(b.build(),e.previewCallback,e.worker);
                }
            } catch (Exception ignored) { /* closing or disconnected */ }
            finally {
                b.setTag(null);
                if (!old.continuous()) b.set(CaptureRequest.CONTROL_AF_TRIGGER,CaptureRequest.CONTROL_AF_TRIGGER_IDLE);
            }
        }
        focus.clear();
        target=null;
        nativeState=null;
        snapshot=null;
    }

    static void reset(CameraEngine e) { e.power.clear(); }

    void resetTarget(PowerPanel.Target tapped) {
        e.worker.post(()->{
            if (current(tapped.owner) && !e.busy && waiting==null && !e.n7CapturePending &&
                    (target==null || target==tapped)) {
                clear();
                e.powerUpdate();
                e.main.post(tapped::clearIfCurrent);
            }
        });
    }

    static void retire(CameraEngine e) {
        CameraPower p=e.power;
        p.appliedNs=0;
        p.shutterArm=null;
        RawRing.retire(e);
        p.opened=null;
        if (p.calibration!=null) p.calibration.retire();
        RawTransaction.cancel(e);
        if (e.reader!=null) p.leases.retire(e.reader,e.reader::close);
    }

    static void shutdown(CameraEngine e,HandlerThread thread) {
        CameraPower p=e.power;
        p.leases.shutdown(()->{
            if (p.scanner!=null) p.scanner.shutdown();
            thread.quitSafely();
        });
    }
}
