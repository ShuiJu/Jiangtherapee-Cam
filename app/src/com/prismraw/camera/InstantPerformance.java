package com.prismraw.camera;
import android.content.Context;
import org.json.*;
import java.util.*;
/** Texture arrival intervals, separately labelled while the native job is active. */
final class InstantPerformance {
    private final ArrayList<Double> idle=new ArrayList<>(),processing=new ArrayList<>();
    private long last;private int mode;
    void reset(int mode){idle.clear();processing.clear();last=0;this.mode=mode;}
    void frame(boolean busy) {
        long now=System.nanoTime();
        if(last!=0) {
            ArrayList<Double> a=busy?processing:idle;
            if(a.size()<9000)a.add((now-last)/1e6);
            if(android.util.Log.isLoggable("Phase10",android.util.Log.DEBUG))
                android.util.Log.d("Phase10","tex dt="+(now-last)+" now="+now);
        }
        last=now;
    }
    private static JSONObject stats(ArrayList<Double> values)throws JSONException{
        JSONObject o=new JSONObject();o.put("count",values.size());if(values.isEmpty())return o;Collections.sort(values);
        double sum=0;int over50=0;for(double x:values){sum+=x;if(x>50)over50++;}
        return o.put("medianMs",values.get(values.size()/2)).put("p95Ms",values.get(Math.min(values.size()-1,(int)(values.size()*.95))))
            .put("maximumMs",values.get(values.size()-1)).put("meanMs",sum/values.size()).put("intervalsOver50Ms",over50);
    }
    void save(Context context){ArrayList<Double> a=new ArrayList<>(idle),b=new ArrayList<>(processing);int selected=mode;
        new Thread(()->{try{JSONObject o=new JSONObject().put("mode",selected).put("previewIdle",stats(a)).put("previewDuringInstant",stats(b))
            .put("backend",InstantService.prefs(context).getString("runningBackend","")).put("measurement","SurfaceTexture callback arrival intervals; includes capture/session stalls; UI render timing is separately in dumpsys gfxinfo");
            RawStore.audit(context,"instant-preview.json",o);
        }catch(Exception ignored){}},"Instant-preview-audit").start();}
}
