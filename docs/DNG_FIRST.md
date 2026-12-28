# P2e large-resolution DNG workflow

## Selection and scope

**大图先保存 DNG** in `PowerPanel` uses `preferences.largeDngFirst`, default on. The cutoff is strictly greater than **48,000,000 output pixels**. Nano doubles both decoded axes before the test. Night uses decoded dimensions. Single RAW uses the dimensions in `RawStore.Saved.metadata`. Exactly 8000 × 6000, smaller captures and opt-out keep the existing companion JPEG path. JPEG-only captures, the dedicated Instant handoff and other burst modes keep their own processing.

For paired Nano, the switch also selects the [preflight output allowance](HIGH_MP_OUTPUT.md). Selection and shutter read the current preference. Burst diagnostics snapshot it for spool, measured stride and allocation in `DngFirst.nanoBitmap`. A queued burst keeps that choice. If the actual decoded crop no longer qualifies after a bounded grant, allocation fails before creating a full bitmap. All stream, session, decoder, frame-count, raw-window, calibrated backend, output size, classic TIFF and free-space constraints remain in force. Nano still calls `N7Htp.Job.admitRaw` after alignment and checks the Java/native grant. Night still uses `NightNet.checkBitmap` and its runtime memory plan.

## Ordering and failure boundaries

1. **Single RAW.** Both Camera2 and NDK completion paths in `CameraEngine.smali` call `DngFirst.single` after the existing writer has saved a DNG. The existing URI is the original. The helper marks `jpegDeferred`, records a shortcut when possible and preserves the selected JTL profile handoff. `developSingle` checks `notice` before `RawRenderPipeline.exportCaptureJpeg`. If bookkeeping fails after the save, the user can open the DNG from the gallery. There is no additional insert.
2. **Fusion.** `N7Job.smali` calls `DngFirst.nanoBitmap` with its diagnostics. Night continues to use `DngFirst.bitmap`. A bounded bitmap or a failed bounded allocation selects deferred processing for that job even if the preference changes mid-fusion. The native tile writer still writes every camera-linear RGB16 sample. Native streaming may compress completed rows in parallel. Only the final `n7-dng.json` permits TIFF completion, as described in [DNG streaming](DNG_STREAMING.md).
3. **Reservation and thumbnail.** Before the final spec rename, Java creates a private reservation and writes its ID into the job's `dng-first` file. It attempts a sensor-oriented JPEG thumbnail only when native rendering completed. The deferred path skips full-frame JPEG compression, EXIF injection, ICC replacement and companion MediaStore insertion. `DngFirst.engine` supplies `N7_DNG_ROOT` to early, full-pack, fallback and recovery children.
4. **Private completion.** `mobile-jsr-sf/n7_dng.py` validates the inputs, lossless strips, final TIFF directories, geometry, orientation, levels and lens payload. It rechecks input identities before committing. `commit_primary` checks the offer, syncs the finished file and receipt, then creates a non-replacing hard link named `primary.dng` where supported. The permission-denied fallback below atomically moves the same verified inode. Both paths sync the private directory on POSIX and replace the cache raster with a packed file. Removing the cache name leaves the private DNG intact. A loose raster or speculative strip file never qualifies. A crash before the link or move gives no guarantee of a completed original.
5. **Album publication.** The existing cancellation gate closes at publication. The live path checks reservation identity, regular files, exact lengths and either the same inode or byte equality across both files. `DngFirst.publishOne` checks free space against file size plus 32 MiB, revalidates the record and creates an exclusive claim before calling `RawStore.publishFiles` with one private DNG. The helper requires a returned row with `IS_PENDING=0` and an exact readable length. It persists the URI before releasing the private file. A late diagnostics or sidecar failure consults the durable outcome before reporting failure. A private DNG and an album save have distinct messages.
6. **Development.** The user opens the saved URI from **处理与恢复** or the gallery. The panel rechecks the record and readable length, then opens `ColorActivity`. The DNG path bypasses raster color conversion. `JtlWorker` and `JtlSession` keep the original URI and input-byte identity. A decoder error, process failure or export failure leaves the source available for another attempt. Only acknowledged export success retires the private development reminder. [JEQ1](JTL_RELIABILITY.md) continues to own command replay, CPU fallback and uncertain export publication. Opening a DNG creates no new export command.

The guarantee covers completed originals. Storage or memory exhaustion during capture, fusion, strip compression, TIFF construction or the private commit can still prevent completion. A separately saved album DNG survives the loss of the app's private records. Clearing app data or uninstalling can erase an unpublished private original.

## Durable records and recovery

On the Android 14 Xperia, both pack attempts failed at `os.link` with EACCES. Only EACCES or EPERM selects the fallback. It checks space for one extra packed file plus 32 MiB on POSIX, creates and syncs a disposable copy in the packer's temporary directory in 256 KiB blocks, then moves the verified original using `renameat2(RENAME_NOREPLACE)` on Android/Linux. The Windows test host uses its non-replacing rename. An existing destination, other link errors, insufficient space or unavailable no-replace support fail closed. Android exposes the libc entry point from API 30. Live publication compares distinct files in 128 KiB blocks. Recovery always uses the verified private inode and the same exclusive claim. The copy window can cost one additional packed DNG on disk. No new album insert or replay path is introduced.

`DngFirstStore` uses `getNoBackupFilesDir()/dng-first-v1/<id>/`. The limit is 64 directories, with no automatic eviction of pending originals. Burst capacity is checked before bitmap allocation and again on reservation. The ID is 12 lowercase hexadecimal characters. Each record is at most 4096 bytes, written via a synced temporary file and atomic replacement. Directory sync is attempted where supported.

| File | Evidence |
| --- | --- |
| `record` | Big-endian Java data stream. Magic `0x444e4731` (DNG1), modified UTF ID, kind, display name and cache folder, two int32 dimensions, modified UTF state and URI, int64 byte count, trailing CRC32 of preceding bytes. RAW has an empty folder and a saved URI, with byte count zero when unrecorded. |
| `offer` | ASCII `id kind width height` for NANO or NIGHT. The cache marker contains only the ID. |
| `verified` | The offer followed by the file length and unsigned CRC32 of the complete 16 KiB reserved header, separated by spaces. |
| `primary.dng` | The verified packed inode. Retry checks a regular file, classic TIFF size, little-endian magic, header CRC and reservation binding. The receipt does not cover every payload byte. |
| `claim` | Exclusive create before any album insert. An interrupted attempt cannot be replayed by removing this marker. |

| Effective state | Evidence and panel behavior |
| --- | --- |
| PREPARING | Reservation only. An interrupted job has no publish action. A matching sealed cache may offer **重新封装并保存**. |
| READY | PREPARING plus a verified private file, without a claim. **待保存** offers **保存已封装的 DNG** without fusion or repacking. |
| CLAIMED | PREPARING plus a claim. **保存状态未确认** asks the user to check the album. No automatic or manual second insert, even if the crash occurred immediately before the first insert. |
| DEFERRED | Confirmed URI, or an already saved single RAW. **DNG 已保存** and **待显影** offer **从 DNG 显影**. |
| FAILED | Development did not complete. The record still points to the saved DNG. Reopening uses the same source and the existing JTL queue. |
| EXPORTED | An export was acknowledged. Cleanup removes private bookkeeping, including on the next scan after interruption. |

READY and CLAIMED are derived on read. The record itself remains PREPARING until album acknowledgement. Live owners suppress competing actions. Stale selections must match current identity, state, folder, geometry, name, byte count and URI before mutation. Unknown or damaged records grant no publish or delete authority. Explicit removal of a published reminder leaves MediaStore untouched. The separate private cleanup confirmation warns that the DNG may be the only copy.

The [P2b repack protocol](PROCESSING_PANEL.md) remains distinct. `DngRecovery` and `RecoveryFiles` seal only eligible failed full-pack jobs. Deferred seals include the marker, require no companion JPEG and allow an absent thumbnail. Repack validates the original reservation, dimensions, kind and folder, copies the named inputs to fresh scratch space and reuses the same private ID. Once a verified primary exists, the panel prefers it over the old cache. Missing or changed input, an active writer and an existing claim exclude unsafe replay. Cancellation can stop publication while leaving an already committed private DNG available.

## Preview geometry and memory

The [P2h processing policy](QUALITY_PERFORMANCE_POLICY.md) sets the optional JPEG quality argument to 95, 92 or 85 for Quality, Balanced or Saver. `DngFirst.thumbnail` uses the Nano/Night shutter snapshot. The grid, bitmap allocation, validation ceiling, previewless fallback and claim protocol stay the same. Single RAW and full-size JPEG encoding are unaffected.

`native/n7_preview_grid.hpp` defines the shared grid for `native/n7v5.cpp` and `native/night.cpp`. The long edge is 1600, the short edge rounds to nearest with integer arithmetic. A target coordinate `i` samples `floor((2i + 1) × source / (2 × target))`. Each half-open tile owns exactly the samples in its source range. Native rendering applies the original gain, exposure and display transform at those coordinates, honors row stride and rotates using LibRaw flips 0, 3, 5 or 6. Full-size axes retain identity sampling.

| Example output | Former upright ARGB | Bounded upright ARGB | Full RGB16 raster on disk |
| --- | ---: | ---: | ---: |
| Nano 8064 × 6048 from 4032 × 3024 | 186.05 MiB | 1600 × 1200, 7.32 MiB | 279.07 MiB |
| Nano 18496 × 13888 from 9248 × 6944 | 979.89 MiB | 1600 × 1201, 7.33 MiB | 1469.84 MiB |
| Night 8192 × 6144 | 192.00 MiB | 1600 × 1200, 7.32 MiB | 288.00 MiB |

These are pixel payloads at four or six bytes per pixel. A square preview costs at most 9.77 MiB. Sensor rotation may temporarily need a second bounded bitmap. Estimates exclude stride padding, the 16 KiB raster header, codec buffers, tile scratch, accelerator allocations and mapped pages. The private hard link adds no second DNG payload. Album publication still needs space for a copy.

Paired deferred Nano budgets 64 MiB for preview output. Two square ARGB buffers cost 20,480,000 bytes, leaving 44.47 MiB for padding, rotation scratch, JPEG encoding, buffered I/O and row work. The packer validates a thumbnail of at most 8 MiB. That validation limit alone does not bound encoder RSS. `DngRaster::write` uses positional row writes and `Output::paste` samples the preview grid from tiles. The full raster stays in the disk estimate. Strip compression, page cache and driver residency can still cause pressure. The separate peak reserve and live admission remain mandatory.

For a large production output, a null bitmap skips native preview work and retains normal admission. Nano's small null-bitmap graph fixtures still follow the sample path. A failed reduced bitmap lock or preview scratch reservation omits `n7-preview-ok`. A missing, truncated or invalid thumbnail in a deferred job allows LinearRaw in IFD0, with no dangling SubIFD or YCbCr tags. A valid thumbnail stays in IFD0 with LinearRaw in the SubIFD. Both forms preserve tag 305, reference profile, as-shot neutral, exposure, orientation, black/white levels, lens data and lossless RGB16 strips. `N7DngPreview` and `GalleryThumbnails` avoid a full LibRaw unpack when a recognized previewless N7 file has no system thumbnail. The editor can still read the strips.

## JTL import and color

* `JtlRaster.prepare` leaves DNG bytes unchanged. `mobile-jtl/jtl/linear_dng.py` reads either IFD layout. Float scratch and clipping masks larger than 48 MiB use temporary mappings with a free-space check. Writing uncertainty through the inverse orientation view avoids a second full-size contiguous mask. One byte per pixel at 18496 × 13888 is about 245 MiB. Large mapped pages can still become resident.
* `JtlColor.importProblem` caps Android raster decoding and 16-bit PNG preflight at 64 × 1024² pixels. For `P` pixels the memory checks use 128 MiB plus `16P` bytes for the Android mapped path or `8P` for 16-bit PNG. Android additionally checks 32 MiB plus `14P` bytes of scratch disk and a 512 MiB decoded buffer cap. The limits do not apply to the LinearRaw strip reader.
* [P2d color handling](JTL_COLOR.md) remains in force. JPEG previews use decoder draft sizing. For managed 16-bit PNG, `engine.pixels` composites alpha by strips and reduces contiguous BGR(A) before reversing channels for a large preview. The original full OpenCV decode remains. ICC, transfer, decoded precision, fallback notices and export profiles keep their existing semantics. Full development, recovery scratch and JPEG export can still be expensive.

## Verification

Host checks include `python -B tools/validate_dev.py --d8`, `DngFirstStoreTest`, the four Python suites and five standalone C++ harnesses. `tests/n7_dng_stream.py` compares decoded RGB16 bytes, reads previewless files through JTL and removes the disposable job name. `tests/jtl_color.py` covers all eight TIFF mask orientations and large mapped storage. The release check for this source change is a temporary D8 disassembly, overlay application, hook resolution and smali assembly. Verify the Night worker remains in `v17` at both injected callbacks.

For device validation check hard links or the atomic move and directory sync across cache and no-backup directories, MediaStore visibility and lengths, kill points around private commit, claim and URI acknowledgement, full storage, missing provider access, bitmap allocation and rotation failure, actual peak RSS, portrait orientation, gallery compatibility with both layouts, and repeated editor failure, cancellation and export. Exercise exactly 48 MP, larger admitted modes and opt-out on the same device. Regional full-resolution inspection belongs to P2f.
