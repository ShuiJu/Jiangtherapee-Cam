package com.prismraw.camera;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.channels.FileChannel;
import java.util.Arrays;

/** Estimates sensor noise in sparse, registered patches of the normalized RAW planes. */
final class N7TemporalNoise {
    static final String PREFERENCE = "n7TemporalNoise";
    private static final int NX = 12, NY = 9, TILES = NX * NY;
    private static final int SIDE = 12, RAW_SIDE = 4 * SIDE, PIXELS = 4 * SIDE * SIDE;
    private static final int PILOT = SIDE * SIDE / 2, BINS = 9;

    static final class Phase {
        double shot, read, row;
        int tiles, dark, bright;
    }

    static final class Estimate {
        final Phase[] phases = {new Phase(), new Phase(), new Phase(), new Phase()};
        int alignedFrames;
    }

    static Estimate estimate(File directory, int width, int height, int frames, double span,
                             float[] profile) throws IOException {
        Estimate result = new Estimate();
        if (frames < 5 || width < NX * RAW_SIDE || height < NY * RAW_SIDE || !(span > 0)) return result;
        int gw = (width + 15) / 16, gh = (height + 15) / 16;
        int gridBytes = gw * gh * 2 * Float.BYTES;
        int[] accepted = new int[frames];
        try (FileInputStream alignment = new FileInputStream(new File(directory, "n7-classic.bin"))) {
            FileChannel channel = alignment.getChannel();
            ByteBuffer motion = map(channel, frames + (long) frames * gridBytes);
            if (motion.get(0) != 1) throw new IOException("Invalid Classic reference frame");
            for (int f = 0; f < frames; f++) {
                byte flag = motion.get(f);
                if (flag == 1) accepted[result.alignedFrames++] = f;
                else if (flag != 0) throw new IOException("Invalid Classic frame flag");
            }
            if (result.alignedFrames < 5) return result;
            float[][] samples = new float[result.alignedFrames][TILES * PIXELS];
            double[][] weights = new double[result.alignedFrames][TILES];
            for (int f = 0; f < result.alignedFrames; f++) {
                readFrame(directory, accepted[f], width, height, motion, frames + accepted[f] * gridBytes,
                    gw, gh, samples[f], weights[f]);
            }
            for (int p = 0; p < 4; p++) {
                int count = result.alignedFrames;
                double[] values = new double[count];
                for (int f = 0; f < count; f++) values[f] = profile[8 * accepted[f] + p];
                double vendorShot = quantile(values, count, .5) * span;
                result.phases[p] = estimatePhase(samples, weights, p, span, vendorShot);
            }
        }
        return result;
    }

    private static ByteBuffer map(FileChannel channel, long bytes) throws IOException {
        if (channel.size() != bytes || bytes > Integer.MAX_VALUE) throw new IOException("Invalid RAW or alignment size");
        return channel.map(FileChannel.MapMode.READ_ONLY, 0, bytes).order(ByteOrder.LITTLE_ENDIAN);
    }

    private static double flow(ByteBuffer motion, int base, int gw, int gh, double x, double y, int axis) {
        double gx = Math.max(0, Math.min(gw - 1, (x - 7.5) / 16));
        double gy = Math.max(0, Math.min(gh - 1, (y - 7.5) / 16));
        int left = (int) gx, top = (int) gy;
        int right = Math.min(left + 1, gw - 1), bottom = Math.min(top + 1, gh - 1);
        double fx = gx - left, fy = gy - top;
        double a = (1 - fx) * motion.getFloat(base + 8 * (top * gw + left) + axis)
            + fx * motion.getFloat(base + 8 * (top * gw + right) + axis);
        double b = (1 - fx) * motion.getFloat(base + 8 * (bottom * gw + left) + axis)
            + fx * motion.getFloat(base + 8 * (bottom * gw + right) + axis);
        return (1 - fy) * a + fy * b;
    }

    private static boolean translationFits(ByteBuffer motion, int base, int gw, int gh, int x, int y,
                                           double dx, double dy) {
        for (int j = 0; j <= RAW_SIDE; j += RAW_SIDE / 4) for (int i = 0; i <= RAW_SIDE; i += RAW_SIDE / 4) {
            double u = flow(motion, base, gw, gh, x + i, y + j, 0) - dx;
            double v = flow(motion, base, gw, gh, x + i, y + j, Float.BYTES) - dy;
            if (!(u * u + v * v <= .25 * .25)) return false;
        }
        return true;
    }

    private static float pixel(ByteBuffer pixels, ByteBuffer clip, int offset, double weight) {
        if (weight == 0) return 0;
        return clip.get(offset) == 0 ? (float) (weight * pixels.getFloat(offset * Float.BYTES)) : Float.NaN;
    }

    private static void readFrame(File directory, int frame, int width, int height, ByteBuffer motion,
                                  int motionBase, int gw, int gh, float[] samples, double[] weights) throws IOException {
        try (FileInputStream raw = new FileInputStream(new File(directory, frame + ".f32"));
             FileInputStream clip = new FileInputStream(new File(directory, frame + ".u8"))) {
            long sites = (long) width * height;
            ByteBuffer pixels = map(raw.getChannel(), sites * Float.BYTES);
            ByteBuffer censor = map(clip.getChannel(), sites);
            Arrays.fill(samples, Float.NaN);
            for (int j = 0; j < NY; j++) for (int i = 0; i < NX; i++) {
                int x = origin(i, NX, width, (i + j) % 3 - 1);
                int y = origin(j, NY, height, j % 3 - 1);
                double dx = flow(motion, motionBase, gw, gh, x + RAW_SIDE / 2, y + RAW_SIDE / 2, 0);
                double dy = flow(motion, motionBase, gw, gh, x + RAW_SIDE / 2, y + RAW_SIDE / 2, Float.BYTES);
                // A uniform subpixel translation keeps the interpolation weights constant across the patch.
                if (!translationFits(motion, motionBase, gw, gh, x, y, dx, dy)) continue;
                int ix = (int) Math.floor(dx / 2), iy = (int) Math.floor(dy / 2);
                int sx = x + 2 * ix, sy = y + 2 * iy;
                if (sx < 0 || sy < 0 || sx > width - RAW_SIDE || sy > height - RAW_SIDE) continue;
                double fx = dx / 2 - ix, fy = dy / 2 - iy;
                double a = (1 - fx) * (1 - fy), b = fx * (1 - fy), c = (1 - fx) * fy, d = fx * fy;
                int tile = j * NX + i, base = tile * PIXELS;
                weights[tile] = a * a + b * b + c * c + d * d;
                // Four RAW sites between centers keep same-phase interpolation supports disjoint.
                for (int yy = 0; yy < SIDE; yy++) for (int xx = 0; xx < SIDE; xx++) {
                    int point = (sy + 4 * yy) * width + sx + 4 * xx;
                    for (int p = 0; p < 4; p++) {
                        int index = point + (p / 2) * width + p % 2;
                        samples[base++] = pixel(pixels, censor, index, a) + pixel(pixels, censor, index + 2, b)
                            + pixel(pixels, censor, index + 2 * width, c) + pixel(pixels, censor, index + 2 * width + 2, d);
                    }
                }
            }
        }
    }

    private static int origin(int index, int count, int extent, int jitter) {
        int center = (int) ((index + .5) * extent / count) + 4 * jitter;
        return Math.max(0, Math.min(extent - RAW_SIDE, center - RAW_SIDE / 2)) & ~1;
    }

    private static final class Tile {
        final double[][] pilot, fit, coarse;
        final double[] means, weights;
        final boolean[] valid;
        double level, detail, texture, pilotNoise;

        Tile(int frames) {
            pilot = new double[frames][PILOT];
            fit = new double[frames][PILOT];
            coarse = new double[frames][BINS];
            means = new double[frames];
            weights = new double[frames];
            valid = new boolean[frames];
        }

        boolean load(float[][] raw, double[][] support, int tile, int phase, double span) {
            int good = 0;
            double mean = 0;
            for (int f = 0; f < raw.length; f++) {
                double sum = 0;
                boolean finite = true;
                Arrays.fill(coarse[f], 0);
                for (int y = 0; y < SIDE; y++) for (int x = 0; x < SIDE; x++) {
                    int index = tile * PIXELS + 4 * (y * SIDE + x) + phase;
                    double value = raw[f][index] * span;
                    finite &= Double.isFinite(value);
                    int k = y * (SIDE / 2) + x / 2;
                    if ((x + y) % 2 == 0) {
                        pilot[f][k] = value;
                        coarse[f][y / 4 * 3 + x / 4] += value / 8;
                        sum += value;
                    } else {
                        fit[f][k] = value;
                    }
                }
                valid[f] = finite;
                weights[f] = support[f][tile];
                if (finite) {
                    means[f] = sum / PILOT;
                    mean += means[f];
                    good++;
                }
            }
            if (good * 4 < raw.length * 3) return false;
            level = Math.max(0, mean / good);
            double sum = 0, sq = 0;
            for (int k = 0; k < PILOT; k++) {
                double avg = 0;
                for (int f = 0; f < raw.length; f++) if (valid[f]) avg += pilot[f][k] - means[f];
                sq += (avg / good) * (avg / good);
            }
            detail = sq / (PILOT - 1);
            double[] bin = new double[raw.length];
            sq = 0;
            for (int k = 0; k < BINS; k++) {
                int n = 0;
                for (int f = 0; f < raw.length; f++) if (valid[f]) bin[n++] = coarse[f][k];
                double v = quantile(bin, n, .5);
                sum += v;
                sq += v * v;
            }
            texture = Math.sqrt(Math.max(0, (sq - sum * sum / BINS) / (BINS - 1)));
            int pairs = 0;
            for (int f = 1; f < raw.length; f++) if (valid[f - 1] && valid[f]) {
                bin[pairs++] = pairVariance(pilot[f - 1], pilot[f], null) / varianceScale(f - 1, f);
            }
            if (pairs < 2) return false;
            pilotNoise = quantile(bin, pairs, .5);
            return true;
        }

        double varianceScale(int a, int b) { return .5 * (weights[a] + weights[b]); }

        boolean stablePair(int a, int b, double nominal) {
            if (!valid[a] || !valid[b]) return false;
            double mean = means[a] - means[b];
            double variance = 0;
            for (int k = 0; k < BINS; k++) {
                double d = coarse[a][k] - coarse[b][k] - mean;
                variance += d * d;
            }
            return mean * mean <= 2.2 * 2.2 * nominal / 4
                && variance / (BINS - 1) <= 1.85 * 1.85 * nominal / 4;
        }
    }

    private static Phase estimatePhase(float[][] raw, double[][] support, int phase, double span, double shot) {
        int frames = raw.length;
        Phase result = new Phase();
        Tile tile = new Tile(frames);
        double[] pilotFloors = new double[TILES];
        int pilots = 0;
        for (int t = 0; t < TILES; t++) {
            if (tile.load(raw, support, t, phase, span) && tile.level < Math.max(2, span * .007)) {
                pilotFloors[pilots++] = Math.max(0, tile.pilotNoise - shot * tile.level);
            }
        }
        // Screen the fit samples using the independent pilot samples from this burst.
        double screenRead = quantile(pilotFloors, pilots, .25);
        double darkMax = Math.max(2, Math.min(span * .007, .35 * screenRead / shot));
        double[] levels = new double[TILES], variances = new double[TILES], rows = new double[TILES];
        double[] dark = new double[TILES], darkEven = new double[TILES], darkOdd = new double[TILES];
        int nd = 0, ne = 0, no = 0;
        double[] row = new double[1];
        for (int t = 0; t < TILES; t++) {
            if (!tile.load(raw, support, t, phase, span)) continue;
            double nominal = 1.3 * (Math.max(.25, screenRead) + shot * tile.level);
            if (tile.texture >= 1.4 * Math.sqrt(nominal / 8) + .85
                || tile.detail >= nominal / frames + .14 * nominal + 1.6) continue;
            double v = 0, r = 0, level = 0;
            int pairs = 0, adjacent = 0;
            for (int lag = 1; lag <= 2; lag++) for (int a = 0; a + lag < frames; a++) {
                int b = a + lag;
                if (!tile.stablePair(a, b, nominal)) continue;
                double varianceScale = tile.varianceScale(a, b);
                v += pairVariance(tile.fit[a], tile.fit[b], row) / varianceScale;
                r += row[0] / varianceScale;
                level += (tile.means[a] + tile.means[b]) * .5;
                pairs++;
                if (lag == 1) adjacent++;
            }
            if (adjacent < Math.max(2, (frames - 1) / 3) || pairs < frames / 2) continue;
            int n = result.tiles++;
            levels[n] = Math.max(0, level / pairs);
            variances[n] = v / pairs;
            rows[n] = r / pairs - variances[n] / (SIDE / 2);
            if (levels[n] <= darkMax) {
                double floor = variances[n] - shot * levels[n];
                dark[nd++] = floor;
                if ((t + t / NX) % 2 == 0) darkEven[ne++] = floor;
                else darkOdd[no++] = floor;
            }
        }
        result.dark = nd;
        result.row = Math.max(0, quantile(rows, result.tiles, .5)) / (span * span);
        if (nd < 8 || ne < 3 || no < 3) return result;
        double floor = quantile(dark, nd, .5);
        double lower = quantile(dark, nd, .25), upper = quantile(dark, nd, .75);
        if (!(floor > 0) || lower < floor * .6 || upper > floor * 1.55
            || !agree(quantile(darkEven, ne, .5), quantile(darkOdd, no, .5), .28)) return result;
        result.read = floor / (span * span);

        double[] mid = new double[TILES], high = new double[TILES];
        int nm = 0, nh = 0;
        double midMin = span * .045, highMin = span * .15;
        for (int t = 0; t < result.tiles; t++) {
            double x = levels[t];
            if (x < midMin || x < 1.5 * floor / shot) continue;
            double slope = (variances[t] - floor) / x;
            if (x < highMin) mid[nm++] = slope;
            else high[nh++] = slope;
        }
        result.bright = nm + nh;
        if (nm >= 6 && nh >= 6) {
            double a = quantile(mid, nm, .5), b = quantile(high, nh, .5);
            if (a > 0 && b > 0 && agree(a, b, .25)
                && agree(quantile(mid, nm, .25), quantile(mid, nm, .75), .45)
                && agree(quantile(high, nh, .25), quantile(high, nh, .75), .45)) {
                double estimate = (a + b) * .5;
                // Refit the intercept with the new slope only when the dark support still agrees.
                int count = 0;
                for (int t = 0; t < result.tiles; t++) if (levels[t] <= darkMax) {
                    dark[count++] = variances[t] - estimate * levels[t];
                }
                double newFloor = quantile(dark, count, .5);
                if (newFloor > 0 && agree(floor, newFloor, .25)) {
                    result.shot = estimate / span;
                    result.read = newFloor / (span * span);
                }
            }
        }
        return result;
    }

    private static double pairVariance(double[] first, double[] second, double[] rowEnergy) {
        int columns = SIDE / 2;
        double residual = 0, rowSq = 0, rowSum = 0;
        for (int y = 0; y < SIDE; y++) {
            double sum = 0, sq = 0;
            for (int x = 0; x < columns; x++) {
                int k = y * columns + x;
                double d = first[k] - second[k];
                sum += d;
                sq += d * d;
            }
            residual += sq - sum * sum / columns;
            double mean = sum / columns;
            rowSum += mean;
            rowSq += mean * mean;
        }
        if (rowEnergy != null) rowEnergy[0] = .5 * (rowSq - rowSum * rowSum / SIDE) / (SIDE - 1);
        return .5 * residual / (SIDE * (columns - 1));
    }

    private static boolean agree(double a, double b, double tolerance) {
        return Math.abs(a - b) <= tolerance * .5 * (Math.abs(a) + Math.abs(b));
    }

    private static double quantile(double[] values, int length, double q) {
        if (length == 0) return 0;
        Arrays.sort(values, 0, length);
        double i = q * (length - 1);
        int low = (int) i;
        return values[low] + (i - low) * (values[Math.min(low + 1, length - 1)] - values[low]);
    }

    private N7TemporalNoise() {}
}
