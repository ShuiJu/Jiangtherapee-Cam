.class final Lcom/prismraw/camera/CameraEngine;
.super Ljava/lang/Object;
.source "CameraEngine.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;,
        Lcom/prismraw/camera/CameraEngine$Listener;,
        Lcom/prismraw/camera/CameraEngine$FocusHold;,
        Lcom/prismraw/camera/CameraEngine$TapFocus;,
        Lcom/prismraw/camera/CameraEngine$Lens;
    }
.end annotation


# static fields
.field final power:Lcom/prismraw/camera/CameraPower;

.field private static final AVAILABILITY_TIMEOUT_MS:J = 0x2710L

.field private static final LOGICAL_ONLY_CAMERAS:Ljava/lang/String; = "logical_only_cameras"

.field private static final LOGICAL_PREVIEW_TIMEOUT_MS:J = 0x5dcL

.field private static final MAX_MANUAL_SHUTTER_NS:J = 0x3b9aca0L

.field private static final MAX_OPEN_RETRIES:I = 0x3

.field private static final OPEN_RETRY_DELAY_MS:J = 0x1f4L

.field private static final OPEN_TIMEOUT_MS:J = 0xfa0L

.field private static final SESSION_TIMEOUT_MS:J = 0xfa0L


# instance fields
.field activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

.field private activeTexture:Landroid/graphics/SurfaceTexture;

.field private final attemptedRoutes:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;"
        }
    .end annotation
.end field

.field private awbLock:Z

.field private burstOutput:Z

.field final burstWriter:Ljava/util/concurrent/ExecutorService;

.field volatile burstWriting:Z

.field volatile busy:Z

.field private final cameraPreferences:Landroid/content/SharedPreferences;

.field captureSequence:J

.field captureStyle:Lcom/prismraw/camera/CaptureStyles$Shot;

.field final captureTimeout:Ljava/lang/Runnable;

.field final context:Landroid/content/Context;

.field currentOpen:I

.field private device:Landroid/hardware/camera2/CameraDevice;

.field volatile deviceDegrees:I

.field discardedYuv:Landroid/media/ImageReader;

.field ev:I

.field exposureLocks:I

.field exposure:J

.field private fixedWhite:Lcom/prismraw/camera/InstantWhiteBalance;

.field focusCrop:Landroid/graphics/Rect;

.field focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

.field private final focusSettleTimeout:Ljava/lang/Runnable;

.field private final focusTimeout:Ljava/lang/Runnable;

.field generation:I

.field volatile instant5000K:Z

.field private instantStyle:Z

.field iso:I

.field volatile jpegMode:Z

.field private final jsrSfMeteringTimeout:Ljava/lang/Runnable;

.field private lastExposureAudit:J

.field private lastRawPreviewAt:J

.field private lastUi:J

.field latestCaptureTimestamp:J

.field lens:Lcom/prismraw/camera/CameraEngine$Lens;

.field lensDiagnostics:Ljava/lang/String;

.field final lenses:Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayList<",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;"
        }
    .end annotation
.end field

.field private final listener:Lcom/prismraw/camera/CameraEngine$Listener;

.field private final logicalOnlyCameras:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private logicalOutputs:Z

.field private lowGainReader:Landroid/media/ImageReader;

.field final main:Landroid/os/Handler;

.field private final manager:Landroid/hardware/camera2/CameraManager;

.field manual:Z

.field private metered:Z

.field private minBurstFrameDuration:J

.field volatile n7CapturePending:Z

.field n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

.field private n7MeterTimeout:Ljava/lang/Runnable;

.field volatile n7StreamProblem:Ljava/lang/String;

.field private ndkNewestFrameTimestamp:J

.field private ndkPreviewBlack:[F

.field private ndkPreviewGains:[F

.field private ndkPreviewRevision:J

.field private ndkPreviewTimestamp:J

.field private ndkPreviewWhite:I

.field private ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

.field private ndkShutterTimestamp:J

.field volatile night602:Z

.field volatile nightAvailable:Z

.field private observedExposure:J

.field private observedFlickerHz:I

.field private observedFocus:F

.field private observedIso:I

.field private openRetries:I

.field private openRetry:Ljava/lang/Runnable;

.field private openTimeout:Ljava/lang/Runnable;

.field output:Lcom/prismraw/camera/CameraCatalog$Output;

.field pendingImage:Landroid/media/Image;

.field private pendingJsrSfArtifact:Z

.field private pendingJsrSfCount:I

.field private pendingJsrSfShutterAt:J

.field private pendingJsrSfTca:Z

.field private pendingLowGain:Landroid/media/Image;

.field private pendingNdkResult:Lcom/prismraw/camera/NdkCaptureSession$Frame;

.field pendingResult:Landroid/hardware/camera2/CaptureResult;

.field private physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

.field final previewCallback:Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;

.field private final previewMeter:Ljava/util/concurrent/ExecutorService;

.field private final previewReadback:Ljava/util/concurrent/atomic/AtomicBoolean;

.field previewSurface:Landroid/view/Surface;

.field private publishingBurst:Z

.field private rawPreviewImage:Landroid/media/Image;

.field private final rawPreviewPosted:Ljava/util/concurrent/atomic/AtomicBoolean;

.field private rawPreviewResult:Landroid/hardware/camera2/CaptureResult;

.field private rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

.field reader:Landroid/media/ImageReader;

.field ready:Z

.field private final refusedPhysicalStreams:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Lcom/prismraw/camera/CameraCatalog$Stream;",
            ">;"
        }
    .end annotation
.end field

.field private remosaicInputResult:Landroid/hardware/camera2/TotalCaptureResult;

.field private remosaicSubmitted:Z

.field private remosaicTimestamp:Ljava/lang/Long;

.field private remosaicWriter:Landroid/media/ImageWriter;

.field repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

.field private repeatingUsedInstant5000K:Z

.field volatile requestedOpen:I

.field private retryAvailability:Landroid/hardware/camera2/CameraManager$AvailabilityCallback;

.field final safeModeLensEnumeration:Z

.field session:Landroid/hardware/camera2/CameraCaptureSession;

.field private sessionStreams:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Stream;",
            ">;"
        }
    .end annotation
.end field

.field private sfBurst:Lcom/prismraw/camera/JsrSfBurst;

.field shotAfterFocus:Ljava/lang/Runnable;

.field private tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

.field private final thread:Landroid/os/HandlerThread;

.field volatile vivoHdrAvailable:Z

.field private vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

.field private vivoHdrCalibration:Lcom/prismraw/camera/VivoHdrTuning;

.field private vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

.field final worker:Landroid/os/Handler;


# direct methods
.method public static synthetic $r8$lambda$KMMULGvGmUXYrFaJoZeObExJvgs(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->focusDidNotSettle()V

    return-void
.end method

.method public static synthetic $r8$lambda$aboxjZKosffzStsi80QXgSDR3Kg(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->closeWorker()V

    return-void
.end method

.method constructor <init>(Landroid/content/Context;Lcom/prismraw/camera/CameraEngine$Listener;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 217
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Lcom/prismraw/camera/CameraPower;
    invoke-direct {v0, p0}, Lcom/prismraw/camera/CameraPower;-><init>(Lcom/prismraw/camera/CameraEngine;)V
    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->power:Lcom/prismraw/camera/CameraPower;

    .line 149
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    .line 151
    new-instance v0, Landroid/os/HandlerThread;

    const-string v1, "Prism-Camera"

    invoke-direct {v0, v1}, Landroid/os/HandlerThread;-><init>(Ljava/lang/String;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->thread:Landroid/os/HandlerThread;

    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    .line 152
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->burstWriter:Ljava/util/concurrent/ExecutorService;

    .line 153
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->previewMeter:Ljava/util/concurrent/ExecutorService;

    .line 154
    new-instance v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->previewReadback:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 167
    new-instance v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewPosted:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 174
    sget-object v0, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    .line 177
    new-instance v0, Ljava/util/HashSet;

    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->attemptedRoutes:Ljava/util/Set;

    .line 178
    new-instance v0, Ljava/util/HashSet;

    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->refusedPhysicalStreams:Ljava/util/Set;

    .line 190
    const-string v0, "\u76f8\u673a\u8fd8\u672a\u5efa\u7acb RAW \u4f1a\u8bdd\u3002"

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->n7StreamProblem:Ljava/lang/String;

    .line 196
    const/16 v0, 0x64

    iput v0, p0, Lcom/prismraw/camera/CameraEngine;->iso:I

    const/4 v1, 0x0

    iput v1, p0, Lcom/prismraw/camera/CameraEngine;->ev:I

    const-wide/32 v2, 0x989680

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->exposure:J

    .line 197
    iput v0, p0, Lcom/prismraw/camera/CameraEngine;->observedIso:I

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    .line 203
    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda2;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda2;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusTimeout:Ljava/lang/Runnable;

    .line 204
    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda3;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda3;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusSettleTimeout:Ljava/lang/Runnable;

    .line 205
    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda4;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda4;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    .line 211
    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda5;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda5;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->jsrSfMeteringTimeout:Ljava/lang/Runnable;

    .line 1009
    new-instance v0, Lcom/prismraw/camera/CameraEngine$5;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/CameraEngine$5;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->previewCallback:Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;

    .line 218
    invoke-virtual {p1}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    const-string p2, "camera"

    invoke-virtual {p1, p2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/hardware/camera2/CameraManager;

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->manager:Landroid/hardware/camera2/CameraManager;

    .line 219
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    const-string p2, "preferences"

    invoke-virtual {p1, p2, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p1

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->cameraPreferences:Landroid/content/SharedPreferences;

    invoke-static {p1}, Lcom/prismraw/camera/CameraSafeMode;->enabled(Landroid/content/SharedPreferences;)Z

    move-result p2

    iput-boolean p2, p0, Lcom/prismraw/camera/CameraEngine;->safeModeLensEnumeration:Z

    .line 220
    new-instance p1, Ljava/util/HashSet;

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->cameraPreferences:Landroid/content/SharedPreferences;

    const-string v0, "logical_only_cameras"

    invoke-static {}, Ljava/util/Collections;->emptySet()Ljava/util/Set;

    move-result-object v1

    invoke-interface {p2, v0, v1}, Landroid/content/SharedPreferences;->getStringSet(Ljava/lang/String;Ljava/util/Set;)Ljava/util/Set;

    move-result-object p2

    invoke-direct {p1, p2}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->logicalOnlyCameras:Ljava/util/Set;

    .line 221
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->discover()V

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->thread:Landroid/os/HandlerThread;

    invoke-virtual {p1}, Landroid/os/HandlerThread;->start()V

    new-instance p1, Landroid/os/Handler;

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->thread:Landroid/os/HandlerThread;

    invoke-virtual {p2}, Landroid/os/HandlerThread;->getLooper()Landroid/os/Looper;

    move-result-object p2

    invoke-direct {p1, p2}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    .line 222
    return-void
.end method

.method static synthetic access$000([II)Z
    .locals 0

    .line 24
    invoke-static {p0, p1}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result p0

    return p0
.end method

.method static synthetic access$100(Lcom/prismraw/camera/CameraEngine;)I
    .locals 0

    .line 24
    iget p0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    return p0
.end method

.method static synthetic access$1000(Lcom/prismraw/camera/CameraEngine;)J
    .locals 2

    .line 24
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->captureSequence:J

    return-wide v0
.end method

.method static synthetic access$1102(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/NdkCaptureSession$Frame;)Lcom/prismraw/camera/NdkCaptureSession$Frame;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingNdkResult:Lcom/prismraw/camera/NdkCaptureSession$Frame;

    return-object p1
.end method

.method static synthetic access$1200(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    .line 24
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->writeNdkIfReady()V

    return-void
.end method

.method static synthetic access$1300(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$1400(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$Lens;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    return-object p0
.end method

.method static synthetic access$1500(Lcom/prismraw/camera/CameraEngine;ILandroid/graphics/SurfaceTexture;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->fallbackNdkToJava(ILandroid/graphics/SurfaceTexture;)V

    return-void
.end method

.method static synthetic access$1600(Lcom/prismraw/camera/CameraEngine;)Z
    .locals 0

    .line 24
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    return p0
.end method

.method static synthetic access$1700(Lcom/prismraw/camera/CameraEngine;)Z
    .locals 0

    .line 24
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    return p0
.end method

.method static synthetic access$1702(Lcom/prismraw/camera/CameraEngine;Z)Z
    .locals 0

    .line 24
    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    return p1
.end method

.method static synthetic access$1800(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->publishOpened(Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;)V

    return-void
.end method

.method static synthetic access$1900(Lcom/prismraw/camera/CameraEngine;JJJIFIIII[I[F[F)V
    .locals 0

    .line 24
    invoke-direct/range {p0 .. p15}, Lcom/prismraw/camera/CameraEngine;->observeNdkPreview(JJJIFIIII[I[F[F)V

    return-void
.end method

.method static synthetic access$200(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    .line 24
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->cancelOpenWait()V

    return-void
.end method

.method static synthetic access$2000(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraManager$AvailabilityCallback;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->retryAvailability:Landroid/hardware/camera2/CameraManager$AvailabilityCallback;

    return-object p0
.end method

.method static synthetic access$2100(Lcom/prismraw/camera/CameraEngine;)I
    .locals 0

    .line 24
    iget p0, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    return p0
.end method

.method static synthetic access$2200(Lcom/prismraw/camera/CameraEngine;)I
    .locals 0

    .line 24
    iget p0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    return p0
.end method

.method static synthetic access$2300(Lcom/prismraw/camera/CameraEngine;)Ljava/util/Set;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->refusedPhysicalStreams:Ljava/util/Set;

    return-object p0
.end method

.method static synthetic access$2400(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraEngine$Lens;)Lcom/prismraw/camera/CameraEngine$Lens;
    .locals 0

    .line 24
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->directAlternative(Lcom/prismraw/camera/CameraEngine$Lens;)Lcom/prismraw/camera/CameraEngine$Lens;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$2500(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->switchToIndependent(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    return-void
.end method

.method static synthetic access$2600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    return-object p0
.end method

.method static synthetic access$2602(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CameraCaptureSession;)Landroid/hardware/camera2/CameraCaptureSession;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    return-object p1
.end method

.method static synthetic access$2700(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraCatalog$Stream;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    return-object p0
.end method

.method static synthetic access$2702(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraCatalog$Stream;)Lcom/prismraw/camera/CameraCatalog$Stream;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    return-object p1
.end method

.method static synthetic access$2802(Lcom/prismraw/camera/CameraEngine;Landroid/media/ImageWriter;)Landroid/media/ImageWriter;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->remosaicWriter:Landroid/media/ImageWriter;

    return-object p1
.end method

.method static synthetic access$2900(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CaptureRequest$Builder;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    return-object p0
.end method

.method static synthetic access$2902(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest$Builder;)Landroid/hardware/camera2/CaptureRequest$Builder;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    return-object p1
.end method

.method static synthetic access$3000(Lcom/prismraw/camera/CameraEngine;I)Landroid/hardware/camera2/CaptureRequest$Builder;
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/hardware/camera2/CameraAccessException;
        }
    .end annotation

    .line 24
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->createRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$302(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CameraDevice;)Landroid/hardware/camera2/CameraDevice;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    return-object p1
.end method

.method static synthetic access$3100(Lcom/prismraw/camera/CameraEngine;)Landroid/view/Surface;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    return-object p0
.end method

.method static synthetic access$3200(Lcom/prismraw/camera/CameraEngine;)Landroid/media/ImageReader;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    return-object p0
.end method

.method static synthetic access$3300(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest$Builder;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;)V

    return-void
.end method

.method static synthetic access$3400(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CameraCaptureSession;Landroid/media/ImageReader;Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;Ljava/lang/Runnable;Ljava/lang/Runnable;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/hardware/camera2/CameraAccessException;
        }
    .end annotation

    .line 24
    invoke-direct/range {p0 .. p6}, Lcom/prismraw/camera/CameraEngine;->startVerifiedLogicalPreview(Landroid/hardware/camera2/CameraCaptureSession;Landroid/media/ImageReader;Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;Ljava/lang/Runnable;Ljava/lang/Runnable;)V

    return-void
.end method

.method static synthetic access$3500(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->previewCallback:Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;

    return-object p0
.end method

.method static synthetic access$3600(Lcom/prismraw/camera/CameraEngine;)Landroid/os/Handler;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    return-object p0
.end method

.method static synthetic access$3700(Lcom/prismraw/camera/CameraEngine;)Ljava/util/List;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    return-object p0
.end method

.method static synthetic access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    return-object p0
.end method

.method static synthetic access$3900(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/CaptureResult;
    .locals 0

    .line 24
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->physicalResult(Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/CaptureResult;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$400(Lcom/prismraw/camera/CameraEngine;ILandroid/graphics/SurfaceTexture;IZ)V
    .locals 0

    .line 24
    invoke-direct {p0, p1, p2, p3, p4}, Lcom/prismraw/camera/CameraEngine;->configure(ILandroid/graphics/SurfaceTexture;IZ)V

    return-void
.end method

.method static synthetic access$4000(Lcom/prismraw/camera/CameraEngine;)Z
    .locals 0

    .line 24
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    return p0
.end method

.method static synthetic access$4002(Lcom/prismraw/camera/CameraEngine;Z)Z
    .locals 0

    .line 24
    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    return p1
.end method

.method static synthetic access$4100(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/RawViewfinder;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    return-object p0
.end method

.method static synthetic access$4202(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureResult;)Landroid/hardware/camera2/CaptureResult;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewResult:Landroid/hardware/camera2/CaptureResult;

    return-object p1
.end method

.method static synthetic access$4300(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    .line 24
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->publishRawPreview()V

    return-void
.end method

.method static synthetic access$4402(Lcom/prismraw/camera/CameraEngine;Landroid/graphics/Rect;)Landroid/graphics/Rect;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->focusCrop:Landroid/graphics/Rect;

    return-object p1
.end method

.method static synthetic access$4500(Lcom/prismraw/camera/CameraEngine;)J
    .locals 2

    .line 24
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->lastExposureAudit:J

    return-wide v0
.end method

.method static synthetic access$4502(Lcom/prismraw/camera/CameraEngine;J)J
    .locals 0

    .line 24
    iput-wide p1, p0, Lcom/prismraw/camera/CameraEngine;->lastExposureAudit:J

    return-wide p1
.end method

.method static synthetic access$4600(Lcom/prismraw/camera/CameraEngine;)Z
    .locals 0

    .line 24
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    return p0
.end method

.method static synthetic access$4700(Lcom/prismraw/camera/CameraEngine;)I
    .locals 0

    .line 24
    iget p0, p0, Lcom/prismraw/camera/CameraEngine;->ev:I

    return p0
.end method

.method static synthetic access$4800(Lcom/prismraw/camera/CameraEngine;)I
    .locals 0

    .line 24
    iget p0, p0, Lcom/prismraw/camera/CameraEngine;->observedIso:I

    return p0
.end method

.method static synthetic access$4802(Lcom/prismraw/camera/CameraEngine;I)I
    .locals 0

    .line 24
    iput p1, p0, Lcom/prismraw/camera/CameraEngine;->observedIso:I

    return p1
.end method

.method static synthetic access$4900(Lcom/prismraw/camera/CameraEngine;)J
    .locals 2

    .line 24
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    return-wide v0
.end method

.method static synthetic access$4902(Lcom/prismraw/camera/CameraEngine;J)J
    .locals 0

    .line 24
    iput-wide p1, p0, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    return-wide p1
.end method

.method static synthetic access$500(Lcom/prismraw/camera/CameraEngine;Landroid/graphics/SurfaceTexture;Ljava/lang/String;Z)V
    .locals 0

    .line 24
    invoke-direct {p0, p1, p2, p3}, Lcom/prismraw/camera/CameraEngine;->retryOpen(Landroid/graphics/SurfaceTexture;Ljava/lang/String;Z)V

    return-void
.end method

.method static synthetic access$5002(Lcom/prismraw/camera/CameraEngine;I)I
    .locals 0

    .line 24
    iput p1, p0, Lcom/prismraw/camera/CameraEngine;->observedFlickerHz:I

    return p1
.end method

.method static synthetic access$5100(Landroid/hardware/camera2/CaptureResult;)I
    .locals 0

    .line 24
    invoke-static {p0}, Lcom/prismraw/camera/CameraEngine;->vivoHdrFlickerHz(Landroid/hardware/camera2/CaptureResult;)I

    move-result p0

    return p0
.end method

.method static synthetic access$5200(Lcom/prismraw/camera/CameraEngine;)F
    .locals 0

    .line 24
    iget p0, p0, Lcom/prismraw/camera/CameraEngine;->observedFocus:F

    return p0
.end method

.method static synthetic access$5202(Lcom/prismraw/camera/CameraEngine;F)F
    .locals 0

    .line 24
    iput p1, p0, Lcom/prismraw/camera/CameraEngine;->observedFocus:F

    return p1
.end method

.method static synthetic access$5300(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$FocusHold;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    return-object p0
.end method

.method static synthetic access$5400(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureResult;Ljava/lang/Float;Ljava/lang/Integer;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1, p2, p3}, Lcom/prismraw/camera/CameraEngine;->observeFocusHold(Landroid/hardware/camera2/CaptureResult;Ljava/lang/Float;Ljava/lang/Integer;)V

    return-void
.end method

.method static synthetic access$5500(Lcom/prismraw/camera/CameraEngine;Z)V
    .locals 0

    .line 24
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->finishTapFocus(Z)V

    return-void
.end method

.method static synthetic access$5600(Lcom/prismraw/camera/CameraEngine;)J
    .locals 2

    .line 24
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfShutterAt:J

    return-wide v0
.end method

.method static synthetic access$5602(Lcom/prismraw/camera/CameraEngine;J)J
    .locals 0

    .line 24
    iput-wide p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfShutterAt:J

    return-wide p1
.end method

.method static synthetic access$5700(Lcom/prismraw/camera/CameraEngine;)Ljava/lang/Runnable;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->jsrSfMeteringTimeout:Ljava/lang/Runnable;

    return-object p0
.end method

.method static synthetic access$5800(Lcom/prismraw/camera/CameraEngine;)Z
    .locals 0

    .line 24
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfTca:Z

    return p0
.end method

.method static synthetic access$5900(Lcom/prismraw/camera/CameraEngine;)Z
    .locals 0

    .line 24
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfArtifact:Z

    return p0
.end method

.method static synthetic access$600(Lcom/prismraw/camera/CameraEngine;Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->recoverOpenRoute(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$6000(Lcom/prismraw/camera/CameraEngine;)I
    .locals 0

    .line 24
    iget p0, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfCount:I

    return p0
.end method

.method static synthetic access$6100(Lcom/prismraw/camera/CameraEngine;Ljava/lang/Runnable;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->captureAfterFocus(Ljava/lang/Runnable;)V

    return-void
.end method

.method static synthetic access$6200(Lcom/prismraw/camera/CameraEngine;)J
    .locals 2

    .line 24
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->lastUi:J

    return-wide v0
.end method

.method static synthetic access$6202(Lcom/prismraw/camera/CameraEngine;J)J
    .locals 0

    .line 24
    iput-wide p1, p0, Lcom/prismraw/camera/CameraEngine;->lastUi:J

    return-wide p1
.end method

.method static synthetic access$6300(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/AutoExposure;
    .locals 0

    .line 24
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->autoExposure()Lcom/prismraw/camera/AutoExposure;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$6400(Lcom/prismraw/camera/CameraEngine;)Landroid/os/Handler;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    return-object p0
.end method

.method static synthetic access$6500(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$Listener;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    return-object p0
.end method

.method static synthetic access$6600(Lcom/prismraw/camera/CameraEngine;JZZI)V
    .locals 0

    .line 24
    invoke-direct/range {p0 .. p5}, Lcom/prismraw/camera/CameraEngine;->captureJsrSfWorker(JZZI)V

    return-void
.end method

.method static synthetic access$6700(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    return-object p0
.end method

.method static synthetic access$6800(Lcom/prismraw/camera/CameraEngine;)J
    .locals 2

    .line 24
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->latestCaptureTimestamp:J

    return-wide v0
.end method

.method static synthetic access$6802(Lcom/prismraw/camera/CameraEngine;J)J
    .locals 0

    .line 24
    iput-wide p1, p0, Lcom/prismraw/camera/CameraEngine;->latestCaptureTimestamp:J

    return-wide p1
.end method

.method static synthetic access$6900(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    .line 24
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->finishVivoHdrMetering()V

    return-void
.end method

.method static synthetic access$700(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V
    .locals 0

    .line 24
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$7000(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/VivoHdrBurst;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    return-object p0
.end method

.method static synthetic access$7100(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    .line 24
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->finishVivoHdrIfReady()V

    return-void
.end method

.method static synthetic access$7200(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/JsrSfBurst;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    return-object p0
.end method

.method static synthetic access$7300(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/JsrSfBurst;I)V
    .locals 0

    .line 24
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->reportN7CaptureProgress(Lcom/prismraw/camera/JsrSfBurst;I)V

    return-void
.end method

.method static synthetic access$7400(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    .line 24
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->finishJsrSfIfReady()V

    return-void
.end method

.method static synthetic access$7500(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/N7CaptureDiagnostics;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    return-object p0
.end method

.method static synthetic access$7600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CaptureResult;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    return-object p0
.end method

.method static synthetic access$7602(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureResult;)Landroid/hardware/camera2/CaptureResult;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    return-object p1
.end method

.method static synthetic access$7702(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/TotalCaptureResult;
    .locals 0

    .line 24
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->remosaicInputResult:Landroid/hardware/camera2/TotalCaptureResult;

    return-object p1
.end method

.method static synthetic access$7800(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    .line 24
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->tryWrite()V

    return-void
.end method

.method static synthetic access$7900(Lcom/prismraw/camera/CameraEngine;)Ljava/lang/Long;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->remosaicTimestamp:Ljava/lang/Long;

    return-object p0
.end method

.method static synthetic access$800(Lcom/prismraw/camera/CameraEngine;)Landroid/media/ImageReader;
    .locals 0

    .line 24
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    return-object p0
.end method

.method static synthetic access$900(Lcom/prismraw/camera/CameraEngine;)Z
    .locals 0

    .line 24
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    return p0
.end method

.method private apply(Landroid/hardware/camera2/CaptureRequest$Builder;)V
    .locals 5

    .line 951
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-eqz v0, :cond_0

    .line 952
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-boolean v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->disableLoficForDcg:Z

    invoke-virtual {v0, p1, v1}, Lcom/prismraw/camera/VendorDcg;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;Z)V

    .line 953
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->physicalRequestKeys:Ljava/util/Set;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-boolean v3, v3, Lcom/prismraw/camera/CameraEngine$Lens;->disableLoficForDcg:Z

    invoke-virtual {v0, p1, v1, v2, v3}, Lcom/prismraw/camera/VendorDcg;->applyPhysical(Landroid/hardware/camera2/CaptureRequest$Builder;Ljava/lang/String;Ljava/util/Set;Z)V

    .line 955
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    const/4 v1, 0x0

    if-eqz v0, :cond_1

    .line 956
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    invoke-virtual {v0, p1, v1}, Lcom/prismraw/camera/CameraProfile;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;Z)V

    .line 957
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine$Lens;->physicalRequestKeys:Ljava/util/Set;

    invoke-virtual {v0, p1, v2, v3}, Lcom/prismraw/camera/CameraProfile;->applyPhysical(Landroid/hardware/camera2/CaptureRequest$Builder;Ljava/lang/String;Ljava/util/Set;)V

    .line 959
    :cond_1
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    const/4 v2, 0x1

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 960
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    if-eqz v0, :cond_2

    .line 961
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-virtual {p1, v0, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 962
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureRequest$Key;

    iget v3, p0, Lcom/prismraw/camera/CameraEngine;->iso:I

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-virtual {p1, v0, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureRequest$Key;

    iget-wide v3, p0, Lcom/prismraw/camera/CameraEngine;->exposure:J

    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v3

    invoke-virtual {p1, v0, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    goto :goto_0

    .line 964
    :cond_2
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    if-nez v0, :cond_3

    .line 965
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->limitedAeFps()Landroid/util/Range;

    move-result-object v0

    .line 966
    if-eqz v0, :cond_3

    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_TARGET_FPS_RANGE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-direct {p0, p1, v3, v0}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 968
    :cond_3
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_EXPOSURE_COMPENSATION:Landroid/hardware/camera2/CaptureRequest$Key;

    iget v3, p0, Lcom/prismraw/camera/CameraEngine;->ev:I

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 970
    :goto_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AF_AVAILABLE_MODES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v3}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [I

    .line 971
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-eqz v3, :cond_4

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget v0, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->distance:F

    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/CameraEngine;->applyFixedFocus(Landroid/hardware/camera2/CaptureRequest$Builder;F)V

    goto :goto_1

    .line 972
    :cond_4
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    if-eqz v3, :cond_5

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    goto :goto_1

    .line 973
    :cond_5
    const/4 v3, 0x4

    invoke-static {v0, v3}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v4

    if-eqz v4, :cond_6

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    goto :goto_1

    .line 974
    :cond_6
    invoke-static {v0, v2}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v0

    if-eqz v0, :cond_7

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    goto :goto_1

    .line 975
    :cond_7
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 976
    :goto_1
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_REGIONS:Landroid/hardware/camera2/CaptureRequest$Key;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    const/4 v4, 0x0

    if-nez v3, :cond_9

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    if-nez v3, :cond_8

    goto :goto_2

    :cond_8
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine$TapFocus;->region:[Landroid/hardware/camera2/params/MeteringRectangle;

    goto :goto_3

    :cond_9
    :goto_2
    move-object v3, v4

    :goto_3
    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 977
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-nez v0, :cond_a

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-direct {p0, p1, v0, v4}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 978
    :cond_a
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->instant5000K:Z

    if-eqz v0, :cond_d

    .line 979
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AWB_AVAILABLE_MODES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v3}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [I

    invoke-static {v0, v1}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v0

    if-eqz v0, :cond_c

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->COLOR_CORRECTION_GAINS:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 980
    invoke-interface {v0, v3}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->COLOR_CORRECTION_TRANSFORM:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 981
    invoke-interface {v0, v3}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    .line 983
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->fixedWhite:Lcom/prismraw/camera/InstantWhiteBalance;

    if-nez v0, :cond_b

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    invoke-static {v0}, Lcom/prismraw/camera/InstantWhiteBalance;->create(Landroid/hardware/camera2/CameraCharacteristics;)Lcom/prismraw/camera/InstantWhiteBalance;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->fixedWhite:Lcom/prismraw/camera/InstantWhiteBalance;

    .line 984
    :cond_b
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AWB_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 985
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AWB_LOCK:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 986
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->COLOR_CORRECTION_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 987
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->COLOR_CORRECTION_GAINS:Landroid/hardware/camera2/CaptureRequest$Key;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->fixedWhite:Lcom/prismraw/camera/InstantWhiteBalance;

    iget-object v3, v3, Lcom/prismraw/camera/InstantWhiteBalance;->gains:Landroid/hardware/camera2/params/RggbChannelVector;

    invoke-virtual {p1, v0, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 988
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->COLOR_CORRECTION_TRANSFORM:Landroid/hardware/camera2/CaptureRequest$Key;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->fixedWhite:Lcom/prismraw/camera/InstantWhiteBalance;

    iget-object v3, v3, Lcom/prismraw/camera/InstantWhiteBalance;->transform:Landroid/hardware/camera2/params/ColorSpaceTransform;

    invoke-virtual {p1, v0, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 989
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    if-ne p1, v0, :cond_10

    iput-boolean v2, p0, Lcom/prismraw/camera/CameraEngine;->repeatingUsedInstant5000K:Z

    goto :goto_5

    .line 982
    :cond_c
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "\u6b64\u955c\u5934\u4e0d\u652f\u63015000K\u9501\u5b9a\uff0c\u8bf7\u5728\u6ee4\u955c\u5e93\u5173\u95ed"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 991
    :cond_d
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    if-ne p1, v0, :cond_e

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->repeatingUsedInstant5000K:Z

    if-eqz v0, :cond_e

    .line 992
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->COLOR_CORRECTION_GAINS:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-direct {p0, p1, v0, v4}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 993
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->COLOR_CORRECTION_TRANSFORM:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-direct {p0, p1, v0, v4}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 994
    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->repeatingUsedInstant5000K:Z

    .line 996
    :cond_e
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->COLOR_CORRECTION_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 997
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AWB_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 998
    sget-object v0, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v4, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AWB_LOCK_AVAILABLE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v3, v4}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_10

    .line 999
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AWB_LOCK:Landroid/hardware/camera2/CaptureRequest$Key;

    iget-boolean v3, p0, Lcom/prismraw/camera/CameraEngine;->instantStyle:Z

    if-nez v3, :cond_f

    iget-boolean v3, p0, Lcom/prismraw/camera/CameraEngine;->awbLock:Z

    if-eqz v3, :cond_f

    move v3, v2

    goto :goto_4

    :cond_f
    move v3, v1

    :goto_4
    invoke-static {v3}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1001
    :cond_10
    :goto_5
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-eqz v0, :cond_11

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->TONEMAP_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_ENABLE_ZSL:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1002
    :cond_11
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->FLASH_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-direct {p0, p1, v0, v3}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1003
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->STATISTICS_INFO_AVAILABLE_LENS_SHADING_MAP_MODES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v3}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [I

    .line 1004
    sget-object v3, Landroid/os/Build;->MODEL:Ljava/lang/String;

    sget-object v4, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v3, v4}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    const-string v4, "SM-S908B"

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v3

    .line 1005
    if-eqz v3, :cond_12

    invoke-static {v0, v1}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v3

    if-eqz v3, :cond_12

    .line 1006
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->STATISTICS_LENS_SHADING_MAP_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-direct {p0, p1, v0, v1}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    goto :goto_6

    .line 1007
    :cond_12
    invoke-static {v0, v2}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v0

    if-eqz v0, :cond_13

    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->STATISTICS_LENS_SHADING_MAP_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-direct {p0, p1, v0, v1}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1008
    :cond_13
    :goto_6
    invoke-static {p0, p1}, Lcom/prismraw/camera/CameraPower;->preview(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest$Builder;)V

    return-void
.end method

.method private applyFixedFocus(Landroid/hardware/camera2/CaptureRequest$Builder;F)V
    .locals 2

    .line 1331
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    const/4 v1, 0x0

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-direct {p0, p1, v0, v1}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1332
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-direct {p0, p1, v0, v1}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1333
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_REGIONS:Landroid/hardware/camera2/CaptureRequest$Key;

    const/4 v1, 0x0

    invoke-direct {p0, p1, v0, v1}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1334
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {p2}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object p2

    invoke-virtual {p1, v0, p2}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1335
    return-void
.end method

.method private applyStillExposure(Landroid/hardware/camera2/CaptureRequest$Builder;)J
    .locals 2

    .line 1373
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v0, :cond_0

    const/4 v0, 0x0

    goto :goto_0

    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->autoExposure()Lcom/prismraw/camera/AutoExposure;

    move-result-object v0

    :goto_0
    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/CameraEngine;->applyStillExposure(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/AutoExposure;)J

    move-result-wide v0

    return-wide v0
.end method

.method private applyStillExposure(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/AutoExposure;)J
    .locals 5

    .line 1376
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v0, :cond_0

    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->exposure:J

    goto :goto_0

    :cond_0
    iget-wide v0, p2, Lcom/prismraw/camera/AutoExposure;->shutterNs:J

    .line 1377
    :goto_0
    iget-boolean v2, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v2, :cond_1

    iget v2, p0, Lcom/prismraw/camera/CameraEngine;->iso:I

    goto :goto_1

    :cond_1
    iget v2, p2, Lcom/prismraw/camera/AutoExposure;->iso:I

    .line 1378
    :goto_1
    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    const/4 v4, 0x0

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-virtual {p1, v3, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1379
    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v0, v1}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v4

    invoke-virtual {p1, v3, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1380
    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-virtual {p1, v3, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1381
    if-eqz p2, :cond_2

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "AUTO_STILL lens="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object p2, p2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " equivalentMm="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget p2, p2, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " limitNs="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 1382
    invoke-virtual {p2}, Lcom/prismraw/camera/CameraEngine$Lens;->autoShutterLimitNs()J

    move-result-wide v3

    invoke-virtual {p1, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " meterNs="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-wide v3, p0, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    invoke-virtual {p1, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " meterIso="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p2, p0, Lcom/prismraw/camera/CameraEngine;->observedIso:I

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " requestedNs="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " requestedIso="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 1381
    const-string p2, "JCamExposure"

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1384
    :cond_2
    return-wide v0
.end method

.method private applyVivoHdrExposure(Landroid/hardware/camera2/CaptureRequest$Builder;JI)V
    .locals 4

    .line 1704
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {p2, p3}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v1

    invoke-virtual {p1, v0, v1}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1705
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {p4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p4

    invoke-virtual {p1, v0, p4}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1706
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J

    const-wide/16 v2, 0x0

    cmp-long p4, v0, v2

    if-lez p4, :cond_0

    .line 1707
    sget-object p4, Landroid/hardware/camera2/CaptureRequest;->SENSOR_FRAME_DURATION:Landroid/hardware/camera2/CaptureRequest$Key;

    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J

    invoke-static {v0, v1, p2, p3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p2

    invoke-static {p2, p3}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p2

    invoke-direct {p0, p1, p4, p2}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1708
    :cond_0
    return-void
.end method

.method private autoExposure()Lcom/prismraw/camera/AutoExposure;
    .locals 1

    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->nanoAutoExposure(I)Lcom/prismraw/camera/AutoExposure;

    move-result-object v0

    return-object v0
.end method

.method private beginVivoHdrMetering(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;IJIJ)V
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/hardware/camera2/CameraAccessException;
        }
    .end annotation

    .line 1598
    move-object v0, p0

    new-instance v9, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    iget-wide v4, v0, Lcom/prismraw/camera/CameraEngine;->latestCaptureTimestamp:J

    move-object v1, v9

    move-object v2, p1

    move-object v3, p2

    move v6, p3

    move-wide/from16 v7, p7

    invoke-direct/range {v1 .. v8}, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;-><init>(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;JIJ)V

    .line 1599
    iput-object v9, v0, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    .line 1600
    const/4 v1, 0x1

    iput-boolean v1, v0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    .line 1601
    move-object v1, p1

    move-wide v2, p4

    move/from16 v4, p6

    invoke-direct {p0, p1, p4, p5, v4}, Lcom/prismraw/camera/CameraEngine;->applyVivoHdrExposure(Landroid/hardware/camera2/CaptureRequest$Builder;JI)V

    .line 1602
    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    invoke-virtual {p1}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v1

    new-instance v3, Lcom/prismraw/camera/CameraEngine$6;

    invoke-direct {v3, p0, v9}, Lcom/prismraw/camera/CameraEngine$6;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;)V

    iget-object v4, v0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v2, v1, v3, v4}, Landroid/hardware/camera2/CameraCaptureSession;->capture(Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I

    .line 1632
    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    const-wide/16 v3, 0xfa0

    invoke-virtual {v1, v2, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1633
    const-string v1, "AIHDR \u6b63\u5728\u6d4b\u5149"

    const/4 v2, 0x0

    invoke-direct {p0, v1, v2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1634
    return-void
.end method

.method private canStartExposure()Z
    .locals 3

    .line 1362
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    const/4 v1, 0x0

    if-eqz v0, :cond_2

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-nez v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    if-nez v0, :cond_0

    goto :goto_0

    .line 1363
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    const/4 v2, 0x1

    if-eqz v0, :cond_1

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v0, :cond_1

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    if-nez v0, :cond_1

    const-string v0, "\u7b49\u5f85\u81ea\u52a8\u6d4b\u5149\uff0c\u8bf7\u518d\u6309\u4e00\u6b21\u5feb\u95e8"

    invoke-direct {p0, v0, v2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    return v1

    .line 1364
    :cond_1
    return v2

    .line 1362
    :cond_2
    :goto_0
    return v1
.end method

.method private cancelOpenWait()V
    .locals 3

    .line 558
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->openTimeout:Ljava/lang/Runnable;

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->openTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v2}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->openTimeout:Ljava/lang/Runnable;

    .line 559
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->openRetry:Ljava/lang/Runnable;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->openRetry:Ljava/lang/Runnable;

    invoke-virtual {v0, v2}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->openRetry:Ljava/lang/Runnable;

    .line 560
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->retryAvailability:Landroid/hardware/camera2/CameraManager$AvailabilityCallback;

    if-eqz v0, :cond_2

    .line 561
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->manager:Landroid/hardware/camera2/CameraManager;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->retryAvailability:Landroid/hardware/camera2/CameraManager$AvailabilityCallback;

    invoke-virtual {v0, v2}, Landroid/hardware/camera2/CameraManager;->unregisterAvailabilityCallback(Landroid/hardware/camera2/CameraManager$AvailabilityCallback;)V

    .line 562
    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->retryAvailability:Landroid/hardware/camera2/CameraManager$AvailabilityCallback;

    .line 564
    :cond_2
    return-void
.end method

.method private captureAfterFocus(Ljava/lang/Runnable;)V
    .locals 3

    .line 1322
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    if-eqz v0, :cond_0

    return-void

    .line 1323
    :cond_0
    invoke-static {p0, p1}, Lcom/prismraw/camera/CameraPower;->beforeShot(Lcom/prismraw/camera/CameraEngine;Ljava/lang/Runnable;)Z
    move-result v0
    if-eqz v0, :legacy_wait
    return-void
    :legacy_wait

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    iget-boolean v0, v0, Lcom/prismraw/camera/CameraEngine$TapFocus;->scanning:Z

    if-nez v0, :cond_2

    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-eqz v0, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget-boolean v0, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->settled:Z

    if-eqz v0, :cond_2

    goto :goto_0

    .line 1325
    :cond_2
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    .line 1326
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-eqz p1, :cond_4

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusSettleTimeout:Ljava/lang/Runnable;

    invoke-virtual {p1, v0}, Landroid/os/Handler;->hasCallbacks(Ljava/lang/Runnable;)Z

    move-result p1

    if-nez p1, :cond_4

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusSettleTimeout:Ljava/lang/Runnable;

    const-wide/16 v1, 0x5dc

    invoke-virtual {p1, v0, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    goto :goto_1

    .line 1323
    :cond_3
    :goto_0
    invoke-interface {p1}, Ljava/lang/Runnable;->run()V

    .line 1328
    :cond_4
    :goto_1
    return-void
.end method

.method private captureJsrSfWorker(JZZI)V
    .locals 10

    .line 1854
    const/16 v0, 0xa

    const/4 v1, 0x0

    const/4 v2, 0x1

    if-eq p5, v0, :cond_0

    move v0, v2

    goto :goto_0

    :cond_0
    move v0, v1

    .line 1855
    :goto_0
    if-eqz v0, :cond_1

    const-string v3, "JSR-Nano"

    goto :goto_1

    :cond_1
    const-string v3, "JSR-SF"

    .line 1856
    :goto_1
    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    const-string v5, "\u76f8\u673a\u8fd8\u672a\u5c31\u7eea\uff0c\u8bf7\u91cd\u8bd5"

    if-eqz v4, :cond_c

    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-nez v4, :cond_c

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-eqz v4, :cond_c

    iget-wide v6, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfShutterAt:J

    const-wide/16 v8, 0x0

    cmp-long v4, v6, v8

    if-nez v4, :cond_c

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    if-eqz v4, :cond_2

    goto/16 :goto_4

    .line 1860
    :cond_2
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->n7StreamProblem:Ljava/lang/String;

    if-eqz v4, :cond_5

    .line 1861
    if-eqz v0, :cond_3

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->n7StreamProblem:Ljava/lang/String;

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 1862
    :cond_3
    if-eqz v0, :cond_4

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->n7StreamProblem:Ljava/lang/String;

    goto :goto_2

    :cond_4
    const-string p1, "\u5f53\u524d\u955c\u5934\u7684 RAW \u4e0d\u652f\u6301 JSR-SF \u8fde\u62cd"

    :goto_2
    invoke-direct {p0, p1, v2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1863
    return-void

    .line 1865
    :cond_5
    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    if-eqz v4, :cond_7

    .line 1866
    const-string p1, "\u6b63\u5728\u4fdd\u5b58\u4e0a\u4e00\u7ec4\u8fde\u62cd"

    if-eqz v0, :cond_6

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 1867
    :cond_6
    invoke-direct {p0, p1, v2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1868
    return-void

    .line 1870
    :cond_7
    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v4, :cond_8

    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    if-nez v4, :cond_8

    .line 1871
    iput-wide p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfShutterAt:J

    .line 1872
    iput-boolean p3, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfTca:Z

    .line 1873
    iput-boolean p4, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfArtifact:Z

    .line 1874
    iput p5, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfCount:I

    .line 1875
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->jsrSfMeteringTimeout:Ljava/lang/Runnable;

    const-wide/16 p3, 0x7d0

    invoke-virtual {p1, p2, p3, p4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1876
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " \u6b63\u5728\u6d4b\u5149"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1877
    return-void

    .line 1879
    :cond_8
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->canStartExposure()Z

    move-result v3

    if-nez v3, :cond_a

    .line 1880
    if-eqz v0, :cond_9

    invoke-direct {p0, v5}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 1881
    :cond_9
    return-void

    .line 1883
    :cond_a
    invoke-static/range {p0 .. p5}, Lcom/prismraw/camera/RawTransaction;->nano(Lcom/prismraw/camera/CameraEngine;JZZI)Z
    move-result v3
    if-eqz v3, :ordinary_burst
    return-void
    :ordinary_burst

    if-eqz v0, :cond_b

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v0, :cond_b

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    if-eqz v0, :cond_b

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->previewReadback:Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-virtual {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicBoolean;->compareAndSet(ZZ)Z

    move-result v0

    if-eqz v0, :cond_b

    .line 1884
    invoke-direct {p0, p1, p2, p4, p5}, Lcom/prismraw/camera/CameraEngine;->meterN7Highlights(JZI)V

    goto :goto_3

    .line 1886
    :cond_b
    const-wide/high16 v7, 0x3ff0000000000000L    # 1.0

    move-object v1, p0

    move-wide v2, p1

    move v4, p3

    move v5, p4

    move v6, p5

    invoke-direct/range {v1 .. v8}, Lcom/prismraw/camera/CameraEngine;->submitJsrSfBurst(JZZID)V

    .line 1888
    :goto_3
    return-void

    .line 1857
    :cond_c
    :goto_4
    if-eqz v0, :cond_d

    invoke-direct {p0, v5}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 1858
    :cond_d
    return-void
.end method

.method private captureNdk(Lcom/prismraw/camera/CaptureStyles$Shot;)V
    .locals 10

    .line 1395
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    .line 1396
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->captureStyle:Lcom/prismraw/camera/CaptureStyles$Shot;

    .line 1397
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkNewestFrameTimestamp:J

    iput-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkShutterTimestamp:J

    .line 1398
    const-string p1, "\u6b63\u5728\u91c7\u96c6 RAW"

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1399
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    const-wide/16 v1, 0x4e20

    invoke-virtual {p1, v0, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1401
    :try_start_0
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    if-eqz p1, :cond_0

    .line 1402
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    invoke-virtual {p1}, Lcom/prismraw/camera/NdkCaptureSession;->stopRepeating()V

    .line 1403
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearRawPreviewFrame()V

    .line 1405
    :cond_0
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->captureSequence:J

    const-wide/16 v2, 0x1

    add-long v5, v0, v2

    iput-wide v5, p0, Lcom/prismraw/camera/CameraEngine;->captureSequence:J

    const/4 v8, 0x0

    const/4 v9, 0x0

    const/4 v7, 0x0

    move-object v4, p0

    invoke-direct/range {v4 .. v9}, Lcom/prismraw/camera/CameraEngine;->submitNdk(JZILjava/lang/Integer;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1408
    goto :goto_0

    .line 1406
    :catch_0
    move-exception p1

    .line 1407
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u62cd\u6444\u5931\u8d25\uff1a"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 1409
    :goto_0
    return-void
.end method

.method private captureOne(Lcom/prismraw/camera/CaptureStyles$Shot;)V
    .locals 7

    .line 2264
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-eqz v0, :cond_9

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-nez v0, :cond_9

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-nez v0, :cond_0

    goto/16 :goto_3

    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    const-string v1, "\u6b63\u5728\u91c7\u96c6 RAW"

    const/4 v2, 0x0

    invoke-direct {p0, v1, v2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    iget-boolean v3, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->remosaic:Z

    if-eqz v3, :cond_1

    const-wide/32 v3, 0x9c40

    goto :goto_0

    :cond_1
    const-wide/16 v3, 0x4e20

    :goto_0
    invoke-virtual {v1, v2, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    iget v1, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    iget-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->captureSequence:J

    const-wide/16 v4, 0x1

    add-long/2addr v2, v4

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->captureSequence:J

    .line 2265
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->captureStyle:Lcom/prismraw/camera/CaptureStyles$Shot;

    .line 2267
    :try_start_0
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    if-eqz p1, :cond_2

    .line 2268
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    invoke-virtual {p1}, Landroid/hardware/camera2/CameraCaptureSession;->stopRepeating()V

    .line 2269
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearRawPreviewFrame()V

    .line 2271
    :cond_2
    const/4 p1, 0x2

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->createRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object p1

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v4}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v4

    invoke-virtual {p1, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->addTarget(Landroid/view/Surface;)V

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;)V

    .line 2272
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    if-eqz v4, :cond_3

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    invoke-virtual {v4}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v4

    invoke-virtual {p1, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->addTarget(Landroid/view/Surface;)V

    .line 2273
    :cond_3
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    if-eqz v4, :cond_4

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    invoke-virtual {v4}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v4

    invoke-virtual {p1, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->addTarget(Landroid/view/Surface;)V

    .line 2274
    :cond_4
    sget v4, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v5, 0x1f

    if-lt v4, v5, :cond_5

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    iget-boolean v4, v4, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    if-eqz v4, :cond_5

    .line 2275
    sget-object v4, Landroid/hardware/camera2/CaptureRequest;->SENSOR_PIXEL_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    invoke-virtual {p1, v4, v5}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 2276
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    iget-boolean v4, v4, Lcom/prismraw/camera/CameraCatalog$Stream;->previewInMaximumMode:Z

    if-eqz v4, :cond_5

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    invoke-virtual {p1, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->addTarget(Landroid/view/Surface;)V

    .line 2278
    :cond_5
    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-eqz v4, :cond_6

    sget-object v4, Landroid/hardware/camera2/CaptureRequest;->JPEG_ORIENTATION:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->stillDegrees()I

    move-result v5

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    invoke-direct {p0, p1, v4, v5}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    sget-object v4, Landroid/hardware/camera2/CaptureRequest;->JPEG_QUALITY:Landroid/hardware/camera2/CaptureRequest$Key;

    const/16 v5, 0x61

    invoke-static {v5}, Ljava/lang/Byte;->valueOf(B)Ljava/lang/Byte;

    move-result-object v5

    invoke-direct {p0, p1, v4, v5}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 2279
    :cond_6
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v4

    if-eqz v4, :cond_7

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->applyStillExposure(Landroid/hardware/camera2/CaptureRequest$Builder;)J

    .line 2280
    :cond_7
    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v4, :cond_8

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    sget-object v5, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    if-ne v4, v5, :cond_8

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v4

    if-eqz v4, :cond_8

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v5, Landroid/hardware/camera2/CameraCharacteristics;->STATISTICS_INFO_AVAILABLE_OIS_DATA_MODES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 2281
    invoke-virtual {v4, v5}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, [I

    invoke-static {v4, v0}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v4
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    if-eqz v4, :cond_8

    .line 2284
    :try_start_1
    sget-object v4, Landroid/hardware/camera2/CaptureRequest;->STATISTICS_OIS_DATA_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-direct {p0, p1, v4, v0}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V
    :try_end_1
    .catch Ljava/lang/IllegalArgumentException; {:try_start_1 .. :try_end_1} :catch_0
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    .line 2287
    goto :goto_1

    .line 2285
    :catch_0
    move-exception v0

    .line 2286
    :try_start_2
    const-string v4, "JCamCamera"

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "OIS samples unavailable for "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-object v6, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v6}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v4, v5, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 2289
    :cond_8
    :goto_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    invoke-static {p0, p1}, Lcom/prismraw/camera/CameraPower;->still(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest$Builder;)V

    invoke-virtual {p1}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object p1

    new-instance v4, Lcom/prismraw/camera/CameraEngine$9;

    invoke-direct {v4, p0, v1, v2, v3}, Lcom/prismraw/camera/CameraEngine$9;-><init>(Lcom/prismraw/camera/CameraEngine;IJ)V

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-static {}, Lcom/prismraw/camera/SingleDng;->submitting()V
    invoke-virtual {v0, p1, v4, v1}, Landroid/hardware/camera2/CameraCaptureSession;->capture(Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1

    .line 2311
    goto :goto_2

    :catch_1
    move-exception p1

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u62cd\u6444\u5931\u8d25\uff1a"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 2312
    :goto_2
    return-void

    .line 2264
    :cond_9
    :goto_3
    return-void
.end method

.method private static captureTuning(Landroid/hardware/camera2/CaptureResult;Lorg/json/JSONObject;)V
    .locals 9

    .line 2418
    :try_start_0
    invoke-virtual {p0}, Landroid/hardware/camera2/CaptureResult;->getKeys()Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_0
    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_b

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/hardware/camera2/CaptureResult$Key;

    .line 2419
    invoke-virtual {v1}, Landroid/hardware/camera2/CaptureResult$Key;->getName()Ljava/lang/String;

    move-result-object v2

    const-string v3, "org.quic.camera2.statsconfigs.AECLuxIndex"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    const-string v4, "sceneLux"

    if-nez v3, :cond_4

    :try_start_1
    const-string v3, "com.xiaomi.mivi2.luxIndex"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    goto :goto_2

    :cond_1
    const-string v3, "org.quic.camera2.statsconfigs.AWBFrameControlCCT"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_3

    const-string v3, "xiaomi.miawb.outputdata.cct"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    goto :goto_1

    :cond_2
    const/4 v2, 0x0

    goto :goto_3

    :cond_3
    :goto_1
    const-string v2, "sceneCct"

    goto :goto_3

    :cond_4
    :goto_2
    move-object v2, v4

    .line 2420
    :goto_3
    if-eqz v2, :cond_0

    invoke-virtual {p1, v2}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_5

    goto :goto_0

    :cond_5
    invoke-virtual {p0, v1}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v1

    instance-of v3, v1, Ljava/lang/Number;

    const-wide/16 v5, 0x0

    if-eqz v3, :cond_6

    check-cast v1, Ljava/lang/Number;

    invoke-virtual {v1}, Ljava/lang/Number;->doubleValue()D

    move-result-wide v7

    goto :goto_4

    :cond_6
    instance-of v3, v1, [F

    const/4 v7, 0x0

    if-eqz v3, :cond_7

    move-object v3, v1

    check-cast v3, [F

    array-length v3, v3

    if-lez v3, :cond_7

    check-cast v1, [F

    aget v1, v1, v7

    float-to-double v7, v1

    goto :goto_4

    :cond_7
    instance-of v3, v1, [I

    if-eqz v3, :cond_8

    move-object v3, v1

    check-cast v3, [I

    array-length v3, v3

    if-lez v3, :cond_8

    check-cast v1, [I

    aget v1, v1, v7

    int-to-double v7, v1

    goto :goto_4

    :cond_8
    move-wide v7, v5

    .line 2421
    :goto_4
    invoke-static {v7, v8}, Ljava/lang/Double;->isFinite(D)Z

    move-result v1

    if-eqz v1, :cond_a

    cmpl-double v1, v7, v5

    if-lez v1, :cond_a

    invoke-virtual {v2, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const-wide v3, 0x408f400000000000L    # 1000.0

    cmpg-double v1, v7, v3

    if-gez v1, :cond_a

    goto :goto_5

    :cond_9
    const-wide v3, 0x4097700000000000L    # 1500.0

    cmpl-double v1, v7, v3

    if-ltz v1, :cond_a

    const-wide v3, 0x40d3880000000000L    # 20000.0

    cmpg-double v1, v7, v3

    if-gtz v1, :cond_a

    :goto_5
    invoke-virtual {p1, v2, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 2422
    :cond_a
    goto/16 :goto_0

    :catch_0
    move-exception p0

    :cond_b
    nop

    .line 2423
    return-void
.end method

.method private captureVivoHdrWorker(ZZJLjava/util/function/Consumer;)V
    .locals 27
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(ZZJ",
            "Ljava/util/function/Consumer<",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation

    .line 1515
    move-object/from16 v14, p0

    move-object/from16 v15, p5

    invoke-static/range {p1 .. p2}, Lcom/prismraw/camera/VivoHdrBurst;->modeName(ZZ)Ljava/lang/String;

    move-result-object v12

    .line 1516
    const/4 v0, 0x1

    if-eqz p2, :cond_1

    .line 1517
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->nightCaptureBlockReason()Ljava/lang/String;

    move-result-object v1

    .line 1518
    if-eqz v1, :cond_0

    .line 1519
    iget-object v0, v14, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda0;

    invoke-direct {v2, v15, v1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda0;-><init>(Ljava/util/function/Consumer;Ljava/lang/String;)V

    invoke-virtual {v0, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1520
    return-void

    .line 1522
    :cond_0
    goto :goto_0

    :cond_1
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->canStartExposure()Z

    move-result v1

    if-nez v1, :cond_2

    .line 1523
    return-void

    .line 1524
    :cond_2
    if-nez p1, :cond_3

    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v1}, Lcom/prismraw/camera/VivoAihdr;->available(Landroid/content/Context;)Z

    move-result v1

    if-nez v1, :cond_3

    .line 1525
    const-string v1, "\u5f53\u524d\u5b89\u88c5\u5305\u4e0d\u652f\u6301 AIHDR"

    invoke-direct {v14, v1, v0}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1526
    return-void

    .line 1527
    :cond_3
    iget-boolean v1, v14, Lcom/prismraw/camera/CameraEngine;->vivoHdrAvailable:Z

    if-eqz v1, :cond_17

    iget-boolean v1, v14, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    if-eqz v1, :cond_4

    move-object v1, v12

    goto/16 :goto_e

    .line 1532
    :cond_4
    :goto_0
    :try_start_0
    iget-boolean v1, v14, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v1, :cond_5

    const/4 v1, 0x0

    goto :goto_1

    :cond_5
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->autoExposure()Lcom/prismraw/camera/AutoExposure;

    move-result-object v1

    .line 1533
    :goto_1
    iget-boolean v2, v14, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v2, :cond_6

    iget-wide v2, v14, Lcom/prismraw/camera/CameraEngine;->exposure:J

    goto :goto_2

    :cond_6
    iget-wide v2, v1, Lcom/prismraw/camera/AutoExposure;->shutterNs:J

    .line 1534
    :goto_2
    iget-boolean v4, v14, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v4, :cond_7

    iget v1, v14, Lcom/prismraw/camera/CameraEngine;->iso:I

    goto :goto_3

    :cond_7
    iget v1, v1, Lcom/prismraw/camera/AutoExposure;->iso:I

    .line 1535
    :goto_3
    iget-object v4, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v5, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_SENSITIVITY_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v4, v5}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Landroid/util/Range;

    .line 1536
    iget-object v5, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v6, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_EXPOSURE_TIME_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v5, v6}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Landroid/util/Range;

    .line 1537
    iget-object v6, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v6}, Lcom/prismraw/camera/CameraEngine$Lens;->maxShutter()J

    move-result-wide v6

    .line 1538
    cmp-long v8, v2, v6

    if-lez v8, :cond_8

    .line 1539
    int-to-double v8, v1

    long-to-double v1, v2

    mul-double/2addr v8, v1

    long-to-double v1, v6

    div-double/2addr v8, v1

    .line 1540
    invoke-static {v8, v9}, Ljava/lang/Math;->round(D)J

    move-result-wide v1

    .line 1539
    const-wide/32 v8, 0x7fffffff

    invoke-static {v8, v9, v1, v2}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v1

    long-to-int v1, v1

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-virtual {v4, v1}, Landroid/util/Range;->clamp(Ljava/lang/Comparable;)Ljava/lang/Comparable;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    .line 1541
    move v10, v1

    move-wide v8, v6

    goto :goto_4

    .line 1538
    :cond_8
    move v10, v1

    move-wide v8, v2

    .line 1543
    :goto_4
    new-instance v3, Lcom/prismraw/camera/VivoHdrSchedule$Sensor;

    invoke-virtual {v5}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v1

    check-cast v1, Ljava/lang/Long;

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v17

    .line 1544
    invoke-virtual {v4}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    int-to-float v1, v1

    const/high16 v2, 0x42480000    # 50.0f

    div-float v21, v1, v2

    invoke-virtual {v4}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v22

    iget-wide v0, v14, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J

    invoke-static {v0, v1, v8, v9}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v23

    const/16 v25, 0x1

    const/16 v26, 0x1

    move-object/from16 v16, v3

    move-wide/from16 v19, v6

    invoke-direct/range {v16 .. v26}, Lcom/prismraw/camera/VivoHdrSchedule$Sensor;-><init>(JJFIJII)V

    .line 1545
    iget-object v0, v14, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-static {v1}, Lcom/prismraw/camera/CameraCatalog;->main(Ljava/util/List;)I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 1546
    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-boolean v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    const/4 v6, 0x2

    const/4 v7, 0x0

    if-eqz v1, :cond_9

    const/4 v0, 0x3

    goto :goto_5

    :cond_9
    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-ne v1, v0, :cond_a

    move v0, v7

    goto :goto_5

    .line 1547
    :cond_a
    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    iget v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    cmpg-float v0, v1, v0

    if-gez v0, :cond_b

    const/4 v0, 0x1

    goto :goto_5

    :cond_b
    move v0, v6

    .line 1548
    :goto_5
    invoke-direct {v14, v6}, Lcom/prismraw/camera/CameraEngine;->createRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object v6

    .line 1549
    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v1}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v1

    invoke-virtual {v6, v1}, Landroid/hardware/camera2/CaptureRequest$Builder;->addTarget(Landroid/view/Surface;)V

    .line 1550
    invoke-direct {v14, v6}, Lcom/prismraw/camera/CameraEngine;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;)V

    .line 1551
    sget-object v1, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v13

    invoke-virtual {v6, v1, v13}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1552
    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-nez v1, :cond_c

    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    if-nez v1, :cond_c

    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v1}, Lcom/prismraw/camera/CameraEngine$Lens;->maxDiopters()F

    move-result v1

    const/4 v13, 0x0

    cmpl-float v1, v1, v13

    if-lez v1, :cond_c

    .line 1553
    iget v1, v14, Lcom/prismraw/camera/CameraEngine;->observedFocus:F

    invoke-direct {v14, v6, v1}, Lcom/prismraw/camera/CameraEngine;->applyFixedFocus(Landroid/hardware/camera2/CaptureRequest$Builder;F)V

    .line 1554
    :cond_c
    sget-object v1, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    iget-object v13, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v7, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AWB_LOCK_AVAILABLE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v7}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v7

    invoke-virtual {v1, v7}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_d

    .line 1555
    sget-object v1, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AWB_LOCK:Landroid/hardware/camera2/CaptureRequest$Key;

    const/4 v7, 0x1

    invoke-static {v7}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v7

    invoke-direct {v14, v6, v1, v7}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1556
    :cond_d
    if-eqz p2, :cond_e

    .line 1557
    const/16 v0, 0x8

    new-array v3, v0, [I

    .line 1558
    new-instance v1, Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;

    .line 1559
    invoke-static {v8, v9}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v2

    invoke-virtual {v5, v2}, Landroid/util/Range;->clamp(Ljava/lang/Comparable;)Ljava/lang/Comparable;

    move-result-object v2

    check-cast v2, Ljava/lang/Long;

    invoke-virtual {v2}, Ljava/lang/Long;->longValue()J

    move-result-wide v7

    invoke-static {v10}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-virtual {v4, v2}, Landroid/util/Range;->clamp(Ljava/lang/Comparable;)Ljava/lang/Comparable;

    move-result-object v2

    check-cast v2, Ljava/lang/Integer;

    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v2

    invoke-direct {v1, v7, v8, v2}, Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;-><init>(JI)V

    .line 1560
    new-array v4, v0, [Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;

    .line 1561
    invoke-static {v4, v1}, Ljava/util/Arrays;->fill([Ljava/lang/Object;Ljava/lang/Object;)V

    .line 1562
    const-string v2, "JCamVivoHdr"

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "NIGHT_SUBMITTED count="

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v5, " ns="

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v7, v1, Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;->timeNs:J

    invoke-virtual {v0, v7, v8}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v5, " iso="

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget v1, v1, Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;->iso:I

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1563
    const/4 v5, 0x0

    const/4 v0, 0x1

    move-object/from16 v1, p0

    move-object v2, v6

    move v6, v0

    move-wide/from16 v7, p3

    invoke-direct/range {v1 .. v8}, Lcom/prismraw/camera/CameraEngine;->submitVivoHdrRequests(Landroid/hardware/camera2/CaptureRequest$Builder;[I[Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;ZZJ)V

    .line 1564
    return-void

    .line 1566
    :cond_e
    iget-boolean v1, v14, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v1, :cond_f

    if-nez p1, :cond_f

    .line 1567
    move-object/from16 v1, p0

    move-object v2, v6

    move v4, v0

    move-wide v5, v8

    move v7, v10

    move-wide/from16 v8, p3

    invoke-direct/range {v1 .. v9}, Lcom/prismraw/camera/CameraEngine;->beginVivoHdrMetering(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;IJIJ)V

    .line 1568
    return-void

    .line 1570
    :cond_f
    new-instance v1, Lcom/prismraw/camera/VivoHdrSchedule$Frame;

    int-to-float v4, v10

    div-float/2addr v4, v2

    long-to-float v5, v8

    mul-float/2addr v5, v4

    invoke-direct {v1, v8, v9, v4, v5}, Lcom/prismraw/camera/VivoHdrSchedule$Frame;-><init>(JFF)V

    .line 1571
    iget-boolean v4, v14, Lcom/prismraw/camera/CameraEngine;->metered:Z

    if-eqz v4, :cond_12

    if-eqz p1, :cond_11

    iget-boolean v4, v14, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v4, :cond_10

    goto :goto_6

    :cond_10
    move-wide/from16 v17, v8

    goto :goto_7

    .line 1572
    :cond_11
    :goto_6
    iget v1, v14, Lcom/prismraw/camera/CameraEngine;->observedIso:I

    int-to-float v1, v1

    div-float/2addr v1, v2

    .line 1573
    new-instance v2, Lcom/prismraw/camera/VivoHdrSchedule$Frame;

    iget-wide v4, v14, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    move-wide/from16 v17, v8

    iget-wide v7, v14, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    long-to-float v7, v7

    mul-float/2addr v7, v1

    invoke-direct {v2, v4, v5, v1, v7}, Lcom/prismraw/camera/VivoHdrSchedule$Frame;-><init>(JFF)V

    move-object v7, v2

    goto :goto_8

    .line 1571
    :cond_12
    move-wide/from16 v17, v8

    .line 1575
    :goto_7
    move-object v7, v1

    :goto_8
    iget v1, v7, Lcom/prismraw/camera/VivoHdrSchedule$Frame;->gain:F

    invoke-direct {v14, v0, v1}, Lcom/prismraw/camera/CameraEngine;->vivoHdrMarkers(IF)[I

    move-result-object v8

    .line 1576
    iget-boolean v0, v14, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v0, :cond_13

    move-wide/from16 v4, v17

    goto :goto_9

    :cond_13
    const-wide/16 v0, 0x0

    move-wide v4, v0

    :goto_9
    iget-boolean v0, v14, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v0, :cond_14

    goto :goto_a

    :cond_14
    const/4 v10, 0x0

    .line 1577
    :goto_a
    iget-boolean v0, v14, Lcom/prismraw/camera/CameraEngine;->metered:Z

    if-eqz v0, :cond_15

    iget v0, v14, Lcom/prismraw/camera/CameraEngine;->observedFlickerHz:I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    move v11, v0

    goto :goto_b

    :cond_15
    const/4 v11, 0x0

    .line 1576
    :goto_b
    const/4 v9, 0x0

    move-object/from16 v1, p0

    move-object v2, v6

    move v6, v10

    move/from16 v10, p1

    move-object v15, v12

    move-wide/from16 v12, p3

    :try_start_1
    invoke-direct/range {v1 .. v13}, Lcom/prismraw/camera/CameraEngine;->submitVivoHdrBurst(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;JILcom/prismraw/camera/VivoHdrSchedule$Frame;[I[Lcom/prismraw/camera/VivoHdrSchedule$Slot;ZIJ)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 1582
    goto :goto_d

    .line 1578
    :catch_0
    move-exception v0

    goto :goto_c

    :catch_1
    move-exception v0

    move-object v15, v12

    .line 1579
    :goto_c
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " \u8fde\u62cd\u5931\u8d25\uff1a"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 1580
    invoke-direct {v14, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 1581
    if-eqz p2, :cond_16

    iget-object v1, v14, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda1;

    move-object/from16 v3, p5

    invoke-direct {v2, v3, v0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda1;-><init>(Ljava/util/function/Consumer;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1583
    :cond_16
    :goto_d
    return-void

    .line 1527
    :cond_17
    move-object v1, v12

    .line 1528
    :goto_e
    iget-boolean v0, v14, Lcom/prismraw/camera/CameraEngine;->vivoHdrAvailable:Z

    if-eqz v0, :cond_18

    const-string v0, "\u4e0a\u4e00\u7ec4 RAW \u6b63\u5728\u5408\u6210"

    goto :goto_f

    :cond_18
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u5f53\u524d\u955c\u5934\u4e0d\u652f\u6301 "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " \u8fde\u62cd"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_f
    const/4 v1, 0x1

    invoke-direct {v14, v0, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1529
    return-void
.end method

.method private clearFocus()V
    .locals 2
    invoke-static {p0}, Lcom/prismraw/camera/CameraPower;->reset(Lcom/prismraw/camera/CameraEngine;)V


    .line 1226
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1227
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusSettleTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1228
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    .line 1229
    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    .line 1230
    return-void
.end method

.method private clearPending()V
    .locals 2
    invoke-static {p0}, Lcom/prismraw/camera/Processing;->cleared(Lcom/prismraw/camera/CameraEngine;)V

    .line 2468
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    :cond_1
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingNdkResult:Lcom/prismraw/camera/NdkCaptureSession$Frame;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->remosaicInputResult:Landroid/hardware/camera2/TotalCaptureResult;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->remosaicTimestamp:Ljava/lang/Long;

    invoke-static {p0}, Lcom/prismraw/camera/RawTransaction;->cancel(Lcom/prismraw/camera/CameraEngine;)V

    const/4 v1, 0x0

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->remosaicSubmitted:Z

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->captureStyle:Lcom/prismraw/camera/CaptureStyles$Shot;

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    return-void
.end method

.method private clearRawPreviewFrame()V
    .locals 4

    .line 2512
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    .line 2513
    :cond_0
    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewResult:Landroid/hardware/camera2/CaptureResult;

    .line 2514
    const-wide/16 v2, 0x0

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewTimestamp:J

    .line 2515
    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewGains:[F

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewBlack:[F

    .line 2516
    return-void
.end method

.method private clearVivoHdrMetering()V
    .locals 1

    .line 2471
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->closeImage()V

    .line 2472
    :cond_0
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    .line 2473
    return-void
.end method

.method private closeWorker()V
    .locals 6

    .line 2475
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->cancelOpenWait()V

    .line 2476
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->discardJsrSfBurst()V

    .line 2477
    const-string v0, "JSR \u62cd\u6444\u5df2\u4e2d\u6b62"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 2478
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearVivoHdrMetering()V

    .line 2479
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrCalibration:Lcom/prismraw/camera/VivoHdrTuning;

    .line 2480
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    if-eqz v1, :cond_0

    .line 2481
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    invoke-virtual {v1}, Lcom/prismraw/camera/VivoHdrBurst;->close()V

    .line 2482
    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    .line 2484
    :cond_0
    const/4 v1, 0x0

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrAvailable:Z

    .line 2485
    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->nightAvailable:Z

    .line 2486
    iget v2, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    add-int/lit8 v2, v2, 0x1

    iput v2, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->activeTexture:Landroid/graphics/SurfaceTexture;

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    const-string v2, "\u76f8\u673a\u8fd8\u672a\u5efa\u7acb RAW \u4f1a\u8bdd\u3002"

    iput-object v2, p0, Lcom/prismraw/camera/CameraEngine;->n7StreamProblem:Ljava/lang/String;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->publishingBurst:Z

    const-wide/16 v2, 0x0

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->latestCaptureTimestamp:J

    .line 2487
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearFocus()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusCrop:Landroid/graphics/Rect;

    .line 2488
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    if-eqz v4, :cond_1

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v5, p0, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    invoke-virtual {v4, v5}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 2489
    :cond_1
    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    .line 2490
    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfShutterAt:J

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->jsrSfMeteringTimeout:Ljava/lang/Runnable;

    invoke-virtual {v2, v3}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 2491
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    invoke-virtual {v2, v3}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearPending()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->repeatingUsedInstant5000K:Z

    .line 2492
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-eqz v1, :cond_2

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    invoke-virtual {v1}, Landroid/hardware/camera2/CameraCaptureSession;->close()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    :cond_2
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    if-eqz v1, :cond_3

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    invoke-virtual {v1}, Landroid/hardware/camera2/CameraDevice;->close()V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    :cond_3
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->releaseStreams()V

    .line 2493
    return-void
.end method

.method private configure(ILandroid/graphics/SurfaceTexture;IZ)V
    .locals 7

    .line 599
    const/4 v5, 0x1

    const/4 v6, 0x0

    move-object v0, p0

    move v1, p1

    move-object v2, p2

    move v3, p3

    move v4, p4

    invoke-direct/range {v0 .. v6}, Lcom/prismraw/camera/CameraEngine;->configure(ILandroid/graphics/SurfaceTexture;IZZZ)V

    .line 600
    return-void
.end method

.method private configure(ILandroid/graphics/SurfaceTexture;IZZZ)V
    .locals 27

    .line 604
    move-object/from16 v13, p0

    move/from16 v14, p1

    move-object/from16 v15, p2

    const-string v12, "JCam"

    const-string v11, "\u76f8\u673a\u4f1a\u8bdd\u5931\u8d25\uff1a"

    iget v1, v13, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-eq v14, v1, :cond_0

    return-void

    .line 605
    :cond_0
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->releaseStreams()V

    move/from16 v7, p3

    .line 606
    :goto_0
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    if-ge v7, v1, :cond_3

    iget-boolean v1, v13, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-eqz v1, :cond_1

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    .line 607
    invoke-interface {v1, v7}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraCatalog$Stream;

    invoke-virtual {v1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v1

    if-nez v1, :cond_2

    :cond_1
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    .line 608
    invoke-interface {v2, v7}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraCatalog$Stream;

    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-boolean v4, v13, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    invoke-static {v1, v2, v3, v4}, Lcom/prismraw/camera/CameraCatalog;->supportsSessionStream(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;Z)Z

    move-result v1

    if-eqz v1, :cond_2

    if-eqz p4, :cond_3

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    .line 609
    invoke-interface {v2, v7}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraCatalog$Stream;

    invoke-static {v1, v2}, Lcom/prismraw/camera/CameraCatalog;->supportsLogicalOutputs(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result v1

    if-nez v1, :cond_3

    :cond_2
    add-int/lit8 v7, v7, 0x1

    goto :goto_0

    .line 610
    :cond_3
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    const-string v10, "JCamCamera"

    const/4 v9, 0x0

    const/4 v8, 0x1

    if-lt v7, v1, :cond_6

    .line 611
    if-nez p4, :cond_4

    iget-boolean v1, v13, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v1, :cond_4

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v1, :cond_4

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-nez v1, :cond_4

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    .line 612
    invoke-interface {v1}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v1

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda6;

    invoke-direct {v2, v13}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda6;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    invoke-interface {v1, v2}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result v1

    if-eqz v1, :cond_4

    .line 614
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Physical outputs rejected, trying logical outputs on "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " for "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v10, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 615
    invoke-direct {v13, v14, v15, v9, v8}, Lcom/prismraw/camera/CameraEngine;->configure(ILandroid/graphics/SurfaceTexture;IZ)V

    .line 616
    return-void

    .line 618
    :cond_4
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-eqz v1, :cond_5

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    iget v1, v1, Lcom/prismraw/camera/CameraProfile;->sessionOpMode:I

    if-eqz v1, :cond_5

    .line 619
    const-string v1, "\u7cfb\u7edf\u672a\u786e\u8ba4\u652f\u6301\u6240\u9009\u5382\u5546\u4e13\u7528\u4f1a\u8bdd\u548c RAW \u6d41"

    invoke-direct {v13, v15, v1}, Lcom/prismraw/camera/CameraEngine;->routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    return-void

    .line 621
    :cond_5
    const-string v1, "\u8be5\u955c\u5934\u7684 RAW \u548c\u9884\u89c8\u7ec4\u5408\u4e0d\u53ef\u7528\uff0c\u8bf7\u5207\u6362\u4f20\u611f\u5668\u8f93\u51fa\u6216\u955c\u5934"

    invoke-direct {v13, v15, v1}, Lcom/prismraw/camera/CameraEngine;->routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    return-void

    .line 623
    :cond_6
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    invoke-interface {v1, v7}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    move-object v6, v1

    check-cast v6, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 624
    if-nez p4, :cond_7

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_7

    move/from16 v16, v8

    goto :goto_1

    :cond_7
    move/from16 v16, v9

    .line 626
    :goto_1
    const/16 v17, 0x0

    if-eqz p5, :cond_8

    if-nez p4, :cond_8

    iget-boolean v1, v13, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v1, :cond_8

    iget-boolean v1, v13, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    if-nez v1, :cond_8

    invoke-static {v13, v6}, Lcom/prismraw/camera/CameraPower;->previewFps(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraCatalog$Stream;)Landroid/util/Range;
    move-result-object v5
    if-nez v5, :goto_2

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    sget-object v2, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    if-ne v1, v2, :cond_8

    invoke-virtual {v6}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v1

    if-nez v1, :cond_8

    .line 627
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v1}, Lcom/prismraw/camera/CameraEngine;->motionCamStartupFps(Lcom/prismraw/camera/CameraEngine$Lens;)Landroid/util/Range;

    move-result-object v1

    move-object v5, v1

    goto :goto_2

    :cond_8
    move-object/from16 v5, v17

    .line 628
    :goto_2
    nop

    .line 629
    add-int/lit8 v18, v7, 0x1

    .line 630
    new-instance v19, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda7;

    move-object/from16 v1, v19

    move-object/from16 v2, p0

    move/from16 v3, p1

    move-object/from16 v4, p2

    move-object/from16 p3, v5

    move/from16 v5, v18

    move-object v14, v6

    move/from16 v6, p4

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda7;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/graphics/SurfaceTexture;IZ)V

    .line 632
    :try_start_0
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;
    :try_end_0
    .catch Ljava/lang/SecurityException; {:try_start_0 .. :try_end_0} :catch_10
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_0 .. :try_end_0} :catch_f
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_e

    :try_start_1
    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v1, :cond_9

    move-object/from16 v5, v17

    goto :goto_3

    :cond_9
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    iget-object v1, v1, Lcom/prismraw/camera/CameraProfile;->dualGain:Lcom/prismraw/camera/DualGainProfile;
    :try_end_1
    .catch Ljava/lang/SecurityException; {:try_start_1 .. :try_end_1} :catch_d
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1 .. :try_end_1} :catch_f
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_e

    move-object v5, v1

    .line 633
    :goto_3
    if-nez v5, :cond_a

    :try_start_2
    iget-boolean v1, v14, Lcom/prismraw/camera/CameraCatalog$Stream;->remosaic:Z
    :try_end_2
    .catch Ljava/lang/SecurityException; {:try_start_2 .. :try_end_2} :catch_2
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_2 .. :try_end_2} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_2} :catch_0

    if-eqz v1, :cond_b

    goto :goto_5

    .line 840
    :catch_0
    move-exception v0

    move-object v1, v0

    move-object v14, v12

    goto/16 :goto_1c

    .line 839
    :catch_1
    move-exception v0

    move-object v1, v0

    move-object/from16 v22, v11

    :goto_4
    const/4 v3, 0x3

    goto/16 :goto_1f

    .line 838
    :catch_2
    move-exception v0

    move-object v1, v0

    move-object v3, v11

    goto/16 :goto_20

    .line 633
    :cond_a
    :goto_5
    :try_start_3
    iget-boolean v1, v13, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v1, :cond_30

    .line 634
    :cond_b
    invoke-virtual {v14}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v1
    :try_end_3
    .catch Ljava/lang/SecurityException; {:try_start_3 .. :try_end_3} :catch_d
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_3 .. :try_end_3} :catch_f
    .catch Ljava/lang/RuntimeException; {:try_start_3 .. :try_end_3} :catch_e

    if-nez v1, :cond_c

    .line 635
    :try_start_4
    iget-object v1, v14, Lcom/prismraw/camera/CameraCatalog$Stream;->preview:Landroid/util/Size;

    invoke-virtual {v1}, Landroid/util/Size;->getWidth()I

    move-result v1

    iget-object v2, v14, Lcom/prismraw/camera/CameraCatalog$Stream;->preview:Landroid/util/Size;

    invoke-virtual {v2}, Landroid/util/Size;->getHeight()I

    move-result v2

    invoke-virtual {v15, v1, v2}, Landroid/graphics/SurfaceTexture;->setDefaultBufferSize(II)V

    .line 636
    new-instance v1, Landroid/view/Surface;

    invoke-direct {v1, v15}, Landroid/view/Surface;-><init>(Landroid/graphics/SurfaceTexture;)V

    iput-object v1, v13, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;
    :try_end_4
    .catch Ljava/lang/SecurityException; {:try_start_4 .. :try_end_4} :catch_2
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_4 .. :try_end_4} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_4 .. :try_end_4} :catch_0

    .line 638
    :cond_c
    :try_start_5
    iget-object v1, v14, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 639
    iget-boolean v2, v13, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z
    :try_end_5
    .catch Ljava/lang/SecurityException; {:try_start_5 .. :try_end_5} :catch_d
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_5 .. :try_end_5} :catch_f
    .catch Ljava/lang/RuntimeException; {:try_start_5 .. :try_end_5} :catch_e

    const/16 v3, 0x100

    if-eqz v2, :cond_11

    :try_start_6
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/hardware/camera2/params/StreamConfigurationMap;

    invoke-virtual {v1, v3}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(I)[Landroid/util/Size;

    move-result-object v1

    array-length v2, v1

    const-wide v20, 0x7fefffffffffffffL    # Double.MAX_VALUE

    move v4, v9

    :goto_6
    if-ge v4, v2, :cond_f

    aget-object v22, v1, v4

    invoke-virtual/range {v22 .. v22}, Landroid/util/Size;->getWidth()I

    move-result v3

    int-to-long v8, v3

    invoke-virtual/range {v22 .. v22}, Landroid/util/Size;->getHeight()I

    move-result v3

    move/from16 v23, v7

    int-to-long v6, v3

    mul-long/2addr v8, v6

    const-wide/32 v6, 0xf42400

    cmp-long v3, v8, v6

    if-lez v3, :cond_d

    move-object/from16 v24, v1

    move/from16 v25, v2

    goto :goto_7

    :cond_d
    invoke-virtual/range {v22 .. v22}, Landroid/util/Size;->getWidth()I

    move-result v3

    int-to-double v6, v3

    invoke-virtual/range {v22 .. v22}, Landroid/util/Size;->getHeight()I

    move-result v3

    move-object/from16 v24, v1

    move/from16 v25, v2

    int-to-double v1, v3

    div-double/2addr v6, v1

    const-wide v1, 0x3ff5555555555555L    # 1.3333333333333333

    div-double/2addr v6, v1

    invoke-static {v6, v7}, Ljava/lang/Math;->log(D)D

    move-result-wide v1

    invoke-static {v1, v2}, Ljava/lang/Math;->abs(D)D

    move-result-wide v1

    const-wide/high16 v6, 0x4024000000000000L    # 10.0

    mul-double/2addr v1, v6

    long-to-double v6, v8

    const-wide/high16 v8, 0x4168000000000000L    # 1.2582912E7

    div-double/2addr v6, v8

    invoke-static {v6, v7}, Ljava/lang/Math;->log(D)D

    move-result-wide v6

    invoke-static {v6, v7}, Ljava/lang/Math;->abs(D)D

    move-result-wide v6

    add-double/2addr v1, v6

    cmpg-double v3, v1, v20

    if-gez v3, :cond_e

    move-wide/from16 v20, v1

    move-object/from16 v17, v22

    :cond_e
    :goto_7
    add-int/lit8 v4, v4, 0x1

    move/from16 v7, v23

    move-object/from16 v1, v24

    move/from16 v2, v25

    const/16 v3, 0x100

    const/4 v8, 0x1

    const/4 v9, 0x0

    goto :goto_6

    :cond_f
    move/from16 v23, v7

    if-eqz v17, :cond_10

    goto :goto_8

    :cond_10
    new-instance v1, Ljava/lang/IllegalStateException;

    const-string v2, "\u955c\u5934\u672a\u5f00\u653e JPEG"

    invoke-direct {v1, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_6
    .catch Ljava/lang/SecurityException; {:try_start_6 .. :try_end_6} :catch_2
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_6 .. :try_end_6} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_6 .. :try_end_6} :catch_0

    :cond_11
    move/from16 v23, v7

    move-object/from16 v17, v1

    .line 640
    :goto_8
    nop

    .line 641
    :try_start_7
    invoke-virtual/range {v17 .. v17}, Landroid/util/Size;->getWidth()I

    move-result v1

    invoke-virtual/range {v17 .. v17}, Landroid/util/Size;->getHeight()I

    move-result v2

    iget-boolean v3, v13, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-eqz v3, :cond_12

    const/16 v3, 0x100

    goto :goto_9

    :cond_12
    iget v3, v14, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    .line 642
    :goto_9
    invoke-virtual {v14}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v4
    :try_end_7
    .catch Ljava/lang/SecurityException; {:try_start_7 .. :try_end_7} :catch_d
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_7 .. :try_end_7} :catch_f
    .catch Ljava/lang/RuntimeException; {:try_start_7 .. :try_end_7} :catch_e

    const/4 v9, 0x2

    if-eqz v4, :cond_13

    :try_start_8
    iget-boolean v4, v14, Lcom/prismraw/camera/CameraCatalog$Stream;->remosaic:Z
    :try_end_8
    .catch Ljava/lang/SecurityException; {:try_start_8 .. :try_end_8} :catch_2
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_8 .. :try_end_8} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_8 .. :try_end_8} :catch_0

    if-nez v4, :cond_13

    const/4 v4, 0x1

    goto :goto_a

    :cond_13
    move v4, v9

    .line 641
    :goto_a
    :try_start_9
    invoke-static {v1, v2, v3, v4}, Landroid/media/ImageReader;->newInstance(IIII)Landroid/media/ImageReader;

    move-result-object v1

    iput-object v1, v13, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    .line 643
    iget-object v8, v13, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    .line 644
    invoke-virtual {v14}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v1
    :try_end_9
    .catch Ljava/lang/SecurityException; {:try_start_9 .. :try_end_9} :catch_d
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_9 .. :try_end_9} :catch_f
    .catch Ljava/lang/RuntimeException; {:try_start_9 .. :try_end_9} :catch_e

    if-eqz v1, :cond_16

    .line 645
    :try_start_a
    new-instance v1, Lcom/prismraw/camera/RawViewfinder;

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v14, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-direct {v1, v2, v3}, Lcom/prismraw/camera/RawViewfinder;-><init>(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/util/Size;)V

    iput-object v1, v13, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    .line 646
    if-eqz p6, :cond_14

    .line 647
    const/16 v1, 0x23

    const/4 v2, 0x4

    const/16 v3, 0x280

    const/16 v4, 0x1e0

    invoke-static {v3, v4, v1, v2}, Landroid/media/ImageReader;->newInstance(IIII)Landroid/media/ImageReader;

    move-result-object v1

    iput-object v1, v13, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    .line 648
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda8;

    invoke-direct {v2, v13}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda8;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v1, v2, v3}, Landroid/media/ImageReader;->setOnImageAvailableListener(Landroid/media/ImageReader$OnImageAvailableListener;Landroid/os/Handler;)V

    .line 653
    :cond_14
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Configuring "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v2}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " with "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    .line 654
    if-eqz p6, :cond_15

    const-string v2, "RAW and discarded 640x480 YUV"

    goto :goto_b

    :cond_15
    const-string v2, "RAW only"

    :goto_b
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 653
    invoke-static {v10, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_a
    .catch Ljava/lang/SecurityException; {:try_start_a .. :try_end_a} :catch_2
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_a .. :try_end_a} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_a .. :try_end_a} :catch_0

    .line 656
    :cond_16
    :try_start_b
    new-instance v7, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda9;
    :try_end_b
    .catch Ljava/lang/SecurityException; {:try_start_b .. :try_end_b} :catch_d
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_b .. :try_end_b} :catch_f
    .catch Ljava/lang/RuntimeException; {:try_start_b .. :try_end_b} :catch_e

    move-object v1, v7

    move-object/from16 v2, p0

    move/from16 v3, p1

    move-object v4, v8

    move-object v6, v5

    move-object/from16 v5, p3

    move-object v15, v6

    move-object/from16 v6, p2

    move-object/from16 p5, v7

    move/from16 v7, v23

    move-object/from16 v20, v8

    move/from16 v8, p4

    move/from16 v9, p6

    move-object/from16 v26, v10

    move-object v10, v14

    move-object/from16 v21, v14

    move-object v14, v11

    move/from16 v11, v16

    move-object/from16 v22, v14

    move-object v14, v12

    move/from16 v12, v18

    :try_start_c
    invoke-direct/range {v1 .. v12}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda9;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/media/ImageReader;Landroid/util/Range;Landroid/graphics/SurfaceTexture;IZZLcom/prismraw/camera/CameraCatalog$Stream;ZI)V

    .line 668
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda10;

    move/from16 v11, p1

    move-object/from16 v12, v21

    invoke-direct {v2, v13, v11}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda10;-><init>(Lcom/prismraw/camera/CameraEngine;I)V

    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v1, v2, v3}, Landroid/media/ImageReader;->setOnImageAvailableListener(Landroid/media/ImageReader$OnImageAvailableListener;Landroid/os/Handler;)V
    :try_end_c
    .catch Ljava/lang/SecurityException; {:try_start_c .. :try_end_c} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_c .. :try_end_c} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_c .. :try_end_c} :catch_a

    .line 705
    if-eqz v15, :cond_17

    .line 706
    :try_start_d
    invoke-virtual/range {v17 .. v17}, Landroid/util/Size;->getWidth()I

    move-result v1

    invoke-virtual/range {v17 .. v17}, Landroid/util/Size;->getHeight()I

    move-result v2

    iget v3, v15, Lcom/prismraw/camera/DualGainProfile;->secondFormat:I

    const/4 v4, 0x2

    invoke-static {v1, v2, v3, v4}, Landroid/media/ImageReader;->newInstance(IIII)Landroid/media/ImageReader;

    move-result-object v1

    iput-object v1, v13, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    .line 707
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda11;

    invoke-direct {v2, v13, v11}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda11;-><init>(Lcom/prismraw/camera/CameraEngine;I)V

    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v1, v2, v3}, Landroid/media/ImageReader;->setOnImageAvailableListener(Landroid/media/ImageReader$OnImageAvailableListener;Landroid/os/Handler;)V
    :try_end_d
    .catch Ljava/lang/SecurityException; {:try_start_d .. :try_end_d} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_d .. :try_end_d} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_d .. :try_end_d} :catch_a

    goto :goto_c

    .line 839
    :catch_3
    move-exception v0

    move-object v1, v0

    goto/16 :goto_4

    .line 723
    :cond_17
    :goto_c
    :try_start_e
    new-instance v10, Lcom/prismraw/camera/CameraEngine$4;

    move-object v1, v10

    move-object/from16 v2, p0

    move/from16 v3, p1

    move-object/from16 v4, v20

    move/from16 v5, p4

    move-object v6, v12

    move-object/from16 v7, p2

    move-object/from16 v8, v17

    move-object/from16 v9, v19

    move-object v11, v10

    move-object/from16 v10, p5

    invoke-direct/range {v1 .. v10}, Lcom/prismraw/camera/CameraEngine$4;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/media/ImageReader;ZLcom/prismraw/camera/CameraCatalog$Stream;Landroid/graphics/SurfaceTexture;Landroid/util/Size;Ljava/lang/Runnable;Ljava/util/function/Consumer;)V

    .line 761
    invoke-virtual {v12}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v1
    :try_end_e
    .catch Ljava/lang/SecurityException; {:try_start_e .. :try_end_e} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_e .. :try_end_e} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_e .. :try_end_e} :catch_a

    if-nez v1, :cond_18

    if-nez v16, :cond_18

    :try_start_f
    iget-boolean v1, v12, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    if-nez v1, :cond_18

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-nez v1, :cond_18

    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v1, :cond_18

    move-object/from16 v1, p3

    if-nez v1, :cond_19

    .line 763
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v3}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v3

    filled-new-array {v2, v3}, [Landroid/view/Surface;

    move-result-object v2

    invoke-static {v2}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v2

    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v1, v2, v11, v3}, Landroid/hardware/camera2/CameraDevice;->createCaptureSession(Ljava/util/List;Landroid/hardware/camera2/CameraCaptureSession$StateCallback;Landroid/os/Handler;)V
    :try_end_f
    .catch Ljava/lang/SecurityException; {:try_start_f .. :try_end_f} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_f .. :try_end_f} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_f .. :try_end_f} :catch_a

    goto/16 :goto_15

    .line 761
    :cond_18
    move-object/from16 v1, p3

    .line 765
    :cond_19
    :try_start_10
    new-instance v2, Landroid/hardware/camera2/params/OutputConfiguration;

    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v3}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v3

    invoke-direct {v2, v3}, Landroid/hardware/camera2/params/OutputConfiguration;-><init>(Landroid/view/Surface;)V

    .line 766
    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V
    :try_end_10
    .catch Ljava/lang/SecurityException; {:try_start_10 .. :try_end_10} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_10 .. :try_end_10} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_10 .. :try_end_10} :catch_a

    .line 767
    if-eqz v16, :cond_1a

    :try_start_11
    iget-object v4, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v4, v4, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v2, v4}, Landroid/hardware/camera2/params/OutputConfiguration;->setPhysicalCameraId(Ljava/lang/String;)V
    :try_end_11
    .catch Ljava/lang/SecurityException; {:try_start_11 .. :try_end_11} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_11 .. :try_end_11} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_11 .. :try_end_11} :catch_a

    .line 768
    :cond_1a
    :try_start_12
    sget v4, Landroid/os/Build$VERSION;->SDK_INT:I
    :try_end_12
    .catch Ljava/lang/SecurityException; {:try_start_12 .. :try_end_12} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_12 .. :try_end_12} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_12 .. :try_end_12} :catch_a

    const/16 v5, 0x1f

    if-lt v4, v5, :cond_1b

    :try_start_13
    iget-boolean v4, v12, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    if-eqz v4, :cond_1b

    .line 769
    const/4 v4, 0x1

    invoke-virtual {v2, v4}, Landroid/hardware/camera2/params/OutputConfiguration;->addSensorPixelModeUsed(I)V
    :try_end_13
    .catch Ljava/lang/SecurityException; {:try_start_13 .. :try_end_13} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_13 .. :try_end_13} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_13 .. :try_end_13} :catch_a

    goto :goto_d

    .line 768
    :cond_1b
    const/4 v4, 0x1

    .line 771
    :goto_d
    :try_start_14
    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;
    :try_end_14
    .catch Ljava/lang/SecurityException; {:try_start_14 .. :try_end_14} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_14 .. :try_end_14} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_14 .. :try_end_14} :catch_a

    if-eqz v6, :cond_1e

    .line 772
    :try_start_15
    new-instance v6, Landroid/hardware/camera2/params/OutputConfiguration;

    iget-object v7, v13, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    invoke-direct {v6, v7}, Landroid/hardware/camera2/params/OutputConfiguration;-><init>(Landroid/view/Surface;)V

    .line 773
    if-eqz v16, :cond_1c

    iget-object v7, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v7, v7, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v6, v7}, Landroid/hardware/camera2/params/OutputConfiguration;->setPhysicalCameraId(Ljava/lang/String;)V

    .line 774
    :cond_1c
    iget-boolean v7, v12, Lcom/prismraw/camera/CameraCatalog$Stream;->previewInMaximumMode:Z

    if-eqz v7, :cond_1d

    .line 775
    const/4 v7, 0x0

    invoke-virtual {v6, v7}, Landroid/hardware/camera2/params/OutputConfiguration;->addSensorPixelModeUsed(I)V

    .line 776
    invoke-virtual {v6, v4}, Landroid/hardware/camera2/params/OutputConfiguration;->addSensorPixelModeUsed(I)V

    goto :goto_e

    .line 774
    :cond_1d
    const/4 v7, 0x0

    .line 778
    :goto_e
    invoke-interface {v3, v6}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_15
    .catch Ljava/lang/SecurityException; {:try_start_15 .. :try_end_15} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_15 .. :try_end_15} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_15 .. :try_end_15} :catch_a

    goto :goto_f

    .line 771
    :cond_1e
    const/4 v7, 0x0

    .line 780
    :goto_f
    :try_start_16
    invoke-interface {v3, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 781
    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;
    :try_end_16
    .catch Ljava/lang/SecurityException; {:try_start_16 .. :try_end_16} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_16 .. :try_end_16} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_16 .. :try_end_16} :catch_a

    if-eqz v2, :cond_20

    .line 782
    :try_start_17
    new-instance v2, Landroid/hardware/camera2/params/OutputConfiguration;

    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    invoke-virtual {v6}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v6

    invoke-direct {v2, v6}, Landroid/hardware/camera2/params/OutputConfiguration;-><init>(Landroid/view/Surface;)V

    .line 783
    if-eqz v16, :cond_1f

    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v6, v6, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v2, v6}, Landroid/hardware/camera2/params/OutputConfiguration;->setPhysicalCameraId(Ljava/lang/String;)V

    .line 784
    :cond_1f
    invoke-interface {v3, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_17
    .catch Ljava/lang/SecurityException; {:try_start_17 .. :try_end_17} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_17 .. :try_end_17} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_17 .. :try_end_17} :catch_a

    .line 786
    :cond_20
    :try_start_18
    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v2, v2, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v2, :cond_21

    move v9, v7

    goto :goto_10

    :cond_21
    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v2, v2, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    iget v9, v2, Lcom/prismraw/camera/CameraProfile;->sessionOpMode:I

    .line 787
    :goto_10
    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;
    :try_end_18
    .catch Ljava/lang/SecurityException; {:try_start_18 .. :try_end_18} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_18 .. :try_end_18} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_18 .. :try_end_18} :catch_a

    if-eqz v2, :cond_24

    .line 788
    :try_start_19
    new-instance v2, Landroid/hardware/camera2/params/OutputConfiguration;

    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    invoke-virtual {v6}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v6

    invoke-direct {v2, v6}, Landroid/hardware/camera2/params/OutputConfiguration;-><init>(Landroid/view/Surface;)V

    .line 789
    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v6, v6, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v8, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v8, v8, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v6, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-nez v6, :cond_22

    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v6, v6, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v2, v6}, Landroid/hardware/camera2/params/OutputConfiguration;->setPhysicalCameraId(Ljava/lang/String;)V

    .line 790
    :cond_22
    sget v6, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt v6, v5, :cond_23

    iget-boolean v5, v12, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    if-eqz v5, :cond_23

    .line 791
    invoke-virtual {v2, v4}, Landroid/hardware/camera2/params/OutputConfiguration;->addSensorPixelModeUsed(I)V

    .line 792
    :cond_23
    invoke-interface {v3, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_19
    .catch Ljava/lang/SecurityException; {:try_start_19 .. :try_end_19} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_19 .. :try_end_19} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_19 .. :try_end_19} :catch_a

    .line 794
    :cond_24
    :try_start_1a
    new-instance v2, Landroid/hardware/camera2/params/SessionConfiguration;

    new-instance v5, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda12;

    invoke-direct {v5, v13}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda12;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    invoke-direct {v2, v9, v3, v5, v11}, Landroid/hardware/camera2/params/SessionConfiguration;-><init>(ILjava/util/List;Ljava/util/concurrent/Executor;Landroid/hardware/camera2/CameraCaptureSession$StateCallback;)V

    .line 796
    iget-boolean v3, v12, Lcom/prismraw/camera/CameraCatalog$Stream;->remosaic:Z
    :try_end_1a
    .catch Ljava/lang/SecurityException; {:try_start_1a .. :try_end_1a} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1a .. :try_end_1a} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_1a .. :try_end_1a} :catch_a

    if-eqz v3, :cond_25

    :try_start_1b
    new-instance v3, Landroid/hardware/camera2/params/InputConfiguration;

    .line 797
    invoke-virtual/range {v17 .. v17}, Landroid/util/Size;->getWidth()I

    move-result v5

    invoke-virtual/range {v17 .. v17}, Landroid/util/Size;->getHeight()I

    move-result v6

    const/16 v8, 0x20

    invoke-direct {v3, v5, v6, v8}, Landroid/hardware/camera2/params/InputConfiguration;-><init>(III)V

    .line 796
    invoke-virtual {v2, v3}, Landroid/hardware/camera2/params/SessionConfiguration;->setInputConfiguration(Landroid/hardware/camera2/params/InputConfiguration;)V
    :try_end_1b
    .catch Ljava/lang/SecurityException; {:try_start_1b .. :try_end_1b} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1b .. :try_end_1b} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_1b .. :try_end_1b} :catch_a

    .line 799
    :cond_25
    if-eqz v1, :cond_26

    .line 800
    :try_start_1c
    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    invoke-virtual {v3, v4}, Landroid/hardware/camera2/CameraDevice;->createCaptureRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object v3

    .line 801
    sget-object v5, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_TARGET_FPS_RANGE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-virtual {v3, v5, v1}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 802
    invoke-virtual {v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroid/hardware/camera2/params/SessionConfiguration;->setSessionParameters(Landroid/hardware/camera2/CaptureRequest;)V

    .line 803
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Configuring RAW session "

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v5, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v5}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, " with startup FPS "

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    move-object/from16 v5, v26

    invoke-static {v5, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1c
    .catch Ljava/lang/IllegalArgumentException; {:try_start_1c .. :try_end_1c} :catch_4
    .catch Ljava/lang/IllegalStateException; {:try_start_1c .. :try_end_1c} :catch_4
    .catch Ljava/lang/SecurityException; {:try_start_1c .. :try_end_1c} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1c .. :try_end_1c} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_1c .. :try_end_1c} :catch_a

    goto :goto_11

    .line 810
    :catch_4
    move-exception v0

    move-object/from16 v6, p5

    move-object v2, v0

    const/4 v3, 0x3

    goto/16 :goto_19

    .line 804
    :cond_26
    move-object/from16 v5, v26

    :try_start_1d
    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v3, v3, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;
    :try_end_1d
    .catch Ljava/lang/IllegalArgumentException; {:try_start_1d .. :try_end_1d} :catch_8
    .catch Ljava/lang/IllegalStateException; {:try_start_1d .. :try_end_1d} :catch_8
    .catch Ljava/lang/SecurityException; {:try_start_1d .. :try_end_1d} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1d .. :try_end_1d} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_1d .. :try_end_1d} :catch_a

    if-nez v3, :cond_28

    :try_start_1e
    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v3, v3, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-eqz v3, :cond_27

    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v3, v3, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    invoke-virtual {v3}, Lcom/prismraw/camera/CameraProfile;->hasSessionParameters()Z

    move-result v3
    :try_end_1e
    .catch Ljava/lang/IllegalArgumentException; {:try_start_1e .. :try_end_1e} :catch_4
    .catch Ljava/lang/IllegalStateException; {:try_start_1e .. :try_end_1e} :catch_4
    .catch Ljava/lang/SecurityException; {:try_start_1e .. :try_end_1e} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1e .. :try_end_1e} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_1e .. :try_end_1e} :catch_a

    if-eqz v3, :cond_27

    goto :goto_12

    :cond_27
    :goto_11
    goto :goto_14

    .line 805
    :cond_28
    :goto_12
    :try_start_1f
    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    invoke-virtual {v3, v4}, Landroid/hardware/camera2/CameraDevice;->createCaptureRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object v3

    .line 806
    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v6, v6, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;
    :try_end_1f
    .catch Ljava/lang/IllegalArgumentException; {:try_start_1f .. :try_end_1f} :catch_8
    .catch Ljava/lang/IllegalStateException; {:try_start_1f .. :try_end_1f} :catch_8
    .catch Ljava/lang/SecurityException; {:try_start_1f .. :try_end_1f} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1f .. :try_end_1f} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_1f .. :try_end_1f} :catch_a

    if-eqz v6, :cond_29

    :try_start_20
    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v6, v6, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    iget-object v8, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-boolean v8, v8, Lcom/prismraw/camera/CameraEngine$Lens;->disableLoficForDcg:Z

    invoke-virtual {v6, v3, v8}, Lcom/prismraw/camera/VendorDcg;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;Z)V
    :try_end_20
    .catch Ljava/lang/IllegalArgumentException; {:try_start_20 .. :try_end_20} :catch_4
    .catch Ljava/lang/IllegalStateException; {:try_start_20 .. :try_end_20} :catch_4
    .catch Ljava/lang/SecurityException; {:try_start_20 .. :try_end_20} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_20 .. :try_end_20} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_20 .. :try_end_20} :catch_a

    goto :goto_13

    .line 807
    :cond_29
    :try_start_21
    iget-object v6, v13, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v6, v6, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    invoke-virtual {v6, v3, v4}, Lcom/prismraw/camera/CameraProfile;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;Z)V

    .line 808
    :goto_13
    invoke-virtual {v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroid/hardware/camera2/params/SessionConfiguration;->setSessionParameters(Landroid/hardware/camera2/CaptureRequest;)V
    :try_end_21
    .catch Ljava/lang/IllegalArgumentException; {:try_start_21 .. :try_end_21} :catch_8
    .catch Ljava/lang/IllegalStateException; {:try_start_21 .. :try_end_21} :catch_8
    .catch Ljava/lang/SecurityException; {:try_start_21 .. :try_end_21} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_21 .. :try_end_21} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_21 .. :try_end_21} :catch_a

    .line 814
    :goto_14
    nop

    .line 815
    if-nez v9, :cond_2a

    if-eqz v15, :cond_2b

    :cond_2a
    :try_start_22
    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    invoke-virtual {v3, v2}, Landroid/hardware/camera2/CameraDevice;->isSessionConfigurationSupported(Landroid/hardware/camera2/params/SessionConfiguration;)Z

    move-result v3
    :try_end_22
    .catch Ljava/lang/SecurityException; {:try_start_22 .. :try_end_22} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_22 .. :try_end_22} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_22 .. :try_end_22} :catch_a

    if-nez v3, :cond_2b

    .line 816
    :try_start_23
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Camera2 rejected requested session for "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " / "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v14, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 817
    invoke-interface/range {v19 .. v19}, Ljava/lang/Runnable;->run()V
    :try_end_23
    .catch Ljava/lang/SecurityException; {:try_start_23 .. :try_end_23} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_23 .. :try_end_23} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_23 .. :try_end_23} :catch_a

    .line 818
    return-void

    .line 821
    :cond_2b
    :try_start_24
    iget-object v3, v13, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;
    :try_end_24
    .catch Ljava/lang/IllegalArgumentException; {:try_start_24 .. :try_end_24} :catch_7
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_24 .. :try_end_24} :catch_6
    .catch Ljava/lang/SecurityException; {:try_start_24 .. :try_end_24} :catch_c
    .catch Ljava/lang/RuntimeException; {:try_start_24 .. :try_end_24} :catch_a

    :try_start_25
    invoke-virtual {v3, v2}, Landroid/hardware/camera2/CameraDevice;->createCaptureSession(Landroid/hardware/camera2/params/SessionConfiguration;)V
    :try_end_25
    .catch Ljava/lang/IllegalArgumentException; {:try_start_25 .. :try_end_25} :catch_5
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_25 .. :try_end_25} :catch_6
    .catch Ljava/lang/SecurityException; {:try_start_25 .. :try_end_25} :catch_c
    .catch Ljava/lang/RuntimeException; {:try_start_25 .. :try_end_25} :catch_a

    .line 831
    nop

    .line 833
    :goto_15
    :try_start_26
    iget-object v1, v13, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda13;

    move/from16 v3, p1

    move-object/from16 v6, p5

    move-object/from16 v4, v20

    invoke-direct {v2, v13, v3, v4, v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda13;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/media/ImageReader;Ljava/util/function/Consumer;)V

    const-wide/16 v3, 0xfa0

    invoke-virtual {v1, v2, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    goto/16 :goto_21

    .line 822
    :catch_5
    move-exception v0

    move-object/from16 v6, p5

    move-object v1, v0

    const/4 v3, 0x3

    goto :goto_18

    .line 826
    :catch_6
    move-exception v0

    move-object/from16 v6, p5

    move-object v2, v0

    .line 827
    if-nez v1, :cond_2d

    invoke-virtual {v12}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v1
    :try_end_26
    .catch Ljava/lang/SecurityException; {:try_start_26 .. :try_end_26} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_26 .. :try_end_26} :catch_3
    .catch Ljava/lang/RuntimeException; {:try_start_26 .. :try_end_26} :catch_a

    if-eqz v1, :cond_2c

    goto :goto_16

    :cond_2c
    const/4 v3, 0x3

    goto :goto_17

    .line 828
    :cond_2d
    :goto_16
    :try_start_27
    invoke-virtual {v2}, Landroid/hardware/camera2/CameraAccessException;->getReason()I

    move-result v1
    :try_end_27
    .catch Ljava/lang/SecurityException; {:try_start_27 .. :try_end_27} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_27 .. :try_end_27} :catch_9
    .catch Ljava/lang/RuntimeException; {:try_start_27 .. :try_end_27} :catch_a

    const/4 v3, 0x3

    if-ne v1, v3, :cond_2e

    .line 829
    :try_start_28
    invoke-static {v7}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-interface {v6, v1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 830
    return-void

    .line 828
    :cond_2e
    :goto_17
    throw v2

    .line 822
    :catch_7
    move-exception v0

    move-object/from16 v6, p5

    const/4 v3, 0x3

    move-object v1, v0

    .line 823
    :goto_18
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "Camera2 rejected session for "

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v7, v13, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v7}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v5, v2, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 824
    invoke-static {v4}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-interface {v6, v1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 825
    return-void

    .line 810
    :catch_8
    move-exception v0

    move-object/from16 v6, p5

    const/4 v3, 0x3

    move-object v2, v0

    .line 811
    :goto_19
    if-eqz v1, :cond_2f

    .line 812
    invoke-static {v7}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-interface {v6, v1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 813
    return-void

    .line 811
    :cond_2f
    throw v2

    .line 839
    :catch_9
    move-exception v0

    goto :goto_1d

    .line 633
    :cond_30
    move-object/from16 v22, v11

    move-object v14, v12

    const/4 v3, 0x3

    new-instance v1, Ljava/lang/IllegalStateException;

    const-string v2, "\u8be5\u914d\u7f6e\u4ec5\u652f\u6301 RAW"

    invoke-direct {v1, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_28
    .catch Ljava/lang/SecurityException; {:try_start_28 .. :try_end_28} :catch_c
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_28 .. :try_end_28} :catch_b
    .catch Ljava/lang/RuntimeException; {:try_start_28 .. :try_end_28} :catch_a

    .line 840
    :catch_a
    move-exception v0

    goto :goto_1b

    .line 839
    :catch_b
    move-exception v0

    goto :goto_1e

    .line 838
    :catch_c
    move-exception v0

    goto :goto_1a

    :catch_d
    move-exception v0

    move-object/from16 v22, v11

    :goto_1a
    move-object v1, v0

    move-object/from16 v3, v22

    goto :goto_20

    .line 840
    :catch_e
    move-exception v0

    move-object v14, v12

    :goto_1b
    move-object v1, v0

    :goto_1c
    const-string v2, "Camera2 stream combination rejected"

    invoke-static {v14, v2, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    invoke-interface/range {v19 .. v19}, Ljava/lang/Runnable;->run()V

    goto :goto_22

    .line 839
    :catch_f
    move-exception v0

    move-object/from16 v22, v11

    :goto_1d
    const/4 v3, 0x3

    :goto_1e
    move-object v1, v0

    :goto_1f
    invoke-virtual {v1}, Landroid/hardware/camera2/CameraAccessException;->getReason()I

    move-result v2

    if-ne v2, v3, :cond_31

    invoke-interface/range {v19 .. v19}, Ljava/lang/Runnable;->run()V

    goto :goto_21

    :cond_31
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    move-object/from16 v3, v22

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v1}, Landroid/hardware/camera2/CameraAccessException;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v13, v1}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    goto :goto_21

    .line 838
    :catch_10
    move-exception v0

    move-object v3, v11

    move-object v1, v0

    :goto_20
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v1}, Ljava/lang/SecurityException;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v13, v1}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    .line 840
    :goto_21
    nop

    .line 841
    :goto_22
    return-void
.end method

.method private createRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/hardware/camera2/CameraAccessException;
        }
    .end annotation

    .line 944
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->physicalRequestKeys:Ljava/util/Set;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/VendorDcg;->hasPhysicalSettings(Ljava/util/Set;)Z

    move-result v0

    if-nez v0, :cond_1

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->physicalRequestKeys:Ljava/util/Set;

    .line 945
    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraProfile;->hasPhysicalParameters(Ljava/util/Set;)Z

    move-result v0

    if-eqz v0, :cond_2

    .line 946
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-static {v1}, Ljava/util/Collections;->singleton(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v1

    invoke-virtual {v0, p1, v1}, Landroid/hardware/camera2/CameraDevice;->createCaptureRequest(ILjava/util/Set;)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object p1

    return-object p1

    .line 948
    :cond_2
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    invoke-virtual {v0, p1}, Landroid/hardware/camera2/CameraDevice;->createCaptureRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object p1

    return-object p1
.end method

.method private developSingle(Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;Ljava/lang/String;D)V
    .locals 10

    .line 2400
    if-eqz p3, :cond_0

    .line 2402
    :try_start_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-object v1, p1, Lcom/prismraw/camera/RawStore$Saved;->uri:Landroid/net/Uri;

    iget-object v2, p1, Lcom/prismraw/camera/RawStore$Saved;->metadata:Lorg/json/JSONObject;

    invoke-static {v0, v1, p3, v2}, Lcom/prismraw/camera/InstantService;->enqueueCapture(Landroid/content/Context;Landroid/net/Uri;Ljava/lang/String;Lorg/json/JSONObject;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 2403
    return-void

    .line 2404
    :catch_0
    move-exception p3

    .line 2405
    const-string v0, "JCamCapture"

    const-string v1, "\u4e00\u77ac\u672a\u542f\u52a8\uff0c\u4f7f\u7528\u5355\u5e27\u663e\u5f71"

    invoke-static {v0, v1, p3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 2406
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-virtual {p3}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p3

    invoke-interface {v0, p3}, Lcom/prismraw/camera/CameraEngine$Listener;->singleJpegFinished(Ljava/lang/String;)V

    .line 2409
    :cond_0
    iget p3, p2, Lcom/prismraw/camera/CaptureStyles$Shot;->style:I

    const/16 v0, 0x9

    if-ne p3, v0, :cond_1

    .line 2410
    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-object v0, p1, Lcom/prismraw/camera/RawStore$Saved;->uri:Landroid/net/Uri;

    iget-object v1, p1, Lcom/prismraw/camera/RawStore$Saved;->name:Ljava/lang/String;

    const-string v2, "jtl"

    iget-object v3, p2, Lcom/prismraw/camera/CaptureStyles$Shot;->jtlProfile:Ljava/lang/String;

    invoke-static {p3, v0, v1, v2, v3}, Lcom/prismraw/camera/DevelopQueue;->captured(Landroid/content/Context;Landroid/net/Uri;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 2412
    :cond_1
    invoke-static {p1}, Lcom/prismraw/camera/DngFirst;->notice(Lcom/prismraw/camera/RawStore$Saved;)Ljava/lang/String;
    move-result-object v0
    if-eqz v0, :render_single_jpeg
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;
    invoke-interface {v1, v0}, Lcom/prismraw/camera/CameraEngine$Listener;->singleJpegFinished(Ljava/lang/String;)V
    return-void

    :render_single_jpeg
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-virtual {p2}, Lcom/prismraw/camera/CaptureStyles$Shot;->jpegRecipe()Lcom/prismraw/camera/EditRecipe;

    move-result-object v6

    new-instance v9, Lcom/prismraw/camera/CameraEngine$11;

    invoke-direct {v9, p0}, Lcom/prismraw/camera/CameraEngine$11;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    move-object v5, p1

    move-wide v7, p4

    invoke-static/range {v4 .. v9}, Lcom/prismraw/camera/RawRenderPipeline;->exportCaptureJpeg(Landroid/content/Context;Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/EditRecipe;DLcom/prismraw/camera/RenderPipeline$Callback;)V

    .line 2416
    return-void
.end method

.method private directAlternative(Lcom/prismraw/camera/CameraEngine$Lens;)Lcom/prismraw/camera/CameraEngine$Lens;
    .locals 5
    # A flash selection must never retry through another Camera2 owner.
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->power:Lcom/prismraw/camera/CameraPower;
    iget-boolean v0, v0, Lcom/prismraw/camera/CameraPower;->flashPinned:Z
    if-eqz v0, :allow_route_retry
    const/4 v0, 0x0
    return-object v0
    :allow_route_retry


    .line 573
    iget-object v0, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_3

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v0, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v0, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-eqz v0, :cond_0

    goto :goto_1

    .line 574
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_2

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 575
    iget-object v3, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v4, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    iget-object v3, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v4, v2, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->attemptedRoutes:Ljava/util/Set;

    .line 576
    invoke-interface {v3, v2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_1

    iget-object v3, v2, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    .line 577
    invoke-interface {v3}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v3

    new-instance v4, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda38;

    invoke-direct {v4, p0, v2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda38;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraEngine$Lens;)V

    invoke-interface {v3, v4}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result v3

    if-eqz v3, :cond_1

    .line 578
    return-object v2

    .line 579
    :cond_1
    goto :goto_0

    .line 580
    :cond_2
    return-object v1

    .line 573
    :cond_3
    :goto_1
    return-object v1
.end method

.method private discardJsrSfBurst()V
    .locals 2

    .line 2459
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    .line 2460
    if-nez v0, :cond_0

    return-void

    .line 2461
    :cond_0
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    .line 2462
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-eqz v1, :cond_1

    .line 2463
    :try_start_0
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    invoke-virtual {v1}, Landroid/hardware/camera2/CameraCaptureSession;->abortCaptures()V
    :try_end_0
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v1

    .line 2465
    :cond_1
    :goto_0
    invoke-virtual {v0}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 2466
    return-void
.end method

.method private discover()V
    .locals 27
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 225
    move-object/from16 v0, p0

    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "model"

    sget-object v3, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "device"

    sget-object v3, Landroid/os/Build;->DEVICE:Ljava/lang/String;

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "manufacturer"

    sget-object v3, Landroid/os/Build;->MANUFACTURER:Ljava/lang/String;

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "sdk"

    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 226
    new-instance v2, Lorg/json/JSONArray;

    invoke-direct {v2}, Lorg/json/JSONArray;-><init>()V

    .line 227
    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    iget-object v4, v0, Lcom/prismraw/camera/CameraEngine;->manager:Landroid/hardware/camera2/CameraManager;

    iget-boolean v5, v0, Lcom/prismraw/camera/CameraEngine;->safeModeLensEnumeration:Z

    invoke-static {v5, v4, v2}, Lcom/prismraw/camera/CameraSafeMode;->discover(ZLandroid/hardware/camera2/CameraManager;Lorg/json/JSONArray;)Ljava/util/ArrayList;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/util/ArrayList;->addAll(Ljava/util/Collection;)Z

    .line 228
    new-instance v3, Lorg/json/JSONArray;

    iget-object v4, v0, Lcom/prismraw/camera/CameraEngine;->manager:Landroid/hardware/camera2/CameraManager;

    invoke-virtual {v4}, Landroid/hardware/camera2/CameraManager;->getCameraIdList()[Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v4

    invoke-direct {v3, v4}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    const-string v4, "listedCameraIds"

    invoke-virtual {v1, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 229
    new-instance v3, Lorg/json/JSONArray;

    new-instance v5, Ljava/util/TreeSet;

    iget-object v6, v0, Lcom/prismraw/camera/CameraEngine;->logicalOnlyCameras:Ljava/util/Set;

    invoke-direct {v5, v6}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    invoke-direct {v3, v5}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    const-string v5, "logicalOnlyCameras"

    invoke-virtual {v1, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 230
    const-string v3, "cameras"

    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    const-string v6, "capabilities.json"

    invoke-static {v3, v6, v1}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V

    .line 231
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "device="

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    sget-object v6, Landroid/os/Build;->DEVICE:Ljava/lang/String;

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, " model="

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    sget-object v6, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, " sdk="

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    sget v6, Landroid/os/Build$VERSION;->SDK_INT:I

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, " build="

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    sget-object v6, Landroid/os/Build$VERSION;->INCREMENTAL:Ljava/lang/String;

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, " listedCameraIds="

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    .line 232
    invoke-virtual {v1, v4}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " logicalOnlyCameras="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    .line 233
    invoke-virtual {v1, v5}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v1

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 234
    const-string v3, "JCamCapabilities"

    invoke-static {v3, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 235
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 236
    const/4 v1, 0x0

    move v5, v1

    :goto_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-ge v5, v6, :cond_4

    .line 237
    invoke-virtual {v2, v5}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    .line 238
    new-instance v7, Lorg/json/JSONObject;

    invoke-direct {v7}, Lorg/json/JSONObject;-><init>()V

    .line 239
    const-string v25, "motionCamPreviewSupportsDisplay"

    const-string v26, "hasPrivatePreview"

    const-string v8, "id"

    const-string v9, "openId"

    const-string v10, "listedOwner"

    const-string v11, "equivalentMm"

    const-string v12, "groupFocalLengthMm"

    const-string v13, "cfa"

    const-string v14, "rawStreams"

    const-string v15, "physicalCameraIds"

    const-string v16, "excluded"

    const-string v17, "advertisedRaw"

    const-string v18, "metadataBackend"

    const-string v19, "ndkCharacteristics"

    const-string v20, "ndkListedOwner"

    const-string v21, "ndkPhysicalIds"

    const-string v22, "ndkRaw"

    const-string v23, "ndkPreviewFormats"

    const-string v24, "motionCamYuvPreviewForFirstRaw"

    filled-new-array/range {v8 .. v26}, [Ljava/lang/String;

    move-result-object v8

    move v9, v1

    :goto_1
    const/16 v10, 0x13

    if-ge v9, v10, :cond_1

    aget-object v10, v8, v9

    .line 243
    invoke-virtual {v6, v10}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v11

    if-eqz v11, :cond_0

    invoke-virtual {v6, v10}, Lorg/json/JSONObject;->get(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v11

    invoke-virtual {v7, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 239
    :cond_0
    add-int/lit8 v9, v9, 0x1

    goto :goto_1

    .line 245
    :cond_1
    const/16 v8, 0xa

    invoke-virtual {v4, v8}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    .line 246
    const-string v8, "reportedDcgWords"

    const-string v9, "loficSessionRequest"

    const-string v10, "route"

    const-string v11, "hardwareRemosaic"

    const-string v12, "dcgWords"

    filled-new-array {v10, v11, v12, v8, v9}, [Ljava/lang/String;

    move-result-object v8

    move v9, v1

    :goto_2
    const/4 v10, 0x5

    if-ge v9, v10, :cond_3

    aget-object v10, v8, v9

    .line 247
    invoke-virtual {v6, v10}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v11

    if-eqz v11, :cond_2

    invoke-virtual {v6, v10}, Lorg/json/JSONObject;->get(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v11

    invoke-virtual {v7, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 246
    :cond_2
    add-int/lit8 v9, v9, 0x1

    goto :goto_2

    .line 249
    :cond_3
    invoke-virtual {v7}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-static {v3, v6}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 236
    add-int/lit8 v5, v5, 0x1

    goto/16 :goto_0

    .line 251
    :cond_4
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/prismraw/camera/CameraEngine;->lensDiagnostics:Ljava/lang/String;

    .line 252
    return-void
.end method

.method private failCapture(Ljava/lang/String;)V
    .locals 3
    invoke-static {p0, p1}, Lcom/prismraw/camera/Processing;->failed(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V

    .line 2425
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->discardJsrSfBurst()V

    .line 2426
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 2427
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearVivoHdrMetering()V

    .line 2428
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    if-eqz v0, :cond_0

    .line 2429
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    .line 2430
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    .line 2431
    :try_start_0
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    invoke-virtual {v1}, Landroid/hardware/camera2/CameraCaptureSession;->abortCaptures()V
    :try_end_0
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v1

    .line 2432
    :goto_0
    const/4 v1, 0x1

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2433
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->burstWriter:Ljava/util/concurrent/ExecutorService;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda72;

    invoke-direct {v2, p0, v0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda72;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/VivoHdrBurst;)V

    invoke-interface {v1, v2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 2445
    :cond_0
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->remosaicSubmitted:Z

    .line 2446
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    invoke-virtual {v1, v2}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearPending()V

    .line 2447
    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->activeTexture:Landroid/graphics/SurfaceTexture;

    if-eqz v0, :cond_1

    .line 2449
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->activeTexture:Landroid/graphics/SurfaceTexture;

    .line 2450
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 2451
    invoke-direct {p0, v1, v0}, Lcom/prismraw/camera/CameraEngine;->openWorker(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    .line 2452
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, "\uff0c\u6b63\u5728\u91cd\u65b0\u8fde\u63a5\u76f8\u673a"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 2453
    return-void

    .line 2455
    :cond_1
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 2456
    return-void
.end method

.method private failN7Capture(Ljava/lang/String;)V
    .locals 3

    .line 1846
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->n7CapturePending:Z

    if-nez v0, :cond_0

    return-void

    .line 1847
    :cond_0
    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->n7CapturePending:Z

    .line 1848
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u62cd\u6444\u5931\u8d25  "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->finish(Ljava/lang/String;Ljava/lang/Throwable;)V

    .line 1849
    iput-object v2, p0, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    .line 1850
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda42;

    invoke-direct {v1, p0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda42;-><init>(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1851
    return-void
.end method

.method private fallbackNdkToJava(ILandroid/graphics/SurfaceTexture;)V
    .locals 1

    .line 471
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_2

    iget p1, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-eq p1, v0, :cond_0

    goto :goto_0

    .line 472
    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->cancelOpenWait()V

    .line 473
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    invoke-virtual {p1, v0}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 474
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearFocus()V

    .line 475
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    .line 476
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearPending()V

    .line 477
    const/4 p1, 0x0

    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    .line 478
    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    .line 479
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->releaseStreams()V

    .line 480
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v0

    if-nez v0, :cond_1

    .line 481
    const-string p1, "\u955c\u5934\u539f\u751f\u4f1a\u8bdd\u672a\u8fd4\u56de\u6709\u6548\u7ed3\u679c"

    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/CameraEngine;->routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    .line 482
    return-void

    .line 484
    :cond_1
    const-string v0, "\u6b63\u5728\u91cd\u65b0\u8fde\u63a5\u76f8\u673a"

    invoke-direct {p0, v0, p1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 485
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    invoke-direct {p0, p1, p2, v0}, Lcom/prismraw/camera/CameraEngine;->openJava(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;I)V

    .line 486
    return-void

    .line 471
    :cond_2
    :goto_0
    return-void
.end method

.method private finishJsrSfIfReady()V
    .locals 9

    .line 2049
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    .line 2050
    if-eqz v2, :cond_2

    iget v0, v2, Lcom/prismraw/camera/JsrSfBurst;->received:I

    iget-object v1, v2, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v1, v1

    if-eq v0, v1, :cond_0

    goto :goto_0

    .line 2051
    :cond_0
    const/4 v0, 0x0

    invoke-static {p0}, Lcom/prismraw/camera/RawTransaction;->cancel(Lcom/prismraw/camera/CameraEngine;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    .line 2052
    iget-boolean v1, v2, Lcom/prismraw/camera/JsrSfBurst;->n7:Z

    const/4 v3, 0x1

    xor-int/2addr v1, v3

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->publishingBurst:Z

    .line 2053
    iput-boolean v3, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2054
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    invoke-virtual {v1, v3}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 2055
    iget v6, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    .line 2056
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v4

    .line 2057
    iget-boolean v1, v2, Lcom/prismraw/camera/JsrSfBurst;->n7:Z

    const/4 v3, 0x0

    if-eqz v1, :cond_1

    .line 2058
    iput-boolean v3, p0, Lcom/prismraw/camera/CameraEngine;->n7CapturePending:Z

    .line 2059
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;
    invoke-virtual {v1}, Lcom/prismraw/camera/N7CaptureDiagnostics;->queued()V

    .line 2060
    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    .line 2061
    iput-boolean v3, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    .line 2062
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v3, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda36;

    invoke-direct {v3, p0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda36;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    invoke-virtual {v0, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 2063
    const-string v0, "\u51c6\u5907\u5c31\u7eea"

    iget-boolean v3, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, v0, v3}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 2064
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 2065
    invoke-direct {p0, v2, v4, v5, v1}, Lcom/prismraw/camera/CameraEngine;->writeN7Burst(Lcom/prismraw/camera/JsrSfBurst;JLcom/prismraw/camera/N7CaptureDiagnostics;)V

    .line 2066
    return-void

    .line 2068
    :cond_1
    nop

    .line 2069
    const-string v0, "JSR-SF \u6b63\u5728\u5408\u6210 RAW"

    invoke-direct {p0, v0, v3}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 2070
    iget-object v7, p0, Lcom/prismraw/camera/CameraEngine;->burstWriter:Ljava/util/concurrent/ExecutorService;

    new-instance v8, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda37;

    const-string v3, "JCamJsrSf"

    move-object v0, v8

    move-object v1, p0

    invoke-direct/range {v0 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda37;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/JsrSfBurst;Ljava/lang/String;JI)V

    invoke-interface {v7, v8}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 2121
    return-void

    .line 2050
    :cond_2
    :goto_0
    return-void
.end method

.method private finishN7Metering(Landroid/hardware/camera2/CameraCaptureSession;JDZI)V
    .locals 8

    .line 1925
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1926
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    .line 1927
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-ne v0, p1, :cond_0

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->canStartExposure()Z

    move-result p1

    if-eqz p1, :cond_0

    .line 1928
    new-instance p1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda21;

    move-object v0, p1

    move-object v1, p0

    move-wide v2, p2

    move v4, p6

    move v5, p7

    move-wide v6, p4

    invoke-direct/range {v0 .. v7}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda21;-><init>(Lcom/prismraw/camera/CameraEngine;JZID)V

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->captureAfterFocus(Ljava/lang/Runnable;)V

    goto :goto_0

    .line 1929
    :cond_0
    const-string p1, "JSR \u6d4b\u5149\u4e2d\u65ad\uff0c\u8bf7\u91cd\u8bd5"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 1930
    :goto_0
    return-void
.end method

.method private finishTapFocus(Z)V
    .locals 6

    .line 1264
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    .line 1265
    if-eqz v0, :cond_2

    iget-boolean v1, v0, Lcom/prismraw/camera/CameraEngine$TapFocus;->scanning:Z

    if-nez v1, :cond_0

    goto :goto_0

    .line 1266
    :cond_0
    const/4 v1, 0x0

    iput-boolean v1, v0, Lcom/prismraw/camera/CameraEngine$TapFocus;->scanning:Z

    .line 1267
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->focusTimeout:Ljava/lang/Runnable;

    invoke-virtual {v1, v2}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1268
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda70;

    invoke-direct {v2, v0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda70;-><init>(Lcom/prismraw/camera/CameraEngine$TapFocus;Z)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1269
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "RESULT lens="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " focused="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " distance="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget v2, p0, Lcom/prismraw/camera/CameraEngine;->observedFocus:F

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " state="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine$TapFocus;->lastState:Ljava/lang/Integer;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " elapsedMs="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    .line 1270
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    iget-wide v4, v0, Lcom/prismraw/camera/CameraEngine$TapFocus;->startedAt:J

    sub-long/2addr v2, v4

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 1269
    const-string v1, "JCamFocus"

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1271
    if-nez p1, :cond_1

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->restorePreviewFocus()V

    .line 1272
    :cond_1
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->runShotAfterFocus()V

    .line 1273
    return-void

    .line 1265
    :cond_2
    :goto_0
    return-void
.end method

.method private finishVivoHdrIfReady()V
    .locals 5

    .line 1790
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    .line 1791
    if-eqz v0, :cond_1

    iget v1, v0, Lcom/prismraw/camera/VivoHdrBurst;->received:I

    iget-object v2, v0, Lcom/prismraw/camera/VivoHdrBurst;->frames:[Lcom/prismraw/camera/VivoHdrBurst$Frame;

    array-length v2, v2

    if-eq v1, v2, :cond_0

    goto :goto_0

    .line 1792
    :cond_0
    iget-boolean v1, v0, Lcom/prismraw/camera/VivoHdrBurst;->superRaw:Z

    iget-boolean v2, v0, Lcom/prismraw/camera/VivoHdrBurst;->night:Z

    invoke-static {v1, v2}, Lcom/prismraw/camera/VivoHdrBurst;->modeName(ZZ)Ljava/lang/String;

    move-result-object v1

    .line 1793
    const/4 v2, 0x0

    iput-object v2, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    .line 1794
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    invoke-virtual {v2, v3}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1795
    const/4 v2, 0x0

    iput-boolean v2, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    .line 1796
    const/4 v2, 0x1

    iput-boolean v2, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 1797
    iget v2, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    .line 1798
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " \u540e\u53f0\u5408\u6210 RAW"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, v3, v4}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1799
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 1800
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->burstWriter:Ljava/util/concurrent/ExecutorService;

    new-instance v4, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda58;

    invoke-direct {v4, p0, v0, v1, v2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda58;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/VivoHdrBurst;Ljava/lang/String;I)V

    invoke-interface {v3, v4}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 1826
    return-void

    .line 1791
    :cond_1
    :goto_0
    return-void
.end method

.method private finishVivoHdrMetering()V
    .locals 22

    .line 1637
    move-object/from16 v14, p0

    iget-object v0, v14, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    .line 1638
    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->image:Landroid/media/Image;

    if-eqz v1, :cond_9

    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->result:Landroid/hardware/camera2/CaptureResult;

    if-nez v1, :cond_0

    goto/16 :goto_5

    .line 1639
    :cond_0
    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->result:Landroid/hardware/camera2/CaptureResult;

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_TIMESTAMP:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v1, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Long;

    .line 1640
    if-eqz v1, :cond_8

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v2

    iget-wide v4, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->discardThrough:J

    cmp-long v2, v2, v4

    if-gtz v2, :cond_1

    goto/16 :goto_4

    .line 1644
    :cond_1
    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->image:Landroid/media/Image;

    invoke-virtual {v2}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v2

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v4

    cmp-long v2, v2, v4

    if-eqz v2, :cond_2

    .line 1645
    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->closeImage()V

    .line 1646
    return-void

    .line 1648
    :cond_2
    iget-object v2, v14, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v3, v14, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    invoke-virtual {v2, v3}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1649
    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->result:Landroid/hardware/camera2/CaptureResult;

    .line 1650
    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Long;

    .line 1651
    sget-object v4, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v4}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/Integer;

    .line 1652
    if-eqz v3, :cond_7

    if-eqz v4, :cond_7

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v5

    const-wide/16 v7, 0x0

    cmp-long v5, v5, v7

    if-lez v5, :cond_7

    invoke-virtual {v4}, Ljava/lang/Integer;->intValue()I

    move-result v5

    if-gtz v5, :cond_3

    goto/16 :goto_3

    .line 1656
    :cond_3
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v5

    .line 1658
    :try_start_0
    iget-object v7, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->image:Landroid/media/Image;

    iget-object v8, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v8, v8, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    invoke-static {v7, v8, v2}, Lcom/prismraw/camera/VivoHdrMeter;->sample(Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;)Lcom/prismraw/camera/VivoHdrMeter$Stats;

    move-result-object v16

    .line 1659
    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->closeImage()V

    .line 1660
    iget-object v7, v14, Lcom/prismraw/camera/CameraEngine;->vivoHdrCalibration:Lcom/prismraw/camera/VivoHdrTuning;

    if-nez v7, :cond_4

    .line 1661
    iget-object v7, v14, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget v8, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->sensorRole:I

    invoke-static {v8}, Lcom/prismraw/camera/VivoHdrMeter;->calibration(I)Ljava/lang/String;

    move-result-object v8

    invoke-static {v7, v8}, Lcom/prismraw/camera/VivoAihdr;->loadCalibration(Landroid/content/Context;Ljava/lang/String;)Lcom/prismraw/camera/VivoHdrTuning;

    move-result-object v7

    iput-object v7, v14, Lcom/prismraw/camera/CameraEngine;->vivoHdrCalibration:Lcom/prismraw/camera/VivoHdrTuning;

    .line 1662
    :cond_4
    new-instance v7, Lcom/prismraw/camera/VivoHdrSchedule$Frame;

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v8

    invoke-virtual {v4}, Ljava/lang/Integer;->intValue()I

    move-result v10

    int-to-float v10, v10

    const/high16 v11, 0x42480000    # 50.0f

    div-float/2addr v10, v11

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v12

    long-to-float v3, v12

    invoke-virtual {v4}, Ljava/lang/Integer;->intValue()I

    move-result v4

    int-to-float v4, v4

    div-float/2addr v4, v11

    mul-float/2addr v3, v4

    invoke-direct {v7, v8, v9, v10, v3}, Lcom/prismraw/camera/VivoHdrSchedule$Frame;-><init>(JFF)V

    .line 1663
    iget v3, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->sensorRole:I

    iget v4, v7, Lcom/prismraw/camera/VivoHdrSchedule$Frame;->gain:F

    invoke-direct {v14, v3, v4}, Lcom/prismraw/camera/CameraEngine;->vivoHdrMarkers(IF)[I

    move-result-object v8

    .line 1664
    nop

    .line 1665
    array-length v3, v8

    const/4 v4, 0x0

    move v9, v4

    move/from16 v21, v9

    :goto_0
    if-ge v9, v3, :cond_6

    aget v10, v8, v9

    const/16 v11, -0xc8

    if-ne v10, v11, :cond_5

    const/4 v10, 0x1

    goto :goto_1

    :cond_5
    move v10, v4

    :goto_1
    or-int v21, v21, v10

    add-int/lit8 v9, v9, 0x1

    goto :goto_0

    .line 1666
    :cond_6
    invoke-static {v2}, Lcom/prismraw/camera/CameraEngine;->vivoHdrFlickerHz(Landroid/hardware/camera2/CaptureResult;)I

    move-result v11

    .line 1667
    invoke-static {v2}, Lcom/prismraw/camera/CameraEngine;->vivoHdrLux(Landroid/hardware/camera2/CaptureResult;)F

    move-result v2

    .line 1668
    iget-object v15, v14, Lcom/prismraw/camera/CameraEngine;->vivoHdrCalibration:Lcom/prismraw/camera/VivoHdrTuning;

    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->sensor:Lcom/prismraw/camera/VivoHdrSchedule$Sensor;

    move/from16 v17, v2

    move-object/from16 v18, v7

    move-object/from16 v19, v3

    move/from16 v20, v11

    invoke-static/range {v15 .. v21}, Lcom/prismraw/camera/VivoHdrMeter;->calculate(Lcom/prismraw/camera/VivoHdrTuning;Lcom/prismraw/camera/VivoHdrMeter$Stats;FLcom/prismraw/camera/VivoHdrSchedule$Frame;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;IZ)Lcom/prismraw/camera/VivoHdrMeter$Decision;

    move-result-object v3

    .line 1670
    const-string v4, "JCamVivoHdr"

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "AUTO_HDR lens="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    iget-object v10, v14, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v10, v10, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    const-string v10, " elapsedMs="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    .line 1671
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v12

    sub-long/2addr v12, v5

    invoke-virtual {v9, v12, v13}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " lux="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v2}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, " clipped="

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v5, v3, Lcom/prismraw/camera/VivoHdrMeter$Decision;->scene:Lcom/prismraw/camera/VivoRawHdrExposure$Result;

    iget v5, v5, Lcom/prismraw/camera/VivoRawHdrExposure$Result;->overexposed:F

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, " safeEv="

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v5, v3, Lcom/prismraw/camera/VivoHdrMeter$Decision;->scene:Lcom/prismraw/camera/VivoRawHdrExposure$Result;

    iget v5, v5, Lcom/prismraw/camera/VivoRawHdrExposure$Result;->safeEv:F

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, " negativeEv="

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v5, v3, Lcom/prismraw/camera/VivoHdrMeter$Decision;->scene:Lcom/prismraw/camera/VivoRawHdrExposure$Result;

    iget v5, v5, Lcom/prismraw/camera/VivoRawHdrExposure$Result;->negativeOffset:F

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 1670
    invoke-static {v4, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1673
    const/4 v2, 0x0

    iput-object v2, v14, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    .line 1674
    iget-wide v4, v14, Lcom/prismraw/camera/CameraEngine;->latestCaptureTimestamp:J

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v1

    invoke-static {v4, v5, v1, v2}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v1

    iput-wide v1, v14, Lcom/prismraw/camera/CameraEngine;->latestCaptureTimestamp:J

    .line 1675
    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->request:Landroid/hardware/camera2/CaptureRequest$Builder;

    iget-object v4, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->sensor:Lcom/prismraw/camera/VivoHdrSchedule$Sensor;

    iget-object v1, v3, Lcom/prismraw/camera/VivoHdrMeter$Decision;->bracket:Lcom/prismraw/camera/VivoMaae$Bracket;

    invoke-virtual {v1}, Lcom/prismraw/camera/VivoMaae$Bracket;->slots()[Lcom/prismraw/camera/VivoHdrSchedule$Slot;

    move-result-object v9

    iget-wide v12, v0, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->shutterAt:J

    const-wide/16 v5, 0x0

    const/4 v0, 0x0

    const/4 v10, 0x0

    move-object/from16 v1, p0

    move-object v3, v4

    move-wide v4, v5

    move v6, v0

    invoke-direct/range {v1 .. v13}, Lcom/prismraw/camera/CameraEngine;->submitVivoHdrBurst(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;JILcom/prismraw/camera/VivoHdrSchedule$Frame;[I[Lcom/prismraw/camera/VivoHdrSchedule$Slot;ZIJ)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1679
    goto :goto_2

    .line 1677
    :catch_0
    move-exception v0

    .line 1678
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "AIHDR \u81ea\u52a8\u66dd\u5149\u5931\u8d25\uff1a"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v14, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 1680
    :goto_2
    return-void

    .line 1653
    :cond_7
    :goto_3
    const-string v0, "AIHDR \u6d4b\u5149 RAW \u7f3a\u5c11\u6709\u6548\u66dd\u5149"

    invoke-direct {v14, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 1654
    return-void

    .line 1641
    :cond_8
    :goto_4
    const-string v0, "AIHDR \u6d4b\u5149 RAW \u7f3a\u5c11\u6709\u6548\u65f6\u95f4\u6233"

    invoke-direct {v14, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 1642
    return-void

    .line 1638
    :cond_9
    :goto_5
    return-void
.end method

.method private focusDidNotSettle()V
    .locals 2

    .line 1306
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget-boolean v0, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->settled:Z

    if-eqz v0, :cond_0

    goto :goto_0

    .line 1307
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Focus hold timed out lens="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " requested="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget v1, v1, Lcom/prismraw/camera/CameraEngine$FocusHold;->distance:F

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " actual="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$FocusHold;->lastDistance:Ljava/lang/Float;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "JCamFocus"

    invoke-static {v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 1308
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    if-eqz v0, :cond_1

    .line 1309
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    .line 1310
    const-string v0, "\u955c\u5934\u5c1a\u672a\u7a33\u5b9a\uff0c\u8bf7\u91cd\u8bd5"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 1311
    iget-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1313
    :cond_1
    return-void

    .line 1306
    :cond_2
    :goto_0
    return-void
.end method

.method private static has([II)Z
    .locals 4

    .line 223
    const/4 v0, 0x0

    if-eqz p0, :cond_1

    array-length v1, p0

    move v2, v0

    :goto_0
    if-ge v2, v1, :cond_1

    aget v3, p0, v2

    if-ne v3, p1, :cond_0

    const/4 p0, 0x1

    return p0

    :cond_0
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_1
    return v0
.end method

.method static synthetic lambda$captureNight$40(Ljava/util/function/Consumer;)V
    .locals 1

    .line 1462
    const-string v0, "\u6b63\u5728\u5bf9\u7126\uff0c\u5df2\u5b89\u6392\u62cd\u6444"

    invoke-interface {p0, v0}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    return-void
.end method

.method static synthetic lambda$captureVivoHdrWorker$43(Ljava/util/function/Consumer;Ljava/lang/String;)V
    .locals 0

    .line 1519
    invoke-interface {p0, p1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    return-void
.end method

.method static synthetic lambda$captureVivoHdrWorker$44(Ljava/util/function/Consumer;Ljava/lang/String;)V
    .locals 0

    .line 1581
    invoke-interface {p0, p1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    return-void
.end method

.method static synthetic lambda$finishTapFocus$29(Lcom/prismraw/camera/CameraEngine$TapFocus;Z)V
    .locals 0

    .line 1268
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$TapFocus;->result:Ljava/util/function/Consumer;

    invoke-static {p1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object p1

    invoke-interface {p0, p1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    return-void
.end method

.method static synthetic lambda$focusAt$26(Ljava/util/function/Consumer;)V
    .locals 1

    .line 1168
    const/4 v0, 0x0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    invoke-interface {p0, v0}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    return-void
.end method

.method static synthetic lambda$focusAt$27(Ljava/util/function/Consumer;)V
    .locals 1

    .line 1175
    const/4 v0, 0x0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    invoke-interface {p0, v0}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    return-void
.end method

.method private meterN7Highlights(JZI)V
    .locals 14

    .line 1891
    move-object v7, p0

    iget-object v8, v7, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    .line 1892
    iget-object v9, v7, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    .line 1893
    iget v10, v7, Lcom/prismraw/camera/CameraEngine;->ev:I

    .line 1894
    new-instance v11, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda50;

    move-object v0, v11

    move-object v1, p0

    move-object v2, v9

    move-wide v3, p1

    move/from16 v5, p3

    move/from16 v6, p4

    invoke-direct/range {v0 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda50;-><init>(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CameraCaptureSession;JZI)V

    .line 1895
    iput-object v11, v7, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    .line 1896
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    const-wide/16 v1, 0x3c

    invoke-virtual {v0, v11, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1897
    iget-object v12, v7, Lcom/prismraw/camera/CameraEngine;->previewMeter:Ljava/util/concurrent/ExecutorService;

    new-instance v13, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda51;

    move-object v0, v13

    move-object v1, p0

    move-object v2, v8

    move-object v3, v11

    move v4, v10

    move-object v5, v9

    move-wide v6, p1

    move/from16 v8, p3

    move/from16 v9, p4

    invoke-direct/range {v0 .. v9}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda51;-><init>(Lcom/prismraw/camera/CameraEngine;Landroid/view/Surface;Ljava/lang/Runnable;ILandroid/hardware/camera2/CameraCaptureSession;JZI)V

    invoke-interface {v12, v13}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 1922
    return-void
.end method

.method private static motionCamStartupFps(Lcom/prismraw/camera/CameraEngine$Lens;)Landroid/util/Range;
    .locals 7
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ")",
            "Landroid/util/Range<",
            "Ljava/lang/Integer;",
            ">;"
        }
    .end annotation

    .line 845
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

    const/4 v1, 0x0

    if-nez v0, :cond_0

    .line 846
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->nativeOwner:Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    iget-boolean v0, v0, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->sessionFps:Z

    if-nez v0, :cond_1

    return-object v1

    .line 848
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

    invoke-virtual {v0}, Landroid/hardware/camera2/CameraCharacteristics;->getAvailableSessionKeys()Ljava/util/List;

    move-result-object v0

    .line 849
    if-eqz v0, :cond_6

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_TARGET_FPS_RANGE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-interface {v0, v2}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    goto :goto_2

    .line 851
    :cond_1
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_AVAILABLE_TARGET_FPS_RANGES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->owner(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, [Landroid/util/Range;

    .line 852
    nop

    .line 853
    const/16 v0, 0x1e

    if-eqz p0, :cond_4

    .line 854
    array-length v2, p0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_4

    aget-object v4, p0, v3

    .line 855
    invoke-virtual {v4}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    invoke-virtual {v5}, Ljava/lang/Integer;->intValue()I

    move-result v5

    if-ne v5, v0, :cond_3

    invoke-virtual {v4}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    invoke-virtual {v5}, Ljava/lang/Integer;->intValue()I

    move-result v5

    const/16 v6, 0xa

    if-lt v5, v6, :cond_3

    if-eqz v1, :cond_2

    .line 856
    invoke-virtual {v4}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    invoke-virtual {v5}, Ljava/lang/Integer;->intValue()I

    move-result v5

    invoke-virtual {v1}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v6

    check-cast v6, Ljava/lang/Integer;

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v6

    if-ge v5, v6, :cond_3

    :cond_2
    move-object v1, v4

    .line 854
    :cond_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 859
    :cond_4
    if-eqz v1, :cond_5

    goto :goto_1

    :cond_5
    new-instance v1, Landroid/util/Range;

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p0

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-direct {v1, p0, v0}, Landroid/util/Range;-><init>(Ljava/lang/Comparable;Ljava/lang/Comparable;)V

    :goto_1
    return-object v1

    .line 849
    :cond_6
    :goto_2
    return-object v1
.end method

.method private nanoAutoExposure(I)Lcom/prismraw/camera/AutoExposure;
    .locals 13

    .line 1367
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_EXPOSURE_TIME_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Range;

    .line 1368
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_SENSITIVITY_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/util/Range;

    .line 1369
    iget-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    iget v4, p0, Lcom/prismraw/camera/CameraEngine;->observedIso:I

    iget-object v5, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v5}, Lcom/prismraw/camera/CameraEngine$Lens;->autoShutterLimitNs()J

    move-result-wide v5

    if-eqz p1, :cond_0

    iget-boolean v7, p0, Lcom/prismraw/camera/CameraEngine;->night602:Z

    invoke-static {v5, v6, v7}, Lcom/prismraw/camera/NightNet;->limit(JZ)J

    move-result-wide v5

    .line 1370
    :cond_0
    invoke-virtual {v0}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v7

    check-cast v7, Ljava/lang/Long;

    invoke-virtual {v7}, Ljava/lang/Long;->longValue()J

    move-result-wide v7

    invoke-virtual {v0}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v9

    invoke-virtual {v1}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v11

    invoke-virtual {v1}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v12

    .line 1369
    invoke-static/range {v2 .. v12}, Lcom/prismraw/camera/AutoExposure;->fromMeter(JIJJJII)Lcom/prismraw/camera/AutoExposure;

    move-result-object v0

    return-object v0
.end method

.method private nextRoute()Lcom/prismraw/camera/CameraEngine$Lens;
    .locals 4
    # A flash selection must never retry through another Camera2 owner.
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->power:Lcom/prismraw/camera/CameraPower;
    iget-boolean v0, v0, Lcom/prismraw/camera/CameraPower;->flashPinned:Z
    if-eqz v0, :allow_route_retry
    const/4 v0, 0x0
    return-object v0
    :allow_route_retry


    .line 566
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    return-object v0

    .line 567
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_2

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 568
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_1

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->attemptedRoutes:Ljava/util/Set;

    invoke-interface {v2, v1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_1

    return-object v1

    .line 569
    :cond_1
    goto :goto_0

    .line 570
    :cond_2
    const/4 v0, 0x0

    return-object v0
.end method

.method private nightCaptureBlockReason()Ljava/lang/String;
    .locals 1

    .line 1506
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-eqz v0, :cond_5

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-nez v0, :cond_0

    goto :goto_0

    .line 1507
    :cond_0
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-eqz v0, :cond_1

    const-string v0, "\u76f8\u673a\u6b63\u5728\u62cd\u6444\uff0c\u8bf7\u7a0d\u540e\u518d\u6309\u5feb\u95e8"

    return-object v0

    .line 1508
    :cond_1
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    if-eqz v0, :cond_2

    const-string v0, "\u4e0a\u4e00\u7ec4 RAW \u6b63\u5728\u5408\u6210\uff0c\u8bf7\u7a0d\u540e\u518d\u62cd"

    return-object v0

    .line 1509
    :cond_2
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->nightAvailable:Z

    if-nez v0, :cond_3

    const-string v0, "\u5f53\u524d\u955c\u5934\u7684 RAW \u4f1a\u8bdd\u4e0d\u652f\u6301\u591c\u666f"

    return-object v0

    .line 1510
    :cond_3
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    if-eqz v0, :cond_4

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v0, :cond_4

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    if-nez v0, :cond_4

    const-string v0, "\u591c\u666f\u6b63\u5728\u81ea\u52a8\u6d4b\u5149\uff0c\u8bf7\u7a0d\u540e\u518d\u6309\u5feb\u95e8"

    return-object v0

    .line 1511
    :cond_4
    const/4 v0, 0x0

    return-object v0

    .line 1506
    :cond_5
    :goto_0
    const-string v0, "\u76f8\u673a\u6b63\u5728\u51c6\u5907\uff0c\u8bf7\u7a0d\u540e\u518d\u8bd5"

    return-object v0
.end method

.method private static nightMax(Lcom/prismraw/camera/CameraEngine$Lens;)J
    .locals 4

    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->autoShutterLimitNs()J

    move-result-wide v0

    add-long/2addr v0, v0

    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->maxShutter()J

    move-result-wide v2

    invoke-static {v0, v1, v2, v3}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v0

    return-wide v0
.end method

.method private observeFocusHold(Landroid/hardware/camera2/CaptureResult;Ljava/lang/Float;Ljava/lang/Integer;)V
    .locals 1

    .line 1283
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-direct {p0, p1, p2, p3}, Lcom/prismraw/camera/CameraEngine;->observeFocusHold(Ljava/lang/Integer;Ljava/lang/Float;Ljava/lang/Integer;)V

    .line 1284
    return-void
.end method

.method private observeFocusHold(Ljava/lang/Integer;Ljava/lang/Float;Ljava/lang/Integer;)V
    .locals 4

    .line 1287
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    .line 1288
    iget-boolean v1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->settled:Z

    if-eqz v1, :cond_0

    return-void

    .line 1289
    :cond_0
    const/4 v1, 0x0

    if-eqz p1, :cond_1

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    if-nez p1, :cond_2

    .line 1290
    :cond_1
    const/4 p1, 0x1

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-static {p3, v2}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_3

    .line 1291
    :cond_2
    iput v1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->stableFrames:I

    .line 1292
    const/4 p1, 0x0

    iput-object p1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->lastDistance:Ljava/lang/Float;

    .line 1293
    return-void

    .line 1295
    :cond_3
    if-eqz p2, :cond_4

    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->lastDistance:Ljava/lang/Float;

    if-eqz v2, :cond_5

    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->lastDistance:Ljava/lang/Float;

    invoke-virtual {v2}, Ljava/lang/Float;->floatValue()F

    move-result v2

    invoke-virtual {p2}, Ljava/lang/Float;->floatValue()F

    move-result v3

    sub-float/2addr v2, v3

    invoke-static {v2}, Ljava/lang/Math;->abs(F)F

    move-result v2

    const v3, 0x3ca3d70a    # 0.02f

    cmpg-float v2, v2, v3

    if-gtz v2, :cond_5

    :cond_4
    move v1, p1

    .line 1296
    :cond_5
    if-eqz v1, :cond_6

    iget v1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->stableFrames:I

    add-int/2addr v1, p1

    goto :goto_0

    :cond_6
    move v1, p1

    :goto_0
    iput v1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->stableFrames:I

    .line 1297
    iput-object p2, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->lastDistance:Ljava/lang/Float;

    .line 1298
    iget v1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->stableFrames:I

    const/4 v2, 0x3

    if-ge v1, v2, :cond_7

    return-void

    .line 1299
    :cond_7
    iput-boolean p1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->settled:Z

    .line 1300
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusSettleTimeout:Ljava/lang/Runnable;

    invoke-virtual {p1, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1301
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "SETTLED lens="

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, " requested="

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget v0, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->distance:F

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " actual="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " state="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "JCamFocus"

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1302
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->runShotAfterFocus()V

    .line 1303
    return-void
.end method

.method private observeNdkPreview(JJJIFIIII[I[F[F)V
    .locals 16

    .line 1129
    move-object/from16 v0, p0

    move-wide/from16 v1, p3

    move-wide/from16 v3, p5

    move/from16 v5, p7

    move/from16 v6, p8

    move/from16 v7, p9

    move-object/from16 v8, p13

    iget-wide v9, v0, Lcom/prismraw/camera/CameraEngine;->ndkNewestFrameTimestamp:J

    invoke-static {v9, v10, v1, v2}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v9

    iput-wide v9, v0, Lcom/prismraw/camera/CameraEngine;->ndkNewestFrameTimestamp:J

    .line 1130
    iget-wide v9, v0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewRevision:J

    cmp-long v9, p1, v9

    if-eqz v9, :cond_0

    return-void

    .line 1131
    :cond_0
    iget-object v9, v0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    if-eqz v9, :cond_1

    iget-boolean v9, v0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-nez v9, :cond_1

    iget-boolean v9, v0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-eqz v9, :cond_1

    .line 1132
    iput-wide v1, v0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewTimestamp:J

    .line 1133
    move/from16 v1, p12

    iput v1, v0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewWhite:I

    .line 1134
    move-object/from16 v1, p14

    iput-object v1, v0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewBlack:[F

    .line 1135
    move-object/from16 v1, p15

    iput-object v1, v0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewGains:[F

    .line 1136
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->publishRawPreview()V

    .line 1138
    :cond_1
    const/4 v1, 0x4

    const/4 v2, 0x0

    const/4 v9, 0x1

    if-eqz v8, :cond_2

    array-length v10, v8

    if-ne v10, v1, :cond_2

    const/4 v10, 0x2

    aget v11, v8, v10

    if-lez v11, :cond_2

    const/4 v11, 0x3

    aget v12, v8, v11

    if-lez v12, :cond_2

    .line 1139
    new-instance v12, Landroid/graphics/Rect;

    aget v13, v8, v2

    aget v14, v8, v9

    aget v15, v8, v2

    aget v10, v8, v10

    add-int/2addr v15, v10

    aget v10, v8, v9

    aget v8, v8, v11

    add-int/2addr v10, v8

    invoke-direct {v12, v13, v14, v15, v10}, Landroid/graphics/Rect;-><init>(IIII)V

    iput-object v12, v0, Lcom/prismraw/camera/CameraEngine;->focusCrop:Landroid/graphics/Rect;

    .line 1140
    :cond_2
    if-lez v5, :cond_3

    const-wide/16 v10, 0x0

    cmp-long v8, v3, v10

    if-lez v8, :cond_3

    move v8, v9

    goto :goto_0

    :cond_3
    move v8, v2

    :goto_0
    iput-boolean v8, v0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    .line 1141
    iget-boolean v8, v0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    if-eqz v8, :cond_4

    .line 1142
    iput-wide v3, v0, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    .line 1143
    iput v5, v0, Lcom/prismraw/camera/CameraEngine;->observedIso:I
    invoke-static {v0, v5, v3, v4}, Lcom/prismraw/camera/LiveExposure;->observe(Lcom/prismraw/camera/CameraEngine;IJ)V

    .line 1145
    :cond_4
    const/4 v3, 0x0

    cmpl-float v4, v6, v3

    if-ltz v4, :cond_5

    iput v6, v0, Lcom/prismraw/camera/CameraEngine;->observedFocus:F

    .line 1146
    :cond_5
    iget-object v4, v0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    const/4 v5, 0x0

    if-eqz v4, :cond_8

    .line 1147
    if-gez p11, :cond_6

    move-object v4, v5

    goto :goto_1

    :cond_6
    invoke-static/range {p11 .. p11}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    :goto_1
    cmpg-float v3, v6, v3

    if-gez v3, :cond_7

    move-object v3, v5

    goto :goto_2

    :cond_7
    invoke-static/range {p8 .. p8}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v3

    :goto_2
    invoke-static/range {p10 .. p10}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    invoke-direct {v0, v4, v3, v6}, Lcom/prismraw/camera/CameraEngine;->observeFocusHold(Ljava/lang/Integer;Ljava/lang/Float;Ljava/lang/Integer;)V

    .line 1148
    :cond_8
    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    if-eqz v3, :cond_a

    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    iget-boolean v3, v3, Lcom/prismraw/camera/CameraEngine$TapFocus;->scanning:Z

    if-eqz v3, :cond_a

    .line 1149
    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    invoke-static/range {p9 .. p9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    iput-object v4, v3, Lcom/prismraw/camera/CameraEngine$TapFocus;->lastState:Ljava/lang/Integer;

    .line 1150
    if-ne v7, v1, :cond_9

    move/from16 v1, p10

    if-eq v1, v9, :cond_9

    .line 1151
    invoke-direct {v0, v9}, Lcom/prismraw/camera/CameraEngine;->finishTapFocus(Z)V

    goto :goto_3

    .line 1152
    :cond_9
    const/4 v1, 0x5

    if-ne v7, v1, :cond_a

    invoke-direct {v0, v2}, Lcom/prismraw/camera/CameraEngine;->finishTapFocus(Z)V

    .line 1154
    :cond_a
    :goto_3
    iget-boolean v1, v0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    if-eqz v1, :cond_e

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    iget-wide v3, v0, Lcom/prismraw/camera/CameraEngine;->lastUi:J

    sub-long/2addr v1, v3

    const-wide/16 v3, 0xfa

    cmp-long v1, v1, v3

    if-lez v1, :cond_e

    .line 1155
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    iput-wide v1, v0, Lcom/prismraw/camera/CameraEngine;->lastUi:J

    .line 1156
    iget-boolean v1, v0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v1, :cond_b

    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v1}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v1

    if-eqz v1, :cond_b

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->autoExposure()Lcom/prismraw/camera/AutoExposure;

    move-result-object v5

    .line 1157
    :cond_b
    if-nez v5, :cond_c

    iget v1, v0, Lcom/prismraw/camera/CameraEngine;->observedIso:I

    goto :goto_4

    :cond_c
    iget v1, v5, Lcom/prismraw/camera/AutoExposure;->iso:I

    .line 1158
    :goto_4
    if-nez v5, :cond_d

    iget-wide v2, v0, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    goto :goto_5

    :cond_d
    iget-wide v2, v5, Lcom/prismraw/camera/AutoExposure;->shutterNs:J

    .line 1159
    :goto_5
    iget v4, v0, Lcom/prismraw/camera/CameraEngine;->observedFocus:F

    .line 1160
    iget-object v5, v0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v6, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda16;

    move-object/from16 p1, v6

    move-object/from16 p2, p0

    move/from16 p3, v1

    move-wide/from16 p4, v2

    move/from16 p6, v4

    invoke-direct/range {p1 .. p6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda16;-><init>(Lcom/prismraw/camera/CameraEngine;IJF)V

    invoke-virtual {v5, v6}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1162
    :cond_e
    return-void
.end method

.method private openJava(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;I)V
    .locals 6

    .line 301
    const-string v0, "\u6253\u5f00\u5931\u8d25\uff1a"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Opening camera "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " for lens "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v2, "JCamCamera"

    invoke-static {v2, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 303
    :try_start_0
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->manager:Landroid/hardware/camera2/CameraManager;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    new-instance v4, Lcom/prismraw/camera/CameraEngine$1;

    invoke-direct {v4, p0, p3, p2, p1}, Lcom/prismraw/camera/CameraEngine$1;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/graphics/SurfaceTexture;Lcom/prismraw/camera/CameraEngine$Lens;)V

    iget-object v5, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v1, v3, v4, v5}, Landroid/hardware/camera2/CameraManager;->openCamera(Ljava/lang/String;Landroid/hardware/camera2/CameraDevice$StateCallback;Landroid/os/Handler;)V

    .line 337
    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda32;

    invoke-direct {v1, p0, p3, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda32;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/graphics/SurfaceTexture;)V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->openTimeout:Ljava/lang/Runnable;

    .line 340
    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->openTimeout:Ljava/lang/Runnable;

    const-wide/16 v3, 0xfa0

    invoke-virtual {p3, v1, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_0
    .catch Ljava/lang/IllegalArgumentException; {:try_start_0 .. :try_end_0} :catch_3
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_0 .. :try_end_0} :catch_2
    .catch Ljava/lang/SecurityException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    goto/16 :goto_0

    .line 371
    :catch_0
    move-exception p1

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p1}, Ljava/lang/RuntimeException;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    goto/16 :goto_1

    .line 368
    :catch_1
    move-exception p2

    .line 369
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "Permission denied for camera "

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    iget-object p1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v2, p1, p2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 370
    const-string p1, "\u6253\u5f00\u5931\u8d25\uff1a\u8bf7\u5141\u8bb8 JCam 11.3 \u4f7f\u7528\u76f8\u673a"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    goto/16 :goto_0

    .line 342
    :catch_2
    move-exception p3

    .line 343
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Cannot open camera "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object p1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, " ("

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p3}, Landroid/hardware/camera2/CameraAccessException;->getReason()I

    move-result v1

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, ")"

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v2, p1, p3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 344
    invoke-virtual {p3}, Landroid/hardware/camera2/CameraAccessException;->getReason()I

    move-result p1

    const/4 v1, 0x1

    packed-switch p1, :pswitch_data_0

    .line 366
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p3}, Landroid/hardware/camera2/CameraAccessException;->getMessage()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    goto :goto_0

    .line 347
    :pswitch_0
    const-string p1, "\u6253\u5f00\u5931\u8d25\uff1a\u76f8\u673a\u6b63\u88ab\u5360\u7528"

    invoke-direct {p0, p2, p1, v1}, Lcom/prismraw/camera/CameraEngine;->retryOpen(Landroid/graphics/SurfaceTexture;Ljava/lang/String;Z)V

    .line 348
    goto :goto_0

    .line 354
    :pswitch_1
    const-string p1, "\u6253\u5f00\u5931\u8d25\uff1a\u76f8\u673a\u8bbe\u5907\u5f02\u5e38"

    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/CameraEngine;->recoverOpenRoute(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    .line 355
    goto :goto_0

    .line 350
    :pswitch_2
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->nextRoute()Lcom/prismraw/camera/CameraEngine$Lens;

    move-result-object p1

    const-string p3, "\u6253\u5f00\u5931\u8d25\uff1a\u76f8\u673a\u5df2\u65ad\u5f00"

    if-eqz p1, :cond_0

    invoke-direct {p0, p2, p3}, Lcom/prismraw/camera/CameraEngine;->routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    goto :goto_0

    .line 351
    :cond_0
    invoke-direct {p0, p2, p3, v1}, Lcom/prismraw/camera/CameraEngine;->retryOpen(Landroid/graphics/SurfaceTexture;Ljava/lang/String;Z)V

    .line 352
    goto :goto_0

    .line 357
    :pswitch_3
    invoke-virtual {p3}, Landroid/hardware/camera2/CameraAccessException;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    sget-object p3, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {p1, p3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p1

    .line 358
    const-string p3, "from background"

    invoke-virtual {p1, p3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p3

    if-eqz p3, :cond_1

    .line 359
    const-string p1, "\u6253\u5f00\u5931\u8d25\uff1a\u7cfb\u7edf\u5c1a\u672a\u5141\u8bb8\u524d\u53f0\u76f8\u673a\u8bbf\u95ee"

    const/4 p3, 0x0

    invoke-direct {p0, p2, p1, p3}, Lcom/prismraw/camera/CameraEngine;->retryOpen(Landroid/graphics/SurfaceTexture;Ljava/lang/String;Z)V

    goto :goto_0

    .line 360
    :cond_1
    const-string p2, "sensor privacy"

    invoke-virtual {p1, p2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p1

    if-eqz p1, :cond_2

    .line 361
    const-string p1, "\u6253\u5f00\u5931\u8d25\uff1a\u8bf7\u5f00\u542f\u7cfb\u7edf\u76f8\u673a\u8bbf\u95ee"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    goto :goto_0

    .line 363
    :cond_2
    const-string p1, "\u6253\u5f00\u5931\u8d25\uff1a\u7cfb\u7edf\u5df2\u7981\u6b62\u76f8\u673a\u8bbf\u95ee"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    .line 364
    goto :goto_0

    .line 341
    :catch_3
    move-exception p1

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p1}, Ljava/lang/IllegalArgumentException;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/CameraEngine;->routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    .line 371
    :goto_0
    nop

    .line 372
    :goto_1
    return-void

    nop

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
        :pswitch_0
    .end packed-switch
.end method

.method private openNdk(ILandroid/graphics/SurfaceTexture;)Z
    .locals 6

    .line 375
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_0
    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    const/4 v2, 0x0

    if-eqz v1, :cond_5

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 376
    iget v3, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    iget v4, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    const/4 v5, 0x1

    if-eq v3, v4, :cond_1

    return v5

    .line 377
    :cond_1
    invoke-virtual {v1}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v3

    if-nez v3, :cond_0

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    invoke-static {v3, v1, v4, v2}, Lcom/prismraw/camera/CameraCatalog;->supportsSessionStream(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;Z)Z

    move-result v3

    if-nez v3, :cond_2

    .line 378
    goto :goto_0

    .line 379
    :cond_2
    invoke-direct {p0, p1, p2, v1, v2}, Lcom/prismraw/camera/CameraEngine;->openNdkStream(ILandroid/graphics/SurfaceTexture;Lcom/prismraw/camera/CameraCatalog$Stream;Z)Z

    move-result v2

    if-nez v2, :cond_4

    .line 380
    invoke-virtual {v1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v2

    if-eqz v2, :cond_3

    invoke-direct {p0, p1, p2, v1, v5}, Lcom/prismraw/camera/CameraEngine;->openNdkStream(ILandroid/graphics/SurfaceTexture;Lcom/prismraw/camera/CameraCatalog$Stream;Z)Z

    move-result v1

    if-eqz v1, :cond_3

    goto :goto_1

    .line 381
    :cond_3
    goto :goto_0

    .line 380
    :cond_4
    :goto_1
    return v5

    .line 382
    :cond_5
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "NDK stream combinations exhausted on "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {p2}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "JCamCamera"

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 383
    return v2
.end method

.method private openNdkStream(ILandroid/graphics/SurfaceTexture;Lcom/prismraw/camera/CameraCatalog$Stream;Z)Z
    .locals 24

    .line 389
    move-object/from16 v7, p0

    move/from16 v0, p1

    move-object/from16 v8, p2

    move-object/from16 v9, p3

    move/from16 v10, p4

    const-string v11, "JCamCamera"

    :try_start_0
    iget-object v1, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v1}, Landroid/util/Size;->getWidth()I

    move-result v1

    iget-object v2, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v2}, Landroid/util/Size;->getHeight()I

    move-result v2

    iget v3, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/4 v4, 0x3

    invoke-static {v1, v2, v3, v4}, Landroid/media/ImageReader;->newInstance(IIII)Landroid/media/ImageReader;

    move-result-object v1

    iput-object v1, v7, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    .line 390
    iget-object v13, v7, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    .line 391
    invoke-virtual/range {p3 .. p3}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v1

    if-eqz v1, :cond_0

    .line 392
    new-instance v1, Lcom/prismraw/camera/RawViewfinder;

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-direct {v1, v2, v3}, Lcom/prismraw/camera/RawViewfinder;-><init>(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/util/Size;)V

    iput-object v1, v7, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    .line 393
    if-eqz v10, :cond_1

    .line 394
    const/16 v1, 0x23

    const/4 v2, 0x4

    const/16 v3, 0x280

    const/16 v4, 0x1e0

    invoke-static {v3, v4, v1, v2}, Landroid/media/ImageReader;->newInstance(IIII)Landroid/media/ImageReader;

    move-result-object v1

    iput-object v1, v7, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    .line 395
    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda54;

    invoke-direct {v2, v7}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda54;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v1, v2, v3}, Landroid/media/ImageReader;->setOnImageAvailableListener(Landroid/media/ImageReader$OnImageAvailableListener;Landroid/os/Handler;)V

    goto :goto_0

    .line 400
    :cond_0
    iget-object v1, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->preview:Landroid/util/Size;

    invoke-virtual {v1}, Landroid/util/Size;->getWidth()I

    move-result v1

    iget-object v2, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->preview:Landroid/util/Size;

    invoke-virtual {v2}, Landroid/util/Size;->getHeight()I

    move-result v2

    invoke-virtual {v8, v1, v2}, Landroid/graphics/SurfaceTexture;->setDefaultBufferSize(II)V

    .line 401
    new-instance v1, Landroid/view/Surface;

    invoke-direct {v1, v8}, Landroid/view/Surface;-><init>(Landroid/graphics/SurfaceTexture;)V

    iput-object v1, v7, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    .line 403
    :cond_1
    :goto_0
    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda55;

    invoke-direct {v1, v7, v0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda55;-><init>(Lcom/prismraw/camera/CameraEngine;I)V

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v13, v1, v2}, Landroid/media/ImageReader;->setOnImageAvailableListener(Landroid/media/ImageReader$OnImageAvailableListener;Landroid/os/Handler;)V

    .line 404
    new-instance v14, Lcom/prismraw/camera/NdkCaptureSession;

    iget-object v15, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v6, Lcom/prismraw/camera/CameraEngine$2;

    move-object v1, v6

    move-object/from16 v2, p0

    move/from16 v3, p1

    move-object v4, v13

    move-object/from16 v5, p2

    move-object v12, v6

    move-object/from16 v6, p3

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine$2;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/media/ImageReader;Landroid/graphics/SurfaceTexture;Lcom/prismraw/camera/CameraCatalog$Stream;)V

    invoke-direct {v14, v15, v12}, Lcom/prismraw/camera/NdkCaptureSession;-><init>(Landroid/os/Handler;Lcom/prismraw/camera/NdkCaptureSession$Listener;)V

    .line 432
    iput-object v14, v7, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    .line 433
    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v1}, Lcom/prismraw/camera/CameraEngine;->motionCamStartupFps(Lcom/prismraw/camera/CameraEngine$Lens;)Landroid/util/Range;

    move-result-object v1

    .line 434
    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    const/4 v3, 0x1

    if-nez v2, :cond_2

    move/from16 v17, v3

    goto :goto_1

    :cond_2
    const/16 v17, 0x0

    .line 436
    :goto_1
    invoke-virtual/range {p3 .. p3}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v2

    if-eqz v2, :cond_4

    if-eqz v10, :cond_3

    goto :goto_2

    :cond_3
    const/16 v18, 0x0

    goto :goto_3

    :cond_4
    :goto_2
    move/from16 v18, v3

    .line 437
    :goto_3
    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v15, v2, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v13}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v19

    iget-object v4, v7, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    .line 438
    if-eqz v10, :cond_5

    iget-object v5, v7, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    invoke-virtual {v5}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v5

    goto :goto_4

    :cond_5
    const/4 v5, 0x0

    :goto_4
    move-object/from16 v21, v5

    .line 439
    if-nez v1, :cond_6

    const/16 v22, 0x0

    goto :goto_5

    :cond_6
    invoke-virtual {v1}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    invoke-virtual {v5}, Ljava/lang/Integer;->intValue()I

    move-result v5

    move/from16 v22, v5

    :goto_5
    if-nez v1, :cond_7

    const/16 v23, 0x0

    goto :goto_6

    :cond_7
    invoke-virtual {v1}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    move/from16 v23, v1

    .line 437
    :goto_6
    move-object/from16 v16, v2

    move-object/from16 v20, v4

    invoke-virtual/range {v14 .. v23}, Lcom/prismraw/camera/NdkCaptureSession;->open(Ljava/lang/String;Ljava/lang/String;ZZLandroid/view/Surface;Landroid/view/Surface;Landroid/view/Surface;II)Z

    move-result v1

    iput-boolean v1, v7, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    .line 440
    iget v1, v7, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    iget v2, v7, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-eq v1, v2, :cond_8

    .line 441
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->releaseStreams()V

    .line 442
    return v3

    .line 444
    :cond_8
    iget-boolean v1, v7, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    if-eqz v1, :cond_9

    .line 445
    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-direct {v7, v1}, Lcom/prismraw/camera/CameraEngine;->directAlternative(Lcom/prismraw/camera/CameraEngine$Lens;)Lcom/prismraw/camera/CameraEngine$Lens;

    move-result-object v1

    .line 446
    if-eqz v1, :cond_9

    .line 447
    invoke-direct {v7, v1, v8}, Lcom/prismraw/camera/CameraEngine;->switchToIndependent(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    .line 448
    return v3

    .line 451
    :cond_9
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->submitNdkPreview()V

    .line 452
    iput-object v9, v7, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 453
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "NDK session "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v2}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " raw="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget v2, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "/"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " preview="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->preview:Landroid/util/Size;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " discardYuv="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " logicalOutputs="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-boolean v2, v7, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v11, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 455
    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda56;

    invoke-direct {v1, v7, v0, v13, v8}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda56;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/media/ImageReader;Landroid/graphics/SurfaceTexture;)V

    iput-object v1, v7, Lcom/prismraw/camera/CameraEngine;->openTimeout:Ljava/lang/Runnable;

    .line 461
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->openTimeout:Ljava/lang/Runnable;

    iget-boolean v2, v7, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    if-eqz v2, :cond_a

    const-wide/16 v4, 0x5dc

    goto :goto_7

    :cond_a
    const-wide/16 v4, 0xfa0

    :goto_7
    invoke-virtual {v0, v1, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    .line 462
    return v3

    .line 463
    :catch_0
    move-exception v0

    .line 464
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "NDK stream refused "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v2}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v9, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v11, v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 465
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->releaseStreams()V

    .line 467
    const/4 v1, 0x0

    return v1
.end method

.method private openWorker(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V
    .locals 5

    .line 282
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->closeWorker()V

    # A new selection or pause can arrive during the blocking HAL disconnect.
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I
    iget v1, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I
    if-eq v0, v1, :still_requested
    return-void

    :still_requested
    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine;->activeTexture:Landroid/graphics/SurfaceTexture;

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    const/4 v1, 0x0

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->fixedWhite:Lcom/prismraw/camera/InstantWhiteBalance;

    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z
    iput v0, p0, Lcom/prismraw/camera/CameraEngine;->exposureLocks:I

    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->awbLock:Z

    iput v0, p0, Lcom/prismraw/camera/CameraEngine;->ev:I

    iget v1, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    add-int/lit8 v1, v1, 0x1

    iput v1, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    .line 283
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->attemptedRoutes:Ljava/util/Set;

    invoke-interface {v2, p1}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 284
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->refusedPhysicalStreams:Ljava/util/Set;

    invoke-interface {v2}, Ljava/util/Set;->clear()V

    .line 285
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    invoke-static {v2, v3, v4}, Lcom/prismraw/camera/CameraCatalog;->sessionStreams(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Output;Z)Ljava/util/List;

    move-result-object v2

    iput-object v2, p0, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;
    invoke-static {p0, v2}, Lcom/prismraw/camera/PowerInventory;->streams(Lcom/prismraw/camera/CameraEngine;Ljava/util/List;)Ljava/util/List;
    move-result-object v2
    iput-object v2, p0, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;


    .line 286
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->sessionStreams:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v2

    new-instance v3, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda40;

    invoke-direct {v3, p0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda40;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    invoke-interface {v2, v3}, Ljava/util/stream/Stream;->noneMatch(Ljava/util/function/Predicate;)Z

    move-result v2

    if-eqz v2, :cond_0

    .line 287
    const-string p1, "\u8be5\u955c\u5934\u6ca1\u6709\u516c\u5f00\u6240\u9009 RAW \u8f93\u51fa"

    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/CameraEngine;->routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    .line 288
    return-void

    .line 290
    :cond_0
    const-string v2, "\u6b63\u5728\u8fde\u63a5\u76f8\u673a"

    invoke-direct {p0, v2, v0}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 291
    invoke-static {p0}, Lcom/prismraw/camera/PowerInventory;->forceJava(Lcom/prismraw/camera/CameraEngine;)Z
    move-result v0
    if-nez v0, :cond_1

    iget-boolean v0, p1, Lcom/prismraw/camera/CameraEngine$Lens;->requiresJavaBackend:Z

    if-nez v0, :cond_1

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    if-nez v0, :cond_1

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-nez v0, :cond_1

    .line 292
    invoke-direct {p0, v1, p2}, Lcom/prismraw/camera/CameraEngine;->openNdk(ILandroid/graphics/SurfaceTexture;)Z

    move-result v0

    if-eqz v0, :cond_1

    return-void

    .line 293
    :cond_1
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v0

    if-nez v0, :cond_2

    .line 294
    const-string p1, "\u8be5\u955c\u5934\u65e0\u6cd5\u5efa\u7acb\u6240\u9009\u62cd\u6444\u4f1a\u8bdd"

    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/CameraEngine;->routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    .line 295
    return-void

    .line 297
    :cond_2
    invoke-direct {p0, p1, p2, v1}, Lcom/prismraw/camera/CameraEngine;->openJava(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;I)V

    .line 298
    return-void
.end method

.method private physicalResult(Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/CaptureResult;
    .locals 3

    .line 2210
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    return-object p1

    .line 2211
    :cond_0
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->LOGICAL_MULTI_CAMERA_ACTIVE_PHYSICAL_ID:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/TotalCaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    .line 2212
    iget-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    if-nez v1, :cond_3

    .line 2213
    invoke-virtual {p1}, Landroid/hardware/camera2/TotalCaptureResult;->getPhysicalCameraResults()Ljava/util/Map;

    move-result-object v1

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-interface {v1, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/hardware/camera2/CaptureResult;

    .line 2214
    if-eqz v1, :cond_1

    return-object v1

    .line 2217
    :cond_1
    if-eqz v0, :cond_2

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_3

    :cond_2
    return-object p1

    .line 2219
    :cond_3
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    goto :goto_0

    :cond_4
    const/4 p1, 0x0

    :goto_0
    return-object p1
.end method

.method private publishOpened(Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;)V
    .locals 10

    .line 901
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    if-nez v0, :cond_0

    iget-object v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->preview:Landroid/util/Size;

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    iget-object v0, v0, Lcom/prismraw/camera/RawViewfinder;->size:Landroid/util/Size;

    :goto_0
    move-object v5, v0

    .line 902
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    const-string v1, "JCamCamera"

    const/4 v2, 0x0

    const/4 v3, 0x1

    if-nez v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    sget-object v4, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    if-ne v0, v4, :cond_2

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    if-nez v0, :cond_2

    .line 903
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Default RAW session "

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, " raw="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget v4, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, "/"

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, " preview="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, " motionCamYuvGeometry="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-boolean v4, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->motionCamPreview:Z

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, " rawViewfinder="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    .line 905
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, " discardedYuv="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    if-eqz v4, :cond_1

    move v4, v3

    goto :goto_1

    :cond_1
    move v4, v2

    :goto_1
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 903
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 907
    :cond_2
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v0

    if-eqz v0, :cond_3

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v0, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-nez v0, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v0, :cond_3

    move v0, v3

    goto :goto_2

    :cond_3
    move v0, v2

    .line 908
    :goto_2
    if-nez v0, :cond_4

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v4

    if-eqz v4, :cond_4

    const-string v4, "JSR \u8fde\u62cd\u9700\u8981\u9ed8\u8ba4 RAW \u8f93\u51fa\u3002"

    goto :goto_3

    .line 909
    :cond_4
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v4, p1, p2}, Lcom/prismraw/camera/CameraCatalog;->n7StreamProblem(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;)Ljava/lang/String;

    move-result-object v4

    :goto_3
    iput-object v4, p0, Lcom/prismraw/camera/CameraEngine;->n7StreamProblem:Ljava/lang/String;

    .line 910
    if-eqz v0, :cond_5

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v4, p1}, Lcom/prismraw/camera/CameraCatalog;->supportsVivoBurst(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result v4

    if-eqz v4, :cond_5

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v4}, Lcom/prismraw/camera/VivoAihdr;->superRawAvailable(Landroid/content/Context;)Z

    move-result v4

    if-eqz v4, :cond_5

    move v4, v3

    goto :goto_4

    :cond_5
    move v4, v2

    :goto_4
    iput-boolean v4, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrAvailable:Z

    .line 911
    if-eqz v0, :cond_6

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v0, p1}, Lcom/prismraw/camera/CameraCatalog;->supportsNight(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result v0

    if-eqz v0, :cond_6

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v0}, Lcom/prismraw/camera/VivoNight;->available(Landroid/content/Context;)Z

    move-result v0

    if-eqz v0, :cond_6

    move v2, v3

    :cond_6
    iput-boolean v2, p0, Lcom/prismraw/camera/CameraEngine;->nightAvailable:Z

    .line 912
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    if-nez v0, :cond_9

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->n7StreamProblem:Ljava/lang/String;

    if-eqz v0, :cond_7

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrAvailable:Z

    if-nez v0, :cond_7

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->nightAvailable:Z

    if-eqz v0, :cond_9

    .line 913
    :cond_7
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    if-eqz v0, :cond_8

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

    goto :goto_5

    :cond_8
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    .line 914
    :goto_5
    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 915
    invoke-virtual {v0, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/hardware/camera2/params/StreamConfigurationMap;

    .line 917
    :try_start_0
    iget v2, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    iget-object v4, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v0, v2, v4}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputMinFrameDuration(ILandroid/util/Size;)J

    move-result-wide v6

    const-class v2, Landroid/graphics/SurfaceTexture;

    iget-object p1, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->preview:Landroid/util/Size;

    .line 918
    invoke-virtual {v0, v2, p1}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputMinFrameDuration(Ljava/lang/Class;Landroid/util/Size;)J

    move-result-wide v8

    .line 917
    invoke-static {v6, v7, v8, v9}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v6

    iput-wide v6, p0, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J
    :try_end_0
    .catch Ljava/lang/IllegalArgumentException; {:try_start_0 .. :try_end_0} :catch_0

    .line 921
    goto :goto_6

    .line 919
    :catch_0
    move-exception p1

    .line 920
    const-wide/16 v6, 0x0

    iput-wide v6, p0, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J

    .line 923
    :cond_9
    :goto_6
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz p1, :cond_b

    iget p1, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-ne p1, v0, :cond_b

    .line 924
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object p1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    .line 925
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->logicalOnlyCameras:Ljava/util/Set;

    invoke-interface {v0, p1}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_a

    .line 926
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->cameraPreferences:Landroid/content/SharedPreferences;

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    new-instance v2, Ljava/util/HashSet;

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->logicalOnlyCameras:Ljava/util/Set;

    invoke-direct {v2, v4}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V

    const-string v4, "logical_only_cameras"

    invoke-interface {v0, v4, v2}, Landroid/content/SharedPreferences$Editor;->putStringSet(Ljava/lang/String;Ljava/util/Set;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 927
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Saved logical-only owner "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " after opening "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v1, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 929
    :cond_a
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 931
    :cond_b
    iput-boolean v3, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z
    invoke-static {p0}, Lcom/prismraw/camera/CameraPower;->opened(Lcom/prismraw/camera/CameraEngine;)V


    .line 932
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 933
    iget v3, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    .line 934
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda15;

    move-object v1, v0

    move-object v2, p0

    move-object v6, p2

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda15;-><init>(Lcom/prismraw/camera/CameraEngine;ILcom/prismraw/camera/CameraEngine$Lens;Landroid/util/Size;Landroid/util/Size;)V

    invoke-virtual {p1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 939
    return-void
.end method

.method private publishRawPreview()V
    .locals 14

    .line 2231
    const-string v0, "JCamCamera"

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    if-nez v1, :cond_0

    return-void

    .line 2232
    :cond_0
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    const/4 v2, 0x0

    if-eqz v1, :cond_1

    iget-wide v3, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewTimestamp:J

    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v1

    goto :goto_0

    .line 2233
    :cond_1
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewResult:Landroid/hardware/camera2/CaptureResult;

    if-nez v1, :cond_2

    move-object v1, v2

    goto :goto_0

    :cond_2
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SENSOR_TIMESTAMP:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v1, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Long;

    .line 2234
    :goto_0
    if-eqz v1, :cond_10

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v3

    const-wide/16 v5, 0x0

    cmp-long v3, v3, v5

    if-eqz v3, :cond_10

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    invoke-virtual {v3}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v3

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v7

    cmp-long v3, v3, v7

    if-lez v3, :cond_3

    goto/16 :goto_6

    .line 2235
    :cond_3
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    .line 2236
    iput-object v2, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    .line 2237
    nop

    .line 2238
    :try_start_0
    invoke-virtual {v3}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v7

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v9
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    cmp-long v4, v7, v9

    if-eqz v4, :cond_5

    .line 2260
    if-eqz v3, :cond_4

    invoke-virtual {v3}, Landroid/media/Image;->close()V

    .line 2238
    :cond_4
    return-void

    .line 2239
    :cond_5
    :try_start_1
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewResult:Landroid/hardware/camera2/CaptureResult;

    .line 2240
    iput-object v2, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewResult:Landroid/hardware/camera2/CaptureResult;

    .line 2241
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v7

    .line 2242
    iget-wide v9, p0, Lcom/prismraw/camera/CameraEngine;->lastRawPreviewAt:J

    sub-long v9, v7, v9

    const-wide/16 v11, 0x53

    cmp-long v9, v9, v11

    if-ltz v9, :cond_d

    iget-object v9, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewPosted:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v10, 0x1

    const/4 v11, 0x0

    invoke-virtual {v9, v11, v10}, Ljava/util/concurrent/atomic/AtomicBoolean;->compareAndSet(ZZ)Z

    move-result v9
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-nez v9, :cond_6

    goto/16 :goto_4

    .line 2243
    :cond_6
    nop

    .line 2245
    :try_start_2
    iget-object v9, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    if-nez v9, :cond_7

    iget-object v9, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    invoke-virtual {v9, v3, v4}, Lcom/prismraw/camera/RawViewfinder;->render(Landroid/media/Image;Landroid/hardware/camera2/CaptureResult;)Landroid/graphics/Bitmap;

    move-result-object v2

    goto :goto_1

    .line 2246
    :cond_7
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    iget v9, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewWhite:I

    iget-object v12, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewBlack:[F

    iget-object v13, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewGains:[F

    invoke-virtual {v4, v3, v9, v12, v13}, Lcom/prismraw/camera/RawViewfinder;->render(Landroid/media/Image;I[F[F)Landroid/graphics/Bitmap;

    move-result-object v2
    :try_end_2
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :goto_1
    nop

    .line 2249
    goto :goto_2

    .line 2247
    :catch_0
    move-exception v4

    .line 2248
    :try_start_3
    const-string v9, "Cannot render the RAW viewfinder"

    invoke-static {v0, v9, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 2250
    :goto_2
    if-nez v2, :cond_9

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewPosted:Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-virtual {v0, v11}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 2260
    if-eqz v3, :cond_8

    invoke-virtual {v3}, Landroid/media/Image;->close()V

    .line 2250
    :cond_8
    return-void

    .line 2251
    :cond_9
    :try_start_4
    iget-wide v12, p0, Lcom/prismraw/camera/CameraEngine;->lastRawPreviewAt:J

    cmp-long v4, v12, v5

    if-nez v4, :cond_b

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "RAW viewfinder frame for "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget-object v5, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v5}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, " timestamp="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v4, " discardedYuv="

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    if-eqz v4, :cond_a

    goto :goto_3

    :cond_a
    move v10, v11

    :goto_3
    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 2253
    :cond_b
    iput-wide v7, p0, Lcom/prismraw/camera/CameraEngine;->lastRawPreviewAt:J

    .line 2254
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    .line 2255
    nop

    .line 2256
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v4, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda46;

    invoke-direct {v4, p0, v0, v2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda46;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/graphics/Bitmap;)V

    invoke-virtual {v1, v4}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 2260
    if-eqz v3, :cond_c

    invoke-virtual {v3}, Landroid/media/Image;->close()V

    .line 2261
    :cond_c
    return-void

    .line 2260
    :cond_d
    :goto_4
    if-eqz v3, :cond_e

    invoke-virtual {v3}, Landroid/media/Image;->close()V

    .line 2242
    :cond_e
    return-void

    .line 2237
    :catchall_0
    move-exception v0

    if-eqz v3, :cond_f

    :try_start_5
    invoke-virtual {v3}, Landroid/media/Image;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_5

    :catchall_1
    move-exception v1

    invoke-virtual {v0, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_f
    :goto_5
    throw v0

    .line 2234
    :cond_10
    :goto_6
    return-void
.end method

.method private rawOrientation()I
    .locals 2

    .line 2227
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->stillDegrees()I

    move-result v0

    .line 2228
    const/16 v1, 0x5a

    if-ne v0, v1, :cond_0

    const/4 v0, 0x6

    goto :goto_0

    :cond_0
    const/16 v1, 0xb4

    if-ne v0, v1, :cond_1

    const/4 v0, 0x3

    goto :goto_0

    :cond_1
    const/16 v1, 0x10e

    if-ne v0, v1, :cond_2

    const/16 v0, 0x8

    goto :goto_0

    :cond_2
    const/4 v0, 0x1

    :goto_0
    return v0
.end method

.method private receiveNdkImage(ILandroid/media/ImageReader;)V
    .locals 5

    .line 489
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_c

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    if-eq p2, p1, :cond_0

    goto/16 :goto_4

    .line 490
    :cond_0
    nop

    .line 492
    const/4 p1, 0x0

    :try_start_0
    invoke-virtual {p2}, Landroid/media/ImageReader;->acquireNextImage()Landroid/media/Image;

    move-result-object p2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 493
    if-nez p2, :cond_2

    .line 509
    if-eqz p2, :cond_1

    invoke-virtual {p2}, Landroid/media/Image;->close()V

    .line 493
    :cond_1
    return-void

    .line 494
    :cond_2
    :try_start_1
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-eqz v0, :cond_6

    .line 495
    invoke-virtual {p2}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v0

    iget-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->ndkShutterTimestamp:J
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    cmp-long v0, v0, v2

    if-gtz v0, :cond_4

    .line 509
    if-eqz p2, :cond_3

    invoke-virtual {p2}, Landroid/media/Image;->close()V

    .line 495
    :cond_3
    return-void

    .line 496
    :cond_4
    :try_start_2
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    if-eqz v0, :cond_5

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    .line 497
    :cond_5
    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    .line 498
    nop

    .line 499
    :try_start_3
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->writeNdkIfReady()V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_1
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    goto :goto_0

    .line 500
    :cond_6
    :try_start_4
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    if-eqz v0, :cond_8

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-eqz v0, :cond_8

    .line 501
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    if-eqz v0, :cond_7

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    .line 502
    :cond_7
    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    .line 503
    nop

    .line 504
    :try_start_5
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->publishRawPreview()V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_1
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    goto :goto_0

    .line 509
    :cond_8
    move-object p1, p2

    :goto_0
    if-eqz p1, :cond_a

    invoke-virtual {p1}, Landroid/media/Image;->close()V

    goto :goto_2

    .line 506
    :catch_0
    move-exception p1

    goto :goto_1

    .line 509
    :catchall_0
    move-exception p2

    move-object v4, p2

    move-object p2, p1

    move-object p1, v4

    goto :goto_3

    .line 506
    :catch_1
    move-exception p2

    move-object v4, p2

    move-object p2, p1

    move-object p1, v4

    .line 507
    :goto_1
    :try_start_6
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-eqz v0, :cond_9

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "RAW \u63a5\u6536\u5931\u8d25\uff1a"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    .line 509
    :cond_9
    if-eqz p2, :cond_a

    invoke-virtual {p2}, Landroid/media/Image;->close()V

    .line 511
    :cond_a
    :goto_2
    return-void

    .line 509
    :catchall_1
    move-exception p1

    :goto_3
    if-eqz p2, :cond_b

    invoke-virtual {p2}, Landroid/media/Image;->close()V

    .line 510
    :cond_b
    throw p1

    .line 489
    :cond_c
    :goto_4
    return-void
.end method

.method private recoverOpenRoute(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V
    .locals 1

    .line 513
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->nextRoute()Lcom/prismraw/camera/CameraEngine$Lens;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    goto :goto_0

    .line 514
    :cond_0
    const/4 v0, 0x0

    invoke-direct {p0, p1, p2, v0}, Lcom/prismraw/camera/CameraEngine;->retryOpen(Landroid/graphics/SurfaceTexture;Ljava/lang/String;Z)V

    .line 515
    :goto_0
    return-void
.end method

.method private releaseStreams()V
    .locals 4

    .line 2495
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    .line 2496
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    invoke-virtual {v0}, Lcom/prismraw/camera/NdkCaptureSession;->close()V

    .line 2497
    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    .line 2499
    :cond_0
    const-wide/16 v2, 0x0

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewRevision:J

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->ndkShutterTimestamp:J

    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->ndkNewestFrameTimestamp:J

    .line 2500
    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 2501
    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->logicalOutputs:Z

    .line 2502
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearRawPreviewFrame()V

    .line 2503
    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    .line 2504
    iput-wide v2, p0, Lcom/prismraw/camera/CameraEngine;->lastRawPreviewAt:J

    .line 2505
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    invoke-virtual {v0}, Landroid/media/ImageReader;->close()V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    .line 2506
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->remosaicWriter:Landroid/media/ImageWriter;

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->remosaicWriter:Landroid/media/ImageWriter;

    invoke-virtual {v0}, Landroid/media/ImageWriter;->close()V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->remosaicWriter:Landroid/media/ImageWriter;

    .line 2507
    :cond_2
    invoke-static {p0}, Lcom/prismraw/camera/CameraPower;->retire(Lcom/prismraw/camera/CameraEngine;)V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    .line 2508
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    if-eqz v0, :cond_4

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    invoke-virtual {v0}, Landroid/media/ImageReader;->close()V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    .line 2509
    :cond_4
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    if-eqz v0, :cond_5

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    invoke-virtual {v0}, Landroid/view/Surface;->release()V

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->previewSurface:Landroid/view/Surface;

    .line 2510
    :cond_5
    return-void
.end method

.method private reportN7CaptureProgress(Lcom/prismraw/camera/JsrSfBurst;I)V
    .locals 3

    .line 2040
    iget v0, p1, Lcom/prismraw/camera/JsrSfBurst;->received:I

    .line 2041
    iget-boolean v1, p1, Lcom/prismraw/camera/JsrSfBurst;->n7:Z

    if-eqz v1, :cond_2

    if-eq v0, p2, :cond_2
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;
    iget-object v2, p1, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;
    array-length v2, v2
    invoke-virtual {v1, v0, v2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->received(II)V

    .line 2042
    const/4 v1, 0x1

    if-eq v0, v1, :cond_0

    iget-object v1, p1, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v1, v1

    if-eq v0, v1, :cond_0

    div-int/lit8 v1, v0, 0x5

    div-int/lit8 p2, p2, 0x5

    if-le v1, p2, :cond_1

    .line 2043
    :cond_0
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "RAW \u5df2\u63a5\u6536 "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "/"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object p1, p1, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length p1, p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 2044
    :cond_1
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance p2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda25;

    invoke-direct {p2, p0, v0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda25;-><init>(Lcom/prismraw/camera/CameraEngine;I)V

    invoke-virtual {p1, p2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 2046
    :cond_2
    return-void
.end method

.method private restorePreviewFocus()V
    .locals 9

    .line 1233
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    const/4 v1, 0x1

    .line 1239
    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    .line 1233
    const/4 v2, 0x0

    .line 1258
    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    .line 1233
    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    move v1, v2

    .line 1234
    :goto_0
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearFocus()V

    .line 1235
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-eqz v0, :cond_6

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-eqz v0, :cond_1

    goto/16 :goto_5

    .line 1236
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    const-string v8, "JCamFocus"

    if-eqz v0, :cond_3

    .line 1238
    if-eqz v1, :cond_2

    :try_start_0
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewRevision:J

    neg-long v3, v0

    .line 1239
    nop

    .line 1238
    const/4 v5, 0x0

    const/4 v6, 0x2

    move-object v2, p0

    invoke-direct/range {v2 .. v7}, Lcom/prismraw/camera/CameraEngine;->submitNdk(JZILjava/lang/Integer;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    .line 1240
    :catch_0
    move-exception v0

    .line 1241
    const-string v1, "Could not release NDK autofocus"

    invoke-static {v8, v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_2

    .line 1242
    :cond_2
    :goto_1
    nop

    .line 1243
    :goto_2
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 1244
    return-void

    .line 1246
    :cond_3
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-nez v0, :cond_4

    return-void

    .line 1247
    :cond_4
    if-nez v1, :cond_5

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    return-void

    .line 1250
    :cond_5
    :try_start_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CaptureRequest$Builder;->setTag(Ljava/lang/Object;)V

    .line 1251
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-direct {p0, v0, v2, v7}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1252
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-direct {p0, v0, v2, v1}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1253
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v1, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    const/4 v2, 0x2

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1254
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    invoke-virtual {v1}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v1

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->previewCallback:Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v0, v1, v2, v4}, Landroid/hardware/camera2/CameraCaptureSession;->capture(Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I
    :try_end_1
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1 .. :try_end_1} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_3

    .line 1258
    :catchall_0
    move-exception v0

    goto :goto_4

    .line 1255
    :catch_1
    move-exception v0

    .line 1256
    :try_start_2
    const-string v1, "Could not release autofocus"

    invoke-static {v8, v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 1258
    :goto_3
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v1, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-virtual {v0, v1, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1259
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 1260
    nop

    .line 1261
    return-void

    .line 1258
    :goto_4
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-virtual {v1, v2, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1259
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 1260
    throw v0

    .line 1235
    :cond_6
    :goto_5
    return-void
.end method

.method private retryOpen(Landroid/graphics/SurfaceTexture;Ljava/lang/String;Z)V
    .locals 8

    .line 525
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->openRetries:I

    const/4 v1, 0x3

    if-lt v0, v1, :cond_0

    invoke-direct {p0, p2}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    return-void

    .line 526
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 527
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->closeWorker()V

    .line 528
    iget v2, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    .line 529
    iget v3, p0, Lcom/prismraw/camera/CameraEngine;->openRetries:I

    add-int/lit8 v3, v3, 0x1

    iput v3, p0, Lcom/prismraw/camera/CameraEngine;->openRetries:I

    .line 530
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Waiting to reopen camera "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget-object v5, v0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, " ("

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, "/"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v6, "): "

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    const-string v6, "JCamCamera"

    invoke-static {v6, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 531
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "\u7b49\u5f85\u76f8\u673a\u6062\u590d\uff08"

    invoke-virtual {v4, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, "\uff09"

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x0

    invoke-direct {p0, v1, v3}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 532
    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda26;

    invoke-direct {v1, p0, v2, v0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda26;-><init>(Lcom/prismraw/camera/CameraEngine;ILcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    .line 535
    if-nez p3, :cond_1

    .line 536
    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->openRetry:Ljava/lang/Runnable;

    .line 537
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->openRetry:Ljava/lang/Runnable;

    const-wide/16 v0, 0x1f4

    invoke-virtual {p1, p2, v0, v1}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 538
    return-void

    .line 540
    :cond_1
    new-instance p1, Lcom/prismraw/camera/CameraEngine$3;

    invoke-direct {p1, p0, v2, v0, v1}, Lcom/prismraw/camera/CameraEngine$3;-><init>(Lcom/prismraw/camera/CameraEngine;ILcom/prismraw/camera/CameraEngine$Lens;Ljava/lang/Runnable;)V

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->retryAvailability:Landroid/hardware/camera2/CameraManager$AvailabilityCallback;

    .line 545
    new-instance p1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda27;

    invoke-direct {p1, p0, v2, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda27;-><init>(Lcom/prismraw/camera/CameraEngine;ILjava/lang/String;)V

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->openRetry:Ljava/lang/Runnable;

    .line 548
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine;->openRetry:Ljava/lang/Runnable;

    const-wide/16 v1, 0x2710

    invoke-virtual {p1, p3, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 550
    :try_start_0
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->manager:Landroid/hardware/camera2/CameraManager;

    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine;->retryAvailability:Landroid/hardware/camera2/CameraManager$AvailabilityCallback;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {p1, p3, v1}, Landroid/hardware/camera2/CameraManager;->registerAvailabilityCallback(Landroid/hardware/camera2/CameraManager$AvailabilityCallback;Landroid/os/Handler;)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 555
    goto :goto_0

    .line 551
    :catch_0
    move-exception p1

    .line 552
    const/4 p3, 0x0

    iput-object p3, p0, Lcom/prismraw/camera/CameraEngine;->retryAvailability:Landroid/hardware/camera2/CameraManager$AvailabilityCallback;

    .line 553
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Cannot observe availability for camera "

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-static {v6, p3, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 554
    invoke-direct {p0, p2}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    .line 556
    :goto_0
    return-void
.end method

.method private routeFailed(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V
    .locals 2

    .line 589
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->nextRoute()Lcom/prismraw/camera/CameraEngine$Lens;

    move-result-object v0

    .line 590
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 591
    if-eqz v0, :cond_0

    .line 592
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Retrying lens "

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v1, " via "

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v1, " after "

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v1}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const-string v1, "JCamCamera"

    invoke-static {v1, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 593
    invoke-direct {p0, v0, p1}, Lcom/prismraw/camera/CameraEngine;->openWorker(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    .line 594
    return-void

    .line 596
    :cond_0
    invoke-direct {p0, p2}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    .line 597
    return-void
.end method

.method private runShotAfterFocus()V
    .locals 2

    .line 1316
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    .line 1317
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    .line 1318
    if-eqz v0, :cond_0

    invoke-interface {v0}, Ljava/lang/Runnable;->run()V

    .line 1319
    :cond_0
    return-void
.end method

.method private setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "<T:",
            "Ljava/lang/Object;",
            ">(",
            "Landroid/hardware/camera2/CaptureRequest$Builder;",
            "Landroid/hardware/camera2/CaptureRequest$Key<",
            "TT;>;TT;)V"
        }
    .end annotation

    .line 941
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    invoke-interface {v0, p2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p1, p2, p3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 942
    :cond_0
    return-void
.end method

.method private startFocusHold(F)V
    .locals 2

    .line 1276
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusSettleTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1277
    new-instance v0, Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v1}, Lcom/prismraw/camera/CameraEngine$Lens;->maxDiopters()F

    move-result v1

    invoke-static {v1, p1}, Ljava/lang/Math;->min(FF)F

    move-result p1

    const/4 v1, 0x0

    invoke-static {v1, p1}, Ljava/lang/Math;->max(FF)F

    move-result p1

    invoke-direct {v0, p1}, Lcom/prismraw/camera/CameraEngine$FocusHold;-><init>(F)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    .line 1278
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 1279
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "HOLD lens="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " requested="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget v0, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->distance:F

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v0, "JCamFocus"

    invoke-static {v0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1280
    return-void
.end method

.method private startVerifiedLogicalPreview(Landroid/hardware/camera2/CameraCaptureSession;Landroid/media/ImageReader;Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;Ljava/lang/Runnable;Ljava/lang/Runnable;)V
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/hardware/camera2/CameraAccessException;
        }
    .end annotation

    .line 864
    move-object v9, p0

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    .line 896
    new-instance v10, Lcom/prismraw/camera/CameraEngine$1Verification;

    move-object v0, v10

    move-object v1, p0

    move-object v2, p2

    move-object v4, p3

    move-object v5, p4

    move-object/from16 v6, p5

    move-object v7, p1

    move-object/from16 v8, p6

    invoke-direct/range {v0 .. v8}, Lcom/prismraw/camera/CameraEngine$1Verification;-><init>(Lcom/prismraw/camera/CameraEngine;Landroid/media/ImageReader;Ljava/lang/String;Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;Ljava/lang/Runnable;Landroid/hardware/camera2/CameraCaptureSession;Ljava/lang/Runnable;)V

    .line 897
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    invoke-virtual {v0}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v0

    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    move-object v2, p1

    invoke-virtual {p1, v0, v10, v1}, Landroid/hardware/camera2/CameraCaptureSession;->setRepeatingRequest(Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I

    .line 898
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-static {v10}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda19;

    invoke-direct {v1, v10}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda19;-><init>(Lcom/prismraw/camera/CameraEngine$1Verification;)V

    const-wide/16 v2, 0x5dc

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 899
    return-void
.end method

.method private status(Ljava/lang/String;Z)V
    .locals 3

    .line 254
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    .line 255
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda45;

    invoke-direct {v2, p0, v0, p1, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda45;-><init>(Lcom/prismraw/camera/CameraEngine;ILjava/lang/String;Z)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 258
    return-void
.end method

.method private stillDegrees()I
    .locals 2

    .line 2223
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_ORIENTATION:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 2224
    if-nez v0, :cond_0

    const/4 v0, 0x0

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    :goto_0
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-boolean v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    if-eqz v1, :cond_1

    iget v1, p0, Lcom/prismraw/camera/CameraEngine;->deviceDegrees:I

    neg-int v1, v1

    goto :goto_1

    :cond_1
    iget v1, p0, Lcom/prismraw/camera/CameraEngine;->deviceDegrees:I

    :goto_1
    add-int/2addr v0, v1

    const/16 v1, 0x168

    invoke-static {v0, v1}, Ljava/lang/Math;->floorMod(II)I

    move-result v0

    return v0
.end method

.method private stopOpening(Ljava/lang/String;)V
    .locals 3

    .line 517
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->closeWorker()V

    .line 518
    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 519
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    .line 520
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda41;

    invoke-direct {v2, p0, v0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda41;-><init>(Lcom/prismraw/camera/CameraEngine;ILjava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 523
    return-void
.end method

.method private submitJsrSfBurst(JZZID)V
    .locals 27

    .line 1933
    move-object/from16 v1, p0

    move/from16 v0, p5

    const/16 v2, 0xa

    if-eq v0, v2, :cond_0

    const/4 v15, 0x1

    goto :goto_0

    :cond_0
    const/4 v15, 0x0

    .line 1934
    :goto_0
    if-eqz v15, :cond_1

    const-string v2, "JSR-Nano"

    goto :goto_1

    :cond_1
    const-string v2, "JSR-SF"

    :goto_1
    move-object v12, v2

    .line 1936
    :try_start_0
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    const/4 v3, 0x2

    invoke-virtual {v2, v3}, Landroid/hardware/camera2/CameraDevice;->createCaptureRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object v11

    .line 1937
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v2}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v2

    invoke-virtual {v11, v2}, Landroid/hardware/camera2/CaptureRequest$Builder;->addTarget(Landroid/view/Surface;)V

    .line 1938
    invoke-direct {v1, v11}, Lcom/prismraw/camera/CameraEngine;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;)V

    .line 1939
    nop

    .line 1941
    const/4 v2, 0x0

    invoke-static {v1, v11}, Lcom/prismraw/camera/RawTransaction;->applyBurst(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest$Builder;)J
    move-result-wide v9
    const-wide/16 v3, 0x0
    cmp-long v3, v9, v3
    if-eqz v3, :normal_exposure
    move-object v13, v2
    goto/16 :goto_3
    :normal_exposure

    if-eqz v15, :cond_4

    iget-boolean v3, v1, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v3, :cond_4

    .line 1942
    invoke-direct {v1, v0}, Lcom/prismraw/camera/CameraEngine;->nanoAutoExposure(I)Lcom/prismraw/camera/AutoExposure;

    move-result-object v3

    .line 1943
    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v5, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_EXPOSURE_TIME_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v4, v5}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v4

    move-object/from16 v16, v4

    check-cast v16, Landroid/util/Range;

    .line 1944
    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v5, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_SENSITIVITY_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v4, v5}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v4

    move-object/from16 v17, v4

    check-cast v17, Landroid/util/Range;

    .line 1945
    iget-wide v5, v1, Lcom/prismraw/camera/CameraEngine;->observedExposure:J

    iget v7, v1, Lcom/prismraw/camera/CameraEngine;->observedIso:I

    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 1946
    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->maxShutter()J

    move-result-wide v8

    iget-boolean v10, v1, Lcom/prismraw/camera/CameraEngine;->night602:Z

    if-eqz v10, :cond_2

    invoke-static {v4}, Lcom/prismraw/camera/CameraEngine;->nightMax(Lcom/prismraw/camera/CameraEngine$Lens;)J

    move-result-wide v8

    :cond_2
    invoke-virtual/range {v17 .. v17}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v4

    check-cast v4, Ljava/lang/Integer;

    invoke-virtual {v4}, Ljava/lang/Integer;->intValue()I

    move-result v10

    .line 1945
    move-object v4, v3

    invoke-virtual/range {v4 .. v10}, Lcom/prismraw/camera/AutoExposure;->recoverN7Underexposure(JIJI)Lcom/prismraw/camera/AutoExposure;

    move-result-object v4

    .line 1947
    invoke-virtual/range {v16 .. v16}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v5

    check-cast v5, Ljava/lang/Long;

    invoke-virtual {v5}, Ljava/lang/Long;->longValue()J

    move-result-wide v21

    invoke-virtual/range {v17 .. v17}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    invoke-virtual {v5}, Ljava/lang/Integer;->intValue()I

    move-result v23

    move-object/from16 v18, v4

    move-wide/from16 v19, p6

    invoke-virtual/range {v18 .. v23}, Lcom/prismraw/camera/AutoExposure;->withHighlightHeadroom(DJI)Lcom/prismraw/camera/AutoExposure;

    move-result-object v5

    .line 1948
    iget-wide v6, v5, Lcom/prismraw/camera/AutoExposure;->shutterNs:J

    iget v8, v5, Lcom/prismraw/camera/AutoExposure;->iso:I

    invoke-virtual {v4, v6, v7, v8}, Lcom/prismraw/camera/AutoExposure;->ratioTo(JI)D

    move-result-wide v6

    const-wide/high16 v8, 0x3ff0000000000000L    # 1.0

    cmpl-double v6, v6, v8

    if-lez v6, :cond_3

    move-object v6, v4

    goto :goto_2

    :cond_3
    move-object v6, v2

    .line 1949
    :goto_2
    invoke-direct {v1, v11, v5}, Lcom/prismraw/camera/CameraEngine;->applyStillExposure(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/AutoExposure;)J

    move-result-wide v7

    .line 1950
    const-string v5, "JCamExposure"

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "N7 highlightScale="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    move-wide/from16 v13, p6

    invoke-virtual {v9, v13, v14}, Ljava/lang/StringBuilder;->append(D)Ljava/lang/StringBuilder;

    move-result-object v9

    const-string v10, " baseNs="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    iget-wide v13, v3, Lcom/prismraw/camera/AutoExposure;->shutterNs:J

    invoke-virtual {v9, v13, v14}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v9

    const-string v10, " baseIso="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    iget v3, v3, Lcom/prismraw/camera/AutoExposure;->iso:I

    invoke-virtual {v9, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v9, " recoveredNs="

    invoke-virtual {v3, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v9, v4, Lcom/prismraw/camera/AutoExposure;->shutterNs:J

    invoke-virtual {v3, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v5, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1952
    move-object v13, v6

    move-wide v9, v7

    goto :goto_3

    .line 1953
    :cond_4
    invoke-direct {v1, v11}, Lcom/prismraw/camera/CameraEngine;->applyStillExposure(Landroid/hardware/camera2/CaptureRequest$Builder;)J

    move-result-wide v7

    move-object v13, v2

    move-wide v9, v7

    .line 1955
    :goto_3
    iget-wide v3, v1, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J

    const-wide/16 v5, 0x0

    cmp-long v3, v3, v5

    if-lez v3, :cond_5

    .line 1956
    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->SENSOR_FRAME_DURATION:Landroid/hardware/camera2/CaptureRequest$Key;

    iget-wide v4, v1, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J

    invoke-static {v4, v5, v9, v10}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    invoke-static {v4, v5}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v4

    invoke-direct {v1, v11, v3, v4}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1958
    :cond_5
    iget-object v3, v1, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-nez v3, :cond_6

    iget-object v3, v1, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    if-nez v3, :cond_6

    iget-object v3, v1, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v3}, Lcom/prismraw/camera/CameraEngine$Lens;->maxDiopters()F

    move-result v3

    const/4 v4, 0x0

    cmpl-float v3, v3, v4

    if-lez v3, :cond_6

    .line 1959
    iget v3, v1, Lcom/prismraw/camera/CameraEngine;->observedFocus:F

    invoke-direct {v1, v11, v3}, Lcom/prismraw/camera/CameraEngine;->applyFixedFocus(Landroid/hardware/camera2/CaptureRequest$Builder;F)V

    .line 1961
    :cond_6
    sget-object v3, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v5, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AWB_LOCK_AVAILABLE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v4, v5}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_7

    .line 1962
    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AWB_LOCK:Landroid/hardware/camera2/CaptureRequest$Key;

    const/4 v4, 0x1

    invoke-static {v4}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v5

    invoke-direct {v1, v11, v3, v5}, Lcom/prismraw/camera/CameraEngine;->setIfAvailable(Landroid/hardware/camera2/CaptureRequest$Builder;Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1964
    :cond_7
    invoke-static {v1, v11}, Lcom/prismraw/camera/CameraPower;->still(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest$Builder;)V

    new-instance v14, Ljava/util/ArrayList;

    invoke-direct {v14, v0}, Ljava/util/ArrayList;-><init>(I)V

    .line 1965
    const/4 v3, 0x0

    :goto_4
    if-ge v3, v0, :cond_8

    .line 1966
    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-virtual {v11, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->setTag(Ljava/lang/Object;)V

    .line 1967
    invoke-virtual {v11}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v4

    invoke-interface {v14, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 1965
    add-int/lit8 v3, v3, 0x1

    goto :goto_4

    .line 1969
    :cond_8
    if-eqz v15, :cond_9

    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-virtual {v2}, Landroid/content/Context;->getCacheDir()Ljava/io/File;

    move-result-object v2

    iget-object v3, v1, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    iget v3, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    .line 1970
    invoke-virtual {v4}, Landroid/media/ImageReader;->getWidth()I

    move-result v4

    iget-object v5, v1, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v5}, Landroid/media/ImageReader;->getHeight()I

    move-result v5

    .line 1969
    invoke-static {v1, v0}, Lcom/prismraw/camera/PowerInventory;->beforeSpool(Lcom/prismraw/camera/CameraEngine;I)V

    invoke-static {v2, v3, v4, v5, v0}, Lcom/prismraw/camera/JsrSfBurst;->prepareSpool(Ljava/io/File;IIII)Ljava/io/File;

    move-result-object v2
    invoke-static {v1, v2}, Lcom/prismraw/camera/Processing;->spool(Lcom/prismraw/camera/CameraEngine;Ljava/io/File;)V

    move-object/from16 v18, v2

    goto :goto_5

    .line 1970
    :cond_9
    move-object/from16 v18, v2

    .line 1971
    :goto_5
    new-instance v7, Lcom/prismraw/camera/JsrSfBurst;

    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v2, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->rawOrientation()I

    move-result v4

    iget-wide v5, v1, Lcom/prismraw/camera/CameraEngine;->latestCaptureTimestamp:J

    move-object v2, v7

    move-wide/from16 v19, v5

    move-wide/from16 v5, p1

    move-object/from16 p6, v14

    move-object v14, v7

    move-wide/from16 v7, v19

    move-wide/from16 v24, v9

    move/from16 v9, p3

    move/from16 v10, p4

    move-object v0, v11

    move/from16 v11, p5

    move-object/from16 v26, v12

    move-object/from16 v12, v18

    invoke-direct/range {v2 .. v12}, Lcom/prismraw/camera/JsrSfBurst;-><init>(Landroid/hardware/camera2/CameraCharacteristics;IJJZZILjava/io/File;)V

    .line 1973
    iput-object v13, v14, Lcom/prismraw/camera/JsrSfBurst;->n7UntrimmedExposure:Lcom/prismraw/camera/AutoExposure;

    .line 1974
    if-eqz v15, :cond_c

    iget-boolean v2, v1, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v2, :cond_c

    .line 1975
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_COMPENSATION_STEP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v2, v3}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/util/Rational;

    .line 1976
    if-eqz v2, :cond_b

    invoke-virtual {v2}, Landroid/util/Rational;->isFinite()Z

    move-result v3

    if-nez v3, :cond_a

    goto :goto_6

    :cond_a
    iget v3, v1, Lcom/prismraw/camera/CameraEngine;->ev:I

    int-to-double v3, v3

    invoke-virtual {v2}, Landroid/util/Rational;->doubleValue()D

    move-result-wide v5

    mul-double/2addr v3, v5

    goto :goto_7

    :cond_b
    :goto_6
    const-wide/16 v3, 0x0

    :goto_7
    invoke-static {v3, v4}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v2

    iput-object v2, v14, Lcom/prismraw/camera/JsrSfBurst;->n7AutoEv:Ljava/lang/Double;

    .line 1978
    :cond_c
    iput-object v14, v1, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    .line 1979
    const/4 v2, 0x1

    iput-boolean v2, v1, Lcom/prismraw/camera/CameraEngine;->busy:Z

    .line 1980
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v2

    iput-wide v2, v14, Lcom/prismraw/camera/JsrSfBurst;->submittedAt:J

    .line 1981
    if-eqz v15, :cond_d

    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "\u63d0\u4ea4 RAW \u8fde\u62cd  "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v4}, Landroid/media/ImageReader;->getWidth()I

    move-result v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "\u00d7"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v4}, Landroid/media/ImageReader;->getHeight()I

    move-result v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "  format="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    iget v4, v4, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "  shutterNs="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    move-wide/from16 v7, v24

    invoke-virtual {v3, v7, v8}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "  ISO="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    sget-object v4, Landroid/hardware/camera2/CaptureRequest;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 1983
    invoke-virtual {v0, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->get(Landroid/hardware/camera2/CaptureRequest$Key;)Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 1981
    invoke-virtual {v2, v0}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    goto :goto_8

    :cond_d
    move-wide/from16 v7, v24

    .line 1984
    :goto_8
    iget-object v0, v1, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$8;

    move/from16 v3, p5

    invoke-direct {v2, v1, v14, v15, v3}, Lcom/prismraw/camera/CameraEngine$8;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/JsrSfBurst;ZI)V

    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    move-object/from16 v5, p6

    invoke-virtual {v0, v5, v2, v4}, Landroid/hardware/camera2/CameraCaptureSession;->captureBurst(Ljava/util/List;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I

    .line 2031
    iget-wide v4, v1, Lcom/prismraw/camera/CameraEngine;->minBurstFrameDuration:J

    invoke-static {v4, v5, v7, v8}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    int-to-long v6, v3

    mul-long/2addr v4, v6

    const-wide/32 v6, 0xf4240

    div-long/2addr v4, v6

    .line 2032
    iget-object v0, v1, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    const-wide/16 v6, 0x2

    mul-long/2addr v4, v6

    const-wide/16 v6, 0x2710

    add-long/2addr v4, v6

    const-wide/16 v6, 0x4e20

    invoke-static {v6, v7, v4, v5}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    invoke-virtual {v0, v2, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    move-object/from16 v2, v26

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " \u6b63\u5728\u8fde\u62cd "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " \u5f20 RAW"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const/4 v2, 0x0

    invoke-direct {v1, v0, v2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 2036
    goto :goto_9

    .line 2034
    :catch_0
    move-exception v0

    .line 2035
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "JSR-SF \u8fde\u62cd\u5931\u8d25\uff1a"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 2037
    :goto_9
    return-void
.end method

.method private submitNdk(JZILjava/lang/Integer;)V
    .locals 21
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 1101
    move-object/from16 v0, p0

    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AF_AVAILABLE_MODES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [I

    .line 1102
    const/4 v2, -0x1

    const/4 v3, 0x4

    const/4 v4, 0x0

    const/4 v5, 0x1

    if-eqz p5, :cond_0

    invoke-virtual/range {p5 .. p5}, Ljava/lang/Integer;->intValue()I

    move-result v1

    move v15, v1

    goto :goto_0

    :cond_0
    iget-object v6, v0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-eqz v6, :cond_1

    move v15, v4

    goto :goto_0

    .line 1103
    :cond_1
    iget-object v6, v0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    if-eqz v6, :cond_2

    move v15, v5

    goto :goto_0

    .line 1104
    :cond_2
    invoke-static {v1, v3}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v6

    if-eqz v6, :cond_3

    move v15, v3

    goto :goto_0

    .line 1105
    :cond_3
    invoke-static {v1, v5}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v1

    if-eqz v1, :cond_4

    move v15, v5

    goto :goto_0

    :cond_4
    move v15, v2

    .line 1106
    :goto_0
    nop

    .line 1107
    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    const/4 v6, 0x0

    if-eqz v1, :cond_5

    .line 1108
    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$TapFocus;->region:[Landroid/hardware/camera2/params/MeteringRectangle;

    aget-object v1, v1, v4

    .line 1109
    invoke-virtual {v1}, Landroid/hardware/camera2/params/MeteringRectangle;->getRect()Landroid/graphics/Rect;

    move-result-object v7

    .line 1110
    const/4 v8, 0x5

    new-array v8, v8, [I

    iget v9, v7, Landroid/graphics/Rect;->left:I

    aput v9, v8, v4

    iget v9, v7, Landroid/graphics/Rect;->top:I

    aput v9, v8, v5

    const/4 v9, 0x2

    iget v10, v7, Landroid/graphics/Rect;->right:I

    aput v10, v8, v9

    const/4 v9, 0x3

    iget v7, v7, Landroid/graphics/Rect;->bottom:I

    aput v7, v8, v9

    invoke-virtual {v1}, Landroid/hardware/camera2/params/MeteringRectangle;->getMeteringWeight()I

    move-result v1

    aput v1, v8, v3

    move-object/from16 v18, v8

    goto :goto_1

    .line 1107
    :cond_5
    move-object/from16 v18, v6

    .line 1112
    :goto_1
    const-wide/16 v7, 0x0

    cmp-long v1, p1, v7

    if-lez v1, :cond_6

    iget-boolean v3, v0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-nez v3, :cond_6

    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v3}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v3

    if-eqz v3, :cond_6

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->autoExposure()Lcom/prismraw/camera/AutoExposure;

    move-result-object v6

    .line 1113
    :cond_6
    if-eqz v6, :cond_7

    iget v3, v6, Lcom/prismraw/camera/AutoExposure;->iso:I

    :goto_2
    move v10, v3

    goto :goto_3

    :cond_7
    iget-boolean v3, v0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v3, :cond_8

    iget v3, v0, Lcom/prismraw/camera/CameraEngine;->iso:I

    goto :goto_2

    :cond_8
    move v10, v4

    .line 1114
    :goto_3
    if-eqz v6, :cond_9

    iget-wide v6, v6, Lcom/prismraw/camera/AutoExposure;->shutterNs:J

    :goto_4
    move-wide v11, v6

    goto :goto_5

    :cond_9
    iget-boolean v3, v0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v3, :cond_a

    iget-wide v6, v0, Lcom/prismraw/camera/CameraEngine;->exposure:J

    goto :goto_4

    :cond_a
    move-wide v11, v7

    .line 1115
    :goto_5
    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v6, Landroid/hardware/camera2/CameraCharacteristics;->STATISTICS_INFO_AVAILABLE_LENS_SHADING_MAP_MODES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v3, v6}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, [I

    .line 1116
    sget-object v6, Landroid/os/Build;->MODEL:Ljava/lang/String;

    sget-object v7, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v6, v7}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v6

    const-string v7, "SM-S908B"

    invoke-virtual {v6, v7}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v6

    .line 1117
    xor-int/2addr v6, v5

    if-lez v1, :cond_b

    iget-object v7, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v7, v7, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v8, Landroid/hardware/camera2/CaptureRequest;->STATISTICS_OIS_DATA_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-interface {v7, v8}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_b

    iget-object v7, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v8, Landroid/hardware/camera2/CameraCharacteristics;->STATISTICS_INFO_AVAILABLE_OIS_DATA_MODES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 1118
    invoke-virtual {v7, v8}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v7

    check-cast v7, [I

    invoke-static {v7, v5}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v7

    if-eqz v7, :cond_b

    move/from16 v20, v5

    goto :goto_6

    :cond_b
    move/from16 v20, v4

    .line 1120
    :goto_6
    iget-object v7, v0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    iget v13, v0, Lcom/prismraw/camera/CameraEngine;->ev:I

    iget-boolean v8, v0, Lcom/prismraw/camera/CameraEngine;->awbLock:Z

    if-eqz v8, :cond_c

    sget-object v8, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    iget-object v9, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v14, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AWB_LOCK_AVAILABLE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 1121
    invoke-virtual {v9, v14}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v9

    invoke-virtual {v8, v9}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_c

    move v14, v5

    goto :goto_7

    :cond_c
    move v14, v4

    .line 1122
    :goto_7
    iget-object v4, v0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-nez v4, :cond_d

    const/high16 v0, -0x40800000    # -1.0f

    goto :goto_8

    :cond_d
    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget v0, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->distance:F

    :goto_8
    move/from16 v16, v0

    if-gez v15, :cond_e

    move/from16 v17, v2

    goto :goto_9

    :cond_e
    move/from16 v17, p4

    .line 1123
    :goto_9
    if-lez v1, :cond_f

    invoke-static {v3, v6}, Lcom/prismraw/camera/CameraEngine;->has([II)Z

    move-result v0

    if-eqz v0, :cond_f

    move/from16 v19, v6

    goto :goto_a

    :cond_f
    move/from16 v19, v2

    .line 1120
    :goto_a
    move-object v6, v7

    move-wide/from16 v7, p1

    move/from16 v9, p3

    invoke-virtual/range {v6 .. v20}, Lcom/prismraw/camera/NdkCaptureSession;->submit(JZIJIZIFI[IIZ)V

    .line 1124
    return-void
.end method

.method private submitNdkPreview()V
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 1093
    iget-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkPreviewRevision:J

    neg-long v3, v0

    const/4 v6, 0x0

    const/4 v7, 0x0

    const/4 v5, 0x1

    move-object v2, p0

    invoke-direct/range {v2 .. v7}, Lcom/prismraw/camera/CameraEngine;->submitNdk(JZILjava/lang/Integer;)V

    .line 1094
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget-boolean v0, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->submitted:Z

    if-nez v0, :cond_0

    .line 1095
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    const/4 v1, 0x1

    iput-boolean v1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->submitted:Z

    .line 1096
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusSettleTimeout:Ljava/lang/Runnable;

    const-wide/16 v2, 0x5dc

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1098
    :cond_0
    return-void
.end method

.method private submitPreview()V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/hardware/camera2/CameraAccessException;
        }
    .end annotation

    .line 1074
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;)V

    .line 1075
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-nez v1, :cond_0

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    goto :goto_0

    :cond_0
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    :goto_0
    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CaptureRequest$Builder;->setTag(Ljava/lang/Object;)V
    invoke-static {p0, v0}, Lcom/prismraw/camera/CameraPower;->preview(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest$Builder;)V


    .line 1076
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    invoke-virtual {v1}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v1

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->previewCallback:Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v0, v1, v2, v3}, Landroid/hardware/camera2/CameraCaptureSession;->setRepeatingRequest(Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I

    .line 1077
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    iget-boolean v0, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->submitted:Z

    if-nez v0, :cond_1

    .line 1078
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->focusHold:Lcom/prismraw/camera/CameraEngine$FocusHold;

    const/4 v1, 0x1

    iput-boolean v1, v0, Lcom/prismraw/camera/CameraEngine$FocusHold;->submitted:Z

    .line 1079
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->focusSettleTimeout:Ljava/lang/Runnable;

    const-wide/16 v2, 0x5dc

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1081
    :cond_1
    return-void
.end method

.method private submitRemosaic(J)V
    .locals 5

    .line 2314
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    .line 2315
    iget-wide v1, p0, Lcom/prismraw/camera/CameraEngine;->captureSequence:J

    .line 2317
    :try_start_0
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->device:Landroid/hardware/camera2/CameraDevice;

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->remosaicInputResult:Landroid/hardware/camera2/TotalCaptureResult;

    invoke-virtual {v3, v4}, Landroid/hardware/camera2/CameraDevice;->createReprocessCaptureRequest(Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/CaptureRequest$Builder;

    move-result-object v3

    .line 2318
    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    invoke-virtual {v4}, Landroid/media/ImageReader;->getSurface()Landroid/view/Surface;

    move-result-object v4

    invoke-virtual {v3, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->addTarget(Landroid/view/Surface;)V

    .line 2319
    invoke-static {p1, p2}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p1

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->remosaicTimestamp:Ljava/lang/Long;

    .line 2320
    const/4 p1, 0x1

    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->remosaicSubmitted:Z

    .line 2321
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->remosaicWriter:Landroid/media/ImageWriter;

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {p1, p2}, Landroid/media/ImageWriter;->queueInputImage(Landroid/media/Image;)V

    .line 2322
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    .line 2323
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    .line 2324
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->remosaicInputResult:Landroid/hardware/camera2/TotalCaptureResult;

    .line 2325
    const-string p1, "\u6b63\u5728\u786c\u4ef6\u91cd\u6392 RAW"

    const/4 p2, 0x0

    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 2326
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    invoke-virtual {v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object p2

    new-instance v3, Lcom/prismraw/camera/CameraEngine$10;

    invoke-direct {v3, p0, v0, v1, v2}, Lcom/prismraw/camera/CameraEngine$10;-><init>(Lcom/prismraw/camera/CameraEngine;IJ)V

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {p1, p2, v3, v0}, Landroid/hardware/camera2/CameraCaptureSession;->capture(Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 2341
    goto :goto_0

    :catch_0
    move-exception p1

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "\u786c\u4ef6\u91cd\u6392\u5931\u8d25\uff1a"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 2342
    :goto_0
    return-void
.end method

.method private submitVivoHdrBurst(Landroid/hardware/camera2/CaptureRequest$Builder;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;JILcom/prismraw/camera/VivoHdrSchedule$Frame;[I[Lcom/prismraw/camera/VivoHdrSchedule$Slot;ZIJ)V
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 1714
    move-object/from16 v7, p7

    move-object/from16 v8, p8

    move-object v9, p0

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_SENSITIVITY_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    move-object v10, v0

    check-cast v10, Landroid/util/Range;

    .line 1715
    if-nez v8, :cond_0

    .line 1716
    invoke-virtual {v10}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v6

    move-object/from16 v0, p7

    move-object/from16 v1, p6

    move-wide v2, p3

    move/from16 v4, p5

    move-object v5, p2

    invoke-static/range {v0 .. v6}, Lcom/prismraw/camera/VivoHdrSchedule;->projectProRawCapture([ILcom/prismraw/camera/VivoHdrSchedule$Frame;JILcom/prismraw/camera/VivoHdrSchedule$Sensor;I)[Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;

    move-result-object v0

    move-object v3, p2

    move-object/from16 v2, p6

    move-object v6, v0

    goto :goto_0

    .line 1717
    :cond_0
    invoke-virtual {v10}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    move-object v3, p2

    move-object/from16 v2, p6

    invoke-static {v7, v2, v8, p2, v0}, Lcom/prismraw/camera/VivoHdrSchedule;->projectBracket([ILcom/prismraw/camera/VivoHdrSchedule$Frame;[Lcom/prismraw/camera/VivoHdrSchedule$Slot;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;I)[Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;

    move-result-object v0

    move-object v6, v0

    .line 1718
    :goto_0
    invoke-virtual {v10}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v4

    move-object/from16 v0, p7

    move-object v1, v6

    move-object/from16 v2, p6

    move-object v3, p2

    move/from16 v5, p10

    invoke-static/range {v0 .. v5}, Lcom/prismraw/camera/VivoHdrSchedule;->applyCamera2PreviewEcho([I[Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;Lcom/prismraw/camera/VivoHdrSchedule$Frame;Lcom/prismraw/camera/VivoHdrSchedule$Sensor;II)V

    .line 1719
    if-eqz v8, :cond_3

    .line 1720
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    .line 1721
    const/4 v1, 0x0

    :goto_1
    array-length v2, v7

    if-ge v1, v2, :cond_2

    .line 1722
    aget-object v2, v6, v1

    .line 1723
    if-eqz v2, :cond_1

    const/16 v3, 0x20

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v3

    aget v4, v7, v1

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const/16 v4, 0x3a

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v4, v2, Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;->timeNs:J

    invoke-virtual {v3, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    .line 1724
    const-string v4, "ns@"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget v2, v2, Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;->iso:I

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 1721
    :cond_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_1

    .line 1726
    :cond_2
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "AUTO_BRACKET"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "JCamVivoHdr"

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1728
    :cond_3
    const/4 v5, 0x0

    move-object v0, p0

    move-object v1, p1

    move-object/from16 v2, p7

    move-object v3, v6

    move/from16 v4, p9

    move-wide/from16 v6, p11

    invoke-direct/range {v0 .. v7}, Lcom/prismraw/camera/CameraEngine;->submitVivoHdrRequests(Landroid/hardware/camera2/CaptureRequest$Builder;[I[Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;ZZJ)V

    .line 1729
    return-void
.end method

.method private submitVivoHdrRequests(Landroid/hardware/camera2/CaptureRequest$Builder;[I[Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;ZZJ)V
    .locals 17
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 1733
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    move-object/from16 v2, p2

    invoke-static/range {p4 .. p5}, Lcom/prismraw/camera/VivoHdrBurst;->modeName(ZZ)Ljava/lang/String;

    move-result-object v13

    .line 1734
    array-length v3, v2

    const/4 v4, 0x2

    if-eqz p4, :cond_0

    move v5, v4

    goto :goto_0

    :cond_0
    const/4 v5, 0x0

    :goto_0
    add-int/2addr v3, v5

    new-array v3, v3, [I

    .line 1735
    nop

    .line 1736
    new-instance v15, Ljava/util/ArrayList;

    array-length v5, v2

    invoke-direct {v15, v5}, Ljava/util/ArrayList;-><init>(I)V

    .line 1737
    nop

    .line 1738
    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    :goto_1
    array-length v8, v2

    const/4 v12, 0x1

    if-ge v5, v8, :cond_6

    .line 1739
    aget v8, v2, v5

    .line 1740
    aget-object v9, p3, v5

    .line 1741
    if-nez v9, :cond_1

    goto :goto_4

    .line 1742
    :cond_1
    iget-wide v10, v9, Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;->timeNs:J

    iget v9, v9, Lcom/prismraw/camera/VivoHdrSchedule$CameraExposure;->iso:I

    invoke-direct {v0, v1, v10, v11, v9}, Lcom/prismraw/camera/CameraEngine;->applyVivoHdrExposure(Landroid/hardware/camera2/CaptureRequest$Builder;JI)V

    .line 1743
    const/16 v9, -0x64

    if-ne v8, v9, :cond_2

    move v9, v12

    goto :goto_2

    :cond_2
    const/16 v9, -0xc8

    if-ne v8, v9, :cond_3

    move v9, v4

    goto :goto_2

    :cond_3
    const/4 v9, 0x0

    .line 1744
    :goto_2
    if-eqz p4, :cond_4

    if-eqz v9, :cond_4

    and-int v10, v7, v9

    if-nez v10, :cond_4

    move v12, v4

    .line 1745
    :cond_4
    or-int/2addr v7, v9

    .line 1746
    const/4 v9, 0x0

    :goto_3
    if-ge v9, v12, :cond_5

    .line 1747
    invoke-static {v6}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v10

    invoke-virtual {v1, v10}, Landroid/hardware/camera2/CaptureRequest$Builder;->setTag(Ljava/lang/Object;)V

    .line 1748
    add-int/lit8 v10, v6, 0x1

    aput v8, v3, v6

    .line 1749
    invoke-virtual/range {p1 .. p1}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v6

    invoke-interface {v15, v6}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 1746
    add-int/lit8 v9, v9, 0x1

    move v6, v10

    goto :goto_3

    .line 1738
    :cond_5
    :goto_4
    add-int/lit8 v5, v5, 0x1

    goto :goto_1

    .line 1752
    :cond_6
    invoke-static {v3, v6}, Ljava/util/Arrays;->copyOf([II)[I

    move-result-object v10

    .line 1753
    new-instance v11, Lcom/prismraw/camera/VivoHdrBurst;

    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v1, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->rawOrientation()I

    move-result v4

    iget-wide v5, v0, Lcom/prismraw/camera/CameraEngine;->latestCaptureTimestamp:J

    move-object v1, v11

    move-object v7, v10

    move/from16 v8, p4

    move/from16 v9, p5

    move-object/from16 p1, v10

    move-object v14, v11

    move-wide/from16 v10, p6

    move-object/from16 v16, v13

    move v13, v12

    move-object v12, v15

    invoke-direct/range {v1 .. v12}, Lcom/prismraw/camera/VivoHdrBurst;-><init>(Landroid/content/Context;Landroid/hardware/camera2/CameraCharacteristics;IJ[IZZJLjava/util/List;)V

    .line 1755
    iput-object v14, v0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    .line 1756
    iput-boolean v13, v0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    .line 1757
    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$7;

    move-object/from16 v3, v16

    invoke-direct {v2, v0, v14, v3}, Lcom/prismraw/camera/CameraEngine$7;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/VivoHdrBurst;Ljava/lang/String;)V

    iget-object v4, v0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v1, v15, v2, v4}, Landroid/hardware/camera2/CameraCaptureSession;->captureBurst(Ljava/util/List;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I

    .line 1785
    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    const-wide/16 v4, 0x4e20

    invoke-virtual {v1, v2, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1786
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " \u6b63\u5728\u8fde\u62cd "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    move-object/from16 v2, p1

    array-length v2, v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " \u5f20 RAW"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1787
    return-void
.end method

.method private switchToIndependent(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V
    .locals 2

    .line 583
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 584
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Logical session accepted after physical refusal; trying "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " for "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 585
    invoke-virtual {v1}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 584
    const-string v1, "JCamCamera"

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 586
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->openWorker(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    .line 587
    return-void
.end method

# Snapshot the same engine metadata before handing off a single DNG or after an inline write.
.method final singleMetadata(Lorg/json/JSONObject;Ljava/lang/String;)V
    .locals 11
    move-object v9, p0
    move-object v6, p2
    const/4 v1, 0x0
    const/4 v2, 0x1
    move-object v0, p1

    const-string v3, "sensorOutput"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v7, v7, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 2368
    move-object v0, p1

    const-string v3, "maximumResolution"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    iget-boolean v7, v7, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 2369
    move-object v0, p1

    const-string v3, "hardwareRemosaic"

    iget-boolean v7, v9, Lcom/prismraw/camera/CameraEngine;->remosaicSubmitted:Z

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 2370
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-eqz v0, :cond_e

    .line 2371
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v0, v0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    iget-boolean v0, v0, Lcom/prismraw/camera/VendorDcg;->lofic:Z

    if-eqz v0, :cond_d

    move-object v0, p1

    const-string v3, "requestedLofic"

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    goto :goto_4

    .line 2372
    :cond_d
    move-object v0, p1

    const-string v3, "requestedDcgWord"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v7, v7, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    iget v7, v7, Lcom/prismraw/camera/VendorDcg;->word:I

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 2373
    :goto_4
    :try_start_1
    move-object v0, p1

    const-string v3, "observedHdrTags"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    invoke-static {v7}, Lcom/prismraw/camera/VendorDcg;->observed(Landroid/hardware/camera2/CaptureResult;)Lorg/json/JSONObject;

    move-result-object v7

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_5

    .line 2374
    :catch_0
    move-exception v0

    const-string v3, "JCam"

    const-string v7, "HDR capture metadata unavailable"

    invoke-static {v3, v7, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_5
    nop

    .line 2376
    :cond_e
    if-eqz v6, :cond_f

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    move-object v3, p1

    invoke-static {v0, v3}, Lcom/prismraw/camera/CameraEngine;->captureTuning(Landroid/hardware/camera2/CaptureResult;Lorg/json/JSONObject;)V

    move-object v0, p1

    const-string v3, "lensEquivalent"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget v7, v7, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    float-to-double v7, v7

    invoke-virtual {v0, v3, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    .line 2377
    :cond_f
    move-object v0, p1

    const-string v3, "cameraId"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v7, v7, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-object v0, p1

    const-string v3, "openCameraId"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v7, v7, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 2378
    move-object v0, p1

    const-string v3, "requestedSensorOutput"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v7, v7, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 2379
    move-object v0, p1

    const-string v3, "requestedSessionOpMode"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v7, v7, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v7, :cond_10

    move v7, v1

    goto :goto_6

    :cond_10
    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v7, v7, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    iget v7, v7, Lcom/prismraw/camera/CameraProfile;->sessionOpMode:I

    :goto_6
    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 2380
    move-object v0, p1

    const-string v3, "actualSensorPixelMode"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v8, Landroid/hardware/camera2/CaptureResult;->SENSOR_PIXEL_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v7, v8}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v7

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 2381
    move-object v0, p1

    const-string v3, "activePhysicalId"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v8, Landroid/hardware/camera2/CaptureResult;->LOGICAL_MULTI_CAMERA_ACTIVE_PHYSICAL_ID:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v7, v8}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v7

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 2382
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    if-eqz v0, :cond_12

    move-object v0, p1

    const-string v3, "rawViewfinder"

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v3, "discardedYuv"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    if-eqz v7, :cond_11

    move v7, v2

    goto :goto_7

    :cond_11
    move v7, v1

    .line 2383
    :goto_7
    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 2384
    :cond_12
    iget-boolean v0, v9, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v0, :cond_13

    move-object v0, p1

    iget-object v3, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    invoke-static {v0, v3}, Lcom/prismraw/camera/RawStore;->addRawFrameMetadata(Lorg/json/JSONObject;Landroid/hardware/camera2/CaptureResult;)V

    .line 2385
    :cond_13
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    invoke-virtual {v0}, Landroid/hardware/camera2/CaptureResult;->getRequest()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v0

    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AWB_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-virtual {v0, v3}, Landroid/hardware/camera2/CaptureRequest;->get(Landroid/hardware/camera2/CaptureRequest$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 2386
    if-eqz v6, :cond_14

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-static {v0, v3}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_14

    move v0, v2

    goto :goto_8

    :cond_14
    move v0, v1

    .line 2387
    :goto_8
    move-object v3, p1

    const-string v7, "actualAwbMode"

    iget-object v8, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v10, Landroid/hardware/camera2/CaptureResult;->CONTROL_AWB_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v8, v10}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v8

    invoke-virtual {v3, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "actualWbGains"

    iget-object v8, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v10, Landroid/hardware/camera2/CaptureResult;->COLOR_CORRECTION_GAINS:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v8, v10}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v8

    invoke-static {v8}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v3, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "requested5000K"

    invoke-virtual {v3, v7, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v3, "deviceDegrees"

    iget v7, v9, Lcom/prismraw/camera/CameraEngine;->deviceDegrees:I

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v3, "exposureNs"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v8, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v7, v8}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v7

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v3, "iso"

    iget-object v7, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v8, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v7, v8}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v7

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    return-void
.end method

.method private tryWrite()V
    .locals 17

    .line 2344
    move-object/from16 v9, p0
    invoke-static {v9}, Lcom/prismraw/camera/RawTransaction;->saved(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/RawStore$Saved;
    move-result-object v0
    if-eqz v0, :ordinary_image
    const/16 v16, 0x0
    goto/16 :cond_9
    :ordinary_image


    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    if-eqz v0, :cond_1b

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    if-nez v0, :cond_0

    goto/16 :goto_10

    .line 2345
    :cond_0
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v1, Landroid/hardware/camera2/CaptureResult;->SENSOR_TIMESTAMP:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    .line 2346
    if-nez v0, :cond_1

    const-string v0, "\u7f3a\u5c11 RAW \u65f6\u95f4\u6233\uff0c\u672a\u4fdd\u5b58"

    invoke-direct {v9, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    return-void

    .line 2347
    :cond_1
    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {v1}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v1

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v3

    cmp-long v1, v1, v3

    const/4 v2, 0x0

    if-gez v1, :cond_2

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    iput-object v2, v9, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    return-void

    .line 2348
    :cond_2
    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {v1}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v3

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v5

    cmp-long v1, v3, v5

    if-eqz v1, :cond_3

    const-string v0, "RAW \u4e0e\u62cd\u6444\u7ed3\u679c\u4e0d\u5339\u914d\uff0c\u672a\u4fdd\u5b58"

    invoke-direct {v9, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    return-void

    .line 2349
    :cond_3
    invoke-static {v9}, Lcom/prismraw/camera/RawTransaction;->pair(Lcom/prismraw/camera/CameraEngine;)Z
    move-result v1
    if-eqz v1, :ordinary_pair
    return-void
    :ordinary_pair

    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->remosaicInputResult:Landroid/hardware/camera2/TotalCaptureResult;

    if-eqz v1, :cond_4

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v0

    invoke-direct {v9, v0, v1}, Lcom/prismraw/camera/CameraEngine;->submitRemosaic(J)V

    return-void

    .line 2350
    :cond_4
    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v1, :cond_5

    move-object/from16 v16, v2

    goto :goto_0

    :cond_5
    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    iget-object v1, v1, Lcom/prismraw/camera/CameraProfile;->dualGain:Lcom/prismraw/camera/DualGainProfile;

    move-object/from16 v16, v1

    .line 2351
    :goto_0
    if-eqz v16, :cond_8

    .line 2352
    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    if-nez v1, :cond_6

    return-void

    .line 2353
    :cond_6
    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    invoke-virtual {v1}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v3

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v5

    cmp-long v1, v3, v5

    if-gez v1, :cond_7

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    iput-object v2, v9, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    return-void

    .line 2354
    :cond_7
    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    invoke-virtual {v1}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v1

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v3

    cmp-long v0, v1, v3

    if-eqz v0, :cond_8

    const-string v0, "\u53cc\u589e\u76ca RAW \u65f6\u95f4\u6233\u4e0d\u5339\u914d\uff0c\u672a\u4fdd\u5b58"

    invoke-direct {v9, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    return-void

    .line 2356
    :cond_8
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    sget-object v1, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    .line 2357
    if-eqz v0, :cond_1a

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-gtz v0, :cond_9

    goto/16 :goto_f

    .line 2360
    :cond_9
    invoke-static {v9}, Lcom/prismraw/camera/Processing;->writing(Lcom/prismraw/camera/CameraEngine;)Z
    move-result v0
    if-nez v0, :write_admitted
    return-void
    :write_admitted
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    const-string v0, "\u6b63\u5728\u4fdd\u5b58\u539f\u59cb DNG"

    const/4 v1, 0x0

    invoke-direct {v9, v0, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 2362
    :try_start_0
    iget-object v5, v9, Lcom/prismraw/camera/CameraEngine;->captureStyle:Lcom/prismraw/camera/CaptureStyles$Shot;

    .line 2363
    iget v0, v5, Lcom/prismraw/camera/CaptureStyles$Shot;->style:I

    invoke-static {v0}, Lcom/prismraw/camera/CaptureStyles;->instantPreset(I)Ljava/lang/String;

    move-result-object v6

    .line 2365
    const/4 v2, 0x1

    if-eqz v16, :cond_a

    iget-object v10, v9, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-object v11, v9, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    iget-object v12, v9, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v13, v0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    iget-object v14, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->rawOrientation()I

    move-result v15

    invoke-static/range {v10 .. v16}, Lcom/prismraw/camera/RawStore;->writeDualGain(Landroid/content/Context;Landroid/media/Image;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;ILcom/prismraw/camera/DualGainProfile;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v0

    move-object v4, v0

    goto :goto_3

    .line 2366
    :cond_a
    iget-boolean v0, v9, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-eqz v0, :cond_b

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-object v3, v9, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    iget-object v4, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    invoke-static {v0, v3, v4}, Lcom/prismraw/camera/RawStore;->writeJpeg(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CaptureResult;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v0

    goto :goto_2

    :cond_b
    const/4 v0, 0x0
    invoke-static {v9, v0}, Lcom/prismraw/camera/SingleDng;->handoff(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/NdkCaptureSession$Frame;)Z
    move-result v0
    if-eqz v0, :inline_raw
    return-void
    :inline_raw
    invoke-static {v9}, Lcom/prismraw/camera/RawTransaction;->saved(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/RawStore$Saved;
    move-result-object v0
    if-nez v0, :goto_2

    iget-object v10, v9, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-object v11, v9, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v12, v0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    iget-object v13, v9, Lcom/prismraw/camera/CameraEngine;->pendingResult:Landroid/hardware/camera2/CaptureResult;

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->rawOrientation()I

    move-result v14

    if-nez v6, :cond_c

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v0

    if-nez v0, :cond_c

    move v15, v2

    goto :goto_1

    :cond_c
    move v15, v1

    :goto_1
    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->activeStream:Lcom/prismraw/camera/CameraCatalog$Stream;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v16

    invoke-static/range {v10 .. v16}, Lcom/prismraw/camera/RawStore;->write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;IZZ)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v0

    :goto_2
    move-object v4, v0

    .line 2367
    :goto_3
    iget-object v0, v4, Lcom/prismraw/camera/RawStore$Saved;->metadata:Lorg/json/JSONObject;
    invoke-virtual {v9, v0, v6}, Lcom/prismraw/camera/CameraEngine;->singleMetadata(Lorg/json/JSONObject;Ljava/lang/String;)V

    const-string v0, "JCamCapture"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "SAVED "

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v7, v4, Lcom/prismraw/camera/RawStore$Saved;->metadata:Lorg/json/JSONObject;

    invoke-virtual {v7}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v0, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    iget-object v0, v9, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    const-string v3, "last-capture.json"

    iget-object v7, v4, Lcom/prismraw/camera/RawStore$Saved;->metadata:Lorg/json/JSONObject;

    invoke-static {v9, v7}, Lcom/prismraw/camera/RawTransaction;->metadata(Lcom/prismraw/camera/CameraEngine;Lorg/json/JSONObject;)V

    invoke-static {v0, v3, v7}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V

    .line 2388
    iget-boolean v0, v9, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-nez v0, :cond_15

    move v0, v2

    goto :goto_9

    :cond_15
    move v0, v1

    .line 2389
    :goto_9
    iget-object v1, v9, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_COMPENSATION_STEP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/util/Rational;

    .line 2390
    iget-boolean v2, v9, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v2, :cond_16

    const-wide/high16 v1, 0x7ff8000000000000L    # Double.NaN

    :goto_a
    move-wide v7, v1

    goto :goto_c

    :cond_16
    if-eqz v1, :cond_18

    invoke-virtual {v1}, Landroid/util/Rational;->isFinite()Z

    move-result v2

    if-nez v2, :cond_17

    goto :goto_b

    :cond_17
    iget v2, v9, Lcom/prismraw/camera/CameraEngine;->ev:I

    int-to-double v2, v2

    invoke-virtual {v1}, Landroid/util/Rational;->doubleValue()D

    move-result-wide v7

    mul-double/2addr v2, v7

    move-wide v7, v2

    goto :goto_c

    :cond_18
    :goto_b
    const-wide/16 v1, 0x0

    goto :goto_a

    .line 2391
    :goto_c
    iget-object v10, v9, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    if-eqz v0, :skip_dng_single
    if-nez v6, :skip_dng_single
    invoke-static {v9, v4}, Lcom/prismraw/camera/DngFirst;->single(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/RawStore$Saved;)V

    :skip_dng_single
    new-instance v11, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda48;

    move-object v1, v11

    move-object/from16 v2, p0

    move v3, v0

    invoke-direct/range {v1 .. v8}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda48;-><init>(Lcom/prismraw/camera/CameraEngine;ZLcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;Ljava/lang/String;D)V

    invoke-virtual {v10, v11}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 2395
    invoke-static {v9}, Lcom/prismraw/camera/Processing;->saved(Lcom/prismraw/camera/CameraEngine;)V
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->clearPending()V

    if-eqz v0, :cond_19

    const-string v0, "\u5df2\u4fdd\u5b58\u539f\u59cb DNG"

    goto :goto_d

    :cond_19
    const-string v0, "\u539f\u56fe\u5df2\u4fdd\u5b58"

    :goto_d
    iget-boolean v1, v9, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {v9, v0, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->update()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    .line 2396
    goto :goto_e

    :catch_1
    move-exception v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u4fdd\u5b58\u5931\u8d25\uff1a"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v9, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 2397
    :goto_e
    return-void

    .line 2358
    :cond_1a
    :goto_f
    const-string v0, "\u7f3a\u5c11\u6709\u6548\u7684\u5b9e\u6d4b\u5feb\u95e8\uff0c\u672c\u5e27\u672a\u4fdd\u5b58"

    invoke-direct {v9, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    return-void

    .line 2344
    :cond_1b
    :goto_10
    return-void
.end method

.method private update()V
    .locals 3

    .line 1083
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-eqz v0, :cond_3

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-eqz v0, :cond_0

    goto :goto_2

    .line 1085
    :cond_0
    :try_start_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    if-eqz v0, :cond_1

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->submitNdkPreview()V

    goto :goto_0

    .line 1086
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-eqz v0, :cond_2

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->submitPreview()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1089
    :cond_2
    :goto_0
    goto :goto_1

    .line 1087
    :catch_0
    move-exception v0

    .line 1088
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u53c2\u6570\u672a\u751f\u6548\uff1a"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iget-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1090
    :goto_1
    return-void

    .line 1083
    :cond_3
    :goto_2
    return-void
.end method

.method private static vivoHdrFlickerHz(Landroid/hardware/camera2/CaptureResult;)I
    .locals 1

    .line 1683
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->STATISTICS_SCENE_FLICKER:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p0, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/Integer;

    .line 1684
    const/4 v0, 0x1

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-static {p0, v0}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/16 p0, 0x32

    return p0

    .line 1685
    :cond_0
    const/4 v0, 0x2

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-static {p0, v0}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 p0, 0x3c

    return p0

    .line 1686
    :cond_1
    const/4 p0, 0x0

    return p0
.end method

.method private static vivoHdrLux(Landroid/hardware/camera2/CaptureResult;)F
    .locals 5

    .line 1691
    invoke-virtual {p0}, Landroid/hardware/camera2/CaptureResult;->getKeys()Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    const/high16 v2, 0x7fc00000    # Float.NaN

    if-eqz v1, :cond_4

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/hardware/camera2/CaptureResult$Key;

    .line 1692
    invoke-virtual {v1}, Landroid/hardware/camera2/CaptureResult$Key;->getName()Ljava/lang/String;

    move-result-object v3

    .line 1693
    const-string v4, "org.quic.camera2.statsconfigs.AECLuxIndex"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_0

    const-string v4, "com.xiaomi.mivi2.luxIndex"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_0

    .line 1694
    goto :goto_0

    .line 1695
    :cond_0
    invoke-virtual {p0, v1}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v1

    .line 1696
    instance-of v3, v1, Ljava/lang/Number;

    if-eqz v3, :cond_1

    check-cast v1, Ljava/lang/Number;

    invoke-virtual {v1}, Ljava/lang/Number;->floatValue()F

    move-result v2

    goto :goto_1

    .line 1697
    :cond_1
    instance-of v3, v1, [F

    if-eqz v3, :cond_2

    check-cast v1, [F

    array-length v3, v1

    if-lez v3, :cond_2

    const/4 v2, 0x0

    aget v2, v1, v2

    .line 1698
    :cond_2
    :goto_1
    invoke-static {v2}, Ljava/lang/Float;->isFinite(F)Z

    move-result v1

    if-eqz v1, :cond_3

    return v2

    .line 1699
    :cond_3
    goto :goto_0

    .line 1700
    :cond_4
    return v2
.end method

.method private vivoHdrMarkers(IF)[I
    .locals 9

    .line 1586
    const/4 v6, 0x0

    const/4 v7, 0x0

    const/16 v1, 0x16

    const/high16 v3, 0x3f800000    # 1.0f

    const/4 v4, 0x0

    const/4 v5, 0x0

    move v0, p1

    move v2, p2

    invoke-static/range {v0 .. v7}, Lcom/prismraw/camera/VivoHdrFramePolicy;->select(IIFFIIII)Lcom/prismraw/camera/VivoHdrFramePolicy$Decision;

    move-result-object p1

    .line 1588
    const/4 p2, 0x0

    invoke-virtual {p1, p2, p2, p2, p2}, Lcom/prismraw/camera/VivoHdrFramePolicy$Decision;->markers(IZZI)Lcom/prismraw/camera/VivoHdrSchedule$FrameMarkers;

    move-result-object p1

    .line 1590
    iget p2, p1, Lcom/prismraw/camera/VivoHdrSchedule$FrameMarkers;->forward:I

    if-eqz p2, :cond_0

    .line 1591
    const/4 v7, 0x0

    const/4 v8, 0x0

    const/4 v0, 0x1

    const/4 v1, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x4

    const/4 v4, 0x1

    const/4 v5, 0x1

    const/4 v6, 0x0

    invoke-static/range {v0 .. v8}, Lcom/prismraw/camera/VivoHdrSchedule;->frameMarkers(IIIIIIZZI)Lcom/prismraw/camera/VivoHdrSchedule$FrameMarkers;

    move-result-object p1

    .line 1592
    :cond_0
    iget-object p1, p1, Lcom/prismraw/camera/VivoHdrSchedule$FrameMarkers;->backward:[I

    return-object p1
.end method

.method private writeN7Burst(Lcom/prismraw/camera/JsrSfBurst;JLcom/prismraw/camera/N7CaptureDiagnostics;)V
    .locals 8

    .line 2125
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->burstWriter:Ljava/util/concurrent/ExecutorService;

    new-instance v7, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda44;

    move-object v1, v7

    move-object v2, p0

    move-object v3, p4

    move-object v4, p1

    move-wide v5, p2

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda44;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/N7CaptureDiagnostics;Lcom/prismraw/camera/JsrSfBurst;J)V

    invoke-interface {v0, v7}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 2207
    return-void
.end method

.method final ndkMetadata(Lorg/json/JSONObject;)V
    .locals 7
    const/4 v1, 0x0
    move-object v0, p1

    const-string v2, "cameraId"

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v0, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v2, "openCameraId"

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v2, "sensorOutput"

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v3, v3, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    .line 1430
    invoke-virtual {v0, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v2, "requestedSensorOutput"

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v3, v3, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-virtual {v0, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v2, "deviceDegrees"

    iget v3, p0, Lcom/prismraw/camera/CameraEngine;->deviceDegrees:I

    .line 1431
    invoke-virtual {v0, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v2, "rawViewfinder"

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    const/4 v6, 0x1

    if-eqz v3, :cond_3

    move v3, v6

    goto :goto_0

    :cond_3
    move v3, v1

    :goto_0
    invoke-virtual {v0, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v2, "discardedYuv"

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    if-eqz v3, :cond_4

    move v1, v6

    .line 1432
    :cond_4
    invoke-virtual {v0, v2, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    return-void
.end method

.method private writeNdkIfReady()V
    .locals 8

    .line 1412
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    if-eqz v0, :cond_9

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingNdkResult:Lcom/prismraw/camera/NdkCaptureSession$Frame;

    if-nez v0, :cond_0

    goto/16 :goto_5

    .line 1413
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingNdkResult:Lcom/prismraw/camera/NdkCaptureSession$Frame;

    iget-wide v0, v0, Lcom/prismraw/camera/NdkCaptureSession$Frame;->timestamp:J

    .line 1414
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {v2}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v2

    cmp-long v2, v2, v0

    if-gez v2, :cond_1

    .line 1415
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    .line 1416
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    .line 1417
    return-void

    .line 1419
    :cond_1
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {v2}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v2

    cmp-long v0, v2, v0

    if-eqz v0, :cond_2

    .line 1420
    const-string v0, "RAW \u4e0e\u62cd\u6444\u7ed3\u679c\u4e0d\u5339\u914d\uff0c\u672a\u4fdd\u5b58"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 1421
    return-void

    .line 1423
    :cond_2
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->captureTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1424
    const-string v0, "\u6b63\u5728\u4fdd\u5b58\u539f\u59cb DNG"

    const/4 v1, 0x0

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1426
    invoke-static {p0}, Lcom/prismraw/camera/Processing;->writing(Lcom/prismraw/camera/CameraEngine;)Z
    move-result v0
    if-nez v0, :write_admitted
    return-void
    :write_admitted
    :try_start_0
    iget-object v5, p0, Lcom/prismraw/camera/CameraEngine;->captureStyle:Lcom/prismraw/camera/CaptureStyles$Shot;

    .line 1427
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v4, p0, Lcom/prismraw/camera/CameraEngine;->pendingNdkResult:Lcom/prismraw/camera/NdkCaptureSession$Frame;

    invoke-static {p0, v4}, Lcom/prismraw/camera/SingleDng;->handoff(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/NdkCaptureSession$Frame;)Z
    move-result v6
    if-eqz v6, :inline_ndk
    return-void
    :inline_ndk
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->rawOrientation()I

    move-result v6

    .line 1427
    invoke-static {v0, v2, v3, v4, v6}, Lcom/prismraw/camera/RawStore;->writeNdk(Landroid/content/Context;Landroid/media/Image;Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/NdkCaptureSession$Frame;I)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v4

    .line 1429
    iget-object v0, v4, Lcom/prismraw/camera/RawStore$Saved;->metadata:Lorg/json/JSONObject;
    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine;->ndkMetadata(Lorg/json/JSONObject;)V

    .line 1433
    const-string v0, "JCamCapture"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "SAVED "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v4, Lcom/prismraw/camera/RawStore$Saved;->metadata:Lorg/json/JSONObject;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1434
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    const-string v1, "last-capture.json"

    iget-object v2, v4, Lcom/prismraw/camera/RawStore$Saved;->metadata:Lorg/json/JSONObject;

    invoke-static {v0, v1, v2}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V

    .line 1435
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_COMPENSATION_STEP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Rational;

    .line 1436
    iget-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    if-eqz v1, :cond_5

    const-wide/high16 v0, 0x7ff8000000000000L    # Double.NaN

    :goto_1
    move-wide v6, v0

    goto :goto_3

    :cond_5
    if-eqz v0, :cond_7

    invoke-virtual {v0}, Landroid/util/Rational;->isFinite()Z

    move-result v1

    if-nez v1, :cond_6

    goto :goto_2

    :cond_6
    iget v1, p0, Lcom/prismraw/camera/CameraEngine;->ev:I

    int-to-double v1, v1

    invoke-virtual {v0}, Landroid/util/Rational;->doubleValue()D

    move-result-wide v6

    mul-double/2addr v1, v6

    move-wide v6, v1

    goto :goto_3

    :cond_7
    :goto_2
    const-wide/16 v0, 0x0

    goto :goto_1

    .line 1437
    :goto_3
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    invoke-static {p0, v4}, Lcom/prismraw/camera/DngFirst;->single(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/RawStore$Saved;)V

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda53;

    move-object v2, v1

    move-object v3, p0

    invoke-direct/range {v2 .. v7}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda53;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;D)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1441
    invoke-static {p0}, Lcom/prismraw/camera/Processing;->saved(Lcom/prismraw/camera/CameraEngine;)V
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearPending()V

    .line 1442
    const-string v0, "\u5df2\u4fdd\u5b58\u539f\u59cb DNG"

    iget-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1443
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    if-eqz v0, :cond_8

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1446
    :cond_8
    goto :goto_4

    .line 1444
    :catch_0
    move-exception v0

    .line 1445
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u4fdd\u5b58\u5931\u8d25\uff1a"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 1447
    :goto_4
    return-void

    .line 1412
    :cond_9
    :goto_5
    return-void
.end method


# virtual methods
.method capture(Lcom/prismraw/camera/CaptureStyles$Shot;)V
    .locals 2

    .line 1387
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda52;

    invoke-direct {v1, p0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda52;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CaptureStyles$Shot;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1392
    return-void
.end method

.method captureJsrSf(JZZ)V
    .locals 8

    .line 1829
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v7, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda68;

    move-object v1, v7

    move-object v2, p0

    move-wide v3, p1

    move v5, p3

    move v6, p4

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda68;-><init>(Lcom/prismraw/camera/CameraEngine;JZZ)V

    invoke-virtual {v0, v7}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1830
    return-void
.end method

.method captureN7(JZI)V
    .locals 8

    .line 1833
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v7, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda57;

    move-object v1, v7

    move-object v2, p0

    move v3, p4

    move v4, p3

    move-wide v5, p1

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda57;-><init>(Lcom/prismraw/camera/CameraEngine;IZJ)V

    invoke-virtual {v0, v7}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1843
    return-void
.end method

.method captureNight(Ljava/util/function/Consumer;)V
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/function/Consumer<",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation

    .line 1459
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    .line 1460
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v3, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda14;

    invoke-direct {v3, p0, p1, v0, v1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda14;-><init>(Lcom/prismraw/camera/CameraEngine;Ljava/util/function/Consumer;J)V

    invoke-virtual {v2, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1467
    return-void
.end method

.method captureVivoHdr()V
    .locals 1

    .line 1450
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine;->captureVivoHdr(Z)V

    .line 1451
    return-void
.end method

.method captureVivoHdr(Z)V
    .locals 4

    .line 1454
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    .line 1455
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v3, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda73;

    invoke-direct {v3, p0, p1, v0, v1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda73;-><init>(Lcom/prismraw/camera/CameraEngine;ZJ)V

    invoke-virtual {v2, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1456
    return-void
.end method

.method close()V
    .locals 2

    .line 2469
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda74;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda74;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method destroy()V
    .locals 2

    .line 2517
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda47;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda47;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method focusAt(Lcom/prismraw/camera/CameraEngine$Lens;FFFLjava/util/function/Consumer;)V
    .locals 9
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            "FFF",
            "Ljava/util/function/Consumer<",
            "Ljava/lang/Boolean;",
            ">;)V"
        }
    .end annotation

    .line 1165
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v8, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda20;

    move-object v1, v8

    move-object v2, p0

    move-object v3, p1

    move-object v4, p5

    move v5, p4

    move v6, p2

    move v7, p3

    invoke-direct/range {v1 .. v7}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda20;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraEngine$Lens;Ljava/util/function/Consumer;FFF)V

    invoke-virtual {v0, v8}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1223
    return-void
.end method

.method synthetic lambda$capture$35$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/CaptureStyles$Shot;)V
    .locals 1

    .line 1388
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->canStartExposure()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 1389
    :cond_0
    invoke-static {p0, p1}, Lcom/prismraw/camera/RawTransaction;->single(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CaptureStyles$Shot;)Z
    move-result v0
    if-eqz v0, :ordinary_single
    return-void
    :ordinary_single

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    if-eqz v0, :cond_1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->captureNdk(Lcom/prismraw/camera/CaptureStyles$Shot;)V

    goto :goto_0

    .line 1390
    :cond_1
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->captureOne(Lcom/prismraw/camera/CaptureStyles$Shot;)V

    .line 1391
    :goto_0
    return-void
.end method

.method synthetic lambda$capture$36$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/CaptureStyles$Shot;)V
    .locals 1

    .line 1387
    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda33;

    invoke-direct {v0, p0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda33;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CaptureStyles$Shot;)V

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->captureAfterFocus(Ljava/lang/Runnable;)V

    return-void
.end method

.method synthetic lambda$captureJsrSf$48$com-prismraw-camera-CameraEngine(JZZ)V
    .locals 6

    .line 1829
    const/16 v5, 0xa

    move-object v0, p0

    move-wide v1, p1

    move v3, p3

    move v4, p4

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine;->captureJsrSfWorker(JZZI)V

    return-void
.end method

.method synthetic lambda$captureJsrSf$49$com-prismraw-camera-CameraEngine(JZZ)V
    .locals 7

    .line 1829
    new-instance v6, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda76;

    move-object v0, v6

    move-object v1, p0

    move-wide v2, p1

    move v4, p3

    move v5, p4

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda76;-><init>(Lcom/prismraw/camera/CameraEngine;JZZ)V

    invoke-direct {p0, v6}, Lcom/prismraw/camera/CameraEngine;->captureAfterFocus(Ljava/lang/Runnable;)V

    return-void
.end method

.method synthetic lambda$captureN7$50$com-prismraw-camera-CameraEngine(JZI)V
    .locals 6

    .line 1841
    const/4 v3, 0x0

    move-object v0, p0

    move-wide v1, p1

    move v4, p3

    move v5, p4

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine;->captureJsrSfWorker(JZZI)V

    return-void
.end method

.method synthetic lambda$captureN7$51$com-prismraw-camera-CameraEngine(IZJ)V
    .locals 7

    .line 1834
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->n7CapturePending:Z

    if-eqz v0, :cond_0

    return-void

    .line 1835
    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->n7CapturePending:Z

    .line 1836
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-nez v1, :cond_1

    const-string v1, "unknown"

    goto :goto_0

    :cond_1
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v1}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v1

    :goto_0
    invoke-static {v0, p1, p2, v1}, Lcom/prismraw/camera/N7CaptureDiagnostics;->start(Landroid/content/Context;IZLjava/lang/String;)Lcom/prismraw/camera/N7CaptureDiagnostics;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->n7Diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;
    invoke-virtual {v0, p0}, Lcom/prismraw/camera/N7CaptureDiagnostics;->track(Lcom/prismraw/camera/CameraEngine;)V

    .line 1837
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    if-nez v0, :previous_shot
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z
    if-eqz v0, :cond_2

    :previous_shot
    .line 1838
    const-string p1, "\u76f8\u673a\u6b63\u5728\u51c6\u5907\u4e0a\u4e00\u5f20\uff0c\u8bf7\u91cd\u8bd5"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 1839
    return-void

    .line 1841
    :cond_2
    invoke-static {p0}, Lcom/prismraw/camera/CameraPower;->beginBurst(Lcom/prismraw/camera/CameraEngine;)V

    new-instance v6, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda66;

    move-object v0, v6

    move-object v1, p0

    move-wide v2, p3

    move v4, p2

    move v5, p1

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda66;-><init>(Lcom/prismraw/camera/CameraEngine;JZI)V

    invoke-direct {p0, v6}, Lcom/prismraw/camera/CameraEngine;->captureAfterFocus(Ljava/lang/Runnable;)V

    .line 1842
    return-void
.end method

.method synthetic lambda$captureNight$41$com-prismraw-camera-CameraEngine(JLjava/util/function/Consumer;)V
    .locals 6

    .line 1465
    const/4 v1, 0x0

    const/4 v2, 0x1

    move-object v0, p0

    move-wide v3, p1

    move-object v5, p3

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine;->captureVivoHdrWorker(ZZJLjava/util/function/Consumer;)V

    return-void
.end method

.method synthetic lambda$captureNight$42$com-prismraw-camera-CameraEngine(Ljava/util/function/Consumer;J)V
    .locals 1

    .line 1461
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    if-eqz v0, :cond_0

    .line 1462
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance p3, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda59;

    invoke-direct {p3, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda59;-><init>(Ljava/util/function/Consumer;)V

    invoke-virtual {p2, p3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1463
    return-void

    .line 1465
    :cond_0
    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda60;

    invoke-direct {v0, p0, p2, p3, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda60;-><init>(Lcom/prismraw/camera/CameraEngine;JLjava/util/function/Consumer;)V

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->captureAfterFocus(Ljava/lang/Runnable;)V

    .line 1466
    return-void
.end method

.method synthetic lambda$captureVivoHdr$38$com-prismraw-camera-CameraEngine(ZJ)V
    .locals 6

    .line 1455
    const/4 v2, 0x0

    const/4 v5, 0x0

    move-object v0, p0

    move v1, p1

    move-wide v3, p2

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine;->captureVivoHdrWorker(ZZJLjava/util/function/Consumer;)V

    return-void
.end method

.method synthetic lambda$captureVivoHdr$39$com-prismraw-camera-CameraEngine(ZJ)V
    .locals 1

    .line 1455
    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda64;

    invoke-direct {v0, p0, p1, p2, p3}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda64;-><init>(Lcom/prismraw/camera/CameraEngine;ZJ)V

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->captureAfterFocus(Ljava/lang/Runnable;)V

    return-void
.end method

.method synthetic lambda$configure$14$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 3

    .line 612
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-boolean v2, p0, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    invoke-static {v0, p1, v1, v2}, Lcom/prismraw/camera/CameraCatalog;->supportsSessionStream(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;Z)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 613
    invoke-static {v0, p1}, Lcom/prismraw/camera/CameraCatalog;->supportsLogicalOutputs(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    .line 612
    :goto_0
    return p1
.end method

.method synthetic lambda$configure$15$com-prismraw-camera-CameraEngine(ILandroid/graphics/SurfaceTexture;IZ)V
    .locals 0

    .line 630
    invoke-direct {p0, p1, p2, p3, p4}, Lcom/prismraw/camera/CameraEngine;->configure(ILandroid/graphics/SurfaceTexture;IZ)V

    return-void
.end method

.method synthetic lambda$configure$16$com-prismraw-camera-CameraEngine(ILandroid/graphics/SurfaceTexture;IZ)V
    .locals 8

    .line 630
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v7, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda43;

    move-object v1, v7

    move-object v2, p0

    move v3, p1

    move-object v4, p2

    move v5, p3

    move v6, p4

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda43;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/graphics/SurfaceTexture;IZ)V

    invoke-virtual {v0, v7}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method synthetic lambda$configure$17$com-prismraw-camera-CameraEngine(Landroid/media/ImageReader;)V
    .locals 1

    .line 649
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    if-eq p1, v0, :cond_0

    return-void

    .line 650
    :cond_0
    invoke-virtual {p1}, Landroid/media/ImageReader;->acquireLatestImage()Landroid/media/Image;

    move-result-object p1

    if-eqz p1, :cond_1

    invoke-virtual {p1}, Landroid/media/Image;->close()V

    .line 651
    :cond_1
    return-void
.end method

.method synthetic lambda$configure$18$com-prismraw-camera-CameraEngine(ILandroid/media/ImageReader;Landroid/util/Range;Landroid/graphics/SurfaceTexture;IZZLcom/prismraw/camera/CameraCatalog$Stream;ZLjava/lang/Boolean;I)V
    .locals 7

    .line 657
    move-object v0, p0

    move v1, p1

    move-object v2, p3

    iget v3, v0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne v1, v3, :cond_4

    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    move-object v4, p2

    if-ne v4, v3, :cond_4

    iget v3, v0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    iget v4, v0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-ne v3, v4, :cond_4

    iget-object v3, v0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-eqz v3, :cond_0

    goto/16 :goto_1

    .line 658
    :cond_0
    if-eqz v2, :cond_1

    .line 659
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Retrying RAW session "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " without optional FPS "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const-string v3, "JCamCamera"

    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 660
    const/4 v5, 0x0

    move-object v0, p0

    move v1, p1

    move-object v2, p4

    move v3, p5

    move v4, p6

    move v6, p7

    invoke-direct/range {v0 .. v6}, Lcom/prismraw/camera/CameraEngine;->configure(ILandroid/graphics/SurfaceTexture;IZZZ)V

    goto :goto_0

    .line 661
    :cond_1
    invoke-virtual {p8}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v2

    if-eqz v2, :cond_2

    if-nez p7, :cond_2

    .line 662
    const/4 v5, 0x0

    const/4 v6, 0x1

    move-object v0, p0

    move v1, p1

    move-object v2, p4

    move v3, p5

    move v4, p6

    invoke-direct/range {v0 .. v6}, Lcom/prismraw/camera/CameraEngine;->configure(ILandroid/graphics/SurfaceTexture;IZZZ)V

    goto :goto_0

    .line 664
    :cond_2
    if-eqz p9, :cond_3

    invoke-virtual/range {p10 .. p10}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v2

    if-eqz v2, :cond_3

    iget-object v2, v0, Lcom/prismraw/camera/CameraEngine;->refusedPhysicalStreams:Ljava/util/Set;

    move-object v3, p8

    invoke-interface {v2, p8}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 665
    :cond_3
    move-object v2, p4

    move v3, p6

    move/from16 v4, p11

    invoke-direct {p0, p1, p4, v4, p6}, Lcom/prismraw/camera/CameraEngine;->configure(ILandroid/graphics/SurfaceTexture;IZ)V

    .line 667
    :goto_0
    return-void

    .line 657
    :cond_4
    :goto_1
    return-void
.end method

.method synthetic lambda$configure$19$com-prismraw-camera-CameraEngine(ILandroid/media/ImageReader;Landroid/util/Range;Landroid/graphics/SurfaceTexture;IZZLcom/prismraw/camera/CameraCatalog$Stream;ZILjava/lang/Boolean;)V
    .locals 15

    .line 656
    move-object v1, p0

    iget-object v13, v1, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v14, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda65;

    move-object v0, v14

    move/from16 v2, p1

    move-object/from16 v3, p2

    move-object/from16 v4, p3

    move-object/from16 v5, p4

    move/from16 v6, p5

    move/from16 v7, p6

    move/from16 v8, p7

    move-object/from16 v9, p8

    move/from16 v10, p9

    move-object/from16 v11, p11

    move/from16 v12, p10

    invoke-direct/range {v0 .. v12}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda65;-><init>(Lcom/prismraw/camera/CameraEngine;ILandroid/media/ImageReader;Landroid/util/Range;Landroid/graphics/SurfaceTexture;IZZLcom/prismraw/camera/CameraCatalog$Stream;ZLjava/lang/Boolean;I)V

    invoke-virtual {v13, v14}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method synthetic lambda$configure$20$com-prismraw-camera-CameraEngine(ILandroid/media/ImageReader;)V
    .locals 3

    .line 669
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_f

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    if-eq p2, p1, :cond_0

    goto/16 :goto_5

    .line 670
    :cond_0
    const/4 p1, 0x0

    :try_start_0
    invoke-virtual {p2}, Landroid/media/ImageReader;->acquireNextImage()Landroid/media/Image;

    move-result-object p2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    if-nez p2, :cond_1

    return-void

    .line 671
    :cond_1
    :try_start_1
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-nez v0, :cond_4

    .line 672
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawViewfinder:Lcom/prismraw/camera/RawViewfinder;

    if-eqz v0, :cond_3

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-eqz v0, :cond_3

    .line 673
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;

    invoke-virtual {v0}, Landroid/media/Image;->close()V

    .line 674
    :cond_2
    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewImage:Landroid/media/Image;
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 675
    nop

    .line 676
    :try_start_2
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->publishRawPreview()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1

    goto :goto_0

    .line 677
    :cond_3
    :try_start_3
    invoke-virtual {p2}, Landroid/media/Image;->close()V

    .line 678
    :goto_0
    return-void

    .line 680
    :cond_4
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0

    if-eqz v0, :cond_5

    .line 681
    nop

    .line 682
    nop

    .line 683
    :try_start_4
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrMetering:Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;

    invoke-virtual {v0, p2}, Lcom/prismraw/camera/CameraEngine$VivoHdrMetering;->accept(Landroid/media/Image;)V

    .line 684
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->finishVivoHdrMetering()V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_1

    .line 685
    return-void

    .line 687
    :cond_5
    :try_start_5
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    if-eqz v0, :cond_8

    .line 688
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    iget v0, v0, Lcom/prismraw/camera/JsrSfBurst;->received:I
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_0

    .line 689
    :try_start_6
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    invoke-static {p0, p2}, Lcom/prismraw/camera/PowerInventory;->frame(Lcom/prismraw/camera/CameraEngine;Landroid/media/Image;)V

    invoke-virtual {v1, p2}, Lcom/prismraw/camera/JsrSfBurst;->image(Landroid/media/Image;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_0

    if-eqz p2, :cond_6

    :try_start_7
    invoke-virtual {p2}, Landroid/media/Image;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    .line 690
    :cond_6
    nop

    .line 691
    :try_start_8
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->sfBurst:Lcom/prismraw/camera/JsrSfBurst;

    invoke-direct {p0, p2, v0}, Lcom/prismraw/camera/CameraEngine;->reportN7CaptureProgress(Lcom/prismraw/camera/JsrSfBurst;I)V

    .line 692
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->finishJsrSfIfReady()V
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_1

    .line 693
    return-void

    .line 689
    :catchall_0
    move-exception v0

    if-eqz p2, :cond_7

    :try_start_9
    invoke-virtual {p2}, Landroid/media/Image;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception p2

    :try_start_a
    invoke-virtual {v0, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_7
    :goto_1
    throw v0
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_2

    .line 690
    :catchall_2
    move-exception p2

    :try_start_b
    throw p2
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_1

    .line 695
    :cond_8
    :try_start_c
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c} :catch_0

    if-eqz v0, :cond_b

    .line 696
    :try_start_d
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->vivoHdrBurst:Lcom/prismraw/camera/VivoHdrBurst;

    invoke-virtual {v0, p2}, Lcom/prismraw/camera/VivoHdrBurst;->image(Landroid/media/Image;)V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_3

    if-eqz p2, :cond_9

    :try_start_e
    invoke-virtual {p2}, Landroid/media/Image;->close()V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_5

    .line 697
    :cond_9
    nop

    .line 698
    :try_start_f
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->finishVivoHdrIfReady()V
    :try_end_f
    .catch Ljava/lang/Exception; {:try_start_f .. :try_end_f} :catch_1

    .line 699
    return-void

    .line 696
    :catchall_3
    move-exception v0

    if-eqz p2, :cond_a

    :try_start_10
    invoke-virtual {p2}, Landroid/media/Image;->close()V
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_4

    goto :goto_2

    :catchall_4
    move-exception p2

    :try_start_11
    invoke-virtual {v0, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_a
    :goto_2
    throw v0
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_5

    .line 697
    :catchall_5
    move-exception p2

    :try_start_12
    throw p2
    :try_end_12
    .catch Ljava/lang/Exception; {:try_start_12 .. :try_end_12} :catch_1

    .line 701
    :cond_b
    :try_start_13
    iget-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->publishingBurst:Z

    if-eqz p1, :cond_c

    invoke-virtual {p2}, Landroid/media/Image;->close()V

    return-void

    .line 702
    :cond_c
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    if-eqz p1, :cond_d

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    invoke-virtual {p1}, Landroid/media/Image;->close()V

    :cond_d
    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;
    invoke-static {}, Lcom/prismraw/camera/SingleDng;->received()V
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->tryWrite()V
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_0

    .line 703
    goto :goto_4

    :catch_0
    move-exception p1

    goto :goto_3

    :catch_1
    move-exception p2

    move-object v2, p2

    move-object p2, p1

    move-object p1, v2

    :goto_3
    if-eqz p2, :cond_e

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingImage:Landroid/media/Image;

    if-eq p2, v0, :cond_e

    invoke-virtual {p2}, Landroid/media/Image;->close()V

    :cond_e
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "RAW \u63a5\u6536\u5931\u8d25\uff1a"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 704
    :goto_4
    return-void

    .line 669
    :cond_f
    :goto_5
    return-void
.end method

.method synthetic lambda$configure$21$com-prismraw-camera-CameraEngine(ILandroid/media/ImageReader;)V
    .locals 1

    .line 708
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_5

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->lowGainReader:Landroid/media/ImageReader;

    if-eq p2, p1, :cond_0

    goto :goto_2

    .line 709
    :cond_0
    nop

    .line 711
    :try_start_0
    invoke-virtual {p2}, Landroid/media/ImageReader;->acquireNextImage()Landroid/media/Image;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    .line 712
    if-nez p1, :cond_1

    return-void

    .line 713
    :cond_1
    :try_start_1
    iget-boolean p2, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-nez p2, :cond_2

    invoke-virtual {p1}, Landroid/media/Image;->close()V

    return-void

    .line 714
    :cond_2
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    if-eqz p2, :cond_3

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    invoke-virtual {p2}, Landroid/media/Image;->close()V

    .line 715
    :cond_3
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    .line 716
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->tryWrite()V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 720
    goto :goto_1

    .line 717
    :catch_0
    move-exception p2

    goto :goto_0

    :catch_1
    move-exception p2

    const/4 p1, 0x0

    .line 718
    :goto_0
    if-eqz p1, :cond_4

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingLowGain:Landroid/media/Image;

    if-eq p1, v0, :cond_4

    invoke-virtual {p1}, Landroid/media/Image;->close()V

    .line 719
    :cond_4
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "\u4f4e\u589e\u76ca RAW \u63a5\u6536\u5931\u8d25\uff1a"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p2}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    .line 721
    :goto_1
    return-void

    .line 708
    :cond_5
    :goto_2
    return-void
.end method

.method synthetic lambda$configure$22$com-prismraw-camera-CameraEngine(Ljava/lang/Runnable;)V
    .locals 1

    .line 795
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v0, p1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method synthetic lambda$configure$23$com-prismraw-camera-CameraEngine(ILandroid/media/ImageReader;Ljava/util/function/Consumer;)V
    .locals 1

    .line 834
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    if-ne p1, p2, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-eqz p1, :cond_0

    goto :goto_0

    .line 835
    :cond_0
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "Camera2 session configuration timed out for "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object p2, p2, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " / "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object p2, p2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "JCamCamera"

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 836
    const/4 p1, 0x0

    invoke-static {p1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object p1

    invoke-interface {p3, p1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 837
    return-void

    .line 834
    :cond_1
    :goto_0
    return-void
.end method

.method synthetic lambda$destroy$73$com-prismraw-camera-CameraEngine()V
    .locals 1

    .line 2517
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->closeWorker()V

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->previewMeter:Ljava/util/concurrent/ExecutorService;

    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdown()V

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->burstWriter:Ljava/util/concurrent/ExecutorService;

    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdown()V

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->thread:Landroid/os/HandlerThread;

    invoke-static {p0, v0}, Lcom/prismraw/camera/CameraPower;->shutdown(Lcom/prismraw/camera/CameraEngine;Landroid/os/HandlerThread;)V

    return-void
.end method

.method synthetic lambda$directAlternative$13$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 2

    .line 578
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    invoke-static {p1, p2, v0, v1}, Lcom/prismraw/camera/CameraCatalog;->supportsSessionStream(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;Z)Z

    move-result p1

    return p1
.end method

.method synthetic lambda$failCapture$71$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/RawStore$Saved;)V
    .locals 1

    .line 2436
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    iget-object p1, p1, Lcom/prismraw/camera/RawStore$Saved;->uri:Landroid/net/Uri;

    invoke-interface {v0, p1}, Lcom/prismraw/camera/CameraEngine$Listener;->burstSaved(Landroid/net/Uri;)V

    return-void
.end method

.method synthetic lambda$failCapture$72$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/VivoHdrBurst;)V
    .locals 4

    .line 2435
    const/4 v0, 0x0

    :try_start_0
    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v1, p1}, Lcom/prismraw/camera/VivoHdrProcessor;->recover(Landroid/content/Context;Lcom/prismraw/camera/VivoHdrBurst;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v1

    .line 2436
    if-eqz v1, :cond_0

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v3, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda67;

    invoke-direct {v3, p0, v1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda67;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/RawStore$Saved;)V

    invoke-virtual {v2, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 2440
    :cond_0
    :goto_0
    invoke-virtual {p1}, Lcom/prismraw/camera/VivoHdrBurst;->close()V

    .line 2441
    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2442
    goto :goto_1

    .line 2440
    :catchall_0
    move-exception v1

    goto :goto_2

    .line 2437
    :catch_0
    move-exception v1

    .line 2438
    :try_start_1
    const-string v2, "JCamVivoHdr"

    const-string v3, "Incomplete HDR recovery"

    invoke-static {v2, v3, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    .line 2443
    :goto_1
    return-void

    .line 2440
    :goto_2
    invoke-virtual {p1}, Lcom/prismraw/camera/VivoHdrBurst;->close()V

    .line 2441
    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2442
    throw v1
.end method

.method synthetic lambda$failN7Capture$52$com-prismraw-camera-CameraEngine(Ljava/lang/String;)V
    .locals 2

    .line 1850
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    const/4 v1, 0x0

    invoke-interface {v0, p1, v1}, Lcom/prismraw/camera/CameraEngine$Listener;->n7Finished(Ljava/lang/String;Landroid/net/Uri;)V

    return-void
.end method

.method synthetic lambda$finishJsrSfIfReady$59$com-prismraw-camera-CameraEngine()V
    .locals 2

    .line 2062
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    const/4 v1, 0x0

    invoke-interface {v0, v1, v1}, Lcom/prismraw/camera/CameraEngine$Listener;->n7Progress(II)V

    return-void
.end method

.method synthetic lambda$finishJsrSfIfReady$60$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/RawStore$Saved;)V
    .locals 1

    .line 2116
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    iget-object p1, p1, Lcom/prismraw/camera/RawStore$Saved;->uri:Landroid/net/Uri;

    invoke-interface {v0, p1}, Lcom/prismraw/camera/CameraEngine$Listener;->burstSaved(Landroid/net/Uri;)V

    return-void
.end method

.method synthetic lambda$finishJsrSfIfReady$61$com-prismraw-camera-CameraEngine(ILcom/prismraw/camera/RawStore$Saved;Ljava/lang/String;)V
    .locals 1

    .line 2113
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-eq p1, v0, :cond_0

    return-void

    .line 2114
    :cond_0
    const/4 p1, 0x0

    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->publishingBurst:Z

    .line 2115
    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    .line 2116
    if-eqz p2, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda39;

    invoke-direct {v0, p0, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda39;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/RawStore$Saved;)V

    invoke-virtual {p1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 2117
    :cond_1
    iget-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, p3, p1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 2118
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 2119
    return-void
.end method

.method synthetic lambda$finishJsrSfIfReady$62$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/JsrSfBurst;Ljava/lang/String;JI)V
    .locals 14

    .line 2071
    move-object v1, p0

    move-object v2, p1

    move-object/from16 v3, p2

    .line 2073
    invoke-virtual {p1}, Lcom/prismraw/camera/JsrSfBurst;->equalExposure()Z

    move-result v4

    .line 2075
    const/4 v5, 0x0

    const/4 v6, 0x0

    if-eqz v4, :cond_1

    .line 2076
    :try_start_0
    iget-object v0, v1, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v0, p1}, Lcom/prismraw/camera/JsrSfProcessor;->merge(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v7
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 2077
    :try_start_1
    iget-boolean v0, v2, Lcom/prismraw/camera/JsrSfBurst;->artifact:Z

    if-eqz v0, :cond_0

    const-string v0, "JSR-SF \u00b7 \u53bb\u4f2a\u5f71\u4e0e\u672a\u53bb\u4f2a\u5f71\u7684 DNG \u548c JPEG \u5df2\u4fdd\u5b58"

    goto :goto_1

    :cond_0
    const-string v0, "JSR-SF \u00b7 2\u00d7 DNG \u548c JPEG \u5df2\u4fdd\u5b58"

    goto :goto_1

    .line 2094
    :catchall_0
    move-exception v0

    goto/16 :goto_9

    .line 2082
    :catch_0
    move-exception v0

    move-object v7, v6

    goto :goto_3

    .line 2079
    :cond_1
    move v0, v5

    move-object v7, v6

    :goto_0
    iget-object v8, v2, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v8, v8

    if-ge v0, v8, :cond_2

    iget-object v8, v1, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v8, p1, v0}, Lcom/prismraw/camera/RawStore;->writeBurstFrame(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;I)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v7

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 2080
    :cond_2
    const-string v0, "\u5b9e\u6d4b\u66dd\u5149\u4e0d\u4e00\u81f4 \u00b7 \u5df2\u4fdd\u7559\u8fde\u62cd\u539f\u7247"
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 2094
    :goto_1
    invoke-virtual {p1}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 2095
    iget-object v8, v2, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    invoke-static {v8, v6}, Ljava/util/Arrays;->fill([Ljava/lang/Object;Ljava/lang/Object;)V

    .line 2096
    :goto_2
    iput-boolean v5, v1, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2097
    move-object v6, v0

    goto :goto_6

    .line 2082
    :catch_1
    move-exception v0

    .line 2083
    :goto_3
    :try_start_2
    const-string v8, "Burst processing"

    invoke-static {v3, v8, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 2084
    const-string v0, "JSR-SF \u878d\u5408\u5931\u8d25 \u00b7 \u5df2\u4fdd\u7559\u8fde\u62cd\u539f\u7247"
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 2085
    const-string v8, "JSR-SF \u8fde\u62cd\u539f\u7247\u4fdd\u5b58\u5931\u8d25"

    if-eqz v4, :cond_4

    .line 2087
    move v9, v5

    :goto_4
    :try_start_3
    iget-object v10, v2, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v10, v10

    if-ge v9, v10, :cond_3

    iget-object v10, v1, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v10, p1, v9}, Lcom/prismraw/camera/RawStore;->writeBurstFrame(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;I)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v7
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_2
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    add-int/lit8 v9, v9, 0x1

    goto :goto_4

    .line 2091
    :cond_3
    goto :goto_5

    .line 2088
    :catch_2
    move-exception v0

    .line 2089
    :try_start_4
    const-string v9, "Burst source recovery"

    invoke-static {v3, v9, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 2090
    nop

    .line 2091
    move-object v0, v8

    goto :goto_5

    .line 2092
    :cond_4
    move-object v0, v8

    .line 2094
    :goto_5
    invoke-virtual {p1}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 2095
    iget-object v8, v2, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    invoke-static {v8, v6}, Ljava/util/Arrays;->fill([Ljava/lang/Object;Ljava/lang/Object;)V

    goto :goto_2

    .line 2099
    :goto_6
    :try_start_5
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v8, "frames"

    iget v9, v2, Lcom/prismraw/camera/JsrSfBurst;->received:I

    .line 2100
    invoke-virtual {v0, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v8, "equalExposure"

    invoke-virtual {v0, v8, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "tca"

    iget-boolean v8, v2, Lcom/prismraw/camera/JsrSfBurst;->tca:Z

    .line 2101
    invoke-virtual {v0, v4, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "advancedArtifact"

    iget-boolean v8, v2, Lcom/prismraw/camera/JsrSfBurst;->artifact:Z

    invoke-virtual {v0, v4, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "shutterToRequestMs"

    iget-wide v8, v2, Lcom/prismraw/camera/JsrSfBurst;->submittedAt:J

    iget-wide v10, v2, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    sub-long/2addr v8, v10

    long-to-double v8, v8

    const-wide v10, 0x412e848000000000L    # 1000000.0

    div-double/2addr v8, v10

    .line 2102
    invoke-virtual {v0, v4, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "shutterToFirstCaptureCallbackMs"

    .line 2103
    iget-wide v8, v2, Lcom/prismraw/camera/JsrSfBurst;->firstStartedAt:J

    const-wide/16 v12, 0x0

    cmp-long v8, v8, v12

    if-nez v8, :cond_5

    sget-object v8, Lorg/json/JSONObject;->NULL:Ljava/lang/Object;

    goto :goto_7

    :cond_5
    iget-wide v8, v2, Lcom/prismraw/camera/JsrSfBurst;->firstStartedAt:J

    iget-wide v12, v2, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    sub-long/2addr v8, v12

    long-to-double v8, v8

    div-double/2addr v8, v10

    invoke-static {v8, v9}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v8

    :goto_7
    invoke-virtual {v0, v4, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "firstToLastSensorFrameMs"

    iget-object v8, v2, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    iget-object v9, v2, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v9, v9

    add-int/lit8 v9, v9, -0x1

    aget-wide v8, v8, v9

    iget-object v12, v2, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    aget-wide v12, v12, v5

    sub-long/2addr v8, v12

    long-to-double v8, v8

    div-double/2addr v8, v10

    .line 2104
    invoke-virtual {v0, v4, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "shutterToAllRawBuffersMs"

    iget-wide v8, v2, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    sub-long v8, p3, v8

    long-to-double v8, v8

    div-double/2addr v8, v10

    .line 2105
    invoke-virtual {v0, v4, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "shutterToDngSavedMs"

    .line 2106
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v8

    iget-wide v12, v2, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    sub-long/2addr v8, v12

    long-to-double v8, v8

    div-double/2addr v8, v10

    invoke-virtual {v0, v4, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    .line 2107
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 2108
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    const-string v3, "jsr-sf-capture.json"

    invoke-static {v2, v3, v0}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_3

    .line 2109
    goto :goto_8

    :catch_3
    move-exception v0

    const-string v2, "JCamJsrSf"

    const-string v3, "Capture metrics"

    invoke-static {v2, v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 2110
    :goto_8
    nop

    .line 2111
    nop

    .line 2112
    iget-object v0, v1, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda35;

    move/from16 v3, p5

    invoke-direct {v2, p0, v3, v7, v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda35;-><init>(Lcom/prismraw/camera/CameraEngine;ILcom/prismraw/camera/RawStore$Saved;Ljava/lang/String;)V

    invoke-virtual {v0, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 2120
    return-void

    .line 2094
    :goto_9
    invoke-virtual {p1}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 2095
    iget-object v2, v2, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    invoke-static {v2, v6}, Ljava/util/Arrays;->fill([Ljava/lang/Object;Ljava/lang/Object;)V

    .line 2096
    iput-boolean v5, v1, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2097
    throw v0
.end method

.method synthetic lambda$finishN7Metering$57$com-prismraw-camera-CameraEngine(JZID)V
    .locals 8

    .line 1928
    const/4 v3, 0x0

    move-object v0, p0

    move-wide v1, p1

    move v4, p3

    move v5, p4

    move-wide v6, p5

    invoke-direct/range {v0 .. v7}, Lcom/prismraw/camera/CameraEngine;->submitJsrSfBurst(JZZID)V

    return-void
.end method

.method synthetic lambda$finishVivoHdrIfReady$45$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/RawStore$Saved;)V
    .locals 1

    .line 1822
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    iget-object p1, p1, Lcom/prismraw/camera/RawStore$Saved;->uri:Landroid/net/Uri;

    invoke-interface {v0, p1}, Lcom/prismraw/camera/CameraEngine$Listener;->burstSaved(Landroid/net/Uri;)V

    return-void
.end method

.method synthetic lambda$finishVivoHdrIfReady$46$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/RawStore$Saved;ILjava/lang/String;)V
    .locals 2

    .line 1822
    if-eqz p1, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda75;

    invoke-direct {v1, p0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda75;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/RawStore$Saved;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1823
    :cond_0
    iget p1, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p2, p1, :cond_1

    iget-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-nez p1, :cond_1

    iget-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, p3, p1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 1824
    :cond_1
    return-void
.end method

.method synthetic lambda$finishVivoHdrIfReady$47$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/VivoHdrBurst;Ljava/lang/String;I)V
    .locals 5

    .line 1801
    const-string v0, "JCamVivoHdr"

    .line 1804
    const/4 v1, 0x0

    const/4 v2, 0x0

    :try_start_0
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v3, p1}, Lcom/prismraw/camera/VivoHdrProcessor;->merge(Landroid/content/Context;Lcom/prismraw/camera/VivoHdrBurst;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v2

    .line 1805
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " \u00b7 DNG \u548c JPEG \u5df2\u4fdd\u5b58"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 1816
    :goto_0
    invoke-virtual {p1}, Lcom/prismraw/camera/VivoHdrBurst;->close()V

    .line 1817
    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 1818
    goto :goto_3

    .line 1816
    :catchall_0
    move-exception p2

    goto :goto_4

    .line 1806
    :catch_0
    move-exception v3

    .line 1807
    :try_start_1
    const-string v4, "HDR fusion failed"

    invoke-static {v0, v4, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1809
    :try_start_2
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    invoke-static {v3, p1}, Lcom/prismraw/camera/VivoHdrProcessor;->recover(Landroid/content/Context;Lcom/prismraw/camera/VivoHdrBurst;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v2

    .line 1810
    if-nez v2, :cond_0

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " \u5408\u6210\u5931\u8d25"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    :goto_1
    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    goto :goto_2

    :cond_0
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " \u5408\u6210\u5931\u8d25 \u00b7 \u5df2\u4fdd\u7559 RAW \u539f\u7247"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    .line 1814
    :goto_2
    goto :goto_0

    .line 1811
    :catch_1
    move-exception v3

    .line 1812
    :try_start_3
    const-string v4, "HDR source recovery"

    invoke-static {v0, v4, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1813
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v0, " \u539f\u7247\u4fdd\u5b58\u5931\u8d25"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    goto :goto_0

    .line 1819
    :goto_3
    nop

    .line 1820
    nop

    .line 1821
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda22;

    invoke-direct {v0, p0, v2, p3, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda22;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/RawStore$Saved;ILjava/lang/String;)V

    invoke-virtual {p1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1825
    return-void

    .line 1816
    :goto_4
    invoke-virtual {p1}, Lcom/prismraw/camera/VivoHdrBurst;->close()V

    .line 1817
    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 1818
    throw p2
.end method

.method synthetic lambda$focusAt$28$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/CameraEngine$Lens;Ljava/util/function/Consumer;FFF)V
    .locals 15

    .line 1166
    move-object v7, p0

    move-object/from16 v0, p2

    iget-boolean v1, v7, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-eqz v1, :cond_b

    iget-boolean v1, v7, Lcom/prismraw/camera/CameraEngine;->busy:Z

    if-nez v1, :cond_b

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    if-nez v1, :cond_0

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    if-eqz v1, :cond_b

    :cond_0
    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    move-object/from16 v2, p1

    if-ne v2, v1, :cond_b

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->shotAfterFocus:Ljava/lang/Runnable;

    if-nez v1, :cond_b

    iget-wide v1, v7, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfShutterAt:J

    const-wide/16 v3, 0x0

    cmp-long v1, v1, v3

    if-nez v1, :cond_b

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    if-eqz v1, :cond_1

    goto/16 :goto_7

    .line 1171
    :cond_1
    invoke-static {v7, v0}, Lcom/prismraw/camera/CameraPower;->tap(Lcom/prismraw/camera/CameraEngine;Ljava/util/function/Consumer;)Z
    move-result v1
    if-eqz v1, :legacy_focus
    return-void
    :legacy_focus

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->focusCrop:Landroid/graphics/Rect;

    .line 1172
    if-nez v1, :cond_2

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_ACTIVE_ARRAY_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/graphics/Rect;

    .line 1173
    :cond_2
    const-string v8, "JCamFocus"

    if-eqz v1, :cond_a

    invoke-virtual {v1}, Landroid/graphics/Rect;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_a

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v2}, Lcom/prismraw/camera/CameraEngine$Lens;->supportsTapFocus()Z

    move-result v2

    if-nez v2, :cond_3

    goto/16 :goto_6

    .line 1178
    :cond_3
    new-instance v2, Landroid/graphics/RectF;

    invoke-direct {v2, v1}, Landroid/graphics/RectF;-><init>(Landroid/graphics/Rect;)V

    .line 1179
    invoke-virtual {v2}, Landroid/graphics/RectF;->width()F

    move-result v3

    invoke-virtual {v2}, Landroid/graphics/RectF;->height()F

    move-result v4

    mul-float v4, v4, p3

    sub-float/2addr v3, v4

    .line 1180
    const/4 v4, 0x0

    cmpl-float v5, v3, v4

    const/high16 v6, 0x40000000    # 2.0f

    if-lez v5, :cond_4

    div-float/2addr v3, v6

    invoke-virtual {v2, v3, v4}, Landroid/graphics/RectF;->inset(FF)V

    goto :goto_0

    .line 1181
    :cond_4
    invoke-virtual {v2}, Landroid/graphics/RectF;->height()F

    move-result v3

    invoke-virtual {v2}, Landroid/graphics/RectF;->width()F

    move-result v5

    div-float v5, v5, p3

    sub-float/2addr v3, v5

    div-float/2addr v3, v6

    invoke-virtual {v2, v4, v3}, Landroid/graphics/RectF;->inset(FF)V

    .line 1182
    :goto_0
    invoke-virtual {v2}, Landroid/graphics/RectF;->width()F

    move-result v3

    invoke-virtual {v2}, Landroid/graphics/RectF;->height()F

    move-result v4

    invoke-static {v3, v4}, Ljava/lang/Math;->min(FF)F

    move-result v3

    const v4, 0x3df5c28f    # 0.12f

    mul-float/2addr v3, v4

    invoke-static {v3}, Ljava/lang/Math;->round(F)I

    move-result v3

    const/4 v4, 0x1

    invoke-static {v4, v3}, Ljava/lang/Math;->max(II)I

    move-result v13

    .line 1183
    iget v3, v1, Landroid/graphics/Rect;->left:I

    iget v5, v1, Landroid/graphics/Rect;->right:I

    sub-int/2addr v5, v13

    iget v9, v2, Landroid/graphics/RectF;->left:F

    invoke-virtual {v2}, Landroid/graphics/RectF;->width()F

    move-result v10

    mul-float v10, v10, p4

    add-float/2addr v9, v10

    int-to-float v10, v13

    div-float/2addr v10, v6

    sub-float/2addr v9, v10

    invoke-static {v9}, Ljava/lang/Math;->round(F)I

    move-result v6

    invoke-static {v5, v6}, Ljava/lang/Math;->min(II)I

    move-result v5

    invoke-static {v3, v5}, Ljava/lang/Math;->max(II)I

    move-result v3

    .line 1184
    iget v5, v1, Landroid/graphics/Rect;->top:I

    iget v1, v1, Landroid/graphics/Rect;->bottom:I

    sub-int/2addr v1, v13

    iget v6, v2, Landroid/graphics/RectF;->top:F

    invoke-virtual {v2}, Landroid/graphics/RectF;->height()F

    move-result v2

    mul-float v2, v2, p5

    add-float/2addr v6, v2

    sub-float/2addr v6, v10

    invoke-static {v6}, Ljava/lang/Math;->round(F)I

    move-result v2

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v5, v1}, Ljava/lang/Math;->max(II)I

    move-result v11

    .line 1185
    new-instance v1, Landroid/hardware/camera2/params/MeteringRectangle;

    const/16 v14, 0x3e8

    move-object v9, v1

    move v10, v3

    move v12, v13

    invoke-direct/range {v9 .. v14}, Landroid/hardware/camera2/params/MeteringRectangle;-><init>(IIIII)V

    .line 1186
    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    const/4 v9, 0x0

    if-eqz v2, :cond_5

    move v2, v4

    goto :goto_1

    :cond_5
    move v2, v9

    .line 1187
    :goto_1
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearFocus()V

    .line 1188
    new-instance v3, Lcom/prismraw/camera/CameraEngine$TapFocus;

    invoke-direct {v3, v1, v0}, Lcom/prismraw/camera/CameraEngine$TapFocus;-><init>(Landroid/hardware/camera2/params/MeteringRectangle;Ljava/util/function/Consumer;)V

    iput-object v3, v7, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    .line 1189
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->ndkSession:Lcom/prismraw/camera/NdkCaptureSession;

    const-wide/16 v10, 0x7d0

    if-eqz v0, :cond_7

    .line 1191
    if-eqz v2, :cond_6

    :try_start_0
    iget-wide v0, v7, Lcom/prismraw/camera/CameraEngine;->ndkPreviewRevision:J

    neg-long v2, v0

    const/4 v5, 0x2

    const/4 v6, 0x0

    const/4 v4, 0x0

    move-object v1, p0

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine;->submitNdk(JZILjava/lang/Integer;)V

    .line 1192
    :cond_6
    iget-wide v0, v7, Lcom/prismraw/camera/CameraEngine;->ndkPreviewRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    neg-long v2, v0

    const/4 v5, 0x1

    const/4 v6, 0x0

    const/4 v4, 0x0

    move-object v1, p0

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine;->submitNdk(JZILjava/lang/Integer;)V

    .line 1193
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->submitNdkPreview()V

    .line 1194
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->focusTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v1, v10, v11}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 1198
    goto :goto_2

    .line 1195
    :catch_0
    move-exception v0

    .line 1196
    invoke-direct {p0, v9}, Lcom/prismraw/camera/CameraEngine;->finishTapFocus(Z)V

    .line 1197
    const-string v1, "Could not trigger NDK autofocus"

    invoke-static {v8, v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1199
    :goto_2
    return-void

    .line 1202
    :cond_7
    :try_start_1
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;)V

    .line 1203
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine;->tapFocus:Lcom/prismraw/camera/CameraEngine$TapFocus;

    invoke-virtual {v0, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->setTag(Ljava/lang/Object;)V

    .line 1204
    nop

    .line 1205
    if-eqz v2, :cond_8

    .line 1206
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    const/4 v3, 0x2

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-virtual {v0, v2, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1207
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    invoke-virtual {v0}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v0

    goto :goto_3

    .line 1205
    :cond_8
    const/4 v0, 0x0

    .line 1209
    :goto_3
    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-virtual {v2, v3, v4}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1210
    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    invoke-virtual {v2}, Landroid/hardware/camera2/CaptureRequest$Builder;->build()Landroid/hardware/camera2/CaptureRequest;

    move-result-object v2

    .line 1211
    if-nez v0, :cond_9

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine;->previewCallback:Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;

    iget-object v4, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v0, v2, v3, v4}, Landroid/hardware/camera2/CameraCaptureSession;->capture(Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I

    goto :goto_4

    .line 1212
    :cond_9
    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine;->session:Landroid/hardware/camera2/CameraCaptureSession;

    filled-new-array {v0, v2}, [Landroid/hardware/camera2/CaptureRequest;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->previewCallback:Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;

    iget-object v4, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    invoke-virtual {v3, v0, v2, v4}, Landroid/hardware/camera2/CameraCaptureSession;->captureBurst(Ljava/util/List;Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;Landroid/os/Handler;)I

    .line 1213
    :goto_4
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-virtual {v0, v2, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1214
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->submitPreview()V

    .line 1215
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->focusTimeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v2, v10, v11}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1216
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "START lens="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " region="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v8, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1 .. :try_end_1} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_1

    .line 1221
    goto :goto_5

    .line 1217
    :catch_1
    move-exception v0

    .line 1218
    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->repeating:Landroid/hardware/camera2/CaptureRequest$Builder;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-static {v9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-virtual {v1, v2, v3}, Landroid/hardware/camera2/CaptureRequest$Builder;->set(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V

    .line 1219
    invoke-direct {p0, v9}, Lcom/prismraw/camera/CameraEngine;->finishTapFocus(Z)V

    .line 1220
    const-string v1, "Could not trigger autofocus"

    invoke-static {v8, v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1222
    :goto_5
    return-void

    .line 1174
    :cond_a
    :goto_6
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Point AF unavailable lens="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v8, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1175
    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda24;

    invoke-direct {v2, v0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda24;-><init>(Ljava/util/function/Consumer;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1176
    return-void

    .line 1168
    :cond_b
    :goto_7
    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v2, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda23;

    invoke-direct {v2, v0}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda23;-><init>(Ljava/util/function/Consumer;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1169
    return-void
.end method

.method synthetic lambda$lockAwb$34$com-prismraw-camera-CameraEngine(Z)V
    .locals 0

    .line 1353
    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->awbLock:Z

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    return-void
.end method

.method synthetic lambda$manualExposure$30$com-prismraw-camera-CameraEngine(IIJ)V
    .locals 2

    .line 1336
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-nez v0, :cond_0

    return-void

    :cond_0
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    const/4 v1, 0x0

    if-eqz v0, :cond_1

    if-nez p1, :cond_1

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    :cond_1
    invoke-static {p0, p1}, Lcom/prismraw/camera/LiveExposure;->begin(Lcom/prismraw/camera/CameraEngine;I)V
    iput p1, p0, Lcom/prismraw/camera/CameraEngine;->exposureLocks:I
    if-eqz p1, :cond_2

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result p1

    if-eqz p1, :cond_2

    const/4 v1, 0x1

    :cond_2
    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->manual:Z

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_SENSITIVITY_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p1, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/util/Range;

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_EXPOSURE_TIME_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Range;

    if-nez p1, :cond_3

    goto :goto_0

    :cond_3
    invoke-static {p2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/util/Range;->clamp(Ljava/lang/Comparable;)Ljava/lang/Comparable;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p2

    :goto_0
    iput p2, p0, Lcom/prismraw/camera/CameraEngine;->iso:I

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {p0, p1}, Lcom/prismraw/camera/CameraPower;->manualLimit(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/CameraEngine$Lens;)J

    move-result-wide p1

    if-nez v0, :cond_4

    goto :goto_1

    :cond_4
    invoke-static {p3, p4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p3

    invoke-virtual {v0, p3}, Landroid/util/Range;->clamp(Ljava/lang/Comparable;)Ljava/lang/Comparable;

    move-result-object p3

    check-cast p3, Ljava/lang/Long;

    invoke-virtual {p3}, Ljava/lang/Long;->longValue()J

    move-result-wide p3

    :goto_1
    invoke-static {p1, p2, p3, p4}, Ljava/lang/Math;->min(JJ)J

    move-result-wide p1

    iput-wide p1, p0, Lcom/prismraw/camera/CameraEngine;->exposure:J

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    return-void
.end method

.method synthetic lambda$meterN7Highlights$53$com-prismraw-camera-CameraEngine(Landroid/hardware/camera2/CameraCaptureSession;JZI)V
    .locals 8

    .line 1894
    const-wide/high16 v4, 0x3ff0000000000000L    # 1.0

    move-object v0, p0

    move-object v1, p1

    move-wide v2, p2

    move v6, p4

    move v7, p5

    invoke-direct/range {v0 .. v7}, Lcom/prismraw/camera/CameraEngine;->finishN7Metering(Landroid/hardware/camera2/CameraCaptureSession;JDZI)V

    return-void
.end method

.method synthetic lambda$meterN7Highlights$54$com-prismraw-camera-CameraEngine(Ljava/lang/Runnable;ILandroid/graphics/Bitmap;Landroid/hardware/camera2/CameraCaptureSession;JZII)V
    .locals 10

    .line 1901
    move-object v0, p0

    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->previewReadback:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 1903
    :try_start_0
    iget-object v1, v0, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    move-object v2, p1

    if-eq v1, v2, :cond_0

    .line 1913
    invoke-virtual {p3}, Landroid/graphics/Bitmap;->recycle()V

    .line 1903
    return-void

    .line 1904
    :cond_0
    nop

    .line 1905
    if-nez p9, :cond_1

    :try_start_1
    iget v1, v0, Lcom/prismraw/camera/CameraEngine;->ev:I

    move v2, p2

    if-ne v2, v1, :cond_1

    .line 1906
    invoke-virtual {p3}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v8

    invoke-virtual {p3}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v9

    .line 1907
    mul-int v1, v8, v9

    new-array v1, v1, [I

    .line 1908
    const/4 v6, 0x0

    const/4 v7, 0x0

    const/4 v4, 0x0

    move-object v2, p3

    move-object v3, v1

    move v5, v8

    invoke-virtual/range {v2 .. v9}, Landroid/graphics/Bitmap;->getPixels([IIIIIII)V

    .line 1909
    invoke-static {v1}, Lcom/prismraw/camera/AutoExposure;->n7HighlightScale([I)D

    move-result-wide v1

    move-wide v5, v1

    goto :goto_0

    .line 1911
    :cond_1
    const-wide/high16 v1, 0x3ff0000000000000L    # 1.0

    move-wide v5, v1

    :goto_0
    move-object v1, p0

    move-object v2, p4

    move-wide v3, p5

    move/from16 v7, p7

    move/from16 v8, p8

    invoke-direct/range {v1 .. v8}, Lcom/prismraw/camera/CameraEngine;->finishN7Metering(Landroid/hardware/camera2/CameraCaptureSession;JDZI)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1913
    invoke-virtual {p3}, Landroid/graphics/Bitmap;->recycle()V

    .line 1914
    nop

    .line 1915
    return-void

    .line 1913
    :catchall_0
    move-exception v0

    invoke-virtual {p3}, Landroid/graphics/Bitmap;->recycle()V

    .line 1914
    throw v0
.end method

.method synthetic lambda$meterN7Highlights$55$com-prismraw-camera-CameraEngine(Ljava/lang/Runnable;)V
    .locals 1

    .line 1919
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->n7MeterTimeout:Ljava/lang/Runnable;

    if-ne v0, p1, :cond_0

    invoke-interface {p1}, Ljava/lang/Runnable;->run()V

    :cond_0
    return-void
.end method

.method synthetic lambda$meterN7Highlights$56$com-prismraw-camera-CameraEngine(Landroid/view/Surface;Ljava/lang/Runnable;ILandroid/hardware/camera2/CameraCaptureSession;JZI)V
    .locals 13

    .line 1898
    move-object v11, p0

    const/16 v0, 0x48

    sget-object v1, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;

    const/16 v2, 0x60

    invoke-static {v2, v0, v1}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;

    move-result-object v12

    .line 1900
    :try_start_0
    new-instance v0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda62;

    move-object v1, v0

    move-object v2, p0

    move-object v3, p2

    move/from16 v4, p3

    move-object v5, v12

    move-object/from16 v6, p4

    move-wide/from16 v7, p5

    move/from16 v9, p7

    move/from16 v10, p8

    invoke-direct/range {v1 .. v10}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda62;-><init>(Lcom/prismraw/camera/CameraEngine;Ljava/lang/Runnable;ILandroid/graphics/Bitmap;Landroid/hardware/camera2/CameraCaptureSession;JZI)V

    iget-object v1, v11, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    move-object v2, p1

    invoke-static {p1, v12, v0, v1}, Landroid/view/PixelCopy;->request(Landroid/view/Surface;Landroid/graphics/Bitmap;Landroid/view/PixelCopy$OnPixelCopyFinishedListener;Landroid/os/Handler;)V
    :try_end_0
    .catch Ljava/lang/IllegalArgumentException; {:try_start_0 .. :try_end_0} :catch_0

    .line 1920
    goto :goto_0

    .line 1916
    :catch_0
    move-exception v0

    .line 1917
    invoke-virtual {v12}, Landroid/graphics/Bitmap;->recycle()V

    .line 1918
    iget-object v0, v11, Lcom/prismraw/camera/CameraEngine;->previewReadback:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 1919
    iget-object v0, v11, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda63;

    move-object v2, p2

    invoke-direct {v1, p0, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda63;-><init>(Lcom/prismraw/camera/CameraEngine;Ljava/lang/Runnable;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1921
    :goto_0
    return-void
.end method

.method synthetic lambda$new$0$com-prismraw-camera-CameraEngine()V
    .locals 1

    .line 203
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->finishTapFocus(Z)V

    return-void
.end method

.method synthetic lambda$new$1$com-prismraw-camera-CameraEngine()V
    .locals 1

    .line 205
    const-string v0, "\u62cd\u6444\u8d85\u65f6\uff0c\u8bf7\u91cd\u8bd5"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$new$2$com-prismraw-camera-CameraEngine()V
    .locals 3

    .line 212
    const-wide/16 v0, 0x0

    iput-wide v0, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfShutterAt:J

    .line 213
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    iget v1, p0, Lcom/prismraw/camera/CameraEngine;->pendingJsrSfCount:I

    const/16 v2, 0xa

    if-eq v1, v2, :cond_0

    const-string v1, "JSR-Nano"

    goto :goto_0

    :cond_0
    const-string v1, "JSR-SF"

    :goto_0
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " \u81ea\u52a8\u6d4b\u5149\u8d85\u65f6\uff0c\u8bf7\u91cd\u8bd5"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 214
    invoke-direct {p0, v0}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V

    .line 215
    iget-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V

    .line 216
    return-void
.end method

.method synthetic lambda$observeNdkPreview$25$com-prismraw-camera-CameraEngine(IJF)V
    .locals 1

    .line 1160
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {v0, p1, p2, p3, p4}, Lcom/prismraw/camera/CameraEngine$Listener;->observed(IJF)V

    return-void
.end method

.method synthetic lambda$open$4$com-prismraw-camera-CameraEngine(ILcom/prismraw/camera/CameraCatalog$Output;ZLcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V
    .locals 1

    .line 262
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-eq p1, v0, :cond_0

    return-void

    .line 263
    :cond_0
    iput p1, p0, Lcom/prismraw/camera/CameraEngine;->currentOpen:I

    .line 264
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->attemptedRoutes:Ljava/util/Set;

    invoke-interface {p1}, Ljava/util/Set;->clear()V

    .line 265
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 266
    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    .line 267
    iput-boolean p3, p0, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    .line 268
    const/4 p1, 0x0

    iput p1, p0, Lcom/prismraw/camera/CameraEngine;->openRetries:I

    .line 269
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->logicalOnlyCameras:Ljava/util/Set;

    iget-object p2, p4, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-interface {p1, p2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_1

    .line 270
    invoke-direct {p0, p4}, Lcom/prismraw/camera/CameraEngine;->directAlternative(Lcom/prismraw/camera/CameraEngine$Lens;)Lcom/prismraw/camera/CameraEngine$Lens;

    move-result-object p1

    .line 271
    if-eqz p1, :cond_1

    .line 272
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "Using saved independent route "

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, " for "

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p4}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const-string p3, "JCamCamera"

    invoke-static {p3, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 273
    iput-object p4, p0, Lcom/prismraw/camera/CameraEngine;->physicalRouteBeforeDirect:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 274
    invoke-direct {p0, p1, p5}, Lcom/prismraw/camera/CameraEngine;->openWorker(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    .line 275
    return-void

    .line 278
    :cond_1
    invoke-direct {p0, p4, p5}, Lcom/prismraw/camera/CameraEngine;->openWorker(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    .line 279
    return-void
.end method

.method synthetic lambda$openJava$6$com-prismraw-camera-CameraEngine(ILandroid/graphics/SurfaceTexture;)V
    .locals 1

    .line 338
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_0

    const-string p1, "\u6253\u5f00\u5931\u8d25\uff1a\u8fde\u63a5\u76f8\u673a\u8d85\u65f6"

    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/CameraEngine;->recoverOpenRoute(Landroid/graphics/SurfaceTexture;Ljava/lang/String;)V

    .line 339
    :cond_0
    return-void
.end method

.method synthetic lambda$openNdkStream$7$com-prismraw-camera-CameraEngine(Landroid/media/ImageReader;)V
    .locals 1

    .line 396
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->discardedYuv:Landroid/media/ImageReader;

    if-ne p1, v0, :cond_0

    invoke-virtual {p1}, Landroid/media/ImageReader;->acquireLatestImage()Landroid/media/Image;

    move-result-object p1

    if-eqz p1, :cond_0

    invoke-virtual {p1}, Landroid/media/Image;->close()V

    .line 397
    :cond_0
    return-void
.end method

.method synthetic lambda$openNdkStream$8$com-prismraw-camera-CameraEngine(ILandroid/media/ImageReader;)V
    .locals 0

    .line 403
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/CameraEngine;->receiveNdkImage(ILandroid/media/ImageReader;)V

    return-void
.end method

.method synthetic lambda$openNdkStream$9$com-prismraw-camera-CameraEngine(ILandroid/media/ImageReader;Landroid/graphics/SurfaceTexture;)V
    .locals 1

    .line 456
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->reader:Landroid/media/ImageReader;

    if-ne p2, v0, :cond_0

    iget-boolean p2, p0, Lcom/prismraw/camera/CameraEngine;->ready:Z

    if-nez p2, :cond_0

    .line 457
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "NDK session did not deliver a preview result for "

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const-string v0, "JCamCamera"

    invoke-static {v0, p2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 458
    invoke-direct {p0, p1, p3}, Lcom/prismraw/camera/CameraEngine;->fallbackNdkToJava(ILandroid/graphics/SurfaceTexture;)V

    .line 460
    :cond_0
    return-void
.end method

.method synthetic lambda$openWorker$5$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 3

    .line 286
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine;->output:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-boolean v2, p0, Lcom/prismraw/camera/CameraEngine;->burstOutput:Z

    invoke-static {v0, p1, v1, v2}, Lcom/prismraw/camera/CameraCatalog;->supportsSessionStream(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;Z)Z

    move-result p1

    return p1
.end method

.method synthetic lambda$publishOpened$24$com-prismraw-camera-CameraEngine(ILcom/prismraw/camera/CameraEngine$Lens;Landroid/util/Size;Landroid/util/Size;)V
    .locals 1

    .line 935
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-eq p1, v0, :cond_0

    return-void

    .line 936
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {v0, p2, p3, p4}, Lcom/prismraw/camera/CameraEngine$Listener;->opened(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/util/Size;Landroid/util/Size;)V

    .line 937
    iget p2, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-ne p1, p2, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    const-string p2, "\u51c6\u5907\u5c31\u7eea"

    const/4 p3, 0x1

    invoke-interface {p1, p2, p3}, Lcom/prismraw/camera/CameraEngine$Listener;->state(Ljava/lang/String;Z)V

    .line 938
    :cond_1
    return-void
.end method

.method synthetic lambda$publishRawPreview$69$com-prismraw-camera-CameraEngine(ILandroid/graphics/Bitmap;)V
    .locals 2

    .line 2257
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->rawPreviewPosted:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 2258
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-ne p1, v0, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {p1, p2}, Lcom/prismraw/camera/CameraEngine$Listener;->rawPreview(Landroid/graphics/Bitmap;)V

    .line 2259
    :cond_0
    return-void
.end method

.method synthetic lambda$reportN7CaptureProgress$58$com-prismraw-camera-CameraEngine(I)V
    .locals 1

    .line 2044
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {v0, p1}, Lcom/prismraw/camera/CameraEngine$Listener;->n7CaptureProgress(I)V

    return-void
.end method

.method synthetic lambda$retryOpen$11$com-prismraw-camera-CameraEngine(ILcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V
    .locals 1

    .line 533
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_0

    invoke-direct {p0, p2, p3}, Lcom/prismraw/camera/CameraEngine;->openWorker(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    .line 534
    :cond_0
    return-void
.end method

.method synthetic lambda$retryOpen$12$com-prismraw-camera-CameraEngine(ILjava/lang/String;)V
    .locals 1

    .line 546
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->generation:I

    if-ne p1, v0, :cond_0

    invoke-direct {p0, p2}, Lcom/prismraw/camera/CameraEngine;->stopOpening(Ljava/lang/String;)V

    .line 547
    :cond_0
    return-void
.end method

.method synthetic lambda$setEv$31$com-prismraw-camera-CameraEngine(I)V
    .locals 2

    .line 1337
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-nez v0, :cond_0

    return-void

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_COMPENSATION_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Range;

    const/4 v1, 0x0

    if-nez v0, :cond_1

    move p1, v1

    goto :goto_0

    :cond_1
    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/util/Range;->clamp(Ljava/lang/Comparable;)Ljava/lang/Comparable;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    :goto_0
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->ev:I

    if-eq p1, v0, :cond_2

    iput-boolean v1, p0, Lcom/prismraw/camera/CameraEngine;->metered:Z

    :cond_2
    invoke-static {p0, p1}, Lcom/prismraw/camera/LiveExposure;->compensate(Lcom/prismraw/camera/CameraEngine;I)V
    iput p1, p0, Lcom/prismraw/camera/CameraEngine;->ev:I

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    return-void
.end method

.method synthetic lambda$setFocus$32$com-prismraw-camera-CameraEngine(ZF)V
    .locals 1

    .line 1339
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-nez v0, :cond_0

    return-void

    .line 1340
    :cond_0
    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraEngine$Lens;->maxDiopters()F

    move-result p1

    const/4 v0, 0x0

    cmpl-float p1, p1, v0

    if-lez p1, :cond_1

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearFocus()V

    invoke-direct {p0, p2}, Lcom/prismraw/camera/CameraEngine;->startFocusHold(F)V

    goto :goto_0

    .line 1341
    :cond_1
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->restorePreviewFocus()V

    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->runShotAfterFocus()V

    .line 1342
    :goto_0
    return-void
.end method

.method synthetic lambda$setInstantWhiteBalance$33$com-prismraw-camera-CameraEngine(ZZ)V
    .locals 2

    .line 1345
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->instantStyle:Z

    if-ne v0, p1, :cond_0

    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine;->instant5000K:Z

    if-ne v0, p2, :cond_0

    return-void

    .line 1346
    :cond_0
    iput-boolean p1, p0, Lcom/prismraw/camera/CameraEngine;->instantStyle:Z

    .line 1347
    iput-boolean p2, p0, Lcom/prismraw/camera/CameraEngine;->instant5000K:Z

    .line 1348
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/CameraEngine;->fixedWhite:Lcom/prismraw/camera/InstantWhiteBalance;

    .line 1349
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->update()V

    .line 1350
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "instant="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " 5000K="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "JCamWB"

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1351
    return-void
.end method

.method synthetic lambda$status$3$com-prismraw-camera-CameraEngine(ILjava/lang/String;Z)V
    .locals 1

    .line 256
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-ne p1, v0, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {p1, p2, p3}, Lcom/prismraw/camera/CameraEngine$Listener;->state(Ljava/lang/String;Z)V

    .line 257
    :cond_0
    return-void
.end method

.method synthetic lambda$stopOpening$10$com-prismraw-camera-CameraEngine(ILjava/lang/String;)V
    .locals 1

    .line 521
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    if-ne p1, v0, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {p1, p2}, Lcom/prismraw/camera/CameraEngine$Listener;->cameraOpenFailed(Ljava/lang/String;)V

    .line 522
    :cond_0
    return-void
.end method

.method synthetic lambda$tryWrite$70$com-prismraw-camera-CameraEngine(ZLcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;Ljava/lang/String;D)V
    .locals 6

    .line 2392
    if-eqz p1, :cond_0

    move-object v0, p0

    move-object v1, p2

    move-object v2, p3

    move-object v3, p4

    move-wide v4, p5

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine;->developSingle(Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;Ljava/lang/String;D)V

    .line 2393
    :cond_0
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {p1, p2}, Lcom/prismraw/camera/CameraEngine$Listener;->saved(Lcom/prismraw/camera/RawStore$Saved;)V

    .line 2394
    return-void
.end method

.method synthetic lambda$writeN7Burst$63$com-prismraw-camera-CameraEngine(II)V
    .locals 1

    .line 2172
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {v0, p1, p2}, Lcom/prismraw/camera/CameraEngine$Listener;->n7Progress(II)V

    return-void
.end method

.method synthetic lambda$writeN7Burst$64$com-prismraw-camera-CameraEngine(II)V
    .locals 2

    .line 2172
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda17;

    invoke-direct {v1, p0, p1, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda17;-><init>(Lcom/prismraw/camera/CameraEngine;II)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method synthetic lambda$writeN7Burst$65$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/N7Htp$Fallback;)V
    .locals 1

    .line 2173
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {v0, p1}, Lcom/prismraw/camera/CameraEngine$Listener;->n7Fallback(Lcom/prismraw/camera/N7Htp$Fallback;)V

    return-void
.end method

.method synthetic lambda$writeN7Burst$66$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/N7Htp$Fallback;)V
    .locals 2

    .line 2173
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda49;

    invoke-direct {v1, p0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda49;-><init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/N7Htp$Fallback;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method synthetic lambda$writeN7Burst$67$com-prismraw-camera-CameraEngine(Ljava/lang/String;Landroid/net/Uri;)V
    .locals 1

    .line 2205
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {v0, p1, p2}, Lcom/prismraw/camera/CameraEngine$Listener;->n7Finished(Ljava/lang/String;Landroid/net/Uri;)V

    return-void
.end method

.method synthetic lambda$writeN7Burst$68$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/N7CaptureDiagnostics;Lcom/prismraw/camera/JsrSfBurst;J)V
    .locals 17

    .line 2126
    move-object/from16 v1, p0

    move-object/from16 v8, p1

    move-object/from16 v9, p2

    const-string v10, "JCamN7"

    .line 2127
    nop

    .line 2129
    nop

    .line 2130
    nop

    .line 2132
    const/4 v11, 0x0

    const/4 v12, 0x0

    :try_start_0
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    iget-boolean v0, v1, Lcom/prismraw/camera/CameraEngine;->night602:Z

    iput-boolean v0, v9, Lcom/prismraw/camera/JsrSfBurst;->night602:Z

    const-string v0, "\u8bfb\u53d6\u8fde\u62cd\u5143\u6570\u636e\u4e0e\u68c0\u67e5\u66dd\u5149"

    invoke-virtual {v8, v0}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 2133
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v2, "\u5e27\u53f7\tISO\t\u66dd\u5149(ns)\t\u5bf9\u7126\u8ddd\u79bb\tRAW \u65f6\u95f4\u6233(ns)"

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 2134
    move v2, v11

    :goto_0
    iget-object v3, v9, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    array-length v3, v3

    if-ge v2, v3, :cond_0

    .line 2135
    iget-object v3, v9, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v3, v3, v2

    .line 2136
    const/16 v4, 0xa

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const/16 v5, 0x9

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v4

    sget-object v6, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v3, v6}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v6

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v4

    .line 2137
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v4

    sget-object v6, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v3, v6}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v6

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v4

    .line 2138
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v4

    sget-object v6, Landroid/hardware/camera2/CaptureResult;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v3, v6}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v9, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    aget-wide v4, v4, v2

    invoke-virtual {v3, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    .line 2134
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 2140
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v8, v0}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 2141
    invoke-virtual/range {p2 .. p2}, Lcom/prismraw/camera/JsrSfBurst;->equalExposure()Z

    move-result v13
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_3
    .catch Ljava/lang/OutOfMemoryError; {:try_start_0 .. :try_end_0} :catch_3
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 2142
    if-nez v13, :cond_1

    .line 2143
    :try_start_1
    const-string v0, "JSR \u00b7 \u5b9e\u6d4b\u66dd\u5149\u4e0d\u4e00\u81f4"

    move v14, v11

    move-object v2, v12

    goto/16 :goto_5

    .line 2145
    :cond_1
    iget-object v0, v9, Lcom/prismraw/camera/JsrSfBurst;->n7UntrimmedExposure:Lcom/prismraw/camera/AutoExposure;

    if-eqz v0, :cond_2

    .line 2146
    iget-object v0, v9, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v0, v0, v11

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v0, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v2

    .line 2147
    iget-object v0, v9, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v0, v0, v11

    sget-object v4, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v0, v4}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    .line 2148
    iget-object v4, v9, Lcom/prismraw/camera/JsrSfBurst;->n7UntrimmedExposure:Lcom/prismraw/camera/AutoExposure;

    invoke-virtual {v4, v2, v3, v0}, Lcom/prismraw/camera/AutoExposure;->ratioTo(JI)D

    move-result-wide v2

    .line 2149
    const-wide/high16 v4, 0x4000000000000000L    # 2.0

    const-wide v6, 0x3fe5555555555555L    # 0.6666666666666666

    invoke-static {v4, v5, v6, v7}, Ljava/lang/Math;->pow(DD)D

    move-result-wide v4

    const-wide/high16 v6, 0x3ff0000000000000L    # 1.0

    invoke-static {v6, v7, v2, v3}, Ljava/lang/Math;->max(DD)D

    move-result-wide v2

    invoke-static {v4, v5, v2, v3}, Ljava/lang/Math;->min(DD)D

    move-result-wide v2

    double-to-float v0, v2

    iput v0, v9, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    .line 2152
    :cond_2
    iget-object v0, v9, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v0, v0

    iget-boolean v2, v9, Lcom/prismraw/camera/JsrSfBurst;->night602:Z

    if-eqz v2, :cond_3

    invoke-static {v0}, Lcom/prismraw/camera/NightNet;->order(I)[I

    move-result-object v4

    goto/16 :goto_3

    :cond_3
    const/16 v2, 0x64

    if-ne v0, v2, :cond_6

    .line 2153
    iget-object v0, v9, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v0, v0

    new-array v2, v0, [I

    .line 2155
    div-int/lit8 v3, v0, 0x2

    .line 2156
    aput v3, v2, v11

    .line 2157
    move v4, v11

    :goto_1
    if-ge v4, v3, :cond_4

    add-int/lit8 v5, v4, 0x1

    aput v4, v2, v5

    move v4, v5

    goto :goto_1

    .line 2158
    :cond_4
    add-int/lit8 v3, v3, 0x1

    :goto_2
    if-ge v3, v0, :cond_5

    aput v3, v2, v3

    add-int/lit8 v3, v3, 0x1

    goto :goto_2

    .line 2159
    :cond_5
    move-object v4, v2

    goto :goto_3

    .line 2160
    :cond_6
    const-string v0, "\u5f00\u59cb\u6e05\u6670\u5ea6\u7b5b\u9009"

    invoke-virtual {v8, v0}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 2161
    invoke-static/range {p2 .. p2}, Lcom/prismraw/camera/N7Sharpness;->select(Lcom/prismraw/camera/JsrSfBurst;)Lcom/prismraw/camera/N7Sharpness$Selection;

    move-result-object v0

    .line 2162
    iget-object v2, v0, Lcom/prismraw/camera/N7Sharpness$Selection;->indices:[I

    invoke-static {v9, v0}, Lcom/prismraw/camera/NanoArchive;->ranked(Lcom/prismraw/camera/JsrSfBurst;Lcom/prismraw/camera/N7Sharpness$Selection;)V

    .line 2163
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Sharpness: kept="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-static {v2}, Ljava/util/Arrays;->toString([I)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " regions="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget v4, v0, Lcom/prismraw/camera/N7Sharpness$Selection;->regions:I

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " cutoff="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v4, v0, Lcom/prismraw/camera/N7Sharpness$Selection;->cutoff:D

    invoke-virtual {v3, v4, v5}, Ljava/lang/StringBuilder;->append(D)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " scores="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v0, v0, Lcom/prismraw/camera/N7Sharpness$Selection;->scores:[D

    .line 2165
    invoke-static {v0}, Ljava/util/Arrays;->toString([D)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 2166
    invoke-static {v10, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 2167
    invoke-virtual {v8, v0}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    move-object v4, v2

    .line 2169
    :goto_3
    array-length v14, v4
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_2
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1 .. :try_end_1} :catch_2
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 2170
    :try_start_2
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u8fdb\u5165\u5408\u6210  \u53c2\u8003\u5e27="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    aget v2, v4, v11

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, "  \u5165\u9009\u5e27="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {v4}, Ljava/util/Arrays;->toString([I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v8, v0}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 2171
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    new-instance v6, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda29;

    invoke-direct {v6, v1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda29;-><init>(Lcom/prismraw/camera/CameraEngine;)V
    invoke-virtual {v8, v6}, Lcom/prismraw/camera/N7CaptureDiagnostics;->monitor(Lcom/prismraw/camera/N7Job$Progress;)Lcom/prismraw/camera/N7Job$Progress;
    move-result-object v6

    new-instance v7, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda30;

    invoke-direct {v7, v1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda30;-><init>(Lcom/prismraw/camera/CameraEngine;)V

    move-object/from16 v3, p2

    move-object/from16 v5, p1

    iget-boolean v0, v3, Lcom/prismraw/camera/JsrSfBurst;->night602:Z

    if-eqz v0, :cond_7

    invoke-static/range {v2 .. v7}, Lcom/prismraw/camera/NightJob;->merge(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;[ILcom/prismraw/camera/N7CaptureDiagnostics;Lcom/prismraw/camera/N7Job$Progress;Ljava/util/function/Consumer;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v0

    goto :goto_4

    :cond_7
    invoke-static/range {v2 .. v7}, Lcom/prismraw/camera/N7Job;->merge(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;[ILcom/prismraw/camera/N7CaptureDiagnostics;Lcom/prismraw/camera/N7Job$Progress;Ljava/util/function/Consumer;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v0

    :goto_4
    iget-object v2, v0, Lcom/prismraw/camera/RawStore$Saved;->uri:Landroid/net/Uri;
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1
    .catch Ljava/lang/OutOfMemoryError; {:try_start_2 .. :try_end_2} :catch_1
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 2174
    :try_start_3
    invoke-static {v0}, Lcom/prismraw/camera/DngFirst;->message(Lcom/prismraw/camera/RawStore$Saved;)Ljava/lang/String;
    move-result-object v0
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catch Ljava/lang/OutOfMemoryError; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 2182
    :goto_5
    invoke-virtual/range {p2 .. p2}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 2183
    iget-object v3, v9, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    invoke-static {v3, v12}, Ljava/util/Arrays;->fill([Ljava/lang/Object;Ljava/lang/Object;)V

    .line 2184
    iput-boolean v11, v1, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2185
    move-object v3, v0

    goto :goto_8

    .line 2176
    :catch_0
    move-exception v0

    goto :goto_7

    :catch_1
    move-exception v0

    goto :goto_6

    :catch_2
    move-exception v0

    move v14, v11

    goto :goto_6

    .line 2182
    :catchall_0
    move-exception v0

    goto/16 :goto_e

    .line 2176
    :catch_3
    move-exception v0

    move v13, v11

    move v14, v13

    :goto_6
    move-object v2, v12

    .line 2177
    :goto_7
    :try_start_4
    const-string v3, "N7 processing"

    invoke-static {v10, v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 2178
    nop

    .line 2179
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v3

    .line 2180
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "\u5408\u6210\u5931\u8d25\uff1a"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    if-eqz v3, :cond_8

    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v5

    if-eqz v5, :cond_9

    :cond_8
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v3

    :cond_9
    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 2182
    invoke-virtual/range {p2 .. p2}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 2183
    iget-object v4, v9, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    invoke-static {v4, v12}, Ljava/util/Arrays;->fill([Ljava/lang/Object;Ljava/lang/Object;)V

    .line 2184
    iput-boolean v11, v1, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2185
    move-object v12, v0

    .line 2187
    :goto_8
    :try_start_5
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "frames"

    iget v5, v9, Lcom/prismraw/camera/JsrSfBurst;->received:I

    .line 2188
    invoke-virtual {v0, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "equalExposure"

    invoke-virtual {v0, v4, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "selectedFrames"

    .line 2189
    invoke-virtual {v0, v4, v14}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "shutterToRequestMs"

    iget-wide v5, v9, Lcom/prismraw/camera/JsrSfBurst;->submittedAt:J

    iget-wide v13, v9, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    sub-long/2addr v5, v13

    long-to-double v5, v5

    const-wide v13, 0x412e848000000000L    # 1000000.0

    div-double/2addr v5, v13

    .line 2190
    invoke-virtual {v0, v4, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "shutterToFirstCaptureCallbackMs"

    .line 2191
    iget-wide v5, v9, Lcom/prismraw/camera/JsrSfBurst;->firstStartedAt:J

    const-wide/16 v15, 0x0

    cmp-long v5, v5, v15

    if-nez v5, :cond_a

    sget-object v5, Lorg/json/JSONObject;->NULL:Ljava/lang/Object;

    move-object v15, v12

    goto :goto_9

    .line 2192
    :cond_a
    iget-wide v5, v9, Lcom/prismraw/camera/JsrSfBurst;->firstStartedAt:J
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_5

    move-object v15, v12

    :try_start_6
    iget-wide v11, v9, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    sub-long/2addr v5, v11

    long-to-double v5, v5

    div-double/2addr v5, v13

    invoke-static {v5, v6}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v5

    .line 2191
    :goto_9
    invoke-virtual {v0, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "firstToLastSensorFrameMs"

    iget-object v5, v9, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    iget-object v6, v9, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    array-length v6, v6

    add-int/lit8 v6, v6, -0x1

    aget-wide v5, v5, v6

    iget-object v11, v9, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    const/4 v7, 0x0

    aget-wide v11, v11, v7

    sub-long/2addr v5, v11

    long-to-double v5, v5

    div-double/2addr v5, v13

    .line 2193
    invoke-virtual {v0, v4, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "shutterToAllRawBuffersMs"

    iget-wide v5, v9, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    sub-long v5, p3, v5

    long-to-double v5, v5

    div-double/2addr v5, v13

    .line 2194
    invoke-virtual {v0, v4, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "shutterToDngSavedMs"

    .line 2195
    if-nez v2, :cond_b

    sget-object v5, Lorg/json/JSONObject;->NULL:Ljava/lang/Object;

    goto :goto_a

    .line 2196
    :cond_b
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v5

    iget-wide v11, v9, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    sub-long/2addr v5, v11

    long-to-double v5, v5

    div-double/2addr v5, v13

    invoke-static {v5, v6}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v5

    .line 2195
    :goto_a
    invoke-virtual {v0, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "previewExposureScale"

    iget v5, v9, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    float-to-double v5, v5

    .line 2197
    invoke-virtual {v0, v4, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    .line 2198
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "N7_CAPTURE "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v10, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 2199
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v8, v4}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 2200
    iget-object v4, v1, Lcom/prismraw/camera/CameraEngine;->context:Landroid/content/Context;

    const-string v5, "n7-capture.json"

    invoke-static {v9, v0}, Lcom/prismraw/camera/NanoArchive;->captureInfo(Lcom/prismraw/camera/JsrSfBurst;Lorg/json/JSONObject;)V

    invoke-static {v4, v5, v0}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_4

    .line 2201
    goto :goto_c

    :catch_4
    move-exception v0

    goto :goto_b

    :catch_5
    move-exception v0

    move-object v15, v12

    :goto_b
    const-string v4, "Capture metrics"

    invoke-static {v10, v4, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 2202
    :goto_c
    const/4 v5, 0x0
    if-nez v2, :burst_outcome
    invoke-static {v8}, Lcom/prismraw/camera/DngFirst;->outcome(Lcom/prismraw/camera/N7CaptureDiagnostics;)Lcom/prismraw/camera/DngFirstStore$Entry;
    move-result-object v5
    if-eqz v5, :burst_outcome
    invoke-virtual {v5}, Lcom/prismraw/camera/DngFirstStore$Entry;->outcome()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v5}, Lcom/prismraw/camera/DngFirstStore$Entry;->published()Z
    move-result v4
    if-eqz v4, :burst_outcome
    iget-object v4, v5, Lcom/prismraw/camera/DngFirstStore$Entry;->uri:Ljava/lang/String;
    invoke-static {v4}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;
    move-result-object v2

    :burst_outcome
    invoke-static {v9, v3, v15, v2}, Lcom/prismraw/camera/NanoArchive;->done(Lcom/prismraw/camera/JsrSfBurst;Ljava/lang/String;Ljava/lang/Throwable;Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    if-nez v5, :cond_c
    if-nez v2, :cond_c

    const-string v4, "\uff0c\u672a\u751f\u6210\u5408\u6210\u56fe"

    goto :goto_d

    :cond_c
    const-string v4, ""

    :goto_d
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    move-object v12, v15

    invoke-virtual {v8, v0, v12, v2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->finish(Ljava/lang/String;Ljava/lang/Throwable;Landroid/net/Uri;)V

    .line 2203
    nop

    .line 2204
    nop

    .line 2205
    iget-object v0, v1, Lcom/prismraw/camera/CameraEngine;->main:Landroid/os/Handler;

    new-instance v4, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda31;

    invoke-direct {v4, v1, v3, v2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda31;-><init>(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {v0, v4}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 2206
    return-void

    .line 2182
    :goto_e
    invoke-static {v9, v0}, Lcom/prismraw/camera/NanoArchive;->abort(Lcom/prismraw/camera/JsrSfBurst;Ljava/lang/Throwable;)V

    invoke-virtual/range {p2 .. p2}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 2183
    iget-object v2, v9, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    invoke-static {v2, v12}, Ljava/util/Arrays;->fill([Ljava/lang/Object;Ljava/lang/Object;)V

    .line 2184
    const/4 v2, 0x0

    iput-boolean v2, v1, Lcom/prismraw/camera/CameraEngine;->burstWriting:Z

    .line 2185
    throw v0
.end method

.method synthetic lambda$writeNdkIfReady$37$com-prismraw-camera-CameraEngine(Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;D)V
    .locals 6

    .line 1438
    const/4 v3, 0x0

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-wide v4, p3

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine;->developSingle(Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;Ljava/lang/String;D)V

    .line 1439
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;

    invoke-interface {p2, p1}, Lcom/prismraw/camera/CameraEngine$Listener;->saved(Lcom/prismraw/camera/RawStore$Saved;)V

    .line 1440
    return-void
.end method

.method lockAwb(Z)V
    .locals 2

    .line 1353
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda34;

    invoke-direct {v1, p0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda34;-><init>(Lcom/prismraw/camera/CameraEngine;Z)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method manualExposure(IIJ)V
    .locals 8

    .line 1336
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v7, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;

    move-object v1, v7

    move-object v2, p0

    move v3, p1

    move v4, p2

    move-wide v5, p3

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;-><init>(Lcom/prismraw/camera/CameraEngine;IIJ)V

    invoke-virtual {v0, v7}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method open(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;Lcom/prismraw/camera/CameraCatalog$Output;Z)V
    .locals 9

    .line 260
    iget v0, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    add-int/lit8 v3, v0, 0x1

    iput v3, p0, Lcom/prismraw/camera/CameraEngine;->requestedOpen:I

    .line 261
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v8, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda28;

    move-object v1, v8

    move-object v2, p0

    move-object v4, p3

    move v5, p4

    move-object v6, p1

    move-object v7, p2

    invoke-direct/range {v1 .. v7}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda28;-><init>(Lcom/prismraw/camera/CameraEngine;ILcom/prismraw/camera/CameraCatalog$Output;ZLcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;)V

    invoke-virtual {v0, v8}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 280
    return-void
.end method

.method setEv(I)V
    .locals 2

    .line 1337
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda71;

    invoke-direct {v1, p0, p1}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda71;-><init>(Lcom/prismraw/camera/CameraEngine;I)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method setFocus(ZF)V
    .locals 2

    .line 1338
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda69;

    invoke-direct {v1, p0, p1, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda69;-><init>(Lcom/prismraw/camera/CameraEngine;ZF)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1342
    return-void
.end method

.method setInstantWhiteBalance(ZZ)V
    .locals 2

    .line 1344
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda61;

    invoke-direct {v1, p0, p1, p2}, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda61;-><init>(Lcom/prismraw/camera/CameraEngine;ZZ)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1352
    return-void
.end method

# Package bridges preserve private direct-call dispatch in the original engine.

.method final powerClear()V
    .locals 0
    invoke-direct {p0}, Lcom/prismraw/camera/CameraEngine;->clearPending()V
    return-void
.end method

.method final deliverRaw(Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;Ljava/lang/String;D)V
    .locals 1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine;->listener:Lcom/prismraw/camera/CameraEngine$Listener;
    invoke-interface {v0, p1}, Lcom/prismraw/camera/CameraEngine$Listener;->saved(Lcom/prismraw/camera/RawStore$Saved;)V
    invoke-direct/range {p0 .. p5}, Lcom/prismraw/camera/CameraEngine;->developSingle(Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/CaptureStyles$Shot;Ljava/lang/String;D)V
    return-void
.end method

.method final powerPreview()V
    .locals 0
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->submitPreview()V
    return-void
.end method

.method final powerUpdate()V
    .locals 0
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->update()V
    return-void
.end method

.method final powerFail(Ljava/lang/String;)V
    .locals 0
    invoke-direct/range {p0 .. p1}, Lcom/prismraw/camera/CameraEngine;->failCapture(Ljava/lang/String;)V
    return-void
.end method

.method final powerStatus(Ljava/lang/String;Z)V
    .locals 0
    invoke-direct/range {p0 .. p2}, Lcom/prismraw/camera/CameraEngine;->status(Ljava/lang/String;Z)V
    return-void
.end method

.method final powerExposure(I)Lcom/prismraw/camera/AutoExposure;
    .locals 1
    invoke-direct/range {p0 .. p1}, Lcom/prismraw/camera/CameraEngine;->nanoAutoExposure(I)Lcom/prismraw/camera/AutoExposure;
    move-result-object v0
    return-object v0
.end method

.method final powerRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;
    .locals 1
    invoke-direct/range {p0 .. p1}, Lcom/prismraw/camera/CameraEngine;->createRequest(I)Landroid/hardware/camera2/CaptureRequest$Builder;
    move-result-object v0
    return-object v0
.end method

.method final powerApply(Landroid/hardware/camera2/CaptureRequest$Builder;)V
    .locals 0
    invoke-direct/range {p0 .. p1}, Lcom/prismraw/camera/CameraEngine;->apply(Landroid/hardware/camera2/CaptureRequest$Builder;)V
    return-void
.end method

.method final powerPhysical(Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/CaptureResult;
    .locals 1
    invoke-direct/range {p0 .. p1}, Lcom/prismraw/camera/CameraEngine;->physicalResult(Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/CaptureResult;
    move-result-object v0
    return-object v0
.end method

.method final powerWrite()V
    .locals 0
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->tryWrite()V
    return-void
.end method

.method final powerOrientation()I
    .locals 1
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/CameraEngine;->rawOrientation()I
    move-result v0
    return v0
.end method

.method final powerBurst(JZZID)V
    .locals 0
    invoke-direct/range {p0 .. p7}, Lcom/prismraw/camera/CameraEngine;->submitJsrSfBurst(JZZID)V
    return-void
.end method

.method final powerFailN7(Ljava/lang/String;)V
    .locals 0
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->failN7Capture(Ljava/lang/String;)V
    return-void
.end method

.method final flashFocus(Ljava/lang/Runnable;)V
    .locals 0
    invoke-direct {p0, p1}, Lcom/prismraw/camera/CameraEngine;->captureAfterFocus(Ljava/lang/Runnable;)V
    return-void
.end method
