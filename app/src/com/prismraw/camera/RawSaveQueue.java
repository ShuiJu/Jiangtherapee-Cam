package com.prismraw.camera;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.util.concurrent.*;

/** Reservations include the capture, the writer and all waiting frames. No ImageReader ownership. */
final class RawSaveQueue {
    private final Executor writer;
    private final long budget;
    private final int depth;
    private long used;
    private int slots;
    private ByteBuffer spare;

    RawSaveQueue(Executor writer,int depth,long budget) {
        this.writer=writer;
        this.depth=depth;
        this.budget=budget;
    }

    boolean fits(long bytes) { return bytes>0 && bytes<=budget && bytes<=Integer.MAX_VALUE; }

    // The writer owns the open file until close() joins the sync, including on
    // inspection failure or interruption. Only the writer touches the pixels.
    static final class Sync extends FutureTask<Void> implements java.io.Closeable {
        interface Action { void sync() throws IOException; }

        private Sync(Action action) {
            super(()->{ action.sync(); return null; });
        }

        static Sync start(Executor worker,Action action) {
            Sync pending=new Sync(action);
            try { worker.execute(pending); }
            catch (RejectedExecutionException | OutOfMemoryError unavailable) { pending.run(); }
            return pending;
        }

        @Override public void close() throws IOException {
            boolean interrupted=false;
            try {
                for (;;) {
                    try { get(); return; }
                    catch (InterruptedException waiting) { interrupted=true; }
                }
            } catch (ExecutionException failure) {
                Throwable cause=failure.getCause();
                if (cause instanceof IOException) throw (IOException)cause;
                if (cause instanceof Error) throw (Error)cause;
                throw new IOException(cause);
            } finally {
                if (interrupted) Thread.currentThread().interrupt();
            }
        }
    }

    synchronized boolean available(long bytes) {
        return fits(bytes) && slots<depth && bytes<=budget-used;
    }

    synchronized Slot reserve(long bytes,boolean reuse) {
        if (!available(bytes)) return null;
        Slot slot=new Slot((int)bytes);
        slots++;
        used+=bytes;
        if (spare!=null) {
            if (reuse && spare.capacity()==bytes) slot.pixels=spare;
            if (slot.pixels!=null || spare.capacity()>budget-used) spare=null;
        }
        return slot;
    }

    final class Slot implements AutoCloseable {
        private final int bytes;
        private ByteBuffer pixels;
        private boolean submitted,returned;

        private Slot(int bytes) { this.bytes=bytes; }

        // Ignore padding, including an absent last-row tail. Never alter the source cursor.
        synchronized ByteBuffer copy(ByteBuffer source,int width,int height,int stride,int pixelStride)
                throws IOException {
            if (returned || submitted) throw new IllegalStateException();
            if (width<=0 || height<=0 || 2L*width*height!=bytes || pixelStride!=2 ||
                    stride<2*width || (height-1L)*stride+2*width>source.remaining())
                throw new IOException("RAW 行距、尺寸或缓冲区无效");
            if (pixels==null) pixels=ByteBuffer.allocateDirect(bytes);
            ByteBuffer src=source.slice();
            pixels.clear();
            int row=2*width;
            if (row==stride) {
                src.limit(bytes);
                pixels.put(src);
            } else for (int y=0;y<height;y++) {
                src.limit(y*stride+row);
                src.position(y*stride);
                pixels.put(src);
            }
            pixels.flip();
            return pixels.duplicate();
        }

        // Only an unsubmitted reservation can be cancelled by camera teardown.
        synchronized <T> CompletableFuture<T> submit(Callable<T> save) {
            if (returned || submitted) throw new IllegalStateException();
            CompletableFuture<T> result=new CompletableFuture<>();
            submitted=true;
            try {
                writer.execute(()->{
                    try { result.complete(save.call()); }
                    catch (Exception | OutOfMemoryError failure) { result.completeExceptionally(failure); }
                    finally { release(); }
                });
            } catch (RuntimeException | OutOfMemoryError unavailable) {
                release();
                throw unavailable;
            }
            return result;
        }

        @Override public synchronized void close() {
            if (!submitted && !returned) release();
        }

        private synchronized void release() {
            returned=true;
            synchronized (RawSaveQueue.this) {
                used-=bytes;
                slots--;
                if (pixels!=null && bytes<=32*1024*1024) spare=pixels;
                pixels=null;
            }
        }
    }
}
