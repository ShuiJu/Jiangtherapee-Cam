"""Independent replay of JCam RAW-green archives. Requires numpy, tifffile and imagecodecs."""
import argparse
import collections
import json
import statistics
from pathlib import Path

import numpy as np

Q, M, SEC = 500_000, 1_000_000, 1_000_000_000
GRID = [SEC // i for i in (8, 15, 20, 24, 30, 40, 60, 125)]


def require(ok, message):
    if not ok:
        raise ValueError(message)


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def bands_of(rows):
    # Same proportional boundaries for every height, including the final partial band.
    ids = np.arange(len(rows)) * 12 // len(rows)
    return np.bincount(ids, weights=rows)/np.bincount(ids)


def geometry(s):
    w, h = s["width"], s["height"]
    x, y = s.get("left", 0), s.get("top", 0)
    aw, ah = s.get("activeWidth", w), s.get("activeHeight", h)
    require(0 <= x <= w-aw and 0 <= y <= h-ah and aw >= 2 and ah >= 12 and
            s["stride"] >= w*2 and len(s["rowMeans"]) == ah and
            s["cfa"] in ("RGGB", "GRBG", "GBRG", "BGGR") and 255 <= s["white"] <= 65535
            and len(s["black"]) == 4 and all(0 <= v < s["white"] for v in s["black"]), "geometry")
    return w, h, x, y, aw, ah, s["cfa"], s["white"]


def pixels(a, shot):
    w, h, x, y, aw, ah, cfa, white = geometry(shot)
    require(a.shape == (h, w) and a.dtype == np.uint16, "RAW layout")
    a = a[y:y+ah, x:x+aw]
    phase = cfa.index("R") ^ (x & 1) ^ (2*(y & 1))
    planes = [a[(phase ^ ch)//2::2, (phase ^ ch)%2::2] for ch in range(4)]
    rows = np.empty(ah)
    for ch in (1, 2):
        black = float(np.float32(shot["black"][ch]))  # Camera2 black levels are floats.
        rows[(phase ^ ch)//2::2] = (planes[ch].mean(axis=1)-black)*1023/(white-black)
    require(np.allclose(rows, shot["rowMeans"], rtol=0, atol=1e-8), "green rows")
    require([int((p >= white).sum()) for p in planes] == shot["clips"], "saturation")
    require([int((p >= white*.98).sum()) for p in planes] == shot["near"], "near white")
    require(sum(shot["clips"]) == shot["clipped"], "clip total")
    require(int((a >= white).any(axis=1).sum()) == shot["clippedRows"], "clipped rows")
    require(int(sum((planes[i] >= white).all(axis=1).sum() for i in (1, 2))) ==
            shot["unusableRows"], "saturated green rows")
    return rows


def dng(path, s, raw):
    import tifffile
    with tifffile.TiffFile(path) as f:
        page = f.pages[0]
        tags = page.tags
        num, den = tags[33434].value
        require(round(num*SEC/den) == s["actualENs"] and tags[34855].value == s["iso"], "DNG E/ISO")
        colors = bytes("RGB".index(ch) for ch in s["cfa"])
        require(tags[50717].value == s["white"] and bytes(tags[33422].value) == colors, "DNG CFA")
        require(page.compression == 52546 and tags[274].value in (1, 3, 6, 8), "DNG encoding")
        a = page.asarray()
        pixels(a, s)
        if raw is not None:
            require(np.array_equal(a, raw), "DNG Bayer mismatch")
        print(path.name, "lossless JPEG XL", a.shape, "EXIF", tags[274].value,
              "E", s["actualENs"], "ISO", s["iso"], "clipped", s["clipped"], "plane identical" if raw is not None else "profile identical")


def classify(s, base, noise, version=2):
    delta = np.array(s["rowMeans"])-base["rowMeans"]
    bands = bands_of(delta)
    jump = abs(np.diff(delta))
    require(np.allclose(bands, s["bands"], rtol=0, atol=1e-8), "band mismatch")
    require(abs(delta.min()-s["minRow"]) < 1e-8 and abs(jump.max()-s["maxStep"]) < 1e-8,
            "row extrema")
    require(abs(abs(delta[2:]-delta[:-2]).max()-s["maxSamePhase"]) < 1e-8, "green phase")
    threshold = max(4, 6*noise)
    cutoff = np.any((jump >= threshold) & ((16 if version == 1 else 8)*jump >= np.minimum(delta[1:], delta[:-1])))
    if version >= 2:
        phase = abs(delta[2:]-delta[:-2])
        cutoff |= np.any((phase >= threshold) & (4*phase >= np.minimum(delta[2:], delta[:-2])))
    floor = max(2, 4*noise)
    if s["unusableRows"] or base["unusableRows"]:
        return "unknown"
    if bands.max() < floor:
        return "ambient-level"
    return "full" if bands.min() > floor and delta.min() > 0 and not cutoff else "partial-cutoff"


def bounds(e, skew):
    c = (e+skew)//2
    lo = max(0, (c+3_500_000-e+Q-1)//Q)
    hi = min(100, (c-1)//Q, (c-skew-M)//Q)
    skip = ("NO_COMMON_INTERVAL" if e <= skew else "NO_SAFE_OVERLAP" if e <= skew+2*M
            else "NO_TRANSPORT_SLOT" if lo > hi else None)
    return lo, hi, skip


def timing(s, lead):
    e, skew, delay = s["actualENs"], s["skewNs"], s["latencyNs"]
    t, start = s["targetNs"], s["leadNs"]+lead
    send = start+(e+skew)//2-delay
    latest = min(start+e-delay-M, send+M)
    require((s["predictedNs"], s["sendNs"], s["latestNs"], s["calibratedLeadNs"]) ==
            (start, send, latest, lead), "timing plan")
    a, b = s["submitNs"], s["completionNs"]
    return (s["status"] == "FIRED" and s["bytes"] == 64 and abs(t-start) <= Q and
            send <= a <= latest and t+skew <= a <= b <= t+e and t+skew+M <= a+delay <= t+e-M)


def sensor(s, route):
    require(s["targetNs"] == s["sensorNs"] == s["imageNs"] and
            s["frameNumber"] == s["leadFrame"]+2 and s["leadNs"] < s["secondNs"] < s["targetNs"],
            "sensor/RAW pairing")
    require(s["physical"] == route["physical"] and s["skewNs"] >= 0 and s["iso"] == s["actualIso"] and
            abs(s["requestedExposureNs"]-s["actualENs"]) <= Q and s["durationNs"] >= s["actualENs"],
            "sensor readback")
    require(s["leadArrivalNs"] >= s["leadNs"] and s["secondArrivalNs"] >= s["secondNs"] and
            s["arrivalNs"] >= s["targetNs"], "callback timebase")


def calibration(cals, v):
    leads = [s["targetNs"]-s["leadNs"] for s in cals]
    lead, spread = int(statistics.median(leads)), max(leads)-min(leads)
    require(spread <= Q and lead == v["calibratedLeadNs"] and spread == v["spreadNs"], "unstable lead")
    require(v["baselineId"] == cals[-1]["shotId"] and v["calIds"] == [s["shotId"] for s in cals], "cal IDs")
    noise = 0
    for i, s in enumerate(cals):
        for other in cals[:i]:
            diff = np.array(s["rowMeans"])-other["rowMeans"]
            require(abs(bands_of(diff)).max() <= 1, "ambient calibration")
            noise = max(noise, np.sqrt((diff**2).mean()))
    require(abs(noise-v["noise"]) < 1e-8, "cal noise")
    slack = min(s["targetNs"]+(s["actualENs"]+s["skewNs"])//2 -
                v["hiTick"]*Q-s["leadArrivalNs"] for s in cals)
    require(slack > 0, "insufficient lead callback headroom")
    print(v["phase"], v["requestedExposureNs"], "E/S/F", v["actualENs"], v["skewNs"],
          v["frameDurationNs"], "D", lead, "spread", spread, "min slack", slack,
          "ticks", v["loTick"], v["hiTick"], "noise", round(noise, 4))
    return lead, noise


def screen_ticks(req, lo, hi):
    desired = {GRID[0]: (lo, 6, hi), GRID[1]: (6, 36, 55), GRID[4]: (lo, 6, 22)}
    ticks = {max(lo, min(hi, t)) for t in desired.get(req, (lo, (lo+hi+1)//2, hi))}
    for t in (lo, hi, (lo+hi+1)//2):
        if len(ticks) < 3:
            ticks.add(t)
    return sorted(ticks)


class Search:
    def __init__(self, grid):
        self.grid = grid
        self.e = {}
        self.skew = {}
        self.points = collections.defaultdict(dict)
        self.tested = {}
        self.refined = False
        self.blocks = 0
        self.neighbors = False
        self.controls = 0

    def pick(self, req, confirmed):
        seed = {GRID[0]: 6, GRID[1]: 55, GRID[4]: 22}.get(req)
        runs = [[]]
        for tick, count in sorted(self.points[req].items()):
            ids = self.tested.get((req, tick))
            if count == 2 and (ids is None or len(ids) == 10 and all(x[1] for x in ids)):
                runs[-1].append(tick)
            else:
                runs.append([])
        candidates = [(tick == seed, len(run), -abs(2*tick-run[0]-run[-1]), tick)
                      for run in runs for tick in run if ((req, tick) in self.tested) == confirmed]
        return max(candidates)[-1] if candidates else None

    def fastest(self, confirmed, pool=None):
        return min((q for q in (self.e if pool is None else pool) if self.pick(q, confirmed) is not None),
                   key=lambda q: (self.e[q], q), default=None)

    def next_visit(self, budget, remaining):
        if len(self.e) == min(2, len(self.grid)) and not self.controls:
            return None
        if len(self.e) < len(self.grid):
            return "SCREEN", self.grid[len(self.e)], None
        if not self.refined:
            self.refined = True
            q = self.fastest(False)
            if q is not None:
                faster = max((n for n in self.e if self.e[n] < self.e[q]),
                             key=self.e.get, default=None)
                if faster:
                    extra = SEC//72 if (q, faster) == (GRID[6], GRID[7]) else (q+faster)//2
                    if extra not in self.e:
                        return "REFINE", extra, None
        win = self.fastest(True)
        if self.blocks < 3:
            eligible = [q for q in self.e if self.pick(q, False) is not None]
            tried = {q for q, _ in self.tested}
            choices = [q for q in eligible if win is None or self.e[q] < self.e[win]]
            q = None
            if self.blocks == 0:
                q = next((n for n in self.grid[:2][::-1] if n in eligible), None)
            if self.blocks == 2 and win is None and self.grid[0] in eligible and self.grid[0] not in tried:
                q = self.grid[0]
            q = q or self.fastest(False, set(choices)-tried) or self.fastest(False, choices)
            if q is None and win in eligible:
                q = win
            if q is not None:
                self.blocks += 1
                return "CONFIRM", q, self.pick(q, False)
        if win and not self.neighbors and budget >= 4 and remaining >= 20*SEC:
            self.neighbors = True
            return "NEIGHBORS", win, self.pick(win, True)
        return None

    def visit(self, v, trials, reserved, elapsed):
        req = v["requestedExposureNs"]
        expected = self.next_visit(84-reserved, 400*SEC-elapsed)
        require(expected and expected[:2] == (v["phase"], req), ("visit order", expected, v["phase"], req))
        require(self.e.get(req, v["actualENs"]) == v["actualENs"] and
                self.skew.get(req, v["skewNs"]) == v["skewNs"], "changed visit geometry")
        self.e[req] = v["actualENs"]
        self.skew[req] = v["skewNs"]
        if v["validity"] == "SKIPPED":
            require(not trials and v["skipReason"], "unsafe skip")
            return
        lo, hi, focus = v["loTick"], v["hiTick"], expected[2]
        ticks = [t for t, _, _ in trials]
        if v["phase"] == "CONFIRM":
            require(1 <= len(trials) <= 10 and ticks == [focus]*len(trials), "confirmation identity")
            require(all(ok for _, ok, _ in trials[:-1]) and (len(trials) == 10 or not trials[-1][1]),
                    "confirmation stop")
            require((req, focus) not in self.tested, "duplicate block")
            self.tested[req, focus] = [(sid, ok) for _, ok, sid in trials]
        else:
            self.check_screen(req, lo, hi, focus, trials)
            for tick, ok, _ in trials:
                self.points[req][tick] = self.points[req].get(tick, 0) + int(ok)
                if len(self.e) <= 2 and ok:
                    self.controls += 1

    def check_screen(self, req, lo, hi, focus, trials):
        order = (screen_ticks(req, lo, hi) if focus is None else
                 [t for t in (focus-1, focus+1) if lo <= t <= hi and t not in self.points[req]])
        ticks = [t for t, _, _ in trials]
        require(ticks == order+order[::-1], ("screen", ticks, order))

    def finish(self, r, reserved):
        next_visit = self.next_visit(84-reserved, 400*SEC-(r["endNs"]-r["startNs"]))
        if next_visit:
            kind, q, focus = next_visit
            require(kind == "NEIGHBORS", ("missing visit", next_visit))
            lo, hi, _ = bounds(self.e[q], next(v["skewNs"] for v in r["visits"] if v["requestedExposureNs"] == q))
            require(not any(lo <= t <= hi and t not in self.points[q]
                    for t in (focus-1, focus+1)), "missing visit")
        win = self.fastest(True)
        provisional = set()
        for v in r["shutters"]:
            q = v["requestedExposureNs"]
            require({p["tick"]: p["screenFull"] for p in v["ticks"]} == self.points[q], "screen counts")
            for p in v["ticks"]:
                t = p["tick"]
                block = self.tested.get((q, t), [])
                require([sid for sid, ok in block] == p["confirmIds"] and len(block) == p["confirmAttempts"]
                        and sum(ok for sid, ok in block) == p["confirmFull"], "block linkage")
                if not block and p["screenFull"] == 2 and (win is None or self.e[q] < self.e[win]):
                    provisional.add((q, t))
        require(provisional == {(x["requestedExposureNs"], x["tick"]) for x in r["unresolved"]}, "provisional")
        if win is None:
            if r["state"] == "CONTROL_FAILED":
                require(not self.controls and reserved > 0 and len(self.e) == min(2, len(self.grid))
                        and r["best"] is None and all(v["skipReason"] == "UNVISITED" for v in r["shutters"]
                                                      if v["requestedExposureNs"] not in self.e), "control stop")
                print("control stop verified", r["reason"])
            else:
                require(r["best"] is None and r["state"] == "NO_CONFIRMED_POINT", "false recommendation")
            return
        tick = self.pick(win, True)
        best = r["best"]
        ids = [sid for sid, ok in self.tested[win, tick] if ok]
        require(r["state"] == "COMPLETED" and len(ids) == 10 and ids == best["ids"] and win == best["requestedExposureNs"]
                and tick == best["tick"] and best["actualENs"] == self.e[win], "winner")
        print("winner", win, "actual", self.e[win], "tick", tick, "10/10", ids)
        print("faster provisional", sorted(provisional))


class Ladder(Search):
    """Independent order and stopping checks for the adaptive search."""
    def __init__(self, grid):
        super().__init__(grid)
        self.plan = self.schedule()

    def next_visit(self, budget, remaining):
        return next(self.plan, None)

    def schedule(self):
        slow = self.grid[0]
        if len(self.grid) > 1:
            q = self.grid[1]
            yield "SCREEN", q, (55, 6)
            while self.pick(q, False) is not None:
                faster = [n for n in self.grid if n < q and not bounds(n+Q, self.skew[q])[2]]
                if not faster:
                    break
                seed = self.pick(q, False)
                q = min(faster, key=lambda n: abs(2*n-q))
                yield "SCREEN", q, (seed,)
            while len(self.tested) < 2 and self.fastest(False) is not None:
                q = self.fastest(False)
                yield "CONFIRM", q, self.pick(q, False)
                if self.fastest(True) is not None:
                    return
        seeds = (55, 6, 100, 0) if len(self.grid) == 1 else (6, 100, 0)
        while len(self.tested) < 3:
            yield "SCREEN", slow, seeds
            tick = self.pick(slow, False)
            if tick is None:
                return
            yield "CONFIRM", slow, tick
            lo, hi, _ = bounds(self.e[slow], self.skew[slow])
            if self.fastest(True) is not None or all(min(hi, max(lo, t)) in self.points[slow] for t in seeds):
                return

    def check_screen(self, req, lo, hi, seeds, trials):
        i = 0
        for tick in dict.fromkeys(min(hi, max(lo, t)) for t in seeds):
            if tick in self.points[req]:
                continue
            for _ in range(2):
                require(i < len(trials) and trials[i][0] == tick, "missing or misdirected probe")
                i += 1
                if not trials[i-1][1]:
                    break
            else:
                break
        require(i == len(trials), "redundant probe")


def applied_shot(root, r, saved):
    """Verify the confirmed visit, then either 6K saved timing or the legacy dry Apply."""
    require(r["mode"] == "SYNC" and len(r["attempts"]) == 1 and len(r["visits"]) == 1, "main press")
    shot = r["attempts"][0]
    scan = read(root/(r["confirmedRunId"]+".json"))
    best = scan["best"]
    require(scan["mode"] == "SCAN" and best and scan["state"] == "COMPLETED" and
            scan["previewRestored"] and scan["pending"] is None, "missing completed winner")
    confirm = scan["visits"][best["visitId"]-1]
    winners = [a for a in scan["attempts"] if a["visitId"] == best["visitId"] and a["role"] == "SYNC"]
    require(confirm["phase"] == "CONFIRM" and confirm["validity"] == "VALID" and
            0 <= confirm["maxBandDrift"] <= 1 and len(winners) == 10 and
            [a["shotId"] for a in winners] == best["ids"] and
            all(a["timingOK"] and a["outcome"] == "full" and a["valid"] and
                a["status"] == "FIRED" and a["usbBytes"] == 64 and
                0 < a["submitNs"] <= a["completionNs"] and a["calibrationId"] == confirm["baselineId"] and
                a["latencyNs"] == best["latencyNs"] for a in winners), "unconfirmed main setting")
    require([a["shotId"] for a in scan["attempts"] if a["visitId"] == best["visitId"] and
             a["role"] == "DRIFT" and a["valid"] and a["status"] == "NO_FLASH" and
             a["calibrationId"] == confirm["baselineId"]] == [confirm["driftId"]], "open confirmation")
    if saved:
        v = r["visits"][0]
        require(all(scan["route"][k] == r["route"][k] for k in
                    ("logical", "sensor", "physical", "format", "template", "preview", "raw")), "saved route")
        require(shot["calibrationId"] is None and not v["calIds"] and r["budgets"]["dry"] == 0
                and shot["dng"] and shot["latencyNs"] == best["latencyNs"] == best["tick"]*Q
                and r["original"]["manual"] and r["original"]["timeNs"] == best["requestedExposureNs"]
                and r["original"]["iso"] == r["config"]["iso"] == scan["config"]["iso"], "saved exposure")
        require(all(v[k] == confirm[k] == best[k] for k in
                    ("requestedExposureNs", "actualENs", "skewNs", "calibratedLeadNs")) and
                v["previewDurationNs"] == v["frameDurationNs"] == confirm["frameDurationNs"] and
                abs(2*v["previewSpacingNs"]-v["calibratedLeadNs"]) <= Q, "saved timing")
        return
    cal = read(root/(shot["calibrationId"].rsplit("_", 1)[0]+".json"))
    require(cal["mode"] == "CAL" and cal["trigger"] == "APPLY" and cal["state"] == "COMPLETED" and
            cal["pending"] is None and cal["previewRestored"] and cal["endNs"] <= r["startNs"] and
            cal["confirmedRunId"] == scan["runId"] == r["confirmedRunId"] and
            len(cal["attempts"]) == 3 and cal["budgets"]["reserved"] == 0 and
            cal["attempts"][-1]["shotId"] == shot["calibrationId"] == r["visits"][0]["baselineId"],
            "fresh Apply baseline")
    require(cal["budgets"]["dry"] == 3 and cal["budgets"]["submitted"] == cal["budgets"]["completed"] == 0
            and all(a["valid"] and a["role"] == "CAL" and a["status"] == "NO_FLASH" and not a["submitNs"]
                    for a in cal["attempts"]), "Apply must be dry")
    if "automaticApply" in r or "automaticApply" in cal:
        require(isinstance(r.get("automaticApply"), bool) and cal.get("automaticApply") is r["automaticApply"],
                "different activation")
        fresh = cal["visits"][0]
        require(fresh["frameDurationNs"] == confirm["frameDurationNs"] and
                best["calibratedLeadNs"] == confirm["calibratedLeadNs"] and
                abs(fresh["calibratedLeadNs"]-confirm["calibratedLeadNs"]) <= Q and
                fresh["calibratedLeadNs"] == r["visits"][0]["calibratedLeadNs"], "changed calibration timing")
    require(cal["route"] == r["route"] and cal["config"]["device"] == r["config"]["device"] and
            all(scan["route"][k] == r["route"][k] for k in
                ("logical", "sensor", "physical", "format", "template", "preview", "raw")), "main route")
    for run in (cal, r):
        v, original = run["visits"][0], run["original"]
        require(original["manual"] and original["timeNs"] == v["requestedExposureNs"] == best["requestedExposureNs"]
                and original["iso"] == run["config"]["iso"] == scan["config"]["iso"]
                and v["actualENs"] == best["actualENs"] and v["skewNs"] == best["skewNs"], "winner readback")
    require(shot["latencyNs"] == best["latencyNs"] == best["tick"]*Q and shot["dng"], "main timing or DNG")
    print("Main shutter", scan["runId"], cal["runId"], shot["shotId"], "L ns", shot["latencyNs"])


def replay(path, all_raw=False):
    r = read(path)
    root, mode = path.parent, r["mode"]
    require((r["state"] in ("COMPLETED", "NO_CONFIRMED_POINT") or
             (mode == "SCAN" and r["state"] == "CONTROL_FAILED")) and r["pending"] is None
            and r["previewRestored"], "interrupted or unverified restoration")
    require(r["config"]["algorithm"] in ("RAW-green-v1", "RAW-green-v2", "RAW-green-v3"), "classifier")
    version = int(r["config"]["algorithm"][-1])
    print(r["runId"], mode, "v", version)
    saved = r.get("timingSource") == "CONFIRMED_SCAN"
    if saved or r.get("trigger") == "MAIN_SHUTTER":
        applied_shot(root, r, saved)
    require(len(r["visits"]) <= 13 and len(r["attempts"]) <= 136, "archive budgets")
    require(r["battery"]["start"] >= 25 and r["battery"]["minimum"] > 20 and
            r["battery"]["start"]-r["battery"]["minimum"] < 5 and r["thermalStatus"] < 3
            and r["minimumFreeBytes"] >= 256*1024**2, "resource guards")
    route = r["route"]
    grid = [GRID[i] for i in (0, 1, 3, 4)] if mode == "MATRIX" else GRID
    if version >= 3:
        require(route["timestampSource"] == "REALTIME" and route["sensor"] and route["logical"]
                and route["format"] == "RAW_SENSOR" and r["config"]["bandCount"] == 12, "route")
        grid = list(dict.fromkeys(max(route["minExposureNs"], min(route["maxExposureNs"], n)) for n in grid))
        require(grid == r["config"]["exposuresNs"], "sensor grid")
        if mode in ("SCAN", "MATRIX"):
            require(r["config"]["iso"] == route["minIso"], "sensor minimum")
    if mode == "MATRIX":
        require([v["requestedExposureNs"] for v in r["visits"]] == grid, "matrix")
    search = r["config"].get("search")
    require(search in (None, "stop-ladder-v1"), "unknown search")
    policy = Ladder(grid) if search else Search(grid)
    layout = None
    counters = collections.Counter()
    total = reserved = submitted = completed = last = misses = retained = 0
    gaps, residuals, drifts = [], [], []
    for vid, v in enumerate(r["visits"], 1):
        attempts = [x for x in r["attempts"] if x["visitId"] == vid]
        require(attempts and vid == v["visitId"], "visit identity")
        shots, trials = [], []
        prior = reserved
        req = v["requestedExposureNs"]
        lo, hi, skip = bounds(v["actualENs"], v["skewNs"])
        require((v["loTick"], v["hiTick"]) == (lo, hi), "tick bounds")
        for a in attempts:
            total += 1
            s = read(root/a["file"])
            sensor(s, route)
            require(s["shotId"] == a["shotId"] == r["runId"]+"_"+str(total) and a["seq"] == s["seq"] == total
                    and s["role"] == a["role"] and s["requestedExposureNs"] == req, "attempt identity")
            require((s["actualENs"], s["skewNs"], s["durationNs"]) ==
                    (v["actualENs"], v["skewNs"], v["frameDurationNs"]), "changed settings")
            require(0 <= a["reservedNs"]-r["startNs"] < 400*SEC and a["reservedNs"] <= a["savedNs"], "deadline")
            if not saved:
                layout = layout or geometry(s)
                require(geometry(s) == layout and route["raw"] == f"{layout[0]}x{layout[1]}", "route layout")
            require(s["iso"] == r["config"]["iso"], "run ISO")
            if version >= 3:
                require(s["leadDurationNs"] > 0 and s["secondDurationNs"] > 0 and s["actualENs"] > 0,
                        "missing burst timing")
                require(route["minIso"] <= s["actualIso"] <= route["maxIso"] and
                        route["minExposureNs"] <= req <= route["maxExposureNs"] and
                        v["requestedFrameDurationNs"] == min(route["maxFrameNs"], max(33_333_334, req+25_000_000))
                        and v["previewSkewNs"] == s["skewNs"], "sensor limits")
            raw_path = root/(s["shotId"]+".raw")
            raw = None
            if raw_path.exists():
                raw = np.ndarray((s["height"], s["width"]), dtype="<u2", buffer=np.memmap(raw_path, mode="r"),
                               strides=(s["stride"], 2))
                pixels(raw, s)
                if version >= 3 and s.get("baseline"):
                    base_path = root/(s["baseline"]+".raw")
                    if base_path.exists():
                        ref = read(base_path.with_suffix(".json"))
                        require(geometry(ref) == layout, "baseline geometry")
                        dark = np.ndarray(raw.shape, dtype="<u2", buffer=np.memmap(base_path, mode="r"),
                                          strides=(ref["stride"], 2))
                        _, _, x, y, w, h, _, white = layout
                        active = np.s_[y:y+h, x:x+w]
                        newly = np.count_nonzero((raw[active] >= white) & (dark[active] < white))
                        require(newly == a["newClipped"] == s["newClipped"], "new clipping")
                retained += 1
            elif all_raw:
                raise ValueError("missing "+str(raw_path))
            if a.get("dng"):
                require(a["dng"] == s["dng"] and mode != "SCAN", "publication")
                if saved:
                    import tifffile
                    with tifffile.TiffFile(root/a["dng"]) as f:
                        page = f.pages[0]
                        num, den = page.tags[33434].value
                        require(round(num*SEC/den) == s["actualENs"] and page.tags[34855].value == s["iso"]
                                and page.asarray().shape == tuple(reversed(list(map(int, route["raw"].split("x"))))),
                                "photograph exposure or layout")
                else:
                    dng(root/a["dng"], s, raw)
            if s["role"] != "SYNC":
                require(s["status"] == "NO_FLASH" and not s["submitNs"] and not a["submitNs"], "dry submission")
            shots.append(s)
        if mode == "SCAN" and skip:
            require(v["skipReason"] == skip and v["validity"] == "SKIPPED" and len(shots) == 1
                    and shots[0]["role"] == "CAL", "skip")
            print("skipped", req, skip)
            policy.visit(v, [], prior, attempts[0]["reservedNs"]-r["startNs"])
            continue
        require(v["validity"] == "VALID" and all(a["valid"] for a in attempts), "invalid visit")
        if saved:
            lead = v["calibratedLeadNs"]
        elif mode == "SYNC":
            base = read(root/(v["baselineId"]+".json"))
            lead, noise = base["calibratedLeadNs"], base["noise"]
            require(len(shots) == 1 and base["role"] == "CAL" and lead > 0 and geometry(base) == layout and
                    base["physical"] == route["physical"], "manual baseline")
            if version >= 3:
                prior_run = read(root/(base["runId"]+".json"))
                require(prior_run["route"] == route and prior_run["state"] == "COMPLETED"
                        and prior_run["visits"][-1]["baselineId"] == base["shotId"], "manual route")
        else:
            n = 5 if mode == "MATRIX" else 2 if search and v["phase"] == "SCREEN" else 3
            require(all(s["role"] == "CAL" for s in shots[:n]) and len(shots) >= n, "calibration")
            base = shots[n-1]
            lead, noise = calibration(shots[:n], v)
            if mode != "SCAN":
                require(len(shots) == n, "dry count")
                continue
            require(shots[-1]["role"] == "DRIFT" and shots[-1]["shotId"] == v["driftId"]
                    and shots[-1]["baseline"] == base["shotId"], "drift link")
            diff = np.array(shots[-1]["rowMeans"])-base["rowMeans"]
            drift = abs(bands_of(diff)).max()
            require(drift <= 1 and abs(drift-v["maxBandDrift"]) < 1e-8, "closing drift")
            drifts.append(drift)
            attempts, shots = attempts[n:-1], shots[n:-1]
        for a, s in zip(attempts, shots):
            reserved += 1
            require(s["role"] == "SYNC" and s["latencyNs"] == a["latencyNs"], "sync attempt")
            tick, remainder = divmod(s["latencyNs"], Q)
            require(not skip and lo <= tick <= hi and not remainder, "tick")
            if saved:
                require(s["baseline"] is None and s["optical"] is None and "rowMeans" not in s,
                        "unexpected optical baseline")
            else:
                require(s["baseline"] == a["calibrationId"] == base["shotId"] and s["focus"] == base["focus"]
                        and s["requestedExposureNs"] == base["requestedExposureNs"] and s["iso"] == base["iso"],
                        "calibration link")
                require((s["actualENs"], s["skewNs"], s["durationNs"]) ==
                        (base["actualENs"], base["skewNs"], base["durationNs"]), "changed baseline timing")
            ok = timing(s, lead)
            residuals.append(abs(s["targetNs"]-s["predictedNs"]))
            optical = None if saved else classify(s, base, noise, version)
            outcome = ("timed" if saved else optical) if ok else "timing-failed"
            require(ok == a["timingOK"] and (saved or optical == a["optical"] == s["optical"])
                    and outcome == s["outcome"] == a["outcome"], "timing or optical disagreement")
            misses = 0 if ok else misses+1
            require(misses < 2, "two timing misses")
            if s["submitNs"]:
                require(s["bytes"] == a["usbBytes"] == 64 and s["status"] == a["status"] == "FIRED" and
                        s["submitNs"]-r["startNs"] < 412*SEC and s["submitNs"] == a["submitNs"]
                        and s["completionNs"] == a["completionNs"], "USB evidence")
                if last:
                    gaps.append(s["submitNs"]-last)
                    require(gaps[-1] >= 2*SEC, "recycle")
                submitted += 1
                last = s["completionNs"]
            completed += int(s["status"] == "FIRED" and s["bytes"] == 64)
            counters[outcome] += 1
            trials.append((tick, outcome == "full", s["shotId"]))
        if mode == "SCAN":
            policy.visit(v, trials, prior, attempts[0]["reservedNs"]-r["startNs"])
    b = r["budgets"]
    require(total == len(r["attempts"]) and total-reserved <= 52 and reserved <= 84, "capture budgets")
    require((reserved, submitted, completed, total-reserved) ==
            (b["reserved"], b["submitted"], b["completed"], b["dry"]), "budget mismatch")
    if mode == "SCAN":
        policy.finish(r, reserved)
    print("PASS", total, "RAW,", retained, "planes,", reserved, "reserved,", submitted, "submitted,",
          completed, "completed,", dict(counters), "min gap ns", min(gaps, default=None), "max residual ns",
          max(residuals, default=None), "max closing drift", max(drifts, default=None),
          "seconds", (r["endNs"]-r["startNs"])/SEC)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("run", nargs="+", type=Path)
    parser.add_argument("--all-raw", action="store_true", help="require every uncompressed validation plane")
    args = parser.parse_args()
    for path in args.run:
        replay(path, args.all_raw)
