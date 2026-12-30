# Point AF and RAW capture bridge

The Java components compile into the app DEX. The current smali engine and UI do not call them yet. All paths below are relative to `app/smali/com/prismraw/camera/`. Keep the engine's existing generation, requested-open, reader, capture-sequence and physical-result checks.

## Session and focus

1. In `CameraEngine.publishOpened`, create a `Camera2PointAf` for the active physical lens and one worker-confined `PointAfController`. Use the current session object as owner and the engine generation as generation. Never share a selection across routes.
2. In `MainActivity.focusPreview`, keep the rotation, mirror and view-to-sensor transform. Pass normalized sensor coordinates, the current sensor crop and the actual preview stream's sensor-oriented aspect ratio to `Region.fromTap`. Do not apply a second preview crop in the UI. Retain the existing UI tap version and resumed checks.
3. In `CameraEngine.focusAt`, check the selected lens, ready/busy state, manual focus and pending capture before accepting a tap. If mode is OFF, report unavailable. Release an old AUTO lock with CANCEL on its old request before replacing it. Call `select(owner, generation, region, mode, firstFrame)` with a frame-number lower bound from the session, e.g. one past the last observed preview frame. Keep the returned selection identity.
4. Submit the optional request from `Camera2PointAf.triggerOnce` once per tap. It resets the repeating builder to IDLE. In `apply` and `submitPreview`, call `preview` last while a selection exists. It owns the preview tag in this mode. Bypass the legacy TapFocus tag, AUTO override and trigger sequence. The existing manual FocusHold path remains mutually exclusive.
5. In `CameraEngine$5.onCaptureCompleted`, pass the matching session, generation, request and physical result to `Camera2PointAf.observe`. Ignore rejected events. Publish state changes to the UI with the current tap version. Keep the AF-C marker and region through passive rescan and unfocused states. Remove the wait timer on convergence. On timeout call `timeout(originalSelection)` and release the queued shutter only if it returns true. Clear failed AUTO locks before restoring preview. Keep continuous mode active.
6. In `captureAfterFocus`, wait through SEARCHING with a bounded timer, then take exactly one `snapshot(canSetDistance)` on the worker. Reuse it for every probe and still or burst request. Apply `Camera2PointAf.still` after template defaults. The distance is fixed only when converged, finite and writable. Zero diopters is valid. Preserve burst index tags and leave the repeating builder alone. Reject a shot if the snapshot's owner or generation is stale.
7. In `clearFocus`, on manual focus, session replacement or close, cancel pending timeouts, clear the controller and restore the previous repeating policy. Never deliver a queued shutter into a replacement session.

## Settings and capture routing

Use `Camera2Metering.preferences(getSharedPreferences("preferences", MODE_PRIVATE))` from the UI. Load with `ExposureMetering.Options.load(store)`. Save both PR #3 keys in one edit with `options.save(store)`. Send an immutable copy to the engine for the next shot. Disable independent ISO adjustment while locked.

| Setting | Contract |
|---|---|
| `exposureMetering=STANDARD` | Preserve existing preview AE and Nano highlight estimation. No RAW probes. |
| `HIGHLIGHT` | At most floor(active photosites / 10000) saturated sites across all CFA phases. |
| `STRICT` | No saturated active site in the measured RAW. |
| `forceBaseIso=true` | Request the sensor sensitivity range minimum only if the analog ceiling exists and covers it. Compensate with shutter time within the selected limits. Reject missing or different reported ISO. |

“Minimum simulated ISO” here follows the original minimum analog ISO control. The check proves the reported sensor ISO. Camera2 cannot certify internal analog/digital gain allocation or calibrated native ISO. There is no synthesized below-range ISO or software brightness substitute.

- Keep ordinary unlocked STANDARD capture on the existing path. For STANDARD plus lock, pass the existing planned exposure as the seed and verify each final result. The coordinator completes synchronously without a probe.
- Route protected automatic single RAW, Nano and mode 11 Night through the coordinator. Reject manual exposure with highlight search, JPEG-only, dual-gain, remosaic, maximum-resolution and unsupported vendor/NDK modes explicitly. Retain existing stream checks, including RAW_SENSOR/RAW10 for Nano. RAW12 scanning alone does not establish Nano support.
- Use `Camera2Metering.limits` with the active sensor and the shot's shutter ceiling. Treat missing manual controls or metadata as an explicit unsupported setting. Never substitute ordinary AE after a requested lock fails.

## Probe ownership and completion

The [processing policy](QUALITY_PERFORMANCE_POLICY.md) freezes with the shutter. The 12-frame, 12-second ceilings apply to Quality and Balanced. Saver uses six frames and six seconds. Quality tightens only the stopping bracket to 1/64 EV. All modes retain the same clipping test, reader ownership and final result checks.

1. Share one `MeteredCapture.newScanner()` per engine. Construct one `MeteredCapture` per shutter on the camera handler using `Camera2Metering.worker(worker)`. Pass the focus snapshot, limits, seed, output and a positive whole-search budget in milliseconds to `start`. Reserve reader capacity for a retained best image and a new probe, plus any other concurrent reader clients. Refuse the path if capacity is inadequate.
2. In the listener's `request`, use the still-builder path from `CameraEngine.captureOne` with the normal UI/save side effects suppressed. Apply `Camera2Metering.applyExposure` and `Camera2PointAf.still` last. Capture the exact plan object as the token in the callback. Keep the normal shot sequence checks. Do not re-enter `start` on subsequent requests. On submission exception, failed capture, lost target buffer or sequence abort, call `probeFailed(token, PROBE_FAILED)`.
3. At `CameraEngine.tryWrite`, pair the result and image by sensor timestamp. For a probe, detach both pending references before calling `Camera2Metering.deliver` with the corresponding token and physical sensor metadata. It consumes the image even on rejection. Neither `clearPending` nor the old save path may close it again. Only exact pixel-array or active-array geometries are accepted. Validate actual packed white levels on hardware before enabling unknown routes.
4. The scanner reads the leased plane off the camera worker. It posts completion back to the worker. One outstanding probe, at most 12 frames and a single monotonic deadline bound the search. A missed deadline fails the transaction, including when a callback never arrives. An inline or saturated scanner fails closed.
5. `complete` runs once on the camera worker. On failure, clear capture state and report `outcome.diagnostics.failure`. For a metered single, transfer `outcome.selected` as a `Camera2Metering.RawFrame` to the off-worker writer with its original result. Close in the writer's finally block. Do not recapture. A standard locked capture has no selected image and needs one final still request.
6. For Nano and Night, use `outcome.plan` and `outcome.focus` in `submitJsrSfBurst` without a second preview correction. Call `Camera2Metering.requireResult(outcome, physicalResult)` before accepting **each** burst frame or publishing a standard locked still. Abort and discard on mismatch. Equality with the measured probe accounts for HAL quantization. It cannot guarantee unchanged illumination during a burst.
7. Project image-free `Diagnostics` into the existing audit/shot metadata. Record mode, lock, elapsed time, failure, probe count, best one-based index and each probe's requested/actual exposure, timestamp, white level, rank, per-channel samples, clipped counts and acceptance. Record verified final result values independently.
8. On close, lens switch or abort, invalidate callbacks, call `cancel()` and use `whenDrained` to retire the **old** reader after any scan returns. Capture the reader handle locally to avoid closing a replacement. Coordinate separately with any already-transferred writer lease. Keep the worker accepting posts until drained. Use scanner `shutdown()` after the last drain. Never wait, join, force-close a leased reader or discard queued scanner tasks on the camera worker.

## Verification boundary

Run `python -B tools/validate_dev.py --d8` for the JVM state machines, geometry and ownership checks, Java compilation, ABI consistency and D8. Actual smali call sites, UI controls, reader retirement under HAL load, lens-coordinate mapping, exposure quantization and sensor packing require later integration and device sign-off.
