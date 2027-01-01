package com.prismraw.camera;

/** Display-only approximation on the camera's tone-mapped sRGB preview. */
final class FramingLook {
    // Saturation, contrast, toe lift, warmth and green tint, in FilmStocks order.
    private static final double[][] FILM={
        {.91,.96,.035,.033,.002}, {1.08,1.04,.022,.061,.012},
        {1.21,1.13,.008,.015,-.008}, {.87,.93,.044,-.022,.026}
    };
    private static final double[] VIVID={1.16,1.09,0,0,0};
    static final int SIDE=17;
    final int[] pixels=new int[SIDE*SIDE*SIDE];
    final float[] matrix=new float[20];

    static boolean supported(int style) { return style==1 || style==2 || style==9; }

    FramingLook(int style,int stock,ColorCalibration calibration) {
        if (!supported(style)) throw new IllegalArgumentException("Unknown framing style");
        // Fit the fallback RGB affine transform to the same uniformly sampled cube.
        // Centered cube axes are orthogonal, so each slope is covariance / variance.
        double[] fit=new double[15];
        double variance=0;
        for (int g=0;g<SIDE;g++) for (int b=0;b<SIDE;b++) for (int r=0;r<SIDE;r++) {
            double x=r/16.,y=g/16.,z=b/16.;
            double[] c=color(style,stock,calibration,x,y,z);
            int pixel=0xff000000;
            variance+=(x-.5)*(x-.5);
            for (int i=0;i<3;i++) {
                int v=(int)Math.round(255*unit(c[i]));
                pixel|=v<<(16-8*i);
                fit[5*i]+=v*(x-.5);
                fit[5*i+1]+=v*(y-.5);
                fit[5*i+2]+=v*(z-.5);
                fit[5*i+4]+=v;
            }
            // InstantPreview samples bilinear RG slices along the blue axis.
            pixels[(g*SIDE+b)*SIDE+r]=pixel;
        }
        for (int i=0;i<15;i+=5) {
            double offset=fit[i+4]/pixels.length;
            for (int j=i;j<i+3;j++) {
                matrix[j]=(float)(fit[j]/(255*variance));
                offset-=127.5*matrix[j];
            }
            matrix[i+4]=(float)offset;
        }
        matrix[18]=1;
    }

    private static double[] color(int style,int stock,ColorCalibration calibration,double r,double g,double b) {
        double[] c={r,g,b};
        boolean calibrated=calibration!=null && !calibration.identity();
        if (calibrated) {
            for (int i=0;i<3;i++) c[i]=DirectJpegLook.decode(c[i]);
            c=DirectJpegLook.display(calibration,c);
        }
        if (style==2) c[0]=c[2]=c[1];
        else grade(c,style==9 ? VIVID : FILM[stock>=0 && stock<FILM.length ? stock : 0]);
        if (calibrated) DirectJpegLook.adjust(calibration,c);
        return c;
    }

    // Same grade as framing, sampled in the native direct JPEG cube's RGB order.
    static int[] fusionLut(int style,int stock,boolean enabled,ColorCalibration calibration) {
        if (!enabled || !supported(style)) return null;
        int[] table=new int[33*33*33*3];
        int i=0;
        for(int b=0;b<=32;b++) for(int g=0;g<=32;g++) for(int r=0;r<=32;r++) {
            double[] pixel=color(style,stock,calibration,r/32.,g/32.,b/32.);
            for(double c:pixel) table[i++]=(int)Math.round(255*256*unit(c));
        }
        return table;
    }

    private static void grade(double[] c,double[] p) {
        double luma=.2126*c[0]+.7152*c[1]+.0722*c[2];
        for (int i=0;i<3;i++) {
            double x=unit(luma+p[0]*(c[i]-luma));
            double mid=4*x*(1-x);
            double tint=i==0 ? p[3] : i==1 ? p[4] : -p[3];
            c[i]=unit(x+mid*((p[1]-1)*(x-.5)+tint)+p[2]*(1-x)*(1-x));
        }
    }

    private static double unit(double x) { return Math.max(0,Math.min(1,x)); }
}
