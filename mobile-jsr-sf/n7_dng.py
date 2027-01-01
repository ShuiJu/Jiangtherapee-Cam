"""Package an N7 camera-linear raster as a lossless JPEG DNG."""

from collections import deque
from concurrent.futures import ThreadPoolExecutor
import errno
from fractions import Fraction
from io import BytesIO
import json
from math import isfinite, log2
import os
from pathlib import Path
import re
import struct
import sys
import tempfile
import zlib
from time import monotonic, sleep

from PIL import Image, JpegImagePlugin
import tifffile

import classic_dng_profile as profile
from lossless_jpeg import encode_rgb16


STRIP_ROWS = 64
RASTER_OFFSET = 16384


def write_strips(source, output, w, h, rows=STRIP_ROWS, workers=4):
    offsets, lengths = [], []
    def read(count):
        data = source.read(count*w*6)
        if len(data) != count*w*6:
            raise OSError("Incomplete N7 RGB16 strip")
        return data

    def write(strip):
        offsets.append(output.tell())
        size = output.write(strip)
        if not size or size != len(strip):
            raise OSError("Incomplete compressed N7 strip")
        lengths.append(size)
    if workers <= 1 or h <= rows:
        for y in range(0,h,rows):
            count = min(rows, h-y)
            write(encode_rgb16(read(count),w,count))
        return offsets, lengths
    pending = deque()
    with ThreadPoolExecutor(max_workers=workers) as pool:
        for y in range(0,h,rows):
            count = min(rows, h-y)
            if len(pending) >= workers + 1:
                write(pending.popleft().result())
            pending.append(pool.submit(encode_rgb16,read(count),w,count))
        while pending:
            write(pending.popleft().result())
    return offsets, lengths



def field(kind, *values):
    if kind == 2:
        data = values[0].rstrip("\0").encode("ascii", "replace") + b"\0"
        return kind, len(data), data
    fmt = {1: "B", 3: "H", 4: "I", 5: "I", 7: "B", 10: "i"}[kind]
    if len(values) == 1 and isinstance(values[0], (tuple, list, bytes)):
        values = tuple(values[0])
    count = len(values) // (2 if kind in (5, 10) else 1)
    return kind, count, struct.pack("<" + fmt * len(values), *values)


def ifd(tags, start, private_offset=None):
    entries = bytearray(struct.pack("<H", len(tags)))
    extra = bytearray()
    base = start + 6 + 12 * len(tags)
    for code, (kind, count, data) in sorted(tags.items()):
        entries.extend(struct.pack("<HHI", code, kind, count))
        if code == 50740 and private_offset is not None:
            entries.extend(struct.pack("<I", private_offset))
        elif len(data) <= 4:
            entries.extend(data.ljust(4, b"\0"))
        else:
            entries.extend(struct.pack("<I", base + len(extra)))
            extra.extend(data)
            if len(data) % 2:
                extra.append(0)
    return entries + bytes(4) + extra


# Preserve capture settings and timestamps, without copying raster-dependent opcodes.
EXIF_FIELDS = {
    33434: ("ExposureTime", 5),
    33437: ("FNumber", 5),
    34855: ("ISOSpeedRatings", 3),
    36867: ("DateTimeOriginal", 2),
    36868: ("DateTimeDigitized", 2),
    36881: ("OffsetTimeOriginal", 2),
    37386: ("FocalLength", 5),
    37521: ("SubsecTimeOriginal", 2),
    41989: ("FocalLengthIn35mmFilm", 3),
    42036: ("LensModel", 2),
}


def reference_metadata(reference, spec):
    color = profile.read_embedded_dng_profile(reference)
    if not color or not color["native_bayer_compatible"] or not {50721, 50728} <= color["exact_tags"].keys():
        raise ValueError("Missing reference RAW camera matrix or as-shot white balance")
    identity = {code: field(2, value) for code, key in
                ((271, "make"), (272, "model"), (50708, "unique_camera_model"))
                if (value := color["identity"].get(key))}
    if 50708 not in identity:
        identity[50708] = field(2, color["identity"].get("model") or "JCam JSR-Nano camera")
    with tifffile.TiffFile(reference) as f:
        main = f.pages[0].tags
        exif_tag = main.get(34665)
        exif = exif_tag.value if exif_tag is not None else {}
        exif_fields = {}
        for code, (name, kind) in EXIF_FIELDS.items():
            value = exif.get(name)
            if value is None and code in main:
                value = main[code].value
            if value is not None:
                exif_fields[code] = field(kind, value)
        if 306 in main:
            identity[306] = field(2, main[306].value)
        if 50730 in main:
            num, den = main[50730].value
            baseline = num / den if den else 0
        else:
            baseline = 0
    if spec.get("exposureNs", 0) > 0:
        exposure = Fraction(spec["exposureNs"], 10**9)
        exif_fields[33434] = field(5, exposure.numerator, exposure.denominator)
    if 0 < spec.get("iso", 0):
        iso = spec["iso"]
        exif_fields[34855] = field(3, min(iso, 65535))
        if iso >= 65535:
            exif_fields[34867] = field(4, iso)
    if spec.get("aperture", 0) > 0:
        aperture = Fraction(spec["aperture"]).limit_denominator(10_000)
        exif_fields[33437] = field(5, aperture.numerator, aperture.denominator)
    for code, kind, _, value, _ in color["exact_tags"].values():
        identity[code] = field(kind, value)
    return identity, exif_fields, baseline


def image_fields(width, height, bits, photometric, compression, rows, offsets, lengths):
    return {
        256: field(4, width), 257: field(4, height), 258: field(3, bits, bits, bits),
        259: field(3, compression), 262: field(3, photometric), 273: field(4, offsets),
        277: field(3, 3), 278: field(4, rows), 279: field(4, lengths), 284: field(3, 1),
    }


def lens_metadata(job):
    calibration = job / "n7-render.bin"
    if not calibration.is_file():
        return b""
    # Preserve the exact four meshes used by the native preview. Ordinary DNG
    # GainMap opcodes can clip after multiplying and run before highlight recovery.
    opcodes = calibration.read_bytes()[12:]
    if not opcodes:
        return b""
    cfa = json.loads((job / "n7-classic.json").read_text(encoding="utf-8"))["cfa"]
    if sorted(cfa) != [0, 1, 1, 2] or struct.unpack_from(">I", opcodes)[0] != 4:
        raise ValueError("Invalid N7 lens calibration")
    return b"JCam\0N7Lens\x01" + bytes(cfa) + opcodes


def _move_new(source, target):
    """Atomically move the verified inode without replacing an earlier commit."""
    if os.name == "nt":
        os.rename(source, target)  # Windows rename fails if the destination exists.
        return
    import ctypes
    # Android API 30+ and Linux. Fail closed if no atomic no-replace move exists.
    move = getattr(ctypes.CDLL(None, use_errno=True), "renameat2", None)
    if move is None:
        raise OSError(errno.ENOSYS, "Atomic DNG move unavailable")
    move.argtypes = [ctypes.c_int, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p, ctypes.c_uint]
    at_fdcwd, no_replace = -100, 1
    if move(at_fdcwd, os.fsencode(source), at_fdcwd, os.fsencode(target), no_replace):
        code = ctypes.get_errno()
        raise OSError(code, os.strerror(code), str(target))


def _move_primary(packed, target):
    # Some Android app sandboxes permit rename but deny hard links. Keep the
    # verified inode as primary. Only the disposable cache result is a copy.
    size = packed.stat().st_size
    if os.name == "posix":
        space = os.statvfs(packed.parent)
        if space.f_bavail * space.f_frsize < size + (32 << 20):
            raise OSError(errno.ENOSPC, "Insufficient DNG copy space")
    copy = packed.with_name("cache-copy.tmp")
    with packed.open("rb") as src, copy.open("xb") as out:
        while block := src.read(256 << 10):
            out.write(block)
        out.flush()
        os.fsync(out.fileno())
        if out.tell() != size:
            raise OSError("Incomplete DNG cache copy")
    _move_new(packed, target)
    copy.replace(packed)
    print("N7_DNG private atomic move, cache copy", flush=True)


def commit_primary(job, packed, spec):
    """Commit the verified inode outside the disposable capture cache."""
    request = job/"dng-first"
    if not request.exists():
        return
    key = _read(request, 12)[0].decode("ascii")
    if not re.fullmatch("[a-f0-9]{12}", key):
        raise ValueError("Invalid DNG job identity")
    root = Path(os.environ["N7_DNG_ROOT"])
    folder = root/key
    target = folder/"primary.dng"
    kind = "NIGHT" if spec.get("night") else "NANO"
    offer = f"{key} {kind} {spec['width']} {spec['height']}"
    if (not root.is_absolute() or root.is_symlink() or folder.is_symlink()
            or _read(folder/"offer", 128)[0] != offer.encode("ascii")
            or (folder/"claim").exists() or target.exists()):
        raise ValueError("Stale DNG reservation")
    with packed.open("r+b") as stream:
        crc = zlib.crc32(stream.read(RASTER_OFFSET))
        os.fsync(stream.fileno())
    proof = f"{offer} {packed.stat().st_size} {crc}"
    with (folder/"verified").open("wb") as receipt:
        receipt.write(proof.encode("ascii"))
        receipt.flush()
        os.fsync(receipt.fileno())
    try:
        os.link(packed, target)
    except PermissionError as error:
        if error.errno not in (errno.EPERM, errno.EACCES):
            raise
        _move_primary(packed, target)
    if os.name == "posix":
        fd = os.open(folder, os.O_RDONLY | os.O_DIRECTORY)
        try:
            os.fsync(fd)
        finally:
            os.close(fd)


def thumbnail(preview, w, h, optional):
    try:
        # Validate and append the same bounded bytes. A failed Android compressor
        # may leave an empty/truncated JPEG even if cleanup was interrupted.
        data, _ = _read(preview, 8 << 20)
        with Image.open(BytesIO(data)) as jpeg:
            pw, ph = jpeg.size
            if (jpeg.format != "JPEG" or jpeg.mode != "RGB" or not data.endswith(b"\xff\xd9")
                    or max(pw, ph) > 1600 or abs(pw / ph - w / h) > 2 / min(pw, ph)):
                raise ValueError("Invalid N7 embedded preview")
            sampling = JpegImagePlugin.get_sampling(jpeg)
            if not 0 <= sampling <= 2:
                raise ValueError("Invalid N7 preview sampling")
        return data, pw, ph, sampling
    except (OSError, ValueError, SyntaxError, MemoryError, Image.DecompressionBombError):
        if not optional:
            raise
        print("N7_DNG no embedded preview", flush=True)
        return b"", 0, 0, 0


def finish(dest, reference, preview, spec, lens_data=b"", streamed=None, *, guards=None):
    w, h = spec["width"], spec["height"]
    start, black, scale, white = (spec[key] for key in ("offset", "black", "scale", "white"))
    description = "JCam 11.3 Night 601750" if spec.get("night") else "JCam 11.3 Nano"
    eo_raw = start + w * h * 6
    if dest.stat().st_size != eo_raw or start != RASTER_OFFSET or min(w, h) <= 0 or (w | h) & 1:
        raise ValueError("Invalid N7 raster size")
    jpeg, pw, ph, subsampling = thumbnail(preview, w, h, (dest.parent/"dng-first").is_file())
    jpeg_size = len(jpeg)
    orientation = spec["orientation"]
    if not 1 <= orientation <= 8:
        raise ValueError("Invalid N7 orientation")
    identity, exif_fields, baseline = reference_metadata(reference, spec)
    if spec.get("darktableAuto"):
        baseline = 0.0
    baseline += log2((white - black) / scale * spec.get("renderExposureScale", 1.0))
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        packed = Path(tmp) / dest.name
        if streamed:
            scratch, offsets, lengths = streamed
            try:
                if guards and _stamp(scratch.stat()) != guards[scratch]:
                    raise ValueError("N7 scratch replaced")
                scratch.replace(packed)
            except (OSError, ValueError) as error:
                raise StreamError("N7 streamed file unavailable") from error
            finally:
                if guards:
                    guards.pop(scratch, None)
        with packed.open("r+b" if streamed else "wb") as output, dest.open("rb") as source:
            output.seek(start)
            source.seek(start)
            rows = STRIP_ROWS
            if streamed:
                end = start
                for offset, size in zip(offsets, lengths):
                    if offset != end or size <= 0:
                        raise StreamError("Invalid N7 streamed strip range")
                    end += size
                if (len(offsets) != len(lengths) or len(offsets) != (h+rows-1)//rows
                        or output.seek(0, 2) != end):
                    raise StreamError("N7 streamed strips incomplete")
            else:
                try:
                    offsets, lengths = write_strips(source, output, w, h, rows)
                except (RuntimeError, MemoryError):
                    # A constrained device may lack resources to start worker threads.
                    source.seek(start)
                    output.seek(start)
                    output.truncate()
                    offsets, lengths = write_strips(source, output, w, h, rows, workers=1)
            # LibRaw's lossless DNG reader walks TileOffsets, but treats
            # StripOffsets as one JPEG. Reuse complete full-width bands.
            tile_width = (w + 15) & ~15
            first = 0 if tile_width != w else h // rows
            for i in range(first, len(offsets)):
                y = i * rows
                count = min(rows, h-y)
                source.seek(start + y*w*6)
                raw = source.read(count*w*6)
                if len(raw) != count*w*6:
                    raise OSError("Incomplete N7 tile")
                if tile_width != w:
                    pad = bytes(6*(tile_width-w))
                    raw = b"".join(raw[x:x+w*6]+pad for x in range(0,len(raw),w*6))
                raw += bytes((rows-count)*tile_width*6)
                if i == first:
                    output.seek(offsets[i])
                    output.truncate()
                offsets[i] = output.tell()
                tile = encode_rgb16(raw, tile_width, rows)
                lengths[i] = output.write(tile)
                if not tile or lengths[i] != len(tile):
                    raise OSError("Incomplete compressed N7 tile")
            preview_start = output.tell()
            private_offset = preview_start + jpeg_size
            if private_offset + (private_offset % 2) + len(lens_data) >= 2**32:
                raise ValueError("N7 compressed raster exceeds classic TIFF size")
            output.write(jpeg)
            if lens_data:
                output.write(bytes(private_offset % 2))
                private_offset = output.tell()
                output.write(lens_data)
            output.seek(0)
            write_header(output, w, h, pw, ph, start, black, white, orientation, identity, exif_fields,
                         baseline, subsampling, preview_start, jpeg_size, rows, offsets, lengths,
                         lens_data, private_offset, description)
        with tifffile.TiffFile(packed) as saved:
            main = saved.pages[0]
            raw = main.pages[0] if jpeg_size else main
            if (jpeg_size and (main.shape != (ph, pw, 3) or main.databytecounts != (jpeg_size,)
                               or main.dataoffsets != (preview_start,) or main.compression != 7)):
                raise ValueError("N7 DNG preview verification failed")
            if (main.tags[270].value != description or raw.subfiletype != 0
                    or main.tags[274].value != orientation or main.tags[305].value != "JCam N7 V5"
                    or raw.shape != (h, tile_width, 3) or raw.bitspersample != 16 or raw.photometric != 34892
                    or not raw.is_tiled or raw.tilewidth != tile_width or raw.tilelength != rows
                    or raw.tags[50829].value != (0, 0, h, w)
                    or raw.compression != 7 or raw.dataoffsets != tuple(offsets)
                    or raw.databytecounts != tuple(lengths) or raw.tags[50717].value != (white,) * 3
                    or raw.tags[50714].value != (black, 1) * 3
                    or (lens_data and main.tags[50740].value != lens_data)):
                raise ValueError("N7 DNG header verification failed")
        if guards:
            _unchanged(guards)
        commit_primary(dest.parent, packed, spec)
        packed.replace(dest)
    print(f"N7_DNG {w}x{h} linear RGB16 lossless JPEG, {len(offsets)} tiles, "
          f"{dest.stat().st_size} bytes, lens metadata {len(lens_data)} bytes", flush=True)


def write_header(output, w, h, pw, ph, start, black, white, orientation, identity, exif_fields,
                 baseline, subsampling, preview_start, jpeg_size, rows, offsets, lengths, lens_data, private_offset, description):
    main = image_fields(pw, ph, 8, 6, 7, ph, (preview_start,), (jpeg_size,))
    main.update(identity)
    main.update({
        # Tag 305 is the codec marker used by mobile and desktop readers.
        270: field(2, description),
        254: field(4, 1), 274: field(3, orientation), 305: field(2, "JCam N7 V5"),
        330: field(4, 0), 34665: field(4, 0),
        530: field(3, ((1, 1), (2, 1), (2, 2))[subsampling]), 531: field(3, 1),
        50706: field(1, 1, 4, 0, 0), 50707: field(1, 1, 1, 0, 0),
        50730: field(10, round(baseline * 1_000_000), 1_000_000),
        50970: field(4, 2),
    })
    # LibRaw 0.22.2 wraps each decoded JPEG row at ImageWidth. Include
    # horizontal padding in the stored raster and crop it with ActiveArea.
    tile_width = (w + 15) & ~15
    raw = image_fields(tile_width, h, 16, 34892, 7, rows, offsets, lengths)
    raw[322] = field(4, tile_width)
    raw[323], raw[324], raw[325] = raw.pop(278), raw.pop(273), raw.pop(279)
    raw.update({
        254: field(4, 0), 50713: field(3, 1, 1),
        50714: field(5, black, 1, black, 1, black, 1),
        50717: field(4, white, white, white), 50718: field(5, 1, 1, 1, 1),
        50719: field(4, 0, 0), 50720: field(4, w, h), 50829: field(4, 0, 0, h, w),
    })
    if lens_data:
        main[50740] = (1, len(lens_data), lens_data)
    if jpeg_size:
        raw_start = 8 + len(ifd(main, 8, private_offset))
        raw_ifd = ifd(raw, raw_start)
        exif_start = raw_start + len(raw_ifd)
        main[330] = field(4, raw_start)
    else:
        # DNG permits LinearRaw in IFD0. Do not invent a thumbnail or leave
        # YCbCr metadata / a dangling SubIFD on the camera-linear raster.
        for code in (273, 278, 279, 330, 530, 531):
            del main[code]
        main.update(raw)
        raw_ifd = b""
        exif_start = 8 + len(ifd(main, 8, private_offset))
    main[34665] = field(4, exif_start)
    exif_fields[36864] = field(7, b"0232")
    header = b"II*\0\x08\0\0\0" + ifd(main, 8, private_offset) + raw_ifd + ifd(exif_fields, exif_start)
    if len(header) > start:
        raise ValueError("N7 DNG directories exceed reserved header")
    output.write(header)


class StreamError(ValueError):
    """Only the speculative strips failed. The committed raster can still be packed."""


def _stamp(stat):
    # Windows reports different ctime semantics for stat(path) and fstat(fd).
    return stat.st_dev, stat.st_ino, stat.st_size, stat.st_mtime_ns


def _unchanged(guards):
    for path, stamp in guards.items():
        if _stamp(path.stat()) != stamp:
            raise ValueError(f"Replaced N7 input: {path.name}")


def _read(path, limit=4096):
    # Read and identify the same open file. A marker rename during a read is legal.
    with path.open("rb") as source:
        data = source.read(limit + 1)
        stamp = _stamp(os.fstat(source.fileno()))
    if len(data) > limit or len(data) != stamp[2]:
        raise ValueError(f"Invalid N7 control file: {path.name}")
    return data, stamp


def _object(data):
    def invalid(value):
        raise ValueError(f"Invalid N7 number {value}")

    def unique(pairs):
        result = dict(pairs)
        if len(result) != len(pairs):
            raise ValueError("Duplicate N7 field")
        return result

    value = json.loads(data.decode("utf-8"), object_pairs_hook=unique, parse_constant=invalid)
    if type(value) is not dict:
        raise ValueError("Expected N7 JSON object")
    return value


def _expect(obj, **fields):
    for key, value in fields.items():
        if type(obj.get(key)) is not type(value) or obj[key] != value:
            raise ValueError(f"Invalid N7 {key}")


def _dimensions(meta, night):
    w, h = meta.get("width"), meta.get("height")
    if (type(w) is not int or type(h) is not int or min(w, h) <= 0
            or max(w, h) > 16384 or (w | h) & 1 or w*h > 128000000):
        raise ValueError("Invalid N7 sensor dimensions")
    if "cfa" in meta:
        cfa = meta["cfa"]
        if (not isinstance(cfa, list) or len(cfa) != 4 or any(type(v) is not int for v in cfa)
                or sorted(cfa) != [0, 1, 1, 2]):
            raise ValueError("Invalid N7 sensor CFA")
    return (w, h) if night else (2*w, 2*h)


def _validate_spec(spec, meta, token):
    night = spec.get("night", False)
    if type(night) is not bool:
        raise ValueError("Invalid N7 producer")
    w, h = _dimensions(meta, night)
    _expect(spec, width=w, height=h, offset=RASTER_OFFSET, white=65535)
    if not night and spec.get("black") == 512:
        # Nano HDR uses an integral codes-per-base-white scale, at most 32x
        # plus capture-result rounding. The exact reciprocal goes into 50730.
        scale = spec.get("scale")
        if type(scale) is not int or not 1999 <= scale < 65023 or type(spec["black"]) is not int:
            raise ValueError("Invalid N7 HDR scale")
    else:
        _expect(spec, black=8192, scale=57343)
    for key, value in dict(stride=6*w, stripRows=STRIP_ROWS, format="RGB16LE",
                           sensorScale=1 if night else 2, producer="night" if night else "nano").items():
        if key in spec:
            _expect(spec, **{key: value})
    if "streamToken" in spec and (not isinstance(spec["streamToken"], str)
                                  or not re.fullmatch("[0-9a-f]{32}", spec["streamToken"])):
        raise ValueError("Invalid N7 commit token")
    if token is not None and spec.get("streamToken") != (token or None):
        raise ValueError("Stale N7 raster commit")
    orientation = spec.get("orientation")
    gain = spec.get("renderExposureScale", 1)
    if (type(orientation) is not int or not 1 <= orientation <= 8
            or type(gain) not in (int, float) or not isfinite(gain) or gain <= 0):
        raise ValueError("Invalid N7 render metadata")
    return w, h


def _wait(path, deadline):
    while not path.is_file():
        if monotonic() >= deadline:
            raise TimeoutError(f"Timed out waiting for {path.name}")
        sleep(.035)


def _compress(job, meta, token, deadline, guards, observed):
    commit = job/"n7-dng.json"
    header = job/"n7-stream.json"
    ready = job/("n7-rows.json" if token else "n7-rows")
    raster, scratch = job/"result.dng", job/"stream.part"
    control = {}
    if token:
        while not header.is_file():
            if commit.is_file() or monotonic() >= deadline:
                raise StreamError("Missing N7 stream header")
            sleep(.035)
        data, control[header] = _read(header)
        info = _object(data)
        night = info.get("producer") == "night"
        w, h = _dimensions(meta, night)
        _expect(info, version=2, producer="night" if night else "nano", token=token,
                sensorScale=1 if night else 2, width=w, height=h, stride=6*w,
                offset=RASTER_OFFSET, stripRows=STRIP_ROWS, format="RGB16LE")
    else:
        if (job/"night.flag").exists() or header.exists() or (job/"n7-rows.json").exists():
            raise StreamError("Legacy N7 markers require a v1 Nano job")
        w, h = _dimensions(meta, False)
    offsets, lengths = [], []
    next_y = 0
    elapsed = 0.
    last = None
    with scratch.open("xb") as out:
        out.seek(RASTER_OFFSET)
        while True:
            if monotonic() >= deadline:
                raise TimeoutError("N7 raster producer timed out")
            # Check the commit first. Its publication happens after the last marker.
            committed = commit.is_file()
            if committed:
                guards[commit] = _stamp(commit.stat())
            _unchanged(control)
            _unchanged(guards)
            if not ready.is_file():
                if last or committed:
                    raise StreamError("Missing N7 row marker")
                sleep(.035)
                continue
            data, stamp = _read(ready)
            if stamp != last:
                if token:
                    marker = _object(data)
                    _expect(marker, version=2, token=token)
                    end = marker.get("rows")
                else:
                    if not re.fullmatch(rb"[0-9]{1,5}\s*", data) or stamp[3] < guards[job/"n7-stream"][3]:
                        raise StreamError("Invalid legacy N7 marker")
                    end = int(data)
                if (type(end) is not int or not next_y < end <= h or end % 2
                        or (end != h and end % STRIP_ROWS)):
                    raise StreamError("Invalid or rewritten N7 row marker")
                begin = monotonic()
                with raster.open("rb") as source:
                    current = _stamp(os.fstat(source.fileno()))
                    if current[2] != RASTER_OFFSET + 6*w*h:
                        raise StreamError("Invalid N7 stream size")
                    if observed.setdefault("identity", current[:2]) != current[:2]:
                        raise StreamError("N7 raster replaced or truncated")
                    if end == h:
                        observed["final"] = current
                    source.seek(RASTER_OFFSET + 6*w*next_y)
                    more, sizes = write_strips(source, out, w, end-next_y, workers=3)
                offsets.extend(more)
                lengths.extend(sizes)
                next_y, last = end, stamp
                elapsed += monotonic() - begin
                if end == h:
                    control[raster] = current
            if committed:
                if next_y != h:
                    raise StreamError("Missing final N7 row marker")
                control[ready] = last
                _unchanged(control)
                break
            sleep(.035)
        out.flush()
        scratch_id = _stamp(os.fstat(out.fileno()))[:2]
    guards[scratch] = _stamp(scratch.stat())
    if guards[scratch][:2] != scratch_id:
        raise StreamError("N7 stream scratch replaced")
    return (scratch, offsets, lengths), (w, h), elapsed, control


def stream_rows(job, timeout=180, *, guards=None):
    """Speculate on completed rows. Only the atomic final spec authorizes export."""
    deadline = monotonic() + timeout
    if guards is None:
        guards = {}
    request, classic = job/"n7-stream", job/"n7-classic.json"
    scratch, raster, commit = job/"stream.part", job/"result.dng", job/"n7-dng.json"
    scratch.unlink(missing_ok=True)
    token = streamed = None
    observed = {}
    success = False
    try:
        data, guards[classic] = _read(classic, 256*1024)
        meta = _object(data)
        if request.is_file():
            data, guards[request] = _read(request, 32)
            token = data.decode("ascii")
            if token and not re.fullmatch("[0-9a-f]{32}", token):
                raise ValueError("Invalid N7 stream request")
            try:
                streamed, dimensions, elapsed, control = _compress(job, meta, token, deadline, guards, observed)
            except (OSError, ValueError, MemoryError, RuntimeError) as error:
                guards.pop(scratch, None)
                scratch.unlink(missing_ok=True)
                print("N7_STREAM fallback", str(error), flush=True)
            _wait(commit, deadline)
        data, stamp = _read(commit, 65536)
        if guards.setdefault(commit, stamp) != stamp:
            raise ValueError("Replaced N7 raster commit")
        spec = _object(data)
        w, h = _validate_spec(spec, meta, token)
        if (job/"night.flag").exists() and not spec.get("night"):
            raise ValueError("Invalid N7 Night commit")
        guards[raster] = _stamp(raster.stat())
        if guards[raster][2] != RASTER_OFFSET + 6*w*h:
            raise ValueError("Incomplete committed N7 raster")
        if (observed.get("identity", guards[raster][:2]) != guards[raster][:2]
                or observed.get("final", guards[raster]) != guards[raster]):
            raise ValueError("N7 raster replaced during compression")
        if streamed:
            if dimensions != (w, h) or control[raster] != guards[raster]:
                raise ValueError("N7 raster changed after streaming")
            guards.update(control)
            print("N7_STREAM", len(streamed[1]), "strips activeMs", round(1000*elapsed), flush=True)
        _unchanged(guards)
        success = True
        return spec, streamed
    finally:
        if not success:
            scratch.unlink(missing_ok=True)


def main(job, timeout=180):
    guards = {}
    try:
        spec, streamed = stream_rows(job, timeout, guards=guards)
        args = job/"result.dng", job/"0.dng", job/"dng-preview.jpg", spec, lens_metadata(job)
        try:
            finish(*args, streamed=streamed, guards=guards)
        except StreamError as error:
            print("N7_STREAM fallback", str(error), flush=True)
            (job/"stream.part").unlink(missing_ok=True)
            finish(*args, guards=guards)
    finally:
        (job/"stream.part").unlink(missing_ok=True)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
