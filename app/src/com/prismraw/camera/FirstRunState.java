package com.prismraw.camera;

import java.io.IOException;
import java.util.concurrent.FutureTask;
import java.util.function.LongSupplier;

/** Process-local launch readiness. Only the setup thread runs backend code. */
final class FirstRunState {
    enum Backend { NANO, NIGHT_HTP, NIGHT_CPU }
    enum State { UNPREPARED, PREPARING, READY, FAILED, TIMED_OUT }

    interface Setup {
        String nano() throws Exception;
        boolean supportsHtp();
        boolean warm(BoundedWait.Deadline deadline, boolean retry) throws Exception;
        void cpu(BoundedWait.Deadline deadline) throws Exception;
        void failed(Backend backend, Throwable cause);
    }

    private final LongSupplier clock;
    private final State[] states = {State.UNPREPARED, State.UNPREPARED, State.UNPREPARED};
    private boolean started, running, nanoPending, nightPending, frameCheck, nanoCpu;
    private Thread nanoWorker;

    FirstRunState(LongSupplier clock) { this.clock = clock; }

    synchronized State state(Backend backend) { return states[backend.ordinal()]; }
    synchronized boolean nanoReady() { return state(Backend.NANO)==State.READY; }
    synchronized boolean nightReady() {
        return state(Backend.NIGHT_HTP)==State.READY || state(Backend.NIGHT_CPU)==State.READY;
    }
    synchronized boolean nanoCpu() { return nanoCpu; }
    synchronized boolean cpu() { return nanoCpu || state(Backend.NIGHT_CPU)==State.READY; }
    synchronized boolean ready(int mode) {
        return mode==10 ? nanoReady() : mode==11 && nightReady();
    }
    synchronized boolean running() { return running; }
    synchronized boolean waiting(int mode) {
        return (mode==10 && nanoPending) || (mode==11 && nightPending);
    }
    synchronized int step() { return nanoPending ? (frameCheck ? 1 : 0) : nightPending ? 2 : 3; }
    synchronized void frame() {
        if (state(Backend.NANO)==State.PREPARING) frameCheck=true;
    }
    synchronized boolean quiet(boolean cached, boolean forced) {
        return cached && !forced && nanoReady() && nightReady() && !cpu();
    }

    // Reserve work before starting a thread. Retry only unresolved modes, never a healthy lane.
    synchronized boolean begin(boolean retry) {
        if (running || started && !retry || nanoReady() && nightReady()) return false;
        started=running=true;
        nanoPending=!nanoReady();
        nightPending=!nightReady();
        frameCheck=false;
        return true;
    }

    // Mode selection owns preparation. A selected mode never starts the other
    // backend lane as incidental launch work.
    synchronized boolean beginMode(int mode, boolean retry) {
        if (mode!=10 && mode!=11 || running || ready(mode)) return false;
        started=true;
        running=true;
        nanoPending=mode==10 && !nanoReady();
        nightPending=mode==11 && !nightReady();
        frameCheck=false;
        return nanoPending || nightPending;
    }

    void prepare(Setup setup) {
        try {
            if (waiting(10)) attempt(Backend.NANO,setup);
            if (waiting(11) && !Thread.currentThread().isInterrupted()) {
                boolean qnn=false;
                try { qnn=setup.supportsHtp(); }
                catch (RuntimeException | LinkageError failure) { setup.failed(Backend.NIGHT_HTP,failure); }
                if (qnn) attempt(Backend.NIGHT_HTP,setup);
                if (!nightReady() && !Thread.currentThread().isInterrupted()) attempt(Backend.NIGHT_CPU,setup);
            }
        } finally {
            synchronized (this) { running=nanoPending=nightPending=false; }
        }
    }

    void prepare(Setup setup, int mode) {
        try {
            if (mode==10 && waiting(10)) attempt(Backend.NANO,setup);
            else if (mode==11 && waiting(11) && !Thread.currentThread().isInterrupted()) {
                boolean qnn=false;
                try { qnn=setup.supportsHtp(); }
                catch (RuntimeException | LinkageError failure) { setup.failed(Backend.NIGHT_HTP,failure); }
                if (qnn) attempt(Backend.NIGHT_HTP,setup);
                if (!nightReady() && !Thread.currentThread().isInterrupted()) attempt(Backend.NIGHT_CPU,setup);
            }
        } finally {
            synchronized (this) { running=nanoPending=nightPending=false; }
        }
    }

    private void attempt(Backend backend, Setup setup) {
        boolean retry;
        synchronized (this) {
            retry=state(backend)!=State.UNPREPARED;
            states[backend.ordinal()]=State.PREPARING;
        }
        BoundedWait.Deadline deadline=new BoundedWait.Deadline(backend==Backend.NIGHT_HTP
                ? BoundedWait.Stage.WARM : BoundedWait.Stage.BACKEND,clock);
        State result=State.FAILED;
        boolean cpu=false;
        try {
            if (backend==Backend.NANO) {
                // prepareLaunch waits for the inference owner even after interruption.
                // Keep at most one such waiter. A late return cannot change our verdict.
                if (nanoWorker!=null && nanoWorker.isAlive()) throw new IOException("Nano still preparing");
                FutureTask<String> task=new FutureTask<>(setup::nano);
                nanoWorker=BoundedWait.daemon("jcam-setup-nano",task);
                nanoWorker.start();
                try { cpu=deadline.get(task).contains("CPU"); }
                finally { if (!task.isCancelled()) nanoWorker=null; }
            } else if (backend==Backend.NIGHT_HTP) {
                if (!setup.warm(deadline,retry)) throw new IOException("Night HTP unavailable");
            } else {
                setup.cpu(deadline);
            }
            deadline.remaining();
            result=State.READY;
        } catch (Exception | LinkageError | OutOfMemoryError failure) {
            if (failure instanceof InterruptedException) Thread.currentThread().interrupt();
            try { deadline.remaining(); }
            catch (IOException expired) { result=State.TIMED_OUT; }
            setup.failed(backend,failure);
        } finally {
            synchronized (this) {
                states[backend.ordinal()]=result;
                if (backend==Backend.NANO) {
                    nanoCpu=result==State.READY && cpu;
                    nanoPending=false;
                } else if (backend==Backend.NIGHT_CPU || result==State.READY) {
                    nightPending=false;
                }
            }
        }
    }
}
