package com.prismraw.camera;

import java.util.*;
import static com.prismraw.camera.CaptureBudget.*;
import static com.prismraw.camera.CameraAdvice.*;
import static com.prismraw.camera.RawOutputCatalog.*;
import static com.prismraw.camera.CameraTopology.*;
import static com.prismraw.camera.PointAfController.State.*;

public final class CameraAdviceTest {
    private static final class Store implements ExposureMetering.Options.Store, Preferences {
        final Map<String,Object> values=new HashMap<>();
        int edits;
        public Map<String,?> read(){return values;}
        public void write(String key,String mode,String iso,boolean locked) {
            edits++;
            values.put(key,mode);
            values.put(iso,locked);
        }
        public void put(String key,String id){values.put(key,id);}
        public String get(String key){return (String)values.get(key);}
    }

    public static void main(String[] args) {
        assert af(SEARCHING,true,false).contains("追焦");
        assert !af(FOCUSED,true,false).equals(af(FOCUSED,false,false));
        assert af(UNFOCUSED,true,false).equals("未合焦");
        assert af(IDLE,false,true).equals("手动对焦");
        assert af(IDLE,false,false).contains("不支持");
        Store store=new Store();
        ExposureMetering.Options normal=ExposureMetering.Options.load(store);
        assert !active(normal) && blocked(normal,11,true,true,false,Path.DUAL_GAIN,false,false)==null;
        for (ExposureMetering m:ExposureMetering.values()) {
            for (boolean lock:new boolean[]{false,true}) {
                new ExposureMetering.Options(m.name(),lock).save(store);
                ExposureMetering.Options o=ExposureMetering.Options.load(store);
                assert o.mode==m && o.forceBaseIso==lock;
                for (int mode:new int[]{10,11}) {
                    assert blocked(o,mode,false,false,true,Path.REGULAR,true,true)==null;
                    assert (blocked(o,mode,false,false,true,Path.REGULAR,true,false)!=null)==lock;
                    assert (blocked(o,mode,false,false,false,Path.REGULAR,true,true)!=null)==active(o);
                }
                assert (blocked(o,0,true,false,true,Path.REGULAR,true,true)==null)==(m==ExposureMetering.STANDARD);
                assert (blocked(o,0,false,false,true,Path.REGULAR,true,false)!=null)==lock;
                assert (probeProblem(o,0,true)!=null)==active(o);
                assert (probeProblem(o,1,true)!=null)==(m!=ExposureMetering.STANDARD);
                assert (probeProblem(o,2,false)!=null)==(m!=ExposureMetering.STANDARD);
                assert probeProblem(o,2,true)==null;
                if (active(o)) {
                    for (int mode:new int[]{7,9})
                        assert blocked(o,mode,false,false,true,Path.REGULAR,true,true)!=null;
                    for (Path p:Path.values()) if (p!=Path.REGULAR)
                        assert blocked(o,0,false,false,true,p,true,true)!=null;
                    assert blocked(o,0,false,true,true,Path.REGULAR,true,true).contains("JPEG");
                    assert blocked(o,0,false,false,false,Path.REGULAR,true,true).contains("Camera2");
                    assert blocked(o,0,false,false,true,Path.REGULAR,false,true)!=null;
                }
            }
        }
        assert store.edits==6 && store.values.size()==2;
        assert exposure(1250000,80).contains("1.250") && exposure(1250000,80).contains("ISO 80");
        assert highlight(1,10000,512,1024).contains("1.00 EV");
        assert !highlight(0,400,0,1024).contains("EV");
        for (Reason r:Reason.values()) assert !reason(r).isEmpty();
        for (MeteredCapture.Failure f:MeteredCapture.Failure.values()) assert !failure(f).isEmpty();

        Geometry g=new Geometry(RawLayout.Format.RAW_SENSOR,new Size(4000,3000),
                new Size(3984,2984),new Size(1440,1080),8000,2);
        Resources ample=new Resources(12L<<30,25L<<30,512*MIB,1L<<30,512*MIB,false,Backend.FULL_ONLY);
        Job job=new Job(mode(10),20,20,0);
        Decision d=evaluate(job,g,ample);
        assert d.accepted() && estimate(d).contains("7968 × 5968");
        assert estimate(d).contains(mib(d.estimate.diskBytes)) && estimate(d).contains(mib(d.estimate.peakBytes));
        Decision low=evaluate(job,g,new Resources(12L<<30,MIB,0,1L<<30,512*MIB,false,Backend.FULL_ONLY));
        assert low.reason==Reason.TEMP_STORAGE && verdict(low).contains("临时存储") && verdict(low).contains("1.0 MiB");
        assert mode(7)==Mode.SINGLE_RAW && mode(11)==Mode.NIGHT;
        Streams one=new Streams(1,1,0);
        Stream exact=new Stream("stream:32:4000x3000",g,Path.REGULAR,one,false,EnumSet.of(Mode.NANO));
        Stream def=new Stream("default",g,Path.REGULAR,one,false,EnumSet.of(Mode.NANO));
        Capabilities c=new Capabilities(null,new Route("105","0",DiscoverySource.CAMERA2_LIST,true,
                OpeningBackend.CAMERA2),true,false,one,Arrays.asList(def,exact));
        RawOutputCatalog cat=new RawOutputCatalog(Collections.singletonList(c),false);
        Selection selected=cat.choose(c.lensId,exact.outputId,job,Target.ANY,ample);
        selected.remember(store);
        assert store.get(c.preferenceKey(job.mode)).equals(exact.outputId);
        assert store.get(c.lensKey(job.mode)).equals(exact.outputId);
        assert store.get(c.lensKey(Mode.NIGHT))==null;
        store.put(c.lensKey(job.mode),"default");
        assert cat.select(c,job,Target.ANY,ample,store).chosen.stream==exact;
        System.out.println("CameraAdviceTest passed");
    }
}
