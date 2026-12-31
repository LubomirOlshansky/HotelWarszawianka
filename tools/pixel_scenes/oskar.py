"""The late striker's opening, pickup and three endings, drawn point by point with draw.py.

usage: python3 oskar.py FRAMES.npz [SHEETS_DIR]   (then pack.py FRAMES.npz NAME DIR --fps=12, and pack.gd)
"""

import math
import sys
from functools import partial
from pathlib import Path

from PIL import Image, ImageDraw

from draw import *

GRASS = [(66, 164, 76), (54, 146, 68)]
SKY = [(48, 44, 104), (92, 62, 138), (166, 84, 142), (236, 124, 116), (255, 180, 108)]
STAND, STAND2 = (24, 56, 58), (17, 40, 46)

OSKAR = {"top": GREEN, "top2": GREEN2, "shorts": WHITE, "sock": GREEN, "boot": ORANGE, "hair": HAIR, "hair2": HAIR2}
MATE = {"top": GREEN, "top2": GREEN2, "shorts": WHITE, "sock": GREEN, "boot": INK, "hair": (70, 46, 38), "hair2": (46, 30, 28)}
BALD = MATE | {"hair": (232, 190, 96), "hair2": (188, 140, 62)}
FOE = {"top": RED, "top2": RED2, "shorts": INK, "sock": RED, "boot": WHITE, "hair": (52, 40, 44), "hair2": (34, 28, 34)}
KEEPER = {"top": BLUE, "top2": BLUE2, "shorts": (44, 52, 92), "sock": BLUE, "boot": GOLD, "hair": (232, 190, 96), "hair2": (188, 140, 62)}
MINUTES = ("1'", "60'", "90+3'")
MINUTE_GLYPHS = FONT | {
    "3": "110001010001110", "6": "011100110101010",
    "9": "010101011001110", "+": "000010111010000",
}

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


def far_view(im, t, cam, score, joy, minute=""):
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
    d.rectangle((x - 1, 25, x + 49, 42), GREY2)
    d.rectangle((x, 26, x + 48, 41), INK)
    small(d, x + 3, 28, "LEGUMINA", (108, 240, 150))
    small(d, x + 43, 28, str(score), GOLD if joy and int(t * 6) % 2 else WHITE)
    small(d, x + 3, 35, "KISIEL", (255, 132, 160))
    small(d, x + 43, 35, "0", WHITE)
    if minute:
        d.rectangle((x - 1, 42, x + 49, 47), GREY2)
        d.rectangle((x, 41, x + 48, 46), INK)
        for j, ch in enumerate(minute):
            for i, pixel in enumerate(MINUTE_GLYPHS[ch]):
                if pixel == "1":
                    d.point((x + 3 + j * 4 + i % 3, 42 + i // 3), GOLD)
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


# --- the shots ----------------------------------------------------------------------------------

TURF = 80


def arrives(minute):
    """The sofa swings in on the rope; he is off it before the rope is slack."""
    for f in range(26):
        t = f / FPS
        im = picture()
        far_view(im, t, 0, 0, False, minute)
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


def runs(minute):
    """Past one who slides under him and one who is left turning; the camera runs along."""
    n_ = 25
    for f in range(n_):
        t = f / FPS
        im = picture()
        cam = 30 + 118 * t
        far_view(im, t + 2.2, cam, 0, False, minute)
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


def crowd(stoppage):
    """The stand from close by: scarves, arms, a drum, and the word."""
    for f in range(22 if stoppage else 16):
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
                y = 46 + r * 22 - round((10 if stoppage else 6) * abs(math.sin(t * 8.2 + i * 1.9 + r * 2.4)))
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
        if stoppage:  # the end of the match: flags over both aisles
            for x, sign in ((29, 1), (163, -1)):
                s = Sprite()
                y = 15 + round(4 * math.sin(8 * t + sign))
                s.limb((x - sign * 6, 47), (x, y), 1, GREY)
                for j in range(18):
                    s.box(x + j * sign, y + round(2 * math.sin(j * 0.4 - t * 9)), 1, 8, GREEN if j < 9 else WHITE)
                s.put(im)
        confetti(im, t, 90 if stoppage else 54)
        if f >= 2:
            word(im, 14, 22, "GOOOL!", 5, GOLD if f % 6 < 4 else WHITE, lambda n: -round(4 * abs(math.sin(t * 7 - n * 0.6))) - (6 if f == 2 else 0))
        yield im


def cheers(minute, stoppage):
    """To the corner on his knees, and the others on top of him. 1:0 on the board."""
    for f in range(34):
        t = f / FPS
        im = picture()
        k = 1 - math.exp(-3.0 * t)
        cam = 40 + 34 * k
        far_view(im, t + 6, cam, 1, True, minute)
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
        confetti(im, t + 1.4, 78 if stoppage else 54)
        yield im


def halina(im, x, y, look, hands, smile=False, blink=False):
    """The manager in her sideline jacket. Hands are relative to her shoulders."""
    s = Sprite()
    jacket, shade_ = (66, 58, 94), (44, 40, 70)
    hair, hair_light = (53, 33, 43), (97, 54, 53)

    def profile(points):
        return [(x + look * dx, y + dy) for dx, dy in points]

    s.poly([(x - 13, y + 2), (x - 6, y - 4), (x + 8, y - 4), (x + 15, y + 4),
            (x + 12, y + 25), (x + 16, y + 42), (x - 16, y + 42), (x - 12, y + 25)], jacket)
    s.limb((x - 11, y + 9), (x - 10, y + 26), 3, shade_)
    s.limb((x - 10, y + 26), (x - 13, y + 41), 3, shade_)
    s.box(x - 4, y - 12, 8, 10, SKIN2)
    s.poly([(x - 9, y - 3), (x - 3, y - 5), (x + 1, y + 3), (x - 7, y + 1)], GREEN2)
    s.poly([(x + 3, y - 5), (x + 9, y - 3), (x + 8, y + 1), (x + 1, y + 3)], GREEN2)
    s.limb((x + 1, y + 4), (x + 1, y + 39), 1, GREY2)
    s.limb((x - 6, y - 1), (x + 1, y + 13), 1, GREY)
    s.limb((x + 6, y - 1), (x + 1, y + 13), 1, GREY)
    s.box(x - 1, y + 13, 6, 3, GOLD)  # whistle
    s.box(x + 2, y + 13, 2, 1, INK)
    for sign, (dx, dy) in zip((-1, 1), hands):
        shoulder = (x + sign * 12, y + 4)
        elbow = (x + sign * 18, y + 13)
        s.limb(shoulder, elbow, 6, shade_)
        s.limb(elbow, (x + dx, y + dy), 5, jacket)
        s.box(x + dx - 2, y + dy - 2, 5, 5, SKIN)
    # The tied hair sits clear of the shoulder and reaches below it.
    s.poly(profile([(-8, -23), (-16, -21), (-20, -14), (-20, -4), (-25, 13),
                    (-20, 12), (-14, 5), (-12, -9), (-8, -15)]), hair)
    s.limb(*profile([(-15, -19), (-18, -5)]), 2, hair_light)
    s.limb(*profile([(-10, -22), (-9, -17)]), 2, GREEN)
    s.poly(profile([(-8, -24), (4, -25), (8, -22), (9, -17), (12, -14),
                    (9, -12), (8, -8), (4, -6), (-3, -7), (-8, -13)]), SKIN)
    s.poly(profile([(-10, -16), (-11, -23), (-7, -28), (4, -28), (9, -24),
                    (7, -21), (2, -23), (-3, -19), (-6, -13)]), hair)
    s.limb(*profile([(-7, -25), (3, -26)]), 2, hair_light)
    s.limb(*profile([(4, -18), (7, -18)]), 1, hair)
    if not blink:
        s.limb(*profile([(6, -17), (6, -16)]), 1, INK)
    s.limb(*profile([(5, -10 + int(smile)), (8, -10)]), 1, HAIR2)
    s.box(x - look * 4, y - 12, 2, 2, GOLD)
    s.put(im)


def warmup():
    """0–2 s. Halina turns toward the conspicuously empty station in the warm-up line."""
    for f in range(24):
        t = f / FPS
        im = picture()
        far_view(im, t, 0, 0, False)
        d = ImageDraw.Draw(im)
        # The line of cones leaves a whole station of open grass here.
        for x in (56, 71, 86, 110, 134, 149, 164):
            d.polygon([(x - 4, 64), (x - 2, 59), (x + 2, 59), (x + 4, 64)], ORANGE)
        d.line([(100, 62), (100, 66), (105, 66)], WHITE)
        d.line([(115, 66), (120, 66), (120, 62)], WHITE)
        for i, x in enumerate((56, 71, 86, 134, 149, 164)):
            step = math.sin(t * 8.5 + i * 0.37)
            shadow(im, x, 66, 6)
            a, b = round(60 * max(0, step)), round(60 * max(0, -step))
            man(im, (x - 1, 54 - abs(step)), MATE if i % 2 else BALD, 1,
                (a, -a // 3), (b, -b // 3), (b - 21, 40), (a - 21, 58))
        reach = min(1.0, max(0.0, (f - 8) / 6))
        halina(im, 32, 72, -1 if f < 5 else 1, ((-15, 23), (19 + round(14 * reach), 14 - round(12 * reach))),
               blink=f in (5, 17))
        yield im


def stadium_clock():
    """2–3.42 s. A close cut to the stadium clock as its second hand reaches twelve."""
    for f in range(17):
        im = picture()
        far_view(im, 2 + f / FPS, 40, 0, False)
        d = ImageDraw.Draw(im)
        d.rectangle((41, 0, 151, 66), STAND2)
        d.rectangle((43, 0, 149, 64), (66, 58, 94))
        d.rectangle((43, 63, 149, 64), GREY2)
        center = (96, 34)
        d.ellipse((66, 4, 126, 64), STAND2)
        d.ellipse((69, 7, 123, 61), WHITE)
        for j in range(12):
            a = j * math.tau / 12
            d.line([turn(center, math.degrees(a), r) for r in (22, 25)], GREY2, 2 if j % 3 == 0 else 1)
        d.line([center, turn(center, 67, 13)], STAND2, 3)
        d.line([center, turn(center, 175, 20)], STAND2, 2)
        d.line([center, turn(center, 150 + 6 * (f // 3), 21)], RED, 2)
        d.rectangle((95, 33, 97, 35), STAND2)
        yield im


def bench():
    """At the touchline, the orange-haired substitute gets the signal and rises from the dugout."""
    for f in range(20):
        t = f / FPS
        im = picture()
        far_view(im, t, 0, 0, False, MINUTES[1])
        d = ImageDraw.Draw(im)
        d.polygon([(17, 75), (17, 46), (29, 36), (94, 36), (106, 46), (106, 75)], STAND2)
        d.polygon([(21, 73), (21, 48), (31, 40), (91, 40), (102, 48), (102, 73)], (112, 158, 196))
        d.rectangle((24, 64, 100, 67), WHITE)
        d.rectangle((25, 68, 99, 70), GREY2)
        for x in (36, 56):
            man(im, (x, 63), BALD if x == 36 else MATE, -7, (83, 0), (69, 1), (20, 76), (31, 80))
        if f < 8:
            man(im, (78, 63), OSKAR, 4 + f, (82, 2), (72, 0), (33, 78), (17, 76), band=True)
        elif f < 12:
            man(im, (78 + (f - 8) * 2, 63 - (f - 8)), OSKAR, 24, (27, 22), (-8, -21), (34, 78), (-25, -40), band=True)
        else:
            a, b, c, e, up = running((t - 1) * 2.7)
            man(im, (85 + (f - 12) * 12, 63 - up), OSKAR, 17, a, b, c, e, band=True)
        signal = min(1.0, f / 5)
        halina(im, 137, 64, -1 if f < 9 else 1, ((-17, 22), (19 + round(17 * signal), 18 - round(18 * signal))))
        yield im


def relief(entry):
    """Halina sees it go in. A nod, a breath of relief, or both hands up in stoppage time."""
    for f in range(14):
        t = f / FPS
        im = picture()
        far_view(im, t + 6, 18, 1, True, MINUTES[entry])
        k = min(1.0, f / 6)
        if entry == 2:
            hands = ((-26, 18 - round(34 * k)), (26, 18 - round(34 * k)))
            y = 56 - round(4 * abs(math.sin(t * 8)))
        elif entry == 1:
            hands = ((-13, 18), (6 + round(6 * k), -3 + round(12 * k)))
            y = 54 + round(4 * k)
        else:
            hands = ((-19, 22), (15, 5 + round(15 * k)))
            y = 55 + round(3 * math.sin(math.pi * k))
        halina(im, 84, y, 1, hands, smile=f > 5, blink=f in (3, 4))
        yield im


# --- THE WJU's roof -----------------------------------------------------------------------------

NEAR, FAR = (58, 40, 92), (104, 66, 132)
DECK = [(214, 196, 206), (190, 170, 190)]
DANCERS = [
    {"top": PINK, "top2": (196, 62, 122), "shorts": (62, 58, 104), "sock": SKIN, "boot": WHITE, "hair": (52, 40, 44), "hair2": (34, 28, 34)},
    {"top": GOLD, "top2": (214, 146, 40), "shorts": (44, 52, 92), "sock": (44, 52, 92), "boot": WHITE, "hair": (120, 84, 50), "hair2": (90, 60, 40)},
    {"top": BLUE, "top2": BLUE2, "shorts": WHITE, "sock": SKIN, "boot": RED, "hair": (232, 190, 96), "hair2": (188, 140, 62)},
    {"top": (150, 104, 226), "top2": (104, 66, 176), "shorts": INK, "sock": (44, 46, 70), "boot": GOLD, "hair": (70, 46, 38), "hair2": (46, 30, 28)},
]


def windows(d, x0, y0, x1, y1, seed, c=GOLD):
    for y in range(int(y0), int(y1), 3):
        for x in range(int(x0), int(x1) + 1, 2):
            if (x - int(x0) + y * 7 + seed * 5) * 2654435 % 11 < 4:
                d.point((x, y), c)


def palace(d, x, y, c, k=1.0):
    """The Palace of Culture standing on row `y`: the foot with its corner towers, the steps, the clock, the spire."""

    def b(w, top, low):
        d.rectangle((x - w * k, y - top * k, x + w * k, y - low * k), c)

    b(17, 10, -40), b(12, 14, 8), b(6, 32, 10), b(4, 38, 30), b(2, 43, 36), b(1, 47, 40)
    d.line((x, y - 60 * k, x, y - 44 * k), c)
    for q in (-16, -11, 11, 16):
        d.rectangle((x + q * k - 1, y - 16 * k, x + q * k + 1, y - 8 * k), c)
        d.point((x + q * k, y - 16 * k - 1), c)
    for q in (-5, 5):
        d.rectangle((x + q * k - 0.5, y - 35 * k, x + q * k + 0.5, y - 30 * k), c)
    windows(d, x - 5 * k + 1, y - 27 * k, x + 5 * k - 1, y - 11 * k, 3)
    windows(d, x - 15 * k, y - 8 * k, x + 15 * k, y, 5)
    r = 2 * k
    d.ellipse((x - r, y - 35 * k - r + 1, x + r, y - 35 * k + r + 1), (255, 240, 184))


def skyline(im, cam, low):
    """The centre at dusk, its streets on row `low`: Varso, the Palace, Złota 44, the Marriott, the Spire."""
    d = ImageDraw.Draw(im)
    step = max(4, low // 5)
    for i in range(6):
        c = SKY[min(i, 4)]
        d.rectangle((0, i * step, W, H), c)
        if i and i < 5:
            dither(d, 0, W, i * step - 1, SKY[i - 1], c)
    d.ellipse((150 - cam * 0.05 - 8, low - 25, 150 - cam * 0.05 + 8, low - 9), (255, 226, 150))
    for i in range(4):  # clouds
        x = (i * 71 + 20 - cam * 0.2) % 250 - 40
        y = low - 44 + i * 23 % 34
        for q, w in ((0, 14), (2, 26), (4, 18)):
            d.rectangle((x + (26 - w) // 2, y + q, x + (26 + w) // 2, y + q + 1), (250, 176, 170) if q < 4 else (206, 112, 156))
    for i in range(-1, 26):  # the far blocks
        x = i * 11 - int(cam * 0.25) % 11
        h = 5 + (i + int(cam * 0.25) // 11) * 7919 % 13
        d.rectangle((x, low - h, x + 9, H), FAR)
    x = 26 - cam * 0.5  # Warsaw Spire: two horns of glass
    d.polygon([(x - 6, low), (x - 5, low - 30), (x - 6, low - 40), (x - 1, low - 36), (x + 4, low - 42), (x + 5, low - 28), (x + 6, low), (x + 6, H), (x - 6, H)], NEAR)
    windows(d, x - 4, low - 32, x + 4, low, 1, BLUE)
    x = 62 - cam * 0.5  # Varso: the slanted head and the mast
    d.polygon([(x - 5, low - 42), (x + 5, low - 48), (x + 5, H), (x - 5, H)], NEAR)
    d.line((x + 3, low - 62, x + 3, low - 46), NEAR)
    windows(d, x - 4, low - 40, x + 4, low, 2)
    palace(d, round(108 - cam * 0.5), low, NEAR, 0.95)
    x = 146 - cam * 0.5  # Złota 44: the sail
    d.polygon([(x - 7, H), (x - 7, low - 26), (x - 3, low - 37), (x + 3, low - 41), (x + 5, low - 30), (x + 6, H)], NEAR)
    windows(d, x - 5, low - 30, x + 4, low, 4)
    x = 178 - cam * 0.5  # the Marriott
    d.rectangle((x - 7, low - 31, x + 7, H), NEAR)
    d.rectangle((x - 5, low - 29, x + 5, low - 27), RED)
    windows(d, x - 5, low - 25, x + 5, low, 6)
    x = 222 - cam * 0.5
    d.polygon([(x - 8, H), (x - 8, low - 24), (x + 8, low - 34), (x + 8, H)], NEAR)
    windows(d, x - 6, low - 22, x + 6, low, 7, BLUE)
    x = 262 - cam * 0.5
    d.rectangle((x - 9, low - 20, x + 9, H), NEAR)
    windows(d, x - 7, low - 18, x + 7, low, 8)


def helicopter(im, x, y, f, tip=0.0):
    """Ours: red, facing right; `tip` leans its nose down."""
    x, y = round(x), round(y)
    s = Sprite()

    def b(dx, dy, w, h, c):
        for i in range(w):
            s.box(x + dx + i, y + dy + round(tip * (dx + i)), 1, h, c)

    b(-32, -5, 22, 3, RED), b(-32, -3, 22, 1, RED2)
    b(-35, -11, 4, 8, RED), b(-36, -12, 3, 3, WHITE)
    b(-14, -8, 24, 12, RED), b(-12, -9, 20, 1, RED), b(10, -6, 4, 9, RED), b(14, -3, 2, 5, RED)
    b(-14, 1, 28, 3, RED2)
    b(2, -7, 10, 6, (150, 226, 244)), b(11, -5, 3, 4, (150, 226, 244)), b(3, -7, 3, 2, WHITE), b(6, -7, 1, 6, RED)
    b(-9, -6, 7, 5, (62, 74, 110)), b(-13, 0, 24, 1, WHITE)
    b(-9, 4, 1, 3, GREY2), b(6, 4, 1, 3, GREY2), b(-13, 7, 27, 1, GREY)
    b(-3, -12, 3, 4, GREY2)
    s.put(im)
    r = Sprite()
    w = [28, 12, 22, 6][f % 4]
    for q in (-1, 1):
        r.limb((x - 2, y - 13 - tip * 2), (x - 2 + q * w, y - 13 + tip * q * w), 1, WHITE if f % 2 else GREY)
    r.put(im)
    d = ImageDraw.Draw(im)
    a = f * 1.3
    d.line((x - 34 - 4 * math.cos(a), y - 11 - 4 * math.sin(a), x - 34 + 4 * math.cos(a), y - 11 + 4 * math.sin(a)), WHITE)
    if f % 6 < 3:
        d.rectangle((x - 35, y - 14, x - 34, y - 13), (255, 90, 90))


def rope(im, top, hook):
    s = Sprite()
    s.limb(top, hook, 1, (150, 236, 150))
    s.box(hook[0] - 1, hook[1] - 4, 3, 4, GOLD), s.box(hook[0], hook[1], 1, 2, WHITE)
    s.put(im)


def straps(im, x, y, ring, tilt=0.0):
    s = Sprite()
    for q in (-17, 17):
        s.limb((x + q, y - 9 + tilt * q), ring, 1, ORANGE)
    s.box(ring[0] - 1, ring[1] - 1, 3, 3, GREY)
    s.put(im)


def deck(im, y, t):
    """The round terrace, its glass edge on row `y`: palms, lamps on a string, the DJ under the club's sign."""
    d = ImageDraw.Draw(im)
    d.rectangle((0, y, W, H + 60), DECK[0])
    for i in range(4):
        d.rectangle((0, y + 9 + i * i * 3 + i * 3, W, y + 10 + i * i * 3 + i * 3), DECK[1])
    for i in range(-6, 14):
        d.line((96 + (i * 24 - 84) * 0.8, y + 4, 96 + (i * 24 - 84) * 1.7, y + 40), DECK[1])
    d.rectangle((0, y - 7, W, y + 3), (112, 158, 196))
    for x in range(0, W, 16):
        d.line((x, y - 7, x, y + 3), (178, 214, 232)), d.point([(x + 5, y - 4), (x + 6, y - 5), (x + 7, y - 6)], WHITE)
    d.rectangle((0, y - 8, W, y - 8), WHITE), d.rectangle((0, y + 3, W, y + 4), (96, 78, 116))
    for x in (13, 185):  # palms in pots
        s = Sprite()
        s.limb((x, y + 6), (x + 2, y - 15), 3, (138, 92, 62))
        for q in range(7):
            a = -2.9 + q * 0.45 + 0.09 * math.sin(t * 5 + q)
            e = (x + 2 + 13 * math.cos(a), y - 17 + 8 * math.sin(a))
            s.limb((x + 2, y - 17), e, 2, GREEN if q % 2 else GREEN2)
            s.limb(e, (e[0] + 3 * math.cos(a), e[1] + 5), 2, GREEN2 if q % 2 else GREEN)
        s.box(x - 5, y + 5, 11, 8, WHITE), s.box(x - 5, y + 11, 11, 2, GREY)
        s.put(im)
    for i in range(24):  # the lamps
        x = i * 8 + 4
        yy = y - 22 + round(5 * math.sin((x % 64) / 64 * math.pi))
        d.point([(x + q, yy - 1) for q in range(-3, 5)], (70, 50, 96))
        c = [GOLD, PINK, (120, 230, 240)][i % 3]
        on = (int(t * 4) + i) % 3 > 0
        d.rectangle((x, yy, x + 1, yy + 1), c if on else shade(c, 0.6))


def dj(im, x, y, t):
    kit = DANCERS[3] | {"hair": INK, "hair2": INK}
    nod = round(1.4 * abs(math.sin(t * 7)))
    facing(im, x, y + nod, kit, 70)
    s = Sprite()
    s.box(x - 19, y - 9, 39, 14, (38, 32, 62)), s.box(x - 19, y - 10, 39, 1, (120, 230, 240))
    for q in (-12, 12):
        s.box(x + q - 4, y - 12, 9, 2, INK), s.box(x + q - 2 + int(t * 8) % 3, y - 12, 2, 1, WHITE)
    for q in (-29, 25):
        s.box(x + q, y - 17, 7, 22, (38, 32, 62)), s.box(x + q + 1, y - 7 - nod // 2, 5, 5 + nod, GREY2), s.box(x + q + 2, y - 14, 3, 3, GREY2)
    s.put(im)
    small(ImageDraw.Draw(im), x - 13, y - 5, "THE WJU", PINK if int(t * 5) % 4 else WHITE)


def party(im, y, t, wind):
    """The guests behind the sofa, dancing; `wind`: the helicopter is over them."""
    for i, (x, dy) in enumerate(((33, 13), (100, 11), (111, 31), (177, 28))):
        up = 3 * abs(math.sin(t * 7 + i * 1.4))
        sway = round(2 * math.sin(t * 7 + i) + wind)
        shadow(im, x, round(y + dy), 7, DECK[1])
        facing(im, x + sway, round(y + dy - up), DANCERS[i], 54 + 24 * math.sin(t * 7 + i * 2), tuck=up / 9)


def lounge_close(im, t, gaze):
    """Oskar reclines on the terrace with the armrest clear on the right."""
    skyline(im, -18, 43)
    deck(im, 44, t)
    dj(im, 154, 48, t)
    shadow(im, 94, 78, 76, DECK[1])
    s = Sprite()
    s.poly([(25, 68), (32, 53), (42, 44), (144, 44), (159, 51), (167, 66), (164, 74), (28, 74)], WHITE)
    s.box(27, 70, 137, 5, GREY)
    for x in (33, 152):
        s.box(x, 75, 6, 3, GOLD)
    for x in (81, 119):
        s.box(x, 46, 1, 15, GREY)
    s.poly([(37, 56), (69, 44), (80, 57), (64, 67), (39, 65)], (134, 82, 196))
    s.put(im)

    s = Sprite()
    s.limb((98, 66), (120, 60), 8, SKIN2)
    s.limb((120, 60), (145, 63), 6, GREEN2)
    s.limb((101, 65), (122, 65), 7, SKIN)
    s.limb((122, 65), (147, 68), 5, GREEN)
    s.box(144, 63, 9, 7, ORANGE)
    s.poly([(92, 57), (105, 57), (112, 66), (103, 69), (91, 67)], WHITE)
    s.poly([(66, 48), (79, 46), (94, 54), (102, 57), (95, 67), (77, 63), (63, 55)], GREEN)
    s.limb((66, 56), (96, 65), 3, GREEN2)
    y = 24 - round(2 * gaze)
    s.box(61, y + 22, 12, 11, SKIN2)
    s.poly([(47, y + 5), (53, y), (71, y + 1), (77, y + 7), (77, y + 20),
            (70, y + 26), (55, y + 23), (48, y + 16)], SKIN)
    s.poly([(45, y + 15), (43, y + 6), (47, y + 1), (52, y - 2), (65, y - 3),
            (75, y), (77, y + 5), (48, y + 10), (50, y + 18)], HAIR2)
    s.limb((48, y + 4), (69, y), 4, HAIR)
    s.limb((48, y + 9), (76, y + 6), 2, WHITE)
    s.box(53, y + 11, 10, 7, GOLD)
    s.box(66, y + 11, 10, 7, GOLD)
    s.box(63, y + 12, 3, 2, ORANGE)
    for x in (55, 68):
        s.box(x, y + 12, 6, 4, WHITE)
        s.box(x + round(3 * gaze), y + 12, 2, 4, INK)
    s.box(69, y + 21, 5, 1, HAIR2)
    s.put(im)

    s = Sprite()
    for x in (22, 140):
        s.poly([(x, 72), (x, 60), (x + 5, 55), (x + 23, 55), (x + 28, 60), (x + 28, 72)], WHITE)
        s.box(x + 2, 68, 25, 5, GREY)
    s.put(im)


def checks_watch():
    """3.42–5.17 s. Oskar raises the watch into view and his eyes follow the dial."""
    for f in range(21):
        im = picture()
        up = min(1.0, max(0.0, (f - 3) / 7))
        up = up * up * (3 - 2 * up)
        lounge_close(im, f / FPS, up)
        wx, wy = 118 - round(8 * up), 62 - round(29 * up)
        s = Sprite()
        s.limb((77, 52), (94, 64), 8, GREEN)
        s.limb((94, 64), (wx, wy), 6, SKIN)
        s.limb((wx, wy), (wx + 5, wy - 6), 7, SKIN)
        s.limb((wx - 6, wy + 4), (wx + 5, wy + 5), 6, HAIR2)
        s.poly([(wx - 7, wy - 5), (wx - 3, wy - 8), (wx + 4, wy - 8), (wx + 8, wy - 4),
                (wx + 8, wy + 4), (wx + 4, wy + 8), (wx - 3, wy + 8), (wx - 7, wy + 5)], GOLD)
        s.box(wx - 4, wy - 5, 10, 11, WHITE)
        s.limb((wx, wy - 3), (wx, wy), 1, INK)
        s.limb((wx, wy), (wx + 3, wy + 2), 1, INK)
        s.put(im)
        if 10 <= f < 14:
            d = ImageDraw.Draw(im)
            d.line((wx + 10, wy - 8, wx + 13, wy - 11), GOLD)
            d.line((wx + 12, wy - 4, wx + 16, wy - 5), WHITE)
        yield im


def sofa_thought(im, f):
    """The request, pictured as a red helicopter with the same white sofa on its sling."""
    s = Sprite()
    lilac = (214, 210, 237)
    for x, y, rx, ry in ((151, 24, 33, 19), (128, 22, 12, 13), (171, 23, 14, 12),
                          (146, 14, 21, 10), (158, 33, 21, 11), (114, 39, 5, 4), (103, 43, 3, 3)):
        s.d.ellipse((x - rx + 20, y - ry + 20, x + rx + 20, y + ry + 20), lilac)
    s.put(im)
    s = Sprite()
    s.box(129, 15, 19, 3, RED2)
    s.box(127, 12, 4, 7, RED)
    s.poly([(143, 12), (162, 12), (168, 17), (168, 22), (145, 22)], RED)
    s.poly([(157, 13), (162, 13), (166, 17), (157, 17)], BLUE)
    s.box(150, 10, 2, 3, GREY2)
    r = (15, 10, 6)[f % 3]
    s.box(151 - r, 8, r * 2 + 1, 1, GREY2)
    s.box(146, 24, 20, 1, GREY2)
    s.limb((154, 24), (154, 30), 1, GREEN2)
    for x in (143, 165):
        s.limb((154, 30), (x, 35), 1, ORANGE)
    s.box(143, 34, 23, 6, WHITE)
    for x in (139, 165):
        s.box(x, 36, 5, 6, WHITE)
    s.box(141, 40, 28, 2, GREY)
    s.put(im)


def pats_sofa():
    """5.17–7 s. Two open-palm pats, a long downward point, and a picture of the plan."""
    for f in range(22):
        im = picture()
        lounge_close(im, 1.75 + f / FPS, 1.0)
        # Two clear contacts on the white armrest, then a held index finger.
        pointing = f >= 10
        hy = 38 + [0, 4, 10, 17, 10, 2, 8, 17, 10, 3][f] if not pointing else 44 + min(f - 10, 2)
        if pointing:
            sofa_thought(im, f)
        s = Sprite()
        s.limb((78, 50), (106, 51), 8, GREEN)
        s.limb((106, 51), (143, hy + 2), 6, SKIN)
        s.box(135, hy, 4, 5, GOLD)
        s.box(141, hy, 11, 5, SKIN)
        if pointing:
            s.box(151, hy + 3, 4, 10, SKIN)
            s.box(145, hy + 4, 5, 3, SKIN2)
        else:
            s.box(150, hy + 1, 10, 3, SKIN)
        s.put(im)
        if f in (3, 7):
            d = ImageDraw.Draw(im)
            d.line((163, 54, 168, 50), GOLD)
            d.line((165, 57, 170, 56), WHITE)
        yield im


def comes():
    """The party, and over it our helicopter with the hook."""
    for f in range(30):
        t = f / FPS
        im = picture()
        skyline(im, 0, 46)
        deck(im, 48, t)
        dj(im, 143, 62, t)
        k = min(1.0, t / 1.7)
        k = 1 - (1 - k) ** 2
        blow = 3 * max(0.0, k - 0.6)
        party(im, 48, t, blow)
        shadow(im, 68, 81, 20, DECK[1])
        ring = (68, 47)
        straps(im, 68, 80, ring)
        sofa(im, 68, 80, 0, True)
        x, y = -50 + 122 * k, 2 + 13 * k + math.sin(t * 6)
        helicopter(im, x, y, f, 0.16 * (1 - k))
        sw = math.sin(t * 5) * 9 * (1 - 0.8 * k)
        rope(im, (x - 2, y + 9), (x - 2 - 26 * (1 - k) + sw, 24 + 16 * k))
        if k > 0.6:
            confetti(im, t * 1.6, 26)
        yield im


def hooks():
    """The hook and the ring, huge."""
    for f in range(12):
        im = picture()
        d = ImageDraw.Draw(im)
        for i, c in enumerate(SKY):
            d.rectangle((0, i * 18, W, H), shade(c, 0.72))
            if i:
                dither(d, 0, W, i * 18 - 1, shade(SKY[i - 1], 0.72), shade(c, 0.72))
        for i in range(14):  # the party's lamps, out of focus
            x, y, r = (i * 47 + 9) % 200, 12 + (i * 29) % 70, 4 + i % 3
            c = shade([GOLD, PINK, (120, 230, 240), GREEN][i % 4], 0.62)
            d.ellipse((x - r, y - r, x + r, y + r), c)
        hit = f >= 5
        jolt = [0, 0, 0, 0, 0, 3, -2, 1, 0, 0, -3, -8][f]
        cx, cy = 96, 58 + jolt
        s = Sprite()
        for q in (-1, 1):
            s.limb((cx + q * 6, cy + 12), (cx + q * 74, cy + 62), 9, ORANGE)
            s.limb((cx + q * 6, cy + 15), (cx + q * 74, cy + 65), 2, (196, 62, 26))
        s.put(im)
        s = Sprite()
        s.d.ellipse((cx + 20 - 16, cy + 20 - 13, cx + 20 + 16, cy + 20 + 17), GREY)
        s.d.ellipse((cx + 20 - 14, cy + 20 - 11, cx + 20 + 14, cy + 20 + 12), WHITE)
        s.d.ellipse((cx + 20 - 10, cy + 20 - 8, cx + 20 + 10, cy + 20 + 10), CLEAR)
        s.put(im)
        go = [1.0, 0.74, 0.5, 0.28, 0.1, 0, 0, 0, 0, 0, 0, 0][f]
        hx, hy = cx + 86 * go, cy - 14 - 34 * go
        s = Sprite()
        s.limb((hx, hy - 26), (hx + 20 * go, -20), 5, (150, 236, 150)), s.limb((hx - 1, hy - 26), (hx + 20 * go - 1, -20), 1, WHITE)
        s.box(hx - 12, hy - 28, 24, 18, GOLD), s.box(hx - 12, hy - 14, 24, 4, (214, 146, 40)), s.box(hx - 9, hy - 25, 6, 3, WHITE)
        for i in range(4):
            s.box(hx - 8 + i * 5, hy - 20, 3, 4, INK)
        pts = [(0, -10), (0, -2), (9, 3), (11, 11), (6, 19), (-3, 21), (-10, 16), (-11, 9)]
        for a, b in zip(pts, pts[1:]):
            s.limb((hx + a[0], hy + a[1]), (hx + b[0], hy + b[1]), 6, GREY)
        for a, b in zip(pts, pts[1:]):
            s.limb((hx + a[0] - 1, hy + a[1] - 1), (hx + b[0] - 1, hy + b[1] - 1), 2, WHITE)
        s.put(im)
        if hit:  # the ring's near side goes over the hook
            s = Sprite()
            s.d.arc((cx + 20 - 16, cy + 20 - 13, cx + 20 + 16, cy + 20 + 17), 20, 100, GREY, 5)
            s.put(im)
        if 5 <= f <= 8:
            for i in range(10):
                a = i * math.tau / 10 + 0.3
                for q in range(20 + (f - 5) * 8, 30 + (f - 5) * 10):
                    x, y = cx + q * math.cos(a), cy + 6 + q * math.sin(a) * 0.8
                    d.rectangle((x, y, x + 1, y + 1), GOLD if i % 2 else WHITE)
        yield im


def sips():
    """Oskar from close by: a long sip, a jerk, and his glasses and the smoothie go up without him."""
    for f in range(22):
        t = f / FPS
        im = picture()
        d = ImageDraw.Draw(im)
        up = max(0, f - 12)
        jolt = [0, 9, 5, -2, 1, 0, 0, 0, 0, 0][up] if f >= 12 else 0
        d.rectangle((0, 0, W, H), WHITE)
        for x in (24, 72, 120, 168):
            d.rectangle((x, 0, x, H), GREY), d.rectangle((x - 25, 30 + jolt, x - 23, 32 + jolt), GOLD)
        s = Sprite()
        s.box(20, 14 + jolt, 74, 90, (134, 82, 196)), s.box(20, 14 + jolt, 5, 90, (104, 58, 160)), s.box(26, 18 + jolt, 60, 2, (166, 118, 220))
        s.put(im)
        y = 20 + jolt + (1 if f % 8 < 4 and f < 12 else 0)
        s = Sprite()
        s.box(48, y + 56, 72, 40, GREEN), s.box(48, y + 56, 14, 40, GREEN2), s.poly([(72, y + 56), (98, y + 56), (85, y + 66)], WHITE)
        s.box(72, y + 46, 24, 14, SKIN2)
        s.box(56, y, 54, 50, SKIN), s.box(56, y + 40, 54, 10, SKIN2), s.box(60, y + 38, 46, 6, SKIN)
        s.box(50, y + 18, 7, 14, SKIN2), s.box(109, y + 18, 7, 14, SKIN2)
        for i in range(34):  # the curls
            a = math.pi * (1.02 + 0.96 * (i % 17) / 16)
            q = 1.0 if i < 17 else 0.78
            cx, cy = 83 + 32 * q * math.cos(a), y + 6 + 17 * q * math.sin(a)
            s.box(cx - 5, cy - 5, 10, 10, HAIR if (i * 5) % 3 else HAIR2)
        for q in range(4):
            s.box(47, y + 2 + q * 7, 9, 8, HAIR2 if q % 2 else HAIR), s.box(110, y + 2 + q * 7, 9, 8, HAIR if q % 2 else HAIR2)
        s.box(55, y + 5, 56, 6, WHITE), s.box(55, y + 9, 56, 2, GREY)
        wide = f >= 13
        g = y + 16 - ([0, 14, 22, 24, 20, 14, 12, 12, 12, 12][up] if f >= 12 else 0)
        if wide:
            for x in (66, 88):
                s.box(x, y + 17, 12, 12, WHITE), s.box(x + 4, y + 20 + (2 if f > 17 else 0), 5, 6, INK), s.box(x + 1, y + 13, 11, 2, HAIR2)
        for x in (62, 86):
            s.box(x, g, 20, 13, ORANGE), s.box(x + 1, g + 1, 18, 11, GOLD)
            q = (f * 2 + x) % 26
            s.poly([(x + 2 + q % 12, g + 1), (x + 6 + q % 12, g + 1), (x + 2 + q % 12, g + 11), (x + 1, g + 11)], WHITE)
        s.box(82, g + 3, 4, 3, ORANGE)
        s.box(80, y + 28, 8, 6, SKIN2)
        if wide:
            s.box(78, y + 37, 13, 10, (122, 34, 52)), s.box(80, y + 37, 9, 2, WHITE)
        else:
            s.box(80, y + 40, 9, 4, (150, 74, 62)), s.box(83, y + 41, 3, 2, (96, 30, 44))
            suck = 2 if f % 4 < 2 else 0
            s.box(62, y + 34, 5 - suck, 6, SKIN2), s.box(100 + suck, y + 34, 5 - suck, 6, SKIN2)
        s.put(im)
        # The cup: at his lips, then flying.
        cup = y + 44 - ([0, 6, 12, 14, 12, 8, 4, 2, 0, 0][up] if f >= 12 else 0)
        s = Sprite()
        cx = 98 if not wide else 122
        s.limb((cx + 4, cup + 2), (86 if not wide else cx + 8, cup - 3 if not wide else cup - 16), 3, RED)
        s.poly([(cx - 6, cup + 6), (cx + 18, cup + 6), (cx + 14, cup + 44), (cx - 2, cup + 44)], PINK)
        s.poly([(cx - 6, cup + 6), (cx, cup + 6), (cx + 2, cup + 44), (cx - 2, cup + 44)], (255, 164, 204))
        s.box(cx - 8, cup + 2, 28, 5, WHITE)
        s.box(cx - 8, cup + 18, 12, 5, SKIN), s.box(cx - 8, cup + 25, 12, 5, SKIN), s.box(cx - 7, cup + 32, 11, 5, SKIN)
        s.put(im)
        if wide:
            for i in range(12):
                k = (f - 12) / FPS
                x = cx + 6 + (i - 5) * 60 * k * 0.5
                yy = cup - 4 - (120 + i % 4 * 30) * k + 260 * k * k
                s = Sprite()
                s.box(x, yy, 3 + i % 2, 3 + i % 3, PINK if i % 3 else (255, 164, 204))
                s.put(im)
        yield im


def ending(entry):
    minute = MINUTES[entry]
    stoppage = entry == 2
    shots = [partial(arrives, minute)]
    if entry == 1:
        shots.append(bench)
    return shots + [
        partial(runs, minute), boot, saves_nothing, partial(relief, entry),
        partial(crowd, stoppage), partial(cheers, minute, stoppage),
    ]


def contact_sheets(folder, films):
    folder.mkdir(parents=True, exist_ok=True)
    for name, shots in films.items():
        stills = []
        start = 0
        for shot in shots:
            frames = list(shot())
            draw = shot.func if isinstance(shot, partial) else shot
            label = draw.__name__.replace("_", " ")
            if draw is pats_sofa:
                stills.append((start + 3, "pats the armrest", frames[3]))
            frame = min(len(frames) - 1, round(len(frames) * 0.65))
            stills.append((start + frame, label, frames[frame]))
            start += len(frames)
        columns = min(3, len(stills))
        rows = math.ceil(len(stills) / columns)
        width, height = 2 * W + 12, 2 * H + 30
        sheet = Image.new("RGB", (columns * width + 12, rows * height + 12), INK)
        d = ImageDraw.Draw(sheet)
        for i, (frame, label, picture) in enumerate(stills):
            still = picture.convert("RGB").resize((2 * W, 2 * H), Image.Resampling.NEAREST)
            x, y = 12 + i % columns * width, 12 + i // columns * height
            sheet.paste(still, (x, y))
            d.text((x, y + 2 * H + 5), f"{frame / FPS:.2f} s   {label}", fill=WHITE)
        sheet.save(folder / f"{name}.png")


if __name__ == "__main__":
    films = {
        "oskar_intro": [warmup, stadium_clock, checks_watch, pats_sofa],
        "oskar_pickup": [comes, hooks, sips],
        "oskar_goal": ending(0),
        "oskar_goal_bench": ending(1),
        "oskar_goal_stoppage": ending(2),
    }
    save(sys.argv[1], films)
    if len(sys.argv) > 2:
        contact_sheets(Path(sys.argv[2]), films)
