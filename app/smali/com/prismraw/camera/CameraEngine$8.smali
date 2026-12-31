.class Lcom/prismraw/camera/CameraEngine$8;
.super Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;
.source "CameraEngine.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/prismraw/camera/CameraEngine;->submitJsrSfBurst(JZZID)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/prismraw/camera/CameraEngine;

.field final synthetic val$batch:Lcom/prismraw/camera/JsrSfBurst;

.field final synthetic val$count:I

.field final synthetic val$n7:Z


# direct methods
.method constructor <init>(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/JsrSfBurst;ZI)V
    .locals 0

    .line 1984
    iput-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    iput-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    iput-boolean p3, p0, Lcom/prismraw/camera/CameraEngine$8;->val$n7:Z

    iput p4, p0, Lcom/prismraw/camera/CameraEngine$8;->val$count:I

    invoke-direct {p0}, Landroid/hardware/camera2/CameraCaptureSession$CaptureCallback;-><init>()V

    return-void
.end method


# virtual methods
.method public onCaptureBufferLost(Landroid/hardware/camera2/CameraCaptureSession;Landroid/hardware/camera2/CaptureRequest;Landroid/view/Surface;J)V
    .locals 1

    .line 2022
    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p3}, Lcom/prismraw/camera/CameraEngine;->access$2600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession;

    move-result-object p3

    if-ne p1, p3, :cond_2

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$7200(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/JsrSfBurst;

    move-result-object p1

    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    if-eq p1, p3, :cond_0

    goto :goto_0

    .line 2023
    :cond_0
    iget-boolean p1, p0, Lcom/prismraw/camera/CameraEngine$8;->val$n7:Z

    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$7500(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/N7CaptureDiagnostics;

    move-result-object p1

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "Camera2 RAW \u7f13\u51b2\u4e22\u5931  index="

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p2}, Landroid/hardware/camera2/CaptureRequest;->getTag()Ljava/lang/Object;

    move-result-object p2

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, "  frame="

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p4, p5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 2024
    :cond_1
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    const-string p2, "JSR-SF \u7f3a\u5c11 RAW \u5e27\uff0c\u8bf7\u91cd\u8bd5"

    invoke-static {p1, p2}, Lcom/prismraw/camera/CameraEngine;->access$1300(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V

    .line 2025
    return-void

    .line 2022
    :cond_2
    :goto_0
    return-void
.end method

.method public onCaptureCompleted(Landroid/hardware/camera2/CameraCaptureSession;Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/TotalCaptureResult;)V
    .locals 4

    .line 1992
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$2600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession;

    move-result-object v0

    if-ne p1, v0, :cond_4

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$7200(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/JsrSfBurst;

    move-result-object p1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    if-eq p1, v0, :cond_0

    goto/16 :goto_1

    .line 1993
    :cond_0
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1, p3}, Lcom/prismraw/camera/CameraEngine;->access$3900(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/TotalCaptureResult;)Landroid/hardware/camera2/CaptureResult;

    move-result-object p1

    .line 1994
    if-nez p1, :cond_1

    .line 1995
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    const-string p2, "JSR-SF \u7f3a\u5c11\u7269\u7406\u4f20\u611f\u5668\u62cd\u6444\u7ed3\u679c"

    invoke-static {p1, p2}, Lcom/prismraw/camera/CameraEngine;->access$1300(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V

    .line 1996
    return-void

    .line 1999
    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;
    const-string v1, "burst"
    invoke-static {v0, p2, p1, v1}, Lcom/prismraw/camera/CameraPower;->traceExposure(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CaptureResult;Ljava/lang/String;)V
    invoke-static {v0, p1}, Lcom/prismraw/camera/RawTransaction;->burstResult(Lcom/prismraw/camera/CameraEngine;Landroid/hardware/camera2/CaptureResult;)Z
    move-result v0
    if-nez v0, :verified_result
    return-void
    :verified_result

    :try_start_0
    iget-object p3, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    iget p3, p3, Lcom/prismraw/camera/JsrSfBurst;->received:I

    .line 2000
    invoke-virtual {p2}, Landroid/hardware/camera2/CaptureRequest;->getTag()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    .line 2001
    iget-boolean v1, p0, Lcom/prismraw/camera/CameraEngine$8;->val$n7:Z

    if-eqz v1, :cond_3

    if-eqz v0, :cond_2

    iget v1, p0, Lcom/prismraw/camera/CameraEngine$8;->val$count:I

    add-int/lit8 v1, v1, -0x1

    if-ne v0, v1, :cond_3

    :cond_2
    const-string v1, "JCamFocus"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "BURST lens="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v3}, Lcom/prismraw/camera/CameraEngine;->access$1400(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/CameraEngine$Lens;

    move-result-object v3

    iget-object v3, v3, Lcom/prismraw/camera/CameraEngine$Lens;->id:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " frame="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " requested="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    sget-object v3, Landroid/hardware/camera2/CaptureRequest;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureRequest$Key;

    .line 2002
    invoke-virtual {p2, v3}, Landroid/hardware/camera2/CaptureRequest;->get(Landroid/hardware/camera2/CaptureRequest$Key;)Ljava/lang/Object;

    move-result-object p2

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v2, " actual="

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->LENS_FOCUS_DISTANCE:Landroid/hardware/camera2/CaptureResult$Key;

    .line 2003
    invoke-virtual {p1, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v2, " mode="

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->CONTROL_AF_MODE:Landroid/hardware/camera2/CaptureResult$Key;

    .line 2004
    invoke-virtual {p1, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v2, " af="

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->CONTROL_AF_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    invoke-virtual {p1, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v2, " state="

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    sget-object v2, Landroid/hardware/camera2/CaptureResult;->LENS_STATE:Landroid/hardware/camera2/CaptureResult$Key;

    .line 2005
    invoke-virtual {p1, v2}, Landroid/hardware/camera2/CaptureResult;->get(Landroid/hardware/camera2/CaptureResult$Key;)Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 2001
    invoke-static {v1, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 2006
    :cond_3
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    invoke-virtual {p2, v0, p1}, Lcom/prismraw/camera/JsrSfBurst;->result(ILandroid/hardware/camera2/CaptureResult;)V

    .line 2007
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    invoke-static {p1, p2, p3}, Lcom/prismraw/camera/CameraEngine;->access$7300(Lcom/prismraw/camera/CameraEngine;Lcom/prismraw/camera/JsrSfBurst;I)V

    .line 2008
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$7400(Lcom/prismraw/camera/CameraEngine;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 2011
    goto :goto_0

    .line 2009
    :catch_0
    move-exception p1

    .line 2010
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "JSR-SF \u8fde\u62cd\u5931\u8d25\uff1a"

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p1}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Lcom/prismraw/camera/CameraEngine;->access$1300(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V

    .line 2012
    :goto_0
    return-void

    .line 1992
    :cond_4
    :goto_1
    return-void
.end method

.method public onCaptureFailed(Landroid/hardware/camera2/CameraCaptureSession;Landroid/hardware/camera2/CaptureRequest;Landroid/hardware/camera2/CaptureFailure;)V
    .locals 2

    .line 2015
    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {v0}, Lcom/prismraw/camera/CameraEngine;->access$2600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession;

    move-result-object v0

    if-ne p1, v0, :cond_2

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$7200(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/JsrSfBurst;

    move-result-object p1

    iget-object v0, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    if-eq p1, v0, :cond_0

    goto :goto_0

    .line 2016
    :cond_0
    iget-boolean p1, p0, Lcom/prismraw/camera/CameraEngine$8;->val$n7:Z

    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$7500(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/N7CaptureDiagnostics;

    move-result-object p1

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Camera2 CaptureFailure  index="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p2}, Landroid/hardware/camera2/CaptureRequest;->getTag()Ljava/lang/Object;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v0, "  frame="

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    .line 2017
    invoke-virtual {p3}, Landroid/hardware/camera2/CaptureFailure;->getFrameNumber()J

    move-result-wide v0

    invoke-virtual {p2, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v0, "  reason="

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p3}, Landroid/hardware/camera2/CaptureFailure;->getReason()I

    move-result p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 2016
    invoke-virtual {p1, p2}, Lcom/prismraw/camera/N7CaptureDiagnostics;->stage(Ljava/lang/String;)V

    .line 2018
    :cond_1
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    const-string p2, "JSR-SF \u8fde\u62cd\u4e2d\u65ad\uff0c\u8bf7\u91cd\u8bd5"

    invoke-static {p1, p2}, Lcom/prismraw/camera/CameraEngine;->access$1300(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V

    .line 2019
    return-void

    .line 2015
    :cond_2
    :goto_0
    return-void
.end method

.method public onCaptureSequenceAborted(Landroid/hardware/camera2/CameraCaptureSession;I)V
    .locals 0

    .line 2028
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p2}, Lcom/prismraw/camera/CameraEngine;->access$2600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession;

    move-result-object p2

    if-ne p1, p2, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$7200(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/JsrSfBurst;

    move-result-object p1

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    if-ne p1, p2, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    const-string p2, "JSR-SF \u8fde\u62cd\u5df2\u4e2d\u6b62"

    invoke-static {p1, p2}, Lcom/prismraw/camera/CameraEngine;->access$1300(Lcom/prismraw/camera/CameraEngine;Ljava/lang/String;)V

    .line 2029
    :cond_0
    return-void
.end method

.method public onCaptureStarted(Landroid/hardware/camera2/CameraCaptureSession;Landroid/hardware/camera2/CaptureRequest;JJ)V
    .locals 0

    .line 1986
    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p2}, Lcom/prismraw/camera/CameraEngine;->access$2600(Lcom/prismraw/camera/CameraEngine;)Landroid/hardware/camera2/CameraCaptureSession;

    move-result-object p2

    if-eq p1, p2, :cond_0

    return-void

    .line 1987
    :cond_0
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p2}, Lcom/prismraw/camera/CameraEngine;->access$6800(Lcom/prismraw/camera/CameraEngine;)J

    move-result-wide p5

    invoke-static {p5, p6, p3, p4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p2

    invoke-static {p1, p2, p3}, Lcom/prismraw/camera/CameraEngine;->access$6802(Lcom/prismraw/camera/CameraEngine;J)J

    .line 1988
    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->this$0:Lcom/prismraw/camera/CameraEngine;

    invoke-static {p1}, Lcom/prismraw/camera/CameraEngine;->access$7200(Lcom/prismraw/camera/CameraEngine;)Lcom/prismraw/camera/JsrSfBurst;

    move-result-object p1

    iget-object p2, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    if-ne p1, p2, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    iget-wide p1, p1, Lcom/prismraw/camera/JsrSfBurst;->firstStartedAt:J

    const-wide/16 p3, 0x0

    cmp-long p1, p1, p3

    if-nez p1, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/CameraEngine$8;->val$batch:Lcom/prismraw/camera/JsrSfBurst;

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtimeNanos()J

    move-result-wide p2

    iput-wide p2, p1, Lcom/prismraw/camera/JsrSfBurst;->firstStartedAt:J

    .line 1989
    :cond_1
    return-void
.end method
