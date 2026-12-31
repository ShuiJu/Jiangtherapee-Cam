package com.prismraw.camera;

import java.io.*;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import javax.xml.parsers.*;
import org.xml.sax.*;
import org.xml.sax.helpers.DefaultHandler;

/** Read only the Camera Raw namespace. One bounded UTF-8 decode precedes XML parsing. */
final class XmpPresetParser extends DefaultHandler {
    private static final String CRS="http://ns.adobe.com/camera-raw-settings/1.0/";
    private static final String[] CHANNEL={"Red","Orange","Yellow","Green","Aqua","Blue","Purple","Magenta"};
    private static final String[] GROUP={"HueAdjustment","SaturationAdjustment","LuminanceAdjustment"};
    private final double[] hsl=new double[24];
    private final StringBuilder text=new StringBuilder();
    private double exposure,blacks;
    private String label;
    private int depth,nameDepth;
    private boolean found;

    static ColorCalibration parse(InputStream input,String fallback) throws IOException {
        ByteArrayOutputStream bytes=new ByteArrayOutputStream();
        byte[] block=new byte[4096];
        for (int n;(n=input.read(block))!=-1;) {
            if (bytes.size()+n>1024*1024) throw new IOException("XMP 超过 1 MB");
            bytes.write(block,0,n);
        }
        String xml=StandardCharsets.UTF_8.newDecoder().decode(ByteBuffer.wrap(bytes.toByteArray())).toString();
        if (xml.startsWith("\ufeff")) xml=xml.substring(1);
        // Reader input prevents an encoding declaration from reinterpreting this check.
        if (xml.contains("<!DOCTYPE") || xml.contains("<!ENTITY") || xml.indexOf('\0')>=0)
            throw new IOException("不支持含 DTD 或实体声明的 XMP");
        try {
            SAXParserFactory factory=SAXParserFactory.newInstance();
            factory.setNamespaceAware(true);
            factory.setValidating(false);
            XmpPresetParser handler=new XmpPresetParser();
            factory.newSAXParser().parse(new InputSource(new StringReader(xml)),handler);
            if (!handler.found) throw new IOException("未找到曝光、黑色或 HSL 参数");
            return new ColorCalibration(ColorCalibration.Source.XMP,handler.label==null?fallback:handler.label,
                    System.currentTimeMillis(),true,handler.exposure,handler.blacks,handler.hsl,null,0,0);
        } catch (SAXException | ParserConfigurationException | IllegalArgumentException e) {
            throw new IOException("XMP 格式或数值无效",e);
        }
    }
    @Override public InputSource resolveEntity(String id,String uri) throws SAXException {
        throw new SAXException("External entity");
    }
    @Override public void startElement(String ns,String local,String q,Attributes a) throws SAXException {
        if (++depth>48 || a.getLength()>2048) throw new SAXException("XMP structure");
        text.setLength(0);
        if (CRS.equals(ns) && local.equals("Name")) nameDepth=depth;
        for (int i=0;i<a.getLength();i++) if (CRS.equals(a.getURI(i))) field(a.getLocalName(i),a.getValue(i));
    }
    @Override public void characters(char[] c,int off,int len) { text.append(c,off,len); }
    @Override public void endElement(String ns,String local,String q) {
        if (nameDepth!=0 && label==null && (local.equals("li") || depth==nameDepth)) {
            String value=text.toString().trim();
            if (!value.isEmpty()) label=value;
        }
        if (depth==nameDepth) nameDepth=0;
        if (CRS.equals(ns)) field(local,text.toString().trim());
        text.setLength(0);
        depth--;
    }
    private void field(String key,String value) {
        if (key.equals("Exposure2012")) exposure=Double.parseDouble(value);
        else if (key.equals("Blacks2012")) blacks=Double.parseDouble(value);
        else {
            for (int group=0;group<3;group++) if (key.startsWith(GROUP[group]))
                for (int i=0;i<8;i++) if (key.equals(GROUP[group]+CHANNEL[i])) {
                    hsl[group*8+i]=Double.parseDouble(value);
                    found=true;
                    return;
                }
            return;
        }
        found=true;
    }
}
