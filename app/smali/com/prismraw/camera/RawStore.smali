.class final Lcom/prismraw/camera/RawStore;
.super Ljava/lang/Object;
.source "RawStore.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/prismraw/camera/RawStore$Saved;
    }
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 20
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static addNdkRawFrameMetadata(Lorg/json/JSONObject;Lcom/prismraw/camera/NdkCaptureSession$Frame;)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation

    .line 199
    iget-object v0, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->geometry:Lcom/prismraw/camera/NdkCaptureSession$Geometry;

    .line 200
    const-string v1, "captureBackend"

    const-string v2, "ndk"

    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "physicalResult"

    iget-boolean v3, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->physicalResult:Z

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    iget-object v2, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->activeSensor:Ljava/lang/String;

    .line 201
    const-string v3, "activePhysicalId"

    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "frameDurationNs"

    iget-wide v3, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->durationNs:J

    invoke-virtual {v1, v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v1

    iget-wide v2, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->rollingShutterNs:J

    .line 202
    const-string v4, "rollingShutterSkewNs"

    invoke-virtual {v1, v4, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v1

    iget-object v2, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->crop:[I

    .line 203
    invoke-static {v2}, Lcom/prismraw/camera/RawStore;->ndkCrop([I)Lorg/json/JSONArray;

    move-result-object v2

    const-string v3, "scalerCropRegion"

    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    iget-object v2, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->rawCrop:[I

    invoke-static {v2}, Lcom/prismraw/camera/RawStore;->ndkCrop([I)Lorg/json/JSONArray;

    move-result-object v2

    const-string v3, "rawCropRegion"

    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 204
    iget v1, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->focalLength:F

    invoke-static {v1}, Ljava/lang/Float;->isFinite(F)Z

    move-result v1

    if-eqz v1, :cond_0

    iget p1, p1, Lcom/prismraw/camera/NdkCaptureSession$Frame;->focalLength:F

    float-to-double v1, p1

    const-string p1, "focalLengthMm"

    invoke-virtual {p0, p1, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    .line 205
    :cond_0
    const-string p1, "oisMode"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisMode:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 206
    const-string p1, "videoStabilizationMode"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->videoStabilizationMode:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 207
    const-string p1, "actualSensorPixelMode"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->pixelMode:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 208
    const-string p1, "distortionCorrectionMode"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->distortionMode:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 209
    const-string p1, "sceneFlickerHz"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->sceneFlickerHz:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 210
    const-string p1, "lensState"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->lensState:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 211
    const-string p1, "autoFocusState"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->afState:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 212
    const-string p1, "autoExposureState"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->aeState:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 213
    const-string p1, "autoWhiteBalanceState"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->awbState:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 214
    const-string p1, "actualAwbMode"

    iget v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->awbMode:I

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/RawStore;->putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V

    .line 215
    iget p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->zoom:F

    invoke-static {p1}, Ljava/lang/Float;->isFinite(F)Z

    move-result p1

    if-eqz p1, :cond_1

    iget p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->zoom:F

    float-to-double v1, p1

    const-string p1, "zoomRatio"

    invoke-virtual {p0, p1, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    .line 216
    :cond_1
    iget p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->focus:F

    invoke-static {p1}, Ljava/lang/Float;->isFinite(F)Z

    move-result p1

    if-eqz p1, :cond_2

    iget p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->focus:F

    float-to-double v1, p1

    const-string p1, "focusDistance"

    invoke-virtual {p0, p1, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    .line 217
    :cond_2
    iget-object p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->distortion:[F

    invoke-static {p1}, Lcom/prismraw/camera/RawStore;->finiteValues([F)Lorg/json/JSONArray;

    move-result-object p1

    const-string v1, "lensDistortion"

    invoke-virtual {p0, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 218
    iget-object p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->intrinsics:[F

    invoke-static {p1}, Lcom/prismraw/camera/RawStore;->finiteValues([F)Lorg/json/JSONArray;

    move-result-object p1

    const-string v1, "lensIntrinsicCalibration"

    invoke-virtual {p0, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 219
    iget-object p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisTimestamps:[J

    if-eqz p1, :cond_5

    iget-object p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisX:[F

    if-eqz p1, :cond_5

    iget-object p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisY:[F

    if-eqz p1, :cond_5

    iget-object p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisTimestamps:[J

    array-length p1, p1

    iget-object v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisX:[F

    array-length v1, v1

    if-ne p1, v1, :cond_5

    iget-object p1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisTimestamps:[J

    array-length p1, p1

    iget-object v1, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisY:[F

    array-length v1, v1

    if-ne p1, v1, :cond_5

    .line 221
    new-instance p1, Lorg/json/JSONArray;

    invoke-direct {p1}, Lorg/json/JSONArray;-><init>()V

    .line 222
    const/4 v1, 0x0

    :goto_0
    iget-object v2, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisTimestamps:[J

    array-length v2, v2

    if-ge v1, v2, :cond_4

    .line 223
    iget-object v2, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisX:[F

    aget v2, v2, v1

    invoke-static {v2}, Ljava/lang/Float;->isFinite(F)Z

    move-result v2

    if-eqz v2, :cond_3

    iget-object v2, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisY:[F

    aget v2, v2, v1

    invoke-static {v2}, Ljava/lang/Float;->isFinite(F)Z

    move-result v2

    if-eqz v2, :cond_3

    .line 224
    new-instance v2, Lorg/json/JSONArray;

    invoke-direct {v2}, Lorg/json/JSONArray;-><init>()V

    iget-object v3, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisTimestamps:[J

    aget-wide v3, v3, v1

    invoke-virtual {v2, v3, v4}, Lorg/json/JSONArray;->put(J)Lorg/json/JSONArray;

    move-result-object v2

    iget-object v3, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisX:[F

    aget v3, v3, v1

    float-to-double v3, v3

    invoke-virtual {v2, v3, v4}, Lorg/json/JSONArray;->put(D)Lorg/json/JSONArray;

    move-result-object v2

    iget-object v3, v0, Lcom/prismraw/camera/NdkCaptureSession$Geometry;->oisY:[F

    aget v3, v3, v1

    float-to-double v3, v3

    invoke-virtual {v2, v3, v4}, Lorg/json/JSONArray;->put(D)Lorg/json/JSONArray;

    move-result-object v2

    invoke-virtual {p1, v2}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 222
    :cond_3
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 226
    :cond_4
    invoke-virtual {p1}, Lorg/json/JSONArray;->length()I

    move-result v0

    if-lez v0, :cond_5

    const-string v0, "oisSamplesNsAndPx"

    invoke-virtual {p0, v0, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 228
    :cond_5
    return-void
.end method

.method static addRawFrameMetadata(Lorg/json/JSONObject;Landroid/hardware/camera2/CaptureResult;)V
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation

    .line 250
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->SENSOR_FRAME_DURATION:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "frameDurationNs"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 251
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->SENSOR_ROLLING_SHUTTER_SKEW:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "rollingShutterSkewNs"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 252
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->LENS_FOCAL_LENGTH:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Float;

    .line 253
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/Float;->floatValue()F

    move-result v1

    invoke-static {v1}, Ljava/lang/Float;->isFinite(F)Z

    move-result v1

    if-eqz v1, :cond_0

    const-string v1, "focalLengthMm"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 254
    :cond_0
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->LENS_OPTICAL_STABILIZATION_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "oisMode"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 255
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->CONTROL_VIDEO_STABILIZATION_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "videoStabilizationMode"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 256
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->DISTORTION_CORRECTION_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "distortionCorrectionMode"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 257
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->LENS_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "lensState"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 258
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->CONTROL_AF_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "autoFocusState"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 259
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->CONTROL_AE_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "autoExposureState"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 260
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->CONTROL_AWB_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    const-string v1, "autoWhiteBalanceState"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 261
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->STATISTICS_SCENE_FLICKER:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 262
    const/4 v1, 0x0

    if-eqz v0, :cond_3

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v2

    const/4 v3, 0x1

    if-ne v2, v3, :cond_1

    const/16 v0, 0x32

    goto :goto_0

    :cond_1
    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    const/4 v2, 0x2

    if-ne v0, v2, :cond_2

    const/16 v0, 0x3c

    goto :goto_0

    :cond_2
    move v0, v1

    :goto_0
    const-string v2, "sceneFlickerHz"

    invoke-virtual {p0, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 263
    :cond_3
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Float;

    .line 264
    if-eqz v0, :cond_4

    invoke-virtual {v0}, Ljava/lang/Float;->floatValue()F

    move-result v2

    invoke-static {v2}, Ljava/lang/Float;->isFinite(F)Z

    move-result v2

    if-eqz v2, :cond_4

    const-string v2, "focusDistance"

    invoke-virtual {p0, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 265
    :cond_4
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->LENS_DISTORTION:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [F

    invoke-static {v0}, Lcom/prismraw/camera/RawStore;->finiteValues([F)Lorg/json/JSONArray;

    move-result-object v0

    const-string v2, "lensDistortion"

    invoke-virtual {p0, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 266
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->LENS_INTRINSIC_CALIBRATION:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [F

    invoke-static {v0}, Lcom/prismraw/camera/RawStore;->finiteValues([F)Lorg/json/JSONArray;

    move-result-object v0

    const-string v2, "lensIntrinsicCalibration"

    invoke-virtual {p0, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 267
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x1e

    if-lt v0, v2, :cond_5

    .line 268
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->CONTROL_ZOOM_RATIO:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Float;

    .line 269
    if-eqz v0, :cond_5

    invoke-virtual {v0}, Ljava/lang/Float;->floatValue()F

    move-result v2

    invoke-static {v2}, Ljava/lang/Float;->isFinite(F)Z

    move-result v2

    if-eqz v2, :cond_5

    const-string v2, "zoomRatio"

    invoke-virtual {p0, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 271
    :cond_5
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->STATISTICS_OIS_SAMPLES:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Landroid/hardware/camera2/params/OisSample;

    .line 272
    if-eqz v0, :cond_8

    array-length v2, v0

    if-lez v2, :cond_8

    .line 273
    new-instance v2, Lorg/json/JSONArray;

    invoke-direct {v2}, Lorg/json/JSONArray;-><init>()V

    .line 274
    array-length v3, v0

    :goto_1
    if-ge v1, v3, :cond_7

    aget-object v4, v0, v1

    .line 275
    if-eqz v4, :cond_6

    invoke-virtual {v4}, Landroid/hardware/camera2/params/OisSample;->getXshift()F

    move-result v5

    invoke-static {v5}, Ljava/lang/Float;->isFinite(F)Z

    move-result v5

    if-eqz v5, :cond_6

    invoke-virtual {v4}, Landroid/hardware/camera2/params/OisSample;->getYshift()F

    move-result v5

    invoke-static {v5}, Ljava/lang/Float;->isFinite(F)Z

    move-result v5

    if-eqz v5, :cond_6

    .line 276
    new-instance v5, Lorg/json/JSONArray;

    invoke-direct {v5}, Lorg/json/JSONArray;-><init>()V

    invoke-virtual {v4}, Landroid/hardware/camera2/params/OisSample;->getTimestamp()J

    move-result-wide v6

    invoke-virtual {v5, v6, v7}, Lorg/json/JSONArray;->put(J)Lorg/json/JSONArray;

    move-result-object v5

    invoke-virtual {v4}, Landroid/hardware/camera2/params/OisSample;->getXshift()F

    move-result v6

    float-to-double v6, v6

    invoke-virtual {v5, v6, v7}, Lorg/json/JSONArray;->put(D)Lorg/json/JSONArray;

    move-result-object v5

    invoke-virtual {v4}, Landroid/hardware/camera2/params/OisSample;->getYshift()F

    move-result v4

    float-to-double v6, v4

    invoke-virtual {v5, v6, v7}, Lorg/json/JSONArray;->put(D)Lorg/json/JSONArray;

    move-result-object v4

    invoke-virtual {v2, v4}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 274
    :cond_6
    add-int/lit8 v1, v1, 0x1

    goto :goto_1

    .line 279
    :cond_7
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v0

    if-lez v0, :cond_8

    const-string v0, "oisSamplesNsAndPx"

    invoke-virtual {p0, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 281
    :cond_8
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->SCALER_CROP_REGION:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/graphics/Rect;

    .line 282
    if-eqz v0, :cond_9

    const-string v1, "scalerCropRegion"

    invoke-static {v0}, Lcom/prismraw/camera/RawStore;->cropCoordinates(Landroid/graphics/Rect;)Lorg/json/JSONArray;

    move-result-object v0

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 283
    :cond_9
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x22

    if-lt v0, v1, :cond_a

    .line 284
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->SCALER_RAW_CROP_REGION:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/graphics/Rect;

    .line 285
    if-eqz p1, :cond_a

    const-string v0, "rawCropRegion"

    invoke-static {p1}, Lcom/prismraw/camera/RawStore;->cropCoordinates(Landroid/graphics/Rect;)Lorg/json/JSONArray;

    move-result-object p1

    invoke-virtual {p0, v0, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 287
    :cond_a
    return-void
.end method

.method static audit(Landroid/content/Context;Ljava/lang/String;Lorg/json/JSONObject;)V
    .locals 4

    .line 448
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, ".tmp"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance v1, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    invoke-direct {v1, p0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 449
    :try_start_0
    new-instance p0, Ljava/io/FileOutputStream;

    invoke-direct {p0, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    const/4 p1, 0x2

    :try_start_1
    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->toString(I)Ljava/lang/String;

    move-result-object p1

    const-string p2, "UTF-8"

    invoke-virtual {p1, p2}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/io/FileOutputStream;->write([B)V

    invoke-virtual {p0}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object p1

    invoke-virtual {p1}, Ljava/io/FileDescriptor;->sync()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :try_start_2
    invoke-virtual {p0}, Ljava/io/FileOutputStream;->close()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 450
    nop

    .line 451
    invoke-virtual {v0, v1}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    .line 452
    return-void

    .line 449
    :catchall_0
    move-exception p1

    :try_start_3
    invoke-virtual {p0}, Ljava/io/FileOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p0

    :try_start_4
    invoke-virtual {p1, p0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw p1
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 450
    :catch_0
    move-exception p0

    return-void
.end method

.method private static cropCoordinates(Landroid/graphics/Rect;)Lorg/json/JSONArray;
    .locals 2

    .line 300
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    iget v1, p0, Landroid/graphics/Rect;->left:I

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    move-result-object v0

    iget v1, p0, Landroid/graphics/Rect;->top:I

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    move-result-object v0

    invoke-virtual {p0}, Landroid/graphics/Rect;->width()I

    move-result v1

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    move-result-object v0

    invoke-virtual {p0}, Landroid/graphics/Rect;->height()I

    move-result p0

    invoke-virtual {v0, p0}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    move-result-object p0

    return-object p0
.end method

.method static emptyRawTail(Ljava/nio/ByteBuffer;III)Z
    .locals 9

    .line 235
    add-int/lit8 v0, p3, 0x3

    div-int/lit8 v0, v0, 0x4

    .line 236
    add-int/lit8 v1, p3, -0x1

    :goto_0
    sub-int v2, p3, v0

    if-lt v1, v2, :cond_4

    .line 237
    mul-int v2, v1, p2

    .line 238
    const/4 v3, 0x0

    move v4, v3

    .line 239
    :goto_1
    add-int/lit8 v5, p1, -0x8

    if-gt v4, v5, :cond_1

    .line 240
    add-int v5, v2, v4

    invoke-virtual {p0, v5}, Ljava/nio/ByteBuffer;->getLong(I)J

    move-result-wide v5

    const-wide/16 v7, 0x0

    cmp-long v5, v5, v7

    if-eqz v5, :cond_0

    return v3

    .line 239
    :cond_0
    add-int/lit8 v4, v4, 0x8

    goto :goto_1

    .line 242
    :cond_1
    :goto_2
    if-ge v4, p1, :cond_3

    .line 243
    add-int v5, v2, v4

    invoke-virtual {p0, v5}, Ljava/nio/ByteBuffer;->get(I)B

    move-result v5

    if-eqz v5, :cond_2

    return v3

    .line 242
    :cond_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_2

    .line 236
    :cond_3
    add-int/lit8 v1, v1, -0x1

    goto :goto_0

    .line 246
    :cond_4
    const/4 p0, 0x1

    return p0
.end method

.method private static finiteValues([F)Lorg/json/JSONArray;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation

    .line 290
    const/4 v0, 0x0

    if-eqz p0, :cond_3

    array-length v1, p0

    if-nez v1, :cond_0

    goto :goto_1

    .line 291
    :cond_0
    new-instance v1, Lorg/json/JSONArray;

    invoke-direct {v1}, Lorg/json/JSONArray;-><init>()V

    .line 292
    array-length v2, p0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_2

    aget v4, p0, v3

    .line 293
    invoke-static {v4}, Ljava/lang/Float;->isFinite(F)Z

    move-result v5

    if-nez v5, :cond_1

    return-object v0

    .line 294
    :cond_1
    float-to-double v4, v4

    invoke-virtual {v1, v4, v5}, Lorg/json/JSONArray;->put(D)Lorg/json/JSONArray;

    .line 292
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 296
    :cond_2
    return-object v1

    .line 290
    :cond_3
    :goto_1
    return-object v0
.end method

.method private static ndkCrop([I)Lorg/json/JSONArray;
    .locals 2

    .line 194
    if-eqz p0, :cond_1

    array-length v0, p0

    const/4 v1, 0x4

    if-eq v0, v1, :cond_0

    goto :goto_0

    .line 195
    :cond_0
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    const/4 v1, 0x0

    aget v1, p0, v1

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    move-result-object v0

    const/4 v1, 0x1

    aget v1, p0, v1

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    move-result-object v0

    const/4 v1, 0x2

    aget v1, p0, v1

    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    move-result-object v0

    const/4 v1, 0x3

    aget p0, p0, v1

    invoke-virtual {v0, p0}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    move-result-object p0

    return-object p0

    .line 194
    :cond_1
    :goto_0
    const/4 p0, 0x0

    return-object p0
.end method

.method static publishFiles(Landroid/content/Context;[Ljava/io/File;[Ljava/lang/String;Lorg/json/JSONObject;)Lcom/prismraw/camera/RawStore$Saved;
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 406
    const-string v0, "is_pending"

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    .line 407
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    .line 408
    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    .line 409
    nop

    .line 411
    const/4 v3, 0x0

    move v4, v3

    :goto_0
    :try_start_0
    array-length v5, p1

    const/4 v6, 0x1

    if-ge v4, v5, :cond_6

    .line 412
    aget-object v5, p2, v4

    const-string v7, ".jpg"

    invoke-virtual {v5, v7}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v5

    .line 413
    new-instance v7, Landroid/content/ContentValues;

    invoke-direct {v7}, Landroid/content/ContentValues;-><init>()V

    .line 414
    const-string v8, "_display_name"

    aget-object v9, p2, v4

    invoke-virtual {v7, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 415
    const-string v8, "mime_type"

    if-eqz v5, :cond_0

    const-string v9, "image/jpeg"

    goto :goto_1

    :cond_0
    const-string v9, "image/x-adobe-dng"

    :goto_1
    invoke-virtual {v7, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 416
    const-string v8, "relative_path"

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    .line 417
    if-eqz v5, :cond_1

    sget-object v5, Landroid/os/Environment;->DIRECTORY_PICTURES:Ljava/lang/String;

    goto :goto_2

    :cond_1
    sget-object v5, Landroid/os/Environment;->DIRECTORY_DCIM:Ljava/lang/String;

    :goto_2
    invoke-virtual {v9, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v9, "/JCam"

    invoke-virtual {v5, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    .line 416
    invoke-virtual {v7, v8, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 418
    invoke-static {v6}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    invoke-virtual {v7, v0, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 419
    sget-object v5, Landroid/provider/MediaStore$Images$Media;->EXTERNAL_CONTENT_URI:Landroid/net/Uri;

    invoke-virtual {p0, v5, v7}, Landroid/content/ContentResolver;->insert(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;

    move-result-object v5

    .line 420
    if-eqz v5, :cond_5

    .line 421
    invoke-virtual {v1, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 422
    invoke-virtual {p0, v5}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;)Ljava/io/OutputStream;

    move-result-object v7
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 423
    if-eqz v7, :cond_3

    .line 424
    :try_start_1
    aget-object v8, p1, v4

    invoke-virtual {v8}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v8

    invoke-static {v8, v7}, Ljava/nio/file/Files;->copy(Ljava/nio/file/Path;Ljava/io/OutputStream;)J
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 425
    if-eqz v7, :cond_2

    :try_start_2
    invoke-virtual {v7}, Ljava/io/OutputStream;->close()V

    .line 426
    :cond_2
    invoke-static {v5}, Landroid/content/ContentProviderOperation;->newUpdate(Landroid/net/Uri;)Landroid/content/ContentProviderOperation$Builder;

    move-result-object v5

    .line 427
    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-virtual {v5, v0, v7}, Landroid/content/ContentProviderOperation$Builder;->withValue(Ljava/lang/String;Ljava/lang/Object;)Landroid/content/ContentProviderOperation$Builder;

    move-result-object v5

    invoke-virtual {v5, v6}, Landroid/content/ContentProviderOperation$Builder;->withExpectedCount(I)Landroid/content/ContentProviderOperation$Builder;

    move-result-object v5

    invoke-virtual {v5}, Landroid/content/ContentProviderOperation$Builder;->build()Landroid/content/ContentProviderOperation;

    move-result-object v5

    .line 426
    invoke-virtual {v2, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    .line 411
    add-int/lit8 v4, v4, 0x1

    goto/16 :goto_0

    .line 422
    :catchall_0
    move-exception p1

    goto :goto_3

    .line 423
    :cond_3
    :try_start_3
    new-instance p1, Ljava/io/IOException;

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "\u65e0\u6cd5\u5199\u5165 "

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    aget-object p2, p2, v4

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 422
    :goto_3
    if-eqz v7, :cond_4

    :try_start_4
    invoke-virtual {v7}, Ljava/io/OutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_4

    :catchall_1
    move-exception p2

    :try_start_5
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_4
    :goto_4
    throw p1

    .line 420
    :cond_5
    new-instance p1, Ljava/io/IOException;

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "\u65e0\u6cd5\u521b\u5efa "

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    aget-object p2, p2, v4

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 429
    :cond_6
    const-string p1, "media"

    invoke-virtual {p0, p1, v2}, Landroid/content/ContentResolver;->applyBatch(Ljava/lang/String;Ljava/util/ArrayList;)[Landroid/content/ContentProviderResult;
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    .line 430
    nop

    .line 431
    :try_start_6
    new-instance p1, Lcom/prismraw/camera/RawStore$Saved;

    invoke-virtual {v1, v3}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/net/Uri;

    aget-object p2, p2, v3

    const-string v2, "uri"

    invoke-virtual {v1, v3}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Landroid/net/Uri;

    invoke-virtual {v3}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p3, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p3

    invoke-direct {p1, v0, p2, p3}, Lcom/prismraw/camera/RawStore$Saved;-><init>(Landroid/net/Uri;Ljava/lang/String;Lorg/json/JSONObject;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 433
    nop

    .line 431
    return-object p1

    .line 433
    :catchall_2
    move-exception p1

    move v3, v6

    goto :goto_5

    :catchall_3
    move-exception p1

    :goto_5
    if-nez v3, :cond_7

    invoke-virtual {v1}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object p2

    :goto_6
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    move-result p3

    if-eqz p3, :cond_7

    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Landroid/net/Uri;

    const/4 v0, 0x0

    invoke-virtual {p0, p3, v0, v0}, Landroid/content/ContentResolver;->delete(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I

    goto :goto_6

    .line 434
    :cond_7
    throw p1
.end method

.method static publishJsrSf(Landroid/content/Context;[Ljava/io/File;[Ljava/lang/String;)Lcom/prismraw/camera/RawStore$Saved;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 402
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "capture"

    const-string v2, "JSR-SF v19.2.1"

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-static {p0, p1, p2, v0}, Lcom/prismraw/camera/RawStore;->publishFiles(Landroid/content/Context;[Ljava/io/File;[Ljava/lang/String;Lorg/json/JSONObject;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object p0

    return-object p0
.end method

.method private static putReportedMode(Lorg/json/JSONObject;Ljava/lang/String;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation

    .line 231
    if-ltz p2, :cond_0

    invoke-virtual {p0, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 232
    :cond_0
    return-void
.end method

.method private static sensor(Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "<T:",
            "Ljava/lang/Object;",
            ">(",
            "Landroid/hardware/camera2/CameraCharacteristics;",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            "Landroid/hardware/camera2/CameraCharacteristics$Key<",
            "TT;>;)TT;"
        }
    .end annotation

    .line 190
    if-nez p1, :cond_0

    invoke-virtual {p0, p2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p0

    goto :goto_0

    :cond_0
    invoke-virtual {p1, p2}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method static unpackPacked(Ljava/nio/ByteBuffer;IIII)Ljava/nio/ByteBuffer;
    .locals 18
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 31
    move/from16 v0, p1

    move/from16 v1, p2

    move/from16 v2, p3

    move/from16 v3, p4

    int-to-long v4, v0

    int-to-long v6, v1

    mul-long/2addr v4, v6

    .line 32
    const/4 v6, 0x4

    if-lt v0, v6, :cond_5

    const/4 v6, 0x2

    if-lt v1, v6, :cond_5

    rem-int/lit8 v7, v0, 0x4

    if-nez v7, :cond_5

    rem-int/lit8 v7, v1, 0x2

    if-nez v7, :cond_5

    const-wide/32 v7, 0x3fffffff

    cmp-long v7, v4, v7

    if-gtz v7, :cond_5

    const/16 v7, 0xa

    if-eq v3, v7, :cond_0

    const/16 v7, 0xc

    if-ne v3, v7, :cond_5

    .line 35
    :cond_0
    const/16 v7, 0x8

    sub-int/2addr v3, v7

    div-int v8, v7, v3

    add-int/lit8 v9, v8, 0x1

    .line 36
    div-int v10, v0, v8

    mul-int/2addr v10, v9

    .line 37
    if-lt v2, v10, :cond_4

    add-int/lit8 v11, v1, -0x1

    int-to-long v11, v11

    int-to-long v13, v2

    mul-long/2addr v11, v13

    int-to-long v13, v10

    add-long/2addr v11, v13

    invoke-virtual/range {p0 .. p0}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v13

    int-to-long v13, v13

    cmp-long v11, v11, v13

    if-gtz v11, :cond_4

    .line 39
    invoke-virtual/range {p0 .. p0}, Ljava/nio/ByteBuffer;->slice()Ljava/nio/ByteBuffer;

    move-result-object v11

    .line 40
    long-to-int v4, v4

    mul-int/2addr v4, v6

    invoke-static {v4}, Ljava/nio/ByteBuffer;->allocateDirect(I)Ljava/nio/ByteBuffer;

    move-result-object v4

    .line 41
    new-array v5, v10, [B

    mul-int/2addr v0, v6

    new-array v0, v0, [B

    .line 42
    const/4 v6, 0x1

    shl-int v12, v6, v3

    sub-int/2addr v12, v6

    .line 43
    const/4 v13, 0x0

    :goto_0
    if-ge v13, v1, :cond_3

    .line 44
    mul-int v14, v13, v2

    invoke-virtual {v11, v14}, Ljava/nio/ByteBuffer;->position(I)Ljava/nio/ByteBuffer;

    invoke-virtual {v11, v5}, Ljava/nio/ByteBuffer;->get([B)Ljava/nio/ByteBuffer;

    .line 45
    const/4 v14, 0x0

    const/4 v15, 0x0

    :goto_1
    if-ge v14, v10, :cond_2

    .line 46
    add-int v16, v14, v8

    aget-byte v6, v5, v16

    and-int/lit16 v6, v6, 0xff

    .line 47
    const/4 v7, 0x0

    :goto_2
    if-ge v7, v8, :cond_1

    .line 48
    add-int v17, v14, v7

    aget-byte v1, v5, v17

    and-int/lit16 v1, v1, 0xff

    shl-int/2addr v1, v3

    mul-int v17, v3, v7

    shr-int v17, v6, v17

    and-int v17, v17, v12

    or-int v1, v1, v17

    .line 49
    add-int/lit8 v17, v15, 0x1

    int-to-byte v2, v1

    aput-byte v2, v0, v15

    add-int/lit8 v15, v17, 0x1

    const/16 v2, 0x8

    shr-int/2addr v1, v2

    int-to-byte v1, v1

    aput-byte v1, v0, v17

    .line 47
    add-int/lit8 v7, v7, 0x1

    move/from16 v1, p2

    move/from16 v2, p3

    goto :goto_2

    .line 45
    :cond_1
    const/16 v2, 0x8

    add-int/2addr v14, v9

    move/from16 v1, p2

    move v7, v2

    move/from16 v2, p3

    goto :goto_1

    .line 52
    :cond_2
    move v2, v7

    invoke-virtual {v4, v0}, Ljava/nio/ByteBuffer;->put([B)Ljava/nio/ByteBuffer;

    .line 43
    add-int/lit8 v13, v13, 0x1

    move/from16 v1, p2

    move/from16 v2, p3

    goto :goto_0

    .line 54
    :cond_3
    invoke-virtual {v4}, Ljava/nio/ByteBuffer;->flip()Ljava/nio/ByteBuffer;

    return-object v4

    .line 38
    :cond_4
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u6253\u5305 RAW \u884c\u957f\u5ea6\u4e0d\u5b8c\u6574"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 34
    :cond_5
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u6253\u5305 RAW \u753b\u5e45\u6216\u4f4d\u6df1\u65e0\u6548"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method static unpackRaw10(Ljava/nio/ByteBuffer;III)Ljava/nio/ByteBuffer;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 27
    const/16 v0, 0xa

    invoke-static {p0, p1, p2, p3, v0}, Lcom/prismraw/camera/RawStore;->unpackPacked(Ljava/nio/ByteBuffer;IIII)Ljava/nio/ByteBuffer;

    move-result-object p0

    return-object p0
.end method

.method static write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;I)Lcom/prismraw/camera/RawStore$Saved;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 57
    const/4 v5, 0x1

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    move v4, p4

    invoke-static/range {v0 .. v5}, Lcom/prismraw/camera/RawStore;->write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;IZ)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object p0

    return-object p0
.end method

.method static write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;IZ)Lcom/prismraw/camera/RawStore$Saved;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 60
    const/4 v6, 0x0

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    move v4, p4

    move v5, p5

    invoke-static/range {v0 .. v6}, Lcom/prismraw/camera/RawStore;->write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;IZZ)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object p0

    return-object p0
.end method

.method static write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;IZZ)Lcom/prismraw/camera/RawStore$Saved;
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 64
    const/4 v4, 0x0

    const/4 v5, 0x0

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    move v6, p4

    move v7, p5

    move v8, p6

    invoke-static/range {v0 .. v8}, Lcom/prismraw/camera/RawStore;->write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/NdkCaptureSession$Frame;IZZ)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object p0

    return-object p0
.end method

.method private static write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/NdkCaptureSession$Frame;IZZ)Lcom/prismraw/camera/RawStore$Saved;
    .locals 40
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 75
    move-object/from16 v1, p2

    move-object/from16 v2, p3

    move-object/from16 v10, p4

    move-object/from16 v11, p5

    move/from16 v12, p6

    const-string v13, "rwt"

    if-nez v11, :cond_0

    sget-object v0, Landroid/hardware/camera2/CaptureResult;->SENSOR_TIMESTAMP:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    goto :goto_0

    :cond_0
    iget-wide v3, v11, Lcom/prismraw/camera/NdkCaptureSession$Frame;->timestamp:J

    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v0

    :goto_0
    move-object v14, v0

    .line 76
    if-eqz v14, :cond_2e

    invoke-virtual {v14}, Ljava/lang/Long;->longValue()J

    move-result-wide v3

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v5

    cmp-long v0, v3, v5

    if-nez v0, :cond_2e

    .line 77
    const/16 v15, 0x1f

    const/4 v9, 0x1

    if-eqz v2, :cond_3

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt v0, v15, :cond_3

    if-nez p8, :cond_1

    .line 78
    invoke-static {v9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SENSOR_PIXEL_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    .line 79
    invoke-virtual {v2, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/Integer;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    :cond_1
    sget-object v0, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SENSOR_RAW_BINNING_FACTOR_USED:Landroid/hardware/camera2/CaptureResult$Key;

    .line 80
    invoke-virtual {v2, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_2

    goto :goto_1

    .line 81
    :cond_2
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u8be5\u4f20\u611f\u5668\u8fd4\u56de\u975e\u6807\u51c6 Bayer \u6392\u5217\uff0c\u5f53\u524d DNG \u5199\u5165\u5668\u65e0\u6cd5\u6807\u8bb0\u5176 CFA"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 82
    :cond_3
    :goto_1
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getPlanes()[Landroid/media/Image$Plane;

    move-result-object v0

    const/4 v8, 0x0

    aget-object v16, v0, v8

    .line 83
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getFormat()I

    move-result v0

    .line 84
    const/16 v3, 0x25

    if-ne v0, v3, :cond_4

    const/16 v3, 0xa

    goto :goto_2

    :cond_4
    const/16 v3, 0x26

    if-ne v0, v3, :cond_5

    const/16 v3, 0xc

    goto :goto_2

    :cond_5
    move v3, v8

    .line 85
    :goto_2
    if-eqz v3, :cond_6

    move v4, v9

    goto :goto_3

    :cond_6
    move v4, v8

    .line 86
    :goto_3
    if-nez v11, :cond_7

    sget-object v5, Landroid/hardware/camera2/CaptureResult;->SENSOR_DYNAMIC_WHITE_LEVEL:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v5}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    move-object v6, v5

    goto :goto_4

    .line 87
    :cond_7
    iget v5, v11, Lcom/prismraw/camera/NdkCaptureSession$Frame;->whiteLevel:I

    if-lez v5, :cond_8

    iget v5, v11, Lcom/prismraw/camera/NdkCaptureSession$Frame;->whiteLevel:I

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    move-object v6, v5

    goto :goto_4

    :cond_8
    const/4 v6, 0x0

    .line 88
    :goto_4
    sget-object v5, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_WHITE_LEVEL:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-static {v1, v10, v5}, Lcom/prismraw/camera/RawStore;->sensor(Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    .line 89
    if-nez v6, :cond_9

    move-object/from16 v17, v5

    goto :goto_5

    :cond_9
    move-object/from16 v17, v6

    .line 90
    :goto_5
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getWidth()I

    move-result v18

    const/4 v7, 0x2

    mul-int/lit8 v8, v18, 0x2

    .line 92
    if-eqz v4, :cond_b

    .line 93
    if-eqz v17, :cond_a

    invoke-virtual/range {v17 .. v17}, Ljava/lang/Integer;->intValue()I

    move-result v0

    if-lez v0, :cond_a

    invoke-virtual/range {v17 .. v17}, Ljava/lang/Integer;->intValue()I

    move-result v0

    shl-int v7, v9, v3

    if-ge v0, v7, :cond_a

    .line 94
    invoke-virtual/range {v16 .. v16}, Landroid/media/Image$Plane;->getBuffer()Ljava/nio/ByteBuffer;

    move-result-object v0

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getWidth()I

    move-result v7

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v15

    invoke-virtual/range {v16 .. v16}, Landroid/media/Image$Plane;->getRowStride()I

    move-result v9

    invoke-static {v0, v7, v15, v9, v3}, Lcom/prismraw/camera/RawStore;->unpackPacked(Ljava/nio/ByteBuffer;IIII)Ljava/nio/ByteBuffer;

    move-result-object v0

    move v15, v8

    goto :goto_6

    .line 93
    :cond_a
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u6253\u5305 RAW \u767d\u7535\u5e73\u4e0e\u4f20\u611f\u5668\u6570\u636e\u4e0d\u4e00\u81f4"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 96
    :cond_b
    const/16 v3, 0x20

    if-ne v0, v3, :cond_2d

    invoke-virtual/range {v16 .. v16}, Landroid/media/Image$Plane;->getPixelStride()I

    move-result v0

    if-ne v0, v7, :cond_2d

    .line 98
    invoke-virtual/range {v16 .. v16}, Landroid/media/Image$Plane;->getBuffer()Ljava/nio/ByteBuffer;

    move-result-object v0

    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->slice()Ljava/nio/ByteBuffer;

    move-result-object v0

    invoke-virtual/range {v16 .. v16}, Landroid/media/Image$Plane;->getRowStride()I

    move-result v3

    move v15, v3

    .line 100
    :goto_6
    if-lt v15, v8, :cond_2c

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v3

    const/4 v7, 0x1

    sub-int/2addr v3, v7

    move-object v9, v5

    move-object v7, v6

    int-to-long v5, v3

    move-object/from16 v21, v9

    int-to-long v9, v15

    mul-long/2addr v5, v9

    int-to-long v9, v8

    add-long/2addr v5, v9

    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v3

    int-to-long v9, v3

    cmp-long v3, v5, v9

    if-gtz v3, :cond_2c

    .line 102
    if-eqz p8, :cond_d

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v3

    invoke-static {v0, v8, v15, v3}, Lcom/prismraw/camera/RawStore;->emptyRawTail(Ljava/nio/ByteBuffer;III)Z

    move-result v3

    if-nez v3, :cond_c

    goto :goto_7

    .line 103
    :cond_c
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u9ad8\u50cf\u7d20 RAW \u672b\u5c3e\u81f3\u5c11\u56db\u5206\u4e4b\u4e00\u4e3a\u7a7a\uff0c\u672a\u4fdd\u5b58\u4e0d\u5b8c\u6574\u8bfb\u51fa"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 105
    :cond_d
    :goto_7
    invoke-static/range {p1 .. p6}, Lcom/prismraw/camera/SavedRaw;->begin(Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/NdkCaptureSession$Frame;I)Lcom/prismraw/camera/SavedRaw;
    move-result-object v39
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->asReadOnlyBuffer()Ljava/nio/ByteBuffer;

    move-result-object v10

    .line 106
    new-array v9, v8, [B

    new-instance v8, Ljava/util/zip/CRC32;

    invoke-direct {v8}, Ljava/util/zip/CRC32;-><init>()V

    const-string v3, "SHA-256"

    invoke-static {v3}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v6

    .line 107
    const/4 v3, 0x0

    :goto_8
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v5

    if-ge v3, v5, :cond_e

    mul-int v5, v3, v15

    invoke-virtual {v10, v5}, Ljava/nio/ByteBuffer;->position(I)Ljava/nio/ByteBuffer;

    invoke-virtual {v10, v9}, Ljava/nio/ByteBuffer;->get([B)Ljava/nio/ByteBuffer;

    move-object/from16 v5, v39
    invoke-static {v5, v9, v3}, Lcom/prismraw/camera/SavedRaw;->row(Lcom/prismraw/camera/SavedRaw;[BI)V

    invoke-virtual {v8, v9}, Ljava/util/zip/CRC32;->update([B)V

    invoke-virtual {v6, v9}, Ljava/security/MessageDigest;->update([B)V

    add-int/lit8 v3, v3, 0x1

    goto :goto_8

    .line 108
    :cond_e
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "JCam_"

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    new-instance v5, Ljava/text/SimpleDateFormat;

    move-object/from16 p8, v6

    const-string v6, "yyyyMMdd_HHmmss_SSS"

    move-object/from16 v22, v7

    sget-object v7, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v5, v6, v7}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v6, Ljava/util/Date;

    invoke-direct {v6}, Ljava/util/Date;-><init>()V

    invoke-virtual {v5, v6}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, ".dng"

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    .line 109
    new-instance v3, Landroid/content/ContentValues;

    invoke-direct {v3}, Landroid/content/ContentValues;-><init>()V

    const-string v6, "_display_name"

    invoke-virtual {v3, v6, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 110
    const-string v6, "mime_type"

    move-object/from16 v23, v7

    const-string v7, "image/x-adobe-dng"

    invoke-virtual {v3, v6, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 111
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v7, Landroid/os/Environment;->DIRECTORY_DCIM:Ljava/lang/String;

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, "/JCam"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    const-string v7, "relative_path"

    invoke-virtual {v3, v7, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 112
    const/16 v20, 0x1

    invoke-static/range {v20 .. v20}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    const-string v7, "is_pending"

    invoke-virtual {v3, v7, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 113
    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v6

    .line 114
    move-object/from16 v24, v7

    sget-object v7, Landroid/provider/MediaStore$Images$Media;->EXTERNAL_CONTENT_URI:Landroid/net/Uri;

    invoke-virtual {v6, v7, v3}, Landroid/content/ContentResolver;->insert(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;

    move-result-object v7

    .line 115
    if-eqz v7, :cond_2b

    .line 116
    nop

    .line 118
    :try_start_0
    const-string v3, "sensor-"
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_20

    move-object/from16 v25, v6

    :try_start_1
    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getCacheDir()Ljava/io/File;

    move-result-object v6

    invoke-static {v3, v5, v6}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v6
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1f

    .line 119
    nop

    .line 121
    :try_start_2
    new-instance v5, Ljava/io/BufferedOutputStream;

    new-instance v3, Ljava/io/FileOutputStream;

    invoke-direct {v3, v6}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v5, v3}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1d

    .line 122
    if-eqz v11, :cond_11

    .line 123
    if-eqz v17, :cond_10

    .line 124
    :try_start_3
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getWidth()I

    move-result v26

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v27

    .line 125
    invoke-virtual/range {v17 .. v17}, Ljava/lang/Integer;->intValue()I

    move-result v17

    new-instance v28, Ljava/util/Date;

    invoke-direct/range {v28 .. v28}, Ljava/util/Date;-><init>()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 124
    move-object/from16 v3, p4

    move-object/from16 v4, p5

    move-object/from16 v33, v14

    move-object/from16 v32, v21

    move-object v14, v5

    move/from16 v5, v26

    move-object/from16 v35, p8

    move-object/from16 p0, v6

    move-object/from16 v34, v22

    move-object/from16 v11, v25

    move/from16 v6, v27

    move-object/from16 v37, v7

    move-object/from16 v36, v23

    move-object/from16 v38, v24

    move/from16 v7, v17

    move-object/from16 v17, v8

    move/from16 v8, p6

    move-object/from16 v19, v11

    move-object v11, v9

    move-object/from16 v9, v28

    :try_start_4
    invoke-static/range {v3 .. v9}, Lcom/prismraw/camera/NdkBayerDng;->header(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/NdkCaptureSession$Frame;IIIILjava/util/Date;)[B

    move-result-object v3

    invoke-virtual {v14, v3}, Ljava/io/OutputStream;->write([B)V

    .line 126
    const/4 v8, 0x0

    :goto_9
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v3

    if-ge v8, v3, :cond_f

    .line 127
    mul-int v3, v8, v15

    invoke-virtual {v10, v3}, Ljava/nio/ByteBuffer;->position(I)Ljava/nio/ByteBuffer;

    .line 128
    invoke-virtual {v10, v11}, Ljava/nio/ByteBuffer;->get([B)Ljava/nio/ByteBuffer;

    .line 129
    invoke-virtual {v14, v11}, Ljava/io/OutputStream;->write([B)V

    .line 126
    add-int/lit8 v8, v8, 0x1

    goto :goto_9

    :cond_f
    move-object/from16 v4, p1

    goto/16 :goto_c

    .line 121
    :catchall_0
    move-exception v0

    move-object v14, v5

    move-object/from16 p0, v6

    move-object/from16 v37, v7

    move-object/from16 v19, v25

    :goto_a
    move-object/from16 v7, p0

    move-object v1, v0

    move-object/from16 v10, v19

    move-object/from16 v9, v37

    const/4 v2, 0x0

    const/4 v15, 0x0

    goto/16 :goto_2a

    .line 123
    :cond_10
    move-object v14, v5

    move-object/from16 p0, v6

    move-object/from16 v37, v7

    move-object/from16 v19, v25

    new-instance v0, Ljava/io/IOException;

    const-string v1, "Missing NDK RAW white level"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    .line 121
    :catchall_1
    move-exception v0

    goto :goto_a

    .line 131
    :cond_11
    move-object/from16 v35, p8

    move-object/from16 p0, v6

    move-object/from16 v37, v7

    move-object/from16 v17, v8

    move-object/from16 v33, v14

    move-object/from16 v32, v21

    move-object/from16 v34, v22

    move-object/from16 v36, v23

    move-object/from16 v38, v24

    move-object/from16 v19, v25

    move-object v14, v5

    :try_start_5
    new-instance v3, Landroid/hardware/camera2/DngCreator;

    invoke-direct {v3, v1, v2}, Landroid/hardware/camera2/DngCreator;-><init>(Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;)V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1a

    .line 132
    :try_start_6
    invoke-virtual {v3, v12}, Landroid/hardware/camera2/DngCreator;->setOrientation(I)Landroid/hardware/camera2/DngCreator;

    .line 133
    const-string v5, "JCam 11.3: original Camera2 sensor capture; no app pixel processing"

    invoke-virtual {v3, v5}, Landroid/hardware/camera2/DngCreator;->setDescription(Ljava/lang/String;)Landroid/hardware/camera2/DngCreator;
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_17

    .line 134
    if-eqz v4, :cond_12

    :try_start_7
    new-instance v4, Landroid/util/Size;

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getWidth()I

    move-result v5

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v6

    invoke-direct {v4, v5, v6}, Landroid/util/Size;-><init>(II)V

    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->duplicate()Ljava/nio/ByteBuffer;

    move-result-object v29

    const-wide/16 v30, 0x0

    move-object/from16 v26, v3

    move-object/from16 v27, v14

    move-object/from16 v28, v4

    invoke-static/range {v26 .. v31}, Lcom/prismraw/camera/DngGuard;->writeByteBuffer(Landroid/hardware/camera2/DngCreator;Ljava/io/OutputStream;Landroid/util/Size;Ljava/nio/ByteBuffer;J)V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    move-object/from16 v4, p1

    goto :goto_b

    .line 131
    :catchall_2
    move-exception v0

    move-object/from16 v7, p0

    move-object v1, v0

    move-object/from16 v10, v19

    move-object/from16 v9, v37

    const/4 v2, 0x0

    const/4 v15, 0x0

    goto/16 :goto_27

    .line 135
    :cond_12
    move-object/from16 v4, p1

    :try_start_8
    invoke-static {v3, v14, v4}, Lcom/prismraw/camera/DngGuard;->writeImage(Landroid/hardware/camera2/DngCreator;Ljava/io/OutputStream;Landroid/media/Image;)V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_17

    .line 136
    :goto_b
    :try_start_9
    invoke-virtual {v3}, Landroid/hardware/camera2/DngCreator;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_1a

    .line 137
    :goto_c
    :try_start_a
    invoke-virtual {v14}, Ljava/io/OutputStream;->close()V

    .line 138
    invoke-virtual/range {p0 .. p0}, Ljava/io/File;->length()J

    move-result-wide v5
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_16

    .line 139
    const/high16 v3, 0x10000000

    move-object/from16 v7, p0

    :try_start_b
    invoke-static {v7, v3}, Landroid/os/ParcelFileDescriptor;->open(Ljava/io/File;I)Landroid/os/ParcelFileDescriptor;

    move-result-object v3
    :try_end_b
    .catch Ljava/io/IOException; {:try_start_b .. :try_end_b} :catch_2
    .catch Ljava/lang/LinkageError; {:try_start_b .. :try_end_b} :catch_2
    .catchall {:try_start_b .. :try_end_b} :catchall_8

    .line 140
    move-object/from16 v8, v19

    move-object/from16 v9, v37

    :try_start_c
    invoke-virtual {v8, v9, v13}, Landroid/content/ContentResolver;->openFileDescriptor(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;

    move-result-object v10
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 141
    if-eqz v10, :cond_16

    .line 142
    if-eqz p7, :cond_15

    .line 143
    :try_start_d
    invoke-virtual {v3}, Landroid/os/ParcelFileDescriptor;->getFd()I

    move-result v21

    invoke-virtual {v10}, Landroid/os/ParcelFileDescriptor;->getFd()I

    move-result v22

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getWidth()I

    move-result v25

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v26

    move-object/from16 v23, v0

    move/from16 v24, v15

    invoke-static/range {v21 .. v26}, Lcom/prismraw/camera/NativeRaw;->packJxl(IILjava/nio/ByteBuffer;III)V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_4

    .line 144
    nop

    .line 145
    if-eqz v10, :cond_13

    :try_start_e
    invoke-virtual {v10}, Landroid/os/ParcelFileDescriptor;->close()V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_3

    goto :goto_d

    .line 139
    :catchall_3
    move-exception v0

    move-object v11, v0

    const/4 v10, 0x1

    goto :goto_10

    .line 145
    :cond_13
    :goto_d
    if-eqz v3, :cond_14

    :try_start_f
    invoke-virtual {v3}, Landroid/os/ParcelFileDescriptor;->close()V
    :try_end_f
    .catch Ljava/io/IOException; {:try_start_f .. :try_end_f} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_f .. :try_end_f} :catch_0
    .catchall {:try_start_f .. :try_end_f} :catchall_9

    goto :goto_e

    :catch_0
    move-exception v0

    const/4 v10, 0x1

    goto :goto_13

    .line 152
    :cond_14
    :goto_e
    const/4 v0, 0x0

    const/4 v10, 0x1

    const/4 v15, 0x0

    goto/16 :goto_17

    .line 142
    :cond_15
    :try_start_10
    new-instance v0, Ljava/io/IOException;

    const-string v11, "Uncompressed DNG requested"

    invoke-direct {v0, v11}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 141
    :cond_16
    new-instance v0, Ljava/io/IOException;

    const-string v11, "\u65e0\u6cd5\u5199\u5165 DNG"

    invoke-direct {v0, v11}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_4

    .line 139
    :catchall_4
    move-exception v0

    move-object v11, v0

    if-eqz v10, :cond_17

    :try_start_11
    invoke-virtual {v10}, Landroid/os/ParcelFileDescriptor;->close()V
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_5

    goto :goto_f

    :catchall_5
    move-exception v0

    move-object v10, v0

    :try_start_12
    invoke-virtual {v11, v10}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_17
    :goto_f
    throw v11
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_6

    :catchall_6
    move-exception v0

    move-object v11, v0

    const/4 v10, 0x0

    :goto_10
    if-eqz v3, :cond_18

    :try_start_13
    invoke-virtual {v3}, Landroid/os/ParcelFileDescriptor;->close()V
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_7

    goto :goto_11

    :catchall_7
    move-exception v0

    move-object v3, v0

    :try_start_14
    invoke-virtual {v11, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_18
    :goto_11
    throw v11
    :try_end_14
    .catch Ljava/io/IOException; {:try_start_14 .. :try_end_14} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_14 .. :try_end_14} :catch_1
    .catchall {:try_start_14 .. :try_end_14} :catchall_9

    .line 145
    :catch_1
    move-exception v0

    goto :goto_13

    .line 153
    :catchall_8
    move-exception v0

    move-object/from16 v8, v19

    move-object/from16 v9, v37

    :goto_12
    move-object v10, v8

    goto/16 :goto_26

    .line 145
    :catch_2
    move-exception v0

    move-object/from16 v8, v19

    move-object/from16 v9, v37

    const/4 v10, 0x0

    .line 146
    :goto_13
    if-eqz p7, :cond_19

    :try_start_15
    invoke-virtual {v0}, Ljava/lang/Throwable;->toString()Ljava/lang/String;

    move-result-object v0

    goto :goto_14

    .line 153
    :catchall_9
    move-exception v0

    goto :goto_12

    .line 146
    :cond_19
    const/4 v0, 0x0

    .line 147
    :goto_14
    const-string v3, "JCam"

    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    const-string v14, "JPEG XL fallback: "

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v11

    invoke-static {v3, v11}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 148
    new-instance v3, Ljava/io/FileInputStream;

    invoke-direct {v3, v7}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_9

    :try_start_16
    invoke-virtual {v8, v9, v13}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;

    move-result-object v11
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_14

    .line 149
    if-eqz v11, :cond_28

    .line 150
    const/high16 v13, 0x10000

    :try_start_17
    new-array v13, v13, [B

    :goto_15
    invoke-virtual {v3, v13}, Ljava/io/InputStream;->read([B)I

    move-result v14
    :try_end_17
    .catchall {:try_start_17 .. :try_end_17} :catchall_10

    const/4 v15, -0x1

    if-eq v14, v15, :cond_1a

    const/4 v15, 0x0

    :try_start_18
    invoke-virtual {v11, v13, v15, v14}, Ljava/io/OutputStream;->write([BII)V
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_a

    goto :goto_15

    .line 148
    :catchall_a
    move-exception v0

    move-object v1, v0

    move-object v10, v8

    const/4 v2, 0x0

    goto/16 :goto_21

    .line 151
    :cond_1a
    const/4 v15, 0x0

    if-eqz v11, :cond_1b

    :try_start_19
    invoke-virtual {v11}, Ljava/io/OutputStream;->close()V
    :try_end_19
    .catchall {:try_start_19 .. :try_end_19} :catchall_b

    goto :goto_16

    .line 148
    :catchall_b
    move-exception v0

    move-object v1, v0

    move-object v10, v8

    const/4 v2, 0x0

    goto/16 :goto_24

    .line 151
    :cond_1b
    :goto_16
    :try_start_1a
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_f

    .line 153
    :goto_17
    :try_start_1b
    invoke-virtual {v7}, Ljava/io/File;->delete()Z

    .line 154
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "name"

    move-object/from16 v11, v36

    invoke-virtual {v3, v7, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "uri"

    invoke-virtual {v9}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v13

    invoke-virtual {v3, v7, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 155
    const-string v7, "rawCompression"

    if-eqz v10, :cond_1c

    const-string v10, "JPEG XL lossless"
    :try_end_1b
    .catchall {:try_start_1b .. :try_end_1b} :catchall_e

    move-object v13, v10

    move-object v10, v8

    move-object/from16 v8, p5

    goto :goto_18

    :cond_1c
    move-object v10, v8

    move-object/from16 v8, p5

    if-nez v8, :cond_1d

    :try_start_1c
    const-string v13, "Camera2 DNG"

    goto :goto_18

    :cond_1d
    const-string v13, "NDK DNG"

    :goto_18
    invoke-virtual {v3, v7, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v7

    const-string v13, "camera2DngBytes"

    .line 156
    invoke-virtual {v7, v13, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 157
    if-eqz v0, :cond_1e

    const-string v5, "compressionFallback"

    invoke-virtual {v3, v5, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 158
    :cond_1e
    const-string v0, "timestampNs"

    move-object/from16 v5, v33

    invoke-virtual {v3, v0, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "width"

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getWidth()I

    move-result v5

    invoke-virtual {v3, v0, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v0, "height"

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v5

    invoke-virtual {v3, v0, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 159
    const-string v0, "iso"

    if-nez v8, :cond_1f

    sget-object v5, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v5}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v5

    goto :goto_19

    :cond_1f
    iget v5, v8, Lcom/prismraw/camera/NdkCaptureSession$Frame;->iso:I

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    :goto_19
    invoke-virtual {v3, v0, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 160
    const-string v0, "exposureNs"

    if-nez v8, :cond_20

    sget-object v5, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v5}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v5

    goto :goto_1a

    :cond_20
    iget-wide v5, v8, Lcom/prismraw/camera/NdkCaptureSession$Frame;->exposureNs:J

    invoke-static {v5, v6}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v5

    :goto_1a
    invoke-virtual {v3, v0, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 161
    const-string v0, "orientationExif"

    invoke-virtual {v3, v0, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v0, "format"

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getFormat()I

    move-result v4

    invoke-virtual {v3, v0, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 162
    const-string v0, "whiteLevelStatic"

    move-object/from16 v5, v32

    invoke-virtual {v3, v0, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 163
    const-string v0, "whiteLevelDynamic"

    move-object/from16 v5, v34

    invoke-virtual {v3, v0, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 164
    const-string v0, "cfa"

    sget-object v4, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_COLOR_FILTER_ARRANGEMENT:Landroid/hardware/camera2/CameraCharacteristics$Key;

    move-object/from16 v5, p4

    invoke-static {v1, v5, v4}, Lcom/prismraw/camera/RawStore;->sensor(Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v4

    invoke-virtual {v3, v0, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 165
    if-eqz v2, :cond_21

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v4, 0x1f

    if-lt v0, v4, :cond_21

    .line 166
    const-string v0, "rawBinningFactorUsed"

    sget-object v4, Landroid/hardware/camera2/CaptureResult;->SENSOR_RAW_BINNING_FACTOR_USED:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v4}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v4

    invoke-virtual {v3, v0, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 167
    const-string v0, "sensorBinningFactor"

    sget-object v4, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_BINNING_FACTOR:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v4}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v4

    invoke-static {v4}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v0, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 169
    :cond_21
    const-string v0, "blackDynamic"

    if-nez v8, :cond_22

    sget-object v4, Landroid/hardware/camera2/CaptureResult;->SENSOR_DYNAMIC_BLACK_LEVEL:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v4}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, [F

    goto :goto_1b

    :cond_22
    iget-object v4, v8, Lcom/prismraw/camera/NdkCaptureSession$Frame;->blackLevels:[F

    :goto_1b
    invoke-static {v4}, Ljava/util/Arrays;->toString([F)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v0, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 170
    const-string v0, "blackStatic"

    if-eqz v5, :cond_23

    iget-object v4, v5, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    if-nez v4, :cond_23

    invoke-virtual {v5}, Lcom/prismraw/camera/CameraEngine$Lens;->staticBlackLevels()[I

    move-result-object v4

    invoke-static {v4}, Ljava/util/Arrays;->toString([I)Ljava/lang/String;

    move-result-object v4

    goto :goto_1c

    :cond_23
    sget-object v4, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_BLACK_LEVEL_PATTERN:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-static {v1, v5, v4}, Lcom/prismraw/camera/RawStore;->sensor(Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v4

    invoke-static {v4}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    :goto_1c
    invoke-virtual {v3, v0, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 171
    const-string v0, "neutral"

    if-nez v8, :cond_24

    sget-object v4, Landroid/hardware/camera2/CaptureResult;->SENSOR_NEUTRAL_COLOR_POINT:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v4}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [Ljava/lang/Object;

    invoke-static {v2}, Ljava/util/Arrays;->toString([Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    goto :goto_1d

    :cond_24
    iget-object v2, v8, Lcom/prismraw/camera/NdkCaptureSession$Frame;->neutral:[I

    invoke-static {v2}, Ljava/util/Arrays;->toString([I)Ljava/lang/String;

    move-result-object v2

    :goto_1d
    invoke-virtual {v3, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 172
    if-eqz v8, :cond_25

    .line 173
    invoke-static {v3, v8}, Lcom/prismraw/camera/RawStore;->addNdkRawFrameMetadata(Lorg/json/JSONObject;Lcom/prismraw/camera/NdkCaptureSession$Frame;)V

    .line 175
    :cond_25
    const-string v0, "colorTransform1"

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_COLOR_TRANSFORM1:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-static {v1, v5, v2}, Lcom/prismraw/camera/RawStore;->sensor(Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 176
    const-string v0, "colorTransform2"

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_COLOR_TRANSFORM2:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-static {v1, v5, v2}, Lcom/prismraw/camera/RawStore;->sensor(Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 177
    const-string v0, "forwardMatrix1"

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_FORWARD_MATRIX1:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-static {v1, v5, v2}, Lcom/prismraw/camera/RawStore;->sensor(Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 178
    const-string v0, "forwardMatrix2"

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_FORWARD_MATRIX2:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-static {v1, v5, v2}, Lcom/prismraw/camera/RawStore;->sensor(Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraEngine$Lens;Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    invoke-static {v1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v3, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 179
    const-string v0, "rawUnmodified"

    const/4 v1, 0x1

    invoke-virtual {v3, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    const-string v0, "renderedColorSpace"

    sget-object v2, Lorg/json/JSONObject;->NULL:Ljava/lang/Object;

    invoke-virtual {v3, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 180
    const-string v0, "sensorBufferCrc32LE"

    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    const-string v4, "%08x"

    invoke-virtual/range {v17 .. v17}, Ljava/util/zip/CRC32;->getValue()J

    move-result-wide v5

    invoke-static {v5, v6}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v5

    filled-new-array {v5}, [Ljava/lang/Object;

    move-result-object v5

    invoke-static {v2, v4, v5}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 181
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual/range {v35 .. v35}, Ljava/security/MessageDigest;->digest()[B

    move-result-object v2

    array-length v4, v2

    move v8, v15

    :goto_1e
    if-ge v8, v4, :cond_26

    aget-byte v5, v2, v8

    sget-object v6, Ljava/util/Locale;->US:Ljava/util/Locale;

    const-string v7, "%02x"

    and-int/lit16 v5, v5, 0xff

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    filled-new-array {v5}, [Ljava/lang/Object;

    move-result-object v5

    invoke-static {v6, v7, v5}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/lit8 v8, v8, 0x1

    goto :goto_1e

    .line 182
    :cond_26
    const-string v2, "sensorSha256LE"

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "sensorRowStride"

    invoke-virtual/range {v16 .. v16}, Landroid/media/Image$Plane;->getRowStride()I

    move-result v2

    invoke-virtual {v3, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v0, "sensorPixelStride"

    invoke-virtual/range {v16 .. v16}, Landroid/media/Image$Plane;->getPixelStride()I

    move-result v2

    invoke-virtual {v3, v0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 183
    new-instance v0, Landroid/content/ContentValues;

    invoke-direct {v0}, Landroid/content/ContentValues;-><init>()V

    invoke-static {v15}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    move-object/from16 v4, v38

    invoke-virtual {v0, v4, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_d

    .line 184
    const/4 v2, 0x0

    :try_start_1d
    invoke-virtual {v10, v9, v0, v2, v2}, Landroid/content/ContentResolver;->update(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I

    move-result v0
    :try_end_1d
    .catchall {:try_start_1d .. :try_end_1d} :catchall_1e

    if-ne v0, v1, :cond_27

    .line 185
    nop

    .line 186
    :try_start_1e
    new-instance v0, Lcom/prismraw/camera/RawStore$Saved;

    invoke-direct {v0, v9, v11, v3}, Lcom/prismraw/camera/RawStore$Saved;-><init>(Landroid/net/Uri;Ljava/lang/String;Lorg/json/JSONObject;)V
    move-object/from16 v3, v39
    invoke-static {v3, v0}, Lcom/prismraw/camera/SavedRaw;->published(Lcom/prismraw/camera/SavedRaw;Lcom/prismraw/camera/RawStore$Saved;)V
    :try_end_1e
    .catchall {:try_start_1e .. :try_end_1e} :catchall_c

    .line 187
    nop

    .line 186
    return-object v0

    .line 187
    :catchall_c
    move-exception v0

    move v15, v1

    goto/16 :goto_2e

    .line 184
    :cond_27
    :try_start_1f
    new-instance v0, Ljava/io/IOException;

    const-string v1, "DNG \u53d1\u5e03\u5931\u8d25"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_1f
    .catchall {:try_start_1f .. :try_end_1f} :catchall_1e

    .line 187
    :catchall_d
    move-exception v0

    goto :goto_1f

    :catchall_e
    move-exception v0

    move-object v10, v8

    :goto_1f
    const/4 v2, 0x0

    goto/16 :goto_2e

    .line 153
    :catchall_f
    move-exception v0

    move-object v10, v8

    const/4 v2, 0x0

    goto/16 :goto_2c

    .line 148
    :catchall_10
    move-exception v0

    move-object v10, v8

    const/4 v2, 0x0

    const/4 v15, 0x0

    :goto_20
    move-object v1, v0

    goto :goto_21

    .line 149
    :cond_28
    move-object v10, v8

    const/4 v2, 0x0

    const/4 v15, 0x0

    :try_start_20
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u65e0\u6cd5\u4fdd\u5b58\u76f8\u673a\u539f\u59cb\u6587\u4ef6"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_20
    .catchall {:try_start_20 .. :try_end_20} :catchall_11

    .line 148
    :catchall_11
    move-exception v0

    goto :goto_20

    :goto_21
    if-eqz v11, :cond_29

    :try_start_21
    invoke-virtual {v11}, Ljava/io/OutputStream;->close()V
    :try_end_21
    .catchall {:try_start_21 .. :try_end_21} :catchall_12

    goto :goto_22

    :catchall_12
    move-exception v0

    move-object v4, v0

    :try_start_22
    invoke-virtual {v1, v4}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_29
    :goto_22
    throw v1
    :try_end_22
    .catchall {:try_start_22 .. :try_end_22} :catchall_13

    :catchall_13
    move-exception v0

    goto :goto_23

    :catchall_14
    move-exception v0

    move-object v10, v8

    const/4 v2, 0x0

    const/4 v15, 0x0

    :goto_23
    move-object v1, v0

    :goto_24
    :try_start_23
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V
    :try_end_23
    .catchall {:try_start_23 .. :try_end_23} :catchall_15

    goto :goto_25

    :catchall_15
    move-exception v0

    move-object v3, v0

    :try_start_24
    invoke-virtual {v1, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_25
    throw v1
    :try_end_24
    .catchall {:try_start_24 .. :try_end_24} :catchall_1c

    .line 153
    :catchall_16
    move-exception v0

    move-object/from16 v7, p0

    move-object/from16 v10, v19

    move-object/from16 v9, v37

    :goto_26
    const/4 v2, 0x0

    const/4 v15, 0x0

    goto :goto_2c

    .line 131
    :catchall_17
    move-exception v0

    move-object/from16 v7, p0

    move-object/from16 v10, v19

    move-object/from16 v9, v37

    const/4 v2, 0x0

    const/4 v15, 0x0

    move-object v1, v0

    :goto_27
    :try_start_25
    invoke-virtual {v3}, Landroid/hardware/camera2/DngCreator;->close()V
    :try_end_25
    .catchall {:try_start_25 .. :try_end_25} :catchall_18

    goto :goto_28

    :catchall_18
    move-exception v0

    move-object v3, v0

    :try_start_26
    invoke-virtual {v1, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_28
    throw v1
    :try_end_26
    .catchall {:try_start_26 .. :try_end_26} :catchall_19

    .line 121
    :catchall_19
    move-exception v0

    goto :goto_29

    :catchall_1a
    move-exception v0

    move-object/from16 v7, p0

    move-object/from16 v10, v19

    move-object/from16 v9, v37

    const/4 v2, 0x0

    const/4 v15, 0x0

    :goto_29
    move-object v1, v0

    :goto_2a
    :try_start_27
    invoke-virtual {v14}, Ljava/io/OutputStream;->close()V
    :try_end_27
    .catchall {:try_start_27 .. :try_end_27} :catchall_1b

    goto :goto_2b

    :catchall_1b
    move-exception v0

    move-object v3, v0

    :try_start_28
    invoke-virtual {v1, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2b
    throw v1
    :try_end_28
    .catchall {:try_start_28 .. :try_end_28} :catchall_1c

    .line 153
    :catchall_1c
    move-exception v0

    goto :goto_2c

    :catchall_1d
    move-exception v0

    move-object v9, v7

    move-object/from16 v10, v25

    const/4 v2, 0x0

    const/4 v15, 0x0

    move-object v7, v6

    :goto_2c
    :try_start_29
    invoke-virtual {v7}, Ljava/io/File;->delete()Z

    throw v0
    :try_end_29
    .catchall {:try_start_29 .. :try_end_29} :catchall_1e

    .line 187
    :catchall_1e
    move-exception v0

    goto :goto_2e

    :catchall_1f
    move-exception v0

    move-object v9, v7

    move-object/from16 v10, v25

    goto :goto_2d

    :catchall_20
    move-exception v0

    move-object v10, v6

    move-object v9, v7

    :goto_2d
    const/4 v2, 0x0

    const/4 v15, 0x0

    :goto_2e
    if-nez v15, :cond_2a

    invoke-virtual {v10, v9, v2, v2}, Landroid/content/ContentResolver;->delete(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I

    :cond_2a
    throw v0

    .line 115
    :cond_2b
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u65e0\u6cd5\u521b\u5efa DNG \u6587\u4ef6"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 101
    :cond_2c
    new-instance v0, Ljava/io/IOException;

    const-string v1, "RAW \u884c\u957f\u5ea6\u4e0d\u5b8c\u6574"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 97
    :cond_2d
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u4e0d\u652f\u6301\u7684 RAW \u50cf\u7d20\u683c\u5f0f"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 76
    :cond_2e
    new-instance v0, Ljava/io/IOException;

    const-string v1, "RAW \u4e0e\u5143\u6570\u636e\u65f6\u95f4\u6233\u4e0d\u4e00\u81f4"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method static writeBurstFrame(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;I)Lcom/prismraw/camera/RawStore$Saved;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 304
    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "yyyyMMdd_HHmmss_SSS"

    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v0, v1, v2}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v1, Ljava/util/Date;

    invoke-direct {v1}, Ljava/util/Date;-><init>()V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v0

    .line 305
    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    add-int/lit8 v2, p2, 0x1

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    filled-new-array {v0, v2}, [Ljava/lang/Object;

    move-result-object v0

    const-string v2, "JCam_JSR_SF_%s_%02d.dng"

    invoke-static {v1, v2, v0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    .line 306
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v2, Landroid/os/Environment;->DIRECTORY_DCIM:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "/JCam"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {p0, p1, p2, v0, v1}, Lcom/prismraw/camera/RawStore;->writeBurstFrame(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;ILjava/lang/String;Ljava/lang/String;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object p0

    return-object p0
.end method

.method static writeBurstFrame(Landroid/content/Context;Lcom/prismraw/camera/JsrSfBurst;ILjava/lang/String;Ljava/lang/String;)Lcom/prismraw/camera/RawStore$Saved;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 311
    iget-object v0, p1, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    aget-object v0, v0, p2

    .line 312
    iget-object v1, p1, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object v1, v1, p2

    .line 313
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    .line 314
    const-string v3, "name"

    invoke-virtual {v2, v3, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    iget-object v3, p1, Lcom/prismraw/camera/JsrSfBurst;->timestamps:[J

    aget-wide v3, v3, p2

    const-string v5, "timestampNs"

    invoke-virtual {v2, v5, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v2

    iget v3, v0, Lcom/prismraw/camera/JsrSfBurst$Frame;->width:I

    .line 315
    const-string v4, "width"

    invoke-virtual {v2, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "height"

    iget v0, v0, Lcom/prismraw/camera/JsrSfBurst$Frame;->height:I

    invoke-virtual {v2, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    .line 316
    invoke-virtual {v1, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    const-string v3, "exposureNs"

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    .line 317
    invoke-virtual {v1, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    const-string v3, "iso"

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    .line 318
    const-string v2, "rawUnmodified"

    const/4 v3, 0x1

    invoke-virtual {v0, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    .line 319
    invoke-static {v0, v1}, Lcom/prismraw/camera/RawStore;->addRawFrameMetadata(Lorg/json/JSONObject;Landroid/hardware/camera2/CaptureResult;)V

    .line 320
    new-instance v1, Landroid/content/ContentValues;

    invoke-direct {v1}, Landroid/content/ContentValues;-><init>()V

    .line 321
    const-string v2, "_display_name"

    invoke-virtual {v1, v2, p3}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 322
    const-string v2, "mime_type"

    const-string v4, "image/x-adobe-dng"

    invoke-virtual {v1, v2, v4}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 323
    const-string v2, "relative_path"

    invoke-virtual {v1, v2, p4}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 324
    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p4

    const-string v2, "is_pending"

    invoke-virtual {v1, v2, p4}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 325
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    .line 326
    sget-object p4, Landroid/provider/MediaStore$Images$Media;->EXTERNAL_CONTENT_URI:Landroid/net/Uri;

    invoke-virtual {p0, p4, v1}, Landroid/content/ContentResolver;->insert(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;

    move-result-object p4

    .line 327
    if-eqz p4, :cond_5

    .line 328
    nop

    .line 330
    const/4 v4, 0x0

    const/4 v5, 0x0

    :try_start_0
    const-string v6, "uri"

    invoke-virtual {p4}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v0, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 331
    invoke-virtual {p0, p4}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;)Ljava/io/OutputStream;

    move-result-object v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 332
    if-eqz v6, :cond_2

    .line 333
    :try_start_1
    invoke-static {p1, p2, v6}, Lcom/prismraw/camera/RawStore;->writeBurstFrame(Lcom/prismraw/camera/JsrSfBurst;ILjava/io/OutputStream;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 334
    if-eqz v6, :cond_0

    :try_start_2
    invoke-virtual {v6}, Ljava/io/OutputStream;->close()V

    .line 335
    :cond_0
    invoke-virtual {v1}, Landroid/content/ContentValues;->clear()V

    .line 336
    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p1

    invoke-virtual {v1, v2, p1}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 337
    invoke-virtual {p0, p4, v1, v5, v5}, Landroid/content/ContentResolver;->update(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I

    move-result p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    if-ne p1, v3, :cond_1

    .line 338
    nop

    .line 339
    :try_start_3
    new-instance p1, Lcom/prismraw/camera/RawStore$Saved;

    invoke-direct {p1, p4, p3, v0}, Lcom/prismraw/camera/RawStore$Saved;-><init>(Landroid/net/Uri;Ljava/lang/String;Lorg/json/JSONObject;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 341
    nop

    .line 339
    return-object p1

    .line 341
    :catchall_0
    move-exception p1

    goto :goto_2

    .line 337
    :cond_1
    :try_start_4
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u8fde\u62cd\u539f\u7247\u53d1\u5e03\u5931\u8d25"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    .line 331
    :catchall_1
    move-exception p1

    goto :goto_0

    .line 332
    :cond_2
    :try_start_5
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u65e0\u6cd5\u5199\u5165\u8fde\u62cd\u539f\u7247"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    .line 331
    :goto_0
    if-eqz v6, :cond_3

    :try_start_6
    invoke-virtual {v6}, Ljava/io/OutputStream;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    goto :goto_1

    :catchall_2
    move-exception p2

    :try_start_7
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_3
    :goto_1
    throw p1
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    .line 341
    :catchall_3
    move-exception p1

    move v3, v4

    :goto_2
    if-nez v3, :cond_4

    invoke-virtual {p0, p4, v5, v5}, Landroid/content/ContentResolver;->delete(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I

    .line 342
    :cond_4
    throw p1

    .line 327
    :cond_5
    new-instance p0, Ljava/io/IOException;

    const-string p1, "\u65e0\u6cd5\u521b\u5efa\u8fde\u62cd\u539f\u7247"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method static writeBurstFrame(Lcom/prismraw/camera/JsrSfBurst;ILjava/io/OutputStream;)V
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 345
    iget-object v0, p0, Lcom/prismraw/camera/JsrSfBurst;->frames:[Lcom/prismraw/camera/JsrSfBurst$Frame;

    aget-object v0, v0, p1

    .line 346
    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->results:[Landroid/hardware/camera2/CaptureResult;

    aget-object p1, v1, p1

    .line 347
    sget-object v1, Landroid/hardware/camera2/CaptureResult;->SENSOR_DYNAMIC_WHITE_LEVEL:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v1}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    .line 348
    iget v2, v0, Lcom/prismraw/camera/JsrSfBurst$Frame;->format:I

    const/16 v3, 0x25

    if-ne v2, v3, :cond_1

    if-eqz v1, :cond_1

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v2

    if-lez v2, :cond_0

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    const/16 v2, 0x3ff

    if-gt v1, v2, :cond_0

    goto :goto_0

    .line 349
    :cond_0
    new-instance p0, Ljava/io/IOException;

    const-string p1, "RAW10 \u767d\u7535\u5e73\u4e0e\u4f20\u611f\u5668\u6570\u636e\u4e0d\u4e00\u81f4"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 351
    :cond_1
    :goto_0
    new-instance v6, Landroid/hardware/camera2/DngCreator;

    iget-object v1, p0, Lcom/prismraw/camera/JsrSfBurst;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    invoke-direct {v6, v1, p1}, Landroid/hardware/camera2/DngCreator;-><init>(Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;)V

    .line 352
    :try_start_0
    iget p1, p0, Lcom/prismraw/camera/JsrSfBurst;->orientation:I

    invoke-virtual {v6, p1}, Landroid/hardware/camera2/DngCreator;->setOrientation(I)Landroid/hardware/camera2/DngCreator;

    .line 353
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "JCam 11.3: original Camera2 sensor capture for "

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-boolean v4, p0, Lcom/prismraw/camera/JsrSfBurst;->n7:Z

    move p0, v4

    if-eqz p0, :cond_2

    const-string p0, "N7"

    goto :goto_1

    :cond_2
    const-string p0, "JSR-SF"

    :goto_1
    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v6, p0}, Landroid/hardware/camera2/DngCreator;->setDescription(Ljava/lang/String;)Landroid/hardware/camera2/DngCreator;

    .line 354
    new-instance v2, Landroid/util/Size;

    iget p0, v0, Lcom/prismraw/camera/JsrSfBurst$Frame;->width:I

    iget p1, v0, Lcom/prismraw/camera/JsrSfBurst$Frame;->height:I

    invoke-direct {v2, p0, p1}, Landroid/util/Size;-><init>(II)V

    if-eqz v4, :cond_3

    invoke-static {v0}, Lcom/prismraw/camera/N7Job;->unpackFrame(Lcom/prismraw/camera/JsrSfBurst$Frame;)Ljava/nio/ByteBuffer;

    move-result-object v3

    goto :goto_2

    :cond_3
    invoke-virtual {v0}, Lcom/prismraw/camera/JsrSfBurst$Frame;->unpacked()Ljava/nio/ByteBuffer;

    move-result-object v3

    :goto_2
    const-wide/16 v4, 0x0

    move-object v0, v6

    move-object v1, p2

    invoke-static/range {v0 .. v5}, Lcom/prismraw/camera/DngGuard;->writeByteBuffer(Landroid/hardware/camera2/DngCreator;Ljava/io/OutputStream;Landroid/util/Size;Ljava/nio/ByteBuffer;J)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 355
    invoke-virtual {v6}, Landroid/hardware/camera2/DngCreator;->close()V

    .line 356
    return-void

    .line 351
    :catchall_0
    move-exception p0

    :try_start_1
    invoke-virtual {v6}, Landroid/hardware/camera2/DngCreator;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw p0
.end method

.method static writeDualGain(Landroid/content/Context;Landroid/media/Image;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;ILcom/prismraw/camera/DualGainProfile;)Lcom/prismraw/camera/RawStore$Saved;
    .locals 20
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 360
    move-object/from16 v0, p3

    move-object/from16 v1, p4

    move-object/from16 v2, p6

    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SENSOR_TIMESTAMP:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v1, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Long;

    .line 361
    if-eqz v3, :cond_7

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v4

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v6

    cmp-long v4, v4, v6

    if-nez v4, :cond_7

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v4

    invoke-virtual/range {p2 .. p2}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v6

    cmp-long v4, v4, v6

    if-nez v4, :cond_7

    .line 363
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getFormat()I

    move-result v4

    const/16 v5, 0x20

    if-ne v4, v5, :cond_6

    invoke-virtual/range {p2 .. p2}, Landroid/media/Image;->getFormat()I

    move-result v4

    iget v5, v2, Lcom/prismraw/camera/DualGainProfile;->secondFormat:I

    if-ne v4, v5, :cond_6

    .line 364
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getWidth()I

    move-result v4

    invoke-virtual/range {p2 .. p2}, Landroid/media/Image;->getWidth()I

    move-result v5

    if-ne v4, v5, :cond_6

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v4

    invoke-virtual/range {p2 .. p2}, Landroid/media/Image;->getHeight()I

    move-result v5

    if-ne v4, v5, :cond_6

    .line 366
    sget v4, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v5, 0x1f

    if-lt v4, v5, :cond_1

    .line 367
    const/4 v4, 0x1

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    sget-object v5, Landroid/hardware/camera2/CaptureResult;->SENSOR_PIXEL_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v1, v5}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/Integer;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1

    sget-object v4, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    sget-object v5, Landroid/hardware/camera2/CaptureResult;->SENSOR_RAW_BINNING_FACTOR_USED:Landroid/hardware/camera2/CaptureResult$Key;

    .line 368
    invoke-virtual {v1, v5}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_0

    goto :goto_0

    .line 369
    :cond_0
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u53cc\u589e\u76ca\u878d\u5408\u9700\u8981\u6807\u51c6 Bayer \u6392\u5217"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 370
    :cond_1
    :goto_0
    invoke-virtual {v2, v1, v0}, Lcom/prismraw/camera/DualGainProfile;->validate(Landroid/hardware/camera2/CaptureResult;Landroid/hardware/camera2/CameraCharacteristics;)V

    .line 371
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getWidth()I

    move-result v11

    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getHeight()I

    move-result v12

    .line 372
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getPlanes()[Landroid/media/Image$Plane;

    move-result-object v4

    const/4 v13, 0x0

    aget-object v4, v4, v13

    invoke-virtual/range {p2 .. p2}, Landroid/media/Image;->getPlanes()[Landroid/media/Image$Plane;

    move-result-object v5

    aget-object v5, v5, v13

    .line 373
    invoke-virtual {v4}, Landroid/media/Image$Plane;->getPixelStride()I

    move-result v6

    const/4 v7, 0x2

    if-ne v6, v7, :cond_5

    .line 374
    invoke-virtual {v4}, Landroid/media/Image$Plane;->getBuffer()Ljava/nio/ByteBuffer;

    move-result-object v6

    invoke-virtual {v6}, Ljava/nio/ByteBuffer;->slice()Ljava/nio/ByteBuffer;

    move-result-object v6

    .line 375
    invoke-virtual {v4}, Landroid/media/Image$Plane;->getRowStride()I

    move-result v7

    iget v4, v2, Lcom/prismraw/camera/DualGainProfile;->secondFormat:I

    const/16 v8, 0x25

    if-ne v4, v8, :cond_2

    const/16 v4, 0xa

    goto :goto_1

    :cond_2
    const/16 v4, 0xc

    .line 376
    :goto_1
    invoke-virtual {v5}, Landroid/media/Image$Plane;->getBuffer()Ljava/nio/ByteBuffer;

    move-result-object v8

    invoke-virtual {v5}, Landroid/media/Image$Plane;->getRowStride()I

    move-result v5

    invoke-static {v8, v11, v12, v5, v4}, Lcom/prismraw/camera/RawStore;->unpackPacked(Ljava/nio/ByteBuffer;IIII)Ljava/nio/ByteBuffer;

    move-result-object v8

    .line 377
    mul-int/lit8 v9, v11, 0x2

    if-lt v7, v9, :cond_4

    add-int/lit8 v4, v12, -0x1

    int-to-long v4, v4

    int-to-long v14, v7

    mul-long/2addr v4, v14

    int-to-long v14, v9

    add-long/2addr v4, v14

    invoke-virtual {v6}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v10

    int-to-long v14, v10

    cmp-long v4, v4, v14

    if-gtz v4, :cond_4

    .line 379
    invoke-static {v6, v9, v7, v12}, Lcom/prismraw/camera/RawStore;->emptyRawTail(Ljava/nio/ByteBuffer;III)Z

    move-result v4

    if-nez v4, :cond_3

    invoke-static {v8, v9, v9, v12}, Lcom/prismraw/camera/RawStore;->emptyRawTail(Ljava/nio/ByteBuffer;III)Z

    move-result v4

    if-nez v4, :cond_3

    .line 381
    iget-object v10, v2, Lcom/prismraw/camera/DualGainProfile;->calibration:Lcom/prismraw/camera/DualGainFusion$Calibration;

    move-object v4, v6

    move v5, v7

    move-object v6, v8

    move v7, v9

    move v8, v11

    move v9, v12

    invoke-static/range {v4 .. v10}, Lcom/prismraw/camera/DualGainFusion;->fuse(Ljava/nio/ByteBuffer;ILjava/nio/ByteBuffer;IIILcom/prismraw/camera/DualGainFusion$Calibration;)Ljava/nio/ByteBuffer;

    move-result-object v17

    .line 382
    const-string v4, "dual-gain-"

    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getCacheDir()Ljava/io/File;

    move-result-object v5

    const-string v6, ".dng"

    invoke-static {v4, v6, v5}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v4

    .line 384
    :try_start_0
    new-instance v5, Ljava/io/FileOutputStream;

    invoke-direct {v5, v4}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    :try_start_1
    new-instance v7, Landroid/hardware/camera2/DngCreator;

    invoke-direct {v7, v0, v1}, Landroid/hardware/camera2/DngCreator;-><init>(Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 385
    move/from16 v0, p5

    :try_start_2
    invoke-virtual {v7, v0}, Landroid/hardware/camera2/DngCreator;->setOrientation(I)Landroid/hardware/camera2/DngCreator;

    .line 386
    const-string v0, "JCam 11.3 calibrated dual conversion gain linear Bayer RAW"

    invoke-virtual {v7, v0}, Landroid/hardware/camera2/DngCreator;->setDescription(Ljava/lang/String;)Landroid/hardware/camera2/DngCreator;

    .line 387
    new-instance v0, Landroid/util/Size;

    invoke-direct {v0, v11, v12}, Landroid/util/Size;-><init>(II)V

    const-wide/16 v18, 0x0

    move-object v14, v7

    move-object v15, v5

    move-object/from16 v16, v0

    invoke-static/range {v14 .. v19}, Lcom/prismraw/camera/DngGuard;->writeByteBuffer(Landroid/hardware/camera2/DngCreator;Ljava/io/OutputStream;Landroid/util/Size;Ljava/nio/ByteBuffer;J)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 388
    :try_start_3
    invoke-virtual {v7}, Landroid/hardware/camera2/DngCreator;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    :try_start_4
    invoke-virtual {v5}, Ljava/io/OutputStream;->close()V

    .line 389
    const v0, 0xffff

    const/16 v1, 0x1000

    invoke-static {v4, v1, v0}, Lcom/prismraw/camera/LinearBayerDng;->normalize(Ljava/io/File;II)V

    .line 390
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "JCam_DualGain_"

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    new-instance v7, Ljava/text/SimpleDateFormat;

    const-string v8, "yyyyMMdd_HHmmss_SSS"

    sget-object v9, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v7, v8, v9}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v8, Ljava/util/Date;

    invoke-direct {v8}, Ljava/util/Date;-><init>()V

    invoke-virtual {v7, v8}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    .line 391
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "capture"

    const-string v8, "Calibrated dual-gain RAW"

    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    const-string v7, "width"

    .line 392
    invoke-virtual {v6, v7, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v6

    const-string v7, "height"

    invoke-virtual {v6, v7, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v6

    const-string v7, "timestampNs"

    invoke-virtual {v6, v7, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v6, "rawUnmodified"

    .line 393
    invoke-virtual {v3, v6, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v3

    const-string v6, "whiteLevel"

    invoke-virtual {v3, v6, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v3, "blackLevel"

    invoke-virtual {v0, v3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "radiancePerCode"

    iget-object v3, v2, Lcom/prismraw/camera/DualGainProfile;->calibration:Lcom/prismraw/camera/DualGainFusion$Calibration;

    iget v3, v3, Lcom/prismraw/camera/DualGainFusion$Calibration;->radiancePerCode:F

    float-to-double v6, v3

    .line 394
    invoke-virtual {v0, v1, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "calibrationSource"

    iget-object v2, v2, Lcom/prismraw/camera/DualGainProfile;->evidence:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "highFormat"

    .line 395
    invoke-virtual/range {p1 .. p1}, Landroid/media/Image;->getFormat()I

    move-result v2

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "lowFormat"

    invoke-virtual/range {p2 .. p2}, Landroid/media/Image;->getFormat()I

    move-result v2

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "rawCompression"

    const-string v2, "Camera2 uncompressed linear DNG"

    .line 396
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    .line 397
    filled-new-array {v4}, [Ljava/io/File;

    move-result-object v1

    filled-new-array {v5}, [Ljava/lang/String;

    move-result-object v2

    move-object/from16 v3, p0

    invoke-static {v3, v1, v2, v0}, Lcom/prismraw/camera/RawStore;->publishFiles(Landroid/content/Context;[Ljava/io/File;[Ljava/lang/String;Lorg/json/JSONObject;)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_4

    .line 398
    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    .line 397
    return-object v0

    .line 384
    :catchall_0
    move-exception v0

    move-object v1, v0

    :try_start_5
    invoke-virtual {v7}, Landroid/hardware/camera2/DngCreator;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v0

    move-object v2, v0

    :try_start_6
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw v1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    :catchall_2
    move-exception v0

    move-object v1, v0

    :try_start_7
    invoke-virtual {v5}, Ljava/io/OutputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    goto :goto_3

    :catchall_3
    move-exception v0

    move-object v2, v0

    :try_start_8
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw v1
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_4

    .line 398
    :catchall_4
    move-exception v0

    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    throw v0

    .line 380
    :cond_3
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u53cc\u589e\u76ca RAW \u8bfb\u51fa\u4e0d\u5b8c\u6574"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 378
    :cond_4
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u9ad8\u589e\u76ca RAW \u884c\u4e0d\u5b8c\u6574"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 373
    :cond_5
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u9ad8\u589e\u76ca RAW \u50cf\u7d20\u6b65\u957f\u65e0\u6548"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 365
    :cond_6
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u53cc\u589e\u76ca RAW \u51e0\u4f55\u6216\u683c\u5f0f\u4e0d\u5339\u914d"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 362
    :cond_7
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u53cc\u589e\u76ca RAW \u4e0e\u62cd\u6444\u5143\u6570\u636e\u4e0d\u540c\u6b65"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method static writeJpeg(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CaptureResult;)Lcom/prismraw/camera/RawStore$Saved;
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 437
    invoke-virtual {p1}, Landroid/media/Image;->getFormat()I

    move-result p2

    const/16 v0, 0x100

    if-ne p2, v0, :cond_6

    .line 438
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "JCam_Instant_Source_"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    invoke-virtual {p2, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v0, ".jpg"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 439
    new-instance v0, Landroid/content/ContentValues;

    invoke-direct {v0}, Landroid/content/ContentValues;-><init>()V

    const-string v1, "_display_name"

    invoke-virtual {v0, v1, p2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "mime_type"

    const-string v2, "image/jpeg"

    invoke-virtual {v0, v1, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "relative_path"

    const-string v2, "Pictures/JCam/Original/"

    invoke-virtual {v0, v1, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const/4 v1, 0x1

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    const-string v3, "is_pending"

    invoke-virtual {v0, v3, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 440
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    sget-object v2, Landroid/provider/MediaStore$Images$Media;->EXTERNAL_CONTENT_URI:Landroid/net/Uri;

    invoke-virtual {p0, v2, v0}, Landroid/content/ContentResolver;->insert(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;

    move-result-object v2

    if-eqz v2, :cond_5

    .line 441
    const/4 v4, 0x0

    const/4 v5, 0x0

    :try_start_0
    invoke-virtual {p0, v2}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;)Ljava/io/OutputStream;

    move-result-object v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    :try_start_1
    invoke-virtual {p1}, Landroid/media/Image;->getPlanes()[Landroid/media/Image$Plane;

    move-result-object v7

    aget-object v7, v7, v5

    invoke-virtual {v7}, Landroid/media/Image$Plane;->getBuffer()Ljava/nio/ByteBuffer;

    move-result-object v7

    const/high16 v8, 0x10000

    new-array v9, v8, [B

    :goto_0
    invoke-virtual {v7}, Ljava/nio/ByteBuffer;->hasRemaining()Z

    move-result v10

    if-eqz v10, :cond_0

    invoke-virtual {v7}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v10

    invoke-static {v10, v8}, Ljava/lang/Math;->min(II)I

    move-result v10

    invoke-virtual {v7, v9, v5, v10}, Ljava/nio/ByteBuffer;->get([BII)Ljava/nio/ByteBuffer;

    invoke-virtual {v6, v9, v5, v10}, Ljava/io/OutputStream;->write([BII)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_0

    :cond_0
    if-eqz v6, :cond_1

    :try_start_2
    invoke-virtual {v6}, Ljava/io/OutputStream;->close()V

    .line 442
    :cond_1
    invoke-virtual {v0}, Landroid/content/ContentValues;->clear()V

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    invoke-virtual {v0, v3, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    invoke-virtual {p0, v2, v0, v4, v4}, Landroid/content/ContentResolver;->update(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I

    move-result v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    if-ne v0, v1, :cond_2

    .line 443
    :try_start_3
    new-instance v0, Lcom/prismraw/camera/RawStore$Saved;

    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v5, "uri"

    invoke-virtual {v2}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "capture"

    const-string v6, "Camera2 JPEG for Instant"

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "width"

    invoke-virtual {p1}, Landroid/media/Image;->getWidth()I

    move-result v6

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "height"

    invoke-virtual {p1}, Landroid/media/Image;->getHeight()I

    move-result v6

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "timestampNs"

    invoke-virtual {p1}, Landroid/media/Image;->getTimestamp()J

    move-result-wide v6

    invoke-virtual {v3, v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    invoke-direct {v0, v2, p2, p1}, Lcom/prismraw/camera/RawStore$Saved;-><init>(Landroid/net/Uri;Ljava/lang/String;Lorg/json/JSONObject;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 444
    nop

    .line 443
    return-object v0

    .line 444
    :catchall_0
    move-exception p1

    goto :goto_2

    .line 442
    :cond_2
    :try_start_4
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u539f\u56fe\u53d1\u5e03\u5931\u8d25"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    .line 441
    :catchall_1
    move-exception p1

    if-eqz v6, :cond_3

    :try_start_5
    invoke-virtual {v6}, Ljava/io/OutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    goto :goto_1

    :catchall_2
    move-exception p2

    :try_start_6
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_3
    :goto_1
    throw p1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    .line 444
    :catchall_3
    move-exception p1

    move v1, v5

    :goto_2
    if-nez v1, :cond_4

    invoke-virtual {p0, v2, v4, v4}, Landroid/content/ContentResolver;->delete(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I

    :cond_4
    throw p1

    .line 440
    :cond_5
    new-instance p0, Ljava/io/IOException;

    const-string p1, "\u65e0\u6cd5\u4fdd\u5b58\u4e00\u77ac\u539f\u56fe"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 437
    :cond_6
    new-instance p0, Ljava/io/IOException;

    const-string p1, "\u4e0d\u662f\u76f8\u673a JPEG"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method static writeNdk(Landroid/content/Context;Landroid/media/Image;Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/NdkCaptureSession$Frame;I)Lcom/prismraw/camera/RawStore$Saved;
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 69
    const/4 v7, 0x1

    const/4 v8, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    move-object v0, p0

    move-object v1, p1

    move-object v4, p2

    move-object v5, p3

    move v6, p4

    invoke-static/range {v0 .. v8}, Lcom/prismraw/camera/RawStore;->write(Landroid/content/Context;Landroid/media/Image;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CaptureResult;Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/NdkCaptureSession$Frame;IZZ)Lcom/prismraw/camera/RawStore$Saved;

    move-result-object p0

    return-object p0
.end method
