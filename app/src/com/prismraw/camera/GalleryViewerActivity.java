package com.prismraw.camera;

import android.app.*;
import android.content.*;
import android.graphics.*;
import android.os.*;
import android.view.*;
import android.widget.*;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.concurrent.*;

/** In-app viewer: paging, pinch/double-tap zoom, drag-to-close and original-safe actions. */
public final class GalleryViewerActivity extends Activity {
 private final ExecutorService io=Executors.newSingleThreadExecutor();
 private final ExecutorService jpegWorker=Executors.newSingleThreadExecutor();
 private RegionInspection inspection;
 private boolean viewerActive,landscape;
 private GalleryImages images;private FrameLayout root,stage;private LinearLayout top,bottom,strip;private TextView title,subtitle,develop;private View favorite;private Zoom image;private VideoView video;private List<GalleryStore.Item>items=Collections.emptyList();private int index;private volatile int generation;private boolean chrome=true;private String source="";
 private int dp(float n){return Ui.dp(this,n);}private TextView text(String s,int size,int color){return Ui.text(this,s,size,color);}
 @Override public void onCreate(Bundle state){super.onCreate(state);landscape=getResources().getConfiguration().orientation==android.content.res.Configuration.ORIENTATION_LANDSCAPE;images=new GalleryImages(this);source=state==null?getIntent().getStringExtra("source"):state.getString("source","");items=GalleryStore.viewer;index=state==null?getIntent().getIntExtra("index",0):state.getInt("index",0);build();if(items.isEmpty()){final int token=++generation;io.execute(()->{List<GalleryStore.Item>loaded=GalleryStore.load(this);runOnUiThread(()->{if(isDestroyed()||token!=generation)return;items=loaded;for(int i=0;i<items.size();i++)if(items.get(i).key().equals(source)){index=i;break;}show();});});}else show();}
 @Override protected void onSaveInstanceState(Bundle b){super.onSaveInstanceState(b);b.putInt("index",index);b.putString("source",items.isEmpty()?source:items.get(index).key());}
 @Override protected void onPause(){viewerActive=false;closeInspection();if(video!=null)video.pause();super.onPause();}
 @Override protected void onStop(){closeInspection();super.onStop();}
 @Override protected void onDestroy(){closeInspection();generation++;if(video!=null)video.stopPlayback();if(image!=null)image.closeDetail();images.close();io.shutdownNow();jpegWorker.shutdown();super.onDestroy();}
 private void build(){Ui.window(this,true);getWindow().setStatusBarColor(Color.BLACK);getWindow().setNavigationBarColor(Color.BLACK);root=new FrameLayout(this);root.setBackgroundColor(Color.BLACK);stage=new FrameLayout(this);if(!landscape)root.addView(stage,new FrameLayout.LayoutParams(-1,-1));LinearLayout overlay=Ui.column(this);Ui.insets(this,overlay,0);overlay.setGravity(Gravity.TOP);root.addView(overlay,new FrameLayout.LayoutParams(-1,-1));
  top=Ui.row(this);top.setPadding(dp(10),dp(4),dp(12),dp(5));top.setBackground(new android.graphics.drawable.GradientDrawable(android.graphics.drawable.GradientDrawable.Orientation.TOP_BOTTOM,new int[]{0xee000000,0x00000000}));View back=Ui.iconButton(this,"back","返回照片",true,v->finish());top.addView(back,new LinearLayout.LayoutParams(dp(48),dp(landscape?46:55)));develop=text("",14,Color.WHITE);develop.setGravity(Gravity.CENTER);develop.setBackground(Ui.ripple(this,0x77272d38,10));develop.setPadding(dp(10),0,dp(10),0);top.addView(develop,new LinearLayout.LayoutParams(-2,dp(44)));LinearLayout label=Ui.column(this);title=text("",16,Color.WHITE);subtitle=text("",12,0xffbbbbbb);label.addView(title);label.addView(subtitle);top.addView(label,new LinearLayout.LayoutParams(0,-2,1));TextView counter=text("",12,0xffcccccc);counter.setTag("counter");top.addView(counter);bottom=Ui.column(this);
  if(landscape){
   top.setPadding(dp(4),0,dp(6),0);
   top.addView(bottom,new LinearLayout.LayoutParams(dp(250),dp(46)));
   overlay.addView(top,new LinearLayout.LayoutParams(-1,dp(46)));
   overlay.addView(stage,new LinearLayout.LayoutParams(-1,0,1));
  }else{
   overlay.addView(top,new LinearLayout.LayoutParams(-1,dp(68)));
   overlay.addView(new View(this),new LinearLayout.LayoutParams(-1,0,1));
   bottom.setPadding(dp(12),dp(8),dp(12),dp(6));
   bottom.setBackground(new android.graphics.drawable.GradientDrawable(android.graphics.drawable.GradientDrawable.Orientation.TOP_BOTTOM,new int[]{0x00000000,0xef000000}));
   overlay.addView(bottom);
  }
  setContentView(root);
 }
 private GalleryStore.Item current(){return items.get(index);}
 private void show(){closeInspection();final int token=++generation;if(image!=null){image.closeDetail();image=null;}if(items.isEmpty()){stage.removeAllViews();TextView empty=text("没有可显示的内容",17,0xffcccccc);empty.setGravity(Gravity.CENTER);stage.addView(empty,new FrameLayout.LayoutParams(-1,-1));return;}index=Math.max(0,Math.min(index,items.size()-1));GalleryStore.Item item=current();source=item.key();if(video!=null){video.stopPlayback();video=null;}stage.removeAllViews();title.setText(new SimpleDateFormat("M月d日",Locale.CHINA).format(new Date(item.time)));subtitle.setText(new SimpleDateFormat("HH:mm",Locale.CHINA).format(new Date(item.time)));((TextView)top.findViewWithTag("counter")).setText((index+1)+" / "+items.size());
  if(item.video){video=new VideoView(this);FrameLayout.LayoutParams vp=new FrameLayout.LayoutParams(-1,-1,Gravity.CENTER);stage.addView(video,vp);GestureDetector videoSwipe=new GestureDetector(this,new GestureDetector.SimpleOnGestureListener(){public boolean onDown(MotionEvent e){return true;}public boolean onFling(MotionEvent start,MotionEvent end,float vx,float vy){if(Math.abs(end.getX()-start.getX())>dp(70)&&Math.abs(vx)>Math.abs(vy)*1.4f){int next=index+(vx<0?1:-1);if(next>=0&&next<items.size()){index=next;show();return true;}}return false;}});video.setOnTouchListener((v,event)->videoSwipe.onTouchEvent(event));MediaController controls=new MediaController(this);controls.setAnchorView(stage);video.setMediaController(controls);video.setVideoURI(item.uri);video.setOnPreparedListener(player->{player.setLooping(false);video.seekTo(1);});video.setOnErrorListener((player,what,extra)->{Toast.makeText(this,"无法播放，可用其他应用打开",Toast.LENGTH_LONG).show();return true;});TextView play=text("▶",54,Color.WHITE);play.setGravity(Gravity.CENTER);FrameLayout.LayoutParams p=new FrameLayout.LayoutParams(dp(90),dp(90),Gravity.CENTER);stage.addView(play,p);play.setOnClickListener(v->{play.setVisibility(View.GONE);video.start();});}else{
   image=new Zoom(item);image.setContentDescription(item.name);stage.addView(image,new FrameLayout.LayoutParams(-1,-1));Bitmap cached=GalleryThumbnails.cached(item.uri);
   if(cached!=null)image.setBitmap(cached);
   io.execute(()->{
    int edge=Math.min(2560,Math.max(getResources().getDisplayMetrics().widthPixels,getResources().getDisplayMetrics().heightPixels));
    if(cached==null && item.raw){
     try{
      Bitmap fast=GalleryImages.decode(this,item,400);
      if(fast!=null)runOnUiThread(()->{if(!isDestroyed()&&token==generation)image.setBitmap(fast);});
     }catch(Exception|LinkageError ignored){}
    }
    if(Thread.currentThread().isInterrupted() || token!=generation)return;
    Bitmap result=null;
    try{result=GalleryImages.decode(this,item,edge);}catch(Exception|LinkageError ignored){}
    final Bitmap value=result;
    runOnUiThread(()->{
     if(isDestroyed()||token!=generation)return;
     if(value!=null)image.setBitmap(value);
     else if(image.bitmap==null && (inspection==null||!inspection.isShowing()))
      Toast.makeText(this,"没有可用预览，可尝试像素检查",Toast.LENGTH_SHORT).show();
    });
   });
  }renderBottom();
 }
 @Override protected void onResume(){super.onResume();viewerActive=true;if(!items.isEmpty()&&bottom!=null)renderBottom();}
 private void renderBottom(){DevelopQueue.Entry entry=DevelopQueue.get(this,current().uri);boolean showDevelop=entry!=null&&"jtl".equals(entry.mode);develop.setVisibility(showDevelop?View.VISIBLE:View.GONE);if(showDevelop){String label=entry.pending?entry.title():"继续JTL显影";develop.setText(label);develop.setContentDescription(label);develop.setOnClickListener(v->DevelopQueue.open(this,entry));}bottom.removeAllViews();if(!landscape){HorizontalScrollView scroll=new HorizontalScrollView(this);scroll.setHorizontalScrollBarEnabled(false);strip=Ui.row(this);strip.setGravity(Gravity.CENTER);int start=Math.max(0,index-4),end=Math.min(items.size(),start+9);for(int i=start;i<end;i++){final int target=i;ImageView thumb=new ImageView(this);thumb.setScaleType(ImageView.ScaleType.CENTER_CROP);thumb.setBackground(Ui.border(this,0xff272727,i==index?Color.WHITE:0xff272727,4));thumb.setPadding(dp(i==index?2:0),dp(i==index?2:0),dp(i==index?2:0),dp(i==index?2:0));thumb.setAlpha(i==index?1f:.58f);LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(dp(38),dp(46));p.setMargins(dp(2),dp(3),dp(2),dp(8));strip.addView(thumb,p);images.load(thumb,items.get(i),120);thumb.setContentDescription("第"+(i+1)+"项 "+items.get(i).name);thumb.setOnClickListener(v->{index=target;show();});}scroll.addView(strip);bottom.addView(scroll,new LinearLayout.LayoutParams(-1,dp(58)));}
  LinearLayout actions=Ui.row(this);
  actions.addView(action("分享","share",()->GalleryStore.share(this,Collections.singletonList(current()))),actionSize());
  if(!current().video)actions.addView(action("像素检查","search",()->inspect(null)),actionSize());
  actions.addView(action("滤镜库","edit",this::edit),actionSize());
  favorite=action(GalleryStore.favorite(this,current())?"已收藏":"收藏","heart",()->{GalleryStore.favorite(this,current(),!GalleryStore.favorite(this,current()));renderBottom();});
  actions.addView(favorite,actionSize());
  actions.addView(action("更多","more",this::more),actionSize());
  HorizontalScrollView row=new HorizontalScrollView(this);
  row.setFillViewport(true);row.setHorizontalScrollBarEnabled(false);row.addView(actions);bottom.addView(row);
 }
 private LinearLayout.LayoutParams actionSize(){return new LinearLayout.LayoutParams(dp(48),dp(landscape?46:62),1);}
 private View action(String label,String symbol,Runnable run){LinearLayout cell=Ui.column(this);cell.setGravity(Gravity.CENTER);String name=symbol.equals("heart")&&GalleryStore.favorite(this,current())?"heart-filled":symbol;cell.addView(new GalleryGlyph(this,name,Color.WHITE),new LinearLayout.LayoutParams(dp(23),dp(23)));TextView caption=text(label,11,Color.WHITE);caption.setGravity(Gravity.CENTER);LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,dp(23));p.topMargin=dp(4);if(!landscape)cell.addView(caption,p);cell.setContentDescription(label);cell.setBackground(Ui.ripple(this,0x00000000,18));cell.setOnClickListener(v->run.run());return cell;}

 private void closeInspection(){
  if(inspection!=null){inspection.dismiss();inspection=null;}
 }
 private boolean inspect(MotionEvent press){
  if(!viewerActive||image==null||isFinishing()||isDestroyed()||!hasWindowFocus()||items.isEmpty())return false;
  RectF target=image.target;
  float x=press==null?image.getWidth()*.5f:press.getX(),y=press==null?image.getHeight()*.5f:press.getY();
  if(press!=null&&!target.isEmpty()&&!target.contains(x,y))return false;
  double u=target.isEmpty()?.5:((double)x-target.left)/target.width();
  double v=target.isEmpty()?.5:((double)y-target.top)/target.height();
  closeInspection();
  RegionInspection dialog=new RegionInspection(this,current().uri,u,v);
  inspection=dialog;
  dialog.setOnDismissListener(d->{if(inspection==dialog)inspection=null;});
  dialog.show();
  return true;
 }

 private void edit(){
  GalleryStore.Item item=current();if(item.video){externalEdit();return;}
  boolean develop=item.raw||JtlWorker.isJpeg(item.mime,item.name);
  startActivity(new Intent(this,FilterLibraryActivity.class).putExtra("source",item.uri).putExtra("mode",develop?"jtl":"none"));
 }

 private void externalEdit(){try{Intent edit=new Intent(Intent.ACTION_EDIT).setDataAndType(current().uri,current().mime).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION);edit.setClipData(ClipData.newUri(getContentResolver(),current().name,current().uri));startActivity(Intent.createChooser(edit,"编辑"));}catch(ActivityNotFoundException e){Toast.makeText(this,"未找到可用的编辑器",Toast.LENGTH_SHORT).show();}}
 private void more(){GalleryStore.Item item=current();ArrayList<String>labels=new ArrayList<>();if(!item.video){labels.add("滤镜库");if(item.raw)labels.add("原片编辑");}labels.add("用其他应用编辑");labels.add("详细信息");labels.add("用其他应用打开");labels.add(GalleryStore.favorite(this,item)?"取消收藏":"收藏");labels.add("删除");new AlertDialog.Builder(this).setTitle("更多操作").setItems(labels.toArray(new String[0]),(dialog,which)->{String action=labels.get(which);if(action.equals("用其他应用编辑"))externalEdit();else if(action.equals("详细信息"))details();else if(action.equals("删除"))GalleryStore.trash(this,Collections.singletonList(item));else if(action.equals("收藏")||action.equals("取消收藏")){GalleryStore.favorite(this,item,!GalleryStore.favorite(this,item));renderBottom();}else if(action.equals("用其他应用打开")){try{startActivity(new Intent(Intent.ACTION_VIEW).setDataAndType(item.uri,item.mime).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));}catch(ActivityNotFoundException e){Toast.makeText(this,"没有可用的查看器",Toast.LENGTH_SHORT).show();}}else if(action.equals("原片编辑"))startActivity(new Intent(this,EditorActivity.class).putExtra("source",item.uri).putExtra("name",item.name));else edit();}).show();}
 private void details(){GalleryStore.Item item=current();String message="名称\n"+item.name+"\n\n类型\n"+item.mime+"\n\n大小\n"+item.size()+"\n\n时间\n"+new SimpleDateFormat("yyyy年M月d日 HH:mm:ss",Locale.CHINA).format(new Date(item.time))+"\n\n相册\n"+item.folder+"\n\n分辨率\n"+item.width+" × "+item.height+(item.video?"\n\n时长\n"+item.duration():"");new AlertDialog.Builder(this).setTitle("详细信息").setMessage(message).setPositiveButton("关闭",null).show();}
 private void page(int delta){int next=index+delta;if(next<0||next>=items.size()){image.animate().translationX(0).setDuration(150).start();return;}index=next;show();}
 private void toggleChrome(){chrome=!chrome;if(landscape){top.setVisibility(chrome?View.VISIBLE:View.GONE);return;}top.animate().alpha(chrome?1:0).setDuration(150).start();bottom.animate().alpha(chrome?1:0).setDuration(150).start();top.setVisibility(chrome?View.VISIBLE:View.INVISIBLE);bottom.setVisibility(chrome?View.VISIBLE:View.INVISIBLE);}
 @Override protected void onActivityResult(int request,int result,Intent data){super.onActivityResult(request,result,data);if(request==811&&result==RESULT_OK){ArrayList<GalleryStore.Item>remaining=new ArrayList<>(items);remaining.remove(index);items=remaining;GalleryStore.viewer=remaining;if(items.isEmpty())finish();else show();}}
 final class Zoom extends View{
  Bitmap bitmap;
  final Paint paint=new Paint(Paint.ANTI_ALIAS_FLAG|Paint.FILTER_BITMAP_FLAG);
  final RectF target=new RectF();
  final GalleryJpegDetail detail;
  final int sourceEdge;
  float zoom=1,dx,dy,downX,downY,lastX,lastY;
  boolean scaling,moved,inspecting;
  final GestureDetector taps;
  final ScaleGestureDetector scale;

  Zoom(GalleryStore.Item item){
   super(GalleryViewerActivity.this);
   detail=GalleryJpegDetail.supports(item)?new GalleryJpegDetail(this,item,jpegWorker):null;
   sourceEdge=Math.max(item.width,item.height);
   taps=new GestureDetector(GalleryViewerActivity.this,new GestureDetector.SimpleOnGestureListener(){
    public boolean onDown(MotionEvent e){return true;}
    public boolean onSingleTapConfirmed(MotionEvent e){if(image==Zoom.this)toggleChrome();return true;}
    public void onLongPress(MotionEvent e){if(image==Zoom.this&&!scaling&&!moved)inspecting=inspect(e);}
    public boolean onDoubleTap(MotionEvent e){
     if(zoom>1.05f){zoom=1;dx=dy=0;updateTransform();}
     else zoomAt(doubleTapZoom(),e.getX(),e.getY());
     return true;
    }
   });
   scale=new ScaleGestureDetector(GalleryViewerActivity.this,new ScaleGestureDetector.SimpleOnScaleGestureListener(){
    public boolean onScaleBegin(ScaleGestureDetector d){scaling=true;moved=false;return true;}
    public boolean onScale(ScaleGestureDetector d){
     float maxZoom=Math.max(8,doubleTapZoom());
     zoomAt(Math.max(1,Math.min(maxZoom,zoom*d.getScaleFactor())),d.getFocusX(),d.getFocusY());
     return true;
    }
    public void onScaleEnd(ScaleGestureDetector d){scaling=false;}
   });
  }
  private float fit(){
   return Math.min(getWidth()/(float)bitmap.getWidth(),getHeight()/(float)bitmap.getHeight());
  }
  private float doubleTapZoom(){
   if(detail==null||bitmap==null||sourceEdge<=0||fit()<=0)return 3;
   float fittedEdge=Math.max(bitmap.getWidth(),bitmap.getHeight())*fit();
   return Math.max(2,sourceEdge/fittedEdge);
  }
  private void zoomAt(float next,float x,float y){
   float ratio=next/zoom;
   dx=(dx+getWidth()/2f-x)*ratio-(getWidth()/2f-x);
   dy=(dy+getHeight()/2f-y)*ratio-(getHeight()/2f-y);
   zoom=next;
   updateTransform();
  }
  private void updateTransform(){
   if(bitmap==null||getWidth()==0||getHeight()==0)return;
   float scale=fit()*zoom,w=bitmap.getWidth()*scale,h=bitmap.getHeight()*scale;
   float limitX=Math.max(0,(w-getWidth())/2),limitY=Math.max(0,(h-getHeight())/2);
   dx=Math.max(-limitX,Math.min(limitX,dx));
   dy=Math.max(-limitY,Math.min(limitY,dy));
   target.set((getWidth()-w)/2+dx,(getHeight()-h)/2+dy,(getWidth()+w)/2+dx,(getHeight()+h)/2+dy);
   if(detail!=null)detail.update(target,bitmap,getWidth(),getHeight());
   invalidate();
  }
  void setBitmap(Bitmap b){bitmap=b;updateTransform();}
  void closeDetail(){if(detail!=null)detail.close();}
  @Override protected void onSizeChanged(int w,int h,int oldW,int oldH){super.onSizeChanged(w,h,oldW,oldH);updateTransform();}
  @Override protected void onDraw(Canvas c){
   super.onDraw(c);
   if(bitmap==null)return;
   c.drawBitmap(bitmap,null,target,paint);
   if(detail!=null)detail.draw(c,target,paint);
  }
  public boolean onTouchEvent(MotionEvent e){
   if(e.getActionMasked()==MotionEvent.ACTION_DOWN)inspecting=false;
   // A long press can leave its original pointer stream in the gallery window.
   if(inspecting)return true;
   scale.onTouchEvent(e);taps.onTouchEvent(e);switch(e.getActionMasked()){case MotionEvent.ACTION_DOWN:downX=lastX=e.getX();downY=lastY=e.getY();moved=false;break;case MotionEvent.ACTION_POINTER_UP:if(e.getPointerCount()==2){int remaining=1-e.getActionIndex();lastX=e.getX(remaining);lastY=e.getY(remaining);}break;case MotionEvent.ACTION_MOVE:if(e.getPointerCount()>1||scaling)break;float x=e.getX(),y=e.getY();if(zoom>1.05f){dx+=x-lastX;dy+=y-lastY;updateTransform();}else if(Math.abs(y-downY)>dp(12)&&Math.abs(y-downY)>Math.abs(x-downX)*1.2f){setTranslationY(y-downY);setAlpha(Math.max(.4f,1-Math.abs(y-downY)/getHeight()));moved=true;}else if(Math.abs(x-downX)>dp(16)){setTranslationX((x-downX)*.65f);moved=true;}lastX=x;lastY=y;break;case MotionEvent.ACTION_UP:if(zoom<=1.05f&&moved){float vx=e.getX()-downX,vy=e.getY()-downY;if(Math.abs(vy)>dp(110)&&Math.abs(vy)>Math.abs(vx)*1.2f){finish();return true;}if(Math.abs(vx)>dp(70)&&Math.abs(vx)>Math.abs(vy)){page(vx<0?1:-1);return true;}}animate().translationX(0).translationY(0).alpha(1).setDuration(180).start();break;case MotionEvent.ACTION_CANCEL:animate().translationX(0).translationY(0).alpha(1).setDuration(150).start();break;}return true;}
 }
}
