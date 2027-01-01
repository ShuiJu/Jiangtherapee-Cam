#include <android/bitmap.h>
#include <cstdio>
#include <csetjmp>
#include <jpeglib.h>

namespace {
struct Error {
    jpeg_error_mgr base;
    std::jmp_buf target;
};

// Keep the jump inside this function. The caller owns all resources, including
// the compressor state, so a codec error cannot skip JNI cleanup or terminate ART.
bool compress(jpeg_compress_struct& jpeg, FILE* file, const AndroidBitmapInfo& info,
              const unsigned char* pixels) {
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
    while (jpeg.next_scanline < info.height) {
        JSAMPROW row = const_cast<JSAMPROW>(pixels + size_t(jpeg.next_scanline) * info.stride);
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
        ok = pixels && compress(jpeg, file, info, static_cast<unsigned char*>(pixels));
        AndroidBitmap_unlockPixels(env, bitmap);
    }
    return fclose(file) == 0 && ok;
}
