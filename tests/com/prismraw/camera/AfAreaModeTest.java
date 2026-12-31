package com.prismraw.camera;

import static com.prismraw.camera.AfAreaMode.*;
import static com.prismraw.camera.PointAfController.*;

public final class AfAreaModeTest {
    private static void check(boolean ok) { if (!ok) throw new AssertionError(); }
    public static void main(String[] args) {
        check(load(null)==WIDE_AUTO && load("bad")==WIDE_AUTO && load(3)==WIDE_AUTO);
        check(WIDE_AUTO.initial(0,0,4000,3000,4f/3)==null);
        for (AfAreaMode area:values()) {
            check(load(area.name())==area);
            int side=area==CENTER_SPOT ? 360 : 900;
            Region center=area.initial(20,30,4020,3030,4f/3);
            if (area!=WIDE_AUTO) check(center.size==side && center.left==2020-side/2 && center.top==1530-side/2);
            Region moved=Region.fromTap(20,30,4020,3030,.75f,.25f,4f/3,area.fraction);
            check(moved.left==3020-side/2 && moved.top==780-side/2 && moved.size==side);
            Region edge=Region.fromTap(20,30,4020,3030,0,1,4f/3,area.fraction);
            check(edge.left==20 && edge.top+edge.size==3030);
            Region crop=Region.fromTap(0,0,4000,3000,.5f,.5f,16f/9,area.fraction);
            check(crop.size==(area==CENTER_SPOT ? 270 : 675));
            PointAfController control=new PointAfController();
            Selection tap=control.select(area,1,moved,continuous(true,true),0);
            check(tap.continuous() && tap.mode==Mode.CONTINUOUS_PICTURE && control.tracking().fixedDiopters==null);
        }
        check(continuous(false,true)==Mode.CONTINUOUS_VIDEO && continuous(false,false)==Mode.OFF);
        for (float bad:new float[]{0,-1,Float.NaN,1.1f}) {
            try { Region.centered(0,0,100,100,1,bad); throw new AssertionError(); }
            catch (IllegalArgumentException expected) {}
        }
        System.out.println("AfAreaModeTest passed");
    }
}
