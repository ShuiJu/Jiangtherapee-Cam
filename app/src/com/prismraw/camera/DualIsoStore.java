package com.prismraw.camera;

import java.util.Map;

/** One atomic preference per sensor route. No session-global "last ISO". */
final class DualIsoStore {
    final String key;
    final int minimum, ceiling;
    final int second, drop;
    final boolean selected, measured;

    static String key(String owner,String sensor,String physical) {
        return "dualIso.v1."+owner.length()+":"+owner+sensor.length()+":"+sensor+
                (physical==null ? "-" : "+"+physical);
    }

    DualIsoStore(Map<String,?> prefs,String key,int minimum,int ceiling) {
        this.key=key;
        this.minimum=minimum;
        this.ceiling=ceiling;
        Object entry=prefs.get(key);
        int iso=0,percent=0;
        boolean active=false,done="none".equals(entry);
        if (entry instanceof String && !done) {
            String[] fields=((String)entry).split(",",-1);
            if (fields.length==3) try {
                int i=Integer.parseInt(fields[0]),p=Integer.parseInt(fields[1]);
                if (i>minimum && i<=ceiling && p>=25 && p<=100 &&
                        ("1".equals(fields[2]) || "0".equals(fields[2]))) {
                    iso=i;
                    percent=p;
                    active="1".equals(fields[2]);
                    done=true;
                }
            } catch (NumberFormatException ignored) { /* Invalid records never unlock a gain. */ }
        }
        second=iso;
        drop=percent;
        selected=active;
        measured=done;
    }

    String record(int iso,int percent,boolean chooseSecond) {
        if (iso==0) return "none";
        if (iso<=minimum || iso>ceiling || percent<25 || percent>100)
            throw new IllegalArgumentException("Unverified gain");
        return iso+","+percent+","+(chooseSecond ? 1 : 0);
    }

    int target() { return selected ? second : minimum; }
}
