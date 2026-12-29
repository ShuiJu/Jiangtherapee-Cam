package com.prismraw.camera;

import java.io.*;
import java.nio.*;
import java.nio.channels.FileChannel;
import java.nio.charset.StandardCharsets;
import java.util.*;
import static com.prismraw.camera.RegionModel.*;

/** Seekable classic TIFF. No full-raster allocation, extraction or metadata blob reads. */
final class RegionTiff {
    static final int MAX_SEGMENT=16<<20, MAX_PIXELS=2<<20, MAX_BLOCKS=65536;
    private static final String BAD="原片目录或像素布局不完整";
    private final FileChannel file;
    private final long size;
    private final ByteOrder order;
    private final long[] offsets,lengths;
    private final int blockWidth,blockHeight,across,channels;
    private final boolean tiled,jpeg;
    final Geometry geometry;
    private final byte[][] curve;

    private ByteBuffer read(long at,int n) throws IOException {
        return read(at,n,null);
    }
    private ByteBuffer read(long at,int n,Cancel cancel) throws IOException {
        require(at>=0 && n>=0 && at<=size-n,BAD);
        ByteBuffer buf=ByteBuffer.allocate(n).order(order);
        while (buf.position()<n) {
            if (cancel!=null && cancel.cancelled()) return null;
            buf.limit(Math.min(n,buf.position()+65536));
            if (file.read(buf,at+buf.position())<=0) throw new EOFException(BAD);
        }
        buf.flip();
        return buf;
    }
    private static long u32(ByteBuffer b){return b.getInt()&0xffffffffL;}
    private static int u16(ByteBuffer b){return b.getShort()&65535;}
    private final class Field {
        final int type;
        final long count,inline,offset;
        Field(ByteBuffer b,long base) {
            type=u16(b);count=u32(b);inline=base+b.position();offset=u32(b);
        }
        ByteBuffer value(int unit,int limit) throws IOException {
            require(count>0 && count<=limit,BAD);
            int n=(int)count*unit;
            return read(n<=4?inline:offset,n);
        }
        long[] integers(int max) throws IOException {
            require(type==3 || type==4 || type==13,BAD);
            ByteBuffer b=value(type==3?2:4,max);
            long[] a=new long[(int)count];
            for (int i=0;i<a.length;i++) a[i]=type==3?u16(b):u32(b);
            return a;
        }
    }
    private final class Directory {
        final Map<Integer,Field> fields=new HashMap<>();
        Directory(long at) throws IOException {
            require(at>=8,BAD);
            int n=u16(read(at,2));
            require(n>0 && n<=512,BAD);
            ByteBuffer b=read(at+2,n*12+4);
            for (int i=0;i<n;i++) {
                int tag=u16(b);
                require(fields.put(tag,new Field(b,at+2))==null,BAD);
            }
        }
        boolean has(int tag){return fields.containsKey(tag);}
        long[] numbers(int tag,int max) throws IOException {
            require(has(tag),BAD);
            return fields.get(tag).integers(max);
        }
        int scalar(int tag,int fallback) throws IOException {
            if (!has(tag)) return fallback;
            long n=numbers(tag,1)[0];
            require(n<=Integer.MAX_VALUE,BAD);
            return (int)n;
        }
        double[] levels(int tag,int max,double fallback) throws IOException {
            Field f=fields.get(tag);
            if (f==null) return new double[]{fallback};
            require(f.count==1 || f.count==max,BAD);
            double[] a=new double[(int)f.count];
            if (f.type==5) {
                ByteBuffer b=f.value(8,max);
                for (int i=0;i<a.length;i++) {
                    long num=u32(b),den=u32(b);
                    require(den!=0,BAD);
                    a[i]=num/(double)den;
                }
            } else {
                long[] raw=f.integers(max);
                for (int i=0;i<a.length;i++) a[i]=raw[i];
            }
            return a;
        }
        int[] pair(int tag,int x,int y) throws IOException {
            if (!has(tag)) return new int[]{x,y};
            double[] a=levels(tag,2,0);
            require(a.length==2 && a[0]==(int)a[0] && a[1]==(int)a[1] && a[0]<=65535 && a[1]<=65535,
                    "暂不支持此裁剪范围");
            return new int[]{(int)a[0],(int)a[1]};
        }
        byte[] bytes(int tag,int n) throws IOException {
            Field f=fields.get(tag);
            require(f!=null && f.type==1 && f.count==n,BAD);
            return f.value(1,n).array();
        }
        String bayer(int phase) throws IOException {
            require(Arrays.equals(pair(33421,0,0),new int[]{2,2}) && scalar(50711,1)==1
                    && (!has(50710) || Arrays.equals(bytes(50710,3),new byte[]{0,1,2})),BAD);
            byte[] pattern=bytes(33422,4);
            StringBuilder sites=new StringBuilder();
            for (int i=0;i<4;i++) {
                int color=pattern[i^phase];
                require(color>=0 && color<=2,BAD);
                sites.append("RGB".charAt(color));
            }
            String cfa=sites.toString();
            require(Arrays.asList("RGGB","BGGR","GRBG","GBRG").contains(cfa),BAD);
            return cfa;
        }
        boolean linear() throws IOException {
            return scalar(262,0)==34892 && (scalar(254,0)&1)==0;
        }
        boolean developed() throws IOException {
            Field f=fields.get(50708);
            if (f==null || f.type!=2 || f.count<1 || f.count>128) return false;
            String name=new String(f.value(1,128).array(),StandardCharsets.US_ASCII).trim();
            return name.equals("JCam JTL Linear sRGB") || name.equals("Prism RAW 65000 Linear sRGB")
                    || name.equals("JCam ToLeica 65000 Linear sRGB");
        }
    }

    RegionTiff(FileChannel file) throws IOException {
        this.file=file;
        size=file.size();
        require(size>=8 && size<=0xffffffffL,"仅支持普通 TIFF 和 DNG 文件");
        ByteBuffer header=ByteBuffer.allocate(8);
        while (header.hasRemaining()) require(file.read(header,header.position())>0,BAD);
        header.flip();
        int mark=u16(header);
        require(mark==0x4949 || mark==0x4d4d,"不支持此原片格式");
        order=mark==0x4949?ByteOrder.LITTLE_ENDIAN:ByteOrder.BIG_ENDIAN;
        header.order(order);
        require(u16(header)==42,"不支持此 TIFF 版本");
        Directory main=new Directory(u32(header)),raw=main;
        boolean dng=main.has(50706);
        if (dng && !main.linear() && main.has(330)) {
            for (long at:main.numbers(330,16)) {
                Directory child=new Directory(at);
                if (child.linear()) {raw=child;break;}
            }
        }
        boolean linear=raw.linear();
        boolean mosaic=dng && raw.scalar(262,0)==32803 && (raw.scalar(254,0)&1)==0;
        channels=mosaic?1:3;
        require(linear || mosaic || !dng && raw.scalar(262,0)==2 && (raw.scalar(254,0)&1)==0,
                "不支持此 TIFF 或 DNG 像素格式");
        int w=raw.scalar(256,0),h=raw.scalar(257,0);
        require(w>=1 && h>=1 && w<=65535 && h<=65535,BAD);
        require(raw.scalar(277,1)==channels && raw.scalar(284,1)==1 && raw.scalar(266,1)==1
                && raw.scalar(317,1)==1,"不支持此像素排列或预测方式");
        int[] subTile=raw.pair(50974,1,1);
        require(subTile[0]==1 && subTile[1]==1 && raw.scalar(50975,1)==1,
                "暂不支持交错行或子块排列");
        if (linear) {
            int[] repeat=raw.pair(50713,1,1);
            double[] scale=raw.levels(50718,2,1);
            require(!raw.has(50712) && !raw.has(50715) && !raw.has(50716)
                    && repeat[0]==1 && repeat[1]==1 && scale[0]==1 && scale[scale.length-1]==1,
                    "暂不支持此原片的线性化、黑电平或像素比例");
        }
        if (raw.has(339)) for (long format:raw.numbers(339,3)) require(format==1,"仅支持无符号整数像素");
        long[] depths=raw.numbers(258,channels);
        require(depths.length==channels && depths[0]==depths[channels-1] && depths[0]==depths[channels/2],BAD);
        int bits=(int)depths[0],codec=raw.scalar(259,1);
        if (mosaic) require(codec==1 && bits==16 && !raw.has(50712)
                && !raw.has(50715) && !raw.has(50716),"只支持未压缩的 16 位 Bayer DNG");
        jpeg=codec==7;
        require(jpeg && bits==16 && !raw.has(347) || codec==1 &&
                (bits==8 || bits==10 || bits==12 || bits==14 || bits==16),"暂不支持此压缩方式或位深");
        long[] active=raw.has(50829)?raw.numbers(50829,4):new long[]{0,0,h,w};
        require(active.length==4 && active[0]<active[2] && active[1]<active[3] && active[2]<=h && active[3]<=w,BAD);
        int[] origin=raw.pair(50719,0,0),dim=raw.pair(50720,(int)(active[3]-active[1]),(int)(active[2]-active[0]));
        int l=(int)active[1]+origin[0],t=(int)active[0]+origin[1];
        require(dim[0]>0 && dim[1]>0 && l+dim[0]<=active[3] && t+dim[1]<=active[2],BAD);
        tiled=raw.has(324);
        if (tiled) {
            blockWidth=raw.scalar(322,0);blockHeight=raw.scalar(323,0);
        } else {
            blockWidth=w;
            blockHeight=(int)Math.min(h,raw.has(278)?raw.numbers(278,1)[0]:h);
        }
        require(blockWidth>0 && blockWidth<=65535 && blockHeight>0 && blockHeight<=65535,BAD);
        across=(w+blockWidth-1)/blockWidth;
        int down=(h+blockHeight-1)/blockHeight;
        require((long)across*down<=MAX_BLOCKS,"文件分块过多");
        offsets=raw.numbers(tiled?324:273,MAX_BLOCKS);
        lengths=raw.numbers(tiled?325:279,MAX_BLOCKS);
        require(offsets.length==across*down && lengths.length==offsets.length,BAD);
        for (int i=0;i<offsets.length;i++) {
            int rows=tiled?blockHeight:Math.min(blockHeight,h-i*blockHeight);
            require(offsets[i]>=8 && lengths[i]>0 && offsets[i]<=size-lengths[i],BAD);
            if (jpeg) require(lengths[i]<=MAX_SEGMENT && (long)blockWidth*rows<=MAX_PIXELS,
                    "单个压缩块过大，无法安全读取");
            else require(lengths[i]==(long)rows*((channels*bits*blockWidth+7)/8), "像素行长度不匹配");
        }
        Domain domain=mosaic?Domain.BAYER:linear?(main.developed()?Domain.LINEAR:Domain.CAMERA):Domain.FILE;
        // DNG CFA and black repeat origins are relative to ActiveArea, not DefaultCrop.
        int phase=(int)((active[0]&1)*2+(active[1]&1));
        geometry=new Geometry(w,h,new Box(l,t,l+dim[0],t+dim[1]),raw.scalar(274,main.scalar(274,1)),
                bits,domain,jpeg && !tiled && blockHeight==64?64:TILE,mosaic?raw.bayer(phase):null);
        if (mosaic) {
            int[] repeat=raw.pair(50713,1,1);
            require(repeat[0]==repeat[1] && (repeat[0]==1 || repeat[0]==2),BAD);
            double[] black=raw.levels(50714,repeat[0]*repeat[1],0);
            double white=raw.levels(50717,1,65535)[0];
            curve=new byte[4][65536];
            for (int i=0;i<4;i++) {
                double lo=black[(i^phase)%black.length];
                require(lo<white && white<=65535,BAD);
                for (int k=0;k<=65535;k++)
                    curve[i][k]=(byte)Math.round(255*Math.sqrt(Math.max(0,Math.min(1,(k-lo)/(white-lo)))));
            }
            return;
        }
        curve=new byte[3][1<<bits];
        int max=(1<<bits)-1;
        double[] black=raw.levels(50714,3,0),white=raw.levels(50717,3,max);
        double[] neutral=main.levels(50728,3,1);
        for (int c=0;c<3;c++) {
            double lo=black[c%black.length],hi=white[c%white.length],balance=neutral[c%neutral.length];
            require(lo<hi && balance>0,BAD);
            for (int k=0;k<=max;k++) {
                double v=Math.max(0,Math.min(1,(k-lo)/(hi-lo)/balance));
                if (linear) v=v<=.0031308?12.92*v:1.055*Math.pow(v,1/2.4)-.055;
                curve[c][k]=(byte)Math.round(255*v);
            }
        }
    }

    int display(short[] rgb,int p,int x,int y) {
        if (channels==1) {
            int gray=curve[(y&1)*2+(x&1)][rgb[p]&65535]&255;
            return 0xff000000 | gray*0x010101;
        }
        return 0xff000000 | (curve[0][rgb[p]&65535]&255)<<16 |
                (curve[1][rgb[p+1]&65535]&255)<<8 | (curve[2][rgb[p+2]&65535]&255);
    }

    /** A cancellation returns no partial data. A band may span several storage tiles. */
    short[] region(Box box,Cancel cancel) throws IOException {
        require(box.r<=geometry.w && box.b<=geometry.h && box.width()<=2048 && box.height()<=TILE,BAD);
        short[] result=new short[box.width()*box.height()*channels];
        int work=0;
        for (int y=box.t/blockHeight*blockHeight;y<box.b;y+=blockHeight)
            for (int x=box.l/blockWidth*blockWidth;x<box.r;x+=blockWidth) {
                if (cancel.cancelled()) return null;
                int i=y/blockHeight*across+x/blockWidth;
                if (jpeg) {
                    int rows=tiled?blockHeight:Math.min(blockHeight,geometry.h-y);
                    work+=blockWidth*rows;
                    require(work<=12*1024*1024,"此区域需要解码的像素过多");
                    ByteBuffer segment=read(offsets[i],(int)lengths[i],cancel);
                    if (segment==null) return null;
                    new RegionJpeg(segment.array()).decode(x,y,blockWidth,rows,box,result,cancel);
                } else {
                    int begin=Math.max(x,box.l),end=Math.min(x+blockWidth,box.r);
                    int bits=geometry.bits,first=(begin-x)*bits*channels,last=(end-x)*bits*channels;
                    int stride=(blockWidth*bits*channels+7)/8;
                    ByteBuffer buf=ByteBuffer.allocate((last+7)/8-first/8).order(order);
                    for (int j=Math.max(box.t,y);j<Math.min(box.b,y+blockHeight);j++) {
                        if (cancel.cancelled()) return null;
                        long at=offsets[i]+(long)(j-y)*stride+first/8;
                        buf.clear();
                        while (buf.hasRemaining()) require(file.read(buf,at+buf.position())>0,BAD);
                        buf.flip();
                        int p=channels*((j-box.t)*box.width()+begin-box.l);
                        unpack(buf,first&7,bits,result,p,(end-begin)*channels);
                    }
                }
            }
        return cancel.cancelled()?null:result;
    }

    static void unpack(ByteBuffer buf,int skip,int bits,short[] dest,int pos,int count) {
        if (bits==16) {
            buf.asShortBuffer().get(dest,pos,count);
            return;
        }
        int acc=0,available=-skip;
        for (int i=0;i<count;i++) {
            while (available<bits) {acc=(acc<<8)|(buf.get()&255);available+=8;}
            available-=bits;
            dest[pos+i]=(short)((acc>>>available)&((1<<bits)-1));
        }
    }
}
