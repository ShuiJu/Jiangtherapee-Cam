package com.prismraw.camera;

public final class PhoneAssistTest {
    public static void main(String[] args) {
        for (PhoneAssist skipped:new PhoneAssist[]{new PhoneAssist(false,false,true,true),
                new PhoneAssist(true,true,true,true),new PhoneAssist(true,false,false,true),
                new PhoneAssist(true,false,true,false)}) {
            assert !skipped.focusing() && skipped.permitsBurst() && !skipped.cancel();
        }
        PhoneAssist shot=new PhoneAssist(true,false,true,true);
        assert shot.focusing() && !shot.offFrame(true,true);
        shot.observe(.3f);
        shot.observe(2f);
        assert shot.finish()==2 && !shot.permitsBurst();
        assert !shot.offFrame(true,true);
        assert !shot.offFrame(true,false);
        assert !shot.offFrame(false,true);
        assert !shot.offFrame(true,true);
        assert shot.offFrame(true,true) && shot.permitsBurst();

        PhoneAssist timeout=new PhoneAssist(true,false,true,true);
        timeout.observe(.4f);
        timeout.observe(Float.NaN);
        assert timeout.finish()==.4f && !timeout.permitsBurst();
        assert timeout.cancel() && !timeout.offFrame(true,true) && !timeout.permitsBurst();
        PhoneAssist pause=new PhoneAssist(true,false,true,true);
        assert pause.cancel() && !pause.cancel() && !pause.focusing();
        assert !pause.offFrame(true,true) && !pause.permitsBurst();
        assert PhoneAssist.clampFocus(3.021148f,2.0f)==2.0f;
        assert PhoneAssist.clampFocus(1.25f,2.0f)==1.25f;
        assert PhoneAssist.clampFocus(-0.5f,2.0f)==0f;
        assert PhoneAssist.clampFocus(Float.NaN,2.0f)==0f;
        assert PhoneAssist.clampFocus(3.5f,0f)==3.5f;
        assert PhoneAssist.holdAfLock(true,false,true,true,3.021148f,2.0f);
        assert PhoneAssist.holdAfLock(true,false,true,true,1.0f,2.0f);
        assert PhoneAssist.holdAfLock(true,false,true,false,3.021148f,2.0f);
        assert !PhoneAssist.holdAfLock(true,false,true,false,1.5f,2.0f);
        assert !PhoneAssist.holdAfLock(true,true,true,true,3.021148f,2.0f);
        assert !PhoneAssist.holdAfLock(false,false,true,true,3.021148f,2.0f);
    }
}
