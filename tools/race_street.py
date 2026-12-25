#!/usr/bin/env python3
"""The streets of a race course as the driver sees them, beside Street View of the same spots: what the
street critic (agent `street-critic`) judges and the builder of a stretch works from (skill `race-street`).

    python3 -I tools/race_street.py shoot COURSE [--step=20] [--from=0] [--to=9999] [--jobs=2] [--clock=13:00] [--time=night]
          the game's pictures: the race's own camera every STEP metres of the lap, ahead and to each side
          (game/scripts/race_walk.gd), into build/race_street/COURSE/NAME (--name=now)
    python3 -I tools/race_street.py photos COURSE [--name=now]
          one Street View picture for each of them, same spot and heading, once: refs/race_COURSE/photos/
    python3 -I tools/race_street.py sheets COURSE [--name=now] [--before=OLD]
          the pairs, six to a sheet (photo on top, game under it, with --before the older game picture
          under that), into refs/race_COURSE/sheets/NAME

A shoot costs about a minute of start and a second or two for each picture; needs Godot (env GODOT or
`godot`), a display or xvfb-run, and the prebuilt city. Photos need GOOGLE_STREETVIEW_KEY; each is a billable
request (the project's cap: 300 a day), so a picture that is there is never fetched again, and more than
200 new ones need --many. Google's pictures and every sheet stay in the gitignored refs/: references only,
never committed, posted, traced or shipped. Sheets need ffmpeg.
"""
import argparse
import concurrent.futures
import glob
import json
import math
import os
import shutil
import subprocess
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "tools"))
LOOKS = {"ahead": 0.0, "left": 62.0, "right": -62.0}
SIZE = (1266, 585)
MOST_NEW = 200
PER_SHEET = 6


def lap_length(course):
    rows = json.load(open(os.path.join(ROOT, "game/data/closed_courses.json")))["courses"]
    row = next((r for r in rows if r["id"] == course), None)
    if row is None:
        sys.exit(f"race_street: no course {course!r} in game/data/closed_courses.json")
    return float(row["length"])


def shoot(a):
    if a.step < 2.0 or a.jobs < 1:
        sys.exit("race_street: --step is 2 m or more, --jobs 1 or more")
    out = os.path.join(ROOT, "build/race_street", a.course, a.name)
    os.makedirs(out, exist_ok=True)
    last = min(a.to, lap_length(a.course) - 1.0)
    stops = []
    at = a.start
    while at <= last:
        stops.append(at)
        at += a.step
    share = math.ceil(len(stops) / a.jobs)
    frames = 6000 + share * 400  # the walk quits by itself long before
    runs = []
    for j in range(a.jobs):
        mine = stops[j * share:(j + 1) * share]
        if not mine:
            continue
        part = os.path.join(out, f"part{j}")
        os.makedirs(part, exist_ok=True)
        for old in glob.glob(os.path.join(part, "*.png")) + glob.glob(os.path.join(part, "walk.json")):
            os.remove(old)
        cmd = [os.environ.get("GODOT", "godot"), "--path", os.path.join(ROOT, "game"), "--fixed-fps", "30",
               "--resolution", "%dx%d" % SIZE, "--quit-after", str(frames), "--", "--nosave", "--prebuilt", f"--quality={a.quality}", "--governor=off",
               "--weather=clear", f"--clock={a.clock}", *([f"--time={a.time}"] if a.time else []), f"--out={part}",
               f"--closed-race=go:course:{a.course}:walk:{a.step:g},{mine[0]:g},{mine[-1] + 0.5:g}"]
        if not os.environ.get("DISPLAY") and sys.platform != "darwin":
            cmd = ["xvfb-run", "-a", "-s", "-screen 0 1280x720x24"] + cmd
        runs.append((part, subprocess.Popen(cmd, stdout=open(part + ".log", "w"), stderr=subprocess.STDOUT)))
    places = {}
    failed = False
    for part, run in runs:
        try:
            run.wait(timeout=a.timeout)
        except subprocess.TimeoutExpired:
            run.kill()
        walk = os.path.join(part, "walk.json")
        if not os.path.exists(walk):
            print(f"race_street: {os.path.relpath(part, ROOT)} did not finish, see its .log", file=sys.stderr)
            failed = True
            continue
        for m, x, z, yaw in json.load(open(walk)):
            places[int(m)] = [int(m), x, z, yaw]
        for f in glob.glob(os.path.join(part, "*.png")):
            shutil.move(f, os.path.join(out, os.path.basename(f)))
        os.remove(walk)
    index = os.path.join(out, "walk.json")
    if os.path.exists(index):
        places = {int(p[0]): p for p in json.load(open(index))} | places
    json.dump([places[m] for m in sorted(places)], open(index, "w"))
    print(f"race_street: {len(places)} places in {os.path.relpath(out, ROOT)}")
    return 1 if failed else 0


def walked(a):
    path = os.path.join(ROOT, "build/race_street", a.course, a.name, "walk.json")
    if not os.path.exists(path):
        sys.exit(f"race_street: no pictures named {a.name}, run shoot first")
    return json.load(open(path))


def photos(a):
    from streetview_fetch import call, google_pano, unproject
    key = os.environ.get("GOOGLE_STREETVIEW_KEY", "")
    if not key:
        sys.exit("race_street: GOOGLE_STREETVIEW_KEY not set (environment secret, docs/design/streetview-setup.md)")
    out = os.path.join(ROOT, "refs", "race_" + a.course, "photos")
    os.makedirs(out, exist_ok=True)
    want = [(p, k) for p in walked(a) for k in LOOKS if not os.path.exists(os.path.join(out, f"{int(p[0]):04d}_{k}.jpg"))]
    if len(want) > MOST_NEW and not a.many:
        sys.exit(f"race_street: {len(want)} new photos (billable, 300 a day): pass --many")

    def pano(p):
        lat, lon = unproject(p[1], p[2])
        return int(p[0]), google_pano(lat, lon, 12, key)

    def one(job):
        p, k, meta = job
        heading = round(-(p[3] + LOOKS[k])) % 360
        data, kind = call("", {"pano": meta["pano_id"], "size": "640x480", "heading": heading, "pitch": 4,
                               "fov": 80, "return_error_code": "true"}, key)
        if not kind.startswith("image"):
            return None
        name = f"{int(p[0]):04d}_{k}.jpg"
        with open(os.path.join(out, name), "wb") as f:
            f.write(data)
        return f"- {name}: Google Street View, pano {meta['pano_id']}, captured {meta.get('date', '?')}, heading {heading}; reference only, never shipped\n"

    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        near = dict(pool.map(pano, {int(p[0]): p for p, _ in want}.values()))
        got = [g for g in pool.map(one, [(p, k, near[int(p[0])]) for p, k in want if near[int(p[0])]]) if g]
    with open(os.path.join(out, "SOURCES.md"), "a") as f:
        f.writelines(got)
    print(f"race_street: {len(got)} new photos, {len(want) - len(got)} without one, in {os.path.relpath(out, ROOT)}")
    return 0


def sheets(a):
    ref = os.path.join(ROOT, "refs", "race_" + a.course)
    out = os.path.join(ref, "sheets", a.name)
    os.makedirs(out, exist_ok=True)
    game = os.path.join(ROOT, "build/race_street", a.course)
    rows = walked(a)
    made = []
    # Three pictures a stop, two stops a sheet: ahead, left, right across.
    for i in range(0, len(rows), PER_SHEET // 3):
        cells = [(p, k) for p in rows[i:i + PER_SHEET // 3] for k in ("left", "ahead", "right")]
        kinds = [("photo", lambda p, k: os.path.join(ref, "photos", f"{int(p[0]):04d}_{k}.jpg")),
                 ("game", lambda p, k: os.path.join(game, a.name, f"{int(p[0]):04d}_{k}.png"))]
        if a.before:
            kinds.append(("before", lambda p, k: os.path.join(game, a.before, f"{int(p[0]):04d}_{k}.png")))
        inputs, chain, spots, n = [], [], [], 0
        w, h = 640, 400
        for c, (p, k) in enumerate(cells):
            for r, (word, path) in enumerate(kinds):
                file = path(p, k)
                inputs += ["-i", file] if os.path.exists(file) else ["-f", "lavfi", "-i", f"color=c=gray:s={w}x{h}:d=1"]
                chain.append(f"[{n}:v]scale={w}:{h}:force_original_aspect_ratio=increase,crop={w}:{h},setsar=1,"
                             f"drawtext=text='{int(p[0])} m {k} {word}':x=8:y=8:fontsize=22:fontcolor=white:box=1:boxcolor=black@0.6[v{n}]")
                spots.append(f"{(c % 3) * w}_{((c // 3) * len(kinds) + r) * h}")
                n += 1
        name = os.path.join(out, f"{int(rows[i][0]):04d}.jpg")
        graph = ";".join(chain) + ";" + "".join(f"[v{k}]" for k in range(n)) + f"xstack=inputs={n}:layout={'|'.join(spots)}"
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y"] + inputs + ["-filter_complex", graph, "-frames:v", "1", "-q:v", "3", name], check=True)
        made.append(name)
    print(f"race_street: {len(made)} sheets in {os.path.relpath(out, ROOT)}")
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("job", choices=["shoot", "photos", "sheets"])
    ap.add_argument("course")
    ap.add_argument("--name", default="now")
    ap.add_argument("--before", default="")
    ap.add_argument("--step", type=float, default=20.0)
    ap.add_argument("--from", dest="start", type=float, default=0.0)
    ap.add_argument("--to", type=float, default=9999.0)
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--clock", default="13:00")
    ap.add_argument("--time", default="", help="day, dusk or night (the game's --time)")
    ap.add_argument("--quality", default="high")
    ap.add_argument("--timeout", type=float, default=900.0)
    ap.add_argument("--many", action="store_true")
    a = ap.parse_args()
    return {"shoot": shoot, "photos": photos, "sheets": sheets}[a.job](a)


if __name__ == "__main__":
    sys.exit(main())
