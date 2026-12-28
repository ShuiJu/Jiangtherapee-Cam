"""Host tests of DIS postprocessing. Supply known fields instead of the ARM library."""
import contextlib
import ctypes
import io
import json
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "mobile-jsr-sf"))
import n7_align as align


H, W = 320, 448
Y, X = np.indices((H, W))
SCENE = (.12 + .28 * ((X//16 + Y//16) % 2) + .12 * (X > W//2)).astype(np.float32)
ZERO = np.zeros((H//16, W//16, 2), dtype="<f4")
PHASE = np.array(align.sensor_luts([64]*4, [15359]*4))


def codes(image):
    return np.rint(64 + 15359 * image.clip(0, 1)).astype("<u2")


def measure(image, flow=ZERO):
    return align.frame_quality(codes(image), PHASE, flow, 0, 0)


def score(frames):
    return align.registration_quality(frames, H, False)


class QualityTest(unittest.TestCase):
    def test_warps(self):
        frames = [measure(SCENE)]
        for matrix in (np.float32([[1, 0, 12], [0, 1, -6]]),
                       cv2.getRotationMatrix2D((W/2, H/2), 3., 1.)):
            image = cv2.warpAffine(SCENE, matrix, (W, H))
            xy = np.indices(ZERO.shape[:2])[::-1].transpose(1, 2, 0) * 16 + 7.5
            flow = xy @ matrix[:, :2].T + matrix[:, 2] - xy
            frames.append(measure(image, flow.astype("<f4")))
        mask, details = score(frames)
        self.assertEqual(mask.tolist(), [1, 1, 1])
        self.assertEqual(details["referenceIndex"], 0)
        ref, translation, rotation = details["frameQuality"]
        self.assertEqual(ref["overlap"], 1)
        self.assertAlmostEqual(translation["motionMedianPx"], np.hypot(12, 6), places=4)
        self.assertEqual(translation["overlap"], round((W//16-1)*(H//16-1)/(W//16*H//16), 6))
        self.assertGreater(translation["inlierFraction"], .99)
        self.assertGreater(rotation["motionMaxPx"], rotation["motionP95Px"])
        self.assertGreater(rotation["inlierFraction"], .9)

    def test_rank_and_gate(self):
        blur = cv2.GaussianBlur(SCENE, (0, 0), 2.)
        motion = cv2.blur(SCENE, (31, 1))
        occluded = SCENE.copy()
        occluded[:, :W*2//3] = .31
        outlier = ZERO.copy()
        outlier[1, 2] = (500, 0)
        frames = [measure(x) for x in (blur, SCENE, SCENE, SCENE*1.85, motion, occluded)]
        frames += [measure(SCENE, ZERO + 800), measure(SCENE, outlier)]
        mask, details = score(frames)
        self.assertEqual(details, score(frames)[1])
        self.assertEqual(details["referenceIndex"], 1)
        self.assertEqual(mask.tolist(), [1, 1, 1, 0, 0, 0, 0, 0])
        rows = details["frameQuality"]
        self.assertGreater(rows[1]["sharpness"], rows[0]["sharpness"])
        for row, reason in zip(rows[3:], ["exposure", "blur", "consensusMismatch", "overlap", "motion"]):
            self.assertIn(reason, row["reasons"])
        self.assertEqual(rows[-1]["motionP95Px"], 0.)
        for row in rows:
            for key in ("overlap", "commonOverlap", "medianResidual", "inlierFraction", "qualityWeight"):
                self.assertTrue(0 <= row[key] <= 1)
            self.assertLessEqual(row["motionMedianPx"], row["motionP95Px"])
            self.assertLessEqual(row["motionP95Px"], row["motionMaxPx"])
        json.dumps(details, allow_nan=False)

    def test_blurred_anchor(self):
        mask, details = score([measure(cv2.GaussianBlur(SCENE, (0, 0), 8.)), measure(SCENE), measure(SCENE)])
        self.assertEqual(details["referenceIndex"], 1)
        self.assertEqual(mask.tolist(), [1, 1, 1])
        anchor = details["frameQuality"][0]
        self.assertIn("blur", anchor["reasons"])
        self.assertEqual((anchor["qualityWeight"], anchor["decision"]), (0, "geometryAnchor"))

    def test_flat_noise_and_edges(self):
        rng = np.random.default_rng(91)
        flat = np.full_like(SCENE, .3)
        noise = flat + rng.normal(0, .025, SCENE.shape)
        edge = np.where(X < W//2, .12, .48)
        self.assertGreater(measure(edge).sharpness, measure(noise).sharpness)
        mask, details = score([measure(flat), measure(flat), measure(noise), measure(flat*0)])
        self.assertEqual(mask.tolist(), [1, 1, 1, 0])
        self.assertEqual(details["referenceIndex"], 0)
        self.assertEqual(score([measure(SCENE), measure(noise)])[0].tolist(), [1, 0])
        dark = [measure(rng.normal(0, .025, SCENE.shape)) for _ in range(10)]
        flags, report = score(dark)
        self.assertEqual(flags.tolist(), [1]*10)
        self.assertEqual(report["referenceIndex"], 0)

    def test_bad_dis(self):
        for status, field in ((1, ZERO), (0, ZERO+np.nan), (0, ZERO+np.inf)):
            with self.assertRaisesRegex(ValueError, "frame 2"):
                align.frame_quality(codes(SCENE), PHASE, field, status, 2)

    def test_classic_abi(self):
        # Same count for both routes. The Night marker controls the tensor contract.
        with tempfile.TemporaryDirectory() as folder, patch.dict(os.environ, JTL_LIB="."):
            job = Path(folder)
            meta = dict(width=W, height=H, cfa=[0, 1, 1, 2], iso=100, frames=[[[64, 15359, 1]]*4]*20)
            (job/"n7-classic.json").write_text(json.dumps(meta))
            for i in range(20):
                codes(SCENE).tofile(job/f"{i}.u16")
            fields = np.zeros((20,) + ZERO.shape, dtype="<f4")
            fields[3, :, :, 0] = 800.
            for night, enabled in ((False,False), (False,True), (True,True)):
                if enabled:
                    (job/"n7-motion-v1.on").touch()  # Night must ignore even a stray opt-in.
                if night:
                    (job/"night.flag").touch()
                library = Mock()
                library.n7_dis_bytes.return_value = 8
                sequence = iter(fields)
                def match(*args):
                    field = next(sequence)
                    if args[-1]:
                        ctypes.memmove(args[-1], field.ctypes.data, field.nbytes)
                    return 0
                library.n7_dis_frame.side_effect = match
                stdout = io.StringIO()
                with patch.object(align.ctypes, "CDLL", return_value=library), contextlib.redirect_stdout(stdout):
                    align.main(job)
                prefix, line = stdout.getvalue().split(" ", 1)
                self.assertEqual(prefix, "N7_DIS_NEON")
                log = json.loads(line)
                self.assertTrue({"accepted", "backend", "threads", "levels", "scratchBytes", "refMs",
                                 "auxMs", "computeMs", "registrationMs", "finishMs", "writeMs",
                                 "planesStartedBeforeFinal", "frameWaitMs"}.issubset(log))
                self.assertEqual(log["qualityMode"], "nightDiagnostic" if night else "nanoBinary")
                self.assertEqual(log["motionWeighting"]["mode"],
                                 "nightDiagnostic" if night else "nanoPublished" if enabled else "nanoDiagnostic")
                self.assertEqual((job/"n7-motion.bin").is_file(), enabled and not night)
                self.assertEqual(log["frameQuality"][3]["motionPrior"], 0.)
                self.assertEqual(log["frameQuality"][3]["qualityWeight"], 0)
                expected = [1]*20
                expected[3] = int(night)
                self.assertEqual(log["accepted"], expected)
                self.assertEqual((job/"n7-classic.bin").read_bytes(), bytes(expected) + fields.tobytes())


if __name__ == "__main__":
    unittest.main()
