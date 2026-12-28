package com.prismraw.camera;

import android.app.*;
import android.content.*;
import android.database.Cursor;
import android.net.Uri;
import android.provider.OpenableColumns;
import android.widget.Toast;
import org.json.*;

/** Per-original JTL intent survives capture sessions. */
final class DevelopQueue {
 static final String PREF="capture-development";
 static final class Entry {
  final Uri source;final String mode,profile,name,result;final long created;final boolean pending;
  Entry(JSONObject j){source=Uri.parse(j.optString("source"));mode=j.optString("mode");profile=DevelopProfile.select(stored(j));name=j.optString("name","原始 DNG");result=j.optString("result");created=j.optLong("created");pending=j.optBoolean("pending",true);}
  String title(){return "显影此照片";}
 }
 private static SharedPreferences prefs(Context c){return c.getSharedPreferences(PREF,0);}
 private static String stored(JSONObject j){return j.isNull("profile")?null:j.optString("profile","vivid");}
 static String restoreProfile(Activity activity, android.os.Bundle state){
  Intent intent=activity.getIntent();
  Uri source=intent.getParcelableExtra("source");
  Entry entry=get(activity,source);
  return DevelopProfile.select(state==null?null:state.getString("profile"),
      source==null?null:stored(recipe(activity,source)),intent.getStringExtra("profile"),entry==null?null:entry.profile);
 }
 static synchronized void linkKnownResults(Context c){SharedPreferences p=prefs(c);if(p.getBoolean("result-links-v1",false))return;SharedPreferences.Editor out=p.edit();for(Object value:p.getAll().values())if(value instanceof String)try{JSONObject j=new JSONObject((String)value);String result=j.optString("result");if(!result.isEmpty())out.putString(PhotoLibrary.key(Uri.parse(result)),j.toString());}catch(JSONException ignored){}out.putBoolean("result-links-v1",true).apply();}
 static synchronized void captured(Context c,Uri source,String name,String mode,String profile){if(!mode.equals("jtl"))throw new IllegalArgumentException("mode");try{JSONObject j=new JSONObject().put("source",source.toString()).put("name",name).put("mode",mode).put("profile",DevelopProfile.select(profile)).put("created",System.currentTimeMillis()).put("pending",true);prefs(c).edit().putString(PhotoLibrary.key(source),j.toString()).apply();}catch(JSONException e){throw new IllegalStateException(e);}}
 static Entry get(Context c,Uri source){if(source==null)return null;String value=prefs(c).getString(PhotoLibrary.key(source),"");if(value.isEmpty())return null;try{return new Entry(new JSONObject(value));}catch(JSONException e){return null;}}
 static synchronized void completed(Context c,Uri source,Uri result,JSONObject event){
  Entry e=get(c,source);
  if(e==null)return;
  try{
   JSONObject j=new JSONObject(prefs(c).getString(PhotoLibrary.key(source),"{}"));
   // A recovered export can finish after the editor has saved a different recipe.
   String profile=DevelopProfile.select(event.optString("requestedProfile"),stored(recipe(c,source)),e.profile);
   j.put("profile",profile).put("pending",false).put("result",result.toString());
   prefs(c).edit().putString(PhotoLibrary.key(source),j.toString()).putString(PhotoLibrary.key(result),j.toString()).apply();
  }catch(JSONException ignored){}
 }
 static JSONObject recipe(Context c,Uri source){try{return new JSONObject(c.getSharedPreferences("development-edits",0).getString(PhotoLibrary.key(source),"{}"));}catch(JSONException e){return new JSONObject();}}
 static void recipe(Context c,Uri source,String profile,int edge,JSONObject grade){
  if(profile==null||profile.trim().isEmpty()){
   Entry entry=get(c,source);
   profile=DevelopProfile.select(stored(recipe(c,source)),entry==null?null:entry.profile);
  }
  try{JSONObject r=new JSONObject().put("profile",DevelopProfile.select(profile)).put("edge",edge).put("grade",grade);c.getSharedPreferences("development-edits",0).edit().putString(PhotoLibrary.key(source),r.toString()).apply();}catch(JSONException ignored){}}
 static void open(Activity a,Entry e){if(e==null||!"jtl".equals(e.mode))return;try{try(Cursor cursor=a.getContentResolver().query(e.source,new String[]{OpenableColumns.DISPLAY_NAME},null,null,null)){if(cursor==null||!cursor.moveToFirst())throw new IllegalStateException("找不到原始 DNG");}a.startActivity(new Intent(a,ColorActivity.class).putExtra("source",e.source).putExtra("profile",e.profile));}catch(Exception ex){Toast.makeText(a,"无法打开原始 DNG，请检查相册授权或文件是否仍在",Toast.LENGTH_LONG).show();}}
}
