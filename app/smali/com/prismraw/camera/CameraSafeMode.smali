.class final Lcom/prismraw/camera/CameraSafeMode;
.super Ljava/lang/Object;
.source "CameraSafeMode.java"


# static fields
.field static final ENABLED:Ljava/lang/String; = "safeModeLensEnumeration"

.field private static final ENTER:I = 0x2

.field private static final LAST_LAUNCH:Ljava/lang/String; = "lastNormalCameraLaunchElapsed"

.field private static final LAST_LAUNCH_WALL_TIME:Ljava/lang/String; = "lastNormalCameraLaunchWallTime"

.field private static final NORMAL:I = 0x0

.field private static final OFFER:I = 0x1

.field private static final PROCESS:Ljava/lang/String;

.field private static final SAVED_ACTION:Ljava/lang/String; = "cameraLaunchAction"

.field private static final SAVED_PROCESS:Ljava/lang/String; = "cameraLaunchProcess"


# instance fields
.field private action:I

.field private final activity:Landroid/app/Activity;

.field private final handler:Landroid/os/Handler;


# direct methods
.method public static synthetic $r8$lambda$6qk9P1fcXfjG9Pij9MPicjbef1U(Lcom/prismraw/camera/CameraSafeMode;)V
    .locals 0

    invoke-direct {p0}, Lcom/prismraw/camera/CameraSafeMode;->restart()V

    return-void
.end method

.method static constructor <clinit>()V
    .locals 1

    .line 30
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/prismraw/camera/CameraSafeMode;->PROCESS:Ljava/lang/String;

    return-void
.end method

.method private constructor <init>(Landroid/app/Activity;I)V
    .locals 2

    .line 39
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 36
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->handler:Landroid/os/Handler;

    .line 40
    iput-object p1, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    .line 41
    iput p2, p0, Lcom/prismraw/camera/CameraSafeMode;->action:I

    .line 42
    return-void
.end method

.method static discover(ZLandroid/hardware/camera2/CameraManager;Lorg/json/JSONArray;)Ljava/util/ArrayList;
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(Z",
            "Landroid/hardware/camera2/CameraManager;",
            "Lorg/json/JSONArray;",
            ")",
            "Ljava/util/ArrayList<",
            "*>;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 54
    if-eqz p0, :cond_0

    invoke-static {p1, p2}, Lcom/prismraw/camera/CameraCatalog73;->discover(Landroid/hardware/camera2/CameraManager;Lorg/json/JSONArray;)Ljava/util/ArrayList;

    move-result-object p0

    return-object p0

    .line 56
    :cond_0
    :try_start_0
    invoke-static {p1, p2}, Lcom/prismraw/camera/CameraCatalog;->discover(Landroid/hardware/camera2/CameraManager;Lorg/json/JSONArray;)Ljava/util/ArrayList;

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    .line 57
    :catch_0
    move-exception p0

    .line 58
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string p2, "Camera discovery failed"

    invoke-direct {p1, p2, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p1
.end method

.method private dp(I)I
    .locals 1

    .line 181
    int-to-float p1, p1

    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    iget v0, v0, Landroid/util/DisplayMetrics;->density:F

    mul-float/2addr p1, v0

    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p1

    return p1
.end method

.method static enabled(Landroid/content/Context;)Z
    .locals 0

    .line 45
    invoke-static {p0}, Lcom/prismraw/camera/CameraSafeMode;->preferences(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object p0

    invoke-static {p0}, Lcom/prismraw/camera/CameraSafeMode;->enabled(Landroid/content/SharedPreferences;)Z

    move-result p0

    return p0
.end method

.method static enabled(Landroid/content/SharedPreferences;)Z
    .locals 2

    .line 49
    const-string v0, "safeModeLensEnumeration"

    const/4 v1, 0x0

    invoke-interface {p0, v0, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result p0

    return p0
.end method

.method private enterSafeMode()V
    .locals 8

    .line 134
    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-static {v0}, Lcom/prismraw/camera/CameraSafeMode;->preferences(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 135
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v2, "safeModeLensEnumeration"

    const/4 v3, 0x1

    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v4, "lastNormalCameraLaunchElapsed"

    invoke-interface {v1, v4}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    .line 136
    const-string v4, "lastNormalCameraLaunchWallTime"

    invoke-interface {v1, v4}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v1

    const/4 v4, 0x0

    if-nez v1, :cond_0

    .line 137
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0, v2, v4}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 138
    iput v3, p0, Lcom/prismraw/camera/CameraSafeMode;->action:I

    .line 139
    invoke-direct {p0}, Lcom/prismraw/camera/CameraSafeMode;->showChoice()V

    .line 140
    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    const-string v1, "\u5b89\u5168\u6a21\u5f0f\u8bbe\u7f6e\u4fdd\u5b58\u5931\u8d25\uff0c\u8bf7\u91cd\u8bd5"

    invoke-static {v0, v1, v3}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    .line 141
    return-void

    .line 143
    :cond_0
    const/4 v0, 0x2

    iput v0, p0, Lcom/prismraw/camera/CameraSafeMode;->action:I

    .line 144
    invoke-direct {p0}, Lcom/prismraw/camera/CameraSafeMode;->screen()Landroid/widget/FrameLayout;

    move-result-object v0

    .line 145
    new-instance v1, Landroid/widget/LinearLayout;

    iget-object v2, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-direct {v1, v2}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 146
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 147
    const/16 v2, 0x11

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 148
    new-instance v3, Landroid/widget/ProgressBar;

    iget-object v5, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-direct {v3, v5}, Landroid/widget/ProgressBar;-><init>(Landroid/content/Context;)V

    const/16 v5, 0x28

    invoke-direct {p0, v5}, Lcom/prismraw/camera/CameraSafeMode;->dp(I)I

    move-result v6

    invoke-direct {p0, v5}, Lcom/prismraw/camera/CameraSafeMode;->dp(I)I

    move-result v5

    invoke-virtual {v1, v3, v6, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;II)V

    .line 149
    new-instance v3, Landroid/widget/TextView;

    iget-object v5, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-direct {v3, v5}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 150
    const-string v5, "\u6b63\u5728\u8fdb\u5165\u5b89\u5168\u6a21\u5f0f\u2026"

    invoke-virtual {v3, v5}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 151
    const v5, -0xa0a0b

    invoke-virtual {v3, v5}, Landroid/widget/TextView;->setTextColor(I)V

    .line 152
    const/high16 v5, 0x41880000    # 17.0f

    invoke-virtual {v3, v5}, Landroid/widget/TextView;->setTextSize(F)V

    .line 153
    const/16 v5, 0x14

    invoke-direct {p0, v5}, Lcom/prismraw/camera/CameraSafeMode;->dp(I)I

    move-result v6

    const/16 v7, 0xe

    invoke-direct {p0, v7}, Lcom/prismraw/camera/CameraSafeMode;->dp(I)I

    move-result v7

    invoke-direct {p0, v5}, Lcom/prismraw/camera/CameraSafeMode;->dp(I)I

    move-result v5

    invoke-virtual {v3, v6, v7, v5, v4}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 154
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 155
    new-instance v3, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v4, -0x2

    invoke-direct {v3, v4, v4, v2}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    invoke-virtual {v0, v1, v3}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 157
    iget-object v1, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-virtual {v1, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    .line 158
    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->handler:Landroid/os/Handler;

    new-instance v1, Lcom/prismraw/camera/CameraSafeMode$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0}, Lcom/prismraw/camera/CameraSafeMode$$ExternalSyntheticLambda2;-><init>(Lcom/prismraw/camera/CameraSafeMode;)V

    const-wide/16 v2, 0x352

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 159
    return-void
.end method

.method static synthetic lambda$screen$2(Landroid/view/View;Landroid/view/WindowInsets;)Landroid/view/WindowInsets;
    .locals 4

    .line 173
    invoke-virtual {p1}, Landroid/view/WindowInsets;->getSystemWindowInsetLeft()I

    move-result v0

    invoke-virtual {p1}, Landroid/view/WindowInsets;->getSystemWindowInsetTop()I

    move-result v1

    .line 174
    invoke-virtual {p1}, Landroid/view/WindowInsets;->getSystemWindowInsetRight()I

    move-result v2

    invoke-virtual {p1}, Landroid/view/WindowInsets;->getSystemWindowInsetBottom()I

    move-result v3

    .line 173
    invoke-virtual {p0, v0, v1, v2, v3}, Landroid/view/View;->setPadding(IIII)V

    .line 175
    return-object p1
.end method

.method static launchAction(JJ)I
    .locals 2

    .line 87
    const-wide/16 v0, 0x0

    cmp-long v0, p2, v0

    const/4 v1, 0x0

    if-ltz v0, :cond_3

    cmp-long v0, p0, p2

    if-gez v0, :cond_0

    goto :goto_0

    .line 88
    :cond_0
    sub-long/2addr p0, p2

    .line 89
    const-wide/16 p2, 0x1388

    cmp-long p2, p0, p2

    if-gtz p2, :cond_1

    const/4 p0, 0x2

    return p0

    .line 90
    :cond_1
    const-wide/32 p2, 0xea60

    cmp-long p0, p0, p2

    if-gtz p0, :cond_2

    const/4 p0, 0x1

    return p0

    .line 91
    :cond_2
    return v1

    .line 87
    :cond_3
    :goto_0
    return v1
.end method

.method private static preferences(Landroid/content/Context;)Landroid/content/SharedPreferences;
    .locals 2

    .line 185
    const-string v0, "preferences"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    return-object p0
.end method

.method static prepare(Landroid/app/Activity;Landroid/os/Bundle;)Lcom/prismraw/camera/CameraSafeMode;
    .locals 13

    .line 63
    invoke-static {p0}, Lcom/prismraw/camera/CameraSafeMode;->preferences(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 65
    const/4 v1, 0x0

    const/4 v2, 0x0

    if-eqz p1, :cond_1

    sget-object v3, Lcom/prismraw/camera/CameraSafeMode;->PROCESS:Ljava/lang/String;

    const-string v4, "cameraLaunchProcess"

    invoke-virtual {p1, v4}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    .line 66
    const-string v0, "cameraLaunchAction"

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->getInt(Ljava/lang/String;I)I

    move-result p1

    .line 67
    if-nez p1, :cond_0

    goto :goto_0

    :cond_0
    invoke-static {p0, p1}, Lcom/prismraw/camera/CameraSafeMode;->show(Landroid/app/Activity;I)Lcom/prismraw/camera/CameraSafeMode;

    move-result-object v2

    :goto_0
    return-object v2

    .line 69
    :cond_1
    invoke-virtual {p0}, Landroid/app/Activity;->getIntent()Landroid/content/Intent;

    move-result-object p1

    .line 70
    invoke-static {v0}, Lcom/prismraw/camera/CameraSafeMode;->enabled(Landroid/content/SharedPreferences;)Z

    move-result v3

    if-nez v3, :cond_5

    if-eqz p1, :cond_5

    .line 71
    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object v3

    const-string v4, "android.intent.action.MAIN"

    invoke-virtual {v4, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_5

    .line 72
    const-string v3, "android.intent.category.LAUNCHER"

    invoke-virtual {p1, v3}, Landroid/content/Intent;->hasCategory(Ljava/lang/String;)Z

    move-result p1

    if-nez p1, :cond_2

    goto :goto_3

    .line 74
    :cond_2
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    .line 75
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5

    .line 76
    const-string p1, "lastNormalCameraLaunchWallTime"

    const-wide/16 v7, 0x0

    invoke-interface {v0, p1, v7, v8}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v9

    sub-long v9, v5, v9

    .line 78
    cmp-long v7, v9, v7

    const-string v8, "lastNormalCameraLaunchElapsed"

    if-ltz v7, :cond_3

    const-wide/32 v11, 0xea60

    cmp-long v7, v9, v11

    if-gtz v7, :cond_3

    .line 79
    const-wide/16 v9, -0x1

    invoke-interface {v0, v8, v9, v10}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v9

    invoke-static {v3, v4, v9, v10}, Lcom/prismraw/camera/CameraSafeMode;->launchAction(JJ)I

    move-result v1

    # A verified flash launch followed by an OS-confirmed clean exit is not
    # a startup failure. Keep ENTER and the ordinary recovery policy intact.
    invoke-static {p0, v1, v9, v10}, Lcom/prismraw/camera/FlashPanel;->recovery(Landroid/app/Activity;IJ)I
    move-result v1

    goto :goto_1

    :cond_3
    nop

    .line 81
    :goto_1
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0, v8, v3, v4}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 82
    invoke-interface {v0, p1, v5, v6}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    .line 83
    if-nez v1, :cond_4

    goto :goto_2

    :cond_4
    invoke-static {p0, v1}, Lcom/prismraw/camera/CameraSafeMode;->show(Landroid/app/Activity;I)Lcom/prismraw/camera/CameraSafeMode;

    move-result-object v2

    :goto_2
    return-object v2

    .line 72
    :cond_5
    :goto_3
    return-object v2
.end method

.method private restart()V
    .locals 1

    .line 162
    iget v0, p0, Lcom/prismraw/camera/CameraSafeMode;->action:I

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 163
    :cond_0
    const/4 v0, 0x0

    iput v0, p0, Lcom/prismraw/camera/CameraSafeMode;->action:I

    .line 164
    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->recreate()V

    .line 165
    return-void

    .line 162
    :cond_1
    :goto_0
    return-void
.end method

.method static save(Landroid/os/Bundle;Lcom/prismraw/camera/CameraSafeMode;)V
    .locals 2

    .line 95
    const-string v0, "cameraLaunchProcess"

    sget-object v1, Lcom/prismraw/camera/CameraSafeMode;->PROCESS:Ljava/lang/String;

    invoke-virtual {p0, v0, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    .line 96
    if-nez p1, :cond_0

    const/4 p1, 0x0

    goto :goto_0

    :cond_0
    iget p1, p1, Lcom/prismraw/camera/CameraSafeMode;->action:I

    :goto_0
    const-string v0, "cameraLaunchAction"

    invoke-virtual {p0, v0, p1}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V

    .line 97
    return-void
.end method

.method private screen()Landroid/widget/FrameLayout;
    .locals 3

    .line 168
    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v0

    const v1, -0xeeeeef

    invoke-virtual {v0, v1}, Landroid/view/Window;->setStatusBarColor(I)V

    .line 169
    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0, v1}, Landroid/view/Window;->setNavigationBarColor(I)V

    .line 170
    new-instance v0, Landroid/widget/FrameLayout;

    iget-object v2, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-direct {v0, v2}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    .line 171
    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setBackgroundColor(I)V

    .line 172
    new-instance v1, Lcom/prismraw/camera/CameraSafeMode$$ExternalSyntheticLambda3;

    invoke-direct {v1}, Lcom/prismraw/camera/CameraSafeMode$$ExternalSyntheticLambda3;-><init>()V

    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->setOnApplyWindowInsetsListener(Landroid/view/View$OnApplyWindowInsetsListener;)V

    .line 177
    return-object v0
.end method

.method private static show(Landroid/app/Activity;I)Lcom/prismraw/camera/CameraSafeMode;
    .locals 1

    .line 104
    new-instance v0, Lcom/prismraw/camera/CameraSafeMode;

    invoke-direct {v0, p0, p1}, Lcom/prismraw/camera/CameraSafeMode;-><init>(Landroid/app/Activity;I)V

    .line 105
    const/4 p0, 0x2

    if-ne p1, p0, :cond_0

    .line 106
    invoke-direct {v0}, Lcom/prismraw/camera/CameraSafeMode;->enterSafeMode()V

    goto :goto_0

    .line 108
    :cond_0
    invoke-direct {v0}, Lcom/prismraw/camera/CameraSafeMode;->showChoice()V

    .line 110
    :goto_0
    return-object v0
.end method

.method private showChoice()V
    .locals 5

    .line 114
    invoke-direct {p0}, Lcom/prismraw/camera/CameraSafeMode;->screen()Landroid/widget/FrameLayout;

    move-result-object v0

    .line 115
    new-instance v1, Landroid/widget/LinearLayout;

    iget-object v2, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-direct {v1, v2}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 116
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 117
    new-instance v2, Landroid/widget/Button;

    iget-object v3, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-direct {v2, v3}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 118
    const-string v3, "\u7ee7\u7eed\u6b63\u5e38\u542f\u52a8"

    invoke-virtual {v2, v3}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 119
    new-instance v3, Lcom/prismraw/camera/CameraSafeMode$$ExternalSyntheticLambda0;

    invoke-direct {v3, p0}, Lcom/prismraw/camera/CameraSafeMode$$ExternalSyntheticLambda0;-><init>(Lcom/prismraw/camera/CameraSafeMode;)V

    invoke-virtual {v2, v3}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 120
    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 121
    new-instance v2, Landroid/widget/Button;

    iget-object v3, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-direct {v2, v3}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 122
    const-string v3, "\u8fdb\u5b89\u5168\u6a21\u5f0f"

    invoke-virtual {v2, v3}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 123
    new-instance v3, Lcom/prismraw/camera/CameraSafeMode$$ExternalSyntheticLambda1;

    invoke-direct {v3, p0}, Lcom/prismraw/camera/CameraSafeMode$$ExternalSyntheticLambda1;-><init>(Lcom/prismraw/camera/CameraSafeMode;)V

    invoke-virtual {v2, v3}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 124
    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 125
    new-instance v2, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v3, -0x2

    const/16 v4, 0x53

    invoke-direct {v2, v3, v3, v4}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    .line 127
    const/16 v3, 0x10

    invoke-direct {p0, v3}, Lcom/prismraw/camera/CameraSafeMode;->dp(I)I

    move-result v4

    iput v4, v2, Landroid/widget/FrameLayout$LayoutParams;->leftMargin:I

    .line 128
    invoke-direct {p0, v3}, Lcom/prismraw/camera/CameraSafeMode;->dp(I)I

    move-result v3

    iput v3, v2, Landroid/widget/FrameLayout$LayoutParams;->bottomMargin:I

    .line 129
    invoke-virtual {v0, v1, v2}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 130
    iget-object v1, p0, Lcom/prismraw/camera/CameraSafeMode;->activity:Landroid/app/Activity;

    invoke-virtual {v1, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    .line 131
    return-void
.end method


# virtual methods
.method destroy()V
    .locals 2

    .line 100
    iget-object v0, p0, Lcom/prismraw/camera/CameraSafeMode;->handler:Landroid/os/Handler;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacksAndMessages(Ljava/lang/Object;)V

    .line 101
    return-void
.end method

.method synthetic lambda$showChoice$0$com-prismraw-camera-CameraSafeMode(Landroid/view/View;)V
    .locals 0

    .line 119
    invoke-direct {p0}, Lcom/prismraw/camera/CameraSafeMode;->restart()V

    return-void
.end method

.method synthetic lambda$showChoice$1$com-prismraw-camera-CameraSafeMode(Landroid/view/View;)V
    .locals 0

    .line 123
    invoke-direct {p0}, Lcom/prismraw/camera/CameraSafeMode;->enterSafeMode()V

    return-void
.end method
