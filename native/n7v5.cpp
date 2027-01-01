#include <android/bitmap.h>
#include <android/asset_manager_jni.h>
#include <android/log.h>
#include <fcntl.h>
#include <jni.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/system_properties.h>
#include <unistd.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <future>
#include <functional>
#include <mutex>
#include <optional>
#include <string_view>
#include <vector>

#include "n7_raw.hpp"
#include "n7_motion.hpp"
#include <arm_neon.h>
#include <atomic>
#include "n7_preview.hpp"
#include "vivo_aihdr/brpx.hpp"
#include "n7_dng_raster.hpp"
#include "n7_hdr.hpp"
#include "n7_dng_stream.hpp"
#include "n7_preview_grid.hpp"
#include "n7_reference.hpp"
#include "n7_render.hpp"

namespace {
using aihdr::Brpx;
using aihdr::Clock;
using aihdr::require;
using Buffer = Brpx::Buffer;
using U = uint32_t;
using n7::Core;
using n7::MaxFrames;
using n7::Rect;
constexpr U Cells = 320, FrameCells = Cells + 8, Halo = n7::TileHalo / 2;
static_assert(Core == 2 * (Cells - 2 * Halo));
constexpr float Floor = 1e-6f;

struct alignas(16) U4 { U x, y, z, w; };
struct alignas(16) I4 { int x, y, z, w; };
struct alignas(16) F4 { float x, y, z, w; };
struct Lowpass { U4 image; I4 region, hregion; U4 rawWindow; };
struct Inputs {
    U4 image, flowGrid, window, query;
    I4 expected;
    U4 order, range, rawWindow;
};
struct FrameParameters { F4 alpha, beta, model0, model2; };
struct Unfold { U4 image, flowGrid, query, origin, cfa, rawWindow; };
struct FillUp { U4 fine, coarse; F4 scale; };
struct Norm { U4 dims, image, query, map, cfa, order; F4 alpha, beta, white; U4 rawWindow; };
static_assert(sizeof(Lowpass)==64 && sizeof(Inputs)==128 && sizeof(Unfold)==96 && sizeof(Norm)==160);
struct Finish { U4 dimensions, crop; F4 noise, white; };
struct Position { float x, y; };
struct Flow {
    std::vector<Position> shifts;
    std::vector<float> reliability;
    std::vector<float> motionPriors;
    std::vector<uint8_t> accepted;
    std::array<std::array<float, 6>, MaxFrames> affine{};
    U maxShiftPx = 0;
};

class Mapping {
public:
    Mapping(const std::string& name, size_t bytes) : bytes(bytes) {
        const int fd = open(name.c_str(), O_RDONLY | O_CLOEXEC);
        require(fd >= 0, "Cannot open " + name);
        struct stat info{};
        if (fstat(fd, &info) == 0 && size_t(info.st_size) == bytes)
            data = mmap(nullptr, bytes, PROT_READ, MAP_PRIVATE, fd, 0);
        close(fd);
        require(data != MAP_FAILED, "Cannot map " + name);
    }
    ~Mapping() { munmap(data, bytes); }
    Mapping(const Mapping&) = delete;
    Mapping& operator=(const Mapping&) = delete;
    void* data = MAP_FAILED;
private:
    size_t bytes;
};

template <class T>
std::vector<T> readFile(const std::string& name, size_t size) {
    std::vector<T> result(size);
    std::ifstream stream(name, std::ios::binary);
    require(bool(stream.read(reinterpret_cast<char*>(result.data()), size * sizeof(T))), "Cannot read " + name);
    return result;
}

class RawBurst {
public:
    struct Chunk {
        U first, end;
        Buffer values, flags;
    };

    RawBurst(Brpx& gpu, n7::RawPlan plan, const std::string& root, const std::vector<U>& sources)
        : plan(plan), gpu(gpu), root(root), sources(sources) {
        // Allocate capacity once. No grow-and-replace peak, even at edge-to-interior transitions.
        for (U first = 0; first < plan.frames; first += plan.chunkFrames) {
            const U end = std::min(first + plan.chunkFrames, plan.frames);
            const size_t plane = plan.sites * (end - first);
            chunks.push_back({first, end, gpu.hostBuffer(plane * sizeof(float)), gpu.hostBuffer(plane)});
        }
    }

    void load(Rect query) {
        const Rect next = plan.window(query);
        if (n7::same(next, active)) return;
        const auto start = Clock::now();
        const size_t full = size_t(plan.grid.width) * plan.grid.height;
        if (sources.empty()) {
            // Small standalone graph fixtures have contiguous per-burst files.
            require(!plan.windowed, "N7 PEAK_MEMORY: sample");
            Mapping raw(root+"/raw.f32", plan.frames*full*4), flags(root+"/kinds.u8", plan.frames*full);
            for (auto& c : chunks) {
                const size_t count = (c.end - c.first) * full;
                gpu.write(c.values, static_cast<const float*>(raw.data) + c.first*full, 4*count);
                gpu.write(c.flags, static_cast<const uint8_t*>(flags.data) + c.first*full, count);
            }
        } else {
            for (auto& c : chunks) upload(c, next, full);
        }
        active = next;
        uploadMs += 1000 * aihdr::seconds(start);
    }

    U4 window(Rect query) const {
        require(n7::same(active, plan.window(query)), "N7 stale RAW window");
        return {active.x, active.y, active.w, active.h};
    }

    const n7::RawPlan plan;
    double uploadMs = 0;
    U mappedChunks = 0;
    const Buffer& reference() const { return chunks.front().values; }
    const Buffer& referenceFlags() const { return chunks.front().flags; }
    std::vector<Chunk> chunks;

private:
    Brpx& gpu;
    const std::string& root;
    const std::vector<U>& sources;
    Rect active{};
    std::vector<float> scratch;
    std::vector<uint8_t> mask;

    void upload(Chunk& c, Rect r, size_t full) {
        // Pack edge windows densely so the kernel frame pitch is always r.w * r.h.
        const size_t sites = size_t(r.w) * r.h, n = (c.end - c.first) * sites;
        auto* dst = static_cast<float*>(gpu.writeMap(c.values, 4*n));
        auto* flags = static_cast<uint8_t*>(gpu.writeMap(c.flags, n));
        auto unmap = [&] {
            gpu.finishMap(c.values, dst);
            gpu.finishMap(c.flags, flags);
        };
        if (!dst || !flags) {
            unmap();
            dst = nullptr;
            flags = nullptr;
            scratch.resize(plan.windowSites);
            mask.resize(plan.windowSites);
        }
        auto loadFrame = [&](U f) {
            const std::string name = root + "/" + std::to_string(sources[f]);
            const size_t offset = (f - c.first) * sites;
            auto copy = [&](const uint16_t* sensor, const n7::Levels* levels,
                            const float* raw, const uint8_t* kinds) {
                if (dst) {
                    n7::copyWindow(r, plan.grid.width, sensor, levels, raw, kinds, dst+offset, flags+offset);
                    return;
                }
                // A failed host map must not require an extra full-resolution CPU frame.
                const U rows = U(plan.windowSites / r.w) & ~1u;
                require(rows > 0, "N7 INVALID_GEOMETRY: upload stripe");
                for (U y = 0; y < r.h; y += rows) {
                    const Rect stripe{r.x, r.y+y, r.w, std::min(rows, r.h-y)};
                    const size_t count = size_t(stripe.w) * stripe.h, pos = offset + size_t(y) * r.w;
                    n7::copyWindow(stripe, plan.grid.width, sensor, levels, raw, kinds, scratch.data(), mask.data());
                    gpu.write(c.values, scratch.data(), 4*count, 4*pos);
                    gpu.write(c.flags, mask.data(), count, pos);
                }
            };
            if (access((name+".levels").c_str(), F_OK) == 0) {
                Mapping sensor(name+".u16", 2*full);
                const auto levels = readFile<n7::Levels>(name+".levels", 1)[0];
                copy(static_cast<const uint16_t*>(sensor.data), &levels, nullptr, nullptr);
            } else {
                Mapping raw(name+".f32", 4*full), kinds(name+".u8", full);
                copy(nullptr, nullptr, static_cast<const float*>(raw.data), static_cast<const uint8_t*>(kinds.data));
            }
        };
        if (!dst) {
            for (U f = c.first; f < c.end; ++f) loadFrame(f);
            return;
        }
        try {
            std::atomic<U> next{c.first};
            auto worker = [&] { for (;;) { U f = next++; if (f >= c.end) break; loadFrame(f); } };
            std::future<void> other;
            if (!plan.windowed && c.end-c.first > 1) other = std::async(std::launch::async, worker);
            worker();
            if (other.valid()) other.get();
        } catch (...) {
            unmap();
            throw;
        }
        unmap();
        gpu.flush();
        ++mappedChunks;
    }
};

U4 phaseOrder(U4 cfa) {
    const U values[] = {cfa.x, cfa.y, cfa.z, cfa.w};
    U r = 4, b = 4, n = 0;
    for (U i = 0; i < 4; ++i) {
        if (values[i] == 0) r = i;
        if (values[i] == 1) ++n;
        if (values[i] == 2) b = i;
    }
    require(r < 4 && b < 4 && n == 2 && values[r ^ 1u] == 1 && values[b ^ 1u] == 1, "Invalid N7 CFA");
    return {r, r ^ 1u, b ^ 1u, b};
}

float median(std::vector<float> values) {
    const size_t mid = (values.size() - 1) / 2;
    std::nth_element(values.begin(), values.begin() + mid, values.end());
    return values[mid];
}

void fitFlow(Flow& flow, U w, U h) {
    const U gw = (w + 15) / 16, gh = (h + 15) / 16;
    const size_t samples = size_t(gw) * gh;
    const double scale = std::max(w, h);
    // The reference is also sampled through flow_at. Validate every accepted vector.
    for (const auto& p : flow.shifts)
        flow.maxShiftPx = std::max({flow.maxShiftPx, n7::shiftPixels(p.x), n7::shiftPixels(p.y)});
    for (U f = 1; f < flow.accepted.size(); ++f) {
        if (!flow.accepted[f]) continue;
        const auto* values = flow.shifts.data() + f * samples;
        std::vector<float> xval(samples), yval(samples);
        for (size_t i = 0; i < samples; ++i) {
            xval[i] = values[i].x;
            yval[i] = values[i].y;
        }
        cv::Vec3d cx(median(xval), 0, 0), cy(median(yval), 0, 0);
        auto coordinates = [&](size_t i) {
            return cv::Vec3d(1, (16.0 * (i % gw) + 7.5 - w * .5) / scale,
                                (16.0 * (i / gw) + 7.5 - h * .5) / scale);
        };
        auto residual = [&](size_t i, const cv::Vec3d& a, const cv::Vec3d& b) {
            const auto p = coordinates(i);
            const double u = values[i].x - a.dot(p), v = values[i].y - b.dot(p);
            return 4.0 * (u * u + v * v);
        };
        auto fit = [&](bool robust) {
            cv::Matx33d gram = cv::Matx33d::zeros();
            cv::Vec3d rx{}, ry{};
            double mass = 0;
            for (size_t i = 0; i < samples; ++i) {
                const auto p = coordinates(i);
                const double weight = robust ? 1 / (1 + residual(i, cx, cy)) : 1;
                mass += weight;
                for (int j = 0; j < 3; ++j) {
                    for (int k = 0; k < 3; ++k) gram(j, k) += weight * p[j] * p[k];
                    rx[j] += weight * p[j] * values[i].x;
                    ry[j] += weight * p[j] * values[i].y;
                }
            }
            gram(1, 1) += mass * 1e-8;
            gram(2, 2) += mass * 1e-8;
            const auto inverse = gram.inv();
            return std::pair{inverse * rx, inverse * ry};
        };
        auto [olsX, olsY] = fit(false);
        double difference = 0;
        for (size_t i = 0; i < samples; ++i)
            difference += std::log1p(residual(i, olsX, olsY)) - std::log1p(residual(i, cx, cy));
        if (difference <= 0) { cx = olsX; cy = olsY; }
        for (int i = 0; i < 5; ++i) std::tie(cx, cy) = fit(true);
        flow.affine[f] = {float(cx[0]), float(cy[0]), float(cx[1]), float(cy[1]), float(cx[2]), float(cy[2])};
    }
}

Flow readClassic(const std::string& root, U w, U h, U frames, std::vector<U>& sourceIndices) {
    const U gw = (w + 15) / 16, gh = (h + 15) / 16;
    Flow result;
    const size_t grid = size_t(gw) * gh;
    Mapping file(root + "/n7-classic.bin", frames + frames * grid * sizeof(Position));
    const auto* bytes = static_cast<const uint8_t*>(file.data);
    require(bytes[0] == 1 && *std::max_element(bytes, bytes + frames) == 1,
            "Invalid Classic frame flags");
    for (U f = 0; f < frames; ++f) if (bytes[f]) sourceIndices.push_back(f);
    result.motionPriors = n7::motionPriors(root, w, h, bytes, frames);
    result.accepted.assign(sourceIndices.size(), 1);
    result.shifts.resize(sourceIndices.size() * grid);
    for (size_t f = 0; f < sourceIndices.size(); ++f)
        std::memcpy(result.shifts.data() + f * grid, bytes + frames + sourceIndices[f] * grid * sizeof(Position),
                    grid * sizeof(Position));
    fitFlow(result, w, h);
    return result;
}

class Inference {
public:
    Inference(JNIEnv* env, jobject model, U cells)
        : env(env), model(model), cells(cells), frameCells(cells == 32 ? 32 : cells + 8),
          trust(size_t(frameCells)*frameCells),
          offset(2*trust.size()) {
        jclass cls = env->GetObjectClass(model);
        frameMethod = env->GetMethodID(cls, "frame", "(Ljava/nio/ByteBuffer;Ljava/nio/ByteBuffer;Ljava/nio/ByteBuffer;)V");
        priorMethod = env->GetMethodID(cls, "prior", "(Ljava/nio/ByteBuffer;Ljava/nio/ByteBuffer;Ljava/nio/ByteBuffer;)V");
        require(frameMethod && priorMethod, "Cannot bind N7 V5 model");
        env->DeleteLocalRef(cls);
        trustBuffer = wrap(trust.data(), trust.size());
        offsetBuffer = wrap(offset.data(), offset.size());
    }
    ~Inference() {
        env->DeleteLocalRef(trustBuffer);
        env->DeleteLocalRef(offsetBuffer);
    }
    void checkFrame(const float* input) {
        auto buffer = wrap(input, size_t(frameCells)*frameCells*17);
        run(frameMethod, buffer, trustBuffer, offsetBuffer);
        env->DeleteLocalRef(buffer);
        require(!env->ExceptionCheck(), "N7 V5 FrameCheck failed");
    }
    void restore(const float* stats, const float* aux, float* delta) {
        auto statsBuffer = wrap(stats, statsCount());
        auto auxBuffer = wrap(aux, auxCount());
        auto deltaBuffer = wrap(delta, deltaCount());
        run(priorMethod, statsBuffer, auxBuffer, deltaBuffer);
        env->DeleteLocalRef(deltaBuffer);
        env->DeleteLocalRef(statsBuffer);
        env->DeleteLocalRef(auxBuffer);
        require(!env->ExceptionCheck(), "N7 V5 prior failed");
    }
    size_t statsCount() const { return size_t(cells)*cells*16*18; }
    size_t auxCount() const { return size_t(cells)*cells*24; }
    size_t deltaCount() const { return size_t(cells)*cells*16*3; }

    const U cells, frameCells;
    std::vector<float> trust, offset;
private:
    JNIEnv* env;
    jobject model;
    jmethodID frameMethod, priorMethod;
    jobject trustBuffer, offsetBuffer;
    jobject wrap(const float* data, size_t count) {
        auto buffer = env->NewDirectByteBuffer(const_cast<float*>(data), count * sizeof(float));
        require(buffer, "Cannot bind N7 V5 tensor buffer");
        return buffer;
    }
    void run(jmethodID method, jobject a, jobject b, jobject c) {
        env->CallVoidMethod(model, method, a, b, c);
    }
};

class Pipeline {
    using ReadMapping = decltype(std::declval<Brpx&>().mapRead(std::declval<const Buffer&>(), 0));
    struct Prepared {
        U fx, fy, fw, fh;
        Buffer available;
        const Buffer* frameInputs;
        Lowpass lowpass;
        Inputs args;
        std::optional<ReadMapping> mapped;
        std::vector<std::unique_ptr<Brpx::PendingRead>> inputMaps;
    };

    struct ReferenceMix {
        U fx, fy, fw, fh;
        Buffer weights;
    };

    struct ReferenceCoverage {
        std::vector<float> weights;
        Rect patch;
        bool full;
    };

    struct Evidence {
        U fx, fy, fw, fh;
        Buffer available, confidence, offset;
        std::optional<ReferenceMix> referenceMix;
    };

    struct Features {
        Buffer physical, amp, sigma, valid;
        U tensorSlot;
        std::optional<ReferenceMix> referenceMix;
    };

    struct Tensors {
        Buffer stats, aux;
    };

    struct Scratch {
        std::optional<Buffer> buffer;
        size_t capacity = 0;
    };

public:
    Pipeline(Brpx& gpu, Inference& net, U width, U height, U4 cfa, const float* noise,
             RawBurst& raw, const Flow& registration,
             const Buffer& flow, const Buffer& reliability, const float* deghostReference, AAssetManager* assets,
             std::function<void(const char*)> checkpoint)
        : gpu(gpu), net(net), w(width), h(height), frames(U(registration.accepted.size())),
          cfa(cfa), order(phaseOrder(cfa)), raw(raw),
          registration(registration), flow(flow), reliability(reliability), deghostReference(deghostReference),
          assets(assets), checkpoint(std::move(checkpoint)) {
        if (this->checkpoint) {
            const size_t count = size_t((w + 7) / 8) * ((h + 7) / 8);
            if (frames == 1 && deghostReference) {
                const std::vector<U> single(count, 255u << 8);
                dropMap.emplace(gpu.buffer(count * sizeof(U), single.data()));
            } else {
                dropMap.emplace(gpu.zeros(count * sizeof(U)));
            }
        }
        std::array<float, 4> a{}, b{};
        FrameParameters frameArgs[MaxFrames];
        for (U f = 0; f < frames; ++f) {
            const float* values = noise + 8 * f;
            alpha[f] = {values[0], values[1], values[2], values[3]};
            beta[f] = {values[4], values[5], values[6], values[7]};
            const auto& m = registration.affine[f];
            frameArgs[f] = {alpha[f], beta[f], {m[0], m[1], m[2], m[3]}, {m[4], m[5], 0, 0}};
            for (U p = 0; p < 4; ++p) { a[p] += values[p] / frames; b[p] += values[p+4] / frames; }
        }
        auto rgb = [&](const auto& p) {
            const float g = (p[order.y] + p[order.z]) * .5f;
            return F4{p[order.x], g, p[order.w], .25f * (p[order.x] + 2*g + p[order.w])};
        };
        alphaRgb = rgb(a);
        betaRgb = rgb(b);
        frameParameters = gpu.buffer(frames * sizeof(FrameParameters), frameArgs);
        guide = floats(size_t(w) * h);
        if (!raw.plan.windowed) makeGuide({0, 0, w, h});
    }

private:
    void makeGuide(Rect q) {
        // Gradient reads up to three pixels outside the query. The staged
        // RAW halo also includes the guide's one-pixel reflected stencil.
        const Rect region = raw.plan.grid.grow(q, 4);
        gpu.call("n7v5_steer_guide", region.w, region.h, raw.reference(), guide,
                 U4{w, h, order.y, order.z}, raw.window(q), U4{region.x, region.y, 0, 0});
    }

    Prepared prepareFrameInputs(Rect q) {
        raw.load(q);
        const U4 rawWindow = raw.window(q);
        const U sw = w / 2, sh = h / 2, pw = q.w / 2, ph = q.h / 2;
        require(pw <= net.cells && ph <= net.cells, "N7 tile exceeds graph");
        const U fx = q.x > 8 ? q.x - 8 : 0, fy = q.y > 8 ? q.y - 8 : 0;
        const U fw = (std::min(w, q.x + q.w + 8) - fx) / 2;
        const U fh = (std::min(h, q.y + q.h + 8) - fy) / 2;
        const U gw = (w + 15) / 16, gh = (h + 15) / 16, mapPlane = fw * fh, cellPlane = pw * ph;
        const U x0 = fx / 2, y0 = fy / 2;
        const U sx = x0 > displacement() ? x0 - displacement() : 0;
        const U sy = y0 > displacement() ? y0 - displacement() : 0;
        const U sr = std::min(sw, x0 + fw + displacement()), sb = std::min(sh, y0 + fh + displacement());
        const U hy = sy > 4 ? sy - 4 : 0, hb = std::min(sh, sb + 4);
        const U ew = sr - sx, eh = sb - sy;
        const U4 image{w, h, frames, registration.reliability.empty() ? 1u : 0u};
        const I4 expected{int(sx), int(sy), int(ew), int(eh)};
        if(!fcInput) fcInput.emplace(gpu.hostBuffer(frameInputBytes(size_t(net.frameCells)*net.frameCells)));
        Prepared p{fx, fy, fw, fh, floats(frames * 4 * cellPlane),
                   &*fcInput,
                   {image, expected, {int(hy), int(hb-hy), 0, 0}, rawWindow},
                   {image, {gw, gh, w, h}, {x0, y0, fw, fh}, {(q.x-fx)/2, (q.y-fy)/2, pw, ph},
                    expected, order, {}, rawWindow}};
        submitFrameInputs(p, raw.chunks.front(), *p.frameInputs);
        return p;
    }

    size_t frameInputBytes(size_t plane) const {
        const U maxFrames = raw.chunks.front().end;
        return std::max(1u, maxFrames - (raw.chunks.size() == 1 ? 1u : 0u)) * 17 * plane * sizeof(float);
    }

    // Keep the chunk sizes and accumulation order unchanged. On a 50-frame
    // burst we can queue all FrameCheck inputs before the next expensive
    // unfold and use HTP while the GPU is busy. Cap the extra working set.
    bool queueNightInputs() {
        if (frames<=20 || frames>50 || raw.chunks.size()<2 || noNightQueue) return false;
        if (!extraInputs.empty()) return true;
        const size_t bytes=size_t(net.frameCells)*net.frameCells*17*sizeof(float);
        if (size_t(frames)*bytes>360ull*1024*1024) return false;
        try {
            for(size_t i=1;i<raw.chunks.size();++i){
                const auto& c=raw.chunks[i];
                extraInputs.emplace_back(gpu.hostBuffer(bytes*(c.end-c.first)));
            }
        } catch (const std::exception&) {
            extraInputs.clear();
            noNightQueue=true;
            return false;
        }
        return true;
    }

    void prepareMapped(Rect q,bool night) {
        prepared.emplace(prepareFrameInputs(q));
        auto& t=*prepared;
        // All writes to the shared low-pass scratch are in one in-order queue.
        if(!night){
            t.mapped.emplace(gpu.mapRead(*t.frameInputs,frameInputBytes(size_t(net.frameCells)*net.frameCells)));
            return;
        }
        const size_t bytes=size_t(net.frameCells)*net.frameCells*17*sizeof(float);
        t.inputMaps.emplace_back(std::make_unique<Brpx::PendingRead>(gpu,*t.frameInputs,frameInputBytes(size_t(net.frameCells)*net.frameCells)));
        for(size_t i=1;i<raw.chunks.size();++i){
            const auto& c=raw.chunks[i];
            submitFrameInputs(t,c,extraInputs[i-1]);
            t.inputMaps.emplace_back(std::make_unique<Brpx::PendingRead>(gpu,extraInputs[i-1],bytes*(c.end-c.first)));
        }
        gpu.flush();
    }

    void submitFrameInputs(const Prepared& tile, const RawBurst::Chunk& chunk, const Buffer& input) {
        Lowpass p = tile.lowpass;
        const U ew = p.region.z, eh = p.region.w, rows = p.hregion.y;
        const U capacity = raw.chunks.front().end;
        const U expectedCapacity = capacity + (raw.chunks.size() > 1 ? 1 : 0);
        const auto& horizontal = workspace(lowpassHorizontal, size_t(capacity) * 8 * ew * rows);
        const auto& expected = workspace(lowpassVertical, size_t(expectedCapacity) * 4 * ew * eh);
        const U planes = (chunk.end - chunk.first) * 4;
        // Keep reference lowpass in the first four planes for every subsequent chunk.
        const U expectedOffset = chunk.first == 0 ? 0 : 1;
        p.hregion.z = int(expectedOffset);
        gpu.dispatch("n7v5_lowpass_h", ew, rows, planes, chunk.values, chunk.flags, horizontal, p);
        gpu.dispatch("n7v5_lowpass_v", ew, eh, planes, horizontal, expected, p);
        Inputs args = tile.args;
        args.range = {chunk.first, chunk.end, expectedOffset, net.frameCells};
        gpu.call("n7v5_frame_inputs_f32", net.frameCells, net.frameCells, chunk.values, chunk.flags, raw.reference(),
                 raw.referenceFlags(), flow, reliability, expected, input, tile.available,
                 frameParameters, args);
    }

    Evidence evaluateFrames(Rect q) {
        const auto start = Clock::now();
        auto inputs = prepared ? std::move(*prepared) : prepareFrameInputs(q);
        prepared.reset();
        const U4 rawWindow = raw.window(q);
        auto [confidence, offset] = checkFrames(inputs);
        std::optional<ReferenceMix> mix;
        if (deghostReference && frames > 1) {
            const U4 grid{(w + 15) / 16, (h + 15) / 16, inputs.fw, inputs.fh};
            const auto& residual = workspace(motionResidual, 8ull * (frames - 1) * inputs.fw * inputs.fh);
            const auto& rejected = workspace(motionRejected, size_t(frames - 1) * inputs.fw * inputs.fh);
            for (const auto& chunk : raw.chunks) {
                const U support = chunk.end - std::max(1u, chunk.first);
                if (!support) continue;
                gpu.dispatch("n7v5_motion_residual", inputs.fw, inputs.fh, support,
                             chunk.values, chunk.flags, raw.reference(), raw.referenceFlags(),
                             flow, offset, frameParameters, residual,
                             U4{w, h, frames, 0}, grid, U4{inputs.fx / 2, inputs.fy / 2, chunk.first, 0}, rawWindow);
            }
            gpu.dispatch("n7v5_motion_weight", inputs.fw, inputs.fh, frames - 1, residual, confidence, rejected, grid);
            auto weights = floats(size_t(inputs.fw) * inputs.fh);
            gpu.call("n7v5_reference_mix", inputs.fw, inputs.fh, confidence, rejected, weights,
                     U4{inputs.fw, inputs.fh, frames - 1, 0});
            mix.emplace(ReferenceMix{inputs.fx, inputs.fy, inputs.fw, inputs.fh, std::move(weights)});
        }
        if (dropMap && frames > 1) {
            // The first evaluation and subsequent lookahead are both submitted in raster order.
            const U columns = (w + Core - 1) / Core;
            const U x = (diagnosticTile % columns) * Core, y = (diagnosticTile / columns) * Core;
            ++diagnosticTile;
            const U cw = (std::min(Core, w - x) + 7) / 8, ch = (std::min(Core, h - y) + 7) / 8;
            try {
                gpu.dispatch("n7v5_drop_map", cw, ch, 1, confidence, mix ? mix->weights : confidence, *dropMap,
                             U4{x / 8, y / 8, cw, ch}, U4{inputs.fx / 2, inputs.fy / 2, inputs.fw, inputs.fh},
                             U4{(w + 7) / 8, frames - 1, mix ? 1u : 0u, 0});
            } catch (const std::exception& error) {
                __android_log_print(ANDROID_LOG_WARN, "JCamN7", "Drop map: %s", error.what());
                dropMap.reset();
            }
        }
        frameMs += elapsed(start);
        return {inputs.fx, inputs.fy, inputs.fw, inputs.fh, std::move(inputs.available),
                std::move(confidence), std::move(offset), std::move(mix)};
    }

    Features prepareFeatures(Rect q, Evidence evidence, U slot) {
        const U4 rawWindow = raw.window(q);
        if (raw.plan.windowed) makeGuide(q);
        const auto& [fx, fy, fw, fh, available, confidence, offset, mix] = evidence;
        const U pw = q.w / 2, ph = q.h / 2, cellPlane = pw * ph;
        const U x2 = q.w * 2, y2 = q.h * 2, padded = net.cells * 4;
        const U gw = (w + 15) / 16, gh = (h + 15) / 16;
        const size_t rgb = size_t(x2) * y2 * 3;
        const auto& weight = workspace(moments[0], rgb);
        const auto& sum = workspace(moments[1], rgb);
        const auto& mx = workspace(moments[2], rgb);
        const auto& my = workspace(moments[3], rgb);
        const U4 query{q.x, q.y, q.w, q.h};
        if (!steerGradient) {
            const size_t side = 2 * net.cells;
            steerGradient.emplace(floats(2 * (side + 3) * (side + 3)));
            steerPrecision.emplace(floats(4 * (side + 1) * (side + 1)));
        }
        gpu.call("n7v5_steer_gradient", q.w + 3, q.h + 3, guide, *steerGradient, U4{w, h, 0, 0}, query);
        gpu.call("n7v5_steer_precision", q.w + 1, q.h + 1, *steerGradient, *steerPrecision, query);
        Unfold up{{w, h, frames, 3}, {gw, gh, fw, fh}, query, {fx, fy, 0, 0}, cfa, rawWindow};
        const auto& accumulated = workspace(unfoldState, raw.chunks.size() > 1 ? rgb * 4 : 1);
        for (const auto& chunk : raw.chunks) {
            up.origin.z = chunk.first;
            up.origin.w = chunk.end;
            gpu.call("n7v5_unfold", x2, y2, chunk.values, chunk.flags, flow, confidence, offset,
                     *steerPrecision, weight, sum, mx, my, accumulated, up);
        }
        auto physical = fill(sum, weight, q);
        auto packed = floats(3*cellPlane), cellAmp = floats(cellPlane), base = floats(3*cellPlane);
        auto amp = floats(cellPlane), sigma = floats(3*cellPlane), valid = gpu.buffer(3*cellPlane);
        if (!tensors[slot]) {
            tensors[slot].emplace(Tensors{gpu.hostBuffer(net.statsCount()*sizeof(float)),
                                         gpu.hostBuffer(net.auxCount()*sizeof(float))});
        }
        const auto& [stats, aux] = *tensors[slot];
        const Norm norm{{pw, ph, net.cells, net.cells}, {w, h, frames, 1}, {q.x, q.y, (q.x-fx)/2, (q.y-fy)/2},
                        {fw, fh, 1, registration.reliability.empty() ? 1u : 0u},
                        cfa, order, alphaRgb, betaRgb, {1, 1, 1, 0}, rawWindow};
        gpu.call("n7v5_norm_pack", pw, ph, physical, packed, cellAmp, norm);
        gpu.call("n7v5_norm_base_amp", pw, ph, packed, cellAmp, base, amp, sigma, norm);
        gpu.call("n7v5_norm_statistics_f32", padded, padded, physical, weight, sum, mx, my, base, amp, stats, norm);
        gpu.call("n7v5_norm_auxiliary_f32", net.cells, net.cells, raw.reference(), raw.referenceFlags(),
                 reliability, available,
                 confidence, physical, base, amp, sigma, aux, valid, norm);
        return {std::move(physical), std::move(amp), std::move(sigma), std::move(valid), slot,
                std::move(evidence.referenceMix)};
    }

    std::optional<ReferenceCoverage> referenceCoverage(Rect core, const ReferenceMix& mix) {
        std::vector<float> weights(size_t(mix.fw) * mix.fh);
        gpu.read(mix.weights, weights.data(), weights.size() * sizeof(float));
        const int gx = mix.fx / 2, gy = mix.fy / 2;
        const int left = std::max(0, int(core.x / 2) - gx);
        const int top = std::max(0, int(core.y / 2) - gy);
        const int right = std::min(int(mix.fw) - 1, int((core.x + core.w - 1) / 2) - gx);
        const int bottom = std::min(int(mix.fh) - 1, int((core.y + core.h - 1) / 2) - gy);
        int minX = right + 1, minY = bottom + 1, maxX = -1, maxY = -1;
        bool full = true;
        for (int y = top; y <= bottom; ++y)
            for (int x = left; x <= right; ++x) {
                const bool useReference = weights[size_t(y) * mix.fw + x] > 0.f;
                full &= useReference;
                if (!useReference) continue;
                minX = std::min(minX, x); minY = std::min(minY, y);
                maxX = std::max(maxX, x); maxY = std::max(maxY, y);
            }
        if (maxX < minX) return {};
        if (full) return ReferenceCoverage{{}, core, true};
        const int patchX = std::max(int(core.x), 2 * (gx + minX));
        const int patchY = std::max(int(core.y), 2 * (gy + minY));
        const int patchRight = std::min(int(core.x + core.w), 2 * (gx + maxX + 1));
        const int patchBottom = std::min(int(core.y + core.h), 2 * (gy + maxY + 1));
        return ReferenceCoverage{std::move(weights), {U(patchX), U(patchY), U(patchRight - patchX),
                                                      U(patchBottom - patchY)}, false};
    }

    n7::ReferencePatch decodeReference(Rect patch) {
        const auto start = Clock::now();
        if (checkpoint && !referenceTiles) checkpoint("LCNN-JDD first single-frame decode");
        auto& decoder = referenceDecoder();
        n7::ReferencePatch reference(decoder, assets, deghostReference, w, h, patch.x, patch.y,
                                     patch.x + patch.w, patch.y + patch.h, order.x);
        referenceMs += elapsed(start);
        ++referenceTiles;
        if (checkpoint && referenceTiles == 1) checkpoint(decoder.backend());
        return reference;
    }

    std::vector<float> referenceOnly(Rect core) {
        const auto start = Clock::now();
        const auto reference = decodeReference(core);
        std::vector<float> result(size_t(core.w) * core.h * 12);
        const U stride = 2 * core.w, rows = 2 * core.h;
        const size_t plane = size_t(stride) * rows;
        for (U y = 0; y < rows; ++y)
            for (U x = 0; x < stride; ++x) {
                const auto single = reference.sample(2 * core.x + x, 2 * core.y + y);
                for (U c = 0; c < 3; ++c) result[c * plane + y * stride + x] = single[c];
            }
        outputMs += elapsed(start);
        ++priorSkippedTiles;
        return result;
    }

    void replaceWithReference(std::vector<float>& result, Rect core, const ReferenceMix& mix,
                              const ReferenceCoverage& coverage) {
        const Rect patch = coverage.patch;
        const auto reference = decodeReference(patch);
        const int gx = mix.fx / 2, gy = mix.fy / 2;
        const size_t stride = 2 * core.w, plane = stride * (2 * core.h);
        // Each Bayer cell covers four output pixels per axis at 2x output size.
        for (int y = 2 * patch.y; y < int(2 * (patch.y + patch.h)); ++y) {
            const float* maskRow = coverage.weights.data() + size_t(y / 4 - gy) * mix.fw;
            const size_t row = size_t(y - 2 * core.y) * stride;
            for (int x = 2 * patch.x; x < int(2 * (patch.x + patch.w)); ++x) {
                if (maskRow[x / 4 - gx] <= 0.f) continue;
                const size_t pos = row + (x - 2 * core.x);
                const auto single = reference.sample(x, y);
                for (U c = 0; c < 3; ++c) result[c * plane + pos] = single[c];
            }
        }
    }

public:
    std::vector<float> tile(Rect q, Rect core, std::optional<Rect> next = {}, std::optional<Rect> afterNext = {}) {
        if (deghostReference && frames == 1) return referenceOnly(core);
        auto start = Clock::now();
        auto features = ahead ? std::move(*ahead) : prepareFeatures(q, evaluateFrames(q), 0);
        ahead.reset();
        featureMs += elapsed(start);
        std::optional<Evidence> nextEvidence=std::move(queuedEvidence);
        queuedEvidence.reset();
        if (next && !nextEvidence) nextEvidence.emplace(evaluateFrames(*next));
        const auto& [physical, amp, sigma, valid, slot, mix] = features;
        const auto coverage = mix ? referenceCoverage(core, *mix) : std::nullopt;
        const U nextSlot = 1 - slot;
        // Map the future FrameCheck tensor before the expensive unfold. This
        // lets HTP consume it while the GPU is still finishing the current
        // output. Chunked frames retain the original alternating buffers.
        // One resident window. Queue every RAW reader for next before loading
        // afterNext. The in-order queue and blocking maps/writes fence reuse.
        const bool canOverlap = afterNext && !raw.plan.windowed;
        const bool night = canOverlap && queueNightInputs();
        const bool overlap = night || (canOverlap && frames > 1 && frames <= 20 && raw.chunks.size()==1);
        const auto prepareNext = [&, nextSlot] {
            const auto submitted = Clock::now();
            if (overlap) prepareMapped(*afterNext,night);
            ahead.emplace(prepareFeatures(*next, std::move(*nextEvidence), nextSlot));
            nextEvidence.reset();
            if (!overlap && afterNext && frames <= 20) prepared.emplace(prepareFrameInputs(*afterNext));
            gpu.flush();
            lookaheadMs += elapsed(submitted);
        };
        if (coverage && coverage->full) {
            if (next) prepareNext();
            return referenceOnly(core);
        }
        const auto& [stats, aux] = *tensors[slot];
        start = Clock::now();
        // The previous tile's readback is complete. Bind the network output
        // to this same OpenCL allocation, with a conventional upload fallback.
        const size_t deltaBytes = net.deltaCount()*sizeof(float);
        if (!residual) residual.emplace(gpu.hostBuffer(deltaBytes));
        {
            auto statsMap = gpu.mapRead(stats, net.statsCount()*sizeof(float));
            auto auxMap = gpu.mapRead(aux, net.auxCount()*sizeof(float));
            const auto* statsData = stage(stats, statsMap.get(), net.statsCount(), statsFallback);
            const auto* auxData = stage(aux, auxMap.get(), net.auxCount(), auxFallback);
            auto* delta = static_cast<float*>(gpu.writeMap(*residual, deltaBytes));
            if (!delta) deltaFallback.resize(net.deltaCount());
            else ++mappedResiduals;
            featureMs += elapsed(start);
            try {
                std::future<void> lookahead;
                if (next) lookahead = std::async(std::launch::async, prepareNext);
                start = Clock::now();
                net.restore(statsData, auxData, delta ? delta : deltaFallback.data());
                priorMs += elapsed(start);
                if (lookahead.valid()) {
                    start = Clock::now();
                    lookahead.get();
                    lookaheadWaitMs += elapsed(start);
                }
            } catch (...) {
                gpu.finishMap(*residual, delta);
                throw;
            }
            start = Clock::now();
            if (delta) gpu.finishMap(*residual, delta);
            else gpu.write(*residual, deltaFallback.data(), deltaBytes);
        }
        const U pw = q.w / 2, ph = q.h / 2, padded = net.cells * 4;
        const U x2 = core.w * 2, y2 = core.h * 2;
        const size_t rgb = size_t(x2) * y2 * 3;
        const auto& output = workspace(outputScratch, rgb);
        auto failure = gpu.zeros(sizeof(U));
        const Finish p{{pw, ph, padded, padded}, {2*(core.x-q.x), 2*(core.y-q.y), x2, y2},
                       {std::sqrt(betaRgb.x), std::sqrt(betaRgb.y), std::sqrt(betaRgb.z), 0},
                       {1, 1, 1, 0}};
        gpu.dispatch("n7v5_apply_residual", x2, y2, 3, physical, *residual, amp, sigma, valid, output, failure, p);
        if (overlap && (night || prepared->mapped->get())) {
            gpu.flush();
            outputMs += elapsed(start);
            queuedEvidence.emplace(evaluateFrames(*afterNext));
            start=Clock::now();
        }
        U bad;
        gpu.read(failure, &bad, sizeof(bad));
        require(!bad, "Nonfinite N7 V5 output");
        std::vector<float> result(rgb);
        gpu.read(output, result.data(), rgb*sizeof(float));
        if (coverage) replaceWithReference(result, core, *mix, *coverage);
        outputMs += elapsed(start);
        return result;
    }

    double frameMs = 0, featureMs = 0, priorMs = 0, outputMs = 0, frameInferenceMs = 0, lookaheadMs = 0;
    double lookaheadWaitMs = 0;
    U mappedInputs = 0, copiedInputs = 0, mappedResiduals = 0;
    n7::MotionStats motionStats;
    double referenceMs = 0;
    U referenceTiles = 0, priorSkippedTiles = 0;
    const char* referenceBackend() const { return referenceDecoder().backend(); }
    void writeDropMap(const std::string& path) {
        if (!dropMap) return;
        const U header[]{(w + 7) / 8, (h + 7) / 8, frames - 1};
        std::vector<U> map(size_t(header[0]) * header[1]);
        gpu.read(*dropMap, map.data(), map.size() * sizeof(U));
        std::ofstream stream(path, std::ios::binary);
        stream.write(reinterpret_cast<const char*>(header), sizeof(header));
        stream.write(reinterpret_cast<const char*>(map.data()), map.size() * sizeof(U));
        require(bool(stream), "Cannot write N7 diagnostic map");
    }
private:
    Brpx& gpu;
    Inference& net;
    const U w, h, frames;
    const U4 cfa, order;
    RawBurst& raw;
    const Flow& registration;
    const Buffer &flow, &reliability;
    const float* const deghostReference;
    AAssetManager* const assets;
    const std::function<void(const char*)> checkpoint;
    std::optional<Buffer> dropMap;
    U diagnosticTile = 0;
    static neural::CompactSession& referenceDecoder() {
        // On SM8850, LCNN cooperative-matrix pipelines fail to compile and ncnn binds a null handle.
        static const bool allowCooperativeMatrix = [] {
            char soc[PROP_VALUE_MAX]{};
            __system_property_get("ro.soc.model", soc);
            return std::string_view(soc) != "SM8850";
        }();
        // Register Vulkan cleanup before the decoder so weights are freed first.
        neural::initGpu();
        static neural::CompactSession decoder(false, allowCooperativeMatrix);
        return decoder;
    }
    F4 alpha[MaxFrames], beta[MaxFrames], alphaRgb, betaRgb;
    std::optional<Buffer> fcInput;
    std::vector<Buffer> extraInputs;
    bool noNightQueue=false;
    std::optional<Buffer> residual;
    Scratch outputScratch;
    std::vector<float> deltaFallback;
    std::optional<Prepared> prepared;
    std::optional<Evidence> queuedEvidence;
    std::optional<Features> ahead;
    Buffer guide{nullptr, nullptr}, frameParameters{nullptr, nullptr};
    std::optional<Buffer> steerGradient, steerPrecision;
    Scratch lowpassHorizontal, lowpassVertical, motionResidual, motionRejected, unfoldState;
    std::array<Scratch, 4> moments;
    std::array<std::optional<Tensors>, 2> tensors;
    std::vector<float> frameFallback, statsFallback, auxFallback, confidenceStore, offsetStore;

    static double elapsed(Clock::time_point start) { return 1000 * aihdr::seconds(start); }
    U displacement() const { return raw.plan.displacement; }
    Buffer floats(size_t count, const float* data = nullptr) { return gpu.buffer(count*sizeof(float), data); }

    const Buffer& workspace(Scratch& scratch, size_t count) {
        // The in-order queue finishes each previous use before the next dispatch writes here.
        if (count > scratch.capacity) {
            scratch.buffer.emplace(floats(count));
            scratch.capacity = count;
        }
        return *scratch.buffer;
    }

    const float* stage(const Buffer& buffer, const void* mapped, size_t count, std::vector<float>& fallback) {
        if (mapped) {
            ++mappedInputs;
            return static_cast<const float*>(mapped);
        }
        ++copiedInputs;
        fallback.resize(count);
        gpu.read(buffer, fallback.data(), count*sizeof(float));
        return fallback.data();
    }

    std::pair<Buffer, Buffer> checkFrames(const Prepared& inputs) {
        const U w = inputs.fw, h = inputs.fh;
        const size_t plane = size_t(w) * h, stride = net.frameCells;
        if (frames == 1) return {floats(1), floats(1)};
        const size_t padded=size_t(stride)*stride;
        confidenceStore.resize((frames-1)*plane);
        offsetStore.resize((frames-1)*2*plane);
        auto& confidence=confidenceStore;
        auto& shifts=offsetStore;
        std::optional<Buffer> second;
        const bool queued=!inputs.inputMaps.empty();
        if(!queued && raw.chunks.size()>1) second.emplace(gpu.hostBuffer(frameInputBytes(padded)));
        for (size_t group = 0; group < raw.chunks.size(); ++group) {
            const auto& chunk = raw.chunks[group];
            const U first = std::max(chunk.first, 1u);
            const Buffer& current = queued && group ? extraInputs[group-1] :
                                    (group % 2 ? *second : *inputs.frameInputs);
            const size_t count = std::max<size_t>(1, (chunk.end - first) * 17 * padded);
            std::optional<ReadMapping> inputMap;
            if (!queued && !inputs.mapped) inputMap.emplace(gpu.mapRead(current, count*sizeof(float)));
            const auto* pointer=queued ? inputs.inputMaps[group]->get() :
                                (inputs.mapped ? inputs.mapped->get() : inputMap->get());
            const float* all = stage(current, pointer, count, frameFallback);
            if (!queued && group + 1 < raw.chunks.size()) {
                submitFrameInputs(inputs, raw.chunks[group+1], group % 2 ? *inputs.frameInputs : *second);
                gpu.flush();
            }
            for (U f = first; f < chunk.end; ++f) {
                if (!registration.accepted[f]) continue;
                const auto start=Clock::now();
                const auto* features = all+(f-first)*padded*17;
                net.checkFrame(features);
                frameInferenceMs+=elapsed(start);
                auto* dst=confidence.data()+(f-1)*plane;
                auto* sx=shifts.data()+(f-1)*2*plane;
                auto* sy=sx+plane;
                for(U y=0;y<h;++y){
                    size_t i=size_t(y)*w,j=size_t(y)*stride;
                    U x=0;
                    for(;x+4<=w;x+=4){
                        const auto t=vld1q_f32(net.trust.data()+j+x);
                        auto safe=vbslq_f32(vcltq_f32(t,vdupq_n_f32(0)),vdupq_n_f32(0),t);
                        safe=vbslq_f32(vcgtq_f32(safe,vdupq_n_f32(1)),vdupq_n_f32(1),safe);
                        vst1q_f32(dst+i+x,safe);
                        auto xy=vld2q_f32(net.offset.data()+2*(j+x));
                        vst1q_f32(sx+i+x,xy.val[0]);vst1q_f32(sy+i+x,xy.val[1]);
                    }
                    for(;x<w;x++){
                        dst[i+x]=std::clamp(net.trust[j+x],0.f,1.f);
                        sx[i+x]=net.offset[2*(j+x)];sy[i+x]=net.offset[2*(j+x)+1];
                    }
                }
                if (!registration.motionPriors.empty())
                    motionStats.apply(dst, features, w, h, net.frameCells, registration.motionPriors[f]);
            }
        }
        // Model offsets are normally within half a sensor pixel. Allow the
        // spare tap margin, but never dispatch unbounded or NaN coordinates.
        for (float shift : shifts)
            if (!(std::abs(shift) <= 4.f)) throw std::runtime_error("N7 INVALID_GEOMETRY: FrameCheck offset");
        return {floats(confidence.size(), confidence.data()), floats(shifts.size(), shifts.data())};
    }

    Buffer fill(const Buffer& sum, const Buffer& weight, Rect q) {
        struct Level { U w, h, globalW, globalH; Buffer sum, weight; };
        std::vector<Level> levels;
        levels.reserve(7);
        levels.push_back({q.w*2, q.h*2, w*2, h*2, Buffer(nullptr, sum.get_deleter()), Buffer(nullptr, sum.get_deleter())});
        for (U i = 0; i < 6 && std::min(levels.back().globalW, levels.back().globalH) >= 4; ++i) {
            const auto& prev = levels.back();
            const U nw=(prev.w+1)/2, nh=(prev.h+1)/2;
            auto s = floats(3*nw*nh), m = floats(3*nw*nh);
            gpu.dispatch("n7v5_fill_downsample", nw, nh, 3, i ? prev.sum : sum, i ? prev.weight : weight,
                         s, m, U4{prev.w, prev.h, nw, nh});
            levels.push_back({nw, nh, (prev.globalW+1)/2, (prev.globalH+1)/2, std::move(s), std::move(m)});
        }
        const auto& last = levels.back();
        auto estimate = floats(3*last.w*last.h);
        struct { U4 dimensions; F4 floor; } coarsest{{last.w, last.h, levels.size() > 1, 0}, {Floor, 1e-3f, 0, 0}};
        gpu.dispatch("n7v5_fill_coarsest", last.w, last.h, 3, levels.size() > 1 ? last.sum : sum,
                     levels.size() > 1 ? last.weight : weight, estimate, coarsest);
        for (int i=int(levels.size())-2; i>=0; --i) {
            const auto& fine=levels[i];
            const auto& coarse=levels[i+1];
            auto output=floats(3*fine.w*fine.h);
            const FillUp args{{fine.h,fine.w,2*q.y>>i,2*q.x>>i},
                              {coarse.h,coarse.w,coarse.globalH,coarse.globalW},
                              {float(double(coarse.globalH)/fine.globalH),float(double(coarse.globalW)/fine.globalW),Floor,0}};
            gpu.dispatch("n7v5_fill_upsample", fine.w, fine.h, 3, i ? fine.sum : sum, i ? fine.weight : weight,
                         estimate, output, args);
            estimate=std::move(output);
        }
        return estimate;
    }
};

std::string jtext(JNIEnv* env, jstring value) {
    require(value, "Missing N7 path");
    const char* chars = env->GetStringUTFChars(value, nullptr);
    require(chars, "Cannot read N7 path");
    auto release = [&](const char* ptr) { env->ReleaseStringUTFChars(value, ptr); };
    std::unique_ptr<const char, decltype(release)> guard(chars, release);
    return std::string(chars);
}

// A single admitted Nano job owns all mutable queue/kernel operations, including
// its joined lookahead. A recursive or concurrent job must never wait on a callback.
class NanoJob {
    inline static std::atomic_flag active = ATOMIC_FLAG_INIT;
public:
    NanoJob() {
        if (active.test_and_set()) throw std::runtime_error("N7 GPU job already active");
    }
    NanoJob(const NanoJob&) = delete;
    ~NanoJob() { active.clear(); }
};

Brpx& gpuEngine(const std::string& kernel) {
    // Warmup only initializes the engine. Once published it never mutates it.
    static std::mutex gpuMutex;
    std::lock_guard<std::mutex> lock(gpuMutex);
    static std::unique_ptr<Brpx> engine;
    if (!engine) {
        auto candidate = std::make_unique<Brpx>();
        const bool adreno = candidate->deviceName().find("Adreno") != std::string::npos;
        const char* options = adreno ? "-cl-std=CL1.2 -DN7V5_NATIVE_EXP" : "-cl-std=CL1.2";
        candidate->build(kernel, {"n7v5_lowpass_h", "n7v5_lowpass_v", "n7v5_frame_inputs_f32",
            "n7v5_motion_residual", "n7v5_motion_weight", "n7v5_reference_mix", "n7v5_drop_map",
            "n7v5_steer_guide", "n7v5_steer_gradient", "n7v5_steer_precision", "n7v5_unfold",
            "n7v5_fill_downsample", "n7v5_fill_coarsest", "n7v5_fill_upsample", "n7v5_norm_pack", "n7v5_norm_base_amp",
            "n7v5_norm_statistics_f32", "n7v5_norm_auxiliary_f32", "n7v5_apply_residual"}, options);
        engine = std::move(candidate);
    }
    return *engine;
}

class Output {
public:
    Output(JNIEnv* env, jobject bitmap, U width, U height, int flip, const double* matrix,
           const n7::RenderCalibration& calibration, float headroom)
        : env(env), bitmap(bitmap), width(width), height(height), flip(flip),
          preview(matrix, calibration.exposure, headroom), calibration(calibration) {
        require(!AndroidBitmap_getInfo(env, bitmap, &info) && info.format == ANDROID_BITMAP_FORMAT_RGBA_8888
            && n7::previewSize(flip>=5 ? height : width, flip>=5 ? width : height, info.width, info.height)
            && info.stride >= 4 * info.width,
            "Invalid N7 output bitmap");
        reduced = info.width*uint64_t(info.height) < uint64_t(width)*height;
        if (reduced && calibration.mapCount) {
            // Reserve before locking. No preview allocations in the tile writer.
            try { rowGains.reserve(width); } catch (const std::bad_alloc&) { return; }
        }
        if (AndroidBitmap_lockPixels(env, bitmap, reinterpret_cast<void**>(&pixels))) {
            if (!reduced) throw std::runtime_error("Cannot lock output bitmap");
            if (env->ExceptionCheck()) env->ExceptionClear();
            pixels=nullptr;
        }
    }
    ~Output() { if (pixels) AndroidBitmap_unlockPixels(env, bitmap); }
    void completed(const std::string& job) const {
        if (!reduced || !pixels) return;
        try {
            int fd=open((job+"/n7-preview-ok").c_str(),O_WRONLY|O_CREAT|O_EXCL,0600);
            if (fd>=0) close(fd);
        } catch (const std::bad_alloc&) {} // No marker means no embedded thumbnail.
    }
    void paste(Rect core, const std::vector<float>& rgb) {
        if (!pixels) return;
        const U stride = core.w * 2, plane = stride * core.h * 2;
        const n7::PreviewAxis cols{width, flip>=5 ? info.height : info.width};
        const n7::PreviewAxis rows{height, flip>=5 ? info.width : info.height};
        const U left=cols.first(core.x*2), right=cols.first((core.x+core.w)*2);
        const U bottom=rows.first((core.y+core.h)*2);
        for (U py=rows.first(core.y*2); py<bottom; ++py) {
            const U y=rows.sample(py);
            if (calibration.mapCount) calibration.gains(y, 2*core.x, stride, rowGains);
            for (U px=left; px<right; ++px) {
                const U x=cols.sample(px);
                const size_t i = size_t(y-2*core.y)*stride + x-2*core.x;
                U dx=px, dy=py;
                if (flip == 3) { dx=cols.target-1-px; dy=rows.target-1-py; }
                if (flip == 5) { dx=py; dy=cols.target-1-px; }
                if (flip == 6) { dx=rows.target-1-py; dy=px; }
                auto* dst = pixels + size_t(dy)*info.stride + 4*dx;
                const auto* gain = calibration.mapCount ? &rowGains[x-2*core.x] : nullptr;
                preview.pixel(rgb[i], rgb[i+plane], rgb[i+2*plane], dst, gain);
            }
        }
    }
private:
    JNIEnv* env;
    jobject bitmap;
    U width, height;
    int flip;
    AndroidBitmapInfo info{};
    bool reduced = false;
    uint8_t* pixels = nullptr;
    n7::Preview preview;
    const n7::RenderCalibration& calibration;
    std::vector<std::array<float, 3>> rowGains;
};
}

extern "C" JNIEXPORT void JNICALL Java_com_prismraw_camera_N7Job_warmNative(
    JNIEnv* env,jclass,jstring kernel){
    try {
        gpuEngine(jtext(env,kernel));
    } catch(const std::exception& e){
        if(!env->ExceptionCheck())env->ThrowNew(env->FindClass("java/io/IOException"),e.what());
    }
}
extern "C" JNIEXPORT jdoubleArray JNICALL Java_com_prismraw_camera_N7Job_runNative(
    JNIEnv* env, jobject self, jobject model, jstring kernels, jstring directory, jint width, jint height,
    jint flip, jintArray cfa, jfloatArray coefficients, jdoubleArray transform, jfloat previewExposureScale,
    jobject bitmap, jint cells, jboolean deghost, jobject javaAssets) {
    try {
        require(width >= 64 && height >= 64 && (cells == Cells || cells == 32), "N7 INVALID_GEOMETRY");
        const U w=width, h=height, gw=(w+15)/16, gh=(h+15)/16;
        const n7::TileGrid grid(w,h);
        const size_t sites=size_t(w)*h;
        const std::string root=jtext(env,directory);
        std::array<jint,4> phases{};
        env->GetIntArrayRegion(cfa,0,4,phases.data());
        const U4 layout{U(phases[0]), U(phases[1]), U(phases[2]), U(phases[3])};
        const auto noiseValues=env->GetArrayLength(coefficients);
        require(noiseValues >= 8 && noiseValues <= MaxFrames*8 && noiseValues%8 == 0,
                "N7 FRAME_COUNT");
        const U capturedFrames=noiseValues/8;
        float noise[MaxFrames*8]{};
        double matrix[9]{};
        env->GetFloatArrayRegion(coefficients,0,noiseValues,noise);
        env->GetDoubleArrayRegion(transform,0,9,matrix);
        auto started=Clock::now();
        // A null bitmap on a >48 MP output is a production DNG without a
        // thumbnail. Only small graph fixtures may bypass RAW admission.
        const bool sample=bitmap==nullptr && !n7::largeOutput(2*w,2*h);
        if (!sample) require(flip==0 || flip==3 || flip==5 || flip==6, "N7 INVALID_ORIENTATION");
        Flow motion;
        std::vector<U> sourceIndices;

        NanoJob admission;
        double prepareWaitMs=0;
        if (sample) {
            require(w <= 2*U(cells) && h <= 2*U(cells), "N7 INVALID_GEOMETRY: graph fixture");
            motion.accepted.assign(capturedFrames,1);
            motion.shifts=readFile<Position>(root+"/flow.f32", capturedFrames*gw*gh);
            motion.reliability=readFile<float>(root+"/reliability.f32", capturedFrames*sites/4);
            fitFlow(motion,w,h);
        } else {
            const auto waiting=Clock::now();
            auto await=env->GetMethodID(env->GetObjectClass(self),"finishPreparation","()V");
            require(await!=nullptr,"N7 alignment callback missing");
            env->CallVoidMethod(self,await);
            require(!env->ExceptionCheck(),"N7 preparation failed");
            env->GetFloatArrayRegion(coefficients,0,noiseValues,noise);
            motion=readClassic(root,w,h,capturedFrames,sourceIndices);
            prepareWaitMs=1000*aihdr::seconds(waiting);
            for (U f=0; f<sourceIndices.size(); ++f) {
                const U source=sourceIndices[f];
                if (source != f) std::copy_n(noise+8*source,8,noise+8*f);
            }
        }
        auto& gpu=gpuEngine(jtext(env,kernels));
        // A failed previous job may have dropped its handles while queued commands
        // still retain the allocations. Drain before taking a new memory snapshot.
        gpu.finish();
        Inference net(env,model,cells);
        const uint64_t allocation = gpu.rawAllocationBudget(), aggregate = gpu.rawAggregateBudget();
        uint64_t grant = aggregate;
        U chunkLimit = 20;
        if (!sample) {
            auto admit = env->GetMethodID(env->GetObjectClass(model), "admitRaw",
                                          "(Ljava/lang/String;IIIIIJJJ)J");
            require(admit, "N7 admission callback missing");
            const jlong bytes = env->CallLongMethod(model, admit, directory, width, height,
                    jint(capturedFrames), jint(sourceIndices.size()), jint(motion.maxShiftPx),
                    jlong(gpu.maxAllocation()), jlong(allocation), jlong(aggregate));
            require(!env->ExceptionCheck() && bytes > 0 && uint64_t(bytes) <= aggregate,
                    "N7 INVALID_RESOURCES: RAW grant");
            grant = uint64_t(bytes);
            auto limit = env->GetMethodID(env->GetObjectClass(model), "rawChunkFrames", "()I");
            require(limit, "N7 missing chunk budget");
            chunkLimit = U(env->CallIntMethod(model, limit));
            require(!env->ExceptionCheck() && chunkLimit && chunkLimit <= 20, "N7 invalid chunk budget");
        }
        const U used = U(motion.accepted.size());
        auto makePlan = [&](bool retry) {
            n7::RawPlan p(grid, used, motion.maxShiftPx, allocation, grant, retry);
            p.chunkFrames = std::min(p.chunkFrames, chunkLimit);
            return p;
        };
        const auto plan = makePlan(false);
        require(sample || grant == plan.bytes, "N7 INVALID_RESOURCES: Java/native budget mismatch");
        std::optional<RawBurst> storage;
        try {
            storage.emplace(gpu, plan, root, sourceIndices);
        } catch (const std::exception& error) {
            // No commands have been enqueued yet. The failed constructor released
            // every earlier chunk, so the retry never holds two sets of RAW buffers.
            if (sample || plan.windowed || plan.windowSites >= sites) throw;
            __android_log_print(ANDROID_LOG_WARN, "JCamN7", "Retry windowed RAW: %s", error.what());
            storage.emplace(gpu, makePlan(true),
                            root, sourceIndices);
        }
        RawBurst& input = *storage;
        if (!input.plan.windowed) input.load({0, 0, w, h});
        __android_log_print(ANDROID_LOG_INFO, "JCamN7", "RAW %s used=%u/%u shift=%u bytes=%llu chunks=%zu",
                            input.plan.windowed ? "WINDOWED" : "FULL", used, capturedFrames, motion.maxShiftPx,
                            static_cast<unsigned long long>(input.plan.bytes), input.chunks.size());
        const double prepare=1000*aihdr::seconds(started);
        auto flow=gpu.buffer(motion.shifts.size()*sizeof(Position),motion.shifts.data());
        auto reliability=motion.reliability.empty() ? gpu.buffer(sizeof(float))
            : gpu.buffer(motion.reliability.size()*sizeof(float),motion.reliability.data());
        std::optional<Mapping> reference;
        AAssetManager* assets = nullptr;
        if (deghost == JNI_TRUE) {
            require(javaAssets, "Missing N7 reference decoder assets");
            assets = AAssetManager_fromJava(env, javaAssets);
            require(assets, "Cannot open N7 reference decoder assets");
            reference.emplace(root + (sample ? "/raw.f32" : "/0.f32"),
                              (sample ? capturedFrames : 1) * sites * sizeof(float));
        }
        std::function<void(const char*)> checkpoint;
        if (!sample && access((root + "/n7-diagnostics").c_str(), F_OK) == 0) {
            const auto method = env->GetMethodID(env->GetObjectClass(self), "nativeCheckpoint", "(Ljava/lang/String;)V");
            require(method, "N7 diagnostic checkpoint callback missing");
            checkpoint = [=](const char* description) {
                auto message = env->NewStringUTF(description);
                if (!message) return;
                env->CallVoidMethod(self, method, message);
                env->DeleteLocalRef(message);
            };
        }
        Pipeline pipeline(gpu,net,w,h,layout,noise,input,motion,flow,reliability,
                          reference ? static_cast<const float*>(reference->data) : nullptr, assets, checkpoint);
        const auto progress=env->GetMethodID(env->GetObjectClass(self),"progress","(II)V");
        const U total=grid.count;
        U completed=0;
        std::vector<std::unique_ptr<Mapping>> hdrMaps;
        n7::HdrMerge hdr;
        std::ifstream info(root+"/hdr.txt");
        const U4 order=phaseOrder(layout);
        for (unsigned i=0;info && i<4;i++) {
            n7::HdrPlane plane{};
            float white;
            if (!(info>>plane.w>>plane.h>>plane.ratio>>white)) break;
            if (plane.w!=int(w) || plane.h!=int(h) || !(plane.ratio>=1.f/32.5f && plane.ratio<=32.5f)
                    || (i==0 && plane.ratio!=1)) break;
            plane.order={order.x,order.y,order.z,order.w};
            plane.margin=.025f;
            for (unsigned c=0;c<4;c++) {
                if (!(info>>plane.black[c]) || white-plane.black[c]<16) {info.setstate(std::ios::failbit); break;}
                plane.inv[c]=1/(white-plane.black[c]);
                plane.margin=std::max(plane.margin,4*plane.inv[c]);
            }
            if (!info) break;
            hdrMaps.emplace_back(std::make_unique<Mapping>(root+"/hdr"+std::to_string(i)+".u16",2*sites));
            plane.data=static_cast<const uint16_t*>(hdrMaps.back()->data);
            float observed=0;
            bool ok=!i || plane.registerTo(hdr.planes.front(),observed);
            __android_log_print(ANDROID_LOG_INFO,"JCamHDR","plane %u gain=%.6f observed=%.6f shift=%d,%d accepted=%d",
                                i,plane.ratio,observed,plane.dx,plane.dy,ok);
            if (!ok) continue;
            hdr.planes.push_back(plane);
            hdr.headroom=std::max(hdr.headroom,plane.ratio);
        }
        n7::DngRaster::Encoding encoding(hdr.headroom);
        uint64_t dngClipped=0;
        n7::DngClipping split;
        double dngWriteMs=0, renderCpuMs=0, renderWaitMs=0;
        const n7::RenderCalibration calibration(root+"/n7-render.bin", 2*w, 2*h, phases, previewExposureScale);
        if (sample) {
            const Rect whole{0,0,w,h};
            auto result=pipeline.tile(whole,whole);
            std::ofstream file(root+"/android-out.f32",std::ios::binary);
            require(bool(file.write(reinterpret_cast<const char*>(result.data()),result.size()*sizeof(float))),
                    "Cannot write N7 sample");
            completed=1;
        } else {
            n7::DngRaster dng(root+"/result.dng", 2*w, 2*h, encoding);
            n7::DngStream stream(root, n7::DngStream::Producer::Nano, 2*w, 2*h, dng.Offset);
            std::optional<Output> output;
            if (bitmap) output.emplace(env,bitmap,2*w,2*h,flip,matrix,calibration,hdr.headroom);
            std::future<void> rendering;
            auto finishRendering = [&] {
                if (!rendering.valid()) return;
                const auto start = Clock::now();
                rendering.get();
                renderWaitMs += 1000*aihdr::seconds(start);
            };
            while (completed < total) {
                const auto core=grid.core(completed), tile=grid.query(completed);
                auto upcoming = [&](U index) -> std::optional<Rect> {
                    if (index >= total) return {};
                    return grid.query(index);
                };
                auto rgb = pipeline.tile(tile,core,upcoming(completed+1),upcoming(completed+2));
                finishRendering();
                // The bitmap and DNG have one writer, with one completed tile in flight.
                rendering = std::async(std::launch::async, [&, core, rgb = std::move(rgb)]() mutable {
                    const auto renderStarted = Clock::now();
                    hdr.tile(2*core.x,2*core.y,2*core.w,2*core.h,rgb);
                    if (output) output->paste(core,rgb);
                    const auto writeStarted = Clock::now();
                    renderCpuMs += 1000*aihdr::seconds(renderStarted);
                    dng.write(2*core.x,2*core.y,2*core.w,2*core.h,rgb);
                    stream.written(2*core.x,2*core.y,2*core.w,2*core.h);
                    dngWriteMs += 1000*aihdr::seconds(writeStarted);
                });
                env->CallVoidMethod(self,progress,++completed,total);
                require(!env->ExceptionCheck(),"N7 progress callback failed");
            }
            finishRendering();
            if (output) output->completed(root);
            dngClipped=dng.clipped;
            split=dng.split;
        }
        if (!motion.motionPriors.empty()) {
            const auto& m = pipeline.motionStats;
            char summary[192];
            std::snprintf(summary, sizeof summary,
                "N7_MOTION_V1 aux=%u cells=%llu spatial=%llu trustBefore=%.3f trustAfter=%.3f",
                used-1, static_cast<unsigned long long>(m.cells), static_cast<unsigned long long>(m.spatial),
                m.before, m.after);
            __android_log_print(ANDROID_LOG_INFO, "JCamN7", "%s", summary);
            if (checkpoint) checkpoint(summary);
        }
        if (pipeline.referenceTiles)
            __android_log_print(ANDROID_LOG_INFO, "JCamN7", "LCNN-JDD backend=%s tiles=%u priorSkipped=%u decodeMs=%.1f",
                                pipeline.referenceBackend(), pipeline.referenceTiles, pipeline.priorSkippedTiles,
                                pipeline.referenceMs);
        try {
            pipeline.writeDropMap(root + "/n7-drop-map.bin");
        } catch (const std::exception& error) {
            __android_log_print(ANDROID_LOG_WARN, "JCamN7", "Drop map: %s", error.what());
        }
        struct rusage resources{};
        getrusage(RUSAGE_SELF,&resources);
        double values[n7::DngClipping::Metrics]{prepare,pipeline.frameMs,pipeline.featureMs,pipeline.priorMs,pipeline.outputMs,
                       1000*aihdr::seconds(started),double(resources.ru_maxrss),double(completed),double(cells),
                       double(Halo),pipeline.frameInferenceMs,double(pipeline.mappedInputs),double(pipeline.copiedInputs),
                       pipeline.lookaheadMs,double(std::count(motion.accepted.begin(),motion.accepted.end(),1)),
                       dngWriteMs,double(dngClipped),n7::DngRaster::Offset,double(encoding.black),
                        double(encoding.scale),n7::DngRaster::White,calibration.exposure,double(calibration.mapCount),
                       calibration.darktableEv,calibration.meterSamples,renderCpuMs,renderWaitMs,
                       pipeline.lookaheadWaitMs,input.uploadMs,double(input.mappedChunks),prepareWaitMs,0.0,
                       double(pipeline.mappedResiduals)};
        split.append(values);
        auto result=env->NewDoubleArray(std::size(values));
        if (!result) return nullptr;
        env->SetDoubleArrayRegion(result,0,std::size(values),values);
        return result;
    } catch (const std::exception& error) {
        if (!env->ExceptionCheck()) {
            jclass klass=env->FindClass("java/io/IOException");
            if (klass) env->ThrowNew(klass,error.what());
        }
        return nullptr;
    }
}
