package com.prismraw.camera;

import android.content.Context;
import android.content.SharedPreferences;
import android.util.Log;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import org.json.*;

/** UI-thread index. Read and requalify the bounded checkpoint again on each activation. */
final class FlashHistory {
    final SharedPreferences prefs;
    final File dir;

    FlashHistory(Context context) {
        prefs=context.getSharedPreferences("flash-sync",0);
        dir=context.getExternalFilesDir("flash-sync");
    }

    static String key(JSONObject route) {
        if (route==null || !route.has("physical") || route.isNull("logical") || route.isNull("sensor") ||
                !"RAW_SENSOR".equals(route.optString("format")) || !"PREVIEW".equals(route.optString("template")) ||
                !"REALTIME".equals(route.optString("timestampSource")) ||
                !route.optString("raw").matches("[0-9]+x[0-9]+") ||
                !route.optString("preview").matches("[0-9]+x[0-9]+")) return null;
        return FlashSetup.key(route.optString("logical"),route.optString("sensor"),
                route.isNull("physical")?null:route.optString("physical"),route.optString("raw"),route.optString("preview"));
    }
    JSONObject read(String name) throws IOException,JSONException {
        if (dir==null || !FlashSetup.file(name)) throw new IOException("没有扫描记录");
        File file=new File(dir,name);
        if (!file.isFile() || file.length()>512*1024) throw new IOException("扫描记录不可用");
        JSONObject run=new JSONObject(new String(Files.readAllBytes(file.toPath()),StandardCharsets.UTF_8));
        if (!name.equals(run.getString("runId")+".json")) throw new IOException("扫描记录编号不符");
        return run;
    }
    boolean enabled() { return prefs.getBoolean("externalFlash",false); }
    void enabled(boolean on) { prefs.edit().putBoolean("externalFlash",on).apply(); }
    String preferred(String id) { return FlashSetup.preferred(prefs.getAll(),id); }
    String history(String key) { return FlashSetup.history(prefs.getAll().get(key)); }

    void beginScan(String key,String name) {
        prefs.edit().putString("last",name).putString("pendingScan",key)
                .putString(key,"off:"+name).putBoolean("indexed",true).commit();
    }
    void endScan() { prefs.edit().remove("pendingScan").commit(); }
    boolean save(JSONObject run) {
        JSONObject r=run.optJSONObject("route");
        String key=key(r);
        String name=run.optString("runId")+".json";
        if (key==null || !FlashSetup.file(name) || !FlashRunStore.confirmed(run)) return false;
        return prefs.edit().remove("pendingScan").putString(key,name)
                .putBoolean("indexed",true).commit();
    }

    // 6I had one last scan and no opt-out bit. Import once only. Never search
    // the directory for older winners after a failure.
    void migrate() {
        String pending=prefs.getString("pendingScan",null);
        if (pending==null && prefs.getBoolean("indexed",false)) return;
        String name=prefs.getString("last",null);
        if (name==null || dir==null) return;
        try {
            JSONObject run=read(name);
            if ((pending==null || pending.equals(key(run.optJSONObject("route")))) && save(run))
                Log.i("JCamFlash","Imported "+name);
            else prefs.edit().remove("pendingScan").putBoolean("indexed",true).commit();
        } catch (IOException | JSONException ex) {
            Log.w("JCamFlash","Cannot import scan",ex);
        }
    }
}
