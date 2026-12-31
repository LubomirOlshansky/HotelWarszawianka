"""One place of a still-shot reel from F's screenshot to the film: its state file, a fast bake, two stills.

Usage:
    python3 -I tools/still_place.py new STATE.md SHOT.png --name="Plac Zamkowy"   # a state file with the camera filled in
    python3 -I tools/still_place.py check STATE.md [STATE.md ...]                 # what is done, what is claimed too early
    python3 -I tools/still_place.py film STATE.md                                 # may this checkout be filmed? exit 1 = no
    python3 -I tools/still_place.py bake STATE.md                                 # only the sectors the game loads for this frame
    python3 -I tools/still_place.py shot STATE.md OUT_DIR [--season=summer|winter|both] [--quality=high] [--frames=90]
    python3 -I tools/still_place.py take STATE.md CAST OUT_DIR [--season=summer|winter] [--date=20260915] [--open=1.5] [--seconds=8] [--rough]
    python3 -I tools/still_place.py --selftest

Skill `still-reel` leads. STATE.md is /mnt/project-files/place-reels/SLUG/state.md: the camera, one row a stage, one
row a part (a pull request each). A new thread, the reels page and `film` read the same file, so it is
the one place that says how far a place is.

`check` compares the file with origin/main: a part counts as in the game only when its pull request's
number stands in main's log ("(#1234)", as our squash merges write it). Stage 5 can't be done while a part is
missing, and no film stage before stage 5. Run `git fetch origin main` first.

`film` is `check` plus: this checkout is a commit of origin/main with no local change under game/. Why (2026-12-24):
Karowa was filmed from a joined branch, its park, garden and small fixes never reached the game, and F found that.

`bake` runs a copy of bake_city.gd that keeps only the sectors the game loads for it (minutes instead of about 20) and
marks the city as partly built, so check_map_data.py and verify.sh still ask for the whole bake. It needs
tools/bake_sectors.py run first and GODOT set when godot is not on the path. Before it this was a scratch copy
in every place thread.

`shot` renders F's exact frame at 1080x1920 from that bake, in summer, in winter, or both: the winter picture
from the first day on shows what the place still lacks (a terrace in the snow, a Christmas tree in August).
Skaters and crowds need --frames=150. About two minutes a picture in the cloud.

`take` films CAST (game/data/still_reels/CAST.json) from the loop's second --open and cuts hard after --seconds. The real take is for the
Mac: `film` must pass, Max, 1080x1920 drawn double, a lossless CAST-master.mkv and one CRF 14 CAST-take.mp4 without sound. --rough is the
draft in the cloud: 540x960, 6 pictures a second, low quality, any branch. A take with a layout fault, a parking bay that isn't
free, the wrong size or missing or repeated pictures is refused. So is one that leaves the cast's "take" seconds: past them nothing was
checked and movers run out (24 December 2026: a whole parade vanished three pictures before the end). Such a cast needs --open=0.
"""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.dirname(HERE)
SECTORS = os.path.join(ROOT, "game", "map", "sectors")

STAGES = ["Frame read", "Houses and ground built", "Houses and small things checked again", "Moving draft",
          "In the game", "Summer reel filmed", "Winter reel filmed"]
STATES = ("open", "doing", "waiting", "done")
IN_GAME, FIRST_FILM = 5, 6
# Fridays: at weekends the game leaves the office windows dark.
SEASONS = {"summer": "--season=summer --date=20260828 --weather=clear",
           "winter": "--season=winter --date=20261218 --weather=clear"}
KEYS_LINE = "\t\tkeys.append(Vector2i(int(k[0]), int(k[1])))\n"
# sector_streamer.gd's LOAD_REACH less a sector, and its VIEW_GROW (m); the selftest compares them.
REACH_MORE, VIEW_GROW = 192.0, 128.0
LOWEST, TALL = -45.0, 90.0  # m: under any ground, and over any low sector's roofs
PARTIAL = "only the sectors of one frame (tools/still_place.py bake)"


def template(name, camera):
    rows = "\n".join("| %d %s | open | | | |" % (i + 1, s) for i, s in enumerate(STAGES))
    return ("# %s: state\n\ncamera: %s\n\n| stage | state | date | PR or file | waits for |\n| --- | --- | --- | --- | --- |\n%s\n\n"
            "## Parts\n\nEvery branch with something of this place, a row the hour it starts. PR as #1234.\n\n"
            "| part | PR | branch |\n| --- | --- | --- |\n\n## F's words\n\n" % (name, camera, rows))


def table(text, first):
    """The rows under the header whose first cell is FIRST."""
    out, on = [], False
    for line in text.splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")] if line.strip().startswith("|") else []
        if not cells:
            on = False
        elif cells[0].lower() == first:
            on = True
        elif on and not set(cells[0]) <= set("- :"):
            out.append(cells + [""] * (5 - len(cells)))
    return out


def read(text):
    m = re.search(r"^camera:\s*(--.+)$", text, re.M)
    return {"camera": m.group(1).strip() if m else "", "stages": table(text, "stage"), "parts": table(text, "part")}


def problems(state, merged, folder=None):
    """What the file claims and can't be true. MERGED: the pull request numbers in main's log."""
    bad = []
    if not state["camera"]:
        bad.append("no 'camera: --cam=...' line")
    at = {}
    for row in state["stages"]:
        m = re.match(r"(\d)\b", row[0])
        if not m or not 1 <= int(m.group(1)) <= len(STAGES):
            bad.append("unknown stage '%s'" % row[0])
        elif row[1].lower() not in STATES:
            bad.append("stage %s is '%s', not one of %s" % (m.group(1), row[1], ", ".join(STATES)))
        else:
            at[int(m.group(1))] = row[1].lower()
            if row[1].lower() == "waiting" and not row[4]:
                bad.append("stage %s waits, but not for whom or what" % m.group(1))
    for i in range(1, len(STAGES) + 1):
        if i not in at:
            bad.append("stage %d (%s) has no row" % (i, STAGES[i - 1]))
    missing = missing_parts(state, merged)
    if at.get(IN_GAME) == "done" and missing:
        bad.append("stage 5 is done, but not on main: " + ", ".join(missing))
    if at.get(IN_GAME) != "done":
        bad += ["stage %d is filmed before stage 5, everything on main" % i
                for i in range(FIRST_FILM, len(STAGES) + 1) if at.get(i) == "done"]
    for stage, name in ((3, "passes.md"), (4, "life.md")):
        if folder and at.get(stage) == "done" and not os.path.exists(os.path.join(folder, name)):
            bad.append("stage %d is done without %s" % (stage, name))
    return bad


def missing_parts(state, merged):
    out = []
    for row in state["parts"]:
        numbers = [int(n) for n in re.findall(r"#(\d+)", row[1])]
        if not numbers or any(n not in merged for n in numbers):
            out.append("%s (%s)" % (row[0], row[1] or "no PR"))
    return out


def git(*args):
    return subprocess.run(["git", "-C", ROOT, *args], capture_output=True, text=True)


def merged_numbers():
    log = git("log", "origin/main", "--format=%s")
    if log.returncode:
        sys.exit("still_place: no origin/main here: git fetch origin main")
    return {int(n) for n in re.findall(r"\(#(\d+)\)$", log.stdout, re.M)}


def film_problems(state, merged, folder):
    bad = problems(state, merged, folder)
    bad += ["not on main: " + p for p in missing_parts(state, merged)]
    if not state["parts"]:
        bad.append("the Parts table is empty, so nothing says what this place is made of")
    if git("merge-base", "--is-ancestor", "HEAD", "origin/main").returncode:
        bad.append("this checkout is not a commit of origin/main")
    dirty = git("status", "--porcelain", "--untracked-files=no", "--", "game").stdout.strip()
    if dirty:
        bad.append("local changes under game/: " + dirty.splitlines()[0].strip())
    return bad


def sectors_of(cam, keys, size, tops=None):
    """Every sector the game asks for with this camera, by sector_streamer.gd's own two rules: its square lies within
    LOAD_REACH of the camera's focus, or its box (ground to tallest roof, VIEW_GROW wider) meets the frame. TOPS: a
    sector's tallest roof. Not only what the frame shows: one missing file is asked for again every other picture, and no
    sector behind it in the queue loads (the footbridge, 25 December 2026)."""
    out, reach = [], size + REACH_MORE
    half_w, half_h = cam.size * cam.ratio / 2, cam.size / 2
    for i, j in keys:
        x0, z0 = i * size, j * size
        near = x0 - reach < cam.f[0] < x0 + size + reach and z0 - reach < cam.f[2] < z0 + size + reach
        lo = (x0 - VIEW_GROW, LOWEST, z0 - VIEW_GROW)
        hi = (x0 + size + VIEW_GROW, max(TALL, (tops or {}).get((i, j), 0.0)), z0 + size + VIEW_GROW)
        seen = True
        for axis, half in ((cam.right, half_w), (cam.up, half_h)):
            ends = [sorted((n * (a - f), n * (b - f))) for n, a, b, f in zip(axis, lo, hi, cam.f)]
            seen = seen and sum(e[0] for e in ends) <= half and sum(e[1] for e in ends) >= -half
        if near or seen:
            out.append((i, j))
    return out


def tops_of(keys):
    """The tallest house of each sector over the map's zero (m), with room for the hill it stands on."""
    tops = {}
    for i, j in keys:
        with open(os.path.join(SECTORS, "%d_%d.json" % (i, j))) as f:
            tops[(i, j)] = max((float(b.get("h", 0)) for b in json.load(f).get("buildings", [])), default=0.0) + 40.0
    return tops


def missing_sectors(log):
    """The sectors the game asked for and did not find."""
    return sorted(set(re.findall(r"Cannot open file 'res://map/sectors/s_(-?\d+_-?\d+)\.scn'", log)))


def near_script(source, keys):
    """bake_city.gd for these sectors only."""
    if source.count(KEYS_LINE) != 1:
        sys.exit("still_place: bake_city.gd fills its sector list differently now: fix KEYS_LINE")
    picks = ", ".join("Vector2i(%d, %d)" % k for k in keys)
    return source.replace(KEYS_LINE, "\t\tif Vector2i(int(k[0]), int(k[1])) in [%s]:\n\t%s" % (picks, KEYS_LINE))


def godot(args, log):
    """Godot with a renderer; in the cloud that is a virtual screen and the software Vulkan driver."""
    env, cmd = dict(os.environ), [os.environ.get("GODOT", "godot")]
    if not shutil.which(cmd[0]):
        sys.exit("still_place: no '%s': set GODOT to the 4.7.2 binary" % cmd[0])
    if sys.platform.startswith("linux") and not env.get("DISPLAY"):
        cmd = ["xvfb-run", "-a", "-s", "-screen 0 1280x2000x24"] + cmd
        if os.path.exists("/opt/lavapipe/lvp_icd.json"):
            env.setdefault("VK_ICD_FILENAMES", "/opt/lavapipe/lvp_icd.json")
    os.makedirs(os.path.dirname(log), exist_ok=True)
    with open(log, "w") as f:
        return subprocess.run(cmd + ["--path", os.path.join(ROOT, "game")] + args, stdout=f, stderr=subprocess.STDOUT, env=env).returncode


def bake(state):
    import reel_frame
    try:
        with open(os.path.join(ROOT, "game", "map", "index.json")) as f:
            index = json.load(f)["sectors"]
    except FileNotFoundError:
        sys.exit("still_place: no game/map/index.json: run python3 -I tools/bake_sectors.py")
    every = [(int(k[0]), int(k[1])) for k in index["keys"]]
    keys = sectors_of(reel_frame.cam_from_flags(state["camera"], 0.5625), every, index["size"], tops_of(every))
    if not keys:
        sys.exit("still_place: the camera sees no sector of the map")
    print("still_place: %d of %d sectors: %s" % (len(keys), len(index["keys"]), " ".join("%d_%d" % k for k in keys)))
    build = os.path.join(ROOT, "build", "still_place")
    os.makedirs(build, exist_ok=True)
    script, log = os.path.join(build, "bake_near.gd"), os.path.join(build, "bake.log")
    with open(os.path.join(ROOT, "game", "tools", "bake_city.gd")) as f:
        text = near_script(f.read(), keys)
    with open(script, "w") as f:
        f.write(text)
    stamp = os.path.join(SECTORS, "city.stamp")
    if os.path.exists(stamp):
        os.remove(stamp)
    godot(["--resolution", "320x180", "--script", script, "--quit-after", "36000", "--", "--nosave"], log)
    with open(log) as f:
        if "bake_city: OK" not in f.read():
            sys.exit("still_place: the bake failed, see " + log)
    with open(stamp) as f:
        data = json.load(f)
    data["split"] = PARTIAL
    with open(stamp, "w") as f:
        json.dump(data, f, indent=1, sort_keys=True)
    print("still_place: baked. Whole-city checks need the whole bake again (tools/setup_map.sh)")


def shot(state, out, season, quality, frames):
    if not os.path.exists(os.path.join(SECTORS, "city.stamp")):
        sys.exit("still_place: no prebuilt city: run the bake first")
    view = re.sub(r"--(?:season|date|weather|lines|camview)=\S+", "", state["camera"])
    bad = 0
    for name in (("summer", "winter") if season == "both" else (season,)):
        folder = os.path.join(os.path.abspath(out), name)
        os.makedirs(folder, exist_ok=True)
        args = ["--resolution", "1080x1920", "--fixed-fps", "60", "--quit-after", "2000", "--", "--nosave", "--nohud", "--notitle", "--no-touch",
                "--prebuilt", "--governor=off", "--quality=" + quality, "--lines=1920", "--camview=0", "--shots=%d" % frames, "--out=" + folder]
        godot(args + view.split() + SEASONS[name].split(), os.path.join(folder, "shot.log"))
        done = [f for f in os.listdir(folder) if f.endswith(".png")]
        with open(os.path.join(folder, "shot.log"), errors="replace") as f:
            lost = missing_sectors(f.read())
        if lost:
            print("still_place: %s: FAIL, sectors not baked: %s" % (name, " ".join(lost)))
        bad += not done or bool(lost)
        print("still_place: %s: %s" % (name, os.path.join(folder, done[0]) if done else "NO PICTURE, see %s/shot.log" % folder))
    return bad


def take(state, cast, out, season, first, seconds, rough, date=""):
    """The film of one cast: pictures from the Movie Maker, checked, then one lossless master and one encode."""
    spec_path = os.path.join(ROOT, "game", "data", "still_reels", cast + ".json")
    if not os.path.exists(spec_path):
        sys.exit("still_place: no cast file " + spec_path)
    with open(spec_path) as f:
        spec = json.load(f)
    outside = window_problem(spec, first, seconds)
    if outside:
        sys.exit("still_place: " + outside)
    if not os.path.exists(os.path.join(SECTORS, "city.stamp")):
        sys.exit("still_place: no prebuilt city: run the bake first")
    from safe_rm import safe_rmtree
    override = os.path.join(ROOT, "game", "override.cfg")
    if os.path.exists(override):
        sys.exit("still_place: game/override.cfg exists, move it away first")
    out = os.path.abspath(out)
    pictures, log = os.path.join(out, cast + ".frames"), os.path.join(out, cast + ".log")
    os.makedirs(out, exist_ok=True)
    safe_rmtree(pictures, out, ignore_errors=True)
    os.makedirs(pictures)
    fps, lead_s = (6 if rough else 30), 4
    w, h = (540, 960) if rough else (1080, 1920)
    lead, body, loop = lead_s * fps, round(seconds * fps), spec["frames"] / spec["fps"]
    view = re.sub(r"--(?:season|date|weather|lines|camview)=\S+", "", state["camera"])
    # Movie Maker writes the boot frames as well. Leave room for them, then trim from the reel's own start.
    args = ["--rendering-method", "forward_plus", "--fixed-fps", str(fps), "--quit-after", str(lead + body + 8),
            "--write-movie", os.path.join(pictures, "f.png"), "--", "--nosave", "--notitle", "--nohud", "--no-touch", "--no-input", "--prebuilt",
            "--governor=off", "--quality=" + ("low" if rough else "max"), "--lines=%d" % h, "--camview=0", "--no-traffic", "--people=0", "--crowd=0",
            "--bikes=0", "--life=0", "--place-scenes=0", "--no-parodies", "--reel=still,%s,%.3f" % (cast, (first - lead_s) % loop)]
    if not rough:
        os.environ["AW_SS"] = "2"
    try:
        # macOS clamps a 1920-tall window: the picture is full size and only the window is half of it.
        # always_on_top: macOS draws nothing for a covered window, so every picture is the same (25 December 2026: 239 of 240).
        with open(override, "w") as f:
            f.write("[display]\nwindow/size/viewport_width=%d\nwindow/size/viewport_height=%d\nwindow/size/window_width_override=540\n"
                    "window/size/window_height_override=960\nwindow/size/always_on_top=true\nwindow/stretch/mode=\"viewport\"\n" % (w, h))
        godot(args + view.split() + (re.sub(r"--date=\S+", "--date=" + date, SEASONS[season]) if date else SEASONS[season]).split(), log)
    finally:
        os.remove(override)
    with open(log, errors="replace") as f:
        text = f.read()
    names = sorted(n for n in os.listdir(pictures) if n.endswith(".png"))
    roll = rolling_picture(text)
    start = lead + (roll if roll is not None else 0)
    bad = take_problems(text, len(spec.get("clear", [])), (w, h), len(names), start + body)
    if roll is None:
        bad.append("the reel did not say which picture it started on")
    if not bad:
        bad = repeated([os.path.join(pictures, n) for n in names[start:start + body]])
    if bad:
        for b in bad:
            print("  FAIL " + b)
        sys.exit("still_place: take refused, see " + log)
    digits = len(names[0]) - len("f.png")
    source = ["-framerate", str(fps), "-start_number", str(int(names[start][1:-4])), "-i", os.path.join(pictures, "f%%0%dd.png" % digits), "-frames:v", str(body)]
    master, film = os.path.join(out, cast + "-master.mkv"), os.path.join(out, cast + ("-rough.mp4" if rough else "-take.mp4"))
    if rough:
        run_ffmpeg(source + ["-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "20", film])
    else:
        run_ffmpeg(source + ["-c:v", "libx264rgb", "-qp", "0", "-preset", "fast", master])
        run_ffmpeg(["-i", master, "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p", "-c:v", "libx264", "-preset", "veryslow", "-crf", "14",
                    "-maxrate", "23M", "-bufsize", "46M", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
                    "-movflags", "+faststart", "-an", film])
    safe_rmtree(pictures, out, ignore_errors=True)
    print("still_place: %d pictures, %s" % (body, film))


def window_problem(spec, first, seconds):
    """Why this start and length don't fit the seconds the cast is set up for, or an empty text."""
    start, end = spec.get("take", (0, spec["frames"] / spec["fps"]))
    if "take" not in spec or (start <= first and first + seconds <= end + 1e-6):
        return ""
    return ("the cast is set up for seconds %g to %g, this take shows %g to %g: " % (start, end, first, first + seconds)
            + ("use --open=%g to --open=%g" % (start, round(end - seconds, 3)) if end - start >= seconds else "a take of %g s doesn't fit" % seconds))


def run_ffmpeg(args):
    if subprocess.run(["ffmpeg", "-v", "error", "-y"] + args).returncode:
        sys.exit("still_place: ffmpeg failed")


def rolling_picture(log):
    """The zero-based Movie Maker picture on which the rig's clock starts."""
    match = re.search(r"^still reel: second [\d.]+ of the loop is frame (\d+), drawn at x", log, re.M)
    return int(match[1]) if match else None


def take_problems(log, bays, size, pictures, wanted):
    bad = []
    if "still reel: layout OK" not in log:
        bad.append("the cast's layout check is not OK")
    free = len(re.findall(r"still reel: the bay at .* is free", log))
    if free != bays:
        bad.append("%d of %d parking bays are free" % (free, bays))
    if not {"image %dx%d" % size, "image %dx%d" % size[::-1]} & set(re.findall(r"image \d+x\d+", log)):
        bad.append("the log has no 'image %dx%d'" % size)
    if missing_sectors(log):
        bad.append("sectors not baked: %s (run bake again)" % " ".join(missing_sectors(log)))
    if "gles3" in log.lower():
        bad.append("drawn by GLES3, not Vulkan or Metal")
    if pictures < wanted:
        bad.append("%d pictures of %d" % (pictures, wanted))
    return bad


def repeated(paths):
    seen, same = set(), 0
    for p in paths:
        with open(p, "rb") as f:
            d = hashlib.md5(f.read()).digest()
        same += d in seen
        seen.add(d)
    return ["%d repeated pictures (on a Mac: was the window covered, or the screen locked?)" % same] if same else []


def selftest():
    text = template("Test", "--cam=0,0,0 --yaw=0 --pitch=-30 --size=200")
    s = read(text)
    assert s["camera"].startswith("--cam=0,0,0") and len(s["stages"]) == len(STAGES) and s["parts"] == []
    assert problems(s, set()) == []

    def with_(changes, parts=""):
        t = text.replace("| part | PR | branch |\n| --- | --- | --- |\n", "| part | PR | branch |\n| --- | --- | --- |\n" + parts)
        for i, state in changes.items():
            t = t.replace("| %d %s | open |" % (i, STAGES[i - 1]), "| %d %s | %s |" % (i, STAGES[i - 1], state))
        return read(t)
    park = "| houses | #12 | a |\n| park | | b |\n"
    assert any("park" in p for p in problems(with_({5: "done"}, park), {12}))
    assert problems(with_({5: "done"}, park.replace("| |", "| #13 |")), {12, 13}) == []
    assert any("#13" in p for p in problems(with_({5: "done"}, park.replace("| |", "| #13 |")), {12}))
    assert any("before stage 5" in p for p in problems(with_({6: "done"}), set()))
    assert any("not for whom" in p for p in problems(with_({2: "waiting"}), set()))
    assert any("not one of" in p for p in problems(with_({2: "ready"}), set()))
    assert any("life.md" in p for p in problems(with_({4: "done"}), set(), HERE))
    import reel_frame
    keys = [(i, j) for i in range(-4, 4) for j in range(-4, 4)]
    straight = sectors_of(reel_frame.cam_from_flags("--cam=256,0,256 --yaw=0 --pitch=-89 --size=300", 0.5625), keys, 512)
    assert straight == [(i, j) for i in (-1, 0, 1) for j in (-1, 0, 1)], straight
    low = "--cam=256,0,256 --yaw=0 --pitch=-15 --size=300"
    seen = sectors_of(reel_frame.cam_from_flags(low, 0.5625), keys, 512)
    assert (0, -2) in seen and (0, 2) in seen and (3, 0) not in seen and (0, 3) not in seen, seen
    assert (0, 3) in sectors_of(reel_frame.cam_from_flags(low, 0.5625), keys, 512, {(0, 3): 400.0})  # a tower below the frame
    bridge = "--cam=224.96,-21.09,-1471.46 --yaw=305.31 --pitch=-16.00 --size=274.36"
    keys = [(i, j) for i in range(-7, 5) for j in range(-6, 4)]
    assert {(-1, -4), (1, -3)} <= set(sectors_of(reel_frame.cam_from_flags(bridge, 0.5625), keys, 512))
    with open(os.path.join(ROOT, "game", "scripts", "sector_streamer.gd")) as f:
        streamer = f.read()
    assert "LOAD_REACH := SECTOR + %.1f\n" % REACH_MORE in streamer and "VIEW_GROW := %.1f\n" % VIEW_GROW in streamer
    with open(os.path.join(ROOT, "game", "tools", "bake_city.gd")) as f:
        out = near_script(f.read(), [(1, -2)])
    assert "in [Vector2i(1, -2)]:\n\t\t\tkeys.append(" in out
    good = "still reel: layout OK\nstill reel: the bay at 1.0, 2.0 is free\nquality: Max x1 \u00b7 image 1920x1080\n"
    assert take_problems(good, 1, (1080, 1920), 360, 360) == []
    assert rolling_picture(good) is None
    assert rolling_picture(good + "still reel: second 22.00 of the loop is frame 3, drawn at x2\n") == 3
    lost = good + "ERROR: Cannot open file 'res://map/sectors/s_-1_-4.scn'.\n"
    assert take_problems(lost, 1, (1080, 1920), 360, 360) == ["sectors not baked: -1_-4 (run bake again)"]
    assert len(take_problems(good, 2, (540, 960), 300, 360)) == 3
    cast = {"frames": 733, "fps": 30, "take": [0.0, 8.2]}
    assert "--open=0 to --open=0.2" in window_problem(cast, 1.5, 8) and window_problem(cast, 0, 8) == ""
    assert "doesn't fit" in window_problem(cast, 0, 9) and window_problem({"frames": 733, "fps": 30}, 20, 8) == ""
    print("still_place selftest: OK")


def load(path):
    with open(path) as f:
        return read(f.read())


def main(argv):
    if "--selftest" in argv:
        return selftest()
    opts = dict(a[2:].split("=", 1) for a in argv if a.startswith("--") and "=" in a)
    args = [a for a in argv if not a.startswith("--")]
    if len(args) < 2 or args[0] not in ("new", "check", "film", "bake", "shot", "take") or len(args) != {"new": 3, "shot": 3, "take": 4}.get(args[0], len(args)):
        sys.exit(__doc__)
    if args[0] == "new":
        import promo_shot
        s = promo_shot.read(promo_shot.Img(args[2]))
        if s is None:
            sys.exit("still_place: no camera stamp on the screenshot (tools/promo_shot.py says why)")
        with open(args[1], "x") as f:
            f.write(template(opts.get("name", os.path.basename(os.path.dirname(os.path.abspath(args[1])))), promo_shot.flags(s)))
        print("still_place: wrote " + args[1])
    elif args[0] in ("check", "film"):
        merged, bad = merged_numbers(), 0
        for path in args[1:]:
            state, folder = load(path), os.path.dirname(os.path.abspath(path))
            found = problems(state, merged, folder) if args[0] == "check" else film_problems(state, merged, folder)
            now = [r[0] + ": " + r[1] for r in state["stages"] if r[1].lower() in ("doing", "waiting")]
            done = [r[0][0] for r in state["stages"] if r[1].lower() == "done"]
            print("%s  done %s; %s" % (path, " ".join(done) or "nothing", "; ".join(now) or "nothing going on"))
            for p in found:
                print("  FAIL " + p)
            bad += len(found)
        if args[0] == "film":
            print("still_place: " + ("do NOT film" if bad else "OK to film"))
        return sys.exit(1 if bad else 0)
    elif args[0] == "bake":
        bake(load(args[1]))
    elif args[0] == "take":
        rough, season, state = "--rough" in argv, opts.get("season", "summer"), load(args[1])
        if season not in SEASONS:
            sys.exit("still_place: --season=summer or winter")
        bad = [] if rough else film_problems(state, merged_numbers(), os.path.dirname(os.path.abspath(args[1])))
        if bad:
            sys.exit("still_place: do NOT film:\n  " + "\n  ".join(bad))
        take(state, args[2], args[3], season, float(opts.get("open", "1.5")), float(opts.get("seconds", "8")), rough, opts.get("date", ""))
    else:
        season = opts.get("season", "both")
        if season not in ("summer", "winter", "both"):
            sys.exit("still_place: --season=summer, winter or both")
        sys.exit(1 if shot(load(args[1]), args[2], season, opts.get("quality", "high"), int(opts.get("frames", "90"))) else 0)


if __name__ == "__main__":
    main(sys.argv[1:])
