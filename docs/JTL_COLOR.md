# JTL raster color and precision

P2d covers the editor launched by `ColorActivity`. The executable chain is
`JtlWorker` → `libjtlrunner.so -BusS …/jtl/mobile.py <input>` →
`gallery_fast._worker_fast`. The classic burst and DNG producer in
`mobile-jsr-sf/run.py` and `dng.py` is upstream. Its preview JPEG does not
supply the raster for a JTL RAW develop.

## Audit and current contract

| Stage | Before P2d | Current behavior |
| --- | --- | --- |
| Bayer, LinearRaw DNG | Sensor/LibRaw or `linear_dng` camera matrices, white balance and scene handling to linear sRGB. Optional RAW first look and cache. | Unchanged. RAW calibration takes priority over any embedded preview profile. No raster sidecar. |
| JPEG | Pillow draft/EXIF orientation and RGB decode. Embedded ICC converted to 8-bit sRGB via mobile LittleCMS. No profile meant assumed sRGB. | Original file, EXIF orientation, 8-bit RGB codes. Interpret supported ICC or EXIF before grading. APP14 describes RGB/YUV/CMYK coding. CMYK/YCCK uses decoder RGB fallback with notice. |
| PNG up to 8 bits | Pillow, palette/alpha handling, same ICC transform as JPEG. No explicit cICP, sRGB, gAMA or cHRM policy. | Original file. Prescribed PNG tag order below. Expand palette, composite transparency on white, retain RGB basis. |
| PNG 16 bits | OpenCV unchanged decode, full RGB copy. An embedded profile called desktop Qt `profile16`, unavailable on the Android path. Other files assumed sRGB. | OpenCV reads unchanged unsigned 16-bit channels. BGR reversal is a view, white matte in strips, EXIF orientation retained. Managed input bypasses Qt and the 8-bit CMS path. |
| WebP, HEIC/HEIF, AVIF | Full software ImageDecoder bitmap forced to sRGB, then a private PNG. No check of ICC/nclx, actual precision or gamut. | Read ICC/nclx and depth, request matching RGB or extended linear RGB, inspect source and returned color/config. Hand off mapped RGBA bytes and explicit encoding. Platform support varies. |
| Grade | Linear RGB, fixed luma weights and style engine, sRGB transfer for display codes. | Linear RGB in the selected D65 primaries. Keep those coordinates through controls, model, tiles, composition and grain. Apply the sRGB curve for internal display codes independently of primaries. |
| Preview | Untagged 8-bit PNG and default Android bitmap/window. | Source, analysis, comparison, rendered and photographic inspection PNGs carry matrix ICC for wide RGB with the internal sRGB curve. sRGB previews retain default interpretation. Android handles display conversion. |
| JPEG, TIFF, pair | All used the bundled sRGB ICC. | 8-bit JPEG APP2 ICC and unsigned 16-bit RGB TIFF ICC tag 34675 use the selected primaries and canonical SDR transfer. Linear TIFF stays linear. JPEG from linear uses the sRGB curve in the same primaries. |
| Linear DNG export | Packed 10-bit linear sRGB and `ColorDng.jtlHeader`. | Same format. Selecting DNG converts wide RGB to linear sRGB and clips to its cube before the existing packer. The editor warns on import. |

The provisional gallery thumbnail can precede the worker's `source` event.
It is replaced when the managed source arrives. TIFF remains an export option.
The picker has no native TIFF import contract. Paths for standalone desktop
inputs without an Android plan are separate.

## Input policy

`JtlWorker` hashes the original bytes and calls `JtlRaster.prepare` before
starting either worker. Byte sniffing still selects the file type.
`JtlMetadata`, `JtlIcc` and `JtlColor` have no Android dependencies.

* PNG validates relevant CRCs through the first IDAT. Priority is RGB
  full-range cICP, iCCP, sRGB, then gAMA/cHRM. Recognized chromaticities
  need D65. gAMA 1.0 means linear, near 0.45455 means an approximate
  2.2 power curve. Missing chromaticities assume sRGB primaries. Missing
  gamma assumes the sRGB curve. Each partial assumption is shown.
* JPEG assembles ICC_PROFILE segments by index and checks duplicate,
  missing and inconsistent counts. ICC wins over EXIF ColorSpace 1 or 2
  and InteroperabilityIndex R98 or R03. APP14 transform 0 or 1 alone
  supplies no gamut. JPEG gain maps and high-precision JPEG decoding are
  outside this path. For a multi-image JPEG the editor develops the
  ordinary SDR image that Pillow exposes.
* WebP follows RIFF sizes and odd-byte padding to ICCP. HEIF and AVIF
  walk `meta/pitm`, `iprp/ipco` and `ipma` associations, including essential
  bits and 16-bit property indices. Prefer primary-item `prof` or `rICC`
  over `nclx`. Read channel depth from `pixi` where present. Without a
  property map only an unambiguous color property of each kind is used.
  The platform handles YUV matrix, range, orientation and codec support.
  Track-level video color, auxiliary images and sequences are outside scope.
* ICC recognition checks header, class, RGB/XYZ PCS, table bounds and
  D50-adapted RGB colorants. Match common D65 sRGB, Display P3, Adobe
  RGB and BT.2020 matrices within 0.003 per coefficient. Match all three
  shapers using `curv` or `para` types 0–4 against 65 sample points
  with maximum absolute error below 0.0016. Reject forward LUT profiles.
  Explicit RGB ICC `cicp` can identify HLG or PQ on a matching matrix.
  No decisions depend on the profile name.
* Coded primaries 1, 12 and 9 select sRGB, P3 and BT.2020. Transfer
  identifiers 1/6, 4, 8, 13, 14/15, 16 and 18 select BT.709-like,
  gamma 2.2, linear, sRGB, BT.2020-like, PQ and HLG respectively.
  These are canonical approximations. Adobe gamma uses 563/256.
* Absent, invalid, unsupported or over-budget metadata falls back to
  sRGB with a notice. A decoder can still reject a damaged file.
  The parser seeks over image payloads. Limits are 2 MiB of reads,
  1,024 blocks, 512 KiB per ICC including inflated iCCP, 128 ICC tags,
  65,536 entries per sampled curve, 512 EXIF entries per visited IFD and
  128 KiB per HEIF association table. No unbounded recursive box walk.

## Renderer and display

The private job's `jtl-color.json` version 1 identifies working primaries,
the linear source-to-sRGB 3×3 matrix, input depth, buffer precision, decoded
transfer, export transfer, layout, geometry, byte stride and Chinese notice.
The buffer encoding can differ from the original file encoding. These
fields describe the actual handoff. A missing plan for an Android raster
fails closed. The worker installation marker is `jtl-1.3.2-v113-color1`.
The original-byte identity, RAW preview cache, journal, CPU replay and
publication ownership in [JTL reliability](JTL_RELIABILITY.md) are unchanged.

`engine.pixels` returns the transfer alongside raster codes. `engine.linear`
decodes that transfer for both proxy and tile paths, including the legacy
CPU adapter. A saturated P3 red remains (1, 0, 0) in P3. Its linear sRGB
equivalent is about (1.225, −0.042, −0.020). Premature clipping would lose
the distinction from sRGB red. White balance, luma, exposure, manual
controls, the vivid model and accelerated kernels retain their existing
coefficients. The same numeric adjustment can have a different visual
effect in a different basis. This work supplies no new model calibration.
A grade can still reach the limits of its working gamut.

For native tagged HDR rasters the worker evaluates ST 2084 in nits or
inverse HLG with a 1,000-nit reference display, BT.2020 luma and system
gamma 1.2. The SDR shoulder divides each linear channel by 203 plus the
pixel's peak in nits. Output uses the sRGB curve in the same primaries.
Android-only HDR formats use the codec's SDR rendition in the requested
primaries, subject to platform clipping and possible sRGB fallback. No
HDR mastering metadata, gain map or HDR output is promised.

`gallery_fast` attaches the preview ICC after grading and before PNG
encoding. Diagnostic false colors and motion masks are UI colors.
`JtlWorker.decode` uses BitmapFactory and `JtlCanvas` draws tagged bitmaps.
On the first source, `JtlRaster.source` requests a wide window only if both
the configuration and decoded bitmap indicate wide gamut. Otherwise the
ordinary sRGB window handles preview. The display may clip colors that
remain in the export. The persistent notice sits beside the export hint
and is independent of the CPU fallback message. Examples include
“未标明色彩空间，按 sRGB 处理”, “色彩信息异常或不受支持，按 sRGB 处理”,
“系统解码为 8 位”, “PQ 转为 SDR，亮部会压缩”, “Display P3 色域，DNG 转为 sRGB”,
“按 sRGB 预览” and “JPEG 仅 8 位”.

`icc_mobile.RasterColor` builds compact ICC v4 D50 matrix/shaper profiles
from the declared working basis. It never embeds untrusted profile bytes.
The 16-bit internal sRGB-curve codes are converted with a transfer LUT after
grain. Paired JPEG reads the TIFF transfer so the conversion happens once.
JPEG remains lossy. The 16-bit stage can round codes, especially very dark
power-curve samples. Canonical profiles preserve supported gamut and
encoding semantics without promising byte-identical metadata or pixels.
Only DNG applies the wide-to-sRGB matrix for export. The existing NEON
and Python packers still receive sRGB-curve codes. `JtlWorker.publish`
streams JPEG/TIFF unchanged and prepends the existing DNG header for
packed pixels. `DevelopProfile` and `DevelopQueue` retain recipe identity.
`JpegProfile`, `DngColor`, `LinearBayerDng` and capture tone curves do
not define the editor's output profile.

## Memory, precision and remaining checks

* Android-only formats still need one full software bitmap at a time.
  The limit is 64 × 1,048,576 pixels and 512 MiB of native buffer.
  For deep or unspecified-depth SDR, request linear extended sRGB first.
  Only verified F16 takes the signed scRGB route. Otherwise retry with
  the named target. Validate wide source primaries and returned color
  space before labeling. Unknown output layouts fail explicitly.
  A deep buffer cannot restore precision already lost inside a codec.
* `input.rgba` maps the exact native rows, including padding. Supported
  arm64 formats are premultiplied RGBA8, RGB10_A2 and RGBA_F16. The
  worker composites over white and converts extended RGB back to the
  selected basis before clipping. It streams at most 64 rows per block
  to a private 3 or 6 byte/pixel RGB cache, atomically installed for
  preview, export and CPU replay. Allow up to 14 bytes/pixel plus padding
  and the original file on disk before renderer scratch. Mapped pages
  still consume memory while resident.
* Native 16-bit PNG still requires a full OpenCV decode. White matte and
  output transfer use strips. Downsize contiguous BGR(A) before channel
  reversal on the large preview path. No extra full-frame float color
  transform or compressed-input NumPy copy. Existing render scratch,
  180 MiB threshold for JPEG/DNG staging, TIFF memmap and full JPEG
  encoder buffers remain. These paths are unsuitable for an assumption
  of constant total memory at arbitrary resolution.
* Run `python -B tools/validate_dev.py --d8` and `python -B tests/jtl_color.py`.
  The latter needs host Pillow with LittleCMS, OpenCV, NumPy, tifffile
  and a JDK. It compiles the pure parser, feeds actual plans to the
  manual worker loop, checks ICC transforms against reference samples,
  verifies 16-bit TIFF, JPEG, paired output, photographic preview layers,
  10-bit DNG codes, nonzero exposure, HDR rendering and mapped buffer
  layouts. ONNX initialization is skipped with strength, grain and
  chroma disabled. Host tests cannot exercise ImageDecoder, model weights
  or vendor libraries.
* Device validation remains for real HEIF/AVIF/WebP tags and decoder
  precision, F16 signed range, HDR rendition, alpha and orientation,
  wide-window versus sRGB comparison, editor layout and fallback notices,
  accelerated versus CPU preview/export, cancellation, large-image peak
  memory and storage, MediaStore pair linkage and Gallery ICC rendering.
  Recheck the overlay receiver on the eventual release DEX. Source
  integration leaves release parity and packaging deferred.
