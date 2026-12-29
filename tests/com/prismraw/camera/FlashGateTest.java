package com.prismraw.camera;

import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashGateTest {
    public static void main(String[] args) throws Exception {
        long t=10*SECOND;
        FlashTiming p=new FlashTiming(t,ns(8),8448000,6*Q);
        FlashGate g=new FlashGate(t+SECOND);
        assert !g.consume(p,p.send,p.send-GAP+1);
        assert g.consume(p,p.send,p.send-GAP);
        assert !g.consume(p,p.send,0);
        FlashGate revoked=new FlashGate(t+SECOND);
        revoked.cancel();
        assert !revoked.consume(p,p.send,0);
        assert !new FlashGate(p.send).consume(p,p.send,0);
        Gate cap=new Gate(t);
        for (int i=0;i<84;i++) assert cap.issue(t,true);
        for (int i=0;i<52;i++) assert cap.issue(t,false);
        assert !cap.issue(t,false) && !cap.issue(t,true);
        assert cap.reserved+cap.dry==136;
        assert !new Gate(t).issue(t+400*SECOND,true);
        assert !cap.armed(t+412*SECOND);
        System.out.println("FlashGateTest passed");
    }
}
