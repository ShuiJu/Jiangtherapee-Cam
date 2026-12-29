package com.prismraw.camera;

import java.io.IOException;
import java.util.*;

/** Pixel indices are zero based. Boxes use exclusive right/bottom in the stored raster. */
final class RegionModel {
    static final int TILE=256, SHORT=1024, LONG=1728, MARGIN=32;
    static final int CACHE=32*1024*1024;
    enum Domain {
        BAYER("Bayer RAW","灰度显示，原始码值"),
        CAMERA("相机线性 RGB","近似显示，未显影"),
        LINEAR("线性 sRGB","按 sRGB 显示"),
        FILE("文件 RGB","未应用色彩配置"),
        DISPLAY("显示 sRGB","系统解码");
        final String label,notice;
        Domain(String label,String notice) { this.label=label;this.notice=notice; }
        String label(int bits) { return label+" · "+bits+" 位"; }
    }
    static void require(boolean ok,String reason) throws IOException {
        if (!ok) throw new IOException(reason);
    }
    static final class Box {
        final int l,t,r,b;
        Box(int l,int t,int r,int b) {
            if (l<0 || t<0 || l>=r || t>=b) throw new IllegalArgumentException("无效区域");
            this.l=l;this.t=t;this.r=r;this.b=b;
        }
        int width(){return r-l;}
        int height(){return b-t;}
        boolean contains(int x,int y){return l<=x && x<r && t<=y && y<b;}
        public boolean equals(Object o) {
            if (!(o instanceof Box)) return false;
            Box a=(Box)o;
            return l==a.l && t==a.t && r==a.r && b==a.b;
        }
        public int hashCode(){return l*65537+t;}
    }

    static final class Geometry {
        final int w,h,orientation,width,height,bits,band;
        final Box crop;
        final boolean swap,flipX,flipY;
        final Domain domain;
        final String bayer;
        Geometry(int w,int h,Box crop,int orientation,int bits,Domain domain,int band) throws IOException {
            this(w,h,crop,orientation,bits,domain,band,null);
        }
        Geometry(int w,int h,Box crop,int orientation,int bits,Domain domain,int band,String bayer) throws IOException {
            this.bayer=bayer;
            require(w>0 && h>0 && w<=65535 && h<=65535 && crop.r<=w && crop.b<=h
                    && orientation>=1 && orientation<=8 && (band==64 || band==TILE),"原图尺寸或方向无效");
            this.w=w;this.h=h;this.crop=crop;this.orientation=orientation;
            this.bits=bits;this.domain=domain;this.band=band;
            swap=orientation>=5;
            flipX=orientation==2 || orientation==3 || orientation==6 || orientation==7;
            flipY=orientation==3 || orientation==4 || orientation==7 || orientation==8;
            width=swap?crop.height():crop.width();
            height=swap?crop.width():crop.height();
        }
        int u(int x,int y){
            int v=swap?y-crop.t:x-crop.l;
            return flipX?width-1-v:v;
        }
        int v(int x,int y){
            int v=swap?x-crop.l:y-crop.t;
            return flipY?height-1-v:v;
        }
        int x(int u,int v){return crop.l+(swap?(flipY?height-1-v:v):(flipX?width-1-u:u));}
        int y(int u,int v){return crop.t+(swap?(flipX?width-1-u:u):(flipY?height-1-v:v));}
        // Canvas transforms edges, while u/v transform integer pixel indices.
        float[] matrix() {
            int a=flipX?-1:1,b=flipY?-1:1;
            int x=(flipX?width:0)-a*(swap?crop.t:crop.l);
            int y=(flipY?height:0)-b*(swap?crop.l:crop.t);
            return new float[]{swap?0:a,swap?a:0,x,swap?b:0,swap?0:b,y,0,0,1};
        }
        Box tile(int x,int y) {
            int l=x/TILE*TILE,t=y/band*band;
            return new Box(Math.max(crop.l,l),Math.max(crop.t,t),Math.min(crop.r,l+TILE),Math.min(crop.b,t+band));
        }
        List<Box> tiles(Box visible) {
            int x0=x(visible.l,visible.t),y0=y(visible.l,visible.t);
            int x1=x(visible.r-1,visible.b-1),y1=y(visible.r-1,visible.b-1);
            int l=Math.max(crop.l,Math.min(x0,x1)-MARGIN),r=Math.min(crop.r,Math.max(x0,x1)+1+MARGIN);
            int t=Math.max(crop.t,Math.min(y0,y1)-MARGIN),b=Math.min(crop.b,Math.max(y0,y1)+1+MARGIN);
            List<Box> result=new ArrayList<>();
            for (int j=t;j<b;j=(j/band+1)*band)
                for (int i=l;i<r;i=(i/TILE+1)*TILE) result.add(tile(i,j));
            return result;
        }
    }

    /** Physical display coordinates. Integer edges keep the 1:1 grid pixel aligned. */
    static final class Viewport {
        final Geometry g;
        final int w,h;
        final double scale;
        final int left,top;
        // A press selects the pixel containing the point, even on an even-sized
        // viewport where rounding the fractional point could select its neighbour.
        static Viewport at(Geometry g,int w,int h,double u,double v,double scale) {
            return new Viewport(g,w,h,Math.floor(u)+.5,Math.floor(v)+.5,scale);
        }
        Viewport(Geometry g,int w,int h,double cx,double cy,double scale) {
            if (w<=0 || h<=0 || Math.min(w,h)>SHORT || Math.max(w,h)>LONG)
                throw new IllegalArgumentException("检查区域过大");
            this.g=g;this.w=w;this.h=h;
            this.scale=Math.max(1,Math.min(16,scale));
            left=origin(w,g.width,cx,this.scale);
            top=origin(h,g.height,cy,this.scale);
        }
        private static int origin(int n,int size,double c,double scale) {
            return (int)Math.round(n*.5-Math.max(.5,Math.min(size-.5,c))*scale);
        }
        double u(double sx){return (sx-left)/scale;}
        double v(double sy){return (sy-top)/scale;}
        Viewport move(double dx,double dy,double focusX,double focusY,double next) {
            next=Math.max(1,Math.min(16,next));
            return new Viewport(g,w,h,u(focusX)+(w*.5-focusX-dx)/next,
                    v(focusY)+(h*.5-focusY-dy)/next,next);
        }
        Box visible(){
            return new Box(Math.max(0,(int)Math.floor(u(0))),Math.max(0,(int)Math.floor(v(0))),
                    Math.min(g.width,(int)Math.ceil(u(w))),Math.min(g.height,(int)Math.ceil(v(h))));
        }
    }

    interface Tile { int bytes(); }
    interface Cancel { boolean cancelled(); }
    static final class Request implements Cancel {
        final Session<?> session;
        final long generation;
        final List<Box> missing;
        final Box bounds;
        Request(Session<?> session,List<Box> boxes) {
            this.session=session;generation=session.generation;missing=boxes;
            Box a=boxes.get(0),b=boxes.get(boxes.size()-1);
            bounds=new Box(a.l,a.t,b.r,b.b);
        }
        public boolean cancelled(){return session.generation!=generation;}
    }

    /** One in-flight horizontal band. Only the newest demand can publish.
     * UI reads and worker commits share a small monitor, never held over I/O. */
    static final class Session<T extends Tile> {
        private final LinkedHashMap<Box,T> cache=new LinkedHashMap<>(64,.75f,true);
        private final int limit;
        private int used,focus;
        private long settle;
        private List<Box> wanted=Collections.emptyList();
        private Request running;
        private volatile long generation;
        private volatile boolean closed;
        Session(int limit){this.limit=limit;}
        synchronized void request(List<Box> boxes,int focusY) {
            if (closed) return;
            wanted=new ArrayList<>(boxes);
            focus=focusY;
            generation++;
            settle=System.nanoTime()+35000000L;
            notifyAll();
        }
        synchronized T get(Box box){return cache.get(box);}
        synchronized int bytes(){return used;}
        boolean closed(){return closed;}
        synchronized boolean failed(Request req) {
            if (running!=req) return false;
            running=null;
            notifyAll();
            if (req.cancelled()) return false;
            // Await dismissal or a newer gesture while the main thread handles the error.
            wanted=Collections.emptyList();
            return true;
        }
        synchronized Request next() throws InterruptedException {
            while (!closed) {
                Box best=null;
                if (running==null) for (Box b:wanted)
                    if (!cache.containsKey(b) && (best==null ||
                            Math.abs(b.t+b.b-2*focus)<Math.abs(best.t+best.b-2*focus))) best=b;
                if (best!=null) {
                    // Coalesce active gestures before starting another multi-MiB strip read.
                    long delay=settle-System.nanoTime();
                    if (delay>0) {wait(delay/1000000L,(int)(delay%1000000L));continue;}
                    List<Box> row=new ArrayList<>();
                    for (Box b:wanted) if (b.t==best.t && !cache.containsKey(b)) row.add(b);
                    return running=new Request(this,row);
                }
                wait();
            }
            return null;
        }
        synchronized boolean finish(Request req,List<T> tiles) throws IOException {
            if (running!=req) return false;
            running=null;
            notifyAll();
            if (req.cancelled()) return false;
            require(tiles.size()==req.missing.size(),"区域读取不完整");
            long size=0;
            for (T tile:tiles) {
                require(tile.bytes()>0,"区域大小无效");
                size+=tile.bytes();
            }
            Iterator<Map.Entry<Box,T>> it=cache.entrySet().iterator();
            while (used+size>limit && it.hasNext()) {
                Map.Entry<Box,T> e=it.next();
                if (wanted.contains(e.getKey())) continue;
                used-=e.getValue().bytes();
                it.remove();
            }
            require(used+size<=limit,"像素检查所需内存过大");
            for (int i=0;i<tiles.size();i++) {
                T tile=tiles.get(i);
                cache.put(req.missing.get(i),tile);
                used+=tile.bytes();
            }
            return true;
        }
        synchronized void close() {
            if (closed) return;
            closed=true;generation++;running=null;cache.clear();used=0;wanted=Collections.emptyList();
            notifyAll();
        }
    }
}
