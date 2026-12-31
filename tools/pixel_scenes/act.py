"""The kit for drawn scenes with people who act: 240 x 111 points shown at twice the size, one sheet of eight pictures for
each movement, and everything else (camera, props, leaves, light) moved in code in between.

usage: from act import *   (hero.py is the example: read it next to its film)

- `cells` cuts a sheet without trimming, `pin` finds the point a figure stands on (feet, a chair's castor, under the head),
  `put` draws it there: so eight drawings that sit a little differently in their cells don't jump.
- `at(table, f)` reads a hand-made timing: which drawing in which picture. Fast in the middle of a move, held at its end.
- `ease`, `settle`: how a camera or a chair comes to rest; `lean` bends a plant or a badge, `glow` lays light over a part.
- `film` saves the scenes of a quest and prints how many pictures repeat the one before: a hint only (the cow on the roof has 81 % and is F's favourite).
"""

import math
import pathlib
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = pathlib.Path(__file__).parent
ART = HERE / "art"
INK, PAPER, GOLD = (22, 24, 40), (250, 246, 236), (255, 205, 60)
W, H = 240, 111


def cells(path, cols, rows=2):
    a = Image.open(path).convert("RGBA")
    v = np.array(a).astype(int)
    v[(v[..., 0] > 150) & (v[..., 2] > 150) & (v[..., 1] < 70)] = 0  # what is left of the magenta
    v[(v[..., 3] > 0) & (v[..., 0] > 100) & (v[..., 2] > 100) & (v[..., 1] < np.minimum(v[..., 0], v[..., 2]) - 60)] = (*INK, 255)
    a = Image.fromarray(v.astype(np.uint8))
    w, h = a.width // cols, a.height // rows
    return [a.crop((c * w, r * h, c * w + w, r * h + h)) for r in range(rows) for c in range(cols)]


def tidy(im, least=60, hole=14):
    """A drawn sheet's crumbs go, and its pinholes close."""
    from snap import pieces

    a = np.array(im)
    lab, n = pieces(a[..., 3] > 0)
    for k in range(1, n + 1):
        if (lab == k).sum() < least:
            a[lab == k] = 0
    lab, n = pieces(a[..., 3] == 0)
    for k in range(1, n + 1):
        ys, xs = np.where(lab == k)
        if len(ys) < hole and xs.min() > 0:
            for y, x in zip(ys, xs):
                a[y, x] = a[y, x - 1]
    return Image.fromarray(a)


def calm(im, odd=0):
    """A place made small gets crumbs: a point unlike all four neighbours takes the colour of the one above it."""
    a = np.array(im)
    p = a[1:-1, 1:-1]
    alone = np.ones(p.shape[:2], bool)
    for other in (a[:-2, 1:-1], a[2:, 1:-1], a[1:-1, :-2], a[1:-1, 2:]):
        alone &= (p != other).any(-1)
    half = np.indices(alone.shape).sum(0) % 2 == odd  # not two neighbours at once
    p[alone & half] = a[:-2, 1:-1][alone & half]
    return Image.fromarray(a)


def pin(im, by="feet"):
    """The picture and the point it stands on: the middle of the feet, the lowest left point, or below the head."""
    ys, xs = np.where(np.array(im)[..., 3] > 0)
    low = xs[ys > ys.max() - 9]
    x = {"feet": (low.min() + low.max()) // 2, "castor": low.min(), "head": int(xs[ys < ys.min() + 14].mean())}[by]
    return im, int(x), int(ys.max()) + 1


def level(poses):
    """All on the ground line of the lowest: in a walk or a jump the body goes up, not the ground."""
    y = max(p[2] for p in poses)
    return [(a, x, y) for a, x, _ in poses]


def flip(im):
    return im.transpose(Image.FLIP_LEFT_RIGHT)


def lay(im, a, x, y):
    """Any picture at any place, also partly outside."""
    x, y = round(x), round(y)
    box = (max(0, -x), max(0, -y), min(a.width, im.width - x), min(a.height, im.height - y))
    if box[2] > box[0] and box[3] > box[1]:
        im.alpha_composite(a.crop(box), (max(0, x), max(0, y)))


def shadow(im, x0, x1, y):
    flat = Image.new("RGBA", im.size)
    ImageDraw.Draw(flat).ellipse((x0, y - 4, x1, y + 2), fill=(30, 18, 60, 110))
    im.alpha_composite(flat)


def put(im, pose, x, y, dark=True):
    a, ax, ay = pose
    if dark:
        b = a.getbbox()
        shadow(im, x + b[0] - ax - 1, x + b[2] - ax + 3, y)
    lay(im, a, x - ax, y - ay)


def glow(im, points, fill):
    """Light over a part of the picture."""
    flat = Image.new("RGBA", im.size)
    ImageDraw.Draw(flat).polygon(points, fill=fill)
    im.alpha_composite(flat)


def lean(im, k, foot):
    """The picture bent sideways: `k` points at its top, nothing below `foot`."""
    a = np.array(im)
    out = np.zeros_like(a)
    for y in range(a.shape[0]):
        d = round(k * max(0, foot - y) / foot)
        out[y, max(0, d) : a.shape[1] + min(0, d)] = a[y][max(0, -d) : a.shape[1] - max(0, d)]
    return Image.fromarray(out)


def mend(im, edge=3):
    """Black specks inside a drawing take the colour beside them. The outline, at the edge, stays."""
    a = np.array(im)
    h, w = a.shape[:2]
    solid = np.pad(a[..., 3] > 0, edge)
    inside = np.ones((h, w), bool)
    for dy in range(-edge, edge + 1):
        for dx in range(-edge, edge + 1):
            inside &= solid[edge + dy : edge + dy + h, edge + dx : edge + dx + w]
    for _ in range(12):
        dark = inside & (np.abs(a[..., :3].astype(int) - INK[:3]).sum(2) < 12)
        if not dark.any():
            break
        was = a.copy()
        for y, x in zip(*np.where(dark)):
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                if not dark[y + dy, x + dx]:
                    a[y, x] = was[y + dy, x + dx]
                    break
    return Image.fromarray(a)


def cast(im, a, x, y, dark=(90, 60, 100, 70)):
    """The flat shadow of a thing on the wall behind it."""
    v = np.array(a)
    v[v[..., 3] > 0] = dark
    lay(im, Image.fromarray(v), x, y)


def ease(u):
    return 1 - (1 - min(1, max(0, u))) ** 2.2


def settle(t, size, speed=1.1, dies=3.0):
    """What is left of a knock `t` pictures ago: down, up, down, still."""
    return size * math.exp(-t / dies) * math.cos(t * speed) if t >= 0 else 0


def at(table, f):
    """`table`: pairs of (from this picture on, this drawing)."""
    out = table[0][1]
    for start, pose in table:
        if f >= start:
            out = pose
    return out


def close(im):
    return im.resize((W * 2, H * 2), Image.NEAREST)


def fewer(shot, most=104):
    """The sheets came from many drawings, each with its own browns: a shot's rarest colours become their nearest
    neighbour until `most` are left, the same for all its pictures, so nothing flickers."""
    a = np.stack([np.array(im.convert("RGB")) for im in shot]).astype(np.int64)
    key = a[..., 0] << 16 | a[..., 1] << 8 | a[..., 2]
    known, back, count = np.unique(key, return_inverse=True, return_counts=True)
    rgb = np.stack([known >> 16, known >> 8 & 255, known & 255], 1).astype(float)
    to, alive = np.arange(len(known)), np.ones(len(known), bool)
    for _ in range(len(known) - most):
        # the cheapest to lose: few points, and a neighbour close by
        far = ((rgb[:, None] - rgb[None]) ** 2).sum(2)
        far[~alive] = far[:, ~alive] = np.inf
        np.fill_diagonal(far, np.inf)
        cost = far.min(1) * np.maximum(count, 40)
        i = int(np.argmin(np.where(alive, cost, np.inf)))
        j = int(far[i].argmin())
        to[to == i], alive[i] = j, False
        count[j] += count[i]
    return rgb[to][back.reshape(key.shape)].astype(np.uint8)


def film(films):
    """`python3 QUEST.py FRAMES.npz [scene ...]`"""
    out = {}
    for name, shots in films.items():
        if len(sys.argv) < 3 or name in sys.argv[2:]:
            parts = [fewer(s()) for s in shots]
            a = out[name] = np.concatenate(parts)
            same = (a[1:] == a[:-1]).all((1, 2, 3)).mean()
            print(f"{name}: {len(a)} pictures, shots {[len(p) for p in parts]}, {same:.0%} repeat the one before")
    np.savez_compressed(sys.argv[1], **out)
