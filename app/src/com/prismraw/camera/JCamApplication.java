package com.prismraw.camera;

import android.app.*;
import android.content.*;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.system.ErrnoException;
import android.system.Os;
import android.util.Log;
import android.widget.Toast;
import java.io.*;
import java.net.URL;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import javax.net.ssl.HttpsURLConnection;
import org.json.*;

public final class JCamApplication extends Application implements Application.ActivityLifecycleCallbacks {
    private final ExecutorService worker = Executors.newSingleThreadExecutor();
    private final Handler main = new Handler(Looper.getMainLooper());
    private SharedPreferences prefs;
    private Activity resumed;
    private AlertDialog dialog;
    private int visible;
    private SupportPanel supportPanel;
    private volatile long session;
    private boolean rotating, checked, presented;
    private JSONObject release;
    private String installed;

    @Override protected void attachBaseContext(Context base) {
        super.attachBaseContext(base);
        // Let Android schedule OpenMP workers. Some ROMs reject libomp's CPU affinity calls.
        try {
            Os.setenv("KMP_AFFINITY", "disabled", true);
        } catch (ErrnoException e) {
            Log.w("JCamApplication", "Could not disable OpenMP CPU affinity", e);
        }
    }

    @Override public void onCreate() {
        super.onCreate();
        prefs = getSharedPreferences("launch-notices",MODE_PRIVATE);
        try { installed = getPackageManager().getPackageInfo(getPackageName(),0).versionName; }
        catch (android.content.pm.PackageManager.NameNotFoundException e) { throw new IllegalStateException(e); }
        registerActivityLifecycleCallbacks(this);
    }

    @Override public void onActivityStarted(Activity activity) {
        if (visible++ != 0) return;
        if (rotating) { rotating=false; return; }
        long attempt=++session;
        checked=false; presented=false; release=null;
        worker.execute(()->{
            JSONObject data=fetch();
            main.post(()->{ if (session == attempt) { release=data; checked=true; showNotice(); } });
        });
    }

    private JSONObject parse(String body) throws JSONException {
        JSONObject feed=new JSONObject(body);
        if (feed.getInt("schema")!=1 || !"JCam".equals(feed.getString("product")) ||
            !"beta".equals(feed.getString("channel"))) throw new JSONException("Unknown channel");
        JSONObject candidate=feed.getJSONObject("release");
        if (!candidate.getString("version").matches("[0-9]{1,6}\\.[0-9]{1,6}(?:\\.[0-9]{1,6})?(-beta)?"))
            throw new JSONException("Invalid release version");
        return candidate;
    }

    private JSONObject fetch() {
        for (String url : new String[]{LaunchPolicy.FEED, LaunchPolicy.MIRROR}) {
            try { return readFeed(url); }
            catch (IOException | JSONException unavailable) { /* Try the other host. */ }
        }
        long age=System.currentTimeMillis()-prefs.getLong("checked",0);
        if(age>=0 && age<86400000L) {
            try { return parse(prefs.getString("feed","")); } catch(JSONException ignored) { }
        }
        return null;
    }

    private JSONObject readFeed(String url) throws IOException, JSONException {
        HttpsURLConnection c=(HttpsURLConnection)new URL(url).openConnection();
        try {
            c.setInstanceFollowRedirects(false); c.setUseCaches(false);
            c.setConnectTimeout(4000); c.setReadTimeout(5000);
            c.setRequestProperty("Accept","application/json"); c.setRequestProperty("Cache-Control","no-cache");
            String tag=prefs.getString("etag",""), cached=prefs.getString("feed","");
            boolean conditional=url.equals(prefs.getString("feed-origin","")) && !tag.isEmpty() && !cached.isEmpty();
            if (conditional) c.setRequestProperty("If-None-Match",tag);
            int code=c.getResponseCode();
            if (code==304 && conditional) {
                JSONObject prior=parse(cached);
                prefs.edit().putLong("checked",System.currentTimeMillis()).apply();
                return prior;
            }
            if (code!=200) throw new IOException("Update feed HTTP " + code);
            ByteArrayOutputStream bytes=new ByteArrayOutputStream();
            try(InputStream stream=c.getInputStream()){
                byte[] buf=new byte[2048]; int n;
                while ((n=stream.read(buf))!=-1) {
                    if(bytes.size()+n>16384)throw new IOException("Feed exceeds size limit");
                    bytes.write(buf,0,n);
                }
            }
            String body=bytes.toString("UTF-8");
            JSONObject current=parse(body);
            prefs.edit().putString("feed",body).putString("feed-origin",url).putString("etag",c.getHeaderField("ETag"))
                .putLong("checked",System.currentTimeMillis()).apply();
            return current;
        } finally { c.disconnect(); }
    }

    static void open(Activity activity,String url) {
        try { activity.startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse(url))); }
        catch(ActivityNotFoundException e){ Toast.makeText(activity,"没有可打开网页的浏览器",Toast.LENGTH_SHORT).show(); }
    }

    private String downloadUrl(JSONObject release) {
        JSONObject pkg=release.optJSONObject("package");
        if(pkg==null)return "";
        String url=pkg.optString("url");
        Uri u=Uri.parse(url);
        if(!"https".equals(u.getScheme()) || u.getUserInfo()!=null || u.getPort()!=-1) return "";
        return ("y-g-jiang.github.io".equals(u.getHost()) ||
            ("github.com".equals(u.getHost()) && u.getPath()!=null && u.getPath().startsWith("/y-g-jiang/"))) ? url : "";
    }

    void support(Activity a){
        if(a.isFinishing()||a.isDestroyed()||(supportPanel!=null&&supportPanel.dialog.isShowing()))return;
        final SupportPanel next=new SupportPanel(a,()->{if(supportPanel!=null&&supportPanel.owner==a)supportPanel=null;main.post(this::showNotice);});
        supportPanel=next;next.show();prefs.edit().putString("support-month",java.time.YearMonth.now().toString()).apply();
        if(checked&&release!=null&&LaunchPolicy.update(installed,release.optString("version"))){next.update(release.optString("title","JCam 11.3 更新"),downloadUrl(release));presented=true;}
    }
    private void showNotice() {
        Activity a=resumed;
        if(a==null || a.isFinishing() || a.isDestroyed())return;
        if(!(a instanceof MainActivity) && LaunchPolicy.due(prefs.getString("support-month",""),java.time.YearMonth.now()))support(a);
        if(!checked||presented||release==null||!LaunchPolicy.update(installed,release.optString("version")))return;
        presented=true;
        if(supportPanel!=null&&supportPanel.closing){presented=false;return;}
        if(supportPanel!=null&&supportPanel.dialog.isShowing()){supportPanel.update(release.optString("title","JCam 11.3 更新"),downloadUrl(release));return;}
        AlertDialog.Builder b=new AlertDialog.Builder(a);
        {
            String title=release.optString("title","");
            if(title.isEmpty())title="JCam "+release.optString("version");
            StringBuilder msg=new StringBuilder("当前版本 ").append(installed)
                .append("　可用版本 ").append(release.optString("version"));
            JSONArray notes=release.optJSONArray("notes");
            if(notes!=null)for(int i=0;i<Math.min(notes.length(),5);i++)msg.append("\n\n").append(notes.optString(i));
            String url=downloadUrl(release);
            b.setTitle(title).setMessage(msg).setNegativeButton("稍后",null)
                .setNeutralButton("支持作者",(d,w)->open(a,LaunchPolicy.SUPPORT));
            if(!url.isEmpty())b.setPositiveButton("查看更新",(d,w)->open(a,url));
        }
        dialog=b.create();
        dialog.setOwnerActivity(a);
        dialog.show();
    }

    @Override public void onActivityResumed(Activity a){resumed=a;showNotice();}
    @Override public void onActivityPaused(Activity a){if(resumed==a)resumed=null;}
    @Override public void onActivityStopped(Activity a){if(supportPanel!=null&&supportPanel.owner==a)supportPanel.dialog.dismiss();if(--visible==0){
        rotating=a.isChangingConfigurations();
        if(dialog!=null && dialog.isShowing()){
            if(rotating)presented=false;
            dialog.dismiss();
        }
        dialog=null;
    }}
    @Override public void onActivityCreated(Activity a,Bundle b){}
    @Override public void onActivitySaveInstanceState(Activity a,Bundle b){}
    @Override public void onActivityDestroyed(Activity a){
        if(dialog!=null && dialog.getOwnerActivity()==a){
            if(dialog.isShowing())dialog.dismiss();
            dialog=null;
        }
    }
}
