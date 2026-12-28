#pragma once

#include "n7_raw.hpp"
#include <fstream>
#include <string>

namespace n7 {

// A private, per-job proposal in the original Classic order. Empty means bypass.
// Android targets and the host probe are little-endian, with IEEE float32.
inline std::vector<float> motionPriors(const std::string& root, U w, U h,
                                       const uint8_t* flags, U frames) {
    if (frames < 2 || frames > MaxFrames || !std::ifstream(root + "/n7-motion-v1.on") ||
        std::ifstream(root + "/night.flag")) return {};
    std::ifstream file(root + "/n7-motion.bin", std::ios::binary);
    U header[4];
    float values[MaxFrames];
    if (!file.read(reinterpret_cast<char*>(header), sizeof header) ||
        std::memcmp(header, "N7W1", 4) || header[1] != w || header[2] != h || header[3] != frames ||
        !file.read(reinterpret_cast<char*>(values), frames * sizeof(float)) ||
        file.peek() != std::char_traits<char>::eof() || file.bad() ||
        flags[0] != 1 || values[0] != 1.f) return {};
    std::vector<float> compact;
    for (U f = 0; f < frames; ++f) {
        if (!flags[f]) {
            if (values[f] != 0.f) return {};
        } else {
            if (flags[f] != 1 || !(values[f] >= .25f && values[f] <= 1.f)) return {};
            compact.push_back(values[f]);
        }
    }
    if (compact.size() < 2) return {};
    return compact;
}

// FrameCheck input is interleaved, padded to pitch. Output trust is densely
// packed. Count evaluations (including tile halos), never unique sensor sites.
struct MotionStats {
    uint64_t cells = 0, spatial = 0;
    double before = 0, after = 0;

    void apply(float* confidence, const float* input, U w, U h, U pitch, float prior) {
        constexpr float low = 1.25276297f, high = 1.79175947f; // log1p(2.5), log1p(5)
        constexpr float slow = 1.09861229f, fast = 2.19722458f; // log1p(2), log1p(8)
        for (U y = 0; y < h; ++y) {
            const float* p = input + size_t(y) * pitch * 17;
            for (U x = 0; x < w; ++x, p += 17) {
                float& t = confidence[size_t(y)*w+x];
                if (!std::isfinite(t)) { t = 0; continue; }
                ++cells;
                before += t;
                t *= prior;
                // Only a significant noise- and gradient-normalized mismatch can
                // trigger local suppression. Coherent camera motion alone cannot.
                if (p[12] >= .99f && p[12] <= 1.f && p[16] > low && std::isfinite(p[16]) &&
                    std::isfinite(p[13]) && std::isfinite(p[14]) && std::isfinite(p[15])) {
                    const float z = std::min(1.f, (p[16]-low)/(high-low));
                    const float flow = std::max({p[13], p[14], p[15]});
                    const float risk = std::clamp((flow-slow)/(fast-slow), 0.f, 1.f);
                    t *= 1.f - (.75f + .15f*risk) * (z*z*(3.f-2.f*z));
                    ++spatial;
                }
                after += t;
            }
        }
    }
};

} // namespace n7
