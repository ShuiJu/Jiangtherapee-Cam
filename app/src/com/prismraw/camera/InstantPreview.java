package com.prismraw.camera;

import android.content.Context;
import android.graphics.*;
import android.os.Build;
import android.util.Log;
import android.view.TextureView;
import android.view.View;
import android.widget.ImageView;
import org.json.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

/** Color-only live approximation. No image reader buffers or final model results are modified. */
final class InstantPreview {
 private static JSONObject manifest;private static final HashMap<String,Bitmap>luts=new HashMap<>();
 private static JSONObject manifest(Context c)throws Exception{if(manifest==null){try(InputStream in=c.getAssets().open("instant-preview/manifest.json");ByteArrayOutputStream out=new ByteArrayOutputStream()){byte[]b=new byte[4096];int n;while((n=in.read(b))!=-1)out.write(b,0,n);manifest=new JSONObject(new String(out.toByteArray(),StandardCharsets.UTF_8));}}return manifest;}
 private static Bitmap lut(Context c,String preset)throws Exception{Bitmap b=luts.get(preset);if(b==null){try(InputStream in=c.getAssets().open("instant-preview/"+manifest(c).getJSONObject(preset).getString("file"))){BitmapFactory.Options options=new BitmapFactory.Options();options.inScaled=false;options.inPreferredConfig=Bitmap.Config.ARGB_8888;b=BitmapFactory.decodeStream(in,null,options);}if(b==null||b.getWidth()!=289||b.getHeight()!=17)throw new IOException("Preview LUT dimensions");luts.put(preset,b);}return b;}
 static String apply(View view,String preset){return apply(view,preset,false);}
 static String apply(View view,String preset,boolean preserveCameraColor){
  if(view==null)return "none";
  if(Build.VERSION.SDK_INT>=33)Api33.clear(view);
  else if(Build.VERSION.SDK_INT>=31)view.setRenderEffect(null);
  if(view instanceof ImageView)((ImageView)view).clearColorFilter();
  if(view instanceof TextureView)((TextureView)view).setLayerPaint(null);
  if(preset==null||preset.isEmpty())return "none";
  if(!preset.equals("high")&&!preset.equals("low"))throw new IllegalArgumentException("preview preset");
  if(Build.VERSION.SDK_INT>=33){
   try{
    Api33.apply(view,lut(view.getContext(),preset),preserveCameraColor);
    return preserveCameraColor?"agsl_tone":"agsl_lut";
   }catch(Exception|LinkageError e){Log.w("JCamPreview","GPU LUT unavailable",e);}
  }
  if(preserveCameraColor)return "none";
  try{
   JSONArray matrix=manifest(view.getContext()).getJSONObject(preset).getJSONArray("colorMatrix");
   float[] values=new float[20];
   for(int i=0;i<values.length;i++)values[i]=(float)matrix.getDouble(i);
   ColorMatrixColorFilter filter=new ColorMatrixColorFilter(values);
   if(view instanceof ImageView)((ImageView)view).setColorFilter(filter);
   else if(view instanceof TextureView){
    Paint paint=new Paint();
    paint.setColorFilter(filter);
    ((TextureView)view).setLayerPaint(paint);
   }
   return "color_matrix";
  }catch(Exception e){Log.w("JCamPreview","Preview unavailable",e);return "none";}
 }
 // Selection changes run on the UI thread. A superseded job must never restore
 // a look after the user switches stocks, lenses, or selects no filter.
 static final class Framing {
  private TextureView view;
  private int style,stock,revision;
  private static final class Worker {
   static final java.util.concurrent.ThreadPoolExecutor lane=BoundedWait.lane("JCam-framing");
   static { lane.setRejectedExecutionHandler(new java.util.concurrent.ThreadPoolExecutor.DiscardOldestPolicy()); }
  }
  void select(TextureView target,int style,int stock,CameraEngine engine){
   if(style==0&&FramingLook.supported(this.style))apply(target,null);
   this.style=style;
   this.stock=stock;
   view=target;
   refresh(engine);
  }
  void refresh(CameraEngine engine){
   int token=++revision;
   if(view==null||!FramingLook.supported(style))return;
   TextureView target=view;
   int selected=style,index=stock;
   ColorCalibration calibration=engine==null?null:CaptureColor.active(engine);
   Worker.lane.execute(()->{
    FramingLook look=new FramingLook(selected,index,calibration);
    target.post(()->{
     if(token!=revision||!target.isAttachedToWindow())return;
     if(Build.VERSION.SDK_INT>=33){
      try{
       int n=FramingLook.SIDE;
       Bitmap lut=Bitmap.createBitmap(look.pixels,n*n,n,Bitmap.Config.ARGB_8888);
       Api33.apply(target,lut,false);
       return;
      }catch(RuntimeException|LinkageError e){
       Api33.clear(target);
       Log.w("JCamPreview","Framing LUT unavailable",e);
      }
     }
     Paint paint=new Paint();
     paint.setColorFilter(new ColorMatrixColorFilter(look.matrix));
     target.setLayerPaint(paint);
    });
   });
  }
 }
 static void exposure(View view,float value){if(Build.VERSION.SDK_INT>=33)Api33.exposure(view,value);}
 static boolean factory(View view){if(Build.VERSION.SDK_INT<33)return false;File f=new File(view.getContext().getFilesDir(),"instant-preview-factory.png");if(!f.isFile())return false;Bitmap b=BitmapFactory.decodeFile(f.getPath());if(b==null||b.getWidth()!=289||b.getHeight()!=17){if(b!=null)b.recycle();return false;}Api33.apply(view,b,false);return true;}
 @android.annotation.TargetApi(33) private static final class Api33 {
  private static final String SOURCE =
      "uniform shader content; uniform shader colorLut;\n" +
      "uniform float exposureGain; uniform float preserveCameraColor;\n" +
      "float3 lookup(float3 rgb) {\n" +
      "  float3 index = rgb * 16.0;\n" +
      "  float lo = floor(index.b);\n" +
      "  float hi = min(lo + 1.0, 16.0);\n" +
      "  float2 base = index.rg + 0.5;\n" +
      "  float3 a = float3(colorLut.eval(base + float2(lo * 17.0, 0.0)).rgb);\n" +
      "  float3 b = float3(colorLut.eval(base + float2(hi * 17.0, 0.0)).rgb);\n" +
      "  return mix(a, b, fract(index.b));\n" +
      "}\n" +
      "half4 main(float2 p) {\n" +
      "  half4 s = content.eval(p);\n" +
      "  float3 rgb = clamp(float3(s.rgb) / max(float(s.a), 0.0001), 0.0, 1.0);\n" +
      "  float3 adjusted;\n" +
      "  if (preserveCameraColor > 0.5) {\n" +
      "    float3 weights = float3(0.2126, 0.7152, 0.0722);\n" +
      "    float luma = dot(rgb, weights);\n" +
      "    float target = dot(lookup(float3(luma)), weights);\n" +
      "    float headroom = 1.0 / max(max(rgb.r, max(rgb.g, rgb.b)), 0.0001);\n" +
      "    adjusted = rgb * min(target * exposureGain / max(luma, 0.0001), headroom);\n" +
      "  } else {\n" +
      "    adjusted = clamp(lookup(rgb) * exposureGain, 0.0, 1.0);\n" +
      "  }\n" +
      "  return half4(adjusted * float(s.a), s.a);\n" +
      "}\n";
  private static final WeakHashMap<View,RuntimeShader>active=new WeakHashMap<>();
  static void clear(View view){active.remove(view);view.setRenderEffect(null);}
  static void exposure(View view,float value){RuntimeShader s=active.get(view);if(s!=null){s.setFloatUniform("exposureGain",value);view.setRenderEffect(RenderEffect.createRuntimeShaderEffect(s,"content"));view.invalidate();}}
  static void apply(View view,Bitmap bitmap,boolean preserveCameraColor){
   BitmapShader lookup=new BitmapShader(bitmap,Shader.TileMode.CLAMP,Shader.TileMode.CLAMP);
   lookup.setFilterMode(BitmapShader.FILTER_MODE_LINEAR);
   RuntimeShader shader=new RuntimeShader(SOURCE);
   shader.setFloatUniform("exposureGain",1f);
   shader.setFloatUniform("preserveCameraColor",preserveCameraColor?1f:0f);
   shader.setInputShader("colorLut",lookup);
   view.setRenderEffect(RenderEffect.createRuntimeShaderEffect(shader,"content"));
   active.put(view,shader);
  }
 }
 static final class Stats {
  private final float[]intervals=new float[2000];private String preset="",backend="none";private long started,last,frames;private int count;
  void start(Context c,String value,String renderer){value=value==null?"":value;if(value.equals(preset)&&renderer.equals(backend))return;stop(c);preset=value;backend=renderer;if(!value.isEmpty()){started=System.nanoTime();Log.i("JCamPreview","START preset="+preset+" backend="+backend+" preview_neural_runs=0");}}
  void frame(){if(preset.isEmpty())return;long now=System.nanoTime();if(last!=0){intervals[count%intervals.length]=(now-last)/1e6f;count++;}last=now;frames++;}
  void stop(Context c){if(!preset.isEmpty()){try{int size=Math.min(count,intervals.length);float[]copy=Arrays.copyOf(intervals,size);Arrays.sort(copy);int over=0;for(float v:copy)if(v>50)over++;JSONObject value=new JSONObject().put("preset",preset).put("backend",backend).put("frames",frames).put("seconds",(System.nanoTime()-started)/1e9).put("intervalsMeasured",size).put("neuralRunsPerPreviewFrame",0).put("measurement","SurfaceTexture callback intervals while approximate GPU look is selected; UI render cost is separately in gfxinfo");if(size>0)value.put("medianMs",copy[size/2]).put("p95Ms",copy[Math.min(size-1,(int)Math.ceil(size*.95)-1)]).put("maximumMs",copy[size-1]).put("intervalsOver50Ms",over);RawStore.audit(c,"instant-preview-look.json",value);Log.i("JCamPreview","SUMMARY "+value.toString());}catch(Exception ignored){}}preset="";backend="none";last=started=frames=0;count=0;}
 }
}
