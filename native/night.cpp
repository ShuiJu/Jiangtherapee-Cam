#include <android/bitmap.h>
#include <pthread.h>
#include "direct_jpeg_look.hpp"
#include <android/asset_manager_jni.h>
#include <android/log.h>
#include <fcntl.h>
#include <jni.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/system_properties.h>
#include <unistd.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <future>
#include <functional>
#include <mutex>
#include <optional>
#include <string_view>
#include <vector>

#include <chrono>
#include <cstdint>
#include <memory>
#include "compact.hpp"
#include "night_scratch.hpp"
#include "n7_render.hpp"
#include "n7_preview.hpp"
#include "n7_dng_raster.hpp"
#include "n7_dng_stream.hpp"
#include "n7_preview_grid.hpp"
using namespace std;
using U=unsigned;
using Clock=chrono::steady_clock;
double now(){return chrono::duration<double,milli>(Clock::now().time_since_epoch()).count();}
void check(bool b,const char*m){if(!b) throw runtime_error(m);}
struct Map{
 void* data;size_t size;
 Map(string p,size_t n):size(n){
 int fd=open(p.c_str(),O_RDONLY|O_CLOEXEC);struct stat st;
 check(fd>=0,"Night input missing");
 bool ok=!fstat(fd,&st)&&size_t(st.st_size)==n;
 data=ok?mmap(nullptr,n,PROT_READ,MAP_PRIVATE,fd,0):MAP_FAILED;close(fd);
 check(data!=MAP_FAILED,"Night input length");
 }
 ~Map(){munmap(data,size);}
};
struct Frame{
 unique_ptr<Map> buf;n7::Levels lev{};bool compact;
 Frame(string p,size_t n){
 compact=access((p+".levels").c_str(),F_OK)==0;
 if(compact){Map l(p+".levels",20);memcpy(&lev,l.data,20);check(lev.valid(),"Night levels");}
 buf=make_unique<Map>(p+(compact?".u16":".f32"),n*(compact?2:4));
 }
 inline float get(int i,int c) const{
 return compact?(((uint16_t*)buf->data)[i]-lev.black[c])/(lev.white-lev.black[c]):((float*)buf->data)[i];
 }
};
struct Rect{U x,y,w,h;};
class Output {
public:
    Output(JNIEnv* env, jobject bitmap, U width, U height, int flip, const double* matrix,
           const n7::RenderCalibration& calibration)
        : env(env), bitmap(bitmap), width(width), height(height), flip(flip),
          preview(matrix, calibration.exposure), calibration(calibration) {
        check(!AndroidBitmap_getInfo(env, bitmap, &info) && info.format == ANDROID_BITMAP_FORMAT_RGBA_8888
            && n7::previewSize(flip>=5 ? height : width, flip>=5 ? width : height, info.width, info.height)
            && info.stride >= 4 * info.width,
            "Invalid N7 output bitmap");
        reduced = info.width*uint64_t(info.height) < uint64_t(width)*height;
        if (reduced && calibration.mapCount) {
            // Reserve before locking. No preview allocations in the tile writer.
            try { rowGains.reserve(width); } catch (const std::bad_alloc&) { return; }
        }
        if (AndroidBitmap_lockPixels(env, bitmap, reinterpret_cast<void**>(&pixels))) {
            if (!reduced) throw std::runtime_error("Cannot lock output bitmap");
            if (env->ExceptionCheck()) env->ExceptionClear();
            pixels=nullptr;
        }
    }
    ~Output() { if (pixels) AndroidBitmap_unlockPixels(env, bitmap); }
    void completed(const std::string& job) const {
        if (!reduced || !pixels) return;
        try {
            int fd=open((job+"/n7-preview-ok").c_str(),O_WRONLY|O_CREAT|O_EXCL,0600);
            if (fd>=0) close(fd);
        } catch (const std::bad_alloc&) {} // No marker means no embedded thumbnail.
    }
    void paste(Rect core, const std::vector<float>& rgb) {
        if (!pixels) return;
        const U stride = core.w * 2, plane = stride * core.h * 2;
        const n7::PreviewAxis cols{width, flip>=5 ? info.height : info.width};
        const n7::PreviewAxis rows{height, flip>=5 ? info.width : info.height};
        const U left=cols.first(core.x*2), right=cols.first((core.x+core.w)*2);
        const U bottom=rows.first((core.y+core.h)*2);
        for (U py=rows.first(core.y*2); py<bottom; ++py) {
            const U y=rows.sample(py);
            if (calibration.mapCount) calibration.gains(y, 2*core.x, stride, rowGains);
            for (U px=left; px<right; ++px) {
                const U x=cols.sample(px);
                const size_t i = size_t(y-2*core.y)*stride + x-2*core.x;
                U dx=px, dy=py;
                if (flip == 3) { dx=cols.target-1-px; dy=rows.target-1-py; }
                if (flip == 5) { dx=py; dy=cols.target-1-px; }
                if (flip == 6) { dx=rows.target-1-py; dy=px; }
                auto* dst = pixels + size_t(dy)*info.stride + 4*dx;
                const auto* gain = calibration.mapCount ? &rowGains[x-2*core.x] : nullptr;
                preview.pixel(rgb[i], rgb[i+plane], rgb[i+2*plane], dst, gain);
            }
        }
    }
private:
    JNIEnv* env;
    jobject bitmap;
    U width, height;
    int flip;
    AndroidBitmapInfo info{};
    bool reduced = false;
    uint8_t* pixels = nullptr;
    n7::Preview preview;
    const n7::RenderCalibration& calibration;
    std::vector<std::array<float, 3>> rowGains;
};
struct Tile{int x,y,sx,sy,w,h;};
struct Engine{
 night::Scratch scratch;
 int w,h,gw,gh,red,side,core;
 float noise[160];array<string,night::Scratch::Frames> frames;vector<Tile> tiles;
 unique_ptr<Map> motion;
 float enc[65537];
 Engine(string path,int W,int H,int r,int S,const float* ns):scratch(S),w(W),h(H),gw((w+15)/16),gh((h+15)/16),red(r),side(S),core(S*2-144){
 check(w>=16&&h>=16&&!(w%2)&&!(h%2)&&w*int64_t(h)<=64000000&&r>=0&&r<4&&core>0,"Night geometry");
 for(int i=0;i<=65536;i++)enc[i]=asinhf(i*(40.f/65536));
 copy_n(ns,160,noise);
 for(float f:noise)check(isfinite(f)&&f>0,"Night noise");
 motion=make_unique<Map>(path+"/n7-classic.bin",20+20*gw*gh*8);
 for(int f=0;f<20;f++){
 check(((uint8_t*)motion->data)[f]==1,"Night requires all frames");
 frames[f]=path+"/"+to_string(f);}
 for(int y=0;y<h;y+=core)for(int x=0;x<w;x+=core){
 int sx=clamp(x-72,0,max(0,w-side*2)),sy=clamp(y-72,0,max(0,h-side*2));
 tiles.push_back({x,y,sx,sy,min(core,w-x),min(core,h-y)});}
 }
 float code(float a)const{
 if(!(a>=0&&a<1))return asinhf(a*40);
 float t=a*65536;int i=int(t);return enc[i]+(enc[i+1]-enc[i])*(t-i);
 }
 void pack(int index,float* dst){
 auto t=tiles.at(index);int W=w/2,H=h/2;
 scratch.pack([&](int f,float* tmp,float* sm){
 int a=f==9?0:f==0?9:f;
 // The five pack lanes are the only map owners. Each releases its frame
 // before opening the next, including when packing overlaps inference.
 const Frame frame(frames[a],size_t(w)*h);
 auto field=(float*)((char*)motion->data+20)+a*gw*gh*2;
 auto n=noise+a*8;
 // Blur each CFA plane once in two passes, including displaced samples.
 int stride=side+48,x0=t.sx/2-24,y0=t.sy/2-24;
 auto reflect=[](int v,int l){v=abs(v)%(2*l-2);return min(v,2*l-2-v);};
 auto avg=[](float a,float b,float c,float d,float e){return ((a+e)+4*(b+d)+6*c)*(1.f/16);};
 for(int y=-2;y<stride+2;y++){
 int row=reflect(y+y0,H)*2*w;
 for(int c=0;c<4;c++){
 auto get=[&](int x){return frame.get(row+reflect(x+x0,W)*2+(c&1)+(c>>1)*w,c);};
 float b=get(-2),d=get(-1),e=get(0),g=get(1);
 for(int x=0;x<stride;x++){float q=get(x+2);tmp[((y+2)*stride+x)*4+c]=avg(b,d,e,g,q);b=d;d=e;e=g;g=q;}
 }}
 for(int i=0;i<stride*stride*4;i++){
 auto p=tmp+i;int k=stride*4;
 sm[i]=avg(p[0],p[k],p[2*k],p[3*k],p[4*k]);}
 for(int j=0;j<side;j++)for(int i=0;i<side;i++){
 int x=t.sx/2+i,y=t.sy/2+j;
 float* p=dst+12*((f*side+((red&2)?side-1-j:j))*side+((red&1)?side-1-i:i));
 float gx=clamp((x+.5f)/8-.5f,0.f,float(gw-1)),gy=clamp((y+.5f)/8-.5f,0.f,float(gh-1));
 int l=int(gx),b=int(gy),r=min(l+1,gw-1),d=min(b+1,gh-1);gx-=l;gy-=b;
 auto shift=[&](int c){auto q=field+c;return .5f*((1-gy)*((1-gx)*q[2*(b*gw+l)]+gx*q[2*(b*gw+r)])+gy*((1-gx)*q[2*(d*gw+l)]+gx*q[2*(d*gw+r)]));};
 float X=x+shift(0),Y=y+shift(1);
 if(x>=W||y>=H||!(X>=-.5f&&Y>=-.5f&&X<W-.5f&&Y<H-.5f)){fill_n(p,12,0);continue;}
 int u=int(X+.5f),v=int(Y+.5f);
 bool sat=false;
 for(int k=0;k<4;k++){
 int c=red^k;
 float val=frame.get((2*v+c/2)*w+2*u+(c&1),c);
 sat|=val>=1;
 float mu=0;
 if(unsigned(u-x0)<unsigned(stride)&&unsigned(v-y0)<unsigned(stride))mu=sm[((v-y0)*stride+u-x0)*4+c];
 else{constexpr int a[]={1,4,6,4,1};for(int dy=-2;dy<=2;dy++)for(int dx=-2;dx<=2;dx++)mu+=frame.get((2*reflect(v+dy,H)+c/2)*w+2*reflect(u+dx,W)+(c&1),c)*(a[dy+2]*a[dx+2]/256.f);}
 p[k]=code(val);p[k+4]=code(sqrtf(n[c+4]+n[c]*max(0.f,mu)));}
 p[8]=(red&1)?X-u:u-X;p[9]=(red&2)?Y-v:v-Y;p[10]=1;p[11]=sat;
 }});
 }
 vector<float> decode(int index,const float* src){
 auto t=tiles.at(index);int n=t.w*t.h;vector<float> rgb(n*3);
 for(int y=0;y<t.h;y++)for(int x=0;x<t.w;x++){
 int i=x+t.x-t.sx,j=y+t.y-t.sy;
 if(red&1)i=2*side-1-i;if(red&2)j=2*side-1-j;
 auto p=src+12*((j/2)*side+i/2)+2*(j&1)+(i&1);
 for(int c=0;c<3;c++){float z=p[4*c];check(isfinite(z),"Night nonfinite");rgb[c*n+y*t.w+x]=.025f*sinhf(clamp(z,-7.f,7.f));}}
 return rgb;
 }
};
extern "C" JNIEXPORT jint JNICALL Java_com_prismraw_camera_NightNet_packLanes(JNIEnv*,jclass){
 return night::Scratch::Lanes;
}
extern "C" JNIEXPORT jdoubleArray JNICALL Java_com_prismraw_camera_NightNet_process(JNIEnv* e,jobject obj,jstring folder,jint w,jint h,jint flip,jintArray phase,jfloatArray noise,jdoubleArray color,jfloat exposure,jobject bitmap,jobject in,jobject next,jobject out,jint side){
 try{
 check(folder&&phase&&noise&&color&&in&&next&&out,"Night missing input");
 check(w>=16&&h>=16&&w<=16384&&h<=16384&&!((w|h)&1)&&int64_t(w)*h<=64000000
       &&(side==night::Scratch::Side||side==night::Scratch::CpuSide)
       &&(flip==0||flip==3||flip==5||flip==6),"Night geometry");
 double start=now();auto ptr=e->GetStringUTFChars(folder,nullptr);if(!ptr)return nullptr;
 auto release=[&](const char* text){e->ReleaseStringUTFChars(folder,text);};
 unique_ptr<const char,decltype(release)> chars(ptr,release);
 string path(ptr);chars.reset();
 array<int,4> cfa;float ns[160];double matrix[9];
 check(e->GetArrayLength(phase)==4&&e->GetArrayLength(noise)==160&&e->GetArrayLength(color)==9,"Night metadata");
 e->GetIntArrayRegion(phase,0,4,cfa.data());e->GetFloatArrayRegion(noise,0,160,ns);e->GetDoubleArrayRegion(color,0,9,matrix);
 if(e->ExceptionCheck())return nullptr;
 int red=find(cfa.begin(),cfa.end(),0)-cfa.begin();
 check(red<4&&cfa[red^3]==2&&cfa[red^1]==1&&cfa[red^2]==1,"Night CFA");
 auto klass=e->GetObjectClass(obj);if(!klass)return nullptr;
 auto run=e->GetMethodID(klass,"invoke","(II)V");
 if(!run)return nullptr;
 const size_t outputBytes=size_t(side)*side*12*sizeof(float),inputBytes=outputBytes*night::Scratch::Frames;
 auto address=[&](jobject buf,size_t bytes){
 check(e->GetDirectBufferCapacity(buf)==jlong(bytes),"Night buffers");
 auto p=static_cast<float*>(e->GetDirectBufferAddress(buf));
 check(p&&uintptr_t(p)%alignof(float)==0,"Night direct buffer");return p;};
 float* inputs[]={address(in,inputBytes),address(next,inputBytes)};auto result=address(out,outputBytes);
 // Slices can overlap at different base addresses. Only processSingle shares an input.
 auto separate=[](const float* a,size_t na,const float* b,size_t nb){
    auto x=uintptr_t(a),y=uintptr_t(b);return x<=y?y-x>=na:x-y>=nb;};
 const bool overlap=!e->IsSameObject(in,next);
 check(!overlap||separate(inputs[0],inputBytes,inputs[1],inputBytes),"Night input alias");
 for(auto input:inputs)check(separate(input,inputBytes,result,outputBytes),"Night output alias");
 Engine engine(path,w,h,red,side,ns);
 n7::RenderCalibration cal(path+"/n7-render.bin",w,h,cfa,exposure);
 n7::DngRaster raster(path+"/result.dng",w,h);
 n7::DngStream stream(path,n7::DngStream::Producer::Night,w,h,raster.Offset);
 optional<Output> view;if(bitmap)view.emplace(e,bitmap,w,h,flip,matrix,cal);
 int count=engine.tiles.size();double net=0,wait=0,render=0,prep=now()-start;
 engine.pack(0,inputs[0]);
 for(int k=0;k<count;k++){
 future<void> futurePack;
 if(overlap&&k+1<count)futurePack=async(launch::async,[&,k]{engine.pack(k+1,inputs[(k+1)&1]);});
 double t=now();e->CallVoidMethod(obj,run,k,count);
 if(e->ExceptionCheck())return nullptr;
 net+=now()-t;t=now();
 auto tile=engine.tiles[k];auto rgb=engine.decode(k,result);
 raster.write(tile.x,tile.y,tile.w,tile.h,rgb);
 stream.written(tile.x,tile.y,tile.w,tile.h);
 if(view)view->paste({U(tile.x/2),U(tile.y/2),U(tile.w/2),U(tile.h/2)},rgb);
 render+=now()-t;t=now();
 if(futurePack.valid())futurePack.get();
 else if(k+1<count)engine.pack(k+1,inputs[0]);
 wait+=now()-t;}
 if(view)view->completed(path);
 struct rusage usage{};getrusage(RUSAGE_SELF,&usage);
 constexpr int metrics=n7::DngClipping::Metrics;
 double a[metrics]={prep,0,0,net,render,now()-start,double(usage.ru_maxrss),double(count),double(side),36,net,0,0,0,20,0,double(raster.clipped),16384,8192,57343,65535,cal.exposure,double(cal.mapCount),cal.darktableEv,cal.meterSamples,render,0,wait};
 raster.split.append(a);
 auto v=e->NewDoubleArray(metrics);if(v)e->SetDoubleArrayRegion(v,0,metrics,a);return v;
 }catch(const exception& ex){
    if(!e->ExceptionCheck())if(auto cls=e->FindClass("java/io/IOException"))e->ThrowNew(cls,ex.what());
 }catch(...){
    if(!e->ExceptionCheck())if(auto cls=e->FindClass("java/io/IOException"))e->ThrowNew(cls,"Night pack failure");
 }
 return nullptr;
}
extern "C" JNIEXPORT jdoubleArray JNICALL Java_com_prismraw_camera_NightNet_processSingle(
 JNIEnv* e,jobject obj,jstring folder,jint w,jint h,jint flip,jintArray phase,jfloatArray noise,
 jdoubleArray color,jfloat exposure,jobject bitmap,jobject in,jobject out,jint side){
 return Java_com_prismraw_camera_NightNet_process(e,obj,folder,w,h,flip,phase,noise,color,exposure,bitmap,in,in,out,side);
}

extern "C" JNIEXPORT jboolean JNICALL Java_com_prismraw_camera_CaptureColor_applyLut(
        JNIEnv* env, jclass, jobject bitmap, jintArray cube) {
    AndroidBitmapInfo info{};
    if (!cube || env->GetArrayLength(cube)!=33*33*33*3 ||
            AndroidBitmap_getInfo(env,bitmap,&info)!=ANDROID_BITMAP_RESULT_SUCCESS ||
            info.format!=ANDROID_BITMAP_FORMAT_RGBA_8888 || info.width>info.stride/4) return JNI_FALSE;
    auto table=env->GetIntArrayElements(cube,nullptr);
    if (!table) return JNI_FALSE;
    void* pixels=nullptr;
    if (AndroidBitmap_lockPixels(env,bitmap,&pixels)!=ANDROID_BITMAP_RESULT_SUCCESS) {
        env->ReleaseIntArrayElements(cube,table,JNI_ABORT);
        return JNI_FALSE;
    }
    // getPixels unpremultiplies. Reject non-opaque images before changing any pixel.
    auto data=static_cast<uint8_t*>(pixels);
    bool opaque=true;
    for (unsigned y=0; opaque && y<info.height; ++y) {
        auto row=data+size_t(y)*info.stride;
        for (unsigned x=0; x<info.width; ++x)
            if (row[4*x+3]!=255) { opaque=false; break; }
    }
    if (opaque) {
        struct Strip { uint8_t* data; unsigned width, stride, rows; const jint* table; };
        auto run=[](void* arg)->void* {
            auto s=static_cast<Strip*>(arg);
            for (unsigned y=0; y<s->rows; ++y) {
                auto row=s->data+size_t(y)*s->stride;
                for (unsigned x=0; x<s->width; ++x) direct_jpeg::apply(row+4*x,s->table);
            }
            return nullptr;
        };
        const unsigned count=info.height>=512 ? 4 : 1;
        pthread_t workers[3];
        Strip strips[4];
        unsigned started=0;
        for (unsigned i=0; i<count; ++i) {
            unsigned first=i*info.height/count, end=(i+1)*info.height/count;
            strips[i]={data+size_t(first)*info.stride,info.width,info.stride,end-first,table};
            if (i+1<count && !pthread_create(&workers[started],nullptr,run,&strips[i])) ++started;
            else run(&strips[i]);
        }
        for (unsigned i=0; i<started; ++i) pthread_join(workers[i],nullptr);
    }
    AndroidBitmap_unlockPixels(env,bitmap);
    env->ReleaseIntArrayElements(cube,table,JNI_ABORT);
    return opaque ? JNI_TRUE : JNI_FALSE;
}
