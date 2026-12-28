package com.prismraw.camera;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.zip.CRC32;
import static com.prismraw.camera.JtlExportQueue.*;
import static com.prismraw.camera.JtlExportQueue.State.*;

public final class JtlExportQueueTest {
    private static final String A=repeat('a',128), B=repeat('b',128);
    private static final String URI="content://media/external/images/media/201";
    private static final String EXPORT="{\"op\":\"export\",\"profile\":\"自定义\"}";
    private interface Action { void run() throws IOException; }
    private static String repeat(char c, int n) {
        char[] text=new char[n];
        Arrays.fill(text,c);
        return new String(text);
    }
    private static void rejected(Action action) throws IOException {
        try { action.run(); throw new AssertionError("expected journal rejection"); }
        catch (IOException expected) { /* rejected */ }
    }

    private static void ordering(Path file) throws IOException {
        Journal journal=new Journal(file);
        JtlExportQueue q=new JtlExportQueue(journal,A);
        q.preview(1,"old");
        q.preview(2,"new");
        Item p=q.next(false);
        assert p.id==0 && p.serial==2 && p.command.equals("new") && !p.accepts("exported");
        assert !q.stage(0) && !q.cancelExport(0);
        q.preview(3,"waiting");
        assert q.current().listenerSerial(true,0)<0 && q.next(false)==null;
        long id=q.export(4,EXPORT);
        q.finish(true); // A replaced preview cannot come back during CPU recovery.
        Item item=q.next(false);
        assert id>0 && item.id==id && item.attempts==1 && item.state==RUNNING;
        assert item.accepts("exported") && !item.accepts("view") && !item.accepts("motion");
        q.preview(5,"second");
        q.preview(6,"latest");
        assert !q.cancelPreview(4) && q.next(false)==null && q.current()==item;
        assert item.listenerSerial(false,id)==4 && item.listenerSerial(false,id+1)<0;
        assert item.listenerSerial(true,id)==0 && item.listenerSerial(true,id+1)==0;
        assert !q.claimPublication(id) && !q.stage(id+1) && q.stage(id) && !q.stage(id);
        assert !q.cancelExport(id) && q.claimPublication(id) && !q.claimPublication(id);
        rejected(()->q.published(id+1,URI));
        q.published(id,URI);
        rejected(()->q.published(id,URI));
        q.finish(true);
        assert q.next(false).serial==6;
        q.finish(false);
        assert q.next(false)==null;
        Journal reopen=new Journal(file);
        Item saved=reopen.get(id);
        assert saved.state==PUBLISHED && saved.result.equals(URI) && saved.command.isEmpty();
        assert new JtlExportQueue(reopen,A).next(true)==null;
    }

    private static void recovery(Path file) throws IOException {
        Journal journal=new Journal(file);
        JtlExportQueue q=new JtlExportQueue(journal,A);
        long id=q.export(1,EXPORT);
        q.preview(2,"ephemeral");
        Journal first=new Journal(file);
        assert first.get(id).attempts==0 && first.get(id).command.equals(EXPORT);
        q=new JtlExportQueue(first,A);
        assert q.next(false).id==id;
        String metered="{\"op\":\"export\",\"grade\":{\"_base\":31}}";
        q.remember(metered);
        assert q.current().attempts==1;
        Journal restart=new Journal(file);
        assert restart.needsCpu(A) && !restart.needsCpu(B);
        assert restart.get(id).state==QUEUED && restart.get(id).attempts==1;
        JtlExportQueue retry=new JtlExportQueue(restart,A);
        rejected(()->retry.next(false));
        Item again=retry.next(true);
        assert again.id==id && again.command.equals(metered) && again.attempts==2;
        Journal twice=new Journal(file);
        assert twice.get(id).state==FAILED && !twice.needsCpu(A);
        q=new JtlExportQueue(twice,A);
        assert q.next(true)==null;

        long staged=q.export(3,EXPORT);
        assert q.next(false).id==staged && q.stage(staged);
        Journal privateRender=new Journal(file);
        q=new JtlExportQueue(privateRender,A);
        Item rendered=q.next(true);
        assert rendered.id==staged && rendered.attempts==2 && rendered.command.equals(EXPORT);
        assert q.stage(staged) && q.claimPublication(staged);
        // Unknown commit point. Neither the first reopen nor a later one can claim it.
        for (int i=0;i<2;i++) {
            journal=new Journal(file);
            q=new JtlExportQueue(journal,A);
            assert journal.get(staged).state==UNCERTAIN && journal.get(staged).command.isEmpty();
            assert !q.claimPublication(staged) && q.next(true)==null;
        }
        long failedPublish=q.export(4,EXPORT);
        assert q.next(false).id==failedPublish && q.stage(failedPublish) && q.claimPublication(failedPublish);
        q.finish(true);
        assert journal.get(failedPublish).state==UNCERTAIN && q.next(true)==null;
    }

    private static void editors(Path file) throws IOException {
        Journal journal=new Journal(file);
        JtlExportQueue q=new JtlExportQueue(journal,A), other=new JtlExportQueue(journal,A);
        JtlExportQueue different=new JtlExportQueue(journal,B);
        long first=q.export(1,EXPORT), second=other.export(1,EXPORT), third=different.export(1,EXPORT);
        assert other.next(false)==null && !other.cancelExport(first) && !different.cancelExport(first);
        assert different.next(false).id==third && q.next(false).id==first;
        assert other.cancelExport(second) && !other.cancelExport(second);
        q.preview(2,"still waiting");
        assert q.cancelExport(first) && q.next(false)==null;
        assert q.current().listenerSerial(true,first)<0 && !q.stage(first);
        q.finish(true);
        assert q.next(false).serial==2;
        assert q.cancelPreview(2);
        q.finish(true);
        assert q.next(false)==null && different.current().id==third;
        different.finish(false);
        long interrupted=q.export(3,EXPORT), queued=q.export(4,EXPORT);
        assert q.next(false).id==interrupted;
        q.close(true);
        assert other.next(true).id==interrupted && other.current().attempts==2;
        other.finish(true);
        assert other.next(true).id==queued && other.current().attempts==1;
        other.finish(false);
        Journal saved=new Journal(file);
        assert saved.get(first).state==CANCELLED && saved.get(second).state==CANCELLED;
        assert saved.get(third).state==FAILED && saved.get(interrupted).state==FAILED;
    }

    private static void bounds(Path file) throws IOException {
        Journal journal=new Journal(file);
        JtlExportQueue q=new JtlExportQueue(journal,A);
        rejected(()->q.export(1,repeat('x',MAX_COMMAND+1)));
        rejected(()->q.export(0,EXPORT));
        rejected(()->new JtlExportQueue(journal,"unknown").export(1,EXPORT));
        String large=repeat('影',MAX_COMMAND);
        for (int i=1;i<=CAPACITY;i++) assert q.export(i,large)==i;
        rejected(()->q.export(9,EXPORT));
        assert new Journal(file).get(CAPACITY).command.equals(large);
        for (int i=2;i<=CAPACITY;i++) assert q.cancelExport(i);
        for (int i=CAPACITY+1;i<=HISTORY+3;i++) {
            assert q.export(i,EXPORT)==i;
            assert q.cancelExport(i);
        }
        Journal saved=new Journal(file);
        assert saved.get(1).state==QUEUED && saved.get(2)==null && saved.get(4)==null;
        assert saved.get(5).state==CANCELLED && saved.get(HISTORY+3).state==CANCELLED;
        assert new JtlExportQueue(saved,A).export(1,EXPORT)==HISTORY+4;
    }

    private static void invalid(Path file) throws IOException {
        JtlExportQueue q=new JtlExportQueue(new Journal(file),A);
        q.export(1,EXPORT);
        byte[] valid=Files.readAllBytes(file);
        Files.write(file.resolveSibling("bad.tmp"),new byte[]{0});
        assert new Journal(file).get(1).state==QUEUED;
        for (int n:new int[]{0,19,valid.length-1}) {
            Files.write(file,Arrays.copyOf(valid,n));
            rejected(()->new Journal(file));
        }
        for (int offset:new int[]{valid.length-1,0,11,15,23,24,27}) {
            byte[] bytes=valid.clone();
            bytes[offset]^=(byte)0xff;
            if (offset!=valid.length-1) { // Valid CRC over a malformed header, ID, state or source.
                CRC32 crc=new CRC32();
                crc.update(bytes,0,bytes.length-4);
                ByteBuffer.wrap(bytes).putInt(bytes.length-4,(int)crc.getValue());
            }
            Files.write(file,bytes);
            rejected(()->new Journal(file));
            assert Arrays.equals(bytes,Files.readAllBytes(file));
        }
        Files.write(file,new byte[512*1024+1]);
        rejected(()->new Journal(file));
        JtlExportQueue previewOnly=new JtlExportQueue(null,A);
        previewOnly.preview(1,"preview");
        assert !previewOnly.next(false).export();
        rejected(()->previewOnly.export(2,EXPORT));
    }

    public static void main(String[] args) throws IOException {
        Path dir=Files.createTempDirectory("jtl-journal");
        try {
            ordering(dir.resolve("order"));
            recovery(dir.resolve("restart"));
            editors(dir.resolve("editors"));
            bounds(dir.resolve("limits"));
            invalid(dir.resolve("bad"));
        } finally {
            try (java.nio.file.DirectoryStream<Path> files=Files.newDirectoryStream(dir)) {
                for (Path file:files) Files.delete(file);
            }
            Files.delete(dir);
        }
        System.out.println("JtlExportQueueTest passed");
    }
}
