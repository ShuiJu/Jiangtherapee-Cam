package com.prismraw.camera;

import android.app.ActivityManager;
import android.content.Context;
import android.content.res.AssetFileDescriptor;
import android.os.Build;
import android.os.SystemClock;
import android.util.Log;

import com.qualcomm.qti.QnnDelegate;
import org.tensorflow.lite.Interpreter;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.channels.FileChannel;
import java.security.MessageDigest;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;
import java.util.Locale;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.function.Consumer;

final class N7Htp {
    private static final String TAG = "JCamN7";
    private enum Backend {
        HTP("Qualcomm HTP"), NPU("MediaTek NeuroPilot APU"), GPU("LiteRT GPU"), CPU("XNNPACK CPU");
        final String label;
        Backend(String label) { this.label = label; }
    }

    // Keep accelerator creation, invocation and teardown on the same thread, including EGL-backed GPU devices.
    private static volatile Thread owner;
    private static final ExecutorService inference = Executors.newSingleThreadExecutor(
            action -> new Thread(() -> { owner=Thread.currentThread(); action.run(); }, "n7-inference"));
    private static volatile N7Htp active;


    private final Context context;
    private volatile Session prior;
    private volatile Session frame;
    private volatile Fallback fallback;
    private final Usage usage = new Usage();
    private boolean flushOnIdle;
    private static boolean attemptedCacheFlush;

    static boolean ready() { return active!=null; }


    // The delegate knows the DSP ISA. File presence alone cannot establish FP16 support.
    private static Boolean fp16;
    static synchronized boolean supportsHtp(Context context) {
        if (fp16 != null) return fp16;
        File libs = new File(context.getApplicationInfo().nativeLibraryDir);
        boolean paired = false;
        String[] files = libs.list();
        if (files != null && new File(libs, "libQnnHtp.so").isFile()) {
            for (String name : files) {
                if (name.matches("libQnnHtpV[0-9]+Stub[.]so") && new File(libs, name).isFile()
                        && new File(libs, name.replace("Stub", "Skel")).isFile()) {
                    paired = true;
                    break;
                }
            }
        }
        try {
            fp16 = paired && QnnDelegate.checkCapability(QnnDelegate.Capability.HTP_RUNTIME_FP16);
        } catch (RuntimeException | LinkageError failure) {
            Log.w(TAG, "HTP capability unavailable", failure);
            fp16 = false;
        }
        Log.i(TAG, "HTP paired=" + paired + " FP16=" + fp16);
        return fp16;
    }
    static boolean coldHtp(Context app) {
        HtpCache cache=CachePreferences.cache(app);
        return active==null && supportsHtp(app) && (!cache.cached("n7-prior-") || !cache.cached("n7-frame-"));
    }
    private static volatile boolean cpuRequired;
    static boolean needsCpu() {
        N7Htp engine=active;
        return engine==null ? cpuRequired : engine.fallback!=null;
    }

    // Job counts belong to the inference executor. The UI may request one
    // trim per completed burst, never for an untouched launch warmup.
    static final class Usage {
        private int jobs;
        private final AtomicBoolean usedHtp = new AtomicBoolean();

        boolean idle() { return jobs==0; }
        void acquire() {
            usedHtp.set(false);
            jobs++;
        }
        boolean release(boolean htp) {
            if (--jobs!=0) return false;
            usedHtp.set(htp);
            return true;
        }
        boolean requestTrim(int mode, CaptureBudget.Reason reason) {
            return reason==CaptureBudget.Reason.PEAK_MEMORY && CaptureUiPolicy.nano(mode)
                    && usedHtp.compareAndSet(true,false);
        }
        boolean canRestore(File prior, File frame) {
            return idle() && prior!=null && frame!=null
                    && FirstRunState.hasContext(prior) && FirstRunState.hasContext(frame);
        }
    }

    // A used interpreter keeps its tensor arena resident. Only retire it on
    // a real refusal, with both context binaries available for the next job.
    static void trimForMemory(int mode, CaptureBudget.Reason reason) {
        N7Htp engine=active;
        if (engine==null || !engine.usage.requestTrim(mode,reason)) return;
        inference.execute(() -> {
            if (engine!=active || !engine.usage.canRestore(engine.prior.cache,engine.frame.cache)) return;
            long before=android.os.Debug.getNativeHeapAllocatedSize();
            engine.retireIdle();
            Log.i(TAG,"Retired idle Nano HTP for memory nativeBytes="+before+
                    " -> "+android.os.Debug.getNativeHeapAllocatedSize());
        });
    }

    // Night owns a different model. Retire idle Nano delegates on their EGL
    // owner, serialized with job acquisition, warmup and release.
    static void trimForNight() {
        inference.execute(() -> {
            N7Htp engine=active;
            if (engine==null || !engine.usage.idle()) return;
            engine.retireIdle();
            Log.i(TAG,"Retired idle Nano sessions for Night");
        });
    }

    private void retireIdle() {
        active=null;
        for (Session session : new Session[]{frame,prior}) {
            try { session.close(); }
            catch (RuntimeException | LinkageError error) { Log.w(TAG,"Nano teardown",error); }
        }
    }

    static void clearIdle(Context app) throws Exception {
        onInference(()->{
            N7Htp engine=active;
            if(engine!=null) {
                if(!engine.usage.idle()) throw new java.io.IOException("请等合成完成后再试");
                active=null;
                try {engine.frame.close();} finally {engine.prior.close();}
            }
            attemptedCacheFlush=false;
            HtpCache.remove(CachePreferences.cache(app).platform);
            for(String old:new String[]{"n7v5-htp-607f97f9b308","n7v5-htp","night-601750"})
                HtpCache.remove(new File(app.getCodeCacheDir(),old+"-"+Build.FINGERPRINT.hashCode()));
            return null;
        });
    }

    private static N7Htp get(Context context) throws Exception {
        if (active != null) return active;
        N7Htp engine = new N7Htp(context.getApplicationContext());
        boolean cold=coldHtp(context);
        engine.prior = engine.open("prior", 0, new StringBuilder(), "重建网络");
        FirstRun.frame();
        try {
            engine.frame = engine.open("frame", 0, new StringBuilder(), "FrameCheck");
        } catch (Exception | LinkageError | OutOfMemoryError error) {
            engine.prior.close();
            throw error;
        }
        // QNN may write large binaries on delegate teardown. Limit
        // this to one slow HTP initialization per process and keep warm sessions.
        engine.flushOnIdle = !attemptedCacheFlush
                && engine.prior.backend == Backend.HTP && engine.frame.backend == Backend.HTP
                && cold;
        cpuRequired = engine.fallback != null;
        active = engine;
        return engine;
    }

    // A newly compiled graph may only be saved on delegate close. Drain both on
    // the owning thread before reporting readiness. Verify by reopening for capture.
    static String prepareLaunch(Context app) throws Exception {
        return onInference(() -> {
            N7Htp engine=get(app);
            if(engine.flushOnIdle && engine.usage.idle()){
                attemptedCacheFlush=true;
                active=null;
                try {engine.frame.close();} finally {engine.prior.close();}
                Log.i(TAG,"Startup HTP cache flushed");
                engine=get(app);
            }
            return engine.backend();
        });
    }
    private final Backend[] backends;

    private final boolean mediatek;
    private final StringBuffer history = new StringBuffer();
    private N7Htp(Context context) {
        this(context, Build.HARDWARE + " " + Build.BOARD + " " +
            (Build.VERSION.SDK_INT >= 31 ? Build.SOC_MANUFACTURER + " " + Build.SOC_MODEL : ""));
    }

    private N7Htp(Context context, String device) {
        this.context = context;
        String platform = device.toLowerCase(Locale.ROOT);
        mediatek = platform.contains("mediatek") || platform.contains("dimensity")
                || platform.matches(".*(?:^|[^a-z0-9])(?:mtk|mt[6-9][0-9]{3}).*");
        if (mediatek) {
            backends = new Backend[]{Backend.NPU, Backend.GPU, Backend.CPU};
        } else if (supportsHtp(context)) {
            backends = new Backend[]{Backend.HTP, Backend.GPU, Backend.CPU};
        } else {
            backends = new Backend[]{Backend.GPU, Backend.CPU};
        }
    }

    static Job openJob(Context context, Consumer<Fallback> onFallback, N7CaptureDiagnostics diagnostics) throws Exception {
        Job job = onInference(() -> {
            N7Htp previous=active;
            if(previous!=null && previous.usage.idle() && supportsHtp(context) &&
                    (previous.prior.missing() || previous.frame.missing())) {
                active=null;
                try {previous.frame.close();} finally {previous.prior.close();}
                attemptedCacheFlush=false;
            }
            N7Htp engine = get(context);
            if (engine.fallback != null) CpuFallback.require(context);
            Job result = new Job(engine, onFallback, diagnostics);
            engine.usage.acquire();
            return result;
        });
        try {
            job.engine.reportFallback(onFallback);
            return job;
        } catch (RuntimeException | Error error) {
            job.releaseAfterFusion();
            throw error;
        }
    }

    private static <T> T onInference(Callable<T> action) throws Exception {
        // A whole fusion task runs on the same executor as the interpreter. Native
        // frame callbacks already own this thread, so they never wait on their own queue.
        if(Thread.currentThread()==owner) return action.call();
        Future<T> future = inference.submit(action);
        boolean interrupted = false;
        try {
            while (true) {
                try {
                    return future.get();
                } catch (InterruptedException error) {
                    // JNI owns the direct buffers until this call returns.
                    interrupted = true;
                } catch (ExecutionException error) {
                    Throwable cause = error.getCause();
                    if (cause instanceof Error) throw (Error) cause;
                    if (cause instanceof Exception) throw (Exception) cause;
                    throw new IllegalStateException(cause);
                }
            }
        } finally {
            if (interrupted) Thread.currentThread().interrupt();
        }
    }

    private void reportFallback(Consumer<Fallback> listener) {
        Fallback event = fallback;
        if (event != null && listener != null) listener.accept(event);
    }

    static final class Fallback {
        final String reason;

        Fallback(String reason) { this.reason = reason; }
    }

    // The native runner calls back on the job that owns the fallback listener.
    static final class Job {
        private final N7Htp engine;
        private final Consumer<Fallback> onFallback;
        private final N7CaptureDiagnostics diagnostics;

        Job(N7Htp engine, Consumer<Fallback> onFallback, N7CaptureDiagnostics diagnostics) {
            this.engine = engine;
            this.onFallback = onFallback;
            this.diagnostics = diagnostics;
        }

        double[] fuse(Callable<double[]> task) throws Exception { return onInference(task); }

        // JNI after finishPreparation, before any RAW upload. Grant exactly the selected
        // input bytes so a native retry can only reduce the footprint.
        long admitRaw(String directory, int width, int height, int captured, int used, int maxShiftPx,
                      long maxAllocation, long rawAllocation, long rawAggregate) throws IOException {
            ActivityManager manager = engine.context.getSystemService(ActivityManager.class);
            if (manager == null) throw new IOException("N7 INVALID_RESOURCES");
            ActivityManager.MemoryInfo info = new ActivityManager.MemoryInfo();
            manager.getMemoryInfo(info);
            long memory = info.lowMemory ? 0 : Math.max(0, info.availMem - info.threshold);
            CaptureBudget.Resources resources = new CaptureBudget.Resources(memory,
                    new File(directory).getUsableSpace(), 0, maxAllocation, rawAllocation, rawAggregate,
                    false, CaptureBudget.Backend.WINDOWED_V1);
            CaptureBudget.Decision decision = CaptureBudget.afterDis(
                    new CaptureBudget.Job(CaptureBudget.Mode.NANO, captured, used, maxShiftPx, false, diagnostics.compact),
                    new CaptureBudget.Size(width, height), resources, diagnostics.policy);
            if (!decision.accepted()) throw new IOException("N7 " + decision.reason
                    + " required=" + decision.required + " available=" + decision.available);
            diagnostics.rawGrant = decision.estimate;
            android.util.Log.i("JCamN7","afterDIS used="+used+" input="+decision.estimate.input+
                    " chunk="+decision.estimate.chunkFrames+" peak="+decision.estimate.peakBytes+" available="+memory);
            return decision.estimate.rawBytes;
        }

        int rawChunkFrames() { return diagnostics.rawGrant.chunkFrames; }

        void prior(ByteBuffer stats, ByteBuffer aux, ByteBuffer result) throws Exception {
            engine.run(true, new Object[]{stats, aux}, Collections.singletonMap(0, result), onFallback);
        }

        private final Object[] frameInputs = new Object[1];
        private final Map<Integer,Object> frameOutputs = new HashMap<>();
        void frame(ByteBuffer inputs, ByteBuffer trust, ByteBuffer shift) throws Exception {
            frameInputs[0]=inputs; frameOutputs.put(0,trust); frameOutputs.put(1,shift);
            try { engine.run(false,frameInputs,frameOutputs,onFallback); }
            finally { frameInputs[0]=null; frameOutputs.clear(); }
        }

        private final AtomicBoolean released = new AtomicBoolean();
        void releaseAfterFusion() {
            if (!released.compareAndSet(false, true)) return;
            inference.execute(() -> {
                boolean htp=engine.frame.backend==Backend.HTP && engine.prior.backend==Backend.HTP;
                if (!engine.usage.release(htp) || active!=engine || !engine.flushOnIdle || !htp) return;
                attemptedCacheFlush = true;
                active = null;
                long t = SystemClock.elapsedRealtime();
                for (Session session : new Session[]{engine.frame, engine.prior}) {
                    try {
                        session.close();
                    } catch (RuntimeException | LinkageError error) {
                        Log.w(TAG, "N7 HTP cache flush failed", error);
                    }
                }
                Log.i(TAG, "N7 HTP cache flush ms=" + (SystemClock.elapsedRealtime() - t));
            });
        }

        String backend() { return engine.backend(); }
        String diagnostics() { return engine.history.toString(); }
    }

    private Session open(String name, int start, StringBuilder reasons, String stage) throws Exception {
        for (int index = start; index < backends.length; index++) {
            Backend backend = backends[index];
            if (backend == Backend.CPU) {
                cpuRequired = true;
                CpuFallback.require(context);
            }
            long opening = SystemClock.elapsedRealtime();
            try {
                Session session = new Session(context, name, backend, index, mediatek);
                history.append(name + " " + backend + " open " +
                        (SystemClock.elapsedRealtime()-opening) + "ms\n");
                if (backend == Backend.CPU) {
                    String reason = stage + " 切换到 CPU\n" + reasons;
                    if (fallback != null) reason = fallback.reason + "\n\n" + reason;
                    fallback = new Fallback(reason);
                }
                Log.i(TAG, name + " selected " + backend.label + " ms=" + (SystemClock.elapsedRealtime()-opening));
                return session;
            } catch (Exception | LinkageError | OutOfMemoryError error) {
                history.append(name + " " + backend + " open failed " +
                        (SystemClock.elapsedRealtime()-opening) + "ms " + error + "\n");
                if (backend == Backend.CPU) throw error;
                appendFailure(reasons, backend, "初始化", error);
            }
        }
        throw new IllegalStateException("No inference backend");
    }

    private static void appendFailure(StringBuilder reasons, Backend backend, String stage, Throwable error) {
        Log.w(TAG, backend.label + " failed during " + stage, error);
        String detail = error.getMessage();
        if (detail == null || detail.trim().isEmpty()) detail = error.getClass().getSimpleName();
        if (reasons.length() > 0) reasons.append('\n');
        reasons.append(backend.label).append(' ').append(stage).append(" · ")
                .append(detail, 0, Math.min(detail.length(), 350));
    }

    private void run(boolean isPrior, Object[] inputs, Map<Integer, Object> outputs,
                     Consumer<Fallback> onFallback) throws Exception {
        onInference(() -> {
            if (active != this) throw new IllegalStateException("The N7 inference session has closed");
            Session session = isPrior ? prior : frame;
            boolean retried=false;
            StringBuilder reasons = new StringBuilder();
            while (true) {
                try {
                    session.run(inputs, outputs);
                    return null;
                } catch (RuntimeException | LinkageError | OutOfMemoryError error) {
                    if (session.backend == Backend.CPU) throw error;
                    appendFailure(reasons, session.backend, "推理", error);
                    history.append((isPrior ? "prior" : "frame") + " " +
                            session.backend + " run failed " + error + "\n");
                    session.close();
                    try {
                        int next=session.index+1;
                        if(session.backend==Backend.HTP && !retried && !(error instanceof OutOfMemoryError)) {
                            retried=true;
                            HtpCache.remove(session.cache);
                            next=session.index;
                            for(Object input:inputs) if(input instanceof ByteBuffer) ((ByteBuffer)input).rewind();
                            for(Object output:outputs.values()) if(output instanceof ByteBuffer) ((ByteBuffer)output).rewind();
                        }
                        session = open(isPrior ? "prior" : "frame", next, reasons,
                                isPrior ? "重建网络" : "FrameCheck");
                    } catch (Exception | LinkageError | OutOfMemoryError unavailable) {
                        active = null;
                        (isPrior ? frame : prior).close();
                        throw unavailable;
                    }
                    if (isPrior) prior = session;
                    else frame = session;
                    reportFallback(onFallback);
                }
            }
        });
    }

    private String backend() {
        Session p = prior, f = frame;
        if (p.backend == f.backend) return p.backend.label;
        return "Prior " + p.backend.label + " / FrameCheck " + f.backend.label;
    }

    private static final class Session {
        private final Backend backend;
        private final int index;
        private final QnnDelegate delegate;
        private final Interpreter interpreter;
        private final N7LiteRt accelerator;
        private final N7Worker isolated;
        private File cache;
        private boolean missing() {return backend==Backend.HTP && !FirstRunState.hasContext(cache);}

        Session(Context context, String name, Backend backend, int index, boolean mediatek) throws Exception {
            this.backend = backend;
            this.index = index;
            isolated = mediatek && backend != Backend.CPU
                    ? new N7Worker(context, name, backend == Backend.NPU) : null;
            if (isolated != null) {
                accelerator = null;
                delegate = null;
                interpreter = null;
                return;
            }
            if (backend == Backend.GPU) {
                accelerator = new N7LiteRt(context, name, false);
                delegate = null;
                interpreter = null;
                return;
            }
            accelerator = null;
            // Android 14 lacks the covariant MappedByteBuffer.rewind() method.
            ByteBuffer model;
            try (AssetFileDescriptor asset = context.getAssets().openFd("n7v5/" + name + ".tflite");
                 FileInputStream file = new FileInputStream(asset.getFileDescriptor())) {
                model = file.getChannel().map(FileChannel.MapMode.READ_ONLY, asset.getStartOffset(), asset.getLength());
            }
            if (backend == Backend.CPU) {
                delegate = null;
                interpreter = new Interpreter(model, new Interpreter.Options().setNumThreads(5).setUseXNNPACK(true));
                return;
            }
            QnnDelegate.Options options = new QnnDelegate.Options();
            File libs = new File(context.getApplicationInfo().nativeLibraryDir);
            options.setBackendType(QnnDelegate.Options.BackendType.HTP_BACKEND);
            options.setLibraryPath(new File(libs, "libQnnHtp.so").toString());
            options.setSkelLibraryDir(libs.toString());
            options.setHtpPrecision(QnnDelegate.Options.HtpPrecision.HTP_PRECISION_FP16);
            options.setHtpPerformanceMode(QnnDelegate.Options.HtpPerformanceMode.HTP_PERFORMANCE_BURST);
            options.setHtpUseConvHmx(QnnDelegate.Options.HtpUseConvHmx.HTP_CONV_HMX_ON);
            options.setLogLevel(Log.isLoggable("JCamHTP", Log.DEBUG)
                    ? QnnDelegate.Options.LogLevel.LOG_LEVEL_INFO : QnnDelegate.Options.LogLevel.LOG_LEVEL_ERROR);
            String token=HtpCache.token("n7-"+name+"-",model);
            String legacy="prior".equals(name)?"n7v5-htp-607f97f9b308":"n7v5-htp";
            cache=CachePreferences.cache(context).migrate(new File(context.getCodeCacheDir(),
                    legacy+"-"+Build.FINGERPRINT.hashCode()),token);
            options.setModelToken(token);
            QnnDelegate[] accepted=new QnnDelegate[1];
            interpreter=HtpCache.recover(cache,()->{
                if(cache.isDirectory() || cache.mkdirs()) options.setCacheDir(cache.getPath());
                model.rewind();
                QnnDelegate candidate=new QnnDelegate(options);
                try {
                    Interpreter ready=new Interpreter(model,new Interpreter.Options().setUseXNNPACK(false).addDelegate(candidate));
                    accepted[0]=candidate;
                    return ready;
                } catch(RuntimeException|Error failure) {
                    candidate.close();
                    throw failure;
                }
            });
            delegate=accepted[0];
        }

        void run(Object[] inputs, Map<Integer, Object> outputs) {
            if (isolated != null) {
                isolated.run((ByteBuffer) inputs[0],
                        (ByteBuffer) (inputs.length == 1 ? outputs.get(0) : inputs[1]),
                        (ByteBuffer) outputs.get(inputs.length == 1 ? 1 : 0));
                return;
            }
            if (accelerator != null) {
                if (inputs.length == 1) {
                    accelerator.run((ByteBuffer) inputs[0], (ByteBuffer) outputs.get(0), (ByteBuffer) outputs.get(1));
                } else {
                    accelerator.run((ByteBuffer) inputs[0], (ByteBuffer) inputs[1], (ByteBuffer) outputs.get(0));
                }
                return;
            }
            for (Object input : inputs) ((ByteBuffer) input).rewind();
            for (Object output : outputs.values()) ((ByteBuffer) output).rewind();
            interpreter.runForMultipleInputsOutputs(inputs, outputs);
        }

        void close() {
            if (isolated != null) isolated.close();
            if (accelerator != null) accelerator.close();
            if (interpreter != null) interpreter.close();
            if (delegate != null) delegate.close();
        }
    }
}
