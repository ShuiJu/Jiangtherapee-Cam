#pragma once

#include "compact.hpp"
#include <limits>

// All coordinates are sensor pixels. Only the lowpass displacement is in Bayer cells.
namespace n7 {
using U = uint32_t;
constexpr U Core = 512, TileHalo = 64, MaxFrames = 100;
struct Rect { U x, y, w, h; };

inline bool same(Rect a, Rect b) {
    return a.x == b.x && a.y == b.y && a.w == b.w && a.h == b.h;
}

inline U shiftPixels(float component) {
    // A larger shift is outside the entire supported sensor. Reject before float-to-int conversion.
    if (!std::isfinite(component) || std::abs(component) > 16384)
        throw std::runtime_error("N7 INVALID_GEOMETRY: DIS component");
    return U(std::ceil(std::abs(component)));
}

struct TileGrid {
    U width, height, columns, count;

    TileGrid(U w, U h) : width(w), height(h) {
        if (w < 64 || h < 64 || ((w | h) & 1)) throw std::runtime_error("N7 INVALID_GEOMETRY");
        if (w > 16384 || h > 16384 || uint64_t(w) * h > 128000000)
            throw std::runtime_error("N7 DIS_LIMIT");
        columns = (w + Core - 1) / Core;
        count = columns * ((h + Core - 1) / Core);
    }

    Rect core(U index) const {
        if (index >= count) throw std::runtime_error("N7 INVALID_GEOMETRY: tile index");
        const U x = index % columns * Core, y = index / columns * Core;
        return {x, y, std::min(Core, width - x), std::min(Core, height - y)};
    }

    Rect grow(Rect r, U pad) const {
        const U x = r.x > pad ? r.x - pad : 0, y = r.y > pad ? r.y - pad : 0;
        return {x, y, std::min(width, r.x + r.w + pad) - x, std::min(height, r.y + r.h + pad) - y};
    }
    Rect query(U index) const { return grow(core(index), TileHalo); }
};

struct RawPlan {
    TileGrid grid;
    U frames, displacement, chunkFrames;
    bool windowed;
    size_t sites, windowSites;
    uint64_t bytes;

    // Mirrors CaptureBudget.Estimate. The grant already excludes all other live
    // allocations and reserves. A retry may force a smaller window on allocation failure.
    RawPlan(TileGrid grid, U used, U maxShiftPx, uint64_t allocation, uint64_t grant, bool retry = false)
        : grid(grid), frames(used) {
        if (!used || used > MaxFrames) throw std::runtime_error("N7 FRAME_COUNT");
        if (maxShiftPx > 16384) throw std::runtime_error("N7 INVALID_GEOMETRY: DIS bound");
        // 8 px FrameCheck + 4 lowpass cells. Three extra cells cover bilinear,
        // learned correction and unfold taps. All origins preserve Bayer phase.
        displacement = maxShiftPx / 2 + 3;
        const U side = Core + 2 * (TileHalo + margin());
        windowSites = size_t(std::min(side, grid.width)) * std::min(side, grid.height);
        const uint64_t full = uint64_t(grid.width) * grid.height;
        // The grid and frame limits above bound every product (<= 64 GB).
        windowed = retry || 4 * full > allocation || 5 * full * used > grant;
        sites = windowed ? windowSites : size_t(full);
        bytes = 5ull * sites * used;
        chunkFrames = U(std::min<uint64_t>({20, used, allocation / (4ull * sites)}));
        if (!chunkFrames) throw std::runtime_error("N7 OPENCL_ALLOCATION");
        if (bytes > grant) throw std::runtime_error("N7 PEAK_MEMORY");
        if (4ull * sites * chunkFrames > std::numeric_limits<size_t>::max()
                || sites * uint64_t(chunkFrames) > UINT32_MAX)
            throw std::runtime_error("N7 OVERFLOW");
    }

    U margin() const { return 16 + 2 * displacement; }
    Rect window(Rect q) const {
        if (!windowed) return {0, 0, grid.width, grid.height};
        Rect r = grid.grow(q, margin());
        if (size_t(r.w) * r.h > sites || ((r.x | r.y | r.w | r.h) & 1))
            throw std::runtime_error("N7 INVALID_GEOMETRY: RAW window");
        return r;
    }
};

// Source and destination never overlap. Both full and packed windows use
// exactly the compact decoder's FP32 arithmetic and clipping classification.
inline void copyWindow(Rect r, U pitch, const uint16_t* sensor, const Levels* levels,
                       const float* raw, const uint8_t* flags, float* out, uint8_t* mask) {
    const size_t start = size_t(r.y) * pitch + r.x;
    if (sensor) {
        expand(sensor + start, *levels, r.w, r.h, out, mask, pitch);
    } else if (r.w == pitch) {
        std::memcpy(out, raw + start, size_t(r.w) * r.h * sizeof(float));
        std::memcpy(mask, flags + start, size_t(r.w) * r.h);
    } else {
        for (U y = 0; y < r.h; ++y) {
            const size_t from = start + size_t(y) * pitch, to = size_t(y) * r.w;
            std::memcpy(out + to, raw + from, r.w * sizeof(float));
            std::memcpy(mask + to, flags + from, r.w);
        }
    }
}
} // namespace n7
