package com.prismraw.camera;

import java.util.Arrays;

public class FramingLookTest {
    public static void main(String[] args) {
        assert !FramingLook.supported(0) && !FramingLook.supported(6);
        assert FramingLook.supported(1) && FramingLook.supported(2) && FramingLook.supported(9);
        FramingLook mono=new FramingLook(2,0,null);
        // Two blue slices, different red values, same green. Also check the matrix fallback.
        assert mono.pixels[(8*17+1)*17+16]==0xff808080;
        assert mono.pixels[(8*17+16)*17]==0xff808080;
        for (int i=0;i<15;i+=5) {
            assert Math.abs(mono.matrix[i+1]-1)<.01;
            assert mono.matrix[i]==0 && mono.matrix[i+2]==0;
        }
        assert mono.matrix[18]==1;
        FramingLook film=new FramingLook(1,0,null);
        for (int i=1;i<4;i++) assert !Arrays.equals(film.pixels,new FramingLook(1,i,null).pixels);
        double[] hsl=new double[24];
        hsl[8]=-100;
        ColorCalibration xmp=new ColorCalibration(ColorCalibration.Source.XMP,"red",0,true,0,0,hsl,null,0,0);
        FramingLook red=new FramingLook(1,0,xmp);
        assert red.pixels[16]!=film.pixels[16] && !Arrays.equals(red.matrix,film.matrix);
        assert Arrays.equals(film.pixels,new FramingLook(1,0,xmp.enabled(false)).pixels);
    }
}
