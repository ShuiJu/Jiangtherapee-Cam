package com.prismraw.camera;

import android.graphics.Bitmap;
import android.net.Uri;
import android.util.Log;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import org.json.JSONObject;

/** One private editor. Only its channel reader dispatches work and acknowledges events. */
final class JtlSession {
    private static final String TAG = "JCamJTL";
    private static JtlExportQueue.Journal journal;
    private final JtlExportQueue queue;
    private WorkerChannel active;
    private long requestedExport;
    private int exportSerial, wire;
    private boolean ended;

    private final Uri source;
    private JtlSession(JtlWorker w,JtlExportQueue.Journal store,String key,Uri source) {
        this.source=source;
        queue=new JtlExportQueue(store,key,id->cancel(w,id),(id,active)->{
            if (active) ProcessingService.begin(w.app,"E"+id,ProcessingModel.Kind.EXPORT);
            else ProcessingService.finish("E"+id);
        });
    }

    static synchronized JtlExportQueue.Journal journal(android.content.Context app,boolean inspect) throws IOException {
        if (journal==null) {
            JtlExportQueue.Journal loaded=new JtlExportQueue.Journal(
                    new File(app.getNoBackupFilesDir(),"jtl-exports-v1").toPath(),inspect);
            if (inspect) return loaded;
            journal=loaded;
        }
        return journal;
    }

    // Called under the worker monitor. A preview may interrupt a preview, never an export.
    void request(JtlWorker w, JSONObject cmd) {
        if (w.closed) return;
        int serial=cmd.optInt("id");
        boolean export="export".equals(cmd.optString("op"));
        try {
            if (ended || serial<=0) throw new IOException("JTL session unavailable");
            if (export) {
                Log.i(TAG,"JTL save requested");
                requestedExport=queue.export(serial,cmd.toString());
                Processing.remember(w.app,requestedExport,source,journal);
            }
            else queue.preview(serial,cmd.toString());
            JtlExportQueue.Item item=queue.current();
            if (item!=null && !item.export()) {
                if (export) queue.cancelPreview(item.serial);
                signalCancel(w);
            }
            if (active!=null) active.wake();
        } catch (IOException error) {
            w.emit(JtlWorker.json("event","error","id",export ? 0 : serial,"text",error.getMessage()),null,null);
        }
    }

    private static void signalCancel(JtlWorker w) {
        try { new File(w.job,"cancel").createNewFile(); }
        catch (IOException error) { Log.w(TAG,"JTL cancel signal",error); }
    }

    // ColorActivity's cancel button belongs to its most recent explicit export.
    void cancel(JtlWorker w) {
        try {
            cancel(w,requestedExport);
        } catch (IOException error) {
            // A rejected cancellation leaves the admitted export live.
            w.emit(JtlWorker.json("event","stage","text","取消保存失败 · "+error.getMessage()),null,null);
        }
    }

    private boolean cancel(JtlWorker w,long id) throws IOException {
        synchronized (w) {
            if (ended || !queue.cancelExport(id)) return false;
            JtlExportQueue.Item current=queue.current();
            if (current!=null && current.id==id) signalCancel(w);
            if (requestedExport==id) w.emit(JtlWorker.json("event","cancelled","id",0,"exportId",id),null,null);
            return true;
        }
    }

    private void dispatch(JtlWorker w, boolean cpu) throws IOException {
        synchronized (w) {
            if (w.closed || !w.ready || w.busy || w.writer==null) return;
            JtlExportQueue.Item item=queue.next(cpu);
            if (item==null) return;
            // Reopened activities can reuse positive UI serials. Reserve negative wire IDs for exports.
            wire=item.export() ? --exportSerial : item.serial;
            try {
                JSONObject cmd=new JSONObject(item.command);
                if (item.export()!="export".equals(cmd.optString("op"))) throw new IOException("Invalid JTL operation");
                w.waiting=cmd.put("id",wire);
            } catch (org.json.JSONException bad) { throw new IOException("Invalid JTL command",bad); }
            w.advance();
        }
    }

    static void run(JtlWorker w, ProcessBuilder pb, Uri source) throws Exception {
        // JtlWorker hashes the original bytes before opening the child. Capture the key before CPU fallback.
        String cache=pb.environment().get("JTL_PREVIEW_CACHE");
        String name=cache==null ? "" : new File(cache).getName();
        if (!name.matches("[0-9a-f]{64}[.]npz")) throw new IOException("Missing JTL source identity");
        String key=PhotoLibrary.key(source)+name.substring(0,64);
        JtlExportQueue.Journal store=null;
        try { store=journal(w.app,false); }
        catch (IOException damaged) {
            // Preserve the file for diagnosis. Never restart the ID sequence on corruption.
            Log.e(TAG,"JTL exports disabled",damaged);
        }
        JtlSession session=new JtlSession(w,store,key,source);
        try {
            synchronized (w) {
                w.commands=session;
                if (w.waiting!=null) {
                    JSONObject early=w.waiting;
                    w.waiting=null;
                    session.request(w,early);
                }
            }
            session.serve(w,pb,store!=null && store.needsCpu(key) ? 1 : 0);
        } finally {
            synchronized (w) {
                session.ended=true;
                w.inFlight=null;
                w.waiting=null;
                session.queue.close(w.closed || Thread.currentThread().isInterrupted());
            }
        }
    }

    private static boolean nubiaDevice() {
        return android.os.Build.VERSION.SDK_INT >= 31
                && "PQ84A02".equals(android.os.Build.DEVICE) && "SM8750".equals(android.os.Build.SOC_MODEL);
    }

    private static boolean acceleratedDevice() {
        if (android.os.Build.VERSION.SDK_INT < 31) return false;
        String device = android.os.Build.DEVICE;
        String soc = android.os.Build.SOC_MODEL;
        return nubiaDevice() || ("houji".equals(device) && "SM8650".equals(soc))
                || ("nezha".equals(device) && "SM8850".equals(soc));
    }

    private void serve(JtlWorker w, ProcessBuilder pb, int firstAttempt) throws Exception {
        String phase = "初始化";
        boolean deliveredSource = false;
        boolean fallbackShown = false;
        String search=pb.environment().get("LD_LIBRARY_PATH");
        pb.environment().put("PYTHONFAULTHANDLER","1");
        if (nubiaDevice()) pb.environment().put("JTL_NX737J","1");
        // Use only our signed base APK and app-private compiled cache.
        if (acceleratedDevice() && w.app!=null && w.app.getPackageCodePath()!=null) {
            pb.environment().put("JTL_APK",w.app.getPackageCodePath());
            // The exec'd runner has its own linker namespace. Keep bundled
            // libraries ahead of the device's OpenCL ICD and its dependencies.
            // On Android 16 nezha, the vendor libprocessgroup lacks the
            // get_cpuset_policy symbol required by system libandroid_runtime.
            String system=nubiaDevice() || "nezha".equals(android.os.Build.DEVICE) ? ":/system/lib64" : "";
            if (search!=null) pb.environment().put("LD_LIBRARY_PATH",search+system+":/vendor/lib64:/vendor/lib64/egl");
            pb.environment().put("JTL_NPU_CACHE",new File(w.app.getCacheDir(),"jtl-htp-v1").getAbsolutePath());
        }
        for (int attempt=firstAttempt; attempt<2; ++attempt) {
            boolean cpu=attempt!=0;
            if (attempt!=0) {
                pb.environment().put("JTL_SAFE","1");
                pb.environment().put("JTL_CPU_ONLY","1");
                pb.environment().put("JTL_DISABLE_FAST","1");
                pb.environment().remove("JTL_PREVIEW_CACHE");
                pb.environment().remove("JTL_NX737J");
                pb.environment().remove("JTL_APK");
                pb.environment().remove("JTL_NPU_CACHE");
                if (search!=null) pb.environment().put("LD_LIBRARY_PATH",search);
                phase = "初始化";
                if (!fallbackShown) {
                    w.emit(JtlWorker.json("event","fallback"),null,null);
                    fallbackShown=true;
                }
            }
            if (w.closed) return;
            long launch=android.os.SystemClock.elapsedRealtime();
            Process child = pb.start();
            boolean firstEvent=true;
            String failure;
            boolean reported = false;
            try (WorkerChannel channel = new WorkerChannel(child)) {
                synchronized (w) {
                    if (w.closed) return;
                    w.process = child;
                    w.writer = channel.writer;
                    active=channel;
                    w.ready = false;
                }
                Log.i(TAG,"JTL start attempt="+(attempt+1)+" legacy="+(attempt!=0));
                String line;
                while ((line=channel.next(() -> w.closed, () -> dispatch(w,cpu)))!=null) {
                    if (w.closed) return;
                    JSONObject e = new JSONObject(line);
                    String type = e.optString("event");
                    if (firstEvent) {
                        Log.i(TAG,"JTL worker ready ms="+(android.os.SystemClock.elapsedRealtime()-launch));
                        firstEvent=false;
                    }
                    if ("timing".equals(type)) {
                        Log.i(TAG,"JTL timing "+e);
                        continue;
                    }
                    int serial=e.optInt("id");
                    boolean terminal="view".equals(type) || "layer".equals(type) || "motion".equals(type)
                            || "exported".equals(type) || "error".equals(type) || "cancelled".equals(type);
                    JtlExportQueue.Item item=queue.current();
                    if (serial!=0 && (item==null || serial!=wire || !item.accepts(type))) continue;
                    if (terminal && serial==0 && !"error".equals(type)) continue;
                    if ("source".equals(type) && (serial!=0 || w.ready)) continue;
                    if ("stage".equals(type) || "progress".equals(type) || "meter".equals(type)
                            || "analysis".equals(type)) channel.advanced();
                    // One notice per opened photo, even if the accelerated
                    // worker first switches to CPU and subsequently exits.
                    if ("fallback".equals(type)) {
                        Log.i(TAG,"JTL fallback");
                        if (!fallbackShown) w.emit(e,null,null);
                        fallbackShown=true;
                        continue;
                    }
                    if ("backend".equals(type)) {
                        Log.i(TAG,"JTL export "+e);
                        continue;
                    }
                    if ("stage".equals(type)) phase=e.optString("phase",phase);
                    if ("source".equals(type)) phase="预览";
                    if ("meter".equals(type)) {
                        phase="显影";
                        rememberExposure(w,e);
                    }
                    if ("analysis".equals(type)) phase="预览渲染";
                    if ("progress".equals(type)) phase="导出";
                    if ("view".equals(type)) {
                        Log.i(TAG,"JTL preview ready");
                        phase="预览就绪";
                    }
                    if ("error".equals(type)) {
                        reported=e.optBoolean("fatal") || e.optInt("id")==0;
                        if (reported || item!=null && item.export()) DngFirst.developed(w.app,source,false);
                        String detail=e.optString("text");
                        Log.w(TAG,phase+" · "+detail);
                        if (reported) {
                            e.put("fatal",true);
                            e.put("text",explain((attempt==0?"":"旧版 JTL ")+phase,detail));
                        }
                    }
                    boolean source="source".equals(type);
                    boolean suppress=source && deliveredSource;
                    boolean publish=false;
                    if (serial!=0) {
                        synchronized (w) {
                            item=queue.current();
                            int listener=item.listenerSerial(terminal,requestedExport);
                            suppress=listener<0;
                            if (item.export()) e.put("exportId",item.id).put("id",listener);
                            if ("exported".equals(type) && !suppress) {
                                e.put("requestedProfile",new JSONObject(item.command).optString("profile"));
                                w.inFlight=null;
                                channel.idle();
                                publish=queue.stage(item.id) && queue.claimPublication(item.id);
                                if (!publish) throw new IOException("Duplicate JTL publication");
                            }
                        }
                    }
                    Bitmap frame=suppress?null:w.decode(e,"file");
                    Bitmap original=suppress?null:w.decode(e,"source");
                    if (publish) {
                        try {
                            long start=android.os.SystemClock.elapsedRealtime();
                            Uri uri=w.publish(e);
                            Log.i(TAG,"JTL MediaStore ms="+(android.os.SystemClock.elapsedRealtime()-start));
                            queue.published(item.id,uri.toString());
                            DngFirst.developed(w.app,this.source,true);
                            Log.i(TAG,"JTL published exportId="+item.id);
                            e.put("uri",uri.toString());
                        } catch (Exception problem) {
                            e=JtlWorker.json("event","error","id",0,"exportId",item.id,
                                    "text","保存状态未确认，请检查相册 · "+problem.getMessage());
                        }
                    }
                    synchronized (w) {
                        // Decode and MediaStore calls run outside the monitor. A replacement
                        // or cancellation may have arrived while the reader was away.
                        if (serial!=0) {
                            item=queue.current();
                            suppress=item.listenerSerial(terminal,requestedExport)<0;
                            if (terminal && item.export() && item.id!=requestedExport) e.put("recovered",true);
                            if (!suppress && item.export() && "cancelled".equals(type)) queue.cancelExport(item.id);
                        }
                        if (source) {
                            deliveredSource=true;
                            w.ready=true;
                            channel.idle();
                        }
                        if (terminal) {
                            queue.finish(false,"error".equals(type) ? Processing.clean(e.optString("text")) : "");
                            w.inFlight=null;
                            w.busy=false;
                            channel.idle();
                        }
                        if (!suppress) w.emit(e,frame,original);
                    }
                    if (reported) return; // The specific decoder error has already reached the UI.
                }
                if (w.closed) return;
                int rc=BoundedWait.exit(child, new BoundedWait.Deadline(BoundedWait.Stage.EXIT));
                failure="进程退出 "+rc;
            } catch (IOException | org.json.JSONException stalled) {
                // Treat a broken pipe or expired command like an unexpected exit.
                failure=stalled.getMessage();
            } catch (InterruptedException cancelled) {
                Thread.currentThread().interrupt();
                throw cancelled;
            } finally {
                synchronized (w) {
                    if (w.process == child) {
                        w.ready=false;
                        w.writer=null;
                        active=null;
                        w.process=null; // the outer smali finally must not wait again
                        w.busy=false;
                    }
                }
                BoundedWait.stop(child);
            }
            if (w.closed) return;
            if (Thread.currentThread().isInterrupted()) throw new InterruptedException();
            if (child.isAlive()) throw new IOException("JTL worker did not exit");
            String tail=logTail(w.job);
            String detail=(failure+" · "+tail).toLowerCase(Locale.ROOT);
            boolean retry=!cpu && !detail.contains("cannot link executable") && !detail.contains("dlopen failed")
                    && !detail.contains("no space left") && !detail.contains("enospc");
            if (cpu) phase="旧版 JTL "+phase;
            Log.w(TAG,phase+" · "+failure+" · "+tail);
            if (!retry) DngFirst.developed(w.app,source,false);
            synchronized (w) {
                if (w.closed) return;
                JtlExportQueue.Item interrupted=queue.current();
                queue.finish(retry,Processing.clean(explain(phase,failure+" · "+tail)));
                w.waiting=null;
                w.inFlight=null;
                if (!retry && interrupted!=null && interrupted.export() && interrupted.live()) {
                    w.emit(JtlWorker.json("event","error","id",0,"exportId",interrupted.id,"fatal",true,
                            "text",explain(phase,failure+" · "+tail)),null,null);
                    return;
                }
            }
            if (!retry)
                throw new IOException(explain(phase,failure+" · "+tail));
        }
    }

    // The metered exposure belongs only to this command, including its CPU replay.
    private void rememberExposure(JtlWorker w, JSONObject meter) throws Exception {
        synchronized (w) {
            if (w.inFlight==null) return;
            JSONObject cmd=new JSONObject(w.inFlight);
            if (cmd.optInt("id",-1)!=meter.optInt("id",-2)) return;
            JSONObject g=cmd.optJSONObject("grade");
            if (g==null) cmd.put("grade",g=new JSONObject());
            if (!g.optBoolean("_auto",true) || g.optBoolean("_manual",g.has("ev")) || g.has("_base")) return;
            int ev=meter.optInt("ev",301);
            if (meter.optBoolean("failed") || ev < -300 || ev > 300) g.put("_failed",true);
            else g.put("_base",ev);
            w.inFlight=cmd.toString();
            queue.remember(w.inFlight);
        }
    }

    static String explain(String phase,String detail) {
        String t=detail.toLowerCase(Locale.ROOT);
        if (t.contains("no space left") || t.contains("enospc")) return "显影空间不足，请清理手机存储";
        if (t.contains("cannot link executable") || t.contains("dlopen failed")) return "显影库加载失败，请检查安装包和系统兼容性";
        if (t.contains("unsupported file format") || t.contains("cannot identify image")) return "无法识别原片格式，请检查文件或转为 PNG";
        if (t.contains("input/output error") || t.contains("truncated") || t.contains("broken data"))
            return "原片读取失败，请确认已完整下载";
        if (t.contains("memoryerror") || t.contains("cannot allocate memory")) return phase+"时内存不足，请关闭其他应用再试";
        if (t.startsWith("进程退出")) return phase+"失败 · "+detail.split(" · ",2)[0];
        return phase+"失败 · "+detail;
    }

    private static String logTail(File job) {
        try (RandomAccessFile f=new RandomAccessFile(new File(job,"engine.log"),"r")) {
            int n=(int)Math.min(1600L,f.length());
            f.seek(f.length()-n);
            byte[] data=new byte[n]; f.readFully(data);
            return new String(data,StandardCharsets.UTF_8).trim();
        } catch (IOException ignored) { return ""; }
    }
}
