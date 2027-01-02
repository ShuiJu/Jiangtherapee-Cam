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
    private final InstantPreview.Framing framing=new InstantPreview.Framing();
    private final TextView focus;
    private final LinearLayout badges;
    private final ThemePalette colors;
    private AfAreaMode area;
    private ExposureMetering.Options options;
    private PowerInventory inventory;
    private String planRefusal;
    private int visibleMode;
    private Target target;
    ShutterInput shutter;
    private final android.graphics.drawable.GradientDrawable halo=new android.graphics.drawable.GradientDrawable();
    private android.animation.ValueAnimator pulse;
    private boolean highlighting,confirmed;
    private final CropNotice cropNotice=new CropNotice();
    private TextView cropView;
    private final Runnable expireCrop=()->{
        if (cropNotice.expired(android.os.SystemClock.uptimeMillis())) dismissCrop();
    };

    void dismissCrop() {
        if (cropView==null) return;
        cropView.removeCallbacks(expireCrop);
        cropNotice.cancel();
        if (cropView.getParent() instanceof ViewGroup) ((ViewGroup)cropView.getParent()).removeView(cropView);
        cropView=null;
        if (android.util.Log.isLoggable("Phase10",android.util.Log.DEBUG))
            android.util.Log.d("Phase10","crop=hide uptime="+android.os.SystemClock.uptimeMillis());
    }

    void showCrop(int mm) {
        dismissCrop();
        if (!a.resumed || a.isFinishing() || a.isDestroyed() || sheet!=null) return;
        FrameLayout root=a.findViewById(android.R.id.content);
        if (root==null || !root.isAttachedToWindow()) return;
        cropView=Ui.text(a,"预览画面被传感器输出限制，裁切为 "+mm+" mm",14,0xffffffff);
        cropView.setBackground(Ui.shape(a,0xee1e252e,Ui.RADIUS));
        cropView.setPadding(dp(16),dp(10),dp(16),dp(10));
        cropView.setGravity(Gravity.CENTER);
        cropView.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        FrameLayout.LayoutParams params=new FrameLayout.LayoutParams(-2,-2,Gravity.CENTER);
        params.setMargins(dp(12),0,dp(12),0);
        root.addView(cropView,params);
        long now=android.os.SystemClock.uptimeMillis();
        cropView.getHandler().postAtTime(expireCrop,cropNotice.show(now));
        if (android.util.Log.isLoggable("Phase10",android.util.Log.DEBUG))
            android.util.Log.d("Phase10","crop=show mm="+mm+" uptime="+now);
    }

    boolean isTarget(Target point) { return target==point; }

    void highlight(boolean focused) {
        if (a.manualFocus || target!=null && !target.tracking) return;
        highlighting=true;
        confirmed=focused;
        if (pulse!=null) pulse.cancel();
        halo.setCornerRadius(dp(6));
        halo.setStroke(dp(focused ? 2 : 1),focused ? 0xff00e600 : 0xaaffffff);
        a.grid.getOverlay().add(halo);
        if (focused) {
            pulse=android.animation.ValueAnimator.ofFloat(1.32f,1f);
            pulse.setDuration(230);
            pulse.addUpdateListener(v->redraw());
            pulse.start();
        }
        redraw();
    }

    private void redraw() {
        if (target!=null) target.draw(); else {
            a.grid.clearFocusMark();
            a.grid.invalidate();
        }
    }

    void unhighlight() {
        if (!highlighting) return;
        highlighting=confirmed=false;
        if (pulse!=null) { pulse.cancel(); pulse=null; }
        a.grid.getOverlay().remove(halo);
        redraw();
    }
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
        colors=Ui.palette(a);
        area=AfAreaMode.load(prefs.getAll().get(AfAreaMode.PREF));
        View info=bottom.getChildAt(0);
        info.setLayoutParams(new LinearLayout.LayoutParams(-1,dp(28)));
        for (int i=0;i<((ViewGroup)info).getChildCount();i++)
            ((TextView)((ViewGroup)info).getChildAt(i)).setSingleLine();
        badges=Ui.column(a);
        FrameLayout.LayoutParams topOverlay=new FrameLayout.LayoutParams(-1,-2,Gravity.TOP);
        topOverlay.setMargins(dp(10),dp(10),dp(10),0);
        a.finder.addView(badges,topOverlay);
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
        statusRow.setClickable(true);
        statusRow.setBackground(Ui.shape(a,0xd9171c23,Ui.RADIUS));
        badges.addView(statusRow,new LinearLayout.LayoutParams(-1,-2));
        flash=new FlashPanel(a,this,toggle,status,rescan);
        rescan.setOnClickListener(v->flash.rescan());
        focus=Ui.text(a,"",13,Ui.FOREGROUND);
        focus.setGravity(Gravity.CENTER);
        focus.setMinHeight(dp(32));
        focus.setContentDescription("撤销对焦指示");
        focus.setPadding(dp(12),dp(6),dp(12),dp(6));
        focus.setBackground(Ui.ripple(a,0xdf171c23,20));
        LinearLayout.LayoutParams pill=new LinearLayout.LayoutParams(-2,-2);
        pill.topMargin=dp(6);
        badges.addView(focus,pill);
        focus.setVisibility(View.GONE);
        focus.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        focus.setOnClickListener(v->{
            if (a.engine==null || !a.cameraReady) return;
            if (a.manualFocus) resetFocus();
            else if (target!=null) a.engine.power.resetTarget(target);
        });
        update();
        a.grid.addOnLayoutChangeListener((v,l,t,r,b,ol,ot,or,ob)->{
            if (target!=null) target.draw();
        });
    }

    int dp(int value) { return Math.round(value*a.getResources().getDisplayMetrics().density); }

    static void drawer(MainActivity a,LinearLayout drawer) {
        drawer.setClickable(true);
        drawer.setBackground(Ui.shape(a,0xd91b2027,Ui.RADIUS));
        FrameLayout.LayoutParams lp=new FrameLayout.LayoutParams(-1,-2,Gravity.BOTTOM);
        int margin=Ui.dp(a,8);
        lp.setMargins(margin,0,margin,margin);
        a.finder.addView(drawer,lp);
    }

    static void badge(MainActivity a,Button bar) {
        bar.setPadding(Ui.dp(a,12),0,Ui.dp(a,12),0);
        bar.setTextSize(13);
        bar.setSingleLine();
        bar.setEllipsize(android.text.TextUtils.TruncateAt.END);
        a.power.badges.addView(bar,0,new LinearLayout.LayoutParams(-2,Ui.dp(a,36)));
    }

    private void resetFocus() {
        clear();
        a.manualFocus=false;
        a.focusButton.setText("对焦");
        if (a.engine!=null) a.engine.setFocus(false,0);
    }

    private void update() {
        if (a.engine!=null) {
            a.engine.power.area=area;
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
        ShutterProgress.changed();
        if (isoPanel!=null) isoPanel.refresh();
    }
    static void pause(MainActivity a) {
        PreviewPolicy.focus(a,false);
        if (a.power!=null) {
            a.power.nextChart=null;
            a.power.pendingBurstMode=0;
            a.power.dismissCrop();
            if (a.power.shutter!=null) a.power.shutter.progress.stop();
        }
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
        ShutterInput.cancel(a);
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
        boolean tracking;
        final AfAreaMode area=PowerPanel.this.area;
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
                this.tracking=tracking;
                color=state==PointAfController.State.FOCUSED ? 0xff00e600 : 0xffffffff;
                boolean unavailable=state==PointAfController.State.IDLE;
                if (unavailable) a.grid.clearFocusMark(); else draw();
                focus.setText(unavailable ? CameraAdvice.af(state,tracking,false) : "取消");
                focus.setTextColor(0xfff7fafc);
                if (unavailable) color=0;
                focus.setVisibility(View.VISIBLE);
            });
        }
        void clearIfCurrent() {
            if (target==this && a.focusTapVersion==version) clear();
        }
        void draw() {
            RectF b=a.grid.imageBounds;
            if (target!=this || color==0 || b.isEmpty()) return;
            float x=b.left+u*b.width(),y=b.top+v*b.height();
            a.grid.showFocus(x,y,highlighting ? (confirmed ? 0xff00e600 : 0xffffffff) : color,0);
        }
    }

    // Both the sensor square and this mark use the short edge of the visible image.
    static void reticle(MainActivity a,android.graphics.Canvas canvas,android.graphics.Paint paint) {
        PowerPanel p=a.power;
        if (p==null || a.manualFocus || !a.cameraReady || a.engine==null) return;
        Target point=p.target;
        CameraPower.Opened o=a.engine.power.opened;
        if (o==null || !o.areaSupported || o.lens!=a.lens) return;
        if (point==null && p.area==AfAreaMode.WIDE_AUTO && !p.highlighting) return;
        if (point!=null && (point.owner!=o || point.color==0)) return;
        RectF b=a.grid.imageBounds;
        float r=Math.min(b.width(),b.height())*p.area.fraction/2;
        float x=point==null ? b.centerX() : b.left+point.u*b.width();
        float y=point==null ? b.centerY() : b.top+point.v*b.height();
        x=Math.max(b.left+r,Math.min(b.right-r,x));
        y=Math.max(b.top+r,Math.min(b.bottom-r,y));
        int color=p.highlighting ? (p.confirmed ? 0xff00e600 : 0xffffffff) :
                point==null ? 0xffffffff : point.color;
        paint.setStyle(android.graphics.Paint.Style.STROKE);
        paint.setStrokeWidth(p.dp(point!=null || p.highlighting ? 2 : 1));
        paint.setColor(color);
        paint.setShadowLayer(p.dp(2),0,p.dp(1),0x99000000);
        canvas.drawRoundRect(x-r,y-r,x+r,y+r,p.dp(4),p.dp(4),paint);
        if (p.highlighting) {
            float scale=p.confirmed && p.pulse!=null ? (float)p.pulse.getAnimatedValue() : 1f;
            float outer=(r+p.dp(4))*scale;
            p.halo.setBounds(Math.round(x-outer),Math.round(y-outer),Math.round(x+outer),Math.round(y+outer));
        }
    }

    static boolean tap(MainActivity a,float px,float py,float x,float y) {
        PowerPanel panel=a.power;
        if (a.manualFocus) { manual(a); return true; }
        CameraPower.Opened o=a.engine.power.opened;
        if (o==null || !o.areaSupported) {
            StatusNotify.warn(a,"当前镜头不支持区域连续对焦");
            return true;
        }
        if (!a.resumed || o.lens!=a.lens || o.request!=a.engine.requestedOpen) return true;
        Target t=panel.new Target(o,px,py,x,y);
        ShutterInput.cancel(a);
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
        return PowerInventory.job(mode,CaptureUiPolicy.burst(mode) ? a.powerFrames(mode) : 1,
                CaptureUiPolicy.nano(mode) && DngFirst.enabled(a));
    }

    private static String refusal(Selection s) {
        return s.rejected.isEmpty() ? CameraAdvice.reason(s.reason) : CameraAdvice.verdict(s.rejected.get(0).admission);
    }

    static String modeProblem(MainActivity a,int mode,String cameraProblem) {
        if (cameraProblem!=null && (a.power==null || cameraProblem!=a.power.planRefusal))
            return cameraProblem;
        if (a.lens==null || a.power.inventory==null) return "等待镜头就绪";
        if (CaptureUiPolicy.burst(mode)) {
            GalleryThumbnails.trim();
            if (mode==11) N7Htp.trimForNight();
            else NightNet.trimIdle();
            CameraEngine e=a.engine;
            if (e!=null) e.worker.post(()->{
                if (e.busy || e.n7CapturePending) return;
                RawRing.refresh(e); // Re-arm on settled preview if mode selection fails.
                discardFreeBuffers(e);
            });
        }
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
        a.power.pendingBurstMode=0;
        if (next!=0) a.power.flash.off();
        return true;
    }

    static int plan(MainActivity a) { return a.power.plan(); }

    private int plan() {
        ShutterInput.cancel(a);
        dismissCrop();
        PreviewPolicy.load(a,prefs);
        LiveExposure.load(a,prefs);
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
        if (a.power.area!=AfAreaMode.WIDE_AUTO && !a.manualFocus) {
            CameraEngine e=a.engine;
            CameraPower.Opened current=e.power.opened;
            e.worker.post(()->{ if (e.power.current(current)) e.powerUpdate(); });
        }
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
        // Keep this refusal. The next shutter refresh samples actual free memory again.
        if (!d.accepted()) N7Htp.trimForMemory(a.captureMode,d.reason);
        return d.accepted() ? null : CameraAdvice.verdict(d);
    }

    private boolean sessionReady() {
        CameraEngine e=a.engine;
        CameraPower.Opened o=e==null ? null : e.power.opened;
        return a.resumed && a.cameraReady && a.n7Installed && e!=null && e.burstOutput &&
                e.power.current(o) && o.lens==a.lens && !o.jpeg && o.previewSeen;
    }

    private boolean prepared() {
        return FirstRun.ready(a,a.captureMode);
    }

    private Boolean lastShutterReady;
    // Owned by the accepted foreground press. Leaving the mode or pausing invalidates it.
    int pendingBurstMode;

    private static void discardFreeBuffers(CameraEngine e) {
        if (e.reader==null || e.busy || e.n7CapturePending || e.burstWriting) return;
        try { e.reader.discardFreeBuffers(); }
        catch (IllegalStateException retired) { /* session changed */ }
    }

    static boolean autoArm(MainActivity a,android.net.Uri uri) {
        PowerPanel p=a.power;
        if (p==null) return false;
        int started=p.pendingBurstMode;
        p.pendingBurstMode=0;
        boolean rearm=a.burstBusy() && CaptureUiPolicy.autoArm(a.captureMode,started,a.resumed,
                uri!=null,a.cameraReady,a.n7Installed,p.planRefusal==null,
                a.engine==null ? "unavailable" : a.engine.n7StreamProblem);
        // The next admission check reserves the whole RAW reader again.
        CameraEngine e=a.engine;
        if (rearm && e!=null) e.worker.post(()->discardFreeBuffers(e));
        return rearm;
    }

    static boolean captureBusy(MainActivity a) {
        CameraEngine e=a.engine;
        boolean burst=CaptureUiPolicy.burst(a.captureMode);
        return a.burstBusy() || Processing.capturing(burst) ||
                burst && (SingleDng.rendering() || ProcessingService.exporting()) ||
                e!=null && (e.busy || e.n7CapturePending || e.burstWriting || e.power.burstArm!=null);
    }

    private boolean shutterReady(boolean busy,String issue) {
        boolean burst=CaptureUiPolicy.burst(a.captureMode);
        boolean blocked=flash.busy() || (flash.enabled() && (burst || !flash.canShoot()));
        if (!burst && !blocked && a.engine!=null && a.cameraReady && !busy) {
            if (!flash.enabled()) blocked=RawTransaction.problem(a.engine.power.opened,options,
                    a.powerShotMode(),a.exposureLocks==ExposurePriority.MANUAL)!=null;
            if (a.captureMode==0 && !SingleDng.hasCapacity(a.engine)) blocked=true;
        }
        return CaptureUiPolicy.shutterReady(burst,burst && issue==null,
                a.shutter.isEnabled(),a.resumed && a.engine!=null && a.cameraReady,busy,blocked);
    }

    static void styleShutter(MainActivity a,boolean ready) {
        if (a.power!=null && Boolean.valueOf(ready).equals(a.power.lastShutterReady)) return;
        if (a.power!=null) a.power.lastShutterReady=ready;
        a.shutter.setAlpha(1f);
        android.graphics.drawable.Drawable bg=a.shutter.getBackground();
        if (bg instanceof android.graphics.drawable.LayerDrawable) {
            android.graphics.drawable.LayerDrawable layers=(android.graphics.drawable.LayerDrawable)bg;
            if (layers.getNumberOfLayers()>=2) {
                android.graphics.drawable.Drawable outer=layers.getDrawable(0);
                android.graphics.drawable.Drawable inner=layers.getDrawable(1);
                if (outer instanceof android.graphics.drawable.GradientDrawable) {
                    android.graphics.drawable.GradientDrawable ring=(android.graphics.drawable.GradientDrawable)outer;
                    ring.setColor(0xff111111);
                    ring.setStroke(Ui.dp(a,1),ready ? 0xffe8e8e8 : 0xff52545a);
                }
                if (inner instanceof android.graphics.drawable.GradientDrawable) {
                    ((android.graphics.drawable.GradientDrawable)inner).setColor(CaptureUiPolicy.shutterColor(ready));
                }
            }
        }
    }

    static void controls(MainActivity a,int captured) {
        int mode=a.captureMode;
        boolean burst=CaptureUiPolicy.burst(mode);
        // Keep a blocked burst button interactive so touch, keys and accessibility
        // all get the refusal. No blocked press is queued for a later frame.
        boolean enabled=burst || mode==7 || a.cameraReady && captured<0;
        a.shutter.setEnabled(enabled);
        SingleDng.controls(enabled);
        boolean busy=captureBusy(a);
        styleShutter(a,a.power!=null && a.power.shutterReady(busy,burst ? a.power.burstIssue(busy) : null));
        String name=CaptureUiPolicy.name(mode);
        a.shutter.setContentDescription(burst ? name+" 连拍并合成" : mode==7 ? "拍摄夜景" :
                mode==9 ? "拍摄 SuperRAW" : "拍摄并保存原始 DNG");
        a.n7Bar.setVisibility(burst ? View.VISIBLE : View.GONE);
        if (burst && captured>=0) {
            BurstArm shot=a.engine==null ? null : a.engine.power.burstArm;
            int count=shot!=null && shot.mode==mode ? shot.target : a.powerFrames(mode);
            count=Math.max(captured,count);
            a.n7Bar.getBackground().setLevel(captured*10000/count);
            String progress=name+" · 请稳住手机 · "+captured+"/"+count;
            a.n7Bar.setText(progress);
            a.n7Bar.setContentDescription(progress);
        }
        ShutterProgress.changed();
    }

    private String burstIssue(boolean busy) {
        CameraEngine e=a.engine;
        if (e!=null && (e.power.burstArm!=null || e.power.leases.inUse(e.reader))) busy=true;
        if (!busy && FirstRun.cpuBlocked(a,a.captureMode)) return CpuFallback.MESSAGE;
        String issue=!a.n7Installed ? "缺少多帧重建组件" : planRefusal;
        if (issue==null && e!=null) issue=e.n7StreamProblem;
        boolean session=sessionReady();
        if (session && issue==null && !busy) {
            issue=problem(a);
            if (issue==null) issue=RawTransaction.problem(e.power.opened,options,a.captureMode,
                    a.exposureLocks==ExposurePriority.MANUAL);
        }
        boolean prepared=session && !busy && issue==null && prepared();
        return CaptureUiPolicy.refusal(a.captureMode,session,prepared,busy,issue);
    }

    int refreshBurst(boolean busy) {
        String issue=CaptureUiPolicy.burst(a.captureMode) ? burstIssue(busy) : null;
        boolean ready=shutterReady(busy,issue);
        styleShutter(a,ready);
        if (!CaptureUiPolicy.burst(a.captureMode)) return 0;
        if (!a.burstBusy()) {
            String name=CaptureUiPolicy.name(a.captureMode);
            boolean preparing=FirstRun.waiting(a.captureMode)
                    || !sessionReady() && planRefusal==null &&
                    a.n7Installed && a.engine!=null && a.engine.n7StreamProblem==null;
            boolean lowMemory=issue!=null && issue.startsWith(CameraAdvice.reason(CaptureBudget.Reason.PEAK_MEMORY));
            boolean armed=a.burstArmed();
            String label=name+(!busy && FirstRun.cpuBlocked(a,a.captureMode) ? " · CPU 回退已关闭" :
                    ready ? (armed ? " · 就绪" : " · 轻点就绪") : busy ? " · 处理中" : preparing ? " · 准备中" :
                    lowMemory ? " · 等待可用内存" : " · 暂不可用");
            if (!label.contentEquals(a.n7Bar.getText())) {
                if (!ready && !busy && !preparing && armed)
                    android.util.Log.i("JCamN7",name+" waiting: "+issue+" prepared="+prepared());
                a.n7Bar.setText(label);
                a.n7Bar.setContentDescription(label);
            }
            a.n7Bar.getBackground().setLevel(ready && armed ? 10000 : 0);
        }
        // A resource refusal may recover without a new session or a user action.
        return FirstRun.waiting(a.captureMode) ? 300 : 1800;
    }

    static boolean blockBurst(MainActivity a) {
        if (!CaptureUiPolicy.burst(a.captureMode)) return false;
        PowerPanel p=a.power;
        boolean busy=captureBusy(a) || p.flash.enabled() || p.flash.busy();
        if (!busy && FirstRun.cpuBlocked(a,a.captureMode)) {
            styleShutter(a,false);
            android.util.Log.i("JCamN7","CPU fallback disabled before capture mode="+a.captureMode);
            new android.app.AlertDialog.Builder(a,Ui.alertTheme(a))
                    .setTitle("CPU 回退已关闭").setMessage(CpuFallback.MESSAGE)
                    .setPositiveButton("知道了",null).show();
            return true;
        }
        String why=p.burstIssue(busy);
        if (why==null) return false;
        styleShutter(a,false);
        if (!busy && a.n7Installed && !p.prepared()) FirstRun.select(a,a.captureMode);
        p.toast(why);
        return true;
    }

    static boolean hold(MainActivity a) {
        if (CaptureUiPolicy.burst(a.captureMode)) return blockBurst(a);
        if (a.power!=null && a.power.flash.busy()) return true;
        if (a.engine==null || !a.cameraReady) return false;
        PowerPanel p=a.power;
        CameraPower power=a.engine.power;
        int mode=a.powerShotMode();
        // Applied flash requests explicitly set sensor exposure and suspend ambient metering.
        if (p.flash.enabled()) return false;
        String why=RawTransaction.problem(power.opened,p.options,mode,a.exposureLocks==ExposurePriority.MANUAL);
        if (why!=null) { p.toast(why+"。请在拍摄设置中调整"); return true; }
        return false;
    }

    static boolean outputs(MainActivity a) {
        if (!a.power.flash.enabled() && !CaptureUiPolicy.burst(a.captureMode)) return false;
        a.power.toast("当前模式自动选择 RAW 输出");
        return true;
    }

    static void filterOutputs(MainActivity a,Lens lens,List<CameraCatalog.Output> choices) {
        a.power.inventory.filter(lens,choices,a.power.job(a.captureMode));
    }

    static boolean visible(MainActivity a,Lens lens) {
        return a.power.inventory.visible(lens,a.power.job(a.captureMode),PowerInventory.resources(a));
    }

    private void toast(String text) { StatusNotify.warn(a,text); }
    void measurement(String text) { toast(text); }

    private TextView label(String value,float sp,int color) {
        TextView t=Ui.text(a,value,14,color);
        t.setTextSize(sp);
        t.setLineSpacing(dp(3),1.05f);
        return t;
    }

    private LinearLayout section(LinearLayout root,String value) {
        LinearLayout card=Ui.column(a);
        card.setBackground(Ui.shape(a,colors.card,Ui.RADIUS));
        card.setPadding(dp(16),dp(14),dp(16),dp(12));
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);
        lp.topMargin=dp(12);
        root.addView(card,lp);
        TextView title=label(value,17,colors.accent);
        title.setTypeface(android.graphics.Typeface.DEFAULT_BOLD);
        title.setPadding(dp(4),0,0,dp(8));
        card.addView(title);
        Ui.line(card,colors.divider);
        return card;
    }

    private TextView note(LinearLayout card,String text) {
        TextView t=label(text,13.5f,colors.secondary);
        t.setPadding(dp(8),dp(3),0,dp(4));
        card.addView(t);
        return t;
    }

    private static void enable(View control,boolean enabled) {
        control.setEnabled(enabled);
        control.setAlpha(enabled ? 1f : .45f);
    }

    private Switch toggle(LinearLayout card,String text,boolean checked) {
        Switch sw=new Switch(a);
        sw.setText(text);
        sw.setTextSize(15.5f);
        sw.setMinHeight(dp(48));
        sw.setSwitchPadding(dp(8));
        sw.setPadding(dp(4),0,0,0);
        Ui.tint(sw);
        sw.setBackground(Ui.ripple(a,0,Ui.RADIUS));
        sw.setChecked(checked);
        card.addView(sw);
        return sw;
    }

    private void previewOptions(LinearLayout body) {
        LinearLayout card=section(body,"取景与快门 · 实验性");
        Switch trueExp=toggle(card,"真实曝光",prefs.getBoolean(LiveExposure.TRUE_EXPOSURE,false));
        Switch fast=toggle(card,"60 FPS 取景",prefs.getBoolean(PreviewPolicy.FAST,false));
        Switch smooth=toggle(card,"关闭曝光预览",prefs.getBoolean(PreviewPolicy.SMOOTH,false));
        Switch ring=toggle(card,"单帧 RAW 零延迟快门",prefs.getBoolean(PreviewPolicy.ZSL,false));
        TextView note=note(card,"");
        boolean supported=PreviewPolicy.available(a.engine);
        boolean fastRaw=supported && PreviewPolicy.fastRawAvailable(a.engine);
        enable(fast,supported);
        Runnable refresh=()->{
            boolean allowed=CaptureUiPolicy.zslAllowed(smooth.isChecked(),supported && fast.isChecked(),fastRaw);
            enable(ring,allowed && a.captureMode==0 && !flash.enabled());
            String rate=!supported ? "当前镜头或输出不支持 60 FPS。" :
                    "手动曝光超过 16.7 ms 时降至 30 FPS。"+
                    (fastRaw ? "" : "60 FPS 取景时暂停零延迟快门。");
            note.setText("真实曝光开启时取消单帧 A、Nano 和 Nano HDR 的安全快门上限并关闭预览数码增益；关闭后保留 1/f 安全快门，并对直出 JPEG 自动补回欠曝亮度（不动 RAW）。\n"+
                rate+"\n关闭曝光预览会停用零延迟快门。Nano、Nano HDR 和 Night 仅在就绪后可拍摄。");
        };
        refresh.run();
        trueExp.setOnCheckedChangeListener((v,on)->{
            prefs.edit().putBoolean(LiveExposure.TRUE_EXPOSURE,on).apply();
            LiveExposure.load(a,prefs);
        });
        fast.setOnCheckedChangeListener((v,on)->{
            prefs.edit().putBoolean(PreviewPolicy.FAST,on).apply();
            refresh.run();
        });
        smooth.setOnCheckedChangeListener((v,on)->{
            if (on) ring.setChecked(false);
            prefs.edit().putBoolean(PreviewPolicy.SMOOTH,on).apply();
            refresh.run();
        });
        ring.setOnCheckedChangeListener((v,on)->prefs.edit().putBoolean(PreviewPolicy.ZSL,on).apply());
    }

    private void areaOptions(LinearLayout body) {
        LinearLayout card=section(body,"连续对焦区域 · AF-C");
        Ui.gap(card,10);
        LinearLayout row=Ui.row(a);
        row.setBackground(Ui.shape(a,colors.pale,Ui.RADIUS));
        row.setPadding(dp(3),dp(3),dp(3),dp(3));
        card.addView(row);
        Runnable refresh=()->{
            for (int i=0;i<row.getChildCount();i++) {
                Button b=(Button)row.getChildAt(i);
                boolean selected=b.getTag()==area;
                b.setSelected(selected);
                b.setTextColor(selected ? colors.onAccent : colors.ink);
                b.setBackground(Ui.ripple(a,selected ? colors.accent : 0,Ui.RADIUS));
            }
        };
        for (AfAreaMode mode:AfAreaMode.values()) {
            Button b=Ui.button(a,mode==AfAreaMode.CENTER_30 ? "中心 30%" : mode.label,false,colors.dark,v->{
                if (a.engine!=null && (a.engine.busy || a.engine.n7CapturePending)) {
                    toast("请等待拍摄完成");
                    return;
                }
                area=mode;
                prefs.edit().putString(AfAreaMode.PREF,area.name()).apply();
                if (a.engine!=null) a.engine.power.area=area;
                resetFocus();
                refresh.run();
            });
            b.setTag(mode);
            b.setContentDescription(mode.label+" AF-C");
            b.setTextSize(15.5f);
            b.setPadding(dp(2),dp(4),dp(2),dp(4));
            row.addView(b,new LinearLayout.LayoutParams(0,-2,mode==AfAreaMode.CENTER_30 ? 1.24f : 1));
        }
        refresh.run();
        note(card,"轻点画面移动对焦区域。广域和中心区域使用 30% 方框，中心点使用 12% 方框。");
    }

    private android.content.Intent nextChart;

    static void chartRequest(MainActivity a,int request,int result,android.content.Intent data) {
        if (request==CalibrationActivity.CHART && result==android.app.Activity.RESULT_OK && data!=null && a.power!=null) {
            a.power.nextChart=data;
            android.widget.Toast.makeText(a,"请用当前镜头单帧拍摄色卡",android.widget.Toast.LENGTH_LONG).show();
        }
    }
    static void chartSaved(MainActivity a,RawStore.Saved saved) {
        if (a.power==null || a.power.nextChart==null || saved==null || saved.name==null ||
                !saved.name.endsWith(".dng")) return;
        android.content.Intent next=a.power.nextChart;
        a.power.nextChart=null;
        if (!Objects.equals(next.getStringExtra("lens"),CaptureColor.key(a.engine))) {
            StatusNotify.warn(a,"镜头已切换，请重新选择校准镜头");
            return;
        }
        a.startActivity(next.setData(saved.uri));
    }
    static void framing(MainActivity a,TextureView view,int style,int stock) {
        if (a.power!=null) a.power.framing.select(view,style,stock,a.engine);
    }

    private void colorOptions(LinearLayout body) {
        LinearLayout card=section(body,"色彩校准");
        String key=CaptureColor.key(a.engine);
        Switch active=toggle(card,"启用镜头色彩校准",false);
        TextView summary=note(card,"");
        LinearLayout actions=Ui.row(a);
        card.addView(actions);
        TextView xmp=action(actions,"导入 XMP 预设",1.35f);
        TextView chart=action(actions,"从色卡校准",1.15f);
        TextView clear=action(actions,"清除",.6f);
        Runnable refresh=()->{
            ColorCalibration p=CaptureColor.load(prefs,key);
            enable(active,p!=null);
            enable(clear,p!=null);
            enable(xmp,key!=null);
            enable(chart,key!=null);
            active.setChecked(p!=null && p.enabled);
            summary.setText(key==null?"请先打开镜头":p==null?"当前镜头尚未校准":
                    p.source==ColorCalibration.Source.XMP?"已导入 · "+p.label:
                    String.format(Locale.ROOT,"%s · ΔE76 %.1f → %.1f",p.source.chart,p.before,p.after));
        };
        refresh.run();
        active.setOnCheckedChangeListener((v,on)->{
            ColorCalibration p=CaptureColor.load(prefs,key);
            if (p!=null && p.enabled!=on) {
                prefs.edit().putString(key,p.enabled(on).json()).apply();
                framing.refresh(a.engine);
            }
        });
        clear.setOnClickListener(v->new android.app.AlertDialog.Builder(a,Ui.alertTheme(a))
                .setMessage("清除当前镜头的色彩校准？").setNegativeButton("取消",null)
                .setPositiveButton("清除",(d,i)->{
                    prefs.edit().remove(key).apply();
                    refresh.run();
                    framing.refresh(a.engine);
                }).show());
        xmp.setOnClickListener(v->CalibrationActivity.open(a,key,true));
        chart.setOnClickListener(v->CalibrationActivity.open(a,key,false));
        Ui.line(card,colors.divider);
        Switch filter=toggle(card,"直出 JPEG 滤镜",prefs.getBoolean(CaptureColor.FILTER,true));
        filter.setOnCheckedChangeListener((v,on)->prefs.edit().putBoolean(CaptureColor.FILTER,on).apply());
        note(card,"单帧自动保存 RAW + JPEG，滤镜跟随滤镜库的胶片或黑白选择。大图延后显影时仅保存 DNG。");
    }

    private TextView action(LinearLayout row,String label,float weight) {
        TextView v=Ui.title(a,label,14,colors.accent);
        v.setGravity(Gravity.CENTER);
        v.setMinHeight(dp(48));
        v.setBackground(Ui.ripple(a,0,Ui.RADIUS));
        row.addView(v,new LinearLayout.LayoutParams(0,-2,weight));
        return v;
    }

    private void open() {
        if (flash.busy()) return;
        if (sheet!=null && sheet.isShowing()) return;
        dismissCrop();
        PreviewPolicy.focus(a,false);
        Dialog dialog=sheet=new Dialog(a,colors.dark ? android.R.style.Theme_Material_Dialog_NoActionBar : android.R.style.Theme_Material_Light_Dialog_NoActionBar);
        ScrollView scroll=new ScrollView(a);
        LinearLayout body=new LinearLayout(a);
        body.setOrientation(LinearLayout.VERTICAL);
        body.setPadding(dp(16),dp(14),dp(16),dp(24));
        scroll.addView(body);
        scroll.setBackground(Ui.shape(a,colors.background,Ui.RADIUS));
        LinearLayout header=Ui.row(a);
        TextView title=label("拍摄设置",22,colors.ink);
        title.setTypeface(android.graphics.Typeface.DEFAULT_BOLD);
        header.addView(title,new LinearLayout.LayoutParams(0,-2,1));
        TextView close=label("完成",15.5f,colors.accent);
        close.setMinWidth(dp(56));
        close.setGravity(Gravity.CENTER);
        close.setMinHeight(dp(48));
        close.setBackground(Ui.ripple(a,0x00000000,Ui.RADIUS));
        close.setOnClickListener(v->dialog.dismiss());
        header.addView(close);
        body.addView(header);
        colorOptions(body);
        previewOptions(body);
        areaOptions(body);
        LinearLayout exposure=section(body,"曝光保护");
        RadioGroup group=new RadioGroup(a);
        String[] names={"标准","高光优先","严格高光保护"};
        for (ExposureMetering mode:ExposureMetering.values()) {
            RadioButton b=new RadioButton(a);
            b.setId(View.generateViewId());
            b.setTag(mode);
            b.setText(names[mode.ordinal()]);
            b.setTextSize(15.5f);
            b.setTextColor(colors.ink);
            b.setButtonTintList(Ui.checked(colors.accent,colors.secondary));
            b.setMinHeight(dp(48));
            group.addView(b);
            if (options.mode==mode) group.check(b.getId());
        }
        exposure.addView(group);
        LinearLayout isoCard=section(body,"锁定指定 ISO");
        Switch iso=toggle(isoCard,"锁定 ISO",options.forceBaseIso);
        isoPanel=new DualIsoPanel(a,prefs,isoCard,iso);
        LinearLayout assistCard=section(body,"闪光灯辅助对焦");
        Switch assist=toggle(assistCard,"暗光辅助对焦",prefs.getBoolean(PhoneAssist.PREF,true));
        assist.setOnCheckedChangeListener((v,on)->prefs.edit().putBoolean(PhoneAssist.PREF,on).apply());
        LinearLayout motionCard=section(body,"Nano 实验性选项");
        Switch motion=toggle(motionCard,"Nano 运动加权",prefs.getBoolean(MotionWeightingStatus.PREF_ENABLED,false));
        motion.setTag("n7_motion_weighting_switch");
        note(motionCard,"仅对下次 Nano 连拍生效，降低运动区域的权重以缓解重影。");
        TextView motionState=note(motionCard,"");
        motionState.setTag("n7_motion_weighting_state");
        TextView motionDiag=note(motionCard,MotionWeightingStatus.formatLastRecord(
                prefs.getString(MotionWeightingStatus.PREF_LAST_SUMMARY,"")));
        motionDiag.setTag("n7_motion_weighting_diag");
        Runnable refreshMotion=()->{
            boolean on=motion.isChecked();
            motionState.setText(MotionWeightingStatus.toggleState(on));
            motionState.setTextColor(on ? colors.accent : colors.secondary);
        };
        refreshMotion.run();
        motion.setOnCheckedChangeListener((v,on)->{
            prefs.edit().putBoolean(MotionWeightingStatus.PREF_ENABLED,on).apply();
            refreshMotion.run();
        });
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
            PreviewPolicy.load(a,prefs);
            LiveExposure.load(a,prefs);
        });
        dialog.show();
        Window w=dialog.getWindow();
        w.setGravity(Gravity.BOTTOM);
        w.setBackgroundDrawableResource(android.R.color.transparent);
        w.setLayout(Math.min(dp(560),a.getResources().getDisplayMetrics().widthPixels),-2);
    }
}
