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
        if (shot.calibration!=null && recipe.mode!=0) recipe.exposureEv=shot.calibration.exposureEv;
        Log.i("JCamColor","mode="+recipe.mode+" stock="+recipe.filmStock+" calibration="+
                (shot.calibration==null?"off":shot.calibration.source));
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
        ColorCalibration p=r.captureCalibration;
        if (r.mode!=3 || p==null || p.matrix()==null) return prophoto;
        double[][] srgb=rows(toSrgb());
        return flat(product(ColorMath.inverse(srgb),product(rows(p.matrix()),product(srgb,rows(prophoto)))));
    }
    static void finish(EditRecipe r,Bitmap bitmap) {
        ColorCalibration p=r.captureCalibration;
        if (p==null) return;
        // Native film uses the scene matrix and exposure before spectral simulation.
        // The non-linear, display-referred XMP sliders run on the resulting sRGB.
        if (r.mode!=0) p=p.residual();
        else if (p.matrix()!=null) p=new ColorCalibration(p.source,p.label,p.timestamp,true,
                p.exposureEv,0,new double[24],null,0,0);
        apply(p,bitmap);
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
    static void apply(ColorCalibration p,Bitmap bitmap) {
        if (p==null || p.identity() || bitmap==null) return;
        long start=android.os.SystemClock.elapsedRealtime();
        DirectJpegLook look=lookup(p);
        int w=bitmap.getWidth(),h=bitmap.getHeight();
        int[] strip=new int[w*16];
        for (int y=0;y<h;y+=16) {
            int rows=Math.min(h-y,16);
            bitmap.getPixels(strip,0,w,0,y,w,rows);
            look.apply(strip,w*rows);
            bitmap.setPixels(strip,0,w,0,y,w,rows);
        }
        Log.i("JCamColor","JPEG "+w+"x"+h+" LUT ms="+(android.os.SystemClock.elapsedRealtime()-start));
    }
}
