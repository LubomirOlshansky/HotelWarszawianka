"""Phone bench floor: a device bench log against the floor recorded for its phone.

The iPhone 11 slowdown (2026-12-06) went unseen for five weeks: the phone's standard bench fell
from 60 fps (loop G1b, 29 Oct) to 35 at Auto because nothing compared a device run with what the
phone held before. This reads the log of a `--bench` device run (tools/device_run.sh writes
build/device/NAME/NAME.log; the lines are bench.gd's `bench detail:` ones), finds the phone's
model id and the quality the run used, and checks its fps and 1 % low against the floor in
tools/phone_bench.json for that model and quality. Probes (--probe), runs at a quality with no
floor and logs with no bench result are skipped, not failed.

    python3 -I tools/check_phone_bench.py LOG [LOG...]   # each log against its floor
    python3 -I tools/check_phone_bench.py --latest       # the newest build/device/*/*.log bench
    python3 -I tools/check_phone_bench.py --expect=all LOG...   # the weekly 4-phone run: every
                                                         # floor in the json needs a result here
    python3 -I tools/check_phone_bench.py --selftest     # the parser and the rule on made-up logs

Android logs are logcat captures: a line's prefix before `bench detail:` is ignored. A run is one
log; repeat runs of a phone (alternate them with a reference build: a warming phone loses 3-6 fps
over a few runs, 2026-12-07) are judged one by one. `--expect=all` fails when a phone and level
that has a floor has no bench result among the logs, so a phone left unplugged is a failure of the
weekly run, not a silent pass (Astra review of the phone plan, 2026-12-06).
A launch log (a run through the title, not --bench) is held to the first-launch budget instead:
its `launch: first city frame N ms` line (main.gd) must stay under `_launch_first_city_frame_ms` in
the json. A fresh install of the iPhone 11 spent one 18.9 s frame there on 2026-12-07, building
every shader pipeline of the city at once (ADR-0026); a frozen frame like that fails here.
Prints `check_phone_bench: OK ...` (exit 0) or the runs under their floor (exit 1). Raise a floor
on purpose only after a measured run, with the date and the commit in the json's `why`.
"""

import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FLOORS = os.path.join(ROOT, "tools", "phone_bench.json")

DEVICE = re.compile(r"detail: device (\S+) · ")
ROUTE = "· bench route (--bench) ·"
FPS = re.compile(r"detail: fps ([\d.]+) avg · 1% low ([\d.]+)")
KIND = re.compile(r"^(bench|probe) detail: ")
LAUNCH = re.compile(r"launch: first city frame (\d+) ms")


def parse(text):
    """The run's kind ("bench" only for the --bench route; "probe", "other" for the BENCH button or
    a report), model id, quality as the header names it ("Auto→High (iPhone12,1)", "High"), whether
    --gfx= overrides were on, and fps / 1 % low; None without a result."""
    kind = model = quality = None
    route = gfx = False
    fps = low = None
    for line in text.splitlines():
        cut = min((i for i in (line.find("bench detail: "), line.find("probe detail: ")) if i >= 0), default=-1)
        if cut > 0:
            line = line[cut:]  # a logcat prefix ("12-06 17:40:01.123 I godot   : ")
        m = KIND.search(line)
        if not m:
            continue
        kind = kind or m.group(1)
        route = route or ROUTE in line
        d = DEVICE.search(line)
        if d:
            model = d.group(1)
        if line.startswith(m.group(0) + "screen ") and "· quality " in line:
            fields = line.split("· quality ", 1)[1].split(" · ")
            quality = fields[0].strip()
            gfx = gfx or (len(fields) > 1 and fields[1].startswith("gfx "))
        f = FPS.search(line)
        if f:
            fps, low = float(f.group(1)), float(f.group(2))
    if kind is None or fps is None:
        return None
    if kind == "bench" and not route:
        kind = "other"
    return {"kind": kind, "model": model, "quality": quality, "gfx": gfx, "fps": fps, "low": low}


def launch_ms(text):
    """The first city frame's ms from a launch log (the slowest if the log holds several), or None."""
    found = [int(m.group(1)) for m in LAUNCH.finditer(text)]
    return max(found) if found else None


def judge_launch(ms, budget):
    """("skip"|"ok"|"fail", text) for a launch log's first city frame."""
    if ms is None:
        return "skip", "no launch line"
    what = "first city frame %d ms (budget %d)" % (ms, budget)
    return ("fail" if ms > budget else "ok"), what


def floor_for(run, floors):
    """The floor row and its key for a run, or (None, None)."""
    for key, row in floors.get(run["model"] or "", {}).items():
        if run["quality"] and run["quality"].startswith(key):
            return key, row
    return None, None


def judge(run, floors):
    """("skip"|"ok"|"fail", text)."""
    if run is None:
        return "skip", "no bench result in the log"
    if run["kind"] != "bench":
        return "skip", "a %s, not the --bench route" % ("probe" if run["kind"] == "probe" else "BENCH button or report")
    if run["gfx"]:
        return "skip", "--gfx= overrides on: not the level's own workload"
    key, floor = floor_for(run, floors)
    if floor is None:
        return "skip", "no floor for %s at %s" % (run["model"], run["quality"])
    what = "%s at %s: %.1f fps (floor %.1f), 1%% low %.1f (floor %.1f)" % (
        run["model"], run["quality"], run["fps"], floor["fps"], run["low"], floor["low"])
    if run["fps"] < floor["fps"] or run["low"] < floor["low"]:
        return "fail", what
    return "ok", what


def selftest(floors):
    head = "bench detail: Around Warsaw bench (loop 2b) · bench route (--bench) · 2026-12-06\n"
    dev = "bench detail: device iPhone12,1 · iOS 26.5 · Apple A13 GPU (metal, mobile) · \n"
    good = head + dev + ("bench detail: screen 1792x828 @ 60 Hz · image 896x414 (×2) · view 60 m · quality Auto→High (iPhone12,1)"
                         " · traffic Low · Day · Dry · cap 60 · Classic\n"
                         "bench detail: fps 60.0 avg · 1% low 42.6 · worst frame 30.7 ms · late 0.1% (over 18.0 ms)\n")
    slow = good.replace("fps 60.0 avg · 1% low 42.6", "fps 35.2 avg · 1% low 21.3")
    probe = good.replace("bench detail:", "probe detail:").replace("bench route (--bench)", "probe")
    other = good.replace("iPhone12,1", "iPhone99,9")
    button = slow.replace("bench route (--bench)", "BENCH button")
    gfx = slow.replace("(iPhone12,1) · traffic", "(iPhone12,1) · gfx {\"scale\": 1} · traffic")
    manual = slow.replace("quality Auto→High (iPhone12,1)", "quality High")
    logcat = "".join("12-06 17:40:01.123  1234  1250 I godot   : " + l + "\n" for l in slow.splitlines())
    cases = [(logcat, "fail"), (good, "ok"), (slow, "fail"), (probe, "skip"), (other, "skip"), ("nothing here\n", "skip"),
             (button, "skip"), (gfx, "skip"), (manual, "fail")]
    bad = []
    for text, want in cases:
        got, why = judge(parse(text), floors)
        if got != want:
            bad.append("%s, wanted %s (%s)" % (got, want, why))
    budget = 3000
    for text, want in [("launch: first city frame 18853 ms · 111 pipelines (0 compiled on draw)\n", "fail"),
                       ("12-07 19:00:01.123 I godot   : launch: first city frame 420 ms · 113 pipelines (2 compiled on draw)\n", "ok"),
                       (good, "skip")]:
        got, why = judge_launch(launch_ms(text), budget)
        if got != want:
            bad.append("launch %s, wanted %s (%s)" % (got, want, why))
    runs = [parse(good)]
    if missing_floors(runs, {"iPhone12,1": floors.get("iPhone12,1", {})}):
        bad.append("--expect: a phone with a result was reported missing")
    if not missing_floors([], {"iPhone12,1": {"Auto→High": {}}}):
        bad.append("--expect: a phone with no result was not reported")
    return bad


def missing_floors(runs, floors):
    """The (model, level) floors in the json that none of the runs reaches: the phones a weekly run
    left out. A manual-level row ("High") is optional; the Auto rows are what players get."""
    have = set()
    for run in runs:
        if run is None or run["kind"] != "bench" or run["gfx"]:
            continue
        key, row = floor_for(run, floors)
        if row is not None:
            have.add((run["model"], key))
    return sorted((m, k) for m, rows in floors.items() for k in rows
                  if k.startswith("Auto") and (m, k) not in have)


def main(argv):
    with open(FLOORS, encoding="utf-8") as f:
        raw = json.load(f)
    floors = {k: v for k, v in raw.items() if not k.startswith("_")}
    budget = int(raw.get("_launch_first_city_frame_ms", 3000))
    if argv == ["--selftest"]:
        bad = selftest(floors)
        if bad:
            for b in bad:
                print("  PROBLEM selftest: " + b)
            print("check_phone_bench: selftest %d problems" % len(bad))
            return 1
        print("check_phone_bench: OK (selftest: slow Auto and manual runs fail, also from a logcat capture, a good one passes; probes, the BENCH button, --gfx= runs and unknown phones skip; --expect reports a missing phone; a frozen first city frame fails a launch log)")
        return 0
    expect = "--expect=all" in argv
    argv = [a for a in argv if a != "--expect=all"]
    logs = argv
    if argv == ["--latest"]:
        # The newest standard bench for each phone and floor (a later probe, BENCH button run or
        # another level can't hide a failing one).
        found = sorted(glob.glob(os.path.join(ROOT, "build", "device", "*", "*_*.log"))
                       + glob.glob(os.path.join(ROOT, "build", "device", "*", "logcat*.txt")), key=os.path.getmtime)
        newest = {}
        for p in found:
            with open(p, encoding="utf-8", errors="replace") as f:
                run = parse(f.read())
            if run is None or run["kind"] != "bench" or run["gfx"]:
                continue
            key, row = floor_for(run, floors)
            if row is not None:
                newest[(run["model"], key)] = p
        logs = sorted(newest.values())
        if not logs:
            print("check_phone_bench: OK (no device bench log with a floor under build/device: nothing to compare)")
            return 0
    if not logs:
        print(__doc__)
        return 2
    fails = 0
    checked = 0
    runs = []
    for p in logs:
        with open(p, encoding="utf-8", errors="replace") as f:
            run = parse(f.read())
        runs.append(run)
        with open(p, encoding="utf-8", errors="replace") as f:
            ms = launch_ms(f.read())
        if ms is not None:
            verdict, why = judge_launch(ms, budget)
            print("%s %s: %s" % (verdict.upper(), os.path.basename(p), why))
            fails += verdict == "fail"
            checked += 1
            if run is None:
                continue
        verdict, why = judge(run, floors)
        print("%s %s: %s" % (verdict.upper(), os.path.basename(p), why))
        fails += verdict == "fail"
        checked += verdict != "skip"
    missing = missing_floors(runs, floors) if expect else []
    for model, key in missing:
        print("FAIL missing: no %s bench at %s among the logs (phone not run?)" % (model, key))
    if missing and not fails:
        print("check_phone_bench: %d phones with a floor have no result (--expect=all)" % len(missing))
        return 1
    if fails:
        print("check_phone_bench: %d of %d runs under their floor or over the launch budget (tools/phone_bench.json)" % (fails, checked))
        return 1
    print("check_phone_bench: OK (%d runs at or over their floor, %d skipped)" % (checked, len(logs) - checked))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
