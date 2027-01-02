package com.prismraw.camera;

/** The selected multi-frame mode always owns the press, even while disarmed. */
final class CaptureUiPolicy {
    static final int NANO=10, NIGHT=11, NANO_HDR=12;
    static boolean nano(int mode) { return mode==NANO || mode==NANO_HDR; }
    static boolean burst(int mode) { return nano(mode) || mode==NIGHT; }
    static String name(int mode) { return mode==NANO_HDR ? "Nano HDR" : mode==NANO ? "Nano" : "Night"; }

    static boolean autoArm(int mode,int startedMode,boolean resumed,boolean saved,boolean cameraReady,
                           boolean n7Installed,boolean planOk,String streamProblem) {
        return saved && resumed && mode==startedMode && burst(mode) && cameraReady &&
                n7Installed && planOk && streamProblem==null;
    }

    static boolean shutterReady(boolean burst,boolean burstReady,boolean enabled,
                                boolean cameraReady,boolean captureBusy,boolean flashBusy) {
        return enabled && cameraReady && !captureBusy && !flashBusy && (!burst || burstReady);
    }

    static int shutterColor(boolean ready) { return ready ? 0xffffffff : 0xff4e5056; }

    // Both IDLE and ARMED can shoot. Arming is committed only after the final click checks.
    static String refusal(int mode,boolean session,boolean prepared,boolean busy,String issue) {
        if (!burst(mode)) return null;
        String name=name(mode);
        if (busy) return name+" 正在处理，请稍后再试";
        if (issue!=null) return issue;
        if (!session || !prepared) return name+" 尚未就绪，请稍后再试";
        return null;
    }

    static boolean zslAllowed(boolean smooth,boolean fast,boolean fastRaw) {
        return !smooth && (!fast || fastRaw);
    }

    static boolean warning(String message) {
        if (message==null || message.isEmpty()) return false;
        for (String word:WARNINGS) if (message.contains(word)) return true;
        return false;
    }

    private static final String[] WARNINGS={"失败","错误","异常","不支持","不可用","无法","未能","拒绝",
            "未完成","未保存","未命中","不足","超时","中断","请重试","请稍后再试","请等待","请先",
            "请关闭","请重新","不允许","权限被","已断开","已断连","已停用","镜头不可","相机忙",
            "过热","警告","受限","超出","不兼容","未就绪","缺少","不能","请检查","请切换","已满","请再按","没有开放","没有公开","未返回","需要相机权限","请在系统设置","当前没有可用"};
}
