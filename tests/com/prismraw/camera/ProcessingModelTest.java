package com.prismraw.camera;

import java.io.IOException;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;
import static com.prismraw.camera.ProcessingModel.*;

public final class ProcessingModelTest {
    private static Job job(Kind kind,AtomicLong clock) {
        return new Job("123456789abc",kind,clock::get,row->{});
    }

    private static void stages() {
        AtomicLong clock=new AtomicLong(100);
        Job job=job(Kind.NIGHT,clock);
        assert job.snapshot().stage==Stage.UNKNOWN && job.snapshot().total==0;
        job.count(Stage.CAPTURE,8,20);
        clock.addAndGet(400);
        job.count(Stage.CAPTURE,4,20);
        assert job.snapshot().done==8 && job.snapshot().segment==400;
        job.stage(Stage.QUEUE);
        assert job.snapshot().state==State.QUEUED && job.snapshot().total==0;
        assert diagnostic("解码 RAW  临时空间可用=230")==Stage.DECODE;
        assert diagnostic("原生融合完成  321 ms")==null;
        for (int i=1;i<=3;i++) {
            job.progress(-i,0);
            assert job.snapshot().stage==new Stage[]{Stage.BACKEND,Stage.ALIGN,Stage.PREPARE}[i-1];
            assert job.snapshot().total==0 && job.snapshot().segment==0;
        }
        job.progress(-7,0);
        assert job.snapshot().stage==Stage.UNKNOWN;
        job.progress(3,6);
        job.progress(2,6);
        job.progress(5,12);
        assert job.snapshot().done==3 && job.snapshot().total==6;
        job.progress(9,6);
        clock.addAndGet(1700);
        Row row=job.snapshot();
        assert row.describe().contains("6 / 6") && row.elapsed==2100 && row.segment==1700;
        Row stale=row.restart();
        assert stale.state==State.INTERRUPTED && stale.total==0 && stale.elapsed<0 && !stale.cancel;
        job.stage(Stage.ENCODE);
        job.progress(2,6);
        assert job.snapshot().stage==Stage.ENCODE && job.snapshot().total==0;
        assert job.commit(Stage.PUBLISH) && !job.commit(Stage.PUBLISH);
        assert job.snapshot().restart().state==State.UNCERTAIN && !job.requestCancel();
        job.finish(State.FAILED,"没有空间");
        clock.addAndGet(8000);
        job.finish(State.DONE,"");
        assert job.snapshot().state==State.FAILED && job.snapshot().describe().contains("没有空间");
        assert job.snapshot().elapsed==2100 && job.snapshot().retry==Retry.NONE;
    }

    private static void cancel() {
        AtomicLong time=new AtomicLong();
        AtomicInteger requests=new AtomicInteger();
        Job pending=job(Kind.NANO,time);
        pending.allow(requests::incrementAndGet);
        assert pending.requestCancel() && !pending.requestCancel() && requests.get()==1;
        assert pending.snapshot().state==State.CANCELLING && !pending.commit(Stage.PUBLISH);
        pending.finish(State.CANCELLED,"");
        pending.progress(11,13);
        assert pending.snapshot().state==State.CANCELLED && pending.snapshot().total==0;
        Job writer=job(Kind.RAW,time);
        writer.allow(requests::incrementAndGet);
        assert writer.commit(Stage.WRITE) && !writer.requestCancel();
        assert writer.snapshot().restart().state==State.UNCERTAIN;
        Job pack=job(Kind.NIGHT,time);
        pack.stage(Stage.PACK);
        pack.processing(Thread.currentThread());
        assert pack.requestCancel() && Thread.interrupted() && !pack.commit(Stage.PUBLISH);

        Job capture=job(Kind.RAW,time);
        CaptureLifecycle.observer=frames->capture;
        try {
            CaptureLifecycleTest.Shot shot=new CaptureLifecycleTest.Shot(1);
            shot.begin();
            assert capture.snapshot().stage==Stage.CAPTURE && capture.requestCancel();
            shot.ended(CaptureLifecycle.State.CANCELLED);
            assert capture.snapshot().state==State.CANCELLED;
            Job timeout=job(Kind.RAW,time);
            CaptureLifecycle.observer=frames->timeout;
            shot=new CaptureLifecycleTest.Shot(1);
            shot.begin();
            shot.clock.expire();
            assert timeout.snapshot().state==State.FAILED && !timeout.requestCancel();
            assert timeout.snapshot().reason.contains("超时");
        } finally { CaptureLifecycle.observer=null; }

        FirstRunState setup=new FirstRunState(System::nanoTime);
        assert setup.begin(false) && setup.waiting(10) && setup.waiting(11);
        assert !setup.waiting(0) && !setup.waiting(1);
        Job single=job(Kind.RAW,time);
        assert single.commit(Stage.WRITE);
    }

    private static Row export(JtlExportQueue.Journal journal,long id,String uri) {
        return ProcessingModel.export(journal.get(id),journal.owned(id),uri,JtlExportQueue.now());
    }

    private static void exports(Path root) throws IOException {
        String key=String.join("",Collections.nCopies(128,"a"));
        for (int i=0;i<3;i++) {
            Path file=root.resolve("journal"+i);
            JtlExportQueue.Journal store=new JtlExportQueue.Journal(file);
            JtlExportQueue q=new JtlExportQueue(store,key);
            long id=q.export(1,"cmd");
            assert export(store,id,"content://photo").retry==Retry.NONE;
            assert q.next(false).id==id;
            assert export(store,id,"").cancel && export(store,id,"").stage==Stage.RENDER;
            if (i>=1) {
                assert q.stage(id) && !store.cancel(id);
                assert export(store,id,"").stage==Stage.STAGED;
            }
            if (i==2) {
                assert q.claimPublication(id) && !store.cancel(id);
                assert export(store,id,"").stage==Stage.PUBLISH;
            }
            byte[] before=Files.readAllBytes(file);
            JtlExportQueue.Journal inspection=new JtlExportQueue.Journal(file,true);
            Row seen=export(inspection,id,"content://photo");
            assert Arrays.equals(before,Files.readAllBytes(file));
            assert seen.elapsed<0 && seen.segment<0 && seen.total==0;
            JtlExportQueue.Journal restored=new JtlExportQueue.Journal(file);
            JtlExportQueue reopened=new JtlExportQueue(restored,key);
            if (i==2) {
                assert seen.state==State.UNCERTAIN && seen.retry==Retry.NONE && !seen.cancel;
                assert reopened.next(true)==null && !restored.cancel(id);
            } else {
                assert seen.state==State.INTERRUPTED && seen.retry==Retry.OPEN_SOURCE && seen.cancel;
                assert export(restored,id,"").retry==Retry.NONE;
                assert reopened.next(true).id==id;
                if (i==0) {
                    assert restored.cancel(id) && !reopened.stage(id);
                    assert export(restored,id,"").state==State.CANCELLED;
                } else {
                    reopened.finish(true,"内存不足");
                    Row failed=export(restored,id,"content://photo");
                    assert failed.state==State.FAILED && failed.retry==Retry.NONE && failed.reason.equals("内存不足");
                }
            }
            long other=reopened.export(2,"second");
            reopened.close(false);
            assert restored.cancel(other) && !restored.cancel(other);
            Files.delete(file);
        }
    }

    public static void main(String[] args) throws Exception {
        stages();
        cancel();
        Path root=Files.createTempDirectory("processing-test");
        try { exports(root); } finally { Files.delete(root); }
        System.out.println("ProcessingModelTest OK");
    }
}
