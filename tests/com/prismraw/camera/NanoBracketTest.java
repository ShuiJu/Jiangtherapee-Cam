package com.prismraw.camera;

import java.util.*;

public class NanoBracketTest {
    public static void main(String[] args) {
        int[] scene=new int[2000];
        NanoBracket dark=new NanoBracket(scene);
        if (!dark.plan(40_000_000,100,100_000,1_000_000_000,64).isEmpty()) throw new AssertionError();
        Arrays.fill(scene,0x888888);
        if (!new NanoBracket(scene).plan(40_000_000,100,100_000,40_000_000,64).isEmpty()) throw new AssertionError();
        Arrays.fill(scene,0,800,0x202020);
        Arrays.fill(scene,1900,2000,0xffffff);
        NanoBracket b=new NanoBracket(scene);
        List<NanoBracket.Step> off=b.plan(20_000_000,200,100_000,40_000_000,64);
        List<NanoBracket.Step> on=b.plan(20_000_000,200,100_000,1_000_000_000,64);
        if (off.size()!=3 || off.get(2).ns!=40_000_000 || on.get(2).ns!=640_000_000 ||
                off.get(1).ns!=625_000 || off.get(1).iso!=200) throw new AssertionError();
        List<NanoBracket.Step> floor=b.plan(100_000,3200,100_000,100_000,64);
        if (floor.size()!=2 || floor.get(1).iso!=100 || floor.get(1).ns!=100_000) throw new AssertionError();
        if (!b.plan(100_000,64,100_000,100_000,64).isEmpty()) throw new AssertionError();
        System.out.println("NanoBracketTest passed");
    }
}
