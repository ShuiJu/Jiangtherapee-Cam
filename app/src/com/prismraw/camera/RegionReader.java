package com.prismraw.camera;

import android.content.ContentResolver;
import android.graphics.*;
import android.net.Uri;
import android.os.*;
import android.util.Log;
import java.io.*;
import java.nio.ByteBuffer;
import java.nio.channels.FileChannel;
import java.util.*;
import java.util.concurrent.Semaphore;
import java.util.concurrent.atomic.AtomicBoolean;
import static com.prismraw.camera.RegionModel.*;

/** Owns one seekable descriptor. No development job, input copy or export queue. */
final class RegionReader implements Runnable {
    private static final Semaphore decoderSlot=new Semaphore(1,true);
    private final CancellationSignal signal=new CancellationSignal();
    private final Handler main=new Handler(Looper.getMainLooper());
    private final AtomicBoolean redraw=new AtomicBoolean();
    private final ContentResolver resolver;
    private final Uri uri;
    private final Listener listener;
    private final Thread thread=new Thread(this,"JCam-inspection");
    final Session<Patch> session;
    private BitmapRegionDecoder decoder;
    private RegionTiff tiff;

    interface Listener {
        void opened(Geometry g);
        void changed();
        void failed(String message);
    }

    static final class Patch implements Tile {
        final Bitmap image;
        final short[] rgb;
        Patch(Bitmap image,short[] rgb){this.image=image;this.rgb=rgb;}
        public int bytes(){return image.getAllocationByteCount()+(rgb==null?0:2*rgb.length);}
        int value(int x,int y,int c) {
            if (rgb==null) return (image.getPixel(x,y) >>> (16-8*c))&255;
            int channels=rgb.length/(image.getWidth()*image.getHeight());
            return rgb[(y*image.getWidth()+x)*channels+c]&65535;
        }
    }

    RegionReader(ContentResolver resolver,Uri uri,Listener listener,ProcessingPolicy policy) {
        this.resolver=resolver;this.uri=uri;this.listener=listener;
        session=new Session<>(policy.cacheBytes());
    }

    void start(){thread.start();}
    void close() {
        if (session.closed()) return;
        session.close();
        main.removeCallbacksAndMessages(null);
        thread.interrupt();
        signal.cancel();
    }

    private Geometry open(FileInputStream in) throws IOException {
        FileChannel file=in.getChannel();
        ByteBuffer sig=ByteBuffer.allocate(8);
        while (sig.hasRemaining()) require(file.read(sig,sig.position())>0,"原片为空或不支持随机读取");
        int type=sig.getInt(0);
        if (type==0x49492a00 || type==0x4d4d002a) {
            tiff=new RegionTiff(file);
            return tiff.geometry;
        }
        Geometry g=new RegionRaster(file).probe();
        require(g.w>TILE || g.h>TILE,"照片较小，请在相册中直接查看");
        file.position(0);
        decoder=BitmapRegionDecoder.newInstance(in.getFD(),false);
        require(decoder!=null && decoder.getWidth()==g.w && decoder.getHeight()==g.h,
                "系统无法按原始尺寸分区解码此照片");
        return g;
    }

    private List<Patch> decode(Request req) throws IOException {
        List<Patch> patches=new ArrayList<>();
        Box band=req.bounds;
        short[] data=tiff==null?null:tiff.region(band,req);
        if (req.cancelled()) return patches;
        for (Box b:req.missing) {
            if (req.cancelled()) break;
            int w=b.width(),h=b.height();
            if (tiff==null) {
                BitmapFactory.Options options=new BitmapFactory.Options();
                options.inPreferredConfig=Bitmap.Config.ARGB_8888;
                options.inPreferredColorSpace=ColorSpace.get(ColorSpace.Named.SRGB);
                Bitmap bitmap=decoder.decodeRegion(new Rect(b.l,b.t,b.r,b.b),options);
                require(bitmap!=null && bitmap.getWidth()==w && bitmap.getHeight()==h
                        && bitmap.getAllocationByteCount()<=4*TILE*TILE,"系统未能读取此区域");
                require(bitmap.getConfig()==Bitmap.Config.ARGB_8888 && bitmap.getColorSpace()!=null
                        && bitmap.getColorSpace().isSrgb(),"系统无法提供此区域的 8 位 sRGB 像素");
                patches.add(new Patch(bitmap,null));
            } else {
                int channels=tiff.geometry.domain==Domain.BAYER?1:3;
                short[] rgb=new short[w*h*channels];
                int[] pixels=new int[w*h];
                for (int j=0;j<h;j++) {
                    if (req.cancelled()) return patches;
                    int p=channels*(j*band.width()+b.l-band.l);
                    System.arraycopy(data,p,rgb,j*w*channels,w*channels);
                    for (int i=0;i<w;i++) pixels[j*w+i]=tiff.display(data,p+channels*i,b.l+i,b.t+j);
                }
                patches.add(new Patch(Bitmap.createBitmap(pixels,w,h,Bitmap.Config.ARGB_8888),rgb));
            }
        }
        return patches;
    }

    private void report(Throwable failure,Request req) {
        if (session.closed()) return;
        Log.w("JCamInspection","Region unavailable",failure);
        String detail=failure.getMessage();
        String reason=failure instanceof OutOfMemoryError?"像素检查内存不足":
                failure instanceof SecurityException?"无法读取原片，请检查相册权限":
                detail!=null && detail.matches("[\\u4e00-\\u9fff].{0,63}")?detail:"无法分区读取原片，请检查文件是否完整";
        main.post(()->{
            if (!session.closed() && (req==null || !req.cancelled())) listener.failed(reason);
        });
    }

    @Override public void run() {
        try {
            ParcelFileDescriptor fd=resolver.openFileDescriptor(uri,"r",signal);
            require(fd!=null,"无法打开原片，请检查相册权限");
            try (FileInputStream in=new ParcelFileDescriptor.AutoCloseInputStream(fd)) {
                Geometry g;
                decoderSlot.acquire();
                try {g=open(in);} finally {decoderSlot.release();}
                require(g.w>TILE || g.h>TILE,"照片较小，请在相册中直接查看");
                main.post(()->{if (!session.closed()) listener.opened(g);});
                for (;;) {
                    Request req=session.next();
                    if (req==null) break;
                    List<Patch> result=Collections.emptyList();
                    decoderSlot.acquire();
                    try {
                        if (!req.cancelled()) result=decode(req);
                    } catch (IOException | RuntimeException failure) {
                        if (session.failed(req)) report(failure,req);
                        continue;
                    } finally {decoderSlot.release();}
                    if (session.finish(req,result) && redraw.compareAndSet(false,true)) {
                        main.post(()->{redraw.set(false);if (!session.closed()) listener.changed();});
                    }
                }
            }
        } catch (InterruptedException cancelled) {
            Thread.currentThread().interrupt();
        } catch (IOException | RuntimeException | OutOfMemoryError failure) {
            report(failure,null);
        } finally {
            if (decoder!=null) decoder.recycle();
            decoder=null;tiff=null;
        }
    }
}
