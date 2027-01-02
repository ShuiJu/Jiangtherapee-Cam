package com.prismraw.camera;

import android.content.Context;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.util.Log;
import java.io.File;
import org.json.JSONObject;

/** Read-only scene inputs. Failure leaves the complete SDR spool available for publication. */
final class CaptureGain {
    private static native byte[] encode(int fd,String primary,String job,int width,int height,int flip,
            int black,int scale,float exposure,double[] matrix,int[] phase,boolean mono,float[] range);

    static UltraHdr single(Context app,Uri source,File primary,JSONObject meta,EditRecipe r,float ev) {
        if (!CaptureColor.NativeLook.available) return null;
        try (ParcelFileDescriptor raw=app.getContentResolver().openFileDescriptor(source,"r")) {
            double[] matrix=r.mode==2 ? new double[9] : CaptureColor.fastInput(r,DngColor.cameraToSrgb(meta,r));
            double stops=r.exposureEv;
            if (r.mode==0) {
                stops=ev+CaptureColor.residualEv(0,r.jpegBoostEv,ev);
                if (r.captureCalibration!=null) stops+=r.captureCalibration.exposureEv;
            } else if (r.mode==3 && r.jpegBoostEv>0 && Double.isFinite(r.jpegBoostEv)) {
                // Equivalent to the scalar applied by CaptureColor.filmInput before the stock.
                stops+=Math.min(3.5,r.jpegBoostEv);
            }
            float[] range=new float[2];
            byte[] map=encode(raw.getFd(),primary.getPath(),null,meta.getInt("width"),meta.getInt("height"),
                    meta.getInt("flip"),0,0,(float)Math.pow(2,stops),matrix,null,r.mode==2,range);
            return new UltraHdr(map,range[0],range[1]);
        } catch (Exception|LinkageError|OutOfMemoryError failure) {
            Log.w("JCamCapture","Single gain map unavailable, preserving SDR",failure);
            return null;
        }
    }

    static UltraHdr fusion(int fd,File job,File primary,JSONObject spec,double[] matrix,int[] phase,boolean mono) {
        try {
            float[] range=new float[2];
            byte[] map=encode(fd,primary.getPath(),job.getPath(),spec.getInt("width"),spec.getInt("height"),
                    0,spec.getInt("black"),spec.getInt("scale"),(float)spec.getDouble("renderExposureScale"),
                    matrix,phase,mono,range);
            return new UltraHdr(map,range[0],range[1]);
        } catch (Exception|LinkageError|OutOfMemoryError failure) {
            Log.w("JCamCapture","Fusion gain map unavailable, preserving SDR",failure);
            return null;
        }
    }
}
