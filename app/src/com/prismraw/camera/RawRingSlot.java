package com.prismraw.camera;

import java.util.function.Predicate;

/** Camera worker only. Two retained images and a third reader buffer for replacement. */
final class RawRingSlot<I extends AutoCloseable,R> {
    static final long MAX_AGE_NS=250_000_000L;
    static final long MAX_EXPOSURE_NS=1_000_000_000L/30;
    static final long MAX_FRAME_BYTES=32L<<20;
    static final long INTERVAL_NS=100_000_000L;

    static final long ARMED_INTERVAL_NS=33_000_000L;

    static boolean fits(int width,int height,int depth,long maxHeap) {
        return depth==3 && width>0 && height>0 && 2L*width*height<=Math.min(MAX_FRAME_BYTES,maxHeap/12);
    }

    static boolean fresh(long sensor,long press,long now) {
        return sensor>0 && sensor<=press && press<=now && now-sensor<=MAX_AGE_NS;
    }

    // Compare both axes against the actual still request. A matching product can have
    // different gain, motion blur or clipping. Allow only small line-time quantization.
    static boolean exposure(int wantedIso,long wantedNs,int iso,long ns) {
        return wantedIso>0 && iso==wantedIso && wantedNs>0 && wantedNs<=MAX_EXPOSURE_NS &&
                ns>0 && ns<=MAX_EXPOSURE_NS && Math.abs(ns-wantedNs)<=Math.min(50_000L,wantedNs/100);
    }

    // Only for IDENTICAL manual request pairs and identical delivered preview/RAW pairs.
    // Some HALs quantize 3200 to 3193 and integrate in whole sensor lines.
    static boolean manual(int wantedIso,long wantedNs,int iso,long ns) {
        return iso>0 && wantedIso>0 && Math.abs(iso-wantedIso)*200L<=wantedIso &&
                wantedNs>0 && wantedNs<=MAX_EXPOSURE_NS && ns>0 && ns<=MAX_EXPOSURE_NS &&
                Math.abs(ns-wantedNs)<=Math.min(200_000L,wantedNs/100);
    }

    static final class Pair<I extends AutoCloseable,R> {
        final Object owner;
        final long timestamp;
        final I image;
        final R result;
        Pair(Object owner,long timestamp,I image,R result) {
            this.owner=owner;
            this.timestamp=timestamp;
            this.image=image;
            this.result=result;
        }
    }

    private Pair<I,R> newest, older;
    private long last;

    static void close(AutoCloseable image) {
        if (image!=null) try { image.close(); } catch (Exception ignored) {}
    }

    private static void release(Pair<?,?> pair) {
        if (pair!=null) close(pair.image);
    }

    void clear() {
        release(newest);
        release(older);
        newest=older=null;
    }

    boolean offer(Object owner,long ns,I image,R result) {
        if (owner==null || image==null || ns<=last) {
            close(image);
            return false;
        }
        Pair<I,R> next=new Pair<>(owner,ns,image,result);
        // Only a complete replacement may promote itself to the backup position.
        if (newest!=null && newest.result!=null) {
            release(older);
            older=newest;
        } else release(newest);
        newest=next;
        last=ns;
        return true;
    }

    boolean complete(Object owner,long ns,R result) {
        if (newest==null || newest.owner!=owner || newest.timestamp!=ns ||
                newest.result!=null || result==null) return false;
        newest=new Pair<>(owner,ns,newest.image,result);
        return true;
    }

    void expire(long now) {
        if (newest!=null && !fresh(newest.timestamp,now,now)) { release(newest); newest=null; }
        if (older!=null && !fresh(older.timestamp,now,now)) { release(older); older=null; }
    }

    Pair<I,R> take(long press,long now) {
        return take(press,now,pair->true);
    }

    Pair<I,R> take(long press,long now,Predicate<Pair<I,R>> matches) {
        try {
            while (newest!=null) {
                Pair<I,R> candidate=newest;
                boolean use=candidate.result!=null && fresh(candidate.timestamp,press,now) && matches.test(candidate);
                newest=older;
                older=null;
                if (use) return candidate;
                release(candidate);
            }
            return null;
        } finally {
            clear();
        }
    }
}
