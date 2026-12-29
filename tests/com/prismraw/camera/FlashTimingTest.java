package com.prismraw.camera;

import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashTimingTest {
    public static void main(String[] args) throws Exception {
        long t=10*SECOND,e=41_641_000,s=8_448_000,l=31*Q;
        FlashTiming p=new FlashTiming(t,e,s,l);
        assert p.send==t+9_544_500 && p.latest==p.send+1_000_000;
        assert !p.canSchedule(p.send+1) && !p.canSubmit(p.latest+1);
        assert timing(p,t,e,s,l,p.send,p.send+900000)==null;
        assert timing(p,t+1000000,e,s,l,p.send,t+e+1000001)!=null;
        assert timing(p,t+2000000,e,s,l,p.send,p.send+900000)!=null;
        assert timing(p,t,e,s,l,p.send,t+e+1)!=null;
        assert new Bounds(e,s).hi==31 && new Bounds(s+7000000,s).lo==0;
        assert "NO_COMMON_INTERVAL".equals(new Bounds(s,s).skip);
        assert "NO_SAFE_OVERLAP".equals(new Bounds(s+2000000,s).skip);
        assert "NO_TRANSPORT_SLOT".equals(new Bounds(s+3000000,s).skip);
        System.out.println("FlashTimingTest passed");
    }
}
