package com.prismraw.camera;

import android.content.Context;
import java.io.IOException;

/** Applies only to the last inference backend, never to CPU capture or image processing. */
final class CpuFallback {
    static final String MESSAGE = "硬件加速不可用。请在偏好设置中开启“允许 CPU 回退”，或切换到单帧拍摄。";

    static boolean allowed(Context app) {
        return app.getSharedPreferences("preferences", 0).getBoolean("allowCpuFallback", false);
    }

    static void require(Context app) throws IOException {
        if (!allowed(app)) throw new IOException(MESSAGE);
    }
}
