package com.prismraw.camera;

import android.os.SystemClock;
import android.util.Log;
import android.view.*;
import static com.prismraw.camera.ShutterArm.Source.*;

/** Owns touch/key dispatch. performClick remains the single accessible shutter path. */
final class ShutterInput implements View.OnTouchListener, Runnable {
    private final MainActivity a;
    private final View button;
    final ShutterProgress progress;
    private final ShutterArm gesture=new ShutterArm();
    private CameraEngine engine;
    private CameraPower.Opened owner;
    private BurstArm held;
    private int mode;
    private Object token;
    private long down;
    private boolean confirmed;

    static void bind(MainActivity a,View button) {
        a.power.shutter=new ShutterInput(a,button);
    }

    private ShutterInput(MainActivity activity,View view) {
        a=activity;
        button=view;
        progress=new ShutterProgress(a,view);
        view.setOnTouchListener(this);
    }

    private static void trace(String s) {
        if (Log.isLoggable("Phase10",Log.DEBUG)) Log.d("Phase10","arm="+s);
    }

    static void cancel(MainActivity a) {
        if (a.power!=null && a.power.shutter!=null) a.power.shutter.end(false);
    }

    private boolean available() {
        return button.isEnabled() && a.resumed && a.hasWindowFocus() && a.engine!=null;
    }

    private void begin(ShutterArm.Source source,long time) {
        if (!available() || PowerPanel.blockBurst(a) || !gesture.begin(source,time)) return;
        engine=a.engine;
        mode=a.captureMode;
        owner=engine.power.opened;
        down=time;
        if (source==SCREEN) button.setPressed(true);
        if (owner!=null && (mode==0 || CaptureUiPolicy.burst(mode)) && !engine.power.external)
            button.postDelayed(this,Math.max(0,time+ShutterArm.HOLD_MS-SystemClock.uptimeMillis()));
    }

    private boolean current() {
        return available() && mode==a.captureMode && engine==a.engine && owner==engine.power.opened &&
                (owner==null || owner.request==engine.requestedOpen);
    }

    @Override public void run() {
        if (!current() || engine.power.external) { end(false); return; }
        long time=SystemClock.uptimeMillis();
        if (!gesture.hold(time)) return;
        if (CaptureUiPolicy.burst(mode)) {
            trace("burst source="+(gesture.active(SCREEN) ? "screen" : "focus")+" heldMs="+(time-down));
            // Recheck the normal shutter gate at 200 ms. Never retry a rejected hold on UP.
            button.performClick();
            if (held==null) end(false);
            return;
        }
        token=new Object();
        CameraPower.arm(engine,owner,token);
        button.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK);
        trace("on source="+(gesture.active(SCREEN) ? "screen" : "focus")+" heldMs="+(time-down));
        a.power.highlight(false);
    }

    // Called synchronously only after MainActivity has accepted the N7 press.
    static void accepted(MainActivity a,int count) {
        ShutterInput input=a.power.shutter;
        BurstArm shot=new BurstArm(a.captureMode,count);
        boolean hold=input.gesture.armed();
        shot.begin(hold,SystemClock.elapsedRealtime());
        a.engine.power.burstArm=shot;
        a.power.pendingBurstMode=a.captureMode;
        if (hold) input.held=shot;
    }

    void confirm(Object request,PowerPanel.Target target,boolean focused) {
        if (request!=token || !gesture.armed() || !current() || !a.power.isTarget(target)) return;
        if (focused && !confirmed) {
            confirmed=true;
            button.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK);
            trace("confirmed");
        }
        a.power.highlight(focused);
    }

    private void end(boolean shoot) {
        button.removeCallbacks(this);
        gesture.cancel();
        boolean dispatched=held!=null;
        if (held!=null) {
            BurstArm shot=held;
            held=null;
            boolean cancel=!shoot || !current();
            long now=SystemClock.elapsedRealtime();
            if (cancel ? shot.cancel(now) : shot.commit(now)) {
                CameraPower.resolve(engine,shot,cancel);
                if (cancel) {
                    a.power.pendingBurstMode=0;
                    a.cancelBurst();
                }
            }
            shoot=!cancel;
        }
        if (engine!=null) {
            button.setPressed(false);
            if (token!=null) {
                CameraPower.disarm(engine,token);
                token=null;
                confirmed=false;
                a.power.unhighlight();
            }
            trace((shoot ? "shoot" : "cancel")+" heldMs="+(SystemClock.uptimeMillis()-down));
            engine=null;
            owner=null;
        }
        if (!dispatched && shoot && available()) button.performClick();
    }

    private void release(ShutterArm.Source source,boolean cancelled) {
        if (!gesture.active(source)) return;
        boolean shoot=gesture.release(source);
        end(shoot && !cancelled && current());
    }

    @Override public boolean onTouch(View v,MotionEvent event) {
        final float x=event.getX(),y=event.getY();
        boolean inside=x>=0 && x<v.getWidth() && y>=0 && y<v.getHeight();
        switch (event.getActionMasked()) {
            case MotionEvent.ACTION_DOWN:
                if (inside) begin(SCREEN,event.getEventTime());
                break;
            case MotionEvent.ACTION_MOVE:
                if (inside) break;
                // Fall through. A cancelled gesture cannot re-enter on a later move.
            case MotionEvent.ACTION_POINTER_DOWN:
            case MotionEvent.ACTION_CANCEL:
                release(SCREEN,true);
                break;
            case MotionEvent.ACTION_UP:
                release(SCREEN,!inside);
                break;
        }
        return true;
    }

    static boolean key(MainActivity a,int code,KeyEvent event) {
        if (a.power==null || a.power.shutter==null ||
                code!=KeyEvent.KEYCODE_FOCUS && code!=KeyEvent.KEYCODE_CAMERA) return false;
        ShutterInput input=a.power.shutter;
        if (event.getAction()==KeyEvent.ACTION_DOWN) {
            if (code==KeyEvent.KEYCODE_CAMERA) {
                if (input.gesture.camera(event.getRepeatCount())) input.end(!event.isCanceled());
            } else if (event.getRepeatCount()==0) input.begin(FOCUS,event.getEventTime());
        } else if (code==KeyEvent.KEYCODE_FOCUS) input.release(FOCUS,true);
        return true;
    }
}
