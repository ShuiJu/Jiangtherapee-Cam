.class public final Lcom/prismraw/camera/MainActivity;
.super Landroid/app/Activity;
.source "MainActivity.java"

# interfaces
.implements Lcom/prismraw/camera/CameraEngine$Listener;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/prismraw/camera/MainActivity$N7State;,
        Lcom/prismraw/camera/MainActivity$GridViewfinder;
    }
.end annotation


# static fields
.field power:Lcom/prismraw/camera/PowerPanel;

.field private static final ACCENT:I = -0x1e929d

.field private static final BG:I = -0xeeeeef

.field private static final IMPORT_CAMERA_PROFILE:I = 0x48

.field private static final MUTED:I = -0x595c62

.field private static final N7:I = 0xa

.field private static final N7_LABEL:Ljava/lang/String; = "Nano"

.field private static final N7_PLATFORM_NOTICE_SHOWN:Ljava/lang/String; = "n7PlatformNoticeShown"

.field private static final NIGHT:I = 0x7

.field private static final NIGHT_LABEL:Ljava/lang/String; = "\u591c\u666f"

.field private static final PANEL:I = -0xdbdbdc

.field private static final SHOW_NIGHT_MODE:Z = false

.field private static final SHOW_SUPER_RAW_MODE:Z = false

.field private static final SINGLE_DNG:I = 0x0

.field private static final SINGLE_DNG_LABEL:Ljava/lang/String; = "\u5355\u5e27 DNG"

.field private static final SUPER_NIGHT:I = 0xb

.field private static final SUPER_NIGHT_LABEL:Ljava/lang/String; = "Night"

.field private static final SUPER_RAW:I = 0x9

.field private static final SUPER_RAW_LABEL:Ljava/lang/String; = "SuperRAW"

.field private static final TEXT:I = -0xc0b11


# instance fields
.field private autoButton:Landroid/widget/Button;

.field private cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

.field cameraReady:Z

.field private cameraStartRequested:Z

.field cameraUnavailableMessage:Ljava/lang/String;

.field captureMode:I

.field private controlDrawer:Landroid/widget/LinearLayout;

.field private currentFocus:F

.field private currentIso:I

.field private currentTime:J

.field private deviceDegrees:I

.field private deviceOrientation:Landroid/view/OrientationEventListener;

.field private drawerToggle:Landroid/widget/Button;

.field engine:Lcom/prismraw/camera/CameraEngine;

.field private evButton:Landroid/widget/Button;

.field private evIndex:I

.field private filmStock:I

.field finder:Landroid/widget/FrameLayout;

.field private finderStage:Landroid/widget/FrameLayout;

.field private focusButton:Landroid/widget/Button;

.field focusTapVersion:I

.field grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

.field private gridKey:Landroid/view/View;

.field private final hdrFinished:Landroid/content/BroadcastReceiver;

.field private hint:Landroid/widget/TextView;

.field private final instantExposure:Lcom/prismraw/camera/InstantExposurePreview;

.field private final instantPerf:Lcom/prismraw/camera/InstantPerformance;

.field isoButton:Landroid/widget/Button;

.field private lastPreviewAudit:J

.field lens:Lcom/prismraw/camera/CameraEngine$Lens;

.field private lensRow:Landroid/widget/LinearLayout;

.field manual:Z

.field manualFocus:Z

.field private n7AcknowledgedFallback:Lcom/prismraw/camera/N7Htp$Fallback;

.field private n7Bar:Landroid/widget/Button;

.field private n7Captured:I

.field private n7DiagnosticReport:Ljava/lang/String;

.field private n7FallbackDetails:Landroid/widget/TextView;

.field private n7FallbackDialog:Landroid/app/AlertDialog;

.field private n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

.field private n7Fill:Landroid/graphics/drawable/ClipDrawable;

.field private n7Installed:Z

.field private n7PlatformNotice:Landroid/app/AlertDialog;

.field private n7PlatformNoticePending:Z

.field private n7ProblemDialog:Landroid/app/AlertDialog;

.field private n7State:Lcom/prismraw/camera/MainActivity$N7State;

.field private nightNotice:Landroid/widget/Toast;

.field private observed:Landroid/widget/TextView;

.field parameter:Ljava/lang/String;

.field private parameterTitle:Landroid/widget/TextView;

.field private parameterTray:Landroid/widget/LinearLayout;

.field private parameterValue:Landroid/widget/TextView;

.field private preview:Landroid/view/TextureView;

.field private previewAudit:[D

.field private previewAuditCount:I

.field private previewClick:Landroid/graphics/PointF;

.field private final previewLookStats:Lcom/prismraw/camera/InstantPreview$Stats;

.field private previewSize:Landroid/util/Size;

.field private previewStyle:I

.field private rawKey:Landroid/widget/Button;

.field private rawSize:Landroid/util/Size;

.field private rawViewfinder:Landroid/widget/ImageView;

.field requestedIso:I

.field requestedTime:J

.field private resolution:Landroid/widget/TextView;

.field resumed:Z

.field selectedIndex:I

.field sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

.field private shutter:Landroid/widget/Button;

.field private singlePreviewTouch:Z

.field private singleStyle:I

.field slider:Landroid/widget/SeekBar;

.field private status:Landroid/widget/TextView;

.field private styleKey:Landroid/widget/Button;

.field private superRawQa:Z

.field private thumbnail:Landroid/widget/ImageView;

.field private thumbnailRequest:Landroid/os/CancellationSignal;

.field private final thumbnailWorker:Ljava/util/concurrent/ExecutorService;

.field private timeButton:Landroid/widget/Button;

.field private touchX:F

.field private touchY:F

.field private updating:Z

.field private wbButton:Landroid/widget/Button;

.field private whiteLocked:Z


# direct methods
.method public static synthetic $r8$lambda$3qZIVcEszg87i2tzJ6gUVxBIGSU(Lcom/prismraw/camera/MainActivity;Landroid/view/View;Landroid/view/MotionEvent;)Z
    .locals 0

    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/MainActivity;->touchPreview(Landroid/view/View;Landroid/view/MotionEvent;)Z

    move-result p0

    return p0
.end method

.method public static synthetic $r8$lambda$W8zGsWi3_CuJrF2tDWic_Arb-tM(Lcom/prismraw/camera/MainActivity;Landroid/view/View;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->shutterPressed(Landroid/view/View;)V

    return-void
.end method

.method public static synthetic $r8$lambda$c5YxKbWml-AOG9lBJ5hA-_2zTMw(Lcom/prismraw/camera/MainActivity;II)V
    .locals 0

    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/MainActivity;->chooseStyle(II)V

    return-void
.end method

.method public static synthetic $r8$lambda$vnLZXazrBxFTMmpfCvdkRrqHvK4(Lcom/prismraw/camera/MainActivity;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->showNightNotice(Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>()V
    .locals 2

    .line 25
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    .line 27
    new-instance v0, Lcom/prismraw/camera/InstantExposurePreview;

    invoke-direct {v0}, Lcom/prismraw/camera/InstantExposurePreview;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->instantExposure:Lcom/prismraw/camera/InstantExposurePreview;

    .line 28
    new-instance v0, Lcom/prismraw/camera/InstantPreview$Stats;

    invoke-direct {v0}, Lcom/prismraw/camera/InstantPreview$Stats;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->previewLookStats:Lcom/prismraw/camera/InstantPreview$Stats;

    .line 33
    sget-object v0, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

    .line 35
    const-string v0, "EV"

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;

    .line 39
    const/16 v0, 0x64

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->currentIso:I

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->requestedIso:I

    const-wide/32 v0, 0x989680

    iput-wide v0, p0, Lcom/prismraw/camera/MainActivity;->currentTime:J

    iput-wide v0, p0, Lcom/prismraw/camera/MainActivity;->requestedTime:J

    .line 48
    new-instance v0, Lcom/prismraw/camera/MainActivity$1;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/MainActivity$1;-><init>(Lcom/prismraw/camera/MainActivity;)V

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->hdrFinished:Landroid/content/BroadcastReceiver;

    .line 57
    const/4 v0, 0x0

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->singleStyle:I

    .line 58
    const/4 v1, -0x1

    iput v1, p0, Lcom/prismraw/camera/MainActivity;->previewStyle:I

    .line 61
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    iput-object v1, p0, Lcom/prismraw/camera/MainActivity;->thumbnailWorker:Ljava/util/concurrent/ExecutorService;

    .line 69
    iput v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    .line 71
    new-instance v0, Lcom/prismraw/camera/InstantPerformance;

    invoke-direct {v0}, Lcom/prismraw/camera/InstantPerformance;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->instantPerf:Lcom/prismraw/camera/InstantPerformance;

    .line 74
    const-string v0, "\u76f8\u673a\u6b63\u5728\u51c6\u5907\uff0c\u8bf7\u7a0d\u540e\u518d\u8bd5"

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraUnavailableMessage:Ljava/lang/String;

    .line 77
    sget-object v0, Lcom/prismraw/camera/MainActivity$N7State;->IDLE:Lcom/prismraw/camera/MainActivity$N7State;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    return-void
.end method

.method static synthetic access$000(Lcom/prismraw/camera/MainActivity;)V
    .locals 0

    .line 25
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshThumbnail()V

    return-void
.end method

.method static synthetic access$100(Lcom/prismraw/camera/MainActivity;)V
    .locals 0

    .line 25
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showRenderError()V

    return-void
.end method

.method static synthetic access$1000(Lcom/prismraw/camera/MainActivity;)[D
    .locals 0

    .line 25
    iget-object p0, p0, Lcom/prismraw/camera/MainActivity;->previewAudit:[D

    return-object p0
.end method

.method static synthetic access$1100(Lcom/prismraw/camera/MainActivity;)J
    .locals 2

    .line 25
    iget-wide v0, p0, Lcom/prismraw/camera/MainActivity;->lastPreviewAudit:J

    return-wide v0
.end method

.method static synthetic access$1102(Lcom/prismraw/camera/MainActivity;J)J
    .locals 0

    .line 25
    iput-wide p1, p0, Lcom/prismraw/camera/MainActivity;->lastPreviewAudit:J

    return-wide p1
.end method

.method static synthetic access$1200(Lcom/prismraw/camera/MainActivity;)I
    .locals 0

    .line 25
    iget p0, p0, Lcom/prismraw/camera/MainActivity;->previewAuditCount:I

    return p0
.end method

.method static synthetic access$1208(Lcom/prismraw/camera/MainActivity;)I
    .locals 2

    .line 25
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->previewAuditCount:I

    add-int/lit8 v1, v0, 0x1

    iput v1, p0, Lcom/prismraw/camera/MainActivity;->previewAuditCount:I

    return v0
.end method

.method static synthetic access$1300(Lcom/prismraw/camera/MainActivity;)Z
    .locals 0

    .line 25
    iget-boolean p0, p0, Lcom/prismraw/camera/MainActivity;->updating:Z

    return p0
.end method

.method static synthetic access$1400(Lcom/prismraw/camera/MainActivity;I)V
    .locals 0

    .line 25
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->changeParameter(I)V

    return-void
.end method

.method static synthetic access$1500(Lcom/prismraw/camera/MainActivity;)Landroid/view/View;
    .locals 0

    .line 25
    iget-object p0, p0, Lcom/prismraw/camera/MainActivity;->gridKey:Landroid/view/View;

    return-object p0
.end method

.method static synthetic access$1600(Lcom/prismraw/camera/MainActivity;F)I
    .locals 0

    .line 25
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result p0

    return p0
.end method

.method static synthetic access$200(Lcom/prismraw/camera/MainActivity;)I
    .locals 0

    .line 25
    iget p0, p0, Lcom/prismraw/camera/MainActivity;->deviceDegrees:I

    return p0
.end method

.method static synthetic access$202(Lcom/prismraw/camera/MainActivity;I)I
    .locals 0

    .line 25
    iput p1, p0, Lcom/prismraw/camera/MainActivity;->deviceDegrees:I

    return p1
.end method

.method static synthetic access$300(Lcom/prismraw/camera/MainActivity;)Lcom/prismraw/camera/CameraEngine;
    .locals 0

    .line 25
    iget-object p0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    return-object p0
.end method

.method static synthetic access$400(Lcom/prismraw/camera/MainActivity;)V
    .locals 0

    .line 25
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCameraIfNeeded()V

    return-void
.end method

.method static synthetic access$500(Lcom/prismraw/camera/MainActivity;)V
    .locals 0

    .line 25
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->transformPreview()V

    return-void
.end method

.method static synthetic access$602(Lcom/prismraw/camera/MainActivity;Z)Z
    .locals 0

    .line 25
    iput-boolean p1, p0, Lcom/prismraw/camera/MainActivity;->cameraStartRequested:Z

    return p1
.end method

.method static synthetic access$702(Lcom/prismraw/camera/MainActivity;Z)Z
    .locals 0

    .line 25
    iput-boolean p1, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    return p1
.end method

.method static synthetic access$800(Lcom/prismraw/camera/MainActivity;)Lcom/prismraw/camera/InstantPerformance;
    .locals 0

    .line 25
    iget-object p0, p0, Lcom/prismraw/camera/MainActivity;->instantPerf:Lcom/prismraw/camera/InstantPerformance;

    return-object p0
.end method

.method static synthetic access$900(Lcom/prismraw/camera/MainActivity;)Lcom/prismraw/camera/InstantPreview$Stats;
    .locals 0

    .line 25
    iget-object p0, p0, Lcom/prismraw/camera/MainActivity;->previewLookStats:Lcom/prismraw/camera/InstantPreview$Stats;

    return-object p0
.end method

.method private acknowledgeN7Fallback()V
    .locals 1

    .line 671
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7AcknowledgedFallback:Lcom/prismraw/camera/N7Htp$Fallback;

    .line 672
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

    .line 673
    return-void
.end method

.method private activeSingleStyle()I
    .locals 2

    .line 791
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/16 v1, 0x9

    if-eq v0, v1, :cond_1

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/4 v1, 0x7

    if-eq v0, v1, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    if-eq v0, v1, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->CAPTURING:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v0, v1, :cond_0

    goto :goto_0

    .line 794
    :cond_0
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->singleStyle:I

    return v0

    .line 792
    :cond_1
    :goto_0
    const/4 v0, 0x0

    return v0
.end method

.method private addEqual(Landroid/widget/LinearLayout;Landroid/view/View;I)V
    .locals 3

    .line 120
    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    int-to-float p3, p3

    invoke-direct {p0, p3}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result p3

    const/high16 v1, 0x3f800000    # 1.0f

    const/4 v2, 0x0

    invoke-direct {v0, v2, p3, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const/high16 p3, 0x40400000    # 3.0f

    invoke-direct {p0, p3}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v1

    invoke-direct {p0, p3}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result p3

    invoke-virtual {v0, v1, v2, p3, v2}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    invoke-virtual {p1, p2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    return-void
.end method

.method private static addProfileOutput(Ljava/util/List;Lcom/prismraw/camera/CameraEngine$Lens;Ljava/lang/String;Ljava/lang/String;)V
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Output;",
            ">;",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ")V"
        }
    .end annotation

    .line 308
    :try_start_0
    invoke-static {p3}, Lcom/prismraw/camera/CameraProfile;->parse(Ljava/lang/String;)Lcom/prismraw/camera/CameraProfile;

    move-result-object p3

    .line 309
    invoke-static {p1, p3}, Lcom/prismraw/camera/MainActivity;->profileSupported(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraProfile;)Z

    move-result p1

    if-eqz p1, :cond_2

    .line 310
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "\u955c\u5934\u914d\u7f6e \u00b7 "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v0, p3, Lcom/prismraw/camera/CameraProfile;->name:Ljava/lang/String;

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 311
    iget-object v0, p3, Lcom/prismraw/camera/CameraProfile;->dualGain:Lcom/prismraw/camera/DualGainProfile;

    if-eqz v0, :cond_0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " \u00b7 \u53cc\u589e\u76ca RAW"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 312
    :cond_0
    iget v0, p3, Lcom/prismraw/camera/CameraProfile;->sessionOpMode:I

    if-eqz v0, :cond_1

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " \u00b7 \u4f1a\u8bdd 0x"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget v0, p3, Lcom/prismraw/camera/CameraProfile;->sessionOpMode:I

    invoke-static {v0}, Ljava/lang/Integer;->toHexString(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 313
    :cond_1
    new-instance v0, Lcom/prismraw/camera/CameraCatalog$Output;

    const/4 v1, 0x0

    invoke-direct {v0, p2, p1, v1, p3}, Lcom/prismraw/camera/CameraCatalog$Output;-><init>(Ljava/lang/String;Ljava/lang/String;Lcom/prismraw/camera/VendorDcg;Lcom/prismraw/camera/CameraProfile;)V

    invoke-interface {p0, v0}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    .line 315
    :cond_2
    goto :goto_0

    :catch_0
    move-exception p0

    const-string p1, "JCam"

    const-string p2, "Saved camera profile is invalid"

    invoke-static {p1, p2, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 316
    :goto_0
    return-void
.end method

.method private static availableMode(IZZ)Z
    .locals 0

    .line 112
    if-eqz p0, :cond_0

    const/16 p1, 0xb

    if-eq p0, p1, :cond_0

    const/16 p1, 0xa

    if-eq p0, p1, :cond_0

    const/4 p0, 0x0

    goto :goto_0

    :cond_0
    const/4 p0, 0x1

    :goto_0
    return p0
.end method

.method private buildLenses()V
    .locals 14

    .line 337
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->removeAllViews()V

    .line 338
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 339
    const/4 v1, 0x0

    move v2, v1

    :goto_0
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v3}, Ljava/util/ArrayList;->size()I

    move-result v3

    if-ge v2, v3, :cond_0

    .line 340
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v3, v2}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v3}, Lcom/prismraw/camera/CameraCatalog;->lensGroup(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;

    move-result-object v3

    .line 341
    new-instance v4, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda5;

    invoke-direct {v4}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda5;-><init>()V

    invoke-interface {v0, v3, v4}, Ljava/util/Map;->computeIfAbsent(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/util/List;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-interface {v3, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 339
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 343
    :cond_0
    const-string v2, "preferences"

    invoke-virtual {p0, v2, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v2

    .line 344
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-static {v3}, Lcom/prismraw/camera/CameraCatalog;->main(Ljava/util/List;)I

    move-result v3

    .line 345
    invoke-interface {v0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-eqz v4, :cond_7

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/util/Map$Entry;

    .line 346
    invoke-interface {v4}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/util/List;

    .line 347
    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    invoke-interface {v5, v6}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_1

    move v6, v3

    goto :goto_2

    :cond_1
    invoke-interface {v5, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/Integer;

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v6

    .line 348
    :goto_2
    iget v7, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-interface {v5, v7}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_2

    iget v7, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    goto :goto_3

    .line 349
    :cond_2
    nop

    .line 348
    invoke-interface {v5}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v7

    new-instance v8, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda6;

    invoke-direct {v8, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda6;-><init>(Lcom/prismraw/camera/MainActivity;)V

    .line 349
    invoke-interface {v7, v8}, Ljava/util/stream/Stream;->filter(Ljava/util/function/Predicate;)Ljava/util/stream/Stream;

    move-result-object v7

    invoke-interface {v7}, Ljava/util/stream/Stream;->findFirst()Ljava/util/Optional;

    move-result-object v7

    invoke-interface {v5, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Ljava/lang/Integer;

    invoke-virtual {v7, v8}, Ljava/util/Optional;->orElse(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Ljava/lang/Integer;

    invoke-virtual {v7}, Ljava/lang/Integer;->intValue()I

    move-result v7

    .line 350
    :goto_3
    iget v8, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    invoke-static {v8}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v8

    invoke-interface {v5, v8}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v8

    if-nez v8, :cond_5

    .line 351
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "lensCamera.v2."

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-interface {v4}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/String;

    invoke-virtual {v8, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    const-string v8, ""

    invoke-interface {v2, v4, v8}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 352
    invoke-interface {v5}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v9

    :goto_4
    invoke-interface {v9}, Ljava/util/Iterator;->hasNext()Z

    move-result v10

    if-eqz v10, :cond_5

    invoke-interface {v9}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v10

    check-cast v10, Ljava/lang/Integer;

    invoke-virtual {v10}, Ljava/lang/Integer;->intValue()I

    move-result v10

    .line 353
    iget-object v11, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v11, v11, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v11, v10}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v11

    check-cast v11, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 354
    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v12

    if-eqz v12, :cond_3

    .line 355
    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    const-string v13, "lensCamera."

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-static {v11}, Lcom/prismraw/camera/CameraCatalog;->legacyLensGroup(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;

    move-result-object v13

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-interface {v2, v12, v8}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    goto :goto_5

    .line 356
    :cond_3
    move-object v12, v4

    .line 357
    :goto_5
    invoke-virtual {v11}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v11, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v11

    if-eqz v11, :cond_4

    .line 358
    nop

    .line 359
    move v7, v10

    goto :goto_6

    .line 361
    :cond_4
    goto :goto_4

    .line 363
    :cond_5
    :goto_6
    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v4, v4, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v4, v6}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->label()Ljava/lang/String;

    move-result-object v4

    .line 364
    new-instance v6, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda7;

    invoke-direct {v6, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda7;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-direct {p0, v4, v6}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    .line 365
    invoke-direct {p0, v6, v7}, Lcom/prismraw/camera/MainActivity;->setLensButtonCamera(Landroid/widget/Button;I)V

    .line 366
    invoke-interface {v5}, Ljava/util/List;->size()I

    move-result v7

    const/4 v8, 0x1

    if-le v7, v8, :cond_6

    .line 367
    new-instance v7, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda8;

    invoke-direct {v7, p0, v5, v4}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda8;-><init>(Lcom/prismraw/camera/MainActivity;Ljava/util/List;Ljava/lang/String;)V

    invoke-virtual {v6, v7}, Landroid/widget/Button;->setOnLongClickListener(Landroid/view/View$OnLongClickListener;)V

    .line 380
    :cond_6
    new-instance v4, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v5, 0x42880000    # 68.0f

    invoke-direct {p0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v5

    const/high16 v7, 0x42400000    # 48.0f

    invoke-direct {p0, v7}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v7

    invoke-direct {v4, v5, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 381
    const/high16 v5, 0x40000000    # 2.0f

    invoke-direct {p0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v5

    invoke-virtual {v4, v1, v1, v5, v1}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    .line 382
    iget-object v5, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v5, v6, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 383
    goto/16 :goto_1

    .line 384
    :cond_7
    return-void
.end method

.method private buildUi()V
    .locals 22

    .line 122
    move-object/from16 v0, p0

    const/4 v1, 0x1

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->window(Landroid/app/Activity;Z)V

    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v2

    const v3, -0xeeeeef

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setBackgroundColor(I)V

    const/4 v4, 0x0

    invoke-static {v0, v2, v4}, Lcom/prismraw/camera/Ui;->insets(Landroid/app/Activity;Landroid/view/View;I)V

    invoke-static {v0, v2, v1}, Lcom/prismraw/camera/SupportPanel;->content(Landroid/app/Activity;Landroid/view/View;Z)V

    .line 123
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v5

    .line 124
    const/high16 v6, 0x41400000    # 12.0f

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v7

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    invoke-virtual {v5, v7, v4, v8, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 125
    new-instance v7, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda22;

    invoke-direct {v7, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda22;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v8, "\u5355\u5e27 DNG  \u25be"

    invoke-direct {v0, v8, v7}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v7

    iput-object v7, v0, Lcom/prismraw/camera/MainActivity;->rawKey:Landroid/widget/Button;

    .line 126
    iget-object v7, v0, Lcom/prismraw/camera/MainActivity;->rawKey:Landroid/widget/Button;

    const-string v8, "raw_menu"

    invoke-virtual {v7, v8}, Landroid/widget/Button;->setTag(Ljava/lang/Object;)V

    .line 127
    iget-object v7, v0, Lcom/prismraw/camera/MainActivity;->rawKey:Landroid/widget/Button;

    const v8, -0xdbdbdc

    const/16 v9, 0x18

    invoke-static {v0, v8, v9}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v8

    invoke-virtual {v7, v8}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 128
    iget-object v7, v0, Lcom/prismraw/camera/MainActivity;->rawKey:Landroid/widget/Button;

    new-instance v8, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v9, 0x42400000    # 48.0f

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v10

    const/4 v11, -0x2

    invoke-direct {v8, v11, v10}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v5, v7, v8}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 129
    const-string v7, "JCam 11.3"

    const v8, -0x595c62

    invoke-static {v0, v7, v8}, Lcom/prismraw/camera/Ui;->overline(Landroid/content/Context;Ljava/lang/String;I)Landroid/widget/TextView;

    move-result-object v7

    .line 130
    const/16 v8, 0x11

    invoke-virtual {v7, v8}, Landroid/widget/TextView;->setGravity(I)V

    .line 131
    new-instance v10, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v12, -0x1

    const/high16 v13, 0x3f800000    # 1.0f

    invoke-direct {v10, v4, v12, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v5, v7, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 132
    new-instance v7, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda30;

    invoke-direct {v7, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda30;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v10, "grid"

    const-string v14, "\u6784\u56fe\u7ebf"

    invoke-static {v0, v10, v14, v1, v7}, Lcom/prismraw/camera/Ui;->iconButton(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;ZLandroid/view/View$OnClickListener;)Landroid/view/View;

    move-result-object v7

    iput-object v7, v0, Lcom/prismraw/camera/MainActivity;->gridKey:Landroid/view/View;

    .line 133
    iget-object v7, v0, Lcom/prismraw/camera/MainActivity;->gridKey:Landroid/view/View;

    new-instance v10, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v14

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v15

    invoke-direct {v10, v14, v15}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v5, v7, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 134
    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v10

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v14

    invoke-direct {v7, v10, v14}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 135
    const/high16 v10, 0x41000000    # 8.0f

    invoke-direct {v0, v10}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v14

    iput v14, v7, Landroid/widget/LinearLayout$LayoutParams;->leftMargin:I

    .line 136
    new-instance v14, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda31;

    invoke-direct {v14, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda31;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v15, "settings"

    const-string v3, "\u62cd\u6444\u8bbe\u7f6e"

    invoke-static {v0, v15, v3, v1, v14}, Lcom/prismraw/camera/Ui;->iconButton(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;ZLandroid/view/View$OnClickListener;)Landroid/view/View;

    move-result-object v3

    invoke-virtual {v5, v3, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 137
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v7, 0x42680000    # 58.0f

    invoke-direct {v0, v7}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v7

    invoke-direct {v3, v12, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v5, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 138
    new-instance v3, Landroid/widget/FrameLayout;

    invoke-direct {v3, v0}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    iput-object v3, v0, Lcom/prismraw/camera/MainActivity;->finderStage:Landroid/widget/FrameLayout;

    .line 139
    iget-object v3, v0, Lcom/prismraw/camera/MainActivity;->finderStage:Landroid/widget/FrameLayout;

    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v5, v12, v4, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v2, v3, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 140
    new-instance v2, Landroid/widget/FrameLayout;

    invoke-direct {v2, v0}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    iput-object v2, v0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    .line 141
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    const/high16 v3, -0x1000000

    const/16 v5, 0xe

    invoke-direct {v0, v3, v5}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroid/widget/FrameLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    invoke-virtual {v2, v1}, Landroid/widget/FrameLayout;->setClipToOutline(Z)V

    .line 142
    new-instance v2, Landroid/view/TextureView;

    invoke-direct {v2, v0}, Landroid/view/TextureView;-><init>(Landroid/content/Context;)V

    iput-object v2, v0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    iget-object v3, v0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    new-instance v5, Landroid/widget/FrameLayout$LayoutParams;

    invoke-direct {v5, v12, v12}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v3, v5}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 143
    new-instance v2, Landroid/widget/ImageView;

    invoke-direct {v2, v0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    iput-object v2, v0, Lcom/prismraw/camera/MainActivity;->rawViewfinder:Landroid/widget/ImageView;

    .line 144
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->rawViewfinder:Landroid/widget/ImageView;

    sget-object v3, Landroid/widget/ImageView$ScaleType;->CENTER_CROP:Landroid/widget/ImageView$ScaleType;

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setScaleType(Landroid/widget/ImageView$ScaleType;)V

    .line 145
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->rawViewfinder:Landroid/widget/ImageView;

    const/16 v3, 0x8

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setVisibility(I)V

    .line 146
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->rawViewfinder:Landroid/widget/ImageView;

    new-instance v7, Landroid/widget/FrameLayout$LayoutParams;

    invoke-direct {v7, v12, v12}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v5, v7}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 147
    new-instance v2, Lcom/prismraw/camera/MainActivity$GridViewfinder;

    invoke-direct {v2, v0, v0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;-><init>(Lcom/prismraw/camera/MainActivity;Landroid/content/Context;)V

    iput-object v2, v0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    new-instance v7, Landroid/widget/FrameLayout$LayoutParams;

    invoke-direct {v7, v12, v12}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v5, v7}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 148
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->finderStage:Landroid/widget/FrameLayout;

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    new-instance v7, Landroid/widget/FrameLayout$LayoutParams;

    const/16 v14, 0x31

    invoke-direct {v7, v12, v12, v14}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    invoke-virtual {v2, v5, v7}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 149
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->finderStage:Landroid/widget/FrameLayout;

    new-instance v5, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda32;

    invoke-direct {v5, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda32;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {v2, v5}, Landroid/widget/FrameLayout;->addOnLayoutChangeListener(Landroid/view/View$OnLayoutChangeListener;)V

    .line 150
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v2

    const/high16 v5, 0x41200000    # 10.0f

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v7

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v14

    invoke-virtual {v2, v7, v4, v14, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 151
    const v7, -0x52e8e7ea

    const/16 v14, 0xc

    invoke-direct {v0, v7, v14}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v7

    invoke-virtual {v2, v7}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 152
    const-string v7, "\u6b63\u5728\u8fde\u63a5\u76f8\u673a"

    const/16 v15, 0xb

    const v1, -0xc0b11

    invoke-direct {v0, v7, v15, v1}, Lcom/prismraw/camera/MainActivity;->text(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v7

    iput-object v7, v0, Lcom/prismraw/camera/MainActivity;->resolution:Landroid/widget/TextView;

    iget-object v7, v0, Lcom/prismraw/camera/MainActivity;->resolution:Landroid/widget/TextView;

    invoke-virtual {v2, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 153
    const-string v7, ""

    invoke-direct {v0, v7, v15, v1}, Lcom/prismraw/camera/MainActivity;->text(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v9

    iput-object v9, v0, Lcom/prismraw/camera/MainActivity;->observed:Landroid/widget/TextView;

    iget-object v9, v0, Lcom/prismraw/camera/MainActivity;->observed:Landroid/widget/TextView;

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v15

    invoke-virtual {v9, v15, v4, v4, v4}, Landroid/widget/TextView;->setPadding(IIII)V

    iget-object v9, v0, Lcom/prismraw/camera/MainActivity;->observed:Landroid/widget/TextView;

    invoke-virtual {v2, v9}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 154
    new-instance v9, Landroid/widget/FrameLayout$LayoutParams;

    const/high16 v15, 0x41d00000    # 26.0f

    invoke-direct {v0, v15}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v15

    const v14, 0x800033

    invoke-direct {v9, v11, v15, v14}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    .line 155
    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v14

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v15

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v5

    invoke-virtual {v9, v14, v15, v5, v4}, Landroid/widget/FrameLayout$LayoutParams;->setMargins(IIII)V

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    invoke-virtual {v5, v2, v9}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 156
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    new-instance v5, Lcom/prismraw/camera/MainActivity$3;

    invoke-direct {v5, v0}, Lcom/prismraw/camera/MainActivity$3;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {v2, v5}, Landroid/view/TextureView;->setSurfaceTextureListener(Landroid/view/TextureView$SurfaceTextureListener;)V

    .line 157
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    new-instance v5, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda33;

    invoke-direct {v5, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda33;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {v2, v5}, Landroid/view/TextureView;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 158
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    new-instance v5, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda34;

    invoke-direct {v5, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda34;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {v2, v5}, Landroid/view/TextureView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 163
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    const-string v5, "\u53d6\u666f\uff0c\u8f7b\u70b9\u5bf9\u7126\u3002\u4e0a\u4e0b\u6ed1\u52a8\u63a7\u5236\u680f\uff0c\u5de6\u53f3\u6ed1\u52a8\u5207\u6362\u955c\u5934\u3002"

    invoke-virtual {v2, v5}, Landroid/view/TextureView;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 164
    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v2

    .line 165
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->finderStage:Landroid/widget/FrameLayout;

    new-instance v9, Landroid/widget/FrameLayout$LayoutParams;

    const/16 v14, 0x50

    invoke-direct {v9, v12, v11, v14}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    invoke-virtual {v5, v2, v9}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 166
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v5

    invoke-virtual {v5, v8}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    const/high16 v14, 0x40800000    # 4.0f

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v15

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    invoke-virtual {v5, v9, v15, v8, v6}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 167
    new-instance v6, Landroid/widget/HorizontalScrollView;

    invoke-direct {v6, v0}, Landroid/widget/HorizontalScrollView;-><init>(Landroid/content/Context;)V

    .line 168
    invoke-virtual {v6, v4}, Landroid/widget/HorizontalScrollView;->setHorizontalScrollBarEnabled(Z)V

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v8

    iput-object v8, v0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    iget-object v8, v0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    const v9, -0x4adfdee1

    const/16 v15, 0x1a

    invoke-direct {v0, v9, v15}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v9

    invoke-virtual {v8, v9}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 169
    iget-object v8, v0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v6, v8}, Landroid/widget/HorizontalScrollView;->addView(Landroid/view/View;)V

    invoke-virtual {v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v8, 0x42600000    # 56.0f

    invoke-direct {v0, v8}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    invoke-direct {v6, v12, v9}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 170
    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v5

    iput-object v5, v0, Lcom/prismraw/camera/MainActivity;->controlDrawer:Landroid/widget/LinearLayout;

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->controlDrawer:Landroid/widget/LinearLayout;

    invoke-direct {v0, v10}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    invoke-direct {v0, v10}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v15

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    invoke-virtual {v5, v6, v9, v15, v8}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 171
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->controlDrawer:Landroid/widget/LinearLayout;

    invoke-virtual {v5, v3}, Landroid/widget/LinearLayout;->setVisibility(I)V

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->controlDrawer:Landroid/widget/LinearLayout;

    const v6, -0x3fe1e0e4

    const/16 v8, 0x10

    invoke-direct {v0, v6, v8}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v6

    invoke-virtual {v5, v6}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 172
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v5, v12, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 173
    invoke-direct {v0, v10}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    invoke-direct {v0, v10}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    invoke-virtual {v5, v6, v4, v8, v9}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->controlDrawer:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v6, v4, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;ILandroid/view/ViewGroup$LayoutParams;)V

    .line 174
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v5

    .line 175
    const-string v6, "\u62cd\u6444\u53c2\u6570"

    const/16 v8, 0xf

    invoke-direct {v0, v6, v8, v1}, Lcom/prismraw/camera/MainActivity;->text(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v6

    new-instance v8, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v8, v4, v11, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v5, v6, v8}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 176
    new-instance v6, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda35;

    invoke-direct {v6, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda35;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v8, "\u81ea\u52a8"

    invoke-direct {v0, v8, v6}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->autoButton:Landroid/widget/Button;

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->autoButton:Landroid/widget/Button;

    invoke-virtual {v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 177
    new-instance v6, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda36;

    invoke-direct {v6, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda36;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v8, "\u6536\u8d77"

    invoke-direct {v0, v8, v6}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->drawerToggle:Landroid/widget/Button;

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->drawerToggle:Landroid/widget/Button;

    invoke-virtual {v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 178
    const/high16 v6, 0x41400000    # 12.0f

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    invoke-virtual {v5, v6, v4, v4, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->controlDrawer:Landroid/widget/LinearLayout;

    invoke-virtual {v6, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 179
    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v5

    iput-object v5, v0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    invoke-virtual {v5, v3}, Landroid/widget/LinearLayout;->setVisibility(I)V

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    const/high16 v6, 0x41b00000    # 22.0f

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    invoke-direct {v0, v10}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    const/high16 v9, 0x41b00000    # 22.0f

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    invoke-virtual {v5, v6, v8, v9, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v5

    const-string v6, "\u66dd\u5149\u8865\u507f"

    const v8, -0x595c62

    const/16 v9, 0xc

    invoke-direct {v0, v6, v9, v8}, Lcom/prismraw/camera/MainActivity;->text(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->parameterTitle:Landroid/widget/TextView;

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->parameterTitle:Landroid/widget/TextView;

    new-instance v8, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v9, 0x41e00000    # 28.0f

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    invoke-direct {v8, v4, v9, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v5, v6, v8}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const-string v6, "0.0 EV"

    const/16 v8, 0x12

    const v9, -0x1e929d

    invoke-direct {v0, v6, v8, v9}, Lcom/prismraw/camera/MainActivity;->text(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    invoke-virtual {v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    invoke-virtual {v6, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    new-instance v5, Landroid/widget/SeekBar;

    invoke-direct {v5, v0}, Landroid/widget/SeekBar;-><init>(Landroid/content/Context;)V

    iput-object v5, v0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    const/16 v6, 0x3e8

    invoke-virtual {v5, v6}, Landroid/widget/SeekBar;->setMax(I)V

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    invoke-static {v9}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object v6

    invoke-virtual {v5, v6}, Landroid/widget/SeekBar;->setProgressTintList(Landroid/content/res/ColorStateList;)V

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    invoke-static {v9}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object v6

    invoke-virtual {v5, v6}, Landroid/widget/SeekBar;->setThumbTintList(Landroid/content/res/ColorStateList;)V

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    new-instance v8, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v9, 0x42400000    # 48.0f

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    invoke-direct {v8, v12, v9}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v5, v6, v8}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->controlDrawer:Landroid/widget/LinearLayout;

    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    invoke-virtual {v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 180
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    new-instance v6, Lcom/prismraw/camera/MainActivity$4;

    invoke-direct {v6, v0}, Lcom/prismraw/camera/MainActivity$4;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {v5, v6}, Landroid/widget/SeekBar;->setOnSeekBarChangeListener(Landroid/widget/SeekBar$OnSeekBarChangeListener;)V

    .line 181
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v5

    invoke-direct {v0, v10}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    invoke-direct {v0, v10}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    invoke-virtual {v5, v6, v4, v8, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 182
    new-instance v6, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda37;

    invoke-direct {v6, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda37;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v8, "EV"

    invoke-direct {v0, v8, v6}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->evButton:Landroid/widget/Button;

    new-instance v6, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda38;

    invoke-direct {v6, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda38;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v8, "ISO"

    invoke-direct {v0, v8, v6}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->isoButton:Landroid/widget/Button;

    .line 183
    new-instance v6, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda23;

    invoke-direct {v6, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda23;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v8, "\u5feb\u95e8"

    invoke-direct {v0, v8, v6}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->timeButton:Landroid/widget/Button;

    new-instance v6, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda24;

    invoke-direct {v6, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda24;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v8, "\u5bf9\u7126"

    invoke-direct {v0, v8, v6}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    .line 184
    new-instance v6, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda25;

    invoke-direct {v6, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda25;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v8, "AWB"

    invoke-direct {v0, v8, v6}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    iput-object v6, v0, Lcom/prismraw/camera/MainActivity;->wbButton:Landroid/widget/Button;

    .line 185
    iget-object v6, v0, Lcom/prismraw/camera/MainActivity;->wbButton:Landroid/widget/Button;

    iget-object v8, v0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    iget-object v9, v0, Lcom/prismraw/camera/MainActivity;->timeButton:Landroid/widget/Button;

    iget-object v10, v0, Lcom/prismraw/camera/MainActivity;->isoButton:Landroid/widget/Button;

    iget-object v15, v0, Lcom/prismraw/camera/MainActivity;->evButton:Landroid/widget/Button;

    filled-new-array {v6, v8, v9, v10, v15}, [Landroid/widget/Button;

    move-result-object v6

    move v8, v4

    :goto_0
    const/4 v9, 0x5

    if-ge v8, v9, :cond_0

    aget-object v9, v6, v8

    .line 186
    const v10, -0x43dad9dd

    const/16 v15, 0x18

    invoke-static {v0, v10, v15}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v10

    invoke-virtual {v9, v10}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 187
    const/4 v10, 0x1

    invoke-virtual {v9, v10}, Landroid/widget/Button;->setSingleLine(Z)V

    invoke-virtual {v9, v4, v4, v4, v4}, Landroid/widget/Button;->setPadding(IIII)V

    const/16 v10, 0x30

    invoke-direct {v0, v5, v9, v10}, Lcom/prismraw/camera/MainActivity;->addEqual(Landroid/widget/LinearLayout;Landroid/view/View;I)V

    .line 185
    add-int/lit8 v8, v8, 0x1

    goto :goto_0

    .line 189
    :cond_0
    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v8, 0x42580000    # 54.0f

    invoke-direct {v0, v8}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    invoke-direct {v6, v12, v8}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 190
    new-instance v5, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda26;

    invoke-direct {v5, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda26;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v6, "Nano"

    invoke-direct {v0, v6, v5}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v5

    iput-object v5, v0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    .line 191
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    const/4 v6, 0x2

    invoke-virtual {v5, v6}, Landroid/widget/Button;->setMaxLines(I)V

    .line 192
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    invoke-virtual {v5, v3}, Landroid/widget/Button;->setVisibility(I)V

    .line 193
    new-instance v5, Landroid/graphics/drawable/ClipDrawable;

    const v8, -0xcc98ae

    invoke-direct {v0, v8, v3}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v8

    const v9, 0x800003

    const/4 v10, 0x1

    invoke-direct {v5, v8, v9, v10}, Landroid/graphics/drawable/ClipDrawable;-><init>(Landroid/graphics/drawable/Drawable;II)V

    iput-object v5, v0, Lcom/prismraw/camera/MainActivity;->n7Fill:Landroid/graphics/drawable/ClipDrawable;

    .line 194
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    new-instance v8, Landroid/graphics/drawable/LayerDrawable;

    new-array v9, v6, [Landroid/graphics/drawable/Drawable;

    const v15, -0x16d5d3d8

    invoke-direct {v0, v15, v3}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v3

    aput-object v3, v9, v4

    iget-object v3, v0, Lcom/prismraw/camera/MainActivity;->n7Fill:Landroid/graphics/drawable/ClipDrawable;

    aput-object v3, v9, v10

    invoke-direct {v8, v9}, Landroid/graphics/drawable/LayerDrawable;-><init>([Landroid/graphics/drawable/Drawable;)V

    invoke-virtual {v5, v8}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 195
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v5, 0x42200000    # 40.0f

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v5

    invoke-direct {v3, v12, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 196
    const/high16 v5, 0x41600000    # 14.0f

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v10

    invoke-virtual {v3, v8, v4, v9, v10}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    .line 197
    iget-object v8, v0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    invoke-virtual {v2, v8, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 198
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v3

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    const/high16 v9, 0x40a00000    # 5.0f

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v10

    invoke-direct {v0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v5

    const/high16 v14, 0x40400000    # 3.0f

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v14

    invoke-virtual {v3, v8, v10, v5, v14}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 199
    const v5, 0x78171816

    invoke-virtual {v3, v5}, Landroid/widget/LinearLayout;->setBackgroundColor(I)V

    .line 200
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v5

    const v8, 0x800013

    invoke-virtual {v5, v8}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 201
    new-instance v8, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda27;

    invoke-direct {v8, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda27;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v10, "library"

    const-string v14, "\u7167\u7247"

    const/4 v15, 0x1

    invoke-static {v0, v10, v14, v15, v8}, Lcom/prismraw/camera/Ui;->iconButton(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;ZLandroid/view/View$OnClickListener;)Landroid/view/View;

    move-result-object v8

    check-cast v8, Landroid/widget/FrameLayout;

    .line 202
    new-instance v10, Landroid/widget/ImageView;

    invoke-direct {v10, v0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    iput-object v10, v0, Lcom/prismraw/camera/MainActivity;->thumbnail:Landroid/widget/ImageView;

    iget-object v10, v0, Lcom/prismraw/camera/MainActivity;->thumbnail:Landroid/widget/ImageView;

    sget-object v14, Landroid/widget/ImageView$ScaleType;->CENTER_CROP:Landroid/widget/ImageView$ScaleType;

    invoke-virtual {v10, v14}, Landroid/widget/ImageView;->setScaleType(Landroid/widget/ImageView$ScaleType;)V

    .line 203
    iget-object v10, v0, Lcom/prismraw/camera/MainActivity;->thumbnail:Landroid/widget/ImageView;

    const/16 v14, 0xc

    invoke-direct {v0, v4, v14}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v14

    invoke-virtual {v10, v14}, Landroid/widget/ImageView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    iget-object v10, v0, Lcom/prismraw/camera/MainActivity;->thumbnail:Landroid/widget/ImageView;

    const/4 v14, 0x1

    invoke-virtual {v10, v14}, Landroid/widget/ImageView;->setClipToOutline(Z)V

    .line 204
    iget-object v10, v0, Lcom/prismraw/camera/MainActivity;->thumbnail:Landroid/widget/ImageView;

    invoke-virtual {v10, v6}, Landroid/widget/ImageView;->setImportantForAccessibility(I)V

    .line 205
    iget-object v10, v0, Lcom/prismraw/camera/MainActivity;->thumbnail:Landroid/widget/ImageView;

    new-instance v14, Landroid/widget/FrameLayout$LayoutParams;

    invoke-direct {v14, v12, v12}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v8, v10, v14}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 206
    const-string v10, "nav_library"

    invoke-virtual {v8, v10}, Landroid/widget/FrameLayout;->setTag(Ljava/lang/Object;)V

    new-instance v10, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v14, 0x42600000    # 56.0f

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v15

    invoke-direct {v0, v14}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v14

    invoke-direct {v10, v15, v14}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v5, v8, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 207
    new-instance v8, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v8, v4, v11, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v3, v5, v8}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 208
    new-instance v5, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda28;

    invoke-direct {v5, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda28;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-direct {v0, v7, v5}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v5

    iput-object v5, v0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    .line 209
    new-instance v5, Landroid/graphics/drawable/GradientDrawable;

    sget-object v8, Landroid/graphics/drawable/GradientDrawable$Orientation;->TL_BR:Landroid/graphics/drawable/GradientDrawable$Orientation;

    const v10, -0x454956

    const v14, -0x1f2636

    const v15, -0xc111f

    filled-new-array {v15, v10, v14}, [I

    move-result-object v10

    invoke-direct {v5, v8, v10}, Landroid/graphics/drawable/GradientDrawable;-><init>(Landroid/graphics/drawable/GradientDrawable$Orientation;[I)V

    .line 210
    const/4 v8, 0x1

    invoke-virtual {v5, v8}, Landroid/graphics/drawable/GradientDrawable;->setShape(I)V

    .line 211
    new-instance v10, Landroid/graphics/drawable/LayerDrawable;

    new-array v14, v6, [Landroid/graphics/drawable/Drawable;

    .line 212
    const v15, -0x797b83

    const/16 v12, 0x64

    const v1, -0xeeeeef

    invoke-static {v0, v1, v15, v12}, Lcom/prismraw/camera/Ui;->border(Landroid/content/Context;III)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v1

    aput-object v1, v14, v4

    aput-object v5, v14, v8

    invoke-direct {v10, v14}, Landroid/graphics/drawable/LayerDrawable;-><init>([Landroid/graphics/drawable/Drawable;)V

    .line 213
    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v18

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v19

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v20

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v21

    const/16 v17, 0x1

    move-object/from16 v16, v10

    invoke-virtual/range {v16 .. v21}, Landroid/graphics/drawable/LayerDrawable;->setLayerInset(IIIII)V

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    invoke-virtual {v1, v10}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 214
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    const-string v5, "\u62cd\u6444\u5e76\u4fdd\u5b58\u539f\u59cb DNG"

    invoke-virtual {v1, v5}, Landroid/widget/Button;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 215
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v8, 0x42940000    # 74.0f

    invoke-direct {v0, v8}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v8

    const/high16 v9, 0x42940000    # 74.0f

    invoke-direct {v0, v9}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v9

    invoke-direct {v5, v8, v9}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v3, v1, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 216
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v1

    .line 217
    const v5, 0x800015

    invoke-virtual {v1, v5}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 218
    new-instance v5, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda29;

    invoke-direct {v5, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda29;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-direct {v0, v7, v5}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v5

    iput-object v5, v0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    .line 219
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    const-string v7, "capture_stock"

    invoke-virtual {v5, v7}, Landroid/widget/Button;->setTag(Ljava/lang/Object;)V

    .line 220
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    const/16 v7, 0x11

    invoke-virtual {v5, v7}, Landroid/widget/Button;->setGravity(I)V

    .line 221
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    const v7, -0x43dad9dd

    const/16 v8, 0xe

    invoke-static {v0, v7, v8}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v7

    invoke-virtual {v5, v7}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 222
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    invoke-virtual {v5, v4}, Landroid/widget/Button;->setSingleLine(Z)V

    .line 223
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    invoke-virtual {v5, v6}, Landroid/widget/Button;->setMaxLines(I)V

    .line 224
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    sget-object v6, Landroid/text/TextUtils$TruncateAt;->END:Landroid/text/TextUtils$TruncateAt;

    invoke-virtual {v5, v6}, Landroid/widget/Button;->setEllipsize(Landroid/text/TextUtils$TruncateAt;)V

    .line 225
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v7, 0x42580000    # 54.0f

    invoke-direct {v0, v7}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v7

    invoke-direct {v6, v11, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v1, v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 226
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v5, v4, v11, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v3, v1, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 227
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->updateStyleKey()V

    .line 228
    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 229
    const-string v1, "\u7b49\u5f85\u76f8\u673a\u6743\u9650"

    const/16 v3, 0xb

    const v4, -0xc0b11

    invoke-direct {v0, v1, v3, v4}, Lcom/prismraw/camera/MainActivity;->text(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    iput-object v1, v0, Lcom/prismraw/camera/MainActivity;->status:Landroid/widget/TextView;

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->status:Landroid/widget/TextView;

    const/16 v3, 0x11

    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setGravity(I)V

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->status:Landroid/widget/TextView;

    const v3, 0x78171816

    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setBackgroundColor(I)V

    .line 230
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->status:Landroid/widget/TextView;

    const/4 v3, 0x1

    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setAccessibilityLiveRegion(I)V

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->status:Landroid/widget/TextView;

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v4, 0x41d00000    # 26.0f

    invoke-direct {v0, v4}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v0

    const/4 v4, -0x1

    invoke-direct {v3, v4, v0}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 231
    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/PowerPanel;->install(Lcom/prismraw/camera/MainActivity;)V

    return-void
.end method

.method private button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;
    .locals 2

    .line 118
    const/4 v0, 0x1

    const/4 v1, 0x0

    invoke-static {p0, p1, v1, v0, p2}, Lcom/prismraw/camera/Ui;->button(Landroid/content/Context;Ljava/lang/String;ZZLandroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object p1

    const/high16 p2, 0x41500000    # 13.0f

    invoke-virtual {p1, p2}, Landroid/widget/Button;->setTextSize(F)V

    const/high16 p2, 0x41000000    # 8.0f

    invoke-direct {p0, p2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v0

    invoke-direct {p0, p2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result p2

    invoke-virtual {p1, v0, v1, p2, v1}, Landroid/widget/Button;->setPadding(IIII)V

    return-object p1
.end method

.method private static captureModeLabel(I)Ljava/lang/String;
    .locals 1

    .line 1042
    const/16 v0, 0xa

    if-ne p0, v0, :cond_0

    const-string p0, "Nano"

    return-object p0

    .line 1043
    :cond_0
    const/16 v0, 0xb

    if-ne p0, v0, :cond_1

    const-string p0, "Night"

    return-object p0

    .line 1044
    :cond_1
    const/4 v0, 0x7

    if-ne p0, v0, :cond_2

    const-string p0, "\u591c\u666f"

    return-object p0

    .line 1045
    :cond_2
    const/16 v0, 0x9

    if-ne p0, v0, :cond_3

    const-string p0, "SuperRAW"

    goto :goto_0

    :cond_3
    const-string p0, "\u5355\u5e27 DNG"

    :goto_0
    return-object p0
.end method

.method private changeParameter(I)V
    .locals 10
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->isoLocked(Lcom/prismraw/camera/MainActivity;)Z
    move-result v0
    if-eqz v0, :parameter_allowed
    return-void
    :parameter_allowed


    .line 550
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v0, :cond_7

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz v0, :cond_7

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-nez v0, :cond_0

    goto/16 :goto_4

    .line 551
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;

    const-string v1, "EV"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_COMPENSATION_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Range;

    if-nez v0, :cond_1

    const/4 v0, 0x0

    goto :goto_0

    :cond_1
    invoke-virtual {v0}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    :goto_0
    add-int/2addr p1, v0

    iput p1, p0, Lcom/prismraw/camera/MainActivity;->evIndex:I

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->evIndex:I

    invoke-virtual {p1, v0}, Lcom/prismraw/camera/CameraEngine;->setEv(I)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->evIndex:I

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->evLabel(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    goto/16 :goto_3

    .line 552
    :cond_2
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;

    const-string v1, "FOCUS"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const/4 v1, 0x1

    if-eqz v0, :cond_4

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->clearFocusMark()V

    iput-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->manualFocus:Z
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->manual(Lcom/prismraw/camera/MainActivity;)V


    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->maxDiopters()F

    move-result v0

    int-to-float p1, p1

    mul-float/2addr v0, p1

    const/high16 p1, 0x447a0000    # 1000.0f

    div-float/2addr v0, p1

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {p1, v1, v0}, Lcom/prismraw/camera/CameraEngine;->setFocus(ZF)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    const-string v1, "MF"

    invoke-virtual {p1, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    float-to-double v1, v0

    const-wide v3, 0x3f847ae147ae147bL    # 0.01

    cmpg-double v1, v1, v3

    if-gez v1, :cond_3

    const-string v0, "\u221e"

    goto :goto_1

    :cond_3
    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {v0}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v0

    filled-new-array {v0}, [Ljava/lang/Object;

    move-result-object v0

    const-string v2, "%.2f D"

    invoke-static {v1, v2, v0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    :goto_1
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    goto/16 :goto_3

    .line 553
    :cond_4
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    if-nez v0, :cond_5

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->currentIso:I

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->requestedIso:I

    iget-wide v2, p0, Lcom/prismraw/camera/MainActivity;->currentTime:J

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {p0, v0}, Lcom/prismraw/camera/FlashPanel;->manualLimit(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/CameraEngine$Lens;)J

    move-result-wide v4

    invoke-static {v2, v3, v4, v5}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v2

    iput-wide v2, p0, Lcom/prismraw/camera/MainActivity;->requestedTime:J

    :cond_5
    iput-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->autoButton:Landroid/widget/Button;

    const-string v2, "\u6062\u590d\u81ea\u52a8"

    invoke-virtual {v0, v2}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 554
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;

    const-string v2, "ISO"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_6

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_SENSITIVITY_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Range;

    invoke-virtual {v0}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v2

    check-cast v2, Ljava/lang/Integer;

    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v2

    int-to-double v5, v2

    invoke-virtual {v0}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    int-to-double v7, v0

    move-object v3, p0

    move v4, p1

    invoke-direct/range {v3 .. v8}, Lcom/prismraw/camera/MainActivity;->fromLog(IDD)D

    move-result-wide v2

    invoke-static {v2, v3}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    long-to-int p1, v2

    iput p1, p0, Lcom/prismraw/camera/MainActivity;->requestedIso:I

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "ISO "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->requestedIso:I

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    goto :goto_2

    .line 555
    :cond_6
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_EXPOSURE_TIME_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Range;

    invoke-virtual {v0}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v2

    long-to-double v6, v2

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {p0, v0}, Lcom/prismraw/camera/FlashPanel;->manualLimit(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/CameraEngine$Lens;)J

    move-result-wide v2

    long-to-double v8, v2

    move-object v4, p0

    move v5, p1

    invoke-direct/range {v4 .. v9}, Lcom/prismraw/camera/MainActivity;->fromLog(IDD)D

    move-result-wide v2

    invoke-static {v2, v3}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    iput-wide v2, p0, Lcom/prismraw/camera/MainActivity;->requestedTime:J

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    iget-wide v2, p0, Lcom/prismraw/camera/MainActivity;->requestedTime:J

    invoke-direct {p0, v2, v3}, Lcom/prismraw/camera/MainActivity;->timeLabel(J)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 556
    :goto_2
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->requestedIso:I

    iget-wide v2, p0, Lcom/prismraw/camera/MainActivity;->requestedTime:J

    invoke-virtual {p1, v1, v0, v2, v3}, Lcom/prismraw/camera/CameraEngine;->manualExposure(ZIJ)V
    invoke-static {p0}, Lcom/prismraw/camera/FlashPanel;->settingsChanged(Lcom/prismraw/camera/MainActivity;)V

    .line 558
    :goto_3
    return-void

    .line 550
    :cond_7
    :goto_4
    return-void
.end method

.method private chooseMode(I)V
    .locals 5

    .line 977
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v0

    if-eqz v0, :cond_2

    .line 978
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7CameraProblem()Ljava/lang/String;

    move-result-object v0

    .line 979
    invoke-static {p0, p1, v0}, Lcom/prismraw/camera/PowerPanel;->modeProblem(Lcom/prismraw/camera/MainActivity;ILjava/lang/String;)Ljava/lang/String;
    move-result-object v0

    :cond_1
    if-eqz v0, :cond_2

    .line 982
    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/MainActivity;->showN7Problem(ILjava/lang/String;)V

    .line 983
    return-void

    .line 986
    :cond_2
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->CAPTURING:Lcom/prismraw/camera/MainActivity$N7State;

    const/4 v2, 0x7

    if-ne v0, v1, :cond_4

    .line 987
    if-ne p1, v2, :cond_3

    const-string p1, "JSR \u6b63\u5728\u8fde\u62cd\uff0c\u7ed3\u675f\u540e\u53ef\u5207\u6362\u591c\u666f"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->showNightNotice(Ljava/lang/String;)V

    .line 988
    :cond_3
    return-void

    .line 990
    :cond_4
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->superRawQa:Z

    const/4 v1, 0x1

    invoke-static {p1, v0, v1}, Lcom/prismraw/camera/MainActivity;->availableMode(IZZ)Z

    move-result v0

    if-nez v0, :cond_5

    return-void

    .line 991
    :cond_5
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    .line 992
    if-ne p1, v2, :cond_8

    .line 993
    invoke-static {p0}, Lcom/prismraw/camera/VivoNight;->available(Landroid/content/Context;)Z

    move-result v0

    if-nez v0, :cond_6

    .line 994
    const-string p1, "\u6b64\u5b89\u88c5\u5305\u7f3a\u5c11\u591c\u666f\u7ec4\u4ef6"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->showNightNotice(Ljava/lang/String;)V

    .line 995
    return-void

    .line 997
    :cond_6
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->nightCameraReady()Z

    move-result v0

    if-nez v0, :cond_7

    return-void

    .line 998
    :cond_7
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->nightLensIndex()I

    move-result v0

    .line 999
    if-gez v0, :cond_8

    .line 1000
    const-string p1, "\u6b64\u8bbe\u5907\u5f53\u524d\u6ca1\u6709\u53ef\u7528\u4e8e\u591c\u666f\u7684\u540e\u7f6e RAW \u955c\u5934"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->showNightNotice(Ljava/lang/String;)V

    .line 1001
    return-void

    .line 1004
    :cond_8
    iget v2, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/4 v4, 0x0

    invoke-static {v2}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v3

    if-nez v3, :cond_9

    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v3

    if-eqz v3, :cond_9

    move v2, v1

    goto :goto_1

    :cond_9
    move v2, v4

    .line 1005
    :goto_1
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v3

    if-eqz v3, :cond_b

    iget-boolean v3, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNoticePending:Z

    if-nez v3, :cond_a

    if-eqz v2, :cond_b

    :cond_a
    move v2, v1

    goto :goto_2

    :cond_b
    move v2, v4

    :goto_2
    iput-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNoticePending:Z

    .line 1006
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesBurstOutput(I)Z

    move-result v3

    invoke-static {p0, p1}, Lcom/prismraw/camera/PowerPanel;->reopen(Lcom/prismraw/camera/MainActivity;I)Z
    move-result v2
    if-nez v2, :reopen_output
    iget v2, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I
    invoke-static {v2}, Lcom/prismraw/camera/MainActivity;->usesBurstOutput(I)Z
    move-result v2

    if-eq v2, v3, :cond_c
    :reopen_output


    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz v2, :cond_c

    move v2, v1

    goto :goto_3

    :cond_c
    move v2, v4

    .line 1007
    :goto_3
    if-nez v2, :cond_e

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    if-eq v0, v2, :cond_d

    goto :goto_4

    :cond_d
    move v1, v4

    .line 1008
    :cond_e
    :goto_4
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v3, Lcom/prismraw/camera/MainActivity$N7State;->PROCESSING:Lcom/prismraw/camera/MainActivity$N7State;

    if-eq v2, v3, :cond_10

    .line 1009
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v2

    if-eqz v2, :cond_f

    sget-object v2, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    goto :goto_5

    :cond_f
    sget-object v2, Lcom/prismraw/camera/MainActivity$N7State;->IDLE:Lcom/prismraw/camera/MainActivity$N7State;

    :goto_5
    iput-object v2, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    .line 1010
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v2

    if-eqz v2, :cond_10

    if-nez v1, :cond_10

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->prewarmN7()V

    .line 1012
    :cond_10
    iput v0, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    .line 1013
    if-eqz v1, :cond_11

    .line 1014
    iput-boolean v4, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    .line 1015
    const-string v0, "\u6b63\u5728\u5207\u6362\u76f8\u673a\uff0c\u8bf7\u7a0d\u540e\u518d\u8bd5"

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraUnavailableMessage:Ljava/lang/String;

    .line 1017
    :cond_11
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->instantPerf:Lcom/prismraw/camera/InstantPerformance;

    invoke-virtual {v0, p1}, Lcom/prismraw/camera/InstantPerformance;->reset(I)V

    .line 1018
    iput p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    .line 1019
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->updateMode()V

    .line 1020
    if-eqz v1, :cond_12

    iget-boolean p1, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz p1, :cond_12

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz p1, :cond_12

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCamera()V

    .line 1021
    :cond_12
    iget-boolean p1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNoticePending:Z

    if-eqz p1, :cond_13

    if-nez v1, :cond_13

    .line 1022
    iput-boolean v4, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNoticePending:Z

    .line 1023
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showN7PlatformNotice()V

    .line 1025
    :cond_13
    return-void
.end method

.method private chooseStyle(II)V
    .locals 2

    .line 798
    iput p1, p0, Lcom/prismraw/camera/MainActivity;->singleStyle:I

    .line 799
    iput p2, p0, Lcom/prismraw/camera/MainActivity;->filmStock:I

    .line 800
    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "singleStyle"

    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string v0, "captureStock"

    invoke-interface {p1, v0, p2}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 801
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->updateStyleKey()V

    .line 802
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->syncStylePreview()V

    .line 803
    return-void
.end method

.method private clearFocusMark()V
    .locals 1

    .line 520
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->focusTapVersion:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->focusTapVersion:I

    .line 521
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    invoke-virtual {v0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->clearFocusMark()V

    .line 522
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->clear(Lcom/prismraw/camera/MainActivity;)V

    return-void
.end method

.method private cycleLens(I)V
    .locals 3

    .line 1058
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v0

    .line 1059
    iget-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v1, :cond_3

    const/4 v1, 0x2

    if-ge v0, v1, :cond_0

    goto :goto_1

    .line 1060
    :cond_0
    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_2

    .line 1061
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v1}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v2

    invoke-virtual {v2}, Landroid/view/View;->isSelected()Z

    move-result v2

    if-eqz v2, :cond_1

    .line 1062
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    add-int/2addr v1, p1

    invoke-static {v1, v0}, Ljava/lang/Math;->floorMod(II)I

    move-result p1

    invoke-virtual {v2, p1}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object p1

    invoke-virtual {p1}, Landroid/view/View;->getTag()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->selectLens(I)V

    .line 1063
    return-void

    .line 1060
    :cond_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 1066
    :cond_2
    return-void

    .line 1059
    :cond_3
    :goto_1
    return-void
.end method

.method private dp(F)I
    .locals 1

    .line 89
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    iget v0, v0, Landroid/util/DisplayMetrics;->density:F

    mul-float/2addr p1, v0

    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p1

    return p1
.end method

.method private evLabel(I)Ljava/lang/String;
    .locals 6

    .line 549
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_COMPENSATION_STEP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Rational;

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    int-to-double v2, p1

    if-nez v0, :cond_0

    const-wide/16 v4, 0x0

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Landroid/util/Rational;->doubleValue()D

    move-result-wide v4

    :goto_0
    mul-double/2addr v2, v4

    invoke-static {v2, v3}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p1

    filled-new-array {p1}, [Ljava/lang/Object;

    move-result-object p1

    const-string v0, "%+.1f EV"

    invoke-static {v1, v0, p1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private focusPreview(FF)V
    .locals 16

    .line 494
    move-object/from16 v0, p0

    move/from16 v7, p1

    move/from16 v8, p2

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    iget-object v1, v1, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    .line 495
    iget-boolean v2, v0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v2, :cond_4

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz v2, :cond_4

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->rawSize:Landroid/util/Size;

    if-eqz v2, :cond_4

    invoke-virtual {v1, v7, v8}, Landroid/graphics/RectF;->contains(FF)Z

    move-result v2

    if-nez v2, :cond_0

    goto/16 :goto_2

    .line 496
    :cond_0
    iget v2, v1, Landroid/graphics/RectF;->left:F

    sub-float v2, v7, v2

    invoke-virtual {v1}, Landroid/graphics/RectF;->width()F

    move-result v3

    div-float/2addr v2, v3

    iget v3, v1, Landroid/graphics/RectF;->top:F

    sub-float v3, v8, v3

    invoke-virtual {v1}, Landroid/graphics/RectF;->height()F

    move-result v1

    div-float/2addr v3, v1

    .line 497
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v4, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_ORIENTATION:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v4}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    .line 499
    iget-object v4, v0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-boolean v4, v4, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    const/high16 v5, 0x3f800000    # 1.0f

    if-eqz v4, :cond_1

    sub-float v2, v5, v2

    .line 501
    :cond_1
    nop

    .line 502
    const/4 v9, 0x0

    if-nez v1, :cond_2

    move v1, v9

    goto :goto_0

    :cond_2
    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    :goto_0
    sparse-switch v1, :sswitch_data_0

    move v12, v2

    move v13, v3

    goto :goto_1

    .line 505
    :sswitch_0
    sub-float v3, v5, v3

    move v13, v2

    move v12, v3

    goto :goto_1

    .line 504
    :sswitch_1
    sub-float v1, v5, v2

    sub-float v3, v5, v3

    move v12, v1

    move v13, v3

    goto :goto_1

    .line 503
    :sswitch_2
    sub-float/2addr v5, v2

    move v12, v3

    move v13, v5

    .line 507
    :goto_1
    iget v1, v0, Lcom/prismraw/camera/MainActivity;->focusTapVersion:I

    add-int/lit8 v10, v1, 0x1

    iput v10, v0, Lcom/prismraw/camera/MainActivity;->focusTapVersion:I
    invoke-static {v0, v7, v8, v12, v13}, Lcom/prismraw/camera/PowerPanel;->tap(Lcom/prismraw/camera/MainActivity;FFFF)Z
    move-result v1
    if-eqz v1, :legacy_tap
    return-void
    :legacy_tap


    .line 508
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    const v4, -0x123860

    const-wide/16 v5, 0x0

    move/from16 v2, p1

    move/from16 v3, p2

    invoke-virtual/range {v1 .. v6}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->showFocus(FFIJ)V

    .line 509
    iget-boolean v1, v0, Lcom/prismraw/camera/MainActivity;->manualFocus:Z

    if-eqz v1, :cond_3

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v1}, Lcom/prismraw/camera/CameraEngine$Lens;->supportsTapFocus()Z

    move-result v1

    if-eqz v1, :cond_3

    .line 510
    iput-boolean v9, v0, Lcom/prismraw/camera/MainActivity;->manualFocus:Z

    .line 511
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    const-string v2, "\u5bf9\u7126"

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 512
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;

    const-string v2, "FOCUS"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-direct {v0, v2}, Lcom/prismraw/camera/MainActivity;->selectParameter(Ljava/lang/String;)V

    .line 514
    :cond_3
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v11, v0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->rawSize:Landroid/util/Size;

    invoke-virtual {v2}, Landroid/util/Size;->getWidth()I

    move-result v2

    int-to-float v2, v2

    iget-object v3, v0, Lcom/prismraw/camera/MainActivity;->rawSize:Landroid/util/Size;

    invoke-virtual {v3}, Landroid/util/Size;->getHeight()I

    move-result v3

    int-to-float v3, v3

    div-float v14, v2, v3

    new-instance v15, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda44;

    invoke-direct {v15, v0, v10, v7, v8}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda44;-><init>(Lcom/prismraw/camera/MainActivity;IFF)V

    move-object v10, v1

    invoke-virtual/range {v10 .. v15}, Lcom/prismraw/camera/CameraEngine;->focusAt(Lcom/prismraw/camera/CameraEngine$Lens;FFFLjava/util/function/Consumer;)V

    .line 517
    return-void

    .line 495
    :cond_4
    :goto_2
    return-void

    :sswitch_data_0
    .sparse-switch
        0x5a -> :sswitch_2
        0xb4 -> :sswitch_1
        0x10e -> :sswitch_0
    .end sparse-switch
.end method

.method private fromLog(IDD)D
    .locals 4

    .line 548
    div-double/2addr p4, p2

    int-to-double v0, p1

    const-wide v2, 0x408f400000000000L    # 1000.0

    div-double/2addr v0, v2

    invoke-static {p4, p5, v0, v1}, Ljava/lang/Math;->pow(DD)D

    move-result-wide p4

    mul-double/2addr p2, p4

    return-wide p2
.end method

.method private hideN7Fallback()V
    .locals 2

    .line 676
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    .line 677
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    .line 678
    iput-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    .line 679
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/app/AlertDialog;->dismiss()V

    .line 680
    :cond_0
    return-void
.end method

.method private importCameraProfile()V
    .locals 2

    .line 892
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.OPEN_DOCUMENT"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "android.intent.category.OPENABLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 893
    const-string v1, "*/*"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 894
    const/16 v1, 0x48

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V

    .line 895
    return-void
.end method

.method private instant5000KLocked()Z
    .locals 3

    .line 527
    const-string v0, "processing"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "instant5000K"

    const/4 v2, 0x1

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    return v0
.end method

.method static synthetic lambda$buildLenses$17(Ljava/lang/String;)Ljava/util/List;
    .locals 0

    .line 341
    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0}, Ljava/util/ArrayList;-><init>()V

    return-object p0
.end method

.method static synthetic lambda$showCaptureMenu$35(Landroid/content/SharedPreferences;Landroid/widget/CompoundButton;Z)V
    .locals 0

    .line 865
    invoke-interface {p0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p0

    const-string p1, "n7Deghost"

    invoke-interface {p0, p1, p2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object p0

    invoke-interface {p0}, Landroid/content/SharedPreferences$Editor;->apply()V

    return-void
.end method

.method static synthetic lambda$showSensorOutputs$37(Lcom/prismraw/camera/CameraCatalog$Output;)Ljava/lang/String;
    .locals 0

    .line 877
    iget-object p0, p0, Lcom/prismraw/camera/CameraCatalog$Output;->label:Ljava/lang/String;

    return-object p0
.end method

.method static synthetic lambda$showSensorOutputs$38(I)[Ljava/lang/String;
    .locals 0

    .line 877
    new-array p0, p0, [Ljava/lang/String;

    return-object p0
.end method

.method static synthetic lambda$startCamera$16(Ljava/lang/String;Lcom/prismraw/camera/CameraCatalog$Output;)Z
    .locals 0

    .line 273
    iget-object p1, p1, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-virtual {p1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    return p0
.end method

.method private layoutFinder()V
    .locals 6

    .line 449
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->finderStage:Landroid/widget/FrameLayout;

    invoke-virtual {v0}, Landroid/widget/FrameLayout;->getWidth()I

    move-result v0

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->finderStage:Landroid/widget/FrameLayout;

    invoke-virtual {v1}, Landroid/widget/FrameLayout;->getHeight()I

    move-result v1

    .line 450
    if-lez v0, :cond_7

    if-gtz v1, :cond_0

    goto :goto_4

    .line 451
    :cond_0
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->rawSize:Landroid/util/Size;

    if-nez v2, :cond_1

    const/high16 v2, 0x40800000    # 4.0f

    goto :goto_0

    :cond_1
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->rawSize:Landroid/util/Size;

    invoke-virtual {v2}, Landroid/util/Size;->getWidth()I

    move-result v2

    int-to-float v2, v2

    :goto_0
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->rawSize:Landroid/util/Size;

    if-nez v3, :cond_2

    const/high16 v3, 0x40400000    # 3.0f

    goto :goto_1

    :cond_2
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->rawSize:Landroid/util/Size;

    invoke-virtual {v3}, Landroid/util/Size;->getHeight()I

    move-result v3

    int-to-float v3, v3

    .line 452
    :goto_1
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->sensorRotated()Z

    move-result v4

    if-eqz v4, :cond_3

    move v4, v3

    goto :goto_2

    :cond_3
    move v4, v2

    :goto_2
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->sensorRotated()Z

    move-result v5

    if-eqz v5, :cond_4

    goto :goto_3

    :cond_4
    move v2, v3

    .line 453
    :goto_3
    int-to-float v0, v0

    div-float/2addr v0, v4

    int-to-float v1, v1

    div-float/2addr v1, v2

    invoke-static {v0, v1}, Ljava/lang/Math;->min(FF)F

    move-result v0

    .line 454
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    invoke-virtual {v1}, Landroid/widget/FrameLayout;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v1

    check-cast v1, Landroid/widget/FrameLayout$LayoutParams;

    .line 455
    mul-float/2addr v4, v0

    invoke-static {v4}, Ljava/lang/Math;->round(F)I

    move-result v3

    mul-float/2addr v2, v0

    invoke-static {v2}, Ljava/lang/Math;->round(F)I

    move-result v0

    .line 456
    iget v2, v1, Landroid/widget/FrameLayout$LayoutParams;->width:I

    if-ne v2, v3, :cond_5

    iget v2, v1, Landroid/widget/FrameLayout$LayoutParams;->height:I

    if-eq v2, v0, :cond_6

    :cond_5
    iput v3, v1, Landroid/widget/FrameLayout$LayoutParams;->width:I

    iput v0, v1, Landroid/widget/FrameLayout$LayoutParams;->height:I

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->finder:Landroid/widget/FrameLayout;

    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 457
    :cond_6
    return-void

    .line 450
    :cond_7
    :goto_4
    return-void
.end method

.method private logPosition(DDD)I
    .locals 1

    .line 547
    cmpg-double v0, p5, p3

    if-gtz v0, :cond_0

    const/4 p1, 0x0

    goto :goto_0

    :cond_0
    invoke-static {p3, p4, p1, p2}, Ljava/lang/Math;->max(DD)D

    move-result-wide p1

    div-double/2addr p1, p3

    invoke-static {p1, p2}, Ljava/lang/Math;->log(D)D

    move-result-wide p1

    div-double/2addr p5, p3

    invoke-static {p5, p6}, Ljava/lang/Math;->log(D)D

    move-result-wide p3

    div-double/2addr p1, p3

    const-wide p3, 0x408f400000000000L    # 1000.0

    mul-double/2addr p1, p3

    invoke-static {p3, p4, p1, p2}, Ljava/lang/Math;->min(DD)D

    move-result-wide p1

    const-wide/16 p3, 0x0

    invoke-static {p3, p4, p1, p2}, Ljava/lang/Math;->max(DD)D

    move-result-wide p1

    double-to-int p1, p1

    :goto_0
    return p1
.end method

.method private n7CameraProblem()Ljava/lang/String;
    .locals 2

    .line 580
    const-string v0, "android.permission.CAMERA"

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    if-eqz v0, :cond_0

    .line 581
    const-string v0, "\u8bf7\u5728\u7cfb\u7edf\u8bbe\u7f6e\u4e2d\u5141\u8bb8 JCam 11.3 \u4f7f\u7528\u76f8\u673a\u3002"

    return-object v0

    .line 582
    :cond_0
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->n7Installed:Z

    if-nez v0, :cond_1

    const-string v0, "\u5f53\u524d\u5b89\u88c5\u5305\u7f3a\u5c11 JSR \u91cd\u5efa\u7ec4\u4ef6\u3002"

    return-object v0

    .line 583
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->CAPTURING:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v0, v1, :cond_2

    const-string v0, "\u4e0a\u4e00\u7ec4 JSR \u6b63\u5728\u8fde\u62cd\uff0c\u8bf7\u7b49\u62cd\u6444\u5b8c\u6210\u3002"

    return-object v0

    .line 584
    :cond_2
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v0, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v0, :cond_3

    const/4 v0, 0x0

    goto :goto_0

    :cond_3
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraUnavailableMessage:Ljava/lang/String;

    :goto_0
    return-object v0
.end method

.method private n7ControlProblem()Ljava/lang/String;
    .locals 1

    .line 593
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7CameraProblem()Ljava/lang/String;

    move-result-object v0

    .line 594
    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7SessionProblem()Ljava/lang/String;

    move-result-object v0

    :goto_0
    return-object v0
.end method

.method private n7FallbackMessage()Ljava/lang/String;
    .locals 2

    .line 634
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "JSR \u7684\u90e8\u5206\u6216\u5168\u90e8\u7f51\u7edc\u5df2\u6539\u7528 CPU \u63a8\u7406\uff0c\u5408\u6210\u53ef\u80fd\u9700\u8981\u6570\u5206\u949f\u3002\n\n"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

    iget-object v1, v1, Lcom/prismraw/camera/N7Htp$Fallback;->reason:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\n\n"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7DiagnosticReport:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private n7FrameCount()I
    .locals 1

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v0}, Lcom/prismraw/camera/MainActivity;->nanoCount(I)I

    move-result v0

    return v0
.end method

.method private n7SessionProblem()Ljava/lang/String;
    .locals 1

    .line 588
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->n7Installed:Z

    if-nez v0, :cond_0

    const-string v0, "\u5f53\u524d\u5b89\u88c5\u5305\u7f3a\u5c11 JSR \u91cd\u5efa\u7ec4\u4ef6\u3002"

    return-object v0

    .line 589
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraUnavailableMessage:Ljava/lang/String;

    goto :goto_0

    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->problem(Lcom/prismraw/camera/MainActivity;)Ljava/lang/String;
    move-result-object v0

    :goto_0
    return-object v0
.end method

.method private static nanoCount(I)I
    .locals 1

    const/16 v0, 0xb

    if-ne p0, v0, :cond_0

    const/16 v0, 0x14

    return v0

    :cond_0
    const/16 v0, 0x14

    return v0
.end method

.method private nightCameraReady()Z
    .locals 2

    .line 954
    const-string v0, "android.permission.CAMERA"

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    .line 955
    const-string v0, "\u591c\u666f\u9700\u8981\u76f8\u673a\u6743\u9650"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->showNightNotice(Ljava/lang/String;)V

    .line 956
    return v1

    .line 958
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v0, :cond_2

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-nez v0, :cond_1

    goto :goto_0

    .line 962
    :cond_1
    const/4 v0, 0x1

    return v0

    .line 959
    :cond_2
    :goto_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraUnavailableMessage:Ljava/lang/String;

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->showNightNotice(Ljava/lang/String;)V

    .line 960
    return v1
.end method

.method private nightLensIndex()I
    .locals 3

    .line 965
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    const/4 v1, -0x1

    if-eqz v0, :cond_7

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_1

    .line 966
    :cond_0
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-boolean v0, v0, Lcom/prismraw/camera/CameraEngine;->nightAvailable:Z

    if-eqz v0, :cond_1

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    return v0

    .line 967
    :cond_1
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

    sget-object v2, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    if-eq v0, v2, :cond_3

    :cond_2
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    .line 968
    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v0}, Lcom/prismraw/camera/CameraCatalog;->supportsDefaultNight(Lcom/prismraw/camera/CameraEngine$Lens;)Z

    move-result v0

    if-eqz v0, :cond_3

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    return v0

    .line 969
    :cond_3
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-static {v0}, Lcom/prismraw/camera/CameraCatalog;->main(Ljava/util/List;)I

    move-result v0

    .line 970
    iget v2, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    if-eq v0, v2, :cond_4

    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v2, v0}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v2}, Lcom/prismraw/camera/CameraCatalog;->supportsDefaultNight(Lcom/prismraw/camera/CameraEngine$Lens;)Z

    move-result v2

    if-eqz v2, :cond_4

    return v0

    .line 971
    :cond_4
    const/4 v0, 0x0

    :goto_0
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v2}, Ljava/util/ArrayList;->size()I

    move-result v2

    if-ge v0, v2, :cond_6

    .line 972
    iget v2, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    if-eq v0, v2, :cond_5

    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v2, v0}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v2}, Lcom/prismraw/camera/CameraCatalog;->supportsDefaultNight(Lcom/prismraw/camera/CameraEngine$Lens;)Z

    move-result v2

    if-eqz v2, :cond_5

    return v0

    .line 971
    :cond_5
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 974
    :cond_6
    return v1

    .line 965
    :cond_7
    :goto_1
    return v1
.end method

.method private preferredOutput(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;
    .locals 3

    .line 283
    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 284
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "rawOutput."

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    sget-object v2, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v2, v2, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 285
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->rawOutputKey(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;

    move-result-object p1

    invoke-interface {v0, p1, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private prewarmN7()V
    .locals 1

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v0}, Lcom/prismraw/camera/NightNet;->isNight(I)Z

    move-result v0

    if-eqz v0, :cond_0

    nop

    return-void

    .line 614
    :cond_0
    new-instance v0, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda19;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda19;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-static {p0, v0}, Lcom/prismraw/camera/N7Htp;->prewarm(Landroid/content/Context;Ljava/util/function/Consumer;)V

    .line 615
    invoke-static {p0}, Lcom/prismraw/camera/JtlWorker;->prepare(Landroid/content/Context;)V

    .line 616
    return-void
.end method

.method private static profileSupported(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraProfile;)Z
    .locals 2

    .line 332
    nop

    :goto_0
    if-eqz p0, :cond_2

    .line 333
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraCatalog$Stream;

    invoke-virtual {p1, p0, v1}, Lcom/prismraw/camera/CameraProfile;->supports(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result v1

    if-eqz v1, :cond_0

    const/4 p0, 0x1

    return p0

    .line 332
    :cond_1
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto :goto_0

    .line 334
    :cond_2
    const/4 p0, 0x0

    return p0
.end method

.method private static rawOutputKey(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;
    .locals 2

    .line 288
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "routeRawOutput."

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private readCameraProfiles(Lcom/prismraw/camera/CameraEngine$Lens;)Lorg/json/JSONArray;
    .locals 4

    .line 303
    :try_start_0
    new-instance v0, Lorg/json/JSONArray;

    const-string v1, "preferences"

    const/4 v2, 0x0

    invoke-virtual {p0, v1, v2}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "cameraProfiles."

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object p1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v2, "[]"

    invoke-interface {v1, p1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V
    :try_end_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    return-object v0

    .line 304
    :catch_0
    move-exception p1

    new-instance p1, Lorg/json/JSONArray;

    invoke-direct {p1}, Lorg/json/JSONArray;-><init>()V

    return-object p1
.end method

.method private refreshCaptureControls()V
    .locals 12

    .line 683
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->CAPTURING:Lcom/prismraw/camera/MainActivity$N7State;

    const/4 v2, 0x1

    const/4 v3, 0x0

    if-ne v0, v1, :cond_0

    move v0, v2

    goto :goto_0

    :cond_0
    move v0, v3

    .line 684
    :goto_0
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v4, Lcom/prismraw/camera/MainActivity$N7State;->PROCESSING:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v1, v4, :cond_1

    move v1, v2

    goto :goto_1

    :cond_1
    move v1, v3

    .line 685
    :goto_1
    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v5, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v4, v5, :cond_2

    move v4, v2

    goto :goto_2

    :cond_2
    move v4, v3

    .line 686
    :goto_2
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->syncStylePreview()V

    .line 687
    iget v5, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v5}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v5

    .line 688
    if-eqz v5, :cond_4

    iget-boolean v6, p0, Lcom/prismraw/camera/MainActivity;->n7Installed:Z

    if-eqz v6, :cond_3

    iget-boolean v6, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v6, :cond_4

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7SessionProblem()Ljava/lang/String;

    move-result-object v6

    if-eqz v6, :cond_4

    :cond_3
    move v6, v2

    goto :goto_3

    :cond_4
    move v6, v3

    .line 689
    :goto_3
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7FrameCount()I

    move-result v7

    .line 690
    iget v8, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/16 v9, 0xb

    if-ne v8, v9, :cond_5

    const-string v8, "Night"

    goto :goto_4

    :cond_5
    invoke-static {v8}, Lcom/prismraw/camera/MainActivity;->captureModeLabel(I)Ljava/lang/String;

    move-result-object v8

    .line 691
    :goto_4
    iget-object v9, p0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    const/4 v10, 0x7

    if-nez v5, :cond_7

    iget v11, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    if-eq v11, v10, :cond_7

    iget-boolean v11, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v11, :cond_6

    if-nez v0, :cond_6

    goto :goto_5

    :cond_6
    move v2, v3

    :cond_7
    :goto_5
    invoke-virtual {v9, v2}, Landroid/widget/Button;->setEnabled(Z)V

    .line 692
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    iget-object v9, p0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    invoke-virtual {v9}, Landroid/widget/Button;->isEnabled()Z

    move-result v9

    if-eqz v9, :cond_8

    const/high16 v9, 0x3f800000    # 1.0f

    goto :goto_6

    :cond_8
    const v9, 0x3ecccccd    # 0.4f

    :goto_6
    invoke-virtual {v2, v9}, Landroid/widget/Button;->setAlpha(F)V

    .line 693
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    iget v9, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    if-ne v9, v10, :cond_9

    const-string v9, "\u62cd\u6444\u591c\u666f"

    goto :goto_7

    :cond_9
    iget v9, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/16 v10, 0x9

    if-ne v9, v10, :cond_a

    const-string v9, "\u62cd\u6444 SuperRAW"

    goto :goto_7

    .line 694
    :cond_a
    if-eqz v5, :cond_c

    if-nez v4, :cond_b

    if-nez v0, :cond_b

    if-eqz v6, :cond_c

    :cond_b
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    iget v10, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v10}, Lcom/prismraw/camera/MainActivity;->captureModeLabel(I)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    const-string v10, " \u8fde\u62cd\u5e76\u5408\u6210"

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v9

    goto :goto_7

    :cond_c
    const-string v9, "\u62cd\u6444\u5e76\u4fdd\u5b58\u539f\u59cb DNG"

    .line 693
    :goto_7
    invoke-virtual {v2, v9}, Landroid/widget/Button;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 695
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    if-eqz v5, :cond_d

    move v5, v3

    goto :goto_8

    :cond_d
    const/16 v5, 0x8

    :goto_8
    invoke-virtual {v2, v5}, Landroid/widget/Button;->setVisibility(I)V

    .line 696
    if-nez v1, :cond_16

    .line 697
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7Fill:Landroid/graphics/drawable/ClipDrawable;

    const/16 v2, 0x2710

    if-eqz v0, :cond_e

    iget v3, p0, Lcom/prismraw/camera/MainActivity;->n7Captured:I

    mul-int/2addr v3, v2

    div-int/2addr v3, v7

    goto :goto_9

    :cond_e
    if-eqz v4, :cond_f

    if-nez v6, :cond_f

    move v3, v2

    :cond_f
    :goto_9
    invoke-virtual {v1, v3}, Landroid/graphics/drawable/ClipDrawable;->setLevel(I)Z

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u8bf7\u7a33\u4f4f\u624b\u673a \u00b7 "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->n7Captured:I

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "/"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 699
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " \u6682\u4e0d\u53ef\u7528 \u00b7 \u67e5\u770b\u539f\u56e0"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 700
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    const-string v5, "\u542f\u7528\u4e0b\u4e00\u5f20 "

    if-eqz v0, :cond_10

    move-object v7, v1

    goto :goto_b

    :cond_10
    if-eqz v6, :cond_11

    move-object v7, v2

    goto :goto_b

    .line 701
    :cond_11
    new-instance v7, Ljava/lang/StringBuilder;

    if-eqz v4, :cond_12

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v9, " \u00b7 \u4e0b\u4e00\u5f20"

    invoke-virtual {v7, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    goto :goto_a

    :cond_12
    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    :goto_a
    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    .line 700
    :goto_b
    invoke-virtual {v3, v7}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 702
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    if-eqz v0, :cond_13

    goto :goto_d

    :cond_13
    if-eqz v6, :cond_14

    move-object v1, v2

    goto :goto_d

    .line 703
    :cond_14
    new-instance v0, Ljava/lang/StringBuilder;

    if-eqz v4, :cond_15

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u5df2\u542f\u7528\u4e0b\u4e00\u5f20 "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\uff0c\u8f7b\u89e6\u53d6\u6d88"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    goto :goto_c

    :cond_15
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    :goto_c
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 702
    :goto_d
    invoke-virtual {v3, v1}, Landroid/widget/Button;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 705
    :cond_16
    return-void
.end method

.method private refreshThumbnail()V
    .locals 1

    .line 1069
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->refreshThumbnail(Landroid/net/Uri;)V

    return-void
.end method

.method private refreshThumbnail(Landroid/net/Uri;)V
    .locals 4

    .line 1071
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->thumbnailRequest:Landroid/os/CancellationSignal;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->thumbnailRequest:Landroid/os/CancellationSignal;

    invoke-virtual {v0}, Landroid/os/CancellationSignal;->cancel()V

    .line 1072
    :cond_0
    new-instance v0, Landroid/os/CancellationSignal;

    invoke-direct {v0}, Landroid/os/CancellationSignal;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->thumbnailRequest:Landroid/os/CancellationSignal;

    .line 1073
    const/high16 v1, 0x42900000    # 72.0f

    invoke-direct {p0, v1}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v1

    .line 1074
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->thumbnailWorker:Ljava/util/concurrent/ExecutorService;

    new-instance v3, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda21;

    invoke-direct {v3, p0, p1, v1, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda21;-><init>(Lcom/prismraw/camera/MainActivity;Landroid/net/Uri;ILandroid/os/CancellationSignal;)V

    invoke-interface {v2, v3}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 1092
    return-void
.end method

.method private resetAutomatic()V
    .locals 5

    .line 525
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz v0, :cond_1

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-nez v0, :cond_0

    goto :goto_0

    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->clearFocusMark()V

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->manualFocus:Z

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->whiteLocked:Z

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->evIndex:I

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->currentIso:I

    iget-wide v3, p0, Lcom/prismraw/camera/MainActivity;->currentTime:J

    invoke-virtual {v1, v0, v2, v3, v4}, Lcom/prismraw/camera/CameraEngine;->manualExposure(ZIJ)V
    invoke-static {p0}, Lcom/prismraw/camera/FlashPanel;->settingsChanged(Lcom/prismraw/camera/MainActivity;)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    const/4 v2, 0x0

    invoke-virtual {v1, v0, v2}, Lcom/prismraw/camera/CameraEngine;->setFocus(ZF)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {v1, v0}, Lcom/prismraw/camera/CameraEngine;->lockAwb(Z)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {v1, v0}, Lcom/prismraw/camera/CameraEngine;->setEv(I)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->autoButton:Landroid/widget/Button;

    const-string v1, "\u81ea\u52a8"

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    const-string v1, "\u5bf9\u7126"

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->refreshInstantWhiteBalance()V

    const-string v0, "EV"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->selectParameter(Ljava/lang/String;)V

    :cond_1
    :goto_0
    return-void
.end method

.method private row()Landroid/widget/LinearLayout;
    .locals 2

    .line 119
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    const/16 v1, 0x10

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setGravity(I)V

    return-object v0
.end method

.method private saveCameraProfile(Lcom/prismraw/camera/CameraEngine$Lens;Ljava/lang/String;)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation

    .line 318
    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 319
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->readCameraProfiles(Lcom/prismraw/camera/CameraEngine$Lens;)Lorg/json/JSONArray;

    move-result-object v2

    .line 320
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "cameraProfile."

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, ""

    invoke-interface {v0, v3, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 321
    nop

    .line 322
    invoke-virtual {p2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_2

    .line 323
    nop

    .line 324
    :goto_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ge v1, v3, :cond_0

    invoke-virtual {v2, v1}, Lorg/json/JSONArray;->optString(I)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_0

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 325
    :cond_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ne v1, v3, :cond_1

    invoke-virtual {v2, p2}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 326
    :cond_1
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "profile:"

    invoke-virtual {p2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    goto :goto_1

    .line 322
    :cond_2
    const-string p2, "profile"

    .line 328
    :goto_1
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "cameraProfiles."

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v3, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2}, Lorg/json/JSONArray;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 329
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->rawOutputKey(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;

    move-result-object p1

    invoke-interface {v0, p1, p2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 330
    return-void
.end method

.method private selectLens(I)V
    .locals 1

    .line 390
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-nez v0, :cond_0

    return-void

    .line 391
    :cond_0
    iput p1, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    .line 392
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCamera()V

    .line 393
    return-void
.end method

.method private selectParameter(Ljava/lang/String;)V
    .locals 13

    .line 540
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-nez v0, :cond_0

    return-void

    :cond_0
    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;

    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->updating:Z

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    const/16 v2, 0x3e8

    invoke-virtual {v1, v2}, Landroid/widget/SeekBar;->setMax(I)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    iget-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    invoke-virtual {v1, v2}, Landroid/widget/SeekBar;->setEnabled(Z)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->evButton:Landroid/widget/Button;

    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->isoButton:Landroid/widget/Button;

    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->timeButton:Landroid/widget/Button;

    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    filled-new-array {v1, v2, v3, v4}, [Landroid/widget/Button;

    move-result-object v1

    const/4 v2, 0x0

    move v3, v2

    :goto_0
    const/4 v4, 0x4

    if-ge v3, v4, :cond_1

    aget-object v4, v1, v3

    const v5, -0xc0b11

    invoke-virtual {v4, v5}, Landroid/widget/Button;->setTextColor(I)V

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 541
    :cond_1
    const-string v1, "EV"

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const v3, -0x1e929d

    if-eqz v1, :cond_6

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->evButton:Landroid/widget/Button;

    invoke-virtual {p1, v3}, Landroid/widget/Button;->setTextColor(I)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterTitle:Landroid/widget/TextView;

    iget-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    if-eqz v1, :cond_2

    const-string v1, "\u624b\u52a8\u66dd\u5149 \u00b7 \u70b9\u51fb\u81ea\u52a8\u6062\u590d EV"

    goto :goto_1

    :cond_2
    const-string v1, "\u66dd\u5149\u8865\u507f"

    :goto_1
    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_COMPENSATION_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p1, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/util/Range;

    if-nez p1, :cond_3

    move v1, v2

    goto :goto_2

    :cond_3
    invoke-virtual {p1}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    :goto_2
    if-nez p1, :cond_4

    move p1, v2

    goto :goto_3

    :cond_4
    invoke-virtual {p1}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    :goto_3
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    sub-int v4, p1, v1

    invoke-static {v0, v4}, Ljava/lang/Math;->max(II)I

    move-result v4

    invoke-virtual {v3, v4}, Landroid/widget/SeekBar;->setMax(I)V

    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    iget v4, p0, Lcom/prismraw/camera/MainActivity;->evIndex:I

    sub-int/2addr v4, v1

    invoke-virtual {v3, v4}, Landroid/widget/SeekBar;->setProgress(I)V

    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    iget-boolean v4, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v4, :cond_5

    iget-boolean v4, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    if-nez v4, :cond_5

    if-le p1, v1, :cond_5

    goto :goto_4

    :cond_5
    move v0, v2

    :goto_4
    invoke-virtual {v3, v0}, Landroid/widget/SeekBar;->setEnabled(Z)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->evIndex:I

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->evLabel(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    goto/16 :goto_8

    .line 542
    :cond_6
    const-string v0, "ISO"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_8

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->isoButton:Landroid/widget/Button;

    invoke-virtual {p1, v3}, Landroid/widget/Button;->setTextColor(I)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterTitle:Landroid/widget/TextView;

    const-string v0, "\u611f\u5149\u5ea6 \u00b7 \u8c03\u8282\u540e\u5207\u6362\u624b\u52a8\u66dd\u5149"

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_SENSITIVITY_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p1, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/util/Range;

    if-eqz p1, :cond_c

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    if-eqz v0, :cond_7

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->requestedIso:I

    goto :goto_5

    :cond_7
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->currentIso:I

    :goto_5
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    int-to-double v4, v0

    invoke-virtual {p1}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v3

    check-cast v3, Ljava/lang/Integer;

    invoke-virtual {v3}, Ljava/lang/Integer;->intValue()I

    move-result v3

    int-to-double v6, v3

    invoke-virtual {p1}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    int-to-double v8, p1

    move-object v3, p0

    invoke-direct/range {v3 .. v9}, Lcom/prismraw/camera/MainActivity;->logPosition(DDD)I

    move-result p1

    invoke-virtual {v1, p1}, Landroid/widget/SeekBar;->setProgress(I)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "ISO "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    goto/16 :goto_8

    .line 543
    :cond_8
    const-string v0, "TIME"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_a

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->timeButton:Landroid/widget/Button;

    invoke-virtual {p1, v3}, Landroid/widget/Button;->setTextColor(I)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterTitle:Landroid/widget/TextView;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u624b\u52a8\u5feb\u95e8 \u00b7 \u6700\u6162 "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {p0, v1}, Lcom/prismraw/camera/FlashPanel;->manualLimit(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/CameraEngine$Lens;)J

    move-result-wide v3

    invoke-direct {p0, v3, v4}, Lcom/prismraw/camera/MainActivity;->timeLabel(J)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_EXPOSURE_TIME_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p1, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/util/Range;

    if-eqz p1, :cond_c

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {p0, v0}, Lcom/prismraw/camera/FlashPanel;->manualLimit(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/CameraEngine$Lens;)J

    move-result-wide v0

    iget-boolean v3, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    if-eqz v3, :cond_9

    iget-wide v3, p0, Lcom/prismraw/camera/MainActivity;->requestedTime:J

    goto :goto_6

    :cond_9
    iget-wide v3, p0, Lcom/prismraw/camera/MainActivity;->currentTime:J

    :goto_6
    invoke-static {v0, v1, v3, v4}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v3

    iget-object v5, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    long-to-double v7, v3

    invoke-virtual {p1}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object p1

    check-cast p1, Ljava/lang/Long;

    invoke-virtual {p1}, Ljava/lang/Long;->longValue()J

    move-result-wide v9

    long-to-double v9, v9

    long-to-double v11, v0

    move-object v6, p0

    invoke-direct/range {v6 .. v12}, Lcom/prismraw/camera/MainActivity;->logPosition(DDD)I

    move-result p1

    invoke-virtual {v5, p1}, Landroid/widget/SeekBar;->setProgress(I)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    invoke-direct {p0, v3, v4}, Lcom/prismraw/camera/MainActivity;->timeLabel(J)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    goto :goto_8

    .line 544
    :cond_a
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    invoke-virtual {p1, v3}, Landroid/widget/Button;->setTextColor(I)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterTitle:Landroid/widget/TextView;

    const-string v0, "\u624b\u52a8\u5bf9\u7126 \u00b7 \u81ea\u52a8\u952e\u6062\u590d AF"

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->currentFocus:F

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v1}, Lcom/prismraw/camera/CameraEngine$Lens;->maxDiopters()F

    move-result v1

    const v3, 0x3a83126f    # 0.001f

    invoke-static {v3, v1}, Ljava/lang/Math;->max(FF)F

    move-result v1

    div-float/2addr v0, v1

    const/high16 v1, 0x447a0000    # 1000.0f

    mul-float/2addr v0, v1

    float-to-int v0, v0

    invoke-virtual {p1, v0}, Landroid/widget/SeekBar;->setProgress(I)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterValue:Landroid/widget/TextView;

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->manualFocus:Z

    if-eqz v0, :cond_b

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    iget v1, p0, Lcom/prismraw/camera/MainActivity;->currentFocus:F

    invoke-static {v1}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v1

    filled-new-array {v1}, [Ljava/lang/Object;

    move-result-object v1

    const-string v3, "%.2f D"

    invoke-static {v0, v3, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    goto :goto_7

    :cond_b
    const-string v0, "\u81ea\u52a8 AF"

    :goto_7
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 545
    :cond_c
    :goto_8
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->parameterTitle:Landroid/widget/TextView;

    invoke-virtual {v0}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/SeekBar;->setContentDescription(Ljava/lang/CharSequence;)V

    iput-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->updating:Z

    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->refresh(Lcom/prismraw/camera/MainActivity;)V

    .line 546
    return-void
.end method

.method private sensorOutputs(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/util/List;
    .locals 8
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ")",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Output;",
            ">;"
        }
    .end annotation

    .line 291
    invoke-static {p1}, Lcom/prismraw/camera/CameraCatalog;->outputs(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/util/List;

    move-result-object v0

    .line 292
    const-string v1, "preferences"

    const/4 v2, 0x0

    invoke-virtual {p0, v1, v2}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    .line 293
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "cameraProfile."

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, ""

    invoke-interface {v1, v3, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 294
    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_0

    const-string v3, "profile"

    invoke-static {v0, p1, v3, v1}, Lcom/prismraw/camera/MainActivity;->addProfileOutput(Ljava/util/List;Lcom/prismraw/camera/CameraEngine$Lens;Ljava/lang/String;Ljava/lang/String;)V

    .line 295
    :cond_0
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->readCameraProfiles(Lcom/prismraw/camera/CameraEngine$Lens;)Lorg/json/JSONArray;

    move-result-object v3

    .line 296
    nop

    :goto_0
    invoke-virtual {v3}, Lorg/json/JSONArray;->length()I

    move-result v5

    if-ge v2, v5, :cond_2

    .line 297
    invoke-virtual {v3, v2, v4}, Lorg/json/JSONArray;->optString(ILjava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 298
    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_1

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-nez v6, :cond_1

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "profile:"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-static {v0, p1, v6, v5}, Lcom/prismraw/camera/MainActivity;->addProfileOutput(Ljava/util/List;Lcom/prismraw/camera/CameraEngine$Lens;Ljava/lang/String;Ljava/lang/String;)V

    .line 296
    :cond_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 300
    :cond_2
    return-object v0
.end method

.method private sensorRotated()Z
    .locals 2

    .line 445
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-nez v0, :cond_0

    const/4 v0, 0x0

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_ORIENTATION:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 446
    :goto_0
    if-eqz v0, :cond_2

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    rem-int/lit16 v0, v0, 0xb4

    if-eqz v0, :cond_1

    goto :goto_1

    :cond_1
    const/4 v0, 0x0

    goto :goto_2

    :cond_2
    :goto_1
    const/4 v0, 0x1

    :goto_2
    return v0
.end method

.method static sessionMode(Landroid/os/Bundle;ZZ)I
    .locals 2

    .line 107
    nop

    .line 108
    const/16 v0, 0xa

    if-nez p0, :cond_0

    goto :goto_0

    :cond_0
    const-string v1, "sessionMode"

    invoke-virtual {p0, v1, v0}, Landroid/os/Bundle;->getInt(Ljava/lang/String;I)I

    move-result v0

    .line 109
    :goto_0
    const/16 v1, 0xc

    if-ne v0, v1, :cond_1

    const/16 v0, 0xa

    :cond_1
    invoke-static {v0, p1, p2}, Lcom/prismraw/camera/MainActivity;->availableMode(IZZ)Z

    move-result p0

    if-eqz p0, :cond_2

    goto :goto_1

    :cond_2
    const/4 v0, 0x0

    :goto_1
    return v0
.end method

.method private setDrawer(Z)V
    .locals 3

    .line 1054
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->controlDrawer:Landroid/widget/LinearLayout;

    const/16 v1, 0x8

    if-eqz p1, :cond_0

    const/4 v2, 0x0

    goto :goto_0

    :cond_0
    move v2, v1

    :goto_0
    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setVisibility(I)V

    .line 1055
    if-nez p1, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    invoke-virtual {p1, v1}, Landroid/widget/LinearLayout;->setVisibility(I)V

    .line 1056
    :cond_1
    return-void
.end method

.method private setLensButtonCamera(Landroid/widget/Button;I)V
    .locals 2

    .line 386
    invoke-static {p2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setTag(Ljava/lang/Object;)V

    .line 387
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u955c\u5934 "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Landroid/widget/Button;->getText()Ljava/lang/CharSequence;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\uff0c\u76f8\u673a "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v1, p2}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {p2}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/Button;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 388
    return-void
.end method

.method private shape(II)Landroid/graphics/drawable/GradientDrawable;
    .locals 1

    .line 117
    new-instance v0, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v0}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    invoke-virtual {v0, p1}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    int-to-float p1, p2

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result p1

    int-to-float p1, p1

    invoke-virtual {v0, p1}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    return-object v0
.end method

.method private showCaptureMenu()V
    .locals 16

    .line 833
    move-object/from16 v0, p0

    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v1

    const/high16 v2, 0x41000000    # 8.0f

    invoke-direct {v0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v3

    invoke-direct {v0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v4

    invoke-direct {v0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v5

    invoke-direct {v0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    invoke-virtual {v1, v3, v4, v5, v6}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 834
    new-instance v3, Landroid/widget/PopupWindow;

    const/high16 v4, 0x43500000    # 208.0f

    invoke-direct {v0, v4}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v4

    const/4 v5, -0x2

    const/4 v6, 0x1

    invoke-direct {v3, v1, v4, v5, v6}, Landroid/widget/PopupWindow;-><init>(Landroid/view/View;IIZ)V

    .line 835
    const/16 v4, 0x12

    const v5, -0xd8d7db

    invoke-direct {v0, v5, v4}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v4

    invoke-virtual {v3, v4}, Landroid/widget/PopupWindow;->setBackgroundDrawable(Landroid/graphics/drawable/Drawable;)V

    invoke-direct {v0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v2

    int-to-float v2, v2

    invoke-virtual {v3, v2}, Landroid/widget/PopupWindow;->setElevation(F)V

    invoke-virtual {v3, v6}, Landroid/widget/PopupWindow;->setOutsideTouchable(Z)V

    .line 836
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    const/4 v4, 0x0

    if-eqz v2, :cond_0

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v2}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_0

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

    sget-object v7, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    if-eq v2, v7, :cond_0

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    iget v7, v0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    .line 837
    invoke-virtual {v2, v7}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-static {v2}, Lcom/prismraw/camera/CameraCatalog;->supportsBurst(Lcom/prismraw/camera/CameraEngine$Lens;)Z

    move-result v2

    if-eqz v2, :cond_0

    move v2, v6

    goto :goto_0

    :cond_0
    move v2, v4

    .line 838
    :goto_0
    iget-boolean v7, v0, Lcom/prismraw/camera/MainActivity;->superRawQa:Z

    if-eqz v7, :cond_2

    iget-object v7, v0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v7, :cond_2

    iget-object v7, v0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-boolean v7, v7, Lcom/prismraw/camera/CameraEngine;->vivoHdrAvailable:Z

    if-nez v7, :cond_1

    if-eqz v2, :cond_2

    :cond_1
    move v2, v6

    goto :goto_1

    :cond_2
    move v2, v4

    .line 839
    :goto_1
    nop

    .line 840
    nop

    .line 841
    const/16 v7, 0xb

    const/16 v9, 0xa

    const/4 v10, 0x7

    filled-new-array {v4, v9, v7}, [I

    move-result-object v7

    .line 842
    move v8, v4

    :goto_2
    const/high16 v11, 0x42400000    # 48.0f

    array-length v13, v7

    if-ge v8, v13, :cond_a

    aget v13, v7, v8

    .line 843
    iget-boolean v14, v0, Lcom/prismraw/camera/MainActivity;->superRawQa:Z

    invoke-static {v13, v14, v6}, Lcom/prismraw/camera/MainActivity;->availableMode(IZZ)Z

    move-result v14

    if-nez v14, :cond_3

    goto/16 :goto_8

    .line 844
    :cond_3
    iget v14, v0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    if-ne v14, v13, :cond_4

    move v14, v6

    goto :goto_3

    :cond_4
    move v14, v4

    .line 845
    :goto_3
    invoke-static {v13}, Lcom/prismraw/camera/MainActivity;->captureModeLabel(I)Ljava/lang/String;

    move-result-object v15

    .line 846
    nop

    .line 848
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    if-eqz v14, :cond_5

    const-string v15, "   \u2713"

    goto :goto_4

    :cond_5
    const-string v15, ""

    :goto_4
    invoke-virtual {v5, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    new-instance v15, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda11;

    invoke-direct {v15, v0, v3, v13}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda11;-><init>(Lcom/prismraw/camera/MainActivity;Landroid/widget/PopupWindow;I)V

    invoke-direct {v0, v5, v15}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v5

    .line 852
    new-instance v15, Ljava/lang/StringBuilder;

    invoke-direct {v15}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "pipeline_"

    invoke-virtual {v15, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v13}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Landroid/widget/Button;->setTag(Ljava/lang/Object;)V

    const v6, 0x800013

    invoke-virtual {v5, v6}, Landroid/widget/Button;->setGravity(I)V

    .line 853
    invoke-virtual {v5, v14}, Landroid/widget/Button;->setSelected(Z)V

    const/high16 v6, 0x41400000    # 12.0f

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v15

    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v12

    invoke-virtual {v5, v15, v4, v12, v4}, Landroid/widget/Button;->setPadding(IIII)V

    .line 854
    if-eqz v13, :cond_7

    if-eq v13, v10, :cond_7

    invoke-static {v13}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v12

    if-nez v12, :cond_7

    if-nez v14, :cond_7

    if-eqz v2, :cond_6

    goto :goto_5

    :cond_6
    move v12, v4

    goto :goto_6

    :cond_7
    :goto_5
    const/4 v12, 0x1

    :goto_6
    invoke-virtual {v5, v12}, Landroid/widget/Button;->setEnabled(Z)V

    .line 855
    if-eqz v14, :cond_8

    const v12, -0xbbbac1

    goto :goto_7

    :cond_8
    const v12, -0xd8d7db

    :goto_7
    invoke-static {v0, v12, v9}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v12

    invoke-virtual {v5, v12}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 856
    new-instance v12, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v0, v11}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v11

    const/4 v15, -0x1

    invoke-direct {v12, v15, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v1, v5, v12}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 857
    invoke-static {v13}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v5

    if-eqz v5, :cond_9

    const/16 v5, 0xa

    if-ne v13, v5, :cond_9

    if-eqz v14, :cond_9

    .line 858
    new-instance v5, Landroid/widget/Switch;

    invoke-direct {v5, v0}, Landroid/widget/Switch;-><init>(Landroid/content/Context;)V

    .line 859
    const-string v11, "\u53bb\u79fb\u52a8\u9b3c\u5f71\uff08\u6709\u635f\u753b\u8d28\uff09"

    invoke-virtual {v5, v11}, Landroid/widget/Switch;->setText(Ljava/lang/CharSequence;)V

    .line 860
    const v11, -0xc0b11

    invoke-virtual {v5, v11}, Landroid/widget/Switch;->setTextColor(I)V

    .line 861
    const/high16 v11, 0x41500000    # 13.0f

    invoke-virtual {v5, v11}, Landroid/widget/Switch;->setTextSize(F)V

    .line 862
    invoke-direct {v0, v6}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    const/high16 v11, 0x41200000    # 10.0f

    invoke-direct {v0, v11}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v11

    invoke-virtual {v5, v6, v4, v11, v4}, Landroid/widget/Switch;->setPadding(IIII)V

    .line 863
    const-string v6, "preferences"

    invoke-virtual {v0, v6, v4}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v6

    .line 864
    const-string v11, "n7Deghost"

    invoke-interface {v6, v11, v4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v11

    invoke-virtual {v5, v11}, Landroid/widget/Switch;->setChecked(Z)V

    .line 865
    new-instance v11, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda12;

    invoke-direct {v11, v6}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda12;-><init>(Landroid/content/SharedPreferences;)V

    invoke-virtual {v5, v11}, Landroid/widget/Switch;->setOnCheckedChangeListener(Landroid/widget/CompoundButton$OnCheckedChangeListener;)V

    .line 866
    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v11, 0x42500000    # 52.0f

    invoke-direct {v0, v11}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v11

    const/4 v12, -0x1

    invoke-direct {v6, v12, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v1, v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 842
    :cond_9
    :goto_8
    add-int/lit8 v8, v8, 0x1

    const v5, -0xd8d7db

    const/4 v6, 0x1

    goto/16 :goto_2

    .line 869
    :cond_a
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v2, :cond_b

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v2}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_b

    .line 870
    new-instance v2, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda13;

    invoke-direct {v2, v0, v3}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda13;-><init>(Lcom/prismraw/camera/MainActivity;Landroid/widget/PopupWindow;)V

    const-string v5, "\u4f20\u611f\u5668\u8f93\u51fa"

    invoke-direct {v0, v5, v2}, Lcom/prismraw/camera/MainActivity;->button(Ljava/lang/String;Landroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v2

    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v0, v11}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v6

    const/4 v7, -0x1

    invoke-direct {v5, v7, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v1, v2, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 872
    :cond_b
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity;->rawKey:Landroid/widget/Button;

    const/high16 v2, 0x40800000    # 4.0f

    invoke-direct {v0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v0

    invoke-virtual {v3, v1, v4, v0}, Landroid/widget/PopupWindow;->showAsDropDown(Landroid/view/View;II)V

    .line 873
    return-void
.end method

.method private showGallery()V
    .locals 1

    .line 1093
    const-string v0, "library"

    invoke-static {p0, v0}, Lcom/prismraw/camera/Ui;->navigate(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method private showN7Fallback()V
    .locals 6

    .line 639
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v0, :cond_1

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_1

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNotice:Landroid/app/AlertDialog;

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7ProblemDialog:Landroid/app/AlertDialog;

    if-eqz v0, :cond_0

    goto/16 :goto_0

    .line 641
    :cond_0
    new-instance v0, Landroid/widget/ScrollView;

    invoke-direct {v0, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    .line 642
    new-instance v1, Landroid/widget/TextView;

    invoke-direct {v1, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    .line 643
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    const/high16 v2, 0x41600000    # 14.0f

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setTextSize(F)V

    .line 644
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    const/high16 v2, 0x41c00000    # 24.0f

    invoke-direct {p0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v3

    const/high16 v4, 0x41200000    # 10.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v4

    invoke-direct {p0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v2

    const/high16 v5, 0x41400000    # 12.0f

    invoke-direct {p0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v5

    invoke-virtual {v1, v3, v4, v2, v5}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 645
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7FallbackMessage()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 646
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    invoke-virtual {v0, v1}, Landroid/widget/ScrollView;->addView(Landroid/view/View;)V

    .line 647
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 648
    const-string v2, "JSR \u5df2\u5207\u6362\u5230 CPU"

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 649
    invoke-virtual {v1, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda40;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda40;-><init>(Lcom/prismraw/camera/MainActivity;)V

    .line 650
    const-string v2, "\u77e5\u9053\u4e86"

    invoke-virtual {v0, v2, v1}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 651
    const-string v1, "\u590d\u5236\u8bca\u65ad"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda41;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda41;-><init>(Lcom/prismraw/camera/MainActivity;)V

    .line 652
    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setOnCancelListener(Landroid/content/DialogInterface$OnCancelListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 653
    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    .line 654
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    new-instance v1, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda42;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda42;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 660
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    invoke-virtual {v0}, Landroid/app/AlertDialog;->show()V

    .line 661
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    const/4 v1, -0x3

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog;->getButton(I)Landroid/widget/Button;

    move-result-object v0

    new-instance v1, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda43;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda43;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 668
    return-void

    .line 640
    :cond_1
    :goto_0
    return-void
.end method

.method private showN7PlatformNotice()V
    .locals 5

    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 1028
    const-string v2, "n7PlatformNoticeShown"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v1

    if-eqz v1, :cond_0

    return-void

    .line 1029
    :cond_0
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 1030
    const-string v3, "Nano"

    invoke-virtual {v1, v3}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 1031
    const-string v3, "\u5408\u6210\u671f\u95f4\u8bf7\u4fdd\u6301\u5e94\u7528\u8fd0\u884c\u3002\u5982\u9047\u5f02\u5e38\u8bf7\u8054\u7cfb\u59dc\u5c27\u8015 18526239392"

    invoke-virtual {v1, v3}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 1032
    const-string v3, "\u77e5\u9053\u4e86"

    const/4 v4, 0x0

    invoke-virtual {v1, v3, v4}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 1033
    invoke-virtual {v1}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v1

    iput-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNotice:Landroid/app/AlertDialog;

    .line 1034
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNotice:Landroid/app/AlertDialog;

    new-instance v3, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda20;

    invoke-direct {v3, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda20;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {v1, v3}, Landroid/app/AlertDialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 1038
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNotice:Landroid/app/AlertDialog;

    invoke-virtual {v1}, Landroid/app/AlertDialog;->show()V

    .line 1039
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const/4 v1, 0x1

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 1040
    return-void
.end method

.method private showN7Problem(ILjava/lang/String;)V
    .locals 3

    .line 598
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v0, :cond_4

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_4

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_4

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7ProblemDialog:Landroid/app/AlertDialog;

    if-eqz v0, :cond_0

    goto :goto_1

    .line 599
    :cond_0
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    .line 600
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->captureModeLabel(I)Ljava/lang/String;

    move-result-object p1

    goto :goto_0

    :cond_1
    const-string p1, "Nano"

    :goto_0
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, " \u63d0\u793a"

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 601
    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string p2, "\u77e5\u9053\u4e86"

    const/4 v0, 0x0

    invoke-virtual {p1, p2, v0}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 602
    iget p2, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {p2}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result p2

    if-eqz p2, :cond_2

    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v0, Lcom/prismraw/camera/MainActivity$N7State;->CAPTURING:Lcom/prismraw/camera/MainActivity$N7State;

    if-eq p2, v0, :cond_2

    .line 603
    new-instance p2, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda14;

    invoke-direct {p2, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda14;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string v0, "\u5207\u6362\u5355\u5e27 DNG"

    invoke-virtual {p1, v0, p2}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    .line 604
    :cond_2
    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object p1

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7ProblemDialog:Landroid/app/AlertDialog;

    .line 605
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7ProblemDialog:Landroid/app/AlertDialog;

    new-instance p2, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda15;

    invoke-direct {p2, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda15;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 609
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNotice:Landroid/app/AlertDialog;

    if-eqz p1, :cond_3

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNotice:Landroid/app/AlertDialog;

    invoke-virtual {p1}, Landroid/app/AlertDialog;->dismiss()V

    .line 610
    :cond_3
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7ProblemDialog:Landroid/app/AlertDialog;

    invoke-virtual {p1}, Landroid/app/AlertDialog;->show()V

    .line 611
    return-void

    .line 598
    :cond_4
    :goto_1
    return-void
.end method

.method private showN7Processing(Ljava/lang/String;II)V
    .locals 1

    .line 721
    sget-object v0, Lcom/prismraw/camera/MainActivity$N7State;->PROCESSING:Lcom/prismraw/camera/MainActivity$N7State;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    .line 722
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7Fill:Landroid/graphics/drawable/ClipDrawable;

    if-nez p3, :cond_0

    const/4 p2, 0x0

    goto :goto_0

    :cond_0
    mul-int/lit16 p2, p2, 0x2710

    div-int/2addr p2, p3

    :goto_0
    invoke-virtual {v0, p2}, Landroid/graphics/drawable/ClipDrawable;->setLevel(I)Z

    .line 723
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "\uff08\u8ba1\u7b97\u4e2d\u53ef\u62cd\u6444\u5355\u5e27\u666e\u901aDNG\uff09"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 724
    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    invoke-virtual {p2, p1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 725
    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->n7Bar:Landroid/widget/Button;

    invoke-virtual {p2, p1}, Landroid/widget/Button;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 726
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    .line 727
    return-void
.end method

.method private showNightNotice(Ljava/lang/String;)V
    .locals 1

    .line 948
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v0, :cond_2

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_2

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 949
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->nightNotice:Landroid/widget/Toast;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->nightNotice:Landroid/widget/Toast;

    invoke-virtual {v0}, Landroid/widget/Toast;->cancel()V

    .line 950
    :cond_1
    const/4 v0, 0x0

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->nightNotice:Landroid/widget/Toast;

    .line 951
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->nightNotice:Landroid/widget/Toast;

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 952
    return-void

    .line 948
    :cond_2
    :goto_0
    return-void
.end method

.method private showRenderError()V
    .locals 3

    .line 52
    const-string v0, "renderStatus"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 53
    const/4 v1, 0x0

    const-string v2, "error"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 54
    if-eqz v1, :cond_0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0, v2}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    const/4 v0, 0x1

    invoke-static {p0, v1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    .line 55
    :cond_0
    return-void
.end method

.method private showSensorOutputs()V
    .locals 7
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->outputs(Lcom/prismraw/camera/MainActivity;)Z
    move-result v0
    if-eqz v0, :original_menu
    return-void
    :original_menu


    .line 875
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    iget v1, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    invoke-virtual {v0, v1}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 876
    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->sensorOutputs(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/util/List;

    move-result-object v1

    .line 877
    invoke-interface {v1}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v2

    new-instance v3, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda0;

    invoke-direct {v3}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda0;-><init>()V

    invoke-interface {v2, v3}, Ljava/util/stream/Stream;->map(Ljava/util/function/Function;)Ljava/util/stream/Stream;

    move-result-object v2

    new-instance v3, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda1;

    invoke-direct {v3}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda1;-><init>()V

    invoke-interface {v2, v3}, Ljava/util/stream/Stream;->toArray(Ljava/util/function/IntFunction;)[Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [Ljava/lang/String;

    .line 878
    nop

    .line 879
    const/4 v3, 0x0

    move v4, v3

    :goto_0
    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v5

    if-ge v3, v5, :cond_1

    invoke-interface {v1, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v5, v5, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    iget-object v6, p0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v6, v6, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_0

    move v4, v3

    :cond_0
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 880
    :cond_1
    new-instance v3, Landroid/app/AlertDialog$Builder;

    invoke-direct {v3, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v5, "\u4f20\u611f\u5668\u8f93\u51fa"

    invoke-virtual {v3, v5}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v3

    new-instance v5, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda2;

    invoke-direct {v5, p0, v0, v1}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda2;-><init>(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/CameraEngine$Lens;Ljava/util/List;)V

    .line 881
    invoke-virtual {v3, v2, v4, v5}, Landroid/app/AlertDialog$Builder;->setSingleChoiceItems([Ljava/lang/CharSequence;ILandroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    new-instance v2, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda3;

    invoke-direct {v2, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda3;-><init>(Lcom/prismraw/camera/MainActivity;)V

    .line 887
    const-string v3, "\u5bfc\u5165\u955c\u5934\u914d\u7f6e"

    invoke-virtual {v1, v3, v2}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    new-instance v2, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda4;

    invoke-direct {v2, p0, v0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda4;-><init>(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/CameraEngine$Lens;)V

    .line 888
    const-string v0, "\u5382\u5546\u63a5\u53e3"

    invoke-virtual {v1, v0, v2}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 889
    const-string v1, "\u5173\u95ed"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 890
    return-void
.end method

.method private showSettings()V
    .locals 1

    .line 1068
    const-string v0, "settings"

    invoke-static {p0, v0}, Lcom/prismraw/camera/Ui;->navigate(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method private showVendorKeys(Lcom/prismraw/camera/CameraEngine$Lens;)V
    .locals 5

    .line 918
    new-instance v0, Ljava/util/TreeSet;

    invoke-direct {v0}, Ljava/util/TreeSet;-><init>()V

    new-instance v1, Ljava/util/TreeSet;

    invoke-direct {v1}, Ljava/util/TreeSet;-><init>()V

    .line 919
    nop

    :goto_0
    if-eqz p1, :cond_0

    .line 920
    iget-object v2, p1, Lcom/prismraw/camera/CameraEngine$Lens;->vendorRequestKeys:Ljava/util/Set;

    invoke-virtual {v0, v2}, Ljava/util/TreeSet;->addAll(Ljava/util/Collection;)Z

    iget-object v2, p1, Lcom/prismraw/camera/CameraEngine$Lens;->vendorSessionKeys:Ljava/util/Set;

    invoke-virtual {v1, v2}, Ljava/util/TreeSet;->addAll(Ljava/util/Collection;)Z

    .line 919
    iget-object p1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto :goto_0

    .line 922
    :cond_0
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    .line 923
    invoke-virtual {v0}, Ljava/util/TreeSet;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_1
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_2

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    invoke-virtual {v1, v3}, Ljava/util/TreeSet;->contains(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1

    const-string v4, "[\u4f1a\u8bdd] "

    goto :goto_2

    :cond_1
    const-string v4, "[\u8bf7\u6c42] "

    :goto_2
    invoke-virtual {p1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const/16 v4, 0xa

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    goto :goto_1

    .line 924
    :cond_2
    invoke-virtual {v0}, Ljava/util/TreeSet;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_3

    const-string v0, "\u7cfb\u7edf\u672a\u516c\u5f00\u5382\u5546\u8bf7\u6c42\u952e"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 925
    :cond_3
    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/16 v0, 0xc

    const v1, -0xc0b11

    invoke-direct {p0, p1, v0, v1}, Lcom/prismraw/camera/MainActivity;->text(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setTextIsSelectable(Z)V

    const/high16 v0, 0x41800000    # 16.0f

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v1

    const/high16 v2, 0x41400000    # 12.0f

    invoke-direct {p0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v3

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v0

    invoke-direct {p0, v2}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v2

    invoke-virtual {p1, v1, v3, v0, v2}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 926
    new-instance v0, Landroid/widget/ScrollView;

    invoke-direct {v0, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    invoke-virtual {v0, p1}, Landroid/widget/ScrollView;->addView(Landroid/view/View;)V

    .line 927
    new-instance p1, Landroid/app/AlertDialog$Builder;

    invoke-direct {p1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v1, "\u5382\u5546\u63a5\u53e3"

    invoke-virtual {p1, v1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance v0, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda47;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda47;-><init>(Lcom/prismraw/camera/MainActivity;)V

    .line 928
    const-string v1, "\u590d\u5236\u955c\u5934\u8bca\u65ad"

    invoke-virtual {p1, v1, v0}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 934
    const-string v0, "\u5173\u95ed"

    const/4 v1, 0x0

    invoke-virtual {p1, v0, v1}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 935
    return-void
.end method

.method private shutterFeedback(Landroid/view/View;)V
    .locals 3

    .line 827
    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "haptic"

    const/4 v2, 0x1

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 828
    const/4 v0, 0x6

    invoke-virtual {p1, v0}, Landroid/view/View;->performHapticFeedback(I)Z

    .line 830
    :cond_0
    return-void
.end method

.method private shutterPressed(Landroid/view/View;)V
    .locals 6

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->powerShotMode()I
    move-result v0

    invoke-static {p0, v0}, Lcom/prismraw/camera/FirstRun;->hold(Landroid/app/Activity;I)Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 751
    :cond_0
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->hold(Lcom/prismraw/camera/MainActivity;)Z
    move-result v0
    if-eqz v0, :shutter_allowed
    return-void
    :shutter_allowed

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/4 v1, 0x7

    if-ne v0, v1, :cond_2

    .line 752
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->nightCameraReady()Z

    move-result v0

    if-nez v0, :cond_1

    return-void

    .line 753
    :cond_1
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->shutterFeedback(Landroid/view/View;)V

    .line 754
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    new-instance v0, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda45;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda45;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-virtual {p1, v0}, Lcom/prismraw/camera/CameraEngine;->captureNight(Ljava/util/function/Consumer;)V

    .line 755
    return-void

    .line 757
    :cond_2
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v0}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v0

    if-eqz v0, :cond_5

    .line 758
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    if-eq v0, v1, :cond_4

    .line 759
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v0, :cond_3

    const/4 v0, 0x0

    goto :goto_0

    :cond_3
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraUnavailableMessage:Ljava/lang/String;

    goto :goto_0

    :cond_4
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7ControlProblem()Ljava/lang/String;

    move-result-object v0

    .line 760
    :goto_0
    if-eqz v0, :cond_5

    .line 761
    iget p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/MainActivity;->showN7Problem(ILjava/lang/String;)V

    .line 762
    return-void

    .line 765
    :cond_5
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v0, :cond_c

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v0, :cond_c

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->CAPTURING:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v0, v1, :cond_6

    goto/16 :goto_2

    .line 766
    :cond_6
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v0}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_8

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v2, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v0, v2, :cond_8

    .line 767
    sget-object v0, Lcom/prismraw/camera/MainActivity$N7State;->CAPTURING:Lcom/prismraw/camera/MainActivity$N7State;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    .line 768
    iput v1, p0, Lcom/prismraw/camera/MainActivity;->n7Captured:I

    .line 769
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    .line 770
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v2

    .line 771
    const-string v4, "preferences"

    invoke-virtual {p0, v4, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v4

    const-string v5, "n7Deghost"

    invoke-interface {v4, v5, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v1

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7FrameCount()I

    move-result v4

    .line 770
    iget v5, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v5}, Lcom/prismraw/camera/NightNet;->isNight(I)Z

    move-result v5

    iput-boolean v5, v0, Lcom/prismraw/camera/CameraEngine;->night602:Z

    if-eqz v5, :cond_7

    const/4 v1, 0x0

    :cond_7
    invoke-virtual {v0, v2, v3, v1, v4}, Lcom/prismraw/camera/CameraEngine;->captureN7(JZI)V

    .line 772
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->shutterFeedback(Landroid/view/View;)V

    .line 773
    return-void

    .line 775
    :cond_8
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->shutterFeedback(Landroid/view/View;)V

    .line 776
    iget p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/16 v0, 0x9

    if-ne p1, v0, :cond_9

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Lcom/prismraw/camera/CameraEngine;->captureVivoHdr(Z)V

    goto :goto_1

    .line 778
    :cond_9
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->activeSingleStyle()I

    move-result p1

    .line 779
    invoke-static {p1}, Lcom/prismraw/camera/CaptureStyles;->instantPreset(I)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_b

    .line 780
    invoke-static {p0}, Lcom/prismraw/camera/InstantService;->busy(Landroid/content/Context;)Z

    move-result v0

    if-eqz v0, :cond_a

    .line 781
    const-string p1, "\u4e00\u77ac\u6b63\u5728\u5904\u7406"

    invoke-static {p0, p1, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 782
    return-void

    .line 784
    :cond_a
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->instantExposure:Lcom/prismraw/camera/InstantExposurePreview;

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/InstantExposurePreview;->capture(Landroid/view/TextureView;)V

    .line 786
    :cond_b
    # Single-frame path only, after normal readiness, feedback and instant-style checks.
    invoke-static {p0}, Lcom/prismraw/camera/FlashPanel;->mainShutter(Lcom/prismraw/camera/MainActivity;)Z
    move-result v0
    if-nez v0, :goto_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    new-instance v1, Lcom/prismraw/camera/CaptureStyles$Shot;

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->filmStock:I

    invoke-static {p0}, Lcom/prismraw/camera/CaptureStyles;->jtlProfile(Landroid/app/Activity;)Ljava/lang/String;

    move-result-object v3

    invoke-direct {v1, p1, v2, v3}, Lcom/prismraw/camera/CaptureStyles$Shot;-><init>(IILjava/lang/String;)V

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine;->capture(Lcom/prismraw/camera/CaptureStyles$Shot;)V

    .line 788
    :goto_1
    return-void

    .line 765
    :cond_c
    :goto_2
    return-void
.end method

.method private startCamera()V
    .locals 6

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

    if-eqz v0, :cond_0

    return-void

    .line 242
    :cond_0
    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraStartRequested:Z

    .line 243
    iget-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v1, :cond_8

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->hasWindowFocus()Z

    move-result v1

    if-eqz v1, :cond_8

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    if-eqz v1, :cond_8

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    invoke-virtual {v1}, Landroid/view/TextureView;->isAvailable()Z

    move-result v1

    if-eqz v1, :cond_8

    const-string v1, "android.permission.CAMERA"

    invoke-virtual {p0, v1}, Lcom/prismraw/camera/MainActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v1

    if-eqz v1, :cond_1

    goto/16 :goto_4

    .line 244
    :cond_1
    const/4 v1, 0x1

    iput-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->cameraStartRequested:Z

    .line 245
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->clearFocusMark()V

    .line 246
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->rawViewfinder:Landroid/widget/ImageView;

    const/4 v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setImageDrawable(Landroid/graphics/drawable/Drawable;)V

    .line 247
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->rawViewfinder:Landroid/widget/ImageView;

    const/16 v3, 0x8

    invoke-virtual {v2, v3}, Landroid/widget/ImageView;->setVisibility(I)V

    .line 248
    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    .line 249
    const-string v2, "\u6b63\u5728\u8fde\u63a5\u76f8\u673a\uff0c\u8bf7\u7a0d\u540e\u518d\u8bd5"

    iput-object v2, p0, Lcom/prismraw/camera/MainActivity;->cameraUnavailableMessage:Ljava/lang/String;

    .line 250
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    .line 252
    :try_start_0
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v2, :cond_2

    iget-boolean v3, v2, Lcom/prismraw/camera/CameraEngine;->safeModeLensEnumeration:Z

    invoke-static {p0}, Lcom/prismraw/camera/CameraSafeMode;->enabled(Landroid/content/Context;)Z

    move-result v4

    if-eq v3, v4, :cond_5

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->recreate()V

    return-void

    .line 253
    :cond_2
    new-instance v2, Lcom/prismraw/camera/CameraEngine;

    invoke-direct {v2, p0, p0}, Lcom/prismraw/camera/CameraEngine;-><init>(Landroid/content/Context;Lcom/prismraw/camera/CameraEngine$Listener;)V

    iput-object v2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    .line 254
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->connect(Lcom/prismraw/camera/MainActivity;)I
    move-result v2

    iput v2, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    .line 255
    const-string v2, "preferences"

    invoke-virtual {p0, v2, v0}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v2

    const-string v3, "lastCameraId"

    const-string v4, ""

    invoke-interface {v2, v3, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 256
    move v3, v0

    :goto_0
    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v4, v4, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v4}, Ljava/util/ArrayList;->size()I

    move-result v4

    if-ge v3, v4, :cond_4

    .line 257
    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v4, v4, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v4, v3}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v4, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_3

    .line 258
    iput v3, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    .line 259
    goto :goto_1

    .line 256
    :cond_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 262
    :cond_4
    :goto_1
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->buildLenses()V

    .line 264
    :cond_5
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v2}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_6

    .line 265
    const-string v1, "\u7cfb\u7edf\u6ca1\u6709\u5f00\u653e\u53ef\u7528\u7684 RAW \u955c\u5934"

    .line 266
    invoke-virtual {p0, v1, v0}, Lcom/prismraw/camera/MainActivity;->state(Ljava/lang/String;Z)V

    .line 267
    invoke-virtual {p0, v1}, Lcom/prismraw/camera/MainActivity;->cameraOpenFailed(Ljava/lang/String;)V

    .line 268
    return-void

    .line 270
    :cond_6
    iget v2, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v3}, Ljava/util/ArrayList;->size()I

    move-result v3

    sub-int/2addr v3, v1

    invoke-static {v2, v3}, Ljava/lang/Math;->min(II)I

    move-result v1

    iput v1, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    invoke-virtual {v1, v2}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraEngine$Lens;

    iput-object v1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->plan(Lcom/prismraw/camera/MainActivity;)I
    move-result v1
    if-ltz v1, :goto_3
    if-gtz v1, :output_ready


    .line 271
    iget v1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v1}, Lcom/prismraw/camera/MainActivity;->usesBurstOutput(I)Z

    move-result v1

    if-eqz v1, :cond_7

    sget-object v1, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    goto :goto_2

    :cond_7
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-direct {p0, v1}, Lcom/prismraw/camera/MainActivity;->preferredOutput(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;

    move-result-object v1

    .line 272
    :goto_2
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-direct {p0, v2}, Lcom/prismraw/camera/MainActivity;->sensorOutputs(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/util/List;

    move-result-object v2

    .line 273
    invoke-interface {v2}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v3

    new-instance v4, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda10;

    invoke-direct {v4, v1}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda10;-><init>(Ljava/lang/String;)V

    invoke-interface {v3, v4}, Ljava/util/stream/Stream;->filter(Ljava/util/function/Predicate;)Ljava/util/stream/Stream;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/stream/Stream;->findFirst()Ljava/util/Optional;

    move-result-object v1

    invoke-interface {v2, v0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraCatalog$Output;

    invoke-virtual {v1, v2}, Ljava/util/Optional;->orElse(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraCatalog$Output;

    iput-object v1, p0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;
    :output_ready


    .line 274
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->deviceDegrees:I

    iput v2, v1, Lcom/prismraw/camera/CameraEngine;->deviceDegrees:I

    .line 275
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    invoke-virtual {v3}, Landroid/view/TextureView;->getSurfaceTexture()Landroid/graphics/SurfaceTexture;

    move-result-object v3

    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

    iget v5, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v5}, Lcom/prismraw/camera/MainActivity;->usesBurstOutput(I)Z

    move-result v5

    invoke-virtual {v1, v2, v3, v4, v5}, Lcom/prismraw/camera/CameraEngine;->open(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/graphics/SurfaceTexture;Lcom/prismraw/camera/CameraCatalog$Output;Z)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 280
    goto :goto_3

    .line 276
    :catch_0
    move-exception v1

    .line 277
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u521d\u59cb\u5316\u5931\u8d25\uff1a"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 278
    invoke-virtual {p0, v1, v0}, Lcom/prismraw/camera/MainActivity;->state(Ljava/lang/String;Z)V

    .line 279
    invoke-virtual {p0, v1}, Lcom/prismraw/camera/MainActivity;->cameraOpenFailed(Ljava/lang/String;)V

    .line 281
    :goto_3
    return-void

    .line 243
    :cond_8
    :goto_4
    return-void
.end method

.method private startCameraIfNeeded()V
    .locals 1

    .line 240
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraStartRequested:Z

    if-nez v0, :cond_0

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCamera()V

    :cond_0
    return-void
.end method

.method private syncStylePreview()V
    .locals 2

    .line 818
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->activeSingleStyle()I

    move-result v0

    .line 819
    iget-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v1, :cond_2

    iget v1, p0, Lcom/prismraw/camera/MainActivity;->previewStyle:I

    if-ne v0, v1, :cond_0

    goto :goto_0

    .line 820
    :cond_0
    iput v0, p0, Lcom/prismraw/camera/MainActivity;->previewStyle:I

    .line 821
    invoke-static {v0}, Lcom/prismraw/camera/CaptureStyles;->instantPreset(I)Ljava/lang/String;

    move-result-object v0

    .line 822
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->refreshInstantWhiteBalance()V

    .line 823
    if-eqz v0, :cond_1

    invoke-static {p0, v0}, Lcom/prismraw/camera/InstantNpuRuntime;->warm(Landroid/content/Context;Ljava/lang/String;)V

    .line 824
    :cond_1
    return-void

    .line 819
    :cond_2
    :goto_0
    return-void
.end method

.method private text(Ljava/lang/String;II)Landroid/widget/TextView;
    .locals 1

    .line 116
    new-instance v0, Landroid/widget/TextView;

    invoke-direct {v0, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {v0, p3}, Landroid/widget/TextView;->setTextColor(I)V

    int-to-float p1, p2

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setTextSize(F)V

    const/16 p1, 0x10

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setGravity(I)V

    const-string p1, "tnum"

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setFontFeatureSettings(Ljava/lang/String;)V

    return-object v0
.end method

.method private timeLabel(J)Ljava/lang/String;
    .locals 4

    .line 524
    long-to-double p1, p1

    const-wide v0, 0x41cdcd6500000000L    # 1.0E9

    div-double/2addr p1, v0

    const-wide/high16 v0, 0x3ff0000000000000L    # 1.0

    cmpl-double v2, p1, v0

    if-ltz v2, :cond_0

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p1, p2}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p1

    filled-new-array {p1}, [Ljava/lang/Object;

    move-result-object p1

    const-string p2, "%.1f s"

    invoke-static {v0, p2, p1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    goto :goto_0

    :cond_0
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "1/"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    div-double/2addr v0, p1

    invoke-static {v0, v1}, Ljava/lang/Math;->round(D)J

    move-result-wide p1

    const-wide/16 v0, 0x1

    invoke-static {v0, v1, p1, p2}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p1

    invoke-virtual {v2, p1, p2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " s"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_0
    return-object p1
.end method

.method private toggleN7()V
    .locals 2

    .line 564
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->PROCESSING:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v0, v1, :cond_0

    .line 565
    const-string v0, "\u4e0a\u4e00\u7ec4\u6b63\u5728\u5408\u6210\uff0c\u53ef\u4ee5\u7ee7\u7eed\u62cd\u6444\u5355\u5e27 DNG\u3002"

    goto :goto_0

    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7ControlProblem()Ljava/lang/String;

    move-result-object v0

    .line 566
    :goto_0
    if-eqz v0, :cond_1

    .line 567
    iget v1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-direct {p0, v1, v0}, Lcom/prismraw/camera/MainActivity;->showN7Problem(ILjava/lang/String;)V

    .line 568
    return-void

    .line 570
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v0, v1, :cond_2

    .line 571
    sget-object v0, Lcom/prismraw/camera/MainActivity$N7State;->IDLE:Lcom/prismraw/camera/MainActivity$N7State;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    goto :goto_1

    .line 573
    :cond_2
    sget-object v0, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    .line 574
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->prewarmN7()V

    .line 576
    :goto_1
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    .line 577
    return-void
.end method

.method private toggleParameter(Ljava/lang/String;)V
    .locals 3

    .line 539
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v0, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    if-nez v0, :cond_0

    goto :goto_2

    :cond_0
    const/4 v0, 0x1

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->setDrawer(Z)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    invoke-virtual {v1}, Landroid/widget/LinearLayout;->getVisibility()I

    move-result v1

    const/4 v2, 0x0

    if-nez v1, :cond_1

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    goto :goto_0

    :cond_1
    move v0, v2

    :goto_0
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->selectParameter(Ljava/lang/String;)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    if-eqz v0, :cond_2

    const/16 v1, 0x8

    goto :goto_1

    :cond_2
    move v1, v2

    :goto_1
    invoke-virtual {p1, v1}, Landroid/widget/LinearLayout;->setVisibility(I)V

    if-eqz v0, :cond_3

    invoke-direct {p0, v2}, Lcom/prismraw/camera/MainActivity;->setDrawer(Z)V

    :cond_3
    :goto_2
    return-void
.end method

.method private toggleWhiteBalance()V
    .locals 5

    .line 538
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v0, :cond_3

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-nez v0, :cond_0

    goto :goto_1

    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->activeSingleStyle()I

    move-result v0

    invoke-static {v0}, Lcom/prismraw/camera/CaptureStyles;->instantPreset(I)Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x1

    if-eqz v0, :cond_1

    const-string v0, "processing"

    const/4 v2, 0x0

    invoke-virtual {p0, v0, v2}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v3

    const-string v4, "instant5000K"

    invoke-interface {v3, v4, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v3

    invoke-virtual {p0, v0, v2}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    xor-int/2addr v1, v3

    invoke-interface {v0, v4, v1}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->refreshInstantWhiteBalance()V

    return-void

    :cond_1
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->whiteLocked:Z

    xor-int/2addr v0, v1

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->whiteLocked:Z

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->whiteLocked:Z

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/CameraEngine;->lockAwb(Z)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->wbButton:Landroid/widget/Button;

    iget-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->whiteLocked:Z

    if-eqz v1, :cond_2

    const-string v1, "WB \u9501\u5b9a"

    goto :goto_0

    :cond_2
    const-string v1, "AWB"

    :goto_0
    invoke-virtual {v0, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    :cond_3
    :goto_1
    return-void
.end method

.method private touchPreview(Landroid/view/View;Landroid/view/MotionEvent;)Z
    .locals 7

    .line 468
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getActionMasked()I

    move-result v0

    const/4 v1, 0x0

    const/4 v2, 0x1

    packed-switch v0, :pswitch_data_0

    :pswitch_0
    goto/16 :goto_1

    .line 476
    :pswitch_1
    iput-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->singlePreviewTouch:Z

    .line 477
    goto/16 :goto_1

    .line 479
    :pswitch_2
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->singlePreviewTouch:Z

    if-nez v0, :cond_0

    goto/16 :goto_1

    .line 480
    :cond_0
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getX()F

    move-result v0

    iget v3, p0, Lcom/prismraw/camera/MainActivity;->touchX:F

    sub-float/2addr v0, v3

    invoke-virtual {p2}, Landroid/view/MotionEvent;->getY()F

    move-result v3

    iget v4, p0, Lcom/prismraw/camera/MainActivity;->touchY:F

    sub-float/2addr v3, v4

    .line 481
    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v4

    const/high16 v5, 0x42400000    # 48.0f

    invoke-direct {p0, v5}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v5

    int-to-float v5, v5

    cmpl-float v4, v4, v5

    const/4 v5, 0x0

    if-lez v4, :cond_2

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v4

    invoke-static {v0}, Ljava/lang/Math;->abs(F)F

    move-result v6

    cmpl-float v4, v4, v6

    if-lez v4, :cond_2

    cmpg-float p1, v3, v5

    if-gez p1, :cond_1

    move v1, v2

    :cond_1
    invoke-direct {p0, v1}, Lcom/prismraw/camera/MainActivity;->setDrawer(Z)V

    goto :goto_1

    .line 482
    :cond_2
    invoke-static {v0}, Ljava/lang/Math;->abs(F)F

    move-result v1

    const/high16 v4, 0x42800000    # 64.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v4

    int-to-float v4, v4

    cmpl-float v1, v1, v4

    if-lez v1, :cond_4

    invoke-static {v0}, Ljava/lang/Math;->abs(F)F

    move-result v1

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v4

    cmpl-float v1, v1, v4

    if-lez v1, :cond_4

    cmpg-float p1, v0, v5

    if-gez p1, :cond_3

    move p1, v2

    goto :goto_0

    :cond_3
    const/4 p1, -0x1

    :goto_0
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->cycleLens(I)V

    goto :goto_1

    .line 483
    :cond_4
    float-to-double v0, v0

    float-to-double v3, v3

    invoke-static {v0, v1, v3, v4}, Ljava/lang/Math;->hypot(DD)D

    move-result-wide v0

    const/high16 v3, 0x41400000    # 12.0f

    invoke-direct {p0, v3}, Lcom/prismraw/camera/MainActivity;->dp(F)I

    move-result v3

    int-to-double v3, v3

    cmpg-double v0, v0, v3

    if-gez v0, :cond_5

    .line 484
    new-instance v0, Landroid/graphics/PointF;

    invoke-virtual {p2}, Landroid/view/MotionEvent;->getX()F

    move-result v1

    invoke-virtual {p2}, Landroid/view/MotionEvent;->getY()F

    move-result p2

    invoke-direct {v0, v1, p2}, Landroid/graphics/PointF;-><init>(FF)V

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->previewClick:Landroid/graphics/PointF;

    .line 485
    invoke-virtual {p1}, Landroid/view/View;->performClick()Z

    .line 486
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->previewClick:Landroid/graphics/PointF;

    goto :goto_1

    .line 470
    :pswitch_3
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getX()F

    move-result p1

    iput p1, p0, Lcom/prismraw/camera/MainActivity;->touchX:F

    .line 471
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getY()F

    move-result p1

    iput p1, p0, Lcom/prismraw/camera/MainActivity;->touchY:F

    .line 472
    iput-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->singlePreviewTouch:Z

    .line 473
    nop

    .line 490
    :cond_5
    :goto_1
    return v2

    nop

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_3
        :pswitch_2
        :pswitch_0
        :pswitch_1
        :pswitch_0
        :pswitch_1
    .end packed-switch
.end method

.method private transformPreview()V
    .locals 8

    .line 459
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    invoke-virtual {v0}, Landroid/view/TextureView;->getWidth()I

    move-result v0

    int-to-float v0, v0

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    invoke-virtual {v1}, Landroid/view/TextureView;->getHeight()I

    move-result v1

    int-to-float v1, v1

    .line 460
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->previewSize:Landroid/util/Size;

    if-eqz v2, :cond_3

    const/4 v2, 0x0

    cmpg-float v3, v0, v2

    if-lez v3, :cond_3

    cmpg-float v3, v1, v2

    if-gtz v3, :cond_0

    goto :goto_2

    .line 461
    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->sensorRotated()Z

    move-result v3

    .line 462
    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->previewSize:Landroid/util/Size;

    if-eqz v3, :cond_1

    invoke-virtual {v4}, Landroid/util/Size;->getHeight()I

    move-result v4

    goto :goto_0

    :cond_1
    invoke-virtual {v4}, Landroid/util/Size;->getWidth()I

    move-result v4

    :goto_0
    int-to-float v4, v4

    if-eqz v3, :cond_2

    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->previewSize:Landroid/util/Size;

    invoke-virtual {v3}, Landroid/util/Size;->getWidth()I

    move-result v3

    goto :goto_1

    :cond_2
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->previewSize:Landroid/util/Size;

    invoke-virtual {v3}, Landroid/util/Size;->getHeight()I

    move-result v3

    :goto_1
    int-to-float v3, v3

    .line 463
    div-float v5, v0, v4

    div-float v6, v1, v3

    invoke-static {v5, v6}, Ljava/lang/Math;->max(FF)F

    move-result v5

    .line 464
    new-instance v6, Landroid/graphics/Matrix;

    invoke-direct {v6}, Landroid/graphics/Matrix;-><init>()V

    mul-float/2addr v4, v5

    div-float/2addr v4, v0

    mul-float/2addr v3, v5

    div-float/2addr v3, v1

    const/high16 v5, 0x40000000    # 2.0f

    div-float v7, v0, v5

    div-float v5, v1, v5

    invoke-virtual {v6, v4, v3, v7, v5}, Landroid/graphics/Matrix;->setScale(FFFF)V

    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    invoke-virtual {v3, v6}, Landroid/view/TextureView;->setTransform(Landroid/graphics/Matrix;)V

    .line 465
    iget-object v3, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    iget-object v3, v3, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    invoke-virtual {v3, v2, v2, v0, v1}, Landroid/graphics/RectF;->set(FFFF)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    invoke-virtual {v0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->invalidate()V

    .line 466
    return-void

    .line 460
    :cond_3
    :goto_2
    return-void
.end method

.method private updateMode()V
    .locals 4

    .line 1048
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/16 v1, 0xb

    if-ne v0, v1, :cond_0

    nop

    :cond_0
    invoke-static {v0}, Lcom/prismraw/camera/MainActivity;->captureModeLabel(I)Ljava/lang/String;

    move-result-object v0

    .line 1049
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->rawKey:Landroid/widget/Button;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v3, 0x2

    invoke-virtual {v1, v3}, Landroid/widget/Button;->setMaxLines(I)V

    move-object v3, v0

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "  \u25be"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 1050
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->rawKey:Landroid/widget/Button;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u91c7\u96c6\u6a21\u5f0f\uff0c\u5f53\u524d"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Landroid/widget/Button;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 1051
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    .line 1052
    return-void
.end method

.method private updateStyleKey()V
    .locals 4

    .line 807
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->singleStyle:I

    sparse-switch v0, :sswitch_data_0

    .line 811
    const-string v0, "\u65e0\u6ee4\u955c"

    goto :goto_0

    .line 810
    :sswitch_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "JTL \u00b7 "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\u751f\u52a8"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    goto :goto_0

    .line 809
    :sswitch_1
    const-string v0, "\u7eff\u8272\u9ed1\u767d"

    goto :goto_0

    .line 808
    :sswitch_2
    sget-object v0, Lcom/prismraw/camera/FilmStocks;->NAMES:[Ljava/lang/String;

    iget v1, p0, Lcom/prismraw/camera/MainActivity;->filmStock:I

    aget-object v0, v0, v1

    .line 813
    :goto_0
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u6ee4\u955c\u5e93  \u25b4\n"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 814
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->styleKey:Landroid/widget/Button;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u6ee4\u955c\u5e93\uff0c\u5f53\u524d"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Landroid/widget/Button;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 815
    return-void

    :sswitch_data_0
    .sparse-switch
        0x1 -> :sswitch_2
        0x2 -> :sswitch_1
        0x9 -> :sswitch_0
    .end sparse-switch
.end method

.method private static usesBurstOutput(I)Z
    .locals 1

    .line 937
    invoke-static {p0}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v0

    if-nez v0, :cond_1

    const/16 v0, 0x9

    if-eq p0, v0, :cond_1

    const/4 v0, 0x7

    if-ne p0, v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p0, 0x1

    :goto_1
    return p0
.end method

.method private static usesN7(I)Z
    .locals 1

    .line 941
    const/16 v0, 0xa

    if-eq p0, v0, :cond_1

    const/16 v0, 0xb

    if-ne p0, v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p0, 0x1

    :goto_1
    return p0
.end method


# virtual methods
.method public burstSaved(Landroid/net/Uri;)V
    .locals 1

    .line 560
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v0, :cond_0

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->refreshThumbnail(Landroid/net/Uri;)V

    .line 561
    :cond_0
    return-void
.end method

.method public cameraOpenFailed(Ljava/lang/String;)V
    .locals 1

    .line 402
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v0}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v0

    if-eqz v0, :cond_0

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-direct {p0, v0, p1}, Lcom/prismraw/camera/MainActivity;->showN7Problem(ILjava/lang/String;)V

    .line 403
    :cond_0
    return-void
.end method

.method synthetic lambda$buildLenses$18$com-prismraw-camera-MainActivity(Ljava/lang/Integer;)Z
    .locals 1

    .line 349
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    invoke-virtual {v0, p1}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lcom/prismraw/camera/CameraEngine$Lens;

    iget-boolean p1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->listedOwner:Z

    return p1
.end method

.method synthetic lambda$buildLenses$19$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 364
    invoke-virtual {p1}, Landroid/view/View;->getTag()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->selectLens(I)V

    return-void
.end method

.method synthetic lambda$buildLenses$20$com-prismraw-camera-MainActivity(Ljava/util/List;Landroid/content/DialogInterface;I)V
    .locals 0

    .line 374
    invoke-interface {p2}, Landroid/content/DialogInterface;->dismiss()V

    .line 375
    invoke-interface {p1, p3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->selectLens(I)V

    .line 376
    return-void
.end method

.method synthetic lambda$buildLenses$21$com-prismraw-camera-MainActivity(Ljava/util/List;Ljava/lang/String;Landroid/view/View;)Z
    .locals 6

    .line 368
    invoke-interface {p1}, Ljava/util/List;->size()I

    move-result v0

    new-array v1, v0, [Ljava/lang/String;

    .line 369
    const/4 v2, 0x0

    :goto_0
    if-ge v2, v0, :cond_0

    .line 370
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "\u76f8\u673a "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v4, v4, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-interface {p1, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    invoke-virtual {v5}, Ljava/lang/Integer;->intValue()I

    move-result v5

    invoke-virtual {v4, v5}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v4}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    aput-object v3, v1, v2

    .line 369
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 372
    :cond_0
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v2, " \u00b7 \u76f8\u673a\u5165\u53e3"

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p2

    .line 373
    invoke-virtual {p3}, Landroid/view/View;->getTag()Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Ljava/lang/Integer;

    invoke-virtual {p3}, Ljava/lang/Integer;->intValue()I

    move-result p3

    invoke-static {p3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p3

    invoke-interface {p1, p3}, Ljava/util/List;->indexOf(Ljava/lang/Object;)I

    move-result p3

    new-instance v0, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda18;

    invoke-direct {v0, p0, p1}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda18;-><init>(Lcom/prismraw/camera/MainActivity;Ljava/util/List;)V

    invoke-virtual {p2, v1, p3, v0}, Landroid/app/AlertDialog$Builder;->setSingleChoiceItems([Ljava/lang/CharSequence;ILandroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 376
    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 377
    const/4 p1, 0x1

    return p1
.end method

.method synthetic lambda$buildUi$0$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 125
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showCaptureMenu()V

    return-void
.end method

.method synthetic lambda$buildUi$1$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 132
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    invoke-virtual {p1}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->toggle()V

    return-void
.end method

.method synthetic lambda$buildUi$10$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 183
    const-string p1, "FOCUS"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->toggleParameter(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$buildUi$11$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 184
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->toggleWhiteBalance()V

    return-void
.end method

.method synthetic lambda$buildUi$12$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 190
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->toggleN7()V

    return-void
.end method

.method synthetic lambda$buildUi$13$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 201
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showGallery()V

    return-void
.end method

.method synthetic lambda$buildUi$14$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 2

    .line 218
    iget p1, p0, Lcom/prismraw/camera/MainActivity;->singleStyle:I

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->filmStock:I

    new-instance v1, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda48;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda48;-><init>(Lcom/prismraw/camera/MainActivity;)V

    invoke-static {p0, p1, v0, v1}, Lcom/prismraw/camera/CaptureStyles;->show(Landroid/app/Activity;IILcom/prismraw/camera/CaptureStyles$Selection;)V

    return-void
.end method

.method synthetic lambda$buildUi$2$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 136
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showSettings()V

    return-void
.end method

.method synthetic lambda$buildUi$3$com-prismraw-camera-MainActivity(Landroid/view/View;IIIIIIII)V
    .locals 0

    .line 149
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->layoutFinder()V

    return-void
.end method

.method synthetic lambda$buildUi$4$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 1

    .line 159
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->previewClick:Landroid/graphics/PointF;

    .line 160
    if-nez p1, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    iget-object p1, p1, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    invoke-virtual {p1}, Landroid/graphics/RectF;->centerX()F

    move-result p1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    iget-object v0, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    invoke-virtual {v0}, Landroid/graphics/RectF;->centerY()F

    move-result v0

    invoke-direct {p0, p1, v0}, Lcom/prismraw/camera/MainActivity;->focusPreview(FF)V

    goto :goto_0

    .line 161
    :cond_0
    iget v0, p1, Landroid/graphics/PointF;->x:F

    iget p1, p1, Landroid/graphics/PointF;->y:F

    invoke-direct {p0, v0, p1}, Lcom/prismraw/camera/MainActivity;->focusPreview(FF)V

    .line 162
    :goto_0
    return-void
.end method

.method synthetic lambda$buildUi$5$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 176
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->resetAutomatic()V

    return-void
.end method

.method synthetic lambda$buildUi$6$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 177
    const/4 p1, 0x0

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->setDrawer(Z)V

    return-void
.end method

.method synthetic lambda$buildUi$7$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 182
    const-string p1, "EV"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->toggleParameter(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$buildUi$8$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 182
    const-string p1, "ISO"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->toggleParameter(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$buildUi$9$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 0

    .line 183
    const-string p1, "TIME"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->toggleParameter(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$focusPreview$22$com-prismraw-camera-MainActivity(IFFLjava/lang/Boolean;)V
    .locals 6

    .line 515
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->focusTapVersion:I

    if-ne p1, v0, :cond_1

    iget-boolean p1, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz p1, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    invoke-virtual {p4}, Ljava/lang/Boolean;->booleanValue()Z

    move-result p1

    if-eqz p1, :cond_0

    const p1, -0x762f5f

    goto :goto_0

    :cond_0
    const p1, -0x1e929d

    :goto_0
    move v3, p1

    const-wide/16 v4, 0x352

    move v1, p2

    move v2, p3

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->showFocus(FFIJ)V

    .line 516
    :cond_1
    return-void
.end method

.method synthetic lambda$n7Fallback$27$com-prismraw-camera-MainActivity(Lcom/prismraw/camera/N7Htp$Fallback;Ljava/lang/String;)V
    .locals 1

    .line 625
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

    if-ne v0, p1, :cond_2

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result p1

    if-eqz p1, :cond_0

    goto :goto_0

    .line 626
    :cond_0
    iput-object p2, p0, Lcom/prismraw/camera/MainActivity;->n7DiagnosticReport:Ljava/lang/String;

    .line 627
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7FallbackMessage()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 628
    :cond_1
    return-void

    .line 625
    :cond_2
    :goto_0
    return-void
.end method

.method synthetic lambda$n7Fallback$28$com-prismraw-camera-MainActivity(Lcom/prismraw/camera/N7Htp$Fallback;Ljava/lang/String;)V
    .locals 1

    .line 624
    new-instance v0, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda39;

    invoke-direct {v0, p0, p1, p2}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda39;-><init>(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/N7Htp$Fallback;Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method

.method synthetic lambda$n7Fallback$29$com-prismraw-camera-MainActivity(Landroid/content/Context;Lcom/prismraw/camera/N7Htp$Fallback;)V
    .locals 1

    .line 624
    new-instance v0, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda49;

    invoke-direct {v0, p0, p2}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda49;-><init>(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/N7Htp$Fallback;)V

    invoke-static {p1, v0}, Lcom/prismraw/camera/N7Diagnostics;->collect(Landroid/content/Context;Ljava/util/function/Consumer;)V

    return-void
.end method

.method synthetic lambda$onRequestPermissionsResult$15$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;I)V
    .locals 1

    .line 235
    new-instance p1, Landroid/content/Intent;

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "package:"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getPackageName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    const-string v0, "android.settings.APPLICATION_DETAILS_SETTINGS"

    invoke-direct {p1, v0, p2}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/MainActivity;->startActivity(Landroid/content/Intent;)V

    return-void
.end method

.method synthetic lambda$prewarmN7$25$com-prismraw-camera-MainActivity(Lcom/prismraw/camera/N7Htp$Fallback;)V
    .locals 0

    .line 614
    invoke-virtual {p0, p1}, Lcom/prismraw/camera/MainActivity;->n7Fallback(Lcom/prismraw/camera/N7Htp$Fallback;)V

    return-void
.end method

.method synthetic lambda$prewarmN7$26$com-prismraw-camera-MainActivity(Lcom/prismraw/camera/N7Htp$Fallback;)V
    .locals 1

    .line 614
    new-instance v0, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda16;

    invoke-direct {v0, p0, p1}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda16;-><init>(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/N7Htp$Fallback;)V

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method

.method synthetic lambda$refreshThumbnail$44$com-prismraw-camera-MainActivity(Landroid/os/CancellationSignal;Landroid/graphics/Bitmap;Landroid/net/Uri;)V
    .locals 0

    .line 1085
    invoke-virtual {p1}, Landroid/os/CancellationSignal;->isCanceled()Z

    move-result p1

    if-nez p1, :cond_2

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result p1

    if-eqz p1, :cond_0

    goto :goto_0

    .line 1086
    :cond_0
    if-eqz p2, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->thumbnail:Landroid/widget/ImageView;

    invoke-virtual {p1, p2}, Landroid/widget/ImageView;->setImageBitmap(Landroid/graphics/Bitmap;)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->thumbnail:Landroid/widget/ImageView;

    invoke-virtual {p3}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/ImageView;->setTag(Ljava/lang/Object;)V

    .line 1087
    :cond_1
    return-void

    .line 1085
    :cond_2
    :goto_0
    if-eqz p2, :cond_3

    invoke-virtual {p2}, Landroid/graphics/Bitmap;->recycle()V

    :cond_3
    return-void
.end method

.method synthetic lambda$refreshThumbnail$45$com-prismraw-camera-MainActivity(Landroid/net/Uri;ILandroid/os/CancellationSignal;)V
    .locals 8

    .line 1076
    nop

    .line 1077
    const/4 v0, 0x0

    if-nez p1, :cond_1

    .line 1078
    :try_start_0
    invoke-static {p0}, Lcom/prismraw/camera/PhotoLibrary;->load(Landroid/content/Context;)Ljava/util/List;

    move-result-object p1

    .line 1079
    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    return-void

    .line 1080
    :cond_0
    invoke-interface {p1, v0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lcom/prismraw/camera/PhotoLibrary$Photo;

    iget-object v0, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    iget-boolean v1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->raw:Z

    iget-boolean p1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->color:Z

    move v5, p1

    move-object p1, v0

    move v4, v1

    goto :goto_0

    .line 1077
    :cond_1
    const/4 v1, 0x1

    move v5, v0

    move v4, v1

    .line 1082
    :goto_0
    nop

    .line 1083
    move-object v2, p0

    move-object v3, p1

    move v6, p2

    move-object v7, p3

    invoke-static/range {v2 .. v7}, Lcom/prismraw/camera/GalleryThumbnails;->decode(Landroid/content/Context;Landroid/net/Uri;ZZILandroid/os/CancellationSignal;)Landroid/graphics/Bitmap;

    move-result-object p2

    .line 1084
    new-instance v0, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda9;

    invoke-direct {v0, p0, p3, p2, p1}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda9;-><init>(Lcom/prismraw/camera/MainActivity;Landroid/os/CancellationSignal;Landroid/graphics/Bitmap;Landroid/net/Uri;)V

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Landroid/os/OperationCanceledException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    .line 1088
    :catch_0
    move-exception p1

    .line 1089
    const-string p2, "JCamGallery"

    const-string p3, "Capture thumbnail unavailable"

    invoke-static {p2, p3, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_2

    .line 1088
    :catch_1
    move-exception p1

    .line 1090
    :goto_1
    nop

    .line 1091
    :goto_2
    return-void
.end method

.method synthetic lambda$showCaptureMenu$34$com-prismraw-camera-MainActivity(Landroid/widget/PopupWindow;ILandroid/view/View;)V
    .locals 0

    .line 849
    invoke-virtual {p1}, Landroid/widget/PopupWindow;->dismiss()V

    .line 850
    invoke-direct {p0, p2}, Lcom/prismraw/camera/MainActivity;->chooseMode(I)V

    .line 851
    return-void
.end method

.method synthetic lambda$showCaptureMenu$36$com-prismraw-camera-MainActivity(Landroid/widget/PopupWindow;Landroid/view/View;)V
    .locals 0

    .line 870
    invoke-virtual {p1}, Landroid/widget/PopupWindow;->dismiss()V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showSensorOutputs()V

    return-void
.end method

.method synthetic lambda$showN7Fallback$30$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;I)V
    .locals 0

    .line 650
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->acknowledgeN7Fallback()V

    return-void
.end method

.method synthetic lambda$showN7Fallback$31$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;)V
    .locals 0

    .line 652
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->acknowledgeN7Fallback()V

    return-void
.end method

.method synthetic lambda$showN7Fallback$32$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;)V
    .locals 1

    .line 655
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    if-eq v0, p1, :cond_0

    return-void

    .line 656
    :cond_0
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDialog:Landroid/app/AlertDialog;

    .line 657
    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackDetails:Landroid/widget/TextView;

    .line 658
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showN7Fallback()V

    .line 659
    return-void
.end method

.method synthetic lambda$showN7Fallback$33$com-prismraw-camera-MainActivity(Landroid/view/View;)V
    .locals 2

    .line 662
    const-class p1, Landroid/content/ClipboardManager;

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/MainActivity;->getSystemService(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/content/ClipboardManager;

    .line 663
    if-eqz p1, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

    if-eqz v0, :cond_0

    .line 664
    const-string v0, "JSR \u52a0\u901f\u8bca\u65ad"

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7FallbackMessage()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/content/ClipData;->newPlainText(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/content/ClipboardManager;->setPrimaryClip(Landroid/content/ClipData;)V

    .line 665
    const-string p1, "\u5df2\u590d\u5236\u8bca\u65ad"

    const/4 v0, 0x0

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 667
    :cond_0
    return-void
.end method

.method synthetic lambda$showN7PlatformNotice$43$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;)V
    .locals 0

    .line 1035
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNotice:Landroid/app/AlertDialog;

    .line 1036
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showN7Fallback()V

    .line 1037
    return-void
.end method

.method synthetic lambda$showN7Problem$23$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;I)V
    .locals 0

    .line 603
    const/4 p1, 0x0

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->chooseMode(I)V

    return-void
.end method

.method synthetic lambda$showN7Problem$24$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;)V
    .locals 0

    .line 606
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7ProblemDialog:Landroid/app/AlertDialog;

    .line 607
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showN7Fallback()V

    .line 608
    return-void
.end method

.method synthetic lambda$showSensorOutputs$39$com-prismraw-camera-MainActivity(Lcom/prismraw/camera/CameraEngine$Lens;Ljava/util/List;Landroid/content/DialogInterface;I)V
    .locals 2

    .line 882
    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->rawOutputKey(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;

    move-result-object p1

    invoke-interface {p2, p4}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object p2, p2, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-interface {v0, p1, p2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 883
    invoke-interface {p3}, Landroid/content/DialogInterface;->dismiss()V

    .line 884
    iget p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesBurstOutput(I)Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-direct {p0, v1}, Lcom/prismraw/camera/MainActivity;->chooseMode(I)V

    goto :goto_0

    .line 885
    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCamera()V

    .line 886
    :goto_0
    return-void
.end method

.method synthetic lambda$showSensorOutputs$40$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;I)V
    .locals 0

    .line 887
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->importCameraProfile()V

    return-void
.end method

.method synthetic lambda$showSensorOutputs$41$com-prismraw-camera-MainActivity(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/content/DialogInterface;I)V
    .locals 0

    .line 888
    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->showVendorKeys(Lcom/prismraw/camera/CameraEngine$Lens;)V

    return-void
.end method

.method synthetic lambda$showVendorKeys$42$com-prismraw-camera-MainActivity(Landroid/content/DialogInterface;I)V
    .locals 1

    .line 929
    const-class p1, Landroid/content/ClipboardManager;

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/MainActivity;->getSystemService(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/content/ClipboardManager;

    .line 930
    if-eqz p1, :cond_0

    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz p2, :cond_0

    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object p2, p2, Lcom/prismraw/camera/CameraEngine;->lensDiagnostics:Ljava/lang/String;

    if-eqz p2, :cond_0

    .line 931
    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object p2, p2, Lcom/prismraw/camera/CameraEngine;->lensDiagnostics:Ljava/lang/String;

    const-string v0, "JCam 11.3 \u955c\u5934\u8bca\u65ad"

    invoke-static {v0, p2}, Landroid/content/ClipData;->newPlainText(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/content/ClipboardManager;->setPrimaryClip(Landroid/content/ClipData;)V

    .line 932
    const-string p1, "\u5df2\u590d\u5236\u955c\u5934\u8bca\u65ad"

    const/4 p2, 0x0

    invoke-static {p0, p1, p2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 934
    :cond_0
    return-void
.end method

.method public n7CaptureProgress(I)V
    .locals 2

    .line 708
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_1

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->CAPTURING:Lcom/prismraw/camera/MainActivity$N7State;

    if-eq v0, v1, :cond_0

    goto :goto_0

    .line 709
    :cond_0
    iput p1, p0, Lcom/prismraw/camera/MainActivity;->n7Captured:I

    .line 710
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    .line 711
    return-void

    .line 708
    :cond_1
    :goto_0
    return-void
.end method

.method public n7Fallback(Lcom/prismraw/camera/N7Htp$Fallback;)V
    .locals 3

    .line 619
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_2

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_2

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7AcknowledgedFallback:Lcom/prismraw/camera/N7Htp$Fallback;

    if-ne p1, v0, :cond_0

    goto :goto_0

    .line 620
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

    if-eq p1, v0, :cond_1

    .line 621
    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7FallbackEvent:Lcom/prismraw/camera/N7Htp$Fallback;

    .line 622
    const-string v0, "\u6b63\u5728\u68c0\u6d4b\u6b64\u8bbe\u5907\u53ef\u7528\u7684\u52a0\u901f\u63a5\u53e3\u2026"

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7DiagnosticReport:Ljava/lang/String;

    .line 623
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    .line 624
    new-instance v1, Ljava/lang/Thread;

    new-instance v2, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda46;

    invoke-direct {v2, p0, v0, p1}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda46;-><init>(Lcom/prismraw/camera/MainActivity;Landroid/content/Context;Lcom/prismraw/camera/N7Htp$Fallback;)V

    const-string p1, "n7-device-diagnostics"

    invoke-direct {v1, v2, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 628
    invoke-virtual {v1}, Ljava/lang/Thread;->start()V

    .line 630
    :cond_1
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showN7Fallback()V

    .line 631
    return-void

    .line 619
    :cond_2
    :goto_0
    return-void
.end method

.method public n7Finished(Ljava/lang/String;Landroid/net/Uri;)V
    .locals 1

    .line 730
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_4

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_1

    .line 731
    :cond_0
    sget-object v0, Lcom/prismraw/camera/MainActivity$N7State;->IDLE:Lcom/prismraw/camera/MainActivity$N7State;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    .line 732
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    .line 733
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-nez v0, :cond_1

    return-void

    .line 734
    :cond_1
    if-eqz p2, :cond_2

    .line 735
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshThumbnail()V

    .line 736
    if-eqz p1, :cond_3

    const/4 p2, 0x1

    invoke-static {p0, p1, p2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    goto :goto_0

    .line 737
    :cond_2
    if-eqz p1, :cond_3

    iget p2, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/MainActivity;->showN7Problem(ILjava/lang/String;)V

    .line 738
    :cond_3
    :goto_0
    return-void

    .line 730
    :cond_4
    :goto_1
    return-void
.end method

.method public n7Progress(II)V
    .locals 3

    .line 714
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_7

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_2

    .line 715
    :cond_0
    if-nez p2, :cond_1

    const/4 v0, 0x0

    goto :goto_0

    :cond_1
    mul-int/lit8 v0, p1, 0x64

    div-int/2addr v0, p2

    .line 716
    :goto_0
    if-nez p2, :cond_5

    const/4 v1, -0x1

    if-ne p1, v1, :cond_2

    const-string v0, "JSR \u00b7 \u6b63\u5728\u51c6\u5907\u63a8\u7406\u5f15\u64ce"

    goto :goto_1

    :cond_2
    const/4 v1, -0x2

    if-ne p1, v1, :cond_3

    const-string v0, "JSR \u00b7 \u914d\u51c6\u4e0e\u4f30\u566a"

    goto :goto_1

    :cond_3
    const/4 v1, -0x3

    if-ne p1, v1, :cond_4

    const-string v0, "JSR \u00b7 \u6b63\u5728\u51c6\u5907\u91cd\u5efa"

    goto :goto_1

    :cond_4
    const-string v0, "JSR \u00b7 RAW \u89e3\u7801\u4e0e\u914d\u51c6"

    goto :goto_1

    :cond_5
    if-lt p1, p2, :cond_6

    const-string v0, "JSR \u00b7 \u6b63\u5728\u4fdd\u5b58\u5408\u6210\u56fe"

    goto :goto_1

    :cond_6
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "JSR \u00b7 "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "%"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 717
    :goto_1
    invoke-direct {p0, v0, p1, p2}, Lcom/prismraw/camera/MainActivity;->showN7Processing(Ljava/lang/String;II)V

    .line 718
    return-void

    .line 714
    :cond_7
    :goto_2
    return-void
.end method

.method public observed(IJF)V
    .locals 2

    .line 523
    iput p1, p0, Lcom/prismraw/camera/MainActivity;->currentIso:I

    iput-wide p2, p0, Lcom/prismraw/camera/MainActivity;->currentTime:J

    iput p4, p0, Lcom/prismraw/camera/MainActivity;->currentFocus:F

    iget-object p4, p0, Lcom/prismraw/camera/MainActivity;->observed:Landroid/widget/TextView;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "ISO "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, "    "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-direct {p0, p2, p3}, Lcom/prismraw/camera/MainActivity;->timeLabel(J)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-boolean p2, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    if-eqz p2, :cond_0

    const-string p2, "    M"

    goto :goto_0

    :cond_0
    const-string p2, "    A"

    :goto_0
    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p4, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 6

    .line 897
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V

    .line 898
    const/16 v0, 0x48

    if-ne p1, v0, :cond_a

    const/4 p1, -0x1

    if-ne p2, p1, :cond_a

    if-eqz p3, :cond_a

    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p2

    if-nez p2, :cond_0

    goto/16 :goto_6

    .line 899
    :cond_0
    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz p2, :cond_9

    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object p2, p2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {p2}, Ljava/util/ArrayList;->isEmpty()Z

    move-result p2

    if-eqz p2, :cond_1

    goto/16 :goto_5

    .line 900
    :cond_1
    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object p2, p2, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    iget v0, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    invoke-virtual {p2, v0}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 901
    :try_start_0
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p3

    invoke-virtual {v0, p3}, Landroid/content/ContentResolver;->openInputStream(Landroid/net/Uri;)Ljava/io/InputStream;

    move-result-object p3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 902
    if-eqz p3, :cond_7

    .line 903
    :try_start_1
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 904
    const/16 v1, 0x2000

    new-array v1, v1, [B

    .line 905
    :goto_0
    invoke-virtual {p3, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, 0x0

    if-eq v2, p1, :cond_3

    .line 906
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v4

    add-int/2addr v4, v2

    const/high16 v5, 0x100000

    if-gt v4, v5, :cond_2

    .line 907
    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 906
    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u955c\u5934\u914d\u7f6e\u6587\u4ef6\u8fc7\u5927"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 909
    :cond_3
    const-string p1, "UTF-8"

    invoke-virtual {v0, p1}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 910
    invoke-static {p1}, Lcom/prismraw/camera/CameraProfile;->parse(Ljava/lang/String;)Lcom/prismraw/camera/CameraProfile;

    move-result-object v0

    .line 911
    invoke-static {p2, v0}, Lcom/prismraw/camera/MainActivity;->profileSupported(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraProfile;)Z

    move-result v0

    if-eqz v0, :cond_6

    .line 912
    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/MainActivity;->saveCameraProfile(Lcom/prismraw/camera/CameraEngine$Lens;Ljava/lang/String;)V

    .line 913
    iget p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesBurstOutput(I)Z

    move-result p1

    if-eqz p1, :cond_4

    invoke-direct {p0, v3}, Lcom/prismraw/camera/MainActivity;->chooseMode(I)V

    goto :goto_1

    :cond_4
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCamera()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 914
    :goto_1
    if-eqz p3, :cond_5

    :try_start_2
    invoke-virtual {p3}, Ljava/io/InputStream;->close()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 915
    :cond_5
    goto :goto_4

    .line 911
    :cond_6
    :try_start_3
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string p2, "\u6b64\u955c\u5934\u6ca1\u6709\u516c\u5e03\u914d\u7f6e\u6240\u9700\u7684\u6d41\u6216\u5382\u5546\u952e"

    invoke-direct {p1, p2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 901
    :catchall_0
    move-exception p1

    goto :goto_2

    .line 902
    :cond_7
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u65e0\u6cd5\u8bfb\u53d6\u955c\u5934\u914d\u7f6e"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 901
    :goto_2
    if-eqz p3, :cond_8

    :try_start_4
    invoke-virtual {p3}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception p2

    :try_start_5
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_8
    :goto_3
    throw p1
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_0

    .line 914
    :catch_0
    move-exception p1

    new-instance p2, Landroid/app/AlertDialog$Builder;

    invoke-direct {p2, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string p3, "\u65e0\u6cd5\u5bfc\u5165\u955c\u5934\u914d\u7f6e"

    invoke-virtual {p2, p3}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p2

    .line 915
    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string p2, "\u5173\u95ed"

    const/4 p3, 0x0

    invoke-virtual {p1, p2, p3}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 916
    :goto_4
    return-void

    .line 899
    :cond_9
    :goto_5
    return-void

    .line 898
    :cond_a
    :goto_6
    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .locals 4

    .line 90
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0, p1}, Lcom/prismraw/camera/CameraSafeMode;->prepare(Landroid/app/Activity;Landroid/os/Bundle;)Lcom/prismraw/camera/CameraSafeMode;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

    if-eqz v0, :cond_0

    return-void

    .line 91
    :cond_0
    invoke-static {p0}, Lcom/prismraw/camera/N7CaptureDiagnostics;->recoverInterrupted(Landroid/content/Context;)V

    .line 92
    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 93
    const-string v2, "singleStyle"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result v2

    .line 94
    invoke-static {v2}, Lcom/prismraw/camera/CaptureStyles;->supported(I)Z

    move-result v3

    if-eqz v3, :cond_1

    goto :goto_0

    :cond_1
    move v2, v1

    :goto_0
    iput v2, p0, Lcom/prismraw/camera/MainActivity;->singleStyle:I

    .line 95
    sget-object v2, Lcom/prismraw/camera/FilmStocks;->NAMES:[Ljava/lang/String;

    array-length v2, v2

    add-int/lit8 v2, v2, -0x1

    const-string v3, "captureStock"

    invoke-interface {v0, v3, v1}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result v0

    invoke-static {v2, v0}, Ljava/lang/Math;->min(II)I

    move-result v0

    invoke-static {v1, v0}, Ljava/lang/Math;->max(II)I

    move-result v0

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->filmStock:I

    .line 96
    iput-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->superRawQa:Z

    .line 97
    nop

    .line 98
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->superRawQa:Z

    invoke-static {p1, v0, v1}, Lcom/prismraw/camera/MainActivity;->sessionMode(Landroid/os/Bundle;ZZ)I

    move-result v0

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    .line 99
    if-nez p1, :cond_3

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const-string v2, "captureMode"

    invoke-virtual {v0, v2}, Landroid/content/Intent;->hasExtra(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :explicit_mode

    invoke-static {p0}, Lcom/prismraw/camera/FlashPanel;->launchMode(Lcom/prismraw/camera/MainActivity;)V
    goto :cond_3

    :explicit_mode
    .line 100
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {v0, v2, v1}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I

    move-result v0

    .line 101
    iget-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->superRawQa:Z

    invoke-static {v0, v2, v1}, Lcom/prismraw/camera/MainActivity;->availableMode(IZZ)Z

    move-result v2

    if-eqz v2, :cond_2

    move v1, v0

    :cond_2
    iput v1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    .line 103
    :cond_3
    invoke-static {p0}, Lcom/prismraw/camera/N7Job;->available(Landroid/content/Context;)Z

    move-result v0

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->n7Installed:Z

    .line 104
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {v0}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result v0

    if-eqz v0, :cond_5

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->n7Installed:Z

    if-eqz v0, :cond_5

    if-eqz p1, :cond_4

    const-string v0, "n7Armed"

    invoke-virtual {p1, v0}, Landroid/os/Bundle;->getBoolean(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_5

    :cond_4
    sget-object p1, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    .line 105
    :cond_5
    new-instance p1, Lcom/prismraw/camera/MainActivity$2;

    invoke-direct {p1, p0, p0}, Lcom/prismraw/camera/MainActivity$2;-><init>(Lcom/prismraw/camera/MainActivity;Landroid/content/Context;)V

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->deviceOrientation:Landroid/view/OrientationEventListener;

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object p1

    const v0, -0xeeeeef

    invoke-virtual {p1, v0}, Landroid/view/Window;->setStatusBarColor(I)V

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object p1

    invoke-virtual {p1, v0}, Landroid/view/Window;->setNavigationBarColor(I)V

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object p1

    const/16 v0, 0x80

    invoke-virtual {p1, v0}, Landroid/view/Window;->addFlags(I)V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->buildUi()V

    return-void
.end method

.method protected onDestroy()V
    .locals 1
    invoke-static {p0}, Lcom/prismraw/camera/FlashPanel;->destroy(Lcom/prismraw/camera/MainActivity;)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraSafeMode;->destroy()V

    .line 234
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->thumbnailWorker:Ljava/util/concurrent/ExecutorService;

    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine;->destroy()V

    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->instantExposure:Lcom/prismraw/camera/InstantExposurePreview;

    invoke-virtual {v0}, Lcom/prismraw/camera/InstantExposurePreview;->close()V

    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    return-void
.end method

.method public onKeyDown(ILandroid/view/KeyEvent;)Z
    .locals 1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

    if-nez v0, :cond_1

    .line 1067
    const/16 v0, 0x1b

    if-ne p1, v0, :cond_1

    invoke-virtual {p2}, Landroid/view/KeyEvent;->getRepeatCount()I

    move-result v0

    if-nez v0, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    invoke-virtual {p1}, Landroid/widget/Button;->isEnabled()Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->shutter:Landroid/widget/Button;

    invoke-virtual {p1}, Landroid/widget/Button;->performClick()Z

    :cond_0
    const/4 p1, 0x1

    return p1

    :cond_1
    invoke-super {p0, p1, p2}, Landroid/app/Activity;->onKeyDown(ILandroid/view/KeyEvent;)Z

    move-result p1

    return p1
.end method

.method protected onPause()V
    .locals 3
    invoke-static {p0}, Lcom/prismraw/camera/FlashPanel;->pause(Lcom/prismraw/camera/MainActivity;)V

    invoke-static {p0}, Lcom/prismraw/camera/FirstRun;->detach(Landroid/app/Activity;)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

    if-eqz v0, :cond_0

    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    return-void

    .line 233
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->instantExposure:Lcom/prismraw/camera/InstantExposurePreview;

    invoke-virtual {v0}, Lcom/prismraw/camera/InstantExposurePreview;->stop()V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->deviceOrientation:Landroid/view/OrientationEventListener;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->deviceOrientation:Landroid/view/OrientationEventListener;

    invoke-virtual {v0}, Landroid/view/OrientationEventListener;->disable()V

    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->previewLookStats:Lcom/prismraw/camera/InstantPreview$Stats;

    invoke-virtual {v0, p0}, Lcom/prismraw/camera/InstantPreview$Stats;->stop(Landroid/content/Context;)V

    const/4 v0, -0x1

    iput v0, p0, Lcom/prismraw/camera/MainActivity;->previewStyle:I

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->hdrFinished:Landroid/content/BroadcastReceiver;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity;->unregisterReceiver(Landroid/content/BroadcastReceiver;)V

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraStartRequested:Z

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->hideN7Fallback()V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->clearFocusMark()V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->instantPerf:Lcom/prismraw/camera/InstantPerformance;

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getApplicationContext()Landroid/content/Context;

    move-result-object v2

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/InstantPerformance;->save(Landroid/content/Context;)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->thumbnailRequest:Landroid/os/CancellationSignal;

    if-eqz v1, :cond_2

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->thumbnailRequest:Landroid/os/CancellationSignal;

    invoke-virtual {v1}, Landroid/os/CancellationSignal;->cancel()V

    :cond_2
    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v0, v1, :cond_3

    sget-object v0, Lcom/prismraw/camera/MainActivity$N7State;->IDLE:Lcom/prismraw/camera/MainActivity$N7State;

    iput-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    :cond_3
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v0, :cond_4

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine;->close()V

    :cond_4
    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    return-void
.end method

.method public onRequestPermissionsResult(I[Ljava/lang/String;[I)V
    .locals 1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

    if-eqz v0, :cond_0

    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onRequestPermissionsResult(I[Ljava/lang/String;[I)V

    return-void

    .line 235
    :cond_0
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onRequestPermissionsResult(I[Ljava/lang/String;[I)V

    const/16 p2, 0x29

    if-eq p1, p2, :cond_1

    return-void

    :cond_1
    array-length p1, p3

    const/4 p2, 0x0

    if-lez p1, :cond_2

    aget p1, p3, p2

    if-nez p1, :cond_2

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCameraIfNeeded()V

    goto :goto_0

    :cond_2
    const-string p1, "\u9700\u8981\u76f8\u673a\u6743\u9650\u624d\u80fd\u53d6\u666f\u548c\u62cd\u6444"

    invoke-virtual {p0, p1, p2}, Lcom/prismraw/camera/MainActivity;->state(Ljava/lang/String;Z)V

    new-instance p1, Landroid/app/AlertDialog$Builder;

    invoke-direct {p1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string p2, "\u5141\u8bb8\u76f8\u673a\u6743\u9650"

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string p2, "\u5141\u8bb8 JCam 11.3 \u4f7f\u7528\u76f8\u673a\u53d6\u666f\u548c\u4fdd\u5b58\u539f\u59cb DNG\u3002\u4f60\u4e5f\u53ef\u4ee5\u5728\u7167\u7247\u9875\u5bfc\u5165\u5df2\u6709 DNG\u3002"

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance p2, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda17;

    invoke-direct {p2, p0}, Lcom/prismraw/camera/MainActivity$$ExternalSyntheticLambda17;-><init>(Lcom/prismraw/camera/MainActivity;)V

    const-string p3, "\u5e94\u7528\u8bbe\u7f6e"

    invoke-virtual {p1, p3, p2}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string p2, "\u53d6\u6d88"

    const/4 p3, 0x0

    invoke-virtual {p1, p2, p3}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    :goto_0
    return-void
.end method

.method protected onResume()V
    .locals 6

    .line 232
    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

    if-eqz v0, :cond_0

    return-void

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->deviceOrientation:Landroid/view/OrientationEventListener;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->deviceOrientation:Landroid/view/OrientationEventListener;

    invoke-virtual {v0}, Landroid/view/OrientationEventListener;->canDetectOrientation()Z

    move-result v0

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->deviceOrientation:Landroid/view/OrientationEventListener;

    invoke-virtual {v0}, Landroid/view/OrientationEventListener;->enable()V

    :cond_1
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    invoke-static {p0}, Lcom/prismraw/camera/FirstRun;->attach(Landroid/app/Activity;)V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showN7Fallback()V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->instantPerf:Lcom/prismraw/camera/InstantPerformance;

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/InstantPerformance;->reset(I)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->hdrFinished:Landroid/content/BroadcastReceiver;

    invoke-static {p0, v1}, Lcom/prismraw/camera/HdrRenderService;->listen(Landroid/content/Context;Landroid/content/BroadcastReceiver;)V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showRenderError()V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshThumbnail()V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->updateMode()V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    const-string v2, "preferences"

    const/4 v3, 0x0

    invoke-virtual {p0, v2, v3}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v4

    const-string v5, "grid"

    invoke-interface {v4, v5, v0}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v4

    iput-boolean v4, v1, Lcom/prismraw/camera/MainActivity$GridViewfinder;->shown:Z

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    invoke-virtual {v1}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->invalidate()V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->gridKey:Landroid/view/View;

    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    iget-boolean v4, v4, Lcom/prismraw/camera/MainActivity$GridViewfinder;->shown:Z

    invoke-virtual {v1, v4}, Landroid/view/View;->setSelected(Z)V

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->gridKey:Landroid/view/View;

    iget-object v4, p0, Lcom/prismraw/camera/MainActivity;->grid:Lcom/prismraw/camera/MainActivity$GridViewfinder;

    iget-boolean v4, v4, Lcom/prismraw/camera/MainActivity$GridViewfinder;->shown:Z

    if-eqz v4, :cond_2

    const/high16 v4, 0x3f800000    # 1.0f

    goto :goto_0

    :cond_2
    const v4, 0x3f266666    # 0.65f

    :goto_0
    invoke-virtual {v1, v4}, Landroid/view/View;->setAlpha(F)V

    invoke-virtual {p0, v2, v3}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    const-string v2, "keepScreen"

    invoke-interface {v1, v2, v0}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    const/16 v1, 0x80

    if-eqz v0, :cond_3

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0, v1}, Landroid/view/Window;->addFlags(I)V

    goto :goto_1

    :cond_3
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0, v1}, Landroid/view/Window;->clearFlags(I)V

    :goto_1
    const-string v0, "android.permission.CAMERA"

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v1

    if-eqz v1, :cond_4

    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    const/16 v1, 0x29

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/MainActivity;->requestPermissions([Ljava/lang/String;I)V

    goto :goto_2

    :cond_4
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCameraIfNeeded()V

    :goto_2
    return-void
.end method

.method protected onSaveInstanceState(Landroid/os/Bundle;)V
    .locals 2

    .line 115
    invoke-super {p0, p1}, Landroid/app/Activity;->onSaveInstanceState(Landroid/os/Bundle;)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->cameraLaunchRecovery:Lcom/prismraw/camera/CameraSafeMode;

    invoke-static {p1, v0}, Lcom/prismraw/camera/CameraSafeMode;->save(Landroid/os/Bundle;Lcom/prismraw/camera/CameraSafeMode;)V

    const-string v0, "sessionMode"

    iget v1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object v1, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne v0, v1, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    const-string v1, "n7Armed"

    invoke-virtual {p1, v1, v0}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V

    return-void
.end method

.method public onWindowFocusChanged(Z)V
    .locals 0

    .line 237
    invoke-super {p0, p1}, Landroid/app/Activity;->onWindowFocusChanged(Z)V

    .line 238
    if-eqz p1, :cond_0

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->startCameraIfNeeded()V

    .line 239
    :cond_0
    return-void
.end method

.method public opened(Lcom/prismraw/camera/CameraEngine$Lens;Landroid/util/Size;Landroid/util/Size;)V
    .locals 7

    .line 405
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v0, :cond_e

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    iget v1, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    invoke-virtual {v0, v1}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_7

    .line 406
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v0, v0, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v0, p1}, Ljava/util/ArrayList;->indexOf(Ljava/lang/Object;)I

    move-result v0

    .line 407
    if-gez v0, :cond_1

    return-void

    .line 408
    :cond_1
    iput v0, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    .line 409
    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 410
    iput-object p2, p0, Lcom/prismraw/camera/MainActivity;->previewSize:Landroid/util/Size;

    iput-object p3, p0, Lcom/prismraw/camera/MainActivity;->rawSize:Landroid/util/Size;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "CAMERA_STREAM "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const-string v0, "JCamPreview"

    invoke-static {v0, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/4 p2, 0x0

    iput-boolean p2, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    iput-boolean p2, p0, Lcom/prismraw/camera/MainActivity;->manualFocus:Z
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->configured(Lcom/prismraw/camera/MainActivity;)V


    iput-boolean p2, p0, Lcom/prismraw/camera/MainActivity;->whiteLocked:Z

    iput p2, p0, Lcom/prismraw/camera/MainActivity;->evIndex:I

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->autoButton:Landroid/widget/Button;

    const-string v1, "\u81ea\u52a8"

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->wbButton:Landroid/widget/Button;

    const-string v1, "AWB"

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    const-string v1, "\u5bf9\u7126"

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->resolution:Landroid/widget/TextView;

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v2, v2, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-nez v2, :cond_3

    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v2, v2, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v2, :cond_2

    const-string v2, "\u7cfb\u7edf\u53d6\u666f"

    goto :goto_0

    :cond_2
    const-string v2, "\u955c\u5934\u914d\u7f6e"

    goto :goto_0

    :cond_3
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->sensorOutput:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v2, v2, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    iget-boolean v2, v2, Lcom/prismraw/camera/VendorDcg;->lofic:Z

    if-eqz v2, :cond_4

    const-string v2, "LOFIC \u8bf7\u6c42"

    goto :goto_0

    :cond_4
    const-string v2, "DCG \u8bf7\u6c42"

    :goto_0
    invoke-virtual {p3}, Landroid/util/Size;->getWidth()I

    move-result v3

    invoke-virtual {p3}, Landroid/util/Size;->getHeight()I

    move-result p3

    mul-int/2addr v3, p3

    int-to-double v3, v3

    const-wide v5, 0x412e848000000000L    # 1000000.0

    div-double/2addr v3, v5

    invoke-static {v3, v4}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p3

    filled-new-array {v2, p3}, [Ljava/lang/Object;

    move-result-object p3

    const-string v2, "%s  \u00b7  %.1f MP"

    invoke-static {v1, v2, p3}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {v0, p3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 411
    iget-object p3, p0, Lcom/prismraw/camera/MainActivity;->isoButton:Landroid/widget/Button;

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    invoke-virtual {p3, v0}, Landroid/widget/Button;->setEnabled(Z)V

    iget-object p3, p0, Lcom/prismraw/camera/MainActivity;->timeButton:Landroid/widget/Button;

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    invoke-virtual {p3, v0}, Landroid/widget/Button;->setEnabled(Z)V

    iget-object p3, p0, Lcom/prismraw/camera/MainActivity;->focusButton:Landroid/widget/Button;

    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->maxDiopters()F

    move-result v0

    const/4 v1, 0x0

    cmpl-float v0, v0, v1

    if-lez v0, :cond_5

    const/4 v0, 0x1

    goto :goto_1

    :cond_5
    move v0, p2

    :goto_1
    invoke-virtual {p3, v0}, Landroid/widget/Button;->setEnabled(Z)V

    iget-object p3, p0, Lcom/prismraw/camera/MainActivity;->wbButton:Landroid/widget/Button;

    sget-object v0, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->lens:Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AWB_LOCK_AVAILABLE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v0

    invoke-virtual {p3, v0}, Landroid/widget/Button;->setEnabled(Z)V

    .line 412
    invoke-static {p1}, Lcom/prismraw/camera/CameraCatalog;->lensGroup(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;

    move-result-object p3

    .line 413
    const-string v0, "preferences"

    invoke-virtual {p0, v0, p2}, Lcom/prismraw/camera/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 414
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v1

    const-string v2, "lastCameraId"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "lensCamera.v2."

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 415
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object p1

    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 416
    move p1, p2

    :goto_2
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v0

    if-ge p1, v0, :cond_9

    .line 417
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroid/widget/Button;

    .line 418
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine;->lenses:Ljava/util/ArrayList;

    invoke-virtual {v0}, Landroid/widget/Button;->getTag()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Integer;

    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v2

    invoke-virtual {v1, v2}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 419
    invoke-static {v1}, Lcom/prismraw/camera/CameraCatalog;->lensGroup(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1, p3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    .line 420
    if-eqz v1, :cond_6

    iget v2, p0, Lcom/prismraw/camera/MainActivity;->selectedIndex:I

    invoke-direct {p0, v0, v2}, Lcom/prismraw/camera/MainActivity;->setLensButtonCamera(Landroid/widget/Button;I)V

    .line 421
    :cond_6
    if-eqz v1, :cond_7

    const v2, -0x123860

    goto :goto_3

    :cond_7
    const v2, -0xc0b11

    :goto_3
    invoke-virtual {v0, v2}, Landroid/widget/Button;->setTextColor(I)V

    .line 422
    invoke-virtual {v0, v1}, Landroid/widget/Button;->setSelected(Z)V

    .line 423
    if-eqz v1, :cond_8

    const v1, -0xc6c7ce

    goto :goto_4

    :cond_8
    move v1, p2

    :goto_4
    const/16 v2, 0x18

    invoke-direct {p0, v1, v2}, Lcom/prismraw/camera/MainActivity;->shape(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 416
    add-int/lit8 p1, p1, 0x1

    goto :goto_2

    .line 425
    :cond_9
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->refreshInstantWhiteBalance()V

    const-string p1, "EV"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->selectParameter(Ljava/lang/String;)V

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->parameterTray:Landroid/widget/LinearLayout;

    const/16 p3, 0x8

    invoke-virtual {p1, p3}, Landroid/widget/LinearLayout;->setVisibility(I)V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->layoutFinder()V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->transformPreview()V

    .line 426
    iget p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/4 p3, 0x7

    if-ne p1, p3, :cond_a

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-boolean p1, p1, Lcom/prismraw/camera/CameraEngine;->nightAvailable:Z

    if-nez p1, :cond_a

    .line 427
    invoke-direct {p0, p2}, Lcom/prismraw/camera/MainActivity;->chooseMode(I)V

    .line 428
    const-string p1, "\u6b64\u955c\u5934\u7684 RAW \u4f1a\u8bdd\u4e0d\u652f\u6301\u591c\u666f"

    invoke-direct {p0, p1}, Lcom/prismraw/camera/MainActivity;->showNightNotice(Ljava/lang/String;)V

    goto :goto_5

    .line 429
    :cond_a
    iget p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    const/16 p3, 0x9

    if-ne p1, p3, :cond_b

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    iget-boolean p1, p1, Lcom/prismraw/camera/CameraEngine;->vivoHdrAvailable:Z

    if-nez p1, :cond_b

    .line 430
    invoke-direct {p0, p2}, Lcom/prismraw/camera/MainActivity;->chooseMode(I)V

    .line 432
    :cond_b
    :goto_5
    iget p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result p1

    if-eqz p1, :cond_d

    .line 433
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7SessionProblem()Ljava/lang/String;

    move-result-object p1

    .line 434
    if-eqz p1, :cond_c

    iget p2, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-direct {p0, p2, p1}, Lcom/prismraw/camera/MainActivity;->showN7Problem(ILjava/lang/String;)V

    goto :goto_6

    .line 435
    :cond_c
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;

    sget-object p2, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;

    if-ne p1, p2, :cond_d

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->prewarmN7()V

    .line 437
    :cond_d
    :goto_6
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->refresh(Lcom/prismraw/camera/MainActivity;)V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    .line 438
    return-void

    .line 405
    :cond_e
    :goto_7
    return-void
.end method

.method public rawPreview(Landroid/graphics/Bitmap;)V
    .locals 1

    .line 440
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-nez v0, :cond_0

    return-void

    .line 441
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->rawViewfinder:Landroid/widget/ImageView;

    invoke-virtual {v0, p1}, Landroid/widget/ImageView;->setImageBitmap(Landroid/graphics/Bitmap;)V

    .line 442
    iget-object p1, p0, Lcom/prismraw/camera/MainActivity;->rawViewfinder:Landroid/widget/ImageView;

    const/4 v0, 0x0

    invoke-virtual {p1, v0}, Landroid/widget/ImageView;->setVisibility(I)V

    .line 443
    return-void
.end method

.method refreshInstantWhiteBalance()V
    .locals 7

    .line 530
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->activeSingleStyle()I

    move-result v0

    invoke-static {v0}, Lcom/prismraw/camera/CaptureStyles;->instantPreset(I)Ljava/lang/String;

    move-result-object v0

    .line 531
    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz v0, :cond_0

    move v3, v1

    goto :goto_0

    :cond_0
    move v3, v2

    :goto_0
    if-eqz v3, :cond_1

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->instant5000KLocked()Z

    move-result v4

    if-eqz v4, :cond_1

    move v4, v1

    goto :goto_1

    :cond_1
    move v4, v2

    .line 532
    :goto_1
    iget-object v5, p0, Lcom/prismraw/camera/MainActivity;->instantExposure:Lcom/prismraw/camera/InstantExposurePreview;

    invoke-virtual {v5}, Lcom/prismraw/camera/InstantExposurePreview;->stop()V

    .line 533
    iget-object v5, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    if-eqz v5, :cond_2

    iget-object v5, p0, Lcom/prismraw/camera/MainActivity;->engine:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {v5, v3, v4}, Lcom/prismraw/camera/CameraEngine;->setInstantWhiteBalance(ZZ)V

    .line 534
    :cond_2
    iget-object v5, p0, Lcom/prismraw/camera/MainActivity;->previewLookStats:Lcom/prismraw/camera/InstantPreview$Stats;

    iget-object v6, p0, Lcom/prismraw/camera/MainActivity;->preview:Landroid/view/TextureView;

    if-eqz v3, :cond_3

    if-nez v4, :cond_3

    goto :goto_2

    :cond_3
    move v1, v2

    :goto_2
    invoke-static {v6, v0, v1}, Lcom/prismraw/camera/InstantPreview;->apply(Landroid/view/View;Ljava/lang/String;Z)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v5, p0, v0, v1}, Lcom/prismraw/camera/InstantPreview$Stats;->start(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V

    .line 535
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->wbButton:Landroid/widget/Button;

    if-eqz v4, :cond_4

    const-string v1, "5000K"

    goto :goto_3

    :cond_4
    const-string v1, "AWB"

    if-eqz v3, :cond_6

    :cond_5
    goto :goto_3

    :cond_6
    iget-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->whiteLocked:Z

    if-eqz v2, :cond_5

    const-string v1, "WB \u9501\u5b9a"

    :goto_3
    invoke-virtual {v0, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 536
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->wbButton:Landroid/widget/Button;

    if-eqz v3, :cond_8

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u4e00\u77ac5000K\u9501\u5b9a\uff0c"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    if-eqz v4, :cond_7

    const-string v2, "\u5df2\u5f00\u542f"

    goto :goto_4

    :cond_7
    const-string v2, "\u5df2\u5173\u95ed"

    :goto_4
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_5

    :cond_8
    const-string v1, "\u767d\u5e73\u8861"

    :goto_5
    invoke-virtual {v0, v1}, Landroid/widget/Button;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 537
    return-void
.end method

.method public saved(Lcom/prismraw/camera/RawStore$Saved;)V
    .locals 2

    .line 746
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 747
    :cond_0
    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v0, :cond_1

    iget-object v0, p1, Lcom/prismraw/camera/RawStore$Saved;->uri:Landroid/net/Uri;

    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->refreshThumbnail(Landroid/net/Uri;)V

    .line 748
    :cond_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u5df2\u4fdd\u5b58 "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object p1, p1, Lcom/prismraw/camera/RawStore$Saved;->name:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x0

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 749
    return-void
.end method

.method public singleJpegFinished(Ljava/lang/String;)V
    .locals 2

    .line 741
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_2

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_2

    iget-boolean v0, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-nez v0, :cond_0

    goto :goto_1

    .line 742
    :cond_0
    if-nez p1, :cond_1

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshThumbnail()V

    goto :goto_0

    .line 743
    :cond_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "DNG \u5df2\u4fdd\u5b58\uff0cJPEG "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x1

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 744
    :goto_0
    return-void

    .line 741
    :cond_2
    :goto_1
    return-void
.end method

.method public state(Ljava/lang/String;Z)V
    .locals 4

    .line 394
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_b

    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_0

    goto/16 :goto_7

    :cond_0
    const/4 v0, 0x1

    const/4 v1, 0x0

    if-eqz p2, :cond_1

    iget-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->resumed:Z

    if-eqz v2, :cond_1

    move v2, v0

    goto :goto_0

    :cond_1
    move v2, v1

    :goto_0
    iput-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-nez p2, :cond_2

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity;->cameraUnavailableMessage:Ljava/lang/String;

    :cond_2
    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->status:Landroid/widget/TextView;

    invoke-virtual {p2, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V

    iget-object p2, p0, Lcom/prismraw/camera/MainActivity;->slider:Landroid/widget/SeekBar;

    iget-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz v2, :cond_4

    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;

    const-string v3, "EV"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_3

    iget-boolean v2, p0, Lcom/prismraw/camera/MainActivity;->manual:Z

    if-nez v2, :cond_4

    :cond_3
    move v2, v0

    goto :goto_1

    :cond_4
    move v2, v1

    :goto_1
    invoke-virtual {p2, v2}, Landroid/widget/SeekBar;->setEnabled(Z)V

    const-string p2, "\u8be5\u955c\u5934"

    invoke-virtual {p1, p2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p2

    if-nez p2, :cond_6

    const-string p2, "\u76f8\u673a\u4f1a\u8bdd\u5931\u8d25"

    invoke-virtual {p1, p2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p2

    if-nez p2, :cond_6

    const-string p2, "\u6253\u5f00\u5931\u8d25"

    invoke-virtual {p1, p2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p2

    if-nez p2, :cond_6

    const-string p2, "\u9884\u89c8\u542f\u52a8\u5931\u8d25"

    invoke-virtual {p1, p2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p2

    if-nez p2, :cond_6

    const-string p2, "\u76f8\u673a\u6682\u4e0d\u53ef\u7528"

    invoke-virtual {p1, p2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_5

    goto :goto_2

    :cond_5
    move p1, v1

    goto :goto_3

    :cond_6
    :goto_2
    move p1, v0

    .line 395
    :goto_3
    move p2, v1

    :goto_4
    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v2}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v2

    if-ge p2, v2, :cond_9

    iget-object v2, p0, Lcom/prismraw/camera/MainActivity;->lensRow:Landroid/widget/LinearLayout;

    invoke-virtual {v2, p2}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v2

    iget-boolean v3, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-nez v3, :cond_8

    if-eqz p1, :cond_7

    goto :goto_5

    :cond_7
    move v3, v1

    goto :goto_6

    :cond_8
    :goto_5
    move v3, v0

    :goto_6
    invoke-virtual {v2, v3}, Landroid/view/View;->setEnabled(Z)V

    add-int/lit8 p2, p2, 0x1

    goto :goto_4

    .line 396
    :cond_9
    iget-boolean p1, p0, Lcom/prismraw/camera/MainActivity;->cameraReady:Z

    if-eqz p1, :cond_a

    iget-boolean p1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNoticePending:Z

    if-eqz p1, :cond_a

    iget p1, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I

    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z

    move-result p1

    if-eqz p1, :cond_a

    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->n7SessionProblem()Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_a

    .line 397
    iput-boolean v1, p0, Lcom/prismraw/camera/MainActivity;->n7PlatformNoticePending:Z

    .line 398
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->showN7PlatformNotice()V

    .line 400
    :cond_a
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->refresh(Lcom/prismraw/camera/MainActivity;)V
    return-void

    .line 394
    :cond_b
    :goto_7
    invoke-static {p0}, Lcom/prismraw/camera/PowerPanel;->refresh(Lcom/prismraw/camera/MainActivity;)V
    return-void
.end method

# Package bridges preserve private direct-call dispatch in the original engine.

.method final powerStart()V
    .locals 0
    invoke-direct/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity;->startCamera()V
    return-void
.end method

.method final powerShotMode()I
    .locals 3
    iget v0, p0, Lcom/prismraw/camera/MainActivity;->captureMode:I
    invoke-static {v0}, Lcom/prismraw/camera/MainActivity;->usesN7(I)Z
    move-result v1
    if-eqz v1, :actual
    iget-object v1, p0, Lcom/prismraw/camera/MainActivity;->n7State:Lcom/prismraw/camera/MainActivity$N7State;
    sget-object v2, Lcom/prismraw/camera/MainActivity$N7State;->ARMED:Lcom/prismraw/camera/MainActivity$N7State;
    if-eq v1, v2, :actual
    const/4 v0, 0x0
    :actual
    return v0
.end method

.method final powerFrames(I)I
    .locals 1
    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->nanoCount(I)I
    move-result v0
    return v0
.end method

.method final powerPreferred(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;
    .locals 1
    invoke-direct/range {p0 .. p1}, Lcom/prismraw/camera/MainActivity;->preferredOutput(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method final flashStyle()Lcom/prismraw/camera/CaptureStyles$Shot;
    .locals 4
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->activeSingleStyle()I
    move-result v0
    iget v1, p0, Lcom/prismraw/camera/MainActivity;->filmStock:I
    invoke-static {p0}, Lcom/prismraw/camera/CaptureStyles;->jtlProfile(Landroid/app/Activity;)Ljava/lang/String;
    move-result-object v2
    new-instance v3, Lcom/prismraw/camera/CaptureStyles$Shot;
    invoke-direct {v3, v0, v1, v2}, Lcom/prismraw/camera/CaptureStyles$Shot;-><init>(IILjava/lang/String;)V
    return-object v3
.end method

.method final flashRefresh()V
    .locals 1
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity;->parameter:Ljava/lang/String;
    if-eqz v0, :refresh
    invoke-direct {p0, v0}, Lcom/prismraw/camera/MainActivity;->selectParameter(Ljava/lang/String;)V
    :refresh
    invoke-direct {p0}, Lcom/prismraw/camera/MainActivity;->refreshCaptureControls()V
    return-void
.end method
