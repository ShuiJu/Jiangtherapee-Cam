package com.prismraw.camera;

import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashScanControllerTest {
    public static void main(String[] args) throws Exception {
        // Cancel before or after a durable checkpoint. Late storage completions cannot dispatch.
        for (boolean sync:new boolean[]{false,true}) {
            Gate gate=new Gate(0);
            assert gate.issue(SECOND,sync);
            long token=gate.token;
            assert gate.dispatchable(token,SECOND+1,SECOND);
            assert !gate.dispatchable(token,4*SECOND+1,SECOND);
            assert gate.issue(2*SECOND,sync);
            assert !gate.dispatchable(token,2*SECOND,SECOND);
            long pending=gate.token;
            java.util.concurrent.CompletableFuture<Long> write=new java.util.concurrent.CompletableFuture<>();
            java.util.concurrent.CompletableFuture<Boolean> resume=write.thenApply(n->gate.dispatchable(pending,n,2*SECOND));
            gate.stop();
            write.complete(3*SECOND);
            assert !resume.get() && !gate.issue(4*SECOND,sync);
        }
        assert "USB-error".equals(decision(false,"FIRED",63,1,2,null,"full"));
        assert "timing-failed".equals(decision(false,"FIRED",64,1,2,"late","full"));
        assert "cancelled".equals(decision(true,"FIRED",64,1,2,null,"full"));
        System.out.println("FlashScanControllerTest passed");
    }
}
