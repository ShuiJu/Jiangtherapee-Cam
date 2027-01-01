package com.prismraw.camera;

import android.hardware.camera2.DngCreator;
import android.media.Image;
import android.util.Size;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.Arrays;

/** Only suppress a display-space placeholder when an independent camera profile exists. */
final class DngGuard {
    // XYZ->sRGB * Bradford(D50,D65) * diag(D50)
    private static final double[][] TO_RGB = {
        {3.02184513,-1.61705552,-.40478961},
        {-.94386155,1.91626123,.02760032},
        {.06938919,-.22900993,1.15962075}};
    private static final double[][] XYZ = {
        {.4124564,.3575761,.1804375},
        {.2126729,.7151522,.0721750},
        {.0193339,.1191920,.9503041}};

    private static double[][] normalized(double[][] a) {
        if (a==null || a.length!=3) return null;
        double[][] m=new double[3][3];
        for(int i=0;i<3;i++){
            if(a[i].length!=3) return null;
            double sum=a[i][0]+a[i][1]+a[i][2];
            if(!(sum>.01 && Double.isFinite(sum))) return null;
            for(int j=0;j<3;j++) m[i][j]=a[i][j]/sum;
        }
        return m;
    }
    private static double[][] multiply(double[][] a,double[][] b){
        double[][] out=new double[3][3];
        for(int y=0;y<3;y++)for(int x=0;x<3;x++)for(int k=0;k<3;k++)
            out[y][x]+=a[y][k]*b[k][x];
        return out;
    }
    private static double distance(double[][] a){
        double d=0;
        for(int i=0;i<3;i++)for(int j=0;j<3;j++)d=Math.max(d,Math.abs(a[i][j]-(i==j?1:0)));
        return d;
    }
    private static boolean placeholder(double[][] fm){
        double[][] f=normalized(fm);
        return f!=null && distance(multiply(TO_RGB,f))<.05;
    }
    private static boolean independent(double[][] cm){
        if(cm==null)return false;
        double[][] m=normalized(multiply(cm,XYZ));
        if(m==null)return false;
        double d=0;
        for(int i=0;i<3;i++){
            int j=(i+1)%3,k=(i+2)%3;
            d+=m[0][i]*(m[1][j]*m[2][k]-m[1][k]*m[2][j]);
        }
        double diff=distance(m);
        return Double.isFinite(d) && d>1e-4 && diff>.08 && diff<8;
    }
    static boolean ignore(double[][] first,double[][] second,double[][] color) {
        return placeholder(first) && placeholder(second) && independent(color);
    }

    private static double[][] matrix(ByteBuffer b,int e){
        int type=b.getShort(e+2)&65535;
        if((type!=10 && type!=5)||b.getInt(e+4)!=9)return null;
        int pos=b.getInt(e+8);
        if(pos<8 || pos>b.limit()-72)return null;
        double[][] a=new double[3][3];
        for(int i=0;i<9;i++){
            int den=b.getInt(pos+4);
            if(den==0)return null;
            a[i/3][i%3]=b.getInt(pos)/(double)den;
            pos+=8;
        }
        return a;
    }

    // Compact just IFD0. Pixel offsets, external values and the next-IFD pointer
    // remain absolute. Unknown/malformed TIFF dialects pass through untouched.
    static void clean(byte[] header,int size){
        if(size<10 || size>header.length)return;
        ByteBuffer b=ByteBuffer.wrap(header,0,size);
        if(header[0]=='I' && header[1]=='I')b.order(ByteOrder.LITTLE_ENDIAN);
        else if(header[0]!='M' || header[1]!='M')return;
        if(b.getShort(2)!=42)return;
        int at=b.getInt(4);
        if(at<8 || at>size-6)return;
        int count=b.getShort(at)&65535, first=at+2, end=first+12*count;
        if(end>size-4)return;
        int n=0;
        boolean color=false;
        for(int e=first;e<end;e+=12){
            int tag=b.getShort(e)&65535;
            if(tag==50964||tag==50965){
                if(!placeholder(matrix(b,e)))return;
                n++;
            }
            if(tag==50721||tag==50722) {
                if(!independent(matrix(b,e)))return;
                color=true;
            }
        }
        if(n==0 || !color)return;
        int dst=first;
        for(int e=first;e<end;e+=12){
            int tag=b.getShort(e)&65535;
            if(tag==50964||tag==50965)continue;
            if(e!=dst)System.arraycopy(header,e,header,dst,12);
            dst+=12;
        }
        b.putInt(dst,b.getInt(end));
        Arrays.fill(header,dst+4,end+4,(byte)0);
        b.putShort(at,(short)(count-n));
    }
    static void cleanHeader(byte[] header){clean(header,header.length);}

    // Android writes metadata before the pixel stream. Bound memory per burst
    // frame, and do not hold the target open or copy the entire image.
    static final class Prefix extends OutputStream {
        final OutputStream target;
        private byte[] buf=new byte[128*1024];
        private int filled;
        Prefix(OutputStream out){target=out;}
        @Override public void write(int x)throws IOException {
            if(buf==null){target.write(x);return;}
            buf[filled++]=(byte)x;
            if(filled==buf.length)finish();
        }
        @Override public void write(byte[] b,int off,int n)throws IOException {
            if(buf!=null){
                int k=Math.min(n,buf.length-filled);
                System.arraycopy(b,off,buf,filled,k);
                filled+=k;off+=k;n-=k;
                if(filled==buf.length)finish();
            }
            if(n>0)target.write(b,off,n);
        }
        void finish()throws IOException {
            if(buf!=null){
                clean(buf,filled);
                target.write(buf,0,filled);
                buf=null;
            }
        }
    }
    static void writeByteBuffer(DngCreator d,OutputStream o,Size size,ByteBuffer b,long offset)throws IOException{
        Prefix p=new Prefix(o);
        d.writeByteBuffer(p,size,b,offset);
        p.finish();
    }
    static void writeImage(DngCreator d,OutputStream o,Image image)throws IOException{
        Prefix p=new Prefix(o);
        d.writeImage(p,image);
        p.finish();
    }
    // Standard RAW export is already rotated. Never carry GPS or the old thumbnail.
    static byte[] rawExif(java.io.File jpeg,android.content.Context context,android.net.Uri source) {
        return rawExif(jpeg,context,source,1);
    }
    static byte[] rawExif(java.io.File jpeg,android.content.Context context,android.net.Uri source,int orientation) {
        long start=android.os.SystemClock.elapsedRealtime();
        java.io.File stub=null;
        try {
            // saveAttributes rewrites its entire file. Let Android serialize just the
            // header and insert its APP1 when the original JPEG is copied to MediaStore.
            stub=java.io.File.createTempFile("jcam-exif-", ".jpg",jpeg.getParentFile());
            JpegProfile.header(jpeg,stub);
            writeExif(stub,context,source,orientation);
            return JpegProfile.readExif(stub);
        } catch (Exception unsupported) {
            android.util.Log.w("JCamColor","JPEG header EXIF unavailable, using full file",unsupported);
            try { writeExif(jpeg,context,source,orientation); }
            catch (Exception e) { android.util.Log.w("JCam","JPEG EXIF unavailable",e); }
            return null;
        } finally {
            if (stub!=null && !stub.delete()) android.util.Log.w("JCam","Could not remove EXIF cache");
            CaptureColor.logStage("exif",start);
        }
    }

    private static void writeExif(java.io.File jpeg,android.content.Context context,android.net.Uri source,int orientation)
            throws IOException {
        android.media.ExifInterface out=new android.media.ExifInterface(jpeg.getPath());
        out.setAttribute("Orientation",Integer.toString(orientation));
        out.setAttribute("Software","JCam 11.3");
        try(android.os.ParcelFileDescriptor p=context.getContentResolver().openFileDescriptor(source,"r")){
            if(p!=null) copyTags(out,new android.media.ExifInterface(p.getFileDescriptor()));
        }catch(Exception e){android.util.Log.w("JCam","Source EXIF unavailable",e);}
        DngCapture capture = null;
        if (out.getAttribute("ExposureTime") == null || out.getAttribute("ISOSpeedRatings") == null) {
            try (java.io.InputStream in = context.getContentResolver().openInputStream(source)) {
                if (in != null) {
                    DngCapture root = DngCapture.read(in);
                    for (String tag : root.attributes.keySet()) {
                        if (out.getAttribute(tag) != null) continue;
                        out.setAttribute(tag, root.attributes.get(tag));
                        if ("ExposureTime".equals(tag)) capture = root;
                    }
                }
            } catch (Exception e) { android.util.Log.w("JCam", "DNG IFD0 unavailable", e); }
        }
        out.saveAttributes();
        if (capture != null) preserveExposure(jpeg, capture);
    }
    // Framework setAttribute converts decimal seconds to a rational with only
    // four decimal places. Restore the sensor fraction in its saved APP1 slot.
    private static void preserveExposure(java.io.File jpeg, DngCapture capture) throws IOException {
        android.media.ExifInterface saved = new android.media.ExifInterface(jpeg);
        long[] slot = saved.getAttributeRange("ExposureTime");
        if (slot == null || slot[1] != 8) return;
        try (java.io.RandomAccessFile file = new java.io.RandomAccessFile(jpeg, "rw")) {
            if (file.readInt() != 0xffd8ffe1) return;
            int end = 4 + file.readUnsignedShort();
            if (slot[0] < 20 || slot[0] > end - 8 || end > file.length()
                    || file.readInt() != 0x45786966 || file.readShort() != 0) return;
            int tiff = file.readInt();
            ByteBuffer value = ByteBuffer.allocate(8);
            if (tiff == 0x49492a00) value.order(ByteOrder.LITTLE_ENDIAN);
            else if (tiff != 0x4d4d002a) return;
            value.putInt((int) capture.numerator).putInt((int) capture.denominator);
            file.seek(slot[0]);
            file.write(value.array());
        }
    }
    static void copyTags(android.media.ExifInterface out, android.media.ExifInterface ref){
        for(String tag:new String[]{"Make","Model","DateTime","DateTimeOriginal","SubSecTimeOriginal",
                "FocalLengthIn35mmFilm","LensModel","ExposureTime",android.media.ExifInterface.TAG_ISO_SPEED_RATINGS,
                "FocalLength","FNumber"}){
            String value=ref.getAttribute(tag);
            if(value!=null && !value.isEmpty() && out.getAttribute(tag)==null)out.setAttribute(tag,value);
        }
    }
    static int stableRotation(int degrees,int previous){
        // Keep the last quadrant within a ten-degree band around diagonals.
        int delta=Math.abs((degrees-previous+540)%360-180);
        return delta<55?previous:((degrees+45)/90*90)%360;
    }
}
