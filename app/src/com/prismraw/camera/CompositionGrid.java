package com.prismraw.camera;

import android.content.Context;
import android.content.SharedPreferences;
import android.content.res.ColorStateList;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.graphics.drawable.RippleDrawable;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.TextView;

/** Android View/Canvas rendering and persistence wrapper for CompositionFrame. */
final class CompositionGrid {
    private static final String PREF_MODE="gridMode", PREF_LEGACY="grid", BADGE_TAG="grid_badge", LEVEL_DOT_TAG="level_dot";
    private static final int SCRIM_COLOR=0x78000000, BORDER_COLOR=0xccffffff, LINE_COLOR=0x66ffffff;
    private static final int BADGE_BG=0xff29333f, BADGE_STROKE=0xff4d647d, BADGE_TEXT=0xffa6ceff;
    private static final int LEVEL_DOT_COLOR=0xff4ce68a;

    static int load(Context context,View gridView,View button) {
        SharedPreferences prefs=context.getSharedPreferences("preferences",0);
        int mode=CompositionFrame.parse(prefs.getString(PREF_MODE,null),prefs.getBoolean(PREF_LEGACY,true));
        applyButton(button,mode,HudLevel.isEnabled(context));
        if (gridView!=null) gridView.invalidate();
        return mode;
    }

    static int setMode(Context context,View gridView,View button,int mode) {
        context.getSharedPreferences("preferences",0).edit()
                .putString(PREF_MODE,CompositionFrame.key(mode))
                .putBoolean(PREF_LEGACY,mode!=CompositionFrame.OFF)
                .apply();
        applyButton(button,mode,HudLevel.isEnabled(context));
        if (gridView!=null) gridView.invalidate();
        return mode;
    }

    static int cycle(Context context,View gridView,View button,int current) {
        return setMode(context,gridView,button,CompositionFrame.next(current));
    }

    static void applyButton(View button,int mode) {
        if (button==null) return;
        applyButton(button,mode,HudLevel.isEnabled(button.getContext()));
    }

    static void applyButton(View button,int mode,boolean levelEnabled) {
        if (button==null) return;
        Context c=button.getContext();
        String label=CompositionFrame.badge(mode);
        boolean crop=!label.isEmpty();
        boolean active=mode!=CompositionFrame.OFF || levelEnabled;
        button.setSelected(active);
        button.setAlpha(active ? 1.0f : 0.55f);
        String desc=CompositionFrame.contentDescription(mode);
        if (levelEnabled) desc=desc+"\uff0c\u53cc\u8f74\u6c34\u5e73\u4eea\u5df2\u5f00";
        button.setContentDescription(desc);
        if (crop) {
            button.setBackground(new RippleDrawable(
                    ColorStateList.valueOf(0x224966ee),
                    Ui.border(c,BADGE_BG,BADGE_STROKE,Ui.RADIUS),
                    Ui.shape(c,Ui.WHITE,Ui.RADIUS)));
        } else {
            button.setBackground(Ui.ripple(c,Ui.SURFACE,Ui.RADIUS));
        }
        if (!(button instanceof FrameLayout)) return;
        FrameLayout frame=(FrameLayout)button;
        View glyph=frame.getChildCount()>0 ? frame.getChildAt(0) : null;
        TextView badgeView=frame.findViewWithTag(BADGE_TAG);
        if (crop) {
            if (glyph!=null) glyph.setVisibility(View.GONE);
            if (badgeView==null) {
                badgeView=Ui.text(c,label,12,BADGE_TEXT);
                badgeView.setTag(BADGE_TAG);
                badgeView.setTypeface(Typeface.create("sans-serif-medium",Typeface.NORMAL));
                badgeView.setGravity(Gravity.CENTER);
                badgeView.setSingleLine(true);
                badgeView.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);
                frame.addView(badgeView,new FrameLayout.LayoutParams(-1,-1,Gravity.CENTER));
            } else {
                badgeView.setText(label);
                badgeView.setVisibility(View.VISIBLE);
            }
        } else {
            if (glyph!=null) glyph.setVisibility(View.VISIBLE);
            if (badgeView!=null) badgeView.setVisibility(View.GONE);
        }
        View dot=frame.findViewWithTag(LEVEL_DOT_TAG);
        if (levelEnabled) {
            if (dot==null) {
                dot=new View(c);
                dot.setTag(LEVEL_DOT_TAG);
                dot.setBackground(Ui.shape(c,LEVEL_DOT_COLOR,3));
                dot.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);
                int sz=Ui.dp(c,5);
                FrameLayout.LayoutParams dlp=new FrameLayout.LayoutParams(sz,sz,Gravity.TOP|Gravity.END);
                int m=Ui.dp(c,6);
                dlp.setMargins(0,m,m,0);
                frame.addView(dot,dlp);
            } else {
                dot.setVisibility(View.VISIBLE);
            }
        } else if (dot!=null) {
            dot.setVisibility(View.GONE);
        }
    }

    static void draw(Canvas canvas,RectF bounds,int mode,Paint paint,float density) {
        if (mode==CompositionFrame.OFF || bounds==null || bounds.isEmpty()) return;
        float[] c=CompositionFrame.cropBounds(bounds.left,bounds.top,bounds.right,bounds.bottom,mode);
        float cl=c[0], ct=c[1], cr=c[2], cb=c[3];
        float cw=cr-cl, ch=cb-ct;
        if (cw<=1f || ch<=1f) return;

        if (CompositionFrame.aspectRatio(mode)>0f) {
            paint.setStyle(Paint.Style.FILL);
            paint.setColor(SCRIM_COLOR);
            if (ct>bounds.top) canvas.drawRect(bounds.left,bounds.top,bounds.right,ct,paint);
            if (cb<bounds.bottom) canvas.drawRect(bounds.left,cb,bounds.right,bounds.bottom,paint);
            if (cl>bounds.left) canvas.drawRect(bounds.left,ct,cl,cb,paint);
            if (cr<bounds.right) canvas.drawRect(cr,ct,bounds.right,cb,paint);

            float borderStroke=Math.max(1f,density);
            float half=borderStroke*0.5f;
            paint.setStyle(Paint.Style.STROKE);
            paint.setColor(BORDER_COLOR);
            paint.setStrokeWidth(borderStroke);
            canvas.drawRect(cl+half,ct+half,cr-half,cb-half,paint);
        }

        paint.setStyle(Paint.Style.STROKE);
        paint.setColor(LINE_COLOR);
        paint.setStrokeWidth(Math.max(1f,0.75f*density));
        for (int i=1;i<=2;i++) {
            float x=cl+cw*i/3f;
            canvas.drawLine(x,ct,x,cb,paint);
            float y=ct+ch*i/3f;
            canvas.drawLine(cl,y,cr,y,paint);
        }
    }
}
