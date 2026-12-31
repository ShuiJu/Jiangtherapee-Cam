package com.prismraw.camera;

/** One main-thread gesture. No camera commands, focus locks or delayed shots. */
final class ShutterArm {
    enum Source { SCREEN, FOCUS }
    static final long HOLD_MS=200;
    private Source source;
    private long down;
    private boolean armed;

    boolean begin(Source input,long time) {
        if (source!=null) return false;
        source=input;
        down=time;
        return true;
    }

    boolean hold(long time) {
        if (source==null || armed || time-down<HOLD_MS) return false;
        armed=true;
        return true;
    }

    boolean active(Source input) { return source==input; }
    boolean armed() { return armed; }

    boolean release(Source input) {
        if (source!=input) return false;
        cancel();
        return input==Source.SCREEN;
    }

    boolean camera(int repeats) {
        if (repeats!=0) return false;
        cancel();
        return true;
    }

    void cancel() {
        source=null;
        armed=false;
    }
}
