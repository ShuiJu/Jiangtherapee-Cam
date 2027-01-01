package com.prismraw.camera;

import static com.prismraw.camera.BurstArm.State.*;

public final class BurstArmTest {
    public static void main(String[] args) throws Exception {
        assert NightMemoryPlan.FRAMES==20;
        for (int invalid:new int[]{0,1,19,21}) {
            try { new BurstArm(11,invalid); throw new AssertionError("Night accepted "+invalid); }
            catch (IllegalArgumentException expected) {}
        }
        for (int mode:new int[]{10,11,12}) {
            BurstArm tap=new BurstArm(mode,20);
            assert tap.brackets()==(mode==12);
            assert tap.state()==IDLE;
            tap.begin(false,100);
            assert tap.state()==COMMITTED_COLLECTING && !tap.cancel(101);
            assert !tap.claimFusion(102);
            for (int i=1;i<=20;i++) tap.received(i,100+i);
            assert tap.claimFusion(121) && !tap.claimFusion(122);
            assert tap.finish(150).contains("framesAtRelease=0");
            assert tap.state()==IDLE;

            for (int n:new int[]{0,1,7,19,20}) {
                BurstArm hold=new BurstArm(mode,20);
                hold.begin(true,200);
                assert hold.state()==PRE_COLLECTING;
                for (int i=1;i<=n;i++) hold.received(i,200+i);
                assert hold.state()==(n==20 ? FULL_WAITING : PRE_COLLECTING);
                assert !hold.claimFusion(221);
                hold.received(n-1,222);
                hold.received(21,223);
                assert hold.collected()==n;
                assert hold.commit(300) && !hold.commit(301) && !hold.cancel(302);
                assert hold.collected()==n;
                for (int i=n+1;i<=20;i++) {
                    assert !hold.claimFusion(303);
                    hold.received(i,304+i);
                }
                assert hold.claimFusion(325) && hold.state()==FUSING;
                assert !hold.commit(326) && !hold.claimFusion(327);
                assert hold.finish(400).contains("framesAtRelease="+n+" ");

                // Focus-up, ACTION_CANCEL, pause, focus loss and route changes all retire the same arm.
                BurstArm cancel=new BurstArm(mode,20);
                cancel.begin(true,200);
                if (n>0) cancel.received(n,201);
                assert cancel.cancel(250) && !cancel.cancel(251);
                cancel.received(20,252);
                assert cancel.state()==CANCELLED && !cancel.commit(253) && !cancel.claimFusion(254);
                assert cancel.finish(0).contains("fusionStartAt=0 savedAt=0");
                assert cancel.state()==IDLE && !cancel.claimFusion(255);
            }
            for (int i=0;i<100;i++) {
                BurstArm race=new BurstArm(mode,20);
                race.begin(true,1);
                race.received(19,2);
                boolean[] claimed=new boolean[2];
                Thread release=new Thread(()->{ race.commit(3); claimed[0]=race.claimFusion(4); });
                release.start();
                race.received(20,3);
                claimed[1]=race.claimFusion(4);
                release.join();
                assert claimed[0]!=claimed[1];
            }
        }
        System.out.println("BurstArmTest passed");
    }
}
