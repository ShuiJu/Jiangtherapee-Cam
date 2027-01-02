package com.prismraw.camera;

import java.io.IOException;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;
import static com.prismraw.camera.FirstRunState.Backend.*;
import static com.prismraw.camera.FirstRunState.State.*;

public final class FirstRunStateTest {
    private static class Fake implements FirstRunState.Setup {
        final AtomicLong time=new AtomicLong();
        final FirstRunState state=new FirstRunState(time::get);
        int nanos, warms, cpus, failures;
        boolean qnn=true, failNano, failWarm, failCpu, slowNano, slowWarm, slowCpu, nanoCpu, cold;

        public String nano() throws Exception {
            nanos++;
            if (slowNano) time.addAndGet(BoundedWait.Stage.BACKEND.limit);
            if (failNano) throw new IOException("FrameCheck failed");
            return nanoCpu ? "Prior LiteRT GPU / FrameCheck XNNPACK CPU" : "Qualcomm HTP";
        }
        public boolean supportsHtp() { return qnn; }
        public boolean coldHtp(FirstRunState.Backend backend) {
            assert backend!=NIGHT_CPU;
            return cold;
        }
        public boolean warm(BoundedWait.Deadline deadline, boolean retry) throws IOException {
            assert retry==(warms>0);
            warms++;
            assert !state.waiting(10) && state.waiting(11) && state.step()==2;
            assert state.state(NIGHT_HTP)==PREPARING;
            if (slowWarm) time.addAndGet(BoundedWait.Stage.WARM.limit);
            deadline.remaining();
            return !failWarm;
        }
        public void cpu(BoundedWait.Deadline deadline) throws IOException {
            cpus++;
            assert state.waiting(11) && state.state(NIGHT_CPU)==PREPARING;
            assert deadline.remaining()==BoundedWait.Stage.BACKEND.limit;
            if (slowCpu) time.addAndGet(BoundedWait.Stage.BACKEND.limit);
            if (failCpu) throw new IOException("CPU failed");
        }
        public void failed(FirstRunState.Backend backend, Throwable failure) { failures++; }
        void run(boolean retry) {
            assert state.begin(retry);
            state.prepare(this);
            assert !state.waiting(10) && !state.waiting(11) && state.step()==3;
            assert !state.begin(false);
        }
    }

    public static void main(String[] args) throws Exception {
        CountDownLatch entered=new CountDownLatch(1), resume=new CountDownLatch(1);
        Fake fast=new Fake(){
            @Override public String nano() throws Exception {
                state.frame();
                entered.countDown();
                if (!resume.await(5,TimeUnit.SECONDS)) throw new IOException("blocked query");
                return super.nano();
            }
        };
        FirstRunState s=fast.state;
        assert s.state(NANO)==UNPREPARED && !s.quiet(true,false);
        assert s.begin(false) && s.step()==0 && s.waiting(11);
        Thread worker=BoundedWait.daemon("test-setup",()->s.prepare(fast));
        worker.start();
        assert entered.await(5,TimeUnit.SECONDS);
        try {
            assert s.state(NANO)==PREPARING && s.step()==1;
            assert s.waiting(10) && s.waiting(11) && !s.waiting(0) && !s.waiting(9);
            assert !s.begin(false) && !s.begin(true);
        } finally { resume.countDown(); }
        worker.join(5000);
        assert !worker.isAlive() && s.nanoReady() && s.nightReady() && !s.cpu();
        assert s.state(NIGHT_HTP)==READY && s.state(NIGHT_CPU)==UNPREPARED;
        assert s.quiet(true,false) && !s.quiet(false,false) && !s.quiet(true,true);
        assert !s.begin(true) && fast.nanos==1 && fast.warms==1 && fast.cpus==0;
        s.contextLost(12);
        assert !s.ready(10) && !s.ready(12) && s.ready(11) && s.beginMode(12,true);
        s.prepare(fast,12);
        assert s.ready(10) && s.ready(12) && fast.nanos==2 && fast.warms==1;
        s.contextLost(11);
        assert s.ready(12) && !s.ready(11) && s.beginMode(11,true);
        s.prepare(fast,11);
        assert s.ready(11) && fast.nanos==2 && fast.warms==2;

        Fake fallback=new Fake();
        fallback.slowWarm=true;
        fallback.run(false);
        assert fallback.state.state(NIGHT_HTP)==TIMED_OUT && fallback.state.state(NIGHT_CPU)==READY;
        assert fallback.state.cpu() && !fallback.state.quiet(true,false) && fallback.failures==1;
        fallback.state.contextLost(11);
        assert fallback.state.ready(11);

        Fake hdr=new Fake();
        assert hdr.state.beginMode(12,false);
        assert hdr.state.waiting(10) && hdr.state.waiting(12) && !hdr.state.waiting(11);
        hdr.state.prepare(hdr,12);
        assert hdr.state.ready(10) && hdr.state.ready(12) && !hdr.state.beginMode(10,false);
        assert hdr.nanos==1 && hdr.warms==0 && hdr.cpus==0;

        Fake night=new Fake();
        night.slowWarm=night.failCpu=true;
        assert night.state.beginMode(11,false);
        night.state.prepare(night,11);
        assert night.state.state(NIGHT_HTP)==TIMED_OUT && night.state.state(NIGHT_CPU)==FAILED;
        night.cold=true;
        assert night.state.beginMode(11,true);
        night.state.prepare(night,11);
        assert night.state.ready(11) && !night.state.cpu() && night.nanos==0;
        assert night.warms==2 && night.cpus==1 && night.failures==2;

        Fake retry=new Fake();
        retry.failWarm=retry.failCpu=true;
        retry.run(false);
        assert retry.state.state(NIGHT_HTP)==FAILED && retry.state.state(NIGHT_CPU)==FAILED;
        assert !retry.state.nightReady() && retry.state.nanoReady();
        retry.failWarm=false;
        retry.run(true);
        assert retry.nanos==1 && retry.warms==2 && retry.cpus==1 && retry.state.nightReady();

        Fake nano=new Fake();
        nano.failNano=true;
        nano.run(false);
        assert nano.state.state(NANO)==FAILED && nano.state.nightReady();
        nano.failNano=false;
        nano.nanoCpu=true;
        nano.run(true);
        assert nano.nanos==2 && nano.warms==1 && nano.state.nanoReady() && nano.state.cpu();

        Fake expired=new Fake();
        expired.qnn=false;
        expired.slowNano=expired.slowCpu=true;
        expired.run(false);
        assert expired.state.state(NANO)==TIMED_OUT && expired.state.state(NIGHT_CPU)==TIMED_OUT;
        assert expired.state.state(NIGHT_HTP)==UNPREPARED && expired.failures==2;
        expired.slowNano=expired.slowCpu=false;
        expired.run(true);
        assert expired.state.nanoReady() && expired.state.nightReady() && expired.state.cpu();
        assert expired.warms==0;
        System.out.println("FirstRunStateTest passed");
    }
}
