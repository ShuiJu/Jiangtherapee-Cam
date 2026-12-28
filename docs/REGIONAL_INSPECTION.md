# P2f regional high-resolution inspection

## Viewer contract

`GalleryViewerActivity` offers **像素检查** for still images. The button uses the centre of the current pan and zoom. A long press inside the preview uses the pressed point. Both map through the actual fitted, panned preview rectangle into normalized upright coordinates. Without a preview, inspection starts at the centre. A failed preview leaves the action available, including for [DNG-first](DNG_FIRST.md) originals. A long press that opened inspection consumes the rest of that pointer stream.

`RegionInspection` is a modal view over the existing viewer. Back returns to the same item, transform and controls. Paging, zoom, drag-to-close, video, sharing, editing, favourites and the existing JPEG detail layer remain in the viewer. The action row scrolls if its 48 × 62 dp minimum cells do not fit. Inspection has a 48 dp back target, a 56 × 48 dp **1:1** reset and a 64 × 52 dp locator showing the upright crop, viewport and selected site. The locator works without an embedded image.

The view starts at one source pixel per physical view pixel. Drag pans, pinch zooms from 1× to 16×, double tap toggles 1× and 4×, and a single tap selects a pixel. The crosshair follows the centre during navigation. The heading shows stored width, height and orientation. The status gives the current scale, sample domain, bit depth and display caveat. **原图 X / Y** are zero-based stored coordinates. **读取中** replaces the values until the corresponding tile is present.

The preview supplies a starting position only. System thumbnails may have different crops or framing. Coordinates and samples inside inspection come from the opened original. No export, development job, cache raster, temporary original or full-resolution bitmap is requested by inspection.

## Source selection and decoding

`RegionReader` opens the URI read-only with a cancellable provider request. A seekable descriptor and a usable length are required. The signature selects one of two paths.

### Classic TIFF and LinearRaw DNG

`RegionTiff` reads bounded fields with positional `FileChannel` reads. It accepts little- and big-endian classic TIFF, up to 0xffffffff bytes, 65,535 per axis, 512 entries per directory, 16 direct SubIFDs and 65,536 strips or tiles. It checks offsets, lengths, arrays, dimensions, crop and channel layout before serving samples.

* Nano and Night use the [N7 writer](DNG_STREAMING.md). With a thumbnail, IFD0 describes the preview and the non-reduced LinearRaw image is a SubIFD. Previewless files put LinearRaw in IFD0. The reader accepts both, including a short final strip. It reads orientation from the pixel directory with IFD0 as fallback. It never takes sample values from the thumbnail.
* The supported image has three unsigned, interleaved, equal-depth channels. Photometric interpretation is LinearRaw (34892) or full-size RGB (2) in an ordinary TIFF. ActiveArea is top, left, bottom, right. Integer DefaultCropOrigin is relative to ActiveArea. DefaultCropSize must fit inside it. Missing fields default to the whole active area.
* Uncompressed data supports 8, 10, 12, 14 and 16 bits per channel. Each storage row has exactly `ceil(blockWidth × 3 × bits / 8)` bytes. The last packed byte may contain unused bits. Packed codes are MSB first, and 16-bit words use file byte order. Only the intersecting byte span is read, including any partial first and last bytes. The reader skips the leading bits before extracting the first channel. Strips use image width. Tiles use the declared full storage width and height even at padded right and bottom edges. Padding never becomes a source coordinate.
* Compression 7 requires independent 16-bit lossless JPEG SOF3 blocks. `RegionJpeg` supports a single interleaved scan, matching component order, 1 × 1 sampling, local Huffman tables, zero point transform, predictors 1–7, stuffed bytes and category 16. The first site starts at 32,768. The first row uses the left neighbour and the first column uses the row above. Subsequent sites use the selected predictor and 16-bit modular reconstruction. Only one predictor row and the intersecting output samples are retained. An intersecting compressed block must be decoded through its end marker. Unrelated blocks are skipped.
* The usual 64-row N7 strips are scheduled in 64-row bands. A single strip decode can supply several adjacent display tiles. Other storage layouts use 256-row bands. Storage tiles and display tiles need no common alignment.

### Platform JPEG and PNG

`RegionRaster` checks the original before creating `BitmapRegionDecoder`. Encoded length is limited to 32 MiB because platform decoders can retain the input. It admits 8-bit baseline JPEG with all components in the first scan and non-interlaced, static PNG. Progressive and multi-scan JPEG and interlaced PNG can require image-wide intermediate storage. The probe limits traversal to 512 JPEG marker steps or 8,192 PNG chunks and reads orientation from bounded IFD0 entries in JPEG APP1 Exif or PNG eXIf. Absent or unspecified raster orientation defaults to 1.

The platform decoder must report the probed dimensions. Each request uses a stored rectangle at sample size one. A returned bitmap must have the requested dimensions, at most 256 KiB of allocation, ARGB_8888 configuration and sRGB colour space. Platform support and native scratch usage still depend on the Android build.

## Coordinates and sample domains

All boxes are half-open. Cache keys, display bitmaps and optional sample arrays stay in stored-raster order. `RegionModel.Geometry` subtracts the crop origin from `(x,y)`, then swaps axes for orientations 5–8. This gives the following operations in upright axes.

| Orientation | Swap | Reverse horizontal | Reverse vertical |
| --- | --- | --- | --- |
| 1 | No | No | No |
| 2 | No | Yes | No |
| 3 | No | Yes | Yes |
| 4 | No | No | Yes |
| 5 | Yes | No | No |
| 6 | Yes | Yes | No |
| 7 | Yes | Yes | Yes |
| 8 | Yes | No | Yes |

For indices, a reversal uses `extent - 1 - index`. Canvas transforms edges using `extent - edge`, so stored pixel centres land at upright `(u + 0.5, v + 0.5)`. The inverse undoes the reversals and swap, then restores the crop origin. A tap subtracts viewport padding and integer pan origin, divides by scale and floors both axes. Out-of-view and out-of-crop taps are ignored. Initial positioning and locator jumps centre the containing pixel before rounding the pan origin. Integer edges align the grid at 1:1. The same inverse maps visible corners back to stored tile demand.

| UI domain | Numeric R, G, B | Display |
| --- | --- | --- |
| 相机线性 RGB | Original unsigned LinearRaw codes, including the black pedestal. Nano and Night supply 16 bits. | Approximation using black and white levels, as-shot neutral and the sRGB transfer curve. No camera matrix, lens correction, local tone processing or JTL look. |
| 线性 sRGB | Stored linear codes for the three recognized developed models below. | sRGB transfer curve for viewing. |
| 文件 RGB | Stored RGB TIFF integers at file depth. | An 8-bit approximation without ICC profile conversion. |
| 显示 sRGB | Android decoded 8-bit sRGB from the tile's `getPixel`, before overlay or background compositing. | The decoded display bitmap. Original encoded channels, wide-gamut values and source precision cannot be recovered from these numbers. |

Developed provenance uses exact UniqueCameraModel matches for `JCam JTL Linear sRGB`, `JCam ToLeica 65000 Linear sRGB` and `Prism RAW 65000 Linear sRGB`, consistent with the [JTL reader](JTL_COLOR.md). TIFF display conversion uses separate lookup tables. The readout uses the untouched three-channel sample array, even where the display clips.

## Memory and scheduling

* The centred inspection plane is at most 1,024 × 1,728 physical pixels in either orientation. Demand expands the visible stored rectangle by 32 pixels per edge, then aligns to a 256 × 256 or 256 × 64 grid and clips to the crop. At the largest 1:1 window, 8 × 6 full square tiles cover the worst alignment. At ten bytes per site this is 31,457,280 bytes (30 MiB). The narrower bands also fit.
* [Quality and Balanced](QUALITY_PERFORMANCE_POLICY.md) keep this viewport and a **32 MiB** access-ordered cache. Saver pairs a 640 × 1024 px viewport with **16 MiB**. Its 6 × 4 worst square-tile alignment costs 15 MiB at ten bytes per site. The dialog and reader share the selection captured at open. All modes retain the same pixel mapping, zoom and decode guards.
* Accounting sums `Bitmap.getAllocationByteCount()` and two bytes per retained short. A full TIFF tile normally costs 256 KiB for display plus 384 KiB for samples. A platform tile only retains the bitmap. Before publishing a complete band the worker evicts least-recently-used entries outside current demand. If pinned entries and new allocations cannot fit, the session reports failure. The cache never admits an over-budget band.
* A TIFF request spans at most 2,048 × 256 sites, including any gaps between missing tiles. The sample band is at most 3 MiB. New TIFF tiles for a full band normally hold up to 5 MiB before admission, with one temporary ARGB array of at most 256 KiB per tile conversion. Uncompressed input uses one row span of at most 12 KiB.
* Each compressed storage block is limited to 16 MiB encoded and 2,097,152 pixels. One request may reconstruct at most 12,582,912 compressed sites. Each block is read in chunks of at most 64 KiB. The JPEG predictor row is at most `3 × 65,535` integers. TIFF offset and length arrays together use at most 1 MiB, and the three display tables at most 192 KiB.
* These are cache and working-buffer bounds. Total RSS also includes object overhead, allocation and collection timing, graphics resources, platform codec state and the existing gallery caches. The gallery's ordinary preview and zoom layer have independent lifetimes.

One worker owns each inspection descriptor and decoder. A fair process-wide semaphore permits one inspection decoder open or band decode at a time. The session stores the latest demand and one running request. A gesture advances a volatile generation, replaces demand and allows 35 ms for gestures to settle. The next missing horizontal band is chosen by distance to the selected stored row. No session monitor is held during file or codec work.

Cancellation is checked between tiles, compressed input chunks, JPEG markers and rows, uncompressed rows and display conversion rows. A platform decode already in progress may run to completion. Generation checks discard obsolete results, and a queued region error is checked again on the main thread before it can dismiss the dialog. Redraws are coalesced and read current cache entries only.

Changing items, pausing, stopping or destroying the viewer dismisses inspection. Dialog stop closes the session idempotently, invalidates demand, drops the cache, removes pending UI callbacks, interrupts the worker and cancels provider opening. The worker owns descriptor close and platform decoder recycling. Tile bitmaps still referenced by drawing are left to normal Android reclamation.

## Fallback and verification

An unavailable source, non-seekable descriptor, missing permission, failed codec, invalid layout or exhausted budget returns to the viewer with a Chinese reason. Files at most 256 pixels on both axes stay in the ordinary viewer. Unsupported inputs include Bayer mosaics, BigTIFF, reduced-only images, planar or floating-point data, non-unit pixel scaling, fractional crops, linearization tables, spatial black levels, interleaved rows, sub-tile reordering, extra row padding, JPEG restart intervals, shared JPEG tables and other compression schemes. The viewer can still offer its existing open, share and edit actions. Inspection never substitutes thumbnail values or invokes a full-image fallback.

Host checks for this change

* `python -B tools/validate_dev.py --d8` compiled 129 app Java files plus the ABI stub, checked 370 smali types, 30 stubs and 189 members, produced one DEX and passed 27 JVM programs. `RegionInspectionTest` checks all eight transforms and inverses, odd crop origins, pixel centres, pan and zoom, cache admission and eviction, cancellation, stale errors, packed rows and SOF3. Its largest measured tile demand was 31,457,280 bytes.
* `python -B tests/regional_inspection.py` passed six tests. The host runs the shipping Java parsers under `-Xmx48m` against independent sample bytes and header fixtures. The 18,496 × 13,888 previewless fixture contains two valid strips, with deliberately invalid unrelated strips. This tests selective decoding. The Android platform decoder and UI are outside the JVM fixtures.
* DNG streaming, JTL colour, alignment quality and noise calibration passed 14, 7, 6 and 2 Python tests respectively. All five standalone C++ harnesses passed. The final D8 output accepted both release overlays, retained the Night worker in `v17` at both injected callbacks and assembled with the handwritten smali at API 29.

Device verification remains pending. On the Xperia XQ-CQ72 check MediaStore seekability and access loss, both N7 layouts, edge and mirrored pixel picks against known references, camera and developed colour notices, JPEG/PNG region support and colour conversion, and unsupported inputs. Exercise long press after pan, fast pinch and pan, narrow windows, large fonts, rotation, backgrounding, repeated open/close, back, paging, editing and video. Measure first-tile latency, cancellation delay, peak RSS, graphics memory and descriptor recovery on large Nano and Night outputs. Packaging and native/kernel pairing remain separate.
