"""GalleryAI JTL acceleration, adapted for the JCam rendering worker."""

# Derived from GalleryAI (MIT). See notices/GalleryAI-MIT.txt.

from concurrent.futures import ThreadPoolExecutor
import ctypes as ct
import gc
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
import time

import cv2
import numpy as np
from PIL import Image
import tifffile

import ort_mobile

# Bind libjtlfast.so (XNNPACK ORT + NEON helpers) when available before loading engine/mobile.
_FAST_LIB = None
_fast_path = Path(os.environ.get("JTL_LIB", "")) / "libjtlfast.so"
if os.environ.get("JTL_SAFE") != "1" and _fast_path.is_file() and os.environ.get("JTL_DISABLE_FAST") != "1":
    try:
        _fast = ct.CDLL(str(_fast_path))
        _ptr = ct.c_void_p
        _f32_ptr = ct.POINTER(ct.c_float)
        _u16_ptr = ct.POINTER(ct.c_uint16)
        _u8_ptr = ct.POINTER(ct.c_uint8)
        for _name, _args, _ret in [
            ("open", [ct.c_char_p], _ptr),
            ("close", [_ptr], None),
            ("error", [], ct.c_char_p),
            ("run", [_ptr, ct.POINTER(ort_mobile.Tensor), ct.c_size_t, ct.POINTER(ct.c_char_p), ct.c_size_t], _ptr),
            ("output", [_ptr, ct.c_size_t, ct.POINTER(ort_mobile.Tensor)], ct.c_int),
            ("release", [_ptr], None),
        ]:
            _fn = getattr(_fast, "jtl_" + _name)
            _fn.argtypes = _args
            _fn.restype = _ret
        _fast.jtl_sample_map_nchw.argtypes = [
            _f32_ptr, ct.c_int, ct.c_int, ct.c_int,
            _f32_ptr, ct.c_int, _f32_ptr, ct.c_int, _f32_ptr,
        ]
        _fast.jtl_sample_map_nchw.restype = None
        _fast.jtl_nchw_to_srgb_u16.argtypes = [
            _f32_ptr, ct.c_int, ct.c_int, ct.c_int, ct.c_int, ct.c_int, ct.c_int, _u16_ptr,
        ]
        _fast.jtl_nchw_to_srgb_u16.restype = None
        _fast.jtl_nchw_to_srgb_u8.argtypes = [
            _f32_ptr, ct.c_int, ct.c_int, ct.c_int, ct.c_int, ct.c_int, ct.c_int, _u8_ptr,
        ]
        _fast.jtl_nchw_to_srgb_u8.restype = None
        _fast.jtl_u16_to_u8.argtypes = [_u16_ptr, _u8_ptr, ct.c_size_t]
        _fast.jtl_u16_to_u8.restype = None
        _fast.jtl_pack_linear_dng_strip.argtypes = [_u16_ptr, ct.c_int, ct.c_int, _u8_ptr]
        _fast.jtl_pack_linear_dng_strip.restype = None
        ort_mobile.lib = _fast
        _FAST_LIB = _fast
    except Exception as _err:
        print(f"[jcam_gallery_entry] libjtlfast fallback: {_err}", file=sys.stderr, flush=True)

import darkroom
import evidence_grid
import pipeline
import engine
import inspection
import mobile
import sensor
import texture
from icc_mobile import RasterColor

_legacy = os.environ.get("JTL_SAFE") == "1"
if _legacy:
    if _FAST_LIB is not None:
        raise RuntimeError("旧版 JTL 启动时仍启用了加速库")
    cv2.setNumThreads(1)
    if hasattr(cv2, "ocl"):
        cv2.ocl.setUseOpenCL(False)
    from legacy_adapter import Engine as Renderer
    import legacy_texture as texture
else:
    Renderer = engine.Engine

def _cache_camera_fast(image, cancelled):
    # Keep up to 220 MB (covers 12-18 MP float32 RGB) in memory instead of writing/memmapping flash.
    if image.nbytes <= 220 * 1024 ** 2:
        return image
    try:
        if shutil.disk_usage(tempfile.gettempdir()).free < image.nbytes + 128 * 1024 ** 2:
            return None
        with tempfile.TemporaryFile() as store:
            for top in range(0, len(image), 128):
                if cancelled():
                    raise InterruptedError("已取消")
                store.write(memoryview(image[top:top + 128]).cast("B"))
            store.flush()
            return np.memmap(store, dtype="f", mode="r", shape=image.shape)
    except InterruptedError:
        raise
    except OSError:
        return None


engine.cache_camera = _cache_camera_fast


def _model_grade_key(grade):
    return (
        grade.ev, grade.strength,
        grade.brightness,
        grade.contrast,
        grade.saturation,
        grade.vibrance,
        grade.shoulder,
        grade.curves,
        grade.chroma,
        grade.temperature,
        grade.tint,
        grade.vignette,
    )


def _u16_strip_to_u8(strip, dst_u8):
    if _FAST_LIB is not None:
        s = np.ascontiguousarray(strip, dtype=np.uint16)
        _FAST_LIB.jtl_u16_to_u8(
            s.ctypes.data_as(ct.POINTER(ct.c_uint16)),
            dst_u8.ctypes.data_as(ct.POINTER(ct.c_uint8)),
            s.size,
        )
    else:
        dst_u8[...] = ((strip.astype("uint32") + 128) // 257).astype("uint8")


def _pack_dng_strip(strip, out_buf):
    if _FAST_LIB is not None:
        s = np.ascontiguousarray(strip, dtype=np.uint16)
        _FAST_LIB.jtl_pack_linear_dng_strip(
            s.ctypes.data_as(ct.POINTER(ct.c_uint16)),
            s.shape[0], s.shape[1],
            out_buf.ctypes.data_as(ct.POINTER(ct.c_uint8)),
        )
    else:
        shifts = np.arange(9, -1, -1, dtype=np.int32)
        f = strip.astype(np.float32) / 65535
        lin = np.where(f <= 0.04045, f / 12.92, ((f + 0.055) / 1.055) ** 2.4)
        vals = np.rint(lin * 1023).astype(np.uint16)
        bits = (vals[..., None] >> shifts) & 1
        out_buf[...] = np.packbits(bits.reshape(len(strip), -1), axis=1).reshape(-1)


def _capture_value(tag, value):
    from fractions import Fraction
    from PIL.TiffImagePlugin import IFDRational

    if tag in (271, 272, 306, 36867, 42036):
        if isinstance(value, str) and value.isascii() and 0 < len(value) < 160:
            return value
        return None
    # tifffile returns (numerator, denominator), Pillow uses IFDRational.
    # Some writers also encode whole values as integers or one-item arrays.
    try:
        if isinstance(value, (tuple, list)):
            if len(value) == 1:
                value = value[0]
            elif len(value) == 2 and tag != 34855 and value[1] > 0:
                value = Fraction(*value)
            else:
                return None
        if isinstance(value, (str, bytes, bool)):
            return None
        number = Fraction(value)
        if tag == 34855:
            # 65535 signals an extended ISO value, not a measured ISO.
            if number.denominator == 1 and 0 < number < 65535:
                return int(number)
        elif 0 < number.numerator <= 0xffffffff and 0 < number.denominator <= 0xffffffff:
            return IFDRational(number.numerator, number.denominator)
    except (TypeError, ValueError, OverflowError, ZeroDivisionError):
        pass
    return None


def _copy_capture(out, root, sub):
    # Camera2 DNGs put capture tags directly in IFD0. N7/Night and most
    # JPEGs use the Exif IFD. Never substitute photo.iso (grain defaults to 400).
    for tag in (271, 272, 306):
        value = _capture_value(tag, root(tag))
        if value is not None:
            out[tag] = value
    data = {}
    for tag, name in ((33434, 'ExposureTime'), (33437, 'FNumber'), (37386, 'FocalLength'),
                      (34855, 'ISOSpeedRatings'), (36867, 'DateTimeOriginal'), (42036, 'LensModel')):
        candidates = [sub.get(tag), sub.get(name)]
        if tag == 34855:
            candidates.append(sub.get('PhotographicSensitivity'))
        candidates.append(root(tag))
        if tag == 34855:
            candidates.extend((sub.get(34867), sub.get('ISOSpeed'), root(34867)))
        for candidate in candidates:
            if candidate is not None:
                value = _capture_value(tag, candidate)
                if value is not None:
                    data[tag] = value
                    break
    if data:
        out[34665] = data


def jpeg_metadata(photo):
    # Output pixels already have display orientation. Do not copy a RAW
    # thumbnail, maker notes, location, or the original orientation.
    try:
        out = Image.Exif()
        out[274] = 1
        out[305] = 'JCam 11.3 JTL 1.3.2'
        original = photo.path
        expanded = getattr(engine.raw_core.Reader, 'expanded', None)
        if expanded and expanded[0] == original:
            original = expanded[1]
        if original.suffix.lower() in ('.dng', '.tif', '.tiff'):
            with tifffile.TiffFile(original) as doc:
                tags = doc.pages[0].tags
                raw = tags.valueof(34665, {})
                _copy_capture(out, tags.valueof, raw if isinstance(raw, dict) else {})
        elif original.suffix.lower() in ('.jpg', '.jpeg'):
            with Image.open(original) as src:
                meta = src.getexif()
                _copy_capture(out, meta.get, meta.get_ifd(34665))
        result=out.tobytes()
        return result if len(result)<64000 else b''
    except Exception:
        return b''



def _export_fast(eng_inst, photo, grade, controls, directory, progress, cancelled, fmt="tiff"):
    if not _legacy and os.environ.get('JTL_APK'):
        eng_inst.on_fallback=lambda:mobile.send("fallback")
    args=(eng_inst,photo,grade,controls,directory,progress,cancelled,fmt)
    try:
        return _export_once(*args)
    except engine.ExportRetry:
        if cancelled(): raise InterruptedError("已取消")
        # The failed attempt has closed its files. Rebuild chroma and all
        # tiles before publishing, with compute disabled for this session.
        return _export_once(*args)

def _profile(color, jpeg=False):
    if color:
        return color.profile(color.jpeg if jpeg else color.transfer)
    return (engine.ASSETS / "srgb.icc").read_bytes()


def _export_once(eng_inst, photo, grade, controls, directory, progress, cancelled, fmt):
    if engine.signature(photo.path) != photo.stamp:
        raise ValueError("原文件已改变，请重新打开后再导出。")
    if cancelled():
        raise InterruptedError("已取消")
    raw = photo.path.suffix.lower().lstrip(".") in engine.RAW
    front = 45 if raw else 0
    finish = 92 if grade.grain else 95
    start = time.perf_counter()
    speed = engine.FullSpeed()
    pool=None
    if (not _legacy and os.environ.get("JTL_APK") and speed.opencl and grade.strength
            and eng_inst.compute is None and eng_inst.compute_error is None):
        pool=ThreadPoolExecutor(max_workers=1,thread_name_prefix='jtl-open')
        ready=pool.submit(eng_inst.accelerator,speed)
    try:
        reused = not _legacy and getattr(photo, "export_master", None) is not None
        if reused:
            # The source signature was checked above. Keep the associated
            # full-size clipping mask, and release the mapping after rendering.
            image, photo.export_master = photo.export_master, None
            already = True
            front = 0
        elif photo.camera is None:
            record = {}
            image, already = engine.pixels(
                photo.path, False, cancelled,
                lambda done, total: progress(round(front * done / total), 100),
                speed=speed, info=record,
            )
            photo.clipping = record.get("clipping")
        else:
            camera, matrix = photo.camera
            if camera.nbytes > 220 * 1024**2:
                with tempfile.TemporaryFile(dir=directory) as f:
                    image = np.memmap(f, dtype='f', mode='w+', shape=camera.shape)
                for y in range(0,len(camera),128):
                    image[y:y+128] = sensor.to_working(camera[y:y+128],matrix,None,cancelled)
            else:
                image = sensor.to_working(camera,matrix,None,cancelled)
            already = True
            front = 0
        start = engine.timing("full_decode", start, reused=reused)
    finally:
        if pool:
            pool.shutdown(wait=True)
            ready.result()
            engine.timing("backend_wait", start)
    height, width = image.shape[:2]
    speed.sessions.clear()
    color = RasterColor.read(photo.path)
    tile_size = 384 if _legacy else (512 if max(height, width) >= 512 else 384)

    def alloc_u16_backing(scratch_dir):
        byte_need = height * width * 6
        if byte_need <= 180 * 1024 ** 2:
            return np.empty((height, width, 3), dtype=np.uint16), None
        mm_file = Path(scratch_dir) / "work.u16"
        return np.memmap(mm_file, dtype=np.uint16, mode="w+", shape=(height, width, 3)), mm_file

    def close_backing(arr, backing_file):
        mm = getattr(arr, "_mmap", None)
        if mm is not None:
            mm.close()
        if backing_file is not None:
            Path(backing_file).unlink(missing_ok=True)

    def output_strips():
        gpu=getattr(speed,'compute',None)
        if not _legacy and getattr(gpu,'htp',None) and grade.grain:
            try:
                yield from texture.m9_grain.strips(dest,grade.grain_iso or photo.iso,grade.grain/100.,73129,gpu)
            except InterruptedError:
                raise
            except (RuntimeError,OSError,MemoryError,ValueError) as exc:
                eng_inst.disable_compute(speed,exc)
                raise engine.ExportRetry from exc
        else:
            yield from texture.grain_strips(dest,grade,photo.iso)

    if fmt == "jpeg":
        target = Path(directory) / "render.jpg"
        with tempfile.TemporaryDirectory(prefix=".jtl-", dir=directory) as scratch:
            dest, backing = alloc_u16_backing(scratch)
            try:
                eng_inst.tiles(
                    photo, grade, controls, image, already, dest,
                    lambda done, total: progress(front + round((finish - front) * done / total), 100),
                    cancelled, tile=tile_size, speed=speed,
                )
                del image
                u8 = np.empty((height, width, 3), dtype=np.uint8)
                top = 0
                for strip in output_strips():
                    if cancelled():
                        raise InterruptedError("已取消")
                    bottom = top + len(strip)
                    _u16_strip_to_u8(color.output(strip, jpeg=True) if color else strip, u8[top:bottom])
                    top = bottom
                    progress(finish + round((95 - finish) * top / height), 100)
            finally:
                close_backing(dest, backing)
                del dest
            if cancelled():
                raise InterruptedError("已取消")
            progress(96, 100)
            Image.frombuffer("RGB", (width, height), u8, "raw", "RGB", 0, 1).save(
                target, "JPEG", quality=100, subsampling=0, icc_profile=_profile(color, True), exif=jpeg_metadata(photo)
            )
            del u8
        if engine.signature(photo.path) != photo.stamp:
            target.unlink(missing_ok=True)
            raise ValueError("原文件已改变，未保存成片。")
        progress(100, 100)
        return ("jpeg", target)

    if fmt == "dng":
        target = Path(directory) / "render.pixels"
        row_bytes = (width * 30 + 7) // 8
        with tempfile.TemporaryDirectory(prefix=".jtl-", dir=directory) as scratch:
            dest, backing = alloc_u16_backing(scratch)
            try:
                eng_inst.tiles(
                    photo, grade, controls, image, already, dest,
                    lambda done, total: progress(front + round((finish - front) * done / total), 100),
                    cancelled, tile=tile_size, speed=speed,
                )
                del image
                pending = Path(scratch) / target.name
                with pending.open("wb") as stream:
                    if grade.grain:
                        top = 0
                        for strip in output_strips():
                            if cancelled():
                                raise InterruptedError("已取消")
                            buf = np.empty(len(strip) * row_bytes, dtype=np.uint8)
                            _pack_dng_strip(color.dng(strip) if color else strip, buf)
                            stream.write(memoryview(buf))
                            top += len(strip)
                            progress(finish + round((98 - finish) * top / height), 100)
                    else:
                        for top in range(0, height, 64):
                            if cancelled():
                                raise InterruptedError("已取消")
                            strip = dest[top:top + 64]
                            buf = np.empty(len(strip) * row_bytes, dtype=np.uint8)
                            _pack_dng_strip(color.dng(strip) if color else strip, buf)
                            stream.write(memoryview(buf))
                            progress(finish + round((98 - finish) * min(height, top + len(strip)) / height), 100)
            finally:
                close_backing(dest, backing)
                del dest
            if cancelled():
                raise InterruptedError("已取消")
            if engine.signature(photo.path) != photo.stamp:
                raise ValueError("原文件已改变，未保存成片。")
            os.replace(pending, target)
        progress(100, 100)
        return ("dng", target, width, height)

    # fmt == "tiff": write uncompressed 16-bit TIFF directly without encoding a companion JPEG.
    profile = _profile(color)
    with tempfile.TemporaryDirectory(prefix=".jtl-", dir=directory) as scratch:
        temp = Path(scratch) / "render.tif"
        start = time.perf_counter()
        dest = tifffile.memmap(
            temp, shape=(height, width, 3), dtype="uint16", photometric="rgb", software="JCam 11.3 JTL 1.3.2",
            metadata=None, extratags=[(34675, 7, len(profile), profile, False)],
        )
        engine.timing("tiff_map", start)
        try:
            eng_inst.tiles(
                photo, grade, controls, image, already, dest,
                lambda done, total: progress(front + round((finish - front) * done / total), 100),
                cancelled, tile=tile_size, speed=speed,
            )
            start = time.perf_counter()
            del image
            if grade.grain or (color and color.transfer != "SRGB"):
                top = 0
                for strip in output_strips():
                    if cancelled():
                        raise InterruptedError("已取消")
                    dest[top:top + len(strip)] = color.output(strip) if color else strip
                    top += len(strip)
                    progress(finish + round((98 - finish) * top / height), 100)
            start = engine.timing("tiff_finish", start)
            dest.flush()
            engine.timing("tiff_flush", start)
        finally:
            dest._mmap.close()
            del dest
        if cancelled():
            raise InterruptedError("已取消")
        if engine.signature(photo.path) != photo.stamp:
            raise ValueError("原文件已改变，未保存成片。")
        target = Path(directory) / "render.tif"
        os.replace(temp, target)
        progress(100, 100)
        return ("tiff", target)


def _worker_fast(in_path):
    in_path = Path(in_path).resolve()
    safe = os.environ.get("JTL_SAFE") == "1"
    def stage(phase, text, serial=0):
        if os.environ.get("JTL_LIB"):
            mobile.send("stage", id=serial, phase=phase, text=("旧版 JTL · " if _legacy else "") + text)
    if not safe and os.environ.get("JTL_LIB") and _FAST_LIB is None:
        mobile.send("fallback")
    stage("读取原片", "正在读取原片…")
    is_linear = in_path.suffix.lower() == ".dng" and engine.linear_dng.is_linear(in_path)
    if in_path.suffix.lower() == ".dng" and not is_linear:
        in_path = engine.raw_core.expand_dng(in_path, in_path.with_name("sensor.dng"))
    key = os.environ.get("JTL_PREVIEW_CACHE")
    raw = in_path.suffix.lower().lstrip(".") in engine.RAW
    cached = mobile.read_cached(in_path, key) if raw and not is_linear else None
    initial = os.environ.get("JTL_INITIAL_PROFILE", "vivid")
    if initial not in engine.PROFILES:
        initial = "vivid"
    models = {initial: Renderer(initial)}
    pool = ThreadPoolExecutor(max_workers=1)
    import meter
    exposure = meter.Meter()
    warmup = []

    def warm(orientation):
        warmup.append(pool.submit(models[initial].session, orientation, controls_only=True))

    start = time.perf_counter()
    quick = None
    if raw and cached is None and not is_linear and not safe:
        try:
            quick = mobile.first_look(in_path, warm)
        except (ValueError, OSError, RuntimeError, IndexError, AttributeError, TypeError, cv2.error) as exc:
            print("JTL first look:", repr(exc), file=sys.stderr, flush=True)
            # The optional CFA preview cannot reject an otherwise decodable original.
    if raw and cached is None and quick is None:
        stage("RAW 解码", "正在解码 RAW…")
    photo = cached or quick or engine.load(in_path)
    engine.timing("preview_decode", start, quick=quick is not None, cached=cached is not None,
                  method=photo.method)
    color = RasterColor.read(in_path)
    preview_profile = color.profile("SRGB") if color and color.wide else None

    def preview(name, pixels):
        return mobile.image(name, pixels, preview_profile)

    mobile.send(
        "source",
        file=preview("source", engine.display(photo.proxy[photo.crop])),
        colorNotice=color.plan["notice"] if color else "",
        wide=bool(color and color.wide),
        method=photo.method,
        iso=photo.iso,
        quick=quick is not None,
    )
    scans = {}       # mode -> (model_key, scan)
    renders = {}     # mode -> (model_key, edge, clean_codes, clean_small, grain_key, view_file, base_file, photo_id)
    base_files = {}  # (photo_id, edge) -> filename
    cancel_file = Path("cancel")
    cancel = cancel_file.exists
    exact = None

    def refine():
        result = engine.load(in_path)
        if raw and not is_linear:
            mobile.save_cached(result, key)
        mobile.send("refined")
        return result

    for line in sys.stdin:
        serial = 0
        try:
            cmd = json.loads(line)
            serial = int(cmd["id"])
            mode = engine.DEFAULT_PROFILE
            assert mode in engine.PROFILES
            action = cmd.get("op", "preview")
            if cancel():
                raise InterruptedError("已取消")
            require_exact = action in ("exact", "export") or meter.pending(cmd.get("grade", {}))
            if quick is not None and exact is None and require_exact:
                exact = pool.submit(refine)
            if quick is not None and exact is not None and (exact.done() or require_exact):
                if not exact.done():
                    stage("RAW 解码", "正在解码全尺寸 RAW…", serial)
                photo = exact.result()
                quick = None
                scans.clear()
                renders.clear()
                for base_file in base_files.values():
                    Path(base_file).unlink(missing_ok=True)
                base_files.clear()
            if warmup:
                warmup.pop().result()
            if mode not in models:
                models[mode] = Renderer(mode)
            model = models[mode]
            values = cmd.get("grade", {}).copy()
            if meter.pending(values):
                stage("自动曝光", "正在匹配原图亮度…", serial)
            start = time.perf_counter()
            exposure.resolve(model, photo, values, serial, mobile.send, cancel)
            start = engine.timing("meter", start)
            if "curves" in values:
                values["curves"] = tuple(tuple(map(int, q)) for q in values["curves"])
            grade = darkroom.Grade(**values)
            edge = int(cmd.get("edge", 512))
            m_key = _model_grade_key(grade)
            g_key = (grade.grain, grade.grain_iso)
            need_signals = action in ("motion", "scope")

            cached_scan = scans.get(mode)
            if cached_scan is None or cached_scan[0] != m_key or (need_signals and not cached_scan[1][4].get("_has_signals")):
                scan = model.analyze_preview(photo, grade, inspect=need_signals)
                scans[mode] = (m_key, scan)
                renders.pop(mode, None)
            else:
                scan = cached_scan[1]
            start = engine.timing("analysis", start)

            if cancel():
                raise InterruptedError()

            if action == "motion":
                mobile.send(
                    "motion",
                    id=serial,
                    file=mobile.mask_sheet(photo, scan, cmd.get("anchor", [0.5, 0.5]), cancel),
                    count=len(inspection.MASK_CYCLE),
                )
                continue

            if action == "scope":
                kind = cmd["layer"]
                index = int(cmd.get("variant", 0))
                anchor = cmd.get("anchor", [0.5, 0.5])
                arr = inspection.draw_layer(photo, scan, kind, index, anchor)
                detail = {}
                if kind == "routing":
                    table = scan[4]["routing_" + str(index)][0]
                    row = min(table.shape[0] - 1, int(anchor[1] * table.shape[0]))
                    col = min(table.shape[1] - 1, int(anchor[0] * table.shape[1]))
                    detail = {"text": f"语义 {row + 1} · 图像 {col + 1} · 权重 {table[row, col]:.4f}"}
                write = preview if kind in ("base", "auto", "clean", "loss") or arr is scan[3] else mobile.image
                mobile.send("layer", id=serial, file=write("layer-" + str(serial % 2), arr), **detail)
                continue

            if action == "export":
                stage("导出", "正在准备全尺寸显影…", serial)
                fmt = cmd.get("format", "pair")
                res = _export_fast(
                    model, photo, grade, scan[2], Path.cwd(),
                    lambda n, total: mobile.send("progress", id=serial, value=n * 100 // max(1, total)),
                    cancel, fmt=fmt,
                )
                if os.environ.get("JTL_LIB"):
                    gpu=getattr(model,'compute',None)
                    mobile.send("backend",id=serial,device=getattr(gpu,'name','CPU'),tiles=getattr(gpu,'tiles',0),
                                htp=bool(getattr(gpu,'htp',None)),error=(getattr(model,'compute_error',None) or '')[:120])
                if res[0] == "dng":
                    mobile.send("exported", id=serial, profile=mode, pixels=res[1].name, width=res[2], height=res[3])
                elif res[0] == "jpeg":
                    mobile.send("exported", id=serial, profile=mode, jpeg=res[1].name)
                elif fmt == "pair":
                    jpeg = Path.cwd() / "render.jpg"
                    start = time.perf_counter()
                    rgb = tifffile.memmap(res[1], mode="r")
                    try:
                        with Image.new("RGB", (rgb.shape[1], rgb.shape[0])) as image:
                            for top in range(0, len(rgb), 128):
                                if cancel():
                                    raise InterruptedError("已取消")
                                strip = rgb[top:top + 128]
                                codes = np.empty(strip.shape, dtype="uint8")
                                _u16_strip_to_u8(color.output(strip, jpeg=True, paired=True) if color else strip, codes)
                                image.paste(Image.fromarray(codes), (0, top))
                            start = engine.timing("jpeg_convert", start)
                            image.save(jpeg, "JPEG", quality=100, subsampling=0,
                                       icc_profile=_profile(color, True), exif=jpeg_metadata(photo))
                            engine.timing("jpeg_encode", start)
                    finally:
                        rgb._mmap.close()
                    if cancel():
                        raise InterruptedError("已取消")
                    mobile.send("exported", id=serial, profile=mode, tiff=res[1].name, jpeg=jpeg.name)
                else:
                    mobile.send("exported", id=serial, profile=mode, tiff=res[1].name)
                continue

            photo_id = id(photo)
            cached_render = renders.get(mode)
            if cached_render is not None and cached_render[0] == m_key and cached_render[1] == edge and cached_render[7] == photo_id:
                _, _, clean_codes, clean_small, old_g_key, view_file, base_file, _ = cached_render
                if old_g_key != g_key:
                    base_size = scan[3].shape[1::-1]
                    native_edge = photo.full_scale * max(base_size)
                    height, width = clean_codes.shape[:2]
                    method = cv2.INTER_AREA if max(height, width) >= max(base_size) else cv2.INTER_LINEAR
                    view = texture.preview_codes(clean_codes, grade, photo.iso, native_edge / max(height, width))
                    small = cv2.resize(view, base_size, interpolation=method)
                    scan = (grade, small, scan[2], scan[3], dict(scan[4], clean=clean_small))
                    scans[mode] = (m_key, scan)
                    view_file = preview("view-" + mode, view)
                    renders[mode] = (m_key, edge, clean_codes, clean_small, g_key, view_file, base_file, photo_id)
            else:
                if cancel():
                    raise InterruptedError()
                mobile.send("analysis", id=serial, file=preview("proxy-" + mode, scan[1]),
                            source=preview("pre-" + mode, scan[3]))
                _, _, controls, source_img, fields = scan
                inp = engine.preview_input(photo, edge, cancel)
                height, width = inp.shape[:2]
                base_size = source_img.shape[1::-1]
                native_edge = photo.full_scale * max(base_size)
                if native_edge >= max(base_size) and edge <= max(base_size):
                    codes = engine.fit_edge(fields["proxy_codes"], edge)
                else:
                    codes = np.empty((height, width, 3), "uint16")
                    model.tiles(photo, grade, controls, inp, True, codes, lambda *_: None, cancel)
                if cancel():
                    raise InterruptedError()
                method = cv2.INTER_AREA if max(height, width) >= max(base_size) else cv2.INTER_LINEAR
                clean_small = np.rint(cv2.resize(codes, base_size, interpolation=method) / 257.0).astype("uint8")
                view = texture.preview_codes(codes, grade, photo.iso, native_edge / max(height, width))
                small = cv2.resize(view, base_size, interpolation=method)
                scan = (grade, small, controls, source_img, dict(fields, clean=clean_small))
                scans[mode] = (m_key, scan)
                view_file = preview("view-" + mode, view)
                base_key = (photo_id, edge)
                base_file = base_files.get(base_key)
                if base_file is None:
                    tag = "exact" if quick is None else "quick"
                    base_file = preview(f"input-{tag}-{edge}", engine.display(inp))
                    base_files[base_key] = base_file
                renders[mode] = (m_key, edge, codes, clean_small, g_key, view_file, base_file, photo_id)

            engine.timing("preview_render", start)
            mobile.send(
                "view",
                id=serial,
                file=renders[mode][5],
                source=renders[mode][6],
                legacy=_legacy, ev=grade.ev, tables=mobile.curve_tables(grade),
                quick=quick is not None,
            )
            if quick is not None and exact is None:
                exact = pool.submit(refine)
        except InterruptedError:
            mobile.send("cancelled", id=serial)
        except Exception as exc:
            mobile.send("error", id=serial, text=str(exc))

    pool.shutdown(wait=True)
    model = None
    models.clear()
    if raw and not is_linear and not safe:
        ct.CDLL(os.path.join(os.environ["JTL_LIB"], "libjtlbayer.so")).jtl_release_bayer()


