#pragma once
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <vector>

namespace n7 {
using HdrRgb=std::array<float,3>;
inline float peak(const HdrRgb& v) { return std::max({v[0],v[1],v[2]}); }
inline float feather(float x,float a,float b) {
    float t=std::clamp((x-a)/(b-a),0.f,1.f);
    return t*t*(3-2*t);
}

// A view of a single mapped sensor plane. Coordinates are in sensor pixels,
// including the subpixel offsets of each individual CFA phase.
struct HdrPlane {
    const uint16_t* data;
    int w,h;
    std::array<unsigned,4> order;
    std::array<float,4> black,inv;
    float ratio,margin;
    int dx=0,dy=0;

    float value(int x,int y,unsigned p) const {
        return (data[y*w+x]-black[p])*inv[p];
    }
    float channel(float x,float y,unsigned p) const {
        float fx=std::clamp((x+dx-int(p&1))*.5f,0.f,float(w/2-1));
        float fy=std::clamp((y+dy-int(p>>1))*.5f,0.f,float(h/2-1));
        int ix=std::min(int(fx),w/2-2), iy=std::min(int(fy),h/2-2);
        fx-=ix; fy-=iy;
        int a=2*ix+(p&1), b=2*iy+(p>>1);
        return (1-fy)*((1-fx)*value(a,b,p)+fx*value(a+2,b,p))
              +fy*((1-fx)*value(a,b+2,p)+fx*value(a+2,b+2,p));
    }
    float green(float x,float y) const {
        return .5f*(channel(x,y,order[1])+channel(x,y,order[2]));
    }
    HdrRgb rgb(float x,float y) const {
        return {channel(x,y,order[0]),green(x,y),channel(x,y,order[3])};
    }

    // Search a bounded translation on the unsaturated overlap. Compare
    // exposure independently of metadata to catch stale sensor settings.
    bool registerTo(const HdrPlane& ref,float& observed) {
        struct Anchor { int x,y; float g; };
        std::vector<Anchor> anchors;
        for (int y=8;y<h-8;y+=std::max(3,h/72))
            for (int x=8;x<w-8;x+=std::max(3,w/96)) {
                float g=ref.green(x,y);
                if (g>.025f && g<.82f && g/ratio>.004f && g/ratio<.8f)
                    anchors.push_back({x,y,g});
            }
        if (anchors.size()<32) return false;
        float best=1e6f;
        int bx=0,by=0;
        for (dy=-5;dy<=5;dy++) for (dx=-5;dx<=5;dx++) {
            float error=0;
            for (auto a:anchors) error+=std::min(.1f,std::abs(a.g-ratio*green(a.x,a.y)));
            error=error/anchors.size()+.00015f*(std::abs(dx)+std::abs(dy));
            if (error<best) { best=error; bx=dx; by=dy; }
        }
        dx=bx; dy=by;
        double sum=0,expected=0;
        for (auto a:anchors) { sum+=green(a.x,a.y); expected+=a.g; }
        observed=float(sum/expected);
        return std::abs(observed*ratio-1)<.20f && best<.052f;
    }
};

struct HdrMerge {
    std::vector<HdrPlane> planes;
    float headroom=1;
    bool active() const { return planes.size()>1; }

    HdrRgb pixel(HdrRgb out,float x,float y) const {
        const auto& ref=planes.front();
        auto anchor=ref.rgb(x,y);
        float base=peak(anchor);
        float exposure=1,margin=ref.margin;
        for (size_t i=1;i<planes.size();++i) {
            const auto& p=planes[i];
            bool shorter=p.ratio>1;
            float weight=shorter ? feather(peak(anchor),.72f,1-margin)
                                 : 1-feather(base,.015f,.12f);
            if (weight<=0) continue;
            auto sample=p.rgb(x,y);
            float signal=peak(sample);
            if (!shorter) weight*=1-feather(signal,.68f,1-p.margin);
            // Shared support for all channels. A clipped anchor is only a
            // lower bound. Reject a moving donor that contradicts that bound.
            float error=0;
            for (int c=0;c<3;c++) {
                float a=anchor[c], b=sample[c]*p.ratio/exposure;
                float residual=a>=1-margin ? std::max(0.f,a-b) : std::abs(a-b);
                error=std::max(error,residual/(.025f+.18f*std::max(a,0.f)));
            }
            weight*=1-feather(error,1.f,2.f);
            if (weight<=0) continue;
            // One longer shot competes with a denoised stack, not one noisy frame.
            if (!shorter) weight/=1+20*p.ratio;
            for (int c=0;c<3;c++) out[c]+=weight*(sample[c]*p.ratio-out[c]);
            if (shorter) { anchor=sample; exposure=p.ratio; margin=p.margin; }
        }
        return out;
    }
    void tile(unsigned left,unsigned top,unsigned w,unsigned h,std::vector<float>& rgb) const {
        if (!active()) return;
        size_t n=size_t(w)*h;
        for (unsigned y=0;y<h;y++) for (unsigned x=0;x<w;x++) {
            size_t i=size_t(y)*w+x;
            auto v=pixel({rgb[i],rgb[n+i],rgb[2*n+i]},(x+left)*.5f-.25f,(y+top)*.5f-.25f);
            for (int c=0;c<3;c++) rgb[c*n+i]=v[c];
        }
    }
};
}
