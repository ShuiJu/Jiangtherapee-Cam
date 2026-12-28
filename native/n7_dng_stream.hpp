#pragma once

#include <cstdio>
#include <fstream>
#include <string>
#ifdef _WIN32
#include <filesystem>
#endif

namespace n7 {
// Single writer, called only after DngRaster::write returns. Publication failure
// disables overlap. It must never invalidate the independently committed raster.
class DngStream {
public:
    enum class Producer { Nano, Night };

    DngStream(const std::string& directory, Producer producer, unsigned width, unsigned height,
              unsigned offset)
        : root(directory + "/"), nano(producer == Producer::Nano), width(width), height(height) {
        std::ifstream request(root + "n7-stream", std::ios::binary);
        if (!request || !width || !height || ((width | height) & 1)) return;
        char bytes[33];
        request.read(bytes, sizeof(bytes));
        if (!request.eof() || request.bad()) return;
        const std::string token(bytes, size_t(request.gcount()));
        if (token.empty()) {
            active = nano; // v1 launcher
            return;
        }
        if (token.size() != 32 || token.find_first_not_of("0123456789abcdef") != std::string::npos) return;
        prefix = "{\"version\":2,\"token\":\"" + token + "\"";
        active = publish("n7-stream.json", prefix +
            (nano ? ",\"producer\":\"nano\",\"sensorScale\":2" : ",\"producer\":\"night\",\"sensorScale\":1") +
            ",\"width\":" + std::to_string(width) + ",\"height\":" + std::to_string(height) +
            ",\"stride\":" + std::to_string(6ull * width) + ",\"offset\":" + std::to_string(offset) +
            ",\"stripRows\":64,\"format\":\"RGB16LE\"}");
    }

    void written(unsigned x, unsigned y, unsigned w, unsigned h) {
        if (!active) return;
        if (x != nextX || y != nextY || !w || !h || w > width-x || h > height-y ||
            (x && h != bandHeight)) {
            active = false;
            return;
        }
        bandHeight = h;
        nextX += w;
        if (nextX != width) return;
        nextX = 0;
        nextY += h;
        if (nextY != height && nextY % 64) return;
        const auto rows = std::to_string(nextY);
        if (!prefix.empty()) active = publish("n7-rows.json", prefix + ",\"rows\":" + rows + "}");
        // Preserve the integer channel for existing Nano consumers only.
        if (nano && active) {
            const bool legacy = publish("n7-rows", rows);
            if (prefix.empty()) active = legacy;
        }
        if (nextY == height) active = false;
    }

private:
    bool publish(const char* name, const std::string& content) const {
        const auto path = root + name, tmp = path + ".tmp";
        std::ofstream file(tmp, std::ios::binary | std::ios::trunc);
        file << content;
        file.close();
        if (file) {
#ifdef _WIN32
            // MinGW std::rename cannot replace an existing destination.
            std::error_code error;
            std::filesystem::rename(tmp, path, error);
            if (!error) return true;
#else
            if (std::rename(tmp.c_str(), path.c_str()) == 0) return true;
#endif
        }
        std::remove(tmp.c_str());
        return false;
    }

    const std::string root;
    const bool nano;
    const unsigned width, height;
    std::string prefix;
    bool active = false;
    unsigned nextX = 0, nextY = 0, bandHeight = 0;
};
}
