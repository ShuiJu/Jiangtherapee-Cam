# Night memory and processing recovery (P0.7)

This is the Java and native source contract for JCam 11.3 at baseline `05d54f0`. Night capture runs through `NightJob.merge`. The Nano smali changes described below remain integration work. Keep the paired native and Java changes together when building a release.

## Tensor and memory admission

`NightNet.order` requires 20 frames and exchanges indices 0 and 9. The model still consumes FP32 `[20,328,328,12]` and produces FP32 `[1,328,328,12]`. Both shapes and byte counts are checked on open. The number of input buffers controls lookahead only.

| Term | Bytes | Ownership |
| --- | ---: | --- |
| Output | 5,164,032 | One direct output shared by all tiles |
| Input | 103,280,640 | One complete 20-frame tile |
| SINGLE | 108,444,672 | One input plus output |
| DOUBLE | 211,725,312 | Two inputs plus output |
| SCRATCH | 22,740,480 | One `night::Scratch` per engine |
| WORKSPACE | 29,031,936 | Scratch plus allowance for two 512² RGB float tiles |
| ARENA | 108,444,672 | Reserve for an internal interpreter input/output pair |

`NightMemoryPlan` accepts even axes from 16 through 16384, at most 64,000,000 decoded sites, and 0–20 compact frames. The catalog and Camera2 route checks impose further restrictions. For width `w`, height `h`, sites `n = w*h`, compact count `c` and reusable direct bytes `r`, the runtime estimate in bytes is

```text
mapped     = n * (4*20 - 2*c)
motion     = 20 + 8*20*ceil(w/16)*ceil(h/16)
fixed      = mapped + motion + WORKSPACE + ARENA + (bitmapLive ? 4 : 8)*n
peak(x)    = x + ceil(x/8) + 64 MiB
singlePeak = peak(fixed + max(0, SINGLE - r))
doublePeak = peak(fixed + DOUBLE - r)
```

The bitmap and export allowance each cost `4*n`. A live bitmap has already reduced available memory. Only a reachable idle bundle earns credit, either SINGLE or DOUBLE. A reusable DOUBLE bundle makes the two incremental peaks equal. Android headroom is `max(0, availMem - threshold)`, zero on a low-memory signal. The context-free model runner uses remaining VM heap as a proxy. Neither snapshot guarantees physical allocation or predicts vendor-private workspace.

1. `NightNet.checkBitmap` checks headroom before `Bitmap.createBitmap`. `run` takes the idle bundle atomically, recounts compact files and checks again with the live bitmap. A soft reference may disappear between checks.
2. [Quality and Balanced](QUALITY_PERFORMANCE_POLICY.md) prefer DOUBLE at or above its threshold. Saver selects SINGLE after admission, even with reusable DOUBLE storage. SINGLE runs packing, inference and consumption of the tile serially. Failure to allocate just the optional second input also selects SINGLE. REFUSE drops idle storage and throws `IOException` with `Night PEAK_MEMORY`, required and available bytes. The job converts a mandatory allocation OOM to an I/O failure.
3. Only one `run` may own the buffers. A successful run caches a soft reference. All exits clear callback and buffer fields and release `occupied` in a finally block. A concurrent `close` marks the instance closed and defers backend disposal until inference leaves. Release the interpreter before its delegate, including failed setup and seed retries.

`CaptureBudget.evaluate` uses the same checked peak and DOUBLE threshold at the earlier, pre-capture snapshot. It assumes no cache, zero compact frames, and both output allowances. Registration includes the motion header and one mapped flow among three flow copies. The conservative total also reserves camera and preview slots, one packed transfer, three full fallback decoders (`21*rawSites`), two registration planes and the other two flow copies. These reserves cover different stages of the job and can exceed actual simultaneous residency. Direct buffers and the interpreter allowance are separate. Runtime admission uses the later snapshot without recharging the capture and decode stages.

For the tested 8192×6144 RAW_SENSOR stream with three reader slots and 1920×1080 preview, SINGLE needs 7,216,081,623 bytes and DOUBLE needs 7,332,272,343 bytes before capture. The 6 GiB catalog case rejects that stream with `PEAK_MEMORY` and returns the default stream with overall reason `OK`. Inspect the rejected candidate as well as the selected ID.

## Native lifetime and errors

- `native/night_scratch.hpp` reserves five disjoint pairs of float spans before OpenMP. Horizontal has `376*380*4` elements and vertical has `376*376*4`. The team requests at most five lanes. Each lane uses its own spans and exception slot, skips further work after a failure and rejoins the team. The pack caller rethrows after the barrier. Only one pack may touch an engine at once.
- `native/night.cpp` checks non-null paths, metadata lengths, Bayer phase, noise, geometry, direct capacities, alignment and full byte-range overlap. Bitmap output is optional. A supplied bitmap must be RGBA_8888 with the rotated dimensions and sufficient stride. The path has a UTF release guard. Mapping, bitmap lock, DNG file and pending async work have scoped lifetimes.
- `NightNet.processSingle` takes folder, width, height, flip, phase, noise, color, exposure, bitmap, input, output and side. It forwards the identical input twice to `process`. Only separate inputs allow asynchronous packing. The next pack joins before its input is consumed and before unwinding destroys the engine. A missing SINGLE symbol fails with a paired-library `IOException`. Never send aliased inputs to a legacy DOUBLE implementation.
- Native standard exceptions become `IOException` with their message. Other pack failures use `Night pack failure`. Pending Java exceptions, including interruption from `invoke`, propagate unchanged. A Java interruption is checked on both sides of interpreter execution. It cannot preempt a running vendor kernel.
- `NativeRaw_renderCapture` in `native/base/prism.cpp` sizes one shading row per possible lane before entering the parallel region. `RenderCalibration.gains` zeroes the row in place when its width matches.
- `Brpx` guards context and queue until construction succeeds, and program, kernel and memory handles until their owners accept them. Failed buffer allocation reports `OPENCL_ALLOCATION`. The engine mutex covers lazy creation and publication only. Warmup only obtains the engine. The atomic `NanoJob` guard rejects a second run, including callback reentry, and lives through joined lookahead and rendering. Alignment, inference, progress, Java admission and rendering execute outside the mutex. `clFinish` drains preceding commands before a new RAW budget. The post-DIS grant, FULL/WINDOWED choice, single resident window and allocation fallback remain as described in [Nano RAW windows](NANO_RAW_WINDOWS.md).

## Processing deadlines

`BoundedWait.Deadline` uses monotonic nanoseconds. Each wait uses the smaller of remaining total time and remaining idle time. Progress cannot revive an expired stage or extend its absolute limit. These are wait budgets in seconds, starting at the stage wait or dispatch. Overlapped alignment and DNG work may begin before the corresponding wait.

| Stage | Total | Idle | Scope |
| --- | ---: | ---: | --- |
| WARM | 90 | 90 | Shared Night HTP warm future |
| BACKEND | 120 | 120 | Backend open, shared across HTP and CPU attempts in a load |
| DECODE | 180 | 30 | Entire burst, any completed frame renews idle time |
| ALIGNMENT | 120 | 120 | Classic matcher exit |
| DNG | 180 | 180 | DNG child exit after JPEG work |
| JTL_START | 120 | 60 | Child startup through source readiness |
| JTL_COMMAND | 600 | 90 | Accepted command through acknowledgement |
| EXIT | 2 | 2 | Child exit after protocol EOF, also the backend close wait bound |

### Night cleanup

1. HTP and CPU each have one daemon setup worker and one pending slot. Rejection never runs setup on the caller. A stalled warm can fall back to CPU. A timed-out backend open consumes the remaining BACKEND budget. Cancellation interrupts the worker. `BoundedWait.open` transfers only a delivered resource and closes a late result, including a completion racing the timeout. The close waiter can leave after two seconds while the closer retains ownership.
2. Decode uses three workers with three shared native-read permits across jobs. Completions advance idle time out of order. Only a validated prefix reaches the alignment readiness files. On exit seal reader admission, cancel futures, request shutdown and wait at most two seconds. Preserve the interrupt flag. A cancelled future can still own a native handle. `Readers.retire` delays sidecar collection and job-directory deletion until the last active reader leaves. The Java job also defers its own spool close in this case. The outer CameraEngine has independent spool cleanup. A late decoder must tolerate an unlinked input and check cancellation before further work.
3. The launcher merges stderr into the job log. The reusable one-shot helper drains residual pipes and closes stdin off the waiter. Night alignment uses `BoundedWait.alignment`. Night DNG uses `exit` with a DNG deadline because the enclosing JPEG finally owns `stop`, including JPEG failures. [P1c streaming](DNG_STREAMING.md) gates `startPacker` behind `n7NightDngStreaming` (default false). A live child prevents a competing full-raster retry.
4. On cleanup request termination, wait up to 250 ms, then request forced termination and wait up to one second if still alive. Destruction and stream closure run on daemons to avoid waiting on a blocked pipe lock. Restore interruption. The job cleans up remaining children, bitmap and backend before retiring its files. A timeout reports `IOException("Timeout: STAGE")`. Process exit status remains available for the existing log and nonzero-status checks.

### Persistent JTL worker

`WorkerChannel` uses separate UTF-8 receive and send daemons, a 16-event queue, one pending command and a 2,097,152-character limit per line. The smali writer contract is one JSON line per flush. Flushing under the worker monitor only offers to the queue. A full or closed channel rejects the write without waiting on the child. Stderr drains separately. Polling checks cancellation and deadlines at intervals of at most 200 ms.

Stage, progress, meter and analysis events advance idle time. Source readiness and terminal acknowledgements clear the deadline. An idle editor has no outstanding timeout. EOF gets a separate EXIT wait. Close interrupts the pipe workers. `JtlSession` clears `ready`, `busy`, `writer` and `process` under the worker monitor before stopping the child outside it. Clearing the process prevents the outer smali finally from repeating an unbounded wait.

Unexpected exit and channel I/O failures, including timeout, allow one safe CPU restart after the child exits. Keep a newer waiting request in preference to replaying an unacknowledged command. Honor the cancel marker and preserve metered exposure. Clear the in-flight command before MediaStore publication so a publication failure cannot replay an export. Fatal decoder reports, closure, interruption, a surviving child, linker failures and a full disk end recovery.

## Smali and release boundaries

The table records the original P0.7 proposals against `05d54f0`. Subsequent slices changed `N7Job.smali`. The packer wait now goes through `DngRecovery.waitFor`. Nano alignment, shutdown and decoder wait migration remain separate from the P2h policy hooks.

| Method and line | Replacement for `Process.waitFor()I` | Preserve |
| --- | --- | --- |
| `finishDng` 1521 | `invoke-static {p2}, Lcom/prismraw/camera/BoundedWait;->dng(Ljava/lang/Process;)I` | `move-result p2`, log and status handling |
| `awaitAlignment` 7552 | `invoke-static {v0}, Lcom/prismraw/camera/BoundedWait;->alignment(Ljava/lang/Process;)I` | `move-result v0`, readiness and diagnostics |

Keep the existing IOException and interruption paths. Replace the entire `stopProcess` loop at 6146 (wait at 6177) with a call to `BoundedWait.stop(Ljava/lang/Process;)V` and return. For `decodeBurst`, migrate the future get at 557 and both termination loops at 670 and 763 together with reader sealing and deferred retirement. The two wait substitutions alone leave unbounded cleanup in Nano.

`tools/release_overlays.py` patches disassembled D8 output. Retain exactly one `NightNet;->load(` call, one `iput-boolean` to `measureEnabled:Z`, a single `return-void` in `finishPreparation`, one `publishHeatmap(` invocation and the `listener:N7Job$Progress` reference. The overlay hardcodes the worker in `v17` before load and after the boolean store. The source expression is `NightNet.load(context,diagnostics)`. In the checked API 36 / build-tools 36.0.0 DEX, `merge` copies the worker from `v11` to `v17` at code offset `021d`, spanning load at `0265` and the store at `02a6`. Check the actual release DEX again after compiler or source changes. D8 success alone cannot validate register lifetimes or the Apktool overlay.

## Verification boundary

Run `python -B tools/validate_dev.py --d8`, compile and run `tests/night_scratch.cpp` with C++17 and OpenMP, run `tests/n7_raw.cpp`, and syntax-check the CL1.2 kernels. The host checks cover thresholds, reuse, ordered retirement, deadlines, interruption, process escalation, a real JVM pipe round trip, backpressure and pack scratch isolation. Host C++ syntax checks with temporary platform declarations cannot validate Android linkage.

Still required in a release environment are paired JNI symbol and packaging checks, overlay application, device RSS and allocator pressure, CPU/HTP SINGLE versus DOUBLE image parity, vendor interruption and teardown, OpenCL queue recovery, Android child termination and JTL export recovery. No wait helper can forcibly unwind arbitrary JNI, driver, bitmap compression, filesystem or MediaStore calls. Keep the existing kernel manifest and pair receipts pending the separate packaging step.
