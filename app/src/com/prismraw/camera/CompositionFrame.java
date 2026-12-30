package com.prismraw.camera;

/** Pure framing math and mode state for preview-only composition grids. Never alters RAW output. */
final class CompositionFrame {
    static final int OFF=0, NATIVE=1, RATIO_3_2=2, RATIO_21_9=3;

    static int next(int mode) {
        return mode>=OFF && mode<RATIO_21_9 ? mode+1 : OFF;
    }

    static String key(int mode) {
        if (mode==NATIVE) return "native";
        if (mode==RATIO_3_2) return "3:2";
        if (mode==RATIO_21_9) return "21:9";
        return "off";
    }

    static int parse(String saved,boolean legacyGrid) {
        if ("off".equals(saved)) return OFF;
        if ("native".equals(saved)) return NATIVE;
        if ("3:2".equals(saved)) return RATIO_3_2;
        if ("21:9".equals(saved)) return RATIO_21_9;
        return legacyGrid ? NATIVE : OFF;
    }

    static String badge(int mode) {
        if (mode==RATIO_3_2) return "3:2";
        if (mode==RATIO_21_9) return "21:9";
        return "";
    }

    static String contentDescription(int mode) {
        if (mode==NATIVE) return "构图线：原生九宫格";
        if (mode==RATIO_3_2) return "构图线：3:2 九宫格";
        if (mode==RATIO_21_9) return "构图线：21:9 九宫格";
        return "构图线：关闭";
    }

    static float aspectRatio(int mode) {
        if (mode==RATIO_3_2) return 3f/2f;
        if (mode==RATIO_21_9) return 21f/9f;
        return 0f;
    }

    /**
     * Computes the centered crop rectangle [left, top, right, bottom] inside the displayed
     * preview bounds. The crop's long axis follows the preview's long axis so a portrait-locked
     * camera UI frames 3:2 / 21:9 along the sensor's full long edge in both portrait and landscape grip.
     */
    static float[] cropBounds(float left,float top,float right,float bottom,int mode) {
        float w=right-left, h=bottom-top;
        float ratio=aspectRatio(mode);
        if (w<=0f || h<=0f || ratio<=0f) return new float[]{left,top,right,bottom};
        float cw, ch;
        if (h>=w) {
            ch=h;
            cw=h/ratio;
            if (cw>w) {
                cw=w;
                ch=w*ratio;
            }
        } else {
            cw=w;
            ch=w/ratio;
            if (ch>h) {
                ch=h;
                cw=h*ratio;
            }
        }
        float cx=(left+right)*0.5f, cy=(top+bottom)*0.5f;
        return new float[]{cx-cw*0.5f,cy-ch*0.5f,cx+cw*0.5f,cy+ch*0.5f};
    }
}
