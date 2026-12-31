package com.prismraw.camera;

import java.io.*;
import java.nio.file.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.concurrent.TimeUnit;
import java.util.zip.CRC32;

/** A single-process journal shared by all editors. Each editor owns one replaceable preview. */
final class JtlExportQueue {
    static final int CAPACITY = 8, HISTORY = 32, MAX_COMMAND = 16384;
    enum State { QUEUED, RUNNING, STAGED, PUBLISHING, PUBLISHED, FAILED, CANCELLED, UNCERTAIN }
    static long now() { return TimeUnit.NANOSECONDS.toMillis(System.nanoTime()); }

    static final class Item {
        final long id; // zero is reserved for ephemeral preview work
        final String source, command, result;
        final int serial, attempts;
        final State state;
        final long started, changed; // Monotonic, local to this process. JEQ1 has no timestamps.
        final String failure;

        Item(long id, String source, int serial, String command, int attempts, State state, String result) {
            this(id,source,serial,command,attempts,state,result,now(),now(),"");
        }

        private Item(long id, String source, int serial, String command, int attempts, State state,
                     String result,long started,long changed,String failure) {
            this.failure=failure;
            this.started=started; this.changed=changed;
            this.id=id; this.source=source; this.serial=serial; this.command=command;
            this.attempts=attempts; this.state=state; this.result=result;
        }

        boolean export() { return id != 0; }
        boolean live() { return state==State.QUEUED || state==State.RUNNING ||
                state==State.STAGED || state==State.PUBLISHING; }

        Item to(State next, String value) {
            int count = attempts + (next==State.RUNNING && state==State.QUEUED ? 1 : 0);
            String payload = next==State.RUNNING ? value :
                    next==State.QUEUED || next==State.STAGED ? command : "";
            return new Item(id, source, serial, payload, count, next, next==State.PUBLISHED ? value : "",
                    started,next==state ? changed : now(),next==State.FAILED ? value : "");
        }

        // Negative means suppress. Zero bypasses ColorActivity's preview serial check.
        int listenerSerial(boolean terminal, long requestedExport) {
            if (state==State.CANCELLED) return -1;
            if (!export()) return serial;
            if (terminal) return 0;
            return id==requestedExport ? serial : -1;
        }

        boolean accepts(String event) {
            if ("exported".equals(event)) return export();
            return !export() || !("view".equals(event) || "motion".equals(event) || "layer".equals(event));
        }
    }

    static final class Journal {
        private static final int MAGIC = 0x4a455131, MAX_BYTES = 512*1024; // JEQ1
        private final Path file;
        private ArrayList<Item> items = new ArrayList<>();
        // Process-local only. A second editor must not steal another live editor's replies.
        private final HashMap<Long,JtlExportQueue> owners=new HashMap<>();
        private long lastId;

        Journal(Path file) throws IOException {
            this(file,false);
        }

        Journal(Path file, boolean readOnly) throws IOException {
            this.file=file;
            if (Files.notExists(file)) return;
            long size=Files.size(file);
            require(size>=20 && size<=MAX_BYTES);
            byte[] bytes=new byte[(int)size];
            try (DataInputStream input=new DataInputStream(Files.newInputStream(file))) {
                input.readFully(bytes);
                require(input.read()==-1);
            }
            CRC32 crc=new CRC32();
            crc.update(bytes,0,bytes.length-4);
            DataInputStream in=new DataInputStream(new ByteArrayInputStream(bytes,0,bytes.length-4));
            require(new DataInputStream(new ByteArrayInputStream(bytes,bytes.length-4,4)).readInt()==(int)crc.getValue());
            require(in.readInt()==MAGIC);
            long high=in.readLong();
            int n=in.readInt();
            require(n>=0 && n<=HISTORY && high>=0);
            boolean recovered=false;
            ArrayList<Item> loaded=new ArrayList<>();
            for (int i=0;i<n;i++) {
                long id=in.readLong();
                int state=in.readUnsignedByte();
                require(state<State.values().length);
                Item item=new Item(id,in.readUTF(),in.readInt(),in.readUTF(),in.readUnsignedByte(),
                        State.values()[state],in.readUTF(),-1,-1,"");
                loaded.add(item);
            }
            require(in.read()==-1);
            validate(loaded,high);
            for (int i=0;i<n;i++) {
                Item item=loaded.get(i);
                if (item.state==State.RUNNING || item.state==State.STAGED) {
                    // STAGED is still private. Re-render if the working directory was lost.
                    loaded.set(i,restored(item,item.attempts<2 ? State.QUEUED : State.FAILED));
                } else if (item.state==State.PUBLISHING) {
                    // MediaStore may have committed even if the caller never received the URI.
                    loaded.set(i,restored(item,State.UNCERTAIN));
                } else continue;
                recovered=true;
            }
            if (recovered && !readOnly) save(loaded,high);
            else { items=loaded; lastId=high; }
        }

        private static Item restored(Item item, State next) {
            return new Item(item.id,item.source,item.serial,next==State.QUEUED ? item.command : "",
                    item.attempts,next,"",-1,-1,"");
        }

        synchronized ArrayList<Item> snapshot() { return new ArrayList<>(items); }
        synchronized boolean owned(long id) { return owners.containsKey(id); }

        boolean cancel(long id) throws IOException {
            JtlExportQueue owner;
            synchronized (this) {
                owner=owners.get(id);
                if (owner==null) {
                    Item item=get(id);
                    if (item==null || item.state!=State.QUEUED) return false;
                    replace(item,item.to(State.CANCELLED,""));
                    return true;
                }
            }
            // Worker -> queue -> journal lock order. The owner rechecks the ID.
            return owner.cancel==null ? owner.cancelExport(id) : owner.cancel.request(id);
        }

        private static void require(boolean valid) throws IOException {
            if (!valid) throw new IOException("Invalid JTL export journal");
        }

        private static void validate(ArrayList<Item> rows, long high) throws IOException {
            long previous=0;
            int active=0;
            for (Item item:rows) {
                require(item.id>previous && item.id<=high && item.serial>0 && item.source.matches("[0-9a-f]{128}"));
                require(item.attempts>=0 && item.attempts<=2);
                if (item.state==State.QUEUED) require(item.attempts<2);
                else if (item.state!=State.CANCELLED) require(item.attempts>0);
                boolean command=item.state==State.RUNNING || item.state==State.QUEUED || item.state==State.STAGED;
                require(command==!item.command.isEmpty() && item.command.length()<=MAX_COMMAND);
                require((item.state==State.PUBLISHED)==!item.result.isEmpty() && item.result.length()<=2048);
                if (item.live()) require(++active<=CAPACITY);
                previous=item.id;
            }
            require(previous==high);
        }

        private void save(ArrayList<Item> rows, long high) throws IOException {
            validate(rows,high);
            ByteArrayOutputStream bytes=new ByteArrayOutputStream();
            DataOutputStream out=new DataOutputStream(bytes);
            out.writeInt(MAGIC); out.writeLong(high); out.writeInt(rows.size());
            for (Item item:rows) {
                out.writeLong(item.id); out.writeByte(item.state.ordinal()); out.writeUTF(item.source);
                out.writeInt(item.serial); out.writeUTF(item.command); out.writeByte(item.attempts);
                out.writeUTF(item.result);
            }
            CRC32 crc=new CRC32(); crc.update(bytes.toByteArray()); out.writeInt((int)crc.getValue());
            require(bytes.size()<=MAX_BYTES);
            Path tmp=file.resolveSibling(file.getFileName()+".tmp");
            try (FileOutputStream stream=new FileOutputStream(tmp.toFile())) {
                bytes.writeTo(stream);
                stream.getFD().sync();
            }
            Files.move(tmp,file,StandardCopyOption.ATOMIC_MOVE,StandardCopyOption.REPLACE_EXISTING);
            items=rows;
            lastId=high;
        }

        synchronized Item get(long id) {
            for (Item row:items) if (row.id==id) return row;
            return null;
        }

        synchronized boolean needsCpu(String key) {
            for (Item item:items)
                if (item.source.equals(key) && item.state==State.QUEUED && item.attempts!=0) return true;
            return false;
        }

        private synchronized long enqueue(JtlExportQueue owner, int serial, String command) throws IOException {
            require(command!=null && !command.isEmpty() && command.length()<=MAX_COMMAND);
            int active=0;
            for (Item item:items) if (item.live()) active++;
            if (active>=CAPACITY || lastId==Long.MAX_VALUE) throw new IOException("JTL export queue full");
            ArrayList<Item> rows=new ArrayList<>(items);
            if (rows.size()==HISTORY) {
                for (int i=0;i<rows.size();i++) if (!rows.get(i).live()) { rows.remove(i); break; }
            }
            rows.add(new Item(lastId+1,owner.key,serial,command,0,State.QUEUED,""));
            save(rows,lastId+1);
            owners.put(lastId,owner);
            owner.activity.changed(lastId,true);
            return lastId;
        }

        private synchronized Item take(JtlExportQueue owner, boolean cpu) throws IOException {
            for (Item item:items) if (item.source.equals(owner.key) && item.live()) {
                JtlExportQueue assigned=owners.get(item.id);
                if (item.state!=State.QUEUED || assigned!=null && assigned!=owner) return null;
                // Another editor may have closed since this child started.
                if (item.attempts>0 && !cpu) throw new IOException("JTL recovery requires CPU");
                Item running=replace(item,item.to(State.RUNNING,item.command));
                owners.put(item.id,owner);
                if (assigned==null) owner.activity.changed(item.id,true); // recovered by this editor
                return running;
            }
            return null;
        }

        private synchronized void release(JtlExportQueue owner) {
            owners.entrySet().removeIf(entry -> {
                if (entry.getValue()!=owner) return false;
                owner.activity.changed(entry.getKey(),false);
                return true;
            });
        }

        private synchronized Item replace(Item old, Item next) throws IOException {
            int index=items.indexOf(old);
            if (index<0) throw new IOException("Stale JTL export");
            ArrayList<Item> rows=new ArrayList<>(items);
            rows.set(index,next);
            save(rows,lastId);
            if (!next.live()) {
                JtlExportQueue owner=owners.remove(next.id);
                if (owner!=null) owner.activity.changed(next.id,false);
            }
            return next;
        }
    }

    private final Journal store;
    private final String key;
    interface Cancel { boolean request(long id) throws IOException; }
    // Only live, owned exports count. Never report idle previews or abandoned journal rows.
    interface Activity { void changed(long id,boolean active); }
    private final Activity activity;
    private final Cancel cancel;
    private Item preview, current;

    JtlExportQueue(Journal store, String key) {
        this(store,key,null,(id,active)->{});
    }

    JtlExportQueue(Journal store, String key, Cancel cancel, Activity activity) {
        this.store=store;
        this.key=key;
        this.cancel=cancel;
        this.activity=activity;
    }

    synchronized long export(int serial, String command) throws IOException {
        if (store==null) throw new IOException("JTL export journal unavailable");
        return store.enqueue(this,serial,command);
    }

    synchronized void preview(int serial, String command) {
        if (current!=null && !current.export()) cancelPreview(current.serial);
        preview=new Item(0,key,serial,command,0,State.QUEUED,"");
    }

    synchronized boolean cancelPreview(int serial) {
        if (preview!=null && preview.serial==serial) { preview=null; return true; }
        if (current==null || current.export() || current.serial!=serial || current.state!=State.RUNNING) return false;
        current=current.to(State.CANCELLED,"");
        return true;
    }

    synchronized boolean cancelExport(long id) throws IOException {
        if (store==null || id==0) return false;
        synchronized (store) {
            Item item=store.get(id);
            if (item==null || store.owners.get(id)!=this) return false;
            if (item.state!=State.QUEUED && !(item==current && item.state==State.RUNNING)) return false;
            Item cancelled=store.replace(item,item.to(State.CANCELLED,""));
            if (current==item) current=cancelled; // Keep the pipe occupied until its terminal event.
            return true;
        }
    }

    synchronized Item next(boolean cpu) throws IOException {
        if (current!=null) return null;
        if (store!=null) current=store.take(this,cpu);
        if (current==null && preview!=null) {
            current=preview.to(State.RUNNING,preview.command);
            preview=null;
        }
        return current;
    }

    synchronized Item current() { return current; }

    synchronized void remember(String command) throws IOException {
        if (current==null || current.state!=State.RUNNING) return;
        Item next=current.to(State.RUNNING,command);
        current=current.export() ? store.replace(current,next) : next;
    }

    synchronized boolean stage(long id) throws IOException {
        if (id==0 || current==null || current.id!=id || current.state!=State.RUNNING) return false;
        current=store.replace(current,current.to(State.STAGED,""));
        return true;
    }

    synchronized boolean claimPublication(long id) throws IOException {
        if (current==null || current.id!=id || current.state!=State.STAGED) return false;
        current=store.replace(current,current.to(State.PUBLISHING,""));
        return true;
    }

    synchronized void published(long id, String uri) throws IOException {
        if (current==null || current.id!=id || current.state!=State.PUBLISHING || uri==null)
            throw new IOException("Unclaimed JTL publication");
        current=store.replace(current,current.to(State.PUBLISHED,uri));
    }

    // The owner has matched the worker serial. An interrupted command gets at most one retry.
    synchronized void finish(boolean retry) throws IOException {
        finish(retry,"");
    }

    synchronized void finish(boolean retry,String failure) throws IOException {
        if (current==null) return;
        if (current.export() && current.live()) {
            State state=current.state==State.PUBLISHING ? State.UNCERTAIN :
                    retry && current.attempts<2 ? State.QUEUED : State.FAILED;
            store.replace(current,current.to(state,failure));
        } else if (!current.export() && retry && current.state==State.RUNNING && preview==null) {
            preview=current;
        }
        current=null;
    }

    synchronized void close(boolean retry) throws IOException {
        try { finish(retry); }
        finally { if (store!=null) store.release(this); }
    }
}
