package com.prismraw.camera;

import android.graphics.Bitmap;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CaptureRequest;
import android.hardware.camera2.CaptureResult;
import android.os.SystemClock;
import android.util.Log;
import android.util.Range;
import android.util.Rational;
import android.view.PixelCopy;
import java.lang.ref.WeakReference;
import static com.prismraw.camera.ExposurePriority.*;

/** Meter the displayed stream without interleaving unlocked frames into the preview. */
final class LiveExposure {
    static final String TRUE_EXPOSURE="trueExposure";
    private volatile boolean trueExposure=false;
    private final int[] pixels=new int[64*48];
    private Bitmap sample;
    private long next;
    private boolean copying;
    private double reference=112;
    private volatile double neutral;
    private volatile double aeProduct;
    private volatile double savedEv;
    private double assist=1;
    private int settled;
    private volatile double shownGain=1;
    private Preview preview;
    private WeakReference<CaptureRequest.Builder> builder;
    private Long originalFrame;
    private Integer originalBoost;
    private boolean frameSet, boostSet, pendingLock;
    private final AutoBoost autoBoost=new AutoBoost();
    private SmoothExposure.BoostCheck boostCheck=new SmoothExposure.BoostCheck();
    private long nextTrace;
    private int referenceVersion;

    // The UI uses this snapshot for lock changes, including while a prior
    // compensated preview frame is still in flight.
    static double jpegBoostEv(CameraEngine e,int actualIso,long actualNs) {
        if (e==null || e.manual || e.power.live.trueExposure || flash(e) || actualIso<=0 || actualNs<=0) return 0;
        double ae=e.power.live.aeProduct;
        if (ae<=0) return 0;
        double ratio=ae/(actualIso*(double)actualNs);
        if (!Double.isFinite(ratio) || ratio<=1.05) return 0;
        return Math.min(3.5,Math.log(ratio)/Math.log(2));
    }

    static int reopen(CameraEngine e) {
        LiveExposure live=e.power.live;
        live.neutral=live.aeProduct=0;
        live.assist=live.shownGain=1;
        live.preview=null;
        live.builder=null;
        live.frameSet=live.boostSet=live.pendingLock=false;
        live.autoBoost.reset();
        live.boostCheck=new SmoothExposure.BoostCheck();
        live.referenceVersion++;
        live.nextTrace=0;
        live.settled=0;
        live.meterEv=0;
        live.reference=112;
        if (!locked(e)) live.savedEv=0;
        Range<Integer> range=e.lens.sensor(CameraCharacteristics.CONTROL_AE_COMPENSATION_RANGE);
        double step=stops(e,1);
        return range==null || step<=0 ? 0 : range.clamp((int)Math.round(live.savedEv/step));
    }

    static boolean needsLock(MainActivity a) {
        return "ISO".equals(a.parameter) && (a.exposureLocks&ISO)==0 ||
                "TIME".equals(a.parameter) && (a.exposureLocks&SHUTTER)==0;
    }

    static AutoExposure manualTarget(CameraEngine e) {
        return e.manual ? new AutoExposure(e.exposure,e.iso) : null;
    }

    // Sample the last system-AE image before submitting the first manual pair.
    // Its brightness already includes compensation and the ISP tone curve.
    static void begin(CameraEngine e,int locks) {
        if (e.exposureLocks==locks) return;
        LiveExposure live=e.power.live;
        int version=++live.referenceVersion;
        if (e.exposureLocks!=AUTO || locks!=ISO && locks!=SHUTTER) return;
        captureReference(e,locks,version);
    }

    private static void captureReference(CameraEngine e,int locks,int version) {
        LiveExposure live=e.power.live;
        live.reference=112;
        if (e.previewSurface==null || !e.previewSurface.isValid()) return;
        int generation=e.generation;
        double ev=live.meterEv;
        Bitmap prior=Bitmap.createBitmap(64,48,Bitmap.Config.ARGB_8888);
        try {
            PixelCopy.request(e.previewSurface,prior,status->{
                if (status==PixelCopy.SUCCESS && generation==e.generation && version==live.referenceVersion &&
                        !flash(e) && e.exposureLocks==locks) {
                    prior.getPixels(live.pixels,0,64,0,0,64,48);
                    live.reference=Math.max(5,Math.min(180,brightness(live.pixels)/Math.pow(2,ev/2.2)));
                }
                prior.recycle();
            },e.worker);
        } catch (IllegalArgumentException invalidSurface) { prior.recycle(); }
    }

    static boolean fixed(MainActivity a) {
        if (a.engine==null || a.lens==null || a.engine.power.external) return true;
        Range<Integer> range=a.lens.sensor(CameraCharacteristics.CONTROL_AE_COMPENSATION_RANGE);
        return !automatic(a.exposureLocks,locked(a.engine)) || range==null || range.getUpper()<=range.getLower();
    }

    static String indicator(MainActivity a) {
        double ratio=a.engine==null || a.engine.power.external ? 1 : a.engine.power.live.shownGain;
        String gain=ratio<.9 ? " · 限时取景" : ratio>1.1 ?
                String.format(java.util.Locale.US," · 取景 ×%.1f",ratio) : "";
        if (a.engine!=null && locked(a.engine))
            return ((a.exposureLocks&SHUTTER)!=0 ? "    M · ISO 锁定" : "    A · ISO 锁定")+gain;
        switch (a.exposureLocks) {
            case ISO: return "    ISO"+gain;
            case SHUTTER: return "    S"+gain;
            case MANUAL: return "    M"+gain;
            default: return "    A"+gain;
        }
    }

    static void changed(MainActivity a) {
        a.exposureLocks|="ISO".equals(a.parameter) ? ISO : SHUTTER;
        submit(a,true);
    }

    static boolean trueExposure(CameraEngine e) {
        return e==null || e.power.live.trueExposure;
    }

    static void load(MainActivity a,android.content.SharedPreferences prefs) {
        CameraEngine e=a.engine;
        if (e==null) return;
        LiveExposure live=e.power.live;
        boolean next=prefs.getBoolean(TRUE_EXPOSURE,false);
        boolean changed=live.trueExposure!=next;
        live.trueExposure=next;
        if (!changed) return;
        e.worker.post(()->{
            live.autoBoost.reset();
            live.boostCheck=new SmoothExposure.BoostCheck();
            if (!next && e.manual && e.exposureLocks==AUTO && !locked(e)) {
                e.manual=false;
                live.neutral=live.aeProduct=0;
                live.assist=live.shownGain=1;
            }
            if (!e.power.current(e.power.opened)) return;
            e.powerUpdate();
        });
    }

    private static boolean locked(CameraEngine e) {
        return e.power.options!=null && e.power.options.forceBaseIso && !e.power.external;
    }

    private static boolean flash(CameraEngine e) {
        return e.power.external || e.power.flashPinned || e.power.flash!=null;
    }

    private double meterEv;
    // Start A with system AE. Compare its total gain to the sensor-only still.
    void frame(CameraEngine e,CaptureResult result,boolean opened) {
        if (!e.lens.manual() || flash(e) || e.power.calibration!=null) return;
        pendingLock=(opened || pendingLock) && locked(e);
        Integer gain=result.get(CaptureResult.SENSOR_SENSITIVITY);
        Long time=result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
        if (gain==null || gain<=0 || time==null || time<=0) return;
        CaptureRequest request=result.getRequest();
        Integer applied=e.manual ? null : result.get(CaptureResult.CONTROL_AE_EXPOSURE_COMPENSATION);
        if (!SmoothExposure.current(e.manual,e.ev,
                request==null ? null : request.get(CaptureRequest.CONTROL_AE_MODE),
                result.get(CaptureResult.CONTROL_AE_MODE),
                e.manual || request==null ? null : request.get(CaptureRequest.CONTROL_AE_EXPOSURE_COMPENSATION),
                applied)) {
            autoBoost.reset();
            settled=0;
            return;
        }
        Integer boost=result.get(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST);
        int isp=boost==null || boost<=0 ? 100 : boost;
        double product=neutral(gain,time,isp,0);
        if (!e.manual) {
            aeProduct=product;
            meterEv=stops(e,applied==null ? e.ev : applied);
            neutral=product/Math.pow(2,meterEv);
            Range<Integer> gains=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
            Range<Long> times=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE);
            AutoExposure still=AutoExposure.fromMeter(time,gain,
                    trueExposure ? e.lens.maxShutter() : e.lens.autoShutterLimitNs(),
                    times.getLower(),times.getUpper(),gains.getLower(),gains.getUpper());
            shownGain=product/(still.iso*(double)still.shutterNs);
            assist=Math.max(1,shownGain);
            // AE_ON owns post-RAW gain on some HALs. Use the existing live
            // meter with both axes free: manual sensor requests, no user lock.
            boolean eligible=trueExposure && idle(e) && e.exposureLocks==AUTO && !locked(e) && !e.jpegMode &&
                    !e.burstOutput && !e.instantStyle && !PreviewPolicy.smooth(e) &&
                    e.activeStream!=null && !e.activeStream.rawViewfinder() &&
                    request!=null && Integer.valueOf(CaptureRequest.CONTROL_AE_MODE_ON)
                            .equals(request.get(CaptureRequest.CONTROL_AE_MODE));
            if (autoBoost.observe(eligible,request==null ? null :
                    request.get(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST),boost)) {
                captureReference(e,AUTO,++referenceVersion);
                assist=1;
                e.manual=true;
                adjust(e,meterEv);
                if (Log.isLoggable("JCamExposure",Log.DEBUG))
                    Log.d("JCamExposure","AE_ON returned boost="+isp+" for 100, switching to software AE");
                e.powerUpdate();
                return;
            }
        } else {
            autoBoost.reset();
            // Don't divide a queued frame from the previous setting by the new still target.
            boolean matches=preview==null || preview.matches(gain,time,isp);
            if (matches)
                shownGain=product/(e.iso*(double)e.exposure);
            if (preview!=null && preview.frameNs!=0 && preview.boost>100 && idle(e) &&
                    boostCheck.observe(preview,gain,time,isp,matches || requested(request,preview))) {
                if (Log.isLoggable("Phase10",Log.DEBUG))
                    Log.d("Phase10","preview boost ignored, retrying with sensor ISO");
                e.powerUpdate();
                return;
            }
            if (active(e)) sample(e,gain,time,isp);
        }
        if (!pendingLock || !idle(e)) return;
        pendingLock=false;
        if (e.jpegMode || e.power.opened.session==null) return;
        DualIsoStore store=DualIsoCalibration.store(e);
        if (store==null || store.ceiling<store.minimum) return;
        int locks=e.exposureLocks|ISO;
        double ev=stops(e,e.ev);
        // A new physical lens may be selected while a reduced preview is running.
        double meter=neutral>0 ? neutral : neutral(e.iso,e.exposure,100,ev);
        AutoExposure seed=solve(e.lens,locks,e.iso,e.exposure,store.target(),meter,ev);
        begin(e,locks);
        e.exposureLocks=locks;
        e.manual=true;
        e.iso=seed.iso;
        e.exposure=seed.shutterNs;
        e.powerUpdate();
    }

    private static boolean requested(CaptureRequest request,Preview p) {
        return request!=null && Integer.valueOf(p.boost).equals(request.get(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST)) &&
                Integer.valueOf(p.iso).equals(request.get(CaptureRequest.SENSOR_SENSITIVITY)) &&
                Long.valueOf(p.time).equals(request.get(CaptureRequest.SENSOR_EXPOSURE_TIME));
    }

    static void reset(MainActivity a) {
        a.requestedIso=a.currentIso;
        a.requestedTime=a.currentTime;
        submit(a,true);
    }

    static void submit(MainActivity a,boolean seedFromMeter) {
        int locks=a.exposureLocks;
        double ev=stops(a.engine,a.evIndex);
        double meter=a.engine.power.live.neutral;
        if (meter<=0) meter=neutral(a.currentIso,a.currentTime,100,ev);
        DualIsoStore store=locked(a.engine) ? DualIsoCalibration.store(a.engine) : null;
        if (store!=null && store.ceiling>=store.minimum && a.lens==a.engine.power.opened.lens && a.lens.manual()) {
            // Keep the user's independent locks and ISO intact for switching the override off.
            AutoExposure seed=solve(a.lens,locks,a.requestedIso,a.requestedTime,store.target(),
                    meter,ev);
            a.engine.manualExposure(locks|ISO,seed.iso,seed.shutterNs);
        } else {
            if (seedFromMeter && (locks==ISO || locks==SHUTTER)) {
                AutoExposure seed=solve(a.lens,locks,a.requestedIso,a.requestedTime,0,
                        meter,ev);
                a.requestedIso=seed.iso;
                a.requestedTime=seed.shutterNs;
            }
            a.engine.manualExposure(locks,a.requestedIso,a.requestedTime);
        }
        a.autoButton.setText(locks==AUTO ? "自动" : "恢复自动");
        PowerPanel.refresh(a);
    }

    private static AutoExposure solve(CameraEngine.Lens lens,int locks,int iso,long time,int target,
                                      double metered,double ev) {
        Range<Long> times=lens.sensor(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE);
        Range<Integer> gains=lens.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        return ExposurePriority.solve(locks,iso,time,target,metered,ev,
                times.getLower(),lens.maxShutter(),gains.getLower(),gains.getUpper());
    }

    private static double stops(CameraEngine e,int steps) {
        Rational step=e.lens.sensor(CameraCharacteristics.CONTROL_AE_COMPENSATION_STEP);
        return step!=null && step.isFinite() ? steps*step.doubleValue() : 0;
    }

    private static boolean idle(CameraEngine e) {
        return e.ready && !e.busy && !e.n7CapturePending && !flash(e) && e.shotAfterFocus==null &&
                e.power.calibration==null && e.power.shot==null;
    }

    private static boolean active(CameraEngine e) {
        return e.manual && automatic(e.exposureLocks,locked(e)) && idle(e);
    }

    // Worker only. Shift immediately on EV input, including before the next sensor frame.
    static void compensate(CameraEngine e,int ev) {
        LiveExposure live=e.power.live;
        live.savedEv=stops(e,ev);
        if (active(e)) {
            if (live.neutral<=0) live.neutral=neutral(e.iso,e.exposure,100,stops(e,e.ev));
            live.adjust(e,live.savedEv);
        }
    }

    private void adjust(CameraEngine e,double ev) {
        if (e.exposureLocks==AUTO) meterEv=ev;
        AutoExposure next=solve(e.lens,e.exposureLocks,e.iso,e.exposure,locked(e) ? e.iso : 0,
                neutral,ev);
        e.iso=next.iso;
        e.exposure=next.shutterNs;
    }

    static void observe(CameraEngine e,int iso,long time) {
        if (e.manual && !e.power.external)
            e.power.live.shownGain=neutral(iso,time,100,0)/(e.iso*(double)e.exposure);
        if (active(e)) e.power.live.sample(e,iso,time,100);
    }

    // Called only for the repeating builder, including AF triggers. Never
    // copy these viewfinder settings into a still, RAW probe or flash scan.
    static void preview(CameraEngine e,CaptureRequest.Builder b) {
        if (b!=e.repeating || !e.lens.manual()) return;
        LiveExposure live=e.power.live;
        if (live.builder==null || live.builder.get()!=b) {
            live.builder=new WeakReference<>(b);
            live.preview=null;
            live.frameSet=live.boostSet=false;
        }
        // PreviewPolicy negotiates FPS independently of exposure control.
        Preview p=e.manual && !flash(e) && e.power.calibration==null ? plan(e,true) : null;
        live.applyOptional(e,b,p);
        if (!e.manual && live.preview!=null && live.preview.frameNs!=0) {
            b.set(CaptureRequest.SENSOR_EXPOSURE_TIME,null);
            b.set(CaptureRequest.SENSOR_SENSITIVITY,null);
        }
        live.preview=p;
        live.settled=0;
        if (p==null) return;
        b.set(CaptureRequest.SENSOR_EXPOSURE_TIME,p.time);
        b.set(CaptureRequest.SENSOR_SENSITIVITY,p.iso);
        live.shownGain=neutral(p.iso,p.time,p.boost,0)/(e.iso*(double)e.exposure);
        if (p.frameNs!=0 && Log.isLoggable("Phase10",Log.DEBUG) && SystemClock.elapsedRealtime()>=live.nextTrace) {
            live.nextTrace=SystemClock.elapsedRealtime()+2000;
            Log.d("Phase10","smooth locks="+e.exposureLocks+" still="+e.iso+"/"+e.exposure+
                    " preview="+p.iso+"/"+p.time+" boost="+p.boost+" frameNs="+(live.frameSet ? p.frameNs : 0));
        }
    }

    // The builder survives control changes. Restore the exact template values
    // (including an absent key) when leaving the corresponding override.
    private void applyOptional(CameraEngine e,CaptureRequest.Builder b,Preview p) {
        boolean unity=trueExposure && !flash(e) && e.power.calibration==null && boostCeiling(e.lens.characteristics,false)>100;
        if (p!=null && p.boost!=100) {
            if (!boostSet) originalBoost=b.get(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST);
            b.set(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST,p.boost);
            boostSet=true;
        } else if (unity) {
            if (!boostSet) originalBoost=b.get(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST);
            b.set(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST,100);
            boostSet=true;
        } else if (boostSet) {
            b.set(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST,originalBoost);
            boostSet=false;
        }
        if (p!=null && p.frameNs!=0 && canSetFrame(e.lens,p.frameNs)) {
            if (!frameSet) originalFrame=b.get(CaptureRequest.SENSOR_FRAME_DURATION);
            b.set(CaptureRequest.SENSOR_FRAME_DURATION,p.frameNs);
            frameSet=true;
        } else if (frameSet) {
            b.set(CaptureRequest.SENSOR_FRAME_DURATION,originalFrame);
            frameSet=false;
        }
    }

    private static boolean canSetFrame(CameraEngine.Lens lens,long frameNs) {
        try {
            CameraCharacteristics owner=lens.ownerCharacteristics;
            return frameSupported(lens.characteristics,frameNs) &&
                    (owner==null || owner==lens.characteristics || frameSupported(owner,frameNs));
        } catch (RuntimeException unavailable) { return false; }
    }

    private static boolean frameSupported(CameraCharacteristics c,long frameNs) {
        if (c==null) return false;
        Long max=c.get(CameraCharacteristics.SENSOR_INFO_MAX_FRAME_DURATION);
        return max!=null && max>=frameNs && c.getAvailableCaptureRequestKeys().contains(CaptureRequest.SENSOR_FRAME_DURATION);
    }

    private static int boostCeiling(CameraCharacteristics c,boolean requireReadback) {
        if (c==null) return 100;
        try {
            Range<Integer> range=c.get(CameraCharacteristics.CONTROL_POST_RAW_SENSITIVITY_BOOST_RANGE);
            if (range==null || !range.contains(100) || range.getUpper()<=100 ||
                    !c.getAvailableCaptureRequestKeys().contains(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST) ||
                    requireReadback && !c.getAvailableCaptureResultKeys().contains(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST))
                return 100;
            return range.getUpper();
        } catch (RuntimeException unavailable) { return 100; }
    }

    static Preview plan(CameraEngine e,boolean camera2) {
        Range<Long> times=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE);
        Range<Integer> gains=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        boolean smooth=camera2 && PreviewPolicy.smooth(e) && (e.activeStream==null || !e.activeStream.rawViewfinder());
        int maxBoost=camera2 && (smooth || !e.power.live.trueExposure) ? boostCeiling(e.lens.characteristics,smooth) : 100;
        // Freeze the A-to-M scale. Re-metering in M would undo manual changes
        // or a change of scene. A fixed-ISO meter already uses the still pair.
        // A sparse RAW request must have the same brightness as adjacent finder frames.
        double aid=e.exposureLocks==MANUAL && !locked(e) && !(camera2 && PreviewPolicy.ringMode(e))
                ? e.power.live.assist : 1;
        if (smooth) {
            CameraCharacteristics owner=e.lens.ownerCharacteristics;
            if (e.power.live.boostCheck.disabled) maxBoost=100;
            else if (maxBoost>100 && owner!=null && owner!=e.lens.characteristics)
                maxBoost=Math.min(maxBoost,boostCeiling(owner,true));
            return SmoothExposure.plan(e.iso,e.exposure,aid,times.getLower(),gains.getUpper(),maxBoost,
                    (e.exposureLocks&ISO)!=0 || locked(e),PreviewPolicy.fps(e));
        }
        if (e.power.live.trueExposure && camera2 && !e.burstOutput && !e.jpegMode && !e.instantStyle &&
                (e.exposureLocks==AUTO || e.exposureLocks==ISO && locked(e)))
            return autoPreview(e.iso,e.exposure,times.getLower(),gains.getUpper());
        return new Preview(e.iso,e.exposure,aid,times.getLower(),gains.getUpper(),maxBoost);
    }

    private void sample(CameraEngine e,int iso,long time,int boost) {
        long now=SystemClock.elapsedRealtime();
        Preview submitted=preview;
        Preview p=submitted!=null ? submitted : plan(e,false);
        // The surface can still show the preceding frame when metadata arrives.
        // Long settings often differ only in ISP gain.
        if (!p.matches(iso,time,boost)) {
            settled=0;
            return;
        }
        if (++settled<3 || copying || now<next ||
                e.previewSurface==null || !e.previewSurface.isValid()) return;
        next=now+160;
        int generation=e.generation,locks=e.exposureLocks,gain=e.iso,ev=e.ev;
        long shutter=e.exposure;
        if (sample==null) sample=Bitmap.createBitmap(64,48,Bitmap.Config.ARGB_8888);
        copying=true;
        try {
            PixelCopy.request(e.previewSurface,sample,status->{
                copying=false;
                if (status!=PixelCopy.SUCCESS || !active(e) || generation!=e.generation ||
                        submitted!=preview || settled<3 ||
                        locks!=e.exposureLocks || gain!=e.iso || shutter!=e.exposure || ev!=e.ev) return;
                sample.getPixels(pixels,0,64,0,0,64,48);
                double offset=stops(e,ev);
                double ratio=neutral(iso,time,boost,0)/(gain*(double)shutter);
                double delta=p.frameNs==0 ?
                        correction(pixels,reference,offset+Math.log(ratio)/Math.log(2),e.power.options.mode) :
                        correction(pixels,reference,offset,e.power.options.mode,ratio);
                // At the handheld ISO ceiling use the settled AE-off brightness
                // for M, accounting for different ISP tone curves in A and M.
                if (locks==ISO && ev==0 && assist>1.1 && Math.abs(delta)<.15 &&
                        gain==e.lens.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE).getUpper())
                    assist=Math.max(1,shutter/(double)e.lens.autoShutterLimitNs());
                if (delta==0) return;
                neutral=neutral(gain,shutter,100,offset-delta);
                adjust(e,offset);
                if (gain!=e.iso || shutter!=e.exposure) e.powerUpdate();
            },e.worker);
        } catch (IllegalArgumentException invalidSurface) { copying=false; }
    }
}
