package com.prismraw.camera;

import java.io.IOException;
import static com.prismraw.camera.RegionModel.*;

/** JCam/TurboJPEG SOF3. One lossless, interleaved RGB scan per independent
 * strip or tile. Keep one predictor row and copy only intersecting samples. */
final class RegionJpeg {
    private static final String BAD="无损 JPEG 数据不完整或格式不受支持";
    private final byte[] data;
    private int pos,buffer,bits;
    private final Table[] tables=new Table[4];

    RegionJpeg(byte[] data){this.data=data;}

    private int read() throws IOException {
        if (pos>=data.length) throw new IOException(BAD);
        return data[pos++]&255;
    }
    private int word() throws IOException {return read()*256+read();}

    private static final class Table {
        final int[] fast=new int[256],end=new int[17],base=new int[17],symbol=new int[17];
        Table(RegionJpeg stream) throws IOException {
            int[] counts=new int[17];
            for (int n=1;n<=16;n++) counts[n]=stream.read();
            int code=0,k=0;
            for (int n=1;n<=16;n++) {
                code<<=1;
                base[n]=k-code;
                end[n]=code+counts[n];
                require(end[n]<(1<<n) && k+counts[n]<=17,BAD);
                while (code<end[n]) {
                    int value=stream.read();
                    require(value<=16,BAD);
                    symbol[k++]=value;
                    if (n<=8) for (int i=code<<(8-n);i<((code+1)<<(8-n));i++) fast[i]=(n<<8)|value;
                    code++;
                }
            }
            require(k!=0,BAD);
        }
    }

    private boolean fill() throws IOException {
        int value=read();
        if (value==255 && read()!=0) {pos-=2;return false;}
        buffer=(buffer<<8)|value;
        bits+=8;
        return true;
    }
    private int take(int count) throws IOException {
        while (bits<count) if (!fill()) throw new IOException(BAD);
        bits-=count;
        return (buffer>>>bits)&((1<<count)-1);
    }
    private int category(Table table) throws IOException {
        if (bits>=8 || fill()) {
            int entry=table.fast[(buffer>>>(bits-8))&255];
            if (entry!=0) {bits-=entry>>>8;return entry&255;}
        }
        int code=0;
        for (int n=1;n<=16;n++) {
            code=code*2+take(1);
            if (code<table.end[n]) return table.symbol[table.base[n]+code];
        }
        throw new IOException(BAD);
    }
    private int diff(Table table) throws IOException {
        int n=category(table);
        if (n==0) return 0;
        if (n==16) return -32768;
        int d=take(n);
        return d<(1<<(n-1))?d+1-(1<<n):d;
    }

    void decode(int ox,int oy,int w,int h,Box area,short[] output,Cancel cancel) throws IOException {
        require(word()==0xffd8,BAD);
        int[] ids=new int[3];
        Table[] scan=new Table[3];
        boolean frame=false;
        int pred;
        while (true) {
            if (cancel.cancelled()) return;
            require(read()==255,BAD);
            int marker=read();
            while (marker==255) marker=read();
            int length=word(),end=pos+length-2;
            require(length>=2 && end<=data.length,BAD);
            if (marker==0xc3) {
                require(!frame && length==17 && read()==16 && word()==h && word()==w && read()==3,BAD);
                for (int i=0;i<3;i++) {
                    ids[i]=read();
                    require(read()==0x11 && read()==0,BAD);
                }
                require(ids[0]!=ids[1] && ids[1]!=ids[2] && ids[0]!=ids[2],BAD);
                frame=true;
            } else if (marker==0xc4) {
                while (pos<end) {
                    int k=read();
                    require(k<4,BAD);
                    tables[k]=new Table(this);
                }
            } else if (marker==0xda) {
                require(frame && length==12 && read()==3,BAD);
                for (int i=0;i<3;i++) {
                    require(read()==ids[i],BAD);
                    int t=read();
                    require(t<=48 && (t&15)==0 && tables[t>>4]!=null,BAD);
                    scan[i]=tables[t>>4];
                }
                pred=read();
                require(pred>=1 && pred<=7 && read()==0 && read()==0,BAD);
                break;
            } else if (marker==0xfe || marker>=0xe0 && marker<=0xef) pos=end;
            else throw new IOException(BAD);
            require(pos==end,BAD);
        }
        int[] row=new int[3*w],diagonal=new int[3];
        int from=3*Math.max(0,area.l-ox),to=3*Math.min(w,area.r-ox);
        for (int y=0;y<h;y++) {
            if (cancel.cancelled()) return;
            boolean copy=oy+y>=area.t && oy+y<area.b;
            int offset=3*((oy+y-area.t)*area.width()+ox-area.l);
            for (int i=0,c=0;i<row.length;i++,c=c==2?0:c+1) {
                int above=row[i],guess;
                if (i<3) guess=y==0?32768:above;
                else {
                    int left=row[i-3],prior=diagonal[c];
                    if (y==0 || pred==1) guess=left;
                    else switch(pred) {
                        case 2: guess=above;break;
                        case 3: guess=prior;break;
                        case 4: guess=left+above-prior;break;
                        case 5: guess=left+((above-prior)>>1);break;
                        case 6: guess=above+((left-prior)>>1);break;
                        default: guess=(left+above)>>1;
                    }
                }
                diagonal[c]=above;
                row[i]=(guess+diff(scan[c]))&65535;
                if (copy && i>=from && i<to) output[offset+i]=(short)row[i];
            }
        }
        require(bits<8 && word()==0xffd9,BAD);
    }
}
