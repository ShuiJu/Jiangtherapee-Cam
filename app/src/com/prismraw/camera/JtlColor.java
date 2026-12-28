package com.prismraw.camera;

import java.util.Arrays;

/** Canonical D65 RGB spaces. The renderer uses the selected basis, even outside sRGB. */
final class JtlColor {
    enum Space {
        SRGB("sRGB", new double[]{.64,.33,.30,.60,.15,.06}, new double[]{1,0,0,0,1,0,0,0,1}),
        P3("Display P3", new double[]{.68,.32,.265,.69,.15,.06}, new double[]{
                1.22494018,-.22494018,0, -.04205695,1.04205695,0, -.01963755,-.07863605,1.09827360}),
        ADOBE("Adobe RGB", new double[]{.64,.33,.21,.71,.15,.06}, new double[]{
                1.39835574,-.39835574,0, 0,1,0, 0,-.04292899,1.04292899}),
        BT2020("BT.2020", new double[]{.708,.292,.170,.797,.131,.046}, new double[]{
                1.660491,-.587641,-.072850, -.124550,1.132900,-.008350, -.018151,-.100579,1.118730});
        final String label;
        final double[] xy, toSrgb;
        Space(String label, double[] xy, double[] matrix) {
            this.label=label;
            this.xy=xy;
            this.toSrgb=matrix;
        }

        double[] linearSrgb(double r, double g, double b) {
            double[] m=toSrgb;
            return new double[]{m[0]*r+m[1]*g+m[2]*b, m[3]*r+m[4]*g+m[5]*b, m[6]*r+m[7]*g+m[8]*b};
        }

        boolean clips(double r, double g, double b) {
            for (double v : linearSrgb(r,g,b)) if (v < -1e-6 || v > 1.000001) return true;
            return false;
        }
    }

    enum Transfer {
        SRGB, LINEAR, GAMMA22, BT709, BT2020, HLG, PQ;

        double linear(double x) {
            switch (this) {
                case SRGB: return x<=.04045 ? x/12.92 : Math.pow((x+.055)/1.055,2.4);
                case LINEAR: return x;
                case GAMMA22: return Math.pow(x,563./256);
                case BT709: return x<.081 ? x/4.5 : Math.pow((x+.099)/1.099,1/.45);
                case BT2020: return x<.08145 ? x/4.5 : Math.pow((x+.0993)/1.0993,1/.45);
                default: throw new IllegalArgumentException("HDR");
            }
        }
    }

    final Space space;
    final Transfer transfer;
    final int bits;
    final String warning;

    JtlColor(Space space, Transfer transfer, int bits, String warning) {
        this.space=space;
        this.transfer=transfer;
        this.bits=bits;
        this.warning=warning;
    }

    boolean hdr() { return transfer==Transfer.HLG || transfer==Transfer.PQ; }

    // One possible F16/16-bit RGBA frame, mapped output and codec headroom.
    static String importProblem(int w,int h,boolean mapped,long available,long disk) {
        long pixels=(long)w*h;
        if (w<=0 || h<=0 || pixels>64L*1024*1024) return "原片超过整图解码上限，请缩小后再导入";
        if (available<(128L<<20)+pixels*(mapped?16:8)) return "整图解码内存不足，请关闭其他应用后重试";
        if (mapped && disk<(32L<<20)+pixels*14) return "解码暂存空间不足，请清理存储后重试";
        return null;
    }

    static JtlColor fallback(int bits, String why) {
        return new JtlColor(Space.SRGB,Transfer.SRGB,bits,why+"，按 sRGB 处理");
    }

    // Distinguish the file's encoding, the actual decoder buffer and the output encoding.
    // Strings here are fixed labels from this class and JtlMetadata, never provider text.
    String plan(Transfer decoded, int precision, String layout, int width, int height, int stride) {
        Transfer output=hdr() ? Transfer.SRGB : transfer;
        String note=warning;
        if (hdr()) note=transfer+" 转为 SDR，亮部会压缩";
        if (precision>0 && (bits>precision || bits==0) && !"file".equals(layout))
            note=join(note,"系统解码为 "+precision+" 位");
        if (space!=Space.SRGB) note=join(note,space.label+" 色域，DNG 转为 sRGB");
        if (output==Transfer.LINEAR) note=join(note,"线性原片，JPEG 转为非线性");
        if (bits>8) note=join(note,"JPEG 仅 8 位");
        return "{\"version\":1,\"space\":\""+space+"\",\"transfer\":\""+output+"\",\"decoded\":\""+decoded+
                "\",\"matrix\":"+Arrays.toString(space.toSrgb)+",\"bits\":"+bits+",\"precision\":"+precision+
                ",\"layout\":\""+layout+"\",\"width\":"+width+",\"height\":"+height+",\"stride\":"+stride+
                ",\"notice\":\""+note+"\"}";
    }

    static String join(String a, String b) { return a.isEmpty()?b:a+" · "+b; }
}
