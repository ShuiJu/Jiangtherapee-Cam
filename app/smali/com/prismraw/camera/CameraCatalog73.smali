.class final Lcom/prismraw/camera/CameraCatalog73;
.super Ljava/lang/Object;
.source "CameraCatalog.java"


# direct methods
.method public static synthetic $r8$lambda$6GKBuJuD2RpIqJpcYtKi07AJzI8(Landroid/util/Size;)J
    .locals 2

    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog73;->pixels(Landroid/util/Size;)J

    move-result-wide v0

    return-wide v0
.end method

.method private static add(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/Map;Lorg/json/JSONArray;)V
    .locals 29
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/hardware/camera2/CameraManager;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/lang/Integer;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Lcom/prismraw/camera/CameraEngine$Lens;",
            ">;",
            "Lorg/json/JSONArray;",
            ")V"
        }
    .end annotation

    .line 208
    move-object/from16 v9, p1

    move-object/from16 v10, p2

    move-object/from16 v11, p4

    const-string v12, "/"

    :try_start_0
    invoke-virtual/range {p0 .. p1}, Landroid/hardware/camera2/CameraManager;->getCameraCharacteristics(Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;

    move-result-object v13

    .line 209
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    .line 210
    if-nez v1, :cond_0

    move-object/from16 v14, p3

    goto :goto_0

    :cond_0
    move-object v14, v1

    .line 211
    :goto_0
    if-eqz v14, :cond_21

    invoke-virtual {v14}, Ljava/lang/Integer;->intValue()I

    move-result v1

    const/4 v15, 0x1

    if-eq v1, v15, :cond_1

    invoke-virtual {v14}, Ljava/lang/Integer;->intValue()I

    move-result v1

    if-eqz v1, :cond_1

    goto/16 :goto_13

    .line 212
    :cond_1
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_COLOR_FILTER_ARRANGEMENT:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    move-object v8, v1

    check-cast v8, Ljava/lang/Integer;

    .line 213
    if-eqz v8, :cond_20

    invoke-virtual {v8}, Ljava/lang/Integer;->intValue()I

    move-result v1

    if-ltz v1, :cond_20

    invoke-virtual {v8}, Ljava/lang/Integer;->intValue()I

    move-result v1

    const/4 v7, 0x3

    if-le v1, v7, :cond_2

    goto/16 :goto_12

    .line 214
    :cond_2
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    move-object v6, v1

    check-cast v6, Landroid/hardware/camera2/params/StreamConfigurationMap;

    .line 215
    if-nez v6, :cond_3

    return-void

    .line 216
    :cond_3
    invoke-virtual/range {p1 .. p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_4

    move-object v5, v13

    goto :goto_1

    :cond_4
    move-object/from16 v1, p0

    invoke-virtual {v1, v10}, Landroid/hardware/camera2/CameraManager;->getCameraCharacteristics(Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;

    move-result-object v1

    move-object v5, v1

    .line 217
    :goto_1
    const-class v1, Landroid/graphics/SurfaceTexture;

    invoke-virtual {v6, v1}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(Ljava/lang/Class;)[Landroid/util/Size;

    move-result-object v1

    .line 218
    if-eqz v1, :cond_5

    array-length v2, v1

    if-nez v2, :cond_6

    :cond_5
    invoke-virtual/range {p1 .. p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_6

    .line 219
    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v5, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/hardware/camera2/params/StreamConfigurationMap;

    .line 220
    if-eqz v2, :cond_6

    const-class v1, Landroid/graphics/SurfaceTexture;

    invoke-virtual {v2, v1}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(Ljava/lang/Class;)[Landroid/util/Size;

    move-result-object v1

    move-object v4, v1

    goto :goto_2

    .line 222
    :cond_6
    move-object v4, v1

    :goto_2
    if-eqz v4, :cond_1f

    array-length v1, v4

    if-nez v1, :cond_7

    goto/16 :goto_11

    .line 224
    :cond_7
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x1f

    if-lt v1, v2, :cond_8

    invoke-virtual {v5}, Landroid/hardware/camera2/CameraCharacteristics;->getAvailableCaptureRequestKeys()Ljava/util/List;

    move-result-object v1

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->SENSOR_PIXEL_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-interface {v1, v2}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_8

    .line 225
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SCALER_STREAM_CONFIGURATION_MAP_MAXIMUM_RESOLUTION:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/hardware/camera2/params/StreamConfigurationMap;

    goto :goto_3

    :cond_8
    const/4 v1, 0x0

    :goto_3
    move-object/from16 v16, v1

    .line 226
    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V

    .line 227
    invoke-virtual {v13}, Landroid/hardware/camera2/CameraCharacteristics;->getAvailableCaptureResultKeys()Ljava/util/List;

    move-result-object v1

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->SENSOR_DYNAMIC_WHITE_LEVEL:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-interface {v1, v2}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v17

    .line 228
    const/16 v2, 0x25

    const/16 v1, 0x20

    const/16 v15, 0x26

    filled-new-array {v1, v15, v2}, [I

    move-result-object v15

    const/4 v1, 0x0

    :goto_4
    if-ge v1, v7, :cond_11

    move-object/from16 v19, v8

    aget v8, v15, v1

    .line 229
    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_WHITE_LEVEL:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Integer;

    .line 230
    const/16 v7, 0x20

    if-eq v8, v7, :cond_f

    if-eqz v2, :cond_a

    .line 231
    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v18

    if-lez v18, :cond_a

    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v2

    const/16 v7, 0x25

    if-ne v8, v7, :cond_9

    const/16 v22, 0x400

    goto :goto_5

    :cond_9
    const/16 v22, 0x1000

    :goto_5
    move/from16 v7, v22

    if-lt v2, v7, :cond_b

    :cond_a
    if-eqz v17, :cond_e

    :cond_b
    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_BLACK_LEVEL_PATTERN:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 232
    invoke-virtual {v13, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    if-eqz v2, :cond_d

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_COLOR_TRANSFORM1:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 233
    invoke-virtual {v13, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    if-eqz v2, :cond_c

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_REFERENCE_ILLUMINANT1:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 234
    invoke-virtual {v13, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    if-nez v2, :cond_f

    move/from16 v18, v1

    move-object/from16 p0, v3

    move-object/from16 v25, v4

    move-object/from16 v26, v5

    move-object/from16 v27, v6

    move-object/from16 v24, v15

    const/4 v15, 0x0

    const/16 v20, 0x25

    const/16 v21, 0x3

    const/16 v23, 0x20

    goto/16 :goto_6

    .line 233
    :cond_c
    move/from16 v18, v1

    move-object/from16 p0, v3

    move-object/from16 v25, v4

    move-object/from16 v26, v5

    move-object/from16 v27, v6

    move-object/from16 v24, v15

    const/4 v15, 0x0

    const/16 v20, 0x25

    const/16 v21, 0x3

    const/16 v23, 0x20

    goto/16 :goto_6

    .line 232
    :cond_d
    move/from16 v18, v1

    move-object/from16 p0, v3

    move-object/from16 v25, v4

    move-object/from16 v26, v5

    move-object/from16 v27, v6

    move-object/from16 v24, v15

    const/4 v15, 0x0

    const/16 v20, 0x25

    const/16 v21, 0x3

    const/16 v23, 0x20

    goto :goto_6

    .line 231
    :cond_e
    move/from16 v18, v1

    move-object/from16 p0, v3

    move-object/from16 v25, v4

    move-object/from16 v26, v5

    move-object/from16 v27, v6

    move-object/from16 v24, v15

    const/4 v15, 0x0

    const/16 v20, 0x25

    const/16 v21, 0x3

    const/16 v23, 0x20

    goto :goto_6

    .line 235
    :cond_f
    invoke-virtual/range {p1 .. p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    const/16 v22, 0x0

    move/from16 v18, v1

    const/16 v23, 0x20

    move-object v1, v3

    move-object/from16 v24, v15

    const/4 v15, 0x0

    const/16 v20, 0x25

    move-object v2, v6

    move-object/from16 p0, v3

    move-object v3, v4

    move-object/from16 v25, v4

    move-object v4, v13

    move-object/from16 v26, v5

    move v5, v8

    move-object/from16 v27, v6

    move/from16 v6, v22

    const/16 v21, 0x3

    invoke-static/range {v1 .. v7}, Lcom/prismraw/camera/CameraCatalog73;->addStreams(Ljava/util/List;Landroid/hardware/camera2/params/StreamConfigurationMap;[Landroid/util/Size;Landroid/hardware/camera2/CameraCharacteristics;IZZ)V

    .line 236
    if-eqz v16, :cond_10

    invoke-virtual/range {p1 .. p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    const/4 v6, 0x1

    move-object/from16 v1, p0

    move-object/from16 v2, v16

    move-object/from16 v3, v25

    move-object v4, v13

    move v5, v8

    invoke-static/range {v1 .. v7}, Lcom/prismraw/camera/CameraCatalog73;->addStreams(Ljava/util/List;Landroid/hardware/camera2/params/StreamConfigurationMap;[Landroid/util/Size;Landroid/hardware/camera2/CameraCharacteristics;IZZ)V

    .line 228
    :cond_10
    :goto_6
    add-int/lit8 v1, v18, 0x1

    move-object/from16 v3, p0

    move-object/from16 v8, v19

    move/from16 v7, v21

    move-object/from16 v15, v24

    move-object/from16 v4, v25

    move-object/from16 v5, v26

    move-object/from16 v6, v27

    goto/16 :goto_4

    .line 238
    :cond_11
    move-object/from16 p0, v3

    move-object/from16 v26, v5

    move-object/from16 v19, v8

    const/4 v15, 0x0

    invoke-interface/range {p0 .. p0}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_12

    return-void

    .line 239
    :cond_12
    const-string v1, "5"

    invoke-virtual {v1, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_13

    .line 240
    new-instance v1, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda0;

    invoke-direct {v1}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda0;-><init>()V

    invoke-static {v1}, Ljava/util/Comparator;->comparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object v1

    move-object/from16 v8, p0

    invoke-interface {v8, v1}, Ljava/util/List;->sort(Ljava/util/Comparator;)V

    goto :goto_7

    .line 239
    :cond_13
    move-object/from16 v8, p0

    .line 243
    :goto_7
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->LENS_INFO_AVAILABLE_FOCAL_LENGTHS:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [F

    .line 244
    new-instance v7, Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz v1, :cond_15

    array-length v2, v1

    if-nez v2, :cond_14

    goto :goto_8

    :cond_14
    aget v1, v1, v15

    goto :goto_9

    :cond_15
    :goto_8
    const/4 v1, 0x0

    :goto_9
    move/from16 v16, v1

    invoke-virtual {v14}, Ljava/lang/Integer;->intValue()I

    move-result v17

    move-object v1, v7

    move-object/from16 v2, p1

    move-object/from16 v3, p2

    move-object v4, v13

    move-object/from16 v5, v26

    move-object v6, v8

    move-object v15, v7

    move/from16 v7, v16

    move-object/from16 v16, v14

    move-object/from16 v28, v19

    move-object v14, v8

    move/from16 v8, v17

    invoke-direct/range {v1 .. v8}, Lcom/prismraw/camera/CameraEngine$Lens;-><init>(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;Ljava/util/List;FI)V

    .line 245
    invoke-interface {v11, v9}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/prismraw/camera/CameraEngine$Lens;

    .line 246
    if-nez v1, :cond_16

    invoke-interface {v11, v9, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    goto :goto_b

    .line 248
    :cond_16
    :goto_a
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v2, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_17

    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    if-eqz v2, :cond_17

    iget-object v1, v1, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    goto :goto_a

    .line 249
    :cond_17
    iget-object v2, v1, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v2, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_18

    return-void

    .line 250
    :cond_18
    iput-object v15, v1, Lcom/prismraw/camera/CameraEngine$Lens;->alternative:Lcom/prismraw/camera/CameraEngine$Lens;

    .line 252
    :goto_b
    const/4 v1, 0x0

    invoke-interface {v14, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 253
    new-instance v1, Lorg/json/JSONArray;

    invoke-direct {v1}, Lorg/json/JSONArray;-><init>()V

    .line 254
    new-instance v3, Ljava/util/LinkedHashSet;

    invoke-direct {v3}, Ljava/util/LinkedHashSet;-><init>()V

    .line 255
    invoke-interface {v14}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :goto_c
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v5
    :try_end_0
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    const-string v6, "size"

    const-string v7, "format"

    if-eqz v5, :cond_1a

    :try_start_1
    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lcom/prismraw/camera/CameraCatalog$Stream;

    .line 256
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    iget v11, v5, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v8, v11}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    iget-object v11, v5, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v8, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    iget-boolean v11, v5, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    invoke-virtual {v8, v11}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    .line 257
    invoke-interface {v3, v8}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_19

    new-instance v8, Lorg/json/JSONObject;

    invoke-direct {v8}, Lorg/json/JSONObject;-><init>()V

    iget v11, v5, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v8, v7, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v7

    iget-object v8, v5, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 258
    invoke-virtual {v8}, Landroid/util/Size;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v7, v6, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    const-string v7, "maximumResolution"

    iget-boolean v5, v5, Lcom/prismraw/camera/CameraCatalog$Stream;->maximumResolution:Z

    invoke-virtual {v6, v7, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v5

    .line 257
    invoke-virtual {v1, v5}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 259
    :cond_19
    goto :goto_c

    .line 260
    :cond_1a
    new-instance v3, Lorg/json/JSONArray;

    invoke-direct {v3}, Lorg/json/JSONArray;-><init>()V

    .line 261
    new-instance v4, Lorg/json/JSONArray;

    invoke-direct {v4}, Lorg/json/JSONArray;-><init>()V

    .line 262
    invoke-static {v13}, Lcom/prismraw/camera/VendorDcg;->reportedModes(Landroid/hardware/camera2/CameraCharacteristics;)[I

    move-result-object v5

    array-length v8, v5

    const/4 v11, 0x0

    :goto_d
    if-ge v11, v8, :cond_1b

    aget v12, v5, v11

    invoke-virtual {v4, v12}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    add-int/lit8 v11, v11, 0x1

    goto :goto_d

    .line 263
    :cond_1b
    nop

    .line 264
    iget-object v5, v15, Lcom/prismraw/camera/CameraEngine$Lens;->dcgModes:Ljava/util/List;

    invoke-interface {v5}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v5

    const/4 v8, 0x0

    :goto_e
    invoke-interface {v5}, Ljava/util/Iterator;->hasNext()Z

    move-result v11

    if-eqz v11, :cond_1d

    invoke-interface {v5}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v11

    check-cast v11, Lcom/prismraw/camera/VendorDcg;

    .line 265
    iget-boolean v12, v11, Lcom/prismraw/camera/VendorDcg;->lofic:Z

    if-eqz v12, :cond_1c

    const/4 v8, 0x1

    goto :goto_f

    .line 266
    :cond_1c
    iget v11, v11, Lcom/prismraw/camera/VendorDcg;->word:I

    invoke-virtual {v3, v11}, Lorg/json/JSONArray;->put(I)Lorg/json/JSONArray;

    .line 267
    :goto_f
    goto :goto_e

    .line 268
    :cond_1d
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v11, "id"

    invoke-virtual {v5, v11, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    const-string v11, "openId"

    invoke-virtual {v5, v11, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    const-string v11, "route"

    invoke-virtual/range {p1 .. p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_1e

    const-string v12, "direct"

    goto :goto_10

    :cond_1e
    const-string v12, "physical"

    :goto_10
    invoke-virtual {v5, v11, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    iget-object v11, v2, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    .line 269
    invoke-virtual {v11}, Landroid/util/Size;->toString()Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v5, v6, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    iget v2, v2, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    invoke-virtual {v5, v7, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    const-string v5, "combinations"

    invoke-interface {v14}, Ljava/util/List;->size()I

    move-result v6

    invoke-virtual {v2, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    const-string v5, "rawStreams"

    .line 270
    invoke-virtual {v2, v5, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "hardwareRemosaic"

    .line 271
    invoke-interface {v14}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v5

    new-instance v6, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda1;

    invoke-direct {v6}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda1;-><init>()V

    invoke-interface {v5, v6}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result v5

    invoke-virtual {v1, v2, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "dcgWords"

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "reportedDcgWords"

    invoke-virtual {v1, v2, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "loficSessionRequest"

    .line 272
    invoke-virtual {v1, v2, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "physicalCameraIds"

    new-instance v3, Lorg/json/JSONArray;

    .line 273
    invoke-virtual {v13}, Landroid/hardware/camera2/CameraCharacteristics;->getPhysicalCameraIds()Ljava/util/Set;

    move-result-object v4

    invoke-direct {v3, v4}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "physicalRequestKeys"

    new-instance v3, Lorg/json/JSONArray;

    iget-object v4, v15, Lcom/prismraw/camera/CameraEngine$Lens;->physicalRequestKeys:Ljava/util/Set;

    invoke-direct {v3, v4}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    .line 274
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "vendorRequestKeys"

    new-instance v3, Lorg/json/JSONArray;

    .line 275
    move-object/from16 v13, v26

    const/4 v4, 0x0

    invoke-static {v13, v4}, Lcom/prismraw/camera/CameraProfile;->vendorNames(Landroid/hardware/camera2/CameraCharacteristics;Z)Ljava/util/List;

    move-result-object v4

    invoke-direct {v3, v4}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "vendorSessionKeys"

    new-instance v3, Lorg/json/JSONArray;

    .line 276
    const/4 v4, 0x1

    invoke-static {v13, v4}, Lcom/prismraw/camera/CameraProfile;->vendorNames(Landroid/hardware/camera2/CameraCharacteristics;Z)Ljava/util/List;

    move-result-object v4

    invoke-direct {v3, v4}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "facing"

    .line 277
    move-object/from16 v3, v16

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "cfa"

    move-object/from16 v3, v28

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "equivalentMm"

    iget v3, v15, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    float-to-double v3, v3

    invoke-virtual {v1, v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;D)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "manual"

    invoke-virtual {v15}, Lcom/prismraw/camera/CameraEngine$Lens;->manual()Z

    move-result v3

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    .line 268
    move-object/from16 v2, p5

    invoke-virtual {v2, v1}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_1
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_1 .. :try_end_1} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_0
    .catch Lorg/json/JSONException; {:try_start_1 .. :try_end_1} :catch_0

    .line 280
    goto :goto_14

    .line 222
    :cond_1f
    :goto_11
    return-void

    .line 213
    :cond_20
    :goto_12
    return-void

    .line 211
    :cond_21
    :goto_13
    return-void

    .line 278
    :catch_0
    move-exception v0

    move-object v1, v0

    .line 279
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Camera2 metadata unavailable: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " / "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const-string v3, "JCam"

    invoke-static {v3, v2, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 281
    :goto_14
    return-void
.end method

.method private static addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;ZZZ)V
    .locals 15
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Stream;",
            ">;I",
            "Landroid/util/Size;",
            "[",
            "Landroid/util/Size;",
            "ZZZ)V"
        }
    .end annotation

    .line 173
    move-object v0, p0

    move-object/from16 v1, p3

    move-object/from16 v10, p2

    invoke-static {v1, v10}, Lcom/prismraw/camera/CameraCatalog73;->previewChoices([Landroid/util/Size;Landroid/util/Size;)Ljava/util/List;

    move-result-object v11

    .line 174
    invoke-interface {v11}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v12

    :goto_0
    invoke-interface {v12}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-interface {v12}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    move-object v5, v2

    check-cast v5, Landroid/util/Size;

    new-instance v13, Lcom/prismraw/camera/CameraCatalog$Stream;

    const/4 v8, 0x1

    move-object v2, v13

    move/from16 v3, p1

    move-object/from16 v4, p2

    move/from16 v6, p4

    move/from16 v7, p5

    move/from16 v9, p6

    invoke-direct/range {v2 .. v9}, Lcom/prismraw/camera/CameraCatalog$Stream;-><init>(ILandroid/util/Size;Landroid/util/Size;ZZZZ)V

    invoke-interface {p0, v13}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_0

    .line 175
    :cond_0
    array-length v12, v1

    const/4 v2, 0x0

    move v13, v2

    :goto_1
    if-ge v13, v12, :cond_2

    aget-object v5, v1, v13

    if-eqz v5, :cond_1

    invoke-virtual {v5}, Landroid/util/Size;->getWidth()I

    move-result v2

    if-lez v2, :cond_1

    invoke-virtual {v5}, Landroid/util/Size;->getHeight()I

    move-result v2

    if-lez v2, :cond_1

    invoke-interface {v11, v5}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_1

    .line 176
    new-instance v14, Lcom/prismraw/camera/CameraCatalog$Stream;

    const/4 v8, 0x0

    move-object v2, v14

    move/from16 v3, p1

    move-object/from16 v4, p2

    move/from16 v6, p4

    move/from16 v7, p5

    move/from16 v9, p6

    invoke-direct/range {v2 .. v9}, Lcom/prismraw/camera/CameraCatalog$Stream;-><init>(ILandroid/util/Size;Landroid/util/Size;ZZZZ)V

    invoke-interface {p0, v14}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 175
    :cond_1
    add-int/lit8 v13, v13, 0x1

    goto :goto_1

    .line 177
    :cond_2
    return-void
.end method

.method private static addStreams(Ljava/util/List;Landroid/hardware/camera2/params/StreamConfigurationMap;[Landroid/util/Size;Landroid/hardware/camera2/CameraCharacteristics;IZZ)V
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
            "Landroid/hardware/camera2/CameraCharacteristics;",
            "IZZ)V"
        }
    .end annotation

    .line 136
    move-object/from16 v0, p1

    move-object/from16 v1, p3

    move/from16 v7, p4

    const/4 v2, 0x0

    invoke-static {v0, v7, v2}, Lcom/prismraw/camera/CameraCatalog73;->sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;

    move-result-object v3

    const/4 v4, 0x1

    invoke-static {v0, v7, v4}, Lcom/prismraw/camera/CameraCatalog73;->sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;

    move-result-object v5

    .line 137
    new-instance v6, Ljava/util/LinkedHashSet;

    invoke-direct {v6}, Ljava/util/LinkedHashSet;-><init>()V

    .line 138
    if-nez p5, :cond_0

    .line 139
    sget-object v8, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_PIXEL_ARRAY_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 140
    invoke-virtual {v1, v8}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Landroid/util/Size;

    sget-object v9, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 141
    invoke-virtual {v1, v9}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Landroid/graphics/Rect;

    .line 139
    invoke-static {v3, v5, v8, v9, v7}, Lcom/prismraw/camera/CameraCatalog73;->rawChoices([Landroid/util/Size;[Landroid/util/Size;Landroid/util/Size;Landroid/graphics/Rect;I)Ljava/util/List;

    move-result-object v8

    invoke-interface {v6, v8}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 143
    :cond_0
    new-instance v8, Ljava/util/TreeSet;

    new-instance v9, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda7;

    invoke-direct {v9}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda7;-><init>()V

    invoke-static {v9}, Ljava/util/Comparator;->comparingLong(Ljava/util/function/ToLongFunction;)Ljava/util/Comparator;

    move-result-object v9

    invoke-interface {v9}, Ljava/util/Comparator;->reversed()Ljava/util/Comparator;

    move-result-object v9

    new-instance v10, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda8;

    invoke-direct {v10}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda8;-><init>()V

    .line 144
    invoke-interface {v9, v10}, Ljava/util/Comparator;->thenComparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object v9

    invoke-direct {v8, v9}, Ljava/util/TreeSet;-><init>(Ljava/util/Comparator;)V

    .line 145
    filled-new-array {v3, v5}, [[Landroid/util/Size;

    move-result-object v3

    move v5, v2

    :goto_0
    const/4 v9, 0x2

    if-ge v5, v9, :cond_5

    aget-object v9, v3, v5

    .line 146
    if-nez v9, :cond_1

    goto :goto_2

    .line 147
    :cond_1
    array-length v10, v9

    move v11, v2

    :goto_1
    if-ge v11, v10, :cond_4

    aget-object v12, v9, v11

    .line 148
    invoke-static {v12, v7}, Lcom/prismraw/camera/CameraCatalog73;->validRawSize(Landroid/util/Size;I)Z

    move-result v13

    if-eqz v13, :cond_3

    if-nez p5, :cond_2

    invoke-static {v12}, Lcom/prismraw/camera/CameraCatalog73;->pixels(Landroid/util/Size;)J

    move-result-wide v13

    const-wide/32 v15, 0x1e84800

    cmp-long v13, v13, v15

    if-lez v13, :cond_3

    :cond_2
    invoke-interface {v8, v12}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 147
    :cond_3
    add-int/lit8 v11, v11, 0x1

    goto :goto_1

    .line 145
    :cond_4
    :goto_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 151
    :cond_5
    invoke-interface {v6, v8}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 153
    const/4 v3, 0x0

    const/16 v5, 0x20

    if-eqz p5, :cond_6

    if-ne v7, v5, :cond_6

    const-class v8, Landroid/graphics/SurfaceTexture;

    invoke-static {v8}, Landroid/hardware/camera2/params/StreamConfigurationMap;->isOutputSupportedFor(Ljava/lang/Class;)Z

    move-result v8

    if-eqz v8, :cond_6

    const-class v8, Landroid/graphics/SurfaceTexture;

    invoke-virtual {v0, v8}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getOutputSizes(Ljava/lang/Class;)[Landroid/util/Size;

    move-result-object v8

    goto :goto_3

    :cond_6
    move-object v8, v3

    .line 154
    :goto_3
    if-nez v8, :cond_7

    invoke-static {}, Ljava/util/Collections;->emptySet()Ljava/util/Set;

    move-result-object v8

    goto :goto_4

    .line 155
    :cond_7
    new-instance v9, Ljava/util/HashSet;

    invoke-static {v8}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v8

    invoke-direct {v9, v8}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V

    move-object v8, v9

    .line 156
    :goto_4
    invoke-static/range {p2 .. p2}, Ljava/util/Arrays;->stream([Ljava/lang/Object;)Ljava/util/stream/Stream;

    move-result-object v9

    invoke-static {v8}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    new-instance v10, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda9;

    invoke-direct {v10, v8}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda9;-><init>(Ljava/util/Set;)V

    invoke-interface {v9, v10}, Ljava/util/stream/Stream;->filter(Ljava/util/function/Predicate;)Ljava/util/stream/Stream;

    move-result-object v8

    new-instance v9, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda10;

    invoke-direct {v9}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda10;-><init>()V

    invoke-interface {v8, v9}, Ljava/util/stream/Stream;->toArray(Ljava/util/function/IntFunction;)[Ljava/lang/Object;

    move-result-object v8

    check-cast v8, [Landroid/util/Size;

    .line 157
    if-eqz p5, :cond_8

    if-eqz p6, :cond_8

    if-ne v7, v5, :cond_8

    sget-object v9, Landroid/hardware/camera2/CameraCharacteristics;->REQUEST_AVAILABLE_CAPABILITIES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 158
    invoke-virtual {v1, v9}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [I

    const/16 v9, 0x11

    invoke-static {v1, v9}, Lcom/prismraw/camera/CameraCatalog73;->has([II)Z

    move-result v1

    if-eqz v1, :cond_8

    move v2, v4

    goto :goto_5

    :cond_8
    nop

    .line 160
    :goto_5
    if-eqz v2, :cond_9

    invoke-virtual {v0, v5}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getInputSizes(I)[Landroid/util/Size;

    move-result-object v1

    goto :goto_6

    :cond_9
    move-object v1, v3

    .line 161
    :goto_6
    if-eqz v1, :cond_a

    invoke-virtual {v0, v5}, Landroid/hardware/camera2/params/StreamConfigurationMap;->getValidOutputFormatsForInput(I)[I

    move-result-object v0

    invoke-static {v0, v5}, Lcom/prismraw/camera/CameraCatalog73;->has([II)Z

    move-result v0

    if-nez v0, :cond_a

    .line 162
    move-object v9, v3

    goto :goto_7

    .line 163
    :cond_a
    move-object v9, v1

    :goto_7
    invoke-interface {v6}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v10

    :goto_8
    invoke-interface {v10}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_c

    invoke-interface {v10}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v0

    move-object v11, v0

    check-cast v11, Landroid/util/Size;

    .line 165
    const/4 v5, 0x1

    const/4 v6, 0x0

    const/4 v4, 0x1

    move-object/from16 v0, p0

    move/from16 v1, p4

    move-object v2, v11

    move-object v3, v8

    invoke-static/range {v0 .. v6}, Lcom/prismraw/camera/CameraCatalog73;->addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;ZZZ)V

    .line 166
    if-eqz v9, :cond_b

    invoke-static {v9}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0, v11}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_b

    .line 167
    const/4 v5, 0x0

    const/4 v6, 0x1

    const/4 v4, 0x1

    move-object/from16 v0, p0

    move/from16 v1, p4

    move-object v2, v11

    move-object/from16 v3, p2

    invoke-static/range {v0 .. v6}, Lcom/prismraw/camera/CameraCatalog73;->addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;ZZZ)V

    .line 168
    :cond_b
    const/4 v5, 0x0

    const/4 v6, 0x0

    move-object/from16 v0, p0

    move/from16 v1, p4

    move-object v2, v11

    move-object/from16 v3, p2

    move/from16 v4, p5

    invoke-static/range {v0 .. v6}, Lcom/prismraw/camera/CameraCatalog73;->addPreviewStreams(Ljava/util/List;ILandroid/util/Size;[Landroid/util/Size;ZZZ)V

    .line 169
    goto :goto_8

    .line 170
    :cond_c
    return-void
.end method

.method static discover(Landroid/hardware/camera2/CameraManager;Lorg/json/JSONArray;)Ljava/util/ArrayList;
    .locals 16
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

    .line 283
    invoke-virtual/range {p0 .. p0}, Landroid/hardware/camera2/CameraManager;->getCameraIdList()[Ljava/lang/String;

    move-result-object v1

    new-instance v8, Ljava/util/LinkedHashMap;

    invoke-direct {v8}, Ljava/util/LinkedHashMap;-><init>()V

    .line 284
    new-instance v9, Ljava/util/HashSet;

    invoke-static {v1}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-direct {v9, v0}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V

    .line 285
    array-length v0, v1

    const/4 v10, 0x0

    move v11, v10

    :goto_0
    if-ge v11, v0, :cond_0

    aget-object v4, v1, v11

    const/4 v5, 0x0

    move-object/from16 v2, p0

    move-object v3, v4

    move-object v6, v8

    move-object/from16 v7, p1

    invoke-static/range {v2 .. v7}, Lcom/prismraw/camera/CameraCatalog73;->add(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/Map;Lorg/json/JSONArray;)V

    add-int/lit8 v11, v11, 0x1

    goto :goto_0

    .line 286
    :cond_0
    invoke-static {}, Lcom/prismraw/camera/CameraCatalog73;->houji()Z

    move-result v0

    if-eqz v0, :cond_1

    const-string v0, "3"

    const-string v2, "4"

    const-string v3, "2"

    filled-new-array {v3, v0, v2}, [Ljava/lang/String;

    move-result-object v0

    move v11, v10

    :goto_1
    const/4 v2, 0x3

    if-ge v11, v2, :cond_1

    aget-object v4, v0, v11

    const/4 v5, 0x0

    move-object/from16 v2, p0

    move-object v3, v4

    move-object v6, v8

    move-object/from16 v7, p1

    invoke-static/range {v2 .. v7}, Lcom/prismraw/camera/CameraCatalog73;->add(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/Map;Lorg/json/JSONArray;)V

    add-int/lit8 v11, v11, 0x1

    goto :goto_1

    .line 287
    :cond_1
    array-length v11, v1

    :goto_2
    if-ge v10, v11, :cond_4

    aget-object v0, v1, v10

    .line 288
    move-object/from16 v12, p0

    :try_start_0
    invoke-virtual {v12, v0}, Landroid/hardware/camera2/CameraManager;->getCameraCharacteristics(Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;

    move-result-object v13

    .line 289
    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->REQUEST_AVAILABLE_CAPABILITIES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [I

    const/16 v3, 0xb

    invoke-static {v2, v3}, Lcom/prismraw/camera/CameraCatalog73;->has([II)Z

    move-result v2

    if-eqz v2, :cond_3

    .line 290
    new-instance v2, Ljava/util/TreeSet;

    invoke-virtual {v13}, Landroid/hardware/camera2/CameraCharacteristics;->getPhysicalCameraIds()Ljava/util/Set;

    move-result-object v3

    invoke-direct {v2, v3}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v2}, Ljava/util/TreeSet;->iterator()Ljava/util/Iterator;

    move-result-object v14

    :goto_3
    invoke-interface {v14}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_3

    invoke-interface {v14}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    move-object v15, v2

    check-cast v15, Ljava/lang/String;

    .line 291
    invoke-interface {v9, v15}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    move-object v5, v2

    check-cast v5, Ljava/lang/Integer;

    move-object/from16 v2, p0

    move-object v3, v15

    move-object v4, v15

    move-object v6, v8

    move-object/from16 v7, p1

    invoke-static/range {v2 .. v7}, Lcom/prismraw/camera/CameraCatalog73;->add(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/Map;Lorg/json/JSONArray;)V

    .line 292
    :cond_2
    sget-object v2, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v13, v2}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v2

    move-object v5, v2

    check-cast v5, Ljava/lang/Integer;

    move-object/from16 v2, p0

    move-object v3, v15

    move-object v4, v0

    move-object v6, v8

    move-object/from16 v7, p1

    invoke-static/range {v2 .. v7}, Lcom/prismraw/camera/CameraCatalog73;->add(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/Map;Lorg/json/JSONArray;)V
    :try_end_0
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 293
    goto :goto_3

    .line 295
    :catch_0
    move-exception v0

    :cond_3
    nop

    .line 287
    add-int/lit8 v10, v10, 0x1

    goto :goto_2

    .line 296
    :cond_4
    new-instance v0, Ljava/util/ArrayList;

    invoke-interface {v8}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 297
    new-instance v1, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda2;

    invoke-direct {v1}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda2;-><init>()V

    invoke-static {v1}, Ljava/util/Comparator;->comparingInt(Ljava/util/function/ToIntFunction;)Ljava/util/Comparator;

    move-result-object v1

    new-instance v2, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda3;

    invoke-direct {v2}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda3;-><init>()V

    .line 298
    invoke-interface {v1, v2}, Ljava/util/Comparator;->thenComparingDouble(Ljava/util/function/ToDoubleFunction;)Ljava/util/Comparator;

    move-result-object v1

    .line 297
    invoke-virtual {v0, v1}, Ljava/util/ArrayList;->sort(Ljava/util/Comparator;)V

    .line 299
    return-object v0
.end method

.method static has([II)Z
    .locals 4

    .line 204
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

    .line 205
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

.method static synthetic lambda$add$6(Lcom/prismraw/camera/CameraCatalog$Stream;)I
    .locals 2

    .line 241
    iget v0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->format:I

    const/16 v1, 0x20

    if-ne v0, v1, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {v0}, Landroid/util/Size;->getWidth()I

    move-result v0

    const/16 v1, 0xff0

    if-ne v0, v1, :cond_0

    iget-object p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->raw:Landroid/util/Size;

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result p0

    const/16 v0, 0xbf4

    if-ne p0, v0, :cond_0

    const/4 p0, 0x0

    goto :goto_0

    :cond_0
    const/4 p0, 0x1

    .line 240
    :goto_0
    return p0
.end method

.method static synthetic lambda$add$7(Lcom/prismraw/camera/CameraCatalog$Stream;)Z
    .locals 0

    .line 271
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraCatalog$Stream;->remosaic:Z

    return p0
.end method

.method static synthetic lambda$addStreams$5(I)[Landroid/util/Size;
    .locals 0

    .line 156
    new-array p0, p0, [Landroid/util/Size;

    return-object p0
.end method

.method static synthetic lambda$discover$8(Lcom/prismraw/camera/CameraEngine$Lens;)I
    .locals 0

    .line 297
    iget-boolean p0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    return p0
.end method

.method static synthetic lambda$discover$9(Lcom/prismraw/camera/CameraEngine$Lens;)D
    .locals 2

    .line 298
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

.method static synthetic lambda$rawChoices$4(Landroid/util/Size;Landroid/graphics/Rect;Landroid/util/Size;)J
    .locals 0

    .line 115
    invoke-static {p2, p0, p1}, Lcom/prismraw/camera/CameraCatalog73;->rank(Landroid/util/Size;Landroid/util/Size;Landroid/graphics/Rect;)J

    move-result-wide p0

    return-wide p0
.end method

.method private static pixels(Landroid/util/Size;)J
    .locals 4

    .line 101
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

    .line 179
    move-object/from16 v0, p0

    new-instance v1, Ljava/util/LinkedHashSet;

    invoke-direct {v1}, Ljava/util/LinkedHashSet;-><init>()V

    .line 180
    invoke-virtual/range {p1 .. p1}, Landroid/util/Size;->getWidth()I

    move-result v2

    int-to-double v2, v2

    invoke-virtual/range {p1 .. p1}, Landroid/util/Size;->getHeight()I

    move-result v4

    int-to-double v4, v4

    div-double/2addr v2, v4

    .line 181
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

    .line 182
    nop

    .line 183
    array-length v10, v0

    const-wide v11, 0x7fefffffffffffffL    # Double.MAX_VALUE

    const/4 v13, 0x0

    const/4 v14, 0x0

    :goto_1
    if-ge v14, v10, :cond_7

    aget-object v15, v0, v14

    .line 184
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

    .line 185
    :cond_0
    if-eq v9, v7, :cond_1

    invoke-virtual {v15}, Landroid/util/Size;->getWidth()I

    move-result v5

    if-le v5, v9, :cond_1

    move-wide/from16 v19, v2

    move/from16 v18, v8

    const/16 v3, 0x780

    goto :goto_3

    .line 186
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

    .line 187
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

    .line 188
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

    .line 189
    :cond_3
    cmpg-double v2, v5, v11

    if-gez v2, :cond_6

    move-wide v11, v5

    move-object v13, v15

    goto :goto_3

    .line 184
    :cond_4
    move-wide/from16 v19, v2

    move/from16 v18, v8

    const/16 v3, 0x780

    goto :goto_3

    :cond_5
    move-wide/from16 v19, v2

    move v3, v6

    move/from16 v18, v8

    .line 183
    :cond_6
    :goto_3
    add-int/lit8 v14, v14, 0x1

    move v6, v3

    move/from16 v8, v18

    move-wide/from16 v2, v19

    goto/16 :goto_1

    .line 191
    :cond_7
    move-wide/from16 v19, v2

    move v3, v6

    move/from16 v18, v8

    if-eqz v13, :cond_8

    invoke-virtual {v1, v13}, Ljava/util/LinkedHashSet;->add(Ljava/lang/Object;)Z

    .line 181
    :cond_8
    add-int/lit8 v8, v18, 0x1

    move v6, v3

    move-wide/from16 v2, v19

    goto/16 :goto_0

    .line 193
    :cond_9
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    return-object v0
.end method

.method private static rank(Landroid/util/Size;Landroid/util/Size;Landroid/graphics/Rect;)J
    .locals 4

    .line 103
    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog73;->pixels(Landroid/util/Size;)J

    move-result-wide v0

    .line 104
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

    .line 105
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

    .line 106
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

    .line 109
    new-instance v0, Ljava/util/LinkedHashSet;

    invoke-direct {v0}, Ljava/util/LinkedHashSet;-><init>()V

    .line 110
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

    .line 111
    invoke-static {v6, p4}, Lcom/prismraw/camera/CameraCatalog73;->validRawSize(Landroid/util/Size;I)Z

    move-result v7

    if-eqz v7, :cond_1

    invoke-static {v6}, Lcom/prismraw/camera/CameraCatalog73;->pixels(Landroid/util/Size;)J

    move-result-wide v7

    const-wide/32 v9, 0x1e84800

    cmp-long v7, v7, v9

    if-lez v7, :cond_0

    goto :goto_2

    .line 112
    :cond_0
    invoke-interface {v0, v6}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 110
    :cond_1
    :goto_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_1

    :cond_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 114
    :cond_3
    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1, v0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 115
    new-instance p4, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda11;

    invoke-direct {p4, p2, p3}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda11;-><init>(Landroid/util/Size;Landroid/graphics/Rect;)V

    invoke-static {p4}, Ljava/util/Comparator;->comparingLong(Ljava/util/function/ToLongFunction;)Ljava/util/Comparator;

    move-result-object p2

    invoke-interface {p2}, Ljava/util/Comparator;->reversed()Ljava/util/Comparator;

    move-result-object p2

    invoke-interface {p1, p2}, Ljava/util/List;->sort(Ljava/util/Comparator;)V

    .line 117
    new-instance p2, Ljava/util/LinkedHashSet;

    invoke-direct {p2}, Ljava/util/LinkedHashSet;-><init>()V

    .line 118
    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result p3

    if-nez p3, :cond_6

    .line 119
    invoke-interface {p1, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Landroid/util/Size;

    invoke-virtual {p2, p3}, Ljava/util/LinkedHashSet;->add(Ljava/lang/Object;)Z

    .line 120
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

    .line 121
    :cond_5
    new-instance p0, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda7;

    invoke-direct {p0}, Lcom/prismraw/camera/CameraCatalog73$$ExternalSyntheticLambda7;-><init>()V

    invoke-static {p0}, Ljava/util/Comparator;->comparingLong(Ljava/util/function/ToLongFunction;)Ljava/util/Comparator;

    move-result-object p0

    invoke-static {p1, p0}, Ljava/util/Collections;->min(Ljava/util/Collection;Ljava/util/Comparator;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/util/Size;

    invoke-virtual {p2, p0}, Ljava/util/LinkedHashSet;->add(Ljava/lang/Object;)Z

    .line 122
    invoke-virtual {p2, p1}, Ljava/util/LinkedHashSet;->addAll(Ljava/util/Collection;)Z

    .line 124
    :cond_6
    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0, p2}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    return-object p0
.end method

.method private static sizes(Landroid/hardware/camera2/params/StreamConfigurationMap;IZ)[Landroid/util/Size;
    .locals 0

    .line 196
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

    .line 197
    :catch_0
    move-exception p0

    const/4 p0, 0x0

    return-object p0
.end method

.method private static validRawSize(Landroid/util/Size;I)Z
    .locals 6

    .line 128
    if-eqz p0, :cond_1

    invoke-virtual {p0}, Landroid/util/Size;->getWidth()I

    move-result v0

    const/16 v1, 0x20

    if-lt v0, v1, :cond_1

    invoke-virtual {p0}, Landroid/util/Size;->getHeight()I

    move-result v0

    if-lt v0, v1, :cond_1

    .line 129
    invoke-static {p0}, Lcom/prismraw/camera/CameraCatalog73;->pixels(Landroid/util/Size;)J

    move-result-wide v2

    const-wide/32 v4, 0x3fffffff

    cmp-long v0, v2, v4

    if-gtz v0, :cond_1

    if-eq p1, v1, :cond_0

    .line 131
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

    .line 128
    :goto_0
    return p0
.end method
