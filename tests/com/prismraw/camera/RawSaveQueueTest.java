package com.prismraw.camera;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.util.Arrays;
import java.util.concurrent.*;

public final class RawSaveQueueTest {
    private static void syncBarrier() throws Exception {
        ExecutorService pool=Executors.newFixedThreadPool(2);
        CountDownLatch inspecting=new CountDownLatch(1),release=new CountDownLatch(1);
        IOException failed=new IOException("sync failed");
        try {
            // Both operations must be able to start before either finishes.
            CountDownLatch started=new CountDownLatch(1),audited=new CountDownLatch(1);
            boolean[] synced={false};
            try (RawSaveQueue.Sync pending=RawSaveQueue.Sync.start(pool,()->{
                started.countDown();
                try { synced[0]=audited.await(5,TimeUnit.SECONDS); }
                catch (InterruptedException ex) { throw new IOException(ex); }
            })) {
                assert started.await(5,TimeUnit.SECONDS);
                audited.countDown();
            }
            assert synced[0];
            Future<Boolean> writer=pool.submit(()->{
                try (RawSaveQueue.Sync pending=RawSaveQueue.Sync.start(pool,()->{
                    try {
                        if (!release.await(5,TimeUnit.SECONDS)) throw new IOException("timeout");
                    } catch (InterruptedException ex) { throw new IOException(ex); }
                    throw failed;
                })) {
                    Thread.currentThread().interrupt();
                    inspecting.countDown();
                    throw new IOException("inspection failed");
                } catch (IOException error) {
                    return Thread.interrupted() && error.getMessage().equals("inspection failed") &&
                            error.getSuppressed().length==1 && error.getSuppressed()[0]==failed;
                }
            });
            assert inspecting.await(5,TimeUnit.SECONDS);
            assert !writer.isDone();
            release.countDown();
            assert writer.get(5,TimeUnit.SECONDS);
            try (RawSaveQueue.Sync pending=RawSaveQueue.Sync.start(pool,()->{ throw failed; })) {
                // A completed audit must not hide a failed sync.
            } catch (IOException error) {
                assert error==failed;
                return;
            }
            throw new AssertionError("lost sync failure");
        } finally {
            release.countDown();
            pool.shutdown();
            assert pool.awaitTermination(5,TimeUnit.SECONDS);
            int[] calls={0};
            try (RawSaveQueue.Sync pending=RawSaveQueue.Sync.start(pool,()->calls[0]++)) {}
            assert calls[0]==1;
        }
    }

    public static void main(String[] args) throws Exception {
        syncBarrier();
        ExecutorService writer=Executors.newSingleThreadExecutor();
        CountDownLatch started=new CountDownLatch(1),drain=new CountDownLatch(1);
        RawSaveQueue queue=new RawSaveQueue(writer,2,16);
        try {
            // Nonzero buffer offset, row padding, no trailing padding, high bits preserved.
            byte[] expected={0,-1,1,0,-1,3,-1,-1};
            ByteBuffer sensor=ByteBuffer.allocateDirect(11);
            sensor.put((byte)44).put(expected,0,4).putShort((short)99).put(expected,4,4).position(1);
            RawSaveQueue.Slot first=queue.reserve(8,true);
            ByteBuffer owned=first.copy(sensor,2,2,6,2);
            assert sensor.position()==1 && sensor.limit()==11 && owned.isDirect();
            CompletableFuture<byte[]> saved=first.submit(()->{
                started.countDown();
                assert drain.await(5,TimeUnit.SECONDS);
                byte[] out=new byte[owned.remaining()];
                owned.get(out);
                return out;
            });
            assert started.await(5,TimeUnit.SECONDS);
            first.close(); // pausing cannot release the active writer's bytes
            while (sensor.hasRemaining()) sensor.put((byte)0);
            assert !queue.available(10) && queue.available(8);
            assert queue.reserve(10,true)==null;
            RawSaveQueue.Slot second=queue.reserve(4,true);
            ByteBuffer tight=second.copy(ByteBuffer.wrap(new byte[]{5,6,7,8,9}),2,1,4,2);
            CompletableFuture<Integer> next=second.submit(()->tight.getInt());
            second.close();
            assert !next.isDone() && !queue.available(2) && queue.reserve(2,true)==null;
            drain.countDown();
            assert Arrays.equals(expected,saved.get(5,TimeUnit.SECONDS));
            assert next.get(5,TimeUnit.SECONDS)==0x05060708;
        } finally {
            drain.countDown();
            writer.shutdown();
            assert writer.awaitTermination(5,TimeUnit.SECONDS);
        }
        assert queue.available(16);
        try (RawSaveQueue.Slot slot=queue.reserve(16,true)) {
            try { slot.copy(ByteBuffer.allocate(15),4,2,8,2); throw new AssertionError(); }
            catch (IOException expected) {}
            try { slot.submit(()->null); throw new AssertionError(); }
            catch (RejectedExecutionException expected) {}
        }
        queue.reserve(16,true).close();
        System.out.println("RawSaveQueueTest OK");
    }
}
