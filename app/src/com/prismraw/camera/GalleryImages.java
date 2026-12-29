package com.prismraw.camera;

import android.content.Context;
import android.graphics.*;
import android.media.MediaMetadataRetriever;
import android.os.*;
import android.util.Size;
import android.widget.ImageView;
import java.util.concurrent.*;

/** Shared bounded cache and recycled-view requests, independent of collection size. */
final class GalleryImages {
 final ThreadPoolExecutor workers=new ThreadPoolExecutor(2,2,20,TimeUnit.SECONDS,new ArrayBlockingQueue<>(96),new ThreadPoolExecutor.DiscardOldestPolicy());
 private final Context app;private final Handler main=new Handler(Looper.getMainLooper());
 GalleryImages(Context c){app=c.getApplicationContext();workers.allowCoreThreadTimeOut(true);}
 void close(){workers.shutdownNow();}
 void load(ImageView view,GalleryStore.Item item,int edge){
  String key=item.key();
  view.setTag(key);
  Bitmap cached=GalleryThumbnails.cached(item.uri);
  view.setImageBitmap(cached);
  if(cached!=null && Math.max(cached.getWidth(),cached.getHeight())>=edge*.85f)return;
  workers.execute(()->{
   if(!key.equals(view.getTag())||workers.isShutdown())return;
   try{
    Bitmap result=decode(app,item,edge);
    if(result!=null)main.post(()->{if(key.equals(view.getTag())&&!workers.isShutdown())view.setImageBitmap(result);});
   }catch(Exception|LinkageError ignored){}
  });
 }
 static Bitmap decode(Context c,GalleryStore.Item item,int edge)throws Exception{
  if(!item.video)return GalleryThumbnails.shared(c,item.uri,item.raw,item.color,edge,new CancellationSignal());
  Bitmap result;
  try{result= c.getContentResolver().loadThumbnail(item.uri,new Size(edge,edge),new CancellationSignal());}catch(Exception e){try(MediaMetadataRetriever retriever=new MediaMetadataRetriever()){retriever.setDataSource(c,item.uri);result=retriever.getScaledFrameAtTime(0,MediaMetadataRetriever.OPTION_CLOSEST_SYNC,edge,edge);}}
  GalleryThumbnails.remember(item.uri,result);
  return result;
 }
}
