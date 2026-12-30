.class Lcom/prismraw/camera/CameraEngine$5;
.super Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;
.source "CameraEngine.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/prismraw/camera/CameraEngine;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/prismraw/camera/CameraEngine;


# direct methods
.method constructor <init>(Lcom/prismraw/camera/CameraEngine;)V
    .locals 0

    .line 1009
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-direct {p0}, Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;-><init>()V

    return-void
.end method


# virtual methods
.method synthetic lambda$onCaptureCompleted$0$com-prismraw-camera-CameraEngine$5(JZZI)V
    .locals 6

    .line 1060
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    move-wide v1, p1

    move v3, p3

    move v4, p4

    move v5, p5

    invoke-static/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine;->access$6600(Lcom/prismraw/camera/CameraEngine;JZZI)V

    return-void
.end method

.method synthetic lambda$onCaptureCompleted$1$com-prismraw-camera-CameraEngine$5(IJF)V
    .locals 1

    .line 1069
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$6500(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$Listener;

    move-result-object v0

    invoke-interface {v0, p1, p2, p3, p4}, Lcom/prismraw/camera/CameraEngine$Listener;->observed(IJF)V

    return-void
.end method

.method public onCaptureCompleted(Landroid/hardware/camera2/CameraCaptureSession;Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/TotalCaptureResult;)V
    .locals 15

    .line 1016
    move-object v7, p0

    move-object/from16 v0, p2

    move-object/from16 v1, p3

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v2}, Lcom/prismraw/camera/CameraEngine;->access$2600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession;

    move-result-object v2

    move-object/from16 v3, p1

    if-eq v3, v2, :cond_0

    return-void

    .line 1017
    :cond_0
    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v2, v1}, Lcom/prismraw/camera/CameraEngine;->access$3900(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/CaptureResult;

    move-result-object v2

    .line 1018
    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v3}, Lcom/prismraw/camera/CameraEngine;->access$1700(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v3

    const/4 v4, 0x0

    if-eqz v3, :cond_1

    if-nez v2, :cond_1

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0, v4}, Lcom/prismraw/camera/CameraEngine;->access$4002(Lcom/prismraw/camera/CameraEngine;Z)Z

    return-void

    .line 1019
    :cond_1
    if-nez v2, :cond_2

    move-object v2, v1

    .line 1020
    :cond_2
    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;
    invoke-static {v3, v0, v2}, Lcom/prismraw/camera/CameraPower;->observe(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CaptureResult;)V

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v3}, Lcom/prismraw/camera/CameraEngine;->access$4100(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/RawViewfinder;

    move-result-object v3

    if-eqz v3, :cond_3

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v3}, Lcom/prismraw/camera/CameraEngine;->access$900(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v3

    if-nez v3, :cond_3

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v3}, Lcom/prismraw/camera/CameraEngine;->access$1600(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v3

    if-eqz v3, :cond_3

    .line 1021
    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v3, v2}, Lcom/prismraw/camera/CameraEngine;->access$4202(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureResult;)Landroid/hardware/camera2/CaptureResult;

    .line 1022
    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v3}, Lcom/prismraw/camera/CameraEngine;->access$4300(Lcom/prismraw/camera/CameraEngine;)V

    .line 1024
    :cond_3
    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SCALER_CROP_REGION:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Landroid/graphics/Rect;

    .line 1025
    if-eqz v3, :cond_4

    invoke-virtual {v3}, Landroid/graphics/Rect;->isEmpty()Z

    move-result v5

    if-nez v5, :cond_4

    iget-object v5, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v5, v3}, Lcom/prismraw/camera/CameraEngine;->access$4402(Lcom/prismraw/camera/CameraEngine;Landroid/graphics/Rect;)Landroid/graphics/Rect;

    .line 1026
    :cond_4
    sget-object v3, Landroid/hardware/camera2/CaptureResult;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Integer;

    sget-object v5, Landroid/hardware/camera2/CaptureResult;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v5}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/Long;

    sget-object v6, Landroid/hardware/camera2/CaptureResult;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v6}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/Float;

    .line 1027
    iget-object v8, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    iget-boolean v8, v8, Lcom/prismraw/camera/CameraEngine;->jpegMode:Z

    if-eqz v8, :cond_5

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v8

    iget-object v10, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v10}, Lcom/prismraw/camera/CameraEngine;->access$4500(Lcom/prismraw/camera/CameraEngine;)J

    move-result-wide v10

    sub-long/2addr v8, v10

    const-wide/16 v10, 0x7d0

    cmp-long v8, v8, v10

    if-lez v8, :cond_5

    iget-object v8, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v9

    invoke-static {v8, v9, v10}, Lcom/prismraw/camera/CameraEngine;->access$4502(Lcom/prismraw/camera/CameraEngine;J)J

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "PREVIEW iso="

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, " exposureNs="

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, " requested5000K="

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    iget-object v9, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    iget-boolean v9, v9, Lcom/prismraw/camera/CameraEngine;->instant5000K:Z

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, " awb="

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    sget-object v9, Landroid/hardware/camera2/CaptureResult;->CONTROL_AWB_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v9}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v9

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, " gains="

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    sget-object v9, Landroid/hardware/camera2/CaptureResult;->COLOR_CORRECTION_GAINS:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v9}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v9

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    const-string v9, "JCamExposure"

    invoke-static {v9, v8}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1028
    :cond_5
    sget-object v8, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-virtual {v0, v8}, Landroid/hardware/camera2/CaptureRequest;->get(Landroid/hardware/camera2/CaptureRequest$Key;)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Ljava/lang/Integer;

    .line 1029
    sget-object v9, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_EXPOSURE_COMPENSATION:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-virtual {v0, v9}, Landroid/hardware/camera2/CaptureRequest;->get(Landroid/hardware/camera2/CaptureRequest$Key;)Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Ljava/lang/Integer;

    .line 1030
    iget-object v10, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v10}, Lcom/prismraw/camera/CameraEngine;->access$4600(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v10

    const/4 v11, 0x1

    if-nez v10, :cond_9

    if-eqz v8, :cond_6

    invoke-virtual {v8}, Ljava/lang/Integer;->intValue()I

    move-result v8

    if-ne v8, v11, :cond_8

    .line 1031
    :cond_6
    if-nez v9, :cond_7

    move v8, v4

    goto :goto_0

    :cond_7
    invoke-virtual {v9}, Ljava/lang/Integer;->intValue()I

    move-result v8

    :goto_0
    iget-object v9, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v9}, Lcom/prismraw/camera/CameraEngine;->access$4700(Lcom/prismraw/camera/CameraEngine;)I

    move-result v9

    if-ne v8, v9, :cond_8

    goto :goto_1

    :cond_8
    move v8, v4

    goto :goto_2

    :cond_9
    :goto_1
    move v8, v11

    .line 1032
    :goto_2
    const-wide/16 v9, 0x0

    if-eqz v8, :cond_d

    .line 1033
    iget-object v12, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    if-eqz v3, :cond_a

    invoke-virtual {v3}, Ljava/lang/Integer;->intValue()I

    move-result v13

    if-lez v13, :cond_a

    if-eqz v5, :cond_a

    invoke-virtual {v5}, Ljava/lang/Long;->longValue()J

    move-result-wide v13

    cmp-long v13, v13, v9

    if-lez v13, :cond_a

    move v13, v11

    goto :goto_3

    :cond_a
    move v13, v4

    :goto_3
    invoke-static {v12, v13}, Lcom/prismraw/camera/CameraEngine;->access$4002(Lcom/prismraw/camera/CameraEngine;Z)Z

    .line 1034
    if-eqz v3, :cond_b

    iget-object v12, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {v3}, Ljava/lang/Integer;->intValue()I

    move-result v3

    invoke-static {v12, v3}, Lcom/prismraw/camera/CameraEngine;->access$4802(Lcom/prismraw/camera/CameraEngine;I)I

    .line 1035
    :cond_b
    if-eqz v5, :cond_c

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {v5}, Ljava/lang/Long;->longValue()J

    move-result-wide v12

    invoke-static {v3, v12, v13}, Lcom/prismraw/camera/CameraEngine;->access$4902(Lcom/prismraw/camera/CameraEngine;J)J

    .line 1036
    :cond_c
    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v2}, Lcom/prismraw/camera/CameraEngine;->access$5100(Landroid/hardware/camera2/CaptureResult;)I

    move-result v5

    invoke-static {v3, v5}, Lcom/prismraw/camera/CameraEngine;->access$5002(Lcom/prismraw/camera/CameraEngine;I)I

    .line 1038
    :cond_d
    if-eqz v6, :cond_e

    iget-object v3, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-virtual {v6}, Ljava/lang/Float;->floatValue()F

    move-result v5

    invoke-static {v3, v5}, Lcom/prismraw/camera/CameraEngine;->access$5202(Lcom/prismraw/camera/CameraEngine;F)F

    .line 1039
    :cond_e
    sget-object v3, Landroid/hardware/camera2/CaptureResult;->LENS_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v3}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Integer;

    .line 1040
    if-nez v3, :cond_f

    sget-object v3, Landroid/hardware/camera2/CaptureResult;->LENS_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v1, v3}, Landroid/hardware/camera2/TotalCaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Integer;

    .line 1041
    :cond_f
    iget-object v5, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v5}, Lcom/prismraw/camera/CameraEngine;->access$5300(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$FocusHold;

    move-result-object v5

    if-eqz v5, :cond_10

    invoke-virtual/range {p2 .. p2}, Landroid/hardware/camera2/CaptureRequest;->getTag()Ljava/lang/Object;

    move-result-object v5

    iget-object v12, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v12}, Lcom/prismraw/camera/CameraEngine;->access$5300(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$FocusHold;

    move-result-object v12

    if-ne v5, v12, :cond_10

    iget-object v5, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v5, v2, v6, v3}, Lcom/prismraw/camera/CameraEngine;->access$5400(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureResult;Ljava/lang/Float;Ljava/lang/Integer;)V

    .line 1042
    :cond_10
    iget-object v5, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v5}, Lcom/prismraw/camera/CameraEngine;->access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;

    move-result-object v5

    if-eqz v5, :cond_13

    iget-object v5, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v5}, Lcom/prismraw/camera/CameraEngine;->access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;

    move-result-object v5

    iget-boolean v5, v5, Lcom/prismraw/camera/CameraEngine$TapFocus;->scanning:Z

    if-eqz v5, :cond_13

    invoke-virtual/range {p2 .. p2}, Landroid/hardware/camera2/CaptureRequest;->getTag()Ljava/lang/Object;

    move-result-object v0

    iget-object v5, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v5}, Lcom/prismraw/camera/CameraEngine;->access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;

    move-result-object v5

    if-ne v0, v5, :cond_13

    invoke-virtual/range {p3 .. p3}, Landroid/hardware/camera2/TotalCaptureResult;->getFrameNumber()J

    move-result-wide v5

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;

    move-result-object v0

    iget-wide v12, v0, Lcom/prismraw/camera/CameraEngine$TapFocus;->triggerFrame:J

    cmp-long v0, v5, v12

    if-ltz v0, :cond_13

    .line 1043
    sget-object v0, Landroid/hardware/camera2/CaptureResult;->CONTROL_AF_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v2, v0}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 1044
    if-nez v0, :cond_11

    sget-object v0, Landroid/hardware/camera2/CaptureResult;->CONTROL_AF_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {v1, v0}, Landroid/hardware/camera2/TotalCaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 1045
    :cond_11
    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v1}, Lcom/prismraw/camera/CameraEngine;->access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;

    move-result-object v1

    iput-object v0, v1, Lcom/prismraw/camera/CameraEngine$TapFocus;->lastState:Ljava/lang/Integer;

    .line 1046
    const/4 v1, 0x4

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-static {v0, v1}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_12

    .line 1047
    invoke-static {v11}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-static {v3, v1}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_12

    .line 1048
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0, v11}, Lcom/prismraw/camera/CameraEngine;->access$5500(Lcom/prismraw/camera/CameraEngine;Z)V

    goto :goto_4

    .line 1049
    :cond_12
    const/4 v1, 0x5

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-static {v0, v1}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_13

    .line 1050
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0, v4}, Lcom/prismraw/camera/CameraEngine;->access$5500(Lcom/prismraw/camera/CameraEngine;Z)V

    .line 1053
    :cond_13
    :goto_4
    if-nez v8, :cond_14

    return-void

    .line 1054
    :cond_14
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$4000(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v0

    if-eqz v0, :cond_15

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$5600(Lcom/prismraw/camera/CameraEngine;)J

    move-result-wide v0

    cmp-long v0, v0, v9

    if-eqz v0, :cond_15

    .line 1055
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$5600(Lcom/prismraw/camera/CameraEngine;)J

    move-result-wide v2

    .line 1056
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0, v9, v10}, Lcom/prismraw/camera/CameraEngine;->access$5602(Lcom/prismraw/camera/CameraEngine;J)J

    .line 1057
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$3600(Lcom/prismraw/camera/CameraEngine;)Landroid/os/Handler;

    move-result-object v0

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v1}, Lcom/prismraw/camera/CameraEngine;->access$5700(Lcom/prismraw/camera/CameraEngine;)Ljava/lang/Runnable;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 1058
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$5800(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v4

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$5900(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v5

    .line 1059
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$6000(Lcom/prismraw/camera/CameraEngine;)I

    move-result v6

    .line 1060
    iget-object v8, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    new-instance v9, Lcom/prismraw/camera/CameraEngine$5$$ExternalSyntheticLambda0;

    move-object v0, v9

    move-object v1, p0

    invoke-direct/range {v0 .. v6}, Lcom/prismraw/camera/CameraEngine$5$$ExternalSyntheticLambda0;-><init>(Lcom/prismraw/camera/CameraEngine$5;JZZI)V

    invoke-static {v8, v9}, Lcom/prismraw/camera/CameraEngine;->access$6100(Lcom/prismraw/camera/CameraEngine;Ljava/lang/Runnable;)V

    .line 1062
    :cond_15
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    iget-object v2, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v2}, Lcom/prismraw/camera/CameraEngine;->access$6200(Lcom/prismraw/camera/CameraEngine;)J

    move-result-wide v2

    sub-long/2addr v0, v2

    const-wide/16 v2, 0xfa

    cmp-long v0, v0, v2

    if-lez v0, :cond_19

    .line 1063
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    invoke-static {v0, v1, v2}, Lcom/prismraw/camera/CameraEngine;->access$6202(Lcom/prismraw/camera/CameraEngine;J)J

    .line 1065
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$4600(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v0

    if-nez v0, :cond_16

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$4000(Lcom/prismraw/camera/CameraEngine;)Z

    move-result v0

    if-eqz v0, :cond_16

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$1400(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$Lens;

    move-result-object v0

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    if-eqz v0, :cond_16

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$6300(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/AutoExposure;

    move-result-object v0

    goto :goto_5

    :cond_16
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;
    invoke-static {v0}, Lcom/prismraw/camera/LiveExposure;->manualTarget(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/AutoExposure;
    move-result-object v0

    .line 1066
    :goto_5
    if-nez v0, :cond_17

    iget-object v1, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v1}, Lcom/prismraw/camera/CameraEngine;->access$4800(Lcom/prismraw/camera/CameraEngine;)I

    move-result v1

    goto :goto_6

    :cond_17
    iget v1, v0, Lcom/prismraw/camera/AutoExposure;->iso:I

    :goto_6
    move v2, v1

    .line 1067
    if-nez v0, :cond_18

    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$4900(Lcom/prismraw/camera/CameraEngine;)J

    move-result-wide v0

    goto :goto_7

    :cond_18
    iget-wide v0, v0, Lcom/prismraw/camera/AutoExposure;->shutterNs:J

    :goto_7
    move-wide v3, v0

    .line 1068
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$5200(Lcom/prismraw/camera/CameraEngine;)F

    move-result v5

    .line 1069
    iget-object v0, v7, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$6400(Lcom/prismraw/camera/CameraEngine;)Landroid/os/Handler;

    move-result-object v6

    new-instance v8, Lcom/prismraw/camera/CameraEngine$5$$ExternalSyntheticLambda1;

    move-object v0, v8

    move-object v1, p0

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/CameraEngine$5$$ExternalSyntheticLambda1;-><init>(Lcom/prismraw/camera/CameraEngine$5;IJF)V

    invoke-virtual {v6, v8}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 1071
    :cond_19
    return-void
.end method

.method public onCaptureStarted(Landroid/hardware/camera2/CameraCaptureSession;Landroid/hardware/camera2/CaptureRequest;JJ)V
    .locals 0

    .line 1011
    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p3}, Lcom/prismraw/camera/CameraEngine;->access$2600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession;

    move-result-object p3

    if-ne p1, p3, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;

    move-result-object p1

    if-eqz p1, :cond_0

    invoke-virtual {p2}, Landroid/hardware/camera2/CaptureRequest;->getTag()Ljava/lang/Object;

    move-result-object p1

    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p3}, Lcom/prismraw/camera/CameraEngine;->access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;

    move-result-object p3

    if-ne p1, p3, :cond_0

    sget-object p1, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 1012
    invoke-virtual {p2, p1}, Landroid/hardware/camera2/CaptureRequest;->get(Landroid/hardware/camera2/CaptureRequest$Key;)Ljava/lang/Object;

    move-result-object p1

    const/4 p2, 0x1

    invoke-static {p2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p2

    invoke-static {p1, p2}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 1013
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$5;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$3800(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$TapFocus;

    move-result-object p1

    iput-wide p5, p1, Lcom/prismraw/camera/CameraEngine$TapFocus;->triggerFrame:J

    .line 1014
    :cond_0
    return-void
.end method
