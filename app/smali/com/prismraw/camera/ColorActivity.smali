.class public final Lcom/prismraw/camera/ColorActivity;
.super Landroid/app/Activity;
.source "ColorActivity.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/prismraw/camera/ColorActivity$Pick;
    }
.end annotation


# static fields
.field static final ACCENT:I = -0xd78711

.field static final INK:I = -0xeee7d9

.field static final MUTED:I = -0x8c8880

.field static final PALE:I = -0x111111

.field static final PAPER:I = -0x50506


# instance fields
.field final adjust:Ljava/lang/Runnable;

.field ax:F

.field ay:F

.field bar:Landroid/widget/LinearLayout;

.field canvas:Lcom/prismraw/camera/JtlCanvas;

.field channel:I

.field final channels:[Ljava/lang/String;

.field final clock:Landroid/os/Handler;

.field compare:Landroid/widget/TextView;

.field curve:Lcom/prismraw/camera/JtlCurve;

.field curveTables:Lorg/json/JSONArray;

.field edge:I

.field final edges:[I

.field engineKey:Landroid/widget/TextView;

.field export:Landroid/widget/TextView;

.field exportFormat:Ljava/lang/String;

.field exportHint:Landroid/widget/TextView;

.field exporting:Z

.field grade:Lorg/json/JSONObject;

.field iso:I

.field lastSaved:Landroid/net/Uri;

.field layerIndex:I

.field final layerNames:[Ljava/lang/String;

.field final layers:[Ljava/lang/String;

.field node:I

.field opened:Z

.field panel:Landroid/widget/LinearLayout;

.field points:[[I

.field profile:Ljava/lang/String;

.field progress:Landroid/widget/ProgressBar;

.field quality:Landroid/widget/TextView;

.field readout:Landroid/widget/TextView;

.field refined:Z

.field rendering:Z

.field replay:Z

.field scroll:Landroid/widget/ScrollView;

.field serial:I

.field source:Landroid/net/Uri;

.field status:Landroid/widget/TextView;

.field tab:I

.field final tabs:[Ljava/lang/String;

.field final thumbnail:Landroid/os/CancellationSignal;

.field variant:I

.field final variants:[[Ljava/lang/String;

.field waitExact:Z

.field worker:Lcom/prismraw/camera/JtlWorker;

.field final zones:[Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .locals 12

    .line 14
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    .line 16
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->clock:Landroid/os/Handler;

    new-instance v0, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda26;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda26;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->adjust:Ljava/lang/Runnable;

    .line 17
    const-string v0, "\u6821\u51c6"

    const-string v1, "\u8f93\u51fa"

    const-string v2, "\u5f71\u8c03"

    const-string v3, "\u8272\u5f69"

    filled-new-array {v2, v3, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->tabs:[Ljava/lang/String;

    const/16 v0, 0x640

    const/16 v1, 0x100

    const/16 v2, 0x200

    const/16 v3, 0x400

    filled-new-array {v1, v2, v3, v0}, [I

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->edges:[I

    .line 18
    const-string v8, "portrait"

    const-string v9, "light"

    const-string v4, "regions"

    const-string v5, "features"

    const-string v6, "guide"

    const-string v7, "routing"

    filled-new-array/range {v4 .. v9}, [Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->layers:[Ljava/lang/String;

    const-string v8, "\u4eba\u7269\u4e0e\u8fb9\u754c"

    const-string v9, "\u660e\u6697\u53d8\u5316"

    const-string v4, "\u8c03\u8272\u5206\u533a"

    const-string v5, "\u7279\u5f81\u56de\u58f0"

    const-string v6, "\u5c40\u90e8\u5f15\u5bfc"

    const-string v7, "\u901a\u9053\u4ea4\u4e92"

    filled-new-array/range {v4 .. v9}, [Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->layerNames:[Ljava/lang/String;

    .line 19
    const-string v0, "\u5206\u533a C \u00b7 \u7d2b"

    const-string v1, "\u5206\u533a D \u00b7 \u7ea2"

    const-string v2, "\u56db\u8272\u5408\u770b"

    const-string v4, "\u5206\u533a A \u00b7 \u9752"

    const-string v5, "\u5206\u533a B \u00b7 \u91d1"

    filled-new-array {v2, v4, v5, v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v0, "\u7b2c 9 \u5c42"

    const-string v1, "\u7b2c 12 \u5c42"

    const-string v2, "\u7b2c 3 \u5c42"

    const-string v4, "\u7b2c 6 \u5c42"

    filled-new-array {v2, v4, v0, v1}, [Ljava/lang/String;

    move-result-object v7

    const/16 v0, 0xd

    new-array v8, v0, [Ljava/lang/String;

    const-string v0, "\u7b2c\u4e8c\u9636\u6bb5"

    const-string v1, "\u7b2c\u4e09\u9636\u6bb5"

    const-string v2, "\u7b2c\u4e00\u9636\u6bb5"

    filled-new-array {v2, v0, v1}, [Ljava/lang/String;

    move-result-object v9

    const-string v0, "\u4eba\u7269\u54cd\u5e94"

    const-string v1, "\u8fb9\u754c\u54cd\u5e94"

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v10

    const/4 v0, 0x0

    new-array v11, v0, [Ljava/lang/String;

    filled-new-array/range {v6 .. v11}, [[Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->variants:[[Ljava/lang/String;

    .line 20
    const-string v0, "\u7eff\u901a\u9053"

    const-string v1, "\u84dd\u901a\u9053"

    const-string v2, "\u603b\u660e\u5ea6"

    const-string v4, "\u7ea2\u901a\u9053"

    filled-new-array {v2, v4, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->channels:[Ljava/lang/String;

    const-string v0, "\u4eae\u90e8"

    const-string v1, "\u9ad8\u5149"

    const-string v2, "\u6df1\u9634\u5f71"

    const-string v4, "\u9634\u5f71"

    const-string v5, "\u4e2d\u7070"

    filled-new-array {v2, v4, v5, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->zones:[Ljava/lang/String;

    .line 21
    iput v3, p0, Lcom/prismraw/camera/ColorActivity;->edge:I

    const/4 v0, 0x3

    iput v0, p0, Lcom/prismraw/camera/ColorActivity;->node:I

    const-string v0, "vivid"

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->profile:Ljava/lang/String;

    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const/4 v0, 0x4

    new-array v0, v0, [[I

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->points:[[I

    .line 22
    const/high16 v0, 0x3f000000    # 0.5f

    iput v0, p0, Lcom/prismraw/camera/ColorActivity;->ax:F

    iput v0, p0, Lcom/prismraw/camera/ColorActivity;->ay:F

    .line 23
    new-instance v0, Landroid/os/CancellationSignal;

    invoke-direct {v0}, Landroid/os/CancellationSignal;-><init>()V

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->thumbnail:Landroid/os/CancellationSignal;

    .line 24
    const-string v0, "pair"

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    return-void
.end method

.method static synthetic lambda$choose$11(Lcom/prismraw/camera/ColorActivity$Pick;Landroid/content/DialogInterface;I)V
    .locals 0

    .line 56
    invoke-interface {p1}, Landroid/content/DialogInterface;->dismiss()V

    invoke-interface {p0, p2}, Lcom/prismraw/camera/ColorActivity$Pick;->at(I)V

    return-void
.end method


# virtual methods
.method chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;
    .locals 3

    .line 50
    const/16 v0, 0xe

    const v1, -0xeee7d9

    invoke-static {p0, p2, v0, v1}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object p2

    invoke-virtual {p2}, Landroid/widget/TextView;->setSingleLine()V

    const/16 v0, 0x11

    invoke-virtual {p2, v0}, Landroid/widget/TextView;->setGravity(I)V

    const/4 v0, 0x3

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v1

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v0

    const/4 v2, 0x0

    invoke-virtual {p2, v1, v2, v0, v2}, Landroid/widget/TextView;->setPadding(IIII)V

    const/4 v0, 0x1

    invoke-virtual {p2, v0}, Landroid/widget/TextView;->setFocusable(Z)V

    invoke-virtual {p0, p2, p3}, Lcom/prismraw/camera/ColorActivity;->style(Landroid/widget/TextView;Z)V

    new-instance p3, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda23;

    invoke-direct {p3, p0, p2, p4}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda23;-><init>(Lcom/prismraw/camera/ColorActivity;Landroid/widget/TextView;Ljava/lang/Runnable;)V

    invoke-virtual {p2, p3}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    new-instance p3, Landroid/widget/LinearLayout$LayoutParams;

    const/16 p4, 0x2a

    invoke-virtual {p0, p4}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result p4

    const/high16 v0, 0x3f800000    # 1.0f

    invoke-direct {p3, v2, p4, v0}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    const/4 p4, 0x2

    invoke-virtual {p0, p4}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v0

    invoke-virtual {p0, p4}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v1

    invoke-virtual {p0, p4}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v2

    invoke-virtual {p0, p4}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result p4

    invoke-virtual {p3, v0, v1, v2, p4}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    if-eqz p1, :cond_0

    invoke-virtual {p1, p2, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    :cond_0
    return-object p2
.end method

.method choose(Ljava/lang/String;[Ljava/lang/String;ILcom/prismraw/camera/ColorActivity$Pick;)V
    .locals 1

    .line 56
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    invoke-virtual {v0, p1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance v0, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda12;

    invoke-direct {v0, p4}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda12;-><init>(Lcom/prismraw/camera/ColorActivity$Pick;)V

    invoke-virtual {p1, p2, p3, v0}, Landroid/app/AlertDialog$Builder;->setSingleChoiceItems([Ljava/lang/CharSequence;ILandroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string p2, "\u53d6\u6d88"

    const/4 p3, 0x0

    invoke-virtual {p1, p2, p3}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    return-void
.end method

.method command(Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 18

    .line 71
    move-object/from16 v0, p0

    iget-object v1, v0, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    iget-object v2, v0, Lcom/prismraw/camera/ColorActivity;->profile:Ljava/lang/String;

    iget v3, v0, Lcom/prismraw/camera/ColorActivity;->edge:I

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->settings()Lorg/json/JSONObject;

    move-result-object v4

    invoke-static {v0, v1, v2, v3, v4}, Lcom/prismraw/camera/DevelopQueue;->recipe(Landroid/content/Context;Landroid/net/Uri;Ljava/lang/String;ILorg/json/JSONObject;)V

    iget v1, v0, Lcom/prismraw/camera/ColorActivity;->serial:I

    add-int/lit8 v1, v1, 0x1

    iput v1, v0, Lcom/prismraw/camera/ColorActivity;->serial:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    iget-object v7, v0, Lcom/prismraw/camera/ColorActivity;->profile:Ljava/lang/String;

    iget v1, v0, Lcom/prismraw/camera/ColorActivity;->edge:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v9

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->settings()Lorg/json/JSONObject;

    move-result-object v11

    iget-object v1, v0, Lcom/prismraw/camera/ColorActivity;->layers:[Ljava/lang/String;

    iget v2, v0, Lcom/prismraw/camera/ColorActivity;->layerIndex:I

    aget-object v13, v1, v2

    iget v1, v0, Lcom/prismraw/camera/ColorActivity;->variant:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v15

    new-instance v1, Lorg/json/JSONArray;

    iget v2, v0, Lcom/prismraw/camera/ColorActivity;->ax:F

    invoke-static {v2}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v2

    iget v0, v0, Lcom/prismraw/camera/ColorActivity;->ay:F

    invoke-static {v0}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v0

    filled-new-array {v2, v0}, [Ljava/lang/Float;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-direct {v1, v0}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    const-string v2, "op"

    const-string v4, "id"

    const-string v6, "profile"

    const-string v8, "edge"

    const-string v10, "grade"

    const-string v12, "layer"

    const-string v14, "variant"

    const-string v16, "anchor"

    move-object/from16 v3, p1

    move-object/from16 v17, v1

    filled-new-array/range {v2 .. v17}, [Ljava/lang/Object;

    move-result-object v0

    invoke-static {v0}, Lcom/prismraw/camera/JtlWorker;->json([Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0
.end method

.method debounce()V
    .locals 4

    .line 63
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->clock:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->adjust:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {v0}, Lcom/prismraw/camera/JtlCanvas;->stopMasks()V

    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->opened:Z

    if-eqz v0, :cond_0

    iget v0, p0, Lcom/prismraw/camera/ColorActivity;->serial:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/prismraw/camera/ColorActivity;->serial:I

    const-string v0, "\u8c03\u6574\u4e2d\u2026"

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->clock:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->adjust:Ljava/lang/Runnable;

    const-wide/16 v2, 0x1f4

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_0
    return-void
.end method

.method dp(I)I
    .locals 0

    .line 25
    int-to-float p1, p1

    invoke-static {p0, p1}, Lcom/prismraw/camera/Ui;->dp(Landroid/content/Context;F)I

    move-result p1

    return p1
.end method

.method exportMenu()V
    .locals 3

    .line 74
    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->worker:Lcom/prismraw/camera/JtlWorker;

    invoke-virtual {v0}, Lcom/prismraw/camera/JtlWorker;->cancel()V

    const-string v0, "\u6b63\u5728\u53d6\u6d88\u4fdd\u5b58\u2026"

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    return-void

    :cond_0
    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->opened:Z

    if-nez v0, :cond_1

    return-void

    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->clock:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->adjust:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->rendering:Z

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {v1}, Lcom/prismraw/camera/JtlCanvas;->stopMasks()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v1, v0}, Landroid/widget/ProgressBar;->setVisibility(I)V

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v1, v0}, Landroid/widget/ProgressBar;->setProgress(I)V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->export:Landroid/widget/TextView;

    const-string v1, "\u53d6\u6d88\u4fdd\u5b58"

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-string v0, "\u51c6\u5907\u5168\u5c3a\u5bf8\u663e\u5f71\u2026"

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    const-string v0, "export"

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/ColorActivity;->command(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    :try_start_0
    const-string v1, "format"

    iget-object v2, p0, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v1

    :goto_0
    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->worker:Lcom/prismraw/camera/JtlWorker;

    invoke-virtual {v1, v0}, Lcom/prismraw/camera/JtlWorker;->request(Lorg/json/JSONObject;)V

    return-void
.end method

.method index([II)I
    .locals 3

    .line 57
    const/4 v0, 0x0

    move v1, v0

    :goto_0
    array-length v2, p1

    if-ge v1, v2, :cond_1

    aget v2, p1, v1

    if-ne v2, p2, :cond_0

    return v1

    :cond_0
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_1
    return v0
.end method

.method synthetic lambda$chip$9$com-prismraw-camera-ColorActivity(Landroid/widget/TextView;Ljava/lang/Runnable;Landroid/view/View;)V
    .locals 0

    .line 50
    iget-boolean p3, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-eqz p3, :cond_0

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->export:Landroid/widget/TextView;

    if-ne p1, p3, :cond_1

    :cond_0
    invoke-interface {p2}, Ljava/lang/Runnable;->run()V

    :cond_1
    return-void
.end method

.method synthetic lambda$new$0$com-prismraw-camera-ColorActivity()V
    .locals 1

    .line 16
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/ColorActivity;->preview(Z)V

    return-void
.end method

.method synthetic lambda$onBackPressed$26$com-prismraw-camera-ColorActivity(Landroid/content/DialogInterface;I)V
    .locals 0

    .line 87
    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->finish()V

    return-void
.end method

.method synthetic lambda$onCreate$1$com-prismraw-camera-ColorActivity(Landroid/view/View;)V
    .locals 0

    .line 32
    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->onBackPressed()V

    return-void
.end method

.method synthetic lambda$onCreate$2$com-prismraw-camera-ColorActivity(FF)V
    .locals 0

    .line 33
    iput p1, p0, Lcom/prismraw/camera/ColorActivity;->ax:F

    iput p2, p0, Lcom/prismraw/camera/ColorActivity;->ay:F

    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-nez p1, :cond_0

    iget p1, p0, Lcom/prismraw/camera/ColorActivity;->tab:I

    const/4 p2, 0x2

    if-ne p1, p2, :cond_0

    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->replay:Z

    if-nez p1, :cond_0

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->scope()V

    :cond_0
    return-void
.end method

.method synthetic lambda$onCreate$3$com-prismraw-camera-ColorActivity()V
    .locals 2

    .line 34
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-boolean v1, v1, Lcom/prismraw/camera/JtlCanvas;->compare:Z

    xor-int/lit8 v1, v1, 0x1

    iput-boolean v1, v0, Lcom/prismraw/camera/JtlCanvas;->compare:Z

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {v0}, Lcom/prismraw/camera/JtlCanvas;->stopMasks()V

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->replay:Z

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->compare:Landroid/widget/TextView;

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-boolean v1, v1, Lcom/prismraw/camera/JtlCanvas;->compare:Z

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/ColorActivity;->style(Landroid/widget/TextView;Z)V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {v0}, Lcom/prismraw/camera/JtlCanvas;->invalidate()V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-boolean v0, v0, Lcom/prismraw/camera/JtlCanvas;->compare:Z

    if-nez v0, :cond_0

    iget v0, p0, Lcom/prismraw/camera/ColorActivity;->tab:I

    const/4 v1, 0x2

    if-ne v0, v1, :cond_0

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->scope()V

    :cond_0
    return-void
.end method

.method synthetic lambda$onCreate$4$com-prismraw-camera-ColorActivity(Landroid/view/View;)V
    .locals 2

    .line 35
    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-nez p1, :cond_0

    new-instance p1, Landroid/content/Intent;

    const-class v0, Lcom/prismraw/camera/FilterLibraryActivity;

    invoke-direct {p1, p0, v0}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v0, "source"

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    invoke-virtual {p1, v0, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;

    move-result-object p1

    const-string v0, "mode"

    const-string v1, "jtl"

    invoke-virtual {p1, v0, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/ColorActivity;->startActivity(Landroid/content/Intent;)V

    :cond_0
    return-void
.end method

.method synthetic lambda$onCreate$6$com-prismraw-camera-ColorActivity()V
    .locals 0

    .line 39
    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->exportMenu()V

    return-void
.end method

.method synthetic lambda$onCreate$7$com-prismraw-camera-ColorActivity(Landroid/graphics/Bitmap;)V
    .locals 1

    .line 45
    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_0

    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->opened:Z

    if-nez v0, :cond_0

    if-eqz p1, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iput-object p1, v0, Lcom/prismraw/camera/JtlCanvas;->source:Landroid/graphics/Bitmap;

    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {p1}, Lcom/prismraw/camera/JtlCanvas;->invalidate()V

    :cond_0
    return-void
.end method

.method synthetic lambda$onCreate$8$com-prismraw-camera-ColorActivity()V
    .locals 7

    .line 43
    :try_start_0
    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    invoke-virtual {v0, v1}, Landroid/content/ContentResolver;->getType(Landroid/net/Uri;)Ljava/lang/String;

    move-result-object v0

    const-string v1, ""

    invoke-static {v0, v1}, Lcom/prismraw/camera/JtlWorker;->isJpeg(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    .line 44
    iget-object v2, p0, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    if-nez v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    move v3, v0

    iget-object v6, p0, Lcom/prismraw/camera/ColorActivity;->thumbnail:Landroid/os/CancellationSignal;

    const/4 v4, 0x0

    const/16 v5, 0x400

    move-object v1, p0

    invoke-static/range {v1 .. v6}, Lcom/prismraw/camera/GalleryThumbnails;->decode(Landroid/content/Context;Landroid/net/Uri;ZZILandroid/os/CancellationSignal;)Landroid/graphics/Bitmap;

    move-result-object v0

    .line 45
    new-instance v1, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda24;

    invoke-direct {v1, p0, v0}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda24;-><init>(Lcom/prismraw/camera/ColorActivity;Landroid/graphics/Bitmap;)V

    invoke-virtual {p0, v1}, Lcom/prismraw/camera/ColorActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    .line 46
    :catch_0
    move-exception v0

    :goto_1
    return-void
.end method

.method synthetic lambda$receive$25$com-prismraw-camera-ColorActivity(Landroid/content/DialogInterface;I)V
    .locals 1

    .line 84
    new-instance p1, Landroid/content/Intent;

    const-string p2, "android.intent.action.SEND"

    invoke-direct {p1, p2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p2

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->lastSaved:Landroid/net/Uri;

    invoke-virtual {p2, v0}, Landroid/content/ContentResolver;->getType(Landroid/net/Uri;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object p1

    const-string p2, "android.intent.extra.STREAM"

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->lastSaved:Landroid/net/Uri;

    invoke-virtual {p1, p2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;

    move-result-object p1

    const/4 p2, 0x1

    invoke-virtual {p1, p2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    move-result-object p1

    const-string p2, "\u5206\u4eab\u6210\u7247"

    invoke-static {p1, p2}, Landroid/content/Intent;->createChooser(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/ColorActivity;->startActivity(Landroid/content/Intent;)V

    return-void
.end method

.method synthetic lambda$refreshTabs$10$com-prismraw-camera-ColorActivity(I)V
    .locals 0

    .line 52
    invoke-virtual {p0, p1}, Lcom/prismraw/camera/ColorActivity;->selectTab(I)V

    return-void
.end method

.method synthetic lambda$showControls$12$com-prismraw-camera-ColorActivity([II)V
    .locals 1

    .line 67
    const-string v0, "grain_iso"

    aget p1, p1, p2

    invoke-virtual {p0, v0, p1}, Lcom/prismraw/camera/ColorActivity;->setting(Ljava/lang/String;I)V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->debounce()V

    return-void
.end method

.method synthetic lambda$showControls$13$com-prismraw-camera-ColorActivity([Ljava/lang/String;[I)V
    .locals 3

    .line 67
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const-string v1, "grain_iso"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v0

    invoke-virtual {p0, p2, v0}, Lcom/prismraw/camera/ColorActivity;->index([II)I

    move-result v0

    new-instance v1, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda22;

    invoke-direct {v1, p0, p2}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda22;-><init>(Lcom/prismraw/camera/ColorActivity;[I)V

    const-string p2, "\u9897\u7c92 ISO"

    invoke-virtual {p0, p2, p1, v0, v1}, Lcom/prismraw/camera/ColorActivity;->choose(Ljava/lang/String;[Ljava/lang/String;ILcom/prismraw/camera/ColorActivity$Pick;)V

    return-void
.end method

.method synthetic lambda$showControls$14$com-prismraw-camera-ColorActivity(I)V
    .locals 2

    .line 68
    iput p1, p0, Lcom/prismraw/camera/ColorActivity;->layerIndex:I

    const/4 v0, 0x1

    const/4 v1, 0x0

    if-ne p1, v0, :cond_0

    const/4 p1, 0x3

    goto :goto_0

    :cond_0
    move p1, v1

    :goto_0
    iput p1, p0, Lcom/prismraw/camera/ColorActivity;->variant:I

    iput-boolean v1, p0, Lcom/prismraw/camera/ColorActivity;->replay:Z

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->scope()V

    return-void
.end method

.method synthetic lambda$showControls$15$com-prismraw-camera-ColorActivity()V
    .locals 4

    .line 68
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->layerNames:[Ljava/lang/String;

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->layerIndex:I

    new-instance v2, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda3;

    invoke-direct {v2, p0}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda3;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v3, "\u663e\u5f71\u5206\u6790"

    invoke-virtual {p0, v3, v0, v1, v2}, Lcom/prismraw/camera/ColorActivity;->choose(Ljava/lang/String;[Ljava/lang/String;ILcom/prismraw/camera/ColorActivity$Pick;)V

    return-void
.end method

.method synthetic lambda$showControls$16$com-prismraw-camera-ColorActivity(I)V
    .locals 0

    .line 68
    iput p1, p0, Lcom/prismraw/camera/ColorActivity;->variant:I

    const/4 p1, 0x0

    iput-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->replay:Z

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->scope()V

    return-void
.end method

.method synthetic lambda$showControls$17$com-prismraw-camera-ColorActivity()V
    .locals 4

    .line 68
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->variants:[[Ljava/lang/String;

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->layerIndex:I

    aget-object v0, v0, v1

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->variant:I

    new-instance v2, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda27;

    invoke-direct {v2, p0}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda27;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v3, "\u89c2\u5bdf\u9879"

    invoke-virtual {p0, v3, v0, v1, v2}, Lcom/prismraw/camera/ColorActivity;->choose(Ljava/lang/String;[Ljava/lang/String;ILcom/prismraw/camera/ColorActivity$Pick;)V

    return-void
.end method

.method synthetic lambda$showControls$18$com-prismraw-camera-ColorActivity()V
    .locals 2

    .line 68
    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->replay:Z

    xor-int/lit8 v0, v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->replay:Z

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    const/4 v1, 0x0

    iput-boolean v1, v0, Lcom/prismraw/camera/JtlCanvas;->compare:Z

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->compare:Landroid/widget/TextView;

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/ColorActivity;->style(Landroid/widget/TextView;Z)V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->scope()V

    return-void
.end method

.method synthetic lambda$showControls$19$com-prismraw-camera-ColorActivity(I)V
    .locals 2

    .line 69
    iput p1, p0, Lcom/prismraw/camera/ColorActivity;->edge:I

    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->quality:Landroid/widget/TextView;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->edge:I

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " px"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    const/4 p1, 0x0

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/ColorActivity;->preview(Z)V

    return-void
.end method

.method synthetic lambda$showControls$20$com-prismraw-camera-ColorActivity()V
    .locals 3

    .line 69
    const-string v0, "pair"

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    const-string v0, "processing"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/ColorActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "jtlExportFormat"

    iget-object v2, p0, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    return-void
.end method

.method synthetic lambda$showControls$21$com-prismraw-camera-ColorActivity()V
    .locals 3

    .line 69
    const-string v0, "dng"

    iput-object v0, p0, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    const-string v0, "processing"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/prismraw/camera/ColorActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "jtlExportFormat"

    iget-object v2, p0, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    return-void
.end method

.method synthetic lambda$showControls$22$com-prismraw-camera-ColorActivity(Landroid/view/View;)V
    .locals 0

    .line 69
    const-string p1, "https://github.com/y-g-jiang/Jiangtherapee-To-Leica"

    invoke-static {p0, p1}, Lcom/prismraw/camera/JCamApplication;->open(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$showControls$23$com-prismraw-camera-ColorActivity(Landroid/content/DialogInterface;I)V
    .locals 2

    .line 70
    new-instance p1, Lorg/json/JSONObject;

    invoke-direct {p1}, Lorg/json/JSONObject;-><init>()V

    invoke-static {p0, p1}, Lcom/prismraw/camera/JtlExposure;->reset(Lcom/prismraw/camera/ColorActivity;Lorg/json/JSONObject;)V

    iput-object p1, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const/4 p1, 0x0

    move p2, p1

    :goto_0
    const/4 v0, 0x4

    if-ge p2, v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->points:[[I

    sget-object v1, Lcom/prismraw/camera/JtlCurve;->KNOTS:[I

    invoke-virtual {v1}, [I->clone()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [I

    aput-object v1, v0, p2

    add-int/lit8 p2, p2, 0x1

    goto :goto_0

    :cond_0
    const/4 p2, 0x0

    iput-object p2, p0, Lcom/prismraw/camera/ColorActivity;->curveTables:Lorg/json/JSONArray;

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/ColorActivity;->preview(Z)V

    return-void
.end method

.method synthetic lambda$showControls$24$com-prismraw-camera-ColorActivity(Landroid/view/View;)V
    .locals 2

    .line 70
    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-nez p1, :cond_0

    new-instance p1, Landroid/app/AlertDialog$Builder;

    invoke-direct {p1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v0, "\u6062\u590d\u8fd9\u5f20\u7167\u7247\u7684\u9ed8\u8ba4\u8c03\u8282\u548c\u62cd\u6444\u767d\u5e73\u8861\uff1f"

    invoke-virtual {p1, v0}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance v0, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda25;

    invoke-direct {v0, p0}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda25;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v1, "\u91cd\u7f6e"

    invoke-virtual {p1, v1, v0}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string v0, "\u53d6\u6d88"

    const/4 v1, 0x0

    invoke-virtual {p1, v0, v1}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    :cond_0
    return-void
.end method

.method number(Ljava/lang/String;I)Ljava/lang/String;
    .locals 4

    .line 62
    const-string v0, "ev"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_4

    const-string v0, "vignette"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_1

    :cond_0
    const-string v0, "temperature"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_2

    const-string v0, "tint"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_1

    goto :goto_0

    :cond_1
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "%"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    goto :goto_2

    :cond_2
    :goto_0
    if-nez p2, :cond_3

    const-string p1, "\u62cd\u6444\u767d\u5e73\u8861"

    goto :goto_2

    :cond_3
    sget-object p1, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-static {p2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p2

    filled-new-array {p2}, [Ljava/lang/Object;

    move-result-object p2

    const-string v0, "%+d"

    invoke-static {p1, v0, p2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    goto :goto_2

    :cond_4
    :goto_1
    sget-object p1, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    int-to-double v0, p2

    const-wide/high16 v2, 0x4059000000000000L    # 100.0

    div-double/2addr v0, v2

    invoke-static {v0, v1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p2

    filled-new-array {p2}, [Ljava/lang/Object;

    move-result-object p2

    const-string v0, "%+.2f EV"

    invoke-static {p1, v0, p2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    :goto_2
    return-object p1
.end method

.method public onBackPressed()V
    .locals 3

    .line 87
    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-eqz v0, :cond_0

    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v1, "\u53d6\u6d88\u5bfc\u51fa\u5e76\u79bb\u5f00\u663e\u5f71\uff1f"

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda1;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda1;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v2, "\u79bb\u5f00"

    invoke-virtual {v0, v2, v1}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    const-string v1, "\u7ee7\u7eed\u5bfc\u51fa"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    goto :goto_0

    :cond_0
    invoke-super {p0}, Landroid/app/Activity;->onBackPressed()V

    :goto_0
    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .locals 17

    .line 26
    move-object/from16 v1, p0

    move-object/from16 v2, p1

    invoke-super/range {p0 .. p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const-string v5, "source"

    invoke-virtual {v0, v5}, Landroid/content/Intent;->getParcelableExtra(Ljava/lang/String;)Landroid/os/Parcelable;

    move-result-object v0

    check-cast v0, Landroid/net/Uri;

    iput-object v0, v1, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    iget-object v0, v1, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    if-eqz v0, :cond_9

    iget-object v0, v1, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    invoke-virtual {v0}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object v0

    const-string v5, "content"

    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_6

    .line 27
    :cond_0
    const/4 v5, 0x0

    move v0, v5

    :goto_0
    const/16 v6, 0xd

    const/4 v7, 0x2

    if-ge v0, v6, :cond_1

    iget-object v6, v1, Lcom/prismraw/camera/ColorActivity;->variants:[[Ljava/lang/String;

    aget-object v6, v6, v7

    sget-object v7, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    add-int/lit8 v8, v0, 0x1

    invoke-static {v8}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v9

    filled-new-array {v9}, [Ljava/lang/Object;

    move-result-object v9

    const-string v10, "\u901a\u9053 %02d"

    invoke-static {v7, v10, v9}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v7

    aput-object v7, v6, v0

    move v0, v8

    goto :goto_0

    :cond_1
    move v0, v5

    :goto_1
    const/4 v6, 0x4

    if-ge v0, v6, :cond_2

    iget-object v6, v1, Lcom/prismraw/camera/ColorActivity;->points:[[I

    sget-object v8, Lcom/prismraw/camera/JtlCurve;->KNOTS:[I

    invoke-virtual {v8}, [I->clone()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, [I

    aput-object v8, v6, v0

    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    .line 28
    :cond_2
    invoke-static {v1, v2}, Lcom/prismraw/camera/DevelopQueue;->restoreProfile(Landroid/app/Activity;Landroid/os/Bundle;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, v1, Lcom/prismraw/camera/ColorActivity;->profile:Ljava/lang/String;

    if-nez v2, :cond_5

    :try_start_0
    iget-object v0, v1, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    invoke-static {v1, v0}, Lcom/prismraw/camera/DevelopQueue;->recipe(Landroid/content/Context;Landroid/net/Uri;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v8, "edge"

    const/16 v9, 0x400

    invoke-virtual {v0, v8, v9}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v8

    iput v8, v1, Lcom/prismraw/camera/ColorActivity;->edge:I

    const-string v8, "grade"

    invoke-virtual {v0, v8}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    if-eqz v0, :cond_3

    iput-object v0, v1, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    :cond_3
    iget-object v0, v1, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const-string v8, "curves"

    invoke-virtual {v0, v8}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    if-eqz v0, :cond_5

    move v8, v5

    :goto_2
    if-ge v8, v6, :cond_5

    move v9, v5

    :goto_3
    const/4 v10, 0x7

    if-ge v9, v10, :cond_4

    iget-object v10, v1, Lcom/prismraw/camera/ColorActivity;->points:[[I

    aget-object v10, v10, v8

    invoke-virtual {v0, v8}, Lorg/json/JSONArray;->getJSONArray(I)Lorg/json/JSONArray;

    move-result-object v11

    invoke-virtual {v11, v9}, Lorg/json/JSONArray;->getInt(I)I

    move-result v11

    aput v11, v10, v9
    :try_end_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    add-int/lit8 v9, v9, 0x1

    goto :goto_3

    :cond_4
    add-int/lit8 v8, v8, 0x1

    goto :goto_2

    :catch_0
    move-exception v0

    .line 29
    :cond_5
    if-eqz v2, :cond_7

    :try_start_1
    const-string v0, "edge"

    const/16 v3, 0x400

    invoke-virtual {v2, v0, v3}, Landroid/os/Bundle;->getInt(Ljava/lang/String;I)I

    move-result v0

    iput v0, v1, Lcom/prismraw/camera/ColorActivity;->edge:I

    const-string v0, "tab"

    invoke-virtual {v2, v0}, Landroid/os/Bundle;->getInt(Ljava/lang/String;)I

    move-result v0

    iput v0, v1, Lcom/prismraw/camera/ColorActivity;->tab:I

    new-instance v0, Lorg/json/JSONObject;

    const-string v3, "grade"

    const-string v9, "{}"

    invoke-virtual {v2, v3, v9}, Landroid/os/Bundle;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v0, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    iput-object v0, v1, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    iget-object v0, v1, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const-string v2, "curves"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    if-eqz v0, :cond_7

    move v2, v5

    :goto_4
    if-ge v2, v6, :cond_7

    move v3, v5

    :goto_5
    const/4 v9, 0x7

    if-ge v3, v9, :cond_6

    iget-object v9, v1, Lcom/prismraw/camera/ColorActivity;->points:[[I

    aget-object v9, v9, v2

    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->getJSONArray(I)Lorg/json/JSONArray;

    move-result-object v10

    invoke-virtual {v10, v3}, Lorg/json/JSONArray;->getInt(I)I

    move-result v10

    aput v10, v9, v3
    :try_end_1
    .catch Lorg/json/JSONException; {:try_start_1 .. :try_end_1} :catch_1

    add-int/lit8 v3, v3, 0x1

    goto :goto_5

    :cond_6
    add-int/lit8 v2, v2, 0x1

    goto :goto_4

    :catch_1
    move-exception v0

    .line 30
    :cond_7
    const-string v0, "processing"

    invoke-virtual {v1, v0, v5}, Lcom/prismraw/camera/ColorActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "jtlExportFormat"

    const-string v3, "pair"

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, v1, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    .line 31
    invoke-static {v1, v5}, Lcom/prismraw/camera/Ui;->window(Landroid/app/Activity;Z)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    const v2, -0x50506

    invoke-virtual {v0, v2}, Landroid/view/Window;->setStatusBarColor(I)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0, v2}, Landroid/view/Window;->setNavigationBarColor(I)V

    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setBackgroundColor(I)V

    const/16 v2, 0x10

    invoke-static {v1, v0, v2}, Lcom/prismraw/camera/Ui;->insets(Landroid/app/Activity;Landroid/view/View;I)V

    .line 32
    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v2

    new-instance v3, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda4;

    invoke-direct {v3, v1}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda4;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v6, "back"

    const-string v9, "\u8fd4\u56de\u56fe\u5e93"

    invoke-static {v1, v6, v9, v5, v3}, Lcom/prismraw/camera/Ui;->iconButton(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;ZLandroid/view/View$OnClickListener;)Landroid/view/View;

    move-result-object v3

    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v9, 0x2c

    invoke-virtual {v1, v9}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v9

    const/16 v10, 0x2e

    invoke-virtual {v1, v10}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v11

    invoke-direct {v6, v9, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v3, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const-string v3, "JTL"

    const/16 v6, 0x15

    const v9, -0xeee7d9

    invoke-static {v1, v3, v6, v9}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;

    invoke-virtual {v1, v10}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v11

    const/high16 v12, 0x3f800000    # 1.0f

    invoke-direct {v6, v5, v11, v12}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v2, v3, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const-string v3, "\u539f\u56fe\u5df2\u4fdd\u7559"

    const/16 v6, 0xc

    const v11, -0x8c8880

    invoke-static {v1, v3, v6, v11}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 33
    new-instance v2, Lcom/prismraw/camera/JtlCanvas;

    invoke-direct {v2, v1}, Lcom/prismraw/camera/JtlCanvas;-><init>(Landroid/content/Context;)V

    iput-object v2, v1, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    const v3, -0xf0f0e

    invoke-virtual {v2, v3}, Lcom/prismraw/camera/JtlCanvas;->setBackgroundColor(I)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const v13, 0x3fe66666    # 1.8f

    const/4 v14, -0x1

    invoke-direct {v3, v14, v5, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    new-instance v3, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda5;

    invoke-direct {v3, v1}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda5;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    iput-object v3, v2, Lcom/prismraw/camera/JtlCanvas;->sample:Lcom/prismraw/camera/JtlCanvas$Sample;

    .line 34
    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v2

    const-string v3, "\u6b63\u5728\u51c6\u5907\u672c\u673a\u663e\u5f71\u2026"

    invoke-static {v1, v3, v6, v11}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, v1, Lcom/prismraw/camera/ColorActivity;->status:Landroid/widget/TextView;

    iget-object v3, v1, Lcom/prismraw/camera/ColorActivity;->status:Landroid/widget/TextView;

    invoke-virtual {v3}, Landroid/widget/TextView;->setSingleLine()V

    iget-object v3, v1, Lcom/prismraw/camera/ColorActivity;->status:Landroid/widget/TextView;

    sget-object v13, Landroid/text/TextUtils$TruncateAt;->END:Landroid/text/TextUtils$TruncateAt;

    invoke-virtual {v3, v13}, Landroid/widget/TextView;->setEllipsize(Landroid/text/TextUtils$TruncateAt;)V

    iget-object v3, v1, Lcom/prismraw/camera/ColorActivity;->status:Landroid/widget/TextView;

    const/4 v13, 0x1

    invoke-virtual {v3, v13}, Landroid/widget/TextView;->setAccessibilityLiveRegion(I)V

    iget-object v3, v1, Lcom/prismraw/camera/ColorActivity;->status:Landroid/widget/TextView;

    new-instance v15, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v10, 0x1e

    invoke-virtual {v1, v10}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v13

    invoke-direct {v15, v5, v13, v12}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v2, v3, v15}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v3, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda6;

    invoke-direct {v3, v1}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda6;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v13, "\u5bf9\u7167"

    invoke-virtual {v1, v2, v13, v5, v3}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, v1, Lcom/prismraw/camera/ColorActivity;->compare:Landroid/widget/TextView;

    iget-object v3, v1, Lcom/prismraw/camera/ColorActivity;->compare:Landroid/widget/TextView;

    new-instance v13, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v15, 0x3e

    invoke-virtual {v1, v15}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v15

    const/16 v11, 0x24

    invoke-virtual {v1, v11}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v11

    invoke-direct {v13, v15, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v3, v13}, Landroid/widget/TextView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 35
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "JTL \u00b7 "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "\u751f\u52a8"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "  \u25be"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const/16 v3, 0xe

    invoke-static {v1, v2, v3, v9}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    iput-object v2, v1, Lcom/prismraw/camera/ColorActivity;->engineKey:Landroid/widget/TextView;

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->engineKey:Landroid/widget/TextView;

    const/16 v15, 0x11

    invoke-virtual {v2, v15}, Landroid/widget/TextView;->setGravity(I)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->engineKey:Landroid/widget/TextView;

    const v6, -0x111111

    const/16 v5, 0xa

    invoke-static {v1, v6, v5}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object v12

    invoke-virtual {v2, v12}, Landroid/widget/TextView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->engineKey:Landroid/widget/TextView;

    const-string v12, "\u5207\u6362\u6e32\u67d3\u5f15\u64ce\uff0cJTL"

    invoke-virtual {v2, v12}, Landroid/widget/TextView;->setContentDescription(Ljava/lang/CharSequence;)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->engineKey:Landroid/widget/TextView;

    new-instance v12, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda7;

    invoke-direct {v12, v1}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda7;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    invoke-virtual {v2, v12}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->engineKey:Landroid/widget/TextView;

    new-instance v12, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v10, 0x26

    invoke-virtual {v1, v10}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v10

    invoke-direct {v12, v14, v10}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v2, v12}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const/4 v2, 0x6

    invoke-static {v0, v2}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v2

    iput-object v2, v1, Lcom/prismraw/camera/ColorActivity;->bar:Landroid/widget/LinearLayout;

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->bar:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/ScrollView;

    invoke-direct {v2, v1}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    iput-object v2, v1, Lcom/prismraw/camera/ColorActivity;->scroll:Landroid/widget/ScrollView;

    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/Ui;->column(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v2

    iput-object v2, v1, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    const/4 v3, 0x2

    invoke-virtual {v1, v3}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v5

    invoke-virtual {v1, v3}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v3

    const/16 v6, 0xc

    invoke-virtual {v1, v6}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v6

    const/4 v7, 0x0

    invoke-virtual {v2, v5, v7, v3, v6}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->scroll:Landroid/widget/ScrollView;

    iget-object v3, v1, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v3}, Landroid/widget/ScrollView;->addView(Landroid/view/View;)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->scroll:Landroid/widget/ScrollView;

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v5, 0x3f800000    # 1.0f

    const/4 v6, -0x1

    invoke-direct {v3, v6, v7, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 38
    new-instance v2, Landroid/widget/ProgressBar;

    const/4 v3, 0x0

    const v5, 0x1010078

    invoke-direct {v2, v1, v3, v5}, Landroid/widget/ProgressBar;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    iput-object v2, v1, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    const/16 v3, 0x64

    invoke-virtual {v2, v3}, Landroid/widget/ProgressBar;->setMax(I)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    const v3, -0xd78711

    invoke-static {v3}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroid/widget/ProgressBar;->setProgressTintList(Landroid/content/res/ColorStateList;)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v5, 0x3

    invoke-virtual {v1, v5}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v5

    const/4 v6, -0x1

    invoke-direct {v3, v6, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    const/16 v3, 0x8

    invoke-virtual {v2, v3}, Landroid/widget/ProgressBar;->setVisibility(I)V

    .line 39
    const-string v2, "\u4fdd\u5b58\u6210\u7247\u65f6\u4f7f\u7528\u539f\u5c3a\u5bf8"

    const/16 v3, 0xb

    const v5, -0x8c8880

    invoke-static {v1, v2, v3, v5}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    iput-object v2, v1, Lcom/prismraw/camera/ColorActivity;->exportHint:Landroid/widget/TextView;

    const/16 v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setGravity(I)V

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v5, 0x1a

    invoke-virtual {v1, v5}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v5

    const/4 v6, -0x1

    invoke-direct {v3, v6, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v2

    new-instance v3, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda9;

    invoke-direct {v3, v1}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda9;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v5, "\u4fdd\u5b58\u6210\u7247"

    const/4 v7, 0x1

    invoke-virtual {v1, v2, v5, v7, v3}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, v1, Lcom/prismraw/camera/ColorActivity;->export:Landroid/widget/TextView;

    iget-object v3, v1, Lcom/prismraw/camera/ColorActivity;->export:Landroid/widget/TextView;

    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v7, 0x2e

    invoke-virtual {v1, v7}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v7

    invoke-direct {v5, v6, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v3, v5}, Landroid/widget/TextView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 40
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget v3, v1, Lcom/prismraw/camera/ColorActivity;->edge:I

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " px"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const/16 v3, 0xe

    const v5, -0xeee7d9

    invoke-static {v1, v2, v3, v5}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v2

    iput-object v2, v1, Lcom/prismraw/camera/ColorActivity;->quality:Landroid/widget/TextView;

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->refreshTabs()V

    invoke-static/range {p0 .. p0}, Lcom/prismraw/camera/JtlExposure;->init(Lcom/prismraw/camera/ColorActivity;)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->export:Landroid/widget/TextView;

    const/4 v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setEnabled(Z)V

    invoke-virtual {v1, v0}, Lcom/prismraw/camera/ColorActivity;->setContentView(Landroid/view/View;)V

    .line 41
    iget-object v0, v1, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    invoke-static {v2}, Lcom/prismraw/camera/GalleryThumbnails;->cached(Landroid/net/Uri;)Landroid/graphics/Bitmap;

    move-result-object v2

    iput-object v2, v0, Lcom/prismraw/camera/JtlCanvas;->source:Landroid/graphics/Bitmap;

    .line 42
    iget-object v0, v1, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-object v0, v0, Lcom/prismraw/camera/JtlCanvas;->source:Landroid/graphics/Bitmap;

    if-nez v0, :cond_8

    new-instance v0, Ljava/lang/Thread;

    new-instance v2, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda10;

    invoke-direct {v2, v1}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda10;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v3, "JCam first image"

    invoke-direct {v0, v2, v3}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 46
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 47
    :cond_8
    new-instance v0, Lcom/prismraw/camera/JtlWorker;

    iget-object v2, v1, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    iget-object v3, v1, Lcom/prismraw/camera/ColorActivity;->profile:Ljava/lang/String;

    new-instance v4, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda11;

    invoke-direct {v4, v1}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda11;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    invoke-direct {v0, v1, v2, v3, v4}, Lcom/prismraw/camera/JtlWorker;-><init>(Landroid/content/Context;Landroid/net/Uri;Ljava/lang/String;Lcom/prismraw/camera/JtlWorker$Listener;)V

    iput-object v0, v1, Lcom/prismraw/camera/ColorActivity;->worker:Lcom/prismraw/camera/JtlWorker;

    iget-object v0, v1, Lcom/prismraw/camera/ColorActivity;->worker:Lcom/prismraw/camera/JtlWorker;

    invoke-virtual {v0}, Lcom/prismraw/camera/JtlWorker;->start()V

    .line 48
    return-void

    .line 26
    :cond_9
    :goto_6
    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->finish()V

    return-void
.end method

.method protected onDestroy()V
    .locals 2

    .line 89
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->clock:Landroid/os/Handler;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacksAndMessages(Ljava/lang/Object;)V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->thumbnail:Landroid/os/CancellationSignal;

    invoke-virtual {v0}, Landroid/os/CancellationSignal;->cancel()V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->worker:Lcom/prismraw/camera/JtlWorker;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->worker:Lcom/prismraw/camera/JtlWorker;

    invoke-virtual {v0}, Lcom/prismraw/camera/JtlWorker;->close()V

    :cond_0
    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    return-void
.end method

.method protected onPause()V
    .locals 4

    .line 86
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->source:Landroid/net/Uri;

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->profile:Ljava/lang/String;

    iget v2, p0, Lcom/prismraw/camera/ColorActivity;->edge:I

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->settings()Lorg/json/JSONObject;

    move-result-object v3

    invoke-static {p0, v0, v1, v2, v3}, Lcom/prismraw/camera/DevelopQueue;->recipe(Landroid/content/Context;Landroid/net/Uri;Ljava/lang/String;ILorg/json/JSONObject;)V

    :cond_0
    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    return-void
.end method

.method protected onSaveInstanceState(Landroid/os/Bundle;)V
    .locals 2

    .line 88
    invoke-super {p0, p1}, Landroid/app/Activity;->onSaveInstanceState(Landroid/os/Bundle;)V

    const-string v0, "profile"

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->profile:Ljava/lang/String;

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "edge"

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->edge:I

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V

    const-string v0, "tab"

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->tab:I

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->settings()Lorg/json/JSONObject;

    move-result-object v0

    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "grade"

    invoke-virtual {p1, v1, v0}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method preview(Z)V
    .locals 3

    .line 72
    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->opened:Z

    if-eqz v0, :cond_2

    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-eqz v0, :cond_0

    goto :goto_1

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->clock:Landroid/os/Handler;

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->adjust:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {v0}, Lcom/prismraw/camera/JtlCanvas;->stopMasks()V

    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->rendering:Z

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->waitExact:Z

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u6b63\u5728\u663e\u5f71 \u00b7 "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\u751f\u52a8"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {p0, v0}, Lcom/prismraw/camera/JtlExposure;->status(Lcom/prismraw/camera/ColorActivity;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->worker:Lcom/prismraw/camera/JtlWorker;

    if-eqz p1, :cond_1

    const-string p1, "exact"

    goto :goto_0

    :cond_1
    const-string p1, "preview"

    :goto_0
    invoke-virtual {p0, p1}, Lcom/prismraw/camera/ColorActivity;->command(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    invoke-virtual {v0, p1}, Lcom/prismraw/camera/JtlWorker;->request(Lorg/json/JSONObject;)V

    :cond_2
    :goto_1
    return-void
.end method

.method receive(Lorg/json/JSONObject;Landroid/graphics/Bitmap;Landroid/graphics/Bitmap;)V
    .locals 8

    .line 75
    const-string v0, "event"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "id"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v1

    if-eqz v1, :cond_0

    iget v2, p0, Lcom/prismraw/camera/ColorActivity;->serial:I

    if-eq v1, v2, :cond_0

    return-void

    .line 76
    :cond_0
    const-string v1, "recovered"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_1

    invoke-static {p0, p1}, Lcom/prismraw/camera/JtlExposure;->receive(Lcom/prismraw/camera/ColorActivity;Lorg/json/JSONObject;)Z

    move-result v1

    if-eqz v1, :cond_1

    return-void

    :cond_1
    const-string v1, "source"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x1

    if-eqz v1, :cond_2

    invoke-static {p0, p1, p2}, Lcom/prismraw/camera/JtlRaster;->source(Lcom/prismraw/camera/ColorActivity;Lorg/json/JSONObject;Landroid/graphics/Bitmap;)V

    iput-boolean v4, p0, Lcom/prismraw/camera/ColorActivity;->opened:Z

    const-string p3, "iso"

    invoke-virtual {p1, p3}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result p1

    iput p1, p0, Lcom/prismraw/camera/ColorActivity;->iso:I

    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iput-object v2, p1, Lcom/prismraw/camera/JtlCanvas;->view:Landroid/graphics/Bitmap;

    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iput-object p2, p1, Lcom/prismraw/camera/JtlCanvas;->source:Landroid/graphics/Bitmap;

    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {p1}, Lcom/prismraw/camera/JtlCanvas;->invalidate()V

    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->export:Landroid/widget/TextView;

    invoke-virtual {p1, v4}, Landroid/widget/TextView;->setEnabled(Z)V

    invoke-virtual {p0, v3}, Lcom/prismraw/camera/ColorActivity;->preview(Z)V

    return-void

    .line 77
    :cond_2
    const-string v1, "refined"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_6

    iput-boolean v4, p0, Lcom/prismraw/camera/ColorActivity;->refined:Z

    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-nez p1, :cond_5

    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->rendering:Z

    if-nez p1, :cond_4

    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->clock:Landroid/os/Handler;

    iget-object p2, p0, Lcom/prismraw/camera/ColorActivity;->adjust:Ljava/lang/Runnable;

    invoke-virtual {p1, p2}, Landroid/os/Handler;->hasCallbacks(Ljava/lang/Runnable;)Z

    move-result p1

    if-eqz p1, :cond_3

    goto :goto_0

    :cond_3
    invoke-virtual {p0, v4}, Lcom/prismraw/camera/ColorActivity;->preview(Z)V

    goto :goto_1

    :cond_4
    :goto_0
    iput-boolean v4, p0, Lcom/prismraw/camera/ColorActivity;->waitExact:Z

    :cond_5
    :goto_1
    return-void

    .line 78
    :cond_6
    const-string v1, "analysis"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const-string v5, "view"

    if-nez v1, :cond_7

    invoke-virtual {v0, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_8

    :cond_7
    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iput-object p2, v1, Lcom/prismraw/camera/JtlCanvas;->view:Landroid/graphics/Bitmap;

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iput-object p3, v1, Lcom/prismraw/camera/JtlCanvas;->source:Landroid/graphics/Bitmap;

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iput-object v2, p3, Lcom/prismraw/camera/JtlCanvas;->layer:Landroid/graphics/Bitmap;

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {p3}, Lcom/prismraw/camera/JtlCanvas;->invalidate()V

    .line 79
    :cond_8
    const-string p3, "masks"

    invoke-virtual {v0, p3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    const-string v1, "motion"

    if-nez p3, :cond_9

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_b

    :cond_9
    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-boolean p3, p3, Lcom/prismraw/camera/JtlCanvas;->compare:Z

    if-nez p3, :cond_a

    if-eqz p2, :cond_a

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    const-string v6, "count"

    const/16 v7, 0x17

    invoke-virtual {p1, v6, v7}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v6

    invoke-virtual {p3, p2, v6}, Lcom/prismraw/camera/JtlCanvas;->animateMasks(Landroid/graphics/Bitmap;I)V

    :cond_a
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_b

    const-string p3, "\u663e\u5f71\u56de\u653e \u00b7 \u62d6\u52a8\u5206\u754c\u7ebf"

    invoke-virtual {p0, p3}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    .line 80
    :cond_b
    invoke-virtual {v0, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_10

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "PREVIEW profile="

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->profile:Ljava/lang/String;

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    const-string v1, " edge="

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->edge:I

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p3

    const-string v1, " bitmap="

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    if-nez p2, :cond_c

    const-string v1, "none"

    goto :goto_2

    :cond_c
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p2}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v5

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v5, "x"

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {p2}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v5

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_2
    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    const-string v1, " temperature="

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const-string v5, "temperature"

    invoke-virtual {v1, v5}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p3

    const-string v1, " tint="

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    iget-object v1, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const-string v5, "tint"

    invoke-virtual {v1, v5}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    const-string v1, "JCamJTL"

    invoke-static {v1, p3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    iput-boolean v3, p0, Lcom/prismraw/camera/ColorActivity;->rendering:Z

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {p3}, Lcom/prismraw/camera/JtlCanvas;->stopMasks()V

    const-string p3, "tables"

    invoke-virtual {p1, p3}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p3

    iput-object p3, p0, Lcom/prismraw/camera/ColorActivity;->curveTables:Lorg/json/JSONArray;

    const-string p3, "quick"

    invoke-virtual {p1, p3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p3

    if-nez p2, :cond_d

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->edge:I

    goto :goto_3

    :cond_d
    invoke-virtual {p2}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v1

    invoke-virtual {p2}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v5

    invoke-static {v1, v5}, Ljava/lang/Math;->max(II)I

    move-result v1

    :goto_3
    new-instance v5, Ljava/lang/StringBuilder;

    if-eqz p3, :cond_e

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "\u5feb\u901f\u9884\u89c8 \u00b7 "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v5, " px \u00b7 \u6b63\u5728\u7cbe\u4fee\u81f3 "

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget v5, p0, Lcom/prismraw/camera/ColorActivity;->edge:I

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v5, " px"

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    goto :goto_4

    :cond_e
    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "\u7cbe\u786e\u9884\u89c8 \u00b7 "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v5, " px \u00b7 ISO "

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget v5, p0, Lcom/prismraw/camera/ColorActivity;->iso:I

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    :goto_4
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    iget-boolean v1, p0, Lcom/prismraw/camera/ColorActivity;->waitExact:Z

    if-eqz v1, :cond_f

    if-eqz p3, :cond_f

    invoke-virtual {p0, v4}, Lcom/prismraw/camera/ColorActivity;->preview(Z)V

    goto :goto_5

    :cond_f
    iget p3, p0, Lcom/prismraw/camera/ColorActivity;->tab:I

    const/4 v1, 0x2

    if-ne p3, v1, :cond_10

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget-boolean p3, p3, Lcom/prismraw/camera/JtlCanvas;->compare:Z

    if-nez p3, :cond_10

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->scope()V

    .line 81
    :cond_10
    :goto_5
    const-string p3, "layer"

    invoke-virtual {v0, p3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    const-string v1, "text"

    if-eqz p3, :cond_11

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iput-object p2, p3, Lcom/prismraw/camera/JtlCanvas;->layer:Landroid/graphics/Bitmap;

    iget-object p2, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {p2}, Lcom/prismraw/camera/JtlCanvas;->invalidate()V

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "\u5de6 \u00b7 "

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->layerNames:[Ljava/lang/String;

    iget v5, p0, Lcom/prismraw/camera/ColorActivity;->layerIndex:I

    aget-object p3, p3, v5

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, "    \u53f3 \u00b7 \u6210\u7247"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, v1, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p0, p2}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    .line 82
    :cond_11
    const-string p2, "progress"

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_12

    const-string p2, "value"

    invoke-virtual {p1, p2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result p2

    iget-object p3, p0, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {p3, p2}, Landroid/widget/ProgressBar;->setProgress(I)V

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "\u5168\u5c3a\u5bf8\u663e\u5f71  "

    invoke-virtual {p3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, "%"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p0, p2}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    .line 83
    :cond_12
    const-string p2, "exported"

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    const-string v5, "error"

    const-string v6, "cancelled"

    if-nez p3, :cond_13

    invoke-virtual {v0, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-nez p3, :cond_13

    invoke-virtual {v0, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_17

    :cond_13
    # An older export can report its URI without resetting this editor's controls.
    const-string p3, "recovered"

    invoke-virtual {p1, p3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p3

    if-eqz p3, :owned_result

    const/4 p3, 0x0

    goto :cond_14

    :owned_result
    iget-boolean p3, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    iput-boolean v3, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    iput-boolean v3, p0, Lcom/prismraw/camera/ColorActivity;->rendering:Z

    iget-object v3, p0, Lcom/prismraw/camera/ColorActivity;->export:Landroid/widget/TextView;

    const-string v7, "\u4fdd\u5b58\u6210\u7247"

    invoke-virtual {v3, v7}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    iget-object v3, p0, Lcom/prismraw/camera/ColorActivity;->progress:Landroid/widget/ProgressBar;

    const/16 v7, 0x8

    invoke-virtual {v3, v7}, Landroid/widget/ProgressBar;->setVisibility(I)V

    if-eqz p3, :cond_14

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    .line 84
    :cond_14
    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_15

    const-string p2, "uri"

    invoke-virtual {p1, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p1

    iput-object p1, p0, Lcom/prismraw/camera/ColorActivity;->lastSaved:Landroid/net/Uri;

    const-string p1, "\u5df2\u4fdd\u5b58\u5230 Pictures/JCam/ToLeica"

    invoke-virtual {p0, p1}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    new-instance p1, Landroid/app/AlertDialog$Builder;

    invoke-direct {p1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string p2, "\u6210\u7247\u5df2\u4fdd\u5b58"

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string p2, "Pictures/JCam/ToLeica"

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string p2, "\u5b8c\u6210"

    invoke-virtual {p1, p2, v2}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance p2, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda2;

    invoke-direct {p2, p0}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda2;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v1, "\u5206\u4eab"

    invoke-virtual {p1, v1, p2}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    goto :goto_7

    .line 85
    :cond_15
    invoke-virtual {v0, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_16

    const-string p2, "\u663e\u5f71\u5931\u8d25"

    invoke-virtual {p1, v1, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    goto :goto_6

    :cond_16
    const-string p1, "\u5df2\u53d6\u6d88"

    :goto_6
    invoke-virtual {p0, p1}, Lcom/prismraw/camera/ColorActivity;->say(Ljava/lang/String;)V

    :goto_7
    if-eqz p3, :cond_17

    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->refined:Z

    if-eqz p1, :cond_17

    invoke-virtual {v0, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_17

    invoke-virtual {p0, v4}, Lcom/prismraw/camera/ColorActivity;->preview(Z)V

    :cond_17
    return-void
.end method

.method refreshTabs()V
    .locals 6

    .line 52
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->bar:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->removeAllViews()V

    const/4 v0, 0x0

    move v1, v0

    :goto_0
    iget-object v2, p0, Lcom/prismraw/camera/ColorActivity;->tabs:[Ljava/lang/String;

    array-length v2, v2

    if-ge v1, v2, :cond_1

    iget-object v2, p0, Lcom/prismraw/camera/ColorActivity;->bar:Landroid/widget/LinearLayout;

    iget-object v3, p0, Lcom/prismraw/camera/ColorActivity;->tabs:[Ljava/lang/String;

    aget-object v3, v3, v1

    iget v4, p0, Lcom/prismraw/camera/ColorActivity;->tab:I

    if-ne v4, v1, :cond_0

    const/4 v4, 0x1

    goto :goto_1

    :cond_0
    move v4, v0

    :goto_1
    new-instance v5, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda0;

    invoke-direct {v5, p0, v1}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda0;-><init>(Lcom/prismraw/camera/ColorActivity;I)V

    invoke-virtual {p0, v2, v3, v4, v5}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_1
    return-void
.end method

.method row()Landroid/widget/LinearLayout;
    .locals 2

    .line 49
    invoke-static {p0}, Lcom/prismraw/camera/Ui;->row(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    const/16 v1, 0x10

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setGravity(I)V

    return-object v0
.end method

.method say(Ljava/lang/String;)V
    .locals 1

    .line 25
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->status:Landroid/widget/TextView;

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method scope()V
    .locals 2

    .line 73
    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->opened:Z

    if-eqz v0, :cond_3

    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    if-eqz v0, :cond_0

    goto :goto_1

    :cond_0
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    const/4 v1, 0x1

    iput-boolean v1, v0, Lcom/prismraw/camera/JtlCanvas;->inspect:Z

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {v0}, Lcom/prismraw/camera/JtlCanvas;->stopMasks()V

    iget-boolean v0, p0, Lcom/prismraw/camera/ColorActivity;->rendering:Z

    if-eqz v0, :cond_1

    return-void

    :cond_1
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->worker:Lcom/prismraw/camera/JtlWorker;

    iget-boolean v1, p0, Lcom/prismraw/camera/ColorActivity;->replay:Z

    if-eqz v1, :cond_2

    const-string v1, "motion"

    goto :goto_0

    :cond_2
    const-string v1, "scope"

    :goto_0
    invoke-virtual {p0, v1}, Lcom/prismraw/camera/ColorActivity;->command(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/prismraw/camera/JtlWorker;->request(Lorg/json/JSONObject;)V

    :cond_3
    :goto_1
    return-void
.end method

.method selectTab(I)V
    .locals 3

    .line 53
    iput p1, p0, Lcom/prismraw/camera/ColorActivity;->tab:I

    const/4 p1, 0x0

    iput-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->replay:Z

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    iget v1, p0, Lcom/prismraw/camera/ColorActivity;->tab:I

    const/4 v2, 0x2

    if-ne v1, v2, :cond_0

    const/4 p1, 0x1

    :cond_0
    iput-boolean p1, v0, Lcom/prismraw/camera/JtlCanvas;->inspect:Z

    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {p1}, Lcom/prismraw/camera/JtlCanvas;->stopMasks()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->refreshTabs()V

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->showControls()V

    iget p1, p0, Lcom/prismraw/camera/ColorActivity;->tab:I

    if-ne p1, v2, :cond_1

    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->opened:Z

    if-eqz p1, :cond_1

    iget-boolean p1, p0, Lcom/prismraw/camera/ColorActivity;->rendering:Z

    if-nez p1, :cond_1

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->scope()V

    :cond_1
    iget-object p1, p0, Lcom/prismraw/camera/ColorActivity;->canvas:Lcom/prismraw/camera/JtlCanvas;

    invoke-virtual {p1}, Lcom/prismraw/camera/JtlCanvas;->invalidate()V

    return-void
.end method

.method setting(Ljava/lang/String;I)V
    .locals 1

    .line 58
    :try_start_0
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    invoke-virtual {v0, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    invoke-static {p0, p1}, Lcom/prismraw/camera/JtlExposure;->changed(Lcom/prismraw/camera/ColorActivity;Ljava/lang/String;)V
    :try_end_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    const/4 p1, 0x0

    iput-object p1, p0, Lcom/prismraw/camera/ColorActivity;->curveTables:Lorg/json/JSONArray;

    return-void

    :catch_0
    move-exception p1

    new-instance p2, Ljava/lang/IllegalArgumentException;

    invoke-direct {p2, p1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/Throwable;)V

    throw p2
.end method

.method settings()Lorg/json/JSONObject;
    .locals 2

    .line 64
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const-string v1, "curves"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->remove(Ljava/lang/String;)Ljava/lang/Object;

    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    return-object v0
.end method

.method showControls()V
    .locals 16

    .line 65
    move-object/from16 v6, p0

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->removeAllViews()V

    const/4 v0, 0x0

    iput-object v0, v6, Lcom/prismraw/camera/ColorActivity;->curve:Lcom/prismraw/camera/JtlCurve;

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->scroll:Landroid/widget/ScrollView;

    const/4 v7, 0x0

    invoke-virtual {v0, v7, v7}, Landroid/widget/ScrollView;->scrollTo(II)V

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    const/16 v8, 0x8

    invoke-static {v0, v8}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    .line 66
    iget v0, v6, Lcom/prismraw/camera/ColorActivity;->tab:I

    if-nez v0, :cond_0

    invoke-static {v6}, Lcom/prismraw/camera/JtlExposure;->add(Lcom/prismraw/camera/ColorActivity;)V

    const/16 v4, 0x12c

    const/4 v5, 0x0

    const-string v1, "ev"

    const-string v2, "\u66dd\u5149"

    const/16 v3, -0x12c

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const/16 v4, 0x64

    const-string v1, "shoulder"

    const-string v2, "\u9ad8\u5149\u538b\u7f29"

    const/4 v3, 0x0

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const-string v1, "brightness"

    const-string v2, "\u4eae\u5ea6"

    const/16 v3, -0x64

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const/16 v4, 0xc8

    const-string v1, "contrast"

    const-string v2, "\u5bf9\u6bd4\u5ea6"

    const/16 v3, -0x5f

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const/16 v4, 0x64

    const-string v1, "vignette"

    const-string v2, "\u6697\u89d2"

    const/16 v3, -0x64

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    .line 67
    :cond_0
    iget v0, v6, Lcom/prismraw/camera/ColorActivity;->tab:I

    const/16 v9, 0xf

    const v10, -0x8c8880

    const/4 v11, 0x1

    if-ne v0, v11, :cond_3

    const/16 v4, 0x64

    const/4 v5, 0x0

    const-string v1, "temperature"

    const-string v2, "\u8272\u6e29 \u00b7 \u51b7 \u2194 \u6696"

    const/16 v3, -0x64

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const-string v1, "tint"

    const-string v2, "\u8272\u8c03 \u00b7 \u7eff \u2194 \u6d0b\u7ea2"

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const-string v0, "\u767d\u5e73\u8861\u76f8\u5bf9\u62cd\u6444\u503c\u8c03\u8282\uff1b\u53cc\u9879\u5f52\u96f6\u6062\u590d\u62cd\u6444\u767d\u5e73\u8861"

    const/16 v1, 0xb

    invoke-static {v6, v0, v1, v10}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    iget-object v1, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const-string v1, "saturation"

    const-string v2, "\u9971\u548c\u5ea6"

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const-string v1, "vibrance"

    const-string v2, "\u81ea\u7136\u9971\u548c\u5ea6"

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const/16 v5, 0x1e

    const-string v1, "chroma"

    const-string v2, "\u964d\u5f69\u566a"

    const/4 v3, 0x0

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    const/16 v4, 0x8c

    const/16 v5, 0x64

    const-string v1, "grain"

    const-string v2, "M9 \u9897\u7c92"

    invoke-virtual/range {v0 .. v5}, Lcom/prismraw/camera/ColorActivity;->slider(Ljava/lang/String;Ljava/lang/String;III)V

    new-array v0, v9, [I

    fill-array-data v0, :array_0

    new-array v1, v9, [Ljava/lang/String;

    move v2, v7

    :goto_0
    if-ge v2, v9, :cond_2

    if-nez v2, :cond_1

    const-string v3, "\u8ddf\u968f\u62cd\u6444 ISO"

    goto :goto_1

    :cond_1
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "ISO "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    aget v4, v0, v2

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    :goto_1
    aput-object v3, v1, v2

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_2
    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v2

    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    const-string v4, "grain_iso"

    invoke-virtual {v3, v4, v7}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v3

    invoke-virtual {v6, v0, v3}, Lcom/prismraw/camera/ColorActivity;->index([II)I

    move-result v3

    aget-object v3, v1, v3

    new-instance v4, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda13;

    invoke-direct {v4, v6, v1, v0}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda13;-><init>(Lcom/prismraw/camera/ColorActivity;[Ljava/lang/String;[I)V

    invoke-virtual {v6, v2, v3, v7, v4}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 68
    :cond_3
    iget v0, v6, Lcom/prismraw/camera/ColorActivity;->tab:I

    const/4 v1, 0x2

    const/16 v2, 0xc

    if-ne v0, v1, :cond_6

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v0

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v4, v6, Lcom/prismraw/camera/ColorActivity;->layerNames:[Ljava/lang/String;

    iget v5, v6, Lcom/prismraw/camera/ColorActivity;->layerIndex:I

    aget-object v4, v4, v5

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " \u25be"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    new-instance v5, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda14;

    invoke-direct {v5, v6}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda14;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    invoke-virtual {v6, v0, v3, v7, v5}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->variants:[[Ljava/lang/String;

    iget v5, v6, Lcom/prismraw/camera/ColorActivity;->layerIndex:I

    aget-object v3, v3, v5

    array-length v3, v3

    if-lez v3, :cond_4

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v5, v6, Lcom/prismraw/camera/ColorActivity;->variants:[[Ljava/lang/String;

    iget v12, v6, Lcom/prismraw/camera/ColorActivity;->layerIndex:I

    aget-object v5, v5, v12

    iget v12, v6, Lcom/prismraw/camera/ColorActivity;->variant:I

    aget-object v5, v5, v12

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    new-instance v4, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda15;

    invoke-direct {v4, v6}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda15;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    invoke-virtual {v6, v0, v3, v7, v4}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    :cond_4
    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v3, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v0

    iget-boolean v3, v6, Lcom/prismraw/camera/ColorActivity;->replay:Z

    if-eqz v3, :cond_5

    const-string v3, "\u505c\u6b62\u663e\u5f71\u56de\u653e"

    goto :goto_2

    :cond_5
    const-string v3, "\u56de\u653e\u8fd9\u5f20\u7167\u7247\u7684\u663e\u5f71"

    :goto_2
    iget-boolean v4, v6, Lcom/prismraw/camera/ColorActivity;->replay:Z

    new-instance v5, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda16;

    invoke-direct {v5, v6}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda16;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    invoke-virtual {v6, v0, v3, v4, v5}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v3, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    const-string v3, "\u62d6\u52a8\u5206\u754c\u7ebf\uff0c\u5bf9\u7167\u5de6\u4fa7\u5206\u6790\u5c42\u4e0e\u53f3\u4fa7\u6210\u7247\u3002"

    invoke-static {v6, v3, v2, v10}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 69
    :cond_6
    iget v0, v6, Lcom/prismraw/camera/ColorActivity;->tab:I

    const/4 v3, 0x3

    const/16 v4, 0xd

    if-ne v0, v3, :cond_9

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    const-string v3, "\u9884\u89c8\u6e05\u6670\u5ea6"

    const v5, -0xeee7d9

    invoke-static {v6, v3, v9, v5}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v0

    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->edges:[I

    array-length v12, v3

    move v13, v7

    :goto_3
    if-ge v13, v12, :cond_8

    aget v14, v3, v13

    new-instance v15, Ljava/lang/StringBuilder;

    invoke-direct {v15}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v15, v14}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v15

    const-string v11, ""

    invoke-virtual {v15, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v11

    iget v15, v6, Lcom/prismraw/camera/ColorActivity;->edge:I

    if-ne v15, v14, :cond_7

    const/4 v15, 0x1

    goto :goto_4

    :cond_7
    move v15, v7

    :goto_4
    new-instance v8, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda17;

    invoke-direct {v8, v6, v14}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda17;-><init>(Lcom/prismraw/camera/ColorActivity;I)V

    invoke-virtual {v6, v0, v11, v15, v8}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    add-int/lit8 v13, v13, 0x1

    const/16 v8, 0x8

    const/4 v11, 0x1

    goto :goto_3

    :cond_8
    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v3, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    const-string v3, "\u9884\u89c8\u957f\u8fb9 \u00b7 \u4fdd\u5b58\u6210\u7247\u65f6\u4f7f\u7528\u539f\u5c3a\u5bf8"

    invoke-static {v6, v3, v2, v10}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    const/16 v3, 0x10

    invoke-static {v0, v3}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    const-string v3, "\u4fdd\u5b58\u683c\u5f0f"

    invoke-static {v6, v3, v9, v5}, Lcom/prismraw/camera/Ui;->title(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v3

    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    invoke-virtual/range {p0 .. p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v0

    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    const-string v5, "pair"

    invoke-virtual {v3, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    new-instance v5, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda18;

    invoke-direct {v5, v6}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda18;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v8, "16 \u4f4d TIFF + JPEG"

    invoke-virtual {v6, v0, v8, v3, v5}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->exportFormat:Ljava/lang/String;

    const-string v5, "dng"

    invoke-virtual {v3, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    new-instance v5, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda19;

    invoke-direct {v5, v6}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda19;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    const-string v8, "10 \u4f4d Linear DNG"

    invoke-virtual {v6, v0, v8, v3, v5}, Lcom/prismraw/camera/ColorActivity;->chip(Landroid/widget/LinearLayout;Ljava/lang/String;ZLjava/lang/Runnable;)Landroid/widget/TextView;

    iget-object v3, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v3, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    const-string v0, "Jiangtherapee-to-Leica \u2197"

    const v3, -0xd78711

    invoke-static {v6, v0, v4, v3}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    const/16 v3, 0x14

    invoke-virtual {v6, v3}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v3

    invoke-virtual {v6, v2}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v2

    invoke-virtual {v0, v7, v3, v7, v2}, Landroid/widget/TextView;->setPadding(IIII)V

    new-instance v2, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda20;

    invoke-direct {v2, v6}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda20;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    iget-object v2, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 70
    :cond_9
    iget v0, v6, Lcom/prismraw/camera/ColorActivity;->tab:I

    if-ge v0, v1, :cond_a

    iget-object v0, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    const/16 v1, 0x8

    invoke-static {v0, v1}, Lcom/prismraw/camera/Ui;->gap(Landroid/widget/LinearLayout;I)V

    const-string v0, "\u91cd\u7f6e\u5168\u90e8\u8c03\u8282"

    invoke-static {v6, v0, v4, v10}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v0

    const/16 v1, 0x11

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setGravity(I)V

    new-instance v1, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda21;

    invoke-direct {v1, v6}, Lcom/prismraw/camera/ColorActivity$$ExternalSyntheticLambda21;-><init>(Lcom/prismraw/camera/ColorActivity;)V

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    iget-object v1, v6, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v3, 0x2a

    invoke-virtual {v6, v3}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result v3

    const/4 v4, -0x1

    invoke-direct {v2, v4, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v1, v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    :cond_a
    return-void

    nop

    :array_0
    .array-data 4
        0x0
        0x50
        0xa0
        0xc8
        0xfa
        0x140
        0x190
        0x1f4
        0x280
        0x320
        0x3e8
        0x4e2
        0x640
        0x7d0
        0x9c4
    .end array-data
.end method

.method slider(Ljava/lang/String;Ljava/lang/String;III)V
    .locals 6

    .line 59
    iget-object v0, p0, Lcom/prismraw/camera/ColorActivity;->grade:Lorg/json/JSONObject;

    invoke-virtual {v0, p1, p5}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result p5

    invoke-virtual {p0}, Lcom/prismraw/camera/ColorActivity;->row()Landroid/widget/LinearLayout;

    move-result-object v0

    const/16 v1, 0xe

    const v2, -0xeee7d9

    invoke-static {p0, p2, v1, v2}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v3, -0x2

    const/high16 v4, 0x3f800000    # 1.0f

    const/4 v5, 0x0

    invoke-direct {v2, v5, v3, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-virtual {p0, p1, p5}, Lcom/prismraw/camera/ColorActivity;->number(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0xd

    const v3, -0x8c8880

    invoke-static {p0, v1, v2, v3}, Lcom/prismraw/camera/Ui;->text(Landroid/content/Context;Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    iget-object v2, p0, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 60
    new-instance v0, Landroid/widget/SeekBar;

    invoke-direct {v0, p0}, Landroid/widget/SeekBar;-><init>(Landroid/content/Context;)V

    invoke-virtual {v0, p2}, Landroid/widget/SeekBar;->setContentDescription(Ljava/lang/CharSequence;)V

    sub-int/2addr p4, p3

    invoke-virtual {v0, p4}, Landroid/widget/SeekBar;->setMax(I)V

    sub-int/2addr p5, p3

    invoke-virtual {v0, p5}, Landroid/widget/SeekBar;->setProgress(I)V

    const p2, -0xd78711

    invoke-static {p2}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object p4

    invoke-virtual {v0, p4}, Landroid/widget/SeekBar;->setProgressTintList(Landroid/content/res/ColorStateList;)V

    invoke-static {p2}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object p2

    invoke-virtual {v0, p2}, Landroid/widget/SeekBar;->setThumbTintList(Landroid/content/res/ColorStateList;)V

    iget-boolean p2, p0, Lcom/prismraw/camera/ColorActivity;->exporting:Z

    xor-int/lit8 p2, p2, 0x1

    invoke-virtual {v0, p2}, Landroid/widget/SeekBar;->setEnabled(Z)V

    iget-object p2, p0, Lcom/prismraw/camera/ColorActivity;->panel:Landroid/widget/LinearLayout;

    new-instance p4, Landroid/widget/LinearLayout$LayoutParams;

    const/16 p5, 0x20

    invoke-virtual {p0, p5}, Lcom/prismraw/camera/ColorActivity;->dp(I)I

    move-result p5

    const/4 v2, -0x1

    invoke-direct {p4, v2, p5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p2, v0, p4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 61
    new-instance p2, Lcom/prismraw/camera/ColorActivity$1;

    invoke-direct {p2, p0, p1, p3, v1}, Lcom/prismraw/camera/ColorActivity$1;-><init>(Lcom/prismraw/camera/ColorActivity;Ljava/lang/String;ILandroid/widget/TextView;)V

    invoke-virtual {v0, p2}, Landroid/widget/SeekBar;->setOnSeekBarChangeListener(Landroid/widget/SeekBar$OnSeekBarChangeListener;)V

    invoke-static {p0, p1, v0, v1}, Lcom/prismraw/camera/JtlExposure;->bind(Lcom/prismraw/camera/ColorActivity;Ljava/lang/String;Landroid/widget/SeekBar;Landroid/widget/TextView;)V

    return-void
.end method

.method style(Landroid/widget/TextView;Z)V
    .locals 1

    .line 51
    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setSelected(Z)V

    if-eqz p2, :cond_0

    const v0, -0x50712

    goto :goto_0

    :cond_0
    const v0, -0xeee7d9

    :goto_0
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setTextColor(I)V

    if-eqz p2, :cond_1

    const p2, -0xd78711

    goto :goto_1

    :cond_1
    const p2, -0x111111

    :goto_1
    const/16 v0, 0xa

    invoke-static {p0, p2, v0}, Lcom/prismraw/camera/Ui;->ripple(Landroid/content/Context;II)Landroid/graphics/drawable/Drawable;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    return-void
.end method
