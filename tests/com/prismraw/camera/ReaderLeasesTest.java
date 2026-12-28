package com.prismraw.camera;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public final class ReaderLeasesTest {
    public static void main(String[] args) throws Exception {
        ReaderLeases pool=new ReaderLeases();
        List<String> events=new ArrayList<>();
        Object old=new String("reader"), next=new String("reader");
        Runnable scan=pool.retain(old), writer=pool.retain(old);
        assert pool.inUse(old) && !pool.inUse(next);
        pool.retire(old,()->events.add("old"));
        pool.retire(next,()->events.add("new"));
        assert events.equals(Arrays.asList("new"));
        try {pool.retain(old);throw new AssertionError();} catch (IllegalStateException expected) {}
        pool.shutdown(()->events.add("shutdown"));
        try {pool.retain(next);throw new AssertionError();} catch (IllegalStateException expected) {}
        Thread worker=new Thread(scan);
        worker.start();
        worker.join();
        scan.run();
        assert pool.inUse(old) && events.size()==1;
        writer.run();
        assert !pool.inUse(old) && !pool.inUse(next);
        assert events.equals(Arrays.asList("new","old","shutdown"));
        System.out.println("ReaderLeasesTest passed");
    }
}
