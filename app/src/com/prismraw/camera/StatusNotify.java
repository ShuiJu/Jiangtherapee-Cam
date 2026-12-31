package com.prismraw.camera;

import android.Manifest;
import android.app.*;
import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.SystemClock;
import android.widget.Toast;

/** Main-thread camera warnings. Notification permission is optional. */
final class StatusNotify {
    private static final String CHANNEL="capture_warnings";
    private static final int ID=1201;
    private static boolean created;
    private static String last;
    private static long when;

    static void state(Context context,String text) {
        if (CaptureUiPolicy.warning(text)) warn(context,text);
    }

    static void warn(Context context,String text) {
        if (text==null || text.trim().isEmpty()) return;
        long now=SystemClock.uptimeMillis();
        if (text.equals(last) && now-when<1600) return;
        last=text;
        when=now;
        Context app=context.getApplicationContext();
        Toast.makeText(app,text,Toast.LENGTH_SHORT).show();
        try {
            NotificationManager manager=app.getSystemService(NotificationManager.class);
            if (manager==null) return;
            if (!created) {
                manager.createNotificationChannel(new NotificationChannel(CHANNEL,"拍摄提醒",
                        NotificationManager.IMPORTANCE_LOW));
                created=true;
            }
            if (Build.VERSION.SDK_INT>=33 && app.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)
                    !=PackageManager.PERMISSION_GRANTED || !manager.areNotificationsEnabled()) return;
            manager.notify(ID,new Notification.Builder(app,CHANNEL)
                    .setSmallIcon(android.R.drawable.stat_notify_error).setContentTitle("拍摄提醒")
                    .setContentText(text).setStyle(new Notification.BigTextStyle().bigText(text))
                    .setOnlyAlertOnce(true).setAutoCancel(true).build());
        } catch (RuntimeException unavailable) {
            android.util.Log.w("JCamCamera","Notification unavailable",unavailable);
        }
    }
}
