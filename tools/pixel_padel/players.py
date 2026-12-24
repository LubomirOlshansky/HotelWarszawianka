"""Draws the pixel padel's players (game/scripts/padel_px/): one sheet a person, 40 pictures of 64 x 64, from joints.

usage: python3 tools/pixel_padel/players.py [OUTDIR] [--only=id,id]      (default game/art/padel_px)

The style is the pixel scenes' (skill pixel-scene, tools/pixel_scenes/draw.py): its palette, two tones a surface, one
dark line round the figure, nothing turned or smoothed after drawing. Everybody faces right; the game mirrors them.
The feet stand at FOOT in each picture. The order of the pictures is MOVES, and game/scripts/padel_px/figures.gd has the
same list (check_padel.gd compares them through the sheet's size). Needs numpy and Pillow; never run by the game or CI.
"""

import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "pixel_scenes"))
from draw import BLUE, BLUE2, CLEAR, GOLD, GREY, GREY2, INK, ORANGE, PINK, RED, RED2, SKIN, SKIN2, WHITE, Sprite, shade, turn  # noqa: E402
from PIL import Image  # noqa: E402

CELL, COLS, FOOT = 64, 8, (30, 58)
MOVES = [("idle", 4), ("run", 8), ("drive", 5), ("volley", 3), ("lob", 4), ("smash", 5), ("joy", 4), ("sad", 3), ("mark", 2), ("serve", 2)]
ORANGE2, LEMON, LEMON2 = (206, 78, 30), (255, 226, 84), (218, 168, 40)
CYAN, CYAN2 = (39, 196, 220), (24, 132, 172)
NAVY, NAVY2 = (42, 48, 84), (30, 34, 62)
MOUTH = (122, 34, 52)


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


def head(s, k, x, y, face):
    """The head, `x`, `y` its top left corner: 9 wide, 9 high, seen a little from the front, facing right."""
    on, hair, hair2 = k["head"], k["hair"], k["hair2"]
    if "bun" in on:
        s.box(x - 4, y - 3, 5, 5, hair), s.box(x - 4, y + 1, 4, 1, hair2)
    if "tail" in on:
        s.box(x - 3, y, 3, 3, hair), s.box(x - 5, y + 2, 3, 6, hair), s.box(x - 5, y + 7, 2, 3, hair2)
    s.box(x, y, 9, 9, k["skin"])
    s.box(x + 1, y + 8, 7, 1, k["skin2"]), s.box(x, y + 5, 2, 3, k["skin2"])
    s.box(x + 9, y + 4, 1, 2, k["skin"])  # the nose
    if "bald" in on:
        s.box(x, y - 1, 8, 1, k["skin"]), s.box(x + 5, y - 1, 2, 1, WHITE)
        s.box(x - 1, y + 2, 3, 5, hair), s.box(x - 1, y + 5, 2, 2, hair2)
    elif "curls" in on:
        for i, (a, b) in enumerate(((-2, 6), (-3, 3), (-3, 0), (-1, -3), (2, -4), (5, -3), (7, -1), (-1, 0), (0, 3))):
            s.box(x + a, y + b, 3, 3, hair if i % 2 else hair2)
        s.box(x + 1, y - 1, 7, 2, hair)
    else:
        s.box(x, y - 2, 9, 3, hair), s.box(x - 1, y - 1, 3, 7, hair)
        s.box(x - 1, y + 4, 2, 2, hair2)
        if "quiff" in on:
            s.box(x + 3, y - 4, 6, 3, hair), s.box(x + 8, y - 3, 2, 3, hair), s.box(x + 3, y - 2, 5, 1, hair2)
        if "long" in on or "bob" in on:
            s.box(x - 1, y + 5, 3, 4 if "bob" in on else 2, hair), s.box(x + 7, y, 2, 2, hair)
        if "bob" in on:
            s.box(x - 2, y, 2, 8, hair), s.box(x - 2, y + 7, 3, 2, hair2)
    if "beard" in on:
        s.box(x + 2, y + 6, 7, 4, hair), s.box(x + 1, y + 5, 2, 3, hair)
    # The face.
    if face == "shut":
        s.box(x + 5, y + 4, 3, 1, INK)
    else:
        s.box(x + 6, y + 3, 1, 2, INK)
    if "glasses" in on:
        s.box(x + 4, y + 2, 5, 1, INK), s.box(x + 4, y + 5, 5, 1, INK), s.box(x + 4, y + 3, 1, 2, INK), s.box(x + 8, y + 3, 1, 2, INK), s.box(x + 1, y + 3, 3, 1, INK)
    if "moustache" in on:
        s.box(x + 5, y + 6, 5, 1, hair if "bald" not in on else GREY)
    if face == "grin":
        s.box(x + 4, y + 7, 4, 2, MOUTH), s.box(x + 4, y + 7, 4, 1, WHITE)
    elif face == "shout":
        s.box(x + 5, y + 6, 3, 3, MOUTH), s.box(x + 5, y + 6, 3, 1, WHITE)
    elif "moustache" not in on:
        s.box(x + 6, y + 7, 2, 1, (150, 74, 62))
    # What is worn.
    for band, c, c2 in (("band_white", WHITE, GREY), ("band_red", RED, RED2), ("band_cyan", (57, 224, 255), BLUE2), ("camera", (34, 36, 52), INK)):
        if band in on:
            s.box(x - 1, y, 10, 2, c), s.box(x - 1, y, 2, 2, c2)
    if "camera" in on:
        s.box(x + 5, y - 3, 6, 4, (58, 62, 84)), s.box(x + 10, y - 2, 2, 2, BLUE), s.box(x + 5, y - 3, 1, 1, RED)
    if "visor" in on:
        s.box(x - 1, y, 10, 2, k["cap"]), s.box(x + 8, y + 1, 5, 1, k["cap"])
    if "cap" in on:
        s.box(x - 1, y - 3, 10, 4, k["cap"]), s.box(x, y - 4, 8, 1, k["cap"]), s.box(x + 8, y, 5, 1, k["cap2"]), s.box(x - 1, y - 1, 2, 2, k["cap2"])
    if "cap_back" in on:
        s.box(x - 1, y - 3, 10, 4, k["cap"]), s.box(x, y - 4, 8, 1, k["cap"]), s.box(x - 5, y, 5, 1, k["cap2"]), s.box(x + 5, y, 3, 1, hair)
    if "bucket" in on:
        s.box(x, y - 4, 8, 3, k["cap"]), s.box(x - 2, y - 1, 13, 1, k["cap"]), s.box(x - 2, y, 13, 1, k["cap2"]), s.box(x, y - 2, 8, 1, k["cap2"])


def racket(s, k, wrist, deg, flat=False):
    """A padel racket along `deg` from the wrist: a short grip, a round face with holes; `flat` seen on its edge."""
    s.limb(wrist, turn(wrist, deg, 3), 2, INK if k["racket"] != INK else GREY2)
    c = turn(wrist, deg, 7)
    x, y = round(c[0]), round(c[1])
    if flat:
        s.limb(turn(wrist, deg, 4), turn(wrist, deg, 11), 3, k["racket"])
        return
    face, rim = (k["racket"], shade(k["racket"], 0.7)) if k["racket"] != INK else ((70, 74, 98), (48, 52, 72))
    s.box(x - 2, y - 4, 5, 9, face), s.box(x - 4, y - 2, 9, 5, face), s.box(x - 3, y - 3, 7, 7, face)
    s.box(x - 3, y + 3, 7, 1, rim), s.box(x - 2, y + 4, 5, 1, rim)
    for a, b in ((-1, -2), (1, -2), (-2, 0), (0, 0), (2, 0), (-1, 2), (1, 2)):
        s.box(x + a, y + b, 1, 1, rim)


def person(k, hip, lean, near, far, arm, rack, arm2, face="", nod=(0, 0), flat=False, behind=False, ball=False):
    """`hip`: how far it is off its place (x, y); legs (thigh, shin), arms (upper, fore) and the racket in degrees."""
    s = Sprite()
    leg = 7 + k["tall"] * 0.5
    # The lower foot stands on the ground however the knees bend; a negative hip[1] is a jump.
    deep = max(leg * (math.cos(math.radians(a)) + math.cos(math.radians(b))) for a, b in (near, far))
    h = (90 + hip[0], 65 - deep + min(hip[1], 0))
    neck = turn(h, 180 - lean, 12)
    sh = turn(h, 180 - lean, 10)
    w = k["wide"]

    def limb(a, k_):
        knee = turn(h, a[0], leg)
        foot = turn(knee, a[1], leg)
        s.limb(h, knee, 4, shade(k["skin"], k_))
        s.limb(knee, foot, 3, shade(k["skin"], k_))
        s.limb(turn(knee, a[1], leg * 0.45), foot, 3, shade(k["sock"], k_))
        s.limb(turn(foot, a[1] - 90, 1), turn(foot, a[1] + 90, 4), 3, shade(k["shoe"], k_))
        if not k["skirt"]:
            s.limb(h, turn(h, a[0], leg * 0.62), 6, k["low"] if k_ == 1.0 else k["low2"])

    def hand(a, k_):
        el = turn(sh, a[0], 6)
        wr = turn(el, a[1], 6)
        s.limb(sh, el, 3, shade(k["skin"], k_)), s.limb(el, wr, 2, shade(k["skin"], k_))
        s.limb(sh, turn(sh, a[0], 4), 4, k["top2"] if k_ < 1.0 else k["top"])
        s.box(wr[0] - 1, wr[1] - 1, 3, 3, shade(k["skin"], k_))
        return wr

    wr2 = hand(arm2, 0.8)
    if ball:
        s.box(wr2[0] - 1, wr2[1] - 4, 3, 3, (228, 242, 58))
    if behind:
        wr = hand(arm, 1.0)
        racket(s, k, wr, rack, flat)
    limb(far, 0.76)
    limb(near, 1.0)
    # The body: two tones, the back in the shade.
    lo, hi = turn(h, 180 - lean, w / 2), turn(h, 180 - lean, 12 - w / 2)
    if w >= 8:  # a wide back is still as tall
        s.limb(turn(h, 180 - lean, 3), turn(h, 180 - lean, 10), 4, k["top"])
    s.limb(lo, hi, w, k["top"])
    back = max(2, w // 3)
    off = -(w - back) / 2
    lo2, hi2 = turn(h, 180 - lean, back / 2), turn(h, 180 - lean, 12 - back / 2)
    s.limb((lo2[0] + off, lo2[1]), (hi2[0] + off, hi2[1]), back, k["top2"])
    if w >= 9:  # a belly
        m = turn(h, 180 - lean, 3)
        s.box(m[0] + w / 2 - 1, m[1] - 2, 2, 5, k["top"])
    if k["skirt"]:
        s.poly([(h[0] - w / 2, h[1] - 2), (h[0] + w / 2, h[1] - 2), (h[0] + w / 2 + 2, h[1] + 4), (h[0] - w / 2 - 2, h[1] + 4)], k["low"])
        s.box(h[0] - w / 2 - 2, h[1] + 4, w + 4, 1, k["low2"])
    else:
        s.box(h[0] - w / 2, h[1] - 1, w, 3, k["low"])
    s.limb(neck, turn(h, 180 - lean, 13), 4, k["skin2"])
    head(s, k, round(neck[0]) - 4 + nod[0], round(neck[1]) - 9 + nod[1], face)
    if not behind:
        wr = hand(arm, 1.0)
        racket(s, k, wr, rack, flat)
    im = Image.new("RGBA", (192, 88), CLEAR)
    s.put(im)
    return im.crop((90 - FOOT[0], 66 - FOOT[1], 90 - FOOT[0] + CELL, 66 - FOOT[1] + CELL))


def stride(p):
    """One moment of a run: both legs, how low the body is (lowest as each foot lands)."""
    legs = []
    for q in (p, p + 0.5):
        a = q * math.tau
        th = 10 + 42 * math.sin(a)
        legs.append((th, th - 10 - 80 * max(0.0, math.cos(a + 0.35))))
    return legs[0], legs[1], round(2 * abs(math.sin(p * math.tau)))


def frames(k, mark):
    ready = dict(near=(38, -26), far=(-8, -38))
    out = []
    for i in range(4):  # ready: knees bent, the racket up in front, a small bounce
        low = [2, 3, 3, 2][i]
        out.append(person(k, (0, low), 14, **ready, arm=(38, 100 - low * 3), rack=128, arm2=(58, 118)))
    for i in range(8):
        near, far, low = stride(i / 8)
        sw = 34 * math.sin(i / 8 * math.tau)
        out.append(person(k, (0, low), 16, near, far, arm=(-20 - sw * 0.6, 52 - sw), rack=96 - sw, arm2=(20 + sw, 104 + sw)))
    wide = dict(near=(48, 4), far=(-34, -40))
    out += [  # the drive: back, further back, the hit in front, over the shoulder, home
        person(k, (-1, 2), 4, **ready, arm=(-50, -66), rack=-120, arm2=(70, 88)),
        person(k, (-2, 3), -4, near=(40, -10), far=(-20, -44), arm=(-80, -88), rack=-140, arm2=(84, 92)),
        person(k, (2, 3), 16, **wide, arm=(64, 84), rack=92, arm2=(-20, 40), face="shout"),
        person(k, (3, 3), 22, **wide, arm=(116, 160), rack=200, arm2=(-40, 10), face="shout", behind=True),
        person(k, (1, 2), 14, **ready, arm=(80, 130), rack=170, arm2=(20, 90)),
    ]
    out += [  # the volley: short, in front of the face
        person(k, (0, 2), 6, **ready, arm=(20, 140), rack=168, arm2=(70, 110)),
        person(k, (3, 2), 18, near=(56, 10), far=(-28, -34), arm=(78, 96), rack=120, arm2=(10, 70), face="shout"),
        person(k, (2, 2), 16, near=(50, 0), far=(-24, -36), arm=(66, 80), rack=84, arm2=(20, 80)),
    ]
    out += [  # the lob: down behind, under the ball, up after it
        person(k, (-1, 4), 10, near=(56, -30), far=(-10, -60), arm=(-46, -40), rack=-60, arm2=(70, 100)),
        person(k, (0, 5), 20, near=(66, -26), far=(-14, -66), arm=(8, 14), rack=24, arm2=(50, 80)),
        person(k, (1, 3), 12, near=(52, -10), far=(-22, -46), arm=(66, 80), rack=70, arm2=(-10, 40)),
        person(k, (1, 0), 0, near=(24, -6), far=(-20, -28), arm=(130, 160), rack=170, arm2=(-20, 20), nod=(-1, -1), behind=True),
    ]
    out += [  # the smash: load, up with the racket behind the back, the hit at the top, down across, landing
        person(k, (-1, 4), -6, near=(50, -36), far=(-4, -60), arm=(-60, -150), rack=-170, arm2=(130, 160), nod=(0, -1)),
        person(k, (0, -3), -16, near=(20, -50), far=(-26, -80), arm=(-120, -20), rack=-30, arm2=(150, 170), nod=(0, -1), behind=True),
        person(k, (1, -4), 4, near=(10, -40), far=(-30, -70), arm=(150, 160), rack=150, arm2=(60, 20), face="shout", nod=(-1, -1), behind=True),
        person(k, (2, -2), 28, near=(50, -10), far=(-20, -50), arm=(100, 76), rack=50, arm2=(-30, 30), face="shout"),
        person(k, (2, 3), 26, near=(58, -4), far=(-30, -50), arm=(40, 10), rack=-10, arm2=(-20, 50)),
    ]
    out += [  # joy: down, up with both arms, higher, down
        person(k, (0, 4), 10, near=(52, -34), far=(4, -52), arm=(20, 100), rack=130, arm2=(20, 110), face="grin"),
        person(k, (0, -5), 0, near=(20, -30), far=(-14, -46), arm=(130, 160), rack=165, arm2=(-130, -160), face="grin", behind=True),
        person(k, (0, -8), -4, near=(34, -60), far=(-6, -80), arm=(136, 170), rack=180, arm2=(-136, -170), face="grin", nod=(0, -1), behind=True),
        person(k, (0, -3), 0, near=(16, -14), far=(-14, -26), arm=(120, 164), rack=150, arm2=(-120, -160), face="grin", behind=True),
    ]
    out += [  # sad: the shoulders drop, then a hand to the head
        person(k, (0, 1), 12, near=(10, 2), far=(-8, -8), arm=(4, 14), rack=10, arm2=(4, 10), face="shut", nod=(1, 2)),
        person(k, (0, 1), 18, near=(10, 2), far=(-8, -8), arm=(8, 10), rack=4, arm2=(6, 8), face="shut", nod=(2, 3)),
        person(k, (0, 1), 8, near=(10, 2), far=(-8, -8), arm=(4, 12), rack=8, arm2=(118, 210), face="shut", nod=(1, 1)),
    ]
    out += [person(k, **p) for p in mark]
    out += [  # the serve: the ball in the other hand, then let go
        person(k, (0, 1), 8, near=(26, -10), far=(-14, -22), arm=(-30, -20), rack=-50, arm2=(50, 80), ball=True),
        person(k, (0, 2), 12, near=(34, -14), far=(-14, -30), arm=(-64, -60), rack=-90, arm2=(40, 56)),
    ]
    return out


STAND = dict(near=(12, 2), far=(-12, -8))
MARKS = {  # what each does with a won point, two pictures
    "flex": [dict(hip=(0, 1), lean=0, **STAND, arm=(100, 190), rack=200, arm2=(-100, -190), face="shout"), dict(hip=(0, 2), lean=-4, **STAND, arm=(96, 176), rack=190, arm2=(-96, -176), face="grin")],
    "thumb": [dict(hip=(0, 1), lean=2, **STAND, arm=(4, 14), rack=20, arm2=(70, 130), face="grin"), dict(hip=(0, 1), lean=6, **STAND, arm=(4, 14), rack=20, arm2=(80, 140), face="grin")],
    "selfie": [dict(hip=(0, 1), lean=-6, **STAND, arm=(8, 20), rack=20, arm2=(110, 130), face="grin", nod=(0, -1)), dict(hip=(0, 1), lean=-10, near=(12, 2), far=(-10, -60), arm=(8, 30), rack=40, arm2=(116, 136), face="grin", nod=(0, -1))],
    "nod": [dict(hip=(0, 1), lean=4, **STAND, arm=(40, 120), rack=150, arm2=(4, 10), face="shut", nod=(1, 1)), dict(hip=(0, 1), lean=2, **STAND, arm=(40, 124), rack=156, arm2=(4, 10))],
    "look": [dict(hip=(0, 1), lean=8, **STAND, arm=(50, 96), rack=130, arm2=(60, 100), nod=(1, 1)), dict(hip=(0, 1), lean=10, **STAND, arm=(54, 100), rack=134, arm2=(64, 104), nod=(1, 2), face="shut")],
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
