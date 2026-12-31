package com.prismraw.camera;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;

public final class PreviewReadoutTest {
    private static byte[] mode(int index,int x,int y,int w,int h,int bin) {
        return ByteBuffer.allocate(88).order(ByteOrder.LITTLE_ENDIAN)
                .putInt(4,index).putInt(12,x).putInt(16,y).putInt(20,w).putInt(24,h)
                .putInt(36,w-1).putInt(40,h-1).putInt(56,60).putInt(80,bin).putInt(84,bin).array();
    }

    public static void main(String[] args) {
        int[] table={2,3,4800,3600,30,3840,2160,60};
        PreviewReadout info=new PreviewReadout(table,4800,3600,true);
        assert !info.fullPossible && !info.fullRaw(null);
        PreviewReadout.Mode cropped=info.active(mode(1,960,1440,3840,2160,2));
        assert cropped!=null && !info.fullRaw(cropped);
        assert cropped.equivalent(42,4800,3600,1440,1080)==70;
        assert cropped.equivalent(42,4800,3600,1920,1080)==53;
        assert info.active(mode(1,0,0,3840,2160,2)).equivalent(42,4800,3600,1440,1080)==0;
        assert info.active(mode(1,480,720,3840,2160,1)).equivalent(42,4800,3600,1440,1080)==70;
        assert info.active(mode(0,0,0,4800,3600,1))==null;
        assert info.active(mode(100,0,0,3840,2160,1))==null;
        assert info.active(mode(1,0,0,4000,2160,1))==null;
        assert info.active(new byte[24])==null && info.active(null)==null;
        assert PreviewReadout.croppedMm(42,4800,3600,4700,3550,1440,1080)==0;
        assert PreviewReadout.croppedMm(0,4800,3600,3840,2160,1440,1080)==0;
        assert PreviewReadout.croppedMm(42,4800,3600,3840,0,1440,1080)==0;
        assert !new PreviewReadout(new int[]{Integer.MAX_VALUE,3,1,2,60},1,2,false).fullPossible;
        assert new PreviewReadout(null,4800,3600,true).fullRaw(null);
        assert !new PreviewReadout(null,4800,3600,false).fullRaw(null);
        int[] mixed={2,3,4800,3600,60,3840,2160,60};
        PreviewReadout choice=new PreviewReadout(mixed,4800,3600,false);
        assert choice.fullPossible && !choice.fullRaw(null);
        assert choice.fullRaw(choice.active(mode(0,0,0,4800,3600,2)));
        assert !choice.fullRaw(choice.active(mode(1,960,1440,3840,2160,2)));
        assert new PreviewReadout(table,3840,2160,false).fullRaw(cropped);

        CropNotice notice=new CropNotice();
        assert notice.show(50)==5050;
        assert !notice.expired(5049) && notice.expired(5050);
        assert notice.show(5010)==10010;
        assert !notice.expired(5050);
        notice.cancel();
        assert !notice.expired(10010);
        System.out.println("PreviewReadoutTest passed");
    }
}
