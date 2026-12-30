package com.prismraw.camera;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;
import static com.prismraw.camera.RawHighlightMeter.*;
import static com.prismraw.camera.ExposureMetering.*;
import static com.prismraw.camera.RawLayout.*;

public final class RawClippingTest {
    // Physical tile order independently specified for RGGB, GRBG, GBRG and BGGR.
    private static final int[][] TILES={{0,1,2,3},{1,0,3,2},{2,3,0,1},{3,2,1,0}};

    private static void phases() throws Exception {
        int w=131,h=99,stride=2*w+8;
        ByteBuffer raw=ByteBuffer.allocate(h*stride).order(ByteOrder.LITTLE_ENDIAN);
        for (Cfa cfa:Cfa.values()) {
            int[] tile=TILES[cfa.ordinal()];
            float[] black={60.25f,62,63,65};
            RawClipping.Black levels=RawClipping.Black.from(cfa,1024,black,true);
            for (int i=0;i<4;i++) assert levels.levels[tile[i]]==black[i];
            for (int crop=0;crop<4;crop++) {
                int left=crop&1,top=crop>>1,aw=129,ah=97;
                int[][] expected=new int[64*48][4];
                long[] sites=new long[4],clips=new long[4];
                ByteBuffer packed=ByteBuffer.allocate(2*aw*ah).order(ByteOrder.LITTLE_ENDIAN);
                for (int y=0;y<h;y++) for (int x=0;x<w;x++) {
                    boolean active=x>=left && y>=top && x<left+aw && y<top+ah;
                    boolean clip=!active || (x*17+y*19)%13==0;
                    short value=(short)(clip ? 1024 : 1023);
                    raw.putShort(y*stride+2*x,value);
                    if (!active) continue;
                    packed.putShort(value);
                    int channel=tile[2*(y%2)+x%2];
                    sites[channel]++;
                    if (clip) {
                        clips[channel]++;
                        expected[((y-top)*48/ah)*64+(x-left)*64/aw][channel]++;
                    }
                }
                packed.rewind();
                RawLayout full=sensorPlane(Format.RAW_SENSOR,cfa,w,h,stride,2,w,h,
                        left,top,left+aw,top+ah,1024,4095);
                RawLayout active=sensorPlane(Format.RAW_SENSOR,cfa,aw,ah,aw*2,2,w,h,
                        left,top,left+aw,top+ah,1024,4095);
                Stats s=scan(raw,full,STRICT,()->false,true);
                Stats cropped=scan(packed,active,STRICT,()->false,true);
                assert s.grid.cols==64 && s.grid.rows==48 && s.samples==aw*ah;
                assert s.cfa==cropped.cfa && s.cfa.redPhase==tile[crop];
                assert s.grid.encode().equals(cropped.grid.encode());
                RawClipping.Grid decoded=new RawClipping.Grid(aw,ah);
                decoded.decode(s.grid.encode(),s.cfa,sites,clips);
                long sum=0;
                for (int i=0;i<expected.length;i++) {
                    for (int c=0;c<4;c++) assert decoded.count(i,c)==expected[i][c];
                    sum+=decoded.count(i,-1);
                }
                assert sum==s.clipped;
                for (Channel c:Channel.values()) {
                    assert s.samples(c)==sites[c.ordinal()] && s.clipped(c)==clips[c.ordinal()];
                }
            }
        }
        assert RawClipping.Black.from(Cfa.RGGB,1024,new float[]{0,1,Float.NaN,2},true)==null;
        assert RawClipping.Black.from(Cfa.RGGB,1024,new float[]{0,1,1024,2},false)==null;
    }

    private static String probe(Stats s) {
        StringJoiner entries=new StringJoiner(",");
        for (Channel c:Channel.values()) entries.add("{\"channel\":\""+c+"\",\"samples\":"+s.samples(c)+
                ",\"clipped\":"+s.clipped(c)+"}");
        return "{\"actualNs\":10000000,\"actualIso\":64,\"white\":"+s.white+",\"rank\":"+s.rank+
                ",\"accepted\":"+s.policy.accepts(s)+",\"channels\":["+entries+"]}";
    }

    private static ClippingDiagnostics read(Path dir,String json) throws Exception {
        Files.write(dir.resolve("last-raw-metering.json"),json.getBytes(StandardCharsets.UTF_8));
        return ClippingDiagnostics.read(dir.toFile());
    }

    private static void audit(Path dir) throws Exception {
        assert ClippingDiagnostics.read(dir.toFile()).unavailable.contains("尚无");
        RawLayout l=new RawLayout(Format.RAW_SENSOR,Cfa.RGGB,100,100,200,2,0,0,100,100,1024,4095);
        ByteBuffer raw=ByteBuffer.allocate(20000).order(ByteOrder.LITTLE_ENDIAN);
        raw.putShort(0,(short)1024).putShort(2,(short)512);
        Stats s=scan(raw,l,HIGHLIGHT,()->false,true);
        assert scan(raw,l,HIGHLIGHT).grid==null && scan(raw,l,STANDARD,()->false,true).grid==null;
        RawClipping.Black black=RawClipping.Black.from(Cfa.RGGB,1024,new float[]{64,65,66,67},false);
        String ext=RawClipping.extension(1,s,black);
        raw.putShort(2,(short)1030);
        Stats rejected=scan(raw,l,HIGHLIGHT);
        String base="{\"mode\":\"HIGHLIGHT\",\"count\":2,\"best\":1,\"recordedMs\":1700000000001,"+
                "\"unknown\":{\"x\":[true,false,null,\"\\u6d4b\\n\",-1.24e+1]},\"probes\":["+probe(s)+","+probe(rejected)+"]";
        String json=base+",\"rawClipping\":"+ext+"}";
        RawClipping view=read(dir,json).raw;
        assert view.recordedMs==1700000000001L && view.winner && view.index==1 && view.probes==2;
        assert view.grid.count(0,0)==1 && view.grid.max(-1)==1 && view.cfa==Cfa.RGGB;
        assert view.allowed()==1 && view.total==10000 && view.clipped==1 && view.fraction(0)==1/2500.0;
        assert view.channel(0).contains("0.0400%") && view.channel(1).contains("0%");
        assert view.summary().contains("1.00 EV") && view.summary().contains("10.000 毫秒 · ISO 64");
        assert view.summary().contains("固定黑电平") && view.black.levels[3]==67;
        assert RawClipping.percent(1.0/10000000).startsWith("<");
        RawClipping legacy=read(dir,base+"}").raw;
        assert legacy.grid==null && legacy.black==null && legacy.clipped==1;
        assert read(dir,json.replace("\"probe\":1","\"probe\":2")).raw.grid==null;
        assert read(dir,json.replace(s.grid.encode(),"!!!!")).raw.grid==null;
        assert read(dir,json.replace(s.grid.encode(),"")).raw.grid==null;
        assert read(dir,json.replace("\"width\":100","\"width\":101")).raw.grid==null;
        assert read(dir,json.replace("\"black\":[64.0","\"black\":[1024.0")).raw.black==null;
        assert read(dir,json.replace("\"samples\":2500","\"samples\":-1")).raw==null;
        assert read(dir,json.replace("GREEN_BLUE_ROW","BLUE")).raw==null;
        assert read(dir,json.replace("\"best\":1","\"best\":3")).raw==null;
        assert read(dir,json.replace("\"rank\":512","\"rank\":1025")).raw==null;
        assert read(dir,json.substring(0,json.length()-1)).raw==null;
        assert read(dir,base+",\"z\":"+String.join("",Collections.nCopies(20,"["))+"0"+
                String.join("",Collections.nCopies(20,"]"))+"}").raw==null;
        assert read(dir,"{\"mode\":\"STANDARD\"}").unavailable.contains("标准");
        assert read(dir,"{\"mode\":\"STRICT\",\"count\":0,\"best\":0,\"failure\":\"TIMEOUT\",\"probes\":[]}")
                .unavailable.contains("超时");
        Files.write(dir.resolve("last-raw-metering.json"),new byte[ClippingDiagnostics.MAX_BYTES+1]);
        assert ClippingDiagnostics.read(dir.toFile()).unavailable.contains("无法读取");

        Path output=dir.resolve("n7-processing.json");
        String metrics="{\"dngNegativeSamples\":9,\"dngHighlightSamples\":3,\"dngClippedSamples\":12.0,"+
                "\"dngNegativeLoss\":0.125,\"dngHighlightLoss\":2.5e-2}";
        Files.write(output,metrics.getBytes(StandardCharsets.UTF_8));
        ClippingDiagnostics both=read(dir,json);
        assert both.raw.clipped==1 && both.raster.highlight==3 && both.raster.negative==9;
        assert both.raster.negativeLoss==0.125 && both.raster.highlightLoss==0.025;
        assert read(dir,"{}").raster.highlight==3;
        for (String invalid:new String[]{metrics.replace("12.0","13"),metrics.replace("0.125","-1"),
                "{\"dngClippedSamples\":12}","{\"dngNegativeSamples\":0}"}) {
            Files.write(output,invalid.getBytes(StandardCharsets.UTF_8));
            assert read(dir,json).raster==null;
        }
        Files.delete(output);
    }

    private static void bounds(Path dir) throws Exception {
        RawLayout l=new RawLayout(Format.RAW_SENSOR,Cfa.BGGR,128,96,256,2,0,0,128,96,null,512);
        ByteBuffer plane=ByteBuffer.allocate(128*96*2);
        Arrays.fill(plane.array(),(byte)255);
        Stats all=scan(plane,l,STRICT,()->false,true);
        assert all.grid.encode().length()==98304 && all.grid.max(-1)==4;
        String prefix="{\"mode\":\"STRICT\",\"count\":1,\"best\":0,\"failure\":\"NO_SAFE_EXPOSURE\",\"probes\":[";
        String json=prefix+probe(all)+"],\"rawClipping\":"+RawClipping.extension(1,all,null)+"}";
        assert json.length()<ClippingDiagnostics.MAX_BYTES;
        RawClipping failed=read(dir,json).raw;
        assert !failed.winner && failed.allowed()==0 && failed.grid.max(2)==1;
        assert failed.failure.contains("未找到") && failed.channel(3).contains("100%");
        Stats zero=scan(ByteBuffer.allocate(128*96*2),l,STRICT,()->false,true);
        json="{\"mode\":\"STRICT\",\"count\":1,\"best\":1,\"probes\":["+probe(zero)+
                "],\"rawClipping\":"+RawClipping.extension(1,zero,null)+"}";
        RawClipping empty=read(dir,json).raw;
        assert empty.grid.max(-1)==0 && empty.summary().contains("余量不可用") && !empty.summary().contains(" EV");
        RawClipping.Grid tiny=new RawClipping.Grid(2,2);
        assert tiny.cols==2 && tiny.rows==2;
        // A red count in the top-right green cell has valid global totals and invalid local parity.
        tiny.hit(1,0,0);
        try {
            new RawClipping.Grid(2,2).decode(tiny.encode(),Cfa.RGGB,new long[]{1,1,1,1},new long[]{1,0,0,0});
            throw new AssertionError("wrong Bayer cell accepted");
        } catch (IllegalArgumentException expected) {}
    }

    private static void modes() {
        assert !RawClipping.enabled(Collections.emptyMap());
        assert !RawClipping.enabled(Collections.singletonMap(RawClipping.KEY,"true"));
        assert RawClipping.enabled(Collections.singletonMap(RawClipping.KEY,true));
        Options standard=new Options("STANDARD",false), lock=new Options("STANDARD",true);
        Options strict=new Options("STRICT",false), highlight=new Options("HIGHLIGHT",true);
        assert RawClipping.availability(false,strict,0,false,null).contains("未开启");
        assert RawClipping.availability(true,standard,0,false,null).contains("标准");
        assert RawClipping.availability(true,lock,0,false,null).contains("仅锁定");
        for (int mode:new int[]{10,11}) {
            assert RawClipping.availability(true,highlight,mode,false,null).contains("下次");
            assert RawClipping.availability(true,strict,mode,false,null).contains("下次");
            assert RawClipping.availability(true,lock,mode,false,null).contains("仅锁定");
            assert RawClipping.availability(true,strict,mode,false,"缓冲区不足").equals("缓冲区不足");
        }
        assert RawClipping.availability(true,strict,0,true,null).contains("JPEG");
        assert RawClipping.availability(true,strict,7,false,null).contains("夜景");
        assert RawClipping.availability(true,strict,9,false,null).contains("厂商");
        assert RawClipping.availability(true,strict,0,false,"缓冲区不足").equals("缓冲区不足");
    }

    public static void main(String[] args) throws Exception {
        phases();
        modes();
        Path dir=Files.createTempDirectory("raw-clipping-test");
        try { audit(dir); bounds(dir); }
        finally {
            Files.deleteIfExists(dir.resolve("last-raw-metering.json"));
            Files.deleteIfExists(dir.resolve("n7-processing.json"));
            Files.delete(dir);
        }
        System.out.println("RawClippingTest passed");
    }
}
