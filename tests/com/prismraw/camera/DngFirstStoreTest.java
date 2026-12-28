package com.prismraw.camera;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.zip.CRC32;
import static com.prismraw.camera.DngFirstStore.*;
import static com.prismraw.camera.ProcessingModel.Kind;
import static com.prismraw.camera.ProcessingModel.Retry;

public final class DngFirstStoreTest {
    private static final String ID="aabbcc112233", URI="content://media/external/images/media/244";
    interface Attempt { void run() throws Exception; }
    private static void reject(Attempt operation) throws Exception {
        try { operation.run(); throw new AssertionError("unsafe transition"); }
        catch (IOException expected) {}
    }

    private static void primary(Path root,Entry e) throws IOException {
        Path dir=root.resolve(e.id);
        byte[] frame=new byte[16440];
        frame[0]=frame[1]='I'; frame[2]=42;
        CRC32 crc=new CRC32(); crc.update(frame,0,16384);
        atomic(dir.resolve("verified"),(e.offer()+" "+frame.length+" "+crc.getValue()).getBytes(StandardCharsets.US_ASCII));
        atomic(dir.resolve("primary.dng"),frame);
    }

    private static void lifecycle(Path root) throws Exception {
        DngFirstStore db=new DngFirstStore(root);
        Entry start=db.create(ID,Kind.NANO,"Nano.dng","n7-42",18496,13888,"");
        assert start.state==State.PREPARING;
        reject(()->db.claim(start));
        reject(()->db.acknowledge(ID,URI));
        reject(()->db.create(ID,Kind.NANO,"other.dng","n7-32",18496,13888,""));
        primary(root,start);
        Entry ready=new DngFirstStore(root).read(ID);
        assert ready.state==State.READY && ProcessingModel.original(ready).retry==Retry.PUBLISH_DNG;
        reject(()->db.discard(start));
        Path dng=db.claim(ready).toPath();
        DngFirstStore restart=new DngFirstStore(root);
        Entry claimed=restart.read(ID);
        assert claimed.state==State.CLAIMED && Files.exists(dng);
        assert ProcessingModel.original(claimed).retry==Retry.NONE;
        reject(()->restart.claim(ready));
        reject(()->restart.discard(ready));
        reject(()->restart.acknowledge(ID,""));
        assert Files.exists(dng);
        Entry pending=restart.acknowledge(ID,URI);
        assert !Files.exists(dng) && db.read(ID).state==State.DEFERRED;
        assert ProcessingModel.original(pending).retry==Retry.DEVELOP;
        reject(()->db.claim(ready));
        reject(()->restart.acknowledge(ID,URI));
        db.develop(pending,false);
        Entry failed=new DngFirstStore(root).scan().get(0);
        assert failed.uri.equals(URI) && failed.state==State.FAILED;
        assert ProcessingModel.original(failed).retry==Retry.DEVELOP;
        reject(()->db.discard(pending));
        reject(()->db.claim(failed));
        restart.develop(failed,true);
        Entry done=db.read(ID);
        assert done.state==State.EXPORTED;
        reject(()->db.develop(failed,false));
        // Restart between the durable export acknowledgement and private cleanup.
        assert new DngFirstStore(root).scan().isEmpty() && !Files.exists(root.resolve(ID));
    }

    private static void evidence(Path root) throws Exception {
        DngFirstStore db=new DngFirstStore(root);
        Entry e=db.create(ID,Kind.NIGHT,"Night.dng","n7-534",8192,6144,"");
        primary(root,e);
        Entry ready=db.read(ID);
        Path dir=root.resolve(ID), file=dir.resolve("primary.dng");
        byte[] record=Files.readAllBytes(dir.resolve("record"));
        byte[] damaged=record.clone();
        damaged[damaged.length-1]^=1;
        atomic(dir.resolve("record"),damaged);
        reject(()->db.claim(ready));
        assert db.scan().isEmpty() && Files.exists(file);
        atomic(dir.resolve("record"),record);
        Files.write(file,new byte[]{1},StandardOpenOption.APPEND);
        reject(()->db.claim(ready));
        primary(root,e);
        try (RandomAccessFile out=new RandomAccessFile(file.toFile(),"rw")) {
            out.seek(144);out.write(5);
        }
        reject(()->db.claim(ready));
        primary(root,e);
        Files.write(dir.resolve("unknown"),new byte[1]);
        reject(()->db.discard(ready));
        Files.delete(dir.resolve("unknown"));
        db.discard(ready);
        reject(()->db.create("../invalid",Kind.NIGHT,"Night.dng","n7-534",8192,6144,""));
        Entry single=db.create(ID,Kind.RAW,"Single.dng","",9248,6944,URI);
        assert single.state==State.DEFERRED && single.published();
        reject(()->db.claim(single));
        db.discard(single);
        for (int i=0;i<LIMIT;i++)
            db.create(String.format(Locale.ROOT,"%012x",i),Kind.RAW,"Single.dng","",9248,6944,URI+i);
        reject(()->db.create(ID,Kind.RAW,"last.dng","",9248,6944,URI));
        assert db.scan().size()==LIMIT;
    }

    private static void privateCopy(Path root) throws Exception {
        DngFirstStore db=new DngFirstStore(root);
        Entry start=db.create(ID,Kind.NANO,"Nano.dng","n7-42",8064,6048,"");
        primary(root,start);
        Entry ready=db.read(ID);
        Path original=root.resolve(ID).resolve("primary.dng");
        Path cache=Files.copy(original,root.resolveSibling("result.dng"));
        assert db.matchesPacked(ready,original) && db.matchesPacked(ready,cache);
        try (RandomAccessFile out=new RandomAccessFile(cache.toFile(),"rw")) {
            out.seek(ready.bytes-1);
            out.write(1);
        }
        assert !db.matchesPacked(ready,cache);
        Files.delete(cache);
        assert !db.matchesPacked(ready,cache);
        assert db.claim(ready).toPath().equals(original);
        reject(()->db.claim(ready));
    }

    private static void pack(Path root) throws IOException {
        Path dir=Files.createDirectory(root.resolve("n7-42"));
        for (String f:new String[]{"n7-dng.json","n7-classic.json","0.dng","result.dng"})
            Files.write(dir.resolve(f),new byte[f.equals("result.dng")?16384+96:8]);
        Files.write(dir.resolve("dng-first"),ID.getBytes(StandardCharsets.US_ASCII));
        RecoveryFiles.seal(dir,ID);
        RecoveryFiles retained=RecoveryFiles.scan(root,Collections.emptySet()).get(0);
        assert retained.sealed && !retained.has("result.jpg") && !retained.has("dng-preview.jpg")
                && retained.matchesRaster(2,2,4,4,false);
        Files.delete(dir.resolve("dng-first"));
        assert !RecoveryFiles.scan(root,Collections.emptySet()).get(0).sealed;
    }

    private static void limits() {
        assert !large(8000,6000) && large(8192,6144) && large(9248,6944);
        assert dimension(18496,18496)==1600 && dimension(13888,18496)==1201;
        long gib=1L<<30;
        assert JtlColor.importProblem(9248,6944,false,gib,0)==null;
        assert JtlColor.importProblem(9248,6944,true,gib,gib).contains("内存");
        assert JtlColor.importProblem(9248,6944,true,2*gib,0).contains("空间");
        assert JtlColor.importProblem(9248,6944,true,2*gib,gib)==null;
        assert JtlColor.importProblem(18496,13888,false,8*gib,gib)!=null;
        CaptureBudget.Geometry g=CaptureBudgetTest.stream(9248,6944,RawLayout.Format.RAW_SENSOR);
        CaptureBudget.Decision full=CaptureBudget.evaluate(CaptureBudgetTest.NANO,g,CaptureBudgetTest.FULL);
        assert full.accepted() && full.estimate.outputBytes==8L*18496*13888;
        assert !CaptureBudget.evaluate(CaptureBudgetTest.NIGHT,g,CaptureBudgetTest.FULL).accepted();
    }

    public static void main(String[] args) throws Exception {
        Path root=Files.createTempDirectory("dng-first-");
        try {
            limits();
            lifecycle(root.resolve("ledger"));
            evidence(root.resolve("ledger"));
            privateCopy(root.resolve("copy"));
            pack(root);
        } finally {
            try (java.util.stream.Stream<Path> paths=Files.walk(root)) {
                for (Path p:paths.sorted(Comparator.reverseOrder()).toArray(Path[]::new)) Files.deleteIfExists(p);
            }
        }
        System.out.println("DngFirstStoreTest OK");
    }
}
