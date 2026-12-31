package com.prismraw.camera;

import android.app.Activity;
import android.content.*;
import android.content.res.ColorStateList;
import android.graphics.*;
import android.graphics.drawable.*;
import android.os.Build;
import android.view.*;
import android.widget.*;

/** Original native visual system; no external artwork or competitor components. */
final class Ui {
    static final int PAPER=0xfff5f3ee,WHITE=0xffffffff,INK=0xff192125,SECONDARY=0xff69716f,LINE=0xffdfe1da,BLUE=0xffb52b2b,PALE=0xfff0e7e3;
    static final int DARK=0xff111111,SURFACE=0xff242424,FOREGROUND=0xfff3f4ef,DIM=0xffa6a39e;
    static final int RADIUS=10;
    static boolean night(Context c) {
        return (c.getResources().getConfiguration().uiMode & android.content.res.Configuration.UI_MODE_NIGHT_MASK)
                ==android.content.res.Configuration.UI_MODE_NIGHT_YES;
    }
    static ThemePalette palette(Context c) { return ThemePalette.of(night(c)); }
    static int alertTheme(Context c) {
        return night(c) ? android.R.style.Theme_Material_Dialog_Alert : android.R.style.Theme_Material_Light_Dialog_Alert;
    }
    static ColorStateList checked(int on,int off) {
        return new ColorStateList(new int[][]{{android.R.attr.state_checked},{}},new int[]{on,off});
    }
    static void tint(Switch sw) {
        ThemePalette p=palette(sw.getContext());
        sw.setTextColor(p.ink);
        sw.setThumbTintList(checked(p.accent,p.secondary));
        sw.setTrackTintList(checked((p.accent & 0xffffff)|0x66000000,p.divider));
    }
    // Workspace smali passes the original light tokens to the shared view factories.
    private static int workspaceInk(Context c,int color) {
        if (!(c instanceof WorkspaceActivity)) return color;
        ThemePalette p=palette(c);
        if (color==INK) return p.ink;
        if (color==SECONDARY) return p.secondary;
        if (color==BLUE) return p.accent;
        return color;
    }
    static int dp(Context c,float n){return Math.round(n*c.getResources().getDisplayMetrics().density);}
    static GradientDrawable shape(Context c,int color,int radius){GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(dp(c,radius));return d;}
    static GradientDrawable border(Context c,int color,int stroke,int radius){GradientDrawable d=shape(c,color,radius);d.setStroke(dp(c,1),stroke);return d;}
    static Drawable ripple(Context c,int color,int radius){return new RippleDrawable(ColorStateList.valueOf(0x224966ee),shape(c,color,radius),shape(c,WHITE,radius));}
    static TextView text(Context c,String value,int size,int color){TextView t=new TextView(c);t.setText(value);t.setTextSize(size);t.setTextColor(workspaceInk(c,color));t.setFontFeatureSettings("tnum");t.setGravity(Gravity.CENTER_VERTICAL);t.setIncludeFontPadding(false);t.setLineSpacing(dp(c,3),1);return t;}
    static TextView title(Context c,String value,int size,int color){TextView t=text(c,value,size,color);t.setTypeface(Typeface.create("sans-serif-medium",Typeface.NORMAL));return t;}
    static TextView overline(Context c,String s,int color){TextView t=text(c,s,10,color);t.setLetterSpacing(.17f);return t;}
    static LinearLayout column(Context c){LinearLayout v=new LinearLayout(c);v.setOrientation(LinearLayout.VERTICAL);return v;}
    static LinearLayout row(Context c){LinearLayout v=new LinearLayout(c);v.setGravity(Gravity.CENTER_VERTICAL);return v;}
    static void gap(LinearLayout v,int h){v.addView(new View(v.getContext()),new LinearLayout.LayoutParams(1,dp(v.getContext(),h)));}
    static void line(LinearLayout v,int color){View x=new View(v.getContext());x.setBackgroundColor(color);v.addView(x,new LinearLayout.LayoutParams(-1,dp(v.getContext(),1)));}
    static Button button(Context c,String label,boolean primary,boolean dark,View.OnClickListener action){Button b=new Button(c);b.setStateListAnimator(null);b.setElevation(0);b.setText(label);b.setTextSize(14);b.setAllCaps(false);b.setTypeface(Typeface.create("sans-serif-medium",0));b.setTextColor(primary?WHITE:dark?FOREGROUND:INK);b.setMinWidth(0);b.setMinimumWidth(0);b.setMinHeight(dp(c,48));b.setMinimumHeight(dp(c,48));b.setPadding(dp(c,16),dp(c,10),dp(c,16),dp(c,10));b.setBackground(ripple(c,primary?BLUE:dark?SURFACE:WHITE,RADIUS));if (c instanceof WorkspaceActivity) {
            ThemePalette p=palette(c);
            b.setTextColor(primary?p.onAccent:p.ink);
            b.setBackground(ripple(c,primary?p.accent:p.card,RADIUS));
        }
        b.setOnClickListener(action);return b;}
    static View iconButton(Context c,String icon,String description,boolean dark,View.OnClickListener click){FrameLayout v=new FrameLayout(c);v.setContentDescription(description);v.setFocusable(true);ThemePalette p=c instanceof WorkspaceActivity ? palette(c) : null;
        v.setBackground(ripple(c,p!=null?p.card:dark?SURFACE:WHITE,RADIUS));
        Glyph g=new Glyph(c,icon,p!=null?p.ink:dark?FOREGROUND:INK);FrameLayout.LayoutParams lp=new FrameLayout.LayoutParams(dp(c,22),dp(c,22),Gravity.CENTER);v.addView(g,lp);v.setOnClickListener(click);return v;}
    static LinearLayout card(Context c){LinearLayout v=column(c);v.setPadding(dp(c,20),dp(c,20),dp(c,20),dp(c,20));v.setBackground(shape(c,c instanceof WorkspaceActivity?palette(c).card:WHITE,24));return v;}
    static void window(Activity a,boolean dark){WindowManager.LayoutParams attributes=a.getWindow().getAttributes();attributes.preferredRefreshRate=60;a.getWindow().setAttributes(attributes);int bg=a instanceof WorkspaceActivity ? palette(a).background : dark ? DARK : PAPER;
        a.getWindow().setStatusBarColor(bg);a.getWindow().setNavigationBarColor(bg);a.getWindow().getDecorView().setSystemUiVisibility(dark?0:View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR|View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR);}
    static void insets(Activity a,View root,int horizontal){root.setPadding(dp(a,horizontal),dp(a,8),dp(a,horizontal),0);root.setOnApplyWindowInsetsListener((v,i)->{if(Build.VERSION.SDK_INT>=35){Insets s=i.getInsets(WindowInsets.Type.systemBars());v.setPadding(dp(a,horizontal)+s.left,s.top+dp(a,8),dp(a,horizontal)+s.right,s.bottom);}return i;});}
    static LinearLayout nav(Activity a,String current,boolean dark){ThemePalette palette=a instanceof WorkspaceActivity ? palette(a) : null;
        int bg=palette!=null?palette.background:dark?DARK:PAPER;
        int selected=palette!=null?palette.pale:dark?SURFACE:PALE;
        int ink=palette!=null?palette.accent:dark?0xffe16d63:BLUE;
        int muted=palette!=null?palette.secondary:dark?DIM:SECONDARY;
        LinearLayout nav=row(a);nav.setPadding(dp(a,8),dp(a,6),dp(a,8),dp(a,8));nav.setBackgroundColor(bg);String[] ids={"camera","library","services","account"},labels={"拍摄","照片","服务","我的"},icons={"camera","library","spark","user"};for(int i=0;i<ids.length;i++){final String id=ids[i];boolean active=current.equals(id);LinearLayout cell=column(a);cell.setGravity(Gravity.CENTER);cell.setBackground(ripple(a,active?selected:bg,RADIUS));cell.setFocusable(true);cell.setContentDescription(labels[i]);cell.setTag("nav_"+id);cell.setSelected(active);Glyph g=new Glyph(a,icons[i],active?ink:muted);cell.addView(g,new LinearLayout.LayoutParams(dp(a,22),dp(a,22)));TextView t=text(a,labels[i],10,active?(palette==null&&dark?FOREGROUND:ink):muted);t.setGravity(Gravity.CENTER);LinearLayout.LayoutParams tl=new LinearLayout.LayoutParams(-1,dp(a,20));tl.topMargin=dp(a,3);cell.addView(t,tl);LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,dp(a,58),1);lp.setMargins(dp(a,3),0,dp(a,3),0);nav.addView(cell,lp);cell.setOnClickListener(v->{if(current.equals(id))return;if(a instanceof WorkspaceActivity&&!id.equals("camera"))((WorkspaceActivity)a).showPage(id,true);else navigate(a,id);});}return nav;}
    static void navigate(Activity a,String page){if(page.equals("camera")){Intent i=new Intent(a,MainActivity.class);i.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP|Intent.FLAG_ACTIVITY_SINGLE_TOP);a.startActivity(i);if(!(a instanceof MainActivity))a.finish();}else if(page.equals("library")){a.startActivity(new Intent(a,GalleryActivity.class));}else{Intent i=new Intent(a,WorkspaceActivity.class);i.putExtra("page",page);a.startActivity(i);}}
    static void unavailable(Activity a,String title,String message){new android.app.AlertDialog.Builder(a,alertTheme(a)).setTitle(title).setMessage(message).setPositiveButton("知道了",null).show();}
    static final class Glyph extends View {
        final String kind;final Paint p=new Paint(3);final int color;
        Glyph(Context c,String k,int color){super(c);kind=k;this.color=workspaceInk(c,color);setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);}
        protected void onDraw(Canvas c){super.onDraw(c);c.save();c.scale(getWidth()/24f,getHeight()/24f);p.setColor(color);p.setStyle(Paint.Style.STROKE);p.setStrokeWidth(1.6f);p.setStrokeCap(Paint.Cap.ROUND);p.setStrokeJoin(Paint.Join.ROUND);Path path=new Path();
            switch(kind){
            case "camera":c.drawRoundRect(2,5,22,21,4,4,p);c.drawCircle(12,13,4,p);c.drawLine(8,3,16,3,p);break;
            case "library":c.drawRoundRect(4,3,21,20,3,3,p);c.drawLine(1,8,1,23,p);c.drawLine(1,23,16,23,p);path.moveTo(7,16);path.lineTo(11,12);path.lineTo(14,15);path.lineTo(18,11);c.drawPath(path,p);c.drawCircle(10,8,1,p);break;
            case "spark":path.moveTo(12,2);path.lineTo(15,9);path.lineTo(22,12);path.lineTo(15,15);path.lineTo(12,22);path.lineTo(9,15);path.lineTo(2,12);path.lineTo(9,9);path.close();c.drawPath(path,p);break;
            case "user":c.drawCircle(12,7,4,p);c.drawArc(4,13,20,29,180,180,false,p);break;
            case "back":path.moveTo(15,5);path.lineTo(8,12);path.lineTo(15,19);c.drawPath(path,p);break;
            case "arrow":c.drawLine(4,12,20,12,p);path.moveTo(14,6);path.lineTo(20,12);path.lineTo(14,18);c.drawPath(path,p);break;
            case "chevron":path.moveTo(9,6);path.lineTo(15,12);path.lineTo(9,18);c.drawPath(path,p);break;
            case "more":p.setStyle(Paint.Style.FILL);for(int x=5;x<=19;x+=7)c.drawCircle(x,12,1.5f,p);break;
            case "settings":
                for (int i=0;i<8;i++) {
                    double angle=i*Math.PI/4;
                    for (int edge=0;edge<4;edge++) {
                        double theta=angle+(edge==0?-.24:edge==1?-.15:edge==2?.15:.24);
                        float radius=edge==1||edge==2 ? 10.1f : 7.9f;
                        float x=12+radius*(float)Math.cos(theta),y=12+radius*(float)Math.sin(theta);
                        if (i==0 && edge==0) path.moveTo(x,y); else path.lineTo(x,y);
                    }
                }
                path.close();
                c.drawPath(path,p);
                c.drawCircle(12,12,3.2f,p);
                break;
            case "grid":c.drawRoundRect(3,3,21,21,2,2,p);c.drawLine(9,3,9,21,p);c.drawLine(15,3,15,21,p);c.drawLine(3,9,21,9,p);c.drawLine(3,15,21,15,p);break;
            case "level":c.drawLine(3,12,8,12,p);c.drawLine(16,12,21,12,p);path.moveTo(8,12);path.lineTo(12,16);path.lineTo(16,12);c.drawPath(path,p);c.drawCircle(12,12,1.2f,p);break;
            case "clock":c.drawCircle(12,12,9,p);c.drawLine(12,6,12,12,p);c.drawLine(12,12,16,14,p);break;
            case "shield":path.moveTo(12,2);path.lineTo(21,6);path.lineTo(20,14);path.quadTo(18,20,12,23);path.quadTo(6,20,4,14);path.lineTo(3,6);path.close();c.drawPath(path,p);path.reset();path.moveTo(8,12);path.lineTo(11,15);path.lineTo(16,9);c.drawPath(path,p);break;
            case "star":for(int i=0;i<10;i++){double angle=-Math.PI/2+i*Math.PI/5;float r=i%2==0?10:4.5f,x=12+(float)Math.cos(angle)*r,y=12+(float)Math.sin(angle)*r;if(i==0)path.moveTo(x,y);else path.lineTo(x,y);}path.close();c.drawPath(path,p);break;
            case "file":c.drawRoundRect(5,2,19,22,2,2,p);c.drawLine(8,8,16,8,p);c.drawLine(8,12,16,12,p);c.drawLine(8,16,13,16,p);break;
            case "help":c.drawCircle(12,12,10,p);c.drawArc(8,5,16,13,180,270,false,p);c.drawPoint(12,18,p);break;
            case "check":path.moveTo(4,12);path.lineTo(9,17);path.lineTo(20,6);c.drawPath(path,p);break;
            case "sort":c.drawLine(6,3,6,21,p);path.moveTo(2,7);path.lineTo(6,3);path.lineTo(10,7);c.drawPath(path,p);c.drawLine(18,3,18,21,p);path.reset();path.moveTo(14,17);path.lineTo(18,21);path.lineTo(22,17);c.drawPath(path,p);break;
            default:c.drawCircle(12,12,9,p);c.drawCircle(12,12,3,p);
            }c.restore();}
    }
    /** Original non-photographic framing motif, never presented as a photo preview. */
    static final class Mark extends View {
        final Paint p=new Paint(3);final boolean dark;
        Mark(Context c,boolean dark){super(c);this.dark=dark;setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);}
        protected void onDraw(Canvas c){
            android.graphics.drawable.Drawable logo=getContext().getDrawable(getResources().getIdentifier("jcam_icon","drawable",getContext().getPackageName()));
            int size=(int)(Math.min(getWidth(),getHeight())*.72),x=(getWidth()-size)/2,y=(getHeight()-size)/2;
            logo.setBounds(x,y,x+size,y+size);logo.draw(c);
        }
    }
}
