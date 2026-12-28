"""Host JTL file -> Java color plan -> real manual worker -> tagged result."""
import contextlib
import io
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import types
import unittest
from unittest.mock import patch
import zlib

import cv2
import numpy as np
from PIL import Image, ImageCms
from PIL.TiffImagePlugin import IFDRational
import tifffile

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "mobile-jtl/jtl")]
from validate_dev import find_jdk

# The Android ONNX shared object and models are unnecessary at zero look strength.
sys.modules["ort_mobile"] = types.ModuleType("ort_mobile")
import gallery_fast
import engine
import icc_mobile

P3 = np.array([[1.22494,-.22494,0],[-.042057,1.042057,0],[-.019638,-.078636,1.098274]])
ADOBE = np.array([[1.39836,-.39836,0],[0,1,0],[0,-.04293,1.04293]])
PATCHES = np.array([[65535,0,0],[0,65535,0],[22222,33333,44444],[54321,12345,6001]], "u2")
REFERENCE = np.tile(np.repeat(PATCHES, 16, axis=0)[None], (72,1,1))


def png(path, pixels, name, body):
    success, data = cv2.imencode(".png", pixels[..., ::-1])
    assert success
    chunk = struct.pack(">I", len(body))+name+body+struct.pack(">I", zlib.crc32(name+body))
    path.write_bytes(data[:33].tobytes()+chunk+data[33:].tobytes())


class Manual(engine.Engine):
    def __init__(self, profile):
        self.profile = profile
        self._analysis_cache = None
        self.interactive = engine.FullSpeed()


class CaptureTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.path = Path(directory.name) / "input.dng"

    def exported(self, path=None):
        photo = types.SimpleNamespace(path=path or self.path, iso=400)
        encoded = io.BytesIO()
        Image.new("RGB", (8, 8)).save(encoded, "JPEG", exif=gallery_fast.jpeg_metadata(photo))
        with Image.open(encoded) as jpeg:
            exif = jpeg.getexif()
            self.assertEqual(exif[274], 1)
            self.assertIn("JTL", exif[305])
            self.assertNotIn(34853, exif)
            return exif.get_ifd(34665)

    def test_camera2_root_and_expanded_bayer(self):
        tifffile.imwrite(self.path, np.zeros((8, 8), "u2"), metadata=None, extratags=[
            (274, "H", 1, 6, False), (33434, "2I", 1, (16717889, 1000000000), False),
            (34855, "H", 1, 100, False), (33437, "2I", 1, (170, 100), False),
            (37386, "2I", 1, (992, 100), False), (36867, "s", 0, "2026:12:28 20:47:59", False)])
        expanded = self.path.with_name("expanded.dng")
        with patch.object(engine.raw_core.Reader, "expanded", (expanded, self.path), create=True):
            tags = self.exported(expanded)
        self.assertEqual(tags[34855], 100)
        self.assertEqual(tags[33434], IFDRational(16717889, 1000000000))
        self.assertAlmostEqual(tags[33437], 1.7)
        self.assertAlmostEqual(tags[37386], 9.92)
        self.assertEqual(tags[36867], "2026:12:28 20:47:59")
        self.assertNotIn(42036, tags)

    def test_nano_exif_ifd_priority_and_jpeg_fallback(self):
        exif = Image.Exif()
        exif[34855] = 640
        exif[34665] = {33434: IFDRational(28558101, 1000000000), 34855: 1250, 42036: "Tele"}
        Image.new("RGB", (8, 8)).save(self.path, "TIFF", exif=exif.tobytes())
        self.assertEqual(self.exported(), exif[34665])
        path = self.path.with_suffix(".jpg")
        exif[34665] = {33434: IFDRational(1, 250), 34855: 0}
        Image.new("RGB", (8, 8)).save(path, "JPEG", exif=exif.tobytes())
        self.assertEqual(self.exported(path), {33434: IFDRational(1, 250), 34855: 640})

    def test_integer_seconds_and_unknown_values(self):
        tifffile.imwrite(self.path, np.zeros((8, 8), "u2"), metadata=None, extratags=[
            (33434, "I", 1, 2, False), (34855, "H", 1, 0, False), (33437, "2I", 1, (1, 0), False)])
        self.assertEqual(self.exported(), {33434: IFDRational(2, 1)})
        for suffix, fmt in ((".dng", "TIFF"), (".jpg", "JPEG")):
            path = self.path.with_suffix(suffix)
            Image.new("RGB", (8, 8)).save(path, fmt)
            self.assertEqual(self.exported(path), {})
        self.assertEqual(gallery_fast._capture_value(34855, (838,)), 838)
        for value in (0, -1, 65535, 65536, 1.5, (100, 200)):
            self.assertIsNone(gallery_fast._capture_value(34855, value))


class ColorTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.classes = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.classes.cleanup)
        cls.jdk = find_jdk(None)
        src = ROOT / "app/src/com/prismraw/camera"
        subprocess.run([cls.jdk/"javac", "--release", "8", "-Xlint:-options", "-encoding", "UTF-8",
                        "-d", cls.classes.name, *(src/(n+".java") for n in ("JtlColor", "JtlMetadata", "JtlIcc", "ColorMath")),
                        ROOT/"tests/com/prismraw/camera/JtlColorTest.java"], check=True)

    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.enterContext(contextlib.chdir(temp.name))
        self.path = Path("input.png")

    def plan(self, path=None):
        data = subprocess.check_output([self.jdk/"java", "-Dfile.encoding=UTF-8", "-cp", self.classes.name,
                                        "com.prismraw.camera.JtlColorTest", path or self.path])
        return json.loads(data)

    def worker(self, *formats, ev=0):
        plan = self.plan()
        Path("jtl-color.json").write_text(json.dumps(plan))
        commands = [dict(id=1, op="preview", edge=512), dict(id=2, op="scope", layer="clean")]
        commands.extend(dict(id=i, op="export", format=f) for i,f in enumerate(formats, 3))
        grade = dict(ev=ev, strength=0, grain=0, chroma=0)
        stdin = io.StringIO("".join(json.dumps(dict(cmd, grade=grade))+"\n" for cmd in commands))
        with patch.object(gallery_fast, "Renderer", Manual), patch.object(sys, "stdin", stdin), \
                contextlib.redirect_stdout(io.StringIO()) as out:
            gallery_fast._worker_fast(self.path)
        events = [json.loads(line) for line in out.getvalue().splitlines()]
        self.assertFalse([e for e in events if e["event"]=="error"], events[-1])
        self.assertEqual(len(formats), sum(e["event"]=="exported" for e in events))
        self.assertEqual(events[0]["colorNotice"], plan["notice"])
        return {e["event"]:e for e in events}

    def verify_icc(self, raw, matrix, gamma=False):
        profile = ImageCms.ImageCmsProfile(io.BytesIO(raw))
        self.assertEqual(profile.profile.xcolor_space.strip(), "RGB")
        image = Image.fromarray(np.uint8(np.rint(REFERENCE/257)))
        display = ImageCms.profileToProfile(image, profile, ImageCms.createProfile("sRGB"))
        x = np.asarray(image)/255.
        lin = x**(563/256) if gamma else np.where(x<=.04045, x/12.92, ((x+.055)/1.055)**2.4)
        rgb = np.clip(lin @ matrix.T, 0, 1)
        expected = np.where(rgb<=.0031308, rgb*12.92, 1.055*rgb**(1/2.4)-.055)
        np.testing.assert_allclose(np.asarray(display), expected*255, atol=2)

    def test_wide_16bit_pair_and_previews(self):
        for name, trc, matrix in (("P3","SRGB",P3), ("ADOBE","GAMMA22",ADOBE)):
            with self.subTest(name=name):
                icc = icc_mobile._profile(name,trc,matrix)
                png(self.path,REFERENCE,b"iCCP",b"RGB\0\0"+zlib.compress(icc))
                self.assertEqual(self.plan()["transfer"],trc)
                events = self.worker("pair")
                self.assertTrue(events["source"]["wide"])
                with tifffile.TiffFile("render.tif") as doc:
                    page = doc.pages[0]
                    self.assertEqual(page.bitspersample,16)
                    self.verify_icc(page.tags[34675].value, matrix, name=="ADOBE")
                    np.testing.assert_allclose(page.asarray(), REFERENCE, atol=1)
                for event, key in (("source","file"),("analysis","file"),("analysis","source"),
                                   ("view","file"),("view","source"),("layer","file")):
                    with Image.open(events[event][key]) as frame:
                        self.verify_icc(frame.info["icc_profile"], matrix)
                self.assertEqual(self.plan(Path("render.jpg"))["space"], name)
                with Image.open("render.jpg") as jpg:
                    self.verify_icc(jpg.info["icc_profile"], matrix, name=="ADOBE")
                    np.testing.assert_allclose(np.asarray(jpg)[0,8::16],PATCHES/257.,atol=2)

    def test_tagged_jpeg_edit(self):
        self.path = Path("input.jpg")
        exif = Image.Exif()
        exif[34665] = {33434: IFDRational(1, 200), 34855: 320}
        Image.fromarray(np.uint8(np.rint(REFERENCE/257))).save(
            self.path, quality=100, subsampling=0, icc_profile=icc_mobile._profile("P3","SRGB",P3),
            exif=exif.tobytes())
        for fmt in ("jpeg", "pair"):
            self.worker(fmt,ev=-100)
            with Image.open("render.jpg") as jpg:
                self.assertEqual(jpg.getexif().get_ifd(34665), exif[34665])
                self.verify_icc(jpg.info["icc_profile"], P3)
                np.testing.assert_allclose(np.asarray(jpg)[0,8], [188,0,0], atol=2)

    def test_srgb_identity_and_untagged_notice(self):
        png(self.path,REFERENCE,b"sRGB",b"\0")
        self.assertFalse(self.worker("tiff")["source"]["wide"])
        np.testing.assert_array_equal(tifffile.imread("render.tif"), REFERENCE)
        with tifffile.TiffFile("render.tif") as doc:
            self.verify_icc(doc.pages[0].tags[34675].value, np.eye(3))
        Image.fromarray(np.uint8(REFERENCE//257)).save(self.path)
        self.assertIn("sRGB",self.worker("jpeg")["source"]["colorNotice"])

    def test_explicit_dng_conversion(self):
        png(self.path,REFERENCE,b"cICP",bytes([12,13,0,1]))
        self.worker("dng")
        packed = np.fromfile("render.pixels","u1")
        samples = np.unpackbits(packed).reshape(*REFERENCE.shape,10) @ (1<<np.arange(9,-1,-1))
        x = REFERENCE/65535.
        linear = np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
        np.testing.assert_allclose(samples,np.clip(linear @ P3.T,0,1)*1023,atol=1)
        self.assertGreater(np.max(np.abs(samples-linear*1023)), 10)

    def test_linear_and_hdr(self):
        png(self.path,REFERENCE,b"cICP",bytes([9,8,0,1]))
        self.worker("pair")
        np.testing.assert_allclose(tifffile.imread("render.tif"),REFERENCE,atol=1)
        self.assertEqual(self.plan(Path("render.jpg"))["transfer"],"SRGB")
        self.assertEqual(self.plan(Path("render.jpg"))["space"],"BT2020")
        for transfer in (16,18):
            png(self.path,REFERENCE,b"cICP",bytes([9,transfer,0,1]))
            self.assertIn("SDR",self.worker("tiff")["source"]["colorNotice"])
            rendered = tifffile.imread("render.tif")
            self.assertTrue(59000<int(rendered[0,0,0])<65535)
            self.assertEqual(rendered[0,0,1],0)

    def test_linear_dng_mask_orientation_and_mapped_storage(self):
        import linear_dng
        evidence = np.arange(6, dtype='u1').reshape(2,3)
        expected = np.zeros((5,7), dtype='u1')
        expected[1:3,2:5] = evidence
        for flip in range(1,9):
            result = linear_dng.clipping_mask((5,7), flip, (1,2,3,5), evidence)
            self.assertTrue(result.flags.c_contiguous)
            np.testing.assert_array_equal(result, linear_dng.oriented(expected, flip))
        large = linear_dng.clipping_mask((6146,8192), 6, (1,2,3,5), evidence)
        self.assertIsInstance(large, np.memmap)
        self.assertEqual(large.shape, (8192,6146))
        self.assertEqual((large[0,0], large[4,-3]), (0,5))
        large._mmap.close()

    def test_export_reuse_is_one_shot_and_checks_source(self):
        self.path = Path("source.dng")
        self.path.write_bytes(b"fixture")
        pixels = np.full((8, 12, 3), .12, "f")
        clipping = np.zeros((8, 12), "u1")
        photo = engine.Photo(self.path, engine.signature(self.path), pixels, (slice(8), slice(12)),
                             method="Linear RGB", export_master=pixels, clipping=clipping)
        grade = gallery_fast.darkroom.Grade(strength=0, grain=0, chroma=0)
        args = (Manual("vivid"), photo, grade, None, Path.cwd(), lambda *_: None, lambda: False, "tiff")
        with patch.object(engine, "pixels", return_value=(pixels, True)) as decode, \
             patch.object(gallery_fast.RasterColor, "read", return_value=None), \
             patch.object(gallery_fast, "_profile", return_value=ImageCms.ImageCmsProfile(
                 ImageCms.createProfile("sRGB")).tobytes()):
            gallery_fast._export_once(*args)
            decode.assert_not_called()
            self.assertIsNone(photo.export_master)
            self.assertIs(photo.clipping, clipping)
            saved = tifffile.imread("render.tif")
            gallery_fast._export_once(*args)
            decode.assert_called_once()
            np.testing.assert_array_equal(saved, tifffile.imread("render.tif"))
            photo.export_master = pixels
            self.path.write_bytes(b"changed source")
            with self.assertRaises(ValueError):
                gallery_fast._export_once(*args)
            self.assertIs(photo.export_master, pixels)

    def test_nubia_cpu_workers(self):
        with patch.dict(engine.os.environ, JTL_SAFE="0", JTL_NX737J="1"), patch.object(engine.os, "cpu_count", return_value=8):
            self.assertEqual(engine.cpu_workers(192, 512), 2)
            self.assertEqual(engine.cpu_workers(5, 512), 1)
            self.assertEqual(engine.cpu_workers(192, 768), 1)
            with patch.dict(engine.os.environ, JTL_SAFE="1"):
                self.assertEqual(engine.cpu_workers(192, 512), 1)
            with patch.dict(engine.os.environ, JTL_NX737J="0"):
                self.assertEqual(engine.cpu_workers(192, 512), 1)

    def test_reuse_linear_dng_working_pixels(self):
        import linear_dng
        path = Path("nano.dng")
        data = np.arange(81*103*3, dtype="uint16").reshape(81,103,3)
        tifffile.imwrite(path, data, photometric="rgb", compression="deflate", rowsperstrip=16,
                         software="JCam N7 V5", extratags=[(274, "H", 1, 6, False)])
        matrix = np.array([[1.2,-.1,0],[0,1,0],[-.05,0,1.1]], "f")
        def scratch(shape):
            with tempfile.TemporaryFile() as f:
                return np.memmap(f, mode="w+", dtype="f", shape=shape)
        with patch.object(linear_dng, "raw_page", lambda doc: doc.pages[0]), \
             patch.object(linear_dng, "working_matrix", return_value=(matrix, np.ones(3))), \
             patch.object(linear_dng, "float_raster", scratch):
            info = {"retain_linear": True}
            preview, _ = linear_dng.read(path, 32, lambda: False, info=info)
            exact, _ = linear_dng.read(path, None, lambda: False)
            self.assertEqual(exact.shape, (103,81,3))
            self.assertNotEqual(preview.shape, exact.shape)
            np.testing.assert_array_equal(info["export_master"], exact)
            self.assertFalse(np.shares_memory(preview, exact))
            regular = {}
            original, _ = linear_dng.read(path, 32, lambda: False, info=regular)
            self.assertNotIn("export_master", regular)
            np.testing.assert_array_equal(preview, original)

    def test_android_buffers_and_partial_cache(self):
        png(self.path,REFERENCE,b"cICP",bytes([12,13,0,1]))
        plan = self.plan()
        path = Path("input.rgba")
        for layout, data, expected in (
                ("scrgb",np.array([*P3[:,0],1],"<f2"),[65535,0,0]),
                ("rgba8",np.array([50,60,0,128],"u1"),[177,187,127]),
                ("rgb10",np.array([3<<30 | 512<<10 | 1023],"<u4"),[65535,32800,0])):
            with self.subTest(layout=layout):
                blob = data.tobytes()+bytes(8)
                path.write_bytes(blob*4)
                plan.update(width=1,height=4,stride=len(blob),layout=layout,
                            decoded="LINEAR" if layout=="scrgb" else "SRGB")
                color = icc_mobile.RasterColor(plan)
                with self.assertRaises(InterruptedError):
                    color.android(path,lambda:True)
                self.assertFalse(path.with_suffix(".rgb").exists())
                pixels, _ = color.android(path,lambda:False)
                try:
                    np.testing.assert_allclose(pixels[-1,0], expected,atol=20 if layout=="scrgb" else 1)
                finally:
                    pixels._mmap.close()
                path.with_suffix(".rgb").unlink()


if __name__=="__main__":
    unittest.main(verbosity=2)
