"""Build native N7 and JTL libraries for JCam 11.3."""
from pathlib import Path
import argparse
import hashlib
import os
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('targets', nargs='+', choices=['raw','n7','worker','range','qa','fast','cms','dis','night','edge'])
parser.add_argument('--ndk-bin', required=True, type=Path)
parser.add_argument('--jpeg-source', type=Path, help='Optional libjpeg-turbo source tree for RGBA capture')
parser.add_argument('--jpeg-build', type=Path, help='Matching Android arm64 PIC build containing libjpeg.a')
parser.add_argument('--litert-include', type=Path)
parser.add_argument('--runtime-apk', type=Path)
parser.add_argument('--libraw-src', type=Path)
parser.add_argument('--source-prefix', help='Optional __FILE__ prefix for matching paths in an existing CMS binary')
parser.add_argument('--work', type=Path, help='Optional existing native, neural and opencv-dis dependency tree')
parser.add_argument('--out', type=Path, default=ROOT/'build/native')
args = parser.parse_args()
NDK = args.ndk_bin.resolve()
RAW = args.libraw_src.resolve() if args.libraw_src else None
PR = args.work.resolve() if args.work else None
BUILD = args.out.resolve()
BUILD.mkdir(parents=True, exist_ok=True)
if args.litert_include: args.litert_include = args.litert_include.resolve()
if args.runtime_apk: args.runtime_apk = args.runtime_apk.resolve()
os.chdir(ROOT)
if 'worker' in args.targets and not args.litert_include:
 parser.error('worker requires --litert-include')
if 'raw' in args.targets and not RAW:
 parser.error('raw requires --libraw-src')
if set(args.targets) & {'n7', 'qa'}:
 if not (PR and RAW and args.runtime_apk):
  parser.error('n7 and qa require --work, --libraw-src and --runtime-apk')
 with zipfile.ZipFile(args.runtime_apk) as apk:
  blob=apk.read('lib/arm64-v8a/libopencv_java4.so')
  if hashlib.sha256(blob).hexdigest() != '048003cd5b07f9ebbd28856889afb3d29989ebb612e3f1d4a291fe2b68680421':
   raise ValueError('Unexpected OpenCV runtime')
  (BUILD/'obj').mkdir(exist_ok=True)
  (BUILD/'obj/libopencv_java4.so').write_bytes(blob)
def sha(p):
 return hashlib.sha256(p.read_bytes()).hexdigest()
def run(*args):
 subprocess.run(list(map(str,args)),check=True)

cc=NDK/('clang++.exe' if os.name=='nt' else 'clang++')
flags=['--driver-mode=g++','--target=aarch64-linux-android29','-std=c++17','-O3','-fPIC','-fvisibility=hidden','-DUSE_ZLIB'] + (['-I'+str(RAW)] if RAW else [])
obj=BUILD/'obj';obj.mkdir(exist_ok=True)
def rawbuild():
 objs=[]
 for p in sorted((RAW/'src').rglob('*.cpp')):
  if p.name.endswith('_ph.cpp'):continue
  f=(PR/'native' if PR else obj)/(p.stem+'.o')
  if not PR or not f.is_file() or "LIBRAW_NOTHREADS" in p.read_text(errors='replace'):
   f=obj/f.name
   run(cc,*flags,'-c',p,'-o',f)
  if f not in objs:objs.append(f)
 out=BUILD/'libJCamN7Raw.so'
 run(cc,*flags,'-shared','-static-libstdc++','-fopenmp','-static-openmp','native/raw.cpp',*objs,
     '-Wl,-z,max-page-size=16384','-Wl,--no-undefined','-Wl,--exclude-libs,ALL','-Wl,--strip-debug',
     '-llog','-lz','-o',out)
 print(out,sha(out))
def n7build(qa=False):
 n=PR/'neural';b=n/'ncnn-vulkan-build'
 out=BUILD/('obj/test-chunks.so' if qa else 'libJCamN7.so')
 run(cc,*flags, *(['-DN7_QA_SMALL_CHUNKS'] if qa else []),'-shared','-I',ROOT/'native','-I',ROOT/'native/vivo_aihdr','-I',PR/'opencv-dis/include',
    'native/n7v5.cpp',BUILD/'obj/libopencv_java4.so','-I',n/'ncnn-source/src','-I',b/'src','-Wl,--start-group',
    b/'src/libncnn.a',b/'glslang/glslang/libglslang.a',b/'glslang/SPIRV/libSPIRV.a','-Wl,--end-group',
    '-Wl,--exclude-libs,ALL','-Wl,--no-undefined','-Wl,--strip-debug','-Wl,-z,max-page-size=16384',
    '-lvulkan','-landroid','-ljnigraphics','-ldl','-llog','-lc++','-o',out)
 print(out,sha(out))
if 'raw' in args.targets:rawbuild()
if 'n7' in args.targets:n7build()


if 'qa' in args.targets:n7build(True)
if 'worker' in args.targets:
 out=BUILD/'libJCamN7Worker.so'
 run(cc,*flags,'-fPIE','-pie','-static-libstdc++','-I',args.litert_include,
     'native/worker.cpp','-Wl,-z,max-page-size=16384','-Wl,--no-undefined','-Wl,--strip-debug',
     '-ldl','-llog','-landroid','-o',out)
 print(out,sha(out))

if 'range' in args.targets:
 out=BUILD/'libjtlrange.so'
 run(cc,*flags,'-ffp-contract=off','-shared','-static-libstdc++','native/jtlrange.cpp',
     '-Wl,-z,max-page-size=16384','-Wl,--no-undefined','-Wl,--exclude-libs,ALL',
     '-Wl,--strip-debug','-o',out)
 print(out,sha(out))

if 'fast' in args.targets:
 out=BUILD/'libjtlfast.so'
 run(cc,'--driver-mode=g++','--target=aarch64-linux-android29','-std=c++17','-O3','-shared','-fPIC','-Wl,-z,max-page-size=16384','native/jtl/jtlfast.cpp','-ldl','-llog','-o',out)
 print(out,sha(out))
if 'cms' in args.targets:
 out=BUILD/'libjtlcms.so'
 cms=ROOT/'native/third_party/lcms2'
 run(cc,'--driver-mode=gcc','--target=aarch64-linux-android29','-std=c99','-O2','-shared','-fPIC',
     *(['-fmacro-prefix-map='+str(ROOT)+'='+args.source_prefix] if args.source_prefix else []),
     '-DHAVE_GMTIME_R=1','-DCMS_NO_REGISTER_KEYWORD=1','-Wl,-z,max-page-size=16384','-Wl,--no-undefined','-I',cms/'include',*sorted((cms/'src').glob('*.c')),'-lm','-o',out)
 print(out,sha(out))

if 'night' in args.targets:
 out=BUILD/'libJCamNight.so'
 jpeg=[]
 if args.jpeg_source or args.jpeg_build:
    if not (args.jpeg_source and args.jpeg_build):
        parser.error('--jpeg-source and --jpeg-build are required together')
    jpeg=['-I',args.jpeg_source/'src','-I',args.jpeg_build,'native/capture_jpeg.cpp',args.jpeg_build/'libjpeg.a']
 run(cc,'--driver-mode=g++','--target=aarch64-linux-android29','-std=c++17','-O3','-march=armv8.2-a+fp16',
     '-fPIC','-fvisibility=hidden','-shared','-static-libstdc++',
     '-Wl,-z,max-page-size=16384','-Wl,--no-undefined','-Wl,--exclude-libs,ALL',
     '-I',ROOT/'native','native/night.cpp',*jpeg,'-ljnigraphics','-o',out)
 print(out,sha(out))
if 'dis' in args.targets:
 out=BUILD/'libJCamDis.so'
 run(cc,'--driver-mode=g++','--target=aarch64-linux-android29','-std=c++17','-fno-exceptions','-fno-rtti',
     '-ffp-contract=off','-O3','-I',ROOT/'native','native/dis.cpp','-fPIC','-fvisibility=hidden',
     '-shared','-static-libstdc++','-fopenmp','-static-openmp','-Wl,-z,max-page-size=16384',
     '-Wl,--no-undefined','-Wl,--exclude-libs,ALL','-Wl,--strip-all','-Wl,-soname,libJCamDis.so','-o',out)
 print(out,sha(out))
if 'edge' in args.targets:
 out=BUILD/'libjtledge.so'
 run(NDK/('clang.exe' if os.name=='nt' else 'clang'),'--target=aarch64-linux-android29',
     '-fPIC','-O3','-shared','-Wl,-z,max-page-size=16384','-Wl,-soname,libjtledge.so',
     'native/jtl/edge.c','native/jtl/unpack.c','native/jtl/chroma.c','-lm','-o',out)
 print(out,sha(out))
