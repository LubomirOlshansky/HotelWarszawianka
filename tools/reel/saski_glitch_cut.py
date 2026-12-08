#!/usr/bin/env python3 -I
"""The Pałac Saski rebuild reel v5 (F, 2026-12-07): a glitch opening on one held camera, then the v4
rebuild, then the end card.

Usage:
  python3 -I tools/reel/saski_glitch_cut.py OUT.mp4 FINISH 2026 2030 CARD [--start=31] [--line=PL|EN]

FINISH, 2026, 2030 are frame folders (fNNNNNNNN.png) from tools/reel/saski_take.sh, all with the same
held start (`--reel=saski,1,quit,build,pre=2`; FINISH adds `,finish`), so their first two seconds share
one camera. --start is the frame where the reel clock is 0 (the take prints it; usually 31).
CARD: one still of the end card, all of it shown (its last frame, build/card/card/f_0074.png from tools/reel/render.mjs).

The story (one camera until 2 s):
  0.0-1.0  the finished palace (FINISH), "2030" and "Pałac Saski"
  1.0-1.5  the glitch takes only the palace: pixel blocks drop out to today's dig, with an RGB
           split, while the square, trees and neighbours stay still; the year glitches 2030 -> 2026
  1.5-2.0  today's dig and the three arches (the 2026 take)
  2.0-     the camera turns and the rebuild plays (v4's cut, 2 s later), the year counts to 2030,
           the finished palace holds with the payoff line, then the end card (no loop)
These are TAKE seconds; TIMEMAP retimes them to a 10 s reel (F, 2026-12-08: the rebuild runs 2x).
The palace mask is where FINISH and the 2026 take differ, inside the palace's screen box, so nothing
else moves in the glitch. All words are Pixelify Sans (tools/reel/fonts/pixelify-sans.ttf), Polish
over English. Needs numpy and Pillow (the cut machine's, not the game's), and ffmpeg.
"""
import os
import random
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FPS = 30
PRE = 2.0          # the held opening (s), the same as the takes' pre=
GLITCH = (1.0, 1.5)
MIX = 4.7          # the 2026 -> 2030 crossfade (v4's 2.7 + PRE)
MIXLEN = 0.6
END = 15.8         # the last second of the 2030 take (v4's 13.8 + PRE)
YEARS = [(2026, 1.5, 5.4), (2027, 5.4, 7.6), (2028, 7.6, 9.6), (2029, 9.6, 11.6), (2030, 11.6, END)]
LINE_AT = 12.4     # the payoff line, over the held finished palace
PLACE = "Pałac Saski, Warsaw"   # F 2026-12-08
LINE = "Warsaw waits for 2030.|In our game, it's already built."   # English (F, 2026-12-08); --line=A|B
CARDLEN = 1.7       # the card holds still 1.5 s after a 0.2 s fade (F, 2026-12-08: no build-up)
CARDMIX = 0.2
# F 2026-12-08: output second -> take second. The opening plays nearly real time, the rebuild
# (take 2.0-12.4) runs 2x and eases to real time, the finished palace holds 2.5 s while the camera
# keeps turning; with the still card the reel is 11 s.
TIMEMAP = [(0.0, 0.0), (1.0, 1.0), (1.4, 1.5), (1.7, 2.0), (6.2, 11.2), (7.0, 12.4), (9.5, 15.0)]
FIN_D = LATER_D = (0, 0)
BLOCK = 24         # glitch block size at 1080 wide
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
FONT = os.path.join(ROOT, "tools", "reel", "fonts", "pixelify-sans.ttf")


def frame(d, n):
    return np.asarray(Image.open(os.path.join(d, "f%08d.png" % n)).convert("RGB"), dtype=np.uint8)


def offset(a, b, r=12):
    """(dy, dx) that lays b over a: the eras' takes sit a few pixels apart (the focus' ground
    height differs over the dig and the slab), found on the lower half (the square and the hotels,
    the same in every era)."""
    a = a.astype(float).mean(axis=2)
    b = b.astype(float).mean(axis=2)
    h, w = a.shape
    y0, y1, x0, x1 = int(h * 0.62), int(h * 0.95), int(w * 0.05), int(w * 0.95)
    best = None
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            e = np.abs(a[y0:y1, x0:x1] - b[y0 + dy:y1 + dy, x0 + dx:x1 + dx]).mean()
            if best is None or e < best[0]:
                best = (e, dy, dx)
    return best[1], best[2]


def shifted(px, d):
    """px moved by -d, the uncovered edge repeated (no wrap-around)."""
    if d == (0, 0):
        return px
    h, w = px.shape[:2]
    ys = np.clip(np.arange(h) + d[0], 0, h - 1)
    xs = np.clip(np.arange(w) + d[1], 0, w - 1)
    return px[ys][:, xs]


def palace_mask(fin, now, start):
    """Where the finished palace stands in the held view: the two takes differ there and stay
    different over the whole hold (people differ for a frame or two only)."""
    acc = None
    for n in range(start, start + int(PRE * FPS), 6):
        d = np.abs(shifted(frame(fin, n), FIN_D).astype(int) - frame(now, n).astype(int)).sum(axis=2) > 60
        acc = d.astype(int) if acc is None else acc + d
    m = acc >= max(1, int(0.8 * (PRE * FPS / 6)))
    img = Image.fromarray((m * 255).astype(np.uint8))
    img = img.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(15))
    return np.asarray(img) > 0


def glitch(top, base, mask, k, rng):
    """k 0..1 across the glitch: blocks of the palace drop to `base`, the rest of it splits RGB
    and its rows tear sideways; outside the mask the frame is `base` untouched."""
    h, w, _ = top.shape
    out = base.copy()
    split = int(6 + 18 * np.sin(np.pi * k))
    t = top.copy()
    t[:, :, 0] = np.roll(top[:, :, 0], -split, axis=1)
    t[:, :, 2] = np.roll(top[:, :, 2], split, axis=1)
    # rows tear: a few bands shift sideways
    for _ in range(int(3 + 8 * np.sin(np.pi * k))):
        y0 = rng.randrange(0, h - 40)
        bh = rng.randrange(8, 40)
        t[y0:y0 + bh] = np.roll(t[y0:y0 + bh], rng.randrange(-40, 40), axis=1)
    # blocks: each palace block leaves at its own moment
    gy, gx = (h + BLOCK - 1) // BLOCK, (w + BLOCK - 1) // BLOCK
    keep = np.repeat(np.repeat(BLOCKT > k, BLOCK, axis=0), BLOCK, axis=1)[:h, :w]
    sel = mask & keep
    out[sel] = t[sel]
    # stray blocks of colour noise round the edge of what is left
    flick = np.repeat(np.repeat(BLOCKN < 0.12 * np.sin(np.pi * k), BLOCK, axis=0), BLOCK, axis=1)[:h, :w]
    fl = mask & flick
    out[fl] = (t[fl] * np.array([1.0, 0.3, 1.0])).astype(np.uint8)
    return out


def text(img, s, y, size, fill=(255, 255, 255), shadow=6, rgb=0):
    d = ImageDraw.Draw(img)
    f = ImageFont.truetype(FONT, size)
    while d.textlength(s, font=f) > img.width * 0.9 and size > 20:   # fit the frame with a margin
        size -= 2
        f = ImageFont.truetype(FONT, size)
    w = d.textlength(s, font=f)
    x = (img.width - w) / 2
    if rgb:
        d.text((x - rgb, y), s, font=f, fill=(255, 40, 200))
        d.text((x + rgb, y), s, font=f, fill=(40, 230, 255))
    d.text((x + shadow, y + shadow), s, font=f, fill=(0, 0, 0)) if not rgb else None
    d.text((x, y), s, font=f, fill=fill)


def words(img, t, rng):
    h = img.height
    ys, ss = int(h * 0.12), h // 9
    sub_y, sub_s = ys + h // 7, h // 17
    if t < GLITCH[0]:
        text(img, "2030", ys, ss)
        text(img, PLACE, sub_y, sub_s, shadow=5)
    elif t < GLITCH[1]:
        k = (t - GLITCH[0]) / (GLITCH[1] - GLITCH[0])
        year = "2030" if rng.random() > k else "2026"
        text(img, year, ys + rng.randrange(-8, 8), ss, rgb=rng.randrange(6, 18))
        if rng.random() > k:
            text(img, PLACE, sub_y, sub_s, rgb=rng.randrange(3, 9))
    else:
        for y, a, b in YEARS:
            if a <= t < b:
                text(img, str(y), ys, ss)
        if t >= LINE_AT:
            f = ImageFont.truetype(FONT, h // 20)
            if "|" in LINE:   # a funny line over the plain fact, smaller
                a, b = LINE.split("|", 1)
                text(img, a, int(h * 0.73), h // 20, shadow=5)
                text(img, b, int(h * 0.73) + h // 15, h // 28, shadow=4)
            elif ImageDraw.Draw(img).textlength(LINE, font=f) <= img.width * 0.9:
                text(img, LINE, int(h * 0.76), h // 20, shadow=5)
            else:   # a long line wraps at its middle space
                ws = LINE.split()
                k = min(range(1, len(ws)), key=lambda i: abs(len(" ".join(ws[:i])) - len(" ".join(ws[i:]))))
                text(img, " ".join(ws[:k]), int(h * 0.74), h // 20, shadow=5)
                text(img, " ".join(ws[k:]), int(h * 0.74) + h // 16, h // 20, shadow=5)


def src_time(t):
    """The take's second shown at output second t (TIMEMAP, piecewise linear)."""
    for (a, sa), (b, sb) in zip(TIMEMAP, TIMEMAP[1:]):
        if t < b:
            return sa + (t - a) * (sb - sa) / (b - a)
    return TIMEMAP[-1][1]


def main(argv):
    pos = [a for a in argv if not a.startswith("--")]
    if len(pos) < 5:
        sys.exit(__doc__)
    out, fin, now, later, card = pos[:5]
    opts = dict(a[2:].split("=", 1) for a in argv if a.startswith("--") and "=" in a)
    start = int(opts.get("start", "31"))
    global LINE
    LINE = opts.get("line", LINE)
    tmp = os.path.join(os.path.dirname(os.path.abspath(out)), "_glitch_frames")
    os.makedirs(tmp, exist_ok=True)
    rng = random.Random(7)
    base0 = frame(now, start)
    h, w, _ = base0.shape
    global BLOCKT, BLOCKN
    nrng = np.random.default_rng(7)
    gy, gx = (h + BLOCK - 1) // BLOCK, (w + BLOCK - 1) // BLOCK
    BLOCKT = nrng.random((gy, gx)) * 0.8 + 0.1
    global FIN_D, LATER_D
    FIN_D = offset(base0, frame(fin, start))
    LATER_D = offset(frame(now, start + int(MIX * FPS)), frame(later, start + int(MIX * FPS)))
    print(f"saski_glitch_cut: offsets finish {FIN_D}, 2030 {LATER_D}")
    mask = palace_mask(fin, now, start)
    print(f"saski_glitch_cut: palace mask {mask.mean() * 100:.1f} % of the frame")
    n_main = int(round(TIMEMAP[-1][0] * FPS))
    for o in range(n_main):
        t = src_time(o / FPS)
        i = int(round(t * FPS))
        BLOCKN = nrng.random((gy, gx))
        if t < PRE:
            top, base = shifted(frame(fin, start + i), FIN_D), frame(now, start + i)
            if t < GLITCH[0]:
                px = top
            elif t < GLITCH[1]:
                px = glitch(top, base, mask, (t - GLITCH[0]) / (GLITCH[1] - GLITCH[0]), rng)
            else:
                px = base
        elif t < MIX:
            px = frame(now, start + i)
        elif t < MIX + MIXLEN:
            a = (t - MIX) / MIXLEN
            px = (frame(now, start + i) * (1 - a) + shifted(frame(later, start + i), LATER_D) * a).astype(np.uint8)
        else:
            px = shifted(frame(later, start + i), LATER_D)
        img = Image.fromarray(px)
        words(img, t, rng)
        img.save(os.path.join(tmp, "m%05d.png" % o))
    cardat = TIMEMAP[-1][0] - CARDMIX
    cmd = ["ffmpeg", "-v", "error", "-y", "-framerate", str(FPS), "-i", os.path.join(tmp, "m%05d.png"),
           "-loop", "1", "-framerate", str(FPS), "-i", card, "-filter_complex",
           f"[0:v]scale={w}:{h},fps={FPS},eq=contrast=1.05:saturation=1.08,format=yuv420p[a];"
           f"[1:v]scale={w}:{h},fps={FPS},tpad=stop_mode=clone:stop_duration={CARDLEN},trim=0:{CARDLEN},"
           f"setpts=PTS-STARTPTS,format=yuv420p[c];"
           f"[a][c]xfade=transition=fade:duration={CARDMIX}:offset={cardat}[v]",
           "-map", "[v]", "-r", str(FPS), "-c:v", "libx264", "-preset", "slow", "-crf", "16",
           "-pix_fmt", "yuv420p", "-movflags", "+faststart", "-an", out]
    music = opts.get("audio")
    if music:   # the music bed, cut to the reel with a short fade at the very end
        total = cardat + CARDLEN
        cmd[cmd.index("-an")] = "-shortest"
        i = cmd.index("-filter_complex")
        cmd[i:i] = ["-i", music]
        cmd[cmd.index("-filter_complex") + 1] += f";[2:a]atrim=0:{total},afade=t=out:st={total - 0.4}:d=0.4,apad=whole_dur={total}[m]"
        j = cmd.index("[v]", cmd.index("-map"))
        cmd[j + 1:j + 1] = ["-map", "[m]", "-c:a", "aac", "-b:a", "192k"]
    subprocess.run(cmd, check=True)
    print(f"saski_glitch_cut: {out}")


if __name__ == "__main__":
    main(sys.argv[1:])
