package com.prismraw.camera;

import android.graphics.ImageFormat;
import android.hardware.camera2.*;
import android.media.Image;
import android.media.ImageReader;
import android.util.Range;
import android.view.Surface;
import org.json.*;
import static com.prismraw.camera.CameraPower.Opened;

/** One immutable shutter configuration. Only plane scanning and DNG encoding leave the worker. */
final class RawTransaction implements MeteredCapture.Listener {
    private final CameraEngine e;
    private final CameraPower power;
    private final Opened owner;
    private final ImageReader reader;
    private final ExposureMetering.Options options;
    private final long sequence, shutterAt;
    private final int count;
    private final boolean tca, artifact;
    private final MeteredCapture search;
    private final Runnable release;
    private CaptureExposurePlan token;
    private MeteredCapture.Outcome outcome;
    private boolean cancelled;
    private RawStore.Saved saved;
    private final JSONObject audit=new JSONObject();
    private final JSONArray finals=new JSONArray();
    private final long recordedMs=System.currentTimeMillis();
    private boolean logged;

    private static long shutterLimit(CameraEngine.Lens lens,int mode,boolean manual,boolean trueExposure) {
        if (manual || trueExposure && mode!=CaptureUiPolicy.NIGHT) return lens.maxShutter();
        return Math.min(lens.maxShutter(),NightNet.limit(lens.autoShutterLimitNs(),mode==CaptureUiPolicy.NIGHT));
    }

    private static int mode(CameraEngine e,int count) {
        BurstArm arm=e.power.burstArm;
        return count==0 ? 0 : arm!=null ? arm.mode : e.night602 ? CaptureUiPolicy.NIGHT : CaptureUiPolicy.NANO;
    }

    // Keep the automatic AE seed, underexposure recovery and HDR steps on the same limit.
    static long autoLimit(CameraEngine e,int count) {
        return shutterLimit(e.lens,mode(e,count),false,LiveExposure.trueExposure(e));
    }

    static String problem(Opened o, ExposureMetering.Options options,int mode,boolean manual) {
        if (!CameraAdvice.active(options)) return null;
        if (o==null || o.stream==null) return "请等待相机连接";
        CameraCharacteristics camera=o.lens.characteristics;
        MeteredCapture.Limits limits=null;
        if (camera!=null) try {
            limits=Camera2Metering.limits(camera,shutterLimit(o.lens,mode,manual,false));
        } catch (RuntimeException ignored) {}
        String reason=CameraAdvice.blocked(options,mode,manual && !options.forceBaseIso,o.jpeg,o.session!=null,
                PowerInventory.path(o.stream,o.output),limits!=null && o.lens.manual(),
                limits!=null && limits.analogMaximum!=null && limits.analogMaximum>=limits.minIso);
        if (reason!=null) return reason;
        return CameraAdvice.probeProblem(options,o.depth,o.stream.format==ImageFormat.RAW_SENSOR);
    }

    static boolean single(CameraEngine e,CaptureStyles.Shot style) {
        if (!SingleDng.reserve(e,false)) {
            e.powerStatus(SingleDng.BUSY,e.ready);
            return true;
        }
        Processing.single(e);
        if (e.power.shotOptions==null || !CameraAdvice.active(e.power.shotOptions)) return false;
        if (e.power.single!=null) e.power.single.stage(ProcessingModel.Stage.PROBE);
        e.captureStyle=style;
        CaptureColor.snapshot(e,style);
        return start(e,0,false,false,0);
    }

    static boolean nano(CameraEngine e,long time,boolean tca,boolean artifact,int count) {
        return count!=10 && start(e,time,tca,artifact,count);
    }

    private static boolean start(CameraEngine e,long time,boolean tca,boolean artifact,int count) {
        CameraPower power=e.power;
        ExposureMetering.Options o=power.shotOptions;
        if (o==null || !CameraAdvice.active(o)) return false;
        int mode=mode(e,count);
        String refusal=problem(power.opened,o,mode,e.exposureLocks==ExposurePriority.MANUAL);
        if (refusal!=null || !power.current(power.opened)) {
            e.powerFail(refusal!=null ? refusal : "拍摄会话已更换");
            return true;
        }
        try {
            MeteredCapture.Limits limits=Camera2Metering.limits(e.lens.characteristics,
                    shutterLimit(e.lens,mode,e.manual,LiveExposure.trueExposure(e)));
            AutoExposure seed=e.manual ? new AutoExposure(e.exposure,e.iso) : e.powerExposure(count);
            int locks=e.exposureLocks;
            if (o.forceBaseIso) {
                DualIsoStore store=DualIsoCalibration.store(e);
                limits=limits.lockedTo(store.target());
                if ((locks&ExposurePriority.SHUTTER)!=0)
                    seed=new AutoExposure(e.exposure,store.target());
                locks|=ExposurePriority.ISO;
            }
            RawTransaction shot=new RawTransaction(e,o,time,tca,artifact,count);
            power.shot=shot;
            e.busy=true;
            e.powerStatus(o.mode==ExposureMetering.STANDARD ? "正在验证指定 ISO" : "正在检查 RAW 高光",false);
            shot.search.start(count==0 ? MeteredCapture.Output.SINGLE_RAW : MeteredCapture.Output.NANO,
                    o,limits,seed,power.snapshot,ProcessingPolicy.MAX_METER_MS,power.shotPolicy,locks);
        } catch (RuntimeException error) { e.powerFail("无法启动 RAW 测光，请检查曝光范围"); }
        return true;
    }

    private RawTransaction(CameraEngine engine,ExposureMetering.Options settings,long time,
                           boolean tca,boolean artifact,int count) {
        e=engine;
        power=e.power;
        options=settings;
        owner=power.opened;
        reader=e.reader;
        sequence=++e.captureSequence;
        shutterAt=time;
        this.tca=tca;
        this.artifact=artifact;
        this.count=count;
        if (power.scanner==null) power.scanner=MeteredCapture.newScanner();
        search=new MeteredCapture(Camera2Metering.worker(e.worker),power.scanner,this,
                System::nanoTime,power.shotClipping);
        release=power.leases.retain(reader);
    }

    private boolean current() {
        return !cancelled && power.shot==this && power.current(owner)
                && e.reader==reader && sequence==e.captureSequence;
    }

    @Override public void request(CaptureExposurePlan plan,PointAfController.Capture focus) {
        token=plan;
        try {
            if (!current() || focus!=power.snapshot) throw new IllegalStateException();
            CaptureRequest.Builder b=e.powerRequest(CameraDevice.TEMPLATE_STILL_CAPTURE);
            b.addTarget(reader.getSurface());
            if (e.discardedYuv!=null) b.addTarget(e.discardedYuv.getSurface());
            e.powerApply(b);
            Camera2Metering.applyExposure(b,plan);
            CameraPower.still(e,b);
            owner.session.capture(b.build(),new CameraCaptureSession.CaptureCallback(){
                private boolean valid(CameraCaptureSession session) {
                    return session==owner.session && token==plan && current();
                }
                @Override public void onCaptureStarted(CameraCaptureSession s,CaptureRequest r,long ns,long frame) {
                    if (valid(s)) e.latestCaptureTimestamp=Math.max(e.latestCaptureTimestamp,ns);
                }
                @Override public void onCaptureCompleted(CameraCaptureSession s,CaptureRequest r,TotalCaptureResult result) {
                    if (!valid(s)) return;
                    CaptureResult physical=e.powerPhysical(result);
                    if (physical==null) { failed(plan); return; }
                    CameraPower.traceExposure(e,r,physical,"meter");
                    e.pendingResult=physical;
                    e.powerWrite();
                }
                @Override public void onCaptureFailed(CameraCaptureSession s,CaptureRequest r,CaptureFailure f) {
                    if (valid(s)) failed(plan);
                }
                @Override public void onCaptureBufferLost(CameraCaptureSession s,CaptureRequest r,Surface surface,long frame) {
                    if (valid(s) && surface==reader.getSurface()) failed(plan);
                }
                @Override public void onCaptureSequenceAborted(CameraCaptureSession s,int id) {
                    if (valid(s)) failed(plan);
                }
            },e.worker);
        } catch (Exception failure) { failed(plan); }
    }

    private void failed(CaptureExposurePlan plan) {
        if (outcome==null) search.probeFailed(plan,MeteredCapture.Failure.PROBE_FAILED);
        else fail("锁定曝光拍摄失败");
    }

    // Enter after the engine has checked equality of image and physical result timestamps.
    static boolean pair(CameraEngine e) {
        if (e.power.flash!=null) return e.power.flash.pair();
        RawTransaction shot=e.power.shot;
        if (shot==null || shot.saved!=null) return false;
        Image image=e.pendingImage;
        CaptureResult result=e.pendingResult;
        e.pendingImage=null;
        e.pendingResult=null;
        CaptureExposurePlan plan=shot.token;
        shot.token=null;
        if (!shot.current() || plan==null) { image.close(); return true; }
        if (shot.outcome==null) {
            Camera2Metering.deliver(shot.search,plan,image,e.lens.characteristics,result);
        } else shot.write(image,result);
        return true;
    }

    @Override public void complete(MeteredCapture.Outcome done) {
        outcome=done;
        try {
            report(done.diagnostics);
            if (!current()) {
                if (done.selected!=null) done.selected.close();
                return;
            }
            if (done.diagnostics.failure!=null) { fail(CameraAdvice.failure(done.diagnostics.failure)); return; }
            if (count!=0) {
                e.busy=false;
                e.powerBurst(shutterAt,tca,artifact,count,1.0);
            } else if (done.selected!=null) {
                Camera2Metering.RawFrame frame=(Camera2Metering.RawFrame)done.selected;
                write(frame.image,frame.result);
            } else {
                e.worker.postDelayed(e.captureTimeout,CaptureDeadline.acquisitionMs(done.plan.requested.shutterNs));
                request(done.plan,done.focus);
            }
        } finally { search.whenDrained(release); }
    }

    private void write(Image image,CaptureResult result) {
        if (!verify(result)) { image.close(); return; }
        if (!Processing.writing(e)) { image.close(); return; }
        e.worker.removeCallbacks(e.captureTimeout);
        if (power.saveSlot!=null) {
            e.pendingImage=image;
            e.pendingResult=result;
            SingleDng.handoff(e,null);
            return;
        }
        final Runnable done=power.leases.retain(reader);
        try {
            int orientation=e.powerOrientation();
            boolean high=owner.stream.highResolution();
            boolean ordinary=!high && CaptureStyles.instantPreset(e.captureStyle.style)==null;
            e.powerStatus("正在保存原始 DNG",false);
            e.burstWriter.execute(()->{
                RawStore.Saved value=null;
                try { value=RawStore.write(e.context,image,owner.lens.characteristics,result,orientation,ordinary,high); }
                catch (Exception | OutOfMemoryError failure) { android.util.Log.e("JCamRAW","DNG",failure); }
                finally { image.close(); }
                final RawStore.Saved output=value;
                if (!e.worker.post(()->{
                    try {
                        if (!current()) return;
                        if (output==null) { fail("保存 DNG 失败"); return; }
                        saved=output;
                        e.pendingResult=result;
                        e.powerWrite();
                    } finally { done.run(); }
                })) done.run();
            });
        } catch (RuntimeException rejected) {
            image.close();
            done.run();
            fail("保存线程不可用");
        }
    }

    static RawStore.Saved saved(CameraEngine e) {
        return e.power.shot==null ? null : e.power.shot.saved;
    }

    static long applyBurst(CameraEngine e,CaptureRequest.Builder b) {
        RawTransaction shot=e.power.shot;
        if (shot==null) return 0;
        if (!shot.current() || shot.outcome==null || shot.outcome.focus!=e.power.snapshot)
            throw new IllegalStateException("测光会话已更换");
        Camera2Metering.applyExposure(b,shot.outcome.plan);
        return shot.outcome.plan.requested.shutterNs;
    }

    static boolean burstResult(CameraEngine e,CaptureResult result) {
        return e.power.shot==null || e.power.shot.verify(result);
    }

    private boolean verify(CaptureResult result) {
        if (!current()) return false;
        try {
            Camera2Metering.requireResult(outcome,result);
            long ns=result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
            int iso=result.get(CaptureResult.SENSOR_SENSITIVITY);
            finals.put(new JSONObject().put("exposureNs",ns).put("iso",iso)
                    .put("timestamp",result.get(CaptureResult.SENSOR_TIMESTAMP)));
            if (count==0 || finals.length()==count) {
                publish(text(outcome.diagnostics)+"\n实际 "+CameraAdvice.exposure(ns,iso));
                log();
            }
            return true;
        } catch (Exception mismatch) {
            fail("相机返回的 ISO 或曝光时间与测光结果不符，已停止保存");
            return false;
        }
    }

    private String text(MeteredCapture.Diagnostics d) {
        String s=(options.forceBaseIso ? "指定 ISO · 已核对实际值" : "RAW 高光测量")+" · "+d.policy.label;
        if (outcome.plan!=null) {
            AutoExposure r=outcome.plan.requested;
            s+="\n请求 "+CameraAdvice.exposure(r.shutterNs,r.iso);
        }
        if (!d.probes.isEmpty()) {
            MeteredCapture.Probe p=d.probes.get(d.best==null ? d.probes.size()-1 : d.best.frame-1);
            RawHighlightMeter.Stats h=p.stats;
            s+="\n探测 "+d.probes.size()+" 帧 · "+CameraAdvice.highlight(h.clipped,h.samples,h.rank,h.white);
        }
        return s;
    }

    private void report(MeteredCapture.Diagnostics d) {
        try {
            JSONArray probes=new JSONArray();
            audit.put("mode",options.mode.name()).put("forceBaseIso",options.forceBaseIso)
                    .put(ProcessingPolicy.KEY,d.policy.name())
                    .put("recordedMs",recordedMs)
                    .put("route",owner.lens.routeId()).put("elapsedNs",d.elapsedNs)
                    .put("failure",d.failure==null ? JSONObject.NULL : d.failure.name())
                    .put("count",d.probes.size()).put("best",d.best==null ? 0 : d.best.frame)
                    .put("probes",probes).put("finals",finals);
            if (outcome.plan!=null) audit.put("requestedNs",outcome.plan.requested.shutterNs)
                    .put("requestedIso",outcome.plan.requested.iso);
            for (MeteredCapture.Probe p:d.probes) {
                JSONArray channels=new JSONArray();
                for (RawHighlightMeter.Channel c:RawHighlightMeter.Channel.values())
                    channels.put(new JSONObject().put("channel",c.name()).put("samples",p.stats.samples(c))
                            .put("clipped",p.stats.clipped(c)));
                probes.put(new JSONObject().put("requestedNs",p.plan.requested.shutterNs)
                        .put("requestedIso",p.plan.requested.iso).put("actualNs",p.actual.shutterNs)
                        .put("actualIso",p.actual.iso).put("timestamp",p.timestampNs).put("white",p.stats.white)
                        .put("rank",p.stats.rank).put("accepted",p.accepted).put("channels",channels));
            }
            try {
                audit.put("qualityProvenance",new CaptureProvenance.Builder().metering(d).build().encode());
            } catch (IllegalArgumentException invalid) { /* A partial snapshot must not block capture. */ }
            if (d.failure!=null) log();
        } catch (JSONException ignored) {}
    }

    private void publish(String message) {
        e.main.post(()->{
            if (power.opened==owner && e.requestedOpen==owner.request && power.ui!=null)
                power.ui.measurement(message);
        });
    }

    private void log() {
        logged=true;
        JSONObject disk=audit;
        if (search.spatial && outcome!=null) try {
            MeteredCapture.Diagnostics d=outcome.diagnostics;
            int index=d.best==null ? d.probes.size() : d.best.frame;
            if (index>0) {
                MeteredCapture.Probe p=d.probes.get(index-1);
                String extension=RawClipping.extension(index,p.stats,p.black);
                if (extension!=null) {
                    JSONObject copy=new JSONObject();
                    java.util.Iterator<String> keys=audit.keys();
                    while (keys.hasNext()) {
                        String key=keys.next();
                        copy.put(key,audit.get(key));
                    }
                    copy.put("rawClipping",new JSONObject(extension));
                    if (copy.toString(2).getBytes(java.nio.charset.StandardCharsets.UTF_8).length
                            <=ClippingDiagnostics.MAX_BYTES) disk=copy;
                }
            }
        } catch (JSONException | RuntimeException | OutOfMemoryError ignored) { /* Keep the original audit. */ }
        RawStore.audit(e.context,"last-raw-metering.json",disk);
        if (count!=0 && e.n7Diagnostics!=null) e.n7Diagnostics.stage("RAW 测光 "+audit);
    }

    private void fail(String reason) {
        try { audit.put("error",reason); } catch (JSONException ignored) {}
        log();
        publish(reason);
        e.powerFail(reason);
    }

    static void metadata(CameraEngine e,JSONObject data) {
        RawTransaction t=e.power.shot;
        try {
            if (e.power.flash!=null) data.put("externalFlash",e.power.flash.audit());
            if (!e.jpegMode) data.put(ProcessingPolicy.KEY,e.power.shotPolicy.name());
            if (t!=null) data.put("rawMetering",t.audit);
        } catch (JSONException ignored) {}
    }

    static void cancel(CameraEngine e) {
        if (e.power.flash!=null) e.power.flash.retire();
        RawTransaction t=e.power.shot;
        if (t==null) return;
        e.power.shot=null;
        t.cancelled=true;
        if (t.outcome==null) t.search.cancel();
        else if (!t.logged && t.search.spatial && !t.outcome.diagnostics.probes.isEmpty()) t.log();
    }
}
