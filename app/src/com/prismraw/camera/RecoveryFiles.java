package com.prismraw.camera;

import java.io.*;
import java.nio.file.*;
import java.nio.file.attribute.BasicFileAttributes;
import java.util.*;
import static java.nio.file.LinkOption.NOFOLLOW_LINKS;

/** Only private job directories and their extracted runtime. Never follow a link or load a raster. */
final class RecoveryFiles {
    static final Set<String> active=java.util.concurrent.ConcurrentHashMap.newKeySet();
    static final int ROOT_LIMIT=128, FILE_LIMIT=192;
    static final String READY="pack.ready", CLAIM="publish.claim";
    static final String[] INPUTS={"n7-dng.json","n7-classic.json","result.dng","0.dng",
            "result.jpg","dng-preview.jpg","n7-render.bin","night.flag"};
    private static final long[] LIMITS={65536,262144,0xffffffffL,512L<<20,256L<<20,32L<<20,16L<<20,0};
    final Path dir;
    final String folder;
    final boolean spool, claimed, sealed;
    final int raws;
    final long bytes;
    final String id;
    final ProcessingModel.Kind kind;
    private final Map<String,String> entries;
    private final String identity;

    private static String stamp(BasicFileAttributes a) {
        return a.fileKey()+"/"+a.size()+"/"+a.lastModifiedTime();
    }

    private RecoveryFiles(Path root,Path path) throws IOException {
        dir=path;
        folder=dir.getFileName().toString();
        if (!root.equals(dir.getParent()) || !folder.matches("n7-(capture-|repack-)?[0-9]{1,20}"))
            throw new IOException("目录不匹配");
        spool=folder.startsWith("n7-capture-");
        BasicFileAttributes a=Files.readAttributes(dir,BasicFileAttributes.class,NOFOLLOW_LINKS);
        if (!a.isDirectory()) throw new IOException("目录不可用");
        identity=stamp(a);
        entries=new HashMap<>();
        long sum=0;
        int count=0;
        try (DirectoryStream<Path> files=Files.newDirectoryStream(dir)) {
            for (Path f:files) {
                if (entries.size()>=FILE_LIMIT) throw new IOException("文件过多");
                String name=f.getFileName().toString();
                BasicFileAttributes attr=Files.readAttributes(f,BasicFileAttributes.class,NOFOLLOW_LINKS);
                if (!spool && name.equals("runtime") && attr.isDirectory()) {
                    entries.put(name,stamp(attr));
                    try (DirectoryStream<Path> modules=Files.newDirectoryStream(f)) {
                        for (Path module:modules) {
                            BasicFileAttributes m=Files.readAttributes(module,BasicFileAttributes.class,NOFOLLOW_LINKS);
                            if (!m.isRegularFile() || entries.size()>=FILE_LIMIT)
                                throw new IOException("运行目录异常");
                            entries.put("runtime/"+module.getFileName(),stamp(m));
                            sum=Math.addExact(sum,m.size());
                        }
                    }
                    continue;
                }
                if (!attr.isRegularFile() || spool && !name.matches("[0-9]+[.]raw"))
                    throw new IOException("目录包含未知项目");
                entries.put(name,stamp(attr));
                if (attr.size()>0 && name.matches("[0-9]+[.](raw|dng)")) count++;
                sum=Math.addExact(sum,attr.size());
            }
        }
        bytes=sum;
        raws=count;
        if (entries.isEmpty() || !spool && !entries.containsKey("n7-classic.json") &&
                !entries.containsKey("alignment.log") && !entries.containsKey("n7-dng.json"))
            throw new IOException("未识别的缓存目录");
        claimed=entries.containsKey(CLAIM);
        String key="";
        boolean valid=false;
        if ((claimed || entries.containsKey(READY)) && folder.matches("n7-[0-9]+")) {
            Path receipt=dir.resolve(claimed ? CLAIM : READY);
            try (DataInputStream in=new DataInputStream(Files.newInputStream(receipt,NOFOLLOW_LINKS))) {
                if (Files.size(receipt)<=4096 && in.readUTF().equals(folder)) {
                    key=in.readUTF();
                    valid=key.matches("[0-9a-f]{12}") && inputs().equals(in.readUTF()) && in.read()==-1;
                }
            } catch (IOException missing) { valid=false; }
        }
        id=key.matches("[0-9a-f]{12}") ? key : "";
        sealed=valid && !claimed;
        kind=entries.containsKey("night.flag") ? ProcessingModel.Kind.NIGHT :
                entries.containsKey("n7-classic.json") ? ProcessingModel.Kind.NANO : ProcessingModel.Kind.BURST;
    }

    private String inputs() throws IOException {
        StringBuilder proof=new StringBuilder();
        boolean deferred=entries.containsKey("dng-first");
        if (deferred) {
            if (Files.size(dir.resolve("dng-first"))!=12 || entries.containsKey("result.jpg"))
                throw new IOException("原片任务标记无效");
            proof.append("dng-first=").append(entries.get("dng-first")).append('\n');
        }
        for (int i=0;i<INPUTS.length;i++) {
            String file=INPUTS[i];
            if (deferred && file.equals("result.jpg")) continue;
            if (deferred && file.equals("dng-preview.jpg") && !entries.containsKey(file)) continue;
            if (i>=6 && !entries.containsKey(file)) continue;
            if (!entries.containsKey(file)) throw new IOException("封装输入缺失");
            long n=Files.size(dir.resolve(file));
            if (n>LIMITS[i] || n==0 && i!=7 || i==2 && n<=16384)
                throw new IOException("封装输入不完整");
            proof.append(file).append('=').append(entries.get(file)).append('\n');
        }
        return proof.toString();
    }

    // Called only after the non-streaming writer exited with an error, before any publication.
    static void seal(Path dir,String id) throws IOException {
        RecoveryFiles job=new RecoveryFiles(dir.getParent(),dir);
        String proof=job.inputs();
        Path tmp=dir.resolve("pack.receipt.tmp");
        try (FileOutputStream raw=new FileOutputStream(tmp.toFile());
             DataOutputStream out=new DataOutputStream(raw)) {
            out.writeUTF(job.folder);
            out.writeUTF(id);
            out.writeUTF(proof);
            raw.getFD().sync();
        }
        Files.move(tmp,dir.resolve(READY),StandardCopyOption.ATOMIC_MOVE);
    }

    static List<RecoveryFiles> scan(Path root,Set<String> active) throws IOException {
        List<RecoveryFiles> result=new ArrayList<>();
        try (DirectoryStream<Path> files=Files.newDirectoryStream(root)) {
            int visited=0;
            for (Path entry:files) {
                if (++visited>ROOT_LIMIT) break;
                if (active.contains(entry.getFileName().toString())) continue;
                try { result.add(new RecoveryFiles(root,entry)); }
                catch (IOException | DirectoryIteratorException | ArithmeticException ignored) {}
            }
        }
        return result;
    }

    boolean has(String file) { return entries.containsKey(file); }

    boolean matchesRaster(int w,int h,int width,int height,boolean night) throws IOException {
        int scale=night ? 1 : 2;
        return sealed && (kind==ProcessingModel.Kind.NIGHT)==night && w>0 && h>0 &&
                w<=16384 && h<=16384 && ((w|h)&1)==0 && (long)w*h<=128000000 &&
                width==scale*w && height==scale*h &&
                Files.size(dir.resolve("result.dng"))==16384+6L*width*height;
    }

    String describe() {
        return "应用缓存 / "+folder+"  ·  "+(bytes>>20)+" MiB\n"+
                (sealed ? "保留了封装输入" : "原始文件 "+raws+" 份，无法直接重放");
    }

    boolean fits(long memory,long disk) {
        long reserve=128L<<20;
        return sealed && bytes<=(Long.MAX_VALUE-reserve)/4 &&
                memory>=reserve+bytes && disk>=reserve+4*bytes;
    }

    void verify(Path root,Set<String> active) throws IOException {
        RecoveryFiles fresh=new RecoveryFiles(root,dir);
        if (active.contains(folder) || !identity.equals(fresh.identity) || !entries.equals(fresh.entries)
                || sealed!=fresh.sealed || !id.equals(fresh.id))
            throw new IOException("缓存已变动，请刷新");
    }

    void claim(Path root) throws IOException {
        verify(root,Collections.emptySet());
        if (!sealed || !Files.notExists(dir.resolve(CLAIM),NOFOLLOW_LINKS))
            throw new IOException("保存状态未确认");
        Files.move(dir.resolve(READY),dir.resolve(CLAIM),StandardCopyOption.ATOMIC_MOVE);
    }

    boolean discard(Path root,Set<String> active,boolean confirmed) throws IOException {
        if (!confirmed) return false;
        verify(root,active);
        // Remove replay permission first. Interrupted cleanup must never enable a second publish.
        if (has(READY)) Files.delete(dir.resolve(READY));
        for (String name:entries.keySet()) if (!name.equals(READY) && !name.equals(CLAIM) && !name.equals("runtime"))
            Files.delete(dir.resolve(name));
        if (has("runtime")) Files.delete(dir.resolve("runtime"));
        if (claimed) Files.delete(dir.resolve(CLAIM));
        Files.delete(dir);
        return true;
    }
}
