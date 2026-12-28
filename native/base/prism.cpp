#include <jni.h>
#include <chrono>
#include <android/bitmap.h>
#include <libraw/libraw.h>
#include <vector>
#include <string>
#include <sstream>
#include <stdexcept>
#include <cmath>
#include <algorithm>
#include <cstring>
#include <unistd.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <thread>
#include <omp.h>
#include <dlfcn.h>
#include <zlib.h>
#include <android/asset_manager_jni.h>
#include "spektra.h"
#include "jxl_dng.hpp"
#include "neural_decode.hpp"
#include "amaze.hpp"
#include "compact_android.hpp"
#include "../n7_preview.hpp"
#include "../n7_render.hpp"
using std::vector;
static void fail(JNIEnv*e,const std::exception&x){e->ThrowNew(e->FindClass("java/io/IOException"),x.what());}
static uint32_t be32(const unsigned char*p){return uint32_t(p[0])<<24|uint32_t(p[1])<<16|uint32_t(p[2])<<8|p[3];}
static double be64f(const unsigned char*p){uint64_t u=uint64_t(be32(p))<<32|be32(p+4);double d;memcpy(&d,&u,8);return d;}
static float be32f(const unsigned char*p){uint32_t u=be32(p);float d;memcpy(&d,&u,4);return d;}
struct Gain {int top,left,bottom,right,rp,cp,h,w;double sy,sx,oy,ox;vector<float>data;};
struct PreviewGain {
 int rows=0;
 double spacing=1., origin=0.;
 vector<float> horizontal;
};

static void previewGains(const unsigned char* data, size_t length, int width, int height,
                         PreviewGain (&gains)[4]) {
 if(length<4||be32(data)>4)throw std::runtime_error("Invalid JSR lens shading list");
 const uint32_t count=be32(data);
 size_t offset=4;
 for(uint32_t i=0;i<count;i++){
  if(length-offset<16||be32(data+offset)!=9)throw std::runtime_error("Invalid JSR lens shading opcode");
  const size_t bytes=be32(data+offset+12);
  offset+=16;
  if(bytes<76||length-offset<bytes)throw std::runtime_error("Incomplete JSR lens shading map");
  const auto* body=data+offset;
  const unsigned y=be32(body),x=be32(body+4),rows=be32(body+32),cols=be32(body+36);
  const double sy=be64f(body+40),sx=be64f(body+48),oy=be64f(body+56),ox=be64f(body+64);
  if(y>1||x>1||be32(body+8)!=unsigned(height)||be32(body+12)!=unsigned(width)||
     be32(body+16)!=0||be32(body+20)!=1||be32(body+24)!=2||be32(body+28)!=2||
     be32(body+72)!=1||rows<1||rows>256||cols<1||cols>256||bytes!=76+size_t(rows)*cols*4||
     !std::isfinite(sy)||!std::isfinite(sx)||!std::isfinite(oy)||!std::isfinite(ox)||sy<=0||sx<=0)
   throw std::runtime_error("Invalid JSR lens shading geometry");
  auto& phase=gains[y*2+x];
  if(phase.rows)throw std::runtime_error("Duplicate JSR lens shading phase");
  phase.rows=rows;phase.spacing=sy;phase.origin=oy;
  phase.horizontal.resize(size_t(rows)*(width/2));
  for(int col=0;col<width/2;col++){
   const double coord=std::clamp((((2*col+x+.5)/width)-ox)/sx,0.,double(cols-1));
   const unsigned first=unsigned(coord),next=std::min(first+1,cols-1);
   const float fraction=float(coord-first);
   for(unsigned row=0;row<rows;row++){
    const float a=be32f(body+76+4*(row*cols+first)),b=be32f(body+76+4*(row*cols+next));
    if(!std::isfinite(a)||!std::isfinite(b)||a<=0||b<=0||a>64||b>64)
     throw std::runtime_error("Invalid JSR lens shading gain");
    phase.horizontal[size_t(row)*(width/2)+col]=a+(b-a)*fraction;
   }
  }
  offset+=bytes;
 }
 if(offset!=length)throw std::runtime_error("Unexpected JSR lens shading data");
}

struct CameraRaw : LibRaw { using LibRaw::adjust_bl; };
struct Raw {
 spk_engine*spectralEngine=nullptr;
 ~Raw(){if(spectralEngine)spk_engine_destroy(spectralEngine);}
 int decoding=-1;std::unique_ptr<neural::Session> bayerNet;std::unique_ptr<neural::CompactSession> compact;
 vector<float> cameraRgb;
 jxldng::Bytes decodedTiff;CameraRaw lib;int w,h,rw,rh,top,left,flip;vector<Gain>gains;vector<float>preview,normalized;int pw=0,ph=0,step=0;uint32_t crc=0;
 int color(int y,int x){int c=lib.COLOR(y+top,x+left);return c==3?1:c;}
 void opcodes(){
  auto&lev=lib.imgdata.color.dng_levels;
  for(int stage=0;stage<3;stage++){
   auto &op=lev.rawopcodes[stage];if(!op.len)continue;const auto*p=(const unsigned char*)op.data;size_t at=4;if(op.len<4)throw std::runtime_error("Truncated DNG opcodes");uint32_t count=be32(p);if(count>256)throw std::runtime_error("Too many DNG opcodes");
   for(uint32_t i=0;i<count;i++){
    if(at+16>op.len)throw std::runtime_error("Truncated DNG opcode header");int id=be32(p+at),flags=be32(p+at+8);uint32_t n=be32(p+at+12);at+=16;if(n>op.len-at)throw std::runtime_error("Truncated DNG opcode body");const auto*b=p+at;
    if(id==9&&stage==1){
     if(n<76)throw std::runtime_error("Invalid GainMap");Gain g;g.top=be32(b);g.left=be32(b+4);g.bottom=be32(b+8);g.right=be32(b+12);int plane=be32(b+16),planes=be32(b+20);g.rp=be32(b+24);g.cp=be32(b+28);g.h=be32(b+32);g.w=be32(b+36);g.sy=be64f(b+40);g.sx=be64f(b+48);g.oy=be64f(b+56);g.ox=be64f(b+64);int mp=be32(b+72);
     if(plane!=0||planes!=1||mp!=1||g.w<1||g.h<1||g.w>256||g.h>256||n!=76+size_t(g.w)*g.h*4||g.rp<1||g.cp<1||!(g.sx>0&&g.sy>0))throw std::runtime_error("Unsupported GainMap layout");
     for(int j=0;j<g.w*g.h;j++){float v=be32f(b+76+j*4);if(!std::isfinite(v)||v<=0||v>64)throw std::runtime_error("Invalid GainMap value");g.data.push_back(v);}gains.push_back(std::move(g));
    }else if(!(flags&1))throw std::runtime_error("Unsupported required DNG opcode "+std::to_string(id));at+=n;
   }
  }
 }
 float sample(int y,int x,uint8_t* censor=nullptr){
  if(!censor&&!normalized.empty())return normalized[size_t(y)*w+x];
  int yy=y+top,xx=x+left,c=lib.COLOR(yy,xx);auto&l=lib.imgdata.color.dng_levels;
  float black=l.dng_fblack+l.dng_fcblack[c];int bh=int(l.dng_fcblack[4]),bw=int(l.dng_fcblack[5]);
  if(bh>0&&bw>0&&6+bh*bw<LIBRAW_CBLACK_SIZE)black+=l.dng_fcblack[6+(yy%bh)*bw+xx%bw];
  float white=l.dng_whitelevel[0];if(!(white>black))throw std::runtime_error("Invalid per-file black/white levels");
  const auto code=lib.imgdata.rawdata.raw_image[size_t(yy)*(lib.imgdata.sizes.raw_pitch/2)+xx];
  float v=(code-black)/(white-black);
  if(censor){*censor=code>=white?1:code==0?2:0;return v;}
  return applyLensGain(y,x,v);
 }
 float applyLensGain(int y,int x,float value=1.f) const {
  for(const auto&g:gains)if(y>=g.top&&y<g.bottom&&x>=g.left&&x<g.right&&(y-g.top)%g.rp==0&&(x-g.left)%g.cp==0){
   double gx=std::clamp(((x+.5)/w-g.ox)/g.sx,0.,double(g.w-1)),gy=std::clamp(((y+.5)/h-g.oy)/g.sy,0.,double(g.h-1));int ix=int(gx),iy=int(gy),jx=std::min(ix+1,g.w-1),jy=std::min(iy+1,g.h-1);float a=gx-ix,b=gy-iy;
   value*=((1-a)*g.data[iy*g.w+ix]+a*g.data[iy*g.w+jx])*(1-b)+((1-a)*g.data[jy*g.w+ix]+a*g.data[jy*g.w+jx])*b;
  }return value;
 }
 float channel(int y,int x,int c){
  if(!cameraRgb.empty())return cameraRgb[(size_t(y)*w+x)*3+c];
  if(color(y,x)==c)return sample(y,x);float sum=0,weight=0;
  for(int dy=-1;dy<=1;dy++)for(int dx=-1;dx<=1;dx++){int yy=y+dy,xx=x+dx;if(yy<0||xx<0||yy>=h||xx>=w||color(yy,xx)!=c)continue;float wt=(dx==0||dy==0)?1.f:.5f;sum+=sample(yy,xx)*wt;weight+=wt;}
  if(weight==0)throw std::runtime_error("Unsupported CFA edge");return sum/weight;
 }
 void normalize(){if(!normalized.empty())return;vector<float>v(size_t(w)*h);for(int y=0;y<h;y++)for(int x=0;x<w;x++)v[size_t(y)*w+x]=sample(y,x);normalized=std::move(v);}
 void cache(){if(!preview.empty())return;normalize();step=std::max(1,(std::max(w,h)+1023)/1024);pw=(w+step-1)/step;ph=(h+step-1)/step;preview.resize(size_t(pw)*ph*3);
  for(int y=0;y<h;y++)for(int x=0;x<w;x++){int px=x/step,py=y/step;float*o=&preview[(size_t(py)*pw+px)*3];for(int c=0;c<3;c++)o[c]+=channel(y,x,c);}
  for(int y=0;y<ph;y++)for(int x=0;x<pw;x++){float n=std::min(step,w-x*step)*std::min(step,h-y*step);for(int c=0;c<3;c++)preview[(size_t(y)*pw+x)*3+c]/=n;}
 }
};
extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_NativeRaw_packJxl(JNIEnv* e,jclass,jint source,jint output,jobject buffer,jint stride,jint width,jint height){
 try{
  auto* pixels=static_cast<const uint8_t*>(e->GetDirectBufferAddress(buffer));auto size=e->GetDirectBufferCapacity(buffer);
  jxldng::check(pixels&&size>0&&stride>0&&width>0&&height>0,"Missing sensor buffer");
  auto data=jxldng::pack(source,pixels,size,stride,width,height);
  size_t pos=0;while(pos<data.size()){ssize_t n=write(output,data.data()+pos,data.size()-pos);if(n<0&&errno==EINTR)continue;jxldng::check(n>0,"JPEG XL DNG write failed");pos+=n;}
 }catch(const std::exception& ex){fail(e,ex);}
}
extern "C" JNIEXPORT jlong JNICALL Java_com_prismraw_camera_NativeRaw_open(JNIEnv*e,jclass,jint fd){try{auto*r=new Raw();try{
  std::string path="/proc/self/fd/"+std::to_string(fd);int code;if(jxldng::compressed(fd)){r->decodedTiff=jxldng::unpack(fd);code=r->lib.open_buffer(r->decodedTiff.data(),r->decodedTiff.size());}else code=r->lib.open_file(path.c_str());if(code)throw std::runtime_error(libraw_strerror(code));auto&d=r->lib.imgdata;
  if(!d.idata.dng_version||d.idata.colors!=3||d.idata.filters<1000)throw std::runtime_error("Only Bayer DNG is supported");
  constexpr uint64_t maxBayerPixels=64000000; // Up to 2x on both axes from a 16 MP capture.
  if(d.sizes.raw_width>12000||d.sizes.raw_height>12000||uint64_t(d.sizes.raw_width)*d.sizes.raw_height>maxBayerPixels)
   throw std::runtime_error("DNG exceeds bounded decoder size");
  code=r->lib.unpack();if(code)throw std::runtime_error(libraw_strerror(code));if(!d.rawdata.raw_image)throw std::runtime_error("No integer CFA data");
  r->w=d.sizes.width;r->h=d.sizes.height;r->rw=d.sizes.raw_width;r->rh=d.sizes.raw_height;r->top=d.sizes.top_margin;r->left=d.sizes.left_margin;r->flip=d.sizes.flip;
  if(r->w<4||r->h<4)throw std::runtime_error("Invalid active area");r->opcodes();r->crc=crc32(0,0,0);for(int y=0;y<r->rh;y++)r->crc=crc32(r->crc,(Bytef*)(d.rawdata.raw_image+size_t(y)*d.sizes.raw_pitch/2),r->rw*2);
  return reinterpret_cast<jlong>(r);
 }catch(...){delete r;throw;}}catch(const std::exception&x){fail(e,x);return 0;}}
static jintArray writeMosaic(JNIEnv* e,jlong handle,jstring output,jstring censor,jstring sensorCodes=nullptr){
 try {
  auto* raw=reinterpret_cast<Raw*>(handle);
  const char* path=e->GetStringUTFChars(output,nullptr);
  if(!path)return nullptr;
  FILE* file=fopen(path,"wb");e->ReleaseStringUTFChars(output,path);
  if(!file)throw std::runtime_error("Cannot create temporary sensor plane");
  FILE* flags=nullptr;
  if(censor){
   const char* flagPath=e->GetStringUTFChars(censor,nullptr);
   if(flagPath){flags=fopen(flagPath,"wb");e->ReleaseStringUTFChars(censor,flagPath);}
   if(!flags){fclose(file);throw std::runtime_error("Cannot create temporary clipping plane");}
  }
  FILE* codes=nullptr;
  if(sensorCodes){
   const char* codesPath=e->GetStringUTFChars(sensorCodes,nullptr);
   if(codesPath){codes=fopen(codesPath,"wb");e->ReleaseStringUTFChars(sensorCodes,codesPath);}
   if(!codes){if(flags)fclose(flags);fclose(file);throw std::runtime_error("Cannot create Classic sensor plane");}
  }
  bool ok=true;
  try {
   std::vector<float> row(raw->w);
   std::vector<uint8_t> mask(flags?raw->w:0);
   auto& input=raw->lib.imgdata;
   for(int y=0;y<raw->h;y++){
    for(int x=0;x<raw->w;x++)row[x]=raw->sample(y,x,flags?&mask[x]:nullptr);
    const auto* sensor=input.rawdata.raw_image+size_t(y+raw->top)*(input.sizes.raw_pitch/2)+raw->left;
    if(fwrite(row.data(),sizeof(float),row.size(),file)!=row.size()||
       (flags&&fwrite(mask.data(),1,mask.size(),flags)!=mask.size())||
       (codes&&fwrite(sensor,sizeof(uint16_t),row.size(),codes)!=row.size())){ok=false;break;}
   }
  }catch(...){if(codes)fclose(codes);if(flags)fclose(flags);fclose(file);throw;}
  if(codes)ok=(fclose(codes)==0)&&ok;
  if(flags)ok=(fclose(flags)==0)&&ok;
  if(fclose(file)!=0||!ok)throw std::runtime_error("Incomplete temporary sensor plane");
  jint phase[4]={raw->color(0,0),raw->color(0,1),raw->color(1,0),raw->color(1,1)};
  auto result=e->NewIntArray(4);if(result)e->SetIntArrayRegion(result,0,4,phase);return result;
 }catch(const std::exception& x){fail(e,x);return nullptr;}
}
extern "C" JNIEXPORT jintArray JNICALL Java_com_prismraw_camera_NativeRaw_k14Mosaic(JNIEnv* e,jclass,jlong h,jstring output){
 return writeMosaic(e,h,output,nullptr);
}
extern "C" JNIEXPORT jintArray JNICALL Java_com_prismraw_camera_NativeRaw_n7Mosaic(JNIEnv* e,jclass,jlong h,jstring output,jstring censor,jstring sensorCodes){
 return writeMosaic(e,h,output,censor,sensorCodes);
}
extern "C" JNIEXPORT jstring JNICALL Java_com_prismraw_camera_NativeRaw_classicSpec(JNIEnv* e,jclass,jlong handle){
 try {
  auto& lib=reinterpret_cast<Raw*>(handle)->lib;
  auto& color=lib.imgdata.color;
  const auto& raw=lib.imgdata.rawdata.color;
  unsigned previous=color.black,channels[LIBRAW_CBLACK_SIZE];
  std::memcpy(channels,color.cblack,sizeof(channels));
  lib.adjust_bl();
  unsigned adjusted[4];
  std::copy_n(color.cblack,4,adjusted);
  color.black=previous;
  std::memcpy(color.cblack,channels,sizeof(channels));
  const bool perChannel=std::all_of(raw.linear_max,raw.linear_max+4,[](auto level){return level>0;});
  if(!std::isfinite(raw.cam_mul[1])||raw.cam_mul[1]<=0)throw std::runtime_error("Invalid RAW white balance");
  std::ostringstream json;
  json.precision(10);
  json<<"[";
  for(int phase=0;phase<4;phase++){
   const int c=lib.COLOR(phase/2,phase%2);
   const auto black=adjusted[c];
   auto white=perChannel?unsigned(raw.linear_max[c]):raw.maximum;
   if(white<=black)white=raw.maximum;
   if(white<=black||white>65535)throw std::runtime_error("Invalid Classic black/white levels");
   const float wb=raw.cam_mul[c];
   if(c!=3&&(!std::isfinite(wb)||wb<=0))throw std::runtime_error("Invalid RAW white balance");
   json<<(phase?",":"")<<"["<<black<<","<<white-black<<","<<(wb>0?double(wb)/raw.cam_mul[1]:1.)<<"]";
  }
  json<<"]";
  return e->NewStringUTF(json.str().c_str());
 }catch(const std::exception& x){fail(e,x);return nullptr;}
}
extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_NativeRaw_close(JNIEnv*,jclass,jlong h){delete reinterpret_cast<Raw*>(h);}
extern "C" JNIEXPORT jstring JNICALL Java_com_prismraw_camera_NativeRaw_jsrPreview(
 JNIEnv* e,jclass,jint rawFd,jint lutFd,jint outputFd,jint width,jint height,jint redPhase,jdoubleArray colorMatrix,jdouble unit) {
 try {
  if(width<64||height<64||((width|height)&1)||uint64_t(width)*height>64000000||
      !colorMatrix||e->GetArrayLength(colorMatrix)!=9||!std::isfinite(unit)||unit<=0)
   throw std::runtime_error("Invalid JSR preview size");
  if(redPhase<0||redPhase>3)throw std::runtime_error("Invalid JSR preview CFA");
  jdouble matrix[9];
  e->GetDoubleArrayRegion(colorMatrix,0,9,matrix);
  using Clock=std::chrono::steady_clock;
  auto started=Clock::now();
  struct Team {
   int previous=omp_get_max_threads(), size=std::min(6,previous);
   Team(){omp_set_num_threads(size);}
   ~Team(){omp_set_num_threads(previous);}
  } team;
  constexpr size_t entries=65536, lutBytes=4*entries*sizeof(float);
  using Mapping=std::unique_ptr<void,std::function<void(void*)>>;
  auto map=[](int fd,size_t bytes,int prot,int flags){
   auto* addr=mmap(nullptr,bytes,prot,flags,fd,0);
   if(addr==MAP_FAILED)throw std::runtime_error("Could not map JSR preview data");
   return Mapping(addr,[bytes](void* p){munmap(p,bytes);});
  };
  const size_t pixels=size_t(width)*height, outputBytes=pixels*3;
  struct stat lutInfo{};
  const size_t maxLutBytes=lutBytes+4+4*(16+76+256*256*4);
  if(fstat(lutFd,&lutInfo)!=0||lutInfo.st_size<off_t(lutBytes)||lutInfo.st_size>off_t(maxLutBytes))
   throw std::runtime_error("Invalid JSR preview lookup table size");
  auto lut=map(lutFd,size_t(lutInfo.st_size),PROT_READ,MAP_PRIVATE);
  PreviewGain gains[4];
  if(lutInfo.st_size>off_t(lutBytes))
   previewGains(static_cast<const unsigned char*>(lut.get())+lutBytes,
                size_t(lutInfo.st_size)-lutBytes,width,height,gains);
  auto input=map(rawFd,pixels*sizeof(uint16_t),PROT_READ,MAP_PRIVATE);
  auto* raw=static_cast<const uint16_t*>(input.get());
  auto* linear=static_cast<const float*>(lut.get());
  auto normalized=std::unique_ptr<float[]>(new float[pixels]);
  int readyRows=0;
  auto waitTime=Clock::duration::zero();
  auto prepareRows=[&](int end){
   auto waitStart=Clock::now();
   auto required=off_t(end)*width*sizeof(uint16_t);
   for(;;){
    struct stat info{};
    if(fstat(rawFd,&info)!=0)throw std::runtime_error("Could not inspect JSR RAW stream");
    if(static_cast<uint64_t>(info.st_size)>=required)break;
    if(Clock::now()-waitStart>std::chrono::seconds(30))
     throw std::runtime_error("Incomplete JSR RAW stream");
    std::this_thread::sleep_for(std::chrono::milliseconds(3));
   }
   waitTime+=Clock::now()-waitStart;
   #pragma omp parallel for schedule(static)
   for(int y=readyRows;y<end;y++){
    const auto* phase=linear+(y&1)*2*entries;
    size_t base=size_t(y)*width;
    for(int x=0;x<width;x+=2){
     normalized[base+x]=phase[raw[base+x]];
     normalized[base+x+1]=phase[entries+raw[base+x+1]];
    }
    for(int parity=0;parity<2;parity++){
     const auto& gain=gains[(y&1)*2+parity];
     if(!gain.rows)continue;
     const double coord=std::clamp((((y+.5)/height)-gain.origin)/gain.spacing,0.,double(gain.rows-1));
     const int first=int(coord),next=std::min(first+1,gain.rows-1);
     const float fraction=float(coord-first);
     const float* a=gain.horizontal.data()+size_t(first)*(width/2);
     const float* b=gain.horizontal.data()+size_t(next)*(width/2);
     for(int col=0;col<width/2;col++)
      normalized[base+2*col+parity]*=a[col]+(b[col]-a[col])*fraction;
    }
   }
   readyRows=end;
  };
  unsigned cfa[2][2];
  for(int y=0;y<2;y++)for(int x=0;x<2;x++)cfa[y][x]=neural::channel(x,y,redPhase&1,redPhase>>1);
  const bool stream = width == 8192 && height == 6144;
  if (!stream) prepareRows(height);
  auto rgb=amazePlanes(normalized.get(),width,height,cfa,[](int,int){return false;},
                       stream ? std::function<void(int)>(prepareRows) : std::function<void(int)>());
  input.reset();
  const auto demosaiced=Clock::now();
  auto quantize=[](float value){
   return static_cast<uint16_t>(std::max(0.f,std::min(value,1.f))*65535.f+0.5f);
  };
  vector<uint32_t> hist(size_t(team.size)*entries);
  #pragma omp parallel
  {
   auto* bins=hist.data()+size_t(omp_get_thread_num())*entries;
   #pragma omp for schedule(static)
   for(int y=0;y<height;y++){
    size_t k=size_t(y)*width;
    for(int x=0;x<width;x++,k++){
     const bool measured=cfa[y&1][x&1]==1;
     const float value=measured?normalized[k]:rgb[pixels+k];
     ++bins[quantize(value)];
    }
   }
  }
  double rank=.99*(pixels-1);
  uint64_t cumulative=0, lowerRank=static_cast<uint64_t>(rank)+1, upperRank=static_cast<uint64_t>(std::ceil(rank))+1;
  size_t lo=entries,hi=entries-1;
  for(size_t i=0;i<entries;i++){
   for(int thread=0;thread<team.size;thread++)cumulative+=hist[size_t(thread)*entries+i];
   if(lo==entries&&cumulative>=lowerRank)lo=i;
   if(cumulative>=upperRank){hi=i;break;}
  }
  const double p99=(lo+(hi-lo)*(rank-std::floor(rank)))*unit;
  const double exposure=p99>0?.85/p99:1;
  float transform[9];
  for(int i=0;i<9;i++)transform[i]=matrix[i]*exposure;
  vector<uint8_t> curve(entries);
  for(size_t i=0;i<entries;i++){
   double x=double(i)/65535;
   curve[i]=static_cast<uint8_t>(std::lrint(255*(x<=.0031308?12.92*x:1.055*std::pow(x,1./2.4)-.055)));
  }
  if(ftruncate(outputFd,outputBytes)!=0)throw std::runtime_error("Could not allocate JSR preview");
  auto output=map(outputFd,outputBytes,PROT_READ|PROT_WRITE,MAP_SHARED);
  auto* codes=static_cast<uint8_t*>(output.get());
  #pragma omp parallel for schedule(static)
  for(int y=0;y<height;y++){
   size_t k=size_t(y)*width;
   for(int x=0;x<width;x++,k++){
    auto* pixel=codes+3*k;
    float camera[]={rgb[k],rgb[pixels+k],rgb[2*pixels+k]};
    camera[cfa[y&1][x&1]]=normalized[k];
    for(float& channel:camera)channel=quantize(channel)/65535.f;
    for(int c=0;c<3;c++){
     const auto* row=transform+3*c;
     pixel[c]=curve[quantize(row[0]*camera[0]+row[1]*camera[1]+row[2]*camera[2])];
    }
   }
  }
  const auto ms=[](auto begin,auto end){return std::chrono::duration_cast<std::chrono::milliseconds>(end-begin).count();};
  auto detail="librtprocess-amaze-fp32-"+std::to_string(team.size)+"t demosaicMs="+
              std::to_string(ms(started,demosaiced))+" waitRowsMs="+std::to_string(ms(started,started+waitTime))+
              " colorMs="+std::to_string(ms(demosaiced,Clock::now()));
  return e->NewStringUTF(detail.c_str());
 }catch(const std::exception& x){fail(e,x);return nullptr;}
}
extern "C" JNIEXPORT jstring JNICALL Java_com_prismraw_camera_NativeRaw_metadata(JNIEnv*e,jclass,jlong h){auto*r=(Raw*)h;auto&d=r->lib.imgdata;std::ostringstream o;o.precision(10);o<<"{\"width\":"<<r->w<<",\"height\":"<<r->h<<",\"flip\":"<<r->flip<<",\"crc32\":"<<r->crc<<",\"gainMaps\":"<<r->gains.size()<<",\"white\":"<<d.color.dng_levels.dng_whitelevel[0]<<",\"neutral\":[";for(int i=0;i<3;i++)o<<(i?",":"")<<d.color.dng_levels.asshotneutral[i];o<<"],\"analog\":[";for(int i=0;i<3;i++)o<<(i?",":"")<<d.color.dng_levels.analogbalance[i];o<<"],\"profiles\":[";
 for(int p=0;p<2;p++){auto&c=d.color.dng_color[p];o<<(p?",":"")<<"{\"illuminant\":"<<c.illuminant;for(int k=0;k<3;k++){o<<",\""<<(k==0?"color":k==1?"forward":"calibration")<<"\":[";for(int i=0;i<3;i++)for(int j=0;j<3;j++)o<<(i||j?",":"")<<(k==0?c.colormatrix[i][j]:k==1?c.forwardmatrix[i][j]:c.calibration[i][j]);o<<"]";}o<<"}";}o<<"]}";return e->NewStringUTF(o.str().c_str());}
extern "C" JNIEXPORT jstring JNICALL Java_com_prismraw_camera_NativeRaw_greenAudit(JNIEnv*e,jclass,jlong h){try{auto*r=(Raw*)h;vector<float>before;for(int i=0;i<4096;i++){int y=(i*131+7)%r->h,x=(i*197+11)%r->w;before.push_back(r->channel(y,x,1));}auto*raw=r->lib.imgdata.rawdata.raw_image;int stride=r->lib.imgdata.sizes.raw_pitch/2;vector<unsigned short>old;old.reserve(size_t(r->w)*r->h/2);
 for(int y=0;y<r->h;y++)for(int x=0;x<r->w;x++)if(r->color(y,x)!=1){auto&v=raw[size_t(y+r->top)*stride+x+r->left];old.push_back(v);v=65535-v;}
 double difference=0,measured=0;for(int i=0;i<4096;i++){int y=(i*131+7)%r->h,x=(i*197+11)%r->w;difference=std::max(difference,double(std::abs(before[i]-r->channel(y,x,1))));if(r->color(y,x)==1)measured=std::max(measured,double(std::abs(r->sample(y,x)-r->channel(y,x,1))));}
 size_t at=0;for(int y=0;y<r->h;y++)for(int x=0;x<r->w;x++)if(r->color(y,x)!=1)raw[size_t(y+r->top)*stride+x+r->left]=old[at++];std::ostringstream out;out<<"{\"testedSites\":4096,\"redBlueSamplesPerturbed\":"<<old.size()<<",\"maxGreenDifference\":"<<difference<<",\"measuredGreenPreservationError\":"<<measured<<"}";return e->NewStringUTF(out.str().c_str());}catch(const std::exception&x){fail(e,x);return nullptr;}}
extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_NativeRaw_prepareDecode(JNIEnv* e,jclass,jlong handle,jobject assets,jint method,jboolean full,jobject token){
 try{
  auto*r=(Raw*)handle;if(!r||method<0||method>4)throw std::runtime_error("Unknown RAW decoder");
  if(r->decoding!=method){r->preview.clear();vector<float>().swap(r->cameraRgb);r->decoding=method;}
  if(method==0||(full?!r->cameraRgb.empty():!r->preview.empty()))return;
  jfieldID flag=token?e->GetFieldID(e->GetObjectClass(token),"cancelled","Z"):nullptr;
  auto cancelled=[&](){return flag&&e->GetBooleanField(token,flag);};
  jfieldID progress=token?e->GetFieldID(e->GetObjectClass(token),"percent","I"):nullptr;
  auto stage=[&](int base,int span){return [&,base,span](int done,int total){if(progress)e->SetIntField(token,progress,base+span*done/total);return cancelled();};};
  if(cancelled())throw std::runtime_error("Cancelled RAW decode");
  r->normalize();const int bound=1024;
  int stride=full?1:std::max(1,(std::max(r->w,r->h)+bound-1)/bound);
  int w=(r->w+stride-1)/stride,h=(r->h+stride-1)/stride;
  vector<float> small;const vector<float>* mosaic=&r->normalized;
  if(stride>1){small=neural::reduced(*mosaic,r->w,r->h,stride,w,h);mosaic=&small;}
  int rx=-1,ry=-1;for(int y=0;y<2;y++)for(int x=0;x<2;x++)if(r->color(y,x)==0){rx=x;ry=y;}
  if(rx<0||r->color(1-ry,1-rx)!=2)throw std::runtime_error("Expected standard Bayer CFA");
  vector<float> rgb;
  if(method==1){
   rgb=amazeCameraRgb(*mosaic,w,h,rx,ry,stage(0,100));
  }else if(method==3||method==4){
   if(!r->compact||!r->compact->matches(method==4))r->compact=std::make_unique<neural::CompactSession>(method==4);
   rgb=r->compact->decode(AAssetManager_fromJava(e,assets),*mosaic,w,h,rx,ry,full,stage(0,100));
  }else{
   if(!r->bayerNet)r->bayerNet=neural::asset(AAssetManager_fromJava(e,assets));
   rgb=neural::bayerTiles(*r->bayerNet,*mosaic,w,h,rx,ry,full,stage(0,100));
  }
  if(progress)e->SetIntField(token,progress,100);
  if(full)r->cameraRgb=std::move(rgb);
  else{r->step=stride;r->pw=w;r->ph=h;r->preview=std::move(rgb);}
 }catch(const std::exception& error){fail(e,error);}
}
extern "C" JNIEXPORT jstring JNICALL Java_com_prismraw_camera_NativeRaw_decodeStats(JNIEnv*e,jclass,jlong h){
 auto*r=(Raw*)h;std::ostringstream o;o<<"{";
 auto emit=[&](const char* key,const neural::Session* session){
  auto*g=session?session->gpu.get():nullptr;o<<"\""<<key<<"\":\""<<(g&&g->enabled&&g->checked?"ncnn-vulkan-fp32":session?"ort-cpu-fp32":"unused")<<"\",\""<<key<<"ParityMax\":"<<(g&&std::isfinite(g->firstError)?g->firstError:-1)<<",\"" <<key<<"TileWidth\":"<<(g?g->checkedWidth:0);
 };o<<"\"amaze\":\""<<(r->decoding==1?"librtprocess-cpu-fp32":"unused")<<"\",";o<<"\"lcnn\":\""<<(r->decoding==3&&r->compact?r->compact->backend():"unused")<<"\",";o<<"\"lidn\":\""<<(r->decoding==4&&r->compact?r->compact->backend():"unused")<<"\",";emit("bayer",r->decoding==2?r->bayerNet.get():nullptr);o<<"}";return e->NewStringUTF(o.str().c_str());
}
extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_NativeRaw_dropFull(JNIEnv*,jclass,jlong handle){auto*r=(Raw*)handle;if(r)vector<float>().swap(r->cameraRgb);}
extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_NativeRaw_linearPreview(JNIEnv*e,jclass,jlong handle,jobject bitmap){void*pixels=nullptr;try{auto*r=(Raw*)handle;r->cache();AndroidBitmapInfo info;if(AndroidBitmap_getInfo(e,bitmap,&info)||info.format!=ANDROID_BITMAP_FORMAT_RGBA_F16)throw std::runtime_error("Expected float16 preview buffer");bool swapped=r->flip==5||r->flip==6;if(info.width!=unsigned(swapped?r->ph:r->pw)||info.height!=unsigned(swapped?r->pw:r->ph))throw std::runtime_error("Preview dimensions");if(AndroidBitmap_lockPixels(e,bitmap,&pixels))throw std::runtime_error("Cannot lock linear buffer");for(int y=0;y<r->ph;y++)for(int x=0;x<r->pw;x++){int dx=x,dy=y;if(r->flip==6){dx=r->ph-1-y;dy=x;}else if(r->flip==5){dx=y;dy=r->pw-1-x;}else if(r->flip==3){dx=r->pw-1-x;dy=r->ph-1-y;}auto*p=(_Float16*)((unsigned char*)pixels+size_t(dy)*info.stride+dx*8);for(int c=0;c<3;c++)p[c]=(_Float16)r->preview[(size_t(y)*r->pw+x)*3+c];p[3]=1;}AndroidBitmap_unlockPixels(e,bitmap);}catch(const std::exception&x){if(pixels)AndroidBitmap_unlockPixels(e,bitmap);fail(e,x);}}
static void mul(const double*m,const float*v,float*out){for(int i=0;i<3;i++)out[i]=float(m[i*3]*v[0]+m[i*3+1]*v[1]+m[i*3+2]*v[2]);}
// The synchronous callback reads a Java volatile field. No RAW pointer is
// accessed by the UI thread, and the local reference stays alive for this call.
struct SpectralCancel { JNIEnv*env; jobject token; jfieldID field; };
static int spectralCancelled(void*data){auto*c=static_cast<SpectralCancel*>(data);return c->token&&c->env->GetBooleanField(c->token,c->field);}
static float toneGain(float y,const double* curve){
 if(!curve||y<=0)return 1;
 double pos=std::clamp((std::log2(double(y)/.18)+6)*.5,0.,6.);
 int i=std::min(5,int(pos));double t=pos-i;const double* a=curve+4*i;
 return float(std::exp2(a[0]+t*(a[1]+t*(a[2]+t*a[3]))));
}
static void applyTone(float* c,const double* curve){
 if(!curve)return;int mask=int(curve[96]);
 if(mask&1){float y=.2880711282292934f*c[0]+.7118432178101027f*c[1]+.0000856539606040f*c[2];float g=toneGain(y,curve);for(int k=0;k<3;k++)c[k]*=g;}
 for(int k=0;k<3;k++)if(mask&(2<<k))c[k]*=toneGain(c[k],curve+(k+1)*24);
}
static void storeRgb(void* pixels,const AndroidBitmapInfo& info,int x,int y,const float* rgb){
 auto* row=static_cast<unsigned char*>(pixels)+size_t(y)*info.stride;
 if(info.format==ANDROID_BITMAP_FORMAT_RGBA_F16){
  auto* p=reinterpret_cast<_Float16*>(row)+4*x;for(int c=0;c<3;c++)p[c]=(_Float16)rgb[c];p[3]=1;
 }else{auto* p=row+4*x;for(int c=0;c<3;c++)p[c]=uint8_t(std::lround(rgb[c]*255));p[3]=255;}
}
extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_NativeRaw_spectralGraded(JNIEnv*e,jclass,jlong handle,jobject assets,jobject bitmap,jdoubleArray cameraMatrix,jdoubleArray outputMatrix,jint stock,jdouble exposure,jdouble grain,jdouble halation,jboolean scanFilm,jboolean full,jboolean accelerated,jobject cancellation,jdoubleArray tone){
 void*pixels=nullptr;spk_image result{};try{
  auto*r=(Raw*)handle;if(!r)throw std::runtime_error("Closed RAW");
  double params[115];if(tone){if(e->GetArrayLength(tone)!=115)throw std::runtime_error("Invalid tone curve");e->GetDoubleArrayRegion(tone,0,115,params);}
  const float exposed=std::exp2(exposure);SpectralCancel cancel{e,cancellation,cancellation?e->GetFieldID(e->GetObjectClass(cancellation),"cancelled","Z"):nullptr};
  if(spectralCancelled(&cancel))throw std::runtime_error("Cancelled");
  const char*stocks[]={"kodak_portra_400","kodak_gold_200","kodak_ektar_100","fujifilm_pro_400h"};
  if(stock<0||stock>=4||!std::isfinite(exposure)||std::abs(exposure)>5||!std::isfinite(grain)||grain<0||grain>2||!std::isfinite(halation)||halation<0||halation>2)throw std::runtime_error("Invalid spectral parameters");
  if(e->GetArrayLength(cameraMatrix)!=9||e->GetArrayLength(outputMatrix)!=9)throw std::runtime_error("Invalid color matrix");
  double m[9],toSrgb[9];e->GetDoubleArrayRegion(cameraMatrix,0,9,m);e->GetDoubleArrayRegion(outputMatrix,0,9,toSrgb);
  if(!r->spectralEngine&&spk_engine_create_asset_manager(AAssetManager_fromJava(e,assets),&r->spectralEngine)!=SPK_OK)throw std::runtime_error(spk_last_error_message());
  if(full)r->normalize();else r->cache();int w=full?r->w:r->pw,h=full?r->h:r->ph;
  AndroidBitmapInfo info;bool swap=r->flip==5||r->flip==6;
  if(AndroidBitmap_getInfo(e,bitmap,&info)||(info.format!=ANDROID_BITMAP_FORMAT_RGBA_8888&&info.format!=ANDROID_BITMAP_FORMAT_RGBA_F16)||info.width!=unsigned(swap?h:w)||info.height!=unsigned(swap?w:h))throw std::runtime_error("Spectral output dimensions");
  vector<float>input(size_t(w)*h*3);
  for(int y=0;y<h;y++){if(spectralCancelled(&cancel))throw std::runtime_error("Cancelled");for(int x=0;x<w;x++){float cam[3];if(full)for(int c=0;c<3;c++)cam[c]=r->channel(y,x,c);else memcpy(cam,&r->preview[(size_t(y)*w+x)*3],12);auto* dest=&input[(size_t(y)*w+x)*3];if(tone){
   float working[3];mul(params+97,cam,working);for(float& v:working)v*=exposed;
   applyTone(working,params);for(float& v:working)v/=exposed;mul(params+106,working,dest);
  }else mul(m,cam,dest);}}
  spk_params p;spk_default_params(&p);p.film_profile=stocks[stock];p.print_profile="kodak_portra_endura";p.auto_exposure=0;p.exposure_compensation_ev=exposure;p.scan_film=scanFilm;p.output_color_space=SPK_CS_PROPHOTO;p.output_cctf_encoding=0;
  p.disable_buffer_memos=full?1:0;
  // Our build preserves the upstream exact grain/glare sampler on this GPU
  // route. The engine still gates each GPU kernel and falls back to CPU.
  p.gpu_export=full&&accelerated?1:0;
  p.grain_active=grain>0;p.grain_particle_area_um2*=float(grain);p.halation_active=halation>0;p.halation_halation_amount*=float(halation);p.halation_scatter_amount*=float(halation);
  // Fixed geometry bounds GPU staging memory without the repeated large
  // margins of 2 MiP bands. Never change band geometry with free memory.
  spk_set_band_render_limits(8*1024*1024,6*1024*1024);
  spk_set_whole_frame_pixel_limit(16*1024*1024);
  spk_set_big_cores(1);
  spk_image in{input.data(),w,h,SPK_CS_PROPHOTO};spk_status status;
  if(full||!accelerated)status=spk_simulate_cancellable(r->spectralEngine,&in,&p,&result,spectralCancelled,&cancel);
  else{
   p.gpu_preview=1;p.preview_max_size=std::max(w,h);
   auto scanBefore=spk_gpu_scan_frames(),printBefore=spk_gpu_print_frames();
   status=spk_simulate_preview_cancellable(r->spectralEngine,&in,&p,&result,spectralCancelled,&cancel);
   // Upstream preview can fall back to approximate spectral LUTs. Our fallback
   // is the exact CPU integral when either required GPU integral did not run.
   if(status==SPK_OK&&(spk_gpu_scan_frames()==scanBefore||(!scanFilm&&spk_gpu_print_frames()==printBefore))){spk_image_free(&result);status=spk_simulate_cancellable(r->spectralEngine,&in,&p,&result,spectralCancelled,&cancel);}
  }
  if(status!=SPK_OK)throw std::runtime_error(spk_last_error_message());
  if(result.width!=w||result.height!=h||!result.data)throw std::runtime_error("Unexpected spectral output");
  if(AndroidBitmap_lockPixels(e,bitmap,&pixels))throw std::runtime_error("Cannot lock spectral output");
  for(int y=0;y<h;y++)for(int x=0;x<w;x++){
   float rgb[3];mul(toSrgb,&result.data[(size_t(y)*w+x)*3],rgb);for(float v:rgb)if(!std::isfinite(v))throw std::runtime_error("Nonfinite spectral output");
   float gray=std::clamp(.2126f*rgb[0]+.7152f*rgb[1]+.0722f*rgb[2],0.f,1.f),scale=1;
   for(float v:rgb){if(v<0)scale=std::min(scale,gray/(gray-v));if(v>1)scale=std::min(scale,(1-gray)/(v-gray));}
   int dx=x,dy=y;if(r->flip==6){dx=h-1-y;dy=x;}else if(r->flip==5){dx=y;dy=w-1-x;}else if(r->flip==3){dx=w-1-x;dy=h-1-y;}
   for(int c=0;c<3;c++){float v=std::clamp(gray+(rgb[c]-gray)*scale,0.f,1.f);v=v<=.0031308f?12.92f*v:1.055f*std::pow(v,1/2.4f)-.055f;rgb[c]=v;}storeRgb(pixels,info,dx,dy,rgb);
  }
  AndroidBitmap_unlockPixels(e,bitmap);pixels=nullptr;spk_image_free(&result);if(full)spk_gpu_release_resources();
 }catch(const std::exception&x){if(pixels)AndroidBitmap_unlockPixels(e,bitmap);spk_image_free(&result);fail(e,x);}
}
extern "C" JNIEXPORT jstring JNICALL Java_com_prismraw_camera_NativeRaw_spectralStats(JNIEnv*e,jclass){std::ostringstream s;s<<"{\"scanState\":"<<spk_gpu_scan_state()<<",\"scanFrames\":"<<spk_gpu_scan_frames()<<",\"printFrames\":"<<spk_gpu_print_frames()<<",\"halationFrames\":"<<spk_gpu_halation_frames()<<",\"export\":\"gpu-integrals-exact-sampler-cpu-fallback\"}";return e->NewStringUTF(s.str().c_str());}
extern "C" JNIEXPORT jstring JNICALL Java_com_prismraw_camera_NativeRaw_spectralTiming(JNIEnv*e,jclass){char timing[8192];int n=spk_stage_timings_json(timing,sizeof(timing));return e->NewStringUTF(n?timing:"{}");}
static void lut(const float*t,const float*v,float*out){int a[3];float f[3];for(int c=0;c<3;c++){float q=std::clamp(v[c],0.f,1.f)*32;a[c]=std::min(31,int(q));f[c]=q-a[c];out[c]=0;}
 for(int b=0;b<8;b++){int x=a[0]+(b&1),y=a[1]+((b>>1)&1),z=a[2]+((b>>2)&1);float w=(b&1?f[0]:1-f[0])*(b&2?f[1]:1-f[1])*(b&4?f[2]:1-f[2]);for(int c=0;c<3;c++)out[c]+=t[((z*33+y)*33+x)*3+c]*w;}}
static void process(const float*cam,const double*m,const double*p,int mode,const float*film,const double*toSrgb,float*out,const double*curve){
 float c[3];if(mode==2)c[0]=c[1]=c[2]=cam[1];else mul(m,cam,c);
 float gain=std::exp2(p[0]);for(float&v:c)v*=gain;
 applyTone(c,curve);float y=.2880711282292934f*c[0]+.7118432178101027f*c[1]+.0000856539606040f*c[2];
 // Luminance-preserving scene-to-display shoulder, explicit and shared by preview/export.
 float yp=std::max(0.f,y);float mapped=yp*(1+yp/16)/(1+yp);float factor=yp>1e-8?mapped/yp:1;
 for(float&v:c)v*=factor;
 float lum=std::clamp(mapped,0.f,1.f);float contrast=std::exp2(p[1]/100.0);float target=std::clamp((lum-.18f)*contrast+.18f,0.f,1.f);target+=float(p[2]/100.)*lum*lum*(1-lum)*.6f+float(p[3]/100.)*(1-lum)*(1-lum)*lum*.8f;
 for(float&v:c)v=(v-lum)*float(1+p[4]/100.)+target;
 // Explicit neutral-axis compression into the LUT's display-linear ProPhoto cube.
 float neutral=std::clamp(target,0.f,1.f),scale=1;for(float v:c){if(v<0)scale=std::min(scale,neutral/(neutral-v));if(v>1)scale=std::min(scale,(1-neutral)/(v-neutral));}for(float&v:c)v=neutral+(v-neutral)*scale;
 if(mode==1&&film){float f[3];lut(film,c,f);for(int i=0;i<3;i++)c[i]+=float(p[5])*(f[i]-c[i]);}
 mul(toSrgb,c,out);
 // Terminal sRGB gamut compression; encode only here, never in the working graph.
 float gray=std::clamp(.2126f*out[0]+.7152f*out[1]+.0722f*out[2],0.f,1.f);scale=1;for(int i=0;i<3;i++){float v=out[i];if(v<0)scale=std::min(scale,gray/(gray-v));if(v>1)scale=std::min(scale,(1-gray)/(v-gray));}
 for(int i=0;i<3;i++){float v=std::clamp(gray+(out[i]-gray)*scale,0.f,1.f);out[i]=v<=.0031308f?12.92f*v:1.055f*std::pow(v,1/2.4f)-.055f;}
}
extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_NativeRaw_render(JNIEnv*e,jclass,jlong handle,jobject bitmap,jdoubleArray matrix,jdoubleArray params,jint mode,jfloatArray table,jdoubleArray srgb,jboolean full){
 void*pixels=nullptr;try{auto*r=(Raw*)handle;if(!r)throw std::runtime_error("Closed RAW");double m[9],p[103],s[9];int n=e->GetArrayLength(params);if(n!=6&&n!=103)throw std::runtime_error("Invalid development parameters");e->GetDoubleArrayRegion(matrix,0,9,m);e->GetDoubleArrayRegion(params,0,n,p);e->GetDoubleArrayRegion(srgb,0,9,s);vector<float>t;if(table){if(e->GetArrayLength(table)!=33*33*33*3)throw std::runtime_error("Invalid film LUT");t.resize(33*33*33*3);e->GetFloatArrayRegion(table,0,t.size(),t.data());}
 if(!full)r->cache();int w=full?r->w:r->pw,h=full?r->h:r->ph;AndroidBitmapInfo info;if(AndroidBitmap_getInfo(e,bitmap,&info)!=0||(info.format!=ANDROID_BITMAP_FORMAT_RGBA_8888&&info.format!=ANDROID_BITMAP_FORMAT_RGBA_F16))throw std::runtime_error("Invalid output bitmap");bool swapped=r->flip==5||r->flip==6;if(info.width!=unsigned(swapped?h:w)||info.height!=unsigned(swapped?w:h))throw std::runtime_error("Invalid output dimensions");if(AndroidBitmap_lockPixels(e,bitmap,&pixels))throw std::runtime_error("Cannot lock bitmap");
 for(int y=0;y<h;y++)for(int x=0;x<w;x++){float c[3],o[3];if(full){if(mode==2){c[0]=c[2]=0;c[1]=r->channel(y,x,1);}else for(int k=0;k<3;k++)c[k]=r->channel(y,x,k);}else memcpy(c,&r->preview[(size_t(y)*w+x)*3],12);process(c,m,p,mode,t.empty()?nullptr:t.data(),s,o,n==103?p+6:nullptr);int dx=x,dy=y;if(r->flip==6){dx=h-1-y;dy=x;}else if(r->flip==5){dx=y;dy=w-1-x;}else if(r->flip==3){dx=w-1-x;dy=h-1-y;}storeRgb(pixels,info,dx,dy,o);}
 AndroidBitmap_unlockPixels(e,bitmap);pixels=nullptr;
 }catch(const std::exception&x){if(pixels)AndroidBitmap_unlockPixels(e,bitmap);fail(e,x);}}

namespace {

float captureMeter(Raw& raw, const unsigned (&cfa)[2][2], const double* cameraToSrgb, bool shade) {
 constexpr float srgbToRec2020[9]={.6274039f,.3292830f,.0433131f,.0690973f,.9195404f,.0113623f,.0163914f,.0880133f,.8955953f};
 const int stepX=2*std::max(1,raw.w/256), stepY=2*std::max(1,raw.h/192);
 const int cols=1+(raw.w-2)/stepX, rows=1+(raw.h-2)/stepY;
 vector<float> rgba(size_t(cols)*rows*4);
 for(int row=0;row<rows;row++)for(int col=0;col<cols;col++){
  float camera[3]={}, srgb[3];
  for(int dy=0;dy<2;dy++)for(int dx=0;dx<2;dx++){
   const auto c=cfa[dy][dx];
   uint8_t censor;
   camera[c]+=raw.sample(row*stepY+dy,col*stepX+dx,shade?nullptr:&censor)*(c==1?.5f:1.f);
  }
  mul(cameraToSrgb,camera,srgb);
  auto* pixel=rgba.data()+4*(size_t(row)*cols+col);
  for(int c=0;c<3;c++){
   const auto* m=srgbToRec2020+3*c;
   pixel[c]=m[0]*srgb[0]+m[1]*srgb[1]+m[2]*srgb[2];
  }
 }
 static void* library=dlopen("libJCamDarktableAE.so",RTLD_NOW|RTLD_LOCAL);
 using Meter=float (*)(const float*,int,int);
 static const auto measure=library?reinterpret_cast<Meter>(dlsym(library,"jcam_darktable_auto_exposure")):nullptr;
 if(!measure)throw std::runtime_error("Darktable exposure meter unavailable");
 const float ev=measure(rgba.data(),cols,rows);
 if(!std::isfinite(ev))throw std::runtime_error("Invalid darktable exposure");
 return ev;
}

n7::RenderCalibration captureShading(const Raw& raw, const unsigned (&cfa)[2][2]) {
 const std::array<int,4> phases{int(cfa[0][0]),int(cfa[0][1]),int(cfa[1][0]),int(cfa[1][1])};
 n7::RenderCalibration result(raw.w,raw.h,phases,1.f);
 if(raw.gains.size()!=4)return result;
 unsigned seen=0;
 for(const auto& map:raw.gains){
  if(map.top<0||map.top>1||map.left<0||map.left>1||map.bottom!=raw.h||map.right!=raw.w||
     map.rp!=2||map.cp!=2||!std::isfinite(map.sx)||!std::isfinite(map.sy)||
     !std::isfinite(map.ox)||!std::isfinite(map.oy))return result;
  const unsigned bit=1u<<(2*map.top+map.left);
  if(seen&bit)return result;
  seen|=bit;
 }
 for(const auto& map:raw.gains)
  result.addMap(2*map.top+map.left,map.h,map.w,map.sy,map.sx,map.oy,map.ox,map.data);
 return result;
}

} // namespace

extern "C" JNIEXPORT jfloat JNICALL Java_com_prismraw_camera_NativeRaw_renderCapture(
        JNIEnv* e,jclass,jlong handle,jobject bitmap,jdoubleArray matrix,jdouble exposureCompensation) {
 void* pixels=nullptr;
 try {
  if(!handle||!matrix||e->GetArrayLength(matrix)!=9)throw std::runtime_error("Invalid capture input");
  auto& raw=*reinterpret_cast<Raw*>(handle);
  double transform[9];
  e->GetDoubleArrayRegion(matrix,0,9,transform);
  unsigned cfa[2][2];
  unsigned counts[3]={};
  for(int y=0;y<2;y++)for(int x=0;x<2;x++){
   const int c=raw.color(y,x);
   if(c<0||c>2)throw std::runtime_error("Invalid capture CFA");
   cfa[y][x]=c;
   ++counts[c];
  }
  if(counts[0]!=1||counts[1]!=2||counts[2]!=1||(cfa[0][0]==1)!=(cfa[1][1]==1))
   throw std::runtime_error("Expected standard Bayer CFA");

  const int w=raw.w,h=raw.h;
  const bool swapped=raw.flip==5||raw.flip==6;
  AndroidBitmapInfo info;
  if(AndroidBitmap_getInfo(e,bitmap,&info)!=0||info.format!=ANDROID_BITMAP_FORMAT_RGBA_8888||
     info.width!=unsigned(swapped?h:w)||info.height!=unsigned(swapped?w:h))
   throw std::runtime_error("Invalid capture bitmap");
  const auto calibration=captureShading(raw,cfa);
  const bool shade=calibration.mapCount==4;
  const float ev=std::isfinite(exposureCompensation)
      ?captureMeter(raw,cfa,transform,shade)+float(exposureCompensation):0.f;
  const n7::Preview render(transform,std::exp2(ev));
  if(AndroidBitmap_lockPixels(e,bitmap,&pixels))throw std::runtime_error("Cannot lock capture bitmap");

  // Keep AMaZE's tile origin and use one overlapping strip at a time.
  constexpr int tileStep=160-32, bandRows=4*tileStep;
  const int paddedWidth=std::max(64,(w+1)&~1), paddedHeight=std::max(64,(h+1)&~1);
  const int lanes=omp_get_max_threads();
  vector<vector<std::array<float,3>>> rowsByLane(lanes);
  if(shade)for(auto& row:rowsByLane)row.resize(w);
  for(int top=0;top<h;top+=bandRows){
   const int first=std::max(0,top-tileStep), stop=std::min(top+bandRows,h);
   const int last=std::min(top+bandRows+tileStep,paddedHeight), rows=last-first;
   const size_t area=size_t(paddedWidth)*rows;
   vector<float> mosaic(area);
   for(int y=0;y<rows;y++)for(int x=0;x<paddedWidth;x++){
    uint8_t censor;
    mosaic[size_t(y)*paddedWidth+x]=raw.sample(neural::reflect(first+y,h),neural::reflect(x,w),&censor);
   }
   const auto rgb=amazePlanes(mosaic.data(),paddedWidth,rows,cfa,[](int,int){return false;});
   #pragma omp parallel num_threads(lanes)
   {
   auto& shading=rowsByLane[omp_get_thread_num()];
   #pragma omp for schedule(static)
   for(int y=top;y<stop;y++){
    if(shade)calibration.gains(y,0,w,shading);
    for(int x=0;x<w;x++){
     const size_t at=size_t(y-first)*paddedWidth+x;
     float color[3]={rgb[at],rgb[area+at],rgb[2*area+at]};
     color[cfa[y&1][x&1]]=mosaic[at];
     int dx=x,dy=y;
     if(raw.flip==6){dx=h-1-y;dy=x;}
     else if(raw.flip==5){dx=y;dy=w-1-x;}
     else if(raw.flip==3){dx=w-1-x;dy=h-1-y;}
     auto* pixel=static_cast<uint8_t*>(pixels)+size_t(dy)*info.stride+4*dx;
     render.pixel(color[0],color[1],color[2],pixel,shade?&shading[x]:nullptr);
    }
   }
   }
  }
  AndroidBitmap_unlockPixels(e,bitmap);
  return ev;
 }catch(const std::exception& error){
  if(pixels)AndroidBitmap_unlockPixels(e,bitmap);
  fail(e,error);
  return 0.f;
 }
}

extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_NativeRaw_colorInput(
        JNIEnv* env, jclass, jlong handle, jdoubleArray camera, jdoubleArray display, jobject output) {
    try {
        auto* raw = reinterpret_cast<Raw*>(handle);
        auto* dst = static_cast<_Float16*>(env->GetDirectBufferAddress(output));
        if (!raw || !dst || env->GetDirectBufferCapacity(output) != int64_t(raw->w)*raw->h*6
                || env->GetArrayLength(camera)!=9 || env->GetArrayLength(display)!=9)
            throw std::runtime_error("Invalid RAW color input");
        double toProphoto[9], toSrgb[9];
        env->GetDoubleArrayRegion(camera,0,9,toProphoto);
        env->GetDoubleArrayRegion(display,0,9,toSrgb);
        for (int y=0; y<raw->h; ++y) for (int x=0; x<raw->w; ++x) {
            float sensor[3],prophoto[3],linearSrgb[3];
            for (int c=0; c<3; ++c) sensor[c]=raw->channel(y,x,c);
            mul(toProphoto,sensor,prophoto);
            mul(toSrgb,prophoto,linearSrgb);
            for (float v : linearSrgb) *dst++ = (_Float16)std::clamp(v,0.f,1.f);
        }
    } catch(const std::exception& error) { fail(env,error); }
}
