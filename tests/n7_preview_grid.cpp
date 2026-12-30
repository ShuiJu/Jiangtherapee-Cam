#include "../native/n7_preview_grid.hpp"
#include "../native/n7_preview.hpp"
#include <algorithm>
#include <cassert>
#include <iostream>
#include <vector>

static void axis(unsigned source, unsigned target, unsigned tile) {
    n7::PreviewAxis grid{source,target};
    std::vector<unsigned> owners(target);
    for (unsigned start=0; start<source; start+=tile) {
        unsigned end=std::min(start+tile,source);
        for (unsigned p=grid.first(start); p<grid.first(end); ++p) {
            unsigned x=grid.sample(p);
            assert(start<=x && x<end);
            if (source==target) assert(x==p);
            ++owners[p];
        }
    }
    for (auto n:owners) assert(n==1);
}

static void highlightShading() {
    // Scale the transform down so a tinted highlight cannot pass by displaying white.
    const double matrix[]{.4,0,0, 0,.2,0, 0,0,.25};
    const n7::Preview preview(matrix, 1.f);
    using Gain = std::array<float,3>;
    const Gain gain{1.125f,1.5f,2.f}, common{1.5f,1.5f,1.5f};
    auto pixel = [&](float r, float g, float b, const Gain* shading = nullptr) {
        std::array<uint8_t,4> rgba{};
        preview.pixel(r,g,b,rgba.data(),shading);
        return rgba;
    };
    const auto white = pixel(1,1,1,&common);
    assert(white[0] == white[1] && white[1] == white[2] && white[0] > 0 && white[0] < 255);
    assert(pixel(1,1,1,&gain) == white);
    assert(pixel(.995f,1.1f,1,&gain) == white);
    // Surviving anchors retain their own gains, including a single clipped channel.
    assert(pixel(1,.5f,.25f,&gain) == pixel(1.125f,.75f,.5f));
    assert(pixel(.25f,.25f,.25f,&gain) == pixel(.28125f,.375f,.5f));
    assert(pixel(-.01f,0,-.01f,&gain)[0] == 0);
}

int main() {
    highlightShading();
    for (unsigned tile : {32, 96, 376, 512, 749}) {
        axis(9248,1600,tile);
        axis(6944,1201,tile);
        axis(18496,1600,tile);
        axis(13888,1201,tile);
        axis(4000,4000,tile);
    }
    assert(n7::previewSize(9248,6944,1600,1201));
    assert(n7::previewSize(13888,18496,1201,1600));
    assert(n7::previewSize(8000,6000,8000,6000));
    assert(!n7::largeOutput(8000,6000) && n7::largeOutput(8192,6144));
    assert(!n7::previewSize(8000,6000,1600,1200));
    assert(!n7::previewSize(9248,6944,1600,1200));
    assert(!n7::previewSize(8000,6000,1,1));
    std::cout<<"N7 preview grid and highlight shading OK\n";
}
