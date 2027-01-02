package com.prismraw.camera;

import android.app.Activity;
import android.content.Context;
import android.content.res.ColorStateList;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.*;
import android.util.Log;
import android.view.*;
import android.widget.*;
import java.io.File;
import java.lang.ref.WeakReference;


// One process-wide sequence. The marker only changes UI latency, never authorizes a cache hit.
final class FirstRun {
    static final String TAG="JCamSetup";
    private static final FirstRunState state=new FirstRunState(System::nanoTime);
    private static volatile boolean finished, cached;
    private static volatile long since, end;
    private static volatile String error;
    private static volatile ProcessingModel.Job task;
    private static volatile String failure;
    private static volatile int activeMode;
    private static volatile int queuedMode;
    private static WeakReference<Panel> current=new WeakReference<>(null);

    private static synchronized void start(Context context,boolean retry) {
        Context app=context.getApplicationContext();
        if(!state.begin(retry))return;
        startTask(app,0);
    }
    private static synchronized void start(Context context,int mode,boolean retry) {
        Context app=context.getApplicationContext();
        if(!state.beginMode(mode,retry))return;
        startTask(app,mode);
    }
    private static void startTask(Context app,int mode) {
        activeMode=mode;
        since=SystemClock.elapsedRealtime();
        finished=false;
        error=null;
        failure=null;
        task=Processing.begin(app,ProcessingModel.Kind.SETUP,ProcessingModel.Stage.QUEUE);
        BoundedWait.daemon("jcam-setup",()->prepare(app,mode)).start();
    }
    static synchronized void recompile(Context app) throws Exception {
        if(state.running() || Processing.capturing()) throw new java.io.IOException("请等当前任务完成后再试");
        if(!N7Htp.supportsHtp(app)) throw new java.io.IOException("此设备不支持本地加速编译");
        NightNet.resetPreparation();
        N7Htp.clearIdle(app);
        state.reset();
        start(app,true);
    }

    static void frame() {
        state.frame();
        if (task!=null && state.step()==1) task.stage(ProcessingModel.Stage.FRAME);
    }
    static boolean retryable(String id) {
        return finished && error!=null && task!=null && task.id.equals(id);
    }
    static synchronized void retry(Context app,String id) {
        if (retryable(id)) start(app,true);
    }
    private static long elapsed(){return SystemClock.elapsedRealtime()-since;}

    static synchronized void select(Activity activity,int mode) {
        // A failed fallback says nothing about a fresh accelerator attempt.
        // CPU permission is still checked before opening either CPU backend.
        if(!CaptureUiPolicy.burst(mode))return;
        if(state.ready(mode)) {
            if(ready(activity,mode))return;
            state.contextLost(mode);
        }
        if(task!=null && !finished) {
            queuedMode=mode==activeMode || CaptureUiPolicy.nano(mode) && CaptureUiPolicy.nano(activeMode) ? 0 : mode;
            return;
        }
        queuedMode=0;
        start(activity,mode,finished && error!=null);
    }
    private static void traceContexts(File version,int mode) {
        if(!Log.isLoggable("JCamHTP",Log.DEBUG))return;
        File[] dirs=version.listFiles(File::isDirectory);
        if(dirs==null)return;
        for(File dir:dirs) {
            File[] bins=dir.listFiles((d,n)->n.endsWith(".bin"));
            StringBuilder row=new StringBuilder(dir.getName());
            if(bins!=null)for(File bin:bins)row.append(' ').append(bin.length()).append('@').append(bin.lastModified());
            Log.d("JCamHTP","mode="+mode+" "+version.getParentFile().getName()+"/"+version.getName()+"/"+row);
        }
    }
    private static void prepare(Context app,int mode) {
        ProcessingModel.Job owner=task;
        owner.allow(Thread.currentThread()::interrupt);
        File seen=null;
        try {
            seen=new File(CachePreferences.cache(app).version,"ready");
            cached=seen.isFile();
        }catch(RuntimeException ignored){cached=false;}
        Log.i(TAG,"0/3 start cached="+cached);
        try {
            FirstRunState.Setup setup=new FirstRunState.Setup(){
                public String nano()throws Exception{
                    owner.stage(ProcessingModel.Stage.NANO);
                    String backend=N7Htp.prepareLaunch(app);
                    Log.i(TAG,"Nano and FrameCheck "+backend+" "+elapsed());
                    return backend;
                }
                public boolean supportsHtp(){return N7Htp.supportsHtp(app);}
                public boolean coldHtp(FirstRunState.Backend backend){
                    boolean cold=backend==FirstRunState.Backend.NIGHT_HTP
                            ? !FirstRunState.hasContext(NightNet.cacheDir(app)) : N7Htp.coldHtp(app);
                    Log.i(TAG,backend+" coldHtp="+cold);
                    return cold;
                }
                public boolean warm(BoundedWait.Deadline deadline,boolean retry)throws Exception{
                    owner.stage(ProcessingModel.Stage.NIGHT);
                    NightNet.warm(app,retry);
                    return NightNet.awaitWarm(deadline);
                }
                public void cpu(BoundedWait.Deadline deadline)throws Exception{
                    owner.stage(ProcessingModel.Stage.CPU);
                    NightNet.prepare(app,false,deadline).closeBounded();
                }
                public void failed(FirstRunState.Backend backend,Throwable failure){
                    FirstRun.failure=Processing.reason(failure,"准备失败");
                    Log.w(TAG,backend+" setup",failure);
                }
            };
            if(mode==0) state.prepare(setup);
            else state.prepare(setup,mode);
            if(mode==0 && state.nanoReady()&&state.nightReady()&&seen!=null&&!cached)try{seen.createNewFile();}
            catch(Exception e){Log.w(TAG,"setup marker",e);}
        }finally{
            if(seen!=null)traceContexts(seen.getParentFile(),mode);
            if(CaptureUiPolicy.nano(mode) && !state.nanoReady())error=CaptureUiPolicy.name(mode);
            else if(mode==11 && !state.nightReady())error="Night";
            else if(mode==0 && !state.nanoReady())error=state.nightReady()?"Nano":"Nano 和 Night";
            else if(mode==0 && !state.nightReady())error="Night";
            end=SystemClock.elapsedRealtime();
            owner.finish(error==null ? ProcessingModel.State.DONE :
                    owner.stopping() ? ProcessingModel.State.CANCELLED : ProcessingModel.State.FAILED,
                    error==null ? "" : Processing.clean(error)+"准备未完成"+(failure==null ? "" : " · "+failure));
            synchronized(FirstRun.class){
                finished=true;
                Log.i(TAG,"finished ms="+elapsed()+" nano="+state.nanoReady()+" night="+state.nightReady()+" cpu="+state.cpu());
                int next=queuedMode;
                queuedMode=0;
                if(next!=0 && !state.ready(next))start(app,next,true);
            }
        }
    }
    static boolean cpuBlocked(Context app,int mode) {
        if (state.waiting(mode)) return false;
        boolean needsCpu=mode==11 ? state.state(FirstRunState.Backend.NIGHT_CPU)!=FirstRunState.State.UNPREPARED
                && state.state(FirstRunState.Backend.NIGHT_HTP)!=FirstRunState.State.READY
                : CaptureUiPolicy.nano(mode) && N7Htp.needsCpu();
        return needsCpu && !CpuFallback.allowed(app);
    }
    static boolean cpuInUse(int mode) {
        return mode==11 ? state.state(FirstRunState.Backend.NIGHT_CPU)==FirstRunState.State.READY
                : CaptureUiPolicy.nano(mode) && state.nanoCpu();
    }
    static boolean ready(Context app,int mode) {
        if(!state.ready(mode))return false;
        // Warmup can outlive the contexts needed to reopen a retired HTP engine.
        if(cpuInUse(mode))return true;
        return CaptureUiPolicy.nano(mode) ? !N7Htp.coldHtp(app) :
                FirstRunState.hasContext(NightNet.cacheDir(app));
    }
    static boolean waiting(int mode) {return state.waiting(mode);}
    static boolean hold(Activity activity,int mode){
        if(!CaptureUiPolicy.burst(mode) || state.ready(mode))return false;
        select(activity,mode);
        if(!waiting(mode))return true;
        attach(activity);
        Panel p=current.get();
        if(p!=null)p.force=true;
        return true;
    }
    static void attach(Activity activity){
        Panel old=current.get();
        if(old!=null&&old.getContext()==activity)return;
        if(old!=null)old.remove();
        if(finished&&SystemClock.elapsedRealtime()>end+displayTime())return;
        Panel panel=new Panel(activity);
        current=new WeakReference<>(panel);
        panel.run();
    }
    static void detach(Activity activity){
        Panel old=current.get();
        if(old!=null&&old.getContext()==activity){
            old.remove();
            current.clear();
        }
    }
    private static long displayTime(){return error==null?0:1800;}
    static final class Panel extends LinearLayout implements Runnable {
        final TextView title,detail;
        final ProgressBar bar;
        final Handler handler=new Handler(Looper.getMainLooper());
        boolean force;
        Panel(Context a){
            super(a);
            setOnClickListener(v->{
                if(finished&&error!=null){
                    force=true;
                    if(CaptureUiPolicy.burst(activeMode)) start(a,activeMode,true);
                    else start(a,true);
                    handler.removeCallbacks(this);
                    run();
                }
            });
            setOrientation(VERTICAL);
            setPadding(dp(18),dp(13),dp(18),dp(13));
            GradientDrawable bg=new GradientDrawable();
            bg.setCornerRadius(dp(18));bg.setColor(0xee191c22);
            setBackground(bg);setElevation(dp(5));
            title=new TextView(a);
            title.setTextSize(16);title.setTextColor(0xffffffff);
            title.setTypeface(Typeface.DEFAULT_BOLD);addView(title);
            bar=new ProgressBar(a,null,android.R.attr.progressBarStyleHorizontal);
            bar.setMax(3);
            bar.setProgressTintList(ColorStateList.valueOf(0xff81b7ff));
            bar.setProgressBackgroundTintList(ColorStateList.valueOf(0xff414b59));
            addView(bar,new LinearLayout.LayoutParams(-1,dp(21)));
            detail=new TextView(a);detail.setTextColor(0xffd2dae5);detail.setTextSize(13);addView(detail);
        }
        int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
        void remove(){
            handler.removeCallbacks(this);
            if(getParent() instanceof ViewGroup)((ViewGroup)getParent()).removeView(this);
        }
        public void run(){
            Activity a=(Activity)getContext();
            boolean done=finished;
            long now=SystemClock.elapsedRealtime();
            if(current.get()!=this||a.isDestroyed()||a.isFinishing()||(done&&now-end>=displayTime())){
                remove();return;
            }
            if(getParent()==null){
                if(done&&state.quiet(cached,force))return;
                if(!force&&!done&&elapsed()<(cached?2400:160)){handler.postDelayed(this,100);return;}
                FrameLayout root=a.findViewById(android.R.id.content);
                if(root==null){handler.postDelayed(this,100);return;}
                int width=root.getWidth()>0?root.getWidth():getResources().getDisplayMetrics().widthPixels;
                FrameLayout.LayoutParams params=new FrameLayout.LayoutParams(Math.min(dp(346),Math.max(dp(160),width-dp(36))),-2,Gravity.TOP|Gravity.CENTER_HORIZONTAL);
                params.topMargin=Math.max(dp(72),root.getHeight()/6);
                root.addView(this,params);
            }
            render(done);
            handler.postDelayed(this,180);
        }
        void render(boolean done){
            int n=done?3:Math.min(state.step(),2);
            boolean cpu=state.cpu();
            setClickable(done&&error!=null);
            bar.setVisibility(done&&error!=null?GONE:VISIBLE);
            bar.setProgress(n,true);
            if(done){
                if (error!=null && CpuFallback.MESSAGE.equals(failure)) {
                    title.setText(error+" · CPU 回退已关闭");
                    detail.setText("硬件加速不可用，可在偏好设置中开启 CPU 回退");
                    setClickable(false);
                    return;
                }
                title.setText(error!=null?error+" 准备失败":cpu?"已就绪 · 部分使用 CPU":"Nano 和 Night 已就绪");
                detail.setText(error!=null?"仍可使用单帧，点按重试":cpu?"多帧合成可能较慢":"现在可以拍摄");
            }else{
                String stage=n==0?"Nano 重建":n==1?"Nano 帧检查":"Night 夜景";
                title.setText((cached?"正在加载 ":"正在准备 ")+stage+"   "+(n+1)+" / 3");
                detail.setText((state.nanoReady()?"可使用单帧和 Nano":"可使用单帧")+"   ·   已用 "+elapsed()/1000+" 秒");
            }
        }
    }
}
