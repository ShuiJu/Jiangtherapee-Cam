.class public final synthetic Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lcom/prismraw/camera/CameraEngine;

.field public final synthetic f$1:I

.field public final synthetic f$2:I

.field public final synthetic f$3:J


# direct methods
.method public synthetic constructor <init>(Lcom/prismraw/camera/CameraEngine;IIJ)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;->f$0:Lcom/prismraw/camera/CameraEngine;

    iput p2, p0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;->f$1:I

    iput p3, p0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;->f$2:I

    iput-wide p4, p0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;->f$3:J

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 5

    .line 0
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;->f$0:Lcom/prismraw/camera/CameraEngine;

    iget v1, p0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;->f$1:I

    iget v2, p0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;->f$2:I

    iget-wide v3, p0, Lcom/prismraw/camera/CameraEngine$$ExternalSyntheticLambda18;->f$3:J

    invoke-virtual {v0, v1, v2, v3, v4}, Lcom/prismraw/camera/CameraEngine;->lambda$manualExposure$30$com-prismraw-camera-CameraEngine(IIJ)V

    return-void
.end method
