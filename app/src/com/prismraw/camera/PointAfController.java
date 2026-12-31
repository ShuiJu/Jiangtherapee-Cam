package com.prismraw.camera;

/** Confined to the camera worker. Each tap is also the identity of its preview requests. */
final class PointAfController {
    enum Mode { OFF, CONTINUOUS_PICTURE, CONTINUOUS_VIDEO, AUTO }
    enum State { IDLE, SEARCHING, FOCUSED, UNFOCUSED }
    enum Event { SCANNING, PASSIVE_FOCUSED, PASSIVE_UNFOCUSED, FOCUSED_LOCKED, NOT_FOCUSED_LOCKED }

    static Mode chooseMode(int maxRegions, boolean regionKey, boolean modeKey, boolean triggerKey,
                           boolean picture, boolean video, boolean auto) {
        if (maxRegions < 1 || !regionKey || !modeKey) return Mode.OFF;
        if (picture) return Mode.CONTINUOUS_PICTURE;
        if (video) return Mode.CONTINUOUS_VIDEO;
        return auto && triggerKey ? Mode.AUTO : Mode.OFF;
    }

    static final class Region {
        final int left, top, size;

        private Region(int left, int top, int size) {
            this.left = left;
            this.top = top;
            this.size = size;
        }

        // The UI has already undone preview rotation and mirroring. Account for
        // the center crop between the sensor crop region and preview stream.
        static Region fromTap(int left, int top, int right, int bottom,
                              float x, float y, float previewAspect) {
            return fromTap(left,top,right,bottom,x,y,previewAspect,.12f);
        }

        static Region centered(int left,int top,int right,int bottom,float aspect,float fraction) {
            return fromTap(left,top,right,bottom,.5f,.5f,aspect,fraction);
        }

        static Region fromTap(int left,int top,int right,int bottom,
                              float x,float y,float previewAspect,float fraction) {
            if (!(fraction>0 && fraction<=1) || left < 0 || top < 0 || right <= left || bottom <= top
                    || !(x >= 0 && x <= 1 && y >= 0 && y <= 1)
                    || !Float.isFinite(previewAspect) || previewAspect <= 0)
                throw new IllegalArgumentException("Invalid AF crop or tap coordinates");
            double w = right - left, h = bottom - top;
            double visibleW = Math.min(w, h * previewAspect);
            double visibleH = Math.min(h, w / previewAspect);
            int size = Math.max(1, (int) Math.round(Math.min(visibleW, visibleH) * (double)fraction));
            int dx = (int) Math.round((w - size) / 2 + (x - .5) * visibleW);
            int dy = (int) Math.round((h - size) / 2 + (y - .5) * visibleH);
            return new Region(left + Math.max(0, Math.min(right - left - size, dx)),
                    top + Math.max(0, Math.min(bottom - top - size, dy)), size);
        }
    }

    static final class Selection {
        final Object owner;
        final long generation;
        final Region region;
        final Mode mode;

        private Selection(Object owner, long generation, Region region, Mode mode) {
            this.owner = owner;
            this.generation = generation;
            this.region = region;
            this.mode = mode;
        }

        boolean continuous() { return mode != Mode.AUTO; }
    }

    /** Immutable for the entire probe sequence and burst. Never apply to repeating requests. */
    static final class Capture {
        final Selection selection;
        final Float fixedDiopters;

        private Capture(Selection selection, Float fixedDiopters) {
            this.selection = selection;
            this.fixedDiopters = fixedDiopters;
        }
    }

    private Selection current;
    private long lastFrame;
    private Float converged;
    private State state = State.IDLE;

    Selection select(Object owner, long generation, Region region, Mode mode, long firstFrame) {
        clear();
        if (mode == Mode.OFF) return null;
        if (owner == null || region == null || mode == null || firstFrame < 0)
            throw new IllegalArgumentException("Invalid point AF request");
        current = new Selection(owner, generation, region, mode);
        lastFrame = firstFrame - 1;
        state = State.SEARCHING;
        return current;
    }

    Selection selection() { return current; }
    State state() { return state; }

    boolean observe(Object owner, long generation, Selection tag, long frame,
                    Event event, boolean moving, Float diopters) {
        if (current == null || current != tag || owner != tag.owner
                || generation != tag.generation || frame <= lastFrame) return false;
        if (!tag.continuous() && state != State.SEARCHING) return false;
        lastFrame = frame;
        boolean focused = event == (tag.continuous() ? Event.PASSIVE_FOCUSED : Event.FOCUSED_LOCKED);
        boolean failed = event == (tag.continuous() ? Event.PASSIVE_UNFOCUSED : Event.NOT_FOCUSED_LOCKED);
        state = moving ? State.SEARCHING : focused ? State.FOCUSED
                : failed ? State.UNFOCUSED : State.SEARCHING;
        converged = state == State.FOCUSED && diopters != null && Float.isFinite(diopters)
                && diopters >= 0 ? diopters : null;
        return true;
    }

    boolean timeout(Selection tag) {
        if (current != tag || state != State.SEARCHING) return false;
        state = State.UNFOCUSED;
        converged = null;
        return true;
    }

    // A single shutter follows the live point even while scanning. Keep AF-C and
    // its region on the still request, without pinning a stale focus distance.
    Capture tracking() {
        return current!=null && current.continuous() ? new Capture(current,null) : null;
    }

    Capture snapshot(boolean canSetDistance) {
        if (state == State.SEARCHING) throw new IllegalStateException("Point AF still settling");
        // AUTO already owns a hardware lock. Do not restart it or replace it with a stale distance.
        return current == null ? null : new Capture(current,
                current.continuous() && canSetDistance ? converged : null);
    }

    void clear() {
        current = null;
        converged = null;
        state = State.IDLE;
    }
}
