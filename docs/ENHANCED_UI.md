# Enhanced camera interface (P2a)

This is the source integration record for JCam 11.3. It supersedes the unwired status in [Point AF and RAW capture](POINT_AF_METERING.md) and [RAW output selection](HIGH_MP_OUTPUT.md). The engine and activity remain handwritten smali. The six Java helpers live in `app/src/com/prismraw/camera/`. `app/abi/CameraApi.java` supplies compile-only signatures. The following paths and method names refer to `app/smali/com/prismraw/camera/`.

## Finder and focus

The existing resolution and exposure strip stays at the top. The row below contains **拍摄设置** with the exposure policy and optional **请求最低 ISO**, plus a focus badge while a target or manual focus is active. The scrollable bottom sheet has **完成**, **曝光保护**, the last measurement when available, **当前输出**, expandable lens and route rows, and scan controls.

| Event | Continuous AF | AUTO fallback |
| --- | --- | --- |
| New tap, moving lens or scan | 正在追焦 | 正在对焦 |
| Stationary lens with matching focus result | 追焦稳定 on PASSIVE_FOCUSED | 对焦已锁定 on FOCUSED_LOCKED |
| Negative result or 1,500 ms timeout | 未合焦, keep tracking | 未合焦, cancel the lock and restore preview |
| Manual focus | 手动对焦, no tap override | Same |
| Unavailable region or rejected setup | 不支持区域对焦, no marker | Same |

The grid marker and badge use amber for search, green for convergence and red for failure. **清除** resets the tapped target. A new tap replaces it. Automatic reset, manual focus, pause and a new camera opening clear the old mark. Manual focus stays under the existing focus control. The native route retains its original tap path. This is continuous AF in a fixed metering region, with no subject recognition.

- `MainActivity.buildUi` installs `PowerPanel`. `focusPreview` checks the image bounds, undoes mirroring and rotation, increments the tap version and passes view and normalized sensor coordinates to `PowerPanel.tap`. The view fraction anchors the mark on layout changes. `changeParameter`, `clearFocusMark` and `resetAutomatic` coordinate manual and automatic focus.
- `CameraEngine.publishOpened` publishes the session, lens, stream, output, generation, opening request, reader depth and AF adapter through `CameraPower.opened`. `focusAt` dispatches to `lambda$focusAt$28`. The worker checks readiness, lens, session and pending work. `PointAfController.Region.fromTap` center-crops the current sensor crop to the preview aspect, uses 12% of the shorter visible edge and clamps the square to the crop.
- `Camera2PointAf` needs a writable AF region and mode. It prefers continuous picture, then continuous video, then trigger-capable AUTO. AF-C can send CANCEL once and never sends START. AUTO sends START once. Repeating requests return to IDLE. `CameraEngine.apply` and `submitPreview` restore the region and selection tag after legacy defaults.
- `CameraEngine$5.onCaptureCompleted` checks the session and resolves the physical result before `CameraPower.observe`. Selection object identity, owner, generation and increasing frame numbers reject late or out-of-order observations. CANCEL results are ignored. The UI also checks the opening, target, tap version, resumed state and manual focus. A late clear cannot erase a replacement target.
- `CameraEngine.captureAfterFocus` calls `beforeShot`. One pending shutter may wait through search. Convergence or timeout releases it on the owning worker. A finite converged distance in range, including zero, is frozen only when AF OFF and distance control are supported. Otherwise the request keeps the selected AF region and mode. `captureOne`, `RawTransaction.request` and `submitJsrSfBurst` apply the snapshot last, before burst index tags. Repeating preview remains independent. `clearFocus` cancels timers and resets the controller. Close and route replacement discard pending shots.

## Exposure policy and evidence

The app's private `preferences` file stores `exposureMetering` (enum name) and `forceBaseIso` (boolean) together. Defaults are `STANDARD` and false. The worker snapshots the options before waiting for focus. A subsequent change applies to the next shutter.

**处理策略** uses the separate [P2h setting](QUALITY_PERFORMANCE_POLICY.md) `processingPolicy`. The three 48 dp options are **质量优先**, **均衡（默认）** and **省资源**. Selection changes the bounds displayed below the options. It leaves the exposure mode, ISO lock, RAW clipping view and DNG-first switch independent.

| Control | Behavior |
| --- | --- |
| 标准 | With the switch off, Single, Nano and Night retain their original exposure paths. No RAW probe. |
| 高光优先 | Accept up to `floor(active RAW sites / 10000)` sites at or above white across the whole Bayer array. |
| 严格高光保护 | Accept zero active sites at or above white in the measured probe. |
| 锁定指定 ISO | Use the minimum or the selected second ISO for this sensor. Require an analog maximum covering the target. Clamp `round(seedTime × seedISO / targetISO)` to the shutter limits and verify the reported ISO. Internal gain allocation cannot be inferred. |

`MainActivity.selectParameter`, `changeParameter`, `opened` and `state` enforce the ISO lock and restore adjustment on unlock if the camera is ready and the lens supports it. The switch controls capture requests. Preview observations remain live. With STANDARD and the switch on, the coordinator plans the locked exposure synchronously without a scan. A single shot then takes one final still. Nano and Night use the locked plan for every frame.

`MainActivity.shutterPressed` calls `PowerPanel.hold` after the existing first-run guard. `powerShotMode` distinguishes the **armed** mode 10 Nano or 11 Night burst from the single DNG available when idle or processing. `CameraAdvice.blocked` and `RawTransaction.problem` explain refusals in the sheet and at the shutter. The worker rechecks the selected path.

- Protected shots require a regular Camera2 RAW session, manual sensor capability, AE-off, exposure-time and sensitivity request keys, valid ranges and an available reader. Highlight search needs automatic exposure, RAW_SENSOR and at least two slots. Packed RAW white levels remain unverified. A locked STANDARD exposure can use manual exposure and needs no retained probe.
- Mode 11 Night shares Nano’s metered burst path. Automatic Night probes use the same doubled handheld shutter ceiling as the Night exposure seed, bounded by the sensor range. Vendor Night (7) and vendor multi-frame (9) own separate exposure workflows. JPEG-only, native, dual-gain, custom profile, remosaic, maximum-resolution and RAW-viewfinder paths refuse active protection. Missing analog metadata blocks ISO locking. A refusal never silently falls back to ordinary AE.
- `CameraEngine.lambda$capture$35` calls `RawTransaction.single` before native or ordinary single dispatch. `lambda$captureN7$51` initializes a new burst after the previous-shot guard. `captureJsrSfWorker` calls `RawTransaction.nano` after normal readiness and metering checks and before preview readback. The legacy ten-frame branch stays separate. Mode IDs and frame counts are different quantities.
- `MeteredCapture` runs one outstanding probe at a time for at most 12 probes and 12 seconds total. `RawTransaction.request` builds a still via the engine bridges, applies manual exposure and the shutter focus, and binds callbacks to the owner, reader, capture sequence and exact plan token. `CameraEngine.tryWrite` verifies sensor timestamps before `RawTransaction.pair` detaches the image and result. `Camera2Metering.deliver` validates the sensor plane, active crop, Bayer layout and white metadata. A bounded scanner counts actual RAW sites off the camera worker.
- The best accepted measurement maximizes delivered time × ISO. For a single, write that exact retained image with its physical result on the writer executor. `tryWrite` resumes with the saved DNG for the existing metadata and publication path. For Nano and Night, probes are discarded and `submitJsrSfBurst` applies the winner without a second preview correction. `CameraEngine$8.onCaptureCompleted` verifies each physical result before accepting it into the batch. A probed exposure must reproduce the measured time and ISO, including HAL rounding. A changed scene can still clip during the burst.
- `clearPending`, `finishJsrSfIfReady` and `releaseStreams` invalidate the transaction. `ReaderLeases` tracks the reader by identity. Scanner retirement waits for `whenDrained`, and the writer releases its own lease after returning the result. An outstanding lease blocks reuse of that reader after a timeout. A replacement reader is independent. `lambda$destroy$73` defers scanner shutdown and worker exit until the leases drain.

**最近一次 RAW 测量** reports verified request and actual time in milliseconds and ISO, with probe count and white-level hits when measured. Code-value headroom is `log2(white / rank)` EV. Rank is the highest code after skipping the permitted tail, capped at white. Zero rank has no EV readout. The value describes the selected RAW probe, without black-level or scene-radiance calibration. A failure reports its reason. `last-raw-metering.json` records mode, lock, route, timing, winner, probe requests and results, white, rank, per-channel counts and verified finals. `tryWrite` adds `rawMetering` to single-shot audit metadata. Nano also records the audit in capture diagnostics.

## Lens selection and admission

- `CameraCatalog.discover` keeps listed IDs, physical children, native discovery and numeric IDs 0–99. The optional **重新扫描时扩展镜头编号范围** switch stores `power.extended` and adds 100–255 on normal discovery. **重新扫描镜头** recreates the activity when capture and writing are idle. Safe mode uses the existing separate discovery path, hides extension, filters the lens list to listed Camera2 owners and forces Java opening.
- `MainActivity.startCamera` calls `PowerPanel.connect` on engine creation and `plan` before opening. `PowerInventory` groups by camera ID and keeps owner and backend distinct. Listed owners, direct routes and Camera2 rank first in that order. A saved last camera can override initial rear-lens ranking. Recipes come from `CameraCatalog.outputs`, existing stream identities and `supportsSessionStream`. The sheet lists RAW format, dimensions and route. Profiles, dual gain and RAW-only viewfinders remain with existing controls.
- `chooseMode` uses `modeProblem` and reopens when crossing into, out of or between 10 and 11. `powerFrames(mode)` queries the requested mode's `nanoCount`. Both currently request 20 frames. Modes 7 and 9 retain their dedicated output paths. `showSensorOutputs` opens the sheet for 10/11. `CameraEngine.openWorker` filters the engine's ordered streams to the requested geometry, format and path and honors the backend constraint. `MainActivity.opened` verifies the actual route, output, path, RAW and preview sizes and format before remembering an explicit choice.
- Preference keys are `power.raw.v1.<MODE>.<lensId.length>:<lensId>` and that key plus `.<BACKEND>.<ownerId.length>:<ownerId><cameraId>`. Lengths use Java strings. Modes are `SINGLE_RAW`, `NANO` and `NIGHT`. Values are stable output IDs. Route precedes lens, then the existing `routeRawOutput.` and `rawOutput.` preferences. A confirmed single choice also synchronizes the original route picker. A later differing selection in that picker takes precedence. Automatic substitution and failed configuration leave the saved choices intact.
- An explicit row is evaluated on its own route. Automatic selection tries the requested ID across ranked routes of the lens, then compatible non-defaults, then default. Substitution reports the reason and dimensions. Incompatible rows show a refusal. `n7SessionProblem` and the armed shutter check the configured pair and available resources. `CameraEngine.submitJsrSfBurst` rechecks before `JsrSfBurst.prepareSpool`. `lambda$configure$20` checks actual size, format, first stride, stride consistency and remaining disk before each burst image is handed to the spool.

### What the estimates mean

`CaptureBudget` uses checked byte counts. Let `P` be RAW sites, `N` decoded sites, `V` preview pixels, `O` output pixels, `F` captured frames, `B` packed bytes per frame and `R` reader depth. The decoded size uses the pre-correction active array when the RAW matches the sensor pixel array and the crop is valid. Otherwise it uses RAW dimensions.

| Quantity | Pre-capture calculation |
| --- | --- |
| Output dimensions | Single uses RAW dimensions. Night uses decoded dimensions. Nano doubles each decoded axis. |
| Camera buffers | `stride × rawHeight × R + 12V`. Start with packed row bytes and predicted depth, replace with reader depth and actual burst stride when available. |
| Temporary storage | Single uses `2P + 64 MiB`. Nano/Night use `B × F + P × (7F + 58) + 64 MiB`. Subtract packed frames already charged from the remaining disk check. |
| Working memory | Sum camera, transfer, decode, registration, tensor, reconstruction, output and resident RAW costs. Fusion decode uses `7P × min(3,F)`, output uses `8O`. Full Nano RAW costs `5N × residentFrames`. |
| Peak | `working + ceil(working / 8) + 64 MiB`. Compare with available system memory above the low-memory threshold and cache-volume usable space. Display MiB and required/available bytes when supplied. |

These are estimates. Preflight uses every captured frame, a nominal zero shift before registration, host memory as an allocation ceiling and `FULL_ONLY`. An indicated windowed requirement is a refusal until a paired engine supports it. A paired native runner must check measured displacement, accepted frames and actual allocation limits after registration. Native and vendor workflows without reliable current reader data show no current RAW budget.

Burst admission keeps Camera2, manual control, stream limits, supported RAW/preview combinations, regular paths, format and existing device checks. There is no affirmative evidence for continuous RAW above 32,000,000 sites. Night additionally needs a rear route, at most 8192 per axis and exactly 20 frames. Plane, decoder, registration, bitmap, TIFF, memory and storage limits remain in force. An estimate cannot certify HAL session support.

## Verification boundary

The P2a host gate compiled 110 app Java files, checked 370 smali types, 30 stub types and 187 ABI members, produced one D8 DEX without stubs and passed 21 JVM programs. An API 29 smali 2.5.2 assembly covered the five edited camera classes. All 37 distinct static calls from those classes into the new Java helpers resolved against the generated DEX.

### Release overlay receiver

The P2a register check supersedes the earlier offsets in [Night recovery](NIGHT_RECOVERY.md). Matching the two text anchors alone missed a live string in `v17`. In `NightJob.merge`, reading the temporal-noise preference just before `publishAlignment` and binding the immutable flip value just before rotation keeps both locals out of the compact-frame loop. With javac 25, API 36, build-tools 36.0.0 and D8 minimum API 29, the resulting method has these hexadecimal code-unit offsets.

| Offset | Instruction and receiver |
| --- | --- |
| `01d6` | `move-object/from16 v17, v11` carries the constructed NightJob worker. |
| `0248` | `NightNet.load` has the worker live in `v17` for the preceding callback. |
| `0278` | `move-object/from16 v15, v17` aliases the same worker. |
| `0287` | `iput-boolean v4, v15, …->measureEnabled:Z` leaves `v17` live for the following callback. |

The unmodified `release_overlays.night` and `release_overlays.exposure` transforms succeeded in memory on the disassembled gate output. Recheck the receiver on the actual release DEX after any compiler or source changes.

### Remaining checks

`python -B tools/validate_dev.py --d8` covers Java compilation, ABI, D8 and the JVM tests. `CameraAdviceTest` covers the policy matrix, lock and reader prerequisites, labels, measured-value formatting, preference scope and budget messages. `ReaderLeasesTest` covers reader identity, delayed close, duplicate release and shutdown. Host smali assembly checks instruction encoding. Device verification still needs focus geometry, AF transitions and reset, route fallback, ISO and time quantization, RAW metadata, cancellation under load and visible layout at different font sizes.

The [processing and recovery panel (P2b)](PROCESSING_PANEL.md) adds **处理与恢复** to the settings sheet and passes the actual shutter mode to the first-run guard. The [RAW channel clipping view (P2c)](RAW_CLIPPING_VIEW.md) adds **RAW 通道裁切图** and **查看通道裁切记录** under exposure protection. P2d–P2h cover JTL wide-gamut preservation, DNG-first workflows, regional inspection, motion weighting and policy controls. Packaging, native/kernel pairing and device sign-off remain separate gates.
