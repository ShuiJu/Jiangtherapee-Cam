"""Check the shipping Java region reader against independent NumPy/TurboJPEG pixels."""
import io
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest

import imagecodecs
import numpy as np
import tifffile
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / name) for name in ("tools", "mobile-jsr-sf", "mobile-jsr-sf/classic", "mobile-jtl/jtl")]
from validate_dev import find_jdk
import n7_dng as dng


def jpeg(rgb, predictor=1):
    return imagecodecs.jpeg_encode(rgb, lossless=True, bitspersample=16, predictor=predictor)


def tiff(tags, payload):
    header = b"II*\0\x08\0\0\0" + dng.ifd(tags, 8)
    assert len(header) < 16384
    return header.ljust(16384, b"\0") + payload


class RegionTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        directory = tempfile.TemporaryDirectory()
        cls.addClassCleanup(directory.cleanup)
        cls.tmp = Path(directory.name)
        cls.file = cls.tmp/"original.dng"
        cls.ref = cls.tmp/"reference.bin"
        cls.jdk = find_jdk(None)
        package = Path("com/prismraw/camera")
        subprocess.run([cls.jdk/"javac", "--release", "8", "-Xlint:-options", "-encoding", "UTF-8", "-d", cls.tmp,
                        *(ROOT/"app/src"/package/(name+".java") for name in ("RegionModel", "RegionJpeg", "RegionTiff", "RegionRaster")),
                        ROOT/"tests"/package/"RegionInspectionTest.java"], check=True)

    def run_reader(self, *args):
        subprocess.run([self.jdk/"java", "-ea", "-Xmx48m", "-cp", self.tmp,
                        "com.prismraw.camera.RegionInspectionTest", self.file, *args], check=True)

    def inspect(self, expected=None, orientation=1, domain="CAMERA", left=0, top=0, crop=False):
        args = []
        if expected is not None:
            self.ref.write_bytes(expected.astype("<u2").tobytes())
            h, w = expected.shape[:2]
            args.extend([self.ref, str(orientation), domain, str(left), str(top), str(left+w), str(top+h)])
            if crop:
                args.append("crop")
        self.run_reader(*args)

    def test_display_headers_and_unsafe_passes(self):
        image = Image.new("RGB", (301, 97))
        for fmt,orientation in (("JPEG",5), ("PNG",8)):
            exif = Image.Exif()
            exif[274] = orientation
            image.save(self.file, fmt, exif=exif)
            self.run_reader("display", str(orientation))
        png = bytearray(self.file.read_bytes())
        png[28] = 1  # Adam7 interlace flag in IHDR, rejected before decoding.
        self.file.write_bytes(png)
        self.run_reader("display")
        image.save(self.file, "JPEG", progressive=True)
        self.run_reader("display")
        image.save(self.file, "JPEG")
        self.run_reader("display", "1")

    def test_n7_strips_and_previewless(self):
        for preview in (True, False):
            w, h = (522, 150) if preview else (18496, 13888)
            first = 1 if preview else 106
            y0 = first*64
            # The large fixture has a real N7 directory and two valid strips.
            # Any attempt to decode an unrelated strip must fail.
            data = np.random.default_rng(113).integers(0, 65536, (min(128,h-y0), w, 3), dtype="u2")
            with self.file.open("wb") as out:
                out.seek(16384)
                offsets, sizes = [], []
                for j in range((h+63)//64):
                    offsets.append(out.tell())
                    i = j-first
                    strip = jpeg(data[i*64:i*64+64]) if i in (0,1) else b"invalid"
                    sizes.append(out.write(strip))
                start = out.tell()
                thumb = io.BytesIO()
                if preview:
                    Image.new("RGB", (261,75)).save(thumb, "JPEG")
                out.write(thumb.getvalue())
                out.seek(0)
                dng.write_header(out, w, h, 261 if preview else 0, 75 if preview else 0, 16384,
                                 8192, 65535, 6, {50728:dng.field(5,1,2,1,1,2,3)}, {}, 0,
                                 2, start, len(thumb.getvalue()), 64, offsets, sizes, b"", 0, "JCam 11.3 Nano")
            self.inspect(data[49:86,w-264:w-1], 6, left=w-264, top=y0+49)

    def test_lossless_tiled_all_predictors(self):
        # Deliberately cross both tile axes and the padded right/bottom edges.
        w, h = 275, 99
        data = np.random.default_rng(18).integers(0,65536,(128,384,3),dtype="u2")
        for pred in range(1,8):
            parts = [jpeg(np.ascontiguousarray(data[y:y+64,x:x+128]),pred)
                     for y in (0,64) for x in (0,128,256)]
            offsets = [16384+sum(map(len,parts[:i])) for i in range(6)]
            tags = dng.image_fields(w,h,16,34892,7,64,offsets,list(map(len,parts)))
            tags[324],tags[325] = tags.pop(273),tags.pop(279)
            del tags[278]
            tags.update({322:dng.field(4,128),323:dng.field(4,64),274:dng.field(3,7),
                         50706:dng.field(1,1,4,0,0)})
            self.file.write_bytes(tiff(tags,b"".join(parts)))
            self.inspect(data[52:h,117:w],7,left=117,top=52)

    def test_packed_rows_and_crop(self):
        w,h = 269,93
        for bits in (10,12,14):
            data = np.random.default_rng(bits).integers(0,1<<bits,(h,w,3),dtype="u2")
            packed = np.packbits(((data.reshape(h,-1,1)>>np.arange(bits-1,-1,-1))&1).reshape(h,-1),axis=1)
            tags = dng.image_fields(w,h,bits,34892,1,h,[16384],[packed.nbytes])
            tags.update({274:dng.field(3,8),50706:dng.field(1,1,4,0,0),50708:dng.field(2,"JCam JTL Linear sRGB"),
                         50829:dng.field(4,2,3,90,265),50719:dng.field(4,2,1),50720:dng.field(4,255,82)})
            self.file.write_bytes(tiff(tags,packed.tobytes()))
            self.inspect(data[3:85,5:260],8,"LINEAR",5,3,True)

    def test_uncompressed_camera_bayer(self):
        data = np.random.default_rng(83).integers(0, 65536, (301, 320), dtype="u2")
        tags = [(50706, "B", 4, (1, 4, 0, 0), False), (33421, "H", 2, (2, 2), False),
                (33422, "B", 4, (2, 1, 1, 0), False), (50713, "H", 2, (2, 2), False),
                (50714, "H", 4, (64, 63, 65, 62), False), (50717, "I", 1, 1023, False)]
        tifffile.imwrite(self.file, data, photometric=32803, rowsperstrip=1, extratags=tags, metadata=None)
        self.inspect(data[193:, 131:], domain="BAYER", left=131, top=193)

    def test_rgb_tiff_endian_and_tile_padding(self):
        data = np.random.default_rng(42).integers(0,65536,(97,317,3),dtype="u2")
        for order, tile in [("<",None),(">",(64,128))]:
            tifffile.imwrite(self.file,data,byteorder=order,tile=tile,photometric="rgb",metadata=None)
            self.inspect(data[43:,31:],1,"FILE",31,43)

    def test_refuse_unsupported_or_oversized(self):
        tifffile.imwrite(self.file,np.zeros((40,70),dtype="u2"),photometric=32803,metadata=None)
        self.inspect()
        tags = dng.image_fields(32768,128,16,34892,7,128,[16384],[4])
        self.file.write_bytes(tiff(tags,b"fake"))
        self.inspect()
        tags[279]=dng.field(4,0xffffffff)
        self.file.write_bytes(tiff(tags,b"fake"))
        self.inspect()
        for extra in ({50975:dng.field(4,2)}, {50712:dng.field(3,0,7)}, {50974:dng.field(4,2,2)}):
            tags = dng.image_fields(300,1,16,34892,1,1,[16384],[1800])
            self.file.write_bytes(tiff({**tags, **extra},bytes(1800)))
            self.inspect()


if __name__ == "__main__":
    unittest.main()
