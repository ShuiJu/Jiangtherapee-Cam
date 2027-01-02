package com.prismraw.camera;

import java.nio.file.*;
import java.util.*;
import static com.prismraw.camera.ProcessingKeepalive.Change.*;
import static com.prismraw.camera.ProcessingModel.*;

public final class ProcessingKeepaliveTest {
    private static void owners() {
        ProcessingKeepalive jobs=new ProcessingKeepalive();
        assert jobs.text().isEmpty() && jobs.finish("missing")==NONE;
        assert jobs.begin("n",Kind.NANO)==START && jobs.begin("n",Kind.NANO)==NONE;
        assert jobs.text().equals("多帧超分辨率 · 1 项进行中");
        assert jobs.begin("x",Kind.NIGHT)==UPDATE && jobs.text().equals("照片处理 · 2 项进行中");
        assert jobs.finish("n")==UPDATE && jobs.finish("n")==NONE;
        assert jobs.active() && jobs.text().equals("夜景合成 · 1 项进行中");
        assert !jobs.exporting();
        assert jobs.begin("e1",Kind.EXPORT)==UPDATE && jobs.begin("e2",Kind.EXPORT)==UPDATE;
        assert jobs.exporting() && jobs.finish("e1")==UPDATE && jobs.exporting();
        assert jobs.finish("e2")==UPDATE && !jobs.exporting();
        assert jobs.finish("x")==STOP && !jobs.active() && jobs.text().isEmpty();
        for (Kind kind:Kind.values()) {
            for (State result:new State[]{State.DONE,State.CANCELLED,State.FAILED,State.UNCERTAIN}) {
                List<ProcessingKeepalive.Change> changes=new ArrayList<>();
                Job job=new Job("one",kind,()->0,row->{
                    if (!row.state.active()) changes.add(jobs.finish(row.id));
                });
                changes.add(jobs.begin(job.id,kind));
                job.stage(Stage.CAPTURE);
                job.stage(Stage.QUEUE);
                job.progress(1,20);
                if (result==State.CANCELLED) {
                    job.allow(()->{});
                    assert job.requestCancel();
                } else assert job.commit(Stage.PUBLISH);
                assert jobs.active();
                job.finish(result,"");
                job.finish(State.FAILED,"");
                assert changes.equals(Arrays.asList(START,STOP)) && !jobs.active();
            }
        }
    }

    private static void exports(Path path) throws Exception {
        ProcessingKeepalive jobs=new ProcessingKeepalive();
        List<ProcessingKeepalive.Change> changes=new ArrayList<>();
        JtlExportQueue.Activity observer=(id,active)->changes.add(
                active ? jobs.begin("E"+id,Kind.EXPORT) : jobs.finish("E"+id));
        JtlExportQueue.Journal journal=new JtlExportQueue.Journal(path);
        String key=String.join("",Collections.nCopies(128,"a"));
        JtlExportQueue q=new JtlExportQueue(journal,key,null,observer);
        q.preview(1,"preview");
        assert !q.next(false).export();
        q.finish(false);
        assert changes.isEmpty();
        long first=q.export(2,"export"),second=q.export(3,"export");
        assert q.next(false).id==first && q.cancelExport(second);
        q.finish(true);
        assert jobs.text().equals("JTL 显影导出 · 1 项进行中");
        assert q.next(true).id==first && q.stage(first) && q.claimPublication(first);
        assert changes.equals(Arrays.asList(START,UPDATE,UPDATE));
        q.published(first,"content://photo");
        q.finish(false);
        assert changes.equals(Arrays.asList(START,UPDATE,UPDATE,STOP));
        changes.clear();
        long id=q.export(4,"export");
        assert q.next(false).id==id;
        q.close(true);
        assert !jobs.active();
        q=new JtlExportQueue(journal,key,null,observer);
        assert q.next(true).id==id && jobs.active();
        q.finish(false,"failure");
        long last=q.export(5,"export");
        assert q.next(false).id==last && journal.cancel(last);
        q.close(false);
        assert changes.equals(Arrays.asList(START,STOP,START,STOP,START,STOP));
        assert !jobs.active();
    }

    public static void main(String[] args) throws Exception {
        owners();
        Path dir=Files.createTempDirectory("keepalive");
        Path file=dir.resolve("queue");
        try { exports(file); }
        finally { Files.deleteIfExists(file); Files.delete(dir); }
        System.out.println("ProcessingKeepaliveTest passed");
    }
}
