package com.prismraw.camera;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;

/** Specialize the fully convolutional 601750 graph before XNNPACK allocates its arena.
 * Interpreter.resizeInput is too late and would leave the two SLICE sizes unchanged.
 * Work on a private copy. The HTP graph and its compilation cache never change. */
final class NightCpuModel {
    // FlatBuffers table field and vector-of-tables access for the bundled TFLite schema.
    private static int field(ByteBuffer b,int table,int index) {
        int v=table-b.getInt(table), slot=4+2*index;
        int delta=slot<b.getChar(v) ? b.getChar(v+slot) : 0;
        return delta==0 ? 0 : table+delta;
    }
    private static int target(ByteBuffer b,int offset) { return offset+b.getInt(offset); }
    private static int item(ByteBuffer b,int vector,int index) {
        return target(b,vector+4+4*index);
    }

    static ByteBuffer resize(ByteBuffer source) throws IOException {
        ByteBuffer b=ByteBuffer.allocateDirect(source.remaining()).order(ByteOrder.LITTLE_ENDIAN);
        b.put(source.duplicate()).rewind();
        int model=target(b,0), graphs=target(b,field(b,model,2)), buffers=target(b,field(b,model,4));
        int tensors=target(b,field(b,item(b,graphs,0),0));
        int activations=0, slices=0;
        for(int i=0;i<b.getInt(tensors);i++) {
            int t=item(b,tensors,i), buffer=field(b,t,2);
            if(buffer!=0 && b.getInt(buffer)!=0) continue; // never rewrite weights
            int shape=target(b,field(b,t,0));
            int edge=b.getInt(shape+8);
            if(b.getInt(shape)!=4 || b.getInt(shape+12)!=edge ||
                    (edge!=328 && edge!=164 && edge!=82)) throw new IOException("Night CPU activation shape");
            int size=NightMemoryPlan.CPU_SIDE*edge/NightMemoryPlan.SIDE;
            b.putInt(shape+8,size).putInt(shape+12,size);
            activations++;
        }
        // SLICE(raw, ..., [20,H,W,4]) and SLICE(keep, ..., [20,H,W,1]).
        for(int i=1;i<b.getInt(buffers);i++) {
            int data=field(b,item(b,buffers,i),0);
            if(data==0) continue;
            int v=target(b,data);
            if(b.getInt(v)!=16 || b.getInt(v+4)!=20 || b.getInt(v+8)!=328 || b.getInt(v+12)!=328
                    || (b.getInt(v+16)!=4 && b.getInt(v+16)!=1)) continue;
            b.putInt(v+8,NightMemoryPlan.CPU_SIDE).putInt(v+12,NightMemoryPlan.CPU_SIDE);
            slices++;
        }
        if(activations!=139 || slices!=2) throw new IOException("Unexpected Night CPU graph");
        return b;
    }
}
