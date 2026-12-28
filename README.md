# Jiangtherapee Cam · JCam 11.3

[下载 JCam 11.3（夸克网盘）](https://pan.quark.cn/s/5251b1b8ca97) · [版本说明](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v11.3)

Android 10 及以上，ARM64，版本码 83。已装 11.3 的用户可通过版本码区分这次更新。

- 左上角可选单帧、JSR-Nano 和 Night。Night 使用高感验证误差最低的 601750 步模型，最长曝光时间允许比安全快门长一档。
- 首次打开会显示 Nano 重建、帧检查和 Night 的准备进度。准备期间仍可用单帧。新 Night 模型首次加载时需要重新生成加速缓存。
- JTL 支持自动曝光和加速导出，亮度在打开编辑器和重置时归零。加速失败时可回退到旧版显影。

安装包 SHA-256 为 `21af2d0e9b127c621ba55b81931ef544138d707f6920ed68c7877998fbe797cc`。GitHub 本次只发布源码和说明，安装包请从上方夸克链接下载。仓库不含模型权重、设备推理缓存或签名私钥。

## 源码

- [Java 客户端和 N7](app/src/com/prismraw/camera/) · [相机与界面 Smali](app/smali/com/prismraw/camera/) · [Android 资源](app/res/)
- [原生处理与推理](native/) · [OpenCL 内核](app/assets/n7v5/kernels.cl) · [JSR-SF](mobile-jsr-sf/) · [JTL](mobile-jtl/jtl/) · [M9](m9/)
- [发行包清单](source-manifest.json) · [组件声明](third_party/README.md) · [测试](tests/)
- [开发版构建](docs/BUILD_DEV.md) · 用兼容的 JCam 安装包一次性提取本地运行时，后续编译无需旧版 APK。

[Night 网络与导出](tools/export_night.py) · [Nano 网络](tools/reference/network.py) · [Nano 导出](tools/export_n7v5.py) · [输入输出规格](docs/model-io.json)

## 历史版本

[JCam 10.1 发布记录](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v10.1)

## JCam V8

[下载 APK](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/download/v8.0.0/JCam-V8.apk) · [更新日志与 SHA-256](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v8.0.0)

JSR N7 在 RAW 配准后估计噪声，改善长焦暗光下的曝光。点按对焦后保持锁定，手动对焦时等镜头稳定再拍摄。公开版的拍摄菜单提供单帧 DNG 和 JSR N7。

适用于 Android 10+ ARM64，版本号 8.0.0，版本码 40。

## JCam V7

[下载 APK](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/download/v7.0.0/JCam-V7.apk) · [发布说明与 SHA-256](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v7.0.0)

- 在相册点「开始 JTL 显影」，从系统文件选择器导入一张 RAW。小米 14 已验证松下 RW2 和尼康 NEF。
- 一瞬加快 RAW 色彩转换，并修复部分 Android 系统上的权限误报。

适用于 Android 10+ ARM64。内部版本为 7.0.0，版本码为 35。

## JCAMR6.4.3 · JTL 提速与一瞬兼容性更新

[下载 APK](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/download/JCAMR6.4.3/JCAMR6.4.3.apk) · [发布说明与 SHA-256](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/JCAMR6.4.3)

相机提供单帧 DNG 与 JSR N7。JSR N7 连拍 20 张并筛选清晰帧，向相册保存合成 DNG 与 JPEG。右下角滤镜库用于单帧照片，保留一瞬、JTL、绿色黑白和光谱胶片。

JSR N7 在骁龙设备优先尝试 HTP，在天玑设备优先尝试 NeuroPilot APU。重建网络与帧检查各自选择可用后端，硬件加速失败时可以回退到 CPU 推理。小米 14 已完成整图拍摄验证，天玑整机出片待验证。

JTL 加快 10 位 Linear DNG 导出，并在使用显影回放时再生成分析图。一瞬的 RAW 处理在骁龙优先使用 HTP，在天玑依次尝试 APU、GPU 和 CPU。

此预发布版适用于 Android 10+ ARM64，内部版本为 6.4.3（版本码 31）。R6.4 和 R6.4.1 用户可下载 APK 覆盖安装一次，以启用后续更新提醒。

## code27 历史版本

[下载 JSR‑SF 测试版 APK](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/download/v0.14.0-jsr-sf-bayer-code27/JCam-code27-signed.apk) · [查看 JSR‑SF 发布说明](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v0.14.0-jsr-sf-bayer-code27) · [一瞬 code27 发布页](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v0.14.0-instant-code27)

JSR‑SF 默认连拍 10 张，输出 2× Bayer DNG，保留原片的 RGGB、BGGR、GRBG 或 GBRG 排列。启用模式时，顶部菜单提示「请手持拍摄，勿使用三脚架」。倍率色差校正默认开启，高级去伪影默认关闭，开启后保留标准和去伪影两份 DNG。触摸取景画面指定对焦位置，构图线由顶部按钮控制。JSR‑SF 已在小米 14 上实测。

JSR‑SF APK SHA-256：`6ad748d4ebfc748e75ef0f798afa834ed7c7f4b1750f091730cb9c6ce844075c`。

code27 将 OffLineM9 的 RAW 前后处理接入 JCam，提供一瞬和 JTL 本地显影。原始 DNG 保留，5000K 锁定默认开启。

**兼容性**：ARM64 Android 10+，拍摄需 Camera2 RAW。完整新增 RAW 链已在小米 17 Ultra（SM8850）实测，同套 NPU 三网曾在小米 14（SM8650）验证。其他品牌及芯片尚未通过验证，非高通平台不能保证 RAW 一瞬可用；各厂家颜色与速度也不能保证一致。请阅读发布页附件 `COMPATIBILITY.md`。

17 Ultra 热运行处理保存约 3～6 秒，升级后的首次模型准备约 27 秒。预览为近似效果，原厂多帧融合/AI 降噪、动态 AI 色彩矩阵及 UltraHDR 尚未完整复现。

code27 沿用实测研究版签名，可覆盖同签名研究版。此前公开的 `0.14.0-beta` 使用另一签名，迁移前请先备份要保留的数据。

此前一瞬 code27 APK SHA-256：`778a1c839f75b7916ea0d4f3a0f4ba9652c426e85ff4d72f021293850927787e`。
