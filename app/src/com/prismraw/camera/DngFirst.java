package com.prismraw.camera;

import android.content.Context;
import android.content.res.AssetFileDescriptor;
import android.database.Cursor;
import android.graphics.Bitmap;
import android.graphics.Matrix;
import android.net.Uri;
import android.provider.MediaStore;
import android.util.Log;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import org.json.JSONObject;
import static com.prismraw.camera.DngFirstStore.*;
import com.prismraw.camera.ProcessingModel.Kind;

/** DNG publication and later, user-initiated development have separate owners. */
final class DngFirst {
    private static final Set<String> publishing=ConcurrentHashMap.newKeySet();

    private static DngFirstStore store(Context app) {
        return new DngFirstStore(new File(app.getNoBackupFilesDir(),"dng-first-v1").toPath());
    }

    static boolean enabled(Context context) {
        return context.getSharedPreferences("preferences",0).getBoolean(KEY,true);
    }

    private static boolean defer(Context context,int w,int h) {
        return large(w,h) && enabled(context);
    }

    // Use the same preference as the spool and stride checks, even for a queued job.
    static Bitmap nanoBitmap(int w,int h,N7CaptureDiagnostics diag) throws IOException {
        boolean deferred=large(w,h);
        if (diag.boundedPreviewRequired && !deferred)
            throw new IOException("解码尺寸与大图预览预算不符");
        return bitmap(w,h,diag.application(),deferred);
    }

    static Bitmap bitmap(int w,int h,Context context) throws IOException {
        return bitmap(w,h,context,large(w,h));
    }

    private static Bitmap bitmap(int w,int h,Context context,boolean deferred) throws IOException {
        if (deferred) {
            store(context).checkCapacity();
            int edge=Math.max(w,h);
            try {
                return Bitmap.createBitmap(dimension(w,edge),dimension(h,edge),Bitmap.Config.ARGB_8888);
            } catch (OutOfMemoryError | IllegalArgumentException unavailable) {
                return null; // Large production capture, never a Nano graph fixture.
            }
        }
        return Bitmap.createBitmap(w,h,Bitmap.Config.ARGB_8888);
    }

    static void thumbnail(N7CaptureDiagnostics diag,File job,Bitmap bitmap,int flip) {
        if (bitmap==null) return;
        Bitmap sensor=bitmap;
        try {
            if (!new File(job,"n7-preview-ok").isFile()) return;
            int degrees=flip==6?-90:flip==5?90:flip==3?180:0;
            if (degrees!=0) {
                Matrix rotation=new Matrix();
                rotation.setRotate(degrees);
                sensor=Bitmap.createBitmap(bitmap,0,0,bitmap.getWidth(),bitmap.getHeight(),rotation,true);
            }
            try (OutputStream out=new BufferedOutputStream(new FileOutputStream(new File(job,"dng-preview.jpg")))) {
                if (!sensor.compress(Bitmap.CompressFormat.JPEG,diag.policy.previewQuality,out))
                    throw new IOException("预览编码失败");
            }
            diag.previewEncoded=true;
        } catch (IOException | RuntimeException | OutOfMemoryError unavailable) {
            new File(job,"dng-preview.jpg").delete();
            Log.w("JCam","Packing without an embedded preview",unavailable);
        } finally { if (sensor!=bitmap && sensor!=null) sensor.recycle(); }
    }

    static ProcessBuilder engine(Context app,File job,String script,File log) throws Exception {
        ProcessBuilder child=JsrSfProcessor.engine(app,job,script,log);
        child.environment().put("N7_DNG_ROOT",store(app).root.toString());
        return child;
    }

    // Selection follows the bitmap actually allocated, even if preferences change during fusion.
    static boolean nano(N7CaptureDiagnostics diag,File job,Bitmap bitmap,int w,int h) throws IOException {
        return reserve(diag,job,bitmap,2*w,2*h);
    }

    static synchronized boolean reserve(N7CaptureDiagnostics diag,File job,Bitmap bitmap,int w,int h) throws IOException {
        diag.task.fused();
        FusionJpeg.begin(job,diag.look);
        int bw=bitmap==null?0:bitmap.getWidth(),bh=bitmap==null?0:bitmap.getHeight();
        boolean rotate=bitmap!=null && (bw>bh)!=(w>h);
        int x=rotate?h:w,y=rotate?w:h,edge=Math.max(w,h);
        if (bw==x && bh==y) return false;
        if (!large(w,h) || bitmap!=null && (bw!=dimension(x,edge) || bh!=dimension(y,edge)))
            throw new IOException("预览尺寸与原片不符");
        Kind kind=diag.task.kind;
        String name=diag.photoName(x,y);
        if (kind==Kind.NIGHT) name=name.replace("N7V5","Night");
        Entry entry=store(diag.application()).create(diag.task.id,kind,name+".dng",job.getName(),w,h,"");
        try { atomic(job.toPath().resolve("dng-first"),entry.id.getBytes(StandardCharsets.US_ASCII)); }
        catch (IOException failed) {
            store(diag.application()).discard(entry);
            throw failed;
        }
        diag.stage("封装全尺寸 DNG，随后生成 JPEG");
        return true;
    }

    static boolean deferred(File job) { return FusionJpeg.pending(job) || new File(job,"dng-first").isFile(); }

    // Single-frame RawStore has already cleared IS_PENDING. No second DNG insertion.
    static void single(CameraEngine engine,RawStore.Saved saved) {
        single(engine.context,engine.power.single,saved);
    }

    static synchronized void single(Context app,ProcessingModel.Job task,RawStore.Saved saved) {
        if (saved==null || saved.metadata==null || saved.name==null || !saved.name.endsWith(".dng")) return;
        int w=saved.metadata.optInt("width"),h=saved.metadata.optInt("height");
        if (!defer(app,w,h)) return;
        try {
            saved.metadata.put("jpegDeferred",true);
            String id=task==null?PhotoLibrary.key(saved.uri).substring(0,12):task.id;
            DngFirstStore db=store(app);
            if (!Files.exists(db.root.resolve(id)))
                db.create(id,Kind.RAW,saved.name,"",w,h,saved.uri.toString());
            else if (!saved.uri.toString().equals(db.read(id).uri)) throw new IOException("原片记录冲突");
            saved.metadata.put("originalId",id);
            link(app,saved.uri,saved.name);
        } catch (Exception | OutOfMemoryError problem) {
            Log.w("JCam","DNG development shortcut unavailable",problem);
        }
    }

    static String notice(RawStore.Saved saved) {
        return !saved.metadata.optBoolean("jpegDeferred") ? null : saved.metadata.has("originalId") ?
                "已延后，可在「处理与恢复」中显影" : "已延后，请从相册打开原片显影";
    }

    static String message(RawStore.Saved saved) {
        return saved.metadata.optBoolean("jpegDeferred")?"DNG 已保存，可在「处理与恢复」中显影":"合成 DNG 和 JPEG 已保存";
    }

    // A late metrics/sidecar exception cannot invalidate an already committed original.
    static Entry outcome(N7CaptureDiagnostics diag) {
        try {
            Entry e=store(diag.application()).read(diag.task.id);
            return e.state==State.PREPARING ? null : e;
        } catch (IOException | RuntimeException | OutOfMemoryError absent) { return null; }
    }

    private static void link(Context app,Uri source,String name) {
        if (DevelopQueue.get(app,source)==null) DevelopQueue.captured(app,source,name,"jtl","vivid");
    }

    static RawStore.Saved publish(Context app,File[] files,String[] names,JSONObject metadata) throws Exception {
        File job=files[1].getParentFile();
        RawStore.Saved saved;
        if (!new File(job,"dng-first").isFile()) {
            metadata.put("jpegDeferred",true);
            saved=RawStore.publishFiles(app,new File[]{files[1]},new String[]{names[1]},metadata);
        } else {
            saved=publishLarge(app,job,files[1],metadata);
        }
        FusionJpeg.publish(app,job,names[0],saved);
        return saved;
    }

    private static RawStore.Saved publishLarge(Context app,File job,File dng,JSONObject metadata) throws Exception {
        String id=identity(job);
        DngFirstStore db=store(app);
        Entry e=db.read(id);
        if (!e.folder.equals(job.getName()) || !db.matchesPacked(e,dng.toPath()))
            throw new IOException("DNG 封装结果与任务不符");
        return publishOne(app,e,metadata);
    }

    static String identity(File job) throws IOException {
        File marker=new File(job,"dng-first");
        byte[] id=new byte[12];
        try (DataInputStream in=new DataInputStream(Files.newInputStream(marker.toPath(),LinkOption.NOFOLLOW_LINKS))) {
            in.readFully(id);
            if (in.read()!=-1) throw new IOException("原片记录无效");
        }
        return new String(id,StandardCharsets.US_ASCII);
    }

    static boolean canPack(Context app,RecoveryFiles files,int width,int height) throws IOException {
        if (!files.id.equals(identity(files.dir.toFile()))) return false;
        Entry e=store(app).read(files.id);
        return e.state==State.PREPARING && e.kind==files.kind && e.folder.equals(files.folder)
                && e.width==width && e.height==height;
    }

    static void repacked(Context app,RecoveryFiles files) throws Exception {
        Entry entry=store(app).read(files.id);
        if (!entry.folder.equals(files.folder) || entry.kind!=files.kind) throw new IOException("原片记录不符");
        publishOne(app,entry,new JSONObject().put("recovered",files.id));
    }

    private static RawStore.Saved publishOne(Context app,Entry e,JSONObject metadata) throws Exception {
        DngFirstStore db=store(app);
        synchronized (DngFirst.class) {
            if (!publishing.add(e.id)) throw new IOException("正在保存原片");
        }
        try {
            if (e.bytes<=0 || app.getCacheDir().getUsableSpace()<e.bytes+(32L<<20))
                throw new IOException("存储空间不足，已暂存 DNG");
            metadata.put("dngFirst",true).put("originalId",e.id).put("jpegDeferred",true);
            File file=db.claim(e);
            RawStore.Saved saved=RawStore.publishFiles(app,new File[]{file},new String[]{e.name},metadata);
            try (Cursor row=app.getContentResolver().query(saved.uri,
                    new String[]{MediaStore.MediaColumns.IS_PENDING},null,null,null)) {
                if (row==null || !row.moveToFirst() || row.isNull(0) || row.getInt(0)!=0)
                    throw new IOException("相册原片仍未确认");
            }
            try (AssetFileDescriptor fd=app.getContentResolver().openAssetFileDescriptor(saved.uri,"r")) {
                if (fd==null || fd.getLength()!=e.bytes) throw new IOException("相册原片长度未确认");
            }
            db.acknowledge(e.id,saved.uri.toString());
            try { link(app,saved.uri,saved.name); }
            catch (RuntimeException | OutOfMemoryError error) { Log.w("JCam","DNG saved, deferred link",error); }
            return saved;
        } finally { publishing.remove(e.id); }
    }

    static synchronized boolean retry(Context app,Entry e) throws IOException {
        if (busy(e) || e.state!=State.READY || store(app).read(e.id).state!=State.READY) return false;
        if (app.getCacheDir().getUsableSpace()<e.bytes+(32L<<20)) throw new IOException("空间不足，DNG 仍在应用内");
        ProcessingModel.Job task=Processing.begin(app,e.kind,ProcessingModel.Stage.PUBLISH);
        task.location(e.folder);
        RecoveryFiles.active.add(e.folder);
        BoundedWait.daemon("JCam-save-dng",()->{
            try {
                publishOne(app,e,new JSONObject().put("recovered",e.id));
                Processing.forget(app,e.id);
                task.finish(ProcessingModel.State.DONE,"");
            } catch (Exception | OutOfMemoryError failure) {
                boolean claim=Files.exists(store(app).root.resolve(e.id).resolve("claim"));
                task.finish(claim?ProcessingModel.State.UNCERTAIN:ProcessingModel.State.FAILED,
                        claim?"保存状态未确认，请检查相册":"未保存，原片仍在应用内");
            } finally { RecoveryFiles.active.remove(e.folder); }
        }).start();
        return true;
    }

    static synchronized boolean busy(Entry e) {
        return publishing.contains(e.id) || RecoveryFiles.active.contains(e.folder);
    }

    static synchronized void discard(Context app,Entry e) throws IOException {
        if (busy(e)) throw new IOException("正在保存原片");
        store(app).discard(e);
        Processing.forget(app,e.id);
    }

    static synchronized List<Entry> entries(Context app) throws IOException { return store(app).scan(); }

    static Uri source(Context app,Entry expected) throws IOException {
        Entry e=store(app).read(expected.id);
        if (!e.published() || !e.uri.equals(expected.uri) || e.state==State.EXPORTED) return null;
        Uri uri=Uri.parse(e.uri);
        try (AssetFileDescriptor fd=app.getContentResolver().openAssetFileDescriptor(uri,"r")) {
            if (fd==null || fd.getLength()<=0 || e.bytes>0 && fd.getLength()!=e.bytes) return null;
        }
        try { link(app,uri,e.name); }
        catch (RuntimeException | OutOfMemoryError error) { Log.w("JCam","DNG shortcut unavailable",error); }
        return uri;
    }

    // JEQ1 still exclusively owns export replay and uncertain publication.
    static synchronized void developed(Context app,Uri source,boolean success) {
        if (source==null) return;
        try {
            DngFirstStore db=store(app);
            for (Entry e:db.scan()) if (e.uri.equals(source.toString()) && e.state!=State.EXPORTED) {
                db.develop(e,success);
                if (success) db.discard(db.read(e.id));
                return;
            }
        } catch (IOException | RuntimeException | OutOfMemoryError problem) { Log.w("JCam","DNG development record",problem); }
    }
}
