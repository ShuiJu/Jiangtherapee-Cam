.class final Lcom/prismraw/camera/N7Job;
.super Ljava/lang/Object;
.source "N7Job.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/prismraw/camera/N7Job$Decoded;,
        Lcom/prismraw/camera/N7Job$Progress;
    }
.end annotation


# static fields
.field private static final COMPACT:Z

.field private static final STAGES:[Ljava/lang/String;

.field private static final TAG:Ljava/lang/String; = "JCamN7"

.field private static final WEIGHTS:Ljava/lang/String; = "JSR-Nano Fast-steered EMA 274258"

.field private static final preparing:Ljava/util/concurrent/atomic/AtomicBoolean;


# instance fields
.field private final alignmentLog:Ljava/io/File;

.field private alignmentReady:Z

.field private final diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

.field private final listener:Lcom/prismraw/camera/N7Job$Progress;

.field private matcher:Ljava/lang/Process;

.field private measureEnabled:Z

.field private measurements:Lorg/json/JSONObject;

.field private noiseFrames:I

.field private noiseReference:Lcom/prismraw/camera/N7Job$Decoded;

.field private packer:Ljava/lang/Process;

.field private streamToken:Ljava/lang/String;

.field private registrationName:Ljava/lang/String;

.field private shotProfile:[F


# direct methods
.method static constructor <clinit>()V
    .locals 33

    .line 37
    const-string v31, "earlyUpload"

    const-string v32, "mappedResiduals"

    const-string v0, "setupAndRegistrationMs"

    const-string v1, "frameCheckMs"

    const-string v2, "featuresMs"

    const-string v3, "priorMs"

    const-string v4, "renderMs"

    const-string v5, "nativeMs"

    const-string v6, "peakRssKiB"

    const-string v7, "tiles"

    const-string v8, "graphCells"

    const-string v9, "haloCells"

    const-string v10, "frameInferenceMs"

    const-string v11, "mappedInputs"

    const-string v12, "copiedInputs"

    const-string v13, "lookaheadSubmitMs"

    const-string v14, "registeredFrames"

    const-string v15, "dngRasterWriteMs"

    const-string v16, "dngClippedSamples"

    const-string v17, "dngOffset"

    const-string v18, "dngBlack"

    const-string v19, "dngScale"

    const-string v20, "dngWhite"

    const-string v21, "renderExposureScale"

    const-string v22, "lensShadingMaps"

    const-string v23, "darktableEv"

    const-string v24, "meterSamples"

    const-string v25, "renderCpuMs"

    const-string v26, "renderWaitMs"

    const-string v27, "lookaheadWaitMs"

    const-string v28, "rawUploadMs"

    const-string v29, "mappedRawChunks"

    const-string v30, "prepareWaitMs"

    filled-new-array/range {v0 .. v32}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/prismraw/camera/N7Job;->STAGES:[Ljava/lang/String;

    .line 50
    invoke-static {}, Lcom/prismraw/camera/N7Job;->loadCompact()Z

    move-result v0

    sput-boolean v0, Lcom/prismraw/camera/N7Job;->COMPACT:Z

    .line 75
    new-instance v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>()V

    sput-object v0, Lcom/prismraw/camera/N7Job;->preparing:Ljava/util/concurrent/atomic/AtomicBoolean;

    return-void
.end method

.method private constructor <init>(Lcom/prismraw/camera/N7Job$Progress;Ljava/io/File;Lcom/prismraw/camera/N7CaptureDiagnostics;)V
    .locals 0

    .line 105
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 106
    iput-object p1, p0, Lcom/prismraw/camera/N7Job;->listener:Lcom/prismraw/camera/N7Job$Progress;

    .line 107
    iput-object p3, p0, Lcom/prismraw/camera/N7Job;->diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;
    invoke-virtual {p3, p2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->folder(Ljava/io/File;)V

    .line 108
    new-instance p1, Ljava/io/File;

    const-string p3, "alignment.log"

    invoke-direct {p1, p2, p3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object p1, p0, Lcom/prismraw/camera/N7Job;->alignmentLog:Ljava/io/File;

    .line 109
    return-void
.end method

.method static addExif(Ljava/io/File;Ljava/io/File;Landroid/hardware/camera2/CaptureResult;)V
    .locals 9

    .line 290
    const-string v0, "JCamN7"

    :try_start_0
    new-instance v1, Landroid/media/ExifInterface;

    invoke-virtual {p0}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v1, p0}, Landroid/media/ExifInterface;-><init>(Ljava/lang/String;)V

    .line 291
    const-string p0, "Orientation"

    const-string v2, "1"

    invoke-virtual {v1, p0, v2}, Landroid/media/ExifInterface;->setAttribute(Ljava/lang/String;Ljava/lang/String;)V

    .line 292
    const-string p0, "Software"

    const-string v2, "JCam 11.3 JSR-Nano"

    invoke-virtual {v1, p0, v2}, Landroid/media/ExifInterface;->setAttribute(Ljava/lang/String;Ljava/lang/String;)V

    .line 293
    const-string p0, "Make"

    sget-object v2, Landroid/os/Build;->MANUFACTURER:Ljava/lang/String;

    invoke-virtual {v1, p0, v2}, Landroid/media/ExifInterface;->setAttribute(Ljava/lang/String;Ljava/lang/String;)V

    .line 294
    const-string p0, "Model"

    sget-object v2, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v1, p0, v2}, Landroid/media/ExifInterface;->setAttribute(Ljava/lang/String;Ljava/lang/String;)V

    .line 295
    if-eqz p2, :cond_3

    .line 296
    sget-object p0, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p2, p0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/Long;

    .line 297
    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p2, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Integer;

    .line 298
    sget-object v3, Landroid/hardware/camera2/CaptureResult;->LENS_FOCAL_LENGTH:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p2, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Float;

    sget-object v4, Landroid/hardware/camera2/CaptureResult;->LENS_APERTURE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p2, v4}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/Float;

    .line 299
    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/lang/Long;->longValue()J

    move-result-wide v4

    const-wide/16 v6, 0x0

    cmp-long v4, v4, v6

    if-lez v4, :cond_0

    const-string v4, "ExposureTime"

    invoke-virtual {p0}, Ljava/lang/Long;->longValue()J

    move-result-wide v5

    long-to-double v5, v5

    const-wide v7, 0x3e112e0be826d695L    # 1.0E-9

    mul-double/2addr v5, v7

    invoke-static {v5, v6}, Ljava/lang/Double;->toString(D)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, v4, p0}, Landroid/media/ExifInterface;->setAttribute(Ljava/lang/String;Ljava/lang/String;)V

    .line 300
    :cond_0
    if-eqz v2, :cond_1

    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result p0

    if-lez p0, :cond_1

    const-string p0, "ISOSpeedRatings"

    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, p0, v2}, Landroid/media/ExifInterface;->setAttribute(Ljava/lang/String;Ljava/lang/String;)V

    .line 301
    :cond_1
    const/4 p0, 0x0

    if-eqz v3, :cond_2

    invoke-virtual {v3}, Ljava/lang/Float;->floatValue()F

    move-result v2

    cmpl-float v2, v2, p0

    if-lez v2, :cond_2

    const-string v2, "FocalLength"

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3}, Ljava/lang/Float;->floatValue()F

    move-result v3

    const/high16 v5, 0x447a0000    # 1000.0f

    mul-float/2addr v3, v5

    invoke-static {v3}, Ljava/lang/Math;->round(F)I

    move-result v3

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "/1000"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v2, v3}, Landroid/media/ExifInterface;->setAttribute(Ljava/lang/String;Ljava/lang/String;)V

    .line 302
    :cond_2
    if-eqz p2, :cond_3

    invoke-virtual {p2}, Ljava/lang/Float;->floatValue()F

    move-result v2

    cmpl-float p0, v2, p0

    if-lez p0, :cond_3

    const-string p0, "FNumber"

    invoke-static {p2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v1, p0, p2}, Landroid/media/ExifInterface;->setAttribute(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    .line 305
    :cond_3
    :try_start_1
    new-instance p0, Landroid/media/ExifInterface;

    invoke-virtual {p1}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Landroid/media/ExifInterface;-><init>(Ljava/lang/String;)V

    .line 306
    invoke-static {v1, p0}, Lcom/prismraw/camera/DngGuard;->copyTags(Landroid/media/ExifInterface;Landroid/media/ExifInterface;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 307
    :goto_0
    goto :goto_1

    :catch_0
    move-exception p0

    :try_start_2
    const-string p1, "Optional RAW EXIF unavailable"

    invoke-static {v0, p1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_0

    .line 308
    :goto_1
    invoke-virtual {v1}, Landroid/media/ExifInterface;->saveAttributes()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1

    .line 309
    goto :goto_2

    :catch_1
    move-exception p0

    const-string p1, "JPEG EXIF unavailable"

    invoke-static {v0, p1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 310
    :goto_2
    return-void
.end method

.method static available(Landroid/content/Context;)Z
    .locals 2

    .line 112
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;

    move-result-object p0

    iget-object p0, p0, Landroid/content/pm/ApplicationInfo;->nativeLibraryDir:Ljava/lang/String;

    const-string v1, "libJCamN7.so"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result p0

    return p0
.end method

.method private static native compactRaw(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static decodeBurst(Lcom/prismraw/camera/JsrSfBurst;Ljava/io/File;Lcom/prismraw/camera/NanoArchive;[I)[Lcom/prismraw/camera/N7Job$Decoded;
    .locals 22
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 544
    move-object/from16 v0, p0

    const/4 v1, 0x3

    invoke-static {v1}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;

    move-result-object v7

    .line 545
    new-instance v8, Ljava/util/ArrayList;

    iget-object v1, v0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v1, v1

    invoke-direct {v8, v1}, Ljava/util/ArrayList;-><init>(I)V

    .line 547
    const/4 v9, 0x0

    move v10, v9

    :goto_0
    const-wide/16 v11, 0x1

    const/4 v13, 0x1

    :try_start_0
    iget-object v1, v0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v1, v1

    if-ge v10, v1, :cond_0

    .line 548
    nop

    .line 549
    new-instance v14, Lcom/prismraw/camera/N7Job$$ExternalSyntheticLambda2;

    move-object v1, v14

    move-object/from16 v2, p0

    move v3, v10

    move-object/from16 v4, p1

    move-object/from16 v5, p2

    move-object/from16 v6, p3

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/N7Job$$ExternalSyntheticLambda2;-><init>(Lcom/prismraw/camera/JsrSfBurst;ILjava/io/File;Lcom/prismraw/camera/NanoArchive;[I)V

    invoke-interface {v7, v14}, Ljava/util/concurrent/ExecutorService;->submit(Ljava/util/concurrent/Callable;)Ljava/util/concurrent/Future;

    move-result-object v1

    invoke-interface {v8, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 547
    add-int/lit8 v10, v10, 0x1

    goto :goto_0

    .line 551
    :cond_0
    invoke-interface {v8}, Ljava/util/List;->size()I

    move-result v1

    new-array v2, v1, [Lcom/prismraw/camera/N7Job$Decoded;

    .line 552
    iget-object v0, v0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v0, v0, v9

    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v0, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 553
    move v3, v9

    :goto_1
    if-ge v3, v1, :cond_3

    .line 554
    invoke-interface {v8, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/util/concurrent/Future;

    invoke-interface {v4}, Ljava/util/concurrent/Future;->get()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/prismraw/camera/N7Job$Decoded;

    aput-object v4, v2, v3

    .line 555
    aget-object v5, v2, v9

    .line 556
    iget v6, v4, Lcom/prismraw/camera/N7Job$Decoded;->width:I

    iget v10, v5, Lcom/prismraw/camera/N7Job$Decoded;->width:I

    if-ne v6, v10, :cond_2

    iget v6, v4, Lcom/prismraw/camera/N7Job$Decoded;->height:I

    iget v10, v5, Lcom/prismraw/camera/N7Job$Decoded;->height:I

    if-ne v6, v10, :cond_2

    iget v6, v4, Lcom/prismraw/camera/N7Job$Decoded;->flip:I

    iget v10, v5, Lcom/prismraw/camera/N7Job$Decoded;->flip:I

    if-ne v6, v10, :cond_2

    iget-object v6, v4, Lcom/prismraw/camera/N7Job$Decoded;->phase:[I

    iget-object v5, v5, Lcom/prismraw/camera/N7Job$Decoded;->phase:[I

    .line 557
    invoke-static {v6, v5}, Ljava/util/Arrays;->equals([I[I)Z

    move-result v5

    if-eqz v5, :cond_2

    .line 558
    iget v5, v4, Lcom/prismraw/camera/N7Job$Decoded;->width:I

    iget v6, v4, Lcom/prismraw/camera/N7Job$Decoded;->height:I

    if-nez v0, :cond_1

    const/16 v10, 0x64

    goto :goto_2

    :cond_1
    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v10

    :goto_2
    move/from16 v19, v10

    iget-object v10, v4, Lcom/prismraw/camera/N7Job$Decoded;->phase:[I

    iget-object v4, v4, Lcom/prismraw/camera/N7Job$Decoded;->classic:Lorg/json/JSONArray;

    move-object/from16 v14, p1

    move v15, v3

    move/from16 v16, v1

    move/from16 v17, v5

    move/from16 v18, v6

    move-object/from16 v20, v10

    move-object/from16 v21, v4

    invoke-static/range {v14 .. v21}, Lcom/prismraw/camera/N7Job;->decodedReady(Ljava/io/File;IIIII[ILorg/json/JSONArray;)V

    .line 553
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    .line 557
    :cond_2
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u8fde\u62cd RAW \u7684\u5c3a\u5bf8\u3001\u65b9\u5411\u6216 CFA \u53d1\u751f\u53d8\u5316"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_0
    .catch Ljava/util/concurrent/ExecutionException; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 560
    :cond_3
    nop

    .line 567
    invoke-interface {v7}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 569
    nop

    .line 572
    :goto_3
    :try_start_1
    sget-object v0, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v7, v11, v12, v0}, Ljava/util/concurrent/ExecutorService;->awaitTermination(JLjava/util/concurrent/TimeUnit;)Z

    move-result v0
    :try_end_1
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_0

    if-eqz v0, :cond_5

    .line 577
    if-eqz v9, :cond_4

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    .line 560
    :cond_4
    return-object v2

    .line 575
    :cond_5
    goto :goto_3

    .line 573
    :catch_0
    move-exception v0

    .line 574
    nop

    .line 575
    move v9, v13

    goto :goto_3

    .line 567
    :catchall_0
    move-exception v0

    move-object v1, v0

    goto :goto_4

    .line 561
    :catch_1
    move-exception v0

    .line 562
    :try_start_2
    invoke-virtual {v0}, Ljava/util/concurrent/ExecutionException;->getCause()Ljava/lang/Throwable;

    move-result-object v1

    .line 563
    instance-of v2, v1, Ljava/lang/Exception;

    if-nez v2, :cond_7

    .line 564
    instance-of v2, v1, Ljava/lang/OutOfMemoryError;

    if-eqz v2, :cond_6

    check-cast v1, Ljava/lang/OutOfMemoryError;

    throw v1

    .line 565
    :cond_6
    throw v0

    .line 563
    :cond_7
    check-cast v1, Ljava/lang/Exception;

    throw v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 567
    :goto_4
    invoke-interface {v7}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 569
    nop

    .line 572
    :goto_5
    :try_start_3
    sget-object v0, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v7, v11, v12, v0}, Ljava/util/concurrent/ExecutorService;->awaitTermination(JLjava/util/concurrent/TimeUnit;)Z

    move-result v0
    :try_end_3
    .catch Ljava/lang/InterruptedException; {:try_start_3 .. :try_end_3} :catch_2

    if-eqz v0, :cond_9

    .line 577
    if-eqz v9, :cond_8

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    .line 578
    :cond_8
    throw v1

    .line 575
    :cond_9
    goto :goto_5

    .line 573
    :catch_2
    move-exception v0

    .line 574
    nop

    .line 575
    move v9, v13

    goto :goto_5
.end method

.method private static decodeFrame(Lcom/prismraw/camera/JsrSfBurst;ILjava/io/File;Lcom/prismraw/camera/NanoArchive;I)Lcom/prismraw/camera/N7Job$Decoded;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 582
    new-instance v0, Ljava/io/File;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, ".dng"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, p2, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 583
    nop

    .line 585
    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz p3, :cond_1

    .line 586
    if-nez p1, :cond_0

    move v3, v1

    goto :goto_0

    :cond_0
    move v3, v2

    :goto_0
    :try_start_0
    invoke-virtual {p3, p4, v0, v3}, Lcom/prismraw/camera/NanoArchive;->input(ILjava/io/File;Z)Ljava/io/File;

    move-result-object p3
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/SecurityException; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 587
    goto :goto_1

    :catch_0
    move-exception p3

    :try_start_1
    const-string p4, "JCamN7"

    const-string v3, "Recreate working DNG"

    invoke-static {p4, v3, p3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 589
    :cond_1
    const/4 p3, 0x0

    :goto_1
    if-nez p3, :cond_2

    .line 590
    nop

    .line 591
    new-instance p3, Ljava/io/BufferedOutputStream;

    new-instance p4, Ljava/io/FileOutputStream;

    invoke-direct {p4, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    const/high16 v3, 0x40000

    invoke-direct {p3, p4, v3}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;I)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 592
    :try_start_2
    invoke-static {p0, p1, p3}, Lcom/prismraw/camera/RawStore;->writeBurstFrame(Lcom/prismraw/camera/JsrSfBurst;ILjava/io/OutputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 593
    :try_start_3
    invoke-virtual {p3}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    move-object p3, v0

    goto :goto_3

    .line 591
    :catchall_0
    move-exception p0

    :try_start_4
    invoke-virtual {p3}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception p2

    :try_start_5
    invoke-virtual {p0, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw p0

    .line 617
    :catchall_2
    move-exception p0

    goto/16 :goto_5

    .line 595
    :cond_2
    :goto_3
    if-lez p1, :cond_5

    sget-boolean p0, Lcom/prismraw/camera/N7Job;->COMPACT:Z

    if-eqz p0, :cond_5

    .line 596
    invoke-virtual {p3}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p0

    new-instance p4, Ljava/io/File;

    invoke-static {p1}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v3

    invoke-direct {p4, p2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p4}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p4

    invoke-static {p0, p4}, Lcom/prismraw/camera/N7Job;->compactRaw(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 597
    if-eqz p0, :cond_4

    .line 598
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 599
    const-string p0, "phase"

    invoke-virtual {p2, p0}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p0

    .line 600
    new-instance p3, Lcom/prismraw/camera/N7Job$Decoded;

    invoke-virtual {p0, v2}, Lorg/json/JSONArray;->getInt(I)I

    move-result p4

    invoke-virtual {p0, v1}, Lorg/json/JSONArray;->getInt(I)I

    move-result v1

    const/4 v2, 0x2

    invoke-virtual {p0, v2}, Lorg/json/JSONArray;->getInt(I)I

    move-result v2

    const/4 v3, 0x3

    invoke-virtual {p0, v3}, Lorg/json/JSONArray;->getInt(I)I

    move-result p0

    filled-new-array {p4, v1, v2, p0}, [I

    move-result-object p0

    const-string p4, "classic"

    invoke-virtual {p2, p4}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p4

    invoke-direct {p3, p2, p0, p4}, Lcom/prismraw/camera/N7Job$Decoded;-><init>(Lorg/json/JSONObject;[ILorg/json/JSONArray;)V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 617
    if-eqz p1, :cond_3

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 600
    :cond_3
    return-object p3

    .line 602
    :cond_4
    :try_start_6
    new-instance p0, Ljava/io/File;

    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p4, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p4

    const-string v1, ".levels"

    invoke-virtual {p4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p4

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p4

    invoke-direct {p0, p2, p4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p0}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object p0

    invoke-static {p0}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z

    .line 604
    :cond_5
    const/high16 p0, 0x10000000

    invoke-static {p3, p0}, Landroid/os/ParcelFileDescriptor;->open(Ljava/io/File;I)Landroid/os/ParcelFileDescriptor;

    move-result-object p0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 605
    :try_start_7
    invoke-virtual {p0}, Landroid/os/ParcelFileDescriptor;->getFd()I

    move-result p3

    invoke-static {p3}, Lcom/prismraw/camera/NativeRaw;->open(I)J

    move-result-wide p3
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 607
    :try_start_8
    new-instance v1, Lorg/json/JSONObject;

    invoke-static {p3, p4}, Lcom/prismraw/camera/NativeRaw;->metadata(J)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 608
    new-instance v2, Ljava/io/File;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ".f32"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v2, p2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v2

    new-instance v3, Ljava/io/File;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, ".u8"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {v3, p2, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 609
    invoke-virtual {v3}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v3

    new-instance v4, Ljava/io/File;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, ".u16"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-direct {v4, p2, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v4}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p2

    .line 608
    invoke-static {p3, p4, v2, v3, p2}, Lcom/prismraw/camera/NativeRaw;->n7Mosaic(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)[I

    move-result-object p2

    .line 610
    new-instance v2, Lcom/prismraw/camera/N7Job$Decoded;

    new-instance v3, Lorg/json/JSONArray;

    invoke-static {p3, p4}, Lcom/prismraw/camera/NativeRaw;->classicSpec(J)Ljava/lang/String;

    move-result-object v4

    invoke-direct {v3, v4}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V

    invoke-direct {v2, v1, p2, v3}, Lcom/prismraw/camera/N7Job$Decoded;-><init>(Lorg/json/JSONObject;[ILorg/json/JSONArray;)V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    .line 612
    :try_start_9
    invoke-static {p3, p4}, Lcom/prismraw/camera/NativeRaw;->close(J)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_4

    .line 614
    if-eqz p0, :cond_6

    :try_start_a
    invoke-virtual {p0}, Landroid/os/ParcelFileDescriptor;->close()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_2

    .line 617
    :cond_6
    if-eqz p1, :cond_7

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 610
    :cond_7
    return-object v2

    .line 612
    :catchall_3
    move-exception p2

    :try_start_b
    invoke-static {p3, p4}, Lcom/prismraw/camera/NativeRaw;->close(J)V

    .line 613
    throw p2
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_4

    .line 604
    :catchall_4
    move-exception p2

    if-eqz p0, :cond_8

    :try_start_c
    invoke-virtual {p0}, Landroid/os/ParcelFileDescriptor;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_5

    goto :goto_4

    :catchall_5
    move-exception p0

    :try_start_d
    invoke-virtual {p2, p0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_8
    :goto_4
    throw p2
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_2

    .line 617
    :goto_5
    if-eqz p1, :cond_9

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 618
    :cond_9
    throw p0
.end method

.method private static decodedReady(Ljava/io/File;IIIII[ILorg/json/JSONArray;)V
    .locals 2

    .line 530
    const/4 v0, 0x2

    if-ge p2, v0, :cond_0

    return-void

    .line 532
    :cond_0
    :try_start_0
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "frame"

    invoke-virtual {v0, v1, p7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p7

    .line 533
    if-nez p1, :cond_1

    const-string v0, "width"

    invoke-virtual {p7, v0, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p3

    const-string v0, "height"

    invoke-virtual {p3, v0, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p3

    const-string p4, "count"

    invoke-virtual {p3, p4, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "cfa"

    new-instance p4, Lorg/json/JSONArray;

    invoke-direct {p4, p6}, Lorg/json/JSONArray;-><init>(Ljava/lang/Object;)V

    .line 534
    invoke-virtual {p2, p3, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "iso"

    invoke-virtual {p2, p3, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 535
    :cond_1
    new-instance p2, Ljava/io/File;

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p3

    const-string p4, ".ready.tmp"

    invoke-virtual {p3, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-direct {p2, p0, p3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 536
    invoke-virtual {p2}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object p3

    invoke-virtual {p7}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p4

    sget-object p5, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p4, p5}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p4

    const/4 p5, 0x0

    new-array p5, p5, [Ljava/nio/file/OpenOption;

    invoke-static {p3, p4, p5}, Ljava/nio/file/Files;->write(Ljava/nio/file/Path;[B[Ljava/nio/file/OpenOption;)Ljava/nio/file/Path;

    .line 537
    invoke-virtual {p2}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p2

    new-instance p3, Ljava/io/File;

    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p4, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p4

    const-string p5, ".ready"

    invoke-virtual {p4, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p4

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p4

    invoke-direct {p3, p0, p4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p3}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p0

    invoke-static {p2, p0}, Landroid/system/Os;->rename(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 540
    goto :goto_0

    .line 538
    :catch_0
    move-exception p0

    .line 539
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "Nano will use the final request for frame "

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "JCamN7"

    invoke-static {p2, p1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 541
    :goto_0
    return-void
.end method

.method private static encodeJpeg(Landroid/graphics/Bitmap;Ljava/io/File;I)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 313
    new-instance v0, Ljava/io/BufferedOutputStream;

    new-instance v1, Ljava/io/FileOutputStream;

    invoke-direct {v1, p1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v0, v1}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V

    .line 314
    :try_start_0
    sget-object p1, Landroid/graphics/Bitmap$CompressFormat;->JPEG:Landroid/graphics/Bitmap$CompressFormat;

    invoke-virtual {p0, p1, p2, v0}, Landroid/graphics/Bitmap;->compress(Landroid/graphics/Bitmap$CompressFormat;ILjava/io/OutputStream;)Z

    move-result p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p0, :cond_0

    .line 315
    invoke-virtual {v0}, Ljava/io/BufferedOutputStream;->close()V

    .line 316
    return-void

    .line 314
    :cond_0
    :try_start_1
    new-instance p0, Ljava/io/IOException;

    const-string p1, "JSR-Nano JPEG \u7f16\u7801\u5931\u8d25"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 313
    :catchall_0
    move-exception p0

    :try_start_2
    invoke-virtual {v0}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw p0
.end method

.method private static native expandRaw10(Ljava/nio/ByteBuffer;Ljava/nio/ByteBuffer;II)Z
.end method

.method private finishDng(Ljava/io/File;Ljava/lang/Process;)Ljava/io/File;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;,
            Ljava/lang/InterruptedException;
        }
    .end annotation

    .line 356
    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;
    iget-object v1, p0, Lcom/prismraw/camera/N7Job;->packer:Ljava/lang/Process;
    invoke-static {v0, p1, p2, v1}, Lcom/prismraw/camera/DngRecovery;->waitFor(Lcom/prismraw/camera/N7CaptureDiagnostics;Ljava/io/File;Ljava/lang/Process;Ljava/lang/Process;)I

    move-result p2

    .line 357
    new-instance v0, Ljava/io/File;

    const-string v1, "dng.log"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 358
    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v1

    const-wide/16 v3, 0x0

    cmp-long v1, v1, v3

    if-lez v1, :cond_0

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v1

    const-wide/32 v3, 0x10000

    cmp-long v1, v1, v3

    if-gez v1, :cond_0

    .line 359
    invoke-virtual {v0}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v0

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-static {v0, v1}, Ljava/nio/file/Files;->readAllLines(Ljava/nio/file/Path;Ljava/nio/charset/Charset;)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    const-string v2, "JCamN7"

    invoke-static {v2, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 361
    :cond_0
    if-nez p2, :cond_1

    .line 362
    new-instance p2, Ljava/io/File;

    const-string v0, "result.dng"

    invoke-direct {p2, p1, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object p2

    .line 361
    :cond_1
    new-instance p1, Ljava/io/IOException;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "JSR-Nano DNG \u5c01\u88c5\u5931\u8d25\uff0c\u9000\u51fa\u7801 "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private finishPreparation()V
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 92
    invoke-virtual {p0}, Lcom/prismraw/camera/N7Job;->awaitAlignment()V

    .line 93
    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->noiseReference:Lcom/prismraw/camera/N7Job$Decoded;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->measurements:Lorg/json/JSONObject;

    if-nez v0, :cond_0

    .line 94
    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->alignmentLog:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v2

    iget-object v3, p0, Lcom/prismraw/camera/N7Job;->noiseReference:Lcom/prismraw/camera/N7Job$Decoded;

    iget v4, p0, Lcom/prismraw/camera/N7Job;->noiseFrames:I

    iget-object v5, p0, Lcom/prismraw/camera/N7Job;->shotProfile:[F

    iget-boolean v6, p0, Lcom/prismraw/camera/N7Job;->measureEnabled:Z

    move-object v1, p0

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/N7Job;->temporalNoise(Ljava/io/File;Lcom/prismraw/camera/N7Job$Decoded;I[FZ)Lorg/json/JSONObject;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/N7Job;->measurements:Lorg/json/JSONObject;

    .line 96
    :cond_0
    invoke-direct {p0}, Lcom/prismraw/camera/N7Job;->preparingFusion()V

    return-void
.end method

.method static synthetic lambda$decodeBurst$2(Lcom/prismraw/camera/JsrSfBurst;ILjava/io/File;Lcom/prismraw/camera/NanoArchive;[I)Lcom/prismraw/camera/N7Job$Decoded;
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 549
    aget p4, p4, p1

    invoke-static {p0, p1, p2, p3, p4}, Lcom/prismraw/camera/N7Job;->decodeFrame(Lcom/prismraw/camera/JsrSfBurst;ILjava/io/File;Lcom/prismraw/camera/NanoArchive;I)Lcom/prismraw/camera/N7Job$Decoded;

    move-result-object p0

    return-object p0
.end method

.method static synthetic lambda$merge$1(Lcom/prismraw/camera/N7Job;Lcom/prismraw/camera/N7Htp$Job;Ljava/io/File;Ljava/io/File;III[I[F[DLcom/prismraw/camera/JsrSfBurst;Landroid/graphics/Bitmap;Landroid/content/Context;)[D
    .locals 15
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 201
    move-object/from16 v0, p10

    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v2

    invoke-virtual/range {p3 .. p3}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v3

    iget v10, v0, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    iget-boolean v13, v0, Lcom/prismraw/camera/JsrSfBurst;->artifact:Z

    .line 202
    invoke-virtual/range {p12 .. p12}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v14

    .line 201
    const/16 v12, 0x140

    move-object v0, p0

    move-object/from16 v1, p1

    move/from16 v4, p4

    move/from16 v5, p5

    move/from16 v6, p6

    move-object/from16 v7, p7

    move-object/from16 v8, p8

    move-object/from16 v9, p9

    move-object/from16 v11, p11

    invoke-virtual/range {v0 .. v14}, Lcom/prismraw/camera/N7Job;->runNative(Lcom/prismraw/camera/N7Htp$Job;Ljava/lang/String;Ljava/lang/String;III[I[F[DFLandroid/graphics/Bitmap;IZLandroid/content/res/AssetManager;)[D

    move-result-object v0

    return-object v0
.end method

.method static synthetic lambda$warm$0(Ljava/io/File;)V
    .locals 2

    .line 80
    :try_start_0
    invoke-virtual {p0}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/prismraw/camera/N7Job;->warmNative(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 81
    goto :goto_0

    :catchall_0
    move-exception p0

    sget-object v0, Lcom/prismraw/camera/N7Job;->preparing:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    const-string v0, "JCamN7"

    const-string v1, "N7 OpenCL warmup"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 82
    :goto_0
    return-void
.end method

.method private static loadCompact()Z
    .locals 3

    .line 52
    :try_start_0
    const-string v0, "JCamN7Raw"

    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    const/4 v0, 0x1

    return v0

    .line 53
    :catch_0
    move-exception v0

    const-string v1, "JCamN7"

    const-string v2, "N7 compact decoder unavailable"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    const/4 v0, 0x0

    return v0
.end method

.method static merge(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;[ILcom/prismraw/camera/N7CaptureDiagnostics;Lcom/prismraw/camera/N7Job$Progress;Ljava/util/function/Consumer;)Lcom/prismraw/camera/RawStore$Saved;
    .locals 55
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            "Lcom/prismraw/camera/JsrSfBurst;",
            "[I",
            "Lcom/prismraw/camera/N7CaptureDiagnostics;",
            "Lcom/prismraw/camera/N7Job$Progress;",
            "Ljava/util/function/Consumer<",
            "Lcom/prismraw/camera/N7Htp$Fallback;",
            ">;)",
            "Lcom/prismraw/camera/RawStore$Saved;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 128
    move-object/from16 v15, p0

    move-object/from16 v14, p1

    move-object/from16 v13, p3

    move-object/from16 v1, p5

    const-string v12, "JSR-Nano Fast-steered EMA 274258"

    const-string v11, "Nano20 sidecar collection failed"

    const-string v10, "JCamN7"

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v16

    .line 129
    const-string v2, "\u52a0\u8f7d JSR-Nano \u539f\u751f\u5e93"

    invoke-virtual {v13, v2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 131
    :try_start_0
    invoke-static {v10}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/UnsatisfiedLinkError; {:try_start_0 .. :try_end_0} :catch_29

    .line 134
    nop

    .line 135
    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getCacheDir()Ljava/io/File;

    move-result-object v2

    invoke-virtual {v2}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v2

    const-string v3, "n7-"

    const/4 v9, 0x0

    new-array v4, v9, [Ljava/nio/file/attribute/FileAttribute;

    invoke-static {v2, v3, v4}, Ljava/nio/file/Files;->createTempDirectory(Ljava/nio/file/Path;Ljava/lang/String;[Ljava/nio/file/attribute/FileAttribute;)Ljava/nio/file/Path;

    move-result-object v2

    invoke-interface {v2}, Ljava/nio/file/Path;->toFile()Ljava/io/File;

    move-result-object v8

    .line 136
    iget-object v7, v14, Lcom/prismraw/camera/JsrSfBurst;->nanoArchive:Lcom/prismraw/camera/NanoArchive;

    .line 137
    new-instance v6, Lcom/prismraw/camera/N7Job;

    move-object/from16 v2, p4

    invoke-direct {v6, v2, v8, v13}, Lcom/prismraw/camera/N7Job;-><init>(Lcom/prismraw/camera/N7Job$Progress;Ljava/io/File;Lcom/prismraw/camera/N7CaptureDiagnostics;)V

    .line 138
    nop

    .line 139
    nop

    .line 141
    const/16 v26, 0x0

    :try_start_1
    invoke-virtual/range {p1 .. p2}, Lcom/prismraw/camera/JsrSfBurst;->select([I)Lcom/prismraw/camera/JsrSfBurst;

    move-result-object v5

    .line 142
    move-object/from16 v4, p1
    invoke-static {v4, v5, v8}, Lcom/prismraw/camera/NanoHdr;->stage(Lcom/prismraw/camera/JsrSfBurst;Lcom/prismraw/camera/JsrSfBurst;Ljava/io/File;)V
    new-instance v4, Ljava/io/File;

    const-string v2, "kernels.cl"

    invoke-direct {v4, v8, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 143
    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v2

    const-string v3, "n7v5/kernels.cl"

    invoke-virtual {v2, v3}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v2
    :try_end_1
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1 .. :try_end_1} :catch_27
    .catchall {:try_start_1 .. :try_end_1} :catchall_37

    .line 144
    :try_start_2
    invoke-virtual {v4}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v3
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_34

    move-object/from16 v18, v11

    :try_start_3
    new-array v11, v9, [Ljava/nio/file/CopyOption;

    invoke-static {v2, v3, v11}, Ljava/nio/file/Files;->copy(Ljava/io/InputStream;Ljava/nio/file/Path;[Ljava/nio/file/CopyOption;)J
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_33

    .line 145
    if-eqz v2, :cond_0

    :try_start_4
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catch Ljava/lang/OutOfMemoryError; {:try_start_4 .. :try_end_4} :catch_0
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    goto :goto_0

    .line 276
    :catchall_0
    move-exception v0

    move-object v1, v0

    move-object/from16 v11, v18

    move-object/from16 v9, v26

    move-object/from16 v54, v7

    move-object v7, v6

    move-object v6, v10

    move-object v10, v8

    move-object/from16 v8, v54

    goto/16 :goto_4b

    .line 273
    :catch_0
    move-exception v0

    move-object v2, v0

    move-object/from16 v11, v18

    move-object/from16 v1, v26

    move-object/from16 v54, v7

    move-object v7, v6

    move-object v6, v10

    move-object v10, v8

    move-object/from16 v8, v54

    goto/16 :goto_49

    .line 146
    :cond_0
    :goto_0
    :try_start_5
    invoke-static {v4}, Lcom/prismraw/camera/N7Job;->warm(Ljava/io/File;)V

    .line 147
    invoke-static {v15, v1}, Lcom/prismraw/camera/N7Htp;->prewarm(Landroid/content/Context;Ljava/util/function/Consumer;)V

    .line 148
    iget-object v2, v5, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    aget-object v2, v2, v9

    iget v2, v2, Lcom/prismraw/camera/JsrSfBurst$Frame;->width:I

    int-to-long v2, v2

    iget-object v11, v5, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    aget-object v11, v11, v9

    iget v11, v11, Lcom/prismraw/camera/JsrSfBurst$Frame;->height:I
    :try_end_5
    .catch Ljava/lang/OutOfMemoryError; {:try_start_5 .. :try_end_5} :catch_25
    .catchall {:try_start_5 .. :try_end_5} :catchall_32

    move-object/from16 v19, v10

    int-to-long v9, v11

    mul-long/2addr v2, v9

    .line 151
    :try_start_6
    sget-boolean v9, Lcom/prismraw/camera/N7Job;->COMPACT:Z
    :try_end_6
    .catch Ljava/lang/OutOfMemoryError; {:try_start_6 .. :try_end_6} :catch_24
    .catchall {:try_start_6 .. :try_end_6} :catchall_31

    const/4 v11, 0x2

    if-eqz v9, :cond_1

    :try_start_7
    iget-object v9, v5, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v9, v9

    mul-int/2addr v9, v11

    add-int/lit8 v9, v9, 0x3e

    const/16 v10, 0x4a

    invoke-static {v10, v9}, Ljava/lang/Math;->max(II)I

    move-result v9
    :try_end_7
    .catch Ljava/lang/OutOfMemoryError; {:try_start_7 .. :try_end_7} :catch_1
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    goto :goto_1

    .line 276
    :catchall_1
    move-exception v0

    move-object v1, v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v9, v26

    move-object v8, v7

    move-object v7, v6

    move-object/from16 v6, v19

    goto/16 :goto_4b

    .line 273
    :catch_1
    move-exception v0

    move-object v2, v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v1, v26

    move-object v8, v7

    move-object v7, v6

    move-object/from16 v6, v19

    goto/16 :goto_49

    .line 151
    :cond_1
    :try_start_8
    iget-object v9, v5, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v9, v9

    mul-int/lit8 v9, v9, 0x7

    add-int/lit8 v9, v9, 0x3a

    :goto_1
    int-to-long v9, v9

    mul-long/2addr v9, v2

    .line 152
    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    move-object/from16 v21, v12

    const-string v12, "\u89e3\u7801 RAW  \u4e34\u65f6\u7a7a\u95f4\u53ef\u7528="

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v8}, Ljava/io/File;->getUsableSpace()J

    move-result-wide v14

    invoke-virtual {v11, v14, v15}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v11

    const-string v12, "  \u9884\u8ba1\u6240\u9700="

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v11

    const-string v12, " \u5b57\u8282"

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v13, v11}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 153
    invoke-virtual {v8}, Ljava/io/File;->getUsableSpace()J

    move-result-wide v11
    :try_end_8
    .catch Ljava/lang/OutOfMemoryError; {:try_start_8 .. :try_end_8} :catch_24
    .catchall {:try_start_8 .. :try_end_8} :catchall_31

    cmp-long v9, v11, v9

    if-ltz v9, :cond_13

    .line 157
    :try_start_9
    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v9

    const-string v10, "n7_align.py"

    iget-object v11, v6, Lcom/prismraw/camera/N7Job;->alignmentLog:Ljava/io/File;

    invoke-static {v9, v8, v10, v11}, Lcom/prismraw/camera/JsrSfProcessor;->engine(Landroid/content/Context;Ljava/io/File;Ljava/lang/String;Ljava/io/File;)Ljava/lang/ProcessBuilder;

    move-result-object v9

    .line 158
    invoke-virtual {v9}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object v9

    iput-object v9, v6, Lcom/prismraw/camera/N7Job;->matcher:Ljava/lang/Process;

    .line 159
    move-object/from16 v9, p2

    invoke-static {v5, v8, v7, v9}, Lcom/prismraw/camera/N7Job;->decodeBurst(Lcom/prismraw/camera/JsrSfBurst;Ljava/io/File;Lcom/prismraw/camera/NanoArchive;[I)[Lcom/prismraw/camera/N7Job$Decoded;

    move-result-object v15
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_30

    .line 161
    :try_start_a
    invoke-virtual/range {p1 .. p1}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 162
    nop

    .line 163
    const/4 v9, 0x0

    aget-object v10, v15, v9

    .line 164
    iget v14, v10, Lcom/prismraw/camera/N7Job$Decoded;->width:I

    iget v12, v10, Lcom/prismraw/camera/N7Job$Decoded;->height:I

    iget v11, v10, Lcom/prismraw/camera/N7Job$Decoded;->flip:I

    .line 165
    iget-object v9, v10, Lcom/prismraw/camera/N7Job$Decoded;->phase:[I

    .line 166
    move-object/from16 v22, v4

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    :try_end_a
    .catch Ljava/lang/OutOfMemoryError; {:try_start_a .. :try_end_a} :catch_24
    .catchall {:try_start_a .. :try_end_a} :catchall_31

    move-object/from16 v23, v6

    :try_start_b
    const-string v6, "RAW \u51c6\u5907\u5b8c\u6210  "

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v14}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v6, "\u00d7"

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v6, "  CFA="

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-static {v9}, Ljava/util/Arrays;->toString([I)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v6, "  flip="

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v11}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v6, "  DIS ARM NEON \u914d\u51c6\u4e2d"

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v13, v4}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 168
    iget-object v4, v5, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v4, v4

    mul-int/lit8 v4, v4, 0x8

    new-array v6, v4, [F

    .line 169
    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/N7Job;->temporalNoiseEnabled(Landroid/content/Context;)Z

    move-result v4

    .line 170
    invoke-static {v5, v6}, Lcom/prismraw/camera/N7Job;->noiseProfile(Lcom/prismraw/camera/JsrSfBurst;[F)V
    :try_end_b
    .catch Ljava/lang/OutOfMemoryError; {:try_start_b .. :try_end_b} :catch_23
    .catchall {:try_start_b .. :try_end_b} :catchall_2f

    .line 171
    if-eqz v7, :cond_2

    :try_start_c
    invoke-virtual {v7, v6}, Lcom/prismraw/camera/NanoArchive;->initial([F)V
    :try_end_c
    .catch Ljava/lang/OutOfMemoryError; {:try_start_c .. :try_end_c} :catch_2
    .catchall {:try_start_c .. :try_end_c} :catchall_2

    goto :goto_2

    .line 276
    :catchall_2
    move-exception v0

    move-object v1, v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    move-object/from16 v9, v26

    move-object v8, v7

    move-object/from16 v7, v23

    goto/16 :goto_4b

    .line 273
    :catch_2
    move-exception v0

    move-object v2, v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    move-object/from16 v1, v26

    move-object v8, v7

    move-object/from16 v7, v23

    goto/16 :goto_49

    .line 172
    :cond_2
    :goto_2
    move-object/from16 v24, v9

    :try_start_d
    iget-object v9, v10, Lcom/prismraw/camera/N7Job$Decoded;->metadata:Lorg/json/JSONObject;
    :try_end_d
    .catch Ljava/lang/OutOfMemoryError; {:try_start_d .. :try_end_d} :catch_23
    .catchall {:try_start_d .. :try_end_d} :catchall_2f

    move-object/from16 v25, v7

    :try_start_e
    new-instance v7, Lcom/prismraw/camera/EditRecipe;

    invoke-direct {v7}, Lcom/prismraw/camera/EditRecipe;-><init>()V

    invoke-static {v9, v7}, Lcom/prismraw/camera/DngColor;->cameraToSrgb(Lorg/json/JSONObject;Lcom/prismraw/camera/EditRecipe;)[D

    move-result-object v9

    .line 173
    nop

    .line 174
    move-object/from16 v27, v6

    const/4 v6, 0x0

    const/4 v7, 0x1

    :goto_3
    move-object/from16 v28, v10

    array-length v10, v15
    :try_end_e
    .catch Ljava/lang/OutOfMemoryError; {:try_start_e .. :try_end_e} :catch_22
    .catchall {:try_start_e .. :try_end_e} :catchall_2e

    const-string v1, ".levels"

    if-ge v7, v10, :cond_4

    :try_start_f
    new-instance v10, Ljava/io/File;

    move/from16 v29, v12

    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v12, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v10, v8, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v10}, Ljava/io/File;->isFile()Z

    move-result v1
    :try_end_f
    .catch Ljava/lang/OutOfMemoryError; {:try_start_f .. :try_end_f} :catch_3
    .catchall {:try_start_f .. :try_end_f} :catchall_3

    if-eqz v1, :cond_3

    add-int/lit8 v6, v6, 0x1

    :cond_3
    add-int/lit8 v7, v7, 0x1

    move-object/from16 v1, p5

    move-object/from16 v10, v28

    move/from16 v12, v29

    goto :goto_3

    .line 276
    :catchall_3
    move-exception v0

    move-object v1, v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    move-object/from16 v7, v23

    move-object/from16 v8, v25

    goto/16 :goto_45

    .line 273
    :catch_3
    move-exception v0

    move-object v2, v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    move-object/from16 v7, v23

    move-object/from16 v8, v25

    goto/16 :goto_48

    .line 175
    :cond_4
    move/from16 v29, v12

    :try_start_10
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "JSR-Nano \u7d27\u51d1\u8f85\u52a9\u5e27="

    invoke-virtual {v7, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " / "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    array-length v7, v15

    const/4 v10, 0x1

    sub-int/2addr v7, v10

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v13, v6}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 176
    invoke-virtual {v8}, Ljava/io/File;->getUsableSpace()J

    move-result-wide v6

    const-wide/16 v30, 0x34

    mul-long v30, v30, v2

    cmp-long v6, v6, v30

    if-ltz v6, :cond_12

    .line 177
    invoke-static {v5, v15, v9, v8, v4}, Lcom/prismraw/camera/N7Job;->publishAlignment(Lcom/prismraw/camera/JsrSfBurst;[Lcom/prismraw/camera/N7Job$Decoded;[DLjava/io/File;Z)V

    .line 178
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v6

    sub-long v6, v6, v16

    .line 179
    const/4 v12, 0x5

    if-eq v11, v12, :cond_6

    const/4 v12, 0x6

    if-ne v11, v12, :cond_5

    goto :goto_4

    :cond_5
    const/4 v10, 0x0

    goto :goto_4

    :cond_6
    const/4 v12, 0x6

    .line 180
    :goto_4
    if-eqz v10, :cond_7

    move/from16 v31, v29

    goto :goto_5

    :cond_7
    move/from16 v31, v14

    :goto_5
    move-object/from16 p2, v15

    const/16 v32, 0x2

    mul-int/lit8 v15, v31, 0x2

    .line 181
    if-eqz v10, :cond_8

    move v10, v14

    goto :goto_6

    :cond_8
    move/from16 v10, v29

    :goto_6
    mul-int v10, v10, v32

    .line 182
    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    move-object/from16 p4, v1

    const-string v1, "Input ready: "

    invoke-virtual {v12, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v12, v5, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v12, v12

    invoke-virtual {v1, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v12, " x "

    invoke-virtual {v1, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v14}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v12, "x"

    invoke-virtual {v1, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    move/from16 v12, v29

    invoke-virtual {v1, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    move-object/from16 v29, v9

    const-string v9, " in "

    invoke-virtual {v1, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v9, " ms"

    invoke-virtual {v1, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1
    :try_end_10
    .catch Ljava/lang/OutOfMemoryError; {:try_start_10 .. :try_end_10} :catch_22
    .catchall {:try_start_10 .. :try_end_10} :catchall_2e

    move-object/from16 v9, v19

    :try_start_11
    invoke-static {v9, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 183
    invoke-static {v15, v10, v13}, Lcom/prismraw/camera/DngFirst;->nanoBitmap(IILcom/prismraw/camera/N7CaptureDiagnostics;)Landroid/graphics/Bitmap;

    move-result-object v1
    :try_end_11
    .catch Ljava/lang/OutOfMemoryError; {:try_start_11 .. :try_end_11} :catch_21
    .catchall {:try_start_11 .. :try_end_11} :catchall_2d

    .line 184
    :try_start_12
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v33
    :try_end_12
    .catch Ljava/lang/OutOfMemoryError; {:try_start_12 .. :try_end_12} :catch_20
    .catchall {:try_start_12 .. :try_end_12} :catchall_2c

    .line 185
    move-object/from16 v36, p4

    move-object/from16 p4, v1

    move/from16 v35, v15

    move-object/from16 v15, p0

    move-object/from16 v1, p5

    :try_start_13
    invoke-direct/range {v23 .. v23}, Lcom/prismraw/camera/N7Job;->preparingBackend()V

    invoke-static {v15, v1, v13}, Lcom/prismraw/camera/N7Htp;->openJob(Landroid/content/Context;Ljava/util/function/Consumer;Lcom/prismraw/camera/N7CaptureDiagnostics;)Lcom/prismraw/camera/N7Htp$Job;

    move-result-object v1
    :try_end_13
    .catch Ljava/lang/OutOfMemoryError; {:try_start_13 .. :try_end_13} :catch_1f
    .catchall {:try_start_13 .. :try_end_13} :catchall_2b

    .line 186
    move-wide/from16 v37, v6

    :try_start_14
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "\u540e\u7aef "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v1}, Lcom/prismraw/camera/N7Htp$Job;->backend()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, "  \u8de8\u5e27\u4f30\u566a="

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v13, v6}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 187
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v6
    :try_end_14
    .catch Ljava/lang/OutOfMemoryError; {:try_start_14 .. :try_end_14} :catch_1e
    .catchall {:try_start_14 .. :try_end_14} :catchall_2a

    sub-long v6, v6, v33

    .line 188
    move-wide/from16 v33, v6

    move-object/from16 v6, v23

    move-object/from16 v7, v28

    :try_start_15
    iput-object v7, v6, Lcom/prismraw/camera/N7Job;->noiseReference:Lcom/prismraw/camera/N7Job$Decoded;

    .line 189
    iget-object v7, v5, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v7, v7

    iput v7, v6, Lcom/prismraw/camera/N7Job;->noiseFrames:I

    .line 190
    move-object/from16 v7, v27

    iput-object v7, v6, Lcom/prismraw/camera/N7Job;->shotProfile:[F

    .line 191
    iput-boolean v4, v6, Lcom/prismraw/camera/N7Job;->measureEnabled:Z

    invoke-direct/range {v23 .. v23}, Lcom/prismraw/camera/N7Job;->waitingAlignment()V

    .line 192
    const-string v4, "\u5f00\u59cb\u539f\u751f\u878d\u5408\u53ca\u7b49\u5f85\u914d\u51c6"

    invoke-virtual {v13, v4}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V
    :try_end_15
    .catch Ljava/lang/OutOfMemoryError; {:try_start_15 .. :try_end_15} :catch_1d
    .catchall {:try_start_15 .. :try_end_15} :catchall_29

    .line 193
    if-nez v25, :cond_a

    :try_start_16
    invoke-virtual/range {p3 .. p3}, Lcom/prismraw/camera/N7CaptureDiagnostics;->enabled()Z

    move-result v4
    :try_end_16
    .catch Ljava/lang/OutOfMemoryError; {:try_start_16 .. :try_end_16} :catch_4
    .catchall {:try_start_16 .. :try_end_16} :catchall_4

    if-eqz v4, :cond_9

    goto :goto_7

    :cond_9
    move-object/from16 p5, v1

    move-object/from16 v27, v7

    goto/16 :goto_c

    .line 276
    :catchall_4
    move-exception v0

    move-object/from16 v26, v1

    move-object v7, v6

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    goto/16 :goto_3c

    .line 273
    :catch_4
    move-exception v0

    goto :goto_9

    .line 194
    :cond_a
    :goto_7
    :try_start_17
    new-instance v4, Ljava/io/File;
    :try_end_17
    .catch Ljava/io/IOException; {:try_start_17 .. :try_end_17} :catch_8
    .catch Ljava/lang/OutOfMemoryError; {:try_start_17 .. :try_end_17} :catch_7
    .catchall {:try_start_17 .. :try_end_17} :catchall_6

    move-object/from16 p5, v1

    :try_start_18
    const-string v1, "n7-diagnostics"

    invoke-direct {v4, v8, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v4}, Ljava/io/File;->createNewFile()Z
    :try_end_18
    .catch Ljava/io/IOException; {:try_start_18 .. :try_end_18} :catch_6
    .catch Ljava/lang/OutOfMemoryError; {:try_start_18 .. :try_end_18} :catch_5
    .catchall {:try_start_18 .. :try_end_18} :catchall_5

    .line 195
    move-object/from16 v27, v7

    goto :goto_c

    .line 276
    :catchall_5
    move-exception v0

    goto :goto_8

    .line 273
    :catch_5
    move-exception v0

    move-object/from16 v26, p4

    move-object/from16 v1, p5

    goto :goto_a

    .line 195
    :catch_6
    move-exception v0

    goto :goto_b

    .line 276
    :catchall_6
    move-exception v0

    move-object/from16 p5, v1

    :goto_8
    move-object/from16 v26, p5

    move-object v1, v0

    move-object v7, v6

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v8, v25

    move-object/from16 v9, p4

    goto/16 :goto_4b

    .line 273
    :catch_7
    move-exception v0

    move-object/from16 p5, v1

    :goto_9
    move-object/from16 v26, p4

    :goto_a
    move-object v2, v0

    move-object v7, v6

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v8, v25

    goto/16 :goto_49

    .line 195
    :catch_8
    move-exception v0

    move-object/from16 p5, v1

    :goto_b
    move-object v1, v0

    :try_start_19
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    move-object/from16 v27, v7

    const-string v7, "\u65e0\u6cd5\u542f\u7528\u70ed\u529b\u56fe  "

    invoke-virtual {v4, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v13, v1}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 197
    :goto_c
    iget-object v1, v5, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v1, v1
    :try_end_19
    .catch Ljava/lang/OutOfMemoryError; {:try_start_19 .. :try_end_19} :catch_1c
    .catchall {:try_start_19 .. :try_end_19} :catchall_28

    const/16 v4, 0x32

    if-gt v1, v4, :cond_b

    const-wide/32 v39, 0xf42400

    cmp-long v1, v2, v39

    if-gtz v1, :cond_b

    .line 198
    :try_start_1a
    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v1

    invoke-direct {v6, v1, v8}, Lcom/prismraw/camera/N7Job;->startPacker(Landroid/content/Context;Ljava/io/File;)V
    :try_end_1a
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1a .. :try_end_1a} :catch_5
    .catchall {:try_start_1a .. :try_end_1a} :catchall_5

    .line 199
    :cond_b
    nop

    .line 200
    nop

    .line 201
    :try_start_1b
    new-instance v7, Lcom/prismraw/camera/N7Job$$ExternalSyntheticLambda0;
    :try_end_1b
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1b .. :try_end_1b} :catch_1c
    .catchall {:try_start_1b .. :try_end_1b} :catchall_28

    move-object/from16 v4, p4

    move-object/from16 v2, p5

    move-object v1, v7

    move-object v2, v6

    move-object/from16 v3, p5

    move-object/from16 v4, v22

    move-object/from16 v28, v5

    move-object v5, v8

    move-object v15, v6

    move-object/from16 v19, v27

    move-wide/from16 v43, v33

    move-wide/from16 v41, v37

    move v6, v14

    move-object/from16 v27, v15

    move-object/from16 v45, v25

    move-object v15, v7

    move v7, v12

    move-object/from16 v46, v8

    move v8, v11

    move-object/from16 v22, v9

    move-object/from16 v20, v29

    const/16 v29, 0x0

    move-object/from16 v9, v24

    move/from16 v47, v10

    move-object/from16 v48, v22

    move-object/from16 v10, v19

    move/from16 v49, v11

    move-object/from16 v50, v18

    move-object/from16 v11, v20

    move/from16 v51, v12

    move-object/from16 v52, v21

    const/16 v18, 0x6

    const/16 v20, 0x5

    move-object/from16 v12, v28

    move-object/from16 v13, p4

    move/from16 v53, v14

    move-object/from16 v14, p0

    :try_start_1c
    invoke-direct/range {v1 .. v14}, Lcom/prismraw/camera/N7Job$$ExternalSyntheticLambda0;-><init>(Lcom/prismraw/camera/N7Job;Lcom/prismraw/camera/N7Htp$Job;Ljava/io/File;Ljava/io/File;III[I[F[DLcom/prismraw/camera/JsrSfBurst;Landroid/graphics/Bitmap;Landroid/content/Context;)V
    :try_end_1c
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1c .. :try_end_1c} :catch_1b
    .catchall {:try_start_1c .. :try_end_1c} :catchall_27

    move-object/from16 v1, p5

    :try_start_1d
    invoke-virtual {v1, v15}, Lcom/prismraw/camera/N7Htp$Job;->fuse(Ljava/util/concurrent/Callable;)[D

    move-result-object v2
    :try_end_1d
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1d .. :try_end_1d} :catch_1a
    .catchall {:try_start_1d .. :try_end_1d} :catchall_26

    .line 203
    move-object/from16 v3, v27

    :try_start_1e
    iget-object v4, v3, Lcom/prismraw/camera/N7Job;->measurements:Lorg/json/JSONObject;

    .line 204
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "\u878d\u5408\u566a\u58f0\u7cfb\u6570="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-static/range {v19 .. v19}, Ljava/util/Arrays;->toString([F)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    move-object/from16 v6, p3

    invoke-virtual {v6, v5}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 205
    invoke-virtual {v1}, Lcom/prismraw/camera/N7Htp$Job;->releaseAfterFusion()V

    .line 206
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "\u539f\u751f\u878d\u5408\u5b8c\u6210  "

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    aget-wide v7, v2, v20

    invoke-static {v7, v8}, Ljava/lang/Math;->round(D)J

    move-result-wide v7

    invoke-virtual {v5, v7, v8}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v7, " ms  \u5cf0\u503c RSS="

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    aget-wide v7, v2, v18

    double-to-long v7, v7

    invoke-virtual {v5, v7, v8}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v7, " KiB"

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v6, v5}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 207
    move/from16 v9, v29

    :goto_d
    move-object/from16 v5, p2

    array-length v7, v5
    :try_end_1e
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1e .. :try_end_1e} :catch_19
    .catchall {:try_start_1e .. :try_end_1e} :catchall_25

    if-ge v9, v7, :cond_c

    .line 208
    :try_start_1f
    new-instance v7, Ljava/io/File;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v10, ".f32"

    invoke-virtual {v8, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8
    :try_end_1f
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1f .. :try_end_1f} :catch_a
    .catchall {:try_start_1f .. :try_end_1f} :catchall_8

    move-object/from16 v10, v46

    :try_start_20
    invoke-direct {v7, v10, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v7}, Ljava/io/File;->delete()Z

    .line 209
    new-instance v7, Ljava/io/File;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v11, ".u8"

    invoke-virtual {v8, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-direct {v7, v10, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v7}, Ljava/io/File;->delete()Z

    .line 210
    new-instance v7, Ljava/io/File;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v11, ".u16"

    invoke-virtual {v8, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-direct {v7, v10, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v7}, Ljava/io/File;->delete()Z

    .line 211
    new-instance v7, Ljava/io/File;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v8

    move-object/from16 v11, v36

    invoke-virtual {v8, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-direct {v7, v10, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v7}, Ljava/io/File;->delete()Z
    :try_end_20
    .catch Ljava/lang/OutOfMemoryError; {:try_start_20 .. :try_end_20} :catch_9
    .catchall {:try_start_20 .. :try_end_20} :catchall_7

    .line 207
    add-int/lit8 v9, v9, 0x1

    move-object/from16 p2, v5

    move-object/from16 v46, v10

    move-object/from16 v36, v11

    goto :goto_d

    .line 276
    :catchall_7
    move-exception v0

    goto :goto_e

    .line 273
    :catch_9
    move-exception v0

    goto :goto_f

    .line 276
    :catchall_8
    move-exception v0

    move-object/from16 v10, v46

    :goto_e
    move-object/from16 v9, p4

    move-object/from16 v26, v1

    move-object v7, v3

    move-object/from16 v8, v45

    move-object/from16 v6, v48

    move-object/from16 v11, v50

    goto/16 :goto_4a

    .line 273
    :catch_a
    move-exception v0

    move-object/from16 v10, v46

    :goto_f
    move-object/from16 v26, p4

    move-object v2, v0

    move-object v7, v3

    move-object/from16 v8, v45

    :goto_10
    move-object/from16 v6, v48

    :goto_11
    move-object/from16 v11, v50

    goto/16 :goto_49

    .line 213
    :cond_c
    move-object/from16 v10, v46

    :try_start_21
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v7

    .line 214
    move-object/from16 v9, p4
    move/from16 v11, v53
    move/from16 v12, v51
    invoke-static {v6, v10, v9, v11, v12}, Lcom/prismraw/camera/DngFirst;->nano(Lcom/prismraw/camera/N7CaptureDiagnostics;Ljava/io/File;Landroid/graphics/Bitmap;II)Z
    move-result v11
    :try_end_21
    .catch Ljava/lang/OutOfMemoryError; {:try_start_21 .. :try_end_21} :catch_18
    .catchall {:try_start_21 .. :try_end_21} :catchall_24

    .line 215
    move/from16 v5, v49

    :try_start_22
    if-eqz v11, :paired_preview
    invoke-static {v6, v10, v9, v5}, Lcom/prismraw/camera/DngFirst;->thumbnail(Lcom/prismraw/camera/N7CaptureDiagnostics;Ljava/io/File;Landroid/graphics/Bitmap;I)V
    goto :preview_done

    :paired_preview
    const-string v11, "\u7f16\u7801 JPEG \u53ca\u5c01\u88c5\u7ebf\u6027 RGB DNG"
    invoke-virtual {v6, v11}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V
    invoke-static {v10, v9, v5}, Lcom/prismraw/camera/N7Job;->writeDngPreview(Ljava/io/File;Landroid/graphics/Bitmap;I)V
    :preview_done

    .line 216
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v11

    sub-long/2addr v11, v7

    .line 217
    new-instance v7, Ljava/io/File;

    const-string v8, "encoded.jpg"

    invoke-direct {v7, v10, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 218
    new-instance v8, Ljava/io/File;

    const-string v13, "result.jpg"

    invoke-direct {v8, v10, v13}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 219
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v13

    .line 220
    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v19

    move-object/from16 v15, p1

    move/from16 v49, v5

    iget-object v5, v15, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v5, v5
    :try_end_22
    .catch Ljava/lang/OutOfMemoryError; {:try_start_22 .. :try_end_22} :catch_17
    .catchall {:try_start_22 .. :try_end_22} :catchall_23

    move-object/from16 v27, v4

    move/from16 v4, v53

    mul-int/lit8 v23, v4, 0x2

    move-object/from16 p5, v1

    move/from16 v1, v51

    mul-int/lit8 v24, v1, 0x2

    move-object/from16 v18, v3

    move-object/from16 v20, v10

    move-object/from16 v21, v28

    move/from16 v22, v5

    move-object/from16 v25, v2

    :try_start_23
    invoke-direct/range {v18 .. v25}, Lcom/prismraw/camera/N7Job;->startDng(Landroid/content/Context;Ljava/io/File;Lcom/prismraw/camera/JsrSfBurst;III[D)Ljava/lang/Process;

    move-result-object v5

    .line 221
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v18
    :try_end_23
    .catch Ljava/lang/OutOfMemoryError; {:try_start_23 .. :try_end_23} :catch_16
    .catchall {:try_start_23 .. :try_end_23} :catchall_22

    sub-long v18, v18, v13

    .line 225
    :try_start_24
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v13
    :try_end_24
    .catchall {:try_start_24 .. :try_end_24} :catchall_20

    .line 226
    move-object/from16 v23, v3

    :try_start_25
    invoke-static {v10}, Lcom/prismraw/camera/DngFirst;->deferred(Ljava/io/File;)Z
    move-result v3
    if-eqz v3, :encode_full_jpeg

    if-eqz v9, :preview_recycled
    invoke-virtual {v9}, Landroid/graphics/Bitmap;->recycle()V
    :preview_recycled
    move-object/from16 p2, v2
    move/from16 v51, v1
    move-object/from16 v2, v28
    move-object/from16 v9, p0
    move/from16 v53, v4
    move-object/from16 v4, v23
    goto/16 :jpeg_stage_done

    :encode_full_jpeg
    invoke-virtual {v6, v9}, Lcom/prismraw/camera/N7CaptureDiagnostics;->calibrate(Landroid/graphics/Bitmap;)V
    const/16 v3, 0x5f
    invoke-static {v9, v7, v3}, Lcom/prismraw/camera/N7Job;->encodeJpeg(Landroid/graphics/Bitmap;Ljava/io/File;I)V

    .line 227
    new-instance v3, Ljava/io/File;

    move-object/from16 p2, v2

    const-string v2, "0.dng"

    invoke-direct {v3, v10, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    move/from16 v51, v1

    move-object/from16 v2, v28

    iget-object v1, v2, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v1, v1, v29

    invoke-static {v7, v3, v1}, Lcom/prismraw/camera/N7Job;->addExif(Ljava/io/File;Ljava/io/File;Landroid/hardware/camera2/CaptureResult;)V

    .line 228
    invoke-virtual {v9}, Landroid/graphics/Bitmap;->recycle()V
    :try_end_25
    .catchall {:try_start_25 .. :try_end_25} :catchall_1f

    .line 229
    nop

    .line 230
    :try_start_26
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, v7}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_26
    .catchall {:try_start_26 .. :try_end_26} :catchall_1e

    .line 231
    :try_start_27
    new-instance v3, Ljava/io/BufferedOutputStream;

    new-instance v7, Ljava/io/FileOutputStream;

    invoke-direct {v7, v8}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v3, v7}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V
    :try_end_27
    .catchall {:try_start_27 .. :try_end_27} :catchall_1b

    .line 232
    :try_start_28
    const-string v7, "srgb.icc"
    :try_end_28
    .catchall {:try_start_28 .. :try_end_28} :catchall_18

    move-object/from16 v9, p0

    move/from16 v53, v4

    move-object/from16 v4, v23

    :try_start_29
    invoke-static {v9, v7}, Lcom/prismraw/camera/FilmEngine;->asset(Landroid/content/Context;Ljava/lang/String;)[B

    move-result-object v7

    invoke-static {v1, v3, v7}, Lcom/prismraw/camera/JpegProfile;->replace(Ljava/io/InputStream;Ljava/io/OutputStream;[B)V
    :try_end_29
    .catchall {:try_start_29 .. :try_end_29} :catchall_17

    .line 233
    :try_start_2a
    invoke-virtual {v3}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_2a
    .catchall {:try_start_2a .. :try_end_2a} :catchall_16

    :try_start_2b
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V

    :jpeg_stage_done
    .line 234
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v20

    add-long v11, v11, v20

    sub-long/2addr v11, v13

    .line 235
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v13
    :try_end_2b
    .catchall {:try_start_2b .. :try_end_2b} :catchall_15

    .line 236
    :try_start_2c
    invoke-direct {v4, v10, v5}, Lcom/prismraw/camera/N7Job;->finishDng(Ljava/io/File;Ljava/lang/Process;)Ljava/io/File;

    move-result-object v1
    :try_end_2c
    .catch Ljava/io/IOException; {:try_start_2c .. :try_end_2c} :catch_b
    .catchall {:try_start_2c .. :try_end_2c} :catchall_9

    .line 243
    goto :goto_12

    .line 246
    :catchall_9
    move-exception v0

    move-object v1, v0

    move-object v7, v4

    move-object/from16 v8, v45

    move-object/from16 v6, v48

    move-object/from16 v11, v50

    goto/16 :goto_29

    .line 237
    :catch_b
    move-exception v0

    move-object v1, v0

    .line 238
    :try_start_2d
    iget-object v3, v4, Lcom/prismraw/camera/N7Job;->packer:Ljava/lang/Process;

    if-ne v5, v3, :cond_11

    new-instance v3, Ljava/io/File;

    const-string v7, "result.dng"

    invoke-direct {v3, v10, v7}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v3}, Ljava/io/File;->isFile()Z

    move-result v3

    if-eqz v3, :cond_11

    .line 239
    const-string v1, "DNG \u6d41\u5f0f\u5c01\u88c5\u5931\u8d25\uff0c\u4f7f\u7528\u5b8c\u6574\u5149\u6805\u91cd\u65b0\u5c01\u88c5"

    invoke-virtual {v6, v1}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 240
    new-instance v1, Ljava/io/File;

    const-string v3, "n7-stream"

    invoke-direct {v1, v10, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    .line 241
    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v1

    const-string v3, "n7_dng.py"

    new-instance v7, Ljava/io/File;
    :try_end_2d
    .catchall {:try_start_2d .. :try_end_2d} :catchall_15

    move-object/from16 p4, v5

    :try_start_2e
    const-string v5, "dng-retry.log"

    invoke-direct {v7, v10, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {v1, v10, v3, v7}, Lcom/prismraw/camera/DngFirst;->engine(Landroid/content/Context;Ljava/io/File;Ljava/lang/String;Ljava/io/File;)Ljava/lang/ProcessBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object v5
    :try_end_2e
    .catchall {:try_start_2e .. :try_end_2e} :catchall_14

    .line 242
    :try_start_2f
    invoke-direct {v4, v10, v5}, Lcom/prismraw/camera/N7Job;->finishDng(Ljava/io/File;Ljava/lang/Process;)Ljava/io/File;

    move-result-object v1

    .line 244
    :goto_12
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v20
    :try_end_2f
    .catchall {:try_start_2f .. :try_end_2f} :catchall_13

    add-long v18, v18, v20

    sub-long v13, v18, v13

    .line 246
    :try_start_30
    invoke-static {v5}, Lcom/prismraw/camera/N7Job;->stopProcess(Ljava/lang/Process;)V

    .line 247
    nop

    .line 248
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v18

    .line 249
    move/from16 v3, v35

    move/from16 v5, v47

    invoke-virtual {v6, v3, v5}, Lcom/prismraw/camera/N7CaptureDiagnostics;->photoName(II)Ljava/lang/String;

    move-result-object v7
    :try_end_30
    .catch Ljava/lang/OutOfMemoryError; {:try_start_30 .. :try_end_30} :catch_14
    .catchall {:try_start_30 .. :try_end_30} :catchall_12

    .line 250
    move-object/from16 v23, v4

    :try_start_31
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    :try_end_31
    .catch Ljava/lang/OutOfMemoryError; {:try_start_31 .. :try_end_31} :catch_13
    .catchall {:try_start_31 .. :try_end_31} :catchall_11

    move-object/from16 v46, v10

    :try_start_32
    const-string v10, "\u53d1\u5e03 "

    invoke-virtual {v4, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v10, ".dng"

    invoke-virtual {v4, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v6, v4}, Lcom/prismraw/camera/N7CaptureDiagnostics;->publishing(Ljava/lang/String;)V

    .line 251
    filled-new-array {v8, v1}, [Ljava/io/File;

    move-result-object v4

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v10, ".jpg"

    invoke-virtual {v8, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v10, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    const-string v6, ".dng"

    invoke-virtual {v10, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    filled-new-array {v8, v6}, [Ljava/lang/String;

    move-result-object v6

    new-instance v8, Lorg/json/JSONObject;

    invoke-direct {v8}, Lorg/json/JSONObject;-><init>()V

    const-string v10, "capture"

    .line 252
    move-object/from16 v20, v1

    move-object/from16 v1, v52

    invoke-virtual {v8, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v8

    .line 251
    invoke-static {v9, v4, v6, v8}, Lcom/prismraw/camera/DngFirst;->publish(Landroid/content/Context;[Ljava/io/File;[Ljava/lang/String;Lorg/json/JSONObject;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v4

    .line 253
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    const-string v8, "name"

    invoke-virtual {v6, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    const-string v8, "frames"

    iget-object v10, v2, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v10, v10

    invoke-virtual {v6, v8, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v6

    const-string v8, "capturedFrames"

    iget-object v10, v15, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v10, v10

    .line 254
    invoke-virtual {v6, v8, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v6

    const-string v8, "inputWidth"

    .line 255
    move/from16 v10, v53

    invoke-virtual {v6, v8, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v6

    const-string v8, "inputHeight"

    move/from16 v10, v51

    invoke-virtual {v6, v8, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v6

    const-string v8, "width"

    invoke-virtual {v6, v8, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v3

    const-string v6, "height"

    invoke-virtual {v3, v6, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "referenceIso"

    iget-object v6, v2, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v6, v6, v29

    sget-object v8, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    .line 256
    invoke-virtual {v6, v8}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v6

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "referenceExposureNs"

    iget-object v6, v2, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v6, v6, v29

    sget-object v8, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    .line 257
    invoke-virtual {v6, v8}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v6

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "inputMs"

    .line 258
    move-wide/from16 v8, v41

    invoke-virtual {v3, v5, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "acceleratorSetupMs"

    move-wide/from16 v8, v43

    invoke-virtual {v3, v5, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "jpegMs"

    invoke-virtual {v3, v5, v11, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "dngFinalizeMs"

    .line 259
    invoke-virtual {v3, v5, v13, v14}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "dngBytes"

    invoke-virtual/range {v20 .. v20}, Ljava/io/File;->length()J

    move-result-wide v8

    invoke-virtual {v3, v5, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "previewExposureScale"

    iget v6, v2, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    float-to-double v8, v6

    .line 260
    invoke-virtual {v3, v5, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "publishMs"

    .line 261
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v8

    sub-long v8, v8, v18

    invoke-virtual {v3, v5, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "processingMs"

    .line 262
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v8

    sub-long v8, v8, v16

    invoke-virtual {v3, v5, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "networkBackend"

    .line 263
    invoke-virtual/range {p5 .. p5}, Lcom/prismraw/camera/N7Htp$Job;->backend()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "backendHistory"

    invoke-virtual/range {p5 .. p5}, Lcom/prismraw/camera/N7Htp$Job;->diagnostics()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "weights"

    invoke-virtual {v3, v5, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "registration"

    move-object/from16 v5, v23

    iget-object v5, v5, Lcom/prismraw/camera/N7Job;->registrationName:Ljava/lang/String;

    .line 264
    invoke-virtual {v1, v3, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "noisePrior"

    const-string v5, "ISO calibration"

    invoke-virtual {v1, v3, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "temporalNoise"

    .line 265
    move-object/from16 v5, v27

    invoke-virtual {v1, v3, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "motionDeghost"

    iget-boolean v2, v2, Lcom/prismraw/camera/JsrSfBurst;->artifact:Z

    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    .line 266
    move/from16 v9, v29

    :goto_13
    sget-object v2, Lcom/prismraw/camera/N7Job;->STAGES:[Ljava/lang/String;

    array-length v2, v2
    :try_end_32
    .catch Ljava/lang/OutOfMemoryError; {:try_start_32 .. :try_end_32} :catch_12
    .catchall {:try_start_32 .. :try_end_32} :catchall_10

    if-ge v9, v2, :cond_d

    :try_start_33
    sget-object v2, Lcom/prismraw/camera/N7Job;->STAGES:[Ljava/lang/String;

    aget-object v2, v2, v9

    aget-wide v5, p2, v9

    invoke-virtual {v1, v2, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;
    :try_end_33
    .catch Ljava/lang/OutOfMemoryError; {:try_start_33 .. :try_end_33} :catch_c
    .catchall {:try_start_33 .. :try_end_33} :catchall_a

    add-int/lit8 v9, v9, 0x1

    goto :goto_13

    .line 276
    :catchall_a
    move-exception v0

    move-object v1, v0

    move-object/from16 v7, v23

    move-object/from16 v9, v26

    move-object/from16 v8, v45

    move-object/from16 v10, v46

    move-object/from16 v6, v48

    :goto_14
    move-object/from16 v11, v50

    goto/16 :goto_2b

    .line 273
    :catch_c
    move-exception v0

    move-object/from16 v1, p5

    move-object v2, v0

    move-object/from16 v7, v23

    move-object/from16 v8, v45

    move-object/from16 v10, v46

    goto/16 :goto_10

    .line 267
    :cond_d
    :try_start_34
    move-object/from16 v2, p2

    move-object/from16 v6, p3
    invoke-virtual {v6, v1, v2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->appendRaster(Lorg/json/JSONObject;[D)V

    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v2
    :try_end_34
    .catch Ljava/lang/OutOfMemoryError; {:try_start_34 .. :try_end_34} :catch_12
    .catchall {:try_start_34 .. :try_end_34} :catchall_10

    move-object/from16 v6, v48

    :try_start_35
    invoke-static {v6, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 268
    const/4 v2, 0x2

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->toString(I)Ljava/lang/String;

    move-result-object v2

    move-object/from16 v3, p3

    invoke-virtual {v3, v2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V
    :try_end_35
    .catch Ljava/lang/OutOfMemoryError; {:try_start_35 .. :try_end_35} :catch_11
    .catchall {:try_start_35 .. :try_end_35} :catchall_f

    .line 269
    move-object/from16 v8, v45

    if-eqz v8, :cond_e

    :try_start_36
    invoke-virtual {v8, v1}, Lcom/prismraw/camera/NanoArchive;->processed(Lorg/json/JSONObject;)V
    :try_end_36
    .catch Ljava/lang/OutOfMemoryError; {:try_start_36 .. :try_end_36} :catch_d
    .catchall {:try_start_36 .. :try_end_36} :catchall_b

    goto :goto_15

    .line 276
    :catchall_b
    move-exception v0

    move-object v1, v0

    move-object/from16 v7, v23

    move-object/from16 v9, v26

    move-object/from16 v10, v46

    goto :goto_14

    .line 273
    :catch_d
    move-exception v0

    move-object/from16 v1, p5

    move-object v2, v0

    move-object/from16 v7, v23

    move-object/from16 v10, v46

    goto/16 :goto_11

    .line 270
    :cond_e
    :goto_15
    :try_start_37
    new-instance v2, Ljava/io/File;

    const-string v5, "n7-drop-map.bin"
    :try_end_37
    .catch Ljava/lang/OutOfMemoryError; {:try_start_37 .. :try_end_37} :catch_10
    .catchall {:try_start_37 .. :try_end_37} :catchall_e

    move-object/from16 v10, v46

    :try_start_38
    invoke-direct {v2, v10, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    move/from16 v5, v49

    invoke-virtual {v3, v2, v5, v7}, Lcom/prismraw/camera/N7CaptureDiagnostics;->publishHeatmap(Ljava/io/File;ILjava/lang/String;)V

    .line 271
    const-string v2, "n7-processing.json"

    move-object/from16 v3, p0

    invoke-static {v3, v2, v1}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V
    :try_end_38
    .catch Ljava/lang/OutOfMemoryError; {:try_start_38 .. :try_end_38} :catch_f
    .catchall {:try_start_38 .. :try_end_38} :catchall_d

    .line 272
    nop

    .line 276
    if-eqz p5, :cond_f

    invoke-virtual/range {p5 .. p5}, Lcom/prismraw/camera/N7Htp$Job;->releaseAfterFusion()V

    .line 277
    :cond_f
    nop

    .line 278
    move-object/from16 v7, v23

    iget-object v1, v7, Lcom/prismraw/camera/N7Job;->packer:Ljava/lang/Process;

    invoke-static {v1}, Lcom/prismraw/camera/N7Job;->stopProcess(Ljava/lang/Process;)V

    .line 279
    invoke-direct {v7}, Lcom/prismraw/camera/N7Job;->stopAlignment()V

    .line 281
    if-eqz v8, :cond_10

    :try_start_39
    iget-object v1, v7, Lcom/prismraw/camera/N7Job;->shotProfile:[F

    iget-object v2, v7, Lcom/prismraw/camera/N7Job;->measurements:Lorg/json/JSONObject;

    invoke-virtual {v8, v10, v1, v2}, Lcom/prismraw/camera/NanoArchive;->collect(Ljava/io/File;[FLorg/json/JSONObject;)V
    :try_end_39
    .catch Ljava/lang/Exception; {:try_start_39 .. :try_end_39} :catch_e
    .catch Ljava/lang/OutOfMemoryError; {:try_start_39 .. :try_end_39} :catch_e
    .catchall {:try_start_39 .. :try_end_39} :catchall_c

    goto :goto_17

    .line 284
    :catchall_c
    move-exception v0

    move-object v1, v0

    goto :goto_16

    .line 282
    :catch_e
    move-exception v0

    move-object v1, v0

    .line 283
    move-object/from16 v11, v50

    :try_start_3a
    invoke-static {v6, v11, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_3a
    .catchall {:try_start_3a .. :try_end_3a} :catchall_c

    goto :goto_17

    .line 284
    :goto_16
    invoke-static {v10}, Lcom/prismraw/camera/DngRecovery;->retire(Ljava/io/File;)V

    throw v1

    :cond_10
    :goto_17
    invoke-static {v10}, Lcom/prismraw/camera/DngRecovery;->retire(Ljava/io/File;)V

    .line 272
    return-object v4

    .line 276
    :catchall_d
    move-exception v0

    move-object/from16 v7, v23

    goto :goto_1c

    .line 273
    :catch_f
    move-exception v0

    move-object/from16 v7, v23

    goto :goto_1f

    .line 276
    :catchall_e
    move-exception v0

    move-object/from16 v7, v23

    goto :goto_18

    .line 273
    :catch_10
    move-exception v0

    move-object/from16 v7, v23

    goto :goto_19

    .line 276
    :catchall_f
    move-exception v0

    move-object/from16 v7, v23

    move-object/from16 v8, v45

    :goto_18
    move-object/from16 v10, v46

    goto :goto_1c

    .line 273
    :catch_11
    move-exception v0

    move-object/from16 v7, v23

    move-object/from16 v8, v45

    :goto_19
    move-object/from16 v10, v46

    goto :goto_1f

    .line 276
    :catchall_10
    move-exception v0

    move-object/from16 v7, v23

    move-object/from16 v8, v45

    move-object/from16 v10, v46

    goto :goto_1b

    .line 273
    :catch_12
    move-exception v0

    move-object/from16 v7, v23

    move-object/from16 v8, v45

    move-object/from16 v10, v46

    goto :goto_1e

    .line 276
    :catchall_11
    move-exception v0

    move-object/from16 v7, v23

    goto :goto_1a

    .line 273
    :catch_13
    move-exception v0

    move-object/from16 v7, v23

    goto :goto_1d

    .line 276
    :catchall_12
    move-exception v0

    move-object v7, v4

    :goto_1a
    move-object/from16 v8, v45

    :goto_1b
    move-object/from16 v6, v48

    :goto_1c
    move-object/from16 v11, v50

    goto/16 :goto_2a

    .line 273
    :catch_14
    move-exception v0

    move-object v7, v4

    :goto_1d
    move-object/from16 v8, v45

    :goto_1e
    move-object/from16 v6, v48

    :goto_1f
    move-object/from16 v11, v50

    goto/16 :goto_2c

    .line 246
    :catchall_13
    move-exception v0

    move-object v7, v4

    goto/16 :goto_26

    :catchall_14
    move-exception v0

    move-object v7, v4

    move-object/from16 v8, v45

    move-object/from16 v6, v48

    move-object/from16 v11, v50

    goto :goto_25

    .line 238
    :cond_11
    move-object v7, v4

    move-object/from16 p4, v5

    move-object/from16 v8, v45

    move-object/from16 v6, v48

    move-object/from16 v11, v50

    :try_start_3b
    throw v1
    :try_end_3b
    .catchall {:try_start_3b .. :try_end_3b} :catchall_1d

    .line 246
    :catchall_15
    move-exception v0

    move-object v7, v4

    move-object/from16 p4, v5

    goto :goto_26

    .line 230
    :catchall_16
    move-exception v0

    move-object v7, v4

    move-object/from16 p4, v5

    goto :goto_22

    :catchall_17
    move-exception v0

    move-object v7, v4

    move-object/from16 p4, v5

    goto :goto_20

    :catchall_18
    move-exception v0

    move-object/from16 p4, v5

    move-object/from16 v7, v23

    :goto_20
    move-object/from16 v8, v45

    move-object/from16 v6, v48

    move-object/from16 v11, v50

    move-object v2, v0

    :try_start_3c
    invoke-virtual {v3}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_3c
    .catchall {:try_start_3c .. :try_end_3c} :catchall_19

    goto :goto_21

    :catchall_19
    move-exception v0

    move-object v3, v0

    :try_start_3d
    invoke-virtual {v2, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_21
    throw v2
    :try_end_3d
    .catchall {:try_start_3d .. :try_end_3d} :catchall_1a

    :catchall_1a
    move-exception v0

    goto :goto_23

    :catchall_1b
    move-exception v0

    move-object/from16 p4, v5

    move-object/from16 v7, v23

    :goto_22
    move-object/from16 v8, v45

    move-object/from16 v6, v48

    move-object/from16 v11, v50

    :goto_23
    move-object v2, v0

    :try_start_3e
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
    :try_end_3e
    .catchall {:try_start_3e .. :try_end_3e} :catchall_1c

    goto :goto_24

    :catchall_1c
    move-exception v0

    move-object v1, v0

    :try_start_3f
    invoke-virtual {v2, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_24
    throw v2
    :try_end_3f
    .catchall {:try_start_3f .. :try_end_3f} :catchall_1d

    .line 246
    :catchall_1d
    move-exception v0

    :goto_25
    move-object/from16 v5, p4

    goto :goto_27

    :catchall_1e
    move-exception v0

    move-object/from16 p4, v5

    move-object/from16 v7, v23

    :goto_26
    move-object/from16 v8, v45

    move-object/from16 v6, v48

    move-object/from16 v11, v50

    :goto_27
    move-object v1, v0

    goto :goto_29

    :catchall_1f
    move-exception v0

    move-object/from16 p4, v5

    move-object/from16 v7, v23

    goto :goto_28

    :catchall_20
    move-exception v0

    move-object v7, v3

    move-object/from16 p4, v5

    :goto_28
    move-object/from16 v8, v45

    move-object/from16 v6, v48

    move-object/from16 v11, v50

    move-object v1, v0

    move-object/from16 v26, v9

    :goto_29
    :try_start_40
    invoke-static {v5}, Lcom/prismraw/camera/N7Job;->stopProcess(Ljava/lang/Process;)V

    .line 247
    throw v1
    :try_end_40
    .catch Ljava/lang/OutOfMemoryError; {:try_start_40 .. :try_end_40} :catch_15
    .catchall {:try_start_40 .. :try_end_40} :catchall_21

    .line 276
    :catchall_21
    move-exception v0

    :goto_2a
    move-object v1, v0

    move-object/from16 v9, v26

    :goto_2b
    move-object/from16 v26, p5

    goto/16 :goto_4b

    .line 273
    :catch_15
    move-exception v0

    :goto_2c
    move-object/from16 v1, p5

    move-object v2, v0

    goto/16 :goto_49

    .line 276
    :catchall_22
    move-exception v0

    goto :goto_2e

    .line 273
    :catch_16
    move-exception v0

    move-object v7, v3

    move-object/from16 v8, v45

    goto/16 :goto_35

    .line 276
    :catchall_23
    move-exception v0

    goto :goto_2d

    .line 273
    :catch_17
    move-exception v0

    goto :goto_2f

    .line 276
    :catchall_24
    move-exception v0

    move-object/from16 v9, p4

    :goto_2d
    move-object/from16 p5, v1

    :goto_2e
    move-object v7, v3

    move-object/from16 v8, v45

    goto :goto_34

    .line 273
    :catch_18
    move-exception v0

    move-object/from16 v9, p4

    :goto_2f
    move-object/from16 p5, v1

    move-object v7, v3

    move-object/from16 v8, v45

    goto :goto_31

    .line 276
    :catchall_25
    move-exception v0

    move-object/from16 v9, p4

    move-object/from16 p5, v1

    move-object v7, v3

    goto :goto_33

    .line 273
    :catch_19
    move-exception v0

    move-object/from16 v9, p4

    move-object/from16 p5, v1

    move-object v7, v3

    goto :goto_30

    .line 276
    :catchall_26
    move-exception v0

    move-object/from16 v9, p4

    move-object/from16 p5, v1

    goto :goto_32

    .line 273
    :catch_1a
    move-exception v0

    move-object/from16 v9, p4

    move-object/from16 p5, v1

    move-object/from16 v7, v27

    :goto_30
    move-object/from16 v8, v45

    move-object/from16 v10, v46

    :goto_31
    move-object/from16 v6, v48

    move-object/from16 v11, v50

    goto/16 :goto_3b

    .line 276
    :catchall_27
    move-exception v0

    move-object/from16 v9, p4

    :goto_32
    move-object/from16 v7, v27

    :goto_33
    move-object/from16 v8, v45

    move-object/from16 v10, v46

    :goto_34
    move-object/from16 v6, v48

    move-object/from16 v11, v50

    goto :goto_39

    .line 273
    :catch_1b
    move-exception v0

    move-object/from16 v9, p4

    move-object/from16 v7, v27

    move-object/from16 v8, v45

    move-object/from16 v10, v46

    :goto_35
    move-object/from16 v6, v48

    move-object/from16 v11, v50

    goto :goto_36

    .line 276
    :catchall_28
    move-exception v0

    goto :goto_37

    .line 273
    :catch_1c
    move-exception v0

    move-object v7, v6

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v8, v25

    move-object/from16 v9, p4

    :goto_36
    move-object/from16 v1, p5

    goto :goto_3b

    .line 276
    :catchall_29
    move-exception v0

    move-object/from16 p5, v1

    :goto_37
    move-object v7, v6

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    goto :goto_38

    .line 273
    :catch_1d
    move-exception v0

    move-object/from16 p5, v1

    move-object v7, v6

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    goto :goto_3a

    .line 276
    :catchall_2a
    move-exception v0

    move-object/from16 p5, v1

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v7, v23

    :goto_38
    move-object/from16 v8, v25

    move-object/from16 v9, p4

    :goto_39
    move-object/from16 v26, p5

    goto/16 :goto_4a

    .line 273
    :catch_1e
    move-exception v0

    move-object/from16 p5, v1

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v7, v23

    :goto_3a
    move-object/from16 v8, v25

    move-object/from16 v9, p4

    :goto_3b
    move-object v2, v0

    goto :goto_3e

    .line 276
    :catchall_2b
    move-exception v0

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v7, v23

    :goto_3c
    move-object/from16 v8, v25

    move-object/from16 v9, p4

    goto/16 :goto_4a

    .line 273
    :catch_1f
    move-exception v0

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v7, v23

    move-object/from16 v8, v25

    move-object/from16 v9, p4

    goto :goto_3d

    .line 276
    :catchall_2c
    move-exception v0

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v7, v23

    move-object/from16 v8, v25

    move-object v9, v1

    goto/16 :goto_4a

    .line 273
    :catch_20
    move-exception v0

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    move-object/from16 v7, v23

    move-object/from16 v8, v25

    move-object v9, v1

    :goto_3d
    move-object v2, v0

    move-object/from16 v1, v26

    :goto_3e
    move-object/from16 v26, v9

    goto/16 :goto_49

    .line 276
    :catchall_2d
    move-exception v0

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    goto :goto_3f

    .line 273
    :catch_21
    move-exception v0

    move-object v10, v8

    move-object v6, v9

    move-object/from16 v11, v18

    goto :goto_40

    .line 176
    :cond_12
    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    move-object/from16 v7, v23

    move-object/from16 v8, v25

    :try_start_41
    new-instance v1, Ljava/io/IOException;

    const-string v2, "JSR-Nano DNG \u53ca\u9884\u89c8\u6240\u9700\u7684\u5269\u4f59\u7a7a\u95f4\u4e0d\u8db3"

    invoke-direct {v1, v2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v1

    .line 276
    :catchall_2e
    move-exception v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    :goto_3f
    move-object/from16 v7, v23

    move-object/from16 v8, v25

    goto/16 :goto_44

    .line 273
    :catch_22
    move-exception v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    :goto_40
    move-object/from16 v7, v23

    move-object/from16 v8, v25

    goto/16 :goto_47

    .line 276
    :catchall_2f
    move-exception v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    move-object v8, v7

    move-object/from16 v7, v23

    goto/16 :goto_44

    .line 273
    :catch_23
    move-exception v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object/from16 v6, v19

    move-object v8, v7

    move-object/from16 v7, v23

    goto/16 :goto_47

    .line 161
    :catchall_30
    move-exception v0

    move-object/from16 v15, p1

    move-object v10, v8

    move-object/from16 v11, v18

    move-object v8, v7

    move-object v7, v6

    move-object/from16 v6, v19

    move-object v1, v0

    invoke-virtual/range {p1 .. p1}, Lcom/prismraw/camera/JsrSfBurst;->close()V

    .line 162
    throw v1

    .line 153
    :cond_13
    move-object v10, v8

    move-object/from16 v11, v18

    move-object v8, v7

    move-object v7, v6

    move-object/from16 v6, v19

    new-instance v1, Ljava/io/IOException;

    const-string v2, "JSR-Nano \u4e34\u65f6\u5b58\u50a8\u7a7a\u95f4\u4e0d\u8db3"

    invoke-direct {v1, v2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_41
    .catch Ljava/lang/OutOfMemoryError; {:try_start_41 .. :try_end_41} :catch_26
    .catchall {:try_start_41 .. :try_end_41} :catchall_36

    .line 276
    :catchall_31
    move-exception v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object v8, v7

    move-object v7, v6

    move-object/from16 v6, v19

    goto :goto_44

    .line 273
    :catch_24
    move-exception v0

    move-object v10, v8

    move-object/from16 v11, v18

    move-object v8, v7

    move-object v7, v6

    move-object/from16 v6, v19

    goto :goto_47

    .line 276
    :catchall_32
    move-exception v0

    move-object/from16 v11, v18

    goto :goto_43

    .line 273
    :catch_25
    move-exception v0

    move-object/from16 v11, v18

    goto :goto_46

    .line 143
    :catchall_33
    move-exception v0

    move-object/from16 v11, v18

    goto :goto_41

    :catchall_34
    move-exception v0

    :goto_41
    move-object/from16 v54, v7

    move-object v7, v6

    move-object v6, v10

    move-object v10, v8

    move-object/from16 v8, v54

    move-object v1, v0

    if-eqz v2, :cond_14

    :try_start_42
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_42
    .catchall {:try_start_42 .. :try_end_42} :catchall_35

    goto :goto_42

    :catchall_35
    move-exception v0

    move-object v2, v0

    :try_start_43
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_14
    :goto_42
    throw v1
    :try_end_43
    .catch Ljava/lang/OutOfMemoryError; {:try_start_43 .. :try_end_43} :catch_26
    .catchall {:try_start_43 .. :try_end_43} :catchall_36

    .line 276
    :catchall_36
    move-exception v0

    goto :goto_44

    .line 273
    :catch_26
    move-exception v0

    goto :goto_47

    .line 276
    :catchall_37
    move-exception v0

    :goto_43
    move-object/from16 v54, v7

    move-object v7, v6

    move-object v6, v10

    move-object v10, v8

    move-object/from16 v8, v54

    :goto_44
    move-object v1, v0

    :goto_45
    move-object/from16 v9, v26

    goto :goto_4b

    .line 273
    :catch_27
    move-exception v0

    :goto_46
    move-object/from16 v54, v7

    move-object v7, v6

    move-object v6, v10

    move-object v10, v8

    move-object/from16 v8, v54

    :goto_47
    move-object v2, v0

    :goto_48
    move-object/from16 v1, v26

    .line 274
    :goto_49
    :try_start_44
    new-instance v3, Ljava/io/IOException;

    const-string v4, "\u5185\u5b58\u4e0d\u8db3\uff0c\u65e0\u6cd5\u5b8c\u6210 JSR-Nano \u5168\u5206\u8fa8\u7387\u8f93\u51fa"

    invoke-direct {v3, v4, v2}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v3
    :try_end_44
    .catchall {:try_start_44 .. :try_end_44} :catchall_38

    .line 276
    :catchall_38
    move-exception v0

    move-object/from16 v9, v26

    move-object/from16 v26, v1

    :goto_4a
    move-object v1, v0

    :goto_4b
    if-eqz v26, :cond_15

    invoke-virtual/range {v26 .. v26}, Lcom/prismraw/camera/N7Htp$Job;->releaseAfterFusion()V

    .line 277
    :cond_15
    if-eqz v9, :cond_16

    invoke-virtual {v9}, Landroid/graphics/Bitmap;->recycle()V

    .line 278
    :cond_16
    iget-object v2, v7, Lcom/prismraw/camera/N7Job;->packer:Ljava/lang/Process;

    invoke-static {v2}, Lcom/prismraw/camera/N7Job;->stopProcess(Ljava/lang/Process;)V

    .line 279
    invoke-direct {v7}, Lcom/prismraw/camera/N7Job;->stopAlignment()V

    .line 281
    if-eqz v8, :cond_17

    :try_start_45
    iget-object v2, v7, Lcom/prismraw/camera/N7Job;->shotProfile:[F

    iget-object v3, v7, Lcom/prismraw/camera/N7Job;->measurements:Lorg/json/JSONObject;

    invoke-virtual {v8, v10, v2, v3}, Lcom/prismraw/camera/NanoArchive;->collect(Ljava/io/File;[FLorg/json/JSONObject;)V
    :try_end_45
    .catch Ljava/lang/Exception; {:try_start_45 .. :try_end_45} :catch_28
    .catch Ljava/lang/OutOfMemoryError; {:try_start_45 .. :try_end_45} :catch_28
    .catchall {:try_start_45 .. :try_end_45} :catchall_39

    goto :goto_4d

    .line 284
    :catchall_39
    move-exception v0

    move-object v1, v0

    goto :goto_4c

    .line 282
    :catch_28
    move-exception v0

    move-object v2, v0

    .line 283
    :try_start_46
    invoke-static {v6, v11, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_46
    .catchall {:try_start_46 .. :try_end_46} :catchall_39

    goto :goto_4d

    .line 284
    :goto_4c
    invoke-static {v10}, Lcom/prismraw/camera/DngRecovery;->retire(Ljava/io/File;)V

    throw v1

    :cond_17
    :goto_4d
    invoke-static {v10}, Lcom/prismraw/camera/DngRecovery;->retire(Ljava/io/File;)V

    .line 285
    throw v1

    .line 132
    :catch_29
    move-exception v0

    move-object v1, v0

    .line 133
    new-instance v2, Ljava/io/IOException;

    const-string v3, "\u65e0\u6cd5\u52a0\u8f7d JSR-Nano \u5f15\u64ce"

    invoke-direct {v2, v3, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v2
.end method

.method private static noiseProfile(Lcom/prismraw/camera/JsrSfBurst;[F)V
    .locals 3

    .line 412
    const/4 v0, 0x0

    :goto_0
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v1, v1

    if-ge v0, v1, :cond_0

    .line 413
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v1, v1, v0

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v1, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    .line 414
    mul-int/lit8 v2, v0, 0x8

    invoke-static {p1, v2, v1}, Lcom/prismraw/camera/N7Job;->writeNoise([FILjava/lang/Integer;)V

    .line 412
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 416
    :cond_0
    return-void
.end method

.method private static positiveVariance(D)D
    .locals 3

    .line 482
    const-wide/16 v0, 0x0

    cmpl-double v2, p0, v0

    if-lez v2, :cond_0

    invoke-static {p0, p1}, Ljava/lang/Double;->isFinite(D)Z

    move-result v2

    if-eqz v2, :cond_0

    goto :goto_0

    :cond_0
    move-wide p0, v0

    :goto_0
    return-wide p0
.end method

.method private preparingBackend()V
    .locals 3

    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->listener:Lcom/prismraw/camera/N7Job$Progress;

    if-eqz v0, :cond_0

    const/4 v1, -0x1

    const/4 v2, 0x0

    invoke-interface {v0, v1, v2}, Lcom/prismraw/camera/N7Job$Progress;->update(II)V

    :cond_0
    return-void
.end method

.method private preparingFusion()V
    .locals 3

    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->listener:Lcom/prismraw/camera/N7Job$Progress;

    if-eqz v0, :cond_0

    const/4 v1, -0x3

    const/4 v2, 0x0

    invoke-interface {v0, v1, v2}, Lcom/prismraw/camera/N7Job$Progress;->update(II)V

    :cond_0
    return-void
.end method

.method private static publishAlignment(Lcom/prismraw/camera/JsrSfBurst;[Lcom/prismraw/camera/N7Job$Decoded;[DLjava/io/File;Z)V
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 367
    const/4 v0, 0x0

    aget-object v1, p1, v0

    .line 368
    iget-object v2, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v2, v2, v0

    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Integer;

    .line 369
    new-instance v3, Lorg/json/JSONArray;

    invoke-direct {v3}, Lorg/json/JSONArray;-><init>()V

    .line 370
    array-length v4, p1

    move v5, v0

    :goto_0
    if-ge v5, v4, :cond_0

    aget-object v6, p1, v5

    iget-object v6, v6, Lcom/prismraw/camera/N7Job$Decoded;->classic:Lorg/json/JSONArray;

    invoke-virtual {v3, v6}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 371
    :cond_0
    new-instance p1, Lorg/json/JSONObject;

    invoke-direct {p1}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "width"

    iget v5, v1, Lcom/prismraw/camera/N7Job$Decoded;->width:I

    invoke-virtual {p1, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p1

    const-string v4, "height"

    iget v5, v1, Lcom/prismraw/camera/N7Job$Decoded;->height:I

    invoke-virtual {p1, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p1

    .line 372
    if-nez v2, :cond_1

    const/16 v2, 0x64

    goto :goto_1

    :cond_1
    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v2

    :goto_1
    const-string v4, "iso"

    invoke-virtual {p1, v4, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p1

    new-instance v2, Lorg/json/JSONArray;

    iget-object v1, v1, Lcom/prismraw/camera/N7Job$Decoded;->phase:[I

    invoke-direct {v2, v1}, Lorg/json/JSONArray;-><init>(Ljava/lang/Object;)V

    .line 373
    const-string v1, "cfa"

    invoke-virtual {p1, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v1, "frames"

    invoke-virtual {p1, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    iget v1, p0, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    float-to-double v1, v1

    .line 374
    const-string v3, "renderExposureScale"

    invoke-virtual {p1, v3, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object p1

    .line 375
    const-string v1, "measureNoise"

    invoke-virtual {p1, v1, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    .line 376
    iget-object p4, p0, Lcom/prismraw/camera/JsrSfBurst;->n7AutoEv:Ljava/lang/Double;

    if-eqz p4, :cond_2

    .line 377
    const-string p4, "autoEv"

    iget-object p0, p0, Lcom/prismraw/camera/JsrSfBurst;->n7AutoEv:Ljava/lang/Double;

    invoke-virtual {p1, p4, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    new-instance p4, Lorg/json/JSONArray;

    invoke-direct {p4, p2}, Lorg/json/JSONArray;-><init>(Ljava/lang/Object;)V

    const-string p2, "cameraToSrgb"

    invoke-virtual {p0, p2, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 379
    :cond_2
    new-instance p0, Ljava/io/File;

    const-string p2, "n7-classic.tmp"

    invoke-direct {p0, p3, p2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 380
    invoke-virtual {p0}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object p2

    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object p4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, p4}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    new-array p4, v0, [Ljava/nio/file/OpenOption;

    invoke-static {p2, p1, p4}, Ljava/nio/file/Files;->write(Ljava/nio/file/Path;[B[Ljava/nio/file/OpenOption;)Ljava/nio/file/Path;

    .line 381
    invoke-virtual {p0}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p0

    new-instance p1, Ljava/io/File;

    const-string p2, "n7-classic.json"

    invoke-direct {p1, p3, p2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p1

    invoke-static {p0, p1}, Landroid/system/Os;->rename(Ljava/lang/String;Ljava/lang/String;)V

    .line 382
    return-void
.end method

.method private static readNeif(Ljava/io/File;)Lorg/json/JSONObject;
    .locals 3

    .line 491
    new-instance v0, Ljava/io/File;

    const-string v1, "n7-neif.json"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 492
    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result p0

    if-nez p0, :cond_0

    new-instance p0, Lorg/json/JSONObject;

    invoke-direct {p0}, Lorg/json/JSONObject;-><init>()V

    return-object p0

    .line 494
    :cond_0
    :try_start_0
    new-instance p0, Lorg/json/JSONObject;

    new-instance v1, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v0

    invoke-static {v0}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object v0

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v1, v0, v2}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {p0, v1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    .line 495
    :catch_0
    move-exception p0

    .line 496
    const-string v0, "JCamN7"

    const-string v1, "Could not read the NEIF estimate"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 497
    new-instance p0, Lorg/json/JSONObject;

    invoke-direct {p0}, Lorg/json/JSONObject;-><init>()V

    return-object p0
.end method

.method private startDng(Landroid/content/Context;Ljava/io/File;Lcom/prismraw/camera/JsrSfBurst;III[D)Ljava/lang/Process;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 340
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "width"

    invoke-virtual {v0, v1, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p5

    const-string v0, "height"

    invoke-virtual {p5, v0, p6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p5

    iget p6, p3, Lcom/prismraw/camera/JsrSfBurst;->orientation:I

    .line 341
    const-string v0, "orientation"

    invoke-virtual {p5, v0, p6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p5

    const-string p6, "frames"

    invoke-virtual {p5, p6, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p4

    iget-object p5, p3, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    const/4 p6, 0x0

    aget-object p5, p5, p6

    sget-object v0, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    .line 342
    invoke-virtual {p5, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object p5

    const-string v0, "iso"

    invoke-virtual {p4, v0, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p4

    iget-object p5, p3, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object p5, p5, p6

    sget-object v0, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    .line 343
    invoke-virtual {p5, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object p5

    const-string v0, "exposureNs"

    invoke-virtual {p4, v0, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p4

    iget-object p3, p3, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object p3, p3, p6

    sget-object p5, Landroid/hardware/camera2/CaptureResult;->LENS_APERTURE:Landroid/hardware/camera2/CaptureResult$Key;

    .line 344
    invoke-virtual {p3, p5}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object p3

    const-string p5, "aperture"

    invoke-virtual {p4, p5, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p3

    const/16 p4, 0x11

    aget-wide p4, p7, p4

    double-to-int p4, p4

    .line 345
    const-string p5, "offset"

    invoke-virtual {p3, p5, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p3

    const/16 p4, 0x12

    aget-wide p4, p7, p4

    double-to-int p4, p4

    const-string p5, "black"

    invoke-virtual {p3, p5, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p3

    const/16 p4, 0x13

    aget-wide p4, p7, p4

    double-to-int p4, p4

    .line 346
    const-string p5, "scale"

    invoke-virtual {p3, p5, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p3

    const/16 p4, 0x14

    aget-wide p4, p7, p4

    double-to-int p4, p4

    const-string p5, "white"

    invoke-virtual {p3, p5, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object p3

    const/16 p4, 0x15

    aget-wide p4, p7, p4

    .line 347
    const-string v0, "renderExposureScale"

    invoke-virtual {p3, v0, p4, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object p3

    const/16 p4, 0x18

    aget-wide p4, p7, p4

    const-wide/16 v0, 0x0

    cmpl-double p4, p4, v0

    if-lez p4, :cond_0

    const/4 p4, 0x1

    goto :goto_0

    :cond_0
    move p4, p6

    :goto_0
    const-string p5, "darktableAuto"

    invoke-virtual {p3, p5, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p3

    .line 348
    iget-object p4, p0, Lcom/prismraw/camera/N7Job;->streamToken:Ljava/lang/String;

    const-string p5, "streamToken"

    invoke-virtual {p3, p5, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance p4, Ljava/io/File;

    const-string p5, "n7-dng.tmp"

    invoke-direct {p4, p2, p5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 349
    invoke-virtual {p4}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object p5

    invoke-virtual {p3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p3

    sget-object p7, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p3, p7}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p3

    new-array p6, p6, [Ljava/nio/file/OpenOption;

    invoke-static {p5, p3, p6}, Ljava/nio/file/Files;->write(Ljava/nio/file/Path;[B[Ljava/nio/file/OpenOption;)Ljava/nio/file/Path;

    .line 350
    invoke-virtual {p4}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p3

    new-instance p4, Ljava/io/File;

    const-string p5, "n7-dng.json"

    invoke-direct {p4, p2, p5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p4}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p4

    invoke-static {p3, p4}, Landroid/system/Os;->rename(Ljava/lang/String;Ljava/lang/String;)V

    .line 351
    iget-object p3, p0, Lcom/prismraw/camera/N7Job;->packer:Ljava/lang/Process;

    if-eqz p3, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/N7Job;->packer:Ljava/lang/Process;

    return-object p1

    .line 352
    :cond_1
    new-instance p3, Ljava/io/File;

    const-string p4, "dng.log"

    invoke-direct {p3, p2, p4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string p4, "n7_dng.py"

    invoke-static {p1, p2, p4, p3}, Lcom/prismraw/camera/DngFirst;->engine(Landroid/content/Context;Ljava/io/File;Ljava/lang/String;Ljava/io/File;)Ljava/lang/ProcessBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object p1

    return-object p1
.end method

.method private startPacker(Landroid/content/Context;Ljava/io/File;)V
    .locals 4

    .line 99
    const-string v0, "n7-stream"

    :try_start_0
    invoke-static {p2}, Lcom/prismraw/camera/N7DngStream;->begin(Ljava/io/File;)Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_0

    return-void

    .line 100
    :cond_0
    iput-object v1, p0, Lcom/prismraw/camera/N7Job;->streamToken:Ljava/lang/String;

    const-string v1, "n7_dng.py"

    new-instance v2, Ljava/io/File;

    const-string v3, "dng.log"

    invoke-direct {v2, p2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {p1, p2, v1, v2}, Lcom/prismraw/camera/DngFirst;->engine(Landroid/content/Context;Ljava/io/File;Ljava/lang/String;Ljava/io/File;)Ljava/lang/ProcessBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object p1

    iput-object p1, p0, Lcom/prismraw/camera/N7Job;->packer:Ljava/lang/Process;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 101
    goto :goto_0

    :catch_0
    move-exception p1

    const-string v1, "JCamN7"

    const-string v2, "DNG streaming unavailable"

    invoke-static {v1, v2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    new-instance p1, Ljava/io/File;

    invoke-direct {p1, p2, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 102
    :goto_0
    return-void
.end method

.method private stopAlignment()V
    .locals 1

    .line 397
    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->matcher:Ljava/lang/Process;

    invoke-static {v0}, Lcom/prismraw/camera/N7Job;->stopProcess(Ljava/lang/Process;)V

    .line 398
    return-void
.end method

.method private static stopProcess(Ljava/lang/Process;)V
    .locals 2

    .line 401
    if-eqz p0, :cond_3

    invoke-virtual {p0}, Ljava/lang/Process;->isAlive()Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_1

    .line 402
    :cond_0
    invoke-virtual {p0}, Ljava/lang/Process;->destroyForcibly()Ljava/lang/Process;

    .line 403
    const/4 v0, 0x0

    .line 404
    :goto_0
    invoke-virtual {p0}, Ljava/lang/Process;->isAlive()Z

    move-result v1

    if-eqz v1, :cond_1

    .line 405
    :try_start_0
    invoke-virtual {p0}, Ljava/lang/Process;->waitFor()I
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    .line 406
    goto :goto_0

    :catch_0
    move-exception v0

    const/4 v0, 0x1

    goto :goto_0

    .line 408
    :cond_1
    if-eqz v0, :cond_2

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    .line 409
    :cond_2
    return-void

    .line 401
    :cond_3
    :goto_1
    return-void
.end method

.method private temporalNoise(Ljava/io/File;Lcom/prismraw/camera/N7Job$Decoded;I[FZ)Lorg/json/JSONObject;
    .locals 34
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 420
    move-object/from16 v0, p2

    move/from16 v7, p3

    new-instance v8, Lorg/json/JSONObject;

    invoke-direct {v8}, Lorg/json/JSONObject;-><init>()V

    .line 421
    const-string v9, "mode"

    if-nez p5, :cond_0

    const-string v0, "iso_calibration"

    invoke-virtual {v8, v9, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 422
    :cond_0
    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/N7Job;->awaitAlignment()V

    .line 423
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v10

    .line 424
    nop

    .line 425
    const/4 v12, 0x0

    move v1, v12

    const-wide/16 v2, 0x0

    :goto_0
    const/4 v15, 0x4

    if-ge v1, v15, :cond_1

    iget-object v4, v0, Lcom/prismraw/camera/N7Job$Decoded;->classic:Lorg/json/JSONArray;

    invoke-virtual {v4, v1}, Lorg/json/JSONArray;->getJSONArray(I)Lorg/json/JSONArray;

    move-result-object v4

    invoke-virtual {v4, v12}, Lorg/json/JSONArray;->getDouble(I)D

    move-result-wide v4

    const-wide/high16 v15, 0x4010000000000000L    # 4.0

    div-double/2addr v4, v15

    add-double/2addr v2, v4

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 427
    :cond_1
    iget-object v1, v0, Lcom/prismraw/camera/N7Job$Decoded;->metadata:Lorg/json/JSONObject;

    const-string v4, "white"

    invoke-virtual {v1, v4}, Lorg/json/JSONObject;->getDouble(Ljava/lang/String;)D

    move-result-wide v4

    sub-double/2addr v4, v2

    .line 428
    invoke-static/range {p1 .. p1}, Lcom/prismraw/camera/N7Job;->readNeif(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v6

    .line 429
    const-string v3, "phases"

    invoke-virtual {v6, v3}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v1

    .line 430
    const-string v2, "neif"

    invoke-virtual {v8, v2, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 431
    new-array v2, v15, [D

    new-array v12, v15, [D

    .line 432
    nop

    .line 433
    const/4 v13, 0x0

    const/4 v14, 0x0

    :goto_1
    move-wide/from16 v18, v10

    const-string v10, "shot"

    const-string v11, "readVariance"

    if-ge v13, v15, :cond_6

    .line 434
    if-nez v1, :cond_2

    const/16 v20, 0x0

    goto :goto_2

    :cond_2
    invoke-virtual {v1, v13}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v20

    :goto_2
    move-object/from16 v15, v20

    .line 435
    if-eqz v15, :cond_3

    .line 436
    move-wide/from16 v20, v4

    move-object v5, v3

    const-wide/16 v3, 0x0

    invoke-virtual {v15, v11, v3, v4}, Lorg/json/JSONObject;->optDouble(Ljava/lang/String;D)D

    move-result-wide v16

    invoke-static/range {v16 .. v17}, Lcom/prismraw/camera/N7Job;->positiveVariance(D)D

    move-result-wide v16

    aput-wide v16, v2, v13

    .line 437
    invoke-virtual {v15, v10, v3, v4}, Lorg/json/JSONObject;->optDouble(Ljava/lang/String;D)D

    move-result-wide v10

    invoke-static {v10, v11}, Lcom/prismraw/camera/N7Job;->positiveVariance(D)D

    move-result-wide v10

    aput-wide v10, v12, v13

    goto :goto_3

    .line 435
    :cond_3
    move-wide/from16 v20, v4

    move-object v5, v3

    const-wide/16 v3, 0x0

    .line 439
    :goto_3
    aget-wide v10, v2, v13

    cmpl-double v10, v10, v3

    if-eqz v10, :cond_5

    aget-wide v10, v12, v13

    cmpl-double v10, v10, v3

    if-nez v10, :cond_4

    goto :goto_4

    :cond_4
    const/4 v3, 0x0

    goto :goto_5

    :cond_5
    :goto_4
    const/4 v3, 0x1

    :goto_5
    or-int/2addr v14, v3

    .line 433
    add-int/lit8 v13, v13, 0x1

    move-object v3, v5

    move-wide/from16 v10, v18

    move-wide/from16 v4, v20

    const/4 v15, 0x4

    goto :goto_1

    .line 441
    :cond_6
    move-wide/from16 v20, v4

    move-object v5, v3

    new-instance v13, Lcom/prismraw/camera/N7TemporalNoise$Estimate;

    invoke-direct {v13}, Lcom/prismraw/camera/N7TemporalNoise$Estimate;-><init>()V

    .line 442
    const-string v15, "JCamN7"

    if-eqz v14, :cond_7

    .line 444
    :try_start_0
    iget v1, v0, Lcom/prismraw/camera/N7Job$Decoded;->width:I

    iget v3, v0, Lcom/prismraw/camera/N7Job$Decoded;->height:I
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1

    move-object/from16 v0, p1

    move-object v14, v2

    move v2, v3

    move-object v4, v5

    move/from16 v3, p3

    move-wide/from16 p1, v20

    move-object/from16 v20, v13

    move-object v13, v4

    move-wide/from16 v4, p1

    move-object/from16 v21, v13

    move-object v13, v6

    move-object/from16 v6, p4

    :try_start_1
    invoke-static/range {v0 .. v6}, Lcom/prismraw/camera/N7TemporalNoise;->estimate(Ljava/io/File;IIID[F)Lcom/prismraw/camera/N7TemporalNoise$Estimate;

    move-result-object v0
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_0

    .line 447
    goto :goto_8

    .line 445
    :catch_0
    move-exception v0

    goto :goto_6

    :catch_1
    move-exception v0

    move-object v14, v2

    move-wide/from16 p1, v20

    move-object/from16 v21, v5

    move-object/from16 v20, v13

    move-object v13, v6

    .line 446
    :goto_6
    const-string v1, "N7 temporal noise could not read the aligned RAW samples"

    invoke-static {v15, v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_7

    .line 442
    :cond_7
    move-object v14, v2

    move-wide/from16 p1, v20

    move-object/from16 v21, v5

    move-object/from16 v20, v13

    move-object v13, v6

    .line 449
    :goto_7
    move-object/from16 v0, v20

    :goto_8
    iget-object v1, v0, Lcom/prismraw/camera/N7TemporalNoise$Estimate;->phases:[Lcom/prismraw/camera/N7TemporalNoise$Phase;

    .line 450
    new-instance v2, Lorg/json/JSONArray;

    invoke-direct {v2}, Lorg/json/JSONArray;-><init>()V

    .line 451
    nop

    .line 452
    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    :goto_9
    array-length v6, v1

    if-ge v3, v6, :cond_10

    .line 453
    aget-object v6, v1, v3

    .line 454
    aget-wide v22, v14, v3

    const-wide/16 v16, 0x0

    cmpl-double v20, v22, v16

    if-lez v20, :cond_8

    aget-wide v22, v14, v3

    move-object/from16 v20, v0

    move-wide/from16 v32, v22

    move-object/from16 v22, v1

    move-wide/from16 v0, v32

    goto :goto_a

    :cond_8
    move-object/from16 v20, v0

    move-object/from16 v22, v1

    iget-wide v0, v6, Lcom/prismraw/camera/N7TemporalNoise$Phase;->read:D

    .line 455
    :goto_a
    aget-wide v23, v12, v3

    cmpl-double v23, v23, v16

    if-lez v23, :cond_9

    aget-wide v23, v12, v3

    move-wide/from16 v32, v23

    move-object/from16 v23, v8

    move-object/from16 v24, v9

    move-wide/from16 v8, v32

    goto :goto_b

    :cond_9
    move-object/from16 v23, v8

    move-object/from16 v24, v9

    iget-wide v8, v6, Lcom/prismraw/camera/N7TemporalNoise$Phase;->shot:D

    .line 456
    :goto_b
    move-object/from16 v25, v15

    new-instance v15, Lorg/json/JSONObject;

    invoke-direct {v15}, Lorg/json/JSONObject;-><init>()V

    move-object/from16 v26, v13

    const-string v13, "phase"

    invoke-virtual {v15, v13, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v13

    const-string v15, "stableTiles"

    move-object/from16 v27, v2

    iget v2, v6, Lcom/prismraw/camera/N7TemporalNoise$Phase;->tiles:I

    invoke-virtual {v13, v15, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    iget v13, v6, Lcom/prismraw/camera/N7TemporalNoise$Phase;->dark:I

    .line 457
    const-string v15, "darkTiles"

    invoke-virtual {v2, v15, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    const-string v13, "brightTiles"

    iget v15, v6, Lcom/prismraw/camera/N7TemporalNoise$Phase;->bright:I

    invoke-virtual {v2, v13, v15}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    move-object v15, v12

    iget-wide v12, v6, Lcom/prismraw/camera/N7TemporalNoise$Phase;->row:D

    .line 458
    const-string v6, "rowVariance"

    invoke-virtual {v2, v6, v12, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v2

    aget v6, p4, v3

    float-to-double v12, v6

    const-string v6, "fallbackShot"

    invoke-virtual {v2, v6, v12, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v2

    add-int/lit8 v6, v3, 0x4

    aget v6, p4, v6

    float-to-double v12, v6

    .line 459
    const-string v6, "fallbackReadVariance"

    invoke-virtual {v2, v6, v12, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v2

    .line 460
    const-wide/16 v12, 0x0

    cmpl-double v6, v0, v12

    const-string v28, "NEIF"

    const-string v29, "N7"

    if-lez v6, :cond_c

    .line 461
    add-int/lit8 v4, v4, 0x1

    .line 462
    aget-wide v16, v14, v3

    cmpl-double v6, v16, v12

    if-lez v6, :cond_a

    move-object/from16 v6, v28

    goto :goto_c

    :cond_a
    move-object/from16 v6, v29

    :goto_c
    const-string v12, "readSource"

    invoke-virtual {v2, v12, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    .line 463
    invoke-virtual {v6, v11, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v6

    invoke-static {v0, v1}, Ljava/lang/Math;->sqrt(D)D

    move-result-wide v12

    move-object/from16 v31, v10

    move-object/from16 v30, v11

    move-wide/from16 v10, p1

    mul-double/2addr v12, v10

    move/from16 p1, v4

    const-string v4, "readSigmaDn"

    invoke-virtual {v6, v4, v12, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    .line 464
    const/4 v4, 0x0

    :goto_d
    if-ge v4, v7, :cond_b

    mul-int/lit8 v6, v4, 0x8

    const/4 v12, 0x4

    add-int/2addr v6, v12

    add-int/2addr v6, v3

    double-to-float v13, v0

    aput v13, p4, v6

    add-int/lit8 v4, v4, 0x1

    goto :goto_d

    :cond_b
    const/4 v12, 0x4

    move/from16 v4, p1

    goto :goto_e

    .line 460
    :cond_c
    move-object/from16 v31, v10

    move-object/from16 v30, v11

    const/4 v12, 0x4

    move-wide/from16 v10, p1

    .line 466
    :goto_e
    const-wide/16 v16, 0x0

    cmpl-double v0, v8, v16

    if-lez v0, :cond_e

    .line 467
    add-int/lit8 v5, v5, 0x1

    .line 468
    aget-wide v0, v15, v3

    cmpl-double v0, v0, v16

    if-lez v0, :cond_d

    move-object/from16 v0, v28

    goto :goto_f

    :cond_d
    move-object/from16 v0, v29

    :goto_f
    const-string v1, "shotSource"

    invoke-virtual {v2, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    move-object/from16 v1, v31

    invoke-virtual {v0, v1, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    .line 469
    const/4 v0, 0x0

    :goto_10
    if-ge v0, v7, :cond_f

    mul-int/lit8 v6, v0, 0x8

    add-int/2addr v6, v3

    double-to-float v13, v8

    aput v13, p4, v6

    add-int/lit8 v0, v0, 0x1

    goto :goto_10

    .line 466
    :cond_e
    move-object/from16 v1, v31

    .line 471
    :cond_f
    move-object/from16 v0, v27

    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 452
    add-int/lit8 v3, v3, 0x1

    move-object v2, v0

    move-wide/from16 p1, v10

    move-object v12, v15

    move-object/from16 v0, v20

    move-object/from16 v8, v23

    move-object/from16 v9, v24

    move-object/from16 v15, v25

    move-object/from16 v13, v26

    move-object/from16 v11, v30

    move-object v10, v1

    move-object/from16 v1, v22

    goto/16 :goto_9

    .line 473
    :cond_10
    move-wide/from16 v10, p1

    move-object/from16 v20, v0

    move-object v0, v2

    move-object/from16 v23, v8

    move-object/from16 v24, v9

    move-object/from16 v26, v13

    move-object/from16 v25, v15

    const-string v1, "aligned_temporal"

    move-object/from16 v2, v23

    move-object/from16 v3, v24

    invoke-virtual {v2, v3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "frames"

    invoke-virtual {v1, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    move-object/from16 v3, v20

    iget v3, v3, Lcom/prismraw/camera/N7TemporalNoise$Estimate;->alignedFrames:I

    .line 474
    const-string v6, "alignedFrames"

    move-object/from16 v7, v26

    invoke-virtual {v7, v6, v3}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v3

    invoke-virtual {v1, v6, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "spanDn"

    invoke-virtual {v1, v3, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v1

    .line 475
    const-string v3, "readPhases"

    invoke-virtual {v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "shotPhases"

    invoke-virtual {v1, v3, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    move-object/from16 v3, v21

    invoke-virtual {v1, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    .line 476
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    sub-long v3, v3, v18

    const-string v1, "ms"

    invoke-virtual {v0, v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 477
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "N7_TEMPORAL_NOISE "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    move-object/from16 v1, v25

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 478
    return-object v2
.end method

.method private static temporalNoiseEnabled(Landroid/content/Context;)Z
    .locals 2

    .line 486
    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    .line 487
    const-string v0, "n7TemporalNoise"

    const/4 v1, 0x1

    invoke-interface {p0, v0, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result p0

    .line 486
    return p0
.end method

.method static unpackFrame(Lcom/prismraw/camera/JsrSfBurst$Frame;)Ljava/nio/ByteBuffer;
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 60
    iget v0, p0, Lcom/prismraw/camera/JsrSfBurst$Frame;->width:I

    iget v1, p0, Lcom/prismraw/camera/JsrSfBurst$Frame;->height:I

    .line 61
    int-to-long v2, v0

    int-to-long v4, v1

    mul-long/2addr v2, v4

    .line 62
    sget-boolean v4, Lcom/prismraw/camera/N7Job;->COMPACT:Z

    if-eqz v4, :cond_1

    iget v4, p0, Lcom/prismraw/camera/JsrSfBurst$Frame;->format:I

    const/16 v5, 0x25

    if-ne v4, v5, :cond_1

    const/4 v4, 0x4

    if-lt v0, v4, :cond_1

    const/4 v4, 0x2

    if-lt v1, v4, :cond_1

    rem-int/lit8 v4, v0, 0x4

    if-nez v4, :cond_1

    rem-int/lit8 v4, v1, 0x2

    if-nez v4, :cond_1

    const-wide/32 v4, 0x3fffffff

    cmp-long v4, v2, v4

    if-gtz v4, :cond_1

    .line 64
    invoke-virtual {p0}, Lcom/prismraw/camera/JsrSfBurst$Frame;->packed()Ljava/nio/ByteBuffer;

    move-result-object v4

    invoke-virtual {v4}, Ljava/nio/ByteBuffer;->slice()Ljava/nio/ByteBuffer;

    move-result-object v4

    .line 65
    invoke-virtual {v4}, Ljava/nio/ByteBuffer;->isDirect()Z

    move-result v5

    if-eqz v5, :cond_1

    invoke-virtual {v4}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v5

    int-to-long v5, v5

    const-wide/16 v7, 0x4

    div-long v7, v2, v7

    const-wide/16 v9, 0x5

    mul-long/2addr v7, v9

    cmp-long v5, v5, v7

    if-nez v5, :cond_1

    .line 66
    const-wide/16 v5, 0x2

    mul-long/2addr v2, v5

    long-to-int v2, v2

    invoke-static {v2}, Ljava/nio/ByteBuffer;->allocateDirect(I)Ljava/nio/ByteBuffer;

    move-result-object v2

    .line 68
    :try_start_0
    invoke-static {v4, v2, v0, v1}, Lcom/prismraw/camera/N7Job;->expandRaw10(Ljava/nio/ByteBuffer;Ljava/nio/ByteBuffer;II)Z

    move-result v0
    :try_end_0
    .catch Ljava/lang/UnsatisfiedLinkError; {:try_start_0 .. :try_end_0} :catch_0

    if-eqz v0, :cond_0

    return-object v2

    .line 69
    :cond_0
    goto :goto_0

    :catch_0
    move-exception v0

    const-string v1, "JCamN7"

    const-string v2, "RAW10 native unavailable"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 72
    :cond_1
    :goto_0
    invoke-virtual {p0}, Lcom/prismraw/camera/JsrSfBurst$Frame;->unpacked()Ljava/nio/ByteBuffer;

    move-result-object p0

    return-object p0
.end method

.method private waitingAlignment()V
    .locals 3

    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->listener:Lcom/prismraw/camera/N7Job$Progress;

    if-eqz v0, :cond_0

    const/4 v1, -0x2

    const/4 v2, 0x0

    invoke-interface {v0, v1, v2}, Lcom/prismraw/camera/N7Job$Progress;->update(II)V

    :cond_0
    return-void
.end method

.method private static warm(Ljava/io/File;)V
    .locals 3

    .line 77
    sget-object v0, Lcom/prismraw/camera/N7Job;->preparing:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x1

    const/4 v2, 0x0

    invoke-virtual {v0, v2, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->compareAndSet(ZZ)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 79
    :cond_0
    :try_start_0
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/prismraw/camera/N7Job$$ExternalSyntheticLambda1;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/N7Job$$ExternalSyntheticLambda1;-><init>(Ljava/io/File;)V

    const-string p0, "n7-opencl-build"

    invoke-direct {v0, v1, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 83
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/OutOfMemoryError; {:try_start_0 .. :try_end_0} :catch_0

    .line 84
    goto :goto_0

    :catch_0
    move-exception p0

    sget-object p0, Lcom/prismraw/camera/N7Job;->preparing:Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-virtual {p0, v2}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 85
    :goto_0
    return-void
.end method

.method private static native warmNative(Ljava/lang/String;)V
.end method

.method private static writeDngPreview(Ljava/io/File;Landroid/graphics/Bitmap;I)V
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 319
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v0

    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v1

    .line 320
    invoke-static {v0, v1}, Ljava/lang/Math;->max(II)I

    move-result v2

    int-to-float v2, v2

    const/high16 v3, 0x44c80000    # 1600.0f

    div-float/2addr v3, v2

    const/high16 v2, 0x3f800000    # 1.0f

    invoke-static {v2, v3}, Ljava/lang/Math;->min(FF)F

    move-result v2

    .line 321
    int-to-float v0, v0

    mul-float/2addr v0, v2

    invoke-static {v0}, Ljava/lang/Math;->round(F)I

    move-result v0

    const/4 v3, 0x1

    invoke-static {v3, v0}, Ljava/lang/Math;->max(II)I

    move-result v0

    int-to-float v1, v1

    mul-float/2addr v1, v2

    .line 322
    invoke-static {v1}, Ljava/lang/Math;->round(F)I

    move-result v1

    invoke-static {v3, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    .line 321
    invoke-static {p1, v0, v1, v3}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;

    move-result-object v0

    .line 323
    nop

    .line 325
    const/4 v1, 0x6

    if-ne p2, v1, :cond_0

    const/16 p2, -0x5a

    goto :goto_0

    :cond_0
    const/4 v1, 0x5

    if-ne p2, v1, :cond_1

    const/16 p2, 0x5a

    goto :goto_0

    :cond_1
    const/4 v1, 0x3

    if-ne p2, v1, :cond_2

    const/16 p2, 0xb4

    goto :goto_0

    :cond_2
    const/4 p2, 0x0

    .line 326
    :goto_0
    if-eqz p2, :cond_3

    .line 327
    :try_start_0
    new-instance v9, Landroid/graphics/Matrix;

    invoke-direct {v9}, Landroid/graphics/Matrix;-><init>()V

    .line 328
    int-to-float p2, p2

    invoke-virtual {v9, p2}, Landroid/graphics/Matrix;->setRotate(F)V

    .line 329
    invoke-virtual {v0}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v7

    invoke-virtual {v0}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v8

    const/4 v10, 0x1

    const/4 v5, 0x0

    const/4 v6, 0x0

    move-object v4, v0

    invoke-static/range {v4 .. v10}, Landroid/graphics/Bitmap;->createBitmap(Landroid/graphics/Bitmap;IIIILandroid/graphics/Matrix;Z)Landroid/graphics/Bitmap;

    move-result-object p2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    .line 333
    :catchall_0
    move-exception p0

    move-object p2, v0

    goto :goto_2

    .line 326
    :cond_3
    move-object p2, v0

    .line 331
    :goto_1
    :try_start_1
    new-instance v1, Ljava/io/File;

    const-string v2, "dng-preview.jpg"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/16 p0, 0x5c

    invoke-static {p2, v1, p0}, Lcom/prismraw/camera/N7Job;->encodeJpeg(Landroid/graphics/Bitmap;Ljava/io/File;I)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 333
    if-eq p2, v0, :cond_4

    invoke-virtual {p2}, Landroid/graphics/Bitmap;->recycle()V

    .line 334
    :cond_4
    if-eq v0, p1, :cond_5

    invoke-virtual {v0}, Landroid/graphics/Bitmap;->recycle()V

    .line 336
    :cond_5
    return-void

    .line 333
    :catchall_1
    move-exception p0

    :goto_2
    if-eq p2, v0, :cond_6

    invoke-virtual {p2}, Landroid/graphics/Bitmap;->recycle()V

    .line 334
    :cond_6
    if-eq v0, p1, :cond_7

    invoke-virtual {v0}, Landroid/graphics/Bitmap;->recycle()V

    .line 335
    :cond_7
    throw p0
.end method

.method private static writeNoise([FILjava/lang/Integer;)V
    .locals 10

    .line 503
    if-eqz p2, :cond_1

    invoke-virtual {p2}, Ljava/lang/Integer;->intValue()I

    move-result v0

    if-gtz v0, :cond_0

    goto :goto_0

    :cond_0
    invoke-virtual {p2}, Ljava/lang/Integer;->intValue()I

    move-result p2

    goto :goto_1

    :cond_1
    :goto_0
    const/16 p2, 0x64

    .line 504
    :goto_1
    int-to-double v0, p2

    const-wide v2, 0x4140bf1c00000000L    # 2195000.0

    div-double/2addr v2, v0

    .line 505
    const-wide/high16 v4, 0x4049000000000000L    # 50.0

    div-double/2addr v0, v4

    invoke-static {v0, v1}, Ljava/lang/Math;->log(D)D

    move-result-wide v0

    const-wide/high16 v4, 0x4000000000000000L    # 2.0

    invoke-static {v4, v5}, Ljava/lang/Math;->log(D)D

    move-result-wide v6

    div-double/2addr v0, v6

    .line 506
    const-wide/high16 v6, 0x4014000000000000L    # 5.0

    div-double/2addr v0, v6

    const-wide/high16 v6, 0x3ff0000000000000L    # 1.0

    invoke-static {v6, v7, v0, v1}, Ljava/lang/Math;->min(DD)D

    move-result-wide v0

    const-wide/16 v8, 0x0

    invoke-static {v8, v9, v0, v1}, Ljava/lang/Math;->max(DD)D

    move-result-wide v0

    const-wide/high16 v8, 0x3fd0000000000000L    # 0.25

    invoke-static {v8, v9, v0, v1}, Ljava/lang/Math;->pow(DD)D

    move-result-wide v0

    const-wide/high16 v8, 0x4034000000000000L    # 20.0

    mul-double/2addr v0, v8

    .line 507
    add-int/lit8 p2, p1, 0x4

    div-double/2addr v6, v2

    double-to-float v6, v6

    invoke-static {p0, p1, p2, v6}, Ljava/util/Arrays;->fill([FIIF)V

    .line 508
    add-int/lit8 p1, p1, 0x8

    div-double/2addr v0, v2

    invoke-static {v0, v1, v4, v5}, Ljava/lang/Math;->pow(DD)D

    move-result-wide v0

    double-to-float v0, v0

    invoke-static {p0, p2, p1, v0}, Ljava/util/Arrays;->fill([FIIF)V

    .line 509
    return-void
.end method


# virtual methods
.method awaitAlignment()V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;,
            Ljava/lang/InterruptedException;
        }
    .end annotation

    .line 385
    iget-boolean v0, p0, Lcom/prismraw/camera/N7Job;->alignmentReady:Z

    if-eqz v0, :cond_0

    return-void

    .line 386
    :cond_0
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/prismraw/camera/N7Job;->registrationName:Ljava/lang/String;

    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->matcher:Ljava/lang/Process;

    invoke-virtual {v0}, Ljava/lang/Process;->waitFor()I

    move-result v0

    .line 387
    iget-object v1, p0, Lcom/prismraw/camera/N7Job;->alignmentLog:Ljava/io/File;

    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v1

    const-wide/16 v3, 0x0

    cmp-long v1, v1, v3

    if-lez v1, :cond_4

    iget-object v1, p0, Lcom/prismraw/camera/N7Job;->alignmentLog:Ljava/io/File;

    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v1

    const-wide/32 v3, 0x10000

    cmp-long v1, v1, v3

    if-gez v1, :cond_4

    .line 388
    iget-object v1, p0, Lcom/prismraw/camera/N7Job;->alignmentLog:Ljava/io/File;

    invoke-virtual {v1}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v1

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-static {v1, v2}, Ljava/nio/file/Files;->readAllLines(Ljava/nio/file/Path;Ljava/nio/charset/Charset;)Ljava/util/List;

    move-result-object v1

    .line 389
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_0
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_3

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    const-string v4, "N7_DIS_NEON "

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_1

    const-string v4, "DIS ARM NEON"

    iput-object v4, p0, Lcom/prismraw/camera/N7Job;->registrationName:Ljava/lang/String;

    :cond_1
    const-string v4, "N7_REFERENCE "

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_2

    const-string v4, "reference only"

    iput-object v4, p0, Lcom/prismraw/camera/N7Job;->registrationName:Ljava/lang/String;

    :cond_2
    const-string v4, "JCamN7"

    invoke-static {v4, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 390
    :cond_3
    iget-object v2, p0, Lcom/prismraw/camera/N7Job;->diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "DIS \u9000\u51fa\u7801 "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "\n"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-static {v4, v1}, Ljava/lang/String;->join(Ljava/lang/CharSequence;Ljava/lang/Iterable;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 392
    :cond_4
    if-nez v0, :cond_6

    iget-object v1, p0, Lcom/prismraw/camera/N7Job;->registrationName:Ljava/lang/String;

    if-nez v1, :cond_5

    new-instance v1, Ljava/io/IOException;

    const-string v2, "DIS registration result missing"

    invoke-direct {v1, v2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v1

    .line 393
    :cond_5
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/N7Job;->alignmentReady:Z

    .line 394
    return-void

    .line 392
    :cond_6
    new-instance v1, Ljava/io/IOException;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "DIS \u914d\u51c6\u5931\u8d25\uff0c\u9000\u51fa\u7801 "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v1
.end method

.method nativeCheckpoint(Ljava/lang/String;)V
    .locals 1

    .line 123
    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    invoke-virtual {v0, p1}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    return-void
.end method

.method progress(II)V
    .locals 4

    .line 116
    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->listener:Lcom/prismraw/camera/N7Job$Progress;

    invoke-interface {v0, p1, p2}, Lcom/prismraw/camera/N7Job$Progress;->update(II)V

    .line 117
    const/4 v0, 0x1

    if-eq p1, v0, :cond_0

    if-eq p1, p2, :cond_0

    rem-int/lit8 v0, p1, 0x8

    if-nez v0, :cond_1

    .line 118
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Prior tile "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "/"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v2, "JCamN7"

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 119
    iget-object v0, p0, Lcom/prismraw/camera/N7Job;->diagnostics:Lcom/prismraw/camera/N7CaptureDiagnostics;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u91cd\u5efa\u5757\u5b8c\u6210 "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 121
    :cond_1
    return-void
.end method

.method native runNative(Lcom/prismraw/camera/N7Htp$Job;Ljava/lang/String;Ljava/lang/String;III[I[F[DFLandroid/graphics/Bitmap;IZLandroid/content/res/AssetManager;)[D
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation
.end method
