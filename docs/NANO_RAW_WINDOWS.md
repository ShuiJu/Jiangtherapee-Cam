# Nano GPU RAW input

The P0.5 implementation pairs `native/n7v5.cpp`, `app/assets/n7v5/kernels.cl` and the `N7Htp.Job.admitRaw` callback. The current dev APK ships the matching library and asset recorded by `build/native/n7-pair.json`, so its Java preflight uses `WINDOWED_V1`. A build without that exact pair stays `FULL_ONLY`. The pinned release hash and existing receipts deliberately remain unchanged. The new kernel arguments are incompatible with the old binary.

## Admission and ownership

1. Use [capture admission](HIGH_MP_OUTPUT.md) for the complete job before shutter. The paired camera interface uses the conservative WINDOWED_V1 preflight aggregate of 256 MiB. Only deferred Nano output strictly above 48 million sites gets the 64 MiB preview allowance. This does not change the halo, plane sizes or RAW cap. The native path starts after decode and bitmap creation. It cannot protect those earlier allocations.
2. Under the existing GPU mutex drain outstanding commands from a previous invocation. Wait for `N7Job.finishPreparation`. In `readClassic` use the accepted source indices for DIS vectors, noise and disk frames in the same order. Keep reference index zero. `dis.cpp` already outputs sensor-pixel shifts. Reject nonfinite components and magnitudes over 16384 before integer conversion.
3. Before any RAW allocation call `N7Htp.Job.admitRaw(String, int, int, int, int, int, long, long, long)` returning a long. `CaptureBudget.afterDis` uses current free storage, Android available memory above the low-memory threshold, the actual decoded size, captured and accepted counts, and maximum rounded-up absolute displacement. It charges the remaining export budget (58 bytes/site plus 64 MiB), mapped reference, registration, transfer, reconstruction, output copy and tensor workspaces including CPU map fallbacks. Existing spool files, completed decode, camera buffers and the allocated bitmap are already reflected in the snapshot. This remains a conservative estimate. Runtime allocations and reclaimable pages vary by driver.
4. `Brpx.maxAllocation()` is the device's single allocation limit. `rawAllocationBudget()` also caps Mali/Immortalis RAW buffers at 256 MiB. For V1 `rawAggregateBudget()` limits all live RAW pairs together to the smaller of 1 GiB and one quarter of OpenCL global memory. Intersect this policy cap with the remaining Java headroom after fixed costs and reserves. Global memory is a capacity query. The Android snapshot supplies the separate pressure check.
5. With S resident sites per frame and F accepted frames, require `5*S*F` aggregate bytes and at least `4*S` per allocation. Chunk size is `min(20, F, floor(rawAllocation / (4*S)))`. Try full resolution first, then one window per accepted frame. The V1 path never preloads rejected frames. Java grants exactly the selected RAW bytes. Native code independently verifies the plan and refuses geometry or grant mismatches. If full allocation fails before upload, release every partial chunk before one smaller retry. Later failures propagate through the existing exception path. Never retry mid-render or discard a frame to meet the budget.

The live check keeps its conservative 4 bytes per output site for remaining export work even with a bounded preview. It uses fresh memory, real displacement and the accepted frames. No change to JNI or native grants is required. At 4032 × 3024 with all 20 accepted and zero shift the windowed remaining peak is 2027.23 MiB.

The [P2h policy](QUALITY_PERFORMANCE_POLICY.md) arrives via the burst diagnostics passed to `N7Htp.openJob`. Java preflight uses the same 256 MiB aggregate as a conservative paired-build bound. After the original check succeeds, Saver limits the RAW grant to 256 MiB and repeats admission if necessary. A window exceeding that ceiling refuses the job. Quality and Balanced keep the device and headroom limits. The processing audit records the grant before any allocation retry.

## Tile and kernel contract

`native/n7_raw.hpp` partitions into 512-pixel cores. Grow by 64 pixels for the graph, then by `16 + 2*(floor(maxShiftPx/2)+3)` for RAW. The 16 pixels cover FrameCheck and the four-cell lowpass. The spare cells cover correction, bilinear and unfold taps. Reject nonfinite or unexpectedly large learned offsets (over four pixels). Clip at sensor edges. Even origins and extents preserve all four Bayer phases for compact expansion. A window's actual packed pitch can change while its allocation capacity remains constant.

- Stage only the requested rows from `.u16` with `.levels` or `.f32` with `.u8`. Mapped full input retains parallel expansion. Failed maps use a single window-sized scratch and even-height stripes. The existing decoder keeps frame zero in FP32 for LCNN reference reconstruction.
- Pass `uint4(x, y, width, height)` in sensor pixels. Address RAW and flags by chunk-local frame and packed coordinates. Keep CFA, flow, confidence, availability and boundary reflection in sensor coordinates. Lowpass, FrameCheck, guide, motion residual, unfold and normalization all use the same window. A window refreshes only the needed guide region with a four-pixel border. The full guide workspace remains budgeted.
- Submit all RAW reads for the next tile before preparing the following window. Blocking maps or writes on the in-order queue fence reuse. The full-input path retains its additional FrameCheck lookahead. Both paths retain prior inference overlap, asynchronous rendering and single-writer DNG row publication. The existing early-upload statistic becomes zero.

For 9248×6944, 20 captured, 19 accepted and 32 px motion, the maximum window is 748×748. RAW input drops from 6,100,720,640 to 53,152,880 bytes. This is a sizing case. The 64,218,112-site RAW still needs verified full decoder support and a proven camera session before admission.

## Host checks

Run in PowerShell from the repository root.

```powershell
$test = Join-Path $env:TEMP 'jcam-n7-raw.exe'
g++ -std=c++17 -Wall -Wextra -Werror -O2 tests/n7_raw.cpp -o $test
if ($LASTEXITCODE -eq 0) { & $test }
clang -x cl '-cl-std=CL1.2' -fsyntax-only app/assets/n7v5/kernels.cl
clang -x cl '-cl-std=CL1.2' -DN7V5_NATIVE_EXP -fsyntax-only app/assets/n7v5/kernels.cl
python -B tools/validate_dev.py --d8
```

The standalone harness checks tile coverage, lowpass support, edge pitch, packed FP32 and compact decoding parity, frame limits and exact budget boundaries. Android linking, real OpenCL mapping and allocation failures, DIS/HTP overlap, image parity and peak RSS require later paired-build validation.
