.class final Lcom/prismraw/camera/CaptureStyles$Shot;
.super Ljava/lang/Object;
.source "CaptureStyles.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/prismraw/camera/CaptureStyles;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "Shot"
.end annotation


# instance fields
.field final jtlProfile:Ljava/lang/String;

.field final stock:I

.field final style:I

.field calibration:Lcom/prismraw/camera/ColorCalibration;

.field skipFilter:Z

.field jpegBoostEv:D


# direct methods
.method constructor <init>(IILjava/lang/String;)V
    .locals 0

    .line 34
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 35
    iput p1, p0, Lcom/prismraw/camera/CaptureStyles$Shot;->style:I

    .line 36
    iput p2, p0, Lcom/prismraw/camera/CaptureStyles$Shot;->stock:I

    .line 37
    iput-object p3, p0, Lcom/prismraw/camera/CaptureStyles$Shot;->jtlProfile:Ljava/lang/String;

    .line 38
    return-void
.end method


# virtual methods
.method jpegRecipe()Lcom/prismraw/camera/EditRecipe;
    .locals 1
    new-instance v0, Lcom/prismraw/camera/EditRecipe;
    invoke-direct {v0}, Lcom/prismraw/camera/EditRecipe;-><init>()V
    invoke-static {p0, v0}, Lcom/prismraw/camera/CaptureColor;->prepare(Lcom/prismraw/camera/CaptureStyles$Shot;Lcom/prismraw/camera/EditRecipe;)V
    return-object v0
.end method
