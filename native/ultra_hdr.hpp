#pragma once
#include "n7_render.hpp"
#include <cstdio>
#include <cstdlib>
#include <csetjmp>
#include <jpeglib.h>

namespace direct_hdr {
using RGB=std::array<float,3>;
constexpr float offset=1.f/64;
constexpr int step=4;

// Collapse the calibrated camera -> linear sRGB transform once, before any
// tone curve, highlight repair, creative LUT, clipping or sRGB encoding.
inline RGB weights(const double* m,float exposure,bool mono=false) {
    // Fusion's monochrome LUT copies display green after the camera matrix.
    // All camera channels contribute to that axis, unlike a raw Bayer green.
    RGB result;
    for (int i=0;i<3;i++)
        result[i]=float(mono?m[3+i]:.2126*m[i]+.7152*m[3+i]+.0722*m[6+i])*exposure;
    return result;
}

struct Fusion {
    int width,black;
    RGB k;
    const n7::RenderCalibration& calibration;
    std::vector<RGB> shade;
    std::vector<uint16_t> line;
    Fusion(int w,int b,int scale,const double* matrix,const n7::RenderCalibration& cal,bool mono=false)
        : width(w),black(b),k(weights(matrix,cal.exposure/scale,mono)),calibration(cal),line(w*3) {
        if (cal.mapCount) shade.resize(w);
    }
    // The intermediate raster is pedestal + scale * radiance. Exposure already
    // accounts for the render part of BaselineExposure. Never multiply by H twice.
    void accumulate(int y,float* sums) {
        if (!shade.empty()) calibration.gains(y,0,width,shade);
        for (int x=0;x<width;x++) {
            const auto* p=line.data()+3*x;
            float r=(int(p[0])-black)*k[0],g=(int(p[1])-black)*k[1],b=(int(p[2])-black)*k[2];
            if (!shade.empty()) {r*=shade[x][0]; g*=shade[x][1]; b*=shade[x][2];}
            sums[x/step]+=r+g+b;
        }
    }
};

struct CodecError {
    jpeg_error_mgr base;
    std::jmp_buf target;
    void init(j_common_ptr c) {
        c->err=jpeg_std_error(&base);
        base.error_exit=[](j_common_ptr p) {std::longjmp(reinterpret_cast<CodecError*>(p->err)->target,1);};
    }
};

// Thresholds are linear SDR luma. Headroom, the floor and gains are in EV.
// A render exposure multiplier alone does not imply measured highlight detail.
struct GainPreset {
    float shadow=.06f,midtone=.25f,highlight=.60f,midtoneWeight=.08f;
    float floor=0,minHeadroom=.25f,maxHeadroom=.5f;
    double percentile=.999;
    float areaStart=.08f,areaFull=.50f,areaHeadroom=.25f;
    bool extended=false,mono=false;

    static GainPreset forRaster(int black,int scale,bool mono=false) {
        GainPreset p;
        p.mono=mono;
        // Same linear RGB16 layout as the extended-range N7 preview. Single
        // Bayer and equal-exposure RGB16 both stop at sensor white.
        if (black==512 && scale>0 && scale<65535-black) {
            p.extended=true;
            p.maxHeadroom=5.5f;
            p.areaHeadroom=2.f;
        }
        return p;
    }

    static float ramp(float a,float b,float x) {
        float t=std::clamp((x-a)/(b-a),0.f,1.f);
        return t*t*(3-2*t);
    }

    float gain(float hdr,float sdr) const {
        if (sdr<=shadow || !std::isfinite(hdr)) return 0;
        // Don't undo a film toe or grade. Recover the full ratio on measured
        // highlights even if the SDR shoulder rendered them below white.
        float strength=ramp(midtone,highlight,sdr);
        if (extended) strength=std::max(strength,ramp(.8f,1.f,hdr));
        float mask=ramp(shadow,midtone,sdr)*(midtoneWeight+(1-midtoneWeight)*strength);
        float stops=std::log2((std::max(hdr,0.f)+offset)/(sdr+offset));
        return std::clamp(mask*stops,floor,maxHeadroom);
    }
};

struct GainMap {
    int width,height,cols,rows;
    const GainPreset preset;
    float low,high;
    size_t highlights=0;
    std::vector<uint8_t> codes,rgb;
    std::vector<float> scene,base;
    std::array<float,256> linear{};
    unsigned char* jpeg=nullptr;
    unsigned long length=0;
    GainMap(int w,int h,GainPreset p={}):width(w),height(h),cols((w+step-1)/step),rows((h+step-1)/step),
        preset(p),low(p.floor),high(p.minHeadroom),
        codes(size_t(cols)*rows),rgb(3*w),scene(cols),base(cols) {
        for (unsigned i=0;i<256;i++) {
            float x=i/255.f;
            linear[i]=x<=.04045f?x/12.92f:std::pow((x+.055f)/1.055f,2.4f);
        }
    }
    GainMap(const GainMap&)=delete;
    ~GainMap() {std::free(jpeg);}

    // Keep just one byte per cell. Quantize over the preset range first,
    // then use a single lookup table to fit the observed scene.
    void finishRow(int y) {
        int n=y%step+1;
        for (int x=0;x<cols;x++) {
            float count=float(n*std::min(step,width-step*x));
            float hdr=scene[x]/count,sdr=base[x]/count;
            float ev=preset.gain(hdr,sdr);
            if (ev>0 && (sdr>=preset.highlight || (preset.extended && hdr>1))) ++highlights;
            codes[size_t(y/step)*cols+x]=uint8_t(std::lround(255*(ev-low)/(preset.maxHeadroom-low)));
        }
        std::fill(scene.begin(),scene.end(),0.f);
        std::fill(base.begin(),base.end(),0.f);
    }
    void normalize() {
        std::array<size_t,256> histogram{};
        for (auto v:codes) ++histogram[v];
        // Nearest-rank percentile: a short wedge may have just one cell per
        // level. Never discard its top step for a fractional outlier count.
        size_t trim=codes.size()-size_t(std::ceil(codes.size()*preset.percentile));
        int top=255;
        while (top>0 && histogram[top]<=trim) trim-=histogram[top--];
        float unit=(preset.maxHeadroom-low)/255;
        float peak=std::max(preset.minHeadroom,low+top*unit);
        float area=GainPreset::ramp(preset.areaStart,preset.areaFull,float(highlights)/codes.size());
        float limit=peak-area*std::max(0.f,peak-preset.areaHeadroom);
        // Round metadata up to exact 1/16 EV fractions. The shoulder is
        // tangent to unity at the knee and maps peak to limit without a shelf.
        high=std::min(preset.maxHeadroom,std::ceil(limit*16)/16);
        float knee=limit*.5f;
        float slope=(peak-limit)/((peak-knee)*(limit-knee));
        uint8_t table[256];
        for (int i=0;i<256;i++) {
            float ev=std::min(peak,low+i*unit);
            if (ev>knee) ev=knee+(ev-knee)/(1+slope*(ev-knee));
            table[i]=uint8_t(std::clamp(std::lround(255*(ev-low)/(high-low)),0L,255L));
        }
        for (auto& v:codes) v=table[v];
    }

    // Use the actual q95 decoded sRGB pixels, including 4:2:0, XMP, film and
    // exposure adjustments. Area-average *linear light* on both sides before
    // taking the ratio so a dark neighbor cannot dominate a highlight cell.
    template<class Source>
    bool decode(FILE* file,Source& source,jpeg_decompress_struct& d) {
        CodecError error{};
        error.init(reinterpret_cast<j_common_ptr>(&d));
        if (setjmp(error.target)) return false;
        jpeg_create_decompress(&d);
        jpeg_stdio_src(&d,file);
        if (jpeg_read_header(&d,TRUE)!=JPEG_HEADER_OK || d.image_width!=unsigned(width) ||
                d.image_height!=unsigned(height) || d.progressive_mode) return false;
        d.out_color_space=JCS_RGB;
        jpeg_start_decompress(&d);
        for (int y=0;y<height;y++) {
            JSAMPROW pixels=rgb.data();
            if (jpeg_read_scanlines(&d,&pixels,1)!=1 || !source(y,scene.data())) return false;
            for (int x=0;x<width;x++,pixels+=3)
                base[x/step]+=.2126f*linear[pixels[0]]+.7152f*linear[pixels[1]]+.0722f*linear[pixels[2]];
            if (y%step==step-1 || y+1==height) finishRow(y);
        }
        return jpeg_finish_decompress(&d) && !error.base.num_warnings;
    }

    bool encode(jpeg_compress_struct& c) {
        CodecError error{};
        error.init(reinterpret_cast<j_common_ptr>(&c));
        if (setjmp(error.target)) return false;
        jpeg_create_compress(&c);
        jpeg_mem_dest(&c,&jpeg,&length);
        c.image_width=cols;
        c.image_height=rows;
        c.input_components=1;
        c.in_color_space=JCS_GRAYSCALE;
        jpeg_set_defaults(&c);
        jpeg_set_quality(&c,100,TRUE);
        jpeg_start_compress(&c,TRUE);
        while (c.next_scanline<c.image_height) {
            JSAMPROW row=codes.data()+size_t(c.next_scanline)*cols;
            jpeg_write_scanlines(&c,&row,1);
        }
        jpeg_finish_compress(&c);
        return true;
    }

    template<class Source>
    bool build(FILE* file,Source& source) {
        jpeg_decompress_struct d{};
        bool ok=decode(file,source,d);
        jpeg_destroy_decompress(&d);
        if (!ok) return false;
        normalize();
        jpeg_compress_struct c{};
        ok=encode(c);
        jpeg_destroy_compress(&c);
        return ok;
    }
};
}
