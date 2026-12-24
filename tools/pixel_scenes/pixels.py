"""Turns the pictures kit.gd draws into pixel art (skill `pixel-scene`): a few colours chosen for the scene, each
block takes its most common one, figures get a one pixel ink line, the sky is painted, bubbles hold small icons.

A library: cow.py is how it is used. Needs numpy and Pillow (a tool for making art, never run by the game or CI).
"""

import glob

import numpy as np
from PIL import Image, ImageDraw


def lab(rgb):
    c = np.asarray(rgb, np.float32) / 255
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    l = np.cbrt(
        c
        @ np.array(
            [
                [0.4122214708, 0.2119034982, 0.0883024619],
                [0.5363325363, 0.6806995451, 0.2817188376],
                [0.0514459929, 0.1073969566, 0.6299787005],
            ],
            np.float32,
        )
    )
    return l @ np.array(
        [
            [0.2104542553, 1.9779984951, 0.0259040371],
            [0.7936177850, -2.4285922050, 0.7827717662],
            [-0.0040720468, 0.4505937099, -0.8086757660],
        ],
        np.float32,
    )


W = np.array([1.0, 1.9, 1.9], np.float32)  # hue matters more than brightness, so colours stay apart


def near(px, pal):
    p = lab(px) * W
    q = lab(pal) * W
    out = np.empty(len(p), np.int32)
    for i in range(0, len(p), 200000):
        d = ((p[i : i + 200000, None] - q[None]) ** 2).sum(2)
        out[i : i + 200000] = d.argmin(1)
    return out


def nearest(img, pal):
    f = img.reshape(-1, 3)
    u, inv = np.unique(
        (f[:, 0].astype(np.int32) << 16) | (f[:, 1].astype(np.int32) << 8) | f[:, 2], return_inverse=True
    )
    c = np.stack([u >> 16, (u >> 8) & 255, u & 255], 1)
    return near(c, pal)[inv].reshape(img.shape[:2])


def palette(px, k, keep=(), seed=1, it=24):
    """k colours for these pixels: greedy far-apart start (small accents get their own colour), then k-means."""
    rng = np.random.default_rng(seed)
    px = px[rng.choice(len(px), min(len(px), 30000), replace=False)]
    keep = np.array(keep, np.uint8).reshape(-1, 3)
    P = lab(px) * W
    C = list(lab(keep) * W) if len(keep) else [P.mean(0)]
    d = np.min([((P - c) ** 2).sum(1) for c in C], 0)
    while len(C) < k:
        i = np.argmax(d * (1 + 0 * d)) if len(C) % 2 else rng.choice(len(P), p=d / d.sum())
        C.append(P[i])
        d = np.minimum(d, ((P - P[i]) ** 2).sum(1))
    C = np.array(C)
    n = len(keep)
    for _ in range(it):
        a = ((P[:, None] - C[None]) ** 2).sum(2).argmin(1)
        for j in range(n, k):
            if (a == j).any():
                C[j] = P[a == j].mean(0)
    a = ((P[:, None] - C[None]) ** 2).sum(2).argmin(1)
    out = [keep[j] if j < n else (np.median(px[a == j], 0) if (a == j).any() else [0, 0, 0]) for j in range(k)]
    return np.array(out, np.uint8)


def vote(idx, n, s, mask=None, bonus=None):
    """the most common colour in each s x s block; bonus lifts thin things (lamps, ropes, glasses)"""
    h, w = idx.shape[0] // s, idx.shape[1] // s
    b = idx[: h * s, : w * s].reshape(h, s, w, s).transpose(0, 2, 1, 3).reshape(h * w, -1)
    m = None if mask is None else mask[: h * s, : w * s].reshape(h, s, w, s).transpose(0, 2, 1, 3).reshape(h * w, -1)
    cnt = np.zeros((h * w, n), np.float32)
    r = np.repeat(np.arange(h * w), s * s)
    f = b.ravel()
    if m is not None:
        r = r[m.ravel()]
        f = f[m.ravel()]
    np.add.at(cnt, (r, f), 1)
    if bonus is not None:
        cnt *= bonus
    return cnt.argmax(1).reshape(h, w)


def clean(idx, ok=None, rounds=1):
    """a pixel unlike all four neighbours takes their most common colour"""
    for _ in range(rounds):
        p = np.pad(idx, 1, mode="edge")
        nb = np.stack([p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]])
        lone = (nb != idx).all(0) & ((nb[0] == nb[1]) | (nb[2] == nb[3]))
        if ok is not None:
            lone &= ok
        idx = np.where(lone, np.where(nb[0] == nb[1], nb[0], nb[2]), idx)
    return idx


def grow(m):
    p = np.pad(m, 1)
    return m | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]


def actor(rgba, pal, s=2, ink=(27, 24, 34), bonus=None):
    """-> RGBA sprite at 1/s with a one pixel ink line round it"""
    a = rgba[..., 3] > 127
    idx = nearest(rgba[..., :3], pal)
    h, w = a.shape[0] // s, a.shape[1] // s
    cov = a[: h * s, : w * s].reshape(h, s, w, s).mean((1, 3)) >= 0.45
    v = clean(vote(idx, len(pal), s, a, bonus), cov)
    out = np.zeros((h, w, 4), np.uint8)
    out[cov, :3] = pal[v[cov]]
    out[cov, 3] = 255
    e = grow(cov) & ~cov
    out[e] = (*ink, 255)
    return out


BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0


def sky(w, h, cols, horizon, clouds=(), seed=3, cl=("#fff6e4", "#f3dcc8")):
    """flat bands that meet in a dithered seam, then a few flat-bottomed clouds"""
    c = np.array([[int(x[i : i + 2], 16) for i in (1, 3, 5)] for x in cols], np.uint8)
    n = len(c)
    y = np.arange(h)[:, None] / horizon * n
    b = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    fr = y % 1
    i = np.clip(np.floor(y) + ((fr > 0.78) & ((fr - 0.78) / 0.22 > b)), 0, n - 1).astype(int)
    im = c[i]
    hi, lo = [np.array([int(x[k : k + 2], 16) for k in (1, 3, 5)], np.uint8) for x in cl]
    yy, xx = np.mgrid[:h, :w]
    r = np.random.default_rng(seed)
    for cx, cy, L in clouds:
        m = np.zeros((h, w), bool)
        for k in range(6):
            ox = (k - 2.5) / 2.5 * L * 0.36
            rr = L * (0.2 - 0.028 * abs(k - 2.3)) * (0.8 + 0.4 * r.random())
            m |= (xx - cx - ox) ** 2 + ((yy - cy) * 1.15) ** 2 < rr * rr
        m &= yy <= cy + 1
        im[m] = hi
        low = m & (np.roll(~m, -1, 0) | np.roll(~m, -2, 0) | (yy > cy - 1))
        im[low] = lo
    return im


def over(im, sp, x=0, y=0):
    h, w = sp.shape[:2]
    H, Wd = im.shape[:2]
    x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + w, Wd), min(y + h, H)
    if x1 <= x0 or y1 <= y0:
        return im
    s = sp[y0 - y : y1 - y, x0 - x : x1 - x]
    m = s[..., 3] > 0
    im[y0:y1, x0:x1][m] = s[..., :3][m]
    return im


INK = (27, 24, 34)


def art(rows, cols):
    h, w = len(rows), max(map(len, rows))
    o = np.zeros((h, w, 4), np.uint8)
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in cols:
                c = cols[ch]
                o[y, x] = [int(c[i : i + 2], 16) for i in (1, 3, 5)] + [255]
    return o


def bubble(icon, tail="down", fill="#fffaf0"):
    h, w = icon.shape[:2]
    H, Wd = h + 8, w + 10
    o = np.zeros((H + 5, Wd, 4), np.uint8)
    f = [int(fill[i : i + 2], 16) for i in (1, 3, 5)] + [255]
    o[1 : H - 1, :] = (*INK, 255)
    o[0, 2:-2] = (*INK, 255)
    o[H - 1, 2:-2] = (*INK, 255)
    o[1, 0] = o[1, -1] = o[H - 2, 0] = o[H - 2, -1] = 0
    o[2 : H - 2, 1:-1] = f
    o[1, 2:-2] = f
    o[H - 2, 2:-2] = f
    c = Wd // 2 + (-6 if tail == "left" else 6 if tail == "right" else 0)
    for i in range(5):
        o[H - 1 + i, c - (4 - i) : c + (4 - i) + 1] = (*INK, 255)
    for i in range(4):
        o[H - 1 + i, c - (3 - i) : c + (3 - i) + 1] = f if i < 3 else (*INK, 255)
    s = o[4 : 4 + h, 5 : 5 + w]
    m = icon[..., 3] > 0
    s[m] = icon[m]
    return o


def inked(a):
    p = np.pad(a, ((1, 1), (1, 1), (0, 0)))
    m = p[..., 3] > 0
    e = grow(m) & ~m
    p[e] = (*INK, 255)
    return p


def join(*a, gap=3):
    h = max(x.shape[0] for x in a)
    w = sum(x.shape[1] for x in a) + gap * (len(a) - 1)
    o = np.zeros((h, w, 4), np.uint8)
    x = 0
    for i in a:
        y = (h - i.shape[0]) // 2
        o[y : y + i.shape[0], x : x + i.shape[1]] = i
        x += i.shape[1] + gap
    return o


def epx(a):
    h, w = a.shape[:2]
    k = a.astype(np.uint32)
    c = (k[..., 0] << 24) | (k[..., 1] << 16) | (k[..., 2] << 8) | k[..., 3]
    p = np.pad(c, 1, mode="edge")
    A, D, L, R = p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]
    o = np.zeros((h * 2, w * 2), np.uint32)
    o[::2, ::2] = np.where((L == A) & (L != D) & (A != R), A, c)
    o[::2, 1::2] = np.where((A == R) & (A != L) & (R != D), R, c)
    o[1::2, ::2] = np.where((D == L) & (D != R) & (L != A), L, c)
    o[1::2, 1::2] = np.where((R == D) & (R != A) & (D != L), D, c)
    return np.stack([(o >> 24) & 255, (o >> 16) & 255, (o >> 8) & 255, o & 255], -1).astype(np.uint8)


def pop(im, b, x, y, i):
    if i < 0:
        return im
    if i == 0:
        b = b[-8:, b.shape[1] // 2 - 9 : b.shape[1] // 2 + 9]
    b = epx(b)
    return over(im, b, x * 2 - b.shape[1] // 2, y * 2 - b.shape[0] + (2 if i == 1 else 0))


def text(im, xy, t, f, c):
    m = Image.new("1", (500, 60))
    ImageDraw.Draw(m).text((4, 4), t, 1, f)
    m = np.array(m)
    e = m.copy()
    for _ in range(2):
        e = grow(e)
    o = np.zeros(m.shape + (4,), np.uint8)
    o[e] = (*INK, 255)
    o[m] = [int(c[i : i + 2], 16) for i in (1, 3, 5)] + [255]
    over(im, o, *xy)


def scene(folder, sky_rgb, horizon, clouds, kb=72, ka=56, s=2):
    """The pictures kit.gd drew into `folder`, as pixel art: a_NN.png the actors, bg_NN.png the city from picture NN on.
    kb, ka: colours for the city and for the actors. Clouds are (x, y, length), all in the scene's pixels."""
    fs = sorted(glob.glob(folder + "/a_*.png"))
    bgs = sorted(glob.glob(folder + "/bg_*.png"))
    first = np.array(Image.open(bgs[0]))
    h, w = first.shape[0] // s, first.shape[1] // s
    painted = sky(w, h, sky_rgb, horizon, clouds)
    pal = palette(first[first[..., 3] > 127][:, :3], kb)
    city = {}
    for b in bgs:
        r = np.array(Image.open(b))
        a = r[..., 3] > 127
        cov = a.reshape(h, s, w, s).mean((1, 3)) >= 0.4
        v = clean(vote(nearest(r[..., :3], pal), len(pal), s, a), cov, 2)
        im = painted.copy()
        im[cov] = pal[v[cov]]
        city[int(b[-6:-4])] = im
    rs = [np.array(Image.open(f)) for f in fs]
    for r in rs:  # kit.gd mask_below
        r[(r[..., 0] > 240) & (r[..., 1] < 15) & (r[..., 2] > 240), 3] = 0
    ap = palette(np.concatenate([r[r[..., 3] > 200][::7, :3] for r in rs[::6]]), ka)
    return [over(city[max(q for q in city if q <= i)].copy(), actor(r, ap, s)) for i, r in enumerate(rs)]
