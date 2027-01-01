package com.prismraw.camera;

import com.prismraw.camera.CameraTopology.DiscoverySource;
import com.prismraw.camera.CameraTopology.OpeningBackend;
import com.prismraw.camera.CameraTopology.Route;
import com.prismraw.camera.RawLayout.Format;
import java.util.Arrays;
import java.util.EnumSet;
import java.util.HashMap;
import java.util.Map;
import static com.prismraw.camera.CaptureBudget.*;
import static com.prismraw.camera.CaptureBudgetTest.*;
import static com.prismraw.camera.RawOutputCatalog.*;

public final class RawOutputCatalogTest {
    private static final Streams PAIR = new Streams(1, 1, 0);
    private static final Route PUBLIC = new Route("84", "0", DiscoverySource.CAMERA2_LIST,
            true, OpeningBackend.CAMERA2);
    private static final Route PROBE = new Route("84", "84", DiscoverySource.NUMERIC_PROBE,
            false, OpeningBackend.CAMERA2);
    private static final Route NATIVE = new Route("84", "0", DiscoverySource.NDK_SCAN,
            true, OpeningBackend.NDK);

    private static final class Memory implements Preferences {
        final Map<String, String> values = new HashMap<>();
        public String get(String key) { return values.get(key); }
        public void put(String key, String value) { values.put(key, value); }
    }

    private static Stream regular(String id, Geometry g) {
        return new Stream(id, g, Path.REGULAR, PAIR, false, EnumSet.allOf(Mode.class));
    }

    private static Capabilities caps(Route route, Stream... streams) {
        return new Capabilities(null, route, true, false, PAIR, Arrays.asList(streams));
    }

    private static void check(boolean value, String reason) {
        if (!value) throw new AssertionError(reason);
    }

    private static void expect(Selection s, Route route, String id) {
        check(s.reason == Reason.OK && s.chosen.lens.route.equals(route)
                && s.chosen.stream.outputId.equals(id), "Expected " + route.stableId() + " / " + id + ", got " + s.reason);
    }

    private static Reason reason(Stream only, Job job) {
        return new RawOutputCatalog(Arrays.asList(caps(PUBLIC, only)), false)
                .choose("84", only.outputId, job, Target.ANY, FULL).reason;
    }

    public static void main(String[] args) {
        Geometry small = stream(4000, 3000, Format.RAW_SENSOR);
        Geometry tele = stream(4624, 3472, Format.RAW10);
        Stream base = regular(DEFAULT, small);
        Stream exact = regular("tele", tele);
        Stream other = regular("alternative", small);
        Stream bad = regular("raw12", stream(4624, 3472, Format.RAW12));
        Capabilities physical = caps(PUBLIC, base, bad, other);
        Capabilities probed = caps(PROBE, exact, bad);
        Capabilities ndk = caps(NATIVE, exact);
        Memory prefs = new Memory();
        RawOutputCatalog catalog = new RawOutputCatalog(Arrays.asList(probed, ndk, physical, physical), false);
        check(catalog.lensIds().equals(Arrays.asList("84")) && catalog.routes("84").size() == 3,
                "group physical aliases without losing native opening routes");
        check(catalog.routes("84").get(0).route == PUBLIC && catalog.routes("84").get(0).streams.size() == 3
                && catalog.routes("84").get(1).route == NATIVE, "stable ordering and session deduplication");
        expect(catalog.select(physical, NANO, Target.ANY, FULL, prefs), PUBLIC, DEFAULT);
        Selection preferred = catalog.choose("84", "tele", NANO, Target.ANY, FULL);
        expect(preferred, PROBE, "tele");
        preferred.remember(prefs);
        expect(catalog.select(physical, NANO, Target.ANY, FULL, prefs), PROBE, "tele");
        expect(catalog.select(probed, NIGHT, Target.ANY, FULL, prefs), PUBLIC, DEFAULT);
        catalog.choose("84", "alternative", NANO, Target.ANY, FULL).remember(prefs);
        expect(catalog.select(physical, NANO, Target.ANY, FULL, prefs), PUBLIC, "alternative");
        expect(catalog.select(probed, NANO, Target.ANY, FULL, prefs), PROBE, "tele");
        expect(catalog.choose("84", "raw12", NANO, Target.ANY, FULL), PUBLIC, "alternative");
        expect(catalog.choose("84", "raw12", SINGLE, Target.ANY, FULL), PUBLIC, "raw12");
        Target fullTele = new Target(Format.RAW10, tele.raw, tele.preview, new Size(9248, 6944));
        expect(catalog.choose("84", null, NANO, fullTele, FULL), PROBE, "tele");
        check(catalog.choose("84", null, NIGHT, fullTele, FULL).reason == Reason.TARGET_MISMATCH,
                "Night cannot substitute its sensor-sized output for doubled Nano geometry");
        Target missing = new Target(Format.RAW10, tele.raw, new Size(1280, 720), null);
        check(catalog.choose("84", "tele", NANO, missing, FULL).reason == Reason.TARGET_MISMATCH,
                "never combine independently supported sizes");

        RawOutputCatalog safe = new RawOutputCatalog(Arrays.asList(ndk, probed, caps(PUBLIC, bad, base)), true);
        check(safe.routes("84").size() == 1, "safe mode excludes probes and native paths");
        expect(safe.select(probed, NANO, Target.ANY, FULL, prefs), PUBLIC, DEFAULT);
        expect(catalog.select(probed, NANO, Target.ANY, FULL, prefs), PROBE, "tele");
        check(safe.choose("missing", null, NANO, Target.ANY, FULL).reason == Reason.NO_ROUTE, "unknown lens");
        RawOutputCatalog nativeOnly = new RawOutputCatalog(Arrays.asList(ndk), false);
        check(nativeOnly.choose("84", "tele", NANO, Target.ANY, FULL).reason == Reason.UNSUPPORTED_BACKEND,
                "native discovery alone does not grant Camera2 burst support");
        expect(nativeOnly.choose("84", "tele", SINGLE, Target.ANY, FULL), NATIVE, "tele");

        check(reason(bad, NANO) == Reason.FORMAT, "report incompatible packed format");
        check(reason(new Stream("extra", small, Path.REGULAR, new Streams(1, 2, 0), false,
                EnumSet.of(Mode.NANO)), NANO) == Reason.STREAM_LIMIT, "processed stream limit");
        check(reason(new Stream("nano", small, Path.REGULAR, PAIR, false,
                EnumSet.of(Mode.NANO)), NIGHT) == Reason.UNSUPPORTED_COMBINATION, "mode-specific evidence");
        Geometry large = stream(8192, 6144, Format.RAW_SENSOR);
        check(reason(regular("large", large), NANO) == Reason.LARGE_BURST_UNVERIFIED, "large burst proof");
        Stream verified = new Stream("large", large, Path.REGULAR, PAIR, true, EnumSet.of(Mode.NANO, Mode.NIGHT));
        check(reason(verified, NIGHT) == Reason.OK, "verified regular high-MP Night combination");
        Resources limited = new Resources(6 * GIB, 24 * GIB, 512 * MIB, 512 * MIB, 256 * MIB,
                false, Backend.FULL_ONLY);
        RawOutputCatalog constrained = new RawOutputCatalog(Arrays.asList(caps(PUBLIC, verified, base)), false);
        Selection fallback = constrained.choose("84", "large", NANO, Target.ANY, limited);
        expect(fallback, PUBLIC, DEFAULT);
        check(fallback.rejected.get(0).admission.reason == Reason.WINDOWED_INPUT_REQUIRED,
                "report the unavailable window backend before falling back");
        expect(constrained.choose("84", "large", NIGHT, Target.ANY, limited), PUBLIC, "large");
        Resources tight = new Resources(2 * GIB, 24 * GIB, 512 * MIB, 512 * MIB, 256 * MIB,
                false, Backend.FULL_ONLY);
        Selection night = constrained.choose("84", "large", NIGHT, Target.ANY, tight);
        expect(night, PUBLIC, DEFAULT);
        check(night.rejected.get(0).admission.reason == Reason.PEAK_MEMORY,
                "even SINGLE exceeds the 2 GiB pre-capture budget");
        expect(constrained.choose("84", "large", NIGHT, Target.ANY, FULL), PUBLIC, "large");
        check(reason(new Stream("max", large, Path.MAXIMUM_RESOLUTION, PAIR, true, EnumSet.of(Mode.NANO)),
                NANO) == Reason.UNSUPPORTED_COMBINATION, "maximum sensor mode is distinct from large regular RAW");
        Route sparse = new Route("id:extra-500", "id:extra-500", DiscoverySource.NUMERIC_PROBE,
                false, OpeningBackend.CAMERA2);
        RawOutputCatalog extended = new RawOutputCatalog(Arrays.asList(caps(sparse, exact), probed, physical), false);
        check(extended.lensIds().equals(Arrays.asList("84", "id:extra-500")), "no probe cap or numeric parsing");
        System.out.println("RawOutputCatalogTest passed");
    }
}
