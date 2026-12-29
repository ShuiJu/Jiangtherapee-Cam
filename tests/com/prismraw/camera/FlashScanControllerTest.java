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
        // Pre-roll is bounded, reset on a fresh visit and corrected for the
        // next tick. It cannot authorize even a 1 ns recycle violation.
        long frame=91_756_272L, pipeline=900_000_000L;
        assert preRoll(0,frame,55*Q)==0;
        assert preRoll(3*SECOND,frame,0)==GAP/2;
        assert preRoll(pipeline,frame,55*Q)==pipeline-55*Q-2*frame-FlashTiming.MARGIN;
        FlashTiming plan=new FlashTiming(10*SECOND,66_504_000,8_490_000,55*Q);
        FlashGate guard=new FlashGate(12*SECOND,GAP);
        assert !guard.consume(plan,plan.send,plan.send-GAP+1);
        assert guard.consume(plan,plan.send,plan.send-GAP);
        assert "USB-error".equals(decision(false,"FIRED",63,1,2,null,"full"));
        assert "timing-failed".equals(decision(false,"FIRED",64,1,2,"late","full"));
        assert "cancelled".equals(decision(true,"FIRED",64,1,2,null,"full"));
        System.out.println("FlashScanControllerTest passed");
    }
}
