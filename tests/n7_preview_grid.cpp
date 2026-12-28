#include "../native/n7_preview_grid.hpp"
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

int main() {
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
    std::cout<<"N7 preview grid OK\n";
}
