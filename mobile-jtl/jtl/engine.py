import io
import os
import shutil
import tempfile
import time
from pathlib import Path
from dataclasses import dataclass

import cv2
import numpy as np
import ort_mobile as ort
import raw_core
import tifffile
from PIL import Image, ImageCms, ImageOps
import darkroom
from full_speed import FullSpeed
import linear_dng
from icc_mobile import RasterColor, linearize
import sensor
import texture, pipeline, evidence_grid, edge_sampling, json, hashlib
from dataclasses import field
from concurrent.futures import ThreadPoolExecutor

ASSETS = Path(__file__).resolve().parent / 'assets'
RAW = set('dng arw nef nrw cr2 cr3 raf rw2 orf pef srw iiq 3fr erf'.split())
RASTER = set('jpg jpeg png tif tiff webp'.split())
LUMA = np.array([.2126, .7152, .0722], np.float32)
cv2.setNumThreads(min(4,os.cpu_count() or 1))

def timing(stage, start, **details):
    """Send coarse monotonic intervals only from the Android worker."""
    end = time.perf_counter()
    if os.environ.get("JTL_LIB"):
        import mobile
        mobile.send("timing", stage=stage, ms=round((end-start)*1000), **details)
    return end


def encode(rgb):
    return np.where(rgb <= .0031308, 12.92*rgb, 1.055*np.maximum(rgb,0)**(1/2.4)-.055)

def decode(rgb):
    return np.where(rgb <= .04045, rgb/12.92, ((rgb+.055)/1.055)**2.4)

def display(rgb):
    return np.ascontiguousarray(np.rint(255*np.clip(encode(rgb),0,1)).astype('uint8'))

def signature(path):
    stat=path.stat()
    return stat.st_size,stat.st_mtime_ns

def orientation(arr,value):
    return {2:lambda v:v[:,::-1],3:lambda v:v[::-1,::-1],4:lambda v:v[::-1],5:lambda v:v.swapaxes(0,1),6:lambda v:np.rot90(v,-1),7:lambda v:v.swapaxes(0,1)[::-1,::-1],8:lambda v:np.rot90(v,1)}.get(value,lambda v:v)(arr)

def profile16(rgb,profile):
    if not profile:return rgb
    from PySide6.QtGui import QImage,QColorSpace
    source=QColorSpace.fromIccProfile(profile)
    if not source.isValid():raise ValueError('无法识别这张照片的色彩配置。')
    dest=QColorSpace(QColorSpace.SRgb)
    if source==dest:return rgb
    rgba=np.empty((*rgb.shape[:2],4),dtype='uint16');rgba[:,:,:3]=rgb;rgba[:,:,3]=65535
    image=QImage(rgba.data,rgba.shape[1],rgba.shape[0],rgba.strides[0],QImage.Format_RGBA64);image.setColorSpace(source)
    result=image.convertedToColorSpace(dest,QImage.Format_RGBA64)
    if result.isNull():raise ValueError('无法转换这张照片的色彩配置。')
    return np.asarray(result.constBits()).view('uint16').reshape(rgba.shape)[:,:,:3].copy()

def cache_camera(image,cancelled):
    if image.nbytes<=48*1024**2:return image
    try:
        if shutil.disk_usage(tempfile.gettempdir()).free<image.nbytes+128*1024**2:return None
        with tempfile.TemporaryFile() as store:
            for top in range(0,len(image),128):
                if cancelled():raise InterruptedError('已取消')
                store.write(memoryview(image[top:top+128]).cast('B'))
            store.flush();return np.memmap(store,dtype='f',mode='r',shape=image.shape)
    except InterruptedError:raise
    except OSError:return None

def pixels(path,quick,cancelled=lambda:False,progress=None,info=None,quick_edge=640,speed=None):
    kind=path.suffix.lower().lstrip('.')
    if kind == 'dng':
        decoded = linear_dng.read(path, quick_edge if quick else None, cancelled, progress, info=info)
        if decoded is not None:
            image, native_edge = decoded
            if info is not None:
                info.update(edge=native_edge, method='Linear RGB')
            return image, True
    if kind in RAW:
        with raw_core.Reader(path) as raw:
            def retain(image,matrix):
                info['edge']=max(image.shape[:2]);cached=cache_camera(image,cancelled);info['camera']=(cached,matrix) if cached is not None else None
            arr=sensor.read(raw,quick,cancelled,progress,quick_edge,speed,retain if info is not None and quick else None,record=info);bayer=arr is not None
            if not bayer:arr=raw.process(quick and max(raw.sizes.height,raw.sizes.width)//2>=quick_edge)
            if info is not None:info.setdefault('edge',max(raw.sizes.height,raw.sizes.width));info['method']='BayerNet' if bayer else 'LibRaw'
        return arr,True
    color=RasterColor.read(path)
    if kind=='rgba':
        if info is not None:info['edge']=max(color.plan['width'],color.plan['height'])
        return color.android(path,cancelled)
    if kind not in RASTER:raise ValueError('请选择 JPEG、WebP、PNG、TIFF 或相机 RAW 文件。')
    transfer=color.plan['decoded'] if color else False
    if kind in ('tif','tiff'):
        with tifffile.TiffFile(path) as doc:
            page=doc.pages[0]
            if page.dtype==np.uint16 and page.photometric.name=='RGB' and page.samplesperpixel==3:
                try:arr=page.asarray()
                except ValueError:arr=None
                if arr is not None:
                    arr=np.moveaxis(arr,0,-1) if page.planarconfig==2 else arr
                    arr=profile16(arr,page.tags[34675].value if 34675 in page.tags else None)
                    return orientation(arr,int(page.tags[274].value) if 274 in page.tags else 1),False
    with Image.open(path) as opened:
        if info is not None:info['edge']=max(opened.size)
        if kind=='png':
            with path.open('rb') as stream:signature_bytes=stream.read(26)
            if len(signature_bytes)==26 and signature_bytes[24]==16:
                arr=cv2.imread(str(path),cv2.IMREAD_UNCHANGED)
                if arr is None or arr.dtype!=np.uint16:raise ValueError('无法解码这张 16 位 PNG。')
                if arr.ndim==2:arr=np.repeat(arr[:,:,None],3,axis=2)
                rgb=arr[:,:,:3][:,:,::-1]
                if not color and opened.info.get('icc_profile'):
                    rgb=profile16(np.ascontiguousarray(rgb),opened.info['icc_profile'])
                if arr.shape[2]==4:
                    for y in range(0,len(arr),64):
                        if cancelled():raise InterruptedError('已取消')
                        alpha=arr[y:y+64,:,3:4].astype('f')/65535
                        rgb[y:y+64]=np.rint(rgb[y:y+64]*alpha+65535*(1-alpha))
                if quick and color and max(arr.shape[:2])>1600:
                    # Resize contiguous BGR(A) before reversing channels. OpenCV
                    # would otherwise materialize another full-size RGB buffer.
                    rgb=fit_edge(arr,1600)[:,:,:3][:,:,::-1]
                return orientation(rgb,opened.getexif().get(274,1)),transfer
        if quick and kind in ('jpg','jpeg'):opened.draft('RGB',(max(1024,quick_edge),)*2)
        prepared=ImageOps.exif_transpose(opened)
        if quick:prepared.thumbnail((max(1280,quick_edge),)*2,Image.Resampling.LANCZOS)
        profile=prepared.info.get('icc_profile')
        if 'A' in prepared.getbands() or 'transparency' in prepared.info:
            rgba=prepared.convert('RGBA'); background=Image.new('RGB',rgba.size,'white');background.paste(rgba,mask=rgba.getchannel('A'));prepared=background
        if profile and not color:
            if os.environ.get('JTL_LIB'):
                from icc_mobile import to_srgb
                prepared=to_srgb(prepared,profile)
            else:
                prepared=ImageCms.profileToProfile(prepared,ImageCms.ImageCmsProfile(io.BytesIO(profile)),ImageCms.createProfile('sRGB'),outputMode='RGB')
        return np.asarray(prepared.convert('RGB')),transfer

def linear(arr,already):
    if already is True and arr.dtype==np.float32:return arr
    rgb=arr.astype(np.float32)/np.iinfo(arr.dtype).max
    if isinstance(already,str):
        return decode(rgb) if already=='SRGB' else linearize(rgb,already)
    return rgb if already else decode(rgb)

@dataclass
class Photo:
    path: Path
    stamp: tuple
    proxy: np.ndarray
    crop: tuple
    iso:int=400
    full_scale:float=1.
    method:str='RGB'
    detail:tuple=None
    camera:tuple=None
    preview_master:np.ndarray=None
    clipping:np.ndarray=None
    developed:bool=False
    identity:object=field(default_factory=object,repr=False)
    basic_cache:tuple=field(default=None,repr=False)
    monochrome:bool=False
    export_master:np.ndarray=field(default=None,repr=False)

    @property
    def scene_referred(self):
        return self.method in ('Linear RGB','BayerNet') and not self.developed

    @property
    def proxy_clipping(self):
        return evidence_grid.preview_evidence(self.clipping,self.proxy[self.crop].shape[1::-1])

def load(path,cancelled=lambda:False):
    path=Path(path);stamp=signature(path);info={};raw=path.suffix.lower().lstrip('.') in RAW
    if os.environ.get("JTL_NX737J")=="1" and os.environ.get("JTL_SAFE")!="1":
        info["retain_linear"]=True
    arr,already=pixels(path,True,cancelled,info=info,quick_edge=1600 if raw else 640,speed=FullSpeed() if raw else None)
    height,width=arr.shape[:2];tw,th=(512,384) if width>=height else (384,512)
    scale=min(tw/width,th/height);sw,sh=max(1,round(width*scale)),max(1,round(height*scale))
    if max(width,height)>1600:
        scale=min(1,1600/max(width,height));arr=cv2.resize(arr,(max(1,round(width*scale)),max(1,round(height*scale))),interpolation=cv2.INTER_AREA)
    small=cv2.resize(linear(arr,already),(sw,sh),interpolation=cv2.INTER_AREA)
    left,top=(tw-sw)//2,(th-sh)//2
    image=cv2.copyMakeBorder(small,top,th-sh-top,left,tw-sw-left,cv2.BORDER_REPLICATE)
    if signature(path)!=stamp:raise ValueError('照片在读取时已改变，请重新打开。')
    master=arr if info.get('method') in ('BayerNet','Linear RGB') else None
    return Photo(path,stamp,image,(slice(top,top+sh),slice(left,left+sw)),texture.source_iso(path),
                 info.get('edge',max(height,width))/max(sw,sh),info.get('method','RGB'),
                 camera=info.get('camera'),preview_master=master,export_master=info.get('export_master'),
                 clipping=info.get('clipping'),developed=info.get('developed',False),
                 monochrome=info.get('monochrome',False))

def codes16(linear_rgb):
    return np.rint(np.clip(encode(linear_rgb),0,1)*65535).astype(np.uint16)

def normalized_axis(indices, start, size):
    return np.clip((indices.astype('f') + (.5 - start)) * (2. / size) - 1., -1, 1)


def optics(rgb,grade,crop=None,offset=0,total=None):
    # Keep JCam's white balance and radial adjustment in full frame coordinates.
    if grade.vignette:
        h,w=rgb.shape[:2]
        ys,xs=crop or (slice(0,total or h),slice(0,w))
        x=normalized_axis(np.arange(w),xs.start,xs.stop-xs.start)
        y=normalized_axis(np.arange(offset,offset+h),ys.start,ys.stop-ys.start)
        rgb=darkroom.apply_vignette(rgb,grade.vignette,x,y)
    return darkroom.white_balance(rgb,grade.temperature,grade.tint)

def optics_key(grade):
    return grade.temperature,grade.tint,grade.vignette

def analysis_scene(photo,grade):
    basic=pipeline.Basic.from_grade(grade)
    key=basic,optics_key(grade)
    if photo.basic_cache is None or photo.basic_cache[0]!=key:
        image=optics(photo.proxy,grade,photo.crop)
        photo.basic_cache=key,pipeline.prepare_scene(image,basic,photo.scene_referred)
    return photo.basic_cache[1]

PREVIEW_EDGES=(256,512,1024,1600)

def fit_edge(image,edge):
    height,width=image.shape[:2];scale=min(1.,edge/max(height,width))
    if scale==1.:return image
    return cv2.resize(image,(max(1,round(width*scale)),max(1,round(height*scale))),interpolation=cv2.INTER_AREA)

def preview_input(photo,edge,cancelled):
    if edge not in PREVIEW_EDGES:raise ValueError('无效的预览分辨率。')
    if signature(photo.path)!=photo.stamp:raise ValueError('原文件已改变，请重新打开。')
    base=photo.proxy[photo.crop];native_edge=round(photo.full_scale*max(base.shape[:2]));edge=min(edge,native_edge)
    if native_edge>=max(base.shape[:2]) and edge<=max(base.shape[:2]):return fit_edge(base,edge)
    if photo.detail is not None and photo.detail[0]==edge:return photo.detail[1]
    if photo.preview_master is not None:return fit_edge(photo.preview_master,edge)
    image,already=pixels(photo.path,True,cancelled,quick_edge=edge)
    if cancelled():raise InterruptedError('已取消')
    detail=np.ascontiguousarray(linear(fit_edge(image,edge),already))
    if signature(photo.path)!=photo.stamp:raise ValueError('原文件已改变，请重新打开。')
    photo.detail=(edge,detail);return detail

def nchw(arr):return np.ascontiguousarray(arr.transpose(2,0,1)[None],dtype=np.float32)

def hwc(arr):return np.ascontiguousarray(arr[0].transpose(1,2,0))

PROFILES={'vivid':'徕卡生动'}
DEFAULT_PROFILE='vivid'
SIGNALS=['regions',*(f'features_{depth}' for depth in (3,6,9,12)),*(f'routing_{idx}' for idx in range(3))]

class AtlasRetryOnCPU(Exception):
    pass


class ExportRetry(RuntimeError):
    pass

class Engine:
    preview_16bit = False

    def __init__(self,profile=DEFAULT_PROFILE):
        if profile!=DEFAULT_PROFILE:raise ValueError(profile)
        self.profile=profile
        self.folder=ASSETS/'vivid'
        self.sessions={}
        self.atlas=self.folder/'atlas.onnx'
        manifest=json.loads((self.folder/'model.json').read_bytes())
        self.atlas_ready=(self.atlas.is_file() and hashlib.sha256(
            self.atlas.read_bytes()).hexdigest()==manifest['edge_sampling']['atlas.onnx'])
        self._analysis_cache=None
        self._detail_cache=None
        self.compute=None
        self.compute_error=None
        self.on_fallback=None
        self.interactive=FullSpeed()
        if os.environ.get("JTL_LIB"):
            self.interactive.opencl=False

    def accelerator(self,speed):
        if not (speed and speed.opencl and self.atlas_ready) or self.compute_error is not None:
            return None
        if self.compute is None:
            try:
                if os.environ.get('JTL_LIB'):
                    from gpu_android import Backend
                else:
                    from gpu_vivid import Backend
                self.compute=Backend(self.atlas)
            except (ImportError,RuntimeError,OSError,ValueError,AttributeError,MemoryError) as exc:
                self.compute_error=str(exc)
                if self.on_fallback:self.on_fallback()
                return None
        speed.compute=self.compute
        return self.compute

    def disable_compute(self,speed,reason):
        self.compute_error=speed.failure=str(reason)
        if self.on_fallback:self.on_fallback()
        self.compute=speed.compute=self.interactive.compute=None

    def session(self,key,*,controls_only=False):
        if controls_only and (self.folder/(key+"_control.onnx")).is_file():
            key+="_control"
        if key not in self.sessions:
            if key.startswith(('portrait','landscape')):
                for other in ('portrait','landscape','portrait_control','landscape_control'):
                    self.sessions.pop(other,None)
            opts=ort.SessionOptions();opts.intra_op_num_threads=min(4,os.cpu_count() or 1);opts.inter_op_num_threads=1
            opts.add_session_config_entry('session.intra_op.allow_spinning','0')
            path=self.folder/(key+'.onnx')
            if key.startswith(('portrait','landscape')):
                if key.endswith('_control'):
                    opts.intra_op_num_threads=min(6,os.cpu_count() or 1)
                meta=json.loads((self.folder/'model.json').read_text(encoding='utf8'))
                if hashlib.sha256(path.read_bytes()).hexdigest()!=meta['metering' if key.endswith('_control') else 'four_phase'][path.name]:
                    raise ValueError('徕卡生动模型版本不匹配，请重新安装或运行 tools/prepare_vivid.py。')
            self.sessions[key]=ort.InferenceSession(str(path),opts,providers=['CPUExecutionProvider'])
        return self.sessions[key]

    def predict(self,photo,grade):
        view,controls,_ = self.preview_pass(photo,grade,False)
        return view,controls

    def preview_pass(self,photo,grade,inspect,rgb=None):
        scan=self.analyze_preview(photo,grade,rgb=rgb)
        return (texture.preview_codes(scan[4]['proxy_codes'],grade,photo.iso,photo.full_scale),
                scan[2],scan[4] if inspect else None)

    def apply_look(self,photo,grade,codes,image,already,cancelled):
        """Optional adaptive candidate. Never runs after the manual controls."""

    def export_controls(self,photo,grade):
        return self._analysis(photo,grade,None)[2]

    def look_status(self,photo,grade):
        return '基础显影 · 风格已关闭' if not grade.strength else ''

    def check_export_source(self, photo, grade):
        if signature(photo.path) != photo.stamp:
            raise ValueError('原文件已改变，请重新打开后再导出。')

    def _analysis(self,photo,grade,options,rgb=None):
        """Cache by upstream inputs only. Each Engine owns one model profile."""
        def cancelled():return options is not None and options.terminate
        edge_sampling.check(cancelled)
        key=(photo.identity, self.profile, pipeline.Basic.from_grade(grade),optics_key(grade))
        if rgb is None and self._analysis_cache is not None and self._analysis_cache[0]==key:
            return self._analysis_cache[1] if grade.strength else (
                self._analysis_cache[1][0],None,None,{})
        frame = analysis_scene(photo,grade) if rgb is None else pipeline.Scene(np.clip(rgb,0,1),0.)
        source = frame.crop(photo.crop)
        if not grade.strength:
            return source,None,None,{}
        controls,signals=self._controls(frame,options)
        result=self._render_analysis(photo,source,controls,signals,options)
        if rgb is None:
            self._analysis_cache=(key,result)
        return result

    def _controls(self,frame,options):
        bounded = frame.model_input()
        direction='landscape' if bounded.shape[1]==512 else 'portrait'
        # Cache the four-phase controls. Render the small preview through the
        # same edge-aware tile path as the detailed view and the final file.
        names=['fine','prior','grid1','grid2']+SIGNALS
        fine,prior,g1,g2,*features=self.session(direction,controls_only=True).run(
            names,{'linear_rgb':nchw(bounded)},options)
        controls=(hwc(fine),hwc(prior),g1,g2)
        return controls,dict(zip(SIGNALS,features))

    def _render_analysis(self,photo,source,controls,signals,options):
        def cancelled():return options is not None and options.terminate
        candidate=np.empty(source.rgb.shape,'uint16')
        self._candidate(photo,controls,source,candidate,lambda *_:None,cancelled,384,options,self.interactive,None)
        return source,candidate,controls,signals

    def auto_exposure(self,photo,options=None):
        from auto_exposure import match
        result = match(self,photo,options if options is not None else ort.RunOptions())
        basic, frame = photo.basic_cache
        key, scan = self._analysis_cache
        optics = optics_key(darkroom.DEFAULT)
        photo.basic_cache = (basic, optics), frame
        self._analysis_cache = (*key, optics), scan
        return result

    def _compose(self,photo,grade,frame,candidate,dest,missing,cancelled,*,inspect=False):
        automatic_codes=np.empty_like(dest) if inspect else None
        if grade.strength and type(self).apply_look is not Engine.apply_look:
            if candidate is not dest:
                candidate=candidate.copy()
            self.apply_look(photo,grade,candidate,frame.display_range()[0],True,cancelled)
        passthrough = (grade.strength==100 and not photo.monochrome and
                       not (grade.brightness or grade.contrast or grade.vibrance or grade.saturation)
                       and grade.curves==darkroom.NEUTRAL)
        for y in range(0,len(frame.rgb),128):
            edge_sampling.check(cancelled)
            rows=slice(y,y+128)
            part=frame.crop(rows)
            # On the linear interval the default mix is exactly the encoded
            # candidate. Never skip highlight transfer or missing-channel handling.
            if passthrough:
                if candidate is not dest:
                    dest[rows]=candidate[rows]
                mask=None
                if part.bend and part.rgb.max()>np.float32(1-part.bend):
                    mask=pipeline.rgb_max(part.rgb)>np.float32(1-part.bend)
                if missing is not None and missing[rows].any():
                    lost=missing[rows]!=0
                    mask=lost if mask is None else mask|lost
                if mask is not None:
                    # A brighter automatic EV can put a few highlights in
                    # every strip. Recompose only those and missing channels.
                    pixels=pipeline.Scene(part.rgb[mask][:,None],part.bend)
                    base,transfer=pixels.display_range()
                    prediction=decode(candidate[rows][mask][:,None].astype('f')/65535)
                    weights=None if missing is None else missing[rows][mask][:,None]
                    look=pipeline.automatic(base,prediction,100,weights,False,transfer=transfer)
                    dest[rows][mask]=codes16(look[:,0])
                if inspect:
                    automatic_codes[rows]=dest[rows]
                continue
            base,transfer=part.display_range()
            prediction=decode(candidate[rows].astype('f')/65535) if grade.strength else None
            weights=None if missing is None else missing[rows]
            look=pipeline.automatic(base,prediction,grade.strength,weights,photo.monochrome,transfer=transfer)
            if inspect:
                automatic_codes[rows]=codes16(look)
            dest[rows]=codes16(pipeline.manual(look,grade,photo.monochrome))
        return automatic_codes

    def analyze_preview(self,photo,grade,options=None,*,rgb=None,inspect=False):
        def cancelled():return options is not None and options.terminate
        base,candidate,controls,signals=self._analysis(photo,grade,options,rgb)
        codes=np.empty(base.rgb.shape,'uint16')
        look=self._compose(photo,grade,base,candidate,codes,photo.proxy_clipping,cancelled,inspect=True)
        small=np.rint(codes/np.float32(257)).astype('uint8')
        fields=dict(signals,_has_signals=True,proxy_codes=codes,auto_codes=look,clean=small)
        return grade,small,controls,display(base.display_range()[0]),fields

    def render_preview(self,photo,scan,edge,cancelled,options=None):
        edge_sampling.check(cancelled)
        grade,_,controls,source,fields=scan
        image=optics(preview_input(photo,edge,cancelled),grade)
        height,width=image.shape[:2]
        base_size=source.shape[1::-1]
        native_edge=photo.full_scale*max(base_size)
        if native_edge>=max(base_size) and edge<=max(base_size):
            codes=fit_edge(fields['proxy_codes'],edge)
            comparison=fit_edge(source,edge)
        else:
            key=(photo.identity,self.profile,pipeline.Basic.from_grade(grade),optics_key(grade),edge,bool(grade.strength))
            if self._detail_cache is None or self._detail_cache[0]!=key:
                speed=self.interactive
                self.accelerator(speed)
                try:
                    base=pipeline.prepare_scene(image,pipeline.Basic.from_grade(grade),photo.scene_referred,speed)
                except texture.ChromaRetry:
                    self.disable_compute(speed,speed.failure)
                    base=pipeline.prepare_scene(image,pipeline.Basic.from_grade(grade),photo.scene_referred)
                candidate=np.empty(base.rgb.shape,'uint16') if grade.strength else None
                if candidate is not None:
                    self._candidate(photo,controls,base,candidate,lambda *counts:None,
                                    cancelled,384,options,self.interactive,None)
                self._detail_cache=key,base,candidate
            _,base,candidate=self._detail_cache
            comparison=display(base.display_range()[0])
            evidence=evidence_grid.preview_evidence(photo.clipping,(width,height))
            codes=np.empty(base.rgb.shape,'uint16')
            self._compose(photo,grade,base,candidate,codes,evidence,cancelled)
        edge_sampling.check(cancelled)
        method=cv2.INTER_AREA if max(height,width)>=max(base_size) else cv2.INTER_LINEAR
        clean=cv2.resize(codes,base_size,interpolation=method)
        view=texture.preview_codes(codes,grade,photo.iso,native_edge/max(height,width),high_precision=self.preview_16bit)
        small=cv2.resize(view,base_size,interpolation=method)
        if self.preview_16bit:small=np.rint(small/257.).astype('uint8')
        return (grade,small,controls,source,dict(fields,clean=np.rint(clean/257.).astype('uint8'))),edge,view,comparison

    def tiles(self,photo,grade,controls,image,already,dest,progress,cancelled,tile=384,options=None,speed=None,scratch=None):
        speed=speed or self.interactive
        # Radius four for the separable joint chroma filter.
        h,w=image.shape[:2]
        with tempfile.TemporaryFile(dir=scratch or Path.cwd()) as spool:
            basic=pipeline.Basic.from_grade(grade)
            pixels=np.memmap(spool,dtype='f',mode='w+',shape=image.shape)
            base=pipeline.Scene(pixels,pipeline.shoulder_width(basic,photo.scene_referred))
            try:
                start=time.perf_counter()
                if grade.chroma or grade.strength:
                    self.accelerator(speed)
                def prepare():
                    for y in range(0,h,192):
                        edge_sampling.check(cancelled)
                        bottom=min(y+192,h)
                        lo,hi=max(0,y-4),min(h,bottom+4)
                        strip=pipeline.prepare_scene(optics(linear(image[lo:hi],already),grade,offset=lo,total=h),basic,photo.scene_referred,speed).rgb
                        pixels[y:bottom]=strip[y-lo:bottom-lo]
                        progress(bottom,5*h)
                try:
                    prepare()
                except texture.ChromaRetry:
                    self.disable_compute(speed,speed.failure)
                    prepare()
                start=timing("scene",start)
                if grade.strength:
                    if controls is None:
                        controls=self.export_controls(photo,grade)
                    self._candidate(photo,controls,base,dest,lambda n,d:progress(20*d+73*n,100*d),
                                    cancelled,tile,options,speed,scratch)
                    start=timing("candidate",start)
                evidence=photo.clipping
                if evidence is not None and evidence.shape!=(h,w):
                    evidence=evidence_grid.preview_evidence(evidence,(w,h))
                self._compose(photo,grade,base,dest,dest,evidence,cancelled)
                timing("compose",start)
                progress(1,1)
            finally:
                pixels._mmap.close()

    def _candidate(self,photo,controls,frame,dest,progress,cancelled,tile,options,speed,scratch):
        ys,xs=photo.crop
        size=(xs.stop-xs.start,ys.stop-ys.start)
        grid=edge_sampling.moments(frame,size,encode,cancelled)
        gpu=self.accelerator(speed)
        if gpu is not None:
            try:
                with gpu.lock:
                    gpu.setup(controls,grid)
                    self._render_tiles(photo,controls,frame,dest,progress,cancelled,tile,options,speed,grid,gpu)
                return
            except InterruptedError:
                raise
            except (RuntimeError,OSError,ValueError,MemoryError) as exc:
                self.disable_compute(speed,exc)
                if getattr(gpu,'htp',None):
                    raise ExportRetry from exc
                # Redraw the whole candidate, including any completed GPU tiles.
        try:
            self._render_tiles(photo,controls,frame,dest,progress,cancelled,tile,options,speed,grid)
        except AtlasRetryOnCPU:
            self._render_tiles(photo,controls,frame,dest,progress,cancelled,tile,options,None,grid)

    def _render_tiles(self,photo,controls,frame,dest,progress,cancelled,tile,options,speed,grid,gpu=None):
        start=time.perf_counter()
        image = frame.rgb
        fine,prior,grid1,grid2=controls
        height,width=image.shape[:2];ph,pw=photo.proxy.shape[:2];ys,xs=photo.crop
        sx=(xs.stop-xs.start)/width;sy=(ys.stop-ys.start)/height
        xmin=-round(xs.start/sx);ymin=-round(ys.start/sy)
        xmax=width+round((pw-xs.stop)/sx);ymax=height+round((ph-ys.stop)/sy)
        if gpu and getattr(gpu,'htp',None):
            if min(xmax-xmin,ymax-ymin)<320:
                raise RuntimeError('Frame smaller than fixed tile')
            tile=304
        total=((width+tile-1)//tile)*((height+tile-1)//tile);count=0
        # Vivid has two serial four-layer 3x3 guides. Its maximum input
        # dependency radius is 8 pixels, independent of output dimensions.
        halo=8
        atlas=self.atlas
        maps=None
        if gpu is None and speed and self.atlas_ready and speed.available(atlas):
            maps=dict(fine_grid=nchw(fine),prior_grid=nchw(prior))
        cpu = None if maps or gpu else self.session('tile')
        def prepare_tile(top,left):
            bottom,right=min(height,top+tile),min(width,left+tile)
            first=max(xmin,left-halo);last=min(xmax,right+halo);upper=max(ymin,top-halo);lower=min(ymax,bottom+halo)
            if gpu and getattr(gpu,'htp',None):
                # Shift edge tiles inwards, retaining the true boundary at each
                # layer of SAME convolution. No zero filling of partial tiles.
                first=min(first,xmax-320)
                upper=min(upper,ymax-320)
                last=first+320
                lower=upper+320
            xx=np.arange(first,last,dtype=np.int32);yy=np.arange(upper,lower,dtype=np.int32)
            sample=image[upper:lower,first:last] if 0<=first and last<=width and 0<=upper and lower<=height else image[yy.clip(0,height-1)[:,None],xx.clip(0,width-1)[None,:]]
            source=pipeline.Scene(sample,frame.bend).model_input()
            if gpu:
                region=(slice(top-upper,bottom-upper),slice(left-first,right-first))
                return (source,xx,yy),region,(slice(top,bottom),slice(left,right))
            px=(xs.start+(xx.astype('f')+.5)*sx)/pw;py=(ys.start+(yy.astype('f')+.5)*sy)/ph
            pos=np.empty((1,len(yy),len(xx),2),dtype='f');pos[0,:,:,0]=2*(px-.5*sx/pw)-1;pos[0,:,:,1]=(2*(py-.5*sy/ph)-1)[:,None]
            # Displace only the shared coefficient coordinates. The network's
            # RGB input and the display/highlight composition stay in place.
            delta=edge_sampling.displacement(source,grid,xx,yy,width,height,encode,cancelled)
            pos[0,:,:,0]+=delta[:,:,0]*np.float32(2/pw)
            pos[0,:,:,1]+=delta[:,:,1]*np.float32(2/ph)
            uv=(pos+1)*.5
            uv[0,:,:,0]+=.5*sx/pw
            uv[0,:,:,1]+=.5*sy/ph
            shared=dict(grid1=grid1,grid2=grid2,position=pos)
            if maps:
                shared.update(maps,guide_uv=uv*2-1)
            else:
                shared.update(fine=edge_sampling.sample(fine,uv[0]),
                              prior=edge_sampling.sample(prior,uv[0]))
            region=(slice(top-upper,bottom-upper),slice(left-first,right-first))
            return dict(shared,source=nchw(source)),region,(slice(top,bottom),slice(left,right))

        def render(prepared):
            args,region,output=prepared
            if gpu:
                result=gpu.render(*args,(width,height),photo.crop,(ph,pw))
                dest[output]=result[region]
                return
            if maps:
                result=speed.run(atlas,args)
                if result is None:
                    raise AtlasRetryOnCPU
            else:
                result=cpu.run(None,args,options)[0]
            central=result[0].transpose(1,2,0)[region]
            dest[output]=codes16(central)

        coords=((y,x) for y in range(0,height,tile) for x in range(0,width,tile))
        # Prepare a bounded number of tiles ahead of the GPU. DirectML sessions
        # must run serially. Pure CPU workers can finish their own tiles.
        workers=cpu_workers(total,tile) if options is None and not gpu else 1
        def process(top,left):
            prepared=prepare_tile(top,left)
            if maps:
                return prepared
            render(prepared)

        def finish(task):
            nonlocal count
            prepared=task.result()
            edge_sampling.check(cancelled)
            if maps:
                render(prepared)
            count+=1
            progress(count,total)

        if workers==1:
            for top,left in coords:
                edge_sampling.check(cancelled)
                render(prepare_tile(top,left))
                count+=1
                progress(count,total)
            timing("tiles",start,tile=tile,workers=workers,count=total)
            return
        with ThreadPoolExecutor(max_workers=workers,thread_name_prefix='jtl-render') as pool:
            pending=[]
            for top,left in coords:
                edge_sampling.check(cancelled)
                pending.append(pool.submit(process,top,left))
                if len(pending)>workers:
                    finish(pending.pop(0))
            for task in pending:
                finish(task)
        timing("tiles",start,tile=tile,workers=workers,count=total)


def cpu_workers(total,tile):
    if os.environ.get("JTL_SAFE")=="1" or total<6:
        return 1
    cores=os.cpu_count() or 1
    if tile>384:
        # Keep the established halo and ONNX tensor shapes. Only the tested
        # 8-core device runs two 512px CPU tiles against the shared session.
        return 2 if tile==512 and cores>=8 and os.environ.get("JTL_NX737J")=="1" else 1
    return 3 if cores>=16 else 2 if cores>=8 else 1


