"""Run both production estimators on the same normalized RAW realizations."""
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools/n7"))
import noise_calibration as nc


class CalibrationTest(unittest.TestCase):
    def test_known_variances(self):
        reports = nc.evaluate()
        json.dumps(reports, allow_nan=False)
        previous = {}
        errors = {"TEMPORAL": [], "NEIF": []}
        for report in reports:
            self.assertEqual(report["seed"], 113)
            band = nc.FRAMES * nc.WIDTH * nc.HEIGHT // len(nc.LEVELS)
            self.assertEqual((report["floor"], report["white"]), (band, band))
            self.assertEqual(report["valid"], 10*band)
            methods = {m["method"]: m for m in report["methods"]}
            for name, limit in (("TEMPORAL", .05), ("NEIF", .30)):
                method = methods[name]
                self.assertEqual(len(method["phases"]), 4)
                for phase in method["phases"]:
                    self.assertGreater(phase["shot"], 0)
                    self.assertGreater(phase["readVariance"], 0)
                    if name == "TEMPORAL":
                        self.assertEqual(phase["tiles"], 90)
                        self.assertEqual(phase["dark"], 27)
                for point in method["samples"]:
                    level = point["level"]
                    self.assertAlmostEqual(point["expected"], report["shot"]*level + report["readVariance"])
                    self.assertLess(abs(point["relativeError"]), limit)
                    self.assertGreater(point["estimate"], previous.get((name, level), 0))
                    previous[name, level] = point["estimate"]
                    errors[name].append(point["relativeError"])
            for point in methods["ISO"]["samples"]:
                if report["gain"] == 1:
                    self.assertEqual(point["error"], 0)
                else:
                    self.assertLess(point["relativeError"], -.30)
        for name, values in errors.items():
            print(f"{name} signed variance errors (black, 18%):", " ".join(f"{v:+.2%}" for v in values))

    def test_unavailable(self):
        with tempfile.TemporaryDirectory() as folder:
            job = Path(folder)
            flags, flow, counts = nc.simulate(job, 7, *nc.iso_prior(100), levels=(-.25, 1.25))
            self.assertEqual(counts[0], 0)
            phases = nc.measure_noise(job, nc.WIDTH, nc.HEIGHT, flags, flow)["phases"]
            self.assertTrue(all(p["fit"] == "no_pairs" for p in phases))
            for point in nc.compare("NEIF", phases, nc.iso_prior(100))["samples"]:
                self.assertIsNone(point["estimate"])
                self.assertIsNone(point["error"])
        partial = nc.compare("TEMPORAL", [dict(shot=None, readVariance=1e-6)], nc.iso_prior(100))
        self.assertEqual(partial["samples"][0]["estimate"], 1e-6)
        self.assertIsNone(partial["samples"][1]["estimate"])


if __name__ == "__main__":
    unittest.main()
