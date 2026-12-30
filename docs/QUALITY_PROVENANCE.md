# Adaptive RAW metering and per-job provenance (P1a–P1b)

`MeteredCapture` uses the adaptive search. `CaptureProvenance` is a pure-Java snapshot and codec. The integration contract below targets the smali-first 11.3 engine at `05d54f0`. P2h writes a metering-stage JCP1 snapshot to the RAW audit. The full multi-stage snapshot and file embedding remain separate work.

## Exposure decision

For `N` active photosites the allowed count `A` is zero in STRICT and `floor(N / 10000)` in HIGHLIGHT. `RawHighlightMeter.scan` counts **all** codes at or above the frame's effective white level, by Bayer channel. `tailCode` is the (A+1)th brightest observed code. A zero allowance needs only a maximum. Otherwise a single histogram covers the code domain, at most 256 KiB. The existing `rank` stays capped at white.

`Search.observe(time, iso, stats)` checks the exact global count. Only a verified probe can replace the winner, ranked by returned shutter × ISO. `Search.next()` proposes a request relative to that last probe's delivered exposure.

- For a safe tail or measurable excess above white, scale by `0.995 * (white - 1) / tailCode`. Limit the directional move to 1/32 through 3 EV before mapping to discrete sensor steps.
- At a clipped white or code ceiling with no safe bound, the worst channel's clipped fraction selects a 0.5, 1, 2 or 3 EV reduction at cutoffs 0.1%, 1% and 25%. This heuristic never changes the global allowance.
- Bisect in log exposure for unreliable signals, complete saturation, conflicting measurements or a projection outside the remaining interval. After four unsafe probes try the physical minimum. Stop on adjacent steps, the [policy](QUALITY_PERFORMANCE_POLICY.md) bracket (1/64 EV for QUALITY, otherwise 1/32 EV), the probe cap or the monotonic deadline. A budget-limited or noisy search has no global optimality guarantee.

Requests increase shutter at minimum ISO before increasing gain. A locked search has no gain steps. Preserve the [result and lease checks](POINT_AF_METERING.md), including per-frame Nano result verification and STANDARD bypass. Each image-free `Diagnostics.probes` entry pairs `prediction.source` and the applied `offsetEv` with its own exact `accepted` result. The seed has offset zero.

## JCP1 record

Use `CaptureProvenance.begin(id, route.stableId(), stream.outputId, mode)` at admission. One stage owns a mutable builder. Pass `build()` across threads and use `toBuilder()` for the next stage. The snapshot retains no session, image, buffer, Throwable or mutable caller arrays. Continue to gate callbacks with the live `CaptureIdentity`. The compact ID is for correlation only.

`encode()` emits one ASCII line, `JCP1|key=value|...|end`, capped at 2048 bytes. Keys are sorted. Omitted fields are unknown, including booleans and zero-capable counters. Text fields use unpadded URL-safe Base64 of UTF-8, limited to 256 UTF-16 code units each. `decode()` ignores unknown well-formed keys and rejects duplicates, unsupported versions, truncated framing, malformed known values, invalid ranges and oversize records with `IllegalArgumentException`. The minimal record is `JCP1|end`.

| Fields | Meaning |
| --- | --- |
| `job`, `physical`, `route`, `output`, `mode` | generation.openRequest.shot, three opaque text IDs, SINGLE_RAW / JSR_SF / NANO / NIGHT |
| `request`, `actual`, `policy`, `lock` | Final request and verified result as shutter ns,ISO pairs, metering enum and minimum-ISO lock |
| `processingPolicy` | Optional QUALITY / BALANCED / RESOURCE_SAVER setting, independent of the RAW clipping rule. Absent for older snapshots. |
| `rawCfa`, `rawWhite`, `rawSites`, `rawClips`, `rawBlack` | Final sensor measurement at active origin, effective white, active sample count, four clipped counts and four black levels in the same code domain. Vector order is R, green on red row, green on blue row, B |
| `probeRequest`, `probeActual`, `probeCfa`, `probeWhite`, `probeSites`, `probeClips` | Best measured probe, independent of final capture. The sensor codec also accepts optional `probeBlack` |
| `probes`, `best`, `jumps`, `passed`, `fallbacks`, `firstJump`, `firstEv` | Completed probes, one-based best index, adaptive attempts, exactly safe jumps, bisection/minimum requests, first adaptive source and applied EV |
| `captured`, `accepted`, `used`, `overlap`, `residualPx`, `sharpness` | Frame counts, overlap fraction, nonnegative registration residual in sensor pixels and sharpness score |
| `referenceIndex`, `geometryReferenceIndex` | Zero-based photometric winner and DIS anchor in the selected input burst, each less than `captured` when present |
| `motionP95Px`, `medianResidual`, `inlierFraction`, `exposureEv` | Displacement in RAW pixels, photometric error and agreement in [0,1], signed exposure offset from burst median in EV |
| `noiseMethod`, `noiseLevel`, `noiseVariance`, `noiseExpected` | ISO / TEMPORAL / NEIF / MIXED, evaluation signal in [0,1], estimated variance and optional known target in normalized RAW squared units. The decoded `noiseError` is estimate minus target, absent if either is unknown |
| `backend`, `input`, `compute`, `cpuFallback` | FULL_ONLY / WINDOWED_V1 capability, confirmed NONE / FULL / WINDOWED input, CPU / GPU / HTP / NPU / MIXED and explicit fallback status |
| `negative`, `highlight`, `negativeLoss`, `highlightLoss` | Final linear RGB sample counts and optional summed excursions below the [encoder floor](REGISTRATION_NOISE.md#final-raster-metrics) and above 1. A loss requires the matching count and is zero exactly when its count is zero |
| `meterNs`, `captureNs`, `processNs`, `exportNs`, `elapsedNs`, `reason` | Monotonic durations in ns and optional terminal refusal/failure text. Stages may overlap |

## Integration points

1. **Camera worker.** At `CameraEngine.captureAfterFocus` freeze the shot. At `MeteredCapture.Listener.complete` apply `metering(outcome.diagnostics)`. After successful verification use `capture(requested, actual)`. Only a selected single reuses the winning probe's `raw(stats, black)`. For a burst record independently measured reference RAW or leave it absent. Source black levels from matched physical metadata, reordered and converted to the scanned code domain.
2. **Burst and audit.** Carry the snapshot through `CameraEngine.submitJsrSfBurst`, `JsrSfBurst.result` and `select`, retaining original indices. Pass it into `writeN7Burst` before the Night/Nano split at CameraEngine lines 20865/20872. Add `qualityProvenance` to the JSON used by `NanoArchive.captureInfo` and `RawStore.audit` at 21224/21226. Append the encoded line via per-job `N7CaptureDiagnostics.stage` before `finish`. Keep device-wide `N7Diagnostics.collect` separate. Use the winning `CaptureLifecycle` terminal event for failure or refusal and total elapsed time.
3. **Processing.** In `N7Htp.Job.admitRaw` record post-DIS counts and backend capability. A native allocation retry can change the input strategy, so only record confirmed input. Read `Job.backend()`, `diagnostics()` and fallback events after fusion. In `NightJob.merge` record `htp.backend()` and the verified 20-frame contract. Update processing metrics before `archive.processed` and `RawStore.audit` in both merge paths.
4. **Publication.** Put the pre-publication snapshot in the JSON passed to `RawStore.publishFiles` (N7Job line 3843 and NightJob.merge). This reaches `RawStore.Saved`. Later file embedding belongs at `RawStore.write` / `writeBurstFrame` DNG descriptions, both jobs' `addExif` before `saveAttributes` and ICC replacement, and `startDng` before the atomic `n7-dng.json` rename. Retain final publication timing and failures in the terminal audit.

## P1b mapping

See [registration, calibration and raster metrics](REGISTRATION_NOISE.md) for the producer contracts. `CaptureProvenance` remains a per-job codec. The new fields are optional in JCP1 and share its 2048-byte limit. Keep individual measurements in the alignment log and processing JSON.

- Use `registration` for actual frame counts, median overlap across auxiliaries and selected sharpness. `accepted` counts the flags actually published, including all 20 on Night. Set `used` only after fusion. Leave `residualPx` absent unless a geometric error was measured. Call `quality` with the two indices, median of the auxiliary motion P95 values, median residual and inlier fraction across non-winners, and the winner's exposure offset. Leave empty aggregates absent. Retain the mapping from selected indices to original Camera2 requests separately.
- Use `noise` for the method and variance at a stated level, normally 0.18. Use MIXED for combined sources. Leave the target absent on real captures without calibrated ground truth. Synthetic errors belong to the host report.
- Use `raster(nativeMetrics)` at processing completion. It snapshots 37-slot data and clears the split fields for 33-slot legacy arrays. `raster(negative, highlight)` supports counts alone and clears prior losses. Never infer the split from slot 16 or from the RAW meter.

The two processing paths already export the split metrics through `N7CaptureDiagnostics.appendRaster`. Threading the complete JCP1 snapshot through capture, audit and publication remains a separate integration step. P1c defines and validates stream metadata in `mobile-jsr-sf/n7_dng.py` (`stream_rows`, `finish` and `write_header`), preserving existing description checks, codec tag 305, lens data and header bounds. Keep the Night release overlay anchors intact.
