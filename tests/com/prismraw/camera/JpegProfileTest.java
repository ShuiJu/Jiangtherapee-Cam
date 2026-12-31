package com.prismraw.camera;

import java.awt.image.BufferedImage;
import java.io.*;
import java.nio.file.Files;
import java.util.Arrays;
import java.util.Random;
import javax.imageio.ImageIO;

public final class JpegProfileTest {
    private static void marker(DataOutputStream out,int id,byte[] data) throws IOException {
        out.writeShort(0xff00|id);
        out.writeShort(data.length+2);
        out.write(data);
    }

    private static byte[] read(DataInputStream in,int id) throws IOException {
        assert in.readUnsignedShort()==(0xff00|id);
        byte[] data=new byte[in.readUnsignedShort()-2];
        in.readFully(data);
        return data;
    }

    public static void main(String[] args) throws Exception {
        byte[] jfif={'J','F','I','F',0},xmp={'X','M','P'},other={9,8,7};
        byte[] old={'I','C','C','_','P','R','O','F','I','L','E',0,1,2,15};
        byte[] exif={'E','x','i','f',0,0,'I','I',42,0,8,0,0,0,0,0};
        byte[] scan=new byte[345678],icc=new byte[588];
        new Random(1).nextBytes(scan);
        new Random(2).nextBytes(icc);
        scan[scan.length-2]=(byte)255;
        scan[scan.length-1]=(byte)217;
        ByteArrayOutputStream input=new ByteArrayOutputStream();
        DataOutputStream out=new DataOutputStream(input);
        out.writeShort(0xffd8);
        marker(out,224,jfif);
        marker(out,225,Arrays.copyOf(exif,15));
        marker(out,225,xmp);
        marker(out,226,old);
        marker(out,226,other);
        old[12]=2;
        marker(out,226,old);
        marker(out,218,new byte[]{0,1,2});
        out.write(scan);
        ByteArrayOutputStream result=new ByteArrayOutputStream();
        JpegProfile.publish(new ByteArrayInputStream(input.toByteArray()),result,icc,exif);
        DataInputStream in=new DataInputStream(new ByteArrayInputStream(result.toByteArray()));
        assert in.readUnsignedShort()==0xffd8;
        assert Arrays.equals(read(in,224),jfif);
        assert Arrays.equals(read(in,225),exif);
        byte[] profile=read(in,226);
        assert profile[12]==1 && profile[13]==1 && Arrays.equals(Arrays.copyOfRange(profile,14,profile.length),icc);
        assert Arrays.equals(read(in,225),xmp);
        assert Arrays.equals(read(in,226),other);
        assert Arrays.equals(read(in,218),new byte[]{0,1,2});
        byte[] actual=new byte[scan.length];
        in.readFully(actual);
        assert in.read()==-1 && Arrays.equals(actual,scan);

        File jpeg=File.createTempFile("jcam-encoded-", ".jpg");
        File stub=File.createTempFile("jcam-header-", ".jpg");
        try {
            Files.write(jpeg.toPath(),input.toByteArray());
            JpegProfile.header(jpeg,stub);
            byte[] head=Files.readAllBytes(stub.toPath());
            assert head.length==input.size()-scan.length+2;
            assert Arrays.equals(Arrays.copyOf(head,head.length-2),Arrays.copyOf(input.toByteArray(),head.length-2));
            assert (head[head.length-2]&255)==255 && (head[head.length-1]&255)==217;
            assert Arrays.equals(Files.readAllBytes(jpeg.toPath()),input.toByteArray());
            try (DataOutputStream edited=new DataOutputStream(new FileOutputStream(stub))) {
                edited.writeShort(0xffd8);
                marker(edited,225,exif);
            }
            assert Arrays.equals(exif,JpegProfile.readExif(stub));
            Files.write(stub.toPath(),new byte[]{-1,-40,-1,-31,0,24,0});
            try { JpegProfile.readExif(stub); throw new AssertionError(); }
            catch (EOFException expected) {}
        } finally {
            Files.deleteIfExists(jpeg.toPath());
            Files.deleteIfExists(stub.toPath());
        }

        input.reset();
        BufferedImage image=new BufferedImage(61,79,BufferedImage.TYPE_INT_RGB);
        image.setRGB(9,13,0xff85a799);
        assert ImageIO.write(image,"jpeg",input);
        result.reset();
        byte[] profileBytes=java.awt.color.ICC_Profile.getInstance(java.awt.color.ColorSpace.CS_sRGB).getData();
        JpegProfile.replace(new ByteArrayInputStream(input.toByteArray()),result,profileBytes);
        BufferedImage before=ImageIO.read(new ByteArrayInputStream(input.toByteArray()));
        BufferedImage after=ImageIO.read(new ByteArrayInputStream(result.toByteArray()));
        assert Arrays.equals(before.getRGB(0,0,61,79,null,0,61),after.getRGB(0,0,61,79,null,0,61));
        System.out.println("JpegProfileTest passed");
    }
}
