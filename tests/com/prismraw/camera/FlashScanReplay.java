package com.prismraw.camera;

import java.util.Scanner;
import static com.prismraw.camera.FlashScanPolicy.*;

/** Host bridge for flash_scan_compare.py. The policy only sees results for shots it requests. */
public final class FlashScanReplay implements Session {
    private final Scanner input=new Scanner(System.in);
    private int visits;
    private long pipeline,frame;

    public void begin(Speed speed,boolean confirm) {
        visits++;
        pipeline=0;
        System.out.println((confirm?"CONFIRM ":"SCREEN ")+speed.req+" "+dryCount(confirm));
        long e=input.nextLong(), skew=input.nextLong();
        frame=input.nextLong();
        speed.measured(e,skew,frame);
    }

    public Result fire(int tick,int trial) {
        long delay=tick*Q;
        System.out.println("FIRE "+tick+" "+trial+" "+preRoll(pipeline,frame,delay));
        String id=input.next();
        boolean full=input.nextBoolean();
        long observed=input.nextLong()+delay;
        pipeline=pipeline==0?observed:Math.min(pipeline,observed);
        return new Result(id,full);
    }

    public int closeVisit() { return visits; }

    public static void main(String[] args) throws Exception {
        FlashScanReplay replay=new FlashScanReplay();
        long[] grid=new long[args.length];
        for (int i=0;i<args.length;i++) grid[i]=Long.parseLong(args[i]);
        FlashScanPolicy policy=new FlashScanPolicy(grid);
        String state=policy.scan(replay);
        Speed best=policy.fastest(true);
        System.out.println("DONE "+state+" "+(best==null?"":best.req+" "+best.pick(true).tick+" "+
                String.join(" ",best.pick(true).ids)));
    }
}
