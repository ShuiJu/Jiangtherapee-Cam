package com.prismraw.camera;

import android.graphics.Bitmap;
import android.graphics.Rect;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CaptureResult;
import android.hardware.camera2.params.BlackLevelPattern;
import android.hardware.camera2.params.RggbChannelVector;
import android.media.Image;
import android.os.Build;
import android.util.Log;
import android.util.Size;
import java.io.IOException;
import org.json.JSONException;
import static android.hardware.camera2.CameraCharacteristics.*;

/** Collect a small Bayer preview and exact clipping while RawStore hashes the sensor rows. */
final class SavedRaw {
    private final RawCoverage coverage;
    private final int orientation;
    private int width,height,step,phase;
    private int[] pixels;
    private final float[] scale=new float[4],black=new float[4];

    private static <T> T get(CameraCharacteristics c,CameraEngine.Lens lens,Key<T> key) {
        return lens==null ? c.get(key) : lens.sensor(key);
    }

    static SavedRaw begin(Image image,CameraCharacteristics c,CaptureResult result,CameraEngine.Lens lens,
                          NdkCaptureSession.Frame frame,int orientation) {
        try {
            boolean max=Build.VERSION.SDK_INT>=31 && result!=null &&
                    Integer.valueOf(SENSOR_PIXEL_MODE_MAXIMUM_RESOLUTION).equals(result.get(CaptureResult.SENSOR_PIXEL_MODE));
            Size size=get(c,lens,max?SENSOR_INFO_PIXEL_ARRAY_SIZE_MAXIMUM_RESOLUTION:SENSOR_INFO_PIXEL_ARRAY_SIZE);
            Rect active=get(c,lens,max?SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE_MAXIMUM_RESOLUTION:
                    SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE);
            if (active==null) active=get(c,lens,max?SENSOR_INFO_ACTIVE_ARRAY_SIZE_MAXIMUM_RESOLUTION:SENSOR_INFO_ACTIVE_ARRAY_SIZE);
            Integer dynamic=frame==null ? result.get(CaptureResult.SENSOR_DYNAMIC_WHITE_LEVEL) :
                    frame.whiteLevel>0 ? Integer.valueOf(frame.whiteLevel) : null;
            Integer pattern=get(c,lens,SENSOR_INFO_COLOR_FILTER_ARRANGEMENT);
            boolean bayer=pattern!=null && pattern>=0 && pattern<4;
            RawLayout.Cfa cfa=bayer ? RawLayout.Cfa.values()[pattern] : RawLayout.Cfa.RGGB;
            int w=image.getWidth(),h=image.getHeight();
            RawLayout layout=RawLayout.sensorPlane(RawLayout.Format.RAW_SENSOR,cfa,w,h,2*w,2,
                    size.getWidth(),size.getHeight(),active.left,active.top,active.right,active.bottom,
                    dynamic,get(c,lens,SENSOR_INFO_WHITE_LEVEL));
            SavedRaw out=new SavedRaw(layout,orientation);
            if (bayer) try { out.setup(c,result,lens,frame,cfa); }
            catch (RuntimeException | OutOfMemoryError unavailable) { out.pixels=null; }
            return out;
        } catch (RuntimeException | IOException invalid) {
            Log.w("JCamRAW","Cannot map active RAW samples",invalid);
            return null;
        }
    }

    private SavedRaw(RawLayout area,int orientation) {
        coverage=new RawCoverage(area);
        this.orientation=orientation;
    }

    private void setup(CameraCharacteristics c,CaptureResult result,CameraEngine.Lens lens,
                       NdkCaptureSession.Frame frame,RawLayout.Cfa sensor) {
        RawLayout a=coverage.area;
        int w=a.right-a.left,h=a.bottom-a.top;
        step=2*((Math.max(w,h)+1023)/1024);
        width=w/step; height=h/step;
        if (width==0 || height==0) return;
        phase=a.cfa.shifted(a.left,a.top).redPhase;
        float[] offsets=frame==null ? result.get(CaptureResult.SENSOR_DYNAMIC_BLACK_LEVEL) : frame.blackLevels;
        BlackLevelPattern pattern=get(c,lens,SENSOR_BLACK_LEVEL_PATTERN);
        RggbChannelVector wb=result==null ? null : result.get(CaptureResult.COLOR_CORRECTION_GAINS);
        for (int i=0;i<4;i++) {
            int k=i^sensor.redPhase;
            black[i]=offsets!=null && offsets.length==4 ? offsets[k] :
                    pattern==null ? 0 : pattern.getOffsetForIndex(k&1,k>>1);
            float gain=wb==null ? 1 : wb.getComponent(i);
            scale[i]=gain*1.8f/Math.max(1,a.white-black[i]);
        }
        pixels=new int[width*height];
    }

    static void row(SavedRaw out,byte[] line,int y) {
        if (out==null) return;
        out.coverage.row(line,y);
        if (out.pixels!=null) out.sample(line,y);
    }

    // Sample complete 2x2 quads. Only this display proxy is white-balanced and gamma encoded.
    private void sample(byte[] line,int y) {
        RawLayout a=coverage.area;
        int row=y-a.top;
        if (row<0 || row>=height*step || row%step>1) return;
        int base=(row/step)*width,channel=phase^((row&1)<<1);
        for (int x=0;x<width;x++) {
            int at=2*(a.left+x*step);
            int rgb=row%step==0 ? 0xff000000 : pixels[base+x];
            for (int i=0;i<2;i++,at+=2) {
                int lane=channel^i;
                int code=(line[at]&255) | ((line[at+1]&255)<<8);
                int v=(int)(255*Math.sqrt(Math.max(0,Math.min(1,(code-black[lane])*scale[lane]))));
                rgb+=lane==0 ? v<<16 : lane==3 ? v : (v>>1)<<8;
            }
            pixels[base+x]=rgb;
        }
    }

    static void published(SavedRaw out,RawStore.Saved saved) {
        published(out,saved,null);
    }

    static void published(SavedRaw out,RawStore.Saved saved,ColorCalibration calibration) {
        if (out==null) return;
        try {
            saved.metadata.put("activePhotosites",out.coverage.samples).put("clippedPhotosites",out.coverage.clipped);
            if (out.pixels==null) return;
            if (calibration!=null) CaptureColor.lookup(calibration).apply(out.pixels,out.pixels.length);
            Bitmap proxy=Bitmap.createBitmap(out.pixels,out.width,out.height,Bitmap.Config.ARGB_8888);
            GalleryThumbnails.remember(saved.uri,N7DngPreview.orient(proxy,out.orientation));
        } catch (JSONException | RuntimeException | OutOfMemoryError unavailable) {
            Log.w("JCamRAW","Saved without thumbnail",unavailable);
        }
    }

    static String message(RawStore.Saved saved) {
        return saved.metadata==null ? "已保存" : RawCoverage.message(
                saved.metadata.optLong("clippedPhotosites",-1),saved.metadata.optLong("activePhotosites",0));
    }
}
