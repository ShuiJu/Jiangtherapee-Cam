package com.prismraw.camera;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;

public class XmpPresetParserTest {
    private static final String ROOT="<x xmlns:c='http://ns.adobe.com/camera-raw-settings/1.0/' ";
    private static ColorCalibration parse(String text) throws IOException {
        return XmpPresetParser.parse(new ByteArrayInputStream(text.getBytes(StandardCharsets.UTF_8)),"test");
    }
    private static void reject(String xml) {
        try { parse(xml); throw new AssertionError("Accepted invalid XMP"); }
        catch (IOException expected) {}
    }
    public static void main(String[] args) throws Exception {
        int[] expected={2,0,0,-6,-6,7,-5,-3,-20,-12,-19,-20,-14,-7,-9,-19,-11,-1,-3,-3,-6,-9,-7,-10};
        String[] names={"Red","Orange","Yellow","Green","Aqua","Blue","Purple","Magenta"};
        String[] groups={"Hue","Saturation","Luminance"};
        StringBuilder fixture=new StringBuilder(ROOT+"c:Exposure2012='-0.37' c:Blacks2012='-22' >");
        for (int i=0;i<24;i++) {
            String tag="c:"+groups[i/8]+"Adjustment"+names[i%8];
            fixture.append("<"+tag+">"+(expected[i]>0?"+":"")+expected[i]+"</"+tag+">");
        }
        Path original=Paths.get(System.getProperty("user.home"),"Documents","Z70S Ultra 35mm预设.xmp");
        boolean present=Files.isRegularFile(original);
        for (ColorCalibration p:new ColorCalibration[]{parse(fixture+"</x>"),
                present?parse(new String(Files.readAllBytes(original),StandardCharsets.UTF_8)):null}) {
            if (p==null) continue;
            assert p.exposureEv==-.37 && p.blacks==-22 && p.enabled;
            if (!p.label.equals("test")) assert p.label.equals("Z70S Ultra 35MM预设");
            for (int i=0;i<expected.length;i++) assert p.adjustment(i)==expected[i]:i;
        }
        ColorCalibration p=parse("\ufeff"+ROOT+"c:HueAdjustmentRed='+2' c:Unsupported='bad' xmlns:q='urn:other' q:Blacks2012='99'/>");
        assert p.exposureEv==0 && p.blacks==0 && p.adjustment(0)==2 && p.adjustment(1)==0;
        reject("<broken>");
        reject(ROOT+"c:Exposure2012='NaN'/>");
        reject(ROOT+"c:HueAdjustmentRed='x'/>");
        reject(ROOT+"c:Blacks2012='-22'></y>");
        reject(ROOT+"c:NoSuchField='1'/>");
        reject("<!DOCTYPE x [<!ENTITY leak SYSTEM 'file:///never-read'>]>"+ROOT+"c:Blacks2012='1'>&leak;</x>");
        reject("<!DOCTYPE x SYSTEM 'http://invalid.example/'>"+ROOT+"c:Blacks2012='1'/>");
        reject(new String(new char[1024*1024+1]));
        System.out.println("XmpPresetParserTest passed, 26 fields, real reference "+(present?"verified":"not present"));
    }
}
