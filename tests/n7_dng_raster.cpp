// Standalone C++17 host check. MinGW has ftruncate but no pwrite.
#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#include <unistd.h>
#define O_CLOEXEC (_O_NOINHERIT | _O_BINARY)
static ssize_t pwrite(int fd, const void* data, size_t n, off_t pos) {
    if (_lseeki64(fd, pos, SEEK_SET) < 0) return -1;
    return _write(fd, data, unsigned(n));
}
#endif

#include "../native/n7_dng_raster.hpp"
#include <cassert>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iostream>

using n7::DngRaster;
using std::vector;

int main() {
    const auto path = std::filesystem::temp_directory_path() /
        ("n7-raster-" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()) + ".dng");
    static_assert(DngRaster::Offset == 16384 && DngRaster::Black == 8192
                  && DngRaster::White == 65535 && DngRaster::Scale == 57343);
    const vector<float> left{-.125f, 0, 1, .5f, .4f, -.25f, .99f, .8f, .75f, -.0f, .1f, .01f};
    const vector<float> right{1, 1.25f, 2, 0, .5f, 1, 1.125f, .125f, 0, 0, .45f, .55f};
    vector<uint16_t> baseline(4*2*3);
    {
        DngRaster raster(path.string(), 4, 2);
        auto tile = [&](unsigned x, const vector<float>& rgb) {
            raster.write(x, 0, 2, 2, rgb);
            for (int s = 0; s < 4; ++s) for (int c = 0; c < 3; ++c) {
                const float code = 8192 + 57343 * std::clamp(rgb[4*c+s], 0.f, 1.f);
                baseline[3*(4*(s/2)+x+s%2)+c] = static_cast<uint16_t>(code + .5f);
            }
        };
        tile(0, left);
        assert(raster.clipped == 2 && raster.split.negative == 2 && raster.split.highlight == 0);
        assert(raster.split.negativeLoss == .375 && raster.split.highlightLoss == 0);
        tile(2, right);
        assert(raster.clipped == 5);
        double values[n7::DngClipping::Metrics]{};
        values[16] = double(raster.clipped);
        values[32] = 77;
        raster.split.append(values);
        assert(values[16] == 5 && values[32] == 77 && values[33] == 2 && values[34] == 3);
        assert(values[35] == .375 && values[36] == 1.375);
    }
    {
        std::ifstream input(path, std::ios::binary);
        input.seekg(16384);
        vector<uint16_t> encoded(baseline.size());
        input.read(reinterpret_cast<char*>(encoded.data()), encoded.size()*2);
        assert(input && input.peek() == EOF && encoded == baseline);
    }
    {
        DngRaster raster(path.string(), 2, 2);
        raster.write(0, 0, 2, 2, right);
        assert(raster.clipped == 3 && raster.split.highlight == 3 && raster.split.negative == 0);
        assert(raster.split.highlightLoss == 1.375 && raster.split.negativeLoss == 0);
        for (float invalid : {NAN, INFINITY, -INFINITY}) {
            try { raster.write(0, 0, 1, 1, {invalid, 0, 0}); assert(false); }
            catch (const std::runtime_error& e) {
                assert(std::string(e.what()) == "Non-finite N7 DNG sample");
            }
            assert(raster.clipped == 3 && raster.split.highlight == 3 && raster.split.negative == 0);
        }
    }
    std::filesystem::remove(path);
    std::cout << "n7_dng_raster passed: 48 bytes identical, 2 negative / 3 highlight, non-finite rejected\n";
}
