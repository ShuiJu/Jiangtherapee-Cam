package com.prismraw.camera;

import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;
import static com.prismraw.camera.JtlColor.*;

/** Recognize bounded RGB matrix/shaper profiles. Never copy an input profile into output. */
final class JtlIcc {
    static final int MAX=512*1024;
    // Bradford-adapted sRGB colorants (PCS D50), row-major.
    private static final double[] D50={.436075,.385065,.143080, .222505,.716879,.060617, .013932,.097105,.714173};

    private static void check(boolean ok) {
        if (!ok) throw new IllegalArgumentException("ICC");
    }

    private static String tag(ByteBuffer b,int pos) {
        return new String(b.array(),b.arrayOffset()+pos,4,StandardCharsets.US_ASCII);
    }

    static JtlColor read(byte[] bytes,int bits) {
        check(bytes.length>=132 && bytes.length<=MAX);
        ByteBuffer b=ByteBuffer.wrap(bytes);
        int size=b.getInt(0), count=b.getInt(128);
        check(size==bytes.length && tag(b,36).equals("acsp") && tag(b,16).equals("RGB ")
                && tag(b,20).equals("XYZ ") && count>0 && count<=128 && 132+count*12<=size);
        String kind=tag(b,12);
        check(kind.equals("mntr") || kind.equals("scnr") || kind.equals("spac"));
        Map<String,ByteBuffer> tags=new HashMap<>();
        for (int i=0;i<count;i++) {
            int at=132+12*i, pos=b.getInt(at+4), n=b.getInt(at+8);
            String name=tag(b,at);
            check(pos>=132+12*count && (pos&3)==0 && n>=8 && pos<=size-n);
            check(!name.startsWith("A2B") && !name.startsWith("D2B"));
            check(tags.put(name,ByteBuffer.wrap(bytes,pos,n).slice())==null);
        }
        double[] matrix=new double[9];
        Transfer trc=null;
        ByteBuffer c=tags.get("cicp");
        JtlColor coded=null;
        if (c!=null) {
            check(tag(c,0).equals("cicp") && c.limit()>=12 && c.get(10)==0 && c.get(11)==1);
            coded=JtlMetadata.cicp(c.get(8)&255,c.get(9)&255,bits);
        }
        for (int col=0;col<3;col++) {
            String channel="rgb".substring(col,col+1);
            ByteBuffer xyz=tags.get(channel+"XYZ");
            check(xyz!=null && xyz.limit()>=20 && tag(xyz,0).equals("XYZ "));
            for (int row=0;row<3;row++) matrix[3*row+col]=xyz.getInt(8+row*4)/65536.;
            ByteBuffer curve=tags.get(channel+"TRC");
            check(curve!=null);
            Transfer t=classify(curve,coded!=null && coded.hdr());
            check(col==0 || trc==t);
            trc=t;
        }
        for (Space s : Space.values()) {
            boolean same=true;
            for (int i=0;i<9;i++) {
                int r=i/3*3,k=i%3;
                double value=D50[r]*s.toSrgb[k]+D50[r+1]*s.toSrgb[k+3]+D50[r+2]*s.toSrgb[k+6];
                if (Math.abs(value-matrix[i])>.003) same=false;
            }
            if (same) {
                if (coded!=null) {
                    check(coded.space==s && (coded.hdr() || coded.transfer==trc ||
                            ((coded.transfer==Transfer.BT2020 || coded.transfer==Transfer.BT709)
                                    && (trc==Transfer.BT2020 || trc==Transfer.BT709))));
                    return coded;
                }
                return new JtlColor(s,trc,bits,"");
            }
        }
        throw new IllegalArgumentException("colorants");
    }

    private static Transfer classify(ByteBuffer b,boolean hdr) {
        check(b.limit()>=12);
        int count=-1, fn=-1;
        double[] p={1,1,0,0,0,0,0};
        if (tag(b,0).equals("curv")) {
            count=b.getInt(8);
            check(count>=0 && count<=65536 && count<=(b.limit()-12)/2);
            if (count==1) p[0]=(b.getShort(12)&65535)/256.;
            for (int i=1;i<count;i++) check((b.getShort(12+i*2)&65535)>=(b.getShort(10+i*2)&65535));
        } else {
            check(tag(b,0).equals("para"));
            fn=b.getShort(8);
            check(fn>=0 && fn<=4);
            int n=new int[]{1,3,4,5,7}[fn];
            check(b.limit()>=12+4*n);
            for (int i=0;i<n;i++) p[i]=b.getInt(12+4*i)/65536.;
        }
        check(p[0]>0 && p[1]>0);
        if (hdr) return Transfer.LINEAR; // HDR uses the explicit cicp tag.
        double best=.0016;
        Transfer result=null;
        for (Transfer t : new Transfer[]{Transfer.SRGB,Transfer.LINEAR,Transfer.GAMMA22,Transfer.BT709,Transfer.BT2020}) {
            double err=0;
            for (int j=0;j<=64;j++) {
                double x=j/64., y;
                if (count>1) {
                    double a=x*(count-1);
                    int i=Math.min(count-2,(int)a);
                    y=((1-(a-i))*(b.getShort(12+i*2)&65535)+(a-i)*(b.getShort(14+i*2)&65535))/65535.;
                } else if (fn>=3) {
                    y=x<p[4]?p[3]*x+p[6]:Math.pow(p[1]*x+p[2],p[0])+p[5];
                } else {
                    y=Math.pow(Math.max(0,p[1]*x+p[2]),p[0])+p[3];
                }
                err=Math.max(err,Math.abs(y-t.linear(x)));
            }
            if (err<best) { best=err; result=t; }
        }
        check(result!=null);
        return result;
    }
}
