package com.prismraw.camera;

import android.app.Dialog;
import android.content.SharedPreferences;
import android.graphics.RectF;
import android.view.*;
import android.widget.*;
import java.util.*;
import java.util.function.Consumer;
import static com.prismraw.camera.CaptureBudget.*;
import static com.prismraw.camera.RawOutputCatalog.*;
import static com.prismraw.camera.CameraEngine.Lens;

/** Main-thread presentation and selection. Session identity is published from the camera worker. */
final class PowerPanel {
    private final MainActivity a;
    private final SharedPreferences prefs;
    private final TextView focus;
    private ExposureMetering.Options options;
    private PowerInventory inventory;
    private String planRefusal;
    private int visibleMode;
    private Target target;
    private Dialog sheet;
    private DualIsoPanel isoPanel;
    final FlashPanel flash;
    final FlashHistory history;

    static void install(MainActivity a,LinearLayout top,LinearLayout bottom) {
        android.content.Context app=a.getApplicationContext();
        CaptureLifecycle.observer=frames->Processing.begin(app,frames==1 ? ProcessingModel.Kind.RAW :
                ProcessingModel.Kind.BURST,ProcessingModel.Stage.CAPTURE);
        a.power=new PowerPanel(a,top,bottom);
    }

    private PowerPanel(MainActivity activity,LinearLayout top,LinearLayout bottom) {
        a=activity;
        prefs=a.getSharedPreferences("preferences",0);
        history=new FlashHistory(a);
        history.migrate();
        options=ExposureMetering.Options.load(Camera2Metering.preferences(prefs));
        PowerInventory.extended=prefs.getBoolean("power.extended",false);
        top.setPadding(dp(6),0,dp(6),0);
        top.setBaselineAligned(false);
        Button mode=(Button)top.getChildAt(0);
        mode.setSingleLine();
        mode.setPadding(dp(3),0,dp(3),0);
        mode.setAutoSizeTextTypeUniformWithConfiguration(10,14,1,android.util.TypedValue.COMPLEX_UNIT_SP);
        mode.setLayoutParams(new LinearLayout.LayoutParams(0,dp(48),1.0f));
        Switch toggle=new Switch(a);
        toggle.setText("外部引闪");
        toggle.setTextSize(12);
        toggle.setTextColor(Ui.FOREGROUND);
        toggle.setSwitchPadding(dp(4));
        toggle.setSingleLine();
        toggle.setGravity(Gravity.CENTER_VERTICAL);
        toggle.setPadding(dp(8),0,dp(6),0);
        toggle.setBackground(Ui.ripple(a,0xff242424,Ui.RADIUS));
        top.addView(toggle,1,new LinearLayout.LayoutParams(0,dp(48),1.38f));
        Button settings=Ui.button(a,"拍摄设置",false,true,v->open());
        settings.setSingleLine();
        settings.setPadding(dp(4),0,dp(4),0);
        settings.setAutoSizeTextTypeUniformWithConfiguration(10,14,1,android.util.TypedValue.COMPLEX_UNIT_SP);
        top.addView(settings,2,new LinearLayout.LayoutParams(0,dp(48),.80f));
        for (int i=1;i<top.getChildCount();i++) {
            LinearLayout.LayoutParams lp=(LinearLayout.LayoutParams)top.getChildAt(i).getLayoutParams();
            lp.leftMargin=dp(4);
        }
        TextView status=Ui.text(a,"",13,0xffffd272);
        status.setGravity(Gravity.CENTER);
        status.setMinHeight(dp(26));
        status.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        Button rescan=Ui.button(a,"重新扫描",false,true,null);
        rescan.setTextSize(12);
        rescan.setSingleLine(true);
        rescan.setPadding(dp(9),0,dp(9),0);
        LinearLayout statusRow=Ui.row(a);
        statusRow.setPadding(dp(6),0,dp(6),0);
        statusRow.addView(status,new LinearLayout.LayoutParams(0,dp(48),1));
        statusRow.addView(rescan,new LinearLayout.LayoutParams(-2,dp(42)));
        bottom.addView(statusRow,1);
        flash=new FlashPanel(a,this,toggle,status,rescan);
        rescan.setOnClickListener(v->flash.rescan());
        focus=Ui.text(a,"",13,Ui.FOREGROUND);
        focus.setGravity(Gravity.CENTER);
        focus.setMinHeight(dp(32));
        bottom.addView(focus,2);
        focus.setVisibility(View.GONE);
        focus.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        focus.setOnClickListener(v->{
            if (target!=null && a.engine!=null && a.cameraReady) a.engine.power.resetTarget(target);
        });
        update();
        a.grid.addOnLayoutChangeListener((v,l,t,r,b,ol,ot,or,ob)->{
            if (target!=null) target.draw();
        });
    }

    int dp(int value) { return Math.round(value*a.getResources().getDisplayMetrics().density); }

    private void update() {
        if (a.engine!=null) {
            a.engine.power.options=options;
            a.engine.power.external=flash.enabled();
            a.engine.power.clipping=RawClipping.enabled(prefs.getAll());
        }
        if (a.isoButton!=null && a.lens!=null) {
            boolean locked=flash.enabled();
            boolean adjustable=a.cameraReady && !locked && a.lens.manual();
            a.isoButton.setEnabled(adjustable && !options.forceBaseIso);
            a.timeButton.setEnabled(adjustable);
            a.autoButton.setEnabled(!locked);
            boolean ev=!LiveExposure.fixed(a);
            a.evButton.setEnabled(ev);
            a.evButton.setAlpha(ev ? 1f : .45f);
            a.isoButton.setAlpha(locked || options.forceBaseIso ? .45f : 1f);
            if ("ISO".equals(a.parameter)) a.slider.setEnabled(adjustable && !options.forceBaseIso);
            else if ("EV".equals(a.parameter)) a.slider.setEnabled(a.cameraReady && ev);
            else if (locked && !"FOCUS".equals(a.parameter)) a.slider.setEnabled(false);
        }
        if (flash!=null) flash.refreshRescan();
    }

    static void refresh(MainActivity a) { if (a.power!=null) a.power.update(); }
    void physicalChanged() {
        flash.configureSoon();
        if (isoPanel!=null) isoPanel.refresh();
    }
    static void pause(MainActivity a) {
        if (a.power==null || a.power.sheet==null) return;
        if (a.power.isoPanel!=null) a.power.isoPanel.close();
        a.power.sheet.dismiss();
    }
    static boolean isoLocked(MainActivity a) {
        return a.power!=null && (a.power.flash.enabled() && !"FOCUS".equals(a.parameter) ||
                a.power.options.forceBaseIso && "ISO".equals(a.parameter));
    }
    static void manual(MainActivity a) {
        if (a.power!=null) {
            a.power.clear();
            a.power.focus.setText("手动对焦");
            a.power.focus.setTextColor(0xfff7fafc);
            a.power.focus.setVisibility(View.VISIBLE);
        }
    }

    void clear() {
        target=null;
        focus.setVisibility(View.GONE);
        a.grid.clearFocusMark();
    }
    static void clear(MainActivity a) { if (a.power!=null) a.power.clear(); }

    final class Target implements Consumer<Boolean> {
        final CameraPower.Opened owner;
        final float x,y,u,v;
        final int version;
        int color;
        Target(CameraPower.Opened o,float px,float py,float x,float y) {
            owner=o;
            this.x=x; this.y=y;
            version=a.focusTapVersion;
            RectF bounds=a.grid.imageBounds;
            u=(px-bounds.left)/bounds.width();
            v=(py-bounds.top)/bounds.height();
        }
        @Override public void accept(Boolean result) { show(PointAfController.State.IDLE,false); }
        void show(PointAfController.State state,boolean tracking) {
            a.runOnUiThread(()->{
                if (target!=this || a.engine==null || a.engine.power.opened!=owner ||
                        a.engine.requestedOpen!=owner.request || !a.resumed || a.manualFocus ||
                        a.focusTapVersion!=version) return;
                color=state==PointAfController.State.FOCUSED ? 0xff83e5a9 :
                        state==PointAfController.State.SEARCHING ? 0xffffd176 : 0xffff918a;
                boolean unavailable=state==PointAfController.State.IDLE;
                if (unavailable) a.grid.clearFocusMark(); else draw();
                focus.setText(CameraAdvice.af(state,tracking,false)+(unavailable ? "" : " · 清除"));
                focus.setTextColor(color);
                if (unavailable) color=0;
                focus.setVisibility(View.VISIBLE);
            });
        }
        void clearIfCurrent() {
            if (target==this && a.focusTapVersion==version) clear();
        }
        void draw() {
            RectF b=a.grid.imageBounds;
            if (target==this && color!=0 && !b.isEmpty())
                a.grid.showFocus(b.left+u*b.width(),b.top+v*b.height(),color,0);
        }
    }

    static boolean tap(MainActivity a,float px,float py,float x,float y) {
        PowerPanel panel=a.power;
        if (a.manualFocus) { manual(a); return true; }
        CameraPower.Opened o=a.engine.power.opened;
        if (o==null || o.session==null) return false; // Keep the existing native AF trigger.
        if (!a.resumed || o.lens!=a.lens || o.request!=a.engine.requestedOpen) return true;
        Target t=panel.new Target(o,px,py,x,y);
        panel.target=t;
        a.engine.focusAt(a.lens,x,y,o.stream.preview==null ? 1 :
                (float)o.stream.preview.getWidth()/o.stream.preview.getHeight(),t);
        return true;
    }

    static int connect(MainActivity a) {
        PowerPanel p=a.power;
        a.engine.power.ui=p;
        p.update();
        p.inventory=new PowerInventory(a,p.prefs);
        p.visibleMode=a.captureMode;
        Resources resources=PowerInventory.resources(a);
        Job single=p.job(0);
        a.engine.lenses.removeIf(lens->!p.inventory.visible(lens,single,resources));
        if (a.engine.lenses.isEmpty()) return 0;
        return p.inventory.initial(CameraCatalog.initialCamera(a.engine.lenses));
    }

    private Job job(int mode) {
        return PowerInventory.job(mode,mode==10 || mode==11 ? a.powerFrames(mode) : 1,
                mode==10 && DngFirst.enabled(a));
    }

    private static String refusal(Selection s) {
        return s.rejected.isEmpty() ? CameraAdvice.reason(s.reason) : CameraAdvice.verdict(s.rejected.get(0).admission);
    }

    static String modeProblem(MainActivity a,int mode,String cameraProblem) {
        if (cameraProblem!=null && (a.power==null || cameraProblem!=a.power.planRefusal))
            return cameraProblem;
        if (a.lens==null || a.power.inventory==null) return "等待镜头就绪";
        Selection s=a.power.inventory.pick(a.lens,a.power.job(mode),false,PowerInventory.resources(a));
        return s.chosen==null ? refusal(s) : null;
    }

    // Only an explicit tap on the live, unchanged automatic lens is redundant.
    // Leave manual resets, retries, output changes and lifecycle opens alone.
    static boolean keepLens(MainActivity a,int index) {
        CameraEngine e=a.engine;
        if (index!=a.selectedIndex || a.captureMode!=0 || !a.cameraReady || e==null ||
                a.manualFocus || a.exposureLocks!=0 || a.evIndex!=0 || a.power.target!=null ||
                a.power.flash.enabled() || e.power.flashPinned || e.busy || e.n7CapturePending) return false;
        CameraPower.Opened o=e.power.opened;
        return o!=null && o.previewSeen && o.session!=null && !o.jpeg && o.request==e.requestedOpen &&
                o.lens==a.lens && o.output==a.sensorOutput && e.power.desired!=null &&
                PowerInventory.matches(e.power.desired,o);
    }

    static boolean reopen(MainActivity a,int next) {
        if (a.captureMode==next) return !a.cameraReady && a.power.planRefusal!=null;
        if (next!=0) a.power.flash.off();
        return true;
    }

    static int plan(MainActivity a) { return a.power.plan(); }

    private int plan() {
        flash.routeChanged();
        planRefusal=null;
        CameraPower p=a.engine.power;
        p.desired=null;
        p.backend=null;
        p.flashPinned=false;
        int mode=a.captureMode;
        if (mode!=visibleMode) {
            visibleMode=mode;
            a.rebuildLenses();
        }
        if (mode==7 || mode==9) return 0;
        Job job=job(mode);
        Resources available=PowerInventory.resources(a);
        boolean external=mode==0 && flash.enabled();
        Selection result=inventory.pick(a.lens,job,external,available);
        if (external && result.chosen==null) {
            // Keep a native preview and the switch accessible on unsupported lenses.
            result=inventory.pick(a.lens,job,false,available);
        } else p.flashPinned=external;
        Candidate c=result.chosen;
        if (c==null) {
            planRefusal="该镜头无法使用当前输出 · "+refusal(result);
            a.state(planRefusal,false);
            return -1;
        }
        a.lens=inventory.lenses.get(c.lens.route);
        a.selectedIndex=a.engine.lenses.indexOf(a.lens);
        a.sensorOutput=inventory.outputs.get(c.stream);
        p.backend=c.lens.route.openingBackend;
        p.desired=c;
        android.util.Log.i("JCamCamera","RAW route="+a.lens.routeId()+" "+p.backend+" "+c.stream.geometry.raw+
                " preview="+c.stream.geometry.preview+" external="+p.flashPinned);
        return 1;
    }

    static boolean retry(MainActivity a) {
        if (a.engine==null || !a.resumed || a.engine.power.desired==null || !a.hasWindowFocus()) return false;
        PowerPanel p=a.power;
        p.inventory.reject(a.engine.power.desired,false);
        a.rebuildLenses();
        if (p.inventory.pick(a.lens,p.job(a.captureMode),false,PowerInventory.resources(a)).chosen==null)
            return false;
        a.powerStart();
        return true;
    }

    void flashUnavailable(String reason) {
        CameraPower p=a.engine.power;
        if (!p.flashPinned || p.desired==null) return;
        inventory.reject(p.desired,true);
        android.util.Log.w("JCamFlash",reason);
        a.powerStart();
    }

    static void configured(MainActivity a) {
        a.power.clear();
        a.power.update();
        a.power.flash.configureSoon();
    }

    static String problem(MainActivity a) {
        CameraPower p=a.engine.power;
        if (a.engine.n7StreamProblem!=null) return a.engine.n7StreamProblem;
        CameraPower.Opened o=p.opened;
        if (o==null || o.request!=a.engine.requestedOpen || p.desired==null ||
                !PowerInventory.matches(p.desired,o)) return "请重新选择连拍输出";
        if (a.captureMode==11 && !CameraCatalog.supportsNight(o.lens,o.stream)) return "当前组合不支持夜景";
        Decision d=CaptureBudget.evaluate(a.power.job(a.captureMode),
                PowerInventory.geometry(o.lens,o.stream,o.depth,0),PowerInventory.resources(a));
        return d.accepted() ? null : CameraAdvice.verdict(d);
    }

    static boolean hold(MainActivity a) {
        if (a.power!=null && a.power.flash.busy()) return true;
        if (a.engine==null || !a.cameraReady) return false;
        PowerPanel p=a.power;
        CameraPower power=a.engine.power;
        int mode=a.powerShotMode();
        // Applied flash requests explicitly set sensor exposure and suspend ambient metering.
        if (p.flash.enabled()) return false;
        String why=RawTransaction.problem(power.opened,p.options,mode,a.exposureLocks==ExposurePriority.MANUAL);
        if (why==null && (mode==10 || mode==11)) why=problem(a);
        if (why!=null) { p.toast(why+"。请在拍摄设置中调整"); return true; }
        return false;
    }

    static boolean outputs(MainActivity a) {
        if (!a.power.flash.enabled() && a.captureMode!=10 && a.captureMode!=11) return false;
        a.power.toast("当前模式自动选择 RAW 输出");
        return true;
    }

    static void filterOutputs(MainActivity a,Lens lens,List<CameraCatalog.Output> choices) {
        a.power.inventory.filter(lens,choices,a.power.job(a.captureMode));
    }

    static boolean visible(MainActivity a,Lens lens) {
        return a.power.inventory.visible(lens,a.power.job(a.captureMode),PowerInventory.resources(a));
    }

    private void toast(String text) { Toast.makeText(a,text,Toast.LENGTH_LONG).show(); }
    void measurement(String text) { toast(text); }

    TextView label(String value,int sp,int color) {
        TextView t=new TextView(a);
        t.setText(value);
        t.setTextSize(sp);
        t.setTextColor(color);
        t.setLineSpacing(dp(2),1);
        t.setPadding(dp(12),dp(8),dp(12),dp(8));
        return t;
    }

    private void section(LinearLayout root,String value) {
        TextView title=label(value,16,0xffa6ceff);
        title.setTypeface(android.graphics.Typeface.DEFAULT_BOLD);
        title.setPadding(dp(12),dp(20),dp(12),dp(8));
        root.addView(title);
    }

    private void open() {
        if (flash.busy()) return;
        if (sheet!=null && sheet.isShowing()) return;
        Dialog dialog=sheet=new Dialog(a,android.R.style.Theme_Material_Dialog_NoActionBar);
        ScrollView scroll=new ScrollView(a);
        LinearLayout body=new LinearLayout(a);
        body.setOrientation(LinearLayout.VERTICAL);
        body.setPadding(dp(16),dp(14),dp(16),dp(24));
        scroll.addView(body);
        scroll.setBackground(Ui.shape(a,0xff171c23,16));
        LinearLayout header=new LinearLayout(a);
        TextView title=label("拍摄设置",20,0xffffffff);
        header.addView(title,new LinearLayout.LayoutParams(0,-2,1));
        TextView close=label("完成",16,0xffa6ceff);
        close.setGravity(Gravity.CENTER);
        close.setMinHeight(dp(48));
        close.setBackground(Ui.ripple(a,0x00000000,Ui.RADIUS));
        close.setOnClickListener(v->dialog.dismiss());
        header.addView(close);
        body.addView(header);
        section(body,"曝光保护");
        RadioGroup group=new RadioGroup(a);
        String[] names={"标准","高光优先","严格高光保护"};
        for (ExposureMetering mode:ExposureMetering.values()) {
            RadioButton b=new RadioButton(a);
            b.setId(View.generateViewId());
            b.setTag(mode);
            b.setText(names[mode.ordinal()]);
            b.setTextColor(0xfff2f5fa);
            b.setMinHeight(dp(48));
            group.addView(b);
            if (options.mode==mode) group.check(b.getId());
        }
        body.addView(group);
        Switch iso=new Switch(a);
        iso.setText("锁定指定 ISO");
        iso.setMinHeight(dp(48));
        iso.setTextColor(0xfff2f5fa);
        iso.setChecked(options.forceBaseIso);
        body.addView(iso);
        isoPanel=new DualIsoPanel(a,prefs,body,iso);
        Switch assist=new Switch(a);
        assist.setText("闪光灯辅助对焦");
        assist.setMinHeight(dp(48));
        assist.setTextColor(0xfff2f5fa);
        assist.setChecked(prefs.getBoolean(PhoneAssist.PREF,true));
        assist.setOnCheckedChangeListener((v,on)->prefs.edit().putBoolean(PhoneAssist.PREF,on).apply());
        body.addView(assist);
        section(body,"Nano 实验性选项");
        LinearLayout motionCard=Ui.column(a);
        motionCard.setBackground(Ui.shape(a,0xff1e252e,Ui.RADIUS));
        motionCard.setPadding(dp(12),dp(6),dp(12),dp(10));
        Switch motion=new Switch(a);
        motion.setText("Nano 运动加权（实验性）");
        motion.setMinHeight(dp(48));
        motion.setTextColor(0xfff2f5fa);
        motion.setBackground(Ui.ripple(a,0x00000000,Ui.RADIUS));
        motion.setTag("n7_motion_weighting_switch");
        boolean motionOn=prefs.getBoolean(MotionWeightingStatus.PREF_ENABLED,false);
        motion.setChecked(motionOn);
        motionCard.addView(motion);
        TextView motionDesc=label("仅作用于下次 Nano 连拍：按运动与帧间残差动态降权运动区域，缓解重影；默认关闭，不影响夜景与单帧。",12,0xff9eb0c4);
        motionDesc.setPadding(0,0,0,dp(6));
        motionCard.addView(motionDesc);
        TextView motionState=label("",12,motionOn ? 0xffa6ceff : 0xff8a99aa);
        motionState.setPadding(0,0,0,dp(2));
        motionState.setTag("n7_motion_weighting_state");
        TextView motionDiag=label(MotionWeightingStatus.formatLastRecord(
                prefs.getString(MotionWeightingStatus.PREF_LAST_SUMMARY,"")),12,0xffc9d7e6);
        motionDiag.setPadding(0,0,0,0);
        motionDiag.setTag("n7_motion_weighting_diag");
        Runnable refreshMotion=()->{
            boolean on=motion.isChecked();
            motionState.setText(MotionWeightingStatus.toggleState(on));
            motionState.setTextColor(on ? 0xffa6ceff : 0xff8a99aa);
        };
        refreshMotion.run();
        motion.setOnCheckedChangeListener((v,on)->{
            prefs.edit().putBoolean(MotionWeightingStatus.PREF_ENABLED,on).apply();
            refreshMotion.run();
        });
        motionCard.addView(motionState);
        motionCard.addView(motionDiag);
        body.addView(motionCard);
        Runnable change=()->{
            RadioButton b=group.findViewById(group.getCheckedRadioButtonId());
            if (b==null) return;
            boolean lockChanged=options.forceBaseIso!=iso.isChecked();
            options=new ExposureMetering.Options(((ExposureMetering)b.getTag()).name(),iso.isChecked());
            options.save(Camera2Metering.preferences(prefs));
            update();
            if (lockChanged && isoPanel!=null) isoPanel.refresh();
            if (lockChanged && !flash.enabled() && a.cameraReady && a.engine!=null) {
                LiveExposure.submit(a,true);
                a.flashRefresh();
            }
        };
        group.setOnCheckedChangeListener((g,id)->change.run());
        iso.setOnCheckedChangeListener((v,on)->change.run());
        dialog.setContentView(scroll);
        dialog.setOnDismissListener(d->{
            isoPanel.close();
            isoPanel=null;
            sheet=null;
        });
        dialog.show();
        Window w=dialog.getWindow();
        w.setGravity(Gravity.BOTTOM);
        w.setBackgroundDrawableResource(android.R.color.transparent);
        w.setLayout(Math.min(dp(560),a.getResources().getDisplayMetrics().widthPixels),-2);
    }
}
