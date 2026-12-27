"""The gate a reel passes before F sees it: what F kept sending back, as far as a machine can measure it.

Usage:
    python3 -I tools/reel_check.py VIDEO.mp4 --type=place|event|night|gameplay|before-after [--draft] [--no-song] [--out=DIR]
    python3 -I tools/reel_check.py --selftest

Counted in 15 reel threads (docs/research/2026-12-26-reel-rounds.md): the same few faults came back in reel after reel.

    FAIL    not 1080x1920 at 30 a second, longer or shorter than its type, no sound or a quiet first second,
            a picture that stands still, a start in which nothing moves
    LOOK    something vanishes or pops up in one step, a shot much brighter or darker than the others, a picture
            softer than its size. Open the sheet and answer; a title that comes in is a suspect too.

    --draft    a small, soft or silent picture is only a LOOK (drafts, never the film)
    --no-song  the song is added in Instagram: a silent file is right

It writes to DIR (default build/reel/check/NAME): report.md; first.jpg, the first two seconds at phone size;
shots.jpg, the middle of every shot; suspects.jpg, a row for each suspect: the same spot six pictures before,
two before, one before, just after and six after. Exit 1 on a FAIL.

How a vanishing car is found: every small square of a picture is looked for near its old place in the next one,
and the other way round. A clump of squares that finds nothing, where its neighbours in time all did, is something
that went or came in one step. It found the van at 0:21 of the night reel's FINAL-d (F asked about it twice) and nothing in
the finished Zamek Ujazdowski reel. Captions, fireworks and strobes come in one step too and fill the list, so give it the cut
without words, and read a fireworks shot by eye. It does NOT find a slow fade, a small thing in a fast shot, or a car that a cut hides: skill `reel-check` says what the eye does.
Needs ffmpeg and numpy. A 25 second reel takes about a minute on four cores.
"""
import json
import os
import re
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# Seconds, least and most. F: Karowa "8 seconds", New Year "up to 10", the rally "10 to 12"; the night reel follows its song.
LENGTHS = {"place": (6, 10), "event": (6, 12), "night": (6, 30), "gameplay": (6, 14), "before-after": (5, 14)}
FPS = 30
W, H = 180, 320             # the size at which things are followed
BLOCK, REACH = 6, 5         # a square's side, and how far it may have moved from one picture to the next
AROUND = 6                  # pictures before and after that say what is normal for a square
GONE = 14.0                 # how much worse than normal a square's best match must be
CLUMP = 3                   # squares; a car seen from the reel's usual height covers 6 to 20
MOST = 12                   # suspects shown
SOFT = 1.8                  # percent of the detail in the finest pixels: our full-size takes have 7 to 38, blown up from half size 0.8 to 1.9


def run(args):
    return subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)


def facts(path):
    """Size, pace, length and whether there is sound."""
    d = json.loads(run(["ffprobe", "-v", "error", "-show_entries", "stream=codec_type,width,height,avg_frame_rate:format=duration",
                        "-of", "json", path]).stdout)
    v = next(s for s in d["streams"] if s["codec_type"] == "video")
    a, b = v["avg_frame_rate"].split("/")
    return {"w": v["width"], "h": v["height"], "fps": float(a) / float(b), "s": float(d["format"]["duration"]),
            "sound": any(s["codec_type"] == "audio" for s in d["streams"])}


def loudness(path, seconds=None):
    """Mean level in dB, of the whole or of the first `seconds`."""
    err = run(["ffmpeg", "-hide_banner", "-i", path] + (["-t", str(seconds)] if seconds else []) +
              ["-vn", "-af", "volumedetect", "-f", "null", "-"]).stderr.decode("utf-8", "replace")
    m = re.search(r"mean_volume: (-?[\d.]+|-inf)", err)
    return -120.0 if m is None or m.group(1) == "-inf" else float(m.group(1))


def frames_of(path):
    """The video, small and slightly blurred, as (n, 3, H, W)."""
    import numpy as np
    raw = run(["ffmpeg", "-v", "error", "-i", path, "-vf", "fps=%d,scale=%d:%d:flags=area,gblur=sigma=0.7,format=yuv444p" % (FPS, W, H),
               "-f", "rawvideo", "-"]).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, 3, H, W)


def squares(a):
    rows, cols = H // BLOCK, W // BLOCK
    return a[:rows * BLOCK, :cols * BLOCK].reshape(rows, BLOCK, cols, BLOCK).sum((1, 3))


def unmatched(a, b):
    """For each square of `a`: how far its best match within REACH in `b` is off, per pixel."""
    import numpy as np
    a = a.astype(np.int16)
    b = np.pad(b.astype(np.int16), ((0, 0), (REACH, REACH), (REACH, REACH)), mode="edge")
    best = np.full((H // BLOCK, W // BLOCK), 1e9, np.float32)
    for y in range(2 * REACH + 1):
        for x in range(2 * REACH + 1):
            np.minimum(best, squares(np.abs(a - b[:, y:y + H, x:x + W]).sum(0)), out=best)
    return best / (BLOCK * BLOCK)


def _both(chunk):
    """Worker: (went, came) for every pair of neighbours in a run of pictures."""
    return [(unmatched(a, b), unmatched(b, a)) for a, b in zip(chunk, chunk[1:])]


def matches(f):
    """Two arrays (n - 1, rows, cols): what of picture i is not in i + 1, and what of i + 1 was not in i."""
    import numpy as np
    n, jobs = len(f) - 1, os.cpu_count() or 1
    size = max(1, -(-n // (jobs * 2)))
    with ProcessPoolExecutor(jobs) as pool:
        pairs = [p for part in pool.map(_both, [f[i:min(i + size, n) + 1] for i in range(0, n, size)]) for p in part]
    return np.array([p[0] for p in pairs]), np.array([p[1] for p in pairs])


def cuts_of(f):
    """The picture numbers at which a new shot starts, 0 first."""
    import numpy as np
    step = np.array([np.abs(a.astype(np.int16) - b).mean() for a, b in zip(f, f[1:])])
    out = [0]
    for i, d in enumerate(step):
        near = np.concatenate([step[max(0, i - AROUND):i], step[i + 1:i + 1 + AROUND]])
        if d > 5.0 and len(near) and d > 3.0 * np.median(near) and i + 1 - out[-1] > 4:
            out.append(i + 1)
    return out, step


def spread(t):
    """Each square takes the largest value of itself and its eight neighbours."""
    import numpy as np
    p = np.pad(t, 1, mode="edge")
    return np.max([p[y:y + t.shape[0], x:x + t.shape[1]] for y in range(3) for x in range(3)], 0)


def clumps(hit):
    """The groups of touching squares, each as a list of (row, col)."""
    left = set(zip(*(k.tolist() for k in hit.nonzero())))
    out = []
    while left:
        todo, group = [left.pop()], []
        while todo:
            y, x = todo.pop()
            group.append((y, x))
            for q in [(y + j, x + k) for j in (-1, 0, 1) for k in (-1, 0, 1)]:
                if q in left:
                    left.remove(q)
                    todo.append(q)
        out.append(group)
    return out


def suspects_of(table, cuts, what):
    """The clumps in one of the two tables of `matches`: (score, picture, x, y, what), x and y as shares of the picture."""
    import numpy as np
    out = []
    wide = [spread(t) for t in table]
    for i in range(len(table)):
        if any(abs(i + 1 - c) <= 1 for c in cuts[1:]):
            continue
        first = max(c for c in cuts if c <= i)
        last = min([c - 1 for c in cuts if c > i] + [len(table)])
        near = [k for k in range(max(first, i - AROUND), min(last, i + AROUND + 1)) if k != i]
        if len(near) < 3:
            continue
        # Worse than at any moment around it: a person who walks behind a car goes over several pictures, a lamp blinks again.
        worse = table[i] - np.max([wide[k] for k in near], 0)
        hit = worse > GONE
        hit[0] = hit[-1] = False
        hit[:, 0] = hit[:, -1] = False           # what leaves over the edge may go
        groups = [g for g in clumps(hit) if len(g) >= CLUMP]
        if len(groups) > 3:                      # all over the picture: a flash or a fast camera, not a car
            continue
        for g in groups:
            y, x = sum(q[0] for q in g) / len(g), sum(q[1] for q in g) / len(g)
            out.append((float(sum(worse[q] for q in g)), i + 1, (x + 0.5) * BLOCK / W, (y + 0.5) * BLOCK / H, what))
    return out


def best_suspects(lists):
    """The strongest first; the same spot within a third of a second is told once."""
    out = []
    for s in sorted((s for l in lists for s in l), reverse=True):
        if all(abs(s[1] - o[1]) > 10 or abs(s[2] - o[2]) + abs(s[3] - o[3]) > 0.1 for o in out):
            out.append(s)
    return out[:MOST]


def detail(path, at):
    """How much of a picture's detail sits in its finest pixels, in percent: a picture blown up from half size has nearly none."""
    import numpy as np
    raw = run(["ffmpeg", "-v", "error", "-ss", "%.2f" % at, "-i", path, "-frames:v", "1", "-vf", "format=gray", "-f", "rawvideo", "-"]).stdout
    f = facts(path)
    return fineness(np.frombuffer(raw[:f["w"] * f["h"]], np.uint8).reshape(f["h"], f["w"]).astype(np.float32))


def fineness(g):
    import numpy as np
    p = np.abs(np.fft.rfft2(g - g.mean()))
    fy, fx = np.abs(np.fft.fftfreq(g.shape[0]))[:, None], np.fft.rfftfreq(g.shape[1])[None, :]
    r = np.maximum(fy, fx)
    return float(100.0 * (p[r > 0.27] ** 2).sum() / max((p[r > 0.06] ** 2).sum(), 1e-9))


def still_run(step):
    """The longest run of pictures that are the same, in seconds."""
    best = now = 0
    for d in step:
        now = now + 1 if d < 0.01 else 0
        best = max(best, now)
    return best / FPS


def judge(f, first_db, all_db, step, bright, fine, opt):
    """(faults, looks) as lines, from the measured numbers alone."""
    bad, look = [], []
    soft = look if opt["draft"] else bad
    if (f["w"], f["h"]) != (1080, 1920):
        soft.append("size %dx%d, wants 1080x1920" % (f["w"], f["h"]))
    if abs(f["fps"] - FPS) > 0.1:
        soft.append("%.0f pictures a second, wants %d" % (f["fps"], FPS))
    least, most = LENGTHS[opt["type"]]
    if not least <= f["s"] <= most + 0.1:
        bad.append("%.1f s long, wanted for '%s': %d to %d s" % (f["s"], opt["type"], least, most))
    if not f["sound"]:
        if not opt["song_later"]:
            soft.append("no sound track")
    elif first_db < -45.0 or first_db < all_db - 12.0:
        bad.append("the first second is quiet: %.0f dB, the whole %.0f dB" % (first_db, all_db))
    if still_run(step) >= 0.5:
        bad.append("the picture stands still for %.1f s (frozen take?)" % still_run(step))
    if len(step) > 15 and max(step[:15]) < 0.05:
        bad.append("nothing moves in the first half second")
    if fine < SOFT:
        look.append("soft picture: %.1f %% of the detail is in the finest pixels, a full-size take has 7 or more" % fine)
    mid = sorted(b for _, b in bright)[len(bright) // 2]
    for at, b in bright:
        if len(bright) > 2 and (b > 1.8 * mid or b < 0.5 * mid):
            look.append("the shot at %.1f s is much %s than the others" % (at, "brighter" if b > mid else "darker"))
    return bad, look


def sheets(path, out, cuts, n, sus):
    run(["ffmpeg", "-v", "error", "-y", "-i", path, "-t", "2", "-vf", "fps=4,scale=270:-2,tile=8x1", "-frames:v", "1", "-q:v", "3",
         os.path.join(out, "first.jpg")])
    mids = [(a + b) // 2 for a, b in zip(cuts, cuts[1:] + [n])]
    cols = min(6, len(mids))
    pick = "+".join("eq(n\\,%d)" % m for m in mids)
    run(["ffmpeg", "-v", "error", "-y", "-i", path, "-vf", "fps=%d,select='%s',scale=320:-2,tile=%dx%d" % (FPS, pick, cols, -(-len(mids) // cols)),
         "-frames:v", "1", "-q:v", "3", os.path.join(out, "shots.jpg")])
    rows = []
    for k, (_, i, x, y, _) in enumerate(sus):
        row = os.path.join(out, "row_%d.png" % k)
        start = max(0, i - 6)
        want = [max(0, i - 6), max(0, i - 2), i - 1, i, min(n - 1, i + 6)]
        run(["ffmpeg", "-v", "error", "-y", "-ss", "%.4f" % max(0.0, (start - 0.4) / FPS), "-i", path, "-vf",
             "fps=%d,select='%s',crop=iw/3:iw/3:%.4f*iw-iw/6:%.4f*ih-iw/6,scale=300:300,tile=5x1"
             % (FPS, "+".join("eq(n\\,%d)" % (w - start) for w in want), x, y), "-frames:v", "1", row])
        rows.append(row)
    if rows:
        run(["ffmpeg", "-v", "error", "-y"] + [a for r in rows for a in ("-i", r)] +
            (["-filter_complex", "vstack=inputs=%d" % len(rows)] if len(rows) > 1 else []) +
            ["-frames:v", "1", "-q:v", "3", os.path.join(out, "suspects.jpg")])
        for r in rows:
            os.remove(r)


def check(path, opt):
    out = opt["out"] or os.path.join(ROOT, "build", "reel", "check", os.path.splitext(os.path.basename(path))[0])
    os.makedirs(out, exist_ok=True)
    f = facts(path)
    film = frames_of(path)
    if len(film) < 10:
        sys.exit("reel_check: no pictures in " + path)
    cuts, step = cuts_of(film)
    went, came = matches(film)
    sus = best_suspects([suspects_of(went, cuts, "vanishes"), suspects_of(came, cuts, "pops up")])
    bright = [(a / FPS, float(film[(a + b) // 2][0].mean())) for a, b in zip(cuts, cuts[1:] + [len(film)])]
    fine = sorted(detail(path, f["s"] * k / 6.0) for k in (1, 2, 3, 4, 5))[2]
    bad, look = judge(f, loudness(path, 1) if f["sound"] else 0.0, loudness(path) if f["sound"] else 0.0, step, bright, fine, opt)
    for n, (_, i, x, y, what) in enumerate(sus):
        look.append("suspects.jpg row %d: something %s at %.2f s, picture %d, %d" % (n + 1, what, i / FPS, x * f["w"], y * f["h"]))
    sheets(path, out, cuts, len(film), sus)
    lines = ["# reel_check: %s" % os.path.basename(path), "",
             "%s, %.1f s, %d shots starting at %s s, detail %.1f %%" % (opt["type"], f["s"], len(cuts), ", ".join("%.1f" % (c / FPS) for c in cuts), fine), ""]
    lines += ["- FAIL " + b for b in bad] + ["- LOOK " + l for l in look]
    lines += ["", "reel_check: " + ("%d to fix" % len(bad) if bad else "OK") + (", %d to look at" % len(look) if look else "") +
              ". Then the eyes: skill reel-check, sheets in " + os.path.relpath(out, os.getcwd())]
    text = "\n".join(lines) + "\n"
    with open(os.path.join(out, "report.md"), "w", encoding="utf-8") as fh:
        fh.write(text)
    print(text)
    return 1 if bad else 0


def test_pictures():
    """The parts that need numpy: what is wrong, as a list."""
    import numpy as np
    bad = []
    # A moving camera (2 pixels a picture), a car that drives, and at picture 12 a second car that is taken away.
    rng = np.random.default_rng(3)
    ground = np.repeat(np.repeat(rng.integers(60, 120, (3, H // 8 + 1, W // 8 + 20)), 8, 1), 8, 2).astype(np.uint8)
    film = []
    for i in range(24):
        p = ground[:, :H, 2 * i:2 * i + W].copy()
        p[:, 200:224, 20 + 3 * i:44 + 3 * i] = 220
        if i < 12:
            p[:, 100:130, 80:110] = 20
        film.append(p)
    film = np.array(film)
    pairs = _both(film)
    cuts, step = cuts_of(film)
    sus = best_suspects([suspects_of(np.array([p[k] for p in pairs]), cuts, w) for k, w in ((0, "vanishes"), (1, "pops up"))])
    if cuts != [0]:
        bad.append("a car that goes is not a cut")
    gone = [s for s in sus if s[4] == "vanishes"]
    if len(gone) != 1 or gone[0][1] != 12 or abs(gone[0][3] - 115.0 / H) > 0.05:
        bad.append("the car taken away is found, the one that drives is not: %s" % sus)
    noise = rng.integers(0, 255, (512, 512)).astype(np.float32)
    blown = np.repeat(np.repeat(noise[:256, :256], 2, 0), 2, 1)
    blown = (blown + np.roll(blown, 1, 0) + np.roll(blown, 1, 1) + np.roll(np.roll(blown, 1, 0), 1, 1)) / 4
    if not fineness(blown) < fineness(noise) / 4:
        bad.append("a blown-up picture is softer")
    return bad


def selftest():
    bad = []
    opt = {"type": "place", "draft": False, "song_later": False}
    good = {"w": 1080, "h": 1920, "fps": 30.0, "s": 8.0, "sound": True}
    move = [1.0] * 60
    if judge(good, -20.0, -18.0, move, [(0, 90.0)], 9.0, opt) != ([], []):
        bad.append("a good reel passes")
    for name, args in {"length": (dict(good, s=24.0), -20.0, -18.0, move), "quiet start": (good, -60.0, -18.0, move), "no sound": (dict(good, sound=False), 0.0, 0.0, move),
                       "frozen": (good, -20.0, -18.0, move + [0.0] * 20), "dead start": (good, -20.0, -18.0, [0.02] * 15 + move), "size": (dict(good, w=720, h=1280), -20.0, -18.0, move)}.items():
        if len(judge(*args, [(0, 90.0)], 9.0, opt)[0]) != 1:
            bad.append(name + " is one fault")
    note = ""
    try:
        bad += test_pictures()
    except ImportError:
        note = " (no numpy here: the rules only, not the pictures)"
    print("reel_check selftest: " + ("FAIL " + "; ".join(bad) if bad else "OK") + note)
    return 1 if bad else 0


def main(argv):
    if "--selftest" in argv:
        return selftest()
    named = dict(a[2:].split("=", 1) for a in argv if a.startswith("--") and "=" in a)
    flags = {a for a in argv if a.startswith("--") and "=" not in a}
    videos = [a for a in argv if not a.startswith("--")]
    if len(videos) != 1 or named.get("type") not in LENGTHS or flags - {"--draft", "--no-song"} or set(named) - {"type", "out"}:
        sys.exit(__doc__)
    return check(videos[0], {"type": named["type"], "draft": "--draft" in flags, "song_later": "--no-song" in flags, "out": named.get("out")})


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
