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
        List<Capabilities> all=new ArrayList<>();
        for (Lens lens:e.lenses) {
            Route nativeRoute=new Route(lens.id,lens.openId,DiscoverySource.NDK_SCAN,
                    listed.contains(lens.openId),OpeningBackend.NDK);
            Route cam=java.get(new Route(lens.id,lens.openId,DiscoverySource.CAMERA2_LIST,true,OpeningBackend.CAMERA2));
            if (cam!=null && lens.javaAvailable() && cam.allowed(e.safeModeLensEnumeration))
                all.add(capabilities(lens,cam));
            if (!e.safeModeLensEnumeration && !lens.requiresJavaBackend && lens.nativeOwner!=null && lens.nativeSensor!=null)
                all.add(capabilities(lens,nativeRoute));
        }
        catalog=new RawOutputCatalog(all,e.safeModeLensEnumeration);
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
        for (CameraCatalog.Output out:CameraCatalog.outputs(lens)) {
            if (out.dcg!=null || out.profile!=null) continue;
            for (CameraCatalog.Stream s:lens.streams) {
                if (s.preview==null || !(out.rawId.equals(s.outputId()) || out.rawId.equals(s.exactId()))) continue;
                boolean single=CameraCatalog.supportsSessionStream(lens,s,out,false);
                boolean burst=java && CameraCatalog.supportsSessionStream(lens,s,out,true);
                if (!single && !burst) continue;
                EnumSet<Mode> modes=EnumSet.noneOf(Mode.class);
                if (single) modes.add(Mode.SINGLE_RAW);
                if (burst && CameraCatalog.n7StreamProblem(lens,s,s.raw)==null) {
                    modes.add(Mode.NANO);
                    if (CameraCatalog.supportsNight(lens,s)) modes.add(Mode.NIGHT);
                }
                Geometry g=geometry(lens,s,s.highResolution()&&!s.remosaic ? 1 : 2,0);
                if (g.format==null) continue;
                // The 11.3 catalog has no positive large-burst proof. Preserve that guard.
                Stream recipe=new Stream(out.id,g,path(s,out),new Streams(1,1,0),false,modes);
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
        return new Geometry(format,raw,decoded,size(stream.preview),stride,depth);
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
            if (lens.frontFacing || c.streams.isEmpty()) continue;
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

    private final Map<Lens,Capabilities> explicitFlash=new IdentityHashMap<>();

    Capabilities flashEntry(Lens lens) {
        Capabilities existing=route(lens,OpeningBackend.CAMERA2);
        if (existing!=null) return existing;
        Route direct=FlashSelection.direct(lens.openId,lens.id,lens.javaAvailable(),a.engine.safeModeLensEnumeration);
        if (direct==null || lenses.containsKey(direct) && lenses.get(direct)!=lens) return null;
        return explicitFlash.computeIfAbsent(lens,l->capabilities(l,direct));
    }

    private final class Store implements Preferences {
        final SharedPreferences.Editor edit=prefs.edit();
        public String get(String key) { return prefs.getString(key,null); }
        public void put(String key,String id) { edit.putString(key,id); }
    }

    String preferred(Lens lens,Mode mode) {
        Capabilities c=route(lens,null);
        if (c==null) return a.powerPreferred(lens);
        String saved=prefs.getString(c.preferenceKey(mode),null);
        if (saved==null) saved=prefs.getString(c.lensKey(mode),null);
        return saved!=null ? saved : a.powerPreferred(lens);
    }

    Selection pick(Lens lens,Job job,Capabilities explicit,String wanted,Resources available) {
        if (explicit!=null)
            return new RawOutputCatalog(Collections.singletonList(explicit),a.engine.safeModeLensEnumeration)
                    .choose(explicit.lensId,wanted,job,Target.ANY,available);
        return catalog.choose(lens.id,wanted==null ? preferred(lens,job.mode) : wanted,job,Target.ANY,available);
    }

    void remember(Selection selection,boolean single) {
        Store store=new Store();
        selection.remember(store);
        // Keep the original picker in sync, including a switch away from a profile.
        if (single) {
            Lens lens=lenses.get(selection.chosen.lens.route);
            store.put("routeRawOutput."+lens.routeId(),selection.chosen.stream.outputId);
        }
        store.edit.apply();
    }

    static boolean matches(Candidate c,CameraPower.Opened o) {
        Geometry g=c.stream.geometry;
        return o!=null && o.stream!=null && c.lens.route.ownerId.equals(o.lens.openId)
                && c.lens.route.cameraId.equals(o.lens.id)
                && (o.session!=null)==(c.lens.route.openingBackend==OpeningBackend.CAMERA2)
                && o.output.id.equals(c.stream.outputId) && c.stream.path==path(o.stream,o.output)
                && g.raw.matches(size(o.stream.raw))
                && g.preview.matches(size(o.stream.preview)) && g.format==geometry(o.lens,o.stream,o.depth,0).format;
    }

    // Preserve the engine's device-specific ordering among identical recipes.
    static List<CameraCatalog.Stream> streams(CameraEngine e,List<CameraCatalog.Stream> all) {
        Candidate chosen=e.power.desired;
        if (chosen==null || !chosen.lens.route.cameraId.equals(e.lens.id)) return all;
        ArrayList<CameraCatalog.Stream> matches=new ArrayList<>();
        Geometry need=chosen.stream.geometry;
        for (CameraCatalog.Stream s:all) if (need.raw.matches(size(s.raw)) &&
                need.preview.matches(size(s.preview)) && need.format==geometry(e.lens,s,2,0).format
                && chosen.stream.path==path(s,e.output)) matches.add(s);
        return matches;
    }

    static boolean forceJava(CameraEngine e) {
        return e.safeModeLensEnumeration || e.power.backend==OpeningBackend.CAMERA2;
    }

    static void beforeSpool(CameraEngine e,int frames) throws IOException {
        CameraPower p=e.power;
        CameraPower.Opened o=p.opened;
        if (!p.current(o) || o.session==null || p.desired==null || !matches(p.desired,o) ||
                e.reader.getWidth()!=o.stream.raw.getWidth() || e.reader.getHeight()!=o.stream.raw.getHeight() ||
                e.reader.getImageFormat()!=o.stream.format || e.n7StreamProblem!=null ||
                e.night602 && !CameraCatalog.supportsNight(o.lens,o.stream))
            throw new IOException("连拍输出与当前相机会话不一致");
        p.burstJob=job(e.night602 ? 11 : 10,frames,e.n7Diagnostics!=null && e.n7Diagnostics.largeDngFirst);
        p.capturedBytes=0;
        p.stride=0;
        check(e,0);
    }

    private static void check(CameraEngine e,int stride) throws IOException {
        CameraPower p=e.power;
        Geometry g=geometry(e.lens,e.activeStream,e.reader.getMaxImages(),stride);
        Decision d=CaptureBudget.evaluate(p.burstJob,g,resources(e.context));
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
