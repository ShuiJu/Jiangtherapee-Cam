package com.prismraw.camera;

import android.app.*;
import android.content.*;
import android.database.ContentObserver;
import android.graphics.*;
import android.net.Uri;
import android.os.*;
import android.provider.MediaStore;
import android.text.*;
import android.view.*;
import android.widget.*;
import java.util.*;
import java.util.concurrent.*;

/** Photo timeline, collections and search. Cells are recycled; pixels stay read-only. */
public final class GalleryActivity extends Activity {
 private static final int IMPORT_JTL_PHOTO=812;
 private boolean landscape;
 private int gridColumns(){
  if(!landscape || columns==-1)return columns;
  android.content.res.Configuration config=getResources().getConfiguration();
  int target=Math.max(88,Math.min(150,(config.screenHeightDp-106)/2));
  return Math.max(5,(config.screenWidthDp+target-1)/target)+(columns==4?1:0);
 }
 private int albumColumns(){return landscape?Math.max(4,gridColumns()/2):2;}
 private final Handler main=new Handler(Looper.getMainLooper());private final ExecutorService io=Executors.newSingleThreadExecutor();
 private GalleryImages images;private FrameLayout root;private LinearLayout content,heading,tools,bottom;private TextView title,subtitle,empty;private ListView list;private Adapter adapter;private EditText search;private LinearLayout developBar;private LinearLayout historyBox;
 private List<GalleryStore.Item>all=Collections.emptyList(),visible=Collections.emptyList();private List<Row>rows=Collections.emptyList();private List<Album>albums=Collections.emptyList();
 private final LinkedHashSet<String>selected=new LinkedHashSet<>();private String tab="photos",bucket="",query="",mediaFilter="all";private int columns=3,epoch;private boolean selecting,loading,dragging,dragAdd;private int anchor=-1,lastDrag=-1;private HashSet<String>dragBefore;private float pinchStart;private ScaleGestureDetector pinch;private ContentObserver observer;
 static final int BG=0xfffafafa,INK=0xff111827,MUTED=0xff737780,LINE=0xffe8e8eb,ACCENT=0xff2878ef;
 private int dp(float n){return Ui.dp(this,n);}private TextView text(String s,int size,int color){return Ui.text(this,s,size,color);}
 private static final class Row {final String title;final int first,count;final int[]indices;final float sumAspect;Row(String s,int f,int n){title=s;first=f;count=n;indices=new int[n];for(int i=0;i<n;i++)indices[i]=f+i;sumAspect=n;}Row(int[]ids,float sum){title=null;indices=ids;first=ids[0];count=ids.length;sumAspect=sum;}}
 private static final class Album {final String id,name;final ArrayList<GalleryStore.Item>items=new ArrayList<>();Album(String i,String n){id=i;name=n;}}
 @Override public void onCreate(Bundle state){super.onCreate(state);landscape=getResources().getConfiguration().orientation==android.content.res.Configuration.ORIENTATION_LANDSCAPE;images=new GalleryImages(this);if(state!=null){tab=state.getString("tab","photos");bucket=state.getString("bucket","");query=state.getString("query","");mediaFilter=state.getString("mediaFilter","all");columns=state.getInt("columns",3);ArrayList<String>saved=state.getStringArrayList("selected");if(saved!=null)selected.addAll(saved);selecting=state.getBoolean("selecting");}else columns=getSharedPreferences("gallery-ui",0).getInt("columns",3);build();observer=new ContentObserver(main){public void onChange(boolean self){main.removeCallbacks(reload);main.postDelayed(reload,450);}};getContentResolver().registerContentObserver(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,true,observer);getContentResolver().registerContentObserver(MediaStore.Video.Media.EXTERNAL_CONTENT_URI,true,observer);}
 @Override protected void onResume(){super.onResume();load();}
 @Override protected void onDestroy(){epoch++;main.removeCallbacksAndMessages(null);getContentResolver().unregisterContentObserver(observer);images.close();io.shutdownNow();super.onDestroy();}
 @Override protected void onSaveInstanceState(Bundle s){super.onSaveInstanceState(s);s.putString("tab",tab);s.putString("bucket",bucket);s.putString("query",query);s.putString("mediaFilter",mediaFilter);s.putInt("columns",columns);s.putStringArrayList("selected",new ArrayList<>(selected));s.putBoolean("selecting",selecting);}
 private final Runnable reload=()->load();
 private void build(){Ui.window(this,false);getWindow().setStatusBarColor(BG);getWindow().setNavigationBarColor(BG);root=new FrameLayout(this);root.setBackgroundColor(BG);content=Ui.column(this);Ui.insets(this,content,0);root.addView(content,new FrameLayout.LayoutParams(-1,-1));
  heading=Ui.column(this);if(!landscape)heading.setPadding(dp(18),dp(5),dp(18),dp(10));LinearLayout bar=Ui.row(this);bar.addView(icon("back","返回相机",()->onBackPressed()),new LinearLayout.LayoutParams(dp(42),dp(44)));title=text("照片",32,INK);title.setTypeface(Typeface.create("sans-serif",Typeface.NORMAL));title.setSingleLine();title.setEllipsize(TextUtils.TruncateAt.END);bar.addView(title,new LinearLayout.LayoutParams(0,dp(landscape?46:55),1));
  bottom=Ui.column(this);developBar=Ui.row(this);
  if(landscape){
   bar.addView(bottom,new LinearLayout.LayoutParams(dp(Math.min(314,getResources().getConfiguration().screenWidthDp/2)),dp(46)));
   bar.addView(developBar);
  }
  bar.addView(icon("check","选择照片",()->{selecting=!selecting;selected.clear();renderSelection();}),new LinearLayout.LayoutParams(dp(44),dp(44)));bar.addView(icon("more","相册选项",this::options),new LinearLayout.LayoutParams(dp(44),dp(44)));heading.addView(bar);subtitle=text("",12,MUTED);subtitle.setPadding(dp(44),0,0,dp(4));if(!landscape)heading.addView(subtitle);content.addView(heading);if(!landscape){developBar.setPadding(dp(18),0,dp(18),dp(10));content.addView(developBar);}
  tools=Ui.column(this);content.addView(tools);if(!GalleryStore.images(this)||!GalleryStore.videos(this)){
   if(landscape){TextView grant=text("授权",14,ACCENT);grant.setGravity(Gravity.CENTER);grant.setOnClickListener(v->GalleryStore.request(this));bar.addView(grant,new LinearLayout.LayoutParams(dp(48),dp(44)));}
   else permissionBanner();
  }if(tab.equals("search"))searchBar();
  FrameLayout area=new FrameLayout(this);list=new ListView(this);list.setDivider(null);list.setDividerHeight(0);list.setClipToPadding(false);list.setPadding(dp(8),0,dp(8),dp(14));list.setFastScrollEnabled(true);list.setVerticalScrollBarEnabled(false);list.setOverScrollMode(View.OVER_SCROLL_IF_CONTENT_SCROLLS);adapter=new Adapter();list.setAdapter(adapter);area.addView(list,new FrameLayout.LayoutParams(-1,-1));empty=text("正在读取照片",15,MUTED);empty.setGravity(Gravity.CENTER);empty.setPadding(dp(32),dp(20),dp(32),dp(20));area.addView(empty,new FrameLayout.LayoutParams(-1,-1));content.addView(area,new LinearLayout.LayoutParams(-1,0,1));
  if(!landscape){bottom.setPadding(dp(14),dp(5),dp(14),dp(10));content.addView(bottom);}renderSelection();
  pinch=new ScaleGestureDetector(this,new ScaleGestureDetector.SimpleOnScaleGestureListener(){public boolean onScaleBegin(ScaleGestureDetector d){pinchStart=d.getCurrentSpan();return !tab.equals("albums");}public boolean onScale(ScaleGestureDetector d){return true;}public void onScaleEnd(ScaleGestureDetector d){float scale=d.getCurrentSpan()/Math.max(1,pinchStart);if(scale>1.13f)setColumns(columns==4?3:-1);else if(scale<.88f)setColumns(columns==-1?3:4);}});
  list.setOnTouchListener((view,event)->{pinch.onTouchEvent(event);if(pinch.isInProgress())return true;if(event.getActionMasked()==MotionEvent.ACTION_DOWN){dragging=false;anchor=-1;}else if(event.getActionMasked()==MotionEvent.ACTION_MOVE&&dragging){dragAt(event.getX(),event.getY());if(event.getY()<dp(50))list.smoothScrollBy(-dp(36),70);else if(event.getY()>list.getHeight()-dp(60))list.smoothScrollBy(dp(36),70);return true;}else if(event.getActionMasked()==MotionEvent.ACTION_UP||event.getActionMasked()==MotionEvent.ACTION_CANCEL){boolean was=dragging;dragging=false;anchor=-1;return was;}return false;});
  setContentView(root);
 }
 private View icon(String glyph,String description,Runnable run){View v;if(glyph.equals("close")){FrameLayout box=new FrameLayout(this);FrameLayout.LayoutParams p=new FrameLayout.LayoutParams(dp(20),dp(20),Gravity.CENTER);box.addView(new GalleryGlyph(this,"close",MUTED),p);box.setOnClickListener(x->run.run());v=box;}else v=Ui.iconButton(this,glyph,description,false,x->run.run());v.setBackground(Ui.ripple(this,BG,24));v.setContentDescription(description);return v;}
 private void permissionBanner(){LinearLayout line=Ui.row(this);line.setPadding(dp(20),dp(5),dp(14),dp(10));TextView hint=text(GalleryStore.partial(this)?"当前仅显示已授权的照片和视频":"允许访问相册，浏览照片和视频",12,MUTED);line.addView(hint,new LinearLayout.LayoutParams(0,-2,1));Button grant=Ui.button(this,GalleryStore.partial(this)?"管理授权":"允许访问",false,false,v->GalleryStore.request(this));line.addView(grant,new LinearLayout.LayoutParams(-2,dp(42)));tools.addView(line);}
 @Override public void onRequestPermissionsResult(int code,String[]p,int[]r){super.onRequestPermissionsResult(code,p,r);if(code==810){build();load();}}
 private void searchBar(){LinearLayout searchLine=Ui.row(this);searchLine.setPadding(dp(20),0,dp(20),dp(12));search=new EditText(this);search.setSingleLine(true);search.setTextSize(16);search.setTextColor(INK);search.setHintTextColor(MUTED);search.setHint("搜索名称、相册、时间");search.setContentDescription("搜索照片");search.setPadding(dp(16),0,dp(16),0);search.setBackground(Ui.shape(this,0xffededf0,16));search.setText(query);searchLine.addView(search,new LinearLayout.LayoutParams(0,dp(48),1));View clear=icon("close","清空搜索",()->{query="";search.setText("");});searchLine.addView(clear,new LinearLayout.LayoutParams(dp(42),dp(48)));tools.addView(searchLine);LinearLayout filters=Ui.row(this);filters.setPadding(dp(20),0,dp(20),dp(10));for(String id:new String[]{"all","photo","video"}){String name=id.equals("all")?"全部":id.equals("photo")?"照片":"视频";TextView chip=text(name,14,mediaFilter.equals(id)?INK:MUTED);chip.setGravity(Gravity.CENTER);chip.setBackground(Ui.ripple(this,mediaFilter.equals(id)?0xffe4e5e9:BG,16));filters.addView(chip,new LinearLayout.LayoutParams(dp(78),dp(36)));chip.setOnClickListener(v->{mediaFilter=id;build();filter();});}if(landscape)searchLine.addView(filters);else tools.addView(filters);historyBox=Ui.column(this);historyBox.setPadding(dp(22),dp(4),dp(22),dp(8));if(!landscape)tools.addView(historyBox);renderHistory();search.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int start,int count,int after){}public void onTextChanged(CharSequence s,int start,int before,int count){query=s.toString();renderHistory();main.removeCallbacks(searchChanged);main.postDelayed(searchChanged,140);}public void afterTextChanged(Editable e){}});search.setOnEditorActionListener((v,action,event)->{if(!query.trim().isEmpty()){String old=getSharedPreferences("gallery-ui",0).getString("recent","");LinkedHashSet<String>history=new LinkedHashSet<>();history.add(query.trim());history.addAll(Arrays.asList(old.split("\n")));StringBuilder b=new StringBuilder();int count=0;for(String q:history)if(!q.isEmpty()&&count++<8)b.append(q).append('\n');getSharedPreferences("gallery-ui",0).edit().putString("recent",b.toString()).apply();renderHistory();}return false;});}
 private void renderHistory(){if(historyBox==null||!tab.equals("search"))return;historyBox.removeAllViews();historyBox.setVisibility(query.isEmpty()?View.VISIBLE:View.GONE);if(!query.isEmpty())return;LinkedHashSet<String>history=new LinkedHashSet<>();for(String entry:getSharedPreferences("gallery-ui",0).getString("recent","").split("\\n"))if(!entry.isEmpty())history.add(entry);if(!history.isEmpty()){LinearLayout line=Ui.row(this);line.addView(text("最近搜索",14,MUTED),new LinearLayout.LayoutParams(0,dp(34),1));TextView clear=text("清空",13,MUTED);clear.setPadding(dp(15),0,0,0);clear.setOnClickListener(v->{getSharedPreferences("gallery-ui",0).edit().remove("recent").apply();renderHistory();});line.addView(clear);historyBox.addView(line);}LinearLayout entries=Ui.row(this);for(String term:history){if(entries.getChildCount()==3)break;TextView chip=text(term,13,INK);chip.setPadding(dp(12),0,dp(12),0);chip.setBackground(Ui.ripple(this,0xffeeeeef,15));LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-2,dp(32));p.rightMargin=dp(8);entries.addView(chip,p);chip.setOnClickListener(v->search.setText(term));chip.setOnLongClickListener(v->{history.remove(term);StringBuilder b=new StringBuilder();for(String q:history)b.append(q).append('\n');getSharedPreferences("gallery-ui",0).edit().putString("recent",b.toString()).apply();renderHistory();return true;});}if(entries.getChildCount()>0)historyBox.addView(entries);}
 private final Runnable searchChanged=()->filter();
 private void load(){
  if(loading){main.removeCallbacks(reload);main.postDelayed(reload,450);return;}
  loading=true;
  final int token=++epoch;
  boolean first=all.isEmpty() && tab.equals("photos") && !selecting;
  Context app=getApplicationContext();
  io.execute(()->{
   DevelopQueue.linkKnownResults(app);
   if(first){
    List<GalleryStore.Item> page=GalleryStore.load(app,36);
    runOnUiThread(()->{if(!isDestroyed() && token==epoch && !page.isEmpty()){all=page;filter();}});
   }
   if(Thread.currentThread().isInterrupted())return;
   List<GalleryStore.Item> result=GalleryStore.load(app);
   runOnUiThread(()->{
    if(isDestroyed() || token!=epoch)return;
    loading=false;all=result;
    if(!selected.isEmpty()){
     HashSet<String>valid=new HashSet<>();
     for(GalleryStore.Item item:all)valid.add(item.key());
     selected.retainAll(valid);
    }
    filter();
   });
  });
 }
 private void filter(){int columns=gridColumns();ArrayList<GalleryStore.Item> result=new ArrayList<>();for(GalleryStore.Item item:all){if(bucket.equals("favorites")&&!GalleryStore.favorite(this,item))continue;if(!bucket.isEmpty()&&!bucket.equals("favorites")&&!bucket.equals(item.bucket))continue;if(tab.equals("search")&&(!GalleryStore.matches(item,query)||mediaFilter.equals("photo")&&item.video||mediaFilter.equals("video")&&!item.video))continue;result.add(item);}visible=result;
  if(tab.equals("albums")&&bucket.isEmpty()){LinkedHashMap<String,Album> map=new LinkedHashMap<>();Album favorites=new Album("favorites","收藏");for(GalleryStore.Item item:all){if(GalleryStore.favorite(this,item))favorites.items.add(item);Album a=map.get(item.bucket);if(a==null){a=new Album(item.bucket,item.folder);map.put(item.bucket,a);}a.items.add(item);}ArrayList<Album> list=new ArrayList<>();list.add(favorites);list.addAll(map.values());albums=list;}
  ArrayList<Row> out=new ArrayList<>();if(tab.equals("albums")&&bucket.isEmpty()){for(int i=0;i<albums.size();i+=albumColumns())out.add(new Row(null,i,Math.min(albumColumns(),albums.size()-i)));}else{for(int dayStart=0;dayStart<visible.size();){String day=visible.get(dayStart).dayCaption;int dayEnd=dayStart+1;while(dayEnd<visible.size()&&visible.get(dayEnd).dayCaption.equals(day))dayEnd++;out.add(new Row(day,dayStart,0));if(columns==-1){float[]aspects=new float[dayEnd-dayStart];for(int j=0;j<aspects.length;j++)aspects[j]=visible.get(dayStart+j).aspect;List<int[]>packed=GalleryPacking.mosaic(aspects);for(int r=0;r<packed.size();r++){int[]ids=packed.get(r).clone();float sum=0;for(int j=0;j<ids.length;j++){sum+=aspects[ids[j]];ids[j]+=dayStart;}if(r==packed.size()-1)sum=Math.max(2.15f,sum);out.add(new Row(ids,sum));}}else for(int at=dayStart;at<dayEnd;at+=columns)out.add(new Row(null,at,Math.min(columns,dayEnd-at)));dayStart=dayEnd;}}

  rows=out;adapter.notifyDataSetChanged();empty.setVisibility(rows.isEmpty()?View.VISIBLE:View.GONE);empty.setText(loading?"正在读取照片":tab.equals("search")&&!query.isEmpty()?"没有匹配「"+query+"」的照片\n试试名称、相册或时间，如「去年 3月」":"没有找到照片或视频");renderSelection();
 }
 private void renderSelection(){if(title==null)return;renderDevelop();String titleText=tab.equals("albums")?bucket.isEmpty()?"相册":bucket.equals("favorites")?"收藏":visible.isEmpty()?"相册":visible.get(0).folder:tab.equals("search")?"搜索":"照片";title.setTextSize(landscape?17:selecting?22:30);title.setText(selecting?"已选 "+selected.size()+" 项":titleText);subtitle.setText(selecting?"长按后拖动，可连续选择":(tab.equals("albums")&&bucket.isEmpty()?albums.size()+" 个相册":visible.size()+" 项"));bottom.removeAllViews();
  if(selecting){LinearLayout actions=Ui.row(this);String[]labels={"取消","全选","分享","收藏","删除"};for(String label:labels){TextView t=text(label,14,label.equals("删除")?0xffd94747:INK);t.setGravity(Gravity.CENTER);t.setContentDescription(label);actions.addView(t,new LinearLayout.LayoutParams(0,dp(landscape?46:55),1));t.setOnClickListener(v->{if(label.equals("取消")){selecting=false;selected.clear();renderSelection();adapter.notifyDataSetChanged();}else if(label.equals("全选")){boolean allSelected=selected.size()==visible.size();selected.clear();if(!allSelected)for(GalleryStore.Item item:visible)selected.add(item.key());renderSelection();adapter.notifyDataSetChanged();}else if(label.equals("分享"))GalleryStore.share(this,selectedItems());else if(label.equals("收藏")){for(GalleryStore.Item item:selectedItems())GalleryStore.favorite(this,item,true);Toast.makeText(this,"已收藏 "+selected.size()+" 项",Toast.LENGTH_SHORT).show();selecting=false;selected.clear();filter();}else GalleryStore.trash(this,selectedItems());});}bottom.addView(actions);return;}
  LinearLayout pill=Ui.row(this);pill.setPadding(dp(5),dp(4),dp(5),dp(4));pill.setElevation(dp(3));pill.setBackground(Ui.shape(this,0xfff0f0f2,32));for(String id:new String[]{"albums","photos","search"}){String label=id.equals("albums")?"相册":id.equals("photos")?"照片":"搜索";TextView t=text(label,15,tab.equals(id)?INK:MUTED);t.setGravity(Gravity.CENTER);t.setBackground(Ui.ripple(this,tab.equals(id)?Color.WHITE:0x00ffffff,25));t.setContentDescription(label+"标签");pill.addView(t,new LinearLayout.LayoutParams(0,dp(landscape?38:49),1));t.setOnClickListener(v->{if(tab.equals(id)&&bucket.isEmpty()){list.smoothScrollToPosition(0);return;}tab=id;bucket="";selected.clear();selecting=false;build();filter();});}LinearLayout.LayoutParams layout=new LinearLayout.LayoutParams(landscape?-1:dp(288),dp(landscape?46:57));layout.gravity=Gravity.CENTER_HORIZONTAL;bottom.addView(pill,layout);
 }
 private void renderDevelop(){
  if(developBar==null)return;
  developBar.setVisibility(selecting?View.GONE:View.VISIBLE);
  if(developBar.getChildCount()>0)return;
  TextView button=text(landscape?"JTL显影":"开始JTL显影",14,ACCENT);
  button.setGravity(Gravity.CENTER);
  button.setPadding(dp(12),0,dp(12),0);
  button.setBackground(Ui.ripple(this,0xffe9f1ff,12));
  LinearLayout.LayoutParams layout=new LinearLayout.LayoutParams(-2,dp(42));
  developBar.addView(button,layout);
  button.setOnClickListener(v->importJtlPhoto());
 }
 private void importJtlPhoto(){
  Intent picker=new Intent(Intent.ACTION_OPEN_DOCUMENT)
    .addCategory(Intent.CATEGORY_OPENABLE).setType("*/*");
  try{startActivityForResult(picker,IMPORT_JTL_PHOTO);}
  catch(ActivityNotFoundException e){Toast.makeText(this,"未找到可用的文件管理器",Toast.LENGTH_SHORT).show();}
 }
 private List<GalleryStore.Item>selectedItems(){ArrayList<GalleryStore.Item>items=new ArrayList<>();for(GalleryStore.Item item:all)if(selected.contains(item.key()))items.add(item);return items;}
 private void options(){String[]labels={"选择","照片布局","滤镜库","返回相机","JCam 11.3 设置"};new AlertDialog.Builder(this).setItems(labels,(d,which)->{if(which==0){selecting=true;renderSelection();}else if(which==1)new AlertDialog.Builder(this).setTitle("照片布局").setItems(new String[]{"按原比例排列",landscape?"标准网格":"3列",landscape?"紧凑网格":"4列"},(dialog,i)->setColumns(new int[]{-1,3,4}[i])).show();else if(which==2)startActivity(new Intent(this,FilterLibraryActivity.class));else if(which==3)Ui.navigate(this,"camera");else Ui.navigate(this,"settings");}).show();}
 private void setColumns(int count){if(count!=-1&&count!=3&&count!=4)return;int pos=list.getFirstVisiblePosition();int first=pos<rows.size()?rows.get(pos).first:0;columns=count;getSharedPreferences("gallery-ui",0).edit().putInt("columns",count).apply();filter();for(int i=0;i<rows.size();i++)if(rows.get(i).title==null){boolean found=false;for(int id:rows.get(i).indices)if(id==first)found=true;if(found){list.setSelection(i);break;}}}
 @Override protected void onActivityResult(int request,int result,Intent data){
  super.onActivityResult(request,result,data);
  if(result!=RESULT_OK)return;
  if(request==811){selected.clear();selecting=false;load();return;}
  if(request!=IMPORT_JTL_PHOTO||data==null||data.getData()==null)return;
  Uri photo=data.getData();
  startActivity(new Intent(this,ColorActivity.class).setData(photo)
    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION).putExtra("source",photo));
 }
 @Override public void onBackPressed(){if(selecting){selecting=false;selected.clear();renderSelection();adapter.notifyDataSetChanged();}else if(!bucket.isEmpty()){bucket="";filter();}else Ui.navigate(this,"camera");}
 private void toggle(GalleryStore.Item item){if(!selected.add(item.key()))selected.remove(item.key());renderSelection();adapter.notifyDataSetChanged();}
 private void dragAt(float x,float y){int position=list.pointToPosition((int)x,(int)y);if(position<0||position>=rows.size())return;Row row=rows.get(position);if(row.title!=null||row.count==0)return;View rowView=list.getChildAt(position-list.getFirstVisiblePosition());int col=-1;if(rowView instanceof LinearLayout){LinearLayout line=(LinearLayout)rowView;for(int i=0;i<row.count;i++){View cell=line.getChildAt(i);if(x>=cell.getLeft()&&x<cell.getRight()){col=i;break;}}}if(col<0)return;int index=row.indices[col];if(index==lastDrag)return;lastDrag=index;selected.clear();selected.addAll(dragBefore);for(int i=Math.min(anchor,index);i<=Math.max(anchor,index)&&i<visible.size();i++)if(dragAdd)selected.add(visible.get(i).key());else selected.remove(visible.get(i).key());renderSelection();adapter.notifyDataSetChanged();}
 private final class Adapter extends BaseAdapter{
  public int getCount(){return rows.size();}public Object getItem(int i){return rows.get(i);}public long getItemId(int i){return i;}public int getViewTypeCount(){return 3;}public int getItemViewType(int p){return rows.get(p).title!=null?0:tab.equals("albums")&&bucket.isEmpty()?2:1;}
  public View getView(int position,View recycled,android.view.ViewGroup parent){int columns=gridColumns();Row row=rows.get(position);if(row.title!=null){TextView label=recycled instanceof TextView?(TextView)recycled:text("",20,INK);label.setText(row.title);label.setTypeface(Typeface.create("sans-serif-medium",Typeface.NORMAL));label.setTextSize(landscape?15:20);label.setPadding(dp(13),dp(landscape?3:22),dp(8),dp(landscape?3:12));label.setMinHeight(dp(landscape?30:62));label.setOnClickListener(v->{if(selecting){int end=row.first;while(end<visible.size()&&visible.get(end).dayCaption.equals(row.title))selected.add(visible.get(end++).key());renderSelection();notifyDataSetChanged();}});return label;}
   if(getItemViewType(position)==2){LinearLayout line=Ui.row(GalleryActivity.this);line.setPadding(dp(10),dp(8),dp(10),dp(12));for(int c=0;c<albumColumns();c++){LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(0,-2,1);p.setMargins(dp(7),0,dp(7),0);if(c>=row.count){line.addView(new View(GalleryActivity.this),p);continue;}Album album=albums.get(row.first+c);LinearLayout tile=Ui.column(GalleryActivity.this);FrameLayout cover=new FrameLayout(GalleryActivity.this);cover.setBackground(Ui.shape(GalleryActivity.this,0xffe9e9ed,18));cover.setClipToOutline(true);ImageView image=new ImageView(GalleryActivity.this);image.setScaleType(ImageView.ScaleType.CENTER_CROP);cover.addView(image,new FrameLayout.LayoutParams(-1,-1));if(!album.items.isEmpty())images.load(image,album.items.get(0),400);if(album.id.equals("favorites")){TextView heart=text("♥",34,Color.WHITE);heart.setGravity(Gravity.CENTER);heart.setShadowLayer(dp(5),0,0,0x66000000);cover.addView(heart,new FrameLayout.LayoutParams(-1,-1));}int size=Math.max(dp(90),(getResources().getDisplayMetrics().widthPixels-dp(60))/albumColumns());if(landscape)size=Math.min(size,dp(118));tile.addView(cover,new LinearLayout.LayoutParams(-1,size));TextView name=text(album.name,17,INK);name.setPadding(dp(2),dp(11),0,dp(3));tile.addView(name);tile.addView(text(album.items.size()+" 个项目",13,MUTED));tile.setContentDescription(album.name+"，"+album.items.size()+" 个项目");tile.setOnClickListener(v->{bucket=album.id;filter();list.setSelection(0);});line.addView(tile,p);}return line;}
   LinearLayout line=recycled instanceof LinearLayout?(LinearLayout)recycled:Ui.row(GalleryActivity.this);line.setGravity(Gravity.TOP);int cells=columns==-1?row.count:columns;while(line.getChildCount()>cells)line.removeViewAt(line.getChildCount()-1);int available=(parent.getWidth()>0?parent.getWidth():getResources().getDisplayMetrics().widthPixels)-dp(16);int side=Math.max(dp(30),columns==-1?Math.round(available/row.sumAspect):available/columns);float weight=columns==-1?row.sumAspect:columns;
   if(landscape){
    int max=parent.getHeight()>dp(120)?(parent.getHeight()-dp(30))/2:dp(126);
    side=Math.min(side,max);
    if(columns==-1)weight=Math.max(weight,available/(float)side);
   }
   line.setWeightSum(weight);
   for(int c=0;c<cells;c++){FrameLayout cell;if(c<line.getChildCount())cell=(FrameLayout)line.getChildAt(c);else{cell=new FrameLayout(GalleryActivity.this);line.addView(cell,new LinearLayout.LayoutParams(0,side,1));}if(cell.getChildCount()>0&&cell.getChildAt(0) instanceof ImageView)cell.getChildAt(0).setTag(null);cell.removeAllViews();cell.setPadding(dp(2),dp(2),dp(2),dp(2));cell.setVisibility(c<row.count?View.VISIBLE:View.INVISIBLE);cell.getLayoutParams().height=side;if(c>=row.count)continue;final int index=row.indices[c];GalleryStore.Item item=visible.get(index);((LinearLayout.LayoutParams)cell.getLayoutParams()).weight=columns==-1?item.aspect:1;ImageView image=new ImageView(GalleryActivity.this);image.setScaleType(ImageView.ScaleType.CENTER_CROP);image.setBackgroundColor(0xffe8e8ec);cell.addView(image,new FrameLayout.LayoutParams(-1,-1));images.load(image,item,columns<=3?400:200);DevelopQueue.Entry developing=DevelopQueue.get(GalleryActivity.this,item.uri);if(developing!=null&&developing.pending&&"jtl".equals(developing.mode)){TextView pendingBadge=text("JTL待显影",10,Color.WHITE);pendingBadge.setPadding(dp(5),dp(2),dp(5),dp(2));pendingBadge.setBackground(Ui.shape(GalleryActivity.this,0xaa194a76,4));FrameLayout.LayoutParams bp=new FrameLayout.LayoutParams(-2,-2,Gravity.TOP|Gravity.LEFT);bp.setMargins(dp(5),dp(5),0,0);cell.addView(pendingBadge,bp);}cell.setContentDescription(item.name+(item.video?" 视频":item.raw?" RAW":" 照片"));cell.setOnClickListener(v->{if(selecting)toggle(item);else GalleryStore.open(GalleryActivity.this,visible,index);});cell.setOnLongClickListener(v->{dragBefore=new HashSet<>(selected);dragAdd=!selected.contains(item.key());selecting=true;dragging=true;anchor=lastDrag=index;if(dragAdd)selected.add(item.key());else selected.remove(item.key());v.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS);renderSelection();notifyDataSetChanged();return true;});if(item.video||item.raw){TextView badge=text(item.video?item.duration():"RAW",10,Color.WHITE);badge.setPadding(dp(5),dp(2),dp(5),dp(2));badge.setBackground(Ui.shape(GalleryActivity.this,0x77000000,5));FrameLayout.LayoutParams p=new FrameLayout.LayoutParams(-2,-2,Gravity.BOTTOM|Gravity.RIGHT);p.setMargins(0,0,dp(5),dp(5));cell.addView(badge,p);}if(GalleryStore.favorite(GalleryActivity.this,item)){TextView mark=text("♥",14,Color.WHITE);mark.setShadowLayer(dp(3),0,0,0xff000000);FrameLayout.LayoutParams p=new FrameLayout.LayoutParams(-2,-2,Gravity.BOTTOM|Gravity.LEFT);p.setMargins(dp(6),0,0,dp(4));cell.addView(mark,p);}if(selecting){TextView mark=text(selected.contains(item.key())?"✓":"○",20,selected.contains(item.key())?Color.WHITE:0xfff9f9f9);mark.setGravity(Gravity.CENTER);mark.setBackground(Ui.shape(GalleryActivity.this,selected.contains(item.key())?ACCENT:0x55000000,20));FrameLayout.LayoutParams p=new FrameLayout.LayoutParams(dp(25),dp(25),Gravity.TOP|Gravity.RIGHT);p.setMargins(0,dp(5),dp(5),0);cell.addView(mark,p);if(selected.contains(item.key())){image.setAlpha(.76f);image.setScaleX(.92f);image.setScaleY(.92f);}}}
   return line;
  }
 }
}
