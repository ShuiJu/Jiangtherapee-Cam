package com.prismraw.camera;

import java.util.IdentityHashMap;

/** The scanner and writer may outlive the session that owns an ImageReader. */
final class ReaderLeases {
    private static final class Entry {
        int count;
        Runnable close;
    }
    private final IdentityHashMap<Object,Entry> owners=new IdentityHashMap<>();
    private Runnable shutdown;

    synchronized boolean inUse(Object reader) { return owners.containsKey(reader); }

    synchronized Runnable retain(Object reader) {
        if (shutdown!=null) throw new IllegalStateException("Reader shutdown");
        Entry entry=owners.computeIfAbsent(reader,key->new Entry());
        if (entry.close!=null) throw new IllegalStateException("Retired reader");
        entry.count++;
        return new Runnable() {
            private boolean released;
            @Override public synchronized void run() {
                if (released) return;
                released=true;
                release(reader,entry);
            }
        };
    }

    private synchronized void release(Object reader,Entry entry) {
        if (--entry.count!=0) return;
        owners.remove(reader);
        try { if (entry.close!=null) entry.close.run(); }
        finally { if (owners.isEmpty() && shutdown!=null) shutdown.run(); }
    }

    synchronized void retire(Object reader,Runnable close) {
        Entry entry=owners.get(reader);
        if (entry==null) close.run();
        else entry.close=close;
    }

    synchronized void shutdown(Runnable stop) {
        shutdown=stop;
        if (owners.isEmpty()) stop.run();
    }
}
