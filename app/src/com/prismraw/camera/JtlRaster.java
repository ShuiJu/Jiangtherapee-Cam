package com.prismraw.camera;

import android.graphics.Bitmap;
import android.graphics.ColorSpace;
import android.graphics.ImageDecoder;
import android.content.pm.ActivityInfo;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.BufferedInputStream;
import java.io.File;
import java.io.RandomAccessFile;
import java.io.IOException;
import java.nio.channels.FileChannel;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.Locale;
import org.json.JSONObject;
import static com.prismraw.camera.JtlColor.*;

/** Detect by bytes, since providers may offer an incorrect MIME type or no name. */
final class JtlRaster {
    static boolean accepts(String type, String displayName) {
        String mime = type == null ? "" : type.toLowerCase(Locale.ROOT);
        String name = displayName == null ? "" : displayName.toLowerCase(Locale.ROOT);
        for (String ext : new String[]{"jpeg","jpg","png","webp","heic","heif","avif"}) {
            if (mime.equals("image/" + ext) || name.endsWith("." + ext)) return true;
        }
        return false;
    }

    static String inputName(BufferedInputStream stream) throws IOException {
        stream.mark(12);
        try {
            byte[] b = new byte[12];
            int n = 0;
            while (n < b.length) {
                int count = stream.read(b, n, b.length - n);
                if (count < 1) break;
                n += count;
            }
            if (n >= 3 && b[0] == -1 && b[1] == -40 && b[2] == -1) return "input.jpg";
            if (n >= 8 && b[0] == -119 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G'
                    && b[4] == 13 && b[5] == 10 && b[6] == 26 && b[7] == 10) return "input.png";
            if (n == 12 && b[4]=='f' && b[5]=='t' && b[6]=='y' && b[7]=='p') {
                String brand = new String(b, 8, 4, StandardCharsets.US_ASCII);
                switch (brand) {
                    case "avif": case "avis": return "input.avif";
                    case "heic": case "heix": case "hevc": case "hevx": case "mif1":
                    case "msf1": case "heim": case "heis": return "input.heic";
                    default: break; // CR3 also has an ftyp box.
                }
            }
            if (n == 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
                    && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') {
                return "input.webp";
            }
            return "input.dng";
        } finally {
            stream.reset();
        }
    }

    static File prepare(File input,android.content.Context app) throws IOException {
        if (input.length() == 0) throw new IOException("原片为空，请先下载原图");
        String name = input.getName();
        if (name.equals("input.dng")) return input;
        JtlColor color=JtlMetadata.read(input);
        if (name.equals("input.png")) {
            try (RandomAccessFile raw=new RandomAccessFile(input,"r")) {
                raw.seek(16);
                int w=raw.readInt(),h=raw.readInt();
                if (raw.readUnsignedByte()==16) {
                    CaptureBudget.Resources r=PowerInventory.resources(app);
                    String problem=importProblem(w,h,false,r.memory,r.disk);
                    if (problem!=null) throw new IOException(problem);
                }
            }
        }
        if (name.equals("input.png") || name.equals("input.jpg")) {
            return describe(input,color.plan(color.transfer,color.bits,"file",0,0,0));
        }
        try {
            return decode(input,color,PowerInventory.resources(app));
        } catch (OutOfMemoryError e) {
            throw new IOException("原片解码内存不足，请关闭其他应用后重试",e);
        }
    }

    private static File describe(File target,String plan) throws IOException {
        Files.write(new File(target.getParentFile(),"jtl-color.json").toPath(),plan.getBytes(StandardCharsets.UTF_8));
        return target;
    }

    private static ColorSpace.Named target(Space s) {
        switch (s) {
            case P3: return ColorSpace.Named.DISPLAY_P3;
            case ADOBE: return ColorSpace.Named.ADOBE_RGB;
            case BT2020: return ColorSpace.Named.BT2020;
            default: return ColorSpace.Named.SRGB;
        }
    }

    private static boolean matches(ColorSpace source,Space expected) {
        if (!(source instanceof ColorSpace.Rgb)) return false;
        float[] xy=((ColorSpace.Rgb)source).getPrimaries();
        for (int i=0;i<6;i++) if (Math.abs(xy[i]-expected.xy[i])>.004) return false;
        return true;
    }

    private static final class BudgetException extends IllegalArgumentException {
        BudgetException(String text) { super(text); }
    }

    private static File decode(File input,JtlColor tagged,CaptureBudget.Resources r) throws IOException {
        // Ask for an extended, linear float buffer on deep SDR inputs. Some codecs
        // only return RGBA_8888. Never interpret that buffer as linear scRGB.
        JtlColor color=tagged.hdr()?new JtlColor(tagged.space,Transfer.SRGB,tagged.bits,
                "HDR 由系统转为 SDR，亮部可能截断"):tagged;
        boolean extended=!tagged.hdr() && (tagged.bits>8 || tagged.bits==0);
        while (true) {
            ColorSpace named=ColorSpace.get(extended?ColorSpace.Named.LINEAR_EXTENDED_SRGB:target(color.space));
            ColorSpace[] sourceSpace=new ColorSpace[1];
            Bitmap image;
            try {
                image=ImageDecoder.decodeBitmap(ImageDecoder.createSource(input),(decoder,info,source)->{
                    String why=importProblem(info.getSize().getWidth(),info.getSize().getHeight(),true,r.memory,r.disk);
                    if (why!=null) throw new BudgetException(why);
                    sourceSpace[0]=info.getColorSpace();
                    decoder.setAllocator(ImageDecoder.ALLOCATOR_SOFTWARE);
                    decoder.setTargetColorSpace(named);
                });
            } catch (IllegalArgumentException | IOException e) {
                if (e instanceof BudgetException) throw new IOException(e.getMessage(),e);
                if (extended && (e instanceof IllegalArgumentException || e instanceof ImageDecoder.DecodeException)) {
                    extended=false;
                    continue;
                }
                if (e instanceof IllegalArgumentException && color.space!=Space.SRGB) {
                    color=fallback(color.bits,"系统不支持原片色域");
                    continue;
                }
                throw new IOException("系统无法解码 "+input.getName().substring(6).toUpperCase(Locale.ROOT)+
                        "，请检查尺寸或转为 PNG",e);
            }
            try {
                boolean half=image.getConfig()==Bitmap.Config.RGBA_F16;
                if (color.space!=Space.SRGB && !matches(sourceSpace[0],color.space)) {
                    color=fallback(color.bits,"系统未识别原片色域");
                    extended=false;
                    continue;
                }
                if (!named.equals(image.getColorSpace()) || (extended && !half)) {
                    if (extended) { extended=false; continue; }
                    if (color.space!=Space.SRGB) {
                        color=fallback(color.bits,"系统无法输出原片色域");
                        continue;
                    }
                    throw new IOException("系统返回了无法识别的色彩空间，请转为 PNG");
                }
                boolean packed=image.getConfig()!=null && "RGBA_1010102".equals(image.getConfig().name());
                if (!half && !packed && image.getConfig()!=Bitmap.Config.ARGB_8888)
                    throw new IOException("系统返回了无法读取的像素格式，请转为 PNG");
                // Android arm64 Bitmap native bytes are premultiplied RGBA. Map
                // the job file directly instead of allocating a second frame.
                File target=new File(input.getParentFile(),"input.rgba");
                int size=image.getByteCount();
                if (size<=0 || size>512*1024*1024 || target.getParentFile().getUsableSpace()<size)
                    throw new IOException("原片过大或存储空间不足");
                try (RandomAccessFile out=new RandomAccessFile(target,"rw")) {
                    out.setLength(size);
                    image.copyPixelsToBuffer(out.getChannel().map(FileChannel.MapMode.READ_WRITE,0,size));
                }
                Transfer decoded=extended?Transfer.LINEAR:color.space==Space.ADOBE?Transfer.GAMMA22:
                        color.space==Space.BT2020?Transfer.BT2020:Transfer.SRGB;
                return describe(target,color.plan(decoded,half?16:packed?10:8,extended?"scrgb":half?"half":packed?"rgb10":"rgba8",
                        image.getWidth(),image.getHeight(),image.getRowBytes()));
            } finally {
                image.recycle();
            }
        }
    }

    static void source(ColorActivity a,JSONObject event,Bitmap frame) {
        String note=event.optString("colorNotice");
        if (event.optBoolean("wide")) {
            boolean wide=a.getResources().getConfiguration().isScreenWideColorGamut()
                    && frame!=null && frame.getColorSpace()!=null && frame.getColorSpace().isWideGamut();
            if (wide) a.getWindow().setColorMode(ActivityInfo.COLOR_MODE_WIDE_COLOR_GAMUT);
            note=join(note,wide?"预览受屏幕色域限制":"按 sRGB 预览");
        }
        if (note.isEmpty()) return;
        // Keep the separate fallback/version warning, including after CPU replay.
        TextView hint=a.exportHint;
        LinearLayout parent=(LinearLayout)hint.getParent();
        TextView label=Ui.text(a,note,12,0xff75421c);
        label.setSingleLine(false);
        label.setGravity(android.view.Gravity.CENTER);
        label.setAccessibilityLiveRegion(android.view.View.ACCESSIBILITY_LIVE_REGION_POLITE);
        parent.addView(label,parent.indexOfChild(hint),new LinearLayout.LayoutParams(-1,-2));
    }
}
