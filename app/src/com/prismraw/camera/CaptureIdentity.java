package com.prismraw.camera;

import java.util.Objects;

/** Immutable snapshot taken at submission. Session handles use reference identity. */
final class CaptureIdentity {
    final int generation, openRequest, focusVersion;
    final long previewRevision, shot;
    final String physicalId;
    private final Object session;

    CaptureIdentity(int generation, int openRequest, Object session, String physicalId,
                    long previewRevision, long shot, int focusVersion) {
        this.generation = generation;
        this.openRequest = openRequest;
        this.session = Objects.requireNonNull(session);
        this.physicalId = physicalId;
        this.previewRevision = previewRevision;
        this.shot = shot;
        this.focusVersion = focusVersion;
    }

    boolean current(int generation, int requestedOpen, int currentOpen, Object session,
                    String physicalId, long previewRevision) {
        return this.generation == generation && openRequest == requestedOpen && openRequest == currentOpen
                && this.session == session && this.previewRevision == previewRevision
                && Objects.equals(this.physicalId, physicalId);
    }

    boolean sameShot(CaptureIdentity other) {
        return other != null && shot == other.shot && current(other.generation, other.openRequest,
                other.openRequest, other.session, other.physicalId, other.previewRevision);
    }

    boolean acceptsResult(CaptureIdentity callback, String resultPhysicalId) {
        return sameShot(callback) && Objects.equals(physicalId, resultPhysicalId);
    }

    // A new tap invalidates UI work without changing a frozen still request.
    boolean acceptsObservation(CaptureIdentity current) {
        return sameShot(current) && focusVersion == current.focusVersion;
    }
}
