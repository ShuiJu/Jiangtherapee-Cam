"""Seeded sensor-space comparisons using production DIS scoring, CL features and C++ weights."""
from pathlib import Path
import os
import struct
import subprocess
import sys
import tempfile
import unittest

import cv2
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT/"mobile-jsr-sf"))
import n7_align as align

H, W = 192, 288
Y, X = np.indices((H, W))
SCENE = .13 + .24*((X//16+Y//16) % 2) + .12*X/W + .04*np.sin(.35*Y)
FIELD = np.zeros((H//16,W//16,2), "<f4")
LUT = np.asarray(align.sensor_luts([64]*4, [15359]*4))


def rms(error):
    return float(np.sqrt(np.mean(error**2)))


def edge_gain(image, truth):
    # Projection onto clean gradients. Uncorrelated noise does not count as detail.
    g, t = np.gradient(image), np.gradient(truth)
    return sum(np.sum(a*b) for a,b in zip(g,t))/sum(np.sum(b*b) for b in t)


class MotionTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        tmp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(tmp.cleanup)
        cls.job = Path(tmp.name)
        obj = cls.job/"features.o"
        cls.exe = cls.job/("motion.exe" if os.name=="nt" else "motion")
        subprocess.run(["clang", "-x", "cl", "-cl-std=CL1.2", "-O2", "-c",
                        ROOT/"tests/n7_motion_probe.cl", "-o", obj], check=True)
        subprocess.run(["g++", "-std=c++17", "-O2", "-Wall", "-Wextra", "-Werror",
                        *(["-static"] if os.name=="nt" else []),
                        ROOT/"tests/n7_motion.cpp", obj, "-o", cls.exe], check=True)

    def setUp(self):
        for name in ("n7-motion.bin", "night.flag", "n7-motion-v1.on"):
            (self.job/name).unlink(missing_ok=True)
        (self.job/"n7-motion-v1.on").touch()

    def probe(self):
        return subprocess.check_output([self.exe,self.job], text=True)

    def burst(self, images, shot=.0001, read=.000018, seed=113, noise=None, fields=None):
        clean = np.array(images)
        rng = np.random.default_rng(seed)
        raw = clean + rng.standard_normal(clean.shape)*np.sqrt(shot*clean.clip(0)+read)
        codes = np.rint(64+15359*raw.clip(0,1)).astype("<u2")
        raw = (codes.astype(np.float64)-64)/15359
        if fields is None:
            fields = [FIELD]*len(images)
        frames = [align.frame_quality(c,LUT,fields[i],0,i) for i,c in enumerate(codes)]
        flags, report = align.registration_quality(frames,H,False)
        spec = dict(width=W,height=H,iso=200)
        align.motion_weights(self.job, report, spec, noise)
        align.write_alignment(self.job, flags, np.stack(fields))
        raw.astype("<f4").tofile(self.job/"raw.f32")
        (self.job/"probe.txt").write_text(f"{W} {H} {len(frames)} {shot} {read}")
        self.assertEqual(report["motionWeighting"]["mode"],"nanoPublished",report["frameQuality"][0])
        self.assertEqual(self.probe(),"active")
        trust = np.fromfile(self.job/"trust.f32","<f4").reshape(len(images),H//2,W//2)
        self.assertTrue(np.all(trust[0]==1) and np.all((trust>=0) & (trust<=flags[:,None,None])))
        self.flags, self.report, self.trust = flags, report, trust
        if any(field.any() for field in fields):
            return  # Only form an arithmetic reference average in common pixel coordinates.
        baseline = np.average(raw,axis=0,weights=flags)
        weights = trust.astype(np.float64).repeat(2,axis=1).repeat(2,axis=2)
        return baseline, np.sum(raw*weights,axis=0)/weights.sum(axis=0)

    def test_clean_and_static(self):
        base, result = self.burst([SCENE]*8,0,0)
        np.testing.assert_array_equal(base,result)
        self.assertTrue(np.all(self.trust==1))
        base, result = self.burst([SCENE]*8)
        psnr = [-20*np.log10(rms(im-SCENE)) for im in (base,result)]
        gain = [edge_gain(im,SCENE) for im in (base,result)]
        print("Static PSNR %.4f -> %.4f dB, edge gain %.6f -> %.6f"%(*psnr,*gain))
        self.assertGreaterEqual(psnr[1],psnr[0]-.05)
        self.assertLess(abs(gain[1]-1),.005)

    def test_moving_and_occluded(self):
        anchor = SCENE.copy()
        a = (Y>=56)&(Y<128)&(X>=48)&(X<104)
        b = (Y>=56)&(Y<128)&(X>=144)&(X<200)
        anchor[a] = .72
        moved = SCENE.copy()
        moved[b] = .72
        occ = anchor.copy()
        occ[b] = .04
        invalid = anchor.copy()
        invalid[:,:200] = .05
        base, result = self.burst([anchor]*4+[moved]*3+[occ,invalid])
        self.assertEqual(self.flags.tolist(),[1]*8+[0])
        ghost = [rms((im-anchor)[a|b]) for im in (base,result)]
        static = [rms((im-anchor)[~(a|b)]) for im in (base,result)]
        print("Motion RMSE %.6f -> %.6f, background %.6f -> %.6f"%(*ghost,*static))
        self.assertLess(ghost[1],.60*ghost[0])
        self.assertLess(static[1],1.02*static[0])
        self.assertLess(self.trust[4:,a[::2,::2]].mean(),.4)
        self.assertGreater(self.trust[4,~(a|b)[::2,::2]].mean(),.80)

    def test_registered_motion(self):
        # Exact integer translation, an isolated DIS excursion and a moving strip.
        translation, spike, strip = (FIELD.copy() for _ in range(3))
        translation[:,:,0] = 12
        spike[4,6,0] = 72
        strip[5,:,0] = 28
        self.burst([SCENE,np.roll(SCENE,12,axis=1),SCENE,SCENE],0,0,
                   fields=[FIELD,translation,spike,strip])
        self.assertEqual(self.flags.tolist(),[1]*4)
        _, camera, isolated, band = self.report["frameQuality"]
        self.assertEqual(camera["motionMedianPx"],12)
        self.assertLess(camera["overlap"],1)
        self.assertAlmostEqual(camera["motionPrior"],.915,places=5)
        np.testing.assert_allclose(self.trust[1,:,:-6],camera["motionPrior"],atol=1e-6)
        self.assertEqual((isolated["motionP95Px"],isolated["motionMaxPx"]),(0,72))
        self.assertEqual((band["motionMedianPx"],band["motionP95Px"]),(0,28))
        for row in (isolated,band):
            self.assertLess(row["motionPrior"],.90)
        self.assertLess(self.trust[2,35:38,50:54].mean(),self.trust[2,0,0]*.5)

    def test_blur_and_compaction(self):
        blur = cv2.GaussianBlur(SCENE,(0,0),1.8)
        severe = cv2.GaussianBlur(SCENE,(0,0),8)
        base,result = self.burst([SCENE,blur,severe,SCENE,blur,SCENE])
        self.assertEqual(self.flags.tolist(),[1,1,0,1,1,1])
        self.assertIn("blur",self.report["frameQuality"][2]["reasons"])
        self.assertLess(self.trust[1].mean(),self.trust[3].mean())
        self.assertLess(self.trust[4].mean(),self.trust[5].mean())
        gain = [edge_gain(im,SCENE) for im in (base,result)]
        print("Defocus edge gain %.6f -> %.6f"%tuple(gain))
        self.assertGreater(gain[1],gain[0]+.04)
        self.assertLess(rms(result-SCENE),rms(base-SCENE))

    def test_exposure(self):
        bright = SCENE.copy()
        bright[:48] = .84+.15*X[:48]/W
        # Clipping the bright band compresses the measured EV relative to nominal gain.
        base,result = self.burst([bright]*4+[bright*1.32]*2+[bright*2.6])
        self.assertEqual(self.flags.tolist(),[1]*6+[0])
        self.assertIn("exposure",self.report["frameQuality"][-1]["reasons"])
        errors = [rms((im-bright)[:48]) for im in (base,result)]
        print("Near-white RMSE %.6f -> %.6f"%tuple(errors))
        self.assertLess(errors[1],errors[0]*.8)

    def test_noise(self):
        flat = np.full_like(SCENE,.18)
        for a,b in ((.00002,.000002),(.001,.00032)):
            profile = dict(phases=[dict(shot=a,readVariance=b)]*4)
            base,result = self.burst([flat]*8,a,b,noise=profile)
            summary = self.report["motionWeighting"]
            self.assertEqual(summary["noise"],"NEIF")
            self.assertAlmostEqual(summary["sigma18"],np.sqrt(.18*a+b),places=6)
            expected = (.18*a+b)/8
            v0, v1 = np.var(base),np.var(result)
            print("Flat variance expected %.6g, %.6g -> %.6g"%(expected,v0,v1))
            self.assertLess(abs(v0/expected-1),.025)
            self.assertLess(abs(v1/v0-1),.01)
        patch = flat.copy()
        patch[48:96,80:128] += .03
        self.burst([flat]*4+[patch],.00002,.000002)
        low = self.trust[-1,26:46,42:62].mean()
        self.burst([flat]*4+[patch],.001,.00032)
        high = self.trust[-1,26:46,42:62].mean()
        print("Same local delta, low/high noise trust %.4f / %.4f"%(low,high))
        self.assertLess(low,.4)
        self.assertGreater(high,.9)

    def test_guide_tolerance(self):
        self.burst([SCENE,SCENE],0,0)
        row = self.report["frameQuality"][1]
        row["medianResidual"] = .025
        spec = dict(width=W,height=H,iso=100)
        pair = dict(shot=.001,readVariance=.00032)
        align.motion_weights(self.job,self.report,spec,dict(phases=[pair,{},{}]))
        self.assertEqual(self.report["motionWeighting"]["noise"],"ISO")
        iso_prior = row["motionPrior"]
        align.motion_weights(self.job,self.report,spec,dict(phases=[pair,pair,{},{}]))
        self.assertEqual(self.report["motionWeighting"]["noise"],"NEIF")
        self.assertGreater(row["motionPrior"],iso_prior)

    def test_bypass_and_invalid_handoff(self):
        self.burst([SCENE,SCENE])
        path = self.job/"n7-motion.bin"
        payload = path.read_bytes()
        for broken in (payload[:-1],payload+b"!",b"BAD!"+payload[4:],payload[:4]+bytes(4)+payload[8:],
                       payload[:16]+struct.pack("<ff",.9,1),
                       *(payload[:-4]+struct.pack("<f",v) for v in (np.nan,np.inf,.2,0.,1.1))):
            path.write_bytes(broken)
            self.assertEqual(self.probe(),"bypass")
        path.write_bytes(payload)
        (self.job/"night.flag").touch()
        self.assertEqual(self.probe(),"bypass")
        (self.job/"night.flag").unlink()
        (self.job/"n7-motion-v1.on").unlink()
        self.assertEqual(self.probe(),"bypass")
        path.unlink()
        spec = dict(width=W,height=H,iso=100)
        align.motion_weights(self.job,self.report,spec,None)
        self.assertEqual(self.report["motionWeighting"]["mode"],"nanoDiagnostic")
        (self.job/"n7-motion-v1.on").touch()
        for mode in ("noNoise","uncertainAnchor"):
            if mode=="uncertainAnchor":
                self.report["frameQuality"][0]["qualityWeight"]=0
            align.motion_weights(self.job,self.report,spec if mode=="uncertainAnchor" else dict(spec,iso=None),None)
            self.assertEqual(self.report["motionWeighting"]["mode"],mode)
            self.assertFalse(path.exists())


if __name__ == "__main__":
    unittest.main()
