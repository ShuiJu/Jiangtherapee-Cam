package com.prismraw.camera;

import android.content.SharedPreferences;
import android.graphics.SurfaceTexture;
import android.hardware.camera2.*;
import android.hardware.camera2.params.StreamConfigurationMap;
import android.os.*;
import android.util.Log;
import android.util.Range;
import android.util.Size;
import java.lang.ref.WeakReference;

/** Per-engine viewfinder options and safe RAW frame-rate hints. */
final class PreviewPolicy {
    static final String FAST="preview.60", SMOOTH="preview.smooth", ZSL="preview.zsl";
    private static final int HIGH=1, ASSIST=2, RING=4;
    private volatile int options;
    private volatile boolean foreground,single;
    private PowerManager power;
    private boolean limited;
    private long checkAfter;
    private volatile Range<Integer> high,steady;
    private WeakReference<CaptureRequest.Builder> builder;
    private Range<Integer> original;
    private boolean applied;
    private PreviewReadout readout;
    private boolean fastActive,inspect;
    private volatile boolean fastRaw;

    static int options(boolean fast,boolean smooth,boolean ring) {
        return (fast ? HIGH : 0) | (smooth ? ASSIST : ring ? RING : 0);
    }

    static boolean canStream(long minNs) {
        // Values are rounded by the HAL. Zero means unknown, not an advertised limit.
        return minNs>=0 && minNs<=16_700_000L;
    }

    static boolean restricted(boolean was,int thermal,boolean saving) {
        return saving || thermal>=(was ? PowerManager.THERMAL_STATUS_MODERATE : PowerManager.THERMAL_STATUS_SEVERE);
    }

    static void load(MainActivity a,SharedPreferences prefs) {
        CameraEngine e=a.engine;
        if (e==null) return;
        PreviewPolicy p=e.power.previewPolicy;
        p.single=a.captureMode==0;
        p.foreground=a.resumed && a.hasWindowFocus();
        int next=options(prefs.getBoolean(FAST,false),prefs.getBoolean(SMOOTH,false),prefs.getBoolean(ZSL,false));
        int previous=p.options;
        p.options=next;
        if (previous!=next) e.worker.post(()->{
            RawRing.refresh(e);
            if (!e.power.current(e.power.opened)) return;
            p.checkPower(e);
            e.powerUpdate();
        });
    }

    static void focus(MainActivity a,boolean focused) {
        if (!focused) ShutterInput.cancel(a);
        CameraEngine e=a.engine;
        if (e==null) return;
        PreviewPolicy p=e.power.previewPolicy;
        p.foreground=focused && a.resumed;
        if (!p.foreground) e.worker.post(()->RawRing.refresh(e));
    }

    static void trim(MainActivity a,int level) {
        CameraEngine e=a.engine;
        if (e!=null && level>=android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_LOW)
            e.worker.post(()->RawRing.trim(e));
    }

    private boolean checkPower(CameraEngine e) {
        if (power==null) power=e.context.getSystemService(PowerManager.class);
        checkAfter=SystemClock.uptimeMillis()+5000;
        if (power==null) return false;
        boolean next=restricted(limited,power.getCurrentThermalStatus(),power.isPowerSaveMode());
        if (limited==next) return false;
        limited=next;
        return true;
    }

    static void prepare(CameraEngine e,CameraCatalog.Stream stream) {
        PreviewPolicy p=e.power.previewPolicy;
        p.high=p.steady=null;
        p.readout=null;
        p.fastRaw=p.fastActive=p.inspect=false;
        p.checkPower(e);
        CameraEngine.Lens lens=e.lens;
        if (stream==null || stream.preview==null || stream.rawViewfinder() || stream.highResolution() ||
                stream.remosaic || e.output.profile!=null || e.output.dcg!=null ||
                !lens.id.equals(lens.openId) || lens.ownerCharacteristics==null || !lens.manual()) return;
        try {
            CameraCharacteristics c=lens.ownerCharacteristics;
            if (!c.getAvailableCaptureRequestKeys().contains(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE)) return;
            StreamConfigurationMap map=c.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP);
            Size size=stream.preview;
            if (map==null) return;
            long minNs=map.getOutputMinFrameDuration(SurfaceTexture.class,size);
            if (minNs<0 || minNs>33_400_000L) return;
            Range<Integer>[] ranges=c.get(CameraCharacteristics.CONTROL_AE_AVAILABLE_TARGET_FPS_RANGES);
            if (ranges!=null) for (Range<Integer> r:ranges) {
                if (r.getLower()==30 && r.getUpper()==30) p.steady=r;
                if (canStream(minNs) && r.getUpper()==60 && (p.high==null || r.getLower()>p.high.getLower())) p.high=r;
            }
            if (p.high!=null && stream.raw!=null && stream.format==android.graphics.ImageFormat.RAW_SENSOR) {
                int[] table=null;
                try {
                    table=c.get(new CameraCharacteristics.Key<>(
                            "org.quic.camera2.sensormode.info.SensorModeTable",int[].class));
                } catch (RuntimeException unavailable) { /* Optional vendor metadata. */ }
                long rawMin=map.getOutputMinFrameDuration(stream.format,stream.raw);
                p.readout=new PreviewReadout(table,stream.raw.getWidth(),stream.raw.getHeight(),
                        rawMin>0 && canStream(rawMin));
                p.fastRaw=p.readout.fullRaw(null);
            }
        } catch (RuntimeException unsupported) { p.high=p.steady=null; }
    }

    static boolean available(CameraEngine e) { return e!=null && e.power.previewPolicy.high!=null; }

    static boolean fastRawAvailable(CameraEngine e) {
        PreviewReadout info=e.power.previewPolicy.readout;
        return info!=null && info.fullPossible;
    }

    private static boolean normal(CameraEngine e) {
        return !e.power.external && !e.power.flashPinned && e.power.flash==null && e.power.calibration==null;
    }

    static boolean smooth(CameraEngine e) {
        return (e.power.previewPolicy.options&ASSIST)!=0 && normal(e);
    }

    static boolean ringMode(CameraEngine e) {
        PreviewPolicy p=e.power.previewPolicy;
        return (p.options&RING)!=0 && p.single && !p.limited && normal(e) && (fps(e)!=60 || p.fastRaw) &&
                (!e.manual || e.exposure<=RawRingSlot.MAX_EXPOSURE_NS);
    }

    static boolean zsl(CameraEngine e) {
        return e.power.previewPolicy.foreground && ringMode(e);
    }

    static int fps(int options,boolean supported,boolean limited,boolean normal,boolean manual,long exposure) {
        return (options&HIGH)!=0 && supported && !limited && normal &&
                (!manual || exposure<=16_700_000L) ? 60 : 30;
    }

    static int fps(CameraEngine e) {
        PreviewPolicy p=e.power.previewPolicy;
        return fps(p.options,p.high!=null,p.limited,normal(e),e.manual,e.exposure);
    }

    static Range<Integer> startup(CameraEngine e,Range<Integer> fallback) {
        PreviewPolicy p=e.power.previewPolicy;
        if (fps(e)==60) return p.high;
        boolean steady=smooth(e) || ringMode(e) || (p.options&HIGH)!=0 && p.high!=null && normal(e);
        return steady && !p.limited && p.steady!=null ? p.steady : fallback;
    }

    // A stale callback must not schedule a sample with the new controls and the old range.
    static boolean active(CameraEngine e,CaptureRequest request) {
        Range<Integer> range=e.repeating.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE);
        return java.util.Objects.equals(range,startup(e,range)) &&
                java.util.Objects.equals(range,request.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE));
    }

    static void apply(CameraEngine e,CaptureRequest.Builder b) {
        if (b!=e.repeating) return;
        PreviewPolicy p=e.power.previewPolicy;
        if (p.builder==null || p.builder.get()!=b) {
            p.builder=new WeakReference<>(b);
            p.applied=false;
        }
        Range<Integer> target=startup(e,null);
        boolean fast=target!=null && target.equals(p.high);
        if (p.fastActive!=fast) {
            p.fastActive=fast;
            p.inspect=fast;
            p.fastRaw=p.readout!=null && p.readout.fullRaw(null);
            PowerPanel panel=e.power.ui;
            if (!fast && panel!=null) e.main.post(panel::dismissCrop);
        }
        if (target==null && !p.applied) return;
        if (!p.applied) p.original=b.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE);
        b.set(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE,target!=null ? target : p.original);
        p.applied=target!=null;
    }

    // Both ordinary stills and the individual RAW metering probes pass here.
    // AE is off on those requests. Only copy the stream hint, never sensor controls.
    static void capture(CameraEngine e,CaptureRequest.Builder b) {
        PreviewPolicy p=e.power.previewPolicy;
        if (e.repeating==null || !p.single || !normal(e) || e.jpegMode || e.burstOutput ||
                (p.options&(HIGH|RING|ASSIST))==0 || p.high==null && p.steady==null) return;
        Range<Integer> range=e.repeating.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE);
        if (range==null) return;
        // Some HALs fill only the high-speed readout prefix of a full-size RAW
        // buffer. Keep the finder fast but require a full readout for every probe/still.
        if (range.equals(p.high) && !p.fastRaw) {
            if (p.steady==null) return;
            range=p.steady;
        }
        if (Log.isLoggable("Phase10",Log.DEBUG))
            Log.d("Phase10","capture="+(e.power.shot==null ? "still" : "meter")+
                    " template="+b.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE)+" selected="+range+
                    " exposure="+b.get(CaptureRequest.SENSOR_EXPOSURE_TIME));
        b.set(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE,range);
    }

    private void inspect(CameraEngine e,CaptureRequest q,CaptureResult r) {
        if (q==null || high==null || !high.equals(q.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE)) ||
                !high.equals(r.get(CaptureResult.CONTROL_AE_TARGET_FPS_RANGE))) return;
        inspect=false;
        CameraPower.Opened owner=e.power.opened;
        if (readout==null || owner==null) return;
        PreviewReadout.Mode mode=null;
        try {
            for (CaptureResult.Key<?> key:r.getKeys()) {
                if (!"org.codeaurora.qcamera3.sensor_meta_data.sensor_mode_info".equals(key.getName())) continue;
                Object value=r.get(key);
                if (value instanceof byte[]) mode=readout.active((byte[])value);
                break;
            }
        } catch (RuntimeException unavailable) { /* Keep the conservative stream policy. */ }
        fastRaw=readout.fullRaw(mode);
        CameraEngine.Lens lens=owner.lens;
        int base=lens.displayFocalLengthMm>0 ? lens.displayFocalLengthMm : lens.groupFocalLengthMm;
        Size view=owner.stream.preview;
        android.graphics.Rect full=lens.sensor(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE);
        android.graphics.Rect crop=r.get(CaptureResult.SCALER_CROP_REGION);
        int mm=0;
        if (full!=null && full.equals(q.get(CaptureRequest.SCALER_CROP_REGION))) {
            if (crop!=null && full.contains(crop))
                mm=PreviewReadout.croppedMm(base,full.width(),full.height(),crop.width(),crop.height(),
                        view.getWidth(),view.getHeight());
            if (mm==0 && mode!=null)
                mm=mode.equivalent(base,full.width(),full.height(),view.getWidth(),view.getHeight());
        }
        if (Log.isLoggable("Phase10",Log.DEBUG))
            Log.d("Phase10","readout="+(mode==null ? "unknown" : mode.width+"x"+mode.height)+
                    " preview="+view+" raw="+owner.stream.raw+" fastRaw="+fastRaw+" cropMm="+mm);
        PowerPanel panel=e.power.ui;
        int value=mm;
        if (value>0 && panel!=null) e.main.post(()->{
            if (owner==e.power.opened && owner.request==e.requestedOpen && panel==e.power.ui &&
                    (options&HIGH)!=0) panel.showCrop(value);
        });
    }

    static void observe(CameraEngine e,CaptureRequest q,CaptureResult r) {
        PreviewPolicy p=e.power.previewPolicy;
        if (p.inspect) p.inspect(e,q,r);
        if ((p.options&(HIGH|RING|ASSIST))!=0 && !e.busy && !e.n7CapturePending &&
                SystemClock.uptimeMillis()>=p.checkAfter && p.checkPower(e)) {
            RawRing.refresh(e);
            e.powerUpdate();
        }
        if (Log.isLoggable("Phase10",Log.DEBUG) && q!=null && r.getFrameNumber()%15==0)
            Log.d("Phase10","camera gen="+e.generation+" fps="+fps(e)+" range="+q.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE)+
                    " limited="+p.limited+" zsl="+zsl(e)+" smooth="+smooth(e)+" af="+r.get(CaptureResult.CONTROL_AF_STATE)+
                    " mode="+q.get(CaptureRequest.CONTROL_AF_MODE)+"/"+r.get(CaptureResult.CONTROL_AF_MODE)+
                    " trigger="+q.get(CaptureRequest.CONTROL_AF_TRIGGER)+" lens="+r.get(CaptureResult.LENS_STATE)+" ae="+r.get(CaptureResult.CONTROL_AE_STATE)+
                    " awb="+r.get(CaptureResult.CONTROL_AWB_STATE)+" physical="+e.power.physical+
                    " frameNs="+r.get(CaptureResult.SENSOR_FRAME_DURATION)+" current="+
                    e.context.getSystemService(BatteryManager.class).getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW)+
                    " cpu="+android.os.Process.getElapsedCpuTime()+" thermal="+p.power.getCurrentThermalStatus());
    }
}
