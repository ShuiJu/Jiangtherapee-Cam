package com.prismraw.camera;

import static com.prismraw.camera.ShutterArm.Source.*;
import static com.prismraw.camera.PointAfController.*;

public final class ShutterArmTest {
    public static void main(String[] args) {
        ShutterArm a=new ShutterArm();
        assert a.begin(SCREEN,100);
        assert !a.hold(299) && !a.armed();
        assert a.release(SCREEN) && !a.release(SCREEN);
        assert !a.hold(300);
        assert a.begin(SCREEN,400) && !a.begin(FOCUS,410);
        assert a.hold(600) && a.armed() && !a.hold(601);
        assert !a.release(FOCUS) && a.armed();
        assert a.release(SCREEN) && !a.armed();
        assert a.begin(FOCUS,700) && !a.begin(FOCUS,800);
        assert a.hold(900) && !a.release(FOCUS) && !a.armed();
        assert a.begin(FOCUS,1000) && a.hold(1250);
        assert !a.camera(1) && a.armed();
        assert a.camera(0) && !a.armed() && !a.release(FOCUS);
        assert a.camera(0) && !a.camera(2);
        assert a.begin(SCREEN,1500) && a.camera(0) && !a.release(SCREEN);
        for (ShutterArm.Source source:ShutterArm.Source.values()) {
            assert a.begin(source,2000);
            a.cancel();
            assert !a.hold(2200) && !a.release(source);
            assert a.begin(source,2500) && a.hold(2700);
            a.cancel();
            assert !a.armed() && !a.release(source);
        }

        PointAfController af=new PointAfController();
        Object owner=new Object();
        Region region=Region.fromTap(0,0,4000,3000,.5f,.5f,4f/3);
        for (Mode mode:new Mode[]{Mode.CONTINUOUS_PICTURE,Mode.CONTINUOUS_VIDEO}) {
            Selection point=af.select(owner,1,region,mode,5);
            assert af.tracking().selection==point && af.tracking().fixedDiopters==null;
            assert af.observe(owner,1,point,5,Event.PASSIVE_FOCUSED,true,2f);
            assert af.state()==State.SEARCHING;
            assert af.observe(owner,1,point,6,Event.PASSIVE_FOCUSED,false,2f);
            assert af.state()==State.FOCUSED;
            Capture shot=af.tracking();
            assert shot.selection==point && shot.selection.mode==mode && shot.fixedDiopters==null;
            assert af.observe(owner,1,point,7,Event.SCANNING,true,3f);
            assert af.state()==State.SEARCHING && af.tracking().selection==point;
        }
        af.select(owner,1,region,Mode.AUTO,8);
        assert af.tracking()==null;
        af.clear();
        assert af.tracking()==null;
        System.out.println("ShutterArmTest passed");
    }
}
