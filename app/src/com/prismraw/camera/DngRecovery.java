package com.prismraw.camera;

import android.content.Context;
import android.util.Log;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.Collections;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicBoolean;
import org.json.JSONObject;
import static com.prismraw.camera.ProcessingModel.*;
import static com.prismraw.camera.RecoveryFiles.active;

/** A failed private pack is the only burst replay operation. No camera or inference replay. */
final class DngRecovery {
    private static final ConcurrentHashMap<File,Job> candidates=new ConcurrentHashMap<>();
    private static final AtomicBoolean busy=new AtomicBoolean();

    static int waitFor(N7CaptureDiagnostics diag,File dir,Process child,Process streaming)
            throws IOException,InterruptedException {
        candidates.remove(dir);
        diag.task.stage(Stage.PACK);
        if (diag.task.stopping()) throw new InterruptedException();
        int status;
        try { status=BoundedWait.exit(child,new BoundedWait.Deadline(BoundedWait.Stage.DNG)); }
        catch (IOException deadline) {
            BoundedWait.stop(child);
            // The legacy Nano catch retries IOExceptions on the streaming path.
            if (child.isAlive()) throw new IllegalStateException("封装进程未退出",deadline);
            throw deadline;
        }
        if (status!=0 && child!=streaming) candidates.put(dir,diag.task);
        return status;
    }

    static void retire(File dir) {
        FusionJpeg.release(dir);
        try {
            Job task=candidates.remove(dir);
            if (task!=null && !task.stopping()) {
                try {
                    RecoveryFiles.seal(dir.toPath(),task.id);
                    return;
                } catch (IOException | RuntimeException missing) {
                    Log.w("JCam","Incomplete pack inputs",missing);
                }
            }
            JsrSfProcessor.deleteJob(dir);
        } finally { active.remove(dir.getName()); }
    }

    private static JSONObject read(Path dir,String name,int max) throws Exception {
        try (InputStream input=Files.newInputStream(dir.resolve(name),LinkOption.NOFOLLOW_LINKS)) {
            byte[] data=new byte[max+1];
            int size=0,n;
            while (size<data.length && (n=input.read(data,size,data.length-size))>0) size+=n;
            if (size>max) throw new IOException("输入过大");
            return new JSONObject(new String(data,0,size,StandardCharsets.UTF_8));
        }
    }

    // Cheap preflight. n7_dng.py remains authoritative for the complete spec, strip and TIFF checks.
    static boolean valid(Context app,RecoveryFiles files) {
        if (!files.sealed) return false;
        try {
            JSONObject spec=read(files.dir,"n7-dng.json",65536);
            JSONObject meta=read(files.dir,"n7-classic.json",262144);
            if (files.has("dng-first") && !DngFirst.canPack(app,files,spec.getInt("width"),spec.getInt("height"))) return false;
            int w=meta.getInt("width"), h=meta.getInt("height");
            return files.matchesRaster(w,h,spec.getInt("width"),spec.getInt("height"),spec.optBoolean("night"))
                    && spec.getInt("offset")==16384
                    && spec.getInt("black")==8192 && spec.getInt("white")==65535 && spec.getInt("scale")==57343;
        } catch (Exception invalid) { return false; }
    }

    static synchronized boolean discard(Context app,RecoveryFiles files) throws IOException {
        return files.discard(app.getCacheDir().toPath(),active,true);
    }

    static synchronized boolean start(Context app,RecoveryFiles files) throws IOException {
        files.verify(app.getCacheDir().toPath(),active);
        if (!busy.compareAndSet(false,true)) return false;
        active.add(files.folder);
        BoundedWait.daemon("JCam-repack",()->{
            try { run(app,files); }
            finally { busy.set(false); }
        }).start();
        return true;
    }

    private static void run(Context app,RecoveryFiles files) {
        Path root=app.getCacheDir().toPath();
        Job task=Processing.begin(app,files.kind,Stage.PACK);
        task.location(files.folder);
        Path work=null;
        Process child=null;
        boolean claimed=false;
        State result=State.FAILED;
        String detail="封装失败";
        try {
            files.verify(root,Collections.emptySet());
            task.processing(Thread.currentThread());
            if (!valid(app,files)) throw new IOException("封装输入不完整");
            CaptureBudget.Resources resources=PowerInventory.resources(app);
            if (!files.fits(resources.memory,resources.disk)) throw new IOException("可用内存或存储空间不足");
            work=Files.createTempDirectory(root,"n7-repack-");
            active.add(work.getFileName().toString());
            for (String name:RecoveryFiles.INPUTS) if (files.has(name)) {
                if (task.stopping()) throw new InterruptedException();
                Files.copy(files.dir.resolve(name),work.resolve(name),LinkOption.NOFOLLOW_LINKS);
            }
            files.verify(root,Collections.emptySet());
            boolean deferred=files.has("dng-first");
            if (deferred) Files.copy(files.dir.resolve("dng-first"),work.resolve("dng-first"),LinkOption.NOFOLLOW_LINKS);
            child=DngFirst.engine(app,work.toFile(),"n7_dng.py",work.resolve("dng.log").toFile()).start();
            if (BoundedWait.exit(child,new BoundedWait.Deadline(BoundedWait.Stage.DNG))!=0)
                throw new IOException("DNG 封装校验失败");
            File jpeg=work.resolve("result.jpg").toFile(),dng=work.resolve("result.dng").toFile();
            if ((!deferred && !jpeg.isFile()) || dng.length()==0) throw new IOException("封装结果缺失");
            if (!task.commit(Stage.PUBLISH)) throw new InterruptedException();
            files.claim(root);
            claimed=true;
            String name="JCam_"+files.id;
            if (deferred) DngFirst.repacked(app,files);
            else RawStore.publishFiles(app,new File[]{jpeg,dng},new String[]{name+".jpg",name+".dng"},
                    new JSONObject().put("recovered",files.id));
            result=State.DONE;
            detail="";
            JsrSfProcessor.deleteJob(files.dir.toFile());
            Processing.forget(app,files.id);
        } catch (Exception | OutOfMemoryError failure) {
            if (claimed) { result=State.UNCERTAIN; detail="保存状态未确认，请检查相册"; }
            else if (task.stopping()) { result=State.CANCELLED; detail="保留原封装输入"; }
            else detail=Processing.reason(failure,"封装失败");
        } finally {
            BoundedWait.stop(child);
            if (work!=null && (child==null || !child.isAlive())) {
                JsrSfProcessor.deleteJob(work.toFile());
                active.remove(work.getFileName().toString());
            }
            active.remove(files.folder);
            task.finish(result,detail);
        }
    }
}
