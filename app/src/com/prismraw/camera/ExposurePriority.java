package com.prismraw.camera;

/** User locks are independent of Camera2 AE_MODE. A single lock requires software AE. */
final class ExposurePriority {
    static final int AUTO=0, ISO=1, SHUTTER=2, MANUAL=ISO|SHUTTER;

    static boolean automatic(int locks,boolean base) {
        return (locks&SHUTTER)==0 || (locks&ISO)==0 && !base;
    }

    static double neutral(int iso,long time,int boost,double appliedEv) {
        return iso*(double)time*(boost/100.0)/Math.pow(2,appliedEv);
    }

    // Only the repeating stream trades integration time for gain. Prefer ISP boost
    // so a fixed sensor gain is retained on cameras with post-RAW control.
    static final class Preview {
        final int iso,boost;
        final long time,frameNs;
        Preview(int gain,long ns,double assist,long minTime,int maxIso,int maxBoost) {
            frameNs=0;
            double desired=ns*assist;
            time=Math.min(Math.max(minTime,AutoExposure.PREVIEW_NS),Math.round(desired));
            double ratio=desired/time;
            iso=(int)Math.min(maxIso,Math.max(gain,Math.round(gain*ratio*100/maxBoost)));
            boost=(int)Math.max(100,Math.min(maxBoost,Math.round(ratio*100*gain/iso)));
        }

        Preview(int iso,long time,int boost,long frameNs) {
            this.iso=iso;
            this.time=time;
            this.boost=boost;
            this.frameNs=frameNs;
        }

        boolean matchesSensor(int deliveredIso,long deliveredTime) {
            return Math.abs(deliveredIso-iso)<=Math.max(2,iso*.04) &&
                    Math.abs(deliveredTime-time)<=Math.max(50000,time*.04);
        }

        boolean matches(int deliveredIso,long deliveredTime,int deliveredBoost) {
            return matchesSensor(deliveredIso,deliveredTime) && Math.abs(deliveredBoost-boost)<=Math.max(2,boost*.03);
        }
    }

    static AutoExposure solve(int locks,int iso,long time,boolean base,double metered,double ev,
                              long minTime,long maxTime,int minIso,int maxIso) {
        return solve(locks,iso,time,base ? minIso : 0,metered,ev,minTime,maxTime,minIso,maxIso);
    }

    static AutoExposure solve(int locks,int iso,long time,int targetIso,double metered,double ev,
                              long minTime,long maxTime,int minIso,int maxIso) {
        double target=metered*Math.pow(2,ev);
        int sensitivity=targetIso==0 ? Math.max(minIso,Math.min(maxIso,iso)) :
                targetIso<minIso || targetIso>maxIso ? minIso : targetIso;
        boolean fixed=targetIso!=0 || (locks&ISO)!=0;
        if ((locks&SHUTTER)==0) {
            // Keep negative compensation usable when even the longest legal
            // shutter cannot achieve the meter's neutral brightness.
            if (fixed) target=Math.min(metered,maxTime*(double)sensitivity)*Math.pow(2,ev);
            time=Math.round(target/(fixed?sensitivity:minIso));
        }
        time=Math.max(minTime,Math.min(maxTime,time));
        if (!fixed) sensitivity=(int)Math.max(minIso,Math.min(maxIso,Math.round(target/time)));
        return new AutoExposure(time,sensitivity);
    }

    // The preview is tone mapped. Estimate a correction in stops, then bound the
    // feedback step. Only the capture-time RAW scan can certify white-level safety.
    static double brightness(int[] pixels) {
        double sum=0;
        for (int p:pixels) {
            int r=(p>>16)&255,g=(p>>8)&255,b=p&255;
            sum+=Math.log(5+.2126*r+.7152*g+.0722*b);
        }
        return Math.max(1,Math.exp(sum/pixels.length)-5);
    }

    static double correction(int[] pixels,double reference,double ev,ExposureMetering mode) {
        return correction(pixels,reference,ev,mode,1);
    }

    // A gain-limited finder can look safe even when the longer still would clip.
    // Project both the average and the peak back to the still exposure. Never
    // relax the highlight guard on the strength of a brighter finder.
    static double correction(int[] pixels,double reference,double ev,ExposureMetering mode,double previewRatio) {
        double shift=Math.log(previewRatio)/Math.log(2);
        double change=ev+shift+2.2*Math.log(reference/brightness(pixels))/Math.log(2);
        if (mode!=ExposureMetering.STANDARD) {
            int peak=0;
            for (int p:pixels) peak=Math.max(peak,Math.max((p>>16)&255,Math.max((p>>8)&255,p&255)));
            double limit=mode==ExposureMetering.STRICT ? 224 : 244;
            change=Math.min(change,Math.min(0,shift)+2.2*Math.log(limit/Math.max(1,peak))/Math.log(2));
        }
        return Math.abs(change)<.075 ? 0 : Math.max(-2,Math.min(2,.7*change));
    }

    // A protected shot can search down from the compensated meter target.
    // Keep the locked axis fixed throughout every probe and the final request.
    static MeteredCapture.Limits constrain(int locks,AutoExposure target,MeteredCapture.Limits bounds) {
        if (locks==MANUAL)
            return new MeteredCapture.Limits(target.shutterNs,target.shutterNs,target.iso,target.iso,bounds.analogMaximum);
        if (locks==ISO)
            return new MeteredCapture.Limits(bounds.minTime,target.shutterNs,target.iso,target.iso,bounds.analogMaximum);
        if (locks==SHUTTER)
            return new MeteredCapture.Limits(target.shutterNs,target.shutterNs,bounds.minIso,target.iso,bounds.analogMaximum);
        return bounds;
    }
}
