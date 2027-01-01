package com.prismraw.camera;

import android.hardware.camera2.*;
import android.os.SystemClock;
import android.util.Log;
import android.util.Range;
import java.io.*;
import java.nio.ByteBuffer;
import java.util.*;

/** Append only outside the neural stack. Bound all state to this shot and its job directory. */
final class NanoHdr {
    private static final String TAG="JCamHDR";
    private final NanoBracket scene;
    private final long at=SystemClock.elapsedRealtime();

    private final BurstArm owner;
    private NanoHdr(BurstArm owner,int[] pixels) {
        this.owner=owner;
        scene=new NanoBracket(pixels);
    }

    static double meter(CameraEngine e,int[] pixels) {
        BurstArm shot=e.power.burstArm;
        e.power.hdr=shot!=null && shot.brackets() ? new NanoHdr(shot,pixels) : null;
        return AutoExposure.n7HighlightScale(pixels);
    }

    static int append(CameraEngine e,CaptureRequest.Builder b,List<CaptureRequest> requests) {
        int base=requests.size();
        NanoHdr hint=e.power.hdr;
        e.power.hdr=null;
        if (hint==null || hint.owner!=e.power.burstArm || SystemClock.elapsedRealtime()-hint.at>1500 ||
                base!=NanoBracket.BASE ||
                e.night602 || e.manual || e.power.external || e.power.shot!=null || !e.lens.manual() ||
                !Objects.equals(b.get(CaptureRequest.CONTROL_AE_MODE),CaptureRequest.CONTROL_AE_MODE_OFF)) return base;
        Range<Long> times=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE);
        Range<Integer> gains=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        Long maxFrame=e.lens.sensor(CameraCharacteristics.SENSOR_INFO_MAX_FRAME_DURATION);
        Long ns=b.get(CaptureRequest.SENSOR_EXPOSURE_TIME), frame=b.get(CaptureRequest.SENSOR_FRAME_DURATION);
        Integer iso=b.get(CaptureRequest.SENSOR_SENSITIVITY);
        if (times==null || gains==null || ns==null || iso==null || maxFrame==null || !gains.contains(iso)) return base;
        long maximum=Math.min(Math.min(maxFrame,times.getUpper()),RawTransaction.autoLimit(e,base));
        List<NanoBracket.Step> steps=hint.scene.plan(ns,iso,times.getLower(),maximum,gains.getLower());
        Log.i(TAG,"meter short="+hint.scene.shortStops+" long="+hint.scene.longStops+" base="+ns+"x"+iso+
                " bounds="+times.getLower()+".."+maximum+" true="+LiveExposure.trueExposure(e));
        try {
            int k=0;
            for (NanoBracket.Step step:steps) {
                // Force a frame-duration transition too. Some HALs echo a changed
                // shutter without programming it when frame duration stays constant.
                long duration=Math.min(maxFrame,Math.max(step.ns,(frame==null?ns:frame)+(++k)*1000000L));
                b.set(CaptureRequest.SENSOR_FRAME_DURATION,duration);
                b.set(CaptureRequest.SENSOR_EXPOSURE_TIME,step.ns);
                b.set(CaptureRequest.SENSOR_SENSITIVITY,step.iso);
                b.setTag(requests.size());
                requests.add(b.build());
                Log.i(TAG,"request "+(requests.size()-1)+" "+step.ns+"x"+step.iso+" frame="+duration);
            }
        } finally {
            b.set(CaptureRequest.SENSOR_EXPOSURE_TIME,ns);
            b.set(CaptureRequest.SENSOR_SENSITIVITY,iso);
            b.set(CaptureRequest.SENSOR_FRAME_DURATION,frame);
            b.setTag(base-1);
        }
        hint.owner.target=requests.size();
        return requests.size();
    }

    static JsrSfBurst base(JsrSfBurst all) {
        if (all.hdrBase==0) return all;
        int[] indices=new int[all.hdrBase];
        for (int i=0;i<indices.length;i++) indices[i]=i;
        return all.select(indices);
    }

    static long duration(List<CaptureRequest> requests,long estimate) {
        long sum=0;
        for (CaptureRequest request:requests) {
            Long t=request.get(CaptureRequest.SENSOR_FRAME_DURATION);
            if (t!=null) sum+=t;
        }
        return Math.max(sum,estimate);
    }

    private static double exposure(CaptureResult r) throws IOException {
        Long ns=r.get(CaptureResult.SENSOR_EXPOSURE_TIME);
        Integer iso=r.get(CaptureResult.SENSOR_SENSITIVITY);
        if (ns==null || ns<=0 || iso==null || iso<=0) throw new IOException("Missing RAW exposure");
        return ns*(double)iso;
    }

    static void stage(JsrSfBurst all,JsrSfBurst selected,File job) {
        if (all.hdrBase==0) return;
        CaptureResult ref=selected.results[0];
        Integer boost=ref.get(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST);
        StringBuilder meta=new StringBuilder();
        try {
            double product=exposure(ref);
            for (int i=0;i<all.hdrBase;i++)
                if (!Objects.equals(boost,all.results[i].get(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST)))
                    throw new IOException("Mixed base boost");
            int count=0;
            for (int i=all.hdrBase-1;i<all.frames.length;i++) {
                boolean first=count==0;
                CaptureResult r=first?ref:all.results[i];
                JsrSfBurst.Frame f=first?selected.frames[0]:all.frames[i];
                double ratio=product/exposure(r);
                boolean matched=Objects.equals(boost,r.get(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST));
                int white=VivoHdrBurst.white(all.characteristics,r,f.format);
                float[] black=VivoHdrBurst.black(all.characteristics,r);
                Log.i(TAG,"actual "+(first?"ref":i)+" "+r.get(CaptureResult.SENSOR_EXPOSURE_TIME)+"x"+
                        r.get(CaptureResult.SENSOR_SENSITIVITY)+" boost="+r.get(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST)+
                        " scale="+ratio+" white="+white+" black="+Arrays.toString(black));
                if (!matched || (!first && (ratio<1/32.5 || ratio>32.5 || Math.abs(Math.log(ratio))<.25))) continue;
                ByteBuffer plane=N7Job.unpackFrame(f).slice();
                if (plane.remaining()!=2L*f.width*f.height) throw new IOException("RAW size mismatch");
                try (FileOutputStream stream=new FileOutputStream(new File(job,"hdr"+count+".u16"))) {
                    while (plane.hasRemaining()) stream.getChannel().write(plane);
                }
                meta.append(f.width).append(' ').append(f.height).append(' ').append(ratio).append(' ').append(white);
                for (float b:black) meta.append(' ').append(b);
                meta.append('\n');
                count++;
            }
            if (count>1) try (FileOutputStream stream=new FileOutputStream(new File(job,"hdr.txt"))) {
                stream.write(meta.toString().getBytes(java.nio.charset.StandardCharsets.US_ASCII));
            }
        } catch (IOException | RuntimeException problem) {
            Log.w(TAG,"Discard optional brackets",problem);
        }
    }
}
