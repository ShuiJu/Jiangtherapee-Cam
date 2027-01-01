package com.prismraw.camera;

import android.content.Context;
import android.os.Build;
import android.widget.*;
import java.io.*;

final class CachePreferences {
    static HtpCache cache(Context app) {
        return new HtpCache(app.getNoBackupFilesDir(),Build.VERSION.SDK_INT>=31?Build.SOC_MODEL:"",Build.HARDWARE,Build.BOARD);
    }

    static void add(Context context,LinearLayout body) {
        LinearLayout card=Ui.card(context);
        Button remove=Ui.button(context,"删除非本机平台缓存",false,false,null);
        Button rebuild=Ui.button(context,"重新进行本地编译",false,false,null);
        card.addView(remove,-1,-2);
        card.addView(rebuild,-1,-2);
        body.addView(card,-1,-2);
        Context app=context.getApplicationContext();
        HtpCache cache=cache(app);
        Runnable refresh=()->{
            boolean enabled=false;
            try {enabled=cache.foreign(false) || cache.legacySeeds(app.getCodeCacheDir(),false);} catch(IOException ignored){}
            remove.setEnabled(enabled);
            remove.setAlpha(enabled?1f:.38f);
            rebuild.setEnabled(true);
        };
        refresh.run();
        android.view.View.OnClickListener click=v->{
            boolean compile=v==rebuild;
            remove.setEnabled(false);
            remove.setAlpha(.38f);
            rebuild.setEnabled(false);
            BoundedWait.daemon("jcam-cache",()->{
                String status;
                try {
                    cache.foreign(true);
                    cache.legacySeeds(app.getCodeCacheDir(),true);
                    if(compile) {
                        FirstRun.recompile(app);
                        status="正在重新编译，可在“处理与恢复”查看进度";
                    } else status="已删除非本机平台缓存";
                } catch(Exception|LinkageError e) {
                    status=Processing.reason(e,"暂时无法清理缓存");
                }
                String message=status;
                card.post(()->{
                    refresh.run();
                    Toast.makeText(app,message,Toast.LENGTH_LONG).show();
                });
            }).start();
        };
        remove.setOnClickListener(click);
        rebuild.setOnClickListener(click);
    }
}
