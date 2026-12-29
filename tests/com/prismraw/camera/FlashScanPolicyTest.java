package com.prismraw.camera;

import static com.prismraw.camera.FlashScanPolicy.*;

public final class FlashScanPolicyTest {
    public static void main(String[] args) throws Exception {
        // X3Sync 20261229-0531-autoscan3 screen outcomes, in ascending/reversed order.
        FlashScanPolicy policy=new FlashScanPolicy();
        int[] us={124961,66504,49927,41641,33263,24955,16626,7980,29124};
        String[] labels={"ffffff","fffffa","fafafa","faffaf","faffaf","aaaaaa","aaapfa","","pafa aa".replace(" ","")};
        for (int i=0;i<us.length;i++) {
            Speed v=i==8?policy.refine():policy.grid.get(i);
            v.measured(us[i]*1000L,8448000,frame(v.req));
            if (i==8) assert v.req==29166666;
            java.util.List<Integer> ticks=v.bounds.ticks(v.req);
            assert labels[i].length()==ticks.size()*2;
            for (int k=0;k<labels[i].length();k++) {
                int tick=ticks.get(Math.min(k,labels[i].length()-1-k));
                Point point=v.points.computeIfAbsent(tick,Point::new);
                if (labels[i].charAt(k)=='f') point.screen++;
            }
        }
        Speed v=policy.challenger(0);
        assert v.req==ns(15);
        Point control=v.pick(false);
        assert control.tick==55;
        control.n=10; control.full=9;
        assert !control.confirmed() && !control.eligible();
        assert policy.challenger(2).req==ns(8);
        control.full=10;
        v=policy.challenger(1);
        assert v.req==ns(30) && v.pick(false).tick==22;
        v.pick(false).n=1;
        v=policy.challenger(2);
        assert v.req==ns(24) && v.pick(false).tick==31;
        Point winner=v.pick(false);
        winner.n=winner.full=10;
        assert policy.fastest(true)==v && policy.fastest(false).req==ns(30);
        assert v.neighbors(31).equals(java.util.Collections.singletonList(30));
        assert policy.challenger(3)==null;
        System.out.println("FlashScanPolicyTest passed");
    }
}
