package com.prismraw.camera;

import java.io.*;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import static com.prismraw.camera.RawClipping.check;

/** Read-only bridge to the two independent RawStore.audit files. Parse on a background thread. */
final class ClippingDiagnostics {
    static final int MAX_BYTES=128*1024;
    RawClipping raw;
    String unavailable="尚无 RAW 高光探测记录";
    CaptureProvenance.Raster raster;
    long rasterMs;

    static ClippingDiagnostics read(File files) {
        ClippingDiagnostics view=new ClippingDiagnostics();
        File meter=new File(files,"last-raw-metering.json"), output=new File(files,"n7-processing.json");
        try {
            Map<?,?> record=load(meter);
            if (record!=null) view.probe(record,meter.lastModified());
        } catch (IOException | RuntimeException bad) { view.unavailable="上次 RAW 测量记录不完整或无法读取"; }
        try {
            Map<?,?> record=load(output);
            if (record!=null) {
                view.rasterMs=output.lastModified();
                view.raster=raster(record);
            }
        } catch (IOException | RuntimeException bad) { view.raster=null; }
        return view;
    }

    private static Map<?,?> load(File file) throws IOException {
        Path path=file.toPath();
        if (Files.notExists(path,LinkOption.NOFOLLOW_LINKS)) return null;
        check(Files.isRegularFile(path,LinkOption.NOFOLLOW_LINKS));
        long size=Files.size(path);
        check(size>0 && size<=MAX_BYTES);
        byte[] bytes=new byte[(int)size];
        try (DataInputStream input=new DataInputStream(Files.newInputStream(path,LinkOption.NOFOLLOW_LINKS))) {
            input.readFully(bytes);
            check(input.read()==-1);
        }
        String json=StandardCharsets.UTF_8.newDecoder().decode(ByteBuffer.wrap(bytes)).toString();
        return new Json(json).document();
    }

    private static int integer(Map<?,?> map,String key) {
        return Math.toIntExact((Long)map.get(key));
    }

    private static String failure(Object value) {
        if (value==null) return "";
        try { return CameraAdvice.failure(MeteredCapture.Failure.valueOf((String)value)); }
        catch (IllegalArgumentException unknown) { return "探测未完成"; }
    }

    private void probe(Map<?,?> record,long modified) {
        ExposureMetering policy=ExposureMetering.valueOf((String)record.get("mode"));
        String failure=failure(record.get("failure"));
        if (policy==ExposureMetering.STANDARD) {
            unavailable="上次记录使用标准模式，未扫描 RAW 高光";
            return;
        }
        List<?> probes=(List<?>)record.get("probes");
        int count=probes.size(),best=integer(record,"best");
        check(count<=ExposureMetering.Search.MAX_FRAMES && integer(record,"count")==count && best>=0 && best<=count);
        if (count==0) {
            unavailable=failure.isEmpty() ? "上次未取得有效探测帧" : "上次未取得探测帧 · "+failure;
            return;
        }
        int index=best==0 ? count : best;
        Map<?,?> p=(Map<?,?>)probes.get(index-1);
        int white=integer(p,"white"), rank=integer(p,"rank");
        long[] samples=new long[4],clips=new long[4];
        List<?> channels=(List<?>)p.get("channels");
        check(channels.size()==4);
        int seen=0;
        for (Object entry:channels) {
            Map<?,?> c=(Map<?,?>)entry;
            int i=RawHighlightMeter.Channel.valueOf((String)c.get("channel")).ordinal();
            check((seen & (1<<i))==0);
            seen|=1<<i;
            samples[i]=(Long)c.get("samples");
            clips[i]=(Long)c.get("clipped");
        }
        long ns=p.containsKey("actualNs") ? (Long)p.get("actualNs") : 0;
        int iso=p.containsKey("actualIso") ? integer(p,"actualIso") : 0;
        long stamp=record.containsKey("recordedMs") ? (Long)record.get("recordedMs") : modified;
        check(ns>=0 && iso>=0 && stamp>=0);
        RawClipping.Grid grid=null;
        RawClipping.Black black=null;
        RawLayout.Cfa cfa=null;
        if (record.get("rawClipping") instanceof Map) {
            Map<?,?> ext=(Map<?,?>)record.get("rawClipping");
            try {
                check(integer(ext,"version")==1 && integer(ext,"probe")==index);
                RawLayout.Cfa phase=RawLayout.Cfa.valueOf((String)ext.get("cfa"));
                RawClipping.Grid candidate=new RawClipping.Grid(integer(ext,"width"),integer(ext,"height"));
                candidate.decode((String)ext.get("cells"),phase,samples,clips);
                cfa=phase;
                grid=candidate;
                if (ext.containsKey("black")) {
                    List<?> levels=(List<?>)ext.get("black");
                    check(levels.size()==4);
                    float[] values=new float[4];
                    for (int i=0;i<4;i++) {
                        values[i]=((Number)levels.get(i)).floatValue();
                        check(values[i]>=0 && values[i]<white);
                    }
                    black=new RawClipping.Black(values,(Boolean)ext.get("dynamicBlack"));
                }
            } catch (RuntimeException invalid) { /* The legacy measurement can stand alone. */ }
        }
        RawClipping result=new RawClipping(policy,white,rank,index,count,best!=0,ns,iso,stamp,
                failure,samples,clips,grid,black,cfa);
        if (p.containsKey("accepted")) check((Boolean)p.get("accepted")==(result.clipped<=result.allowed()));
        raw=result;
    }

    private static CaptureProvenance.Raster raster(Map<?,?> record) {
        if (!record.containsKey("dngNegativeSamples") || !record.containsKey("dngHighlightSamples")) return null;
        double[] metrics=new double[CaptureProvenance.Raster.EXTENDED];
        metrics[33]=((Number)record.get("dngNegativeSamples")).doubleValue();
        metrics[34]=((Number)record.get("dngHighlightSamples")).doubleValue();
        metrics[35]=((Number)record.get("dngNegativeLoss")).doubleValue();
        metrics[36]=((Number)record.get("dngHighlightLoss")).doubleValue();
        metrics[16]=record.containsKey("dngClippedSamples") ? ((Number)record.get("dngClippedSamples")).doubleValue()
                : metrics[33]+metrics[34];
        return CaptureProvenance.Raster.read(metrics);
    }

    // The host gate has no Android JSON runtime. Bound nesting and value count independently
    // of file size, including ignored fields. Preserve integral nanoseconds exactly.
    private static final class Json {
        final String text;
        int pos,remaining=4096;
        Json(String text) { this.text=text; }

        Map<?,?> document() {
            Map<?,?> record=(Map<?,?>)value(0);
            space();
            check(record!=null && pos==text.length());
            return record;
        }

        private void space() {
            while (pos<text.length() && " \t\n\r".indexOf(text.charAt(pos))>=0) pos++;
        }

        private boolean take(char ch) {
            if (pos>=text.length() || text.charAt(pos)!=ch) return false;
            pos++;
            return true;
        }

        private Object value(int depth) {
            check(depth<=12 && --remaining>=0);
            space();
            if (take('{')) {
                Map<String,Object> map=new HashMap<>();
                space();
                if (take('}')) return map;
                do {
                    space();
                    String key=string();
                    space();
                    check(take(':') && !map.containsKey(key));
                    map.put(key,value(depth+1));
                    space();
                } while (take(','));
                check(take('}'));
                return map;
            }
            if (take('[')) {
                List<Object> items=new ArrayList<>();
                space();
                if (take(']')) return items;
                do {
                    items.add(value(depth+1));
                    space();
                } while (take(','));
                check(take(']'));
                return items;
            }
            if (text.charAt(pos)=='"') return string();
            if (text.startsWith("true",pos)) { pos+=4; return Boolean.TRUE; }
            if (text.startsWith("false",pos)) { pos+=5; return Boolean.FALSE; }
            if (text.startsWith("null",pos)) { pos+=4; return null; }
            int start=pos;
            take('-');
            if (!take('0')) digits();
            boolean decimal=take('.');
            if (decimal) digits();
            if (take('e') || take('E')) {
                decimal=true;
                if (!take('+')) take('-');
                digits();
            }
            check(pos-start<=48);
            String token=text.substring(start,pos);
            if (!decimal) return Long.valueOf(token);
            double number=Double.parseDouble(token);
            check(Double.isFinite(number));
            return number;
        }

        private void digits() {
            int start=pos;
            while (pos<text.length() && text.charAt(pos)>='0' && text.charAt(pos)<='9') pos++;
            check(pos>start);
        }

        private String string() {
            check(take('"'));
            StringBuilder out=new StringBuilder();
            while (!take('"')) {
                char c=text.charAt(pos++);
                check(c>=32);
                if (c=='\\') {
                    char esc=text.charAt(pos++);
                    if (esc=='u') {
                        int code=0;
                        for (int i=0;i<4;i++) {
                            int digit=Character.digit(text.charAt(pos++),16);
                            check(digit>=0);
                            code=16*code+digit;
                        }
                        c=(char)code;
                    } else {
                        int index="\"\\/bfnrt".indexOf(esc);
                        check(index>=0);
                        c="\"\\/\b\f\n\r\t".charAt(index);
                    }
                }
                out.append(c);
            }
            return out.toString();
        }
    }
}
