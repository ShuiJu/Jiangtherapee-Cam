package com.prismraw.camera;

import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashStartupTest {
    public static void main(String[] args) {
        FlashSetup startup=new FlashSetup();
        assert FlashSetup.cleanRestart(1,1200,1200,true,true);
        assert !FlashSetup.cleanRestart(2,1200,1200,true,true);
        assert !FlashSetup.cleanRestart(1,1200,1100,true,true);
        assert !FlashSetup.cleanRestart(1,1200,1200,false,true);
        assert !FlashSetup.cleanRestart(1,1200,1200,true,false);
        assert !FlashSetup.cleanRestart(1,-1,-1,true,true);
        Object a=new Object(),b=new Object(),link=new Object(),dry=new Object();
        assert !startup.eligible(null,1,0,true,true);
        assert !startup.eligible(a,1,0,false,true);
        assert !startup.eligible(a,1,0,true,false);
        for (int mode=1;mode<=12;mode++) assert !startup.eligible(a,1,mode,true,true);
        assert startup.eligible(a,1,0,true,true);
        startup.used(a,1);
        assert !startup.eligible(a,1,0,true,true);
        assert startup.eligible(b,1,0,true,true) && startup.eligible(a,2,0,true,true);
        startup.disconnected=true;
        startup.reset();
        assert !startup.eligible(b,1,0,true,true);
        assert new FlashSetup().eligible(b,1,0,true,true);
        long d=91756272,lead=183521355;
        FlashArm cold=new FlashArm("scan",b,1,"2",link,ns(15),64,55,66504000,8448000,d,lead,true);
        assert cold.automatic && !cold.ready(dry,0,true,ns(15),64);
        assert !cold.timing(d+1,lead) && !cold.timing(d,lead-Q-1) && !cold.timing(d,lead+Q+1);
        assert cold.timing(d,lead+Q) && cold.timing(d,lead-Q);
        assert cold.calibrate(dry,3,66504000,8448000,lead+51);
        assert cold.ready(dry,0,true,ns(15),64);
        assert !cold.matches(a,1,"2",link,ns(15),64,55);
        assert !cold.matches(b,1,"2",new Object(),ns(15),64,55);
        assert !cold.matches(b,2,"2",link,ns(15),64,55);
        System.out.println("FlashStartupTest passed");
    }
}
