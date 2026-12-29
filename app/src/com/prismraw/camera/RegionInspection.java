package com.prismraw.camera;

import android.app.Activity;
import android.app.Dialog;
import android.graphics.*;
import android.net.Uri;
import android.os.Bundle;
import android.view.*;
import android.widget.*;
import java.util.*;
import static com.prismraw.camera.RegionModel.*;

/** A modal inspection surface. Leaving it restores the gallery transform and chrome. */
final class RegionInspection extends Dialog implements RegionReader.Listener {
    private final Activity activity;
    private final RegionReader reader;
    private final ProcessingPolicy policy;
    private final double startX,startY;
    private TextView heading,status,sample,reset;
    private Plane plane;
    private Locator locator;
    private Geometry geometry;

    RegionInspection(Activity a,Uri uri,double u,double v) {
        super(a,android.R.style.Theme_Material_NoActionBar);
        activity=a;startX=u;startY=v;
        policy=Processing.policy(a);
        reader=new RegionReader(a.getContentResolver(),uri,this,policy);
    }
    private int dp(int n){return Ui.dp(activity,n);}
    private TextView label(String text,int size,int color) {
        TextView v=Ui.text(activity,text,size,color);
        v.setGravity(Gravity.CENTER);
        return v;
    }

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        Window window=getWindow();
        window.setStatusBarColor(Color.BLACK);
        window.setNavigationBarColor(Color.BLACK);
        LinearLayout root=Ui.column(activity);
        Ui.insets(activity,root,0);
        root.setBackgroundColor(0xff101217);
        LinearLayout bar=Ui.row(activity);
        bar.addView(Ui.iconButton(activity,"back","返回照片",true,v->dismiss()),dp(48),dp(48));
        heading=label("像素检查",15,Color.WHITE);
        bar.addView(heading,new LinearLayout.LayoutParams(0,-2,1));
        reset=label("1:1",16,0xff9dc9ff);
        reset.setContentDescription("按原始像素大小显示");
        reset.setBackground(Ui.ripple(activity,0xff222a36,12));
        reset.setOnClickListener(v->plane.zoom(1,plane.getWidth()*.5f,plane.getHeight()*.5f));
        bar.addView(reset,dp(56),dp(48));
        bar.setPadding(dp(8),dp(2),dp(8),dp(6));
        root.addView(bar);
        plane=new Plane();
        root.addView(plane,new LinearLayout.LayoutParams(-1,0,1));
        status=label("正在读取原片",13,0xffb5c6da);
        sample=label("",15,0xfff4f7fb);
        // Keep the plane height fixed when the pending value becomes three 16-bit codes.
        sample.setLines(2);
        sample.setAutoSizeTextTypeUniformWithConfiguration(10,15,1,android.util.TypedValue.COMPLEX_UNIT_SP);
        status.setPadding(dp(6),dp(8),dp(6),dp(4));
        sample.setPadding(dp(6),dp(2),dp(6),dp(8));
        root.addView(status,new LinearLayout.LayoutParams(-1,-2));
        LinearLayout info=Ui.row(activity);
        info.setPadding(dp(12),0,dp(12),dp(6));
        locator=new Locator();
        info.addView(locator,dp(64),dp(52));
        info.addView(sample,new LinearLayout.LayoutParams(0,-2,1));
        root.addView(info);
        setContentView(root);
        window.setLayout(-1,-1);
        reader.start();
    }
    @Override protected void onStop(){reader.close();super.onStop();}

    public void opened(Geometry g) {
        geometry=g;
        heading.setText("像素检查\n"+g.w+" × "+g.h+"  ·  方向 "+g.orientation);
        plane.init();
    }
    public void failed(String reason) {
        dismiss();
        if (!activity.isDestroyed()) Toast.makeText(activity,reason,Toast.LENGTH_LONG).show();
    }
    public void changed() {
        Viewport vp=plane.vp;
        if (vp==null) return;
        Geometry g=geometry;
        int x=g.x(plane.u,plane.v),y=g.y(plane.u,plane.v);
        Box tile=g.tile(x,y);
        RegionReader.Patch patch=reader.session.get(tile);
        String zoom=vp.scale==1?"1:1":String.format(Locale.ROOT,"%.2f×",vp.scale);
        String mode=zoom+"  ·  "+g.domain.label(g.bits)+"  ·  "+g.domain.notice;
        if (!mode.contentEquals(status.getText())) status.setText(mode);
        String values="读取中";
        if (patch!=null) {
            int i=x-tile.l,j=y-tile.t;
            values=g.domain==Domain.BAYER ? g.bayer.charAt((y&1)*2+(x&1))+"  "+patch.value(i,j,0)
                    : "R "+patch.value(i,j,0)+"   G "+patch.value(i,j,1)+"   B "+patch.value(i,j,2);
        }
        String text="原图  X "+x+"   Y "+y+"\n"+values;
        if (!text.contentEquals(sample.getText())) sample.setText(text);
        locator.invalidate();
        plane.invalidate();
    }

    /** A fitted outline of the actual upright crop, useful even without a thumbnail. */
    private final class Locator extends View {
        private final Paint pen=new Paint(Paint.ANTI_ALIAS_FLAG);
        private float factor,left,top;
        Locator() {
            super(activity);
            setContentDescription("点击定位原图区域");
            setClickable(true);
        }
        @Override protected void onDraw(Canvas canvas) {
            if (plane.vp==null) return;
            Geometry g=geometry;
            factor=Math.min((getWidth()-dp(6))/(float)g.width,(getHeight()-dp(6))/(float)g.height);
            left=(getWidth()-g.width*factor)/2;top=(getHeight()-g.height*factor)/2;
            pen.setStyle(Paint.Style.STROKE);pen.setStrokeWidth(dp(1));pen.setColor(0xff7c8897);
            canvas.drawRect(left,top,getWidth()-left,getHeight()-top,pen);
            Box box=plane.vp.visible();
            pen.setColor(0xff9dc9ff);
            canvas.drawRect(left+box.l*factor,top+box.t*factor,left+box.r*factor,top+box.b*factor,pen);
            pen.setStyle(Paint.Style.FILL);
            canvas.drawCircle(left+(plane.u+.5f)*factor,top+(plane.v+.5f)*factor,dp(2),pen);
        }
        @Override public boolean onTouchEvent(MotionEvent e) {
            if (e.getActionMasked()==MotionEvent.ACTION_UP && plane.vp!=null && factor>0) {
                Viewport vp=plane.vp;
                plane.vp=Viewport.at(geometry,vp.w,vp.h,(e.getX()-left)/factor,(e.getY()-top)/factor,vp.scale);
                plane.update();
                performClick();
            }
            return true;
        }
        @Override public boolean performClick(){super.performClick();return true;}
    }

    private final class Plane extends View {
        private final Paint ink=new Paint();
        private final Rect dest=new Rect();
        private final Matrix transform=new Matrix();
        private final GestureDetector drag;
        private final ScaleGestureDetector pinch;
        private Viewport vp;
        private int padX,padY,u,v;
        private List<Box> wanted=Collections.emptyList();

        Plane() {
            super(activity);
            setBackgroundColor(Color.BLACK);
            setContentDescription("拖动查看原图，双指缩放，轻点读取像素，双击切换放大");
            ink.setFilterBitmap(false);
            drag=new GestureDetector(activity,new GestureDetector.SimpleOnGestureListener(){
                @Override public boolean onDown(MotionEvent e){return true;}
                @Override public boolean onScroll(MotionEvent a,MotionEvent e,float dx,float dy) {
                    if (vp!=null && e.getPointerCount()==1 && !pinch.isInProgress()) {
                        vp=vp.move(-dx,-dy,vp.w*.5,vp.h*.5,vp.scale);
                        update();
                    }
                    return true;
                }
                @Override public boolean onDoubleTap(MotionEvent e){
                    if (vp!=null) zoom(vp.scale>1?1:4,e.getX(),e.getY());
                    return true;
                }
                @Override public boolean onSingleTapConfirmed(MotionEvent e) {
                    if (vp==null) return true;
                    float sx=e.getX()-padX,sy=e.getY()-padY;
                    if (sx<0 || sy<0 || sx>=vp.w || sy>=vp.h) return true;
                    int i=(int)Math.floor(vp.u(sx)),j=(int)Math.floor(vp.v(sy));
                    if (vp.visible().contains(i,j)) {
                        u=i;v=j;
                        reader.session.request(wanted,geometry.y(u,v));
                        changed();
                    }
                    return true;
                }
            });
            pinch=new ScaleGestureDetector(activity,new ScaleGestureDetector.SimpleOnScaleGestureListener(){
                @Override public boolean onScale(ScaleGestureDetector d) {
                    if (vp!=null) zoom(vp.scale*d.getScaleFactor(),d.getFocusX(),d.getFocusY());
                    return true;
                }
            });
            pinch.setQuickScaleEnabled(false);
        }
        void zoom(double scale,float fx,float fy) {
            if (vp==null) return;
            vp=vp.move(0,0,fx-padX,fy-padY,scale);
            update();
        }
        @Override public boolean onTouchEvent(MotionEvent e){
            pinch.onTouchEvent(e);drag.onTouchEvent(e);return true;
        }
        @Override protected void onSizeChanged(int w,int h,int oldW,int oldH){init();}
        void init() {
            Geometry g=geometry;
            if (g==null || getWidth()<=0 || getHeight()<=0) return;
            boolean portrait=getWidth()<=getHeight();
            int w=Math.min(getWidth(),portrait?policy.shortEdge():policy.longEdge());
            int h=Math.min(getHeight(),portrait?policy.longEdge():policy.shortEdge());
            padX=(getWidth()-w)/2;padY=(getHeight()-h)/2;
            vp=vp==null?Viewport.at(g,w,h,startX*g.width,startY*g.height,1):
                    new Viewport(g,w,h,vp.u(vp.w*.5),vp.v(vp.h*.5),vp.scale);
            transform.setValues(g.matrix());
            update();
        }
        private void update() {
            u=(int)Math.floor(vp.u(vp.w*.5));
            v=(int)Math.floor(vp.v(vp.h*.5));
            wanted=geometry.tiles(vp.visible());
            reader.session.request(wanted,geometry.y(u,v));
            changed();
        }
        @Override protected void onDraw(Canvas c) {
            if (vp==null) return;
            c.save();
            c.translate(padX,padY);
            c.clipRect(0,0,vp.w,vp.h);
            c.save();
            c.translate(vp.left,vp.top);
            c.scale((float)vp.scale,(float)vp.scale);
            c.concat(transform);
            ink.setStyle(Paint.Style.FILL);
            for (Box box:wanted) {
                RegionReader.Patch p=reader.session.get(box);
                dest.set(box.l,box.t,box.r,box.b);
                if (p!=null) c.drawBitmap(p.image,null,dest,ink);
                else {ink.setColor(0xff1c2026);c.drawRect(dest,ink);}
            }
            c.restore();
            float x=(float)(vp.left+(u+.5)*vp.scale),y=(float)(vp.top+(v+.5)*vp.scale);
            int gap=Math.max(dp(4),(int)Math.ceil(vp.scale*.5)),end=gap+dp(10);
            for (int i=0;i<2;i++) {
                ink.setColor(i==0?Color.BLACK:Color.WHITE);
                ink.setStrokeWidth(i==0?dp(3):dp(1));
                c.drawLine(x-end,y,x-gap,y,ink);c.drawLine(x+gap,y,x+end,y,ink);
                c.drawLine(x,y-end,x,y-gap,ink);c.drawLine(x,y+gap,x,y+end,ink);
            }
            c.restore();
        }
    }
}
