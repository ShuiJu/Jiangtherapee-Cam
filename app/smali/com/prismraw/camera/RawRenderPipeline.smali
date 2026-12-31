.class final Lcom/prismraw/camera/RawRenderPipeline;
.super Ljava/lang/Object;
.source "RawRenderPipeline.java"

# interfaces
.implements Lcom/prismraw/camera/RenderPipeline;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/prismraw/camera/RawRenderPipeline$Prepared;
    }
.end annotation


# static fields
.field private static capturePipeline:Lcom/prismraw/camera/RawRenderPipeline;


# instance fields
.field private volatile closed:Z

.field private final context:Landroid/content/Context;

.field private film:Lcom/prismraw/camera/FilmEngine;

.field private volatile generation:I

.field private final lifecycle:Lcom/prismraw/camera/NativeRaw$Cancellation;

.field private loaded:Landroid/net/Uri;

.field private final main:Landroid/os/Handler;

.field private metadata:Lorg/json/JSONObject;

.field private pending:Ljava/lang/Runnable;

.field private previewCancellation:Lcom/prismraw/camera/NativeRaw$Cancellation;

.field private raw:J

.field private final thread:Landroid/os/HandlerThread;

.field private final worker:Landroid/os/Handler;


# direct methods
.method constructor <init>(Landroid/content/Context;)V
    .locals 3

    .line 16
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 14
    new-instance v0, Landroid/os/HandlerThread;

    const-string v1, "Prism development"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Landroid/os/HandlerThread;-><init>(Ljava/lang/String;I)V

    iput-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->thread:Landroid/os/HandlerThread;

    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->main:Landroid/os/Handler;

    .line 15
    new-instance v0, Lcom/prismraw/camera/NativeRaw$Cancellation;

    invoke-direct {v0}, Lcom/prismraw/camera/NativeRaw$Cancellation;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->lifecycle:Lcom/prismraw/camera/NativeRaw$Cancellation;

    .line 16
    invoke-virtual {p1}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p1

    iput-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    iget-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->thread:Landroid/os/HandlerThread;

    invoke-virtual {p1}, Landroid/os/HandlerThread;->start()V

    new-instance p1, Landroid/os/Handler;

    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->thread:Landroid/os/HandlerThread;

    invoke-virtual {v0}, Landroid/os/HandlerThread;->getLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-direct {p1, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->worker:Landroid/os/Handler;

    return-void
.end method

.method private static curveParams(Lcom/prismraw/camera/EditRecipe;[D)[D
    .locals 4

    .line 44
    invoke-virtual {p0}, Lcom/prismraw/camera/EditRecipe;->curveMask()I

    move-result v0

    if-nez v0, :cond_0

    const/4 p0, 0x0

    return-object p0

    .line 45
    :cond_0
    invoke-virtual {p0}, Lcom/prismraw/camera/EditRecipe;->curveData()[D

    move-result-object p0

    const/16 v0, 0x73

    invoke-static {p0, v0}, Ljava/util/Arrays;->copyOf([DI)[D

    move-result-object p0

    .line 46
    const/16 v0, 0x61

    const/16 v1, 0x9

    const/4 v2, 0x0

    invoke-static {p1, v2, p0, v0, v1}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 47
    move p1, v2

    :goto_0
    const/4 v0, 0x3

    if-ge p1, v0, :cond_1

    sget-object v1, Lcom/prismraw/camera/SpectralColor;->TO_ENGINE:[[D

    aget-object v1, v1, p1

    mul-int/lit8 v3, p1, 0x3

    add-int/lit8 v3, v3, 0x6a

    invoke-static {v1, v2, p0, v3, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    add-int/lit8 p1, p1, 0x1

    goto :goto_0

    .line 48
    :cond_1
    return-object p0
.end method

.method static declared-synchronized exportCaptureJpeg(Landroid/content/Context;Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/EditRecipe;DLcom/prismraw/camera/RenderPipeline$Callback;)V
    .locals 9

    const-class v0, Lcom/prismraw/camera/RawRenderPipeline;

    monitor-enter v0

    .line 58
    :try_start_0
    sget-object v1, Lcom/prismraw/camera/RawRenderPipeline;->capturePipeline:Lcom/prismraw/camera/RawRenderPipeline;

    if-nez v1, :cond_0

    new-instance v1, Lcom/prismraw/camera/RawRenderPipeline;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/RawRenderPipeline;-><init>(Landroid/content/Context;)V

    sput-object v1, Lcom/prismraw/camera/RawRenderPipeline;->capturePipeline:Lcom/prismraw/camera/RawRenderPipeline;

    .line 59
    :cond_0
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v1, p1, Lcom/prismraw/camera/RawStore$Saved;->name:Ljava/lang/String;

    iget-object v2, p1, Lcom/prismraw/camera/RawStore$Saved;->name:Ljava/lang/String;

    const/16 v3, 0x2e

    invoke-virtual {v2, v3}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v2

    const/4 v3, 0x0

    invoke-virtual {v1, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v1, ".jpg"

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    .line 60
    sget-object p0, Lcom/prismraw/camera/RawRenderPipeline;->capturePipeline:Lcom/prismraw/camera/RawRenderPipeline;

    iget-object p0, p0, Lcom/prismraw/camera/RawRenderPipeline;->worker:Landroid/os/Handler;

    new-instance v8, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda10;

    move-object v1, v8

    move-object v2, p1

    move-object v3, p2

    move-wide v5, p3

    move-object v7, p5

    invoke-direct/range {v1 .. v7}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda10;-><init>(Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/EditRecipe;Ljava/lang/String;DLcom/prismraw/camera/RenderPipeline$Callback;)V

    sget-object v1, Lcom/prismraw/camera/RawRenderPipeline;->capturePipeline:Lcom/prismraw/camera/RawRenderPipeline;
    iget-object v1, v1, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;
    invoke-static {p0, v8, v1}, Lcom/prismraw/camera/SingleDng;->postJpeg(Landroid/os/Handler;Ljava/lang/Runnable;Landroid/content/Context;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 61
    monitor-exit v0

    return-void

    .line 57
    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method static synthetic lambda$exportCaptureJpeg$6(Lcom/prismraw/camera/RawStore$Saved;Lcom/prismraw/camera/EditRecipe;Ljava/lang/String;DLcom/prismraw/camera/RenderPipeline$Callback;)V
    .locals 7

    .line 60
    sget-object v0, Lcom/prismraw/camera/RawRenderPipeline;->capturePipeline:Lcom/prismraw/camera/RawRenderPipeline;

    iget-object v1, p0, Lcom/prismraw/camera/RawStore$Saved;->uri:Landroid/net/Uri;

    move-object v2, p1

    move-object v3, p2

    move-wide v4, p3

    move-object v6, p5

    invoke-direct/range {v0 .. v6}, Lcom/prismraw/camera/RawRenderPipeline;->writeJpeg(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Ljava/lang/String;DLcom/prismraw/camera/RenderPipeline$Callback;)V

    return-void
.end method

.method private load(Landroid/net/Uri;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 21
    iget-wide v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->loaded:Landroid/net/Uri;

    invoke-virtual {p1, v0}, Landroid/net/Uri;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    :cond_0
    iget-wide v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    cmp-long v0, v0, v2

    if-eqz v0, :cond_1

    iget-wide v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v0, v1}, Lcom/prismraw/camera/NativeRaw;->close(J)V

    iput-wide v2, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "r"

    invoke-virtual {v0, p1, v1}, Landroid/content/ContentResolver;->openFileDescriptor(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;

    move-result-object v0

    if-eqz v0, :cond_3

    :try_start_0
    invoke-virtual {v0}, Landroid/os/ParcelFileDescriptor;->getFd()I

    move-result v1

    invoke-static {v1}, Lcom/prismraw/camera/NativeRaw;->open(I)J

    move-result-wide v1

    iput-wide v1, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v0, :cond_2

    invoke-virtual {v0}, Landroid/os/ParcelFileDescriptor;->close()V

    :cond_2
    iput-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->loaded:Landroid/net/Uri;

    new-instance p1, Lorg/json/JSONObject;

    iget-wide v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v0, v1}, Lcom/prismraw/camera/NativeRaw;->metadata(J)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p1, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    iput-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    iget-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    const-string v0, "render-source.json"

    iget-object v1, p0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    invoke-static {p1, v0, v1}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V

    return-void

    :catchall_0
    move-exception p1

    goto :goto_0

    :cond_3
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    const-string v1, "\u65e0\u6cd5\u8bfb\u53d6 DNG"

    invoke-direct {p1, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :goto_0
    if-eqz v0, :cond_4

    :try_start_2
    invoke-virtual {v0}, Landroid/os/ParcelFileDescriptor;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v0

    invoke-virtual {p1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_4
    :goto_1
    throw p1
.end method

.method private prepare(IZLcom/prismraw/camera/NativeRaw$Cancellation;)V
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 24
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    .line 25
    iget-wide v2, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    iget-object v4, p0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    invoke-virtual {v4}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v4

    move v5, p1

    move v6, p2

    move-object v7, p3

    invoke-static/range {v2 .. v7}, Lcom/prismraw/camera/NativeRaw;->prepare(JLandroid/content/res/AssetManager;IZLcom/prismraw/camera/NativeRaw$Cancellation;)V

    .line 26
    new-instance p3, Lorg/json/JSONObject;

    iget-wide v2, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v2, v3}, Lcom/prismraw/camera/NativeRaw;->decodeStats(J)Ljava/lang/String;

    move-result-object v2

    invoke-direct {p3, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    sget-object v2, Lcom/prismraw/camera/RawDecoder;->IDS:[Ljava/lang/String;

    aget-object p1, v2, p1

    const-string v2, "method"

    invoke-virtual {p3, v2, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    .line 27
    const-string p3, "full"

    invoke-virtual {p1, p3, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    sub-long/2addr v2, v0

    const-string p3, "elapsedMs"

    invoke-virtual {p1, p3, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    .line 28
    iget-object p3, p0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    if-eqz p2, :cond_0

    const-string p2, "raw-decode-full.json"

    goto :goto_0

    :cond_0
    const-string p2, "raw-decode-preview.json"

    :goto_0
    invoke-static {p3, p2, p1}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V

    .line 29
    return-void
.end method

.method private render(Lcom/prismraw/camera/EditRecipe;ZLcom/prismraw/camera/NativeRaw$Cancellation;)Landroid/graphics/Bitmap;
    .locals 20
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 31
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    move/from16 v15, p2

    iget v2, v1, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 v3, 0x0

    const/4 v4, 0x2

    if-ne v2, v4, :cond_0

    move v2, v3

    goto :goto_0

    :cond_0
    iget v2, v1, Lcom/prismraw/camera/EditRecipe;->decoder:I

    :goto_0
    move-object/from16 v14, p3

    invoke-direct {v0, v2, v15, v14}, Lcom/prismraw/camera/RawRenderPipeline;->prepare(IZLcom/prismraw/camera/NativeRaw$Cancellation;)V

    iget-object v5, v0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v6, "width"

    invoke-virtual {v5, v6}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result v5

    iget-object v6, v0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v7, "height"

    invoke-virtual {v6, v7}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result v6

    iget-object v7, v0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v8, "flip"

    invoke-virtual {v7, v8}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result v7

    const/4 v8, 0x1

    if-nez v15, :cond_1

    invoke-static {v5, v6, v2}, Lcom/prismraw/camera/RawDecoder;->step(III)I

    move-result v2

    add-int/2addr v5, v2

    sub-int/2addr v5, v8

    div-int/2addr v5, v2

    add-int/2addr v6, v2

    sub-int/2addr v6, v8

    div-int/2addr v6, v2

    :cond_1
    const/4 v2, 0x5

    if-eq v7, v2, :cond_3

    const/4 v2, 0x6

    if-ne v7, v2, :cond_2

    goto :goto_1

    :cond_2
    move v2, v3

    goto :goto_2

    :cond_3
    :goto_1
    move v2, v8

    .line 32
    :goto_2
    if-eqz v2, :cond_4

    move v7, v6

    goto :goto_3

    :cond_4
    move v7, v5

    :goto_3
    if-eqz v2, :cond_5

    goto :goto_4

    :cond_5
    move v5, v6

    :goto_4
    if-eqz v15, :cond_6

    sget-object v2, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;

    goto :goto_5

    :cond_6
    sget-object v2, Landroid/graphics/Bitmap$Config;->RGBA_F16:Landroid/graphics/Bitmap$Config;

    :goto_5
    sget-object v6, Landroid/graphics/ColorSpace$Named;->SRGB:Landroid/graphics/ColorSpace$Named;

    invoke-static {v6}, Landroid/graphics/ColorSpace;->get(Landroid/graphics/ColorSpace$Named;)Landroid/graphics/ColorSpace;

    move-result-object v6

    invoke-static {v7, v5, v2, v3, v6}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;ZLandroid/graphics/ColorSpace;)Landroid/graphics/Bitmap;

    move-result-object v19

    iget v2, v1, Lcom/prismraw/camera/EditRecipe;->mode:I

    if-ne v2, v4, :cond_7

    const/16 v2, 0x9

    new-array v2, v2, [D

    goto :goto_6

    :cond_7
    iget-object v2, v0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    invoke-static {v2, v1}, Lcom/prismraw/camera/DngColor;->cameraToProphoto(Lorg/json/JSONObject;Lcom/prismraw/camera/EditRecipe;)[D

    move-result-object v2

    :goto_6
    invoke-static {v1, v2}, Lcom/prismraw/camera/CaptureColor;->filmInput(Lcom/prismraw/camera/EditRecipe;[D)[D
    move-result-object v3

    .line 33
    iget v2, v1, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 v4, 0x3

    if-ne v2, v4, :cond_8

    :try_start_0
    iget-wide v4, v0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    iget-object v2, v0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    invoke-virtual {v2}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v6

    invoke-static {v3}, Lcom/prismraw/camera/SpectralColor;->cameraInput([D)[D

    move-result-object v7

    invoke-static {}, Lcom/prismraw/camera/DngColor;->toSrgb()[D

    move-result-object v2

    invoke-static {v2}, Lcom/prismraw/camera/SpectralColor;->outputToSrgb([D)[D

    move-result-object v8

    iget v9, v1, Lcom/prismraw/camera/EditRecipe;->filmStock:I

    iget-wide v10, v1, Lcom/prismraw/camera/EditRecipe;->exposureEv:D

    iget-wide v12, v1, Lcom/prismraw/camera/EditRecipe;->grain:D

    iget-wide v14, v1, Lcom/prismraw/camera/EditRecipe;->halation:D

    iget-boolean v2, v1, Lcom/prismraw/camera/EditRecipe;->scanFilm:Z

    invoke-static {v1, v3}, Lcom/prismraw/camera/RawRenderPipeline;->curveParams(Lcom/prismraw/camera/EditRecipe;[D)[D

    move-result-object v18

    const/16 v16, 0x1

    move/from16 v17, v2

    move-wide v1, v4

    move-object v3, v6

    move-object/from16 v4, v19

    move-object v5, v7

    move-object v6, v8

    move v7, v9

    move-wide v8, v10

    move-wide v10, v12

    move-wide v12, v14

    move/from16 v14, v17

    move/from16 v15, p2

    move-object/from16 v17, p3

    invoke-static/range {v1 .. v18}, Lcom/prismraw/camera/NativeRaw;->spectralGraded(JLandroid/content/res/AssetManager;Landroid/graphics/Bitmap;[D[DIDDDZZZLcom/prismraw/camera/NativeRaw$Cancellation;[D)V

    iget-object v0, v0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    const-string v1, "spectral-timing.json"

    new-instance v2, Lorg/json/JSONObject;

    invoke-static {}, Lcom/prismraw/camera/NativeRaw;->spectralTiming()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v2, v3}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v3, "gpu"

    new-instance v4, Lorg/json/JSONObject;

    invoke-static {}, Lcom/prismraw/camera/NativeRaw;->spectralStats()Ljava/lang/String;

    move-result-object v5

    invoke-direct {v4, v5}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    invoke-static {v0, v1, v2}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object v19

    :catch_0
    move-exception v0

    invoke-virtual/range {v19 .. v19}, Landroid/graphics/Bitmap;->recycle()V

    throw v0

    .line 34
    :cond_8
    iget v2, v1, Lcom/prismraw/camera/EditRecipe;->mode:I

    if-ne v2, v8, :cond_a

    iget-object v2, v0, Lcom/prismraw/camera/RawRenderPipeline;->film:Lcom/prismraw/camera/FilmEngine;

    if-nez v2, :cond_9

    iget-object v2, v0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    invoke-static {v2}, Lcom/prismraw/camera/FilmEngine;->get(Landroid/content/Context;)Lcom/prismraw/camera/FilmEngine;

    move-result-object v2

    iput-object v2, v0, Lcom/prismraw/camera/RawRenderPipeline;->film:Lcom/prismraw/camera/FilmEngine;

    :cond_9
    iget-object v2, v0, Lcom/prismraw/camera/RawRenderPipeline;->film:Lcom/prismraw/camera/FilmEngine;

    iget-object v2, v2, Lcom/prismraw/camera/FilmEngine;->lut:[F

    goto :goto_7

    :cond_a
    const/4 v2, 0x0

    :goto_7
    move-object v6, v2

    .line 35
    :try_start_1
    iget-wide v4, v0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static/range {p1 .. p1}, Lcom/prismraw/camera/RawRenderPipeline;->renderParams(Lcom/prismraw/camera/EditRecipe;)[D

    move-result-object v7

    iget v8, v1, Lcom/prismraw/camera/EditRecipe;->mode:I

    invoke-static {}, Lcom/prismraw/camera/DngColor;->toSrgb()[D

    move-result-object v9

    move-wide v0, v4

    move-object/from16 v2, v19

    move-object v4, v7

    move v5, v8

    move-object v7, v9

    move/from16 v8, p2

    invoke-static/range {v0 .. v8}, Lcom/prismraw/camera/NativeRaw;->render(JLandroid/graphics/Bitmap;[D[DI[F[DZ)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    return-object v19

    :catch_1
    move-exception v0

    invoke-virtual/range {v19 .. v19}, Landroid/graphics/Bitmap;->recycle()V

    throw v0
.end method

.method private static renderParams(Lcom/prismraw/camera/EditRecipe;)[D
    .locals 16

    .line 38
    move-object/from16 v0, p0

    iget-wide v1, v0, Lcom/prismraw/camera/EditRecipe;->exposureEv:D

    iget-wide v3, v0, Lcom/prismraw/camera/EditRecipe;->contrast:D

    iget-wide v5, v0, Lcom/prismraw/camera/EditRecipe;->highlights:D

    iget-wide v7, v0, Lcom/prismraw/camera/EditRecipe;->shadows:D

    iget v9, v0, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 v10, 0x2

    if-ne v9, v10, :cond_0

    const-wide/16 v11, 0x0

    goto :goto_0

    :cond_0
    iget-wide v11, v0, Lcom/prismraw/camera/EditRecipe;->saturation:D

    :goto_0
    iget-wide v13, v0, Lcom/prismraw/camera/EditRecipe;->filmStrength:D

    const/4 v9, 0x6

    new-array v15, v9, [D

    const/4 v9, 0x0

    aput-wide v1, v15, v9

    const/4 v1, 0x1

    aput-wide v3, v15, v1

    aput-wide v5, v15, v10

    const/4 v1, 0x3

    aput-wide v7, v15, v1

    const/4 v1, 0x4

    aput-wide v11, v15, v1

    const/4 v1, 0x5

    aput-wide v13, v15, v1

    .line 39
    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/EditRecipe;->curveMask()I

    move-result v1

    if-nez v1, :cond_1

    return-object v15

    .line 40
    :cond_1
    const/16 v1, 0x67

    invoke-static {v15, v1}, Ljava/util/Arrays;->copyOf([DI)[D

    move-result-object v1

    .line 41
    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/EditRecipe;->curveData()[D

    move-result-object v0

    const/16 v2, 0x61

    const/4 v3, 0x6

    invoke-static {v0, v9, v1, v3, v2}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    return-object v1
.end method

.method private snapshot(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;)Lcom/prismraw/camera/EditRecipe;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 22
    invoke-virtual {p1}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, v0}, Lcom/prismraw/camera/EditRecipe;->toJson(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p2

    invoke-virtual {p1}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Lcom/prismraw/camera/EditRecipe;->fromJson(Lorg/json/JSONObject;Ljava/lang/String;)Lcom/prismraw/camera/EditRecipe;

    move-result-object p1

    return-object p1
.end method

.method private writeJpeg(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Ljava/lang/String;DLcom/prismraw/camera/RenderPipeline$Callback;)V
    .locals 25

    .line 70
    move-object/from16 v1, p0

    move-object/from16 v0, p2

    move-object/from16 v2, p6

    const-string v3, "is_pending"

    iget v5, v0, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 v6, 0x3

    const/4 v7, 0x1

    if-ne v5, v6, :cond_0

    const-string v5, "SPEKTRA"

    goto :goto_0

    :cond_0
    iget v5, v0, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 v6, 0x2

    if-ne v5, v6, :cond_1

    const-string v5, "G_MONO"

    goto :goto_0

    :cond_1
    iget v5, v0, Lcom/prismraw/camera/EditRecipe;->mode:I

    if-ne v5, v7, :cond_2

    const-string v5, "FILM01"

    goto :goto_0

    :cond_2
    const-string v5, "COLOR"

    .line 71
    :goto_0
    const-string v6, ".jpg"

    if-eqz p3, :cond_3

    move-object/from16 v5, p3

    goto :goto_1

    :cond_3
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "JCam_"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v9

    invoke-virtual {v8, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, "_"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    .line 72
    :goto_1
    nop

    .line 73
    nop

    .line 74
    nop

    .line 76
    :try_start_0
    invoke-direct/range {p0 .. p1}, Lcom/prismraw/camera/RawRenderPipeline;->load(Landroid/net/Uri;)V

    .line 77
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v11

    .line 78
    if-eqz p3, :cond_4

    iget v14, v0, Lcom/prismraw/camera/EditRecipe;->mode:I

    if-nez v14, :cond_4

    move v14, v7

    goto :goto_2

    :cond_4
    const/4 v14, 0x0

    .line 79
    :goto_2
    nop

    .line 80
    if-eqz v14, :cond_9

    .line 81
    iget-object v15, v1, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v8, "width"

    invoke-virtual {v15, v8}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result v8

    iget-object v9, v1, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v15, "height"

    invoke-virtual {v9, v15}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result v9

    iget-object v15, v1, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v10, "flip"

    invoke-virtual {v15, v10}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result v10

    .line 82
    const/4 v15, 0x5

    if-eq v10, v15, :cond_6

    const/4 v15, 0x6

    if-ne v10, v15, :cond_5

    goto :goto_3

    :cond_5
    const/4 v10, 0x0

    goto :goto_4

    :cond_6
    :goto_3
    move v10, v7

    .line 83
    :goto_4
    if-eqz v10, :cond_7

    move v15, v9

    goto :goto_5

    :cond_7
    move v15, v8

    :goto_5
    if-eqz v10, :cond_8

    goto :goto_6

    :cond_8
    move v8, v9

    :goto_6
    sget-object v9, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;

    invoke-static {v15, v8, v9}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;

    move-result-object v8
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_4
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_4
    .catchall {:try_start_0 .. :try_end_0} :catchall_8

    .line 84
    :try_start_1
    iget-wide v9, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    iget-object v15, v1, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    invoke-static {v15, v0}, Lcom/prismraw/camera/DngColor;->cameraToSrgb(Lorg/json/JSONObject;Lcom/prismraw/camera/EditRecipe;)[D

    move-result-object v19
    move-object/from16 v15, v19
    invoke-static {v0, v15}, Lcom/prismraw/camera/CaptureColor;->fastInput(Lcom/prismraw/camera/EditRecipe;[D)[D
    move-result-object v19

    move-wide/from16 v16, v9

    move-object/from16 v18, v8

    move-wide/from16 v20, p4

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v23

    invoke-static/range {v16 .. v21}, Lcom/prismraw/camera/NativeRaw;->capture(JLandroid/graphics/Bitmap;[DD)F

    move-result v9
    const-string v22, "capture"
    invoke-static/range {v22 .. v24}, Lcom/prismraw/camera/CaptureColor;->logStage(Ljava/lang/String;J)V

    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_3
    .catch Ljava/lang/LinkageError; {:try_start_1 .. :try_end_1} :catch_3
    .catchall {:try_start_1 .. :try_end_1} :catchall_7

    .line 85
    goto :goto_7

    :cond_9
    :try_start_2
    iget-object v8, v1, Lcom/prismraw/camera/RawRenderPipeline;->lifecycle:Lcom/prismraw/camera/NativeRaw$Cancellation;

    invoke-direct {v1, v0, v7, v8}, Lcom/prismraw/camera/RawRenderPipeline;->render(Lcom/prismraw/camera/EditRecipe;ZLcom/prismraw/camera/NativeRaw$Cancellation;)Landroid/graphics/Bitmap;

    move-result-object v8
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_4
    .catch Ljava/lang/LinkageError; {:try_start_2 .. :try_end_2} :catch_4
    .catchall {:try_start_2 .. :try_end_2} :catchall_8

    const/4 v9, 0x0

    .line 86
    :goto_7
    :try_start_3
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v23

    invoke-static {v0, v8, v9}, Lcom/prismraw/camera/CaptureColor;->finish(Lcom/prismraw/camera/EditRecipe;Landroid/graphics/Bitmap;F)V
    const-string v22, "finish"
    invoke-static/range {v22 .. v24}, Lcom/prismraw/camera/CaptureColor;->logStage(Ljava/lang/String;J)V

    const-string v10, "jcam-export-"

    iget-object v15, v1, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    invoke-virtual {v15}, Landroid/content/Context;->getCacheDir()Ljava/io/File;

    move-result-object v15

    invoke-static {v10, v6, v15}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v6
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_3
    .catch Ljava/lang/LinkageError; {:try_start_3 .. :try_end_3} :catch_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_7

    .line 87
    :try_start_4
    new-instance v10, Ljava/io/BufferedOutputStream;

    new-instance v15, Ljava/io/FileOutputStream;

    invoke-direct {v15, v6}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    const/high16 v13, 0x40000

    invoke-direct {v10, v15, v13}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;I)V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_2
    .catch Ljava/lang/LinkageError; {:try_start_4 .. :try_end_4} :catch_2
    .catchall {:try_start_4 .. :try_end_4} :catchall_9

    .line 88
    :try_start_5
    sget-object v15, Landroid/graphics/Bitmap$CompressFormat;->JPEG:Landroid/graphics/Bitmap$CompressFormat;

    const/16 v13, 0x5f

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v23

    invoke-virtual {v8, v15, v13, v10}, Landroid/graphics/Bitmap;->compress(Landroid/graphics/Bitmap$CompressFormat;ILjava/io/OutputStream;)Z

    move-result v13
    const-string v22, "compress"
    invoke-static/range {v22 .. v24}, Lcom/prismraw/camera/CaptureColor;->logStage(Ljava/lang/String;J)V

    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_5

    if-eqz v13, :cond_15

    .line 89
    :try_start_6
    invoke-virtual {v10}, Ljava/io/OutputStream;->close()V

    .line 90
    const/16 v16, 0x0
    if-eqz p3, :recycle_export
    invoke-static {v8}, Lcom/prismraw/camera/GalleryThumbnails;->snapshot(Landroid/graphics/Bitmap;)Landroid/graphics/Bitmap;
    move-result-object v16
    :recycle_export
    invoke-virtual {v8}, Landroid/graphics/Bitmap;->recycle()V
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_2
    .catch Ljava/lang/LinkageError; {:try_start_6 .. :try_end_6} :catch_2
    .catchall {:try_start_6 .. :try_end_6} :catchall_9

    .line 91
    nop

    .line 92
    :try_start_7
    iget-object v10, v1, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    move-object/from16 v8, p1

    invoke-static {v6, v10, v8}, Lcom/prismraw/camera/DngGuard;->rawExif(Ljava/io/File;Landroid/content/Context;Landroid/net/Uri;)[B
    move-result-object v4

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v23

    new-instance v8, Landroid/content/ContentValues;

    invoke-direct {v8}, Landroid/content/ContentValues;-><init>()V

    .line 93
    const-string v10, "_display_name"

    invoke-virtual {v8, v10, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 94
    const-string v10, "mime_type"

    const-string v13, "image/jpeg"

    invoke-virtual {v8, v10, v13}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 95
    const-string v10, "relative_path"

    const-string v13, "Pictures/JCam"

    invoke-virtual {v8, v10, v13}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 96
    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v10

    invoke-virtual {v8, v3, v10}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 97
    iget-object v10, v1, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    invoke-virtual {v10}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v10

    .line 98
    sget-object v13, Landroid/provider/MediaStore$Images$Media;->EXTERNAL_CONTENT_URI:Landroid/net/Uri;

    invoke-virtual {v10, v13, v8}, Landroid/content/ContentResolver;->insert(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;

    move-result-object v8
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_7 .. :try_end_7} :catch_1
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 99
    if-eqz v8, :cond_14

    .line 100
    :try_start_8
    iget-object v13, v1, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    const-string v15, "srgb.icc"

    invoke-static {v13, v15}, Lcom/prismraw/camera/FilmEngine;->asset(Landroid/content/Context;Ljava/lang/String;)[B

    move-result-object v13

    .line 101
    array-length v15, v13

    const v7, 0xfde8

    if-gt v15, v7, :cond_13

    .line 102
    new-instance v7, Ljava/io/BufferedInputStream;

    new-instance v15, Ljava/io/FileInputStream;

    invoke-direct {v15, v6}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v7, v15}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_8 .. :try_end_8} :catch_0
    .catchall {:try_start_8 .. :try_end_8} :catchall_4

    .line 103
    :try_start_9
    const-string v15, "w"

    invoke-virtual {v10, v8, v15}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;

    move-result-object v15
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    .line 104
    if-eqz v15, :cond_11

    .line 105
    :try_start_a
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v20

    invoke-static {v7, v15, v13, v4}, Lcom/prismraw/camera/JpegProfile;->publish(Ljava/io/InputStream;Ljava/io/OutputStream;[B[B)V
    const-string v19, "replace"
    invoke-static/range {v19 .. v21}, Lcom/prismraw/camera/CaptureColor;->logStage(Ljava/lang/String;J)V

    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_0

    .line 106
    if-eqz v15, :cond_a

    :try_start_b
    invoke-virtual {v15}, Ljava/io/OutputStream;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_2

    :cond_a
    :try_start_c
    invoke-virtual {v7}, Ljava/io/InputStream;->close()V

    .line 107
    new-instance v7, Landroid/content/ContentValues;

    invoke-direct {v7}, Landroid/content/ContentValues;-><init>()V

    .line 108
    const/4 v13, 0x0

    invoke-static {v13}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v13

    invoke-virtual {v7, v3, v13}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 109
    const/4 v3, 0x0

    invoke-virtual {v10, v8, v7, v3, v3}, Landroid/content/ContentResolver;->update(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I

    move-result v7

    const/4 v3, 0x1

    if-ne v7, v3, :cond_10

    const-string v22, "iccPublish"
    invoke-static/range {v22 .. v24}, Lcom/prismraw/camera/CaptureColor;->logStage(Ljava/lang/String;J)V


    move-object/from16 v7, v16
    invoke-static {v8, v7}, Lcom/prismraw/camera/GalleryThumbnails;->remember(Landroid/net/Uri;Landroid/graphics/Bitmap;)V

    .line 110
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "source"

    invoke-virtual/range {p1 .. p1}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v3, v7, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "output"

    invoke-virtual {v8}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v3, v7, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "mode"

    iget v10, v0, Lcom/prismraw/camera/EditRecipe;->mode:I

    invoke-virtual {v3, v7, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "recipe"

    .line 111
    invoke-virtual/range {p1 .. p1}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v0, v10}, Lcom/prismraw/camera/EditRecipe;->toJson(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-virtual {v3, v7, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v3, "elapsedMs"

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v18

    sub-long v10, v18, v11

    long-to-double v10, v10

    const-wide v12, 0x412e848000000000L    # 1000000.0

    div-double/2addr v10, v12

    invoke-virtual {v0, v3, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v3, "embeddedIcc"

    .line 112
    const/4 v7, 0x1

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v3, "sourceUnmodified"

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    .line 113
    if-eqz v14, :cond_b

    const-string v3, "renderer"

    const-string v7, "s5m2x"

    invoke-virtual {v0, v3, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "renderEv"

    float-to-double v10, v9

    invoke-virtual {v3, v7, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "autoMeter"

    invoke-static/range {p4 .. p5}, Ljava/lang/Double;->isFinite(D)Z

    move-result v10

    invoke-virtual {v3, v7, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 114
    :cond_b
    iget-object v3, v1, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    const-string v7, "last-render.json"

    invoke-static {v3, v7, v0}, Lcom/prismraw/camera/RawStore;->audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V

    .line 115
    if-eqz p3, :cond_d

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "JPEG_SAVED "

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, " source="

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    move-object/from16 v3, p1

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, " output="

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    .line 116
    if-eqz v14, :cond_c

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, " renderer=s5m2x ev="

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v9}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    goto :goto_8

    :cond_c
    const-string v3, ""

    :goto_8
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 115
    const-string v4, "JCamCapture"
    invoke-static {v4, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 117
    :cond_d
    nop

    .line 118
    iget-object v0, v1, Lcom/prismraw/camera/RawRenderPipeline;->main:Landroid/os/Handler;

    new-instance v3, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda8;

    invoke-direct {v3, v1, v2, v8}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda8;-><init>(Lcom/prismraw/camera/RawRenderPipeline;Lcom/prismraw/camera/RenderPipeline$Callback;Landroid/net/Uri;)V

    invoke-virtual {v0, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_c .. :try_end_c} :catch_0
    .catchall {:try_start_c .. :try_end_c} :catchall_4

    .line 124
    iget-wide v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    const-wide/16 v4, 0x0

    cmp-long v0, v2, v4

    if-eqz v0, :cond_f

    .line 125
    if-eqz p3, :cond_e

    iget-wide v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v2, v3}, Lcom/prismraw/camera/NativeRaw;->close(J)V

    iput-wide v4, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    const/4 v2, 0x0

    iput-object v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->loaded:Landroid/net/Uri;

    goto :goto_9

    .line 126
    :cond_e
    iget-wide v0, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v0, v1}, Lcom/prismraw/camera/NativeRaw;->dropFull(J)V

    .line 128
    :cond_f
    :goto_9
    nop

    .line 129
    if-eqz v6, :cond_1b

    goto/16 :goto_14

    .line 109
    :cond_10
    :try_start_d
    new-instance v0, Ljava/io/IOException;

    const-string v3, "JPEG \u53d1\u5e03\u5931\u8d25"

    invoke-direct {v0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_d .. :try_end_d} :catch_0
    .catchall {:try_start_d .. :try_end_d} :catchall_4

    .line 102
    :catchall_0
    move-exception v0

    move-object v3, v0

    goto :goto_a

    .line 104
    :cond_11
    :try_start_e
    new-instance v0, Ljava/io/IOException;

    const-string v3, "JPEG \u8f93\u51fa\u4e0d\u53ef\u7528"

    invoke-direct {v0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_0

    .line 102
    :goto_a
    if-eqz v15, :cond_12

    :try_start_f
    invoke-virtual {v15}, Ljava/io/OutputStream;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_1

    goto :goto_b

    :catchall_1
    move-exception v0

    move-object v9, v0

    :try_start_10
    invoke-virtual {v3, v9}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_12
    :goto_b
    throw v3
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_2

    :catchall_2
    move-exception v0

    move-object v3, v0

    :try_start_11
    invoke-virtual {v7}, Ljava/io/InputStream;->close()V
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_3

    goto :goto_c

    :catchall_3
    move-exception v0

    move-object v7, v0

    :try_start_12
    invoke-virtual {v3, v7}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_c
    throw v3

    .line 101
    :cond_13
    new-instance v0, Ljava/io/IOException;

    const-string v3, "ICC \u5c3a\u5bf8\u65e0\u6548"

    invoke-direct {v0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 119
    :catch_0
    move-exception v0

    move-object v10, v8

    const/4 v8, 0x0

    goto :goto_11

    .line 99
    :cond_14
    new-instance v0, Ljava/io/IOException;

    const-string v3, "\u65e0\u6cd5\u5efa\u7acb JPEG"

    invoke-direct {v0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_12
    .catch Ljava/lang/Exception; {:try_start_12 .. :try_end_12} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_12 .. :try_end_12} :catch_0
    .catchall {:try_start_12 .. :try_end_12} :catchall_4

    .line 124
    :catchall_4
    move-exception v0

    goto :goto_e

    .line 119
    :catch_1
    move-exception v0

    goto :goto_f

    .line 88
    :cond_15
    :try_start_13
    new-instance v0, Ljava/io/IOException;

    const-string v3, "JPEG \u7f16\u7801\u5931\u8d25"

    invoke-direct {v0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_5

    .line 87
    :catchall_5
    move-exception v0

    move-object v3, v0

    :try_start_14
    invoke-virtual {v10}, Ljava/io/OutputStream;->close()V
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_6

    goto :goto_d

    :catchall_6
    move-exception v0

    move-object v7, v0

    :try_start_15
    invoke-virtual {v3, v7}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_d
    throw v3
    :try_end_15
    .catch Ljava/lang/Exception; {:try_start_15 .. :try_end_15} :catch_2
    .catch Ljava/lang/LinkageError; {:try_start_15 .. :try_end_15} :catch_2
    .catchall {:try_start_15 .. :try_end_15} :catchall_9

    .line 119
    :catch_2
    move-exception v0

    goto :goto_10

    .line 124
    :catchall_7
    move-exception v0

    const/4 v6, 0x0

    goto :goto_15

    .line 119
    :catch_3
    move-exception v0

    const/4 v6, 0x0

    goto :goto_10

    .line 124
    :catchall_8
    move-exception v0

    const/4 v6, 0x0

    :goto_e
    const/4 v8, 0x0

    goto :goto_15

    .line 119
    :catch_4
    move-exception v0

    const/4 v6, 0x0

    :goto_f
    const/4 v8, 0x0

    :goto_10
    const/4 v10, 0x0

    .line 120
    :goto_11
    if-eqz v10, :cond_16

    :try_start_16
    iget-object v3, v1, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    invoke-virtual {v3}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v3

    const/4 v7, 0x0

    invoke-virtual {v3, v10, v7, v7}, Landroid/content/ContentResolver;->delete(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I

    goto :goto_12

    .line 124
    :catchall_9
    move-exception v0

    goto :goto_15

    .line 121
    :cond_16
    :goto_12
    if-eqz p3, :cond_17

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "JPEG_FAILED "

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "JCamCapture"
    invoke-static {v4, v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 122
    :cond_17
    iget-object v3, v1, Lcom/prismraw/camera/RawRenderPipeline;->main:Landroid/os/Handler;

    new-instance v4, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda9;

    invoke-direct {v4, v1, v2, v0}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda9;-><init>(Lcom/prismraw/camera/RawRenderPipeline;Lcom/prismraw/camera/RenderPipeline$Callback;Ljava/lang/Throwable;)V

    invoke-virtual {v3, v4}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_9

    .line 124
    iget-wide v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    const-wide/16 v4, 0x0

    cmp-long v0, v2, v4

    if-eqz v0, :cond_19

    .line 125
    if-eqz p3, :cond_18

    iget-wide v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v2, v3}, Lcom/prismraw/camera/NativeRaw;->close(J)V

    iput-wide v4, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    const/4 v2, 0x0

    iput-object v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->loaded:Landroid/net/Uri;

    goto :goto_13

    .line 126
    :cond_18
    iget-wide v0, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v0, v1}, Lcom/prismraw/camera/NativeRaw;->dropFull(J)V

    .line 128
    :cond_19
    :goto_13
    if-eqz v8, :cond_1a

    invoke-virtual {v8}, Landroid/graphics/Bitmap;->recycle()V

    .line 129
    :cond_1a
    if-eqz v6, :cond_1b

    :goto_14
    invoke-virtual {v6}, Ljava/io/File;->delete()Z

    .line 131
    :cond_1b
    return-void

    .line 124
    :goto_15
    iget-wide v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    const-wide/16 v4, 0x0

    cmp-long v2, v2, v4

    if-eqz v2, :cond_1d

    .line 125
    if-eqz p3, :cond_1c

    iget-wide v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v2, v3}, Lcom/prismraw/camera/NativeRaw;->close(J)V

    iput-wide v4, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    const/4 v2, 0x0

    iput-object v2, v1, Lcom/prismraw/camera/RawRenderPipeline;->loaded:Landroid/net/Uri;

    goto :goto_16

    .line 126
    :cond_1c
    iget-wide v1, v1, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v1, v2}, Lcom/prismraw/camera/NativeRaw;->dropFull(J)V

    .line 128
    :cond_1d
    :goto_16
    if-eqz v8, :cond_1e

    invoke-virtual {v8}, Landroid/graphics/Bitmap;->recycle()V

    .line 129
    :cond_1e
    if-eqz v6, :cond_1f

    invoke-virtual {v6}, Ljava/io/File;->delete()Z

    .line 130
    :cond_1f
    throw v0
.end method


# virtual methods
.method cancelPreview()V
    .locals 2

    .line 50
    iget v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->generation:I

    const/4 v1, 0x1

    add-int/2addr v0, v1

    iput v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->generation:I

    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->previewCancellation:Lcom/prismraw/camera/NativeRaw$Cancellation;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->previewCancellation:Lcom/prismraw/camera/NativeRaw$Cancellation;

    iput-boolean v1, v0, Lcom/prismraw/camera/NativeRaw$Cancellation;->cancelled:Z

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->pending:Ljava/lang/Runnable;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->worker:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/RawRenderPipeline;->pending:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    :cond_1
    return-void
.end method

.method public close()V
    .locals 2

    .line 132
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    iget-object v1, p0, Lcom/prismraw/camera/RawRenderPipeline;->lifecycle:Lcom/prismraw/camera/NativeRaw$Cancellation;

    iput-boolean v0, v1, Lcom/prismraw/camera/NativeRaw$Cancellation;->cancelled:Z

    invoke-virtual {p0}, Lcom/prismraw/camera/RawRenderPipeline;->cancelPreview()V

    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda1;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda1;-><init>(Lcom/prismraw/camera/RawRenderPipeline;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public exportJpeg(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Lcom/prismraw/camera/RenderPipeline$Callback;)V
    .locals 2

    .line 63
    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->lifecycle:Lcom/prismraw/camera/NativeRaw$Cancellation;

    const/4 v1, -0x1

    iput v1, v0, Lcom/prismraw/camera/NativeRaw$Cancellation;->percent:I

    .line 64
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-eqz v0, :cond_0

    return-void

    .line 66
    :cond_0
    :try_start_0
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/RawRenderPipeline;->snapshot(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;)Lcom/prismraw/camera/EditRecipe;

    move-result-object p2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 67
    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0, p1, p2, p3}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda0;-><init>(Lcom/prismraw/camera/RawRenderPipeline;Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Lcom/prismraw/camera/RenderPipeline$Callback;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 68
    return-void

    .line 66
    :catch_0
    move-exception p1

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p3, p1}, Lcom/prismraw/camera/RenderPipeline$Callback;->unavailable(Ljava/lang/String;)V

    return-void
.end method

.method exportProgress()I
    .locals 1

    .line 17
    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->lifecycle:Lcom/prismraw/camera/NativeRaw$Cancellation;

    iget v0, v0, Lcom/prismraw/camera/NativeRaw$Cancellation;->percent:I

    return v0
.end method

.method public isAvailable()Z
    .locals 1

    .line 18
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    xor-int/lit8 v0, v0, 0x1

    return v0
.end method

.method synthetic lambda$close$10$com-prismraw-camera-RawRenderPipeline()V
    .locals 4

    .line 132
    iget-wide v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-eqz v0, :cond_0

    iget-wide v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v0, v1}, Lcom/prismraw/camera/NativeRaw;->close(J)V

    iput-wide v2, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->thread:Landroid/os/HandlerThread;

    invoke-virtual {v0}, Landroid/os/HandlerThread;->quitSafely()Z

    return-void
.end method

.method synthetic lambda$exportJpeg$7$com-prismraw-camera-RawRenderPipeline(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Lcom/prismraw/camera/RenderPipeline$Callback;)V
    .locals 7

    .line 67
    const/4 v3, 0x0

    const-wide/high16 v4, 0x7ff8000000000000L    # Double.NaN

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v6, p3

    invoke-direct/range {v0 .. v6}, Lcom/prismraw/camera/RawRenderPipeline;->writeJpeg(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Ljava/lang/String;DLcom/prismraw/camera/RenderPipeline$Callback;)V

    return-void
.end method

.method synthetic lambda$prepareGpu$0$com-prismraw-camera-RawRenderPipeline(Landroid/graphics/Bitmap;Lcom/prismraw/camera/RawRenderPipeline$Prepared;)V
    .locals 2

    .line 20
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-eqz v0, :cond_0

    invoke-virtual {p1}, Landroid/graphics/Bitmap;->recycle()V

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    iget-object v1, p0, Lcom/prismraw/camera/RawRenderPipeline;->film:Lcom/prismraw/camera/FilmEngine;

    invoke-interface {p2, p1, v0, v1}, Lcom/prismraw/camera/RawRenderPipeline$Prepared;->ready(Landroid/graphics/Bitmap;Lorg/json/JSONObject;Lcom/prismraw/camera/FilmEngine;)V

    :goto_0
    return-void
.end method

.method synthetic lambda$prepareGpu$1$com-prismraw-camera-RawRenderPipeline(Lcom/prismraw/camera/RawRenderPipeline$Prepared;Ljava/lang/Throwable;)V
    .locals 1

    .line 20
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-nez v0, :cond_0

    invoke-virtual {p2}, Ljava/lang/Throwable;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-interface {p1, p2}, Lcom/prismraw/camera/RawRenderPipeline$Prepared;->failed(Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method synthetic lambda$prepareGpu$2$com-prismraw-camera-RawRenderPipeline(Landroid/net/Uri;ILcom/prismraw/camera/RawRenderPipeline$Prepared;)V
    .locals 4

    .line 20
    :try_start_0
    invoke-direct {p0, p1}, Lcom/prismraw/camera/RawRenderPipeline;->load(Landroid/net/Uri;)V

    iget-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->lifecycle:Lcom/prismraw/camera/NativeRaw$Cancellation;

    const/4 v0, 0x0

    invoke-direct {p0, p2, v0, p1}, Lcom/prismraw/camera/RawRenderPipeline;->prepare(IZLcom/prismraw/camera/NativeRaw$Cancellation;)V

    iget-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v1, "width"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result p1

    iget-object v1, p0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v2, "height"

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result v1

    invoke-static {p1, v1, p2}, Lcom/prismraw/camera/RawDecoder;->step(III)I

    move-result p2

    add-int/2addr p1, p2

    const/4 v2, 0x1

    sub-int/2addr p1, v2

    div-int/2addr p1, p2

    add-int/2addr v1, p2

    sub-int/2addr v1, v2

    div-int/2addr v1, p2

    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->metadata:Lorg/json/JSONObject;

    const-string v3, "flip"

    invoke-virtual {p2, v3}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result p2

    const/4 v3, 0x5

    if-eq p2, v3, :cond_0

    const/4 v3, 0x6

    if-ne p2, v3, :cond_1

    :cond_0
    move v0, v2

    :cond_1
    if-eqz v0, :cond_2

    move p2, v1

    goto :goto_0

    :cond_2
    move p2, p1

    :goto_0
    if-eqz v0, :cond_3

    goto :goto_1

    :cond_3
    move p1, v1

    :goto_1
    sget-object v0, Landroid/graphics/Bitmap$Config;->RGBA_F16:Landroid/graphics/Bitmap$Config;

    invoke-static {p2, p1, v0}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;

    move-result-object p1

    iget-wide v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->raw:J

    invoke-static {v0, v1, p1}, Lcom/prismraw/camera/NativeRaw;->linearPreview(JLandroid/graphics/Bitmap;)V

    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->film:Lcom/prismraw/camera/FilmEngine;

    if-nez p2, :cond_4

    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->context:Landroid/content/Context;

    invoke-static {p2}, Lcom/prismraw/camera/FilmEngine;->get(Landroid/content/Context;)Lcom/prismraw/camera/FilmEngine;

    move-result-object p2

    iput-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->film:Lcom/prismraw/camera/FilmEngine;

    :cond_4
    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->main:Landroid/os/Handler;

    new-instance v0, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda2;

    invoke-direct {v0, p0, p1, p3}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda2;-><init>(Lcom/prismraw/camera/RawRenderPipeline;Landroid/graphics/Bitmap;Lcom/prismraw/camera/RawRenderPipeline$Prepared;)V

    invoke-virtual {p2, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_2

    :catch_0
    move-exception p1

    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->main:Landroid/os/Handler;

    new-instance v0, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda3;

    invoke-direct {v0, p0, p3, p1}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda3;-><init>(Lcom/prismraw/camera/RawRenderPipeline;Lcom/prismraw/camera/RawRenderPipeline$Prepared;Ljava/lang/Throwable;)V

    invoke-virtual {p2, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    :goto_2
    return-void
.end method

.method synthetic lambda$preview$3$com-prismraw-camera-RawRenderPipeline(ILandroid/graphics/Bitmap;Lcom/prismraw/camera/RenderPipeline$PreviewCallback;Ljava/lang/String;D)V
    .locals 1

    .line 53
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-nez v0, :cond_1

    iget v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->generation:I

    if-eq p1, v0, :cond_0

    goto :goto_0

    :cond_0
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p4, " \u00b7 "

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-static {p5, p6}, Ljava/lang/Math;->round(D)J

    move-result-wide p4

    invoke-virtual {p1, p4, p5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p4, " ms"

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p3, p2, p1}, Lcom/prismraw/camera/RenderPipeline$PreviewCallback;->complete(Landroid/graphics/Bitmap;Ljava/lang/String;)V

    goto :goto_1

    :cond_1
    :goto_0
    invoke-virtual {p2}, Landroid/graphics/Bitmap;->recycle()V

    :goto_1
    return-void
.end method

.method synthetic lambda$preview$4$com-prismraw-camera-RawRenderPipeline(ILcom/prismraw/camera/RenderPipeline$PreviewCallback;Ljava/lang/Throwable;)V
    .locals 1

    .line 54
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-nez v0, :cond_0

    iget v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->generation:I

    if-ne p1, v0, :cond_0

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "\u663e\u5f71\u5931\u8d25\uff1a"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p3}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p2, p1}, Lcom/prismraw/camera/RenderPipeline$PreviewCallback;->unavailable(Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method synthetic lambda$preview$5$com-prismraw-camera-RawRenderPipeline(ILandroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Lcom/prismraw/camera/NativeRaw$Cancellation;Lcom/prismraw/camera/RenderPipeline$PreviewCallback;)V
    .locals 10

    .line 52
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-nez v0, :cond_6

    iget v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->generation:I

    if-eq p1, v0, :cond_0

    goto/16 :goto_5

    :cond_0
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v0

    :try_start_0
    invoke-direct {p0, p2}, Lcom/prismraw/camera/RawRenderPipeline;->load(Landroid/net/Uri;)V

    iget-boolean p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-nez p2, :cond_5

    iget p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->generation:I

    if-eq p1, p2, :cond_1

    goto :goto_3

    :cond_1
    const/4 p2, 0x0

    invoke-direct {p0, p3, p2, p4}, Lcom/prismraw/camera/RawRenderPipeline;->render(Lcom/prismraw/camera/EditRecipe;ZLcom/prismraw/camera/NativeRaw$Cancellation;)Landroid/graphics/Bitmap;

    move-result-object v5

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide v2

    sub-long/2addr v2, v0

    long-to-double v0, v2

    const-wide v2, 0x412e848000000000L    # 1000000.0

    div-double v8, v0, v2

    iget p2, p3, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 p4, 0x3

    if-ne p2, p4, :cond_2

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p4, "Spektrafilm \u00b7 "

    invoke-virtual {p2, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    sget-object p4, Lcom/prismraw/camera/FilmStocks;->NAMES:[Ljava/lang/String;

    iget p3, p3, Lcom/prismraw/camera/EditRecipe;->filmStock:I

    aget-object p3, p4, p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    :goto_0
    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    goto :goto_1

    :cond_2
    iget p2, p3, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 p4, 0x2

    if-ne p2, p4, :cond_3

    const-string p2, "RAW G \u00b7 \u7eff\u8272\u91c7\u6837\u63d2\u503c"

    :goto_1
    move-object v7, p2

    goto :goto_2

    :cond_3
    iget p2, p3, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 p3, 0x1

    if-ne p2, p3, :cond_4

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "\u80f6\u7247\u7814\u7a76 01 \u00b7 "

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-object p3, p0, Lcom/prismraw/camera/RawRenderPipeline;->film:Lcom/prismraw/camera/FilmEngine;

    iget-object p3, p3, Lcom/prismraw/camera/FilmEngine;->backend:Ljava/lang/String;

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    goto :goto_0

    :cond_4
    const-string p2, "\u539f\u8272 \u00b7 ProPhoto \u5de5\u4f5c\u57df"

    goto :goto_1

    .line 53
    :goto_2
    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->main:Landroid/os/Handler;

    new-instance p3, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda6;

    move-object v2, p3

    move-object v3, p0

    move v4, p1

    move-object v6, p5

    invoke-direct/range {v2 .. v9}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda6;-><init>(Lcom/prismraw/camera/RawRenderPipeline;ILandroid/graphics/Bitmap;Lcom/prismraw/camera/RenderPipeline$PreviewCallback;Ljava/lang/String;D)V

    invoke-virtual {p2, p3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    .line 54
    goto :goto_4

    .line 52
    :cond_5
    :goto_3
    return-void

    .line 54
    :catch_0
    move-exception p2

    iget-object p3, p0, Lcom/prismraw/camera/RawRenderPipeline;->main:Landroid/os/Handler;

    new-instance p4, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda7;

    invoke-direct {p4, p0, p1, p5, p2}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda7;-><init>(Lcom/prismraw/camera/RawRenderPipeline;ILcom/prismraw/camera/RenderPipeline$PreviewCallback;Ljava/lang/Throwable;)V

    invoke-virtual {p3, p4}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    :goto_4
    return-void

    .line 52
    :cond_6
    :goto_5
    return-void
.end method

.method synthetic lambda$writeJpeg$8$com-prismraw-camera-RawRenderPipeline(Lcom/prismraw/camera/RenderPipeline$Callback;Landroid/net/Uri;)V
    .locals 1

    .line 118
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-nez v0, :cond_0

    invoke-interface {p1, p2}, Lcom/prismraw/camera/RenderPipeline$Callback;->complete(Landroid/net/Uri;)V

    :cond_0
    return-void
.end method

.method synthetic lambda$writeJpeg$9$com-prismraw-camera-RawRenderPipeline(Lcom/prismraw/camera/RenderPipeline$Callback;Ljava/lang/Throwable;)V
    .locals 2

    .line 122
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-nez v0, :cond_0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u5bfc\u51fa\u5931\u8d25\uff1a"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p2}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-interface {p1, p2}, Lcom/prismraw/camera/RenderPipeline$Callback;->unavailable(Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method prepareGpu(Landroid/net/Uri;ILcom/prismraw/camera/RawRenderPipeline$Prepared;)V
    .locals 2

    .line 20
    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->worker:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda4;

    invoke-direct {v1, p0, p1, p2, p3}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda4;-><init>(Lcom/prismraw/camera/RawRenderPipeline;Landroid/net/Uri;ILcom/prismraw/camera/RawRenderPipeline$Prepared;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public preview(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Lcom/prismraw/camera/RenderPipeline$PreviewCallback;)V
    .locals 8

    .line 51
    iget-boolean v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->closed:Z

    if-eqz v0, :cond_0

    return-void

    :cond_0
    invoke-virtual {p0}, Lcom/prismraw/camera/RawRenderPipeline;->cancelPreview()V

    iget v3, p0, Lcom/prismraw/camera/RawRenderPipeline;->generation:I

    new-instance v6, Lcom/prismraw/camera/NativeRaw$Cancellation;

    invoke-direct {v6}, Lcom/prismraw/camera/NativeRaw$Cancellation;-><init>()V

    iput-object v6, p0, Lcom/prismraw/camera/RawRenderPipeline;->previewCancellation:Lcom/prismraw/camera/NativeRaw$Cancellation;

    :try_start_0
    invoke-direct {p0, p1, p2}, Lcom/prismraw/camera/RawRenderPipeline;->snapshot(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;)Lcom/prismraw/camera/EditRecipe;

    move-result-object v5
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->pending:Ljava/lang/Runnable;

    if-eqz p2, :cond_1

    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->worker:Landroid/os/Handler;

    iget-object v0, p0, Lcom/prismraw/camera/RawRenderPipeline;->pending:Ljava/lang/Runnable;

    invoke-virtual {p2, v0}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 52
    :cond_1
    new-instance p2, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda5;

    move-object v1, p2

    move-object v2, p0

    move-object v4, p1

    move-object v7, p3

    invoke-direct/range {v1 .. v7}, Lcom/prismraw/camera/RawRenderPipeline$$ExternalSyntheticLambda5;-><init>(Lcom/prismraw/camera/RawRenderPipeline;ILandroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Lcom/prismraw/camera/NativeRaw$Cancellation;Lcom/prismraw/camera/RenderPipeline$PreviewCallback;)V

    iput-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->pending:Ljava/lang/Runnable;

    .line 54
    iget-object p1, p0, Lcom/prismraw/camera/RawRenderPipeline;->worker:Landroid/os/Handler;

    iget-object p2, p0, Lcom/prismraw/camera/RawRenderPipeline;->pending:Ljava/lang/Runnable;

    const-wide/16 v0, 0x3c

    invoke-virtual {p1, p2, v0, v1}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 55
    return-void

    .line 51
    :catch_0
    move-exception p1

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p3, p1}, Lcom/prismraw/camera/RenderPipeline$PreviewCallback;->unavailable(Ljava/lang/String;)V

    return-void
.end method

.method public renderPreview(Landroid/net/Uri;Lcom/prismraw/camera/EditRecipe;Lcom/prismraw/camera/RenderPipeline$Callback;)V
    .locals 0

    .line 56
    const-string p1, "\u8bf7\u4f7f\u7528\u5185\u5b58\u9884\u89c8\u63a5\u53e3"

    invoke-interface {p3, p1}, Lcom/prismraw/camera/RenderPipeline$Callback;->unavailable(Ljava/lang/String;)V

    return-void
.end method
