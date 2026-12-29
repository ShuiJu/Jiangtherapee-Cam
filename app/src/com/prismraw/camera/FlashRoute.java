package com.prismraw.camera;

import android.graphics.ImageFormat;
import android.graphics.Rect;
import android.hardware.camera2.*;
import android.util.Size;
import java.util.Objects;
import org.json.JSONObject;
import static com.prismraw.camera.FlashScanPolicy.*;

/** A route is the opened Camera2 owner, selected output sensor and its reported active ID.
 * A direct camera may legitimately never return an active physical ID. */
final class FlashRoute {
    final CameraPower.Opened opened;
    final CameraCharacteristics sensor;
    final String physical;
    final long revision;
    final int minIso,maxIso;
    final long minTime,maxTime,maxFrame;
    final float minFocus;
    final boolean fixed,minimum;
    final long[] times;

    static String capability(CameraEngine.Lens lens) {
        try { return probe(lens); }
        catch (RuntimeException missing) { return "缺少 Camera2 时序参数"; }
    }

    private static String probe(CameraEngine.Lens lens) {
        CameraCharacteristics c=lens.characteristics;
        if (c==null || !lens.manual()) return "没有 Camera2 手动控制";
        if (!c.getAvailableCaptureRequestKeys().contains(CaptureRequest.SENSOR_FRAME_DURATION))
            return "无法手动设置帧时长";
        if (!Integer.valueOf(CameraCharacteristics.SENSOR_INFO_TIMESTAMP_SOURCE_REALTIME)
                .equals(c.get(CameraCharacteristics.SENSOR_INFO_TIMESTAMP_SOURCE)) ||
                lens.ownerCharacteristics!=null && !Integer.valueOf(CameraCharacteristics.SENSOR_INFO_TIMESTAMP_SOURCE_REALTIME)
                .equals(lens.ownerCharacteristics.get(CameraCharacteristics.SENSOR_INFO_TIMESTAMP_SOURCE)))
            return "传感器时间戳不是 REALTIME，无法与 USB 时钟同步";
        if (c.get(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE)==null) return "缺少曝光时间范围";
        if (c.get(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE)==null) return "缺少 ISO 范围";
        Long max=c.get(CameraCharacteristics.SENSOR_INFO_MAX_FRAME_DURATION);
        if (max==null || max<=0) return "缺少最大帧时长";
        try {
            MeteredCapture.Limits limits=Camera2Metering.limits(c,max);
            if (limits.minTime<=0 || limits.minIso<=0) return "无效的曝光或 ISO 范围";
        } catch (RuntimeException ex) { return "缺少手动曝光时间或 ISO 控制"; }
        try { Camera2Metering.sensorCfa(c); }
        catch (java.io.IOException ex) { return "缺少支持的拜耳 CFA 排列"; }
        return null;
    }

    static boolean maps(CameraEngine.Lens lens,int width,int height) {
        CameraCharacteristics c=lens.characteristics;
        Size size=c.get(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE);
        Rect active=c.get(CameraCharacteristics.SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE);
        return size!=null && active!=null && !active.isEmpty() &&
                ((size.getWidth()==width && size.getHeight()==height) ||
                 (active.width()==width && active.height()==height));
    }

    static String problem(CameraEngine e) {
        CameraPower.Opened o=e.power.opened;
        if (!e.power.current(o)) return "请等待相机会话就绪";
        if (o.session==null) return "当前为 NDK，需要 Camera2 输出";
        if (o.jpeg || o.stream==null || o.stream.raw==null || o.stream.format!=ImageFormat.RAW_SENSOR ||
                e.reader==null) return "当前通道没有 RAW_SENSOR 单帧输出";
        if (o.stream.preview==null || e.previewSurface==null || !e.previewSurface.isValid())
            return "缺少有效的预览输出";
        if (o.output==null || PowerInventory.path(o.stream,o.output)!=RawOutputCatalog.Path.REGULAR ||
                e.discardedYuv!=null) return "需要普通传感器模式的 Camera2 预览和 RAW_SENSOR 双输出";
        String why=capability(o.lens);
        if (why!=null) return why;
        if (!maps(o.lens,o.stream.raw.getWidth(),o.stream.raw.getHeight())) return "RAW 尺寸与传感器或有效区域不匹配";
        return o.flashRefusal;
    }

    FlashRoute(CameraEngine e) {
        opened=e.power.opened;
        revision=opened.physicalRevision;
        physical=e.power.physical;
        sensor=opened.lens.characteristics;
        maxFrame=sensor.get(CameraCharacteristics.SENSOR_INFO_MAX_FRAME_DURATION);
        MeteredCapture.Limits limits=Camera2Metering.limits(sensor,maxFrame);
        minIso=limits.minIso; maxIso=limits.maxIso;
        minTime=limits.minTime; maxTime=limits.maxTime;
        Float focus=sensor.get(CameraCharacteristics.LENS_INFO_MINIMUM_FOCUS_DISTANCE);
        minFocus=focus!=null && Float.isFinite(focus) && focus>0f ? focus : 0f;
        fixed=focus!=null && focus==0f;
        minimum=e.power.options!=null && e.power.options.forceBaseIso;
        times=exposures(minTime,maxTime,false);
    }
    float clampFocus(float d) { return PhoneAssist.clampFocus(d,minFocus); }
    int iso(int desired) { return sensitivity(desired,minIso,maxIso,minimum); }
    long frameNs(long time) { return frame(time,maxFrame); }
    boolean accepts(long time,int value) {
        return time>=minTime && time<=maxTime && iso(value)==value;
    }
    boolean matches(TotalCaptureResult total,CaptureResult result) {
        if (result==null || revision!=opened.physicalRevision ||
                !Objects.equals(physical,result.get(CaptureResult.LOGICAL_MULTI_CAMERA_ACTIVE_PHYSICAL_ID)))
            return false;
        CameraEngine.Lens l=opened.lens;
        return FlashSelection.identity(l.openId,l.id,physical,
                result!=total && total.getPhysicalCameraResults().get(l.id)!=null);
    }
    boolean same(FlashShot shot) {
        return shot.owner==opened && revision==shot.revision && Objects.equals(physical,shot.physical);
    }
    String key() {
        return FlashSetup.key(opened.lens.openId,opened.lens.id,physical,
                opened.stream.raw.toString(),opened.stream.preview.toString());
    }
    static String label(CameraEngine.Lens lens) {
        return lens==null?"未选择镜头":"相机 "+lens.routeId()+" · "+lens.label();
    }
    JSONObject describe() {
        return FlashRunStore.obj("label",label(opened.lens),"logical",opened.lens.openId,"sensor",opened.lens.id,"physical",physical,
                "raw",opened.stream.raw.toString(),"preview",opened.stream.preview.toString(),
                "format","RAW_SENSOR","template","PREVIEW","generation",opened.generation,"open",opened.request,
                "minIso",minIso,"maxIso",maxIso,"minExposureNs",minTime,"maxExposureNs",maxTime,
                "maxFrameNs",maxFrame,"timestampSource","REALTIME","skewAdvertised",
                sensor.getAvailableCaptureResultKeys().contains(CaptureResult.SENSOR_ROLLING_SHUTTER_SKEW));
    }
    boolean same(JSONObject old) {
        return old!=null && old.has("physical") && "RAW_SENSOR".equals(old.optString("format")) &&
                "PREVIEW".equals(old.optString("template")) && opened.lens.openId.equals(old.optString("logical")) &&
                opened.lens.id.equals(old.optString("sensor")) &&
                Objects.equals(physical,old.isNull("physical")?null:old.optString("physical")) &&
                opened.stream.raw.toString().equals(old.optString("raw")) &&
                opened.stream.preview.toString().equals(old.optString("preview"));
    }
}
