// g++ -std=c++17 -O2 tests/n7_dng_stream.cpp
#include "../native/n7_dng_stream.hpp"
#include <cassert>
#include <chrono>
#include <filesystem>
#include <iostream>

using n7::DngStream;
using Producer = DngStream::Producer;
namespace fs = std::filesystem;

int main() {
    const auto root = fs::temp_directory_path() /
        ("n7-stream-" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
    assert(fs::create_directory(root));
    const std::string token(32, 'a');
    const std::string prefix = "{\"version\":2,\"token\":\"" + token + "\"";
    auto read = [&](const char* name) {
        std::ifstream input(root/name);
        return std::string(std::istreambuf_iterator<char>(input), {});
    };
    auto reset = [&] {
        for (const auto& entry : fs::directory_iterator(root)) {
            assert(entry.path().extension() != ".tmp");
            fs::remove(entry.path());
        }
    };
    for (auto producer : {Producer::Nano, Producer::Night}) {
        const bool nano = producer == Producer::Nano;
        const unsigned w = nano ? 128 : 100, h = nano ? 96 : 66;
        std::ofstream(root/"n7-stream") << token;
        DngStream stream(root.string(), producer, w, h, 16384);
        const auto expected = prefix + (nano ?
            ",\"producer\":\"nano\",\"sensorScale\":2,\"width\":128,\"height\":96,\"stride\":768" :
            ",\"producer\":\"night\",\"sensorScale\":1,\"width\":100,\"height\":66,\"stride\":600") +
            ",\"offset\":16384,\"stripRows\":64,\"format\":\"RGB16LE\"}";
        assert(read("n7-stream.json") == expected);
        stream.written(0, 0, 64, 64);
        assert(!fs::exists(root/"n7-rows.json") && !fs::exists(root/"n7-rows"));
        stream.written(64, 0, w-64, 64);
        assert(read("n7-rows.json") == prefix + ",\"rows\":64}");
        stream.written(0, 64, w, h-64);
        assert(read("n7-rows.json") == prefix + ",\"rows\":" + std::to_string(h) + "}");
        assert(nano ? read("n7-rows") == "96" : !fs::exists(root/"n7-rows"));
        reset();
    }
    for (const auto& request : {std::string(), std::string(32, 'z'), std::string(33, 'a')}) {
        std::ofstream(root/"n7-stream") << request;
        DngStream legacy(root.string(), Producer::Nano, 128, 96, 16384);
        legacy.written(0, 0, 128, 96);
        assert(!fs::exists(root/"n7-stream.json"));
        assert(request.empty() ? read("n7-rows") == "96" : !fs::exists(root/"n7-rows"));
        reset();
    }
    std::ofstream(root/"n7-stream") << token;
    DngStream broken(root.string(), Producer::Night, 100, 60, 16384);
    broken.written(0, 0, 40, 60);
    broken.written(42, 0, 58, 60); // A gap must never publish a completion.
    broken.written(40, 0, 60, 60);
    assert(!fs::exists(root/"n7-rows.json"));
    reset();
    DngStream disabled(root.string(), Producer::Nano, 128, 96, 16384);
    disabled.written(0, 0, 128, 96);
    assert(fs::is_empty(root));
    fs::remove(root);
    std::cout << "N7 stream OK: v1 Nano, v2 Nano/Night, atomic progress, edge bands, gap and request guards\n";
}
