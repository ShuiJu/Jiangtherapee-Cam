package com.prismraw.camera;

import android.app.ActivityManager;
import android.app.ApplicationExitInfo;
import android.content.ContentValues;
import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.os.ParcelFileDescriptor;
import android.os.SystemClock;
import android.provider.MediaStore;
import android.util.Log;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.File;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Date;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.atomic.AtomicBoolean;

final class N7CaptureDiagnostics {
    private static final String TAG = "JCamN7";
    private static final String FOLDER = Environment.DIRECTORY_DOWNLOADS + "/JCam/N7";
    private static final String PENDING = "n7-pending-diagnostics";
    private static final AtomicBoolean RECOVERY_STARTED = new AtomicBoolean();
    private final Context context;
    private final String name;
    private final Uri report;
    final ProcessingPolicy policy;
    final boolean largeDngFirst;
    volatile boolean boundedPreviewRequired;
    volatile CaptureBudget.Estimate rawGrant;
    volatile boolean compact;
    NightMemoryPlan.Mode nightBuffers;
    boolean previewEncoded;
    private final long started = SystemClock.elapsedRealtime();
    ProcessingModel.Job task;
    private CameraEngine owner;
    FusionJpeg look;
    private ColorCalibration calibration;
    void calibrate(android.graphics.Bitmap bitmap) { CaptureColor.apply(calibration,bitmap); }
    private BurstArm arm;
    boolean preCancelled;

    void track(CameraEngine engine) {
        owner=engine;
        calibration=CaptureColor.active(engine);
        look=new FusionJpeg(context,calibration);
        arm=engine.power.burstArm;
        task=Processing.begin(context,engine.night602 ? ProcessingModel.Kind.NIGHT :
                ProcessingModel.Kind.NANO,ProcessingModel.Stage.PROBE,policy);
    }

    void queued() {
        if (owner.power.burstArm==arm) owner.power.burstArm=null;
        owner=null;
        task.processing(null);
        task.stage(ProcessingModel.Stage.QUEUE);
    }

    void received(int done,int total) {
        if (arm!=null) arm.received(done,SystemClock.elapsedRealtime());
        if (done==total) CameraPower.trimBurstReader(owner);
        task.count(ProcessingModel.Stage.CAPTURE,done,total);
    }

    N7Job.Progress monitor(N7Job.Progress downstream) throws InterruptedException {
        task.processing(Thread.currentThread());
        if (task.stopping()) throw new InterruptedException("处理已取消");
        task.protectRaw();
        return (done,total)->{
            task.progress(done,total);
            downstream.update(done,total);
        };
    }

    void folder(File dir) {
        RecoveryFiles.active.add(dir.getName());
        task.location(dir.getName());
        // Snapshot the experimental Nano policy before the matcher starts.
        try {
            if (task.kind==ProcessingModel.Kind.NANO && context.getSharedPreferences("preferences", Context.MODE_PRIVATE)
                    .getBoolean(MotionWeightingStatus.PREF_ENABLED,false)) {
                new File(dir,"n7-motion-v1.on").createNewFile();
            }
        } catch (IOException | RuntimeException error) {
            Log.w(TAG,"Nano motion weighting unavailable",error);
        }
    }

    void publishing(String message) throws InterruptedException {
        if (!task.commit(ProcessingModel.Stage.PUBLISH)) throw new InterruptedException("已取消保存");
        stage(message);
    }

    private void observe(String line) {
        ProcessingModel.Stage stage=ProcessingModel.diagnostic(line);
        if (stage!=null) task.stage(stage);
        if (task!=null && task.kind==ProcessingModel.Kind.NANO) {
            String summary=MotionWeightingStatus.parseAlignmentLine(line);
            if (summary!=null) {
                try {
                    context.getSharedPreferences("preferences", Context.MODE_PRIVATE)
                            .edit().putString(MotionWeightingStatus.PREF_LAST_SUMMARY, summary).apply();
                } catch (RuntimeException error) {
                    Log.w(TAG,"Cannot store Nano motion weighting status",error);
                }
            }
        }
        if (stage==ProcessingModel.Stage.CAPTURE && owner!=null) {
            CameraEngine camera=owner;
            task.allow(()->camera.worker.post(()->{
                if (camera.n7Diagnostics==this && camera.n7CapturePending && camera.busy)
                    camera.powerFail("已取消连拍");
            }));
        }
    }

    // Called after the legacy STAGES loop in both jobs, before diagnostics, archive and audit.
    void appendRaster(JSONObject metrics, double[] values) throws JSONException {
        metrics.put(ProcessingPolicy.KEY,policy.name());
        // A native allocation retry may use less than the grant.
        CaptureBudget.Estimate grant=rawGrant;
        if (grant!=null) metrics.put("rawGrantInput",grant.input.name()).put("rawGrantBytes",grant.rawBytes);
        if (nightBuffers!=null) metrics.put("nightBuffers",nightBuffers.name());
        if (previewEncoded) metrics.put("previewJpegQuality",policy.previewQuality);
        CaptureProvenance.Raster r = CaptureProvenance.Raster.read(values);
        if (r != null) metrics.put("dngNegativeSamples", r.negative).put("dngHighlightSamples", r.highlight)
                .put("dngNegativeLoss", r.negativeLoss).put("dngHighlightLoss", r.highlightLoss);
    }

    private N7CaptureDiagnostics(Context context, String name, Uri report) {
        this.context = context;
        policy=Processing.policy(context);
        largeDngFirst=DngFirst.enabled(context);
        this.name = name;
        this.report = report;
    }

    static N7CaptureDiagnostics start(Context source, int count, boolean deghost, String lens) {
        Context context = source.getApplicationContext();
        String stamp = new SimpleDateFormat("yyyyMMdd_HHmmss_SSS", Locale.US).format(new Date());
        String name = "JCam_N7V5_" + stamp;
        try {
            Uri report = create(context, name + "_diagnostics.txt", "text/plain", false);
            long now = System.currentTimeMillis();
            context.getSharedPreferences(PENDING, Context.MODE_PRIVATE).edit()
                .putString(report.toString(), android.os.Process.myPid() + "," + now).commit();
            N7CaptureDiagnostics result = new N7CaptureDiagnostics(context, name, report);
            result.stage("开始拍摄  requested=" + count + "  deghost=" + deghost + "  camera=" + lens
                + "  " + ProcessingPolicy.KEY + "=" + result.policy.name()
                + "\n设备 " + Build.MANUFACTURER + " " + Build.MODEL + "  Android " + Build.VERSION.RELEASE
                + "  " + Build.DISPLAY + "  PID " + android.os.Process.myPid()
                + "\n阅读报告时，从最后一条阶段记录和 Android 退出原因开始。"
                + "\n连拍阶段关注 RAW 是否缺失，配准阶段关注接受的帧，重建阶段关注后端、块号和内存，导出阶段关注编码或存储错误。");
            return result;
        } catch (Exception error) {
            Log.w(TAG, "Cannot open N7 diagnosis", error);
            return new N7CaptureDiagnostics(context, name, null);
        }
    }

    String photoName(int width, int height) { return name + "_" + width + "x" + height; }
    Context application() { return context; }
    boolean enabled() { return report != null; }

    void stage(String message) {
        if (task!=null) observe(message);
        if (report == null) return;
        try {
            append(context, report, "[" + (SystemClock.elapsedRealtime() - started) + " ms] " + message + "\n");
        } catch (Exception error) {
            Log.w(TAG, "Cannot append N7 diagnosis", error);
        }
    }

    void finish(String message, Throwable error) {
        finish(message,error,null);
    }

    void finish(String message, Throwable error,Uri saved) {
        if (arm!=null) {
            synchronized (arm) {
                preCancelled=arm.state()==BurstArm.State.CANCELLED;
                Log.i(TAG,"burst "+name+" "+arm.finish(saved==null ? 0 : SystemClock.elapsedRealtime()));
            }
            if (owner!=null && owner.power.burstArm==arm) owner.power.burstArm=null;
        }
        if (task!=null) {
            ProcessingModel.State result=ProcessingModel.State.FAILED;
            if (saved!=null) result=ProcessingModel.State.DONE;
            else if (preCancelled || task.stopping()) result=ProcessingModel.State.CANCELLED;
            else if (task.snapshot().stage==ProcessingModel.Stage.PUBLISH) result=ProcessingModel.State.UNCERTAIN;
            task.finish(result,result==ProcessingModel.State.CANCELLED ? "处理已取消" :
                    Processing.reason(error,Processing.clean(message)));
            owner=null;
        }
        if (report == null) return;
        if (preCancelled) {
            try { context.getContentResolver().delete(report,null,null); }
            catch (RuntimeException ex) { Log.w(TAG,"Cannot retire cancelled burst report",ex); }
        } else stage(message + (error == null ? "" : "\n" + Log.getStackTraceString(error)));
        context.getSharedPreferences(PENDING, Context.MODE_PRIVATE).edit().remove(report.toString()).apply();
    }

    static void recoverInterrupted(Context source) {
        if (!RECOVERY_STARTED.compareAndSet(false, true)) return;
        Context context = source.getApplicationContext();
        SharedPreferences pending = context.getSharedPreferences(PENDING, Context.MODE_PRIVATE);
        Map<String, ?> entries = pending.getAll();
        if (entries.isEmpty()) return;
        new Thread(() -> {
            for (Map.Entry<String, ?> entry : entries.entrySet()) {
                try {
                    String[] identity = entry.getValue().toString().split(",");
                    int pid = Integer.parseInt(identity[0]);
                    long since = Long.parseLong(identity[1]);
                    if (pid == android.os.Process.myPid()) continue;
                    String detail = "Android 未提供可匹配的退出记录。";
                    if (Build.VERSION.SDK_INT >= 30) {
                        ActivityManager manager = context.getSystemService(ActivityManager.class);
                        for (ApplicationExitInfo info : manager.getHistoricalProcessExitReasons(context.getPackageName(), pid, 8)) {
                            if (info.getTimestamp() < since) continue;
                            detail = info.toString();
                            break;
                        }
                    }
                    append(context, Uri.parse(entry.getKey()),
                        "\n任务中断。上方日志止于上次进程退出前最后一个已写入的阶段。\n" + detail + "\n");
                } catch (Exception error) {
                    Log.w(TAG, "Cannot recover interrupted N7 diagnosis", error);
                }
                pending.edit().remove(entry.getKey()).apply();
            }
        }, "n7-diagnostic-recovery").start();
    }

    void publishHeatmap(File file, int flip, String photoName) {
        if (!enabled()) return;
        Uri uri = null;
        boolean published = false;
        try {
            ByteBuffer input = ByteBuffer.wrap(Files.readAllBytes(file.toPath())).order(ByteOrder.LITTLE_ENDIAN);
            int width = input.getInt(), height = input.getInt(), frames = input.getInt();
            if (width < 1 || height < 1 || frames < 0 || frames >= JsrSfBurst.SUPER_NIGHT_FRAME_COUNT
                    || 4L * width * height != input.remaining()) {
                throw new IOException("无效的 JSR-Nano 热力图");
            }
            int cells = width * height;
            int[] rejected = new int[cells], single = new int[cells];
            int[] histogram = new int[frames + 1];
            int singleCells = 0, fullCells = 0;
            for (int i = 0; i < cells; i++) {
                int value = input.getInt();
                int count = value & 255, weight = (value >>> 8) & 255;
                histogram[count]++;
                if (weight > 0) singleCells++;
                if (weight == 255) fullCells++;
                rejected[i] = color(count / (float) Math.max(1, frames));
                single[i] = color(weight / 255f);
            }
            Bitmap heatmap = render(width, height, frames, flip, rejected, single);
            try {
                uri = create(context, photoName + "_drop-map.png", "image/png", true);
                try (OutputStream output = context.getContentResolver().openOutputStream(uri)) {
                    if (output == null || !heatmap.compress(Bitmap.CompressFormat.PNG, 100, output))
                        throw new IOException("无法写入 JSR-Nano 热力图");
                }
                ContentValues values = new ContentValues();
                values.put(MediaStore.Downloads.IS_PENDING, 0);
                if (context.getContentResolver().update(uri, values, null, null) != 1)
                    throw new IOException("无法发布 JSR-Nano 热力图");
                published = true;
            } finally {
                heatmap.recycle();
            }
            stage("热力图 " + photoName + "_drop-map.png  网格 " + width + "×" + height
                + "\n每格取样于 RAW 8×8 区域中央。左图统计最终信心≤0.01 的支援帧，含配准未接受的帧。"
                + "右图显示去鬼影单帧混合权重。采集缺失和清晰度筛掉的帧单独记录。"
                + "\n按拒绝帧数从 0 到 " + frames + " 的网格直方图 " + Arrays.toString(histogram)
                + String.format(Locale.US, "\n单帧参与 %.2f%%，近全单帧 %.2f%%",
                    100.0 * singleCells / cells, 100.0 * fullCells / cells));
        } catch (Exception | OutOfMemoryError error) {
            stage("热力图保存失败\n" + Log.getStackTraceString(error));
        } finally {
            if (!published && uri != null) {
                try { context.getContentResolver().delete(uri, null, null); }
                catch (Exception error) { Log.w(TAG, "Cannot clean up N7 map", error); }
            }
        }
    }

    private static Bitmap render(int width, int height, int frames, int flip, int[] rejected, int[] single) {
        int degrees = flip == 6 ? 90 : flip == 5 ? -90 : flip == 3 ? 180 : 0;
        boolean rotated = degrees == 90 || degrees == -90;
        int uprightWidth = rotated ? height : width, uprightHeight = rotated ? width : height;
        int panelW = Math.max(1, Math.round(480f * uprightWidth / Math.max(uprightWidth, uprightHeight)));
        int panelH = Math.max(1, Math.round(480f * uprightHeight / Math.max(uprightWidth, uprightHeight)));
        int panelSpace = Math.max(236, panelW);
        Bitmap result = Bitmap.createBitmap(3 * 16 + 2 * panelSpace, panelH + 108, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(result);
        canvas.drawColor(0xff15191c);
        Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
        paint.setTypeface(Typeface.create("sans-serif", Typeface.NORMAL));
        paint.setColor(Color.WHITE);
        paint.setTextSize(22);
        canvas.drawText("支援帧拒绝数", 16, 30, paint);
        canvas.drawText("单帧混合权重", 32 + panelSpace, 30, paint);
        drawPanel(canvas, width, height, panelW, panelH, degrees, rejected, 16);
        drawPanel(canvas, width, height, panelW, panelH, degrees, single, 32 + panelSpace);
        int rampWidth = result.getWidth() - 32;
        for (int i = 0; i < rampWidth; i++) {
            paint.setColor(color(i / (float) (rampWidth - 1)));
            canvas.drawRect(16 + i, panelH + 52, 17 + i, panelH + 65, paint);
        }
        paint.setColor(Color.WHITE);
        paint.setTextSize(17);
        canvas.drawText("左图 0～" + frames + " 帧      右图 0～100%", 16, panelH + 92, paint);
        return result;
    }

    private static void drawPanel(Canvas canvas, int width, int height, int panelW, int panelH,
                                  int degrees, int[] colors, int x) {
        Bitmap source = Bitmap.createBitmap(colors, width, height, Bitmap.Config.ARGB_8888);
        Bitmap upright = source;
        try {
            if (degrees != 0) {
                Matrix transform = new Matrix();
                transform.setRotate(degrees);
                upright = Bitmap.createBitmap(source, 0, 0, width, height, transform, false);
            }
            canvas.drawBitmap(upright, null, new android.graphics.Rect(x, 42, x + panelW, 42 + panelH), null);
        } finally {
            if (upright != source) upright.recycle();
            source.recycle();
        }
    }

    private static int color(float fraction) {
        int r = Math.round(24 + 231 * Math.min(1, 1.45f * fraction));
        int g = Math.round(39 + 168 * fraction);
        int b = Math.round(68 - 25 * fraction);
        return Color.rgb(r, g, b);
    }

    private static Uri create(Context context, String name, String mime, boolean pending) throws IOException {
        ContentValues values = new ContentValues();
        values.put(MediaStore.Downloads.DISPLAY_NAME, name);
        values.put(MediaStore.Downloads.RELATIVE_PATH, FOLDER);
        values.put(MediaStore.Downloads.MIME_TYPE, mime);
        values.put(MediaStore.Downloads.IS_PENDING, pending ? 1 : 0);
        Uri uri = context.getContentResolver().insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values);
        if (uri == null) throw new IOException("无法创建 " + name);
        return uri;
    }

    private static void append(Context context, Uri uri, String text) throws IOException {
        ParcelFileDescriptor file = context.getContentResolver().openFileDescriptor(uri, "wa");
        if (file == null) throw new IOException("无法写入 JSR-Nano 诊断报告");
        try (ParcelFileDescriptor.AutoCloseOutputStream out = new ParcelFileDescriptor.AutoCloseOutputStream(file)) {
            out.write(text.getBytes(StandardCharsets.UTF_8));
            out.getFD().sync();
        }
    }
}
