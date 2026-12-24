"""Draws the pixel padel's two courts (game/scripts/padel_px/): one sheet a light, and the crowd's sheet.

usage: python3 tools/pixel_padel/court.py [OUTDIR]      (default game/art/padel_px)

Lights: WTS DESKA on the river by day, at golden hour and at night (from F's photos of the real court: the lawn, the
grey tennis hall, the dark wooden club house, poplars; the Palace over the trees), PALETY PADEL's hall on the Blonia by
day and after dark. The style is the pixel scenes' (skill pixel-scene): flat bands with one dithered seam of two rows,
no line round anything that stands still. SHEET says where each layer lies; game/scripts/padel_px/court.gd has the same
rectangles, and PROJ the same projection. Needs numpy and Pillow; never run by the game or CI.
"""

import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "pixel_scenes"))
from draw import BLUE, CLEAR, GOLD, GREEN, GREY, GREY2, INK, ORANGE, PINK, RED, SKIN, SKIN2, WHITE, Sprite, dither, shade, small  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

# x, y, w, h on a sheet. The sky's and the far view's last row is the horizon; the ground starts under it.
SKY, FAR, GROUND = (0, 0, 704, 152), (0, 152, 704, 72), (0, 224, 704, 192)
BACK, FRONT = (0, 416, 480, 200), (0, 616, 480, 200)
SIZE = (704, 816)
# The court's own picture: its middle and near line, points a metre along, across and up, how much the far side narrows.
CX, CY, KX, DY, KZ, NARROW = 240, 180, 16.0, 8.2, 16.0, 0.17
L, D, NET, TAPE = 20.0, 10.0, 10.0, 0.92

LIGHTS = {
    "day": dict(sky=[(86, 150, 226), (112, 176, 238), (144, 200, 246), (178, 220, 250), (212, 236, 250)], cloud=[(255, 255, 250), (214, 226, 246)],
        palace=(150, 176, 216), tree=[(46, 116, 78), (34, 88, 74)], tree2=[(74, 150, 78), (52, 118, 74)], trunk=(78, 62, 72), hall=[(196, 204, 218), (164, 174, 198), (226, 232, 240)],
        club=[(110, 72, 58), (84, 54, 52)], glass=(70, 96, 138), sign=WHITE, lawn=[(108, 186, 82), (94, 170, 78)], tuft=(134, 206, 92),
        path=[(168, 170, 186), (140, 142, 166)], court=[(62, 92, 152), (54, 80, 138)], line=WHITE, post=(40, 46, 72), mesh=(96, 122, 126), pane=(198, 232, 250, 44), lit=None),
    "golden": dict(sky=[(108, 118, 196), (168, 136, 194), (226, 154, 164), (250, 184, 138), (255, 218, 150)], cloud=[(255, 226, 190), (236, 168, 168)],
        palace=(186, 128, 164), tree=[(74, 96, 72), (56, 70, 76)], tree2=[(116, 124, 66), (84, 96, 68)], trunk=(84, 56, 70), hall=[(222, 192, 178), (182, 154, 170), (250, 222, 190)],
        club=[(122, 70, 54), (92, 52, 52)], glass=(255, 206, 122), sign=WHITE, lawn=[(148, 172, 72), (128, 152, 70)], tuft=(196, 200, 88),
        path=[(196, 168, 162), (160, 134, 152)], court=[(82, 92, 146), (66, 74, 130)], line=(255, 244, 218), post=(48, 42, 70), mesh=(116, 118, 104), pane=(255, 226, 190, 44), lit=None),
    "night": dict(sky=[(18, 22, 52), (26, 32, 72), (36, 44, 92), (50, 58, 112), (72, 74, 130)], cloud=[(52, 58, 104), (42, 46, 90)],
        palace=(92, 80, 142), tree=[(26, 44, 66), (22, 34, 58)], tree2=[(34, 60, 72), (26, 46, 64)], trunk=(30, 28, 50), hall=[(84, 92, 130), (66, 72, 112), (104, 112, 148)],
        club=[(58, 42, 56), (44, 32, 50)], glass=(255, 206, 110), sign=(108, 226, 250), lawn=[(40, 86, 80), (34, 74, 76)], tuft=(56, 106, 84),
        path=[(98, 102, 138), (78, 82, 120)], court=[(52, 78, 142), (42, 62, 120)], line=WHITE, post=(24, 26, 48), mesh=(56, 74, 98), pane=(170, 210, 250, 36), lit=(255, 246, 206)),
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
        d.ellipse((180, 70, 202, 92), (255, 246, 196)), d.ellipse((183, 73, 199, 89), (255, 252, 230))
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


def tree(d, x, y, r, c, trunk, poplar):
    if poplar:
        d.rectangle((x - 1, y - 6, x + 1, y), trunk)
        for i, w in enumerate((3, 5, 7, 8, 8, 7, 6)):
            d.rectangle((x - w, y - r - 34 + i * (r + 30) // 7, x + w, y - r - 34 + (i + 1) * (r + 30) // 7), c[1])
            d.rectangle((x - w, y - r - 34 + i * (r + 30) // 7, x + w // 3, y - r - 35 + (i + 1) * (r + 30) // 7), c[0])
        return
    d.rectangle((x - 1, y - r, x + 1, y), trunk)
    for dx, dy, q in ((0, -r - 8, r), (-r + 2, -r, r - 4), (r - 3, -r - 1, r - 3)):
        d.ellipse((x + dx - q, y + dy - q, x + dx + q, y + dy + q), c[1])
        d.ellipse((x + dx - q, y + dy - q, x + dx + q - 4, y + dy + q - 4), c[0])


def far(p, name):
    im = Image.new("RGBA", FAR[2:], CLEAR)
    d = ImageDraw.Draw(im)
    y = 71
    palace(d, 296, y, p["palace"], name == "night")
    r = random.Random(9)
    for i in range(30):  # a low line of far trees closes the horizon
        x, q = i * 25 + r.randrange(-6, 7), 9 + r.randrange(5)
        d.ellipse((x - q - 5, y - 6 - q, x + q + 5, y + 14), p["tree"][1])
    for i, x in enumerate((18, 58, 98, 222, 252, 340, 378, 640, 676)):
        tree(d, x, y, 11 + (i * 5) % 6, p["tree"] if i % 2 else p["tree2"], p["trunk"], x in (18, 98, 252, 676))
    # The tennis hall: long, low, ribbed, a pale roof edge.
    d.rectangle((404, 44, 624, y), p["hall"][0]), d.rectangle((400, 38, 628, 44), p["hall"][2]), d.rectangle((400, 44, 628, 45), p["hall"][1])
    for x in range(408, 624, 6):
        d.rectangle((x, 46, x + 1, y), p["hall"][1])
    d.rectangle((470, 54, 502, y), p["hall"][1]), d.rectangle((473, 57, 499, y), p["glass"])
    # The club house: dark boards, a lit front, the name.
    d.rectangle((136, 38, 204, y), p["club"][0]), d.rectangle((132, 35, 208, 39), p["club"][1])
    for yy in range(42, 54, 3):
        d.rectangle((136, yy, 204, yy), p["club"][1])
    d.rectangle((142, 55, 198, y - 3), p["club"][1])
    for x in range(144, 197, 9):
        d.rectangle((x, 57, x + 6, y - 5), p["glass"])
    d.rectangle((153, 43, 179, 51), p["club"][1]), small(d, 156, 45, "DESKA", p["sign"])
    # A hedge along the lawn.
    d.rectangle((0, 65, 704, y), p["tree2"][1])
    for x in range(0, 704, 8):
        d.rectangle((x, 63 + x // 8 % 2, x + 5, 67), p["tree2"][0])
    d.rectangle((136, 65, 204, y), p["club"][1]), d.rectangle((136, 69, 204, y), p["path"][0])
    return im


def ground(p):
    im = Image.new("RGBA", GROUND[2:], CLEAR)
    d = ImageDraw.Draw(im)
    y, i = 0, 0
    while y < 192:  # mown stripes, wider as they come near
        h = 8 + i * 2
        d.rectangle((0, y, 704, y + h), p["lawn"][i % 2])
        y, i = y + h, i + 1
    r = random.Random(3)
    for _ in range(170):
        x, y = r.randrange(700), r.randrange(4, 190)
        d.rectangle((x, y, x + 1, y), p["tuft"]), d.rectangle((x + 1, y - 1, x + 1, y - 1), p["tuft"])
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
    # Sand worn into the turf: a second tone near the glass and the net, never a gradient.
    px = im.load()
    if name in ("day", "golden"):  # the shade of the poplars lies across one end
        for x0, w in ((1.2, 2.2), (5.0, 1.6), (13.6, 2.6)):
            quad(d, [(x0, 0), (x0 + w, 0), (x0 + w + 2.4, D), (x0 + 2.0, D)], b)
    if name == "night" or hall:  # the light lies in the middle, the corners stay darker
        for x0, x1 in ((0, 0.0), (L, L)):
            s = 1 if x0 == 0 else -1
            quad(d, [(x0, 0), (x0 + s * 2.6, 0), (x0 + s * 1.2, D * 0.5), (x0 + s * 2.6, D), (x0, D)], b)
    r = random.Random(77)
    for _ in range(260):
        x, y = at(r.random() * L, r.random() * D)
        if px[x, y][:3] in (a, b):
            c = b if px[x, y][:3] == a else shade(b, 0.9)
            d.rectangle((x, y, x + 1, y), c)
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
        for k in (1.0, 6.0):  # two streaks of light
            line(d, (x, k, 0.6), (x, k + 1.0, 2.6), WHITE)
    for k in range(11):
        x = k * 2.0
        line(d, (x, D, 0), (x, D, 4.0 if k in (0, 1, 9, 10) else 3.0), post, 2 if k in (0, 1, 9, 10) else 1)
    for a0, a1, z in ((0, 2, 4), (L - 2, L, 4), (0, L, 3)):
        line(d, (a0, D, z), (a1, D, z), post, 2)
    line(d, (0, D), (L, D), post, 2)
    for x in (0.0, L):
        line(d, (x, 0, 3), (x, D, 3), post), line(d, (x, 0, 4), (x, D, 4), post), line(d, (x, 0, 0), (x, D, 0), post)
    # The net, seen along its tape: the dark mesh on both sides, the shadow it throws.
    (x, y0), (_, y1) = at(NET, 0, TAPE), at(NET, D, TAPE)
    yb = at(NET, 0)[1]
    d.rectangle((x + 3, y1 + 12, x + 6, yb), b)
    d.rectangle((x - 3, y1, x + 3, yb), post)
    for y in range(y1, yb, 3):
        d.rectangle((x - 3, y, x + 3, y), shade(p["court"][0], 0.9))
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
    """On the lawn by the court: the club's sling chairs and a parasol, as in F's photos."""
    dim = p["lit"] is not None
    cloth, cloth2 = ((248, 232, 200), (212, 192, 176)) if not dim else ((156, 152, 172), (124, 120, 152))
    red = ORANGE if not dim else shade(ORANGE, 0.66)
    for x, y in ((-3.0, 7.4), (-3.4, 3.6), (L + 1.9, 3.8)):
        q = at(x, y)
        d.line((q[0], q[1], q[0] + 8, q[1] - 18), p["post"]), d.line((q[0] + 14, q[1], q[0] + 5, q[1] - 9), p["post"])
        for i in range(12):
            d.rectangle((q[0] + 8 - i // 2 + (i // 3), q[1] - 18 + i, q[0] + 13 + i // 3, q[1] - 18 + i), cloth if i % 6 else cloth2)
        d.rectangle((q[0] + 7, q[1] - 7, q[0] + 18, q[1] - 6), cloth2)
    x, y = at(L + 2.8, 7.2)
    d.rectangle((x, y - 30, x + 1, y), p["post"])
    for i, w in enumerate((4, 9, 13, 16, 18)):
        d.rectangle((x - w, y - 36 + i * 2, x + w, y - 35 + i * 2), red if i % 2 else (WHITE if not dim else GREY2))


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


# --- the crowd: 12 people in a row, 5 pictures each (stand, clap, cheer, cheer higher, ooh), then the dog -------------

MAN, COLS = (20, 28), 5


def fan(i, k):
    s = Sprite()
    # Quiet shirts, never the orange, cyan or yellow of the court: the players and the ball stay in front.
    top = [(134, 92, 138), (96, 104, 158), (176, 176, 204), (92, 122, 128), (168, 104, 140), (118, 98, 176), (84, 120, 112), (148, 78, 104), (74, 92, 150), (150, 128, 160), (110, 116, 142), (188, 180, 200)][i]
    skin = [(206, 158, 150), (178, 128, 128), (128, 90, 98)][(i * 2 + i // 5) % 3]
    hair = [(66, 48, 62), (186, 156, 128), (50, 42, 60), (146, 82, 82), (176, 176, 200), (88, 64, 72)][(i * 5 + 1) % 6]
    x, y = 40, 60 - (1 if k == 2 else 3 if k == 3 else 0)
    s.box(x - 3, y - 6, 3, 6, (62, 70, 104)), s.box(x + 1, y - 6, 3, 6, (48, 54, 86))
    s.box(x - 3, y - 13, 7, 7, top), s.box(x - 3, y - 13, 2, 7, shade(top, 0.78))
    s.box(x - 3, y - 20, 7, 7, skin), s.box(x - 3, y - 22, 7, 3, hair), s.box(x - 4, y - 21, 2, 5, hair)
    if i % 4 == 1:
        s.box(x + 3, y - 21, 2, 9, hair)
    s.box(x - 1, y - 17, 1, 1, INK), s.box(x + 2, y - 17, 1, 1, INK)
    if k == 0:
        s.box(x - 5, y - 12, 2, 6, skin), s.box(x + 4, y - 12, 2, 6, skin)
    elif k == 1:
        s.box(x - 5, y - 12, 2, 4, skin), s.box(x + 4, y - 12, 2, 4, skin), s.box(x - 3, y - 10, 7, 2, skin)
    elif k in (2, 3):
        s.box(x - 6, y - 20, 2, 9, skin), s.box(x + 5, y - 20, 2, 9, skin), s.box(x - 1, y - 15, 3, 1, (122, 34, 52))
    else:
        s.box(x - 5, y - 16, 2, 5, skin), s.box(x + 4, y - 16, 2, 5, skin), s.box(x, y - 15, 1, 2, (122, 34, 52))
    if i == 4 and k > 1:  # a phone goes up
        s.box(x + 4, y - 23, 4, 5, INK), s.box(x + 5, y - 22, 2, 3, (170, 226, 250))
    im = Image.new("RGBA", (192, 88), CLEAR)
    s.put(im)
    return im.crop((x - 10, 60 - 26, x + 10, 62))


def dog(k):
    s = Sprite()
    x, y, c, c2 = 40, 60, (212, 142, 74), (160, 98, 60)
    s.box(x - 6, y - 8, 11, 4, c), s.box(x - 6, y - 5, 11, 1, c2), s.box(x + 4, y - 12, 5, 5, c), s.box(x + 4, y - 13, 2, 3, c2), s.box(x + 9, y - 9, 2, 2, c)
    s.box(x + 7, y - 11, 1, 1, INK), s.box(x - 8, y - 11 + k, 2, 4, c)
    for q, dx in ((-5, 2 * k), (-3, -2 * k), (2, 2 * k), (4, -2 * k)):
        s.box(x + q + dx - k, y - 4, 2, 4, c if q in (-3, 4) else c2)
    s.box(x + 10, y - 9, 3, 3, (228, 242, 58))
    im = Image.new("RGBA", (192, 88), CLEAR)
    s.put(im)
    return im.crop((x - 10, 60 - 26, x + 14, 62))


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
    print(f"court: {len(LIGHTS) + len(HALLS)} lights and the crowd, in {out}")


if __name__ == "__main__":
    main()
