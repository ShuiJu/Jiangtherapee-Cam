# Quality and performance policies (P2h)

**均衡 (BALANCED) remains the default.** It preserves the previous capture search, automatic Night buffering, Nano grant, preview encoding and inspection limits. Select **拍摄设置 → 处理策略** for **质量优先**, **均衡（默认）** or **省资源**. The only new setting is the enum name in the private SharedPreferences file `preferences`, key `processingPolicy`. Missing, empty, unknown, wrong-case and non-string values resolve to BALANCED. There are no numeric preference overrides.

The 48 dp radio rows update the explanation immediately. It quotes the selected probe budget, exposure interval, JPEG encoder setting, inspection size and cache limit. It warns about extra probes, possible file growth, reduced Night overlap and possible Nano refusal. The JPEG number is an encoder parameter on a 0–100 scale. It is neither a quality percentage nor a prediction of file size.

## Operating limits

Each MiB is 1,048,576 bytes. Ranges below are the selectable envelope. All lower device, geometry, pressure and caller limits still apply.

| Control | QUALITY | BALANCED (default) | RESOURCE_SAVER | Bounds and enforcement |
| --- | ---: | ---: | ---: | --- |
| RAW highlight probes | 12 | 12 | 6 | 6–12 maximum submissions, one outstanding. STANDARD makes zero probes. |
| Shared probe deadline | 12 s | 12 s | 6 s | 6–12 s maximum, shortened by any tighter caller deadline. |
| Requested safe/clipped bracket | 1/64 EV | 1/32 EV | 1/32 EV | Stop at or below the ratio `2^(1/denominator)`. Adaptive jump limits remain 1/32–3 EV. |
| DNG-first embedded JPEG quality | 95 | 92 | 85 | 85–95, bounded by the existing full JPEG setting. Fixed 1600 px preview edge. |
| Night input slots | 1–2 | 1–2 | 1 | At most two. REFUSE always wins. Each input still holds exactly 20 frames. |
| Nano GPU RAW aggregate ceiling after DIS | device | device | min(device, 256 MiB) | Device limit is min(OpenCL global bytes / 4, 1 GiB). No guaranteed minimum. |
| Inspection short × long edges | 1024 × 1728 | 1024 × 1728 | 640 × 1024 | Short cap 640–1024 px, long cap 1024–1728 px. Also clipped to the display. |
| Inspection tile cache | 32 MiB | 32 MiB | 16 MiB | 16–32 MiB maximum, actual allocations charged on insertion. |

### Snapshot and evidence

* `Processing.policy` reads the setting. `CameraPower.beforeShot` freezes it alongside the single shutter options before AF wait. Nano and Night use the value already captured by `N7CaptureDiagnostics` when the burst starts. Preview readback, queuing, inference and publication reuse the same job. Each new `RegionInspection` takes an independent snapshot shared with its `RegionReader`.
* `ProcessingModel.Job` carries the policy through live rows, private `processing-v1` checkpoints, interruption and cache attachment. The processing panel shows the label. Old records without the field stay unlabeled. Independent setup, export, orphan and DNG recovery records retain their existing schemas and authority.
* `RawTransaction` writes `processingPolicy` to the RAW metering audit and the single RAW metadata hook for `last-capture.json`. The metering audit also carries a bounded `qualityProvenance` snapshot. In [JCP1](QUALITY_PROVENANCE.md), optional `processingPolicy` is independent of the existing exposure `policy` and `lock`. The snapshot describes the probe stage. Final HAL results remain separate. Legacy records round-trip without inventing a setting.
* The burst report identifies the policy at start. Both merge paths call `N7CaptureDiagnostics.appendRaster` before archive and `n7-processing.json`. Optional `rawGrantInput` and `rawGrantBytes` record the Java grant before any native retry. `nightBuffers` records the actual slot mode after optional allocation. `previewJpegQuality` records a successful thumbnail encode, independent of later packer acceptance. No metrics field grants permission to resume or republish.

## Model-derived costs and failure boundaries

**Metering.** `RawTransaction → MeteredCapture.start → ExposureMetering.Search` applies the same capped budget to the worker timer and monotonic search clock. The frame cap can end the search with the best verified probe. Timeout fails the transaction. A narrower interval can require more probes and may never be reached. STRICT still requires zero clipped sites. HIGHLIGHT still allows at most `floor(active sites / 10000)`. ISO, timestamps, scan cancellation, reader leases and final exposure matching remain mandatory. A different winning exposure can affect captured pixels.

**Preview.** [DNG-first](DNG_FIRST.md) remains separately selected for outputs strictly over 48,000,000 pixels. `DngFirst.thumbnail` changes only the optional sensor-oriented Nano/Night preview compression. The native grid requires the existing 1600 px edge, with the other axis rounded to nearest. ARGB payload is `4 × width × height` for all three policies.

| Source | Preview | Bytes per bitmap |
| --- | --- | ---: |
| 8192 × 6144 | 1600 × 1200 | 7,680,000 |
| 18496 × 13888 | 1600 × 1201 | 7,686,400 |
| Square maximum | 1600 × 1600 | 10,240,000 |

Rotation may hold two such bitmaps, plus stride and codec overhead. The 8 MiB JPEG validation limit, previewless fallback, lossless RGB16 strips, full companion JPEG, original reservation, seal, exclusive claim and DNG streaming checks are unchanged.

Paired Nano preflight uses the same 64 MiB output allowance under all three policies when the [DNG-first](DNG_FIRST.md) switch is enabled and doubled decoded axes produce more than 48,000,000 sites. The setting is captured with the burst. JPEG quality does not change admission. The [4032 × 3024 example](HIGH_MP_OUTPUT.md) needs 2223.88 MiB with deferral and 2570.49 MiB with a companion JPEG. Both retain the same post-DIS export allowance, disk requirement, hard limits and reserve formula. Other modes retain their existing costs.

**Night.** [NightMemoryPlan](NIGHT_RECOVERY.md) still runs before bitmap creation and again before fusion. `NightNet.run` can downgrade an admitted DOUBLE to SINGLE. This removes asynchronous input preparation. REFUSE and mandatory allocation failures still stop the job. One FP32 input costs `20 × 328² × 12 × 4 = 103,280,640` bytes (98.496 MiB), two cost 196.992 MiB. Add the 5,164,032-byte output for **103.421 MiB SINGLE** or **201.917 MiB DOUBLE**. Interpreter arena, mapped files and workspace are separate. A cached second input may await reclamation.

At 4000 × 3000 with zero compact frames, no reuse and no live bitmap, the runtime single and double thresholds are 1,540,230,327 and 1,656,421,047 bytes. One byte under the first always refuses. The earlier conservative capture estimate stays intact even in Saver. The 8192 × 6144 three-reader test fixture needs 7,216,081,623 and 7,332,272,343 bytes respectively before capture. These estimates confer no camera route support.

**Nano.** `N7Job.smali` passes the burst diagnostics to `N7Htp.openJob` and `DngFirst.thumbnail` and uses the same receiver for metrics. The JNI signature of `Job.admitRaw` is unchanged. The paired dev build uses `WINDOWED_V1` with a conservative 256 MiB Java preflight aggregate. [Post-DIS admission](NANO_RAW_WINDOWS.md) first runs with the original resources. Every refusal is final. If an accepted grant exceeds the policy cap, `CaptureBudget.afterDis` repeats the checked calculation with just the aggregate lowered. The native plan still checks exact grant equality. Per-allocation caps, 512 px core, halo, frame count, legacy FULL_ONLY classification for unpaired builds and all pre-shutter checks remain intact.

The sizing fixture uses 4000 × 3000 decoded sites, 20 captured frames, 12 accepted frames and 32 px maximum displacement. It supplies 16 GiB headroom, 8 GiB disk, a 512 MiB max allocation, a 256 MiB RAW allocation and a 1 GiB device aggregate.

| Grant | RAW bytes, `5 × resident sites × accepted frames` | Estimated remaining peak |
| --- | ---: | ---: |
| QUALITY / BALANCED, FULL | 720,000,000 | 2,538,607,954 B |
| RESOURCE_SAVER, WINDOWED 748 × 748 | 33,570,240 | 1,766,374,474 B |

Peak is `working + ceil(working / 8) + 64 MiB`. Required remaining disk stays `58 × decoded sites + 64 MiB = 763,108,864` bytes. Windowing can require repeated uploads. With 100 accepted frames the same window costs 279,752,000 bytes, exceeding 256 MiB. Saver returns PEAK_MEMORY without dropping frames.

**Inspection.** [Regional inspection](REGIONAL_INSPECTION.md) pairs a smaller viewport with a smaller cache so pinned visible tiles fit. With 32 px margin on each side and 256 px square alignment, the largest nominal RGB16 plus ARGB demand is `8 × 6 × 256² × 10 = 31,457,280` bytes or `6 × 4 × 256² × 10 = 15,728,640` bytes. Zoom and sample precision stay identical. Smaller coverage can require more panning and redecoding. Decoder scratch, the one-decoder semaphore and block limits are independent.

**Unchanged paths.** No preset changes FirstRun or BoundedWait deadlines, stream selection, reader reservations, admission arithmetic, JTL journal ownership or recovery actions. JTL retains the 64 Mi-pixel and 512 MiB raster limits, existing RAM/disk checks, worker counts and 48 MiB mapping threshold. `n7MotionWeighting` and `n7NightDngStreaming` remain separate opt-ins, both off by default.

## Host evidence

Run `python -B tools/validate_dev.py --d8`. `AdaptiveMeteringTest` generates five 10,000-site scenes with two seeds and two clipping modes per scene. For each scene it enumerates allowed shutter and ISO steps, counts generated clipped codes independently and compares the highest safe delivered exposure with the best measured probe. The policy comparison uses a stationary test clock. The gap is `log2(oracle exposure / measured exposure)`, using shutter × ISO.

| Policy | Total probes over 20 sweeps | Mean probes | Worst gap |
| --- | ---: | ---: | ---: |
| QUALITY | 117 | 5.85 | 0.00640 EV |
| BALANCED | 103 | 5.15 | 0.01282 EV |
| RESOURCE_SAVER | 94 | 4.70 | 0.01282 EV |

Balanced matched every original adaptive trace. These are synthetic probe counts and exposure gaps. They do not measure Android latency, noise, JPEG quality or RSS. `MeteredCaptureTest` exercises asynchronous scans, both budget boundaries and JCP1. `ProcessingPolicyTest` checks selection, admission, threshold reuse, refusal, recovery state and tile demand. Byte figures above are calculated payloads or estimates.

The P2h host gate compiled 130 app Java files plus the stub, passed 28 JVM programs and D8, and checked 370 smali types, 30 stub types and 189 members. Both overlays applied to that D8 output. Night retained the worker in `v17` at both injected calls. The three changed Nano calls resolved and the merged API 29 assembly contained 1,085 types. All 43 Python tests, six C++ harnesses including the motion probe, and both OpenCL 1.2 syntax variants passed.

## Paired build and device checklist

1. Pair the native libraries and kernels at packaging. Verify the JNI grant, SINGLE entry point, DEX receivers and release overlays again. Keep the previous default pending paired results.
2. Repeat identical RAW inputs and fixed scenes across policies with independent experiments off. Log backend, accepted indices, allocation retry, tensor mode, actual phase durations, total latency, peak RSS, available memory, output sizes and thermal state. Separate cold and warm runs.
3. Compare FULL/WINDOWED and DOUBLE/SINGLE decoded RGB16 samples on fixed inputs, including borders and motion. Separately compare verified exposure, clipping, noise and detail on real captures. Decode the embedded JPEG, check orientation, size and previewless fallback. Exercise optical motion and streaming opt-ins independently.
4. Exercise memory and disk thresholds, unavailable delegates, 20-frame validation, reader retirement, cancellation, process death before and after claim, and repeated recovery. Check that policy changes during AF, queueing, fusion or inspection affect only later operations.
5. Check all three labels, wrapping, 48 dp targets, persistence after restart, inspection coverage and sample parity at multiple rotations and font scales. Defer device performance and output-quality claims until those results are reviewed.
