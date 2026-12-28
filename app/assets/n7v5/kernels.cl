// Port of GlassCam N7 V5, product commit 25ca8b1b644d. See bundle NOTICE.

static inline float n7v5_f3(float3 v, uint i) {
    return i == 0u ? v.x : i == 1u ? v.y : v.z;
}
static inline float n7v5_f4(float4 v, uint i) {
    return i < 2u ? (i == 0u ? v.x : v.y) : (i == 2u ? v.z : v.w);
}
static inline uint n7v5_u4(uint4 v, uint i) {
    return i < 2u ? (i == 0u ? v.x : v.y) : (i == 2u ? v.z : v.w);
}



// Native FP32 sensor-domain kernels for N7-M v5 ("n7-camera-linear-2x-v5").
// Every symbol carries the n7v5_ prefix to prevent collisions with F5Kernels.metal
// when both sources are linked into default.metallib.

__constant float N7V5_FEATURE_LIMIT = 1024.0f;
__constant float N7V5_WEIGHT_SMOOTHING = 0.25f;

// JCam 8.6: this N7 prior works on the Bayer mosaic and never learned the saturation (1)
// or underflow (2) codes - in the current weights they drive the output to black. Fold
// them into 0 so the mosaic value passes through, and keep 3 (dead / outside support).
static inline uchar n7v5_kind(uchar k) { return k == 3 ? (uchar)3 : (uchar)0; }

__constant float N7V5_TAYLOR_POS_SIGMA_SQ = 0.25f;
__constant float N7V5_LN2 = 0.69314718055994530942f;

// Apple Silicon Metal GPU tanh(x) returns 0 at 44 and NaN at >=45 due to exp(2x) overflow.
// This helper preserves full precision near 0 and stays provably finite for all inputs.
static inline float n7v5_safe_tanh(float x) {
    float ax = fabs(x);
    if (ax < 0.5f) {
        return tanh(x);
    }
    float a = clamp(ax, 0.0f, 15.0f);
    float e = exp(-2.0f * a);
    float t = (1.0f - e) / (1.0f + e);
    return x < 0.0f ? -t : t;
}

static inline float n7v5_safe_asinh(float z) {
    float a = fabs(z);
    float r = a > 1e6f ? (log(a) + N7V5_LN2) : asinh(a);
    return z < 0.0f ? -r : r;
}

static inline float n7v5_log1p(float x) {
    if (x <= 0.0f) return 0.0f;
    float u = 1.0f + x;
    return (u == 1.0f) ? x : (log(u) * (x / (u - 1.0f)));
}

static inline float2 n7v5_flow_at(__global const float2 *flow, uint f, float gx_nat, float gy_nat,
                                  uint grid_h, uint grid_w) {
    float fx = clamp((gx_nat + 0.5f) / 16.0f - 0.5f, 0.0f, (float)(grid_w - 1));
    float fy = clamp((gy_nat + 0.5f) / 16.0f - 0.5f, 0.0f, (float)(grid_h - 1));
    int x0 = min((int)(floor(fx)), max((int)(grid_w) - 2, 0));
    int y0 = min((int)(floor(fy)), max((int)(grid_h) - 2, 0));
    int x1 = min(x0 + 1, (int)(grid_w) - 1);
    int y1 = min(y0 + 1, (int)(grid_h) - 1);
    float ax = fx - (float)(x0);
    float ay = fy - (float)(y0);
    uint base = f * grid_h * grid_w;
    float2 v00 = flow[base + (uint)(y0) * grid_w + (uint)(x0)];
    float2 v10 = flow[base + (uint)(y0) * grid_w + (uint)(x1)];
    float2 v01 = flow[base + (uint)(y1) * grid_w + (uint)(x0)];
    float2 v11 = flow[base + (uint)(y1) * grid_w + (uint)(x1)];
    float2 top = v00 * (1.0f - ax) + v10 * ax;
    float2 bot = v01 * (1.0f - ax) + v11 * ax;
    return top * (1.0f - ay) + bot * ay;
}

// The host supplies (sensor x, sensor y, packed width, packed height).
// Only buffer addresses use local coordinates. Flow, CFA, clamps and masks
// stay in full sensor coordinates. f is relative to the current chunk.
static inline uint n7v5_raw_index(uint4 window, uint f, uint x, uint y) {
    return (f * window.w + (y - window.y)) * window.z + (x - window.x);
}

// -----------------------------------------------------------------------------
// Stage 2a: Separable 9x9 valid-tap box lowpass (radius=4 packed cells)
// -----------------------------------------------------------------------------
typedef struct {
    uint4 image;    // (W, H, F, 0)
    int4 region;    // (scx0, scy0, sc_w, sc_h)
    int4 hregion;   // (hy0, h_rows, expected_frame_offset, 0)
    uint4 raw_window;
} N7V5LowpassParams;

__kernel void n7v5_lowpass_h(__global const float *raw, __global const uchar *kinds,
                           __global float2 *horiz,
                           N7V5LowpassParams p) {
    uint3 gid = (uint3)(get_global_id(0), get_global_id(1), get_global_id(2));
    uint lx = gid.x;
    uint ly = gid.y;
    uint fp = gid.z;
    uint sc_w = (uint)(p.region.z);
    uint h_rows = (uint)(p.hregion.y);
    uint F = p.image.z;
    if (lx >= sc_w || ly >= h_rows || fp >= F * 4) return;

    uint W = p.image.x;
    int sw = (int)(W >> 1);
    uint f = fp >> 2;
    uint phase = fp & 3u;
    uint py = phase >> 1;
    uint px = phase & 1u;

    int gy = p.hregion.x + (int)(ly);
    int gx = p.region.x + (int)(lx);
    uint row_base = n7v5_raw_index(p.raw_window, f, p.raw_window.x, (uint)gy * 2u + py);

    float sum_val = 0.0f;
    float sum_valid = 0.0f;
    for (int dx = -4; dx <= 4; ++dx) {
        int rx = clamp(gx + dx, 0, sw - 1);
        uint idx = row_base + ((uint)rx * 2u + px - p.raw_window.x);
        uchar k = kinds[idx];
        if (k <= 2) {
            sum_val += raw[idx];
            sum_valid += 1.0f;
        }
    }
    horiz[(fp * h_rows + ly) * sc_w + lx] = (float2)(sum_val, sum_valid);
}

__kernel void n7v5_lowpass_v(__global const float2 *horiz,
                           __global float *expected,
                           N7V5LowpassParams p) {
    uint3 gid = (uint3)(get_global_id(0), get_global_id(1), get_global_id(2));
    uint lx = gid.x;
    uint ly = gid.y;
    uint fp = gid.z;
    uint sc_w = (uint)(p.region.z);
    uint sc_h = (uint)(p.region.w);
    uint F = p.image.z;
    if (lx >= sc_w || ly >= sc_h || fp >= F * 4) return;

    int sh = (int)(p.image.y >> 1);
    uint h_rows = (uint)(p.hregion.y);
    int hy0 = p.hregion.x;
    int gy = p.region.y + (int)(ly);

    float2 total = (float2)(0.0f);
    for (int dy = -4; dy <= 4; ++dy) {
        int ry = clamp(gy + dy, 0, sh - 1);
        uint hly = (uint)(ry - hy0);
        total += horiz[(fp * h_rows + hly) * sc_w + lx];
    }
    float mass = total.y / 81.0f;
    float denom = max(mass, 1e-6f);
    const uint output_phase = fp + 4u * (uint)p.hregion.z;
    expected[(output_phase * sc_h + ly) * sc_w + lx] = (total.x / 81.0f) / denom;
}

// -----------------------------------------------------------------------------
// Stage 2b: 17-channel FrameCheck inputs + per-frame availability/censoring
// -----------------------------------------------------------------------------
typedef struct {
    uint4 image;        // (W, H, F, 0)
    uint4 flow_grid;    // (GW, GH, full_W, full_H)
    uint4 fc_window;    // (cx0, cy0, fw, fh) in packed cells
    uint4 q_local;      // (q_lx0, q_ly0, q_pw, q_ph) query slice inside fc_window
    int4 exp_origin;    // (scx0, scy0, sc_w, sc_h) expected buffer origin & dims
    uint4 order;        // canonical_cfa_order: [red, red^1, blue^1, blue]
    uint4 range;        // (first_frame, end_frame, expected_frame_offset, 0)
    uint4 raw_window;
} N7V5FrameInputsParams;

typedef struct {
    float4 alpha, beta;
    float4 model_k0, model_k2;
} N7V5FrameParameters;

static inline void n7v5_frame_inputs_impl(__global const float *raw, __global const uchar *kinds,
                                          __global const float *raw0, __global const uchar *kinds0,
                                          __global const float2 *flow,
                                          __global const float *reliability,
                                          __global const float *expected,
                                          __global float *inputs,
                                          __global float *out_available,
                                          __global const N7V5FrameParameters *frames,
                                          N7V5FrameInputsParams p,
                                          uint2 gid) {
    uint lx = gid.x;
    uint ly = gid.y;
    uint fw = p.fc_window.z;
    uint fh = p.fc_window.w;
    const uint pitch = p.range.w;
    if (lx >= fw || ly >= fh) {
        for(uint f=max(1u,p.range.x);f<p.range.y;++f){
            uint pos=((f-max(1u,p.range.x))*pitch*pitch+ly*pitch+lx)*17u;
            vstore16((float16)(0.0f),0,inputs+pos);
            inputs[pos+16u]=0.0f;
        }
        return;
    }

    uint W = p.image.x, H = p.image.y, F = p.image.z;
    int sw = (int)(W >> 1), sh = (int)(H >> 1);
    uint GW = p.flow_grid.x, GH = p.flow_grid.y;
    int cx = (int)(p.fc_window.x + lx);
    int cy = (int)(p.fc_window.y + ly);
    uint nx = (uint)(cx) * 2u;
    uint ny = (uint)(cy) * 2u;
    int scx0 = p.exp_origin.x, scy0 = p.exp_origin.y;
    int sc_w = p.exp_origin.z, sc_h = p.exp_origin.w;

    // Reference 4 physical phases, base lowpass, and reference spatial gradient squared.
    float ref_val[4];
    uchar ref_kind[4];
    bool ref_valid[4];
    float base[4];
    float grad_sq_ref[4];

    int cxl = max(cx - 1, 0), cxr = min(cx + 1, sw - 1);
    int cyu = max(cy - 1, 0), cyd = min(cy + 1, sh - 1);

    for (uint ph = 0; ph < 4; ++ph) {
        uint py = ph >> 1;
        uint px = ph & 1u;
        uint r_idx = n7v5_raw_index(p.raw_window, 0, nx + px, ny + py);
        uchar rk = kinds0[r_idx];
        ref_kind[ph] = rk;
        bool rv = (rk <= 2);
        ref_valid[ph] = rv;
        float rc = rv ? raw0[r_idx] : 0.0f;
        ref_val[ph] = rc;

        uint e_idx = (ph * (uint)(sc_h) + (uint)(cy - scy0)) * (uint)(sc_w) + (uint)(cx - scx0);
        base[ph] = expected[e_idx];

        uint idx_r = n7v5_raw_index(p.raw_window, 0, (uint)cxr * 2u + px, ny + py);
        uint idx_l = n7v5_raw_index(p.raw_window, 0, (uint)cxl * 2u + px, ny + py);
        uint idx_d = n7v5_raw_index(p.raw_window, 0, nx + px, (uint)cyd * 2u + py);
        uint idx_u = n7v5_raw_index(p.raw_window, 0, nx + px, (uint)cyu * 2u + py);
        float vr = (kinds0[idx_r] <= 2) ? 1.0f : 0.0f;
        float vl = (kinds0[idx_l] <= 2) ? 1.0f : 0.0f;
        float vd = (kinds0[idx_d] <= 2) ? 1.0f : 0.0f;
        float vu = (kinds0[idx_u] <= 2) ? 1.0f : 0.0f;
        float rr = (vr > 0.0f) ? raw0[idx_r] : 0.0f;
        float rl = (vl > 0.0f) ? raw0[idx_l] : 0.0f;
        float rd = (vd > 0.0f) ? raw0[idx_d] : 0.0f;
        float ru = (vu > 0.0f) ? raw0[idx_u] : 0.0f;
        float dr = rr - rc;
        float dl = rc - rl;
        float dd = rd - rc;
        float du = rc - ru;
        float wx = max(vr + vl, 1.0f);
        float wy = max(vd + vu, 1.0f);
        grad_sq_ref[ph] = rv ? (0.25f * ((dr * dr * vr + dl * dl * vl) / wx +
                                         (dd * dd * vd + du * du * vu) / wy)) : 0.0f;
    }

    float base_mean = 0.25f * (base[0] + base[1] + base[2] + base[3]);
    float4 a0 = frames[0].alpha, b0 = frames[0].beta;
    float a0_mean = 0.25f * (a0.x + a0.y + a0.z + a0.w);
    float b0_mean = 0.25f * (b0.x + b0.y + b0.z + b0.w);
    float b_pos = max(base_mean, 0.0f);
    float amplitude = b_pos + 2.0f * sqrt(max(a0_mean * b_pos + b0_mean, 1e-16f));

    bool in_query = (lx >= p.q_local.x && lx < p.q_local.x + p.q_local.z &&
                     ly >= p.q_local.y && ly < p.q_local.y + p.q_local.w);
    uint qlx = lx - p.q_local.x;
    uint qly = ly - p.q_local.y;
    uint q_pw = p.q_local.z;
    uint q_ph = p.q_local.w;

    float f_full_w = (float)(p.flow_grid.z);
    float f_full_h = (float)(p.flow_grid.w);
    float f_scale = max(max(f_full_h, f_full_w), 1.0f);
    float fx_c = (float)(nx) + 0.5f;
    float fy_c = (float)(ny) + 0.5f;
    float xn_c = (fx_c - 0.5f * f_full_w) / f_scale;
    float yn_c = (fy_c - 0.5f * f_full_h) / f_scale;

    for (uint f = p.range.x; f < p.range.y; ++f) {
        float val_norm[4];
        float ref_norm[4];
        float diff_ch[4];
        float zt_sq[4];
        float avail_p[4];
        float paired_count = 0.0f;

        for (uint ph = 0; ph < 4; ++ph) {
            uint py = ph >> 1;
            uint px = ph & 1u;
            float2 shift = n7v5_flow_at(flow, f, (float)(nx + px), (float)(ny + py), GH, GW);
            float sx = (((float)(nx + px) + shift.x) - (float)(px)) * 0.5f;
            float sy = (((float)(ny + py) + shift.y) - (float)(py)) * 0.5f;
            float x0 = floor(sx);
            float y0 = floor(sy);
            float fx = sx - x0;
            float fy = sy - y0;

            float tap_w[4] = {
                (1.0f - fx) * (1.0f - fy),
                fx * (1.0f - fy),
                (1.0f - fx) * fy,
                fx * fy
            };
            int tap_dx[4] = {0, 1, 0, 1};
            int tap_dy[4] = {0, 0, 1, 1};

            float mass = 0.0f, total = 0.0f, propagated = 0.0f;
            float afp = n7v5_f4(frames[f].alpha, ph);
            float bfp = n7v5_f4(frames[f].beta, ph);
            uint exp_phase = (f - p.range.x + p.range.z) * 4u + ph;
            uint exp_plane_base = exp_phase * (uint)(sc_h) * (uint)(sc_w);

            for (uint t = 0; t < 4; ++t) {
                int ix = (int)(x0) + tap_dx[t];
                int iy = (int)(y0) + tap_dy[t];
                bool inside = (ix >= 0 && ix < sw && iy >= 0 && iy < sh);
                int c_ix = clamp(ix, 0, sw - 1);
                int c_iy = clamp(iy, 0, sh - 1);
                uint raw_idx = n7v5_raw_index(p.raw_window, f - p.range.x,
                                              (uint)c_ix * 2u + px, (uint)c_iy * 2u + py);
                uchar k = n7v5_kind(kinds[raw_idx]);
                bool valid = inside && (k <= 2);
                float share = valid ? tap_w[t] : 0.0f;
                float v = valid ? raw[raw_idx] : 0.0f;
                mass += share;
                total += share * v;
                int e_ix = clamp(c_ix - scx0, 0, sc_w - 1);
                int e_iy = clamp(c_iy - scy0, 0, sc_h - 1);
                float exp_v = expected[exp_plane_base + (uint)(e_iy) * (uint)(sc_w) + (uint)(e_ix)];
                float var_tap = afp * max(exp_v, 0.0f) + bfp;
                propagated += (share * share) * var_tap;
            }

            float denom = max(mass, 1e-6f);
            float value = total / denom;
            float seen = mass;
            float source_var = propagated / (denom * denom);

            if (in_query) {
                uint obs_idx = ((f * 4u + ph) * q_ph + qly) * q_pw + qlx;
                out_available[obs_idx] = seen;
            }

            if (f >= 1) {
                float a0p = n7v5_f4(a0, ph);
                float b0p = n7v5_f4(b0, ph);
                float bp = max(base[ph], 0.0f);
                float sigma_base = sqrt(max(a0p * bp + b0p, 1e-16f));
                float ref_signal = (ref_kind[ph] == 0)
                    ? min(bp, max(ref_val[ph], 0.0f) + 3.0f * sigma_base)
                    : bp;
                float ref_var = a0p * ref_signal + b0p;

                bool paired = (seen > 0.0f) && ref_valid[ph];
                float raw_diff = value - ref_val[ph];
                diff_ch[ph] = paired ? (raw_diff / sqrt(max(source_var + ref_var, 1e-16f))) : 0.0f;
                float taylor_var = source_var + ref_var + N7V5_TAYLOR_POS_SIGMA_SQ * grad_sq_ref[ph];
                zt_sq[ph] = paired ? ((raw_diff * raw_diff) / max(taylor_var, 1e-16f)) : 0.0f;
                val_norm[ph] = paired ? ((value - base[ph]) / amplitude) : 0.0f;
                ref_norm[ph] = paired ? ((ref_val[ph] - base[ph]) / amplitude) : 0.0f;
                avail_p[ph] = seen;
                if (paired) paired_count += 1.0f;
            }
        }

        if (f >= 1) {
            float mask = 0.25f * (avail_p[0] * (ref_valid[0] ? 1.0f : 0.0f) +
                                  avail_p[1] * (ref_valid[1] ? 1.0f : 0.0f) +
                                  avail_p[2] * (ref_valid[2] ? 1.0f : 0.0f) +
                                  avail_p[3] * (ref_valid[3] ? 1.0f : 0.0f));
            bool has_paired = (mask > 0.0f);
            float rel = p.image.w ? 1.0f :
                clamp(reliability[(f * (uint)(sh) + (uint)(cy)) * (uint)(sw) + (uint)(cx)], 0.0f, 1.0f);

            float2 f_center = n7v5_flow_at(flow, f, fx_c, fy_c, GH, GW);
            float2 f_dx = n7v5_flow_at(flow, f, fx_c + 8.0f, fy_c, GH, GW)
                        - n7v5_flow_at(flow, f, fx_c - 8.0f, fy_c, GH, GW);
            float2 f_dy = n7v5_flow_at(flow, f, fx_c, fy_c + 8.0f, GH, GW)
                        - n7v5_flow_at(flow, f, fx_c, fy_c - 8.0f, GH, GW);
            float grad_sq = dot(f_dx, f_dx) + dot(f_dy, f_dy);
            float flow_grad = has_paired ? n7v5_log1p(grad_sq > 0.0f ? sqrt(max(grad_sq, 1e-24f)) : 0.0f) : 0.0f;

            float2 f_lap = n7v5_flow_at(flow, f, fx_c + 16.0f, fy_c, GH, GW)
                         + n7v5_flow_at(flow, f, fx_c - 16.0f, fy_c, GH, GW)
                         + n7v5_flow_at(flow, f, fx_c, fy_c + 16.0f, GH, GW)
                         + n7v5_flow_at(flow, f, fx_c, fy_c - 16.0f, GH, GW)
                         - 4.0f * f_center;
            float lap_sq = dot(f_lap, f_lap);
            float flow_lap = has_paired ? n7v5_log1p(lap_sq > 0.0f ? sqrt(max(lap_sq, 1e-24f)) : 0.0f) : 0.0f;

            float2 k0 = frames[f].model_k0.xy;
            float2 k1 = frames[f].model_k0.zw;
            float2 k2 = frames[f].model_k2.xy;
            float2 h_pred = k0 + k1 * xn_c + k2 * yn_c;
            float2 out_d = f_center - h_pred;
            float out_sq = dot(out_d, out_d);
            float flow_outlier = has_paired ? n7v5_log1p(out_sq > 0.0f ? sqrt(max(out_sq, 1e-24f)) : 0.0f) : 0.0f;

            float z_mean_sq = (zt_sq[0] + zt_sq[1] + zt_sq[2] + zt_sq[3]) / max(paired_count, 1.0f);
            float z_taylor = has_paired ? n7v5_log1p(z_mean_sq > 0.0f ? sqrt(max(z_mean_sq, 1e-24f)) : 0.0f) : 0.0f;

            float ch[17];
            for (uint k = 0; k < 4; ++k) {
                uint ph = n7v5_u4(p.order, k);
                ch[k]      = val_norm[ph];
                ch[4 + k]  = ref_norm[ph];
                ch[8 + k]  = diff_ch[ph];
            }
            ch[12] = rel * mask;
            ch[13] = flow_grad;
            ch[14] = flow_lap;
            ch[15] = flow_outlier;
            ch[16] = z_taylor;

            uint plane_stride = pitch * pitch;
            uint frame_base = (f - max(p.range.x, 1u)) * plane_stride + ly * pitch + lx;
            for (uint c = 0; c < 17; ++c) {
                float v = ch[c];

                inputs[frame_base * 17u + c] = clamp(v, -1024.0f, 1024.0f);
            }
        }
    }
}

__kernel void n7v5_frame_inputs_f32(__global const float *raw, __global const uchar *kinds,
                                  __global const float *raw0, __global const uchar *kinds0,
                                  __global const float2 *flow,
                                  __global const float *reliability,
                                  __global const float *expected,
                                  __global float *inputs,
                                  __global float *out_available,
                                  __global const N7V5FrameParameters *frames,
                                  N7V5FrameInputsParams p) {
    uint2 gid = (uint2)(get_global_id(0), get_global_id(1));
    n7v5_frame_inputs_impl(raw, kinds, raw0, kinds0, flow, reliability, expected,
                          inputs, out_available, frames, p, gid);
}

// -----------------------------------------------------------------------------
// Stage 3a: 2x Lattice Unfold. Under the 8.6 n7v5_kind policy only 0 and 3
// reach this stage. The upper/lower clipping sums are identically zero.
// Keep the same 16 taps, sample ordering, invalid mask and FP32 moments.
// -----------------------------------------------------------------------------
typedef struct {
    uint4 image;    // (W, H, F, flags: bit0=frame_check, bit1=offset)
    uint4 grid;     // (GW, GH, map_fw, map_fh)
    uint4 query;    // (qx, qy, qw, qh) in native pixels
    uint4 map_org;  // (fx, fy, first_frame, end_frame), origin in native pixels
    uint4 cfa;      // physical phase -> RGB channel (0,1,2)
    uint4 raw_window;
} N7V5UnfoldParams;

#pragma OPENCL FP_CONTRACT OFF
static inline int n7v5_reflect(int coordinate, int length) {
    return coordinate < 0 ? -coordinate : coordinate >= length ? 2 * length - 2 - coordinate : coordinate;
}

__kernel void n7v5_steer_guide(__global const float *raw, __global float *guide, uint4 shape,
                              uint4 raw_window, uint4 origin) {
    int x = (int)(origin.x + get_global_id(0)), y = (int)(origin.y + get_global_id(1));
    int width = (int)shape.x, height = (int)shape.y;
    uint phase = ((y & 1) << 1) | (x & 1);
    float center = raw[n7v5_raw_index(raw_window, 0, x, y)];
    if (phase != shape.z && phase != shape.w) {
        int left = n7v5_reflect(x - 1, width), right = n7v5_reflect(x + 1, width);
        int top = n7v5_reflect(y - 1, height), bottom = n7v5_reflect(y + 1, height);
        center = 0.25f * (raw[n7v5_raw_index(raw_window, 0, x, top)]
                        + raw[n7v5_raw_index(raw_window, 0, x, bottom)]
                        + raw[n7v5_raw_index(raw_window, 0, left, y)]
                        + raw[n7v5_raw_index(raw_window, 0, right, y)]);
    }
    guide[y * width + x] = center;
}

__kernel void n7v5_steer_gradient(__global const float *guide, __global float2 *gradient,
                                  uint4 shape, uint4 query) {
    int lx = (int)get_global_id(0), ly = (int)get_global_id(1);
    int width = (int)shape.x, height = (int)shape.y;
    int x = n7v5_reflect((int)query.x + lx - 2, width);
    int y = n7v5_reflect((int)query.y + ly - 2, height);
    int left = n7v5_reflect(x - 1, width), right = n7v5_reflect(x + 1, width);
    int top = n7v5_reflect(y - 1, height), bottom = n7v5_reflect(y + 1, height);
    float tl = guide[top * width + left], tr = guide[top * width + right];
    float bl = guide[bottom * width + left], br = guide[bottom * width + right];
    float gx = ((tr - tl) + 2.f * (guide[y * width + right] - guide[y * width + left]) + br - bl) * .25f;
    float gy = ((bl - tl) + 2.f * (guide[bottom * width + x] - guide[top * width + x]) + br - tr) * .25f;
    gradient[ly * (query.z + 3u) + lx] = (float2)(gx, gy);
}

__kernel void n7v5_steer_precision(__global const float2 *gradient, __global float4 *precision, uint4 query) {
    uint lx = get_global_id(0), ly = get_global_id(1);
    uint x = lx + (query.x == 0u && lx == 0u);
    uint y = ly + (query.y == 0u && ly == 0u);
    uint stride = query.z + 3u;
    float3 tensor = (float3)(0.f);
    for (uint dy = 0; dy < 3; ++dy) {
        for (uint dx = 0; dx < 3; ++dx) {
            float2 g = gradient[(y + dy) * stride + x + dx];
            tensor += (float3)(g.x * g.x, g.x * g.y, g.y * g.y);
        }
    }
    float trace = tensor.x + tensor.z;
    float half_gap = sqrt(fmax((trace * trace) * .25f - (tensor.x * tensor.z - tensor.y * tensor.y), 0.f));
    float4 matrix = (float4)(1.f / .09f, 0.f, 1.f / .09f, 0.f);
    if (trace > 1e-12f && 2.f * half_gap > 1e-6f * trace) {
        float l1 = fmax(.5f * trace + half_gap, 1e-12f), l2 = fmax(.5f * trace - half_gap, 0.f);
        float orientation = 1.f + sqrt(clamp((l1 - l2) / (l1 + l2 + 1e-12f), 0.f, 1.f));
        float cross = .12f * (1.f - .25f * orientation);
        float along = .12f * (1.f + 1.5f * orientation);
        cross = 1.f / fmax(cross * cross, .04f);
        along = 1.f / fmax(along * along, .04f);
        float side_x = l1 - tensor.z, side_y = l1 - tensor.x;
        float xy_squared = tensor.y * tensor.y;
        float2 direction = side_x * side_x + xy_squared > xy_squared + side_y * side_y
                           ? (float2)(side_x, tensor.y) : (float2)(tensor.y, side_y);
        float norm = sqrt(direction.x * direction.x + direction.y * direction.y);
        direction = norm > 1e-6f * l1 ? direction / norm : (float2)(1.f, 0.f);
        float delta = cross - along;
        matrix.xyz = (float3)(along + delta * (direction.x * direction.x),
                             delta * direction.x * direction.y,
                             along + delta * (direction.y * direction.y));
    }
    precision[ly * (query.z + 1u) + lx] = matrix;
}
#pragma OPENCL FP_CONTRACT ON

static inline float n7v5_map_at(__global const float *map, uint plane, int x0, int x1, int y0, int y1,
                               uint width, float wx, float wy) {
    float top = map[plane + y0 * width + x0] * (1.f - wx) + map[plane + y0 * width + x1] * wx;
    float bottom = map[plane + y1 * width + x0] * (1.f - wx) + map[plane + y1 * width + x1] * wx;
    return top * (1.f - wy) + bottom * wy;
}

static inline float3 n7v5_pair_colors(float4 samples, float3 even, float3 odd) {
    return (samples.s0 + samples.s2) * even + (samples.s1 + samples.s3) * odd;
}

static inline float4 n7v5_steer_exp(float4 exponent) {
#ifdef N7V5_NATIVE_EXP
    // Adreno's native exponential keeps the 16-tap gather on its fast math path.
    return native_exp(exponent);
#else
    return exp(exponent);
#endif
}

static inline float4 n7v5_motion_cell(__global const float *raw, uint index, uint width) {
    return (float4)(vload2(0, raw + index), vload2(0, raw + index + width));
}

static inline int4 n7v5_motion_valid(__global const uchar *kinds, uint index, uint width) {
    return convert_int4((uchar4)(vload2(0, kinds + index), vload2(0, kinds + index + width))) == 0;
}

// Evaluate the remaining mismatch at the same corrected coordinates used by the splat.
// Each lane is a physical Bayer phase, so the four noise profiles stay in sensor order.
__kernel void n7v5_motion_residual(__global const float *raw, __global const uchar *kinds,
                                  __global const float *raw0, __global const uchar *kinds0,
                                  __global const float2 *flow,
                                  __global const float *offset,
                                  __global const N7V5FrameParameters *frames,
                                  __global float8 *residual,
                                  uint4 image, uint4 grid, uint4 window, uint4 raw_window) {
    const uint x = get_global_id(0), y = get_global_id(1);
    const uint first = window.z, f = get_global_id(2) + max(1u, first);
    if (x >= grid.z || y >= grid.w) return;
    const uint width = raw_window.z;
    const int2 size = (int2)(image.x / 2, image.y / 2);
    const int2 cell = convert_int2(window.xy + (uint2)(x, y));
    const uint plane = grid.z * grid.w, pos = y * grid.z + x;
    const uint out = (f - 1) * plane + pos, shiftIndex = (f - 1) * 2 * plane + pos;
    const float2 center = convert_float2(cell * 2) + 0.5f;
    const float2 correction = (float2)(offset[shiftIndex], offset[shiftIndex + plane]);
    const float2 shift = n7v5_flow_at(flow, f, center.x, center.y, grid.y, grid.x) + correction;
    const float2 source = convert_float2(cell) + shift * 0.5f;
    if (!all(isfinite(source)) || any(source < 0.f) || any(source > convert_float2(size - 1))) {
        residual[out] = (float8)(0.f);
        return;
    }

    const uint ref = n7v5_raw_index(raw_window, 0, 2 * cell.x, 2 * cell.y);
    const float4 r = n7v5_motion_cell(raw0, ref, width);
    int4 valid = n7v5_motion_valid(kinds0, ref, width);
    const int2 topLeft = convert_int2_rtn(source);
    const float2 frac = source - convert_float2(topLeft);
    float4 value = 0.f, variance = 0.f;
    for (int dy = 0; dy < 2; ++dy) {
        for (int dx = 0; dx < 2; ++dx) {
            const int2 tap = min(topLeft + (int2)(dx, dy), size - 1);
            const uint index = n7v5_raw_index(raw_window, f - first, 2 * tap.x, 2 * tap.y);
            const float weight = (dx ? frac.x : 1.f - frac.x) * (dy ? frac.y : 1.f - frac.y);
            const float4 sample = n7v5_motion_cell(raw, index, width);
            if (weight > 0.f) valid &= n7v5_motion_valid(kinds, index, width);
            value += weight * sample;
            variance += weight * weight * (frames[f].alpha * max(sample, 0.f) + frames[f].beta);
        }
    }
    const uint left = cell.x > 0 ? ref - 2 : ref;
    const uint right = cell.x + 1 < size.x ? ref + 2 : ref;
    const uint top = cell.y > 0 ? ref - 2 * width : ref;
    const uint bottom = cell.y + 1 < size.y ? ref + 2 * width : ref;
    const float4 dl = r - n7v5_motion_cell(raw0, left, width);
    const float4 dr = r - n7v5_motion_cell(raw0, right, width);
    const float4 dt = r - n7v5_motion_cell(raw0, top, width);
    const float4 db = r - n7v5_motion_cell(raw0, bottom, width);
    const float4 gradientSq = (dl * dl + dr * dr + dt * dt + db * db) * 0.125f;
    variance += frames[0].alpha * max(r, 0.f) + frames[0].beta
             + N7V5_TAYLOR_POS_SIGMA_SQ * gradientSq;
    residual[out] = (float8)(select((float4)(0.f), value - r, valid),
                             select((float4)(0.f), sqrt(max(variance, 1e-16f)), valid));
}

__kernel void n7v5_motion_weight(__global const float8 *residual,
                                __global float *confidence, __global float *rejected,
                                uint4 grid) {
    const uint x = get_global_id(0), y = get_global_id(1), f = get_global_id(2);
    if (x >= grid.z || y >= grid.w) return;
    const uint frame = f * grid.z * grid.w, pos = frame + y * grid.z + x;
    rejected[pos] = 0.f;
    if (!any(residual[pos].hi > 0.f)) return;
    float8 sum = 0.f;
    float peak = 0.f;
    for (int dy = -1; dy <= 1; ++dy) {
        const uint row = frame + (uint)clamp((int)y + dy, 0, (int)grid.w - 1) * grid.z;
        for (int dx = -1; dx <= 1; ++dx) {
            const float8 sample = residual[row + (uint)clamp((int)x + dx, 0, (int)grid.z - 1)];
            sum += sample;
            const float4 point = fabs(sample.lo) / max(sample.hi, 1e-8f);
            peak = max(peak, max(max(point.x, point.y), max(point.z, point.w)));
        }
    }
    // Sum standard deviations because neighbouring warps can share source samples.
    const float4 z = fabs(sum.lo) / max(sum.hi, 1e-8f);
    const float mismatch = max(max(z.x, z.y), max(z.z, z.w));
    // 0.30 comes from the same-exposure vivo HDR Lite EV0 tuning. The sigma
    // thresholds apply to N7 linear RAW and must not be interpreted as 8-bit variance.
    const float keep = mix(1.f, 0.30f, smoothstep(4.f, 6.f, mismatch))
                     * (1.f - smoothstep(6.f, 8.f, mismatch));
    // Protect the boundary of strongly moving features where signed residuals cancel.
    const float motionKeep = min(keep, 1.f - smoothstep(6.f, 8.f, peak));
    rejected[pos] = 1.f - motionKeep;
    confidence[pos] *= motionKeep;
}

__kernel void n7v5_reference_mix(__global const float *confidence,
                                 __global const float *rejected,
                                 __global float *mixWeight, uint4 grid) {
    const uint x = get_global_id(0), y = get_global_id(1);
    if (x >= grid.x || y >= grid.y) return;
    const uint pos = y * grid.x + x, plane = grid.x * grid.y;
    uint contributing = 1; // The reference is always present.
    float motion = 0.f;
    for (uint f = 0; f < grid.z; ++f) {
        contributing += confidence[f * plane + pos] > 0.01f;
        motion = max(motion, rejected[f * plane + pos]);
    }
    mixWeight[pos] = motion > 0.5f && contributing < 7 ? 1.f : 0.f;
}

__kernel void n7v5_drop_map(__global const float *confidence, __global const float *mixWeight,
                            __global uint *map, uint4 core, uint4 window, uint4 layout) {
    const uint x = get_global_id(0), y = get_global_id(1);
    if (x >= core.z || y >= core.w) return;
    const uint sx = min((core.x + x) * 4 + 2 - window.x, window.z - 1);
    const uint sy = min((core.y + y) * 4 + 2 - window.y, window.w - 1);
    const uint pos = sy * window.z + sx, plane = window.z * window.w;
    uint dropped = 0;
    for (uint f = 0; f < layout.y; ++f)
        dropped += !(confidence[f * plane + pos] > 0.01f);
    const uint single = layout.z ? convert_uint_rte(255.f * clamp(mixWeight[pos], 0.f, 1.f)) : 0;
    map[(core.y + y) * layout.x + core.x + x] = dropped | (single << 8);
}

__kernel void n7v5_unfold(__global const float *raw, __global const uchar *kinds,
                        __global const float2 *flow,
                        __global const float *confidence, // [F-1, fh, fw] (support frames)
                        __global const float *offset,
                        __global const float4 *precision,
                        __global float *out_W,
                        __global float *out_S,
                        __global float *out_MX,
                        __global float *out_MY,
                        __global float *accumulated,
                        N7V5UnfoldParams p) {
    uint2 gid = (uint2)(get_global_id(0), get_global_id(1));
    uint out_w = p.query.z * 2u;
    uint out_h = p.query.w * 2u;
    if (gid.x >= out_w || gid.y >= out_h) return;

    uint W = p.image.x, H = p.image.y, F = p.image.z;
    bool use_fc = (p.image.w & 1u) != 0u;
    bool use_off = (p.image.w & 2u) != 0u;
    uint GW = p.grid.x, GH = p.grid.y;
    uint map_fw = p.grid.z, map_fh = p.grid.w;

    uint jx = p.query.x * 2u + gid.x;
    uint jy = p.query.y * 2u + gid.y;
    float qx = (float)(jx) * 0.5f - 0.25f;
    float qy = (float)(jy) * 0.5f - 0.25f;

    // Bilinear cell coordinates for confidence & offset maps.
    float yc = clamp(((float)(jy) + 0.5f) * 0.25f - 0.5f - (float)(p.map_org.y) * 0.5f,
                     0.0f, (float)(max((int)(map_fh) - 1, 0)));
    float xc = clamp(((float)(jx) + 0.5f) * 0.25f - 0.5f - (float)(p.map_org.x) * 0.5f,
                     0.0f, (float)(max((int)(map_fw) - 1, 0)));
    int y0_i = min((int)(floor(yc)), max((int)(map_fh) - 2, 0));
    int x0_i = min((int)(floor(xc)), max((int)(map_fw) - 2, 0));
    int y1_i = min(y0_i + 1, (int)(map_fh) - 1);
    int x1_i = min(x0_i + 1, (int)(map_fw) - 1);
    float wy = yc - (float)(y0_i);
    float wx = xc - (float)(x0_i);
    uint map_plane = map_fh * map_fw;

    const uint first = p.map_org.z, end = p.map_org.w;
    const uint pos = gid.y * out_w + gid.x;
    __global float *state = accumulated + (end < F || first != 0u ? 12u * pos : 0u);
    float3 W0 = (float3)(0.0f), S0 = (float3)(0.0f);
    float3 X0 = (float3)(0.0f), Y0 = (float3)(0.0f);
    if (first != 0u) {
        W0 = vload3(0, state); S0 = vload3(1, state);
        X0 = vload3(2, state); Y0 = vload3(3, state);
    }

    float4 m = precision[((gid.y + 1u) / 2u) * (p.query.z + 1u) + (gid.x + 1u) / 2u];
    for (uint f = first; f < end; ++f) {
        float2 shift = n7v5_flow_at(flow, f, qx, qy, GH, GW);
        if (f >= 1 && use_fc && use_off) {
            uint ob0 = ((f - 1u) * 2u) * map_plane;
            uint ob1 = ob0 + map_plane;
            shift.x += n7v5_map_at(offset, ob0, x0_i, x1_i, y0_i, y1_i, map_fw, wx, wy);
            shift.y += n7v5_map_at(offset, ob1, x0_i, x1_i, y0_i, y1_i, map_fw, wx, wy);
        }
        float sx = qx + shift.x;
        float sy = qy + shift.y;
        int bx = (int)floor(sx), by = (int)floor(sy);
        float trust = 1.f;
        if (f >= 1 && use_fc) {
            uint base = (f - 1u) * map_plane;
            trust = n7v5_map_at(confidence, base, x0_i, x1_i, y0_i, y1_i, map_fw, wx, wy);
        }
        const int4 x = (int4)(bx - 1, bx, bx + 1, bx + 2);
        const float4 ox = convert_float4(x) - sx;
        const float4 x_weight = (m.x * ox) * ox;
        const float4 cross_weight = (2.f * m.y) * ox;
        const int4 inside_x = (x >= 0) & (x < (int)W);
        const bool interior_x = bx >= 1 && bx + 2 < (int)W;
        const int4 local_x = clamp(x, 0, (int)W - 1) - (int)p.raw_window.x;
        for (int dy = -1; dy <= 2; ++dy) {
            const int y = by + dy;
            if (y < 0 || y >= (int)H) continue;
            const float oy = (float)y - sy;
            const uint row = n7v5_raw_index(p.raw_window, f - first, p.raw_window.x, (uint)y);
            const uchar4 raw_flags = interior_x ? vload4(0, kinds + row + local_x.s0)
                           : (uchar4)(kinds[row + local_x.s0], kinds[row + local_x.s1],
                                      kinds[row + local_x.s2], kinds[row + local_x.s3]);
            const uchar4 flags = (uchar4)(n7v5_kind(raw_flags.x), n7v5_kind(raw_flags.y),
                                          n7v5_kind(raw_flags.z), n7v5_kind(raw_flags.w));
            const float4 values = interior_x ? vload4(0, raw + row + local_x.s0)
                           : (float4)(raw[row + local_x.s0], raw[row + local_x.s1],
                                      raw[row + local_x.s2], raw[row + local_x.s3]);
            const int4 flags_i = convert_int4(flags);
            const int4 valid = inside_x & (flags_i <= 2);
            const float4 weights = select((float4)(0.f),
                n7v5_steer_exp(-.5f * (x_weight + cross_weight * oy + (m.z * oy) * oy)), valid);
            const uint phase = ((y & 1) << 1) | (x.s0 & 1);
            const uint c0 = n7v5_u4(p.cfa, phase), c1 = n7v5_u4(p.cfa, phase ^ 1u);
            const float4 mass = weights * trust;
            const float4 signal = mass * select((float4)(0.f), values, valid);
            const float4 mx = mass * (ox * 2.f), my = mass * (oy * 2.f);
            const float3 even = (float3)(c0 == 0u, c0 == 1u, c0 == 2u);
            const float3 odd = (float3)(c1 == 0u, c1 == 1u, c1 == 2u);
            W0 += n7v5_pair_colors(mass, even, odd);
            S0 += n7v5_pair_colors(signal, even, odd);
            X0 += n7v5_pair_colors(mx, even, odd);
            Y0 += n7v5_pair_colors(my, even, odd);
        }
    }

    if (end < F) {
        vstore3(W0, 0, state); vstore3(S0, 1, state);
        vstore3(X0, 2, state); vstore3(Y0, 3, state);
        return;
    }
    uint plane_stride = out_h * out_w;
    for (uint c = 0; c < 3; ++c) {
        uint idx = c * plane_stride + pos;
        out_W[idx]  = n7v5_f3(W0, c);
        out_S[idx]  = n7v5_f3(S0, c);
        out_MX[idx] = n7v5_f3(X0, c);
        out_MY[idx] = n7v5_f3(Y0, c);
    }
}

// -----------------------------------------------------------------------------
// Stage 3b: 6-level hole-free physical fill pyramid
// -----------------------------------------------------------------------------
typedef struct {
    uint4 dims; // (in_w, in_h, out_w, out_h)
} N7V5FillDownParams;

__kernel void n7v5_fill_downsample(__global const float *in_S,
                                 __global const float *in_W,
                                 __global float *out_S,
                                 __global float *out_W,
                                 N7V5FillDownParams p) {
    uint3 gid = (uint3)(get_global_id(0), get_global_id(1), get_global_id(2));
    uint x = gid.x, y = gid.y, c = gid.z;
    uint in_w = p.dims.x, in_h = p.dims.y, out_w = p.dims.z, out_h = p.dims.w;
    if (x >= out_w || y >= out_h || c >= 3) return;

    uint in_plane = in_h * in_w;
    uint base = c * in_plane;
    float s_sum = 0.0f, w_sum = 0.0f;
    for (uint dy = 0; dy < 2; ++dy) {
        uint sy = y * 2u + dy;
        if (sy >= in_h) continue;
        for (uint dx = 0; dx < 2; ++dx) {
            uint sx = x * 2u + dx;
            if (sx >= in_w) continue;
            uint idx = base + sy * in_w + sx;
            s_sum += in_S[idx];
            w_sum += in_W[idx];
        }
    }
    uint out_idx = (c * out_h + y) * out_w + x;
    out_S[out_idx] = s_sum;
    out_W[out_idx] = w_sum;
}

typedef struct {
    uint4 dims; // (w, h, has_pyramid, 0)
    float4 cfg; // (floor, min_mass, 0, 0)
} N7V5FillCoarsestParams;

__kernel void n7v5_fill_coarsest(__global const float *in_S,
                               __global const float *in_W,
                               __global float *out_est,
                               N7V5FillCoarsestParams p) {
    uint3 gid = (uint3)(get_global_id(0), get_global_id(1), get_global_id(2));
    uint x = gid.x, y = gid.y, c = gid.z;
    uint w = p.dims.x, h = p.dims.y;
    if (x >= w || y >= h || c >= 3) return;

    uint idx = (c * h + y) * w + x;
    float sv = in_S[idx];
    float wv = in_W[idx];
    if (p.dims.z == 0u) {
        out_est[idx] = sv / max(wv, p.cfg.x);
        return;
    }
    float min_mass = p.cfg.y;
    bool sparse = (wv < min_mass);
    float denom = sparse ? min_mass : wv;
    float frac = sparse ? (wv / min_mass) : 1.0f;
    out_est[idx] = (sv / denom) * (frac * (3.0f - 2.0f * frac));
}

typedef struct {
    uint4 fine;   // (lh, lw, oy, ox)
    uint4 coarse; // (clh, clw, ch, cw)
    float4 scale; // (ch/gh, cw/gw, floor, 0)
} N7V5FillUpParams;

__kernel void n7v5_fill_upsample(__global const float *fine_S,
                               __global const float *fine_W,
                               __global const float *coarse_est,
                               __global float *fine_est,
                               N7V5FillUpParams p) {
    uint3 gid = (uint3)(get_global_id(0), get_global_id(1), get_global_id(2));
    uint x = gid.x, y = gid.y, c = gid.z;
    uint lh = p.fine.x, lw = p.fine.y;
    if (x >= lw || y >= lh || c >= 3) return;

    uint oy = p.fine.z, ox = p.fine.w;
    uint clh = p.coarse.x, clw = p.coarse.y;
    uint ch = p.coarse.z, cw = p.coarse.w;

    float yy_g = ((float)(oy + y) + 0.5f) * p.scale.x - 0.5f;
    float xx_g = ((float)(ox + x) + 0.5f) * p.scale.y - 0.5f;
    float yy = clamp(clamp(yy_g, 0.0f, (float)(ch - 1)) - (float)(oy >> 1), 0.0f, (float)(clh - 1));
    float xx = clamp(clamp(xx_g, 0.0f, (float)(cw - 1)) - (float)(ox >> 1), 0.0f, (float)(clw - 1));

    int y0 = min((int)(floor(yy)), max((int)(clh) - 2, 0));
    int x0 = min((int)(floor(xx)), max((int)(clw) - 2, 0));
    int y1 = min(y0 + 1, (int)(clh) - 1);
    int x1 = min(x0 + 1, (int)(clw) - 1);
    float fy = yy - (float)(y0);
    float fx = xx - (float)(x0);

    uint cbase = c * clh * clw;
    float v00 = coarse_est[cbase + (uint)(y0) * clw + (uint)(x0)];
    float v10 = coarse_est[cbase + (uint)(y0) * clw + (uint)(x1)];
    float v01 = coarse_est[cbase + (uint)(y1) * clw + (uint)(x0)];
    float v11 = coarse_est[cbase + (uint)(y1) * clw + (uint)(x1)];
    float top = v00 * (1.0f - fx) + v10 * fx;
    float bot = v01 * (1.0f - fx) + v11 * fx;
    float coarse = top * (1.0f - fy) + bot * fy;

    uint idx = (c * lh + y) * lw + x;
    float sv = fine_S[idx];
    float wv = fine_W[idx];
    float trust = (wv < 1.0f) ? wv : 1.0f;
    fine_est[idx] = trust * (sv / max(wv, p.scale.z)) + (1.0f - trust) * coarse;
}

// -----------------------------------------------------------------------------
// Stage 3c: Local radiometric normalization (base, amplitude, statistics, auxiliary)
// -----------------------------------------------------------------------------
typedef struct {
    uint4 dims;      // (pw, ph, pw_pad, ph_pad) in packed cells
    uint4 image;     // (W, H, F, lowpass_radius)
    uint4 query;     // (qx, qy, q_fc_lx0, q_fc_ly0) qx/qy native; q_fc_l* in map cells
    uint4 map_dims;  // (map_fw, map_fh, frame_check_enabled, 0)
    uint4 cfa;       // physical phase -> RGB (0,1,2)
    uint4 order;     // canonical_cfa_order: [red, red^1, blue^1, blue]
    float4 alpha_rgb;// (aR, aG, aB, alpha_bar)
    float4 beta_rgb; // (bR, bG, bB, beta_bar)
    float4 white;    // (wR, wG, wB, 0)
    uint4 raw_window;
} N7V5NormParams;

__kernel void n7v5_norm_pack(__global const float *physical,
                           __global float *packed,
                           __global float *amp_cell,
                           N7V5NormParams p) {
    uint2 gid = (uint2)(get_global_id(0), get_global_id(1));
    uint cx = gid.x, cy = gid.y;
    uint pw = p.dims.x, ph = p.dims.y;
    if (cx >= pw || cy >= ph) return;

    uint w2 = pw * 4u, h2 = ph * 4u;
    uint plane2 = h2 * w2;
    uint cell_plane = ph * pw;

    float avg[3] = {0.0f, 0.0f, 0.0f};
    for (uint c = 0; c < 3; ++c) {
        float sum = 0.0f;
        uint cbase = c * plane2;
        for (uint dy = 0; dy < 4; ++dy) {
            uint row = cbase + (cy * 4u + dy) * w2 + cx * 4u;
            sum += physical[row] + physical[row + 1] + physical[row + 2] + physical[row + 3];
        }
        float v = sum * 0.0625f;
        avg[c] = v;
        packed[c * cell_plane + cy * pw + cx] = v;
    }

    float bright = max(0.25f * avg[0] + 0.5f * avg[1] + 0.25f * avg[2], 0.0f);
    float a_cell = bright + 2.0f * sqrt(max(p.alpha_rgb.w * bright + p.beta_rgb.w, 1e-16f));
    amp_cell[cy * pw + cx] = a_cell;
}

__kernel void n7v5_norm_base_amp(__global const float *packed,
                               __global const float *amp_cell,
                               __global float *out_base,
                               __global float *out_amp,
                               __global float *out_sigma,
                               N7V5NormParams p) {
    uint2 gid = (uint2)(get_global_id(0), get_global_id(1));
    uint cx = gid.x, cy = gid.y;
    uint pw = p.dims.x, ph = p.dims.y;
    if (cx >= pw || cy >= ph) return;

    uint cell_plane = ph * pw;
    uint pos = cy * pw + cx;

    float3 base_rgb;
    float amp;

    if (p.image.w == 0u) {
        base_rgb = (float3)(packed[pos], packed[cell_plane + pos], packed[2u * cell_plane + pos]);
        amp = amp_cell[pos];
    } else {
        // radius == 1: Weber-compatibility bilateral lowpass for base,
        // separable [0.25, 0.5, 0.25] log-domain Gaussian lowpass for amplitude.
        const float w1d[3] = {0.25f, 0.5f, 0.25f};
        float a_c = max(amp_cell[pos], 1e-24f);
        float w_sum = 0.0f;
        float3 acc = (float3)(0.0f);
        float log_acc = 0.0f;

        for (int dy = -1; dy <= 1; ++dy) {
            uint ny = (uint)(clamp((int)(cy) + dy, 0, (int)(ph) - 1));
            float wy = w1d[dy + 1];
            for (int dx = -1; dx <= 1; ++dx) {
                uint nx = (uint)(clamp((int)(cx) + dx, 0, (int)(pw) - 1));
                float w2d = wy * w1d[dx + 1];
                uint npos = ny * pw + nx;
                float a_raw = amp_cell[npos];
                log_acc += w2d * log(max(a_raw, 1e-12f));

                float compat = 1.0f;
                if (dy != 0 || dx != 0) {
                    float a_n = max(a_raw, 1e-24f);
                    float r = min(a_c, a_n) / max(a_c, a_n);
                    float t = (2.0f * r) / (1.0f + r * r);
                    compat = t * t;
                }
                float wk = w2d * compat;
                w_sum += wk;
                acc.x += wk * packed[npos];
                acc.y += wk * packed[cell_plane + npos];
                acc.z += wk * packed[2u * cell_plane + npos];
            }
        }
        base_rgb = acc / w_sum;
        amp = exp(log_acc);
    }

    out_amp[pos] = amp;
    for (uint c = 0; c < 3; ++c) {
        out_base[c * cell_plane + pos] = n7v5_f3(base_rgb, c);
        float sig = sqrt(max(n7v5_f4(p.alpha_rgb, c) * max(n7v5_f3(base_rgb, c), 0.0f) + n7v5_f4(p.beta_rgb, c), 1e-30f));
        out_sigma[c * cell_plane + pos] = sig;
    }
}

static inline void n7v5_norm_statistics_impl(__global const float *physical,
                                             __global const float *W_buf,
                                             __global const float *S_buf,
                                             __global const float *MX_buf,
                                             __global const float *MY_buf,
                                             __global const float *base_buf,
                                             __global const float *amp_buf,
                                             __global float *out_stats,
                                             N7V5NormParams p,
                                             uint2 gid) {
    uint pw = p.dims.x, ph = p.dims.y;
    uint pw_pad = p.dims.z, ph_pad = p.dims.w;
    uint w2_pad = pw_pad * 4u, h2_pad = ph_pad * 4u;
    if (gid.x >= w2_pad || gid.y >= h2_pad) return;

    uint w2 = pw * 4u, h2 = ph * 4u;
    uint sx = min(gid.x, w2 - 1u);
    uint sy = min(gid.y, h2 - 1u);

    // Bilinear align_corners=False upsampling of base and amplitude from [ph, pw] -> [4*ph, 4*pw].
    float yc = clamp(((float)(sy) + 0.5f) * 0.25f - 0.5f, 0.0f, (float)(ph - 1u));
    float xc = clamp(((float)(sx) + 0.5f) * 0.25f - 0.5f, 0.0f, (float)(pw - 1u));
    int y0 = min((int)(floor(yc)), max((int)(ph) - 2, 0));
    int x0 = min((int)(floor(xc)), max((int)(pw) - 2, 0));
    int y1 = min(y0 + 1, (int)(ph) - 1);
    int x1 = min(x0 + 1, (int)(pw) - 1);
    float fy = yc - (float)(y0);
    float fx = xc - (float)(x0);

    uint i00 = (uint)(y0) * pw + (uint)(x0);
    uint i10 = (uint)(y0) * pw + (uint)(x1);
    uint i01 = (uint)(y1) * pw + (uint)(x0);
    uint i11 = (uint)(y1) * pw + (uint)(x1);

    float a_top = amp_buf[i00] * (1.0f - fx) + amp_buf[i10] * fx;
    float a_bot = amp_buf[i01] * (1.0f - fx) + amp_buf[i11] * fx;
    float amp_2x = a_top * (1.0f - fy) + a_bot * fy;

    uint cell_plane = ph * pw;
    uint in_plane = h2 * w2;
    uint in_pos = sy * w2 + sx;
    uint out_plane = h2_pad * w2_pad;
    uint out_pos = gid.y * w2_pad + gid.x;

    for (uint c = 0; c < 3; ++c) {
        uint cb = c * cell_plane;
        float b_top = base_buf[cb + i00] * (1.0f - fx) + base_buf[cb + i10] * fx;
        float b_bot = base_buf[cb + i01] * (1.0f - fx) + base_buf[cb + i11] * fx;
        float base_2x = b_top * (1.0f - fy) + b_bot * fy;

        uint idx = c * in_plane + in_pos;
        float phys = physical[idx];
        float w = W_buf[idx];
        float s = S_buf[idx];
        float mx = MX_buf[idx];
        float my = MY_buf[idx];
        float denom = w + N7V5_WEIGHT_SMOOTHING;

        float f[6];
        f[0] = (phys - base_2x) / amp_2x;
        f[1] = (s - w * base_2x) / (denom * amp_2x);
        f[2] = n7v5_log1p(w) / N7V5_LN2;
        f[3] = mx / denom;
        f[4] = my / denom;
        f[5] = 0.0f; // n7v5_kind never emits clipped codes

        for (uint k = 0; k < 6; ++k) {
            float v = f[k];

            out_stats[out_pos * 18u + c * 6u + k] = clamp(v, -1024.0f, 1024.0f);
        }
    }
}

__kernel void n7v5_norm_statistics_f32(__global const float *physical,
                                     __global const float *W_buf,
                                     __global const float *S_buf,
                                     __global const float *MX_buf,
                                     __global const float *MY_buf,
                                     __global const float *base_buf,
                                     __global const float *amp_buf,
                                     __global float *out_stats,
                                     N7V5NormParams p) {
    uint2 gid = (uint2)(get_global_id(0), get_global_id(1));
    n7v5_norm_statistics_impl(physical, W_buf, S_buf, MX_buf, MY_buf,
                                            base_buf, amp_buf, out_stats, p, gid);
}

static inline void n7v5_norm_auxiliary_impl(__global const float *raw,
                                            __global const uchar *kinds,
                                            __global const float *reliability,
                                            __global const float *available,  // [F, 4, ph, pw]
                                            __global const float *confidence, // [F-1, map_fh, map_fw]
                                            __global const float *physical,   // [3, 4*ph, 4*pw]
                                            __global const float *base_buf,   // [3, ph, pw]
                                            __global const float *amp_buf,    // [ph, pw]
                                            __global const float *sigma_buf,  // [3, ph, pw]
                                            __global float *out_aux,           // [24, ph_pad, pw_pad]
                                            __global uchar *out_uncensored,   // [3, ph, pw]
                                            N7V5NormParams p,
                                            uint2 gid) {
    uint pw = p.dims.x, ph = p.dims.y;
    uint pw_pad = p.dims.z, ph_pad = p.dims.w;
    if (gid.x >= pw_pad || gid.y >= ph_pad) return;

    uint cx = min(gid.x, pw - 1u);
    uint cy = min(gid.y, ph - 1u);
    uint W = p.image.x, H = p.image.y, F = p.image.z;
    uint sw = W >> 1, sh = H >> 1;
    uint gcx = (p.query.x >> 1) + cx;
    uint gcy = (p.query.y >> 1) + cy;

    uint cell_plane = ph * pw;
    uint pos = cy * pw + cx;

    float3 base_rgb = (float3)(base_buf[pos], base_buf[cell_plane + pos], base_buf[2u * cell_plane + pos]);
    float amp = amp_buf[pos];
    float3 sig_rgb = (float3)(sigma_buf[pos], sigma_buf[cell_plane + pos], sigma_buf[2u * cell_plane + pos]);

    float aux[24];

    // 0:4 canonical [R, Gr, Gb, B] reference
    for (uint k = 0; k < 4; ++k) {
        uint ph_idx = n7v5_u4(p.order, k);
        uint py = ph_idx >> 1;
        uint px = ph_idx & 1u;
        uint r_idx = n7v5_raw_index(p.raw_window, 0, gcx * 2u + px, gcy * 2u + py);
        uchar rk = n7v5_kind(kinds[r_idx]);
        uint col = n7v5_u4(p.cfa, ph_idx);
        aux[k] = (rk <= 2) ? ((raw[r_idx] - n7v5_f3(base_rgb, col)) / amp) : 0.0f;
    }

    // 4:8 are zero under n7v5_kind. Compute support for 8:11.
    float3 support = (float3)(0.0f);

    uint fcx = p.query.z + cx;
    uint fcy = p.query.w + cy;
    uint map_fw = p.map_dims.x, map_fh = p.map_dims.y;
    uint map_plane = map_fh * map_fw;
    bool use_fc = (p.map_dims.z != 0u);

    float rel_sum = 0.0f;
    for (uint f = 0; f < F; ++f) {
        float ap[4];
        for (uint ph_idx = 0; ph_idx < 4; ++ph_idx) {
            uint oidx = (f * 4u + ph_idx) * cell_plane + pos;
            float a = available[oidx];
            ap[ph_idx] = a;
        }
        float3 avail_col = (float3)(
            ap[p.order.x],
            0.5f * (ap[p.order.y] + ap[p.order.z]),
            ap[p.order.w]
        );
        float conf_f = 1.0f;
        if (f >= 1 && use_fc) {
            uint mpos = fcy * map_fw + fcx;
            conf_f = confidence[(f - 1u) * map_plane + mpos];
        }
        support += avail_col * conf_f;
        rel_sum += p.map_dims.w ? 1.0f : clamp(reliability[(f * sh + gcy) * sw + gcx], 0.0f, 1.0f);
    }

    for (uint k = 4; k < 8; ++k) aux[k] = 0.0f;
    if (gid.x < pw && gid.y < ph) {
        for (uint c = 0; c < 3; ++c) {
            out_uncensored[c * cell_plane + pos] = (n7v5_f3(support, c) > 0.5f) ? 1 : 0;
        }
    }

    aux[8]  = support.x;
    aux[9]  = support.y;
    aux[10] = support.z;
    aux[11] = rel_sum / (float)(F);
    aux[12] = log2(amp) * 0.125f;
    aux[13] = sig_rgb.x / amp;
    aux[14] = sig_rgb.y / amp;
    aux[15] = sig_rgb.z / amp;
    aux[16] = (float)(p.order.x >> 1);
    aux[17] = (float)(p.order.x & 1u);

    float amp_safe = max(amp, 1e-24f);
    aux[18] = n7v5_safe_asinh(max(p.white.x - base_rgb.x, 0.0f) / amp_safe);
    aux[19] = n7v5_safe_asinh(max(p.white.y - base_rgb.y, 0.0f) / amp_safe);
    aux[20] = n7v5_safe_asinh(max(p.white.z - base_rgb.z, 0.0f) / amp_safe);

    // 21:24 1x-cell detrended G plane slopes and guarded residual energy
    uint w2 = pw * 4u, h2 = ph * 4u;
    uint g_base = h2 * w2; // channel 1 (G)
    const float coords[4] = {-1.5f, -0.5f, 0.5f, 1.5f};
    float gvals[16];
    float gmean = 0.0f;
    for (uint dy = 0; dy < 4; ++dy) {
        uint row = g_base + (cy * 4u + dy) * w2 + cx * 4u;
        for (uint dx = 0; dx < 4; ++dx) {
            float gv = physical[row + dx];
            gvals[dy * 4u + dx] = gv;
            gmean += gv;
        }
    }
    gmean *= 0.0625f;
    float gx_sum = 0.0f, gy_sum = 0.0f;
    for (uint dy = 0; dy < 4; ++dy) {
        for (uint dx = 0; dx < 4; ++dx) {
            float centered = gvals[dy * 4u + dx] - gmean;
            gx_sum += centered * coords[dx];
            gy_sum += centered * coords[dy];
        }
    }
    float gx = gx_sum / 20.0f;
    float gy = gy_sum / 20.0f;
    float res_sq_sum = 0.0f;
    for (uint dy = 0; dy < 4; ++dy) {
        for (uint dx = 0; dx < 4; ++dx) {
            float pr = (gvals[dy * 4u + dx] - gmean) - gx * coords[dx] - gy * coords[dy];
            res_sq_sum += pr * pr;
        }
    }
    float var_res = res_sq_sum * 0.0625f;
    float a_floor = 1e-4f * amp_safe;
    float denom_var = max(max(sig_rgb.y * sig_rgb.y, a_floor * a_floor), 1e-24f);
    aux[21] = gx / amp_safe;
    aux[22] = gy / amp_safe;
    aux[23] = n7v5_log1p(var_res / denom_var);

    uint out_plane = ph_pad * pw_pad;
    uint out_pos = gid.y * pw_pad + gid.x;
    for (uint k = 0; k < 24; ++k) {
        float v = aux[k];

        out_aux[out_pos * 24u + k] = clamp(v, -1024.0f, 1024.0f);
    }
}

__kernel void n7v5_norm_auxiliary_f32(__global const float *raw,
                                    __global const uchar *kinds,
                                    __global const float *reliability,
                                    __global const float *available,
                                    __global const float *confidence,
                                    __global const float *physical,
                                    __global const float *base_buf,
                                    __global const float *amp_buf,
                                    __global const float *sigma_buf,
                                    __global float *out_aux,
                                    __global uchar *out_uncensored,
                                    N7V5NormParams p) {
    uint2 gid = (uint2)(get_global_id(0), get_global_id(1));
    n7v5_norm_auxiliary_impl(raw, kinds, reliability, available, confidence,
                                           physical, base_buf, amp_buf, sigma_buf,
                                           out_aux, out_uncensored, p, gid);
}

// -----------------------------------------------------------------------------
// Stage 4b: Double-sided soft-clamped physical residual application (FP32)
// -----------------------------------------------------------------------------
typedef struct {
    uint4 dims;       // (pw, ph, res_w2, res_h2)
    uint4 crop;       // (x, y, width, height) in 2x output coordinates
    float4 sigma_read;// (srR, srG, srB, 0)
    float4 white;     // (wR, wG, wB, 0)
} N7V5ApplyResidualParams;

__kernel void n7v5_apply_residual(__global const float *physical,
                                __global const float *residual,
                                __global const float *amplitude,
                                __global const float *sigma,
                                __global const uchar *uncensored,
                                __global float *out_rgb,
                                __global uint *failure,
                                N7V5ApplyResidualParams p) {
    uint3 gid = (uint3)(get_global_id(0), get_global_id(1), get_global_id(2));
    uint x = p.crop.x + gid.x, y = p.crop.y + gid.y, c = gid.z;
    uint pw = p.dims.x, ph = p.dims.y;
    uint w2 = pw * 4u, h2 = ph * 4u;
    if (gid.x >= p.crop.z || gid.y >= p.crop.w || c >= 3) return;

    float yc = clamp(((float)(y) + 0.5f) * 0.25f - 0.5f, 0.0f, (float)(ph - 1u));
    float xc = clamp(((float)(x) + 0.5f) * 0.25f - 0.5f, 0.0f, (float)(pw - 1u));
    int y0 = min((int)(floor(yc)), max((int)(ph) - 2, 0));
    int x0 = min((int)(floor(xc)), max((int)(pw) - 2, 0));
    int y1 = min(y0 + 1, (int)(ph) - 1);
    int x1 = min(x0 + 1, (int)(pw) - 1);
    float fy = yc - (float)(y0);
    float fx = xc - (float)(x0);

    uint i00 = (uint)(y0) * pw + (uint)(x0);
    uint i10 = (uint)(y0) * pw + (uint)(x1);
    uint i01 = (uint)(y1) * pw + (uint)(x0);
    uint i11 = (uint)(y1) * pw + (uint)(x1);

    float scale = (amplitude[i00] * (1.0f - fx) + amplitude[i10] * fx) * (1.0f - fy)
                + (amplitude[i01] * (1.0f - fx) + amplitude[i11] * fx) * fy;

    uint cell_plane = ph * pw;
    uint sb = c * cell_plane;
    float sigma_2x = (sigma[sb + i00] * (1.0f - fx) + sigma[sb + i10] * fx) * (1.0f - fy)
                   + (sigma[sb + i01] * (1.0f - fx) + sigma[sb + i11] * fx) * fy;
    sigma_2x = max(sigma_2x, 1e-24f);
    float sigma_lo = max(n7v5_f4(p.sigma_read, c), 1e-24f);

    uint out_idx = (c * h2 + y) * w2 + x;
    uint res_idx = (y * p.dims.z + x) * 3u + c;
    float phys = physical[out_idx];
    float res = residual[res_idx];
    float raw_out = phys + res * scale;

    // Lower bound: -3*sigma_read knee, -4*sigma_read asymptote, anchored at min(phys, -3*sigma_read).
    float floor_val = min(phys, -3.0f * sigma_lo);
    float excess_lo = raw_out - floor_val;
    float out_val = raw_out;
    if (excess_lo < 0.0f) {
        float scaled_lo = max(excess_lo / sigma_lo, -1e6f);
        out_val = floor_val + sigma_lo * n7v5_safe_tanh(n7v5_safe_asinh(scaled_lo));
    }

    // Upper bound: white + 2*sigma_2x knee, gated by nearest-upsampled uncensored_cell.
    uchar gate = uncensored[sb + (y >> 2) * pw + (x >> 2)];
    if (gate != 0) {
        float ceil_val = max(phys, n7v5_f4(p.white, c) + 2.0f * sigma_2x);
        float excess_hi = out_val - ceil_val;
        if (excess_hi > 0.0f) {
            float scaled_hi = min(excess_hi / sigma_2x, 1e6f);
            out_val = ceil_val + sigma_2x * n7v5_safe_tanh(n7v5_safe_asinh(scaled_hi));
        }
    }

    if (!isfinite(out_val)) {
        atomic_or(failure, 1u);
    }
    out_rgb[(c * p.crop.w + gid.y) * p.crop.z + gid.x] = out_val;
}
