"""One place of a still-shot reel from F's screenshot to the film: its state file, a fast bake, two stills.

Usage:
    python3 -I tools/still_place.py new STATE.md SHOT.png --name="Plac Zamkowy"   # a state file with the camera filled in
    python3 -I tools/still_place.py check STATE.md [STATE.md ...]                 # what is done, what is claimed too early
    python3 -I tools/still_place.py film STATE.md                                 # may this checkout be filmed? exit 1 = no
    python3 -I tools/still_place.py bake STATE.md                                 # only the sectors this frame sees
    python3 -I tools/still_place.py shot STATE.md OUT_DIR [--season=summer|winter|both] [--quality=high] [--frames=90]
    python3 -I tools/still_place.py --selftest

Skill `still-reel` leads. STATE.md is /mnt/project-files/place-reels/SLUG/state.md: the camera, one row a stage, one
row a part (a pull request each). A new thread, the reels page and `film` read the same file, so it is
the one place that says how far a place is.

`check` compares the file with origin/main: a part counts as in the game only when its pull request's
number stands in main's log ("(#1234)", as our squash merges write it). Stage 5 can't be done while a part is
missing, and no film stage before stage 5. Run `git fetch origin main` first.

`film` is `check` plus: this checkout is a commit of origin/main with no local change under game/. Why (2026-12-24):
Karowa was filmed from a joined branch, its park, garden and small fixes never reached the game, and F found that.

`bake` runs a copy of bake_city.gd that keeps only the sectors in the frame (minutes instead of about 20) and
marks the city as partly built, so check_map_data.py and verify.sh still ask for the whole bake. It needs
tools/bake_sectors.py run first and GODOT set when godot is not on the path. Before it this was a scratch copy
in every place thread.

`shot` renders F's exact frame at 1080x1920 from that bake, in summer, in winter, or both: the winter picture
from the first day on shows what the place still lacks (a terrace in the snow, a Christmas tree in August).
Skaters and crowds need --frames=150. About two minutes a picture in the cloud.
"""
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
TALL = 90.0  # m of house over the ground that may reach into the frame from below it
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


def sectors_of(cam, keys, size):
    """The sectors with ground, or a house up to TALL, inside the frame (a tenth wider, for shadows)."""
    out, n = [], 8
    for i, j in keys:
        hit = False
        for a in range(n + 1):
            for b in range(n + 1):
                x, z = (i + a / n) * size, (j + b / n) * size
                for y in (-15.0, 0.0, TALL / 2, TALL):
                    c, r, _ = cam.project(x, cam.f[1] + y, z)
                    hit = hit or (-0.1 * cam.w <= c <= 1.1 * cam.w and -0.1 * cam.h <= r <= 1.1 * cam.h)
        if hit:
            out.append((i, j))
    return out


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
    keys = sectors_of(reel_frame.cam_from_flags(state["camera"], 0.5625), [(int(k[0]), int(k[1])) for k in index["keys"]], index["size"])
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
        bad += not done
        print("still_place: %s: %s" % (name, os.path.join(folder, done[0]) if done else "NO PICTURE, see %s/shot.log" % folder))
    return bad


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
    assert straight == [(0, 0)], straight
    low = sectors_of(reel_frame.cam_from_flags("--cam=256,0,256 --yaw=0 --pitch=-15 --size=300", 0.5625), keys, 512)
    assert (0, 0) in low and (0, -1) in low and (0, 1) in low and (3, 0) not in low, low
    with open(os.path.join(ROOT, "game", "tools", "bake_city.gd")) as f:
        out = near_script(f.read(), [(1, -2)])
    assert "in [Vector2i(1, -2)]:\n\t\t\tkeys.append(" in out
    print("still_place selftest: OK")


def load(path):
    with open(path) as f:
        return read(f.read())


def main(argv):
    if "--selftest" in argv:
        return selftest()
    opts = dict(a[2:].split("=", 1) for a in argv if a.startswith("--") and "=" in a)
    args = [a for a in argv if not a.startswith("--")]
    if len(args) < 2 or args[0] not in ("new", "check", "film", "bake", "shot") or (args[0] in ("new", "shot") and len(args) != 3):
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
    else:
        season = opts.get("season", "both")
        if season not in ("summer", "winter", "both"):
            sys.exit("still_place: --season=summer, winter or both")
        sys.exit(1 if shot(load(args[1]), args[2], season, opts.get("quality", "high"), int(opts.get("frames", "90"))) else 0)


if __name__ == "__main__":
    main(sys.argv[1:])
