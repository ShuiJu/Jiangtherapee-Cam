# JCAM

基于 [y-g-jiang/Jiangtherapee-Cam](https://github.com/y-g-jiang/Jiangtherapee-Cam) 上游 `main` 分支 **`v11.3`**（提交 **`05d54f0`**，`05d54f038731e1a9a66122ddec47283c2962dfea`，原版 JCam 11.3 / `versionCode 83`，原版 APK SHA-256 `21af2d0e9b127c621ba55b81931ef544138d707f6920ed68c7877998fbe797cc`）分叉改造的个人维护版本。

- **最新发行**：[JCAM v0.2.1 Release](https://github.com/ShuiJu/Jiangtherapee-Cam/releases/tag/v0.2.1)（Android 10+ ARM64，`versionName = "0.2.1"`，`versionCode = 86`，包名保留 `com.jcam.camera.beta`）
- **APK 校验**：`JCAM-0.2.1.apk`（`573,750,892` 字节），SHA-256 `8693c987c9f93d6cd85c03c233ddfdb3b106d7e1be68ac2f2ecc71e197ba73cb`（开发签名；同签名版本可覆盖安装保留数据，首次从上游原版迁移请先备份）
- **主要测试机型**：Sony Xperia XQ-CQ72（Android 14 / API 34，8 GB RAM，120 Hz，17 / 25 / 62 mm）、Nubia Z70S Ultra / NX737J（Android 16 / API 36，15.5 GB RAM，144 Hz，SM8750，13 / 36 / 74 mm）。其他机型按运行时能力自动探测，不设硬编码机型白名单。

仓库只存放源码、测试与文档；模型权重、设备推理缓存和签名私钥不随仓库分发。

## 致谢与上游溯源

本分支的相机客户端、N7/Nano、Night、JTL、M9 以及早期 PR #3 相关功能设计均源于原作者 **[y-g-jiang](https://github.com/y-g-jiang/Jiangtherapee-Cam)**，仓库原有目录结构与组件声明均予保留。

## 0.2.1 修复与改进

- **修复锁定 ISO / 高光保护 / 外部引闪下的校准与滤镜快照**：在 `RawTransaction.single()` 与 `FlashCapture.publish()` 补齐 `CaptureColor.snapshot()`，确保锁定 ISO、高光优先、严格高光保护及外部引闪单帧拍摄时，镜头色彩校准 / XMP 预设与「直出 JPEG 滤镜」开关均正常生效。
- **新增「真实曝光」开关（默认关闭）**：开启时取消单帧 `A` 模式 `1/f` 安全快门上限并关闭预览数码增益（HAL 在 `AE_MODE_ON` 下无视 `boost=100` 时自动切入软件 `A` 测光，Nubia 74 mm 预览/成片曝光比 `2.22× -> 0.9724×`）；关闭时保留 `1/f` 安全快门防糊，并对直出 JPEG 自动补回欠曝亮度（RAW DNG 逐字节不动）：
  - `s5m2x` 先由 `captureMeter` 补光再仅补差值 `residualEv`（Nubia 74 mm `77.84 -> 101.06`，`p99=229.0`）；
  - 光谱胶片（`Portra 400` 等）在 `filmInput` 线性 ProPhoto 矩阵乘以 `2^boostEv`（`41.75 -> 103.12`，`p99=213.0`）；
  - 绿色黑白叠加至 `recipe.exposureEv`。

## 命名与入口清理（0.2）

- 应用显示名规范为 **`JCAM`**，`versionName` 升至 `0.2`，`versionCode` 升至 `85`。
- 移除启动时的 `jcam-update.json` 联网升级检测与弹窗（保留 `KMP_AFFINITY=disabled` 运行时保护）。
- 移除应用内 `QQ 1025168246` / QQ 群提示与 `Support Me` 赞助弹窗和外链；底部栏改为 `JCAM 0.2` 与 `GitHub` 仓库入口，应用内项目链接统一指向 [`https://github.com/ShuiJu/Jiangtherapee-Cam`](https://github.com/ShuiJu/Jiangtherapee-Cam)。
- 隐私说明改为“不主动联网检测更新。项目仓库链接会在你点选后打开。”

## 特性变动与新功能支持

- **色卡与 XMP 色彩校准 + 直出 JPEG 滤镜**
  - 兼容 **`Datacolor SpyderCheckr Photo 48`**、**`Original 48`**、**`24`**、**`X-Rite Passport 24`** 四种标准色卡，支持机内拍卡或从系统文件选择器导入外部 DNG 四角定位求解，按镜头独立持久化。
  - 实拍 `JCam_20261231_211235_206.dng` 求解后，`ΔE76` 均值在 Xperia 上从 `8.8` 降到 `1.9`，在 Nubia 上从 `8.8` 降到 `2.0`；主机留一交叉验证从 `9.08` 降到 `2.36`（降幅 `74%`）。
  - 支持通过 `ACTION_OPEN_DOCUMENT` 导入 Adobe `.xmp` 预设（验证 `Z70S Ultra 35mm预设.xmp` 全部 26 项数值逐字一致，冷启动保留）。
  - 直出 JPEG 可同时套用当前镜头色彩校准与所选滤镜（Nubia `Ektar 100` 实测 `Y'` 从 `112.74` 依次变为 `94.54`、`93.64`，`81.34%` 像素变化至少 5）；全部 `6/6` 张实拍 RAW DNG 传感器 CRC32 与 SHA-256 逐字节一致，像素平面保持原样。
- **60 FPS 取景与单帧 RAW ZSL 共存（双槽无缝替换）**
  - 采用 `depth=2 / maxImages=3` 的双槽替换，统一会话启动、repeating preview 与 `RawRing` 采样请求的 FPS 范围，避免未完成候选帧挤掉备用就绪帧。
  - Nubia 36 mm 全画幅无裁切时可常驻 `59.99 FPS + 10.01 RAW/s`，按快门最大断流从 `524.17 ms` 缩短到 `51.09 ms`；慢于 `16.7 ms` 自动回退 `30 FPS` 且不压短用户锁定快门。Xperia 主摄受 HAL 锁定维持 `30 FPS`。
  - 零硬编码读取 `SensorModeTable` 与 `sensor_mode_info` 自动计算裁切等效焦距：Nubia 13 mm 自动算为 `18 mm`，74 mm 自动算为 `119 mm`，开启 60 FPS 时弹窗停留 `5.001–5.008 s`（按 HOME 可提前关闭），36 mm 全画幅无提示。
- **暗光关闭曝光预览开关**
  - 手动慢快门下将 Nubia 取景从 `16.00` 提至 `59.35 FPS`、Xperia 从 `16.03` 提至 `30.00 FPS`，实拍 DNG ISO 与快门保持不变；开启时自动强制停用 ZSL。
- **纯 AF-C `0.2 s` 长按/半按确认与 `33 ms` 激进预缓存**
  - 按住屏幕快门或半按实体 `KEYCODE_FOCUS` 超过 `200 ms` 后，全程保持 `afMode=4/4 trigger=0`（不切 AF-S），高亮绿圈确认合焦并触发触觉反馈，采样间隔临时从 `100 ms` 压到 `33 ms`（约 `30 RAW/s`）。
  - 屏幕快门松手直接触发拍摄（Xperia 帧龄 `96.72 ms`、Nubia `99.45 ms`）；实体半按松开仅退出高亮与激进态、不拍摄，全按 `KEYCODE_CAMERA` 拍摄；松手立即恢复 `100 ms` 稀疏采样。
- **三档 AF-C 对焦区域模式**
  - 新增 `广域自动`（全画幅零权重，点屏设 `30%` 区域）、`中心 30%`（默认居中 `30%`，点屏移动）、`中心点`（默认居中 `12%`，点屏移动），对焦框边长按真实比例绘制，两机实测全程零 AF-S。
- **`Nano` / `Night` 就绪门槛与长按/半按 ZSL 预采集（`BurstArm`）**
  - `Nano` 与 `Night` 仅在就绪状态允许拍摄，禁止降级单帧 RAW。
  - 按住快门超过 `200 ms` 立即开始预采集并在快门环实时显示 `n/20`；悬停至 `20/20` 后松手 `0 ms` 等待直接融合，早松手无缝续采（Nubia Night `11/20` 松手后等 `466 ms`，Xperia Nano `3/20` 松手后等 `2,802 ms`）。总计 `6` 次取消均为 `0` 保存且完整释放缓冲；Night 20 帧契约与内存预检保持原样。
- **处理期间临时静默前台通知保活**
  - 接入 `ProcessingService` / `ProcessingKeepalive`：API 29–34 使用 `dataSync`（类型 `1`），API 35+ 使用 `mediaProcessing`（类型 `8192`）并支持 `onTimeout`；单帧 RAW 延后 `200 ms` 拉起避免闪烁，任务归零立即 `STOP_FOREGROUND_REMOVE` 停服消通知。
  - Xperia Nano 切到 HOME 后在后台 `88.555 s` 完成落盘，Nubia Night 20 帧 HTP 切到 HOME 后在后台 `24.467 s` 完成落盘，结束后服务与通知均自动移除。
- **继承自 0.1 的核心能力**
  - 双原生 ISO 锁定与机内校准（Nubia 36 mm OV50H `最低 ISO · 100 | 第二档 ISO · 400`）、Godox X3-C USB HID 外部引闪同步与 Auto Scan、手机闪光灯 AF-S 辅助对焦、手动快门放宽至 `min(30 s, 硬件上限)`、锁定 ISO 下开放 EV、`Night` 放开独立曝光流程拦截、单帧与多帧 LinearRaw DNG 画质升级（`jtl-1.3.2-v113-iq2`，`Black=8192` 负底座保留与中性高光阴影）、`Nano` 运动加权实验开关、`3:2`/`21:9` 裁切九宫格、超过 48 MP 的 DNG 先保存流程与 16-bit Bayer 局部检查。

## GUI 改善

- **固定全宽直角取景框（零像素位移）**：去掉圆角与左右边距吃满屏幕短边宽度；参数滑杆、对焦状态胶囊、外部引闪状态条全部浮层化，Xperia `28/28` 次检查锁定 `[0, 254, 1080, 1833]`，Nubia `30/30` 次检查锁定 `[0, 307, 1216, 2081]`。
- **静默常态与快门转圈动效**：去掉快门下方的“准备就绪 / 正在处理”文字，改为主快门外圈旋转进度弧；仅异常、拒绝与错误才弹 Toast 与系统通知。
- **齿轮设置图标与深浅双主题自动切换**：右上角设置图标改为齿轮；`ThemePalette` 让「拍摄设置」新增浅色、「偏好设置」新增深色，双双跟随系统深浅色切换；修复深色模式「存储与输出」行宽塌陷 bug（对比度 `14.14–15.68`）。
- **统一卡片与排版层级**：拍摄设置全部模块统一为 `10 dp` 圆角卡片（主快门保持唯一正圆），放大字号并建立清晰标题 / 一级标题 / 正文缩进层级，删除冗余文案。

## 性能改善

- **高刷双轴 HUD 水平仪**：跟随屏幕刷新率（Nubia `50.74 → 143.2 Hz`，传感器 `136.0 Hz`，VSYNC p50/p95 `6.912/6.912 ms`；Xperia `53.11 → 119.5 Hz`，修复取景掉 60 Hz 问题，回退阶梯 `120 → 72 → 60 Hz`），仅前台注册传感器。
- **JTL 全尺寸导出（Nubia SM8750）**：Adreno 830 + HTP（567 块）稳态 50 MP Nano 为 `32.80–32.88 s`，64 MP 长焦 `43.29–46.70 s`，Night 20 帧 HTP 为 `9.59 s`；CPU 回退路径 `170.669 s`（较旧版 `306.419 s` 缩短 `44.3%`）。
- **单帧 DNG 写入与切镜头**：异步无压缩 16-bit Bayer `SingleDng` 与 `RawSaveQueue`，普通单帧就绪/保存中位数 `277.02 / 552.29 ms`；ZSL 命中时就绪可降至 `15–42 ms`。

## 已知边界与注意事项

- **60 FPS 焦段边界**：Nubia 13 mm 与 74 mm 为保护完整 RAW 像素，拍照时回退 `[30, 30]`，仍保留约 `552.90 ms` 与 `639.82 ms`（8 黑帧）的 HAL 模式切换停顿；Xperia 主摄受 HAL 锁定仅提供 `30 FPS`。
- **内存预检契约**：Xperia（8 GB RAM）受 `NightMemoryPlan` 保护限制可能提示可用内存不足（需要 `1918.5 MiB`，可用 `1345.7 MiB`）；Nubia（15.5 GB RAM）可完整运行 Night 20 帧 HTP。
- **后台保活系统权限**：Android 13+ 拒绝通知权限或开启后台电池限制（如 `RUN_ANY_IN_BACKGROUND=ignore`）时，系统仍可能隐藏通知或限制后台进程；应用不会主动弹窗索要权限，需在系统设置中按需放开。

## 主机验证

`python -B tools/validate_dev.py --native-dir build/native --d8` 通过 **`63/63`** 个 JVM 测试程序、`370` 个 smali 类型、`33` 个 stub 类型、`243` 个 ABI 成员、D8 与 3 项原生覆盖校验，APK v3 签名通过。

## 源码与文档

- [Java 客户端与 N7](app/src/com/prismraw/camera/) · [相机与界面 Smali](app/smali/com/prismraw/camera/) · [原生处理与推理](native/) · [JTL 显影](mobile-jtl/jtl/) · [JSR-SF](mobile-jsr-sf/) · [测试](tests/)
- [开发版构建说明](docs/BUILD_DEV.md) · [外部引闪与 Auto Scan](docs/EXTERNAL_FLASH_SYNC.md) · [增强界面与控制](docs/ENHANCED_UI.md) · [运动加权](docs/MOTION_WEIGHTING.md) · [Quad-Bayer 调查](docs/QUADBAYER_HIGH_MP.md)

## 上游历史版本

- [上游 JCam 11.3 发布页（v11.3 / `05d54f0`）](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v11.3)
- [上游 JCam 10.1 发布页（v10.1）](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v10.1)
- [上游 JCam V8 / V7 / R6.4.3 / code27 等历史版本](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases)
