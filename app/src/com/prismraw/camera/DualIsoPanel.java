package com.prismraw.camera;

import android.app.AlertDialog;
import android.content.SharedPreferences;
import android.view.*;
import android.widget.*;

/** Settings sheet controls. Only a completed measurement on this route may replace its record. */
final class DualIsoPanel {
    private final MainActivity a;
    private final SharedPreferences prefs;
    private final LinearLayout selector;
    private final Button measure;
    private final Switch lock;
    private AlertDialog dialog;
    private DualIsoCalibration running;

    DualIsoPanel(MainActivity activity,SharedPreferences prefs,LinearLayout body,Switch lock) {
        a=activity;
        this.prefs=prefs;
        this.lock=lock;
        selector=Ui.row(a);
        selector.setBackground(Ui.shape(a,0xff29333f,12));
        int pad=Ui.dp(a,4);
        selector.setPadding(pad,pad,pad,pad);
        body.addView(selector);
        measure=Ui.button(a,"测量第二档 ISO",false,true,v->confirm());
        measure.setTextColor(0xffa6ceff);
        measure.setBackground(Ui.ripple(a,0x00000000,Ui.RADIUS));
        measure.setGravity(Gravity.CENTER_VERTICAL|Gravity.START);
        measure.setPadding(0,0,0,0);
        body.addView(measure);
        refresh();
    }

    private DualIsoStore current() {
        CameraPower.Opened o=a.engine==null ? null : a.engine.power.opened;
        return o!=null && o.lens==a.lens && o.request==a.engine.requestedOpen && o.previewSeen ?
                DualIsoCalibration.store(a.engine) : null;
    }

    void refresh() {
        DualIsoStore store=current();
        boolean locked=lock.isChecked();
        selector.setBackground(Ui.shape(a,locked ? 0xff29333f : 0xff1e252e,12));
        selector.removeAllViews();
        boolean split=store!=null && store.second>0;
        segment(split ? "最低 ISO · "+store.minimum : "最低 ISO",store,false,locked);
        if (split) segment("第二档 ISO · "+store.second,store,true,locked);
        String lens=a.lens==null ? "" : "   ·   "+a.lens.label();
        measure.setText("测量第二档 ISO"+lens);
    }

    private void segment(String label,DualIsoStore record,boolean second,boolean locked) {
        boolean active=(record!=null && record.selected)==second;
        Button b=Ui.button(a,label,false,true,v->{
            DualIsoStore store=current();
            if (record==null || store==null || !store.key.equals(record.key)) { refresh(); return; }
            if (store.second!=0 && second!=store.selected)
                save(store,store.record(store.second,store.drop,second));
            if (!lock.isChecked()) lock.setChecked(true);
        });
        b.setSelected(locked && active);
        int textColor=locked ? (active ? 0xff102336 : 0xffc9d7e6) : (active ? 0xff93adc8 : 0xff6e7f93);
        int bgColor=active ? (locked ? 0xffa6ceff : 0xff2a3644) : 0x00000000;
        b.setTextColor(textColor);
        b.setBackground(Ui.ripple(a,bgColor,Ui.RADIUS));
        b.setPadding(Ui.dp(a,2),0,Ui.dp(a,2),0);
        b.setSingleLine();
        b.setAutoSizeTextTypeUniformWithConfiguration(10,14,1,android.util.TypedValue.COMPLEX_UNIT_SP);
        selector.addView(b,new LinearLayout.LayoutParams(0,Ui.dp(a,48),1));
    }

    private void save(DualIsoStore store,String value) {
        prefs.edit().putString(store.key,value).apply();
        refresh();
        if (lock.isChecked() && !a.power.flash.enabled() && a.cameraReady) {
            LiveExposure.submit(a,true);
            a.flashRefresh();
        }
    }

    private void confirm() {
        DualIsoStore store=current();
        if (store==null || !a.cameraReady || a.captureMode!=0 || a.power.flash.enabled() || a.engine.busy) {
            Ui.unavailable(a,"测量第二档 ISO","请关闭外部引闪，选择单帧 DNG 并等待镜头就绪。");
            return;
        }
        String previous=store.second>0 ? "实用快门下噪声下降 "+store.drop+"%，第二档 ISO · "+store.second+"。\n\n" :
                store.measured ? "上次未检测到稳定的噪声骤降。\n\n" : "";
        AlertDialog.Builder prompt=new AlertDialog.Builder(a,android.R.style.Theme_Material_Dialog_Alert)
                .setTitle("测量第二档 ISO · "+a.lens.label())
                .setMessage(previous+"请遮住当前镜头，保持手机静止。测量会在不同快门下对比 RAW 噪声，期间不闪光、不保存照片。")
                .setNegativeButton("取消",null)
                .setPositiveButton(store.measured ? "重新测量" : "开始测量",(d,w)->start(store));
        if (store.measured) prompt.setNeutralButton("清除记录",(d,w)->{
            DualIsoStore latest=current();
            if (latest!=null && latest.key.equals(store.key)) save(store,null);
        });
        dialog=prompt.show();
    }

    private void start(DualIsoStore store) {
        DualIsoStore latest=current();
        if (latest==null || !latest.key.equals(store.key) || running!=null) return;
        AlertDialog progress=new AlertDialog.Builder(a,android.R.style.Theme_Material_Dialog_Alert)
                .setTitle("测量第二档 ISO · "+a.lens.label()).setMessage("准备 RAW 暗场测量…")
                .setNegativeButton("取消",(d,w)->cancel()).setOnCancelListener(d->cancel()).show();
        dialog=progress;
        progress.setCanceledOnTouchOutside(false);
        progress.getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        running=new DualIsoCalibration(a.engine,store,new DualIsoCalibration.Listener() {
            @Override public void progress(String text) {
                if (progress.isShowing()) progress.setMessage(text+"\n请继续遮住镜头");
            }
            @Override public void finished(DualIsoProbe.Result result,String message,boolean reopen) {
                boolean display=running!=null && progress.isShowing() && a.resumed;
                if (dialog==progress) running=null;
                progress.dismiss();
                if (reopen && a.resumed && !a.isDestroyed() && a.engine!=null) a.powerStart();
                if (!display) return;
                DualIsoStore latest=current();
                if (result!=null && latest!=null && latest.key.equals(store.key)) {
                    save(store,store.record(result.iso,result.drop,store.selected && store.second==result.iso));
                } else if (result!=null) message="镜头已切换，未保存本次结果";
                dialog=new AlertDialog.Builder(a,android.R.style.Theme_Material_Dialog_Alert)
                        .setTitle("第二档 ISO · "+a.lens.label()).setMessage(message)
                        .setPositiveButton("知道了",null).show();
            }
        });
        running.start();
    }

    private void cancel() {
        if (running!=null) running.cancel();
        running=null;
    }

    void close() {
        cancel();
        if (dialog!=null) dialog.dismiss();
    }
}
