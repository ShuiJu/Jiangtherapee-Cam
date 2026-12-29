package com.prismraw.camera;

import java.util.*;
import static com.prismraw.camera.CameraTopology.*;
import static com.prismraw.camera.RawOutputCatalog.*;
import static com.prismraw.camera.CaptureBudget.*;
import static com.prismraw.camera.CaptureBudgetTest.*;

public final class FlashSelectionTest {
    static final Streams PAIR=new Streams(1,1,0);
    static Stream pair(String id,Path path,RawLayout.Format format,int width) {
        return new Stream(id,stream(width,3000,format),path,PAIR,false,EnumSet.of(Mode.SINGLE_RAW));
    }

    public static void main(String[] args) {
        for (String[] ids:new String[][]{{"0","0"},{"1","1"},{"2","2"},{"3","3"},{"4","4"},
                {"4","0"},{"4","2"},{"4","3"},{"opaque","a/b"}}) {
            String owner=ids[0],sensor=ids[1];
            Stream good=pair("full",Path.REGULAR,RawLayout.Format.RAW_SENSOR,4000);
            List<Stream> streams=Arrays.asList(pair(DEFAULT,Path.REGULAR,RawLayout.Format.RAW_SENSOR,3840),
                    pair("large",Path.MAXIMUM_RESOLUTION,RawLayout.Format.RAW_SENSOR,4000),
                    pair("packed",Path.REGULAR,RawLayout.Format.RAW10,4000),good);
            for (OpeningBackend backend:OpeningBackend.values()) {
                Route route=new Route(sensor,owner,DiscoverySource.CAMERA2_LIST,true,backend);
                Capabilities c=new Capabilities(null,route,true,"1".equals(sensor),PAIR,streams);
                assert FlashSelection.outputs(c,owner+"x",sensor,s->true)==null;
                assert FlashSelection.outputs(c,owner,sensor+"x",s->true)==null;
                Capabilities pinned=FlashSelection.outputs(c,owner,sensor,s->s.width==4000);
                if (backend==OpeningBackend.NDK) { assert pinned==null; continue; }
                assert pinned.route==route && pinned.front==c.front;
                assert pinned.streams.equals(Collections.singletonList(good));
                assert FlashSelection.outputs(c,owner,sensor,s->false).streams.isEmpty();
            }
        }
        Route logical=FlashSelection.direct("4","4",true,false);
        assert logical!=null && logical.cameraId.equals("4") && logical.physicalId==null;
        assert !logical.listedOwner && !logical.allowed(true);
        assert FlashSelection.direct("4","4",false,false)==null;
        assert FlashSelection.direct("4","4",true,true)==null;
        assert FlashSelection.direct("4","0",true,false)==null;
        assert FlashSelection.identity("3","3",null,false);
        assert FlashSelection.identity("4","4","0",false);
        assert FlashSelection.identity("4","2",null,true);
        assert FlashSelection.identity("4","2","2",false);
        assert !FlashSelection.identity("4","2","0",true);
        assert !FlashSelection.identity("4","2",null,false);
        System.out.println("FlashSelectionTest passed");
    }
}
