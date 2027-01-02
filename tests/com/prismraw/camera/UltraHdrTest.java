package com.prismraw.camera;

import java.awt.image.BufferedImage;
import java.io.*;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.file.*;
import java.util.Arrays;
import javax.imageio.ImageIO;
import static java.nio.charset.StandardCharsets.US_ASCII;

public final class UltraHdrTest {
    private static byte[] jpeg(BufferedImage image) throws IOException {
        ByteArrayOutputStream out=new ByteArrayOutputStream();
        assert ImageIO.write(image,"jpeg",out);
        return out.toByteArray();
    }

    private static byte[] publish(byte[] base,UltraHdr hdr) throws IOException {
        ByteArrayOutputStream out=new ByteArrayOutputStream();
        JpegProfile.publish(new ByteArrayInputStream(base),out,new byte[588],
                new byte[]{'E','x','i','f',0,0,1,2},hdr,base.length);
        return out.toByteArray();
    }

    private static void container() throws Exception {
        byte[] base=jpeg(new BufferedImage(64,32,BufferedImage.TYPE_INT_RGB));
        byte[] gray=jpeg(new BufferedImage(16,8,BufferedImage.TYPE_BYTE_GRAY));
        byte[] sdr=publish(base,null);
        byte[] file=publish(sdr,new UltraHdr(gray,-2,6)); // replaces the old EXIF and ICC
        String bytes=new String(file,"ISO-8859-1");
        int tiff=bytes.indexOf("MPF\0")+4;
        ByteBuffer data=ByteBuffer.wrap(file);
        assert data.getInt(tiff)==0x4d4d002a && data.getInt(tiff+4)==8;
        assert data.getShort(tiff+8)==3 && data.getInt(tiff+30)==2 && data.getInt(tiff+42)==50;
        int split=data.getInt(tiff+54),n=data.getInt(tiff+70);
        assert data.getInt(tiff+58)==0 && data.getInt(tiff+74)+tiff==split;
        assert split+n==file.length && data.getInt(split-2)==0xffd9ffd8;
        assert bytes.contains("Item:Length=\""+n+"\"") && bytes.contains("hdrgm:GainMapMin=\"-2\"");
        assert bytes.contains("hdrgm:GainMapMax=\"6\"") && bytes.contains("hdrgm:HDRCapacityMax=\"6\"");
        String iso="urn:iso:std:iso:ts:21496:-1\0";
        int first=bytes.indexOf(iso)+iso.length(), second=bytes.lastIndexOf(iso)+iso.length();
        assert first<tiff && second>split && data.getInt(first)==0 && data.getInt(second)==0;
        assert data.get(second+4)==64;
        int at=second+5;
        for (int value:new int[]{0,1,6,1,-2,1,6,1,1,1,1,64,1,64}) {
            assert data.getInt(at)==value;
            at+=4;
        }
        assert ImageIO.read(new ByteArrayInputStream(file)).getWidth()==64;
        assert ImageIO.read(new ByteArrayInputStream(file,split,n)).getWidth()==16;
        for (float max:new float[]{.25f,.3125f,5.375f}) {
            byte[] fractional=publish(base,new UltraHdr(gray,0,max));
            String xml=new String(fractional,"ISO-8859-1");
            assert xml.contains("hdrgm:GainMapMin=\"0\"") && xml.contains("hdrgm:GainMapMax=\""+max+"\"");
            assert xml.contains("hdrgm:HDRCapacityMax=\""+max+"\"") && Math.pow(2,max)>1;
            int start=xml.lastIndexOf(iso)+iso.length()+5;
            ByteBuffer pairs=ByteBuffer.wrap(fractional);
            for (int i:new int[]{0,1,2,3}) {
                int pos=start+8*i;
                assert pairs.getInt(pos)/(double)pairs.getInt(pos+4)==(i%2==0?0:max);
            }
            int mp=xml.indexOf("MPF\0")+4;
            assert pairs.getInt(mp+54)+pairs.getInt(mp+70)==fractional.length;
        }
        for (float[] range:new float[][]{{0,0},{0,-1},{.5f,1},{-7,1},{0,10},
                {Float.NaN,1},{0,Float.NaN},{0,Float.POSITIVE_INFINITY}}) {
            try { new UltraHdr(gray,range[0],range[1]); throw new AssertionError(); }
            catch (IOException expected) { /* Invalid bounds must keep the SDR fallback. */ }
        }
        for (byte[] invalid:new byte[][]{null,new byte[0],Arrays.copyOf(gray,gray.length-1)}) {
            try { new UltraHdr(invalid,0,1); throw new AssertionError(); }
            catch (IOException expected) { /* CaptureGain falls back to the SDR path. */ }
        }
        assert Arrays.equals(sdr,publish(sdr,null));
        assert !new String(sdr,"ISO-8859-1").contains(iso);
    }

    private static void tag(ByteBuffer buf,int id,int type,int count,int value) {
        buf.putShort((short)id).putShort((short)type).putInt(count).putInt(value);
    }

    // A minimal uncompressed RGGB strip for the same reader used on Android.
    private static ByteBuffer bayer(int width,int height) {
        int bytes=width*height*2;
        ByteBuffer buf=ByteBuffer.allocate(256+bytes).order(ByteOrder.LITTLE_ENDIAN);
        buf.putInt(0x002a4949).putInt(8).putShort((short)13);
        tag(buf,256,4,1,width); tag(buf,257,4,1,height); tag(buf,258,3,1,16);
        tag(buf,259,3,1,1); tag(buf,262,3,1,32803); tag(buf,273,4,1,256);
        tag(buf,277,3,1,1); tag(buf,278,4,1,height); tag(buf,279,4,1,bytes);
        tag(buf,33421,3,2,0x00020002); tag(buf,33422,1,4,0x02010100);
        tag(buf,50714,3,1,64); tag(buf,50717,4,1,4160);
        buf.position(256);
        return buf;
    }

    private static final class Frame {
        final BufferedImage base,map;
        final float max;
        Frame(byte[] file,byte[] gain,float max) throws IOException {
            base=ImageIO.read(new ByteArrayInputStream(file));
            map=ImageIO.read(new ByteArrayInputStream(gain));
            this.max=max;
            assert map.getRaster().getNumBands()==1;
        }
        double stops(int i) { return max*map.getRaster().getSample(i*8+4,4,0)/255.; }
        double linear(int i) {
            double s=(base.getRGB(32*i+16,16)&255)/255.;
            return s<=.04045?s/12.92:Math.pow((s+.055)/1.055,2.4);
        }
        double hdr(int i) { return (linear(i)+1./64)*Math.pow(2,stops(i))-1./64; }
    }

    // Set JCAM_HDR_REPLAY to the executable built from tests/ultra_hdr.cpp.
    private static Frame render(String exe,Path dir,String spec,ByteBuffer raw,BufferedImage primary) throws Exception {
        Files.write(dir.resolve("spec"),spec.getBytes(US_ASCII));
        Files.write(dir.resolve("raw"),raw.array());
        byte[] base=jpeg(primary);
        Files.write(dir.resolve("base.jpg"),base);
        Process run=new ProcessBuilder(exe,"spec","raw","no-shading","base.jpg","gain.jpg")
                .directory(dir.toFile()).redirectError(ProcessBuilder.Redirect.INHERIT).start();
        String line;
        try (BufferedReader in=new BufferedReader(new InputStreamReader(run.getInputStream(),US_ASCII))) {
            line=in.readLine();
        }
        assert run.waitFor()==0;
        String[] range=line.split(" ");
        float min=Float.parseFloat(range[0]),max=Float.parseFloat(range[1]);
        assert min==0 && max>=.25 && max<=5.5;
        byte[] gain=Files.readAllBytes(dir.resolve("gain.jpg"));
        return new Frame(publish(base,new UltraHdr(gain,min,max)),gain,max);
    }

    private static int gray(double linear) {
        int code=(int)Math.round(255*(linear<=.0031308?12.92*linear:1.055*Math.pow(linear,1/2.4)-.055));
        return code*0x010101;
    }

    // Each level occupies a complete 8x8 gain JPEG block, independent of adjacent levels.
    private static void ramp(String exe,Path dir,int mode) throws Exception {
        boolean fusion=mode>=10,mono=mode==2 || mode==11;
        int w=257*32,h=32,scale=mode==12?2031:57343,black=mode==12?512:8192;
        double exposure=mode==12?1:mode==3?4:2;
        ByteBuffer raw=fusion?ByteBuffer.allocate(w*h*6).order(ByteOrder.LITTLE_ENDIAN):bayer(w,h);
        BufferedImage primary=new BufferedImage(w,h,BufferedImage.TYPE_INT_RGB);
        for (int y=0;y<h;y++) for (int x=0;x<w;x++) {
            double v=(x/32)/256.0*(mode==12?32:1);
            if (fusion) {
                // Display green is .25R + .5G + .25B, independent of this bias.
                double bias=mono?.5*Math.min(v,1-v):0;
                for (int c=0;c<3;c++) raw.putShort((short)Math.round(black+(v+(c==1?-bias:bias))*scale));
            } else {
                // A strong red/blue bias must have no effect on green monochrome.
                raw.putShort((short)Math.round(64+4096*(mono && (x&1)==(y&1)?1-v:v)));
            }
            double s=Math.min(1,v*exposure);
            if (mode==3) s*=s<.2?.05:.72;
            primary.setRGB(x,y,gray(s));
        }
        String spec=w+" "+h+" 0 "+black+" "+(fusion?scale:0)+" "+(mono?1:0)+" "+exposure+
                " 0 1 1 2 1 0 0 "+(mode==11?".25 .5 .25":"0 1 0")+" 0 0 1";
        Frame frame=render(exe,dir,spec,raw,primary);
        assert frame.max<=(mode==12?2:.5);
        double previous=-1;
        for (int i=0;i<=256;i++) {
            int rgb=frame.base.getRGB(32*i+16,16);
            if (mono) assert (rgb&0xffffff)==(rgb&255)*0x010101;
            if (frame.linear(i)<.05) assert frame.stops(i)==0;
            double actual=frame.hdr(i);
            double expected=i/256.*exposure*(mode==12?32:1);
            assert actual>=previous-1e-9 : mode+" inversion at "+i+" "+actual+" < "+previous;
            if (mode!=3 && expected<=1)
                assert Math.abs(actual-expected)<.05*expected+.001 : mode+" error at "+i;
            previous=actual;
        }
        assert frame.stops(256)>frame.stops(0) && frame.hdr(256)>frame.hdr(32);
    }

    // A small measured highlight, a secondary lamp, grades that crush the
    // shadows, and saturated colors. Each patch covers 1/256 of the frame.
    private static void scene(String exe,Path dir,boolean flat) throws Exception {
        int w=512,h=512,black=512,scale=1600;
        ByteBuffer raw=ByteBuffer.allocate(w*h*6).order(ByteOrder.LITTLE_ENDIAN);
        BufferedImage primary=new BufferedImage(w,h,BufferedImage.TYPE_INT_RGB);
        double[] levels={.25,.3,.45,.5,1.34,1,1.125,1.5,2,4,8,16,32,39};
        for (int y=0;y<h;y++) for (int x=0;x<w;x++) {
            int i=x/32;
            double v=.18;
            int color=gray(v);
            if (!flat && y<32 && i<levels.length) {
                v=levels[i];
                color=i==0?0:i==1?gray(.04):i==2?0x00ff00:i==3?0xffff00:
                        i==4?gray(.67):i==13?gray(.96):gray(1);
            }
            if (x==w/2 && y==h/2) v=40; // isolated hot pixel
            for (int c=0;c<3;c++) raw.putShort((short)Math.round(black+v*scale));
            primary.setRGB(x,y,color);
        }
        Frame frame=render(exe,dir,w+" "+h+" 0 "+black+" "+scale+
                " 0 1 0 1 1 2 1 0 0 0 1 0 0 0 1",raw,primary);
        if (flat) {
            assert frame.max==.25 && frame.stops(0)==0;
            return;
        }
        assert frame.max>=5.25 && frame.max<=5.5;
        for (int i=0;i<4;i++) assert frame.stops(i)==0;
        for (int i=4;i<levels.length;i++) {
            assert Math.abs(frame.hdr(i)/levels[i]-1)<.06 : "lamp error at "+i;
            if (i>5) assert frame.hdr(i)>frame.hdr(i-1) : "wedge inversion at "+i;
        }
        assert frame.hdr(13)>frame.hdr(4) && frame.hdr(4)>1;
    }

    public static void main(String[] args) throws Exception {
        container();
        String exe=System.getenv("JCAM_HDR_REPLAY");
        if (exe!=null) {
            Path dir=Files.createTempDirectory("jcam-gain");
            try {
                for (int mode:new int[]{0,2,3,10,11,12}) ramp(new File(exe).getAbsolutePath(),dir,mode);
                scene(new File(exe).getAbsolutePath(),dir,true);
                scene(new File(exe).getAbsolutePath(),dir,false);
            } finally {
                for (String file:new String[]{"spec","raw","base.jpg","gain.jpg"}) Files.deleteIfExists(dir.resolve(file));
                Files.delete(dir);
            }
        }
        System.out.println("UltraHdrTest passed"+(exe==null?" (container)":" (container and native ramps)"));
    }
}
