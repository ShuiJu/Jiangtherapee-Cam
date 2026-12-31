package com.prismraw.camera;

import java.util.*;
import java.awt.image.BufferedImage;
import java.io.*;
import javax.imageio.ImageIO;

public class DirectJpegLookTest {
    public static void main(String[] args) throws Exception {
        assert DirectJpegLook.mode(1,false)==3; // Native Spektrafilm
        assert DirectJpegLook.mode(2,false)==2; // Green monochrome
        assert DirectJpegLook.mode(1,true)==0;
        assert DirectJpegLook.mode(0,false)==0 && DirectJpegLook.mode(9,false)==0;
        int[] base=new int[256*3];
        for (int i=0;i<256;i++) {
            base[i]=0xff000000|i*0x10101;
            base[i+256]=0xff000000|(i<<16)|0x5532;
            base[i+512]=0xff802000|i;
        }
        int[] original=base.clone(),copy=base.clone();
        new DirectJpegLook(null).apply(copy,copy.length);
        assert Arrays.equals(copy,base);
        double[] hsl=new double[24]; hsl[8]=-20; hsl[16]=-11;
        ColorCalibration p=ColorCalibrationTest.preset(-.37,-22,hsl,null);
        DirectJpegLook lut=new DirectJpegLook(p);
        lut.apply(copy,copy.length);
        int[] repeat=base.clone();
        lut.apply(repeat,repeat.length);
        assert Arrays.equals(copy,repeat) && !Arrays.equals(copy,base);
        int[] sliced=base.clone();
        lut.apply(sliced,0,173);
        lut.apply(sliced,173,509);
        lut.apply(sliced,509,sliced.length);
        assert Arrays.equals(copy,sliced);
        assert (copy[180]&255)<170;
        for (int i=1;i<256;i++) {
            int x=copy[i]&255,prev=copy[i-1]&255;
            assert x>=prev && x<=prev+2;
            assert (copy[i]&0xffffff)==x*0x10101;
        }
        for (int i=256;i<base.length;i++) {
            double[] v=new double[3];
            for (int k=0;k<3;k++) v[k]=DirectJpegLook.decode(((base[i]>>(16-8*k))&255)/255.);
            double[] exact=DirectJpegLook.linear(p,v);
            for (int k=0;k<3;k++) {
                assert Double.isFinite(exact[k]);
                assert Math.abs(255*DirectJpegLook.encode(exact[k])-((copy[i]>>(16-8*k))&255))<2;
            }
        }
        BufferedImage image=new BufferedImage(256,3,BufferedImage.TYPE_INT_RGB);
        image.setRGB(0,0,256,3,copy,0,256);
        ByteArrayOutputStream out=new ByteArrayOutputStream();
        assert ImageIO.write(image,"jpeg",out);
        assert ImageIO.read(new ByteArrayInputStream(out.toByteArray())).getWidth()==256;
        assert Arrays.equals(base,original);
        System.out.println("DirectJpegLookTest passed");
    }
}
