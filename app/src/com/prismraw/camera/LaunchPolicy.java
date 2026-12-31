package com.prismraw.camera;

final class LaunchPolicy {
    static final String FEED = "https://y-g-jiang.github.io/jcam-update.json";
    static final String MIRROR = "https://raw.githubusercontent.com/y-g-jiang/y-g-jiang.github.io/main/jcam-update.json";
    static final String SUPPORT = "https://github.com/ShuiJu/Jiangtherapee-Cam";
    static boolean due(String previous,java.time.YearMonth current){
        if(previous==null||previous.isEmpty())return true;
        try{return java.time.YearMonth.parse(previous).isBefore(current);}catch(java.time.DateTimeException e){return true;}
    }

    private static int[] version(String value) {
        if (value == null || !value.matches("[0-9]{1,6}\\.[0-9]{1,6}(?:\\.[0-9]{1,6})?(-beta)?")) return null;
        String[] parts = value.replace("-beta","").concat(".0").split("\\.");
        return new int[]{Integer.parseInt(parts[0]),Integer.parseInt(parts[1]),Integer.parseInt(parts[2])};
    }

    static boolean update(String local, String remote) {
        int[] installed = version(local), release = version(remote);
        if (installed != null && release != null) {
            for (int i=0; i<3; i++) {
                if (release[i] > installed[i]) return true;
                if (release[i] < installed[i]) break;
            }
        }
        return false;
    }
}
