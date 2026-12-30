package com.prismraw.camera;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.function.LongSupplier;

/** One shutter transaction. All state transitions and listener calls run on the camera worker. */
final class MeteredCapture {
    // NANO is the shared Nano/Night burst path. Only single shots retain a probe.
    enum Output { SINGLE_RAW, NANO }
    enum Failure { ISO_UNAVAILABLE, ISO_MISMATCH, INVALID_EXPOSURE, INVALID_RAW, PROBE_FAILED,
                   SCANNER_UNAVAILABLE, TIMEOUT, NO_SAFE_EXPOSURE, CANCELLED }

    interface Worker {
        boolean post(Runnable task);
        boolean postDelayed(Runnable task, long delayMs);
        void remove(Runnable task);
    }

    interface Listener {
        // Keep the plan object as the identity of this probe, including its result and image.
        void request(CaptureExposurePlan plan, PointAfController.Capture focus);
        void complete(Outcome outcome);
    }

    static final class Limits {
        final long minTime, maxTime;
        final int minIso, maxIso;
        final Integer analogMaximum;

        Limits(long minTime, long maxTime, int minIso, int maxIso, Integer analogMaximum) {
            this.minTime = minTime;
            this.maxTime = maxTime;
            this.minIso = minIso;
            this.maxIso = maxIso;
            this.analogMaximum = analogMaximum;
        }

        Limits lockedTo(int target) {
            if (target<minIso || target>maxIso || analogMaximum==null || target>analogMaximum)
                throw new IllegalArgumentException("Invalid locked gain");
            return new Limits(minTime,maxTime,target,target,analogMaximum);
        }

        CaptureExposurePlan plan(AutoExposure target, boolean lock) {
            return CaptureExposurePlan.plan(target, lock, minTime, maxTime, minIso, maxIso, analogMaximum);
        }
    }

    /** The reader must outlive this lease. Only its current owner may close it. */
    abstract static class Frame implements AutoCloseable {
        final RawLayout layout;
        final ByteBuffer pixels;
        final long timestampNs;
        final Long resultTimestampNs, exposureNs;
        final Integer iso;
        RawClipping.Black black;

        Frame(RawLayout layout, ByteBuffer pixels, long timestampNs, Long resultTimestampNs,
              Long exposureNs, Integer iso) {
            this.layout = layout;
            this.pixels = pixels.asReadOnlyBuffer();
            this.timestampNs = timestampNs;
            this.resultTimestampNs = resultTimestampNs;
            this.exposureNs = exposureNs;
            this.iso = iso;
        }

        @Override public abstract void close();
    }

    static final class Probe {
        final CaptureExposurePlan plan;
        final AutoExposure actual;
        final long timestampNs;
        final RawHighlightMeter.Stats stats;
        final RawClipping.Black black;
        final boolean accepted;
        final ExposureMetering.Prediction prediction;

        Probe(CaptureExposurePlan plan, Frame frame, RawHighlightMeter.Stats stats,
              ExposureMetering.Prediction prediction) {
            this.plan = plan;
            actual = new AutoExposure(frame.exposureNs, frame.iso);
            timestampNs = frame.timestampNs;
            this.stats = stats;
            black = frame.black;
            this.prediction = prediction;
            this.accepted = stats.policy.accepts(stats);
        }
    }

    /** Image-free diagnostics remain valid after the selected frame is closed. */
    static final class Diagnostics {
        final ExposureMetering.Options options;
        final ProcessingPolicy policy;
        final List<Probe> probes;
        final ExposureMetering.Measurement best;
        final long elapsedNs;
        final Failure failure;

        Diagnostics(MeteredCapture shot, Failure failure) {
            options = shot.options;
            policy = shot.policy;
            probes = Collections.unmodifiableList(new ArrayList<>(shot.probes));
            best = shot.search == null ? null : shot.search.best();
            elapsedNs = shot.clock.getAsLong() - shot.started;
            this.failure = failure;
        }
    }

    static final class Outcome {
        final Diagnostics diagnostics;
        final PointAfController.Capture focus;
        final CaptureExposurePlan plan;
        // The listener owns this frame on successful metered single captures only.
        final Frame selected;

        private Outcome(MeteredCapture shot, Failure failure) {
            diagnostics = new Diagnostics(shot, failure);
            focus = shot.focus;
            plan = failure == null ? shot.winner : null;
            selected = failure == null ? shot.retained : null;
        }

        // Call before publishing a standard locked shot and for every burst result.
        void requireResult(Long time, Integer iso) {
            if (plan == null) throw new IllegalStateException("Capture failed: " + diagnostics.failure);
            if (!plan.accepts(time, iso))
                throw new IllegalArgumentException("Missing exposure or mismatched sensor ISO");
            if (diagnostics.best != null && !plan.matchesProbe(time, iso, diagnostics.best.actual))
                throw new IllegalArgumentException("Capture differs from measured RAW exposure");
        }
    }

    // Share one per engine. Never fall back to CallerRunsPolicy on a camera thread.
    static ExecutorService newScanner() {
        return new ThreadPoolExecutor(1, 1, 0, TimeUnit.MILLISECONDS, new ArrayBlockingQueue<>(1),
                r -> new Thread(r, "JCam-RAW-meter"), new ThreadPoolExecutor.AbortPolicy());
    }

    private final Thread owner = Thread.currentThread();
    private final Worker worker;
    private final Executor scanner;
    private final Listener listener;
    private final LongSupplier clock;
    final boolean spatial;
    private final Runnable deadline = () -> finish(Failure.TIMEOUT);
    private final List<Probe> probes = new ArrayList<>();
    private ExposureMetering.Options options;
    private ProcessingPolicy policy;
    private ExposureMetering.Search search;
    private PointAfController.Capture focus;
    private Limits limits;
    private Output output;
    private long started;
    private CaptureExposurePlan pending, winner;
    private Frame retained;
    private RawLayout firstLayout;
    private boolean scanning, retiring;
    private Runnable afterScan;
    private volatile boolean finished;

    MeteredCapture(Worker worker, Executor scanner, Listener listener) {
        this(worker, scanner, listener, System::nanoTime);
    }

    MeteredCapture(Worker worker, Executor scanner, Listener listener, LongSupplier clock) {
        this(worker,scanner,listener,clock,false);
    }

    MeteredCapture(Worker worker, Executor scanner, Listener listener, LongSupplier clock, boolean spatial) {
        this.spatial = spatial;
        this.worker = worker;
        this.scanner = scanner;
        this.listener = listener;
        this.clock = clock;
    }

    void start(Output output, ExposureMetering.Options options, Limits limits, AutoExposure seed,
               PointAfController.Capture focus, long budgetMs) {
        start(output, options, limits, seed, focus, budgetMs, ProcessingPolicy.BALANCED);
    }

    void start(Output output, ExposureMetering.Options options, Limits limits, AutoExposure seed,
               PointAfController.Capture focus, long budgetMs, ProcessingPolicy policy) {
        start(output,options,limits,seed,focus,budgetMs,policy,ExposurePriority.AUTO);
    }

    void start(Output output, ExposureMetering.Options options, Limits limits, AutoExposure seed,
               PointAfController.Capture focus, long budgetMs, ProcessingPolicy policy, int locks) {
        checkOwner();
        if (this.options != null) throw new IllegalStateException("Capture already started");
        if (output == null || options == null || limits == null || seed == null || budgetMs <= 0)
            throw new IllegalArgumentException("Incomplete capture settings");
        this.policy = policy;
        budgetMs = Math.min(budgetMs, policy.meterMs());
        this.output = output;
        this.options = options;
        this.limits = limits;
        this.focus = focus;
        started = clock.getAsLong();
        if (options.forceBaseIso && AutoExposure.baseIso(limits.minIso, limits.analogMaximum) == 0) {
            finish(Failure.ISO_UNAVAILABLE);
            return;
        }
        CaptureExposurePlan initial;
        try {
            initial = limits.plan(seed, options.forceBaseIso);
            if (options.mode != ExposureMetering.STANDARD) {
                // Request bounds are narrower than the physical bounds used by validate().
                // The HAL rounds shutter times to sensor lines and ISO to gain steps.
                Limits range=ExposurePriority.constrain(locks,initial.requested,limits);
                search = new ExposureMetering.Search(range.minTime, range.maxTime, range.minIso,
                        options.forceBaseIso ? range.minIso : range.maxIso,
                        TimeUnit.MILLISECONDS.toNanos(budgetMs), clock, policy);
            }
        } catch (IllegalArgumentException invalid) {
            finish(Failure.INVALID_EXPOSURE);
            return;
        }
        if (search == null) {
            winner = initial;
            finish(null);
            return;
        }
        request(search.start(initial.requested));
    }

    private void request(AutoExposure target) {
        pending = limits.plan(target, options.forceBaseIso);
        long remaining = search.allowExposure(pending.requested.shutterNs);
        if (remaining>0) {
            if (search.frames()>0) worker.remove(deadline);
            if (!worker.postDelayed(deadline, (remaining+999_999)/1_000_000)) {
                finish(Failure.CANCELLED);
                return;
            }
        }
        listener.request(pending, focus);
    }

    void probeFailed(CaptureExposurePlan token, Failure reason) {
        checkOwner();
        if (pending != null && pending == token && reason != null) finish(reason);
    }

    /** Transfers ownership, even for stale or failed probes. No scan or wait on this thread. */
    void deliver(CaptureExposurePlan token, Frame frame) {
        checkOwner();
        if (pending == null || token != pending) {
            frame.close();
            return;
        }
        pending = null;
        Failure invalid = validate(token, frame);
        if (invalid != null) {
            frame.close();
            finish(invalid);
            return;
        }
        if (firstLayout == null) firstLayout = frame.layout;
        scanning = true;
        try {
            scanner.execute(() -> scan(token, frame));
        } catch (RejectedExecutionException | OutOfMemoryError rejected) {
            scanning = false;
            frame.close();
            finish(Failure.SCANNER_UNAVAILABLE);
        }
    }

    private Failure validate(CaptureExposurePlan token, Frame frame) {
        if (search.expired()) return Failure.TIMEOUT;
        if (token.lockedIso != 0 && (frame.iso == null || frame.iso != token.lockedIso))
            return Failure.ISO_MISMATCH;
        if (!token.accepts(frame.exposureNs, frame.iso) || frame.iso < limits.minIso
                || frame.iso > limits.maxIso || frame.exposureNs > limits.maxTime)
            return Failure.INVALID_EXPOSURE;
        // NX737J reports 80,127 ns for its 80,128 ns minimum. Allow one ns
        // only at both requested floors, with no larger relative error. Scan
        // the real frame and keep its exact time for every result check.
        if (frame.exposureNs < limits.minTime && !(limits.minTime >= 80_128L
                && token.requested.shutterNs == limits.minTime && frame.exposureNs == limits.minTime - 1
                && token.requested.iso == limits.minIso && frame.iso == limits.minIso))
            return Failure.INVALID_EXPOSURE;
        if (frame.resultTimestampNs == null || frame.timestampNs < 0
                || frame.timestampNs != frame.resultTimestampNs
                || (!probes.isEmpty() && frame.timestampNs <= probes.get(probes.size() - 1).timestampNs))
            return Failure.INVALID_RAW;
        RawLayout l = frame.layout;
        if (l == null || frame.pixels.remaining() < l.requiredBytes
                || (firstLayout != null && !firstLayout.sameSensorArea(l))) return Failure.INVALID_RAW;
        return null;
    }

    private void scan(CaptureExposurePlan token, Frame frame) {
        if (Thread.currentThread() == owner) {
            scanning = false;
            frame.close();
            finish(Failure.SCANNER_UNAVAILABLE);
            return;
        }
        RawHighlightMeter.Stats stats = null;
        try {
            stats = RawHighlightMeter.scan(frame.pixels, frame.layout, options.mode,
                    () -> finished || search.expired(), spatial);
        } catch (IOException | RuntimeException | OutOfMemoryError invalid) {
            // The worker distinguishes cancellation and deadline expiry from invalid input.
        }
        RawHighlightMeter.Stats result = stats;
        // Cancellation still needs a worker acknowledgement before it can retire the reader.
        if (!worker.post(() -> scanned(token, frame, result))) {
            // A shutting-down handler cannot acknowledge the scan. Do not strand
            // a retirement registered by cancel(), or close the reader before the frame.
            try { frame.close(); }
            finally { scanReleased(); }
        }
    }

    private void scanned(CaptureExposurePlan token, Frame frame, RawHighlightMeter.Stats stats) {
        checkOwner();
        scanning = false;
        if (finished || search.expired() || stats == null) {
            frame.close();
            if (!finished) finish(search.expired() ? Failure.TIMEOUT : Failure.INVALID_RAW);
            else scanReleased();
            return;
        }
        probes.add(new Probe(token, frame, stats, search.prediction()));
        if (search.observe(frame.exposureNs, frame.iso, stats)) {
            winner = token;
            if (output == Output.SINGLE_RAW) {
                if (retained != null) retained.close();
                retained = frame;
            }
        }
        if (frame != retained) frame.close();
        AutoExposure next = search.next();
        if (next != null) request(next);
        else finish(winner == null ? Failure.NO_SAFE_EXPOSURE : null);
    }

    void cancel() {
        checkOwner();
        if (options != null) finish(Failure.CANCELLED);
    }

    // Call after cancellation, before closing this reader or stopping the worker.
    // A selected frame already handed to the writer has its own lifetime. The
    // hook can run on the scanner if the handler rejects its final acknowledgement.
    void whenDrained(Runnable release) {
        checkOwner();
        synchronized (this) {
            if (!finished || retiring) throw new IllegalStateException("Invalid reader retirement");
            retiring = true;
            if (scanning) {
                afterScan = release;
                return;
            }
        }
        release.run();
    }

    private void scanReleased() {
        Runnable release;
        synchronized (this) {
            scanning = false;
            release = afterScan;
            afterScan = null;
        }
        if (release != null) release.run();
    }

    private void finish(Failure failure) {
        checkOwner();
        if (finished) return;
        finished = true;
        worker.remove(deadline);
        pending = null;
        if (failure != null && retained != null) retained.close();
        Outcome result = new Outcome(this, failure);
        retained = null;
        listener.complete(result);
    }

    private void checkOwner() {
        if (Thread.currentThread() != owner) throw new IllegalStateException("Wrong camera worker");
    }
}
