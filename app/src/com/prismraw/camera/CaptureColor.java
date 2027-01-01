package com.prismraw.camera;

import android.content.*;
import android.graphics.Bitmap;
import android.util.Log;
import static com.prismraw.camera.DngColor.*;

/** A shutter owns one immutable profile. Never consult the current lens on a render worker. */
final class CaptureColor {
    static final String FILTER="captureJpegFilter";
    static String key(CameraEngine engine) {
        if (engine==null || engine.lens==null) return null;
        CameraEngine.Lens lens=engine.lens;
        return ColorCalibration.key(lens.openId,lens.id,engine.power.physical);
    }
    static ColorCalibration load(SharedPreferences prefs,String key) {
        return key==null?null:ColorCalibration.read(prefs.getString(key,null));
    }
    static ColorCalibration active(CameraEngine engine) {
        ColorCalibration p=load(engine.context.getSharedPreferences("preferences",0),key(engine));
        return p!=null && !p.identity()?p:null;
    }
    static void snapshot(CameraEngine engine,CaptureStyles.Shot shot) {
        shot.calibration=active(engine);
        shot.skipFilter=!engine.context.getSharedPreferences("preferences",0).getBoolean(FILTER,true);
    }
    static void prepare(CaptureStyles.Shot shot,EditRecipe recipe) {
        recipe.mode=DirectJpegLook.mode(shot.style,shot.skipFilter);
        if (recipe.mode==3) recipe.filmStock=shot.stock;
        recipe.captureCalibration=shot.calibration;
        recipe.jpegBoostEv=shot.jpegBoostEv;
        if (shot.calibration!=null && recipe.mode!=0) recipe.exposureEv=shot.calibration.exposureEv;
        if (shot.jpegBoostEv>0 && recipe.mode==2)
            recipe.exposureEv=Math.max(-5,Math.min(5,recipe.exposureEv+shot.jpegBoostEv));
        Log.i("JCamColor","mode="+recipe.mode+" stock="+recipe.filmStock+" calibration="+
                (shot.calibration==null?"off":shot.calibration.source)+
                (shot.jpegBoostEv>0?String.format(java.util.Locale.US," boostEv=%.2f",shot.jpegBoostEv):""));
    }

    private static double[][] rows(double[] v) {
        return new double[][]{{v[0],v[1],v[2]},{v[3],v[4],v[5]},{v[6],v[7],v[8]}};
    }
    static double[] fastInput(EditRecipe r,double[] camera) {
        ColorCalibration p=r.captureCalibration;
        if (p==null || p.matrix()==null) return camera;
        return flat(product(rows(p.matrix()),rows(camera)));
    }
    static double[] filmInput(EditRecipe r,double[] prophoto) {
        if (r.mode!=3) return prophoto;
        double[] out=prophoto;
        ColorCalibration p=r.captureCalibration;
        if (p!=null && p.matrix()!=null) {
            double[][] srgb=rows(toSrgb());
            out=flat(product(ColorMath.inverse(srgb),product(rows(p.matrix()),product(srgb,rows(out)))));
        }
        if (r.jpegBoostEv>0 && Double.isFinite(r.jpegBoostEv)) {
            double gain=Math.pow(2,Math.min(3.5,r.jpegBoostEv));
            double[] scaled=out.clone();
            for (int i=0;i<scaled.length;i++) scaled[i]*=gain;
            return scaled;
        }
        return out;
    }
    static double residualEv(int mode,double boostEv,double appliedEv) {
        if (mode!=0 || !(boostEv>0) || !Double.isFinite(boostEv)) return 0;
        double base=Double.isFinite(appliedEv) ? appliedEv : 0;
        return Math.max(0,Math.min(2.0,boostEv-base));
    }
    static void logStage(String name,long start) {
        Log.i("JCamColor","JPEG "+name+" ms="+(android.os.SystemClock.elapsedRealtime()-start));
    }

    static void finish(EditRecipe r,Bitmap bitmap,float appliedEv) {
        double boost=residualEv(r.mode,r.jpegBoostEv,appliedEv);
        ColorCalibration p=r.captureCalibration;
        if (p==null) {
            if (boost>0) {
                Log.i("JCamColor",String.format(java.util.Locale.US,"JPEG residual boostEv=%.2f",boost));
                apply(new ColorCalibration(ColorCalibration.Source.XMP,"JPEG boost",0,true,boost,0,new double[24],null,0,0),bitmap);
            }
            return;
        }
        // Native film uses the scene matrix and exposure before spectral simulation.
        // The non-linear, display-referred XMP sliders run on the resulting sRGB.
        if (r.mode!=0) p=p.residual();
        else if (p.matrix()!=null) p=new ColorCalibration(p.source,p.label,p.timestamp,true,
                boost+p.exposureEv,0,new double[24],null,0,0);
        else if (boost>0) p=new ColorCalibration(p.source,p.label,p.timestamp,true,
                p.exposureEv+boost,p.blacks,hslOf(p),null,p.before,p.after);
        apply(p,bitmap);
    }
    private static double[] hslOf(ColorCalibration p) {
        double[] hsl=new double[24];
        for (int i=0;i<24;i++) hsl[i]=p.adjustment(i);
        return hsl;
    }
    private static final int LUT_THREADS=Math.max(1,Math.min(4,Runtime.getRuntime().availableProcessors()/2));
    private static final int LUT_STRIP_ROWS=128;
    private static final java.util.concurrent.ThreadPoolExecutor LUT_POOL;
    static {
        if (LUT_THREADS>1) {
            int workers=LUT_THREADS-1;
            LUT_POOL=new java.util.concurrent.ThreadPoolExecutor(workers,workers,30,java.util.concurrent.TimeUnit.SECONDS,
                    new java.util.concurrent.LinkedBlockingQueue<>(),r->{
                        Thread t=new Thread(r,"JCam-lut");
                        t.setDaemon(true);
                        t.setPriority(Math.max(Thread.MIN_PRIORITY,Thread.NORM_PRIORITY-2));
                        return t;
                    });
            LUT_POOL.allowCoreThreadTimeOut(true);
        } else LUT_POOL=null;
    }
    private static ColorCalibration last;
    private static DirectJpegLook cached;
    static synchronized DirectJpegLook lookup(ColorCalibration p) {
        if (last==null || !p.json().equals(last.json())) {
            cached=new DirectJpegLook(p);
            last=p;
        }
        return cached;
    }
    private static native boolean applyLut(Bitmap bitmap,int[] table);
    static final class NativeLook {
        static final boolean available=load();
        private static boolean load() {
            try { System.loadLibrary("JCamNight"); return true; }
            catch (LinkageError unavailable) { return false; }
        }
    }
    static void apply(ColorCalibration p,Bitmap bitmap) {
        if (p==null || p.identity() || bitmap==null) return;
        long start=android.os.SystemClock.elapsedRealtime();
        DirectJpegLook look=lookup(p);
        int w=bitmap.getWidth(),h=bitmap.getHeight();
        if (bitmap.isMutable() && bitmap.getConfig()==Bitmap.Config.ARGB_8888 &&
                bitmap.getColorSpace()!=null && bitmap.getColorSpace().isSrgb() && NativeLook.available) {
            try {
                if (applyLut(bitmap,look.lut())) {
                    Log.i("JCamColor","JPEG "+w+"x"+h+" LUT native ms="+(android.os.SystemClock.elapsedRealtime()-start));
                    return;
                }
            } catch (UnsatisfiedLinkError oldLibrary) { /* Use the strip implementation. */ }
        }
        int chunk=Math.min(h,LUT_STRIP_ROWS);
        int[] strip=new int[w*chunk];
        for (int y=0;y<h;y+=chunk) {
            int rows=Math.min(h-y,chunk);
            int total=w*rows;
            bitmap.getPixels(strip,0,w,0,y,w,rows);
            if (LUT_POOL!=null && total>=250_000) {
                int parts=LUT_THREADS;
                int step=(total+parts-1)/parts;
                java.util.concurrent.CountDownLatch done=new java.util.concurrent.CountDownLatch(parts-1);
                for (int i=0;i<parts-1;i++) {
                    final int from=i*step,to=Math.min(total,from+step);
                    LUT_POOL.execute(()->{
                        try { look.apply(strip,from,to); }
                        finally { done.countDown(); }
                    });
                }
                int lastFrom=(parts-1)*step;
                if (lastFrom<total) look.apply(strip,lastFrom,total);
                boolean interrupted=false;
                while (true) {
                    try { done.await(); break; }
                    catch (InterruptedException e) { interrupted=true; }
                }
                if (interrupted) Thread.currentThread().interrupt();
            } else {
                look.apply(strip,0,total);
            }
            bitmap.setPixels(strip,0,w,0,y,w,rows);
        }
        Log.i("JCamColor","JPEG "+w+"x"+h+" LUT threads="+LUT_THREADS+" ms="+(android.os.SystemClock.elapsedRealtime()-start));
    }
}
