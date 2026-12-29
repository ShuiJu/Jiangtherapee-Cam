package com.prismraw.camera;

/** Worker-owned AF-S / LED interlock. Only results from the replacement OFF request count. */
final class PhoneAssist {
    static final String PREF="flashAssistAf";
    static final int TIMEOUT_MS=3000;
    private enum State { SKIP, FOCUS, DRAIN, READY, CANCELLED }
    private State state;
    private float distance=Float.NaN;
    private int darkFrames;

    PhoneAssist(boolean sync,boolean manual,boolean flash,boolean autoFocus) {
        state=sync && !manual && flash && autoFocus ? State.FOCUS : State.SKIP;
    }

    boolean focusing() { return state==State.FOCUS; }
    boolean permitsBurst() { return state==State.SKIP || state==State.READY; }
    void observe(Float value) {
        if (focusing() && value!=null && Float.isFinite(value) && value>=0) distance=value;
    }
    float finish() {
        if (focusing()) state=State.DRAIN;
        return distance;
    }
    boolean offFrame(boolean off,boolean inactive) {
        if (state==State.SKIP || state==State.READY) return true;
        if (state!=State.DRAIN) return false;
        darkFrames=off && inactive ? darkFrames+1 : 0;
        if (darkFrames>=2) state=State.READY;
        return permitsBurst();
    }
    static float clampFocus(float d,float maxDiopters) {
        if (!Float.isFinite(d) || d<=0f) return 0f;
        return maxDiopters>0f && d>maxDiopters ? maxDiopters : d;
    }

    // Keeping CONTROL_AF_MODE_AUTO + IDLE preserves locked close-up focus travel
    // beyond HAL-declared LENS_INFO_MINIMUM_FOCUS_DISTANCE without manual-focus EINVAL.
    static boolean holdAfLock(boolean sync,boolean manualFocus,boolean autoFocus,boolean assisted,
                              float distance,float maxDiopters) {
        return sync && !manualFocus && autoFocus &&
                (assisted || (maxDiopters>0f && Float.isFinite(distance) && distance>maxDiopters));
    }

    boolean cancel() {
        boolean cleanup=state==State.FOCUS || state==State.DRAIN;
        state=State.CANCELLED;
        return cleanup;
    }
}
