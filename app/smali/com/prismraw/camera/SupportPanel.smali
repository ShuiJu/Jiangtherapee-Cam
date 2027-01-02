.class final Lcom/prismraw/camera/SupportPanel;
.super Ljava/lang/Object;
.source "SupportPanel.java"


# static fields
.field static final ANCHOR:Ljava/lang/String; = "jcam_support_anchor"

.field private static final QQ:Ljava/lang/String; = ""


# instance fields
.field final after:Ljava/lang/Runnable;

.field final card:Landroid/widget/LinearLayout;

.field closing:Z

.field final dialog:Landroid/app/Dialog;

.field final owner:Landroid/app/Activity;

.field final scrim:Landroid/view/View;

.field final stage:Landroid/widget/FrameLayout;

.field final updates:Landroid/widget/LinearLayout;


# direct methods
.method constructor <init>(Landroid/app/Activity;Ljava/lang/Runnable;)V
    .locals 10

    .line 31
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/prismraw/camera/SupportPanel;->owner:Landroid/app/Activity;

    iput-object p2, p0, Lcom/prismraw/camera/SupportPanel;->after:Ljava/lang/Runnable;

    new-instance v0, Landroid/app/Dialog;

    invoke-direct {v0, p1}, Landroid/app/Dialog;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/app/Dialog;->requestWindowFeature(I)Z

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0, p1}, Landroid/app/Dialog;->setOwnerActivity(Landroid/app/Activity;)V

    new-instance v0, Landroid/widget/FrameLayout;

    invoke-direct {v0, p1}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/prismraw/camera/SupportPanel;->stage:Landroid/widget/FrameLayout;

    new-instance v0, Landroid/view/View;

    invoke-direct {v0, p1}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/prismraw/camera/SupportPanel;->scrim:Landroid/view/View;

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->scrim:Landroid/view/View;

    const v2, -0x77eae1e4

    invoke-virtual {v0, v2}, Landroid/view/View;->setBackgroundColor(I)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->stage:Landroid/widget/FrameLayout;

    iget-object v2, p0, Lcom/prismraw/camera/SupportPanel;->scrim:Landroid/view/View;

    new-instance v3, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v4, -0x1

    invoke-direct {v3, v4, v4}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v2, v3}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 32
    invoke-static {p1}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    const/high16 v0, 0x41a00000    # 20.0f

    invoke-static {p1, v0}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v0

    iget-object v2, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v0, v0, v0, v0}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    const v2, -0x90c15

    const/16 v3, 0x16

    invoke-static {p1, v2, v3}, Lcom/prismraw/camera/Ui;->shape(Landroid/content/Context;II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    const/high16 v2, 0x40e00000    # 7.0f

    invoke-static {p1, v2}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v2

    int-to-float v2, v2

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setElevation(F)V

    .line 33
    new-instance v0, Landroid/widget/FrameLayout$LayoutParams;

    const/high16 v2, 0x43c30000    # 390.0f

    invoke-static {p1, v2}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v2

    invoke-virtual {p1}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v4

    invoke-virtual {v4}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v4

    iget v4, v4, Landroid/util/DisplayMetrics;->widthPixels:I

    const/high16 v5, 0x42200000    # 40.0f

    invoke-static {p1, v5}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v5

    sub-int/2addr v4, v5

    invoke-static {v2, v4}, Ljava/lang/Math;->min(II)I

    move-result v2

    const/4 v4, -0x2

    const/16 v5, 0x11

    invoke-direct {v0, v2, v4, v5}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    iget-object v2, p0, Lcom/prismraw/camera/SupportPanel;->stage:Landroid/widget/FrameLayout;

    iget-object v6, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v6, v0}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 34
    invoke-static {p1}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const/16 v2, 0x10

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    const/16 v6, 0x18

    const v7, -0xdec3cc

    const-string v8, "JCAM"

    invoke-static {p1, v8, v6, v7}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v6

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v8, 0x3f800000    # 1.0f

    const/4 v9, 0x0

    invoke-direct {v7, v9, v4, v8}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v6, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const/16 v4, 0x1b

    const v6, -0xbdacb5

    const-string v7, "\u00d7"

    invoke-static {p1, v7, v4, v6}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v4

    invoke-virtual {v4, v5}, Landroid/widget/TextView;->setGravity(I)V

    const-string v5, "\u5173\u95ed\u652f\u6301\u5f39\u7a97"

    invoke-virtual {v4, v5}, Landroid/widget/TextView;->setContentDescription(Ljava/lang/CharSequence;)V

    const-string v5, "support_close"

    invoke-virtual {v4, v5}, Landroid/widget/TextView;->setTag(Ljava/lang/Object;)V

    invoke-virtual {v4, v1}, Landroid/widget/TextView;->setFocusable(Z)V

    const v5, -0x181724

    invoke-static {p1, v5, v3}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v3

    invoke-virtual {v4, v3}, Landroid/widget/TextView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    new-instance v3, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda3;

    invoke-direct {v3, p0}, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda3;-><init>(Lcom/prismraw/camera/SupportPanel;)V

    invoke-virtual {v4, v3}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v5, 0x42300000    # 44.0f

    invoke-static {p1, v5}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v6

    invoke-static {p1, v5}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v7

    invoke-direct {v3, v6, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v4, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object v3, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v3, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    const/16 v3, 0xe

    invoke-static {v0, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 35
    const-string v0, "JCAM \u5f00\u6e90\u76f8\u673a\u4e2a\u4eba\u7ef4\u62a4\u7248\u672c"

    const v4, -0xd9c1ca

    invoke-static {p1, v0, v2, v4}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    iget-object v4, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v4, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    const/16 v4, 0xc

    invoke-static {v0, v4}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    const-string v4, "\u9879\u76ee\u4ed3\u5e93\uff1a"

    const v6, -0xb8a5af

    invoke-static {p1, v4, v3, v6}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v4

    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const-string v0, "https://github.com/ShuiJu/Jiangtherapee-Cam"

    const v4, -0xdf99a6

    invoke-static {p1, v0, v3, v4}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/TextView;->getPaintFlags()I

    move-result v4

    or-int/lit8 v4, v4, 0x8

    invoke-virtual {v0, v4}, Landroid/widget/TextView;->setPaintFlags(I)V

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setFocusable(Z)V

    invoke-static {p1, v5}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v4

    invoke-virtual {v0, v4}, Landroid/widget/TextView;->setMinHeight(I)V

    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setGravity(I)V

    new-instance v2, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda4;

    invoke-direct {v2, p0, p1}, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda4;-><init>(Lcom/prismraw/camera/SupportPanel;Landroid/app/Activity;)V

    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    iget-object v2, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-static {p1}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/SupportPanel;->updates:Landroid/widget/LinearLayout;

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    iget-object v2, p0, Lcom/prismraw/camera/SupportPanel;->updates:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 36
    const-string v0, "\u4e0a\u6e38\u9879\u76ee\uff1ay-g-jiang/Jiangtherapee-Cam"

    invoke-static {p1, v0, v3, v6}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    .line 37
    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    iget-object v2, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v2}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v2

    sub-int/2addr v2, v1

    invoke-virtual {v0, p1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;I)V

    .line 38
    iget-object p1, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->stage:Landroid/widget/FrameLayout;

    invoke-virtual {p1, v0}, Landroid/app/Dialog;->setContentView(Landroid/view/View;)V

    iget-object p1, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    invoke-virtual {p1, v9}, Landroid/app/Dialog;->setCancelable(Z)V

    iget-object p1, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    new-instance v0, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda5;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda5;-><init>(Lcom/prismraw/camera/SupportPanel;)V

    invoke-virtual {p1, v0}, Landroid/app/Dialog;->setOnKeyListener(Landroid/content/DialogInterface$OnKeyListener;)V

    iget-object p1, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    new-instance v0, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda6;

    invoke-direct {v0, p2}, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda6;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {p1, v0}, Landroid/app/Dialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    return-void
.end method

.method static content(Landroid/app/Activity;Landroid/view/View;Z)V
    .locals 10

    .line 15
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    if-eqz p2, :cond_0

    const v1, -0xeeeeef

    goto :goto_0

    :cond_0
    const v1, -0x90c15

    :goto_0
    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setBackgroundColor(I)V

    .line 16
    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v3, 0x0

    const/high16 v4, 0x3f800000    # 1.0f

    const/4 v5, -0x1

    invoke-direct {v2, v5, v3, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, p1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 17
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object p1

    const/16 v2, 0x11

    invoke-virtual {p1, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    invoke-virtual {p1, v1}, Landroid/widget/LinearLayout;->setBackgroundColor(I)V

    .line 18
    const v1, -0x152443

    const v3, -0xd6a2ae

    if-eqz p2, :cond_1

    move v4, v1

    goto :goto_1

    :cond_1
    move v4, v3

    :goto_1
    const-string v5, "GitHub"

    const/16 v6, 0xd

    invoke-static {p0, v5, v6, v4}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v4

    invoke-virtual {v4, v2}, Landroid/widget/TextView;->setGravity(I)V

    const-string v2, "jcam_support_anchor"

    invoke-virtual {v4, v2}, Landroid/widget/TextView;->setTag(Ljava/lang/Object;)V

    const/4 v2, 0x1

    invoke-virtual {v4, v2}, Landroid/widget/TextView;->setFocusable(Z)V

    const-string v5, "\u6253\u5f00 JCAM GitHub \u4ed3\u5e93"

    invoke-virtual {v4, v5}, Landroid/widget/TextView;->setContentDescription(Ljava/lang/CharSequence;)V

    if-eqz p2, :cond_2

    const v5, -0xcbc9cd

    goto :goto_2

    :cond_2
    const v5, -0x181724

    :goto_2
    const/16 v7, 0x12

    invoke-static {p0, v5, v7}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v5

    invoke-virtual {v4, v5}, Landroid/widget/TextView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    new-instance v5, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda0;

    invoke-direct {v5, p0}, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda0;-><init>(Landroid/app/Activity;)V

    invoke-virtual {v4, v5}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 19
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v7, 0x42f80000    # 124.0f

    invoke-static {p0, v7}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v7

    const/high16 v8, 0x42180000    # 38.0f

    invoke-static {p0, v8}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v9

    invoke-direct {v5, v7, v9}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p1, v4, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 20
    if-eqz p2, :cond_3

    goto :goto_3

    :cond_3
    move v1, v3

    :goto_3
    const-string p2, ""

    invoke-static {p0, p2, v6, v1}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p2

    .line 21
    const/16 v1, 0x10

    invoke-virtual {p2, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 22
    invoke-virtual {p2, v2}, Landroid/widget/TextView;->setSingleLine(Z)V

    .line 23
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v2, -0x2

    invoke-static {p0, v8}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v3

    invoke-direct {v1, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 24
    const/high16 v2, 0x41800000    # 16.0f

    invoke-static {p0, v2}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v2

    iput v2, v1, Landroid/widget/LinearLayout$LayoutParams;->leftMargin:I

    .line 25
    invoke-virtual {p1, p2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-virtual {p2}, Landroid/widget/TextView;->getCurrentTextColor()I

    move-result v1

    invoke-static {p0, p1, v1}, Lcom/prismraw/camera/SupportPanel;->versionFooter(Landroid/app/Activity;Landroid/widget/LinearLayout;I)Landroid/widget/LinearLayout;

    move-result-object p1

    .line 26
    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 27
    sget p1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 p2, 0x23

    if-lt p1, p2, :cond_4

    new-instance p1, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda1;

    invoke-direct {p1}, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda1;-><init>()V

    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->setOnApplyWindowInsetsListener(Landroid/view/View$OnApplyWindowInsetsListener;)V

    .line 28
    :cond_4
    invoke-virtual {p0, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    .line 29
    return-void
.end method

.method static synthetic lambda$content$0(Landroid/app/Activity;Landroid/view/View;)V
    .locals 0

    .line 18
    const-string p1, "https://github.com/ShuiJu/Jiangtherapee-Cam"

    invoke-static {p0, p1}, Lcom/prismraw/camera/JCamApplication;->open(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method static synthetic lambda$content$1(Landroid/view/View;Landroid/view/WindowInsets;)Landroid/view/WindowInsets;
    .locals 2

    .line 27
    invoke-static {}, Landroid/view/WindowInsets$Type;->navigationBars()I

    move-result v0

    invoke-virtual {p1, v0}, Landroid/view/WindowInsets;->getInsets(I)Landroid/graphics/Insets;

    move-result-object v0

    iget v0, v0, Landroid/graphics/Insets;->bottom:I

    const/4 v1, 0x0

    invoke-virtual {p0, v1, v1, v1, v0}, Landroid/view/View;->setPadding(IIII)V

    new-instance p0, Landroid/view/WindowInsets$Builder;

    invoke-direct {p0, p1}, Landroid/view/WindowInsets$Builder;-><init>(Landroid/view/WindowInsets;)V

    invoke-static {}, Landroid/view/WindowInsets$Type;->navigationBars()I

    move-result p1

    sget-object v0, Landroid/graphics/Insets;->NONE:Landroid/graphics/Insets;

    invoke-virtual {p0, p1, v0}, Landroid/view/WindowInsets$Builder;->setInsets(ILandroid/graphics/Insets;)Landroid/view/WindowInsets$Builder;

    invoke-virtual {p0}, Landroid/view/WindowInsets$Builder;->build()Landroid/view/WindowInsets;

    move-result-object p0

    return-object p0
.end method

.method static synthetic lambda$new$5(Ljava/lang/Runnable;Landroid/content/DialogInterface;)V
    .locals 0

    .line 38
    invoke-interface {p0}, Ljava/lang/Runnable;->run()V

    return-void
.end method

.method private static versionFooter(Landroid/app/Activity;Landroid/widget/LinearLayout;I)Landroid/widget/LinearLayout;
    .locals 6

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    invoke-virtual {p0}, Landroid/app/Activity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v1

    invoke-virtual {p0}, Landroid/app/Activity;->getPackageName()Ljava/lang/String;

    move-result-object v2

    const/4 v3, 0x0

    invoke-virtual {v1, v2, v3}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v1

    iget-object v1, v1, Landroid/content/pm/PackageInfo;->versionName:Ljava/lang/String;

    const-string v2, "JCAM "

    invoke-virtual {v2, v1}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0xc

    invoke-static {p0, v1, v2, p2}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    const/16 v2, 0x10

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setGravity(I)V

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v3, -0x2

    const/high16 v4, 0x42180000    # 38.0f

    invoke-static {p0, v4}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v4

    invoke-direct {v2, v3, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    const/high16 v4, 0x41000000    # 8.0f

    invoke-static {p0, v4}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result v4

    invoke-virtual {v2, v4}, Landroid/widget/LinearLayout$LayoutParams;->setMarginStart(I)V

    invoke-virtual {v0, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v4, 0x0

    const/high16 v5, 0x3f800000    # 1.0f

    invoke-direct {v2, v4, v3, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, p1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    return-object v0
.end method


# virtual methods
.method collapse()V
    .locals 8

    .line 41
    iget-boolean v0, p0, Lcom/prismraw/camera/SupportPanel;->closing:Z

    if-eqz v0, :cond_0

    return-void

    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/SupportPanel;->closing:Z

    iget-object v1, p0, Lcom/prismraw/camera/SupportPanel;->owner:Landroid/app/Activity;

    const v2, 0x1020002

    invoke-virtual {v1, v2}, Landroid/app/Activity;->findViewById(I)Landroid/view/View;

    move-result-object v1

    const-string v2, "jcam_support_anchor"

    invoke-virtual {v1, v2}, Landroid/view/View;->findViewWithTag(Ljava/lang/Object;)Landroid/view/View;

    move-result-object v1

    if-eqz v1, :cond_2

    invoke-virtual {v1}, Landroid/view/View;->isShown()Z

    move-result v2

    if-eqz v2, :cond_2

    iget-object v2, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v2}, Landroid/widget/LinearLayout;->getWidth()I

    move-result v2

    if-eqz v2, :cond_2

    invoke-static {}, Landroid/animation/ValueAnimator;->areAnimatorsEnabled()Z

    move-result v2

    if-nez v2, :cond_1

    goto/16 :goto_0

    .line 42
    :cond_1
    const/4 v2, 0x2

    new-array v3, v2, [I

    new-array v2, v2, [I

    iget-object v4, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v4, v3}, Landroid/widget/LinearLayout;->getLocationOnScreen([I)V

    invoke-virtual {v1, v2}, Landroid/view/View;->getLocationOnScreen([I)V

    const/4 v4, 0x0

    aget v5, v2, v4

    int-to-float v5, v5

    invoke-virtual {v1}, Landroid/view/View;->getWidth()I

    move-result v6

    int-to-float v6, v6

    const/high16 v7, 0x40000000    # 2.0f

    div-float/2addr v6, v7

    add-float/2addr v5, v6

    aget v4, v3, v4

    int-to-float v4, v4

    sub-float/2addr v5, v4

    iget-object v4, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v4}, Landroid/widget/LinearLayout;->getWidth()I

    move-result v4

    int-to-float v4, v4

    div-float/2addr v4, v7

    sub-float/2addr v5, v4

    aget v2, v2, v0

    int-to-float v2, v2

    invoke-virtual {v1}, Landroid/view/View;->getHeight()I

    move-result v4

    int-to-float v4, v4

    div-float/2addr v4, v7

    add-float/2addr v2, v4

    aget v0, v3, v0

    int-to-float v0, v0

    sub-float/2addr v2, v0

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getHeight()I

    move-result v0

    int-to-float v0, v0

    div-float/2addr v0, v7

    sub-float/2addr v2, v0

    .line 43
    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->scrim:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->animate()Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    const/4 v3, 0x0

    invoke-virtual {v0, v3}, Landroid/view/ViewPropertyAnimator;->alpha(F)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    const-wide/16 v3, 0x10e

    invoke-virtual {v0, v3, v4}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->animate()Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    invoke-virtual {v0, v5}, Landroid/view/ViewPropertyAnimator;->translationX(F)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    invoke-virtual {v0, v2}, Landroid/view/ViewPropertyAnimator;->translationY(F)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    invoke-virtual {v1}, Landroid/view/View;->getWidth()I

    move-result v2

    int-to-float v2, v2

    iget-object v3, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v3}, Landroid/widget/LinearLayout;->getWidth()I

    move-result v3

    int-to-float v3, v3

    div-float/2addr v2, v3

    invoke-virtual {v0, v2}, Landroid/view/ViewPropertyAnimator;->scaleX(F)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    invoke-virtual {v1}, Landroid/view/View;->getHeight()I

    move-result v2

    int-to-float v2, v2

    iget-object v3, p0, Lcom/prismraw/camera/SupportPanel;->card:Landroid/widget/LinearLayout;

    invoke-virtual {v3}, Landroid/widget/LinearLayout;->getHeight()I

    move-result v3

    int-to-float v3, v3

    div-float/2addr v2, v3

    invoke-virtual {v0, v2}, Landroid/view/ViewPropertyAnimator;->scaleY(F)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    const v2, 0x3df5c28f    # 0.12f

    invoke-virtual {v0, v2}, Landroid/view/ViewPropertyAnimator;->alpha(F)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    new-instance v2, Landroid/view/animation/AccelerateDecelerateInterpolator;

    invoke-direct {v2}, Landroid/view/animation/AccelerateDecelerateInterpolator;-><init>()V

    invoke-virtual {v0, v2}, Landroid/view/ViewPropertyAnimator;->setInterpolator(Landroid/animation/TimeInterpolator;)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    const-wide/16 v2, 0x12c

    invoke-virtual {v0, v2, v3}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    new-instance v2, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda7;

    invoke-direct {v2, p0, v1}, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda7;-><init>(Lcom/prismraw/camera/SupportPanel;Landroid/view/View;)V

    invoke-virtual {v0, v2}, Landroid/view/ViewPropertyAnimator;->withEndAction(Ljava/lang/Runnable;)Landroid/view/ViewPropertyAnimator;

    return-void

    .line 41
    :cond_2
    :goto_0
    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0}, Landroid/app/Dialog;->dismiss()V

    return-void
.end method

.method synthetic lambda$collapse$7$com-prismraw-camera-SupportPanel(Landroid/view/View;)V
    .locals 2

    .line 43
    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0}, Landroid/app/Dialog;->dismiss()V

    invoke-virtual {p1}, Landroid/view/View;->isAttachedToWindow()Z

    move-result v0

    if-eqz v0, :cond_0

    const v0, 0x3f6e147b    # 0.93f

    invoke-virtual {p1, v0}, Landroid/view/View;->setScaleX(F)V

    invoke-virtual {p1, v0}, Landroid/view/View;->setScaleY(F)V

    invoke-virtual {p1}, Landroid/view/View;->animate()Landroid/view/ViewPropertyAnimator;

    move-result-object p1

    const/high16 v0, 0x3f800000    # 1.0f

    invoke-virtual {p1, v0}, Landroid/view/ViewPropertyAnimator;->scaleX(F)Landroid/view/ViewPropertyAnimator;

    move-result-object p1

    invoke-virtual {p1, v0}, Landroid/view/ViewPropertyAnimator;->scaleY(F)Landroid/view/ViewPropertyAnimator;

    move-result-object p1

    const-wide/16 v0, 0x96

    invoke-virtual {p1, v0, v1}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;

    :cond_0
    return-void
.end method

.method synthetic lambda$new$2$com-prismraw-camera-SupportPanel(Landroid/view/View;)V
    .locals 0

    .line 34
    invoke-virtual {p0}, Lcom/prismraw/camera/SupportPanel;->collapse()V

    return-void
.end method

.method synthetic lambda$new$3$com-prismraw-camera-SupportPanel(Landroid/app/Activity;Landroid/view/View;)V
    .locals 0

    .line 35
    invoke-virtual {p0}, Lcom/prismraw/camera/SupportPanel;->collapse()V

    const-string p2, "https://github.com/ShuiJu/Jiangtherapee-Cam"

    invoke-static {p1, p2}, Lcom/prismraw/camera/JCamApplication;->open(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$new$4$com-prismraw-camera-SupportPanel(Landroid/content/DialogInterface;ILandroid/view/KeyEvent;)Z
    .locals 0

    .line 38
    const/4 p1, 0x4

    if-eq p2, p1, :cond_0

    const/4 p1, 0x0

    return p1

    :cond_0
    invoke-virtual {p3}, Landroid/view/KeyEvent;->getAction()I

    move-result p1

    const/4 p2, 0x1

    if-ne p1, p2, :cond_1

    invoke-virtual {p0}, Lcom/prismraw/camera/SupportPanel;->collapse()V

    :cond_1
    return p2
.end method

.method synthetic lambda$update$6$com-prismraw-camera-SupportPanel(Ljava/lang/String;Landroid/view/View;)V
    .locals 0

    .line 40
    iget-object p2, p0, Lcom/prismraw/camera/SupportPanel;->owner:Landroid/app/Activity;

    invoke-static {p2, p1}, Lcom/prismraw/camera/JCamApplication;->open(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method show()V
    .locals 3

    .line 39
    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0}, Landroid/app/Dialog;->getWindow()Landroid/view/Window;

    move-result-object v0

    new-instance v1, Landroid/graphics/drawable/ColorDrawable;

    const/4 v2, 0x0

    invoke-direct {v1, v2}, Landroid/graphics/drawable/ColorDrawable;-><init>(I)V

    invoke-virtual {v0, v1}, Landroid/view/Window;->setBackgroundDrawable(Landroid/graphics/drawable/Drawable;)V

    const/4 v1, 0x2

    invoke-virtual {v0, v1}, Landroid/view/Window;->clearFlags(I)V

    const/4 v1, -0x1

    invoke-virtual {v0, v1, v1}, Landroid/view/Window;->setLayout(II)V

    iget-object v2, p0, Lcom/prismraw/camera/SupportPanel;->dialog:Landroid/app/Dialog;

    invoke-virtual {v2}, Landroid/app/Dialog;->show()V

    invoke-virtual {v0, v1, v1}, Landroid/view/Window;->setLayout(II)V

    return-void
.end method

.method update(Ljava/lang/String;Ljava/lang/String;)V
    .locals 4

    .line 40
    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->updates:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v0

    if-lez v0, :cond_0

    return-void

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->updates:Landroid/widget/LinearLayout;

    const/16 v1, 0x8

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->updates:Landroid/widget/LinearLayout;

    const v2, -0x322a37

    invoke-static {v0, v2}, Lcom/prismraw/camera/Ui;->line(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->updates:Landroid/widget/LinearLayout;

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->updates:Landroid/widget/LinearLayout;

    iget-object v1, p0, Lcom/prismraw/camera/SupportPanel;->owner:Landroid/app/Activity;

    const/16 v2, 0x10

    const v3, -0xdec3cc

    invoke-static {v1, p1, v2, v3}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/SupportPanel;->updates:Landroid/widget/LinearLayout;

    iget-object v0, p0, Lcom/prismraw/camera/SupportPanel;->owner:Landroid/app/Activity;

    new-instance v1, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0, p2}, Lcom/prismraw/camera/SupportPanel$$ExternalSyntheticLambda2;-><init>(Lcom/prismraw/camera/SupportPanel;Ljava/lang/String;)V

    const-string p2, "\u67e5\u770b\u66f4\u65b0"

    const/4 v2, 0x0

    invoke-static {v0, p2, v2, v2, v1}, Lcom/prismraw/camera/Ui;->button(Landroid/content/Context;Ljava/lang/String;ZZLandroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    :cond_1
    return-void
.end method
