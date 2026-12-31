package com.prismraw.camera;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;

/** Geometry only. A stream size by itself says nothing about sensor field of view. */
final class PreviewReadout {
    // The Camera2 mode table starts with row count and stride, then width/height/FPS triples.
    private final int[] modes;
    private final int rawW,rawH;
    final boolean fullPossible,needsConfirmation;

    PreviewReadout(int[] table,int width,int height,boolean advertisedFastRaw) {
        rawW=width;
        rawH=height;
        modes=valid(table) ? table : null;
        boolean full=false,smaller=false;
        if (modes!=null) for (int i=2;i<modes.length;i+=3) {
            if (modes[i+2]!=60) continue;
            if (modes[i]==rawW && modes[i+1]==rawH) full=true;
            else smaller=true;
        }
        fullPossible=full || !smaller && advertisedFastRaw;
        needsConfirmation=full && smaller;
    }

    private static boolean valid(int[] t) {
        if (t==null || t.length<5 || t[1]!=3 || t[0]*3L+2!=t.length) return false;
        for (int i=2;i<t.length;i++) if (t[i]<=0) return false;
        return true;
    }

    static final class Mode {
        final int width,height;
        private final int left,top,binX,binY;
        Mode(ByteBuffer b) {
            left=b.getInt(12); top=b.getInt(16);
            width=b.getInt(20); height=b.getInt(24);
            binX=b.getInt(80); binY=b.getInt(84);
        }

        int equivalent(int base,int fullW,int fullH,int viewW,int viewH) {
            // Require a centered window in the same sensor coordinate system. A binned
            // full-field output or a resized stream must not generate a crop warning.
            if (binX<=0 || binY<=0 || left<0 || top<0 ||
                    (fullW-(long)width)*binX!=2L*left || (fullH-(long)height)*binY!=2L*top)
                return 0;
            return croppedMm(base,fullW,fullH,width,height,viewW,viewH);
        }
    }

    // Read only the fixed prefix of sensor_mode_info. Reject unknown layouts unless
    // mode index, actual extent, inclusive bounds and FPS agree with the static table.
    Mode active(byte[] bytes) {
        if (modes==null || bytes==null || bytes.length<88) return null;
        ByteBuffer b=ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN);
        int index=b.getInt(4);
        if (index<0 || index>=modes[0]) return null;
        int i=2+index*3;
        Mode m=new Mode(b);
        if (m.width!=modes[i] || m.height!=modes[i+1] || modes[i+2]!=60 || b.getInt(56)!=60 ||
                b.getInt(28)!=0 || b.getInt(32)!=0 || b.getInt(36)!=m.width-1 ||
                b.getInt(40)!=m.height-1) return null;
        return m;
    }

    boolean fullRaw(Mode mode) {
        return fullPossible && (mode==null ? !needsConfirmation : mode.width==rawW && mode.height==rawH);
    }

    static int croppedMm(int base,int fullW,int fullH,int w,int h,int viewW,int viewH) {
        if (base<=0 || fullW<w || fullH<h || w<=0 || h<=0 || viewW<=0 || viewH<=0) return 0;
        double aspect=(double)viewW/viewH;
        double factor=Math.min(fullW,fullH*aspect)/Math.min(w,h*aspect);
        return factor>=1.05 && base*factor<=Integer.MAX_VALUE ? (int)Math.round(base*factor) : 0;
    }
}
