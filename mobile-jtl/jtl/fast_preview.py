"""CFA-preserving first look. Final analysis and export always use a full-resolution decode."""
from types import SimpleNamespace
import cv2
import numpy as np
import engine as eng
import sensor


def preview_bayer(plane, pattern, gain, cancelled, **options):
    # A 512-pixel proxy fits one invocation. Keep the same CFA phase and reflected halo as JCam.
    h,w=plane.shape
    ry,rx=np.argwhere(pattern==0)[0]
    px,py=36+int(rx^1),36+int(ry)
    width,height=w+px+36,h+py+36
    width+=width%2; height+=height%2
    padded=np.pad(plane,((py,height-py-h),(px,width-px-w)),mode='reflect')
    inputs=np.zeros((1,3,height,width),np.float32)
    for y,x in np.ndindex(2,2):inputs[0,sensor.GRBG[y,x],y::2,x::2]=padded[y::2,x::2]
    model=eng.ort.InferenceSession(str(eng.ASSETS/'bayer-grbg.onnx'),eng.ort.SessionOptions(),providers=['CPUExecutionProvider'])
    output=model.run(['rgb'],{'mosaic':inputs})[0][0,:,py:py+h,px:px+w].transpose(1,2,0)
    return np.maximum(output,0)**2.2*gain

def first_look(path, warm=None):
    with eng.raw_core.Reader(path) as raw:
        plane = raw.raw_image_visible
        if plane is None or raw.raw_pattern is None or max(plane.shape) <= 1100:
            return None
        sizes = raw.sizes
        if (sizes.iwidth, sizes.iheight) != (sizes.width, sizes.height):
            return None
        h, w = plane.shape
        scale=512 / max(h,w)
        rh,rw=max(2,round(h*scale/2))*2,max(2,round(w*scale/2))*2
        if warm:
            tw,th=raw.visible_crop[2:]
            if min(tw,th)<=0:tw,th=w,h
            if sizes.flip & 4:tw,th=th,tw
            warm("landscape" if tw>=th else "portrait")
        # Retain sub-DN averages through black subtraction on the reduced CFA.
        dtype = np.float32 if path.suffix.lower() == '.dng' else plane.dtype
        reduced = np.empty((rh, rw), dtype)
        for y, x in np.ndindex(2, 2):
            phase = plane[y::2, x::2].astype(dtype, copy=False)
            reduced[y::2, x::2] = cv2.resize(phase, (rw//2, rh//2), interpolation=cv2.INTER_AREA)
        proxy = SimpleNamespace(**vars(raw))
        proxy.raw_image_visible = reduced
        proxy.sensor_sizes = sizes
        proxy.raw_color = lambda row, col: raw.raw_pattern[row % 2, col % 2]
        proxy.sizes = SimpleNamespace(**dict(vars(sizes), height=rh, width=rw, iheight=rh, iwidth=rw, left_margin=0, top_margin=0))
        left, top, width, height = raw.visible_crop
        proxy.visible_crop = (round((left-sizes.left_margin)*rw/w),round((top-sizes.top_margin)*rh/h),round(width*rw/w),round(height*rh/h))
        record = {}
        arr = sensor.read(proxy, True, lambda: False, quick_edge=1024, demosaicer=preview_bayer, peak_plane=plane, record=record)
        if arr is None: return None
    height, width = arr.shape[:2]
    tw, th = (512,384) if width >= height else (384,512)
    scale = min(tw/width, th/height)
    sw, sh = max(1,round(width*scale)), max(1,round(height*scale))
    left, top = (tw-sw)//2,(th-sh)//2
    small = cv2.resize(arr,(sw,sh),interpolation=cv2.INTER_AREA)
    padded = cv2.copyMakeBorder(small,top,th-sh-top,left,tw-sw-left,cv2.BORDER_REPLICATE)
    return eng.Photo(path,eng.signature(path),padded,(slice(top,top+sh),slice(left,left+sw)),eng.texture.source_iso(path),max(h,w)/max(sw,sh),'BayerNet',preview_master=arr,clipping=record.get('clipping'))

def read_cached(path, key):
    from pathlib import Path
    if not key or not Path(key).is_file(): return None
    try:
        with np.load(key, allow_pickle=False) as data:
            if path.suffix.lower() == '.dng' and 'iq1' not in data:
                return None
            top, bottom, left, right = map(int,data['crop'])
            mask = data["clipping"]
            return eng.Photo(path,eng.signature(path),data['proxy'],(slice(top,bottom),slice(left,right)),int(data['iso']),float(data['scale']),'BayerNet',preview_master=data['master'],clipping=mask if mask.size else None)
    except (OSError, ValueError, KeyError, EOFError): return None


def save_cached(photo, key):
    from pathlib import Path
    import tempfile, os
    if not key or photo.preview_master is None: return
    target=Path(key); temp=None
    try:
        ys,xs=photo.crop
        with tempfile.NamedTemporaryFile(dir=target.parent,suffix='.part',delete=False) as out:
            temp=out.name
            mask = (np.empty(0,'u1') if photo.clipping is None else
                    cv2.resize(photo.clipping, photo.preview_master.shape[1::-1], interpolation=cv2.INTER_AREA))
            np.savez(out,iq1=True,clipping=mask,proxy=photo.proxy,master=photo.preview_master,crop=[ys.start,ys.stop,xs.start,xs.stop],iso=photo.iso,scale=photo.full_scale)
        os.replace(temp,target)
        ordered=sorted(target.parent.glob('*.npz'),key=lambda p:p.stat().st_mtime,reverse=True)
        for old in ordered[2:]:old.unlink(missing_ok=True)
        for old in target.parent.glob('*.part'):
            if __import__('time').time()-old.stat().st_mtime>3600:old.unlink(missing_ok=True)
    except OSError: pass
    finally:
        if temp:Path(temp).unlink(missing_ok=True)
