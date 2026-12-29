package com.prismraw.camera;

import java.nio.ByteBuffer;
import java.util.BitSet;
import java.util.function.BooleanSupplier;
import java.io.IOException;

/** Green row means in linear 10-bit-equivalent units. Preserve both CFA phases. */
final class FlashRawProfile {
    static final int BANDS=12;
    static final int SIGNAL=2, STEP_FLOOR=4, STEP_DIVISOR=8, DRIFT=1;
    final RawLayout layout;
    final int width,height;
    final double[] rows;

    private FlashRawProfile(RawLayout r) {
        layout=r;
        width=r.right-r.left;
        height=r.bottom-r.top;
        rows=new double[height];
    }

    private boolean compatible(FlashRawProfile other) {
        return layout.sameSensorArea(other.layout) && white==other.white;
    }
    final int[] clips=new int[4], near=new int[4];
    final BitSet saturated=new BitSet();
    int newClipped,clippedRows,unusableRows;
    float[] black;
    int white,stride;
    String cfa;

    int clipped() { return clips[0]+clips[1]+clips[2]+clips[3]; }

    static FlashRawProfile read(ByteBuffer plane,RawLayout r,RawClipping.Black levels,
                                FlashRawProfile base,BooleanSupplier cancelled) throws IOException {
        ByteBuffer b=plane.slice();
        if (levels==null || r.format!=RawLayout.Format.RAW_SENSOR || b.remaining()<r.requiredBytes ||
                r.right-r.left<2 || r.bottom-r.top<BANDS || r.white<255)
            throw new IOException("RAW 几何或黑白电平不可用");
        FlashRawProfile p=new FlashRawProfile(r);
        p.black=levels.levels.clone();
        p.white=r.white; p.stride=r.rowStride; p.cfa=r.cfa.name();
        if (base!=null && !p.compatible(base)) throw new IOException("RAW 格式改变");
        // Bulk-read one active row from the camera's direct buffer. Keep
        // every photosite, including odd crops and a final unpadded row.
        byte[] line=new byte[2*p.width];
        int nearWhite=(r.white*98+99)/100;
        for (int y=0;y<p.height;y++) {
            if ((y&63)==0 && cancelled.getAsBoolean()) throw new IOException("已取消分析");
            int row=(y+r.top)*r.rowStride+2*r.left;
            b.position(row);
            b.get(line);
            int phase=(((y+r.top)&1)<<1)^r.cfa.redPhase^(r.left&1);
            int green=(phase&2)==0?1:2;
            long sum=0;
            int before=p.clipped(),greens=p.clips[green];
            for (int x=0;x<p.width;x++) {
                int v=(line[2*x]&255) | ((line[2*x+1]&255)<<8), channel=phase^(x&1);
                if (channel==green) sum+=v;
                if (v>=nearWhite) p.near[channel]++;
                if (v>=r.white) {
                    p.clips[channel]++;
                    int index=y*p.width+x;
                    p.saturated.set(index);
                    if (base!=null && !base.saturated.get(index)) p.newClipped++;
                }
            }
            if (p.clipped()>before) p.clippedRows++;
            int count=p.width/2+((p.width&1)!=0 && phase==green ? 1 : 0);
            if (p.clips[green]-greens==count) p.unusableRows++;
            double black=p.black[green];
            p.rows[y]=((double)sum/count-black)*1023.0/(r.white-black);
        }
        return p;
    }

    static final class Difference {
        final double[] bands=new double[BANDS];
        double minRow=Double.POSITIVE_INFINITY, maxStep, maxSamePhase, drift, floor;
        int stepRow;
        final String optical;
        Difference(FlashRawProfile sample,FlashRawProfile base,double noise) {
            if (!sample.compatible(base)) throw new IllegalArgumentException("RAW 有效区域或格式改变");
            int height=sample.height;
            int[] counts=new int[BANDS];
            floor=Math.max(SIGNAL,4*noise);
            double prev=0, prev2=0, low=Double.POSITIVE_INFINITY, high=Double.NEGATIVE_INFINITY;
            boolean cutoff=false;
            for (int y=0;y<height;y++) {
                double d=sample.rows[y]-base.rows[y];
                minRow=Math.min(minRow,d);
                int band=(int)((long)y*BANDS/height);
                counts[band]++;
                bands[band]+=d;
                if (y>0) {
                    double jump=Math.abs(d-prev);
                    if (jump>maxStep) { maxStep=jump; stepRow=y; }
                    if (jump>=Math.max(STEP_FLOOR,6*noise) && jump*STEP_DIVISOR>=Math.min(d,prev)) cutoff=true;
                }
                // Also reject a sustained edge across matching green phases.
                if (y>1) {
                    double jump=Math.abs(d-prev2);
                    maxSamePhase=Math.max(maxSamePhase,jump);
                    if (jump>=Math.max(STEP_FLOOR,6*noise) && jump*4>=Math.min(d,prev2)) cutoff=true;
                }
                prev2=prev; prev=d;
            }
            for (int i=0;i<BANDS;i++) bands[i]/=counts[i];
            for (double b:bands) { low=Math.min(low,b); high=Math.max(high,b); }
            drift=Math.max(Math.abs(low),Math.abs(high));
            optical=sample.unusableRows>0 || base.unusableRows>0 ? "unknown" : high<floor ? "ambient-level" :
                    minRow>0 && low>floor && !cutoff ? "full" : "partial-cutoff";
        }
        boolean stable() { return drift<=DRIFT; }
    }
    double noise(FlashRawProfile other) {
        double sum=0;
        for (int y=0;y<height;y++) { double d=rows[y]-other.rows[y]; sum+=d*d; }
        return Math.sqrt(sum/height);
    }
}
