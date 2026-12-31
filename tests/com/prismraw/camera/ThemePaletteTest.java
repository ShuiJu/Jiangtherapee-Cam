package com.prismraw.camera;

public final class ThemePaletteTest {
    private static double channel(int v) {
        double n=(v&255)/255d;
        return n<=.04045 ? n/12.92 : Math.pow((n+.055)/1.055,2.4);
    }
    private static double luminance(int color) {
        return .2126*channel(color>>16)+.7152*channel(color>>8)+.0722*channel(color);
    }
    private static double contrast(int a,int b) {
        double x=luminance(a),y=luminance(b);
        return (Math.max(x,y)+.05)/(Math.min(x,y)+.05);
    }
    private static void check(boolean ok) { if (!ok) throw new AssertionError(); }
    public static void main(String[] args) {
        ThemePalette l=ThemePalette.of(false),d=ThemePalette.of(true);
        check(!l.dark && l.background==0xfff5f3ee && l.card==0xffffffff && l.ink==0xff192125 &&
              l.secondary==0xff69716f && l.divider==0xffdfe1da && l.accent==0xffb52b2b && l.pale==0xfff0e7e3);
        check(d.dark && d.background==0xff171c23 && d.card==0xff1e252e && d.ink==0xfff2f5fa &&
              d.secondary==0xffa6b7cb && d.divider==0xff2a3644 && d.accent==0xffa6ceff);
        for (ThemePalette p:new ThemePalette[]{l,d}) {
            check(contrast(p.card,p.ink)>10 && contrast(p.card,p.secondary)>4.5);
            check(contrast(p.card,p.accent)>4.5 && contrast(p.onAccent,p.accent)>4.5);
            check(contrast(p.pale,p.ink)>7);
        }
        System.out.println("ThemePaletteTest passed");
    }
}
