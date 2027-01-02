package com.prismraw.camera;

import static com.prismraw.camera.CaptureUiPolicy.*;

public final class CaptureUiPolicyTest {
    private static void check(boolean ok) { if (!ok) throw new AssertionError(); }
    public static void main(String[] args) {
        check(nano(10) && nano(12) && !nano(11));
        check(name(10).equals("Nano") && name(12).equals("Nano HDR"));
        check(!autoArm(12,10,true,true,true,true,true,null));
        for (int mode:new int[]{10,11,12}) {
            for (int mask=0;mask<16;mask++) {
                String result=refusal(mode,(mask&1)!=0,(mask&2)!=0,(mask&4)!=0,
                        (mask&8)!=0 ? "不支持" : null);
                check((result==null)==(mask==3));
            }
        }
        check(refusal(0,false,false,true,"error")==null);
        for (int mode:new int[]{10,11,12}) {
            for (int mask=0;mask<128;mask++) {
                boolean ready=autoArm(mode,(mask&1)!=0 ? mode : 21-mode,(mask&2)!=0,(mask&4)!=0,
                        (mask&8)!=0,(mask&16)!=0,(mask&32)!=0,(mask&64)!=0 ? "unsupported" : null);
                check(ready==(mask==63));
            }
            check(!autoArm(mode,0,true,true,true,true,true,null));
        }
        check(!autoArm(0,0,true,true,true,true,true,null));
        for (int mask=0;mask<64;mask++) {
            boolean ready=shutterReady((mask&1)!=0,(mask&2)!=0,(mask&4)!=0,(mask&8)!=0,
                    (mask&16)!=0,(mask&32)!=0);
            check(ready==(mask==12 || mask==14 || mask==15));
            check(shutterColor(ready)==(ready ? 0xffffffff : 0xff4e5056));
        }
        check(!zslAllowed(true,false,true) && !zslAllowed(false,true,false));
        check(zslAllowed(false,true,true) && zslAllowed(false,false,false));
        for (String s:new String[]{null,"","准备就绪","正在处理","正在保存原始 DNG","已保存 · 过曝 0.00%"})
            check(!warning(s));
        for (String s:new String[]{"打开失败","保存失败","相机暂不可用","请稍后再试","不支持此输出","内存不足","相机忙"})
            check(warning(s));
        System.out.println("CaptureUiPolicyTest passed");
    }
}
