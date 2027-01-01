package com.prismraw.camera;

import android.content.*;
import android.graphics.*;
import android.os.*;
import android.net.Uri;
import android.util.*;
import android.view.View;
import java.io.IOException;
import java.util.concurrent.*;
import org.json.JSONObject;

/** Decode only the covers Android is drawing. Cards share a bounded bitmap cache. */
final class GalleryThumbnails {
    private final ExecutorService worker=Executors.newSingleThreadExecutor();
    private static final class Preview {
        final Bitmap bitmap;
        final boolean rendered;
        Preview(Bitmap bitmap,boolean rendered){this.bitmap=bitmap;this.rendered=rendered;}
    }
    private static final LruCache<Uri,Preview> cache=new LruCache<Uri,Preview>(40*1024*1024){
        @Override protected int sizeOf(Uri key,Preview p){return p.bitmap.getAllocationByteCount();}
    };
    private static final Object[] locks=new Object[32];
    static { for(int i=0;i<locks.length;i++)locks[i]=new Object(); }

    static void trim() { cache.evictAll(); } // Views can still own these bitmaps.

    static Bitmap cached(Uri uri){
        Preview p=cache.get(uri);
        return p==null ? null : p.bitmap;
    }
    static void remember(Uri uri,Bitmap bitmap){
        if(bitmap==null)return;
        // A cache miss must not fail an already published export.
        try{cache.put(uri,new Preview(bitmap,false));}
        catch(OutOfMemoryError unavailable){/* Reload from MediaStore on demand. */}
    }

    // Only background callers wait on a decoder. UI binds cached() immediately.
    // RawDecoder already limits its output to 1024px. Retain that render once,
    // even if the camera icon or the viewer filmstrip was its first consumer.
    static Bitmap shared(Context c,Uri uri,boolean raw,boolean color,int edge,CancellationSignal signal)throws Exception{
        synchronized(locks[uri.hashCode() & (locks.length-1)]){
            signal.throwIfCanceled();
            Preview p=cache.get(uri);
            if(p!=null && (p.rendered || Math.max(p.bitmap.getWidth(),p.bitmap.getHeight())>=edge*.85f))return p.bitmap;
            try{
                Bitmap b=thumbnail(c,uri,raw,color,Math.max(400,edge),signal,true);
                if(b!=null && b!=cached(uri))remember(uri,b);
                return b;
            }catch(OutOfMemoryError unavailable){throw new IOException("预览内存不足",unavailable);}
        }
    }

    private final Context context;
    GalleryThumbnails(Context context){this.context=context.getApplicationContext();}
    void close(){worker.shutdownNow();}
    static void handoff(android.net.Uri uri,Bitmap image){
        remember(uri,snapshot(image));
    }

    // The export worker recycles its full-size bitmap before MediaStore publishes the URI.
    static Bitmap snapshot(Bitmap image){
        if(image==null||image.isRecycled())return null;
        try{
            int w=image.getWidth(),h=image.getHeight();
            float scale=Math.min(1f,512f/Math.max(w,h));
            Bitmap copy=Bitmap.createScaledBitmap(image,Math.max(1,Math.round(w*scale)),Math.max(1,Math.round(h*scale)),true);
            return copy==image?image.copy(Bitmap.Config.ARGB_8888,false):copy;
        }catch(RuntimeException|OutOfMemoryError unavailable){return null;}
    }

    final class Cover extends View {
        private final PhotoLibrary.Photo photo;
        private final Paint paint=new Paint(Paint.FILTER_BITMAP_FLAG);
        private final Rect bounds=new Rect();
        private final Rect crop=new Rect();
        private boolean failed;
        private CancellationSignal request;
        Cover(Context c,PhotoLibrary.Photo photo){
            super(c);this.photo=photo;setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
        }
        @Override protected void onDetachedFromWindow(){
            if(request!=null)request.cancel();request=null;
            super.onDetachedFromWindow();
        }
        @Override protected void onDraw(Canvas canvas){
            Bitmap image=cached(photo.uri);
            if(image!=null){
                int w=image.getWidth(),h=image.getHeight();
                float scale=Math.max(getWidth()/(float)w,getHeight()/(float)h);
                int cw=Math.min(w,Math.max(1,Math.round(getWidth()/scale)));
                int ch=Math.min(h,Math.max(1,Math.round(getHeight()/scale)));
                crop.set((w-cw)/2,(h-ch)/2,(w+cw)/2,(h+ch)/2);
                bounds.set(0,0,getWidth(),getHeight());canvas.drawBitmap(image,crop,bounds,paint);
            }else if(!failed&&request==null&&!worker.isShutdown()){
                CancellationSignal signal=new CancellationSignal();request=signal;
                worker.execute(()->{
                    if(signal.isCanceled())return;
                    Bitmap bitmap=null;
                    try{bitmap=shared(context,photo.uri,photo.raw,photo.color,320,signal);}catch(Exception|LinkageError ex){
                        if(!signal.isCanceled())Log.w("PrismThumbnail",photo.name,ex);
                    }
                    Bitmap result=bitmap;
                    new Handler(Looper.getMainLooper()).post(()->{
                        if(request!=signal||signal.isCanceled())return;
                        request=null;
                        if(result==null)failed=true;
                        invalidate();
                    });
                });
            }
        }
    }

    static Bitmap decode(Context context,android.net.Uri uri,boolean raw,boolean color,int edge,CancellationSignal signal)throws Exception{
        try { return thumbnail(context,uri,raw,color,edge,signal,false); }
        catch (OutOfMemoryError unavailable) { throw new IOException("预览内存不足",unavailable); }
    }

    private static Bitmap thumbnail(Context context,Uri uri,boolean raw,boolean color,int edge,CancellationSignal signal,boolean share)throws Exception{
        if(color)return ColorDng.preview(context,uri,edge);
        try{
            Bitmap thumb=!raw?null:context.getContentResolver().loadThumbnail(uri,new Size(edge,edge),signal);
            if(thumb!=null&&Math.max(thumb.getWidth(),thumb.getHeight())>=edge*.85f)return thumb;
        }catch(IOException|UnsupportedOperationException ignored){/* Some system decoders lack JPEG XL DNG. */}
        signal.throwIfCanceled();
        if(!raw){
            return ImageDecoder.decodeBitmap(ImageDecoder.createSource(context.getContentResolver(),uri),
                (decoder,info,source)->{
                    int w=info.getSize().getWidth(),h=info.getSize().getHeight();
                    float scale=Math.min(1f,edge/(float)Math.max(w,h));
                    decoder.setAllocator(ImageDecoder.ALLOCATOR_SOFTWARE);decoder.setTargetSize(Math.max(1,Math.round(w*scale)),Math.max(1,Math.round(h*scale)));
                });
        }
        try(ParcelFileDescriptor fd=context.getContentResolver().openFileDescriptor(uri,"r",signal)){
            if(fd==null)throw new IOException("无法读取原片");
            try(ParcelFileDescriptor.AutoCloseInputStream input =
                    new ParcelFileDescriptor.AutoCloseInputStream(ParcelFileDescriptor.dup(fd.getFileDescriptor()))){
                Bitmap embedded=N7DngPreview.read(input.getChannel(),edge,signal);
                if(embedded!=null)return embedded;
            }catch(N7DngPreview.Unavailable omitted){throw omitted;}
            catch(IOException ignored){/* Let the existing RAW decoder try other containers. */}
            long handle=NativeRaw.open(fd.getFd());
            try{
                JSONObject meta=new JSONObject(NativeRaw.metadata(handle));
                int w=meta.getInt("width"),h=meta.getInt("height"),flip=meta.getInt("flip");
                int step=RawDecoder.step(w,h,RawDecoder.AMAZE);
                // Reduce the CFA before interpolation for viewer upgrades. Use the
                // linear path if a capture or editor render already occupies the worker.
                if(share && edge>1024 && step>1 && NativeRaw.previewAvailable()){
                    signal.throwIfCanceled();
                    if(Thread.currentThread().isInterrupted())throw new OperationCanceledException();
                    try{NativeRaw.prepare(handle,context.getAssets(),RawDecoder.AMAZE,false,null);}
                    catch(IOException unsupported){/* Keep the linear fallback for nonstandard mosaics. */}
                    if(Thread.currentThread().isInterrupted())throw new OperationCanceledException();
                }
                w=(w+step-1)/step;h=(h+step-1)/step;
                boolean rotated=flip==5||flip==6;
                Bitmap preview=Bitmap.createBitmap(rotated?h:w,rotated?w:h,Bitmap.Config.ARGB_8888);
                try{
                    signal.throwIfCanceled();
                    NativeRaw.render(handle,preview,DngColor.cameraToProphoto(meta,new EditRecipe()),
                        new double[6],0,null,DngColor.toSrgb(),false);
                    if(share){
                        Bitmap rendered=preview;
                        cache.put(uri,new Preview(rendered,true));
                        preview=null;
                        return rendered;
                    }
                    float scale=Math.min(1f,edge/(float)Math.max(w,h));
                    Bitmap out=Bitmap.createScaledBitmap(preview,Math.max(1,Math.round(preview.getWidth()*scale)),
                        Math.max(1,Math.round(preview.getHeight()*scale)),true);
                    if(out==preview)preview=null;
                    return out;
                }finally{if(preview!=null)preview.recycle();}
            }finally{NativeRaw.close(handle);}
        }
    }
}
