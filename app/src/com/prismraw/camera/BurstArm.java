package com.prismraw.camera;

/** One accepted shutter. UI decisions and paired RAW counts share one linearization point.
 * Only the camera worker may claim the complete set, and no queue or image lives here. */
final class BurstArm {
    enum State { IDLE, PRE_COLLECTING, FULL_WAITING, COMMITTED_COLLECTING, FUSING, CANCELLED }
    final int mode;
    volatile int target; // Includes any HDR requests added before submission.
    private State state=State.IDLE;
    private int frames;
    private long armAt,firstFrameAt,releaseAt,lastFrameAt,fusionStartAt;
    private int framesAtRelease;

    BurstArm(int mode,int count) {
        if (!CaptureUiPolicy.burst(mode) || count<=0 || mode==11 && count!=NightMemoryPlan.FRAMES)
            throw new IllegalArgumentException("Invalid burst target");
        this.mode=mode;
        target=count;
    }

    boolean brackets() { return mode==CaptureUiPolicy.NANO_HDR; }

    synchronized void begin(boolean held,long now) {
        if (state!=State.IDLE || armAt!=0) throw new IllegalStateException("Shutter already used");
        armAt=now;
        state=State.PRE_COLLECTING;
        if (!held) commit(now);
    }

    synchronized State state() { return state; }
    synchronized int collected() { return frames; }

    synchronized void received(int count,long now) {
        if (state!=State.PRE_COLLECTING && state!=State.COMMITTED_COLLECTING) return;
        if (count<=frames || count>target) return;
        if (frames==0) firstFrameAt=now;
        frames=count;
        if (frames==target) {
            lastFrameAt=now;
            if (state==State.PRE_COLLECTING) state=State.FULL_WAITING;
        }
    }

    synchronized boolean commit(long now) {
        if (state!=State.PRE_COLLECTING && state!=State.FULL_WAITING) return false;
        releaseAt=now;
        framesAtRelease=frames;
        state=State.COMMITTED_COLLECTING;
        return true;
    }

    synchronized boolean cancel(long now) {
        if (state!=State.PRE_COLLECTING && state!=State.FULL_WAITING) return false;
        releaseAt=now;
        framesAtRelease=frames;
        state=State.CANCELLED;
        return true;
    }

    synchronized boolean claimFusion(long now) {
        if (state!=State.COMMITTED_COLLECTING || frames!=target) return false;
        state=State.FUSING;
        fusionStartAt=now;
        return true;
    }

    synchronized String finish(long savedAt) {
        String timing="state="+state+" target="+target+" armAt="+armAt+" firstFrameAt="+firstFrameAt+
                " releaseAt="+releaseAt+" framesAtRelease="+framesAtRelease+" lastFrameAt="+lastFrameAt+
                " fusionStartAt="+fusionStartAt+" savedAt="+savedAt;
        state=State.IDLE;
        return timing;
    }
}
