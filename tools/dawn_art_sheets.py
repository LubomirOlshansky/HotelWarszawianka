#!/usr/bin/env python3
"""The sprite sheets of Do świtu, the game in the club Smoła (docs/design/smola-dawn.md).

    python3 -I tools/dawn_art_sheets.py --src=DIR [--out=DIR]

People, the bat, the DJ and the hall are drawn by Codex image generation, one picture per character (F's
look A, 2026-12-24), and forced here onto our own grid: one palette for a character, then the commonest
colour of every cell, never an average, so each pixel is one of ours. `--src` holds those pictures
(hall, patio, red, slash, hunt2, hunt3, vamp0-2, big, dj, bat, d0-d5 .png; the project's files, smola-dawn/source, with the
prompts beside them). The sun's shutter, the three skies, the blade's arc, the garlic, the DJ's desk and
the vampires' ashes are drawn here in code.

Writes game/art/club_dawn/{people,room}.png and game/data/dawn_art.json (rects; a figure's fifth and sixth
numbers are its foot's pivot). Every figure faces right. Needs numpy and Pillow, like tools/pixel_scenes.
"""
import json
import math
import os
import random
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BW, BH = 560, 216
SX, SY, SR = 280, 75, 50  # the sun's middle on the wall and its radius
HORIZON = 143             # where the wall meets the floor
# The three places of a night: rows of sky or ceiling to add on top so that the round window sits at SY.
PLACES = {"hall": 0, "patio": 5, "red": 0}
KEY = (255, 0, 255)
INK_SUM = 80              # a colour this dark is the outline, which wins a close cell
# Sheet: cells across and down, the upright figure's height in the picture's pixels and in ours.
SHEETS = {
    "slash": (4, 3, 262, 54), "hunt2": (4, 3, 278, 54), "hunt3": (4, 2, 285, 54), "vamp0": (4, 2, 342, 53), "vamp1": (4, 2, 340, 53),
    "vamp2": (4, 2, 334, 53), "big": (4, 2, 338, 66), "dj": (4, 2, 316, 30), "bat": (4, 1, 420, 32),
    "d0": (4, 3, 264, 47), "d1": (4, 3, 270, 49), "d2": (4, 3, 290, 50), "d3": (4, 3, 282, 47), "d4": (4, 3, 254, 48), "d5": (4, 3, 292, 49),
}
BLACK = ("d1", "d3", "d5")  # drawn in red, violet and blue
BACK_K = 0.68  # the crowd's back row against its front row
# The hunter's frames: sheet and cell.
HERO = {
    "idle0": ("hunt2", 0), "idle1": ("hunt2", 1), "idle2": ("hunt2", 2), "idle3": ("hunt2", 3),
    "pull0": ("hunt2", 4), "pull1": ("hunt2", 5), "pull2": ("hunt2", 6), "pull3": ("hunt2", 7),
    "cut0": ("slash", 0), "cut1": ("slash", 1), "cut2": ("slash", 2), "kick0": ("slash", 4), "kick1": ("slash", 5), "kick2": ("slash", 4),
    "rise0": ("slash", 6), "rise1": ("hunt3", 3), "rise2": ("slash", 7), "spin0": ("slash", 8), "spin1": ("slash", 9), "spin2": ("slash", 2),
    "hurt0": ("hunt3", 0), "hurt1": ("hunt3", 1), "whiff": ("slash", 11),
    "fall0": ("hunt3", 2), "fall1": ("hunt3", 4), "fall2": ("hunt3", 5), "fall3": ("hunt3", 7),
    "dance0": ("hunt2", 8), "dance1": ("hunt2", 8), "dance2": ("hunt2", 9), "dance3": ("hunt2", 9),
    "dance4": ("hunt2", 10), "dance5": ("hunt2", 10), "dance6": ("hunt2", 11), "dance7": ("hunt2", 11),
}
VAMP = ["run0", "run1", "run2", "run3", "leap", "bite", "hit", "stand"]


def mix(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def shade(stops, v):
    v = max(0.0, min(1.0, v)) * (len(stops) - 1)
    i = min(len(stops) - 2, int(v))
    return mix(stops[i], stops[i + 1], v - i)


def dith(x, y, v, n, seam=0.08):
    """v (0..1) to one of n flat bands; the last `seam` of a band is a checkerboard with the next one."""
    q = max(0.0, min(0.9999, v)) * n
    return min(n - 1, int(q) + (1 if q - int(q) > 1.0 - seam and (x + y) % 2 else 0))


class Img:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.px = [[None] * w for _ in range(h)]

    @staticmethod
    def of(a):
        """From an RGBA array."""
        im = Img(a.shape[1], a.shape[0])
        im.px = [[tuple(int(v) for v in p) if p[3] else None for p in row] for row in a]
        return im

    def put(self, x, y, c, a=255):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[y][x] = (c[0], c[1], c[2], a)

    def get(self, x, y):
        return self.px[y][x] if 0 <= x < self.w and 0 <= y < self.h else None

    def rect(self, x, y, w, h, c, a=255):
        for yy in range(int(y), int(y + h)):
            for xx in range(int(x), int(x + w)):
                self.put(xx, yy, c, a)

    def over(self, x, y, c, t):
        """Colour c laid over the pixel by t (a light, so an empty pixel stays empty)."""
        p = self.get(x, y)
        if p is not None:
            self.put(x, y, mix(p, c, max(0.0, min(1.0, t))), p[3])


# --- pictures onto our grid -----------------------------------------------------------------------------

def lab(c):
    """sRGB to OKLab, the two colour axes stretched so that hue counts more than light."""
    c = np.asarray(c, float) / 255
    c = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    v = np.cbrt(c @ np.array([[.4122214708, .2119034982, .0883024619], [.5363325363, .6806995451, .2817188376], [.0514459929, .1073969566, .6299787005]]))
    return v @ np.array([[.2104542553, 1.9779984951, .0259040371], [.7936177850, -2.4285922050, .7827717662], [-.0040720468, .4505937099, -.8086757660]]) * [1, 1.6, 1.6]


def palette(px, k):
    """`k` colours of the pixels `px`: farthest first (small accents stay), then k-means."""
    _, inv, n = np.unique(px >> 3, axis=0, return_inverse=True, return_counts=True)
    c = np.stack([np.bincount(inv.ravel(), px[:, i]) / n for i in range(3)], 1)
    w, at = n ** .5, lab(c)
    cen = at[[int(np.argmax(w))]]
    while len(cen) < k:
        cen = np.vstack([cen, at[np.argmax(((at[:, None] - cen[None]) ** 2).sum(2).min(1) * w)]])
    for _ in range(25):
        a = ((at[:, None] - cen[None]) ** 2).sum(2).argmin(1)
        cen = np.array([np.average(at[a == i], axis=0, weights=w[a == i]) if (a == i).any() else cen[i] for i in range(k)])
    a = ((at[:, None] - cen[None]) ** 2).sum(2).argmin(1)
    return np.array([np.average(c[a == i], axis=0, weights=w[a == i]) if (a == i).any() else [0, 0, 0] for i in range(k)]).round().astype(np.uint8)


def index(a, pal):
    """Every pixel's nearest palette colour."""
    q = a >> 2
    u, inv = np.unique((q[..., 0].astype(int) << 12) | (q[..., 1].astype(int) << 6) | q[..., 2], return_inverse=True)
    rgb = np.stack([(u >> 12) & 63, (u >> 6) & 63, u & 63], 1) * 4 + 2
    return ((lab(rgb)[:, None] - lab(pal)[None]) ** 2).sum(2).argmin(1)[inv].reshape(a.shape[:2])


def cells(ix, k, w, h, dark):
    """The commonest index of each of w x h cells, looking at the cell's middle; `dark` ones win a tie."""
    xe, ye = (np.linspace(0, n, m + 1).round().astype(int) for n, m in ((ix.shape[1], w), (ix.shape[0], h)))
    we = np.ones(k)
    we[list(dark)] = 1.25
    o = np.zeros((h, w), int)
    for j in range(h):
        for i in range(w):
            my, mx = (ye[j + 1] - ye[j]) // 6, (xe[i + 1] - xe[i]) // 6
            o[j, i] = (np.bincount(ix[ye[j] + my:ye[j + 1] - my, xe[i] + mx:xe[i + 1] - mx].ravel(), minlength=k) * we).argmax()
    return o


def keyed(a):
    """Where the picture shows its flat magenta."""
    r, g, b = (a[..., i].astype(int) for i in range(3))
    return (r > 150) & (b > 150) & (g < 110) & (abs(r - b) < 70)


def figures(src, name, scales=(1.0,)):
    """A character's cells as {frame number: ...} at each scale: a list of dicts of (rgba, [pivot x, y])."""
    nx, ny, tall, ours = SHEETS[name]
    a = np.array(Image.open(os.path.join(src, name + ".png")).convert("RGB"))
    m = keyed(a)
    if name in BLACK:
        a = in_black(a, name, ny)
    pal = palette(a[~m][::5], 30)
    if name == "bat":  # the fastest one, over a dark crowd: bright violet, the line and the eyes as they are
        lit = pal.astype(int).sum(1) >= INK_SUM
        pal[lit] = np.clip(pal[lit] * 1.8 + [46, 16, 58], 0, 255).astype(np.uint8)
    k = len(pal)
    ix = index(a, pal)
    ix[m] = k
    dark = [i for i in range(k) if pal[i].astype(int).sum() < INK_SUM]
    rgba = np.vstack([np.hstack([pal, np.full((k, 1), 255, np.uint8)]), [[0, 0, 0, 0]]]).astype(np.uint8)
    boxes = split(~m, nx, ny)
    out = [{} for _ in scales]
    for j in range(ny):
        # One floor for a row: a figure in the air stays in the air.
        floor = max(boxes[j * nx + i][3] for i in range(nx))
        for i in range(nx):
            x0, y0, x1, y1, own = boxes[j * nx + i]
            t = np.where(own, ix[y0:y1, x0:x1], k)
            mid = np.average(np.arange(x1 - x0), weights=own.sum(0))
            for n, s in enumerate(scales):
                px = tall / (ours * s)
                g = cells(t, k + 1, max(1, round((x1 - x0) / px)), max(1, round((y1 - y0) / px)), dark)
                out[n][j * nx + i] = (rgba[g], [int(round(mid / px)), int(round((floor - y0) / px))])
    return out


def split(occ, nx, ny):
    """The nx x ny figures of a sheet, row by row: [x0, y0, x1, y1, mask]. Figures reach over their cell's
    edge, so they are found as connected blots (at a quarter of the size) and ordered by their middles."""
    small = occ[::4, ::4]
    lab_, n, blots = np.zeros(small.shape, int), 0, []
    for s in zip(*np.where(small)):
        if lab_[s]:
            continue
        n += 1
        lab_[s] = n
        q, size, y0, x0, y1, x1 = [s], 0, s[0], s[1], s[0], s[1]
        while q:
            y, x = q.pop()
            size += 1
            y0, x0, y1, x1 = min(y0, y), min(x0, x), max(y1, y), max(x1, x)
            for t in ((y + dy, x + dx) for dy in (-1, 0, 1) for dx in (-1, 0, 1)):
                if 0 <= t[0] < small.shape[0] and 0 <= t[1] < small.shape[1] and small[t] and not lab_[t]:
                    lab_[t] = n
                    q.append(t)
        blots.append((size, n, x0, y0, x1, y1))
    blots = sorted(blots, reverse=True)[:nx * ny]
    if len(blots) < nx * ny or blots[-1][0] * 4 < blots[0][0]:
        raise SystemExit("dawn_art_sheets: a sheet does not have its %d separate figures" % (nx * ny))
    blots.sort(key=lambda b: b[5])  # by the feet
    out = []
    for j in range(ny):
        for _, i, x0, y0, x1, y1 in sorted(blots[j * nx:(j + 1) * nx], key=lambda b: b[2] + b[4]):
            x0, y0, x1, y1 = max(x0 * 4 - 4, 0), max(y0 * 4 - 4, 0), min(x1 * 4 + 8, occ.shape[1]), min(y1 * 4 + 8, occ.shape[0])
            own = occ[y0:y1, x0:x1] & (np.repeat(np.repeat(near(lab_ == i), 4, 0), 4, 1)[y0:y1, x0:x1])
            ys, xs = np.where(own.any(1))[0], np.where(own.any(0))[0]
            out.append((x0 + xs[0], y0 + ys[0], x0 + xs[-1] + 1, y0 + ys[-1] + 1, own[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1]))
    return out


def near(m):
    """`m` grown by one cell each way."""
    o = m.copy()
    for ax in (0, 1):
        for d in (-1, 1):
            o |= np.roll(m, d, ax)
    return o


def in_black(a, name, ny):
    """The club's own people wear plain black (F, 2026-12-24): what was drawn in colour becomes the same
    shades of charcoal, loud hair a natural brown, white stripes on a tracksuit go with it."""
    keep = keyed(a)
    r, g, b = (a[..., i].astype(int) for i in range(3))
    hi, lo = np.maximum(np.maximum(r, g), b), np.minimum(np.minimum(r, g), b)
    vivid = (hi - lo > 0.55 * hi) & (hi > 60) & ~keep
    cloth = {"d1": vivid & (r == hi) & (g < 0.42 * r),
             "d3": vivid & (b >= 0.6 * r) & (g < 0.6 * b),
             "d5": vivid & (b == hi)}[name]
    hair = {"d1": np.zeros_like(cloth), "d3": vivid & (r == hi) & (g < 0.45 * r) & ~cloth, "d5": vivid & (r == hi) & (g < 0.56 * r)}[name]
    out = a.copy()
    if name == "d5":
        light = a.astype(int).min(2) > 150
        for x0, y0, x1, y1, own in split(~keep, 4, ny):
            y = int(y1 - (y1 - y0) * 0.13)
            out[y0:y, x0:x1][light[y0:y, x0:x1] & own[:y - y0]] = (66, 66, 78)
    v = hi[..., None] / 255.0
    out = np.where(cloth[..., None], np.clip(v * [58, 58, 70] + 8, 0, 255), out)
    return np.where(hair[..., None], np.clip(v * [118, 82, 58], 0, 255), out).astype(np.uint8)


def wall(src, name):
    """A place: the picture at our width, `PLACES` rows added on top, the floor stretched down to the canvas's
    last row, and one palette for it."""
    a = np.array(Image.open(os.path.join(src, name + ".png")).convert("RGB"))
    k = a.shape[1] / float(BW)
    add = PLACES[name]
    line = int(round((HORIZON - add) * k))
    top = np.repeat(a[:1], int(add * k), 0)
    floor = np.array(Image.fromarray(a[line:]).resize((a.shape[1], int(round((BH - HORIZON) * k))), Image.NEAREST))
    a = np.vstack([top, a[:line], floor])
    pal = palette(a.reshape(-1, 3)[::11], 40)
    return Img.of(np.dstack([pal[cells(index(a, pal), 40, BW, BH, [])], np.full((BH, BW), 255, np.uint8)]))


# --- the vampires' ashes --------------------------------------------------------------------------------

def rim(cell):
    """A pale line round a sprite, one pixel wide."""
    px, pv = cell
    w, h = len(px[0]), len(px)
    im = Img(w + 2, h + 2)
    for y in range(h):
        for x in range(w):
            if px[y][x] is not None:
                for dx, dy in ((0, 1), (2, 1), (1, 0), (1, 2)):
                    if im.get(x + dx, y + dy) is None:
                        im.put(x + dx, y + dy, (226, 206, 255))
    for y in range(h):
        for x in range(w):
            if px[y][x] is not None:
                im.px[y + 1][x + 1] = px[y][x]
    return im.px, [pv[0] + 1, pv[1] + 1]


def ash(im, pivot, seed):
    """Burning away from the sun: glowing edges eat the body from the top, embers fly. Six frames of
    (picture, pivot), with room round the body for the embers."""
    rnd = random.Random(40 + seed)
    m = 8
    w, h = im.w + 2 * m, im.h + 2 * m
    base = [[rnd.random() for _ in range(w // 3 + 2)] for _ in range(h // 3 + 2)]
    out = []
    for i in range(6):
        t = (i + 0.6) / 6.0
        o = Img(w, h)
        for y in range(im.h):
            for x in range(im.w):
                p = im.px[y][x]
                if p is None:
                    continue
                left = 0.75 * base[y // 3][x // 3] + 0.25 * (y / im.h) + 0.12 - t * 1.05
                if left < -0.16:
                    continue
                if left < 0:
                    if rnd.random() < 0.28:
                        o.put(x + m + rnd.randint(-3, 3), y + m - int(rnd.random() * 14 * t) - 2, rnd.choice([(255, 200, 90), (255, 120, 40), (255, 245, 200)]))
                elif left < 0.07:
                    o.put(x + m, y + m, (255, 246, 190))
                elif left < 0.16:
                    o.put(x + m, y + m, (255, 150, 40))
                elif left < 0.25:
                    o.put(x + m, y + m, (200, 50, 20))
                else:
                    o.put(x + m, y + m, mix(p, (24, 14, 22), min(0.85, 0.35 + t)))
        out.append((o, [pivot[0] + m, pivot[1] + m]))
    return out


# --- drawn in code: the sun and the small things ------------------------------------------------------------

def disc(stage):
    """The disc at opening `stage` of 8: orange blades like a camera's shutter, a hole growing in them."""
    n = SR * 2
    im = Img(n, n)
    hole = SR * stage / 8.0
    hot = [(255, 52, 84), (255, 90, 70), (255, 132, 58), (255, 176, 74), (255, 208, 110)]
    for y in range(n):
        for x in range(n):
            dx, dy = x + 0.5 - SR, y + 0.5 - SR
            r = math.hypot(dx, dy)
            if r > SR or r < hole:
                continue
            v = 1.0 - r / SR
            c = hot[dith(x, y, v * 1.02, 5, 0.18)]
            a = math.atan2(dy, dx)
            seam = ((a + r * 0.022 + stage * 0.12) / math.tau * 9) % 1.0
            if seam < 0.05 + 0.4 / max(r, 6):
                c = mix(c, (120, 20, 40), 0.55)
            if stage and r < hole + 2:
                c = (255, 250, 220)
            im.put(x, y, c)
    return im


SKYLINE = [(0, 12), (30, 9), (36, 14), (50, 12), (66, 26), (73, 14), (79, 18), (87, 10), (100, 8)]


def sky(stage):
    """What is behind the sun's shutter: Warsaw's sky at three hours, the Palace, and the real sun."""
    n = SR * 2
    im = Img(n, n)
    top, mid, low = [((26, 20, 84), (150, 50, 130), (255, 130, 110)), ((70, 80, 190), (255, 130, 140), (255, 206, 130)),
                     ((110, 190, 255), (255, 226, 170), (255, 250, 220))][stage]
    sy = [50, 42, 34][stage]
    for y in range(n):
        for x in range(n):
            dx, dy = x + 0.5 - SR, y + 0.5 - SR
            if math.hypot(dx, dy) > SR:
                continue
            c = shade([top, mid, low], dith(x, y, y / float(n) * 1.1, 8, 0.16) / 7.0)
            d = math.hypot(x - SR, y - sy)
            if d < 24:
                c = (255, 255, 236) if d < 22 else (255, 236, 150)
            elif d < 31 or (d < 33 and (x + y) % 2):
                c = mix(c, (255, 244, 180), 0.6)
            h = 0
            for i in range(len(SKYLINE) - 1):
                if SKYLINE[i][0] <= x < SKYLINE[i + 1][0]:
                    h = SKYLINE[i][1]
            ax = abs(x - 18)  # the Palace of Culture, clear of the DJ
            pal = 20 if ax < 15 else 0
            pal = 34 if ax < 7 else pal
            pal = 42 if ax < 4 else pal
            pal = 56 if ax < 1 else pal
            if n - y < max(h, pal):
                c = mix((40, 16, 60), low, 0.12 + 0.08 * stage)
                if (x * 7 + y * 5) % 23 == 0 and stage == 0:
                    c = (255, 210, 120)
            im.put(x, y, c)
    return im


def slash(i):
    """The blade's arc, three frames, drawn facing right from the hunter's shoulder."""
    im = Img(56, 56)
    for y in range(56):
        for x in range(56):
            dx, dy = x - 8, y - 28
            r = math.hypot(dx, dy)
            a = math.degrees(math.atan2(dy, dx))
            a0, a1 = [(-80, 10), (-60, 62), (10, 74)][i]
            if not (a0 <= a <= a1):
                continue
            t = (a - a0) / (a1 - a0)
            th = (3 + 8 * t) * (1.0 if i < 2 else 0.55)
            if 42 - th < r < 42:
                c = (255, 255, 255) if r > 42 - th * 0.45 else (150, 225, 255)
                im.put(x, y, c, 255 if r > 42 - th * 0.7 else 150)
    return im


def clove(full):
    im = Img(11, 12)
    c = ((250, 244, 226), (214, 196, 178), (150, 116, 128)) if full else ((54, 50, 70), (40, 38, 56), (30, 28, 44))
    for y, (a, b) in enumerate([(5, 6), (5, 6), (4, 6), (4, 7), (3, 8), (2, 9), (1, 10), (1, 10), (1, 10), (1, 10), (2, 9), (3, 8)]):
        for x in range(a, b):
            im.put(x, y, c[1] if x in (3, 7) and y > 3 else (c[2] if x == b - 1 else c[0]))
    if full:
        im.put(5, 0, (120, 170, 70))
        im.put(5, 1, (120, 170, 70))
    return im


def booth():
    """The DJ's booth under the sun: two players and the desk, black against the disc."""
    im = Img(76, 22)
    im.rect(0, 4, 76, 18, (10, 9, 20))
    im.rect(0, 4, 76, 1, (120, 52, 44))
    im.rect(2, 7, 72, 1, (30, 26, 52))
    for x in (8, 48):
        im.rect(x, 1, 20, 3, (18, 16, 30))
        im.rect(x, 1, 20, 1, (170, 74, 50))
    im.rect(33, 0, 10, 4, (24, 20, 40))
    for k in range(5):
        im.put(34 + k * 2, 2, [(80, 255, 140), (255, 210, 80), (255, 70, 90)][k % 3])
    for x in range(4, 72, 4):  # the speaker cloth
        for y in range(10, 20, 3):
            im.put(x + (y % 2) * 2, y, (34, 30, 56))
    return im


# --- packing --------------------------------------------------------------------------------------------

def trim(im, pivot=None):
    ys = [y for y in range(im.h) if any(p is not None for p in im.px[y])]
    xs = [x for x in range(im.w) if any(im.px[y][x] is not None for y in ys)]
    x0, x1, y0, y1 = xs[0], xs[-1] + 1, ys[0], ys[-1] + 1
    return [row[x0:x1] for row in im.px[y0:y1]], ([pivot[0] - x0, pivot[1] - y0] if pivot else [])


def pack(items, width, path):
    """Shelves by height. Two keys with the same picture object share one place on the sheet."""
    rects, at, seen = {}, [], {}
    x = y = shelf = 0
    for k in sorted(items, key=lambda k: (-len(items[k][0]), k)):
        cell, pv = items[k]
        if id(cell) not in seen:
            w, h = len(cell[0]), len(cell)
            if x + w > width:
                x, y, shelf = 0, y + shelf + 1, 0
            seen[id(cell)] = [x, y, w, h]
            at.append((cell, x, y))
            x += w + 1
            shelf = max(shelf, h)
        rects[k] = seen[id(cell)] + pv
    out = np.zeros((y + shelf, width, 4), np.uint8)
    for cell, x0, y0 in at:
        out[y0:y0 + len(cell), x0:x0 + len(cell[0])] = np.array([[p or (0, 0, 0, 0) for p in row] for row in cell], np.uint8)
    Image.fromarray(out).save(path, optimize=True)
    return {"size": [width, y + shelf], "rects": {k: rects[k] for k in sorted(rects)}}


def people(src):
    sheets = {n: figures(src, n, (1.0, BACK_K) if n[0] == "d" and n != "dj" else (1.0,)) for n in SHEETS}
    done, out = {}, {}

    def cell(n, i, scale=0):
        if (n, i, scale) not in done:
            a, pv = sheets[n][scale][i]
            done[(n, i, scale)] = trim(Img.of(a), pv)
        return done[(n, i, scale)]
    for look in range(6):
        for i in range(12):
            out["d%d_%d" % (look, i)] = cell("d%d" % look, i)
            out["b%d_%d" % (look, i)] = cell("d%d" % look, i, 1)
    for k, (n, i) in HERO.items():
        out["h_" + k] = cell(n, i)
    for v, n in enumerate(["vamp0", "vamp1", "vamp2", "big"]):
        for i, k in enumerate(VAMP):
            out["v%d_%s" % (v, k)] = cell(n, i)
        a, pv = sheets[n][0][VAMP.index("hit")]
        for i, (im, p) in enumerate(ash(Img.of(a), pv, v)):
            out["v%d_ash%d" % (v, i)] = trim(im, p)
    for i in range(7):
        out["dj%d" % i] = cell("dj", i)
    for i in range(4):
        a, pv = sheets["bat"][0][i]
        out["bat%d" % i] = rim(trim(Img.of(a), [pv[0], pv[1] + 24]))  # it flies at the hunter's chest
    out["white"] = blank()
    return out


def blank():
    im = Img(4, 4)
    im.rect(0, 0, 4, 4, (255, 255, 255))
    return trim(im)


def main():
    args = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    if "src" not in args:
        raise SystemExit(__doc__)
    out = args.get("out", os.path.join(ROOT, "game", "art", "club_dawn"))
    os.makedirs(out, exist_ok=True)
    room = {"booth": trim(booth()), "clove": trim(clove(True)), "clove_off": trim(clove(False)), "white": blank()}
    for n in PLACES:
        room[n] = trim(wall(args["src"], n))
    for i in range(8):
        room["disc%d" % i] = trim(disc(i))
    for i in range(3):
        room["sky%d" % i] = trim(sky(i))
        room["slash%d" % i] = (slash(i).px, [])  # whole, so that it turns round the shoulder
    meta = {"people": pack(people(args["src"]), 1024, os.path.join(out, "people.png")),
            "room": pack(room, 566, os.path.join(out, "room.png")), "sun": [SX, SY, SR], "horizon": HORIZON}
    path = os.path.join(out, "dawn_art.json") if "out" in args else os.path.join(ROOT, "game", "data", "dawn_art.json")
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(meta, fh, separators=(",", ":"))
        fh.write("\n")
    print("dawn_art_sheets: people %s, room %s, %d sprites" % (meta["people"]["size"], meta["room"]["size"], len(meta["people"]["rects"]) + len(meta["room"]["rects"])))


if __name__ == "__main__":
    main()
