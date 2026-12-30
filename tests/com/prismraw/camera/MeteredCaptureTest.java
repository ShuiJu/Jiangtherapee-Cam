package com.prismraw.camera;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;

import static com.prismraw.camera.MeteredCapture.*;

public final class MeteredCaptureTest {
    private static void check(boolean value, String reason) {
        if (!value) throw new AssertionError(reason);
    }

    private static final class Raw extends Frame {
        int closes;
        Raw(long stamp, long time, int iso, int peak) throws IOException {
            this(stamp, time, iso, peak, 0);
        }
        Raw(long stamp, long time, int iso, int peak, int second) throws IOException {
            super(new RawLayout(RawLayout.Format.RAW_SENSOR, RawLayout.Cfa.RGGB,
                            100, 100, 200, 2, 0, 0, 100, 100, null, 1023),
                    ByteBuffer.allocate(20000).order(ByteOrder.LITTLE_ENDIAN).putShort(0, (short) peak).putShort(2, (short) second),
                    stamp, stamp, time, iso);
        }
        @Override public void close() { check(++closes == 1, "duplicate close"); }
    }

    private static final class Camera implements Worker, Listener {
        final Thread owner = Thread.currentThread();
        final BlockingQueue<Runnable> callbacks = new LinkedBlockingQueue<>();
        final AtomicLong clock = new AtomicLong();
        final MeteredCapture shot;
        CaptureExposurePlan token;
        PointAfController.Capture focus;
        Outcome outcome;
        Runnable timer;
        long expectedMs = 100;
        int requests;
        boolean rejectPost;

        Camera(Executor scanner) {
            this(scanner,false);
        }

        Camera(Executor scanner,boolean spatial) {
            shot = new MeteredCapture(this, scanner, this, clock::get,spatial);
        }

        void start(Output output, String mode, long time, Integer ceiling) {
            shot.start(output, new ExposureMetering.Options(mode, true),
                    new Limits(1, 1000000, 50, 3200, ceiling), new AutoExposure(time, 50), focus, 100);
        }

        @Override public boolean post(Runnable task) {
            check(Thread.currentThread() != owner, "scan ran on camera worker");
            return !rejectPost && callbacks.offer(task);
        }
        @Override public boolean postDelayed(Runnable task, long ms) {
            check(timer == null && ms == expectedMs, "one time budget across all probes");
            timer = task;
            return true;
        }
        @Override public void remove(Runnable task) { if (timer == task) timer = null; }
        @Override public void request(CaptureExposurePlan plan, PointAfController.Capture snapshot) {
            check(snapshot == focus && Thread.currentThread() == owner, "focus changed or wrong worker");
            token = plan;
            requests++;
        }
        @Override public void complete(Outcome result) {
            check(outcome == null && Thread.currentThread() == owner && timer == null, "terminal state");
            outcome = result;
        }
        Runnable awaitScan() throws InterruptedException {
            Runnable next = callbacks.poll(3, TimeUnit.SECONDS);
            check(next != null, "missing scan callback");
            return next;
        }
    }

    private static void burst(Executor scanner) throws Exception {
        Camera c = new Camera(scanner,true);
        PointAfController af = new PointAfController();
        PointAfController.Selection tap = af.select(c, 1, PointAfController.Region.fromTap(
                0, 0, 100, 100, .5f, .5f, 1), PointAfController.Mode.CONTINUOUS_PICTURE, 0);
        af.observe(c, 1, tap, 1, PointAfController.Event.PASSIVE_FOCUSED, false, 3f);
        c.focus = af.snapshot(true);
        c.start(Output.NANO, "HIGHLIGHT", 1000000, 800);
        Raw probe = new Raw(1, 999900, 50, 1023);
        probe.black=RawClipping.Black.from(RawLayout.Cfa.RGGB,1023,new float[]{64,65,66,67},true);
        c.shot.deliver(c.token, probe);
        check(c.outcome == null, "scan completion must be asynchronous");
        c.awaitScan().run();
        Outcome result = c.outcome;
        check(result.focus.fixedDiopters == 3f && result.selected == null && probe.closes == 1,
                "release probe before burst");
        check(result.diagnostics.probes.get(0).stats.clipped == 1
                && result.diagnostics.best.actual.shutterNs == 999900 && result.plan.requested.shutterNs == 1000000,
                "one clipped site allowed, retain measured and requested exposures");
        CaptureProvenance summary = new CaptureProvenance.Builder().metering(result.diagnostics).build();
        check(result.diagnostics.probes.get(0).stats.grid.count(0,0)==1
                && summary.probe.black(RawHighlightMeter.Channel.GREEN_BLUE_ROW)==66,
                "image-free grid and probe-only black survive burst handoff");
        check(summary.probe.clipped(RawHighlightMeter.Channel.RED) == 1 && summary.raw == null
                && summary.probeRequested.shutterNs == 1000000 && summary.probeActual.shutterNs == 999900
                && summary.actual == null, "a probe cannot attest to the final burst");
        result.requireResult(999900L, 50);
        try {
            result.requireResult(1000000L, 50);
            throw new AssertionError("burst matched request but differed from probe");
        } catch (IllegalArgumentException expected) { }
        try {
            result.requireResult(999900L, 51);
            throw new AssertionError("silent gain substitution");
        } catch (IllegalArgumentException expected) { }
    }

    private static void prediction(Executor scanner) throws Exception {
        Camera c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STRICT", 500000, 800);
        Raw first = new Raw(1, 500000, 50, 400);
        c.shot.deliver(c.token, first);
        c.awaitScan().run();
        check(c.token.requested.shutterNs == 1000000, "clip the prediction to the shutter ceiling");
        Raw second = new Raw(2, 999900, 50, 800);
        c.shot.deliver(c.token, second);
        c.awaitScan().run();
        Outcome result = c.outcome;
        check(result.selected == second && first.closes == 1, "retain the measured winner");
        result.selected.close();
        CaptureProvenance snapshot = new CaptureProvenance.Builder().metering(result.diagnostics)
                .capture(result.plan.requested, result.diagnostics.best.actual)
                .raw(result.diagnostics.probes.get(1).stats, null).build();
        CaptureProvenance copy = CaptureProvenance.decode(snapshot.encode());
        check(copy.firstJump == ExposureMetering.Prediction.Source.TAIL && copy.firstEv == 1
                && copy.probes == 2 && copy.bestFrame == 2 && copy.jumps == 1 && copy.passed == 1
                && copy.fallbacks == 0 && copy.locked && copy.raw.samples == 10000
                && copy.raw.white == 1023 && copy.actual.shutterNs == 999900, "image-free adaptive summary");
    }

    private static void single(Executor scanner) throws Exception {
        Camera c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STRICT", 1, 800);
        Raw previous = null;
        for (int i = 1; i <= 12; i++) {
            Raw raw = new Raw(i, c.token.requested.shutterNs, 50, 1022);
            c.shot.deliver(c.token, raw);
            c.awaitScan().run();
            check(raw.closes == 0 && (previous == null || previous.closes == 1), "replace best once");
            previous = raw;
        }
        check(c.requests == 12 && c.outcome.selected == previous && c.outcome.diagnostics.best.frame == 12,
                "hand off only best frame at search limit");
        c.outcome.selected.close();

        c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STRICT", 1, 800);
        Raw clipped = new Raw(1, 1, 50, 1023);
        c.shot.deliver(c.token, clipped);
        c.awaitScan().run();
        check(c.outcome.diagnostics.failure == Failure.NO_SAFE_EXPOSURE && clipped.closes == 1,
                "strict refuses even one clipped site");
        CaptureProvenance failure = new CaptureProvenance.Builder().metering(c.outcome.diagnostics).build();
        check("NO_SAFE_EXPOSURE".equals(failure.reason) && failure.probe == null && failure.bestFrame == null
                && failure.probes == 1, "failed metering must not invent a winning measurement");
    }

    private static Camera minimumProbe(Executor scanner, long min, long request, long actual,
                                       int iso, boolean locked, int peak) throws Exception {
        Camera c = new Camera(scanner);
        c.shot.start(Output.SINGLE_RAW, new ExposureMetering.Options("HIGHLIGHT", locked),
                new Limits(min, 28558125, 100, 6375, 800), new AutoExposure(request, 100), null, 100);
        check(c.token.requested.shutterNs == request, "unexpected floor request");
        Raw frame = new Raw(1, actual, iso, peak, peak); // allowance is one
        c.shot.deliver(c.token, frame);
        if (c.outcome == null) c.awaitScan().run();
        return c;
    }

    private static void floorRounding(Executor scanner) throws Exception {
        for (boolean lock : new boolean[] {false, true}) {
            Camera c = minimumProbe(scanner, 80128, 80128, 80127, 100, lock, 600);
            check(c.requests == 2, "scan a one-ns floor rounding and continue searching");
            // A clipped next probe brackets the measured minimum.
            while (c.outcome == null) {
                Raw clipped = new Raw(c.requests, c.token.requested.shutterNs, c.token.requested.iso, 1023, 1023);
                c.shot.deliver(c.token, clipped);
                c.awaitScan().run();
            }
            check(c.outcome.selected.exposureNs == 80127 && c.outcome.plan.requested.shutterNs == 80128,
                    "retain actual time separately from the request");
            c.outcome.requireResult(80127L, 100);
            try {
                c.outcome.requireResult(80128L, 100);
                throw new AssertionError("rounded request substituted for measured result");
            } catch (IllegalArgumentException expected) {}
            c.outcome.selected.close();
        }
        check(minimumProbe(scanner, 80128, 80128, 80127, 100, false, 1023).outcome.diagnostics.failure
                == Failure.NO_SAFE_EXPOSURE, "rounded frame must still pass clipping");
        check(minimumProbe(scanner, 80128, 80128, 80126, 100, false, 0).outcome.diagnostics.failure
                == Failure.INVALID_EXPOSURE, "two ns below floor");
        check(minimumProbe(scanner, 80128, 80129, 80127, 100, false, 0).outcome.diagnostics.failure
                == Failure.INVALID_EXPOSURE, "non-minimum request");
        check(minimumProbe(scanner, 80128, 80128, 80127, 101, false, 0).outcome.diagnostics.failure
                == Failure.INVALID_EXPOSURE, "wrong ISO at floor");
        check(minimumProbe(scanner, 80128, 80128, 80127, 101, true, 0).outcome.diagnostics.failure
                == Failure.ISO_MISMATCH, "locked ISO still exact");
        check(minimumProbe(scanner, 100, 100, 99, 100, false, 0).outcome.diagnostics.failure
                == Failure.INVALID_EXPOSURE, "larger relative error");
    }

    private static void failurePaths(Executor scanner) throws Exception {
        Camera c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STANDARD", 100, null);
        check(c.requests == 0 && c.outcome.diagnostics.failure == Failure.ISO_UNAVAILABLE, "unsupported lock");
        c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STANDARD", 100, 800);
        check(c.requests == 0 && c.outcome.plan.lockedIso == 50, "standard bypasses RAW scan");
        c.outcome.requireResult(100L, 50);

        c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STRICT", 100, 800);
        Raw wrong = new Raw(1, 100, 100, 0);
        c.shot.deliver(c.token, wrong);
        check(c.outcome.diagnostics.failure == Failure.ISO_MISMATCH && wrong.closes == 1, "wrong probe ISO");

        c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STRICT", 100, 800);
        CaptureExposurePlan first = c.token;
        Raw retained = new Raw(1, 100, 50, 990);
        c.shot.deliver(first, retained);
        c.awaitScan().run();
        Raw stale = new Raw(2, 100, 50, 0);
        c.shot.deliver(first, stale);
        check(stale.closes == 1 && c.outcome == null && c.requests == 2, "reject stale probe");
        c.timer.run();
        check(c.outcome.diagnostics.failure == Failure.TIMEOUT && retained.closes == 1, "lost frame deadline");

        c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STRICT", 100, 800);
        Raw late = new Raw(1, 100, 50, 0);
        c.shot.deliver(c.token, late);
        Runnable completion = c.awaitScan();
        c.shot.cancel();
        boolean[] retired = {false};
        c.shot.whenDrained(() -> {
            check(late.closes == 1, "close frame before reader");
            retired[0] = true;
        });
        check(!retired[0], "worker must defer reader teardown");
        completion.run();
        check(c.outcome.diagnostics.failure == Failure.CANCELLED && retired[0], "late callback release");

        c = new Camera(scanner);
        c.start(Output.SINGLE_RAW, "STRICT", 100, 800);
        Raw expired = new Raw(1, 100, 50, 1000);
        c.shot.deliver(c.token, expired);
        completion = c.awaitScan();
        c.clock.set(TimeUnit.MILLISECONDS.toNanos(100));
        completion.run();
        check(c.outcome.diagnostics.failure == Failure.TIMEOUT && expired.closes == 1 && c.requests == 1,
                "elapsed budget enforced even before delayed watchdog runs");

        c = new Camera(Runnable::run);
        c.start(Output.SINGLE_RAW, "STRICT", 100, 800);
        Raw inline = new Raw(1, 100, 50, 0);
        c.shot.deliver(c.token, inline);
        check(c.outcome.diagnostics.failure == Failure.SCANNER_UNAVAILABLE && inline.closes == 1,
                "refuse inline scanning");
    }

    private static void scannerRetirement() throws Exception {
        Camera rejected = new Camera(task -> { throw new java.util.concurrent.RejectedExecutionException(); });
        rejected.start(Output.SINGLE_RAW, "STRICT", 100, 800);
        CaptureLifecycleTest.Shot s = new CaptureLifecycleTest.Shot(1);
        check(s.tx.start() && s.tx.probe(s.id, rejected.token), "probe lifecycle");
        Raw raw = new Raw(1, 100, 50, 100);
        rejected.shot.deliver(rejected.token, raw);
        check(raw.closes == 1 && rejected.outcome.diagnostics.failure == Failure.SCANNER_UNAVAILABLE,
                "scanner refusal releases image");
        check(s.tx.fail(s.id, CaptureLifecycle.Failure.SCANNER, null) && !s.tx.capture(s.id),
                "scanner refusal terminates shot");
        s.ended(CaptureLifecycle.State.FAILED);

        BlockingQueue<Runnable> work = new LinkedBlockingQueue<>();
        Camera c = new Camera(work::add);
        c.rejectPost = true;
        c.start(Output.SINGLE_RAW, "STRICT", 100, 800);
        Raw leased = new Raw(1, 100, 50, 100);
        c.shot.deliver(c.token, leased);
        c.shot.cancel();
        boolean[] retired = {false};
        c.shot.whenDrained(() -> {
            check(leased.closes == 1, "reader retirement follows lost acknowledgement");
            retired[0] = true;
        });
        check(!retired[0], "scanner retains the frame");
        Thread thread = new Thread(work.remove());
        thread.start();
        thread.join();
        check(retired[0] && c.outcome.diagnostics.failure == Failure.CANCELLED, "lost scan post drained");
    }

    private static void policies(Executor scanner) throws Exception {
        for (ProcessingPolicy p : ProcessingPolicy.values()) {
            Camera c = new Camera(scanner);
            c.expectedMs = p.meterMs();
            ExposureMetering.Options options = new ExposureMetering.Options("STRICT", true);
            Limits limits = new Limits(1, 1000000, 50, 3200, 800);
            AutoExposure seed = new AutoExposure(1, 50);
            c.shot.start(Output.NANO, options, limits, seed, null, Long.MAX_VALUE, p);
            // An all-dark scene keeps bisecting up to the frame limit.
            while (c.outcome == null) {
                check(c.requests <= p.maxProbes(), "policy probe ceiling");
                Raw raw = new Raw(c.requests, c.token.requested.shutterNs, 50, 0);
                c.shot.deliver(c.token, raw);
                c.awaitScan().run();
                check(raw.closes == 1, "release each probe");
            }
            check(c.requests == p.maxProbes() && c.outcome.diagnostics.failure == null, "best measured probe");
            CaptureProvenance record = new CaptureProvenance.Builder().metering(c.outcome.diagnostics).build();
            CaptureProvenance copy = CaptureProvenance.decode(record.encode());
            check(copy.processingPolicy == p && copy.policy == ExposureMetering.STRICT
                    && copy.probes == c.requests && copy.locked, "distinct processing and clipping policies");

            Camera late = new Camera(scanner);
            late.expectedMs = p.meterMs();
            late.shot.start(Output.NANO, options, limits, seed, null, 12000, p);
            late.clock.set(1_000_000L * late.expectedMs);
            Raw raw = new Raw(1, 1, 50, 0);
            late.shot.deliver(late.token, raw);
            check(raw.closes == 1 && late.outcome.diagnostics.failure == Failure.TIMEOUT
                    && late.outcome.plan == null, "same deadline even before timer dispatch");
        }
    }

    private static void dualIso(Executor scanner) throws Exception {
        // The Nano/Night burst must replay the chosen exposure without retaining a probe.
        for (int iso:new int[]{100,400}) for (ExposureMetering mode:ExposureMetering.values()) {
            Camera burst=new Camera(scanner,true);
            burst.shot.start(Output.NANO,new ExposureMetering.Options(mode.name(),true),
                    new Limits(80128,8000000,100,6400,3200).lockedTo(iso),
                    new AutoExposure(2000000,iso),null,100,ProcessingPolicy.BALANCED,ExposurePriority.ISO);
            if (mode!=ExposureMetering.STANDARD) {
                Raw probe=new Raw(1,1999999,iso,800);
                burst.shot.deliver(burst.token,probe);
                burst.awaitScan().run();
                check(probe.closes==1 && burst.outcome.diagnostics.probes.get(0).stats.grid!=null,
                        "burst retains only clipping evidence");
            }
            check(burst.outcome.selected==null && burst.outcome.plan.lockedIso==iso &&
                    burst.outcome.plan.requested.shutterNs==2000000,"burst preserves ISO and shutter");
            burst.outcome.requireResult(1999999L,iso);
            try {
                burst.outcome.requireResult(1999999L,iso==100 ? 400 : 100);
                throw new AssertionError("accepted switched ISO during burst");
            } catch (IllegalArgumentException expected) {}
        }
        Limits limits=new Limits(80128,8000000,100,6400,3200).lockedTo(400);
        AutoExposure seed=new AutoExposure(4000000,100);
        Camera standard=new Camera(scanner);
        standard.shot.start(Output.SINGLE_RAW,new ExposureMetering.Options("STANDARD",true),
                limits,seed,null,100);
        check(standard.requests==0 && standard.outcome.plan.lockedIso==400 &&
                standard.outcome.plan.requested.shutterNs==1000000,"locked standard shutter");
        standard.outcome.requireResult(999999L,400);
        try {
            standard.outcome.requireResult(999999L,399);
            throw new AssertionError("quantized final ISO");
        } catch (IllegalArgumentException expected) {}
        for (String mode:new String[]{"HIGHLIGHT","STRICT"}) {
            for (int locks:new int[]{ExposurePriority.ISO,ExposurePriority.MANUAL}) {
                Camera c=new Camera(scanner);
                c.shot.start(Output.SINGLE_RAW,new ExposureMetering.Options(mode,true),limits,
                        new AutoExposure(2000000,400),null,100,ProcessingPolicy.BALANCED,locks);
                while (c.outcome==null) {
                    check(c.token.lockedIso==400 && c.token.requested.iso==400,"locked probe");
                    long ns=c.token.requested.shutterNs;
                    check(ns<=2000000,"do not brighten past the EV target");
                    boolean clip=locks==ExposurePriority.ISO && c.requests==1;
                    Raw raw=new Raw(c.requests,ns,400,clip ? 1023 : 0,clip ? 1023 : 0);
                    c.shot.deliver(c.token,raw);
                    c.awaitScan().run();
                }
                check(c.outcome.plan.lockedIso==400,"locked winner");
                check(locks==ExposurePriority.MANUAL ? c.requests==1 &&
                        c.outcome.plan.requested.shutterNs==2000000 :
                        c.requests>1 && c.outcome.plan.requested.shutterNs<2000000,"independent shutter");
                c.outcome.selected.close();
            }
            Camera wrong=new Camera(scanner);
            wrong.shot.start(Output.SINGLE_RAW,new ExposureMetering.Options(mode,true),limits,seed,null,100);
            wrong.shot.deliver(wrong.token,new Raw(1,1000000,100,0));
            check(wrong.outcome.diagnostics.failure==Failure.ISO_MISMATCH,"wrong base in probe");
        }
    }

    private static void priority(Executor scanner) throws Exception {
        for (boolean selected:new boolean[]{true,false}) {
            for (int ev:new int[]{-1,1}) {
                Limits bounds=new Limits(80128,30_000_000_000L,100,6375,6375);
                if (selected) bounds=bounds.lockedTo(400);
                AutoExposure seed=ExposurePriority.solve(ExposurePriority.ISO,400,1,selected ? 400 : 0,
                        6e12,ev,bounds.minTime,bounds.maxTime,100,6375);
                long ns=ev<0 ? 7_500_000_000L : 30_000_000_000L;
                Camera c=new Camera(scanner);
                c.expectedMs=6000+ns/1_000_000;
                c.shot.start(Output.SINGLE_RAW,new ExposureMetering.Options("HIGHLIGHT",selected),
                        bounds,seed,null,12000,ProcessingPolicy.RESOURCE_SAVER,ExposurePriority.ISO);
                check(c.token.requested.iso==400 && c.token.requested.shutterNs==ns,"EV-adjusted first probe");
                c.clock.set(ns+200_000_000);
                c.shot.deliver(c.token,new Raw(1,ns-1,400,100));
                c.awaitScan().run();
                check(c.outcome.selected!=null && c.outcome.diagnostics.failure==null,"long probe survives policy limit");
                c.outcome.requireResult(ns-1,400);
                c.outcome.selected.close();
            }
        }
    }

    private static void preferences() {
        ExposureMetering.Options.Store store = new ExposureMetering.Options.Store() {
            final Map<String, Object> values = new HashMap<>();
            public Map<String, ?> read() { return values; }
            public void write(String key, String mode, String lock, boolean enabled) {
                values.put(key, mode);
                values.put(lock, enabled);
            }
        };
        for (ExposureMetering mode : ExposureMetering.values()) {
            boolean lock = mode != ExposureMetering.HIGHLIGHT;
            new ExposureMetering.Options(mode.name(), lock).save(store);
            ExposureMetering.Options loaded = ExposureMetering.Options.load(store);
            check(loaded.mode == mode && loaded.forceBaseIso == lock, "preference round trip");
        }
    }

    public static void main(String[] args) throws Exception {
        preferences();
        ExecutorService scanner = MeteredCapture.newScanner();
        try {
            policies(scanner);
            dualIso(scanner);
            priority(scanner);
            burst(scanner);
            prediction(scanner);
            single(scanner);
            floorRounding(scanner);
            failurePaths(scanner);
            scannerRetirement();
        } finally {
            scanner.shutdown();
        }
        System.out.println("MeteredCaptureTest passed");
    }
}
