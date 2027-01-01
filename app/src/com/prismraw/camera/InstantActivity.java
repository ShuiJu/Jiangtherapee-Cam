package com.prismraw.camera;

import android.app.*;
import android.content.*;
import android.graphics.*;
import android.net.Uri;
import android.os.*;
import android.view.*;
import android.widget.*;

/** Existing-photo entry and current job result. Each import is explicitly chosen by the user. */
public final class InstantActivity extends Activity {
    private TextView status;private Button high,low,backend,cancel;private ImageView image;private Uri source;
    private final Handler main=new Handler(Looper.getMainLooper());
    private final java.util.concurrent.ExecutorService decoder=java.util.concurrent.Executors.newSingleThreadExecutor();
    private String displayed="";private boolean active;
    private final Runnable refresh=new Runnable(){public void run(){if(!active)return;String message=InstantService.prefs(InstantActivity.this).getString("message","选择图片，或返回相机选择一瞬拍摄");status.setText(message);
        boolean busy=InstantService.busy(InstantActivity.this),ready=source!=null&&!busy;high.setEnabled(ready);low.setEnabled(ready);backend.setEnabled(!busy);cancel.setVisibility(busy?View.VISIBLE:View.GONE);
        backend.setText(InstantBackend.requested(InstantActivity.this).equals("cpu")?"处理方式：兼容处理 · 较慢":"处理方式：快速");
        String result=InstantService.prefs(InstantActivity.this).getString("result","");if(!result.isEmpty()&&!result.equals(displayed)){displayed=result;show(Uri.parse(result));}
        main.postDelayed(this,500);}};
    @Override public void onCreate(Bundle state){super.onCreate(state);Ui.window(this,true);LinearLayout root=Ui.column(this);root.setBackgroundColor(Ui.DARK);Ui.insets(this,root,16);
        root.addView(Ui.button(this,"返回相机",true,true,v->finish()));
        TextView title=Ui.text(this,"徕卡一瞬",26,Ui.FOREGROUND);root.addView(title);
        root.addView(Ui.text(this,"原图保留 · 手机处理",13,Ui.DIM));
        backend=Ui.button(this,"处理方式：快速",false,true,v->new AlertDialog.Builder(this).setTitle("一瞬处理方式").setSingleChoiceItems(new String[]{"快速处理","兼容处理（较慢）"},InstantBackend.requested(this).equals("cpu")?1:0,(dialog,which)->{InstantService.prefs(this).edit().putString("backendChoice",which==1?"cpu":"gpu").apply();dialog.dismiss();}).setNegativeButton("返回",null).show());root.addView(backend);
        image=new ImageView(this);image.setScaleType(ImageView.ScaleType.FIT_CENTER);root.addView(image,new LinearLayout.LayoutParams(-1,0,1));
        status=Ui.text(this,"",14,Ui.FOREGROUND);status.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);root.addView(status,new LinearLayout.LayoutParams(-1,Ui.dp(this,70)));
        root.addView(Ui.button(this,"选择 JPG / PNG",true,true,v->{Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT).setType("image/*").addCategory(Intent.CATEGORY_OPENABLE);i.putExtra(Intent.EXTRA_MIME_TYPES,new String[]{"image/jpeg","image/png"});startActivityForResult(i,61);}));
        high=Ui.button(this,"一瞬 · 日光",true,true,v->start("high"));low=Ui.button(this,"一瞬 · 低光",true,true,v->start("low"));root.addView(high);root.addView(low);
        cancel=Ui.button(this,"取消处理",false,true,v->InstantService.cancel(this));cancel.setVisibility(View.GONE);root.addView(cancel);
        setContentView(root);Uri supplied=getIntent().getParcelableExtra("source");if(supplied!=null){source=supplied;displayed=InstantService.prefs(this).getString("result","");show(source);if(getIntent().getBooleanExtra("process",false))start(getIntent().getStringExtra("preset"));}
    }
    private void start(String preset){try{InstantService.enqueue(this,source,preset==null?"high":preset);}catch(Exception e){new AlertDialog.Builder(this).setMessage(e.getMessage()).setPositiveButton("知道了",null).show();}}
    private void show(Uri uri){decoder.execute(()->{try{BitmapFactory.Options o=new BitmapFactory.Options();o.inSampleSize=4;Bitmap b;try(java.io.InputStream in=getContentResolver().openInputStream(uri)){b=BitmapFactory.decodeStream(in,null,o);}main.post(()->{if(!isDestroyed())image.setImageBitmap(b);else if(b!=null)b.recycle();});}catch(Exception ignored){}});}
    @Override protected void onActivityResult(int request,int result,Intent data){super.onActivityResult(request,result,data);if(request==61&&result==RESULT_OK&&data!=null){source=data.getData();try{getContentResolver().takePersistableUriPermission(source,Intent.FLAG_GRANT_READ_URI_PERMISSION);}catch(SecurityException ignored){}displayed=InstantService.prefs(this).getString("result","");show(source);}}
    @Override protected void onResume(){super.onResume();active=true;refresh.run();}
    @Override protected void onPause(){active=false;main.removeCallbacks(refresh);super.onPause();}
    @Override protected void onDestroy(){decoder.shutdownNow();super.onDestroy();}
}
