"""Measure the ordinary-sized Bayer payload hypothesis in a Probe capture.

This diagnostic accepts only complete, positive samples with zero fill outside
the payload. A mismatch requires inspection, never automatic DNG conversion.
"""
import argparse
import json
from pathlib import Path
import re

import numpy as np


def unpack(rows, width, fmt):
    if fmt == 32:
        return rows[:, :2 * width].view("<u2")
    # Android RAW10 packs the low two bits of pixel 0 at bits 1:0 of byte 4.
    groups = rows[:, :width * 5 // 4].reshape(len(rows), width // 4, 5)
    out = np.empty((*groups.shape[:2], 4), dtype=np.uint16)
    for i in range(4):
        out[:, :, i] = groups[:, :, i].astype(np.uint16) * 4 + ((groups[:, :, 4] >> (i * 2)) & 3)
    return out.reshape(len(rows), width)


def payload(folder, index=0):
    static = (folder / "static").read_text(encoding="utf-8")
    result = (folder / f"result{index}").read_text(encoding="utf-8")
    tags = dict(line.split("=", 1) for line in (static + "\n" + result).splitlines() if "=" in line)
    header = dict(re.findall(r"(\w+)=(\d+)", result.splitlines()[0]))
    w, h, fmt, stride, px, size = (int(header[k]) for k in ("width", "height", "fmt", "stride", "pixel", "bytes"))
    if (fmt, px) not in ((32, 2), (37, 0)) or min(w, h) <= 0 or w % 4 or h % 4:
        raise ValueError("unsupported RAW geometry")
    path = folder / f"frame{index}"
    if not (path.stat().st_size == size == stride * h <= 150_000_000 and stride <= 20_000):
        raise ValueError("incomplete plane or size limit")
    unit, group = (2, 1) if fmt == 32 else (5, 4)
    if stride < w // group * unit:
        raise ValueError("short declared row")
    width, height = map(int, tags["android.sensor.info.pixelArraySize"].split("x"))
    mode = int(tags["android.sensor.pixelMode"])
    if mode != int(tags["request.android.sensor.pixelMode"]) or mode not in (0, 1):
        raise ValueError("pixel mode mismatch")
    if mode and (tags["android.sensor.info.pixelArraySizeMaximumResolution"] != f"{w}x{h}"
                 or tags["android.sensor.info.binningFactor"] != "2x2"
                 or tags["android.sensor.rawBinningFactorUsed"] != "true"):
        raise ValueError("not the measured maximum-resolution case")
    if (min(width, height) <= 4 or width % 4 or height % 4
            or (width * (1 + mode), height * (1 + mode)) != (w, h)):
        raise ValueError("unexpected ordinary geometry")

    data = np.memmap(path, mode="r", dtype=np.uint8)
    row_bytes = width // group * unit
    pitch = stride
    if mode:
        # Locate the final packing group without allocating a full-plane mask.
        end = size
        while end and not data[max(0, end - 65536):end].any():
            end = max(0, end - 65536)
        if not end:
            raise ValueError("empty plane")
        last = max(0, end - 65536) + int(np.flatnonzero(data[max(0, end - 65536):end])[-1])
        pitch, remainder = divmod((last // unit + 1) * unit - row_bytes, height - 1)
        if remainder or not row_bytes <= pitch <= stride or pitch % unit or pitch * height > size:
            raise ValueError("end of data inconsistent with ordinary rows")
    rows = data[:pitch * height].reshape(height, pitch)
    if rows[:, row_bytes:].any() or data[pitch * height:].any():
        raise ValueError("nonzero outside ordinary rows")
    levels = [float(x) for x in tags["android.sensor.dynamicBlackLevel"].split()]
    white = int(tags["android.sensor.dynamicWhiteLevel"])
    if len(levels) != 4 or not all(0 < v < white <= 1023 for v in levels):
        raise ValueError("unexpected signal levels")
    info = dict(folder=str(folder), index=index, format=fmt, declared=[w, h, stride], mode=mode,
                ordinary=[width, height, pitch], padding_per_row=pitch - row_bytes,
                zero_tail=size - pitch * height, cfa=int(tags["android.sensor.info.colorFilterArrangement"]),
                black=levels, white=white)
    return info, rows


def analyze(folder, index=0):
    info, rows = payload(folder, index)
    w, h, _ = info["ordinary"]
    phase = np.zeros((4, 4))
    energy = np.zeros(2)
    diff = np.zeros((2, 3))
    lo, hi = info["white"], 0
    lags = np.array([1, 2, 4])
    for y in range(0, h, 128):
        n = min(h - y, 128)
        tile = unpack(rows[y:y+n+4], w, info["format"]).astype(np.float32)
        a = tile[:n]
        lo, hi = min(lo, int(a.min())), max(hi, int(a.max()))
        if lo == 0 or hi > info["white"]:
            raise ValueError("unexpected code in ordinary payload")
        phase += a.reshape(n // 4, 4, w // 4, 4).sum((0, 2), dtype=np.float64)
        for i, k in enumerate((2, 4)):
            blocks = a.reshape(n // k, k, w // k, k)
            energy[i] += blocks.var((1, 3)).sum(dtype=np.float64) * k * k
        for i, k in enumerate(lags):
            diff[0, i] += np.abs(a[:, k:] - a[:, :-k]).sum(dtype=np.float64)
            m = min(n, len(tile) - k)
            diff[1, i] += np.abs(a[:m] - tile[k:k+m]).sum(dtype=np.float64)
    diff[0] /= h * (w - lags)
    diff[1] /= w * (h - lags)
    phase *= 16 / (w * h)
    spectrum = np.abs(np.fft.fft2(phase)) / 16
    info.update(code_range=[lo, hi], phase4=phase.round(3).tolist(),
                mae_xy_lags124=diff.round(3).tolist(),
                block_rms24=np.sqrt(energy / (w * h)).round(3).tolist(),
                checkerboard=round(float(spectrum[2, 2]), 3),
                peak_period4=round(float(max(spectrum[1::2].max(), spectrum[:, 1::2].max())), 3))
    return info


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folders", nargs="+", type=Path)
    parser.add_argument("--index", type=int, choices=range(4), default=0)
    args = parser.parse_args()
    for folder in args.folders:
        print(json.dumps(analyze(folder, args.index)))
