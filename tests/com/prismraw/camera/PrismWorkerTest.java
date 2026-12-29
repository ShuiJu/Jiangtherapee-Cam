package com.prismraw.camera;

import java.io.IOException;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.FutureTask;
import java.util.concurrent.TimeUnit;

public final class PrismWorkerTest {
    public static void main(String[] args) throws Exception {
        PrismWorker worker=new PrismWorker("test demosaic");
        CountDownLatch started=new CountDownLatch(1), release=new CountDownLatch(1);
        FutureTask<Thread> viewer=new FutureTask<>(()->{
            Thread caller=worker.call(()->{
                started.countDown();
                if (!release.await(5,TimeUnit.SECONDS)) throw new AssertionError("stalled render");
                return Thread.currentThread();
            });
            assert Thread.interrupted() : "lost viewer interruption";
            return caller;
        });
        Thread activity=new Thread(viewer);
        activity.start();
        assert started.await(5,TimeUnit.SECONDS);
        assert worker.busy();
        activity.interrupt();
        try {
            activity.join(100);
            assert !viewer.isDone() : "handle released before native return";
        } finally { release.countDown(); }
        Thread root=viewer.get(5,TimeUnit.SECONDS);
        activity.join();
        assert root!=activity && root.isAlive();
        IOException io=new IOException("unsupported mosaic");
        try {
            worker.call(()->{throw io;});
            throw new AssertionError("lost decode failure");
        } catch (IOException expected) { assert expected==io; }
        for (int i=0;i<8;i++) {
            assert worker.call(Thread::currentThread)==root : "OpenMP caller changed";
        }
    }
}
