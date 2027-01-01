#include <android/bitmap.h>
#include <cstdio>
#include <csetjmp>
#include <jpeglib.h>
#include <array>
#include <vector>
#include <memory>
#include <unistd.h>
#include <sys/stat.h>
#include <cerrno>
#include "n7_preview.hpp"
#include "n7_render.hpp"
#include "direct_jpeg_look.hpp"

namespace {
struct Error {
    jpeg_error_mgr base;
    std::jmp_buf target;
};

// Keep the jump inside this function. The caller owns all resources, including
// the compressor state, so a codec error cannot skip JNI cleanup or terminate ART.
template<class ReadRow>
bool compress(jpeg_compress_struct& jpeg, FILE* file, const AndroidBitmapInfo& info,
              ReadRow readRow) {
    Error error{};
    jpeg.err = jpeg_std_error(&error.base);
    error.base.error_exit = [](j_common_ptr c) {
        std::longjmp(reinterpret_cast<Error*>(c->err)->target, 1);
    };
    if (setjmp(error.target)) {
        jpeg_destroy_compress(&jpeg);
        return false;
    }
    jpeg_create_compress(&jpeg);
    jpeg_stdio_dest(&jpeg, file);
    jpeg.image_width = info.width;
    jpeg.image_height = info.height;
    jpeg.input_components = 4;
    jpeg.in_color_space = JCS_EXT_RGBA;
    jpeg_set_defaults(&jpeg); // YCbCr, 2x2 luma and 1x1 chroma
    jpeg_set_quality(&jpeg, 95, TRUE);
    jpeg_start_compress(&jpeg, TRUE);
    while (jpeg.next_scanline < jpeg.image_height) {
        JSAMPROW row=readRow(jpeg.next_scanline);
        if (!row) {
            jpeg_destroy_compress(&jpeg);
            return false;
        }
        jpeg_write_scanlines(&jpeg, &row, 1);
    }
    jpeg_finish_compress(&jpeg);
    jpeg_destroy_compress(&jpeg);
    return true;
}
}

extern "C" JNIEXPORT jboolean JNICALL Java_com_prismraw_camera_CaptureJpeg_encode420(
        JNIEnv* env, jclass, jobject bitmap, jstring path) {
    AndroidBitmapInfo info{};
    if (AndroidBitmap_getInfo(env, bitmap, &info) || info.format != ANDROID_BITMAP_FORMAT_RGBA_8888 ||
        !info.width || !info.height || info.stride < 4ull * info.width) return JNI_FALSE;
    const char* name = env->GetStringUTFChars(path, nullptr);
    if (!name) return JNI_FALSE;
    FILE* file = fopen(name, "wb");
    env->ReleaseStringUTFChars(path, name);
    if (!file) return JNI_FALSE;
    void* pixels = nullptr;
    bool ok = false;
    if (!AndroidBitmap_lockPixels(env, bitmap, &pixels)) {
        jpeg_compress_struct jpeg{};
        ok = pixels && compress(jpeg, file, info, [&](unsigned y) {
            return static_cast<unsigned char*>(pixels)+size_t(y)*info.stride;
        });
        AndroidBitmap_unlockPixels(env, bitmap);
    }
    return fclose(file) == 0 && ok;
}

// The DNG packer atomically replaces the pathname. The descriptor still points
// at the immutable, sensor-order RGB16 raster. EXIF carries its orientation.
extern "C" JNIEXPORT jboolean JNICALL Java_com_prismraw_camera_FusionJpeg_encode(
        JNIEnv* env,jclass,jint fd,jstring directory,jstring target,jint width,jint height,
        jint black,jint scale,jfloat exposure,jdoubleArray matrix,jintArray phase,jintArray cube) {
    struct stat st{};
    if (width<1 || height<1 || width>JPEG_MAX_DIMENSION || height>JPEG_MAX_DIMENSION ||
        fstat(fd,&st) || st.st_size!=16384LL+6LL*width*height ||
        !(black==8192 && scale==57343 || black==512 && scale>=2000 && scale<65023) ||
        env->GetArrayLength(matrix)!=9 || env->GetArrayLength(phase)!=4 ||
        (cube && env->GetArrayLength(cube)!=33*33*33*3)) return JNI_FALSE;
    double m[9];
    std::array<int,4> cfa;
    env->GetDoubleArrayRegion(matrix,0,9,m);
    env->GetIntArrayRegion(phase,0,4,cfa.data());
    for(auto c:cfa) if(c<0 || c>2) return JNI_FALSE;
    const char* dir=env->GetStringUTFChars(directory,nullptr);
    if(!dir) return JNI_FALSE;
    const char* path=env->GetStringUTFChars(target,nullptr);
    bool ok=false;
    if(path) {
        FILE* file=fopen(path,"wb");
        if(file) {
            try {
                n7::RenderCalibration calibration(std::string(dir)+"/n7-render.bin",width,height,cfa,exposure);
                n7::Preview preview(m,calibration.exposure,black==512?65023.f/scale:1.f);
                std::vector<std::array<float,3>> gains;
                gains.reserve(width);
                std::vector<uint16_t> raw(size_t(width)*3);
                std::vector<unsigned char> row(size_t(width)*4);
                std::vector<jint> lut;
                if(cube) {
                    lut.resize(33*33*33*3);
                    env->GetIntArrayRegion(cube,0,lut.size(),lut.data());
                }
                AndroidBitmapInfo info{};
                info.width=width;
                info.height=height;
                jpeg_compress_struct jpeg{};
                ok=compress(jpeg,file,info,[&](unsigned y)->unsigned char* {
                    const size_t bytes=raw.size()*2;
                    for(size_t pos=0;pos<bytes;) {
                        ssize_t n=pread(fd,reinterpret_cast<char*>(raw.data())+pos,bytes-pos,16384+y*bytes+pos);
                        if(n<0 && errno==EINTR) continue;
                        if(n<=0) return nullptr;
                        pos+=n;
                    }
                    if(calibration.mapCount) calibration.gains(y,0,width,gains);
                    for(int x=0;x<width;++x) {
                        auto dst=row.data()+4*x;
                        auto src=raw.data()+3*x;
                        preview.pixel((src[0]-black)/float(scale),(src[1]-black)/float(scale),
                                      (src[2]-black)/float(scale),dst,calibration.mapCount?&gains[x]:nullptr);
                        if(cube) direct_jpeg::apply(dst,lut.data());
                    }
                    return row.data();
                });
            } catch(...) { ok=false; }
            if(fclose(file)) ok=false;
        }
        env->ReleaseStringUTFChars(target,path);
    }
    env->ReleaseStringUTFChars(directory,dir);
    return ok;
}
