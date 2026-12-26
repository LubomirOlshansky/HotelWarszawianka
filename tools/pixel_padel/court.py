"""Draws the pixel padel's two courts (game/scripts/padel_px/): one sheet a light, and the crowd's and the guests' sheets.

usage: python3 tools/pixel_padel/court.py [OUTDIR]      (default game/art/padel_px)

Lights: WTS DESKA on the river by day, at golden hour and at night (from F's photos of the real court: the striped
lawn, the grey tennis hall, the dark wooden club house, bunting on the fence), PALETY PADEL's hall on the Blonia by day
and after dark. The look is the first padel's (F, 2026-12-24): flat clear colours, a dark court, round trees, a crowd of
bright little cubes. SHEET says where each layer lies; game/scripts/padel_px/court.gd has the same rectangles, and PROJ
the same projection. Needs numpy and Pillow; never run by the game or CI.
"""

import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "pixel_scenes"))
from draw import CLEAR, FONT, GOLD, GREY, INK, RED, WHITE, dither, shade  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

# x, y, w, h on a sheet. The sky's and the far view's last row is the horizon; the ground starts under it.
SKY, FAR, GROUND = (0, 0, 704, 152), (0, 152, 704, 72), (0, 224, 704, 192)
BACK, FRONT = (0, 416, 480, 200), (0, 616, 480, 200)
SIZE = (704, 816)
# The court's own picture: its middle and near line, points a metre along, across and up, how much the far side narrows.
CX, CY, KX, DY, KZ, NARROW = 240, 180, 16.0, 8.2, 16.0, 0.17
L, D, NET, TAPE = 20.0, 10.0, 10.0, 0.92

LIGHTS = {
    "day": dict(sky=[(79, 134, 216), (99, 154, 226), (127, 176, 234), (163, 200, 240), (198, 220, 242)], cloud=[WHITE, (214, 226, 240)],
        palace=(146, 176, 216), tree=[(63, 122, 52), (44, 90, 42)], trunk=(31, 63, 30), hall=[(170, 180, 188), (142, 153, 162), (190, 198, 204)],
        club=[(59, 42, 32), (44, 31, 23)], glass=(28, 36, 44), sign=(232, 224, 208), lawn=[(95, 174, 60), (113, 192, 70)],
        path=[(110, 112, 114), (92, 94, 96)], court=[(45, 49, 53), (68, 72, 76)], line=(242, 242, 234), post=(22, 25, 29), mesh=(64, 88, 58), pane=(191, 230, 242, 40), lit=None),
    "golden": dict(sky=[(168, 156, 208), (214, 168, 178), (240, 180, 140), (250, 198, 132), (255, 220, 150)], cloud=[(255, 236, 204), (240, 190, 160)],
        palace=(206, 148, 150), tree=[(74, 104, 46), (48, 74, 36)], trunk=(38, 52, 26), hall=[(196, 178, 160), (166, 148, 134), (216, 200, 180)],
        club=[(70, 44, 30), (50, 32, 24)], glass=(255, 206, 122), sign=(255, 236, 200), lawn=[(105, 160, 54), (124, 178, 62)],
        path=[(122, 114, 108), (102, 94, 90)], court=[(50, 48, 52), (76, 72, 74)], line=(255, 244, 222), post=(24, 23, 28), mesh=(80, 86, 52), pane=(255, 230, 190, 40), lit=None),
    "night": dict(sky=[(11, 21, 48), (16, 29, 60), (22, 38, 74), (30, 46, 84), (38, 54, 92)], cloud=[(38, 50, 84), (30, 42, 74)],
        palace=(70, 66, 118), tree=[(28, 62, 46), (19, 42, 34)], trunk=(12, 26, 22), hall=[(66, 74, 90), (52, 60, 74), (84, 92, 108)],
        club=[(44, 31, 24), (32, 23, 18)], glass=(255, 216, 150), sign=(90, 230, 255), lawn=[(33, 68, 42), (41, 82, 50)],
        path=[(74, 78, 86), (60, 64, 72)], court=[(54, 60, 66), (80, 86, 92)], line=(236, 236, 228), post=(16, 18, 24), mesh=(40, 60, 54), pane=(191, 220, 242, 32), lit=(255, 246, 216)),
}  # fmt: skip
HALLS = {
    "hall_day": dict(roof=[(232, 236, 244), (218, 224, 238), (204, 212, 230)], truss=(156, 164, 188), lamp=WHITE, wall=[(238, 242, 248), (208, 216, 232)], view=[(168, 212, 246), (108, 172, 104)],
        floor=[(150, 156, 178), (138, 144, 168)], court=[(44, 110, 206), (38, 96, 188)], line=WHITE, post=(40, 46, 72), mesh=(120, 134, 164), pane=(226, 242, 255, 44), glow=False),
    "hall_night": dict(roof=[(178, 184, 214), (160, 166, 200), (142, 148, 186)], truss=(108, 114, 152), lamp=(255, 250, 222), wall=[(196, 202, 226), (160, 166, 200)], view=[(30, 36, 78), (24, 40, 62)],
        floor=[(118, 124, 156), (106, 112, 146)], court=[(40, 98, 194), (34, 84, 172)], line=WHITE, post=(30, 34, 58), mesh=(96, 106, 144), pane=(210, 230, 255, 40), glow=True),
}  # fmt: skip


def at(x, y, z=0.0):
    f = 1.0 - NARROW * y / D
    return (round(CX + (x - NET) * KX * f), round(CY - y * DY - z * KZ * f))


def bands(d, w, h, colours, tops):
    """Flat bands from the top, two dithered rows on every seam."""
    for i, c in enumerate(colours):
        d.rectangle((0, tops[i], w, h), c)
        if i:
            dither(d, 0, w, tops[i] - 1, colours[i - 1], c), dither(d, 0, w, tops[i], colours[i - 1], c)


def cloud(d, x, y, w, c):
    d.rectangle((x, y, x + w, y + 4), c[0]), d.rectangle((x + w // 6, y - 4, x + w * 2 // 3, y), c[0])
    d.rectangle((x + w // 3, y - 7, x + w * 5 // 9, y - 4), c[0]), d.rectangle((x + 3, y + 4, x + w - 5, y + 5), c[1])


def sky(p, name):
    im = Image.new("RGBA", SKY[2:], CLEAR)
    d = ImageDraw.Draw(im)
    bands(d, 704, 152, p["sky"], [0, 74, 92, 110, 126])
    if name == "night":
        r = random.Random(5)
        for _ in range(16):  # a city sky: a few stars only
            d.rectangle((x := r.randrange(700), y := r.randrange(66, 104), x, y), (214, 218, 246))
        for yy in range(-8, 9):  # the moon, a thick crescent
            for xx in range(-8, 9):
                if xx * xx + yy * yy < 68 and (xx - 5) ** 2 + (yy + 3) ** 2 > 52:
                    d.point((204 + xx, 84 + yy), (250, 244, 216))
    elif name == "day":
        d.ellipse((168, 66, 198, 96), (143, 180, 232)), d.ellipse((173, 71, 193, 91), (199, 215, 236)), d.ellipse((176, 74, 190, 88), (255, 251, 224))
    else:
        d.ellipse((168, 100, 200, 132), (255, 236, 176)), d.ellipse((172, 104, 196, 128), (255, 248, 214))
    for x, y, w in ((40, 88, 46), (268, 80, 58), (430, 96, 40), (560, 82, 64), (330, 106, 34), (660, 104, 40)):
        cloud(d, x, y, w, p["cloud"])
    return im


def palace(d, x, y, c, lit):
    """The Palace of Culture from far off, `y` its foot."""
    for w, top in ((40, 12), (30, 16), (14, 34), (9, 42), (5, 47), (3, 51)):
        d.rectangle((x - w // 2, y - top, x + w // 2, y), c)
    for q in (-19, -12, 12, 19):
        d.rectangle((x + q - 1, y - 18, x + q + 1, y), c), d.line((x + q, y - 21, x + q, y), c)
    d.line((x, y - 62, x, y), c)
    d.rectangle((x - 2, y - 40, x + 2, y - 36), (255, 238, 176) if lit else shade(c, 1.12))
    if lit:
        for q in range(9):
            d.rectangle((x - 5 + q % 3 * 5, y - 32 + q // 3 * 6, x - 5 + q % 3 * 5, y - 31 + q // 3 * 6), GOLD)


def tree(d, x, y, r, top, p, conifer):
    """Straight out of the first padel: a round crown with a lighter one over its shoulder, or a dark conifer."""
    if conifer:
        for i in range(y - top + 14):
            w = i * 9 // (y - top + 14)
            d.rectangle((x - w, top - 14 + i, x + w, top - 14 + i), p["tree"][1])
        return
    d.rectangle((x - 1, top, x, y), p["trunk"])
    d.ellipse((x - r, top - r, x + r, top + r), p["tree"][1])
    q = r * 4 // 5
    d.ellipse((x + r * 3 // 5 - q, top + 5 - q, x + r * 3 // 5 + q, top + 5 + q), p["tree"][0])


def far(p, name):
    im = Image.new("RGBA", FAR[2:], CLEAR)
    d = ImageDraw.Draw(im)
    y = 71
    palace(d, 296, y, p["palace"], name == "night")
    r = random.Random(9)
    for i in range(30):
        x = -20 + i * 25 + r.randrange(10)
        if i != 12 and i != 13:  # the gap the Palace stands in
            tree(d, x, y, 10 + r.randrange(5), 22 + r.randrange(20), p, i % 3 == 0)
    # The tennis hall: long, low, ribbed, a pale shallow roof, one chimney.
    hall, rib, roof = p["hall"]
    d.rectangle((560, 32, 562, 40), roof)
    d.polygon([(388, 46), (704, 46), (704, 39), (393, 39)], roof), d.rectangle((393, 46, 704, y), hall)
    for x in range(393, 704, 4):
        d.line((x, 47, x, y), rib)
    # The club house: dark boards, a long dark window, the name.
    d.rectangle((126, 36, 206, y), p["club"][0])
    for yy in range(36, y, 3):
        d.line((126, yy, 206, yy), p["club"][1])
    d.rectangle((130, 57, 202, y - 4), p["glass"])
    x = 145
    for ch in "DESKA":  # twice the small letters, so it reads
        for i, b in enumerate(FONT[ch]):
            if b == "1":
                d.rectangle((x + i % 3 * 2, 42 + i // 3 * 2, x + i % 3 * 2 + 1, 43 + i // 3 * 2), p["sign"])
        x += 9
    d.line((0, y, 704, y), p["lawn"][1])
    return im


def ground(p):
    im = Image.new("RGBA", GROUND[2:], p["lawn"][0] + (255,))
    d = ImageDraw.Draw(im)
    for y in range(2, 192, 16):  # the mown stripes
        d.rectangle((0, y, 704, y + 7), p["lawn"][1])
    return im


def hall_far(p, name):
    """Under the membrane: the roof and its frames, the long wall with the clear band, the club's banner."""
    top = Image.new("RGBA", SKY[2:], CLEAR)
    d = ImageDraw.Draw(top)
    bands(d, 704, 152, p["roof"], [0, 86, 110])
    for x in range(-32, 704, 64):
        d.rectangle((x, 0, x + 2, 152), p["truss"])
        for q in (0, 1):
            d.line((x, 104 + q, x + 32, 82 + q), p["truss"]), d.line((x + 32, 82 + q, x + 64, 104 + q), p["truss"])
        d.rectangle((x + 32, 60, x + 33, 82), p["truss"])
    d.rectangle((0, 104, 704, 105), p["truss"]), d.rectangle((0, 58, 704, 59), p["truss"])
    for y, step in ((70, 58), (94, 46)):
        for x in range(12, 704, step):
            if p["glow"]:
                d.rectangle((x - 2, y - 1, x + 21, y + 4), (214, 214, 226))
            d.rectangle((x, y, x + 19, y + 2), p["lamp"])
    im = Image.new("RGBA", FAR[2:], CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 22, 704, 71), p["wall"][0]), d.rectangle((0, 46, 704, 71), p["view"][0])
    d.rectangle((0, 62, 704, 71), p["view"][1])
    if name == "hall_day":  # trees and the stadium's red and white ring outside
        for x in range(0, 704, 34):
            d.ellipse((x, 54, x + 22, 74), (76, 142, 92))
    d.rectangle((420, 50, 560, 60), RED if name == "hall_day" else (150, 44, 84)), d.rectangle((416, 48, 564, 51), WHITE if name == "hall_day" else (190, 170, 210))
    for x in range(424, 560, 12):
        d.line((x, 50, x + 5, 60), WHITE if name == "hall_day" else (190, 170, 210))
    for x in range(-20, 704, 44):
        d.rectangle((x, 22, x + 2, 71), p["truss"])
    d.rectangle((0, 45, 704, 46), p["truss"]), d.rectangle((0, 70, 704, 71), p["truss"])
    d.rectangle((300, 26, 396, 42), (38, 36, 78)), d.rectangle((300, 41, 396, 42), RED)
    s = {"P": "110101110100100", "A": "010101111101101", "L": "100100100100111", "E": "111100110100111", "T": "111010010010010", "Y": "101101010010010"}
    x = 318
    for ch in "PALETY":
        for i, b in enumerate(s[ch]):
            if b == "1":
                d.rectangle((x + i % 3 * 2, 29 + i // 3 * 2, x + i % 3 * 2 + 1, 30 + i // 3 * 2), WHITE)
        x += 10
    g = Image.new("RGBA", GROUND[2:], CLEAR)
    d = ImageDraw.Draw(g)
    for i, y in enumerate(range(0, 192, 16)):
        d.rectangle((0, y, 704, y + 16), p["floor"][i % 2])
    d.rectangle((0, 0, 704, 3), shade(p["court"][1], 0.85))
    return top, im, g


def quad(d, pts, c):
    d.polygon([at(*q) for q in pts], c)


def line(d, a, b, c, w=1):
    (x0, y0), (x1, y1) = at(*a), at(*b)
    for k in range(w):
        d.line((x0 + k, y0, x1 + k, y1), c) if abs(y1 - y0) >= abs(x1 - x0) else d.line((x0, y0 + k, x1, y1 + k), c)


def court_back(p, name):
    im = Image.new("RGBA", BACK[2:], CLEAR)
    d = ImageDraw.Draw(im)
    hall = name.startswith("hall")
    path = p["floor"] if hall else p["path"]
    quad(d, [(-1.3, -0.9), (L + 1.3, -0.9), (L + 1.3, D + 0.7), (-1.3, D + 0.7)], shade(path[1], 0.94) if hall else path[0])
    quad(d, [(-1.3, -0.9), (L + 1.3, -0.9), (L + 1.35, -1.3), (-1.35, -1.3)], shade(path[1], 0.8))
    a, b = p["court"]
    quad(d, [(0, 0), (L, 0), (L, D), (0, D)], a)
    px = im.load()
    r = random.Random(77)
    for _ in range(420):  # the sand in the turf
        x, y = at(r.random() * L, r.random() * D)
        if px[x, y][:3] == a:
            px[x, y] = b + (255,)
    for x in (3.05, L - 3.05):
        line(d, (x, 0), (x, D), p["line"], 2)
    line(d, (3.05, D / 2), (L - 3.05, D / 2), p["line"], 2)
    # The far side: mesh in the middle, glass at the ends, the frame.
    post, mesh = p["post"], p["mesh"]
    pane = Image.new("RGBA", im.size, CLEAR)
    pd = ImageDraw.Draw(pane)
    for x0 in (0.0, L - 2.0):
        pd.polygon([at(x0, D), at(x0 + 2, D), at(x0 + 2, D, 3), at(x0, D, 3)], p["pane"])
    for x in (0.0, L):
        pd.polygon([at(x, 0), at(x, D), at(x, D, 3), at(x, 0, 3)], p["pane"])
    im.alpha_composite(pane)
    x0, y0 = at(2, D, 3)
    x1, y1 = at(L - 2, D)
    for x in range(x0 + 4, x1, 6):
        d.line((x, y0, x, y1), mesh)
    for y in range(y0 + 5, y1, 6):
        d.line((x0, y, x1, y), mesh)
    for a0, a1 in ((0, 2), (L - 2, L)):
        (xa, ya), (xb, yb) = at(a0, D, 4), at(a1, D, 3)
        for x in range(xa + 4, xb, 6):
            d.line((x, ya, x, yb), mesh)
        d.line((xa, (ya + yb) // 2, xb, (ya + yb) // 2), mesh)
    for x in (0.0, L):  # over the back glass
        for k in range(1, 12):
            line(d, (x, k * D / 12, 3), (x, k * D / 12, 4), mesh)
        line(d, (x, 0, 3.5), (x, D, 3.5), mesh)
        for k in (2.5, 5.0, 7.5):  # the joints of the panes
            line(d, (x, k, 0), (x, k, 3), shade(p["pane"][:3], 0.86))
    for k in range(11):
        x = k * 2.0
        line(d, (x, D, 0), (x, D, 4.0 if k in (0, 1, 9, 10) else 3.0), post, 2 if k in (0, 1, 9, 10) else 1)
    for a0, a1, z in ((0, 2, 4), (L - 2, L, 4), (0, L, 3)):
        line(d, (a0, D, z), (a1, D, z), post, 2)
    line(d, (0, D), (L, D), post, 2)
    for x in (0.0, L):
        line(d, (x, 0, 3), (x, D, 3), post), line(d, (x, 0, 4), (x, D, 4), post), line(d, (x, 0, 0), (x, D, 0), post)
    if not hall:  # bunting along the top of the far fence
        for k in range(24):
            q = at((k + 0.5) * L / 24, D, 4.3)
            for i, w in enumerate((4, 4, 2, 2, 0)):
                d.rectangle((q[0] + i // 2, q[1] + i, q[0] + i // 2 + w, q[1] + i), ((255, 122, 42), (39, 196, 220), WHITE)[k % 3] if not p["lit"] else ((214, 104, 44), (40, 160, 184), (200, 200, 204))[k % 3])
        line(d, (0, D, 4.3), (L, D, 4.3), post)
    # The net, seen along its tape: the dark mesh on both sides, the shadow it throws.
    (x, y0), (_, y1) = at(NET, 0, TAPE), at(NET, D, TAPE)
    yb = at(NET, 0)[1]
    d.rectangle((x - 2, y1, x + 2, yb), post)
    d.rectangle((x - 1, y1, x + 1, y0), WHITE), d.rectangle((x + 1, y1, x + 1, y0), GREY)
    d.rectangle((x - 2, y1 - 2, x + 2, y1 + 12), WHITE), d.rectangle((x - 2, y1 + 3, x + 2, y1 + 5), RED)
    if not hall:
        lamp(d, -0.9, D + 0.6, 1, p), lamp(d, L + 0.9, D + 0.6, -1, p)
        beside(d, p)
    else:
        for x in (-2.6, L + 1.4):  # a bench and a basket of balls
            q = at(x, 5.2)
            d.rectangle((q[0], q[1] - 8, q[0] + 20, q[1] - 6), (226, 176, 112)), d.rectangle((q[0] + 2, q[1] - 6, q[0] + 3, q[1]), post), d.rectangle((q[0] + 17, q[1] - 6, q[0] + 18, q[1]), post)
            d.rectangle((q[0] + 5, q[1] - 14, q[0] + 13, q[1] - 9), RED), d.rectangle((q[0] + 5, q[1] - 14, q[0] + 13, q[1] - 13), shade(RED, 0.7))
    return im


def lamp(d, x, y, s, p):
    """A black swan-neck floodlight; `s` which way its head hangs."""
    (fx, fy), (_, ty) = at(x, y), at(x, y, 6.4)
    c = p["post"]
    d.rectangle((fx, ty, fx + 1, fy), c)
    for i, (dx, dy) in enumerate(((1, -2), (3, -3), (6, -3), (9, -2), (11, 0))):
        d.rectangle((fx + s * dx - (s < 0) * 2, ty + dy, fx + s * dx + 2 - (s < 0) * 2, ty + dy + 1), c)
    hx = fx + s * 13
    d.rectangle((hx - 7, ty + 1, hx + 7, ty + 3), c)
    if p["lit"]:
        d.rectangle((hx - 6, ty + 4, hx + 6, ty + 5), p["lit"])


def beside(d, p):
    """On the lawn by the court: the club's sling chairs with its name on them."""
    dim = p["lit"] is not None
    cloth, ink = ((233, 223, 198), (74, 50, 34)) if not dim else ((140, 134, 118), (50, 36, 28))
    for x, y, s in ((-2.9, 7.2, 1), (-3.2, 3.4, 1), (L + 2.2, 3.4, -1)):
        q = at(x, y)
        for a, b in (((-6, 0), (-2, -20)), ((6, 0), (3, -9)), ((-1, 0), (-5, -13))):
            d.line((q[0] + a[0] * s, q[1] + a[1], q[0] + b[0] * s, q[1] + b[1]), p["post"])
        d.polygon([(q[0] - 3 * s, q[1] - 21), (q[0] + 5 * s, q[1] - 22), (q[0] + 9 * s, q[1] - 8), (q[0] + 2 * s, q[1] - 6)], cloth)
        for k in (18, 16, 13):
            d.rectangle((q[0] + 3 * s - 2, q[1] - k, q[0] + 3 * s + 1, q[1] - k), ink)


def court_front(p, name):
    im = Image.new("RGBA", FRONT[2:], CLEAR)
    d = ImageDraw.Draw(im)
    post = p["post"]
    line(d, (0, 0), (L, 0), post, 2)
    for k in range(1, 10):
        if k != 5:
            line(d, (k * 2.0, 0, 0), (k * 2.0, 0, 0.5), post)
    for x in (0.0, L):
        line(d, (x, 0, 0), (x, 0, 4), post, 2)
    x, y = at(NET, 0, TAPE)
    d.rectangle((x - 3, y - 2, x + 3, CY + 1), WHITE), d.rectangle((x + 2, y - 2, x + 3, CY + 1), GREY)
    d.rectangle((x - 3, y + 4, x + 3, y + 7), RED)
    if not name.startswith("hall"):
        lamp(d, -1.0, -0.9, 1, p), lamp(d, L + 0.9, -0.9, -1, p)
    return im


# --- the crowd: 12 people, 5 pictures each (stand, clap, cheer, cheer higher, ooh), then the dog ---------------------

MAN, COLS = (20, 28), 5
SHIRTS = [(255, 122, 42), (39, 196, 220), (244, 244, 240), (232, 224, 74), (239, 90, 138), (138, 106, 224), (58, 63, 72), (244, 244, 240), (255, 122, 42), (232, 224, 74), (39, 196, 220), (216, 60, 50)]
SKINS = [(241, 200, 164), (217, 169, 132), (176, 122, 86), (125, 82, 56)]
HAIRS = [(43, 29, 20), (107, 68, 35), (226, 192, 96), (154, 154, 154), (26, 26, 26), (192, 80, 42)]


def boxer(size):
    im = Image.new("RGBA", size, CLEAR)
    d = ImageDraw.Draw(im)
    return im, lambda x, y, w, h, c: d.rectangle((x, y, x + w - 1, y + h - 1), c)


def fan(i, k):
    """A little cube of a person, about 16 high; every fourth has a sign, a phone or a kid on the shoulders."""
    im, box = boxer(MAN)
    top, skin, hair = SHIRTS[i], SKINS[(i * 3 + i // 4) % 4], HAIRS[(i * 5 + 1) % 6]
    x, y = 8, 26 - (1 if k == 2 else 3 if k == 3 else 0)
    box(x, y - 4, 2, 4, (42, 47, 58)), box(x + 3, y - 4, 2, 4, (42, 47, 58)), box(x, y - 10, 5, 6, top)
    box(x, y - 15, 5, 5, skin), box(x, y - 16, 5, 2, hair), box(x + 2, y - 13, 1, 1, INK), box(x + 4, y - 13, 1, 1, INK)
    if k == 1:
        box(x + 1, y - 9, 3, 1, skin)
    elif k in (2, 3):
        box(x - 1, y - 17, 1, 8, skin), box(x + 5, y - 17, 1, 8, skin), box(x + 2, y - 11, 2, 1, (120, 40, 44))
    elif k == 4:
        box(x - 1, y - 14, 1, 3, skin), box(x + 5, y - 14, 1, 3, skin), box(x + 2, y - 11, 1, 1, (120, 40, 44))
    if i == 3:  # a kid on the shoulders
        box(x + 1, y - 20, 3, 4, (255, 122, 42)), box(x + 1, y - 23, 3, 3, SKINS[0]), box(x + 1, y - 24, 3, 1, HAIRS[2])
    elif i in (6, 10):  # a sign with a racket
        sy = y - 24
        box(x + 2, sy + 6, 1, 3, (107, 68, 35)), box(x - 2, sy, 9, 6, (255, 122, 42) if i == 6 else (39, 196, 220)), box(x + 1, sy + 1, 3, 3, WHITE), box(x + 2, sy + 4, 1, 1, WHITE)
    elif i == 8:  # a phone
        box(x + 5, y - 19, 3, 4, INK), box(x + 6, y - 18, 1, 2, (170, 226, 250))
    return im


def dog(k):
    im, box = boxer((24, 28))
    c, c2 = (190, 128, 66), (140, 90, 48)
    box(4, 18, 11, 5, c), box(14, 14, 6, 6, c), box(14, 13, 2, 3, c2), box(20, 17, 2, 2, c), box(17, 16, 1, 1, INK), box(2, 15 + k, 2, 4, c), box(21, 18, 3, 3, (228, 242, 58))
    for q, lift in ((4, k), (7, 1 - k), (11, k), (13, 1 - k)):
        box(q, 23, 2, 3 - lift, c2)
    return im


# --- the guests: who walks onto the court in the middle of a rally (padel_guest.gd), 4 pictures each -------------------

GUEST = (40, 36)
GUESTS = ("boar", "boar_ball", "courier", "granny")


def boar(k, ball):
    """One shape: a big square head, a hump, tusks and an angry brow; it gallops, and it keeps the ball it finds."""
    im, box = boxer(GUEST)
    c, c2, dark, snout = (112, 76, 54), (84, 56, 42), (58, 38, 32), (222, 148, 138)
    y = 11 - (1 if k in (1, 2) else 0)
    box(4, y + 6, 18, 11, c), box(8, y + 3, 14, 4, c), box(4, y + 14, 18, 3, c2)
    box(8, y + 2, 16, 2, dark), box(5, y + 5, 3, 2, dark)  # the bristles along the back
    box(18, y + 2, 14, 15, c), box(18, y + 14, 14, 3, c2), box(20, y - 1, 4, 4, dark), box(27, y - 1, 3, 4, dark)
    box(31, y + 8, 5, 7, snout), box(33, y + 10, 1, 2, dark), box(35, y + 10, 1, 2, dark)
    box(30, y + 12, 2, 4, WHITE), box(29, y + 11, 1, 2, WHITE)  # the tusk
    box(26, y + 6, 2, 3, INK), box(24, y + 4, 3, 1, INK), box(27, y + 5, 3, 1, INK), box(26, y + 6, 1, 1, WHITE)
    box(2, y + 5 + k % 2, 2, 5, dark)
    for q, a in ((5, 0), (10, 2), (18, 1), (24, 3)):
        lift, step = ((0, 0), (2, 2), (3, 0), (1, -2))[(k + a) % 4]
        box(q + step, y + 17, 4, 7 - lift - (1 if y == 11 else 0), dark if a > 1 else c2)
    if ball:
        box(34, y + 15, 5, 5, (228, 242, 58)), box(35, y + 16, 1, 1, WHITE)
    return im


def courier(k):
    """The food courier with the square bag, on the phone's map: it says to turn left here."""
    im, box = boxer(GUEST)
    y, tilt = 34, k % 2
    for wx in (6, 27):
        for a in range(12):
            t = a * math.tau / 12
            box(round(wx + 3 + math.cos(t) * 5), round(y - 5 + math.sin(t) * 5), 1, 1, INK)
        box(wx + 3 + (0, 2, 0, -2)[k], y - 5 + (-2, 0, 2, 0)[k], 1, 1, GREY), box(wx + 3, y - 5, 1, 1, GREY)
    for i in range(12):
        box(9 + i, y - 5 - i // 2, 2, 1, (216, 60, 50))
    box(20, y - 11, 9, 1, (216, 60, 50)), box(28, y - 16, 1, 11, (216, 60, 50)), box(27, y - 17, 4, 1, INK), box(14, y - 14, 5, 1, INK)
    box(17, y - 14, 3, 8 - tilt * 2, (38, 42, 54)), box(18, y - 7 - tilt * 2, 4, 2, WHITE)
    box(14, y - 22, 7, 8, (57, 190, 120)), box(14, y - 22, 2, 8, (40, 150, 94)), box(20, y - 20, 7, 2, (217, 169, 132)), box(26, y - 19, 2, 2, (217, 169, 132))
    box(14, y - 30, 8, 8, (217, 169, 132)), box(14, y - 31, 9, 3, (57, 190, 120)), box(18, y - 27, 1, 2, INK), box(20, y - 27, 1, 2, INK)
    box(3, y - 26, 11, 12, (57, 190, 120)), box(3, y - 26, 11, 2, (40, 150, 94)), box(6, y - 22, 5, 5, WHITE), box(7, y - 21, 3, 3, (255, 122, 42))
    return im


def granny(k):
    """Somebody's grandmother with a checked trolley. She has always gone home this way."""
    im, box = boxer(GUEST)
    y = 34
    for q, a in ((20, 0), (24, 1)):
        box(q + (0, 1, 0, -1)[k] * (1 if a else -1), y - 5, 2, 4, (217, 169, 132)), box(q + (0, 1, 0, -1)[k] * (1 if a else -1), y - 1, 3, 1, INK)
    box(18, y - 16, 10, 11, (138, 74, 120)), box(18, y - 16, 2, 11, (108, 56, 96)), box(17, y - 6, 12, 1, (108, 56, 96)), box(24, y - 14, 1, 8, GOLD)
    box(19, y - 24, 8, 8, (241, 200, 164)), box(18, y - 26, 9, 4, (216, 60, 50)), box(18, y - 24, 3, 8, (216, 60, 50)), box(20, y - 25, 1, 1, WHITE), box(24, y - 26, 1, 1, WHITE), box(18, y - 21, 1, 1, WHITE)
    box(23, y - 21, 1, 2, INK), box(25, y - 21, 1, 2, INK), box(23, y - 18, 3, 1, (120, 40, 44)), box(28, y - 13, 3, 2, (241, 200, 164)), box(30, y - 14, 3, 5, (92, 60, 40))
    for i in range(6):  # the trolley behind her
        box(10 + i, y - 16 + i // 2, 2, 1, INK)
    box(4, y - 16, 9, 13, (60, 100, 180))
    for a in range(3):
        box(4, y - 14 + a * 4, 9, 1, WHITE), box(5 + a * 3, y - 16, 1, 13, (216, 60, 50))
    box(5, y - 19, 2, 3, (90, 160, 70)), box(8, y - 20, 2, 4, (90, 160, 70)), box(5 + k % 2, y - 3, 3, 3, INK)
    return im


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "game/art/padel_px"
    out.mkdir(parents=True, exist_ok=True)
    for name, p in (LIGHTS | HALLS).items():
        sheet = Image.new("RGBA", SIZE, CLEAR)
        parts = hall_far(p, name) if name in HALLS else (sky(p, name), far(p, name), ground(p))
        for im, r in zip((*parts, court_back(p, name), court_front(p, name)), (SKY, FAR, GROUND, BACK, FRONT)):
            sheet.paste(im, r[:2])
        sheet.save(out / f"court_{name}.png")
    crowd = Image.new("RGBA", (MAN[0] * COLS * 2 + 24, MAN[1] * 6), CLEAR)
    for i in range(12):
        for k in range(COLS):
            crowd.paste(fan(i, k), ((i // 6 * COLS + k) * MAN[0], i % 6 * MAN[1]))
    for k in range(2):
        crowd.paste(dog(k), (MAN[0] * COLS * 2, k * MAN[1]))
    crowd.save(out / "crowd.png")
    guests = Image.new("RGBA", (GUEST[0] * 4, GUEST[1] * len(GUESTS)), CLEAR)
    for k in range(4):
        for row, im in enumerate((boar(k, False), boar(k, True), courier(k), granny(k))):
            guests.paste(im, (k * GUEST[0], row * GUEST[1]))
    guests.save(out / "guests.png")
    print(f"court: {len(LIGHTS) + len(HALLS)} lights and the crowd, in {out}")


if __name__ == "__main__":
    main()
