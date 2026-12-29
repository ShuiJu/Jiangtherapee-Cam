# On-device flash Auto Scan

## Use

Start from the compatible single-frame route and USB connection in [EXTERNAL_FLASH_SYNC.md](EXTERNAL_FLASH_SYNC.md). Fix the phone and choose a stationary, evenly illuminated matte subject. Confirm X3-C readiness and manual 1/64 power on the AD200Pro. The preflight in **拍摄设置 → 外部引闪 → 自动扫描** describes the exposure override, repeated flashes, recycle time and heat risk. Keep the operation in the foreground. Use **取消** to stop. A command already submitted may still fire. Never leave repeated scans unattended.

To scan a particular lens, start with **单帧 DNG → 拍摄设置 · … → 外部引闪 · X3-C → 选择引闪相机**. Tap the owner/sensor entry, wait for preview, then reopen **拍摄设置 · … → 外部引闪 · X3-C**. The [NX737J table](EXTERNAL_FLASH_SYNC.md#choosing-a-camera-on-nx737j) distinguishes the three 36 mm entries. Verify **已选**, **当前**, the RAW size and the active ID. If necessary use **切换到兼容的 Camera2 输出** for this entry and reopen the panel. Choose **连接 X3-C** if disconnected. Tap **自动扫描 · Auto Scan**, check the camera label and safety conditions, then **已确认，开始扫描** once. Each route needs a separate deliberate confirmation. The scan includes dry calibration.

If no valid route exists, tapping Auto Scan with the trigger connected shows the Chinese preflight failure and records a zero-transfer **PREFLIGHT_FAILED** run when writable space permits. It does not arm or replace the previous scan checkpoint. A session, physical ID or USB identity change during confirmation cancels that authorization. Wait for a stable preview and confirm again. If the first two controls produce no full frames, the scan stops with **对照未完整照亮，请检查灯、功率与场景**. A front-facing subject may receive very little of the light aimed at a rear-facing target. Check the RAW measurements before drawing conclusions about delivery.

A scan takes several minutes. It owns the camera while the progress dialog is visible. The phone runs calibration, optical analysis, candidate selection and ranking. Routine scan frames produce no gallery entries. Monitor the actual flash independently for recycle or thermal limits. Losing USB, leaving the activity, an unsafe reading or a recording failure stops the operation. There is no automatic restart.

## Apply and shoot

**首次使用该通道**　选择 **单帧 DNG → 镜头 → 拍摄设置 · … → 外部引闪 · X3-C → 连接 X3-C → 自动扫描 · Auto Scan → 已确认，开始扫描**。请全程看护。扫描通过 10/10 后会自动保存并无闪校准，成功后回到取景。

**以后拍摄**　保持同一镜头和通道，接好已授权的 X3-C。**打开 JCam → 等待「X3-C 引闪已启用」→ 按一次主快门**。无需打开面板、重新扫描或手动应用。校准期间请保持相机和环境光稳定。拍摄后请等待闪光灯回电，至少间隔 4.65 秒。

**停用或恢复**　选择 **拍摄设置 · X3-C 引闪已启用 → 外部引闪 · X3-C → 恢复原设置**，关闭该通道的自动启用。下次需要时，回到相同通道，连接后选择 **上次扫描结果 → 应用并启用主快门引闪**。仅断开连接会释放 USB，保留已确认的结果。

## What survives a restart

* `FlashHistory` keeps a private, versioned preference per owner, selected sensor, active physical ID (including an explicit missing ID), RAW size and preview size for regular Camera2 RAW_SENSOR/PREVIEW. Each points to the actual closed scan checkpoint. An enabled entry and a disabled history entry are distinct. The scan JSON must remain readable. A new scan supersedes automatic use on that exact route. Failure, cancellation or an interrupted record leaves ordinary shooting available. The app never searches older files for an alternate winner.
* A single valid 6I **上次扫描结果** is imported once on upgrade. The former app had no persistent disable bit. Records missing the sensor ID, including the Xperia 6F scan, cannot arm. The last result panel prefers the exact route’s history and can display the latest scan if that route has no entry. A different lens cannot apply it.
* With one permitted X3-C and a saved lens, the normal launcher selects single-frame DNG and can recover the measured Camera2 stream pair through the existing resource checks. A new explicit output choice wins. An explicit launch mode or restored mode is respected. Missing permission does not launch a USB prompt. Grant permission from **连接 X3-C** when needed. A verified clean restart on Android 11+ can skip the usual 5–60 s safe-mode offer. The ≤5 s protection, crashes and unknown exits keep normal recovery.
* Only a complete 10/10 visit with ten matching, timed, full 64-byte completions, closed drift, restored preview and no pending transfer can qualify. Each activation rechecks the live route, ISO and permitted timing interval, then runs three fresh dry RAW bursts. Exposure, skew and frame duration must match the visit, with stable light, lead spread ≤0.5 ms and median lead within 0.5 ms of confirmation. One transient instability can cause one dry retry after preview restoration. A failed check restores ordinary exposure and shows a reason. There is no automatic scan, SYNC retry or queued shutter press.
* Calibration, focus, USB ownership and send permits are session-local. Switching away disarms immediately. A matching return or foreground reopen recalibrates. Shutter, ISO or L edits and Restore disable automatic activation on that route. Each accepted main press still requires its own one-shot gate, a fresh stable preview, live session and USB identity, valid timing window, resource guards and recycle interval. Cold processes conservatively allow for the previous USB wait timeout. The dry check cannot measure actual radio delivery, current light power or recycle readiness.

## Search and limits

`FlashScanController` serializes visits. `FlashScanPolicy` uses 1/8, 1/15, 1/20, 1/24, 1/30, 1/40, 1/60 and 1/125 s, floored to nanoseconds, clamped to the sensor exposure and maximum frame-duration limits and deduplicated. The runtime minimum ISO is fixed for a scan and shown in the confirmation dialog. For each shutter the app measures E and S from the actual RAW capture results. With q = 500,000 ns, C = floor((E+S)/2) and M = 1 ms, feasible ticks are bounded by

```text
lo = max(0, ceil((C + 3.5 ms − E)/q))
hi = min(100, floor((C − 1 ns)/q), floor((C − S − M)/q))
```

Skip a measured E ≤ S, E ≤ S+2M, or empty interval. A geometric skip can close after the first measurement. Each other visit gets a fresh three-frame no-flash calibration after preview settles. The lead spread must be ≤0.5 ms. Sensor exposure, skew and duration must match. Ambient band drift must be ≤1 normalized unit between each pair of calibration frames and against the closing frame. The third frame supplies the optical baseline. Scheduling uses the median lead.

* Screen up to three ticks in ascending and reversed order. Use lower bound, midpoint rounded up and upper bound except for 1/8 (lower, 3, upper ms), 1/15 (3, 18, 27.5 ms) and 1/30 (lower, 3, 11 ms). Clamp and deduplicate. Stop if the first two available shutters (or the sole available shutter) produce no full control frame.
* Refine once at the requested-time midpoint between the fastest passing shutter and its nearest measured faster failure or skip. The 1/60–1/125 interval uses 1/72.
* Confirm at most three distinct 2/2 points. Start at 1/15 if eligible, otherwise 1/8 or the fastest eligible setting. Challenge with faster shutters and preserve a slower fallback if none has passed. Stop each confirmation at its first miss. Commit only after the independent closing frame. Probe untested adjacent winner ticks when at least four reservations and 20 seconds remain.
* Rank confirmed settings by measured exposure, then deterministic requested time for ties. Within a shutter, prefer the accepted seed, longer sampled passing run, nearest sampled midpoint and higher tick. The JSON separates passing samples (`screenRuns`) from contiguous tested half-millisecond ticks (`windows`). Untested gaps have no implied coverage.

| Guard | Limit |
|---|---|
| FIRE reservations, including missed deadlines | 84 |
| Visits / no-flash frames / total RAW | 13 / 52 / 136 |
| Recycle after previous USB completion | ≥2 s in scan, ≥4.65 s for panel Sync and main shutter |
| Last dispatch / absolute disarm | 400 s / 412 s |
| Preview settle / burst / analysis / checkpoint | 3 / 6 / 9 / 3 s |
| Battery | Start ≥25%, stop at ≤20% or a drop of five points |
| Thermal / free space | Stop at SEVERE or higher, or below 256 MiB |
| Starting storage | At least 1 GiB normally, 4 GiB for full validation archive. Full scans also budget the remaining RAW planes at observed size plus 256 MiB |
| Timing failures | Stop on the second consecutive miss |

## RAW evidence

`FlashRawProfile` works before rotation and rendering. RAW-green-v3 maps the 16-bit little-endian plane using its row stride and pre-correction active rectangle. The buffer CFA is shifted for active-only planes. Each row uses the actual number of green samples, including odd widths and origins. Means are black-subtracted and scaled to 1,023 units using the returned white level. Green phases remain separate. Camera white balance is recorded when available and does not scale the linear row test. It counts saturation, newly saturated sites and ≥98% near-white values in R, G1, G2, B order. A fully saturated green row makes the coverage unknown.

For each active row y, subtract the matching baseline mean. Assign the row to floor(12 × y / activeHeight) and divide each band sum by its own count. Every row contributes once, including the last row when height is not divisible by twelve. Let N be the largest pairwise RMS row difference of the three calibration frames. A peak band below max(2, 4N) means ambient-level. Full requires every band above this floor, every row positive and no cutoff. A cutoff requires a change ≥max(4, 6N) and a relative step of at least 1/8 of the weaker adjacent row or 1/4 across a matching green phase two rows apart. Other illuminated profiles are partial. These are empirical scene-dependent thresholds. Clipping is reported separately.

RAW-green-v1 used 1/16 on adjacent rows. On the stationary Xperia setup, a fully illuminated scene edge reached 9.57% adjacent and 18.07% across two rows. A 1/60 s diagnostic showed a genuine cutoff at row 2837 with a 305.56-unit jump and eleven ambient bands. Another showed ambient-only gains within 0.012. Version 2 was fixed before running the manual control series and the scan. The original v1 observations remain recorded. V3 preserves the conservative edge and noise thresholds while generalizing geometry. A strong subject edge can still trigger a partial classification. A dark band can also come from an uneven target. The result describes observed signal change, without estimating when the flash actually emitted light.

## Files and independent verification

App-specific external storage holds `flash-sync/run_<epoch>_<elapsed>.json`, per-shot `<run>_<seq>.json` and selected `.raw` planes. Each manual calibration is a separate run linked from the photograph by baseline ID. Normal mode retains representative samples, including the synchronized RAW plane. Automatic and explicit Apply runs retain dry measurements and row means by default. Use full archiving to keep dry Bayer planes. The APPLY and MAIN_SHUTTER roots include `automaticApply` and `confirmedRunId` in 6J. **验证存档** retains all planes for the session, with row padding. Budget up to 136 planes, about 23.26 MiB each on the Xperia or 30.62 MiB each on NX737J camera 3. Files accumulate across operations. Keep the enabled scan root when moving or removing obsolete evidence.

A temporary file, descriptor sync and atomic same-directory rename protect each checkpoint. The pre-dispatch checkpoint records reservation and pending uncertainty. Interrupted, invalid and unclosed visits cannot recommend a setting. A missing final checkpoint indicates incomplete evidence. Never infer non-submission solely from an incomplete record.

Pull the run, linked attempts and baselines into one host directory. For manual or matrix evidence also copy the named DNG from DCIM/JCam. The Python replay requires numpy, tifffile and imagecodecs. Pass the exact run JSON, excluding individual attempt JSONs. Add `--all-raw` to require every plane.

```powershell
python -B tests/flash_replay.py --all-raw build/device/6g/evidence/<run-id>.json
```

The utility recomputes sensor pairing, timing, tick bounds, optical classification, drift, visits, screening, confirmation identities, ranking, cadence and budgets. It checks retained sensor planes and decodes published Bayer DNGs. For a `MAIN_SHUTTER` SYNC, include the `confirmedRunId` scan and `APPLY` CAL root JSONs alongside the attempts. Replay checks the 10 confirmation IDs, visit drift, fresh three-frame calibration, route, link path and applied E/ISO/L. It cannot independently inspect the physical flash power or establish the actual optical pulse time.

## NX737J measurements by camera

All five camera IDs were individually attempted. The fixed ISO was 100 and the preview was 1440×1080. The rear camera 3 result is from Phase 6G and was replayed alongside a fresh dry check. The other four scans are from Phase 6H. The 36 mm entries have distinct histories and cannot share a calibration.

| Picker item | RAW and CFA | Skew ms | Fastest confirmed 10/10 | Full / partial / ambient | 64 B completed |
| --- | --- | ---: | --- | --- | ---: |
| 相机 0 · 36 mm | 4096×3072 RGGB | 9.221902 | 1/15 s, L 27.5 ms | 35 / 9 / 18 | 62 |
| 相机 1 · 前置 1 | 2304×1728 GRBG | 15.559157 | Control stop, no recommendation | 0 / 0 / 12 | 12 |
| 相机 2 · 26 mm | 4000×3000 RGGB | 25.500004 | 1/8 s, L 3.0 ms | 40 / 15 / 6 | 61 |
| 相机 3 · 74 mm | 4624×3472 GRBG | 31.829850 | 1/8 s, L 45.5 ms | 28 / 19 / 0 | 47 |
| 相机 4 · 36 mm | 4096×3072 RGGB, active 0 | 9.221902 | 1/8 s, L 3.0 ms | 37 / 9 / 21 | 67 |

At 1/125 s the measured exposure was shorter than skew on each rear route. Cameras 2 and 3 also skipped 1/40 and 1/60 for this reason. Camera 3 skipped 1/30 for insufficient margin. The front scan stopped after 1/8 and 1/15, with six ambient-level trials per shutter. It did not visit faster speeds. No USB timing miss occurred in the five scans. The 249 scan completions exclude two manual Phase 6G photographs.

In this setup the 10/10 winners clipped 4–7 photosites per frame on 0, 39,981–41,904 on 2, zero on 3 and 8–13 on 4. Check highlight detail even when every row shows illumination. Results depend on the scene and flash setup. Use a fresh scan when either changes. Route aliases 4/0, 4/2 and 4/3 refer to the same physical sensors via a different output path. The measurements above apply only to the stated entries. Detailed logs are in the local `build/device/6h/report.md` and `fire.csv`.

## Phase 6I Xperia scan

On the XQ-CQ72 select **单帧 DNG → 25 mm → 拍摄设置 · 标准 → 外部引闪 · X3-C**. Check **相机 0 / 活动 2**. The matching route has 4032×3024 RAW and 1920×1440 preview. Phase 6J imports this exact 6I winner automatically. The [restart tests](EXTERNAL_FLASH_SYNC.md#phase-6j-restart-proof) used the original scan without additional scan flashes. To obtain a new result use the supervised Auto Scan procedure above. The previous 6F JSON lacks the selected sensor field. The device retains it for evidence.

The installed APK SHA-256 was `bd9b218d14ca6a2530197dbca6294ae25d32ebfbcdaa24a05768c14ab4a0ac42`. Run `run_1798549014019_95565037749187` lasted 211.347 s. All 63 reservations completed at 64 bytes with valid timing. The scan recorded 42 full, 12 partial and 9 ambient-level frames, plus 49 dry measurements. Minimum recycle gap was 2.370560520 s. Visit 10 confirmed **1/15 s ISO 64 L 27.5 ms** on attempts 83–92, with closing drift 0.067771 on attempt 93. Faster challenges at 1/60 and 1/24 stopped at 0/1 and 1/2. No interval existed at 1/125.

The first Apply measured a 183,521,354 ns median lead and 52 ns spread. It fired zero times. Two main-shutter photos and one panel Sync raised the total to **66 completed FIRE**. All three had full coverage, matching RAW/DNG pixels and decodable JPEGs. Back, route switching and automatic recalibrations added zero. See the [per-action results](EXTERNAL_FLASH_SYNC.md#phase-6i-main-shutter) and `build/device/6i/fire.csv`. The 17 mm and 62 mm entries were checked for discovery only. Do a separate scan for each. Power, radio delivery and light output remain operator checks.

## Earlier Phase 6F Xperia result

The 2026-12-29 XQ-CQ72 run `run_1798497746954_44297977997977` took 224.92 seconds. All 113 RAW planes were independently replayed. Of 64 reservations, 63 completed and one missed the submission window. The scan measured 42 full, five partial and 16 ambient frames. The 1/125 shutter had no common interval. Only **1/15 s, ISO 64, L 27.5 ms** reached 10/10 with a valid closing check. Attempts at 1/40 and 1/30 failed confirmation, while some faster sampled points remained provisional. A subsequent manual DNG at the applied values passed full coverage and showed substantial clipping. Results depend on the camera, scene and flash setup.
