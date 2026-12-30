# Registration, RAW noise and linear DNG clipping (P1b)

[P2g motion weighting](MOTION_WEIGHTING.md) adds optional Nano confidence multipliers through a separate per-job file. The binary Classic contract and Night behaviour described below remain unchanged.

## Registration producer and consumers

`mobile-jsr-sf/n7_align.py` consumes decoded frames in their existing order. A nonzero `n7_dis_frame` status or any non-finite flow component still aborts registration before publication. For multi-frame jobs `N7_DIS_NEON` retains the backend, thread, scratch, levels, timing and `accepted` keys. `qualityMs` covers validation, sampling and selection separately from `refMs`, `auxMs` and `computeMs`. `registrationMs` covers the complete operation including waits. The single-frame `N7_REFERENCE` fast path reports both indices as zero without claiming measured DIS quality.

The **geometry reference** is selected input 0. DIS caches its pyramid. Native `readClassic`, the deghost reference `0.f32`, NEIF, `N7TemporalNoise`, render calibration, camera metadata and `n7_dng.finish` all depend on that order or on `0.dng`. The **photometric reference** is the ranked frame used for agreement tests in those common coordinates. Read `geometryReferenceIndex`, `referenceIndex` and `frameQuality[referenceIndex]` from the log. Indices address the selected burst, before any native compaction. Moving the physical anchor would require coordinated changes before DIS and metadata extraction.

### Measurements

- `frame_quality` samples up to 32 evenly spaced complete 16-pixel cells per axis. Native `dis.cpp` gives reference-to-source motion in RAW pixels at centers `7.5 + 16i`. The median and P95 Euclidean lengths use the sampled nodes. `motionMaxPx` scans the full grid, including edge cells, to catch isolated excursions.
- Use the existing per-phase linear DIS LUT divided by 15359, before the guide transfer curve. Average each complete 2×2 Bayer quad. On unwarped 20×20 RAW patches, let `L` be the pooled mean and `E = log2(max(L, 1/1024))`. `exposureEv = E - median(E)` estimates relative scene brightness. It can also respond to framing or illumination changes.
- On the resulting 10×10 quad means, take horizontal and vertical first differences. Let `C` be the mean product of horizontal differences on adjacent rows plus the mean product of vertical differences on adjacent columns. Let `P` be the sum of the two mean squared differences. `sharpness = C / max(.02, L)^2` when `C > .08 P`, otherwise zero. Correlation suppresses independent noise on flat patches.
- Round each sampled displacement to a whole Bayer quad and read an 8×8 RAW patch in the source. `overlap` is the fraction with complete support. Retain four 4×4 quadrant means per node. `commonOverlap` counts nodes supported by both the candidate and photometric winner divided by all sampled nodes. At shared nodes, scale each side by `2^(min(Ea,Eb)-Eside)` for comparison only. `medianResidual` is the median absolute difference across quadrant means and `inlierFraction` is the share at or below 0.08. Empty support yields residual 1 and inlier fraction 0. These linear intensity errors have no pixel units.

### Selection and application

1. Flag `overlap` below 0.70, `motion` when P95 exceeds 0.18 or maximum exceeds 0.50 times the shorter RAW side, and `exposure` for deviations over 0.65 EV from either the burst median or frame 0.
2. When at least three inputs including 0 pass those checks, use the per-quadrant median of valid warped samples scaled to the burst median exposure for screening. Otherwise compare to frame 0. Flag `consensusMismatch` or `anchorMismatch` for residual above 0.06 or inliers below 0.65. This lets a sharp majority survive a blurred geometry anchor.
3. Among passing candidates maximize `sharpness / (1 + (4*motionMedianPx + motionP95Px)/shortSide + abs(exposureEv))`. Exact ties favor the earliest index. Fall back to index 0 if no candidate passes. Decisions use unrounded values.
4. Compare every input to the winner. Flag `referenceMismatch` for common overlap below 0.55, residual above 0.06 or inliers below 0.65. Flag `blur` below 20% of winning sharpness when the winner scores at least 0.0005 in sharpness. `qualityWeight` is binary, 1 for `pass` and 0 for any issue. `reasons` lists the tests and `decision` records actual handling.

| Route | Applied behavior |
| --- | --- |
| `nanoBinary` | Always retain the `geometryAnchor` at 0. Each auxiliary is `accepted` or `skipped` according to its weight. The existing atomic `n7-classic.bin` contains N one-byte flags then **all** N little-endian float32 XY grids of shape `ceil(h/16) × ceil(w/16)`. Native `readClassic` compacts selected RAW indices, motion and noise together. NEIF and Java temporal sampling use these flags too. Tile layout, window bounds logic, network inputs and learned confidence remain unchanged. There is no fractional weight channel. |
| `nightDiagnostic` | `NightJob` creates `night.flag` before launching alignment. Every decision is `diagnostic` and all 20 flags remain 1, including for noise estimation. Native Night checks every flag. The existing 0↔9 tensor mapping and FP32 shape are unchanged. A 20-frame Nano job without the marker still uses Nano gating. |

The log is available to the existing job diagnostics and Nano archive. `n7_dng.py` uses the original reference and render metadata. It does not select frames. The sparse tests can miss localized motion, repeated textures or an exposure change shared by the entire burst. The thresholds are host-tested heuristics. Measure rejection rates, reference stability, latency and image quality on real bursts before release.

## Noise evaluation

Run `python -B tools/n7/noise_calibration.py` for JSON on stdout. The helper compiles only `TemporalNoiseProbe.java` and the production `N7TemporalNoise.java` into a temporary directory. Both the JVM probe and `n7_align.measure_noise` / `neif_aligned.py` read the same nine 768×576 normalized float32 planes, censor flags and zero DIS fields. No model, phone or Android runtime is needed.

- For sensitivity `I`, `F = 43900*50/I`, `R = 20 * .25^clamp(log2(I/50)/5,0,1)`. The ISO prior in `NightJob.writeNoise` is `a = 1/F`, `b = (R/F)^2`. Expected normalized RAW variance at signal `s` is `a*max(0,s) + b`. Night packs the corresponding standard deviation and Nano consumes per-frame phase slopes and intercepts. Production constants are unchanged.
- The simulation multiplies the true slope and read variance independently. It generates `a*Poisson(max(s,0)/a) + min(s,0) + Normal(0,sqrt(b))` in 12 flat bands. Values at or below −1/15 and at or above 1 get floor and white flags. Negative read noise above the floor remains valid. The fixtures include zero, near-black, midtone, bright, forced floor and forced saturated regions.
- `N7TemporalNoise` requires five accepted frames and sufficient stable tiles. It estimates row-centered pair variance on held-out same-phase samples, corrects interpolation mass, then checks dark and bright fits. NEIF uses up to six aligned frame-zero pairs, two DCT frequency groups, 16 intensity bins and a robust variance fit. Production prefers positive NEIF coefficients independently per phase, falls back to temporal fits and retains the ISO prior for missing terms. `tools/n7/temporal.py` builds normalized adjacent-frame residual features using propagated interpolation variance for a learned correction. This evaluation exercises the two deployed estimators, with no training or inference of that encoder.
- Each report includes seed, ISO, multipliers, truth, censor counts, per-phase fits and method. Use the median available positive coefficient across phases for each term. At black and 18% report expected and estimated variance, signed error and error/expected. Missing terms remain null where needed. An entirely censored burst produces no NEIF pairs.

Seed 113 host results, signed relative variance error at black / 18% signal

| ISO and multipliers (shot, read variance) | ISO prior | Java temporal | NEIF |
| --- | --- | --- | --- |
| 100 (1, 1) | 0 / 0% | +1.11 / +0.32% | −18.13 / −19.09% |
| 800 (1, 1) | 0 / 0% | −1.06 / +0.22% | −19.26 / −16.47% |
| 800 (1.4, 1.8) | −44.44 / −30.19% | −1.96 / −0.45% | −13.10 / −20.52% |

Host regression bounds are 5% for temporal and 30% for NEIF on these fixtures. The NEIF underestimate warrants device investigation. Do not derive a production multiplier from this simulation. For device calibration, retain independent dark and flat-field repeats by physical camera, RAW mode, gain and temperature. Match CFA black/white levels and censor masks, derive variance from held-out repeated exposures and compare each phase against the same methods. Validate motion, row noise, saturation and downstream reconstruction before considering a profile change.

## Final raster metrics

`n7::DngRaster::write` rejects NaN and infinity. Each planar RGB sample `x` becomes `round(clamp(8192 + 57343*x, 0, 65535))`, interleaved at byte offset 16384. Black is code 8192. The lower representable bound is `L = −8192/57343`. Values from L through 0 retain signed shadow information and contribute no clipping. Count channels individually across tiles. Losses are positive magnitudes in normalized linear RGB summed in double precision before rounding. Older writers clamped at black, so their lower bound for these metrics was 0.

| Zero-based JNI slot | Processing JSON key | Measurement |
| --- | --- | --- |
| 16 | `dngClippedSamples` | Legacy sum of the two counts |
| 33 | `dngNegativeSamples` | count of x < L |
| 34 | `dngHighlightSamples` | count of x > 1 |
| 35 | `dngNegativeLoss` | sum of L−x for x < L |
| 36 | `dngHighlightLoss` | sum of x−1 for x > 1 |

Both native paths preserve slots 0–32. Nano reads totals after joining the final writer. Night keeps the previous zero padding. `NightNet` accepts lengths 33 and 37. After the original stage loops, `NightJob` and `N7Job.smali` call `N7CaptureDiagnostics.appendRaster` before logs, archive and audit. `CaptureProvenance.Raster.read` checks length, integral counts, their sum and finite nonnegative losses. Legacy length 33 omits the split. Pair the extended native builds with the updated Java reader because older Night code rejects length 37. These are processing metrics, independent of Bayer clipping, TIFF tags and the DNG streaming handshake. See [JCP1 mapping](QUALITY_PROVENANCE.md).

## Validation boundary

- `python -B tests/n7_align_quality.py` supplies known analytic fields and a stub ARM entry point. It checks warps, photometry, ranking, status and finite checks, and binary/JSON compatibility. It cannot establish device DIS accuracy.
- `python -B tests/n7_noise_calibration.py` checks both estimators, monotonicity, censoring and unknown coefficients. `python -B tools/validate_dev.py --d8` includes `CaptureProvenanceTest`.
- Compile `tests/n7_dng_raster.cpp`, `tests/n7_raw.cpp` and `tests/night_scratch.cpp` with `g++ -std=c++17 -O2 -fopenmp`. The raster test compares baseline bytes and checks both counters, masses and non-finite failures. MinGW uses a single-writer positional I/O shim.
- [P1c streaming](DNG_STREAMING.md) validates actual geometry and completed row bounds. Night overlap is opt-in. P1d JTL reliability and FirstRun work is independent. Paired native builds, full smali assembly and device verification remain later gates.
