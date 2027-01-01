#pragma once
#include <array>
#include <future>
#include <stdexcept>
#include <vector>

namespace night {
// One Engine packs one tile at a time, including when inference overlaps packing.
class Scratch {
public:
    static constexpr int Side = 328, CpuSide = 168, Frames = 20, Lanes = 5, Stride = Side + 48;
    static constexpr int Horizontal = Stride * (Stride + 4) * 4;
    static constexpr int Vertical = Stride * Stride * 4;
    static constexpr int Floats = Lanes * (Horizontal + Vertical);

    explicit Scratch(int side) {
        if (side != Side && side != CpuSide) throw std::invalid_argument("Night tensor side");
        storage.resize(Floats);
    }

    template<class Pack>
    void pack(Pack frame) {
        if (storage.size() != Floats) throw std::runtime_error("Night scratch capacity");
        // A second static OpenMP runtime can abort during registration on Android.
        // Keep one lane on the caller. Async futures join even on a launch or pack failure.
        auto run = [&](int lane) {
            auto* tmp = storage.data() + lane * (Horizontal + Vertical);
            for (int f = lane * Frames / Lanes; f < (lane + 1) * Frames / Lanes; ++f)
                frame(f, tmp, tmp + Horizontal);
        };
        std::array<std::future<void>, Lanes - 1> workers;
        for (int lane = 1; lane < Lanes; ++lane)
            workers[lane - 1] = std::async(std::launch::async, run, lane);
        run(0);
        for (auto& worker : workers) worker.get();
    }

private:
    std::vector<float> storage;
};
}
