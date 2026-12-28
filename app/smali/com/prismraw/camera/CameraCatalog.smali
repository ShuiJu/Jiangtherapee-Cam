.class final Lcom/prismraw/camera/CameraCatalog;
.super Ljava/lang/Object;
.source "CameraCatalog.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/prismraw/camera/CameraCatalog$Stream;,
        Lcom/prismraw/camera/CameraCatalog$Output;
    }
.end annotation


# direct methods
.method public static synthetic $r8$lambda$6GKBuJuD2RpIqJpcYtKi07AJzI8(Landroid/util/Size;)J
    .locals 2

    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v0

    return-wide v0
.end method

.method constructor <init>()V
    .locals 0

    .line 15
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$000(Landroid/util/Size;)J
    .locals 2

    .line 15
    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v0

    return-wide v0
.end method

.method private static add(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;ZLcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/Map;Lorg/json/JSONArray;)V
    .locals 30
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Landroid/hardware/camera2/CameraCharacteristics;",
            "Landroid/hardware/camera2/CameraCharacteristics;",
            "Z",
            "Lcom/prismraw/camera/CameraNdkCatalog$Entry;",
            "Lcom/prismraw/camera/CameraNdkCatalog$Entry;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;",
            "Lorg/json/JSONArray;",
            ")V"
        }
    .end annotation

    .line 384
    move-object/from16 v12, p0

    move-object/from16 v13, p1

    move-object/from16 v0, p2

    move-object/from16 v14, p3

    move-object/from16 v9, p5

    move-object/from16 v15, p8

    const-string v11, "/"

    const/4 v10, 0x0

    :try_start_0
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    .line 385
    if-nez v1, :cond_0

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v14, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_4
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_4

    :cond_0
    move-object v8, v1

    .line 386
    if-eqz v8, :cond_1f

    :try_start_1
    invoke-virtual {v8}, Ljava/lang/Integer;->intValue()I

    move-result v1
    :try_end_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_1
    .catch Lorg/json/JSONException; {:try_start_1 .. :try_end_1} :catch_1

    const/4 v7, 0x1

    if-eq v1, v7, :cond_1

    :try_start_2
    invoke-virtual {v8}, Ljava/lang/Integer;->intValue()I

    move-result v1
    :try_end_2
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_2} :catch_4
    .catch Lorg/json/JSONException; {:try_start_2 .. :try_end_2} :catch_4

    if-eqz v1, :cond_1

    move-object v2, v15

    goto/16 :goto_f

    .line 390
    :cond_1
    :try_start_3
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_COLOR_FILTER_ARRANGEMENT:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    move-object v6, v1

    check-cast v6, Ljava/lang/Integer;

    .line 391
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    move-object v5, v1

    check-cast v5, Landroid/hardware/camera2/params/StreamConfigurationMap;

    .line 392
    if-eqz v6, :cond_1e

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v1

    if-ltz v1, :cond_1e

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v1
    :try_end_3
    .catch Ljava/lang/RuntimeException; {:try_start_3 .. :try_end_3} :catch_1
    .catch Lorg/json/JSONException; {:try_start_3 .. :try_end_3} :catch_1

    const/4 v4, 0x3

    if-le v1, v4, :cond_2

    move-object v1, v5

    move-object v2, v15

    goto/16 :goto_e

    .line 396
    :cond_2
    if-nez v5, :cond_3

    .line 397
    :try_start_4
    const-string v0, "missing_stream_map"

    invoke-static {v15, v12, v13, v0, v10}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V
    :try_end_4
    .catch Ljava/lang/RuntimeException; {:try_start_4 .. :try_end_4} :catch_4
    .catch Lorg/json/JSONException; {:try_start_4 .. :try_end_4} :catch_4

    .line 398
    return-void

    .line 400
    :cond_3
    :try_start_5
    const-class v1, Landroid/graphics/SurfaceTexture;

    invoke-virtual {v5, v1}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(Ljava/lang/Class;)[Landroid/util/Size;

    move-result-object v1
    :try_end_5
    .catch Ljava/lang/RuntimeException; {:try_start_5 .. :try_end_5} :catch_1
    .catch Lorg/json/JSONException; {:try_start_5 .. :try_end_5} :catch_1

    .line 401
    if-eqz v1, :cond_4

    :try_start_6
    array-length v2, v1
    :try_end_6
    .catch Ljava/lang/RuntimeException; {:try_start_6 .. :try_end_6} :catch_4
    .catch Lorg/json/JSONException; {:try_start_6 .. :try_end_6} :catch_4

    if-nez v2, :cond_5

    :cond_4
    :try_start_7
    invoke-virtual/range {p0 .. p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2
    :try_end_7
    .catch Ljava/lang/RuntimeException; {:try_start_7 .. :try_end_7} :catch_1
    .catch Lorg/json/JSONException; {:try_start_7 .. :try_end_7} :catch_1

    if-nez v2, :cond_5

    .line 402
    :try_start_8
    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v14, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/hardware/camera2/params/StreamConfigurationMap;

    .line 403
    if-eqz v2, :cond_5

    const-class v1, Landroid/graphics/SurfaceTexture;

    invoke-virtual {v2, v1}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(Ljava/lang/Class;)[Landroid/util/Size;

    move-result-object v1

    .line 405
    :cond_5
    const/4 v3, 0x0

    if-nez v1, :cond_6

    new-array v1, v3, [Landroid/util/Size;

    :cond_6
    move-object v2, v1

    .line 406
    const/16 v1, 0x23

    if-eqz v9, :cond_7

    invoke-virtual {v9, v1}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputSizes(I)[Landroid/util/Size;

    move-result-object v1
    :try_end_8
    .catch Ljava/lang/RuntimeException; {:try_start_8 .. :try_end_8} :catch_4
    .catch Lorg/json/JSONException; {:try_start_8 .. :try_end_8} :catch_4

    goto :goto_0

    .line 407
    :cond_7
    :try_start_9
    invoke-static {v5, v1, v3}, Lcom/prismraw/camera/CameraCatalog;->sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;

    move-result-object v1

    .line 409
    :goto_0
    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I
    :try_end_9
    .catch Ljava/lang/RuntimeException; {:try_start_9 .. :try_end_9} :catch_1
    .catch Lorg/json/JSONException; {:try_start_9 .. :try_end_9} :catch_1

    const/16 v7, 0x1f

    if-lt v3, v7, :cond_8

    :try_start_a
    invoke-virtual/range {p3 .. p3}, Landroid/hardware/camera2/CameraCharacteristics;->getAvailableCaptureRequestKeys()Ljava/util/List;

    move-result-object v3

    sget-object v7, Landroid/hardware/camera2/CaptureRequest;->SENSOR_PIXEL_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-interface {v3, v7}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_8

    .line 410
    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP_MAXIMUM_RESOLUTION:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v3}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Landroid/hardware/camera2/params/StreamConfigurationMap;
    :try_end_a
    .catch Ljava/lang/RuntimeException; {:try_start_a .. :try_end_a} :catch_4
    .catch Lorg/json/JSONException; {:try_start_a .. :try_end_a} :catch_4

    move-object/from16 v18, v3

    goto :goto_1

    :cond_8
    move-object/from16 v18, v10

    .line 411
    :goto_1
    :try_start_b
    new-instance v7, Ljava/util/ArrayList;

    invoke-direct {v7}, Ljava/util/ArrayList;-><init>()V

    .line 412
    invoke-virtual/range {p2 .. p2}, Landroid/hardware/camera2/CameraCharacteristics;->getAvailableCaptureResultKeys()Ljava/util/List;

    move-result-object v3

    sget-object v10, Landroid/hardware/camera2/CaptureResult;->SENSOR_DYNAMIC_WHITE_LEVEL:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-interface {v3, v10}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v10

    .line 413
    const/16 v3, 0x25

    const/16 v4, 0x20

    move-object/from16 v20, v1

    const/16 v1, 0x26

    filled-new-array {v4, v1, v3}, [I

    move-result-object v21

    const/4 v1, 0x0

    :goto_2
    const/4 v3, 0x3

    if-ge v1, v3, :cond_11

    aget v4, v21, v1

    .line 414
    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_WHITE_LEVEL:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v3}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Integer;

    .line 415
    move-object/from16 v24, v6

    const/16 v6, 0x20

    if-eq v4, v6, :cond_f

    if-eqz v3, :cond_a

    .line 416
    invoke-virtual {v3}, Ljava/lang/Integer;->intValue()I

    move-result v19

    if-lez v19, :cond_a

    invoke-virtual {v3}, Ljava/lang/Integer;->intValue()I

    move-result v3

    const/16 v6, 0x25

    if-ne v4, v6, :cond_9

    const/16 v22, 0x400

    goto :goto_3

    :cond_9
    const/16 v22, 0x1000

    :goto_3
    move/from16 v6, v22

    if-lt v3, v6, :cond_b

    :cond_a
    if-eqz v10, :cond_e

    :cond_b
    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_BLACK_LEVEL_PATTERN:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 417
    invoke-virtual {v0, v3}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v3

    if-eqz v3, :cond_d

    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_COLOR_TRANSFORM1:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 418
    invoke-virtual {v0, v3}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v3

    if-eqz v3, :cond_c

    sget-object v3, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_REFERENCE_ILLUMINANT1:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 419
    invoke-virtual {v0, v3}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v3

    if-nez v3, :cond_f

    move-object/from16 v27, v2

    move-object/from16 v28, v5

    move-object/from16 v17, v7

    move-object/from16 v14, v20

    move-object/from16 v29, v24

    const/16 v16, 0x25

    const/16 v23, 0x20

    const/16 v25, 0x3

    move/from16 v20, v1

    move-object/from16 v24, v8

    goto/16 :goto_4

    .line 418
    :cond_c
    move-object/from16 v27, v2

    move-object/from16 v28, v5

    move-object/from16 v17, v7

    move-object/from16 v14, v20

    move-object/from16 v29, v24

    const/16 v16, 0x25

    const/16 v23, 0x20

    const/16 v25, 0x3

    move/from16 v20, v1

    move-object/from16 v24, v8

    goto/16 :goto_4

    .line 417
    :cond_d
    move-object/from16 v27, v2

    move-object/from16 v28, v5

    move-object/from16 v17, v7

    move-object/from16 v14, v20

    move-object/from16 v29, v24

    const/16 v16, 0x25

    const/16 v23, 0x20

    const/16 v25, 0x3

    move/from16 v20, v1

    move-object/from16 v24, v8

    goto/16 :goto_4

    .line 416
    :cond_e
    move-object/from16 v27, v2

    move-object/from16 v28, v5

    move-object/from16 v17, v7

    move-object/from16 v14, v20

    move-object/from16 v29, v24

    const/16 v16, 0x25

    const/16 v23, 0x20

    const/16 v25, 0x3

    move/from16 v20, v1

    move-object/from16 v24, v8

    goto :goto_4

    .line 420
    :cond_f
    invoke-virtual/range {p0 .. p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v22

    const/16 v26, 0x0

    move-object/from16 v6, v20

    move/from16 v20, v1

    move-object v1, v7

    move-object/from16 v27, v2

    move-object v2, v5

    const/16 v16, 0x25

    const/16 v23, 0x3

    move-object/from16 v3, v27

    move/from16 v19, v4

    move/from16 v25, v23

    const/16 v23, 0x20

    move-object v4, v6

    move-object/from16 v28, v5

    move-object/from16 v5, p2

    move-object v14, v6

    move-object/from16 v29, v24

    move/from16 v6, v19

    move-object/from16 v17, v7

    move/from16 v7, v26

    move-object/from16 v24, v8

    move/from16 v8, v22

    invoke-static/range {v1 .. v8}, Lcom/prismraw/camera/CameraCatalog;->addStreams(Ljava/util/List;Landroid/hardware/camera2/params/StreamConfigurationMap;[Landroid/util/Size;[Landroid/util/Size;Landroid/hardware/camera2/CameraCharacteristics;IZZ)V

    .line 421
    if-eqz v18, :cond_10

    invoke-virtual/range {p0 .. p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    const/4 v4, 0x0

    const/4 v7, 0x1

    move-object/from16 v1, v17

    move-object/from16 v2, v18

    move-object/from16 v3, v27

    move-object/from16 v5, p2

    move/from16 v6, v19

    invoke-static/range {v1 .. v8}, Lcom/prismraw/camera/CameraCatalog;->addStreams(Ljava/util/List;Landroid/hardware/camera2/params/StreamConfigurationMap;[Landroid/util/Size;[Landroid/util/Size;Landroid/hardware/camera2/CameraCharacteristics;IZZ)V

    .line 413
    :cond_10
    :goto_4
    add-int/lit8 v1, v20, 0x1

    move-object/from16 v20, v14

    move/from16 v3, v16

    move-object/from16 v7, v17

    move/from16 v4, v23

    move-object/from16 v8, v24

    move-object/from16 v2, v27

    move-object/from16 v5, v28

    move-object/from16 v6, v29

    move-object/from16 v14, p3

    goto/16 :goto_2

    .line 423
    :cond_11
    move-object/from16 v27, v2

    move-object/from16 v28, v5

    move-object/from16 v29, v6

    move-object/from16 v17, v7

    move-object/from16 v24, v8

    move-object/from16 v14, v20

    invoke-interface/range {v17 .. v17}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_12

    .line 424
    const-string v0, "no_usable_bayer_stream"

    move-object/from16 v1, v28

    invoke-static {v15, v12, v13, v0, v1}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 425
    return-void

    .line 427
    :cond_12
    new-instance v10, Lcom/prismraw/camera/CameraEngine$Lens;

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->LENS_INFO_AVAILABLE_FOCAL_LENGTHS:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 428
    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [F

    invoke-static {v1}, Lcom/prismraw/camera/CameraCatalog;->firstFocalLength([F)F

    move-result v16

    .line 429
    invoke-virtual/range {v24 .. v24}, Ljava/lang/Integer;->intValue()I

    move-result v18
    :try_end_b
    .catch Ljava/lang/RuntimeException; {:try_start_b .. :try_end_b} :catch_1
    .catch Lorg/json/JSONException; {:try_start_b .. :try_end_b} :catch_1

    move-object v1, v10

    move-object/from16 v2, p0

    move-object/from16 v3, p1

    move-object/from16 v4, p2

    move-object/from16 v5, p3

    move-object/from16 v6, p5

    move-object/from16 v7, p6

    move-object/from16 v8, v17

    move/from16 v9, v16

    move-object v0, v10

    move/from16 v10, v18

    move-object v15, v11

    move/from16 v11, p4

    :try_start_c
    invoke-direct/range {v1 .. v11}, Lcom/prismraw/camera/CameraEngine$Lens;-><init>(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/List;FIZ)V

    .line 430
    move-object/from16 v1, p7

    invoke-static {v0, v1}, Lcom/prismraw/camera/CameraCatalog;->addRoute(Lcom/prismraw/camera/CameraEngine$Lens;Ljava/util/Map;)Z

    move-result v1

    if-nez v1, :cond_13

    return-void

    .line 431
    :cond_13
    move-object/from16 v1, v17

    const/4 v2, 0x0

    invoke-interface {v1, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 432
    if-nez v14, :cond_14

    const/4 v10, 0x0

    goto :goto_5

    :cond_14
    iget-object v4, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-static {v14, v4}, Lcom/prismraw/camera/CameraCatalog;->motionCamPreview([Landroid/util/Size;Landroid/util/Size;)Landroid/util/Size;

    move-result-object v10

    .line 433
    :goto_5
    new-instance v4, Lorg/json/JSONArray;

    invoke-direct {v4}, Lorg/json/JSONArray;-><init>()V

    .line 434
    new-instance v5, Ljava/util/LinkedHashSet;

    invoke-direct {v5}, Ljava/util/LinkedHashSet;-><init>()V

    .line 435
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v6

    :goto_6
    invoke-interface {v6}, Ljava/util/Iterator;->hasNext()Z

    move-result v7
    :try_end_c
    .catch Ljava/lang/RuntimeException; {:try_start_c .. :try_end_c} :catch_0
    .catch Lorg/json/JSONException; {:try_start_c .. :try_end_c} :catch_0

    const-string v8, "size"

    const-string v9, "format"

    if-eqz v7, :cond_16

    :try_start_d
    invoke-interface {v6}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 436
    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    iget v14, v7, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    iget-object v14, v7, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    iget-boolean v14, v7, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v11

    .line 437
    invoke-interface {v5, v11}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v11

    if-eqz v11, :cond_15

    new-instance v11, Lorg/json/JSONObject;

    invoke-direct {v11}, Lorg/json/JSONObject;-><init>()V

    iget v14, v7, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v11, v9, v14}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v9

    iget-object v11, v7, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 438
    invoke-virtual {v11}, Landroid/util/Size;->toString()Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v9, v8, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v8

    const-string v9, "maximumResolution"

    iget-boolean v7, v7, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    invoke-virtual {v8, v9, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v7

    .line 437
    invoke-virtual {v4, v7}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 439
    :cond_15
    goto :goto_6

    .line 440
    :cond_16
    new-instance v5, Lorg/json/JSONArray;

    invoke-direct {v5}, Lorg/json/JSONArray;-><init>()V

    .line 441
    new-instance v6, Lorg/json/JSONArray;

    invoke-direct {v6}, Lorg/json/JSONArray;-><init>()V

    .line 442
    invoke-static/range {p2 .. p2}, Lcom/prismraw/camera/VendorDcg;->reportedModes(Landroid/hardware/camera2/CameraCharacteristics;)[I

    move-result-object v7

    array-length v11, v7

    move v14, v2

    :goto_7
    if-ge v14, v11, :cond_17

    aget v15, v7, v14

    invoke-virtual {v6, v15}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    add-int/lit8 v14, v14, 0x1

    goto :goto_7

    .line 443
    :cond_17
    nop

    .line 444
    iget-object v7, v0, Lcom/prismraw/camera/CameraEngine$Lens;->dcgModes:Ljava/util/List;

    invoke-interface {v7}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v7

    move v11, v2

    :goto_8
    invoke-interface {v7}, Ljava/util/Iterator;->hasNext()Z

    move-result v14

    if-eqz v14, :cond_19

    invoke-interface {v7}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v14

    check-cast v14, Lcom/prismraw/camera/VendorDcg;

    .line 445
    iget-boolean v15, v14, Lcom/prismraw/camera/VendorDcg;->lofic:Z

    if-eqz v15, :cond_18

    const/4 v11, 0x1

    goto :goto_9

    .line 446
    :cond_18
    iget v14, v14, Lcom/prismraw/camera/VendorDcg;->word:I

    invoke-virtual {v5, v14}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    .line 447
    :goto_9
    goto :goto_8

    .line 448
    :cond_19
    new-instance v7, Lorg/json/JSONObject;

    invoke-direct {v7}, Lorg/json/JSONObject;-><init>()V

    const-string v14, "id"

    invoke-virtual {v7, v14, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v7

    const-string v14, "openId"

    invoke-virtual {v7, v14, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v7

    const-string v14, "route"

    invoke-virtual/range {p0 .. p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v15

    if-eqz v15, :cond_1a

    const-string v15, "direct"

    goto :goto_a

    :cond_1a
    const-string v15, "physical"

    :goto_a
    invoke-virtual {v7, v14, v15}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v7

    iget-object v14, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 449
    invoke-virtual {v14}, Landroid/util/Size;->toString()Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v7, v8, v14}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v7

    iget v3, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v7, v9, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "combinations"

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v8

    invoke-virtual {v3, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "motionCamYuvPreviewForFirstRaw"

    .line 450
    if-nez v10, :cond_1b

    sget-object v8, Lorg/json/JSONObject;->NULL:Ljava/lang/Object;

    goto :goto_b

    :cond_1b
    invoke-virtual {v10}, Landroid/util/Size;->toString()Ljava/lang/String;

    move-result-object v8

    :goto_b
    invoke-virtual {v3, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "motionCamPreviewSupportsDisplay"

    if-eqz v10, :cond_1c

    .line 451
    invoke-static/range {v27 .. v27}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v8

    invoke-interface {v8, v10}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_1c

    const/4 v8, 0x1

    goto :goto_c

    :cond_1c
    move v8, v2

    :goto_c
    invoke-virtual {v3, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "hasPrivatePreview"

    move-object/from16 v8, v27

    array-length v8, v8

    if-eqz v8, :cond_1d

    const/4 v8, 0x1

    goto :goto_d

    :cond_1d
    move v8, v2

    .line 452
    :goto_d
    invoke-virtual {v3, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v3

    const-string v7, "rawStreams"

    .line 453
    invoke-virtual {v3, v7, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v4, "hardwareRemosaic"

    .line 454
    invoke-interface {v1}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v1

    new-instance v7, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda0;

    invoke-direct {v7}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda0;-><init>()V

    invoke-interface {v1, v7}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result v1

    invoke-virtual {v3, v4, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "dcgWords"

    invoke-virtual {v1, v3, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "reportedDcgWords"

    invoke-virtual {v1, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "loficSessionRequest"

    .line 455
    invoke-virtual {v1, v3, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "physicalCameraIds"

    new-instance v4, Lorg/json/JSONArray;

    .line 456
    invoke-virtual/range {p2 .. p2}, Landroid/hardware/camera2/CameraCharacteristics;->getPhysicalCameraIds()Ljava/util/Set;

    move-result-object v5

    invoke-direct {v4, v5}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "physicalRequestKeys"

    new-instance v4, Lorg/json/JSONArray;

    iget-object v5, v0, Lcom/prismraw/camera/CameraEngine$Lens;->physicalRequestKeys:Ljava/util/Set;

    invoke-direct {v4, v5}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    .line 457
    invoke-virtual {v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "vendorRequestKeys"

    new-instance v4, Lorg/json/JSONArray;

    .line 458
    move-object/from16 v5, p3

    invoke-static {v5, v2}, Lcom/prismraw/camera/CameraProfile;->vendorNames(Landroid/hardware/camera2/CameraCharacteristics;Z)Ljava/util/List;

    move-result-object v2

    invoke-direct {v4, v2}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "vendorSessionKeys"

    new-instance v3, Lorg/json/JSONArray;

    .line 459
    const/4 v4, 0x1

    invoke-static {v5, v4}, Lcom/prismraw/camera/CameraProfile;->vendorNames(Landroid/hardware/camera2/CameraCharacteristics;Z)Ljava/util/List;

    move-result-object v4

    invoke-direct {v3, v4}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "facing"

    .line 460
    move-object/from16 v3, v24

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "cfa"

    move-object/from16 v3, v29

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "equivalentMm"

    iget v3, v0, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    float-to-double v3, v3

    invoke-virtual {v1, v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "groupFocalLengthMm"

    iget v3, v0, Lcom/prismraw/camera/CameraEngine$Lens;->groupFocalLengthMm:I

    .line 461
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "listedOwner"

    .line 462
    move/from16 v3, p4

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "manual"

    invoke-virtual {v0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    invoke-virtual {v1, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0
    :try_end_d
    .catch Ljava/lang/RuntimeException; {:try_start_d .. :try_end_d} :catch_0
    .catch Lorg/json/JSONException; {:try_start_d .. :try_end_d} :catch_0

    .line 448
    move-object/from16 v2, p8

    :try_start_e
    invoke-virtual {v2, v0}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 466
    goto :goto_12

    .line 463
    :catch_0
    move-exception v0

    move-object/from16 v2, p8

    goto :goto_10

    .line 392
    :cond_1e
    move-object v1, v5

    move-object v2, v15

    .line 393
    :goto_e
    const-string v0, "missing_bayer_cfa"

    invoke-static {v2, v12, v13, v0, v1}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 394
    return-void

    .line 463
    :catch_1
    move-exception v0

    move-object v2, v15

    goto :goto_10

    .line 386
    :cond_1f
    move-object v2, v15

    .line 387
    :goto_f
    const-string v0, "unsupported_lens_facing"
    :try_end_e
    .catch Ljava/lang/RuntimeException; {:try_start_e .. :try_end_e} :catch_3
    .catch Lorg/json/JSONException; {:try_start_e .. :try_end_e} :catch_3

    const/4 v1, 0x0

    :try_start_f
    invoke-static {v2, v12, v13, v0, v1}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V
    :try_end_f
    .catch Ljava/lang/RuntimeException; {:try_start_f .. :try_end_f} :catch_2
    .catch Lorg/json/JSONException; {:try_start_f .. :try_end_f} :catch_2

    .line 388
    return-void

    .line 463
    :catch_2
    move-exception v0

    goto :goto_11

    :catch_3
    move-exception v0

    :goto_10
    const/4 v1, 0x0

    goto :goto_11

    :catch_4
    move-exception v0

    move-object v1, v10

    move-object v2, v15

    .line 464
    :goto_11
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Camera2 metadata unavailable: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " / "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "JCam"

    invoke-static {v4, v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 465
    const-string v0, "characteristics_error"

    invoke-static {v2, v12, v13, v0, v1}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 467
    :goto_12
    return-void
.end method

.method private static addNative(Lcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;ZLjava/util/Map;Lorg/json/JSONArray;)V
    .locals 39
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/prismraw/camera/CameraNdkCatalog$Entry;",
            "Lcom/prismraw/camera/CameraNdkCatalog$Entry;",
            "Z",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;",
            "Lorg/json/JSONArray;",
            ")V"
        }
    .end annotation

    .line 482
    move-object/from16 v12, p0

    move-object/from16 v13, p1

    move-object/from16 v14, p4

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 483
    if-nez v0, :cond_0

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    :cond_0
    move-object v15, v0

    .line 484
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_COLOR_FILTER_ARRANGEMENT:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    move-object v11, v0

    check-cast v11, Ljava/lang/Integer;

    .line 485
    if-eqz v15, :cond_14

    invoke-virtual {v15}, Ljava/lang/Integer;->intValue()I

    move-result v0

    const/4 v2, 0x1

    if-eq v0, v2, :cond_1

    .line 486
    invoke-virtual {v15}, Ljava/lang/Integer;->intValue()I

    move-result v0

    if-eqz v0, :cond_1

    move-object v1, v14

    const/4 v4, 0x0

    goto/16 :goto_a

    .line 490
    :cond_1
    if-eqz v11, :cond_13

    invoke-virtual {v11}, Ljava/lang/Integer;->intValue()I

    move-result v0

    if-ltz v0, :cond_13

    invoke-virtual {v11}, Ljava/lang/Integer;->intValue()I

    move-result v0

    const/4 v2, 0x3

    if-le v0, v2, :cond_2

    move-object v1, v14

    const/4 v4, 0x0

    goto/16 :goto_9

    .line 494
    :cond_2
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_PIXEL_ARRAY_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    move-object v3, v0

    check-cast v3, Landroid/util/Size;

    .line 495
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/graphics/Rect;

    .line 496
    if-nez v0, :cond_3

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_ACTIVE_ARRAY_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/graphics/Rect;

    :cond_3
    move-object v4, v0

    .line 497
    if-eqz v4, :cond_12

    iget-object v0, v12, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->blackLevels:[I

    if-eqz v0, :cond_12

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_COLOR_TRANSFORM1:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 498
    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    if-eqz v0, :cond_11

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_REFERENCE_ILLUMINANT1:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 499
    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    if-nez v0, :cond_4

    move-object v1, v14

    goto/16 :goto_8

    .line 503
    :cond_4
    const/16 v0, 0x22

    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputSizes(I)[Landroid/util/Size;

    move-result-object v5

    .line 504
    const/16 v6, 0x23

    invoke-virtual {v12, v6}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputSizes(I)[Landroid/util/Size;

    move-result-object v6

    .line 505
    array-length v7, v5

    if-nez v7, :cond_5

    if-eq v12, v13, :cond_5

    invoke-virtual {v13, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputSizes(I)[Landroid/util/Size;

    move-result-object v5

    .line 506
    :cond_5
    new-instance v10, Ljava/util/ArrayList;

    invoke-direct {v10}, Ljava/util/ArrayList;-><init>()V

    .line 507
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_WHITE_LEVEL:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    move-object v7, v0

    check-cast v7, Ljava/lang/Integer;

    .line 508
    const/16 v0, 0x20

    const/16 v8, 0x26

    const/16 v9, 0x25

    filled-new-array {v8, v9, v0}, [I

    move-result-object v24

    const/16 v25, 0x0

    move/from16 v1, v25

    :goto_0
    if-ge v1, v2, :cond_d

    aget v2, v24, v1

    .line 509
    if-ne v2, v9, :cond_6

    const/16 v0, 0x3ff

    goto :goto_1

    :cond_6
    if-ne v2, v8, :cond_7

    const/16 v0, 0xfff

    goto :goto_1

    :cond_7
    const v0, 0xffff

    .line 510
    :goto_1
    iget-boolean v8, v12, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->dynamicWhite:Z

    if-nez v8, :cond_9

    if-eqz v7, :cond_8

    invoke-virtual {v7}, Ljava/lang/Integer;->intValue()I

    move-result v8

    if-lez v8, :cond_8

    invoke-virtual {v7}, Ljava/lang/Integer;->intValue()I

    move-result v8

    if-le v8, v0, :cond_9

    :cond_8
    move-object/from16 v35, v7

    goto/16 :goto_5

    .line 511
    :cond_9
    invoke-virtual {v12, v2}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputSizes(I)[Landroid/util/Size;

    move-result-object v8

    array-length v9, v8

    move-object/from16 v35, v7

    move/from16 v7, v25

    :goto_2
    if-ge v7, v9, :cond_c

    aget-object v0, v8, v7

    .line 512
    invoke-static {v0, v2}, Lcom/prismraw/camera/CameraCatalog;->validRawSize(Landroid/util/Size;I)Z

    move-result v16

    if-eqz v16, :cond_b

    invoke-static {v0}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v16

    const-wide/32 v18, 0x1e84800

    cmp-long v16, v16, v18

    if-lez v16, :cond_a

    move-object/from16 v36, v8

    move/from16 v37, v9

    goto :goto_4

    .line 514
    :cond_a
    move-object/from16 v36, v8

    :try_start_0
    invoke-virtual {v0}, Landroid/util/Size;->getWidth()I

    move-result v8
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1

    move/from16 v37, v9

    :try_start_1
    invoke-virtual {v0}, Landroid/util/Size;->getHeight()I

    move-result v9

    invoke-static {v4, v3, v8, v9}, Lcom/prismraw/camera/VivoHdrBurst;->activeArea(Landroid/graphics/Rect;Landroid/util/Size;II)Landroid/graphics/Rect;
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_0

    .line 517
    nop

    .line 518
    const/16 v22, 0x0

    const/16 v23, 0x0

    const/16 v21, 0x0

    move-object/from16 v16, v10

    move/from16 v17, v2

    move-object/from16 v18, v0

    move-object/from16 v19, v5

    move-object/from16 v20, v6

    invoke-static/range {v16 .. v23}, Lcom/prismraw/camera/CameraCatalog;->addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;[Landroid/util/Size;ZZZ)V

    .line 519
    new-instance v8, Lcom/prismraw/camera/CameraCatalog$Stream;

    const/16 v33, 0x0

    const/16 v34, 0x0

    const/16 v29, 0x0

    const/16 v30, 0x0

    const/16 v31, 0x0

    const/16 v32, 0x1

    move-object/from16 v26, v8

    move/from16 v27, v2

    move-object/from16 v28, v0

    invoke-direct/range {v26 .. v34}, Lcom/prismraw/camera/CameraCatalog$Stream;-><init>(ILandroid/util/Size;Landroid/util/Size;ZZZZZ)V

    invoke-interface {v10, v8}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_4

    .line 515
    :catch_0
    move-exception v0

    goto :goto_3

    :catch_1
    move-exception v0

    move/from16 v37, v9

    .line 516
    :goto_3
    goto :goto_4

    .line 512
    :cond_b
    move-object/from16 v36, v8

    move/from16 v37, v9

    .line 511
    :goto_4
    add-int/lit8 v7, v7, 0x1

    move-object/from16 v8, v36

    move/from16 v9, v37

    goto :goto_2

    .line 508
    :cond_c
    :goto_5
    add-int/lit8 v1, v1, 0x1

    move-object/from16 v7, v35

    const/4 v2, 0x3

    const/16 v8, 0x26

    const/16 v9, 0x25

    goto/16 :goto_0

    .line 522
    :cond_d
    invoke-interface {v10}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_e

    .line 523
    iget-object v0, v12, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    iget-object v1, v13, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    const-string v2, "no_usable_bayer_stream"

    const/4 v3, 0x0

    invoke-static {v14, v0, v1, v2, v3}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 524
    return-void

    .line 526
    :cond_e
    new-instance v9, Lcom/prismraw/camera/CameraEngine$Lens;

    iget-object v2, v12, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    iget-object v3, v13, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->LENS_INFO_AVAILABLE_FOCAL_LENGTHS:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 527
    invoke-virtual {v12, v0}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [F

    invoke-static {v0}, Lcom/prismraw/camera/CameraCatalog;->firstFocalLength([F)F

    move-result v0

    .line 528
    invoke-virtual {v15}, Ljava/lang/Integer;->intValue()I

    move-result v16

    const/4 v4, 0x0

    const/4 v5, 0x0

    move-object v1, v9

    move-object/from16 v6, p0

    move-object/from16 v7, p1

    move-object v8, v10

    move-object/from16 v38, v9

    move v9, v0

    move-object/from16 v17, v10

    move/from16 v10, v16

    move-object v14, v11

    move/from16 v11, p2

    invoke-direct/range {v1 .. v11}, Lcom/prismraw/camera/CameraEngine$Lens;-><init>(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/List;FIZ)V

    .line 529
    move-object/from16 v1, p3

    move-object/from16 v2, v38

    invoke-static {v2, v1}, Lcom/prismraw/camera/CameraCatalog;->addRoute(Lcom/prismraw/camera/CameraEngine$Lens;Ljava/util/Map;)Z

    move-result v0

    if-nez v0, :cond_f

    return-void

    .line 531
    :cond_f
    :try_start_2
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "id"

    iget-object v3, v2, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "openId"

    iget-object v3, v2, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "route"

    .line 532
    if-ne v12, v13, :cond_10

    const-string v3, "direct"

    goto :goto_6

    :cond_10
    const-string v3, "physical"

    :goto_6
    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "metadataBackend"

    const-string v3, "ndk"

    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "equivalentMm"

    iget v3, v2, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    float-to-double v3, v3

    .line 533
    invoke-virtual {v0, v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "combinations"

    .line 534
    invoke-interface/range {v17 .. v17}, Ljava/util/List;->size()I

    move-result v3

    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "groupFocalLengthMm"

    iget v3, v2, Lcom/prismraw/camera/CameraEngine$Lens;->groupFocalLengthMm:I

    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "facing"

    .line 535
    invoke-virtual {v0, v1, v15}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "cfa"

    invoke-virtual {v0, v1, v14}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "listedOwner"

    move/from16 v3, p2

    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "manual"

    .line 536
    invoke-virtual {v2}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v3

    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    .line 531
    move-object/from16 v1, p4

    invoke-virtual {v1, v0}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_2
    .catch Lorg/json/JSONException; {:try_start_2 .. :try_end_2} :catch_2

    .line 539
    goto :goto_7

    .line 537
    :catch_2
    move-exception v0

    .line 538
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Cannot record native camera route "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v2}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v2, "JCamCamera"

    invoke-static {v2, v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 540
    :goto_7
    return-void

    .line 498
    :cond_11
    move-object v1, v14

    goto :goto_8

    .line 497
    :cond_12
    move-object v1, v14

    .line 500
    :goto_8
    iget-object v0, v12, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    iget-object v2, v13, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    const-string v3, "missing_ndk_raw_calibration"

    const/4 v4, 0x0

    invoke-static {v1, v0, v2, v3, v4}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 501
    return-void

    .line 490
    :cond_13
    move-object v1, v14

    const/4 v4, 0x0

    .line 491
    :goto_9
    iget-object v0, v12, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    iget-object v2, v13, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    const-string v3, "missing_bayer_cfa"

    invoke-static {v1, v0, v2, v3, v4}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 492
    return-void

    .line 485
    :cond_14
    move-object v1, v14

    const/4 v4, 0x0

    .line 487
    :goto_a
    iget-object v0, v12, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    iget-object v2, v13, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    const-string v3, "unsupported_lens_facing"

    invoke-static {v1, v0, v2, v3, v4}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 488
    return-void
.end method

.method private static addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;[Landroid/util/Size;ZZZ)V
    .locals 16
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Stream;",
            ">;I",
            "Landroid/util/Size;",
            "[",
            "Landroid/util/Size;",
            "[",
            "Landroid/util/Size;",
            "ZZZ)V"
        }
    .end annotation

    .line 279
    move-object/from16 v0, p0

    move-object/from16 v10, p2

    move-object/from16 v11, p3

    move-object/from16 v1, p4

    invoke-static {v11, v10}, Lcom/prismraw/camera/CameraCatalog;->previewChoices([Landroid/util/Size;Landroid/util/Size;)Ljava/util/List;

    move-result-object v12

    .line 280
    if-nez v1, :cond_0

    const/4 v1, 0x0

    goto :goto_0

    :cond_0
    invoke-static {v1, v10}, Lcom/prismraw/camera/CameraCatalog;->motionCamPreview([Landroid/util/Size;Landroid/util/Size;)Landroid/util/Size;

    move-result-object v1

    :goto_0
    move-object v13, v1

    .line 281
    invoke-interface {v12}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v14

    :goto_1
    invoke-interface {v14}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-interface {v14}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    move-object v4, v1

    check-cast v4, Landroid/util/Size;

    .line 282
    new-instance v15, Lcom/prismraw/camera/CameraCatalog$Stream;

    const/4 v7, 0x1

    invoke-virtual {v4, v13}, Landroid/util/Size;->equals(Ljava/lang/Object;)Z

    move-result v8

    move-object v1, v15

    move/from16 v2, p1

    move-object/from16 v3, p2

    move/from16 v5, p5

    move/from16 v6, p6

    move/from16 v9, p7

    invoke-direct/range {v1 .. v9}, Lcom/prismraw/camera/CameraCatalog$Stream;-><init>(ILandroid/util/Size;Landroid/util/Size;ZZZZZ)V

    invoke-interface {v0, v15}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_1

    .line 283
    :cond_1
    array-length v14, v11

    const/4 v1, 0x0

    move v15, v1

    :goto_2
    if-ge v15, v14, :cond_3

    aget-object v4, v11, v15

    if-eqz v4, :cond_2

    invoke-virtual {v4}, Landroid/util/Size;->getWidth()I

    move-result v1

    if-lez v1, :cond_2

    invoke-virtual {v4}, Landroid/util/Size;->getHeight()I

    move-result v1

    if-lez v1, :cond_2

    invoke-interface {v12, v4}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_2

    .line 284
    new-instance v9, Lcom/prismraw/camera/CameraCatalog$Stream;

    const/4 v7, 0x0

    invoke-virtual {v4, v13}, Landroid/util/Size;->equals(Ljava/lang/Object;)Z

    move-result v8

    move-object v1, v9

    move/from16 v2, p1

    move-object/from16 v3, p2

    move/from16 v5, p5

    move/from16 v6, p6

    move-object v10, v9

    move/from16 v9, p7

    invoke-direct/range {v1 .. v9}, Lcom/prismraw/camera/CameraCatalog$Stream;-><init>(ILandroid/util/Size;Landroid/util/Size;ZZZZZ)V

    invoke-interface {v0, v10}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 283
    :cond_2
    add-int/lit8 v15, v15, 0x1

    move-object/from16 v10, p2

    goto :goto_2

    .line 285
    :cond_3
    return-void
.end method

.method private static addRoute(Lcom/prismraw/camera/CameraEngine$Lens;Ljava/util/Map;)Z
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;)Z"
        }
    .end annotation

    .line 470
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/prismraw/camera/CameraCatalog;->isS25TeleRoute(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 471
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    new-instance v1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda23;

    invoke-direct {v1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda23;-><init>()V

    invoke-static {v1}, Ljava/util/Comparator;->comparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object v1

    invoke-interface {v0, v1}, Ljava/util/List;->sort(Ljava/util/Comparator;)V

    .line 472
    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-interface {p1, v0, p0}, Ljava/util/Map;->putIfAbsent(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 473
    const/4 v0, 0x1

    if-nez p1, :cond_1

    return v0

    .line 474
    :cond_1
    :goto_0
    iget-object v1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_2

    iget-object v1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz v1, :cond_2

    iget-object p1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto :goto_0

    .line 475
    :cond_2
    iget-object v1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    const/4 p0, 0x0

    return p0

    .line 476
    :cond_3
    iput-object p0, p1, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 477
    return v0
.end method

.method private static addStreams(Ljava/util/List;Landroid/hardware/camera2/params/StreamConfigurationMap;[Landroid/util/Size;[Landroid/util/Size;Landroid/hardware/camera2/CameraCharacteristics;IZZ)V
    .locals 17
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Stream;",
            ">;",
            "Landroid/hardware/camera2/params/StreamConfigurationMap;",
            "[",
            "Landroid/util/Size;",
            "[",
            "Landroid/util/Size;",
            "Landroid/hardware/camera2/CameraCharacteristics;",
            "IZZ)V"
        }
    .end annotation

    .line 239
    move-object/from16 v0, p1

    move-object/from16 v1, p4

    move/from16 v9, p5

    const/4 v2, 0x0

    invoke-static {v0, v9, v2}, Lcom/prismraw/camera/CameraCatalog;->sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;

    move-result-object v3

    const/4 v4, 0x1

    invoke-static {v0, v9, v4}, Lcom/prismraw/camera/CameraCatalog;->sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;

    move-result-object v5

    .line 240
    new-instance v6, Ljava/util/LinkedHashSet;

    invoke-direct {v6}, Ljava/util/LinkedHashSet;-><init>()V

    .line 241
    if-nez p6, :cond_0

    .line 242
    sget-object v7, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_PIXEL_ARRAY_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 243
    invoke-virtual {v1, v7}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Landroid/util/Size;

    sget-object v8, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 244
    invoke-virtual {v1, v8}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Landroid/graphics/Rect;

    .line 242
    invoke-static {v3, v5, v7, v8, v9}, Lcom/prismraw/camera/CameraCatalog;->rawChoices([Landroid/util/Size;[Landroid/util/Size;Landroid/util/Size;Landroid/graphics/Rect;I)Ljava/util/List;

    move-result-object v7

    invoke-interface {v6, v7}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 246
    :cond_0
    new-instance v7, Ljava/util/TreeSet;

    new-instance v8, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda1;

    invoke-direct {v8}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda1;-><init>()V

    invoke-static {v8}, Ljava/util/Comparator;->comparingLong(Ljava/util/function/ToLongFunction;)Ljava/util/Comparator;

    move-result-object v8

    invoke-interface {v8}, Ljava/util/Comparator;->reversed()Ljava/util/Comparator;

    move-result-object v8

    new-instance v10, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda2;

    invoke-direct {v10}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda2;-><init>()V

    .line 247
    invoke-interface {v8, v10}, Ljava/util/Comparator;->thenComparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object v8

    invoke-direct {v7, v8}, Ljava/util/TreeSet;-><init>(Ljava/util/Comparator;)V

    .line 248
    filled-new-array {v3, v5}, [[Landroid/util/Size;

    move-result-object v3

    move v5, v2

    :goto_0
    const-wide/32 v10, 0x1e84800

    const/4 v8, 0x2

    if-ge v5, v8, :cond_5

    aget-object v8, v3, v5

    .line 249
    if-nez v8, :cond_1

    goto :goto_2

    .line 250
    :cond_1
    array-length v12, v8

    move v13, v2

    :goto_1
    if-ge v13, v12, :cond_4

    aget-object v14, v8, v13

    .line 251
    invoke-static {v14, v9}, Lcom/prismraw/camera/CameraCatalog;->validRawSize(Landroid/util/Size;I)Z

    move-result v15

    if-eqz v15, :cond_3

    if-nez p6, :cond_2

    invoke-static {v14}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v15

    cmp-long v15, v15, v10

    if-lez v15, :cond_3

    :cond_2
    invoke-interface {v7, v14}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 250
    :cond_3
    add-int/lit8 v13, v13, 0x1

    goto :goto_1

    .line 248
    :cond_4
    :goto_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 254
    :cond_5
    invoke-interface {v6, v7}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 256
    const/4 v3, 0x0

    const/16 v5, 0x20

    if-eqz p6, :cond_6

    if-ne v9, v5, :cond_6

    const-class v7, Landroid/graphics/SurfaceTexture;

    invoke-static {v7}, Landroid/hardware/camera2/params/StreamConfigurationMap;->isOutputSupportedFor(Ljava/lang/Class;)Z

    move-result v7

    if-eqz v7, :cond_6

    const-class v7, Landroid/graphics/SurfaceTexture;

    invoke-virtual {v0, v7}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(Ljava/lang/Class;)[Landroid/util/Size;

    move-result-object v7

    goto :goto_3

    :cond_6
    move-object v7, v3

    .line 257
    :goto_3
    if-nez v7, :cond_7

    invoke-static {}, Ljava/util/Collections;->emptySet()Ljava/util/Set;

    move-result-object v7

    goto :goto_4

    .line 258
    :cond_7
    new-instance v8, Ljava/util/HashSet;

    invoke-static {v7}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v7

    invoke-direct {v8, v7}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V

    move-object v7, v8

    .line 259
    :goto_4
    invoke-static/range {p2 .. p2}, Ljava/util/Arrays;->stream([Ljava/lang/Object;)Ljava/util/stream/Stream;

    move-result-object v8

    invoke-static {v7}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    new-instance v12, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda3;

    invoke-direct {v12, v7}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda3;-><init>(Ljava/util/Set;)V

    invoke-interface {v8, v12}, Ljava/util/stream/Stream;->filter(Ljava/util/function/Predicate;)Ljava/util/stream/Stream;

    move-result-object v7

    new-instance v8, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda4;

    invoke-direct {v8}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda4;-><init>()V

    invoke-interface {v7, v8}, Ljava/util/stream/Stream;->toArray(Ljava/util/function/IntFunction;)[Ljava/lang/Object;

    move-result-object v7

    move-object v12, v7

    check-cast v12, [Landroid/util/Size;

    .line 260
    if-eqz p6, :cond_8

    if-eqz p7, :cond_8

    if-ne v9, v5, :cond_8

    sget-object v7, Landroid/hardware/camera2/CameraCharacteristics;->REQUEST_AVAILABLE_CAPABILITIES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 261
    invoke-virtual {v1, v7}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [I

    const/16 v7, 0x11

    invoke-static {v1, v7}, Lcom/prismraw/camera/CameraCatalog;->has([II)Z

    move-result v1

    if-eqz v1, :cond_8

    move v2, v4

    goto :goto_5

    :cond_8
    nop

    .line 263
    :goto_5
    if-eqz v2, :cond_9

    invoke-virtual {v0, v5}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getInputSizes(I)[Landroid/util/Size;

    move-result-object v1

    goto :goto_6

    :cond_9
    move-object v1, v3

    .line 264
    :goto_6
    if-eqz v1, :cond_a

    invoke-virtual {v0, v5}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getValidOutputFormatsForInput(I)[I

    move-result-object v0

    invoke-static {v0, v5}, Lcom/prismraw/camera/CameraCatalog;->has([II)Z

    move-result v0

    if-nez v0, :cond_a

    .line 265
    move-object v13, v3

    goto :goto_7

    .line 266
    :cond_a
    move-object v13, v1

    :goto_7
    invoke-interface {v6}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v14

    :goto_8
    invoke-interface {v14}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_d

    invoke-interface {v14}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v0

    move-object v8, v0

    check-cast v8, Landroid/util/Size;

    .line 268
    const/4 v6, 0x1

    const/4 v7, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x1

    move-object/from16 v0, p0

    move/from16 v1, p5

    move-object v2, v8

    move-object v3, v12

    invoke-static/range {v0 .. v7}, Lcom/prismraw/camera/CameraCatalog;->addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;[Landroid/util/Size;ZZZ)V

    .line 269
    if-eqz v13, :cond_b

    invoke-static {v13}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0, v8}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_b

    .line 270
    const/4 v6, 0x0

    const/4 v7, 0x1

    const/4 v4, 0x0

    const/4 v5, 0x1

    move-object/from16 v0, p0

    move/from16 v1, p5

    move-object v2, v8

    move-object/from16 v3, p2

    invoke-static/range {v0 .. v7}, Lcom/prismraw/camera/CameraCatalog;->addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;[Landroid/util/Size;ZZZ)V

    .line 271
    :cond_b
    const/4 v6, 0x0

    const/4 v7, 0x0

    move-object/from16 v0, p0

    move/from16 v1, p5

    move-object v2, v8

    move-object/from16 v3, p2

    move-object/from16 v4, p3

    move/from16 v5, p6

    invoke-static/range {v0 .. v7}, Lcom/prismraw/camera/CameraCatalog;->addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;[Landroid/util/Size;ZZZ)V

    .line 272
    if-nez p6, :cond_c

    invoke-static {v8}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v0

    cmp-long v0, v0, v10

    if-gtz v0, :cond_c

    .line 273
    new-instance v15, Lcom/prismraw/camera/CameraCatalog$Stream;

    const/4 v7, 0x0

    const/16 v16, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x1

    move-object v0, v15

    move/from16 v1, p5

    move-object v2, v8

    move/from16 v8, v16

    invoke-direct/range {v0 .. v8}, Lcom/prismraw/camera/CameraCatalog$Stream;-><init>(ILandroid/util/Size;Landroid/util/Size;ZZZZZ)V

    move-object/from16 v0, p0

    invoke-interface {v0, v15}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_9

    .line 272
    :cond_c
    move-object/from16 v0, p0

    .line 275
    :goto_9
    goto :goto_8

    .line 276
    :cond_d
    return-void
.end method

.method private static annotateNativeCatalog(Lorg/json/JSONArray;[Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/Map;)V
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lorg/json/JSONArray;",
            "[",
            "Lcom/prismraw/camera/CameraNdkCatalog$Entry;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Lcom/prismraw/camera/CameraNdkCatalog$Entry;",
            ">;)V"
        }
    .end annotation

    .line 629
    const/4 v0, 0x0

    move v1, v0

    :goto_0
    invoke-virtual {p0}, Lorg/json/JSONArray;->length()I

    move-result v2

    if-ge v1, v2, :cond_7

    .line 630
    invoke-virtual {p0, v1}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    .line 631
    const-string v3, "id"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-interface {p2, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    .line 632
    const-string v4, "openId"

    invoke-virtual {v2, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-interface {p2, v4}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    .line 634
    :try_start_0
    const-string v5, "ndkCharacteristics"

    if-nez p1, :cond_0

    const-string v6, "unavailable"

    goto :goto_1

    .line 635
    :cond_0
    if-nez v3, :cond_1

    const-string v6, "missing"

    goto :goto_1

    :cond_1
    const-string v6, "available"

    .line 634
    :goto_1
    invoke-virtual {v2, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 636
    if-eqz v4, :cond_2

    .line 637
    const-string v5, "ndkListedOwner"

    iget-boolean v6, v4, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->listed:Z

    invoke-virtual {v2, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 638
    const-string v5, "ndkPhysicalIds"

    new-instance v6, Lorg/json/JSONArray;

    iget-object v4, v4, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->physicalIds:[Ljava/lang/String;

    invoke-static {v4}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v4

    invoke-direct {v6, v4}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v2, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 640
    :cond_2
    if-eqz v3, :cond_6

    .line 641
    new-instance v4, Ljava/util/LinkedHashSet;

    invoke-direct {v4}, Ljava/util/LinkedHashSet;-><init>()V

    .line 642
    new-instance v5, Ljava/util/LinkedHashSet;

    invoke-direct {v5}, Ljava/util/LinkedHashSet;-><init>()V

    .line 643
    move v6, v0

    :goto_2
    add-int/lit8 v7, v6, 0x2

    iget-object v8, v3, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputs:[I

    array-length v8, v8

    if-ge v7, v8, :cond_5

    .line 644
    iget-object v8, v3, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputs:[I

    aget v8, v8, v6

    .line 645
    const/16 v9, 0x22

    if-eq v8, v9, :cond_4

    const/16 v9, 0x23

    if-ne v8, v9, :cond_3

    goto :goto_3

    .line 648
    :cond_3
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v9, v8}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, "/"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    iget-object v9, v3, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputs:[I

    add-int/lit8 v10, v6, 0x1

    aget v9, v9, v10

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, "x"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    iget-object v9, v3, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->outputs:[I

    aget v7, v9, v7

    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-interface {v4, v7}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    goto :goto_4

    .line 646
    :cond_4
    :goto_3
    invoke-static {v8}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-interface {v5, v7}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 643
    :goto_4
    add-int/lit8 v6, v6, 0x3

    goto :goto_2

    .line 651
    :cond_5
    const-string v3, "ndkRaw"

    new-instance v6, Lorg/json/JSONArray;

    invoke-direct {v6, v4}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v2, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 652
    const-string v3, "ndkPreviewFormats"

    new-instance v4, Lorg/json/JSONArray;

    invoke-direct {v4, v5}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    .line 656
    :cond_6
    goto :goto_5

    .line 654
    :catch_0
    move-exception v2

    .line 655
    const-string v3, "JCamCamera"

    const-string v4, "Cannot annotate NDK camera route"

    invoke-static {v3, v4, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 629
    :goto_5
    add-int/lit8 v1, v1, 0x1

    goto/16 :goto_0

    .line 658
    :cond_7
    return-void
.end method

.method private static aspectRatio(Landroid/util/Size;)F
    .locals 1

    .line 153
    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result v0

    int-to-float v0, v0

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    int-to-float p0, p0

    div-float/2addr v0, p0

    return v0
.end method

.method private static characteristics(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;Z)Landroid/hardware/camera2/CameraCharacteristics;
    .locals 1

    .line 372
    :try_start_0
    invoke-virtual {p0, p1}, Landroid/hardware/camera2/CameraManager;->getCameraCharacteristics(Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;

    move-result-object p0
    :try_end_0
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    .line 373
    :catch_0
    move-exception p0

    .line 374
    if-eqz p2, :cond_0

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "Camera2 metadata unavailable: "

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "JCam"

    invoke-static {p2, p1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 375
    :cond_0
    const/4 p0, 0x0

    return-object p0
.end method

.method static discover(Landroid/hardware/camera2/CameraManager;Lorg/json/JSONArray;)Ljava/util/ArrayList;
    .locals 21
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/hardware/camera2/CameraManager;",
            "Lorg/json/JSONArray;",
            ")",
            "Ljava/util/ArrayList<",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/hardware/camera2/CameraAccessException;
        }
    .end annotation

    .line 564
    move-object/from16 v1, p0

    move-object/from16 v11, p1

    new-instance v12, Ljava/util/LinkedHashSet;

    invoke-direct {v12}, Ljava/util/LinkedHashSet;-><init>()V

    .line 565
    new-instance v13, Ljava/util/LinkedHashMap;

    invoke-direct {v13}, Ljava/util/LinkedHashMap;-><init>()V

    .line 566
    invoke-static {}, Lcom/prismraw/camera/CameraNdkCatalog;->scan()[Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    move-result-object v14

    .line 567
    const/4 v0, 0x0

    if-eqz v14, :cond_1

    .line 568
    array-length v2, v14

    move v3, v0

    :goto_0
    if-ge v3, v2, :cond_1

    aget-object v4, v14, v3

    .line 569
    iget-object v5, v4, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    invoke-interface {v13, v5, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 570
    iget-boolean v5, v4, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->listed:Z

    if-eqz v5, :cond_0

    iget-object v4, v4, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->id:Ljava/lang/String;

    invoke-interface {v12, v4}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 568
    :cond_0
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 573
    :cond_1
    invoke-virtual/range {p0 .. p0}, Landroid/hardware/camera2/CameraManager;->getCameraIdList()[Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v2

    invoke-interface {v12, v2}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 574
    new-instance v15, Ljava/util/LinkedHashSet;

    invoke-direct {v15, v12}, Ljava/util/LinkedHashSet;-><init>(Ljava/util/Collection;)V

    .line 576
    nop

    :goto_1
    const/16 v2, 0x64

    if-ge v0, v2, :cond_2

    invoke-static {v0}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v2

    invoke-interface {v15, v2}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    .line 577
    :cond_2
    invoke-interface {v13}, Ljava/util/Map;->keySet()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v15, v0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z
    invoke-static {v15}, Lcom/prismraw/camera/PowerInventory;->extend(Ljava/util/Set;)V


    .line 579
    new-instance v10, Ljava/util/LinkedHashMap;

    invoke-direct {v10}, Ljava/util/LinkedHashMap;-><init>()V

    .line 580
    invoke-interface {v15}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_2
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    const/4 v9, 0x0

    const-string v8, "characteristics_unavailable"

    if-eqz v2, :cond_5

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    .line 581
    invoke-interface {v12, v2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v3

    invoke-static {v1, v2, v3}, Lcom/prismraw/camera/CameraCatalog;->characteristics(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;Z)Landroid/hardware/camera2/CameraCharacteristics;

    move-result-object v3

    .line 582
    if-eqz v3, :cond_3

    invoke-interface {v10, v2, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    goto :goto_3

    .line 583
    :cond_3
    invoke-interface {v13, v2}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_4

    invoke-interface {v12, v2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_4

    .line 584
    invoke-static {v11, v2, v2, v8, v9}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 585
    :cond_4
    :goto_3
    goto :goto_2

    .line 586
    :cond_5
    new-instance v7, Ljava/util/LinkedHashMap;

    invoke-direct {v7}, Ljava/util/LinkedHashMap;-><init>()V

    .line 587
    invoke-interface {v15}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_4
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_8

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    move-object v3, v2

    check-cast v3, Ljava/lang/String;

    .line 588
    invoke-interface {v10, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    move-object v5, v2

    check-cast v5, Landroid/hardware/camera2/CameraCharacteristics;

    .line 589
    invoke-interface {v13, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    move-object v6, v2

    check-cast v6, Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    .line 590
    if-eqz v5, :cond_6

    invoke-interface {v12, v3}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v16

    move-object v2, v3

    move-object v4, v5

    move-object/from16 v17, v6

    move/from16 v6, v16

    move-object/from16 v16, v7

    move-object/from16 v7, v17

    move-object/from16 v18, v14

    move-object v14, v8

    move-object/from16 v8, v17

    move-object/from16 v9, v16

    move-object/from16 v19, v14

    move-object v14, v10

    move-object/from16 v10, p1

    invoke-static/range {v2 .. v10}, Lcom/prismraw/camera/CameraCatalog;->add(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;ZLcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/Map;Lorg/json/JSONArray;)V

    move-object/from16 v10, v16

    goto :goto_5

    .line 591
    :cond_6
    move-object/from16 v17, v6

    move-object/from16 v16, v7

    move-object/from16 v19, v8

    move-object/from16 v18, v14

    move-object v14, v10

    move-object/from16 v2, v17

    if-eqz v2, :cond_7

    invoke-interface {v12, v3}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v3

    move-object/from16 v10, v16

    invoke-static {v2, v2, v3, v10, v11}, Lcom/prismraw/camera/CameraCatalog;->addNative(Lcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;ZLjava/util/Map;Lorg/json/JSONArray;)V

    goto :goto_5

    :cond_7
    move-object/from16 v10, v16

    .line 592
    :goto_5
    move-object v7, v10

    move-object v10, v14

    move-object/from16 v14, v18

    move-object/from16 v8, v19

    const/4 v9, 0x0

    goto :goto_4

    .line 593
    :cond_8
    move-object/from16 v19, v8

    move-object/from16 v18, v14

    move-object v14, v10

    move-object v10, v7

    invoke-interface {v15}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v15

    :goto_6
    invoke-interface {v15}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_11

    invoke-interface {v15}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v0

    move-object v9, v0

    check-cast v9, Ljava/lang/String;

    .line 594
    invoke-interface {v14, v9}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    move-object/from16 v16, v0

    check-cast v16, Landroid/hardware/camera2/CameraCharacteristics;

    .line 595
    new-instance v2, Ljava/util/TreeSet;

    invoke-direct {v2}, Ljava/util/TreeSet;-><init>()V

    .line 596
    invoke-interface {v13, v9}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    move-object v8, v0

    check-cast v8, Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    .line 597
    if-eqz v8, :cond_9

    iget-object v0, v8, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->physicalIds:[Ljava/lang/String;

    invoke-static {v2, v0}, Ljava/util/Collections;->addAll(Ljava/util/Collection;[Ljava/lang/Object;)Z

    .line 599
    :cond_9
    if-eqz v16, :cond_a

    :try_start_0
    invoke-virtual/range {v16 .. v16}, Landroid/hardware/camera2/CameraCharacteristics;->getPhysicalCameraIds()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v2, v0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_7

    .line 600
    :catch_0
    move-exception v0

    .line 601
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Camera2 physical IDs unavailable: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "JCam"

    invoke-static {v4, v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_8

    .line 602
    :cond_a
    :goto_7
    nop

    .line 603
    :goto_8
    invoke-interface {v2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_9
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_10

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    .line 604
    invoke-virtual {v2, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_b

    goto :goto_9

    .line 605
    :cond_b
    invoke-interface {v14, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Landroid/hardware/camera2/CameraCharacteristics;

    .line 606
    if-nez v3, :cond_c

    const/4 v3, 0x1

    invoke-static {v1, v2, v3}, Lcom/prismraw/camera/CameraCatalog;->characteristics(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;Z)Landroid/hardware/camera2/CameraCharacteristics;

    move-result-object v3

    :cond_c
    move-object v4, v3

    .line 607
    invoke-interface {v13, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    move-object v7, v3

    check-cast v7, Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    .line 608
    if-eqz v4, :cond_d

    if-eqz v16, :cond_d

    .line 609
    invoke-interface {v12, v9}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v6

    move-object v3, v9

    move-object/from16 v5, v16

    move-object/from16 v17, v8

    move-object v1, v9

    move-object v9, v10

    move-object/from16 v20, v14

    move-object v14, v10

    move-object/from16 v10, p1

    invoke-static/range {v2 .. v10}, Lcom/prismraw/camera/CameraCatalog;->add(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;ZLcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/Map;Lorg/json/JSONArray;)V

    move-object/from16 v3, v17

    move-object/from16 v5, v19

    const/4 v4, 0x0

    goto :goto_a

    .line 608
    :cond_d
    move-object/from16 v17, v8

    move-object v1, v9

    move-object/from16 v20, v14

    move-object v14, v10

    .line 610
    if-eqz v7, :cond_e

    move-object/from16 v3, v17

    if-eqz v3, :cond_f

    .line 611
    invoke-interface {v12, v1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v2

    invoke-static {v7, v3, v2, v14, v11}, Lcom/prismraw/camera/CameraCatalog;->addNative(Lcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;ZLjava/util/Map;Lorg/json/JSONArray;)V

    move-object/from16 v5, v19

    const/4 v4, 0x0

    goto :goto_a

    .line 610
    :cond_e
    move-object/from16 v3, v17

    .line 612
    :cond_f
    move-object/from16 v5, v19

    const/4 v4, 0x0

    invoke-static {v11, v2, v1, v5, v4}, Lcom/prismraw/camera/CameraCatalog;->reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V

    .line 613
    :goto_a
    move-object v9, v1

    move-object v8, v3

    move-object/from16 v19, v5

    move-object v10, v14

    move-object/from16 v14, v20

    move-object/from16 v1, p0

    goto :goto_9

    .line 614
    :cond_10
    move-object/from16 v20, v14

    move-object/from16 v5, v19

    const/4 v4, 0x0

    move-object v14, v10

    move-object/from16 v1, p0

    move-object/from16 v14, v20

    goto/16 :goto_6

    .line 615
    :cond_11
    move-object v14, v10

    move-object/from16 v1, v18

    invoke-static {v11, v1, v13}, Lcom/prismraw/camera/CameraCatalog;->annotateNativeCatalog(Lorg/json/JSONArray;[Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/Map;)V

    .line 616
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 617
    invoke-interface {v14}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_b
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_13

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 618
    nop

    :goto_c
    if-eqz v2, :cond_12

    .line 619
    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 618
    iget-object v2, v2, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto :goto_c

    .line 621
    :cond_12
    goto :goto_b

    .line 622
    :cond_13
    new-instance v1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda11;

    invoke-direct {v1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda11;-><init>()V

    invoke-static {v1}, Ljava/util/Comparator;->comparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object v1

    new-instance v2, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda12;

    invoke-direct {v2}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda12;-><init>()V

    .line 623
    invoke-interface {v1, v2}, Ljava/util/Comparator;->thenComparingDouble(Ljava/util/function/ToDoubleFunction;)Ljava/util/Comparator;

    move-result-object v1

    .line 622
    invoke-virtual {v0, v1}, Ljava/util/ArrayList;->sort(Ljava/util/Comparator;)V

    .line 624
    return-object v0
.end method

.method static equivalent(Landroid/util/SizeF;F)F
    .locals 4

    .line 350
    const/4 v0, 0x0

    if-eqz p0, :cond_1

    invoke-virtual {p0}, Landroid/util/SizeF;->getWidth()F

    move-result v1

    cmpg-float v1, v1, v0

    if-lez v1, :cond_1

    invoke-virtual {p0}, Landroid/util/SizeF;->getHeight()F

    move-result v1

    cmpg-float v1, v1, v0

    if-lez v1, :cond_1

    cmpg-float v1, p1, v0

    if-gtz v1, :cond_0

    goto :goto_0

    .line 351
    :cond_0
    const-wide v0, 0x4045a21ff2e48e8aL    # 43.2666

    float-to-double v2, p1

    mul-double/2addr v2, v0

    invoke-virtual {p0}, Landroid/util/SizeF;->getWidth()F

    move-result p1

    float-to-double v0, p1

    invoke-virtual {p0}, Landroid/util/SizeF;->getHeight()F

    move-result p0

    float-to-double p0, p0

    invoke-static {v0, v1, p0, p1}, Ljava/lang/Math;->hypot(DD)D

    move-result-wide p0

    div-double/2addr v2, p0

    double-to-float v0, v2

    .line 350
    :cond_1
    :goto_0
    return v0
.end method

.method private static firstFocalLength([F)F
    .locals 1

    .line 661
    if-eqz p0, :cond_1

    array-length v0, p0

    if-nez v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    aget p0, p0, v0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p0, 0x0

    :goto_1
    return p0
.end method

.method static groupFocalLength(Landroid/util/SizeF;F)I
    .locals 2

    .line 360
    const/4 v0, 0x0

    cmpl-float v1, p1, v0

    if-gtz v1, :cond_0

    const/4 p0, 0x0

    return p0

    .line 361
    :cond_0
    if-eqz p0, :cond_1

    invoke-virtual {p0}, Landroid/util/SizeF;->getWidth()F

    move-result v1

    cmpl-float v0, v1, v0

    if-lez v0, :cond_1

    .line 362
    const/high16 v0, 0x42100000    # 36.0f

    mul-float/2addr p1, v0

    invoke-virtual {p0}, Landroid/util/SizeF;->getWidth()F

    move-result p0

    div-float/2addr p1, p0

    goto :goto_0

    :cond_1
    nop

    .line 361
    :goto_0
    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p0

    return p0
.end method

.method static has([II)Z
    .locals 4

    .line 368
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

.method static houji()Z
    .locals 2

    .line 369
    const-string v0, "xiaomi"

    sget-object v1, Landroid/os/Build;->MANUFACTURER:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "houji"

    sget-object v1, Landroid/os/Build;->DEVICE:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method static initialCamera(Ljava/util/List;)I
    .locals 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;)I"
        }
    .end annotation

    .line 665
    new-instance v0, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda5;

    invoke-direct {v0}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda5;-><init>()V

    invoke-static {v0}, Ljava/util/Comparator;->comparing(Ljava/util/function/Function;)Ljava/util/Comparator;

    move-result-object v0

    .line 666
    invoke-interface {p0}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v1

    new-instance v2, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda6;

    invoke-direct {v2}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda6;-><init>()V

    invoke-interface {v1, v2}, Ljava/util/stream/Stream;->filter(Ljava/util/function/Predicate;)Ljava/util/stream/Stream;

    move-result-object v1

    .line 667
    invoke-interface {v1, v0}, Ljava/util/stream/Stream;->min(Ljava/util/Comparator;)Ljava/util/Optional;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Ljava/util/Optional;->orElse(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 668
    if-nez v1, :cond_0

    .line 669
    invoke-interface {p0}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v1

    new-instance v2, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda7;

    invoke-direct {v2}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda7;-><init>()V

    invoke-interface {v1, v2}, Ljava/util/stream/Stream;->filter(Ljava/util/function/Predicate;)Ljava/util/stream/Stream;

    move-result-object v1

    invoke-interface {v1, v0}, Ljava/util/stream/Stream;->min(Ljava/util/Comparator;)Ljava/util/Optional;

    move-result-object v0

    invoke-static {p0}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    new-instance v1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda8;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda8;-><init>(Ljava/util/List;)V

    invoke-virtual {v0, v1}, Ljava/util/Optional;->map(Ljava/util/function/Function;)Ljava/util/Optional;

    move-result-object p0

    const/4 v0, 0x0

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-virtual {p0, v0}, Ljava/util/Optional;->orElse(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/Integer;

    invoke-virtual {p0}, Ljava/lang/Integer;->intValue()I

    move-result p0

    return p0

    .line 671
    :cond_0
    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->LENS_INFO_AVAILABLE_FOCAL_LENGTHS:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v1, v2}, Lcom/prismraw/camera/CameraEngine$Lens;->owner(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [F

    invoke-static {v2}, Lcom/prismraw/camera/CameraCatalog;->firstFocalLength([F)F

    move-result v2

    .line 672
    const/4 v3, 0x0

    cmpg-float v3, v2, v3

    if-gtz v3, :cond_1

    invoke-interface {p0, v1}, Ljava/util/List;->indexOf(Ljava/lang/Object;)I

    move-result p0

    return p0

    .line 673
    :cond_1
    iget-object v3, v1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    .line 674
    invoke-interface {p0}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v4

    new-instance v5, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda9;

    invoke-direct {v5, v3}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda9;-><init>(Ljava/lang/String;)V

    invoke-interface {v4, v5}, Ljava/util/stream/Stream;->filter(Ljava/util/function/Predicate;)Ljava/util/stream/Stream;

    move-result-object v3

    new-instance v4, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda10;

    invoke-direct {v4, v2}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda10;-><init>(F)V

    .line 676
    invoke-static {v4}, Ljava/util/Comparator;->comparingDouble(Ljava/util/function/ToDoubleFunction;)Ljava/util/Comparator;

    move-result-object v2

    .line 677
    invoke-interface {v2, v0}, Ljava/util/Comparator;->thenComparing(Ljava/util/Comparator;)Ljava/util/Comparator;

    move-result-object v0

    .line 676
    invoke-interface {v3, v0}, Ljava/util/stream/Stream;->min(Ljava/util/Comparator;)Ljava/util/Optional;

    move-result-object v0

    .line 678
    invoke-static {p0}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    new-instance v2, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda8;

    invoke-direct {v2, p0}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda8;-><init>(Ljava/util/List;)V

    invoke-virtual {v0, v2}, Ljava/util/Optional;->map(Ljava/util/function/Function;)Ljava/util/Optional;

    move-result-object v0

    invoke-interface {p0, v1}, Ljava/util/List;->indexOf(Ljava/lang/Object;)I

    move-result p0

    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/util/Optional;->orElse(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/Integer;

    invoke-virtual {p0}, Ljava/lang/Integer;->intValue()I

    move-result p0

    .line 674
    return p0
.end method

.method private static isS25TeleRoute(Ljava/lang/String;)Z
    .locals 2

    .line 147
    sget-object v0, Landroid/os/Build;->MODEL:Ljava/lang/String;

    sget-object v1, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v0, v1}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "SM-S938"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 148
    const-string v0, "5"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, "0/5"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    :cond_0
    const/4 p0, 0x1

    goto :goto_0

    :cond_1
    const/4 p0, 0x0

    .line 147
    :goto_0
    return p0
.end method

.method private static isS25TeleStream(Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 2

    .line 142
    iget v0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/16 v1, 0x20

    if-ne v0, v1, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 143
    invoke-virtual {v0}, Landroid/util/Size;->getWidth()I

    move-result v0

    const/16 v1, 0xff0

    if-ne v0, v1, :cond_0

    iget-object p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    const/16 v0, 0xbf4

    if-ne p0, v0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    .line 142
    :goto_0
    return p0
.end method

.method static synthetic lambda$add$12(Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 0

    .line 454
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->remosaic:Z

    return p0
.end method

.method static synthetic lambda$addRoute$13(Lcom/prismraw/camera/CameraCatalog$Stream;)I
    .locals 0

    .line 471
    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog;->isS25TeleStream(Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result p0

    xor-int/lit8 p0, p0, 0x1

    return p0
.end method

.method static synthetic lambda$addStreams$11(I)[Landroid/util/Size;
    .locals 0

    .line 259
    new-array p0, p0, [Landroid/util/Size;

    return-object p0
.end method

.method static synthetic lambda$discover$14(Lcom/prismraw/camera/CameraEngine$Lens;)I
    .locals 0

    .line 622
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    return p0
.end method

.method static synthetic lambda$discover$15(Lcom/prismraw/camera/CameraEngine$Lens;)D
    .locals 2

    .line 623
    iget v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    const/4 v1, 0x0

    cmpl-float v0, v0, v1

    if-lez v0, :cond_0

    iget p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    goto :goto_0

    :cond_0
    const/high16 v0, 0x447a0000    # 1000.0f

    iget p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->focal:F

    add-float/2addr p0, v0

    :goto_0
    float-to-double v0, p0

    return-wide v0
.end method

.method static synthetic lambda$initialCamera$16(Lcom/prismraw/camera/CameraEngine$Lens;)Z
    .locals 1

    .line 666
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method static synthetic lambda$initialCamera$17(Lcom/prismraw/camera/CameraEngine$Lens;)Z
    .locals 0

    .line 669
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    xor-int/lit8 p0, p0, 0x1

    return p0
.end method

.method static synthetic lambda$initialCamera$18(Ljava/lang/String;Lcom/prismraw/camera/CameraEngine$Lens;)Z
    .locals 2

    .line 674
    iget-boolean v0, p1, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    if-nez v0, :cond_0

    iget-object v0, p1, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    .line 675
    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    iget p0, p1, Lcom/prismraw/camera/CameraEngine$Lens;->focal:F

    const/4 p1, 0x0

    cmpl-float p0, p0, p1

    if-lez p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    .line 674
    :goto_0
    return p0
.end method

.method static synthetic lambda$initialCamera$19(FLcom/prismraw/camera/CameraEngine$Lens;)D
    .locals 0

    .line 676
    iget p1, p1, Lcom/prismraw/camera/CameraEngine$Lens;->focal:F

    sub-float/2addr p1, p0

    invoke-static {p1}, Ljava/lang/Math;->abs(F)F

    move-result p0

    float-to-double p0, p0

    return-wide p0
.end method

.method static synthetic lambda$outputs$0(Lcom/prismraw/camera/CameraCatalog$Stream;Ljava/lang/String;Ljava/lang/String;)Lcom/prismraw/camera/CameraCatalog$Output;
    .locals 2

    .line 65
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result p0

    if-eqz p0, :cond_0

    .line 66
    new-instance p0, Lcom/prismraw/camera/CameraCatalog$Output;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u9ad8\u50cf\u7d20 RAW"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x0

    invoke-direct {p0, p2, p1, v0}, Lcom/prismraw/camera/CameraCatalog$Output;-><init>(Ljava/lang/String;Ljava/lang/String;Lcom/prismraw/camera/VendorDcg;)V

    goto :goto_0

    :cond_0
    sget-object p0, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    .line 65
    :goto_0
    return-object p0
.end method

.method static synthetic lambda$outputs$1(Ljava/lang/String;Ljava/lang/String;)Lcom/prismraw/camera/CameraCatalog$Output;
    .locals 2

    .line 71
    new-instance v0, Lcom/prismraw/camera/CameraCatalog$Output;

    const/4 v1, 0x0

    invoke-direct {v0, p1, p0, v1}, Lcom/prismraw/camera/CameraCatalog$Output;-><init>(Ljava/lang/String;Ljava/lang/String;Lcom/prismraw/camera/VendorDcg;)V

    return-object v0
.end method

.method static synthetic lambda$rawChoices$10(Landroid/util/Size;Landroid/graphics/Rect;Landroid/util/Size;)J
    .locals 0

    .line 217
    invoke-static {p2, p0, p1}, Lcom/prismraw/camera/CameraCatalog;->rank(Landroid/util/Size;Landroid/util/Size;Landroid/graphics/Rect;)J

    move-result-wide p0

    return-wide p0
.end method

.method static synthetic lambda$sessionStreams$3(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Output;Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 1

    .line 104
    const/4 v0, 0x0

    invoke-static {p0, p2, p1, v0}, Lcom/prismraw/camera/CameraCatalog;->supportsSessionStream(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;Z)Z

    move-result p0

    xor-int/lit8 p0, p0, 0x1

    return p0
.end method

.method static synthetic lambda$sessionStreams$4(ZLcom/prismraw/camera/CameraCatalog$Stream;)I
    .locals 1

    .line 107
    if-eqz p0, :cond_0

    invoke-static {p1}, Lcom/prismraw/camera/CameraCatalog;->isS25TeleStream(Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, -0x1

    return p0

    .line 108
    :cond_0
    iget p0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/16 v0, 0x26

    if-ne p0, v0, :cond_1

    const/4 p0, 0x0

    return p0

    .line 109
    :cond_1
    iget p0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/16 p1, 0x25

    if-ne p0, p1, :cond_2

    const/4 p0, 0x1

    goto :goto_0

    :cond_2
    const/4 p0, 0x2

    :goto_0
    return p0
.end method

.method static synthetic lambda$sessionStreams$5(Lcom/prismraw/camera/CameraCatalog$Stream;)J
    .locals 2

    .line 111
    iget-object p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v0

    return-wide v0
.end method

.method static synthetic lambda$sessionStreams$6(Lcom/prismraw/camera/CameraCatalog$Stream;)I
    .locals 0

    .line 112
    iget-object p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result p0

    return p0
.end method

.method static synthetic lambda$sessionStreams$7(Lcom/prismraw/camera/CameraCatalog$Stream;)I
    .locals 0

    .line 113
    iget-object p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    return p0
.end method

.method static synthetic lambda$sessionStreams$8(Lcom/prismraw/camera/CameraCatalog$Stream;)I
    .locals 0

    .line 114
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->motionCamPreview:Z

    xor-int/lit8 p0, p0, 0x1

    return p0
.end method

.method static synthetic lambda$supports$2(Lcom/prismraw/camera/CameraCatalog$Output;Lcom/prismraw/camera/VendorDcg;)Z
    .locals 0

    .line 95
    invoke-virtual {p1}, Lcom/prismraw/camera/VendorDcg;->id()Ljava/lang/String;

    move-result-object p1

    iget-object p0, p0, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    invoke-virtual {p0}, Lcom/prismraw/camera/VendorDcg;->id()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    return p0
.end method

.method static synthetic lambda$supportsBurst$9(Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 2

    .line 157
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p0}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v0

    if-nez v0, :cond_0

    iget v0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    iget-object v1, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 158
    invoke-virtual {v1}, Landroid/util/Size;->getWidth()I

    move-result v1

    iget-object p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    invoke-static {v0, v1, p0}, Lcom/prismraw/camera/JsrSfBurst;->supports(III)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    .line 157
    :goto_0
    return p0
.end method

.method static legacyLensGroup(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;
    .locals 1

    .line 357
    iget v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    invoke-static {v0}, Ljava/lang/Math;->round(F)I

    move-result v0

    invoke-static {p0, v0}, Lcom/prismraw/camera/CameraCatalog;->lensGroup(Lcom/prismraw/camera/CameraEngine$Lens;I)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static lensGroup(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;
    .locals 1

    .line 354
    iget v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->groupFocalLengthMm:I

    invoke-static {p0, v0}, Lcom/prismraw/camera/CameraCatalog;->lensGroup(Lcom/prismraw/camera/CameraEngine$Lens;I)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static lensGroup(Lcom/prismraw/camera/CameraEngine$Lens;I)Ljava/lang/String;
    .locals 1

    .line 365
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    if-eqz v0, :cond_0

    const-string v0, "front"

    goto :goto_0

    :cond_0
    const-string v0, "back"

    .line 366
    :goto_0
    if-lez p1, :cond_1

    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, ":"

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    goto :goto_1

    :cond_1
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, ":id:"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    :goto_1
    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static longEdge(Landroid/util/Size;)I
    .locals 1

    .line 151
    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result v0

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    invoke-static {v0, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    return p0
.end method

.method static main(Ljava/util/List;)I
    .locals 8
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;)I"
        }
    .end annotation

    .line 682
    nop

    .line 683
    const/4 v0, 0x0

    const-wide v1, 0x7fefffffffffffffL    # Double.MAX_VALUE

    move-wide v2, v1

    move v1, v0

    :goto_0
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v4

    if-ge v0, v4, :cond_4

    .line 684
    invoke-interface {p0, v0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 685
    iget-boolean v5, v4, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    if-eqz v5, :cond_0

    goto :goto_2

    .line 686
    :cond_0
    invoke-static {}, Lcom/prismraw/camera/CameraCatalog;->houji()Z

    move-result v5

    if-eqz v5, :cond_1

    const-string v5, "2"

    iget-object v6, v4, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_1

    return v0

    .line 687
    :cond_1
    iget v5, v4, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    const/4 v6, 0x0

    cmpl-float v5, v5, v6

    if-lez v5, :cond_2

    iget v4, v4, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    float-to-double v4, v4

    const-wide/high16 v6, 0x403a000000000000L    # 26.0

    div-double/2addr v4, v6

    invoke-static {v4, v5}, Ljava/lang/Math;->log(D)D

    move-result-wide v4

    invoke-static {v4, v5}, Ljava/lang/Math;->abs(D)D

    move-result-wide v4

    goto :goto_1

    :cond_2
    const-wide/high16 v4, 0x4059000000000000L    # 100.0

    .line 688
    :goto_1
    cmpg-double v6, v4, v2

    if-gez v6, :cond_3

    move v1, v0

    move-wide v2, v4

    .line 683
    :cond_3
    :goto_2
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 690
    :cond_4
    return v1
.end method

.method private static motionCamPreview([Landroid/util/Size;Landroid/util/Size;)Landroid/util/Size;
    .locals 10

    .line 289
    invoke-static {p1}, Lcom/prismraw/camera/CameraCatalog;->aspectRatio(Landroid/util/Size;)F

    move-result p1

    .line 290
    nop

    .line 291
    array-length v0, p0

    const/high16 v1, 0x7fc00000    # Float.NaN

    const/4 v2, 0x0

    move v3, v2

    :goto_0
    if-ge v3, v0, :cond_3

    aget-object v4, p0, v3

    .line 292
    if-eqz v4, :cond_2

    invoke-virtual {v4}, Landroid/util/Size;->getWidth()I

    move-result v5

    if-lez v5, :cond_2

    invoke-virtual {v4}, Landroid/util/Size;->getHeight()I

    move-result v5

    if-gtz v5, :cond_0

    goto :goto_1

    .line 293
    :cond_0
    invoke-static {v4}, Lcom/prismraw/camera/CameraCatalog;->aspectRatio(Landroid/util/Size;)F

    move-result v4

    .line 294
    invoke-static {v1}, Ljava/lang/Float;->isNaN(F)Z

    move-result v5

    if-nez v5, :cond_1

    sub-float v5, v4, p1

    invoke-static {v5}, Ljava/lang/Math;->abs(F)F

    move-result v5

    sub-float v6, v1, p1

    invoke-static {v6}, Ljava/lang/Math;->abs(F)F

    move-result v6

    cmpg-float v5, v5, v6

    if-gez v5, :cond_2

    .line 295
    :cond_1
    move v1, v4

    .line 291
    :cond_2
    :goto_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 298
    :cond_3
    nop

    .line 299
    nop

    .line 300
    array-length p1, p0

    const/4 v0, 0x0

    const-wide/high16 v3, 0x7ff0000000000000L    # Double.POSITIVE_INFINITY

    :goto_2
    if-ge v2, p1, :cond_6

    aget-object v5, p0, v2

    .line 301
    if-eqz v5, :cond_5

    invoke-virtual {v5}, Landroid/util/Size;->getWidth()I

    move-result v6

    if-lez v6, :cond_5

    invoke-virtual {v5}, Landroid/util/Size;->getHeight()I

    move-result v6

    if-lez v6, :cond_5

    .line 302
    invoke-static {v5}, Lcom/prismraw/camera/CameraCatalog;->aspectRatio(Landroid/util/Size;)F

    move-result v6

    sub-float/2addr v6, v1

    invoke-static {v6}, Ljava/lang/Math;->abs(F)F

    move-result v6

    const v7, 0x3c23d70a    # 0.01f

    cmpl-float v6, v6, v7

    if-ltz v6, :cond_4

    goto :goto_3

    .line 303
    :cond_4
    invoke-virtual {v5}, Landroid/util/Size;->getWidth()I

    move-result v6

    add-int/lit16 v6, v6, -0x780

    int-to-double v6, v6

    invoke-virtual {v5}, Landroid/util/Size;->getHeight()I

    move-result v8

    add-int/lit16 v8, v8, -0x438

    int-to-double v8, v8

    invoke-static {v6, v7, v8, v9}, Ljava/lang/Math;->hypot(DD)D

    move-result-wide v6

    .line 304
    cmpg-double v8, v6, v3

    if-gez v8, :cond_5

    .line 305
    nop

    .line 306
    move-object v0, v5

    move-wide v3, v6

    .line 300
    :cond_5
    :goto_3
    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 309
    :cond_6
    return-object v0
.end method

.method static n7DefaultBurstProblem(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/lang/String;
    .locals 7

    .line 172
    nop

    .line 173
    const/4 v0, 0x0

    move-object v1, v0

    :goto_0
    if-eqz p0, :cond_4

    .line 174
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_1
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_3

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 175
    invoke-virtual {v3}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v4

    if-eqz v4, :cond_0

    goto :goto_1

    .line 176
    :cond_0
    iget-object v4, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-static {p0, v3, v4}, Lcom/prismraw/camera/CameraCatalog;->n7StreamProblem(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;)Ljava/lang/String;

    move-result-object v4

    .line 177
    if-nez v4, :cond_1

    sget-object v5, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    const/4 v6, 0x1

    invoke-static {p0, v3, v5, v6}, Lcom/prismraw/camera/CameraCatalog;->supportsSessionStream(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;Z)Z

    move-result v3

    if-eqz v3, :cond_1

    return-object v0

    .line 178
    :cond_1
    if-nez v1, :cond_2

    move-object v1, v4

    .line 179
    :cond_2
    goto :goto_1

    .line 173
    :cond_3
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto :goto_0

    .line 181
    :cond_4
    if-eqz v1, :cond_5

    goto :goto_2

    :cond_5
    const-string v1, "\u7cfb\u7edf\u6ca1\u6709\u5411 JCam 11.3 \u5f00\u653e\u6b64\u955c\u5934\u53ef\u7528\u7684\u666e\u901a RAW \u8fde\u62cd\u4e0e\u53d6\u666f\u7ec4\u5408\u3002"

    :goto_2
    return-object v1
.end method

.method static n7StreamProblem(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Landroid/util/Size;)Ljava/lang/String;
    .locals 1

    .line 164
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v0

    if-nez v0, :cond_0

    const-string p0, "\u7cfb\u7edf\u6ca1\u6709\u5411 JCam 11.3 \u5f00\u653e\u6b64\u955c\u5934\u7684 Camera2 RAW \u8fde\u62cd\u63a5\u53e3\u3002"

    return-object p0

    .line 165
    :cond_0
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result p0

    if-nez p0, :cond_1

    const-string p0, "\u7cfb\u7edf\u6ca1\u6709\u5f00\u653e\u6b64\u955c\u5934\u7684\u624b\u52a8\u66dd\u5149\u63a5\u53e3\uff0c\u65e0\u6cd5\u9501\u5b9a\u8fde\u62cd\u66dd\u5149\u3002"

    return-object p0

    .line 166
    :cond_1
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result p0

    if-eqz p0, :cond_2

    const-string p0, "\u6b64\u955c\u5934\u7684 RAW \u8f93\u51fa\u65e0\u6cd5\u548c\u5b9e\u65f6\u53d6\u666f\u4e00\u8d77\u7528\u4e8e\u8fde\u62cd\u3002"

    return-object p0

    .line 167
    :cond_2
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result p0

    if-eqz p0, :cond_3

    const-string p0, "\u5f53\u524d\u662f\u9ad8\u50cf\u7d20 RAW \u8f93\u51fa\uff0c\u8bf7\u4f7f\u7528\u666e\u901a RAW \u8fde\u62cd\u3002"

    return-object p0

    .line 168
    :cond_3
    iget p0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {p2}, Landroid/util/Size;->getWidth()I

    move-result p1

    invoke-virtual {p2}, Landroid/util/Size;->getHeight()I

    move-result p2

    invoke-static {p0, p1, p2}, Lcom/prismraw/camera/JsrSfBurst;->n7RawProblem(III)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static outputs(Lcom/prismraw/camera/CameraEngine$Lens;)Ljava/util/List;
    .locals 15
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

    .line 57
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 58
    nop

    :goto_0
    if-eqz p0, :cond_a

    .line 59
    new-instance v1, Ljava/util/HashSet;

    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V

    .line 60
    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :cond_0
    :goto_1
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_9

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 61
    invoke-virtual {v3}, Lcom/prismraw/camera/CameraCatalog$Stream;->exactId()Ljava/lang/String;

    move-result-object v4

    invoke-interface {v1, v4}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_1

    goto :goto_1

    .line 62
    :cond_1
    invoke-virtual {v3}, Lcom/prismraw/camera/CameraCatalog$Stream;->outputId()Ljava/lang/String;

    move-result-object v4

    .line 63
    invoke-virtual {v3}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v5

    const-wide v6, 0x412e848000000000L    # 1000000.0

    const-string v8, ""

    if-eqz v5, :cond_2

    .line 64
    sget-object v5, Ljava/util/Locale;->US:Ljava/util/Locale;

    iget-object v9, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-static {v9}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v9

    long-to-double v9, v9

    div-double/2addr v9, v6

    invoke-static {v9, v10}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v9

    iget-object v10, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    filled-new-array {v9, v10}, [Ljava/lang/Object;

    move-result-object v9

    const-string v10, " \u00b7 %.1f MP \u00b7 %s"

    invoke-static {v5, v10, v9}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v5

    goto :goto_2

    :cond_2
    move-object v5, v8

    .line 65
    :goto_2
    new-instance v9, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda13;

    invoke-direct {v9, v3, v5}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda13;-><init>(Lcom/prismraw/camera/CameraCatalog$Stream;Ljava/lang/String;)V

    invoke-interface {v0, v4, v9}, Ljava/util/Map;->computeIfAbsent(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;

    .line 67
    sget-object v9, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 68
    iget v10, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/16 v11, 0x20

    if-ne v10, v11, :cond_3

    const-string v10, "RAW_SENSOR"

    goto :goto_3

    .line 69
    :cond_3
    iget v10, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/16 v12, 0x26

    if-ne v10, v12, :cond_4

    const-string v10, "RAW12"

    goto :goto_3

    :cond_4
    const-string v10, "RAW10"

    :goto_3
    iget-object v12, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    iget-object v13, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 70
    invoke-static {v13}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v13

    long-to-double v13, v13

    div-double/2addr v13, v6

    invoke-static {v13, v14}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v6

    iget-boolean v7, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    if-eqz v7, :cond_5

    const-string v8, " \u00b7 \u6700\u5927\u8bfb\u51fa"

    :cond_5
    filled-new-array {v10, v12, v6, v8}, [Ljava/lang/Object;

    move-result-object v6

    .line 67
    const-string v7, "%s \u00b7 %s \u00b7 %.1f MP%s"

    invoke-static {v9, v7, v6}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v6

    .line 71
    invoke-virtual {v3}, Lcom/prismraw/camera/CameraCatalog$Stream;->exactId()Ljava/lang/String;

    move-result-object v7

    new-instance v8, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda14;

    invoke-direct {v8, v6}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda14;-><init>(Ljava/lang/String;)V

    invoke-interface {v0, v7, v8}, Ljava/util/Map;->computeIfAbsent(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;

    .line 72
    invoke-virtual {v3}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v6

    if-nez v6, :cond_0

    iget v3, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    if-eq v3, v11, :cond_6

    goto/16 :goto_1

    .line 73
    :cond_6
    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine$Lens;->dcgModes:Ljava/util/List;

    invoke-interface {v3}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :goto_4
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_8

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Lcom/prismraw/camera/VendorDcg;

    .line 74
    iget-boolean v7, v6, Lcom/prismraw/camera/VendorDcg;->lofic:Z

    if-eqz v7, :cond_7

    const-string v7, "LOFIC \u00b7 \u5355 RAW \u4f1a\u8bdd\u8bf7\u6c42"

    goto :goto_5

    :cond_7
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "DCG HDR \u00b7 "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v6}, Lcom/prismraw/camera/VendorDcg;->bits()I

    move-result v8

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, " \u4f4d\u8bf7\u6c42"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    .line 75
    :goto_5
    new-instance v8, Lcom/prismraw/camera/CameraCatalog$Output;

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v9, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-direct {v8, v4, v7, v6}, Lcom/prismraw/camera/CameraCatalog$Output;-><init>(Ljava/lang/String;Ljava/lang/String;Lcom/prismraw/camera/VendorDcg;)V

    .line 76
    iget-object v6, v8, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-interface {v0, v6, v8}, Ljava/util/Map;->putIfAbsent(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 77
    goto :goto_4

    .line 78
    :cond_8
    goto/16 :goto_1

    .line 58
    :cond_9
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto/16 :goto_0

    .line 80
    :cond_a
    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0}, Ljava/util/ArrayList;-><init>()V

    .line 81
    sget-object v1, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    iget-object v1, v1, Lcom/prismraw/camera/CameraCatalog$Output;->id:Ljava/lang/String;

    invoke-interface {v0, v1}, Ljava/util/Map;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    if-eqz v1, :cond_b

    sget-object v1, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    invoke-interface {p0, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 82
    :cond_b
    invoke-interface {v0}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-interface {p0, v0}, Ljava/util/List;->addAll(Ljava/util/Collection;)Z

    .line 83
    return-object p0
.end method

.method private static pixels(Landroid/util/Size;)J
    .locals 4

    .line 203
    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result v0

    int-to-long v0, v0

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    int-to-long v2, p0

    mul-long/2addr v0, v2

    return-wide v0
.end method

.method static previewChoices([Landroid/util/Size;Landroid/util/Size;)Ljava/util/List;
    .locals 21
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([",
            "Landroid/util/Size;",
            "Landroid/util/Size;",
            ")",
            "Ljava/util/List<",
            "Landroid/util/Size;",
            ">;"
        }
    .end annotation

    .line 312
    move-object/from16 v0, p0

    new-instance v1, Ljava/util/LinkedHashSet;

    invoke-direct {v1}, Ljava/util/LinkedHashSet;-><init>()V

    .line 313
    invoke-virtual/range {p1 .. p1}, Landroid/util/Size;->getWidth()I

    move-result v2

    int-to-double v2, v2

    invoke-virtual/range {p1 .. p1}, Landroid/util/Size;->getHeight()I

    move-result v4

    int-to-double v4, v4

    div-double/2addr v2, v4

    .line 314
    const/16 v4, 0x3c0

    const/16 v5, 0x280

    const/16 v6, 0x780

    const/16 v7, 0x5a0

    filled-new-array {v6, v7, v4, v5}, [I

    move-result-object v4

    const/4 v8, 0x0

    :goto_0
    const/4 v9, 0x4

    if-ge v8, v9, :cond_9

    aget v9, v4, v8

    .line 315
    nop

    .line 316
    array-length v10, v0

    const-wide v11, 0x7fefffffffffffffL    # Double.MAX_VALUE

    const/4 v13, 0x0

    const/4 v14, 0x0

    :goto_1
    if-ge v14, v10, :cond_7

    aget-object v15, v0, v14

    .line 317
    if-eqz v15, :cond_5

    invoke-virtual {v15}, Landroid/util/Size;->getWidth()I

    move-result v5

    const/4 v6, 0x1

    if-lt v5, v6, :cond_4

    invoke-virtual {v15}, Landroid/util/Size;->getHeight()I

    move-result v5

    if-ge v5, v6, :cond_0

    move-wide/from16 v19, v2

    move/from16 v18, v8

    const/16 v3, 0x780

    goto/16 :goto_3

    .line 318
    :cond_0
    if-eq v9, v7, :cond_1

    invoke-virtual {v15}, Landroid/util/Size;->getWidth()I

    move-result v5

    if-le v5, v9, :cond_1

    move-wide/from16 v19, v2

    move/from16 v18, v8

    const/16 v3, 0x780

    goto :goto_3

    .line 319
    :cond_1
    invoke-virtual {v15}, Landroid/util/Size;->getWidth()I

    move-result v5

    int-to-double v5, v5

    invoke-virtual {v15}, Landroid/util/Size;->getHeight()I

    move-result v7

    move/from16 v18, v8

    int-to-double v7, v7

    div-double/2addr v5, v7

    div-double/2addr v5, v2

    invoke-static {v5, v6}, Ljava/lang/Math;->log(D)D

    move-result-wide v5

    invoke-static {v5, v6}, Ljava/lang/Math;->abs(D)D

    move-result-wide v5

    const-wide/high16 v7, 0x4014000000000000L    # 5.0

    mul-double/2addr v5, v7

    .line 320
    invoke-virtual {v15}, Landroid/util/Size;->getWidth()I

    move-result v7

    int-to-double v7, v7

    move-wide/from16 v19, v2

    int-to-double v2, v9

    div-double/2addr v7, v2

    invoke-static {v7, v8}, Ljava/lang/Math;->log(D)D

    move-result-wide v2

    invoke-static {v2, v3}, Ljava/lang/Math;->abs(D)D

    move-result-wide v2

    add-double/2addr v5, v2

    .line 321
    invoke-virtual {v15}, Landroid/util/Size;->getWidth()I

    move-result v2

    const/16 v3, 0x780

    if-gt v2, v3, :cond_2

    invoke-virtual {v15}, Landroid/util/Size;->getHeight()I

    move-result v2

    const/16 v7, 0x5a0

    if-le v2, v7, :cond_3

    goto :goto_2

    :cond_2
    const/16 v7, 0x5a0

    :goto_2
    const-wide/high16 v16, 0x4024000000000000L    # 10.0

    add-double v5, v5, v16

    .line 322
    :cond_3
    cmpg-double v2, v5, v11

    if-gez v2, :cond_6

    move-wide v11, v5

    move-object v13, v15

    goto :goto_3

    .line 317
    :cond_4
    move-wide/from16 v19, v2

    move/from16 v18, v8

    const/16 v3, 0x780

    goto :goto_3

    :cond_5
    move-wide/from16 v19, v2

    move v3, v6

    move/from16 v18, v8

    .line 316
    :cond_6
    :goto_3
    add-int/lit8 v14, v14, 0x1

    move v6, v3

    move/from16 v8, v18

    move-wide/from16 v2, v19

    goto/16 :goto_1

    .line 324
    :cond_7
    move-wide/from16 v19, v2

    move v3, v6

    move/from16 v18, v8

    if-eqz v13, :cond_8

    invoke-virtual {v1, v13}, Ljava/util/LinkedHashSet;->add(Ljava/lang/Object;)Z

    .line 314
    :cond_8
    add-int/lit8 v8, v18, 0x1

    move v6, v3

    move-wide/from16 v2, v19

    goto/16 :goto_0

    .line 326
    :cond_9
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    return-object v0
.end method

.method private static rank(Landroid/util/Size;Landroid/util/Size;Landroid/graphics/Rect;)J
    .locals 4

    .line 205
    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v0

    .line 206
    invoke-virtual {p0, p1}, Landroid/util/Size;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_1

    if-eqz p2, :cond_0

    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result p1

    invoke-virtual {p2}, Landroid/graphics/Rect;->width()I

    move-result v2

    if-ne p1, v2, :cond_0

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p1

    invoke-virtual {p2}, Landroid/graphics/Rect;->height()I

    move-result p2

    if-ne p1, p2, :cond_0

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p1, 0x1

    .line 207
    :goto_1
    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result p2

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    invoke-static {p2, p0}, Lcom/prismraw/camera/ColorDng;->supports(II)Z

    move-result p0

    if-eqz p0, :cond_2

    const-wide/32 v2, 0x5f5e100

    :goto_2
    add-long/2addr v0, v2

    goto :goto_3

    :cond_2
    const-wide/32 v2, 0xf42400

    cmp-long p0, v0, v2

    if-gtz p0, :cond_3

    const-wide/32 v2, 0x2faf080

    goto :goto_2

    :cond_3
    neg-long v0, v0

    .line 208
    :goto_3
    if-eqz p1, :cond_4

    const-wide/32 p0, 0x11e1a300

    add-long/2addr v0, p0

    :cond_4
    return-wide v0
.end method

.method static rawChoices([Landroid/util/Size;[Landroid/util/Size;Landroid/util/Size;Landroid/graphics/Rect;I)Ljava/util/List;
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([",
            "Landroid/util/Size;",
            "[",
            "Landroid/util/Size;",
            "Landroid/util/Size;",
            "Landroid/graphics/Rect;",
            "I)",
            "Ljava/util/List<",
            "Landroid/util/Size;",
            ">;"
        }
    .end annotation

    .line 211
    new-instance v0, Ljava/util/LinkedHashSet;

    invoke-direct {v0}, Ljava/util/LinkedHashSet;-><init>()V

    .line 212
    filled-new-array {p0, p1}, [[Landroid/util/Size;

    move-result-object p1

    const/4 v1, 0x0

    move v2, v1

    :goto_0
    const/4 v3, 0x2

    if-ge v2, v3, :cond_3

    aget-object v3, p1, v2

    if-eqz v3, :cond_2

    array-length v4, v3

    move v5, v1

    :goto_1
    if-ge v5, v4, :cond_2

    aget-object v6, v3, v5

    .line 213
    invoke-static {v6, p4}, Lcom/prismraw/camera/CameraCatalog;->validRawSize(Landroid/util/Size;I)Z

    move-result v7

    if-eqz v7, :cond_1

    invoke-static {v6}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v7

    const-wide/32 v9, 0x1e84800

    cmp-long v7, v7, v9

    if-lez v7, :cond_0

    goto :goto_2

    .line 214
    :cond_0
    invoke-interface {v0, v6}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 212
    :cond_1
    :goto_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_1

    :cond_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 216
    :cond_3
    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1, v0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 217
    new-instance p4, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda24;

    invoke-direct {p4, p2, p3}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda24;-><init>(Landroid/util/Size;Landroid/graphics/Rect;)V

    invoke-static {p4}, Ljava/util/Comparator;->comparingLong(Ljava/util/function/ToLongFunction;)Ljava/util/Comparator;

    move-result-object p2

    invoke-interface {p2}, Ljava/util/Comparator;->reversed()Ljava/util/Comparator;

    move-result-object p2

    invoke-interface {p1, p2}, Ljava/util/List;->sort(Ljava/util/Comparator;)V

    .line 219
    new-instance p2, Ljava/util/LinkedHashSet;

    invoke-direct {p2}, Ljava/util/LinkedHashSet;-><init>()V

    .line 220
    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result p3

    if-nez p3, :cond_6

    .line 221
    invoke-interface {p1, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Landroid/util/Size;

    invoke-virtual {p2, p3}, Ljava/util/LinkedHashSet;->add(Ljava/lang/Object;)Z

    .line 222
    if-eqz p0, :cond_5

    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p3

    :cond_4
    invoke-interface {p3}, Ljava/util/Iterator;->hasNext()Z

    move-result p4

    if-eqz p4, :cond_5

    invoke-interface {p3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p4

    check-cast p4, Landroid/util/Size;

    invoke-static {p0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0, p4}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    invoke-virtual {p2, p4}, Ljava/util/LinkedHashSet;->add(Ljava/lang/Object;)Z

    .line 223
    :cond_5
    new-instance p0, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda1;

    invoke-direct {p0}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda1;-><init>()V

    invoke-static {p0}, Ljava/util/Comparator;->comparingLong(Ljava/util/function/ToLongFunction;)Ljava/util/Comparator;

    move-result-object p0

    invoke-static {p1, p0}, Ljava/util/Collections;->min(Ljava/util/Collection;Ljava/util/Comparator;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/util/Size;

    invoke-virtual {p2, p0}, Ljava/util/LinkedHashSet;->add(Ljava/lang/Object;)Z

    .line 224
    invoke-virtual {p2, p1}, Ljava/util/LinkedHashSet;->addAll(Ljava/util/Collection;)Z

    .line 226
    :cond_6
    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0, p2}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    return-object p0
.end method

.method private static reportRejected(Lorg/json/JSONArray;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/params/StreamConfigurationMap;)V
    .locals 10

    .line 545
    :try_start_0
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "id"

    invoke-virtual {v0, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "openId"

    invoke-virtual {v0, v1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "excluded"

    invoke-virtual {v0, v1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p3

    .line 546
    if-eqz p4, :cond_4

    .line 547
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 548
    const/16 v1, 0x25

    const/16 v2, 0x20

    const/16 v3, 0x26

    filled-new-array {v2, v3, v1}, [I

    move-result-object v1

    const/4 v2, 0x0

    move v3, v2

    :goto_0
    const/4 v4, 0x3

    if-ge v3, v4, :cond_3

    aget v4, v1, v3

    .line 549
    new-instance v5, Ljava/util/LinkedHashSet;

    invoke-direct {v5}, Ljava/util/LinkedHashSet;-><init>()V

    .line 550
    const/4 v6, 0x2

    new-array v7, v6, [Z

    fill-array-data v7, :array_0

    move v8, v2

    :goto_1
    if-ge v8, v6, :cond_1

    aget-boolean v9, v7, v8

    .line 551
    invoke-static {p4, v4, v9}, Lcom/prismraw/camera/CameraCatalog;->sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;

    move-result-object v9

    .line 552
    if-eqz v9, :cond_0

    invoke-static {v9}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v9

    invoke-interface {v5, v9}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 550
    :cond_0
    add-int/lit8 v8, v8, 0x1

    goto :goto_1

    .line 554
    :cond_1
    invoke-interface {v5}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v5

    :goto_2
    invoke-interface {v5}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_2

    invoke-interface {v5}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Landroid/util/Size;

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, "/"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v0, v6}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    goto :goto_2

    .line 548
    :cond_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 556
    :cond_3
    const-string p4, "advertisedRaw"

    invoke-virtual {p3, p4, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 558
    :cond_4
    invoke-virtual {p0, p3}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    .line 561
    goto :goto_3

    .line 559
    :catch_0
    move-exception p0

    .line 560
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string p4, "Cannot record camera route "

    invoke-virtual {p3, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, " / "

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "JCam"

    invoke-static {p2, p1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 562
    :goto_3
    return-void

    :array_0
    .array-data 1
        0x0t
        0x1t
    .end array-data
.end method

.method static sessionStreams(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Output;Z)Ljava/util/List;
    .locals 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            "Lcom/prismraw/camera/CameraCatalog$Output;",
            "Z)",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Stream;",
            ">;"
        }
    .end annotation

    .line 99
    if-eqz p2, :cond_0

    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    return-object p0

    .line 100
    :cond_0
    new-instance p2, Ljava/util/ArrayList;

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    invoke-direct {p2, v0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 102
    new-instance v0, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda16;

    invoke-direct {v0}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda16;-><init>()V

    invoke-static {v0}, Ljava/util/Comparator;->comparing(Ljava/util/function/Function;)Ljava/util/Comparator;

    move-result-object v0

    invoke-interface {p2, v0}, Ljava/util/List;->sort(Ljava/util/Comparator;)V

    .line 103
    sget-object v0, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    if-eq p1, v0, :cond_1

    return-object p2

    .line 104
    :cond_1
    new-instance v0, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda17;

    invoke-direct {v0, p0, p1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda17;-><init>(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Output;)V

    invoke-interface {p2, v0}, Ljava/util/List;->removeIf(Ljava/util/function/Predicate;)Z

    .line 105
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->routeId()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog;->isS25TeleRoute(Ljava/lang/String;)Z

    move-result p0

    .line 106
    new-instance p1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda16;

    invoke-direct {p1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda16;-><init>()V

    invoke-static {p1}, Ljava/util/Comparator;->comparing(Ljava/util/function/Function;)Ljava/util/Comparator;

    move-result-object p1

    new-instance v0, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda18;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda18;-><init>(Z)V

    invoke-interface {p1, v0}, Ljava/util/Comparator;->thenComparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object p0

    new-instance p1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda19;

    invoke-direct {p1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda19;-><init>()V

    .line 111
    invoke-static {p1}, Ljava/util/Comparator;->comparingLong(Ljava/util/function/ToLongFunction;)Ljava/util/Comparator;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Comparator;->reversed()Ljava/util/Comparator;

    move-result-object p1

    invoke-interface {p0, p1}, Ljava/util/Comparator;->thenComparing(Ljava/util/Comparator;)Ljava/util/Comparator;

    move-result-object p0

    new-instance p1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda20;

    invoke-direct {p1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda20;-><init>()V

    .line 112
    invoke-static {p1}, Ljava/util/Comparator;->comparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Comparator;->reversed()Ljava/util/Comparator;

    move-result-object p1

    invoke-interface {p0, p1}, Ljava/util/Comparator;->thenComparing(Ljava/util/Comparator;)Ljava/util/Comparator;

    move-result-object p0

    new-instance p1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda21;

    invoke-direct {p1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda21;-><init>()V

    .line 113
    invoke-static {p1}, Ljava/util/Comparator;->comparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Comparator;->reversed()Ljava/util/Comparator;

    move-result-object p1

    invoke-interface {p0, p1}, Ljava/util/Comparator;->thenComparing(Ljava/util/Comparator;)Ljava/util/Comparator;

    move-result-object p0

    new-instance p1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda22;

    invoke-direct {p1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda22;-><init>()V

    .line 114
    invoke-interface {p0, p1}, Ljava/util/Comparator;->thenComparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object p0

    .line 106
    invoke-interface {p2, p0}, Ljava/util/List;->sort(Ljava/util/Comparator;)V

    .line 115
    invoke-interface {p2}, Ljava/util/List;->isEmpty()Z

    move-result p0

    if-eqz p0, :cond_2

    return-object p2

    .line 116
    :cond_2
    const/4 p0, 0x0

    invoke-interface {p2, p0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 117
    iget-object v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-static {v0}, Lcom/prismraw/camera/CameraCatalog;->longEdge(Landroid/util/Size;)I

    move-result v0

    const/16 v1, 0x1b58

    if-ge v0, v1, :cond_3

    return-object p2

    .line 118
    :cond_3
    iget-object v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-static {v0}, Lcom/prismraw/camera/CameraCatalog;->aspectRatio(Landroid/util/Size;)F

    move-result v0

    .line 119
    invoke-interface {p2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_0
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_7

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 120
    invoke-virtual {v3}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v4

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v5

    if-ne v4, v5, :cond_6

    iget v4, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    iget v5, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    if-ne v4, v5, :cond_6

    iget-object v4, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-static {v4}, Lcom/prismraw/camera/CameraCatalog;->longEdge(Landroid/util/Size;)I

    move-result v4

    if-ge v4, v1, :cond_6

    iget-object v4, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 121
    invoke-static {v4}, Lcom/prismraw/camera/CameraCatalog;->aspectRatio(Landroid/util/Size;)F

    move-result v4

    sub-float/2addr v4, v0

    invoke-static {v4}, Ljava/lang/Math;->abs(F)F

    move-result v4

    const v5, 0x3c23d70a    # 0.01f

    cmpg-float v4, v4, v5

    if-gtz v4, :cond_6

    .line 122
    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    .line 123
    invoke-interface {p2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_5

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 124
    invoke-virtual {v1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v2

    invoke-virtual {v3}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v4

    if-ne v2, v4, :cond_4

    iget v2, v1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    iget v4, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    if-ne v2, v4, :cond_4

    iget-object v2, v1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    iget-object v4, v3, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 125
    invoke-virtual {v2, v4}, Landroid/util/Size;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_4

    invoke-interface {p1, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 126
    :cond_4
    goto :goto_1

    .line 127
    :cond_5
    invoke-interface {p2, p1}, Ljava/util/List;->removeAll(Ljava/util/Collection;)Z

    .line 128
    invoke-interface {p2, p0, p1}, Ljava/util/List;->addAll(ILjava/util/Collection;)Z

    .line 129
    goto :goto_2

    .line 131
    :cond_6
    goto :goto_0

    .line 132
    :cond_7
    :goto_2
    return-object p2
.end method

.method private static sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;
    .locals 0

    .line 329
    if-eqz p2, :cond_0

    :try_start_0
    invoke-virtual {p0, p1}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getHighResolutionOutputSizes(I)[Landroid/util/Size;

    move-result-object p0

    goto :goto_0

    :cond_0
    invoke-virtual {p0, p1}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(I)[Landroid/util/Size;

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    :goto_0
    return-object p0

    .line 330
    :catch_0
    move-exception p0

    const/4 p0, 0x0

    return-object p0
.end method

.method static supports(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;)Z
    .locals 3

    .line 87
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_1

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p2, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v0, :cond_0

    iget-object v0, p2, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-eqz v0, :cond_1

    .line 88
    :cond_0
    return v1

    .line 89
    :cond_1
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v0

    if-eqz v0, :cond_3

    iget-object v0, p2, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v0, :cond_2

    iget-object v0, p2, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-eqz v0, :cond_3

    :cond_2
    return v1

    .line 90
    :cond_3
    iget-boolean v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->remosaic:Z

    if-eqz v0, :cond_5

    iget-object v0, p2, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-nez v0, :cond_4

    iget-object v0, p2, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-eqz v0, :cond_5

    :cond_4
    return v1

    .line 91
    :cond_5
    iget-object v0, p2, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    if-eqz v0, :cond_6

    iget-object p2, p2, Lcom/prismraw/camera/CameraCatalog$Output;->profile:Lcom/prismraw/camera/CameraProfile;

    invoke-virtual {p2, p0, p1}, Lcom/prismraw/camera/CameraProfile;->supports(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result p0

    return p0

    .line 92
    :cond_6
    iget-boolean v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->preferredPreview:Z

    if-nez v0, :cond_7

    return v1

    .line 93
    :cond_7
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->outputId()Ljava/lang/String;

    move-result-object v0

    iget-object v2, p2, Lcom/prismraw/camera/CameraCatalog$Output;->rawId:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_8

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->exactId()Ljava/lang/String;

    move-result-object v0

    iget-object v2, p2, Lcom/prismraw/camera/CameraCatalog$Output;->rawId:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_9

    :cond_8
    iget-object v0, p2, Lcom/prismraw/camera/CameraCatalog$Output;->dcg:Lcom/prismraw/camera/VendorDcg;

    if-eqz v0, :cond_a

    iget p1, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/16 v0, 0x20

    if-ne p1, v0, :cond_9

    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->dcgModes:Ljava/util/List;

    .line 95
    invoke-interface {p0}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object p0

    new-instance p1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda15;

    invoke-direct {p1, p2}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda15;-><init>(Lcom/prismraw/camera/CameraCatalog$Output;)V

    invoke-interface {p0, p1}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result p0

    if-eqz p0, :cond_9

    goto :goto_0

    :cond_9
    goto :goto_1

    :cond_a
    :goto_0
    const/4 v1, 0x1

    .line 93
    :goto_1
    return v1
.end method

.method static supportsBurst(Lcom/prismraw/camera/CameraEngine$Lens;)Z
    .locals 2

    .line 156
    nop

    :goto_0
    if-eqz p0, :cond_1

    .line 157
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v0

    new-instance v1, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda25;

    invoke-direct {v1}, Lcom/prismraw/camera/CameraCatalog$$ExternalSyntheticLambda25;-><init>()V

    invoke-interface {v0, v1}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 158
    const/4 p0, 0x1

    return p0

    .line 156
    :cond_0
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto :goto_0

    .line 160
    :cond_1
    const/4 p0, 0x0

    return p0
.end method

.method static supportsDefaultNight(Lcom/prismraw/camera/CameraEngine$Lens;)Z
    .locals 3

    .line 195
    nop

    :goto_0
    if-eqz p0, :cond_2

    .line 196
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 197
    sget-object v2, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    invoke-static {p0, v1, v2}, Lcom/prismraw/camera/CameraCatalog;->supports(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;)Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-static {p0, v1}, Lcom/prismraw/camera/CameraCatalog;->supportsNight(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result v1

    if-eqz v1, :cond_0

    const/4 p0, 0x1

    return p0

    .line 198
    :cond_0
    goto :goto_1

    .line 195
    :cond_1
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto :goto_0

    .line 200
    :cond_2
    const/4 p0, 0x0

    return p0
.end method

.method static supportsLogicalOutputs(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 4

    .line 333
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_7

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v2, p0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_7

    iget-boolean v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    if-nez v0, :cond_7

    iget-boolean v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->remosaic:Z

    if-eqz v0, :cond_0

    goto :goto_1

    .line 335
    :cond_0
    :try_start_0
    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/hardware/camera2/params/StreamConfigurationMap;

    .line 336
    if-nez p0, :cond_1

    return v1

    .line 337
    :cond_1
    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v0

    if-nez v0, :cond_3

    .line 338
    const-class v0, Landroid/graphics/SurfaceTexture;

    invoke-virtual {p0, v0}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(Ljava/lang/Class;)[Landroid/util/Size;

    move-result-object v0

    .line 339
    if-eqz v0, :cond_2

    invoke-static {v0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    iget-object v2, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->preview:Landroid/util/Size;

    invoke-interface {v0, v2}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_3

    :cond_2
    return v1

    .line 341
    :cond_3
    iget v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-static {p0, v0, v1}, Lcom/prismraw/camera/CameraCatalog;->sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;

    move-result-object v0

    .line 342
    iget v2, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/4 v3, 0x1

    invoke-static {p0, v2, v3}, Lcom/prismraw/camera/CameraCatalog;->sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;

    move-result-object p0

    .line 343
    if-eqz v0, :cond_4

    invoke-static {v0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    iget-object v2, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-interface {v0, v2}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_5

    :cond_4
    if-eqz p0, :cond_6

    .line 344
    invoke-static {p0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object p0

    iget-object p1, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-interface {p0, p1}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result p0
    :try_end_0
    .catch Ljava/lang/IllegalArgumentException; {:try_start_0 .. :try_end_0} :catch_0

    if-eqz p0, :cond_6

    :cond_5
    move v1, v3

    goto :goto_0

    :cond_6
    nop

    .line 343
    :goto_0
    return v1

    .line 345
    :catch_0
    move-exception p0

    .line 346
    return v1

    .line 333
    :cond_7
    :goto_1
    return v1
.end method

.method static supportsNight(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 2

    .line 190
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    if-nez v0, :cond_0

    iget-object v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v0}, Landroid/util/Size;->getWidth()I

    move-result v0

    const/16 v1, 0x2000

    if-gt v0, v1, :cond_0

    iget-object v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v0}, Landroid/util/Size;->getHeight()I

    move-result v0

    if-gt v0, v1, :cond_0

    .line 191
    invoke-static {p0, p1}, Lcom/prismraw/camera/CameraCatalog;->supportsVivoBurst(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    .line 190
    :goto_0
    return p0
.end method

.method static supportsSessionStream(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;Z)Z
    .locals 1

    .line 136
    if-eqz p3, :cond_1

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v0

    if-nez v0, :cond_1

    :cond_0
    const/4 p0, 0x0

    return p0

    .line 137
    :cond_1
    if-nez p3, :cond_2

    sget-object p3, Lcom/prismraw/camera/CameraCatalog$Output;->DEFAULT:Lcom/prismraw/camera/CameraCatalog$Output;

    if-ne p2, p3, :cond_2

    iget-boolean p3, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->motionCamPreview:Z

    if-eqz p3, :cond_2

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result p3

    if-nez p3, :cond_2

    const/4 p0, 0x1

    return p0

    .line 138
    :cond_2
    invoke-static {p0, p1, p2}, Lcom/prismraw/camera/CameraCatalog;->supports(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;Lcom/prismraw/camera/CameraCatalog$Output;)Z

    move-result p0

    return p0
.end method

.method static supportsVivoBurst(Lcom/prismraw/camera/CameraEngine$Lens;Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 2

    .line 185
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->rawViewfinder()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p1}, Lcom/prismraw/camera/CameraCatalog$Stream;->highResolution()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    iget v0, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    iget-object v1, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 186
    invoke-virtual {v1}, Landroid/util/Size;->getWidth()I

    move-result v1

    iget-object p1, p1, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {p1}, Landroid/util/Size;->getHeight()I

    move-result p1

    .line 185
    invoke-static {p0, v0, v1, p1}, Lcom/prismraw/camera/VivoHdrBurst;->supports(Landroid/hardware/camera2/CameraCharacteristics;III)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method private static validRawSize(Landroid/util/Size;I)Z
    .locals 6

    .line 230
    if-eqz p0, :cond_1

    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result v0

    const/16 v1, 0x20

    if-lt v0, v1, :cond_1

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result v0

    if-lt v0, v1, :cond_1

    .line 231
    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog;->pixels(Landroid/util/Size;)J

    move-result-wide v2

    const-wide/32 v4, 0x3fffffff

    cmp-long v0, v2, v4

    if-gtz v0, :cond_1

    if-eq p1, v1, :cond_0

    .line 233
    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result p1

    rem-int/lit8 p1, p1, 0x4

    if-nez p1, :cond_1

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    rem-int/lit8 p0, p0, 0x2

    if-nez p0, :cond_1

    :cond_0
    const/4 p0, 0x1

    goto :goto_0

    :cond_1
    const/4 p0, 0x0

    .line 230
    :goto_0
    return p0
.end method
