package com.prismraw.camera;

import android.app.*;
import android.content.*;
import android.graphics.*;
import android.net.Uri;
import android.os.Bundle;
import android.provider.OpenableColumns;
import android.view.*;
import android.widget.*;
import java.io.*;
import java.util.Locale;
import static com.prismraw.camera.ColorCalibration.Source;

/** Private activity. Both document results and the optional next shutter keep the original lens key. */
public final class CalibrationActivity extends Activity {
    static final int CHART=0x431;
    private static final int PICK=1;
    private ThemePalette colors;
    private String key;
    private boolean xmp,busy;
    private ColorChartTargets chart;
    private ChartImage image;
    private Pins pins;
    private TextView type,hint,stats,save;
    private ColorCalibration candidate;
    private int generation;

    static void open(MainActivity camera,String key,boolean xmp) {
        camera.startActivityForResult(new Intent(camera,CalibrationActivity.class)
                .putExtra("lens",key).putExtra("xmp",xmp),CHART);
    }
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        colors=Ui.palette(this);
        key=getIntent().getStringExtra("lens");
        if (key==null) { finish(); return; }
        xmp=getIntent().getBooleanExtra("xmp",false);
        getWindow().setStatusBarColor(colors.background);
        getWindow().setNavigationBarColor(colors.background);
        LinearLayout root=Ui.column(this);
        int pad=Ui.dp(this,16);
        root.setPadding(pad,pad,pad,pad);
        root.setBackgroundColor(colors.background);
        if (android.os.Build.VERSION.SDK_INT>=30) root.setOnApplyWindowInsetsListener((v,insets)->{
            Insets bars=insets.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout());
            v.setPadding(pad+bars.left,pad+bars.top,pad+bars.right,pad+bars.bottom);
            return insets;
        });
        setContentView(root);
        LinearLayout heading=Ui.row(this);
        heading.addView(Ui.title(this,xmp?"导入 XMP 预设":"从色卡校准",22,colors.ink),new LinearLayout.LayoutParams(0,-2,1));
        button(heading,"取消",v->finish(),false,0);
        root.addView(heading);
        Ui.gap(root,10);
        if (!xmp) {
            LinearLayout options=Ui.row(this);
            type=button(options,"",v->choose(),false,1);
            root.addView(options);
            Ui.gap(root,10);
            hint=Ui.text(this,"",14,colors.secondary);
            root.addView(hint);
            Ui.gap(root,10);
            pins=new Pins();
            root.addView(pins,new LinearLayout.LayoutParams(-1,0,1));
            LinearLayout tools=Ui.row(this);
            button(tools,"拍摄色卡",v->shoot(),false,1);
            button(tools,"选择 DNG",v->pick(),false,1);
            button(tools,"旋转标记",v->pins.rotate(),false,1);
            root.addView(tools);
        }
        stats=Ui.text(this,"正在读取预设…",14,colors.ink);
        stats.setPadding(pad,pad/2,pad,pad/2);
        stats.setBackground(Ui.shape(this,colors.card,Ui.RADIUS));
        root.addView(stats,new LinearLayout.LayoutParams(-1,-2));
        if (xmp) {
            if (state==null) pick();
            return;
        }
        Ui.gap(root,12);
        LinearLayout buttons=Ui.row(this);
        button(buttons,"计算 ΔE76",v->solve(),false,1);
        save=button(buttons,"保存到当前镜头",v->{ if (candidate!=null) save(candidate); },true,1.4f);
        root.addView(buttons);
        select(Source.valueOf(getIntent().getStringExtra("chart")==null?Source.SPYDER_PHOTO_48.name():
                getIntent().getStringExtra("chart")));
        if (getIntent().getData()!=null) read(getIntent().getData());
    }
    private TextView button(LinearLayout parent,String title,View.OnClickListener listener,boolean primary,float weight) {
        TextView v=Ui.title(this,title,15,primary?colors.onAccent:colors.accent);
        v.setPadding(Ui.dp(this,10),0,Ui.dp(this,10),0);
        v.setGravity(Gravity.CENTER);
        v.setMinHeight(Ui.dp(this,48));
        v.setBackground(Ui.ripple(this,primary?colors.accent:colors.card,Ui.RADIUS));
        v.setOnClickListener(listener);
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(weight==0?-2:0,-2,weight);
        if (parent.getChildCount()>0) lp.leftMargin=Ui.dp(this,6);
        parent.addView(v,lp);
        return v;
    }
    private void choose() {
        Source[] all=Source.values();
        String[] names=new String[all.length-1];
        for (int i=0;i<names.length;i++) names[i]=all[i+1].chart;
        new AlertDialog.Builder(this,Ui.alertTheme(this)).setTitle("选择色卡")
                .setSingleChoiceItems(names,chart.source.ordinal()-1,(d,i)->{select(all[i+1]);d.dismiss();}).show();
    }
    private void select(Source s) {
        chart=new ColorChartTargets(s);
        getIntent().putExtra("chart",s.name());
        type.setText(s.chart+"  ▾");
        hint.setText(chart.orientation+"。将四角对齐色块区外缘，避开外框。");
        pins.clear();
    }
    private void shoot() {
        if (busy) return;
        setResult(RESULT_OK,new Intent(this,CalibrationActivity.class).putExtra("lens",key)
                .putExtra("chart",chart.source.name()));
        finish();
    }
    private void pick() {
        if (busy) return;
        try {
            startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("*/*").putExtra(Intent.EXTRA_TITLE,xmp?"选择 XMP 预设":"选择 DNG 色卡照片"),PICK);
        } catch (ActivityNotFoundException e) { fail("未找到文件选择器"); }
    }
    @Override protected void onActivityResult(int request,int result,Intent data) {
        super.onActivityResult(request,result,data);
        if (request!=PICK) return;
        if (result!=RESULT_OK || data==null || data.getData()==null) { if (xmp) finish(); return; }
        getIntent().setData(data.getData());
        read(data.getData());
    }
    private String name(Uri uri) {
        try (android.database.Cursor c=getContentResolver().query(uri,new String[]{OpenableColumns.DISPLAY_NAME},null,null,null)) {
            if (c!=null && c.moveToFirst() && !c.isNull(0)) return c.getString(0).replaceFirst("(?i)\\.xmp$","");
        } catch (RuntimeException ignored) {}
        return "Adobe XMP";
    }
    private void read(Uri uri) {
        busy=true;
        if (!xmp) { image=null; pins.clear(); }
        stats.setText(xmp?"正在读取预设…":"正在解码线性 DNG…");
        new Thread(()->{
            try {
                if (xmp) {
                    try (InputStream in=getContentResolver().openInputStream(uri)) {
                        if (in==null) throw new IOException("无法打开 XMP");
                        ColorCalibration p=XmpPresetParser.parse(in,name(uri));
                        runOnUiThread(()->save(p));
                    }
                } else {
                    ChartImage loaded=ChartImage.read(this,uri);
                    runOnUiThread(()->{ if (!isDestroyed()) { busy=false; image=loaded; pins.clear(); } });
                }
            } catch (Exception | LinkageError | OutOfMemoryError e) {
                android.util.Log.w("JCamColor","Calibration import failed",e);
                runOnUiThread(()->fail(xmp && e instanceof IOException?e.getMessage():"无法读取，请选择有效的 "+(xmp?"XMP":"Bayer DNG")));
            }
        },"JCam-chart").start();
    }
    private void fail(String message) {
        if (isDestroyed()) return;
        busy=false;
        stats.setText(message);
        if (xmp) { Toast.makeText(this,message,Toast.LENGTH_LONG).show(); finish(); }
    }
    private void save(ColorCalibration p) {
        if (isDestroyed() || isFinishing()) return;
        getSharedPreferences("preferences",0).edit().putString(key,p.json()).apply();
        Toast.makeText(this,"镜头色彩校准已启用 · "+p.label,Toast.LENGTH_LONG).show();
        finish();
    }
    private void reset() {
        generation++;
        candidate=null;
        save.setEnabled(false);
        save.setAlpha(.45f);
        stats.setText(image==null?"在均匀光照下拍摄，避免反光和过曝。":"检查每个圆点是否落在对应色块中央。");
    }
    private void solve() {
        if (busy || image==null) return;
        final ColorChartTargets target=chart;
        final ChartImage picture=image;
        final double[] corners=pins.p.clone();
        int version=++generation;
        stats.setText("正在测量…");
        new Thread(()->{
            try {
                double[][] samples=ColorChartSolver.sample(target,corners,picture.bitmap.getWidth(),picture.bitmap.getHeight(),picture);
                ColorChartSolver.Result result=ColorChartSolver.solve(target,samples);
                runOnUiThread(()->{
                    if (isDestroyed() || version!=generation) return;
                    ColorChartSolver.Stats b=result.before,a=result.after;
                    stats.setText(String.format(Locale.ROOT,"ΔE76   平均 %.1f → %.1f   中位 %.1f → %.1f\nP95 %.1f → %.1f   最大 %.1f (#%d) → %.1f (#%d)%s",
                            b.mean,a.mean,b.median,a.median,b.p95,a.p95,b.max,b.worst,a.max,a.worst,
                            result.warning.isEmpty()?"":"\n"+result.warning));
                    if (a.mean<b.mean) { candidate=result.profile; save.setEnabled(true); save.setAlpha(1); }
                });
            } catch (IllegalArgumentException e) {
                runOnUiThread(()->{if (version==generation) fail(e.getMessage());});
            }
        },"JCam-chart-fit").start();
    }

    private final class Pins extends View {
        final Paint paint=new Paint(Paint.ANTI_ALIAS_FLAG|Paint.FILTER_BITMAP_FLAG);
        final double[] p=new double[8];
        float scale,left,top;
        int drag=-1;
        Pins() {
            super(CalibrationActivity.this);
            setBackground(Ui.shape(getContext(),colors.card,Ui.RADIUS));
            setContentDescription("色卡四角定位");
        }
        void clear() {
            if (image!=null) {
                int w=image.bitmap.getWidth(),h=image.bitmap.getHeight();
                double width=Math.min(w*.72,h*.72*chart.cols/(chart.rows+chart.gap));
                double height=width*(chart.rows+chart.gap)/chart.cols;
                for (int i=0;i<4;i++) {
                    p[2*i]=(w+(i==1 || i==2?width:-width))*.5;
                    p[2*i+1]=(h+(i>1?height:-height))*.5;
                }
            }
            reset(); invalidate();
        }
        void rotate() {
            if (image==null) return;
            double x=p[0],y=p[1];
            System.arraycopy(p,2,p,0,6);
            p[6]=x; p[7]=y;
            reset(); invalidate();
        }
        @Override protected void onDraw(Canvas canvas) {
            if (image==null) {
                paint.setColor(colors.secondary);
                paint.setTextSize(Ui.dp(getContext(),15));
                paint.setTextAlign(Paint.Align.CENTER);
                canvas.drawText("拍摄或选择一张色卡 DNG",getWidth()/2f,getHeight()/2f,paint);
                return;
            }
            Bitmap b=image.bitmap;
            float pad=Ui.dp(getContext(),13);
            scale=Math.min((getWidth()-2*pad)/b.getWidth(),(getHeight()-2*pad)/b.getHeight());
            if (scale<=0) return;
            left=(getWidth()-b.getWidth()*scale)/2;
            top=(getHeight()-b.getHeight()*scale)/2;
            canvas.save();
            canvas.translate(left,top);
            canvas.scale(scale,scale);
            paint.setColor(Color.WHITE);
            canvas.drawBitmap(b,0,0,paint);
            float unit=getResources().getDisplayMetrics().density/scale;
            paint.setStrokeWidth(1.4f*unit);
            for (int i=0;i<8;i+=2)
                canvas.drawLine((float)p[i],(float)p[i+1],(float)p[(i+2)%8],(float)p[(i+3)%8],paint);
            try {
                ColorChartSolver.Warp w=new ColorChartSolver.Warp(p);
                for (int i=0;i<chart.rows*chart.cols;i++) {
                    double u=chart.u(i),v=chart.v(i);
                    float x=(float)w.x(u,v),y=(float)w.y(u,v);
                    paint.setColor(Color.BLACK); canvas.drawCircle(x,y,3*unit,paint);
                    paint.setColor(Color.WHITE); canvas.drawCircle(x,y,2*unit,paint);
                }
            } catch (IllegalArgumentException ignored) { /* A corner is crossing while dragging. */ }
            for (int i=0;i<8;i+=2) {
                float x=(float)p[i],y=(float)p[i+1];
                paint.setColor(colors.accent); canvas.drawCircle(x,y,11*unit,paint);
                paint.setColor(colors.onAccent); paint.setTextSize(13*unit); paint.setTextAlign(Paint.Align.CENTER);
                canvas.drawText(String.valueOf(i/2+1),x,y+4*unit,paint);
            }
            canvas.restore();
        }
        @Override public boolean onTouchEvent(MotionEvent e) {
            if (image==null || scale<=0) return false;
            double x=(e.getX()-left)/scale,y=(e.getY()-top)/scale;
            if (e.getActionMasked()==MotionEvent.ACTION_DOWN) {
                drag=-1;
                double nearest=Ui.dp(getContext(),42)/scale;
                for (int i=0;i<8;i+=2) {
                    double distance=Math.hypot(x-p[i],y-p[i+1]);
                    if (distance<nearest) { drag=i; nearest=distance; }
                }
                return drag>=0;
            }
            if (drag>=0 && e.getActionMasked()==MotionEvent.ACTION_MOVE) {
                p[drag]=Math.max(0,Math.min(image.bitmap.getWidth()-1,x));
                p[drag+1]=Math.max(0,Math.min(image.bitmap.getHeight()-1,y));
                reset(); invalidate();
            } else if (e.getActionMasked()!=MotionEvent.ACTION_MOVE) drag=-1;
            return true;
        }
    }
}
