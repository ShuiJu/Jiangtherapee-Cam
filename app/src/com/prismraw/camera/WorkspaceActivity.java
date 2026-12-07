package com.prismraw.camera;

import android.app.*;
import android.content.*;
import android.graphics.Typeface;
import android.net.Uri;
import android.os.*;
import android.text.*;
import android.view.*;
import android.widget.*;
import java.util.*;
import java.text.SimpleDateFormat;
import java.util.concurrent.*;

/** Native product pages. Remote services remain explicitly unavailable, never simulated. */
public final class WorkspaceActivity extends Activity {
    private GalleryThumbnails thumbnails;
    private final BroadcastReceiver hdrFinished=new BroadcastReceiver(){
        @Override public void onReceive(Context c,Intent intent){if(page.equals("library"))loadPhotos();}
    };
    private String page="library",tab="library",filter="all",query="",cycle="year";
    private ScrollView contentScroll;private boolean oldest;private LinearLayout root,body,photoGrid;private TextView photoCount;
    private final ArrayDeque<String> history=new ArrayDeque<>();
    private final ExecutorService io=Executors.newSingleThreadExecutor();private int generation;
    private List<PhotoLibrary.Photo> photos=Collections.emptyList();private boolean loaded;
    private int dp(float n){return Ui.dp(this,n);}
    private TextView txt(String s,int n,int c){return Ui.text(this,s,n,c);}
    @Override public void onCreate(Bundle state){super.onCreate(state);thumbnails=new GalleryThumbnails(this);if(state!=null){page=state.getString("page","library");tab=state.getString("tab","library");filter=state.getString("filter","all");query=state.getString("query","");cycle=state.getString("cycle","year");oldest=state.getBoolean("oldest");ArrayList<String> back=state.getStringArrayList("history");if(back!=null)history.addAll(back);}else{page=getIntent().getStringExtra("page");if(page==null)page="library";tab=isTab(page)?page:"account";}render();}
    @Override protected void onResume(){super.onResume();HdrRenderService.listen(this,hdrFinished);if(page.equals("library"))loadPhotos();}
    @Override protected void onPause(){unregisterReceiver(hdrFinished);super.onPause();}
    @Override protected void onDestroy(){generation++;thumbnails.close();io.shutdownNow();super.onDestroy();}
    @Override protected void onSaveInstanceState(Bundle s){super.onSaveInstanceState(s);s.putString("page",page);s.putString("tab",tab);s.putString("filter",filter);s.putString("query",query);s.putString("cycle",cycle);s.putBoolean("oldest",oldest);s.putStringArrayList("history",new ArrayList<>(history));}
    private boolean isTab(String p){return p.equals("library")||p.equals("services")||p.equals("account");}
    void showPage(String next,boolean rootNavigation){if(rootNavigation){history.clear();tab=next;}else if(!next.equals(page))history.push(page);page=next;render();if(page.equals("library"))loadPhotos();}
    @Override public void onBackPressed(){if(!history.isEmpty()){page=history.pop();render();if(page.equals("library"))loadPhotos();}else Ui.navigate(this,"camera");}
    private String pageTitle(){switch(page){case "library":return "照片";case "services":return "服务";case "account":return "我的";case "membership":return "会员";case "login":return "登录账号";case "tasks":return "任务记录";case "usage":return "用量记录";case "orders":return "订单与订阅";case "settings":return "偏好设置";case "privacy":return "隐私说明";case "help":return "使用指南";case "about":return "关于 PRISM";default:return "JCam";}}
    private void render(){generation++;Ui.window(this,false);root=Ui.column(this);root.setBackgroundColor(Ui.PAPER);Ui.insets(this,root,0);SupportPanel.content(this,root,false);
        LinearLayout header=Ui.row(this);header.setPadding(dp(24),dp(10),dp(24),dp(14));
        if(!isTab(page)){View back=Ui.iconButton(this,"back","返回",false,v->onBackPressed());back.setTag("page_back");header.addView(back,new LinearLayout.LayoutParams(dp(48),dp(48)));TextView t=Ui.title(this,pageTitle(),20,Ui.INK);t.setPadding(dp(14),0,0,0);header.addView(t,new LinearLayout.LayoutParams(0,dp(52),1));}
        else{LinearLayout heading=Ui.column(this);heading.addView(Ui.overline(this,"J C A M   /   "+(page.equals("library")?"ARCHIVE":page.equals("services")?"STUDIO":"PERSONAL"),Ui.SECONDARY));Ui.gap(heading,7);heading.addView(Ui.title(this,pageTitle(),34,Ui.INK));header.addView(heading,new LinearLayout.LayoutParams(0,-2,1));View action=Ui.iconButton(this,page.equals("library")?"sort":"settings",page.equals("library")?"切换照片排序":"偏好设置",false,v->{if(page.equals("library")){oldest=!oldest;renderPhotos();Toast.makeText(this,oldest?"较早拍摄优先":"最近拍摄优先",Toast.LENGTH_SHORT).show();}else showPage("settings",false);});action.setTag("page_action");header.addView(action,new LinearLayout.LayoutParams(dp(48),dp(48)));}
        root.addView(header);ScrollView scroll=new ScrollView(this);contentScroll=scroll;scroll.setFillViewport(false);scroll.setClipToPadding(false);body=Ui.column(this);body.setPadding(dp(24),dp(4),dp(24),dp(24));scroll.addView(body);root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1));
        switch(page){case "library":library();break;case "services":services();break;case "account":account();break;case "membership":membership();break;case "login":login();break;case "tasks":records("clock","还没有服务任务","服务开放后，你提交的任务和处理进度会显示在这里。","返回服务",()->showPage("services",true));break;case "usage":records("file","用量记录尚未开放","登录与服务开放后，可在这里查看每次消耗、返还与剩余额度。","了解会员",()->showPage("membership",false));break;case "orders":orders();break;case "settings":settings();break;case "privacy":privacy();break;case "help":help();break;case "about":about();break;default:services();}
        if(isTab(page))root.addView(Ui.nav(this,tab,false));
    }
    private void section(String title){Ui.gap(body,24);body.addView(Ui.title(this,title,18,Ui.INK));Ui.gap(body,12);}
    private void paragraph(LinearLayout into,String text){TextView t=txt(text,14,Ui.SECONDARY);t.setLineSpacing(dp(6),1);into.addView(t,new LinearLayout.LayoutParams(-1,-2));}
    private Button action(LinearLayout into,String title,boolean primary,Runnable run){Button b=Ui.button(this,title,primary,false,v->run.run());into.addView(b,new LinearLayout.LayoutParams(-1,-2));return b;}
    private void row(LinearLayout into,String icon,String title,String subtitle,Runnable run){LinearLayout r=Ui.row(this);r.setPadding(dp(16),dp(16),dp(12),dp(16));r.setMinimumHeight(dp(72));r.setBackground(Ui.ripple(this,Ui.WHITE,18));r.setFocusable(true);r.setContentDescription(title+(subtitle.isEmpty()?"":"，"+subtitle));r.setTag("row_"+title);Ui.Glyph g=new Ui.Glyph(this,icon,Ui.INK);r.addView(g,new LinearLayout.LayoutParams(dp(22),dp(22)));LinearLayout labels=Ui.column(this);labels.setPadding(dp(14),0,dp(8),0);labels.addView(Ui.title(this,title,15,Ui.INK));if(!subtitle.isEmpty()){Ui.gap(labels,5);labels.addView(txt(subtitle,12,Ui.SECONDARY));}r.addView(labels,new LinearLayout.LayoutParams(0,-2,1));r.addView(new Ui.Glyph(this,"chevron",Ui.SECONDARY),new LinearLayout.LayoutParams(dp(18),dp(18)));r.setOnClickListener(v->run.run());into.addView(r,new LinearLayout.LayoutParams(-1,-2));Ui.gap(into,8);}
    private LinearLayout empty(LinearLayout into,String icon,String title,String desc){LinearLayout box=Ui.card(this);box.setGravity(Gravity.CENTER_HORIZONTAL);Ui.gap(box,18);Ui.Glyph mark=new Ui.Glyph(this,icon,Ui.BLUE);box.addView(mark,new LinearLayout.LayoutParams(dp(36),dp(36)));Ui.gap(box,22);TextView heading=Ui.title(this,title,21,Ui.INK);heading.setGravity(Gravity.CENTER);box.addView(heading);Ui.gap(box,12);TextView detail=txt(desc,14,Ui.SECONDARY);detail.setGravity(Gravity.CENTER);detail.setLineSpacing(dp(5),1);box.addView(detail,new LinearLayout.LayoutParams(-1,-2));Ui.gap(box,22);into.addView(box,new LinearLayout.LayoutParams(-1,-2));return box;}
    private void pickRaw(){
        Intent pick=new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*");
        startActivityForResult(pick,512);
    }
    @Override protected void onActivityResult(int request,int result,Intent data){
        super.onActivityResult(request,result,data);
        if(request==512&&result==RESULT_OK&&data!=null&&data.getData()!=null&&"content".equals(data.getData().getScheme())){
            Intent edit=new Intent(this,ColorActivity.class).putExtra("source",data.getData());
            startActivity(edit);
        }
    }
    private void library(){JtlWorker.prepare(this);
        action(body,"导入 DNG · ToLeica",true,this::pickRaw);Ui.gap(body,12);
        LinearLayout summary=Ui.row(this);photoCount=txt(loaded?photos.size()+" 张照片":"正在读取照片",13,Ui.SECONDARY);summary.addView(photoCount,new LinearLayout.LayoutParams(0,dp(28),1));summary.addView(Ui.overline(this,"ON DEVICE",Ui.SECONDARY));body.addView(summary);Ui.gap(body,12);
        EditText search=new EditText(this);search.setTag("library_search");search.setSingleLine(true);search.setTextSize(14);search.setTextColor(Ui.INK);search.setHintTextColor(Ui.SECONDARY);search.setHint("搜索照片名称");search.setContentDescription("搜索照片名称");search.setPadding(dp(16),0,dp(16),0);search.setBackground(Ui.shape(this,Ui.WHITE,14));search.setInputType(android.text.InputType.TYPE_CLASS_TEXT);search.setText(query);body.addView(search,new LinearLayout.LayoutParams(-1,dp(48)));search.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int start,int count,int after){}public void onTextChanged(CharSequence s,int start,int before,int count){query=s.toString();renderPhotos();}public void afterTextChanged(Editable e){}});Ui.gap(body,16);
        LinearLayout filters=Ui.row(this);String[] ids={"all","edited","favorites"},names={"全部","已调整","收藏"};for(int i=0;i<ids.length;i++){final String f=ids[i];Button b=Ui.button(this,names[i],filter.equals(f),false,v->{filter=f;for(int j=0;j<filters.getChildCount();j++){Button child=(Button)filters.getChildAt(j);boolean active=ids[j].equals(f);child.setBackground(Ui.ripple(this,active?Ui.BLUE:Ui.WHITE,16));child.setTextColor(active?Ui.WHITE:Ui.INK);}renderPhotos();});b.setTag("filter_"+f);LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(0,dp(48),1);if(i>0)p.leftMargin=dp(8);filters.addView(b,p);}body.addView(filters);Ui.gap(body,20);photoGrid=Ui.column(this);body.addView(photoGrid);renderPhotos();
    }
    private void loadPhotos(){final int token=++generation;io.execute(()->{try{List<PhotoLibrary.Photo> result=PhotoLibrary.load(this);runOnUiThread(()->{if(isDestroyed()||token!=generation||!page.equals("library"))return;photos=result;loaded=true;renderPhotos();});}catch(Exception e){runOnUiThread(()->{if(isDestroyed()||token!=generation||!page.equals("library"))return;photoGrid.removeAllViews();LinearLayout error=empty(photoGrid,"file","暂时无法读取照片","请稍后重试。你的原始文件不会受到影响。");action(error,"重新读取",false,this::loadPhotos);});}});}
    private void renderPhotos(){if(photoGrid==null||!page.equals("library"))return;photoGrid.removeAllViews();List<PhotoLibrary.Photo> selected=new ArrayList<>();for(PhotoLibrary.Photo p:photos){if(!p.name.toLowerCase(Locale.ROOT).contains(query.toLowerCase(Locale.ROOT)))continue;if(filter.equals("edited")&&!p.edited)continue;if(filter.equals("favorites")&&!PhotoLibrary.favorite(this,p.uri))continue;selected.add(p);}if(oldest)Collections.reverse(selected);if(photoCount!=null)photoCount.setText(loaded?selected.size()+" 张照片 · 本机":"正在读取照片");
        if(!loaded){empty(photoGrid,"library","正在读取照片","照片仅从本机读取。");return;}if(selected.isEmpty()){LinearLayout box=empty(photoGrid,"library",photos.isEmpty()?"第一张，从这里开始":"没有符合条件的照片",photos.isEmpty()?"按下快门，保留完整 RAW 原件。\n拍摄的照片会出现在这里。":"试试其他分类或搜索词。");if(photos.isEmpty())action(box,"去拍摄",true,()->Ui.navigate(this,"camera"));else action(box,"显示全部",false,()->{filter="all";query="";render();});return;}
        for(int n=0;n<selected.size();n+=2){
            LinearLayout pair=Ui.row(this);pair.setGravity(Gravity.TOP);
            for(int col=0;col<2;col++){
                LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,-2,1);
                if(col==1)lp.leftMargin=dp(12);
                int index=n+col;
                pair.addView(index<selected.size()?photoCard(selected.get(index),index):new View(this),lp);
            }
            photoGrid.addView(pair);Ui.gap(photoGrid,12);
        }
        photoGrid.addView(txt("显示最近 200 张原片与成片。",11,Ui.SECONDARY));
    }
    private View photoCard(PhotoLibrary.Photo photo,int index){
        LinearLayout card=Ui.column(this);
        card.setBackground(Ui.ripple(this,Ui.WHITE,18));card.setClipToOutline(true);
        card.setTag("photo_"+index);card.setContentDescription("打开照片 "+photo.name);
        card.setFocusable(true);card.setOnClickListener(v->openPhoto(photo));
        FrameLayout cover=new FrameLayout(this);cover.setBackgroundColor(0xffe9e9e3);
        GalleryThumbnails.Cover image=thumbnails.new Cover(this,photo);
        image.setTag("preview_"+index);
        cover.addView(image,new FrameLayout.LayoutParams(-1,-1));
        FrameLayout.LayoutParams badge=new FrameLayout.LayoutParams(-2,-2,Gravity.TOP|Gravity.START);
        badge.setMargins(dp(12),dp(12),0,0);String format=photo.color?"ToLeica · DNG":photo.raw?"DNG":photo.name.endsWith("_HDR.jpg")?"HDR · JPEG":"JPEG";
        TextView type=txt(format,11,Ui.WHITE);type.setPadding(dp(7),dp(3),dp(7),dp(3));
        type.setBackground(Ui.shape(this,0xb0222322,8));cover.addView(type,badge);
        boolean favorite=PhotoLibrary.favorite(this,photo.uri);
        View star=Ui.iconButton(this,"star",favorite?"取消收藏":"收藏",favorite,v->{
            PhotoLibrary.favorite(this,photo.uri,!PhotoLibrary.favorite(this,photo.uri));renderPhotos();
        });
        star.setTag("favorite_"+index);star.setSelected(favorite);
        cover.addView(star,new FrameLayout.LayoutParams(dp(48),dp(48),Gravity.TOP|Gravity.END));
        card.addView(cover,new LinearLayout.LayoutParams(-1,dp(128)));
        LinearLayout details=Ui.column(this);details.setPadding(dp(12),dp(10),dp(12),dp(10));
        details.addView(Ui.title(this,new SimpleDateFormat("MM.dd  HH:mm",Locale.CHINA).format(new Date(photo.date)),14,Ui.INK));
        TextView name=txt(photo.name,10,Ui.SECONDARY);name.setSingleLine(true);name.setEllipsize(TextUtils.TruncateAt.MIDDLE);
        Ui.gap(details,4);details.addView(name);Ui.gap(details,5);
        if(!photo.raw){
            details.addView(txt(String.format(Locale.US,"%.1f MB · 成片",photo.bytes/1048576.0),11,Ui.SECONDARY));
            card.addView(details);return card;
        }
        EditRecipe recipe=photo.recipe;
        boolean green=recipe!=null&&recipe.mode==2;
        String mode=recipe==null?"配方不兼容":green?"纯绿黑白":RawDecoder.LABELS[recipe.decoder];
        TextView info=txt(String.format(Locale.US,"%.1f MB · %s",photo.bytes/1048576.0,mode),11,Ui.SECONDARY);
        details.addView(info);Ui.gap(details,8);
        TextView darkroom=txt("ToLeica 显影  ›",13,0xff20665a);darkroom.setGravity(Gravity.CENTER_VERTICAL);darkroom.setOnClickListener(v->{Intent i=new Intent(this,ColorActivity.class).putExtra("source",photo.uri);startActivity(i);});details.addView(darkroom,new LinearLayout.LayoutParams(-1,dp(44)));
        card.addView(details);return card;
    }
    private void openPhoto(PhotoLibrary.Photo p){if(!p.raw){viewResult(p);return;}Intent i=new Intent(this,EditorActivity.class);i.putExtra("source",p.uri);i.putExtra("name",p.name);startActivity(i);}
    private void viewResult(PhotoLibrary.Photo photo){
        ImageView image=new ImageView(this);
        image.setScaleType(ImageView.ScaleType.FIT_CENTER);image.setBackgroundColor(Ui.DARK);
        image.setContentDescription(photo.name);
        AlertDialog.Builder viewer=new AlertDialog.Builder(this).setView(image).setPositiveButton("关闭",null);
        if(photo.color)viewer.setNeutralButton("分享 DNG",(d,w)->{
            Intent i=new Intent(Intent.ACTION_SEND).setType("image/x-adobe-dng").putExtra(Intent.EXTRA_STREAM,photo.uri);
            i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);startActivity(Intent.createChooser(i,"分享ToLeica成片"));
        });
        AlertDialog dialog=viewer.create();
        dialog.show();
        dialog.getWindow().setLayout(-1,(int)(getResources().getDisplayMetrics().heightPixels*.8));
        int edge=Math.max(getResources().getDisplayMetrics().widthPixels,getResources().getDisplayMetrics().heightPixels);
        io.execute(()->{
            try{
                android.graphics.Bitmap bitmap=photo.color?ColorDng.preview(this,photo.uri,Math.min(1440,edge)):android.graphics.ImageDecoder.decodeBitmap(
                    android.graphics.ImageDecoder.createSource(getContentResolver(),photo.uri),(decoder,info,source)->{
                        int w=info.getSize().getWidth(),h=info.getSize().getHeight();
                        float scale=Math.min(1f,edge/(float)Math.max(w,h));
                        decoder.setTargetSize(Math.max(1,Math.round(w*scale)),Math.max(1,Math.round(h*scale)));
                    });
                runOnUiThread(()->{if(dialog.isShowing()&&!isDestroyed())image.setImageBitmap(bitmap);});
            }catch(Exception e){runOnUiThread(()->{if(dialog.isShowing()){dialog.dismiss();Toast.makeText(this,"无法打开成片",Toast.LENGTH_SHORT).show();}});}
        });
    }
    private void services(){JtlWorker.prepare(this);
        section("ToLeica");paragraph(body,"选择一张 Bayer DNG，切换生动与经典，调节曲线，导出 TIFF、JPEG 或 10 位 Linear DNG。");
        Ui.gap(body,12);action(body,"选择 DNG",true,this::pickRaw);
        row(body,"file","数据和隐私","",()->showPage("privacy",false));
    }
    private void account(){
        LinearLayout identity=Ui.row(this);FrameLayout avatar=new FrameLayout(this);avatar.setBackground(Ui.shape(this,Ui.PALE,28));avatar.addView(new Ui.Glyph(this,"user",Ui.BLUE),new FrameLayout.LayoutParams(dp(26),dp(26),Gravity.CENTER));identity.addView(avatar,new LinearLayout.LayoutParams(dp(56),dp(56)));LinearLayout name=Ui.column(this);name.setPadding(dp(14),0,0,0);name.addView(Ui.title(this,"自在拍摄",22,Ui.INK));Ui.gap(name,7);name.addView(txt("未登录 · 原片保存在本机",12,Ui.SECONDARY));identity.addView(name,new LinearLayout.LayoutParams(0,-2,1));body.addView(identity);Ui.gap(body,22);action(body,"登录 / 注册",true,()->showPage("login",false));Ui.gap(body,20);
        LinearLayout member=Ui.card(this);member.setBackground(Ui.shape(this,Ui.INK,24));member.addView(Ui.overline(this,"PRISM MEMBERSHIP",0xffa9baff));Ui.gap(member,16);member.addView(Ui.title(this,"为创作，留更多可能。",22,Ui.WHITE));Ui.gap(member,10);TextView desc=txt("会员服务准备中，权益与价格将随服务公布。",13,Ui.DIM);desc.setLineSpacing(dp(4),1);member.addView(desc);Ui.gap(member,20);Button more=Ui.button(this,"了解会员  →",false,true,v->showPage("membership",false));member.addView(more,new LinearLayout.LayoutParams(-1,dp(50)));body.addView(member);
        section("我的记录");row(body,"clock","服务任务","",()->showPage("tasks",false));row(body,"file","用量记录","",()->showPage("usage",false));row(body,"star","订单与订阅","",()->showPage("orders",false));section("应用");row(body,"settings","偏好设置","",()->showPage("settings",false));row(body,"help","使用指南","",()->showPage("help",false));row(body,"shield","隐私说明","",()->showPage("privacy",false));row(body,"camera","关于 PRISM","",()->showPage("about",false));
    }
    private void membership(){
        LinearLayout card=Ui.card(this);card.setBackground(Ui.shape(this,Ui.INK,26));card.addView(Ui.overline(this,"PRISM / MEMBER",0xffa9baff));Ui.gap(card,22);card.addView(Ui.title(this,"专注拍摄。\n拓展创作。",32,Ui.WHITE));Ui.gap(card,18);TextView intro=txt("会员将连接你的账号与专属服务。\n具体权益及额度将在服务上线时公布。",14,Ui.DIM);intro.setLineSpacing(dp(6),1);card.addView(intro);Ui.gap(card,22);Ui.line(card,0xff354348);Ui.gap(card,16);card.addView(txt("当前状态    未登录",13,Ui.FOREGROUND));body.addView(card);
        section("选择订阅周期");LinearLayout choices=Ui.row(this);for(String type:new String[]{"month","year"}){boolean chosen=cycle.equals(type);Button b=Ui.button(this,type.equals("month")?"月付会员":"年付会员",chosen,false,v->{int y=contentScroll.getScrollY();cycle=type;render();contentScroll.post(()->contentScroll.scrollTo(0,y));});b.setTag("cycle_"+type);LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,dp(56),1);if(type.equals("year"))lp.leftMargin=dp(12);choices.addView(b,lp);}body.addView(choices);Ui.gap(body,16);LinearLayout pricing=Ui.card(this);pricing.addView(Ui.title(this,"价格待公布",25,Ui.INK));Ui.gap(pricing,10);paragraph(pricing,cycle.equals("year")?"年付周期已选。正式开放后，这里将显示年费、包含额度与续费规则。":"月付周期已选。正式开放后，这里将显示月费、包含额度与续费规则。");Ui.gap(pricing,18);Button subscribe=Ui.button(this,"订阅尚未开放",true,false,v->{});subscribe.setEnabled(false);subscribe.setAlpha(.45f);subscribe.setTag("subscribe_unavailable");pricing.addView(subscribe,new LinearLayout.LayoutParams(-1,dp(52)));body.addView(pricing);
        section("权益如何使用");row(body,"spark","按服务使用","具体服务开放后可查看权益",()->Ui.unavailable(this,"服务权益","服务列表、适用条件和每次消耗将在正式开放后展示。"));row(body,"file","用量透明","查看使用、预占与返还记录",()->showPage("usage",false));row(body,"shield","原件始终属于你","会员状态不影响本机原件",()->Ui.unavailable(this,"原始照片","你可以继续拍摄、访问和分享本机 DNG。会员到期不会删除原始照片。"));action(body,"恢复已有购买",false,()->Ui.unavailable(this,"恢复购买尚未开放","账号与购买服务开放后，可以在这里验证已有订单。当前不会开通会员或收取费用。"));Ui.gap(body,12);paragraph(body,"当前页面用于了解会员结构，没有发起购买。订阅价格、额度与续费条款以正式开放时的说明为准。");
    }
    private void login(){
        Ui.gap(body,12);body.addView(Ui.title(this,"你的创作，\n一个账号。",32,Ui.INK));Ui.gap(body,14);paragraph(body,"登录后查看会员、用量和服务任务。\n本机拍摄不需要登录。");Ui.gap(body,30);LinearLayout form=Ui.card(this);form.addView(Ui.title(this,"邮箱登录",17,Ui.INK));Ui.gap(form,16);EditText email=new EditText(this);email.setSingleLine(true);email.setTextSize(15);email.setTextColor(Ui.INK);email.setHintTextColor(Ui.SECONDARY);email.setHint("输入邮箱地址");email.setInputType(android.text.InputType.TYPE_CLASS_TEXT|android.text.InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS);email.setPadding(dp(14),0,dp(14),0);email.setBackground(Ui.border(this,Ui.PAPER,Ui.LINE,12));form.addView(email,new LinearLayout.LayoutParams(-1,dp(52)));Ui.gap(form,16);Button send=Ui.button(this,"登录服务尚未开放",true,false,v->{});send.setEnabled(false);send.setAlpha(.45f);form.addView(send,new LinearLayout.LayoutParams(-1,dp(52)));Ui.gap(form,14);paragraph(form,"账号服务开放后可使用邮箱验证登录。当前不会发送邮件或保存输入的邮箱。");body.addView(form);Ui.gap(body,16);action(body,"先去拍摄",false,()->Ui.navigate(this,"camera"));Ui.gap(body,24);row(body,"shield","查看隐私说明","",()->showPage("privacy",false));
    }
    private void records(String icon,String title,String desc,String action,Runnable next){Ui.gap(body,28);LinearLayout box=empty(body,icon,title,desc);action(box,action,true,next);}
    private void orders(){records("star","订阅服务尚未开放","正式开放并登录后，你的订单、有效期和续费状态会显示在这里。","查看会员",()->showPage("membership",false));Ui.gap(body,16);action(body,"恢复购买",false,()->Ui.unavailable(this,"当前没有连接购买服务","恢复入口将在购买服务开放后启用，当前不会查询或提交付款。"));}
    private void preference(String key,String title,String subtitle,boolean initial){LinearLayout c=Ui.card(this);Switch toggle=new Switch(this);toggle.setTag("preference_"+key);toggle.setText(title);toggle.setTextColor(Ui.INK);toggle.setTextSize(15);toggle.setMinimumHeight(dp(48));toggle.setThumbTintList(ColorStateListCompat());toggle.setChecked(getSharedPreferences("preferences",0).getBoolean(key,initial));toggle.setOnCheckedChangeListener((v,on)->getSharedPreferences("preferences",0).edit().putBoolean(key,on).apply());c.addView(toggle,new LinearLayout.LayoutParams(-1,dp(48)));Ui.gap(c,6);paragraph(c,subtitle);body.addView(c);Ui.gap(body,10);}
    private android.content.res.ColorStateList ColorStateListCompat(){return new android.content.res.ColorStateList(new int[][]{new int[]{android.R.attr.state_checked},new int[]{}},new int[]{Ui.BLUE,0xffa4aaa7});}
    private void settings(){preference("grid","三分构图线","显示在取景区域，也可轻点画面切换。",true);preference("haptic","快门触感","按下快门时提供轻微触感反馈。",true);preference("keepScreen","拍摄时保持亮屏","仅在拍摄页面生效。",true);preference(N7TemporalNoise.PREFERENCE,"JSR N7 跨帧估噪","仅在 JSR N7 生效",true);section("存储与输出");row(body,"file","原始照片位置","DCIM / PrismRAW",()->Ui.unavailable(this,"原始文件","原始 DNG 保存在本机 DCIM/PrismRAW。编辑配方单独保存在应用中；卸载应用会清除配方和收藏标记。请先分享或备份需要保留的数据。"));row(body,"spark","显影与 JPEG","本机暗房 · 三种成片模式",()->Ui.unavailable(this,"显影状态","在照片中打开 DNG，可调节原色、四种胶片和 G 黑白，导出 JPEG 到 Pictures/JCam。胶片由 spektrafilm 光谱模型显影，可调整曝光、颗粒、光晕与白平衡。"));section("帮助");row(body,"help","使用指南","",()->showPage("help",false));row(body,"shield","隐私说明","",()->showPage("privacy",false));}
    private void article(String title,String text){LinearLayout c=Ui.card(this);c.addView(Ui.title(this,title,18,Ui.INK));Ui.gap(c,12);paragraph(c,text);body.addView(c);Ui.gap(body,12);}
    private void privacy(){article("原片和成片","原始 DNG 和成片保存在手机。导入时由你在系统文件选择器里选择照片。");article("ToLeica 本机显影","生动、经典、曲线、颗粒及全尺寸导出都在手机上完成。原片与显影特征留在本机。");article("启动更新","每次进入前台向 GitHub Pages 请求 JCam 版本通知。支持作者链接会在你点选后打开。");}
    private void help(){article("01 / 拍一张原片","在拍摄页按下圆形快门。保存完成后，可在“照片”中找到 DNG。点按取景区可开关构图线。");article("02 / 控制曝光","在取景上划或点“拍摄控制”展开参数，下划收起。左右划动取景或点镜头按钮切换后摄。点选曝光、ISO 或快门调节参数。更改 ISO 或快门会进入手动曝光；点击“自动”恢复。超广、主摄、长焦各自保存原始 DNG。");article("03 / 整理与调整","照片库支持名称搜索、收藏和已调整筛选。打开原件可保存独立调整配方。暗房支持实时调整、三种模式和 JPEG 导出，原始 DNG 始终保留。");article("04 / 服务与会员","在线服务、账号与订阅尚未开放，页面不会发起真实购买，也不上传原片。价格和服务内容将在正式开放后显示。");article("取景颜色","相机取景来自系统处理。胶片和 G 黑白在拍摄后进入暗房预览；G 黑白只使用原始绿色采样。系统取景不代表 RAW 成片颜色。");}
    private void about(){Ui.Mark logo=new Ui.Mark(this,false);body.addView(logo,new LinearLayout.LayoutParams(-1,dp(150)));TextView brand=Ui.title(this,"J C A M",30,Ui.INK);brand.setGravity(Gravity.CENTER);body.addView(brand);Ui.gap(body,10);TextView version=txt("0.14.0 · 本机显影",13,Ui.SECONDARY);version.setGravity(Gravity.CENTER);body.addView(version);Ui.gap(body,28);article("从原片开始","独立设计的 Android 相机。保留系统提供的原始 DNG，让拍摄、整理、调整与服务各有清晰的位置。JCam 为当前工作名称。");article("当前进度","已支持原始拍摄、照片管理、三帧及九帧 HDR、光谱胶片、G 黑白和 JPEG 导出。ToLeica 在本机运行生动和经典两套网络。");row(body,"file","支持作者 · Donation","",()->JCamApplication.open(this,LaunchPolicy.SUPPORT));article("第三方组件","本客户端以 GPLv3 开源。RAW 解码使用 LibRaw 0.22.1（LGPL 2.1），胶片引擎使用 Spektrafilm Android。软件按现状提供，不作担保。源码、构建脚本及第三方许可随对应源码包提供。");credit("LuckyHDR · Princeton 与 Adobe","https://lucky-hdr.github.io/");credit("Spektrafilm for Android by Akshay Sharma","https://github.com/thetechgeekko/Spektrafilm-android");credit("Film modeling powered by spektrafilm (Andrea Volpato)","https://github.com/andreavolpato/spektrafilm");article("胶片数据署名","spektrafilm by Andrea Volpato · CC BY-SA 4.0。保留所固定 Android 版本的 GPLv3 数据声明及原作者许可，数据文件未经本项目修改。胶片名称仅用于识别配置来源。");row(body,"file","开源许可与完整署名","",()->legal("third-party-notices.txt"));row(body,"file","Android NDK 运行库许可","",()->legal("ndk-runtime-notices.txt"));article("色彩工作空间","原始 DNG 保留传感器数据。暗房在 ProPhoto RGB 中处理，JPEG 末端转换为 sRGB 并嵌入 ICC。GPU 预览与导出经过数值对照，真实色彩准确性仍需色卡和不同光源验证。");}
    private void credit(String name,String url){TextView t=txt(name+"\n"+url,14,Ui.SECONDARY);t.setAutoLinkMask(android.text.util.Linkify.WEB_URLS);t.setMovementMethod(android.text.method.LinkMovementMethod.getInstance());t.setPadding(0,dp(8),0,dp(16));body.addView(t);}
    private void legal(String asset){io.submit(()->{try{String text=new String(FilmEngine.asset(this,asset),java.nio.charset.StandardCharsets.UTF_8);runOnUiThread(()->{if(isDestroyed())return;ScrollView scroll=new ScrollView(this);TextView t=txt(text,12,Ui.SECONDARY);t.setPadding(dp(20),dp(12),dp(20),dp(12));t.setTextIsSelectable(true);scroll.addView(t);new AlertDialog.Builder(this).setTitle("开源许可").setView(scroll).setPositiveButton("关闭",null).show();});}catch(Exception e){runOnUiThread(()->Toast.makeText(this,"许可文件读取失败",Toast.LENGTH_SHORT).show());}});}

}
