import os
import struct
import time
from itertools import islice
from functools import lru_cache
from pathlib import Path

import cv2
import numpy as np
import ort_mobile as ort
import tifffile
import capture

SRGB_XYZ=np.array([[.4124564,.3575761,.1804375],[.2126729,.7151522,.0721750],[.0193339,.1191920,.9503041]])
GRBG=np.array([[1,0],[2,1]])

@lru_cache(maxsize=1)
def network():
    options=ort.SessionOptions();options.intra_op_num_threads=min(4,os.cpu_count() or 1);options.inter_op_num_threads=1;options.add_session_config_entry('session.intra_op.allow_spinning','0')
    return ort.InferenceSession(str(Path(__file__).resolve().parent/'assets/bayer-grbg.onnx'),options,providers=['CPUExecutionProvider'])

def demosaic(plane,pattern,gain,cancelled,core=384,progress=None,speed=None):
    height,width=plane.shape;halo=36 if speed else 48
    dy,dx=next((row,col) for row in range(2) for col in range(2) if np.array_equal(np.roll(pattern,(row,col),(0,1)),GRBG))
    canonical=np.pad(plane,((dy,dy+height%2),(dx,dx+width%2)),mode='reflect')
    padded=np.pad(canonical,halo,mode='reflect');del canonical
    model_path=Path(__file__).resolve().parent/'assets/bayer-grbg.onnx'
    rows,cols=np.subtract(padded.shape,2*halo);image=np.empty((rows,cols,3),'f');count=0;total=((rows+core-1)//core)*((cols+core-1)//core)
    for top in range(0,rows,core):
        for left in range(0,cols,core):
            if cancelled():raise InterruptedError('已取消')
            block=padded[top:min(top+core,rows)+2*halo,left:min(left+core,cols)+2*halo];hh,ww=block.shape
            shape=(core+2*halo,core+2*halo) if speed and speed.apple and speed.available(model_path) else (hh,ww);sparse=np.zeros((1,3,*shape),'f')
            for row in range(2):
                for col in range(2):sparse[0,GRBG[row,col],row:hh:2,col:ww:2]=block[row::2,col::2]
            inputs={'mosaic':sparse};result=speed.run(model_path,inputs) if speed else None
            if result is None:result=network().run(["rgb"],inputs)[0]
            result=result[0,:,halo:hh-halo,halo:ww-halo].transpose(1,2,0)
            rgb=np.maximum(result,0)**2.2*gain;image[top:top+rgb.shape[0],left:left+rgb.shape[1]]=rgb;count+=1
            if progress:progress(count,total)
    return image[dy:dy+height,dx:dx+width]

def camera_mosaic(plane,pat,colors,black,white,wb,gain,cancelled,peak_plane=None,*,single=False,noise=None):
    result=np.empty(plane.shape,'f');observed=np.zeros(3,'f')
    if peak_plane is None:peak_plane=plane
    fit = None
    if single:
        if cancelled():raise InterruptedError('已取消')
        fit = capture.periodic_rows(peak_plane, black[pat])
    for row,col in np.ndindex(2,2):
        if cancelled():raise InterruptedError('已取消')
        index=pat[row,col];color=colors[row,col];site=plane[row::2,col::2];dest=result[row::2,col::2];span=white[index]-black[index]
        if not np.isfinite(span) or span<=0:raise ValueError('无效的 RAW 黑白电平。')
        peak=float(peak_plane[row::2,col::2].max())
        observed[color]=max(observed[color],(peak-black[index])/span*wb[color]*65535)
        signed = np.subtract(site, black[index], dtype='f')
        if fit is not None:
            offset = fit[row::2, None]
            if len(offset) != len(signed):
                offset = cv2.resize(offset, (1, len(signed)), interpolation=cv2.INTER_AREA)
            signed -= offset
        if noise is not None:
            capture.clean_shadow(signed, noise, float(span))
        np.multiply(signed, wb[index]/(span*gain), out=dest)
    np.maximum(result,0,out=result);np.power(result,1/2.2,out=result);np.minimum(result,1,out=result)
    return result,observed

def crop_and_orient(image, crop, flip):
    left, top, width, height = crop
    if width>0 and height>0 and 0<=left<=image.shape[1]-width and 0<=top<=image.shape[0]-height:
        image = image[top:top+height,left:left+width]
    if flip&4:image=image.swapaxes(0,1)
    if flip & (1 if flip&4 else 2):image=image[::-1]
    if flip & (2 if flip&4 else 1):image=image[:,::-1]
    return image


MAX_OPCODES = 2 * 1024 * 1024
TAG_ERRORS = (AttributeError, ValueError, TypeError, IndexError, KeyError, OSError,
              struct.error, OverflowError, ZeroDivisionError, EOFError)


def parse_shading(data, shape):
    if not isinstance(data, (bytes, bytearray, memoryview)) or not 4 <= len(data) <= MAX_OPCODES:
        return {}
    maps = {}
    count, = struct.unpack_from('>I', data)
    if not 4 <= count <= 128:
        return {}
    offset = 4
    for _ in range(count):
        if offset + 16 > len(data):
            return {}
        opcode, _, _, length = struct.unpack_from('>4I', data, offset)
        offset += 16
        if offset + length > len(data):
            return {}
        if opcode == 9:
            if length < 76:
                return {}
            top, left, bottom, right, plane, planes, rp, cp, h, w, sy, sx, oy, ox, channels = struct.unpack_from('>10I4dI', data, offset)
            phase = (top, left)
            if (top > 1 or left > 1 or (bottom, right) != shape or phase in maps
                    or (plane, planes, rp, cp, channels) != (0, 1, 2, 2, 1)
                    or not (1 <= h <= 256 and 1 <= w <= 256 and length == 76 + 4*h*w)
                    or not np.isfinite([sy, sx, oy, ox]).all() or min(sy, sx) < 1e-12
                    or max(abs(oy), abs(ox), sy, sx) > 1e6):
                return {}
            grid = np.frombuffer(data, '>f4', h*w, offset + 76).astype('f').reshape(h, w)
            if not np.all(np.isfinite(grid) & (grid > 0) & (grid <= 64)):
                return {}
            maps[phase] = (grid, sy, sx, oy, ox)
        offset += length
    return maps if len(maps) == 4 and offset == len(data) else {}


def apply_shading(image, maps, colors, shape, left, top, cancelled, neutral=None):
    phases = shading_columns(maps, colors, shape[1], left, image.shape[1])
    shade_rows(image, phases, shape[0], top, cancelled, neutral)


def shading_columns(maps, colors, full_width, left, width):
    x = (np.arange(left, left+width, dtype='d') + .5) / full_width
    phases = []
    for (row, col), (grid, sy, sx, oy, ox) in maps.items():
        gx = np.clip((x - ox) / sx, 0, grid.shape[1] - 1)
        ix = gx.astype('i')
        a, b = grid[:, ix], grid[:, np.minimum(ix + 1, grid.shape[1] - 1)]
        horizontal = a + (b-a) * (gx-ix).astype('f')
        phases.append((colors[row, col], horizontal, sy, oy))
    return phases


def shade_rows(image, columns, full_height, top, cancelled, neutral=None):
    h = len(image)
    y = (np.arange(top, top+h, dtype='d') + .5) / full_height
    phases = []
    for color, horizontal, sy, oy in columns:
        gy = np.clip((y - oy) / sy, 0, len(horizontal) - 1)
        iy = gy.astype('i')
        phases.append((color, horizontal, iy, (gy-iy).astype('f')))
    for first in range(0, h, 128):
        if cancelled():
            raise InterruptedError('已取消')
        rows = image[first:first+128]
        gains = np.zeros_like(rows)
        for color, horizontal, iy, fraction in phases:
            slab = slice(first, first+len(rows))
            idx = iy[slab]
            a, b = horizontal[idx], horizontal[np.minimum(idx + 1, len(horizontal)-1)]
            gains[..., color] += (.5 if color == 1 else 1.) * (a + (b-a) * fraction[slab, None])
        if neutral is not None:
            # No colour survives full clipping. Preserve a common gain
            # (the green pair's mean) there, even for chromatic shading.
            mask = neutral[first:first+len(rows)] != 0
            gains[mask] = gains[mask, 1:2]
        rows *= gains


def black_levels(page, pat, sizes, white):
    """Map DNG ActiveArea-relative row-major values to LibRaw phase indices."""
    from linear_dng import values
    try:
        tags = page.tags
        tag = tags[50714]
        if tag.count not in (1, 4) or int(tag.dtype) not in (3, 4, 5, 10, 11, 12):
            return None
        dims = tuple(tags[50713].value) if 50713 in tags else (1, 1)
        levels = values(tags, 50714)
        if (levels.size != tag.count or np.any(levels < 0)
                or dims not in ((1, 1), (2, 2)) or dims[0]*dims[1] != tag.count):
            return None
        if tag.count == 1:
            black = np.full(4, levels[0], 'f')
        else:
            active = tags[50829].value if 50829 in tags else (0, 0, *page.shape)
            y, x, bottom, right = active
            if not (0 <= y < bottom <= page.imagelength and 0 <= x < right <= page.imagewidth):
                return None
            shift = (y-sizes.top_margin, x-sizes.left_margin)
            black = np.empty(4, 'f')
            black[pat] = np.roll(levels.reshape(2,2), shift, axis=(0,1))
        return black if np.all(black < white) else None
    except TAG_ERRORS:
        return None


def visible_maps(page, sizes):
    """Convert full-raster DNG coordinates to normalized visible coordinates.

    The same transform works for the reduced CFA first look and full decode.
    GainMap phases start at the raster origin, unlike BlackLevel.
    """
    try:
        tag = page.tags.get(51009)
        if tag is None or tag.count > MAX_OPCODES or int(tag.dtype) not in (1, 7):
            return {}
        maps = parse_shading(tag.value, page.shape)
        h, w = page.shape
        top, left = sizes.top_margin, sizes.left_margin
        return {((r-top)%2, (c-left)%2):
                (grid, sy*h/sizes.height, sx*w/sizes.width,
                 (oy*h-top)/sizes.height, (ox*w-left)/sizes.width)
                for (r,c), (grid,sy,sx,oy,ox) in maps.items()}
    except TAG_ERRORS:
        return {}


def bayer_metadata(raw, pat):
    from linear_dng import bayer_profile
    source = getattr(raw, 'metadata_path', raw.path)
    if Path(source).suffix.lower() != '.dng':
        return None
    sizes = getattr(raw, 'sensor_sizes', raw.sizes)
    try:
        with tifffile.TiffFile(source) as doc:
            pages = list(islice(doc.pages, 32))
            for page in pages:
                if (page.photometric == 32803 and not page.subfiletype & 1
                        and page.samplesperpixel == 1
                        and page.imagewidth >= sizes.left_margin + sizes.width
                        and page.imagelength >= sizes.top_margin + sizes.height):
                    break
                if len(pages) < 32 and page.pages is not None:
                    pages.extend(islice(page.pages, 32-len(pages)))
            else:
                return None
            tags = {t.code: t for t in doc.pages[0].tags.values()}
            tags.update({t.code: t for t in page.tags.values()})
            try:
                matrix = bayer_profile(tags)
            except TAG_ERRORS:
                matrix = None
            white = raw.camera_white_level_per_channel
            white = np.asarray([raw.white_level]*4 if white is None else white)
            white = np.where(white > 0, white, raw.white_level)
            return black_levels(page, pat, sizes, white), visible_maps(page, sizes), matrix
    except TAG_ERRORS:
        return None


def read(raw,quick,cancelled,progress=None,quick_edge=640,speed=None,retain=None,demosaicer=None,peak_plane=None,record=None):
    start = time.perf_counter()
    sizes=raw.sizes;pattern=raw.raw_pattern;desc=raw.color_desc.rstrip(b'\0')
    if pattern is None or pattern.shape!=(2,2) or desc not in (b'RGBG',b'RGB') or abs(sizes.pixel_aspect-1)>1e-4 or (sizes.iheight,sizes.iwidth)!=(sizes.height,sizes.width):return None
    plane=raw.raw_image_visible
    if plane.ndim!=2:return None
    pat=np.array([[raw.raw_color(sizes.top_margin+row,sizes.left_margin+col) for col in range(2)] for row in range(2)])
    colors=np.array([b'RGB'.index(desc[item]) for item in pat.ravel()]).reshape(2,2)
    if not any(np.array_equal(np.roll(colors,(row,col),(0,1)),GRBG) for row in range(2) for col in range(2)):return None
    # Some readers label both greens G1. Keep a separate calibration slot
    # even in that case so the second phase cannot overwrite the first.
    if np.count_nonzero(pat == 1) == 2 and Path(raw.path).suffix.lower() == '.dng':
        pat[tuple(np.argwhere(pat == 1)[1])] = 3
    metadata = bayer_metadata(raw, pat)
    exact, maps, rescued = metadata if metadata is not None else (None, {}, None)
    calibration=capture.Calibration.resolve(raw,plane if peak_plane is None else peak_plane,pat,exact)
    black,white=calibration.black,calibration.reference
    wb=np.asarray(raw.camera_whitebalance,'f')
    if not np.all(np.isfinite(wb[:3]) & (wb[:3]>0)):wb=np.asarray(raw.daylight_whitebalance,'f')
    if not np.all(np.isfinite(wb[:3]) & (wb[:3]>0)):raise ValueError('Invalid camera white balance')
    wb=wb/wb[1];wb[3]=wb[3] if np.isfinite(wb[3]) and wb[3]>0 else 1.;gain=float(wb.max());matrix=raw.color_matrix[:,:3].copy()
    if not np.isfinite(matrix).all() or abs(np.linalg.det(matrix))<1e-6:
        converted=raw.rgb_xyz_matrix[:3].astype('d')@SRGB_XYZ;normalized=converted/np.where(abs(converted.sum(1,keepdims=True))>1e-8,converted.sum(1,keepdims=True),1)
        if not np.isfinite(normalized).all() or abs(np.linalg.det(normalized))<1e-6:raise ValueError('缺少可用的相机色彩矩阵。')
        matrix=np.linalg.inv(normalized).astype('f')
    bounds=calibration.channel_bounds(wb)
    gain=float(bounds.max())
    noise = None
    span = float(np.min(white-black))
    if metadata is not None:
        noise = capture.shadow_noise(plane, black[pat], span)
    signal,observed=camera_mosaic(plane,pat,colors,black,white,wb,gain,cancelled,peak_plane,
                                  single=metadata is not None,noise=noise)
    image=(demosaicer or demosaic)(signal,colors,gain,cancelled,progress=progress,speed=speed);del signal
    if rescued is not None:matrix=rescued
    left,top,width,height=raw.visible_crop
    left-=sizes.left_margin;top-=sizes.top_margin
    if width<=0 or height<=0 or not (0<=left<=sizes.width-width and 0<=top<=sizes.height-height):
        left,top,width,height=0,0,sizes.width,sizes.height
    sites=calibration.evidence(plane,pat,top,left,height,width,cancelled,strict=metadata is not None)
    image=np.ascontiguousarray(image[top:top+height,left:left+width])
    if metadata is None:
        missing=capture.reconstruct(image,bounds,sites,cancelled)
    else:
        if noise is not None:
            capture.shadow_chroma(image, noise[0]**.5/span, cancelled)
        missing, neutral = capture.recover_clipped(image, bounds, sites, cancelled)
        if maps:
            apply_shading(image, maps, colors, plane.shape, left, top, cancelled, neutral)
        if os.environ.get('JTL_LIB'):
            from engine import timing
            timing('bayer_iq', start, proxy=peak_plane is not None, dngBlack=exact is not None,
                   gainMaps=len(maps), clipped=missing is not None)
    del sites
    def orient(a):
        return np.ascontiguousarray(crop_and_orient(a,(0,0,width,height),int(sizes.flip)))
    if record is not None and missing is not None:record['clipping']=orient(missing)
    image=orient(image)
    if retain:retain(image,matrix)
    return to_working(image,matrix,quick_edge if quick else None,cancelled,inplace=retain is None)

def to_working(image,matrix,edge,cancelled,inplace=False):
    if edge and max(image.shape[:2])>edge:
        scale=edge/max(image.shape[:2]);image=cv2.resize(image,(max(1,round(image.shape[1]*scale)),max(1,round(image.shape[0]*scale))),interpolation=cv2.INTER_AREA);inplace=True
    output=image if inplace else np.empty_like(image)
    for top in range(0,len(image),128):
        if cancelled():raise InterruptedError('已取消')
        rows=image[top:top+128];output[top:top+len(rows)]=rows@matrix.T
    return output
