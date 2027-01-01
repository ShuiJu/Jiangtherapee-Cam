"""Decode a DNG LinearRaw raster into ToLeica's linear sRGB working space."""

import math
import shutil
import tempfile

import cv2
import numpy as np
import tifffile

import capture
from lossless_jpeg import decode_rgb16
import sensor


RECOVERY_CONTEXT = 256
RECOVERY_CORE = 1536
DEVELOPED_MODELS = {'JCam JTL Linear sRGB', 'JCam ToLeica 65000 Linear sRGB',
                    'Prism RAW 65000 Linear sRGB'}
BRADFORD = np.array([[.8951, .2664, -.1614], [-.7502, 1.7135, .0367], [.0389, -.0685, 1.0296]])
D50 = np.array([.3457 / .3585, 1., (1 - .3457 - .3585) / .3585])
D65 = sensor.SRGB_XYZ.sum(axis=1)
XYZ_SRGB = np.linalg.inv(sensor.SRGB_XYZ)
ILLUMINANTS = {1: 5500, 2: 4200, 3: 2856, 4: 5500, 9: 5500, 10: 6500, 11: 7500,
               12: 6400, 13: 5000, 14: 4150, 15: 3450, 17: 2856, 18: 4874,
               19: 6774, 20: 5503, 21: 6504, 22: 7504, 23: 5003, 24: 3200}
# Robertson isotherms (Wyszecki and Stiles, Color Science, 2nd ed., p. 228).
ISOTHERMS = np.array([
    (0,.18006,.26352,-.24341), (10,.18066,.26589,-.25479), (20,.18133,.26846,-.26876),
    (30,.18208,.27119,-.28539), (40,.18293,.27407,-.30470), (50,.18388,.27709,-.32675),
    (60,.18494,.28021,-.35156), (70,.18611,.28342,-.37915), (80,.18740,.28668,-.40955),
    (90,.18880,.28997,-.44278), (100,.19032,.29326,-.47888), (125,.19462,.30141,-.58204),
    (150,.19962,.30921,-.70471), (175,.20525,.31647,-.84901), (200,.21142,.32312,-1.0182),
    (225,.21807,.32909,-1.2168), (250,.22511,.33439,-1.4512), (275,.23247,.33904,-1.7298),
    (300,.24010,.34308,-2.0637), (325,.24702,.34655,-2.4681), (350,.25591,.34951,-2.9641),
    (375,.26400,.35200,-3.5814), (400,.27218,.35407,-4.3633), (425,.28039,.35577,-5.3762),
    (450,.28863,.35714,-6.7262), (475,.29685,.35823,-8.5955), (500,.30505,.35907,-11.324),
    (525,.31320,.35968,-15.628), (550,.32129,.36011,-23.325),
    (575,.32931,.36038,-40.770), (600,.33724,.36051,-116.45),
])


def raw_page(doc):
    pending = list(doc.pages)
    if not pending or 50706 not in pending[0].tags:
        return None
    while pending:
        page = pending.pop(0)
        if page.photometric == 34892 and page.samplesperpixel in (1, 3) and not page.subfiletype & 1:
            return page
        if page.pages is not None:
            pending.extend(page.pages)
    return None


def is_linear(path):
    try:
        with tifffile.TiffFile(path) as doc:
            return raw_page(doc) is not None
    except tifffile.TiffFileError:
        return False


def values(tags, code, default=None):
    tag = tags.get(code)
    if tag is None:
        return None if default is None else np.atleast_1d(default)
    items = np.asarray(tag.value, dtype=np.float64).ravel()
    if int(tag.dtype) in (5, 10):
        if np.any(items[1::2] == 0):
            raise ValueError(f'Linear DNG: invalid rational value in tag {code}')
        items = items[::2] / items[1::2]
    if not np.isfinite(items).all():
        raise ValueError(f'Linear DNG: invalid value in tag {code}')
    return items


def adapt(source, destination):
    cone = BRADFORD @ source
    if np.any(cone <= 0):
        raise ValueError('Linear DNG: invalid white point')
    return np.linalg.solve(BRADFORD, ((BRADFORD @ destination) / cone)[:, None] * BRADFORD)


def temperature(xyz):
    denominator = xyz @ [1., 15., 3.]
    u, v = (xyz[:2] * [4., 6.]) / denominator
    mired, tu, tv, slope = ISOTHERMS.T
    distances = ((v - tv) - slope * (u - tu)) / np.hypot(1, slope)
    for index in range(1, len(distances)):
        if distances[index] <= 0 or index == len(distances) - 1:
            first, second = distances[index - 1:index + 1]
            weight = np.clip(first / (first - second), 0, 1) if first != second else 0
            return (1 - weight) * mired[index - 1] + weight * mired[index]


def placeholder(fm):
    if fm is None or fm.shape != (3, 3) or not np.isfinite(fm).all():
        return False
    sums = fm.sum(1)
    if np.any(sums <= .01):
        return False
    effective = XYZ_SRGB @ adapt(D50, D65) @ (fm * (D50/sums)[:, None])
    return np.max(np.abs(effective - np.eye(3))) < .05


def independent(cm):
    m = cm @ sensor.SRGB_XYZ
    sums = m.sum(1)
    if np.any(sums <= .01) or not np.isfinite(m).all():
        return False
    m = m/sums[:, None]
    return np.linalg.det(m) > 1e-4 and .08 < np.max(np.abs(m-np.eye(3))) < 8


def bayer_profile(tags):
    # LibRaw normally supplies the WB-normalized camera matrix. Rescue
    # existing files with the same false forward tag as legacy N7 DNGs.
    if 50964 not in tags or 50728 not in tags:
        return None
    try:
        for code in (50964,50965):
            if code in tags and not placeholder(values(tags,code).reshape(3,3)):
                return None
        if not independent(values(tags,50721).reshape(3,3)):
            return None
        matrix, wb = working_matrix(tags, apply_baseline=False)
        return matrix/wb[None,:]
    except (ValueError, AttributeError, TypeError, np.linalg.LinAlgError):
        return None


def working_matrix(tags, apply_baseline=True):
    def matrix(code):
        data = values(tags, code)
        return None if data is None else data.reshape(3, 3)

    analog = np.diag(np.broadcast_to(values(tags, 50727, [1, 1, 1]), (3,)))
    calibrate = getattr(tags.get(50931), 'value', '') == getattr(tags.get(50932), 'value', '')
    profiles = []
    for color, calibration, forward, illuminant in ((50721, 50723, 50964, 50778), (50722, 50724, 50965, 50779)):
        cm = matrix(color)
        if cm is not None:
            cc = matrix(calibration) if calibrate else None
            profiles.append((cm, np.eye(3) if cc is None else cc, matrix(forward),
                             ILLUMINANTS.get(int(values(tags, illuminant, 0)[0]))))
    if not profiles:
        raise ValueError('Linear DNG: missing camera color matrix')
    cm, cc, fm, t1 = profiles[0]
    neutral = values(tags, 50728)
    xy = values(tags, 50729)
    white = None if xy is None else np.array([xy[0], xy[1], 1 - xy.sum()]) / xy[1]
    if neutral is None and white is None:
        raise ValueError('Linear DNG: missing as-shot white balance')
    try:
        if len(profiles) == 2:
            cm2, cc2, fm2, t2 = profiles[1]
            if t1 and t2 and t1 != t2:
                m1, m2 = 1e6 / t1, 1e6 / t2
                mired = temperature(white) if white is not None else (m1 + m2) / 2
                for _ in range(40):
                    weight = float(np.clip((mired - m2) / (m1 - m2), 0, 1))
                    mixed_cm = weight * cm + (1 - weight) * cm2
                    mixed_cc = weight * cc + (1 - weight) * cc2
                    if neutral is None:
                        break
                    updated = temperature(np.linalg.solve(analog @ mixed_cc @ mixed_cm, neutral))
                    if abs(updated - mired) < 0.001:
                        break
                    mired = (mired + updated) / 2
                cm, cc = mixed_cm, mixed_cc
                fm = weight * fm + (1 - weight) * fm2 if fm is not None and fm2 is not None else None
        individual = analog @ cc
        camera_xyz = np.linalg.inv(individual @ cm)
        if neutral is None:
            neutral = individual @ cm @ white
        if neutral.shape != (3,) or np.any(neutral <= 0):
            raise ValueError('Linear DNG: invalid as-shot white balance')
        # Keep the green-channel scale, as in sensor.read and the N7 preview.
        if (fm is not None and all(placeholder(p[2]) for p in profiles)
                and independent(cm)):
            fm = None
        if fm is None:
            white = camera_xyz @ neutral
            transform = adapt(white / white[1], D65) @ camera_xyz * (neutral[1] / white[1])
        else:
            reference = np.linalg.inv(individual)
            fm = fm * (D50 / fm.sum(axis=1))[:, None]
            transform = adapt(D50, D65) @ fm @ ((neutral[1] / (reference @ neutral))[:, None] * reference)
        baseline = float(values(tags, 50730, 0)[0]) if apply_baseline else 0.
        result = (XYZ_SRGB @ transform * 2.0**baseline).astype('f')
        if not np.isfinite(result).all():
            raise ValueError('Linear DNG: invalid color or exposure calibration')
        return result, (neutral[1] / neutral).astype('f')
    except (np.linalg.LinAlgError, OverflowError) as error:
        raise ValueError('Linear DNG: invalid color or exposure calibration') from error


def geometry(page):
    active = values(page.tags, 50829, [0, 0, page.imagelength, page.imagewidth]).astype(int)
    top, left, bottom, right = active
    if not (0 <= top < bottom <= page.imagelength and 0 <= left < right <= page.imagewidth):
        raise ValueError('Linear DNG: invalid active area')
    origin = values(page.tags, 50719, [0, 0])
    size = values(page.tags, 50720, [right - left, bottom - top])
    x, y = np.rint(origin).astype(int)
    width, height = np.rint(size).astype(int)
    if not (0 <= x < x + width <= right - left and 0 <= y < y + height <= bottom - top):
        raise ValueError('Linear DNG: invalid default crop')
    return active, (top + y, left + x, height, width)


def normalization(page, active):
    top, left, bottom, right = active
    repeat = values(page.tags, 50713, [1, 1]).astype(int)
    black = values(page.tags, 50714, [0])
    if page.samplesperpixel == 1 and tuple(repeat) == (1,):
        # Some monochrome cameras write a scalar for the constant black level.
        repeat = (1, 1)
    if len(repeat) != 2 or min(repeat) < 1 or max(repeat) > max(page.shape[:2]):
        raise ValueError('Linear DNG: invalid black level repeat dimensions')
    channels = page.samplesperpixel
    if black.size in (1, channels):
        black = np.broadcast_to(black, (*repeat, channels))
    else:
        black = black.reshape(*repeat, channels)
    delta_x = values(page.tags, 50715, np.zeros(right - left))
    delta_y = values(page.tags, 50716, np.zeros(bottom - top))
    if len(delta_x) != right - left or len(delta_y) != bottom - top:
        raise ValueError('Linear DNG: invalid black level offsets')
    max_x = [delta_x[x::repeat[1]].max() for x in range(min(repeat[1], right - left))]
    max_y = [delta_y[y::repeat[0]].max() for y in range(min(repeat[0], bottom - top))]
    peak = (black[:len(max_y), :len(max_x)] + np.asarray(max_x)[None, :, None]
            + np.asarray(max_y)[:, None, None]).max(axis=(0, 1))
    span = values(page.tags, 50717, (1 << page.bitspersample) - 1) - peak
    if span.shape != (channels,) or np.any(span <= 0):
        raise ValueError('Linear DNG: invalid black or white level')
    table = values(page.tags, 50712)
    return black.astype('f'), delta_x.astype('f'), delta_y.astype('f'), (1 / span).astype('f'), table


def packed_rows(path, page, top, height):
    width = page.imagewidth
    channels = page.samplesperpixel
    bits = page.bitspersample
    stride = (width * channels * bits + 7) // 8
    if not 8 < bits < 16 or page.fillorder != 1:
        raise ValueError('Linear DNG: unsupported packed sample format')
    import ctypes as ct, os
    unpack=None
    if bits==10 and os.environ.get('JTL_APK') and os.environ.get('JTL_LIB') and not os.environ.get("JTL_SAFE"):
        import edge_sampling
        unpack=getattr(edge_sampling.native(),'jtl_unpack10',None)
        if unpack:
            unpack.argtypes=[ct.c_char_p,ct.c_size_t,ct.c_void_p,ct.c_size_t,ct.c_size_t,ct.c_size_t]
            unpack.restype=ct.c_int
    shifts = np.arange(width * channels, dtype=np.int32) * bits
    starts, shifts = shifts // 8, 24 - bits - shifts % 8
    end = top + height
    with path.open('rb') as stream:
        for index, (offset, length) in enumerate(zip(page.dataoffsets, page.databytecounts)):
            first = index * page.rowsperstrip
            last = min(first + page.rowsperstrip, page.imagelength)
            start, stop = max(top, first), min(end, last)
            if stop <= start:
                continue
            if length != (last - first) * stride:
                raise ValueError('Linear DNG: invalid packed strip length')
            stream.seek(offset + (start - first) * stride)
            for y in range(start, stop, 64):
                count = min(64, stop - y)
                data = stream.read(count * stride)
                if len(data) != count * stride:
                    raise ValueError('Linear DNG: incomplete packed strip')
                if unpack:
                    values10=np.empty((count,width,channels),np.uint16)
                    if unpack(data,len(data),values10.ctypes.data,values10.size,width*channels,count):
                        yield y,values10
                        continue
                rows = np.pad(np.frombuffer(data, np.uint8).reshape(count, stride), ((0, 0), (0, 2)))
                words = rows[:, starts].astype('uint32') << 16
                words |= rows[:, starts + 1].astype('uint32') << 8
                words |= rows[:, starts + 2]
                words >>= shifts.astype('uint32')
                words &= (1 << bits) - 1
                yield y, words.astype(np.uint16).reshape(count, width, channels)


def raster_rows(path, page, top, height):
    if page.is_memmappable:
        # SubIFD indexes are relative to their parent. Use the selected IFD's byte offset.
        dtype = page.dtype.newbyteorder(page.parent.byteorder)
        shape = (page.imagelength, page.imagewidth, page.samplesperpixel)
        image = np.memmap(path, mode='r', dtype=dtype, offset=page.dataoffsets[0], shape=shape)
        try:
            for y in range(top, top + height, 64):
                yield y, image[y:min(top + height, y + 64)]
        finally:
            del image
        return
    if page.compression == 1 and page.bitspersample not in (8, 16) and not page.is_tiled:
        yield from packed_rows(path, page, top, height)
        return
    software = page.parent.pages[0].tags.get(305)
    single_column = page.is_tiled and page.imagewidth <= page.tilewidth < page.imagewidth + 16
    if (page.compression == 7 and page.bitspersample == 16 and (not page.is_tiled or single_column)
            and page.planarconfig == 1 and page.samplesperpixel == 3
            and getattr(software, 'value', '') == 'JCam N7 V5'):
        rows = page.tilelength if single_column else page.rowsperstrip
        with path.open('rb') as stream:
            for index in range(top // rows, (top + height - 1) // rows + 1):
                y = index * rows
                length = page.databytecounts[index]
                stream.seek(page.dataoffsets[index])
                data = stream.read(length)
                if len(data) != length:
                    raise ValueError('Linear DNG: incomplete lossless JPEG strip')
                height = min(rows, page.imagelength - y)
                if single_column:
                    rgb = decode_rgb16(data, page.tilewidth, rows)[:height, :page.imagewidth]
                else:
                    rgb = decode_rgb16(data, page.imagewidth, height)
                if rgb.dtype != np.uint16 or rgb.shape != (min(rows, page.imagelength - y), page.imagewidth, 3):
                    raise ValueError('Linear DNG: invalid lossless JPEG strip layout')
                yield y, rgb
        return
    # Use the TIFF codecs for non-contiguous strips and tiles. A tile row is the largest
    # intermediate raster. Sort by IFD index, since file offset order can differ.
    slab = None
    row = 0
    try:
        for segment, (_, _, y, x, _), _ in page.segments(maxworkers=1, sort=False):
            if segment is None:
                raise ValueError('Linear DNG: missing strip or tile')
            if slab is not None and row != y:
                yield row, slab
                slab = None
            if slab is None:
                row = y
                slab = np.empty((min(len(segment[0]), page.imagelength - y), page.imagewidth,
                                 page.samplesperpixel), segment.dtype)
            columns = min(segment.shape[2], page.imagewidth - x)
            slab[:, x:x+columns] = segment[0, :len(slab), :columns]
        if slab is not None:
            yield row, slab
    except (KeyError, NotImplementedError) as error:
        raise ValueError(f'Linear DNG: unsupported compression ({page.compression.name})') from error


def oriented(image, orientation):
    if orientation in (5, 6, 7, 8):
        image = image.swapaxes(0, 1)
    if orientation in (3, 4, 7, 8):
        image = image[::-1]
    if orientation in (2, 3, 6, 7):
        image = image[:, ::-1]
    return image


def scratch_raster(shape, dtype):
    size = math.prod(shape) * np.dtype(dtype).itemsize
    if size <= 48 * 1024**2:
        return np.zeros(shape, dtype=dtype)
    if shutil.disk_usage(tempfile.gettempdir()).free < size + 32 * 1024**2:
        raise OSError("线性 DNG 解码暂存空间不足")
    with tempfile.TemporaryFile() as store:
        return np.memmap(store, dtype=dtype, mode='w+', shape=shape)


def float_raster(shape):
    return scratch_raster(shape, 'f')


def clipping_mask(shape, orientation, bounds, uncertainty):
    # Write through the inverse view to keep the final mask contiguous for
    # OpenCV without another full-resolution orientation copy.
    output = scratch_raster(shape[::-1] if orientation in (5, 6, 7, 8) else shape, 'u1')
    sensor_view = oriented(output, {6: 8, 8: 6}.get(orientation, orientation))
    y, x, bottom, right = bounds
    sensor_view[y:bottom, x:right] = uncertainty
    return output


def normalized_rows(path, page, rect, active, levels, cancelled):
    top, left, height, width = rect
    black, dx, dy, gain, table = levels
    x = np.arange(left, left + width) - active[1]
    black_x = black[:, x % black.shape[1]] + dx[x][None, :, None]
    filled = top
    for y, raster in raster_rows(path, page, top, height):
        start, end = max(y, top), min(y + len(raster), top + height)
        if start >= end:
            continue
        if start != filled:
            raise ValueError('Linear DNG: incomplete raster')
        for y0 in range(start, end, 64):
            if cancelled():
                raise InterruptedError('已取消')
            y1 = min(y0 + 64, end)
            rows = raster[y0-y:y1-y, left:left+width]
            if table is not None:
                rows = table[np.minimum(rows, len(table) - 1)]
            position = np.arange(y0, y1) - active[0]
            rgb = rows.astype('f')
            rgb -= black_x[position % black.shape[0]]
            rgb -= dy[position, None, None]
            rgb *= gain
            yield y0, rgb, rows
        filled = end
    if filled != top + height:
        raise ValueError('Linear DNG: incomplete raster')


def recover_region(path, page, rect, bounds, active, levels, wb, cancelled, camera=None, near=None,
                   *, neutral=None):
    top, left, height, width = rect
    first, start, last, stop = bounds
    restored = float_raster((last - first, stop - start, 3))
    # Use the same neighborhood for previews and exports. Large clipped areas
    # are processed in overlapping windows to bound the native scratch space.
    certainty = scratch_raster((last-first,stop-start), 'u1')
    for y in range(first, last, RECOVERY_CORE):
        for x in range(start, stop, RECOVERY_CORE):
            y1, x1 = min(y + RECOVERY_CORE, last), min(x + RECOVERY_CORE, stop)
            sy, sx = max(top, y - RECOVERY_CONTEXT), max(left, x - RECOVERY_CONTEXT)
            ey = min(top + height, y1 + RECOVERY_CONTEXT)
            ex = min(left + width, x1 + RECOVERY_CONTEXT)
            h, w = ey - sy, ex - sx
            if cancelled():
                raise InterruptedError("Cancelled")
            if camera is not None and not near[y-top:y1-top, x-left:x1-left].any():
                restored[y-first:y1-first, x-start:x1-start] = camera[y-top:y1-top, x-left:x1-left]
                continue
            patch = np.empty((max(32, h), max(32, w), 3), dtype='f')
            if camera is not None:
                np.multiply(camera[sy-top:ey-top, sx-left:ex-left], wb, out=patch[:h,:w])
            else:
                for offset, rgb, _ in normalized_rows(path, page, (sy, sx, h, w), active, levels, cancelled):
                    patch[offset-sy:offset-sy+len(rgb), :w] = rgb * wb
            patch[:h, w:] = patch[:h, w-1:w]
            patch[h:] = patch[h-1:h]
            mask = np.empty(patch.shape[:2], bool) if neutral is not None else None
            missing = capture.reconstruct(patch, wb, capture.loss(patch/wb), cancelled, neutral_out=mask)
            core = np.s_[y-sy:y1-sy, x-sx:x1-sx]
            if neutral is not None:
                neutral[y-top:y1-top, x-left:x1-left] = mask[core]
            if missing is not None:
                certainty[y-first:y1-first,x-start:x1-start] = missing[core]
            restored[y-first:y1-first, x-start:x1-start] = patch[core] / wb
    return restored, certainty


def render_rows(bands, output, rect, matrix, cancelled, progress=None, shade=None):
    top, _, height, width = rect
    th, tw = output.shape[:2]
    row_out = 0
    row_end = height / th
    for y, rgb in bands:
        if shade is not None:
            shade(y, rgb)
        sensor.to_working(rgb, matrix, None, cancelled, inplace=True)
        start = y - top
        if (th, tw) == (height, width):
            output[start:start+len(rgb)] = rgb
        else:
            # Integrate strips on one global area-resampling grid.
            slab = cv2.resize(rgb, (tw, len(rgb)), interpolation=cv2.INTER_AREA)
            for offset, row in enumerate(slab, start):
                if row_end <= offset + 1:
                    output[row_out] += (row_end - offset) * row
                    row_out += 1
                    old_end, row_end = row_end, (row_out + 1) * height / th
                    if row_out < th:
                        output[row_out] += (offset + 1 - old_end) * row
                else:
                    output[row_out] += row
        if progress:
            progress(start + len(rgb), height)
    if (th, tw) != (height, width):
        output *= th / height


def n7_shading(tags, shape):
    data = getattr(tags.get(50740), 'value', b'')
    marker = b'JCam\0N7Lens\x01'
    if not isinstance(data, bytes) or not data.startswith(marker):
        return {}, None
    start = len(marker)
    cfa = data[start:start+4]
    if sorted(cfa) != [0, 1, 1, 2]:
        return {}, None
    return sensor.parse_shading(data[start+4:], shape), np.frombuffer(cfa, 'u1').reshape(2, 2)


def shadow_sigma(path, page, rect, active, levels, cancelled, camera):
    """Estimate residual noise from at most 144 dark 16x16 camera RGB tiles."""
    top, left, height, width = rect
    if min(height, width) < 32:
        return 0.
    def indices(size):
        starts = np.linspace(0, size-16, min(12, size//16), dtype=int)
        return (starts[:, None] + np.arange(16)).ravel()

    y, x = indices(height), indices(width)
    if camera is not None:
        sample = camera[y[:, None], x]
    else:
        # Seek directly into mapped rasters and N7 JPEG strips. Other TIFF
        # codecs only support a sequential pass, even for a small rectangle.
        regions = [rect]
        if page.is_memmappable or (page.compression == 7 and not page.is_tiled
                and getattr(page.parent.pages[0].tags.get(305), 'value', '') == 'JCam N7 V5'):
            regions = [(top+i, left, 16, width) for i in y[::16]]
        sample = np.empty((len(y), len(x), 3), 'f')
        for region in regions:
            for offset, rgb, _ in normalized_rows(path, page, region, active, levels, cancelled):
                start = offset-top
                a, b = np.searchsorted(y, (start, start+len(rgb)))
                if a < b:
                    sample[a:b] = rgb[(y[a:b]-start)[:, None], x]
    tiles = sample.reshape(len(y)//16,16,len(x)//16,16,3).swapaxes(1,2).reshape(-1,16,16,3)
    dark = tiles[np.max(np.abs(tiles), axis=(1,2,3)) < .03]
    if len(dark) < 4:
        return 0.
    # A two-pixel mixed difference cancels smooth gradients and axis-aligned
    # edges. Four independent samples give twice the input standard deviation.
    diff = dark[:,2:] - dark[:,:-2]
    residual = diff[:,:,2:] - diff[:,:,:-2]
    mad = np.median(np.abs(residual), axis=(1,2,3))
    sigma = float(np.percentile(mad, 25)) / (2 * .67449)
    return sigma if 0 < sigma <= .01 else 0.


def read(path, edge, cancelled, progress=None, *, info=None):
    try:
        doc = tifffile.TiffFile(path)
    except tifffile.TiffFileError:
        return None
    with doc:
        page = raw_page(doc)
        if page is None:
            return None
        if page.planarconfig != 1 or page.dtype is None or page.dtype.kind != 'u' or not 8 <= page.bitspersample <= 16:
            raise ValueError('Linear DNG: unsupported RGB sample layout')
        tags = {**{t.code: t for t in doc.pages[0].tags.values()}, **{t.code: t for t in page.tags.values()}}
        orientation = int(values(tags, 274, 1)[0])
        active, rect = geometry(page)
        top, left, height, width = rect
        levels = normalization(page, active)
        scale = min(1., edge / max(width, height)) if edge else 1.
        tw, th = max(1, round(width * scale)), max(1, round(height * scale))
        output = float_raster((th, tw, 3))

        def source():
            return normalized_rows(path, page, rect, active, levels, cancelled)

        if page.samplesperpixel == 1:
            # A monochrome sensor has no channel balance or missing color to recover.
            baseline = float(values(tags, 50730, 0)[0])
            if not -127 < baseline < 127:
                raise ValueError('Linear DNG: invalid monochrome exposure calibration')
            gain = np.float32(2 ** baseline)
            bands = ((y, np.repeat(gray * gain, 3, axis=2)) for y, gray, _ in source())
            render_rows(bands, output, rect, np.eye(3, dtype=np.float32), cancelled, progress)
            if info is not None:
                info['monochrome'] = True
            return oriented(output, orientation), max(width, height)

        matrix, wb = working_matrix(tags)
        if getattr(tags.get(50708), 'value', None) in DEVELOPED_MODELS:
            if info is not None:
                info['developed'] = True
            render_rows(((y, rgb) for y, rgb, _ in source()), output, rect, matrix, cancelled, progress)
            return oriented(output, orientation), max(width, height)

        maps, cfa = n7_shading(tags, page.shape[:2])
        sigma = 0.
        neutral = None
        if maps:
            columns = sensor.shading_columns(maps, cfa, page.imagewidth, left, width)

        def shade(y, rgb):
            if sigma:
                capture.shadow_chroma(rgb, sigma, cancelled, wb=wb)
            if maps:
                mask = None if neutral is None else neutral[y-top:y-top+len(rgb)]
                sensor.shade_rows(rgb, columns, page.imagelength, y, cancelled, mask)

        # Use measured codes for support. Camera WB and scene EV are separate.
        white = values(page.tags, 50717, (1 << page.bitspersample) - 1)
        shoulder = np.ceil(white - .03 / levels[3])
        first, start, last, stop = top + height, left + width, top, left
        clipped = False

        # A lossless-JPEG strip spans the image width. Reuse the normalized
        # raster for adjacent recovery tiles and for the reduced preview.
        camera = None
        if page.compression != 1:
            if (th,tw) == (height,width):
                camera = output
            elif shutil.disk_usage(tempfile.gettempdir()).free > height*width*27 + 192*1024**2:
                camera = float_raster((height,width,3))
        affected = scratch_raster((height,width), bool) if camera is not None else None

        def bands():
            nonlocal first, start, last, stop, clipped
            for y, rgb, rows in source():
                near = ((rows[..., 0] >= shoulder[0]) | (rows[..., 1] >= shoulder[1])
                        | (rows[..., 2] >= shoulder[2]))
                if camera is not None:
                    camera[y-top:y-top+len(rgb)] = rgb
                    affected[y-top:y-top+len(rgb)] = near
                if near.any():
                    clipped = True
                    ys = np.flatnonzero(near.any(axis=1))
                    xs = np.flatnonzero(near.any(axis=0))
                    first, last = min(first, y + ys[0]), max(last, y + ys[-1] + 1)
                    start, stop = min(start, left + xs[0]), max(stop, left + xs[-1] + 1)
                yield y, rgb

        if camera is not None:
            for y, rgb in bands():
                if progress: progress(y-top+len(rgb), 2*height)
        # Estimate once on signed, unshaded measurements, before reconstruction.
        # Stored compressed rasters need no second decode for this sample.
        if maps or getattr(tags.get(305), 'value', '') == 'JCam N7 V5':
            sigma = shadow_sigma(path, page, rect, active, levels, cancelled, camera)
        if camera is None:
            render_rows(bands(), output, rect, matrix, cancelled, progress, shade)

        if clipped:
            if maps:
                # Only disjoint tile cores read affected, so each can reuse its
                # own slice for the neutral mask once its recovery starts.
                neutral = affected if affected is not None else scratch_raster((height,width), bool)
            restored, uncertainty = recover_region(path, page, rect, (first, start, last, stop),
                                                   active, levels, wb, cancelled, camera, affected,
                                                   neutral=neutral)
            if info is not None and uncertainty.any():
                info['clipping'] = clipping_mask((height,width), orientation,
                                                (first-top,start-left,last-top,stop-left), uncertainty)
            if camera is not None:
                camera[first-top:last-top,start-left:stop-left] = restored
                del restored, uncertainty, affected
            elif (th, tw) == (height, width):
                if sigma:
                    capture.shadow_chroma(restored, sigma, cancelled, wb=wb)
                if maps:
                    sensor.apply_shading(restored, maps, cfa, page.shape[:2], start, first, cancelled,
                                         neutral[first-top:last-top, start-left:stop-left])
                sensor.to_working(restored, matrix, None, cancelled, inplace=True)
                output[first-top:last-top, start-left:stop-left] = restored
                return oriented(output, orientation), max(width, height)

            def corrected():
                for y, rgb, _ in source():
                    a, b = max(y, first), min(y + len(rgb), last)
                    if a < b:
                        rgb[a-y:b-y, start-left:stop-left] = restored[a-first:b-first]
                    yield y, rgb

            if camera is None:
                output.fill(0)
                render_rows(corrected(), output, rect, matrix, cancelled, shade=shade)
        if camera is not None:
            def stored():
                for y in range(0,height,64):
                    if cancelled(): raise InterruptedError('Cancelled')
                    yield y+top, camera[y:y+64]
            stage = (lambda n,total: progress(height+n,2*height)) if progress else None
            render_rows(stored(),output,rect,matrix,cancelled,stage,shade)
            # stored() yields views. render_rows has now applied recovery,
            # shading and the working matrix in place, before downsampling.
            # Keep only the existing private disk mapping for the first save.
            if (edge and info is not None and info.get("retain_linear")
                    and isinstance(camera, np.memmap) and camera is not output
                    and getattr(doc.pages[0].tags.get(305), "value", "") == "JCam N7 V5"):
                info["export_master"] = oriented(camera, orientation)
        return oriented(output, orientation), max(width, height)
