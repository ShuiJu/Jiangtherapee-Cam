package com.prismraw.camera;

import java.util.Objects;
import static com.prismraw.camera.FlashScanPolicy.*;

/** One foreground Apply, automatic or explicit. Never a permission to send a packet. */
final class FlashArm {
    final String runId;
    final Object owner,link;
    final String physical;
    final long revision,request,exposure,skew;
    final int iso,tick;
    final long duration,lead;
    final boolean automatic;
    private Object baseline;

    FlashArm(String runId,Object owner,long revision,String physical,Object link,
             long request,int iso,int tick,long exposure,long skew,long duration,long lead,boolean automatic) {
        this.runId=runId;
        this.owner=owner; this.revision=revision; this.physical=physical; this.link=link;
        this.request=request; this.iso=iso; this.tick=tick;
        this.exposure=exposure; this.skew=skew;
        this.duration=duration; this.lead=lead; this.automatic=automatic;
    }

    boolean timing(long frame,long measuredLead) {
        return frame==duration && frame>=exposure && lead>0 && measuredLead>0 && Math.abs(lead-measuredLead)<=Q;
    }

    static boolean confirmed(String state,boolean restored,boolean pending,int full,double drift) {
        return "COMPLETED".equals(state) && restored && !pending && full==10 &&
                drift>=0 && drift<=FlashRawProfile.DRIFT;
    }

    boolean matches(Object session,long version,String active,Object usb,long time,int sensitivity,int offset) {
        return session!=null && session==owner && version==revision && Objects.equals(active,physical) &&
                usb!=null && usb==link && time==request && sensitivity==iso && offset==tick;
    }

    boolean calibrate(Object sample,int dry,long measured,long readout,long lead) {
        Bounds range=new Bounds(measured,readout);
        if (sample==null || dry!=3 || lead<=0 || measured!=exposure || readout!=skew ||
                range.skip!=null || tick<range.lo || tick>range.hi) return false;
        baseline=sample;
        return true;
    }

    boolean ready(Object sample,int mode,boolean manual,long time,int sensitivity) {
        return baseline!=null && sample==baseline && mode==0 && manual && time==request && sensitivity==iso;
    }

    static boolean cooling(long now,long last) { return last>0 && now-last<MANUAL_GAP; }
}
