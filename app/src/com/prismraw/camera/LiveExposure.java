package com.prismraw.camera;

import android.graphics.Bitmap;
import android.hardware.camera2.CameraCharacteristics;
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

    // Sample the last system-AE image before submitting the first manual pair.
    // Its brightness already includes compensation and the ISP tone curve.
    static void begin(CameraEngine e,int locks) {
        if (e.exposureLocks!=AUTO || locks!=ISO && locks!=SHUTTER) return;
        LiveExposure live=e.power.live;
        live.reference=112;
        if (e.previewSurface==null || !e.previewSurface.isValid()) return;
        int generation=e.generation;
        double ev=stops(e,e.ev);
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
        return !automatic(a.exposureLocks,a.engine!=null && a.engine.power.options!=null &&
                a.engine.power.options.forceBaseIso);
    }

    static String indicator(MainActivity a) {
        switch (a.exposureLocks) {
            case ISO: return "    ISO";
            case SHUTTER: return fixed(a) ? "    S · 原生" : "    S";
            case MANUAL: return "    M";
            default: return "    A";
        }
    }

    static void changed(MainActivity a) {
        a.exposureLocks|="ISO".equals(a.parameter) ? ISO : SHUTTER;
        submit(a,true);
    }

    static void submit(MainActivity a,boolean seedFromMeter) {
        boolean base=a.engine.power.options.forceBaseIso;
        if (base && a.exposureLocks!=MANUAL) a.exposureLocks&=~ISO;
        int locks=a.exposureLocks;
        if (seedFromMeter && (locks==ISO || locks==SHUTTER)) {
            AutoExposure seed=solve(a.lens,locks,a.requestedIso,a.requestedTime,base,
                    (double)a.currentIso*a.currentTime,0);
            a.requestedIso=seed.iso;
            a.requestedTime=seed.shutterNs;
        }
        a.engine.manualExposure(locks,a.requestedIso,a.requestedTime);
        a.autoButton.setText(locks==AUTO ? "自动" : "恢复自动");
        PowerPanel.refresh(a);
    }

    private static AutoExposure solve(CameraEngine.Lens lens,int locks,int iso,long time,boolean base,
                                      double metered,double ev) {
        Range<Long> times=lens.sensor(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE);
        Range<Integer> gains=lens.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        return ExposurePriority.solve(locks,iso,time,base,metered,ev,
                times.getLower(),lens.maxShutter(),gains.getLower(),gains.getUpper());
    }

    private static double stops(CameraEngine e,int steps) {
        Rational step=e.lens.sensor(CameraCharacteristics.CONTROL_AE_COMPENSATION_STEP);
        return step!=null && step.isFinite() ? steps*step.doubleValue() : 0;
    }

    private static boolean active(CameraEngine e) {
        return e.ready && e.manual && (e.exposureLocks==ISO || e.exposureLocks==SHUTTER) &&
                automatic(e.exposureLocks,e.power.options.forceBaseIso) &&
                !e.busy && !e.n7CapturePending && e.power.flash==null && e.shotAfterFocus==null;
    }

    // Worker only. Shift immediately on EV input, including before the next sensor frame.
    static void compensate(CameraEngine e,int ev) {
        if (active(e)) adjust(e,stops(e,ev-e.ev));
    }

    private static void adjust(CameraEngine e,double delta) {
        if (delta==0) return;
        AutoExposure next=solve(e.lens,e.exposureLocks,e.iso,e.exposure,false,(double)e.iso*e.exposure,delta);
        e.iso=next.iso;
        e.exposure=next.shutterNs;
    }

    static void observe(CameraEngine e,int iso,long time) {
        if (active(e)) e.power.live.sample(e,iso,time);
    }

    private void sample(CameraEngine e,int iso,long time) {
        long now=SystemClock.elapsedRealtime();
        if (copying || now<next || e.previewSurface==null || !e.previewSurface.isValid() ||
                Math.abs(iso-e.iso)>Math.max(2,e.iso*.03) ||
                Math.abs(time-e.exposure)>Math.max(50000,e.exposure*.04)) return;
        next=now+160;
        int generation=e.generation,locks=e.exposureLocks,gain=e.iso,ev=e.ev;
        long shutter=e.exposure;
        if (sample==null) sample=Bitmap.createBitmap(64,48,Bitmap.Config.ARGB_8888);
        copying=true;
        try {
            PixelCopy.request(e.previewSurface,sample,status->{
                copying=false;
                if (status!=PixelCopy.SUCCESS || !active(e) || generation!=e.generation ||
                        locks!=e.exposureLocks || gain!=e.iso || shutter!=e.exposure || ev!=e.ev) return;
                sample.getPixels(pixels,0,64,0,0,64,48);
                adjust(e,correction(pixels,reference,stops(e,ev),e.power.options.mode));
                if (gain!=e.iso || shutter!=e.exposure) e.powerUpdate();
            },e.worker);
        } catch (IllegalArgumentException invalidSurface) { copying=false; }
    }
}
