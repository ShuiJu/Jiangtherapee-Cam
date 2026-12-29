package com.prismraw.camera;

import java.util.*;

/** Deterministic search. A visit updates this model only after the closing dark frame passes. */
final class FlashScanPolicy {
    static final long Q=500_000L, SECOND=1_000_000_000L, GAP=2*SECOND, MANUAL_GAP=0L;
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
        int clamp(int tick) { return Math.max(lo,Math.min(hi,tick)); }
    }

    // Overlap camera preparation only. Estimate reservation-to-submit at L=0
    // from the quickest timed burst in this visit, leaving two frames and
    // the whole USB scheduling window for jitter. FlashGate still enforces GAP.
    static long preRoll(long pipeline,long frame,long latency) {
        return Math.min(GAP/2,Math.max(0,pipeline-latency-2*frame-FlashTiming.MARGIN));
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
        boolean confirmed() { return n==TRIALS && full==TRIALS; }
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
            // Screening stops on the first 2/2 pair.
            for (Point p:points.values()) if (confirmed?p.confirmed():p.eligible()) return p;
            return null;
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
    static final int BLOCKS=3, TRIALS=10;
    static int dryCount(boolean confirm) { return confirm?3:2; }
    static final String SEARCH="stop-ladder-v1";

    interface Session {
        void begin(Speed v,boolean confirm) throws Exception;
        Result fire(int tick,int trial) throws Exception;
        int closeVisit() throws Exception; // returns the visit ID only after a stable dark frame
    }
    static final class Result {
        final String id;
        final boolean full;
        Result(String id,boolean full) { this.id=id; this.full=full; }
    }

    private boolean illuminated;
    private int blocks;

    private void screen(Session session,Speed v,int... seeds) throws Exception {
        session.begin(v,false);
        if (v.skip!=null) return;
        Map<Integer,Point> pending=new LinkedHashMap<>();
        for (int seed:seeds) {
            int tick=v.bounds.clamp(seed);
            if (pending.containsKey(tick) || v.points.containsKey(tick)) continue;
            Point p=new Point(tick);
            pending.put(tick,p);
            for (int trial=1;trial<=2;trial++) {
                if (!session.fire(tick,trial).full) break;
                p.screen++;
            }
            if (p.eligible()) break;
        }
        session.closeVisit();
        v.points.putAll(pending);
        for (Point p:pending.values()) if (p.screen>0) illuminated=true;
    }

    private boolean confirm(Session session,Speed v) throws Exception {
        Point p=v.pick(false);
        session.begin(v,true);
        List<String> ids=new ArrayList<>();
        int full=0;
        for (int trial=1;trial<=TRIALS;trial++) {
            Result shot=session.fire(p.tick,trial);
            ids.add(shot.id);
            if (!shot.full) break;
            full++;
        }
        p.visit=session.closeVisit();
        p.ids.addAll(ids);
        p.n=ids.size();
        p.full=full;
        blocks++;
        return p.confirmed();
    }

    // Aim one stop faster. Near the geometric limit use the fastest
    // remaining plausible request. Q allows for Camera2 exposure rounding.
    Speed fasterProbe(Speed from) {
        Speed next=null;
        for (Speed v:grid) {
            if (v.req>=from.req || new Bounds(v.req+Q,from.s).skip!=null) continue;
            if (next==null || Math.abs(2*v.req-from.req)<Math.abs(2*next.req-from.req)) next=v;
        }
        return next;
    }

    String scan(Session session) throws Exception {
        Speed slow=grid.get(0);
        Speed anchor=grid.get(Math.min(1,grid.size()-1));
        // Legacy 27.5 ms and 3 ms controls are hypotheses, never evidence.
        // Project only a passing delay into a faster shutter's measured range.
        if (anchor!=slow) {
            screen(session,anchor,55,6);
            Speed v=anchor;
            while (v.pick(false)!=null) {
                Speed next=fasterProbe(v);
                if (next==null) break;
                screen(session,next,v.pick(false).tick);
                v=next;
            }
            Speed candidate;
            while (blocks<BLOCKS-1 && (candidate=fastest(false))!=null)
                if (confirm(session,candidate)) return "COMPLETED";
        }

        // Reserve a block for the widest window. Try a different delay after
        // a failed block, without ever retrying a rejected point.
        int[] seeds=anchor==slow ? new int[]{55,6,100,0} : new int[]{6,100,0};
        while (blocks<BLOCKS) {
            screen(session,slow,seeds);
            if (slow.pick(false)==null) break;
            if (confirm(session,slow)) return "COMPLETED";
            boolean remaining=false;
            for (int seed:seeds) if (!slow.points.containsKey(slow.bounds.clamp(seed))) remaining=true;
            if (!remaining) break;
        }
        if (!illuminated) return anchor.skip!=null && slow.skip!=null ? "UNSAFE_TIMING" : "CONTROL_FAILED";
        return "NO_CONFIRMED_POINT";
    }
}
