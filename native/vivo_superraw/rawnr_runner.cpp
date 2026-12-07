#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <dlfcn.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

namespace {
constexpr int kMinBurstFrames = 4;
constexpr int kMaxFrames = 8;
constexpr int kWhite = 16383;
constexpr int kBlack = 1024;
constexpr uint16_t kUnwritten = 0xDEAD;
constexpr size_t kGuard = 256;

template <size_t N, typename T>
void put(std::array<uint8_t, N>& record, size_t offset, T value) {
    std::memcpy(record.data() + offset, &value, sizeof(value));
}

template <typename T>
T symbol(void* library, const char* name) {
    return reinterpret_cast<T>(dlsym(library, name));
}

bool integer(const char* text, int lower, int upper, int& output) {
    char* end;
    const long value = std::strtol(text, &end, 10);
    if (text == end || *end || value < lower || value > upper) return false;
    output = static_cast<int>(value);
    return true;
}

bool positive(const char* text, float& output) {
    char* end;
    output = std::strtof(text, &end);
    return text != end && *end == '\0' && std::isfinite(output) && output > 0;
}

struct Input {
    const char* path;
    int clarity;
    float analog, digital, exposure_ratio;
};

class MappedInput {
public:
    MappedInput() = default;
    MappedInput(const MappedInput&) = delete;
    MappedInput& operator=(const MappedInput&) = delete;
    ~MappedInput() { if (data_ != MAP_FAILED) munmap(data_, length_); }

    bool open_exact(const char* path, size_t length) {
        int fd = open(path, O_RDONLY | O_CLOEXEC);
        if (fd < 0) return false;
        struct stat info{};
        if (fstat(fd, &info) == 0 && S_ISREG(info.st_mode) && info.st_size == static_cast<off_t>(length)) {
            length_ = length;
            data_ = mmap(nullptr, length, PROT_READ | PROT_WRITE, MAP_PRIVATE, fd, 0);
        }
        close(fd);
        return data_ != MAP_FAILED;
    }

    void* data() const { return data_; }

private:
    void* data_ = MAP_FAILED;
    size_t length_ = 0;
};

using Frame = std::array<uint8_t, 0x148>;
using Destination = std::array<uint8_t, 0x298>;

template <size_t N>
void geometry(std::array<uint8_t, N>& record, int width, int height, int stride, void* pixels) {
    put(record, 0x00, width);
    put(record, 0x04, height);
    put(record, 0x08, stride);
    put(record, 0x0c, 14);
    put(record, 0x18, pixels);
    put(record, 0x20, -1);
    put(record, 0x24, width * height * 2);
}

bool output_signal(const char* path, uint16_t* pixels, size_t count) {
    constexpr int range = kWhite - kBlack;
    for (size_t i = 0; i < count; ++i) {
        const int signal = std::clamp(static_cast<int>(pixels[i]) - kBlack, 0, range);
        pixels[i] = (signal * kWhite + range / 2) / range;
    }
    FILE* file = std::fopen(path, "wb");
    if (!file) return false;
    const bool written = std::fwrite(pixels, sizeof(*pixels), count, file) == count;
    if (std::fclose(file) == 0 && written) return true;
    unlink(path);
    return false;
}

void restore_bayer_grid(uint16_t* pixels, int width, int height, int flip) {
    if (flip & 1) {
        for (int y = 0; y < height; ++y) {
            auto* row = pixels + static_cast<size_t>(y) * width;
            std::reverse(row, row + width);
        }
    }
    if (flip & 2) {
        for (int y = 0; y < height / 2; ++y) {
            auto* row = pixels + static_cast<size_t>(y) * width;
            auto* opposite = pixels + static_cast<size_t>(height - 1 - y) * width;
            std::swap_ranges(row, row + width, opposite);
        }
    }
}

int process(int width, int height, int reference, const std::vector<int>& batches,
            const char* output, float adrc, const std::array<float, 3>& wb,
            const std::vector<Input>& inputs, int bayer_flip) {
    // The executable gets its own linker search path and exits after one capture.
    void* library = dlopen("libvivo_raw_nr.so", RTLD_NOW | RTLD_LOCAL);
    if (!library) {
        std::fprintf(stderr, "RAWNR loader: %s\n", dlerror());
        return 2;
    }
    const auto cpu = symbol<int (*)(int)>(library, "vivoIacPlatformEnableRawnrDsp");
    const auto version = symbol<const void* (*)()>(library, "vivoRawnrGetVersion");
    const auto create = symbol<void* (*)(const void*)>(library, "vivoRawnrCreate");
    const auto setup = symbol<int (*)(void*, const void*)>(library, "vivoRawnrSetParam");
    const auto run = symbol<int (*)(void*, const void*, int, int, int, float, void*, void*)>(
        library, "vivoRawnrProcess");
    const auto release = symbol<int (*)(void**)>(library, "vivoRawnrUninit");
    const auto valid = symbol<int (*)(void*, int*)>(library, "vivoRawnrGetValidFrameNum");
    const auto ainr = symbol<int (*)(void*, int*)>(library, "vivoRawnrGetAINREnabledFlag");
    if (!cpu || !version || !create || !setup || !run || !release || cpu(0) != 0 || !version()) {
        std::fprintf(stderr, "RAWNR CPU entry points unavailable\n");
        return 2;
    }

    const size_t samples = static_cast<size_t>(width) * height;
    const int frame_count = static_cast<int>(inputs.size());
    std::vector<MappedInput> mappings(frame_count);
    std::vector<Frame> frames(frame_count);
    for (int i = 0; i < frame_count; ++i) {
        const Input& input = inputs[i];
        auto& frame = frames[i];
        if (!mappings[i].open_exact(input.path, samples * 2)) {
            std::fprintf(stderr, "RAWNR input %d has invalid size or cannot be mapped\n", i);
            return 3;
        }
        geometry(frame, width, height, width, mappings[i].data());
        put(frame, 0x130, input.clarity);
        put(frame, 0x134, input.analog);
        put(frame, 0x138, input.digital);
        put(frame, 0x13c, input.exposure_ratio);
        put(frame, 0x140, kBlack);
    }

    std::vector<uint16_t> buffer(samples + 2 * kGuard, kUnwritten);
    uint16_t* pixels = buffer.data() + kGuard;
    Destination destination{}, pending{};
    geometry(destination, width, height, width * 2, pixels);
    put(destination, 0x148, 9);
    put(destination, 0x14c, width);
    put(destination, 0x150, height);
    put(destination, 0x178, width * 2);
    std::array<uint8_t, 0x208> config{};
    for (size_t i = 0; i < wb.size(); ++i) put(config, 0x40 + i * sizeof(float), wb[i]);
    put(config, 0x174, 2);
    const std::array<int, 4> creation{0, 0, 4, 0};
    void* handle = create(creation.data());
    if (!handle) return 4;
    int status = setup(handle, config.data());
    int offset = 0;
    double process_ms = 0.0;
    for (const int count : batches) {
        if (status) break;
        const int end = offset + count;
        const bool last = end == frame_count;
        const int marked = reference >= offset && reference < end ? reference : 0;
        std::array<int, 8> options{last ? 1 : 0, 0, 2};
        const auto start = std::chrono::steady_clock::now();
        status = run(handle, frames.data() + offset, count, last, marked, adrc,
                     last ? destination.data() : pending.data(), options.data());
        process_ms += std::chrono::duration<double, std::milli>(
            std::chrono::steady_clock::now() - start).count();
        offset = end;
    }
    if (!status) {
        int valid_frames = -1, ainr_enabled = -1;
        const int valid_status = valid ? valid(handle, &valid_frames) : -1;
        const int ainr_status = ainr ? ainr(handle, &ainr_enabled) : -1;
        std::printf("JCam RAWNR submitted=%d valid=%d valid_status=%d ainr=%d ainr_status=%d\n",
                    frame_count, valid_frames, valid_status, ainr_enabled, ainr_status);
    }
    const int released = release(&handle);
    const bool intact = std::all_of(buffer.data(), pixels, [](auto code) { return code == kUnwritten; }) &&
        std::all_of(pixels + samples, buffer.data() + buffer.size(), [](auto code) { return code == kUnwritten; });
    const bool complete = std::all_of(pixels, pixels + samples, [](auto code) { return code <= kWhite; });
    std::printf("\nJCam RAWNR status=%d release=%d process_ms=%.3f samples=%zu complete=%d guard=%d\n",
                status, released, process_ms, samples, complete, intact);
    if (status || released || !intact || !complete) return 5;
    restore_bayer_grid(pixels, width, height, bayer_flip);
    return output_signal(output, pixels, samples) ? 0 : 6;
}
}  // namespace

int main(int argc, char** argv) {
    constexpr int first_frame = 10;
    constexpr int frame_arguments = 5;
    int width, height, reference;
    int bayer_flip = 0;
    const char* flip_env = std::getenv("JCAM_RAWNR_BAYER_FLIP");
    if (flip_env && !integer(flip_env, 0, 3, bayer_flip)) return 1;
    float adrc;
    std::array<float, 3> wb;
    const int frame_count = (argc - first_frame) / frame_arguments;
    if ((frame_count != 1 && frame_count < kMinBurstFrames) || frame_count > kMaxFrames ||
        argc != first_frame + frame_arguments * frame_count ||
        !integer(argv[1], 256, 8192, width) || !integer(argv[2], 256, 8192, height) ||
        ((width | height) & 1) || !integer(argv[3], 0, frame_count - 1, reference) ||
        !positive(argv[6], adrc) || !positive(argv[7], wb[0]) ||
        !positive(argv[8], wb[1]) || !positive(argv[9], wb[2])) return 1;
    std::vector<int> batches;
    int total = 0;
    for (const char* part = argv[4]; ; part += 2) {
        if (*part < '1' || *part > '0' + kMaxFrames) return 1;
        const int count = *part - '0';
        total += count;
        if (total > frame_count) return 1;
        batches.push_back(count);
        if (!part[1]) break;
        if (part[1] != '+') return 1;
    }
    if (total != frame_count) return 1;
    std::vector<Input> inputs(frame_count);
    for (int i = 0; i < frame_count; ++i) {
        const int at = first_frame + frame_arguments * i;
        auto& input = inputs[i];
        input.path = argv[at];
        if (!integer(argv[at + 1], 0, INT32_MAX, input.clarity) ||
            !positive(argv[at + 2], input.analog) || !positive(argv[at + 3], input.digital) ||
            !positive(argv[at + 4], input.exposure_ratio)) return 1;
    }
    return process(width, height, reference, batches, argv[5], adrc, wb, inputs, bayer_flip);
}
