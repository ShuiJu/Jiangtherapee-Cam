package com.prismraw.camera;

import java.io.IOException;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.Future;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

/**
 * The static libomp in libprism tears down its topology when the last calling
 * thread exits. With affinity disabled its next initialization can abort in
 * kmp_affinity.cpp:4755. Keep the caller alive for the lifetime of the process.
 */
final class PrismWorker {
    private final ThreadPoolExecutor worker;

    PrismWorker(String name) {
        worker=new ThreadPoolExecutor(1,1,0,TimeUnit.MILLISECONDS,new LinkedBlockingQueue<>(),r -> {
            Thread t=new Thread(r,name);
            t.setDaemon(true);
            return t;
        });
    }

    // A scheduling hint for optional previews. Correctness never depends on it.
    boolean busy() {
        return worker.getActiveCount()!=0 || !worker.getQueue().isEmpty();
    }

    // Background callers lend JNI handles, bitmaps or FDs until this returns.
    // Activity teardown may interrupt the waiter, but must never free them early.
    <T> T call(Callable<T> work) throws IOException {
        Future<T> result=worker.submit(work);
        boolean interrupted=false;
        try {
            for (;;) {
                try { return result.get(); }
                catch (InterruptedException closing) { interrupted=true; }
            }
        } catch (ExecutionException failure) {
            Throwable cause=failure.getCause();
            if (cause instanceof IOException) throw (IOException)cause;
            if (cause instanceof RuntimeException) throw (RuntimeException)cause;
            if (cause instanceof Error) throw (Error)cause;
            throw new IOException(cause);
        } finally {
            if (interrupted) Thread.currentThread().interrupt();
        }
    }
}
