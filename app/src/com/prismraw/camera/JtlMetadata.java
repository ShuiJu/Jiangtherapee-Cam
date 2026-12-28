package com.prismraw.camera;

import java.io.*;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.zip.CRC32;
import java.util.zip.InflaterInputStream;
import static com.prismraw.camera.JtlColor.*;

/** Seek across payloads, charge every metadata read, never allocate from an unchecked length. */
final class JtlMetadata {
    private final RandomAccessFile file;
    private final long length;
    private int budget=2*1024*1024, records=1024, bits;
    private JtlMetadata(RandomAccessFile f) throws IOException { file=f; length=f.length(); }

    static JtlColor read(File path) throws IOException {
        try (RandomAccessFile f=new RandomAccessFile(path,"r")) {
            JtlMetadata m=new JtlMetadata(f);
            try {
                ByteBuffer h=m.block(0,12);
                if (h.getLong(0)==0x89504e470d0a1a0aL) return m.png();
                if ((h.getShort(0)&65535)==0xffd8) return m.jpeg();
                if (text(h,0,4).equals("RIFF") && text(h,8,4).equals("WEBP")) return m.webp(h);
                if (text(h,4,4).equals("ftyp")) return m.heif();
            } catch (IllegalArgumentException | IndexOutOfBoundsException | EOFException |
                     java.util.zip.ZipException | java.nio.BufferUnderflowException invalid) {
                return fallback(m.bits,"色彩信息异常或不受支持");
            }
            return fallback(m.bits,"无法识别色彩信息");
        }
    }

    private static void check(boolean ok) { if (!ok) throw new IllegalArgumentException("metadata"); }
    private ByteBuffer block(long at,long n) throws IOException {
        check(at>=0 && n>=0 && n<=budget && at<=length-n && --records>=0);
        budget-=(int)n;
        byte[] data=new byte[(int)n];
        file.seek(at);
        file.readFully(data);
        return ByteBuffer.wrap(data);
    }
    private static String text(ByteBuffer b,int at,int n) {
        return new String(b.array(),b.arrayOffset()+at,n,StandardCharsets.US_ASCII);
    }
    private static int u8(ByteBuffer b,int at) { return b.get(at)&255; }
    private static int u16(ByteBuffer b,int at) { return b.getShort(at)&65535; }
    private static long u32(ByteBuffer b,int at) { return b.getInt(at)&0xffffffffL; }
    private JtlColor unspecified() { return fallback(bits,"未标明色彩空间"); }
    private JtlColor srgb() { return new JtlColor(Space.SRGB,Transfer.SRGB,bits,""); }

    static JtlColor cicp(int p,int t,int bits) {
        Space s=p==1?Space.SRGB:p==12?Space.P3:p==9?Space.BT2020:null;
        Transfer f;
        switch (t) {
            case 1: case 6: f=Transfer.BT709; break;
            case 4: f=Transfer.GAMMA22; break;
            case 8: f=Transfer.LINEAR; break;
            case 13: f=Transfer.SRGB; break;
            case 14: case 15: f=Transfer.BT2020; break;
            case 16: f=Transfer.PQ; break;
            case 18: f=Transfer.HLG; break;
            default: throw new IllegalArgumentException("transfer");
        }
        check(s!=null);
        return new JtlColor(s,f,bits,"");
    }

    private JtlColor png() throws IOException {
        Map<String,ByteBuffer> chunks=new HashMap<>();
        long at=8;
        for (;;) {
            ByteBuffer head=block(at,8);
            long n=u32(head,0);
            String type=text(head,4,4);
            check(n<=length-at-12 && (at!=8 || type.equals("IHDR")));
            if (type.equals("IDAT")) break;
            switch (type) {
                case "IHDR": case "sRGB": case "iCCP": case "cICP": case "gAMA": case "cHRM":
                    check(n<=(type.equals("iCCP")?JtlIcc.MAX:32));
                    ByteBuffer b=block(at+8,n);
                    CRC32 crc=new CRC32();
                    crc.update(head.array(),4,4);
                    crc.update(b.array());
                    check(crc.getValue()==u32(block(at+8+n,4),0) && chunks.put(type,b)==null);
                    if (type.equals("IHDR")) {
                        check(n==13);
                        bits=u8(b,8);
                        check(bits==1 || bits==2 || bits==4 || bits==8 || bits==16);
                    }
                    break;
                case "IEND": throw new EOFException();
                default: break;
            }
            at+=12+n;
        }
        ByteBuffer c=chunks.get("cICP");
        if (c!=null) {
            check(c.limit()==4 && c.get(2)==0 && c.get(3)==1);
            return cicp(u8(c,0),u8(c,1),bits);
        }
        if (chunks.containsKey("iCCP")) {
            byte[] data=chunks.get("iCCP").array();
            int i=0;
            while (i<data.length && data[i]!=0) i++;
            check(i>=1 && i<=79 && i+2<data.length && data[i+1]==0);
            try (InflaterInputStream in=new InflaterInputStream(new ByteArrayInputStream(data,i+2,data.length-i-2))) {
                ByteArrayOutputStream out=new ByteArrayOutputStream();
                byte[] buf=new byte[8192];
                for (int n;(n=in.read(buf))!=-1;) {
                    check(out.size()+n<=JtlIcc.MAX);
                    out.write(buf,0,n);
                }
                return JtlIcc.read(out.toByteArray(),bits);
            }
        }
        if (chunks.containsKey("sRGB")) {
            ByteBuffer s=chunks.get("sRGB");
            check(s.limit()==1 && u8(s,0)<=3);
            return srgb();
        }
        ByteBuffer gamma=chunks.get("gAMA"), xy=chunks.get("cHRM");
        if (gamma==null && xy==null) return unspecified();
        Space space=null;
        if (xy!=null) {
            check(xy.limit()==32 && near(xy,0,.3127) && near(xy,4,.329));
            for (Space s:Space.values()) {
                boolean match=true;
                for (int i=0;i<6;i++) match &= near(xy,8+i*4,s.xy[i]);
                if (match) space=s;
            }
            check(space!=null);
        }
        if (gamma==null) return new JtlColor(space,Transfer.SRGB,bits,"未标明曲线，按 sRGB 曲线处理");
        check(gamma.limit()==4);
        Transfer f=near(gamma,0,1)?Transfer.LINEAR:near(gamma,0,1/2.2)?Transfer.GAMMA22:null;
        check(f!=null);
        return new JtlColor(space==null?Space.SRGB:space,f,bits,space==null?"未标明色域，按 sRGB 色域处理":"");
    }
    private static boolean near(ByteBuffer b,int at,double value) {
        return Math.abs(b.getInt(at)/100000.-value)<.0006;
    }

    private JtlColor jpeg() throws IOException {
        long at=2;
        int parts=0,total=0,adobe=-1,channels=0;
        byte[][] icc=new byte[256][];
        ByteBuffer exif=null;
        while (true) {
            ByteBuffer head=block(at,2);
            check(u8(head,0)==255);
            int marker=u8(head,1);
            if (marker==255) { at++; continue; }
            if (marker==218 || marker==217) break;
            at+=2;
            int n=u16(block(at,2),0)-2;
            at+=2;
            check(n>=0 && n<=length-at);
            if (marker==226 && n>=12) {
                ByteBuffer b=block(at,n);
                if (text(b,0,12).equals("ICC_PROFILE\0")) {
                    int id=u8(b,12),count=u8(b,13);
                    total+=n-14;
                    check(id>0 && id<=count && (parts==0 || parts==count) && icc[id]==null && total<=JtlIcc.MAX);
                    parts=count;
                    icc[id]=Arrays.copyOfRange(b.array(),14,n);
                }
            } else if (marker==225 && n>=6) {
                ByteBuffer b=block(at,n);
                if (text(b,0,6).equals("Exif\0\0")) { b.position(6); exif=b.slice(); }
            } else if (marker==238 && n>=12) {
                ByteBuffer b=block(at,12);
                if (text(b,0,5).equals("Adobe")) adobe=u8(b,11);
            } else if (marker>=192 && marker<=207 && marker!=196 && marker!=200 && marker!=204) {
                check(n>=6);
                ByteBuffer b=block(at,6);
                bits=u8(b,0);
                channels=u8(b,5);
            }
            at+=n;
        }
        if (adobe>=2 || channels==4) return fallback(bits,"CMYK 已转为 RGB");
        if (bits>8) return fallback(bits,"不支持高位深 JPEG");
        if (parts>0) {
            ByteArrayOutputStream profile=new ByteArrayOutputStream(total);
            for (int i=1;i<=parts;i++) { check(icc[i]!=null); profile.write(icc[i]); }
            return JtlIcc.read(profile.toByteArray(),bits);
        }
        if (exif!=null) {
            int endian=u16(exif,0);
            check(endian==0x4949 || endian==0x4d4d);
            if (endian==0x4949) exif.order(ByteOrder.LITTLE_ENDIAN);
            check(u16(exif,2)==42);
            int root=exif.getInt(4), sub=entry(exif,root,34665,4);
            if (sub<0) sub=root;
            int color=entry(exif,sub,40961,3), interop=entry(exif,sub,40965,4);
            String index=interop<0?"":text(exif,entry(exif,interop,1,2),3);
            if (color==2 || (color!=1 && index.equals("R03")))
                return new JtlColor(Space.ADOBE,Transfer.GAMMA22,bits,"");
            if (color==1 || index.equals("R98")) return srgb();
        }
        return unspecified(); // APP14 transform 0/1 describes coding, not Adobe RGB.
    }

    private static int entry(ByteBuffer b,int at,int key,int type) {
        check(at>=8 && at<=b.limit()-2);
        int count=u16(b,at);
        check(count<=512 && at+2+count*12<=b.limit());
        for (int i=0;i<count;i++) {
            int off=at+2+12*i;
            if (u16(b,off)==key) {
                check(u16(b,off+2)==type && b.getInt(off+4)==(type==2?4:1));
                if (type==2) return off+8;
                if (type==3) return u16(b,off+8);
                int ptr=b.getInt(off+8);
                check(ptr>=8);
                return ptr;
            }
        }
        return -1;
    }

    private JtlColor webp(ByteBuffer h) throws IOException {
        bits=8;
        long end=u32(h.order(ByteOrder.LITTLE_ENDIAN),4)+8;
        check(end>=12 && end<=length);
        for (long at=12;at<end;) {
            ByteBuffer b=block(at,8).order(ByteOrder.LITTLE_ENDIAN);
            long n=u32(b,4);
            check(n+(n&1)<=end-at-8);
            if (text(b,0,4).equals("ICCP")) {
                check(n<=JtlIcc.MAX);
                return JtlIcc.read(block(at+8,n).array(),bits);
            }
            at+=8+n+(n&1);
        }
        return unspecified();
    }

    private static final class Box {
        final String type;
        final long start,end;
        Box(String type,long start,long end) { this.type=type; this.start=start; this.end=end; }
    }

    private List<Box> boxes(long at,long end) throws IOException {
        List<Box> result=new ArrayList<>();
        check(at<=end);
        while (at<end) {
            check(end-at>=8);
            ByteBuffer b=block(at,8);
            long size=u32(b,0),header=8;
            if (size==1) { size=block(at+8,8).getLong(); header=16; }
            else if (size==0) size=end-at;
            check(size>=header && size<=end-at);
            result.add(new Box(text(b,4,4),at+header,at+size));
            at+=size;
        }
        return result;
    }

    private JtlColor heif() throws IOException {
        List<Box> properties=new ArrayList<>(), maps=new ArrayList<>();
        long primary=-1;
        for (Box meta:boxes(0,length)) if (meta.type.equals("meta")) {
            for (Box b:boxes(meta.start+4,meta.end)) {
                if (b.type.equals("pitm")) {
                    ByteBuffer id=block(b.start,b.end-b.start);
                    primary=id.get(0)==0?u16(id,4):u32(id,4);
                } else if (b.type.equals("iprp")) {
                    for (Box p:boxes(b.start,b.end)) {
                        if (p.type.equals("ipco")) {
                            check(properties.isEmpty());
                            properties=boxes(p.start,p.end);
                        } else if (p.type.equals("ipma")) maps.add(p);
                    }
                }
            }
        }
        Set<Integer> use=new HashSet<>();
        for (Box m:maps) {
            check(primary>=0 && m.end-m.start<=128*1024);
            ByteBuffer b=block(m.start,m.end-m.start);
            int flags=b.getInt(),entries=b.getInt();
            check(entries>=0 && entries<=4096);
            for (int i=0;i<entries;i++) {
                long id=(flags>>>24)==0?(b.getShort()&65535):(b.getInt()&0xffffffffL);
                int n=b.get()&255;
                for (int j=0;j<n;j++) {
                    int index=(flags&1)==0?(b.get()&127):(b.getShort()&32767);
                    check(index<=properties.size());
                    if (id==primary) use.add(index);
                }
            }
        }
        Box icc=null, nclx=null;
        for (int i=0;i<properties.size();i++) {
            if (!maps.isEmpty() && !use.contains(i+1)) continue;
            Box b=properties.get(i);
            if (b.type.equals("pixi")) {
                check(b.end-b.start>=6 && b.end-b.start<=9);
                ByteBuffer pix=block(b.start,b.end-b.start);
                check(pix.limit()==5+u8(pix,4));
                for (int k=5;k<pix.limit();k++) bits=Math.max(bits,u8(pix,k));
            } else if (b.type.equals("colr")) {
                check(b.end-b.start>=4);
                String type=text(block(b.start,4),0,4);
                if (type.equals("prof") || type.equals("rICC")) { check(icc==null); icc=b; }
                else if (type.equals("nclx")) { check(nclx==null); nclx=b; }
            }
        }
        if (icc!=null) {
            check(icc.end-icc.start-4<=JtlIcc.MAX);
            return JtlIcc.read(block(icc.start+4,icc.end-icc.start-4).array(),bits);
        }
        if (nclx!=null) {
            check(nclx.end-nclx.start==11);
            ByteBuffer c=block(nclx.start+4,7);
            return cicp(u16(c,0),u16(c,2),bits); // YUV matrix and range belong to the platform codec.
        }
        return unspecified();
    }
}
