package com.prismraw.camera;

import android.content.*;
import android.database.Cursor;
import android.net.Uri;
import android.provider.MediaStore;
import org.json.JSONException;
import org.json.JSONObject;
import java.util.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

/** Read only own MediaStore collection. Does not decode or mutate RAW pixels. */
final class PhotoLibrary {
    static final class Photo {
        final Uri uri;final String name;final long bytes,date;
        final boolean edited,raw,color;
        final EditRecipe recipe;
        Photo(Context context,Uri u,String n,long b,long d,boolean raw,boolean color){
            this.color=color;
            this.raw=raw;
            uri=u;name=n;bytes=b;date=d;
            String saved=raw?context.getSharedPreferences("recipes",0).getString(key(u),null):null;
            edited=saved!=null;
            EditRecipe loaded=null;
            try{if(raw)loaded=decodeRecipe(saved,u);}catch(JSONException ignored){/* Keep unreadable recipes intact. */}
            recipe=loaded;
        }
    }
    private static EditRecipe decodeRecipe(String saved,Uri source)throws JSONException {
        return saved==null?new EditRecipe():EditRecipe.fromJson(new JSONObject(saved),source.toString());
    }
    static String key(Uri uri){try{byte[] digest=MessageDigest.getInstance("SHA-256").digest(uri.toString().getBytes(StandardCharsets.UTF_8));StringBuilder s=new StringBuilder(64);for(byte b:digest)s.append(Character.forDigit((b>>>4)&15,16)).append(Character.forDigit(b&15,16));return s.toString();}catch(Exception e){throw new IllegalStateException(e);}}
    static boolean edited(Context c,Uri u){return c.getSharedPreferences("recipes",0).contains(key(u));}
    static boolean favorite(Context c,Uri u){return c.getSharedPreferences("favorites",0).getBoolean(key(u),false);}
    static void favorite(Context c,Uri u,boolean value){c.getSharedPreferences("favorites",0).edit().putBoolean(key(u),value).apply();}
    static List<Photo> load(Context context){return load(context,200);}
    static List<Photo> latest(Context context){return load(context,1);}
    private static List<Photo> load(Context context,int limit){
        ArrayList<Photo> photos=new ArrayList<>();
        String[] columns={"_id","_display_name","_size","date_added","relative_path","mime_type"};
        String q="is_pending=0 AND ((relative_path IN (?,?) AND mime_type=?) OR (relative_path IN (?,?) AND mime_type IN (?,?,'image/webp','image/png','image/heif','image/heic','image/avif')) OR (relative_path IN (?,?) AND mime_type IN (?,?)))";
        String[] args={"DCIM/JCam/","DCIM/PrismRAW/","image/x-adobe-dng","Pictures/JCam/","Pictures/PrismRAW/","image/jpeg","image/png",
                "Pictures/JCam/ToLeica/","Pictures/PrismRAW/Leica/","image/x-adobe-dng","image/jpeg"};
        try(Cursor c=context.getContentResolver().query(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,columns,q,args,"date_added DESC, _id DESC")){
            while(c!=null&&c.moveToNext()&&photos.size()<limit){String dir=c.getString(4);
                photos.add(new Photo(context,ContentUris.withAppendedId(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,c.getLong(0)),
                    c.getString(1),c.getLong(2),c.getLong(3)*1000,args[0].equals(dir)||args[1].equals(dir),(args[7].equals(dir)||args[8].equals(dir))&&"image/x-adobe-dng".equals(c.getString(5))));
            }
        }
        return photos;
    }
}
