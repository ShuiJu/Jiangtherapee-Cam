package com.prismraw.camera;

import java.util.Arrays;
import java.util.Objects;
import java.util.concurrent.TimeUnit;
import java.util.function.BooleanSupplier;

/** One shot. Only short state changes run under this monitor. */
final class CaptureLifecycle {
    enum State { STARTED, PROBING, CAPTURING, WRITING, PUBLISHING,
        COMPLETED, FAILED, BUFFER_LOST, TIMED_OUT, CANCELLED }
    enum Failure { CAPTURE, SCANNER, TIMESTAMP_MISMATCH, QUEUE_FULL, WRITER_UNAVAILABLE,
        WRITER, RELEASE, PUBLISH, WATCHDOG_UNAVAILABLE }

    interface Listener {
        // These are signals on the winning event's thread. Post owner-confined work.
        void ready(CaptureIdentity id);
        void terminal(Outcome outcome);
    }

    /** No session, image, Throwable or request references in the audit record. */
    static final class Outcome {
        final State state, previous;
        final Failure failure;
        final String errorType, physicalId;
        final int generation, openRequest, expected, results, received, written;
        final long shot, elapsedMs, budgetMs, lostFrame;

        private Outcome(CaptureLifecycle c, State state, Failure failure, Throwable error, long lostFrame) {
            this.state = state;
            previous = c.state;
            this.failure = failure;
            errorType = error == null ? null : error.getClass().getName();
            physicalId = c.id.physicalId;
            generation = c.id.generation;
            openRequest = c.id.openRequest;
            shot = c.id.shot;
            expected = c.deadline.frames;
            results = c.results;
            received = c.received;
            written = c.written;
            elapsedMs = TimeUnit.NANOSECONDS.toMillis(c.elapsedNs());
            budgetMs = c.deadline.totalMs;
            this.lostFrame = lostFrame;
        }
    }

    final CaptureIdentity id;
    private final CaptureDeadline deadline;
    private final CaptureDeadline.Scheduler clock;
    private final Listener listener;
    private final long startNs, budgetNs;
    private final Object[] targets;
    private final long[] resultTimes, transferTimes;
    private final boolean[] staged;
    private int results, received, written;
    private boolean armed, paired;
    private Object probe;
    private State state = State.STARTED;
    private Outcome outcome;
    private Runnable stopTimer, stopWriter;
    static volatile java.util.function.IntFunction<ProcessingModel.Job> observer;
    private ProcessingModel.Job job;

    // Snapshot under the lifecycle monitor. Never call a panel, disk writer or signal while holding it.
    private void report() {
        ProcessingModel.Job owner=job;
        if (owner==null) return;
        synchronized (owner) {
            State current;
            Outcome terminal;
            int count;
            synchronized (this) {
                current=state;
                terminal=outcome;
                count=written;
            }
            if (terminal!=null) {
                ProcessingModel.State result=current==State.COMPLETED ? ProcessingModel.State.DONE :
                        current==State.CANCELLED ? ProcessingModel.State.CANCELLED : ProcessingModel.State.FAILED;
                owner.finish(result,current==State.TIMED_OUT ? "拍摄超时" :
                        current==State.BUFFER_LOST ? "原始帧丢失" : result==ProcessingModel.State.FAILED ?
                        "拍摄或写入失败" : "");
            } else if (current==State.PROBING) owner.stage(ProcessingModel.Stage.PROBE);
            else if (current==State.CAPTURING) owner.stage(ProcessingModel.Stage.CAPTURE);
            else if (current==State.WRITING) owner.count(ProcessingModel.Stage.WRITE,count,deadline.frames);
            else if (current==State.PUBLISHING) owner.stage(ProcessingModel.Stage.PUBLISH);
        }
    }

    CaptureLifecycle(CaptureIdentity id, CaptureDeadline deadline, CaptureDeadline.Scheduler clock,
                     Listener listener, Object... targets) {
        this.id = Objects.requireNonNull(id);
        this.deadline = Objects.requireNonNull(deadline);
        this.clock = Objects.requireNonNull(clock);
        this.listener = Objects.requireNonNull(listener);
        if (targets.length == 0) throw new IllegalArgumentException("Missing capture target");
        this.targets = targets.clone();
        for (Object target : this.targets) Objects.requireNonNull(target);
        resultTimes = new long[deadline.frames];
        transferTimes = new long[deadline.frames];
        staged = new boolean[deadline.frames];
        Arrays.fill(resultTimes, -1);
        Arrays.fill(transferTimes, -1);
        startNs = clock.nowNs();
        budgetNs = TimeUnit.MILLISECONDS.toNanos(deadline.totalMs);
    }

    // Bind the writer and publish the shot reference before arming the independent timer.
    boolean start() {
        java.util.function.IntFunction<ProcessingModel.Job> factory=observer;
        synchronized (this) {
            if (armed || outcome != null) return false;
            armed = true;
        }
        if (factory!=null) {
            ProcessingModel.Job owner=factory.apply(deadline.frames);
            owner.allow(this::cancel);
            synchronized (this) { job=owner; }
            report();
        }
        Runnable cancel;
        try {
            cancel = clock.schedule(() -> change(id, () -> false), Math.max(0, budgetNs - elapsedNs()));
        } catch (RuntimeException | OutOfMemoryError error) {
            fail(id, Failure.WATCHDOG_UNAVAILABLE, error);
            return false;
        }
        synchronized (this) {
            if (outcome == null) {
                stopTimer = cancel;
                return true;
            }
        }
        cancel.run();
        return false;
    }

    synchronized void attachWriter(Runnable stop) {
        if (armed || outcome != null || stopWriter != null) throw new IllegalStateException("Writer already bound or shot started");
        stopWriter = Objects.requireNonNull(stop);
    }

    synchronized State state() { return state; }
    synchronized Outcome outcome() { return outcome; }
    private long elapsedNs() { return clock.nowNs() - startNs; }

    boolean probe(CaptureIdentity who, Object plan) {
        return change(who, () -> {
            if (plan == null || plan == probe || (state != State.STARTED && state != State.PROBING)) return false;
            state = State.PROBING;
            probe = plan;
            return true;
        });
    }

    boolean capture(CaptureIdentity who) {
        return change(who, () -> {
            if (state != State.STARTED && state != State.PROBING) return false;
            probe = null;
            state = State.CAPTURING;
            return true;
        });
    }

    private boolean receiving() { return state == State.CAPTURING || state == State.WRITING; }

    boolean result(CaptureIdentity who, String physicalId, int index, long timestampNs) {
        if (!id.acceptsResult(who, physicalId)) return false;
        return change(who, () -> {
            if (!receiving() || index < 0 || index >= resultTimes.length || resultTimes[index] >= 0) return false;
            if (timestampNs < 0 || find(resultTimes, timestampNs) >= 0) {
                finish(State.FAILED, Failure.TIMESTAMP_MISMATCH, null, -1);
                return false;
            }
            resultTimes[index] = timestampNs;
            results++;
            return true;
        });
    }

    // Image order is independent of the request index. Pair only by sensor timestamp.
    private static int find(long[] times, long time) {
        for (int i = 0; i < times.length; ++i) if (times[i] == time) return i;
        return -1;
    }

    boolean reserve(CaptureIdentity who, long timestampNs) {
        return change(who, () -> {
            if (!receiving() || (timestampNs >= 0 && find(transferTimes, timestampNs) >= 0)) return false;
            if (timestampNs < 0 || received == transferTimes.length) {
                finish(State.FAILED, Failure.TIMESTAMP_MISMATCH, null, -1);
                return false;
            }
            transferTimes[received++] = timestampNs;
            state = State.WRITING;
            return true;
        });
    }

    boolean writing() { return change(id, () -> state == State.WRITING); }

    boolean written(long timestampNs) {
        return change(id, () -> {
            int slot = find(transferTimes, timestampNs);
            if (state != State.WRITING || timestampNs < 0 || slot < 0 || staged[slot]) return false;
            staged[slot] = true;
            written++;
            return true;
        });
    }

    boolean publishing(CaptureIdentity who) { return change(who, () -> state == State.PUBLISHING); }

    // The successful transition grants the only permission to expose the staged output.
    boolean complete(CaptureIdentity who) {
        return change(who, () -> state == State.PUBLISHING && finish(State.COMPLETED, null, null, -1));
    }

    boolean bufferLost(CaptureIdentity who, Object target, Object probePlan, long frameNumber) {
        return change(who, () -> {
            if (state == State.STARTED || probe != probePlan) return false;
            for (Object expected : targets)
                if (target == expected) return finish(State.BUFFER_LOST, null, null, frameNumber);
            return false;
        });
    }

    boolean fail(CaptureIdentity who, Failure reason, Throwable error) {
        return change(who, () -> {
            if (reason == Failure.SCANNER && state != State.PROBING && state != State.STARTED) return false;
            return finish(State.FAILED, Objects.requireNonNull(reason), error, -1);
        });
    }

    boolean cancel() { return change(id, () -> finish(State.CANCELLED, null, null, -1), true); }

    private boolean finish(State terminal, Failure reason, Throwable error, long frame) {
        outcome = new Outcome(this, terminal, reason, error, frame);
        state = terminal;
        probe = null;
        return true;
    }

    // No external listener, executor, image close or disk operation under the state lock.
    private boolean change(CaptureIdentity who, BooleanSupplier event) {
        return change(who, event, false);
    }

    private boolean change(CaptureIdentity who, BooleanSupplier event, boolean allowUnarmed) {
        boolean handled, ready = false;
        Outcome terminal;
        Runnable timer, writer;
        synchronized (this) {
            if (outcome != null || (!armed && !allowUnarmed) || !id.sameShot(who)) return false;
            if (armed && elapsedNs() >= budgetNs) {
                finish(State.TIMED_OUT, null, null, -1);
                handled = false;
            } else {
                handled = event.getAsBoolean();
                if (!paired && state == State.WRITING && results == deadline.frames && received == results) {
                    paired = true;
                    for (long stamp : resultTimes) {
                        if (find(transferTimes, stamp) < 0) {
                            finish(State.FAILED, Failure.TIMESTAMP_MISMATCH, null, -1);
                            handled = false;
                            break;
                        }
                    }
                }
                if (paired && state == State.WRITING && written == results) {
                    state = State.PUBLISHING;
                    ready = true;
                }
            }
            terminal = outcome;
            timer = stopTimer;
            writer = stopWriter;
        }
        report();
        if (terminal != null) {
            try {
                if (timer != null) timer.run();
                if (writer != null) writer.run();
            } finally {
                listener.terminal(terminal);
            }
        } else if (ready) listener.ready(id);
        return handled;
    }
}
