package com.prismraw.camera;

import java.nio.ByteBuffer;
import java.util.Arrays;
import java.util.Base64;
import java.util.Locale;
import java.util.Map;

/** Image-free RAW probe evidence. Channel indices always follow RawHighlightMeter.Channel. */
final class RawClipping {
    static final String KEY="rawClippingView";
    static final String[] NAMES={"红 R","绿 G1（红行）","绿 G2（蓝行）","蓝 B"};

    static boolean enabled(Map<String,?> prefs) { return Boolean.TRUE.equals(prefs.get(KEY)); }

    static String availability(boolean enabled,ExposureMetering.Options options,int mode,
                               boolean jpeg,String refusal) {
        if (!enabled) return "未开启通道裁切图，新的测量不会记录位置";
        if (mode==7 || mode==11) return "夜景使用独立曝光流程，不进行 RAW 高光探测";
        if (mode==9) return "厂商多帧模式使用独立曝光流程，不进行 RAW 高光探测";
        if (jpeg) return "仅拍摄 JPEG，无法测量 RAW 裁切";
        if (options.mode==ExposureMetering.STANDARD)
            return options.forceBaseIso ? "标准模式仅锁定指定 ISO，不进行 RAW 高光探测" :
                    "标准模式不进行 RAW 高光探测，请选择高光优先或严格高光保护";
        if (refusal!=null) return refusal;
        return "下次拍摄时记录 RAW 探测帧的裁切位置";
    }

    static String percent(double fraction) {
        if (!Double.isFinite(fraction)) return "无感光点";
        if (fraction==0) return "0%";
        if (fraction==1) return "100%";
        if (fraction<1e-6) return "<0.0001%";
        if (fraction>1-1e-6) return ">99.9999%";
        return String.format(Locale.CHINA,"%.4f%%",fraction*100);
    }

    static final class Black {
        final boolean dynamic;
        final float[] levels;
        Black(float[] levels,boolean dynamic) { this.levels=levels; this.dynamic=dynamic; }

        static Black from(RawLayout.Cfa sensor,int white,float[] pattern,boolean dynamic) {
            if (pattern==null || pattern.length!=4) return null;
            float[] channels=new float[4];
            for (int i=0;i<4;i++) {
                float value=pattern[i];
                if (!Float.isFinite(value) || value<0 || value>=white) return null;
                channels[i^sensor.redPhase]=value;
            }
            return new Black(channels,dynamic);
        }
    }

    static final class Grid {
        static final int COLUMNS=64, ROWS=48;
        final int width,height,cols,rows;
        private final int[] hits;

        Grid(int width,int height) {
            check(width>0 && height>0 && (long)width*height<=Integer.MAX_VALUE);
            this.width=width; this.height=height;
            cols=Math.min(width,COLUMNS); rows=Math.min(height,ROWS);
            hits=new int[cols*rows*4];
        }

        // Called only for clipped sites. The scanner already resolved the physical Bayer lane.
        void hit(int x,int y,int channel) {
            int cell=(int)((long)y*rows/height)*cols+(int)((long)x*cols/width);
            hits[4*cell+channel]++;
        }

        int count(int cell,int channel) {
            int i=4*cell;
            return channel<0 ? hits[i]+hits[i+1]+hits[i+2]+hits[i+3] : hits[i+channel];
        }

        int max(int channel) {
            int peak=0;
            for (int i=0;i<cols*rows;i++) peak=Math.max(peak,count(i,channel));
            return peak;
        }

        // Sparse, ordered (unsigned 16-bit slot, signed positive 32-bit count), big endian.
        String encode() {
            int used=0;
            for (int value:hits) if (value!=0) used++;
            ByteBuffer data=ByteBuffer.allocate(6*used);
            for (int i=0;i<hits.length;i++) if (hits[i]!=0) data.putShort((short)i).putInt(hits[i]);
            return Base64.getEncoder().encodeToString(data.array());
        }

        private static long sites(int cell,int size,int divisions,int parity) {
            // Inverse of floor(x * divisions / size). Count just the specified Bayer parity.
            long start=((long)cell*size+divisions-1)/divisions;
            long end=((long)(cell+1)*size+divisions-1)/divisions;
            return (end+1-parity)/2-(start+1-parity)/2;
        }

        void decode(String text,RawLayout.Cfa cfa,long[] samples,long[] clips) {
            check(text.length()%8==0 && text.length()<=hits.length*8);
            ByteBuffer data=ByteBuffer.wrap(Base64.getDecoder().decode(text));
            check(data.remaining()%6==0 && data.remaining()*4==text.length()*3);
            long[] sums=new long[4];
            int previous=-1;
            while (data.hasRemaining()) {
                int i=data.getShort()&65535, n=data.getInt();
                check(i>previous && i<hits.length && n>0);
                int lane=i%4, phase=cfa.redPhase^lane;
                long capacity=sites(i/4%cols,width,cols,phase&1)*sites(i/4/cols,height,rows,phase>>1);
                check(n<=capacity);
                hits[i]=n;
                sums[lane]+=n;
                previous=i;
            }
            for (int lane=0;lane<4;lane++) {
                int phase=cfa.redPhase^lane;
                check(samples[lane]==sites(0,width,1,phase&1)*sites(0,height,1,phase>>1));
            }
            check(Arrays.equals(sums,clips));
        }
    }

    // The extension contains only enums, numbers, booleans and Base64. Keep it out of
    // embedded DNG metadata and per-burst text diagnostics.
    static String extension(int probe,RawHighlightMeter.Stats stats,Black black) {
        Grid g=stats.grid;
        if (g==null) return null;
        return "{\"version\":1,\"probe\":"+probe+",\"width\":"+g.width+",\"height\":"+g.height+
                ",\"cfa\":\""+stats.cfa+"\""+(black==null ? "" :
                ",\"black\":"+Arrays.toString(black.levels)+",\"dynamicBlack\":"+black.dynamic)+
                ",\"cells\":\""+g.encode()+"\"}";
    }

    static void check(boolean valid) {
        if (!valid) throw new IllegalArgumentException("Invalid clipping data");
    }

    final ExposureMetering policy;
    final int white,rank,index,probes,iso;
    final long exposureNs,recordedMs,total,clipped;
    final boolean winner;
    final String failure;
    private final long[] sites,hits;
    final Grid grid;
    final Black black;
    final RawLayout.Cfa cfa;

    RawClipping(ExposureMetering policy,int white,int rank,int index,int probes,boolean winner,
                long exposureNs,int iso,long recordedMs,String failure,long[] sites,long[] hits,
                Grid grid,Black black,RawLayout.Cfa cfa) {
        this.policy=policy; this.white=white; this.rank=rank; this.index=index; this.probes=probes;
        this.winner=winner; this.exposureNs=exposureNs; this.iso=iso; this.recordedMs=recordedMs;
        this.failure=failure; this.sites=sites; this.hits=hits; this.grid=grid; this.black=black; this.cfa=cfa;
        long n=0,c=0;
        for (int i=0;i<4;i++) {
            check(sites[i]>=0 && sites[i]<=Integer.MAX_VALUE && hits[i]>=0 && hits[i]<=sites[i]);
            n+=sites[i]; c+=hits[i];
        }
        check(n>0 && n<=Integer.MAX_VALUE && white>0 && white<=65535 && rank>=0 && rank<=white);
        total=n; clipped=c;
        check(!winner || c<=allowed());
        check((c>allowed())==(rank==white));
    }

    long allowed() { return policy.allowedClipped(total); }
    double fraction(int i) { return sites[i]==0 ? Double.NaN : hits[i]/(double)sites[i]; }
    String channel(int i) {
        return NAMES[i]+"   "+hits[i]+" / "+sites[i]+"   "+percent(fraction(i));
    }
    String summary() {
        String text=policy.label+(policy==ExposureMetering.HIGHLIGHT ? "（0.01%，向下取整）" : "")+
                "\n全部有效感光点合计允许 "+allowed()+" 个达到白电平"+
                "\n"+CameraAdvice.highlight(clipped,total,rank,white)+(rank==0 ? " · 码值余量不可用" : "")+
                "\n白电平 "+white+" · 排序码值 "+rank;
        if (exposureNs>0 && iso>0) text+="\n实测 "+CameraAdvice.exposure(exposureNs,iso);
        if (cfa!=null) text+="\n有效区起点排列 "+cfa;
        if (black==null) return text+"\n黑电平不可用";
        return text+"\n"+(black.dynamic ? "动态" : "固定")+"黑电平（R / G1 / G2 / B）\n"+
                String.format(Locale.CHINA,"%.2f / %.2f / %.2f / %.2f",
                        black.levels[0],black.levels[1],black.levels[2],black.levels[3]);
    }
}
