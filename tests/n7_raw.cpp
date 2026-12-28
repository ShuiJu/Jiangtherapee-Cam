// Standalone C++17 host check. No JNI, Android or OpenCL runtime.
#include "../native/n7_raw.hpp"
#include <cassert>
#include <iostream>

using namespace n7;
constexpr uint64_t MiB = 1ull << 20;

template<class F> void refuse(const char* reason, F test) {
    try { test(); }
    catch (const std::runtime_error& e) {
        assert(std::strstr(e.what(), reason));
        return;
    }
    assert(false);
}

void partition(TileGrid grid, U shift) {
    RawPlan plan(grid, 19, shift, 256 * MiB, UINT64_MAX, true);
    size_t visited = 0;
    for (U i = 0; i < grid.count; ++i) {
        Rect c = grid.core(i), q = grid.query(i), r = plan.window(q);
        assert(visited == size_t(c.y) * grid.width + size_t(c.x) * c.h);
        assert(c.w && c.h && c.w <= Core && c.h <= Core);
        visited += size_t(c.w) * c.h;
        assert(q.w <= 640 && q.h <= 640 && size_t(r.w) * r.h <= plan.sites);
        assert(!((r.x | r.y | r.w | r.h) & 1));
        // Independently reconstruct the extremal lowpass taps from the FrameCheck cell grid.
        auto axis = [&](U start, U length, U origin, U size, U limit) {
            int begin = int(start / 2) - 4, end = int((start + length) / 2) + 4;
            int support = int(shift / 2) + 3 + 4;
            assert(int(origin) == 2 * std::max(0, begin - support));
            assert(int(origin + size) == 2 * std::min(int(limit / 2), end + support));
            // Learned offset, unfold support and reflected guide reads.
            assert(origin == 0 || origin + shift + 7 <= start);
            assert(origin + size == limit || origin + size >= start + length + shift + 7);
        };
        axis(q.x, q.w, r.x, r.w, grid.width);
        axis(q.y, q.h, r.y, r.h, grid.height);
    }
    assert(visited == size_t(grid.width) * grid.height);
}

void packed() {
    TileGrid grid(1602, 1130);
    RawPlan plan(grid, 3, shiftPixels(-32.01f), 8 * MiB, 9 * MiB);
    const size_t n = size_t(grid.width) * grid.height;
    Levels levels{{63, 65, 70, 73}, 4095};
    std::vector<uint16_t> codes(n);
    for (size_t i = 0; i < n; ++i) codes[i] = (i * 8191 + i / 5) % 4101;
    std::vector<float> full(n), values(3 * plan.sites);
    std::vector<uint8_t> kinds(n), flags(3 * plan.sites);
    expand(codes.data(), levels, grid.width, grid.height, full.data(), kinds.data());
    for (U i = 0; i < grid.count; ++i) {
        Rect r = plan.window(grid.query(i));
        for (U f = 0; f < 3; ++f) {
            const size_t offset = size_t(f) * r.w * r.h;
            copyWindow(r, grid.width, f == 1 ? codes.data() : nullptr, &levels, full.data(), kinds.data(),
                       values.data() + offset, flags.data() + offset);
            for (U y = r.y; y < r.y + r.h; ++y) {
                const size_t dst = (f * r.h + y - r.y) * r.w;
                const size_t src = size_t(y) * grid.width + r.x;
                assert(!std::memcmp(values.data() + dst, full.data() + src, r.w * sizeof(float)));
                assert(!std::memcmp(flags.data() + dst, kinds.data() + src, r.w));
            }
        }
    }
}

int main() {
    TileGrid large(9248, 6944);
    for (U shift : {0u, 1u, 31u, 32u, 33u, 257u, 2000u}) {
        for (auto grid : {large, TileGrid(64, 64), TileGrid(1026, 1026), TileGrid(4000, 3000),
                          TileGrid(4624, 3472), TileGrid(8192, 6144), TileGrid(16384, 64)})
            partition(grid, shift);
    }
    constexpr uint64_t full = 9248ull * 6944 * 19 * 5, win = 748ull * 748 * 19 * 5;
    RawPlan fast(large, 19, 32, 256 * MiB, full), tiled(large, 19, 32, 256 * MiB, full - 1);
    assert(!fast.windowed && fast.bytes == full && fast.chunkFrames == 1);
    assert(tiled.windowed && tiled.bytes == win && tiled.chunkFrames == 19);
    assert(RawPlan(large, 19, 32, 4 * tiled.sites, win).chunkFrames == 1);
    assert(RawPlan(large, 19, 32, 4 * fast.sites - 1, full).windowed);
    assert(RawPlan(large, 100, 32, 256 * MiB, 1024 * MiB).chunkFrames == 20);
    assert(RawPlan(large, 1, 0, 256 * MiB, 1024 * MiB).chunkFrames == 1);
    refuse("PEAK_MEMORY", [&]{ RawPlan(large, 19, 32, 256 * MiB, win - 1); });
    refuse("OPENCL_ALLOCATION", [&]{ RawPlan(large, 19, 32, 4 * tiled.sites - 1, win); });
    refuse("FRAME_COUNT", [&]{ RawPlan(large, 101, 0, 256 * MiB, win); });
    refuse("DIS_LIMIT", []{ TileGrid(UINT32_MAX - 1, UINT32_MAX - 1); });
    refuse("INVALID_GEOMETRY", []{ TileGrid(65, 64); });
    refuse("INVALID_GEOMETRY", []{ shiftPixels(NAN); });
    refuse("INVALID_GEOMETRY", []{ shiftPixels(INFINITY); });
    refuse("INVALID_GEOMETRY", [&]{ RawPlan(large, 1, UINT32_MAX, 256 * MiB, win); });
    packed();
    std::cout << "N7 RAW OK: 49 partitions, compact/FP32 bitwise parity, 1/19/100 frames, "
              << full << " -> " << win << " bytes\n";
}
