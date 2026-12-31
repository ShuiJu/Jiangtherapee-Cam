package com.prismraw.camera;

import android.content.*;
import android.graphics.*;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.util.Half;
import java.io.*;
import java.nio.*;
import org.json.JSONObject;

/** The chart display and sampler share one oriented, linear, ungraded DNG preview. */
final class ChartImage implements ColorChartSolver.Image {
    final Bitmap bitmap;
    private final ShortBuffer raw;
    private final int stride;
    private final double[] matrix;

    static ChartImage read(Context context,Uri uri) throws Exception {
        // LibRaw reopens /proc/self/fd. A document provider can return a pipe or a
        // descriptor that cannot be reopened under scoped storage. Stage only such
        // imports, with a disk bound, and remove the private copy before sampling.
        if ("media".equals(uri.getAuthority())) {
            try (ParcelFileDescriptor fd=context.getContentResolver().openFileDescriptor(uri,"r")) {
                if (fd==null) throw new IOException("无法打开色卡照片");
                return decode(fd);
            }
        }
        File local=File.createTempFile("chart-",".dng",context.getCacheDir());
        try {
            try (InputStream in=context.getContentResolver().openInputStream(uri);
                 OutputStream out=new FileOutputStream(local)) {
                if (in==null) throw new IOException("无法打开色卡照片");
                byte[] buffer=new byte[65536];
                int total=0;
                for (int n;(n=in.read(buffer))!=-1;) {
                    if ((total+=n)>256*1024*1024) throw new IOException("色卡文件超过 256 MB");
                    out.write(buffer,0,n);
                }
            }
            try (ParcelFileDescriptor fd=ParcelFileDescriptor.open(local,ParcelFileDescriptor.MODE_READ_ONLY)) {
                return decode(fd);
            }
        } finally {
            if (!local.delete()) android.util.Log.w("JCamColor","Could not remove chart cache");
        }
    }
    private static ChartImage decode(ParcelFileDescriptor fd) throws Exception {
        long handle=NativeRaw.open(fd.getFd());
        try {
            JSONObject meta=new JSONObject(NativeRaw.metadata(handle));
            int w=meta.getInt("width"),h=meta.getInt("height"),flip=meta.getInt("flip");
            if (w<64 || h<64 || (long)w*h>64000000) throw new IOException("DNG 尺寸超出预览范围");
            int step=RawDecoder.step(w,h,RawDecoder.FAST);
            w=(w+step-1)/step; h=(h+step-1)/step;
            boolean swap=flip==5 || flip==6;
            Bitmap camera=Bitmap.createBitmap(swap?h:w,swap?w:h,Bitmap.Config.RGBA_F16);
            try {
                NativeRaw.linearPreview(handle,camera);
                return new ChartImage(camera,DngColor.cameraToSrgb(meta,new EditRecipe()));
            } finally { camera.recycle(); }
        } finally { NativeRaw.close(handle); }
    }
    private ChartImage(Bitmap camera,double[] matrix) {
        this.matrix=matrix;
        stride=camera.getRowBytes()/2;
        ByteBuffer bytes=ByteBuffer.allocateDirect(camera.getByteCount()).order(ByteOrder.nativeOrder());
        camera.copyPixelsToBuffer(bytes);
        bytes.rewind();
        raw=bytes.asShortBuffer();
        int w=camera.getWidth(),h=camera.getHeight();
        bitmap=Bitmap.createBitmap(w,h,Bitmap.Config.ARGB_8888);
        int[] row=new int[w];
        int[] gamma=new int[4096];
        for (int i=0;i<gamma.length;i++) gamma[i]=(int)Math.round(255*DirectJpegLook.encode(i/4095.));
        for (int y=0;y<h;y++) {
            for (int x=0;x<w;x++) {
                int rgb=0xff000000;
                for (int c=0;c<3;c++)
                    rgb|=gamma[Math.max(0,Math.min(4095,(int)(channel(x,y,c)*4095)))]<<(16-8*c);
                row[x]=rgb;
            }
            bitmap.setPixels(row,0,w,0,y,w,1);
        }
    }
    @Override public double channel(int x,int y,int c) {
        int j=y*stride+4*x,k=c*3;
        return matrix[k]*Half.toFloat(raw.get(j))+matrix[k+1]*Half.toFloat(raw.get(j+1))+
                matrix[k+2]*Half.toFloat(raw.get(j+2));
    }
}
