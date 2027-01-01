package com.prismraw.camera;

import android.app.ActivityManager;
import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.ImageFormat;
import android.graphics.Rect;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CameraManager;
import android.media.Image;
import java.io.IOException;
import java.util.*;
import static com.prismraw.camera.CaptureBudget.*;
import static com.prismraw.camera.CameraTopology.*;
import static com.prismraw.camera.RawOutputCatalog.*;
import static com.prismraw.camera.CameraEngine.Lens;

/** Only adapt combinations produced by the device-specific CameraCatalog. */
final class PowerInventory {
    // This dev APK ships the matching N7 V5 native library and kernels.cl receipt in
    // build/native/n7-pair.json. Keep the aggregate conservative until Brpx reports
    // the device-specific post-DIS grant.
    static final boolean PAIRED_WINDOWED_V1 = true;
    static final long WINDOWED_RAW_AGGREGATE = ProcessingPolicy.SAVER_RAW_BYTES;
    static volatile boolean extended;
    static void extend(Set<String> ids) {
        if (extended) for (int id=100;id<256;id++) ids.add(Integer.toString(id));
    }

    final MainActivity a;
    final SharedPreferences prefs;
    final RawOutputCatalog catalog;
    final Map<Route,Lens> lenses=new HashMap<>();
    final IdentityHashMap<Stream,CameraCatalog.Output> outputs=new IdentityHashMap<>();
    private final Set<Stream> failed=new HashSet<>(),flashFailed=new HashSet<>();

    PowerInventory(MainActivity activity,SharedPreferences prefs) {
        a=activity;
        this.prefs=prefs;
        CameraEngine e=a.engine;
        Set<String> listed=new LinkedHashSet<>();
        try { Collections.addAll(listed,a.getSystemService(CameraManager.class).getCameraIdList()); }
        catch (Exception ignored) { /* safe mode remains fail closed */ }
        Map<String,Set<String>> children=new LinkedHashMap<>();
        for (Lens lens:e.lenses) if (lens.javaAvailable()) {
            Set<String> ids=children.computeIfAbsent(lens.openId,key->new LinkedHashSet<>());
            if (!lens.id.equals(lens.openId)) ids.add(lens.id);
        }
        Map<Route,Route> java=new HashMap<>();
        for (Route route:CameraTopology.routes(listed,children)) java.put(route,route);
        if (android.os.Build.VERSION.SDK_INT>=30) labelWide(e.lenses);
        List<Capabilities> all=new ArrayList<>();
        for (Lens lens:e.lenses) {
            Route nativeRoute=new Route(lens.id,lens.openId,DiscoverySource.NDK_SCAN,
                    listed.contains(lens.openId),OpeningBackend.NDK);
            Route cam=java.get(new Route(lens.id,lens.openId,DiscoverySource.CAMERA2_LIST,true,OpeningBackend.CAMERA2));
            if (cam==null) cam=FlashSelection.direct(lens.openId,lens.id,lens.javaAvailable(),e.safeModeLensEnumeration);
            if (cam!=null && lens.javaAvailable() && cam.allowed(e.safeModeLensEnumeration))
                all.add(capabilities(lens,cam));
            if (!e.safeModeLensEnumeration && !lens.requiresJavaBackend && lens.nativeOwner!=null && lens.nativeSensor!=null)
                all.add(capabilities(lens,nativeRoute));
        }
        catalog=new RawOutputCatalog(all,e.safeModeLensEnumeration);
    }

    // Use only the already discovered characteristics. Require a single complete
    // rear group, so a missing sensor or another group cannot alias this label.
    private static void labelWide(List<Lens> lenses) {
        try {
            Map<String,Optics> physical=new HashMap<>();
            CameraCharacteristics logical=null;
            for (Lens lens:lenses) {
                if (lens.frontFacing || !lens.id.equals(lens.openId)) continue;
                CameraCharacteristics c=lens.characteristics;
                if (c==null || !Integer.valueOf(CameraCharacteristics.LENS_FACING_BACK)
                        .equals(c.get(CameraCharacteristics.LENS_FACING))) return;
                if (c.getPhysicalCameraIds().isEmpty()) physical.put(lens.id,optics(c));
                else if (logical==null) logical=c;
                else return;
            }
            if (logical==null || !logical.getPhysicalCameraIds().equals(physical.keySet())) return;
            android.util.Range<Float> zoom=logical.get(CameraCharacteristics.CONTROL_ZOOM_RATIO_RANGE);
            Optics owner=optics(logical);
            if (owner==null || zoom==null || !zoom.contains(1f)) return;
            for (Lens lens:lenses) {
                if (lens.frontFacing || !physical.containsKey(lens.id)) continue;
                lens.displayFocalLengthMm=owner.wideLabel(zoom.getLower(),physical.get(lens.id),physical.values());
            }
        } catch (RuntimeException unavailable) { /* Optional metadata. Keep the original labels. */ }
    }

    private static Optics optics(CameraCharacteristics c) {
        float[] f=c.get(CameraCharacteristics.LENS_INFO_AVAILABLE_FOCAL_LENGTHS);
        android.util.SizeF size=c.get(CameraCharacteristics.SENSOR_INFO_PHYSICAL_SIZE);
        return f==null || f.length!=1 || size==null ? null : new Optics(f[0],size.getWidth(),size.getHeight());
    }

    // Lens.sensor reads Camera2 metadata or its NDK equivalent. Only exact
    // sensor/active arrays establish native geometry, never aspect ratio or MP.
    private static Size area(Rect r) { return r==null?null:new Size(r.width(),r.height()); }
    static boolean nativeRaw(Lens lens,CameraCatalog.Stream s) {
        Size raw=size(s.raw);
        if (android.os.Build.VERSION.SDK_INT>=31 && (s.maximumResolution || s.remosaic || s.highResolution())) {
            Size full=size(lens.sensor(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE_MAXIMUM_RESOLUTION));
            Size pre=area(lens.sensor(CameraCharacteristics.SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE_MAXIMUM_RESOLUTION));
            Size active=area(lens.sensor(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE_MAXIMUM_RESOLUTION));
            if (nativeSize(raw,full,pre,active)) return true;
            if (s.maximumResolution && (full.width>0 || pre!=null || active!=null)) return false;
        }
        return nativeSize(raw,size(lens.sensor(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE)),
                area(lens.sensor(CameraCharacteristics.SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE)),
                area(lens.sensor(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE)));
    }

    static int readerDepth(CameraCatalog.Stream stream,CameraCatalog.Output output,boolean singleRaw) {
        if (stream.highResolution() && !stream.remosaic) return 1;
        return singleRaw && stream.format==ImageFormat.RAW_SENSOR && path(stream,output)==Path.REGULAR ? 3 : 2;
    }

    static int readerDepth(CameraEngine e,CameraCatalog.Stream stream) {
        return readerDepth(stream,e.output,!e.burstOutput && !e.jpegMode);
    }

    static Path path(CameraCatalog.Stream s,CameraCatalog.Output output) {
        if (output.dcg!=null || output.profile!=null && output.profile.dualGain!=null) return Path.DUAL_GAIN;
        if (output.profile!=null) return Path.PROFILE;
        if (s.remosaic) return Path.REMOSAIC;
        if (s.maximumResolution) return Path.MAXIMUM_RESOLUTION;
        return s.rawViewfinder() ? Path.RAW_VIEWFINDER : Path.REGULAR;
    }

    private static int limit(Lens lens,CameraCharacteristics.Key<Integer> key) {
        if (lens.ownerCharacteristics==null) return 0;
        Integer n=lens.ownerCharacteristics.get(key);
        return n==null ? 0 : Math.max(0,n);
    }

    private Capabilities capabilities(Lens lens,Route route) {
        lenses.put(route,lens);
        boolean java=route.openingBackend==OpeningBackend.CAMERA2;
        Streams max=java ? new Streams(limit(lens,CameraCharacteristics.REQUEST_MAX_NUM_OUTPUT_RAW),
                limit(lens,CameraCharacteristics.REQUEST_MAX_NUM_OUTPUT_PROC),
                limit(lens,CameraCharacteristics.REQUEST_MAX_NUM_OUTPUT_PROC_STALLING)) : new Streams(1,1,0);
        List<Stream> supported=new ArrayList<>();
        List<CameraCatalog.Output> choices=a.powerOutputs(lens);
        for (CameraCatalog.Stream s:lens.streams) {
            if (!nativeRaw(lens,s) || (!java && (s.highResolution() || s.remosaic))) continue;
            for (CameraCatalog.Output out:choices) {
                if (!java && (out.dcg!=null || out.profile!=null)) continue;
                if (out.profile==null && !(out.rawId.equals(s.outputId()) || out.rawId.equals(s.exactId()))) continue;
                boolean single=CameraCatalog.supportsSessionStream(lens,s,out,false);
                boolean burst=java && CameraCatalog.supportsSessionStream(lens,s,out,true);
                if (!single && !burst) continue;
                EnumSet<Mode> modes=EnumSet.noneOf(Mode.class);
                if (single) modes.add(Mode.SINGLE_RAW);
                if (burst && CameraCatalog.n7StreamProblem(lens,s,s.raw)==null) {
                    modes.add(Mode.NANO);
                    if (CameraCatalog.supportsNight(lens,s)) modes.add(Mode.NIGHT);
                }
                Geometry g=geometry(lens,s,java ? readerDepth(s,out,single) : 2,0);
                if (g.format==null) continue;
                // The 11.3 catalog has no positive large-burst proof. Preserve that guard.
                Streams required=new Streams(out.dcg==null?1:2,1,0);
                if (!required.fits(max) || modes.isEmpty()) continue;
                Stream recipe=new Stream(out.id,g,path(s,out),required,false,modes);
                supported.add(recipe);
                outputs.put(recipe,out);
            }
        }
        return new Capabilities(null,route,java && lens.manual(),lens.frontFacing,max,supported);
    }

    static Geometry geometry(Lens lens,CameraCatalog.Stream stream,int depth,int stride) {
        Size raw=size(stream.raw),decoded=raw;
        if (lens.characteristics!=null) {
            Rect active=lens.characteristics.get(CameraCharacteristics.SENSOR_INFO_PRE_CORRECTION_ACTIVE_ARRAY_SIZE);
            android.util.Size sensor=lens.characteristics.get(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE);
            if (active!=null && !active.isEmpty() && stream.raw.equals(sensor) &&
                    active.width()<=raw.width && active.height()<=raw.height)
                decoded=new Size(active.width(),active.height());
        }
        RawLayout.Format format=stream.format==ImageFormat.RAW_SENSOR ? RawLayout.Format.RAW_SENSOR :
                stream.format==ImageFormat.RAW10 ? RawLayout.Format.RAW10 :
                stream.format==ImageFormat.RAW12 ? RawLayout.Format.RAW12 : null;
        if (stride==0 && format!=null) stride=(raw.width*format.bits+7)/8;
        // A RAW-only finder displays the RAW itself.
        return new Geometry(format,raw,decoded,stream.rawViewfinder()?raw:size(stream.preview),stride,depth);
    }

    private static Size size(android.util.Size s) {
        return s==null ? new Size(0,0) : new Size(s.getWidth(),s.getHeight());
    }

    static Resources resources(Context c) {
        ActivityManager.MemoryInfo info=new ActivityManager.MemoryInfo();
        c.getSystemService(ActivityManager.class).getMemoryInfo(info);
        long memory=info.lowMemory ? 0 : Math.max(0,info.availMem-info.threshold);
        // A host memory ceiling only. Device allocation limits arrive from Brpx after DIS.
        long ceiling=Math.max(1,memory);
        return new Resources(memory,c.getCacheDir().getUsableSpace(),Runtime.getRuntime().maxMemory(),
                ceiling,ceiling,WINDOWED_RAW_AGGREGATE,false,
                PAIRED_WINDOWED_V1 ? Backend.WINDOWED_V1 : Backend.FULL_ONLY);
    }

    static Job job(int mode,int frames,boolean largeDngFirst) {
        return new Job(CameraAdvice.mode(mode),frames,frames,0,largeDngFirst);
    }

    int initial(int fallback) {
        Lens main=null;
        for (String id:catalog.lensIds()) for (Capabilities c:catalog.routes(id)) {
            Lens lens=lenses.get(c.route);
            if (lens.frontFacing || c.streams.isEmpty() || !a.engine.lenses.contains(lens)) continue;
            if (main==null || preferMain(c.route.listedOwner,lens.equivalent,main.listedOwner,main.equivalent))
                main=lens;
        }
        return main==null ? fallback : a.engine.lenses.indexOf(main);
    }

    Capabilities route(Lens lens,OpeningBackend backend) {
        if (lens!=null) for (Capabilities c:catalog.routes(lens.id))
            if (lenses.get(c.route)==lens && (backend==null || backend==c.route.openingBackend)) return c;
        return null;
    }

    private Capabilities usable(Capabilities c,boolean flash) {
        Lens lens=lenses.get(c.route);
        if (flash) {
            if (c.route.openingBackend!=OpeningBackend.CAMERA2 || FlashRoute.capability(lens)!=null) return null;
            c=FlashSelection.outputs(c,lens.openId,lens.id,s->FlashRoute.maps(lens,s.width,s.height));
            if (c==null) return null;
        }
        if (failed.isEmpty() && (!flash || flashFailed.isEmpty())) return c;
        List<Stream> remaining=new ArrayList<>(c.streams);
        remaining.removeAll(failed);
        if (flash) remaining.removeAll(flashFailed);
        return new Capabilities(c.lensId,c.route,c.manual,c.front,c.max,remaining);
    }

    boolean visible(Lens lens,Job job,Resources resources) {
        for (Capabilities c:catalog.routes(lens.id)) if (lenses.get(c.route)==lens)
            for (Stream s:c.streams)
                if (!failed.contains(s) && admit(c,s,job,Target.ANY,resources).accepted()) return true;
        return false;
    }

    void filter(Lens lens,List<CameraCatalog.Output> choices,Job job) {
        Resources resources=resources(a);
        Set<String> ids=new HashSet<>();
        for (Capabilities c:catalog.routes(lens.id)) if (lenses.get(c.route)==lens)
            for (Stream s:c.streams)
                if (!failed.contains(s) && admit(c,s,job,Target.ANY,resources).accepted()) ids.add(s.outputId);
        choices.removeIf(out->!ids.contains(out.id));
    }

    void reject(Candidate candidate,boolean flashOnly) {
        // The default and exact output IDs can describe the very same failed pair.
        Stream bad=candidate.stream;
        for (Capabilities c:catalog.routes(candidate.lens.lensId)) if (c.route.equals(candidate.lens.route))
            for (Stream s:c.streams) if (s.path==bad.path && s.geometry.format==bad.geometry.format &&
                    s.geometry.raw.matches(bad.geometry.raw) && s.geometry.preview.matches(bad.geometry.preview))
                (flashOnly?flashFailed:failed).add(s);
    }

    Selection pick(Lens lens,Job job,boolean flash,Resources resources) {
        // Prefer the selected owner. Fallback is confined to the same sensor ID.
        List<Capabilities> entries=new ArrayList<>();
        for (Capabilities route:catalog.routes(lens.id)) {
            Capabilities c=usable(route,flash);
            if (c!=null && !c.streams.isEmpty()) entries.add(c);
        }
        String wanted=flash?DEFAULT:a.powerPreferred(lens);
        for (Capabilities c:entries) {
            if (lenses.get(c.route)!=lens) continue;
            RawOutputCatalog local=new RawOutputCatalog(Collections.singletonList(c),a.engine.safeModeLensEnumeration);
            if (flash) {
                String key=a.power.history.preferred(lens.routeId());
                if (key!=null) for (Stream s:c.streams) {
                    Geometry g=s.geometry;
                    if (!key.startsWith(FlashSetup.lens(lens.routeId())+g.raw+"."+g.preview+".")) continue;
                    Selection exact=local.choose(lens.id,s.outputId,job,new Target(g.format,g.raw,g.preview,null),resources);
                    if (exact.chosen!=null) return exact;
                }
            } else if (job.mode!=Mode.SINGLE_RAW) {
                wanted=prefs.getString(c.preferenceKey(job.mode),prefs.getString(c.lensKey(job.mode),wanted));
            }
            Selection choice=local.choose(lens.id,wanted,job,Target.ANY,resources);
            if (choice.chosen!=null) return choice;
        }
        return new RawOutputCatalog(entries,a.engine.safeModeLensEnumeration)
                .choose(lens.id,wanted,job,Target.ANY,resources);
    }

    static boolean matches(Candidate c,CameraPower.Opened o) {
        Geometry g=c.stream.geometry;
        return o!=null && o.stream!=null && c.lens.route.ownerId.equals(o.lens.openId)
                && c.lens.route.cameraId.equals(o.lens.id)
                && (o.session!=null)==(c.lens.route.openingBackend==OpeningBackend.CAMERA2)
                && o.output.id.equals(c.stream.outputId) && c.stream.path==path(o.stream,o.output)
                && g.raw.matches(size(o.stream.raw))
                && g.preview.matches(size(o.stream.rawViewfinder()?o.stream.raw:o.stream.preview)) && g.format==geometry(o.lens,o.stream,o.depth,0).format;
    }

    // Preserve the engine's device-specific ordering among identical recipes.
    static List<CameraCatalog.Stream> streams(CameraEngine e,List<CameraCatalog.Stream> all) {
        Candidate chosen=e.power.desired;
        if (chosen==null || !chosen.lens.route.cameraId.equals(e.lens.id)) {
            ArrayList<CameraCatalog.Stream> nativeOnly=new ArrayList<>(all);
            nativeOnly.removeIf(s->!nativeRaw(e.lens,s));
            return nativeOnly;
        }
        ArrayList<CameraCatalog.Stream> matches=new ArrayList<>();
        Geometry need=chosen.stream.geometry;
        for (CameraCatalog.Stream s:all) if (need.raw.matches(size(s.raw)) &&
                nativeRaw(e.lens,s) && need.preview.matches(size(s.rawViewfinder()?s.raw:s.preview)) && need.format==geometry(e.lens,s,2,0).format
                && chosen.stream.path==path(s,e.output)) matches.add(s);
        return matches;
    }

    static boolean forceJava(CameraEngine e) {
        return e.safeModeLensEnumeration || e.power.backend==OpeningBackend.CAMERA2;
    }

    static void beforeSpool(CameraEngine e,int frames,int used) throws IOException {
        CameraPower p=e.power;
        CameraPower.Opened o=p.opened;
        if (!p.current(o) || o.session==null || p.desired==null || !matches(p.desired,o) ||
                e.reader.getWidth()!=o.stream.raw.getWidth() || e.reader.getHeight()!=o.stream.raw.getHeight() ||
                e.reader.getImageFormat()!=o.stream.format || e.n7StreamProblem!=null ||
                e.night602 && !CameraCatalog.supportsNight(o.lens,o.stream))
            throw new IOException("连拍输出与当前相机会话不一致");
        p.burstJob=new Job(e.night602 ? Mode.NIGHT : Mode.NANO,frames,used,0,e.n7Diagnostics!=null && e.n7Diagnostics.largeDngFirst);
        p.capturedBytes=0;
        p.stride=0;
        check(e,0);
    }

    private static void check(CameraEngine e,int stride) throws IOException {
        CameraPower p=e.power;
        Geometry g=geometry(e.lens,e.activeStream,e.reader.getMaxImages(),stride);
        Resources available=resources(e.context);
        Decision d=CaptureBudget.evaluate(p.burstJob,g,available);
        if (d.estimate!=null) {
            Estimate b=d.estimate;
            android.util.Log.i("JCamN7","preflight frames="+p.burstJob.captured+" raw="+g.raw+
                    " compact="+b.compact+" chunk="+b.chunkFrames+" peak="+b.peakBytes+
                    " available="+available.memory+" camera="+b.cameraBytes+" decode="+b.decodeBytes+
                    " tensors="+b.tensorBytes+" reconstruction="+b.reconstructionBytes+" input="+b.rawBytes+
                    " output="+b.outputBytes+" registration="+b.registrationBytes+" transfer="+b.transferBytes);
            if (b.compact && e.n7Diagnostics!=null) e.n7Diagnostics.compact=true;
        }
        if (!d.accepted()) throw new IOException(CameraAdvice.verdict(d));
        if (d.estimate.boundedPreview) e.n7Diagnostics.boundedPreviewRequired=true;
        p.burstEstimate=d.estimate;
    }

    static void frame(CameraEngine e,Image image) throws IOException {
        CameraPower p=e.power;
        if (p.burstJob==null) return;
        int stride=image.getPlanes()[0].getRowStride();
        if (image.getWidth()!=e.reader.getWidth() || image.getHeight()!=e.reader.getHeight()
                || image.getFormat()!=e.activeStream.format || stride<=0)
            throw new IOException("连拍实际尺寸或格式已更改");
        if (p.stride==0) {
            check(e,stride);
            p.stride=stride;
        } else if (p.stride!=stride) throw new IOException("连拍行跨度已更改");
        long remaining=p.burstEstimate.diskBytes-p.capturedBytes;
        if (e.context.getCacheDir().getUsableSpace()<remaining)
            throw new IOException("临时存储不足，还需 "+CameraAdvice.mib(remaining));
        p.capturedBytes+=p.burstEstimate.spoolBytes/p.burstJob.captured;
    }
}
