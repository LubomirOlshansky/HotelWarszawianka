"""Hand-drawn pixel films for quests (skill pixel-scene; F 2026-12-23, of the late striker's goal: "much better ...
scenes more or less in this style"): the picture, the letters, a figure from joints, a ball, a word, confetti.

A film is a list of W x H pictures, FPS a second; `save` makes each point 4 x 4 in the player's 768 x 352 picture.
Nothing is smoothed and nothing comes from the 3D city. The films: oskar.py. Needs numpy and Pillow (never run by
the game or by CI).
"""

import math

import numpy as np
from PIL import Image, ImageDraw

W, H, FPS = 192, 88, 12
INK = (22, 24, 40)
SKIN, SKIN2 = (238, 180, 134), (204, 138, 100)
HAIR, HAIR2 = (196, 84, 40), (138, 52, 30)
GREEN, GREEN2 = (44, 182, 98), (24, 124, 74)
RED, RED2 = (222, 52, 84), (156, 30, 66)
BLUE, BLUE2 = (92, 206, 240), (52, 142, 196)
WHITE, GREY, GREY2 = (250, 246, 236), (188, 190, 206), (128, 132, 160)
GOLD, ORANGE, PINK = (255, 206, 72), (255, 116, 38), (255, 108, 168)
CLEAR = (0, 0, 0, 0)

FONT = {
    "A": "010101111101101", "B": "110101110101110", "C": "011100100100011", "D": "110101101101110",
    "E": "111100110100111", "F": "111100110100100", "G": "011100101101011", "H": "101101111101101",
    "I": "111010010010111", "J": "001001001101010", "K": "101110100110101", "L": "100100100100111",
    "M": "1000111011101011000110001", "N": "10011101101110011001", "O": "010101101101010", "R": "110101110101101",
    "S": "011100010001110", "T": "111010010010010", "U": "101101101101111", "W": "1000110001101011010101010",
    "X": "101101010101101", " ": "000000000000000", "'": "010010000000000", "0": "111101101101111",
    "1": "010110010010111",
}  # fmt: skip
BIG = {
    "G": ["01111", "11000", "11000", "11011", "11001", "11001", "01111"],
    "O": ["01110", "11011", "11011", "11011", "11011", "11011", "01110"],
    "L": ["11000", "11000", "11000", "11000", "11000", "11011", "11111"],
    "!": ["011", "011", "011", "011", "000", "011", "011"],
}


def small(d, x, y, word, c):
    for ch in word:
        w = len(FONT[ch]) // 5
        for i, b in enumerate(FONT[ch]):
            if b == "1":
                d.point((x + i % w, y + i // w), c)
        x += w + 1
    return x


def shade(c, k):
    return tuple(int(v * k) for v in c)


def dither(d, x0, x1, y, a, b):
    for x in range(x0, x1):
        d.point((x, y), a if (x + y) % 2 else b)


class Sprite:
    """Something drawn on its own layer, then put on the picture with a dark line round it."""

    def __init__(self):
        self.im = Image.new("RGBA", (W + 40, H + 40), CLEAR)
        self.d = ImageDraw.Draw(self.im)

    def limb(self, a, b, w, c):
        """A limb `w` points thick: squares stepped along the line, so it has clean corners at any angle."""
        n = max(1, int(max(abs(b[0] - a[0]), abs(b[1] - a[1])) * 2))
        for i in range(n + 1):
            x = a[0] + (b[0] - a[0]) * i / n - (w - 1) / 2
            y = a[1] + (b[1] - a[1]) * i / n - (w - 1) / 2
            x, y = round(x) + 20, round(y) + 20
            self.d.rectangle((x, y, x + w - 1, y + w - 1), c)

    def box(self, x, y, w, h, c):
        x, y = round(x) + 20, round(y) + 20
        self.d.rectangle((x, y, x + w - 1, y + h - 1), c)

    def poly(self, pts, c):
        self.d.polygon([(round(x) + 20, round(y) + 20) for x, y in pts], c)

    def put(self, im, line=True):
        a = np.array(self.im)
        m = a[..., 3] > 0
        if line:
            r = m.copy()
            r[1:] |= m[:-1]
            r[:-1] |= m[1:]
            r[:, 1:] |= m[:, :-1]
            r[:, :-1] |= m[:, 1:]
            a[r & ~m] = (*INK, 255)
        im.alpha_composite(Image.fromarray(a[20:-20, 20:-20]))


def turn(p, deg, n):
    """From `p`, `n` points along `deg`: 0 is straight down, 90 forward (to the right)."""
    r = math.radians(deg)
    return (p[0] + n * math.sin(r), p[1] + n * math.cos(r))


def man(im, hip, kit, lean, near, far, arm, arm2, grin=False, flip=False, band=False, nod=0):
    """A player seen from the side, facing right, on a hip at `hip`. `near` / `far`: thigh and shin; `arm`: upper, fore."""
    s = Sprite()
    layers = []
    neck = turn(hip, 180 - lean, 10)
    for a, b in ((far, True), (near, False)):
        knee = turn(hip, a[0], 6)
        foot = turn(knee, a[1], 6)
        layers.append((b, knee, foot, a))
    sh = turn(hip, 180 - lean, 8.5)

    def leg(l):
        far_, knee, foot, a = l
        k = 0.74 if far_ else 1.0
        s.limb(hip, knee, 3, shade(SKIN, k))
        s.limb(turn(knee, a[1], 1.5), foot, 3, shade(kit["sock"], k))
        toe = turn(foot, a[1] + 90, 3)
        s.limb(foot, toe, 2, shade(kit["boot"], k))
        s.limb(hip, turn(hip, a[0], 3.4), 5, shade(kit["shorts"], k if kit["shorts"] != INK else 1.6))

    def hand(a, k):
        el = turn(sh, a[0], 5)
        wr = turn(el, a[1], 5)
        s.limb(el, wr, 2, shade(SKIN, k))
        s.limb(sh, turn(sh, a[0], 4), 3, shade(kit["top2"] if k == 1.0 else kit["top"], 1.0 if k == 1.0 else 0.55))

    hand(arm2, 0.78)
    leg(layers[0])
    leg(layers[1])
    s.limb(turn(hip, 180 - lean, 1.5), turn(hip, 180 - lean, 8), 6, kit["top"])
    s.limb(turn((hip[0] - 2, hip[1]), 180 - lean, 2), turn((hip[0] - 2, hip[1]), 180 - lean, 8), 2, kit["top2"])
    hx, hy = round(neck[0]) - 3 + nod, round(neck[1]) - 7
    s.box(hx, hy, 8, 8, SKIN)
    s.box(hx, hy + 5, 2, 3, SKIN2)
    s.box(hx - 1, hy - 2, 9, 3, kit["hair"])
    s.box(hx - 1, hy, 3, 6, kit["hair"])
    s.box(hx - 1, hy + 3, 1, 3, kit["hair2"])
    s.box(hx + 1, hy - 3, 5, 1, kit["hair"])
    if band:  # Oskar: curls, a white band, orange glasses
        for i, (x, y) in enumerate(((-2, -2), (-2, 1), (-2, 4), (0, -4), (3, -4), (6, -3), (8, -2))):
            s.box(hx + x, hy + y, 2, 2, kit["hair"] if i % 2 else kit["hair2"])
        s.box(hx + 1, hy, 7, 1, WHITE)
        s.box(hx + 3, hy + 2, 6, 2, GOLD)
        s.box(hx + 4, hy + 2, 1, 1, WHITE)
    else:
        s.box(hx + 5, hy + 2, 1, 2, INK)
    s.box(hx + 8, hy + 3, 1, 2, SKIN)
    if grin:
        s.box(hx + 4, hy + 5, 4, 2, (122, 34, 52))
        s.box(hx + 4, hy + 5, 4, 1, WHITE)
    else:
        s.box(hx + 6, hy + 6, 2, 1, (150, 74, 62))
    hand(arm, 1.0)
    if flip:
        c = round(hip[0]) + 20
        m = s.im.transpose(Image.FLIP_LEFT_RIGHT)
        o = Image.new("RGBA", s.im.size, CLEAR)
        o.paste(m, (2 * c - s.im.size[0] + 1, 0))
        s.im = o
    s.put(im)


def facing(im, x, y, kit, arms, kneel=False, oskar=False, tuck=0.0):
    """A player turned to us, his feet (or knees) at `y`, both arms up: `arms` degrees out from straight up."""
    s = Sprite()
    hip = y - (4 if kneel else 11)
    for q in (-1, 1):
        if kneel:
            s.limb((x + q * 3, hip), (x + q * 5, y - 1), 4, SKIN)
            s.box(x + q * 5 - 2, y - 3, 4, 3, kit["sock"]), s.box(x + q * 8 - 1, y - 2, 3, 2, kit["boot"])
        else:
            kn = (x + q * (3 + 2 * tuck), hip + 5 - tuck)
            ft = (x + q * (3 + tuck), hip + 10 - 4 * tuck)
            s.limb((x + q * 3, hip), kn, 3, SKIN), s.limb(kn, ft, 3, kit["sock"])
            s.box(ft[0] - 2 + (q > 0), ft[1], 4, 2, kit["boot"])
        sh = (x + q * 5, hip - 9)
        a = math.radians(arms * q)
        el = (sh[0] + 5 * math.sin(a), sh[1] - 5 * math.cos(a))
        a = math.radians(arms * q * 0.5)
        s.limb(el, (el[0] + 6 * math.sin(a), el[1] - 6 * math.cos(a)), 2, SKIN)
        s.limb(sh, ((sh[0] + el[0]) / 2, (sh[1] + el[1]) / 2), 3, kit["top2"])
    s.box(x - 5, hip - 2, 11, 5, kit["shorts"])
    s.box(x - 5, hip - 10, 11, 9, kit["top"]), s.box(x + 4, hip - 10, 2, 9, kit["top2"])
    s.box(x - 1, hip - 10, 3, 1, WHITE)
    s.box(x - 4, hip - 19, 9, 9, SKIN), s.box(x - 5, hip - 21, 11, 4, kit["hair"])
    s.box(x - 5, hip - 18, 1, 4, kit["hair"]), s.box(x + 5, hip - 18, 1, 4, kit["hair2"])
    if oskar:
        for i, (a, b) in enumerate(((-7, -20), (-7, -17), (-6, -14), (-5, -23), (-2, -23), (2, -23), (5, -22), (6, -19), (6, -16), (6, -13))):
            s.box(x + a, hip + b, 2, 2, kit["hair"] if i % 2 else kit["hair2"])
        s.box(x - 4, hip - 18, 9, 1, WHITE)
        s.box(x - 4, hip - 16, 4, 2, GOLD), s.box(x + 1, hip - 16, 4, 2, GOLD), s.box(x - 1, hip - 16, 3, 1, ORANGE)
        s.box(x - 3, hip - 16, 1, 1, WHITE), s.box(x + 2, hip - 16, 1, 1, WHITE)
    else:
        s.box(x - 2, hip - 16, 1, 2, INK), s.box(x + 2, hip - 16, 1, 2, INK)
    s.box(x - 2, hip - 13, 5, 2, (122, 34, 52)), s.box(x - 2, hip - 13, 5, 1, WHITE)
    s.put(im)


def running(p):
    """A stride at phase `p` (turns): both legs and both arms, the height of the hip."""
    out = []
    for q in (p, p + 0.5):
        a = q * math.tau
        th = 12 + 46 * math.sin(a)
        out.append((th, th - 12 - 84 * max(0.0, math.cos(a + 0.35))))
    arms = []
    for q in (p + 0.5, p):
        th = 52 * math.sin(q * math.tau)
        arms.append((th, th + 84))
    return out[0], out[1], arms[0], arms[1], 2.2 * abs(math.cos(p * math.tau))


def ball(im, x, y, r, spin):
    s = Sprite()
    cx, cy = round(x) + 20, round(y) + 20
    if 2 < r <= 4:
        s.d.ellipse((cx - r, cy - r, cx + r, cy + r), WHITE)
        s.box(x - 1 + spin % 2, y - 1, 2, 2, INK)
        s.box(x - r + 1, y + 1, 1, 1, INK), s.box(x + r - 1, y - spin % 2, 1, 1, INK), s.box(x, y + r - 1, 2, 1, GREY)
    elif r <= 2:
        s.box(x - 1, y - 1, 3, 3, WHITE)
        s.box(x - 1 + spin % 2, y - 1 + (spin // 2) % 2, 1, 1, INK)
        s.box(x + 1, y + 1, 1, 1, GREY)
    else:
        s.d.ellipse((cx - r, cy - r, cx + r, cy + r), WHITE)
        for i in range(6):
            a = spin * 0.5 + i * math.tau / 5
            q = 0.0 if i == 5 else r * 0.86
            k = max(1, round(r * (0.34 if i == 5 else 0.24)))
            px, py = cx + q * math.cos(a), cy + q * math.sin(a)
            s.d.ellipse((px - k, py - k, px + k, py + k), INK)
        a = np.array(s.im)
        yy, xx = np.mgrid[0 : a.shape[0], 0 : a.shape[1]]
        disc = (xx - cx) ** 2 + (yy - cy) ** 2 <= r * r + r * 0.6
        a[~disc] = 0
        low = disc & ((xx - cx) + (yy - cy) > r * 0.9) & (a[..., 0] > 200)
        a[low] = (*GREY, 255)
        s.im = Image.fromarray(a)
    s.put(im)


def shadow(im, x, y, w, c=(34, 104, 56)):
    d = ImageDraw.Draw(im)
    d.rectangle((x - w, y, x + w, y + 1), c)
    d.rectangle((x - w + 2, y - 1, x + w - 2, y + 2), c)


def word(im, x, y, text, k, c, up=None):
    s = Sprite()
    for n, ch in enumerate(text):
        g = BIG[ch]
        dy = up(n) if up else 0
        for r, line in enumerate(g):
            for i, b in enumerate(line):
                if b == "1":
                    s.box(x + i * k, y + dy + r * k, k, k, c)
                    if r == 0 or g[r - 1][i] == "0":
                        s.box(x + i * k, y + dy + r * k, k, 1, WHITE)
        x += (len(g[0]) + 1) * k
    # A thick dark back, so it stands off the crowd.
    a = np.array(s.im)
    m = a[..., 3] > 0
    b = m.copy()
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1, 2, 3):
            b |= np.roll(np.roll(m, dy, 0), dx, 1)
    a[b & ~m] = (*INK, 255)
    s.im = Image.fromarray(a)
    s.put(im, False)


def confetti(im, t, n=54):
    d = ImageDraw.Draw(im)
    for i in range(n):
        y = (i * 23 + t * (22 + i % 5 * 6)) % (H + 6) - 4
        x = (i * 37 + 4 * math.sin(t * 3 + i)) % W
        c = [GOLD, GREEN, WHITE, PINK][i % 4]
        d.rectangle((x, y, x + (int(t * 6 + i) % 2), y + 1), c)


def picture():
    return Image.new("RGBA", (W, H), (*INK, 255))


def save(path, films):
    """`films`: {scene: [shot, ...]}, a shot being a function that yields pictures."""
    out = {}
    for name, shots in films.items():
        frames = [np.asarray(im.convert("RGB")).repeat(4, 0).repeat(4, 1) for shot in shots for im in shot()]
        out[name] = np.array(frames)
        print(f"{name}: {len(frames)} pictures, {len(frames) / FPS:.1f} s")
    np.savez(path, **out)
