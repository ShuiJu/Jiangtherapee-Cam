"""Host-only shot/read calibration audit. Run python -B tools/n7/noise_calibration.py."""
import contextlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "mobile-jsr-sf"), str(ROOT / "tools")]
from n7_align import measure_noise, write_alignment
from validate_dev import find_jdk


WIDTH, HEIGHT, FRAMES = 768, 576, 9
LEVELS = (-.25, 0., .0005, .001, .055, .09, .125, .18, .30, .50, .75, 1.25)


def iso_prior(iso):
    """NightJob.writeNoise in normalized linear RAW variance units."""
    fullwell = 43900. * 50 / iso
    read = 20. * .25**min(1., max(0., np.log2(iso/50.) / 5))
    return 1/fullwell, float((read/fullwell)**2)


def simulate(job, seed, shot, read, levels=LEVELS):
    rng = np.random.default_rng(seed)
    signal = np.broadcast_to(np.repeat(levels, WIDTH // len(levels)), (HEIGHT, WIDTH))
    counts = np.zeros(3, dtype=np.int64)
    for f in range(FRAMES):
        # A negative normalized sample is valid down to the digital floor.
        raw = shot * rng.poisson(signal.clip(min=0) / shot) + signal.clip(max=0)
        raw += rng.normal(0, np.sqrt(read), signal.shape)
        kinds = np.where(raw >= 1, 1, np.where(raw <= -1/15, 2, 0)).astype("u1")
        counts += np.bincount(kinds.ravel(), minlength=3)
        raw.clip(-1/15, 1).astype("<f4").tofile(job/f"{f}.f32")
        kinds.tofile(job/f"{f}.u8")
    accepted = np.ones(FRAMES, dtype="u1")
    flow = np.zeros((FRAMES, HEIGHT//16, WIDTH//16, 2), dtype="<f4")
    write_alignment(job, accepted, flow)
    return accepted, flow, counts.tolist()


def compare(method, phases, expected):
    """Report fits only where supplied. An unavailable coefficient stays unknown."""
    def median(key):
        values = [p[key] for p in phases if (p.get(key) or 0) > 0]
        return float(np.median(values)) if values else None
    shot, read = median("shot"), median("readVariance")
    samples = []
    for level in (0., .18):
        target = expected[0]*level + expected[1]
        variance = read
        if level > 0:
            variance = None if shot is None or read is None else shot*level + read
        error = None if variance is None else variance - target
        samples.append(dict(level=level, expected=target, estimate=variance, error=error,
                            relativeError=None if error is None else error/target))
    return dict(method=method, shot=shot, readVariance=read, samples=samples, phases=phases)


def evaluate(cases=((100, 1., 1.), (800, 1., 1.), (800, 1.4, 1.8)), seed=113):
    """Cases are (nominal ISO, actual shot slope multiplier, actual read variance multiplier)."""
    with contextlib.redirect_stdout(sys.stderr):
        jdk = find_jdk(None)
    with tempfile.TemporaryDirectory() as folder:
        job = Path(folder)
        subprocess.run([jdk/"javac", "-d", job, ROOT/"app/src/com/prismraw/camera/N7TemporalNoise.java",
                        Path(__file__).with_name("TemporalNoiseProbe.java")], check=True)
        reports = []
        for iso, gain, read_scale in cases:
            prior = iso_prior(iso)
            truth = prior[0]*gain, prior[1]*read_scale
            accepted, flow, counts = simulate(job, seed, *truth)
            output = subprocess.check_output([jdk/"java", "-cp", job, "com.prismraw.camera.TemporalNoiseProbe",
                                              job, *map(str, (WIDTH, HEIGHT, FRAMES, *prior))], text=True)
            temporal = []
            for line in output.splitlines():
                a, b, tiles, dark, bright = line.split()
                temporal.append(dict(shot=float(a) or None, readVariance=float(b) or None,
                                     tiles=int(tiles), dark=int(dark), bright=int(bright)))
            neif = measure_noise(job, WIDTH, HEIGHT, accepted, flow)["phases"]
            methods = [compare("ISO", [dict(shot=prior[0], readVariance=prior[1])], truth),
                       compare("TEMPORAL", temporal, truth), compare("NEIF", neif, truth)]
            reports.append(dict(seed=seed, iso=iso, gain=gain, readScale=read_scale,
                                frames=FRAMES, width=WIDTH, height=HEIGHT, levels=LEVELS,
                                shot=truth[0], readVariance=truth[1],
                                valid=counts[0], white=counts[1], floor=counts[2], methods=methods))
        return reports


if __name__ == "__main__":
    print(json.dumps(evaluate(), allow_nan=False, indent=2))
