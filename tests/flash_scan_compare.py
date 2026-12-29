"""Run the production scan planner on Phase 6G–6K observations, without a camera.

python -B tests/flash_scan_compare.py [run_*.json ...]  # roots only
No interpolation, duplicated observations, assumed successes or winner-based routing.
"""
import collections
import numpy as np
import statistics
import subprocess
import sys
import tempfile
from pathlib import Path

from flash_replay import Ladder, Q, SEC, classify, read, require

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from validate_dev import find_jdk

GAP = 2*SEC
ARCHIVES = (
    "6l/latest_logs/run_1798565141058_111692075920690",
    "6i/evidence/run_1798549014019_95565037749187",
    "6g/evidence/run_1798545246710_5377606788818273",
    "6h/evidence/run_1798547367170_5379727248967985",
    "6h/evidence/run_1798547037987_5379398066080871",
    "6h/evidence/run_1798546685654_5379045732768506",
    "6h/evidence/run_1798546389277_5378749355787473",
)


def breakdown(r):
    parts, phases, fires = (collections.Counter() for _ in range(3))
    end, prev = r["startNs"], None
    wake = []
    for a in r["attempts"]:
        v = r["visits"][a["visitId"]-1]
        phase = "SKIP" if v["validity"] == "SKIPPED" else v["phase"]
        phases[phase] += a["savedNs"]-end
        parts[a["role"]] += a["savedNs"]-a["reservedNs"]
        same = prev and prev["visitId"] == a["visitId"]
        recycle = same and prev["role"] == a["role"] == "SYNC"
        parts["recycle" if recycle else "other" if same else "boundary"] += a["reservedNs"]-end
        if recycle:
            wake.append(a["reservedNs"]-prev["completionNs"]-GAP)
        if a["role"] == "SYNC":
            fires[phase] += 1
        end, prev = a["savedNs"], a
    parts["tail"] = r["endNs"]-end
    require(sum(parts.values()) == r["endNs"]-r["startNs"] and
            sum(fires.values()) == r["budgets"]["completed"], "accounting")
    print(r["runId"], " ".join(f"{k}={v/SEC:.3f}" for k, v in parts.items()))
    print("  phase s/FIRE", " ".join(f"{k}={v/SEC:.3f}/{fires[k]}" for k, v in phases.items()))
    return parts["tail"], int(statistics.median(wake))


def compare(path, java):
    r = read(path)
    require(r["mode"] == "SCAN" and r["previewRestored"] and r["pending"] is None, "unclosed scan")
    tail, wake = breakdown(r)
    policy = Ladder(r["config"]["exposuresNs"])
    visits = r["visits"]
    attempts = r["attempts"]
    groups = {v["visitId"]: [a for a in attempts if a["visitId"] == v["visitId"]] for v in visits}
    used, plan = set(), []
    clock = dry = last = 0
    gaps = []

    def answer(*fields):
        print(*fields, file=proc.stdin, flush=True)

    def service(a):
        return a["savedNs"]-a["reservedNs"]

    def before(a):
        end = attempts[a["seq"]-2]["savedNs"] if a["seq"] > 1 else r["startNs"]
        return a["reservedNs"]-end

    # Use recorded service times, settle/boundary gaps, dark checks and restoration.
    # Replace only the between-FIRE wait with the planner's pre-roll and median
    # wake-up overhead. Credit no gain for faster RAW analysis or smaller checkpoints.
    with subprocess.Popen([*java, *map(str, r["config"]["exposuresNs"])],
                          stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as proc:
        drift = None
        for line in proc.stdout:
            kind, *args = line.split()
            if kind != "FIRE":
                if drift:
                    policy.visit(v, trials, len(used)-len(trials), clock)
                    clock += before(drift)+service(drift)
                    dry += 1
                if kind == "DONE":
                    break
                req, count = map(int, args)
                v = next((v for v in visits if v["phase"] == kind and v["requestedExposureNs"] == req), None)
                require(v is not None and v["validity"] == "VALID" and 0 <= v["maxBandDrift"] <= 1,
                        ("missing valid visit", kind, req))
                shots = groups[v["visitId"]]
                require(all(a["valid"] for a in shots) and shots[-1]["shotId"] == v["driftId"], "open visit")
                cals = [a for a in shots if a["role"] == "CAL"][-count:]
                require(len(cals) == count and cals[-1]["shotId"] == v["baselineId"], "baseline")
                clock += before(shots[0])+sum(map(service, cals))+sum(map(before, cals[1:]))
                dry += count
                drift = shots[-1]
                trials = []
                plan.append(f"{kind[0]}1/{SEC/req:g}")
                base = None
                if (path.parent/cals[-1]["file"]).exists():
                    # Retain the original baseline and recompute the two-dark noise.
                    base = read(path.parent/cals[-1]["file"])
                    noise = v["noise"]
                    if count == 2:
                        prev = read(path.parent/cals[0]["file"])
                        noise = np.sqrt(np.mean((np.array(base["rowMeans"])-prev["rowMeans"])**2))
                answer(v["actualENs"], v["skewNs"], v["frameDurationNs"])
                continue

            tick, trial, advance = map(int, args)
            a = next((a for a in shots if a["role"] == "SYNC" and a["latencyNs"] == tick*Q
                      and a["seq"] not in used), None)
            require(a is not None, ("unobserved trial", plan, tick, trial))
            require(a["timingOK"] and a["status"] == "FIRED" and a["usbBytes"] == 64
                    and a["trial"] == trial and a["outcome"] == a["optical"]
                    and a["calibrationId"] == v["baselineId"], "unusable observation")
            if base:
                s = read(path.parent/a["file"])
                require(classify(s, base, noise, 3) == a["outcome"], "changed optical verdict")
                if count == 2:
                    lead = ((base["targetNs"]-base["leadNs"])+(prev["targetNs"]-prev["leadNs"]))//2
                    require(abs(s["predictedNs"]-s["targetNs"]+lead-v["calibratedLeadNs"]) <= Q,
                            "changed prediction")
            used.add(a["seq"])
            if not trials:
                clock += before(next(x for x in shots if x["role"] == "SYNC"))
            trials.append((tick, a["outcome"] == "full", a["shotId"]))
            clock = max(clock, last+GAP-advance+wake) if last else clock
            latency = a["submitNs"]-a["reservedNs"]
            if last:
                gaps.append(clock+latency-last)
                require(gaps[-1] >= GAP, "would hit recycle guard")
            last = clock+a["completionNs"]-a["reservedNs"]
            clock += service(a)
            plan[-1] += f" {tick}{a['outcome'][0]}"
            answer(a["shotId"], str(a["outcome"] == "full").lower(), latency)
        else:
            raise ValueError("Java policy stopped without a result")
        require(proc.wait() == 0, "policy process")
    require(policy.next_visit(84-len(used), 400*SEC-clock) is None, "missing visit")
    best = r["best"]
    expected = [r["state"]]
    if best:
        expected.extend([str(best["requestedExposureNs"]), str(best["tick"]), *best["ids"]])
    require(args == expected, ("winner or confirmation IDs changed", args, expected))
    old, new = (r["endNs"]-r["startNs"])/SEC, (clock+tail)/SEC
    print("  " + " | ".join(plan))
    print(f"  {len(visits)}->{len(plan)} visits, {r['budgets']['completed']}->{len(used)} FIRE, "
          f"{r['budgets']['dry']}->{dry} dry, {old:.3f}->{new:.3f} s, {old/new:.2f}x, "
          f"min gap {min(gaps)/SEC:.3f} s, {args[0]}", "10/10 identical IDs" if best else "no winner")


if __name__ == "__main__":
    paths = list(map(Path, sys.argv[1:])) or [ROOT/"build/device"/(s+".json") for s in ARCHIVES]
    jdk = find_jdk(None)
    with tempfile.TemporaryDirectory(prefix="flash-policy-") as out:
        app = ROOT/"app/src/com/prismraw/camera"
        subprocess.run([jdk/"javac", "-encoding", "UTF-8", "-d", out, app/"FlashTiming.java",
                        app/"FlashScanPolicy.java", ROOT/"tests/com/prismraw/camera/FlashScanReplay.java"], check=True)
        for path in paths:
            compare(path, [jdk/"java", "-cp", out, "com.prismraw.camera.FlashScanReplay"])
