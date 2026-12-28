"""Pillow on Android ships without its LittleCMS extension."""
import ctypes as ct
import json
import os
import shutil
import struct
from pathlib import Path
from functools import lru_cache

import numpy as np
from PIL import Image


@lru_cache(maxsize=1)
def library():
    cms = ct.CDLL(str(Path(os.environ["JTL_LIB"]) / "libjtlcms.so"))
    cms.cmsOpenProfileFromMem.argtypes = [ct.c_void_p, ct.c_uint32]
    cms.cmsOpenProfileFromMem.restype = ct.c_void_p
    cms.cmsCreate_sRGBProfile.argtypes = []
    cms.cmsCreate_sRGBProfile.restype = ct.c_void_p
    cms.cmsCreateTransform.argtypes = [
        ct.c_void_p, ct.c_uint32, ct.c_void_p, ct.c_uint32, ct.c_uint32, ct.c_uint32
    ]
    cms.cmsCreateTransform.restype = ct.c_void_p
    cms.cmsDoTransform.argtypes = [ct.c_void_p, ct.c_void_p, ct.c_void_p, ct.c_uint32]
    cms.cmsDoTransform.restype = None
    cms.cmsDeleteTransform.argtypes = [ct.c_void_p]
    cms.cmsDeleteTransform.restype = None
    cms.cmsCloseProfile.argtypes = [ct.c_void_p]
    cms.cmsCloseProfile.restype = ct.c_int
    return cms


def pixel_type(color_space, channels):
    # LittleCMS COLORSPACE_SH, CHANNELS_SH, BYTES_SH (8-bit samples).
    return (color_space << 16) | (channels << 3) | 1


def to_srgb(image, profile):
    modes = {"RGB": pixel_type(4, 3), "L": pixel_type(3, 1),
             "CMYK": pixel_type(6, 4)}
    if image.mode not in modes:
        image = image.convert("RGB")
    cms = library()
    data = ct.create_string_buffer(profile)
    source = cms.cmsOpenProfileFromMem(data, len(profile))
    target = cms.cmsCreate_sRGBProfile()
    transform = None
    try:
        if not source or not target:
            raise ValueError("无法识别这张照片的色彩配置。")
        transform = cms.cmsCreateTransform(source, modes[image.mode], target,
                                           modes["RGB"], 0, 0)
        if not transform:
            raise ValueError("无法转换这张照片的色彩配置。")
        pixels = np.ascontiguousarray(image, dtype=np.uint8)
        width, height = image.size
        rgb = np.empty((height, width, 3), dtype=np.uint8)
        cms.cmsDoTransform(transform, pixels.ctypes.data, rgb.ctypes.data, width * height)
        return Image.fromarray(rgb)
    finally:
        if transform:
            cms.cmsDeleteTransform(transform)
        if source:
            cms.cmsCloseProfile(source)
        if target:
            cms.cmsCloseProfile(target)


# JCam import plans are written by JtlRaster in the private job before worker
# startup. Never pass unchecked embedded profile bytes to the renderer or writer.
_D50 = np.array([[.436075, .385065, .143080],
                 [.222505, .716879, .060617],
                 [.013932, .097105, .714173]])
_CURVES = {
    # ICC parametric type 3, encoded -> linear
    "SRGB": (2.4, 1/1.055, .055/1.055, 1/12.92, .04045),
    "BT709": (1/.45, 1/1.099, .099/1.099, 1/4.5, .081),
    "BT2020": (1/.45, 1/1.0993, .0993/1.0993, 1/4.5, .08145),
    "GAMMA22": (563/256, 1, 0, 0, 0),
    "LINEAR": (1, 1, 0, 0, 0),
}


def linearize(x, transfer):
    if transfer == "LINEAR":
        return x
    if transfer in ("HLG", "PQ"):
        # Display-referred SDR rendition. Preserve RGB ratios through the
        # shoulder. Reference HLG display 1000 nit, PQ absolute ST 2084.
        if transfer == "PQ":
            p = x ** (32/2523)
            nits = 10000 * (np.maximum(p-3424/4096, 0) / (2413/128-2392/128*p)) ** (16384/2610)
        else:
            scene = np.where(x <= .5, x*x/3, (np.exp((x-.55991073)/.17883277)+.28466892)/12)
            y = scene @ np.array([.2627, .6780, .0593], 'f')
            nits = 1000 * scene * y[..., None] ** .2
        return nits / (203 + nits.max(axis=-1, keepdims=True))
    g, a, b, c, d = _CURVES[transfer]
    return np.where(x < d, c*x, (a*x+b)**g)


@lru_cache(maxsize=8)
def _output_table(transfer, target):
    x = linearize(np.arange(65536, dtype="f") / 65535, transfer)
    g, a, b, c, d = _CURVES[target]
    y = (x**(1/g)-b)/a
    if c:
        y = np.where(x < c*d, x/c, y)
    return np.rint(np.clip(y, 0, 1)*65535).astype("uint16")


def _profile(space, transfer, matrix):
    """Small ICC v4 display profile. XYZ columns are D50 PCS, white is D65 adapted to D50."""
    def fixed(values):
        return b"".join(struct.pack(">i", round(v*65536)) for v in values)

    def xyz(values):
        return b"XYZ " + bytes(4) + fixed(values)

    def label(text):
        data = text.encode("utf-16-be")
        return b"mluc" + bytes(4) + struct.pack(">II4sII", 1, 12, b"enUS", len(data), 28) + data

    colors = _D50 @ matrix
    tags = {b"desc": label("JCam " + space + " " + transfer), b"cprt": label("JCam"),
            b"wtpt": xyz([.9642, 1., .8249]),
            b"chad": b"sf32"+bytes(4)+fixed([1.04781,.02289,-.05013, .02954,.99048,-.01705,
                                               -.00923,.01504,.75213])}
    for name, column in zip((b"r", b"g", b"b"), colors.T):
        tags[name+b"XYZ"] = xyz(column)
        tags[name+b"TRC"] = b"para" + bytes(4) + struct.pack(">HH", 3, 0) + fixed(_CURVES[transfer])
    data = bytearray(132+12*len(tags))
    data[8:24] = b"\x04\x30\0\0mntrRGB XYZ "
    struct.pack_into(">6H4s", data, 24, 2026, 1, 1, 0, 0, 0, b"acsp")
    data[68:80] = fixed([.9642, 1., .8249])
    struct.pack_into(">I", data, 128, len(tags))
    for i, (key, payload) in enumerate(tags.items()):
        struct.pack_into(">4sII", data, 132+12*i, key, len(data), len(payload))
        data.extend(payload)
        data.extend(bytes(-len(data) % 4))
    struct.pack_into(">I", data, 0, len(data))
    return bytes(data)


class RasterColor:
    def __init__(self, plan):
        if plan["version"] != 1:
            raise ValueError("请更新显影组件后再打开原片")
        self.plan = plan
        self.space = plan["space"]
        self.matrix = np.array(plan["matrix"], dtype="d").reshape(3, 3)
        self.transfer = plan["transfer"]
        self.jpeg = "SRGB" if self.transfer == "LINEAR" else self.transfer
        self.wide = self.space != "SRGB"

    @classmethod
    def read(cls, path):
        if path.suffix.lower() == ".dng":
            return None
        file = path.with_name("jtl-color.json")
        if not file.is_file():
            if path.suffix == ".rgba" or (path.stem == "input" and os.environ.get("JTL_LIB")):
                raise ValueError("缺少原片色彩信息，请重新打开")
            return None
        return cls(json.loads(file.read_text(encoding="utf-8")))

    def profile(self, transfer):
        return _profile(self.space, transfer, self.matrix)

    def output(self, strip, jpeg=False, paired=False):
        # The engine's internal 16-bit display codes always use the sRGB curve.
        src = self.transfer if paired else "SRGB"
        dst = self.jpeg if jpeg else self.transfer
        return strip if src == dst else _output_table(src, dst)[strip]

    def dng(self, strip):
        if not self.wide:
            return strip
        rgb = linearize(strip.astype("f") / 65535, "SRGB")
        rgb = np.clip(rgb @ self.matrix.T.astype("f"), 0, 1)
        # Preserve the exact input contract of both existing 10-bit packers.
        encoded = np.where(rgb <= .0031308, 12.92*rgb, 1.055*rgb**(1/2.4)-.055)
        return np.rint(encoded*65535).astype("uint16")

    def android(self, path, cancelled):
        p = self.plan
        width, height, stride = p["width"], p["height"], p["stride"]
        half = p["layout"] in ("half", "scrgb")
        packed = p["layout"] == "rgb10"
        pixel = 8 if half else 4
        if (p["layout"] not in ("half", "scrgb", "rgba8", "rgb10") or min(width, height) < 1
                or width*height > 64*1024**2 or stride < pixel*width
                or path.stat().st_size != stride*height):
            raise ValueError("解码结果不完整，请重新打开原片")
        # Build once per private job, including when the CPU child takes over.
        # A cancelled/partial file must never be treated as a finished cache.
        shape = (height, width, 3)
        dtype = "<u2" if half or packed else "u1"
        size = width*height*3*np.dtype(dtype).itemsize
        cache = path.with_suffix(".rgb")
        if not cache.exists() or cache.stat().st_size != size:
            if shutil.disk_usage(path.parent).free < size + 16*1024**2:
                raise OSError("原片解码存储空间不足")
            temp = cache.with_suffix(".part")
            mapped = np.memmap(path, mode="r", dtype="u1")
            try:
                rgba = np.ndarray((height,width,4), dtype="<f2" if half else "u1",
                                  buffer=mapped, strides=(stride,pixel,pixel//4))
                inverse = np.linalg.inv(self.matrix).T.astype("f") if p["layout"] == "scrgb" else None
                rows = max(1, min(64, 262144 // width))
                with temp.open("wb") as out:
                    for top in range(0, height, rows):
                        if cancelled():
                            raise InterruptedError("已取消")
                        part = rgba[top:top+rows]
                        if packed:
                            words = part.view("<u4")
                            values = ((words >> np.array([0,10,20], "u4")) & 1023).astype("f")
                            rgb = np.rint(np.minimum(values+(3-(words>>30))*341, 1023)*(65535/1023)).astype(dtype)
                        elif half:
                            values = part.astype("f")
                            rgb = values[..., :3] + (1-values[..., 3:])
                            if inverse is not None:
                                rgb = rgb @ inverse
                            rgb = np.rint(np.clip(rgb, 0, 1)*65535).astype(dtype)
                        else:
                            rgb = part[..., :3] + (255-part[..., 3:])
                        out.write(memoryview(np.ascontiguousarray(rgb)).cast("B"))
                temp.replace(cache)
            finally:
                mapped._mmap.close()
                temp.unlink(missing_ok=True)
        return np.memmap(cache, dtype=dtype, mode="r", shape=shape), self.plan["decoded"]
