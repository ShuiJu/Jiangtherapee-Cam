package com.prismraw.camera;

import android.content.Context;
import android.hardware.camera2.CameraCharacteristics;
import android.media.Image;
import android.os.*;
import android.util.Log;
import java.io.*;
import java.nio.ByteBuffer;
import java.util.*;
import java.util.concurrent.*;
import org.json.*;
import static com.prismraw.camera.FlashScanPolicy.*;
import static com.prismraw.camera.FlashRunStore.*;
import static com.prismraw.camera.FlashCapture.now;

/** Serialized orchestration, profile analysis and storage. Never wait on either camera or UI looper. */
final class FlashScanController implements Runnable {
    enum Mode { CAL, MATRIX, SYNC, SCAN }
    final FlashPanel ui;
    final Mode mode;
    final FlashCapture camera;
    final FlashUsb usb;
    final Gate gate=new Gate(now());
    final FlashScanPolicy policy;
    final FlashRoute route;
    final FlashRunStore log;
    final BatteryManager battery;
    final PowerManager power;
    final int initial,iso,tick;
    final long request;
    final boolean archive;
    final boolean mainShutter;
    final FlashArm applying;
    final Handler watchdog=new Handler(Looper.getMainLooper());
    private final Set<String> samples=new HashSet<>();
    private volatile String stopped;
    private int misses,controls,full,partial,ambient,clipped;
    private Speed speed;
    private String phase;
    private FlashShot base;
    private boolean first=true;
    private long planeBytes;
    private RawLayout layoutSeen;
    String state="RUNNING",reason;
    boolean unstable;
    FlashShot calibration;
    private static final class Stop extends Exception {
        final String code;
        Stop(String code,String message) { super(message); this.code=code; }
    }

    FlashScanController(FlashPanel ui,Mode mode,FlashArm arm,boolean mainShutter) {
        this.ui=ui; this.mode=mode;
        this.mainShutter=mainShutter;
        applying=mode==Mode.CAL?arm:null;
        usb=ui.usb; request=ui.request;
        tick=ui.tick; archive=ui.archive;
        if (mode==Mode.SYNC) base=ui.calibration;
        MainActivity a=ui.a;
        camera=new FlashCapture(a.engine,usb,a.flashStyle(),base);
        route=camera.route;
        if (arm!=null && !arm.matches(route.opened,route.revision,route.physical,camera.link,request,ui.iso,tick))
            throw new IllegalStateException("引闪通道或参数已变化");
        if (mainShutter && (mode!=Mode.SYNC || arm==null ||
                !arm.ready(base,a.captureMode,a.manual,a.requestedTime,a.requestedIso)))
            throw new IllegalStateException("主快门引闪未就绪");
        planeBytes=2L*route.opened.stream.raw.getWidth()*route.opened.stream.raw.getHeight();
        iso=mode==Mode.SCAN || mode==Mode.MATRIX ? route.minIso:ui.iso;
        policy=new FlashScanPolicy(route.times);
        battery=a.getSystemService(BatteryManager.class);
        power=a.getSystemService(PowerManager.class);
        initial=level();
        log=new FlashRunStore(ui.dir,gate.start,request,ui.iso,tick,usb.deviceName(),initial);
        set(log.root.optJSONObject("config"),"iso",iso);
        set(log.root,"mode",mode.name()); set(log.root,"allPlanes",archive);
        set(log.root,"trigger",mainShutter?"MAIN_SHUTTER":applying!=null?"APPLY":"PANEL");
        if (arm!=null) set(log.root,"confirmedRunId",arm.runId);
        if (arm!=null) set(log.root,"automaticApply",arm.automatic);
        set(log.root,"original",obj("manual",a.manual,"timeNs",a.requestedTime,"iso",a.requestedIso,
                "manualFocus",a.manualFocus,"protection",a.engine.power.options.mode,
                "minimumIso",a.engine.power.options.forceBaseIso));
        set(log.root,"route",route.describe());
        JSONArray grid=new JSONArray();
        for (long time:mode==Mode.MATRIX?route.matrix:route.times) grid.put(time);
        set(log.root.optJSONObject("config"),"exposuresNs",grid);
    }

    private int level() { return battery.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY); }

    boolean cancelled() { return stopped!=null; }
    void cancel(String code) {
        synchronized (FlashGate.LOCK) {
            if (stopped==null) stopped=code;
            gate.stop(); camera.cancel();
        }
    }
    private void check() throws Stop {
        if (stopped!=null) throw new Stop(stopped,"操作中止");
        if (!gate.armed(now()) || gate.left(now())<=0) throw new Stop("INCOMPLETE","已达时间上限");
        if (camera.link!=usb.identity() || ((mode==Mode.SCAN || mode==Mode.SYNC) && camera.link==null))
            throw new Stop("USB_ERROR","设备已断开");
        int level=level(),thermal=power.getCurrentThermalStatus();
        long free=log.directory.getUsableSpace();
        log.resources(level,free,thermal);
        if (initial<25 || initial>100 || level<=20 || initial-level>=5 || level>100 ||
                thermal>=PowerManager.THERMAL_STATUS_SEVERE) throw new Stop("INCOMPLETE","电量或温度限制（开始需 ≥25%）");
        if (free<storageFloor(planeBytes,archive,first,mode==Mode.SCAN,log.attempts.length()) || !log.directory.canWrite())
            throw new Stop("INCOMPLETE","存储空间不足");
    }

    private void checkpoint(boolean end) throws Stop {
        long t=now();
        try {
            log.write(log.snapshot(gate,state,reason,end),first);
            first=false;
            if (now()-t>3*SECOND) throw new IOException("检查点超时");
        } catch (IOException ex) { throw new Stop("SAVE_FAILED",ex.toString()); }
    }

    @Override public void run() {
        watchdog.postDelayed(()->cancel("INCOMPLETE"),Gate.DISARM_SECONDS*1000L);
        try {
            check();
            checkpoint(false);
            switch (mode) {
                case MATRIX:
                    for (long time:route.matrix) {
                        open(new Speed(time),"MATRIX");
                        calibrate(5,time==route.matrix[route.matrix.length-1]);
                        log.close("VALID",null);
                    }
                    break;
                case CAL:
                    open(new Speed(request),"CAL");
                    calibrate(3,false);
                    if (applying!=null && (applying.exposure!=base.exposure || applying.skew!=base.skew ||
                            !applying.timing(base.duration,base.calibratedLead) || camera.previewExposure!=base.exposure))
                        throw new Stop("UNSAFE_TIMING","曝光、读出或预测时序与确认值不符");
                    calibration=base;
                    log.close("VALID",null);
                    break;
                case SYNC:
                    open(new Speed(request),"MANUAL");
                    speed.measured(base.exposure,base.skew,base.duration);
                    log.measured(speed);
                    set(log.visit,"baselineId",base.id);
                    set(log.visit,"calibratedLeadNs",base.calibratedLead);
                    take("SYNC",tick,1,true);
                    log.close("VALID",null);
                    break;
                case SCAN: scan(); break;
            }
            state="COMPLETED";
        } catch (Exception | OutOfMemoryError ex) {
            Throwable cause=ex instanceof ExecutionException && ex.getCause()!=null?ex.getCause():ex;
            reason=cause instanceof TimeoutException?"等待预测序列、RAW 或写入结果超时":cause.getMessage();
            state=stopped!=null?stopped:ex instanceof Stop?((Stop)ex).code:"INVALID_EVIDENCE";
            Log.e("JCamFlash",state,ex);
        } finally {
            gate.stop();
            camera.disarm();
            watchdog.removeCallbacksAndMessages(null);
            boolean restored=false;
            try { restored=camera.restore().get(3,TimeUnit.SECONDS); }
            catch (Exception ex) { Log.w("JCamFlash","Preview restore",ex); }
            set(log.root,"previewRestored",restored);
            if (stopped!=null) state=stopped;
            if (!restored && "COMPLETED".equals(state)) { state="INCOMPLETE"; reason="预览恢复未确认"; }

            log.close("INVALID",reason);
            if (log.pending!=null) set(log.pending,"outcome","UNKNOWN_CHECK_SUBMISSION");
            set(log.root,"clippedFrames",clipped);
            if (mode==Mode.SCAN) {
                Speed winner="COMPLETED".equals(state)?policy.fastest(true):null;
                log.summarize(policy,winner,winner==null?null:winner.pick(true));
            }
            try { checkpoint(true); }
            catch (Stop ex) { state="SAVE_FAILED"; reason=ex.getMessage(); }
            Log.i("JCamFlash",log.id+" "+mode+" "+state+" reserved="+gate.reserved+" usb="+log.submissions+
                    "/"+log.completed+" restored="+restored+" "+reason);
            ui.a.runOnUiThread(()->ui.finished(this));
        }
    }

    private void progress(String detail) {
        String label="SCREEN".equals(phase)?"筛选":"CONFIRM".equals(phase)?"确认":
                "NEIGHBORS".equals(phase)?"邻点":"REFINE".equals(phase)?"细化":
                "MATRIX".equals(phase)?"无闪验证":"CAL".equals(phase)?"校准":"同步拍摄";
        String msg=label+" · "+FlashPanel.shutter(speed.req)+" · ISO "+iso+"\n"+detail+
                String.format(Locale.US,"\nE %.3f ms · S %.3f ms\n完整 %d · 截断 %d · 环境 %d\n预留 %d/84 · USB %d · %d s · 电量 %d%%",
                        speed.e/1e6,speed.s/1e6,full,partial,ambient,gate.reserved,log.completed,
                        (now()-gate.start)/SECOND,level());
        ui.a.runOnUiThread(()->ui.progress(this,msg));
    }

    private void open(Speed v,String kind) throws Exception {
        check();
        if (log.visits.length()>=13) throw new Stop("INCOMPLETE","访问次数上限");
        phase=kind; speed=v;
        log.open(speed,phase,route.frameNs(speed.req));

        progress("等待预览稳定");
        try { camera.settle(speed.req,iso).get(3,TimeUnit.SECONDS); }
        catch (TimeoutException ex) { throw new Stop("UNSAFE_TIMING",camera.settleIssue); }
        set(log.visit,"previewSkewNs",camera.previewSkew);
        if (mode==Mode.SYNC && (camera.previewSkew==null || camera.previewSkew!=base.skew ||
                camera.previewExposure!=base.exposure))
            throw new Stop("UNSAFE_TIMING","预览曝光或滚动快门偏斜与校准不一致");
    }

    private FlashShot take(String role,int delay,int trial,boolean publish) throws Exception {
        check();
        boolean sync="SYNC".equals(role);
        long gap=mode==Mode.SYNC?MANUAL_GAP:GAP;
        if (sync) {
            if (base==null || speed.bounds.skip!=null || delay<speed.bounds.lo || delay>speed.bounds.hi)
                throw new Stop("UNSAFE_TIMING","L 超出安全范围");
            long due=usb.lastTransferNs()+gap;
            if (mainShutter && due>now()) throw new Stop("INCOMPLETE","等待闪光灯回电，请稍后重按");
            while (due>now()) {
                Thread.sleep(Math.min(200,Math.max(1,(due-now())/1000000)));
                check();
            }
        }
        if (!gate.issue(now(),sync)) throw new Stop("INCOMPLETE","已达次数或时间上限");
        FlashShot reference="CAL".equals(role)?null:base;
        FlashShot s=new FlashShot(role,speed.req,iso,delay,reference,gate.start+Gate.DISARM_SECONDS*SECOND,gap);
        log.prepare(s,trial);
        s.id=log.id+"_"+s.seq;
        set(log.pending,"shotId",s.id);
        set(log.pending,"outcome",sync?"RESERVED_SUBMISSION_UNKNOWN":"NO_FLASH");
        progress(sync?"L "+delay*.5+" ms · 第 "+trial+" 次":"CAL".equals(role)?"无闪校准 "+trial:"复核环境光");
        long token=gate.token,checkpointStart=now();
        long start;
        try {
            checkpoint(false);
            check();
            start=now();
            if (!gate.dispatchable(token,start,checkpointStart)) throw new Stop("INCOMPLETE","提交授权过期");
        } catch (Stop beforeDispatch) {
            s.permit.cancel();
            log.pending=null;
            throw beforeDispatch;
        }
        Runnable timeout=()->cancel("INCOMPLETE");
        watchdog.postDelayed(timeout,9000);
        try {
            camera.capture(s,reference);
            try (FlashCapture.Frame f=s.frame.get(6,TimeUnit.SECONDS)) {
                s.transfer=s.tx.get(1,TimeUnit.SECONDS);
                s.verify(reference);
                if (speed.e!=0 && (s.exposure!=speed.e || s.skew!=speed.s || s.duration!=speed.duration))
                    throw new IOException("测量参数改变");
                analyze(s,f.image,reference);
                if (now()-start>9*SECOND) throw new Stop("INCOMPLETE","分析超时");
                watchdog.removeCallbacks(timeout);
                if (sync) {
                    s.outcome=decision(false,s.transfer.status,s.transfer.bytes,s.transfer.submit,
                            s.transfer.complete,s.issue,s.profile.optical);
                    if ("full".equals(s.outcome)) full++;
                    if ("partial-cutoff".equals(s.outcome)) partial++;
                    if ("ambient-level".equals(s.outcome)) ambient++;
                    if (s.raw.clipped()>0) clipped++;
                }
                if (publish && stopped==null) camera.publish(s,f);
            }
        } catch (Exception failure) {
            s.permit.cancel();
            s.frame.thenAccept(FlashCapture.Frame::close);
            if (s.scheduled) {
                try { s.transfer=s.tx.get(1,TimeUnit.SECONDS); }
                catch (Exception uncertain) { throw new Stop("USB_ERROR","USB 提交状态未知"); }
            }
            s.issue=failure.toString(); s.outcome="invalid";
            record(s);
            if ("USB_ERROR".equals(s.transfer.status)) throw new Stop("USB_ERROR",s.transfer.detail);
            throw failure;
        } finally {
            s.permit.cancel();
            watchdog.removeCallbacks(timeout);
        }
        record(s);
        if ("USB-error".equals(s.outcome)) throw new Stop("USB_ERROR",s.transfer.detail);
        if ("unknown".equals(s.outcome)) throw new Stop("INVALID_EVIDENCE","饱和导致覆盖不可判定");
        if (sync) {
            misses="timing-failed".equals(s.outcome)?misses+1:0;
            if (misses>=2) throw new Stop("UNSAFE_TIMING","连续两次时序错误");
        }
        return s;
    }

    private void record(FlashShot s) throws Exception {

        log.record(s,s.issue);
        try { log.evidence(s); }
        catch (Exception ex) { throw new Stop("SAVE_FAILED",ex.toString()); }
        checkpoint(false);
    }

    private void analyze(FlashShot s,Image image,FlashShot reference) throws Exception {
        Image.Plane plane=image.getPlanes()[0];
        CameraCharacteristics c=camera.owner.lens.characteristics;
        RawLayout.Cfa cfa=Camera2Metering.sensorCfa(c);
        RawLayout layout;
        try { layout=Camera2Metering.layout(image,plane,c,s.result,cfa); }
        catch (IOException ex) { throw new IOException("RAW 传感器模式、有效区域、行距或白电平异常："+ex.getMessage()); }
        ByteBuffer data=plane.getBuffer().asReadOnlyBuffer();
        if (layoutSeen!=null && !layoutSeen.sameSensorArea(layout))
            throw new IOException("RAW 传感器有效区域或 CFA 已改变");
        layoutSeen=layout;
        planeBytes=Math.max(planeBytes,data.remaining());
        FlashRawProfile ref=reference==null?null:reference.raw;
        s.raw=FlashRawProfile.read(data,layout,Camera2Metering.black(c,s.result,cfa,layout.white),
                ref,()->stopped!=null);
        if (ref!=null) s.profile=new FlashRawProfile.Difference(s.raw,ref,s.noise);
        // Startup is routine. Keep its measurements, avoid writing a full
        // extra Bayer plane on every open unless archiving was requested.
        if (archive || (applying==null && samples.add(s.profile==null?s.role:s.profile.optical))) {
            try { log.plane(s,data); }
            catch (IOException ex) { throw new Stop("SAVE_FAILED",ex.toString()); }
        }
    }

    private void calibrate(int count,boolean publish) throws Exception {
        base=null;
        List<FlashShot> cals=new ArrayList<>();
        long[] leads=new long[count];
        double noise=0;
        for (int i=0;i<count;i++) {
            FlashShot s=take("CAL",0,i+1,publish && i==count-1);
            log.visit.optJSONArray("calIds").put(s.id);
            if (s.skew>=0) {
                if (speed.e==0) speed.measured(s.exposure,s.skew,s.duration);
                log.measured(speed);
            }
            if (s.raw.unusableRows!=0) throw new Stop("INVALID_EVIDENCE","无闪基准有整行绿色像素饱和");
            if (!cals.isEmpty() && (cals.get(0).skew!=s.skew || cals.get(0).duration!=s.duration ||
                    cals.get(0).exposure!=s.exposure)) throw new Stop("UNSAFE_TIMING","校准读出参数不稳定");
            if (speed.skip!=null && mode==Mode.SCAN) { log.close("SKIPPED",speed.skip); return; }
            leads[i]=s.start-s.lead;
            for (FlashShot other:cals) {
                if (Math.abs(leads[i]-(other.start-other.lead))>Q) {
                    unstable=true;
                    throw new Stop("UNSAFE_TIMING","预测提前量波动超过 0.5 ms");
                }
                if (!new FlashRawProfile.Difference(s.raw,other.raw,0).stable()) {
                    unstable=true;
                    throw new Stop("INVALID_EVIDENCE","校准环境光不稳定");
                }
                noise=Math.max(noise,s.raw.noise(other.raw));
            }
            cals.add(s);
        }
        Arrays.sort(leads);
        base=cals.get(count-1);
        base.noise=noise;
        base.calibratedLead=leads[count/2];
        set(log.visit,"baselineId",base.id);
        set(log.visit,"calibratedLeadNs",base.calibratedLead);
        set(log.visit,"noise",noise);
        set(log.visit,"spreadNs",leads[count-1]-leads[0]);
        log.evidence(base);
        if (base.skew<0 || camera.previewSkew==null) {
            String why=(base.skew<0?"RAW 拍摄":"预览")+"结果缺少滚动快门偏斜 SENSOR_ROLLING_SHUTTER_SKEW，无法安全引闪";
            camera.owner.flashRefusal=why;
            throw new Stop("UNSAFE_TIMING",why);
        }
        if (camera.previewSkew!=base.skew)
            throw new Stop("UNSAFE_TIMING","预览与 RAW 滚动快门偏斜不一致");
        if (speed.skip==null) for (FlashShot shot:cals) {
            long earliest=shot.lead+base.calibratedLead+(base.exposure+base.skew)/2-speed.bounds.hi*Q;
            if (earliest<=shot.leadArrival) throw new Stop("UNSAFE_TIMING","首帧回调太晚，无法提前调度");
        }
    }

    private void scan() throws Exception {
        for (int i=0;i<route.times.length;i++) {
            visit(policy.grid.get(i),"SCREEN",null);
            if (i+1==Math.min(2,route.times.length) && controls==0) {
                if (gate.reserved==0) throw new Stop("UNSAFE_TIMING","对照快门均无安全引闪区间");
                throw new Stop("CONTROL_FAILED","对照未完整照亮，请检查灯、功率与场景");
            }
        }
        Speed extra=policy.refine();
        if (extra!=null) visit(extra,"REFINE",null);
        for (int block=0;block<3;block++) {
            Speed v=policy.challenger(block);
            if (v==null) break;
            visit(v,"CONFIRM",v.pick(false));
        }
        Speed winner=policy.fastest(true);
        if (winner==null) throw new Stop("NO_CONFIRMED_POINT","没有通过 10/10 的样本");
        Point best=winner.pick(true);
        if (MAX-gate.reserved>=4 && gate.left(now())>=20*SECOND && !winner.neighbors(best.tick).isEmpty())
            visit(winner,"NEIGHBORS",best);
    }

    private void visit(Speed v,String kind,Point selected) throws Exception {
        open(v,kind);
        calibrate(3,false);
        if (v.skip!=null) { checkpoint(false); return; }
        boolean confirm="CONFIRM".equals(kind);
        List<Integer> ticks=confirm?Collections.nCopies(10,selected.tick):
                selected!=null?v.neighbors(selected.tick):v.bounds.ticks(v.req);
        List<Integer> order=new ArrayList<>(ticks);
        if (!confirm) { Collections.reverse(ticks); order.addAll(ticks); }
        List<FlashShot> results=new ArrayList<>();
        for (int i=0;i<order.size();i++) {
            FlashShot s=take("SYNC",order.get(i),confirm?i+1:i/ticks.size()+1,false);
            results.add(s);
            if (confirm && !"full".equals(s.outcome)) break;
        }
        FlashShot drift=take("DRIFT",0,1,false);
        set(log.visit,"driftId",drift.id); set(log.visit,"maxBandDrift",drift.profile.drift);
        if (!drift.profile.stable()) throw new Stop("INVALID_EVIDENCE","环境光漂移");
        check();
        for (FlashShot s:results) {
            boolean pass="full".equals(s.outcome);
            if (confirm) {
                selected.n++; selected.ids.add(s.id); selected.visit=log.visits.length();
                if (pass) selected.full++;
            } else {
                Point p=v.points.computeIfAbsent((int)(s.latency/Q),Point::new);
                if (pass) {
                    p.screen++;
                    if (log.visits.length()<=2) controls++;
                }
            }
        }
        log.close("VALID",null);
        log.summarize(policy,null,null);
        checkpoint(false);
    }
}
