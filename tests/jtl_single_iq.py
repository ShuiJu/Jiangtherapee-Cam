"""Single-frame development regression tests. Run with python -B tests/jtl_single_iq.py."""
from contextlib import nullcontext
import csv
from pathlib import Path
import re
import struct
import sys
import tempfile
import types
import unittest
from unittest.mock import patch

import cv2
import numpy as np
import tifffile

ROOT = Path(__file__).resolve().parents[1]
SAMPLES = ROOT / "build/device/6s"
sys.path.insert(0, str(ROOT / "mobile-jtl/jtl"))
sys.modules["ort_mobile"] = types.ModuleType("ort_mobile")
import capture
import engine
import fast_preview
import linear_dng
import sensor


def running():
    return False


def opcodes(shape, gains=(2., 3., 5., 6.)):
    data = bytearray(struct.pack(">I", 4))
    for (r, c), value in zip(np.ndindex(2, 2), gains):
        grid = np.atleast_2d(value).astype(">f4")
        payload = struct.pack(">10I4dI", r, c, *shape, 0, 1, 2, 2, *grid.shape,
                              1., 1., 0., 0., 1) + grid.tobytes()
        data.extend(struct.pack(">4I", 9, 0x01030000, 0, len(payload)) + payload)
    return bytes(data)


def reader(path, plane, pat=None, top=0, left=0):
    h, w = plane.shape
    if pat is None:
        pat = np.array([[0, 1], [3, 2]])
    sizes = types.SimpleNamespace(height=h, width=w, iheight=h, iwidth=w,
                                  left_margin=left, top_margin=top, pixel_aspect=1., flip=0)
    return types.SimpleNamespace(
        path=path, sizes=sizes, raw_pattern=pat, raw_image_visible=plane, color_desc=b'RGBG',
        raw_color=lambda y,x: pat[(y-top)%2,(x-left)%2], visible_crop=(left,top,w,h),
        black_level_per_channel=[63,64,63,64], white_level=1023,
        camera_white_level_per_channel=None, camera_whitebalance=[1.,1.,1.,1.],
        color_matrix=np.eye(3, dtype='f'))


def write_bayer(path, frame, black=None, maps=None, dims=(2,2), sub=False, extras=()):
    tags = [(50706, 'B', 4, (1,4,0,0), False), (50713, 'H', 2, dims, False), *extras]
    if black is not None:
        tags.append((50714, *black, False))
    if maps is not None:
        tags.append((51009, 7, len(maps), maps, False))
    with tifffile.TiffWriter(path) as t:
        if sub:
            t.write(np.zeros((8,8), 'u1'), subifds=1, subfiletype=1)
        t.write(frame, photometric=32803, extratags=tags)


class SingleFrame(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.path = Path(temp.name)/'test.dng'
        self.plane = np.full((96,128), 100, 'u2')
        self.raw = reader(self.path, self.plane)
        self.rng = np.random.default_rng(885)

    def test_rational_active_area_subifd_expanded_and_both_greens(self):
        p = self.path
        values = (1023,16, 64,1, 257,4, 509,8)
        write_bayer(p, self.plane, ('2I',4,values), sub=True,
                    extras=[(50829,'I',4,(1,1,96,128),False)])
        raw = reader(p.with_name('expanded.dng'), self.plane[2:,1:], top=2, left=1)
        raw.metadata_path = p
        pat = np.array([[1,2],[0,3]])
        black, _, _ = sensor.bayer_metadata(raw, pat)
        np.testing.assert_array_equal(black[pat], [[64.25,63.625],[63.9375,64.]])
        write_bayer(p, self.plane, ('f',4,(63.9375,64,64.25,63.9375)))
        raw = reader(p, self.plane, np.array([[0,1],[1,2]]))
        def demosaic(a, *args, **kw):
            expected = np.array([[63.9375,64],[64.25,63.9375]])
            np.testing.assert_allclose(a[:2,:2]**2.2, (100-expected)/(1023-expected), rtol=1e-6)
            return np.ones((*a.shape,3),'f')
        sensor.read(raw, False, running, demosaicer=demosaic)

    def test_bad_black_does_not_disable_gain_and_falls_back(self):
        for black,dims in [(None,(2,2)), (('2I',4,(1,0,1,1,1,1,1,1)),(2,2)),
                           (('f',4,(63,64,np.nan,63)),(2,2)), (('H',4,(63,64,64,1023)),(2,2)),
                           (('H',4,(63,64,64,63)),(4,1))]:
            write_bayer(self.path, self.plane, black, opcodes(self.plane.shape), dims)
            exact, maps, _ = sensor.bayer_metadata(self.raw, self.raw.raw_pattern)
            self.assertIsNone(exact)
            self.assertEqual(len(maps), 4)
            cal = capture.Calibration.resolve(self.raw, self.plane, self.raw.raw_pattern, exact)
            np.testing.assert_array_equal(cal.black, [63,64,63,64])
        del self.raw.black_level_per_channel
        self.raw.black_level = 61
        cal = capture.Calibration.resolve(self.raw, self.plane, self.raw.raw_pattern)
        np.testing.assert_array_equal(cal.black, [61]*4)
        write_bayer(self.path, self.plane, ('2I',1,(255,4)), dims=(1,1))
        np.testing.assert_array_equal(sensor.bayer_metadata(self.raw,self.raw.raw_pattern)[0], [63.75]*4)

    def test_signed_filter_and_noise_profile_veto(self):
        a = self.rng.normal(64,2,(512,512)).round().astype('u2')
        a[:,320:] = self.rng.integers(250,1023,(512,192),dtype='u2')
        original = a.copy()
        raw = reader(self.path,a)
        seen = []
        clean = capture.clean_shadow
        def observe(x, noise, span):
            self.assertTrue((x<0).any())
            self.assertLess(abs(noise[0]**.5-2),.25)
            clean(x,noise,span)
            self.assertTrue((x<0).any())
        def demosaic(x,*args,**kwargs):
            self.assertTrue((x>=0).all())
            seen.append(x.copy())
            return np.repeat(x[...,None],3,axis=2)
        for profile in ([], [(51041,'d',6,(.006,1.08)*3,False)]):
            write_bayer(self.path,a,('H',4,(64,)*4),extras=profile)
            with patch.object(capture,'clean_shadow',side_effect=observe) as fn:
                sensor.read(raw,False,running,demosaicer=demosaic)
                self.assertEqual(fn.call_count,4)
        np.testing.assert_array_equal(a,original)
        np.testing.assert_array_equal(*seen)
        dn = seen[0]**2.2*959
        before = np.maximum(a.astype('f')-64,0)
        self.assertLess(dn[:,:300].mean(),.45*before[:,:300].mean())
        np.testing.assert_allclose(dn[:,320:],before[:,320:],atol=.0003)
        self.assertIsNone(capture.shadow_noise(a[:,320:],np.full((2,2),64),959.))

    def test_gain_after_demosaic_and_once_in_preview_and_full(self):
        a = np.full((1152,1536), 160,'u2')
        raw = reader(self.path,a)
        write_bayer(self.path,a,('H',4,(64,)*4),opcodes(a.shape))
        def demosaic(x,*args,**kw):
            np.testing.assert_allclose(x**2.2,96/959,rtol=1e-6)
            return np.full((*x.shape,3),.12,'f')
        with patch.object(engine.raw_core,'Reader',return_value=nullcontext(raw)), \
             patch.object(fast_preview,'preview_bayer',side_effect=demosaic), \
             patch.object(engine.texture,'source_iso',return_value=100):
            first = fast_preview.first_look(self.path)
        self.assertEqual(first.preview_master.shape, (384,512,3))
        raw.visible_crop = (1,3,127,91)
        raw.sizes.flip = 6
        full = sensor.read(raw,False,running,demosaicer=demosaic)
        self.assertEqual(full.shape,(127,91,3))
        for x in (first.preview_master, full):
            np.testing.assert_allclose(x, np.broadcast_to([.24,.48,.72], x.shape),rtol=1e-6)

    def test_gainmap_geometry_and_malformed_lists(self):
        shape = self.plane.shape
        grid = [[1,2],[3,4]]
        valid = opcodes(shape,[grid]*4)
        maps = sensor.parse_shading(valid,shape)
        a = np.ones((7,9,3),'f')
        sensor.apply_shading(a,maps,sensor.GRBG,shape,5,13,running)
        y,x = np.mgrid[13:20,5:14]
        np.testing.assert_allclose(a[...,0], 1+(x+.5)/128+2*(y+.5)/96,rtol=1e-6)
        for bad in [valid[:-1],valid+b'0',b'',b'\xff'*4+valid[4:],opcodes(shape,[1,1,-1,1]),
                    opcodes(shape,[1,np.nan,1,1]),opcodes(shape[::-1]),valid[:16]+b'\xff'*4+valid[20:],
                    valid[:4]+valid[4:112]*4,b'0'*(sensor.MAX_OPCODES+1)]:
            self.assertEqual(sensor.parse_shading(bad,shape),{})

    def test_no_extra_linear_or_raster_gain(self):
        raster = np.full((96,128,3),1000,'u2')
        data = opcodes(raster.shape[:2], [2]*4)
        private = b'JCam\0N7Lens\x01'+bytes([0,1,1,2])+data
        tags = [(50706,'B',4,(1,4,0,0),False),(50740,7,len(private),private,False),
                (51009,7,len(data),data,False)]
        with patch.object(sensor,'read',side_effect=AssertionError("unexpected Bayer path")):
            tifffile.imwrite(self.path,raster,photometric=34892,planarconfig='contig',extratags=tags)
            with patch.object(linear_dng,'working_matrix',return_value=(np.eye(3,dtype='f'),np.ones(3))):
                x,_ = engine.pixels(self.path,False)
                np.testing.assert_allclose(x,2000/65535,rtol=1e-6)
            for kind in ('.tif','.png','.jpg'):
                p = self.path.with_suffix(kind)
                if kind=='.tif':
                    tifffile.imwrite(p,raster,photometric='rgb',extratags=tags)
                else:
                    cv2.imwrite(str(p),np.full(raster.shape,80,'u1'))
                x,_ = engine.pixels(p,False)
                np.testing.assert_array_equal(x,1000 if kind=='.tif' else 80)

    def test_linear_signed_shadow_chroma_before_gain(self):
        # Opposite realizations give an exactly zero-mean signed noise field.
        noise = self.rng.normal(0,120,(96,64,3)).round().astype('i')
        noise[10,10] = [30,-18,10]
        dn = np.concatenate((noise,-noise),axis=1)
        dn[64:] = self.rng.integers(1200,2600,dn[64:].shape)
        dn[32,20] = [-8192,-2,-100]
        # Force the restored rectangle to cover the shadow samples too.
        dn[0,0] = dn[-1,-1] = 57343
        raster = (8192+dn).astype('u2')
        wb = np.array([2,1,1.25],'f')
        gain = np.array([1.5,2,2.5],'f')
        private = (b'JCam\0N7Lens\x01'+bytes([0,1,1,2])
                   + opcodes(dn.shape[:2],[1.5,1.75,2.25,2.5]))
        tags = [(50706,'B',4,(1,4,0,0),False), (50740,7,len(private),private,False),
                (50714,'I',3,(8192,)*3,False), (50717,'I',3,(65535,)*3,False)]
        for compression in (None,'deflate'):
            tifffile.imwrite(self.path,raster,photometric=34892,planarconfig='contig',
                             compression=compression,rowsperstrip=16,extratags=tags)
            with self.subTest(compression=compression), \
                 patch.object(linear_dng,'working_matrix',return_value=(np.diag(wb),wb)), \
                 patch.object(capture,'clean_shadow',side_effect=AssertionError('Bayer filter')), \
                 np.errstate(invalid='raise',divide='raise',over='raise'):
                full,_ = linear_dng.read(self.path,None,running)
                preview,_ = linear_dng.read(self.path,64,running)
                self.assertTrue(np.isfinite(full).all())
                np.testing.assert_allclose(preview,cv2.resize(full,(64,48),interpolation=cv2.INTER_AREA),
                                           rtol=2e-6,atol=1e-9)
                corrected = full/gain*57343
                np.testing.assert_allclose(corrected[10,10],(60-36+12.5)/4,atol=1e-5)
                np.testing.assert_allclose(corrected[1:32,:64],-corrected[1:32,64:],atol=1e-5)
                before = dn[1:32]*wb
                after = corrected[1:32]
                self.assertLess(np.std(after[...,0]-after[...,2]),.92*np.std(before[...,0]-before[...,2]))
                np.testing.assert_allclose(after@[1,2,1],before@[1,2,1],atol=.001)
                np.testing.assert_allclose(corrected[32,20],dn[32,20]*wb,rtol=1e-6)
                np.testing.assert_allclose(corrected[64:-1],dn[64:-1]*wb,rtol=1e-6)
                np.testing.assert_allclose(full[0,0],[4,4,4],rtol=1e-6)

    @patch.object(linear_dng, 'RECOVERY_CORE', 48)
    @patch.object(linear_dng, 'RECOVERY_CONTEXT', 16)
    def test_linear_highlight_shading_in_full_and_preview(self):
        raster = np.full((104,136,3), 1000, 'u2')
        crop = raster[4:-4,4:-4]
        crop[32:80,48:96] = 10000  # Unsupported core spans four recovery tiles.
        crop[72:74,110:112] = [10000,4000,2400]  # Green and blue survive.
        crop[:32,:40] = [4500,9000,3600]
        crop[:32,88:] = [4500,9000,7200]
        crop[16:18,20:22] = crop[16:18,108:110] = 10000

        # After WB the two donor fields are (.9,.9,.45) and (.9,.9,.9).
        # Both support colour recovery, even when the estimated tint is zero.
        neutral = np.array([.5,1.,.8])
        matrix = neutral[:,None] * linear_dng.XYZ_SRGB
        private = (b'JCam\0N7Lens\x01' + bytes([0,1,1,2])
                   + opcodes(raster.shape[:2], [1.5,1.75,2.25,2.5]))
        tags = [(50706,'B',4,(1,4,0,0),False), (50740,7,len(private),private,False),
                (50717,'I',3,(10000,)*3,False), (50719,'I',2,(4,4),False),
                (50720,'I',2,(128,96),False), (50721,'d',9,matrix.ravel(),False),
                (50728,'d',3,neutral,False)]

        def proposal(rgb,*args):
            rgb[:] = 3.

        for compression in (None, 'deflate'):
            tifffile.imwrite(self.path,raster,photometric=34892,planarconfig='contig',
                             compression=compression,rowsperstrip=16,extratags=tags)
            for edge, step in ((None,1), (64,2)):
                with self.subTest(compression=compression, edge=edge), \
                     patch.object(capture.highlights,'recover_bayer',side_effect=proposal):
                    info = {}
                    image,_ = linear_dng.read(self.path,edge,running,info=info)
                    self.assertEqual(image.shape,(96//step,128//step,3))
                    for y,x,expected in ((64,72,[4.,4.,4.]), (72,110,[4.5,.8,.75]),
                                         (16,20,[3.75,5.,3.125]), (16,108,[3.,4.,5.])):
                        np.testing.assert_allclose(image[y//step,x//step],expected,rtol=2e-6)
                        self.assertEqual(info['clipping'][y,x],255)

    def test_chroma_guard_and_preview_cache_version(self):
        rgb = self.rng.uniform(.02,1,(128,80,3)).astype('f')
        rgb[:20] = [0.0003,0.0001,0.0004]
        before = rgb.copy()
        capture.shadow_chroma(rgb,.002,running)
        np.testing.assert_allclose(np.ptp(rgb[:20],axis=-1),0,atol=1e-10)
        np.testing.assert_array_equal(rgb[20:],before[20:])
        cache = self.path.with_suffix('.npz')
        np.savez(cache,proxy=rgb,master=rgb,clipping=np.empty(0),crop=[0,128,0,80],scale=1,iso=100)
        self.assertIsNone(fast_preview.read_cached(self.path,cache))

    def test_no_highlight_spill_neutral_after_unequal_gains(self):
        a = self.plane
        a[4,4] = 1023
        a[6:8,6:8] = 1023
        a[10:12,10:12] = 1022
        a[14,15] = 1023
        write_bayer(self.path,a,('H',4,(64,)*4),opcodes(a.shape))
        def demo(*args,**kw):
            return np.full((*a.shape,3),.25,'f')
        def proposal(rgb,*args):
            rgb[:] = 3.
        with patch.object(capture.highlights,'recover_bayer',side_effect=proposal) as native:
            result = sensor.read(self.raw,False,running,demosaicer=demo)
            native.assert_called_once()
        expected = np.broadcast_to([.5,1.,1.5],result.shape).copy()
        expected[4:6,4:6,0] = 6.
        expected[6:8,6:8] = 4.
        np.testing.assert_array_equal(result,expected)
        self.assertRaises(InterruptedError,sensor.read,self.raw,False,lambda:True,demosaicer=demo)

    def test_periodic_verification_and_bypass(self):
        h,w = 3000,512
        phase = 2*np.pi*780*np.arange(h)/h
        a = self.rng.normal(0,.7,(h,w)).astype('f')
        band = a + np.cos(phase)[:,None].astype('f')
        black = np.zeros((2,2),'f')
        fit = capture.periodic_rows(band,black)
        self.assertEqual(np.abs(np.fft.rfft(fit)).argmax(),780)
        self.assertLess((band.mean(1)-fit).std(),.06)
        mismatch = band.copy()
        mismatch[:,w//2:] = -mismatch[:,w//2:]
        other = band.copy()
        other[:,w//2:] = np.sin(phase[:,None]*.8)
        texture = band.copy()
        texture[:,w//2:] += 20
        for x in (a,mismatch,other,band+20,texture):
            self.assertIsNone(capture.periodic_rows(x,black))

    @unittest.skipUnless((SAMPLES/'bands.csv').exists(), "local 6R/6S archive unavailable")
    def test_all_archived_frames(self):
        hits = total = 0
        with (SAMPLES/'bands.csv').open() as stream:
            for item in csv.DictReader(stream):
                folder = SAMPLES/item['path'].replace('\\','/')
                n = item['n']
                meta = (folder/('result'+n)).read_text(encoding='utf8')
                w,h = map(int,re.search(r'width=(\d+) height=(\d+)',meta).groups())
                tag = re.search(r'^android.sensor.dynamicBlackLevel=(.*)$',meta,re.M)
                black = np.full((2,2),64,'f')
                if tag and len(tag[1].split())==4:
                    black = np.array(tag[1].split(),'f').reshape(2,2)
                frame = np.memmap(folder/('frame'+n),'<u2',mode='r',shape=(h,w))
                fit = capture.periodic_rows(frame,black)
                total += 1
                self.assertEqual(fit is not None,item['status']=='correct',item)
                if fit is not None:
                    hits += 1
                    self.assertEqual(np.abs(np.fft.rfft(fit)).argmax(),780)
                    rows = frame[:,w//2:].mean(1,dtype='f')[:,None]-black.mean()
                    def rms(x):
                        return (x-cv2.blur(x,(1,33))).std()
                    self.assertLess(rms(rows-fit[:,None]),.65*rms(rows))
        self.assertEqual((hits,total),(5,487))


if __name__ == '__main__':
    unittest.main(verbosity=2)
