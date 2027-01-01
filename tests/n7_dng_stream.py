"""Host DNG integration checks. Requires numpy, pillow, tifffile and imagecodecs."""
import contextlib
import errno
import io
import json
import os
from pathlib import Path
import struct
import sys
import tempfile
import types
import unittest
import zlib
from unittest.mock import patch

import imagecodecs
import numpy as np
from PIL import Image
import tifffile

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / name) for name in ("mobile-jsr-sf", "mobile-jsr-sf/classic", "mobile-jtl/jtl")]
import n7_dng as dng
# LinearRaw page selection and tile traversal need no Android ONNX backend.
with patch.dict(sys.modules, ort_mobile=types.ModuleType("ort_mobile")):
    import linear_dng

TOKEN = "abc01234"*4
STALE = "f"*32


def encode(data, width, height):
    rgb = np.frombuffer(data, "<u2").reshape(height, width, 3)
    return imagecodecs.jpeg_encode(rgb, lossless=True, bitspersample=16)


def publish(path, value):
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(value if isinstance(value, str) else json.dumps(value), encoding="utf-8")
    tmp.replace(path)


class StreamTest(unittest.TestCase):
    def setUp(self):
        # Only replace the Android .so binding. Use the real profile reader, TIFF writer and verification.
        codec = patch.object(dng, "encode_rgb16", encode)
        codec.start()
        self.addCleanup(codec.stop)

    def job(self, night=False, version=2, sensor=None):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = root = Path(folder.name)
        self.raster, self.part = root/"result.dng", root/"stream.part"
        self.header, self.commit = root/"n7-stream.json", root/"n7-dng.json"
        self.marker = root/("n7-rows.json" if version == 2 else "n7-rows")
        sw, sh = sensor or ((100, 60) if night else (64, 48))
        scale = 1 if night else 2
        w, h = sw*scale, sh*scale
        self.spec = dict(width=w, height=h, offset=16384, black=8192, scale=57343, white=65535,
                         orientation=6, iso=400, exposureNs=12500000, renderExposureScale=1.25)
        if night:
            self.spec["night"] = True
            (root/"night.flag").touch()
        publish(root/"n7-classic.json", dict(width=sw, height=sh, cfa=[0, 1, 1, 2]))
        self.data = np.random.default_rng(113).integers(0, 65536, (h, w, 3), dtype="<u2").tobytes()
        self.raster.write_bytes(bytes(16384) + self.data)
        self.part.write_bytes(b"stale scratch"*30000)
        Image.new("RGB", (w, h), (130, 40, 20)).save(root/"dng-preview.jpg")
        (root/"n7-render.bin").write_bytes(bytes(12) + struct.pack(">I", 4) + b"test-mesh")
        matrix = tuple(n for value in (1,0,0,0,1,0,0,0,1) for n in (value,1))
        tifffile.imwrite(root/"0.dng", np.zeros((sh, sw), np.uint16), photometric=32803, metadata=None,
                         extratags=[(33421, 3, 2, (2, 2), False), (33422, 1, 4, bytes([0,1,1,2]), False),
                                    (50706, 1, 4, bytes([1,4,0,0]), False), (50721, 10, 9, matrix, False),
                                    (50778, 3, 1, 21, False), (50728, 5, 3, (1,1,1,1,1,1), False)])
        if version:
            (root/"n7-stream").write_text(TOKEN if version == 2 else "", encoding="ascii")
            self.info = dict(version=2, token=TOKEN, producer="night" if night else "nano",
                             sensorScale=scale, width=w, height=h, stride=w*6, offset=16384,
                             stripRows=64, format="RGB16LE")
            if version == 2:
                self.spec["streamToken"] = TOKEN
                publish(self.header, self.info)
                if not night:
                    publish(root/"n7-rows", str(h))  # Must never rescue a broken v2 channel.
                self.mark(h)
            else:
                publish(self.marker, str(h))
        publish(self.commit, self.spec)

    def mark(self, end, token=TOKEN):
        publish(self.marker, dict(version=2, token=token, rows=end))

    def pack(self, *events, timeout=2):
        # Drive exact atomic replacements at poll boundaries, without timing races.
        pending = iter(events)
        def tick(_):
            event = next(pending, None)
            self.assertIsNotNone(event, "Unexpected producer wait")
            event()
        log = io.StringIO()
        with contextlib.redirect_stdout(log), patch.object(dng, "sleep", tick):
            dng.main(self.root, timeout)
        self.assertIsNone(next(pending, None))
        self.assertFalse(self.part.exists())
        return log.getvalue()

    def verify(self, embedded=True):
        w, h = self.spec["width"], self.spec["height"]
        result = self.raster.read_bytes()
        with tifffile.TiffFile(self.raster) as tif:
            preview = tif.pages[0]
            raw = preview.pages[0] if embedded else preview
            self.assertEqual(preview.tags[274].value, 6)
            self.assertEqual(preview.tags[305].value, "JCam N7 V5")
            self.assertEqual(preview.tags[50740].value, dng.lens_metadata(self.root))
            self.assertEqual(preview.tags[270].value, "JCam 11.3 Night 601750" if self.spec.get("night") else "JCam 11.3 Nano")
            self.assertEqual(raw.shape, (h, (w+15) & ~15, 3))
            self.assertEqual(raw.tags[50829].value, (0, 0, h, w))
            self.assertEqual(raw.tags[50720].value, (w, h))
            self.assertTrue(raw.is_tiled)
            self.assertTrue({273, 278, 279}.isdisjoint(raw.tags.keys()))
            self.assertEqual((raw.tilewidth, raw.tilelength, raw.compression, raw.bitspersample),
                             ((w+15) & ~15, 64, 7, 16))
            self.assertEqual(raw.tags[50714].value, (8192, 1)*3)
            self.assertEqual(raw.tags[50717].value, (65535,)*3)
            self.assertEqual(len(raw.dataoffsets), (h+63)//64)
            pos = 16384
            decoded = bytearray()
            for i, (offset, size) in enumerate(zip(raw.dataoffsets, raw.databytecounts)):
                self.assertEqual(offset, pos)
                tile = imagecodecs.jpeg_decode(result[offset:offset+size])
                self.assertEqual(tile.shape, (64, raw.tilewidth, 3))
                decoded.extend(tile[:h-i*64, :w].tobytes())
                pos += size
            if embedded:
                self.assertEqual(preview.dataoffsets, (pos,))
            else:
                self.assertTrue({330,530,531}.isdisjoint(raw.tags.keys()))
                self.assertEqual(raw.tags[34665].value["ISOSpeedRatings"],400)
            self.assertTrue(decoded == self.data)
        return result

    def test_primary_survives_job_deletion_without_companion_jpeg(self):
        for night, version in [(False, 2), (True, 0)]:
            self.job(night=night, version=version)
            key = "0123456789ab"
            (self.root/"dng-first").write_text(key, encoding="ascii")
            with tempfile.TemporaryDirectory() as folder, patch.dict(os.environ, N7_DNG_ROOT=folder):
                private = Path(folder)/key
                private.mkdir()
                kind = "NIGHT" if night else "NANO"
                offer = f"{key} {kind} {self.spec['width']} {self.spec['height']}"
                (private/"offer").write_text(offer, encoding="ascii")
                self.pack()
                packed = self.verify()
                original = private/"primary.dng"
                self.assertTrue(os.path.samefile(original, self.raster))
                self.assertFalse((self.root/"result.jpg").exists())
                self.assertEqual((private/"verified").read_text(),
                                 f"{offer} {len(packed)} {zlib.crc32(packed[:16384])}")
                self.raster.unlink()
                self.assertEqual(original.read_bytes(), packed)
                with self.assertRaises(ValueError):
                    dng.commit_primary(self.root, original, self.spec)

    def test_private_commit_when_android_denies_links(self):
        for version, code in [(0, errno.EPERM), (2, errno.EACCES)]:
            self.job(version=version)
            key = "0123456789ab"
            (self.root/"dng-first").write_text(key, encoding="ascii")
            with tempfile.TemporaryDirectory() as folder, patch.dict(os.environ, N7_DNG_ROOT=folder):
                private = Path(folder)/key
                private.mkdir()
                (private/"offer").write_text(f"{key} NANO 128 96", encoding="ascii")
                with patch.object(os, "link", side_effect=PermissionError(code, "denied")):
                    self.assertIn("private atomic move", self.pack())
                packed = self.verify()
                primary = private/"primary.dng"
                self.assertFalse(os.path.samefile(primary, self.raster))
                self.assertEqual((private/"verified").read_text(),
                                 f"{key} NANO 128 96 {len(packed)} {zlib.crc32(packed[:16384])}")
                self.raster.write_bytes(b"other")
                with self.assertRaises(FileExistsError):
                    dng._move_new(self.raster, primary)
                self.raster.unlink()
                self.assertEqual(primary.read_bytes(), packed)

    def test_private_move_failure_leaves_repackable_raster(self):
        self.job(version=0)
        key = "0123456789ab"
        (self.root/"dng-first").write_text(key, encoding="ascii")
        with tempfile.TemporaryDirectory() as folder, patch.dict(os.environ, N7_DNG_ROOT=folder):
            private = Path(folder)/key
            private.mkdir()
            (private/"offer").write_text(f"{key} NANO 128 96", encoding="ascii")
            with patch.object(os, "link", side_effect=PermissionError(errno.EACCES, "denied")), \
                    patch.object(dng, "_move_new", side_effect=OSError(errno.ENOSPC, "full")):
                with self.assertRaises(OSError):
                    self.pack()
            self.assertEqual(self.raster.read_bytes()[16384:], self.data)
            self.assertFalse((private/"primary.dng").exists())
            self.assertFalse((private/"claim").exists())

    def test_optional_preview_failure_preserves_linear_raw(self):
        for night, version in [(False, 2), (True, 0)]:
            self.job(night=night, version=version)
            preview = self.root/"dng-preview.jpg"
            if night:
                preview.write_bytes(preview.read_bytes()[:-2])
            else:
                preview.unlink()
            key = "0123456789ab"
            (self.root/"dng-first").write_text(key, encoding="ascii")
            with tempfile.TemporaryDirectory() as folder, patch.dict(os.environ, N7_DNG_ROOT=folder):
                private = Path(folder)/key
                private.mkdir()
                kind = "NIGHT" if night else "NANO"
                (private/"offer").write_text(f"{key} {kind} {self.spec['width']} {self.spec['height']}", encoding="ascii")
                self.assertIn("no embedded preview", self.pack())
                self.verify(embedded=False)
                original = private/"primary.dng"
                self.assertTrue(linear_dng.is_linear(original))
                with tifffile.TiffFile(original) as tif, patch.object(linear_dng, "decode_rgb16",
                        lambda data, w, h: imagecodecs.jpeg_decode(data)):
                    page = linear_dng.raw_page(tif)
                    rows = linear_dng.raster_rows(original, page, 0, self.spec["height"])
                    self.assertEqual(b"".join(rgb[:, :self.spec["width"]].tobytes() for _, rgb in rows), self.data)
                    active, rect = linear_dng.geometry(page)
                    levels = linear_dng.normalization(page, active)
                    strips = linear_dng.normalized_rows(original, page, rect, active, levels, lambda: False)
                    rgb = np.concatenate([band for _,band,_ in strips])
                    expected = np.frombuffer(self.data, '<u2').reshape(*rect[2:], 3).astype('f')
                    self.assertTrue((expected < 8192).any())
                    np.testing.assert_allclose(rgb, (expected-8192)/57343, rtol=2e-7)
        self.job(version=0)
        (self.root/"dng-preview.jpg").unlink()
        with self.assertRaises(FileNotFoundError):
            self.pack()

    def test_primary_rejects_mismatched_or_claimed_destination(self):
        self.job(version=0)
        key = "0123456789ab"
        (self.root/"dng-first").write_text(key, encoding="ascii")
        with tempfile.TemporaryDirectory() as folder, patch.dict(os.environ, N7_DNG_ROOT=folder):
            private = Path(folder)/key
            private.mkdir()
            (private/"offer").write_text(f"{key} NANO 123 456", encoding="ascii")
            with self.assertRaises(ValueError):
                self.pack()
            self.assertFalse((private/"primary.dng").exists())
            self.assertEqual(self.raster.read_bytes()[16384:], self.data)
            (private/"offer").write_text(f"{key} NANO 128 96", encoding="ascii")
            (private/"claim").touch()
            with self.assertRaises(ValueError):
                self.pack()
            self.assertFalse((private/"primary.dng").exists())

    def test_tiled_raster_and_baseline(self):
        from math import log2
        for night, hdr, sensor in ((False, True, (64, 48)), (False, True, (66, 50)),
                                   (False, False, (66, 50)), (True, False, (102, 130))):
            self.job(night=night, sensor=sensor)
            if hdr:
                self.spec.update(black=512, scale=2031)
            publish(self.commit, self.spec)
            self.pack()
            with tifffile.TiffFile(self.raster) as f, patch.object(linear_dng, "decode_rgb16",
                    lambda data, w, h: imagecodecs.jpeg_decode(data)):
                page = linear_dng.raw_page(f)
                self.assertTrue(page.is_tiled)
                _, rect = linear_dng.geometry(page)
                self.assertEqual(rect, (0, 0, self.spec["height"], self.spec["width"]))
                self.assertEqual(page.asarray()[:, :rect[3]].tobytes(), self.data)
                rows = linear_dng.raster_rows(self.raster, page, 0, page.imagelength)
                self.assertEqual(b"".join(rgb[:, :rect[3]].tobytes() for _, rgb in rows), self.data)
                n, d = f.pages[0].tags[50730].value
                scale = (65535-self.spec["black"])/self.spec["scale"]
                self.assertAlmostEqual(n/d, log2(scale*1.25), places=6)

    def test_full_and_streamed_byte_parity(self):
        for night, sensor in ((False, (64,48)), (True, (100,60)), (True, (102,130)), (False, (66,98))):
            outputs = []
            for version in ((0,2) if night else (0,1,2)):
                with self.subTest(night=night, sensor=sensor, version=version):
                    self.job(night, version, sensor)
                    log = self.pack()
                    self.assertEqual("N7_STREAM" in log, bool(version))
                    self.assertNotIn("fallback", log)
                    outputs.append(self.verify())
            self.assertTrue(all(data == outputs[0] for data in outputs))

    def test_late_header_multiple_bands_and_late_commit(self):
        self.job(True, sensor=(98, 194))
        self.commit.unlink()
        self.header.unlink()
        self.mark(64)
        # Leave unpublished bytes blank until the producer advances.
        with self.raster.open("r+b") as file:
            file.seek(16384+64*98*6)
            file.write(bytes(130*98*6))
        def complete():
            with self.raster.open("r+b") as file:
                file.seek(16384+64*98*6)
                file.write(self.data[64*98*6:])
            self.mark(194)
        log = self.pack(lambda: publish(self.header, self.info), lambda: None, complete,
                        lambda: publish(self.commit, self.spec))
        self.assertIn("N7_STREAM 4 strips", log)
        self.verify()

    def test_bad_header_falls_back(self):
        for key, value in (("version", 3), ("producer", "night"), ("width", 126), ("height", 94),
                           ("sensorScale", 1), ("stride", 128), ("stripRows", 32), ("format", "BGR"),
                           ("token", STALE), ("offset", 0), ("missing", None), ("json", "{")):
            with self.subTest(key=key):
                self.job()
                if key == "missing":
                    self.header.unlink()
                else:
                    publish(self.header, value if key == "json" else {**self.info, key: value})
                self.assertIn("N7_STREAM fallback", self.pack())
                self.verify()

    def test_bad_marker_or_interruption_falls_back(self):
        for end in (0, -2, 32, 63, 64, 95, 97, 128, True, 64.0, "96", "missing", "stale", "malformed"):
            with self.subTest(end=end):
                self.job()
                if end == "missing":
                    self.marker.unlink()
                elif end == "malformed":
                    publish(self.marker, "{")
                else:
                    if end == "stale":
                        self.mark(96, STALE)
                    else:
                        self.mark(end)
                self.assertIn("N7_STREAM fallback", self.pack())
                self.verify()

    def test_stale_legacy_marker_and_sensor_metadata(self):
        self.job(version=1)
        os.utime(self.marker, (1, 1))
        self.assertIn("N7_STREAM fallback", self.pack())
        self.verify()
        for change in (dict(width=63), dict(height=0), dict(width=66), dict(cfa=[0,1,2,3])):
            self.job()
            publish(self.root/"n7-classic.json", {"width": 64, "height": 48, **change})
            with self.assertRaises(ValueError):
                self.pack()
            self.assertFalse(self.part.exists())
            self.assertEqual(self.raster.read_bytes()[16384:], self.data)

    def test_backwards_duplicate_and_disappearing_files(self):
        for change in ("backwards", "rewrite", "gone", "header"):
            with self.subTest(change=change):
                self.job(True, sensor=(100, 194))
                self.mark(128)
                self.commit.unlink()
                def update():
                    if change == "gone":
                        self.marker.unlink()
                    elif change == "header":
                        publish(self.header, self.info)
                    else:
                        self.mark(64 if change == "backwards" else 128)
                log = self.pack(update, lambda: publish(self.commit, self.spec))
                self.assertIn("N7_STREAM fallback", log)
                self.verify()

    def test_timeout(self):
        self.job()
        self.assertIn("fallback", self.pack(timeout=0))
        self.verify()
        self.job()
        self.commit.unlink()
        with self.assertRaises(TimeoutError):
            self.pack(timeout=0)
        self.assertFalse(self.part.exists())
        self.assertEqual(self.raster.read_bytes()[16384:], self.data)

    def test_bad_commit_never_publishes(self):
        for bad in ("{", "[]", '{"width":1,"width":2}', dict(width=64), dict(height=95), dict(orientation=9),
                    dict(offset=0), dict(white=0), dict(night=True), dict(streamToken=STALE), dict(stride=1)):
            with self.subTest(bad=bad):
                self.job()
                self.commit.unlink()
                with self.assertRaises(ValueError):
                    self.pack(lambda: publish(self.commit, bad if isinstance(bad, str) else {**self.spec, **bad}))
                self.assertFalse(self.part.exists())
                self.assertEqual(self.raster.read_bytes()[16384:], self.data)

    def test_truncated_or_replaced_raster(self):
        for version in (0, 1, 2):
            self.job(version=version)
            self.raster.write_bytes(self.raster.read_bytes()[:-1])
            with self.assertRaises(ValueError):
                self.pack()
            self.assertFalse(self.part.exists())
        with self.assertRaises(OSError):
            dng.write_strips(io.BytesIO(bytes(6)), io.BytesIO(), 2, 2)
        self.job()
        self.commit.unlink()
        self.mark(64)
        def replace():
            other = self.root/"different"
            other.write_bytes(bytes(self.raster.stat().st_size))
            other.replace(self.raster)
            self.mark(96)
            publish(self.commit, self.spec)
        with self.assertRaisesRegex(ValueError, "replaced"):
            self.pack(replace)
        self.assertFalse(self.part.exists())

    def test_scratch_corruption_and_final_metadata_race(self):
        original = dng.finish
        for change in ("truncate", "offset"):
            self.job()
            def spoil(*args, streamed=None, **kwargs):
                if streamed:
                    if change == "truncate":
                        self.part.write_bytes(b"partial")
                    else:
                        streamed[1][-1] += 1
                original(*args, streamed=streamed, **kwargs)
            with patch.object(dng, "finish", spoil):
                self.assertIn("fallback", self.pack())
            self.verify()
        self.job()
        header = dng.write_header
        def race(*args):
            header(*args)
            publish(self.commit, {**self.spec, "orientation": 3})
        with patch.object(dng, "write_header", race), self.assertRaisesRegex(ValueError, "Replaced"):
            self.pack()
        self.assertFalse(self.part.exists())
        self.assertEqual(self.raster.read_bytes()[16384:], self.data)

    def test_commit_changed_during_last_strip(self):
        self.job(True)
        def race(*args):
            publish(self.commit, {**self.spec, "orientation": 1})
            return encode(*args)
        with patch.object(dng, "encode_rgb16", race), self.assertRaisesRegex(ValueError, "Replaced"):
            self.pack()
        self.assertFalse(self.part.exists())
        self.assertEqual(self.raster.read_bytes()[16384:], self.data)


if __name__ == "__main__":
    unittest.main()
