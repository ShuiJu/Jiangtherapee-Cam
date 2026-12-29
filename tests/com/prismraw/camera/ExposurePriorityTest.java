package com.prismraw.camera;

import static com.prismraw.camera.ExposurePriority.*;

public final class ExposurePriorityTest {
    private static void check(int locks,boolean base,double ev,long time,int iso) {
        AutoExposure a=solve(locks,320,2000,base,640000,ev,500,8000,64,1000);
        assert a.shutterNs==time && a.iso==iso : a.shutterNs+" "+a.iso;
    }

    public static void main(String[] args) {
        check(AUTO,false,0,8000,80);
        check(AUTO,false,-1,5000,64);
        check(ISO,false,1,4000,320);
        check(ISO,false,-4,500,320);
        check(ISO,false,4,8000,320);
        check(SHUTTER,false,-1,2000,160);
        check(SHUTTER,false,4,2000,1000);
        check(SHUTTER,false,-4,2000,64);
        check(MANUAL,false,2,2000,320);
        check(AUTO,true,1,8000,64);
        check(SHUTTER,true,2,2000,64);
        assert automatic(ISO,false) && automatic(SHUTTER,false) && automatic(AUTO,true);
        assert !automatic(MANUAL,false) && !automatic(SHUTTER,true);
        int[] preview={0x707070,0x707070,0x707070,0xffffff};
        assert correction(preview,112,1,ExposureMetering.STANDARD)>0;
        assert correction(preview,112,1,ExposureMetering.STRICT)<correction(preview,112,1,ExposureMetering.HIGHLIGHT);
        int[] dim={0x141414,0x141414};
        double metered=brightness(dim);
        assert correction(dim,metered,0,ExposureMetering.STANDARD)==0;
        assert correction(dim,metered,-1,ExposureMetering.STANDARD)<0;
        assert correction(preview,metered,0,ExposureMetering.STANDARD)<0;
        for (int axis:new int[]{ISO,SHUTTER}) {
            AutoExposure target=new AutoExposure(2000,320);
            MeteredCapture.Limits b=constrain(axis,target,new MeteredCapture.Limits(500,8000,64,1000,800));
            ExposureMetering.Search search=new ExposureMetering.Search(b.minTime,b.maxTime,b.minIso,b.maxIso);
            AutoExposure first=search.start(target);
            assert first.iso==320 && first.shutterNs==2000;
            search.observe(1996,321,false);
            AutoExposure next=search.next(1);
            assert axis==ISO ? next.iso==320 && next.shutterNs<2000 : next.iso<320 && next.shutterNs==2000;
        }
    }
}
