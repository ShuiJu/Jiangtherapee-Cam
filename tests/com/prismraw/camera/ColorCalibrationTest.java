package com.prismraw.camera;

import java.util.*;

public class ColorCalibrationTest {
    static ColorCalibration preset(double ev,double blacks,double[] hsl,double[] matrix) {
        return new ColorCalibration(ColorCalibration.Source.XMP,"Z \"预设\" \\ Δ",89,true,ev,blacks,hsl,matrix,4,2);
    }
    public static void main(String[] args) {
        double[] sliders=new double[24];
        sliders[0]=200; sliders[23]=-200;
        double[] m={1.1,-.1,0,0,1,0,-.1,0,1.1};
        ColorCalibration p=preset(3,-200,sliders,m);
        sliders[0]=1; m[0]=0; p.matrix()[0]=0;
        assert p.exposureEv==2 && p.blacks==-100 && p.adjustment(0)==100 && p.adjustment(23)==-100;
        assert p.matrix()[0]==1.1;
        String json=p.json();
        assert json.equals(ColorCalibration.read(json).json());
        assert ColorCalibration.read(json.replace("\"schema\":1","\"schema\":2"))==null;
        assert ColorCalibration.read(json.substring(4))==null;
        assert ColorCalibration.read(json.replace("1.1","1e309"))==null;
        assert !ColorCalibration.key("1","23",null).equals(ColorCalibration.key("12","3",null));
        assert !ColorCalibration.key("1","2","3").equals(ColorCalibration.key("1","2",null));
        assert !ColorCalibration.safe(new double[]{1,0,0,0,1,0,0,1,0});
        assert !ColorCalibration.safe(new double[]{1,0,0,0,1,0,0,0,1.4});
        assert !ColorCalibration.safe(new double[]{1,0,0,0,1,0,Double.NaN,0,1});
        assert !ColorCalibration.safe(new double[]{.66,.34,0,.34,.66,0,0,0,1});
        assert p.enabled(false).identity();
        assert preset(0,0,new double[24],null).identity();
        Arrays.fill(sliders,60);
        p=preset(0,0,sliders,null);
        double[] left=DirectJpegLook.linear(p,new double[]{.7,.01,.0100001});
        double[] right=DirectJpegLook.linear(p,new double[]{.7,.0100001,.01});
        for (int k=0;k<3;k++) assert Math.abs(left[k]-right[k])<1e-5;
        for (int j=0;j<=100;j++) {
            double v=j/100.;
            double[] gray=DirectJpegLook.linear(p,new double[]{v,v,v});
            for (double x:gray) assert Math.abs(x-v)<1e-8;
        }
        System.out.println("ColorCalibrationTest passed");
    }
}
