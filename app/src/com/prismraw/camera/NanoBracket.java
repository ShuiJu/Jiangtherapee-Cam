package com.prismraw.camera;

import java.util.ArrayList;
import java.util.List;

/** Meter hints select brackets. Only verified sensor measurements select merge inputs. */
final class NanoBracket {
    static final int BASE = 20;
    static final class Step {
        final long ns;
        final int iso;
        Step(long ns, int iso) { this.ns = ns; this.iso = iso; }
    }
    final int shortStops, longStops;

    NanoBracket(int[] preview) {
        int near=0, white=0, shadow=0, visible=0;
        for (int pixel : preview) {
            int peak=Math.max((pixel>>16)&255,Math.max((pixel>>8)&255,pixel&255));
            if (peak>=242) near++;
            if (peak>=252) white++;
            if (peak>=5 && peak<65) shadow++;
            if (peak>=65) visible++;
        }
        int n=preview.length;
        shortStops=white>=Math.max(2,n/2000) ? 5 : near>=Math.max(3,n/1000) ? 2 : 0;
        longStops=shadow<=n/20 || visible==0 ? 0 : shadow>n/3 ? 5 : shadow>n/6 ? 3 : 2;
    }

    List<Step> plan(long base,int iso,long minimum,long maximum,int minIso) {
        ArrayList<Step> steps=new ArrayList<>();
        if (base<minimum || minimum<=0 || iso<minIso || minIso<=0) return steps;
        double product=base*(double)iso;
        // Preserve gain calibration, changing ISO only at the hardware shutter floor.
        long last=base;
        for (int stops : new int[]{2,5}) {
            if (shortStops<stops) break;
            double target=product/(1<<stops);
            long ns=Math.max(minimum,(long)Math.ceil(target/iso));
            int gain=Math.max(minIso,(int)Math.ceil(target/ns));
            if (ns*(double)gain<last*(double)(steps.isEmpty()?iso:steps.get(0).iso)*.70) {
                steps.add(new Step(ns,gain));
                last=ns;
            }
        }
        // More digital gain alone cannot collect additional photons.
        long limit=Math.min(maximum,base*(1L<<longStops));
        if (limit>base*1.5) steps.add(new Step(limit,iso));
        return steps;
    }
}
