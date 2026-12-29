package com.prismraw.camera;

import java.util.Locale;

/** The DNG writer supplies little-endian, already unpacked, unpadded rows. */
final class RawCoverage {
    final RawLayout area;
    final long samples;
    long clipped;

    RawCoverage(RawLayout area) {
        this.area=area;
        samples=(long)(area.right-area.left)*(area.bottom-area.top);
    }

    void row(byte[] line,int y) {
        if (y<area.top || y>=area.bottom) return;
        int count=0,white=area.white;
        for (int i=2*area.left,end=2*area.right;i<end;i+=2) {
            int value=(line[i]&255) | ((line[i+1]&255)<<8);
            if (value>=white) count++;
        }
        clipped+=count;
    }

    static String message(long clipped,long samples) {
        if (samples<=0 || clipped<0 || clipped>samples) return "已保存";
        return String.format(Locale.ROOT,"已保存 · 过曝 %.2f%%",100.0*clipped/samples);
    }
}
