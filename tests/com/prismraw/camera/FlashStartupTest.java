package com.prismraw.camera;

import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashStartupTest {
    public static void main(String[] args) {
        assert FlashSetup.cleanRestart(1,1200,1200,true,true);
        assert !FlashSetup.cleanRestart(2,1200,1200,true,true);
        assert !FlashSetup.cleanRestart(1,1200,1100,true,true);
        assert !FlashSetup.cleanRestart(1,1200,1200,false,true);
        assert !FlashSetup.cleanRestart(1,1200,1200,true,false);
        assert !FlashSetup.cleanRestart(1,-1,-1,true,true);
        Object a=new Object(),b=new Object(),link=new Object();
        long d=91756272,lead=183521355;
        FlashArm cold=new FlashArm("scan",b,1,"2",link,ns(15),64,55,66504000,8448000,d,lead);
        assert cold.ready(0,true,ns(15),64);
        assert !cold.matches(a,1,"2",link,ns(15),64,55);
        assert !cold.matches(b,1,"2",new Object(),ns(15),64,55);
        assert !cold.matches(b,2,"2",link,ns(15),64,55);
        assert !cold.preview(66504000,8448000,d+1,91760677);
        assert !cold.preview(66504000,8448000,d,91760677+Q);
        assert !cold.preview(66504000,8448001,d,91760677);
        assert FlashSetup.press(false,true,false,true,false)==FlashSetup.Press.ORDINARY;
        assert FlashSetup.press(true,false,true,false,false)==FlashSetup.Press.BLOCK;
        assert FlashSetup.press(true,true,true,false,false)==FlashSetup.Press.SCAN;
        assert FlashSetup.press(true,true,false,true,true)==FlashSetup.Press.BLOCK;
        // Only the live timing is shared between shots. No dry frame, focus or
        // optical outcome participates in the next press, even beyond 84 shots.
        long last=0;
        for (int i=0;i<100;i++) {
            long now=(10+i)*SECOND;
            assert cold.preview(66504000,8448000,d,91760677);
            assert !FlashArm.cooling(now,last);
            assert FlashSetup.press(true,true,false,cold.ready(0,true,ns(15),64),
                    FlashArm.cooling(now,last))==FlashSetup.Press.SYNC;
            FlashTiming plan=new FlashTiming(now+cold.lead,cold.exposure,cold.skew,cold.tick*Q);
            FlashGate permit=new FlashGate(now+SECOND,MANUAL_GAP);
            assert permit.consume(plan,plan.send,last);
            assert !permit.consume(plan,plan.send,last);
            last=plan.send+1_000_000;
        }
        System.out.println("FlashStartupTest passed");
    }
}
