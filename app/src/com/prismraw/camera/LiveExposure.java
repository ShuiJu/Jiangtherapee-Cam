package com.prismraw.camera;

import android.graphics.Bitmap;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CaptureRequest;
import android.hardware.camera2.CaptureResult;
import android.os.SystemClock;
import android.util.Range;
import android.util.Rational;
import android.view.PixelCopy;
import static com.prismraw.camera.ExposurePriority.*;

/** Meter the displayed stream without interleaving unlocked frames into the preview. */
final class LiveExposure {
    private final int[] pixels=new int[64*48];
    private Bitmap sample;
    private long next;
    private boolean copying;
    private double reference=112;
    private volatile double neutral;
    private volatile double savedEv;
    private double assist=1;
    private int settled;
    private volatile double shownGain=1;
    private Preview preview;

    // The UI uses this snapshot for lock changes, including while a prior
    // compensated preview frame is still in flight.
    static int reopen(CameraEngine e) {
        LiveExposure live=e.power.live;
        live.neutral=0;
        live.assist=live.shownGain=1;
        live.preview=null;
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
        if (e.exposureLocks!=AUTO || locks!=ISO && locks!=SHUTTER) return;
        LiveExposure live=e.power.live;
        live.reference=112;
        if (e.previewSurface==null || !e.previewSurface.isValid()) return;
        int generation=e.generation;
        double ev=live.meterEv;
        Bitmap prior=Bitmap.createBitmap(64,48,Bitmap.Config.ARGB_8888);
        try {
            PixelCopy.request(e.previewSurface,prior,status->{
                if (status==PixelCopy.SUCCESS && generation==e.generation) {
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

    private static boolean locked(CameraEngine e) {
        return e.power.options!=null && e.power.options.forceBaseIso && !e.power.external;
    }

    private double meterEv;
    // A is metered with system AE, but the HUD and DNG use the handheld still
    // pair. Measure their ratio before switching AE off, including ISP gain.
    void frame(CameraEngine e,CaptureResult result,boolean opened) {
        if (!e.lens.manual() || e.power.external) return;
        Integer gain=result.get(CaptureResult.SENSOR_SENSITIVITY);
        Long time=result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
        if (gain==null || gain<=0 || time==null || time<=0) return;
        Integer boost=result.get(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST);
        int isp=boost==null ? 100 : boost;
        double product=neutral(gain,time,isp,0);
        if (!e.manual && !Integer.valueOf(0).equals(result.get(CaptureResult.CONTROL_AE_MODE))) {
            Integer applied=result.get(CaptureResult.CONTROL_AE_EXPOSURE_COMPENSATION);
            meterEv=stops(e,applied==null ? 0 : applied);
            neutral=product/Math.pow(2,meterEv);
            Range<Integer> gains=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
            Range<Long> times=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE);
            AutoExposure still=AutoExposure.fromMeter(time,gain,e.lens.autoShutterLimitNs(),
                    times.getLower(),times.getUpper(),gains.getLower(),gains.getUpper());
            shownGain=product/(still.iso*(double)still.shutterNs);
            assist=Math.max(1,shownGain);
        } else if (e.manual) {
            // Don't divide a queued frame from the previous setting by the new still target.
            if (preview==null || preview.matches(gain,time,isp))
                shownGain=product/(e.iso*(double)e.exposure);
            if (active(e)) sample(e,gain,time,isp);
        }
        if (!opened || !locked(e) || e.jpegMode || e.power.opened.session==null) return;
        DualIsoStore store=DualIsoCalibration.store(e);
        if (store==null || store.ceiling<store.minimum) return;
        int locks=e.exposureLocks|ISO;
        AutoExposure seed=solve(e.lens,locks,gain,e.exposure,store.target(),
                neutral>0 ? neutral : product,stops(e,e.ev));
        begin(e,locks);
        e.exposureLocks=locks;
        e.manual=true;
        e.iso=seed.iso;
        e.exposure=seed.shutterNs;
        e.powerUpdate();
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

    private static boolean active(CameraEngine e) {
        return e.ready && e.manual && !e.power.external && (e.exposureLocks==ISO || e.exposureLocks==SHUTTER) &&
                automatic(e.exposureLocks,locked(e)) &&
                !e.busy && !e.n7CapturePending && e.power.flash==null && e.shotAfterFocus==null;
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
        if (b!=e.repeating || e.power.external || !e.lens.manual()) return;
        LiveExposure live=e.power.live;
        if (!e.manual) {
            if (live.preview!=null && live.preview.boost!=100)
                b.set(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST,100);
            live.preview=null;
            return;
        }
        Preview p=plan(e,true);
        b.set(CaptureRequest.SENSOR_EXPOSURE_TIME,p.time);
        b.set(CaptureRequest.SENSOR_SENSITIVITY,p.iso);
        if (p.boost!=100 || live.preview!=null && live.preview.boost!=100)
            b.set(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST,p.boost);
        live.settled=0;
        live.preview=p;
        live.shownGain=neutral(p.iso,p.time,p.boost,0)/(e.iso*(double)e.exposure);
    }

    static Preview plan(CameraEngine e,boolean camera2) {
        Range<Long> times=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE);
        Range<Integer> gains=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        Range<Integer> boost=camera2 ? e.lens.sensor(CameraCharacteristics.CONTROL_POST_RAW_SENSITIVITY_BOOST_RANGE) : null;
        int maxBoost=boost!=null && boost.contains(100) && boost.getUpper()>100 &&
                e.lens.characteristics.getAvailableCaptureRequestKeys().contains(CaptureRequest.CONTROL_POST_RAW_SENSITIVITY_BOOST)
                ? boost.getUpper() : 100;
        // Freeze the A-to-M scale. Re-metering in M would undo manual changes
        // or a change of scene. A fixed-ISO meter already uses the still pair.
        double aid=e.exposureLocks==MANUAL && !locked(e) ? e.power.live.assist : 1;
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
                double delta=correction(pixels,reference,offset+Math.log(ratio)/Math.log(2),e.power.options.mode);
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
