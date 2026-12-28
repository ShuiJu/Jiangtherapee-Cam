# P2g motion-aware burst weighting

## Scope and activation

**Default off.** P2g adds a fractional multiplier to Nano auxiliary FrameCheck confidence. The original [P1b registration](REGISTRATION_NOISE.md) still chooses the photometric reference and binary acceptance flags. The geometry anchor remains selected input 0. The Classic file, accepted RAW indices, noise sampling population, exposure/render calibration, [RAW window plan](NANO_RAW_WINDOWS.md), tile geometry, lookahead scheduling, model tensors and kernel arguments are unchanged.

| Path | Behaviour |
| --- | --- |
| Nano, default | Alignment records proposed weights. Native confidence follows the existing path. |
| Nano, opted in | A validated proposal attenuates auxiliary trust after FrameCheck. Both existing deghost settings are supported. |
| Single-frame or graph fixture | Bypass. There is no weighting of frame 0. |
| Night | Diagnostic proposals only. All 20 Classic flags stay set, even for a failed quality candidate. The existing 0↔9 mapping in `Engine::pack`, FP32 input `[20,328,328,12]`, noise coefficients, tensor semantics and streaming preference are unchanged. |

For a paired validation build, set the boolean `n7MotionWeighting` in Android SharedPreferences `preferences` to true **before starting the next Nano job**. Set it false or remove it for the baseline. There is no user-facing switch. `N7CaptureDiagnostics.folder` samples the preference once for Nano and creates `n7-motion-v1.on` in the new private job directory before the matcher starts. A failed opt-in leaves the normal path available. Night never requests it. Neither a 20-frame count nor the existing deghost setting selects this policy.

Keep the default false until paired native and device comparisons have been reviewed. All [P2h processing policies](QUALITY_PERFORMANCE_POLICY.md) leave this opt-in independent. Packaging still requires the matching rebuilt native library, kernel and receipt. P2g leaves `kernels.cl`, `source-manifest.json` and the earlier intentionally stale parity state untouched.

## Per-frame prior

`mobile-jsr-sf/n7_align.py` computes proposals after the complete Classic input is frozen and optional aligned noise measurement has run. The original decisions use unrounded values. `motion_weights` consumes the logged, rounded `frameQuality` evidence so the prior can be recomputed from the report. The existing `score`, `referenceIndex`, `geometryReferenceIndex`, `qualityWeight`, `decision`, `reasons` and `qualityMode` keep their meanings.

Let `R(x,l,h) = clamp((x-l)/(h-l), 0, 1)` and `D = min(width,height)` in RAW pixels. Use the largest value within each group.

| Group | Terms |
| --- | --- |
| Geometry `G` | `R(1-overlap,.04,.30)`, `R(1-commonOverlap,.08,.45)`, `R(motionMedianPx/D,.02,.12)`, `R(motionP95Px/D,.04,.18)`, `R(motionMaxPx/D,.08,.50)` |
| Disagreement `M` | `R(medianResidual,T,.06)`, `R(1-inlierFraction,.02,.35)`. Both compare exposure-matched guide samples with the ranked frame. |
| Blur `B` | `1-R(sharpness/bestSharpness,.20,.80)` if ranked sharpness is at least .0005, otherwise zero. |
| Exposure `E` | `R(max(abs(exposureEv),abs(exposureEv-anchorEv)),.10,.65)`. The logged EV values are relative to the burst median. |

For the residual tolerance, take the median predicted variance at normalized signal 0.18 across NEIF phases having both positive finite shot slope `a` and read variance `b`. Require at least two such phases. Set `sigma18 = sqrt(median(.18a + b))`. Otherwise use the existing ISO calibration for the request ISO. With `F = 43900 × 50 / ISO` and `r = 20 × .25^clamp(log2(ISO/50)/5,0,1)`, the ISO variance is `.18/F + (r/F)^2`. Use `T = clamp(sigma18,.01,.04)`. This heuristic uses single-site noise as a conservative tolerance for the guide means. Missing noise information uses .01 for diagnostic scoring only and disables publication.

For an eligible auxiliary the six-decimal proposal is

```
P = max(.25, (1-.20G) × (1-.30M) × (1-.65B) × (1-.50E))
```

The anchor proposal is 1. Failed auxiliary candidates score 0. On Night these zeros have diagnostic meaning only. On Nano they correspond to previously skipped frames. An uncertain anchor (including blur), absent noise or no eligible auxiliary disables the entire experiment for the job. This protects a sharp majority when the physical anchor itself is weak. No proposal re-admits a skipped frame.

## Handoff and spatial weighting

Java waits for the matcher and completes its existing NEIF, temporal and ISO selection before native `readClassic`. The matcher publishes `n7-motion.tmp` by same-directory rename to `n7-motion.bin` only for an eligible opted-in Nano job. The little-endian layout is four ASCII bytes `N7W1`, three uint32 values (width, height, selected count) and one float32 prior per selected input. At 100 frames it occupies 416 bytes. The existing `n7-classic.bin` still contains exactly N flag bytes and N complete XY grids.

`native/n7_motion.hpp` checks the opt-in marker, absence of `night.flag`, magic, dimensions, count, exact length, anchor, binary flags and values before accepting any prior. Each skipped input must have zero weight and each retained auxiliary must be finite in [.25,1]. Missing, malformed or incompatible proposals bypass weighting. Compaction follows the same increasing selected indices as RAW, DIS and noise. The handoff relies on the existing fresh private directory per job. The matcher clears a prior output at startup.

`Pipeline::checkFrames` consumes the already mapped or staged 17-channel input after inference, while that chunk is still live. The padded input pitch and tightly packed confidence width differ at edges. `MotionStats::apply` uses the appropriate stride for each. It never writes the input, learned offsets or source planes. There is one extra CPU pass per opted-in auxiliary and no extra image plane, GPU dispatch or readback.

The shipping `n7v5_frame_inputs_impl` supplies the following per-Bayer-cell features.

* Channel 12 is paired coverage times reliability. Require [.99,1] for local attenuation.
* Channels 13–15 are natural `log1p` of flow gradient magnitude, Laplacian magnitude and deviation from the fitted affine motion.
* Channel 16 is `log1p` of the RMS phase mismatch in noise units. Each squared RAW difference is divided by the sum of propagated auxiliary variance, reference variance and `.25 × referenceGradientSquared`. The existing kernel uses squared interpolation weights and the final per-frame, per-phase coefficients. These may come from NEIF, Java temporal fits or ISO calibration. The guide-level `sigma18` does not replace them.

With `p` the feature vector and `t` the existing clamped FrameCheck trust, compute

```
z = R(p[16], ln(3.5), ln(6))
q = R(max(p[13],p[14],p[15]), ln(3), ln(9))
L = 1 - (.75 + .15q) × z² × (3 - 2z)
updatedTrust = t × P × L
```

Local suppression starts above 2.5 noise units and saturates at 5. Flow strength modulates it between 2 and 8 input units. Flow alone cannot trigger local suppression. Insufficient coverage or non-finite local evidence uses `L=1`. Non-finite learned trust is set to zero on the enabled path. The local multiplier lies in [.10,1]. P2g cannot increase confidence. Coverage uses the existing kernel's handling of saturation and underflow. It makes no claim to recover clipped signal.

The confidence map reaches unfold and the auxiliary statistics. If deghost is enabled, the existing motion residual and rejection pass can attenuate it further before reference mixing. The drop map sees the resulting confidence. Its existing .01 threshold, reference contribution rule, steer guide, precision, fill and prior parameters are unchanged. The P2g feature residual precedes learned offset corrections, so fine texture and subpixel motion require particular attention on device.

## Diagnostics

* The `N7_DIS_NEON` alignment record adds `frameQuality[i].motionPrior` and `motionWeighting` with version, mode, guide noise source, sigma at 18%, eligible auxiliary count, minimum and mean auxiliary prior. This goes through the existing alignment log, diagnostic report and archive path. `registrationMs` still ends at the Classic write. No new JCP1 or native metrics slots are required.
* `nanoDiagnostic` and `nightDiagnostic` describe proposals. `noNoise`, `uncertainAnchor`, `noAux` and `unavailable` identify bypass conditions. `nanoPublished` confirms sidecar publication only.
* For a completed active Nano run, look for `N7_MOTION_V1` in JCamN7 logging and, when enabled, the native diagnostic checkpoint. It gives compact auxiliary count, finite cell evaluations, evaluations crossing the local attenuation threshold and aggregate confidence before/after P2g. Overlapping tile halos count repeatedly. The sums precede optional legacy deghosting. Do not infer activation from the preference or alignment log alone.

## Reproducible host comparisons

Run `python -B tests/n7_motion_weighting.py` from the repository root with NumPy, OpenCV, Clang and a C++17 compiler. The suite compiles `tests/n7_motion_probe.cl` with host builtin substitutions and links `tests/n7_motion.cpp` in a temporary directory. It exercises the shipping OpenCL lowpass and FrameCheck feature functions on CPU, the Python scoring and binary writer, and the native loader and attenuation code.

The 288 × 192 fixtures use seed 113, normalized linear data quantized to 15,359 steps above black 64, and independent Gaussian errors with known variance `a × signal + b`. The usual pair is .0001 and .000018. The noise tests inject known coefficients and synthetic NEIF-format profiles. Separate calibration tests cover the deployed estimators. Clean controls use zero noise. Fields are supplied explicitly, including zero estimated motion on a moving subject, a correctly registered 12-pixel translation, an isolated spike and a narrow region of inconsistent flow.

Both comparison arms use the **same P1b acceptance mask**. To isolate the new multiplier, learned trust is fixed at 1. The baseline averages retained RAW inputs uniformly. The candidate uses a normalized weighted mean with each cell's trust shared across its four phases. Only co-located inputs enter these averages. The nonzero-field cases check confidence directly. This proxy omits learned inference, optional legacy deghosting, 2× reconstruction, colour processing and final DNG/JPEG rendering.

| Fixture and metric | P1b binary baseline | P2g enabled | Acceptance condition |
| --- | ---: | ---: | --- |
| Eight identical clean inputs | Reference | Bit-exact | All weights 1 and equal output |
| Static texture PSNR, unit peak | 52.0953 dB | 52.0953 dB | Loss ≤ .05 dB |
| Static gradient projection | .999924 | .999924 | Distance from 1 < .005 |
| Moving subject and partial occlusion, union RMSE | .152493 | .051851 | Ratio < .60 |
| Same burst, background RMSE | .002488 | .002491 | Ratio < 1.02 |
| Moderate defocus, gradient projection | .742850 | .864045 | Increase > .04 and lower whole-image RMSE |
| Exposure variation, near-white band RMSE | .032049 | .011328 | Ratio < .80 |
| Flat 18%, expected mean variance 7e-7 | 7.03577e-7 | 7.03577e-7 | Baseline within 2.5% of expected, change < 1% |
| Flat 18%, expected mean variance 6.25e-5 | 6.2818e-5 | 6.2818e-5 | Same limits |

Gradient projection is the dot product of output and clean spatial gradients divided by clean gradient energy. Independent noise receives little credit. The motion mask covers both positions of the subject. That burst includes four anchor-position frames, three moved inputs, one partial occlusion and one severely occluded input rejected by both arms. Background error increased slightly. The blur test rejects a severely defocused frame in the middle of the selected order and checks both sides of the resulting compaction gap. The exposure test mixes four normal and two 1.32× inputs with a rejected 2.6× outlier.

The same .03 local signal change received mean trust .2500 at low noise and 1.0000 at high noise. The correctly registered translation retained its .915 global prior across the valid interior without local attenuation. Additional checks cover missing, corrupted and non-finite proposals, incomplete support, non-unit learned trust, noise fallback, uncertain anchors, default bypass and a stray enable marker on Night.

## Remaining validation

Eight new motion tests and all 35 existing Python tests passed. All five prior standalone C++ harnesses passed. Host C++17 syntax with temporary platform declarations and both CL1.2 syntax variants passed. The Java/D8 gate passed 27 JVM programs with 129 app files and ABI counts 370/30/189. Both release overlays and merged API 29 smali assembly passed. Overlaid NightJob was unchanged from P2f.

The synthetic numbers establish behaviour of the measured features and weighting rule on these fixtures. They do not establish final Nano image quality or throughput. Before any default or performance decision, rebuild and verify the native/kernel pair and replay identical real bursts with the flag off/on and both deghost settings. Include varying ISO, exposure and temperature, weak anchors, fine repeating detail, parallax, subpixel pans, moving faces, highlights and clipping. Compare ghost regions, edge detail, static variance, reference replacement frequency, accepted counts and tile boundaries in linear output. Check HTP and fallback backends, full and windowed input, lookahead/chunk boundaries, wall time, peak RSS and thermal behaviour. Verify unchanged Night inputs, slot mapping, noise and output on the same captures. No device, packaging or native-library build was performed for this check.
