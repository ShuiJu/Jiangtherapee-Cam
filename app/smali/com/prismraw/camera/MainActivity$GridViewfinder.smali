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

    iget v1, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusColor:I

    if-eqz v1, :cond_2

    .line 1121
    iget-object v1, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;

    const/high16 v2, 0x41980000    # 19.0f

    invoke-static {v1, v2}, Lcom/prismraw/camera/MainActivity;->access$1600(Lcom/prismraw/camera/MainActivity;F)I

    move-result v1

    int-to-float v1, v1

    iget-object v2, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;

    const/high16 v3, 0x40000000    # 2.0f

    invoke-static {v2, v3}, Lcom/prismraw/camera/MainActivity;->access$1600(Lcom/prismraw/camera/MainActivity;F)I

    move-result v2

    int-to-float v2, v2

    add-float v4, v1, v2

    .line 1122
    iget-object v5, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    iget v5, v5, Landroid/graphics/RectF;->left:F

    const/4 v6, 0x0

    invoke-static {v6, v5}, Ljava/lang/Math;->max(FF)F

    move-result v5

    add-float/2addr v5, v4

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->getWidth()I

    move-result v7

    int-to-float v7, v7

    iget-object v8, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    iget v8, v8, Landroid/graphics/RectF;->right:F

    invoke-static {v7, v8}, Ljava/lang/Math;->min(FF)F

    move-result v7

    sub-float/2addr v7, v4

    iget v8, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusX:F

    invoke-static {v7, v8}, Ljava/lang/Math;->min(FF)F

    move-result v7

    invoke-static {v5, v7}, Ljava/lang/Math;->max(FF)F

    move-result v5

    .line 1123
    iget-object v7, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    iget v7, v7, Landroid/graphics/RectF;->top:F

    invoke-static {v6, v7}, Ljava/lang/Math;->max(FF)F

    move-result v7

    add-float/2addr v7, v4

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/MainActivity$GridViewfinder;->getHeight()I

    move-result v8

    int-to-float v8, v8

    iget-object v9, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->imageBounds:Landroid/graphics/RectF;

    iget v9, v9, Landroid/graphics/RectF;->bottom:F

    invoke-static {v8, v9}, Ljava/lang/Math;->min(FF)F

    move-result v8

    sub-float/2addr v8, v4

    iget v4, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusY:F

    invoke-static {v8, v4}, Ljava/lang/Math;->min(FF)F

    move-result v4

    invoke-static {v7, v4}, Ljava/lang/Math;->max(FF)F

    move-result v4

    .line 1124
    iget-object v7, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusPaint:Landroid/graphics/Paint;

    sget-object v8, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {v7, v8}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1125
    iget-object v7, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusPaint:Landroid/graphics/Paint;

    invoke-virtual {v7, v2}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1126
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusPaint:Landroid/graphics/Paint;

    iget v7, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusColor:I

    invoke-virtual {v2, v7}, Landroid/graphics/Paint;->setColor(I)V

    .line 1127
    iget-object v2, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusPaint:Landroid/graphics/Paint;

    iget-object v7, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;

    invoke-static {v7, v3}, Lcom/prismraw/camera/MainActivity;->access$1600(Lcom/prismraw/camera/MainActivity;F)I

    move-result v3

    int-to-float v3, v3

    iget-object v7, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;

    const/high16 v8, 0x3f800000    # 1.0f

    invoke-static {v7, v8}, Lcom/prismraw/camera/MainActivity;->access$1600(Lcom/prismraw/camera/MainActivity;F)I

    move-result v7

    int-to-float v7, v7

    const/high16 v8, -0x60000000

    invoke-virtual {v2, v3, v6, v7, v8}, Landroid/graphics/Paint;->setShadowLayer(FFFI)V

    .line 1128
    sub-float v10, v5, v1

    sub-float v11, v4, v1

    add-float v12, v5, v1

    add-float v13, v4, v1

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;

    const/high16 v2, 0x40800000    # 4.0f

    invoke-static {v1, v2}, Lcom/prismraw/camera/MainActivity;->access$1600(Lcom/prismraw/camera/MainActivity;F)I

    move-result v1

    int-to-float v14, v1

    iget-object v1, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->this$0:Lcom/prismraw/camera/MainActivity;

    invoke-static {v1, v2}, Lcom/prismraw/camera/MainActivity;->access$1600(Lcom/prismraw/camera/MainActivity;F)I

    move-result v1

    int-to-float v15, v1

    iget-object v0, v0, Lcom/prismraw/camera/MainActivity$GridViewfinder;->focusPaint:Landroid/graphics/Paint;

    move-object/from16 v9, p1

    move-object/from16 v16, v0

    invoke-virtual/range {v9 .. v16}, Landroid/graphics/Canvas;->drawRoundRect(FFFFFFLandroid/graphics/Paint;)V

    .line 1130
    :cond_2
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
