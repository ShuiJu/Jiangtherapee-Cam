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
    private final SharedPreferences prefs;
    private final FlashHistory history;
    final FlashSetup startup=new FlashSetup();
    private final Handler main=new Handler(Looper.getMainLooper());
    private int waiting;
    private boolean retried;
    private String failure;
    private FlashArm applying;
    private long beforeTime,beforeRequest;
    private boolean beforeManual;
    private int beforeIso,beforeFlashIso,beforeTick;
    private Dialog sheet;
    private AlertDialog progress;
    private TextView status,route,shutter,delay,sensitivity,sync,calibrate,scan,connect,disconnect;
    private String message="未连接";
    private FlashScanController running;
    private FlashArm arm;
    private boolean noWinner;
    private CameraEngine.Lens selected;
    private String refusal;
    FlashShot calibration;
    long request;
    int iso,tick;
    boolean archive;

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
            boolean enabled=new FlashHistory(activity).preferred(id)!=null && FlashUsb.available(activity);
            if (FlashSetup.cleanRestart(action,last,verified,enabled,clean)) {
                android.util.Log.i("JCamFlash","Verified launcher restart pid="+pid+" exit="+reason);
                return 0;
            }
        } catch (RuntimeException ignored) { /* retain normal recovery */ }
        return action;
    }

    // Called only on a fresh launch without an explicit captureMode.
    static void launchMode(MainActivity a) {
        FlashHistory h=new FlashHistory(a);
        h.migrate();
        String id=a.getSharedPreferences("preferences",0).getString("lastCameraId","");
        if (h.preferred(id)!=null && FlashUsb.available(a)) a.captureMode=0;
    }

    FlashPanel(MainActivity activity,PowerPanel panel) {
        a=activity; power=panel;
        history=panel.history; prefs=history.prefs; dir=history.dir;
        request=prefs.getLong("request",ns(8)); iso=prefs.getInt("iso",0); tick=prefs.getInt("tick",6);
        if (prefs.contains("beforeTime")) {
            // Recover panel values left by a killed 6I Apply. Opened() always
            // supplies the new camera's own automatic exposure defaults.
            request=prefs.getLong("beforeRequest",ns(8)); iso=prefs.getInt("beforeFlashIso",0);
            tick=prefs.getInt("beforeTick",6);
            prefs.edit().remove("beforeTime").putLong("request",request).putInt("iso",iso).putInt("tick",tick).apply();
        }
        usb=new FlashUsb(a,text->{
            if (running!=null) running.cancel("USB_ERROR");
            disarm("USB 连接已变化");
            message=text;
            update();
        },()->{ startup.reset(); schedule(); });
    }
    private void schedule() {
        main.removeCallbacksAndMessages(null);
        waiting=0;
        if (a.resumed && a.captureMode==0 && arm==null && running==null && !startup.disconnected)
            main.postDelayed(this::activate,450);
    }
    private void activate() {
        if (!a.resumed || a.isDestroyed() || a.engine==null || running!=null || arm!=null ||
                a.captureMode!=0 || usb.waiting() || startup.disconnected) return;
        CameraPower p=a.engine.power;
        CameraPower.Opened o=p.opened;
        if (o==null || o.lens!=power.flashLens || o.lens!=a.lens || o.session==null ||
                !startup.eligible(o,o.physicalRevision,a.captureMode,a.resumed,FlashUsb.available(a))) return;
        if (!a.hasWindowFocus() || !o.previewSeen || !p.current(o) || !a.cameraReady || a.engine.busy ||
                (sheet!=null && sheet.isShowing()) || (p.previewDistance==null && waiting<8)) {
            if (++waiting<=32) main.postDelayed(this::activate,250);
            return;
        }
        selected=power.flashLens;
        refusal=null;
        FlashRoute active=current();
        if (active==null) {
            if (history.enabled(activeKey())!=null) failed(problem());
            return;
        }
        String name=history.enabled(active.key());
        if (name==null) return;
        startup.used(o,active.revision);
        try {
            JSONObject run=history.read(name);
            if (!FlashRunStore.confirmed(run) || !active.same(run.optJSONObject("route"))) {
                failed("扫描记录或通道校验未通过"); return;
            }
            if (!usb.connectPermitted()) { failed("请检查 X3-C 连接和授权"); return; }
            apply(run,run.optJSONObject("best"),true);
        } catch (IOException | JSONException ex) { failed("无法读取已保存的扫描记录"); }
    }
    private void failed(String reason) {
        failure=reason;
        message="主快门仅普通拍摄 · "+reason;
        update();
        if (a.resumed) toast(message);
    }
    private String activeKey() {
        CameraPower.Opened o=a.engine==null?null:a.engine.power.opened;
        if (o==null || o.lens!=power.flashLens || o.session==null || o.stream==null ||
                o.stream.raw==null || o.stream.preview==null || !o.previewSeen) return null;
        return FlashSetup.key(o.lens.openId,o.lens.id,a.engine.power.physical,
                o.stream.raw.toString(),o.stream.preview.toString());
    }
    private void disable() {
        main.removeCallbacksAndMessages(null);
        failure=null;
        CameraPower.Opened o=a.engine==null?null:a.engine.power.opened;
        if (o!=null) startup.used(o,o.physicalRevision);
        if (!history.disable(activeKey())) toast("无法保存关闭状态，请检查存储空间");
    }
    static String shutter(long ns) {
        for (int n:GRID) if (ns==ns(n)) return "1/"+n+" s";
        return String.format(Locale.US,"%.6f ms",ns/1e6);
    }
    static long manualLimit(MainActivity a,CameraEngine.Lens lens) {
        return a.engine==null?lens.maxShutter():CameraPower.manualLimit(a.engine,lens);
    }

    static void pause(MainActivity a) {
        FlashPanel f=a.power==null?null:a.power.flash;
        if (f==null) return;
        f.main.removeCallbacksAndMessages(null);
        f.startup.reset();
        if (f.running!=null) f.running.cancel("CANCELLED");
        f.disarm(null);
        if (f.applying!=null) f.restoreSettings();
        if (f.usb.ready()) { f.usb.release(); f.message="已断开"; }
        if (f.sheet!=null) f.sheet.dismiss();
        if (f.progress!=null) f.progress.dismiss();
        PowerPanel.refresh(a);
    }
    static void destroy(MainActivity a) {
        if (a.power!=null && a.power.flash!=null) a.power.flash.usb.destroy();
    }
    boolean blockShutter() { return running!=null || (sheet!=null && sheet.isShowing()); }

    private boolean matches(FlashArm setting) {
        if (!a.resumed || a.engine==null || a.captureMode!=0 || !a.manual ||
                request!=a.requestedTime || iso!=a.requestedIso) return false;
        CameraPower p=a.engine.power;
        CameraPower.Opened o=p.opened;
        return o!=null && p.current(o) && o.lens==selected && o.lens==a.lens && selected==power.flashLens &&
                setting.matches(o,o.physicalRevision,p.physical,usb.identity(),request,iso,tick);
    }
    boolean armed() {
        return arm!=null && matches(arm) && arm.ready(calibration,a.captureMode,a.manual,a.requestedTime,a.requestedIso);
    }
    String badge() {
        if (armed()) return "X3-C 引闪已启用";
        if (applying!=null) return "X3-C 无闪校准中";
        if (failure!=null) return "引闪未启用 · 普通拍摄";
        if (!usb.ready()) return null;
        return noWinner?"未通过 10/10 · 普通拍摄":"X3-C 已连接 · 未启用";
    }
    void routeChanged() {
        main.removeCallbacksAndMessages(null);
        failure=null;
        startup.reset();
        refusal=null;
        noWinner=false;
        disarm("镜头、通道或模式已改变");
    }
    private void disarm(String why) {
        calibration=null;
        if (arm==null) return;
        FlashArm old=arm;
        arm=null;
        if (running!=null) running.cancel("CANCELLED");
        // Keep a deliberate new exposure. Otherwise undo the temporary manual override.
        if (a.engine!=null && a.engine.power.opened==old.owner && a.manual &&
                a.requestedTime==old.request && a.requestedIso==old.iso) restoreSettings();
        else {
            restorePanel();
            if (a.engine!=null) a.engine.power.appliedNs=0;
        }
        message="主快门引闪已关闭"+(why==null?"":" · "+why);
        if (why!=null && a.resumed) toast(message);
    }
    static void settingsChanged(MainActivity a) {
        FlashPanel f=a.power==null?null:a.power.flash;
        if (f!=null && !f.armed() && (f.arm!=null || f.history.enabled(f.activeKey())!=null)) {
            f.disable();
            f.disarm("快门或 ISO 已改变");
            f.update();
        }
    }

    // True consumes this press even on a failed preflight. Never queue a second, ordinary shot.
    static boolean mainShutter(MainActivity a) {
        FlashPanel f=a.power==null?null:a.power.flash;
        if (f==null || f.arm==null) return false;
        if (f.blockShutter()) return true;
        if (!f.armed()) {
            f.disarm("相机、曝光或 USB 已变化");
            f.update();
            return false;
        }
        if (FlashArm.cooling(FlashCapture.now(),f.usb.lastTransferNs())) {
            android.util.Log.i("JCamFlash","Main press blocked by recycle guard");
            f.toast("闪光灯回电中，请稍后重按快门");
            return true;
        }
        f.start(Mode.SYNC,f.arm,true);
        return true;
    }
    private String problem() {
        if (refusal!=null) return refusal;
        if (a.engine==null || a.engine.busy) return "请等待相机空闲";
        if (!a.cameraReady) return a.cameraUnavailableMessage==null?"请等待相机会话就绪":a.cameraUnavailableMessage;
        if (selected==null || a.engine.power.opened==null || selected!=a.engine.power.opened.lens)
            return "当前入口与所选相机不一致，请切换到兼容的 Camera2 输出";
        if (a.captureMode==7 || a.captureMode==9 || a.captureMode==10 || a.captureMode==11)
            return "请先切换到普通单帧 RAW";
        return FlashRoute.problem(a.engine);
    }
    private FlashRoute current() {
        return problem()==null?new FlashRoute(a.engine):null;
    }
    void configured() {
        if (arm!=null && !armed()) disarm("相机会话或活动镜头已变化");
        if (running==null) { update(); schedule(); }
    }
    private void enable(TextView v,boolean ok) { v.setEnabled(ok); v.setAlpha(ok?1:.45f); }
    private void update() {
        PowerPanel.refresh(a);
        if (sheet==null || !sheet.isShowing()) return;
        String issue=problem();
        CameraPower.Opened o=a.engine==null?null:a.engine.power.opened;
        FlashRoute active=issue==null?new FlashRoute(a.engine):null;
        if (active!=null) {
            iso=active.iso(iso);
            if (!active.accepts(request,iso)) request=active.times[0];
        }
        if (running==null && calibration!=null && (active==null || !active.same(calibration) || calibration.link!=usb.identity()))
            calibration=null;
        String actual=o==null?"相机未就绪":(o.session==null?"NDK":"Camera2")+" · "+o.lens.openId+
                (o.lens.id.equals(o.lens.openId)?"":" → "+o.lens.id)+
                (a.engine.power.physical==null?"":" / 活动 "+a.engine.power.physical)+(o.stream==null?"":" · "+o.stream.format+" / "+o.stream.raw+" · "+o.stream.preview);
        route.setText("已选 "+FlashRoute.label(selected)+"\n当前 "+actual+"\n"+(issue==null?"RAW_SENSOR · 扫描 ISO "+active.minIso+" · 先无闪验证时序":issue));
        status.setText((armed()?"主快门引闪已启用 · 恢复原设置可关闭\n":"")+message);
        shutter.setText("快门　"+shutter(request)); sensitivity.setText("ISO　"+(iso>0?Integer.toString(iso):"—"));
        delay.setText("L　"+tick*.5+" ms");
        boolean ok=issue==null && running==null;
        boolean valid=calibration!=null && calibration.requestedE==request && calibration.iso==iso;
        if (valid) {
            Bounds b=new Bounds(calibration.exposure,calibration.skew);
            valid=b.skip==null && tick>=b.lo && tick<=b.hi;
        }
        enable(sync,ok && valid && usb.ready()); enable(scan,running==null && selected!=null && usb.ready() && !a.engine.busy);
        enable(calibrate,ok); enable(connect,!usb.ready() && !usb.waiting()); enable(disconnect,usb.ready());
    }

    void open() {
        if (running!=null || (sheet!=null && sheet.isShowing())) return;
        message=failure!=null?"仅普通拍摄 · "+failure:usb.ready()?"X3-C 已连接 · 0483:572B":"未连接";
        selected=power.flashLens;
        refusal=null;
        sheet=new Dialog(a,android.R.style.Theme_Material_Dialog_NoActionBar);
        ScrollView scroll=new ScrollView(a);
        LinearLayout body=new LinearLayout(a);
        body.setOrientation(LinearLayout.VERTICAL);
        int pad=power.dp(12);
        body.setPadding(pad,pad,pad,pad);
        scroll.addView(body);
        scroll.setBackground(power.background(0xff171c23,20));
        LinearLayout header=row(body);
        header.addView(power.label("外部引闪",20,0xffffffff),new LinearLayout.LayoutParams(0,-2,1));
        button(header,"完成",v->sheet.dismiss());
        status=power.label("",14,0xffa6ceff); body.addView(status);
        LinearLayout usbRow=row(body);
        connect=button(usbRow,"连接 X3-C",v->{ startup.disconnected=false; startup.reset(); usb.connect(); });
        disconnect=button(usbRow,"断开连接",v->{
            startup.disconnected=true; usb.release(); disarm("USB 已断开");
            message="已断开 · 本次不再自动连接"; update();
        });
        route=power.label("",13,0xffc6d6e6); body.addView(route);
        power.action(body,"选择引闪相机",v->{
            List<CameraEngine.Lens> lenses=new ArrayList<>(a.engine.lenses);
            String[] labels=new String[lenses.size()];
            for (int i=0;i<labels.length;i++) labels[i]=FlashRoute.label(lenses.get(i));
            new AlertDialog.Builder(a).setTitle("选择相机 · 仅切换该入口的输出")
                    .setItems(labels,(d,i)->select(lenses.get(i))).show();
        });
        power.action(body,"切换到兼容的 Camera2 输出",v->select(selected));
        LinearLayout exposure=row(body);
        shutter=button(exposure,"",v->{
            FlashRoute active=current();
            if (active==null) { update(); return; }
            String[] items=new String[active.times.length];
            for (int i=0;i<items.length;i++) items[i]=shutter(active.times[i]);
            new AlertDialog.Builder(a).setTitle("快门").setItems(items,(d,i)->{
                disable(); disarm("快门已改变"); request=active.times[i]; remember();
            }).show();
        });
        sensitivity=button(exposure,"",v->number(false));
        LinearLayout offsets=row(body);
        button(offsets,"− 0.5",v->changeTick(Math.max(0,tick-1)));
        delay=button(offsets,"",v->number(true));
        button(offsets,"+ 0.5",v->changeTick(Math.min(100,tick+1)));
        calibrate=power.action(body,"无闪校准 · 3 帧",v->start(Mode.CAL));
        sync=power.action(body,"同步 DNG · 引闪一次",v->start(Mode.SYNC));
        scan=power.action(body,"自动扫描 · Auto Scan",v->{
            FlashRoute confirmed=current();
            if (!usb.ready() || running!=null) { update(); return; }
            if (confirmed==null) { rejectScan(problem()); return; }
            Object link=usb.identity();
            new AlertDialog.Builder(a)
                .setTitle("确认自动扫描")
                .setMessage(FlashRoute.label(confirmed.opened.lens)+(confirmed.physical==null?"":" · 活动 "+confirmed.physical)+"\n约 4–7 分钟，最多引闪 84 次，间隔至少 2 秒。固定 ISO "+confirmed.minIso+"，暂停高光保护。请固定相机与均匀哑光场景，确认 X3-C 就绪、AD200Pro 手动 1/64，注意过热、过曝与频闪风险。取消无法撤回已提交的闪光。")
                .setNegativeButton("取消",null).setPositiveButton("已确认，开始扫描",(d,i)->{
                    FlashRoute active=current();
                    if (active==null || confirmed.opened!=active.opened || link!=usb.identity() ||
                            !Objects.equals(confirmed.physical,active.physical)) {
                        update(); toast("相机或 USB 已变化，请重新确认"); return;
                    }
                    start(Mode.SCAN);
                }).show();
        });
        LinearLayout history=row(body);
        button(history,"上次扫描结果",v->history());
        button(history,"恢复原设置",v->restore());
        body.addView(power.label("通过 10/10 后自动保存。连接并授权后，打开应用会自动无闪校准。显示「X3-C 引闪已启用」后按主快门引闪一次。恢复原设置可关闭自动启用。固定曝光，暂停高光保护。L 越大，发送越早。",13,0xffc6d6e6));
        CheckBox keep=new CheckBox(a);
        keep.setText("验证存档 · 全部 RAW（至少 4 GiB）");
        keep.setChecked(archive);
        keep.setOnCheckedChangeListener((b,on)->archive=on);
        body.addView(keep);
        power.action(body,"无闪验证 · 每档 5 帧，保存 1 张 DNG",v->start(Mode.MATRIX));
        sheet.setContentView(scroll);
        sheet.setOnDismissListener(d->{ if (arm==null) { calibration=null; schedule(); } });
        sheet.show();
        sheet.getWindow().setLayout(-1,-2);
        update();
    }
    private void select(CameraEngine.Lens lens) {
        if (lens==null || running!=null) return;
        routeChanged();
        message=usb.ready()?"X3-C 已连接 · 0483:572B":"未连接";
        selected=lens;
        refusal=power.flashRoute(lens);
        if (refusal==null) sheet.dismiss();
        else update();
    }

    // Record an ineligible tap without creating a capture or arming the transmitter.
    private void rejectScan(String why) {
        if (selected==null || why==null) { update(); return; }
        if (dir==null || dir.getUsableSpace()<256L*1024*1024) { toast("存储空间不足，无法记录"); return; }
        Gate gate=new Gate(SystemClock.elapsedRealtimeNanos());
        gate.stop();
        int level=a.getSystemService(BatteryManager.class).getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY);
        FlashRunStore log=new FlashRunStore(dir,gate.start,request,iso,tick,usb.deviceName(),level);
        log.resources(level,dir.getUsableSpace(),a.getSystemService(PowerManager.class).getCurrentThermalStatus());
        FlashRunStore.set(log.root,"mode","SCAN");
        FlashRunStore.set(log.root,"route",FlashRunStore.obj("logical",selected.openId,"sensor",selected.id,
                "label",FlashRoute.label(selected)));
        String data=log.snapshot(gate,"PREFLIGHT_FAILED",why,true);
        result(log.root);
        new Thread(()->{
            try { log.write(data,true); }
            catch (IOException ex) { a.runOnUiThread(()->toast("预检记录失败："+ex.getMessage())); }
        },"JCam-flash-preflight").start();
    }

    private LinearLayout row(LinearLayout parent) {
        LinearLayout r=new LinearLayout(a); r.setGravity(Gravity.CENTER_VERTICAL); parent.addView(r); return r;
    }
    private TextView button(LinearLayout parent,String title,View.OnClickListener click) {
        TextView v=power.action(parent,title,click);
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,-2,1);
        lp.setMargins(2,2,2,power.dp(5)); v.setLayoutParams(lp); v.setGravity(Gravity.CENTER);
        return v;
    }
    private void number(boolean offset) {
        FlashRoute active=current();
        if (active==null) { update(); return; }
        int low=active.minIso,high=active.minimum?low:active.maxIso;
        EditText input=new EditText(a);
        input.setInputType(offset?8194:2); input.setText(offset?""+tick*.5:""+iso); input.selectAll();
        new AlertDialog.Builder(a).setTitle(offset?"L（0–50 ms，步进 0.5）":"ISO（"+low+"–"+high+"）")
                .setView(input).setNegativeButton("取消",null).setPositiveButton("确定",(d,i)->{
                    try {
                        double x=Double.parseDouble(input.getText().toString())*(offset?2:1);
                        if (!(x>=(offset?0:low) && x<=(offset?100:high) && x==(int)x)) throw new NumberFormatException();
                        if (offset) changeTick((int)x);
                        else { disable(); disarm("ISO 已改变"); iso=(int)x; remember(); }
                    } catch (NumberFormatException bad) { toast("数值无效"); }
                }).show();
    }
    private void toast(String text) { Toast.makeText(a,text,Toast.LENGTH_LONG).show(); }
    private void changeTick(int value) {
        if (value!=tick) { disable(); disarm("L 已改变"); }
        tick=value; remember();
    }
    private void remember() {
        prefs.edit().putLong("request",request).putInt("iso",iso).putInt("tick",tick).apply();
        update();
    }
    private void start(Mode mode) {
        if (mode==Mode.SYNC && !sync.isEnabled()) return;
        if (mode==Mode.SCAN) disable();
        if (mode!=Mode.SYNC && arm!=null) disarm("已开始新的测量");
        start(mode,arm,false);
    }
    private boolean start(Mode mode,FlashArm setting,boolean main) {
        String issue=problem();
        if (running!=null || !a.resumed || issue!=null || dir==null ||
                (mode==Mode.SYNC && calibration==null) ||
                ((mode==Mode.SCAN || mode==Mode.SYNC || setting!=null) && !usb.ready())) {
            if (main) disarm(issue==null?"请检查 USB 和存储":issue);
            update(); return false;
        }
        if (mode!=Mode.SYNC) calibration=null;
        try { running=new FlashScanController(this,mode,setting,main); }
        catch (RuntimeException ex) {
            if (main) disarm(null);
            toast(ex.getMessage()); update(); return false;
        }
        if (mode==Mode.SCAN) {
            noWinner=false;
            history.beginScan(running.route.key(),running.log.file.getName());
        }
        FlashScanController operation=running;
        String title=main?"主快门 · X3-C 引闪":operation.applying!=null?"启用主快门 · 无闪校准 3 帧":
                mode==Mode.SCAN?"自动扫描":"外部引闪";
        progress=new AlertDialog.Builder(a).setTitle(title).setMessage("准备中")
                .setNegativeButton("取消",null).show();
        progress.setCanceledOnTouchOutside(false);
        Runnable cancel=()->{
            if (running!=operation) return;
            operation.cancel("CANCELLED");
            progress.setMessage("正在停止，已提交的闪光无法撤回");
        };
        progress.setOnCancelListener(d->cancel.run());
        progress.setOnKeyListener((d,key,event)->{
            if (key!=KeyEvent.KEYCODE_BACK) return false;
            if (event.getAction()==KeyEvent.ACTION_DOWN) cancel.run();
            return true;
        });
        progress.getButton(-2).setOnClickListener(v->cancel.run());
        update();
        new Thread(running,"JCam-flash-run").start();
        return true;
    }
    void progress(FlashScanController sender,String msg) {
        if (running==sender && progress!=null) progress.setMessage(msg);
    }
    void finished(FlashScanController sender) {
        if (sender!=running) return;
        running=null;
        if (progress!=null) progress.dismiss();
        boolean ok="COMPLETED".equals(sender.state) && !sender.cancelled();
        if (!ok || sender.mode==Mode.SCAN) calibration=null;
        if ("USB_ERROR".equals(sender.state)) usb.release();
        if (!ok || sender.mode==Mode.SCAN) disarm(null);
        message=state(sender.cancelled() && "COMPLETED".equals(sender.state)?"CANCELLED":sender.state)+
                (sender.reason==null || !sender.reason.matches(".*[一-龥].*")?"":" · "+sender.reason);
        noWinner="NO_CONFIRMED_POINT".equals(sender.state);
        if (ok && sender.mode==Mode.CAL) {
            calibration=sender.calibration;
            Bounds b=new Bounds(calibration.exposure,calibration.skew);
            message="已校准 · "+(b.skip!=null?"无安全区间 · 曝光 "+calibration.exposure+" ns / 偏斜 "+calibration.skew+" ns":"L "+b.lo*.5+"–"+b.hi*.5+" ms");
        }
        if (ok && sender.mode==Mode.SYNC) {
            JSONObject attempt=sender.log.attempts.optJSONObject(0);
            if (!attempt.optBoolean("timingOK") || !"full".equals(attempt.optString("outcome"))) {
                disarm(null);
                calibration=null;
            }
            message=outcome(attempt.optString("outcome"))+" · 饱和 "+attempt.optInt("clipped")+" · "+attempt.optString("dng");
        }
        FlashArm pending=sender.applying;
        if (pending!=null) {
            if (applying!=pending) {
                if (a.resumed) schedule();
                return;
            }
            if (ok && matches(pending) && pending.matches(calibration.owner,calibration.revision,
                    calibration.physical,calibration.link,calibration.requestedE,calibration.iso,tick) &&
                    pending.timing(calibration.duration,calibration.calibratedLead) &&
                    pending.calibrate(calibration,sender.log.attempts.length(),calibration.exposure,
                            calibration.skew,calibration.calibratedLead)) {
                applying=null;
                arm=pending;
                failure=null;
                if (a.getIntent().hasCategory(android.content.Intent.CATEGORY_LAUNCHER)) {
                    long launch=a.getSharedPreferences("preferences",0).getLong("lastNormalCameraLaunchElapsed",-1);
                    prefs.edit().putLong("verifiedLaunch",launch).putInt("verifiedPid",android.os.Process.myPid()).commit();
                }
                message="X3-C 引闪已启用 · "+shutter(request)+" · ISO "+iso+" · L "+tick*.5+" ms";
                if (sheet!=null) sheet.dismiss();
            } else {
                String why=ok?"通道或校准时序与确认值不符":message;
                if (pending.automatic && !retried && !sender.cancelled() && sender.unstable &&
                        sender.log.root.optBoolean("previewRestored") && matches(pending)) {
                    retried=true;
                    toast("环境光或时序波动，请保持稳定，重试一次无闪校准");
                    if (start(Mode.CAL,pending,false)) return;
                }
                restoreSettings();
                failure=why;
                message="主快门仅普通拍摄 · "+why;
            }
        } else if (sender.mainShutter && !armed()) {
            failure=message;
            message+=" · 主快门引闪已关闭";
        }
        if (ok && sender.mode==Mode.SCAN && history.save(sender.log.root)) {
            if (a.resumed && !a.isDestroyed() && a.captureMode==0) {
                apply(sender.log.root,sender.log.root.optJSONObject("best"),true);
                return;
            }
        }
        if (sender.mode==Mode.SCAN && !ok) history.endScan();
        if (!a.resumed || a.isDestroyed()) return;
        update();
        if (sender.mode==Mode.SCAN && !"SAVE_FAILED".equals(sender.state)) result(sender.log.root);
        else toast(message);
    }
    private static String state(String s) {
        switch (s) {
            case "PREFLIGHT_FAILED": return "预检未通过，未引闪";
            case "COMPLETED": return "已完成";
            case "CANCELLED": return "已取消";
            case "NO_CONFIRMED_POINT": return "未通过 10/10，主快门仅普通拍摄";
            case "CONTROL_FAILED": return "对照失败";
            case "USB_ERROR": return "USB 传输失败";
            case "UNSAFE_TIMING": return "时序不安全";
            case "INVALID_EVIDENCE": return "数据无效";
            case "SAVE_FAILED": return "记录失败";
            default: return "未完成";
        }
    }
    private static String outcome(String s) {
        switch (s) {
            case "full": return "完整覆盖";
            case "ambient-level": return "仅环境光";
            case "partial-cutoff": return "部分覆盖";
            case "timing-failed": return "时序失败";
            default: return "覆盖未知";
        }
    }

    private void history() {
        try {
            result(history.read(history.history(activeKey())));
        } catch (Exception e) { toast("没有可读的扫描记录"); }
    }
    private void result(JSONObject run) {
        JSONObject best=run.optJSONObject("best");
        StringBuilder text=new StringBuilder();
        JSONObject channel=run.optJSONObject("route");
        if (channel!=null) text.append(channel.optString("label","相机 "+channel.optString("sensor"))).append('\n');
        boolean confirmed=FlashRunStore.confirmed(run);
        if (confirmed) text.append("最快确认 · ").append(shutter(best.optLong("requestedExposureNs")))
                .append(" · ISO ").append(run.optJSONObject("config").optInt("iso"))
                .append(" · L ").append(best.optInt("tick")*.5).append(" ms · 10/10\n")
                .append("应用后自动无闪校准 3 帧，成功后回到取景。按主快门将引闪一次，请确认灯已回电、方向安全。\n");
        else text.append("没有有效的 10/10 确认点，无法启用主快门引闪。请检查灯、场景和回电后重新扫描。\n");
        if (!run.isNull("reason")) text.append(run.optString("reason")).append('\n');
        if (!run.isNull("pending")) text.append("上次操作中断，提交状态未知\n");
        text.append("饱和帧 ").append(run.optInt("clippedFrames")).append(" · 引闪完成 ")
                .append(run.optJSONObject("budgets").optInt("completed")).append("\nL 毫秒 · 筛选 /2 · 确认（通过/尝试）\n");
        JSONArray shutters=run.optJSONArray("shutters");
        for (int i=0;shutters!=null && i<shutters.length();i++) {
            JSONObject v=shutters.optJSONObject(i);
            text.append("\n").append(shutter(v.optLong("requestedExposureNs"))).append("  ");
            if (!v.isNull("skipReason")) text.append("UNVISITED".equals(v.optString("skipReason"))?"未访问":"无安全时隙");
            JSONArray ticks=v.optJSONArray("ticks");
            for (int k=0;k<ticks.length();k++) {
                JSONObject t=ticks.optJSONObject(k);
                int n=t.optInt("confirmAttempts"),pass=t.optInt("confirmFull");
                text.append(t.optInt("tick")*.5).append("=").append(t.optInt("screenFull")).append("/2");
                if (n>0) text.append(" (").append(pass).append("/").append(n).append(")").append(pass==10?" 已确认":" 失败");
                else if (t.optInt("screenFull")==2) text.append(" 暂定");
                text.append("  ");
            }
        }
        AlertDialog.Builder b=new AlertDialog.Builder(a).setTitle("扫描 · "+state(run.optString("state")))
                .setMessage(text).setNegativeButton("关闭",null);
        if (confirmed) b.setPositiveButton("应用并启用主快门引闪",(d,i)->apply(run,best,false));
        b.show();
    }

    private void apply(JSONObject run,JSONObject best,boolean automatic) {
        if (!usb.ready()) { failed("请先连接 X3-C"); return; }
        if (problem()!=null || running!=null || a.captureMode!=0) { failed("请先选择兼容相机和单帧 DNG"); return; }
        FlashRoute active=current();
        int confirmedIso=run.optJSONObject("config").optInt("iso");
        if (active==null || !active.same(run.optJSONObject("route")) || confirmedIso!=active.minIso ||
                !active.accepts(best.optLong("requestedExposureNs"),confirmedIso)) {
            failed("扫描通道或曝光范围已改变，请重新扫描"); return;
        }
        if (!automatic && !history.save(run)) { toast("无法保存已确认的扫描结果"); return; }
        startup.used(active.opened,active.revision);
        retried=false;
        failure=null;
        disarm(null);
        beforeManual=a.manual; beforeTime=a.requestedTime; beforeIso=a.requestedIso;
        beforeRequest=request; beforeFlashIso=iso; beforeTick=tick;
        request=best.optLong("requestedExposureNs"); iso=confirmedIso; tick=best.optInt("tick");
        JSONObject visit=run.optJSONArray("visits").optJSONObject(best.optInt("visitId")-1);
        applying=new FlashArm(run.optString("runId"),active.opened,active.revision,active.physical,
                usb.identity(),request,iso,tick,best.optLong("actualENs"),best.optLong("skewNs"),
                visit.optLong("frameDurationNs"),best.optLong("calibratedLeadNs"),automatic);
        manual(true,request,iso);
        if (!start(Mode.CAL,applying,false)) {
            restoreSettings();
            failed("校准未开始，请检查相机、USB 和存储");
        }
    }
    private void restore() {
        disable();
        disarm(null);
        message="已恢复原设置 · 此通道自动引闪已关闭";
        update();
    }
    private void restorePanel() {
        request=beforeRequest; iso=beforeFlashIso; tick=beforeTick;
    }
    private void restoreSettings() {
        applying=null;
        restorePanel();
        manual(beforeManual,beforeTime,beforeIso);
    }
    private void manual(boolean on,long time,int sensitivity) {
        calibration=null;
        a.manual=on; a.requestedTime=time; a.requestedIso=sensitivity;
        if (a.engine!=null) {
            a.engine.power.appliedNs=applying!=null ? time : 0;
            a.engine.manualExposure(on,sensitivity,time);
            a.flashRefresh();
        }
        android.util.Log.i("JCamFlash","manual="+on+" ns="+time+" iso="+sensitivity+" tick="+tick);
    }
}
