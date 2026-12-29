package com.prismraw.qprobe;

import android.app.*;
import android.content.*;
import android.graphics.ImageFormat;
import android.hardware.camera2.*;
import android.hardware.camera2.params.*;
import android.media.*;
import android.os.*;
import android.util.Size;
import android.view.WindowManager;
import android.widget.TextView;
import java.io.*;
import java.lang.reflect.Array;
import java.nio.ByteBuffer;
import java.util.*;
import java.util.concurrent.*;

/** Shell instrumentation only. One Camera2 session, fixed private filenames, no image publication. */
public final class Probe extends Instrumentation {
    public static final class Screen extends Activity {
        @Override public void onCreate(Bundle b) {
            super.onCreate(b);
            getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            TextView text = new TextView(this);
            text.setText("JCam Camera2 RAW measurement in progress");
            setContentView(text);
        }
    }
    private Bundle options;
    private Handler handler;
    private File dir;

    @Override public void onCreate(Bundle extras) { options=extras; start(); }

    @Override public void onStart() {
        Bundle status=new Bundle();
        HandlerThread thread=new HandlerThread("RAW");
        thread.start();
        handler=new Handler(thread.getLooper());
        int code=Activity.RESULT_CANCELED;
        Screen screen=null;
        try {
            Context context=getTargetContext();
            dir=context.getCacheDir();
            String id=options.getString("id","3");
            int format=Integer.parseInt(options.getString("fmt","32"));
            int count=Integer.parseInt(options.getString("count","1"));
            boolean max=!"0".equals(options.getString("max"));
            boolean only="1".equals(options.getString("only"));
            boolean jpeg="1".equals(options.getString("jpeg"));
            boolean yuv="1".equals(options.getString("yuv"));
            if (!("0".equals(id)||"3".equals(id)) || (format!=32 && format!=37)
                    || count<1 || count>4 || (jpeg && yuv)) throw new IllegalArgumentException("probe arguments");
            screen=(Screen)startActivitySync(new Intent(context,Screen.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
            CameraManager manager=context.getSystemService(CameraManager.class);
            CameraCharacteristics c=manager.getCameraCharacteristics(id);
            Size size;
            try(PrintWriter out=writer("static")) {
                List<Size> sizes=new ArrayList<>();
                collect(out,"default",c.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP),format,sizes);
                collect(out,"maximum",c.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP_MAXIMUM_RESOLUTION),
                        format,max?sizes:null);
                size=sizes.stream().max(Comparator.comparingLong(s->(long)s.getWidth()*s.getHeight()))
                        .orElseThrow(()->new IOException("no RAW output for format "+format));
                out.println("id="+id+" max="+max+" only="+only+" format="+format+" size="+size);
                vendor(out,c,null);
                for(CameraCharacteristics.Key<?> k:c.getKeys())
                    try { line(out,k.getName(),c.get(k)); } catch(RuntimeException e){ out.println(k.getName()+"="+e); }
                for(CaptureRequest.Key<?> k:c.getAvailableCaptureRequestKeys()) out.println("requestKey="+k.getName());
                if(c.getAvailableSessionKeys()!=null)
                    for(CaptureRequest.Key<?> k:c.getAvailableSessionKeys()) out.println("sessionKey="+k.getName());
                for(CaptureResult.Key<?> k:c.getAvailableCaptureResultKeys()) out.println("resultKey="+k.getName());
            }
            long pixels=(long)size.getWidth()*size.getHeight();
            if (pixels>65000000 || dir.getUsableSpace() < count*(jpeg||yuv?300000000L:150000000L)+1000000000L)
                throw new IOException("geometry or storage limit");
            if(max && !size.equals(c.get(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE_MAXIMUM_RESOLUTION)))
                throw new IOException("largest RAW "+size+" differs from maximum pixel array");
            CompletableFuture<CameraDevice> opened=new CompletableFuture<>();
            manager.openCamera(id,new CameraDevice.StateCallback(){
                public void onOpened(CameraDevice d){opened.complete(d);}
                public void onDisconnected(CameraDevice d){onError(d,-1);}
                public void onError(CameraDevice d,int error){d.close();opened.completeExceptionally(new IOException("open "+error));}
            },handler);
            try(CameraDevice d=opened.get(10,TimeUnit.SECONDS);
                ImageReader raw=ImageReader.newInstance(size.getWidth(),size.getHeight(),format,2);
                ImageReader processed=(jpeg||yuv)?ImageReader.newInstance(size.getWidth(),size.getHeight(),
                        jpeg?ImageFormat.JPEG:ImageFormat.YUV_420_888,2):null;
                ImageReader view=ImageReader.newInstance(1440,1080,ImageFormat.YUV_420_888,2)) {
                view.setOnImageAvailableListener(r->{try(Image im=r.acquireNextImage()){}},handler);
                OutputConfiguration cfg=new OutputConfiguration(raw.getSurface());
                cfg.addSensorPixelModeUsed(max?1:0);
                List<OutputConfiguration> outputs=new ArrayList<>();
                outputs.add(cfg);
                if(processed!=null){
                    OutputConfiguration j=new OutputConfiguration(processed.getSurface());
                    j.addSensorPixelModeUsed(max?1:0);
                    outputs.add(j);
                }
                if (!only) outputs.add(new OutputConfiguration(view.getSurface()));
                CompletableFuture<CameraCaptureSession> ready=new CompletableFuture<>();
                SessionConfiguration configuration=new SessionConfiguration(SessionConfiguration.SESSION_REGULAR,outputs,
                    handler::post,new CameraCaptureSession.StateCallback(){
                    public void onConfigured(CameraCaptureSession s){ready.complete(s);}
                    public void onConfigureFailed(CameraCaptureSession s){ready.completeExceptionally(new IOException("configure"));}
                });
                CaptureRequest.Builder b=d.createCaptureRequest(CameraDevice.TEMPLATE_STILL_CAPTURE);
                b.addTarget(raw.getSurface());
                b.set(CaptureRequest.SENSOR_PIXEL_MODE,max?1:0);
                if(processed!=null)b.addTarget(processed.getSurface());
                if(jpeg)b.set(CaptureRequest.JPEG_QUALITY,(byte)98);
                if ("1".equals(options.getString("xcfa"))){
                    setXcfa(c,b);
                    configuration.setSessionParameters(b.build());
                }
                if ("1".equals(options.getString("isp")))
                    b.set(new CaptureRequest.Key<>(ISP,Byte.class),(byte)1);
                d.createCaptureSession(configuration);
                try(CameraCaptureSession session=ready.get(12,TimeUnit.SECONDS)){
                    if(!only){
                        CaptureRequest.Builder p=d.createCaptureRequest(CameraDevice.TEMPLATE_PREVIEW);
                        p.addTarget(view.getSurface());
                        controls(p);
                        CompletableFuture<TotalCaptureResult> preview=new CompletableFuture<>();
                        session.setRepeatingRequest(p.build(),new CameraCaptureSession.CaptureCallback(){
                            int frames;
                            @Override public void onCaptureCompleted(CameraCaptureSession s,CaptureRequest req,TotalCaptureResult result){
                                if(++frames==45)preview.complete(result);
                            }
                        },handler);
                        try(PrintWriter out=writer("preview")){result(out,preview.get(12,TimeUnit.SECONDS));}
                        session.stopRepeating();
                    }
                    controls(b);
                    for(int n=0;n<count;n++) shoot(session,b.build(),raw,processed,n);
                }
            }
            status.putString("measurement",id+" "+size+" fmt="+format+" n="+count);
            code=Activity.RESULT_OK;
        }catch(Exception e){status.putString("failure",android.util.Log.getStackTraceString(e));}
        finally{thread.quitSafely();if(screen!=null)screen.finish();finish(code,status);}
    }

    private void controls(CaptureRequest.Builder b){
        b.set(CaptureRequest.CONTROL_AF_MODE,CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE);
        if(options.containsKey("ns")){
            b.set(CaptureRequest.CONTROL_AE_MODE,0);
            b.set(CaptureRequest.SENSOR_EXPOSURE_TIME,Long.parseLong(options.getString("ns")));
            b.set(CaptureRequest.SENSOR_SENSITIVITY,Integer.parseInt(options.getString("iso")));
        }
        if(options.containsKey("focus")){
            b.set(CaptureRequest.CONTROL_AF_MODE,0);
            b.set(CaptureRequest.LENS_FOCUS_DISTANCE,Float.parseFloat(options.getString("focus")));
        }
    }

    private static void collect(PrintWriter out,String name,StreamConfigurationMap map,int format,List<Size> sizes) {
        if(map==null){out.println(name+"=null");return;}
        for(int f:map.getOutputFormats()){
            Size[] regular=map.getOutputSizes(f), slow=map.getHighResolutionOutputSizes(f);
            out.println(name+"."+f+"="+Arrays.toString(regular)+" slow="+Arrays.toString(slow));
            if(f==format && sizes!=null){
                if(regular!=null)sizes.addAll(Arrays.asList(regular));
                if(slow!=null)sizes.addAll(Arrays.asList(slow));
            }
        }
    }
    private static final String XCFA="org.codeaurora.qcamera3.sessionParameters.EnableXCFAOptimization";
    private static final String ISP="org.quic.camera.inSensorZoom.EnableISPRemosaic";
    @SuppressWarnings("unchecked")
    private static void setXcfa(CameraCharacteristics c,CaptureRequest.Builder b) throws IOException {
        for(CaptureRequest.Key<?> key:c.getAvailableCaptureRequestKeys()){
            if(XCFA.equals(key.getName())){
                b.set((CaptureRequest.Key<byte[]>)key,new byte[]{1});
                return;
            }
        }
        throw new IOException("XCFA unavailable");
    }
    private static void vendor(PrintWriter out,CameraCharacteristics c,CaptureResult result) {
        vendorValue(out,c,result,"org.codeaurora.qcamera3.quadra_cfa.is_qcfa_sensor",Byte.class);
        vendorValue(out,c,result,"org.codeaurora.qcamera3.quadra_cfa.qcfa_dimension",int[].class);
        vendorValue(out,c,result,"com.nubia.staticinfo.qcfa_dimension",int[].class);
        vendorValue(out,c,result,"com.qti.node.remosaic.SupportedFeature",Byte.class);
        vendorValue(out,c,result,"org.quic.camera.XCFARemosaicType.XCFARemosaicType",Integer.class);
        vendorValue(out,c,result,ISP,Byte.class);
        vendorValue(out,c,result,"com.zte.chi.control.CustomRemosiac",Byte.class);
        vendorValue(out,c,result,"org.quic.camera2.sensormode.info.SensorModeTable",int[].class);
        vendorValue(out,c,result,XCFA,Byte.class);
    }
    private static <T> void vendorValue(PrintWriter out,CameraCharacteristics c,CaptureResult result,String key,Class<T> type){
        try{
            line(out,"vendor."+key,c!=null?c.get(new CameraCharacteristics.Key<>(key,type))
                    :result.get(new CaptureResult.Key<>(key,type)));
        }catch(RuntimeException e){out.println("vendor."+key+"="+e);}
    }

    private void shoot(CameraCaptureSession session,CaptureRequest req,ImageReader raw,ImageReader processed,int index) throws Exception {
        CompletableFuture<TotalCaptureResult> done=new CompletableFuture<>();
        CompletableFuture<Image> got=next(raw);
        CompletableFuture<Image> paired=processed==null?null:next(processed);
        session.capture(req,new CameraCaptureSession.CaptureCallback(){
            @Override public void onCaptureCompleted(CameraCaptureSession s,CaptureRequest r,TotalCaptureResult res){done.complete(res);}
            @Override public void onCaptureFailed(CameraCaptureSession s,CaptureRequest r,CaptureFailure failure){
                done.completeExceptionally(new IOException("capture "+failure.getReason()));
            }
        },handler);
        TotalCaptureResult res=done.get(15,TimeUnit.SECONDS);
        try(Image im=got.get(12,TimeUnit.SECONDS);PrintWriter out=writer("result"+index)){
            if(im.getTimestamp()!=res.get(CaptureResult.SENSOR_TIMESTAMP))throw new IOException("timestamp mismatch");
            Image.Plane plane=im.getPlanes()[0];
            ByteBuffer data=plane.getBuffer();
            int stride=plane.getRowStride();
            if(data.remaining()>150000000 || stride>20000 || stride<=0)throw new IOException("plane size limit");
            out.printf("width=%d height=%d fmt=%d stride=%d pixel=%d bytes=%d timestamp=%d crop=%s%n",
                    im.getWidth(),im.getHeight(),im.getFormat(),stride,plane.getPixelStride(),data.remaining(),im.getTimestamp(),im.getCropRect());
            result(out,res);
            try{line(out,"ispRequest",req.get(new CaptureRequest.Key<>(ISP,Byte.class)));}
            catch(RuntimeException e){out.println("ispRequest="+e);}
            for(CaptureRequest.Key<?> k:req.getKeys())
                try{line(out,"request."+k.getName(),req.get(k));}catch(RuntimeException e){out.println("request."+k.getName()+"="+e);}
            save(data,"frame"+index);
            if(paired!=null)try(Image j=paired.get(12,TimeUnit.SECONDS)){
                if(j.getTimestamp()!=im.getTimestamp())throw new IOException("processed timestamp mismatch");
                Image.Plane p=j.getPlanes()[0];
                out.printf("pairedWidth=%d height=%d fmt=%d stride=%d bytes=%d%n",
                        j.getWidth(),j.getHeight(),j.getFormat(),p.getRowStride(),p.getBuffer().remaining());
                save(p.getBuffer(),(j.getFormat()==ImageFormat.JPEG?"jpeg":"luma")+index);
            }
        }
    }
    private CompletableFuture<Image> next(ImageReader reader){
        CompletableFuture<Image> got=new CompletableFuture<>();
        reader.setOnImageAvailableListener(r->{
            Image im=r.acquireNextImage();
            if(im!=null && !got.complete(im))im.close();
        },handler);
        return got;
    }
    private void save(ByteBuffer data,String name)throws IOException{
        if(data.remaining()>150000000)throw new IOException("output limit");
        try(FileOutputStream f=new FileOutputStream(new File(dir,name))){
            while(data.hasRemaining())if(f.getChannel().write(data)<=0)throw new IOException("short write");
        }
    }
    private PrintWriter writer(String name)throws IOException{return new PrintWriter(new File(dir,name),"UTF-8");}
    private static void result(PrintWriter out,CaptureResult res){
        vendor(out,null,res);
        for(CaptureResult.Key<?> k:res.getKeys())
            try{line(out,k.getName(),res.get(k));}catch(RuntimeException e){out.println(k.getName()+"="+e);}
    }
    private static void line(PrintWriter out,String key,Object value){
        out.print(key+"=");
        if(value!=null && value.getClass().isArray()){
            int count=Array.getLength(value);
            for(int i=0;i<Math.min(65536,count);i++)out.print(Array.get(value,i)+" ");
            if(count>65536)out.print("... count="+count);
        }else out.print(value);
        out.println();
    }
}
