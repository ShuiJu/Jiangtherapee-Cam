#pragma once

#include <fcntl.h>
#include <unistd.h>

#include <algorithm>
#include <cerrno>
#include <cmath>
#include <cstdint>
#include <stdexcept>
#include <string>
#include <vector>

namespace n7 {
struct DngClipping {
    // Only out-of-range components count. Loss is the discarded excursion
    // in normalized camera units, excluding quantization and the pedestal.
    uint64_t negative = 0, highlight = 0;
    double negativeLoss = 0, highlightLoss = 0;

    // Append to the shared Nano/Night metrics ABI. Slots 0..32 stay fixed.
    static constexpr size_t Metrics = 37;
    void append(double (&values)[Metrics]) const {
        values[33] = double(negative);
        values[34] = double(highlight);
        values[35] = negativeLoss;
        values[36] = highlightLoss;
    }
};

class DngRaster {
public:
    static constexpr unsigned Offset = 16384;
    static constexpr unsigned Black = 8192;
    static constexpr unsigned White = 65535;
    static constexpr unsigned Scale = White - Black;

    static constexpr unsigned HdrBlack = 512;
    struct Encoding {
        unsigned black=Black,scale=Scale;
        explicit Encoding(float headroom=1) {
            if (!std::isfinite(headroom) || headroom<1 || headroom>32.5f)
                throw std::runtime_error("Invalid N7 DNG headroom");
            if (headroom>1) {
                black=HdrBlack;
                scale=unsigned(std::floor((White-black)/double(headroom)));
            }
        }
    };
    DngRaster(const std::string& path, unsigned width, unsigned height, Encoding encoding=Encoding())
        : encoding(encoding), width(width), fd(open(path.c_str(), O_CREAT | O_TRUNC | O_WRONLY | O_CLOEXEC, 0600)) {
        if (fd < 0) throw std::runtime_error("Cannot open N7 DNG raster");
        if (ftruncate(fd, Offset + off_t(width) * height * 6) != 0) {
            close(fd);
            throw std::runtime_error("Cannot allocate N7 DNG raster");
        }
    }
    ~DngRaster() { close(fd); }
    DngRaster(const DngRaster&) = delete;
    DngRaster& operator=(const DngRaster&) = delete;

    void write(unsigned x, unsigned y, unsigned w, unsigned h, const std::vector<float>& rgb) {
        const size_t plane = size_t(w) * h;
        row.resize(size_t(w) * 3);
        for (unsigned dy = 0; dy < h; ++dy) {
            for (unsigned dx = 0; dx < w; ++dx) {
                const size_t site = size_t(dy) * w + dx;
                for (unsigned c = 0; c < 3; ++c) {
                    const float sample = rgb[c * plane + site];
                    if (!std::isfinite(sample)) throw std::runtime_error("Non-finite N7 DNG sample");
                    const double code = encoding.black + encoding.scale * double(sample);
                    if (code < 0.) {
                        ++clipped;
                        ++split.negative;
                        split.negativeLoss -= code / encoding.scale;
                    } else if (code > White) {
                        ++clipped;
                        ++split.highlight;
                        split.highlightLoss += (code-White)/encoding.scale;
                    }
                    row[3 * dx + c] = static_cast<uint16_t>(std::clamp(code, 0., double(White)) + .5);
                }
            }
            off_t at = Offset + (off_t(y + dy) * width + x) * 6;
            auto* data = reinterpret_cast<const char*>(row.data());
            size_t remaining = row.size() * sizeof(uint16_t);
            while (remaining) {
                const ssize_t done = pwrite(fd, data, remaining, at);
                if (done < 0 && errno == EINTR) continue;
                if (done <= 0) throw std::runtime_error("Cannot write N7 DNG strip");
                data += done;
                at += done;
                remaining -= done;
            }
        }
    }

    uint64_t clipped = 0;
    DngClipping split;

private:
    const Encoding encoding;
    unsigned width;
    int fd;
    std::vector<uint16_t> row;
};
}
