package com.prismraw.camera;

import java.io.*;
import java.nio.channels.FileChannel;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.zip.CRC32;
import static java.nio.file.LinkOption.NOFOLLOW_LINKS;
import static com.prismraw.camera.ProcessingModel.Kind;

/** One private directory per original. A claim is never removed to retry publication. */
final class DngFirstStore {
    static final int LIMIT=64, EDGE=1600;
    static final String KEY="largeDngFirst";
    enum State { PREPARING, READY, CLAIMED, DEFERRED, FAILED, EXPORTED }
    final Path root;

    DngFirstStore(Path root) { this.root=root; }

    static boolean large(int w,int h) {
        return w>0 && h>0 && (long)w*h>48000000L;
    }

    static int dimension(int n,int edge) {
        return (int)((EDGE*(long)n+edge/2)/edge);
    }

    static final class Entry {
        final String id, name, folder, uri;
        final Kind kind;
        final int width,height;
        final State state;
        final long bytes;
        Entry(String id,Kind kind,String name,String folder,int w,int h,String uri,State state,long bytes) {
            this.id=id; this.kind=kind; this.name=name; this.folder=folder;
            width=w; height=h; this.uri=uri; this.state=state; this.bytes=bytes;
        }
        Entry change(State next,String uri,long size) {
            return new Entry(id,kind,name,folder,width,height,uri,next,size);
        }
        boolean published() { return !uri.isEmpty(); }
        String offer() { return id+" "+kind+" "+width+" "+height; }
        String outcome() {
            if (state==State.READY) return "DNG 已封装，请在「处理与恢复」中保存到相册";
            if (state==State.CLAIMED) return "DNG 保存状态未确认，请先检查相册";
            return "DNG 已保存，可在「处理与恢复」中显影";
        }
    }

    private static void require(boolean value) throws IOException {
        if (!value) throw new IOException("DNG 记录已改变或不完整");
    }

    private Path dir(String id) throws IOException {
        require(id.matches("[0-9a-f]{12}"));
        Path d=root.resolve(id);
        require(Files.isDirectory(root,NOFOLLOW_LINKS) && Files.isDirectory(d,NOFOLLOW_LINKS));
        return d;
    }

    private static void sync(Path dir) {
        try (FileChannel ch=FileChannel.open(dir,StandardOpenOption.READ)) { ch.force(true); }
        catch (IOException | UnsupportedOperationException ignored) { /* Some hosts cannot fsync directories. */ }
    }

    static void atomic(Path file,byte[] data) throws IOException {
        Path temp=Files.createTempFile(file.getParent(),"update-",".tmp");
        try {
            try (FileOutputStream out=new FileOutputStream(temp.toFile())) {
                out.write(data);
                out.getFD().sync();
            }
            Files.move(temp,file,StandardCopyOption.REPLACE_EXISTING,StandardCopyOption.ATOMIC_MOVE);
            sync(file.getParent());
        } finally { Files.deleteIfExists(temp); }
    }

    private static byte[] small(Path p,int limit) throws IOException {
        require(Files.isRegularFile(p,NOFOLLOW_LINKS));
        long size=Files.size(p);
        require(size<=limit);
        byte[] bytes=new byte[(int)size];
        try (DataInputStream in=new DataInputStream(Files.newInputStream(p,NOFOLLOW_LINKS))) {
            in.readFully(bytes);
            require(in.read()==-1);
        }
        return bytes;
    }

    private void save(Entry e) throws IOException {
        ByteArrayOutputStream bytes=new ByteArrayOutputStream();
        DataOutputStream out=new DataOutputStream(bytes);
        out.writeInt(0x444e4731);
        out.writeUTF(e.id); out.writeUTF(e.kind.name()); out.writeUTF(e.name); out.writeUTF(e.folder);
        out.writeInt(e.width); out.writeInt(e.height);
        out.writeUTF(e.state.name()); out.writeUTF(e.uri); out.writeLong(e.bytes);
        CRC32 crc=new CRC32();
        crc.update(bytes.toByteArray());
        out.writeInt((int)crc.getValue());
        require(bytes.size()<=4096);
        atomic(dir(e.id).resolve("record"),bytes.toByteArray());
    }

    void checkCapacity() throws IOException {
        Files.createDirectories(root);
        require(Files.isDirectory(root,NOFOLLOW_LINKS));
        try (DirectoryStream<Path> dirs=Files.newDirectoryStream(root)) {
            int count=0;
            for (Path ignored:dirs) if (++count>=LIMIT) throw new IOException("待处理的大图过多，请先整理处理记录");
        }
    }

    Entry create(String id,Kind kind,String name,String folder,int w,int h,String uri) throws IOException {
        require(id.matches("[0-9a-f]{12}") && name.matches("[^/\\\\]{1,200}\\.dng") && large(w,h)
                && (kind==Kind.RAW ? uri.startsWith("content://") && uri.length()<=2048 && folder.isEmpty()
                : (kind==Kind.NANO || kind==Kind.NIGHT) && uri.isEmpty() && folder.matches("n7-[0-9]{1,20}")));
        checkCapacity();
        Path d=Files.createDirectory(root.resolve(id));
        sync(root);
        Entry e=new Entry(id,kind,name,folder,w,h,uri,uri.isEmpty()?State.PREPARING:State.DEFERRED,0);
        try {
            save(e);
            if (uri.isEmpty()) atomic(d.resolve("offer"),e.offer().getBytes(StandardCharsets.US_ASCII));
            return e;
        } catch (IOException failed) {
            Files.deleteIfExists(d.resolve("record"));
            Files.deleteIfExists(d.resolve("offer"));
            Files.deleteIfExists(d);
            throw failed;
        }
    }

    Entry read(String id) throws IOException {
        Path d=dir(id);
        byte[] bytes=small(d.resolve("record"),4096);
        require(bytes.length>8);
        CRC32 crc=new CRC32(); crc.update(bytes,0,bytes.length-4);
        DataInputStream in=new DataInputStream(new ByteArrayInputStream(bytes));
        require(in.readInt()==0x444e4731 && id.equals(in.readUTF()));
        try {
            Kind kind=Kind.valueOf(in.readUTF());
            String name=in.readUTF(),folder=in.readUTF();
            int w=in.readInt(),h=in.readInt();
            State state=State.valueOf(in.readUTF());
            Entry e=new Entry(id,kind,name,folder,w,h,in.readUTF(),state,in.readLong());
            require(in.readInt()==(int)crc.getValue() && in.available()==0);
            if (state!=State.PREPARING) {
                require(e.uri.startsWith("content://") &&
                        (state==State.DEFERRED || state==State.FAILED || state==State.EXPORTED));
                return e;
            }
            if (Files.exists(d.resolve("claim"),NOFOLLOW_LINKS)) return e.change(State.CLAIMED,"",0);
            if (!Files.exists(d.resolve("primary.dng"),NOFOLLOW_LINKS)) return e;
            long size=verify(e);
            return e.change(State.READY,"",size);
        } catch (IllegalArgumentException bad) { throw new IOException("无效的 DNG 记录",bad); }
    }

    // Python verifies the full strip table and TIFF metadata before committing this inode.
    // Recheck the bounded receipt, geometry, byte count and complete reserved header on retry.
    private long verify(Entry e) throws IOException {
        Path d=dir(e.id), file=d.resolve("primary.dng");
        require(Files.isRegularFile(file,NOFOLLOW_LINKS));
        long size=Files.size(file);
        require(size>16384 && size<=0xffffffffL);
        byte[] header=new byte[16384];
        try (DataInputStream in=new DataInputStream(Files.newInputStream(file,NOFOLLOW_LINKS))) {
            in.readFully(header);
        }
        require(header[0]=='I' && header[1]=='I' && header[2]==42 && header[3]==0);
        CRC32 crc=new CRC32(); crc.update(header);
        String proof=e.offer()+" "+size+" "+crc.getValue();
        require(proof.equals(new String(small(d.resolve("verified"),160),StandardCharsets.US_ASCII)));
        return size;
    }

    List<Entry> scan() throws IOException {
        List<Entry> entries=new ArrayList<>();
        if (!Files.isDirectory(root,NOFOLLOW_LINKS)) return entries;
        try (DirectoryStream<Path> files=Files.newDirectoryStream(root)) {
            int count=0;
            for (Path f:files) {
                if (++count>LIMIT) break;
                try {
                    Entry e=read(f.getFileName().toString());
                    if (e.state==State.EXPORTED) discard(e);
                    else entries.add(e);
                }
                catch (IOException damaged) { /* No authority to publish or erase unknown files. */ }
            }
        }
        return entries;
    }

    private Entry current(Entry expected) throws IOException {
        Entry e=read(expected.id);
        require(e.state==expected.state && e.uri.equals(expected.uri) && e.offer().equals(expected.offer())
                && e.folder.equals(expected.folder) && e.name.equals(expected.name) && e.bytes==expected.bytes);
        return e;
    }

    // A denied hard link can leave a separate cache copy. The verified private
    // inode is still the only publication source, including after a restart.
    boolean matchesPacked(Entry e,Path cache) throws IOException {
        Path primary=dir(e.id).resolve("primary.dng");
        if (e.state!=State.READY || !Files.isRegularFile(cache,NOFOLLOW_LINKS)
                || !Files.isRegularFile(primary,NOFOLLOW_LINKS)
                || Files.size(cache)!=e.bytes || Files.size(primary)!=e.bytes) return false;
        if (Files.isSameFile(cache,primary)) return true;
        byte[] a=new byte[128<<10],b=new byte[a.length];
        try (DataInputStream source=new DataInputStream(Files.newInputStream(primary,NOFOLLOW_LINKS));
             DataInputStream result=new DataInputStream(Files.newInputStream(cache,NOFOLLOW_LINKS))) {
            for (long left=e.bytes;left>0;left-=a.length) {
                int n=(int)Math.min(left,a.length);
                source.readFully(a,0,n);
                result.readFully(b,0,n);
                if (!Arrays.equals(a,b)) return false;
            }
            return source.read()==-1 && result.read()==-1;
        }
    }

    File claim(Entry expected) throws IOException {
        Entry e=current(expected);
        require(e.state==State.READY);
        Path d=dir(e.id);
        Files.createFile(d.resolve("claim")); // CREATE_NEW is the one publication owner.
        sync(d);
        return d.resolve("primary.dng").toFile();
    }

    Entry acknowledge(String id,String uri) throws IOException {
        Entry e=read(id);
        require(e.state==State.CLAIMED && uri.startsWith("content://") && uri.length()<=2048);
        Entry published=e.change(State.DEFERRED,uri,verify(e));
        save(published);
        try { Files.deleteIfExists(dir(id).resolve("primary.dng")); }
        catch (IOException retained) { /* The synced URI wins. Cleanup can finish at discard. */ }
        return published;
    }

    void develop(Entry expected,boolean success) throws IOException {
        Entry e=current(expected);
        require(e.published() && e.state!=State.EXPORTED);
        save(e.change(success?State.EXPORTED:State.FAILED,e.uri,e.bytes));
    }

    void discard(Entry expected) throws IOException {
        Entry e=current(expected);
        Path d=dir(e.id);
        Set<String> names=new HashSet<>(Arrays.asList("offer","verified","primary.dng","claim","record"));
        try (DirectoryStream<Path> files=Files.newDirectoryStream(d)) {
            for (Path p:files) require(names.contains(p.getFileName().toString()) && Files.isRegularFile(p,NOFOLLOW_LINKS));
        }
        for (String s:new String[]{"primary.dng","verified","offer","record","claim"}) Files.deleteIfExists(d.resolve(s));
        Files.delete(d);
        sync(root);
    }
}
