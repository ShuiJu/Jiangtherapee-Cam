package com.prismraw.camera;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/** Paired dark frames only. All comparisons use delivered sensor gains, not request labels. */
final class DualIsoProbe {
    interface Reader {
        Point read(String phase,int iso,long ns) throws Exception;
    }

    static final class Result {
        final int iso,drop;
        final String message;

        Result(int iso,int drop,String message) {
            this.iso=iso;
            this.drop=drop;
            this.message=message;
        }
    }

    static final class Point {
        final int request,iso;
        final double sigma,hf,rx,ry;
        private final double[] tiles;
        private final double floor;

        Point(int request,int iso,double sigma,double hf,double rx,double ry) {
            this(request,iso,sigma,hf,rx,ry,null,0);
        }

        private Point(int request,int iso,double sigma,double hf,double rx,double ry,double[] tiles,double floor) {
            this.request=request;
            this.iso=iso;
            this.sigma=sigma;
            this.hf=hf;
            this.rx=rx;
            this.ry=ry;
            this.tiles=tiles;
            this.floor=floor;
        }

        // A near-white temporal difference has similar HH and LL power. Check
        // both axes separately too, so directional filtering cannot average out.
        boolean clean() {
            return hf>=.72 && hf<=1.40 && Math.abs(rx)<.12 && Math.abs(ry)<.12;
        }

        boolean comparable(Point other) {
            return clean() && other.clean() && Math.abs(hf-other.hf)<.18 &&
                    Math.abs(rx-other.rx)<.07 && Math.abs(ry-other.ry)<.07;
        }

        boolean repeats(Point other) {
            return iso==other.iso && comparable(other) && Math.abs(other.sigma/sigma-1)<.12;
        }

        boolean cliff(Point high) {
            if (high.iso<=iso || !(high.sigma<=.75*sigma && high.sigma/high.iso<=.72*sigma/iso))
                return false;
            // Shading gain can vary across a dark sensor. Demand a drop at the
            // SAME sites instead of requiring identical noise centre to edge.
            if (tiles==null || high.tiles==null) return tiles==high.tiles;
            int supporting=0;
            for (int i=0;i<TILES;i++) if (tiles[i]>0 && high.tiles[i]>0 && high.tiles[i]<=.8*tiles[i])
                supporting++;
            return supporting>=7;
        }
    }

    static final int SIDE=128, TILES=9, PIXELS=SIDE*SIDE*TILES;

    private static double median(double[] values) {
        Arrays.sort(values);
        return values[values.length/2];
    }

    // Difference the same sites, remove per-row offsets separately for each
    // Bayer phase, then measure same-colour neighbours and 2x2 Haar bands.
    // Tile medians keep isolated hot pixels and partial row defects out.
    static Point measure(int request,int iso,short[] a,short[] b,double black,int white) {
        double[] sigma=new double[TILES],hf=new double[TILES],rx=new double[TILES],ry=new double[TILES];
        double[] signal=new double[TILES];
        double[] d=new double[SIDE*SIDE];
        int zeros=0;
        for (int t=0;t<TILES;t++) {
            double energy=0,horizontal=0,vertical=0,high=0,low=0,sum=0;
            for (int y=0;y<SIDE;y++) for (int phase=0;phase<2;phase++) {
                int row=y*SIDE+phase;
                double mean=0;
                for (int x=0;x<SIDE;x+=2) {
                    int i=t*SIDE*SIDE+row+x;
                    int u=a[i]&65535,v=b[i]&65535;
                    if (u==0) zeros++;
                    if (v==0) zeros++;
                    sum+=u+v;
                    mean+=d[row+x]=u-v;
                }
                mean/=SIDE/2;
                for (int x=0;x<SIDE;x+=2) {
                    int i=row+x;
                    double v=d[i]-=mean;
                    energy+=v*v;
                    if (x>=2) horizontal+=v*d[i-2];
                    if (y>=2) vertical+=v*d[i-2*SIDE];
                    if (x>=2 && y>=2) {
                        double same=v+d[i-2*SIDE-2],cross=d[i-2]+d[i-2*SIDE];
                        high+=(same-cross)*(same-cross);
                        low+=(same+cross)*(same+cross);
                    }
                }
            }
            signal[t]=sum/(2*SIDE*SIDE)-black;
            sigma[t]=Math.sqrt(energy/(2*SIDE*(SIDE-2)));
            hf[t]=high/low;
            rx[t]=horizontal/energy;
            ry[t]=vertical/energy;
        }
        double level=median(signal),noise=median(sigma.clone());
        if (!(Math.abs(level)<=Math.max(2,(white-black)*.003)))
            throw new IllegalArgumentException("暗场过亮或黑电平异常，请完全遮住镜头后重测");
        if (!(noise>0))
            throw new IllegalArgumentException("RAW 噪声不稳定，请遮住镜头并保持静止");
        return new Point(request,iso,noise,median(hf),median(rx),median(ry),sigma,zeros/(2.0*PIXELS));
    }

    private static Result reject(String reason) {
        return new Result(0,0,reason+"，仅保留最低 ISO");
    }

    private static List<Integer> steps(int min,int max) {
        List<Integer> steps=new ArrayList<>();
        steps.add(min);
        // Conventional third-stop anchors independent of the lens minimum.
        for (double stop=100.0/128;stop<max;stop*=2) {
            for (double scale:new double[]{1,1.25,1.6}) {
                long iso=Math.round(stop*scale);
                if (iso>steps.get(steps.size()-1) && iso<max) steps.add((int)iso);
            }
        }
        steps.add(max);
        return steps;
    }

    private static final class Edge {
        final Point before,after;
        Edge(Point before,Point after) { this.before=before; this.after=after; }
    }

    private static Edge coarse(Reader reader,List<Integer> steps,long ns,String phase) throws Exception {
        Point previous=null;
        for (int iso:steps) {
            Point p=reader.read(phase,iso,ns);
            // Leave room for noise growth between the coarse stops.
            if (previous!=null && p.iso>previous.iso && p.sigma<.85*previous.sigma)
                return new Edge(previous,p);
            previous=p;
        }
        return null;
    }

    private static Edge refine(Reader reader,Edge edge,long ns,String phase) throws Exception {
        Point p=edge.before;
        int start=p.request,end=edge.after.request;
        for (int i=1;i<=4;i++) {
            int iso=start+(int)Math.round((end-start)*(i/4.0));
            if (iso<=p.request) continue;
            Point next=reader.read(phase,iso,ns);
            if (p.cliff(next)) return new Edge(p,next);
            p=next;
        }
        return null;
    }

    static Result run(Reader reader,int min,int max,long shortest,long longest) throws Exception {
        long practical=Math.min(longest,Math.max(8_000_000L,shortest*4));
        if (min<=0 || min>=max || shortest<=0 || practical<1_000_000 || practical<2*shortest)
            throw new IllegalArgumentException("此镜头没有足够的模拟 ISO 或快门范围");
        List<Integer> stops=steps(min,max);
        Edge shortBand=coarse(reader,stops,shortest,"短曝光粗扫");
        Edge shortEdge=shortBand==null ? null : refine(reader,shortBand,shortest,"短曝光细测");
        Edge longBand=coarse(reader,stops,practical,"实用快门复核");
        if (shortEdge==null || longBand==null) return reject("两种快门下未同时检测到噪声骤降");
        Edge longEdge=refine(reader,longBand,practical,"实用快门细测");
        if (longEdge==null || Math.abs(Math.log(shortEdge.after.iso/(double)longEdge.after.iso))>Math.log(1.35))
            return reject("切换点未通过双快门复核");
        if (shortEdge.before.floor>.20 || shortEdge.after.floor>.20 ||
                longEdge.before.floor>.20 || longEdge.after.floor>.20)
            return reject("暗部零值过多，无法排除黑位截断");
        if (!shortEdge.before.comparable(shortEdge.after) || !longEdge.before.comparable(longEdge.after))
            return reject("高频或相邻像素相关性异常，疑似空间降噪");

        // Use the first conventional stop covering BOTH edges, never a gain
        // inferred by rounding. Confirm its exact readback at both shutters.
        int target=Math.max(shortBand.after.request,longBand.after.request);
        Point fast=null,slow=null;
        for (int stop:stops) {
            if (stop<target) continue;
            if (stop>target*1.30) break;
            fast=reader.read("确认锁定档位",stop,shortest);
            slow=reader.read("确认锁定档位",stop,practical);
            if (fast.iso==stop && slow.iso==stop) break;
        }
        if (fast==null || fast.iso!=fast.request || slow.iso!=slow.request)
            return reject("相机无法精确锁定候选 ISO");
        int iso=fast.iso;
        int drop=100;
        for (int i=0;i<2;i++) {
            Edge edge=i==0 ? longEdge : shortEdge;
            long ns=i==0 ? practical : shortest;
            Point high=i==0 ? slow : fast;
            Point low=edge.before;
            if (!low.cliff(high) || !low.comparable(high)) return reject("候选档位的降噪幅度或高频细节不足");
            // A single anomalous gain code is not a low-noise plateau.
            int above=(int)Math.min(max,Math.ceil(iso*1.06));
            if (above==iso && edge.after.iso>=iso) return reject("模拟增益范围不足以验证低噪区间");
            if (above>iso) {
                Point neighbour=reader.read("检查低噪区间",above,ns);
                if (neighbour.iso<=iso || neighbour.sigma>high.sigma*1.20 || !high.comparable(neighbour))
                    return reject("未检测到稳定的低噪区间");
            }
            Point reverseHigh=reader.read("反向复测",iso,ns);
            Point reverseLow=reader.read("反向复测",low.request,ns);
            if (!high.repeats(reverseHigh) || !low.repeats(reverseLow) ||
                    !reverseLow.cliff(reverseHigh) || !reverseLow.comparable(reverseHigh))
                return reject("正反向测量结果不一致");
            if (i==0) drop=(int)Math.round(100*(1-Math.max(high.sigma/low.sigma,
                    reverseHigh.sigma/reverseLow.sigma)));
        }
        return new Result(iso,drop,"实用快门下噪声下降 "+drop+"%，已解锁第二档 ISO · "+iso);
    }
}
