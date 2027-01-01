// Compile-only signatures for references from Java into app/smali.
// These declarations are excluded before D8. No implementation is packaged from app/abi.
package com.prismraw.camera;

import android.app.*;
import android.content.Context;
import android.graphics.Bitmap;
import android.hardware.camera2.*;
import android.net.Uri;
import android.view.View;
import java.io.*;
import java.nio.ByteBuffer;
import org.json.JSONObject;

class MainActivity extends Activity {
    PowerPanel power;
    CameraEngine engine;
    CameraEngine.Lens lens;
    CameraCatalog.Output sensorOutput;
    int selectedIndex, captureMode, focusTapVersion;
    boolean cameraReady, manualFocus, resumed;
    int exposureLocks,currentIso;
    long currentTime;
    String cameraUnavailableMessage, parameter;
    android.widget.Button isoButton,timeButton,autoButton,evButton,focusButton,shutter,n7Bar;
    boolean n7Installed;
    native boolean burstArmed();
    native boolean burstBusy();
    native void cancelBurst();
    int evIndex;
    android.widget.SeekBar slider;
    android.widget.FrameLayout finder;
    GridViewfinder grid;
    static class GridViewfinder extends View {
        GridViewfinder() { super(null); }
        android.graphics.RectF imageBounds;
        int mode;
        boolean shown;
        native void showFocus(float x,float y,int color,long delay);
        native void clearFocusMark();
    }
    native CaptureStyles.Shot flashStyle();
    native void flashRefresh();
    int requestedIso;
    long requestedTime;
    native void powerStart();
    native void singleMode();
    native void rebuildLenses();
    native java.util.List<CameraCatalog.Output> powerOutputs(CameraEngine.Lens lens);
    native int powerFrames(int mode);
    native int powerShotMode();
    native String powerPreferred(CameraEngine.Lens lens);
    public native void state(String value,boolean ready);
}
class NdkCaptureSession {
    static class Frame {
        long timestamp,exposureNs;
        int iso,whiteLevel;
        float[] blackLevels;
        int[] neutral;
    }
}
class NdkBayerDng {
    static native byte[] header(CameraEngine.Lens lens,NdkCaptureSession.Frame frame,int w,int h,
                                int white,int orientation,java.util.Date time) throws IOException;
}
class CameraNdkCatalog { static class Entry {} }
class DualGainProfile {}
class CameraProfile { DualGainProfile dualGain; }
class CaptureStyles {
    static class Shot { int style,stock; ColorCalibration calibration; boolean skipFilter; double jpegBoostEv; }
    static native String instantPreset(int style);
}
class CameraCatalog {
    static class Output {
        String id, rawId;
        CameraProfile profile;
        VendorDcg dcg;
    }
    static class Stream {
        android.util.Size raw,preview;
        int format;
        boolean maximumResolution,remosaic;
        native boolean highResolution();
        native boolean rawViewfinder();
        native String exactId();
        native String outputId();
    }
    static native java.util.List<Output> outputs(CameraEngine.Lens lens);
    static native int initialCamera(java.util.List<CameraEngine.Lens> lenses);
    static native boolean supportsNight(CameraEngine.Lens lens,Stream s);
    static native boolean supportsSessionStream(CameraEngine.Lens lens,Stream s,Output output,boolean burst);
    static native String n7StreamProblem(CameraEngine.Lens lens,Stream s,android.util.Size raw);
}
class CameraEngine {
    static class Lens {
        String id,openId;
        float equivalent;
        int displayFocalLengthMm,groupFocalLengthMm;
        boolean listedOwner,requiresJavaBackend,frontFacing;
        CameraNdkCatalog.Entry nativeOwner,nativeSensor;
        CameraCharacteristics characteristics,ownerCharacteristics;
        java.util.List<CameraCatalog.Stream> streams;
        native <T> T sensor(CameraCharacteristics.Key<T> key);
        native String label();
        native String routeId();
        native int[] staticBlackLevels();
        native boolean javaAvailable();
        native boolean manual();
        native long autoShutterLimitNs();
        native long maxShutter();
    }
    static class FocusHold {}
    CameraPower power;
    Context context;
    java.util.ArrayList<Lens> lenses;
    Lens lens;
    CameraCatalog.Stream activeStream;
    CameraCatalog.Output output;
    CameraCaptureSession session;
    CameraCaptureSession.CaptureCallback previewCallback;
    CaptureRequest.Builder repeating;
    android.os.Handler main,worker;
    android.graphics.Rect focusCrop;
    FocusHold focusHold;
    Runnable shotAfterFocus,captureTimeout;
    boolean ready,manual,safeModeLensEnumeration;
    volatile boolean busy,n7CapturePending,burstWriting,jpegMode,night602;
    volatile int requestedOpen;
    volatile String n7StreamProblem;
    int generation,currentOpen,iso,ev,exposureLocks;
    long exposure,captureSequence,latestCaptureTimestamp;
    android.media.ImageReader reader,discardedYuv;
    boolean burstOutput,instantStyle;
    native void ringRead(int generation,android.media.ImageReader source);
    android.media.Image pendingImage;
    CaptureResult pendingResult;
    CaptureStyles.Shot captureStyle;
    N7CaptureDiagnostics n7Diagnostics;
    java.util.concurrent.ExecutorService burstWriter;
    native void setFocus(boolean manual,float distance);
    native void focusAt(Lens lens,float x,float y,float aspect,java.util.function.Consumer<Boolean> listener);
    native void powerPreview() throws CameraAccessException;
    android.view.Surface previewSurface;
    native void flashFocus(Runnable task);
    native void setEv(int index);
    native void manualExposure(int locks,int iso,long time);
    native void powerUpdate();
    native void powerFail(String reason);
    native void powerFailN7(String reason);
    native void powerStatus(String text,boolean ready);
    native AutoExposure powerExposure(int count);
    native CaptureRequest.Builder powerRequest(int template) throws CameraAccessException;
    native void powerApply(CaptureRequest.Builder b);
    native CaptureResult powerPhysical(TotalCaptureResult result);
    native void powerWrite();
    native void powerClear();
    native void resolveBurst(boolean cancel);
    native void singleMetadata(JSONObject data,String preset) throws org.json.JSONException;
    native void ndkMetadata(JSONObject data) throws org.json.JSONException;
    native void deliverRaw(RawStore.Saved saved,CaptureStyles.Shot style,String preset,double ev);
    native int powerOrientation();
    native void powerBurst(long timestamp,boolean tca,boolean artifact,int count,double scale);
}
class WorkspaceActivity extends Activity {
    native void showPage(String next, boolean rootNavigation);
}
class SupportPanel {
    Activity owner;
    Dialog dialog;
    boolean closing;
    SupportPanel(Activity a, Runnable after) {}
    static native void content(Activity a, View page, boolean dark);
    native void show();
    native void update(String title, String url);
}
class RawStore {
    static class Saved {
        JSONObject metadata; android.net.Uri uri; String name;
        Saved(Uri uri,String name,JSONObject metadata) {}
    }
    static native void addNdkRawFrameMetadata(JSONObject data,NdkCaptureSession.Frame frame) throws org.json.JSONException;
    static native boolean emptyRawTail(ByteBuffer data,int row,int stride,int height);
    static native Saved write(Context c,android.media.Image image,CameraCharacteristics sensor,
            CaptureResult result,int orientation,boolean ordinary,boolean high) throws Exception;
    static native void writeBurstFrame(JsrSfBurst burst, int index, OutputStream out) throws IOException;
    static native Saved publishFiles(Context ctx, File[] files, String[] names, JSONObject metadata) throws Exception;
    static native void audit(Context ctx, String name, JSONObject data);
    static native ByteBuffer unpackPacked(ByteBuffer src, int width, int height, int stride, int bits) throws IOException;
}
class JsrSfBurst {
    NanoArchive nanoArchive;
    static final int SUPER_NIGHT_FRAME_COUNT = 100;
    static class Frame { int width, height, format; }
    CameraCharacteristics characteristics;
    int hdrBase;
    Frame[] frames;
    CaptureResult[] results;
    boolean artifact;
    int orientation;
    float n7PreviewExposureScale;
    Double n7AutoEv;
    native JsrSfBurst select(int[] indices);
    native void close();
}
class JsrSfProcessor {
    static native ProcessBuilder engine(Context ctx, File job, String script, File log) throws Exception;
    static native void deleteJob(File job);
    static native void renderPreviews(File job, File request, boolean dual, Process engine, long deadline) throws Exception;
}
class RawRenderPipeline implements RenderPipeline {
    interface Prepared { void ready(Bitmap camera, JSONObject metadata, FilmEngine film); void failed(String reason); }
    RawRenderPipeline(Context c) {}
    native void deliverJpeg(Callback callback, Uri output, Throwable failure);
    native int exportProgress();
    native void prepareGpu(Uri source, int method, Prepared callback);
    native void cancelPreview();
    public native boolean isAvailable();
    public native void renderPreview(Uri source, EditRecipe recipe, Callback callback);
    public native void exportJpeg(Uri source, EditRecipe recipe, Callback callback);
}

class ColorActivity extends android.app.Activity {
    org.json.JSONObject grade;
    android.widget.LinearLayout panel;
    boolean exporting,opened;
    android.widget.TextView export,exportHint;
    void say(String value){}
    String number(String key,int x){return "";}
    int dp(int x){return x;}
    void preview(boolean exact){}
}
class JtlWorker {
    static native boolean isJpeg(String mime,String name);
    static native void prepare(Context context);
    static native File install(Context context) throws Exception;
    android.content.Context app;
    volatile boolean closed;
    volatile java.io.File job;
    volatile Process process;
    java.io.BufferedWriter writer;
    boolean ready,busy;
    org.json.JSONObject waiting;
    String inFlight;
    JtlSession commands;
    static org.json.JSONObject json(Object... args){return null;}
    void emit(org.json.JSONObject e,android.graphics.Bitmap b,android.graphics.Bitmap c){}
    android.graphics.Bitmap decode(org.json.JSONObject e,String key) throws IOException {return null;}
    android.net.Uri publish(org.json.JSONObject e) throws Exception {return null;}
    void advance() throws IOException {}
}

class FilterLibraryActivity extends Activity {}
class N7Job {
    static native java.nio.ByteBuffer unpackFrame(JsrSfBurst.Frame frame) throws IOException;
    interface Progress { void update(int done, int total); }
}
class NanoArchive {
    native void initial(float[] noise);
    native void processed(JSONObject metrics);
    native void collect(File job, float[] profile, JSONObject measurements);
    native File input(int index, File target, boolean first) throws IOException;
}

class JCamSeed {
    static native File select(Context context, String token);
    static native void rejectNight();
}
