#pragma once
#include <cstdint>

namespace n7 {
inline bool largeOutput(uint32_t w, uint32_t h) {
    return uint64_t(w)*h > 48000000;
}

// One global sample grid. Tile edges do not change which photosite owns a pixel.
struct PreviewAxis {
    uint32_t source, target;
    uint32_t sample(uint32_t i) const {
        return source == target ? i : uint32_t((uint64_t(2*i+1)*source)/(2*target));
    }
    uint32_t first(uint32_t edge) const {
        if (source == target) return edge;
        uint32_t a=0, b=target;
        while (a<b) {
            auto i=(a+b)/2;
            if (sample(i)<edge) a=i+1;
            else b=i;
        }
        return a;
    }
};

inline bool previewSize(uint32_t w, uint32_t h, uint32_t pw, uint32_t ph) {
    if (!w || !h || !pw || !ph) return false;
    if (w==pw && h==ph) return true;
    const uint32_t edge = w>h ? w : h;
    return largeOutput(w,h) && pw==(uint64_t(w)*1600+edge/2)/edge
                     && ph==(uint64_t(h)*1600+edge/2)/edge;
}
}
