.class final Lcom/prismraw/camera/CameraEngine$Lens;
.super Ljava/lang/Object;
.source "CameraEngine.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/prismraw/camera/CameraEngine;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "Lens"
.end annotation


# instance fields
.field alternative:Lcom/prismraw/camera/CameraEngine$Lens;

.field final characteristics:Landroid/hardware/camera2/CameraCharacteristics;

.field final dcgModes:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/prismraw/camera/VendorDcg;",
            ">;"
        }
    .end annotation
.end field

.field final disableLoficForDcg:Z

.field displayFocalLengthMm:I

.field final equivalent:F

.field final focal:F

.field final frontFacing:Z

.field final groupFocalLengthMm:I

.field final id:Ljava/lang/String;

.field final listedOwner:Z

.field final nativeOwner:Lcom/prismraw/camera/CameraNdkCatalog$Entry;

.field final nativeSensor:Lcom/prismraw/camera/CameraNdkCatalog$Entry;

.field final openId:Ljava/lang/String;

.field final ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

.field final physicalRequestKeys:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field final requestKeys:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Landroid/hardware/camera2/CaptureRequest$Key<",
            "*>;>;"
        }
    .end annotation
.end field

.field final requiresJavaBackend:Z

.field final streams:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Stream;",
            ">;"
        }
    .end annotation
.end field

.field final vendorRequestKeys:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field final vendorSessionKeys:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/List;FIZ)V
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Landroid/hardware/camera2/CameraCharacteristics;",
            "Landroid/hardware/camera2/CameraCharacteristics;",
            "Lcom/prismraw/camera/CameraNdkCatalog$Entry;",
            "Lcom/prismraw/camera/CameraNdkCatalog$Entry;",
            "Ljava/util/List<",
            "Lcom/prismraw/camera/CameraCatalog$Stream;",
            ">;FIZ)V"
        }
    .end annotation

    .line 83
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 84
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    .line 85
    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    .line 86
    iput-object p3, p0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    .line 87
    iput-object p4, p0, Lcom/prismraw/camera/CameraEngine$Lens;->ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

    .line 88
    iput-object p5, p0, Lcom/prismraw/camera/CameraEngine$Lens;->nativeSensor:Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    .line 89
    iput-object p6, p0, Lcom/prismraw/camera/CameraEngine$Lens;->nativeOwner:Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    .line 90
    const/4 v0, 0x0

    const/4 v1, 0x1

    if-eqz p5, :cond_1

    if-nez p6, :cond_0

    goto :goto_0

    :cond_0
    move p5, v0

    goto :goto_1

    :cond_1
    :goto_0
    move p5, v1

    :goto_1
    iput-boolean p5, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requiresJavaBackend:Z

    .line 91
    iput-object p7, p0, Lcom/prismraw/camera/CameraEngine$Lens;->streams:Ljava/util/List;

    .line 92
    iput p8, p0, Lcom/prismraw/camera/CameraEngine$Lens;->focal:F

    .line 93
    if-nez p9, :cond_2

    move p5, v1

    goto :goto_2

    :cond_2
    move p5, v0

    :goto_2
    iput-boolean p5, p0, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    .line 94
    iput-boolean p10, p0, Lcom/prismraw/camera/CameraEngine$Lens;->listedOwner:Z

    .line 95
    sget-object p5, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_PHYSICAL_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, p5}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p5

    check-cast p5, Landroid/util/SizeF;

    .line 96
    invoke-static {p5, p8}, Lcom/prismraw/camera/CameraCatalog;->equivalent(Landroid/util/SizeF;F)F

    move-result p7

    iput p7, p0, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    .line 97
    invoke-static {p5, p8}, Lcom/prismraw/camera/CameraCatalog;->groupFocalLength(Landroid/util/SizeF;F)I

    move-result p5

    iput p5, p0, Lcom/prismraw/camera/CameraEngine$Lens;->groupFocalLengthMm:I

    .line 98
    if-nez p4, :cond_3

    iget-object p5, p6, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->controls:Ljava/util/Set;

    goto :goto_3

    :cond_3
    new-instance p5, Ljava/util/HashSet;

    invoke-virtual {p4}, Landroid/hardware/camera2/CameraCharacteristics;->getAvailableCaptureRequestKeys()Ljava/util/List;

    move-result-object p6

    invoke-direct {p5, p6}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V

    :goto_3
    iput-object p5, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    .line 99
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result p5

    if-eqz p5, :cond_4

    new-instance p5, Ljava/util/HashSet;

    invoke-static {p4, v0}, Lcom/prismraw/camera/CameraProfile;->vendorNames(Landroid/hardware/camera2/CameraCharacteristics;Z)Ljava/util/List;

    move-result-object p6

    invoke-direct {p5, p6}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V

    goto :goto_4

    :cond_4
    invoke-static {}, Ljava/util/Collections;->emptySet()Ljava/util/Set;

    move-result-object p5

    :goto_4
    iput-object p5, p0, Lcom/prismraw/camera/CameraEngine$Lens;->vendorRequestKeys:Ljava/util/Set;

    .line 100
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result p5

    if-eqz p5, :cond_5

    new-instance p5, Ljava/util/HashSet;

    invoke-static {p4, v1}, Lcom/prismraw/camera/CameraProfile;->vendorNames(Landroid/hardware/camera2/CameraCharacteristics;Z)Ljava/util/List;

    move-result-object p6

    invoke-direct {p5, p6}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V

    goto :goto_5

    :cond_5
    invoke-static {}, Ljava/util/Collections;->emptySet()Ljava/util/Set;

    move-result-object p5

    :goto_5
    iput-object p5, p0, Lcom/prismraw/camera/CameraEngine$Lens;->vendorSessionKeys:Ljava/util/Set;

    .line 101
    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result p5

    if-eqz p5, :cond_6

    invoke-static {p3, p4}, Lcom/prismraw/camera/VendorDcg;->discover(Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;)Ljava/util/List;

    move-result-object p3

    goto :goto_6

    :cond_6
    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;

    move-result-object p3

    :goto_6
    iput-object p3, p0, Lcom/prismraw/camera/CameraEngine$Lens;->dcgModes:Ljava/util/List;

    .line 102
    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_8

    invoke-virtual {p0}, Lcom/prismraw/camera/CameraEngine$Lens;->javaAvailable()Z

    move-result p1

    if-nez p1, :cond_7

    goto :goto_7

    .line 103
    :cond_7
    invoke-virtual {p4}, Landroid/hardware/camera2/CameraCharacteristics;->getAvailablePhysicalCameraRequestKeys()Ljava/util/List;

    move-result-object p1

    invoke-static {p1}, Lcom/prismraw/camera/VendorDcg;->names(Ljava/util/List;)Ljava/util/Set;

    move-result-object p1

    goto :goto_8

    .line 102
    :cond_8
    :goto_7
    invoke-static {}, Ljava/util/Collections;->emptySet()Ljava/util/Set;

    move-result-object p1

    .line 103
    :goto_8
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->physicalRequestKeys:Ljava/util/Set;

    .line 104
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->dcgModes:Ljava/util/List;

    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_9

    invoke-static {p4}, Lcom/prismraw/camera/VendorDcg;->canDisableLofic(Landroid/hardware/camera2/CameraCharacteristics;)Z

    move-result p1

    if-eqz p1, :cond_9

    move v0, v1

    :cond_9
    iput-boolean v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->disableLoficForDcg:Z

    .line 105
    return-void
.end method

.method constructor <init>(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;Ljava/util/List;FI)V
    .locals 11

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    move-object v4, p4

    const/4 v5, 0x0

    const/4 v6, 0x0

    move-object/from16 v7, p5

    move/from16 v8, p6

    move/from16 v9, p7

    const/4 v10, 0x1

    invoke-direct/range {v0 .. v10}, Lcom/prismraw/camera/CameraEngine$Lens;-><init>(Ljava/lang/String;Ljava/lang/String;Landroid/hardware/camera2/CameraCharacteristics;Landroid/hardware/camera2/CameraCharacteristics;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Lcom/prismraw/camera/CameraNdkCatalog$Entry;Ljava/util/List;FIZ)V

    return-void
.end method


# virtual methods
.method autoShutterLimitNs()J
    .locals 2

    .line 122
    iget v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    invoke-static {v0}, Lcom/prismraw/camera/AutoExposure;->handheldLimitNs(F)J

    move-result-wide v0

    return-wide v0
.end method

.method javaAvailable()Z
    .locals 1

    .line 106
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method label()Ljava/lang/String;
    .locals 3

    .line 114
    iget-boolean v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->frontFacing:Z

    if-eqz v0, :cond_0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u524d\u7f6e "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0

    :cond_0
    invoke-static {}, Lcom/prismraw/camera/CameraCatalog;->houji()Z

    move-result v0

    if-eqz v0, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    const-string v1, "3"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    const-string v0, "\u8d85\u5e7f"

    return-object v0

    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    const-string v1, "2"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    const-string v0, "\u4e3b\u6444"

    return-object v0

    :cond_2
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    const-string v1, "4"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    const-string v0, "\u957f\u7126"

    return-object v0

    :cond_3
    iget v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->groupFocalLengthMm:I

    if-lez v0, :cond_4

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    iget v1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->displayFocalLengthMm:I
    if-gtz v1, :format_mm
    iget v1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->groupFocalLengthMm:I

    :format_mm

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    filled-new-array {v1}, [Ljava/lang/Object;

    move-result-object v1

    const-string v2, "%d mm"

    invoke-static {v0, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    goto :goto_0

    :cond_4
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    filled-new-array {v1}, [Ljava/lang/Object;

    move-result-object v1

    const-string v2, "\u76f8\u673a %s"

    invoke-static {v0, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    :goto_0
    return-object v0
.end method

.method limitedAeFps()Landroid/util/Range;
    .locals 8
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Landroid/util/Range<",
            "Ljava/lang/Integer;",
            ">;"
        }
    .end annotation

    .line 125
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AE_AVAILABLE_TARGET_FPS_RANGES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Landroid/util/Range;

    .line 126
    nop

    .line 127
    iget v1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->equivalent:F

    invoke-static {v1}, Lcom/prismraw/camera/AutoExposure;->equivalentOrDefault(F)F

    move-result v1

    float-to-double v1, v1

    invoke-static {v1, v2}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v1

    double-to-int v1, v1

    .line 129
    const/4 v2, 0x0

    if-eqz v0, :cond_5

    array-length v3, v0

    const/4 v4, 0x0

    :goto_0
    if-ge v4, v3, :cond_5

    aget-object v5, v0, v4

    .line 130
    invoke-virtual {v5}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v6

    check-cast v6, Ljava/lang/Integer;

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v6

    .line 131
    if-nez v2, :cond_0

    goto :goto_1

    .line 132
    :cond_0
    invoke-virtual {v2}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;

    move-result-object v7

    check-cast v7, Ljava/lang/Integer;

    invoke-virtual {v7}, Ljava/lang/Integer;->intValue()I

    move-result v7

    .line 133
    if-ge v7, v1, :cond_1

    if-gt v6, v7, :cond_3

    :cond_1
    if-lt v6, v1, :cond_2

    if-lt v6, v7, :cond_3

    :cond_2
    if-ne v6, v7, :cond_4

    .line 135
    invoke-virtual {v5}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v6

    check-cast v6, Ljava/lang/Integer;

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v6

    add-int/lit8 v6, v6, -0x1e

    invoke-static {v6}, Ljava/lang/Math;->abs(I)I

    move-result v6

    invoke-virtual {v2}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v7

    check-cast v7, Ljava/lang/Integer;

    invoke-virtual {v7}, Ljava/lang/Integer;->intValue()I

    move-result v7

    add-int/lit8 v7, v7, -0x1e

    invoke-static {v7}, Ljava/lang/Math;->abs(I)I

    move-result v7

    if-ge v6, v7, :cond_4

    :cond_3
    nop

    .line 129
    :goto_1
    move-object v2, v5

    :cond_4
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 137
    :cond_5
    return-object v2
.end method

.method manual()Z
    .locals 2

    .line 115
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v1, Landroid/hardware/camera2/CaptureRequest;->SENSOR_EXPOSURE_TIME:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-interface {v0, v1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v1, Landroid/hardware/camera2/CaptureRequest;->SENSOR_SENSITIVITY:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-interface {v0, v1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v1, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 116
    invoke-interface {v0, v1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_SENSITIVITY_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    if-eqz v0, :cond_0

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_EXPOSURE_TIME_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    if-eqz v0, :cond_0

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->REQUEST_AVAILABLE_CAPABILITIES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [I

    const/4 v1, 0x1

    invoke-static {v0, v1}, Lcom/prismraw/camera/CameraEngine;->access$000([II)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    .line 115
    :goto_0
    return v1
.end method

.method maxDiopters()F
    .locals 2

    .line 139
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v1, Landroid/hardware/camera2/CaptureRequest;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureRequest$Key;

    invoke-interface {v0, v1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    :cond_0
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->LENS_INFO_MINIMUM_FOCUS_DISTANCE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Float;

    if-nez v0, :cond_1

    goto :goto_0

    :cond_1
    invoke-virtual {v0}, Ljava/lang/Float;->floatValue()F

    move-result v1

    :goto_0
    return v1
.end method

.method maxShutter()J
    .locals 3

    .line 118
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_EXPOSURE_TIME_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/util/Range;

    .line 119
    # No manual controls are offered without the sensor range.
    const-wide/32 v1, 0x3b9aca0

    if-nez v0, :cond_0

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Landroid/util/Range;->getUpper()Ljava/lang/Comparable;

    move-result-object v0

    check-cast v0, Ljava/lang/Long;

    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v1

    invoke-static {v1, v2}, Lcom/prismraw/camera/AutoExposure;->manualLimit(J)J
    move-result-wide v1

    :goto_0
    return-wide v1
.end method

.method owner(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "<T:",
            "Ljava/lang/Object;",
            ">(",
            "Landroid/hardware/camera2/CameraCharacteristics$Key<",
            "TT;>;)TT;"
        }
    .end annotation

    .line 111
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->nativeOwner:Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    invoke-virtual {v0, p1}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p1

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->ownerCharacteristics:Landroid/hardware/camera2/CameraCharacteristics;

    invoke-virtual {v0, p1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p1

    :goto_0
    return-object p1
.end method

.method routeId()Ljava/lang/String;
    .locals 2

    .line 113
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    goto :goto_0

    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->openId:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "/"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_0
    return-object v0
.end method

.method sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "<T:",
            "Ljava/lang/Object;",
            ">(",
            "Landroid/hardware/camera2/CameraCharacteristics$Key<",
            "TT;>;)TT;"
        }
    .end annotation

    .line 108
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->nativeSensor:Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    invoke-virtual {v0, p1}, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p1

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    invoke-virtual {v0, p1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object p1

    :goto_0
    return-object p1
.end method

.method staticBlackLevels()[I
    .locals 3

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->characteristics:Landroid/hardware/camera2/CameraCharacteristics;

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->nativeSensor:Lcom/prismraw/camera/CameraNdkCatalog$Entry;

    if-eqz v0, :cond_1

    iget-object v0, v0, Lcom/prismraw/camera/CameraNdkCatalog$Entry;->blackLevels:[I

    return-object v0

    :cond_0
    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_BLACK_LEVEL_PATTERN:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v0, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/hardware/camera2/params/BlackLevelPattern;

    if-eqz v0, :cond_1

    const/4 v1, 0x4

    new-array v1, v1, [I

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/hardware/camera2/params/BlackLevelPattern;->copyTo([II)V

    return-object v1

    :cond_1
    const/4 v0, 0x0

    return-object v0
.end method

.method supportsTapFocus()Z
    .locals 3

    .line 141
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_MAX_REGIONS_AF:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    .line 142
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    if-lez v0, :cond_0

    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_AF_AVAILABLE_MODES:Landroid/hardware/camera2/CameraCharacteristics$Key;

    .line 143
    invoke-virtual {p0, v0}, Lcom/prismraw/camera/CameraEngine$Lens;->sensor(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [I

    const/4 v1, 0x1

    invoke-static {v0, v1}, Lcom/prismraw/camera/CameraEngine;->access$000([II)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_TRIGGER:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 144
    invoke-interface {v0, v2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 145
    invoke-interface {v0, v2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$Lens;->requestKeys:Ljava/util/Set;

    sget-object v2, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AF_REGIONS:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 146
    invoke-interface {v0, v2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    .line 142
    :goto_0
    return v1
.end method
