package com.prismraw.camera;

import java.util.*;
import static com.prismraw.camera.ColorChartSolver.*;
import static com.prismraw.camera.ColorCalibration.Source;

public class ColorChartSolverTest {
    static void rejects(Runnable operation) {
        try { operation.run(); throw new AssertionError("invalid chart accepted"); }
        catch (IllegalArgumentException ok) {}
    }
    public static void main(String[] args) {
        double[] corners={20,16,610,69,549,710,49,664};
        Warp w=new Warp(corners);
        assert Math.abs(w.x(1,1)-549)<1e-8 && Math.abs(w.y(0,1)-664)<1e-8;
        rejects(()->new Warp(new double[]{1,1,10,10,1,10,10,1}));
        rejects(()->new Warp(new double[8]));
        for (Source source:Source.values()) if (source!=Source.XMP) {
            ColorChartTargets chart=new ColorChartTargets(source);
            double[][] s=new double[chart.rows*chart.cols][3];
            double[][] distortion={{.92,.08,0},{.04,.92,.04},{.01,.06,.93}};
            for (int i=0;i<s.length;i++) {
                s[i]=ColorMath.multiply(distortion,target(chart.lab(i)));
                for (int k=0;k<3;k++) s[i][k]*=.78;
            }
            double[][] sampled=sample(chart,corners,640,740,(x,y,c)->{
                if ((x+y)%13==0) return 1;
                int nearest=-1;
                double best=Double.MAX_VALUE;
                for (int i=0;i<s.length;i++) {
                    double u=chart.u(i),v=chart.v(i);
                    double d=Math.hypot(x-w.x(u,v),y-w.y(u,v));
                    if (d<best) { nearest=i; best=d; }
                }
                return s[nearest][c];
            });
            Result fit=solve(chart,sampled);
            assert fit.after.mean<fit.before.mean*.53:source+" "+fit.before+" "+fit.after;
            assert fit.after.median<fit.before.median;
            assert fit.after.p95<=fit.after.max && fit.after.worst>=1;
            assert Math.abs(fit.profile.exposureEv+Math.log(.78)/Math.log(2))<.035;
            assert ColorCalibration.safe(fit.profile.matrix());
            assert Math.abs(fit.profile.matrix()[0]-ColorMath.inverse(distortion)[0][0])<.045;
            rejects(()->sample(chart,corners,640,740,(x,y,c)->(x+y)%2));
            rejects(()->sample(chart,corners,32,32,(x,y,c)->.3));
            Collections.reverse(Arrays.asList(s));
            rejects(()->solve(chart,s));
            for (double[] patch:s) Arrays.fill(patch,1);
            rejects(()->solve(chart,s));
            for (double[] patch:s) Arrays.fill(patch,.002);
            rejects(()->solve(chart,s));
        }
        ColorChartTargets spy=new ColorChartTargets(Source.SPYDER_PHOTO_48);
        assert spy.lab(0)[0]==57.31 && spy.lab(24)[0]==14.41 && spy.lab(29)[0]==93.14;
        assert spy.lab(42)[0]==37.51 && spy.lab(47)[0]==70.31;
        System.out.println("ColorChartSolverTest passed");
    }
}
