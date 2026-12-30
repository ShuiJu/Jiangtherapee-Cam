package com.prismraw.camera;

public final class MotionWeightingStatusTest {
    public static void main(String[] args) {
        assert "n7MotionWeighting".equals(MotionWeightingStatus.PREF_ENABLED);
        assert MotionWeightingStatus.toggleState(false).contains("已关闭");
        assert MotionWeightingStatus.toggleState(true).contains("已开启");
        assert MotionWeightingStatus.formatLastRecord(null).contains("暂无记录");
        assert MotionWeightingStatus.formatLastRecord("").contains("暂无记录");

        String published = "N7_DIS_NEON {\"qualityMode\":\"nano\",\"motionWeighting\":{\"version\":1,"
                + "\"mode\":\"nanoPublished\",\"noise\":\"NEIF\",\"sigma18\":0.0123,"
                + "\"eligibleAux\":19,\"minPrior\":0.523456,\"meanPrior\":0.841234}}";
        String parsed = MotionWeightingStatus.parseAlignmentLine(published);
        assert parsed != null && parsed.contains("已生效") && parsed.contains("0.84")
                && parsed.contains("0.52") && parsed.contains("19 帧") && parsed.contains("NEIF") : parsed;

        String diagnostic = "N7_DIS_NEON {\"motionWeighting\":{\"version\":1,"
                + "\"mode\":\"nanoDiagnostic\",\"noise\":\"ISO\",\"eligibleAux\":18,"
                + "\"minPrior\":0.71,\"meanPrior\":0.92}}";
        String parsedDiag = MotionWeightingStatus.parseAlignmentLine(diagnostic);
        assert parsedDiag != null && parsedDiag.contains("未启用（仅诊断）")
                && parsedDiag.contains("0.92") && parsedDiag.contains("18 帧") && parsedDiag.contains("ISO") : parsedDiag;

        String night = "N7_DIS_NEON {\"qualityMode\":\"nightDiagnostic\",\"motionWeighting\":{\"version\":1,"
                + "\"mode\":\"nightDiagnostic\",\"noise\":\"ISO\",\"eligibleAux\":19,"
                + "\"minPrior\":0.8,\"meanPrior\":0.95}}";
        assert MotionWeightingStatus.parseAlignmentLine(night) == null;

        String bypass = "N7_DIS_NEON {\"motionWeighting\":{\"version\":1,\"mode\":\"uncertainAnchor\","
                + "\"noise\":\"NEIF\",\"eligibleAux\":19,\"minPrior\":0.7,\"meanPrior\":0.9}}";
        String parsedBypass = MotionWeightingStatus.parseAlignmentLine(bypass);
        assert parsedBypass != null && parsedBypass.contains("参考帧不稳定") : parsedBypass;

        assert MotionWeightingStatus.parseAlignmentLine("normal stage line") == null;
        assert MotionWeightingStatus.parseAlignmentLine("N7_DIS_NEON {\"motionWeighting\":broken") == null;
        System.out.println("MotionWeightingStatusTest OK");
    }
}
