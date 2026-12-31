package com.prismraw.camera;

import android.content.*;
import android.content.res.AssetFileDescriptor;
import android.net.Uri;
import android.os.SystemClock;
import android.util.Log;
import java.io.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import org.json.JSONObject;
import static com.prismraw.camera.ProcessingModel.*;

/** Process-wide camera owners and a bounded, advisory record of their last checkpoints. */
final class Processing {
    private static final String HISTORY="processing-v1", SOURCES="export-sources-v1";
    private static final Map<String,Job> live=new ConcurrentHashMap<>();
    private static final int LIMIT=16;

    static boolean capturing() { return capturing(true); }

    static boolean capturing(boolean includeRaw) {
        // After handoff the writer no longer owns the camera. A single press can
        // use another queue slot while the previous RAW is still being published.
        for (Job job:live.values()) if (job.kind!=Kind.EXPORT && job.kind!=Kind.SETUP &&
                (includeRaw || job.kind!=Kind.RAW)) return true;
        return false;
    }

    static ProcessingPolicy policy(Context context) {
        try {
            return ProcessingPolicy.resolve(context.getSharedPreferences("preferences",0)
                    .getString(ProcessingPolicy.KEY,null));
        } catch (ClassCastException wrongType) { return ProcessingPolicy.BALANCED; }
    }

    static Job begin(Context context,Kind kind,Stage stage) {
        return begin(context,kind,stage,null);
    }

    static Job begin(Context context,Kind kind,Stage stage,ProcessingPolicy policy) {
        Context app=context.getApplicationContext();
        String id=UUID.randomUUID().toString().replace("-","").substring(0,12);
        Job job=new Job(id,kind,SystemClock::elapsedRealtime,row->record(app,row),policy);
        live.put(id,job);
        ProcessingService.begin(app,id,kind);
        job.stage(stage);
        return job;
    }

    static String reason(Throwable e,String fallback) {
        String text=e==null ? null : e.getMessage();
        if (text==null || text.isEmpty()) return fallback;
        return clean(text);
    }

    static String clean(String text) {
        String value=text.split("\\n",2)[0].replace("JSR-Nano","多帧超分辨率").replace("Night","夜景").replace("JTL","调色")
                .replace("N7","多帧").replace("JSR","多帧").replace("Nano","超分辨率");
        return value.substring(0,Math.min(value.length(),140));
    }

    private static synchronized void record(Context app,Row row) {
        try {
            SharedPreferences store=app.getSharedPreferences(HISTORY,0);
            SharedPreferences.Editor edit=store.edit();
            if (row.state==State.DONE) edit.remove(row.id);
            else {
                JSONObject obj=new JSONObject().put("kind",row.kind.name()).put("state",row.state.name())
                        .put("stage",row.stage.name()).put("elapsed",row.elapsed).put("segment",row.segment)
                        .put("reason",row.reason).put("folder",row.location);
                if (row.policy!=null) obj.put(ProcessingPolicy.KEY,row.policy.name());
                List<String> ids=new ArrayList<>(Arrays.asList(store.getString("order","").split(",")));
                ids.removeIf(id->!store.contains(id) || id.equals(row.id));
                ids.add(0,row.id);
                while (ids.size()>LIMIT) edit.remove(ids.remove(ids.size()-1));
                edit.putString("order",String.join(",",ids)).putString(row.id,obj.toString());
            }
            edit.apply();
        } catch (Exception problem) { Log.w("JCam","Processing history",problem); }
        finally {
            if (!row.state.active() && live.remove(row.id)!=null) ProcessingService.finish(row.id);
            ShutterProgress.changed();
        }
    }

    static void forget(Context app,String id) {
        if (!id.isEmpty()) app.getSharedPreferences(HISTORY,0).edit().remove(id).apply();
    }

    private static List<Row> history(Context app) {
        Map<String,?> stored=app.getSharedPreferences(HISTORY,0).getAll();
        List<Row> result=new ArrayList<>();
        for (String id:String.valueOf(stored.get("order")).split(",",LIMIT+1)) {
            if (!stored.containsKey(id) || live.containsKey(id) || !id.matches("[0-9a-f]{12}")) continue;
            try {
                JSONObject json=new JSONObject((String)stored.get(id));
                result.add(new Row(id,Kind.valueOf(json.getString("kind")),State.valueOf(json.getString("state")),
                        Stage.valueOf(json.getString("stage")),json.getLong("elapsed"),json.getLong("segment"),
                        0,0,json.getString("reason"),json.getString("folder"),false,Retry.NONE,false,
                        json.has(ProcessingPolicy.KEY) ? ProcessingPolicy.resolve(json.opt(ProcessingPolicy.KEY)) : null)
                        .restart());
            } catch (Exception ignored) {}
        }
        return result;
    }

    static void single(CameraEngine e) {
        if (e.jpegMode) return;
        Job task=begin(e.context,Kind.RAW,Stage.CAPTURE,e.power.shotPolicy);
        e.power.single=task;
        task.allow(()->e.worker.post(()->{
            if (e.power.single==task && e.busy) e.powerFail("已取消拍摄");
        }));
    }

    static boolean writing(CameraEngine e) {
        Job task=e.power.single;
        if (task==null || task.commit(Stage.WRITE)) return true;
        e.powerFail("已取消拍摄");
        return false;
    }

    static void failed(CameraEngine e,String message) {
        Job task=e.power.single;
        if (task==null) return;
        e.power.single=null;
        task.finish(task.stopping() ? State.CANCELLED : task.snapshot().stage==Stage.WRITE ?
                State.UNCERTAIN : State.FAILED,message==null ? "拍摄失败" : clean(message));
    }

    static void saved(CameraEngine e) {
        Job task=e.power.single;
        e.power.single=null;
        if (task!=null) task.finish(State.DONE,"");
    }

    static void cleared(CameraEngine e) {
        if (e.power.saveSlot!=null) {
            e.power.saveSlot.close();
            e.power.saveSlot=null;
        }
        Job task=e.power.single;
        e.power.single=null;
        if (task==null) return;
        boolean writing=task.snapshot().stage==Stage.WRITE;
        task.finish(writing ? State.UNCERTAIN : State.CANCELLED,
                writing ? "写入期间会话关闭，请检查相册" : "拍摄已终止");
    }

    static void spool(CameraEngine e,File dir) {
        if (e.n7Diagnostics!=null && dir!=null) e.n7Diagnostics.task.spool(dir);
    }

    static synchronized void remember(Context app,long id,Uri source,JtlExportQueue.Journal journal) {
        try {
            SharedPreferences store=app.getSharedPreferences(SOURCES,0);
            SharedPreferences.Editor edit=store.edit();
            Set<String> valid=new HashSet<>();
            for (JtlExportQueue.Item item:journal.snapshot()) if (item.live()) valid.add(""+item.id);
            for (String key:store.getAll().keySet()) if (!valid.contains(key)) edit.remove(key);
            if ("content".equals(source.getScheme()) && source.toString().length()<=2048)
                edit.putString(""+id,source.toString());
            edit.apply();
        } catch (RuntimeException ignored) { /* JEQ1 is authoritative even without a shortcut. */ }
    }

    static Uri source(Context app,JtlExportQueue.Item item) {
        if (item==null || item.state!=JtlExportQueue.State.QUEUED) return null;
        String value=app.getSharedPreferences(SOURCES,0).getString(""+item.id,null);
        if (value==null) return null;
        Uri uri=Uri.parse(value);
        if (!"content".equals(uri.getScheme()) || !item.source.startsWith(PhotoLibrary.key(uri))) return null;
        try (AssetFileDescriptor fd=app.getContentResolver().openAssetFileDescriptor(uri,"r")) {
            return fd!=null && fd.getLength()!=0 ? uri : null;
        } catch (IOException | RuntimeException missing) { return null; }
    }

    static final class Entry {
        final Row row;
        final RecoveryFiles files;
        final DngFirstStore.Entry original;
        Entry(Row row,RecoveryFiles files) { this.row=row; this.files=files; original=null; }
        Entry(DngFirstStore.Entry e) { row=ProcessingModel.original(e); files=null; original=e; }
    }

    static List<Entry> snapshot(Context app) {
        List<Entry> rows=new ArrayList<>();
        Set<String> active=new HashSet<>(RecoveryFiles.active);
        for (Job task:live.values()) {
            Row row=task.snapshot();
            active.add(row.location);
            rows.add(new Entry(row,null));
        }
        try {
            JtlExportQueue.Journal store=JtlSession.journal(app,true);
            ArrayList<JtlExportQueue.Item> items=store.snapshot();
            Collections.reverse(items);
            for (JtlExportQueue.Item item:items) {
                if (item.state==JtlExportQueue.State.PUBLISHED) continue;
                boolean owned=store.owned(item.id);
                Uri uri=owned ? null : source(app,item);
                rows.add(new Entry(ProcessingModel.export(item,owned,uri==null ? "" : uri.toString(),
                        JtlExportQueue.now()),null));
            }
        } catch (IOException | RuntimeException damaged) {
            rows.add(new Entry(new Row("—",Kind.EXPORT,State.FAILED,Stage.UNKNOWN,-1,-1,0,0,
                    "无法读取导出记录，已保留原文件","",false,Retry.NONE,false),null));
        }
        Map<String,RecoveryFiles> cache=new LinkedHashMap<>();
        try {
            for (RecoveryFiles f:RecoveryFiles.scan(app.getCacheDir().toPath(),active)) cache.put(f.folder,f);
        } catch (IOException | RuntimeException unavailable) { Log.w("JCam","Job cache",unavailable); }
        Set<String> originals=new HashSet<>();
        Set<String> originalFolders=new HashSet<>();
        try {
            for (DngFirstStore.Entry e:DngFirst.entries(app)) {
                if (live.containsKey(e.id) || DngFirst.busy(e) || e.state==DngFirstStore.State.EXPORTED) continue;
                RecoveryFiles f=cache.get(e.folder);
                if (e.state==DngFirstStore.State.PREPARING && f!=null && f.sealed && f.id.equals(e.id)) continue;
                originals.add(e.id);
                if (!e.folder.isEmpty()) originalFolders.add(e.folder);
                rows.add(new Entry(e));
            }
        } catch (IOException | RuntimeException error) { Log.w("JCam","DNG history",error); }
        for (Row old:history(app)) {
            if (originals.contains(old.id)) continue;
            if (old.stage==Stage.PUBLISH && originalFolders.contains(old.location)) continue;
            if (old.stage==Stage.PACK && active.contains(old.location)) continue;
            RecoveryFiles files=cache.get(old.location);
            if (files!=null && !files.id.isEmpty() && !files.id.equals(old.id)) files=null;
            Row row=old;
            if (old.kind==Kind.SETUP) {
                if (!FirstRun.retryable(old.id)) continue;
                row=new Row(old.id,old.kind,old.state,old.stage,old.elapsed,old.segment,0,0,
                        old.reason,"单帧拍摄不受影响",false,Retry.SETUP,false);
            } else if (files!=null) {
                cache.remove(files.folder);
                row=withFiles(app,old,files);
            } else if (!old.location.isEmpty()) row=old.files("此记录无独立的封装输入",false,false,false);
            else if (old.kind==Kind.RAW) row=old.files("无可重试的原始帧",false,false,false);
            rows.add(new Entry(row,files));
        }
        for (RecoveryFiles f:cache.values()) {
            Row orphan=new Row(f.id.isEmpty() ? f.folder.substring(f.folder.lastIndexOf('-')+1) : f.id,
                    f.kind,State.INTERRUPTED,f.sealed ? Stage.PACK : Stage.UNKNOWN,-1,-1,0,0,
                    "上次处理留下的临时文件","",false,Retry.NONE,false);
            rows.add(new Entry(originals.contains(f.id)?orphan.files(f.describe(),false,true,f.claimed):withFiles(app,orphan,f),f));
        }
        rows.sort(Comparator.comparingInt(e->e.row.state.active() ? 0 : e.row.retry!=Retry.NONE ? 1 :
                e.row.state==State.CANCELLED ? 3 : 2));
        return rows;
    }

    private static Row withFiles(Context app,Row old,RecoveryFiles files) {
        boolean valid=DngRecovery.valid(app,files);
        return old.files(files.describe()+(files.sealed && !valid ? "\n输入校验失败" : ""),
                valid,true,files.claimed);
    }

    static boolean cancel(Context app,Row row) throws IOException {
        if (row.kind==Kind.EXPORT) return JtlSession.journal(app,false).cancel(Long.parseLong(row.id.substring(1)));
        Job task=live.get(row.id);
        return task!=null && task.requestCancel();
    }
}
