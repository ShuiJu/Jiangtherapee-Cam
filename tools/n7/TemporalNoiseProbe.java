package com.prismraw.camera;

import java.io.File;
import java.util.Arrays;

/** Host bridge for noise_calibration.py. Run the camera estimator on the same files as NEIF. */
public final class TemporalNoiseProbe {
    public static void main(String[] args) throws Exception {
        int frames = Integer.parseInt(args[3]);
        float[] profile = new float[8 * frames];
        for (int f = 0; f < frames; f++) {
            Arrays.fill(profile, f*8, f*8+4, Float.parseFloat(args[4]));
            Arrays.fill(profile, f*8+4, f*8+8, Float.parseFloat(args[5]));
        }
        N7TemporalNoise.Estimate estimate = N7TemporalNoise.estimate(new File(args[0]),
                Integer.parseInt(args[1]), Integer.parseInt(args[2]), frames, 15359., profile);
        if (estimate.alignedFrames != frames) throw new AssertionError("Missing aligned frames");
        for (N7TemporalNoise.Phase p : estimate.phases) {
            System.out.println(p.shot + " " + p.read + " " + p.tiles + " " + p.dark + " " + p.bright);
        }
    }
}
