// Host replay of the exact Android scanline and gain JPEG code. Link libjpeg-turbo.
#include "ultra_hdr_bayer.hpp"
#include <cassert>
#include <iostream>
#include <memory>
using namespace direct_hdr;

// A row of complete 4x4 cells. Keep these policy tests independent of JPEG
// quantization, the host integration test exercises the actual codec.
static void patch(GainMap& map,int x,int n,float hdr,float sdr) {
    std::fill_n(map.scene.begin()+x,n,hdr*step*step);
    std::fill_n(map.base.begin()+x,n,sdr*step*step);
}

static float stops(const GainMap& map,int x) {
    return map.low+(map.high-map.low)*map.codes[x]/255;
}

static void policy() {
    for (auto p:{GainPreset::forRaster(0,0),GainPreset::forRaster(8192,57343),
                 GainPreset::forRaster(512,2031)}) {
        // Film black, a dark hood and saturated green/yellow.
        assert(p.gain(.20f,0)==0 && p.gain(.31f,.049f)==0);
        assert(p.gain(.35f,.7152f)==0 && p.gain(.5f,.9278f)==0);
        assert(p.gain(.3f,p.shadow+.001f)<.001f && p.gain(.3f,.1f)>0);
        assert(p.gain(1.15f,.98f)>p.gain(.31f,.049f));
        assert(p.extended || p.gain(20.f,.9f)<=.5f);
    }
    const auto p=GainPreset::forRaster(512,2031);
    constexpr int n=4096;
    for (int hot:{0,1}) {
        GainMap map(step*n,step,p);
        patch(map,0,n,.8f,.8f);
        if (hot) map.scene[0]+=32.f-.8f; // one bad photosite
        map.finishRow(step-1);
        map.normalize();
        assert(map.low==0 && map.high==p.minHeadroom && stops(map,1)==0);
        assert(stops(map,0)<=p.minHeadroom);
    }
    constexpr float levels[]={1.f,1.125f,1.5f,2.f,4.f,8.f,16.f,32.f,39.f};
    GainMap wedge(9*step,step,p);
    for (int i=0;i<9;i++) patch(wedge,i,1,levels[i],1);
    wedge.finishRow(step-1);
    wedge.normalize();
    for (int i=1;i<9;i++) assert(stops(wedge,i)>stops(wedge,i-1));
    float previousPeak=10;
    for (int bright:{0,n/4,3*n/4}) {
        GainMap map(step*n,step,p);
        patch(map,0,bright,32,1);
        patch(map,0,16,1.34f,.67f);
        for (int i=0;i<9;i++) patch(map,16*(i+1),16,levels[i],1);
        map.finishRow(step-1);
        map.normalize();
        assert(map.low==0 && map.high<=p.maxHeadroom && map.high<previousPeak);
        previousPeak=map.high;
        if (bright==3*n/4) assert(map.high<=p.areaHeadroom);
        float previous=-1;
        for (int i=0;i<9;i++) {
            float actual=(1+offset)*std::exp2(stops(map,16*(i+1)))-offset;
            assert(actual>previous);
            if (!bright) assert(std::abs(actual/levels[i]-1)<.025f);
            previous=actual;
        }
        if (!bright) assert(std::abs((.67f+offset)*std::exp2(stops(map,0))-offset-1.34f)<.03f);
    }
    const double matrix[]={1,0,0,-.25,1,.25,0,0,1};
    const RGB green{-.5f,2,.5f};
    assert(weights(matrix,2,true)==green);
}

int main(int argc,char** argv) {
    if (argc==1) {
        policy();
        std::cout<<"Ultra HDR policy passed\n";
        return 0;
    }
    assert(argc==6); // spec, Bayer DNG or contiguous RGB16, calibration, primary, map
    std::ifstream spec(argv[1]),input(argv[2],std::ios::binary);
    int w,h,flip,black,scale,green;
    std::array<int,4> phase;
    double matrix[9];
    float exposure;
    spec>>w>>h>>flip>>black>>scale>>green>>exposure;
    for (int& c:phase) spec>>c;
    for (double& v:matrix) spec>>v;
    assert(spec && input);
    bool swap=flip==5 || flip==6;
    auto preset=GainPreset::forRaster(black,scale,green);
    GainMap map(swap?h:w,swap?w:h,preset);
    std::unique_ptr<FILE,decltype(&fclose)> base(fopen(argv[4],"rb"),fclose);
    assert(base);
    if (scale) {
        n7::RenderCalibration cal(argv[3],w,h,phase,exposure);
        Fusion src(w,black,scale,matrix,cal,preset.mono);
        auto read=[&](int y,float* sums) {
            if (!input.read(reinterpret_cast<char*>(src.line.data()),6*w)) return false;
            src.accumulate(y,sums);
            return true;
        };
        if (!map.build(base.get(),read)) return 1;
    } else {
        std::vector<uint8_t> bytes((std::istreambuf_iterator<char>(input)),{});
        Bayer raw(bytes.data(),bytes.size(),w,h,flip,matrix,exposure,preset.mono);
        if (!map.build(base.get(),raw)) return 1;
    }
    std::ofstream out(argv[5],std::ios::binary);
    out.write(reinterpret_cast<char*>(map.jpeg),map.length);
    if (!out) return 2;
    std::cout<<map.low<<" "<<map.high<<"\n";
}
