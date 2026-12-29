package com.prismraw.camera;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.Arrays;
import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashGeometryTest {
    static void check(RawLayout.Cfa cfa) throws Exception {
        int w=36,h=31,stride=96;
        RawLayout r=new RawLayout(RawLayout.Format.RAW_SENSOR,cfa,w,h,stride,2,3,1,34,30,4095,null);
        ByteBuffer bytes=ByteBuffer.allocateDirect(r.requiredBytes).order(ByteOrder.LITTLE_ENDIAN);
        float[] levels={40,50,60,70};
        RawClipping.Black black=RawClipping.Black.from(cfa,4095,levels,true);
        for (int y=0;y<h;y++) for (int x=0;x<w;x++)
            bytes.putShort(y*stride+2*x,(short)(levels[2*(y&1)+(x&1)]+1));
        bytes.putShort(0,(short)4095); // masked border
        FlashRawProfile dark=FlashRawProfile.read(bytes,r,black,null,()->false);
        assert dark.rows.length==29 && dark.clipped()==0;
        for (int y=r.top;y<r.bottom;y++) for (int x=r.left;x<r.right;x++) {
            int index=y*stride+2*x;
            bytes.putShort(index,(short)(bytes.getShort(index)+500));
        }
        FlashRawProfile lit=FlashRawProfile.read(bytes,r,black,dark,()->false);
        FlashRawProfile.Difference d=new FlashRawProfile.Difference(lit,dark,0.01);
        assert "full".equals(d.optical);
        for (double b:d.bands) assert b>125 && b<128;
        assert lit.rows.length==29 && lit.newClipped==0;
        for (int y=0;y<29;y++) {
            int ch=(((y+1)&1)^(cfa.redPhase>>1))==0?1:2;
            assert Math.abs(lit.rows[y]-501*1023.0/(4095-black.levels[ch]))<1e-8;
        }
        lit.rows[28]=dark.rows[28];
        assert "partial-cutoff".equals(new FlashRawProfile.Difference(lit,dark,0).optical);
        for (int x=r.left;x<r.right;x++) bytes.putShort(stride+2*x,(short)4095);
        FlashRawProfile blown=FlashRawProfile.read(bytes,r,black,dark,()->false);
        assert blown.unusableRows==1 && blown.newClipped==31;
        assert "unknown".equals(new FlashRawProfile.Difference(blown,dark,0).optical);
    }

    public static void main(String[] args) throws Exception {
        for (RawLayout.Cfa c:RawLayout.Cfa.values()) check(c);
        assert sensitivity(64,100,1594,false)==100;
        assert sensitivity(800,50,2000,true)==50;
        assert sensitivity(3200,50,1600,false)==1600;
        assert frame(ns(8),130_000_000)==130_000_000;
        assert Arrays.equals(exposures(20_000_000,45_000_000,false),
                new long[]{45_000_000,ns(24),ns(30),ns(40),20_000_000});
        FlashScanPolicy narrow=new FlashScanPolicy(exposures(10_000_000,10_000_000,false));
        assert narrow.grid.size()==1 && narrow.fastest(false)==null;
        long mib=1024L*1024;
        assert storageFloor(32109056,true,true,true,0)==256*mib+136L*32109056;
        assert storageFloor(32109056,false,true,true,0)==1024*mib;
        assert storageFloor(32109056,true,false,true,135)==256*mib+32109056;
        System.out.println("FlashGeometryTest passed");
    }
}
