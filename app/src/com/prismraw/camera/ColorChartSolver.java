package com.prismraw.camera;

import java.util.*;
import static com.prismraw.camera.ColorMath.*;

/** All solver inputs are scene-linear sRGB, before any look or display tone curve. */
final class ColorChartSolver {
    interface Image { double channel(int x,int y,int channel); }

    /** Projective map from the unit square, in clockwise TL,TR,BR,BL order. */
    static final class Warp {
        private final double a,b,c,d,e,f,g,h;
        Warp(double[] p) {
            if (p.length!=8) throw new IllegalArgumentException();
            for (int i=0;i<8;i+=2) {
                int j=(i+2)%8,k=(i+4)%8;
                double cross=(p[j]-p[i])*(p[k+1]-p[j+1])-(p[j+1]-p[i+1])*(p[k]-p[j]);
                if (!(cross>1e-8) || !Double.isFinite(cross)) throw new IllegalArgumentException("四角重叠或次序错误");
            }
            double x=p[2]-p[4],y=p[6]-p[4],z=p[0]-p[2]+p[4]-p[6];
            double u=p[3]-p[5],v=p[7]-p[5],w=p[1]-p[3]+p[5]-p[7];
            g=(z*v-y*w)/(x*v-y*u);
            h=(x*w-z*u)/(x*v-y*u);
            if (Math.min(1+g+h,Math.min(1+h,1+g))<.15 || Math.max(Math.abs(g),Math.abs(h))>5)
                throw new IllegalArgumentException("透视过强，请正对色卡");
            c=p[0]; f=p[1];
            a=(1+g)*p[2]-c; b=(1+h)*p[6]-c;
            d=(1+g)*p[3]-f; e=(1+h)*p[7]-f;
        }
        double x(double u,double v) { return (a*u+b*v+c)/(1+g*u+h*v); }
        double y(double u,double v) { return (d*u+e*v+f)/(1+g*u+h*v); }
    }

    static double[][] sample(ColorChartTargets chart,double[] corners,int width,int height,Image pixels) {
        Warp warp=new Warp(corners);
        double[][] out=new double[chart.cols*chart.rows][3];
        double[][] values=new double[3][81];
        int noisy=0;
        for (int i=0;i<out.length;i++) {
            double cx=chart.u(i),cy=chart.v(i);
            double dx=1./chart.cols,dy=1./(chart.rows+chart.gap);
            double x0=warp.x(cx,cy),y0=warp.y(cx,cy);
            if (Math.min(Math.hypot(warp.x(cx+dx,cy)-x0,warp.y(cx+dx,cy)-y0),
                         Math.hypot(warp.x(cx,cy+dy)-x0,warp.y(cx,cy+dy)-y0))<7)
                throw new IllegalArgumentException("色卡太小，请靠近拍摄");
            int n=0;
            for (int row=-4;row<=4;row++) for (int col=-4;col<=4;col++) {
                double u=cx+col*.05*dx,v=cy+row*.05*dy;
                int x=(int)Math.round(warp.x(u,v)),y=(int)Math.round(warp.y(u,v));
                if (x<0 || x>=width || y<0 || y>=height) throw new IllegalArgumentException("采样点超出照片");
                for (int k=0;k<3;k++) values[k][n]=pixels.channel(x,y,k);
                n++;
            }
            boolean uneven=false;
            for (int k=0;k<3;k++) {
                Arrays.sort(values[k]);
                // Central order statistic after a symmetric 20% trim.
                double m=values[k][n/2];
                out[i][k]=m;
                if (values[k][n-1-n/5]-values[k][n/5]>.025+.30*Math.abs(m)) uneven=true;
            }
            if (uneven) noisy++;
        }
        if (noisy>out.length/6) throw new IllegalArgumentException("色块不均匀，请检查反光、模糊和四角");
        return out;
    }

    private static final double[][] XYZ_TO_SRGB=inverse(SRGB_TO_XYZ);
    private static double inv(double t) { return t>6./29?t*t*t:(t-4./29)*108./841; }
    private static double lab(double t) { return t>216./24389?Math.cbrt(t):841./108*t+4./29; }
    static double[] target(double[] l) {
        double y=(l[0]+16)/116;
        double[] xyz={D50[0]*inv(y+l[1]/500),inv(y),D50[2]*inv(y-l[2]/200)};
        return multiply(XYZ_TO_SRGB,adapt(xyz,D50,D65));
    }
    private static double delta(double[] rgb,double[] ref) {
        double[] xyz=adapt(multiply(SRGB_TO_XYZ,rgb),D65,D50);
        double x=lab(xyz[0]/D50[0]),y=lab(xyz[1]),z=lab(xyz[2]/D50[2]);
        return Math.hypot(116*y-16-ref[0],Math.hypot(500*(x-y)-ref[1],200*(y-z)-ref[2]));
    }
    static final class Stats {
        final double mean,median,p95,max;
        final int worst;
        Stats(double[] errors) {
            int index=0;
            double sum=0;
            for (int i=0;i<errors.length;i++) {
                sum+=errors[i];
                if (errors[i]>errors[index]) index=i;
            }
            worst=index+1;
            max=errors[index];
            mean=sum/errors.length;
            Arrays.sort(errors);
            median=middle(errors);
            p95=errors[(int)Math.ceil(errors.length*.95)-1];
        }
        @Override public String toString() {
            return String.format(Locale.ROOT,"%.2f / %.2f / %.2f / %.2f (#%d)",mean,median,p95,max,worst);
        }
    }
    static Stats evaluate(ColorChartTargets chart,double[][] samples,ColorCalibration p) {
        double[] errors=new double[samples.length];
        for (int i=0;i<errors.length;i++) {
            double[] rgb=DirectJpegLook.linear(p,samples[i]);
            // Both columns use the same display gamut. Do not score negative blue as visible.
            for (int k=0;k<3;k++) rgb[k]=Math.max(0,Math.min(1,rgb[k]));
            errors[i]=delta(rgb,chart.lab(i));
        }
        return new Stats(errors);
    }
    private static double middle(double[] v) {
        Arrays.sort(v);
        return (v[(v.length-1)/2]+v[v.length/2])*.5;
    }
    static final class Result {
        final Stats before,after;
        final ColorCalibration profile;
        final String warning;
        Result(ColorCalibration p,Stats b,Stats a) {
            profile=p; before=b; after=a;
            warning=a.mean>=b.mean?"未改善，请检查色卡方向或光照":
                    a.mean>8 || a.max>22?"残差较大，请检查反光、对焦与四角":"";
        }
    }

    static Result solve(ColorChartTargets chart,double[][] samples) {
        int n=chart.cols*chart.rows;
        if (samples.length!=n) throw new IllegalArgumentException();
        double[][] ref=new double[n][];
        int clipped=0;
        for (int i=0;i<n;i++) {
            ref[i]=target(chart.lab(i));
            if (samples[i].length!=3) throw new IllegalArgumentException();
            for (double v:samples[i]) if (!Double.isFinite(v) || v<-.5 || v>4)
                throw new IllegalArgumentException("色块读数异常");
            if (Math.min(samples[i][0],Math.min(samples[i][1],samples[i][2]))>.98) clipped++;
        }
        if (clipped>1) throw new IllegalArgumentException("色卡过曝或反光");
        // Fit mid-grays, excluding paper white and the black patch. This also checks orientation.
        double[][] ratios=new double[3][4];
        double last=-1;
        for (int j=0;j<6;j++) {
            int at=chart.neutralRow*6+(chart.neutralRow==3?5-j:j);
            double[] s=samples[at];
            double y=.2126*s[0]+.7152*s[1]+.0722*s[2];
            if (!(y>last+.002) || (j==5 && (y<.17 || y>1.15)))
                throw new IllegalArgumentException("灰阶异常，请检查方向、曝光与反光");
            last=y;
            if (j>0 && j<5) for (int k=0;k<3;k++) {
                if (s[k]<.003) throw new IllegalArgumentException("灰阶欠曝");
                ratios[k][j-1]=ref[at][k]/s[k];
            }
        }
        double[] gain={middle(ratios[0]),middle(ratios[1]),middle(ratios[2])};
        double scale=.2126*gain[0]+.7152*gain[1]+.0722*gain[2];
        if (scale<.33 || scale>3.5) throw new IllegalArgumentException("曝光偏差过大");
        for (double g:gain) if (Math.abs(g/scale-1)>.32)
            throw new IllegalArgumentException("灰阶偏色过大，请检查白平衡或角点");

        // Ridge regression in two chromatic axes. No intercept, and neutral row sums
        // are fixed by the gray ramp. Relative weights protect shadow and skin patches.
        double aa=.035,ab=0,bb=.035;
        double[] ar=new double[3],br=new double[3];
        for (int i=0;i<n;i++) {
            double[] s=samples[i];
            double a=s[0]*gain[0]-s[1]*gain[1],b=s[2]*gain[2]-s[1]*gain[1];
            double w=1/(.12+ref[i][1]);
            if (Math.hypot(a,b)<.007) continue;
            aa+=w*a*a; ab+=w*a*b; bb+=w*b*b;
            for (int k=0;k<3;k++) {
                double residual=ref[i][k]-s[k]*gain[k];
                ar[k]+=w*a*residual;
                br[k]+=w*b*residual;
            }
        }
        double det=aa*bb-ab*ab;
        if (det<.01 || det/((aa+bb)*(aa+bb))<.01) throw new IllegalArgumentException("色卡色彩不足");
        Stats before=evaluate(chart,samples,null),best=null;
        double[] matrix=null;
        double ev=Math.log(scale)/Math.log(2);
        for (double strength:new double[]{1,.85,.7,.5,.3,.15,0}) {
            double[] m=new double[9];
            for (int k=0;k<3;k++) {
                double a=(ar[k]*bb-br[k]*ab)/det,b=(br[k]*aa-ar[k]*ab)/det;
                m[3*k]=a; m[3*k+1]=-a-b; m[3*k+2]=b;
                m[4*k]+=1;
                for (int j=0;j<3;j++) {
                    double id=j==k?1:0;
                    m[3*k+j]=id+strength*(m[3*k+j]*gain[j]/scale-id);
                }
            }
            if (!ColorCalibration.safe(m)) continue;
            Stats after=evaluate(chart,samples,new ColorCalibration(chart.source,"",0,true,ev,0,new double[24],m,0,0));
            if (best==null || after.mean<best.mean) { best=after; matrix=m; }
        }
        if (best==null || best.mean>16 || best.p95>38) throw new IllegalArgumentException("拟合偏差过大，请检查色卡、角点与照明");
        return new Result(new ColorCalibration(chart.source,"",System.currentTimeMillis(),true,ev,0,
                new double[24],matrix,before.mean,best.mean),before,best);
    }
}
