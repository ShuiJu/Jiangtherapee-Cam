package com.prismraw.camera;

import java.io.IOException;
import java.nio.file.*;
import java.util.*;
import static com.prismraw.camera.ProcessingModel.*;

public final class RecoveryFilesTest {
    private static final Set<String> NONE=Collections.emptySet();
    private static final String ID="112233aabbcc";
    private interface Action { void run() throws Exception; }
    private static void refuse(Action action) throws Exception {
        try { action.run(); throw new AssertionError("expected refusal"); }
        catch (IOException expected) {}
    }

    private static RecoveryFiles only(Path root) throws IOException {
        List<RecoveryFiles> jobs=RecoveryFiles.scan(root,NONE);
        assert jobs.size()==1 : jobs.size();
        return jobs.get(0);
    }

    private static void retained(Path root) throws Exception {
        Path dir=Files.createDirectory(root.resolve("n7-104"));
        Path runtime=Files.createDirectory(dir.resolve("runtime"));
        Files.write(runtime.resolve("n7_dng.py"),new byte[]{1});
        for (String name:RecoveryFiles.INPUTS) {
            if (!name.equals("n7-render.bin") && !name.equals("0.dng"))
                Files.write(dir.resolve(name),new byte[name.equals("night.flag") ? 0 :
                        name.equals("result.dng") ? 16384+24 : 12]);
        }
        assert only(root).kind==Kind.NIGHT && !only(root).sealed;
        refuse(()->RecoveryFiles.seal(dir,ID));
        Files.write(dir.resolve("0.dng"),new byte[24]);
        assert !only(root).sealed; // Presence never authorizes a retry.
        RecoveryFiles.seal(dir,ID);
        RecoveryFiles ready=only(root);
        assert ready.sealed && ready.raws==1 && ready.id.equals(ID);
        assert ready.matchesRaster(2,2,2,2,true) && !ready.matchesRaster(2,2,4,4,false);
        assert !ready.matchesRaster(1,4,1,4,true) && !ready.matchesRaster(4,4,4,4,true);
        assert ready.fits(512L<<20,512L<<20) && !ready.fits(0,Long.MAX_VALUE) && !ready.fits(Long.MAX_VALUE,0);
        assert RecoveryFiles.scan(root,Collections.singleton(ready.folder)).isEmpty();
        assert !ready.discard(root,NONE,false);
        refuse(()->ready.discard(root,Collections.singleton(ready.folder),true));
        Row row=new Row(ID,Kind.NIGHT,State.INTERRUPTED,Stage.PACK,-1,-1,0,0,"","",false,Retry.NONE,false);
        assert row.files(ready.describe(),true,true,false).retry==Retry.PACK;
        ready.claim(root);
        refuse(()->ready.claim(root));
        RecoveryFiles claimed=only(root);
        assert claimed.claimed && !claimed.sealed;
        Row locked=row.files(claimed.describe(),true,true,true);
        assert locked.state==State.UNCERTAIN && locked.retry==Retry.NONE;
        assert locked.files("stale",true,true,false).retry==Retry.NONE;
        assert claimed.discard(root,NONE,true) && !Files.exists(dir);

        Path nano=Files.createDirectory(root.resolve("n7-201"));
        for (int i=0;i<6;i++) Files.write(nano.resolve(RecoveryFiles.INPUTS[i]),new byte[i==2 ? 17000 : 10]);
        RecoveryFiles.seal(nano,ID);
        RecoveryFiles old=only(root);
        assert old.kind==Kind.NANO && old.sealed;
        Files.write(nano.resolve("result.jpg"),new byte[20]);
        refuse(()->old.claim(root));
        refuse(()->old.discard(root,NONE,true));
        assert !only(root).sealed && only(root).discard(root,NONE,true);
    }

    private static void bounds(Path root) throws Exception {
        Path other=Files.createDirectory(root.resolve("n7-user"));
        Path sentinel=Files.write(other.resolve("0.dng"),new byte[1]);
        Path spool=Files.createDirectory(root.resolve("n7-capture-902"));
        Files.write(spool.resolve("1001.raw"),new byte[42]);
        assert only(root).spool && only(root).raws==1 && !only(root).sealed;
        RecoveryFiles before=only(root);
        Job job=new Job(ID,Kind.NANO,()->0L,row->{});
        job.spool(spool.toFile());
        job.location("n7-201");
        assert RecoveryFiles.scan(root,RecoveryFiles.active).isEmpty();
        refuse(()->before.discard(root,RecoveryFiles.active,true));
        job.finish(State.FAILED,"");
        assert RecoveryFiles.scan(root,RecoveryFiles.active).isEmpty();
        RecoveryFiles.active.clear(); // process restart
        Path nested=Files.createDirectory(spool.resolve("unexpected"));
        assert RecoveryFiles.scan(root,NONE).isEmpty();
        Files.delete(nested);
        Path link=spool.resolve("1002.raw");
        try { Files.createSymbolicLink(link,sentinel); }
        catch (UnsupportedOperationException | FileSystemException denied) { /* Windows without link privileges */ }
        if (Files.isSymbolicLink(link)) {
            assert RecoveryFiles.scan(root,NONE).isEmpty();
            Files.delete(link);
        }
        for (int i=0;i<RecoveryFiles.FILE_LIMIT;i++) Files.createFile(spool.resolve(i+".raw"));
        assert RecoveryFiles.scan(root,NONE).isEmpty();
        Files.delete(spool.resolve("0.raw"));
        assert only(root).discard(root,NONE,true);
        assert Files.exists(sentinel);
        Files.delete(sentinel); Files.delete(other);
        for (int i=0;i<RecoveryFiles.ROOT_LIMIT+2;i++)
            Files.createFile(Files.createDirectory(root.resolve("n7-"+i)).resolve("alignment.log"));
        assert RecoveryFiles.scan(root,NONE).size()==RecoveryFiles.ROOT_LIMIT;
        for (int i=0;i<RecoveryFiles.ROOT_LIMIT+2;i++) {
            Path dir=root.resolve("n7-"+i);
            Files.delete(dir.resolve("alignment.log")); Files.delete(dir);
        }
    }

    public static void main(String[] args) throws Exception {
        Path root=Files.createTempDirectory("recovery-test");
        retained(root);
        bounds(root);
        Files.delete(root);
        System.out.println("RecoveryFilesTest OK");
    }
}
