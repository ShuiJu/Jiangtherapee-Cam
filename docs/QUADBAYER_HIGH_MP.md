# Phase 5Q · Maximum-resolution RAW on Nubia NX737J

**Result on 2026-12-28** — All 15 maximum-mode RAW frames contained exactly one
ordinary-sized Bayer raster with zero fill. Camera 0 delivered 12,582,912
samples and camera 3 delivered 16,054,528. The measured gain over an ordinary
single shot was **zero additional sample positions**. Neither format delivered
a full-resolution Quad-Bayer mosaic to remosaic.

JCam stays unchanged. Keep the maximum-mode checks in
`app/smali/com/prismraw/camera/CameraEngine$9.smali`,
`onCaptureCompleted` (lines 171 and 217 at `398d436`). The existing message
about grouped CFA is less specific than this failure. Bypassing the check
would let a DNG writer interpret two consecutive rows as one and include
millions of zeros. Publishing a smaller recovery would duplicate an ordinary
capture with worse memory use and unreliable geometry.

## What the camera advertised

Nubia PQ84A02, Android 16 / API 36. The default and maximum
`StreamConfigurationMap` objects both matter. For each format the probe
checks `getOutputSizes` and `getHighResolutionOutputSizes`, selects the largest
area, and checks the maximum pixel array before requesting mode 1. Ordinary
requests select only from the default map.

| ID | Ordinary RAW | Maximum RAW_SENSOR and RAW10 | Qualcomm QCFA dimensions | CFA | SensorModeTable maximum |
|---|---|---|---|---|---|
| 0, main | 4096×3072 | 8192×6144, regular maximum list | 8192×6144 | RGGB (0) | 8192×6144 at 30 fps |
| 3, tele | 4624×3472, 3840×2160 | 9248×6944, **only** the high-resolution maximum list | 9248×6944 | GRBG (1) | 9248×6944 at 15 fps |

For both cameras `org.codeaurora.qcamera3.quadra_cfa.is_qcfa_sensor=1`,
`qcfa_dimension` matches the maximum array, and `android.sensor.info.binningFactor=2x2`.
Neither advertises capability 16 (`ULTRA_HIGH_RESOLUTION_SENSOR`) or 17
(`REMOSAIC_REPROCESSING`). Static mode tables establish potential sensor
modes. They cannot establish which mode produced a particular buffer.

The Sony XQ-CQ72 evidence (`sony-static.txt`, `sony-tags.txt`, `sony-hw.txt`)
shows 4032×3024 RAW_SENSOR and no identified Quad-Bayer or remosaic path.
No Sony capture or update was needed. These observations cover the exposed
interfaces and tested firmware only.

## Byte accounting

Each image timestamp matched its TotalCaptureResult. The request and result
both carried pixel mode 1 for every maximum frame and 0 for all four ordinary
controls. **All 19 results** reported `rawBinningFactorUsed=true`. That flag
alone cannot identify the stored mosaic. Static black was 64, dynamic black
63.9375 or 64 in each channel, white 1023. Zero is far below the measured
black level.

| Capture | Plane W×H | Declared stride, bytes | File bytes | Actual row, pixels + padding in bytes | Ordinary rows | Zero bytes after last complete row |
|---|---|---:|---:|---|---:|---:|
| m32 | 8192×6144 | 16,384 | 100,663,296 | 8,192 + 0 | 3,072 | 75,497,472 |
| m10 | 8192×6144 | 10,240 | 62,914,560 | 5,120 + 0 | 3,072 | 47,185,920 |
| t32v2 | 9248×6944 | 18,496 | 128,436,224 | 9,248 + 0 | 3,472 | 96,327,168 |
| t10v2 | 9248×6944 | 11,600 | 80,550,400 | 5,780 + 60 | 3,472 | 60,273,920 |

RAW_SENSOR stores right-aligned values in little-endian 16-bit words.
RAW10 stores four high bytes followed by a byte containing the four low
two-bit fields, pixel 0 first from the least significant end. Independent
repacking reproduced every active byte of m10, t10v2 and ordinary bt.
Tele RAW10 requires a **5,840-byte** pitch, confirmed independently by bt.
Halving 11,600 would drift by 40 bytes per row. The last active byte ends
at offset 20,276,420 exclusive, followed by 60 zeros in the last row and
the zero tail. The other three cases have exactly 75% zero tail.

`tools/quadprobe/analyze.py` tests a specific hypothesis. It checks mode,
geometry, format, length and levels, locates the last populated packing group,
and solves `end = (ordinaryHeight - 1) * pitch + activeRowBytes`. It verifies
every padding byte, tail byte and sample range. Unexpected data fails the
test and requires separate inspection. A read-only mapping and 128-row
strips with four rows of overlap bound working memory. No DNG is emitted.

## Signal measurements

All measurements below use the recovered ordinary pitch and linear codes.
The MAE columns compare adjacent samples and lags 2 and 4 along each axis.
Block RMS is the square root of mean within-block variance. The last column
compares the checkerboard coefficient at (½,½) cycles/sample against the
largest coefficient having a quarter-cycle component on either axis, using
the normalized 2D FFT of the 4×4 phase means.

| Frame | X MAE 1 / 2 / 4 | Y MAE 1 / 2 / 4 | RMS 2×2 / 4×4 | Checker / peak period 4 |
|---|---|---|---|---|
| m32 | 83.834 / 5.771 / 6.092 | 83.824 / 6.191 / 6.559 | 47.883 / 48.016 | 41.912 / 0.038 |
| m10 | 83.689 / 5.769 / 6.088 | 83.679 / 6.188 / 6.553 | 47.812 / 47.945 | 41.840 / 0.040 |
| b32 ordinary | 27.617 / 3.968 / 4.867 | 27.614 / 3.655 / 4.135 | 30.149 / 30.340 | 13.725 / 0.008 |
| t32v2 | 119.491 / 12.586 / 14.833 | 119.494 / 12.171 / 13.758 | 77.898 / 78.207 | 59.421 / 0.061 |
| t10v2 | 102.012 / 11.647 / 13.445 | 102.009 / 11.657 / 13.233 | 68.938 / 69.270 | 50.871 / 0.055 |
| tb ordinary | 102.770 / 11.689 / 13.492 | 102.767 / 11.690 / 13.266 | 69.332 / 69.663 | 51.252 / 0.056 |

The 2×2 phase means in row order were `[156.61,247.95 / 248.00,171.68]` on
m32 and `[333.27,220.83 / 208.65,333.89]` on t32v2. Green positions agree
with the static CFA and neutral color points. The strong period-two signal,
large within-2×2 differences and weak period-four component support ordinary
RGGB and GRBG. There is no observed 2×2 group of same-color photosites to
reconstruct. The physical subpixel order before the HAL is unobservable here.

m32 and m10 were different exposures in time at 19,999,988 ns and ISO 519.
7.055% of decoded codes matched exactly, MAE 5.487, RMSE 7.384. Pearson
correlation of nonoverlapping 2×2 and 8×8 area averages was 0.998706 and
0.999878. Tele t10v2 and ordinary tb at 39,999,996 ns and ISO 1550 had
2×2 correlation 0.921865. Scene motion and focus changes invalidate a
direct comparison of t32v2 against t10v2 (2×2 correlation −0.014715).
The main ordinary scene also changed. These are layout and consistency
measurements. There is no matched high-resolution RAW image for a valid
MTF, legibility, PSNR or SSIM gain claim.

## Attempts to change the readout

| Configuration | ID 0 | ID 3 | Observation |
|---|---|---|---|
| Preview then maximum RAW_SENSOR / RAW10 | m32 / m10 | t32v2 / t10v2 | Ordinary Bayer payload in all four |
| RAW_SENSOR only, no preview | mo | to2 frames 0 and 1 | Same layout even after focus changed on the second tele exposure |
| XCFA optimization, session and still | mx4 | tx4 | Explicit vendor readback 1, unchanged payload geometry |
| ISP remosaic request, RAW10 | mi | ti | Request retained 1, result null, unchanged geometry |
| Full-size JPEG + RAW_SENSOR | mj | tj | Both JPEGs decoded at advertised size, same RAW layout |
| Full-size YUV + RAW_SENSOR, no preview | my | ty | Luma populated across all four vertical quarters, same RAW layout |
| Ordinary controls | b32, bm | tb, bt | Correct ordinary stride, no zero tail |

The matched JPEG and YUV images had timestamps equal to the corresponding
RAWs. The processed dimensions do not establish native resolving power.

The public typed Camera2 key constructors allow direct reads by vendor name.
The advertised session/request key
`org.codeaurora.qcamera3.sessionParameters.EnableXCFAOptimization` takes a
one-element byte array. Its default was 0. For
`org.quic.camera.inSensorZoom.EnableISPRemosaic`, the builder accepted a byte
even though the key was absent from the advertised lists. Request readback
alone gives no evidence of HAL activation. That key and the following names
returned null in explicit characteristic and result reads. None supplied an
advertised remosaic switch.

- `com.qti.node.remosaic.SupportedFeature`
- `org.quic.camera.XCFARemosaicType.XCFARemosaicType`
- `com.zte.chi.control.CustomRemosiac` (vendor spelling)
- `com.nubia.staticinfo.qcfa_dimension`

## Practical path and evidence

Use ordinary RAW for single shots. For high-pixel output use the existing
Nano 2× fusion path where appropriate. In the local `build/device/nubia/tele-evidence`
set, `JCam_20261228_203847_722.dng` decoded as 4624×3472 uint16 CFA
`[1,0,2,1]`, white 1023. The `204046_145` Nano diagnostics recorded 20/20
4624×3472 inputs. Its DNG decoded as 9248×6944×3 uint16 LinearRaw, white
65535, populated in all quarters. This is the same distinction relevant to
PR #3 (`78e9f2f`). A 2× fused output provides no precedent for direct 64 MP
capture. Stacking these oversized buffers would pay approximately four times
the transfer cost for the same sample count.

Revisit remosaic only with a new session configuration or firmware that
delivers verified extra samples. First identify the CFA and any per-site
black levels, then compare a stationary chart at matched focus, light and
exposure against ordinary RAW and Nano before enabling any output.

## Reproduction

Local captures are private and excluded from Git under `build/device/5q`.
Each directory contains `static`, `resultN` and `frameN`. Optional files are
`preview`, `jpegN` and `lumaN`. See `metrics.jsonl`, `to2.jsonl`, `phase.txt`,
`compare.txt`, `layout.png` and `NOTES.md` there. Run from the repository root
with Python and NumPy.

```powershell
python -B tools/quadprobe/analyze.py build/device/5q/m32 build/device/5q/m10 build/device/5q/t32v2 build/device/5q/t10v2
python -B tools/quadprobe/analyze.py --index 1 build/device/5q/to2
python -B tests/quadprobe.py
```

The test-only instrumentation is separate from JCam. It uses SDK 36,
min API 31, the manifest and Java file in `tools/quadprobe`, and private
cache files. The local `buildprobe.ps1` compiles, dexes, links and signs it.
On this workstation the following sequence uses the guarded `q.py` helper.
Keep the Nubia awake and unlocked. Use new output directory names.

```powershell
& ./build/device/5q/buildprobe.ps1
adb -s 192.168.1.3:5555 install -r -t -g build/device/5q/probe/q.apk
python -B build/device/5q/q.py sample3,3,37,1 sample3ordinary,3,37,0
python -B tools/quadprobe/analyze.py build/device/5q/sample3 build/device/5q/sample3ordinary
adb -s 192.168.1.3:5555 uninstall com.prismraw.qprobe
```

The helper passes `id,fmt,max,count,only,ns,iso,focus,xcfa,jpeg,isp,yuv` in
that order after the folder name. Alternatively run `am instrument -w` with
named `-e` arguments and component `com.prismraw.qprobe/.Probe`. Pull the
files via binary-safe `exec-out run-as com.prismraw.qprobe cat cache/<name>`
only after a successful measurement. The next run reuses cache names.
The probe limits captures to IDs 0 and 3, formats 32 and 37, 1–4 frames,
65 million pixels and 150 million bytes per saved plane.
