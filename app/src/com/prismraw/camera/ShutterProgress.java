package com.prismraw.camera;

import android.animation.ValueAnimator;
import android.graphics.*;
import android.graphics.drawable.Drawable;
import android.os.*;
import android.view.View;
import android.view.animation.LinearInterpolator;
import java.lang.ref.WeakReference;

/** One view overlay for the foreground shutter, including asynchronous RAW writes. */
final class ShutterProgress extends Drawable implements Runnable,View.OnAttachStateChangeListener {
    private static volatile WeakReference<ShutterProgress> foreground=new WeakReference<>(null);
    private final MainActivity a;
    private final View button;
    private final Paint paint=new Paint(Paint.ANTI_ALIAS_FLAG);
    private final ValueAnimator spin=ValueAnimator.ofFloat(0,360);
    private final Handler main=new Handler(Looper.getMainLooper());
    private float angle;
    private float fraction=-1;
    private boolean visible;

    ShutterProgress(MainActivity a,View button) {
        this.a=a;
        this.button=button;
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeWidth(Ui.dp(a,3));
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setColor(0xff81caff);
        spin.setDuration(850);
        spin.setRepeatCount(ValueAnimator.INFINITE);
        spin.setInterpolator(new LinearInterpolator());
        spin.addUpdateListener(v->{ angle=(float)v.getAnimatedValue(); invalidateSelf(); });
        button.addOnAttachStateChangeListener(this);
    }

    static void changed() {
        ShutterProgress ring=foreground.get();
        if (ring!=null) ring.main.post(ring);
    }

    @Override public void onViewAttachedToWindow(View v) {
        foreground=new WeakReference<>(this);
        main.post(this);
    }

    @Override public void onViewDetachedFromWindow(View v) {
        if (foreground.get()==this) foreground.clear();
        stop();
    }

    void stop() {
        main.removeCallbacks(this);
        spin.cancel();
        button.getOverlay().remove(this);
        visible=false;
    }

    @Override public void run() {
        main.removeCallbacks(this);
        if (!button.isAttachedToWindow() || !a.resumed) { stop(); return; }
        CameraEngine e=a.engine;
        BurstArm shot=e==null ? null : e.power.burstArm;
        boolean cancelled=shot!=null && shot.state()==BurstArm.State.CANCELLED;
        fraction=shot==null ? -1 : (float)shot.collected()/shot.target;
        boolean busy=Processing.capturing() || SingleDng.rendering() || a.burstBusy() ||
                e!=null && (e.busy || e.n7CapturePending || e.burstWriting || shot!=null);
        if (busy && !cancelled && button.getWidth()>0) {
            setBounds(0,0,button.getWidth(),button.getHeight());
            if (!visible) {
                button.getOverlay().add(this);
                visible=true;
            }
            if (fraction>=0) {
                if (spin.isStarted()) spin.cancel();
                invalidateSelf();
            } else if (!spin.isStarted()) spin.start();
        } else if (visible) stop();
        int refresh=a.power.refreshBurst(busy);
        if (busy || refresh>0) main.postDelayed(this,busy ? 150 : refresh);
    }

    @Override public void draw(Canvas c) {
        float inset=paint.getStrokeWidth();
        float right=getBounds().width()-inset,bottom=getBounds().height()-inset;
        if (fraction>=0) {
            paint.setColor(0xff244c48);
            c.drawOval(inset,inset,right,bottom,paint);
            paint.setColor(0xff60f3bf);
            c.drawArc(inset,inset,right,bottom,-90,360*fraction,false,paint);
        } else {
            paint.setColor(0xff81caff);
            c.drawArc(inset,inset,right,bottom,angle,112,false,paint);
        }
    }
    @Override public void setAlpha(int alpha) { paint.setAlpha(alpha); }
    @Override public void setColorFilter(ColorFilter filter) { paint.setColorFilter(filter); }
    @Override public int getOpacity() { return PixelFormat.TRANSLUCENT; }
}
