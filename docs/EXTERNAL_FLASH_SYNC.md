# External flash for single-frame DNG

This development feature uses Camera2 and an OTG-connected Godox X3-C running standby-r1. A new camera body needs no entry in a model list. JCam checks the open session, measures it with unarmed bursts, and uses only that session’s calibration. USB host support is optional.

## Shoot from the main shutter

**已通过 10/10，X3-C 已连接并授权时，打开 JCam → 等待「拍摄设置 · X3-C 引闪已启用」→ 按一次主快门。** No panel steps are needed. Keep the camera steady during the three automatic dry frames. On the tested Xperia the badge appeared about six seconds after launch. Opening JCam, reconnecting, switching lenses and dry calibration send zero FIRE.

### First use on a route

1. Select **单帧 DNG → 25 mm → 拍摄设置 · 标准 → 外部引闪 · X3-C** on the XQ-CQ72. Check **相机 0 · 25 mm / 活动 2**, 4032×3024 RAW_SENSOR and 1920×1440 preview. For a different phone or lens choose its exact Camera2 entry. The separate 0/2 and 2 entries need their own scans.
2. Choose **连接 X3-C** and grant **JCam 11.3** access to **Godox_IAP**. If Android closes the panel, reopen it from the finder badge. Check light direction, recycle and the user-set 1/64 power.
3. Run **自动扫描 · Auto Scan → 已确认，开始扫描** once, supervised. Follow the [scan precautions](FLASH_AUTO_SCAN.md#use). A completed, valid 10/10 scan saves the result and starts the dry check automatically in single-frame DNG. The Xperia’s 6I winner imports automatically. **未通过 10/10，主快门仅普通拍摄** means the scan failed to qualify.
4. Wait for the gold **拍摄设置 · X3-C 引闪已启用** and fixed exposure. Press **拍摄并保存原始 DNG** once. Allow ≥4.65 s after USB completion and wait for the flash to recycle. Busy or early taps cannot queue a future shot. Check the image in `DCIM/JCam` and allow time for JPEG development in `Pictures/JCam`.

### Subsequent opens and controls

* Leave the matching lens selected. On a normal cold launch JCam picks **单帧 DNG** for that saved lens with a single permitted X3-C. A saved activity mode or explicit launch mode takes precedence. Switching to another mode or an unsaved lens stops main-shutter flash. Returning to the saved pair in single DNG starts fresh checks.
* If USB permission expired, use **拍摄设置 · … → 外部引闪 · X3-C → 连接 X3-C** to grant it again. Until then ordinary startup and shooting remain available. A connection badge alone means flash is inactive. On a dry failure, read the Chinese reason, stabilize the scene and reopen. One transient light or prediction fluctuation can trigger one extra dry attempt. No automatic scan or FIRE retry runs.
* To disable automatic use for this route choose **拍摄设置 · X3-C 引闪已启用 → 外部引闪 · X3-C → 恢复原设置**. Changing shutter, ISO or L also disables the saved override. **完成** just closes the panel. **断开连接** releases HID and pauses automatic connection for that activity until manually reconnected. Leaving the activity releases HID and restores the prior exposure. Back or Cancel cannot recall a queued report.
* After an intentional disable, select the matching **单帧 DNG** lens, connect if necessary and choose **上次扫描结果 → 应用并启用主快门引闪** once to enable the saved result again. The [persistence rules](FLASH_AUTO_SCAN.md#what-survives-a-restart) describe route matching, calibration and recovery.

## Runtime qualification

* The panel displays the actual Camera2 owner, any separately selected sensor, any reported active physical ID, the RAW and preview sizes and the scan ISO. A direct camera can omit the physical ID. An unexpected change of route, reported ID or session invalidates the calibration. Explicit physical outputs use the engine’s physical result selection.
* Use a standard single-frame RAW_SENSOR and preview pair. JCam checks the capture catalog, sensor size or exact pre-correction active area, Bayer pattern, manual sensor controls, exposure and sensitivity ranges, maximum frame duration and REALTIME timestamp source. It cannot safely infer the photosite origin of an arbitrary crop or a remosaiced frame.
* A HAL can omit a key from its advertised list and still return it. JCam tests actual results. Missing or inconsistent exposure, ISO, frame duration, sensor timestamp or rolling-shutter skew, unreadable RAW, unstable prediction and unsafe overlap prevent qualification. No skew estimate is substituted. The panel gives the runtime reason in Chinese. Auto Scan can start with an untested route because the first stage is dry.
* **选择引闪相机** lists the individual entries JCam actually discovered. **切换到兼容的 Camera2 输出** changes only the output for the selected owner and sensor. Both actions use the same stream and resource admission checks. Neither searches other lenses. An explicitly enumerated logical camera can be chosen even when the default catalog only ranks its children. Safe mode still requires a listed Camera2 route. The flash selection does not overwrite regular output preferences.
* Verify **已选** against **当前** after a reopen. If ordinary startup used a different entry, a scan cannot arm on that fallback. Use the compatible-output action to request the selected entry again. Camera2 retries through a different owner are disabled for this request. An explicit physical stream must supply that sensor’s result or a matching active ID. Calibration belongs to one open session, physical identity, exposure and USB connection.

## Choosing a camera on NX737J

Select **单帧 DNG → 拍摄设置 · 标准 → 外部引闪 · X3-C → 选择引闪相机**. Tap the exact item below. Wait for the finder to return and reopen the panel from the **拍摄设置 · …** badge. A short tap on a focal length can recall a previous entry for that row. Long-press a grouped rear row to see its entries, or use the flash picker to choose directly.

| Flash picker item | Finder row | Other entries in the same row |
| --- | --- | --- |
| 相机 0 · 36 mm | 36 mm | 4/0 and 4 |
| 相机 1 · 前置 1 | 前置 1 | Single front entry |
| 相机 2 · 26 mm | 26 mm | 4/2 |
| 相机 3 · 74 mm | 74 mm | 4/3 |
| 相机 4 · 36 mm | 36 mm | 0 and 4/0 |

These labels come from JCam. **4** requests the logical owner’s own output. **4/0**, **4/2** and **4/3** request individual physical outputs via owner 4. **活动 0** on the logical entry reports the HAL’s active sensor. It does not identify a direct open of camera 0. Results cannot be transferred among these routes. Other phones use their discovered IDs and capabilities.

## Manual panel Sync and dry tests

1. Use a fixed target, lock the camera position and set the AD200Pro manually to 1/64. Check that the trigger is awake and the light has recycled. Avoid exposing people to repeated flashes. Stop if the equipment heats up or the flash stops recycling. The phone cannot measure flash temperature, charge, radio delivery or optical pulse time.
2. Leave any other USB controller and select **单帧 DNG** in the top-left mode menu. Choose your lens or select it inside the panel. Use the **拍摄设置 · 标准** badge in the finder (its suffix follows the metering mode), then **外部引闪 · X3-C**. If necessary select **切换到兼容的 Camera2 输出**. Wait for the camera to reopen and return to the same panel. NDK, burst processing, JPEG-only, RAW viewfinder, maximum sensor mode, remosaic, dual-gain and vendor profile paths are excluded.
3. Select **连接 X3-C** and grant JCam access to Godox_IAP. Android can interrupt the camera for the grant. Reopen the panel after preview returns. The X3-C finder badge indicates a connection. Connection, permission, release and reconnect send no interrupt OUT report.
4. Choose shutter, ISO and L. Start with the longest listed shutter, minimum sensor ISO and L 3 ms. Tap L for numeric entry or use the ±0.5 ms buttons. Larger values send earlier. A minimum-ISO preference restricts the flash path to the sensor minimum. Flash requests use fixed exposure and suspend ambient highlight protection. The original metering preference remains in force for unarmed photography.
5. Choose **无闪校准**. This takes three RAW measurements with no USB transmission. A successful calibration shows the feasible L range. Keep the scene fixed. Recalibrate after changing exposure, moving the target, refocusing, closing an unarmed panel, reconnecting or reopening the camera. Standalone manual calibration only enables panel Sync. Apply runs its own calibration for the main shutter.
6. Choose **同步 DNG · 引闪一次** for one photograph. Wait for the optical result, saturation count and DNG name. Each attempt is independent. A missed deadline or incomplete illumination can still produce a useful DNG. A USB error requires deliberate reconnection. Cancellation immediately revokes pending permission. A transfer already queued may still fire and a committed DNG may still be published.
7. **断开连接** releases the interface. Leaving the activity cancels the operation and releases the active connection. Apply and Restore are described in [FLASH_AUTO_SCAN.md](FLASH_AUTO_SCAN.md).

## Implementation and evidence

* The single-frame branch of `MainActivity.shutterPressed` calls `FlashPanel.mainShutter` after the existing readiness, feedback and style checks. An armed press consumes the branch and enters the same `SYNC` controller as panel Sync. The foreground `FlashArm` binds one verified scan to the opened session, active sensor and its change counter, live USB link, manual request, ISO, L and successful dry baseline. Only that fixed exposure bypasses ambient metering. Each SYNC still needs a new one-shot gate and a valid lead callback.

* `FlashPanel` owns the activity interaction. `MainActivity.flashStyle` preserves the single-shot style, film stock and JTL profile. `CameraEngine.flashFocus` routes through `captureAfterFocus` and `CameraPower.beforeShot`. Flash work bypasses probe reuse and automatic exposure planning. `CameraPower.manualLimit` accommodates an explicitly applied shutter beyond the normal 62.5 ms UI limit. The flash transaction checks the sensor range directly.
* `FlashCapture` owns repeating preview while busy. It uses the normal request setup for WB and color, locks focus distance including zero, sets manual E and ISO, requests frame duration min(sensor maximum, max(33,333,334 ns, E + 25 ms)), disables phone flash and ZSL, and waits for two matching preview readbacks. It submits three distinct preview-template requests. Only the third also targets RAW. It requires A, B, target frame numbers in order, stable route identity, matching start and result timestamps on both leads, and exact equality of target start, result and RAW timestamps. Preview restoration waits for a new normal preview result.
* `FlashTiming` uses elapsed realtime nanoseconds. With A the first lead timestamp, D the median target minus A, measured exposure E, rolling skew S and a 1 ms margin M, the plan is `P=A+D`, `send=P+floor((E+S)/2)-L`, `latest=min(send+M,P+E-L-M)`. Only the first lead schedules. The target callback can arrive after the exposure. A valid trial requires send ≤ submission ≤ latest, the entire USB interval inside [T+S,T+E], estimated optical time submission+L inside [T+S+M,T+E−M], and prediction error ≤0.5 ms. This is an empirical timing model.
* `FlashUsb` accepts one 0483:572B HID interface 0 with 64-byte interrupt OUT 01 and IN 81. Its explicit one-shot permission receiver checks a generation ticket and the current device. The worker uses one direct 64-byte report beginning `5A A5 01 01 00 00 00` followed by 57 bytes of A6. The only queue call is serialized with gate cancellation and checks session, sequence, link and deadline. Request identity and all 64 bytes must match within 500 ms. No keepalive, firmware command or retry is sent.
* `CameraEngine.tryWrite` checks the timestamps, then `RawTransaction.pair` hands the image to the flash owner. A reader lease protects analysis and writing. The serial operation thread joins RAW, result and transfer. A manual transaction uses `Processing.writing`, `RawStore.write` and the existing saved-result return through `tryWrite`, audit, gallery and development. JPEG development can finish well after DNG publication. Scan frames stay out of MediaStore.
* `无闪验证` measures five samples each at 1/8, 1/15, 1/24 and 1/30, clamped to the sensor range with duplicates removed, at the sensor’s minimum ISO, and publishes the last dry frame as a normal DNG. It never submits a USB command. Use the host replay utility described in the scan guide to check timing and Bayer data.

A successful transfer only describes the USB operation. Review the RAW coverage result and clipping separately. Strong subject edges, camera motion, unstable ambient light and saturation can make coverage ambiguous. Full coverage does not guarantee usable exposure.

## NX737J validation

All five IDs reached Auto Scan. IDs 0, 2, 3 and 4 confirmed a point. ID 1 recorded twelve ambient-level trials and stopped with **对照未完整照亮，请检查灯、功率与场景**. See the [per-camera results](FLASH_AUTO_SCAN.md#nx737j-measurements-by-camera) for timings, clipping and skipped shutters. The 74 mm example below also exercised manual Sync.

On Android 16, **单帧 DNG → 74 mm → 拍摄设置 · 标准 → 外部引闪 · X3-C** reached camera 3. If the panel shows 3840×2160 and “RAW 尺寸与传感器或有效区域不匹配”, select **切换到兼容的 Camera2 输出**, wait for preview, and reopen the panel. Check for **3 · 32 / 4624x3472 · 1440x1080**, connect X3-C, then choose **自动扫描 · Auto Scan → 已确认，开始扫描**. A manual calibration is unnecessary for Auto Scan.

The direct camera returned no physical ID. GRBG data had 9,248-byte rows, black 64, white 1023 and 2,312 green samples per row. Although rolling-shutter skew was absent from the advertised list, the real results supplied 31,829,850 ns. A 1/8 s ISO 100 dry sequence had 299,970,000 ns lead and zero spread. A manual Sync and a second photograph after applying the confirmed scan setting both decoded pixel-identical to their RAW planes. One intervening dry calibration stopped on ambient drift. Wait for a stable scene before starting a fresh calibration when this happens.

## Xperia validation

### Phase 6J restart proof

On Android 14 the XQ-CQ72 used the existing 6I 10/10 winner. Two force-stop and launcher starts 33 seconds apart on APK `4cf3a085345b96c9dd94618320f9483bb6a268ba1f6fd5d19f14895afaf9aa00` each auto-armed after three dry frames. One press on the first start and rapid duplicate taps on the second gave one 64-byte completion each. Both produced a full-coverage, pixel-matched DNG and a decoded JPEG. Prediction residuals were +53 and +52 ns. A later tap at 4.298 s was blocked. An unsaved 17 mm lens shot normally, 25 mm rearmed automatically, and Restore persisted through another force-stop. The full ledger in `build/device/6j/fire.csv` also includes one earlier pilot shot. See `build/device/6j/report.md` for the warm resume, recovery prompt and final state.

### Phase 6I main shutter

XQ-CQ72 on Android 14, JCam 11.3 APK SHA-256 `bd9b218d14ca6a2530197dbca6294ae25d32ebfbcdaa24a05768c14ab4a0ac42`. A fresh scan of **相机 0 · 25 mm / 活动 2** with the X3-C and user-set AD200Pro 1/64 confirmed **1/15 s, ISO 64, L 27.5 ms**. One tap on Apply returned to the finder with **ISO 64  1/15 s  M** and **X3-C 引闪已启用**. Measured exposure was 66.504 ms and skew was 8.448 ms. All times below use the phone clock on 2026-12-29 CST.

| Action | 64-byte completions | Photograph or effect | Absolute prediction error |
| --- | ---: | --- | ---: |
| Connected, unarmed center shutter | 0 | JCam_20261229_205604_248, automatic ISO 129 | — |
| Auto Scan | 63 | 10/10 at tick 55 | ≤53 ns |
| Apply | 0 | 3 dry frames, automatic return | — |
| Center shutter | 1 | JCam_20261229_210102_953, full | 52 ns |
| Rapid double tap on center shutter | 1 | JCam_20261229_210128_844, full | 0 ns |
| Panel Sync | 1 | JCam_20261229_210156_841, full | 53 ns |
| Main shutter then immediate Back | 0 | Cancelled before reservation, preview restored | — |
| Two history Applies, route rejection, Restore and Disconnect | 0 | Six dry frames, original settings restored | — |

Every synchronized DNG matched all 12,192,768 Bayer samples. All four JPEGs decoded. The three synchronized shots clipped 350,919–356,318 sites. No pending USB transfers remained. **17 mm** and **62 mm** each opened a compatible Camera2 route via the panel. Switching to 17 mm disarmed the 25 mm setting and its Apply was rejected. Only 25 mm was fired in this validation. See the [scan ledger summary](FLASH_AUTO_SCAN.md#phase-6i-xperia-scan) and local `build/device/6i/report.md` and `fire.csv`.

### Earlier Phase 6F

On the XQ-CQ72, all 20 ISO 64 dry samples at 1/8, 1/15, 1/24 and 1/30 had matching timestamps and frame spacing. The widest measured lead spread was 53 ns. Manual controls at 1/8 with L 3 ms and 1/15 with L 27.5 ms each delivered ten consecutive timing-valid full frames. The applied 1/15 DNG matched the sensor plane pixel for pixel, with 1,223,396 saturated sites (10.03%). Check actual exposure separately. Ordinary DNG and JPEG publication was verified again after disconnection and process restart.
