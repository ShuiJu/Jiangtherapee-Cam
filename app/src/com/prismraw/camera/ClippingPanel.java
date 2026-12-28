package com.prismraw.camera;

import android.app.Dialog;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.view.*;
import android.widget.*;
import java.io.File;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/** On-demand, read-only snapshot. No preview, image, sensor or processing ownership. */
final class ClippingPanel {
    private static final int LIGHT=0xffe5edf6, MUTED=0xffbccada, ACCENT=0xffa6ceff;
    private static final int[] COLORS={0xffff8c86,0xff83dfaa,0xffb5dc83,0xff87bfff};
    private final PowerPanel style;
    private final MainActivity activity;
    private final ExposureMetering.Options options;
    private final boolean enabled;
    private final LinearLayout body;
    private final Dialog dialog;

    ClippingPanel(PowerPanel style,MainActivity activity,ExposureMetering.Options options,boolean enabled) {
        this.style=style; this.activity=activity; this.options=options; this.enabled=enabled;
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
        LinearLayout header=new LinearLayout(activity);
        header.addView(style.label("通道裁切记录",20,0xffffffff),new LinearLayout.LayoutParams(0,-2,1));
        TextView back=style.label("返回",16,ACCENT);
        back.setMinHeight(style.dp(48));
        back.setMinWidth(style.dp(56));
        back.setGravity(Gravity.CENTER);
        back.setOnClickListener(v->dialog.dismiss());
        header.addView(back);
        root.addView(header);
        ScrollView scroll=new ScrollView(activity);
        scroll.addView(body);
        root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1));
        text("正在读取测量记录",MUTED);
        dialog.setContentView(root);
        dialog.show();
        Window w=dialog.getWindow();
        w.setGravity(Gravity.BOTTOM);
        w.setBackgroundDrawableResource(android.R.color.transparent);
        w.setLayout(Math.min(style.dp(560),activity.getResources().getDisplayMetrics().widthPixels),
                (int)(activity.getWindow().getDecorView().getHeight()*.86));
        File files=activity.getFilesDir();
        BoundedWait.daemon("JCam-clipping",()->{
            ClippingDiagnostics report=ClippingDiagnostics.read(files);
            activity.runOnUiThread(()->{
                if (dialog.isShowing() && !activity.isDestroyed()) render(report);
            });
        }).start();
    }

    private TextView text(String value,int color) {
        TextView t=style.label(value,14,color);
        body.addView(t);
        return t;
    }

    private void heading(String title,long stamp) {
        TextView t=style.label(title,17,ACCENT);
        t.setPadding(style.dp(12),style.dp(20),style.dp(12),0);
        body.addView(t);
        if (stamp>0) text("记录时间  "+new SimpleDateFormat("yyyy-MM-dd HH:mm:ss",Locale.CHINA)
                .format(new Date(stamp)),MUTED);
    }

    private void render(ClippingDiagnostics report) {
        body.removeAllViews();
        CameraPower.Opened opened=activity.engine==null ? null : activity.engine.power.opened;
        int mode=activity.powerShotMode();
        String refusal=RawTransaction.problem(opened,options,mode,activity.manual);
        String current=RawClipping.availability(enabled,options,mode,opened!=null && opened.jpeg,refusal);
        text("当前设置 · "+options.mode.label+(mode!=activity.captureMode ? " · 单帧快门" : "")+
                "\n"+current,MUTED);

        RawClipping raw=report.raw;
        heading("上次 RAW 探测",raw==null ? 0 : raw.recordedMs);
        if (raw==null) text(report.unavailable,MUTED);
        else {
            text((raw.winner ? "最优合格" : "最后一次")+"探测 · 第 "+raw.index+" 帧，共 "+raw.probes+
                    " 帧\n仅代表探测时的原始数据。"+(raw.failure.isEmpty() ? "" : "\n"+raw.failure),LIGHT);
            text(raw.summary(),LIGHT);
            text("排序码值取跳过允许数量后的最高值，上限为白电平。码值余量未扣除黑电平。",MUTED);
            double peak=0;
            for (int i=0;i<4;i++) if (raw.fraction(i)>peak) peak=raw.fraction(i);
            text("达到白电平的感光点 / 该通道感光点"+
                    (peak>0 ? "\n条长上限为本次最高比例 "+RawClipping.percent(peak) : ""),MUTED);
            for (int i=0;i<4;i++) {
                text(raw.channel(i),COLORS[i]);
                if (Double.isFinite(raw.fraction(i))) {
                    final int color=COLORS[i];
                    final float ratio=peak>0 ? (float)(raw.fraction(i)/peak) : 0;
                    View bar=new View(activity) {
                        final Paint paint=new Paint();
                        @Override protected void onDraw(Canvas canvas) {
                            canvas.drawColor(0xff354150);
                            paint.setColor(color);
                            canvas.drawRect(0,0,getWidth()*ratio,getHeight(),paint);
                        }
                    };
                    addPlot(bar,style.dp(6));
                }
            }
            if (!enabled) text("裁切图已关闭，仅显示测量数值",MUTED);
            else if (raw.grid==null) text("这次探测没有可验证的位置记录",MUTED);
            else map(raw.grid);
        }

        heading("上次多帧 DNG 编码",report.rasterMs);
        CaptureProvenance.Raster r=report.raster;
        if (r==null) text("没有可验证的分项编码记录",MUTED);
        else {
            text("独立的线性 RGB 编码记录，可能来自另一次拍摄。以下统计按颜色分量计算，与 RAW 感光点分开。",MUTED);
            text(String.format(Locale.CHINA,"低于 0  ·  %d 个分量\n低于下限的差值总和  %.6g\n"+
                    "高于 1  ·  %d 个分量\n超出上限的差值总和  %.6g",
                    r.negative,r.negativeLoss,r.highlight,r.highlightLoss),LIGHT);
        }
    }

    private void addPlot(View view,int height) {
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,height);
        lp.leftMargin=lp.rightMargin=style.dp(12);
        lp.bottomMargin=style.dp(6);
        body.addView(view,lp);
    }

    private void map(RawClipping.Grid grid) {
        heading("有效区裁切位置",0);
        text(grid.width+" × "+grid.height+" 感光点 · "+grid.cols+" × "+grid.rows+
                " 格\n按传感器方向排列，左上角为有效区起点。",MUTED);
        HorizontalScrollView scroll=new HorizontalScrollView(activity);
        LinearLayout choices=new LinearLayout(activity);
        scroll.addView(choices);
        body.addView(scroll);
        Plot plot=new Plot(grid);
        addPlot(plot,-2);
        TextView legend=text("",LIGHT);
        String[] labels={"全部","红","绿 1","绿 2","蓝"};
        for (int i=0;i<labels.length;i++) {
            final int lane=i-1;
            TextView button=style.label(labels[i],14,LIGHT);
            button.setMinWidth(style.dp(50));
            button.setMinHeight(style.dp(48));
            button.setGravity(Gravity.CENTER);
            button.setOnClickListener(v->{
                for (int k=0;k<choices.getChildCount();k++) {
                    View choice=choices.getChildAt(k);
                    choice.setSelected(choice==v);
                    choice.setBackground(choice==v ? style.background(0xff365471,12) : null);
                }
                plot.lane=lane;
                plot.peak=grid.max(lane);
                String caption=labels[lane+1]+" · "+(plot.peak==0 ? "各格裁切点数均为 0" :
                        "每格裁切点数\n深灰 0  ·  "+(plot.peak>1 ? "暗橙 1  →  " : "")+
                        "亮橙 "+plot.peak+"（本图最高）");
                legend.setText(caption);
                plot.setContentDescription(caption);
                plot.invalidate();
            });
            choices.addView(button);
        }
        choices.getChildAt(0).callOnClick();
    }

    private final class Plot extends View {
        final RawClipping.Grid grid;
        final Paint paint=new Paint();
        int lane,peak;
        Plot(RawClipping.Grid grid) { super(activity); this.grid=grid; }
        @Override protected void onMeasure(int widthSpec,int heightSpec) {
            int width=MeasureSpec.getSize(widthSpec);
            int height=(int)Math.min(style.dp(380),(long)width*grid.height/grid.width);
            setMeasuredDimension(width,Math.max(style.dp(64),height));
        }
        @Override protected void onDraw(Canvas canvas) {
            int w=getWidth(),h=getHeight();
            for (int y=0;y<grid.rows;y++) for (int x=0;x<grid.cols;x++) {
                int n=grid.count(y*grid.cols+x,lane);
                if (n==0) paint.setColor(0xff262f3a);
                else {
                    float intensity=peak==1 ? 1 : (n-1)/(float)(peak-1);
                    paint.setARGB(255,152+Math.round(103*intensity),69+Math.round(101*intensity),
                            29+Math.round(41*intensity));
                }
                canvas.drawRect(x*w/grid.cols,y*h/grid.rows,(x+1)*w/grid.cols,(y+1)*h/grid.rows,paint);
            }
        }
    }
}
