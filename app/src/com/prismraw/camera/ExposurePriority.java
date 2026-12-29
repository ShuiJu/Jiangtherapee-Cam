package com.prismraw.camera;

/** User locks are independent of Camera2 AE_MODE. A single lock requires software AE. */
final class ExposurePriority {
    static final int AUTO=0, ISO=1, SHUTTER=2, MANUAL=ISO|SHUTTER;

    static boolean automatic(int locks,boolean base) {
        return (locks&SHUTTER)==0 || (locks&ISO)==0 && !base;
    }

    static AutoExposure solve(int locks,int iso,long time,boolean base,double metered,double ev,
                              long minTime,long maxTime,int minIso,int maxIso) {
        double target=metered*Math.pow(2,ev);
        int sensitivity=base ? minIso : Math.max(minIso,Math.min(maxIso,iso));
        boolean fixed=base || (locks&ISO)!=0;
        if ((locks&SHUTTER)==0) time=Math.round(target/(fixed?sensitivity:minIso));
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
        double change=ev+2.2*Math.log(reference/brightness(pixels))/Math.log(2);
        if (mode!=ExposureMetering.STANDARD) {
            int peak=0;
            for (int p:pixels) peak=Math.max(peak,Math.max((p>>16)&255,Math.max((p>>8)&255,p&255)));
            double limit=mode==ExposureMetering.STRICT ? 224 : 244;
            change=Math.min(change,2.2*Math.log(limit/Math.max(1,peak))/Math.log(2));
        }
        return Math.abs(change)<.075 ? 0 : Math.max(-2,Math.min(2,.7*change));
    }

    // A protected shot can search down from the compensated meter target.
    // Keep the locked axis fixed throughout every probe and the final request.
    static MeteredCapture.Limits constrain(int locks,AutoExposure target,MeteredCapture.Limits bounds) {
        if (locks==ISO)
            return new MeteredCapture.Limits(bounds.minTime,target.shutterNs,target.iso,target.iso,bounds.analogMaximum);
        if (locks==SHUTTER)
            return new MeteredCapture.Limits(target.shutterNs,target.shutterNs,bounds.minIso,target.iso,bounds.analogMaximum);
        return bounds;
    }
}
