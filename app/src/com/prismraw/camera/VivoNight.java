package com.prismraw.camera;

import android.content.Context;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CaptureResult;
import android.util.Log;
import android.util.Range;

import java.io.BufferedReader;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.concurrent.TimeUnit;

/** PD2547MA CPU RAWNR for the same-exposure night burst. */
final class VivoNight {
    static final int FRAME_COUNT = 8;
    static final int INPUT_PEDESTAL = 1024;
    private static final String RUNNER = "libJCamRawNrRunner.so";
    private static final String DEPENDENCY = "libvivo.vas.dependency.so";

    private VivoNight() {}

    static boolean available(Context context) {
        File lib = new File(context.getApplicationInfo().nativeLibraryDir);
        return new File(lib, RUNNER).canExecute() && new File(lib, DEPENDENCY).isFile()
                && new File(lib, "libvivo_raw_nr.so").isFile()
                && new File(lib, "libvivo_raw_nr_cpu.so").isFile();
    }

    static int bayerFlip(String cfa) throws IOException {
        switch (cfa) {
            case "RGGB": return 0;
            case "GRBG": return 1;
            case "GBRG": return 2;
            case "BGGR": return 3;
            default: throw new IOException("夜景需要标准 Bayer RAW");
        }
    }

    static void merge(Context context, VivoHdrBurst burst, VivoHdrBurst.Inputs inputs) throws Exception {
        if (inputs.files.length != FRAME_COUNT || inputs.counts.length != 1)
            throw new IOException("夜景需要完整的 8 帧同曝光 RAW");
        int flip = bayerFlip(inputs.cfa);
        Range<Integer> isoRange = burst.characteristics.get(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE);
        if (isoRange == null || isoRange.getLower() <= 0) throw new IOException("缺少夜景传感器 ISO 范围");
        int baseIso = isoRange.getLower();
        Integer analogLimit = burst.characteristics.get(CameraCharacteristics.SENSOR_MAX_ANALOG_SENSITIVITY);
        int maxAnalogIso = analogLimit == null ? isoRange.getUpper() : isoRange.clamp(analogLimit);
        File lib = new File(context.getApplicationInfo().nativeLibraryDir);
        File output = new File(burst.job, "merged.u16");
        float[] wb = inputs.whiteBalance;
        ArrayList<String> args = new ArrayList<>(Arrays.asList(new File(lib, RUNNER).getPath(),
                Integer.toString(inputs.width), Integer.toString(inputs.height), "0", Integer.toString(FRAME_COUNT),
                output.getPath(), "1", Float.toString(wb[0]), Float.toString(wb[1]), Float.toString(wb[2])));
        // prepare() places the sharpest frame first and keeps its capture metadata.
        for (int i = 0; i < inputs.files.length; i++) {
            int index = inputs.modelFrameIndices[i];
            CaptureResult result = burst.results[index];
            int iso = result.get(CaptureResult.SENSOR_SENSITIVITY);
            long ns = result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
            int analogIso = Math.min(iso, maxAnalogIso);
            args.addAll(Arrays.asList(inputs.files[i].getPath(), Integer.toString(Math.max(0, inputs.clarity[index])),
                    Float.toString((float) analogIso / baseIso), Float.toString((float) iso / analogIso),
                    Float.toString(ns / 1_000_000f)));
        }
        File log = new File(burst.job, "rawnr.log");
        ProcessBuilder command = new ProcessBuilder(args).directory(lib).redirectErrorStream(true).redirectOutput(log);
        command.environment().put("LD_LIBRARY_PATH", lib.getPath());
        command.environment().put("LD_PRELOAD", new File(lib, DEPENDENCY).getPath());
        command.environment().put("JCAM_RAWNR_BAYER_FLIP", Integer.toString(flip));
        Process process = command.start();
        try {
            if (!process.waitFor(30, TimeUnit.SECONDS)) throw new IOException("夜景 RAWNR 处理超时");
            try (BufferedReader reader = Files.newBufferedReader(log.toPath())) {
                for (String line; (line = reader.readLine()) != null; ) {
                    if (line.startsWith("JCam RAWNR") || line.startsWith("RAWNR loader"))
                        Log.i("JCamVivoNight", line);
                }
            } catch (IOException error) {
                Log.w("JCamVivoNight", "Cannot read RAWNR diagnostics", error);
            }
            if (process.exitValue() != 0 || output.length() != 2L * inputs.width * inputs.height)
                throw new IOException("夜景 RAWNR 输出无效（" + process.exitValue() + "）");
        } finally {
            if (process.isAlive()) {
                process.destroyForcibly();
                try { process.waitFor(); }
                catch (InterruptedException interrupted) { Thread.currentThread().interrupt(); }
            }
        }
    }
}
