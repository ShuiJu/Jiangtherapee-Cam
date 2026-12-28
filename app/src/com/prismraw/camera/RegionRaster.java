package com.prismraw.camera;

import java.io.IOException;
import java.nio.*;
import java.nio.channels.FileChannel;
import static com.prismraw.camera.RegionModel.*;

/** Inspect only the headers needed to admit a platform region decoder.
 * Progressive JPEG coefficients and interlaced PNG passes can span the whole image. */
final class RegionRaster {
    private static final String BAD="照片头信息不完整，无法检查原始像素";
    private final FileChannel file;
    private final long size;
    private int width,height,orientation=1;

    RegionRaster(FileChannel file) throws IOException {
        this.file=file;
        size=file.size();
        require(size>=8 && size<=32L<<20,"此照片超出系统分区解码的大小限制");
    }
    private ByteBuffer read(long at,int n) throws IOException {
        require(at>=0 && at<=size-n,BAD);
        ByteBuffer b=ByteBuffer.allocate(n);
        while (b.hasRemaining()) require(file.read(b,at+b.position())>0,BAD);
        b.flip();
        return b;
    }
    Geometry probe() throws IOException {
        ByteBuffer sig=read(0,8);
        if (sig.getLong(0)==0x89504e470d0a1a0aL) png();
        else if ((sig.getInt(0)>>>8)==0xffd8ff) jpeg();
        else throw new IOException("此格式暂不支持像素检查");
        require(width>0 && width<=65535 && height>0 && height<=65535,BAD);
        return new Geometry(width,height,new Box(0,0,width,height),orientation,8,Domain.DISPLAY,TILE);
    }
    // APP1 Exif and PNG eXIf both contain a TIFF header. Follow only IFD0,
    // within this segment, without reading thumbnail, ICC or private payloads.
    private void exif(long start,int length) throws IOException {
        require(length>=10,BAD);
        ByteBuffer head=read(start,8);
        int order=head.getShort()&65535;
        require(order==0x4949 || order==0x4d4d,BAD);
        head.order(order==0x4949?ByteOrder.LITTLE_ENDIAN:ByteOrder.BIG_ENDIAN);
        require(head.getShort()==42,BAD);
        int offset=head.getInt();
        require(offset>=8 && offset<=length-2,BAD);
        int entries=read(start+offset,2).order(head.order()).getShort()&65535;
        require(entries<=512 && entries*12<=length-offset-2,BAD);
        ByteBuffer tags=read(start+offset+2,entries*12).order(head.order());
        for (int i=0;i<entries*12;i+=12) if (tags.getShort(i)==274) {
            require(tags.getShort(i+2)==3 && tags.getInt(i+4)==1,BAD);
            orientation=tags.getShort(i+8)&65535;
            if (orientation==0) orientation=1;
            return;
        }
    }
    private void png() throws IOException {
        ByteBuffer header=read(8,21);
        require(header.getInt()==13 && header.getInt()==0x49484452,BAD);
        width=header.getInt();height=header.getInt();
        require(header.get(20)==0,"交错 PNG 暂不支持像素检查");
        long at=33;
        for (int i=0;i<8192;i++) {
            ByteBuffer chunk=read(at,8);
            int n=chunk.getInt(),type=chunk.getInt();
            require(n>=0 && at+12+n<=size,BAD);
            require(type!=0x6163544c,"动态 PNG 暂不支持像素检查");
            if (type==0x65584966) exif(at+8,n);
            if (type==0x49454e44) return;
            at+=12+n;
        }
        throw new IOException("PNG 数据块过多");
    }
    private void jpeg() throws IOException {
        long at=2;
        int components=0;
        for (int i=0;i<512;i++) {
            ByteBuffer header=read(at,4);
            require((header.get()&255)==255,BAD);
            int marker=header.get()&255;
            if (marker==255) {at++;continue;}
            int n=header.getShort()&65535;
            require(n>=2 && at+2+n<=size,BAD);
            if (marker==0xc0) {
                require(components==0 && n>=11,BAD);
                ByteBuffer frame=read(at+4,6);
                require(frame.get()==8,BAD);
                height=frame.getShort()&65535;width=frame.getShort()&65535;
                components=frame.get()&255;
                require(components>0 && n==8+3*components,BAD);
            } else if (marker==0xda) {
                require(components>0 && n==6+2*components && (read(at+4,1).get()&255)==components,
                        "多次扫描的 JPEG 暂不支持像素检查");
                return;
            } else if (marker==0xe1 && n>=8 && read(at+4,6).getInt()==0x45786966 && read(at+8,2).getShort()==0) {
                exif(at+10,n-8);
            } else if (marker>=0xc1 && marker<=0xcf && marker!=0xc4) {
                throw new IOException("此 JPEG 编码暂不支持像素检查");
            }
            at+=2+n;
        }
        throw new IOException(BAD);
    }
}
