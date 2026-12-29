package com.prismraw.camera;

import java.util.Map;

/** Private preference index for regular Camera2 RAW_SENSOR + PREVIEW only.
 * Values identify closed scan files. They cannot recreate a live FlashArm. */
final class FlashSetup {
    static String lens(String route) {
        return "auto.v1."+route.length()+":"+route+".";
    }
    static String key(String owner,String sensor,String physical,String raw,String preview) {
        String id=owner.equals(sensor)?owner:owner+"/"+sensor;
        return lens(id)+raw+"."+preview+"."+(physical==null?"-":"+"+physical);
    }
    static boolean file(String name) {
        return name!=null && name.matches("run_[0-9]{1,19}_[0-9]{1,19}\\.json");
    }
    static String enabled(Object value) {
        return value instanceof String && file((String)value)?(String)value:null;
    }
    static String history(Object value) {
        if (value instanceof String && ((String)value).startsWith("off:"))
            value=((String)value).substring(4);
        return enabled(value);
    }
    static boolean cleanRestart(int action,long previous,long verified,boolean enabled,boolean cleanExit) {
        return action==1 && previous>0 && previous==verified && enabled && cleanExit;
    }
    // The lens hint can select a stream, never authorize Apply. Once preview
    // arrives we require the whole key, including its actual physical ID.
    static String preferred(Map<String,?> all,String route) {
        String prefix=lens(route),key=null,last=null;
        for (String k:all.keySet()) if (k.startsWith(prefix)) {
            String name=enabled(all.get(k));
            if (name!=null && (last==null || name.compareTo(last)>0)) {
                key=k; last=name;
            }
        }
        return key;
    }

    // One automatic attempt per preview identity. A failed or cancelled check
    // must not loop on UI refreshes, or rearm after a deliberate user edit.
    private Object owner;
    private long revision;
    boolean disconnected;
    void reset() { owner=null; }
    boolean eligible(Object session,long version,int mode,boolean resumed,boolean permitted) {
        return session!=null && mode==0 && resumed && permitted && !disconnected &&
                (session!=owner || version!=revision);
    }
    void used(Object session,long version) { owner=session; revision=version; }
}
