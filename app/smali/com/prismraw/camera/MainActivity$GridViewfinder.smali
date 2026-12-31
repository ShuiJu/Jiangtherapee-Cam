.class final Lcom/prismraw/camera/MainActivity$GridViewfinder;
.super Landroid/view/View;
.source "MainActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/prismraw/camera/MainActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "GridViewfinder"
.end annotation


# instance fields
.field private focusColor:I

.field private final focusPaint:Landroid/graphics/Paint;

.field private focusX:F

.field private focusY:F

.field private final hideFocus:Ljava/lang/Runnable;

.field final imageBounds:Landroid/graphics/RectF;

.field mode:I

.field final paint:Landroid/graphics/Paint;

.field shown:Z

.field final synthetic this$0:Lcom/prismraw/camera/MainActivity;


# direct methods
.method constructor <init>(Lcom/prismraw/camera/MainActivity;Landroid/content/Context;)V
    .locals 0

    .line 1100
    iput-object p1, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;

    invoke-direct {p0, p2}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 1095
    new-instance p1, Landroid/graphics/Paint;

    const/4 p2, 0x1

    invoke-direct {p1, p2}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->paint:Landroid/graphics/Paint;

    new-instance p1, Landroid/graphics/RectF;

    invoke-direct {p1}, Landroid/graphics/RectF;-><init>()V

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    iput-boolean p2, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->shown:Z

    iput p2, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->mode:I

    .line 1096
    new-instance p1, Landroid/graphics/Paint;

    invoke-direct {p1, p2}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusPaint:Landroid/graphics/Paint;

    .line 1099
    new-instance p1, Lcom/prismraw/camera/MainActivity$GridViewfinder$$ExternalSyntheticLambda0;

    invoke-direct {p1, p0}, Lcom/prismraw/camera/MainActivity$GridViewfinder$$ExternalSyntheticLambda0;-><init>(Lcom/prismraw/camera/MainActivity$GridViewfinder;)V

    iput-object p1, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->hideFocus:Ljava/lang/Runnable;

    .line 1100
    const/4 p1, 0x2

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->setImportantForAccessibility(I)V

    return-void
.end method


# virtual methods
.method clearFocusMark()V
    .locals 1

    .line 1109
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->hideFocus:Ljava/lang/Runnable;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->removeCallbacks(Ljava/lang/Runnable;)Z

    .line 1110
    const/4 v0, 0x0

    iput v0, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusColor:I

    .line 1111
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->invalidate()V

    .line 1112
    return-void
.end method

.method protected onDraw(Landroid/graphics/Canvas;)V
    .locals 17

    .line 1114
    move-object/from16 v0, p0

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    invoke-virtual {v1}, Landroid/graphics/RectF;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    return-void

    .line 1115
    :cond_0
    iget v1, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->mode:I

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    iget-object v3, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->paint:Landroid/graphics/Paint;

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->getResources()Landroid/content/res/Resources;

    move-result-object v4

    invoke-virtual {v4}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v4

    iget v4, v4, Landroid/util/DisplayMetrics;->density:F

    move-object/from16 v5, p1

    invoke-static {v5, v2, v1, v3, v4}, Lcom/prismraw/camera/CompositionGrid;->draw(Landroid/graphics/Canvas;Landroid/graphics/RectF;ILandroid/graphics/Paint;F)V

    .line 1120
    :cond_1
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    move-object/from16 v5, p1

    invoke-static {v0, v5, v2}, Lcom/prismraw/camera/HudLevel;->draw(Landroid/view/View;Landroid/graphics/Canvas;Landroid/graphics/RectF;)V

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusPaint:Landroid/graphics/Paint;
    invoke-static {v1, v5, v2}, Lcom/prismraw/camera/PowerPanel;->reticle(Lcom/prismraw/camera/MainActivity;Landroid/graphics/Canvas;Landroid/graphics/Paint;)V
    return-void
.end method

.method showFocus(FFIJ)V
    .locals 1

    .line 1103
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->hideFocus:Ljava/lang/Runnable;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->removeCallbacks(Ljava/lang/Runnable;)Z

    .line 1104
    iput p1, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusX:F

    iput p2, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusY:F

    iput p3, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusColor:I

    .line 1105
    invoke-virtual {p0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->invalidate()V

    .line 1106
    const-wide/16 p1, 0x0

    cmp-long p1, p4, p1

    if-lez p1, :cond_0

    iget-object p1, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->hideFocus:Ljava/lang/Runnable;

    invoke-virtual {p0, p1, p4, p5}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 1107
    :cond_0
    return-void
.end method

.method toggle()V
    .locals 2

    .line 1101
    iget-object v0, p0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;

    invoke-static {v0}, Lcom/prismraw/camera/MainActivity;->access$1500(Lcom/prismraw/camera/MainActivity;)Landroid/view/View;

    move-result-object v1

    invoke-static {v0, p0, v1}, Lcom/prismraw/camera/ReferenceMenu;->open(Lcom/prismraw/camera/MainActivity;Lcom/prismraw/camera/MainActivity$GridViewfinder;Landroid/view/View;)V

    return-void
.end method
