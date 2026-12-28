package com.prismraw.camera;

import java.io.*;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.Arrays;
import java.util.zip.CRC32;
import java.util.zip.DeflaterOutputStream;
import static com.prismraw.camera.JtlColor.*;

public final class JtlColorTest {
    private static byte[] ascii(String s) { return s.getBytes(StandardCharsets.US_ASCII); }
    private static byte[] join(byte[]... parts) throws IOException {
        ByteArrayOutputStream out=new ByteArrayOutputStream();
        for (byte[] p:parts) out.write(p);
        return out.toByteArray();
    }
    private static byte[] ints(int... v) {
        ByteBuffer b=ByteBuffer.allocate(4*v.length);
        for (int n:v) b.putInt(n);
        return b.array();
    }
    private static byte[] bytes(int... v) {
        byte[] a=new byte[v.length];
        for (int i=0;i<a.length;i++) a[i]=(byte)v[i];
        return a;
    }
    private static JtlColor read(byte[] data) throws IOException {
        File f=File.createTempFile("jtl-color-",".bin");
        try {
            Files.write(f.toPath(),data);
            return JtlMetadata.read(f);
        } finally { Files.delete(f.toPath()); }
    }
    private static void expect(byte[] data,Space space,Transfer trc,int depth) throws IOException {
        JtlColor c=read(data);
        assert c.space==space && c.transfer==trc && c.bits==depth : c.space+" "+c.transfer+" "+c.bits+" "+c.warning;
    }
    private static void rejected(byte[] data) throws IOException {
        JtlColor c=read(data);
        assert c.space==Space.SRGB && !c.warning.isEmpty() && c.warning.contains("sRGB");
    }

    private static byte[] chunk(String tag,byte[] data) throws IOException {
        byte[] body=join(ascii(tag),data);
        CRC32 crc=new CRC32();crc.update(body);
        return join(ints(data.length),body,ints((int)crc.getValue()));
    }
    private static byte[] png(byte[]... chunks) throws IOException {
        return join(ints(0x89504e47,0x0d0a1a0a),chunk("IHDR",join(ints(1,1),bytes(16,2,0,0,0))),
                join(chunks),chunk("IDAT",bytes()));
    }
    private static byte[] iccp(byte[] icc) throws IOException {
        ByteArrayOutputStream out=new ByteArrayOutputStream();
        try (DeflaterOutputStream zip=new DeflaterOutputStream(out)) { zip.write(icc); }
        return chunk("iCCP",join(ascii("profile\0\0"),out.toByteArray()));
    }
    // Fixed reference colorants, independent of the implementation's D65 -> D50 conversion.
    private static byte[] adobe() {
        ByteBuffer b=ByteBuffer.allocate(280);
        b.putInt(280).putInt(0).putInt(0x02100000).put(ascii("mntrRGB XYZ "));
        b.position(36);b.put(ascii("acsp"));
        b.position(128);b.putInt(6);
        double[][] cols={{.60976,.31112,.01948},{.20524,.62566,.06089},{.14922,.06322,.74484}};
        for (int i=0;i<3;i++) {
            String ch="rgb".substring(i,i+1);
            b.position(132+i*24);
            b.put(ascii(ch+"XYZ")).putInt(204+20*i).putInt(20);
            b.put(ascii(ch+"TRC")).putInt(264).putInt(14);
            b.position(204+20*i);b.put(ascii("XYZ ")).putInt(0);
            for (double x:cols[i]) b.putInt((int)Math.round(x*65536));
        }
        b.position(264);b.put(ascii("curv")).putInt(0).putInt(1).putShort((short)563);
        return b.array();
    }
    private static byte[] marker(int type,byte[] data) throws IOException {
        int n=data.length+2;
        return join(bytes(255,type,n>>8,n),data);
    }
    private static byte[] jpeg(byte[]... markers) throws IOException {
        return join(bytes(255,216),join(markers),marker(192,bytes(8,0,1,0,1,3)),bytes(255,218));
    }
    private static byte[] box(String name,byte[] data) throws IOException {
        return join(ints(data.length+8),ascii(name),data);
    }
    private static byte[] nclx(int p,int t) throws IOException {
        return box("colr",join(ascii("nclx"),bytes(0,p,0,t,0,9,128)));
    }
    private static byte[] heif(byte[] colr,String brand) throws IOException {
        byte[] props=box("ipco",join(nclx(1,13),colr,box("pixi",bytes(0,0,0,0,3,10,10,10))));
        byte[] map=box("ipma",join(ints(0,2),bytes(0,1,1,1,0,2,2,130,3)));
        return join(box("ftyp",ascii(brand)),box("meta",join(ints(0),box("pitm",bytes(0,0,0,0,0,2)),
                box("iprp",join(props,map)))));
    }

    public static void main(String[] args) throws Exception {
        if (args.length>0) { // Host worker tests use the exact same plan as JtlRaster.
            for (String name:args) {
                JtlColor c=JtlMetadata.read(new File(name));
                System.out.write((c.plan(c.transfer,c.bits,"file",0,0,0)+"\n").getBytes(StandardCharsets.UTF_8));
            }
            return;
        }
        byte[] icc=adobe(), profile=iccp(icc);
        expect(png(chunk("sRGB",bytes(0))),Space.SRGB,Transfer.SRGB,16);
        expect(png(profile),Space.ADOBE,Transfer.GAMMA22,16);
        expect(png(profile,chunk("cICP",bytes(12,13,0,1))),Space.P3,Transfer.SRGB,16);
        expect(png(chunk("gAMA",ints(100000)),chunk("cHRM",ints(31270,32900,68000,32000,26500,69000,15000,6000))),
                Space.P3,Transfer.LINEAR,16);
        expect(png(chunk("gAMA",ints(45455))),Space.SRGB,Transfer.GAMMA22,16);
        expect(png(chunk("cICP",bytes(9,14,0,1))),Space.BT2020,Transfer.BT2020,16);
        byte[] first=marker(226,join(ascii("ICC_PROFILE\0"),bytes(1,2),Arrays.copyOfRange(icc,0,100)));
        byte[] last=marker(226,join(ascii("ICC_PROFILE\0"),bytes(2,2),Arrays.copyOfRange(icc,100,280)));
        expect(jpeg(last,first),Space.ADOBE,Transfer.GAMMA22,8);
        byte[] exif=join(ascii("Exif\0\0II"),bytes(42,0,8,0,0,0,1,0,105,135,4,0,1,0,0,0,26,0,0,0,0,0,0,0,
                2,0,1,160,3,0,1,0,0,0,255,255,0,0,5,160,4,0,1,0,0,0,56,0,0,0,0,0,0,0,
                1,0,1,0,2,0,4,0,0,0),ascii("R03\0"),ints(0));
        expect(jpeg(marker(225,exif)),Space.ADOBE,Transfer.GAMMA22,8);
        exif[42]=1;exif[43]=0;
        assert read(jpeg(marker(225,exif))).warning.isEmpty();
        expect(jpeg(marker(225,exif),first,last),Space.ADOBE,Transfer.GAMMA22,8);
        rejected(jpeg(marker(238,join(ascii("Adobe"),bytes(0,100,0,0,0,0,1)))));
        rejected(jpeg(first,first));rejected(jpeg(last));
        expect(join(ascii("RIFF"),bytes(36,1,0,0),ascii("WEBPICCP"),bytes(24,1,0,0),icc),Space.ADOBE,Transfer.GAMMA22,8);
        expect(heif(nclx(9,16),"avif"),Space.BT2020,Transfer.PQ,10);
        expect(heif(nclx(9,18),"heic"),Space.BT2020,Transfer.HLG,10);
        expect(heif(box("colr",join(ascii("prof"),icc)),"heic"),Space.ADOBE,Transfer.GAMMA22,10);
        JtlColor hdr=read(heif(nclx(9,16),"avif"));
        assert hdr.hdr() && hdr.plan(hdr.transfer,10,"file",0,0,0).contains("SDR");
        String reduced=read(png(profile)).plan(Transfer.GAMMA22,8,"rgba8",1,1,4);
        assert reduced.contains("系统解码为 8 位") && reduced.contains("DNG 转为 sRGB");
        rejected(png());rejected(png(chunk("cICP",bytes(12,13,1,0))));
        rejected(png(chunk("cICP",bytes(2,99,0,1))));
        byte[] unknown=icc.clone();ByteBuffer.wrap(unknown).putShort(276,(short)768);
        rejected(png(iccp(unknown)));
        ByteBuffer.wrap(icc).putInt(136,Integer.MAX_VALUE);
        rejected(png(iccp(icc)));
        rejected(png(iccp(new byte[JtlIcc.MAX+1])));
        byte[] broken=png(profile);broken[40]^=1;rejected(broken);
        rejected(join(ints(0x89504e47,0x0d0a1a0a,-1),ascii("IHDR")));
        rejected(join(box("ftyp",ascii("heic")),ints(1),ascii("meta"),ints(-1,-1)));
        for (byte[] sample:new byte[][]{png(profile),heif(nclx(12,13),"avif"),jpeg(first,last)})
            for (int i=0;i<sample.length;i+=13) rejected(Arrays.copyOf(sample,i));
        assert Space.P3.clips(1,0,0) && !Space.SRGB.clips(1,0,0);
        double[] rgb=Space.P3.linearSrgb(1,0,0);
        assert Math.abs(rgb[0]-1.22494)<1e-5 && rgb[1]<0 && rgb[2]<0;
        double[] m=Space.P3.toSrgb;
        double[][] inverse=ColorMath.inverse(new double[][]{{m[0],m[1],m[2]},{m[3],m[4],m[5]},{m[6],m[7],m[8]}});
        double[] wide=ColorMath.multiply(inverse,rgb);
        double[] clipped=ColorMath.multiply(inverse,new double[]{1,0,0});
        assert Math.abs(wide[0]-1)<1e-8 && Math.abs(wide[1])+Math.abs(wide[2])<1e-8;
        assert clipped[0]<.83 && clipped[1]>.03 && clipped[2]>.01;
        for (Space s:Space.values()) for (double v:s.linearSrgb(1,1,1)) assert Math.abs(v-1)<1e-6;
        assert Math.abs(Transfer.SRGB.linear(.5)-.21404114)<1e-7;
        System.out.println("JtlColorTest OK");
    }
}
