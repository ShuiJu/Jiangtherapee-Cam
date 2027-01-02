package com.prismraw.camera;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.graphics.Bitmap;
import android.net.Uri;
import android.os.SystemClock;
import android.provider.MediaStore;
import android.util.Log;
import java.io.*;
import org.json.JSONObject;

/** Everything below the render boundary owns only the finished bitmap and immutable shot data. */
final class CaptureJpeg {
    private static native boolean encode420(Bitmap image,String path,boolean mono);
    private static volatile boolean hasEncoder=true;

    private static void compress(Bitmap image,File file,boolean direct,boolean mono) throws IOException {
        if (direct && hasEncoder && image.getConfig()==Bitmap.Config.ARGB_8888 &&
                image.getColorSpace()!=null && image.getColorSpace().isSrgb() && CaptureColor.NativeLook.available) {
            try {
                if (encode420(image,file.getPath(),mono)) {
                    Log.i("JCamColor","JPEG encoder=turbo420");
                    return;
                }
            } catch (UnsatisfiedLinkError unavailable) { hasEncoder=false; }
        }
        // Reopen with truncation in case libjpeg wrote a partial stream.
        try (OutputStream out=new BufferedOutputStream(new FileOutputStream(file),262144)) {
            if (!image.compress(Bitmap.CompressFormat.JPEG,95,out)) throw new IOException("JPEG compression failed");
        }
    }

    static void write(RawRenderPipeline owner,Context context,String name,Uri source,EditRecipe recipe,
                      Bitmap image,float ev,RenderPipeline.Callback callback,long start,double meter,boolean capture,
                      JSONObject metadata) {
        SingleDng.encode(context,image.getAllocationByteCount(),()->{
            Uri output;
            try {
                output=publish(context,name,source,image,capture,recipe,ev,metadata);
                JSONObject audit=new JSONObject().put("source",source.toString()).put("output",output.toString())
                        .put("mode",recipe.mode).put("recipe",recipe.toJson(source.toString()))
                        .put("elapsedMs",(SystemClock.elapsedRealtimeNanos()-start)/1e6)
                        .put("embeddedIcc",true).put("sourceUnmodified",true);
                boolean fast=capture && recipe.mode==0;
                if (fast) audit.put("renderer","s5m2x").put("renderEv",ev).put("autoMeter",Double.isFinite(meter));
                RawStore.audit(context,"last-render.json",audit);
                if (capture) Log.i("JCamCapture","JPEG_SAVED "+name+" source="+source+" output="+output+
                        (fast?" renderer=s5m2x ev="+ev:""));
            } catch (Exception | LinkageError | OutOfMemoryError failure) {
                Log.w("JCamCapture","JPEG_FAILED "+name,failure);
                owner.deliverJpeg(callback,null,failure);
                return;
            } finally {
                if (!image.isRecycled()) image.recycle();
            }
            owner.deliverJpeg(callback,output,null);
        });
    }

    private static Uri publish(Context context,String name,Uri source,Bitmap image,boolean capture,EditRecipe recipe,
                               float ev,JSONObject metadata) throws Exception {
        File file=File.createTempFile("jcam-export-",".jpg",context.getCacheDir());
        try {
            long started=SystemClock.elapsedRealtime();
            compress(image,file,capture,recipe.mode==2);
            CaptureColor.logStage("compress",started);
            Bitmap thumbnail=capture ? GalleryThumbnails.snapshot(image) : null;
            image.recycle();
            UltraHdr hdr=capture ? CaptureGain.single(context,source,file,metadata,recipe,ev) : null;
            return publishEncoded(context,name,source,file,thumbnail,1,hdr);
        } finally { file.delete(); }
    }

    static Uri publishEncoded(Context context,String name,Uri source,File file,Bitmap thumbnail,int orientation,UltraHdr hdr) throws Exception {
        byte[] exif=DngGuard.rawExif(file,context,source,orientation);
        long t=SystemClock.elapsedRealtime();
        ContentResolver resolver=context.getContentResolver();
        ContentValues values=new ContentValues();
        values.put("_display_name",name);
        values.put("mime_type","image/jpeg");
        values.put("relative_path","Pictures/JCam");
        values.put("is_pending",1);
        Uri output=resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,values);
        if (output==null) throw new IOException("JPEG insert failed");
        boolean published=false;
        try {
            byte[] profile=FilmEngine.asset(context,"srgb.icc");
            long copy=SystemClock.elapsedRealtime();
            for (;;) {
                // Truncate any partial HDR index or gain image before retrying the SDR spool.
                try (InputStream in=new BufferedInputStream(new FileInputStream(file));
                     OutputStream out=resolver.openOutputStream(output,"wt")) {
                    if (out==null) throw new IOException("JPEG open failed");
                    JpegProfile.publish(in,out,profile,exif,hdr,file.length());
                    break;
                } catch (IOException | RuntimeException | LinkageError | OutOfMemoryError failure) {
                    if (hdr==null) throw failure;
                    hdr=null;
                    Log.w("JCamCapture","Ultra HDR write failed, retrying SDR",failure);
                }
            }
            Log.i("JCamCapture","JPEG ultraHdr="+(hdr!=null));
            CaptureColor.logStage("replace",copy);
            values.clear();
            values.put("is_pending",0);
            if (resolver.update(output,values,null,null)!=1) throw new IOException("JPEG publish failed");
            published=true;
            CaptureColor.logStage("iccPublish",t);
            if (thumbnail!=null) GalleryThumbnails.remember(output,thumbnail);
            return output;
        } finally {
            if (!published) resolver.delete(output,null,null);
        }
    }
}
