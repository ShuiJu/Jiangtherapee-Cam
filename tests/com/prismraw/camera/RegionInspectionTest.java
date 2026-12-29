package com.prismraw.camera;

import java.io.*;
import java.nio.*;
import java.nio.channels.FileChannel;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import static com.prismraw.camera.RegionModel.*;

public final class RegionInspectionTest {
    private static final Cancel LIVE=()->false;
    interface Operation {void run() throws Exception;}
    private static void reject(Operation op) throws Exception {
        try {op.run();throw new AssertionError("accepted unsupported layout");}
        catch (IOException expected) {}
    }

    private static void orientation() throws Exception {
        // Stored crop ABC / DEF, starting on an odd column and an odd row.
        String[] upright={"ABCDEF","CBAFED","FEDCBA","DEFABC","ADBECF","DAEBFC","FCEBDA","CFBEAD"};
        for (int o=1;o<=8;o++) {
            Geometry g=new Geometry(15,11,new Box(5,3,8,5),o,16,Domain.CAMERA,64);
            float[] m=g.matrix();
            assert g.width==(o>=5?2:3) && g.height==(o>=5?3:2);
            for (int v=0;v<g.height;v++) for (int u=0;u<g.width;u++) {
                int x=g.x(u,v),y=g.y(u,v);
                assert upright[o-1].charAt(v*g.width+u)=='A'+(y-3)*3+x-5;
                assert g.u(x,y)==u && g.v(x,y)==v;
                assert m[0]*(x+.5)+m[1]*(y+.5)+m[2]==u+.5;
                assert m[3]*(x+.5)+m[4]*(y+.5)+m[5]==v+.5;
                assert g.tile(x,y).equals(g.crop);
            }
        }
        reject(()->new Geometry(30,40,new Box(0,0,30,40),9,16,Domain.CAMERA,TILE));
        assert Domain.CAMERA.label(16).contains("相机线性");
        assert Domain.LINEAR.label(10).contains("10 位");
        assert Domain.FILE.notice.contains("未应用") && Domain.DISPLAY.label(8).contains("显示 sRGB");
    }

    private static int windows() throws Exception {
        int peak=0;
        for (int band:new int[]{64,TILE}) for (int o=1;o<=8;o++) {
            Geometry g=new Geometry(18496,13888,new Box(3,5,18493,13879),o,16,Domain.CAMERA,band);
            for (int i=0;i<256;i++) {
                int w=(i&1)==1?SHORT:LONG,h=(i&1)==1?LONG:SHORT;
                Viewport a=new Viewport(g,w,h,9216+i,6144+i,1);
                Viewport zoom=a.move(0,0,223,420,4);
                assert a.u(223)==zoom.u(223) && a.v(420)==zoom.v(420);
                Viewport pan=zoom.move(-12,40,0,0,4);
                assert pan.u(0)==zoom.u(0)+3 && pan.v(0)==zoom.v(0)-10;
                List<Box> boxes=g.tiles(a.visible());
                int bytes=0;
                for (Box b:boxes) {
                    assert b.width()<=TILE && b.height()<=band;
                    assert b.l%TILE==0 && b.t%band==0;
                    bytes+=10*b.width()*b.height();
                }
                peak=Math.max(bytes,peak);
                assert bytes<=CACHE;
                for (int u:new int[]{a.visible().l,a.visible().r-1})
                    for (int v:new int[]{a.visible().t,a.visible().b-1})
                        assert boxes.contains(g.tile(g.x(u,v),g.y(u,v)));
            }
            for (double c:new double[]{-1,1e6}) {
                Viewport vp=new Viewport(g,605,1011,c,c,1);
                int u=(int)vp.u(302.5),v=(int)vp.v(505.5);
                assert u==(c<0?0:g.width-1) && v==(c<0?0:g.height-1);
                for (Box b:g.tiles(vp.visible())) assert g.crop.contains(b.l,b.t) && g.crop.contains(b.r-1,b.b-1);
            }
            for (int w:new int[]{600,601}) for (double scale:new double[]{1,1.02,4,16}) {
                Viewport vp=Viewport.at(g,w,801,234.99,569.01,scale);
                int u=(int)vp.u(w*.5),v=(int)vp.v(400.5);
                assert u==234 && v==569;
                assert g.tiles(vp.visible()).contains(g.tile(g.x(u,v),g.y(u,v)));
            }
        }
        return peak;
    }

    private static void cache() throws Exception {
        Box a=new Box(0,0,256,64),b=new Box(256,0,512,64),c=new Box(0,64,256,128);
        Tile small=()->10;
        Session<Tile> s=new Session<>(20);
        s.request(Arrays.asList(a,b),1);
        Request pair=s.next();
        assert pair.bounds.equals(new Box(0,0,512,64));
        assert s.finish(pair,Arrays.asList(small,small)) && s.bytes()==20;
        assert s.get(a)==small;
        s.request(Collections.singletonList(c),90);
        assert s.finish(s.next(),Collections.singletonList(small));
        assert s.get(b)==null && s.get(a)!=null && s.get(c)!=null && s.bytes()==20;
        s.request(Collections.singletonList(b),12);
        Request old=s.next();
        ExecutorService worker=Executors.newSingleThreadExecutor();
        try {
            CountDownLatch started=new CountDownLatch(1);
            Future<Request> next=worker.submit(()->{started.countDown();return s.next();});
            started.await();
            s.request(Arrays.asList(a,b,c),12);
            assert old.cancelled() && !next.isDone();
            assert !s.finish(old,Collections.singletonList(small)) && s.get(b)==null;
            Request fresh=next.get(2,TimeUnit.SECONDS);
            assert !fresh.cancelled() && fresh.missing.equals(Collections.singletonList(b));
            reject(()->s.finish(fresh,Collections.singletonList(small))); // All other tiles pinned.
            assert s.bytes()<=20;
            s.request(Collections.singletonList(b),12);
            Request obsolete=s.next();
            s.request(Collections.singletonList(b),13);
            assert !s.failed(obsolete);
            Request failed=s.next();
            assert s.failed(failed) && !failed.cancelled();
            s.request(Collections.singletonList(b),14);
            assert failed.cancelled(); // A queued error cannot dismiss a later generation.
            Request last=s.next();
            Future<Request> blocked=worker.submit(s::next);
            s.close();
            assert blocked.get(2,TimeUnit.SECONDS)==null && last.cancelled();
            assert !s.finish(last,Collections.singletonList(small)) && s.bytes()==0;
        } finally {s.close();worker.shutdownNow();}
    }

    private static void packed() {
        for (int bits:new int[]{8,10,12,14,16}) for (int start=0;start<8;start++) {
            byte[] row=new byte[(17*3*bits+7)/8];
            int mask=(1<<bits)-1;
            for (int j=0;j<51;j++) {
                int n=(j*1103+721)&mask;
                for (int k=0;k<bits;k++) {
                    int bit=j*bits+k;
                    row[bit/8]|=((n>>>(bits-1-k))&1)<<(7-(bit%8));
                }
            }
            int first=start*3*bits;
            short[] decoded=new short[3*(17-start)];
            RegionTiff.unpack(ByteBuffer.wrap(row,first/8,row.length-first/8),first%8,bits,decoded,0,decoded.length);
            for (int j=0;j<decoded.length;j++) assert (decoded[j]&65535)==(((j+start*3)*1103+721)&mask);
        }
    }

    private static void lossless() throws Exception {
        // imagecodecs RGB16 fixture. Includes category 16 and stuffed FF bytes.
        byte[] jpeg=Base64.getDecoder().decode("/9j/7gAOQWRvYmUAZAAAAAAA/8MAERAAAgADA1IRAEcRAEIRAP/EABoAAAIDAQEAAAAAAAAAAAAAAAIQAAEPCg7/2gAMA1IARwBCAAEAAGb/AP6lv/8A+gAO+e0qoSj/AP/Z");
        Box target=new Box(10,12,13,14);
        short[] decoded=new short[18];
        new RegionJpeg(jpeg).decode(10,12,3,2,target,decoded,LIVE);
        int[] expected={0,32768,65535,32768,0,1,65535,8192,1000,1,0,1,0,65535,65535,2,65535,32767};
        for (int i=0;i<18;i++) assert (decoded[i]&65535)==expected[i];
        Arrays.fill(decoded,(short)0);
        new RegionJpeg(jpeg).decode(10,12,3,2,target,decoded,()->true);
        assert Arrays.equals(decoded,new short[18]);
        reject(()->new RegionJpeg(jpeg).decode(10,12,4,2,target,decoded,LIVE));
        reject(()->new RegionJpeg(Arrays.copyOf(jpeg,jpeg.length-3)).decode(10,12,3,2,target,decoded,LIVE));
    }

    // Host oracle mode. The Python suite supplies real file layouts and independent sample bytes.
    private static void fixture(String[] args) throws Exception {
        try (FileChannel channel=FileChannel.open(Paths.get(args[0]))) {
            if (args.length>=2 && args[1].equals("display")) {
                if (args.length==2) {reject(()->new RegionRaster(channel).probe());return;}
                Geometry g=new RegionRaster(channel).probe();
                assert g.w==301 && g.h==97 && g.orientation==Integer.parseInt(args[2]);
                assert g.domain==Domain.DISPLAY && g.bits==8 && channel.position()==0;
                return;
            }
            if (args.length==1) {reject(()->new RegionTiff(channel));return;}
            RegionTiff source=new RegionTiff(channel);
            Geometry g=source.geometry;
            assert g.orientation==Integer.parseInt(args[2]) && g.domain.name().equals(args[3]);
            Box box=new Box(Integer.parseInt(args[4]),Integer.parseInt(args[5]),Integer.parseInt(args[6]),Integer.parseInt(args[7]));
            assert source.region(box,()->true)==null;
            short[] rgb=source.region(box,LIVE);
            ByteBuffer ref=ByteBuffer.wrap(Files.readAllBytes(Paths.get(args[1]))).order(ByteOrder.LITTLE_ENDIAN);
            for (int i=0;i<rgb.length;i++) assert rgb[i]==ref.getShort():"Mismatch at channel "+i;
            assert !ref.hasRemaining() && (source.display(rgb,0,box.l,box.t)>>>24)==255;
            assert channel.position()==0;
            if (args.length>8) assert g.crop.equals(new Box(5,3,260,85));
        }
    }
    public static void main(String[] args) throws Exception {
        if (args.length!=0) {fixture(args);return;}
        orientation();packed();lossless();cache();
        System.out.println("RegionInspectionTest OK: 8 orientations, SOF3, packed rows, LRU/cancellation, peak visible tile bytes="+windows());
    }
}
