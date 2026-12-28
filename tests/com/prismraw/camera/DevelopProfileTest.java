package com.prismraw.camera;

public final class DevelopProfileTest {
    public static void main(String[] args) {
        assert "vivid".equals(DevelopProfile.select());
        assert "vivid".equals(DevelopProfile.select(null, "", "  "));
        String captured = DevelopProfile.select("classic");
        String opened = DevelopProfile.select(null, "", captured);
        assert "classic".equals(opened);
        String recipe = DevelopProfile.select("custom/夜", opened);
        String completed = DevelopProfile.select(recipe, captured);
        assert "custom/夜".equals(DevelopProfile.select(null, null, completed));
        assert "restored".equals(DevelopProfile.select("restored", recipe, captured));
        System.out.println("DevelopProfileTest passed");
    }
}
