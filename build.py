"""Build the code27 client from source with pinned release runtime components.

This rebuilds Java/resources, Android RAW glue, the M9 native adapter and editable
Python payloads. Other native SDKs/models/extensions are reused, not recompiled.
"""
from pathlib import Path
import argparse,copy,hashlib,io,json,os,shutil,subprocess,sys,zipfile
ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT/'tools'))
from fetch_dependencies import prepare,digest
from build_prism_base import build_prism_base
from build_vivo_aihdr import build_vivo_aihdr

def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('--runtime-apk',required=True,type=Path)
 p.add_argument('--android-jar',type=Path,default=os.environ.get('JCAM_ANDROID_JAR'))
 p.add_argument('--build-tools',type=Path,default=os.environ.get('JCAM_BUILD_TOOLS'))
 p.add_argument('--jdk-bin',type=Path,default=os.environ.get('JCAM_JDK_BIN'))
 p.add_argument('--ndk',type=Path,default=os.environ.get('JCAM_NDK'))
 p.add_argument('--prism-deps',type=Path,help='Prism RAW workspace with the compiled Android dependencies')
 p.add_argument('--libraw-source',type=Path,help='LibRaw source used to build the Prism Android objects')
 p.add_argument('--jsr-source',type=Path,help='Optional external JSR v19.2.1 workspace overriding the bundled Classic 2x sources')
 p.add_argument('--turbojpeg-source',type=Path,help='libjpeg-turbo source directory for N7 lossless DNG and JSR preview')
 p.add_argument('--turbojpeg-lib',type=Path,help='SIMD-enabled Android arm64 static TurboJPEG library')
 p.add_argument('--vivo-aihdr-assets',type=Path,help='Optional local PD2547MA AIHDR models and OpenCL assets')
 p.add_argument('--vivo-aihdr-calibration',type=Path,help='Directory containing the four PD2547MA AEC Chromatix binaries')
 p.add_argument('--deps-dir',type=Path,default=ROOT/'.cache/java')
 p.add_argument('--out',type=Path,default=ROOT/'build')
 p.add_argument('--verify-only',action='store_true')
 p.add_argument('--keystore',type=Path)
 p.add_argument('--key-alias',default='jcam')
 args=p.parse_args();args.out.mkdir(parents=True,exist_ok=True)
 if not args.verify_only and any(path is None for path in (args.prism_deps,args.libraw_source)):
  p.error('Provide --prism-deps and --libraw-source for the mobile JSR-SF build')
 if args.vivo_aihdr_calibration and not args.vivo_aihdr_assets:
  p.error('--vivo-aihdr-calibration requires --vivo-aihdr-assets')
 if not args.verify_only and not (args.turbojpeg_source and args.turbojpeg_lib):
  p.error('Provide --turbojpeg-source and --turbojpeg-lib for N7 lossless DNG')
 spec=json.loads((ROOT/'source-manifest.json').read_text('utf8'));apk=args.runtime_apk.resolve()
 if digest(apk)!=spec['runtimeApk']['sha256']:raise ValueError('Expected the published code27 runtime APK; checksum differs')
 with zipfile.ZipFile(apk)as z:
  if z.testzip()is not None:raise ValueError('Runtime APK CRC error')
  for name,item in spec['runtimeEntries'].items():
   if hashlib.sha256(z.read(name)).hexdigest()!=item['sha256']:raise ValueError('Runtime member mismatch: '+name)
 print('Verified runtime APK and',len(spec['runtimeEntries']),'component hashes',flush=True)
 if args.verify_only:return
 for name in ['android_jar','build_tools','jdk_bin','ndk']:
  if getattr(args,name)is None:p.error('Missing --'+name.replace('_','-')+' / JCAM_'+name.upper())
  if not getattr(args,name).exists():p.error('Path does not exist for '+name)
 deps=prepare(args.deps_dir)
 cache=args.out/'tmp';cache.mkdir(exist_ok=True);env=dict(os.environ,TEMP=str(cache.resolve()),TMP=str(cache.resolve()),TMPDIR=str(cache.resolve()),PYTHONDONTWRITEBYTECODE='1')
 flags={'creationflags':0x08000000}if os.name=='nt'else{}
 def exe(folder,name):return folder/(name+'.exe'if os.name=='nt'else name)
 def run(*cmd):
  r=subprocess.run(list(map(str,cmd)),cwd=ROOT,env=env,capture_output=True,timeout=300,**flags)
  if r.returncode:raise RuntimeError((r.stdout+r.stderr).decode('utf8','replace')[-6000:])
  return r.stdout.decode('utf8','replace')
 classes=args.out/'classes';dex=args.out/'dex'
 for folder,pattern in [(classes,'*.class'),(dex,'*.dex')]:
  folder.mkdir(exist_ok=True)
  for old in folder.rglob(pattern):old.unlink()
 sources=sorted((ROOT/'app/src').rglob('*.java'));cp=os.pathsep.join(map(str,[args.android_jar,*deps]))
 run(exe(args.jdk_bin,'javac'),'-J-Dfile.encoding=UTF-8','-J-Djava.io.tmpdir='+str(cache),'-encoding','UTF-8','-source','8','-target','8','-classpath',cp,'-d',classes,*sources)
 classjar=args.out/'classes.jar';run(exe(args.jdk_bin,'jar'),'cf',classjar,'-C',classes,'.')
 java=[exe(args.jdk_bin,'java'),'-XX:ActiveProcessorCount=2','-Djava.io.tmpdir='+str(cache)]
 run(*java,'-cp',args.build_tools/'lib/d8.jar','com.android.tools.r8.D8','--lib',args.android_jar,'--min-api','29','--output',dex,classjar,*deps)
 run(exe(args.build_tools,'aapt2'),'compile','--dir',ROOT/'app/res','-o',args.out/'res.zip')
 unsigned=args.out/'package-unaligned.apk'
 run(exe(args.build_tools,'aapt2'),'link','-I',args.android_jar,'--manifest',ROOT/'app/AndroidManifest.xml','-o',unsigned,args.out/'res.zip')
 host='windows-x86_64'if os.name=='nt'else'darwin-x86_64'if sys.platform=='darwin'else'linux-x86_64';toolchain=args.ndk/'toolchains/llvm/prebuilt'/host/'bin'
 clang=toolchain/('aarch64-linux-android29-clang++.cmd'if os.name=='nt'else'aarch64-linux-android29-clang++');native=args.out/'libJCamM9.so'
 run(clang,'-shared','-fPIC','-O3','-ffast-math','-std=c++17','-static-libstdc++',ROOT/'native/m9_lut.cpp','-o',native,'-ljnigraphics')
 prism=args.out/'libprism.so'
 build_prism_base(run,exe(toolchain,'clang++'),ROOT/'native/base/prism.cpp',args.prism_deps,args.libraw_source,prism)
 run(exe(toolchain,'llvm-strip'),'--strip-unneeded',prism)
 k14=args.prism_deps/'work/k14'
 jsr_native={name:args.out/name for name in ('libJCamJsrMatch.so','libJCamJsrSf.so')}
 jsr_native['libwgpu_native.so']=k14/'lib/libwgpu_native.so'
 cc=exe(toolchain,'clang++')
 meter=ROOT/'native/darktable/auto_exposure.c'
 jsr_native['libJCamDarktableAE.so']=args.out/'libJCamDarktableAE.so'
 run(exe(toolchain,'clang'),'--target=aarch64-linux-android29','-std=c11','-O3','-ffp-contract=off',
     '-shared','-fPIC','-Wl,-z,max-page-size=16384',meter,'-o',jsr_native['libJCamDarktableAE.so'],'-lm')
 arm=['--target=aarch64-linux-android29','-std=c++17','-O3','-ffp-contract=off','-static-libstdc++','-Wl,-z,max-page-size=16384']
 run(cc,*arm,'-fPIC','-shared',ROOT/'native/jsr_sf_match.cpp',ROOT/'native/jsr_sf_tca.cpp',
     ROOT/'native/jsr_sf_registration.cpp','-o',jsr_native['libJCamJsrMatch.so'])
 run(cc,*arm,'-fPIE','-pie','-I'+str(k14/'include'),'-I'+str(args.prism_deps/'native'),ROOT/'native/jsr_sf_vulkan.cpp',
     '-L'+str(k14/'lib'),'-lwgpu_native','-o',jsr_native['libJCamJsrSf.so'])
 if args.turbojpeg_lib:
  jpeg=args.out/'libJCamJsrJpeg.so'
  run(cc,*arm,'-fPIC','-shared','-Wl,--exclude-libs,ALL','-I'+str(args.turbojpeg_source/'src'),
      ROOT/'native/jsr_sf_jpeg.cpp',args.turbojpeg_lib,'-o',jpeg)
  run(exe(toolchain,'llvm-strip'),'--strip-unneeded',jpeg)
  jsr_native[jpeg.name]=jpeg
 classic_source=args.jsr_source/'classic-src' if args.jsr_source else ROOT/'mobile-jsr-sf/classic'
 jsr_sources={name:classic_source/name for name in (
  'classic.wgsl','dsp_tables.py','stage1_bm_align.py','classic_registration_plane.py','classic_homography.py',
  'classic_projection_mesh.py','classic_residual.py','classic_sharp.py','classic_dng_profile.py',
  'classic_tca.py','classic_motion.py','classic_gpu.py','classic_guides.wgsl')}
 jsr_sources['classic_tables.json']=(args.jsr_source/'JSR_V19.2.1/resources/classic2x' if args.jsr_source else classic_source)/'classic_tables.json'
 jsr_sources['run.py']=ROOT/'mobile-jsr-sf/run.py'
 jsr_sources['n7_align.py']=ROOT/'mobile-jsr-sf/n7_align.py'
 jsr_sources['neif_aligned.py']=ROOT/'mobile-jsr-sf/neif_aligned.py'
 jsr_sources['NEIF-LICENSE.txt']=ROOT/'mobile-jsr-sf/NEIF-LICENSE.txt'
 jsr_sources['n7_dng.py']=ROOT/'mobile-jsr-sf/n7_dng.py'
 jsr_sources['dng.py']=ROOT/'mobile-jsr-sf/dng.py'
 jsr_sources['vivo_hdr_export.py']=ROOT/'mobile-jsr-sf/vivo_hdr_export.py'
 jsr_zip=args.out/'jsr-sf-runtime.zip'
 with zipfile.ZipFile(jsr_zip,'w',zipfile.ZIP_DEFLATED) as z:
  for name,f in jsr_sources.items():z.write(f,name)
 # Package editable M9 files. Large model and SDK dependencies remain byte-identical.
 m9zip=args.out/'m9-runtime.zip'
 with zipfile.ZipFile(m9zip,'w',zipfile.ZIP_DEFLATED)as z:
  for f in sorted((ROOT/'m9').rglob('*')):
   if f.is_file()and'__pycache__'not in f.parts:z.write(f,f.relative_to(ROOT/'m9').as_posix())
 def jtl_payload(original):
  files=[f for f in(ROOT/'mobile-jtl/jtl').rglob('*')if f.is_file()and'__pycache__'not in f.parts]
  with zipfile.ZipFile(io.BytesIO(original))as old:
   changed={f.relative_to(ROOT/'mobile-jtl').as_posix():f for f in files if f.relative_to(ROOT/'mobile-jtl').as_posix()not in old.namelist()or old.read(f.relative_to(ROOT/'mobile-jtl').as_posix())!=f.read_bytes()}
   if not changed:return original
   output=io.BytesIO()
   with zipfile.ZipFile(output,'w')as new:
    for info in old.infolist():new.writestr(copy.copy(info),changed.pop(info.filename).read_bytes()if info.filename in changed else old.read(info.filename))
    for name,f in changed.items():new.write(f,name)
   return output.getvalue()
 vivo_files=build_vivo_aihdr(run,cc,args.prism_deps/'work/opencv-dis',args.vivo_aihdr_assets,args.out,args.vivo_aihdr_calibration) if args.vivo_aihdr_assets else {}
 local_assets={f.relative_to(ROOT/'app').as_posix():f for f in(ROOT/'app/assets').rglob('*')if f.is_file()}
 changed={}
 with zipfile.ZipFile(apk)as original,zipfile.ZipFile(unsigned,'a',zipfile.ZIP_DEFLATED)as z:
  for f in sorted(dex.glob('*.dex')):z.write(f,f.name)
  for name in original.namelist():
   if not name.startswith(('assets/','lib/'))or name.endswith('/'):continue
   if name.startswith('assets/cloud/') or name.endswith('/libjcam_clouddng.so'):continue
   data=original.read(name)
   if name=='assets/m9-runtime.zip':data=m9zip.read_bytes()
   elif name=='assets/jtl-runtime.zip':data=jtl_payload(data)
   elif name=='lib/arm64-v8a/libJCamM9.so':data=native.read_bytes()
   elif name=='lib/arm64-v8a/libprism.so':data=prism.read_bytes()
   elif name in local_assets:data=local_assets.pop(name).read_bytes()
   z.writestr(copy.copy(original.getinfo(name)),data)
   if hashlib.sha256(data).hexdigest()!=spec['runtimeEntries'][name]['sha256']:changed[name]=hashlib.sha256(data).hexdigest()
  for name,f in local_assets.items():z.write(f,name)
  z.write(jsr_zip,'assets/jsr-sf-runtime.zip')
  z.write(meter,'assets/third-party/darktable/auto_exposure.c')
  z.write(ROOT/'LICENSE','assets/third-party/darktable/COPYING')
  if args.turbojpeg_lib:
   z.write(args.turbojpeg_source/'LICENSE.md','assets/third-party/libjpeg-turbo-LICENSE.md')
  for name,f in jsr_native.items():z.write(f,'lib/arm64-v8a/'+name,compress_type=zipfile.ZIP_STORED)
  for name,f in vivo_files.items():z.write(f,name,compress_type=zipfile.ZIP_STORED if name.startswith('lib/') else zipfile.ZIP_DEFLATED)
  if len(z.namelist())!=len(set(z.namelist())):raise ValueError('Duplicate APK member')
 aligned=args.out/'JCam-code27-unsigned.apk';run(exe(args.build_tools,'zipalign'),'-f','-p','4',unsigned,aligned);run(exe(args.build_tools,'zipalign'),'-c','-p','4',aligned);unsigned.unlink()
 output=aligned
 if args.keystore:
  if not os.environ.get('JCAM_SIGN_PASSWORD'):p.error('Set JCAM_SIGN_PASSWORD; never commit signing secrets')
  output=args.out/'JCam-code27-signed.apk';run(*java,'-jar',args.build_tools/'lib/apksigner.jar','sign','--ks',args.keystore,'--ks-key-alias',args.key_alias,'--ks-pass','env:JCAM_SIGN_PASSWORD','--key-pass','env:JCAM_SIGN_PASSWORD','--out',output,aligned)
  run(*java,'-jar',args.build_tools/'lib/apksigner.jar','verify',output)
 with zipfile.ZipFile(output)as z:
  if z.testzip()is not None:raise ValueError('Built APK CRC mismatch')
  for name,item in spec['runtimeEntries'].items():
   if name not in changed and hashlib.sha256(z.read(name)).hexdigest()!=item['sha256']:raise ValueError('Unchanged runtime member differs: '+name)
 report=dict(versionCode=27,output=output.name,sha256=digest(output),bytes=output.stat().st_size,javaSourceFiles=len(sources),sources={f.relative_to(ROOT).as_posix():digest(f)for f in sources},runtimeApkSha256=spec['runtimeApk']['sha256'],modifiedRuntimeEntries=changed,signature='user-supplied key'if args.keystore else'unsigned',scope='Source Java/resources/Prism RAW and M9 adapters + editable Python, with reused Prism Android objects and pinned runtime components')
 if vivo_files:report['vivoAihdrEntries']={name:digest(path) for name,path in vivo_files.items()}
 report['jsrSfSources']={name:digest(path) for name,path in jsr_sources.items()}
 if args.turbojpeg_lib:
  report['turbojpeg']={'archiveSha256':digest(args.turbojpeg_lib),'adapterSha256':digest(ROOT/'native/jsr_sf_jpeg.cpp')}
 (args.out/'build-report.json').write_text(json.dumps(report,indent=2),encoding='utf8');print(json.dumps({k:report[k]for k in ['output','bytes','sha256','javaSourceFiles','signature']},ensure_ascii=False),flush=True)
if __name__=='__main__':main()
