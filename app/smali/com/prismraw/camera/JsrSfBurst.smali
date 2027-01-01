.class final Lcom/prismraw/camera/JsrSfBurst;
.super Ljava/lang/Object;
.source "JsrSfBurst.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/prismraw/camera/JsrSfBurst$Frame;
    }
.end annotation


# static fields
.field static final FRAME_COUNT:I = 0xa

.field private static final MAX_RAW_BYTES:J = 0x14000000L

.field static final N7_FRAME_COUNT:I = 0x14

.field static final SUPER_NIGHT_FRAME_COUNT:I = 0x64


# instance fields
.field hdrBase:I

.field final artifact:Z

.field final characteristics:Landroid/hardware/camera2/CameraCharacteristics;

.field private final discardThrough:J

.field firstStartedAt:J

.field final frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

.field private final images:Landroid/util/LongSparseArray;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroid/util/LongSparseArray<",
            "Lcom/prismraw/camera/JsrSfBurst$Frame;",
            ">;"
        }
    .end annotation
.end field

.field final n7:Z

.field n7AutoEv:Ljava/lang/Double;

.field n7PreviewExposureScale:F

.field n7UntrimmedExposure:Lcom/prismraw/camera/AutoExposure;

.field nanoArchive:Lcom/prismraw/camera/NanoArchive;

.field volatile night602:Z

.field final orientation:I

.field received:I

.field final results:[Landroid/hardware/camera2/CaptureResult;

.field final shutterAt:J

.field private final spool:Ljava/io/File;

.field submittedAt:J

.field final tca:Z

.field final timestamps:[J


# direct methods
.method constructor <init>(Landroid/hardware/camera2/CameraCharacteristics;IJJZZILjava/io/File;)V
    .locals 1

    .line 105
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 101
    const/high16 v0, 0x3f800000    # 1.0f

    iput v0, p0, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    .line 106
    const/16 v0, 0xa

    if-eq p9, v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    iput-boolean v0, p0, Lcom/prismraw/camera/JsrSfBurst;->n7:Z

    .line 107
    iput-object p10, p0, Lcom/prismraw/camera/JsrSfBurst;->spool:Ljava/io/File;

    .line 108
    new-array p10, p9, [J

    iput-object p10, p0, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    .line 109
    new-array p10, p9, [Lcom/prismraw/camera/JsrSfBurst$Frame;

    iput-object p10, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    .line 110
    new-array p10, p9, [Landroid/hardware/camera2/CaptureResult;

    iput-object p10, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    .line 111
    new-instance p10, Landroid/util/LongSparseArray;

    invoke-direct {p10, p9}, Landroid/util/LongSparseArray;-><init>(I)V

    iput-object p10, p0, Lcom/prismraw/camera/JsrSfBurst;->images:Landroid/util/LongSparseArray;

    .line 112
    iput-boolean p7, p0, Lcom/prismraw/camera/JsrSfBurst;->tca:Z

    .line 113
    iput-boolean p8, p0, Lcom/prismraw/camera/JsrSfBurst;->artifact:Z

    .line 114
    iput-object p1, p0, Lcom/prismraw/camera/JsrSfBurst;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    .line 115
    iput p2, p0, Lcom/prismraw/camera/JsrSfBurst;->orientation:I

    .line 116
    iput-wide p3, p0, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    .line 117
    iput-wide p5, p0, Lcom/prismraw/camera/JsrSfBurst;->discardThrough:J

    .line 118
    return-void
.end method

.method private constructor <init>(Lcom/prismraw/camera/JsrSfBurst;[I)V
    .locals 4

    .line 120
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 101
    const/high16 v0, 0x3f800000    # 1.0f

    iput v0, p0, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    .line 121
    iget-object v0, p1, Lcom/prismraw/camera/JsrSfBurst;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    iput-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    .line 122
    iget v0, p1, Lcom/prismraw/camera/JsrSfBurst;->orientation:I

    iput v0, p0, Lcom/prismraw/camera/JsrSfBurst;->orientation:I

    .line 123
    iget-wide v0, p1, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    iput-wide v0, p0, Lcom/prismraw/camera/JsrSfBurst;->shutterAt:J

    .line 124
    iget-wide v0, p1, Lcom/prismraw/camera/JsrSfBurst;->discardThrough:J

    iput-wide v0, p0, Lcom/prismraw/camera/JsrSfBurst;->discardThrough:J

    .line 125
    iget-boolean v0, p1, Lcom/prismraw/camera/JsrSfBurst;->tca:Z

    iput-boolean v0, p0, Lcom/prismraw/camera/JsrSfBurst;->tca:Z

    .line 126
    iget-boolean v0, p1, Lcom/prismraw/camera/JsrSfBurst;->artifact:Z

    iput-boolean v0, p0, Lcom/prismraw/camera/JsrSfBurst;->artifact:Z

    .line 127
    iget-boolean v0, p1, Lcom/prismraw/camera/JsrSfBurst;->n7:Z

    iput-boolean v0, p0, Lcom/prismraw/camera/JsrSfBurst;->n7:Z

    .line 128
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->spool:Ljava/io/File;

    .line 129
    new-instance v0, Landroid/util/LongSparseArray;

    invoke-direct {v0}, Landroid/util/LongSparseArray;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->images:Landroid/util/LongSparseArray;

    .line 130
    iget v0, p1, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    iput v0, p0, Lcom/prismraw/camera/JsrSfBurst;->n7PreviewExposureScale:F

    .line 131
    iget-object v0, p1, Lcom/prismraw/camera/JsrSfBurst;->n7AutoEv:Ljava/lang/Double;

    iput-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->n7AutoEv:Ljava/lang/Double;

    .line 132
    array-length v0, p2

    iput v0, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    .line 133
    iget v0, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    new-array v0, v0, [J

    iput-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    .line 134
    iget v0, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    new-array v0, v0, [Lcom/prismraw/camera/JsrSfBurst$Frame;

    iput-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    .line 135
    iget v0, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    new-array v0, v0, [Landroid/hardware/camera2/CaptureResult;

    iput-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    .line 136
    const/4 v0, 0x0

    :goto_0
    iget v1, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    if-ge v0, v1, :cond_0

    .line 137
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    iget-object v2, p1, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    aget v3, p2, v0

    aget-wide v2, v2, v3

    aput-wide v2, v1, v0

    .line 138
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    iget-object v2, p1, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    aget v3, p2, v0

    aget-object v2, v2, v3

    aput-object v2, v1, v0

    .line 139
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    iget-object v2, p1, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget v3, p2, v0

    aget-object v2, v2, v3

    aput-object v2, v1, v0

    .line 136
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 141
    :cond_0
    return-void
.end method

.method static n7RawProblem(III)Ljava/lang/String;
    .locals 1

    const/4 v0, 0x0

    invoke-static {p0, p1, p2, v0}, Lcom/prismraw/camera/JsrSfBurst;->rawProblem(IIIZ)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method static prepareSpool(Ljava/io/File;IIII)Ljava/io/File;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 146
    const/16 v0, 0x25

    if-ne p1, v0, :cond_0

    int-to-long p1, p2

    const-wide/16 v0, 0x4

    div-long/2addr p1, v0

    const-wide/16 v0, 0x5

    goto :goto_0

    :cond_0
    int-to-long p1, p2

    const-wide/16 v0, 0x2

    :goto_0
    mul-long/2addr p1, v0

    .line 147
    invoke-virtual {p0}, Ljava/io/File;->getUsableSpace()J

    move-result-wide v0

    int-to-long v2, p3

    mul-long/2addr p1, v2

    int-to-long v2, p4

    mul-long/2addr p1, v2

    cmp-long p1, v0, p1

    if-ltz p1, :cond_1

    .line 149
    invoke-virtual {p0}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object p0

    const/4 p1, 0x0

    new-array p1, p1, [Ljava/nio/file/attribute/FileAttribute;

    const-string p2, "n7-capture-"

    invoke-static {p0, p2, p1}, Ljava/nio/file/Files;->createTempDirectory(Ljava/nio/file/Path;Ljava/lang/String;[Ljava/nio/file/attribute/FileAttribute;)Ljava/nio/file/Path;

    move-result-object p0

    invoke-interface {p0}, Ljava/nio/file/Path;->toFile()Ljava/io/File;

    move-result-object p0

    return-object p0

    .line 148
    :cond_1
    new-instance p0, Ljava/io/IOException;

    const-string p1, "RAW \u6682\u5b58\u7a7a\u95f4\u4e0d\u8db3"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static rawProblem(IIIZ)Ljava/lang/String;
    .locals 7

    .line 164
    const/16 v0, 0x20

    const/16 v1, 0x25

    if-eq p0, v0, :cond_1

    if-eq p0, v1, :cond_1

    .line 165
    const/16 p1, 0x26

    if-ne p0, p1, :cond_0

    const-string p0, "RAW12"

    goto :goto_0

    :cond_0
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "\u683c\u5f0f\u7f16\u53f7 "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 166
    :goto_0
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "\u76f8\u673a\u8f93\u51fa "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, "\uff0cJSR-Nano \u8fde\u62cd\u9700\u8981 RAW10 \u6216 RAW_SENSOR\u3002"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 168
    :cond_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, "\u00d7"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 169
    const-string v2, "\u76f8\u673a\u8f93\u51fa\u7684 RAW \u5c3a\u5bf8 "

    const/16 v3, 0x100

    if-lt p1, v3, :cond_6

    if-lt p2, v3, :cond_6

    and-int/lit8 v3, p1, 0x1

    if-nez v3, :cond_6

    and-int/lit8 v3, p2, 0x1

    if-nez v3, :cond_6

    if-ne p0, v1, :cond_2

    rem-int/lit8 v3, p1, 0x4

    if-eqz v3, :cond_2

    goto :goto_3

    .line 173
    :cond_2
    if-nez p3, :cond_3

    const/4 p0, 0x0

    return-object p0

    :cond_3
    const-wide/16 v3, 0x2

    if-ne p0, v1, :cond_4

    int-to-long p0, p1

    const-wide/16 v5, 0x4

    div-long/2addr p0, v5

    const-wide/16 v5, 0x5

    mul-long/2addr p0, v5

    goto :goto_1

    :cond_4
    int-to-long p0, p1

    mul-long/2addr p0, v3

    .line 174
    :goto_1
    int-to-long v5, p2

    mul-long/2addr p0, v5

    const-wide/16 v5, 0xa

    mul-long/2addr p0, v5

    invoke-static {}, Ljava/lang/Runtime;->getRuntime()Ljava/lang/Runtime;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/Runtime;->maxMemory()J

    move-result-wide v5

    div-long/2addr v5, v3

    const-wide/32 v3, 0x14000000

    invoke-static {v3, v4, v5, v6}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v3

    cmp-long p0, p0, v3

    if-gtz p0, :cond_5

    .line 175
    const/4 p0, 0x0

    goto :goto_2

    :cond_5
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " \u8d85\u8fc7\u5f53\u524d\u8bbe\u5907\u7684\u8fde\u62cd\u7f13\u51b2\u4e0a\u9650\u3002"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 174
    :goto_2
    return-object p0

    .line 171
    :cond_6
    :goto_3
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " \u65e0\u6cd5\u7528\u4e8e JSR-Nano \u8fde\u62cd\u3002"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static supports(III)Z
    .locals 0

    .line 160
    invoke-static {p0, p1, p2}, Lcom/prismraw/camera/JsrSfBurst;->unsupportedRawReason(III)Ljava/lang/String;

    move-result-object p0

    if-nez p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method static unsupportedRawReason(III)Ljava/lang/String;
    .locals 1

    const/4 v0, 0x1

    invoke-static {p0, p1, p2, v0}, Lcom/prismraw/camera/JsrSfBurst;->rawProblem(IIIZ)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method


# virtual methods
.method close()V
    .locals 4

    .line 153
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->spool:Ljava/io/File;

    if-nez v0, :cond_0

    return-void

    .line 154
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->spool:Ljava/io/File;

    invoke-static {v0}, Lcom/prismraw/camera/ProcessingModel$Job;->retained(Ljava/io/File;)Z
    move-result v1
    if-eqz v1, :free_spool
    return-void

    :free_spool
    invoke-virtual {v0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    .line 155
    if-eqz v0, :cond_1

    array-length v1, v0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_1

    aget-object v3, v0, v2

    invoke-virtual {v3}, Ljava/io/File;->delete()Z

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 156
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->spool:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 157
    return-void
.end method

.method equalExposure()Z
    .locals 12

    .line 214
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    const/4 v1, 0x0

    aget-object v0, v0, v1

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v0, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v2

    .line 215
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v0, v0, v1

    sget-object v4, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v0, v4}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    .line 216
    const/4 v4, 0x1

    move v5, v4

    :goto_0
    iget-object v6, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v6, v6

    if-ge v5, v6, :cond_2

    .line 217
    iget-object v6, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v6, v6, v5

    sget-object v7, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v6, v7}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/Long;

    invoke-virtual {v6}, Ljava/lang/Long;->longValue()J

    move-result-wide v6

    .line 218
    sub-long/2addr v6, v2

    invoke-static {v6, v7}, Ljava/lang/Math;->abs(J)J

    move-result-wide v6

    long-to-double v6, v6

    long-to-double v8, v2

    const-wide v10, 0x3f747ae147ae147bL    # 0.005

    mul-double/2addr v8, v10

    const-wide v10, 0x408f400000000000L    # 1000.0

    invoke-static {v10, v11, v8, v9}, Ljava/lang/Math;->max(DD)D

    move-result-wide v8

    cmpl-double v6, v6, v8

    if-gtz v6, :cond_1

    iget-object v6, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v6, v6, v5

    sget-object v7, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    .line 219
    invoke-virtual {v6, v7}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/Integer;

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v6

    if-eq v6, v0, :cond_0

    goto :goto_1

    .line 216
    :cond_0
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 219
    :cond_1
    :goto_1
    return v1

    .line 221
    :cond_2
    return v4
.end method

.method image(Landroid/media/Image;)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 179
    invoke-virtual {p1}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v0

    .line 180
    iget-wide v2, p0, Lcom/prismraw/camera/JsrSfBurst;->discardThrough:J

    cmp-long v2, v0, v2

    if-gtz v2, :cond_0

    return-void

    .line 181
    :cond_0
    const/4 v2, 0x0

    :goto_0
    iget-object v3, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v3, v3

    if-ge v2, v3, :cond_4

    .line 182
    iget-object v3, p0, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    aget-wide v3, v3, v2

    cmp-long v3, v3, v0

    if-nez v3, :cond_3

    iget-object v3, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v3, v3, v2

    if-nez v3, :cond_1

    goto :goto_1

    .line 183
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    aget-object v0, v0, v2

    if-nez v0, :cond_2

    .line 184
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    new-instance v1, Lcom/prismraw/camera/JsrSfBurst$Frame;

    iget-object v3, p0, Lcom/prismraw/camera/JsrSfBurst;->spool:Ljava/io/File;

    invoke-direct {v1, p1, v3}, Lcom/prismraw/camera/JsrSfBurst$Frame;-><init>(Landroid/media/Image;Ljava/io/File;)V

    aput-object v1, v0, v2

    .line 185
    iget p1, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    add-int/lit8 p1, p1, 0x1

    iput p1, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    .line 187
    :cond_2
    return-void

    .line 181
    :cond_3
    :goto_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 189
    :cond_4
    iget-object v2, p0, Lcom/prismraw/camera/JsrSfBurst;->images:Landroid/util/LongSparseArray;

    invoke-virtual {v2, v0, v1}, Landroid/util/LongSparseArray;->get(J)Ljava/lang/Object;

    move-result-object v2

    if-eqz v2, :cond_5

    return-void

    .line 190
    :cond_5
    iget-object v2, p0, Lcom/prismraw/camera/JsrSfBurst;->images:Landroid/util/LongSparseArray;

    invoke-virtual {v2}, Landroid/util/LongSparseArray;->size()I

    move-result v2

    iget v3, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    add-int/2addr v2, v3

    iget-object v3, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    array-length v3, v3

    if-eq v2, v3, :cond_6

    .line 191
    iget-object v2, p0, Lcom/prismraw/camera/JsrSfBurst;->images:Landroid/util/LongSparseArray;

    new-instance v3, Lcom/prismraw/camera/JsrSfBurst$Frame;

    iget-object v4, p0, Lcom/prismraw/camera/JsrSfBurst;->spool:Ljava/io/File;

    invoke-direct {v3, p1, v4}, Lcom/prismraw/camera/JsrSfBurst$Frame;-><init>(Landroid/media/Image;Ljava/io/File;)V

    invoke-virtual {v2, v0, v1, v3}, Landroid/util/LongSparseArray;->put(JLjava/lang/Object;)V

    .line 192
    return-void

    .line 190
    :cond_6
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u6536\u5230\u989d\u5916\u7684 RAW \u5e27"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method result(ILandroid/hardware/camera2/CaptureResult;)V
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 195
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->SENSOR_TIMESTAMP:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p2, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    .line 196
    sget-object v1, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p2, v1}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Long;

    .line 197
    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p2, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Integer;

    .line 198
    if-eqz v0, :cond_2

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v3

    iget-wide v5, p0, Lcom/prismraw/camera/JsrSfBurst;->discardThrough:J

    cmp-long v3, v3, v5

    if-lez v3, :cond_2

    if-eqz v1, :cond_2

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v3

    const-wide/16 v5, 0x0

    cmp-long v1, v3, v5

    if-lez v1, :cond_2

    if-eqz v2, :cond_2

    .line 199
    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v1

    if-lez v1, :cond_2

    .line 202
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v1, v1, p1

    if-nez v1, :cond_1

    .line 203
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v2

    aput-wide v2, v1, p1

    .line 204
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aput-object p2, v1, p1

    .line 205
    iget-object p2, p0, Lcom/prismraw/camera/JsrSfBurst;->images:Landroid/util/LongSparseArray;

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v1

    invoke-virtual {p2, v1, v2}, Landroid/util/LongSparseArray;->get(J)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Lcom/prismraw/camera/JsrSfBurst$Frame;

    .line 206
    if-eqz p2, :cond_0

    .line 207
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->images:Landroid/util/LongSparseArray;

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v2

    invoke-virtual {v1, v2, v3}, Landroid/util/LongSparseArray;->remove(J)V

    .line 208
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    aput-object p2, v0, p1

    .line 209
    iget p1, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    add-int/lit8 p1, p1, 0x1

    iput p1, p0, Lcom/prismraw/camera/JsrSfBurst;->received:I

    .line 211
    :cond_0
    return-void

    .line 202
    :cond_1
    new-instance p1, Ljava/io/IOException;

    const-string p2, "RAW \u62cd\u6444\u7ed3\u679c\u91cd\u590d"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 200
    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u7f3a\u5c11\u6709\u6548\u7684 RAW \u65f6\u95f4\u6233\u6216\u5b9e\u6d4b\u66dd\u5149"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method select([I)Lcom/prismraw/camera/JsrSfBurst;
    .locals 1

    .line 143
    new-instance v0, Lcom/prismraw/camera/JsrSfBurst;

    invoke-direct {v0, p0, p1}, Lcom/prismraw/camera/JsrSfBurst;-><init>(Lcom/prismraw/camera/JsrSfBurst;[I)V

    return-object v0
.end method
