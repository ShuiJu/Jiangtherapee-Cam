package com.prismraw.camera;

import android.Manifest;
import android.app.Activity;
import android.content.*;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.*;

/** Scoped MediaStore metadata. Original media is never rewritten by this index. */
final class GalleryStore {
 static final class Item {
  final Uri uri;final String name,mime,folder,bucket,path;final long bytes,time,duration;final int width,height;final boolean video,raw,color;final String dayCaption,searchText;final float aspect;
  Item(Uri u,String n,String m,String f,String b,String p,long s,long t,long d,int w,int h,boolean v,Dates dates){uri=u;name=n==null?"":n;mime=m==null?(v?"video/*":"image/*"):m;folder=f==null?"未分类":f;bucket=b==null?folder:b;path=p==null?"":p;bytes=s;time=t;duration=d;width=w;height=h;video=v;raw=!v&&(name.toLowerCase(Locale.ROOT).endsWith(".dng")||mime.equals("image/x-adobe-dng"));color=raw&&(path.contains("/ToLeica/")||path.contains("/Leica/"));dates.at(t);dayCaption=dates.caption;aspect=GalleryPacking.aspect(w,h);searchText=(name+" "+folder+" "+mime+" "+path+" "+(video?"视频":"照片 图片")+" "+(raw?"raw dng 原片":"")+" "+dates.search).toLowerCase(Locale.ROOT);}
  String key(){return uri.toString();}
  String size(){return bytes<1048576?String.format(Locale.ROOT,"%.0f KB",bytes/1024.):String.format(Locale.ROOT,"%.1f MB",bytes/1048576.);}
  String duration(){long seconds=duration/1000;return String.format(Locale.ROOT,"%d:%02d",seconds/60,seconds%60);}
 }
 static boolean images(Context c){return Build.VERSION.SDK_INT>=33?c.checkSelfPermission(Manifest.permission.READ_MEDIA_IMAGES)==PackageManager.PERMISSION_GRANTED:c.checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE)==PackageManager.PERMISSION_GRANTED;}
 static boolean videos(Context c){return Build.VERSION.SDK_INT>=33?c.checkSelfPermission(Manifest.permission.READ_MEDIA_VIDEO)==PackageManager.PERMISSION_GRANTED:images(c);}
 static boolean partial(Context c){return Build.VERSION.SDK_INT>=34&&!images(c)&&c.checkSelfPermission("android.permission.READ_MEDIA_VISUAL_USER_SELECTED")==PackageManager.PERMISSION_GRANTED;}
 static void request(Activity a){if(Build.VERSION.SDK_INT>=34)a.requestPermissions(new String[]{Manifest.permission.READ_MEDIA_IMAGES,Manifest.permission.READ_MEDIA_VIDEO,"android.permission.READ_MEDIA_VISUAL_USER_SELECTED"},810);else if(Build.VERSION.SDK_INT>=33)a.requestPermissions(new String[]{Manifest.permission.READ_MEDIA_IMAGES,Manifest.permission.READ_MEDIA_VIDEO},810);else a.requestPermissions(new String[]{Manifest.permission.READ_EXTERNAL_STORAGE},810);}
 private static final class Dates {
  static final DateTimeFormatter FULL=DateTimeFormatter.ofPattern("yyyy年M月d日 EEEE",Locale.CHINA),
    SHORT=DateTimeFormatter.ofPattern("M月d日 EEEE",Locale.CHINA),
    SEARCH=DateTimeFormatter.ofPattern("yyyy年M月d日 yyyy-MM-dd",Locale.ROOT);
  final ZoneId zone=ZoneId.systemDefault();
  final LocalDate today=LocalDate.now(zone),yesterday=today.minusDays(1);
  String caption,search;
  long start,end;
  void at(long time){
   if(time>=start && time<end)return;
   LocalDate d=Instant.ofEpochMilli(time).atZone(zone).toLocalDate();
   start=d.atStartOfDay(zone).toInstant().toEpochMilli();
   end=d.plusDays(1).atStartOfDay(zone).toInstant().toEpochMilli();
   caption=d.equals(today)?"今天":d.equals(yesterday)?"昨天":d.format(d.getYear()==today.getYear()?SHORT:FULL);
   search=d.format(SEARCH);
  }
 }
 static List<Item> load(Context c){return load(c,0);}
 static List<Item> load(Context c,int limit){
  ArrayList<Item> rows=new ArrayList<>();
  read(c,false,rows,limit);
  read(c,true,rows,limit);
  rows.sort((a,b)->{int n=Long.compare(b.time,a.time);return n!=0?n:b.key().compareTo(a.key());});
  return rows;
 }
 private static void read(Context c,boolean video,List<Item> rows,int limit){
  Dates dates=new Dates();
  Uri collection=video?MediaStore.Video.Media.EXTERNAL_CONTENT_URI:MediaStore.Images.Media.EXTERNAL_CONTENT_URI;
  String[]cols={"_id","_display_name","mime_type","_size","datetaken","date_added","width","height","bucket_display_name","bucket_id","relative_path",video?"duration":"orientation"};
  String selection="is_pending=0"+(Build.VERSION.SDK_INT>=30?" AND is_trashed=0":"");
  android.os.Bundle args=new android.os.Bundle();
  args.putString(ContentResolver.QUERY_ARG_SQL_SELECTION,selection);
  args.putString(ContentResolver.QUERY_ARG_SQL_SORT_ORDER,"date_added DESC, _id DESC");
  if(limit>0)args.putInt(ContentResolver.QUERY_ARG_LIMIT,limit);
  int start=rows.size();
  try(Cursor cursor=c.getContentResolver().query(collection,cols,args,null)){
   while(cursor!=null&&(limit==0||rows.size()-start<limit)&&cursor.moveToNext()){
    long date=cursor.getLong(4);if(date<=0)date=cursor.getLong(5)*1000;String relative=cursor.getString(10),folder=cursor.getString(8);if(folder==null||folder.isEmpty()){String[]pieces=(relative==null?"":relative).split("/");folder=pieces.length==0?"未分类":pieces[pieces.length-1];}
    rows.add(new Item(ContentUris.withAppendedId(collection,cursor.getLong(0)),cursor.getString(1),cursor.getString(2),folder,cursor.getString(9),relative,cursor.getLong(3),date,video?cursor.getLong(11):0,!video&&(cursor.getInt(11)==90||cursor.getInt(11)==270)?cursor.getInt(7):cursor.getInt(6),!video&&(cursor.getInt(11)==90||cursor.getInt(11)==270)?cursor.getInt(6):cursor.getInt(7),video,dates));
   }
  }catch(SecurityException ignored){/* Partial access and no-video permission are independent states. */}
 }
 static boolean favorite(Context c,Item item){return PhotoLibrary.favorite(c,item.uri);}
 static void favorite(Context c,Item item,boolean value){PhotoLibrary.favorite(c,item.uri,value);}
 static boolean matches(Item item,String text){
  String query=text.trim().toLowerCase(Locale.ROOT);if(query.isEmpty())return true;String plain=item.searchText;
  Calendar now=Calendar.getInstance(),date=Calendar.getInstance();date.setTimeInMillis(item.time);int year=now.get(Calendar.YEAR);
  if(query.contains("去年")){if(date.get(Calendar.YEAR)!=year-1)return false;query=query.replace("去年","");}else if(query.contains("今年")){if(date.get(Calendar.YEAR)!=year)return false;query=query.replace("今年","");}
  if(query.contains("今天")||query.contains("昨天")){String term=query.contains("今天")?"今天":"昨天";Calendar target=Calendar.getInstance();if(term.equals("昨天"))target.add(Calendar.DAY_OF_YEAR,-1);if(date.get(Calendar.YEAR)!=target.get(Calendar.YEAR)||date.get(Calendar.DAY_OF_YEAR)!=target.get(Calendar.DAY_OF_YEAR))return false;query=query.replace(term,"");}
  java.util.regex.Matcher month=java.util.regex.Pattern.compile("(?<![0-9])([1-9]|1[0-2])月").matcher(query);if(month.find()){if(date.get(Calendar.MONTH)+1!=Integer.parseInt(month.group(1)))return false;query=query.replace(month.group(),"");}
  for(String token:query.trim().split("\\s+"))if(!token.isEmpty()&&!plain.contains(token))return false;return true;
 }
 static void share(Activity a,List<Item> items){if(items.isEmpty())return;ArrayList<Uri> uris=new ArrayList<>();boolean image=false,video=false;for(Item item:items){uris.add(item.uri);image|=!item.video;video|=item.video;}Intent intent=new Intent(items.size()==1?Intent.ACTION_SEND:Intent.ACTION_SEND_MULTIPLE).setType(image&&video?"*/*":video?"video/*":"image/*");if(items.size()==1)intent.putExtra(Intent.EXTRA_STREAM,uris.get(0));else intent.putParcelableArrayListExtra(Intent.EXTRA_STREAM,uris);ClipData clip=ClipData.newUri(a.getContentResolver(),"照片",uris.get(0));for(int i=1;i<uris.size();i++)clip.addItem(new ClipData.Item(uris.get(i)));intent.setClipData(clip);intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);a.startActivity(Intent.createChooser(intent,"分享 "+items.size()+" 项"));}
 static void trash(Activity a,List<Item> items){if(items.isEmpty())return;if(Build.VERSION.SDK_INT<30){android.widget.Toast.makeText(a,"请在系统相册中删除这些项目",android.widget.Toast.LENGTH_SHORT).show();return;}ArrayList<Uri> uris=new ArrayList<>();for(Item item:items)uris.add(item.uri);try{a.startIntentSenderForResult(MediaStore.createTrashRequest(a.getContentResolver(),uris,true).getIntentSender(),811,null,0,0,0);}catch(Exception e){android.widget.Toast.makeText(a,"无法请求删除，原文件已保留",android.widget.Toast.LENGTH_LONG).show();}}
 static volatile List<Item> viewer=Collections.emptyList();
 static void open(Activity a,List<Item> items,int index){viewer=new ArrayList<>(items);a.startActivity(new Intent(a,GalleryViewerActivity.class).putExtra("index",index).putExtra("source",items.get(index).uri.toString()));}
}
