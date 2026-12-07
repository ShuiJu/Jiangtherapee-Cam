package com.prismraw.camera;

import android.app.Activity;
import android.app.Dialog;
import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.view.Gravity;
import android.view.View;
import android.view.Window;
import android.widget.*;

/** Single-shot rendering choices. Film stock indices match saved darkroom recipes. */
final class CaptureStyles {
    static final int NONE = 0, FILM = 1, GREEN_MONO = 2, DAYLIGHT = 6, LOW_LIGHT = 7, JTL = 9;

    static boolean supported(int style) {
        return style == NONE || style == FILM || style == GREEN_MONO || style == DAYLIGHT
            || style == LOW_LIGHT || style == JTL;
    }

    static String instantPreset(int style) {
        if (style == DAYLIGHT) return "high";
        if (style == LOW_LIGHT) return "low";
        return null;
    }

    static String jtlProfile(Activity activity) {
        return activity.getSharedPreferences("processing", 0).getString("jtlLook", "vivid");
    }

    static final class Shot {
        final int style, stock;
        final String jtlProfile;

        Shot(int style, int stock, String jtlProfile) {
            this.style = style;
            this.stock = stock;
            this.jtlProfile = jtlProfile;
        }

        EditRecipe jpegRecipe() {
            EditRecipe recipe = new EditRecipe();
            if (style == FILM) {
                recipe.mode = 3;
                recipe.filmStock = stock;
            } else if (style == GREEN_MONO) {
                recipe.mode = 2;
            }
            return recipe;
        }
    }

    interface Selection { void apply(int mode, int stock); }

    static void show(Activity activity, int mode, int stock, Selection selection) {
        Dialog dialog = new Dialog(activity, android.R.style.Theme_Material_Dialog_NoActionBar);
        LinearLayout sheet = Ui.column(activity);
        int pad = Ui.dp(activity, 18);
        sheet.setPadding(pad, Ui.dp(activity, 12), pad, pad);
        sheet.setBackground(Ui.shape(activity, 0xff20211f, 24));
        View grip = new View(activity);
        grip.setBackground(Ui.shape(activity, 0xff777671, 2));
        LinearLayout.LayoutParams gripSize = new LinearLayout.LayoutParams(Ui.dp(activity, 36), Ui.dp(activity, 3));
        gripSize.gravity = Gravity.CENTER_HORIZONTAL;
        sheet.addView(grip, gripSize);
        LinearLayout header = Ui.row(activity);
        header.addView(Ui.title(activity, "滤镜库", 22, Ui.FOREGROUND), new LinearLayout.LayoutParams(0,-2,1));
        header.addView(Ui.button(activity,"收起",false,true,v -> dialog.dismiss()));
        sheet.addView(header,new LinearLayout.LayoutParams(-1,Ui.dp(activity,64)));
        sheet.addView(Ui.text(activity,"用于单帧照片",12,Ui.DIM));
        Ui.gap(sheet,8);
        Button none=Ui.button(activity,"无滤镜"+(mode==0?"  ✓":""),mode==0,true,v->{selection.apply(0,stock);dialog.dismiss();});none.setContentDescription("无滤镜");sheet.addView(none,new LinearLayout.LayoutParams(-1,Ui.dp(activity,48)));Ui.gap(sheet,14);
        sheet.addView(Ui.title(activity,"一瞬",16,Ui.FOREGROUND));Ui.gap(sheet,8);
        LinearLayout instant=Ui.row(activity);
        MainActivity camera=activity instanceof MainActivity?(MainActivity)activity:null;
        android.graphics.Bitmap snapshot=camera==null?null:camera.filterPreviewFrame();
        android.content.SharedPreferences processing=activity.getSharedPreferences("processing",0);
        boolean locked=processing.getBoolean("instant5000K",true);
        ImageView[] instantImages=new ImageView[2];
        for(int i=0;i<2;i++){
            int style=i==0?DAYLIGHT:LOW_LIGHT;
            String preset=instantPreset(style);
            String name=i==0?"日光":"低光";
            boolean chosen=mode==style;
            LinearLayout card=Ui.column(activity);
            int inset=Ui.dp(activity,3);
            card.setPadding(inset,inset,inset,inset);
            card.setBackground(Ui.ripple(activity,chosen?0xff554640:0xff303030,12));
            if(snapshot!=null){
                ImageView image=new ImageView(activity);
                image.setScaleType(ImageView.ScaleType.CENTER_CROP);
                image.setImageBitmap(snapshot);
                InstantPreview.apply(image,preset,!locked);
                instantImages[i]=image;
                card.addView(image,new LinearLayout.LayoutParams(-1,Ui.dp(activity,98)));
            }
            TextView label=Ui.text(activity,name+(chosen?"  ✓":""),16,Ui.FOREGROUND);
            label.setGravity(Gravity.CENTER);
            card.addView(label,new LinearLayout.LayoutParams(-1,Ui.dp(activity,42)));
            card.setContentDescription("一瞬"+name+"近似预览");
            card.setTag("camera_instant_"+preset);
            card.setSelected(chosen);
            card.setOnClickListener(v->{selection.apply(style,stock);dialog.dismiss();});
            LinearLayout.LayoutParams size=new LinearLayout.LayoutParams(0,-2,1);
            if(i==1)size.leftMargin=Ui.dp(activity,8);
            instant.addView(card,size);
        }
        sheet.addView(instant);
        Ui.gap(sheet,6);
        sheet.addView(Ui.text(activity,"取景为近似预览，拍摄后生成完整一瞬成片。",12,Ui.DIM));
        Ui.gap(sheet,6);
        Switch kelvin=new Switch(activity);
        kelvin.setText("一瞬锁定 5000K");
        kelvin.setTextColor(Ui.FOREGROUND);
        kelvin.setContentDescription("一瞬锁定5000K");
        kelvin.setChecked(locked);
        kelvin.setOnCheckedChangeListener((v,on)->{
            processing.edit().putBoolean("instant5000K",on).apply();
            if(camera!=null)camera.refreshInstantWhiteBalance();
            InstantPreview.apply(instantImages[0],"high",!on);
            InstantPreview.apply(instantImages[1],"low",!on);
        });
        sheet.addView(kelvin,new LinearLayout.LayoutParams(-1,Ui.dp(activity,46)));
        Ui.gap(sheet,20);
        sheet.addView(Ui.title(activity,"JTL",16,Ui.FOREGROUND));Ui.gap(sheet,8);
        LinearLayout jtl=Ui.row(activity);String look=activity.getSharedPreferences("processing",0).getString("jtlLook","vivid");
        for(int i=0;i<2;i++){final String profile=i==0?"vivid":"classic";boolean chosen=mode==9&&profile.equals(look);Button key=Ui.button(activity,(i==0?"生动":"经典")+(chosen?"  ✓":""),chosen,true,v->{activity.getSharedPreferences("processing",0).edit().putString("jtlLook",profile).apply();selection.apply(9,stock);dialog.dismiss();});key.setTag("camera_jtl_"+profile);LinearLayout.LayoutParams size=new LinearLayout.LayoutParams(0,Ui.dp(activity,50),1);if(i==1)size.leftMargin=Ui.dp(activity,8);jtl.addView(key,size);}sheet.addView(jtl);Ui.gap(sheet,18);
        sheet.addView(Ui.text(activity,"JTL 保留原始 DNG，在图库点击“开始JTL显影”。",12,Ui.DIM));Ui.gap(sheet,18);
        LinearLayout styles = Ui.row(activity);
        for (int index : new int[]{2}) {
            boolean chosen = mode == index;
            String label = index == 0 ? "原色" : "绿色黑白";
            Button key = Ui.button(activity, label + (chosen ? "  ✓" : ""), false, true,
                v -> { selection.apply(index,stock); dialog.dismiss(); });
            key.setSelected(chosen);
            key.setTag("capture_mode_"+index);
            key.setBackground(Ui.ripple(activity,chosen?0xff454440:0xff2d2e2b,14));
            LinearLayout.LayoutParams size = new LinearLayout.LayoutParams(0,Ui.dp(activity,50),1);
            if(index == 2) size.leftMargin=Ui.dp(activity,8);
            styles.addView(key,size);
        }
        sheet.addView(styles);
        Ui.gap(sheet,22);
        sheet.addView(Ui.title(activity,"光谱胶片",16,Ui.FOREGROUND));
        Ui.gap(sheet,10);
        HorizontalScrollView scroll = new HorizontalScrollView(activity);
        scroll.setHorizontalScrollBarEnabled(false);
        LinearLayout films = Ui.row(activity);
        for (int i=0;i<FilmStocks.NAMES.length;i++) {
            final int index=i;
            boolean chosen=mode==1 && i==stock;
            int ink=FilmStocks.COLORS[i];
            LinearLayout card=Ui.column(activity);
            card.setTag("stock_choice_"+i);
            card.setFocusable(true);
            card.setSelected(chosen);
            card.setContentDescription(FilmStocks.NAMES[i]+(chosen?"，已选中":""));
            card.setBackground(Ui.ripple(activity,chosen?0xff46433b:0xff30312d,12));
            int inset=Ui.dp(activity,12);
            card.setPadding(inset,inset,inset,inset);
            LinearLayout band=Ui.row(activity);
            band.addView(Ui.overline(activity,FilmStocks.MAKERS[i].toUpperCase(java.util.Locale.ROOT),ink),new LinearLayout.LayoutParams(0,-2,1));
            if(chosen) band.addView(Ui.text(activity,"✓",14,ink));
            card.addView(band);
            card.addView(new View(activity),new LinearLayout.LayoutParams(1,0,1));
            card.addView(Ui.title(activity,FilmStocks.NAMES[i],18,Ui.FOREGROUND));
            Ui.gap(card,8);
            Ui.line(card,ink);
            card.setOnClickListener(v->{selection.apply(1,index);dialog.dismiss();});
            LinearLayout.LayoutParams size=new LinearLayout.LayoutParams(Ui.dp(activity,132),Ui.dp(activity,90));
            if(i>0)size.leftMargin=Ui.dp(activity,8);
            films.addView(card,size);
        }
        scroll.addView(films);
        sheet.addView(scroll);
        if(mode==1)scroll.post(()->scroll.scrollTo(Math.max(0,films.getChildAt(stock).getLeft()-(scroll.getWidth()-films.getChildAt(stock).getWidth())/2),0));
        ScrollView vertical=new ScrollView(activity);
        vertical.addView(sheet);
        dialog.setContentView(vertical);
        Window window=dialog.getWindow();
        window.setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
        window.setGravity(Gravity.BOTTOM);
        window.setLayout(-1,-2);
        window.setDimAmount(.32f);
        dialog.show();
    }
}
