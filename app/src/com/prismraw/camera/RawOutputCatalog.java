package com.prismraw.camera;

import com.prismraw.camera.CameraTopology.Route;
import com.prismraw.camera.CaptureBudget.Decision;
import com.prismraw.camera.CaptureBudget.Geometry;
import com.prismraw.camera.CaptureBudget.Job;
import com.prismraw.camera.CaptureBudget.Mode;
import com.prismraw.camera.CaptureBudget.Reason;
import com.prismraw.camera.CaptureBudget.Resources;
import com.prismraw.camera.CaptureBudget.Size;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.EnumSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

/** Session recipes, not a Cartesian product of independently advertised output sizes. */
final class RawOutputCatalog {
    static final String DEFAULT = "default";

    interface Preferences {
        String get(String key);
        void put(String key, String outputId);
    }

    static final class Streams {
        final int raw, processed, stalling;

        Streams(int raw, int processed, int stalling) {
            this.raw = raw;
            this.processed = processed;
            this.stalling = stalling;
        }

        boolean fits(Streams limit) {
            return raw >= 1 && processed >= 1 && stalling >= 0
                    && raw <= limit.raw && processed <= limit.processed && stalling <= limit.stalling;
        }
    }

    enum Path { REGULAR, MAXIMUM_RESOLUTION, REMOSAIC, RAW_VIEWFINDER, PROFILE, DUAL_GAIN }

    static final class Stream {
        final String outputId;
        final Geometry geometry;
        final Path path;
        final Streams required;
        final boolean verifiedLargeBurst;
        private final EnumSet<Mode> modes;

        // modes records evidence for this exact RAW + preview session on this route.
        Stream(String outputId, Geometry geometry, Path path, Streams required,
               boolean verifiedLargeBurst, EnumSet<Mode> modes) {
            this.outputId = Objects.requireNonNull(outputId);
            this.geometry = Objects.requireNonNull(geometry);
            this.path = Objects.requireNonNull(path);
            this.required = Objects.requireNonNull(required);
            this.verifiedLargeBurst = verifiedLargeBurst;
            this.modes = modes.clone();
        }
    }

    static final class Capabilities {
        final String lensId;
        final Route route;
        final boolean manual, front;
        final Streams max;
        final List<Stream> streams;

        // Only join different camera IDs when the caller has an explicit physical alias.
        Capabilities(String lensId, Route route, boolean manual, boolean front, Streams max,
                     List<Stream> streams) {
            this.lensId = lensId == null ? route.cameraId : lensId;
            this.route = route;
            this.manual = manual;
            this.front = front;
            this.max = max;
            this.streams = Collections.unmodifiableList(new ArrayList<>(streams));
        }

        String lensKey(Mode mode) { return "power.raw.v1." + mode.name() + "." + lensId.length() + ":" + lensId; }
        String preferenceKey(Mode mode) { return lensKey(mode) + "." + route.stableId(); }
    }

    /** Non-null constraints are mandatory, including during fallback. */
    static final class Target {
        static final Target ANY = new Target(null, null, null, null);
        final RawLayout.Format format;
        final Size raw, preview, output;

        Target(RawLayout.Format format, Size raw, Size preview, Size output) {
            this.format = format;
            this.raw = raw;
            this.preview = preview;
            this.output = output;
        }

        boolean matches(Geometry g) {
            return (format == null || format == g.format) && (raw == null || raw.matches(g.raw))
                    && (preview == null || preview.matches(g.preview));
        }
    }

    static final class Candidate {
        final Capabilities lens;
        final Stream stream;
        final Decision admission;

        private Candidate(Capabilities lens, Stream stream, Decision admission) {
            this.lens = lens;
            this.stream = stream;
            this.admission = admission;
        }
    }

    static final class Selection {
        final Candidate chosen;
        final List<Candidate> rejected;
        final Reason reason;
        private final Mode mode;

        private Selection(Mode mode, Candidate chosen, List<Candidate> rejected, Reason reason) {
            this.mode = mode;
            this.chosen = chosen;
            this.rejected = Collections.unmodifiableList(rejected);
            this.reason = reason;
        }

        // Explicit user action only. Never call this for automatic fallbacks or retries.
        void remember(Preferences preferences) {
            if (chosen == null) throw new IllegalStateException("No compatible output");
            preferences.put(chosen.lens.preferenceKey(mode), chosen.stream.outputId);
            preferences.put(chosen.lens.lensKey(mode), chosen.stream.outputId);
        }
    }

    private static final Comparator<Stream> STREAM_ORDER = Comparator
            .comparing((Stream s) -> s.outputId)
            .thenComparing(s -> s.geometry.format, Comparator.nullsLast(Comparator.naturalOrder()))
            .thenComparing(s -> s.geometry.raw.toString())
            .thenComparing(s -> s.geometry.decoded.toString())
            .thenComparing(s -> s.geometry.preview.toString())
            .thenComparing(s -> s.path)
            .thenComparingInt(s -> s.geometry.rowStride)
            .thenComparingInt(s -> s.geometry.readerBuffers)
            .thenComparingInt(s -> s.required.raw)
            .thenComparingInt(s -> s.required.processed)
            .thenComparingInt(s -> s.required.stalling)
            .thenComparing(s -> !s.verifiedLargeBurst)
            .thenComparing(s -> s.modes.toString());

    private final Map<String, List<Capabilities>> groups = new LinkedHashMap<>();

    RawOutputCatalog(List<Capabilities> discoveries, boolean safeMode) {
        Map<Route, List<Capabilities>> byRoute = new LinkedHashMap<>();
        List<Route> routes = new ArrayList<>();
        for (Capabilities caps : discoveries) {
            if (!caps.route.allowed(safeMode)) continue;
            routes.add(caps.route);
            byRoute.computeIfAbsent(caps.route, ignored -> new ArrayList<>()).add(caps);
        }
        for (Route route : CameraTopology.ranked(routes, safeMode)) {
            List<Capabilities> entries = byRoute.get(route);
            Capabilities first = entries.get(0);
            List<Stream> streams = new ArrayList<>();
            for (Capabilities entry : entries) {
                if (!entry.lensId.equals(first.lensId) || entry.manual != first.manual || entry.front != first.front
                        || entry.max.raw != first.max.raw || entry.max.processed != first.max.processed
                        || entry.max.stalling != first.max.stalling)
                    throw new IllegalArgumentException("Conflicting metadata for " + route.stableId());
                streams.addAll(entry.streams);
            }
            streams.sort(STREAM_ORDER);
            List<Stream> unique = new ArrayList<>();
            for (Stream stream : streams)
                if (unique.isEmpty() || STREAM_ORDER.compare(unique.get(unique.size() - 1), stream) != 0)
                    unique.add(stream);
            Capabilities merged = new Capabilities(first.lensId, route, first.manual, first.front, first.max, unique);
            groups.computeIfAbsent(merged.lensId, ignored -> new ArrayList<>()).add(merged);
        }
    }

    List<String> lensIds() { return new ArrayList<>(groups.keySet()); }

    List<Capabilities> routes(String lensId) {
        return Collections.unmodifiableList(groups.getOrDefault(lensId, Collections.emptyList()));
    }

    static boolean nativeSize(Size raw,Size... arrays) {
        if (raw==null || raw.width<=0 || raw.height<=0) return false;
        for (Size array:arrays) if (array!=null && raw.matches(array)) return true;
        return false;
    }

    static Decision admit(Capabilities lens, Stream s, Job job, Target target, Resources resources) {
        if (!target.matches(s.geometry)) return CaptureBudget.refuse(Reason.TARGET_MISMATCH);
        if (!s.required.fits(lens.max)) return CaptureBudget.refuse(Reason.STREAM_LIMIT);
        if (job.mode != Mode.SINGLE_RAW) {
            if (lens.route.openingBackend != CameraTopology.OpeningBackend.CAMERA2)
                return CaptureBudget.refuse(Reason.UNSUPPORTED_BACKEND);
            if (!lens.manual) return CaptureBudget.refuse(Reason.MANUAL_REQUIRED);
            if (s.path != Path.REGULAR) return CaptureBudget.refuse(Reason.UNSUPPORTED_COMBINATION);
            if (s.geometry.raw.sites() > 32_000_000 && !s.verifiedLargeBurst)
                return CaptureBudget.refuse(Reason.LARGE_BURST_UNVERIFIED);
            if (job.mode == Mode.NIGHT && (lens.front || s.geometry.raw.width > 8192
                    || s.geometry.raw.height > 8192)) return CaptureBudget.refuse(Reason.NIGHT_ROUTE);
        }
        if (!s.modes.contains(job.mode)) return CaptureBudget.refuse(Reason.UNSUPPORTED_COMBINATION);
        Decision decision = CaptureBudget.evaluate(job, s.geometry, resources);
        if (target.output != null && decision.estimate != null && !target.output.matches(decision.estimate.output))
            return CaptureBudget.refuse(Reason.TARGET_MISMATCH);
        return decision;
    }

    // Search all routes to the same physical lens before abandoning an explicit output.
    // Callers supply the current route, or the first ranked route on initial discovery.
    Selection select(Capabilities current, Job job, Target target, Resources resources, Preferences prefs) {
        String wanted = prefs.get(current.preferenceKey(job.mode));
        if (wanted == null) wanted = prefs.get(current.lensKey(job.mode));
        return choose(current.lensId, wanted, job, target, resources);
    }

    Selection choose(String lensId, String wanted, Job job, Target target, Resources resources) {
        List<Capabilities> routes = routes(lensId);
        List<Candidate> rejected = new ArrayList<>();
        if (routes.isEmpty()) return new Selection(job.mode, null, rejected, Reason.NO_ROUTE);
        if (wanted == null) wanted = DEFAULT;
        for (int pass = 0; pass < 3; pass++) {
            for (Capabilities lens : routes) {
                for (Stream stream : lens.streams) {
                    int priority = stream.outputId.equals(wanted) ? 0 : DEFAULT.equals(stream.outputId) ? 2 : 1;
                    if (priority != pass) continue;
                    Decision decision = admit(lens, stream, job, target, resources);
                    Candidate candidate = new Candidate(lens, stream, decision);
                    if (decision.accepted()) return new Selection(job.mode, candidate, rejected, Reason.OK);
                    rejected.add(candidate);
                }
            }
        }
        Reason failure = rejected.isEmpty() ? Reason.NO_STREAM : rejected.get(0).admission.reason;
        return new Selection(job.mode, null, rejected, failure);
    }
}
