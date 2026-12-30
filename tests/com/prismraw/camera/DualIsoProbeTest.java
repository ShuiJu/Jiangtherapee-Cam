package com.prismraw.camera;

import java.util.*;
import static com.prismraw.camera.DualIsoProbe.*;

public final class DualIsoProbeTest {
    private static final long SHORT=80128, PRACTICAL=8000000;

    private static Point point(int request,int iso,double sigma) {
        return new Point(request,iso,sigma,1,.005,0);
    }

    private static Result sweep(Reader reader) throws Exception {
        return DualIsoProbe.run(reader,100,6400,SHORT,60000000);
    }

    private static void edges() throws Exception {
        Set<String> samples=new HashSet<>();
        Result result=sweep((phase,iso,ns)->{
            int actual=iso==360 ? 359 : iso;
            samples.add(ns+"/"+actual);
            return point(iso,actual,actual<(ns==SHORT ? 359 : 400) ? .96 : .445);
        });
        assert result.iso==400 && result.drop==54;
        assert samples.contains(SHORT+"/359") && samples.contains(PRACTICAL+"/380")
                && samples.contains(PRACTICAL+"/400");
        assert sweep((p,i,n)->point(i,i,i<800 ? 1 : .6)).iso==800;
        assert sweep((p,i,n)->point(i,i,i<400 || n!=SHORT ? 1 : .45)).iso==0;
        assert sweep((p,i,n)->point(i,i,i<400 || n==SHORT ? 1 : .45)).iso==0;
        assert sweep((p,i,n)->point(i,i,i<400 ? 1 : .78)).iso==0;
        assert sweep((p,i,n)->point(i,i,i==400 ? .4 : 1)).iso==0;
        assert sweep((p,i,n)->point(i,i,i<400 || p.contains("反向") ? 1 : .45)).iso==0;
        assert sweep((p,i,n)->point(i,i-1,i<400 ? 1 : .45)).iso==0;
        assert sweep((p,i,n)->point(i,i,i<(n==SHORT ? 200 : 800) ? 1 : .45)).iso==0;
        for (double slope:new double[]{.0013,.0018})
            assert sweep((p,i,n)->point(i,i,.4+slope*i)).iso==0;
        assert sweep((p,i,n)->point(i,i/64*64,.5+i*.001)).iso==0;
        assert sweep((p,i,n)->new Point(i,i,i<400 ? 1 : .5,i<400 ? 1 : .45,0,0)).iso==0;
        assert sweep((p,i,n)->new Point(i,i,i<400 ? 1 : .5,1,0,i<400 ? 0 : .18)).iso==0;
        try {
            DualIsoProbe.run((p,i,n)->{ throw new AssertionError(); },100,800,SHORT,120000);
            throw new AssertionError("No practical exposure");
        } catch (IllegalArgumentException expected) {}
    }

    private static void spatial() throws Exception {
        Random rng=new Random(29);
        short[] a=new short[PIXELS],b=new short[PIXELS],smoothA=new short[PIXELS],smoothB=new short[PIXELS];
        for (int i=0;i<PIXELS;i++) {
            // Alternating row bias cancels only after per-phase row correction.
            int row=i/SIDE%2==0 ? 3 : -3;
            a[i]=(short)Math.round(64+row+rng.nextGaussian()*3);
            b[i]=(short)Math.round(64-row+rng.nextGaussian()*3);
            int left=i%SIDE<2 ? i : i-2;
            int above=i%(SIDE*SIDE)<2*SIDE ? i : i-2*SIDE;
            smoothA[i]=(short)Math.round((a[i]+a[left]+a[above])/3.0);
            smoothB[i]=(short)Math.round((b[i]+b[left]+b[above])/3.0);
        }
        a[100]=1023;
        Point plain=measure(320,320,a,b,64,1023);
        Point smooth=measure(400,400,smoothA,smoothB,64,1023);
        assert plain.clean() && Math.abs(plain.sigma-3)<.08;
        assert plain.cliff(smooth) && !plain.comparable(smooth);
        assert smooth.hf<.72 && smooth.rx>.12 && smooth.ry>.12;
        assert sweep((p,i,n)->i<400 ? new Point(i,i,plain.sigma,plain.hf,plain.rx,plain.ry) :
                new Point(i,i,smooth.sigma,smooth.hf,smooth.rx,smooth.ry)).iso==0;
        try {
            measure(320,320,a,b,50,1023);
            throw new AssertionError("Bright scene");
        } catch (IllegalArgumentException expected) {}
        try {
            measure(320,320,a,a,64,1023);
            throw new AssertionError("Repeated RAW");
        } catch (IllegalArgumentException expected) {}
    }

    private static void routes() {
        Map<String,String> prefs=new HashMap<>();
        String main=DualIsoStore.key("0","0",null);
        DualIsoStore first=new DualIsoStore(prefs,main,100,6400);
        assert !first.measured && first.target()==100;
        prefs.put(main,first.record(400,54,false));
        DualIsoStore result=new DualIsoStore(prefs,main,100,6400);
        assert result.measured && result.second==400 && result.target()==100;
        prefs.put(main,result.record(result.second,result.drop,true));
        assert new DualIsoStore(new HashMap<>(prefs),main,100,6400).target()==400;
        for (String other:new String[]{DualIsoStore.key("2","2",null),DualIsoStore.key("4","0",null),
                DualIsoStore.key("0","0","2"),DualIsoStore.key("0","0","null")})
            assert new DualIsoStore(prefs,other,64,6400).target()==64;
        assert new DualIsoStore(prefs,main,100,320).target()==100;
        for (String bad:new String[]{"none","400,24,1","400,99,2","400,xx,1","-1,50,1","400,50,1,"}) {
            prefs.put(main,bad);
            DualIsoStore invalid=new DualIsoStore(prefs,main,100,6400);
            assert invalid.target()==100 && invalid.second==0;
            assert invalid.measured=="none".equals(bad);
        }
        prefs.remove(main);
        assert !new DualIsoStore(prefs,main,100,6400).measured;
    }

    public static void main(String[] args) throws Exception {
        edges();
        spatial();
        routes();
        System.out.println("DualIsoProbeTest passed");
    }
}
