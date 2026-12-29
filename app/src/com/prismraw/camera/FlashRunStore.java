package com.prismraw.camera;

import android.os.SystemClock;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.*;
import org.json.*;

/** Only accessed on the serialized scan executor. */
final class FlashRunStore {
    final File directory,file;
    final String id;
    final JSONObject root, battery;
    final JSONArray visits=new JSONArray(), attempts=new JSONArray();
    JSONObject visit, pending;
    int submissions, completed;
    long minFree=Long.MAX_VALUE;
    int minBattery=101;
    static Object value(Object v) { return v==null?JSONObject.NULL:v; }
    static JSONObject obj(Object... pairs) {
        JSONObject j=new JSONObject();
        try {
            for (int i=0;i<pairs.length;i+=2) j.put((String)pairs[i],value(pairs[i+1]));
        } catch (JSONException ex) { throw new IllegalArgumentException(ex); }
        return j;
    }
    static void set(JSONObject j,String key,Object v) {
        try { j.put(key,value(v)); } catch (JSONException ex) { throw new IllegalArgumentException(ex); }
    }

    // Recheck the actual closed confirmation visit, including when Apply reads history.
    static boolean confirmed(JSONObject run) {
        try {
            JSONObject best=run.getJSONObject("best");
            int id=best.getInt("visitId");
            JSONObject v=run.getJSONArray("visits").getJSONObject(id-1);
            JSONArray ids=best.getJSONArray("ids"), attempts=run.getJSONArray("attempts");
            long latency=best.getInt("tick")*FlashScanPolicy.Q;
            JSONObject config=run.getJSONObject("config"),route=run.getJSONObject("route");
            int tick=best.getInt("tick");
            long e=best.getLong("actualENs"),skew=best.getLong("skewNs");
            FlashScanPolicy.Bounds bounds=new FlashScanPolicy.Bounds(e,skew);
            if (run.getInt("schemaVersion")!=2 || FlashHistory.key(route)==null ||
                    !"RAW-green-v3".equals(config.getString("algorithm")) || !"0483:572B".equals(config.getString("hid")) ||
                    config.getInt("iso")!=route.getInt("minIso") || config.getLong("stepNs")!=FlashScanPolicy.Q ||
                    config.getLong("marginNs")!=FlashTiming.MARGIN || e<=0 || skew<0 ||
                    bounds.skip!=null || tick<bounds.lo || tick>bounds.hi ||
                    best.getLong("calibratedLeadNs")<=0 || best.getLong("calibratedLeadNs")!=v.getLong("calibratedLeadNs") ||
                    v.getLong("frameDurationNs")<e || v.getLong("previewSkewNs")!=skew ||
                    !"SCAN".equals(run.getString("mode")) || !run.has("pending") || run.isNull("endNs") ||
                    !"CONFIRM".equals(v.getString("phase")) || !"VALID".equals(v.getString("validity")) ||
                    v.getInt("visitId")!=id || v.isNull("driftId") || ids.length()!=10 ||
                    v.getLong("requestedExposureNs")!=best.getLong("requestedExposureNs") ||
                    v.getLong("actualENs")!=best.getLong("actualENs") || v.getLong("skewNs")!=best.getLong("skewNs") ||
                    best.getLong("latencyNs")!=latency) return false;
            int full=0,drifts=0;
            for (int i=0;i<attempts.length();i++) {
                JSONObject a=attempts.getJSONObject(i);
                if (a.getInt("visitId")!=id) continue;
                if ("DRIFT".equals(a.getString("role"))) {
                    if (full!=10 || !a.getBoolean("valid") || !"NO_FLASH".equals(a.getString("status")) ||
                            !a.getString("shotId").equals(v.getString("driftId")) ||
                            !a.getString("calibrationId").equals(v.getString("baselineId"))) return false;
                    drifts++;
                }
                if (!"SYNC".equals(a.getString("role"))) continue;
                if (!a.getBoolean("valid") || !a.getBoolean("timingOK") || !"full".equals(a.getString("outcome")) ||
                        !"FIRED".equals(a.getString("status")) || a.getInt("usbBytes")!=64 ||
                        a.getLong("submitNs")<=0 || a.getLong("completionNs")<a.getLong("submitNs") ||
                        !a.getString("calibrationId").equals(v.getString("baselineId")) ||
                        a.getLong("latencyNs")!=latency || !a.getString("shotId").equals(ids.getString(full)) ||
                        !a.getString("shotId").equals(run.getString("runId")+"_"+(i+1))) return false;
                full++;
            }
            return drifts==1 && FlashArm.confirmed(run.getString("state"),run.getBoolean("previewRestored"),
                    !run.isNull("pending"),full,v.getDouble("maxBandDrift"));
        } catch (JSONException invalid) { return false; }
    }
    FlashRunStore(File dir,long start,long request,int iso,int tick,String device,int level) {
        directory=dir;
        long epoch=System.currentTimeMillis();
        id="run_"+epoch+"_"+start;
        file=new File(dir,id+".json");
        battery=obj("start",level);
        JSONObject config=obj("algorithm","RAW-green-v3","bandCount",FlashRawProfile.BANDS,
                "device",device,"hid","0483:572B","powerAssumed","1/64","clock","elapsedRealtimeNanos",
                "marginNs",FlashTiming.MARGIN,"transferReserveNs",3500000,"stepNs",FlashScanPolicy.Q,
                "minRowExclusive",0,"minBandExclusive",FlashRawProfile.SIGNAL,"stepFloor",FlashRawProfile.STEP_FLOOR,
                "weakerRowStepDivisor",FlashRawProfile.STEP_DIVISOR,"samePhaseStepDivisor",4,"driftMax",FlashRawProfile.DRIFT,
                "screenTrials",2,"confirmationTrials",FlashScanPolicy.TRIALS,"maxBlocks",FlashScanPolicy.BLOCKS);
        root=obj("schemaVersion",2,"runId",id,"startEpochMs",epoch,"startNs",start,"endNs",null,
                "config",config,"manualBefore",obj("requestedExposureNs",request,"iso",iso,"tick",tick),
                "battery",battery,"visits",visits,"attempts",attempts,"best",null,"unresolved",new JSONArray());
    }
    void resources(int level,long free,int thermal) {
        minBattery=Math.min(minBattery,level);
        minFree=Math.min(minFree,free);
        set(battery,"end",level); set(battery,"minimum",minBattery);
        set(root,"minimumFreeBytes",minFree); set(root,"thermalStatus",thermal);
    }
    void open(FlashScanPolicy.Speed speed,String phase,long frame) {
        visit=obj("visitId",visits.length()+1,"phase",phase,"requestedExposureNs",speed.req,
                "requestedFrameDurationNs",frame,"calIds",new JSONArray(),
                "validity","PENDING","baselineId",null,"driftId",null,"maxBandDrift",null,"skipReason",null);
        visits.put(visit);
    }
    void measured(FlashScanPolicy.Speed v) {
        set(visit,"actualENs",v.e); set(visit,"skewNs",v.s); set(visit,"frameDurationNs",v.duration);
        set(visit,"loTick",v.bounds.lo); set(visit,"hiTick",v.bounds.hi);
    }
    long prepare(FlashShot s,int trial) {
        long reserved=SystemClock.elapsedRealtimeNanos();
        s.runId=id; s.seq=attempts.length()+1;
        pending=obj("seq",s.seq,"visitId",visits.length(),"role",s.role,"latencyNs",s.latency,
                "trial",trial,"calibrationId",s.baseline,"reservedNs",reserved);
        return reserved;
    }
    void record(FlashShot s,String issue) {
        if (s.transfer.submit>0) submissions++;
        if ("FIRED".equals(s.transfer.status)) completed++;
        set(pending,"shotId",s.id);
        set(pending,"file",s.id==null?null:s.id+".json");
        set(pending,"status",s.transfer.status); set(pending,"usbBytes",s.transfer.bytes);
        set(pending,"submitNs",s.transfer.submit>0?s.transfer.submit:null);
        set(pending,"completionNs",s.transfer.complete>0?s.transfer.complete:null);
        set(pending,"timingOK",s.sync ? issue==null && "FIRED".equals(s.transfer.status) &&
                s.transfer.bytes==64 && s.transfer.complete>=s.transfer.submit : null);
        JSONArray reasons=new JSONArray();
        if (issue!=null) reasons.put(issue);
        if (s.sync && !"FIRED".equals(s.transfer.status)) reasons.put(s.transfer.detail);
        set(pending,"reasons",reasons);
        set(pending,"optical",s.profile==null?"unknown":s.profile.optical);
        set(pending,"outcome",s.sync?s.outcome:s.role);
        set(pending,"clipped",s.raw==null?null:s.raw.clipped());
        set(pending,"newClipped",s.raw==null?null:s.raw.newClipped);
        set(pending,"dng",s.name);
        set(pending,"savedNs",SystemClock.elapsedRealtimeNanos());
        set(pending,"valid",false);
        attempts.put(pending);
        pending=null;
    }
    void close(String validity,String reason) {
        if (visit==null || !"PENDING".equals(visit.optString("validity"))) return;
        set(visit,"validity",validity);
        set(visit,"skipReason",reason);
        for (int i=attempts.length()-1;i>=0;i--) {
            JSONObject a=attempts.optJSONObject(i);
            if (a.optInt("visitId")!=visits.length()) break;
            set(a,"valid","VALID".equals(validity));
        }
    }
    private JSONArray windows(FlashScanPolicy.Speed v,boolean adjacent) {
        JSONArray out=new JSONArray();
        for (List<Integer> run:v.runs(adjacent)) {
            int a=run.get(0),b=run.get(run.size()-1);
            JSONArray gaps=new JSONArray();
            for (int i=1;i<run.size();i++) gaps.put(run.get(i)-run.get(i-1));
            Integer left=v.points.lowerKey(a), right=v.points.higherKey(b);
            out.put(obj("members",new JSONArray(run),"first",a,"last",b,"gaps",gaps,
                    "leftFailed",left!=null && !v.points.get(left).passing()?left:null,
                    "rightFailed",right!=null && !v.points.get(right).passing()?right:null));
        }
        return out;
    }
    void summarize(FlashScanPolicy policy,FlashScanPolicy.Speed winner,FlashScanPolicy.Point chosen) {
        JSONArray shutters=new JSONArray(), unresolved=new JSONArray();
        for (FlashScanPolicy.Speed v:policy.grid) {
            JSONArray ticks=new JSONArray(),confirmed=new JSONArray();
            for (FlashScanPolicy.Point p:v.points.values()) {
                JSONArray ids=new JSONArray();
                JSONObject counts=new JSONObject();
                for (int i=0;i<attempts.length();i++) {
                    JSONObject a=attempts.optJSONObject(i);
                    if (!a.optBoolean("valid") || !"SYNC".equals(a.optString("role")) ||
                        a.optLong("latencyNs")!=p.tick*FlashScanPolicy.Q ||
                        visits.optJSONObject(a.optInt("visitId")-1).optLong("requestedExposureNs")!=v.req) continue;
                    String label=a.optString("outcome");
                    set(counts,label,counts.optInt(label)+1); ids.put(a.optString("shotId"));
                }
                ticks.put(obj("tick",p.tick,"screenFull",p.screen,"confirmAttempts",p.n,"confirmFull",p.full,
                        "ids",ids,"counts",counts,"confirmIds",new JSONArray(p.ids)));
                if (p.confirmed()) confirmed.put(p.tick);
                if (p.eligible() && (winner==null || v.e<winner.e))
                    unresolved.put(obj("requestedExposureNs",v.req,"tick",p.tick));
            }
            FlashScanPolicy.Point best=v==winner ? chosen:v.pick(true);
            if (best==null) best=v.pick(false);
            boolean tie=false;
            for (FlashScanPolicy.Speed w:policy.grid) if (w!=v && v.e>0 && w.e==v.e) tie=true;
            shutters.put(obj("requestedExposureNs",v.req,"actualENs",v.e>0?v.e:null,"skewNs",v.e>0?v.s:null,
                    "measuredTie",tie,"skipReason",v.e==0?"UNVISITED":v.skip,"ticks",ticks,
                    "screenRuns",windows(v,false),"windows",windows(v,true),"confirmed",confirmed,
                    "bestTick",best==null?null:best.tick,"grade",best==null?"none":best.confirmed()?"confirmed":"provisional"));
        }
        set(root,"shutters",shutters); set(root,"unresolved",unresolved);
        if (winner!=null) set(root,"best",obj("requestedExposureNs",winner.req,"actualENs",winner.e,
                "skewNs",winner.s,"tick",chosen.tick,"latencyNs",chosen.tick*FlashScanPolicy.Q,
                "visitId",chosen.visit,"ids",new JSONArray(chosen.ids),
                "calibratedLeadNs",visits.optJSONObject(chosen.visit-1).optLong("calibratedLeadNs")));
    }
    String snapshot(FlashScanPolicy.Gate gate,String state,String reason,boolean end) {
        set(root,"state",state); set(root,"reason",reason); set(root,"pending",pending);
        set(root,"budgets",obj("reserved",gate.reserved,"dry",gate.dry,"max",FlashScanPolicy.MAX,"submitted",submissions,"completed",completed,
                "minGapNs",FlashScanPolicy.GAP,"dispatchSeconds",FlashScanPolicy.Gate.DISPATCH_SECONDS,
                "disarmSeconds",FlashScanPolicy.Gate.DISARM_SECONDS));
        if (end) set(root,"endNs",SystemClock.elapsedRealtimeNanos());
        return root.toString();
    }
    void evidence(FlashShot s) throws IOException,JSONException {
        atomic(new File(directory,s.id+".json"),java.nio.ByteBuffer.wrap(s.evidence().toString().getBytes(StandardCharsets.UTF_8)));
    }
    void plane(FlashShot s,java.nio.ByteBuffer data) throws IOException {
        atomic(new File(directory,s.id+".raw"),data);
    }
    void write(String data,boolean first) throws IOException {
        if (first && file.exists()) throw new IOException("Run ID collision");
        atomic(file,java.nio.ByteBuffer.wrap(data.getBytes(StandardCharsets.UTF_8)));
    }
    private void atomic(File file,java.nio.ByteBuffer data) throws IOException {
        File temp=new File(directory,file.getName()+".tmp");
        try (FileOutputStream out=new FileOutputStream(temp)) {
            while (data.hasRemaining()) out.getChannel().write(data);
            out.getFD().sync();
        }
        Files.move(temp.toPath(),file.toPath(),StandardCopyOption.ATOMIC_MOVE,StandardCopyOption.REPLACE_EXISTING);
    }
}
