package com.prismraw.camera;

public final class CompositionGridTest {
    public static void main(String[] args) {
        // Mode cycling & persistence compatibility
        assert CompositionFrame.next(CompositionFrame.OFF)==CompositionFrame.NATIVE;
        assert CompositionFrame.next(CompositionFrame.NATIVE)==CompositionFrame.RATIO_3_2;
        assert CompositionFrame.next(CompositionFrame.RATIO_3_2)==CompositionFrame.RATIO_21_9;
        assert CompositionFrame.next(CompositionFrame.RATIO_21_9)==CompositionFrame.OFF;
        assert CompositionFrame.next(99)==CompositionFrame.OFF;

        assert CompositionFrame.parse(null,true)==CompositionFrame.NATIVE;
        assert CompositionFrame.parse(null,false)==CompositionFrame.OFF;
        assert CompositionFrame.parse("off",true)==CompositionFrame.OFF;
        assert CompositionFrame.parse("native",false)==CompositionFrame.NATIVE;
        assert CompositionFrame.parse("3:2",false)==CompositionFrame.RATIO_3_2;
        assert CompositionFrame.parse("21:9",false)==CompositionFrame.RATIO_21_9;
        for (int m=0;m<=3;m++) assert CompositionFrame.parse(CompositionFrame.key(m),false)==m;

        // Portrait 3:4 preview (4:3 sensor displayed in portrait viewfinder: 1080x1440 at offset (0, 20))
        float[] n=CompositionFrame.cropBounds(0,20,1080,1460,CompositionFrame.NATIVE);
        near(n[0],0); near(n[1],20); near(n[2],1080); near(n[3],1460);

        float[] p32=CompositionFrame.cropBounds(0,20,1080,1460,CompositionFrame.RATIO_3_2);
        inside(p32,0,20,1080,1460);
        near((p32[3]-p32[1])/(p32[2]-p32[0]),1.5f);
        near(p32[1],20); near(p32[3],1460);
        near(p32[0],60); near(p32[2],1020);

        float[] p219=CompositionFrame.cropBounds(0,20,1080,1460,CompositionFrame.RATIO_21_9);
        inside(p219,0,20,1080,1460);
        near((p219[3]-p219[1])/(p219[2]-p219[0]),21f/9f);
        near(p219[1],20); near(p219[3],1460);
        near((p219[0]+p219[2])*0.5f,540);

        // Portrait narrow 9:16 preview (1080x1920): 3:2 clamps to width (top/bottom bars), 21:9 clamps to height (left/right bars)
        float[] tall32=CompositionFrame.cropBounds(0,0,1080,1920,CompositionFrame.RATIO_3_2);
        inside(tall32,0,0,1080,1920);
        near(tall32[0],0); near(tall32[2],1080);
        near(tall32[3]-tall32[1],1620);
        near(tall32[1],150); near(tall32[3],1770);

        float[] tall219=CompositionFrame.cropBounds(0,0,1080,1920,CompositionFrame.RATIO_21_9);
        inside(tall219,0,0,1080,1920);
        near(tall219[1],0); near(tall219[3],1920);
        near((tall219[3]-tall219[1])/(tall219[2]-tall219[0]),21f/9f);

        // Landscape 4:3 preview (1440x1080): crop long edge stays horizontal
        float[] l32=CompositionFrame.cropBounds(10,5,1450,1085,CompositionFrame.RATIO_3_2);
        inside(l32,10,5,1450,1085);
        near(l32[0],10); near(l32[2],1450);
        near((l32[2]-l32[0])/(l32[3]-l32[1]),1.5f);
        near(l32[1],65); near(l32[3],1025);

        float[] l219=CompositionFrame.cropBounds(10,5,1450,1085,CompositionFrame.RATIO_21_9);
        inside(l219,10,5,1450,1085);
        near(l219[0],10); near(l219[2],1450);
        near((l219[2]-l219[0])/(l219[3]-l219[1]),21f/9f);
        near((l219[1]+l219[3])*0.5f,545);

        // Square 1:1 preview never overflows
        float[] sq=CompositionFrame.cropBounds(0,0,1000,1000,CompositionFrame.RATIO_21_9);
        inside(sq,0,0,1000,1000);
        near((sq[3]-sq[1])/(sq[2]-sq[0]),21f/9f);

        System.out.println("CompositionGridTest PASS");
    }

    private static void inside(float[] r,float l,float t,float ri,float b) {
        assert r[0]>=l-1e-3f && r[1]>=t-1e-3f && r[2]<=ri+1e-3f && r[3]<=b+1e-3f : "crop overflow";
        assert r[2]>r[0] && r[3]>r[1] : "empty crop";
    }

    private static void near(float a,float b) {
        assert Math.abs(a-b)<1e-2f : "expected "+b+" got "+a;
    }
}
