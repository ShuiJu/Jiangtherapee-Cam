package com.prismraw.camera;

import android.content.Context;
import android.graphics.Bitmap;
import android.os.Build;
import org.json.*;
import java.io.*;
import java.nio.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.*;
import java.util.concurrent.TimeUnit;
import java.util.zip.*;

/** RAW front end + original LeicaFilter parameters, all from this APK. */
final class InstantM9 {
 private static volatile java.lang.Process active;
 static void cancel(){java.lang.Process p=active;if(p!=null)p.destroyForcibly();}
 static {System.loadLibrary("JCamM9");}
 static native void loadRgb(String path,Bitmap bitmap)throws IOException;
 static native void post(Bitmap bitmap,float[] cube,float[] shading)throws IOException;
 static final class Prepared {
  final Bitmap bitmap;final JSONObject receipt;final float[] cube,shading;
  Prepared(Bitmap b,JSONObject r,float[] c,float[] s){bitmap=b;receipt=r;cube=c;shading=s;}
  Bitmap finish(Bitmap b)throws Exception{long start=System.nanoTime();post(b,cube,shading);receipt.put("postSeconds",(System.nanoTime()-start)/1e9);return b;}
 }
 static boolean raw(File input)throws IOException{
  try(InputStream in=new FileInputStream(input)){byte[]b=new byte[4];return in.read(b)==4&&((b[0]=='I'&&b[1]=='I'&&b[2]==42&&b[3]==0)||(b[0]=='M'&&b[1]=='M'&&b[2]==0&&b[3]==42));}
 }
 private static void pipe(InputStream in,OutputStream out)throws IOException{byte[]b=new byte[131072];int n;while((n=in.read(b))!=-1)out.write(b,0,n);}
 private static synchronized File assets(Context c)throws Exception{
  File root=new File(c.getNoBackupFilesDir(),"m9-chain-24"),identity=new File(root,"library-dir");String lib=c.getApplicationInfo().nativeLibraryDir;
  if(identity.isFile()&&lib.equals(new String(Files.readAllBytes(identity.toPath()),StandardCharsets.UTF_8)))return root;
  root.mkdirs();try(ZipInputStream in=new ZipInputStream(c.getAssets().open("m9-runtime.zip"))){ZipEntry item;while((item=in.getNextEntry())!=null){
   File f=new File(root,item.getName());if(!f.getCanonicalPath().startsWith(root.getCanonicalPath()+File.separator))throw new IOException("Invalid M9 asset path");f.getParentFile().mkdirs();if(item.isDirectory())f.mkdirs();else try(OutputStream out=new FileOutputStream(f)){pipe(in,out);}
  }}Files.write(identity.toPath(),lib.getBytes(StandardCharsets.UTF_8));return root;
 }
 static Prepared prepare(Context c,File input,File job,JSONObject settings)throws Exception{
  long start=System.nanoTime();
  File runtime=JtlWorker.install(c),chain=assets(c),config=new File(job,"m9-settings.json");
  Files.write(config.toPath(),settings.toString().getBytes(StandardCharsets.UTF_8));String lib=c.getApplicationInfo().nativeLibraryDir;
  ProcessBuilder pb=new ProcessBuilder(lib+"/libjtlrunner.so","-BusS",chain+"/m9_mobile.py",input.getPath(),job.getPath(),chain.getPath(),config.getPath()).directory(job);
  Map<String,String> env=pb.environment();env.put("LD_LIBRARY_PATH",runtime+"/links");env.put("JTL_LIB",lib);env.put("PYTHONHOME",runtime.toString());env.put("PYTHONPATH",chain+":"+runtime+"/stdlib.zip:"+runtime+"/python:"+runtime+"/jtl");env.put("HOME",job.getPath());env.put("TMPDIR",job.getPath());env.put("OPENBLAS_NUM_THREADS","1");env.put("PYTHONIOENCODING","utf-8");
  double setupSeconds=(System.nanoTime()-start)/1e9;
  File log=new File(job,"m9-front.log");pb.redirectErrorStream(true).redirectOutput(log);java.lang.Process p=pb.start();active=p;
  try{if(!p.waitFor(90,TimeUnit.SECONDS)){p.destroyForcibly();throw new IOException("RAW 前端超时，原片已保留");}if(p.exitValue()!=0){String text=new String(Files.readAllBytes(log.toPath()),StandardCharsets.UTF_8);android.util.Log.e("JCamM9",text);throw new IOException("RAW 前端未完成，原片已保留");}}
  catch(InterruptedException e){p.destroyForcibly();Thread.currentThread().interrupt();throw e;}finally{active=null;}
  JSONObject receipt=new JSONObject(new String(Files.readAllBytes(new File(job,"front.json").toPath()),StandardCharsets.UTF_8));int w=receipt.getInt("width"),h=receipt.getInt("height");if(w<2||h<2||(long)w*h>32000000L)throw new IOException("RAW 画幅超出限制");
  Bitmap b=Bitmap.createBitmap(w,h,Bitmap.Config.ARGB_8888);File rgb=new File(job,"front.rgb");try{loadRgb(rgb.toString(),b);}catch(Exception e){b.recycle();throw e;}finally{rgb.delete();}
  byte[] bytes=Files.readAllBytes(new File(job,"snapshot-lut.f32").toPath());if(bytes.length!=17*17*17*12){b.recycle();throw new IOException("Leica LUT size mismatch");}float[]cube=new float[17*17*17*3];ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN).asFloatBuffer().get(cube);float[] shading=new float[8];for(int i=0;i<8;i++)shading[i]=(float)receipt.getJSONArray("snapshotShading").getDouble(i);
  receipt.put("setupSeconds",setupSeconds).put("prepareWallSeconds",(System.nanoTime()-start)/1e9);
  return new Prepared(b,receipt,cube,shading);
 }
 static void attachProfile(Context c,File jpeg)throws Exception{
  byte[] image=Files.readAllBytes(jpeg.toPath()),profile;try(InputStream in=c.getAssets().open("instant-m9-display-p3.icc");ByteArrayOutputStream out=new ByteArrayOutputStream()){pipe(in,out);profile=out.toByteArray();}
  if(image.length<4||(image[0]&255)!=255||(image[1]&255)!=216||profile.length>65000)throw new IOException("Invalid Leica JPEG/profile");
  byte[] signature="ICC_PROFILE\u0000".getBytes(StandardCharsets.US_ASCII);
  File temp=new File(jpeg.getParentFile(),"m9-profile.partial.jpg");
  try{
   try(DataOutputStream out=new DataOutputStream(new FileOutputStream(temp))){
    out.write(image,0,2);out.writeShort(0xffe2);out.writeShort(profile.length+16);
    out.write(signature);out.writeByte(1);out.writeByte(1);out.write(profile);
    int pos=2;
    while(pos<image.length){
     int start=pos;
     if((image[pos++]&255)!=255)throw new IOException("Invalid JPEG marker");
     while(pos<image.length&&(image[pos]&255)==255)pos++;
     if(pos>=image.length)throw new IOException("Truncated JPEG marker");
     int marker=image[pos++]&255;
     if(marker==0xda||marker==0xd9){pos=start;break;}
     if(marker==0x01){out.write(image,start,pos-start);continue;}
     if(pos+2>image.length)throw new IOException("Truncated JPEG segment");
     int length=((image[pos]&255)<<8)|(image[pos+1]&255);
     int end=pos+length;
     if(length<2||end>image.length)throw new IOException("Invalid JPEG segment length");
     boolean oldIcc=marker==0xe2&&length>=16&&Arrays.equals(signature,Arrays.copyOfRange(image,pos+2,pos+2+signature.length));
     if(!oldIcc)out.write(image,start,end-start);
     pos=end;
    }
    out.write(image,pos,image.length-pos);
   }
   Files.move(temp.toPath(),jpeg.toPath(),java.nio.file.StandardCopyOption.REPLACE_EXISTING);
  }finally{Files.deleteIfExists(temp.toPath());}
 }
}
