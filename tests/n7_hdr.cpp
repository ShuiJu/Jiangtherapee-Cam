#include "../native/n7_hdr.hpp"
#include "../native/n7_preview.hpp"
#include <cassert>
#include <iostream>
int main() {
    constexpr int w=96, h=96;
    uint16_t raw[3][w*h];
    n7::HdrMerge merge;
    for (int i=0;i<3;i++) {
        n7::HdrPlane p{raw[i],w,h,{0,1,2,3},{16,32,48,64},{},i==0?1.f:i==1?4.f:32.f,.025f};
        for(int c=0;c<4;c++) p.inv[c]=1.f/(65535-p.black[c]);
        merge.planes.push_back(p);
    }
    auto fill=[&](int i,float light) {
        auto& p=merge.planes[i];
        for(int y=0;y<h;y++) for(int x=0;x<w;x++){
            int c=(y%2)*2+x%2;
            raw[i][y*w+x]=uint16_t(std::round(p.black[c]+std::min(1.f,light/p.ratio)/p.inv[c]));
        }
    };
    float obs=0;
    fill(0,.4f);fill(1,1.6f);
    assert(!merge.planes[1].registerTo(merge.planes[0],obs));
    fill(1,.4f);
    assert(merge.planes[1].registerTo(merge.planes[0],obs));
    double matrix[]={1,0,0,0,1,0,0,0,1};
    n7::Preview preview(matrix,1,32);
    float last=0;
    int lastCode=0;
    for(int k=0;k<=4096;k++){
        float l=k/128.f,v=std::min(1.f,l);
        for(int i=0;i<3;i++) fill(i,l);
        auto out=merge.pixel({v,v,v},25.25f,25.75f);
        for (float value:out) assert(std::abs(value-l)<.0004);
        unsigned char rgba[4];
        preview.pixel(out[0],out[1],out[2],rgba);
        assert(out[1]>=last && rgba[1]>=lastCode);
        last=out[1]; lastCode=rgba[1];
    }
    fill(0,1);fill(1,.1f);fill(2,.1f);
    assert(merge.pixel({1,1,1},10,10)[1]==1);
    std::cout<<"HDR normalized ramp, preview, stale and moving donor checks passed\n";
}
