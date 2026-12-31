package com.prismraw.camera;

/** Main-thread lifetime, using the same uptime clock as Handler. */
final class CropNotice {
    private long until;

    long show(long now) { return until=now+5_000L; }
    void cancel() { until=0; }
    boolean expired(long now) { return until!=0 && now>=until; }
}
