"""Draws the pixel padel's players (game/scripts/padel_px/): one sheet a person, 40 pictures of 64 x 64, out of blocks.

usage: python3 tools/pixel_padel/players.py [OUTDIR] [--only=id,id]      (default game/art/padel_px)

The look is the first padel's (F, 2026-12-24: "it was more fun when they were such little cubes"): a cube for a head,
a block of shirt, two short legs, flat colours, no line round them. Every part is an upright rectangle; only the arm and
the racket travel. Everybody faces right; the game mirrors them. The feet stand at FOOT in each picture. The order of the
pictures is MOVES, and game/scripts/padel_px/figures.gd has the same list (check_padel.gd compares them through the
sheet's size). Needs Pillow; never run by the game or CI.
"""

import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

CELL, COLS, FOOT = 64, 8, (30, 58)
MOVES = [("idle", 4), ("run", 8), ("drive", 5), ("volley", 3), ("lob", 4), ("smash", 5), ("joy", 4), ("sad", 3), ("mark", 2), ("serve", 2)]
CLEAR, INK, WHITE, GREY, GREY2 = (0, 0, 0, 0), (26, 26, 26), (244, 244, 240), (188, 188, 188), (138, 142, 150)
SKIN, SKIN2 = (241, 200, 164), (217, 169, 132)
RED, RED2, BLUE, GOLD, PINK = (216, 60, 50), (168, 40, 40), (70, 150, 230), (255, 210, 58), (239, 90, 138)
ORANGE, ORANGE2, LEMON, LEMON2 = (255, 122, 42), (212, 80, 28), (255, 225, 74), (217, 169, 28)
CYAN, CYAN2 = (39, 196, 220), (23, 132, 168)
NAVY = (38, 42, 54)
MOUTH = (110, 34, 40)


def shade(c, k):
    return tuple(min(255, round(v * k)) for v in c[:3])


def kit(top, top2, low, hair, hair2, racket, **more):
    base = {"top": top, "top2": top2, "low": low, "low2": shade(low, 0.74), "hair": hair, "hair2": hair2, "racket": racket,
            "skin": SKIN, "skin2": SKIN2, "sock": WHITE, "shoe": GREY, "wide": 7, "tall": 0, "skirt": False, "head": []}  # fmt: skip
    return base | more


BROWN, BROWN2 = (92, 56, 40), (62, 38, 34)
FAIR, FAIR2 = (236, 192, 96), (188, 140, 62)
SILVER, SILVER2 = (206, 206, 216), (156, 158, 180)
TAN, TAN2 = (206, 142, 104), (166, 104, 82)

# In the colours of the same people in the 3D match (padel3d/cast.gd).
PEOPLE = {
    "you": kit(LEMON, LEMON2, NAVY, BROWN, BROWN2, RED, head=["short", "band_white"]),
    "kuba": kit(ORANGE, ORANGE2, NAVY, FAIR, FAIR2, BLUE, head=["quiff"]),
    "zuzia": kit(ORANGE, ORANGE2, NAVY, BROWN2, (44, 28, 34), PINK, wide=6, skirt=True, head=["long", "tail"]),
    "bartek": kit(ORANGE, ORANGE2, (90, 96, 120), BROWN2, (44, 28, 34), GOLD, wide=8, head=["short", "beard"]),
    "iga": kit(ORANGE, ORANGE2, WHITE, (196, 84, 40), (138, 52, 30), CYAN, wide=6, skirt=True, head=["curls"]),
    "olek": kit(ORANGE, ORANGE2, WHITE, BROWN, BROWN2, WHITE, tall=1, head=["short", "band_red"]),
    "magda": kit(ORANGE, ORANGE2, NAVY, SILVER, SILVER2, RED, wide=6, skirt=True, head=["bob"]),
    "kasia": kit((255, 143, 192), (206, 92, 156), WHITE, (128, 66, 42), (92, 44, 34), WHITE, wide=6, skirt=True, head=["long", "bun"]),
    "tomek": kit((185, 164, 234), (134, 112, 196), (84, 72, 128), BROWN2, (44, 28, 34), GREY2, head=["short", "glasses"]),
    "seba": kit((74, 80, 100), (52, 56, 76), WHITE, BROWN2, (44, 28, 34), RED, wide=9, skin=TAN, skin2=TAN2, head=["cap"], cap=WHITE, cap2=GREY),
    "mati": kit(RED, RED2, (56, 60, 78), BROWN, BROWN2, INK, wide=8, tall=1, head=["short", "cap_back"], cap=(48, 52, 72), cap2=(34, 38, 56)),
    "halina": kit((250, 232, 198), (214, 188, 160), (47, 168, 148), SILVER, SILVER2, PINK, wide=8, tall=-2, skirt=True, head=["long", "bun", "visor"], cap=(255, 143, 177)),
    "heniek": kit((226, 193, 74), (180, 142, 52), (122, 74, 40), SILVER, SILVER2, (60, 150, 84), wide=9, tall=-1, skin=TAN, skin2=TAN2, sock=GREY2, head=["short", "bucket", "moustache"], cap=(246, 241, 220), cap2=(206, 198, 176)),
    "oliwka": kit((92, 226, 250), (44, 164, 210), (255, 112, 194), FAIR, FAIR2, GOLD, wide=6, skirt=True, head=["long", "tail", "band_cyan"]),
    "kamerzysta": kit((52, 54, 72), (38, 40, 56), (255, 84, 162), (44, 32, 40), (32, 24, 34), PINK, skin=TAN, skin2=TAN2, head=["short", "camera"]),
    "prezes": kit(CYAN, CYAN2, NAVY, SILVER2, GREY2, GOLD, wide=10, head=["bald", "glasses", "moustache"]),
    "zbyszek": kit(WHITE, GREY, CYAN2, (110, 104, 104), (84, 78, 84), WHITE, wide=8, tall=1, skin=TAN, skin2=TAN2, head=["short", "cap"], cap=CYAN, cap2=CYAN2),
}  # fmt: skip


def head(d, k, x, y, face):
    """The cube: 8 x 8 with its top left corner at (x, y), one eye row, and whatever grows or sits on it."""

    def box(a, b, w, h, c):
        d.rectangle((x + a, y + b, x + a + w - 1, y + b + h - 1), c)

    on, hair, hair2 = k["head"], k["hair"], k["hair2"]
    if "bun" in on:
        box(-2, -4, 4, 4, hair)
    if "tail" in on:
        box(-3, 0, 3, 2, hair), box(-4, 1, 2, 6, hair)
    box(0, 0, 8, 8, k["skin"]), box(0, 0, 1, 8, k["skin2"])
    if "bald" in on:
        box(0, 2, 2, 4, hair), box(5, 0, 2, 1, WHITE)
    elif "curls" in on:
        box(-1, -3, 10, 3, hair), box(-2, -1, 3, 7, hair), box(1, -4, 2, 1, hair), box(5, -4, 2, 1, hair), box(7, 0, 2, 1, hair), box(-1, 1, 1, 1, hair2), box(3, -2, 1, 1, hair2)
    else:
        box(0, -1, 8, 2, hair), box(0, 0, 2, 4, hair)
        if "quiff" in on:
            box(2, -3, 6, 2, hair), box(7, -3, 2, 3, hair), box(2, -1, 5, 1, hair2)
        if "long" in on or "bob" in on:
            box(-1, 0, 2, 9 if "bob" in on else 7, hair), box(-1, 6, 2, 1, hair2)
    if "beard" in on:
        box(1, 6, 7, 3, hair), box(1, 4, 1, 2, hair)
    if face == "shut":
        box(4, 4, 1, 1, INK), box(6, 4, 1, 1, INK)
    else:
        box(4, 3, 1, 2, INK), box(6, 3, 1, 2, INK)
    if "glasses" in on:
        box(2, 3, 6, 2, INK), box(4, 3, 1, 1, WHITE), box(7, 3, 1, 1, WHITE)
    if "moustache" in on:
        box(4, 5, 5, 1, hair if "bald" not in on else shade(hair, 0.7))
    if face == "grin":
        box(4, 6, 4, 1, WHITE)
    elif face == "shout":
        box(5, 5, 2, 3, MOUTH)
    elif face == "shut":
        box(4, 7, 3, 1, MOUTH)
    for band, c in (("band_white", WHITE), ("band_red", RED), ("band_cyan", (57, 224, 255)), ("camera", (34, 36, 44))):
        if band in on:
            box(0, 1, 8, 1, c)
    if "camera" in on:
        box(4, -3, 6, 4, (52, 56, 68)), box(9, -2, 2, 2, BLUE), box(5, -3, 1, 1, RED)
    if "visor" in on:
        box(0, 1, 11, 1, k["cap"])
    if "cap" in on:
        box(0, -3, 8, 3, k["cap"]), box(7, -1, 4, 1, k["cap2"])
    if "cap_back" in on:
        box(0, -3, 8, 3, k["cap"]), box(-3, -1, 4, 1, k["cap2"])
    if "bucket" in on:
        box(1, -4, 6, 3, k["cap"]), box(-1, -1, 10, 1, k["cap2"])


def person(k, at=0, low=0, hop=0, legs=((-3, 0), (1, 0)), tip=0, nod=(0, 0), hand=(5, 1), deg=20, other=None, face="", ball=False, sweep=None):
    """One picture. `at` steps aside, `low` bends the knees, `hop` is off the ground; `legs` (x, lifted) of each foot;
    `tip` leans the shirt; `nod` moves the head; `hand` from the shoulder and the racket's `deg` (0 ahead, 90 up);
    `other` the free hand; `sweep` (from, to) the pale arc a hard stroke leaves behind."""
    im = Image.new("RGBA", (CELL, CELL), CLEAR)
    d = ImageDraw.Draw(im)
    x, y = FOOT[0] + at, FOOT[1] - hop
    w, skin, half = max(6, min(k["wide"], 9)), k["skin"], max(6, min(k["wide"], 9)) // 2
    tall = 5 + (k["tall"] > 0) - (k["tall"] < 0) - low

    def box(a, b, w_, h, c):
        d.rectangle((a, b, a + w_ - 1, b + h - 1), c)

    hip = y - tall - 1
    for i, (fx, lift) in enumerate(legs):
        c = skin if i else k["skin2"]
        box(x + fx, hip, 2, max(tall - lift, 1), c)
        box(x + fx, y - 1 - lift - (1 if tall > 3 else 0), 2, 1, k["sock"])
        box(x + fx, y - 1 - lift, 3, 1, WHITE if k["shoe"] == GREY else k["shoe"])
    if k["skirt"]:
        box(x - half - 1, hip - 1, w + 2, 2, k["low"]), box(x - half - 1, hip, 2, 1, k["low2"])
    else:
        box(x - half, hip - 1, w, 3, k["low"]), box(x - half, hip - 1, 2, 3, k["low2"])
    top = hip - 7
    neck = x + tip
    reach = (neck + 2, top + 1)

    def arm(p, c, bend=True):
        a, b = reach if bend else (neck - half + 1, top + 1)
        q = (a + p[0], b + p[1])
        n = max(abs(p[0]), abs(p[1]), 1)
        for i in range(n + 1):
            box(round(a + p[0] * i / n), round(b + p[1] * i / n), 2, 2, c)
        return q

    if other is not None:
        q = arm(other, k["skin2"], False)
        if ball:
            box(q[0], q[1] - 4, 3, 3, (228, 242, 58))
    for i in range(6):  # the shirt leans in two steps, block over block
        box(x - half + round(tip * (6 - i) / 6), top + i, w, 1, k["top"]), box(x - half + round(tip * (6 - i) / 6), top + i, 2, 1, k["top2"])
    head(d, k, neck - 4 + nod[0], top - 8 + nod[1], face)
    q = arm(hand, skin)
    if sweep:
        c = tuple(round(v * 0.5 + 127) for v in k["top"])
        for i in range(25):
            a = math.radians(sweep[0] + (sweep[1] - sweep[0]) * i / 24)
            px, py = round(reach[0] + math.cos(a) * 11), round(reach[1] - math.sin(a) * 11)
            box(px, py, 2 if i > 8 else 1, 2 if i > 8 else 1, c)
    a = math.radians(deg)
    ux, uy = math.cos(a), -math.sin(a)
    grip, bat = k["racket"], (round(q[0] + ux * 4), round(q[1] + uy * 4))
    box(round(q[0] + ux * 2), round(q[1] + uy * 2), 2, 2, NAVY)
    box(bat[0] - 2, bat[1] - 1, 6, 4, grip), box(bat[0] - 1, bat[1] - 2, 4, 6, grip), box(bat[0], bat[1], 2, 2, shade(grip, 0.7))
    return im


STAND = ((-3, 0), (1, 0))
WIDE = ((-5, 0), (3, 0))


def frames(k, mark):
    f = lambda **p: person(k, **p)  # noqa: E731
    out = [f(low=i in (1, 2), hand=(4, 2), deg=50, other=(3, 3)) for i in range(4)]  # ready, a small bounce
    for i in range(8):  # the run: the feet swap, the body hops
        s = [((-4, 0), (3, 2)), ((-2, 0), (1, 1)), ((0, 0), (-2, 2)), ((2, 0), (-4, 3))][i % 4]
        s = s if i < 4 else (s[1], s[0])
        out.append(f(hop=(0, 1, 1, 0)[i % 4], legs=s, tip=1, hand=(4 - (i % 4 == 2), 2 + i // 2 % 2), deg=40, other=((-2, 4), (0, 4), (2, 4), (4, 3))[i // 2]))
    out += [  # the drive
        f(low=1, legs=WIDE, tip=-1, hand=(-6, 1), deg=170, other=(4, 1)),
        f(low=1, legs=WIDE, tip=-2, hand=(-7, 3), deg=200, other=(5, 0)),
        f(low=1, legs=WIDE, tip=2, hand=(5, 2), deg=0, other=(-3, 2), face="shout", sweep=(-150, -10)),
        f(low=1, legs=WIDE, tip=2, hand=(3, -4), deg=110, other=(-4, 1), face="shout", sweep=(-70, 80)),
        f(legs=WIDE, tip=1, hand=(2, -3), deg=130, other=(2, 3)),
    ]
    out += [  # the volley
        f(legs=WIDE, hand=(4, -2), deg=80, other=(4, 1)),
        f(at=1, low=1, legs=WIDE, tip=2, hand=(6, 0), deg=40, other=(-2, 2), face="shout", sweep=(80, 10)),
        f(at=1, legs=WIDE, tip=1, hand=(5, 1), deg=10, other=(1, 3)),
    ]
    out += [  # the lob: right down, then up and up
        f(low=2, legs=WIDE, hand=(-4, 5), deg=220, other=(4, 1)),
        f(low=2, legs=WIDE, tip=1, hand=(1, 6), deg=-40, other=(4, 1), nod=(1, 0)),
        f(low=1, legs=WIDE, hand=(5, 2), deg=30, other=(-3, 2), nod=(0, -1), sweep=(-110, 10)),
        f(hand=(4, -6), deg=90, other=(-3, 3), nod=(-1, -1), sweep=(-30, 80)),
    ]
    out += [  # the smash
        f(low=2, legs=WIDE, tip=-1, hand=(-5, -2), deg=130, other=(4, -5), nod=(-1, -1)),
        f(hop=4, legs=((-4, 1), (1, 2)), tip=-2, hand=(-4, -5), deg=200, other=(5, -6), nod=(-1, -1)),
        f(hop=6, legs=((-4, 2), (0, 2)), hand=(3, -7), deg=80, other=(3, 1), face="shout", nod=(0, -1), sweep=(170, 80)),
        f(hop=3, legs=((-4, 1), (2, 0)), tip=2, hand=(6, -1), deg=-20, other=(-3, 2), face="shout", sweep=(120, -10)),
        f(low=2, legs=WIDE, tip=2, hand=(4, 5), deg=-60, other=(-3, 1)),
    ]
    out += [  # joy
        f(low=2, hand=(4, 1), deg=60, other=(-3, 1), face="grin"),
        f(hop=5, legs=((-4, 1), (2, 1)), hand=(4, -7), deg=80, other=(-4, -7), face="grin"),
        f(hop=8, legs=((-5, 2), (3, 2)), hand=(4, -8), deg=100, other=(-5, -8), face="grin", nod=(0, -1)),
        f(hop=3, hand=(5, -6), deg=60, other=(-4, -6), face="grin"),
    ]
    out += [  # sad: the head drops onto the shirt, then a hand on it
        f(hand=(1, 5), deg=-80, other=(0, 5), face="shut", nod=(1, 1)),
        f(tip=1, hand=(1, 5), deg=-80, other=(1, 5), face="shut", nod=(2, 3)),
        f(hand=(1, 5), deg=-80, other=(1, -6), face="shut", nod=(1, 1)),
    ]
    out += [f(**p) for p in mark]
    out += [f(legs=WIDE, hand=(-5, 3), deg=200, other=(7, 1), ball=True), f(low=1, legs=WIDE, tip=-1, hand=(-6, 1), deg=170, other=(7, 1))]
    return out


MARKS = {  # what each does with a won point, two pictures
    "flex": [dict(hand=(5, -4), deg=110, other=(-5, -4), face="shout"), dict(low=1, hand=(4, -5), deg=120, other=(-4, -5), face="grin")],
    "thumb": [dict(hand=(2, 5), deg=-70, other=(7, -2), face="grin"), dict(hand=(2, 5), deg=-70, other=(8, -4), face="grin", nod=(0, -1))],
    "selfie": [dict(hand=(1, 5), deg=-80, other=(8, -5), face="grin", nod=(1, 0)), dict(legs=((-4, 2), (1, 0)), hand=(1, 5), deg=-80, other=(9, -6), face="grin", tip=-1, nod=(0, -1))],
    "nod": [dict(hand=(3, -1), deg=80, other=(0, 5), face="shut", nod=(0, 1)), dict(hand=(3, -1), deg=80, other=(0, 5))],
    "look": [dict(hand=(5, 0), deg=60, other=(6, 1), nod=(1, 1)), dict(hand=(5, 0), deg=60, other=(6, 1), nod=(1, 2), face="shut")],
}  # fmt: skip
MARK_OF = {"kasia": "thumb", "tomek": "thumb", "seba": "flex", "mati": "flex", "halina": "nod", "heniek": "nod", "oliwka": "selfie",
           "kamerzysta": "selfie", "prezes": "look", "zbyszek": "nod", "bartek": "flex"}  # fmt: skip


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    only = [a[7:].split(",") for a in sys.argv[1:] if a.startswith("--only=")]
    out = Path(args[0]) if args else Path(__file__).resolve().parents[2] / "game/art/padel_px"
    out.mkdir(parents=True, exist_ok=True)
    total = sum(n for _, n in MOVES)
    for who, k in PEOPLE.items():
        if only and who not in only[0]:
            continue
        pics = frames(k, MARKS[MARK_OF.get(who, "thumb")])
        assert len(pics) == total
        sheet = Image.new("RGBA", (CELL * COLS, CELL * -(-total // COLS)), CLEAR)
        for i, im in enumerate(pics):
            sheet.paste(im, (i % COLS * CELL, i // COLS * CELL))
        sheet.save(out / f"{who}.png")
    print(f"players: {len(PEOPLE)} people, {total} pictures each, in {out}")


if __name__ == "__main__":
    main()
