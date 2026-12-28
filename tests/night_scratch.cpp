// g++ -std=c++17 -pthread -O2 tests/night_scratch.cpp
#include "../native/night_scratch.hpp"
#include <cassert>
#include <iostream>
#include <thread>

using night::Scratch;
static_assert(Scratch::Side == 328 && Scratch::Frames == 20 && Scratch::Lanes == 5);
static_assert(Scratch::Stride == 376 && Scratch::Floats == 5 * 376 * (380 + 376) * 4);

int main() {
    try { Scratch wrong(327); assert(false); }
    catch (const std::invalid_argument&) {}
    Scratch scratch(Scratch::Side);
    // Use the first and last safe taps of every row, including the four halo rows.
    constexpr int step = Scratch::Stride * 4;
    using Result = std::array<float, Scratch::Frames * Scratch::Stride>;
    Result actual{}, expected{};
    auto pack = [](int f, float* tmp, float* sm, Result& dst) {
        assert(sm == tmp + Scratch::Horizontal);
        for (int row = 0; row < Scratch::Stride + 4; ++row) {
            tmp[row*step] = float(f*1000 + row);
            tmp[(row+1)*step-1] = float(f*500 - row);
        }
        for (int y = 0; y < Scratch::Stride; ++y) {
            sm[(y+1)*step-1] = tmp[y*step] + tmp[(y+5)*step-1];
            dst[f*Scratch::Stride+y] = sm[(y+1)*step-1];
        }
    };
    std::vector<float> serial(Scratch::Horizontal + Scratch::Vertical);
    for (int f = 0; f < Scratch::Frames; ++f)
        pack(f, serial.data(), serial.data()+Scratch::Horizontal, expected);
    const auto caller = std::this_thread::get_id();
    struct Injected { int frame; };
    for (int target : {0, 13}) {
        try {
            scratch.pack([target](int f, float*, float*) { if (f == target) throw Injected{f}; });
            assert(false);
        } catch (const Injected& e) {
            assert(e.frame == target && std::this_thread::get_id() == caller);
        }
    }
    std::array<float*, Scratch::Lanes> lanes{};
    scratch.pack([&](int f, float* tmp, float* sm) {
        int lane = f / (Scratch::Frames / Scratch::Lanes);
        assert((std::this_thread::get_id() == caller) == (lane == 0));
        assert(lane >= 0 && lane < Scratch::Lanes);
        if (lanes[lane]) assert(lanes[lane] == tmp);
        lanes[lane] = tmp;
        pack(f,tmp,sm,actual);
    });
    assert(actual == expected);
    int used = 0;
    for (auto* base : lanes) if (base) {
        assert(base == lanes[0] + used * (Scratch::Horizontal + Scratch::Vertical));
        ++used;
    }
    assert(used == Scratch::Lanes);
    std::cout << "Night scratch OK: " << used << " lanes, " << Scratch::Floats * sizeof(float)
              << " bytes, 20 frames, serial parity and lane exception recovery\n";
}
