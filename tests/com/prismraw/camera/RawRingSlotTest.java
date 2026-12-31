package com.prismraw.camera;

/** JVM-only ownership and eligibility tests. Run with -ea. */
public final class RawRingSlotTest {
    private static final long T=2_000_000_000L;
    private static final class Raw implements AutoCloseable {
        int closes;
        @Override public void close() {
            if (++closes>1) throw new AssertionError("Double close");
        }
    }

    private static void limits() {
        assert RawRingSlot.fits(4096,4096,3,512L<<20);
        assert !RawRingSlot.fits(4096,4097,3,512L<<20);
        assert !RawRingSlot.fits(4000,3000,1,512L<<20);
        assert !RawRingSlot.fits(4000,3000,3,128L<<20);
        assert !RawRingSlot.fits(0,1,3,Long.MAX_VALUE);
        assert !RawRingSlot.fits(Integer.MAX_VALUE,Integer.MAX_VALUE,3,Long.MAX_VALUE);
        assert RawRingSlot.fits(4096,3072,3,512L<<20);
        assert RawRingSlot.fits(4032,3024,3,768L<<20);
        assert !RawRingSlot.fits(4096,3072,2,512L<<20);
        assert !RawRingSlot.fits(4032,3024,3,256L<<20);
        assert RawRingSlot.MAX_AGE_NS==250_000_000L;
        assert RawRingSlot.INTERVAL_NS==100_000_000L && RawRingSlot.ARMED_INTERVAL_NS==33_000_000L;
        assert RawRingSlot.fresh(T,T+100,T+RawRingSlot.MAX_AGE_NS);
        assert !RawRingSlot.fresh(T,T+100,T+RawRingSlot.MAX_AGE_NS+1);
        assert !RawRingSlot.fresh(0,0,0);
        assert !RawRingSlot.fresh(T,T-1,T+1);
        assert !RawRingSlot.fresh(T,T+1,T);
        assert RawRingSlot.exposure(100,10_000_000,100,10_050_000);
        assert RawRingSlot.exposure(100,1_000_000,100,990_000);
        assert !RawRingSlot.exposure(100,1_000_000,100,989_999);
        assert !RawRingSlot.exposure(100,10_000_000,100,10_050_001);
        assert !RawRingSlot.exposure(100,10_000_000,200,5_000_000);
        assert RawRingSlot.exposure(100,33_333_333,100,33_333_333);
        assert !RawRingSlot.exposure(100,33_333_334,100,33_333_333);
        assert !RawRingSlot.exposure(100,33_333_333,100,33_333_334);
        assert !RawRingSlot.exposure(0,1000,0,1000);
        assert !RawRingSlot.exposure(100,1,100,0);
        assert RawRingSlot.manual(3200,28_840_315,3193,28_811_000);
        assert !RawRingSlot.manual(3200,28_840_315,3160,28_811_000);
        assert !RawRingSlot.manual(3200,28_840_315,3193,28_440_000);
        assert !RawRingSlot.manual(3200,33_333_334,3193,33_333_334);
        assert !RawRingSlot.manual(3200,33_333_333,3193,33_333_334);
    }

    private static void ordering() {
        RawRingSlot<Raw,String> slot=new RawRingSlot<>();
        Object first=new String("same"),other=new String("same");
        Raw a=new Raw(),b=new Raw(),duplicate=new Raw(),late=new Raw();
        assert slot.offer(first,T,a,null);
        assert !slot.complete(other,T,"wrong request");
        assert !slot.complete(first,T+1,"wrong timestamp");
        assert !slot.offer(other,T,duplicate,"duplicate");
        assert duplicate.closes==1 && a.closes==0;
        assert slot.complete(first,T,"paired");
        assert !slot.complete(first,T,"duplicate");
        assert !slot.offer(other,T-1,late,"late");
        assert late.closes==1 && a.closes==0;
        assert slot.offer(other,T+1,b,"result first");
        assert a.closes==0 && b.closes==0;
        RawRingSlot.Pair<Raw,String> chosen=slot.take(T+2,T+3);
        assert a.closes==1 && chosen.owner==other && chosen.image==b && chosen.timestamp==T+1;
        assert "result first".equals(chosen.result);
        assert slot.take(T+2,T+3)==null && b.closes==0;
        slot.clear();
        assert b.closes==0;
        chosen.image.close();
        Raw obsolete=new Raw();
        assert !slot.offer(first,T+1,obsolete,"replayed");
        assert obsolete.closes==1;
    }

    private static void invalidation() {
        RawRingSlot<Raw,String> slot=new RawRingSlot<>();
        Object flight=new Object();
        Raw first=new Raw(),second=new Raw(),third=new Raw(),fourth=new Raw();
        assert slot.offer(flight,T,first,null);
        assert slot.take(T,T)==null && first.closes==1;
        assert !slot.complete(flight,T,"late");
        assert slot.offer(new Object(),T+1,second,"late worker");
        assert slot.take(T+1,T+2+RawRingSlot.MAX_AGE_NS)==null && second.closes==1;
        assert slot.offer(new Object(),T+2,third,"after press");
        assert slot.take(T+1,T+3)==null && third.closes==1;
        assert slot.offer(flight,T+3,fourth,null);
        slot.clear();
        slot.clear();
        assert fourth.closes==1 && !slot.complete(flight,T+3,"retired");
        Raw held=new Raw();
        assert slot.offer(flight,T+4,held,"idle");
        slot.expire(T+4+RawRingSlot.MAX_AGE_NS);
        assert held.closes==0;
        slot.expire(T+5+RawRingSlot.MAX_AGE_NS);
        assert held.closes==1;
        // Thousands of samples still leave at most two acquired reader images.
        Raw previous=null,older=null;
        for (int i=0;i<10000;i++) {
            Raw current=new Raw();
            assert slot.offer(new Object(),T+5+i,current,"frame");
            assert older==null || older.closes==1;
            assert previous==null || previous.closes==0;
            assert current.closes==0;
            older=previous;
            previous=current;
        }
        slot.clear();
        assert previous.closes==1 && older.closes==1;
    }

    private static void replacement() {
        RawRingSlot<Raw,String> slot=new RawRingSlot<>();
        for (int i=0;i<5;i++) {
            long ns=T+i*1000;
            Object owner=new Object();
            Raw first=new Raw(),pending=new Raw(),last=new Raw();
            assert slot.offer(new Object(),ns,first,"ok");
            assert slot.offer(owner,ns+1,pending,null);
            assert first.closes==0 && pending.closes==0;
            if (i==1) assert slot.complete(owner,ns+1,"ok");
            if (i==2) assert slot.complete(owner,ns+1,"wrong exposure");
            if (i==3) assert slot.offer(new Object(),ns+2,last,null) && pending.closes==1;
            if (i==4) assert slot.complete(owner,ns+1,"ok");
            RawRingSlot.Pair<Raw,String> pair=slot.take(i==4 ? ns : ns+2,ns+3,c->"ok".equals(c.result));
            assert pair!=null && pair.image==(i==1 ? pending : first);
            assert pair.image.closes==0 && slot.take(ns+2,ns+3)==null;
            pair.image.close();
            assert first.closes==1 && pending.closes==1 && last.closes==(i==3 ? 1 : 0);
        }
        Raw a=new Raw(),b=new Raw();
        assert slot.offer(new Object(),T+6000,a,"a") && slot.offer(new Object(),T+6020,b,"b");
        slot.expire(T+6010+RawRingSlot.MAX_AGE_NS);
        assert a.closes==1 && b.closes==0;
        slot.clear();
        assert b.closes==1;
    }

    public static void main(String[] args) {
        if (!RawRingSlotTest.class.desiredAssertionStatus()) throw new AssertionError("Require -ea");
        limits();
        ordering();
        replacement();
        invalidation();
        System.out.println("RawRingSlotTest passed");
    }
}
