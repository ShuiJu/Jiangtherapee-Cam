package com.prismraw.camera;

import java.util.*;

/** Deterministic search. A visit updates this model only after the closing dark frame passes. */
final class FlashScanPolicy {
    static final long Q=500_000L, SECOND=1_000_000_000L, GAP=2*SECOND, MANUAL_GAP=4_650_000_000L;
    static final int MAX=84;
    static final int[] GRID={8,15,20,24,30,40,60,125};
    static long ns(int divisor) { return SECOND/divisor; }
    static long frame(long e) { return Math.max(33_333_334L,e+25_000_000L); }

    /** Keep the finite search and its ordering even when only a narrow range is legal. */
    static long[] exposures(long min,long max,boolean matrix) {
        if (min<=0 || min>max) throw new IllegalArgumentException("没有可用的传感器曝光范围");
        return Arrays.stream(matrix?new int[]{8,15,24,30}:GRID)
                .mapToLong(n->Math.max(min,Math.min(max,ns(n)))).distinct().toArray();
    }
    static long frame(long e,long maxFrame) {
        if (e>maxFrame) throw new IllegalArgumentException("曝光超过最大帧时长");
        return Math.min(frame(e),maxFrame);
    }
    static int sensitivity(int preferred,int min,int max,boolean forceMinimum) {
        return forceMinimum ? min:Math.max(min,Math.min(max,preferred));
    }

    static long storageFloor(long planeBytes,boolean archive,boolean first,boolean scan,int recorded) {
        long mib=1024L*1024;
        long floor=(first?(archive?4096L:1024L):256L)*mib;
        int planes=archive && scan ? MAX+52-recorded:1;
        return Math.max(floor,256*mib+planes*planeBytes);
    }

    static final class Gate {
        static final int DISPATCH_SECONDS=400, DISARM_SECONDS=DISPATCH_SECONDS+12;
        final long start;
        volatile boolean open=true;
        int reserved,dry;
        volatile long token;
        Gate(long now) { start=now; }
        long left(long now) { return DISPATCH_SECONDS*SECOND-(now-start); }
        boolean armed(long now) { return open && now-start<DISARM_SECONDS*SECOND; }
        boolean current(long t) { return open && token==t; }
        boolean dispatchable(long t,long now,long checkpointStart) {
            return current(t) && left(now)>0 && now-checkpointStart<=3*SECOND;
        }
        synchronized boolean issue(long now,boolean sync) {
            if (!open || left(now)<=0 || (sync ? reserved>=MAX : dry>=52)) return false;
            if (sync) reserved++; else dry++;
            token++;
            return true;
        }
        synchronized void stop() { open=false; token++; }
    }

    static final class Bounds {
        final int lo,hi;
        final String skip;
        Bounds(long e,long s) {
            long c=(e+s)/2;
            lo=(int)Math.max(0,-Math.floorDiv(e-c-3_500_000L,Q));
            hi=(int)Math.min(100,Math.min(Math.floorDiv(c-1,Q),Math.floorDiv(c-s-FlashTiming.MARGIN,Q)));
            skip=e<=s+2*FlashTiming.MARGIN ? (e<=s ? "NO_COMMON_INTERVAL" : "NO_SAFE_OVERLAP") :
                    lo>hi ? "NO_TRANSPORT_SLOT" : null;
        }
        List<Integer> ticks(long req) {
            TreeSet<Integer> result=new TreeSet<>();
            if (skip!=null) return new ArrayList<>();
            int[] desired=req==ns(8) ? new int[]{lo,6,hi} : req==ns(15) ? new int[]{6,36,55} :
                    req==ns(30) ? new int[]{lo,6,22} : new int[]{lo,(lo+hi+1)/2,hi};
            for (int t:desired) result.add(Math.max(lo,Math.min(hi,t)));
            if (result.size()<3) result.add(lo);
            if (result.size()<3) result.add(hi);
            if (result.size()==2 && hi-lo>1) result.add((lo+hi+1)/2);
            return new ArrayList<>(result);
        }
    }

    static String timing(FlashTiming plan,long t,long e,long s,long l,long submit,long end) {
        if (plan==null || !plan.canSubmit(submit)) return "DEADLINE";
        if (submit<t+s || end<submit || end>t+e) return "USB_OUTSIDE_OVERLAP";
        if (submit+l<t+s+FlashTiming.MARGIN || submit+l>t+e-FlashTiming.MARGIN) return "PULSE_OUTSIDE_OVERLAP";
        return null;
    }

    static String decision(boolean cancelled,String status,int bytes,long submit,long end,
                           String issue,String optical) {
        if (cancelled) return "cancelled";
        if ("USB_ERROR".equals(status) || ("FIRED".equals(status) &&
                (bytes!=64 || submit<=0 || end<submit))) return "USB-error";
        if (!"FIRED".equals(status) || issue!=null || optical==null) return "timing-failed";
        return optical;
    }

    static final class Point {
        final int tick;
        int screen, n, full, visit;
        final List<String> ids=new ArrayList<>();
        Point(int t) { tick=t; }
        boolean eligible() { return screen==2 && n==0; }
        boolean confirmed() { return n==10 && full==10; }
        boolean passing() { return eligible() || confirmed(); }
    }

    static final class Speed {
        final long req;
        long e,s,duration;
        Bounds bounds;
        String skip;
        final TreeMap<Integer,Point> points=new TreeMap<>();
        Speed(long r) { req=r; }
        void measured(long actual,long skew,long frameNs) {
            e=actual; s=skew; duration=frameNs;
            bounds=new Bounds(e,s);
            skip=bounds.skip;
        }
        boolean tried() {
            for (Point p:points.values()) if (p.n>0) return true;
            return false;
        }
        List<List<Integer>> runs(boolean adjacent) {
            List<List<Integer>> out=new ArrayList<>();
            List<Integer> run=null;
            for (Point p:points.values()) {
                if (!p.passing()) { run=null; continue; }
                if (run==null || (adjacent && p.tick!=run.get(run.size()-1)+1)) {
                    run=new ArrayList<>();
                    out.add(run);
                }
                run.add(p.tick);
            }
            return out;
        }
        Point pick(boolean confirmed) {
            int seed=req==ns(8)?6:req==ns(15)?55:req==ns(30)?22:-1;
            Point best=null;
            int score=-1;
            for (List<Integer> run:runs(false)) for (int t:run) {
                Point p=points.get(t);
                if (confirmed!=p.confirmed()) continue;
                int dist=Math.abs(2*t-run.get(0)-run.get(run.size()-1));
                int value=(t==seed ? 10_000_000:0)+run.size()*30_000+(200-dist)*101+t;
                if (value>score) { best=p; score=value; }
            }
            return best;
        }
        List<Integer> neighbors(int winner) {
            List<Integer> out=new ArrayList<>();
            for (int t:new int[]{winner-1,winner+1})
                if (bounds.lo<=t && t<=bounds.hi && !points.containsKey(t)) out.add(t);
            return out;
        }
    }

    final List<Speed> grid=new ArrayList<>();
    FlashScanPolicy() { this(exposures(1,Long.MAX_VALUE,false)); }
    FlashScanPolicy(long[] times) { for (long t:times) grid.add(new Speed(t)); }
    static boolean faster(Speed a,Speed b) {
        return b==null || a.e<b.e || (a.e==b.e && a.req<b.req);
    }
    Speed fastest(boolean confirmed) {
        Speed result=null;
        for (Speed v:grid) if (v.pick(confirmed)!=null && faster(v,result)) result=v;
        return result;
    }
    Speed refine() {
        Speed fast=fastest(false), next=null;
        if (fast==null) return null;
        for (Speed v:grid) if (v.e>0 && v.e<fast.e && v.pick(false)==null &&
                (next==null || v.e>next.e)) next=v;
        if (next==null) return null;
        long req=fast.req==ns(60) && next.req==ns(125) ? ns(72) : (fast.req+next.req)/2;
        for (Speed v:grid) if (v.req==req) return null;
        Speed extra=new Speed(req);
        grid.add(extra);
        return extra;
    }
    Speed challenger(int blocks) {
        if (blocks>=3) return null;
        Speed winner=fastest(true), slow=grid.get(0);
        if (blocks==0) {
            if (grid.size()>1 && grid.get(1).pick(false)!=null) return grid.get(1);
            if (slow.pick(false)!=null) return slow;
        }
        if (blocks==2 && winner==null && slow.pick(false)!=null && !slow.tried()) return slow;
        for (boolean tried:new boolean[]{false,true}) {
            Speed best=null;
            for (Speed v:grid) if (v.tried()==tried && v.pick(false)!=null &&
                    (winner==null || v.e<winner.e) && faster(v,best)) best=v;
            if (best!=null) return best;
        }
        return winner!=null && winner.pick(false)!=null ? winner:null;
    }
}
