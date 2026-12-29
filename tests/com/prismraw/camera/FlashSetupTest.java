package com.prismraw.camera;

import java.util.*;
import static com.prismraw.camera.FlashSetup.*;

public final class FlashSetupTest {
    public static void main(String[] args) {
        String raw="4032x3024", preview="1920x1440";
        String x=key("0","0","2",raw,preview), n=key("4","4","0",raw,preview);
        String winner="run_1798549014019_95565037749187.json";
        Map<String,String> data=new HashMap<>();
        data.put("last",winner);
        assert preferred(data,"0")==null;
        data.put(x,winner);
        data.put(n,"run_1798546685654_5379045732768506.json");
        Map<String,String> reopened=new HashMap<>(data);
        assert x.equals(preferred(reopened,"0")) && n.equals(preferred(reopened,"4"));
        assert preferred(reopened,"0/2")==null && preferred(reopened,"2")==null;
        assert preferred(reopened,"00")==null && preferred(reopened,"4/0")==null;
        assert winner.equals(enabled(reopened.get(key("0","0","2",raw,preview))));
        for (String other:Arrays.asList(key("0","2","2",raw,preview),key("0","0",null,raw,preview),
                key("2","2",null,raw,preview),key("0","0","2","4032x3000",preview),
                key("0","0","2",raw,"1920x1080"))) assert enabled(reopened.get(other))==null;
        assert !key("3","3",null,raw,preview).equals(key("3","3","null",raw,preview));
        reopened.put(x,"off:"+winner);
        assert x.equals(preferred(new HashMap<>(reopened),"0")); // explicit ON reuses a 6J Restore
        assert enabled(reopened.get(x))==null && winner.equals(history(reopened.get(x)));
        assert n.equals(preferred(reopened,"4"));
        for (String bad:Arrays.asList("../"+winner,"run_1_2_3.json","run_1_2Xjson","",null)) {
            reopened.put(x,bad);
            assert preferred(reopened,"0")==null && history(bad)==null;
        }
        System.out.println("FlashSetupTest passed");
    }
}
