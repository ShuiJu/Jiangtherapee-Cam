// Invoked by n7_motion_weighting.py. Host-only single-tile feature probe.
#include "../native/n7_motion.hpp"
#include <cassert>
#include <iostream>

using n7::U;
static U pos[3];
extern "C" U host_gid(U i) { return pos[i]; }
extern "C" void motion_probe(U,U,U,U,U,const float*,const uint8_t*,const float*,const float*,
                             float*,float*,float*,float*);

static void guards() {
    float trust[6]{.5f,.5f,.5f,.5f,.5f,.5f};
    float cells[2][4][17]{};
    for (auto& row:cells) for (auto& p:row) { p[12]=1; p[16]=2; }
    cells[0][1][13]=3;          // stronger local flow evidence
    cells[0][2][12]=.75f;       // incomplete support
    cells[1][0][16]=NAN;
    cells[1][1][16]=0; cells[1][1][14]=4; // flow alone
    cells[1][2][15]=INFINITY;
    n7::MotionStats stats;
    stats.apply(trust,&cells[0][0][0],3,2,4,.8f);
    assert(stats.cells==6 && stats.spatial==2 && stats.after<stats.before);
    assert(std::abs(trust[0]-.1f)<1e-6 && std::abs(trust[1]-.04f)<1e-6);
    for (int i=2;i<6;i++) assert(trust[i]==.4f);
}

int main(int argc,char** argv) {
    guards();
    assert(argc==2);
    const std::string root=argv[1];
    U w,h,n;
    float shot,read;
    std::ifstream config(root+"/probe.txt");
    assert(config>>w>>h>>n>>shot>>read);
    assert(w>=64 && h>=64 && w<=640 && h<=640 && n>=2 && n<=n7::MaxFrames);
    std::ifstream classic(root+"/n7-classic.bin",std::ios::binary);
    std::vector<uint8_t> flags(n);
    assert(classic.read(reinterpret_cast<char*>(flags.data()),n));
    const auto priors=n7::motionPriors(root,w,h,flags.data(),n);
    if (priors.empty()) { std::cout<<"bypass"; return 0; }
    const U sites=w*h, pitch=std::max(w,h)/2+8;
    std::vector<float> flow(2*n*((w+15)/16)*((h+15)/16)), raw(sites*n), params(n*16);
    assert(classic.read(reinterpret_cast<char*>(flow.data()),flow.size()*4));
    std::ifstream input(root+"/raw.f32",std::ios::binary);
    assert(input.read(reinterpret_cast<char*>(raw.data()),raw.size()*4));
    for (U f=0;f<n;f++) for (U c=0;c<4;c++) {
        params[16*f+c]=shot; params[16*f+c+4]=read;
    }
    std::vector<uint8_t> kinds(raw.size());
    for (size_t i=0;i<raw.size();i++) kinds[i]=raw[i]>=1.f?1:raw[i]<=0.f?2:0;
    std::vector<float> tmp(2*sites*n), expected(sites*n), available(sites*n);
    std::vector<float> features((n-1)*pitch*pitch*17);
    for (U stage=0;stage<3;stage++)
        for (pos[2]=0;pos[2]<(stage==2?1:4*n);pos[2]++)
            for (pos[1]=0;pos[1]<(stage==2?pitch:h/2);pos[1]++)
                for (pos[0]=0;pos[0]<(stage==2?pitch:w/2);pos[0]++)
                    motion_probe(stage,w,h,n,pitch,raw.data(),kinds.data(),flow.data(),params.data(),
                                 tmp.data(),expected.data(),features.data(),available.data());
    n7::MotionStats stats;
    std::ofstream output(root+"/trust.f32",std::ios::binary);
    U compact=0;
    for (U f=0;f<n;f++) {
        std::vector<float> trust(sites/4,float(flags[f]));
        if (flags[f]) {
            if (f) stats.apply(trust.data(),features.data()+(f-1)*pitch*pitch*17,
                               w/2,h/2,pitch,priors.at(compact));
            ++compact;
        }
        assert(output.write(reinterpret_cast<char*>(trust.data()),trust.size()*4));
    }
    assert(compact==priors.size() && stats.cells==(compact-1)*sites/4 && stats.after<=stats.before);
    std::cout<<"active";
}
