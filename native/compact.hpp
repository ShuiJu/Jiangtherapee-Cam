#pragma once
#include <array>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <stdexcept>
#include <vector>
#include <cstring>
namespace n7 {
struct Levels {
    float black[4],white;
    bool valid() const {
        if (!std::isfinite(white)||white<=0||white>65535) return false;
        for(float b:black) if(!std::isfinite(b)||!(b<white))return false;
        return true;
    }
};
static_assert(sizeof(Levels)==20);
inline void expand(const uint16_t* __restrict codes, const Levels& levels, int w, int h,
                   float* __restrict values, uint8_t* __restrict kinds, int pitch = 0) {
    if(!levels.valid() || (w&1) || (h&1))throw std::runtime_error("Invalid N7 raw levels");
    if (!pitch) pitch = w;
    for(int y=0;y<h;y++){
        const float b0=levels.black[2*(y&1)],b1=levels.black[2*(y&1)+1],white=levels.white;
        const int start=y*w;
        for(int x=start, src=y*pitch;x<start+w;x+=2,src+=2){
            float a=codes[src],b=codes[src+1];
            values[x]=(a-b0)/(white-b0);values[x+1]=(b-b1)/(white-b1);
            kinds[x]=a>=white?1:a==0?2:0;kinds[x+1]=b>=white?1:b==0?2:0;
        }
    }
}
}
