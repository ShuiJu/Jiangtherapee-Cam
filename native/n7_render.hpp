#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <iterator>
#include <stdexcept>
#include <string>
#include <type_traits>
#include <vector>

namespace n7 {
class RenderCalibration {
    struct Map {
        unsigned rows = 0;
        double spacing = 1., origin = 0.;
        std::vector<float> horizontal;
    };

    static uint32_t be32(const uint8_t* p) {
        return uint32_t(p[0])<<24 | uint32_t(p[1])<<16 | uint32_t(p[2])<<8 | p[3];
    }

    template<class T> static T bigEndian(const uint8_t* p) {
        using UInt = std::conditional_t<sizeof(T) == 4, uint32_t, uint64_t>;
        UInt bits = 0;
        for (size_t i = 0; i < sizeof(T); ++i) bits = (bits << 8) | p[i];
        T value;
        std::memcpy(&value, &bits, sizeof(T));
        return value;
    }

public:
    RenderCalibration(unsigned width, unsigned height, const std::array<int, 4>& cfa, float fallback)
        : exposure(fallback), width(width), height(height), cfa(cfa) {}

    RenderCalibration(const std::string& path, unsigned width, unsigned height,
                      const std::array<int, 4>& cfa, float fallback)
        : RenderCalibration(width, height, cfa, fallback) {
        std::ifstream input(path, std::ios::binary);
        if (!input) return;
        std::vector<uint8_t> data((std::istreambuf_iterator<char>(input)), std::istreambuf_iterator<char>());
        if (data.size() < 12) throw std::runtime_error("Invalid N7 render calibration");
        std::memcpy(&exposure, data.data(), 4);
        std::memcpy(&darktableEv, data.data()+4, 4);
        std::memcpy(&meterSamples, data.data()+8, 4);
        if (!(std::isfinite(exposure) && exposure > 0.f)) exposure = fallback;
        if (data.size() == 12) return;
        readMaps(data.data()+12,data.size()-12);
    }

    void readMaps(const uint8_t* data,size_t size) {
        if (size < 4 || be32(data) != 4)
            throw std::runtime_error("Invalid N7 lens shading list");
        size_t offset = 4;
        for (unsigned i = 0; i < 4; ++i) {
            if (size-offset < 16 || be32(data+offset) != 9)
                throw std::runtime_error("Invalid N7 lens shading opcode");
            const size_t bytes = be32(data+offset+12);
            offset += 16;
            if (bytes < 76 || size-offset < bytes)
                throw std::runtime_error("Incomplete N7 lens shading map");
            const auto* body = data+offset;
            const unsigned y = be32(body), x = be32(body+4);
            const unsigned rows = be32(body+32), cols = be32(body+36);
            const auto sy = bigEndian<double>(body+40), sx = bigEndian<double>(body+48);
            const auto oy = bigEndian<double>(body+56), ox = bigEndian<double>(body+64);
            if (y > 1 || x > 1 || be32(body+8) != height || be32(body+12) != width ||
                !rows || rows > 256 || !cols || cols > 256 || bytes != 76+size_t(rows)*cols*4 ||
                !std::isfinite(sy) || !std::isfinite(sx) || !std::isfinite(oy) || !std::isfinite(ox) ||
                sy <= 0. || sx <= 0. || maps[2*y+x].rows)
                throw std::runtime_error("Invalid N7 lens shading geometry");
            std::vector<float> values(size_t(rows)*cols);
            for (size_t i = 0; i < values.size(); ++i) {
                const float value = bigEndian<float>(body+76+4*i);
                if (!std::isfinite(value) || value <= 0.f || value > 64.f)
                    throw std::runtime_error("Invalid N7 lens shading gain");
                values[i] = value;
            }
            addMap(2*y+x,rows,cols,sy,sx,oy,ox,values);
            offset += bytes;
        }
        if (offset != size) throw std::runtime_error("Unexpected N7 lens shading bytes");
    }

    float phaseGain(unsigned phase,unsigned x,unsigned y) const {
        const auto& map=maps[phase];
        if (!map.rows) return 1.f;
        double pos=std::clamp((((y+.5)/height)-map.origin)/map.spacing,0.,double(map.rows-1));
        unsigned top=unsigned(pos), bottom=std::min(top+1,map.rows-1);
        const float a=map.horizontal[size_t(top)*width+x];
        return a+(map.horizontal[size_t(bottom)*width+x]-a)*float(pos-top);
    }

    void addMap(unsigned phase, unsigned rows, unsigned cols, double sy, double sx,
                double oy, double ox, const std::vector<float>& values) {
        auto& map = maps[phase];
        map.rows = rows;
        map.spacing = sy;
        map.origin = oy;
        map.horizontal.resize(size_t(rows)*width);
        for (unsigned col = 0; col < width; ++col) {
            const double pos = std::clamp((((col+.5)/width)-ox)/sx, 0., double(cols-1));
            const unsigned left = unsigned(pos), right = std::min(left+1, cols-1);
            const float fraction = float(pos-left);
            for (unsigned row = 0; row < rows; ++row) {
                const float* points = values.data()+size_t(row)*cols;
                map.horizontal[size_t(row)*width+col] = points[left]+(points[right]-points[left])*fraction;
            }
        }
        ++mapCount;
    }

    void gains(unsigned y, unsigned first, unsigned count, std::vector<std::array<float, 3>>& output) const {
        if (output.size() != count) output.resize(count);
        std::fill(output.begin(), output.end(), std::array<float, 3>{});
        for (unsigned p = 0; p < maps.size(); ++p) {
            const auto& map = maps[p];
            const double pos = std::clamp((((y+.5)/height)-map.origin)/map.spacing, 0., double(map.rows-1));
            const unsigned top = unsigned(pos), bottom = std::min(top+1, map.rows-1);
            const float fraction = float(pos-top);
            const float* a = map.horizontal.data()+size_t(top)*width+first;
            const float* b = map.horizontal.data()+size_t(bottom)*width+first;
            const unsigned color = unsigned(cfa[p]);
            const float weight = color == 1 ? .5f : 1.f;
            for (unsigned x = 0; x < count; ++x)
                output[x][color] += weight*(a[x]+(b[x]-a[x])*fraction);
        }
    }

    float exposure, darktableEv = 0.f, meterSamples = 0.f;
    unsigned mapCount = 0;

private:
    unsigned width, height;
    std::array<int, 4> cfa;
    std::array<Map, 4> maps;
};
}  // namespace n7
