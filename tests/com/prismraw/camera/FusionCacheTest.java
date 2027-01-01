package com.prismraw.camera;

import java.io.*;
import java.nio.ByteBuffer;
import java.nio.file.Files;
import java.util.Arrays;
import static com.prismraw.camera.ProcessingModel.*;

public final class FusionCacheTest {
    public static void main(String[] args) throws Exception {
        File home=Files.createTempDirectory("fusion-cache").toFile();
        try {
            HtpCache cache=new HtpCache(home,"soc1","vendor","board");
            HtpCache updated=new HtpCache(home,"SOC1","vendor","board");
            HtpCache other=new HtpCache(home,"soc2","vendor","board");
            String token=HtpCache.token("n7-prior-",ByteBuffer.wrap(new byte[]{42}));
            assert !token.equals(HtpCache.token("n7-prior-",ByteBuffer.wrap(new byte[]{43})));
            File local=cache.model(token),foreign=other.model(token);
            assert local.equals(updated.model(token)) && !local.equals(foreign);
            assert local.mkdirs() && foreign.mkdirs();
            File binary=new File(local,"qnn_binary_1.bin");
            Files.write(binary.toPath(),new byte[]{42});
            assert !cache.foreign(false);
            Files.write(new File(foreign,"qnn_binary_2.bin").toPath(),new byte[]{1});
            assert cache.foreign(false);
            cache.foreign(true);
            assert !cache.foreign(false) && binary.isFile() && !foreign.exists();
            File legacy=new File(home,"nezha112-prior");
            assert legacy.mkdir();
            Files.write(new File(legacy,"qnn_binary_1.bin").toPath(),new byte[]{1});
            assert cache.legacySeeds(home,false);
            assert !new HtpCache(home,"SM8850","vendor","board").legacySeeds(home,true) && legacy.exists();
            cache.legacySeeds(home,true);
            assert !legacy.exists() && binary.exists();
            int[] calls={0};
            byte[] captured={4,5,6};
            byte[] result=HtpCache.recover(local,()->{
                if(++calls[0]==1) throw new IOException("rejected");
                assert !binary.exists();
                return captured;
            });
            assert result==captured && calls[0]==2;
            File spool=new File(home,"n7-capture-test");
            assert spool.mkdir();
            File raw=new File(spool,"0.raw");
            Files.write(raw.toPath(),captured);
            Job job=new Job("123456789abc",Kind.NIGHT,System::nanoTime,row->{});
            job.spool(spool);
            job.protectRaw();
            assert Job.retained(spool);
            job.finish(State.FAILED,"加速不可用");
            assert Job.retained(spool) && Arrays.equals(captured,Files.readAllBytes(raw.toPath()));
            assert job.snapshot().location.equals(spool.getName());
            assert FramingLook.fusionLut(0,0,true,null)==null;
            assert FramingLook.fusionLut(1,0,false,null)==null;
            int[] first=FramingLook.fusionLut(1,0,true,null);
            assert !Arrays.equals(first,FramingLook.fusionLut(1,1,true,null));
            for(int style:new int[]{1,2,9}) for(int stock=0;stock<4;stock++) {
                int[] lut=FramingLook.fusionLut(style,stock,true,null);
                for(int k=1;k<=32;k++) for(int c=0;c<3;c++) {
                    int stride=3*(33*33+33+1);
                    assert lut[k*stride+c]>lut[(k-1)*stride+c];
                }
            }
        } finally {HtpCache.remove(home);}
    }
}
