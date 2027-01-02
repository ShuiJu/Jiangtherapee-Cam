package com.prismraw.camera;

import java.io.*;

/** Rewrite metadata before the first scan. The compressed scan stream is opaque. */
public final class JpegProfile {
    private static final byte[] ICC={'I','C','C','_','P','R','O','F','I','L','E',0};
    private static final byte[] EXIF={'E','x','i','f',0,0};

    private static boolean startsWith(byte[] data,byte[] prefix) {
        if (data.length<prefix.length) return false;
        for (int i=0;i<prefix.length;i++) if (data[i]!=prefix[i]) return false;
        return true;
    }

    private static byte[] payload(DataInputStream in) throws IOException {
        int size=in.readUnsignedShort();
        if (size<2) throw new IOException("Invalid JPEG segment length");
        byte[] data=new byte[size-2];
        in.readFully(data);
        return data;
    }

    // Retain the real frame dimensions for ExifInterface, without copying entropy-coded data.
    static void header(File jpeg,File stub) throws IOException {
        try (InputStream in=new BufferedInputStream(new FileInputStream(jpeg));
             OutputStream out=new BufferedOutputStream(new FileOutputStream(stub))) {
            copy(in,out,null,null,null,0);
        }
    }

    static byte[] readExif(File stub) throws IOException {
        try (DataInputStream in=new DataInputStream(new BufferedInputStream(new FileInputStream(stub)))) {
            if (in.readInt()!=0xffd8ffe1) throw new IOException("Expected EXIF after SOI");
            byte[] data=payload(in);
            if (data.length<14 || !startsWith(data,EXIF)) throw new IOException("Invalid EXIF APP1");
            return data;
        }
    }

    public static void replace(InputStream source,OutputStream out,byte[] icc) throws IOException {
        publish(source,out,icc,null);
    }

    static void publish(InputStream source,OutputStream out,byte[] icc,byte[] exif) throws IOException {
        publish(source,out,icc,exif,null,0);
    }

    static void publish(InputStream source,OutputStream out,byte[] icc,byte[] exif,UltraHdr hdr,long size) throws IOException {
        if (icc==null || icc.length<128 || icc.length>65000) throw new IOException("ICC length outside supported range");
        if (exif!=null && (exif.length>65533 || !startsWith(exif,EXIF))) throw new IOException("Invalid EXIF APP1");
        BufferedOutputStream buffered=new BufferedOutputStream(out,32768);
        copy(source,buffered,icc,exif,hdr,size);
        buffered.flush();
    }

    private static void copy(InputStream source,OutputStream target,byte[] icc,byte[] exif,UltraHdr hdr,long size) throws IOException {
        DataInputStream in=new DataInputStream(source);
        // Only stage the rewritten header. Replaced APP segments may change either MP size.
        ByteArrayOutputStream header=hdr==null?null:new ByteArrayOutputStream();
        DataOutputStream out=new DataOutputStream(header==null?target:header);
        int consumed=2,insert=0;
        if (in.readUnsignedShort()!=0xffd8) throw new IOException("Invalid JPEG SOI");
        out.writeShort(0xffd8);
        boolean written=false;
        while (true) {
            if (in.readUnsignedByte()!=255) throw new IOException("Invalid JPEG marker");
            int marker;
            consumed++;
            do { marker=in.readUnsignedByte(); consumed++; } while (marker==255);
            if (marker==0 || marker==216 || marker==217 || marker>=208 && marker<=215)
                throw new IOException("Unexpected JPEG marker");
            byte[] data=payload(in);
            consumed+=2+data.length;
            if (icc!=null && marker==226 && data.length>=14 && startsWith(data,ICC)) continue;
            if (exif!=null && marker==225 && startsWith(data,EXIF)) continue;
            // Keep JFIF APP0 immediately after SOI. Leave unrelated APP1/APP2 segments intact.
            if (icc!=null && !written && marker!=224) {
                if (exif!=null) {
                    out.writeShort(0xffe1);
                    out.writeShort(exif.length+2);
                    out.write(exif);
                }
                out.writeShort(0xffe2);
                out.writeShort(icc.length+16);
                out.write(ICC);
                out.writeShort(0x0101);
                out.write(icc);
                insert=out.size();
                written=true;
            }
            out.writeShort(0xff00|marker);
            out.writeShort(data.length+2);
            out.write(data);
            if (marker==218) {
                if (icc==null) {
                    out.writeShort(0xffd9);
                } else {
                    if (hdr!=null) {
                        if (size<consumed+2 || size>Integer.MAX_VALUE) throw new IOException("Invalid primary size");
                        byte[] head=header.toByteArray();
                        out=new DataOutputStream(target);
                        out.write(head,0,insert);
                        hdr.writeIndex(out,size-consumed+head.length,insert);
                        out.write(head,insert,head.length-insert);
                    }
                    byte[] buffer=new byte[128*1024];
                    int n;
                    while ((n=in.read(buffer))!=-1) {
                        out.write(buffer,0,n);
                        consumed+=n;
                    }
                    if (hdr!=null) {
                        if (consumed!=size) throw new IOException("Primary size changed");
                        hdr.append(out);
                    }
                }
                return;
            }
        }
    }
}
