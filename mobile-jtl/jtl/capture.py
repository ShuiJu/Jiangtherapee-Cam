"""Sensor-domain evidence. All calibration and validity decisions precede rendering."""
from dataclasses import dataclass

import cv2
import numpy as np

import highlights
import os
import ctypes as ct
from pathlib import Path

def _native():
    lib_dir = os.environ.get("JTL_LIB")
    if not lib_dir or not (Path(lib_dir)/"libjtlrange.so").is_file():
        return None
    lib = ct.CDLL(str(Path(lib_dir)/"libjtlrange.so"))
    I, F, P = ct.c_int, ct.c_float, ct.c_void_p
    lib.jtl_model.argtypes = [P,P,I,F]
    lib.jtl_look.argtypes = [P,P,P,I,I,I,I,I,I,F]
    lib.jtl_phase.argtypes = [P,I,I,I,F,F,P,I]
    lib.jtl_model.restype = lib.jtl_look.restype = lib.jtl_phase.restype = None
    return lib

native = _native()


def smoothstep(x):
    x = np.clip(x, 0., 1.)
    return x * x * (3 - 2 * x)


def loss(level):
    # A narrow feather in measured (black-subtracted) units, never display RGB.
    return np.rint(255 * smoothstep((level - .970) / .025)).astype('u1')


def periodic_rows(plane, black):
    """Return a signed row offset in DN, or None. Fit left, verify right."""
    h, w = plane.shape
    if h < 128 or w < 128:
        return None
    small = cv2.resize(plane, (w//32, h//32), interpolation=cv2.INTER_AREA)
    mean, std = cv2.meanStdDev(small)
    if abs(mean.item() - black.mean()) > 2 or std.item() > 1.2:
        return None

    rows = np.empty((4, h), 'f')
    for i in range(4):
        block = plane[:, i*w//4:(i+1)*w//4]
        rows[i] = cv2.reduce(block, 1, cv2.REDUCE_AVG, dtype=cv2.CV_32F)[:, 0]
    rows[:, ::2] -= black[0].mean()
    rows[:, 1::2] -= black[1].mean()
    spectrum = np.fft.rfft(rows - cv2.blur(rows, (33, 1)), axis=1) * (2/h)
    train = spectrum[:2].mean(axis=0)
    # Exclude the low-frequency scene and the alternating CFA rows.
    band = slice(h//10, h//2-24)
    k = band.start + np.abs(train[band]).argmax()
    c = train[k]
    if abs(c) <= max(.25, 15*np.median(np.abs(train[8:]))):
        return None
    peaks = spectrum[:, k]
    if (np.any(np.abs(spectrum[:, band]).argmax(axis=1) + band.start != k)
            or np.max(np.abs(np.angle(peaks * c.conjugate()))) >= .25
            or np.min(np.abs(peaks)) <= .65*np.max(np.abs(peaks))):
        return None
    # Refit without the high-pass response. Never subtract general row means.
    coefficient = np.fft.rfft(rows[:2].mean(axis=0))[k] * (2/h)
    return (np.exp(2j*np.pi*k*np.arange(h)/h)*coefficient).real.astype('f')


def shadow_noise(plane, black, span):
    """Estimate variance = read variance + slope * signal in sensor DN.

    No NoiseProfile input: even finite, positive Camera2 coefficients can
    overstate read noise by hundreds of times. Same-phase horizontal pairs
    cancel fixed row offsets. Pool medians of dark tiles to reject edges.
    """
    h, w = plane.shape
    if min(h, w) < 32:
        return None
    y = np.linspace(0, h//2-16, min(12, h//32), dtype=int)[:, None] + np.arange(16)
    x = np.linspace(0, w//2-16, min(16, w//32), dtype=int)[:, None] + np.arange(16)
    tiles = []
    for r, c in np.ndindex(2, 2):
        pixels = plane[r::2,c::2][y.ravel()[:, None], x.ravel()]
        tiles.append(pixels.reshape(len(y),16,len(x),16).swapaxes(1,2).reshape(-1,16,16)
                     .astype('f') - black[r,c])
    tiles = np.concatenate(tiles)
    level = tiles.mean(axis=(1,2))
    dark = np.abs(level) < span*.06
    if dark.sum() < 4:
        return None
    level = level[dark]
    diff = tiles[dark,:,::2] - tiles[dark,:,1::2]
    variance = .5 * np.mean(diff*diff, axis=(1,2))
    # Estimate shot noise only if distinct signal levels support a fit.
    order = level.argsort()
    n = max(1, len(order)//4)
    low, high = order[:n], order[-n:]
    delta = np.median(level[high]) - np.median(level[low])
    slope = 0.
    if delta > span*.002:
        slope = np.clip((np.median(variance[high]) - np.median(variance[low])) / delta,
                        0., span*.01)
    read = np.median(variance - slope*np.maximum(level, 0))
    if not np.isfinite(read) or read <= 0 or read > (span*.03)**2:
        return None
    return float(read), float(slope)


def clean_shadow(x, noise, span):
    """5x5 same-phase local Wiener filter. x is signed, in DN."""
    read, slope = noise
    mean = cv2.blur(x, (5,5))
    variance = cv2.sqrBoxFilter(x, cv2.CV_32F, (5,5))
    variance -= mean*mean
    np.maximum(variance, 1.e-6, out=variance)
    weight = np.maximum(mean, 0)
    weight *= slope
    weight += read
    weight *= .96
    weight /= variance
    np.minimum(weight, 1., out=weight)
    # Fade out over 4–8% of the sensor range. Preserve bright samples
    # exactly, including isolated lights inside an otherwise dark window.
    weight *= np.clip(2 - np.maximum(mean, x) * (25/span), 0., 1.)
    x += weight * (mean-x)


def shadow_chroma(camera, sigma, cancelled, *, wb=None):
    """Suppress unreliable colour before lens gain. With wb, input is signed camera RGB."""
    if sigma <= 0:
        return
    for top in range(0, len(camera), 128):
        if cancelled():
            raise InterruptedError('已取消')
        rows = camera[top:top+128]
        r, g, b = cv2.split(rows)
        if wb is None:
            peak = cv2.max(cv2.max(r, g), b)
        else:
            # Gate both tails equally. An all-negative sample can still have
            # significant signal, and a one-sided gate biases the black point.
            peak = cv2.max(cv2.max(abs(r), abs(g)), abs(b))
        # Fade out between 0.5 and 1.5 sigma. Even with a noisy estimate,
        # leave pixels above 1.5% of sensor white strictly unchanged.
        weight = np.clip(1.5 - peak/min(sigma, .01), 0, 1)
        if not weight.any():
            continue
        if wb is None:
            # Bayer demosaicing clamps at zero. Favour the lower estimate.
            rb = (r+b)*.5
            neutral = .5*(cv2.min(g, rb) + .5*(g+rb))
            for channel in (r, g, b):
                channel += weight*(neutral-channel)
        else:
            # Preserve the signed, green-weighted WB intensity at each pixel.
            neutral = .25*(r*wb[0] + 2*g + b*wb[2])
            for channel, gain in zip((r, g, b), wb):
                channel += weight*(neutral/gain-channel)
        cv2.merge((r, g, b), rows)


@dataclass(frozen=True)
class Calibration:
    black: np.ndarray
    reference: np.ndarray
    ceiling: np.ndarray
    nominal_maximum: int

    @classmethod
    def resolve(cls, raw, plane, pattern, black=None):
        if black is None:
            black = getattr(raw, 'black_level_per_channel', None)
            if black is None:
                black = raw.black_level
        black = np.broadcast_to(np.asarray(black, 'f'), (4,))
        maximum = raw.white_level
        levels = raw.camera_white_level_per_channel
        ref = np.asarray([maximum]*4 if levels is None else levels, 'f')
        ref = np.where(ref>0,ref,maximum).astype('f')
        if np.any(~np.isfinite(ref)) or np.any(~np.isfinite(black)) or np.any(ref <= black):
            raise ValueError('Invalid black/white calibration')
        ceiling = ref.copy()
        # Promote a lower reference only when a population accumulates at
        # the independent code ceiling. A single hot pixel cannot promote it.
        for y, x in np.ndindex(2, 2):
            i = pattern[y,x]
            if maximum <= ref[i]:
                continue
            sites = plane[y::2,x::2]
            limit = max(16, sites.size // 200000)
            if np.count_nonzero(sites >= maximum - 1) >= limit:
                ceiling[i] = maximum
        return cls(black, ref, ceiling, maximum)

    def channel_bounds(self, wb):
        return np.asarray(wb, 'f') * (self.ceiling-self.black)/(self.reference-self.black)

    def evidence(self, plane, pattern, top, left, height, width, cancelled, strict=False):
        # Track R, G1, G2, B independently, on the sensor's original lattice.
        if min(height,width)<2:
            raise ValueError("Invalid CFA crop")
        h, w = (height + 1)//2, (width + 1)//2
        result = np.empty((h,w,4), 'u1')
        for y,x in np.ndindex(2,2):
            i = pattern[(top+y)%2,(left+x)%2]
            values = plane[top+y:top+height:2,left+x:left+width:2]
            if strict:
                if cancelled(): raise InterruptedError("Cancelled")
                dest = result[:values.shape[0], :values.shape[1], 2*y+x]
                np.greater_equal(values, self.ceiling[i], out=dest)
                dest *= 255
            elif native and values.dtype == np.uint16 and values.strides[1] == 4:
                if cancelled(): raise InterruptedError("Cancelled")
                native.jtl_phase(values.ctypes.data, values.strides[0]//2, *values.shape,
                                 self.black[i], self.ceiling[i], result.ctypes.data+2*y+x, w*4)
            else:
                self._phase(values, i, result[...,2*y+x], cancelled)
            if values.shape[0] < h:
                result[-1,:,2*y+x] = result[-2,:,2*y+x]
            if values.shape[1] < w:
                result[:,-1,2*y+x] = result[:,-2,2*y+x]
        p = np.roll(pattern,(-top%2,-left%2),axis=(0,1)).ravel()
        rgb = np.array([0,1,2,1])[p]
        return result[..., np.argsort(rgb,kind='stable')]

    def _phase(self,values,i,out,cancelled):
        for row in range(0,len(values),256):
            if cancelled():
                raise InterruptedError('已取消')
            strip = values[row:row+256]
            out[row:row+len(strip),:strip.shape[1]] = loss(
                (strip-self.black[i])/(self.ceiling[i]-self.black[i]))


def channel_loss(sites):
    if sites.shape[2] == 3:
        return sites
    # Keep the remaining green anchor if either phase is still reliable.
    return np.stack((sites[...,0],np.minimum(sites[...,1],sites[...,2]),sites[...,3]),axis=2)


def recover_clipped(camera, bounds, sites, cancelled):
    """Constrain the native Bayer proposal to censored channels in each CFA cell."""
    if not sites.any():
        return None, None
    loss = channel_loss(sites)
    height, width = camera.shape[:2]
    h, w = loss.shape[:2]
    if (h, w) != ((height+1)//2, (width+1)//2):
        raise ValueError("Evidence and image coordinates disagree")
    if cancelled():
        raise InterruptedError('已取消')
    white = np.ascontiguousarray(bounds[:3], 'f')
    missing = loss.max(axis=2)
    full = loss.min(axis=2)
    # A bilinearly upsampled loss mask would change valid neighbouring cells.
    # A surviving green phase is still an anchor. Preserve it bit for bit.
    proposal = None
    if np.any(missing > full):
        proposal = camera.copy()
        highlights.recover_bayer(proposal, white, white*65535, cancelled)
    for y, x in np.ndindex(2, 2):
        if cancelled():
            raise InterruptedError('已取消')
        dest = camera[y::2, x::2]
        sy, sx = dest.shape[:2]
        if proposal is not None:
            np.copyto(dest, proposal[y::2, x::2], where=loss[:sy,:sx] != 0)
        dest[full[:sy,:sx] != 0] = white.max()
    def expand(mask):
        return cv2.resize(mask, (w*2, h*2), interpolation=cv2.INTER_NEAREST)[:height,:width]
    return expand(missing), expand(full) if full.any() else None


def _nearby_colour(camera, losses, bounds):
    """Local chromaticity estimates from bright, measured, non-edge donors.

    No propagation through a chain of invented pixels. Bounded kernel support
    makes the result independent of the output tile partition.
    """
    peak = np.max(camera / bounds, axis=2)
    valid = np.max(losses,axis=2)==0
    donors = cv2.erode(valid.astype('u1'),np.ones((3,3),'u1'))
    weight = donors * smoothstep((peak-.62)/.28)
    # Signed shadow noise can cancel a positive channel in the denominator.
    # Bound donor chromaticities without changing the measured RGB anchors.
    ratio = np.maximum(camera, 0)
    ratio /= np.maximum(ratio.mean(axis=2,keepdims=True),1e-6)
    # Exclude abrupt hue discontinuities; deep unsupported cores fade to grey.
    local = cv2.blur(ratio,(3,3))
    weight *= 1-smoothstep((np.max(np.abs(ratio-local),axis=2)-.04)/.14)
    def mean(v):
        return cv2.GaussianBlur(v,(25,25),4.)
    support = mean(weight)
    color = mean((ratio-1)*weight[...,None]) / np.maximum(support[...,None],1e-6)
    confidence = smoothstep(support/.18)
    return color*confidence[...,None], support


def reconstruct(camera, bounds, evidence, cancelled, *, neutral_out=None):
    """Return a map of chroma uncertainty and update camera RGB in place.

    The native solver proposes missing components. Measured components take
    precedence. A completely lost cell has no RGB anchor, even if BayerNet
    returned a value just below a clipping threshold. If supplied, fill the
    image-sized neutral_out mask only for full loss with no measured donors.
    """
    bounds = np.ascontiguousarray(bounds[:3],dtype='f')
    if cancelled():
        raise InterruptedError('已取消')
    if neutral_out is not None:
        neutral_out.fill(False)
    losses = channel_loss(evidence)
    if not losses.any():
        return None
    height,width = camera.shape[:2]
    # Estimation requires ANY surviving anchor. New colour from a model
    # requires a COMPLETE measurement. These tests have opposite extrema.
    full = losses.min(axis=2)
    uncertain = losses.max(axis=2)
    half = losses.shape[:2] != camera.shape[:2]
    # The camera buffer also holds the original anchors. Only the native
    # proposal needs its own copy. No preview or display-domain quantities.
    proposed = camera.copy()
    if min(height,width) >= 32 and np.any(uncertain>full):
        # The Bayer solver expects nonnegative inputs. Signed anchors stay
        # in camera and take precedence outside the censored channels.
        np.maximum(proposed, 0, out=proposed)
        highlights.recover_bayer(proposed,bounds,bounds*65535,cancelled)
    if half:
        if losses.shape[:2] != ((height+1)//2,(width+1)//2):
            raise ValueError("Evidence and image coordinates disagree")
        uncertain = cv2.resize(uncertain,(losses.shape[1]*2,losses.shape[0]*2),
                               interpolation=cv2.INTER_LINEAR)[:height,:width]
    for start in range(0,height,192):
        if cancelled():
            raise InterruptedError('已取消')
        end=min(height,start+192)
        a,b=max(start-16,0),min(end+16,height)
        if half:
            part=losses[a//2:(b+1)//2]
            if not part.any():
                proposed[start:end]=camera[start:end]
                continue
            part=cv2.resize(part,(losses.shape[1]*2,len(part)*2),interpolation=cv2.INTER_LINEAR)[:b-a,:width]
        else:
            part=losses[a:b]
            if not part.any():
                proposed[start:end]=camera[start:end]
                continue
        src=camera[a:b]
        weights=part.astype('f')/255
        missing=weights.min(axis=2)
        # In the fully lost case no per-channel native prediction can be
        # trusted. Use the lower bound and coherent nearby measured colour.
        candidate=src+weights*(proposed[a:b]-src)
        core=slice(start-a,end-a)
        if missing.any():
            tint, support = _nearby_colour(src,part,bounds)
            if neutral_out is not None:
                # A measured grey donor also has zero tint. Test its support.
                neutral_out[start:end] = (missing[core] == 1) & (support[core] == 0)
            # Solve the minimum scene intensity compatible with the
            # censored measurements along the estimated colour direction.
            # With no support this is a neutral at max(bounds), independent
            # of any overshoot, undershoot or texture invented by a network.
            direction=np.maximum(1+tint,1e-4)
            intensity=np.max(bounds/direction,axis=2,keepdims=True)
            restored=direction*intensity
            alpha=missing[...,None]
            candidate=(1-alpha)*candidate+alpha*restored
        proposed[start:end]=candidate[core]
    camera[:]=proposed
    return uncertain

