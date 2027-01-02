package com.prismraw.camera;

import java.util.HashMap;
import java.util.Map;
import static com.prismraw.camera.ProcessingModel.Kind;

/** Process-local owners only. The service serializes all changes on the main looper. */
final class ProcessingKeepalive {
    enum Change { NONE, START, UPDATE, STOP }
    private final Map<String,Kind> jobs=new HashMap<>();

    Change begin(String id,Kind kind) {
        if (jobs.putIfAbsent(id,kind)!=null) return Change.NONE;
        return jobs.size()==1 ? Change.START : Change.UPDATE;
    }

    Change finish(String id) {
        if (jobs.remove(id)==null) return Change.NONE;
        return jobs.isEmpty() ? Change.STOP : Change.UPDATE;
    }

    boolean active() { return !jobs.isEmpty(); }
    boolean exporting() { return jobs.containsValue(Kind.EXPORT); }

    String text() {
        if (jobs.isEmpty()) return "";
        Kind kind=jobs.values().iterator().next();
        String label=kind.text;
        if (kind==Kind.NIGHT) label="夜景合成";
        if (kind==Kind.EXPORT) label="JTL 显影导出";
        if (kind==Kind.RAW) label="保存 RAW";
        for (Kind other:jobs.values()) if (other!=kind) { label="照片处理"; break; }
        return label+" · "+jobs.size()+" 项进行中";
    }
}
