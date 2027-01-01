package com.prismraw.camera;

import android.app.*;
import android.content.*;
import android.net.Uri;
import android.os.Bundle;
import android.system.ErrnoException;
import android.system.Os;
import android.util.Log;
import android.widget.Toast;

public final class JCamApplication extends Application implements Application.ActivityLifecycleCallbacks {
    private SharedPreferences prefs;
    private SupportPanel supportPanel;

    @Override protected void attachBaseContext(Context base) {
        super.attachBaseContext(base);
        // Let Android schedule OpenMP workers. Some ROMs reject libomp's CPU affinity calls.
        try {
            Os.setenv("KMP_AFFINITY", "disabled", true);
            // The banded renderer alternates parallel tiles with serial RAW
            // unpacking. Park idle workers instead of spinning through JPEG I/O.
            Os.setenv("KMP_BLOCKTIME", "0", false);
        } catch (ErrnoException e) {
            Log.w("JCamApplication", "Could not disable OpenMP CPU affinity", e);
        }
    }

    @Override public void onCreate() {
        super.onCreate();
        prefs = getSharedPreferences("launch-notices", MODE_PRIVATE);
        registerActivityLifecycleCallbacks(this);
    }

    static void open(Activity activity, String url) {
        try { activity.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url))); }
        catch (ActivityNotFoundException e) { Toast.makeText(activity, "没有可打开网页的浏览器", Toast.LENGTH_SHORT).show(); }
    }

    void support(Activity a) {
        if (a.isFinishing() || a.isDestroyed() || (supportPanel != null && supportPanel.dialog.isShowing())) return;
        final SupportPanel next = new SupportPanel(a, () -> { if (supportPanel != null && supportPanel.owner == a) supportPanel = null; });
        supportPanel = next;
        next.show();
        prefs.edit().putString("support-month", java.time.YearMonth.now().toString()).apply();
    }

    @Override public void onActivityStarted(Activity activity) {}
    @Override public void onActivityResumed(Activity a) {}
    @Override public void onActivityPaused(Activity a) {}
    @Override public void onActivityStopped(Activity a) {
        if (supportPanel != null && supportPanel.owner == a) supportPanel.dialog.dismiss();
    }
    @Override public void onActivityCreated(Activity a, Bundle b) {}
    @Override public void onActivitySaveInstanceState(Activity a, Bundle b) {}
    @Override public void onActivityDestroyed(Activity a) {}
}
