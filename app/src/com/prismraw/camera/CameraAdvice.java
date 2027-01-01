package com.prismraw.camera;

import java.util.Locale;
import static com.prismraw.camera.CaptureBudget.*;

/** Labels and admission policy shared by the camera sheet and shutter. */
final class CameraAdvice {
    static Mode mode(int mode) {
        return CaptureUiPolicy.nano(mode) ? Mode.NANO : mode==11 ? Mode.NIGHT : Mode.SINGLE_RAW;
    }

    static String af(PointAfController.State state, boolean continuous, boolean manual) {
        if (manual) return "手动对焦";
        switch (state) {
            case SEARCHING: return continuous ? "正在追焦" : "正在对焦";
            case FOCUSED: return continuous ? "追焦稳定" : "对焦已锁定";
            case UNFOCUSED: return "未合焦";
            default: return "不支持区域对焦";
        }
    }

    static boolean active(ExposureMetering.Options o) {
        return o.forceBaseIso || o.mode!=ExposureMetering.STANDARD;
    }

    static String probeProblem(ExposureMetering.Options o,int depth,boolean sensorRaw) {
        if (!active(o)) return null;
        if (depth<1) return "当前通道没有可用的 RAW 缓冲区";
        if (o.mode==ExposureMetering.STANDARD) return null;
        if (depth<2) return "此输出没有足够的 RAW 测光缓冲区";
        return sensorRaw ? null : "此通道的打包 RAW 白电平尚未验证";
    }

    static String blocked(ExposureMetering.Options o, int mode, boolean manual, boolean jpeg,
                          boolean camera2, RawOutputCatalog.Path path, boolean controls, boolean analog) {
        if (!active(o)) return null;
        // Night (11) shares Nano's metered RAW burst. Only the vendor paths own exposure.
        if (mode==7) return "夜景使用独立曝光流程";
        if (mode==9) return "厂商多帧模式使用独立曝光流程";
        if (jpeg) return "仅拍摄 JPEG 时没有可验证的 RAW";
        if (!camera2) return "当前原生相机通道未验证曝光控制，请选择 Camera2";
        if (manual && o.mode!=ExposureMetering.STANDARD) return "高光保护需要自动曝光";
        switch (path) {
            case DUAL_GAIN: return "双增益输出无法验证单一曝光";
            case REMOSAIC: return "硬件重排不支持测光探测";
            case MAXIMUM_RESOLUTION: return "最大读出模式不支持测光探测";
            case RAW_VIEWFINDER: return "RAW 取景正在占用图像缓冲区";
            case PROFILE: return "自定义传感器配置未验证曝光控制";
            default: break;
        }
        if (!controls) return "此通道缺少手动曝光能力或传感器参数";
        if (o.forceBaseIso && !analog) return "缺少有效的模拟增益上限，无法锁定指定 ISO";
        return null;
    }

    static String exposure(long time, int iso) {
        return String.format(Locale.CHINA,"%.3f 毫秒 · ISO %d",time/1e6,iso);
    }

    static String highlight(long clipped, long total, int rank, int white) {
        String margin=rank<=0 || white<=0 ? "" : String.format(Locale.CHINA,
                " · 码值余量 %.2f EV",Math.log((double)white/rank)/Math.log(2));
        return "达到白电平 "+clipped+" / "+total+margin;
    }

    static String reason(Reason r) {
        switch (r) {
            case OK: return "通过预估";
            case NO_ROUTE: return "没有可用的镜头通道";
            case NO_STREAM: return "没有匹配的 RAW 输出";
            case UNSUPPORTED_BACKEND: return "连拍需要 Camera2 通道";
            case MANUAL_REQUIRED: return "无法锁定连拍曝光";
            case UNSUPPORTED_COMBINATION: return "此输出与取景组合不支持当前模式";
            case STREAM_LIMIT: return "超出相机同时输出的图像流数量";
            case TARGET_MISMATCH: return "输出与选定尺寸或格式不符";
            case LARGE_BURST_UNVERIFIED: return "此高像素组合尚未验证连续 RAW 读出";
            case NIGHT_ROUTE: return "夜景需要后置镜头且每边不超过 8192 像素";
            case INVALID_RESOURCES: return "无法确认设备资源";
            case FRAME_COUNT: return "帧数不符合当前模式";
            case FORMAT: return "此模式不支持该 RAW 格式";
            case FULL_DECODER_UNVERIFIED: return "此尺寸尚未验证全尺寸解码";
            case TEMP_STORAGE: return "临时存储空间不足";
            case LEGACY_HEAP: case PEAK_MEMORY: return "可用内存不足";
            case OPENCL_ALLOCATION: return "图形缓冲区超过单次分配限制";
            case WINDOWED_INPUT_REQUIRED: return "需要已验证的分区处理支持";
            case BITMAP_LIMIT: case TIFF_LIMIT: return "成片超出图像格式限制";
            case DIS_LIMIT: case NIGHT_LIMIT: return "超出配准或夜景处理尺寸";
            default: return "图像尺寸或缓冲区无效";
        }
    }

    static String mib(long bytes) {
        return String.format(Locale.CHINA,"%.1f MiB",bytes/(double)MIB);
    }

    static String verdict(Decision d) {
        return reason(d.reason)+(d.required>0 ? " · 需要 "+mib(d.required)+"，可用 "+mib(d.available) : "");
    }

    static String estimate(Decision d) {
        Estimate e=d.estimate;
        if (e==null) return verdict(d);
        return "预计输出 "+e.output.width+" × "+e.output.height+"\n临时存储 "+mib(e.diskBytes)
                +" · 峰值内存 "+mib(e.peakBytes)
                +(e.boundedPreview ? "\n大图先保存 DNG · 预览预算 "+mib(e.outputBytes) : "")
                +(e.input==Input.NONE ? "" : e.input==Input.WINDOWED ? "\n分区处理" : "\n全幅处理")
                +"\n"+verdict(d);
    }

    static String failure(MeteredCapture.Failure f) {
        switch (f) {
            case ISO_UNAVAILABLE: return "指定 ISO 不可用";
            case ISO_MISMATCH: return "传感器未按指定 ISO 曝光";
            case INVALID_EXPOSURE: return "相机返回的曝光参数无效";
            case INVALID_RAW: return "无法验证 RAW 排列或白电平";
            case SCANNER_UNAVAILABLE: return "RAW 测光线程忙";
            case TIMEOUT: return "RAW 测光超时";
            case NO_SAFE_EXPOSURE: return "未找到满足高光限制的曝光";
            case CANCELLED: return "测光已取消";
            default: return "RAW 探测拍摄失败";
        }
    }
}
