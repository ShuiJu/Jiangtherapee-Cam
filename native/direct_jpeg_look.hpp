#pragma once
#include <algorithm>
#include <cstdint>

namespace direct_jpeg {
// Mirrors DirectJpegLook.apply. A 255 endpoint belongs to the last cell.
inline void apply(uint8_t* p, const int32_t* table) {
    int base=0, fraction[3], step[]={3,99,3267};
    for (int c=0; c<3; ++c) {
        const int scaled=p[c]*32, index=std::min(31,scaled/255);
        base+=index*step[c];
        fraction[c]=scaled-index*255;
    }
    auto order=[&](int a,int b) {
        if (fraction[a]<fraction[b]) {
            std::swap(fraction[a],fraction[b]);
            std::swap(step[a],step[b]);
        }
    };
    order(0,1); order(1,2); order(0,1);
    const int u=fraction[0], v=fraction[1], w=fraction[2];
    const auto a=table+base, b=a+step[0], c=b+step[1], d=c+step[2];
    for (int k=0; k<3; ++k)
        p[k]=uint8_t((a[k]*(255-u)+b[k]*(u-v)+c[k]*(v-w)+d[k]*w+32640)/65280);
}
}
