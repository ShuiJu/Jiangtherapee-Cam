package com.prismraw.camera;

import android.app.job.*;
import android.content.*;
import android.net.Uri;
import android.os.*;
import android.provider.MediaStore;
import org.json.JSONObject;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.security.MessageDigest;
import java.util.concurrent.*;
import java.util.regex.Pattern;

/** One bounded phone job. No camera processing or disk I/O on the UI thread. */
public final class InstantService extends JobService {
    static final int JOB=7307;
    static final String BUNDLE="4136e432c2376d91e740e246f73feec3dad78500f4de4f1a328a4ac4a63d38ed";
    private final ExecutorService worker=Executors.newSingleThreadExecutor();
    private volatile java.lang.Process process;
    private volatile boolean stopped;private static volatile boolean active;
    static android.content.SharedPreferences prefs(Context c){return c.getSharedPreferences("instant",0);}
    static synchronized boolean busy(Context c){
        if(active)return true;
        String s=prefs(c).getString("state","");boolean marked=s.equals("queued")||s.equals("running");
        if(marked&&((JobScheduler)c.getSystemService(JOB_SCHEDULER_SERVICE)).getPendingJob(JOB)==null){
            prefs(c).edit().putString("state","interrupted").putString("message","上次一瞬已中断，原图已保留，可重新处理").apply();return false;
        }
        return marked;
    }
    static synchronized void enqueue(Context c,Uri source,String preset)throws Exception{
        enqueue(c,source,preset,new JSONObject(c.getSharedPreferences("instant-capture-tuning",0).getString(source.toString(),"{}")),false);
    }
    static synchronized void enqueueCapture(Context c,Uri source,String preset,JSONObject capture)throws Exception{
        enqueue(c,source,preset,capture,true);
    }
    private static void enqueue(Context c,Uri source,String preset,JSONObject capture,boolean fromCamera)throws Exception{
        if(busy(c))throw new IOException("一瞬正在处理，请稍后再试");
        if(!preset.equals("high")&&!preset.equals("low"))throw new IOException("未知一瞬风格");
        if(capture.length()>0){android.content.SharedPreferences saved=c.getSharedPreferences("instant-capture-tuning",0);android.content.SharedPreferences.Editor e=saved.edit();if(saved.getAll().size()>=128)e.clear();e.putString(source.toString(),capture.toString()).apply();}
        PersistableBundle data=new PersistableBundle();data.putString("source",source.toString());data.putString("preset",preset);
        data.putString("captureTuning",capture.toString());
        data.putBoolean("fromCamera",fromCamera);
        boolean lock5000K=c.getSharedPreferences("processing",0).getBoolean("instant5000K",true);
        data.putBoolean("lock5000K",fromCamera?capture.optBoolean("requested5000K",lock5000K):lock5000K);
        data.putString("backend",InstantBackend.requested(c));
        data.putString("id",java.util.UUID.randomUUID().toString());
        JobInfo job=new JobInfo.Builder(JOB,new ComponentName(c,InstantService.class)).setExtras(data).setOverrideDeadline(0).build();
        prefs(c).edit().putString("state","queued").putString("message","一瞬已排队，原图已保留").remove("result").apply();
        if(((JobScheduler)c.getSystemService(JOB_SCHEDULER_SERVICE)).schedule(job)!=JobScheduler.RESULT_SUCCESS){
            prefs(c).edit().putString("state","failed").putString("message","未能排队，原图已保留").apply();
            throw new IOException("未能排队");
        }
    }
    @Override public boolean onStartJob(JobParameters job){
        stopped=false;active=true;worker.execute(()->{try{render(job);}catch(Exception e){
            if(!stopped)prefs(this).edit().putString("state","failed").putString("message","一瞬未完成："+e.getMessage()+"；原图已保留").apply();
            android.util.Log.e("JCamInstant","Processing failed",e);
        }finally{active=false;if(!stopped)jobFinished(job,false);sendBroadcast(new Intent(getPackageName()+".INSTANT_DONE").setPackage(getPackageName()));}});return true;
    }
    @Override public boolean onStopJob(JobParameters p){stopped=true;java.lang.Process active=process;if(active!=null)active.destroy();InstantGpuRuntime.cancel();InstantNpuRuntime.cancel();InstantM9.cancel();
        prefs(this).edit().putString("state","interrupted").putString("message","处理已中断，原图已保留，可重新提交").apply();return false;}
    static void cancel(Context c){prefs(c).edit().putString("message","正在取消一瞬，原图已保留").apply();((JobScheduler)c.getSystemService(JOB_SCHEDULER_SERVICE)).cancel(JOB);}
    @Override public void onDestroy(){stopped=true;InstantM9.cancel();java.lang.Process active=process;if(active!=null)active.destroy();worker.shutdownNow();super.onDestroy();}
    static String quote(String s){return "'"+s.replace("'","'\\''")+"'";}
    private int nativeProcess(File identity,File log,String... argv)throws Exception{
        java.util.ArrayList<String> command=new java.util.ArrayList<>();command.add(identity.getAbsolutePath());java.util.Collections.addAll(command,argv);
        ProcessBuilder builder=new ProcessBuilder(command).redirectErrorStream(true).redirectOutput(ProcessBuilder.Redirect.appendTo(log));builder.environment().put("LEICA_CONV_PARALLEL","1");builder.environment().put("LEICA_DIRECT_THREADS","4");java.lang.Process active=builder.start();process=active;
        boolean cpu=java.util.Arrays.stream(argv).anyMatch(s->s.endsWith("libInstantCpuPipeline.so"));
        try{if(!active.waitFor(cpu?600:150,TimeUnit.SECONDS)){active.destroy();if(!active.waitFor(8,TimeUnit.SECONDS))active.destroyForcibly();throw new IOException("手机处理超时");}
            if(stopped)throw new IOException("处理已中断");return active.exitValue();
        }catch(InterruptedException e){active.destroy();Thread.currentThread().interrupt();throw e;}finally{process=null;}
    }
    static String sha(File p)throws Exception{MessageDigest d=MessageDigest.getInstance("SHA-256");byte[] b=new byte[65536];int n;
        try(InputStream in=new FileInputStream(p)){while((n=in.read(b))!=-1)d.update(b,0,n);}
        StringBuilder s=new StringBuilder();for(byte v:d.digest())s.append(String.format(java.util.Locale.US,"%02x",v&255));return s.toString();}
    private static void copy(InputStream in,OutputStream out)throws IOException{byte[] b=new byte[65536];int n;while((n=in.read(b))!=-1)out.write(b,0,n);}
    static void verifyNativeIdentity(String log,int appUid)throws IOException{
        // SELinux domain names vary by Android release. Keep the label in native.log for diagnosis.
        String uidLine="(?m)^JCAM_NATIVE_ID uid="+appUid+" euid="+appUid+"(?:[ \\t]+[^\\r\\n]*)?$";
        if(appUid<=0||!Pattern.compile(uidLine).matcher(log).find())
            throw new IOException("一瞬运行身份校验失败（UID）");
        if(!Pattern.compile("(?m)^JCAM_NO_NEW_PRIVS[ \\t]+1[ \\t]*$").matcher(log).find())
            throw new IOException("一瞬运行身份校验失败（提权限制）");
        if(!Pattern.compile("(?m)^JCAM_CapEff:[ \\t]*0+[ \\t]*$").matcher(log).find())
            throw new IOException("一瞬运行身份校验失败（系统能力）");
    }
    private static void clearInterruptedScratch(File output)throws IOException{
        File[] children=output.listFiles();if(children==null)return;
        for(File scratch:children){
            if(!scratch.getName().matches("\\.work-[0-9a-fA-F-]{36}"))continue;
            if(java.nio.file.Files.isSymbolicLink(scratch.toPath())||!scratch.isDirectory()||!scratch.getCanonicalFile().getParentFile().equals(output.getCanonicalFile()))throw new IOException("一瞬临时目录无效");
            org.local.leicainstant.PortableInstant.clearScratch(scratch);
        }
    }
    private void render(JobParameters params)throws Exception{
        long start=SystemClock.elapsedRealtime();PersistableBundle args=params.getExtras();String preset=args.getString("preset");
        prefs(this).edit().putString("state","running").putString("message","正在准备一瞬").apply();
        File job=new File(getFilesDir(),"instant-job");job.mkdirs();
        // Only the previous, bounded work files belong here; published images are in MediaStore.
        for(String name:new String[]{"input.image","sensor.dng","root.log","native.log","report.json","input_srgb.png","result.png","native-stages.json","result.jpg"}){
            File f=new File(job,name);if(f.exists()&&!f.delete())throw new IOException("无法回收上次临时文件");
        }
        File input=new File(job,"input.image"),out=new File(job,"output");
        if(out.exists())for(String name:new String[]{"native.log","report.json","input_srgb.png","result.png","native-stages.json","result.jpg"})new File(out,name).delete();
        clearInterruptedScratch(out);
        Uri source=Uri.parse(args.getString("source"));
        try(InputStream in=getContentResolver().openInputStream(source);OutputStream dest=new FileOutputStream(input)){
            if(in==null)throw new IOException("无法打开原图");copy(in,dest);
        }
        double inputSeconds=(SystemClock.elapsedRealtime()-start)/1000.0;
        final InstantM9.Prepared m9;
        if(InstantM9.raw(input)){
            prefs(this).edit().putString("message","正在显影 RAW · 原片已保留").apply();
            JSONObject settings=new JSONObject(args.getString("captureTuning","{}"));
            boolean lock5000K=getSharedPreferences("processing",0).getBoolean("instant5000K",true);
            settings.put("lock5000K",args.getBoolean("lock5000K",lock5000K));
            m9=InstantM9.prepare(this,input,job,settings);
            if(stopped){m9.bitmap.recycle();throw new IOException("处理已中断");}
        }else m9=null;
        File identity=new File(getApplicationInfo().nativeLibraryDir,"libjcam_instant_identity.so");
        String choice=args.getString("backend","gpu"),backend=choice.equals("cpu")?"cpu":"gpu";String fallback="";
        if(backend.equals("gpu")||m9!=null){
            String message=choice.equals("cpu")?"兼容一瞬处理中 · 较慢，可继续取景":"一瞬处理中 · 可继续取景";
            prefs(this).edit().putString("runningBackend",backend).putString("message",message).apply();
            try{
                if(m9!=null)org.local.leicainstant.NpuInstant.processBitmapWithRenderer(input,m9.bitmap,out,preset,(bitmap,style,nativeLog)->m9.finish(InstantNpuRuntime.render(this,bitmap,style,nativeLog,choice.equals("cpu"))));
                else org.local.leicainstant.NpuInstant.processWithRenderer(input,out,preset,(bitmap,style,nativeLog)->InstantNpuRuntime.render(this,bitmap,style,nativeLog,false));
                if(stopped)throw new IOException("处理已中断");backend="tflite";

            }catch(Exception e){
                InstantGpuRuntime.cancel();InstantNpuRuntime.cancel();if(stopped||m9!=null)throw e;fallback=e.getClass().getSimpleName();backend="cpu";
                for(String name:new String[]{"native.log","report.json","input_srgb.png","result.png","native-stages.json","result.jpg"}){File f=new File(out,name);if(f.exists()&&!f.delete())throw new IOException("无法准备重试");}clearInterruptedScratch(out);
            }
        }
        if(backend.equals("cpu")){
            prefs(this).edit().putString("runningBackend",backend).putString("message","兼容一瞬处理中 · 较慢，可继续取景和拍摄").apply();
            File runtime=InstantCpuRuntime.install(this);if(stopped)throw new IOException("处理已中断");
            org.local.leicainstant.PortableInstant.processWithExecutor(runtime,identity,input,out,preset,(nativeLog,argv)->nativeProcess(identity,nativeLog,argv));
        }
        String log=new String(Files.readAllBytes(new File(out,"native.log").toPath()),StandardCharsets.UTF_8);
        verifyNativeIdentity(log,android.os.Process.myUid());
        boolean jpeg=backend.equals("tflite");
        File image=new File(out,jpeg?"result.jpg":"result.png"),report=new File(out,"report.json");
        JSONObject receipt=new JSONObject(new String(Files.readAllBytes(report.toPath()),StandardCharsets.UTF_8));
        boolean cameraRaw=m9!=null&&args.getBoolean("fromCamera",false);
        if(m9!=null){InstantM9.attachProfile(this,image);receipt.put("m9Frontend",m9.receipt).put("leicaSnapshotApplied",true).put("image_preparation","Per-file RAW black/white, CFA gain maps, source/target DCP, OffLineM9 AE/TMC/CC/TDL/Gamma/CV").put("outputColorSpace","Display P3 native chain").put("output_sha256",sha(image));
            if(cameraRaw)Files.copy(new File(job,"preview-lut.png").toPath(),new File(getFilesDir(),"instant-preview-factory.png").toPath(),java.nio.file.StandardCopyOption.REPLACE_EXISTING);
        }
        receipt.put("engine",backend).put("requestedBackend",choice);if(!fallback.isEmpty())receipt.put("automaticFallback",fallback);
        if(!receipt.optString("status").equals("passed")||!receipt.getJSONObject("stages").getBoolean("colorfix")||!image.isFile())
            throw new IOException("三阶段处理不完整");
        long saveStart=SystemClock.elapsedRealtime();
        ContentValues values=new ContentValues();values.put(MediaStore.Images.Media.DISPLAY_NAME,"JCam_Instant_"+System.currentTimeMillis()+(jpeg?".jpg":".png"));
        values.put(MediaStore.Images.Media.MIME_TYPE,jpeg?"image/jpeg":"image/png");values.put(MediaStore.Images.Media.RELATIVE_PATH,"Pictures/JCam/");
        values.put(MediaStore.Images.Media.IS_PENDING,1);Uri result=getContentResolver().insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,values);
        if(result==null)throw new IOException("无法保存结果");boolean published=false;
        try{try(InputStream in=new FileInputStream(image);OutputStream dest=getContentResolver().openOutputStream(result)){if(dest==null)throw new IOException("无法写入结果");copy(in,dest);}
            values.clear();values.put(MediaStore.Images.Media.IS_PENDING,0);if(getContentResolver().update(result,values,null,null)!=1)throw new IOException("无法发布结果");published=true;
        }finally{if(!published)getContentResolver().delete(result,null,null);}
        double seconds=(SystemClock.elapsedRealtime()-start)/1000.0;
        receipt.put("inputCopySeconds",inputSeconds).put("mediaSaveSeconds",(SystemClock.elapsedRealtime()-saveStart)/1000.0);
        android.util.Log.i("JCamInstant","Saved image: wall="+seconds+"s, input="+inputSeconds+"s, raw="+(m9==null?0:m9.receipt.optDouble("prepareWallSeconds"))+"s, render="+receipt.optDouble("render_seconds")+"s, finish="+receipt.optDouble("finish_seconds")+"s, save="+receipt.getDouble("mediaSaveSeconds")+"s");
        receipt.put("backend","app-uid-no-su").put("appUid",android.os.Process.myUid()).put("appWallSeconds",seconds).put("source",source.toString()).put("result",result.toString()).put("runtimeSha256",jpeg?InstantNpuRuntime.identity(this):InstantCpuRuntime.digest(this));
        RawStore.audit(this,"instant-last.json",receipt);
        prefs(this).edit().putString("state","passed").putString("result",result.toString())
                .putString("captureResultPreset",cameraRaw?preset:"")
                .putString("message",String.format(java.util.Locale.CHINA,"一瞬已保存 · %.1f 秒",seconds)).apply();
        // Keep the small numerical receipt and native log, release decoded copies.
        input.delete();image.delete();new File(out,"input_srgb.png").delete();
    }
}
