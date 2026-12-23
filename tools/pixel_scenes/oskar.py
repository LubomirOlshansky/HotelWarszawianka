"""The late striker's goal (striker_lift.gd): a film drawn pixel by pixel, no 3D in it (F 2026-12-23: Oskar as true
pixel art, big pixels, the goal itself). 192 x 88 points, each 4 x 4 in the player's 768 x 352 picture.

usage: python3 oskar.py FRAMES.npz   (then pack.py FRAMES.npz oskar_goal DIR --fps=12, and pack.gd)
The shots: the sofa comes down on its rope and he hops off; he runs past two of KISIEL's; the boot; the keeper too
late; the stand; his knees and the pile.
"""

import math
import sys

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
GRASS = [(66, 164, 76), (54, 146, 68)]
SKY = [(48, 44, 104), (92, 62, 138), (166, 84, 142), (236, 124, 116), (255, 180, 108)]
STAND, STAND2 = (24, 56, 58), (17, 40, 46)
CLEAR = (0, 0, 0, 0)

FONT = {
    "A": "010101111101101", "B": "110101110101110", "C": "011100100100011", "D": "110101101101110",
    "E": "111100110100111", "F": "111100110100100", "G": "011100101101011", "I": "111010010010111",
    "K": "101110100110101", "L": "100100100100111", "M": "101111111101101", "N": "110101101101101",
    "O": "010101101101010", "R": "110101110101101", "S": "011100010001110", "T": "111010010010010",
    "U": "101101101101111", "X": "101101010101101", "0": "111101101101111", "1": "010110010010111",
    "'": "010010000000000", " ": "000000000000000",
}  # fmt: skip
BIG = {
    "G": ["01111", "11000", "11000", "11011", "11001", "11001", "01111"],
    "O": ["01110", "11011", "11011", "11011", "11011", "11011", "01110"],
    "L": ["11000", "11000", "11000", "11000", "11000", "11011", "11111"],
    "!": ["011", "011", "011", "011", "000", "011", "011"],
}


def small(d, x, y, word, c):
    for ch in word:
        for i, b in enumerate(FONT[ch]):
            if b == "1":
                d.point((x + i % 3, y + i // 3), c)
        x += 4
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


OSKAR = {"top": GREEN, "top2": GREEN2, "shorts": WHITE, "sock": GREEN, "boot": ORANGE, "hair": HAIR, "hair2": HAIR2}
MATE = {"top": GREEN, "top2": GREEN2, "shorts": WHITE, "sock": GREEN, "boot": INK, "hair": (70, 46, 38), "hair2": (46, 30, 28)}
BALD = MATE | {"hair": (232, 190, 96), "hair2": (188, 140, 62)}
FOE = {"top": RED, "top2": RED2, "shorts": INK, "sock": RED, "boot": WHITE, "hair": (52, 40, 44), "hair2": (34, 28, 34)}
KEEPER = {"top": BLUE, "top2": BLUE2, "shorts": (44, 52, 92), "sock": BLUE, "boot": GOLD, "hair": (232, 190, 96), "hair2": (188, 140, 62)}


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


# --- Stadion Leguminy ---------------------------------------------------------------------------


def fan(d, x, y, i, row, up, k=1.0):
    roll = (i * 7 + row * 13 + i * row * 3) % 11
    c = GREEN if roll < 6 else WHITE if roll < 8 else GOLD if roll == 8 else GREEN2
    c, skin = shade(c, k), shade([SKIN, SKIN2, (150, 98, 74)][(i + row * 2) % 3], k)
    d.rectangle((x, y + 2, x + 2, y + 5), c)
    d.rectangle((x, y - 1, x + 2, y + 1), skin)
    d.line((x, y - 1, x + 2, y - 1), shade([HAIR2, INK, (120, 84, 50), GREEN2][(i * 3 + row) % 4], max(k, 0.8)))
    if up:
        d.line((x - 1, y - 2, x - 1, y + 2), skin)
        d.line((x + 3, y - 2, x + 3, y + 2), skin)
        if roll == 3:  # a scarf held up
            d.line((x - 1, y - 3, x + 3, y - 3), GOLD)


def stands(d, top, low, cam, t, joy, rows=4, step=7):
    d.rectangle((0, top, W, low), STAND)
    for r in range(rows):
        y = top + 4 + r * step
        d.rectangle((0, y + 5, W, y + 5), STAND2)
        for i in range(-1, W // 5 + 3):
            n = i + int(cam) // 5
            x = n * 5 - int(cam) + (r % 2) * 2
            if (n * 5 + r * 7) % 13 == 0:
                continue
            if joy:
                hop, up = int(3.4 * abs(math.sin(t * 8.5 + n * 1.7 + r))), True
            else:
                w = math.sin(t * 4.2 - n * 0.16)
                hop, up = (2 if w > 0.9 else 0), w > 0.8
            fan(d, x, y - hop, n, r, up, 0.62 + 0.38 * (r + 1) / rows)


def far_view(im, t, cam, score, joy):
    """The sky, the Palace over the roof, the folded roof, the stand, the boards, the grass."""
    d = ImageDraw.Draw(im)
    edges = [0, 5, 10, 15, 19]
    for i, c in enumerate(SKY):
        d.rectangle((0, edges[i], W, 22), c)
        if i:
            dither(d, 0, W, edges[i] - 1, SKY[i - 1], c)
    # The Palace of Culture over the roof's edge: the wide foot, the corner turrets, the tower, the clock, the spire.
    x, c = 88 - int(cam * 0.1), (66, 44, 104)
    d.rectangle((x - 15, 18, x + 15, 24), c)
    for q in (-15, -9, 9, 15):
        d.rectangle((x + q - 1, 16, x + q + 1, 20), c)
        d.point((x + q, 15), c)
    for w, y in ((13, 14), (9, 9), (5, 6), (3, 4)):
        d.rectangle((x - w // 2, y, x + w // 2, 22), c)
    d.line((x, 0, x, 4), c)
    d.rectangle((x - 1, 10, x + 1, 12), (255, 236, 170))
    d.point([(x - 3, 15), (x + 2, 17), (x + 4, 15), (x - 5, 17), (x, 19), (x - 13, 19), (x + 12, 19)], GOLD)
    # The roof: white folds, like the real one's.
    for px in range(W):
        k = (px + int(cam * 0.6)) % 14
        peak = 20 + (k // 3 if k < 7 else (13 - k) // 3)
        d.line((px, peak, px, 25), WHITE if k < 7 else GREY)
        d.point((px, 25), GREY2)
    d.rectangle((0, 26, W, 27), INK)
    for i in range(9):
        x = i * 28 - int(cam * 0.6) % 28
        d.rectangle((x, 26, x + 8, 26), (255, 252, 214))
    stands(d, 28, 49, cam * 0.8, t, joy, 3)
    # The scoreboard hangs from the roof.
    x = 138 - int(cam * 0.6)
    d.rectangle((x - 1, 25, x + 47, 42), GREY2)
    d.rectangle((x, 26, x + 46, 41), INK)
    small(d, x + 3, 28, "LEGUMINA", (108, 240, 150))
    small(d, x + 40, 28, str(score), GOLD if joy and int(t * 6) % 2 else WHITE)
    small(d, x + 3, 35, "KISIEL", (255, 132, 160))
    small(d, x + 40, 35, "0", WHITE)
    # The boards.
    d.rectangle((0, 48, W, 55), INK)
    x = -(int(cam) % 212)
    while x < W:
        for word, c in (("BIEDRONIX", (255, 210, 60)), ("KEBAB FM", (255, 132, 160)), ("FROGS", (108, 240, 150)), ("ROSOMAK", (120, 214, 250)), ("COTAM", WHITE)):
            x = small(d, x + 6, 50, word, c) + 5
            d.rectangle((x - 2, 48, x - 2, 55), GREY2)
        x += 2
    for i in range(-1, 10):
        x0 = i * 24 - int(cam) % 48
        d.rectangle((x0, 56, x0 + 23, H), GRASS[i % 2])
    d.rectangle((0, 58, W, 58), shade(WHITE, 0.94))
    for i in range(60):  # tufts, so the run is seen to move
        x = (i * 53) % 260 - int(cam) % 260
        d.point((x if x >= 0 else x + 260, 61 + (i * 29) % 26), GRASS[(i + 1) % 2] if i % 3 else (92, 188, 92))


def shadow(im, x, y, w):
    d = ImageDraw.Draw(im)
    d.rectangle((x - w, y, x + w, y + 1), (34, 104, 56))
    d.rectangle((x - w + 2, y - 1, x + w - 2, y + 2), (34, 104, 56))


def sofa(im, x, y, tilt, lying):
    """The club's sofa, `y` its feet; with Oskar and his smoothie on it."""
    s = Sprite()

    def b(dx, dy, w, h, c):
        for i in range(w):
            s.box(x + dx + i, y + dy + round(tilt * (dx + i)), 1, h, c)

    b(-17, -13, 35, 9, WHITE)
    b(-14, -11, 1, 1, GOLD), b(-5, -11, 1, 1, GOLD), b(4, -11, 1, 1, GOLD), b(13, -11, 1, 1, GOLD)
    if not lying:
        b(-15, -8, 5, 4, (134, 82, 196))
    b(-16, -5, 33, 3, (222, 206, 200))
    b(-17, -2, 35, 1, GOLD)
    b(-20, -9, 5, 8, WHITE), b(16, -9, 5, 8, WHITE)
    b(-20, -4, 5, 3, GREY), b(16, -4, 5, 3, GREY)
    b(-18, -1, 2, 2, GOLD), b(17, -1, 2, 2, GOLD)
    if lying:
        b(-15, -10, 5, 5, (134, 82, 196))
        b(-6, -9, 9, 5, GREEN), b(-6, -5, 9, 1, GREEN2)
        b(3, -8, 4, 4, WHITE), b(7, -7, 4, 3, SKIN), b(10, -7, 4, 3, GREEN), b(14, -10, 2, 5, ORANGE)
        b(-13, -16, 8, 8, SKIN), b(-14, -18, 9, 3, HAIR), b(-15, -16, 3, 6, HAIR), b(-15, -12, 2, 2, HAIR2)
        b(-12, -16, 7, 1, WHITE), b(-10, -14, 6, 2, GOLD), b(-9, -11, 4, 1, WHITE), b(-9, -10, 4, 1, (122, 34, 52))
        b(0, -15, 3, 5, PINK), b(-1, -16, 5, 1, WHITE), b(1, -19, 1, 3, RED), b(-3, -10, 4, 2, SKIN)
    s.put(im)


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


# --- the shots ----------------------------------------------------------------------------------

TURF = 80


def picture():
    return Image.new("RGBA", (W, H), (*INK, 255))


def arrives():
    """The sofa swings in on the rope; he is off it before the rope is slack."""
    for f in range(26):
        t = f / FPS
        im = picture()
        far_view(im, t, 0, 0, False)
        k = min(1.0, t / 1.15)
        k = 1 - (1 - k) ** 2
        sw = math.sin(t * 5.2) * (1 - k)
        x, y = 48 + 16 * sw, 14 + (TURF - 14) * k
        shadow(im, round(x), TURF, round(8 + 12 * k))
        rope = Sprite()
        if t < 1.3:
            hook = (x - 5 * sw, y - 34)
            for q in (-17, 17):
                rope.limb((x + q, y - 9 + 0.12 * sw * q), hook, 1, ORANGE)
            rope.limb(hook, (x - 14 * sw, -20), 1, (150, 236, 150))
            rope.box(hook[0] - 1, hook[1] - 3, 3, 4, GOLD)
        else:
            up = (t - 1.3) * 90
            rope.limb((x, y - 34 - up), (x, -20), 1, (150, 236, 150))
            rope.box(x - 1, y - 37 - up, 3, 4, GOLD)
        rope.put(im)
        sofa(im, round(x), round(y), 0.12 * sw, t < 1.35)
        if t >= 1.35:
            j = min(1.0, (t - 1.35) / 0.4)
            hx = 50 + 26 * j
            hy = TURF - 22 + 9 * j - 26 * j * (1 - j)
            if j < 1:
                man(im, (hx, hy), OSKAR, 4, (70, 20), (30, -40), (76, 130), (-80, -120), True, band=True)
            else:
                p = (t - 1.75) * 2.6
                n, fa, a, b, up = running(p)
                man(im, (76 + (t - 1.75) * 62, TURF - 12 - up), OSKAR, 16, n, fa, a, b, True, band=True)
        yield im


def runs():
    """Past one who slides under him and one who is left turning; the camera runs along."""
    n_ = 25
    for f in range(n_):
        t = f / FPS
        im = picture()
        cam = 30 + 118 * t
        far_view(im, t + 2.2, cam, 0, False)
        ox = 66 + 8 * t
        jump = 0.0
        if 0.42 < t < 1.0:
            j = (t - 0.42) / 0.58
            jump = 4 * 17 * j * (1 - j)
        # Dust and lines behind him.
        d = ImageDraw.Draw(im)
        for i in range(5):
            x = ox - 16 - ((f * 5 + i * 11) % 30)
            if jump < 2:
                d.rectangle((x, TURF - 1 - i % 3, x + 2, TURF - i % 3), (150, 212, 130))
            d.line((x - 14, 52 + i * 6, x - 6, 52 + i * 6), (214, 240, 206))
        # The slide tackle, from the right.
        sx = 196 - 200 * max(0.0, t - 0.05)
        if sx > -30:
            shadow(im, round(sx), TURF + 1, 12)
            man(im, (sx, TURF - 3), FOE, -52, (84, 84), (64, 20), (-60, -90), (-40, -80), flip=True)
        # The second one: runs at him, is turned round, and sits down.
        ex = 330 - 178 * t
        if -30 < ex < 215:
            shadow(im, round(ex), TURF - 5, 9)
            if ex > ox + 8:
                a, b, c, e, up = running(t * 2.4)
                man(im, (ex, TURF - 18 - up), FOE, 12, a, b, c, e, flip=True)
            else:
                man(im, (ex, TURF - 10), FOE, -18, (84, 60), (72, 88), (-50, -20), (-30, -10), flip=True, nod=1)
        shadow(im, round(ox), TURF + 1, 9 - int(jump / 5))
        if jump:
            man(im, (ox, TURF - 13 - jump), OSKAR, 14, (74, 40), (-32, -86), (-70, 10), (70, 120), True, band=True)
        else:
            a, b, c, e, up = running(t * 2.7)
            man(im, (ox, TURF - 12 - up), OSKAR, 20, a, b, c, e, True, band=True)
        hop = 5 * abs(math.sin(t * 8.5)) if not jump else jump * 1.05
        ball(im, ox + 17 + 3 * math.sin(t * 8.5), TURF - 2 - hop, 2, f // 2)
        yield im


def boot():
    """The boot and the ball, huge."""
    for f in range(9):
        im = picture()
        d = ImageDraw.Draw(im)
        hit = f >= 4
        for i, c in enumerate((SKY[0], STAND2, STAND)):
            d.rectangle((0, i * 12, W, H), c)
        for i in range(60):
            x, y = (i * 37 - f * 7) % 206 - 6, 26 + (i * 17) % 24
            c = [GREEN2, GREEN, shade(WHITE, 0.7), shade(GOLD, 0.8)][i % 4]
            d.rectangle((x, y, x + 5, y + 5), shade(c, 0.62))
        d.rectangle((0, 56, W, H), GRASS[1])
        dither(d, 0, W, 55, GRASS[1], STAND)
        d.rectangle((0, 70, W, H), GRASS[0])
        for i in range(40):
            x = (i * 31 - f * 3) % 200
            y = 60 + (i * 13) % 26
            d.line((x, y, x + 1, y - 3), (100, 198, 96) if i % 2 else (40, 124, 60))
        ko = [-74, -60, -40, -16, 0, 10, 16, 20, 22][f]
        bx = 122 if not hit else 126 + [0, 24, 54, 90, 130][f - 4]
        by = 58 if not hit else 57 - [0, 5, 12, 21, 32][f - 4]
        if hit:
            for i in range(12):
                a = i * math.tau / 12 + 0.2
                r0, r1 = 14 + (f - 4) * 9, 26 + (f - 4) * 13
                c = GOLD if i % 2 else WHITE
                for q in range(int(r0), int(r1)):
                    x, y = 108 + q * math.cos(a), 58 + q * math.sin(a) * 0.8
                    d.rectangle((x, y, x + 1, y + 1), c)
            for i in range(6):
                y = by - 14 + i * 6
                d.line((108, y + 8, bx - 14 - i % 3 * 6, y), WHITE)
        s = Sprite()
        q = ko
        s.poly([(q + 6, -10), (q + 34, -10), (q + 62, 40), (q + 38, 54)], GREEN)
        s.poly([(q + 6, -10), (q + 14, -10), (q + 46, 50), (q + 38, 54)], GREEN2)
        s.poly([(q + 46, 12), (q + 50, 18), (q + 26, 32), (q + 22, 25)], WHITE)
        s.poly([(q + 34, 46), (q + 60, 34), (q + 78, 46), (q + 104, 52), (q + 110, 62), (q + 104, 68), (q + 44, 66)], ORANGE)
        s.poly([(q + 38, 60), (q + 110, 62), (q + 104, 68), (q + 44, 66)], (196, 62, 26))
        for i in range(4):
            s.limb((q + 64 + i * 7, 40 + i * 2), (q + 70 + i * 7, 47 + i * 2), 2, WHITE)
        for i in range(5):
            s.box(q + 48 + i * 13, 68, 4, 4, INK)
        s.put(im)
        r = 15
        if f == 4:  # squashed
            s = Sprite()
            s.d.ellipse((bx + 20 - 11, by + 20 - 17, bx + 20 + 13, by + 20 + 17), WHITE)
            s.d.ellipse((bx + 20 - 4, by + 20 - 6, bx + 20 + 5, by + 20 + 6), INK)
            s.box(bx + 6, by - 15, 5, 4, INK), s.box(bx + 6, by + 12, 5, 4, INK)
            s.put(im)
        else:
            ball(im, bx, by, r, 2 + (f if hit else 0))
        yield im


GX, GY, GW, GH = 38, 24, 116, 44


def net(im, at, push):
    """The goal from the front, its net pulled towards `at`."""
    d = ImageDraw.Draw(im)

    def p(x, y):
        dx, dy = at[0] - x, at[1] - y
        k = push * math.exp(-(dx * dx + dy * dy) / 260.0)
        return (round(x + dx * k * 0.6), round(y + dy * k * 0.6))

    c = (176, 200, 204)
    for i in range(GW // 6 + 1):
        x = GX + 4 + i * 6 * (GW - 8) / (GW // 6 * 6)
        pts = [p(x, y) for y in range(GY + 3, GY + GH - 1, 3)]
        d.line(pts, c)
    for y in range(GY + 5, GY + GH - 2, 6):
        d.line([p(x, y) for x in range(GX + 4, GX + GW - 3, 3)], c)


def keeper_front(im, x, y, k):
    """The keeper from the front: 0 on his toes, up to 1 stretched out to the right."""
    s = Sprite()
    if k <= 0:
        s.limb((x - 3, y + 6), (x - 5, y + 14), 3, BLUE), s.limb((x + 3, y + 6), (x + 5, y + 14), 3, BLUE)
        s.box(x - 7, y + 15, 4, 2, GOLD), s.box(x + 4, y + 15, 4, 2, GOLD)
        s.box(x - 5, y + 4, 11, 5, (44, 52, 92))
        s.limb((x - 5, y - 3), (x - 12, y + 1), 3, BLUE2), s.limb((x + 5, y - 3), (x + 12, y + 1), 3, BLUE2)
        s.box(x - 15, y - 1, 4, 4, WHITE), s.box(x + 12, y - 1, 4, 4, WHITE)
        s.box(x - 5, y - 5, 11, 10, BLUE)
        s.box(x - 3, y - 13, 7, 8, SKIN), s.box(x - 4, y - 15, 9, 4, KEEPER["hair"])
        s.box(x - 2, y - 10, 1, 2, INK), s.box(x + 2, y - 10, 1, 2, INK)
        s.box(x - 1, y - 7, 3, 1, (150, 74, 62))
    else:
        dx, dy = math.cos(0.5 * (1 - k)), -math.sin(0.55 * (1 - 0.6 * k))

        def q(n, o=0.0):
            return (x + n * dx - o * dy, y + n * dy + o * dx)

        s.limb(q(-8, 2), q(-17, 6), 3, BLUE), s.limb(q(-8, -1), q(-19, -1), 3, BLUE)
        s.limb(q(-19, -1), q(-21, -3), 3, GOLD), s.limb(q(-17, 6), q(-19, 8), 3, GOLD)
        s.limb(q(-8), q(-5), 8, (44, 52, 92))
        s.limb(q(-4), q(4), 9, BLUE)
        s.limb(q(6, 3), q(15, 2), 3, BLUE2), s.limb(q(6, -3), q(19, -4), 3, BLUE2)
        s.limb(q(19, 1), q(20, 1), 4, WHITE), s.limb(q(22, -5), q(23, -5), 4, WHITE)
        hx, hy = q(10, -1)
        s.box(hx - 3, hy - 4, 8, 8, SKIN), s.box(hx - 4, hy - 6, 9, 3, KEEPER["hair"])
        s.box(hx, hy - 2, 1, 2, INK), s.box(hx + 3, hy - 2, 1, 2, INK), s.box(hx + 1, hy + 1, 2, 2, (122, 34, 52))
    s.put(im)


def saves_nothing():
    """From behind the ball: it bends into the top corner, the keeper is a hand short."""
    corner = (GX + GW - 13, GY + 9)
    for f in range(20):
        t = f / FPS
        im = picture()
        d = ImageDraw.Draw(im)
        won = t > 0.62
        stands(d, 0, 58, 30, t + 5, won, rows=8, step=7)
        d.rectangle((0, 52, W, 60), INK)
        x = 4
        for w_, c in (("BIEDRONIX", GOLD), ("KEBAB FM", (255, 132, 160)), ("FROGS", (108, 240, 150)), ("ROSOMAK", (120, 214, 250)), ("COTAM", WHITE)):
            x = small(d, x + 2, 54, w_, c) + 3
        for i in range(5):
            d.rectangle((0, 61 + i * 6, W, 67 + i * 6), GRASS[i % 2])
        d.rectangle((0, GY + GH, W, GY + GH), WHITE)
        d.line((14, GY + GH + 10, W - 14, GY + GH + 10), WHITE)
        d.line((14, GY + GH + 10, 22, GY + GH), WHITE), d.line((W - 14, GY + GH + 10, W - 22, GY + GH), WHITE)
        push = 0.0
        if won:
            k = t - 0.62
            push = 1.5 * math.exp(-3.2 * k) * (1 if k < 0.12 else abs(math.cos(k * 13)))
        out = (corner[0] + 9, corner[1] - 6)
        net(im, out, push)
        k = min(1.0, t / 0.62)
        spot = (84 + (corner[0] - 84) * k + 14 * math.sin(k * math.pi), 84 + (corner[1] - 84) * k - 12 * math.sin(k * math.pi))
        r = round(9 - 6 * k)
        if won:
            g = t - 0.62
            spot = (corner[0] + 2 - 4 * g, min(GY + GH - 4, corner[1] + 90 * g * g))
            r = 3
        dive = max(0.0, min(1.0, (t - 0.24) / 0.4))
        ky = GY + GH - 18
        if dive <= 0:
            keeper_front(im, 96, ky + (1 if f % 4 < 2 else 0), 0)
        elif t < 0.8:
            keeper_front(im, 94 + 16 * dive, ky - 9 * math.sin(dive * 1.9), dive)
        else:
            keeper_front(im, 110, min(GY + GH - 5, ky - 8 + (t - 0.8) * 90), 1.0)
        s = Sprite()
        s.box(GX, GY, 3, GH + 1, WHITE), s.box(GX + GW - 3, GY, 3, GH + 1, WHITE), s.box(GX, GY, GW, 3, WHITE)
        s.box(GX + 2, GY + 3, 1, GH - 2, GREY), s.box(GX + GW - 1, GY + 3, 1, GH - 2, GREY)
        s.put(im)
        if not won:
            for i in range(1, 6):
                q = max(0.0, k - i * 0.07)
                px, py = 84 + (corner[0] - 84) * q + 14 * math.sin(q * math.pi), 84 + (corner[1] - 84) * q - 12 * math.sin(q * math.pi)
                m = max(1, r - i)
                ImageDraw.Draw(im).rectangle((px - m // 2, py - m // 2, px + m // 2, py + m // 2), WHITE if i % 2 else (214, 240, 206))
        ball(im, *spot, r, f)
        if won and t < 0.78:
            for i in range(8):
                a = i * math.tau / 8
                for q in range(6, 11):
                    ImageDraw.Draw(im).point((corner[0] + q * math.cos(a), corner[1] + q * math.sin(a)), GOLD)
        yield im


def crowd():
    """The stand from close by: scarves, arms, a drum, and the word."""
    for f in range(16):
        t = f / FPS
        im = picture()
        d = ImageDraw.Draw(im)
        d.rectangle((0, 0, W, H), STAND2)
        for i in range(W // 5 + 2):
            for r in range(5):
                fan(d, i * 5 + r % 2 * 2, 4 + r * 7 - int(3 * abs(math.sin(t * 8 + i + r))), i, r, True, 0.5)
        for r in range(2):
            for i in range(9 - r):
                x = 2 + i * 24 + r * 12 - 6
                y = 46 + r * 22 - round(6 * abs(math.sin(t * 8.2 + i * 1.9 + r * 2.4)))
                n = i * 3 + r * 5
                top = [GREEN, WHITE, GREEN, GREEN2, GOLD][n % 5]
                skin = [SKIN, SKIN2, (150, 98, 74)][n % 3]
                hair = [HAIR2, (232, 190, 96), (52, 40, 44), (120, 84, 50)][n % 4]
                s = Sprite()
                s.box(x - 6, y + 6, 13, 30, top)
                sway = round(2 * math.sin(t * 8 + i))
                s.limb((x - 6, y + 8), (x - 10 + sway, y - 7), 3, skin), s.limb((x + 6, y + 8), (x + 10 + sway, y - 7), 3, skin)
                s.box(x - 4, y - 4, 9, 9, skin), s.box(x - 5, y - 6, 11, 4, hair)
                s.box(x - 2, y - 1, 1, 2, INK), s.box(x + 2, y - 1, 1, 2, INK)
                s.box(x - 2, y + 2, 5, 2, (122, 34, 52)), s.box(x - 2, y + 2, 5, 1, WHITE)
                if n % 3 == 0:
                    for q in range(22):
                        s.box(x - 11 + q + sway, y - 11 + round(1.2 * math.sin(q * 0.5)), 1, 4, GREEN if q // 4 % 2 else WHITE)
                elif n % 3 == 1:
                    s.box(x - 6, y + 5, 13, 3, GREEN if top != GREEN else WHITE)
                s.put(im)
        confetti(im, t)
        if f >= 2:
            word(im, 14, 22, "GOOOL!", 5, GOLD if f % 6 < 4 else WHITE, lambda n: -round(4 * abs(math.sin(t * 7 - n * 0.6))) - (6 if f == 2 else 0))
        yield im


def cheers():
    """To the corner on his knees, and the others on top of him. 1:0 on the board."""
    for f in range(34):
        t = f / FPS
        im = picture()
        k = 1 - math.exp(-3.0 * t)
        cam = 40 + 34 * k
        far_view(im, t + 6, cam, 1, True)
        ox = 30 + 62 * k
        d = ImageDraw.Draw(im)
        if t < 0.9:
            for i in range(7):
                x = ox - 14 - i * 6
                d.rectangle((x, TURF + 1 - (f + i) % 3, x + 2, TURF + 2 - (f + i) % 3), (150, 212, 130))
        d.rectangle((max(0, ox - 60 * (1 - k) - 34), TURF + 3, ox - 8, TURF + 4), GRASS[1])
        shadow(im, round(ox), TURF + 3, 14)
        for i, (from_, to, late) in enumerate(((-26, -22, 0.75), (222, 22, 0.95), (236, 44, 1.2))):
            g = max(0.0, min(1.0, (t - late) / 0.6))
            x = from_ + (ox + to - from_) * g
            if g <= 0:
                continue
            side = from_ > 100
            shadow(im, round(x), TURF + 1, 8)
            if g < 1:
                a, b, c, e, up = running(t * 2.6 + i * 0.3)
                man(im, (x, TURF - 12 - up), MATE, 14, a, b, c, e, True, flip=side)
            else:
                up = 8 * abs(math.sin(t * 7.5 + i * 1.3))
                facing(im, round(x), round(TURF - up), MATE if i < 2 else BALD, 24 + 8 * math.sin(t * 9 + i), tuck=up / 8)
        facing(im, round(ox), TURF + 3, OSKAR, 38 + 14 * math.sin(t * 9), kneel=True, oskar=True)
        confetti(im, t + 1.4)
        yield im


def main():
    frames = []
    for shot in (arrives, runs, boot, saves_nothing, crowd, cheers):
        frames += [np.asarray(im.convert("RGB")).repeat(4, 0).repeat(4, 1) for im in shot()]
        print(shot.__name__, len(frames))
    np.savez(sys.argv[1], oskar_goal=np.array(frames))


main()
