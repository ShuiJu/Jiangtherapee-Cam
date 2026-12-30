.class Lcom/prismraw/camera/MainActivity$4;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Landroid/widget/SeekBar$OnSeekBarChangeListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/prismraw/camera/MainActivity;->buildUi()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/prismraw/camera/MainActivity;


# direct methods
.method constructor <init>(Lcom/prismraw/camera/MainActivity;)V
    .locals 0

    .line 180
    iput-object p1, p0, Lcom/prismraw/camera/MainActivity$4;->this$0:Lcom/prismraw/camera/MainActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onProgressChanged(Landroid/widget/SeekBar;IZ)V
    .locals 0

    .line 180
    if-eqz p3, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity$4;->this$0:Lcom/prismraw/camera/MainActivity;

    invoke-static {p1}, Lcom/prismraw/camera/MainActivity;->access$1300(Lcom/prismraw/camera/MainActivity;)Z

    move-result p1

    if-nez p1, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity$4;->this$0:Lcom/prismraw/camera/MainActivity;

    invoke-static {p1, p2}, Lcom/prismraw/camera/MainActivity;->access$1400(Lcom/prismraw/camera/MainActivity;I)V

    :cond_0
    return-void
.end method

.method public onStartTrackingTouch(Landroid/widget/SeekBar;)V
    .locals 0

    .line 180
    return-void
.end method

.method public onStopTrackingTouch(Landroid/widget/SeekBar;)V
    .locals 2
    # Touching the current AE value (often the ISO endpoint) has no progress callback.
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity$4;->this$0:Lcom/prismraw/camera/MainActivity;
    invoke-static {v0}, Lcom/prismraw/camera/LiveExposure;->needsLock(Lcom/prismraw/camera/MainActivity;)Z
    move-result v1
    if-eqz v1, :done
    invoke-virtual {p1}, Landroid/widget/SeekBar;->getProgress()I
    move-result v1
    invoke-static {v0, v1}, Lcom/prismraw/camera/MainActivity;->access$1400(Lcom/prismraw/camera/MainActivity;I)V
    :done
    return-void
.end method
