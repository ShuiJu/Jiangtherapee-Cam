package com.prismraw.camera;

import java.io.File;
import java.nio.file.Files;
import static com.prismraw.camera.CaptureBudget.*;
import static com.prismraw.camera.CaptureUiPolicy.*;

public final class N7IdleTrimTest {
    private static Decision checkBudget(int captured, long memory) {
        Size raw=new Size(4032,3024);
        Geometry geometry=new Geometry(RawLayout.Format.RAW_SENSOR,raw,raw,new Size(1920,1440),8064,2);
        Resources resources=new Resources(memory,8192*MIB,512*MIB,memory,memory,
                ProcessingPolicy.SAVER_RAW_BYTES,false,Backend.WINDOWED_V1);
        return evaluate(new Job(Mode.NANO,captured,20,0,true),geometry,resources);
    }

    public static void main(String[] args) throws Exception {
        // The viewfinder reserves the base 20. The spool checks the actual bracket too.
        long required=1835805568L;
        Decision waiting=checkBudget(20,1734000640L);
        assert waiting.reason==Reason.PEAK_MEMORY && waiting.required==required;
        assert checkBudget(22,required).required==1838377480L;
        File home=Files.createTempDirectory("nano-idle").toFile();
        try {
            File prior=new File(home,"prior"), frame=new File(home,"frame");
            assert prior.mkdir() && frame.mkdir();
            File p=new File(prior,"qnn_binary_prior.bin"), f=new File(frame,"qnn_binary_frame.bin");
            Files.write(p.toPath(),new byte[]{1});
            for (int mode:new int[]{NANO,NANO_HDR}) {
                N7Htp.Usage usage=new N7Htp.Usage();
                assert !usage.requestTrim(mode,waiting.reason); // launch only
                usage.acquire();
                usage.acquire();
                assert !usage.release(true) && !usage.requestTrim(mode,waiting.reason);
                assert usage.release(true);
                for (Reason reason:Reason.values())
                    if (reason!=Reason.PEAK_MEMORY) assert !usage.requestTrim(mode,reason);
                assert !usage.requestTrim(NIGHT,waiting.reason);
                assert usage.requestTrim(mode,waiting.reason) && !usage.requestTrim(mode,waiting.reason);
                // A new job can win the race with the queued teardown.
                Files.write(f.toPath(),new byte[]{2});
                usage.acquire();
                assert !usage.canRestore(prior,frame);
                assert usage.release(true) && usage.requestTrim(mode,waiting.reason);
                assert usage.canRestore(prior,frame) && p.length()==1 && f.length()==1;
                Files.write(f.toPath(),new byte[0]);
                assert !usage.canRestore(prior,frame);
                Files.delete(f.toPath());
                assert !usage.canRestore(prior,frame) && !usage.canRestore(frame,prior);
                usage.acquire();
                assert usage.release(false) && !usage.requestTrim(mode,waiting.reason);
            }
            // No accounting credit for scheduling or completing the close.
            assert !checkBudget(20,required-1).accepted();
            assert checkBudget(20,required).accepted();
        } finally {
            HtpCache.remove(home);
        }
    }
}
