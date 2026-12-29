package com.prismraw.camera;

public final class RawCoverageTest {
    public static void main(String[] args) throws Exception {
        RawLayout area=new RawLayout(RawLayout.Format.RAW_SENSOR,RawLayout.Cfa.RGGB,
                5,4,16,2,1,1,4,3,1023,4095);
        RawCoverage total=new RawCoverage(area);
        byte[] clipped={-1,-1,-1,-1,-1,-1,-1,-1,-1,-1};
        total.row(clipped,0);
        total.row(new byte[]{-1,-1,-2,3,-1,3,0,4,-1,-1},1);
        total.row(new byte[]{0,0,0,0,-1,-1,0,0,0,0},2);
        total.row(clipped,3);
        assert total.samples==6 && total.clipped==3;
        assert RawCoverage.message(35,10000).equals("已保存 · 过曝 0.35%");
        assert RawCoverage.message(0,12000000).equals("已保存 · 过曝 0.00%");
        assert RawCoverage.message(2,3).equals("已保存 · 过曝 66.67%");
        assert RawCoverage.message(-1,0).equals("已保存");
    }
}
