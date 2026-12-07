package com.prismraw.camera;

import android.content.*;
import android.database.Cursor;
import android.graphics.*;
import android.net.Uri;
import android.os.*;
import android.provider.*;
import android.system.Os;
import org.json.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.security.MessageDigest;
import java.util.*;
import java.util.zip.*;

final class JtlWorker implements AutoCloseable {
    interface Listener { void event(JSONObject e, Bitmap frame, Bitmap reference); }
    private final Context app;
    private final Uri source;
    private final String initialProfile;
    private final Listener listener;
    private final Handler ui = new Handler(Looper.getMainLooper());
    private volatile File job;
    private volatile java.lang.Process process;
    private volatile boolean closed;
    private BufferedWriter writer;
    private JSONObject waiting;
    private boolean ready, busy;
    private String stem="JCam";

    JtlWorker(Context context, Uri input, String initialProfile, Listener callback) {
        app=context.getApplicationContext(); source=input; this.initialProfile=initialProfile; listener=callback;
    }
    void start(){ new Thread(this::run,"JCam local darkroom").start(); }
    static JSONObject json(Object... pairs){
        JSONObject obj=new JSONObject();
        try { for(int i=0;i<pairs.length;i+=2)obj.put((String)pairs[i],pairs[i+1]); }
        catch(JSONException e){throw new IllegalArgumentException(e);} return obj;
    }
    private void emit(JSONObject event, Bitmap frame, Bitmap original){
        if(!closed)ui.post(()->{if(!closed)listener.event(event,frame,original);});
    }
    private static void pipe(InputStream in,OutputStream out)throws IOException{
        byte[] buf=new byte[131072]; int n; while((n=in.read(buf))!=-1)out.write(buf,0,n);
    }
    private static File child(File parent,String name)throws IOException{
        File file=new File(parent,name); if(!file.getCanonicalPath().startsWith(parent.getCanonicalPath()+File.separator))throw new IOException("资源路径异常"); return file;
    }
    private static void remove(File file){
        if(file!=null){if(!Files.isSymbolicLink(file.toPath())&&file.isDirectory()){File[] contents=file.listFiles();if(contents!=null)for(File c:contents)remove(c);}file.delete();}
    }
    private static final java.util.concurrent.atomic.AtomicBoolean preparing=new java.util.concurrent.atomic.AtomicBoolean();
    static void prepare(Context context){
        if(!preparing.compareAndSet(false,true))return;Context app=context.getApplicationContext();
        new Thread(()->{try{install(app);}catch(Exception ex){android.util.Log.w("JCamJTL","Prepare",ex);}finally{preparing.set(false);}},"JCam prepare darkroom").start();
    }
    static synchronized File install(Context app)throws Exception{
        File base=app.getNoBackupFilesDir(), target=new File(base,"jtl-103-r8-wb"), staging=new File(base,"jtl-103-installing");
        File generation=new File(target,"library-dir"); String libDir=app.getApplicationInfo().nativeLibraryDir;
        String runtimeVersion="vignette-1-night-isolated\n"+libDir;
        if(generation.isFile()&&runtimeVersion.equals(new String(Files.readAllBytes(generation.toPath()),StandardCharsets.UTF_8)))return target;
        remove(target);
        remove(staging); if(!staging.mkdir())throw new IOException("无法准备本机显影组件");
        try(ZipInputStream in=new ZipInputStream(new BufferedInputStream(app.getAssets().open("jtl-runtime.zip")))){
            ZipEntry item; while((item=in.getNextEntry())!=null){File dest=child(staging,item.getName());dest.getParentFile().mkdirs();if(item.isDirectory())dest.mkdirs();else try(OutputStream out=new FileOutputStream(dest)){pipe(in,out);} }
            File manifest=new File(staging,"native-links.json");JSONObject links=new JSONObject(new String(Files.readAllBytes(manifest.toPath()),StandardCharsets.UTF_8));
            Iterator<String> keys=links.keys();while(keys.hasNext()){String key=keys.next();File dest=child(staging,key);dest.getParentFile().mkdirs();File lib=child(new File(app.getApplicationInfo().nativeLibraryDir),links.getString(key));if(!lib.isFile())throw new IOException("组件缺失 · "+lib.getName());Os.symlink(lib.getAbsolutePath(),dest.getAbsolutePath());}
            File[] libraries=new File(libDir).listFiles(file -> file.getName().endsWith(".so") && file.isFile());
            if(libraries==null)throw new IOException("无法读取本机显影库");
            File searchPath=new File(staging,"links");
            // Keep Night runner dependencies out of the Python linker's search path.
            Set<String> nightLibraries=new HashSet<>();
            if(new File(libDir,"libJCamRawNrRunner.so").isFile()){
                try(BufferedReader reader=new BufferedReader(new InputStreamReader(
                        app.getAssets().open("rawnr-private-libs.txt"),StandardCharsets.US_ASCII))){
                    String name;
                    while((name=reader.readLine())!=null)nightLibraries.add(name);
                }
            }
            for(File library:libraries){
                String name=library.getName();
                if(nightLibraries.contains(name))continue;
                File link=new File(searchPath,name);
                if(!Files.exists(link.toPath(),LinkOption.NOFOLLOW_LINKS))
                    Os.symlink(library.getAbsolutePath(),link.getPath());
            }
            Files.write(new File(staging,"library-dir").toPath(),runtimeVersion.getBytes(StandardCharsets.UTF_8));
            if(!staging.renameTo(target))throw new IOException("显影组件初始化失败");return target;
        }finally{remove(staging);}
    }
    private synchronized void advance() throws IOException{
        if(closed||!ready||busy||waiting==null||writer==null)return;
        new File(job,"cancel").delete();writer.write(waiting.toString());writer.newLine();writer.flush();waiting=null;busy=true;
    }
    synchronized void request(JSONObject cmd){
        waiting=cmd;
        try{if(busy&&job!=null)new File(job,"cancel").createNewFile();advance();}catch(IOException e){emit(json("event","error","text",e.toString()),null,null);}
    }
    synchronized void cancel(){waiting=null;try{if(job!=null)new File(job,"cancel").createNewFile();}catch(IOException ignored){} }
    private void run(){
        try{
            File base=new File(app.getCacheDir(),"jtl-jobs");base.mkdirs();
            File[] stale=base.listFiles((dir,name)->name.startsWith("frame-"));
            if(stale!=null)for(File item:stale)if(System.currentTimeMillis()-item.lastModified()>86400000L)remove(item);
            job=Files.createTempDirectory(base.toPath(),"frame-").toFile();
            File runtime=install(app);if(closed)return;
            try(Cursor c=app.getContentResolver().query(source,new String[]{OpenableColumns.DISPLAY_NAME},null,null,null)){
                if(c!=null&&c.moveToFirst()&&!c.isNull(0))stem=c.getString(0).replaceFirst("(?<=.)\\.[^.]+$","").replaceAll("[^\\p{L}\\p{N}._-]","_"); }
            stem=stem.substring(0,Math.min(70,stem.length()));File input=new File(job,"input.dng");
            MessageDigest digest=MessageDigest.getInstance("SHA-256");
            try(InputStream in=app.getContentResolver().openInputStream(source);OutputStream out=new FileOutputStream(input)){
                if(in==null)throw new IOException("无法打开原片");byte[] buf=new byte[262144];int n;
                while((n=in.read(buf))!=-1){if(closed)return;out.write(buf,0,n);digest.update(buf,0,n);} }
            StringBuilder hash=new StringBuilder();for(byte b:digest.digest())hash.append(String.format(Locale.ROOT,"%02x",b&255));
            String lib=app.getApplicationInfo().nativeLibraryDir;
            ProcessBuilder pb=new ProcessBuilder(lib+"/libjtlrunner.so","-BusS",runtime+"/jtl/mobile.py",input.getPath()).directory(job);
            Map<String,String> env=pb.environment();env.put("LD_LIBRARY_PATH",runtime+"/links");env.put("JTL_LIB",lib);env.put("JTL_INITIAL_PROFILE",initialProfile);env.put("PYTHONHOME",runtime.getPath());env.put("PYTHONPATH",runtime+"/stdlib.zip:"+runtime+"/python:"+runtime+"/jtl");env.put("HOME",job.getPath());env.put("TMPDIR",job.getPath());env.put("OPENBLAS_NUM_THREADS","1");
            File cache=new File(app.getCacheDir(),"jtl-preview-v5");cache.mkdirs();env.put("JTL_PREVIEW_CACHE",new File(cache,hash+".npz").getPath());
            pb.redirectError(new File(job,"engine.log"));synchronized(this){if(closed)return;process=pb.start();writer=new BufferedWriter(new OutputStreamWriter(process.getOutputStream(),StandardCharsets.UTF_8));}
            try(BufferedReader lines=new BufferedReader(new InputStreamReader(process.getInputStream(),StandardCharsets.UTF_8))){String line;while(!closed&&(line=lines.readLine())!=null){
                JSONObject e=new JSONObject(line);String type=e.optString("event");Bitmap frame=decode(e,"file"),original=decode(e,"source");
                if(type.equals("exported")){try{e.put("uri",publish(e).toString());}catch(Exception problem){e=json("event","error","id",e.optInt("id"),"text","保存失败 · "+problem.getMessage());}}
                emit(e,frame,original);
                synchronized(this){if(type.equals("source"))ready=true;if(Arrays.asList("view","layer","motion","exported","error","cancelled").contains(type))busy=false;advance();}
            }}
            if(!closed&&process.waitFor()!=0){
                File log=new File(job,"engine.log");if(log.length()>0&&log.length()<131072){String reason=new String(Files.readAllBytes(log.toPath()),StandardCharsets.UTF_8);android.util.Log.w("JCamJTL",reason.substring(Math.max(0,reason.length()-1600)));}
                throw new IOException("显影组件启动失败，可重新打开原片");}
        }catch(Exception err){if(!closed)emit(json("event","error","text",String.valueOf(err.getMessage())),null,null);}
        finally{synchronized(this){if(process!=null){process.destroyForcibly();try{process.waitFor();}catch(InterruptedException e){Thread.currentThread().interrupt();}}writer=null;}remove(job);}
    }
    private Bitmap decode(JSONObject e,String key)throws IOException{return e.has(key)?BitmapFactory.decodeFile(child(job,e.optString(key)).getPath()):null;}
    private Uri publish(JSONObject event)throws Exception{
        List<Uri> rows=new ArrayList<>();List<File> files=new ArrayList<>();ContentResolver resolver=app.getContentResolver();boolean done=false;
        try{
            String profile=event.optString("profile","vivid");String name=stem+"-Leica-"+(profile.equals("classic")?"Classic":"Vivid")+"-"+System.currentTimeMillis();
            for(String key:new String[]{"tiff","jpeg","pixels"})if(event.has(key)){
                File data=child(job,event.getString(key));files.add(data);boolean dng=key.equals("pixels"),jpeg=key.equals("jpeg");
                ContentValues values=new ContentValues();values.put("_display_name",name+(dng?".dng":jpeg?".jpg":".tif"));values.put("mime_type",dng?"image/x-adobe-dng":jpeg?"image/jpeg":"image/tiff");values.put("relative_path","Pictures/JCam/ToLeica/");values.put("is_pending",1);
                Uri row=resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,values);if(row==null)throw new IOException("无法创建相册文件");rows.add(row);
                try(InputStream in=new FileInputStream(data);OutputStream out=resolver.openOutputStream(row,"w")){if(out==null)throw new IOException("无法写入相册");if(dng)out.write(ColorDng.jtlHeader(event.getInt("width"),event.getInt("height")));pipe(in,out);}
            }
            ArrayList<ContentProviderOperation> ops=new ArrayList<>();for(Uri row:rows)ops.add(ContentProviderOperation.newUpdate(row).withValue("is_pending",0).withExpectedCount(1).build());
            synchronized(this){if(closed)throw new IOException("已取消");resolver.applyBatch(MediaStore.AUTHORITY,ops);done=true;}
            for(Uri row:rows)DevelopQueue.completed(app,source,row);return rows.get(rows.size()-1);
        }finally{if(!done)for(Uri row:rows)resolver.delete(row,null,null);for(File file:files)file.delete();}
    }
    public synchronized void close(){closed=true;if(process!=null)process.destroyForcibly();}
}

