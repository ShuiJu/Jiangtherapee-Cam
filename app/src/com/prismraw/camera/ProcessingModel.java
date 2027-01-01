package com.prismraw.camera;

import java.util.function.Consumer;
import java.util.function.LongSupplier;

/** No Android dependencies. A Job belongs to one submission, never to the current UI mode. */
final class ProcessingModel {
    enum Kind {
        RAW("单帧 RAW"), NANO("多帧超分辨率"), NIGHT("多帧夜景"), EXPORT("调色导出"),
        SETUP("多帧准备"), BURST("多帧拍摄"), JPEG("直出 JPEG");
        final String text;
        Kind(String text) { this.text=text; }
    }
    enum Stage {
        UNKNOWN("阶段未知"), PROBE("检查曝光"), CAPTURE("采集原始帧"), WRITE("保存原始文件"),
        QUEUE("等待处理"), CHECK("检查曝光与清晰度"), DECODE("解码原始帧"),
        BACKEND("加载处理引擎"), ALIGN("等待配准"), PREPARE("准备融合"), FUSE("重建图块"),
        ENCODE("编码照片与封装 DNG"), PACK("封装 DNG"), PUBLISH("写入相册"),
        RENDER("显影导出"), STAGED("导出文件已暂存"), FRAME("准备帧检查"),
        ORIGINAL("DNG 已保存"), PRIVATE_DNG("DNG 已封装，仍在应用内"),
        NANO("准备超分辨率"), NIGHT("准备夜景加速"), CPU("准备夜景兼容处理");
        final String text;
        Stage(String text) { this.text=text; }
    }
    enum State {
        RUNNING("进行中"), QUEUED("排队中"), CANCELLING("正在取消"), CANCELLED("已取消"),
        FAILED("失败"), INTERRUPTED("已中断"), UNCERTAIN("保存状态未确认"), DONE("已完成"),
        PENDING("待显影"), READY("待保存");
        final String text;
        State(String text) { this.text=text; }
        boolean active() { return this==RUNNING || this==QUEUED || this==CANCELLING; }
    }
    enum Retry { NONE, SETUP, OPEN_SOURCE, PACK, PUBLISH_DNG, DEVELOP }

    static Row original(DngFirstStore.Entry e) {
        Stage stage=Stage.PRIVATE_DNG;
        State state;
        Retry action=Retry.NONE;
        String detail;
        switch (e.state) {
            case READY:
                state=State.READY;
                detail="尚未写入相册，保存后可显影";
                action=Retry.PUBLISH_DNG;
                break;
            case CLAIMED:
                state=State.UNCERTAIN;
                detail="可能已保存，请检查相册，不能重复发布";
                break;
            case DEFERRED: case FAILED:
                boolean failed=e.state==DngFirstStore.State.FAILED;
                state=failed?State.FAILED:State.PENDING;
                stage=Stage.ORIGINAL;
                detail=failed?"显影未完成，原片已保留":"已延后生成 JPEG，可从原片显影";
                action=Retry.DEVELOP;
                break;
            default:
                stage=Stage.PACK;
                state=State.INTERRUPTED;
                detail="没有已封装的原片";
        }
        return new Row(e.id,e.kind,state,stage,-1,-1,0,0,detail,e.name,false,action,true);
    }

    static final class Row {
        final String id, reason, location;
        final Kind kind;
        final State state;
        final Stage stage;
        final long elapsed, segment;
        final int done, total;
        final boolean cancel, discard;
        final Retry retry;
        final ProcessingPolicy policy;

        Row(String id, Kind kind, State state, Stage stage, long elapsed, long segment,
            int done, int total, String reason, String location, boolean cancel, Retry retry, boolean discard) {
            this(id,kind,state,stage,elapsed,segment,done,total,reason,location,cancel,retry,discard,null);
        }

        Row(String id, Kind kind, State state, Stage stage, long elapsed, long segment,
            int done, int total, String reason, String location, boolean cancel, Retry retry, boolean discard,
            ProcessingPolicy policy) {
            this.policy=policy;
            this.id=id; this.kind=kind; this.state=state; this.stage=stage;
            this.elapsed=elapsed; this.segment=segment; this.done=done; this.total=total;
            this.reason=reason; this.location=location; this.cancel=cancel; this.retry=retry; this.discard=discard;
        }

        Row restart() {
            if (!state.active()) return this;
            boolean claim=stage==Stage.PUBLISH || stage==Stage.WRITE;
            return new Row(id,kind,claim ? State.UNCERTAIN : State.INTERRUPTED,stage,-1,-1,0,0,
                    claim ? "上次保存未确认，请检查相册" : "上次运行中断",location,false,Retry.NONE,false,policy);
        }

        Row files(String evidence, boolean canPack, boolean canDiscard, boolean claimed) {
            boolean eligible=canPack && !claimed && (state==State.INTERRUPTED || state==State.FAILED);
            return new Row(id,kind,claimed ? State.UNCERTAIN : state,stage,elapsed,segment,done,total,
                    claimed ? "可能已保存，请检查相册，不能重复发布" : reason,evidence,false,
                    eligible ? Retry.PACK : Retry.NONE,canDiscard && !state.active(),policy);
        }

        String describe() {
            StringBuilder s=new StringBuilder(kind.text).append("  ·  ").append(state.text)
                    .append("  #").append(id).append('\n').append(stage.text);
            if (total>0) s.append("  ").append(done).append(" / ").append(total);
            if (policy!=null) s.append("  ·  ").append(policy.label);
            if (elapsed>=0) s.append("\n用时 ").append(elapsed/1000).append(" 秒");
            if (segment>=0) s.append("  ·  本阶段 ").append(segment/1000).append(" 秒");
            if (kind==Kind.SETUP && state.active()) s.append("\n准备期间仍可拍摄单帧");
            if (!reason.isEmpty()) s.append('\n').append(reason);
            if (!location.isEmpty()) {
                s.append('\n');
                if (state.active() && location.startsWith("n7-")) s.append("应用缓存 / ");
                s.append(location);
            }
            return s.toString();
        }
    }

    static Stage progressStage(int done,int total) {
        if (total>0 && done>=0) return Stage.FUSE;
        if (total==0) {
            if (done==-1) return Stage.BACKEND;
            if (done==-2) return Stage.ALIGN;
            if (done==-3) return Stage.PREPARE;
        }
        return Stage.UNKNOWN;
    }

    static Stage diagnostic(String line) {
        if (line.startsWith("提交 RAW")) return Stage.CAPTURE;
        if (line.startsWith("读取连拍") || line.startsWith("开始清晰度")) return Stage.CHECK;
        if (line.startsWith("解码 RAW")) return Stage.DECODE;
        if (line.startsWith("RAW 准备完成")) return Stage.ALIGN;
        if (line.startsWith("编码 JPEG")) return Stage.ENCODE;
        if (line.startsWith("DNG 流式封装失败") || line.startsWith("封装全尺寸 DNG")) return Stage.PACK;
        return null; // Ignore logs, metrics and native debug strings.
    }

    static final class Job {
        final String id;
        final Kind kind;
        final ProcessingPolicy policy;
        private final LongSupplier clock;
        private final Consumer<Row> save;
        private final long start;
        private long changed, end;
        private Stage stage=Stage.UNKNOWN;
        private State state=State.RUNNING;
        private int done,total;
        private String reason="", location="";
        private Runnable signal;
        private Thread worker;
        private java.io.File spool;

        // The decoders and the camera both close the same burst. Retain the
        // original files until the native job has accepted every input tile.
        private static final java.util.Set<java.io.File> retained=
                java.util.Collections.newSetFromMap(new java.util.concurrent.ConcurrentHashMap<>());
        static boolean retained(java.io.File dir) {return retained.contains(dir);}
        synchronized void protectRaw() {
            if(spool!=null) retained.add(spool);
        }
        synchronized void fused() {
            if(spool==null || !retained.remove(spool)) return;
            java.io.File[] files=spool.listFiles();
            if(files!=null) for(java.io.File file:files)
                if(file.getName().matches("[0-9]+[.]raw")) file.delete();
            if(spool.delete() || !spool.exists()) RecoveryFiles.active.remove(spool.getName());
        }
        private boolean cancellable;

        Job(String id,Kind kind,LongSupplier clock,Consumer<Row> save) {
            this(id,kind,clock,save,null);
        }

        Job(String id,Kind kind,LongSupplier clock,Consumer<Row> save,ProcessingPolicy policy) {
            this.policy=policy;
            this.id=id; this.kind=kind; this.clock=clock; this.save=save;
            start=changed=clock.getAsLong();
        }

        synchronized Row snapshot() {
            long now=state.active() ? clock.getAsLong() : end;
            return new Row(id,kind,state,stage,now-start,now-changed,done,total,reason,location,
                    cancellable && state.active() && state!=State.CANCELLING,Retry.NONE,false,policy);
        }

        synchronized void location(String value) { location=value; save.accept(snapshot()); }

        synchronized void spool(java.io.File dir) {
            // Decode can still borrow the spool while the visible path already points at the merge.
            spool=dir;
            RecoveryFiles.active.add(dir.getName());
            location(dir.getName());
        }

        synchronized void stage(Stage next) {
            if (!state.active() || stage==Stage.PUBLISH || stage==next) return;
            stage=next;
            changed=clock.getAsLong();
            done=total=0;
            if (state!=State.CANCELLING) state=stage==Stage.QUEUE ? State.QUEUED : State.RUNNING;
            save.accept(snapshot());
        }

        synchronized void count(Stage next,int n,int size) {
            stage(next);
            if (!state.active() || stage!=next || size<=0 || n<0) return;
            if (total!=0 && total!=size) return;
            total=size;
            done=Math.max(done,Math.min(n,size));
        }

        synchronized void progress(int n,int size) {
            if (stage==Stage.ENCODE || stage==Stage.PACK || stage==Stage.PUBLISH) return;
            Stage next=progressStage(n,size);
            if (next==Stage.FUSE) count(next,n,size);
            else stage(next);
        }

        synchronized void allow(Runnable cancel) {
            signal=cancel;
            cancellable=true;
        }

        synchronized void processing(Thread owner) {
            worker=owner;
            signal=null;
            cancellable=true;
        }

        synchronized boolean stopping() { return state==State.CANCELLING; }

        boolean requestCancel() {
            Runnable action;
            synchronized (this) {
                if (!cancellable || !state.active() || stopping()) return false;
                state=State.CANCELLING;
                action=signal;
                // Never interrupt a Camera2 looper or a borrowed decoder. Native work may drain.
                if (worker!=null && (stage==Stage.PACK || stage==Stage.ALIGN ||
                        kind==Kind.NIGHT && (stage==Stage.BACKEND || stage==Stage.FUSE))) worker.interrupt();
                save.accept(snapshot());
            }
            if (action!=null) action.run();
            return true;
        }

        // Serializes the last pre-publication check with cancellation.
        synchronized boolean commit(Stage next) {
            if (stopping() || !state.active() || stage==Stage.PUBLISH) return false;
            cancellable=false;
            worker=null;
            signal=null;
            stage(next);
            return true;
        }

        synchronized void finish(State result,String detail) {
            if (!state.active()) return;
            state=result;
            reason=detail;
            if(spool!=null && retained(spool)) {
                if(result==State.FAILED && spool.isDirectory()) {
                    location=spool.getName();
                    reason=detail+" · 原始照片已保留，可在“处理与恢复”查看";
                    RecoveryFiles.active.remove(location);
                } else if(result==State.CANCELLED) {
                    // A cancelled reader may still be using the files.
                    retained.remove(spool);
                } else fused();
            }
            end=clock.getAsLong();
            // A deferred native reader can survive terminal delivery. Keep existing spools
            // protected for this process even if the diagnostic owner has already finished.
            if (spool!=null && !spool.exists()) RecoveryFiles.active.remove(spool.getName());
            signal=null; worker=null;
            save.accept(snapshot());
        }
    }

    static Row export(JtlExportQueue.Item item, boolean owned, String source, long now) {
        Stage stage=Stage.RENDER;
        State state=State.RUNNING;
        String reason="";
        Retry retry=Retry.NONE;
        boolean cancel=false;
        switch (item.state) {
            case QUEUED:
                stage=Stage.QUEUE; cancel=true;
                state=item.attempts>0 && !owned ? State.INTERRUPTED : State.QUEUED;
                if (!owned) {
                    if (source.isEmpty()) reason="请在调色中重新打开同一原片";
                    else { retry=Retry.OPEN_SOURCE; reason="重开原片后核对内容并继续导出"; }
                } else if (item.attempts>0) reason="等待兼容模式重试";
                break;
            case RUNNING: cancel=owned; break;
            case STAGED: stage=Stage.STAGED; break;
            case PUBLISHING: stage=Stage.PUBLISH; break;
            case PUBLISHED: stage=Stage.PUBLISH; state=State.DONE; break;
            case UNCERTAIN:
                stage=Stage.PUBLISH; state=State.UNCERTAIN; reason="请检查相册，不能重复发布"; break;
            case CANCELLED:
                state=State.CANCELLED; stage=Stage.UNKNOWN;
                if (item.attempts>0) reason="已阻止保存，处理进程可能仍在收尾";
                break;
            case FAILED:
                state=State.FAILED; stage=Stage.UNKNOWN;
                reason=!item.failure.isEmpty() ? item.failure :
                        item.attempts>=2 ? "已达到重试上限" : "导出失败，命令已结束";
                break;
        }
        long at=item.live() ? now : item.changed;
        return new Row("E"+item.id,Kind.EXPORT,state,stage,item.started<0 ? -1 : at-item.started,
                item.changed<0 || !item.live() ? -1 : at-item.changed,0,0,reason,source,cancel,retry,false);
    }
}
