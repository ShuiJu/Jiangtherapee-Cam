package com.prismraw.camera;

import android.app.*;
import android.content.SharedPreferences;
import android.os.*;
import android.view.*;
import android.widget.*;
import java.io.*;
import java.util.*;
import org.json.*;
import static com.prismraw.camera.FlashScanController.Mode;
import static com.prismraw.camera.FlashScanPolicy.*;

final class FlashPanel {
    final MainActivity a;
    final PowerPanel power;
    final FlashUsb usb;
    final File dir;
    private final FlashHistory history;
    private final Handler main=new Handler(Looper.getMainLooper());
    private final Switch toggle;
    private final TextView status;
    private final Button rescan;
    private AlertDialog progress;
    private FlashScanController running;
    private FlashArm arm;
    private FlashRoute checked;
    private boolean enabled,connectionAttempted;
    private String beforeLens;
    private int beforeLocks;
    private long beforeTime;
    private int beforeIso,beforeEv;

    // The launcher normally offers safe mode on every second start within
    // 60 s. Only discount that offer for a positively identified clean exit
    // of the same verified process. Unknown exits and crash loops keep it.
    static int recovery(Activity activity,int action,long last) {
        if (action!=1 || Build.VERSION.SDK_INT<30 || activity.getIntent().hasExtra("captureMode")) return action;
        SharedPreferences p=activity.getSharedPreferences("flash-sync",0);
        long verified=p.getLong("verifiedLaunch",-1);
        int pid=p.getInt("verifiedPid",0);
        if (last!=verified || pid<=0) return action;
        try {
            List<ApplicationExitInfo> exits=activity.getSystemService(ActivityManager.class)
                    .getHistoricalProcessExitReasons(activity.getPackageName(),0,1);
            if (exits.isEmpty() || exits.get(0).getPid()!=pid) return action;
            int reason=exits.get(0).getReason();
            boolean clean=reason==ApplicationExitInfo.REASON_USER_REQUESTED || reason==ApplicationExitInfo.REASON_LOW_MEMORY;
            String id=activity.getSharedPreferences("preferences",0).getString("lastCameraId","");
            boolean enabled=p.getBoolean("externalFlash",false) && new FlashHistory(activity).preferred(id)!=null && FlashUsb.available(activity);
            if (FlashSetup.cleanRestart(action,last,verified,enabled,clean)) {
                android.util.Log.i("JCamFlash","Verified launcher restart pid="+pid+" exit="+reason);
                return 0;
            }
        } catch (RuntimeException ignored) { /* retain normal recovery */ }
        return action;
    }

    // Called only on a fresh launch without an explicit captureMode.
    static void launchMode(MainActivity a) {
        if (new FlashHistory(a).enabled()) a.captureMode=0;
    }

    FlashPanel(MainActivity activity,PowerPanel panel,Switch toggle,TextView status,Button rescan) {
        a=activity; power=panel; this.toggle=toggle; this.status=status;
        this.rescan=rescan;
        history=panel.history; dir=history.dir;
        enabled=history.enabled() && a.captureMode==0;
        toggle.setChecked(enabled);
        toggle.setOnCheckedChangeListener((v,on)->switchTo(on));
        usb=new FlashUsb(a,this::connectionChanged,()->{
            connectionAttempted=false;
            configureSoon();
        });
        show("等待连接 X3-C");
    }

    boolean enabled() { return enabled; }
    boolean busy() { return running!=null; }
    boolean armed() { return arm!=null && current() && arm.matches(checked.opened,checked.revision,
            checked.physical,usb.identity(),a.requestedTime,a.requestedIso,arm.tick) &&
            arm.ready(a.captureMode,a.exposureLocks==ExposurePriority.MANUAL,a.requestedTime,a.requestedIso); }

    private void show(String text) {
        toggle.setTextColor(enabled?0xffffd272:Ui.FOREGROUND);
        ((View)status.getParent()).setVisibility(enabled?View.VISIBLE:View.GONE);
        if (enabled && !text.contentEquals(status.getText())) StatusNotify.state(a,text);
        status.setText(text);
        refreshRescan();
        ShutterProgress.changed();
    }
    void refreshRescan() {
        boolean visible=FlashSetup.rescanVisible(enabled,arm!=null,current(),busy());
        rescan.setVisibility(visible?View.VISIBLE:View.GONE);
        rescan.setEnabled(visible);
    }
    private void toast(String text) { StatusNotify.warn(a,text); }

    void off() { toggle.setChecked(false); }

    private void switchTo(boolean on) {
        ShutterInput.cancel(a);
        if (on && (busy() || a.engine!=null && (a.engine.busy || a.engine.n7CapturePending || a.engine.burstWriting))) {
            toggle.setChecked(false);
            toast("请等待相机空闲");
            return;
        }
        enabled=on;
        history.enabled(on);
        if (!on) {
            reset();
            usb.release();
            connectionAttempted=false;
            show("");
        } else {
            show("正在准备引闪");
            if (a.lens!=null && a.cameraReady) remember();
            if (a.captureMode!=0) a.singleMode();
            else if (a.engine!=null) a.powerStart();
        }
        PowerPanel.refresh(a);
    }

    private void remember() {
        beforeLens=a.lens.id; beforeLocks=a.exposureLocks;
        beforeTime=beforeLocks==ExposurePriority.ISO ? a.currentTime : a.requestedTime;
        beforeIso=beforeLocks==ExposurePriority.SHUTTER ? a.currentIso : a.requestedIso;
        beforeEv=a.evIndex;
    }

    private void manual(int locks,long time,int iso) {
        a.exposureLocks=locks; a.requestedTime=time; a.requestedIso=iso;
        a.engine.power.appliedNs=arm==null?0:time;
        LiveExposure.submit(a,false);
        a.flashRefresh();
    }

    private void disarm() {
        checked=null;
        arm=null;
        if (beforeLens!=null && a.engine!=null && a.lens!=null && beforeLens.equals(a.lens.id)) {
            a.evIndex=beforeEv;
            a.engine.setEv(beforeEv);
            manual(beforeLocks,beforeTime,beforeIso);
        }
        beforeLens=null;
    }

    private void reset() {
        main.removeCallbacksAndMessages(null);
        if (running!=null) running.cancel("CANCELLED");
        if (progress!=null) progress.dismiss();
        disarm();
    }

    void routeChanged() {
        // Keep the pre-switch exposure across the automatic Camera2 reopen.
        if (arm!=null || running!=null || checked!=null) reset();
        if (beforeLens!=null && !beforeLens.equals(a.lens.id)) beforeLens=null;
        show("正在准备引闪");
    }

    private void connectionChanged(String text) {
        if (!usb.ready()) {
            if (running!=null) running.cancel("USB_ERROR");
            if (checked!=null) disarm();
            if (!usb.attached()) connectionAttempted=false;
        }
        show(text);
        configureSoon();
    }

    private boolean current() {
        if (!enabled || checked==null || !a.resumed || a.captureMode!=0 || a.engine==null || !usb.ready()) return false;
        CameraPower p=a.engine.power;
        return p.current(checked.opened) && checked.opened.lens==a.lens &&
                checked.revision==checked.opened.physicalRevision && Objects.equals(checked.physical,p.physical);
    }

    void configureSoon() {
        main.removeCallbacksAndMessages(null);
        if (enabled && a.resumed && !a.isDestroyed()) main.post(this::configure);
    }

    private void configure() {
        if (!enabled || !a.resumed || a.isDestroyed() || a.captureMode!=0 || a.engine==null) return;
        if (checked!=null && !current()) reset();
        if (busy() || current()) return;
        CameraPower p=a.engine.power;
        CameraPower.Opened o=p.opened;
        if (!a.cameraReady || !p.current(o) || o.lens!=a.lens || a.engine.busy) return;
        if (!usb.ready() && !usb.waiting() && !connectionAttempted) {
            if (usb.attached()) {
                connectionAttempted=true;
                usb.connect();
            } else {
                show("等待连接 X3-C");
                // Attach broadcasts are not delivered to all foreground apps.
                main.postDelayed(this::configure,1500);
            }
        }
        if (!p.flashPinned) { show("当前镜头不支持外部引闪"); return; }
        if (!o.previewSeen) return;
        String issue=FlashRoute.problem(a.engine);
        if (issue!=null) { power.flashUnavailable(issue); return; }
        if (!usb.ready() || dir==null) {
            if (dir==null) show("无法访问引闪记录");
            return;
        }
        FlashRoute active=new FlashRoute(a.engine);
        String name=history.history(active.key());
        if (name!=null) {
            try {
                JSONObject run=history.read(name);
                if (apply(active,run)) return;
            } catch (IOException | JSONException ex) {
                android.util.Log.w("JCamFlash","Cannot read "+name,ex);
            }
        }
        checked=active;
        show("按快门开始校准 · 固定机位 · 1/64 · 最多 84 闪");
    }

    private boolean apply(FlashRoute active,JSONObject run) {
        if (!FlashRunStore.confirmed(run) || !active.same(run.optJSONObject("route"))) return false;
        JSONObject best=run.optJSONObject("best");
        JSONObject visit=run.optJSONArray("visits").optJSONObject(best.optInt("visitId")-1);
        FlashArm saved=new FlashArm(run.optString("runId"),active.opened,active.revision,active.physical,
                usb.identity(),best.optLong("requestedExposureNs"),run.optJSONObject("config").optInt("iso"),
                best.optInt("tick"),best.optLong("actualENs"),best.optLong("skewNs"),
                visit.optLong("frameDurationNs"),best.optLong("calibratedLeadNs"));
        if (!saved.valid() || saved.iso!=active.minIso || !active.accepts(saved.request,saved.iso)) return false;
        checked=active;
        if (!current()) { configureSoon(); return true; }
        if (beforeLens==null) remember();
        arm=saved;
        manual(ExposurePriority.MANUAL,arm.request,arm.iso);
        if (a.getIntent().hasCategory(android.content.Intent.CATEGORY_LAUNCHER)) {
            long launch=a.getSharedPreferences("preferences",0).getLong("lastNormalCameraLaunchElapsed",-1);
            history.prefs.edit().putLong("verifiedLaunch",launch).putInt("verifiedPid",android.os.Process.myPid()).apply();
        }
        show("X3-C 引闪就绪");
        return true;
    }

    static String shutter(long ns) {
        for (int n:GRID) if (ns==ns(n)) return "1/"+n+" s";
        return String.format(Locale.US,"%.6f ms",ns/1e6);
    }
    static long manualLimit(MainActivity a,CameraEngine.Lens lens) {
        return a.engine==null?lens.maxShutter():CameraPower.manualLimit(a.engine,lens);
    }

    static void pause(MainActivity a) {
        if (a.power==null) return;
        FlashPanel f=a.power.flash;
        f.reset();
        // Android's USB permission dialog can pause the activity. A grant only
        // schedules foreground qualification. OFF always revokes the ticket.
        if (!f.usb.waiting()) {
            if (f.usb.ready()) f.connectionAttempted=false;
            f.usb.release();
        }
        PowerPanel.refresh(a);
    }

    static void destroy(MainActivity a) {
        if (a.power!=null) a.power.flash.usb.destroy();
    }

    static void settingsChanged(MainActivity a) {
        FlashPanel f=a.power.flash;
        if (f.arm!=null && !f.armed()) f.manual(ExposurePriority.MANUAL,f.arm.request,f.arm.iso);
    }

    // A press is consumed whenever the switch is on. No ordinary fallback,
    // delayed press, automatic retry or optical test of a photograph.
    boolean canShoot() {
        return !busy() && armed() && a.cameraReady && !a.engine.busy &&
                !FlashArm.cooling(FlashCapture.now(),usb.lastTransferNs()) && FlashRoute.problem(a.engine)==null;
    }

    static boolean mainShutter(MainActivity a) {
        FlashPanel f=a.power.flash;
        if (!f.enabled) return false;
        boolean available=!f.busy() && f.current() && a.cameraReady && !a.engine.busy &&
                FlashRoute.problem(a.engine)==null;
        boolean cooling=f.arm!=null && FlashArm.cooling(FlashCapture.now(),f.usb.lastTransferNs());
        switch (FlashSetup.press(f.enabled,available,f.checked!=null && f.arm==null,f.armed(),cooling)) {
            case ORDINARY: return false;
            case BLOCK:
                if (cooling) f.toast("闪光灯回电中，请稍后重按快门");
                else if (!f.busy()) {
                    f.toast(f.status.getText().toString());
                    f.configureSoon();
                }
                break;
            case SCAN: f.start(Mode.SCAN); break;
            case SYNC: f.start(Mode.SYNC); break;
        }
        return true;
    }

    private void start(Mode mode) {
        FlashScanController op;
        try { op=new FlashScanController(this,mode,mode==Mode.SCAN?null:arm); }
        catch (RuntimeException ex) { toast(ex.getMessage()); configureSoon(); return; }
        if (!current() || op.route.opened!=checked.opened || op.route.revision!=checked.revision ||
                !Objects.equals(op.route.physical,checked.physical)) { configureSoon(); return; }
        running=op;
        refreshRescan();
        ShutterProgress.changed();
        if (mode==Mode.SCAN) {
            history.beginScan(op.route.key(),op.log.file.getName());
            progress=new AlertDialog.Builder(a).setTitle("自动校准 · 最多 84 闪")
                    .setMessage("请对准均匀哑光表面，固定相机，手动 1/64，注意回电与过热")
                    .setNegativeButton("取消",null).show();
            progress.setCanceledOnTouchOutside(false);
            progress.setOnCancelListener(d->op.cancel("CANCELLED"));
            progress.getButton(-2).setOnClickListener(v->{
                op.cancel("CANCELLED");
                progress.setMessage("正在停止，已提交的闪光无法撤回");
            });
        } else show("X3-C 拍摄中");
        new Thread(op,"JCam-flash-run").start();
    }

    void rescan() {
        if (!FlashSetup.rescanVisible(enabled,arm!=null,current(),busy())) {
            configureSoon();
            return;
        }
        start(Mode.SCAN);
    }

    void progress(FlashScanController sender,String msg) {
        if (running==sender && progress!=null) progress.setMessage(msg);
    }

    void released(FlashScanController sender,FlashShot shot) {
        if (sender!=running || sender.mode!=Mode.SYNC || sender.cancelled()) return;
        running=null;
        refreshRescan();
        if (!enabled || !a.resumed || a.isDestroyed()) return;
        android.util.Log.d("RawTime","syncReady "+FlashCapture.now());
        if (shot.issue!=null || !"FIRED".equals(shot.transfer.status)) toast("引闪时序未命中");
        if (armed()) show("X3-C 引闪就绪");
        configureSoon();
        PowerPanel.refresh(a);
    }

    void finished(FlashScanController sender) {
        if (sender!=running) return;
        running=null;
        refreshRescan();
        if (progress!=null) { progress.dismiss(); progress=null; }
        boolean ok="COMPLETED".equals(sender.state) && !sender.cancelled();
        if (sender.mode==Mode.SCAN) {
            if (ok) ok=history.save(sender.log.root);
            if (!ok) history.endScan();
            checked=null;
        }
        if ("USB_ERROR".equals(sender.state)) {
            usb.release();
            connectionAttempted=false;
        }
        if (!enabled || !a.resumed || a.isDestroyed()) return;
        if (!ok) {
            if (sender.route.opened.flashRefusal!=null && a.engine.power.opened==sender.route.opened)
                power.flashUnavailable(sender.route.opened.flashRefusal);
            else toast(sender.cancelled()?"已取消":sender.reason==null?"未完成，请重试":sender.reason);
        } else if (sender.mode==Mode.SYNC && !sender.log.attempts.optJSONObject(0).optBoolean("timingOK"))
            toast("引闪时序未命中");
        if (armed()) show("X3-C 引闪就绪");
        configureSoon();
        PowerPanel.refresh(a);
    }
}
