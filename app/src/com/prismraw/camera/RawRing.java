package com.prismraw.camera;

import android.graphics.ImageFormat;
import android.hardware.camera2.*;
import android.media.Image;
import android.media.ImageReader;
import android.os.SystemClock;
import android.util.Log;
import android.view.Surface;
import java.util.ArrayDeque;
import java.util.Arrays;
import java.util.Objects;

/** Worker-confined preview + RAW samples. Only metadata is pipelined. */
final class RawRing {
    private static final String TAG="Phase10";
    private static final long TIMEOUT_MS=600;
    private static boolean debug() { return Log.isLoggable(TAG,Log.DEBUG); }
    private static long now() { return SystemClock.elapsedRealtimeNanos(); }

    private final CameraEngine e;
    private final CameraPower p;
    private final CameraPower.Opened opened;
    private final ImageReader reader;
    private final RawRingSlot<Image,CaptureResult> slot=new RawRingSlot<>();
    private final Surface preview;
    // Camera2 delivers RAW in submission order. Cancelled requests retain their fences until drained.
    private final ArrayDeque<Flight> flights=new ArrayDeque<>();
    // XQ-CQ72 queues ten frame periods before the first result. This limit
    // bounds request records only. ImageReader always retains two or fewer.
    private static final int MAX_IN_FLIGHT=12;
    private int deferred;
    private boolean blocked, adapted, fixed, logical, realtime, uncertain;
    private long next,press,lastPreview,rateStart,discard;
    private int delivered;
    private Integer previewIso;
    private Long previewTime;
    private String reason;
    private final Runnable expire=()->slot.expire(now());

    RawRing(CameraEngine engine) {
        e=engine;
        p=e.power;
        opened=p.opened;
        reader=e.reader;
        preview=e.previewSurface;
    }

    static void retire(CameraEngine e) {
        RawRing r=e.power.ring;
        if (r==null) return;
        e.power.ring=null;
        r.stop();
        for (Flight f:r.flights) e.worker.removeCallbacks(f);
        r.flights.clear();
    }

    static void trim(CameraEngine e) {
        RawRing r=e.power.ring;
        if (r!=null) r.disable("trim");
    }

    // The next valid, settled preview result restarts sampling. Do not submit from UI events.
    static void refresh(CameraEngine e) {
        RawRing r=e.power.ring;
        if (r!=null) {
            r.stop();
            r.lastPreview=0;
        }
    }

    private void stop() {
        slot.clear();
        previewIso=null;
        previewTime=null;
        e.worker.removeCallbacks(expire);
        for (Flight f:flights) f.cancelled=true;
        next=0;
        rateStart=0;
        delivered=0;
    }

    private void disable(String why) {
        blocked=true;
        stop();
        bypass(why);
    }

    private void bypass(String why) {
        if (debug() && !why.equals(reason)) Log.d(TAG,"ring=bypass reason="+why);
        reason=why;
    }

    private boolean allowed(boolean shutter) {
        return !blocked && PreviewPolicy.zsl(e) && p.current(opened) && e.currentOpen==opened.request &&
                e.busy==shutter && !e.burstOutput && !e.instantStyle && !e.jpegMode && !e.n7CapturePending &&
                !e.burstWriting && !p.external && !p.flashPinned && p.flash==null && p.calibration==null &&
                p.shot==null && e.pendingImage==null && e.pendingResult==null && !p.leases.inUse(reader) &&
                p.options!=null && !CameraAdvice.active(p.options) && continuousPoint(shutter) &&
                e.focusHold==null && e.shotAfterFocus==null && e.repeating!=null &&
                e.reader==reader && e.previewSurface==preview && preview!=null && preview.isValid() &&
                e.output==opened.output && e.activeStream==opened.stream && e.discardedYuv==null &&
                // Software A submits an explicit pair too. Keep all the same
                // request, readback and freshness checks as a manual pair.
                (e.manual ? (e.exposureLocks==ExposurePriority.MANUAL || e.exposureLocks==ExposurePriority.AUTO) && e.exposure>0 &&
                        e.exposure<=RawRingSlot.MAX_EXPOSURE_NS : e.exposureLocks==ExposurePriority.AUTO);
    }

    private boolean continuousPoint(boolean shutter) {
        PointAfController.Selection tap=p.focus.selection();
        if (tap==null) return !shutter || p.snapshot==null;
        return tap.continuous() && tap.owner==opened.session && tap.generation==opened.generation &&
                (!shutter || p.snapshot!=null && p.snapshot.selection==tap && p.snapshot.fixedDiopters==null);
    }

    private boolean adapt() throws Exception {
        if (opened.session==null || opened.jpeg || reader==null || opened.stream==null ||
                opened.output==null || opened.stream.format!=ImageFormat.RAW_SENSOR ||
                reader.getImageFormat()!=ImageFormat.RAW_SENSOR || opened.stream.highResolution() ||
                PowerInventory.path(opened.stream,opened.output)!=RawOutputCatalog.Path.REGULAR ||
                !e.lens.id.equals(e.lens.openId) || !e.lens.manual() || opened.stream.raw==null ||
                reader.getWidth()!=opened.stream.raw.getWidth() || reader.getHeight()!=opened.stream.raw.getHeight() ||
                !RawRingSlot.fits(reader.getWidth(),reader.getHeight(),reader.getMaxImages(),
                        Runtime.getRuntime().maxMemory())) return false;
        CameraCharacteristics c=e.lens.characteristics;
        if (c==null) return false;
        realtime=Integer.valueOf(CameraCharacteristics.SENSOR_INFO_TIMESTAMP_SOURCE_REALTIME)
                .equals(c.get(CameraCharacteristics.SENSOR_INFO_TIMESTAMP_SOURCE));
        Camera2Metering.sensorCfa(c);
        fixed=Float.valueOf(0).equals(c.get(CameraCharacteristics.LENS_INFO_MINIMUM_FOCUS_DISTANCE));
        int[] caps=c.get(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES);
        if (caps==null) return false;
        for (int cap:caps) if (cap==CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES_LOGICAL_MULTI_CAMERA)
            logical=true;
        return true;
    }

    private boolean settled(CaptureRequest q,CaptureResult r) {
        if (q==null || q.getTag()!=p.focus.selection() || r==null || !PreviewPolicy.active(e,q) ||
                !Objects.equals(p.physical,r.get(CaptureResult.LOGICAL_MULTI_CAMERA_ACTIVE_PHYSICAL_ID)) ||
                logical && (p.physical==null || p.physical.isEmpty())) return false;
        Long time=r.get(CaptureResult.SENSOR_EXPOSURE_TIME);
        if (time==null || time<=0 || time>RawRingSlot.MAX_EXPOSURE_NS) return false;
        Integer af=r.get(CaptureResult.CONTROL_AF_STATE),mode=r.get(CaptureResult.CONTROL_AF_MODE);
        if (fixed) {
            if (mode!=null && mode!=CaptureResult.CONTROL_AF_MODE_OFF) return false;
        } else if (!Camera2PointAf.continuous(q,r) ||
                !Integer.valueOf(CaptureResult.CONTROL_AF_STATE_PASSIVE_FOCUSED).equals(af) ||
                !Integer.valueOf(CaptureResult.LENS_STATE_STATIONARY).equals(r.get(CaptureResult.LENS_STATE)))
            return false;
        Integer ae=r.get(CaptureResult.CONTROL_AE_STATE),awb=r.get(CaptureResult.CONTROL_AWB_STATE);
        Integer boost=r.get(CaptureResult.CONTROL_POST_RAW_SENSITIVITY_BOOST);
        Integer flash=r.get(CaptureResult.FLASH_STATE),light=r.get(CaptureResult.FLASH_MODE);
        return Integer.valueOf(e.manual ? CaptureResult.CONTROL_AE_MODE_OFF : CaptureResult.CONTROL_AE_MODE_ON)
                .equals(r.get(CaptureResult.CONTROL_AE_MODE)) &&
                (e.manual || Integer.valueOf(e.ev).equals(r.get(CaptureResult.CONTROL_AE_EXPOSURE_COMPENSATION)) &&
                        ae!=null && (ae==CaptureResult.CONTROL_AE_STATE_CONVERGED ||
                        ae==CaptureResult.CONTROL_AE_STATE_LOCKED)) &&
                awb!=null && (awb==CaptureResult.CONTROL_AWB_STATE_CONVERGED ||
                        awb==CaptureResult.CONTROL_AWB_STATE_LOCKED) &&
                (boost==null || boost==100) && (light==null || light==CaptureResult.FLASH_MODE_OFF) &&
                (flash==null || flash!=CaptureResult.FLASH_STATE_FIRED && flash!=CaptureResult.FLASH_STATE_PARTIAL) &&
                Integer.valueOf(CaptureRequest.FLASH_MODE_OFF).equals(q.get(CaptureRequest.FLASH_MODE));
    }

    static void observe(CameraEngine e,CaptureRequest q,CaptureResult result) {
        RawRing r=e.power.ring;
        if (r==null) return;
        try {
            if (r.blocked) {
                // A broken HAL omitted both start and result. Fence old buffers at the next
                // idle preview timestamp, even when the sensor clock is not REALTIME.
                if (r.uncertain && !e.busy && r.p.current(r.opened)) {
                    Long ns=result.get(CaptureResult.SENSOR_TIMESTAMP);
                    if (ns!=null && ns>r.lastPreview && (!r.realtime || ns<=now())) {
                        r.discard=Math.max(r.discard,ns);
                        r.uncertain=false;
                    }
                }
                return;
            }
            if (!r.allowed(false)) {
                if (r.lastPreview!=0) refresh(e);
                if (debug() && PreviewPolicy.zsl(e) && !e.busy) r.bypass("controls");
                return;
            }
            if (!r.adapted && !(r.adapted=r.adapt())) { r.disable("route"); return; }
            long time=now();
            Long ns=result.get(CaptureResult.SENSOR_TIMESTAMP);
            if (ns==null || ns<=r.lastPreview || q==null || q.getTag()!=r.p.focus.selection() ||
                    r.realtime && !RawRingSlot.fresh(ns,time,time)) {
                r.stop();
                r.bypass("stale");
                return;
            }
            r.lastPreview=ns;
            if (!r.realtime || !r.settled(q,result)) {
                r.stop();
                r.bypass(r.realtime ? "preview" : "clock");
                return;
            }
            if (e.manual && (!Integer.valueOf(e.iso).equals(q.get(CaptureRequest.SENSOR_SENSITIVITY)) ||
                    !Long.valueOf(e.exposure).equals(q.get(CaptureRequest.SENSOR_EXPOSURE_TIME)))) {
                r.stop();
                r.bypass("transition");
                return;
            }
            r.previewIso=result.get(CaptureResult.SENSOR_SENSITIVITY);
            r.previewTime=result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
            // Pace from sensor time, allowing for rounded 30/60 Hz frame periods.
            if (ns+500_000L>=r.next && r.flights.size()<MAX_IN_FLIGHT) r.submit(time,ns);
        } catch (Exception | OutOfMemoryError failure) { r.disable("unsupported"); }
    }

    static void cadence(CameraEngine e,boolean armed) {
        RawRing r=e.power.ring;
        if (r==null) return;
        r.next=armed ? 0 : r.lastPreview+RawRingSlot.INTERVAL_NS;
        if (debug()) Log.d(TAG,"cadence="+(armed && PreviewPolicy.zsl(e) ? 33 : 100)+" armed="+armed);
    }

    private void submit(long time,long sensor) throws CameraAccessException {
        // Build from the active repeating builder itself. This copies FPS, frame duration,
        // AF region/tag and all manual controls without changing the submitted preview.
        CaptureRequest.Builder b=e.repeating;
        Surface raw=reader.getSurface();
        b.addTarget(raw);
        CaptureRequest q;
        try { q=b.build(); } finally { b.removeTarget(raw); }
        if (!PreviewPolicy.active(e,q)) return;
        Flight f=new Flight(q);
        if (!e.worker.postDelayed(f,TIMEOUT_MS)) { disable("worker"); return; }
        flights.addLast(f);
        if (debug()) Log.d(TAG,"ring=submit sensor="+sensor+" armed="+(p.shutterArm!=null)+
                " inFlight="+flights.size()+" range="+q.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE));
        try { opened.session.capture(q,f,e.worker); }
        catch (CameraAccessException | RuntimeException | OutOfMemoryError rejected) {
            finish(f);
            throw rejected;
        }
        long interval=p.shutterArm!=null ? RawRingSlot.ARMED_INTERVAL_NS : RawRingSlot.INTERVAL_NS;
        next=sensor+interval;
        if (rateStart==0) {
            rateStart=time;
            if (debug()) Log.d(TAG,"ring=start ns="+time+" depth=2 maxImages="+reader.getMaxImages()+
                    " range="+q.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE)+" width="+reader.getWidth()+
                    " height="+reader.getHeight());
        }
        reason=null;
    }

    private void finish(Flight f) {
        e.worker.removeCallbacks(f);
        flights.remove(f);
        wake();
    }

    // Re-enter the generation-checked listener for each deferred notification. If
    // another metadata fence is encountered, the remaining callbacks defer again.
    private void wake() {
        if (deferred==0) return;
        Flight head=flights.peekFirst();
        if (head!=null && head.result==null) return;
        int count=deferred;
        deferred=0;
        for (int i=0;i<count;i++) e.worker.post(()->e.ringRead(opened.generation,reader));
    }

    private final class Flight extends CameraCaptureSession.CaptureCallback implements Runnable {
        final CaptureRequest request;
        final long revision=opened.physicalRevision, sequence=e.captureSequence, exposure=e.exposure;
        final String physical=p.physical;
        final int orientation=e.powerOrientation(),iso=e.iso,ev=e.ev,locks=e.exposureLocks;
        final ExposureMetering.Options options=p.options;
        long started,frame=-1;
        CaptureResult result;
        boolean cancelled;

        Flight(CaptureRequest q) { request=q; }

        boolean matches(boolean shutter) {
            return !cancelled && allowed(shutter) && request.getTag()==p.focus.selection() &&
                    PreviewPolicy.active(e,request) && sequence+(shutter ? 1 : 0)==e.captureSequence &&
                    revision==opened.physicalRevision && Objects.equals(physical,p.physical) &&
                    orientation==e.powerOrientation() && options==p.options && locks==e.exposureLocks &&
                    ev==e.ev && (!e.manual || iso==e.iso && exposure==e.exposure);
        }

        private void fail(String why) {
            if (!flights.contains(this)) return;
            if (started==0) uncertain=true;
            finish(this);
            disable(why);
        }

        @Override public void run() { fail("timeout"); }
        @Override public void onCaptureFailed(CameraCaptureSession s,CaptureRequest q,CaptureFailure f) {
            fail("failed");
        }
        @Override public void onCaptureBufferLost(CameraCaptureSession s,CaptureRequest q,Surface t,long n) {
            fail("lost");
        }
        @Override public void onCaptureSequenceAborted(CameraCaptureSession s,int id) { fail("aborted"); }
        @Override public void onCaptureStarted(CameraCaptureSession s,CaptureRequest q,long ns,long n) {
            if (!flights.contains(this)) return;
            if (s!=opened.session || q!=request || ns<=discard || n<0 || started!=0 ||
                    realtime && ns>now()) { fail("start"); return; }
            started=ns;
            discard=ns;
            frame=n;
        }
        @Override public void onCaptureCompleted(CameraCaptureSession s,CaptureRequest q,TotalCaptureResult total) {
            if (!flights.contains(this)) return;
            try {
                Long ns=total.get(CaptureResult.SENSOR_TIMESTAMP);
                if (s!=opened.session || q!=request || total.getRequest()!=q || ns==null ||
                        started<=0 || ns!=started || frame!=total.getFrameNumber()) {
                    if (started==0 && ns!=null && ns>discard && (!realtime || ns<=now())) {
                        discard=started=ns;
                    }
                    fail("metadata");
                    return;
                }
                result=total;
                // At 30 RAW/s the finder may have no plain requests. Forward each
                // live sample exactly once for metering, AF and scheduling.
                if (matches(false)) e.previewCallback.onCaptureCompleted(s,q,total);
                if (!matches(false) || !settled(q,total) || ns!=lastPreview || !RawRingSlot.fresh(ns,ns,now()))
                    cancelled=true;
                wake();
            } catch (RuntimeException | OutOfMemoryError bad) { fail("result"); }
        }
    }

    // Metadata first. An early image stays in the reader, leaving both complete
    // pairs available to a racing shutter and one acquisition credit for replacement.
    static Image acquire(CameraEngine e,ImageReader source) {
        RawRing r=e.power.ring;
        if (r==null || source!=r.reader || r.flights.isEmpty() && r.discard==0 && !r.uncertain)
            return source.acquireNextImage();
        Flight f=r.flights.peekFirst();
        if (f!=null && f.result==null) {
            r.deferred++;
            return null;
        }
        Image image=source.acquireNextImage();
        if (image==null) return null;
        boolean owns=true;
        try {
            long ns=image.getTimestamp();
            if (f==null || ns!=f.started || ns<=0) {
                // A later ordinary still may share this reader. Never forward a
                // delayed preview buffer, even following a failed start callback.
                if (ns>r.discard && (!r.uncertain || e.busy && ns==e.latestCaptureTimestamp)) {
                    owns=false;
                    return image;
                }
                if (f!=null && ns>f.started) f.fail("order");
                return null;
            }
            long time=now();
            if (debug() && r.rateStart!=0) {
                r.delivered++;
                Log.d(TAG,"ring=pair ns="+ns+" armed="+(r.p.shutterArm!=null)+
                        " range="+f.request.get(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE)+
                        " mode="+f.request.get(CaptureRequest.CONTROL_AF_MODE)+"/"+f.result.get(CaptureResult.CONTROL_AF_MODE)+
                        " trigger="+f.request.get(CaptureRequest.CONTROL_AF_TRIGGER)+" cancelled="+f.cancelled);
                if (time-r.rateStart>=1_000_000_000L) {
                    Log.d(TAG,"ring=delivery raw="+r.delivered+" elapsedNs="+(time-r.rateStart)+
                            " rawFps="+(r.delivered*1e9/(time-r.rateStart)));
                    r.rateStart=time;
                    r.delivered=0;
                }
            }
            if (f.matches(false) && RawRingSlot.fresh(ns,time,time)) {
                boolean retained=r.slot.offer(f,ns,image,f.result);
                owns=false;
                if (retained) {
                    r.slot.expire(time);
                    long delayMs=(RawRingSlot.MAX_AGE_NS-(time-ns))/1_000_000+1;
                    if (!e.worker.postDelayed(r.expire,delayMs)) r.slot.clear();
                }
            }
            r.finish(f);
        } catch (RuntimeException | OutOfMemoryError bad) {
            if (f==null) throw bad;
            f.fail("image");
        } finally { if (owns) RawRingSlot.close(image); }
        return null;
    }

    // Carry the main-thread dispatch timestamp only through this shutter's synchronous worker
    // execution. An AF continuation, a different session or another shutter cannot inherit it.
    static void post(CameraEngine e,Runnable shot) {
        long at=SingleDng.takePress();
        CameraPower.Opened owner=e.power.opened;
        e.worker.post(()->{
            RawRing r=e.power.ring;
            if (r==null || owner!=r.opened) { shot.run(); return; }
            r.press=at;
            try { shot.run(); }
            finally { r.press=0; r.stop(); }
        });
    }

    static boolean dispatching(CameraEngine e) {
        return e.power.ring!=null && e.power.ring.press>0;
    }

    // After admission, AF, sequence increment, timeout and construction of the real still request.
    // Leave every normal capture field untouched on a miss.
    static boolean hit(CameraEngine e,CaptureRequest still) {
        RawRing r=e.power.ring;
        if (r==null || !r.adapted || r.blocked) return false;
        long time=now();
        if (debug()) Log.d(TAG,"ring=still mode="+still.get(CaptureRequest.CONTROL_AF_MODE)+
                " trigger="+still.get(CaptureRequest.CONTROL_AF_TRIGGER));
        RawRingSlot.Pair<Image,CaptureResult> pair=r.slot.take(r.press,time,c->r.valid(c,still,time));
        if (pair==null) { r.bypass("empty_or_old"); return false; }
        e.pendingImage=pair.image;
        e.pendingResult=pair.result;
        e.latestCaptureTimestamp=pair.timestamp;
        if (debug()) Log.d(TAG,"ring=hit sensorNs="+pair.timestamp+" pressNs="+r.press+
                " ageNs="+(r.press-pair.timestamp)+" dispatchNs="+(time-r.press));
        e.powerWrite();
        return true;
    }

    private boolean valid(RawRingSlot.Pair<Image,CaptureResult> pair,CaptureRequest still,long time) {
        try {
            Flight f=(Flight)pair.owner;
            if (!f.matches(true) || f.result!=pair.result || f.started!=pair.timestamp ||
                    e.power.shotOptions!=f.options || e.captureStyle==null || e.captureStyle.style!=0 ||
                    e.power.single==null || e.power.saveSlot==null || pair.timestamp<=e.latestCaptureTimestamp ||
                    e.repeating.build().getTag()!=p.focus.selection() || !RawRingSlot.fresh(lastPreview,time,time) ||
                    !settled(f.request,pair.result)) {
                bypass("changed");
                return false;
            }
            CaptureResult result=pair.result;
            Integer gain=still.get(CaptureRequest.SENSOR_SENSITIVITY),actual=result.get(CaptureResult.SENSOR_SENSITIVITY);
            Long ns=still.get(CaptureRequest.SENSOR_EXPOSURE_TIME),actualNs=result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
            if (gain==null || actual==null || ns==null || actualNs==null ||
                    !(e.manual ? gain.equals(f.request.get(CaptureRequest.SENSOR_SENSITIVITY)) &&
                            ns.equals(f.request.get(CaptureRequest.SENSOR_EXPOSURE_TIME)) &&
                            actual.equals(previewIso) && actualNs.equals(previewTime) &&
                            RawRingSlot.manual(gain,ns,actual,actualNs) :
                            RawRingSlot.exposure(gain,ns,actual,actualNs)) ||
                    actualNs>press-pair.timestamp ||
                    !Objects.equals(still.get(CaptureRequest.CONTROL_AF_MODE),result.get(CaptureResult.CONTROL_AF_MODE)) ||
                    !Arrays.equals(still.get(CaptureRequest.CONTROL_AF_REGIONS),
                            f.request.get(CaptureRequest.CONTROL_AF_REGIONS)) ||
                    !Objects.equals(still.get(CaptureRequest.SCALER_CROP_REGION),f.request.get(CaptureRequest.SCALER_CROP_REGION)) ||
                    !Objects.equals(still.get(CaptureRequest.CONTROL_AWB_LOCK),f.request.get(CaptureRequest.CONTROL_AWB_LOCK)) ||
                    !Objects.equals(still.get(CaptureRequest.CONTROL_AWB_MODE),result.get(CaptureResult.CONTROL_AWB_MODE)) ||
                    !Integer.valueOf(CaptureRequest.CONTROL_AE_MODE_OFF).equals(still.get(CaptureRequest.CONTROL_AE_MODE)) ||
                    !Integer.valueOf(CaptureRequest.FLASH_MODE_OFF).equals(still.get(CaptureRequest.FLASH_MODE))) {
                bypass("exposure_or_controls");
                if (debug()) Log.d(TAG,"ring request="+gain+"/"+ns+" actual="+actual+"/"+actualNs+
                        " latest="+previewIso+"/"+previewTime);
                return false;
            }
            Image raw=pair.image;
            Image.Plane[] planes=raw.getPlanes();
            CameraCharacteristics c=e.lens.characteristics;
            if (planes.length!=1 || raw.getFormat()!=ImageFormat.RAW_SENSOR ||
                    result.get(CaptureResult.SENSOR_NEUTRAL_COLOR_POINT)==null ||
                    raw.getWidth()!=reader.getWidth() || raw.getHeight()!=reader.getHeight() ||
                    raw.getTimestamp()!=pair.timestamp || !Long.valueOf(pair.timestamp).equals(result.get(CaptureResult.SENSOR_TIMESTAMP)) ||
                    Camera2Metering.layout(raw,planes[0],c,result,Camera2Metering.sensorCfa(c)).requiredBytes>
                            planes[0].getBuffer().remaining()) {
                bypass("layout");
                return false;
            }
            return true;
        } catch (Exception | OutOfMemoryError invalid) {
            bypass("validation");
            return false;
        }
    }
}
