package com.prismraw.camera;

import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.util.Log;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.concurrent.ConcurrentHashMap;
import org.json.*;

/** Snapshot at shutter time, pin the RGB16 inode before packaging, publish DNG first. */
final class FusionJpeg {
    private static final ConcurrentHashMap<File,FusionJpeg> jobs=new ConcurrentHashMap<>();
    private final int style,stock;
    private final boolean enabled;
    private final ColorCalibration calibration;
    private ParcelFileDescriptor raw;

    FusionJpeg(Context app,ColorCalibration calibration) {
        SharedPreferences prefs=app.getSharedPreferences("preferences",0);
        style=prefs.getInt("singleStyle",0);
        stock=prefs.getInt("captureStock",0);
        enabled=prefs.getBoolean(CaptureColor.FILTER,true);
        this.calibration=calibration;
    }

    static void begin(File job,FusionJpeg look) {
        if(look==null) return;
        jobs.put(job,look);
        try {
            look.raw=ParcelFileDescriptor.open(new File(job,"result.dng"),ParcelFileDescriptor.MODE_READ_ONLY);
        } catch(IOException|RuntimeException|OutOfMemoryError failed) {
            Log.w("JCam","JPEG raster unavailable",failed);
        }
    }

    static boolean pending(File job) {return jobs.containsKey(job);}
    static void release(File job) {
        FusionJpeg look=jobs.remove(job);
        if(look!=null && look.raw!=null) try {look.raw.close();} catch(IOException ignored){}
    }

    private static JSONObject read(File job,String name) throws Exception {
        File file=new File(job,name);
        if(file.length()>1024*1024) throw new IOException("Invalid render metadata");
        return new JSONObject(new String(Files.readAllBytes(file.toPath()),StandardCharsets.UTF_8));
    }

    static void publish(Context app,File job,String name,RawStore.Saved saved) {
        try {
            FusionJpeg look=jobs.get(job);
            if(look==null || look.raw==null || !CaptureColor.NativeLook.available) return;
            JSONObject spec=read(job,"n7-dng.json"), classic=read(job,"n7-classic.json");
            double[] matrix=new double[9];
            int[] phase=new int[4];
            for(int i=0;i<9;i++) matrix[i]=classic.getJSONArray("cameraToSrgb").getDouble(i);
            for(int i=0;i<4;i++) phase[i]=classic.getJSONArray("cfa").getInt(i);
            int[] lut=FramingLook.fusionLut(look.style,look.stock,look.enabled,look.calibration);
            File file=new File(job,"direct.jpg");
            if(!encode(look.raw.getFd(),job.getPath(),file.getPath(),spec.getInt("width"),spec.getInt("height"),
                    spec.getInt("black"),spec.getInt("scale"),(float)spec.getDouble("renderExposureScale"),matrix,phase,lut))
                throw new IOException("Direct JPEG encoder unavailable");
            UltraHdr hdr=CaptureGain.fusion(look.raw.getFd(),job,file,spec,matrix,phase,lut!=null && look.style==2);
            look.raw.close();
            Uri output=CaptureJpeg.publishEncoded(app,name,saved.uri,file,null,spec.getInt("orientation"),hdr);
            saved.metadata.put("jpegDeferred",false).put("jpegUri",output.toString());
            if(saved.metadata.has("originalId")) DngFirst.developed(app,saved.uri,true);
            Log.i("JCamCapture","JPEG_SAVED "+name+" fused turbo420 style="+(lut==null?0:look.style)+" stock="+look.stock);
        } catch(Exception|LinkageError|OutOfMemoryError failure) {
            Log.w("JCamCapture","Fused DNG saved, JPEG deferred",failure);
        } finally {release(job);}
    }

    private static native boolean encode(int fd,String job,String path,int width,int height,int black,int scale,
                                         float exposure,double[] matrix,int[] phase,int[] lut);
}
