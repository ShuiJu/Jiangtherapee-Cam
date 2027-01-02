package com.prismraw.camera;

import android.app.*;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.os.*;
import android.util.Log;
import static com.prismraw.camera.ProcessingKeepalive.Change;
import static com.prismraw.camera.ProcessingModel.Kind;

/** The workers own the jobs. This non-sticky service owns only their foreground notification. */
public final class ProcessingService extends Service {
    private static final String CHANNEL="jcam_processing_active", TAG="JCamProcessing";
    private static final int ID=1202;
    private static final Handler MAIN=new Handler(Looper.getMainLooper());
    private static final ProcessingKeepalive jobs=new ProcessingKeepalive();
    private static ProcessingService running;
    private static boolean starting;
    private static Runnable delayedRaw;

    // Read on the same main looper as begin/finish. JTL exports are outside Processing.live.
    static boolean exporting() { return jobs.exporting(); }

    static void begin(Context app,String id,Kind kind) {
        MAIN.post(()->{
            Change change=jobs.begin(id,kind);
            if (change==Change.NONE) return;
            if (running!=null) { running.show(); return; }
            if (starting) return;
            if (kind==Kind.RAW) {
                // A short write never starts a service. Do not reset the timer on overlapping shots.
                if (change==Change.START) {
                    delayedRaw=()->start(app);
                    MAIN.postDelayed(delayedRaw,200);
                }
            } else start(app);
        });
    }

    static void finish(String id) {
        MAIN.post(()->{
            Change change=jobs.finish(id);
            if (change==Change.STOP) {
                cancelDelay();
                if (running!=null) running.stop();
            } else if (change==Change.UPDATE && running!=null) running.show();
        });
    }

    private static void cancelDelay() {
        if (delayedRaw!=null) MAIN.removeCallbacks(delayedRaw);
        delayedRaw=null;
    }

    private static void start(Context app) {
        cancelDelay();
        try {
            starting=app.startForegroundService(new Intent(app,ProcessingService.class))!=null;
        } catch (RuntimeException denied) {
            // Includes SecurityException and API 31+ ForegroundServiceStartNotAllowedException
            // (an IllegalStateException). Capture must still complete on restricted devices.
            starting=false;
            Log.w(TAG,"Foreground start unavailable",denied);
        }
    }

    @Override public int onStartCommand(Intent intent,int flags,int startId) {
        starting=false;
        running=this;
        // Even if the last job finished in transit, fulfill the foreground-start contract.
        show();
        if (!jobs.active()) stop();
        return START_NOT_STICKY;
    }

    private void show() {
        try {
            NotificationManager manager=getSystemService(NotificationManager.class);
            NotificationChannel channel=new NotificationChannel(CHANNEL,"照片处理",NotificationManager.IMPORTANCE_LOW);
            channel.setSound(null,null);
            channel.enableVibration(false);
            channel.setShowBadge(false);
            manager.createNotificationChannel(channel);
            Intent launch=getPackageManager().getLaunchIntentForPackage(getPackageName());
            PendingIntent tap=PendingIntent.getActivity(this,0,launch,PendingIntent.FLAG_IMMUTABLE);
            Notification.Builder builder=new Notification.Builder(this,CHANNEL)
                    .setSmallIcon(android.R.drawable.ic_menu_camera).setContentIntent(tap)
                    .setContentTitle("正在后台处理照片").setContentText(jobs.text())
                    .setOngoing(true).setOnlyAlertOnce(true).setShowWhen(false)
                    .setCategory(Notification.CATEGORY_SERVICE);
            if (Build.VERSION.SDK_INT>=31 && jobs.active())
                builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE);
            int type=Build.VERSION.SDK_INT>=35 ? ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROCESSING :
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC;
            startForeground(ID,builder.build(),type);
            Log.i(TAG,"foreground type="+type+" "+jobs.text());
        } catch (RuntimeException denied) {
            Log.w(TAG,"Foreground promotion unavailable",denied);
            stop();
        }
    }

    private void stop() {
        if (running==this) running=null;
        try { stopForeground(STOP_FOREGROUND_REMOVE); }
        finally { stopSelf(); }
        Log.i(TAG,"stopped");
    }

    @Override public void onTimeout(int startId,int type) { stop(); }
    @Override public void onTaskRemoved(Intent rootIntent) {
        if (!jobs.active()) stop();
    }
    @Override public void onDestroy() {
        if (running==this) {
            running=null;
            stopForeground(STOP_FOREGROUND_REMOVE);
        }
        super.onDestroy();
    }
    @Override public IBinder onBind(Intent intent) { return null; }
}
