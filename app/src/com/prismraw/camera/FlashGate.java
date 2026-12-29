package com.prismraw.camera;

/** The last authorization check and UsbRequest.queue share LOCK with revocation. */
final class FlashGate {
    static final Object LOCK=new Object();
    final long expiry,gap;
    private volatile boolean valid=true;
    private boolean consumed;

    FlashGate(long expiry) { this(expiry,FlashScanPolicy.GAP); }
    FlashGate(long expiry,long gap) { this.expiry=expiry; this.gap=gap; }
    boolean active(long now) { return valid && now<expiry; }
    void cancel() { synchronized (LOCK) { valid=false; } }
    boolean consume(FlashTiming plan,long now,long last) {
        synchronized (LOCK) {
            if (consumed || !active(now) || plan==null || !plan.canSubmit(now)
                    || now-last<gap) return false;
            consumed=true;
            return true;
        }
    }
}
