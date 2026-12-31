package com.prismraw.camera;

public final class PreviewPolicyTest {
    public static void main(String[] args) {
        assert PreviewPolicy.canStream(16_666_667L);
        assert !PreviewPolicy.canStream(33_333_332L);
        assert PreviewPolicy.options(true,true,true)==PreviewPolicy.options(true,true,false);
        assert PreviewPolicy.options(false,false,true)!=PreviewPolicy.options(false,false,false);
        int both=PreviewPolicy.options(true,false,true);
        assert PreviewPolicy.fps(both,true,false,true,true,16_700_000L)==60;
        assert PreviewPolicy.fps(both,true,false,true,false,50_000_000L)==60;
        long locked=28_540_000L;
        assert PreviewPolicy.fps(both,true,false,true,true,locked)==30;
        assert new ExposurePriority.Preview(1600,locked,1,1000,3200,100).time==locked;
        assert PreviewPolicy.fps(both,true,false,true,true,16_700_001L)==30;
        assert PreviewPolicy.fps(both,true,false,true,true,12_000_000L)==60;
        assert PreviewPolicy.fps(both,false,false,true,false,0)==30;
        assert PreviewPolicy.fps(both,true,true,true,false,0)==30;
        assert PreviewPolicy.fps(both,true,false,false,false,0)==30;
        assert PreviewPolicy.fps(PreviewPolicy.options(false,false,true),true,false,true,false,0)==30;
        assert PreviewPolicy.restricted(false,0,true);
        assert PreviewPolicy.restricted(false,3,false);
        assert PreviewPolicy.restricted(true,2,false);
        assert !PreviewPolicy.restricted(false,2,false);
        assert !PreviewPolicy.restricted(true,1,false);
    }
}
