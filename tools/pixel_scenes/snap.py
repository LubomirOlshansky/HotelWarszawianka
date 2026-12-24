"""Puts a drawn picture on our pixel grid: one palette, then the commonest colour of each square, never an average.

usage: python3 snap.py RAW.png OUT.png --scale=PX [--cells=COLSxROWS] [--cut] [--colours=N] [--night]
RAW is a picture that only looks like pixel art (Codex image generation, a painted sketch): its "pixels" have no single
size, so ours are forced on it. `--scale`: how many of its pixels make one point. With `--cells` it is a pose sheet on flat
magenta (#FF00FF): the magenta goes clear, every pose keeps its place in its cell (a pose that leans over its cell's edge is
kept whole; each cell gets PAD points of room on every side), and the ink line is closed round it. `--cut` cuts strictly at the
cells' edges instead: for heads and shoulders that touch their neighbours. `--night` (a place): stone and sky go darker and
bluer so that dark clothes stand out before them, while lamps, lit windows and reds keep their colour. Needs numpy and Pillow.
"""

import sys

import numpy as np
from PIL import Image

INK = (22, 24, 40)
PAD = 12
## A colour this dark (r + g + b) is the ink line's.
DARK = 84


def oklab(c):
    c = np.asarray(c, float) / 255
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m = [[0.4122214708, 0.2119034982, 0.0883024619], [0.5363325363, 0.6806995451, 0.2817188376], [0.0514459929, 0.1073969566, 0.6299787005]]
    n = [[0.2104542553, 1.9779984951, 0.0259040371], [0.793617785, -2.428592205, 0.7827717662], [-0.0040720468, 0.4505937099, -0.808675766]]
    return np.cbrt(c @ np.array(m)) @ np.array(n) * [1, 1.6, 1.6]


def near(lab, centres):
    return ((lab[:, None] - centres[None]) ** 2).sum(2)


def palette(pixels, count):
    """`count` colours: the farthest first, so that a small accent (a pink mohawk, a yellow lamp) keeps its own."""
    _, inv, n = np.unique(pixels[::5] >> 3, axis=0, return_inverse=True, return_counts=True)
    c = np.stack([np.bincount(inv.ravel(), pixels[::5, i]) / n for i in range(3)], 1)
    w, lab = n**0.5, oklab(c)
    centres = lab[[int(np.argmax(w))]]
    while len(centres) < count:
        centres = np.vstack([centres, lab[np.argmax(near(lab, centres).min(1) * w)]])
    for _ in range(25):
        a = near(lab, centres).argmin(1)
        centres = np.array([np.average(lab[a == i], axis=0, weights=w[a == i]) if (a == i).any() else centres[i] for i in range(count)])
    a = near(lab, centres).argmin(1)
    pal = np.array([np.average(c[a == i], axis=0, weights=w[a == i]) if (a == i).any() else INK for i in range(count)]).round().astype(np.uint8)
    pal[pal.astype(int).sum(1) < DARK] = INK
    return pal


def night(pal):
    """What glows (yellow light, red light) keeps its colour, everything else goes darker and a little bluer."""
    out = pal.astype(float)
    for i, c in enumerate(pal.astype(int)):
        warm = c[0] - c[2]
        if c[0] > 2 * c[1] + 20 or (warm > 70 and c[0] > 150) or (warm > 28 and c[0] > 235):
            continue
        out[i] = c * (0.70 if c.sum() > 560 else 0.62) * np.array([0.94, 0.96, 1.08])
    return out.clip(0, 255).round().astype(np.uint8)


def index(a, pal):
    q = a >> 2
    u, inv = np.unique((q[..., 0].astype(int) << 12) | (q[..., 1].astype(int) << 6) | q[..., 2], return_inverse=True)
    rgb = np.stack([(u >> 12) & 63, (u >> 6) & 63, u & 63], 1) * 4 + 2
    return near(oklab(rgb), oklab(pal)).argmin(1)[inv].reshape(a.shape[:2])


def squares(ix, kinds, scale, ink):
    """The commonest kind in the middle of each square; the ink counts a little more, so that thin lines live."""
    h, w = int(ix.shape[0] / scale), int(ix.shape[1] / scale)
    out = np.zeros((h, w), int)
    weight = np.ones(kinds)
    weight[ink] = 1.25
    m = int(scale // 6)
    for j in range(h):
        y0, y1 = round(j * scale), round((j + 1) * scale)
        for i in range(w):
            x0, x1 = round(i * scale), round((i + 1) * scale)
            out[j, i] = (np.bincount(ix[y0 + m : y1 - m, x0 + m : x1 - m].ravel(), minlength=kinds) * weight).argmax()
    return out


def pieces(solid):
    """Labels the separate things on a sheet."""
    lab = np.zeros(solid.shape, int)
    n = 0
    for s in zip(*np.where(solid)):
        if lab[s]:
            continue
        n += 1
        lab[s] = n
        todo = [s]
        while todo:
            y, x = todo.pop()
            for t in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1), (y - 1, x - 1), (y + 1, x + 1), (y - 1, x + 1), (y + 1, x - 1)):
                if 0 <= t[0] < solid.shape[0] and 0 <= t[1] < solid.shape[1] and solid[t] and not lab[t]:
                    lab[t] = n
                    todo.append(t)
    return lab, n


def close_line(a):
    """Ink where a colour stands at the open edge, outside it: the line stays one point thick."""
    solid = a[..., 3] > 0
    bare = solid & (a[..., :3] != INK).any(-1)
    r = np.zeros(solid.shape, bool)
    r[1:] |= bare[:-1]
    r[:-1] |= bare[1:]
    r[:, 1:] |= bare[:, :-1]
    r[:, :-1] |= bare[:, 1:]
    a[r & ~solid] = (*INK, 255)
    return a


def sheet(a, pal, scale, cols, rows, magenta, cut):
    ix = index(a, pal)
    ix[magenta] = len(pal)
    pts = squares(ix, len(pal) + 1, scale, (pal == INK).all(1).nonzero()[0])
    solid = pts < len(pal)
    lab, n = pieces(solid) if not cut else (np.zeros(solid.shape, int), cols * rows)
    cw, ch = pts.shape[1] / cols, pts.shape[0] / rows
    if cut:
        yy, xx = np.indices(solid.shape)
        lab = np.where(solid, np.minimum(rows - 1, yy // ch) * cols + np.minimum(cols - 1, xx // cw) + 1, 0).astype(int)
    w, h = round(cw) + 2 * PAD, round(ch) + 2 * PAD
    out = np.zeros((h * rows, w * cols, 4), np.uint8)
    rgba = np.dstack([np.vstack([pal, [[0, 0, 0]]])[pts], np.where(solid, 255, 0)]).astype(np.uint8)
    for k in range(1, n + 1):
        ys, xs = np.where(lab == k)
        if len(ys) < 6:
            continue
        c, r = min(cols - 1, int(xs.mean() / cw)), min(rows - 1, int(ys.mean() / ch))
        y, x = ys - round(r * ch) + PAD, xs - round(c * cw) + PAD
        ok = (y >= 0) & (y < h) & (x >= 0) & (x < w)
        out[r * h + y[ok], c * w + x[ok]] = rgba[ys[ok], xs[ok]]
    return close_line(out)


def main():
    files = [a for a in sys.argv[1:] if not a.startswith("--")]
    given = dict((a[2:] + "=").split("=", 1) for a in sys.argv[1:] if a.startswith("--"))
    if len(files) != 2 or "scale" not in given:
        sys.exit(__doc__)
    a = np.array(Image.open(files[0]).convert("RGB"))
    scale, count = float(given["scale"].rstrip("=")), int(given.get("colours", "32").rstrip("="))
    if "cells" in given:
        cols, rows = (int(v) for v in given["cells"].rstrip("=").split("x"))
        r, g, b = (a[..., i].astype(int) for i in range(3))
        magenta = (r > 140) & (b > 140) & (g < 120) & (abs(r - b) < 80)
        out = sheet(a, palette(a[~magenta], count), scale, cols, rows, magenta, "cut" in given)
        im = Image.fromarray(out)
    else:
        pal = palette(a.reshape(-1, 3), count)
        ix = squares(index(a, pal), count, scale, (pal == INK).all(1).nonzero()[0])
        im = Image.fromarray((night(pal) if "night" in given else pal)[ix])
    im.save(files[1])
    print(f"{files[1]}: {im.size[0]} x {im.size[1]} points")


if __name__ == "__main__":
    main()
