package com.prismraw.camera;

import java.io.IOException;
import java.util.*;
import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashScanPolicyTest {
    static class Rig implements Session {
        final List<Long> visits=new ArrayList<>();
        final long skew;
        Speed active;
        boolean confirming;
        int fires;
        Rig(long skew) { this.skew=skew; }

        public void begin(Speed v,boolean confirm) {
            visits.add(v.req);
            active=v;
            confirming=confirm;
            v.measured(v.req,skew,frame(v.req));
        }
        boolean full(int tick,int trial) { return true; }
        public Result fire(int tick,int trial) {
            assert active.skip==null && active.bounds.clamp(tick)==tick;
            return new Result("shot_"+(++fires),full(tick,trial));
        }
        public int closeVisit() throws IOException { return visits.size(); }
    }

    public static void main(String[] args) throws Exception {
        // Follow a shorter successful control, project at the hardware limit,
        // skip 1/125 without a visit and stop as soon as 1/60 is confirmed.
        Rig fast=new Rig(9_221_902) {
            boolean full(int tick,int trial) { return tick<=6; }
        };
        FlashScanPolicy policy=new FlashScanPolicy();
        assert "COMPLETED".equals(policy.scan(fast));
        assert fast.visits.equals(Arrays.asList(ns(15),ns(30),ns(60),ns(60)));
        assert fast.fires==17 && policy.fastest(true).pick(true).tick==5;
        assert policy.grid.get(1).points.get(6).eligible();

        // A tenth-shot miss invalidates the entire block. Try a distinct
        // wide-window offset if the short delay is also cut off.
        Rig jitter=new Rig(31_829_850) {
            boolean full(int tick,int trial) {
                if (active.req==ns(15)) return trial<10;
                return active.req==ns(8) && tick>6;
            }
        };
        policy=new FlashScanPolicy();
        assert "COMPLETED".equals(policy.scan(jitter));
        assert jitter.visits.equals(Arrays.asList(ns(15),ns(24),ns(15),ns(8),ns(8)));
        Point rejected=policy.grid.get(1).points.get(32);
        assert rejected.n==10 && rejected.full==9 && !rejected.passing();
        assert policy.fastest(true).pick(true).tick==91;

        Rig unsafe=new Rig(9_221_902);
        policy=new FlashScanPolicy(new long[]{10_000_000});
        assert "UNSAFE_TIMING".equals(policy.scan(unsafe)) && unsafe.fires==0;

        Rig dark=new Rig(15_559_157) {
            boolean full(int tick,int trial) { return false; }
        };
        assert "CONTROL_FAILED".equals(new FlashScanPolicy().scan(dark));
        assert dark.fires==5 && dark.visits.size()==2;

        Rig drift=new Rig(8_490_000) {
            public int closeVisit() throws IOException {
                if (confirming) throw new IOException("drift");
                return super.closeVisit();
            }
        };
        policy=new FlashScanPolicy(new long[]{ns(15)});
        try { policy.scan(drift); throw new AssertionError("accepted drift"); }
        catch (IOException expected) { assert drift.fires==12 && policy.fastest(true)==null; }

        Rig fallback=new Rig(8_490_000) {
            boolean full(int tick,int trial) { return !confirming || tick==6; }
        };
        policy=new FlashScanPolicy(new long[]{ns(15)});
        assert "COMPLETED".equals(policy.scan(fallback));
        assert fallback.fires==15 && policy.fastest(true).pick(true).tick==6;
        System.out.println("FlashScanPolicyTest passed");
    }
}
