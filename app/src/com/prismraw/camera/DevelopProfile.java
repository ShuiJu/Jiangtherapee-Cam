package com.prismraw.camera;

/** Preserve profile identifiers even when this build has no matching renderer. */
final class DevelopProfile {
    static String select(String... candidates) {
        for (String candidate : candidates)
            if (candidate != null && !candidate.trim().isEmpty()) return candidate;
        return "vivid";
    }

    private DevelopProfile() {}
}
