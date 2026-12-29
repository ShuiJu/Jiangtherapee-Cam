"""Regression fixture for a RAW10 plane containing smaller, independently padded rows."""
from pathlib import Path
import sys
import tempfile
import unittest

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools" / "quadprobe"))
from analyze import analyze, payload, unpack


class ProbeTest(unittest.TestCase):
    def test_packed_rows_and_unexpected_tail(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "static").write_text(
                "android.sensor.info.pixelArraySize=8x8\n"
                "android.sensor.info.pixelArraySizeMaximumResolution=16x16\n"
                "android.sensor.info.binningFactor=2x2\n"
                "android.sensor.info.colorFilterArrangement=1\n")
            (root / "result0").write_text(
                "width=16 height=16 fmt=37 stride=20 pixel=0 bytes=320\n"
                "android.sensor.pixelMode=1\nrequest.android.sensor.pixelMode=1\n"
                "android.sensor.rawBinningFactorUsed=true\n"
                "android.sensor.dynamicBlackLevel=64 64 64 64\n"
                "android.sensor.dynamicWhiteLevel=1023\n")
            # Eight pixels in two five-byte groups followed by five bytes of padding.
            row = bytes([16, 17, 18, 255, 0b11100100] * 2) + bytes(5)
            data = row * 8 + bytes(200)
            (root / "frame0").write_bytes(data)
            result = analyze(root)
            self.assertEqual(result["ordinary"], [8, 8, 15])
            self.assertEqual(result["zero_tail"], 200)
            _, rows = payload(root)
            np.testing.assert_array_equal(unpack(rows, 8, 37)[0], [64, 69, 74, 1023] * 2)
            del rows  # Release the read-only mapping before rewriting the file on Windows.
            (root / "frame0").write_bytes(data[:-1] + b"\x01")
            with self.assertRaises(ValueError):
                analyze(root)


if __name__ == "__main__":
    unittest.main()
