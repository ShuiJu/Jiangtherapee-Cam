package com.prismraw.camera;

import android.app.AlertDialog;
import android.app.Dialog;
import android.content.*;
import android.net.Uri;
import android.os.*;
import android.view.*;
import android.widget.*;
import java.util.*;
import java.util.concurrent.*;
import static com.prismraw.camera.ProcessingModel.*;
import com.prismraw.camera.Processing.Entry;

/** The dialog owns only the poll and view bindings. Closing it leaves every job with its owner. */
final class ProcessingPanel {
    private final PowerPanel style;
    private final MainActivity activity;
    private final Context app;
    private final Dialog dialog;
    private final LinearLayout body;
    private final Handler main=new Handler(Looper.getMainLooper());
    private final ExecutorService reader=Executors.newSingleThreadExecutor();
    private final List<TextView> labels=new ArrayList<>();
    private final Runnable refresh=this::refresh;
    private String layout;

    ProcessingPanel(PowerPanel style,MainActivity activity) {
        this.style=style;
        this.activity=activity;
        app=activity.getApplicationContext();
        dialog=new Dialog(activity,android.R.style.Theme_Material_Dialog_NoActionBar);
        body=new LinearLayout(activity);
        body.setOrientation(LinearLayout.VERTICAL);
    }

    void open() {
        LinearLayout root=new LinearLayout(activity);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackground(style.background(0xff171c23,22));
        int gap=style.dp(12);
        root.setPadding(gap,gap,gap,gap);
        LinearLayout head=new LinearLayout(activity);
        head.addView(style.label("处理与恢复",20,0xffffffff),new LinearLayout.LayoutParams(0,-2,1));
        TextView close=style.label("返回",16,0xffa6ceff);
        close.setMinHeight(style.dp(48));
        close.setMinWidth(style.dp(56));
        close.setGravity(Gravity.CENTER);
        close.setOnClickListener(v->dialog.dismiss());
        head.addView(close);
        root.addView(head);
        ScrollView scroll=new ScrollView(activity);
        scroll.addView(body);
        root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1));
        body.addView(style.label("正在读取任务记录",15,0xffbecbda));
        dialog.setContentView(root);
        dialog.setOnDismissListener(d->{
            main.removeCallbacks(refresh);
            reader.shutdown();
        });
        dialog.show();
        Window window=dialog.getWindow();
        window.setGravity(Gravity.BOTTOM);
        window.setBackgroundDrawableResource(android.R.color.transparent);
        window.setLayout(Math.min(style.dp(560),activity.getResources().getDisplayMetrics().widthPixels),
                (int)(activity.getWindow().getDecorView().getHeight()*.86));
        refresh();
    }

    private void refresh() {
        if (!dialog.isShowing()) return;
        reader.execute(()->{
            List<Entry> rows=Processing.snapshot(app);
            main.post(()->{
                if (!dialog.isShowing() || activity.isDestroyed()) return;
                render(rows);
                main.postDelayed(refresh,1200);
            });
        });
    }

    private void render(List<Entry> rows) {
        StringBuilder key=new StringBuilder();
        for (Entry entry:rows) {
            Row row=entry.row;
            key.append(row.id).append(row.state).append(row.retry).append(row.cancel).append(row.discard);
        }
        if (!key.toString().equals(layout)) {
            layout=key.toString();
            body.removeAllViews();
            labels.clear();
            if (rows.isEmpty()) body.addView(style.label("暂无进行中或需要处理的任务",15,0xffbecbda));
            for (Entry entry:rows) {
                Row row=entry.row;
                TextView label=style.label("",15,row.state.active() ? 0xffcee4ff : 0xfff3dcc0);
                label.setPadding(style.dp(10),style.dp(18),style.dp(10),style.dp(12));
                labels.add(label);
                body.addView(label);
                if (row.cancel) style.action(body,"取消任务",v->act(v,()->Processing.cancel(app,row)));
                if (row.retry==Retry.SETUP) style.action(body,"重新准备",v->FirstRun.retry(app,row.id));
                if (row.retry==Retry.OPEN_SOURCE) style.action(body,"重开并核对原片",v->act(v,()->reopen(row)));
                if (row.retry==Retry.PACK) style.action(body,"重新封装并保存",v->act(v,()->DngRecovery.start(app,entry.files)));
                if (row.retry==Retry.PUBLISH_DNG) style.action(body,"保存已封装的 DNG",v->act(v,
                        ()->DngFirst.retry(app,entry.original),"请检查可用空间，或刷新后确认原片状态"));
                if (row.retry==Retry.DEVELOP) style.action(body,"从 DNG 显影",v->act(v,
                        ()->open(DngFirst.source(app,entry.original)),"无法读取原片，请检查相册授权和文件是否完整"));
                if (entry.original!=null) style.action(body,entry.original.published()?"移除待办…":"清理此记录…",
                        v->confirmOriginal(v,entry.original));
                else if (row.discard) style.action(body,"清理临时文件…",v->confirm(v,entry));
            }
        }
        for (int i=0;i<rows.size();i++) {
            String text=rows.get(i).row.describe();
            if (!text.contentEquals(labels.get(i).getText())) labels.get(i).setText(text);
        }
    }

    private void confirmOriginal(View button,DngFirstStore.Entry entry) {
        new AlertDialog.Builder(activity).setTitle(entry.published()?"移除显影待办？":"清理应用内的原片记录？")
                .setMessage(entry.name+"\n"+(entry.published()?"保留相册里的 DNG。":
                        "应用内暂存的 DNG 将被永久删除，可能是唯一副本。请先检查相册。"))
                .setNegativeButton("保留",null).setPositiveButton("确认清理",(d,which)->act(button,()->{
                    DngFirst.discard(app,entry);
                    return true;
                })).show();
    }

    private void confirm(View button,Entry entry) {
        new AlertDialog.Builder(activity).setTitle("清理此任务的临时文件？")
                .setMessage(entry.files.describe()+"\n删除后无法恢复。已保存到相册的照片不受影响。")
                .setNegativeButton("保留",null).setPositiveButton("删除", (d,which)->act(button,()->{
                    if (!DngRecovery.discard(app,entry.files)) return false;
                    Processing.forget(app,entry.row.id);
                    return true;
                })).show();
    }

    private boolean reopen(Row row) throws Exception {
        long id=Long.parseLong(row.id.substring(1));
        JtlExportQueue.Journal store=JtlSession.journal(app,true);
        Uri uri=Processing.source(app,store.get(id));
        if (uri==null || !uri.toString().equals(row.location) || store.owned(id)) return false;
        return open(uri);
    }

    private boolean open(Uri uri) {
        if (uri==null) return false;
        main.post(()->{
            if (dialog.isShowing() && !activity.isDestroyed()) {
                activity.startActivity(new Intent(activity,ColorActivity.class).putExtra("source",uri));
                dialog.dismiss();
            }
        });
        return true;
    }

    private void act(View button,Callable<Boolean> operation) {
        act(button,operation,"无法执行，请检查任务状态和可用空间");
    }

    private void act(View button,Callable<Boolean> operation,String failure) {
        if (reader.isShutdown()) return;
        button.setEnabled(false);
        reader.execute(()->{
            boolean accepted;
            try { accepted=operation.call(); }
            catch (Exception changed) { accepted=false; }
            final boolean ok=accepted;
            main.post(()->{
                if (!dialog.isShowing()) return;
                button.setEnabled(true);
                if (!ok) Toast.makeText(app,failure,Toast.LENGTH_LONG).show();
            });
        });
    }
}
