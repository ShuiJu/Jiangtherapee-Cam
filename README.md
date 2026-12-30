# JCAM-ShuiJu分支0.1

基于 [y-g-jiang/Jiangtherapee-Cam](https://github.com/y-g-jiang/Jiangtherapee-Cam) 上游 `main` 分支 **`v11.3`**（提交 **`05d54f0`**，`05d54f038731e1a9a66122ddec47283c2962dfea`，原版 JCam 11.3 / `versionCode 83`，原版 APK SHA-256 `21af2d0e9b127c621ba55b81931ef544138d707f6920ed68c7877998fbe797cc`）分叉改造的个人维护版本。

- **最新发行**：[JCAM-ShuiJu分支0.1 Release](https://github.com/ShuiJu/Jiangtherapee-Cam/releases/tag/v0.1)（Android 10+ ARM64，`versionName = "0.1"`，`versionCode = 84`，包名保留 `com.jcam.camera.beta`）
- **APK 校验**：`943ce61065e2f3789165b9e0b8465d6b11bd8bad8ebbd903f65d874eba6c06b2`（开发签名，同签名版本可覆盖安装保留数据；与原版签名不同，首次迁移请先备份）
- **主要测试机型**：Sony Xperia XQ-CQ72（8 GB RAM）、Nubia Z70S Ultra / NX737J（15.5 GB RAM，SM8750，13 mm 超广角 / 36 mm OV50H 主摄 / 74 mm OV64B 长焦）。其他机型按运行时能力自动探测，不设硬编码机型白名单。

仓库只存放源码、测试与文档；模型权重、设备推理缓存和签名私钥不随仓库分发。

## 致谢与上游溯源

本分支的相机客户端、N7/Nano、Night、JTL、M9 以及早期 PR #3 相关功能设计均源于原作者 **[y-g-jiang](https://github.com/y-g-jiang/Jiangtherapee-Cam)**，仓库原有目录结构、组件声明与 `SupportPanel` 致谢代码均予保留。

## 特性变动

- **移除启动升级检测**：去掉 `JCamApplication` 启动时的 `jcam-update.json` 自动联网请求和升级弹窗，避免分叉版本误提示上游更新；`KMP_AFFINITY=disabled` 等运行时保护继续保留。安装 `0.1` 后，修复与后续更新均由本分支自行发布。
- **名称与版本号**：显示名称改为 `JCAM-ShuiJu分支0.1`，`versionName` 改为 `0.1`，`versionCode` 升至 `84`（原 `83`）。
- **恢复并加固早期 PR #3 功能**：补齐持续点按追焦（AF-C）、高光优先与严格高光保护测光、最低模拟 ISO 锁定、镜头与输出能力清点及高像素建议。
- **Night（`mode 11`）放开独立曝光流程拦截**：移除 `CameraAdvice` 和 `RawClipping` 对 Night 模式的阻断，并新增 `RawTransaction.shutterLimit()` 复用 `NightNet.limit()` 对齐双倍手持快门上限；厂商旧模式 `mode 7` / `mode 9`、内存预检与 20 帧张量契约保持原样。在 Nubia 36 mm 上逐档实测五组 20 帧连拍，全部 20/20 物理帧与成片严格匹配目标曝光：锁定 ISO 100 为 `558.708 ms`（落盘 `36.535 s`），锁定 ISO 400 为 `118.498 ms`（`24.822 s`），高光优先为 ISO `450`、`57.116 ms`（`25.143 s`，探测 1/2 命中 244 个裁切点），严格高光保护为 ISO `151`、`57.116 ms`（`29.982 s`，探测 12/12 命中 0 个裁切点），普通 Night 未锁档为 ISO `459`、`51.377 ms`（`24.80 s`）。五档落盘耗时整体落在 `24.80–36.535 s`，各自验证对应参数生效。
- **ISO 与快门解耦、长曝与 A/M 亮度对齐**：未开启强制基准 ISO 锁定时，调 ISO 不再把快门切为手动，调快门也保持 ISO 自动测光。手动快门上限放宽至 `min(30 s, 硬件曝光上限)`（Nubia 74 mm 实测落盘 `29.99998 s`，Xperia 25 mm 钳制至 `1.000 s`），预览流封顶 `62.5 ms`（约 16 fps）并结合增益补偿维持流畅，采集与测光超时按曝光时长动态扩展。锁定指定 ISO 或手动锁定 ISO 时均开放 EV 曝光补偿（仅全手动 M 或外闪开启时禁用）。修复 Nubia 74 mm 自动/手动同参数亮度差异（旧 A 模式实际以 `68–70 ms` 加 `4.66–4.81× POST_RAW_SENSITIVITY_BOOST` 取景而 HUD 只显示静帧值），对齐后均值 `102.92` 对 `103.18`（差异 `0.25%`）；修复自动 ISO 顶到上限时拖动滑杆无法锁定进入手动 ISO 的端点问题。
- **去机型白名单与焦距通用修正**：外部引闪去掉 `XQ-CQ72` 硬编码限制，改为运行时能力探测；通过逻辑相机变焦比与物理传感器交叉核验，将 Nubia 原生超广角从误标的 `26 mm` 修正为 `13 mm`。
- **独立本地开发构建流**：新增 `tools/build_dev.py` 与 `tools/validate_dev.py`，可从兼容安装包一次性提取本地运行时到 `.cache/runtime-base`，后续构建不再依赖旧版 11.3 APK（当前主机门槛 49/49 JVM 单测、ABI 校验、D8 及 3 项 native override 通过）。

## 新功能支持

- **双原生 ISO 锁定与机内校准（`DualIso*`）**：将原“锁定最低 ISO”扩展为“锁定指定 ISO”，内置噪声断崖探测并按镜头持久化。Nubia 36 mm OV50H 检出第二档增益切换点，按钮拆分为 `最低 ISO · 100 | 第二档 ISO · 400`；Nubia 13 mm、74 mm 与 Xperia 25 mm 未检出显著切换点，保持全宽单块 `最低 ISO`。
- **Godox X3-C USB HID 外部引闪与自动扫描**：支持在单帧 DNG 下按主快门直接触发 X3-C 同步引闪（预测连拍时序 + 64 字节 HID 指令），按镜头/路由持久保存结果并在重开 App 后自动完成 3 帧无闪校准并武装；内置 **Auto Scan** 自动搜索最快确认快门与延迟 `L`，支持显式选择相机路由与“重新扫描”，移除多余回电冷却等待，并支持手机闪光灯 AF-S 辅助对焦。Xperia 主摄确认 `1/15 s、ISO 64、L 27.5 ms`（10/10）；Nubia 后置各镜头（camera 0/2/3/4）均已跑通扫描。
- **单帧与多帧 LinearRaw DNG 画质升级（`jtl-1.3.2-v113-iq2`）**：
  - 单帧 Bayer JTL 改用浮点 `BlackLevel`、黑电平前有符号暗部降噪、降噪后再应用 `OpcodeList2` GainMap（实测中位比值 `1.500000×`，排除二次叠加）、487 帧零误报周期横纹抑制与更收紧的高光重建。Nubia 36 mm `+6 EV` 提亮下，偏色从 `60.88` 降至 `4.63`（`-92.4%`），SNR 从 `11.44 dB` 升至 `23.56 dB`（`+12.12 dB`）；13 mm `+3 EV` 偏色从 `11.49` 降至 `1.58`；74 mm `+6 EV` SNR 从 `11.88 dB` 升至 `23.55 dB`。（上述为整条单帧管线叠加结果。）
  - 多帧 LinearRaw（Nano / Night）在 `native/n7_dng_raster.hpp` 解除对 `Black=8192` 负空间的硬截断，保留 `0..8191` 负噪声编码（Nubia 36 mm Nano 保留 `66–104` 个 `<8192` 样本，74 mm 保留 `320–394` 个，0 下溢）；`linear_dng.py` 与原生预览 `n7_preview.hpp` 对齐无支撑全饱和高光的中性绿增益阴影策略，并在阴影增益前补齐兼容负底座的保守 `shadow_sigma` 与 `shadow_chroma`。
  - Nubia 实测噪声与横纹依据：`NEIF` 预测/实测方差比在 36 mm 与 74 mm 分别为 `0.89×` 与 `0.82×`（残差 `4.7%–9.7%`），而 Camera2 `SENSOR_NOISE_PROFILE` 分别高估 `2.31×` 与约 `133,542×`，因此继续以 `NEIF` 为首选、`N7TemporalNoise` 作回退；51 项单帧与 20 帧暗块横纹检测均为 `wouldPassSpectrum = 0/51`、`gate = 0/51`（20 帧暗块行均值 RMS `0.0288–0.2190 DN`），多帧前无需额外叠加 `periodic_rows`。
- **Nano 运动加权实验开关（`n7MotionWeighting`）**：在「拍摄设置 → Nano 实验性选项」提供默认关闭的开关，按运动与帧间残差动态降权并回显最近一次 `N7_DIS_NEON` 诊断摘要；合成测试中鬼影 RMSE 从 `0.1525` 降至 `0.0519`，Xperia/Nubia 实测额外耗时几乎为零，当前暂维持实验默认关闭。
- **构图裁切线与战斗机 HUD 双轴水平仪**：新增 `3:2` 与 `21:9` 裁切画幅九宫格参考线（仅预览构图，不改变实际 RAW 比例），集成进顶栏「构图参考线」下拉菜单（关闭 / 原生 / 3:2 / 21:9 + 独立水平仪开关）。水平仪采用侧倾 + 俯仰战斗机 HUD 样式，接近 ±90° 奇点（进入 `68°` / 退出 `60°` 滞回，0.16 s 平滑过渡）自动切换为单个圆形垂直靶心，仅在前台启用时注册 `50 Hz` 重力传感器，切回桌面立即释放。
- **大图 DNG 先保存、局部像素检查与处理策略**：超过 48 MP 的拍摄默认先落盘 DNG 并推迟自动显影；支持 DNG（含 16-bit Bayer）高倍局部像素检查、RAW 四通道裁切可视化（R/G1/G2/B）、质量/均衡/省资源三档处理策略与可靠 JTL 导出队列。
- **Quad-Bayer 高分辨率调查**：通过 `tools/quadprobe` 确认 Nubia 暴露的最大分辨率流仍为普通 Bayer 数据加零填充，未开放 remosaic 或 `>10-bit DCG/SHDR` 路径（详见 [QUADBAYER_HIGH_MP.md](docs/QUADBAYER_HIGH_MP.md)）。

## GUI 改善

- 除底部主快门保持唯一正圆外，全界面按钮、导航、镜头切换条、参数按钮、设置面板与卡片统一为 **`10 dp` 圆角方矩形**，参数抽屉的 `自动` 与 `收起` 之间增加了呼吸间距。
- `锁定指定 ISO` 关闭时分段槽呈现低饱和灰蓝待机态，开启后切换为高对比浅蓝实心态，避免误判锁定状态。
- 顶栏参考线按钮在 `3:2` / `21:9` 模式下直接显示比例徽章，水平仪开启时右上角亮起翠绿状态点。
- 修复横屏相册几乎看不到图片的问题；拍摄保存 Toast 改为显示画面过曝占比并去掉冗余文件名。
- 外部引闪启用后在取景器直接显示 `X3-C 引闪已启用` 并支持一键恢复，补齐「重新扫描」与显式相机路由选择器。
- 新增 `Nano 实验性选项` 卡片，实时显示开关状态与最近一次 Nano 运动加权均权/最低权重及噪点来源（`NEIF` / `ISO`）。

## 性能改善

- **JTL 全尺寸导出（Nubia SM8750）**：CPU 回退路径复用全尺寸预览工作图并改为双线程 ONNX 分块，50 MP 保存到发布由 `306.419 s` 缩短到 `170.669 s`（`-44.3%`，输出逐字节一致）。Adreno 830 + HTP（567 块）首次耗时 `38.591 s`（`-87.4%`，`7.94×`），重复耗时 `32.955 s`（`-89.2%`）；Phase 9B 稳态实测 50 MP Nano 为 `32.80–32.88 s`，64 MP 长焦为 `43.29–46.70 s`，Night 20 帧 HTP 为 `9.59 s`，异常时自动回退 CPU。
- **单帧 DNG 连拍与保存**：引入有界 `RawSaveQueue` 与异步无压缩 16-bit Bayer `SingleDng` 写入，去掉快门同步 JXL 打包，并将像素/哈希校验与 `FD.sync()` 重叠（Nubia `-90 ms`、Xperia `-97 ms`）；Nubia 普通单帧实测就绪/保存中位数为 `277.02 / 552.29 ms`。
- **切镜头、冷启动与相册稳定性**：Camera2 启动 FPS 匹配 `TEMPLATE_PREVIEW`，消除切镜头时多余的第二次 HAL 流重配置；中止过期镜头打开请求并跳过冗余同镜头重开；缩短冷启动准备时间；在 Bitmap 回收前快照 512 px 缩略图，并通过持久 `PrismWorker` 规避 `libprism` 静态 `libomp` 的 `kmp_affinity.cpp:4755` `SIGABRT`。
- **Auto Scan 与长曝预览**：优化自动扫描调度；30 s 长曝时取景流独立保持约 16 fps。

## 已知限制

- 原版内存预检边界（`NightMemoryPlan`）按原设计保留：Xperia（8 GB RAM）进入 Night 仍提示可用内存不足（需要 `1918.5 MiB`，可用 `1345.7 MiB`），Nubia（15.5 GB RAM）可完整跑通 Night 20 帧 HTP。
- 厂商旧模式 `mode 7` / `mode 9` 保留原独立曝光流程拦截。
- 外部引闪的分类阈值与延迟受灯具、无线电与场景影响，未用示波器直测光脉冲与回电状态。

## 源码与文档

- [Java 客户端与 N7](app/src/com/prismraw/camera/) · [相机与界面 Smali](app/smali/com/prismraw/camera/) · [原生处理与推理](native/) · [JTL 显影](mobile-jtl/jtl/) · [JSR-SF](mobile-jsr-sf/) · [测试](tests/)
- [开发版构建说明](docs/BUILD_DEV.md) · [外部引闪与 Auto Scan](docs/EXTERNAL_FLASH_SYNC.md) · [增强界面与控制](docs/ENHANCED_UI.md) · [运动加权](docs/MOTION_WEIGHTING.md) · [Quad-Bayer 调查](docs/QUADBAYER_HIGH_MP.md)

## 上游历史版本

- [上游 JCam 11.3 发布页（v11.3 / `05d54f0`）](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v11.3)
- [上游 JCam 10.1 发布页（v10.1）](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases/tag/v10.1)
- [上游 JCam V8 / V7 / R6.4.3 / code27 等历史版本](https://github.com/y-g-jiang/Jiangtherapee-Cam/releases)
