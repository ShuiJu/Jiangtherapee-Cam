#pragma once
#include "ultra_hdr.hpp"

namespace direct_hdr {
// SingleDng writes uncompressed 16-bit Bayer strips. Read the published sensor
// samples without borrowing the renderer handle across the async encode boundary.
class Bayer {
    const uint8_t* file;
    size_t size;
    bool little;
    const uint8_t* entries;
    unsigned count;

    static void check(bool ok) {if (!ok) throw std::runtime_error("Unsupported direct Bayer DNG");}
    const uint8_t* span(uint64_t at,uint64_t bytes) const {
        check(at<=size && bytes<=size-at);
        return file+at;
    }
    unsigned u16(const uint8_t* p) const {
        return little ? p[0]+256u*p[1] : p[1]+256u*p[0];
    }
    unsigned u32(const uint8_t* p) const {
        return little ? u16(p)+(u16(p+2)<<16) : u16(p+2)+(u16(p)<<16);
    }
    const uint8_t* tag(unsigned id) const {
        for (unsigned i=0;i<count;i++) if (u16(entries+12*i)==id) return entries+12*i;
        return nullptr;
    }
    const uint8_t* data(const uint8_t* e,unsigned unit) const {
        uint64_t bytes=uint64_t(unit)*u32(e+4);
        return bytes<=4?e+8:span(u32(e+8),bytes);
    }
    unsigned value(unsigned id,unsigned i=0) const {
        auto e=tag(id);
        check(e && i<u32(e+4));
        switch (u16(e+2)) {
            case 1: return data(e,1)[i];
            case 3: return u16(data(e,2)+2ull*i);
            case 4: return u32(data(e,4)+4ull*i);
            default: throw std::runtime_error("Invalid Bayer tag");
        }
    }
    float blackLevel(unsigned i) const {
        auto e=tag(50714);
        if (!e) return 0;
        if (u32(e+4)==1) i=0;
        if (u16(e+2)!=5) return float(value(50714,i));
        check(i<u32(e+4));
        auto r=data(e,8)+8*i;
        check(u32(r+4)>0);
        return float(u32(r))/u32(r+4);
    }

    int width,height,flip,top=0,left=0;
    std::vector<const uint8_t*> rows;
    float black[4],k[4];
    n7::RenderCalibration shading;

public:
    Bayer(const uint8_t* bytes,size_t length,int w,int h,int rotation,const double* matrix,
          float exposure,bool mono)
        : file(bytes),size(length),width(w),height(h),flip(rotation),
          shading(w,h,{0,1,1,2},exposure) {
        check(size>=8 && file[0]==file[1] && (file[0]=='I'||file[0]=='M'));
        little=file[0]=='I';
        check(u16(file+2)==42);
        uint64_t ifd=u32(file+4);
        count=u16(span(ifd,2));
        check(count<=512);
        entries=span(ifd+2,12*count);
        if (tag(330) && value(262)!=32803) {
            ifd=value(330);
            count=u16(span(ifd,2));
            check(count<=512);
            entries=span(ifd+2,12*count);
        }
        check(value(262)==32803 && value(258)==16 && value(259)==1 && value(277)==1 &&
              value(33421)==2 && value(33421,1)==2 && !(w&1) && !(h&1));
        unsigned rw=value(256),rh=value(257),strip=value(278);
        check(strip && rw<=65535 && rh<=65535 && rw>=unsigned(w) && rh>=unsigned(h));
        if ((rw!=unsigned(w)||rh!=unsigned(h)) && tag(50829)) {
            top=int(value(50829)); left=int(value(50829,1));
            check(top>=0 && left>=0 && top<=int(rh)-h && left<=int(rw)-w);
        }
        check((rw==unsigned(w) && rh==unsigned(h)) || tag(50829));
        rows.reserve(h);
        for (unsigned y=top;y<unsigned(top+h);y++) {
            unsigned i=y/strip;
            uint64_t at=uint64_t(y%strip)*2*rw;
            check(at+2*rw<=value(279,i));
            rows.push_back(span(value(273,i)+at,2*rw)+2*left);
        }
        // Single monochrome uses the two green sites before color conversion.
        RGB luma=mono?RGB{0,exposure,0}:weights(matrix,exposure);
        int channels[3]={};
        for (int i=0;i<4;i++) {
            unsigned c=value(33422,i);
            check(c<3);
            channels[c]++;
            black[i]=blackLevel(i);
            float white=float(value(50717));
            check(white>black[i]);
            k[i]=luma[c]*(c==1?2:4)/(white-black[i]);
        }
        check(channels[0]==1 && channels[1]==2 && channels[2]==1);
        auto op=tag(51009);
        if (op && u32(op+4)>4) shading.readMaps(data(op,1),u32(op+4));
    }

    bool operator()(int dy,float* sums) const {
        const bool swap=flip==5 || flip==6;
        int n=swap?height:width;
        for (int dx=0;dx<n;dx++) {
            int x=swap?dy:dx,y=swap?dx:dy;
            if (flip==3 || flip==5) x=width-1-x;
            if (flip==3 || flip==6) y=height-1-y;
            unsigned p=2*((y+top)&1)+((x+left)&1);
            float v=(int(u16(rows[y]+2*x))-black[p])*k[p];
            if (shading.mapCount) v*=shading.phaseGain(p,x,y);
            sums[dx/step]+=v;
        }
        return true;
    }
};
}
