package com.prismraw.camera;

import com.prismraw.camera.ExposurePriority.Preview;

/** Camera2 repeating exposure only. The input pair remains the capture target. */
final class SmoothExposure {
    private SmoothExposure() {}

    static Preview plan(int iso,long ns,double assist,long minTime,int maxIso,int maxBoost,
                        boolean fixedIso,int fps) {
        if (fps!=30 && fps!=60)
            return new Preview(iso,ns,assist,minTime,maxIso,maxBoost);

        // Leave 4% of each period for sensor timing. A stream can still impose
        // a longer frame duration. Never lengthen a short shutter for A-to-M aid.
        long time=Math.max(minTime,Math.min(ns,960_000_000L/fps));
        long frame=Math.max(time,1_000_000_000L/fps);
        double needed=iso*(double)ns*assist/time;
        // For ISO locks (including Dual ISO), spend ISP gain before borrowing
        // sensor gain on the finder. With auto ISO, spend sensor gain first.
        int gain=(int)Math.min(maxIso,Math.max(iso,Math.round(fixedIso ? needed*100/maxBoost : needed)));
        int boost=(int)Math.min(maxBoost,Math.max(100,Math.round(needed*100/gain)));
        return new Preview(gain,time,boost,frame);
    }

    // An old manual result may arrive after the user releases a lock. Some
    // physical results omit AE_MODE, so also check the originating request.
    static boolean current(boolean manual,int ev,Integer requestedAe,Integer reportedAe,
                           Integer requestedEv,Integer reportedEv) {
        if (manual) return (requestedAe==null || requestedAe==0) && (reportedAe==null || reportedAe==0);
        return (requestedAe==null || requestedAe!=0) && (reportedAe==null || reportedAe!=0) &&
                (requestedEv==null || requestedEv==ev) && (reportedEv==null || reportedEv==ev);
    }

    // A few HALs advertise post-RAW gain but return unity or no readback.
    // Disable it once per open, only after the *new* sensor pair has settled.
    static final class BoostCheck {
        private Preview last;
        private int misses;
        boolean disabled;

        boolean observe(Preview p,int iso,long time,int boost,boolean sameRequest) {
            if (last!=p) {
                last=p;
                misses=0;
            }
            if (disabled || !sameRequest || p.frameNs==0 || p.boost==100 ||
                    !p.matchesSensor(iso,time) || p.matches(iso,time,boost)) {
                misses=0;
                return false;
            }
            if (++misses<4) return false;
            disabled=true;
            return true;
        }
    }
}
