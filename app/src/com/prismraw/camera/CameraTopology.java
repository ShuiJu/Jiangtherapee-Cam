package com.prismraw.camera;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;

/** Resolves metadata only. Probing, opening, and device-specific overrides stay in the catalog. */
final class CameraTopology {
    enum DiscoverySource { CAMERA2_LIST, NUMERIC_PROBE, NDK_SCAN }
    enum OpeningBackend { CAMERA2, NDK }

    static final class Route {
        final String cameraId, ownerId, physicalId;
        final DiscoverySource discoverySource;
        final boolean listedOwner;
        final OpeningBackend openingBackend;

        Route(String cameraId, String ownerId, DiscoverySource source, boolean listedOwner,
              OpeningBackend backend) {
            this.cameraId = Objects.requireNonNull(cameraId);
            this.ownerId = Objects.requireNonNull(ownerId);
            this.physicalId = cameraId.equals(ownerId) ? null : cameraId;
            this.discoverySource = Objects.requireNonNull(source);
            this.listedOwner = listedOwner;
            this.openingBackend = Objects.requireNonNull(backend);
        }

        // Multiple discovery paths can describe the same opening operation.
        @Override public boolean equals(Object other) {
            if (!(other instanceof Route)) return false;
            Route r = (Route) other;
            return cameraId.equals(r.cameraId) && ownerId.equals(r.ownerId)
                    && openingBackend == r.openingBackend;
        }

        @Override public int hashCode() {
            return Objects.hash(cameraId, ownerId, openingBackend);
        }

        // IDs are opaque and may contain separators. Discovery order/source can change.
        String stableId() {
            return openingBackend.name() + "." + ownerId.length() + ":" + ownerId + cameraId;
        }

        boolean allowed(boolean safeMode) {
            return !safeMode || (listedOwner && openingBackend == OpeningBackend.CAMERA2
                    && discoverySource == DiscoverySource.CAMERA2_LIST);
        }
    }

    // Length first keeps canonical numeric IDs in numeric order without parsing opaque IDs.
    private static final Comparator<String> IDS = Comparator.comparingInt(String::length)
            .thenComparing(Comparator.naturalOrder());
    private static final Comparator<Route> ORDER = Comparator
            .comparing((Route r) -> !r.listedOwner)
            .thenComparing(r -> r.physicalId != null)
            .thenComparing(r -> r.openingBackend)
            .thenComparing(r -> r.discoverySource)
            .thenComparing(r -> r.ownerId, IDS)
            .thenComparing(r -> r.cameraId, IDS);

    static List<Route> ranked(Iterable<Route> candidates, boolean safeMode) {
        List<Route> sorted = new ArrayList<>();
        for (Route route : candidates) {
            if (route.allowed(safeMode)) sorted.add(route);
        }
        sorted.sort(ORDER);
        return new ArrayList<>(new LinkedHashSet<>(sorted));
    }

    // PR #3 Camera2 expansion. The caller controls the probe range and can combine
    // these routes with native results before applying ranked(..., safeMode).
    static List<Route> routes(Set<String> listed, Map<String, Set<String>> physicalByCamera) {
        Set<String> owners = new LinkedHashSet<>(listed);
        owners.addAll(physicalByCamera.keySet());
        List<Route> result = new ArrayList<>();
        for (String owner : owners) {
            boolean known = listed.contains(owner);
            DiscoverySource source = known ? DiscoverySource.CAMERA2_LIST : DiscoverySource.NUMERIC_PROBE;
            Set<String> children = physicalByCamera.get(owner);
            // An unlisted logical wrapper provides routes to children, not another lens.
            if (known || (children != null && children.isEmpty()))
                result.add(new Route(owner, owner, source, known, OpeningBackend.CAMERA2));
            if (children != null) {
                for (String id : children) {
                    if (!owner.equals(id))
                        result.add(new Route(id, owner, source, known, OpeningBackend.CAMERA2));
                }
            }
        }
        return ranked(result, false);
    }

    // Apply to rear candidates in stable route order so ties keep the first route.
    static boolean preferMain(boolean listed, float equivalent, boolean currentListed, float currentEquivalent) {
        if (listed != currentListed) return listed;
        return mainDistance(equivalent) < mainDistance(currentEquivalent);
    }

    private static double mainDistance(float equivalent) {
        return equivalent > 0 && Float.isFinite(equivalent)
                ? Math.abs(Math.log(equivalent / 26.0)) : Double.POSITIVE_INFINITY;
    }

    static final class Optics {
        final float focal, width, height;

        Optics(float focal, float width, float height) {
            this.focal = focal;
            this.width = width;
            this.height = height;
        }

        private boolean valid() {
            return focal > 0 && width > 0 && height > 0 && Float.isFinite(focal)
                    && Float.isFinite(width) && Float.isFinite(height);
        }

        // Display only. A binned array paired with the unbinned pitch doubles
        // both apparent focal ratios. Zoom alone cannot identify a physical lens.
        int wideLabel(float minZoom, Optics candidate, Iterable<Optics> physical) {
            if (!valid() || !(minZoom > 0 && minZoom < 0.5f)) return 0;
            boolean main = false, wide = false;
            for (Optics child : physical) {
                if (child == null || !child.valid()) return 0;
                if (child.focal == focal && child.width == width && child.height == height) {
                    if (main) return 0;
                    main = true;
                    continue;
                }
                double x = (double) child.focal * width / (child.width * focal);
                double y = (double) child.focal * height / (child.height * focal);
                if (x > 1 && y > 1 && child.focal > focal) continue;
                // Require just one wider child, also the shortest real focal length.
                if (wide || child != candidate || child.focal >= focal || x >= 1 || y >= 1
                        || Math.abs(x / (2 * minZoom) - 1) > 0.05
                        || Math.abs(y / (2 * minZoom) - 1) > 0.05) return 0;
                wide = true;
            }
            if (!main || !wide) return 0;
            int label = Math.round(36 * focal / width * minZoom);
            return label == Math.round(18 * candidate.focal / candidate.width) ? label : 0;
        }
    }
}
