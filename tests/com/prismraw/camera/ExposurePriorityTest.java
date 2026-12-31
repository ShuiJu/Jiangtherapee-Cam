package com.prismraw.camera;

import static com.prismraw.camera.ExposurePriority.*;

public final class ExposurePriorityTest {
    private static void check(int locks,boolean base,double ev,long time,int iso) {
        AutoExposure a=solve(locks,320,2000,base,640000,ev,500,8000,64,1000);
        assert a.shutterNs==time && a.iso==iso : a.shutterNs+" "+a.iso;
    }

    private static void softwareAuto() {
        AutoBoost check=new AutoBoost();
        for (int i=0;i<10;i++) {
            assert !check.observe(true,100,100);
            assert !check.observe(true,100,null);
            assert !check.observe(true,null,222);
            assert !check.observe(true,222,222);
            assert !check.observe(false,100,222);
        }
        for (int i=0;i<5;i++) assert !check.observe(true,100,222);
        assert !check.observe(true,100,100);
        for (int i=0;i<5;i++) assert !check.observe(true,100,240);
        assert check.observe(true,100,222);
        check.reset();
        assert !check.observe(true,100,222);

        // NX737J 74 mm: pay for the metered product at the sensor, including
        // when 1/16 s at maximum ISO would make the finder too dark.
        double meter=neutral(1550,33_113_277,222,0);
        for (int ev:new int[]{-1,0}) {
            AutoExposure target=solve(AUTO,100,1,0,meter,ev,73_341,30_000_000_000L,100,1594);
            assert target.iso==100 && target.shutterNs==Math.round(meter*Math.pow(2,ev)/100);
            Preview p=autoPreview(target.iso,target.shutterNs,73_341,1594);
            assert p.boost==100 && p.iso<=1594 && p.frameNs==0;
            assert (p.time>AutoExposure.PREVIEW_NS)==(ev==0);
            assert Math.abs(p.iso*(double)p.time/(target.iso*(double)target.shutterNs)-1)<.001;
        }
        Preview bright=autoPreview(100,4_000_000,73_341,1594);
        assert bright.iso==100 && bright.time==4_000_000 && bright.boost==100;
        Preview dark=autoPreview(1594,30_000_000_000L,73_341,1594);
        assert dark.iso==1594 && dark.time==125_000_000 && dark.boost==100;
    }

    public static void main(String[] args) {
        softwareAuto();
        long max=30_000_000_000L;
        assert AutoExposure.manualLimit(101_385_007_252L)==max;
        assert AutoExposure.manualLimit(max)==max;
        assert AutoExposure.manualLimit(983_669_549L)==983_669_549L;
        assert AutoExposure.timeLabel(max).equals("30.0 s");
        assert AutoExposure.timeLabel(max/2).equals("15.0 s");
        assert AutoExposure.timeLabel(999_999_999L).equals("1.0 s");
        assert AutoExposure.timeLabel(10_000_000L).equals("1/100 s");
        assert AutoExposure.sliderIso(0,64,3200)==64;
        assert AutoExposure.sliderIso(1000,100,1594)==1594;
        assert AutoExposure.sliderIso(334,100,6375)==400;
        Preview slow=new Preview(100,max,1,80_128,6375,3199);
        assert slow.time==62_500_000L && slow.iso<=6375 && slow.boost<=3199;
        assert Math.abs(neutral(slow.iso,slow.time,slow.boost,0)/(100.0*max)-1)<.001;
        Preview limited=new Preview(64,1_000_000_000,1,100_000,3200,100);
        assert limited.time==62_500_000L && limited.iso==1024 && limited.boost==100;
        double auto=neutral(1550,69_999_957L,518,0);
        Preview same=new Preview(1594,14_108_176L,auto/(1594*14_108_176.0),73_341,1594,3199);
        assert Math.abs(neutral(same.iso,same.time,same.boost,0)/auto-1)<.002;
        assert same.matches(1550,62_499_992L,same.boost-1);
        assert !same.matches(1550,62_499_992L,100);
        Preview delayed=new Preview(400,156_203_469L,1,80_128,6375,3199);
        assert !delayed.matches(400,62_499_951L,491);
        assert delayed.matches(400,62_499_951L,249);
        // With a frozen viewfinder multiplier, either manual axis still costs one stop.
        double aid=auto/(1594*14_108_176.0);
        for (Preview darker:new Preview[]{new Preview(797,14_108_176L,aid,73_341,1594,3199),
                new Preview(1594,7_054_088L,aid,73_341,1594,3199)}) {
            assert Math.abs(neutral(darker.iso,darker.time,darker.boost,0)/auto-.5)<.002;
        }
        Preview capped=new Preview(1594,max,aid,73_341,1594,3199);
        assert capped.iso==1594 && capped.boost==3199 && capped.time==AutoExposure.PREVIEW_NS;
        assert neutral(capped.iso,capped.time,capped.boost,0)<1594.0*max;
        // The incoming meter already has +1 EV and a 2x post-RAW boost.
        double meter=neutral(800,50_000_000,200,1);
        for (int target:new int[]{100,400,0}) {
            int axis=target==0 ? ISO : AUTO;
            int gain=target==0 ? 200 : target;
            AutoExposure low=solve(axis,200,1,target,meter,-1,80_128,max,100,6375);
            AutoExposure high=solve(axis,200,1,target,meter,1,80_128,max,100,6375);
            assert low.iso==gain && high.iso==gain && low.shutterNs==20_000_000_000L/gain;
            assert high.shutterNs==4*low.shutterNs;
        }
        assert solve(ISO,100,1,0,6e12,-1,80_128,max,100,6375).shutterNs==max/2;
        assert solve(ISO,100,1,0,6e12,1,80_128,max,100,6375).shutterNs==max;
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
        for (int lock:new int[]{AUTO,ISO,SHUTTER,MANUAL}) {
            AutoExposure selected=solve(lock,320,2000,400,640000,1,500,8000,64,1000);
            assert selected.iso==400 && selected.shutterNs==((lock&SHUTTER)==0 ? 3200 : 2000);
            AutoExposure restored=solve(lock,320,2000,0,640000,1,500,8000,64,1000);
            assert restored.iso==((lock&ISO)!=0 ? 320 : lock==SHUTTER ? 640 : 160);
        }
        assert solve(AUTO,320,2000,400,640000,0,500,8000,64,320).iso==64;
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
