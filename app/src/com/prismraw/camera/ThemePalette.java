package com.prismraw.camera;

/** Shared sRGB tokens. Kept free of Android types for contrast tests. */
final class ThemePalette {
    static final ThemePalette LIGHT=new ThemePalette(false,0xfff5f3ee,0xffffffff,0xff192125,
            0xff69716f,0xffdfe1da,0xffb52b2b,0xfff0e7e3);
    static final ThemePalette DARK=new ThemePalette(true,0xff171c23,0xff1e252e,0xfff2f5fa,
            0xffa6b7cb,0xff2a3644,0xffa6ceff,0xff293747);
    final boolean dark;
    final int background,card,ink,secondary,divider,accent,pale,onAccent;

    private ThemePalette(boolean dark,int background,int card,int ink,int secondary,
                         int divider,int accent,int pale) {
        this.dark=dark;
        this.background=background;
        this.card=card;
        this.ink=ink;
        this.secondary=secondary;
        this.divider=divider;
        this.accent=accent;
        this.pale=pale;
        onAccent=dark ? background : card;
    }

    static ThemePalette of(boolean night) { return night ? DARK : LIGHT; }
}
