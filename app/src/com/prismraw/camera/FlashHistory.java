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
    private final SharedPreferences camera;

    FlashHistory(Context context) {
        prefs=context.getSharedPreferences("flash-sync",0);
        camera=context.getSharedPreferences("preferences",0);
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
    private String output(String id) { return camera.getString("routeRawOutput."+id,""); }
    String preferred(String id) {
        String key=FlashSetup.preferred(prefs.getAll(),id);
        return key!=null && output(id).equals(prefs.getString("output."+key,null))?key:null;
    }
    String enabled(String key) { return key==null?null:FlashSetup.enabled(prefs.getAll().get(key)); }
    String history(String key) {
        String name=key==null?null:FlashSetup.history(prefs.getAll().get(key));
        return name==null?prefs.getString("last",null):name;
    }
    boolean disable(String key) {
        String name=enabled(key);
        return name==null || prefs.edit().putString(key,"off:"+name).commit();
    }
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
        String owner=r.optString("logical"),sensor=r.optString("sensor");
        String id=owner.equals(sensor)?owner:owner+"/"+sensor;
        return prefs.edit().remove("pendingScan").putString(key,name).putString("output."+key,output(id))
                .putBoolean("indexed",true).commit();
    }

    // 6I had one last scan and no opt-out bit. Import once only. Never search
    // the directory for older winners after a failure or an explicit Restore.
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
