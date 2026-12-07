# SPDX-License-Identifier: AGPL-3.0-or-later
# NEIF estimator by Yanhao Li, copyright (c) 2022.
# Adapted for JCam from NEIF estimate_noise_curve_v2 and matching.pyx
# https://github.com/li-yanhao/neif/tree/7f1ef569b86fdc69d59ff817df5a74ce01352028
"""NEIF noise curves on same-phase Bayer blocks registered by JSR Classic."""

from concurrent.futures import ThreadPoolExecutor
import numpy as np


SIDE = 8
BINS = 16
PATCH_BUDGET = 8192
PAIR_BUDGET = 6
FREQUENCY = np.add.outer(np.arange(SIDE), np.arange(SIDE))
LOW = FREQUENCY <= 9
HIGH = ~LOW
DCT = (np.sqrt(2 / SIDE) * np.cos(
    np.pi / SIDE * np.arange(SIDE)[:, None] * (np.arange(SIDE)[None, :] + .5)
)).astype(np.float32)
DCT[0] = 1 / np.sqrt(SIDE)
ADJACENT = (DCT[:, :-1] * DCT[:, 1:]).sum(axis=1)
OFFSETS = 2 * np.arange(SIDE + 1, dtype=np.int32)


def sample_motion(grid, x, y):
    gx = np.clip((x - 7.5) / 16, 0, grid.shape[1] - 1)
    gy = np.clip((y - 7.5) / 16, 0, grid.shape[0] - 1)
    left, top = gx.astype(np.intp), gy.astype(np.intp)
    right, bottom = np.minimum(left + 1, grid.shape[1] - 1), np.minimum(top + 1, grid.shape[0] - 1)
    fx, fy = (gx - left).astype(np.float32)[:, None], (gy - top).astype(np.float32)[:, None]
    return ((1 - fy) * ((1 - fx) * grid[top, left] + fx * grid[top, right])
            + fy * ((1 - fx) * grid[bottom, left] + fx * grid[bottom, right]))


def positions(width, height, budget):
    # NEIF's ring radius and search margin here define the same interior domain.
    xs = np.arange(16, width - 30, 2, dtype=np.int32)
    ys = np.arange(16, height - 30, 2, dtype=np.int32)
    if not xs.size or not ys.size:
        return np.empty(0, dtype=np.intp), np.empty(0, dtype=np.intp)
    if xs.size * ys.size > budget:
        nx = min(xs.size, max(1, int(np.sqrt(budget * xs.size / ys.size))))
        ny = min(ys.size, budget // nx)
        xs = xs[((np.arange(nx) + .5) * xs.size / nx).astype(np.intp)]
        ys = ys[((np.arange(ny) + .5) * ys.size / ny).astype(np.intp)]
    return np.tile(xs, ys.size), np.repeat(ys, xs.size)


def block_indices(x, y, width):
    cols = x[:, None, None] + OFFSETS[None, None, :]
    rows = y[:, None, None] + OFFSETS[None, :, None]
    return rows * width + cols


def moving_blocks(pixels, kinds, indexes, fx, fy):
    source = pixels[indexes]
    invalid = kinds[indexes]
    x, y = fx[:, None, None], fy[:, None, None]
    top = source[:, :-1, :-1] * (1-x) + source[:, :-1, 1:] * x
    bottom = source[:, 1:, :-1] * (1-x) + source[:, 1:, 1:] * x
    values = top * (1-y) + bottom * y
    valid = ~np.any(invalid[:, :-1, :-1], axis=(1, 2))
    valid &= (fx == 0) | ~np.any(invalid[:, :-1, -1], axis=1)
    valid &= (fy == 0) | ~np.any(invalid[:, -1, :-1], axis=1)
    valid &= (fx == 0) | (fy == 0) | (invalid[:, -1, -1] == 0)
    return values, valid


def noise_power(fx, fy):
    # DCT of adjacent bilinear samples has correlated noise. Use the finite
    # 8-sample basis autocorrelation to undo its attenuation per frequency.
    x = 1 - 2 * (fx * (1 - fx))[:, None] * (1 - ADJACENT)
    y = 1 - 2 * (fy * (1 - fy))[:, None] * (1 - ADJACENT)
    return 1 + y[:, :, None] * x[:, None, :]


def curve(reference, moving, fx, fy):
    """NEIF RAW-scale intensity bins, two DCT selections, and median variance."""
    per_bin = len(reference) // BINS
    first_count = int(per_bin * .03)  # v2 uses 3q at RAW scale.
    if first_count < 3:
        return np.empty((0, 2), dtype=np.float32)

    mean = (reference.mean(axis=(1, 2)) + moving.mean(axis=(1, 2))) * .5
    order = np.argsort(mean)[:BINS * per_bin].reshape(BINS, per_bin)
    difference = moving - reference
    dct = (DCT @ difference) @ DCT.T
    powers = dct * dct
    energy = powers[:, LOW].sum(axis=1)
    # Both NEIF selections use the same low-frequency score when geometry is
    # already fixed. Reuse it and the DCT instead of transforming twice.
    second_count = first_count // 3
    best = np.argpartition(energy[order], second_count - 1, axis=1)[:, :second_count]
    selected = np.take_along_axis(order, best, axis=1)
    power = noise_power(fx[selected].ravel(), fy[selected].ravel()).reshape(*selected.shape, SIDE, SIDE)
    variance = np.median((powers[selected] / power).mean(axis=1)[:, HIGH], axis=1)
    return np.stack((mean[selected].mean(axis=1), variance), axis=1)


def estimate(width, height, accepted, motion, load, budget=PATCH_BUDGET, pair_budget=PAIR_BUDGET,
             workers=2):
    """Return the independently measured pair curves for each CFA phase."""
    x, y = positions(width, height, budget)
    frames = np.flatnonzero(accepted)
    if len(frames) < 5 or frames[0] != 0 or not len(x):
        return [[] for _ in range(4)]
    targets = frames[1:]
    if len(targets) > pair_budget:
        targets = targets[np.linspace(0, len(targets) - 1, pair_budget).round().astype(np.intp)]
    reference, reference_kinds = load(0)
    base_indexes = block_indices(x, y, width)
    ref_blocks, ref_valid = [], []
    for phase in range(4):
        indexes = base_indexes[:, :-1, :-1] + (phase // 2) * width + phase % 2
        ref_blocks.append(reference[indexes])
        ref_valid.append(~np.any(reference_kinds[indexes], axis=(1, 2)))

    def estimate_pair(frame):
        grid = motion[frame]
        center = sample_motion(grid, x + 7.5, y + 7.5)
        valid = np.isfinite(center).all(axis=1)
        for dx, dy in ((0, 0), (15, 0), (0, 15), (15, 15)):
            delta = sample_motion(grid, x + dx, y + dy) - center
            valid &= (delta * delta).sum(axis=1) <= .25**2
        shifts = np.where(valid[:, None], center * .5, 0)
        whole = np.floor(shifts).astype(np.int32)
        fractions = shifts - whole.astype(np.float32)
        xx, yy = x + 2 * whole[:, 0], y + 2 * whole[:, 1]
        valid &= (xx >= 0) & (yy >= 0) & (xx + 18 <= width) & (yy + 18 <= height)
        candidates = np.flatnonzero(valid)
        displacement = 2 * (whole[:, 1] * width + whole[:, 0])
        moving, moving_kinds = load(frame)
        pair = []
        for phase in range(4):
            use = candidates[ref_valid[phase][candidates]]
            indexes = base_indexes[use] + (displacement[use] + (phase // 2) * width + phase % 2)[:, None, None]
            fx, fy = fractions[use].T
            blocks, clean = moving_blocks(moving, moving_kinds, indexes, fx, fy)
            pair.append(curve(ref_blocks[phase][use[clean]], blocks[clean], fx[clean], fy[clean]))
        return pair

    if workers == 1:
        pairs = list(map(estimate_pair, targets))
    else:
        with ThreadPoolExecutor(max_workers=workers) as pool:
            pairs = list(pool.map(estimate_pair, targets))
    return [[points for points in phase if len(points)] for phase in zip(*pairs)]


def fit_curves(curves, status):
    points = np.concatenate(curves)
    ordered = points[np.argsort(points[:, 0])]
    level, variance = np.median(ordered.reshape(BINS, -1, 2), axis=1).T.astype(np.float64)
    good = np.isfinite(level) & np.isfinite(variance) & (variance > 0)
    level, variance = np.maximum(0, level[good]), variance[good]
    if not len(level):
        status["fit"] = "no_finite_bins"
        return {}
    status["levelMin"], status["levelMax"] = float(level[0]), float(level[-1])
    if level[-1] < .007:
        status["fit"] = "dark_read_only"
        return {"readVariance": float(np.median(variance))}

    if level[-1] <= level[0]:
        status["fit"] = "single_signal_level"
        return {}
    matrix = np.stack((level, np.ones_like(level)), axis=1)
    weights = 1 / np.maximum(variance, np.median(variance) * .25)
    for _ in range(4):
        shot, read = np.linalg.lstsq(matrix * weights[:, None], variance * weights, rcond=None)[0]
        residual = (matrix @ (shot, read) - variance) / variance
        weights = (1 / np.maximum(variance, np.median(variance) * .25)
                   / np.sqrt(np.maximum(1, np.abs(residual) / .15)))
    status["relativeResidual"] = float(np.median(np.abs(residual)))
    result = {key: float(value) for key, value in (("shot", shot), ("readVariance", read))
              if np.isfinite(value) and value > 0}
    status["fit"] = "shot_and_read" if len(result) == 2 else next(iter(result), "no_positive_parameters")
    return result


def fit_profile(curves, status=None):
    """Fit the N7 normalized RAW model and report residuals without vetoing it."""
    if status is None:
        status = {}
    if not curves:
        status["fit"] = "no_pairs"
        return {}
    full = fit_curves(curves, status)
    if full and len(curves) >= 2:
        even, odd = fit_curves(curves[::2], {}), fit_curves(curves[1::2], {})
        status["splitFits"] = [even, odd]
    return full
