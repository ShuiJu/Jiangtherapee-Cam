package com.prismraw.camera;

import com.prismraw.camera.CameraTopology.DiscoverySource;
import com.prismraw.camera.CameraTopology.OpeningBackend;
import com.prismraw.camera.CameraTopology.Optics;
import com.prismraw.camera.CameraTopology.Route;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** Host JVM regression cases; does not need android.jar or a connected device. */
public final class CameraTopologyTest {
    private static Set<String> ids(String... values) {
        return new LinkedHashSet<>(Arrays.asList(values));
    }

    private static Map<String, Set<String>> topology(String... standalone) {
        Map<String, Set<String>> result = new LinkedHashMap<>();
        for (String id : standalone) result.put(id, ids());
        return result;
    }

    private static void expectRoutes(Set<String> listed, Map<String, Set<String>> metadata, String... expected) {
        List<String> actual = new ArrayList<>();
        for (CameraTopology.Route route : CameraTopology.routes(listed, metadata)) {
            actual.add(route.cameraId + "/" + route.ownerId + (route.listedOwner ? " public" : " fallback"));
        }
        if (!actual.equals(Arrays.asList(expected))) throw new AssertionError("Expected "
                + Arrays.toString(expected) + ", got " + actual);
    }

    private static void wideLabels() {
        Optics owner = new Optics(9.92f, 9.805824f, 7.354368f);
        Optics main = new Optics(9.92f, 9.805824f, 7.354368f);
        Optics wide = new Optics(1.82f, 2.56f, 1.92f);
        Optics tele = new Optics(13.30f, 6.492096f, 4.874688f);
        List<Optics> rear = Arrays.asList(tele, wide, main);
        assert owner.wideLabel(.367f, wide, rear) == 13;
        assert owner.wideLabel(.367f, main, rear) == 0;
        assert owner.wideLabel(.367f, tele, rear) == 0;
        for (float min : new float[] {0, -1, 1, .5f, .25f, .70f, Float.NaN, Float.POSITIVE_INFINITY})
            assert owner.wideLabel(min, wide, rear) == 0;
        // Incomplete or ambiguous membership, conflicting aspect ratio or rounding.
        assert owner.wideLabel(.367f, wide, Arrays.asList(wide, tele)) == 0;
        assert owner.wideLabel(.367f, wide, Arrays.asList(main, wide, null)) == 0;
        assert owner.wideLabel(.367f, wide, Arrays.asList(main, wide, owner)) == 0;
        assert owner.wideLabel(.367f, wide, Arrays.asList(main, wide, new Optics(2, 3, 2))) == 0;
        assert owner.wideLabel(.335f, wide, rear) == 0;
        for (Optics unchanged : Arrays.asList(new Optics(1.82f, 5.12f, 3.84f),
                new Optics(1.82f, 2.56f, 3.84f), new Optics(1.82f, 0, 1.92f),
                new Optics(Float.NaN, 2.56f, 1.92f), new Optics(1.82f, Float.POSITIVE_INFINITY, 1.92f)))
            assert owner.wideLabel(.367f, unchanged, Arrays.asList(main, unchanged, tele)) == 0;

        Optics sony = new Optics(5.11f, 7.2576f, 5.4432f);
        Optics sonyWide = new Optics(2.67f, 5.6896f, 4.6816f);
        assert sony.wideLabel(.62864327f, sonyWide, Arrays.asList(sonyWide,
                new Optics(5.11f, 7.344f, 5.9904f), new Optics(6.96f, 4.032f, 3.024f))) == 0;
        // An ordinary 24/12 pair and another 2x pitch error at a different zoom.
        Optics normal = new Optics(6, 9, 6.75f), ultra = new Optics(2, 6, 4.5f);
        assert normal.wideLabel(.49f, ultra, Arrays.asList(normal, ultra)) == 0;
        Optics binned = new Optics(2, 3.6f, 2.7f);
        assert normal.wideLabel(.4167f, binned, Arrays.asList(normal, binned)) == 10;
    }

    public static void main(String[] args) {
        wideLabels();
        Map<String, Set<String>> xperia = topology("1", "2", "3", "4");
        xperia.put("0", ids("2", "3", "4"));
        expectRoutes(ids("0", "1", "2", "3", "4"), xperia,
                "0/0 public", "1/1 public", "2/2 public", "3/3 public", "4/4 public",
                "2/0 public", "3/0 public", "4/0 public");
        if (!CameraTopology.preferMain(true, 24, true, 23)
                || CameraTopology.preferMain(true, 60, true, 24)) {
            throw new AssertionError("The Xperia topology should prefer the 24 mm rear route");
        }

        Map<String, Set<String>> nubia = topology("0", "1", "2", "3");
        nubia.put("4", ids("0", "2", "3"));
        expectRoutes(ids("0", "1"), nubia, "0/0 public", "1/1 public", "2/2 fallback", "3/3 fallback",
                "0/4 fallback", "2/4 fallback", "3/4 fallback");
        if (CameraTopology.preferMain(false, 26, true, 35)
                || !CameraTopology.preferMain(true, 35, false, 26)) {
            throw new AssertionError("An unlisted auxiliary must not replace the 35 mm public rear route");
        }

        Map<String, Set<String>> sparse = topology("usb-camera", "7", "15");
        sparse.put("0", ids("0", "15", "aux-opaque"));
        expectRoutes(ids("0", "usb-camera"), sparse, "0/0 public", "usb-camera/usb-camera public",
                "15/0 public", "aux-opaque/0 public", "7/7 fallback", "15/15 fallback");
        if (!CameraTopology.preferMain(false, 35, false, 70)) {
            throw new AssertionError("A discovered rear camera must still be usable as default without a public rear route");
        }
        sparse.put("83", ids());
        expectRoutes(ids("usb-camera", "0"), sparse, "0/0 public", "usb-camera/usb-camera public",
                "15/0 public", "aux-opaque/0 public", "7/7 fallback", "15/15 fallback", "83/83 fallback");

        Route direct = new Route("2", "2", DiscoverySource.CAMERA2_LIST, true, OpeningBackend.CAMERA2);
        Route child = new Route("2", "0", DiscoverySource.CAMERA2_LIST, true, OpeningBackend.CAMERA2);
        Route duplicate = new Route("2", "0", DiscoverySource.NUMERIC_PROBE, false, OpeningBackend.CAMERA2);
        Route ndk = new Route("2", "0", DiscoverySource.NDK_SCAN, true, OpeningBackend.NDK);
        Route hidden = new Route("77", "77", DiscoverySource.NUMERIC_PROBE, false, OpeningBackend.CAMERA2);
        List<Route> candidates = Arrays.asList(hidden, ndk, duplicate, direct, child);
        List<Route> ranked = CameraTopology.ranked(candidates, false);
        if (!ranked.equals(Arrays.asList(direct, child, ndk, hidden)) || ranked.get(1) != child
                || !"2".equals(child.physicalId) || direct.physicalId != null)
            throw new AssertionError("Keep distinct opening routes and prefer public provenance");
        if (!CameraTopology.ranked(candidates, true).equals(Arrays.asList(direct, child)))
            throw new AssertionError("Safe mode must use listed Camera2 routes only");
        System.out.println("CameraTopologyTest passed");
    }
}
