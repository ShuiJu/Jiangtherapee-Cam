# RAW channel clipping view (P2c)

## Controls and availability

The simplified camera sheet retains the saved `rawClippingView` preference and omits the original recording switch and detail sheet described below. When enabled, Night (11) records the selected RAW probe in the private metering audit just like Nano.

Open **拍摄设置 → 曝光保护**. **RAW 通道裁切图** stores a boolean in the private `preferences` file under `rawClippingView`. Missing or non-boolean values mean off. **查看通道裁切记录** opens a scrollable detail sheet with a fixed return control. It reads the two private audits once on a background thread. Open the sheet again for a fresh snapshot. No finder overlay, extra capture, preview histogram or persistent image is involved.

The switch controls recording and displaying spatial data. The manual detail action can still show measured channel totals with the switch off. An old map remains private until the next metering audit replaces it. Re-enabling the switch can display that dated record. The current shutter and historical measurements are labeled separately.

| Shutter or data source | What can be reported |
| --- | --- |
| Automatic single RAW, Nano or mode 11 Night with 高光优先 or 严格高光保护 | Measured probes. The optional grid is collected in the same scan. |
| Standard exposure, including the minimum ISO lock | No highlight probe. The ISO lock alone does not run a scan. |
| JPEG-only, vendor Night (7), vendor multi-frame (9) | No supported probe. These paths have no matching sensor measurement or use independent exposure control. |
| Manual exposure, unavailable sensor controls, unverified packed white, unsupported path or insufficient reader depth | The existing admission reason from `RawTransaction.problem` applies. |
| No measured frame, unreadable file or legacy record | Show a reason or the available measured values. Missing spatial data has no map. |
| Earlier measurement after a mode or camera change | The dated probe remains historical. The figure does not describe the current preview or an unmeasured burst frame. |

`PowerPanel` reads the toggle and propagates it to `CameraPower`. The worker snapshots it in `beforeShot` alongside the exposure policy before waiting for focus. The existing `MainActivity.powerShotMode()` distinguishes an armed burst from the single shutter available in a multi-frame mode. The switch does not change shot admission, exposure search, frame count, white thresholds, deadlines or capture ownership.

## Sensor measurements

`Camera2Metering.deliver` still verifies the sensor geometry, active crop, RAW format and white level against the matching physical result. `MeteredCapture` passes the shutter option to `RawHighlightMeter.scan`. A site counts once if its unsigned code is **at or above the effective white level**. The four lanes are R, G1 on the red row, G2 on the blue row and B. Each percentage uses that lane's actual number of active sites. Odd crops can give different denominators. A missing lane has no percentage.

- The policy applies across all active sites. 高光优先 permits `floor(activeSites / 10000)` clipped sites. 严格高光保护 permits zero.
- Rank skips the permitted upper tail and caps the following highest code at white. The existing `CameraAdvice.highlight` reports `log2(white / rank)` EV when rank is positive. Rank zero has no EV value. Black is reported separately and is never subtracted from this code-value measure.
- For supported RAW_SENSOR probes with the option enabled, the matched dynamic black values take priority. A missing or invalid vector falls back to the fixed black pattern. Both Camera2 vectors use sensor 2×2 row order. Slot `i` maps to lane `i XOR sensorCfa.redPhase` before any crop. Only complete finite vectors in [0, white) are accepted. Missing black metadata never rejects a probe. The winning probe's levels also populate the existing JCP1 `probeBlack` field when a provenance record is built.
- The sheet reports the sensor's actual probe exposure time and ISO. It uses the best measured exposure when available, otherwise the last measured attempt with its failure detail. A protected single can reuse the accepted frame. Matching a burst's exposure cannot establish identical clipping. Final RAW provenance remains separate.
- Channel bars share a linear scale from zero to the largest observed channel fraction in this record. The sheet gives the numerical scale and absolute counts. An all-zero result has empty bars.

## Spatial measurement

`RawLayout.sensorPlane` already shifts the CFA for an active-only input. For a full sensor plane the scanner uses the original plane coordinates. At the active origin the resulting phase is `layout.cfa.shifted(left, top)`. For an active coordinate (x, y) the lane is `activeCfa.redPhase XOR (x & 1) XOR ((y & 1) << 1)`. This handles RGGB, GRBG, GBRG and BGGR without shifting an active-only input twice.

A grid has `C = min(64, width)` columns and `R = min(48, height)` rows. Each clipped site increments exactly one lane at `(floor(x*C/width), floor(y*R/height))`. The scanner visits the original plane once, preserving its buffer position. The map is absent by default and in STANDARD. The upper bound is 12,288 integers, or 48 KiB per probe, with up to 12 probes per search. Only one probe's map reaches disk.

The view displays the active area in sensor order with a top-left origin. The user can select all sites or a single lane. Each solid rectangle represents a measured cell. Dark gray means zero. Positive counts run from dark orange at one to bright orange at the displayed maximum. When the maximum is one, all positive cells are bright orange. All-zero grids are labeled explicitly. There is no interpolation, orientation guess or alignment to a live preview.

## Audit files and validation

`RawTransaction.log` uses the existing `RawStore.audit` writer in the app files directory. `last-raw-metering.json` gains `recordedMs` in wall-clock milliseconds at transaction creation. Legacy records use the audit modification time. A normal unprotected shot may leave this audit unchanged.

The original `mode`, `count`, 1-based `best`, `failure`, `probes` and `finals` remain usable. A best value of zero selects the last measured probe for display. Per-probe `channels` retain names, denominators and clipped counts. The optional `rawClipping` object is added only to the private disk copy. Embedded shot metadata and multi-frame report text do not receive the grid.

| Version 1 field | Meaning |
| --- | --- |
| `version`, `probe` | Format version 1 and 1-based index matching the displayed measurement |
| `width`, `height`, `cfa` | Active dimensions and Bayer phase at that origin |
| `black`, `dynamicBlack` | Optional four black values in R/G1/G2/B order and their dynamic or fixed origin |
| `cells` | Standard Base64 of ordered big-endian pairs. Each pair contains an unsigned 16-bit slot and a positive 32-bit count. Slot is `4 * (row * C + column) + lane`. Omitted slots are zero. An empty string is a measured all-zero map. |

The sparse encoding is bounded at 98,304 Base64 characters. If the pretty-printed extended audit exceeds 128 KiB, the writer retains the baseline audit alone. `ClippingDiagnostics` reads at most 128 KiB per file and rejects bad UTF-8, duplicate keys, malformed input, nesting beyond 12 or more than 4,096 JSON values. Unknown fields are ignored within those limits. It validates the selected probe, four unique lanes, counts, rank and policy. Map checks include version, probe association, ascending unique slots, per-cell Bayer capacity, exact channel denominators and conservation of all four clipped totals. Invalid optional data leaves independent baseline counts usable.

## Linear RGB encoding

The separate **上次多帧 DNG 编码** section reads `n7-processing.json` with its own file time. The files can originate from different shots. `N7CaptureDiagnostics.appendRaster` supplies `dngNegativeSamples`, `dngHighlightSamples`, `dngNegativeLoss` and `dngHighlightLoss` for extended native metrics. `CaptureProvenance.Raster` validates the split and the recorded aggregate when present. These are linear RGB component counts and summed excursions below the [encoder floor](REGISTRATION_NOISE.md#final-raster-metrics) and above one. A legacy aggregate cannot determine the split. No RGB measurement supplies a RAW count or a map cell.

## Verification boundary

The host gate compiled 118 Java sources and passed 24 JVM programs, ABI validation and D8. `RawClippingTest` covers all four sensor phases and crop parities, full and active-only buffers, padded rows, thresholds, percentages, level order, headroom, sparse and dense maps, invalid local capacity, malformed and legacy audits, mode availability and independent raster evidence. `MeteredCaptureTest` verifies image-free grid and probe-only level retention through the asynchronous burst handoff.

P2c changes Java only. Both release transforms succeeded in memory on the new DEX. The Night worker receiver retained the P2b offsets `01d6`, `0248`, `0278` and `0287`. Device checks remain for actual CFA and dynamic-level metadata, odd sensor crops, known clipped targets, map orientation, large fonts, storage interruption and scanner latency under saturated high-resolution workloads.
