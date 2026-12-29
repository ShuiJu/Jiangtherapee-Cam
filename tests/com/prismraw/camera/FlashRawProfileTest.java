package com.prismraw.camera;

import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashRawProfileTest {
    public static void main(String[] args) throws Exception {
        int w=4032,h=3024,stride=w*2+32;
        RawLayout layout=new RawLayout(RawLayout.Format.RAW_SENSOR,RawLayout.Cfa.BGGR,w,h,stride,2,0,0,w,h,1023,null);
        java.nio.ByteBuffer bytes=java.nio.ByteBuffer.allocate(h*stride).order(java.nio.ByteOrder.LITTLE_ENDIAN);
        RawClipping.Black black=RawClipping.Black.from(layout.cfa,1023,new float[]{60,61,62,63},true);
        for (int y=0;y<h;y++) for (int x=0;x<w;x++) {
            int ch=3^((y&1)*2)^(x&1);
            bytes.putShort(y*stride+x*2,(short)(black.levels[ch]+(ch==1||ch==2?10:1)));
        }
        FlashRawProfile base=FlashRawProfile.read(bytes,layout,black,null,()->false);
        assert base.rows[0]==10*1023.0/962 && base.rows[1]==10*1023.0/961;
        assert new FlashRawProfile.Difference(base,base,0).optical.equals("ambient-level");
        for (int y=0;y<h;y++) for (int x=1-(y&1);x<w;x+=2)
            bytes.putShort(y*stride+x*2,(short)(bytes.getShort(y*stride+x*2)+50));
        bytes.putShort(0,(short)1023);
        FlashRawProfile lit=FlashRawProfile.read(bytes,layout,black,base,()->false);
        assert lit.clips[3]==1 && lit.newClipped==1 && lit.clippedRows==1;
        FlashRawProfile.Difference full=new FlashRawProfile.Difference(lit,base,0.1);
        assert "full".equals(full.optical) && !full.stable();
        lit.rows[100]+=5;
        assert "full".equals(new FlashRawProfile.Difference(lit,base,0.1).optical);
        lit.rows[100]-=5;
        for (int i=0;i<100;i++) lit.rows[i]=base.rows[i];
        FlashRawProfile.Difference partial=new FlashRawProfile.Difference(lit,base,0.1);
        assert "partial-cutoff".equals(partial.optical) && partial.stepRow==100;
        lit.unusableRows=1;
        assert "unknown".equals(new FlashRawProfile.Difference(lit,base,0).optical);
        System.out.println("FlashRawProfileTest passed");
    }
}
