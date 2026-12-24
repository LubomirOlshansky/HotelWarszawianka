"""Where a still-shot reel stands still: which parts of the frame move, when, and what to look at again.

Usage:
    python3 -I tools/reel_motion.py VIDEO.mp4 [--out=DIR] [--step=2]
    python3 -I tools/reel_motion.py --selftest

The camera of a still-shot reel never moves, so every pixel that changes is life. The tool samples the video
six times a second (ffmpeg, small and grey) and writes to DIR (default build/reel/motion):

    motion.md      for every cell of the 3 x 5 grid (the cells of tools/reel_frame.py) and every --step seconds,
                   the share of the cell that moves, in thousandths; the cells and the seconds where nothing
                   happens; how close the last frame is to the first
    heat.png       the first frame, darkened, with everything that ever moved lit up (needs Pillow)
    look_1.jpg ..  the video as sheets, one small picture a second, twelve to a sheet, about as big as on a phone;
                   cut out a spot at full size (ffmpeg -ss SECOND -i VIDEO -frames:v 1 -vf crop=W:H:X:Y) to read a detail

It finds what is EMPTY, not what is dull: twelve cars of the same colour score well here. The judging is
skill `reel-life`. Swaying trees count as motion: a cell of trees alone is empty whatever its number says.
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H, FPS = 108, 192, 6
CELLS = (3, 5)
LEVEL = 14            # grey levels a pixel must change between two samples to count as moving
EMPTY = 1.0           # thousandths: about 1 pixel of a cell's 1,368, less than one walker


def frames_of(path):
    """The video as small grey pictures, FPS a second."""
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-vf", "fps=%d,scale=%d:%d:flags=area,format=gray" % (FPS, W, H),
                          "-f", "rawvideo", "-"], stdout=subprocess.PIPE, check=True).stdout
    return [raw[i:i + W * H] for i in range(0, len(raw) - W * H + 1, W * H)]


def cell_of(i):
    """The grid cell (0..14, row by row) of pixel number i."""
    return min(CELLS[1] - 1, i // W * CELLS[1] // H) * CELLS[0] + i % W * CELLS[0] // W


def measure(frames, step):
    """(the moving share of each cell in each slice of `step` seconds in thousandths, how often each pixel moved)."""
    where = [cell_of(i) for i in range(W * H)]
    n = CELLS[0] * CELLS[1]
    per = W * H / n
    ever = [0] * (W * H)
    slices = []
    for k, (a, b) in enumerate(zip(frames, frames[1:])):
        s = k // (FPS * step)
        if s == len(slices):
            slices.append([0, [0] * n])
        slices[s][0] += 1
        for i, (p, q) in enumerate(zip(a, b)):
            if p - q > LEVEL or q - p > LEVEL:
                slices[s][1][where[i]] += 1
                ever[i] += 1
    return [[1000.0 * c / (per * m) for c in row] for m, row in slices], ever


def report(name, table, step, seam):
    names = ["ABC"[i % 3] + str(i // 3 + 1) for i in range(CELLS[0] * CELLS[1])]
    out = ["# What moves in %s" % name, "", "Thousandths of each cell that move, per %d s. Cells A to C from the left, 1 to 5 from the top." % step, "",
           "| s | " + " | ".join(names) + " |", "| --- |" + " --- |" * len(names)]
    for k, row in enumerate(table):
        out.append("| %d | " % (k * step) + " | ".join("%.0f" % v if v >= EMPTY else "." for v in row) + " |")
    empty = [(n, sum(row[i] < EMPTY for row in table)) for i, n in enumerate(names)]
    out += ["", "**Cells that stand still at least half of the time:** " +
            (", ".join("%s (%d of %d s)" % (n, k * step, len(table) * step) for n, k in empty if 2 * k >= len(table)) or "none"),
            "", "**Calmest moments** (cells with life): " +
            ", ".join("%d s (%d)" % (k * step, alive) for alive, k in sorted((sum(v >= EMPTY for v in row), k) for k, row in enumerate(table))[:3]),
            "", "**The seam:** %.1f of 1000 pixels differ between the last frame and the first." % seam]
    return "\n".join(out) + "\n"


def differ(a, b):
    return 1000.0 * sum(abs(p - q) > LEVEL for p, q in zip(a, b)) / len(a)


def heat(video, ever, path):
    """The first frame, darkened, with what ever moved in yellow."""
    try:
        from PIL import Image
    except ImportError:
        print("reel_motion: no Pillow, heat.png left out")
        return
    first = path + ".first.png"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", video, "-frames:v", "1", first], check=True)
    im = Image.open(first).convert("RGB")
    os.remove(first)
    mask = Image.new("L", (W, H))
    mask.putdata([min(230, 60 + 40 * n) if n else 0 for n in ever])
    dark = im.point(lambda v: v * 2 // 5)
    dark.paste((255, 214, 60), (0, 0), mask.resize(im.size))
    dark.save(path)


def selftest():
    bad = []
    still = bytes([90] * (W * H))
    dot = bytearray(still)
    for i in range(20):
        dot[i] = 200                      # top left: cell A1
    table, ever = measure([still, bytes(dot)] * (FPS * 2), 2)
    if not (table[0][0] > EMPTY and max(table[0][1:]) == 0.0):
        bad.append("only the cell that changes counts")
    if not (ever[0] > 0 and ever[-1] == 0):
        bad.append("the heat is where it moved")
    if (cell_of(0), cell_of(W * H - 1), cell_of(W * (H // 2) + W // 2)) != (0, 14, 7):
        bad.append("the cells cover the picture")
    if differ(still, still) != 0.0 or "B1 (4 of 4 s)" not in report("x", table, 2, 0.0):
        bad.append("an empty cell is named")
    print("reel_motion selftest: " + ("FAIL " + "; ".join(bad) if bad else "OK"))
    return 1 if bad else 0


def main(argv):
    if "--selftest" in argv:
        return selftest()
    opt = dict(a[2:].split("=", 1) for a in argv if a.startswith("--") and "=" in a)
    videos = [a for a in argv if not a.startswith("--")]
    if len(videos) != 1:
        sys.exit(__doc__)
    out, step = opt.get("out", os.path.join(ROOT, "build", "reel", "motion")), max(1, int(opt.get("step", "2")))
    os.makedirs(out, exist_ok=True)
    frames = frames_of(videos[0])
    if len(frames) < 2:
        sys.exit("reel_motion: no frames in " + videos[0])
    table, ever = measure(frames, step)
    text = report(os.path.basename(videos[0]), table, step, differ(frames[0], frames[-1]))
    with open(os.path.join(out, "motion.md"), "w", encoding="utf-8") as fh:
        fh.write(text)
    heat(videos[0], ever, os.path.join(out, "heat.png"))
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", videos[0], "-vf", "fps=1,scale=320:-2,tile=6x2", "-q:v", "3",
                    os.path.join(out, "look_%d.jpg")], check=True)
    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
