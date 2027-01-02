package com.prismraw.camera;

import java.io.File;
import java.io.IOException;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.function.LongSupplier;

/** Process-local launch readiness. Only the setup thread runs backend code. */
final class FirstRunState {
    enum Backend { NANO, NIGHT_HTP, NIGHT_CPU }
    enum State { UNPREPARED, PREPARING, READY, FAILED, TIMED_OUT }

    interface Setup {
        String nano() throws Exception;
        boolean supportsHtp();
        boolean coldHtp(Backend backend);
        boolean warm(BoundedWait.Deadline deadline, boolean retry) throws Exception;
        void cpu(BoundedWait.Deadline deadline) throws Exception;
        void failed(Backend backend, Throwable cause);
    }

    private final LongSupplier clock;
    private final State[] states = {State.UNPREPARED, State.UNPREPARED, State.UNPREPARED};
    private boolean started, running, nanoPending, nightPending, frameCheck, nanoCpu;
    // JNI may ignore interruption. A cancelled Future is not proof the compiler
    // exited. Serialize both models and allow one retry to wait behind it.
    static final ThreadPoolExecutor accelerator=BoundedWait.lane("jcam-setup-htp");

    static boolean hasContext(File cache) {
        File[] binaries=cache.listFiles((dir,name)->name.startsWith("qnn_binary_") && name.endsWith(".bin"));
        if (binaries!=null) for (File binary:binaries) if (binary.isFile() && binary.length()>0) return true;
        return false;
    }

    FirstRunState(LongSupplier clock) { this.clock = clock; }

    synchronized State state(Backend backend) { return states[backend.ordinal()]; }
    synchronized boolean nanoReady() { return state(Backend.NANO)==State.READY; }
    synchronized boolean nightReady() {
        return state(Backend.NIGHT_HTP)==State.READY || state(Backend.NIGHT_CPU)==State.READY;
    }
    synchronized boolean nanoCpu() { return nanoCpu; }
    synchronized boolean cpu() { return nanoCpu || state(Backend.NIGHT_CPU)==State.READY; }
    synchronized boolean ready(int mode) {
        return CaptureUiPolicy.nano(mode) ? nanoReady() : mode==11 && nightReady();
    }
    synchronized void contextLost(int mode) {
        if (CaptureUiPolicy.nano(mode) && nanoReady() && !nanoCpu) states[Backend.NANO.ordinal()]=State.FAILED;
        if (mode==11 && state(Backend.NIGHT_HTP)==State.READY) states[Backend.NIGHT_HTP.ordinal()]=State.FAILED;
    }
    synchronized boolean running() { return running; }
    synchronized boolean waiting(int mode) {
        return (CaptureUiPolicy.nano(mode) && nanoPending) || (mode==11 && nightPending);
    }
    synchronized int step() { return nanoPending ? (frameCheck ? 1 : 0) : nightPending ? 2 : 3; }
    synchronized void frame() {
        if (state(Backend.NANO)==State.PREPARING) frameCheck=true;
    }
    synchronized boolean quiet(boolean cached, boolean forced) {
        return cached && !forced && nanoReady() && nightReady() && !cpu();
    }

    // Reserve work before starting a thread. Retry only unresolved modes, never a healthy lane.
    synchronized void reset() {
        if(running) throw new IllegalStateException("正在准备拍摄");
        java.util.Arrays.fill(states,State.UNPREPARED);
        nanoCpu=started=frameCheck=nanoPending=nightPending=false;
    }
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
        if (!CaptureUiPolicy.burst(mode) || running || ready(mode)) return false;
        started=true;
        running=true;
        nanoPending=CaptureUiPolicy.nano(mode) && !nanoReady();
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
            if (CaptureUiPolicy.nano(mode) && waiting(mode)) attempt(Backend.NANO,setup);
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
        BoundedWait.Deadline deadline=null;
        State result=State.FAILED;
        boolean cpu=false;
        try {
            BoundedWait.Stage stage=backend!=Backend.NIGHT_CPU && setup.coldHtp(backend)
                    ? BoundedWait.Stage.HTP_COMPILE
                    : backend==Backend.NIGHT_HTP ? BoundedWait.Stage.WARM : BoundedWait.Stage.BACKEND;
            deadline=new BoundedWait.Deadline(stage,clock);
            if (backend==Backend.NANO) {
                accelerator.purge();
                cpu=deadline.get(accelerator.submit(setup::nano)).contains("CPU");
            } else if (backend==Backend.NIGHT_HTP) {
                if (!setup.warm(deadline,retry)) throw new IOException("Night HTP unavailable");
            } else {
                setup.cpu(deadline);
            }
            deadline.remaining();
            result=State.READY;
        } catch (Exception | LinkageError | OutOfMemoryError failure) {
            if (failure instanceof InterruptedException) Thread.currentThread().interrupt();
            try { if (deadline!=null) deadline.remaining(); }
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
