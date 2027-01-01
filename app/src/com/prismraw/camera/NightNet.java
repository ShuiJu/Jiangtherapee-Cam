package com.prismraw.camera;
import android.app.ActivityManager;
import android.content.Context;
import android.graphics.Bitmap;
import android.util.Log;
import android.content.res.AssetFileDescriptor;
import com.qualcomm.qti.QnnDelegate;
import org.tensorflow.lite.Interpreter;
import java.io.*;
import java.lang.ref.SoftReference;
import java.nio.*;
import java.nio.channels.FileChannel;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicReference;
final class NightNet implements AutoCloseable {
 static final String MODEL="night601750";
 static final String TOKEN="ntc5b0a6150e3d44497b5101828b241233e2f1445a1bab2283b78c0ef264579b6d";
 private static volatile FutureTask<Boolean> warming;
 private static final ThreadPoolExecutor setup=FirstRunState.accelerator, cpu=BoundedWait.lane("night-cpu");
 static File cacheDir(Context app){
    return CachePreferences.cache(app).model(TOKEN);
 }
 static synchronized void resetPreparation() throws IOException {
    if(setup.getActiveCount()!=0) throw new IOException("请等准备完成后再试");
    warming=null;
 }
 static synchronized void warm(Context c,boolean retry){
   if(!N7Htp.supportsHtp(c)||(warming!=null&&(!retry||!warming.isDone())))return;
   Context app=c.getApplicationContext();
   FutureTask<Boolean> task=new FutureTask<>(()->{
     try(NightNet net=new NightNet(app,true)){return true;}
     catch(Exception|LinkageError|OutOfMemoryError e){Log.w("Night20","HTP prepare",e);return false;}
   });
   try {setup.purge();setup.execute(task);warming=task;}
   catch(RejectedExecutionException busy){warming=null;Log.w("Night20","Backend still busy",busy);}
 }
 static boolean awaitWarm(BoundedWait.Deadline deadline)throws Exception{
     FutureTask<Boolean> f=warming;
     if(f==null||f.isCancelled())return false;
     return deadline.get(f);
 }
 private ByteBuffer source;
 private boolean recovered;
 private void compile(ByteBuffer model,File libs,File cache) throws Exception {
    model.rewind();
    open(model,libs,cache,true);
 }
 static boolean isNight(int mode){return mode==11;}
 static long limit(long safe,boolean night){return night&&safe>0&&safe<Long.MAX_VALUE/2?safe*2:safe;}
 static int[] order(int count){
   if(count!=20)throw new IllegalArgumentException("Night requires 20 RAWs");
   int[] ids=new int[count];for(int i=0;i<count;i++)ids[i]=i;
   ids[0]=9;ids[9]=0;return ids;
 }
 private QnnDelegate delegate;
 private Interpreter it;
 private Context app;
 private N7CaptureDiagnostics diagnostics;
 private boolean running,closed;
 private static final AtomicBoolean occupied=new AtomicBoolean();
 private static final AtomicReference<SoftReference<Buffers>> idle=new AtomicReference<>();
 static void trimIdle(){idle.set(null);}
 private static final class Buffers {
    final ByteBuffer first,result;
    Buffers(int side){
       result=buffer(NightMemoryPlan.output(side));
       first=buffer(NightMemoryPlan.FRAMES*result.capacity());
    }
    ByteBuffer second;
    long bytes(){return result.capacity()+(second==null?1L:2L)*first.capacity();}
 }
 private Buffers buffers;
 private N7Job.Progress progress;
 private int side;
 static ByteBuffer buffer(int len){return ByteBuffer.allocateDirect(len).order(ByteOrder.nativeOrder());}
 NightNet(Context app,boolean htp)throws Exception{
    this.app=app.getApplicationContext();
    File libs=new File(app.getApplicationInfo().nativeLibraryDir);
    File cache=cacheDir(app);
    ByteBuffer model;
    try(AssetFileDescriptor afd=app.getAssets().openFd("n7v5/"+MODEL+".tflite");FileInputStream f=new FileInputStream(afd.getFileDescriptor())){
       model=f.getChannel().map(FileChannel.MapMode.READ_ONLY,afd.getStartOffset(),afd.getLength());
    }
    long start=android.os.SystemClock.elapsedRealtime();
    if(htp) {
       if(!TOKEN.equals(HtpCache.token("nt",model))) throw new IOException("Night model identity changed");
       CachePreferences.cache(app).migrate(new File(app.getCodeCacheDir(),"night-601750-"+android.os.Build.FINGERPRINT.hashCode()),TOKEN);
       source=model;
       HtpCache.recover(cache,()->{compile(model,libs,cache);return null;});
    } else open(model,libs,cache,false);
    Log.i("Night20",backend()+" ready ms="+(android.os.SystemClock.elapsedRealtime()-start));
 }
 NightNet(ByteBuffer model,File libs,File cache)throws Exception{open(model,libs,cache,true);}
 void open(ByteBuffer model,File libs,File cache,boolean htp)throws Exception{
    Interpreter.Options opts=new Interpreter.Options().setUseXNNPACK(!htp).setNumThreads(htp?3:5);
    try {
     if(htp){
       QnnDelegate.Options op=new QnnDelegate.Options();
       op.setBackendType(QnnDelegate.Options.BackendType.HTP_BACKEND);
       op.setLibraryPath(new File(libs,"libQnnHtp.so").getPath());op.setSkelLibraryDir(libs.getPath());
       op.setHtpPrecision(QnnDelegate.Options.HtpPrecision.HTP_PRECISION_FP16);
       op.setHtpPerformanceMode(QnnDelegate.Options.HtpPerformanceMode.HTP_PERFORMANCE_BURST);
       op.setHtpUseConvHmx(QnnDelegate.Options.HtpUseConvHmx.HTP_CONV_HMX_ON);
       op.setLogLevel(Log.isLoggable("JCamHTP",Log.DEBUG)
               ? QnnDelegate.Options.LogLevel.LOG_LEVEL_INFO : QnnDelegate.Options.LogLevel.LOG_LEVEL_ERROR);
       if(cache.isDirectory()||cache.mkdirs()){op.setModelToken(TOKEN);op.setCacheDir(cache.getPath());}
       delegate=new QnnDelegate(op);opts.addDelegate(delegate);
     }
     if(!htp){
       if(app==null || PowerInventory.resources(app).memory<CaptureBudget.peak(NightMemoryPlan.CPU_ARENA))
          throw new IOException("Night CPU arena unavailable");
       model=NightCpuModel.resize(model);
     }
     it=new Interpreter(model,opts);
     side=it.getInputTensor(0).shape()[1];
     if(side!=(htp?NightMemoryPlan.SIDE:NightMemoryPlan.CPU_SIDE)||!Arrays.equals(it.getInputTensor(0).shape(),new int[]{NightMemoryPlan.FRAMES,side,side,12})
             ||!Arrays.equals(it.getOutputTensor(0).shape(),new int[]{1,side,side,12})
             ||it.getInputTensor(0).numBytes()!=NightMemoryPlan.FRAMES*NightMemoryPlan.output(side)
             ||it.getOutputTensor(0).numBytes()!=NightMemoryPlan.output(side))throw new IOException("Night tensor shape");
    }catch(Exception|LinkageError|OutOfMemoryError e){releaseBackend();throw e;}
 }
 private void releaseBackend(){
    Interpreter model=it;QnnDelegate accelerator=delegate;
    it=null;delegate=null;
    try {if(model!=null)model.close();}
    finally {if(accelerator!=null)accelerator.close();}
 }
 public void close(){
    synchronized(this){if(closed)return;closed=true;if(running)return;}
    releaseBackend();
 }
 // A stuck delegate close must not keep the job or first-run screen waiting.
 // The closer retains ownership even if its caller is interrupted or times out.
 void closeBounded(){
    FutureTask<Void> closer=new FutureTask<>(this::close,null);
    BoundedWait.daemon("night-close",closer).start();
    try{closer.get(BoundedWait.Stage.EXIT.limit,TimeUnit.NANOSECONDS);}
    catch(InterruptedException interrupted){Thread.currentThread().interrupt();}
    catch(TimeoutException|ExecutionException error){Log.w("Night20","Backend close",error);}
 }
 private void invoke(int i,int n)throws Exception{
    if(Thread.currentThread().isInterrupted())throw new InterruptedException("Night inference cancelled");
    ByteBuffer a=(i&1)==0||buffers.second==null?buffers.first:buffers.second;
    a.rewind();buffers.result.rewind();
    try {it.run(a,buffers.result);}
    catch(RuntimeException|LinkageError rejected) {
       if(delegate==null || source==null || recovered || Thread.currentThread().isInterrupted())throw rejected;
       recovered=true;
       releaseBackend();
       File cache=cacheDir(app);
       HtpCache.remove(cache);
       compile(source,new File(app.getApplicationInfo().nativeLibraryDir),cache);
       a.rewind();buffers.result.rewind();it.run(a,buffers.result);
    }
    if(Thread.currentThread().isInterrupted())throw new InterruptedException("Night inference cancelled");
    if(progress!=null)progress.update(i+1,n);
 }
 private native double[] process(String root,int width,int height,int flip,int[] phase,float[] noise,double[] color,float scale,Bitmap bitmap,ByteBuffer a,ByteBuffer b,ByteBuffer out,int side)throws IOException;
 private native double[] processSingle(String root,int width,int height,int flip,int[] phase,float[] noise,double[] color,float scale,Bitmap bitmap,ByteBuffer a,ByteBuffer out,int side)throws IOException;
 private static native int packLanes();
 private static NightMemoryPlan plan(Context app,int w,int h,int compact,boolean bitmapLive,Buffers cached,boolean loaded)throws IOException{
    if(packLanes()!=NightMemoryPlan.LANES)throw new IOException("Night pack lane mismatch");
    long available=0;
    if(app!=null){
       ActivityManager manager=app.getSystemService(ActivityManager.class);
       if(manager==null)throw new IOException("Night memory information unavailable");
       ActivityManager.MemoryInfo info=new ActivityManager.MemoryInfo();
       manager.getMemoryInfo(info);
       if(!info.lowMemory)available=Math.max(0,info.availMem-info.threshold);
    }else{
       // Standalone model runner has no Application or system memory service.
       Runtime vm=Runtime.getRuntime();
       available=vm.maxMemory()-(vm.totalMemory()-vm.freeMemory());
    }
    NightMemoryPlan p=new NightMemoryPlan(w,h,compact,available,bitmapLive,cached==null?0:cached.bytes(),loaded);
    Log.i("Night20","bitmapLive="+bitmapLive+" compact="+compact+" available="+available
            +" single="+p.singlePeak+" double="+p.doublePeak+" mode="+p.mode);
    if(p.mode==NightMemoryPlan.Mode.REFUSE){
       idle.set(null);
       throw new IOException("Night PEAK_MEMORY required="+p.singlePeak+" available="+p.available);
    }
    return p;
 }
 static void checkBitmap(Context app,int w,int h,int compact)throws IOException{
    plan(app,w,h,compact,false,null,false);
 }
 double[] run(File root,int w,int h,int flip,int[] cfa,float[] noise,double[] color,float scale,Bitmap bitmap,N7Job.Progress callback)throws Exception{
    System.loadLibrary("JCamNight");
    synchronized(this){
       if(closed||!occupied.compareAndSet(false,true))throw new IOException("Night busy or closed");
       running=true;
    }
    boolean completed=false;
    try{
       progress=callback;
       SoftReference<Buffers> ref=idle.getAndSet(null);
       Buffers cached=ref==null||side!=NightMemoryPlan.SIDE?null:ref.get();
       int compact=0;
       for(int i=0;i<NightMemoryPlan.FRAMES;i++)if(new File(root,i+".levels").isFile())compact++;
       NightMemoryPlan p=plan(app,w,h,compact,bitmap!=null,cached,true);
       ProcessingPolicy policy=diagnostics==null?ProcessingPolicy.BALANCED:diagnostics.policy;
       buffers=cached==null?new Buffers(side):cached;
       if(policy.nightMode(p)==NightMemoryPlan.Mode.SINGLE)buffers.second=null;
       else if(buffers.second==null){
          try{buffers.second=buffer(buffers.first.capacity());}
          catch(OutOfMemoryError pressure){Log.w("Night20","Single input after allocation refusal");}
       }
       boolean single=buffers.second==null;
       if(diagnostics!=null)diagnostics.nightBuffers=single?NightMemoryPlan.Mode.SINGLE:NightMemoryPlan.Mode.DOUBLE;
       if(diagnostics!=null)diagnostics.stage("Night "+(single?"SINGLE":"DOUBLE")+" bytes="+buffers.bytes()
             +" remainingPeak="+(single?p.singlePeak:p.doublePeak)+" available="+p.available);
       double[] values;
       if(single) {
          // An old library must never prefetch into a live input.
          try {values=processSingle(root.getPath(),w,h,flip,cfa,noise,color,scale,bitmap,buffers.first,buffers.result,side);}
          catch(UnsatisfiedLinkError old){throw new IOException("Night SINGLE requires paired native library",old);}
       } else values=process(root.getPath(),w,h,flip,cfa,noise,color,scale,bitmap,buffers.first,buffers.second,buffers.result,side);
       if(values==null || (values.length!=CaptureProvenance.Raster.LEGACY
             && values.length!=CaptureProvenance.Raster.EXTENDED))throw new IOException("Night native metrics");
       completed=true;
       return values;
    }finally{
       try{if(completed && side==NightMemoryPlan.SIDE)idle.set(new SoftReference<>(buffers));}
       finally{
          buffers=null;progress=null;
          boolean release;
          synchronized(this){running=false;release=closed;}
          occupied.set(false);
          if(release)releaseBackend();
       }
    }
 }
 static NightNet prepare(Context c,boolean htp)throws Exception{
    return prepare(c,htp,new BoundedWait.Deadline(BoundedWait.Stage.BACKEND));
 }
 static NightNet prepare(Context c,boolean htp,BoundedWait.Deadline deadline)throws Exception{
    Context app=c.getApplicationContext();
    if(!htp)CpuFallback.require(app);
    ThreadPoolExecutor lane=htp?setup:cpu;
    lane.purge();
    try{return BoundedWait.open(lane,()->new NightNet(app,htp),deadline);}
    catch(RejectedExecutionException busy){throw new IOException("Night backend busy",busy);}
 }
 static NightNet load(Context c,N7CaptureDiagnostics diag)throws Exception{
    NightNet net=null;
    boolean useHtp=N7Htp.supportsHtp(c);
    BoundedWait.Deadline deadline=new BoundedWait.Deadline(BoundedWait.Stage.HTP_COMPILE);
    if(useHtp)try{
       net=prepare(c,true,deadline);
    }catch(InterruptedException interrupted){throw interrupted;}
    catch(Exception|LinkageError error){

       Log.w("Night20","HTP unavailable",error);
    }
    if(net==null){diag.stage("Night · CPU");net=prepare(c,false);}
    net.diagnostics=diag;
    return net;
 }
 String backend(){return delegate==null?"XNNPACK CPU":"Qualcomm HTP";}
}
