package com.prismraw.camera;

import java.util.Locale;

/** Pure-Java helper for Nano experimental motion-weighting preference and last-run diagnostics. */
final class MotionWeightingStatus {
    static final String PREF_ENABLED = "n7MotionWeighting";
    static final String PREF_LAST_SUMMARY = "n7MotionWeighting.last";

    private MotionWeightingStatus() {}

    static String toggleState(boolean enabled) {
        return enabled
                ? "当前状态：已开启（下次 Nano 连拍生效）"
                : "当前状态：已关闭（默认，仅记录诊断）";
    }

    static String formatLastRecord(String stored) {
        return stored == null || stored.isEmpty()
                ? "最近一次 Nano：暂无记录"
                : "最近一次 Nano：" + stored;
    }

    /** Parses a Nano N7_DIS_NEON diagnostic line into a concise Chinese status, or null if unrelated/Night. */
    static String parseAlignmentLine(String line) {
        if (line == null || !line.contains("N7_DIS_NEON")) return null;
        int key = line.indexOf("\"motionWeighting\"");
        if (key < 0) return null;
        int start = line.indexOf('{', key);
        if (start < 0) return null;
        int end = findObjectEnd(line, start);
        if (end < 0) return null;
        String block = line.substring(start + 1, end);
        String mode = stringField(block, "mode");
        if (mode == null || "nightDiagnostic".equals(mode)) return null;

        String noise = stringField(block, "noise");
        Integer aux = intField(block, "eligibleAux");
        Double minPrior = doubleField(block, "minPrior");
        Double meanPrior = doubleField(block, "meanPrior");

        switch (mode) {
            case "nanoPublished":
                return formatMetrics("已生效", meanPrior, minPrior, aux, noise);
            case "nanoDiagnostic":
                return formatMetrics("未启用（仅诊断）", meanPrior, minPrior, aux, noise);
            case "noNoise":
                return "已旁路（缺少噪声估计）";
            case "uncertainAnchor":
                return "已旁路（参考帧不稳定）";
            case "noAux":
                return "已旁路（无可用支援帧）";
            case "unavailable":
                return "本次不可用";
            default:
                return null;
        }
    }

    private static String formatMetrics(String head, Double mean, Double min, Integer aux, String noise) {
        StringBuilder out = new StringBuilder(head);
        if (mean != null && min != null) {
            out.append(String.format(Locale.US, " · 均权 %.2f / 最低 %.2f", mean, min));
        }
        if (aux != null) {
            out.append(" · ").append(aux).append(" 帧");
        }
        if (noise != null && !noise.isEmpty()) {
            out.append(" (").append(noise).append(')');
        }
        return out.toString();
    }

    private static int findObjectEnd(String s, int openBrace) {
        int depth = 0;
        boolean inString = false;
        boolean escape = false;
        for (int i = openBrace; i < s.length(); i++) {
            char ch = s.charAt(i);
            if (escape) { escape = false; continue; }
            if (ch == '\\' && inString) { escape = true; continue; }
            if (ch == '"') { inString = !inString; continue; }
            if (inString) continue;
            if (ch == '{') depth++;
            else if (ch == '}' && --depth == 0) return i;
        }
        return -1;
    }

    private static int valueStart(String block, String name) {
        String token = "\"" + name + "\"";
        int idx = block.indexOf(token);
        if (idx < 0) return -1;
        int colon = block.indexOf(':', idx + token.length());
        if (colon < 0) return -1;
        int pos = colon + 1;
        while (pos < block.length() && Character.isWhitespace(block.charAt(pos))) pos++;
        return pos < block.length() ? pos : -1;
    }

    private static String stringField(String block, String name) {
        int pos = valueStart(block, name);
        if (pos < 0 || block.charAt(pos) != '"') return null;
        int end = block.indexOf('"', pos + 1);
        return end > pos ? block.substring(pos + 1, end) : null;
    }

    private static Integer intField(String block, String name) {
        String raw = numberToken(block, name);
        if (raw == null) return null;
        try { return Integer.valueOf(raw); } catch (NumberFormatException ignored) { return null; }
    }

    private static Double doubleField(String block, String name) {
        String raw = numberToken(block, name);
        if (raw == null) return null;
        try {
            double v = Double.parseDouble(raw);
            return Double.isFinite(v) ? v : null;
        } catch (NumberFormatException ignored) {
            return null;
        }
    }

    private static String numberToken(String block, String name) {
        int pos = valueStart(block, name);
        if (pos < 0) return null;
        if (block.startsWith("null", pos)) return null;
        int end = pos;
        while (end < block.length()) {
            char ch = block.charAt(end);
            if ((ch >= '0' && ch <= '9') || ch == '-' || ch == '+' || ch == '.' || ch == 'e' || ch == 'E') end++;
            else break;
        }
        return end > pos ? block.substring(pos, end) : null;
    }
}
