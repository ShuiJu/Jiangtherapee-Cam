#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>

namespace n7 {

class Preview {
public:
    Preview(const double* cameraToSrgb, float exposureScale, float headroom=1) : tone(makeTone(exposureScale)),
        shoulder(headroom>1 ? .82f/std::log1p(8.f*(2*headroom-.18f)) : 0.f) {
        std::copy_n(cameraToSrgb, matrix.size(), matrix.begin());
        // DngColor maps the camera neutral to equal sRGB. Solve M * neutral = (1, 1, 1).
        const auto* m = cameraToSrgb;
        const double r0 = m[3] - m[0], r1 = m[4] - m[1], r2 = m[5] - m[2];
        const double b0 = m[6] - m[0], b1 = m[7] - m[1], b2 = m[8] - m[2];
        std::array<double, 3> axis{r1*b2 - r2*b1, r2*b0 - r0*b2, r0*b1 - r1*b0};
        if (std::isfinite(axis[1]) && std::abs(axis[1]) > 1e-8) {
            const double red = axis[0] / axis[1];
            const double blue = axis[2] / axis[1];
            if (std::isfinite(red) && std::isfinite(blue) && red > 0. && blue > 0.) {
                neutral = {float(red), 1.f, float(blue)};
                inverseNeutral = {float(1. / red), 1.f, float(1. / blue)};
            }
        }
    }

    void pixel(float red, float green, float blue, uint8_t* rgba,
               const std::array<float, 3>* shading = nullptr) const {
        using Rgb = std::array<float, 3>;
        Rgb camera{red, green, blue};
        constexpr float repairStart = .97f;
        // Match JTL's full-loss end of the sensor-white feather. The instant
        // preview has no neighbourhood donors. Neither per-channel overshoot
        // nor chromatic lens gains carry colour when all anchors are gone.
        constexpr float fullLoss = .995f;
        if (shoulder>0) {
            // HDR samples already contain measured radiance beyond base white.
        } else if (std::min({red, green, blue}) >= fullLoss) {
            const float white = std::max({inverseNeutral[0], 1.f, inverseNeutral[2]});
            const float gain = shading ? (*shading)[1] : 1.f;  // mean of both greens
            for (size_t c = 0; c < camera.size(); ++c) camera[c] = neutral[c] * white * gain;
            shading = nullptr;
        } else if (std::max({red, green, blue}) > repairStart) {
            // At sensor white, a sample becomes a lower bound. Recover an achromatic
            // highlight from the largest white-balanced sample, leaving valid channels intact.
            const Rgb whiteBalanced{red*inverseNeutral[0], green, blue*inverseNeutral[2]};
            const float peak = std::max({whiteBalanced[0], whiteBalanced[1], whiteBalanced[2]});
            for (size_t c = 0; c < camera.size(); ++c) {
                const float saturation = std::clamp((camera[c] - repairStart) / (1.f - repairStart), 0.f, 1.f);
                const float weight = saturation*saturation*(3.f - 2.f*saturation);
                camera[c] += weight * std::max(0.f, peak*neutral[c] - camera[c]);
            }
        }
        // Sensor white is evaluated before optical gain, which can legitimately lift a valid sample above one.
        if (shading)
            for (size_t c = 0; c < camera.size(); ++c) camera[c] *= (*shading)[c];

        Rgb linear{};
        for (size_t c = 0; c < linear.size(); ++c) {
            const auto* row = matrix.data() + c*3;
            linear[c] = row[0]*camera[0] + row[1]*camera[1] + row[2]*camera[2];
        }
        const float luma = .2126f*linear[0] + .7152f*linear[1] + .0722f*linear[2];
        if (!(luma > 0.f) || (shoulder==0 && luma >= 1.f)) {
            const uint8_t code = luma >= 1.f ? 255 : 0;
            rgba[0] = rgba[1] = rgba[2] = code;
        } else {
            const float displayLuma = lookup(luma);
            const float hi = std::max({linear[0], linear[1], linear[2]});
            const float lo = std::min({linear[0], linear[1], linear[2]});
            const float highest = hi - luma, lowest = luma - lo;
            // Take the tone curve's contrast across the color, then apply it uniformly.
            const float span = hi - lo;
            float chromaScale = span > 1e-6f ? (lookup(hi) - lookup(lo)) / span : 0.f;
            // Preserve hue while fitting the chroma vector into the output gamut.
            if (chromaScale*highest > 1.f - displayLuma) chromaScale = (1.f - displayLuma) / highest;
            if (chromaScale*lowest > displayLuma) chromaScale = displayLuma / lowest;
            for (size_t c = 0; c < linear.size(); ++c) {
                const float display = displayLuma + chromaScale*(linear[c] - luma);
                rgba[c] = uint8_t(std::clamp(display, 0.f, 1.f)*255.f + .5f);
            }
        }
        rgba[3] = 255;
    }

private:
    static constexpr size_t ToneSize = 16384;
    std::array<float, 9> matrix{};
    std::array<float, 3> neutral{1.f, 1.f, 1.f};
    std::array<float, 3> inverseNeutral{1.f, 1.f, 1.f};
    std::array<float, ToneSize> tone;

    const float shoulder;
    float lookup(float linear) const {
        if (shoulder>0 && linear>.18f)
            linear=.18f+shoulder*std::log1p(8.f*(linear-.18f));
        return tone[size_t(std::clamp(linear, 0.f, 1.f)*(ToneSize-1) + .5f)];
    }

    static std::array<float, ToneSize> makeTone(float exposureScale) {
        // DC-S5M2X 2.7 Gamma base: internal mode 0, variant 0, group 2, slot 0.
        // Measured 14-bit -> 10-bit knots, without the optional 18-knot modifier.
        constexpr std::array<uint16_t, 49> input{
            0, 32, 64, 96, 128, 160, 192, 224, 256, 320, 384, 448, 512, 576, 640, 704,
            768, 896, 1024, 1152, 1280, 1408, 1536, 1664, 1792, 2048, 2304, 2560,
            2816, 3072, 3328, 3584, 4096, 4608, 5120, 5632, 6144, 6656, 7168, 7680,
            8191, 9216, 10320, 11264, 12288, 13003, 14336, 15360, 16383};
        constexpr std::array<uint16_t, 49> output{
            0, 12, 23, 34, 45, 56, 68, 79, 90, 112, 133, 154, 175, 195, 215, 235,
            255, 293, 331, 366, 401, 433, 464, 492, 520, 566, 604, 635, 665, 690,
            714, 734, 771, 802, 828, 850, 868, 883, 896, 908, 920, 940, 958, 971,
            984, 991, 1005, 1015, 1023};
        std::array<float, ToneSize> values{};
        size_t k = 0;
        const float gain = std::isfinite(exposureScale) && exposureScale > 0.f ? exposureScale : 1.f;
        for (size_t i = 0; i < values.size(); ++i) {
            // Anchor 18% gray near 118/255. Restore metering headroom below the shoulder.
            const float luma = float(i) / (values.size() - 1);
            const float x = std::min(1.f, gain*luma / (2.f + (gain - 2.f)*luma)) * input.back();
            while (x > input[k+1]) ++k;
            const float t = (x-input[k]) / (input[k+1]-input[k]);
            values[i] = (output[k] + t*(output[k+1]-output[k])) / output.back();
        }
        return values;
    }
};

}  // namespace n7
