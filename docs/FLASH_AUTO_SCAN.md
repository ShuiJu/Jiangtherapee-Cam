# On-device flash Auto Scan

## Use

Phase 6K and later use one external-flash switch. Start with a compatible single-frame Camera2 RAW route, connect the X3-C and enable external flash. Check the selected lens and the trigger's USB permission. A saved calibration belongs to one owner, sensor, active physical ID, RAW size and preview size. It must still pass the live route and timing checks.

With no valid saved setting, the first shutter press starts Auto Scan and can fire repeatedly. Before pressing, fix the phone, aim at an evenly lit stationary matte surface, set the AD200Pro manually to 1/64 and check readiness. Keep people out of the flash path. Stay in the foreground and monitor temperature and recycling. Cancel with **取消**. An already submitted command can still fire. The phone cannot measure flash power, charge or optical pulse time.

A successful scan restores preview and saves a closed 10/10 block. Wait for **X3-C 引闪就绪**. Each subsequent main shutter press uses the saved timing, two stable preview readbacks, a fresh one-shot permit and a 4.65 s recycle guard. An early press cannot queue a future shot. A timed SYNC photograph has no dark baseline or optical coverage verdict. Change of route or link invalidates the live arm.

`FlashHistory` still imports compatible 6I records and reads schema 2 RAW-green-v3 records from 6K. `FlashRunStore.confirmed` requires ten linked, timed, full 64-byte completions at the winning tick, a valid closing drift frame, restored preview and no pending transfer. The optional `config.search` field selects the replay algorithm. Older archives without this field keep the original search order in replay.

## Search and limits

`FlashScanController` serializes visits. `FlashScanPolicy` uses 1/8, 1/15, 1/20, 1/24, 1/30, 1/40, 1/60 and 1/125 s, floored to nanoseconds, clamped to the sensor exposure and maximum frame-duration limits and deduplicated. The runtime minimum ISO is fixed for a scan and shown in the confirmation dialog. For each shutter the app measures E and S from the actual RAW capture results. With q = 500,000 ns, C = floor((E+S)/2) and M = 1 ms, feasible ticks are bounded by

```text
lo = max(0, ceil((C + 3.5 ms − E)/q))
hi = min(100, floor((C − 1 ns)/q), floor((C − S − M)/q))
```

The physical intersection of all rows is [S, E] relative to the first row. Sending at C − L puts the pulse at C only if the effective delay equals L. Even a perfect full-frame observation merely constrains the delay to a window of width E − S, before margins, jitter and pulse duration. Do not infer a point estimate or guaranteed delivery from it.

`FlashScanPolicy.scan` uses `stop-ladder-v1` on the clamped grid.

1. Start at the second longest available exposure (normally 1/15 s). Test 27.5 ms, then 3 ms if necessary. Clamp each delay to the measured bounds and skip duplicates. A miss rejects that point immediately. A 2/2 pair ends screening at that shutter.
2. From a passing shutter, try the legal request nearest half its exposure. Prune candidates with no possible interval even at request + 0.5 ms using the last measured S. Project the passing tick into the new measured interval. Repeat only after another 2/2. Each visited shutter remeasures E, S and duration. Skip after one dry capture for E ≤ S + 2M or empty bounds.
3. Give up to two screened candidates independent confirmation visits, fastest measured E first. A single miss ends a block. On failure, spend remaining blocks (three total) at the widest exposure with 3 ms, the upper bound and the lower bound, excluding tested offsets. A single-exposure grid also tries 27.5 ms first.
4. Stop on the first valid 10/10. There is no midpoint refinement or neighbor sweep. A skipped speed or a different delay might also have worked. The result is the fastest confirmed setting on this search path. No full controls yields `CONTROL_FAILED` when a transfer was possible.

Two matching dry bursts supply a screening baseline, pairwise noise and midpoint lead. Confirmation uses three fresh dry bursts and the median lead. Require lead spread ≤0.5 ms, consistent E/S/duration and preview skew, stable calibration pairs and a closing dark check with band drift ≤1. A failed or interrupted visit contributes no passing points.

Within a visit, estimate camera preparation from the smallest observed reservation-to-submit interval plus its L. Subtract the next L, two frame periods and 1 ms. Clamp the overlap to 0–1 s. Only camera preparation can start early. `FlashGate.consume` still checks elapsed time since the prior USB completion under the queue lock. A short prediction can lose a trial. It cannot shorten the recycle guard.

| Guard | Limit |
|---|---|
| FIRE reservations, including missed deadlines | 84 |
| Visits / no-flash frames / total RAW | 13 / 52 / 136 |
| Recycle after previous USB completion | ≥2 s in scan, ≥4.65 s for the main shutter |
| Last dispatch / absolute disarm | 400 s / 412 s |
| Preview settle / burst / analysis / checkpoint | 3 / 6 / 9 / 3 s |
| Battery | Start ≥25%, stop at ≤20% or a drop of five points |
| Thermal / free space | Stop at SEVERE or higher, or below 256 MiB |
| Starting storage | At least 1 GiB and enough for an observed plane above the 256 MiB floor |
| Timing failures | Stop on the second consecutive miss |

## RAW evidence

`FlashRawProfile` works before rotation and rendering. RAW-green-v3 maps the 16-bit little-endian plane using its row stride and pre-correction active rectangle. The buffer CFA is shifted for active-only planes. Each row uses the actual number of green samples, including odd widths and origins. Means are black-subtracted and scaled to 1,023 units using the returned white level. Green phases remain separate. Camera white balance is recorded when available and does not scale the linear row test. It counts saturation, newly saturated sites and ≥98% near-white values in R, G1, G2, B order. A fully saturated green row makes the coverage unknown.

For each active row y, subtract the matching baseline mean. Assign the row to floor(12 × y / activeHeight) and divide each band sum by its own count. Every row contributes once, including the last row when height is not divisible by twelve. Let N be the largest pairwise RMS row difference of the visit’s calibration frames. A peak band below max(2, 4N) means ambient-level. Full requires every band above this floor, every row positive and no cutoff. A cutoff requires a change ≥max(4, 6N) and a relative step of at least 1/8 of the weaker adjacent row or 1/4 across a matching green phase two rows apart. Other illuminated profiles are partial. These are empirical scene-dependent thresholds. Clipping is reported separately.

RAW-green-v1 used 1/16 on adjacent rows. On the stationary Xperia setup, a fully illuminated scene edge reached 9.57% adjacent and 18.07% across two rows. A 1/60 s diagnostic showed a genuine cutoff at row 2837 with a 305.56-unit jump and eleven ambient bands. Another showed ambient-only gains within 0.012. Version 2 was fixed before running the manual control series and the scan. The original v1 observations remain recorded. V3 preserves the conservative edge and noise thresholds while generalizing geometry. A strong subject edge can still trigger a partial classification. A dark band can also come from an uneven target. The result describes observed signal change, without estimating when the flash actually emitted light.

## Files and independent verification

App-specific external storage holds `flash-sync/run_<epoch>_<elapsed>.json`, per-shot `<run>_<seq>.json` and representative scan planes. Retain the scan root for history. The serialized writer uses descriptor sync and same-directory atomic replacement. Pre-dispatch checkpoints preserve uncertainty about a pending submission. Never infer non-submission solely from an interrupted record.

In 6L, `settleNs` is per visit. Attempt timings include `recycleWaitNs`, `preCheckpointNs`, `profileNs`, optional `planeWriteNs`, `evidenceNs` and `postCheckpointNs`. Earlier roots only bound these costs. `savedNs` precedes the per-shot evidence write and post-checkpoint.

```powershell
python -B tests/flash_replay.py build/device/6g/evidence/run_1798545246710_5377606788818273.json
python -B tests/flash_scan_compare.py
```

The independent replay needs NumPy and the shot JSONs. Add `--all-raw` for historical archives containing every plane. For SYNC include the referenced scan and DNG, plus any legacy Apply baseline. DNG checks need tifffile and imagecodecs.

The comparison uses the local JDK and seven historical scans. It feeds the production policy only the next recorded trial at the requested phase, exposure and tick. Missing trials fail the comparison. It checks the independent Python search order, all winning IDs and the failed control. For two-frame screening it retains the last two dry samples and recomputes noise and prediction error where sidecars exist. The latest 6K scan has only its root. Times reuse recorded reservation-to-save costs, visit boundaries, non-recycle gaps and the restoration tail. Recycle waits use the new overlap and measured median wake-up overhead. No speed credit is given for faster row reads or smaller JSON. Reordering and tighter cadence can change real outcomes.

The following measurement sections describe earlier builds and their historical controls.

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
