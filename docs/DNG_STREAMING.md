# P1c streaming linear DNG

For large captures selected by [P2e DNG-first](DNG_FIRST.md), the sensor-oriented thumbnail is optional. The final spec and raster checks below still apply. A verified private link precedes replacement of the cache raster.

The producer and consumer share a private, single-use job directory. Java owns one launch and one final raster commit. Native fusion owns the pixel writes. Python may compress fully published strips during fusion. Only the final Java commit authorizes export. The raster is preallocated, so its length alone cannot establish completion.

## Routes and compatibility

| Request | Producer | Consumer |
| --- | --- | --- |
| No `n7-stream` | No protocol sidecars | Pack the complete raster after `n7-dng.json`. Delete abandoned scratch and ignore progress files. This is also the Java retry path. |
| Empty `n7-stream` (v1) | Nano publishes decimal `n7-rows` | Infer 2× sensor dimensions from `n7-classic.json`. Never apply this inference to Night or to a v2 job. |
| 32 lowercase hex digits in `n7-stream` (v2) | Nano or Night publishes `n7-stream.json`, then `n7-rows.json` | Require the same token in the header, each marker and final commit. Never downgrade a token-bearing request to integer markers. |

Nano retains its existing eligibility checks in `N7Job.smali` (at most 50 selected frames and 16,000,000 sensor sites). The v2 Nano producer mirrors progress to the v1 integer channel for older consumers. A v2 consumer paired with a legacy producer falls back after commit if there is no v2 header. V1 has no generation field. Its safety depends on a fresh job directory, an empty request and a marker no older than the request.

Night defaults to full-raster packing. The explicit opt-in is the boolean `n7NightDngStreaming` in Android SharedPreferences `preferences`, default false. No UI toggle is added. `NightJob.merge` calls `startPacker` after alignment/noise preparation and before `NightNet.run`. Night never emits integer progress. Enable overlap only for validation with paired runtime components. Its 20-frame FP32 tensor, frame mapping, render and output pixels are unchanged.

## V2 schema and lifecycle

1. `N7DngStream.begin` refuses an existing request, header, progress file, raster or commit. It generates a UUID without hyphens and atomically moves `n7-request.tmp` to `n7-stream`. The launchers retain the token independently of native output. `JsrSfProcessor.engine` runs the existing `n7_dng.py` entry point. Use a new directory and token for any new fusion attempt.
2. After `DngRaster` opens and sizes `result.dng`, `n7::DngStream` publishes the immutable header via a closed same-directory temporary file and rename. For a 64×48 Nano sensor the header is

   ```json
   {"version":2,"token":"0123456789abcdef0123456789abcdef","producer":"nano","sensorScale":2,"width":128,"height":96,"stride":768,"offset":16384,"stripRows":64,"format":"RGB16LE"}
   ```

   `producer` is `nano` with `sensorScale=2` or `night` with `sensorScale=1`. A 100×60 Night sensor gives width 100, height 60 and stride 600. Width and height are final raster dimensions in sensor orientation. Orientation affects TIFF metadata, never the producer's row count. Each site is three interleaved little-endian unsigned 16-bit samples in RGB order. There is no row padding. Byte row `y` begins at `offset + y*stride`, where `stride = 6*width` and `offset = 16384`.
3. The single writer calls `written(x,y,w,h)` **after** each successful `DngRaster::write`. Nano passes doubled core coordinates from its serialized render task. Night passes the sensor-resolution tile coordinates directly. The helper checks row-major coverage and a consistent height within a band. Only the last horizontal tile can publish a boundary. A gap, overlap or failed v2 publication stops speculative progress without changing pixel writes.
4. Each `n7-rows.json` atomically replaces its predecessor. A marker for the first 64 rows is

   ```json
   {"version":2,"token":"0123456789abcdef0123456789abcdef","rows":64}
   ```

   `rows` is an exclusive completed **output-row** count. The prefix [0, rows) is immutable. Counts must be positive, even, at most height and multiples of 64 except for the exact final height. Native bands are normally 1024 rows for Nano and 512 for Night. A consumer can miss intermediate markers. Polling the same file repeatedly is harmless. A newly published file must strictly advance the count. A final marker equal to height is mandatory for streamed completion.
5. After native writers finish and the sensor-oriented DNG preview exists, Java atomically renames `n7-dng.tmp` to `n7-dng.json`. The existing spec carries dimensions, `night:true` for Night, orientation, exposure data, offset, black, scale, white and render information. V2 adds `streamToken`. Native marker success cannot substitute for this commit. The token correlates attempts within trusted local storage. It is not an authentication mechanism.

## Validation and recovery

`stream_rows(job, timeout=180)` uses a monotonic producer-wait deadline and 35 ms polling. JSON objects are size-bounded. Duplicate keys, invalid numeric types and non-finite control values are rejected. Sensor dimensions in `n7-classic.json` must be positive and even, at most 16384 per axis and at most 128 million sites. Validate the Bayer phase vector when present. Cross-check producer, scale and output dimensions against both the sensor and commit. Require offset 16384, black 8192, scale 57343, white 65535, orientation 1–8 and positive finite render gain. The committed file must be exactly `16384 + height*width*6` bytes.

The consumer records file identities from open descriptors. It pins the raster identity across partial reads and checks the final size and modification time after completion. It also checks the request, sensor metadata, commit and successful stream controls for replacement before final publication. Atomic rename provides local reader visibility. The protocol assumes a single trusted producer and does not provide crash-durable storage or per-strip checksums.

| Condition | Action |
| --- | --- |
| Missing, malformed, stale or mismatched header or marker, backwards count, rewritten count, missing final count | Discard speculative strips. Wait within the original deadline for a valid current commit. Recompress from row zero if available. |
| Producer stops or the deadline expires | Use a valid already committed raster if present. Otherwise fail explicitly and clean up scratch. |
| Replaced request, stale commit token, invalid sensor/spec, truncated committed raster, changed observed raster identity or mutation after final-row observation | Reject publication. A new capture attempt needs a fresh directory. |
| Stale or damaged `stream.part`, discontinuous offsets or incomplete strip table | Remove stale scratch before starting. Discard damaged staging and retry full compression against the verified source. |
| JPEG helper, preview, metadata, header or final TIFF verification fails | Leave the source intact. The Java launcher can retry full packing after the stream child exits. Never run competing packers against a live Night child. |

`write_strips` checks exact input lengths and complete compressed writes. It drains futures in row order, retaining at most workers + 1 pending strips. Streaming uses three workers, full packing uses four and can retry serially on worker/resource failure. The final strip may contain fewer than 64 rows. `finish` checks contiguous offsets, positive lengths, strip count and total byte length. It builds and verifies a temporary TIFF before atomically replacing the source. Existing preview, description, lens data, orientation, codec tag 305, black/white tags and classic TIFF bounds are preserved. Success logs `N7_STREAM <count> strips activeMs <ms>`. Recovery logs `N7_STREAM fallback <reason>`.

## Integration and validation boundary

- Nano smali changes are limited to the retained token field, `startPacker` request creation and `startDng` spec field. The existing launcher, eligibility checks, retry and publication paths remain. Broader Nano bounded-wait migration is tracked in [Night recovery](NIGHT_RECOVERY.md).
- Night retains `BoundedWait.Stage.DNG` for child exit, interruption propagation, JPEG-finally cleanup and outer process retirement. The stream child can start before this wait. The optional retry refuses to launch while the first packer is alive. Keep the pinned release overlay's worker register and progress hooks under review when changing `merge`.
- Run `python -B tests/n7_dng_stream.py` with NumPy, Pillow, tifffile and imagecodecs. The host substitutes a lossless RGB16 JPEG codec for the Android library. Tests use the real profile reader, preview, TIFF writer and decoder and compare full and streamed bytes. `g++ -std=c++17 -O2 tests/n7_dng_stream.cpp` exercises the publisher. `python -B tools/validate_dev.py --d8` includes `N7DngStreamTest`.
- Before enabling Night by default, verify paired native libraries, runtime assets, merged smali, device codec parity, rotated and edge-sized captures, peak memory during overlap, storage pressure, cancellation and end-to-end latency. P1d JTL reliability and FirstRun work can proceed independently.
