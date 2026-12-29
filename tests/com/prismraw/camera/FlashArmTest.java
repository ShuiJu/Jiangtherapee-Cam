package com.prismraw.camera;

import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashArmTest {
    public static void main(String[] args) {
        Object owner=new Object(),link=new Object(),dry=new Object();
        long req=ns(15),measured=66_504_000L,skew=8_448_000L,lead=183_521_406L;
        assert FlashArm.confirmed("COMPLETED",true,false,10,1);
        assert !FlashArm.confirmed("NO_CONFIRMED_POINT",true,false,10,0);
        assert !FlashArm.confirmed("COMPLETED",false,false,10,0);
        assert !FlashArm.confirmed("COMPLETED",true,true,10,0);
        assert !FlashArm.confirmed("COMPLETED",true,false,9,0);
        assert !FlashArm.confirmed("COMPLETED",true,false,10,1.001);
        FlashArm a=new FlashArm("scan",owner,1,"2",link,req,64,55,measured,skew,91756272,lead,false);
        assert !a.ready(dry,0,true,req,64);
        assert !a.calibrate(dry,2,measured,skew,lead);
        assert !a.calibrate(dry,3,measured,skew+1,lead);
        assert !a.calibrate(dry,3,measured+1,skew,lead);
        assert !a.calibrate(dry,3,measured,skew,0);
        assert !new FlashArm("scan",owner,1,"2",link,req,64,100,measured,skew,91756272,lead,false)
                .calibrate(dry,3,measured,skew,lead);
        assert a.calibrate(dry,3,measured,skew,lead);
        assert a.ready(dry,0,true,req,64);
        for (int mode:new int[]{7,9,10,11,12}) assert !a.ready(dry,mode,true,req,64);
        assert !a.ready(new Object(),0,true,req,64);
        assert !a.ready(dry,0,false,req,64);
        assert !a.ready(dry,0,true,req+1,64);
        assert !a.ready(dry,0,true,req,65);
        assert a.matches(owner,1,"2",link,req,64,55);
        assert !a.matches(new Object(),1,"2",link,req,64,55);
        assert !a.matches(owner,2,"2",link,req,64,55);
        assert !a.matches(owner,1,"0",link,req,64,55);
        assert !a.matches(owner,1,null,link,req,64,55);
        assert !a.matches(owner,1,"2",null,req,64,55);
        assert !a.matches(owner,1,"2",new Object(),req,64,55);
        assert !a.matches(owner,1,"2",link,req+1,64,55);
        assert !a.matches(owner,1,"2",link,req,65,55);
        assert !a.matches(owner,1,"2",link,req,64,54);
        // NX737J logical 4 / active 0 and direct 0 must stay distinct.
        FlashArm logical=new FlashArm("scan4",owner,3,"0",link,ns(8),100,6,125000000,9221902,150000000,lead,false);
        assert logical.matches(owner,3,"0",link,ns(8),100,6);
        assert !logical.matches(new Object(),3,"0",link,ns(8),100,6);
        assert !logical.matches(owner,3,null,link,ns(8),100,6);
        FlashArm direct=new FlashArm("scan3",owner,4,null,link,ns(8),100,91,124999950,31829850,150000000,lead,false);
        assert direct.matches(owner,4,null,link,ns(8),100,91);
        assert direct.calibrate(dry,3,124999950,31829850,299970000);
        assert direct.ready(dry,0,true,ns(8),100);

        FlashTiming plan=new FlashTiming(10*SECOND,measured,skew,55*Q);
        long last=plan.send-MANUAL_GAP;
        assert FlashArm.cooling(plan.send-1,last);
        assert !FlashArm.cooling(plan.send,last);
        FlashGate permit=new FlashGate(12*SECOND,MANUAL_GAP);
        assert !permit.consume(plan,plan.send,last+1);
        assert permit.consume(plan,plan.send,last);
        assert !permit.consume(plan,plan.send,last);
        FlashGate cancelled=new FlashGate(12*SECOND,MANUAL_GAP);
        cancelled.cancel();
        assert !cancelled.consume(plan,plan.send,last);
        System.out.println("FlashArmTest passed");
    }
}
