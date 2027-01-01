.class public final Lcom/prismraw/camera/WorkspaceActivity;
.super Landroid/app/Activity;
.source "WorkspaceActivity.java"


# instance fields
.field private body:Landroid/widget/LinearLayout;

.field private contentScroll:Landroid/widget/ScrollView;

.field private cycle:Ljava/lang/String;

.field private filter:Ljava/lang/String;

.field private generation:I

.field private final hdrFinished:Landroid/content/BroadcastReceiver;

.field private final history:Ljava/util/ArrayDeque;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayDeque<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private final io:Ljava/util/concurrent/ExecutorService;

.field private loaded:Z

.field private oldest:Z

.field private page:Ljava/lang/String;

.field private photoCount:Landroid/widget/TextView;

.field private photoGrid:Landroid/widget/LinearLayout;

.field private photos:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/prismraw/camera/PhotoLibrary$Photo;",
            ">;"
        }
    .end annotation
.end field

.field private query:Ljava/lang/String;

.field private root:Landroid/widget/LinearLayout;

.field private tab:Ljava/lang/String;

.field private thumbnails:Lcom/prismraw/camera/GalleryThumbnails;


# direct methods
.method public static synthetic $r8$lambda$HKYovWa6orAGxuT5jwdQF-lQxs4(Lcom/prismraw/camera/WorkspaceActivity;)V
    .locals 0

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->pickRaw()V

    return-void
.end method

.method public static synthetic $r8$lambda$kIBdtDmssAS5-GV2hAEieE5fqPk(Lcom/prismraw/camera/WorkspaceActivity;)V
    .locals 0

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->loadPhotos()V

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 16
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    .line 18
    new-instance v0, Lcom/prismraw/camera/WorkspaceActivity$1;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/WorkspaceActivity$1;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->hdrFinished:Landroid/content/BroadcastReceiver;

    .line 21
    const-string v0, "library"

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->tab:Ljava/lang/String;

    const-string v0, "all"

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->filter:Ljava/lang/String;

    const-string v0, ""

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->query:Ljava/lang/String;

    const-string v0, "year"

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->cycle:Ljava/lang/String;

    .line 23
    new-instance v0, Ljava/util/ArrayDeque;

    invoke-direct {v0}, Ljava/util/ArrayDeque;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->history:Ljava/util/ArrayDeque;

    .line 24
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->io:Ljava/util/concurrent/ExecutorService;

    .line 25
    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->photos:Ljava/util/List;

    return-void
.end method

.method private about()V
    .locals 14

    .line 170
    new-instance v0, Lcom/prismraw/camera/Ui$Mark;

    const/4 v1, 0x0

    invoke-direct {v0, p0, v1}, Lcom/prismraw/camera/Ui$Mark;-><init>(Landroid/content/Context;Z)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v3, 0x43160000    # 150.0f

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    const/4 v4, -0x1

    invoke-direct {v2, v4, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v1, v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const/16 v0, 0x1e

    const v1, -0xe6dedb

    const-string v2, "JCAM"

    invoke-static {p0, v2, v0, v1}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    const/16 v1, 0x11

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setGravity(I)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v2, 0xa

    invoke-static {v0, v2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const/16 v0, 0xd

    const v2, -0x968e91

    const-string v3, "\u672c\u673a\u663e\u5f71"

    invoke-direct {p0, v3, v0, v2}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setGravity(I)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x1c

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const-string v0, "\u4ece\u539f\u7247\u5f00\u59cb"

    const-string v1, "\u72ec\u7acb\u8bbe\u8ba1\u7684 Android \u76f8\u673a\u3002\u4fdd\u7559\u7cfb\u7edf\u63d0\u4f9b\u7684\u539f\u59cb DNG\uff0c\u8ba9\u62cd\u6444\u3001\u6574\u7406\u3001\u8c03\u6574\u4e0e\u670d\u52a1\u5404\u6709\u6e05\u6670\u7684\u4f4d\u7f6e\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "\u5f53\u524d\u8fdb\u5ea6"

    const-string v1, "\u5df2\u652f\u6301\u539f\u59cb\u62cd\u6444\u3001\u7167\u7247\u7ba1\u7406\u3001\u4e09\u5e27\u53ca\u4e5d\u5e27 HDR\u3001\u5149\u8c31\u80f6\u7247\u3001G \u9ed1\u767d\u548c JPEG \u5bfc\u51fa\u3002JTL \u5728\u672c\u673a\u8fd0\u884c\u5f95\u5361\u751f\u52a8\u7f51\u7edc\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    iget-object v3, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v7, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda52;

    invoke-direct {v7, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda52;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v4, "file"

    const-string v5, "\u652f\u6301\u4f5c\u8005 \u00b7 Donation"

    const-string v6, ""

    move-object v2, p0

    invoke-direct/range {v2 .. v7}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    const-string v0, "\u7b2c\u4e09\u65b9\u7ec4\u4ef6"

    const-string v1, "\u672c\u5ba2\u6237\u7aef\u4ee5 GPLv3 \u5f00\u6e90\u3002RAW \u89e3\u7801\u4f7f\u7528 LibRaw 0.22.1\uff08LGPL 2.1\uff09\uff0c\u80f6\u7247\u5f15\u64ce\u4f7f\u7528 Spektrafilm Android\u3002\u8f6f\u4ef6\u6309\u73b0\u72b6\u63d0\u4f9b\uff0c\u4e0d\u4f5c\u62c5\u4fdd\u3002\u6e90\u7801\u3001\u6784\u5efa\u811a\u672c\u53ca\u7b2c\u4e09\u65b9\u8bb8\u53ef\u968f\u5bf9\u5e94\u6e90\u7801\u5305\u63d0\u4f9b\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "LuckyHDR \u00b7 Princeton \u4e0e Adobe"

    const-string v1, "https://lucky-hdr.github.io/"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->credit(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "Spektrafilm for Android by Akshay Sharma"

    const-string v1, "https://github.com/thetechgeekko/Spektrafilm-android"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->credit(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "Film modeling powered by spektrafilm (Andrea Volpato)"

    const-string v1, "https://github.com/andreavolpato/spektrafilm"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->credit(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "\u80f6\u7247\u6570\u636e\u7f72\u540d"

    const-string v1, "spektrafilm by Andrea Volpato \u00b7 CC BY-SA 4.0\u3002\u4fdd\u7559\u6240\u56fa\u5b9a Android \u7248\u672c\u7684 GPLv3 \u6570\u636e\u58f0\u660e\u53ca\u539f\u4f5c\u8005\u8bb8\u53ef\uff0c\u6570\u636e\u6587\u4ef6\u672a\u7ecf\u672c\u9879\u76ee\u4fee\u6539\u3002\u80f6\u7247\u540d\u79f0\u4ec5\u7528\u4e8e\u8bc6\u522b\u914d\u7f6e\u6765\u6e90\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    iget-object v3, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v7, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda53;

    invoke-direct {v7, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda53;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v4, "file"

    const-string v5, "\u5f00\u6e90\u8bb8\u53ef\u4e0e\u5b8c\u6574\u7f72\u540d"

    const-string v6, ""

    invoke-direct/range {v2 .. v7}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v9, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v13, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda54;

    invoke-direct {v13, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda54;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v10, "file"

    const-string v11, "Android NDK \u8fd0\u884c\u5e93\u8bb8\u53ef"

    const-string v12, ""

    move-object v8, p0

    invoke-direct/range {v8 .. v13}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    const-string v0, "\u8272\u5f69\u5de5\u4f5c\u7a7a\u95f4"

    const-string v1, "\u539f\u59cb DNG \u4fdd\u7559\u4f20\u611f\u5668\u6570\u636e\u3002\u6697\u623f\u5728 ProPhoto RGB \u4e2d\u5904\u7406\uff0cJPEG \u672b\u7aef\u8f6c\u6362\u4e3a sRGB \u5e76\u5d4c\u5165 ICC\u3002GPU \u9884\u89c8\u4e0e\u5bfc\u51fa\u7ecf\u8fc7\u6570\u503c\u5bf9\u7167\uff0c\u771f\u5b9e\u8272\u5f69\u51c6\u786e\u6027\u4ecd\u9700\u8272\u5361\u548c\u4e0d\u540c\u5149\u6e90\u9a8c\u8bc1\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$000(Lcom/prismraw/camera/WorkspaceActivity;)Ljava/lang/String;
    .locals 0

    .line 16
    iget-object p0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    return-object p0
.end method

.method static synthetic access$100(Lcom/prismraw/camera/WorkspaceActivity;)V
    .locals 0

    .line 16
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->loadPhotos()V

    return-void
.end method

.method static synthetic access$202(Lcom/prismraw/camera/WorkspaceActivity;Ljava/lang/String;)Ljava/lang/String;
    .locals 0

    .line 16
    iput-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->query:Ljava/lang/String;

    return-object p1
.end method

.method static synthetic access$300(Lcom/prismraw/camera/WorkspaceActivity;)V
    .locals 0

    .line 16
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->renderPhotos()V

    return-void
.end method

.method private account()V
    .locals 13

    .line 150
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    new-instance v1, Landroid/widget/FrameLayout;

    invoke-direct {v1, p0}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->palette(Landroid/content/Context;)Lcom/prismraw/camera/ThemePalette;
    move-result-object v2
    iget v2, v2, Lcom/prismraw/camera/ThemePalette;->pale:I

    const/16 v3, 0x1c

    invoke-static {p0, v2, v3}, Lcom/prismraw/camera/Ui;->shape(Landroid/content/Context;II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/FrameLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    new-instance v2, Lcom/prismraw/camera/Ui$Glyph;

    const-string v3, "user"

    const v4, -0x4ad4d5

    invoke-direct {v2, p0, v3, v4}, Lcom/prismraw/camera/Ui$Glyph;-><init>(Landroid/content/Context;Ljava/lang/String;I)V

    new-instance v3, Landroid/widget/FrameLayout$LayoutParams;

    const/high16 v4, 0x41d00000    # 26.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v5

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    const/16 v6, 0x11

    invoke-direct {v3, v5, v4, v6}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    invoke-virtual {v1, v2, v3}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v3, 0x42600000    # 56.0f

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    invoke-direct {v2, v4, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v1

    const/high16 v2, 0x41600000    # 14.0f

    invoke-direct {p0, v2}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v2

    const/4 v3, 0x0

    invoke-virtual {v1, v2, v3, v3, v3}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    const-string v2, "\u81ea\u5728\u62cd\u6444"

    const/16 v4, 0x16

    const v5, -0xe6dedb

    invoke-static {p0, v2, v4, v5}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/4 v2, 0x7

    invoke-static {v1, v2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const/16 v2, 0xc

    const v6, -0x968e91

    const-string v7, "\u672a\u767b\u5f55 \u00b7 \u539f\u7247\u4fdd\u5b58\u5728\u672c\u673a"

    invoke-direct {p0, v7, v2, v6}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v6, -0x2

    const/high16 v7, 0x3f800000    # 1.0f

    invoke-direct {v2, v3, v6, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-static {v0, v4}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda8;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda8;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u767b\u5f55 / \u6ce8\u518c"

    const/4 v6, 0x1

    invoke-direct {p0, v0, v2, v6, v1}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x14

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 151
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->card(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const/16 v2, 0x18

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->palette(Landroid/content/Context;)Lcom/prismraw/camera/ThemePalette;
    move-result-object v5
    iget v5, v5, Lcom/prismraw/camera/ThemePalette;->card:I
    invoke-static {p0, v5, v2}, Lcom/prismraw/camera/Ui;->shape(Landroid/content/Context;II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const-string v2, "JCAM"

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->palette(Landroid/content/Context;)Lcom/prismraw/camera/ThemePalette;
    move-result-object v5
    iget v5, v5, Lcom/prismraw/camera/ThemePalette;->accent:I

    invoke-static {p0, v2, v5}, Lcom/prismraw/camera/Ui;->overline(Landroid/content/Context;Ljava/lang/String;I)Landroid/widget/TextView;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 v2, 0x10

    invoke-static {v0, v2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const-string v2, "\u4e3a\u521b\u4f5c\uff0c\u7559\u66f4\u591a\u53ef\u80fd\u3002"

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->palette(Landroid/content/Context;)Lcom/prismraw/camera/ThemePalette;
    move-result-object v5
    iget v5, v5, Lcom/prismraw/camera/ThemePalette;->ink:I

    invoke-static {p0, v2, v4, v5}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 v2, 0xa

    invoke-static {v0, v2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const/16 v2, 0xd

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->palette(Landroid/content/Context;)Lcom/prismraw/camera/ThemePalette;
    move-result-object v4
    iget v4, v4, Lcom/prismraw/camera/ThemePalette;->secondary:I

    const-string v8, "\u4f1a\u5458\u670d\u52a1\u51c6\u5907\u4e2d\uff0c\u6743\u76ca\u4e0e\u4ef7\u683c\u5c06\u968f\u670d\u52a1\u516c\u5e03\u3002"

    invoke-direct {p0, v8, v2, v4}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    const/high16 v4, 0x40800000    # 4.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    int-to-float v4, v4

    invoke-virtual {v2, v4, v7}, Landroid/widget/TextView;->setLineSpacing(FF)V

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda9;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda9;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u4e86\u89e3\u4f1a\u5458  \u2192"

    invoke-static {p0, v2, v3, v6, v1}, Lcom/prismraw/camera/Ui;->button(Landroid/content/Context;Ljava/lang/String;ZZLandroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v1

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v3, 0x42480000    # 50.0f

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    invoke-direct {v2, v5, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 152
    const-string v0, "\u6211\u7684\u8bb0\u5f55"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->section(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v6, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda10;

    invoke-direct {v6, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda10;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v3, "clock"

    const-string v4, "\u670d\u52a1\u4efb\u52a1"

    const-string v5, ""

    move-object v1, p0

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v8, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v12, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda11;

    invoke-direct {v12, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda11;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v9, "file"

    const-string v10, "\u7528\u91cf\u8bb0\u5f55"

    const-string v11, ""

    move-object v7, p0

    invoke-direct/range {v7 .. v12}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v5, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda12;

    invoke-direct {v5, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda12;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "star"

    const-string v3, "\u8ba2\u5355\u4e0e\u8ba2\u9605"

    const-string v4, ""

    move-object v0, p0

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    const-string v0, "\u5e94\u7528"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->section(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v6, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda13;

    invoke-direct {v6, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda13;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v3, "settings"

    const-string v4, "\u504f\u597d\u8bbe\u7f6e"

    const-string v5, ""

    move-object v1, p0

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v8, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v12, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda14;

    invoke-direct {v12, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda14;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v9, "help"

    const-string v10, "\u4f7f\u7528\u6307\u5357"

    const-string v11, ""

    invoke-direct/range {v7 .. v12}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v5, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda15;

    invoke-direct {v5, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda15;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "shield"

    const-string v3, "\u9690\u79c1\u8bf4\u660e"

    const-string v4, ""

    move-object v0, p0

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v7, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v11, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda16;

    invoke-direct {v11, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda16;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v8, "camera"

    const-string v9, "\u5173\u4e8e JCAM"

    const-string v10, ""

    move-object v6, p0

    invoke-direct/range {v6 .. v11}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    .line 153
    return-void
.end method

.method private action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;
    .locals 1

    .line 47
    new-instance v0, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda33;

    invoke-direct {v0, p4}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda33;-><init>(Ljava/lang/Runnable;)V

    const/4 p4, 0x0

    invoke-static {p0, p2, p3, p4, v0}, Lcom/prismraw/camera/Ui;->button(Landroid/content/Context;Ljava/lang/String;ZZLandroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object p2

    new-instance p3, Landroid/widget/LinearLayout$LayoutParams;

    const/4 p4, -0x1

    const/4 v0, -0x2

    invoke-direct {p3, p4, v0}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p1, p2, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    return-object p2
.end method

.method private article(Ljava/lang/String;Ljava/lang/String;)V
    .locals 3

    .line 167
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->card(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const/16 v1, 0x12

    const v2, -0xe6dedb

    invoke-static {p0, p1, v1, v2}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 p1, 0xc

    invoke-static {v0, p1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    invoke-direct {p0, v0, p2}, Lcom/prismraw/camera/WorkspaceActivity;->paragraph(Landroid/widget/LinearLayout;Ljava/lang/String;)V

    iget-object p2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {p2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object p2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-static {p2, p1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    return-void
.end method

.method private credit(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    .line 171
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, "\n"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0xe

    const v0, -0x968e91

    invoke-direct {p0, p1, p2, v0}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    const/4 p2, 0x1

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setAutoLinkMask(I)V

    invoke-static {}, Landroid/text/method/LinkMovementMethod;->getInstance()Landroid/text/method/MovementMethod;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setMovementMethod(Landroid/text/method/MovementMethod;)V

    const/high16 p2, 0x41000000    # 8.0f

    invoke-direct {p0, p2}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result p2

    const/high16 v0, 0x41800000    # 16.0f

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v0

    const/4 v1, 0x0

    invoke-virtual {p1, v1, p2, v1, v0}, Landroid/widget/TextView;->setPadding(IIII)V

    iget-object p2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {p2, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    return-void
.end method

.method private dp(F)I
    .locals 0

    .line 26
    invoke-static {p0, p1}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result p1

    return p1
.end method

.method private empty(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;
    .locals 4

    .line 49
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->card(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setGravity(I)V

    const/16 v1, 0x12

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    new-instance v1, Lcom/prismraw/camera/Ui$Glyph;

    const v2, -0x4ad4d5

    invoke-direct {v1, p0, p2, v2}, Lcom/prismraw/camera/Ui$Glyph;-><init>(Landroid/content/Context;Ljava/lang/String;I)V

    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v2, 0x42100000    # 36.0f

    invoke-direct {p0, v2}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    invoke-direct {p0, v2}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v2

    invoke-direct {p2, v3, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const/16 p2, 0x16

    invoke-static {v0, p2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const/16 v1, 0x15

    const v2, -0xe6dedb

    invoke-static {p0, p3, v1, v2}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p3

    const/16 v1, 0x11

    invoke-virtual {p3, v1}, Landroid/widget/TextView;->setGravity(I)V

    invoke-virtual {v0, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 p3, 0xc

    invoke-static {v0, p3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const/16 p3, 0xe

    const v2, -0x968e91

    invoke-direct {p0, p4, p3, v2}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p3

    invoke-virtual {p3, v1}, Landroid/widget/TextView;->setGravity(I)V

    const/high16 p4, 0x40a00000    # 5.0f

    invoke-direct {p0, p4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result p4

    int-to-float p4, p4

    const/high16 v1, 0x3f800000    # 1.0f

    invoke-virtual {p3, p4, v1}, Landroid/widget/TextView;->setLineSpacing(FF)V

    new-instance p4, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x1

    const/4 v2, -0x2

    invoke-direct {p4, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, p3, p4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-static {v0, p2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {p2, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p1, v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    return-object v0
.end method

.method private help()V
    .locals 2

    .line 169
    const-string v0, "01 / \u62cd\u4e00\u5f20\u539f\u7247"

    const-string v1, "\u5728\u62cd\u6444\u9875\u6309\u4e0b\u5706\u5f62\u5feb\u95e8\u3002\u4fdd\u5b58\u5b8c\u6210\u540e\uff0c\u53ef\u5728\u201c\u7167\u7247\u201d\u4e2d\u627e\u5230 DNG\u3002\u70b9\u6309\u53d6\u666f\u533a\u53ef\u5f00\u5173\u6784\u56fe\u7ebf\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "02 / \u63a7\u5236\u66dd\u5149"

    const-string v1, "\u5728\u53d6\u666f\u4e0a\u5212\u6216\u70b9\u201c\u62cd\u6444\u63a7\u5236\u201d\u5c55\u5f00\u53c2\u6570\uff0c\u4e0b\u5212\u6536\u8d77\u3002\u5de6\u53f3\u5212\u52a8\u53d6\u666f\u6216\u70b9\u955c\u5934\u6309\u94ae\u5207\u6362\u540e\u6444\u3002\u70b9\u9009\u66dd\u5149\u3001ISO \u6216\u5feb\u95e8\u8c03\u8282\u53c2\u6570\u3002\u66f4\u6539 ISO \u6216\u5feb\u95e8\u4f1a\u8fdb\u5165\u624b\u52a8\u66dd\u5149\uff1b\u70b9\u51fb\u201c\u81ea\u52a8\u201d\u6062\u590d\u3002\u8d85\u5e7f\u3001\u4e3b\u6444\u3001\u957f\u7126\u5404\u81ea\u4fdd\u5b58\u539f\u59cb DNG\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "03 / \u6574\u7406\u4e0e\u8c03\u6574"

    const-string v1, "\u7167\u7247\u5e93\u652f\u6301\u540d\u79f0\u641c\u7d22\u3001\u6536\u85cf\u548c\u5df2\u8c03\u6574\u7b5b\u9009\u3002\u6253\u5f00\u539f\u4ef6\u53ef\u4fdd\u5b58\u72ec\u7acb\u8c03\u6574\u914d\u65b9\u3002\u6697\u623f\u652f\u6301\u5b9e\u65f6\u8c03\u6574\u3001\u4e09\u79cd\u6a21\u5f0f\u548c JPEG \u5bfc\u51fa\uff0c\u539f\u59cb DNG \u59cb\u7ec8\u4fdd\u7559\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "04 / \u670d\u52a1\u4e0e\u4f1a\u5458"

    const-string v1, "\u5728\u7ebf\u670d\u52a1\u3001\u8d26\u53f7\u4e0e\u8ba2\u9605\u5c1a\u672a\u5f00\u653e\uff0c\u9875\u9762\u4e0d\u4f1a\u53d1\u8d77\u771f\u5b9e\u8d2d\u4e70\uff0c\u4e5f\u4e0d\u4e0a\u4f20\u539f\u7247\u3002\u4ef7\u683c\u548c\u670d\u52a1\u5185\u5bb9\u5c06\u5728\u6b63\u5f0f\u5f00\u653e\u540e\u663e\u793a\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "\u53d6\u666f\u989c\u8272"

    const-string v1, "\u76f8\u673a\u53d6\u666f\u6765\u81ea\u7cfb\u7edf\u5904\u7406\u3002\u80f6\u7247\u548c G \u9ed1\u767d\u5728\u62cd\u6444\u540e\u8fdb\u5165\u6697\u623f\u9884\u89c8\uff1bG \u9ed1\u767d\u53ea\u4f7f\u7528\u539f\u59cb\u7eff\u8272\u91c7\u6837\u3002\u7cfb\u7edf\u53d6\u666f\u4e0d\u4ee3\u8868 RAW \u6210\u7247\u989c\u8272\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method private isTab(Ljava/lang/String;)Z
    .locals 1

    .line 33
    const-string v0, "library"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, "services"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, "account"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p1, 0x1

    :goto_1
    return p1
.end method

.method static synthetic lambda$action$4(Ljava/lang/Runnable;Landroid/view/View;)V
    .locals 0

    .line 47
    invoke-interface {p0}, Ljava/lang/Runnable;->run()V

    return-void
.end method

.method static synthetic lambda$login$37(Landroid/view/View;)V
    .locals 0

    .line 160
    return-void
.end method

.method static synthetic lambda$membership$32(Landroid/view/View;)V
    .locals 0

    .line 156
    return-void
.end method

.method static synthetic lambda$row$5(Ljava/lang/Runnable;Landroid/view/View;)V
    .locals 0

    .line 48
    invoke-interface {p0}, Ljava/lang/Runnable;->run()V

    return-void
.end method

.method static synthetic lambda$viewResult$16(ILandroid/graphics/ImageDecoder;Landroid/graphics/ImageDecoder$ImageInfo;Landroid/graphics/ImageDecoder$Source;)V
    .locals 1

    .line 136
    invoke-virtual {p2}, Landroid/graphics/ImageDecoder$ImageInfo;->getSize()Landroid/util/Size;

    move-result-object p3

    invoke-virtual {p3}, Landroid/util/Size;->getWidth()I

    move-result p3

    invoke-virtual {p2}, Landroid/graphics/ImageDecoder$ImageInfo;->getSize()Landroid/util/Size;

    move-result-object p2

    invoke-virtual {p2}, Landroid/util/Size;->getHeight()I

    move-result p2

    .line 137
    int-to-float p0, p0

    invoke-static {p3, p2}, Ljava/lang/Math;->max(II)I

    move-result v0

    int-to-float v0, v0

    div-float/2addr p0, v0

    const/high16 v0, 0x3f800000    # 1.0f

    invoke-static {v0, p0}, Ljava/lang/Math;->min(FF)F

    move-result p0

    .line 138
    int-to-float p3, p3

    mul-float/2addr p3, p0

    invoke-static {p3}, Ljava/lang/Math;->round(F)I

    move-result p3

    const/4 v0, 0x1

    invoke-static {v0, p3}, Ljava/lang/Math;->max(II)I

    move-result p3

    int-to-float p2, p2

    mul-float/2addr p2, p0

    invoke-static {p2}, Ljava/lang/Math;->round(F)I

    move-result p0

    invoke-static {v0, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    invoke-virtual {p1, p3, p0}, Landroid/graphics/ImageDecoder;->setTargetSize(II)V

    .line 139
    return-void
.end method

.method private legal(Ljava/lang/String;)V
    .locals 2

    .line 172
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->io:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda36;

    invoke-direct {v1, p0, p1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda36;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Ljava/lang/String;)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->submit(Ljava/lang/Runnable;)Ljava/util/concurrent/Future;

    return-void
.end method

.method private library()V
    .locals 11

    .line 61
    invoke-static {p0}, Lcom/prismraw/camera/JtlWorker;->prepare(Landroid/content/Context;)V

    .line 62
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda34;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda34;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u5bfc\u5165 DNG \u00b7 ToLeica"

    const/4 v3, 0x1

    invoke-direct {p0, v0, v2, v3, v1}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0xc

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 63
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    iget-boolean v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->loaded:Z

    if-eqz v2, :cond_0

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->photos:Ljava/util/List;

    invoke-interface {v4}, Ljava/util/List;->size()I

    move-result v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v4, " \u5f20\u7167\u7247"

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    goto :goto_0

    :cond_0
    const-string v2, "\u6b63\u5728\u8bfb\u53d6\u7167\u7247"

    :goto_0
    const/16 v4, 0xd

    const v5, -0x968e91

    invoke-direct {p0, v2, v4, v5}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    iput-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoCount:Landroid/widget/TextView;

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoCount:Landroid/widget/TextView;

    new-instance v4, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v6, 0x41e00000    # 28.0f

    invoke-direct {p0, v6}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v6

    const/4 v7, 0x0

    const/high16 v8, 0x3f800000    # 1.0f

    invoke-direct {v4, v7, v6, v8}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const-string v2, "ON DEVICE"

    invoke-static {p0, v2, v5}, Lcom/prismraw/camera/Ui;->overline(Landroid/content/Context;Ljava/lang/String;I)Landroid/widget/TextView;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 64
    new-instance v0, Landroid/widget/EditText;

    invoke-direct {v0, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    const-string v1, "library_search"

    invoke-virtual {v0, v1}, Landroid/widget/EditText;->setTag(Ljava/lang/Object;)V

    invoke-virtual {v0, v3}, Landroid/widget/EditText;->setSingleLine(Z)V

    const/high16 v1, 0x41600000    # 14.0f

    invoke-virtual {v0, v1}, Landroid/widget/EditText;->setTextSize(F)V

    const v1, -0xe6dedb

    invoke-virtual {v0, v1}, Landroid/widget/EditText;->setTextColor(I)V

    invoke-virtual {v0, v5}, Landroid/widget/EditText;->setHintTextColor(I)V

    const-string v1, "\u641c\u7d22\u7167\u7247\u540d\u79f0"

    invoke-virtual {v0, v1}, Landroid/widget/EditText;->setHint(Ljava/lang/CharSequence;)V

    invoke-virtual {v0, v1}, Landroid/widget/EditText;->setContentDescription(Ljava/lang/CharSequence;)V

    const/high16 v1, 0x41800000    # 16.0f

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v2

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v1

    invoke-virtual {v0, v2, v7, v1, v7}, Landroid/widget/EditText;->setPadding(IIII)V

    const/16 v1, 0xe

    const/4 v2, -0x1

    invoke-static {p0, v2, v1}, Lcom/prismraw/camera/Ui;->shape(Landroid/content/Context;II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/EditText;->setBackground(Landroid/graphics/drawable/Drawable;)V

    invoke-virtual {v0, v3}, Landroid/widget/EditText;->setInputType(I)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->query:Ljava/lang/String;

    invoke-virtual {v0, v1}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v4, 0x42400000    # 48.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v5

    invoke-direct {v3, v2, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v1, v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$2;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$2;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    invoke-virtual {v0, v1}, Landroid/widget/EditText;->addTextChangedListener(Landroid/text/TextWatcher;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x10

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 65
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const-string v1, "edited"

    const-string v2, "favorites"

    const-string v3, "all"

    filled-new-array {v3, v1, v2}, [Ljava/lang/String;

    move-result-object v1

    const-string v2, "\u5df2\u8c03\u6574"

    const-string v3, "\u6536\u85cf"

    const-string v5, "\u5168\u90e8"

    filled-new-array {v5, v2, v3}, [Ljava/lang/String;

    move-result-object v2

    move v3, v7

    :goto_1
    const/4 v5, 0x3

    if-ge v3, v5, :cond_2

    aget-object v5, v1, v3

    aget-object v6, v2, v3

    iget-object v9, p0, Lcom/prismraw/camera/WorkspaceActivity;->filter:Ljava/lang/String;

    invoke-virtual {v9, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    new-instance v10, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda35;

    invoke-direct {v10, p0, v5, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda35;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Ljava/lang/String;Landroid/widget/LinearLayout;[Ljava/lang/String;)V

    invoke-static {p0, v6, v9, v7, v10}, Lcom/prismraw/camera/Ui;->button(Landroid/content/Context;Ljava/lang/String;ZZLandroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v6

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "filter_"

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v6, v5}, Landroid/widget/Button;->setTag(Ljava/lang/Object;)V

    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v9

    invoke-direct {v5, v7, v9, v8}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    if-lez v3, :cond_1

    const/high16 v9, 0x41000000    # 8.0f

    invoke-direct {p0, v9}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v9

    iput v9, v5, Landroid/widget/LinearLayout$LayoutParams;->leftMargin:I

    :cond_1
    invoke-virtual {v0, v6, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    :cond_2
    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x14

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->renderPhotos()V

    .line 66
    return-void
.end method

.method private loadPhotos()V
    .locals 3

    .line 67
    iget v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->generation:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->generation:I

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->io:Ljava/util/concurrent/ExecutorService;

    new-instance v2, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda7;

    invoke-direct {v2, p0, v0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda7;-><init>(Lcom/prismraw/camera/WorkspaceActivity;I)V

    invoke-interface {v1, v2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    return-void
.end method

.method private login()V
    .locals 10

    .line 160
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0xc

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const-string v2, "\u4f60\u7684\u521b\u4f5c\uff0c\n\u4e00\u4e2a\u8d26\u53f7\u3002"

    const/16 v3, 0x20

    const v4, -0xe6dedb

    invoke-static {p0, v2, v3, v4}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v2, 0xe

    invoke-static {v0, v2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const-string v3, "\u767b\u5f55\u540e\u67e5\u770b\u4f1a\u5458\u3001\u7528\u91cf\u548c\u670d\u52a1\u4efb\u52a1\u3002\n\u672c\u673a\u62cd\u6444\u4e0d\u9700\u8981\u767b\u5f55\u3002"

    invoke-direct {p0, v0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->paragraph(Landroid/widget/LinearLayout;Ljava/lang/String;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v3, 0x1e

    invoke-static {v0, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->card(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const-string v3, "\u90ae\u7bb1\u767b\u5f55"

    const/16 v5, 0x11

    invoke-static {p0, v3, v5, v4}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 v3, 0x10

    invoke-static {v0, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    new-instance v5, Landroid/widget/EditText;

    invoke-direct {v5, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    const/4 v6, 0x1

    invoke-virtual {v5, v6}, Landroid/widget/EditText;->setSingleLine(Z)V

    const/high16 v7, 0x41700000    # 15.0f

    invoke-virtual {v5, v7}, Landroid/widget/EditText;->setTextSize(F)V

    invoke-virtual {v5, v4}, Landroid/widget/EditText;->setTextColor(I)V

    const v4, -0x968e91

    invoke-virtual {v5, v4}, Landroid/widget/EditText;->setHintTextColor(I)V

    const-string v4, "\u8f93\u5165\u90ae\u7bb1\u5730\u5740"

    invoke-virtual {v5, v4}, Landroid/widget/EditText;->setHint(Ljava/lang/CharSequence;)V

    const/16 v4, 0x21

    invoke-virtual {v5, v4}, Landroid/widget/EditText;->setInputType(I)V

    const/high16 v4, 0x41600000    # 14.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v7

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    const/4 v8, 0x0

    invoke-virtual {v5, v7, v8, v4, v8}, Landroid/widget/EditText;->setPadding(IIII)V

    const v4, -0xa0c12

    const v7, -0x201e26

    invoke-static {p0, v4, v7, v1}, Lcom/prismraw/camera/Ui;->border(Landroid/content/Context;III)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v1

    invoke-virtual {v5, v1}, Landroid/widget/EditText;->setBackground(Landroid/graphics/drawable/Drawable;)V

    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v4, 0x42500000    # 52.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v7

    const/4 v9, -0x1

    invoke-direct {v1, v9, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v5, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-static {v0, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda40;

    invoke-direct {v1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda40;-><init>()V

    const-string v5, "\u767b\u5f55\u670d\u52a1\u5c1a\u672a\u5f00\u653e"

    invoke-static {p0, v5, v6, v8, v1}, Lcom/prismraw/camera/Ui;->button(Landroid/content/Context;Ljava/lang/String;ZZLandroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v1

    invoke-virtual {v1, v8}, Landroid/widget/Button;->setEnabled(Z)V

    const v5, 0x3ee66666    # 0.45f

    invoke-virtual {v1, v5}, Landroid/widget/Button;->setAlpha(F)V

    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    invoke-direct {v5, v9, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-static {v0, v2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const-string v1, "\u8d26\u53f7\u670d\u52a1\u5f00\u653e\u540e\u53ef\u4f7f\u7528\u90ae\u7bb1\u9a8c\u8bc1\u767b\u5f55\u3002\u5f53\u524d\u4e0d\u4f1a\u53d1\u9001\u90ae\u4ef6\u6216\u4fdd\u5b58\u8f93\u5165\u7684\u90ae\u7bb1\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->paragraph(Landroid/widget/LinearLayout;Ljava/lang/String;)V

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-static {v0, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda41;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda41;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u5148\u53bb\u62cd\u6444"

    invoke-direct {p0, v0, v2, v8, v1}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x18

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v3, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v7, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda42;

    invoke-direct {v7, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda42;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v4, "shield"

    const-string v5, "\u67e5\u770b\u9690\u79c1\u8bf4\u660e"

    const-string v6, ""

    move-object v2, p0

    invoke-direct/range {v2 .. v7}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    .line 161
    return-void
.end method

.method private membership()V
    .locals 16

    .line 155
    move-object/from16 v6, p0

    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->card(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const/16 v1, 0x1a

    const v2, -0xe6dedb

    invoke-static {v6, v2, v1}, Lcom/prismraw/camera/Ui;->shape(Landroid/content/Context;II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const-string v1, "JCAM"

    const v3, -0x564501

    invoke-static {v6, v1, v3}, Lcom/prismraw/camera/Ui;->overline(Landroid/content/Context;Ljava/lang/String;I)Landroid/widget/TextView;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 v1, 0x16

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const-string v3, "\u4e13\u6ce8\u62cd\u6444\u3002\n\u62d3\u5c55\u521b\u4f5c\u3002"

    const/16 v4, 0x20

    const/4 v5, -0x1

    invoke-static {v6, v3, v4, v5}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 v3, 0x12

    invoke-static {v0, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const/16 v4, 0xe

    const v7, -0x595c62

    const-string v8, "\u4f1a\u5458\u5c06\u8fde\u63a5\u4f60\u7684\u8d26\u53f7\u4e0e\u4e13\u5c5e\u670d\u52a1\u3002\n\u5177\u4f53\u6743\u76ca\u53ca\u989d\u5ea6\u5c06\u5728\u670d\u52a1\u4e0a\u7ebf\u65f6\u516c\u5e03\u3002"

    invoke-direct {v6, v8, v4, v7}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v4

    const/high16 v7, 0x40c00000    # 6.0f

    invoke-direct {v6, v7}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v7

    int-to-float v7, v7

    const/high16 v8, 0x3f800000    # 1.0f

    invoke-virtual {v4, v7, v8}, Landroid/widget/TextView;->setLineSpacing(FF)V

    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const v1, -0xcabcb8

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->line(Landroid/widget/LinearLayout;I)V

    const/16 v1, 0x10

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const/16 v4, 0xd

    const v7, -0xc0b11

    const-string v9, "\u5f53\u524d\u72b6\u6001    \u672a\u767b\u5f55"

    invoke-direct {v6, v9, v4, v7}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v4

    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v4, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v4, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 156
    const-string v0, "\u9009\u62e9\u8ba2\u9605\u5468\u671f"

    invoke-direct {v6, v0}, Lcom/prismraw/camera/WorkspaceActivity;->section(Ljava/lang/String;)V

    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const-string v4, "month"

    const-string v7, "year"

    filled-new-array {v4, v7}, [Ljava/lang/String;

    move-result-object v9

    const/4 v10, 0x0

    move v11, v10

    :goto_0
    const/4 v12, 0x2

    if-ge v11, v12, :cond_2

    aget-object v12, v9, v11

    iget-object v13, v6, Lcom/prismraw/camera/WorkspaceActivity;->cycle:Ljava/lang/String;

    invoke-virtual {v13, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    invoke-virtual {v12, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    if-eqz v14, :cond_0

    const-string v14, "\u6708\u4ed8\u4f1a\u5458"

    goto :goto_1

    :cond_0
    const-string v14, "\u5e74\u4ed8\u4f1a\u5458"

    :goto_1
    new-instance v15, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda27;

    invoke-direct {v15, v6, v12}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda27;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Ljava/lang/String;)V

    invoke-static {v6, v14, v13, v10, v15}, Lcom/prismraw/camera/Ui;->button(Landroid/content/Context;Ljava/lang/String;ZZLandroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v13

    new-instance v14, Ljava/lang/StringBuilder;

    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    const-string v15, "cycle_"

    invoke-virtual {v14, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v14

    invoke-virtual {v14, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v14

    invoke-virtual {v14}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v13, v14}, Landroid/widget/Button;->setTag(Ljava/lang/Object;)V

    new-instance v14, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v15, 0x42600000    # 56.0f

    invoke-direct {v6, v15}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v15

    invoke-direct {v14, v10, v15, v8}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v12, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_1

    const/high16 v12, 0x41400000    # 12.0f

    invoke-direct {v6, v12}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v12

    iput v12, v14, Landroid/widget/LinearLayout$LayoutParams;->leftMargin:I

    :cond_1
    invoke-virtual {v0, v13, v14}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    add-int/lit8 v11, v11, 0x1

    goto :goto_0

    :cond_2
    iget-object v4, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v4, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->card(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const-string v1, "\u4ef7\u683c\u5f85\u516c\u5e03"

    const/16 v4, 0x19

    invoke-static {v6, v1, v4, v2}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/16 v1, 0xa

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v1, v6, Lcom/prismraw/camera/WorkspaceActivity;->cycle:Ljava/lang/String;

    invoke-virtual {v1, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    const-string v1, "\u5e74\u4ed8\u5468\u671f\u5df2\u9009\u3002\u6b63\u5f0f\u5f00\u653e\u540e\uff0c\u8fd9\u91cc\u5c06\u663e\u793a\u5e74\u8d39\u3001\u5305\u542b\u989d\u5ea6\u4e0e\u7eed\u8d39\u89c4\u5219\u3002"

    goto :goto_2

    :cond_3
    const-string v1, "\u6708\u4ed8\u5468\u671f\u5df2\u9009\u3002\u6b63\u5f0f\u5f00\u653e\u540e\uff0c\u8fd9\u91cc\u5c06\u663e\u793a\u6708\u8d39\u3001\u5305\u542b\u989d\u5ea6\u4e0e\u7eed\u8d39\u89c4\u5219\u3002"

    :goto_2
    invoke-direct {v6, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->paragraph(Landroid/widget/LinearLayout;Ljava/lang/String;)V

    invoke-static {v0, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda28;

    invoke-direct {v1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda28;-><init>()V

    const-string v2, "\u8ba2\u9605\u5c1a\u672a\u5f00\u653e"

    const/4 v3, 0x1

    invoke-static {v6, v2, v3, v10, v1}, Lcom/prismraw/camera/Ui;->button(Landroid/content/Context;Ljava/lang/String;ZZLandroid/view/View$OnClickListener;)Landroid/widget/Button;

    move-result-object v1

    invoke-virtual {v1, v10}, Landroid/widget/Button;->setEnabled(Z)V

    const v2, 0x3ee66666    # 0.45f

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setAlpha(F)V

    const-string v2, "subscribe_unavailable"

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setTag(Ljava/lang/Object;)V

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v3, 0x42500000    # 52.0f

    invoke-direct {v6, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    invoke-direct {v2, v5, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object v1, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 157
    const-string v0, "\u6743\u76ca\u5982\u4f55\u4f7f\u7528"

    invoke-direct {v6, v0}, Lcom/prismraw/camera/WorkspaceActivity;->section(Ljava/lang/String;)V

    iget-object v1, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v5, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda29;

    invoke-direct {v5, v6}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda29;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "spark"

    const-string v3, "\u6309\u670d\u52a1\u4f7f\u7528"

    const-string v4, "\u5177\u4f53\u670d\u52a1\u5f00\u653e\u540e\u53ef\u67e5\u770b\u6743\u76ca"

    move-object/from16 v0, p0

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v1, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v5, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda30;

    invoke-direct {v5, v6}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda30;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "file"

    const-string v3, "\u7528\u91cf\u900f\u660e"

    const-string v4, "\u67e5\u770b\u4f7f\u7528\u3001\u9884\u5360\u4e0e\u8fd4\u8fd8\u8bb0\u5f55"

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v1, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v5, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda31;

    invoke-direct {v5, v6}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda31;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "shield"

    const-string v3, "\u539f\u4ef6\u59cb\u7ec8\u5c5e\u4e8e\u4f60"

    const-string v4, "\u4f1a\u5458\u72b6\u6001\u4e0d\u5f71\u54cd\u672c\u673a\u539f\u4ef6"

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v0, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda32;

    invoke-direct {v1, v6}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda32;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u6062\u590d\u5df2\u6709\u8d2d\u4e70"

    invoke-direct {v6, v0, v2, v10, v1}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    iget-object v0, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0xc

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, v6, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const-string v1, "\u5f53\u524d\u9875\u9762\u7528\u4e8e\u4e86\u89e3\u4f1a\u5458\u7ed3\u6784\uff0c\u6ca1\u6709\u53d1\u8d77\u8d2d\u4e70\u3002\u8ba2\u9605\u4ef7\u683c\u3001\u989d\u5ea6\u4e0e\u7eed\u8d39\u6761\u6b3e\u4ee5\u6b63\u5f0f\u5f00\u653e\u65f6\u7684\u8bf4\u660e\u4e3a\u51c6\u3002"

    invoke-direct {v6, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->paragraph(Landroid/widget/LinearLayout;Ljava/lang/String;)V

    .line 158
    return-void
.end method

.method private openPhoto(Lcom/prismraw/camera/PhotoLibrary$Photo;)V
    .locals 3

    .line 118
    iget-boolean v0, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->raw:Z

    if-nez v0, :cond_0

    invoke-direct {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->viewResult(Lcom/prismraw/camera/PhotoLibrary$Photo;)V

    return-void

    :cond_0
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/prismraw/camera/EditorActivity;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v1, "source"

    iget-object v2, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;

    const-string v1, "name"

    iget-object p1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->name:Ljava/lang/String;

    invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->startActivity(Landroid/content/Intent;)V

    return-void
.end method

.method private orders()V
    .locals 6

    .line 163
    new-instance v5, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda48;

    invoke-direct {v5, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda48;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v1, "star"

    const-string v2, "\u8ba2\u9605\u670d\u52a1\u5c1a\u672a\u5f00\u653e"

    const-string v3, "\u6b63\u5f0f\u5f00\u653e\u5e76\u767b\u5f55\u540e\uff0c\u4f60\u7684\u8ba2\u5355\u3001\u6709\u6548\u671f\u548c\u7eed\u8d39\u72b6\u6001\u4f1a\u663e\u793a\u5728\u8fd9\u91cc\u3002"

    const-string v4, "\u67e5\u770b\u4f1a\u5458"

    move-object v0, p0

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/WorkspaceActivity;->records(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x10

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda49;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda49;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u6062\u590d\u8d2d\u4e70"

    const/4 v3, 0x0

    invoke-direct {p0, v0, v2, v3, v1}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    return-void
.end method

.method private pageTitle()Ljava/lang/String;
    .locals 2

    .line 36
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->hashCode()I

    move-result v1

    sparse-switch v1, :sswitch_data_0

    :cond_0
    goto/16 :goto_0

    :sswitch_0
    const-string v1, "settings"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/16 v0, 0x8

    goto/16 :goto_1

    :sswitch_1
    const-string v1, "services"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    goto/16 :goto_1

    :sswitch_2
    const-string v1, "library"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x0

    goto :goto_1

    :sswitch_3
    const-string v1, "usage"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x6

    goto :goto_1

    :sswitch_4
    const-string v1, "tasks"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x5

    goto :goto_1

    :sswitch_5
    const-string v1, "login"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x4

    goto :goto_1

    :sswitch_6
    const-string v1, "about"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/16 v0, 0xb

    goto :goto_1

    :sswitch_7
    const-string v1, "help"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/16 v0, 0xa

    goto :goto_1

    :sswitch_8
    const-string v1, "privacy"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/16 v0, 0x9

    goto :goto_1

    :sswitch_9
    const-string v1, "orders"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x7

    goto :goto_1

    :sswitch_a
    const-string v1, "account"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x2

    goto :goto_1

    :sswitch_b
    const-string v1, "membership"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x3

    goto :goto_1

    :goto_0
    const/4 v0, -0x1

    :goto_1
    packed-switch v0, :pswitch_data_0

    const-string v0, "JCAM"

    return-object v0

    :pswitch_0
    const-string v0, "\u5173\u4e8e JCAM"

    return-object v0

    :pswitch_1
    const-string v0, "\u4f7f\u7528\u6307\u5357"

    return-object v0

    :pswitch_2
    const-string v0, "\u9690\u79c1\u8bf4\u660e"

    return-object v0

    :pswitch_3
    const-string v0, "\u504f\u597d\u8bbe\u7f6e"

    return-object v0

    :pswitch_4
    const-string v0, "\u8ba2\u5355\u4e0e\u8ba2\u9605"

    return-object v0

    :pswitch_5
    const-string v0, "\u7528\u91cf\u8bb0\u5f55"

    return-object v0

    :pswitch_6
    const-string v0, "\u4efb\u52a1\u8bb0\u5f55"

    return-object v0

    :pswitch_7
    const-string v0, "\u767b\u5f55\u8d26\u53f7"

    return-object v0

    :pswitch_8
    const-string v0, "\u4f1a\u5458"

    return-object v0

    :pswitch_9
    const-string v0, "\u6211\u7684"

    return-object v0

    :pswitch_a
    const-string v0, "\u670d\u52a1"

    return-object v0

    :pswitch_b
    const-string v0, "\u7167\u7247"

    return-object v0

    :sswitch_data_0
    .sparse-switch
        -0x4fe2782a -> :sswitch_b
        -0x462c75d3 -> :sswitch_a
        -0x3c209d1b -> :sswitch_9
        -0x12bedc78 -> :sswitch_8
        0x30cf41 -> :sswitch_7
        0x585238d -> :sswitch_6
        0x625ef69 -> :sswitch_5
        0x6907b8e -> :sswitch_4
        0x6a67da1 -> :sswitch_3
        0x9e824bb -> :sswitch_2
        0x5235105e -> :sswitch_1
        0x5582bc23 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_b
        :pswitch_a
        :pswitch_9
        :pswitch_8
        :pswitch_7
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private paragraph(Landroid/widget/LinearLayout;Ljava/lang/String;)V
    .locals 3

    .line 46
    const/16 v0, 0xe

    const v1, -0x968e91

    invoke-direct {p0, p2, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p2

    const/high16 v0, 0x40c00000    # 6.0f

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v0

    int-to-float v0, v0

    const/high16 v1, 0x3f800000    # 1.0f

    invoke-virtual {p2, v0, v1}, Landroid/widget/TextView;->setLineSpacing(FF)V

    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x1

    const/4 v2, -0x2

    invoke-direct {v0, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p1, p2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    return-void
.end method

.method private photoCard(Lcom/prismraw/camera/PhotoLibrary$Photo;I)Landroid/view/View;
    .locals 13

    .line 83
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    .line 84
    const/16 v1, 0x12

    const/4 v2, -0x1

    invoke-static {p0, v2, v1}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setClipToOutline(Z)V

    .line 85
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "photo_"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setTag(Ljava/lang/Object;)V

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "\u6253\u5f00\u7167\u7247 "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->name:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 86
    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setFocusable(Z)V

    new-instance v3, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda22;

    invoke-direct {v3, p0, p1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda22;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Lcom/prismraw/camera/PhotoLibrary$Photo;)V

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 87
    new-instance v3, Landroid/widget/FrameLayout;

    invoke-direct {v3, p0}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    const v4, -0x16161d

    invoke-virtual {v3, v4}, Landroid/widget/FrameLayout;->setBackgroundColor(I)V

    .line 88
    new-instance v4, Lcom/prismraw/camera/GalleryThumbnails$Cover;

    iget-object v5, p0, Lcom/prismraw/camera/WorkspaceActivity;->thumbnails:Lcom/prismraw/camera/GalleryThumbnails;

    invoke-static {v5}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    invoke-direct {v4, v5, p0, p1}, Lcom/prismraw/camera/GalleryThumbnails$Cover;-><init>(Lcom/prismraw/camera/GalleryThumbnails;Landroid/content/Context;Lcom/prismraw/camera/PhotoLibrary$Photo;)V

    .line 89
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "preview_"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Lcom/prismraw/camera/GalleryThumbnails$Cover;->setTag(Ljava/lang/Object;)V

    .line 90
    new-instance v5, Landroid/widget/FrameLayout$LayoutParams;

    invoke-direct {v5, v2, v2}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v3, v4, v5}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 91
    new-instance v4, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v5, -0x2

    const v6, 0x800033

    invoke-direct {v4, v5, v5, v6}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    .line 92
    const/high16 v5, 0x41400000    # 12.0f

    invoke-direct {p0, v5}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v6

    invoke-direct {p0, v5}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v7

    const/4 v8, 0x0

    invoke-virtual {v4, v6, v7, v8, v8}, Landroid/widget/FrameLayout$LayoutParams;->setMargins(IIII)V

    iget-boolean v6, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->color:Z

    if-eqz v6, :cond_0

    const-string v6, "ToLeica \u00b7 DNG"

    goto :goto_0

    :cond_0
    iget-boolean v6, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->raw:Z

    if-eqz v6, :cond_1

    const-string v6, "DNG"

    goto :goto_0

    :cond_1
    iget-object v6, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->name:Ljava/lang/String;

    const-string v7, "_HDR.jpg"

    invoke-virtual {v6, v7}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_2

    const-string v6, "HDR \u00b7 JPEG"

    goto :goto_0

    :cond_2
    const-string v6, "JPEG"

    .line 93
    :goto_0
    const/16 v7, 0xb

    invoke-direct {p0, v6, v7, v2}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v6

    const/high16 v9, 0x40e00000    # 7.0f

    invoke-direct {p0, v9}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v10

    const/high16 v11, 0x40400000    # 3.0f

    invoke-direct {p0, v11}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v12

    invoke-direct {p0, v9}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v9

    invoke-direct {p0, v11}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v11

    invoke-virtual {v6, v10, v12, v9, v11}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 94
    const v9, -0x4fdddcde

    const/16 v10, 0x8

    invoke-static {p0, v9, v10}, Lcom/prismraw/camera/Ui;->shape(Landroid/content/Context;II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v9

    invoke-virtual {v6, v9}, Landroid/widget/TextView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    invoke-virtual {v3, v6, v4}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 95
    iget-object v4, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    invoke-static {p0, v4}, Lcom/prismraw/camera/PhotoLibrary;->favorite(Landroid/content/Context;Landroid/net/Uri;)Z

    move-result v4

    .line 96
    if-eqz v4, :cond_3

    const-string v6, "\u53d6\u6d88\u6536\u85cf"

    goto :goto_1

    :cond_3
    const-string v6, "\u6536\u85cf"

    :goto_1
    new-instance v9, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda23;

    invoke-direct {v9, p0, p1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda23;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Lcom/prismraw/camera/PhotoLibrary$Photo;)V

    const-string v11, "star"

    invoke-static {p0, v11, v6, v4, v9}, Lcom/prismraw/camera/Ui;->iconButton(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;ZLandroid/view/View$OnClickListener;)Landroid/view/View;

    move-result-object v6

    .line 99
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v11, "favorite_"

    invoke-virtual {v9, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v6, p2}, Landroid/view/View;->setTag(Ljava/lang/Object;)V

    invoke-virtual {v6, v4}, Landroid/view/View;->setSelected(Z)V

    .line 100
    new-instance p2, Landroid/widget/FrameLayout$LayoutParams;

    const/high16 v4, 0x42400000    # 48.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v9

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    const v11, 0x800035

    invoke-direct {p2, v9, v4, v11}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    invoke-virtual {v3, v6, p2}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 101
    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v4, 0x43000000    # 128.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    invoke-direct {p2, v2, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v3, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 102
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object p2

    invoke-direct {p0, v5}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    const/high16 v4, 0x41200000    # 10.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v6

    invoke-direct {p0, v5}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v5

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    invoke-virtual {p2, v3, v6, v5, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 103
    new-instance v3, Ljava/text/SimpleDateFormat;

    const-string v4, "MM.dd  HH:mm"

    sget-object v5, Ljava/util/Locale;->CHINA:Ljava/util/Locale;

    invoke-direct {v3, v4, v5}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v4, Ljava/util/Date;

    iget-wide v5, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->date:J

    invoke-direct {v4, v5, v6}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v3, v4}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v3

    const/16 v4, 0xe

    const v5, -0xe6dedb

    invoke-static {p0, v3, v4, v5}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {p2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 104
    iget-object v3, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->name:Ljava/lang/String;

    const/16 v4, 0xa

    const v5, -0x968e91

    invoke-direct {p0, v3, v4, v5}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {v3, v1}, Landroid/widget/TextView;->setSingleLine(Z)V

    sget-object v4, Landroid/text/TextUtils$TruncateAt;->MIDDLE:Landroid/text/TextUtils$TruncateAt;

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setEllipsize(Landroid/text/TextUtils$TruncateAt;)V

    .line 105
    const/4 v4, 0x4

    invoke-static {p2, v4}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    invoke-virtual {p2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const/4 v3, 0x5

    invoke-static {p2, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 106
    iget-boolean v3, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->raw:Z

    const-wide/high16 v11, 0x4130000000000000L    # 1048576.0

    if-nez v3, :cond_4

    .line 107
    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    iget-wide v2, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->bytes:J

    long-to-double v2, v2

    div-double/2addr v2, v11

    invoke-static {v2, v3}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p1

    filled-new-array {p1}, [Ljava/lang/Object;

    move-result-object p1

    const-string v2, "%.1f MB \u00b7 \u6210\u7247"

    invoke-static {v1, v2, p1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1, v7, v5}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    invoke-virtual {p2, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 108
    invoke-virtual {v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    return-object v0

    .line 110
    :cond_4
    iget-object v3, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->recipe:Lcom/prismraw/camera/EditRecipe;

    .line 111
    if-eqz v3, :cond_5

    iget v4, v3, Lcom/prismraw/camera/EditRecipe;->mode:I

    const/4 v6, 0x2

    if-ne v4, v6, :cond_5

    goto :goto_2

    :cond_5
    move v1, v8

    .line 112
    :goto_2
    if-nez v3, :cond_6

    const-string v1, "\u914d\u65b9\u4e0d\u517c\u5bb9"

    goto :goto_3

    :cond_6
    if-eqz v1, :cond_7

    const-string v1, "\u7eaf\u7eff\u9ed1\u767d"

    goto :goto_3

    :cond_7
    sget-object v1, Lcom/prismraw/camera/RawDecoder;->LABELS:[Ljava/lang/String;

    iget v3, v3, Lcom/prismraw/camera/EditRecipe;->decoder:I

    aget-object v1, v1, v3

    .line 113
    :goto_3
    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    iget-wide v8, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->bytes:J

    long-to-double v8, v8

    div-double/2addr v8, v11

    invoke-static {v8, v9}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v4

    filled-new-array {v4, v1}, [Ljava/lang/Object;

    move-result-object v1

    const-string v4, "%.1f MB \u00b7 %s"

    invoke-static {v3, v4, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    invoke-direct {p0, v1, v7, v5}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    .line 114
    invoke-virtual {p2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-static {p2, v10}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 115
    const/16 v1, 0xd

    const v3, -0xdf99a6

    const-string v4, "ToLeica \u663e\u5f71  \u203a"

    invoke-direct {p0, v4, v1, v3}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    const/16 v3, 0x10

    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setGravity(I)V

    new-instance v3, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda24;

    invoke-direct {v3, p0, p1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda24;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Lcom/prismraw/camera/PhotoLibrary$Photo;)V

    invoke-virtual {v1, v3}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    new-instance p1, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v3, 0x42300000    # 44.0f

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    invoke-direct {p1, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p2, v1, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 116
    invoke-virtual {v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    return-object v0
.end method

.method private pickRaw()V
    .locals 2

    .line 51
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.OPEN_DOCUMENT"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "android.intent.category.OPENABLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    const-string v1, "*/*"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 52
    const/16 v1, 0x200

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->startActivityForResult(Landroid/content/Intent;I)V

    .line 53
    return-void
.end method

.method private preference(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V
    .locals 4

    .line 164
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->card(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    new-instance v1, Landroid/widget/Switch;

    invoke-direct {v1, p0}, Landroid/widget/Switch;-><init>(Landroid/content/Context;)V

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "preference_"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/Switch;->setTag(Ljava/lang/Object;)V

    invoke-virtual {v1, p2}, Landroid/widget/Switch;->setText(Ljava/lang/CharSequence;)V

    invoke-static {v1}, Lcom/prismraw/camera/Ui;->tint(Landroid/widget/Switch;)V

    const/high16 p2, 0x41700000    # 15.0f

    invoke-virtual {v1, p2}, Landroid/widget/Switch;->setTextSize(F)V

    const/high16 p2, 0x42400000    # 48.0f

    invoke-direct {p0, p2}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v2

    invoke-virtual {v1, v2}, Landroid/widget/Switch;->setMinimumHeight(I)V


    const-string v2, "preferences"

    const/4 v3, 0x0

    invoke-virtual {p0, v2, v3}, Lcom/prismraw/camera/WorkspaceActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v2

    invoke-interface {v2, p1, p4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result p4

    invoke-virtual {v1, p4}, Landroid/widget/Switch;->setChecked(Z)V

    new-instance p4, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda21;

    invoke-direct {p4, p0, p1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda21;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Ljava/lang/String;)V

    invoke-virtual {v1, p4}, Landroid/widget/Switch;->setOnCheckedChangeListener(Landroid/widget/CompoundButton$OnCheckedChangeListener;)V

    new-instance p1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 p4, -0x1

    invoke-direct {p0, p2}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result p2

    invoke-direct {p1, p4, p2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const/4 p1, 0x6

    invoke-static {v0, p1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    invoke-direct {p0, v0, p3}, Lcom/prismraw/camera/WorkspaceActivity;->paragraph(Landroid/widget/LinearLayout;Ljava/lang/String;)V

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {p1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 p2, 0xa

    invoke-static {p1, p2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    return-void
.end method

.method private privacy()V
    .locals 2

    .line 168
    const-string v0, "\u539f\u7247\u548c\u6210\u7247"

    const-string v1, "\u539f\u59cb DNG \u548c\u6210\u7247\u4fdd\u5b58\u5728\u624b\u673a\u3002\u5bfc\u5165\u65f6\u7531\u4f60\u5728\u7cfb\u7edf\u6587\u4ef6\u9009\u62e9\u5668\u91cc\u9009\u62e9\u7167\u7247\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "ToLeica \u672c\u673a\u663e\u5f71"

    const-string v1, "\u751f\u52a8\u3001\u66f2\u7ebf\u3001\u9897\u7c92\u53ca\u5168\u5c3a\u5bf8\u5bfc\u51fa\u90fd\u5728\u624b\u673a\u4e0a\u5b8c\u6210\u3002\u539f\u7247\u4e0e\u663e\u5f71\u7279\u5f81\u7559\u5728\u672c\u673a\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "\u542f\u52a8\u66f4\u65b0"

    const-string v1, "\u4e0d\u4e3b\u52a8\u8054\u7f51\u68c0\u6d4b\u66f4\u65b0\u3002\u9879\u76ee\u4ed3\u5e93\u94fe\u63a5\u4f1a\u5728\u4f60\u70b9\u9009\u540e\u6253\u5f00\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->article(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method private records(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V
    .locals 2

    .line 162
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x1c

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-direct {p0, v0, p1, p2, p3}, Lcom/prismraw/camera/WorkspaceActivity;->empty(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object p1

    const/4 p2, 0x1

    invoke-direct {p0, p1, p4, p2, p5}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    return-void
.end method

.method private render()V
    .locals 15

    .line 37
    iget v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->generation:I

    const/4 v1, 0x1

    add-int/2addr v0, v1

    iput v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->generation:I

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->night(Landroid/content/Context;)Z
    move-result v0

    invoke-static {p0, v0}, Lcom/prismraw/camera/Ui;->window(Landroid/app/Activity;Z)V

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v2

    iput-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->root:Landroid/widget/LinearLayout;

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->root:Landroid/widget/LinearLayout;

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->palette(Landroid/content/Context;)Lcom/prismraw/camera/ThemePalette;
    move-result-object v3
    iget v3, v3, Lcom/prismraw/camera/ThemePalette;->background:I

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setBackgroundColor(I)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->root:Landroid/widget/LinearLayout;

    const/4 v4, 0x0
    invoke-static {p0, v2, v4}, Lcom/prismraw/camera/Ui;->insets(Landroid/app/Activity;Landroid/view/View;I)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->root:Landroid/widget/LinearLayout;

    invoke-static {p0, v2, v0}, Lcom/prismraw/camera/SupportPanel;->content(Landroid/app/Activity;Landroid/view/View;Z)V
    const/4 v0, 0x0

    .line 38
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v2

    const/high16 v3, 0x41c00000    # 24.0f

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    const/high16 v5, 0x41200000    # 10.0f

    invoke-direct {p0, v5}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v5

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v6

    const/high16 v7, 0x41600000    # 14.0f

    invoke-direct {p0, v7}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v8

    invoke-virtual {v2, v4, v5, v6, v8}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 39
    iget-object v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->isTab(Ljava/lang/String;)Z

    move-result v4

    const-string v5, "settings"

    const/4 v6, 0x7

    const-string v8, "services"

    const v9, -0xe6dedb

    const/high16 v10, 0x3f800000    # 1.0f

    const/high16 v11, 0x42400000    # 48.0f

    const-string v12, "library"

    if-nez v4, :cond_0

    new-instance v4, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda17;

    invoke-direct {v4, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda17;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v13, "back"

    const-string v14, "\u8fd4\u56de"

    invoke-static {p0, v13, v14, v0, v4}, Lcom/prismraw/camera/Ui;->iconButton(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;ZLandroid/view/View$OnClickListener;)Landroid/view/View;

    move-result-object v4

    const-string v13, "page_back"

    invoke-virtual {v4, v13}, Landroid/view/View;->setTag(Ljava/lang/Object;)V

    new-instance v13, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {p0, v11}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v14

    invoke-direct {p0, v11}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v11

    invoke-direct {v13, v14, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v4, v13}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->pageTitle()Ljava/lang/String;

    move-result-object v4

    const/16 v11, 0x14

    invoke-static {p0, v4, v11, v9}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v4

    invoke-direct {p0, v7}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v7

    invoke-virtual {v4, v7, v0, v0, v0}, Landroid/widget/TextView;->setPadding(IIII)V

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v9, 0x42500000    # 52.0f

    invoke-direct {p0, v9}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v9

    invoke-direct {v7, v0, v9, v10}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v2, v4, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    goto/16 :goto_3

    .line 40
    :cond_0
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v4

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v13, "JCAM / "

    invoke-virtual {v7, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    iget-object v13, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {v13, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-eqz v13, :cond_1

    const-string v13, "ARCHIVE"

    goto :goto_0

    :cond_1
    iget-object v13, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {v13, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-eqz v13, :cond_2

    const-string v13, "STUDIO"

    goto :goto_0

    :cond_2
    const-string v13, "PERSONAL"

    :goto_0
    invoke-virtual {v7, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    const v13, -0x968e91

    invoke-static {p0, v7, v13}, Lcom/prismraw/camera/Ui;->overline(Landroid/content/Context;Ljava/lang/String;I)Landroid/widget/TextView;

    move-result-object v7

    invoke-virtual {v4, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-static {v4, v6}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->pageTitle()Ljava/lang/String;

    move-result-object v7

    const/16 v13, 0x22

    invoke-static {p0, v7, v13, v9}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v7

    invoke-virtual {v4, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v9, -0x2

    invoke-direct {v7, v0, v9, v10}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v2, v4, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {v4, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_3

    const-string v4, "sort"

    goto :goto_1

    :cond_3
    move-object v4, v5

    :goto_1
    iget-object v7, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {v7, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_4

    const-string v7, "\u5207\u6362\u7167\u7247\u6392\u5e8f"

    goto :goto_2

    :cond_4
    const-string v7, "\u504f\u597d\u8bbe\u7f6e"

    :goto_2
    new-instance v9, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda18;

    invoke-direct {v9, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda18;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    invoke-static {p0, v4, v7, v0, v9}, Lcom/prismraw/camera/Ui;->iconButton(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;ZLandroid/view/View$OnClickListener;)Landroid/view/View;

    move-result-object v4

    const-string v7, "page_action"

    invoke-virtual {v4, v7}, Landroid/view/View;->setTag(Ljava/lang/Object;)V

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {p0, v11}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v9

    invoke-direct {p0, v11}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v11

    invoke-direct {v7, v9, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v4, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 41
    :goto_3
    iget-object v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->root:Landroid/widget/LinearLayout;

    invoke-virtual {v4, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/ScrollView;

    invoke-direct {v2, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->contentScroll:Landroid/widget/ScrollView;

    invoke-virtual {v2, v0}, Landroid/widget/ScrollView;->setFillViewport(Z)V

    invoke-virtual {v2, v0}, Landroid/widget/ScrollView;->setClipToPadding(Z)V

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v4

    iput-object v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    iget-object v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v7

    const/high16 v9, 0x40800000    # 4.0f

    invoke-direct {p0, v9}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v9

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v11

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    invoke-virtual {v4, v7, v9, v11, v3}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    iget-object v3, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v3}, Landroid/widget/ScrollView;->addView(Landroid/view/View;)V

    iget-object v3, p0, Lcom/prismraw/camera/WorkspaceActivity;->root:Landroid/widget/LinearLayout;

    new-instance v4, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v7, -0x1

    invoke-direct {v4, v7, v0, v10}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v3, v2, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 42
    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->hashCode()I

    move-result v3

    sparse-switch v3, :sswitch_data_0

    :cond_5
    goto/16 :goto_4

    :sswitch_0
    invoke-virtual {v2, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/16 v1, 0x8

    goto/16 :goto_5

    :sswitch_1
    invoke-virtual {v2, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_5

    goto/16 :goto_5

    :sswitch_2
    invoke-virtual {v2, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    move v1, v0

    goto/16 :goto_5

    :sswitch_3
    const-string v1, "usage"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/4 v1, 0x6

    goto :goto_5

    :sswitch_4
    const-string v1, "tasks"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/4 v1, 0x5

    goto :goto_5

    :sswitch_5
    const-string v1, "login"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/4 v1, 0x4

    goto :goto_5

    :sswitch_6
    const-string v1, "about"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/16 v1, 0xb

    goto :goto_5

    :sswitch_7
    const-string v1, "help"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/16 v1, 0xa

    goto :goto_5

    :sswitch_8
    const-string v1, "privacy"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/16 v1, 0x9

    goto :goto_5

    :sswitch_9
    const-string v1, "orders"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    move v1, v6

    goto :goto_5

    :sswitch_a
    const-string v1, "account"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/4 v1, 0x2

    goto :goto_5

    :sswitch_b
    const-string v1, "membership"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const/4 v1, 0x3

    goto :goto_5

    :goto_4
    move v1, v7

    :goto_5
    packed-switch v1, :pswitch_data_0

    goto :goto_6

    :pswitch_0
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->about()V

    goto :goto_7

    :pswitch_1
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->help()V

    goto :goto_7

    :pswitch_2
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->privacy()V

    goto :goto_7

    :pswitch_3
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->settings()V

    goto :goto_7

    :pswitch_4
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->orders()V

    goto :goto_7

    :pswitch_5
    new-instance v7, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda20;

    invoke-direct {v7, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda20;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v3, "file"

    const-string v4, "\u7528\u91cf\u8bb0\u5f55\u5c1a\u672a\u5f00\u653e"

    const-string v5, "\u767b\u5f55\u4e0e\u670d\u52a1\u5f00\u653e\u540e\uff0c\u53ef\u5728\u8fd9\u91cc\u67e5\u770b\u6bcf\u6b21\u6d88\u8017\u3001\u8fd4\u8fd8\u4e0e\u5269\u4f59\u989d\u5ea6\u3002"

    const-string v6, "\u4e86\u89e3\u4f1a\u5458"

    move-object v2, p0

    invoke-direct/range {v2 .. v7}, Lcom/prismraw/camera/WorkspaceActivity;->records(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    goto :goto_7

    :pswitch_6
    new-instance v13, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda19;

    invoke-direct {v13, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda19;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v9, "clock"

    const-string v10, "\u8fd8\u6ca1\u6709\u670d\u52a1\u4efb\u52a1"

    const-string v11, "\u670d\u52a1\u5f00\u653e\u540e\uff0c\u4f60\u63d0\u4ea4\u7684\u4efb\u52a1\u548c\u5904\u7406\u8fdb\u5ea6\u4f1a\u663e\u793a\u5728\u8fd9\u91cc\u3002"

    const-string v12, "\u8fd4\u56de\u670d\u52a1"

    move-object v8, p0

    invoke-direct/range {v8 .. v13}, Lcom/prismraw/camera/WorkspaceActivity;->records(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    goto :goto_7

    :pswitch_7
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->login()V

    goto :goto_7

    :pswitch_8
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->membership()V

    goto :goto_7

    :pswitch_9
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->account()V

    goto :goto_7

    :goto_6
    :pswitch_a
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->services()V

    goto :goto_7

    :pswitch_b
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->library()V

    .line 43
    :goto_7
    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->isTab(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_6

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->root:Landroid/widget/LinearLayout;

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->tab:Ljava/lang/String;

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->night(Landroid/content/Context;)Z
    move-result v0
    invoke-static {p0, v2, v0}, Lcom/prismraw/camera/Ui;->nav(Landroid/app/Activity;Ljava/lang/String;Z)Landroid/widget/LinearLayout;

    move-result-object v0

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 44
    :cond_6
    return-void

    nop

    :sswitch_data_0
    .sparse-switch
        -0x4fe2782a -> :sswitch_b
        -0x462c75d3 -> :sswitch_a
        -0x3c209d1b -> :sswitch_9
        -0x12bedc78 -> :sswitch_8
        0x30cf41 -> :sswitch_7
        0x585238d -> :sswitch_6
        0x625ef69 -> :sswitch_5
        0x6907b8e -> :sswitch_4
        0x6a67da1 -> :sswitch_3
        0x9e824bb -> :sswitch_2
        0x5235105e -> :sswitch_1
        0x5582bc23 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_b
        :pswitch_a
        :pswitch_9
        :pswitch_8
        :pswitch_7
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private renderPhotos()V
    .locals 9

    .line 68
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    if-eqz v0, :cond_11

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    const-string v1, "library"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_9

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->removeAllViews()V

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->photos:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_0
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_4

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/prismraw/camera/PhotoLibrary$Photo;

    iget-object v4, v3, Lcom/prismraw/camera/PhotoLibrary$Photo;->name:Ljava/lang/String;

    sget-object v5, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v4, v5}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v4

    iget-object v5, p0, Lcom/prismraw/camera/WorkspaceActivity;->query:Ljava/lang/String;

    sget-object v6, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v5, v6}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v4

    if-nez v4, :cond_1

    :goto_1
    goto :goto_0

    :cond_1
    iget-object v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->filter:Ljava/lang/String;

    const-string v5, "edited"

    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_2

    iget-boolean v4, v3, Lcom/prismraw/camera/PhotoLibrary$Photo;->edited:Z

    if-nez v4, :cond_2

    goto :goto_1

    :cond_2
    iget-object v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->filter:Ljava/lang/String;

    const-string v5, "favorites"

    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_3

    iget-object v4, v3, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    invoke-static {p0, v4}, Lcom/prismraw/camera/PhotoLibrary;->favorite(Landroid/content/Context;Landroid/net/Uri;)Z

    move-result v4

    if-nez v4, :cond_3

    goto :goto_1

    :cond_3
    invoke-interface {v0, v3}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_0

    :cond_4
    iget-boolean v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->oldest:Z

    if-eqz v2, :cond_5

    invoke-static {v0}, Ljava/util/Collections;->reverse(Ljava/util/List;)V

    :cond_5
    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoCount:Landroid/widget/TextView;

    const-string v3, "\u6b63\u5728\u8bfb\u53d6\u7167\u7247"

    if-eqz v2, :cond_7

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoCount:Landroid/widget/TextView;

    iget-boolean v4, p0, Lcom/prismraw/camera/WorkspaceActivity;->loaded:Z

    if-eqz v4, :cond_6

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, " \u5f20\u7167\u7247 \u00b7 \u672c\u673a"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    goto :goto_2

    :cond_6
    move-object v4, v3

    :goto_2
    invoke-virtual {v2, v4}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 69
    :cond_7
    iget-boolean v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->loaded:Z

    if-nez v2, :cond_8

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    const-string v2, "\u7167\u7247\u4ec5\u4ece\u672c\u673a\u8bfb\u53d6\u3002"

    invoke-direct {p0, v0, v1, v3, v2}, Lcom/prismraw/camera/WorkspaceActivity;->empty(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    return-void

    :cond_8
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v2

    const/4 v3, 0x1

    const/4 v4, 0x0

    if-eqz v2, :cond_c

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->photos:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_9

    const-string v2, "\u7b2c\u4e00\u5f20\uff0c\u4ece\u8fd9\u91cc\u5f00\u59cb"

    goto :goto_3

    :cond_9
    const-string v2, "\u6ca1\u6709\u7b26\u5408\u6761\u4ef6\u7684\u7167\u7247"

    :goto_3
    iget-object v5, p0, Lcom/prismraw/camera/WorkspaceActivity;->photos:Ljava/util/List;

    invoke-interface {v5}, Ljava/util/List;->isEmpty()Z

    move-result v5

    if-eqz v5, :cond_a

    const-string v5, "\u6309\u4e0b\u5feb\u95e8\uff0c\u4fdd\u7559\u5b8c\u6574 RAW \u539f\u4ef6\u3002\n\u62cd\u6444\u7684\u7167\u7247\u4f1a\u51fa\u73b0\u5728\u8fd9\u91cc\u3002"

    goto :goto_4

    :cond_a
    const-string v5, "\u8bd5\u8bd5\u5176\u4ed6\u5206\u7c7b\u6216\u641c\u7d22\u8bcd\u3002"

    :goto_4
    invoke-direct {p0, v0, v1, v2, v5}, Lcom/prismraw/camera/WorkspaceActivity;->empty(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->photos:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_b

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda43;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda43;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u53bb\u62cd\u6444"

    invoke-direct {p0, v0, v2, v3, v1}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    goto :goto_5

    :cond_b
    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda44;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda44;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u663e\u793a\u5168\u90e8"

    invoke-direct {p0, v0, v2, v4, v1}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    :goto_5
    return-void

    .line 70
    :cond_c
    move v1, v4

    :goto_6
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v2

    if-ge v1, v2, :cond_10

    .line 71
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v2

    const/16 v5, 0x30

    invoke-virtual {v2, v5}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 72
    move v5, v4

    :goto_7
    const/4 v6, 0x2

    if-ge v5, v6, :cond_f

    .line 73
    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v7, -0x2

    const/high16 v8, 0x3f800000    # 1.0f

    invoke-direct {v6, v4, v7, v8}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    .line 74
    if-ne v5, v3, :cond_d

    const/high16 v7, 0x41400000    # 12.0f

    invoke-direct {p0, v7}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v7

    iput v7, v6, Landroid/widget/LinearLayout$LayoutParams;->leftMargin:I

    .line 75
    :cond_d
    add-int v7, v1, v5

    .line 76
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v8

    if-ge v7, v8, :cond_e

    invoke-interface {v0, v7}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Lcom/prismraw/camera/PhotoLibrary$Photo;

    invoke-direct {p0, v8, v7}, Lcom/prismraw/camera/WorkspaceActivity;->photoCard(Lcom/prismraw/camera/PhotoLibrary$Photo;I)Landroid/view/View;

    move-result-object v7

    goto :goto_8

    :cond_e
    new-instance v7, Landroid/view/View;

    invoke-direct {v7, p0}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    :goto_8
    invoke-virtual {v2, v7, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 72
    add-int/lit8 v5, v5, 0x1

    goto :goto_7

    .line 78
    :cond_f
    iget-object v5, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    invoke-virtual {v5, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    const/16 v5, 0xc

    invoke-static {v2, v5}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 70
    add-int/lit8 v1, v1, 0x2

    goto :goto_6

    .line 80
    :cond_10
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    const/16 v1, 0xb

    const v2, -0x968e91

    const-string v3, "\u663e\u793a\u6700\u8fd1 200 \u5f20\u539f\u7247\u4e0e\u6210\u7247\u3002"

    invoke-direct {p0, v3, v1, v2}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 81
    return-void

    .line 68
    :cond_11
    :goto_9
    return-void
.end method

.method private row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V
    .locals 6

    .line 48
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const/high16 v1, 0x41800000    # 16.0f

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v2

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    const/high16 v4, 0x41400000    # 12.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v1

    invoke-virtual {v0, v2, v3, v4, v1}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    const/high16 v1, 0x42900000    # 72.0f

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setMinimumHeight(I)V

    const/16 v1, 0x12

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->palette(Landroid/content/Context;)Lcom/prismraw/camera/ThemePalette;
    move-result-object v2
    iget v2, v2, Lcom/prismraw/camera/ThemePalette;->card:I

    invoke-static {p0, v2, v1}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setFocusable(Z)V

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {p4}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_0

    const-string v3, ""

    goto :goto_0

    :cond_0
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "\uff0c"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    :goto_0
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setContentDescription(Ljava/lang/CharSequence;)V

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "row_"

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setTag(Ljava/lang/Object;)V

    new-instance v1, Lcom/prismraw/camera/Ui$Glyph;

    const v3, -0xe6dedb

    invoke-direct {v1, p0, p2, v3}, Lcom/prismraw/camera/Ui$Glyph;-><init>(Landroid/content/Context;Ljava/lang/String;I)V

    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v4, 0x41b00000    # 22.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v5

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    invoke-direct {p2, v5, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-static {p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object p2

    const/high16 v1, 0x41600000    # 14.0f

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v1

    const/high16 v4, 0x41000000    # 8.0f

    invoke-direct {p0, v4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    const/4 v5, 0x0

    invoke-virtual {p2, v1, v5, v4, v5}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    const/16 v1, 0xf

    invoke-static {p0, p3, v1, v3}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p3

    invoke-virtual {p2, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-virtual {p4}, Ljava/lang/String;->isEmpty()Z

    move-result p3

    const v1, -0x968e91

    if-nez p3, :cond_1

    const/4 p3, 0x5

    invoke-static {p2, p3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const/16 p3, 0xc

    invoke-direct {p0, p4, p3, v1}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p3

    invoke-virtual {p2, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    :cond_1
    new-instance p3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 p4, 0x3f800000    # 1.0f

    const/4 v3, -0x2

    invoke-direct {p3, v5, v3, p4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, p2, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance p2, Lcom/prismraw/camera/Ui$Glyph;

    const-string p3, "chevron"

    invoke-direct {p2, p0, p3, v1}, Lcom/prismraw/camera/Ui$Glyph;-><init>(Landroid/content/Context;Ljava/lang/String;I)V

    new-instance p3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 p4, 0x41900000    # 18.0f

    invoke-direct {p0, p4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v1

    invoke-direct {p0, p4}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result p4

    invoke-direct {p3, v1, p4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, p2, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance p2, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda51;

    invoke-direct {p2, p5}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda51;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v0, p2}, Landroid/widget/LinearLayout;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    # v2 previously held the card color. Width is always MATCH_PARENT.
    const/4 v2, -0x1
    invoke-direct {p2, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p1, v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const/16 p2, 0x8

    invoke-static {p1, p2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    return-void
.end method

.method private section(Ljava/lang/String;)V
    .locals 3

    .line 45
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x18

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0x12

    const v2, -0xe6dedb

    invoke-static {p0, p1, v1, v2}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v0, 0xc

    invoke-static {p1, v0}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    return-void
.end method

.method private services()V
    .locals 10

    .line 144
    invoke-static {p0}, Lcom/prismraw/camera/JtlWorker;->prepare(Landroid/content/Context;)V

    .line 145
    const-string v0, "ToLeica"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->section(Ljava/lang/String;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const-string v1, "\u9009\u62e9 DNG\u3001JPEG \u6216 WebP\uff0c\u4f7f\u7528\u5f95\u5361\u751f\u52a8\uff0c\u8c03\u8282\u66f2\u7ebf\uff0c\u5bfc\u51fa TIFF\u3001JPEG \u6216 10 \u4f4d Linear DNG\u3002"

    invoke-direct {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->paragraph(Landroid/widget/LinearLayout;Ljava/lang/String;)V

    .line 146
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    const/16 v1, 0xc

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda34;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda34;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v2, "\u9009\u62e9 DNG"

    const/4 v3, 0x1

    invoke-direct {p0, v0, v2, v3, v1}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    .line 147
    iget-object v5, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v9, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda39;

    invoke-direct {v9, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda39;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v6, "file"

    const-string v7, "\u6570\u636e\u548c\u9690\u79c1"

    const-string v8, ""

    move-object v4, p0

    invoke-direct/range {v4 .. v9}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    .line 148
    return-void
.end method

.method private settings()V
    .locals 13

    .line 166
    const-string v0, "grid"

    const-string v1, "\u4e09\u5206\u6784\u56fe\u7ebf"

    const-string v2, "\u663e\u793a\u5728\u53d6\u666f\u533a\u57df\uff0c\u4e5f\u53ef\u8f7b\u70b9\u753b\u9762\u5207\u6362\u3002"

    const/4 v3, 0x1

    invoke-direct {p0, v0, v1, v2, v3}, Lcom/prismraw/camera/WorkspaceActivity;->preference(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    const-string v0, "safeModeLensEnumeration"

    const-string v1, "\u76f8\u673a\u5b89\u5168\u6a21\u5f0f"

    const-string v2, "\u6309 7.3 \u7684\u65b9\u5f0f\u679a\u4e3e\u955c\u5934\uff0c\u8fd4\u56de\u62cd\u6444\u9875\u540e\u751f\u6548\u3002"

    const/4 v3, 0x0

    invoke-direct {p0, v0, v1, v2, v3}, Lcom/prismraw/camera/WorkspaceActivity;->preference(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    const/4 v3, 0x1

    const-string v0, "\u5feb\u95e8\u89e6\u611f"

    const-string v1, "\u6309\u4e0b\u5feb\u95e8\u65f6\u63d0\u4f9b\u8f7b\u5fae\u89e6\u611f\u53cd\u9988\u3002"

    const-string v2, "haptic"

    invoke-direct {p0, v2, v0, v1, v3}, Lcom/prismraw/camera/WorkspaceActivity;->preference(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    const-string v0, "\u62cd\u6444\u65f6\u4fdd\u6301\u4eae\u5c4f"

    const-string v1, "\u4ec5\u5728\u62cd\u6444\u9875\u9762\u751f\u6548\u3002"

    const-string v2, "keepScreen"

    invoke-direct {p0, v2, v0, v1, v3}, Lcom/prismraw/camera/WorkspaceActivity;->preference(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    const-string v0, "JSR-Nano \u8de8\u5e27\u4f30\u566a"

    const-string v1, "\u4ec5\u5728 JSR-Nano \u751f\u6548"

    const-string v2, "n7TemporalNoise"

    invoke-direct {p0, v2, v0, v1, v3}, Lcom/prismraw/camera/WorkspaceActivity;->preference(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    const-string v0, "允许 CPU 回退"

    const-string v1, "硬件加速不可用时，Nano 和 Night 使用 CPU 合成可能需要几十分钟。关闭后会提示并停止拍摄。"

    const-string v2, "allowCpuFallback"

    const/4 v3, 0x0

    invoke-direct {p0, v2, v0, v1, v3}, Lcom/prismraw/camera/WorkspaceActivity;->preference(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    invoke-static {p0, v0}, Lcom/prismraw/camera/CachePreferences;->add(Landroid/content/Context;Landroid/widget/LinearLayout;)V

    const/4 v3, 0x1

    const-string v0, "\u5b58\u50a8\u4e0e\u8f93\u51fa"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->section(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v6, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda0;

    invoke-direct {v6, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda0;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v3, "file"

    const-string v4, "\u539f\u59cb\u7167\u7247\u4f4d\u7f6e"

    const-string v5, "DCIM / JCam"

    move-object v1, p0

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v8, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v12, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda1;

    invoke-direct {v12, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda1;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v9, "spark"

    const-string v10, "\u663e\u5f71\u4e0e JPEG"

    const-string v11, "\u672c\u673a\u6697\u623f \u00b7 \u4e09\u79cd\u6210\u7247\u6a21\u5f0f"

    move-object v7, p0

    invoke-direct/range {v7 .. v12}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    const-string v0, "\u5e2e\u52a9"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->section(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v6, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda2;

    invoke-direct {v6, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda2;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v3, "help"

    const-string v4, "\u4f7f\u7528\u6307\u5357"

    const-string v5, ""

    invoke-direct/range {v1 .. v6}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    iget-object v8, p0, Lcom/prismraw/camera/WorkspaceActivity;->body:Landroid/widget/LinearLayout;

    new-instance v12, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda3;

    invoke-direct {v12, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda3;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v9, "shield"

    const-string v10, "\u9690\u79c1\u8bf4\u660e"

    const-string v11, ""

    invoke-direct/range {v7 .. v12}, Lcom/prismraw/camera/WorkspaceActivity;->row(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;)V

    return-void
.end method

.method private txt(Ljava/lang/String;II)Landroid/widget/TextView;
    .locals 0

    .line 27
    invoke-static {p0, p1, p2, p3}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    return-object p1
.end method

.method private viewResult(Lcom/prismraw/camera/PhotoLibrary$Photo;)V
    .locals 8

    .line 120
    new-instance v5, Landroid/widget/ImageView;

    invoke-direct {v5, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    .line 121
    sget-object v0, Landroid/widget/ImageView$ScaleType;->FIT_CENTER:Landroid/widget/ImageView$ScaleType;

    invoke-virtual {v5, v0}, Landroid/widget/ImageView;->setScaleType(Landroid/widget/ImageView$ScaleType;)V

    const v0, -0xeeeeef

    invoke-virtual {v5, v0}, Landroid/widget/ImageView;->setBackgroundColor(I)V

    .line 122
    iget-object v0, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->name:Ljava/lang/String;

    invoke-virtual {v5, v0}, Landroid/widget/ImageView;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 123
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    invoke-virtual {v0, v5}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    const-string v1, "\u5173\u95ed"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 124
    iget-boolean v1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->color:Z

    if-eqz v1, :cond_0

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda46;

    invoke-direct {v1, p0, p1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda46;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Lcom/prismraw/camera/PhotoLibrary$Photo;)V

    const-string v2, "\u5206\u4eab DNG"

    invoke-virtual {v0, v2, v1}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    .line 128
    :cond_0
    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v4

    .line 129
    invoke-virtual {v4}, Landroid/app/AlertDialog;->show()V

    .line 130
    invoke-virtual {v4}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v1

    iget v1, v1, Landroid/util/DisplayMetrics;->heightPixels:I

    int-to-double v1, v1

    const-wide v6, 0x3fe999999999999aL    # 0.8

    mul-double/2addr v1, v6

    double-to-int v1, v1

    const/4 v2, -0x1

    invoke-virtual {v0, v2, v1}, Landroid/view/Window;->setLayout(II)V

    .line 131
    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    iget v0, v0, Landroid/util/DisplayMetrics;->widthPixels:I

    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v1

    iget v1, v1, Landroid/util/DisplayMetrics;->heightPixels:I

    invoke-static {v0, v1}, Ljava/lang/Math;->max(II)I

    move-result v3

    .line 132
    iget-object v6, p0, Lcom/prismraw/camera/WorkspaceActivity;->io:Ljava/util/concurrent/ExecutorService;

    new-instance v7, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda47;

    move-object v0, v7

    move-object v1, p0

    move-object v2, p1

    invoke-direct/range {v0 .. v5}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda47;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Lcom/prismraw/camera/PhotoLibrary$Photo;ILandroid/app/AlertDialog;Landroid/widget/ImageView;)V

    invoke-interface {v6, v7}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 143
    return-void
.end method


# virtual methods
.method synthetic lambda$about$47$com-prismraw-camera-WorkspaceActivity()V
    .locals 1

    .line 170
    const-string v0, "https://github.com/ShuiJu/Jiangtherapee-Cam"

    invoke-static {p0, v0}, Lcom/prismraw/camera/JCamApplication;->open(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$about$48$com-prismraw-camera-WorkspaceActivity()V
    .locals 1

    .line 170
    const-string v0, "third-party-notices.txt"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->legal(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$about$49$com-prismraw-camera-WorkspaceActivity()V
    .locals 1

    .line 170
    const-string v0, "ndk-runtime-notices.txt"

    invoke-direct {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->legal(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$account$21$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 150
    const-string v0, "login"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$account$22$com-prismraw-camera-WorkspaceActivity(Landroid/view/View;)V
    .locals 1

    .line 151
    const-string p1, "membership"

    const/4 v0, 0x0

    invoke-virtual {p0, p1, v0}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$account$23$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 152
    const-string v0, "tasks"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$account$24$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 152
    const-string v0, "usage"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$account$25$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 152
    const-string v0, "orders"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$account$26$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 152
    const-string v0, "settings"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$account$27$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 152
    const-string v0, "help"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$account$28$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 152
    const-string v0, "privacy"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$account$29$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 152
    const-string v0, "about"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$legal$50$com-prismraw-camera-WorkspaceActivity(Ljava/lang/String;)V
    .locals 5

    .line 172
    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    :cond_0
    new-instance v0, Landroid/widget/ScrollView;

    invoke-direct {v0, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    const/16 v1, 0xc

    const v2, -0x968e91

    invoke-direct {p0, p1, v1, v2}, Lcom/prismraw/camera/WorkspaceActivity;->txt(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p1

    const/high16 v1, 0x41a00000    # 20.0f

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v2

    const/high16 v3, 0x41400000    # 12.0f

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v4

    invoke-direct {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v1

    invoke-direct {p0, v3}, Lcom/prismraw/camera/WorkspaceActivity;->dp(F)I

    move-result v3

    invoke-virtual {p1, v2, v4, v1, v3}, Landroid/widget/TextView;->setPadding(IIII)V

    const/4 v1, 0x1

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setTextIsSelectable(Z)V

    invoke-virtual {v0, p1}, Landroid/widget/ScrollView;->addView(Landroid/view/View;)V

    new-instance p1, Landroid/app/AlertDialog$Builder;

    invoke-direct {p1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v1, "\u5f00\u6e90\u8bb8\u53ef"

    invoke-virtual {p1, v1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string v0, "\u5173\u95ed"

    const/4 v1, 0x0

    invoke-virtual {p1, v0, v1}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    return-void
.end method

.method synthetic lambda$legal$51$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 172
    const-string v0, "\u8bb8\u53ef\u6587\u4ef6\u8bfb\u53d6\u5931\u8d25"

    const/4 v1, 0x0

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    return-void
.end method

.method synthetic lambda$legal$52$com-prismraw-camera-WorkspaceActivity(Ljava/lang/String;)V
    .locals 2

    .line 172
    :try_start_0
    new-instance v0, Ljava/lang/String;

    invoke-static {p0, p1}, Lcom/prismraw/camera/FilmEngine;->asset(Landroid/content/Context;Ljava/lang/String;)[B

    move-result-object p1

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v0, p1, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    new-instance p1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda25;

    invoke-direct {p1, p0, v0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda25;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Ljava/lang/String;)V

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception p1

    new-instance p1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda26;

    invoke-direct {p1, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda26;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    :goto_0
    return-void
.end method

.method synthetic lambda$library$6$com-prismraw-camera-WorkspaceActivity(Ljava/lang/String;Landroid/widget/LinearLayout;[Ljava/lang/String;Landroid/view/View;)V
    .locals 5

    .line 65
    iput-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->filter:Ljava/lang/String;

    const/4 p4, 0x0

    :goto_0
    invoke-virtual {p2}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v0

    if-ge p4, v0, :cond_2

    invoke-virtual {p2, p4}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroid/widget/Button;

    aget-object v1, p3, p4

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, -0x1

    if-eqz v1, :cond_0

    const v3, -0x4ad4d5

    goto :goto_1

    :cond_0
    move v3, v2

    :goto_1
    const/16 v4, 0x10

    invoke-static {p0, v3, v4}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    if-eqz v1, :cond_1

    goto :goto_2

    :cond_1
    const v2, -0xe6dedb

    :goto_2
    invoke-virtual {v0, v2}, Landroid/widget/Button;->setTextColor(I)V

    add-int/lit8 p4, p4, 0x1

    goto :goto_0

    :cond_2
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->renderPhotos()V

    return-void
.end method

.method synthetic lambda$loadPhotos$7$com-prismraw-camera-WorkspaceActivity(ILjava/util/List;)V
    .locals 1

    .line 67
    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_1

    iget v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->generation:I

    if-ne p1, v0, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    const-string v0, "library"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_0

    goto :goto_0

    :cond_0
    iput-object p2, p0, Lcom/prismraw/camera/WorkspaceActivity;->photos:Ljava/util/List;

    const/4 p1, 0x1

    iput-boolean p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->loaded:Z

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->renderPhotos()V

    :cond_1
    :goto_0
    return-void
.end method

.method synthetic lambda$loadPhotos$8$com-prismraw-camera-WorkspaceActivity(I)V
    .locals 3

    .line 67
    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_1

    iget v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->generation:I

    if-ne p1, v0, :cond_1

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    const-string v0, "library"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_0

    goto :goto_0

    :cond_0
    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    invoke-virtual {p1}, Landroid/widget/LinearLayout;->removeAllViews()V

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->photoGrid:Landroid/widget/LinearLayout;

    const-string v0, "\u6682\u65f6\u65e0\u6cd5\u8bfb\u53d6\u7167\u7247"

    const-string v1, "\u8bf7\u7a0d\u540e\u91cd\u8bd5\u3002\u4f60\u7684\u539f\u59cb\u6587\u4ef6\u4e0d\u4f1a\u53d7\u5230\u5f71\u54cd\u3002"

    const-string v2, "file"

    invoke-direct {p0, p1, v2, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->empty(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/widget/LinearLayout;

    move-result-object p1

    new-instance v0, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda45;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda45;-><init>(Lcom/prismraw/camera/WorkspaceActivity;)V

    const-string v1, "\u91cd\u65b0\u8bfb\u53d6"

    const/4 v2, 0x0

    invoke-direct {p0, p1, v1, v2, v0}, Lcom/prismraw/camera/WorkspaceActivity;->action(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/Button;

    :cond_1
    :goto_0
    return-void
.end method

.method synthetic lambda$loadPhotos$9$com-prismraw-camera-WorkspaceActivity(I)V
    .locals 2

    .line 67
    :try_start_0
    invoke-static {p0}, Lcom/prismraw/camera/PhotoLibrary;->load(Landroid/content/Context;)Ljava/util/List;

    move-result-object v0

    new-instance v1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda37;

    invoke-direct {v1, p0, p1, v0}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda37;-><init>(Lcom/prismraw/camera/WorkspaceActivity;ILjava/util/List;)V

    invoke-virtual {p0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v0

    new-instance v0, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda38;

    invoke-direct {v0, p0, p1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda38;-><init>(Lcom/prismraw/camera/WorkspaceActivity;I)V

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    :goto_0
    return-void
.end method

.method synthetic lambda$login$38$com-prismraw-camera-WorkspaceActivity()V
    .locals 1

    .line 160
    const-string v0, "camera"

    invoke-static {p0, v0}, Lcom/prismraw/camera/Ui;->navigate(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$login$39$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 160
    const-string v0, "privacy"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$membership$30$com-prismraw-camera-WorkspaceActivity(I)V
    .locals 2

    .line 156
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->contentScroll:Landroid/widget/ScrollView;

    const/4 v1, 0x0

    invoke-virtual {v0, v1, p1}, Landroid/widget/ScrollView;->scrollTo(II)V

    return-void
.end method

.method synthetic lambda$membership$31$com-prismraw-camera-WorkspaceActivity(Ljava/lang/String;Landroid/view/View;)V
    .locals 1

    .line 156
    iget-object p2, p0, Lcom/prismraw/camera/WorkspaceActivity;->contentScroll:Landroid/widget/ScrollView;

    invoke-virtual {p2}, Landroid/widget/ScrollView;->getScrollY()I

    move-result p2

    iput-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->cycle:Ljava/lang/String;

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->render()V

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->contentScroll:Landroid/widget/ScrollView;

    new-instance v0, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda50;

    invoke-direct {v0, p0, p2}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda50;-><init>(Lcom/prismraw/camera/WorkspaceActivity;I)V

    invoke-virtual {p1, v0}, Landroid/widget/ScrollView;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method synthetic lambda$membership$33$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 157
    const-string v0, "\u670d\u52a1\u6743\u76ca"

    const-string v1, "\u670d\u52a1\u5217\u8868\u3001\u9002\u7528\u6761\u4ef6\u548c\u6bcf\u6b21\u6d88\u8017\u5c06\u5728\u6b63\u5f0f\u5f00\u653e\u540e\u5c55\u793a\u3002"

    invoke-static {p0, v0, v1}, Lcom/prismraw/camera/Ui;->unavailable(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$membership$34$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 157
    const-string v0, "usage"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$membership$35$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 157
    const-string v0, "\u539f\u59cb\u7167\u7247"

    const-string v1, "\u4f60\u53ef\u4ee5\u7ee7\u7eed\u62cd\u6444\u3001\u8bbf\u95ee\u548c\u5206\u4eab\u672c\u673a DNG\u3002\u4f1a\u5458\u5230\u671f\u4e0d\u4f1a\u5220\u9664\u539f\u59cb\u7167\u7247\u3002"

    invoke-static {p0, v0, v1}, Lcom/prismraw/camera/Ui;->unavailable(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$membership$36$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 157
    const-string v0, "\u6062\u590d\u8d2d\u4e70\u5c1a\u672a\u5f00\u653e"

    const-string v1, "\u8d26\u53f7\u4e0e\u8d2d\u4e70\u670d\u52a1\u5f00\u653e\u540e\uff0c\u53ef\u4ee5\u5728\u8fd9\u91cc\u9a8c\u8bc1\u5df2\u6709\u8ba2\u5355\u3002\u5f53\u524d\u4e0d\u4f1a\u5f00\u901a\u4f1a\u5458\u6216\u6536\u53d6\u8d39\u7528\u3002"

    invoke-static {p0, v0, v1}, Lcom/prismraw/camera/Ui;->unavailable(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$orders$40$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 163
    const-string v0, "membership"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$orders$41$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 163
    const-string v0, "\u5f53\u524d\u6ca1\u6709\u8fde\u63a5\u8d2d\u4e70\u670d\u52a1"

    const-string v1, "\u6062\u590d\u5165\u53e3\u5c06\u5728\u8d2d\u4e70\u670d\u52a1\u5f00\u653e\u540e\u542f\u7528\uff0c\u5f53\u524d\u4e0d\u4f1a\u67e5\u8be2\u6216\u63d0\u4ea4\u4ed8\u6b3e\u3002"

    invoke-static {p0, v0, v1}, Lcom/prismraw/camera/Ui;->unavailable(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$photoCard$12$com-prismraw-camera-WorkspaceActivity(Lcom/prismraw/camera/PhotoLibrary$Photo;Landroid/view/View;)V
    .locals 0

    .line 86
    invoke-direct {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->openPhoto(Lcom/prismraw/camera/PhotoLibrary$Photo;)V

    return-void
.end method

.method synthetic lambda$photoCard$13$com-prismraw-camera-WorkspaceActivity(Lcom/prismraw/camera/PhotoLibrary$Photo;Landroid/view/View;)V
    .locals 0

    .line 97
    iget-object p2, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    iget-object p1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    invoke-static {p0, p1}, Lcom/prismraw/camera/PhotoLibrary;->favorite(Landroid/content/Context;Landroid/net/Uri;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    invoke-static {p0, p2, p1}, Lcom/prismraw/camera/PhotoLibrary;->favorite(Landroid/content/Context;Landroid/net/Uri;Z)V

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->renderPhotos()V

    .line 98
    return-void
.end method

.method synthetic lambda$photoCard$14$com-prismraw-camera-WorkspaceActivity(Lcom/prismraw/camera/PhotoLibrary$Photo;Landroid/view/View;)V
    .locals 1

    .line 115
    new-instance p2, Landroid/content/Intent;

    const-class v0, Lcom/prismraw/camera/ColorActivity;

    invoke-direct {p2, p0, v0}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v0, "source"

    iget-object p1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    invoke-virtual {p2, v0, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->startActivity(Landroid/content/Intent;)V

    return-void
.end method

.method synthetic lambda$preference$42$com-prismraw-camera-WorkspaceActivity(Ljava/lang/String;Landroid/widget/CompoundButton;Z)V
    .locals 1

    .line 164
    const-string p2, "preferences"

    const/4 v0, 0x0

    invoke-virtual {p0, p2, v0}, Lcom/prismraw/camera/WorkspaceActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p2

    invoke-interface {p2}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p2

    invoke-interface {p2, p1, p3}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    return-void
.end method

.method synthetic lambda$render$0$com-prismraw-camera-WorkspaceActivity(Landroid/view/View;)V
    .locals 0

    .line 39
    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->onBackPressed()V

    return-void
.end method

.method synthetic lambda$render$1$com-prismraw-camera-WorkspaceActivity(Landroid/view/View;)V
    .locals 1

    .line 40
    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    const-string v0, "library"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    const/4 v0, 0x0

    if-eqz p1, :cond_1

    iget-boolean p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->oldest:Z

    xor-int/lit8 p1, p1, 0x1

    iput-boolean p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->oldest:Z

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->renderPhotos()V

    iget-boolean p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->oldest:Z

    if-eqz p1, :cond_0

    const-string p1, "\u8f83\u65e9\u62cd\u6444\u4f18\u5148"

    goto :goto_0

    :cond_0
    const-string p1, "\u6700\u8fd1\u62cd\u6444\u4f18\u5148"

    :goto_0
    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    goto :goto_1

    :cond_1
    const-string p1, "settings"

    invoke-virtual {p0, p1, v0}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    :goto_1
    return-void
.end method

.method synthetic lambda$render$2$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 42
    const-string v0, "services"

    const/4 v1, 0x1

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$render$3$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 42
    const-string v0, "membership"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$renderPhotos$10$com-prismraw-camera-WorkspaceActivity()V
    .locals 1

    .line 69
    const-string v0, "camera"

    invoke-static {p0, v0}, Lcom/prismraw/camera/Ui;->navigate(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$renderPhotos$11$com-prismraw-camera-WorkspaceActivity()V
    .locals 1

    .line 69
    const-string v0, "all"

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->filter:Ljava/lang/String;

    const-string v0, ""

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->query:Ljava/lang/String;

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->render()V

    return-void
.end method

.method synthetic lambda$services$20$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 147
    const-string v0, "privacy"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$settings$43$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 166
    const-string v0, "\u539f\u59cb\u6587\u4ef6"

    const-string v1, "\u539f\u59cb DNG \u4fdd\u5b58\u5728\u672c\u673a DCIM/JCam\u3002\u7f16\u8f91\u914d\u65b9\u5355\u72ec\u4fdd\u5b58\u5728\u5e94\u7528\u4e2d\uff1b\u5378\u8f7d\u5e94\u7528\u4f1a\u6e05\u9664\u914d\u65b9\u548c\u6536\u85cf\u6807\u8bb0\u3002\u8bf7\u5148\u5206\u4eab\u6216\u5907\u4efd\u9700\u8981\u4fdd\u7559\u7684\u6570\u636e\u3002"

    invoke-static {p0, v0, v1}, Lcom/prismraw/camera/Ui;->unavailable(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$settings$44$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 166
    const-string v0, "\u663e\u5f71\u72b6\u6001"

    const-string v1, "\u5728\u7167\u7247\u4e2d\u6253\u5f00 DNG\uff0c\u53ef\u8c03\u8282\u539f\u8272\u3001\u56db\u79cd\u80f6\u7247\u548c G \u9ed1\u767d\uff0c\u5bfc\u51fa JPEG \u5230 Pictures/JCam\u3002\u80f6\u7247\u7531 spektrafilm \u5149\u8c31\u6a21\u578b\u663e\u5f71\uff0c\u53ef\u8c03\u6574\u66dd\u5149\u3001\u9897\u7c92\u3001\u5149\u6655\u4e0e\u767d\u5e73\u8861\u3002"

    invoke-static {p0, v0, v1}, Lcom/prismraw/camera/Ui;->unavailable(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$settings$45$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 166
    const-string v0, "help"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$settings$46$com-prismraw-camera-WorkspaceActivity()V
    .locals 2

    .line 166
    const-string v0, "privacy"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/WorkspaceActivity;->showPage(Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$viewResult$15$com-prismraw-camera-WorkspaceActivity(Lcom/prismraw/camera/PhotoLibrary$Photo;Landroid/content/DialogInterface;I)V
    .locals 0

    .line 125
    new-instance p2, Landroid/content/Intent;

    const-string p3, "android.intent.action.SEND"

    invoke-direct {p2, p3}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string p3, "image/x-adobe-dng"

    invoke-virtual {p2, p3}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object p2

    const-string p3, "android.intent.extra.STREAM"

    iget-object p1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    invoke-virtual {p2, p3, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;

    move-result-object p1

    .line 126
    const/4 p2, 0x1

    invoke-virtual {p1, p2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    const-string p2, "\u5206\u4eabToLeica\u6210\u7247"

    invoke-static {p1, p2}, Landroid/content/Intent;->createChooser(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->startActivity(Landroid/content/Intent;)V

    .line 127
    return-void
.end method

.method synthetic lambda$viewResult$17$com-prismraw-camera-WorkspaceActivity(Landroid/app/AlertDialog;Landroid/widget/ImageView;Landroid/graphics/Bitmap;)V
    .locals 0

    .line 140
    invoke-virtual {p1}, Landroid/app/AlertDialog;->isShowing()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->isDestroyed()Z

    move-result p1

    if-nez p1, :cond_0

    invoke-virtual {p2, p3}, Landroid/widget/ImageView;->setImageBitmap(Landroid/graphics/Bitmap;)V

    :cond_0
    return-void
.end method

.method synthetic lambda$viewResult$18$com-prismraw-camera-WorkspaceActivity(Landroid/app/AlertDialog;)V
    .locals 1

    .line 141
    invoke-virtual {p1}, Landroid/app/AlertDialog;->isShowing()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p1}, Landroid/app/AlertDialog;->dismiss()V

    const-string p1, "\u65e0\u6cd5\u6253\u5f00\u6210\u7247"

    const/4 v0, 0x0

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    :cond_0
    return-void
.end method

.method synthetic lambda$viewResult$19$com-prismraw-camera-WorkspaceActivity(Lcom/prismraw/camera/PhotoLibrary$Photo;ILandroid/app/AlertDialog;Landroid/widget/ImageView;)V
    .locals 1

    .line 134
    :try_start_0
    iget-boolean v0, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->color:Z

    if-eqz v0, :cond_0

    iget-object p1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    const/16 v0, 0x5a0

    invoke-static {v0, p2}, Ljava/lang/Math;->min(II)I

    move-result p2

    invoke-static {p0, p1, p2}, Lcom/prismraw/camera/ColorDng;->preview(Landroid/content/Context;Landroid/net/Uri;I)Landroid/graphics/Bitmap;

    move-result-object p1

    goto :goto_0

    .line 135
    :cond_0
    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    iget-object p1, p1, Lcom/prismraw/camera/PhotoLibrary$Photo;->uri:Landroid/net/Uri;

    invoke-static {v0, p1}, Landroid/graphics/ImageDecoder;->createSource(Landroid/content/ContentResolver;Landroid/net/Uri;)Landroid/graphics/ImageDecoder$Source;

    move-result-object p1

    new-instance v0, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda4;

    invoke-direct {v0, p2}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda4;-><init>(I)V

    .line 134
    invoke-static {p1, v0}, Landroid/graphics/ImageDecoder;->decodeBitmap(Landroid/graphics/ImageDecoder$Source;Landroid/graphics/ImageDecoder$OnHeaderDecodedListener;)Landroid/graphics/Bitmap;

    move-result-object p1

    .line 140
    :goto_0
    new-instance p2, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda5;

    invoke-direct {p2, p0, p3, p4, p1}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda5;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Landroid/app/AlertDialog;Landroid/widget/ImageView;Landroid/graphics/Bitmap;)V

    invoke-virtual {p0, p2}, Lcom/prismraw/camera/WorkspaceActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 141
    goto :goto_1

    :catch_0
    move-exception p1

    new-instance p1, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda6;

    invoke-direct {p1, p0, p3}, Lcom/prismraw/camera/WorkspaceActivity$$ExternalSyntheticLambda6;-><init>(Lcom/prismraw/camera/WorkspaceActivity;Landroid/app/AlertDialog;)V

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 142
    :goto_1
    return-void
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 1

    .line 55
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V

    .line 56
    const/16 v0, 0x200

    if-ne p1, v0, :cond_0

    const/4 p1, -0x1

    if-ne p2, p1, :cond_0

    if-eqz p3, :cond_0

    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p1

    if-eqz p1, :cond_0

    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p1

    invoke-virtual {p1}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object p1

    const-string p2, "content"

    invoke-virtual {p2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 57
    new-instance p1, Landroid/content/Intent;

    const-class p2, Lcom/prismraw/camera/ColorActivity;

    invoke-direct {p1, p0, p2}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string p2, "source"

    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p3

    invoke-virtual {p1, p2, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;

    move-result-object p1

    .line 58
    invoke-virtual {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->startActivity(Landroid/content/Intent;)V

    .line 60
    :cond_0
    return-void
.end method

.method public onBackPressed()V
    .locals 2

    .line 35
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->history:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->history:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->pop()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->render()V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    const-string v1, "library"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->loadPhotos()V

    goto :goto_0

    :cond_0
    const-string v0, "camera"

    invoke-static {p0, v0}, Lcom/prismraw/camera/Ui;->navigate(Landroid/app/Activity;Ljava/lang/String;)V

    :cond_1
    :goto_0
    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .locals 2

    .line 28
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    new-instance v0, Lcom/prismraw/camera/GalleryThumbnails;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/GalleryThumbnails;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->thumbnails:Lcom/prismraw/camera/GalleryThumbnails;

    const-string v0, "page"

    const-string v1, "library"

    if-eqz p1, :cond_0

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    const-string v0, "tab"

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->tab:Ljava/lang/String;

    const-string v0, "filter"

    const-string v1, "all"

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->filter:Ljava/lang/String;

    const-string v0, "query"

    const-string v1, ""

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->query:Ljava/lang/String;

    const-string v0, "cycle"

    const-string v1, "year"

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->cycle:Ljava/lang/String;

    const-string v0, "oldest"

    invoke-virtual {p1, v0}, Landroid/os/Bundle;->getBoolean(Ljava/lang/String;)Z

    move-result v0

    iput-boolean v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->oldest:Z

    const-string v0, "history"

    invoke-virtual {p1, v0}, Landroid/os/Bundle;->getStringArrayList(Ljava/lang/String;)Ljava/util/ArrayList;

    move-result-object p1

    if-eqz p1, :cond_3

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->history:Ljava/util/ArrayDeque;

    invoke-virtual {v0, p1}, Ljava/util/ArrayDeque;->addAll(Ljava/util/Collection;)Z

    goto :goto_1

    :cond_0
    invoke-virtual {p0}, Lcom/prismraw/camera/WorkspaceActivity;->getIntent()Landroid/content/Intent;

    move-result-object p1

    invoke-virtual {p1, v0}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    if-nez p1, :cond_1

    iput-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    :cond_1
    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-direct {p0, p1}, Lcom/prismraw/camera/WorkspaceActivity;->isTab(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_2

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    goto :goto_0

    :cond_2
    const-string p1, "account"

    :goto_0
    iput-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->tab:Ljava/lang/String;

    :cond_3
    :goto_1
    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->render()V

    return-void
.end method

.method protected onDestroy()V
    .locals 1

    .line 31
    iget v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->generation:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->generation:I

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->thumbnails:Lcom/prismraw/camera/GalleryThumbnails;

    invoke-virtual {v0}, Lcom/prismraw/camera/GalleryThumbnails;->close()V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->io:Ljava/util/concurrent/ExecutorService;

    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    return-void
.end method

.method protected onPause()V
    .locals 1

    .line 30
    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->hdrFinished:Landroid/content/BroadcastReceiver;

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/WorkspaceActivity;->unregisterReceiver(Landroid/content/BroadcastReceiver;)V

    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    return-void
.end method

.method protected onResume()V
    .locals 2

    .line 29
    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->hdrFinished:Landroid/content/BroadcastReceiver;

    invoke-static {p0, v0}, Lcom/prismraw/camera/HdrRenderService;->listen(Landroid/content/Context;Landroid/content/BroadcastReceiver;)V

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    const-string v1, "library"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->loadPhotos()V

    :cond_0
    return-void
.end method

.method protected onSaveInstanceState(Landroid/os/Bundle;)V
    .locals 2

    .line 32
    invoke-super {p0, p1}, Landroid/app/Activity;->onSaveInstanceState(Landroid/os/Bundle;)V

    const-string v0, "page"

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "tab"

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->tab:Ljava/lang/String;

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "filter"

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->filter:Ljava/lang/String;

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "query"

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->query:Ljava/lang/String;

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "cycle"

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->cycle:Ljava/lang/String;

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "oldest"

    iget-boolean v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->oldest:Z

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V

    new-instance v0, Ljava/util/ArrayList;

    iget-object v1, p0, Lcom/prismraw/camera/WorkspaceActivity;->history:Ljava/util/ArrayDeque;

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    const-string v1, "history"

    invoke-virtual {p1, v1, v0}, Landroid/os/Bundle;->putStringArrayList(Ljava/lang/String;Ljava/util/ArrayList;)V

    return-void
.end method

.method showPage(Ljava/lang/String;Z)V
    .locals 1

    .line 34
    if-eqz p2, :cond_0

    iget-object p2, p0, Lcom/prismraw/camera/WorkspaceActivity;->history:Ljava/util/ArrayDeque;

    invoke-virtual {p2}, Ljava/util/ArrayDeque;->clear()V

    iput-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->tab:Ljava/lang/String;

    goto :goto_0

    :cond_0
    iget-object p2, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-nez p2, :cond_1

    iget-object p2, p0, Lcom/prismraw/camera/WorkspaceActivity;->history:Ljava/util/ArrayDeque;

    iget-object v0, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-virtual {p2, v0}, Ljava/util/ArrayDeque;->push(Ljava/lang/Object;)V

    :cond_1
    :goto_0
    iput-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->render()V

    iget-object p1, p0, Lcom/prismraw/camera/WorkspaceActivity;->page:Ljava/lang/String;

    const-string p2, "library"

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_2

    invoke-direct {p0}, Lcom/prismraw/camera/WorkspaceActivity;->loadPhotos()V

    :cond_2
    return-void
.end method
