package com.prismraw.camera;

/** AF-C area preference, independent of Android and lens metadata. */
enum AfAreaMode {
    WIDE_AUTO("广域自动", .30f), CENTER_30("中心 30% 区域", .30f), CENTER_SPOT("中心点", .12f);

    static final String PREF="focus.area";
    final String label;
    final float fraction;

    AfAreaMode(String label,float fraction) {
        this.label=label;
        this.fraction=fraction;
    }

    static AfAreaMode load(Object value) {
        for (AfAreaMode area:values()) if (area.name().equals(value)) return area;
        return WIDE_AUTO;
    }

    static PointAfController.Mode continuous(boolean picture,boolean video) {
        return picture ? PointAfController.Mode.CONTINUOUS_PICTURE :
                video ? PointAfController.Mode.CONTINUOUS_VIDEO : PointAfController.Mode.OFF;
    }

    PointAfController.Region initial(int left,int top,int right,int bottom,float aspect) {
        return this==WIDE_AUTO ? null : PointAfController.Region.centered(left,top,right,bottom,aspect,fraction);
    }
}
