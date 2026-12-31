package com.prismraw.camera;

import static com.prismraw.camera.ExposurePriority.*;
import static com.prismraw.camera.SmoothExposure.*;

public final class SmoothExposureTest {
    private static final long SECOND=1_000_000_000L;

    private static void timing() {
        for (int fps:new int[]{30,60}) {
            long cap=fps==30 ? 32_000_000L : 16_000_000L;
            for (long ns:new long[]{80_128,cap-1,cap,cap+1,SECOND,30*SECOND}) {
                for (boolean fixed:new boolean[]{false,true}) {
                    Preview p=plan(100,ns,1,80_128,6375,3199,fixed,fps);
                    assert p.time==Math.min(cap,ns) && p.frameNs==SECOND/fps;
                    assert p.time<=p.frameNs && p.iso>=100 && p.iso<=6375;
                    assert p.boost>=100 && p.boost<=3199;
                    if (ns<=cap) assert p.iso==100 && p.boost==100;
                    double ratio=neutral(p.iso,p.time,p.boost,0)/(100.0*ns);
                    assert Math.abs(1-ratio)<.006 : ratio;
                }
            }
        }
        // A slow sensor outranks the rate hint. A bad policy input falls back.
        Preview slow=plan(200,SECOND,1,40_000_000,3200,100,false,60);
        assert slow.time==40_000_000 && slow.frameNs==slow.time;
        Preview original=new Preview(100,SECOND,1,80_128,6375,3199);
        for (int fps:new int[]{0,-1,24,120}) {
            Preview p=plan(100,SECOND,1,80_128,6375,3199,true,fps);
            assert p.frameNs==0 && p.time==AutoExposure.PREVIEW_NS;
            assert p.iso==original.iso && p.boost==original.boost;
        }
    }

    private static void gain() {
        Preview iso=plan(400,64_000_000,1,80_128,3200,800,true,60);
        assert iso.time==16_000_000 && iso.iso==400 && iso.boost==400;
        Preview shutter=plan(400,64_000_000,1,80_128,3200,800,false,60);
        assert shutter.iso==1600 && shutter.boost==100;
        Preview both=plan(400,256_000_000,1,80_128,3200,800,false,60);
        assert both.iso==3200 && both.boost==200;
        Preview residual=plan(400,256_000_000,1,80_128,3200,800,true,60);
        assert residual.iso==800 && residual.boost==800;
        Preview noIsp=plan(400,64_000_000,1,80_128,3200,100,true,60);
        assert noIsp.iso==1600 && noIsp.boost==100;
        Preview capped=plan(1594,30*SECOND,1,73_341,1594,3199,true,60);
        assert capped.time==16_000_000 && capped.iso==1594 && capped.boost==3199;
        assert neutral(capped.iso,capped.time,capped.boost,0)<1594.0*30*SECOND;
        // A-to-M assist changes brightness without extending a short shutter.
        double auto=neutral(1550,69_999_957,518,0);
        double assist=auto/(1594*14_108_176.0);
        for (int gain:new int[]{1594,797}) {
            Preview p=plan(gain,14_108_176,assist,73_341,1594,3199,true,60);
            assert p.time==14_108_176;
            assert Math.abs(neutral(p.iso,p.time,p.boost,0)/auto-gain/1594.0)<.002;
        }
    }

    private static void feedback() {
        int[] grey={0x525252,0x525252};
        // Half the intended sensor product is about 82 instead of 112 after gamma.
        assert correction(grey,112,0,ExposureMetering.STANDARD,.5)==0;
        assert correction(grey,112,1,ExposureMetering.STANDARD,.5)>.65;
        assert correction(grey,112,-1,ExposureMetering.STANDARD,.5)<-.65;
        int[] peak={0x505050,0x505050,0x505050,0xb00000};
        assert correction(peak,112,1,ExposureMetering.STANDARD,.5)>0;
        assert correction(peak,112,1,ExposureMetering.STRICT,.5)<0;
        assert correction(peak,112,1,ExposureMetering.HIGHLIGHT,.5)==0;
        for (ExposureMetering m:ExposureMetering.values())
            assert correction(peak,112,1,m,1)==correction(peak,112,1,m);
        int[] white={0xffffff};
        assert correction(white,112,3,ExposureMetering.STRICT,2)<0;
    }

    private static void readback() {
        assert current(false,2,1,1,2,2);
        assert current(false,-2,1,null,-2,null);
        assert !current(false,0,0,null,0,null);
        assert !current(false,0,1,0,0,0);
        assert !current(false,2,1,1,1,2);
        assert !current(false,2,1,1,2,1);
        assert current(true,2,0,0,0,0);
        assert !current(true,2,1,null,2,null);
        assert !current(true,2,0,1,2,2);
        Preview p=plan(400,64_000_000,1,80_128,3200,800,true,60);
        BoostCheck check=new BoostCheck();
        for (int i=0;i<8;i++) {
            assert !check.observe(p,400,32_000_000,100,true);
            assert !check.observe(p,400,p.time,100,false);
        }
        for (int i=0;i<3;i++) assert !check.observe(p,400,p.time,100,true);
        p=plan(400,64_000_000,1,80_128,3200,800,true,60);
        for (int i=0;i<3;i++) assert !check.observe(p,400,p.time,100,true);
        assert !check.observe(p,395,p.time-10_000,398,true);
        for (int i=0;i<3;i++) assert !check.observe(p,400,p.time,100,true);
        assert !check.disabled && check.observe(p,400,p.time,100,true) && check.disabled;
        for (int i=0;i<8;i++) assert !check.observe(p,400,p.time,100,true);
    }

    private static void stillIsolation() {
        for (int target:new int[]{0,100,400}) {
            for (int locks:new int[]{ISO,SHUTTER,MANUAL}) {
                for (int ev=-2;ev<=2;ev++) {
                    AutoExposure still=solve(locks,200,SECOND,target,200.0*SECOND,ev,
                            80_128,30*SECOND,100,6375);
                    int iso=still.iso;
                    long time=still.shutterNs;
                    Preview p=plan(iso,time,1,80_128,6375,3199,target!=0 || (locks&ISO)!=0,60);
                    assert p.time<time && still.shutterNs==time && still.iso==iso;
                    if ((locks&SHUTTER)!=0) assert time==SECOND;
                    if (target!=0) assert iso==target;
                    else if ((locks&ISO)!=0) assert iso==200;
                    int effective=target==0 ? locks : locks|ISO;
                    MeteredCapture.Limits bounds=constrain(effective,still,
                            new MeteredCapture.Limits(80_128,30*SECOND,100,6375,3200));
                    assert bounds.maxTime==time && bounds.maxIso==iso;
                    if ((effective&ISO)!=0) assert bounds.minIso==iso;
                    if ((effective&SHUTTER)!=0) assert bounds.minTime==time;
                }
            }
        }
    }

    public static void main(String[] args) {
        timing();
        gain();
        feedback();
        readback();
        stillIsolation();
    }
}
