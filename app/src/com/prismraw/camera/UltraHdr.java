package com.prismraw.camera;

import java.io.*;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;

/** JPEG/R with one SDR primary and one grayscale gain image. All sizes include SOI and EOI. */
final class UltraHdr {
    private static final String XMP="http://ns.adobe.com/xap/1.0/\0"+
            "<x:xmpmeta xmlns:x=\"adobe:ns:meta/\"><rdf:RDF xmlns:rdf=\"http://www.w3.org/1999/02/22-rdf-syntax-ns#\">"+
            "<rdf:Description rdf:about=\"\" xmlns:hdrgm=\"http://ns.adobe.com/hdr-gain-map/1.0/\" hdrgm:Version=\"1.0\"";
    private static final String END="</rdf:RDF></x:xmpmeta>";
    private static final String ISO="urn:iso:std:iso:ts:21496:-1\0";
    private final byte[] jpeg,secondaryTags,primaryTags;

    UltraHdr(byte[] jpeg,float low,float high) throws IOException {
        // ISO headroom and hdrgm capacities are log2 values. A positive
        // fraction of a stop already gives a display ratio strictly above 1.
        if (jpeg==null || jpeg.length<4 || jpeg[0]!=-1 || jpeg[1]!=-40 ||
                jpeg[jpeg.length-2]!=-1 || jpeg[jpeg.length-1]!=-39 ||
                !(low>=-6 && low<=0 && high>=.000001f && high<=9)) throw new IOException("Invalid gain map");
        BigDecimal min=ev(low),max=ev(high);
        this.jpeg=jpeg;
        secondaryTags=tags(" hdrgm:GainMapMin=\""+min+"\" hdrgm:GainMapMax=\""+max+
                "\" hdrgm:Gamma=\"1\" hdrgm:OffsetSDR=\"0.015625\" hdrgm:OffsetHDR=\"0.015625\""+
                " hdrgm:HDRCapacityMin=\"0\" hdrgm:HDRCapacityMax=\""+max+"\" hdrgm:BaseRenditionIsHDR=\"False\"/>",
                min,max);
        primaryTags=tags(" xmlns:Container=\"http://ns.google.com/photos/1.0/container/\""+
                " xmlns:Item=\"http://ns.google.com/photos/1.0/container/item/\"><Container:Directory><rdf:Seq>"+
                "<rdf:li rdf:parseType=\"Resource\"><Container:Item Item:Semantic=\"Primary\" Item:Mime=\"image/jpeg\"/></rdf:li>"+
                "<rdf:li rdf:parseType=\"Resource\"><Container:Item Item:Semantic=\"GainMap\" Item:Mime=\"image/jpeg\""+
                " Item:Length=\""+secondarySize()+"\"/></rdf:li></rdf:Seq></Container:Directory></rdf:Description>",null,null);
    }

    // One decimal value for both representations. Six places keep the
    // numerator and denominator in 32 bits, including future fractional EVs.
    private static BigDecimal ev(float value) {
        return new BigDecimal(Float.toString(value)).setScale(6,RoundingMode.HALF_UP).stripTrailingZeros();
    }

    private static byte[] tags(String attributes,BigDecimal min,BigDecimal max) throws IOException {
        ByteArrayOutputStream bytes=new ByteArrayOutputStream();
        DataOutputStream out=new DataOutputStream(bytes);
        byte[] xmp=(XMP+attributes+END).getBytes(StandardCharsets.UTF_8);
        out.writeShort(0xffe1);
        out.writeShort(2+xmp.length);
        out.write(xmp);
        out.writeShort(0xffe2);
        out.writeShort(2+ISO.length()+(max==null?4:61));
        out.writeBytes(ISO);
        out.writeInt(0); // minimum and writer versions, both uint16 BE
        if (max!=null) {
            out.writeByte(0x40); // single channel, base color space, independent rational pairs
            for (BigDecimal n:new BigDecimal[]{BigDecimal.ZERO,max,min,max,BigDecimal.ONE}) {
                out.writeInt(n.unscaledValue().intValue());
                out.writeInt((int)Math.pow(10,n.scale()));
            }
            for (int i=0;i<2;i++) { out.writeInt(1); out.writeInt(64); }
        }
        return bytes.toByteArray();
    }

    private int secondarySize() {return jpeg.length+secondaryTags.length;}

    void writeIndex(DataOutputStream out,long baseSize,int at) throws IOException {
        // MP Index IFD at TIFF+8, three entries, no next IFD. MP entries at TIFF+50.
        final int mpSize=8+50+32;
        int primary=Math.toIntExact(baseSize+primaryTags.length+mpSize);
        int tiff=at+primaryTags.length+8;
        out.write(primaryTags);
        out.writeShort(0xffe2);
        out.writeShort(mpSize-2);
        out.writeBytes("MPF\0MM");
        out.writeShort(42);
        out.writeInt(8);
        out.writeShort(3);
        out.writeInt(0xb0000007); out.writeInt(4); out.writeBytes("0100");
        out.writeInt(0xb0010004); out.writeInt(1); out.writeInt(2);
        out.writeInt(0xb0020007); out.writeInt(32); out.writeInt(50);
        out.writeInt(0);
        out.writeInt(0x030000); out.writeInt(primary); out.writeInt(0); out.writeInt(0);
        out.writeInt(0); out.writeInt(secondarySize()); out.writeInt(primary-tiff); out.writeInt(0);
    }

    void append(OutputStream out) throws IOException {
        out.write(jpeg,0,2);
        out.write(secondaryTags);
        out.write(jpeg,2,jpeg.length-2);
    }
}
