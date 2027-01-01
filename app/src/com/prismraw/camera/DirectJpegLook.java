package com.prismraw.camera;

/** Scene-linear correction and encoded-sRGB HSL. The stock renderer owns grain and optics. */
final class DirectJpegLook {
    private static final double[] HUES={0,30,60,120,180,240,275,315,360};
    private static final int N=32,S=N+1,SCALE=256,DIV=255*SCALE,HALF=DIV/2;
    private static final int[] IDX=new int[256],FRAC=new int[256];
    static {
        for (int i=0;i<256;i++) {
            int r=i*N;
            int x=Math.min(N-1,r/255);
            IDX[i]=x;
            FRAC[i]=r-x*255;
        }
    }
    private final int[] table;
    int[] lut() { return table; }

    // CaptureStyles IDs and EditRecipe modes are distinct stable formats.
    static int mode(int style,boolean skipFilter) {
        return skipFilter?0:style==1?3:style==2?2:0;
    }

    static double decode(double x) { return x<=.04045?x/12.92:Math.pow((x+.055)/1.055,2.4); }
    static double encode(double x) { return x<=.0031308?12.92*x:1.055*Math.pow(x,1/2.4)-.055; }
    private static double unit(double x) { return Math.max(0,Math.min(1,x)); }
    private static double mix(double x,double y,double t) { return x+(y-x)*t; }
    private static double band(ColorCalibration p,int k,int i,double t) {
        return mix(p.adjustment(k+i),p.adjustment(k+((i+1)%8)),t)/100;
    }
    private static double wave(double h) { return unit(Math.abs((h+360)%360-180)/60-1); }

    // Applies exposure relative to middle gray, with a continuous shoulder above 75%.
    // XMP slider semantics are approximations. Adobe's process version is proprietary.
    static double[] linear(ColorCalibration p,double[] rgb) {
        if (p==null || p.identity()) return rgb.clone();
        double[] out=display(p,rgb);
        adjust(p,out);
        for (int i=0;i<3;i++) out[i]=decode(out[i]);
        return out;
    }

    static double[] display(ColorCalibration p,double[] rgb) {
        double[] m=p.matrix();
        double gain=Math.pow(2,p.exposureEv);
        double[] out=new double[3];
        for (int i=0;i<3;i++) {
            double v=m==null?rgb[i]:m[i*3]*rgb[0]+m[i*3+1]*rgb[1]+m[i*3+2]*rgb[2];
            out[i]=v*gain;
        }
        double hi=Math.max(out[0],Math.max(out[1],out[2]));
        if (gain>1 && hi>.75) {
            double roll=(.75+.25*(hi-.75)/(hi-.5))/hi;
            for (int i=0;i<3;i++) out[i]*=roll;
        }
        for (int i=0;i<3;i++) out[i]=encode(unit(out[i]));
        return out;
    }

    static void adjust(ColorCalibration p,double[] c) {
        double r=c[0],g=c[1],b=c[2],max=Math.max(r,Math.max(g,b)),min=Math.min(r,Math.min(g,b));
        double chroma=max-min,l=(max+min)*.5;
        // Scale the foot instead of subtracting a constant that clips the shadow ramp.
        double light=l+p.blacks*.009*l*(1-l)*(1-l);
        if (chroma<1e-10) { c[0]=c[1]=c[2]=light; return; }
        double h=60*(r==max?(g-b)/chroma:g==max?(b-r)/chroma+2:(r-g)/chroma+4);
        if (h<0) h+=360;
        int i=0;
        while (i<7 && h>HUES[i+1]) i++;
        double t=(h-HUES[i])/(HUES[i+1]-HUES[i]);
        t=t*t*(3-2*t);
        double s=chroma/(1-Math.abs(2*l-1));
        h+=band(p,0,i,t)*9.5;
        light+=band(p,16,i,t)*s*light*(1-light);
        double sat=band(p,8,i,t);
        s*=1+sat*(sat>0?1-s:1);
        double a=s*(1-Math.abs(2*light-1)),base=light-.5*a;
        c[0]=unit(base+a*wave(h));
        c[1]=unit(base+a*wave(h-120));
        c[2]=unit(base+a*wave(h-240));
    }

    /** A 33-cube with fixed-point tetrahedral interpolation. No per-pixel allocations or floating-point operations. */
    DirectJpegLook(ColorCalibration profile) {
        if (profile==null || profile.identity()) { table=null; return; }
        table=new int[S*S*S*3];
        int at=0;
        for (int b=0;b<=N;b++) for (int g=0;g<=N;g++) for (int r=0;r<=N;r++) {
            double[] v=linear(profile,new double[]{decode(r/(double)N),decode(g/(double)N),decode(b/(double)N)});
            for (double x:v) table[at++]=(int)Math.round(DIV*encode(x));
        }
    }

    void apply(int[] pixels,int size) {
        apply(pixels,0,size);
    }

    void apply(int[] pixels,int from,int to) {
        final int[] t=table;
        if (t==null) return;
        final int[] idx=IDX,frac=FRAC;
        final int s=S,strideG=3*s,strideB=3*s*s,half=HALF,div=DIV;
        for (int k=from;k<to;k++) {
            int p=pixels[k];
            int r=(p>>>16)&255,g=(p>>>8)&255,b=p&255;
            int x=idx[r],y=idx[g],z=idx[b];
            int u=frac[r],v=frac[g],w=frac[b];
            int o=(x+s*(y+s*z))*3;
            int du=3,dv=strideG,dw=strideB;
            if (u<v) { int f=u; u=v; v=f; int d=du; du=dv; dv=d; }
            if (v<w) { int f=v; v=w; w=f; int d=dv; dv=dw; dw=d; }
            if (u<v) { int f=u; u=v; v=f; int d=du; du=dv; dv=d; }
            int w0=255-u,w1=u-v,w2=v-w;
            int o1=o+du,o2=o1+dv,o3=o2+dw;
            int rv=(t[o]*w0+t[o1]*w1+t[o2]*w2+t[o3]*w+half)/div;
            int gv=(t[o+1]*w0+t[o1+1]*w1+t[o2+1]*w2+t[o3+1]*w+half)/div;
            int bv=(t[o+2]*w0+t[o1+2]*w1+t[o2+2]*w2+t[o3+2]*w+half)/div;
            pixels[k]=(p&0xff000000)|(rv<<16)|(gv<<8)|bv;
        }
    }
}
