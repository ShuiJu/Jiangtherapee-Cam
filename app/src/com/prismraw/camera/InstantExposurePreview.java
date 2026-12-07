package com.prismraw.camera;
import android.app.Activity;
import android.graphics.*;
import android.net.Uri;
import android.os.*;
import android.util.Log;
import android.view.*;
import java.util.concurrent.*;
/** Approximate live tone, corrected only by a matching recent RAW result. */
final class InstantExposurePreview {
 private final ExecutorService worker=Executors.newSingleThreadExecutor();private final Handler main=new Handler(Looper.getMainLooper());
 private int generation;private String preset="";private double gain=1,capturedScene;private long capturedAt;
 void stop(){generation++;preset="";gain=1;capturedAt=0;}
 void close(){stop();worker.shutdown();}
 void maybe(Activity a,TextureView view,int mode,boolean ready){String wanted=mode==6?"high":mode==7?"low":"";if(!wanted.equals(preset)){stop();preset=wanted;InstantPreview.exposure(view,1);}}
 void capture(TextureView view){Bitmap b=view.getBitmap(240,320);if(b!=null){capturedScene=mean(b);capturedAt=SystemClock.elapsedRealtime();b.recycle();}}
 void result(Activity a,TextureView view,Uri uri,boolean locked5000K){
  if(preset.isEmpty()||capturedAt==0||SystemClock.elapsedRealtime()-capturedAt>20000)return;
  Bitmap current=view.getBitmap(240,320);if(current==null)return;double scene=mean(current);current.recycle();
  if(Math.abs(Math.log(scene/Math.max(.001,capturedScene))/Math.log(2))>.2)return;
  if(locked5000K&&InstantPreview.factory(view))gain=1;
  int token=generation;Rect rect=new Rect();if(!view.getGlobalVisibleRect(rect)||rect.isEmpty())return;Bitmap shown=Bitmap.createBitmap(240,320,Bitmap.Config.ARGB_8888);
  PixelCopy.request(a.getWindow(),rect,shown,status->{if(status!=PixelCopy.SUCCESS||token!=generation){shown.recycle();return;}double visible=mean(shown);shown.recycle();double previous=gain;worker.execute(()->{Bitmap finalImage=null;try{
   finalImage=GalleryThumbnails.decode(a,uri,false,false,720,new CancellationSignal());if(finalImage==null)return;double target=mean(finalImage),value=Math.max(.2,Math.min(3,previous*target/Math.max(.005,visible)));
   main.post(()->{if(token!=generation||a.isDestroyed()||a.isFinishing())return;gain=value;InstantPreview.exposure(view,(float)gain);capturedAt=0;Log.i("JCamPreviewTone","RAW_RESULT gain="+gain+" targetMean="+target+" shownMean="+visible);});
  }catch(Exception e){Log.w("JCamPreviewTone","RAW tone result unavailable",e);}finally{if(finalImage!=null)finalImage.recycle();}});},main);
 }
 static double mean(Bitmap b){int w=b.getWidth(),h=b.getHeight();int[]row=new int[w];double sum=0;int count=0;for(int y=h/8;y<h-h/12;y+=3){b.getPixels(row,0,w,0,y,w,1);for(int x=w/12;x<w-w/12;x+=3){int p=row[x];double l=(.2126*((p>>>16)&255)+.7152*((p>>>8)&255)+.0722*(p&255))/255;sum+=Math.log(.02+l);count++;}}return Math.max(.001,Math.exp(sum/Math.max(1,count))-.02);}
}
