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
import java.nio.MappedByteBuffer;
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
    private static final AtomicBoolean warming = new AtomicBoolean();

    private final Context context;
    private volatile Session prior;
    private volatile Session frame;
    private volatile Fallback fallback;
    // Only accessed on the inference executor.
    private int jobs;
    private boolean flushOnIdle;
    private static boolean attemptedCacheFlush;

    static boolean ready() { return active!=null && !warming.get(); }
    static boolean preparing() { return warming.get(); }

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
    private static File cacheDir(Context context,String name) {
        String prefix="prior".equals(name) ? "n7v5-htp-607f97f9b308" : "n7v5-htp";
        return new File(context.getCodeCacheDir(),prefix+"-"+Build.FINGERPRINT.hashCode());
    }
    static boolean coldHtp(Context app) {
        return active==null && supportsHtp(app) && (!FirstRunState.hasContext(cacheDir(app,"prior"))
                || !FirstRunState.hasContext(cacheDir(app,"frame")));
    }
    private static volatile boolean cpuRequired;
    static boolean needsCpu() {
        N7Htp engine=active;
        return engine==null ? cpuRequired : engine.fallback!=null;
    }

    // Night owns a different model. Retire idle Nano delegates on their EGL
    // owner, serialized with job acquisition, warmup and release.
    static void trimForNight() {
        inference.execute(() -> {
            N7Htp engine=active;
            if (engine==null || engine.jobs!=0) return;
            active=null;
            for (Session session : new Session[]{engine.frame,engine.prior}) {
                try { session.close(); }
                catch (RuntimeException | LinkageError error) { Log.w(TAG,"Nano teardown",error); }
            }
            Log.i(TAG,"Retired idle Nano sessions for Night");
        });
    }

    static void prewarm(Context context, Consumer<Fallback> onFallback) {
        N7Htp cached = active;
        if (cached != null) {
            cached.reportFallback(onFallback);
            return;
        }
        // The initial mode request already owns prepareLaunch. Only prewarm a
        // previously prepared session that was trimmed, on the same setup lane.
        if (!FirstRun.ready(10) || !warming.compareAndSet(false, true)) return;
        Context app = context.getApplicationContext();
        Runnable restore = () -> {
            long started = SystemClock.elapsedRealtime();
            try {
                N7Htp session = onInference(() -> get(app));
                session.reportFallback(onFallback);
                Log.i(TAG, "N7 preview warmup ready in "
                    + (SystemClock.elapsedRealtime() - started) + " ms: " + session.backend());
            } catch (Exception | LinkageError | OutOfMemoryError failure) {
                Log.w(TAG, "N7 preview warmup could not prepare inference", failure);
            } finally {
                warming.set(false);
            }
        };
        try { FirstRunState.accelerator.execute(restore); }
        catch (java.util.concurrent.RejectedExecutionException busy) {
            warming.set(false);
            Log.w(TAG,"Preview warmup busy",busy);
        }
    }

    private static N7Htp get(Context context) throws Exception {
        if (active != null) return active;
        N7Htp engine = new N7Htp(context.getApplicationContext());
        long opening = SystemClock.elapsedRealtime();
        engine.prior = engine.open("prior", 0, new StringBuilder(), "重建网络");
        FirstRun.frame();
        try {
            engine.frame = engine.open("frame", 0, new StringBuilder(), "FrameCheck");
        } catch (Exception | LinkageError | OutOfMemoryError error) {
            engine.prior.close();
            throw error;
        }
        // SM8850 QNN 2.41 writes the large binaries on delegate teardown. Limit
        // this to one slow HTP initialization per process and keep warm sessions.
        engine.flushOnIdle = !attemptedCacheFlush
                && engine.prior.backend == Backend.HTP && engine.frame.backend == Backend.HTP
                && SystemClock.elapsedRealtime() - opening >= 3000;
        cpuRequired = engine.fallback != null;
        active = engine;
        return engine;
    }

    // A newly compiled graph may only be saved on delegate close. Drain both on
    // the owning thread before reporting readiness. Verify by reopening for capture.
    static String prepareLaunch(Context app) throws Exception {
        return onInference(() -> {
            N7Htp engine=get(app);
            if(engine.flushOnIdle && engine.jobs==0){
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
            N7Htp engine = get(context);
            if (engine.fallback != null) CpuFallback.require(context);
            Job result = new Job(engine, onFallback, diagnostics);
            engine.jobs++;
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
                if (--engine.jobs != 0 || active != engine || !engine.flushOnIdle) return;
                if (engine.frame.backend != Backend.HTP || engine.prior.backend != Backend.HTP) return;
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
                        session = open(isPrior ? "prior" : "frame", session.index + 1, reasons,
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

    // Contexts are deterministic results of two independent builds on this exact firmware.
    // Never replace an existing user cache. Only FrameCheck is unchanged. Generate the new Prior on device.
    private static final String[][] NEZHA_FILES = {
            {"n7-frame-f258c11f33a3cb173552063ebd438ad9ca4e8cd7de28909d452b258acc4f40d02.41.0_14126880287209887405.bin","890e81395dfeb569578c1b88fdd647473b81cc95e6e422d4b297e483b940a908"},
            {"n7-frame-f258c11f33a3cb173552063ebd438ad9ca4e8cd7de28909d452b258acc4f40d02.41.0_16053014849092769907.bin","7a6792dcf05c598165356cefadfcdaa24d4af110b0ee57b86a049c1c26096243"},
            {"qnn_binary_5345112681886111966.bin","f0798adfdddcd9f2f9daa30100706792b35044661efbad83d3722b509a3a3a70"}
    };
    private static boolean rejectSeed;
    private static final String NEZHA_ID = "Xiaomi/nezha/nezha:16/BP2A.250605.031.A3/OS3.0.312.0.WPACNXM:user/release-keys";

    private static File bundled(Context context, String token) {
        if(rejectSeed)return null;
        File bundled=JCamSeed.select(context,token);
        if(bundled!=null)return bundled;
        if(Build.VERSION.SDK_INT<31 || !"SM8850".equals(Build.SOC_MODEL)
                || !NEZHA_ID.equals(Build.FINGERPRINT))return null;
        if(!NEZHA_FILES[0][0].startsWith(token+"2.41.0_"))return null;
        File root=context.getCodeCacheDir(), dst=new File(root,"n7v5-nezha-312-241-frame-f258c11f33a3");
        File tmp=null;
        try {
            if(!dst.isDirectory()){
                tmp=java.nio.file.Files.createTempDirectory(root.toPath(),"n7-htp-").toFile();
                for(String[] item:NEZHA_FILES){
                    try(java.io.InputStream in=context.getAssets().open("n7-nezha/"+item[0])){
                        java.nio.file.Files.copy(in,new File(tmp,item[0]).toPath());
                    }
                }
            }
            File files=tmp==null?dst:tmp;
            MessageDigest hash=MessageDigest.getInstance("SHA-256");
            byte[] block=new byte[128*1024];
            for(String[] item:NEZHA_FILES) {
                try(FileInputStream in=new FileInputStream(new File(files,item[0]))){
                    int n;
                    while((n=in.read(block))>0)hash.update(block,0,n);
                }
                if(!new java.math.BigInteger(1,hash.digest()).equals(new java.math.BigInteger(item[1],16)))
                    throw new java.io.IOException("QNN context checksum mismatch");
            }
            if(tmp!=null && !tmp.renameTo(dst))throw new java.io.IOException("Cannot publish QNN context");
            tmp=null;
            return dst;
        } catch(Exception e) {
            rejectSeed=true;
            Log.w(TAG,"QNN precompiled cache unavailable, building on device",e);
            return null;
        } finally {
            if(tmp!=null) {
                for(String[] item:NEZHA_FILES)new File(tmp,item[0]).delete();
                tmp.delete();
            }
        }
    }

    private static final class Session {
        private final Backend backend;
        private final int index;
        private final QnnDelegate delegate;
        private final Interpreter interpreter;
        private final N7LiteRt accelerator;
        private final N7Worker isolated;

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
            MappedByteBuffer model;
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
            File cache = cacheDir(context,name);
            File seed=null;
            if (cache.isDirectory() || cache.mkdirs()) {
                MessageDigest digest = MessageDigest.getInstance("SHA-256");
                digest.update(((ByteBuffer) model).duplicate());
                StringBuilder token = new StringBuilder("n7-" + name + "-");
                for (byte b : digest.digest()) {
                    token.append(Character.forDigit((b >> 4) & 15, 16));
                    token.append(Character.forDigit(b & 15, 16));
                }
                seed=bundled(context,token.toString());
                options.setCacheDir((seed==null?cache:seed).getPath());
                options.setModelToken(token.toString());
            }
            QnnDelegate candidate=null;
            Interpreter ready;
            for(;;){
                try {
                    candidate=new QnnDelegate(options);
                    ready=new Interpreter(model,new Interpreter.Options().setUseXNNPACK(false).addDelegate(candidate));
                    break;
                } catch(RuntimeException | LinkageError | OutOfMemoryError failure) {
                    if(candidate!=null)candidate.close();
                    if(seed==null || failure instanceof OutOfMemoryError)throw failure;
                    Log.w(TAG,"Retrying QNN with on-device cache",failure);
                    candidate=null;
                    seed=null;
                    rejectSeed=true;
                    options.setCacheDir(cache.getPath());
                    ((ByteBuffer)model).rewind();
                }
            }
            delegate=candidate;
            interpreter=ready;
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
