package com.prismraw.camera;

import java.util.ArrayList;
import java.util.List;
import java.util.function.Predicate;
import static com.prismraw.camera.RawOutputCatalog.*;

/** Restrict fallback to preview/RAW pairs on the explicitly selected Camera2 route. */
final class FlashSelection {
    // The ordinary catalog ranks children of an unlisted wrapper, omitting the
    // wrapper itself. Only accept a separate, explicitly enumerated Java lens.
    static CameraTopology.Route direct(String owner,String sensor,boolean java,boolean safe) {
        if (!java || safe || !owner.equals(sensor)) return null;
        return new CameraTopology.Route(sensor,owner,CameraTopology.DiscoverySource.NUMERIC_PROBE,
                false,CameraTopology.OpeningBackend.CAMERA2);
    }

    static Capabilities outputs(Capabilities c,String owner,String sensor,Predicate<CaptureBudget.Size> maps) {
        if (c==null || c.route.openingBackend!=CameraTopology.OpeningBackend.CAMERA2 ||
                !c.route.ownerId.equals(owner) || !c.route.cameraId.equals(sensor)) return null;
        List<Stream> usable=new ArrayList<>();
        boolean pair=false;
        for (Stream stream:c.streams) {
            if (stream.path!=Path.REGULAR || stream.geometry.format!=RawLayout.Format.RAW_SENSOR) continue;
            pair=true;
            if (maps.test(stream.geometry.raw)) usable.add(stream);
        }
        return pair?new Capabilities(c.lensId,c.route,c.manual,c.front,c.max,usable):null;
    }

    static boolean identity(String owner,String sensor,String active,boolean hasPhysicalResult) {
        return owner.equals(sensor) || sensor.equals(active) || (active==null && hasPhysicalResult);
    }
}
