package com.prismraw.camera;
import android.graphics.Bitmap;
final class NativeRaw {
 static final class Cancellation { volatile boolean cancelled; volatile int percent=-1; }
 static {System.loadLibrary("prism");}
 // Buffers are disjoint native-order ByteBuffer views and strides count 16-bit samples.
 static native void vivoDeRaw(java.nio.ByteBuffer y, java.nio.ByteBuffer uv, java.nio.ByteBuffer output,
         int width, int height, int yStride, int uvStride, int outputStride,
         int[] gamma, float[] inverseCcm, float[] gains, int bayerId, int bits, int threads)
         throws java.io.IOException;
 static native void packJxl(int source,int output,java.nio.ByteBuffer plane,int stride,int width,int height) throws java.io.IOException;
 // Only AMaZE uses libprism's OpenMP team. Keep GPU sessions on their original thread.
 private static final PrismWorker demosaic=new PrismWorker("Prism AMaZE");
 // Streaming waits for rows from a child process and must not stall camera renders.
 private static final PrismWorker stream=new PrismWorker("Prism JSR");
 static boolean previewAvailable(){return !demosaic.busy();}
 static void prepare(long handle,android.content.res.AssetManager assets,int method,boolean full,Cancellation token) throws java.io.IOException {
  if(method!=RawDecoder.AMAZE){
   prepareDecode(handle,assets,method,full,token);
   return;
  }
  demosaic.call(()->{prepareDecode(handle,assets,method,full,token);return null;});
 }
 static float capture(long handle,Bitmap target,double[] matrix,double ev) throws java.io.IOException {
  long queued=android.os.SystemClock.elapsedRealtime();
  return demosaic.call(()->{
   long entered=android.os.SystemClock.elapsedRealtime();
   try { return renderCapture(handle,target,matrix,ev); }
   finally { android.util.Log.d("RawTime","capture waitMs="+(entered-queued)+" jniMs="+(android.os.SystemClock.elapsedRealtime()-entered)); }
  });
 }
 static String streamPreview(int raw,int lut,int output,int w,int h,int red,double[] matrix,double unit) throws java.io.IOException {
  return stream.call(()->jsrPreview(raw,lut,output,w,h,red,matrix,unit));
 }
 private static native void prepareDecode(long handle,android.content.res.AssetManager assets,int method,boolean full,Cancellation token) throws java.io.IOException;
 static native void colorInput(long handle, double[] cameraToProphoto, double[] prophotoToSrgb, java.nio.ByteBuffer output) throws java.io.IOException;
 static native String decodeStats(long handle);
 static native void dropFull(long handle);
 static native long open(int fd) throws java.io.IOException;
 static native String metadata(long handle);
 static native int[] k14Mosaic(long handle,String output) throws java.io.IOException;
 static native int[] n7Mosaic(long handle,String output,String censor,String sensorCodes) throws java.io.IOException;
 static native String classicSpec(long handle) throws java.io.IOException;
 static native String greenAudit(long handle);
 static native String spectralStats();
 static native String spectralTiming();
 static native void linearPreview(long handle,Bitmap bitmap) throws java.io.IOException;
 private static native String jsrPreview(int rawFd,int lutFd,int outputFd,int width,int height,int redPhase,double[] matrix,double unit) throws java.io.IOException;
 static native void render(long handle,Bitmap target,double[] matrix,double[] params,int mode,float[] film,double[] srgb,boolean full) throws java.io.IOException;
 private static native float renderCapture(long handle,Bitmap target,double[] cameraToSrgb,double autoEv) throws java.io.IOException;
 static native void close(long handle);
 static void spectral(long handle,android.content.res.AssetManager assets,Bitmap target,double[] cameraToEngine,double[] engineToSrgb,int stock,double exposure,double grain,double halation,boolean scanFilm,boolean full,boolean accelerated,Cancellation cancellation) throws java.io.IOException{
  spectralGraded(handle,assets,target,cameraToEngine,engineToSrgb,stock,exposure,grain,halation,scanFilm,full,accelerated,cancellation,null);
 }
 static native void spectralGraded(long handle,android.content.res.AssetManager assets,Bitmap target,double[] cameraToEngine,double[] engineToSrgb,int stock,double exposure,double grain,double halation,boolean scanFilm,boolean full,boolean accelerated,Cancellation cancellation,double[] curve) throws java.io.IOException;
}
