package com.prismraw.camera;

import android.hardware.camera2.CaptureResult;
import java.util.concurrent.CompletableFuture;
import java.io.IOException;
import org.json.*;
import static com.prismraw.camera.FlashRunStore.*;

final class FlashShot {
    final long requestedE, latency;
    final int iso;
    final boolean sync;
    final String role,baseline;
    final FlashGate permit;
    final CompletableFuture<FlashUsb.Transfer> tx=new CompletableFuture<>();
    final CompletableFuture<FlashCapture.Frame> frame=new CompletableFuture<>();
    CameraPower.Opened owner;
    Object link;
    long secondArrival,firstDuration,secondDuration;
    String id,runId,issue,outcome,name,physical;
    int seq;
    boolean scheduled;
    long lead,leadArrival,leadFrame,second,start,arrival,frameNumber,imageTime;
    long exposure,skew,duration,predicted,calibratedLead,sequence,revision;
    float focus;
    double noise;
    FlashTiming plan;
    FlashRawProfile raw;
    FlashRawProfile.Difference profile;
    FlashUsb.Transfer transfer=new FlashUsb.Transfer("NO_FLASH","");
    CaptureResult result;

    FlashShot(String role,long request,int iso,int tick,FlashShot cal,FlashArm arm,long expiry,long gap) {
        this.role=role;
        requestedE=request;
        this.iso=iso;
        latency=tick*FlashScanPolicy.Q;
        sync="SYNC".equals(role);
        baseline=cal==null?null:cal.id;
        if (sync && cal==null && arm==null) throw new IllegalArgumentException("缺少引闪时序");
        if (arm!=null) calibratedLead=arm.lead;
        if (cal!=null) { calibratedLead=cal.calibratedLead; noise=cal.noise; }
        permit=new FlashGate(expiry,gap);
        if (!sync) tx.complete(transfer);
    }

    void verify(FlashShot base) throws IOException {
        if (start<=0 || imageTime!=start || result.get(CaptureResult.SENSOR_TIMESTAMP)!=start ||
                frameNumber!=leadFrame+2 || frameNumber!=result.getFrameNumber() || second<=lead || start<=second)
            throw new IOException("RAW 时间戳或帧序号不一致");
        Long measured=result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
        Integer sensitivity=result.get(CaptureResult.SENSOR_SENSITIVITY);
        Long readout=result.get(CaptureResult.SENSOR_ROLLING_SHUTTER_SKEW);
        if (measured==null || measured<=0) throw new IOException("拍摄结果缺少有效曝光时间");
        if (sensitivity==null) throw new IOException("拍摄结果缺少传感器 ISO");
        exposure=measured;
        skew=readout==null?-1:readout;
        duration=result.get(CaptureResult.SENSOR_FRAME_DURATION);
        if (sensitivity!=iso) throw new IOException("实际 ISO "+sensitivity+" 与请求 "+iso+" 不符");
        if (duration<exposure || Math.abs(exposure-requestedE)>FlashScanPolicy.Q)
            throw new IOException("实测曝光时间或帧时长异常："+exposure+" / "+duration+" ns");
        if (!Integer.valueOf(0).equals(result.get(CaptureResult.CONTROL_AE_MODE)))
            throw new IOException("无法确认自动曝光已关闭");
        if (skew<0 && !"CAL".equals(role)) throw new IOException("缺少有效滚动快门偏斜");
        if (base!=null && (exposure!=base.exposure || skew!=base.skew || duration!=base.duration ||
                requestedE!=base.requestedE || iso!=base.iso)) throw new IOException("参数与校准帧不一致");
        if (sync) {
            issue=FlashScanPolicy.timing(plan,start,exposure,skew,latency,transfer.submit,transfer.complete);
            if (Math.abs(predicted-start)>FlashScanPolicy.Q) issue="PREDICTION_DRIFT";
        }
    }

    JSONObject summary() {
        return obj("runId",runId,"shotId",id,"seq",seq,"role",role,"baseline",baseline,
                "requestedExposureNs",requestedE,"iso",iso,"actualENs",exposure,"skewNs",skew<0?null:skew,
                "durationNs",duration,"focus",focus,"physical",physical,"actualIso",result==null?null:result.get(CaptureResult.SENSOR_SENSITIVITY),"leadFrame",leadFrame,
                "leadNs",lead,"leadArrivalNs",leadArrival,"secondNs",second,"secondArrivalNs",secondArrival,"leadDurationNs",firstDuration,"secondDurationNs",secondDuration,"frameNumber",frameNumber,
                "targetNs",start,"arrivalNs",arrival,"imageNs",imageTime,
                "sensorNs",result==null?null:result.get(CaptureResult.SENSOR_TIMESTAMP),
                "calibratedLeadNs",calibratedLead,"predictedNs",predicted,"latencyNs",latency,
                "sendNs",plan==null?null:plan.send,"latestNs",plan==null?null:plan.latest,
                "submitNs",transfer.submit,"completionNs",transfer.complete,"bytes",transfer.bytes,
                "status",transfer.status,"detail",transfer.detail,"issue",issue,"outcome",outcome,
                "optical",profile==null?null:profile.optical,"clipped",raw==null?null:raw.clipped());
    }

    JSONObject evidence() throws JSONException {
        JSONObject j=summary();
        if (raw!=null) {
            j.put("width",raw.layout.width).put("height",raw.layout.height).put("stride",raw.stride)
             .put("left",raw.layout.left).put("top",raw.layout.top)
             .put("activeWidth",raw.width).put("activeHeight",raw.height)
             .put("cfa",raw.cfa).put("white",raw.white).put("black",new JSONArray(raw.black))
             .put("clips",new JSONArray(raw.clips)).put("near",new JSONArray(raw.near))
             .put("clippedRows",raw.clippedRows).put("unusableRows",raw.unusableRows)
             .put("newClipped",raw.newClipped).put("rowMeans",new JSONArray(raw.rows)).put("noise",noise);
        }
        if (result!=null) {
            android.hardware.camera2.params.RggbChannelVector wb=result.get(CaptureResult.COLOR_CORRECTION_GAINS);
            if (wb!=null) j.put("wbRggb",new JSONArray(new float[]{wb.getRed(),wb.getGreenEven(),
                    wb.getGreenOdd(),wb.getBlue()}));
        }
        if (profile!=null) j.put("bands",new JSONArray(profile.bands)).put("minRow",profile.minRow)
                .put("maxStep",profile.maxStep).put("stepRow",profile.stepRow)
                .put("maxSamePhase",profile.maxSamePhase).put("drift",profile.drift);
        if (name!=null) j.put("dng",name);
        return j;
    }
}
