package com.prismraw.camera;

import java.util.*;

/** Immutable capture intent. Matrices operate on scene-linear sRGB coordinates. */
final class ColorCalibration {
    static final int VERSION=1;
    enum Source {
        XMP("Adobe XMP"), SPYDER_PHOTO_48("SpyderCheckr Photo 48"),
        SPYDER_ORIGINAL_48("SpyderCheckr Original 48"), SPYDER_24("SpyderCheckr 24"),
        XRITE_PASSPORT_24("X-Rite Passport 24");
        final String chart;
        Source(String chart) { this.chart=chart; }
    }
    final Source source;
    final String label;
    final long timestamp;
    final boolean enabled;
    final double exposureEv,blacks,before,after;
    private final double[] hsl,matrix;

    ColorCalibration(Source source,String label,long timestamp,boolean enabled,double ev,double blacks,
                     double[] hsl,double[] matrix,double before,double after) {
        this.source=Objects.requireNonNull(source);
        label=label.replaceAll("[\\p{Cntrl}\\p{Cf}]","").trim();
        this.label=label.isEmpty()?source.chart:label.substring(0,Math.min(96,label.length()));
        this.timestamp=timestamp;
        this.enabled=enabled;
        exposureEv=limit(ev,2);
        this.blacks=limit(blacks,100);
        if (hsl.length!=24) throw new IllegalArgumentException();
        this.hsl=hsl.clone();
        for (int i=0;i<24;i++) this.hsl[i]=limit(hsl[i],100);
        this.matrix=matrix==null?null:matrix.clone();
        if (matrix!=null && !safe(this.matrix)) throw new IllegalArgumentException("色彩矩阵超出安全范围");
        if (!Double.isFinite(before+after) || before<0 || after<0) throw new IllegalArgumentException();
        this.before=before;
        this.after=after;
    }

    static String key(String owner,String sensor,String physical) {
        return "color.v"+VERSION+"."+owner.length()+":"+owner+sensor.length()+":"+sensor+
                (physical==null?"-":"+"+physical);
    }
    private static double limit(double v,double n) {
        if (!Double.isFinite(v)) throw new IllegalArgumentException("数值无效");
        return Math.max(-n,Math.min(n,v));
    }

    static boolean safe(double[] m) {
        if (m.length!=9) return false;
        for (int i=0;i<9;i+=3) {
            double sum=m[i]+m[i+1]+m[i+2],norm=0;
            for (int j=0;j<3;j++) {
                if (Math.abs(m[i+j]-(i==3*j?1:0))>.36) return false;
                norm+=Math.abs(m[i+j]);
            }
            if (sum<.76 || sum>1.24 || norm>1.72) return false;
        }
        double det=m[0]*(m[4]*m[8]-m[5]*m[7])-m[1]*(m[3]*m[8]-m[5]*m[6])+m[2]*(m[3]*m[7]-m[4]*m[6]);
        return det>=.45 && det<=1.85;
    }

    double[] matrix() { return matrix==null?null:matrix.clone(); }
    double adjustment(int index) { return hsl[index]; }
    ColorCalibration enabled(boolean on) {
        return new ColorCalibration(source,label,timestamp,on,exposureEv,blacks,hsl,matrix,before,after);
    }
    boolean identity() {
        if (!enabled) return true;
        if (matrix!=null || exposureEv!=0 || blacks!=0) return false;
        for (double v:hsl) if (v!=0) return false;
        return true;
    }

    ColorCalibration residual() {
        return new ColorCalibration(source,label,timestamp,enabled,0,blacks,hsl,null,before,after);
    }

    String json() {
        return "{\"schema\":"+VERSION+",\"source\":\""+source+"\",\"label\":\""+
                label.replace("\\","\\\\").replace("\"","\\\"")+"\",\"timestamp\":"+timestamp+
                ",\"enabled\":"+enabled+",\"exposureEv\":"+exposureEv+",\"blacks\":"+blacks+
                ",\"hsl\":"+Arrays.toString(hsl)+",\"matrix\":"+Arrays.toString(matrix)+
                ",\"before\":"+before+",\"after\":"+after+"}";
    }

    private static double[] vector(Object v,int n) {
        List<?> a=(List<?>)v;
        if (a.size()!=n) throw new IllegalArgumentException();
        double[] out=new double[n];
        for (int i=0;i<n;i++) out[i]=((Number)a.get(i)).doubleValue();
        return out;
    }
    static ColorCalibration read(String json) {
        if (json==null || json.length()>4096) return null;
        try {
            Map<?,?> m=new BoundedJson(json).document();
            if (!Long.valueOf(VERSION).equals(m.get("schema"))) return null;
            return new ColorCalibration(Source.valueOf((String)m.get("source")),(String)m.get("label"),
                    (Long)m.get("timestamp"),(Boolean)m.get("enabled"),
                    ((Number)m.get("exposureEv")).doubleValue(),((Number)m.get("blacks")).doubleValue(),
                    vector(m.get("hsl"),24),m.get("matrix")==null?null:vector(m.get("matrix"),9),
                    ((Number)m.get("before")).doubleValue(),((Number)m.get("after")).doubleValue());
        } catch (RuntimeException invalid) { return null; }
    }
}
