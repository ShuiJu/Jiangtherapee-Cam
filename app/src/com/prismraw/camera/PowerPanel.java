package com.prismraw.camera;

import android.app.Dialog;
import android.content.SharedPreferences;
import android.graphics.RectF;
import android.graphics.drawable.GradientDrawable;
import android.hardware.camera2.CameraCharacteristics;
import android.util.Range;
import android.view.*;
import android.widget.*;
import java.util.*;
import java.util.function.Consumer;
import static com.prismraw.camera.CameraTopology.*;
import static com.prismraw.camera.CaptureBudget.*;
import static com.prismraw.camera.RawOutputCatalog.*;
import static com.prismraw.camera.CameraEngine.Lens;

/** Main-thread presentation and selection. Session identity is published from the camera worker. */
final class PowerPanel {
    private final MainActivity a;
    private final SharedPreferences prefs;
    private final TextView controls,focus;
    private ExposureMetering.Options options;
    private boolean clipping;
    private PowerInventory inventory;
    private Selection pending;
    private Capabilities explicit;
    private String outputId,measurement,planRefusal;
    private int opening;
    private Target target;
    private Dialog sheet;
    FlashPanel flash;
    final FlashHistory history;

    // Keep the user's entry even if normal camera startup retries via a different owner.
    Lens flashLens;
    private boolean pinNext;

    String flashRoute(Lens lens) {
        if (a.engine==null || inventory==null || a.engine.busy) return "请等待相机空闲";
        if (a.captureMode==7 || a.captureMode==9 || a.captureMode==10 || a.captureMode==11)
            return "请先选择单帧 DNG";
        int index=a.engine.lenses.indexOf(lens);
        if (index<0) return "所选镜头已不可用，请重新选择";
        CameraPower.Opened o=a.engine.power.opened;
        if (o!=null && o.lens==lens && o.flashRefusal!=null) return o.flashRefusal;
        Capabilities entry=inventory.flashEntry(lens);
        if (entry==null) return "所选镜头没有可用的 Camera2 入口";
        String why=FlashRoute.capability(lens);
        if (why!=null) return why;
        Capabilities raw=FlashSelection.outputs(entry,lens.openId,lens.id,
                size->FlashRoute.maps(lens,size.width,size.height));
        if (raw==null) return "所选入口没有普通 RAW_SENSOR 和预览组合";
        if (raw.streams.isEmpty()) return "RAW 尺寸与传感器或有效区域不匹配";
        Selection choice=inventory.pick(lens,job(a.captureMode),raw,DEFAULT,PowerInventory.resources(a));
        if (choice.chosen==null) return refusal(choice);
        explicit=raw;
        pinNext=true;
        outputId=choice.chosen.stream.outputId;
        a.selectedIndex=index;
        a.powerStart();
        return null;
    }

    static void install(MainActivity a) {
        android.content.Context app=a.getApplicationContext();
        CaptureLifecycle.observer=frames->Processing.begin(app,frames==1 ? ProcessingModel.Kind.RAW :
                ProcessingModel.Kind.BURST,ProcessingModel.Stage.CAPTURE);
        a.power=new PowerPanel(a);
    }

    private PowerPanel(MainActivity activity) {
        a=activity;
        prefs=a.getSharedPreferences("preferences",0);
        history=new FlashHistory(a);
        history.migrate();
        options=ExposureMetering.Options.load(Camera2Metering.preferences(prefs));
        clipping=RawClipping.enabled(prefs.getAll());
        PowerInventory.extended=prefs.getBoolean("power.extended",false);
        // The existing resolution/exposure strip occupies the top 36 dp.
        LinearLayout row=new LinearLayout(a);
        row.setGravity(Gravity.END|Gravity.CENTER_VERTICAL);
        FrameLayout.LayoutParams params=new FrameLayout.LayoutParams(-1,-2,Gravity.TOP);
        params.setMargins(dp(10),dp(44),dp(10),0);
        a.finder.addView(row,params);
        focus=badge();
        focus.setMaxWidth(a.getResources().getDisplayMetrics().widthPixels/2);
        LinearLayout.LayoutParams left=new LinearLayout.LayoutParams(-2,-2);
        left.setMarginEnd(dp(8));
        row.addView(focus,left);
        controls=badge();
        row.addView(controls);
        controls.setOnClickListener(v->open());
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

    private TextView badge() {
        TextView v=label("",13,0xfff7fafc);
        v.setMinHeight(dp(48));
        v.setGravity(Gravity.CENTER);
        v.setBackground(background(0xd51b2026,21));
        return v;
    }

    private String modeLabel() {
        return options.mode==ExposureMetering.STANDARD ? "标准" :
                options.mode==ExposureMetering.HIGHLIGHT ? "高光优先" : "严格高光保护";
    }

    private void update() {
        String badge=flash==null?null:flash.badge();
        controls.setText("拍摄设置 · "+(badge!=null?badge:modeLabel()+(options.forceBaseIso ? " · 请求最低 ISO" : "")));
        controls.setTextColor(flash!=null && flash.armed()?0xffffd272:0xfff7fafc);
        if (a.engine!=null) {
            a.engine.power.options=options;
            a.engine.power.clipping=clipping;
        }
        if (a.isoButton!=null && a.lens!=null) {
            boolean adjustable=a.cameraReady && !options.forceBaseIso && a.lens.manual();
            a.isoButton.setEnabled(adjustable);
            a.isoButton.setAlpha(options.forceBaseIso ? .45f : 1f);
            if ("ISO".equals(a.parameter)) a.slider.setEnabled(adjustable);
        }
    }

    static void refresh(MainActivity a) { if (a.power!=null) a.power.update(); }
    void physicalChanged() { if (flash!=null) flash.configured(); }
    static boolean isoLocked(MainActivity a) {
        return a.power!=null && a.power.options.forceBaseIso && "ISO".equals(a.parameter);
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
        // Also constrain the original lens row and route retry list in safe mode.
        if (a.engine.safeModeLensEnumeration)
            a.engine.lenses.removeIf(lens->p.inventory.route(lens,OpeningBackend.CAMERA2)==null);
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
        Selection s=a.power.inventory.pick(a.lens,a.power.job(mode),null,null,PowerInventory.resources(a));
        return s.chosen==null ? refusal(s) : null;
    }

    static boolean reopen(MainActivity a,int next) {
        if (a.captureMode!=next && a.power.flash!=null) a.power.flash.routeChanged();
        if (a.captureMode!=next && next==0 && a.lens!=null &&
                (a.power.flash==null || !a.power.flash.startup.disconnected) &&
                a.power.history.preferred(a.lens.routeId())!=null && FlashUsb.available(a)) return true;
        if (!a.cameraReady && a.power.planRefusal!=null && a.cameraUnavailableMessage==a.power.planRefusal)
            return true;
        return a.captureMode!=next && (a.captureMode==10 || a.captureMode==11 || next==10 || next==11);
    }

    static int plan(MainActivity a) { return a.power.plan(); }
    // Recover an explicitly measured Camera2 pair even on lenses that normally
    // open via NDK. Keep the ordinary picker and any newer output choice intact.
    private Capabilities savedPair(Lens lens,String key,Job job) {
        Capabilities raw=FlashSelection.outputs(inventory.flashEntry(lens),lens.openId,lens.id,
                size->FlashRoute.maps(lens,size.width,size.height));
        if (raw==null) return null;
        List<Stream> pairs=new ArrayList<>();
        for (Stream s:raw.streams) {
            Geometry g=s.geometry;
            if (key.startsWith(FlashSetup.lens(lens.routeId())+g.raw.width+"x"+g.raw.height+
                    "."+g.preview.width+"x"+g.preview.height+".")) pairs.add(s);
        }
        if (pairs.isEmpty()) return null;
        Capabilities exact=new Capabilities(raw.lensId,raw.route,raw.manual,raw.front,raw.max,pairs);
        Selection choice=inventory.pick(lens,job,exact,DEFAULT,PowerInventory.resources(a));
        if (choice.chosen==null) return null;
        outputId=choice.chosen.stream.outputId;
        return exact;
    }
    private int plan() {
        if (flash!=null) flash.routeChanged();
        planRefusal=null;
        CameraPower p=a.engine.power;
        p.desired=null;
        p.backend=null;
        pending=null;
        measurement=null;
        int mode=a.captureMode;
        Capabilities request=explicit;
        flashLens=a.lens;
        p.flashPinned=pinNext;
        pinNext=false;
        explicit=null;
        if (mode==7 || mode==9) return 0;
        Capabilities current=inventory.route(a.lens,null);
        Job job=job(mode);
        if (mode==0 && FlashSetup.preferred(history.prefs.getAll(),a.lens.routeId())!=null) {
            if (flash==null) flash=new FlashPanel(a,this);
            String key=history.preferred(a.lens.routeId());
            if (request==null && key!=null && !flash.startup.disconnected && FlashUsb.available(a)) {
                request=savedPair(a.lens,key,job);
                p.flashPinned=request!=null;
            }
        }
        String wanted=request==null ? inventory.preferred(a.lens,job.mode) : outputId;
        if (request==null && mode!=10 && mode!=11) {
            if (current==null || !prefs.contains(current.lensKey(Mode.SINGLE_RAW))) return 0;
            String old=a.powerPreferred(a.lens);
            // A later explicit selection from the original picker takes precedence.
            if (prefs.contains("routeRawOutput."+a.lens.routeId()) && !old.equals(wanted)) return 0;
            if (!old.equals(DEFAULT) && !old.startsWith("stream:") && !old.startsWith("raw:")) return 0;
        }
        Selection s=inventory.pick(a.lens,job,request,wanted,PowerInventory.resources(a));
        Candidate c=s.chosen;
        if (c==null) {
            // MainActivity.state keeps the lens row selectable for this prefix.
            String why="该镜头无法使用当前输出 · "+refusal(s);
            // state() stores this exact object. Only this refusal can be retried by
            // mode selection. Permission, capture and later camera errors still win.
            planRefusal=why;
            a.state(why,false);
            toast(why);
            return -1;
        }
        a.lens=inventory.lenses.get(c.lens.route);
        a.selectedIndex=a.engine.lenses.indexOf(a.lens);
        a.sensorOutput=inventory.outputs.get(c.stream);
        p.backend=c.lens.route.openingBackend;
        p.desired=c;
        opening=a.engine.requestedOpen+1;
        if (!p.flashPinned && request!=null && c.stream.outputId.equals(outputId)) pending=s;
        if (!c.stream.outputId.equals(wanted)) {
            String why=s.rejected.isEmpty() ? "所选输出不可用" : refusal(s);
            toast(why+"，改用 "+c.stream.geometry.raw.width+" × "+c.stream.geometry.raw.height);
        }
        return 1;
    }

    static void configured(MainActivity a) {
        PowerPanel p=a.power;
        CameraPower power=a.engine.power;
        CameraPower.Opened o=power.opened;
        p.clear();
        if (p.pending!=null && o!=null && p.opening==o.request && o.request==a.engine.requestedOpen) {
            if (PowerInventory.matches(p.pending.chosen,o))
                p.inventory.remember(p.pending,CameraAdvice.mode(a.captureMode)==Mode.SINGLE_RAW);
            else p.toast("相机改用了其他通道或输出，未保存此次选择");
        }
        p.pending=null;
        p.update();
        if (p.flash!=null) p.flash.configured();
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
        if (a.power!=null && a.power.flash!=null && a.power.flash.blockShutter()) return true;
        if (a.engine==null || !a.cameraReady) return false;
        PowerPanel p=a.power;
        CameraPower power=a.engine.power;
        int mode=a.powerShotMode();
        // Applied flash requests explicitly set sensor exposure and suspend ambient metering.
        if (p.flash!=null && p.flash.armed()) return false;
        String why=RawTransaction.problem(power.opened,p.options,mode,a.manual);
        if (why==null && (mode==10 || mode==11)) why=problem(a);
        if (why!=null) { p.toast(why+"。请在拍摄设置中调整"); return true; }
        return false;
    }

    static boolean outputs(MainActivity a) {
        if (a.captureMode!=10 && a.captureMode!=11) return false;
        a.power.open();
        return true;
    }

    private void toast(String text) { Toast.makeText(a,text,Toast.LENGTH_LONG).show(); }
    void measurement(String text) { measurement=text; toast(text); }

    GradientDrawable background(int color,int radius) {
        GradientDrawable bg=new GradientDrawable();
        bg.setColor(color);
        bg.setCornerRadius(dp(radius));
        return bg;
    }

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

    TextView action(LinearLayout root,String value,View.OnClickListener click) {
        TextView v=label(value,14,0xfff2f5fa);
        v.setMinHeight(dp(48));
        v.setGravity(Gravity.CENTER_VERTICAL);
        v.setBackground(background(0xff2b333e,12));
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);
        lp.bottomMargin=dp(6);
        root.addView(v,lp);
        v.setOnClickListener(click);
        return v;
    }

    private void processingPolicy(LinearLayout body) {
        section(body,"处理策略");
        ProcessingPolicy current=Processing.policy(a);
        RadioGroup choices=new RadioGroup(a);
        for (ProcessingPolicy policy:ProcessingPolicy.values()) {
            RadioButton item=new RadioButton(a);
            item.setId(View.generateViewId());
            item.setTag(policy);
            item.setText(policy.label+(policy==ProcessingPolicy.BALANCED ? "（默认）" : ""));
            item.setTextColor(0xfff2f5fa);
            item.setMinHeight(dp(48));
            choices.addView(item,-1,-2);
            if (policy==current) choices.check(item.getId());
        }
        TextView detail=label(policyDetail(current),14,0xffbecbda);
        detail.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        choices.setOnCheckedChangeListener((group,id)->{
            RadioButton item=group.findViewById(id);
            if (item==null) return;
            ProcessingPolicy selected=(ProcessingPolicy)item.getTag();
            prefs.edit().putString(ProcessingPolicy.KEY,selected.name()).apply();
            detail.setText(policyDetail(selected));
        });
        body.addView(choices);
        body.addView(detail);
    }

    private static String policyDetail(ProcessingPolicy p) {
        String tradeoff;
        if (p==ProcessingPolicy.RESOURCE_SAVER)
            tradeoff="测光机会较少。夜景不提前准备下一块，可能更慢。超分辨率的 GPU 原片缓存上限为 "+
                    ProcessingPolicy.SAVER_RAW_BYTES/MIB+" MiB，超限会停止处理。";
        else if (p==ProcessingPolicy.QUALITY)
            tradeoff="高光测量的停止条件更严，可能多测几帧。预览压缩较少，文件可能更大。";
        else tradeoff="沿用原有测光和预览设置。夜景在内存允许时可提前准备下一块。";
        return tradeoff+"\n高光保护最多测 "+p.maxProbes()+" 帧，限时 "+p.meterMs()/1000+
                " 秒。安全曝光与过曝相差不超过 1/"+p.bracketDenominator+" 档时停止。"+
                "\n大图先存 DNG 时，超分辨率和夜景的内嵌预览 JPEG 质量为 "+p.previewQuality+
                "/100。像素检查范围最大 "+p.shortEdge()+" × "+p.longEdge()+"，缓存上限 "+
                p.cacheBytes()/MIB+" MiB。\n从下次拍摄或打开像素检查时生效。";
    }

    private void open() {
        if (flash!=null && flash.blockShutter()) return;
        if (sheet!=null && sheet.isShowing()) return;
        Dialog dialog=sheet=new Dialog(a,android.R.style.Theme_Material_Dialog_NoActionBar);
        ScrollView scroll=new ScrollView(a);
        LinearLayout body=new LinearLayout(a);
        body.setOrientation(LinearLayout.VERTICAL);
        body.setPadding(dp(16),dp(14),dp(16),dp(24));
        scroll.addView(body);
        scroll.setBackground(background(0xff171c23,22));
        LinearLayout header=new LinearLayout(a);
        TextView title=label("拍摄设置",20,0xffffffff);
        header.addView(title,new LinearLayout.LayoutParams(0,-2,1));
        TextView close=label("完成",16,0xffa6ceff);
        close.setMinHeight(dp(48));
        close.setOnClickListener(v->dialog.dismiss());
        header.addView(close);
        body.addView(header);
        action(body,"处理与恢复",v->new ProcessingPanel(this,a).open());
        action(body,"外部引闪 · X3-C",v->{
            if (a.engine==null || a.engine.busy || !a.resumed) { toast("请等待相机空闲"); return; }
            dialog.dismiss();
            if (flash==null) flash=new FlashPanel(a,this);
            flash.open();
        });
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
        iso.setText("最低模拟 ISO");
        iso.setMinHeight(dp(48));
        iso.setTextColor(0xfff2f5fa);
        iso.setChecked(options.forceBaseIso);
        body.addView(iso);
        TextView compatibility=label("",14,0xffbecbda);
        body.addView(compatibility);
        Runnable explain=()->{
            CameraPower.Opened o=a.engine==null ? null : a.engine.power.opened;
            int shotMode=a.powerShotMode();
            if (flash!=null && flash.armed()) {
                compatibility.setText("X3-C 主快门引闪已启用 · 固定曝光，暂不执行高光保护");
                compatibility.setTextColor(0xffffd272);
                return;
            }
            String why=RawTransaction.problem(o,options,shotMode,a.manual);
            String lock="";
            if (options.forceBaseIso && o!=null && o.lens.characteristics!=null) {
                Range<Integer> range=o.lens.characteristics.get(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
                lock="\n请求传感器最低 ISO"+(range==null ? "" : " "+range.getLower())+"，拍摄后核对实际值。无法确认内部增益分配。";
            }
            String hint=shotMode!=a.captureMode ? "\n当前快门拍摄单帧，连拍设置另行检查。" : "";
            String description=a.manual && options.mode==ExposureMetering.STANDARD
                    ? "使用手动曝光。" : options.mode.description;
            compatibility.setText(description+lock+hint+(why==null ? "" : "\n暂不可拍摄 · "+why));
            compatibility.setTextColor(why==null ? 0xffbecbda : 0xffffc18a);
        };
        Runnable change=()->{
            RadioButton b=group.findViewById(group.getCheckedRadioButtonId());
            if (b==null) return;
            options=new ExposureMetering.Options(((ExposureMetering)b.getTag()).name(),iso.isChecked());
            options.save(Camera2Metering.preferences(prefs));
            update();
            explain.run();
        };
        group.setOnCheckedChangeListener((g,id)->change.run());
        iso.setOnCheckedChangeListener((v,on)->change.run());
        explain.run();
        Switch map=new Switch(a);
        map.setText("RAW 通道裁切图");
        map.setTextColor(0xfff2f5fa);
        map.setMinHeight(dp(48));
        map.setChecked(clipping);
        map.setOnCheckedChangeListener((v,on)->{
            clipping=on;
            prefs.edit().putBoolean(RawClipping.KEY,on).apply();
            update();
        });
        body.addView(map);
        action(body,"查看通道裁切记录",v->new ClippingPanel(this,a,options,clipping).open());
        Switch dng=new Switch(a);
        dng.setText("大图先保存 DNG");
        dng.setTextColor(0xfff2f5fa);
        dng.setMinHeight(dp(48));
        dng.setChecked(DngFirst.enabled(a));
        LinearLayout estimates=new LinearLayout(a);
        estimates.setOrientation(LinearLayout.VERTICAL);
        dng.setOnCheckedChangeListener((v,on)->{
            prefs.edit().putBoolean(DngFirstStore.KEY,on).apply();
            if (inventory!=null && a.captureMode==10) {
                estimates.removeAllViews();
                inventory(estimates,dialog);
            }
        });
        body.addView(dng);
        body.addView(label("超过 4800 万像素时，单帧 RAW、超分辨率和夜景可稍后在「处理与恢复」中显影。关闭后按原设置生成 JPEG，内存占用更高。",14,0xffbecbda));
        processingPolicy(body);
        if (measurement!=null) {
            section(body,"最近一次 RAW 测量");
            body.addView(label(measurement,14,0xffd9e4ed));
        }
        body.addView(estimates);
        if (inventory!=null) inventory(estimates,dialog);
        dialog.setContentView(scroll);
        dialog.setOnDismissListener(d->sheet=null);
        dialog.show();
        Window w=dialog.getWindow();
        w.setGravity(Gravity.BOTTOM);
        w.setBackgroundDrawableResource(android.R.color.transparent);
        w.setLayout(Math.min(dp(560),a.getResources().getDisplayMetrics().widthPixels),
                Math.max(dp(240),(int)(a.getWindow().getDecorView().getHeight()*.86)));
    }

    private void inventory(LinearLayout root,Dialog dialog) {
        Resources available=PowerInventory.resources(a);
        CameraPower.Opened o=a.engine.power.opened;
        Job job=job(a.captureMode);
        boolean vendor=a.captureMode==7 || a.captureMode==9;
        section(root,"当前输出");
        if (o!=null && o.stream!=null) {
            String route=o.session==null ? "原生相机（NDK）" : "Camera2";
            Job current=job(a.powerShotMode());
            String info=vendor || o.jpeg ? "" : "\n输入 "+o.stream.raw+" · "+current.captured+" 帧";
            root.addView(label(o.lens.label()+" · "+route+info,15,0xfff2f5fa));
            if (!vendor && !o.jpeg && o.depth>0 && o.stream.preview!=null && pathSupported(o)) {
                Decision d=CaptureBudget.evaluate(current,PowerInventory.geometry(o.lens,o.stream,o.depth,0),available);
                root.addView(label(CameraAdvice.estimate(d)+"\n磁盘可用 "+CameraAdvice.mib(available.disk)
                        +" · 内存余量 "+CameraAdvice.mib(available.memory),14,0xffbecbda));
                if (current.mode==Mode.NANO || current.mode==Mode.NIGHT)
                    root.addView(label((FirstRun.cpuInUse(a.captureMode) ? "准备阶段已使用 CPU。 " : "")+
                            (current.mode==Mode.NANO ? "配准后核对图形内存限制。分区处理需配套引擎。" : "夜景按 20 帧估算。"),13,0xffbecbda));
            } else root.addView(label("此拍摄流程没有可靠的 RAW 资源估算。",14,0xffbecbda));
        }
        section(root,a.powerShotMode()==a.captureMode ? "镜头与 RAW 输出" : "镜头与连拍 RAW 输出");
        if (a.engine.safeModeLensEnumeration)
            root.addView(label("安全模式 · 仅显示系统列出的 Camera2 通道",14,0xffffc18a));
        if (vendor) root.addView(label("厂商多帧模式使用专用输出，请先切换拍摄模式。",14,0xffffc18a));
        for (String id:inventory.catalog.lensIds()) {
            List<Capabilities> routes=inventory.catalog.routes(id);
            Lens first=inventory.lenses.get(routes.get(0).route);
            LinearLayout detail=new LinearLayout(a);
            detail.setOrientation(LinearLayout.VERTICAL);
            detail.setVisibility(a.lens!=null && id.equals(a.lens.id) ? View.VISIBLE : View.GONE);
            action(root,first.label()+"  ·  镜头 "+id+"  ·  "+routes.size()+" 个通道",v->{
                detail.setVisibility(detail.getVisibility()==View.VISIBLE ? View.GONE : View.VISIBLE);
            });
            root.addView(detail);
            for (Capabilities c:routes) {
                Lens lens=inventory.lenses.get(c.route);
                String kind=c.route.openingBackend==OpeningBackend.NDK ? "原生相机（NDK）" :
                        c.route.listedOwner ? "Camera2 · 系统列出" : "Camera2 · 扩展枚举";
                detail.addView(label(kind+" · "+lens.routeId(),13,0xffa6ceff));
                Set<String> displayed=new HashSet<>();
                for (Stream stream:c.streams) {
                    String idOut=stream.outputId;
                    if (!displayed.add(idOut)) continue;
                    Selection s=inventory.pick(lens,job,c,idOut,available);
                    boolean ok=s.chosen!=null && s.chosen.stream.outputId.equals(idOut);
                    Geometry g=ok ? s.chosen.stream.geometry : stream.geometry;
                    String format=g.format==RawLayout.Format.RAW_SENSOR ? "RAW" : g.format.name();
                    String name=idOut.equals(DEFAULT) ? "默认 · " : "";
                    name+=format+"  "+g.raw.width+" × "+g.raw.height;
                    if (ok) name+="\n"+CameraAdvice.estimate(s.chosen.admission);
                    else name+="\n"+(s.rejected.isEmpty() ? refusal(s) :
                            CameraAdvice.estimate(s.rejected.get(0).admission));
                    TextView item=action(detail,name,v->{
                        if (a.engine.busy || a.engine.n7CapturePending || a.engine.burstWriting) {
                            toast("请等待相机空闲"); return;
                        }
                        explicit=c;
                        outputId=idOut;
                        a.selectedIndex=a.engine.lenses.indexOf(lens);
                        dialog.dismiss();
                        a.powerStart();
                    });
                    if (!ok || vendor) { item.setEnabled(false); item.setTextColor(0xffadb6c1); }
                }
                if (displayed.isEmpty()) detail.addView(label("没有可验证的 RAW 与取景组合",14,0xffbecbda));
            }
        }
        if (!a.engine.safeModeLensEnumeration) {
            Switch extended=new Switch(a);
            extended.setText("重新扫描时扩展镜头编号范围");
            extended.setTextColor(0xfff2f5fa);
            extended.setMinHeight(dp(48));
            extended.setChecked(PowerInventory.extended);
            extended.setOnCheckedChangeListener((v,on)->{
                PowerInventory.extended=on;
                prefs.edit().putBoolean("power.extended",on).apply();
            });
            root.addView(extended);
        }
        action(root,"重新扫描镜头",v->{
            if (a.engine.busy || a.engine.n7CapturePending || a.engine.burstWriting) {
                toast("拍摄或保存中，请稍后再试"); return;
            }
            dialog.dismiss();
            a.recreate();
        });
    }

    private static boolean pathSupported(CameraPower.Opened o) {
        return PowerInventory.path(o.stream,o.output)==Path.REGULAR;
    }
}
