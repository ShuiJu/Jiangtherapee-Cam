package com.prismraw.camera;

import java.util.Objects;
import static com.prismraw.camera.FlashScanPolicy.*;

/** Immutable timing for one live route and USB link. Never retains a frame, scene or focus. */
final class FlashArm {
    final String runId;
    final Object owner,link;
    final String physical;
    final long revision,request,exposure,skew;
    final int iso,tick;
    final long duration,lead;

    FlashArm(String runId,Object owner,long revision,String physical,Object link,
             long request,int iso,int tick,long exposure,long skew,long duration,long lead) {
        this.runId=runId;
        this.owner=owner; this.revision=revision; this.physical=physical; this.link=link;
        this.request=request; this.iso=iso; this.tick=tick;
        this.exposure=exposure; this.skew=skew;
        this.duration=duration; this.lead=lead;
    }

    boolean valid() {
        Bounds range=new Bounds(exposure,skew);
        return request>0 && iso>0 && exposure>0 && Math.abs(request-exposure)<=Q &&
                skew>=0 && duration>=exposure && lead>0 &&
                range.skip==null && tick>=range.lo && tick<=range.hi;
    }

    // A and B are preview requests. Check cadence before dispatch, since the
    // callback for B can arrive after the send deadline on some cameras.
    boolean preview(long time,long readout,long frame,long spacing) {
        return time==exposure && readout==skew && frame==duration && spacing>0 &&
                Math.abs(lead-2*spacing)<=Q;
    }

    static boolean confirmed(String state,boolean restored,boolean pending,int full,double drift) {
        return "COMPLETED".equals(state) && restored && !pending && full==10 &&
                drift>=0 && drift<=FlashRawProfile.DRIFT;
    }

    boolean matches(Object session,long version,String active,Object usb,long time,int sensitivity,int offset) {
        return session!=null && session==owner && version==revision && Objects.equals(active,physical) &&
                usb!=null && usb==link && time==request && sensitivity==iso && offset==tick;
    }

    boolean ready(int mode,boolean manual,long time,int sensitivity) {
        return valid() && mode==0 && manual && time==request && sensitivity==iso;
    }

    static boolean cooling(long now,long last) { return MANUAL_GAP>0 && last>0 && now-last<MANUAL_GAP; }
}
