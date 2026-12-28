// Host CPU adapter for the shipping lowpass and FrameCheck inputs. The source
// is compiled as OpenCL C, with host definitions for the builtins used here.
#define __kernel static inline
extern uint host_gid(uint);
#define get_global_id(i) host_gid(i)
#define min(a,b) __builtin_elementwise_min((a),(__typeof__(a))(b))
#define max(a,b) __builtin_elementwise_max((a),(__typeof__(a))(b))
#define clamp(a,b,c) min(max(a,b),c)
#define sqrt(a) __builtin_elementwise_sqrt(a)
#define floor(a) __builtin_elementwise_floor(a)
#define log(a) __builtin_logf(a)
#define dot(a,b) ((a).x*(b).x+(a).y*(b).y)
#define vstore16(v,i,p) do {for(int k=0;k<16;k++) (p)[k]=(v)[k];} while(0)
#include "../app/assets/n7v5/kernels.cl"

void motion_probe(uint stage, uint w, uint h, uint n, uint pitch,
                  __global const float* raw, __global const uchar* kinds, __global const float2* flow,
                  __global const N7V5FrameParameters* params, __global float2* tmp,
                  __global float* expected, __global float* features, __global float* available) {
    uint4 win = (uint4)(0,0,w,h), image = (uint4)(w,h,n,1);
    int4 region = (int4)(0,0,w/2,h/2);
    N7V5LowpassParams lp = {image,region,(int4)(0,h/2,0,0),win};
    if (stage==0) n7v5_lowpass_h(raw,kinds,tmp,lp);
    else if (stage==1) n7v5_lowpass_v(tmp,expected,lp);
    else {
        uint4 rect = (uint4)(0,0,w/2,h/2);
        N7V5FrameInputsParams fp = {image,(uint4)((w+15)/16,(h+15)/16,w,h),rect,rect,region,
                                    (uint4)(0,1,2,3),(uint4)(0,n,0,pitch),win};
        n7v5_frame_inputs_f32(raw,kinds,raw,kinds,flow,expected,expected,features,available,params,fp);
    }
}
