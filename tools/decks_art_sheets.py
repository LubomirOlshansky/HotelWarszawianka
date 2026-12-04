"""Draws the sprite sheets of Za deckami, the DJ game in Smoła (docs/design/smola-decks.md section 14,
the pixel-art glow-up of 2026-12-04, F's look A: a lit crowd in a concrete club).

Usage: python3 -I tools/decks_art_sheets.py [--out=game/art/club_decks]

The view's canvas is 216 layout rows drawn at 2 fine px a layout px (432 rows, decks_match.gd FINE);
every sprite here is in fine px, drawn 1:1. The dancers, Mati, Pan Kołek and the bartender are ray cast
with tools/chair_art_sheets.py's caster (ellipsoids, capsules and boxes, four tones of one palette, an
outline), facing the booth; the room, the lights and the desk are drawn in 2D. All original art (CC
BY-NC project art), the same on every run.

Writes three sheets and game/data/decks_art.json (each sprite's rect [x, y, w, h] and, for the people,
the foot's pivot inside it [px, py]), read by game/scripts/decks_art.gd:
  crowd.png  10 looks x 5 poses (bob, up, pump, clap, phone) x the four crowd rows, each row at its own
             size and darkness (the back rows sit in the dark), and a rim mask for each (white where
             the truss's light catches the top and the shoulders; tinted live by the room's colour);
             Mati (cover, bob, up), Pan Kołek (shades, eyes), the bartender, a monitor wedge
  room.png   the concrete wall tile, the floor tile, a pillar, the truss tile, a moving head, the neon
             SMOŁA sign with its glow, the no-photo sticker, two posters, a red LED bar, the bar
             (bottles, counter, its amber light), a monitor wedge, the beam slices (one per width,
             dithered), the floor pool and the haze tile (white, tinted live)
  desk.png   the brushed-metal tile, the player (body, screen, platter, CUE and PLAY), the platter's
             label disc, the mixer panel (cropped live to the zone's width) and its right edge, the
             pitch panel, the crossfader cap, the pitch cap

Each sheet has a 4 x 4 white block (`white`) for the view's flat rects.

Standard library only. Colours from game/scripts/pixel_kit.gd's tokens (chair_art_sheets.tokens).
"""

import json
import math
import os
import random
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import chair_art_sheets as C  # noqa: E402
from chair_art_sheets import Ell, Cap, Box, render, ramp, mix, hexc, K, INK  # noqa: E402

ROOT = C.ROOT
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]

# The crowd's rows (decks_match.gd ROWS_*: foot rows in layout px; here the size in caster scale and
# how far each row sits in the dark, back to front).
ROW_SCALE = [1.0, 1.22, 1.5, 1.8]
ROW_DARK = [0.72, 0.55, 0.35, 0.15]
DARK_TINT = (10, 10, 16)
POSES = ["bob", "up", "pump", "clap", "phone"]
# The ravers (F, 2026-12-04: "they don't look like ravers"): a Berlin-and-Smolna techno floor, mostly black,
# tank tops and bare arms, harness straps, bucket hats and backwards caps, shades in the dark, bleached
# and dyed hair, a few neon tops and glow sticks. top: tank (bare arms), tee, crop (bare arms and
# midriff), mesh (dark net over skin); hat: bucket, cap (backwards), band (a bandana) or None; glow: the
# stick's colour (drawn unlit by the rows' dark, so it reads as light) or None.
GLOW = {"green": (90, 255, 120), "pink": (255, 70, 220), "cyan": (70, 225, 255), "yellow": (255, 236, 90)}
LOOKS = [
    # The Berlin techno-club look (F, after the mini-games reel): black on black, black shades on
    # eight of ten, harnesses and mesh; colour only from hair, a glow stick or one white tee.
    dict(top="tank", col="#121214", legs="#16171c", hair="#202022", sk=0, style="buzz", hat=None, shades=True, harness=True, glow="green"),
    dict(top="crop", col="#121214", legs="#121214", hair="#1a1a1c", sk=1, style="long", hat="bucket", shades=True, harness=False, glow="pink"),
    dict(top="tee", col="#e9e9e4", legs="#1c1e26", hair="#3a2618", sk=2, style="short", hat="cap", shades=False, harness=False, glow=None),
    dict(top="mesh", col="#0e0e10", legs="#16171c", hair="#efe6c4", sk=0, style="buzz", hat=None, shades=True, harness=True, glow=None),
    dict(top="tank", col="#151518", legs="#121214", hair="#1a1a1c", sk=3, style="bun", hat=None, shades=True, harness=True, glow="cyan"),
    dict(top="mesh", col="#0e0e10", legs="#121214", hair="#ff6ad5", sk=1, style="bob", hat=None, shades=True, harness=False, glow=None),
    dict(top="tee", col="#121214", legs="#2a2d36", hair="#202022", sk=2, style="short", hat="bucket", shades=True, harness=False, glow="yellow"),
    dict(top="tank", col="#121214", legs="#1c1e26", hair="#4a2e1a", sk=3, style="mullet", hat="band", shades=False, harness=False, glow=None),
    dict(top="crop", col="#121214", legs="#121214", hair="#e2c060", sk=0, style="long", hat=None, shades=True, harness=True, glow="green"),
    dict(top="mesh", col="#0e0e10", legs="#0e0e10", hair="#0e0e10", sk=1, style="bald", hat=None, shades=True, harness=True, glow="pink"),
]
BAR_LOOK = ("#141416", "#1c1e26", "HAIR_BK", 0, "short", None)
MATI_LOOK = ("#7a3aa8", "#262a36", "HAIR_BR", 1, "short", None)
MATI_SCALE = 2.16
KOLEK_SCALE = 1.77
BAR_SCALE = 0.7


def hx(h):
    return hexc(h)[:3]


# --- an RGBA canvas ------------------------------------------------------------------------------------

class Img:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.px = [[(0, 0, 0, 0)] * w for _ in range(h)]

    def put(self, x, y, c, a=1.0):
        x, y = int(x), int(y)
        if not (0 <= x < self.w and 0 <= y < self.h) or a <= 0:
            return
        c = tuple(c[:3]) + ((c[3] if len(c) > 3 else 255),)
        ca = c[3] / 255.0 * min(1.0, a)
        o = self.px[y][x]
        oa = o[3] / 255.0
        na = ca + oa * (1 - ca)
        if na <= 0:
            return
        rgb = tuple(int((c[i] * ca + o[i] * oa * (1 - ca)) / na) for i in range(3))
        self.px[y][x] = rgb + (int(round(na * 255)),)

    def rect(self, x, y, w, h, c, a=1.0):
        for yy in range(int(round(y)), int(round(y + h))):
            for xx in range(int(round(x)), int(round(x + w))):
                self.put(xx, yy, c, a)

    def dith(self, x, y, c, a, levels=4):
        """Alpha quantised by the 4x4 Bayer matrix: pixel-art light."""
        q = max(0.0, a) * levels
        base = math.floor(q)
        if BAYER[int(y) % 4][int(x) % 4] / 16.0 < q - base:
            base += 1
        if base > 0:
            self.put(x, y, c, base / levels)

    def disc(self, cx, cy, r, c, a=1.0, ry=None):
        ry = ry or r
        for yy in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for xx in range(int(cx - r) - 1, int(cx + r) + 2):
                if ((xx + 0.5 - cx) / r) ** 2 + ((yy + 0.5 - cy) / ry) ** 2 <= 1:
                    self.put(xx, yy, c, a)

    def blit(self, x0, y0, cell):
        for y, row in enumerate(cell):
            for x, c in enumerate(row):
                if c[3] > 0:
                    self.put(x0 + x, y0 + y, c)

    def rows(self):
        return self.px


# --- the font (pixel_font.gd's glyphs) ------------------------------------------------------------

_SRC = open(os.path.join(ROOT, "game", "scripts", "pixel_font.gd"), encoding="utf-8").read()
GL = {m.group(1): re.findall(r'"([.#]+)"', m.group(2))
      for m in re.finditer(r'"(.)": \[((?:"[.#]+",? ?)+)\]', _SRC)}
ACC = {"Ą": ("A", "og"), "Ć": ("C", "ac"), "Ę": ("E", "og"), "Ń": ("N", "ac"), "Ó": ("O", "ac"),
       "Ś": ("S", "ac"), "Ź": ("Z", "ac"), "Ż": ("Z", "dot")}


def text_w(s, k=1):
    w = 0
    for ch in s.upper():
        if ch == " ":
            w += 3 * k
            continue
        g = GL.get(ACC.get(ch, (ch,))[0]) or GL["?"]
        w += (len(g[0]) + 1) * k
    return w - k


def text(img, s, x, y, c, k=1, centre=False):
    if centre:
        x -= text_w(s, k) / 2
    x = int(round(x))
    for ch in s.upper():
        if ch == " ":
            x += 3 * k
            continue
        b, mk = ACC.get(ch, (ch, None))
        g = GL.get(b) or GL["?"]
        for gy, row in enumerate(g):
            for gx, bit in enumerate(row):
                if bit == "#":
                    img.rect(x + gx * k, y + gy * k, k, k, c)
        if mk == "ac":
            img.rect(x + 2 * k, y - 2 * k, k, k, c)
            img.rect(x + 3 * k, y - 3 * k, k, k, c)
        elif mk == "dot":
            img.rect(x + 2 * k, y - 2 * k, k, k, c)
        elif mk == "og":
            img.rect(x + 3 * k, y + 7 * k, k, k, c)
        x += (len(g[0]) + 1) * k


# --- a shelf packer -----------------------------------------------------------------------------------

class Pack:
    def __init__(self, width):
        self.width = width
        self.items = []  # (name, cell rows, w, h, pivot)

    def add(self, name, cell, pivot=None):
        h = len(cell)
        w = len(cell[0]) if h else 0
        self.items.append((name, cell, w, h, pivot))

    def add_img(self, name, img, pivot=None):
        self.add(name, img.px, pivot)

    def save(self, path, meta, key):
        order = sorted(self.items, key=lambda it: -it[3])
        x = y = shelf = 0
        placed = []
        for name, cell, w, h, pivot in order:
            if x + w > self.width:
                x = 0
                y += shelf + 1
                shelf = 0
            placed.append((name, cell, x, y, w, h, pivot))
            x += w + 1
            shelf = max(shelf, h)
        total_h = y + shelf
        sheet = C.Sheet(self.width, total_h)
        out = {}
        for name, cell, x, y, w, h, pivot in placed:
            for yy, row in enumerate(cell):
                for xx, c in enumerate(row):
                    if c[3] > 0:
                        sheet.px[y + yy][x + xx] = c
            out[name] = [x, y, w, h] + (list(pivot) if pivot is not None else [])
        sheet.save(path)
        meta[key] = {"size": [self.width, total_h], "rects": out}
        return self.width, total_h


def trim(cell, pivot):
    """The cell cut to its pixels, the pivot moved with it."""
    h = len(cell)
    w = len(cell[0])
    ys = [y for y in range(h) if any(c[3] for c in cell[y])]
    xs = [x for x in range(w) if any(cell[y][x][3] for y in range(h))]
    if not ys:
        return [[(0, 0, 0, 0)]], (0, 0)
    x0, x1, y0, y1 = xs[0], xs[-1] + 1, ys[0], ys[-1] + 1
    return [row[x0:x1] for row in cell[y0:y1]], (pivot[0] - x0, pivot[1] - y0)


# --- the people ---------------------------------------------------------------------------------------

def dancer(look, pose):
    """One of the crowd facing the booth: model +x towards the camera (rendered at heading 90 deg)."""
    shirt_h, pants_h, hair_k, sk, style, extra = look
    shirt = ramp(hexc(shirt_h))
    pants = ramp(hexc(pants_h))
    hair = ramp(K[hair_k])
    skin = ramp(K["SKIN"][sk])
    eye = mix(INK, (0, 0, 0, 255), 0.3)
    p = []
    for s in (-1, 1):
        p.append(Cap((0, s * 2.6, 1.5), (0, s * 2.4, 11), 2.2, pants, 8))
        p.append(Ell((1.2, s * 2.8, 1.0), (3.0, 1.8, 1.3), ramp(hexc("#0c0c0e")), 9))
    p.append(Ell((-0.3, 0, 19.5), (4.0, 6.0, 8.5), shirt, 1))
    p.append(Cap((0, 0, 26), (0.3, 0, 28.5), 1.8, skin, 3))
    hz = 32.0
    p.append(Ell((0.4, 0, hz), (5.0, 4.8, 5.4), skin, 3))
    if style == "short":
        p.append(Ell((-0.6, 0, hz + 2.0), (5.2, 5.2, 4.2), hair, 4))
    elif style == "long":
        p.append(Ell((-0.8, 0, hz + 1.5), (5.4, 5.6, 4.8), hair, 4))
        p.append(Ell((-2.2, 0, hz - 4.0), (3.0, 6.0, 6.0), hair, 4))
    elif style == "buzz":
        p.append(Ell((-0.2, 0, hz + 1.6), (5.1, 5.0, 4.2), hair, 4))
    elif style == "bun":
        p.append(Ell((-0.6, 0, hz + 1.8), (5.2, 5.2, 4.2), hair, 4))
        p.append(Ell((-1.5, 0, hz + 6.5), (2.4, 2.4, 2.2), hair, 4))
    elif style == "cap":
        capc = ramp(hexc("#d8d8d0"))
        p.append(Ell((-0.4, 0, hz + 2.4), (5.3, 5.3, 3.8), capc, 4))
        p.append(Box((2.5, -4.0, hz + 1.4), (7.5, 4.0, hz + 2.2), capc, 4))
    elif style == "bob":
        p.append(Ell((-0.6, 0, hz + 1.0), (5.6, 6.0, 5.4), hair, 4))
    if extra == "shades":
        p.append(Box((4.6, -4.0, hz - 0.2), (5.6, 4.0, hz + 1.4), ramp(hexc("#050506")), 5))
    else:
        for s in (-1, 1):
            p.append(Ell((5.0, s * 1.9, hz + 0.2), (0.6, 0.7, 0.9), eye, 5))
    arms = {
        "bob": [((3, -6.5, 15), (6.5, -4.5, 19)), ((3, 6.5, 15), (6.5, 4.5, 19))],
        "up": [((0, -8.5, 30), (1, -9, 40)), ((0, 8.5, 30), (1, 9, 40))],
        "pump": [((3, -6.5, 15), (6.5, -4.5, 19)), ((1, 8.5, 30), (2, 7.5, 40))],
        "phone": [((3, -6.5, 15), (6.5, -2.5, 21)), ((3, 6.5, 15), (6.5, 2.5, 21))],
        "clap": [((2, -8, 30), (3, -1.6, 40)), ((2, 8, 30), (3, 1.6, 40))],
        # Mati in a cold room: a hand over his eyes.
        "cover": [((3, -6.5, 15), (6.5, -4.5, 19)), ((4, 6.0, 24), (6.2, 0.0, 32.2))],
    }[pose]
    for side, (el, hand) in zip((-1, 1), arms):
        g = 6 if side < 0 else 7
        sh_ = (-0.3, side * 5.6, 25.0)
        p.append(Cap(sh_, el, 1.6, shirt, g))
        p.append(Cap(el, hand, 1.4, skin, g))
        p.append(Ell(hand, (1.7, 1.6, 1.7), skin, g))
    if pose == "phone":
        # The screen held low at the chest (Smoła tapes the cameras: nobody films, the bored scroll).
        p.append(Box((7.0, -1.6, 19.5), (7.6, 1.6, 24.5), ((159, 208, 255, 255),) * 4, 10))
    return p


def raver(look, pose):
    """One of the rave floor facing the booth: slim, long legs, a tank, tee, crop or mesh top, hair or
    a hat, shades, a harness, a glow stick in a hand that is up. Model +x towards the camera."""
    top = look["top"]
    shirt = ramp(hexc(look["col"]))
    legs = ramp(hexc(look["legs"]))
    hair = ramp(hexc(look["hair"]))
    skin = ramp(K["SKIN"][look["sk"]])
    dark = ramp(hexc("#08080a"))
    p = []
    for s in (-1, 1):
        p.append(Cap((0, s * 2.3, 1.6), (0, s * 2.1, 12.5), 2.0, legs, 8))
        p.append(Ell((1.4, s * 2.5, 1.0), (3.2, 1.8, 1.4), ramp(hexc("#e8e8e4") if look["sk"] == 2 else hexc("#0c0c0e")), 9))
    # the body: slim; a crop top leaves the midriff, a mesh top shows skin under a dark net
    if top == "crop":
        p.append(Ell((-0.2, 0, 16.0), (3.0, 4.2, 3.4), skin, 1))
        p.append(Ell((-0.3, 0, 21.5), (3.3, 4.8, 4.8), shirt, 1))
    elif top == "mesh":
        p.append(Ell((-0.3, 0, 19.5), (3.3, 4.8, 8.2), ramp(mix(K["SKIN"][look["sk"]], (14, 14, 16, 255), 0.62)), 1))
    else:
        p.append(Ell((-0.3, 0, 19.5), (3.4, 5.0, 8.4), shirt, 1))
    p.append(Ell((-0.1, 0, 12.6), (3.0, 4.6, 2.0), legs, 1))
    if look["harness"]:
        # two straps over the shoulders down to a ring on the chest
        for s in (-1, 1):
            p.append(Cap((2.4, s * 3.8, 25.5), (3.6, 0, 19.0), 0.6, dark, 2))
        p.append(Ell((3.7, 0, 19.0), (0.6, 1.2, 1.2), ramp(hexc("#b8bcc4")), 2))
        p.append(Cap((3.0, -4.6, 15.5), (3.0, 4.6, 15.5), 0.6, dark, 2))
    p.append(Cap((0, 0, 26), (0.3, 0, 28.5), 1.6, skin, 3))
    hz = 32.0
    p.append(Ell((0.4, 0, hz), (4.6, 4.4, 5.2), skin, 3))
    st = look["style"]
    if st == "short":
        p.append(Ell((-0.6, 0, hz + 2.0), (4.8, 4.8, 4.0), hair, 4))
    elif st == "long":
        p.append(Ell((-0.8, 0, hz + 1.5), (5.0, 5.2, 4.6), hair, 4))
        p.append(Ell((-2.0, 0, hz - 4.5), (2.6, 5.4, 6.4), hair, 4))
    elif st == "buzz":
        p.append(Ell((-0.2, 0, hz + 1.8), (4.7, 4.6, 3.8), hair, 4))
    elif st == "bun":
        p.append(Ell((-0.6, 0, hz + 1.8), (4.8, 4.8, 4.0), hair, 4))
        p.append(Ell((-1.0, 0, hz + 6.8), (2.4, 2.4, 2.2), hair, 4))
    elif st == "bob":
        p.append(Ell((-0.6, 0, hz + 1.0), (5.2, 5.6, 5.2), hair, 4))
    elif st == "mullet":
        p.append(Ell((-0.6, 0, hz + 2.0), (4.8, 4.8, 3.8), hair, 4))
        p.append(Ell((-2.4, 0, hz - 3.5), (2.2, 3.6, 4.6), hair, 4))
    hat = look["hat"]
    if hat == "bucket":
        hc = ramp(hexc("#16161a") if look["col"] != "#121214" else hexc("#e9e9e4"))
        p.append(Ell((-0.3, 0, hz + 3.2), (4.8, 4.8, 3.0), hc, 5))
        p.append(Ell((0.2, 0, hz + 1.6), (6.8, 6.8, 0.8), hc, 5))
    elif hat == "cap":
        cc = ramp(hexc("#16161a"))
        p.append(Ell((-0.4, 0, hz + 2.4), (4.9, 4.9, 3.6), cc, 5))
        p.append(Box((-8.0, -3.2, hz + 1.6), (-3.0, 3.2, hz + 2.4), cc, 5))
    elif hat == "band":
        p.append(Ell((0.2, 0, hz + 1.8), (4.9, 4.7, 1.4), ramp(hexc("#c8282e")), 5))
    if look["shades"]:
        # Black wraparound shades, the Berlin floor's uniform, with a cold glint on the left lens so
        # they read as glasses (not a shadow) on a dark face.
        p.append(Box((4.2, -4.0, hz - 0.3), (5.4, 4.0, hz + 1.5), ramp(hexc("#050506")), 6))
        p.append(Box((5.3, -2.9, hz + 0.8), (5.7, -1.4, hz + 1.4), ramp(hexc("#aeb8cc")), 6))
    else:
        for s in (-1, 1):
            p.append(Ell((4.6, s * 1.8, hz + 0.2), (0.6, 0.7, 0.9), mix(INK, (0, 0, 0, 255), 0.3), 6))
    # Arms: the techno stomp (fists at the chest, elbows out), both up, one fist up, a clap over the
    # head, the phone (a cold room's bored one).
    arms = {
        "bob": [((2.5, -7.0, 20), (6.0, -3.0, 23)), ((2.5, 7.0, 20), (6.0, 3.0, 23))],
        "up": [((0.5, -7.5, 31), (1.0, -8.5, 41)), ((0.5, 7.5, 31), (1.0, 8.5, 41))],
        "pump": [((2.5, -7.0, 20), (6.0, -3.0, 23)), ((1.0, 7.5, 31), (2.0, 6.0, 42))],
        "phone": [((3, -6.0, 15), (6.5, -2.5, 20)), ((3, 6.0, 15), (6.5, 2.5, 20))],
        "clap": [((1.5, -7.5, 31), (2.5, -1.4, 41)), ((1.5, 7.5, 31), (2.5, 1.4, 41))],
    }[pose]
    bare = top in ("tank", "crop", "mesh")
    gl = look["glow"]
    for side, (el, hand) in zip((-1, 1), arms):
        g = 10 if side < 0 else 11
        sh_ = (-0.3, side * 4.8, 25.0)
        p.append(Cap(sh_, el, 1.4, skin if bare else shirt, g))
        p.append(Cap(el, hand, 1.25, skin, g))
        p.append(Ell(hand, (1.5, 1.4, 1.5), skin, g))
        # the glow stick in the right hand when it is up
        if gl and side > 0 and hand[2] > 30:
            c = GLOW[gl] + (255,)
            p.append(Cap((hand[0] + 0.5, hand[1], hand[2] + 1.0), (hand[0] + 0.5, hand[1] + 1.5, hand[2] + 7.5), 0.75, c, 12))
    if pose == "phone":
        p.append(Box((7.0, -1.6, 18.5), (7.6, 1.6, 23.5), ((159, 208, 255, 255),) * 4, 13))
    return [_head_scale(pr, (0.4, 0, hz), HEAD_K) for pr in p]


# The ravers' heads (and hair, hats, shades) at 0.85 of the old crowd's: grown-up proportions, not chibi.
HEAD_K = 0.85


def _head_scale(pr, c, k):
    if pr.group not in (3, 4, 5, 6) or isinstance(pr, Cap):
        return pr
    def sc(v):
        return (c[0] + (v[0] - c[0]) * k, c[1] + (v[1] - c[1]) * k, c[2] + (v[2] - c[2]) * k - (1 - k) * 2.5)
    if isinstance(pr, Ell):
        return Ell(sc(pr.c), tuple(r * k for r in pr.r), pr.mat, pr.group)
    return Box(sc(pr.lo), sc(pr.hi), pr.mat, pr.group)


def kolek(shades):
    coat = ramp(hexc("#18181c"))
    skin = ramp(hexc("#d8c8b8"))
    p = [Cap((0, 0, 2), (0, 0, 24), 6.5, coat, 1),
         Ell((0, 0, 24), (4.5, 7.0, 5), coat, 1),
         Cap((0, 0, 26), (0.3, 0, 28.5), 1.8, skin, 3),
         Ell((0.4, 0, 32), (5.0, 4.8, 5.4), skin, 3),
         Ell((-0.6, 0, 34), (5.2, 5.2, 4.0), ramp(hexc("#0b0b0d")), 4)]
    if shades:
        p.append(Box((4.6, -4.2, 31.6), (5.6, 4.2, 33.4), ramp(hexc("#050506")), 5))
    else:
        for s in (-1, 1):
            p.append(Ell((5.0, s * 1.9, 32.2), (0.6, 0.7, 0.9), mix(INK, (0, 0, 0, 255), 0.3), 5))
    for s in (-1, 1):  # arms folded
        p.append(Cap((1, s * 6, 24), (5, s * 1, 18), 1.9, coat, 6))
    return p


def person_cell(prims, scale):
    cw, ch = int(34 * scale) + 10, int(56 * scale) + 10
    pivot = (cw // 2, ch - 4)
    return trim(render(prims, cw, ch, pivot, math.pi / 2, scale=scale), pivot)


LIT = set(GLOW.values()) | {(159, 208, 255)}


def darken(cell, dark, tint=DARK_TINT):
    """The row's dark over the cell; light sources (glow sticks, a phone's screen) stay lit."""
    if dark <= 0:
        return cell
    return [[(int(c[0] * (1 - dark) + tint[0] * dark), int(c[1] * (1 - dark) + tint[1] * dark),
              int(c[2] * (1 - dark) + tint[2] * dark), c[3]) if c[3] and c[:3] not in LIT else c for c in row] for row in cell]


def glow_halo(cell):
    """A soft one-pixel halo of each glow stick's colour around it (alpha 110), over empty pixels."""
    h = len(cell)
    w = len(cell[0])
    out = [row[:] for row in cell]
    for y in range(h):
        for x in range(w):
            c = cell[y][x]
            if c[3] and c[:3] in GLOW.values():
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        yy, xx = y + dy, x + dx
                        if 0 <= yy < h and 0 <= xx < w and cell[yy][xx][3] == 0:
                            out[yy][xx] = c[:3] + (110,)
    return out


def rim_mask(cell):
    """White where light from the truss catches the figure: the top edge full, the row under it and
    the upper sides at half."""
    h = len(cell)
    w = len(cell[0])
    out = [[(0, 0, 0, 0)] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            if cell[y][x][3] == 0:
                continue
            up = y == 0 or cell[y - 1][x][3] == 0
            up2 = y <= 1 or cell[y - 2][x][3] == 0
            side = (x == 0 or cell[y][x - 1][3] == 0) or (x == w - 1 or cell[y][x + 1][3] == 0)
            if up:
                out[y][x] = (255, 255, 255, 255)
            elif up2 or (side and y < h * 0.6):
                out[y][x] = (255, 255, 255, 128)
    return out


def white():
    """A 4 x 4 white block: decks_art.gd draws the view's flat rects from its inner 2 x 2 (pixel_kit.gd
    `solid`), so they batch with the sheet's sprites."""
    img = Img(4, 4)
    img.rect(0, 0, 4, 4, (255, 255, 255))
    return img


def crowd(out, meta):
    pk = Pack(1024)
    pk.add_img("white", white())
    pk.add_img("wedge", wedge())
    for row, sc in enumerate(ROW_SCALE):
        for li, look in enumerate(LOOKS):
            for pose in POSES:
                cell, pv = person_cell(raver(look, pose), sc)
                pk.add("d%d_%d_%s" % (row, li, pose), glow_halo(darken(cell, ROW_DARK[row])), pv)
                pk.add("r%d_%d_%s" % (row, li, pose), rim_mask(cell), pv)
    for pose in ("cover", "bob", "up"):
        cell, pv = person_cell(dancer(MATI_LOOK, pose), MATI_SCALE)
        pk.add("mati_" + pose, cell, pv)
        pk.add("mati_rim_" + pose, rim_mask(cell), pv)
    for shades in (True, False):
        cell, pv = person_cell(kolek(shades), KOLEK_SCALE)
        tag = "shades" if shades else "eyes"
        pk.add("kolek_" + tag, darken(cell, 0.1), pv)
        pk.add("kolek_rim_" + tag, rim_mask(cell), pv)
    cell, pv = person_cell(dancer(BAR_LOOK, "bob"), BAR_SCALE)
    pk.add("bartender", darken(cell, 0.55), pv)
    return pk.save(os.path.join(out, "crowd.png"), meta, "crowd")


# --- the room -----------------------------------------------------------------------------------------
# Fine px: the wall runs layout rows 8-44 (fine 16-88), the floor 44-118 (fine 88-236).

WALL_H = 72
FLOOR_H = 148


def wall_tile():
    rnd = random.Random(26)
    w, h = 192, WALL_H
    img = Img(w, h)
    base = (26, 28, 33)
    for y in range(h):
        for x in range(w):
            n = rnd.random()
            c = base
            if n < 0.12:
                c = tuple(v - 5 for v in base)
            elif n > 0.93:
                c = tuple(v + 5 for v in base)
            img.put(x, y, c)
    for sx in (0, 48, 96, 144):
        img.rect(sx, 0, 1, h, tuple(v - 9 for v in base))
        img.rect(sx + 1, 0, 1, h, tuple(v + 4 for v in base))
    img.rect(0, h // 2, w, 1, tuple(v - 8 for v in base))
    for _ in range(6):
        sx = rnd.randrange(4, w - 4)
        y0 = rnd.randrange(0, 20)
        for k in range(rnd.randrange(8, 24)):
            img.put(sx + rnd.choice((-1, 0, 0, 1)), y0 + k, tuple(v - 7 for v in base))
    img.rect(0, 0, w, 1, hx("#1f5f72"))
    return img


def floor_tile():
    w, h = 132, FLOOR_H
    img = Img(w, h)
    for y in range(h):
        c = mix((15, 16, 20, 255), (8, 8, 10, 255), y / h)
        img.rect(0, y, w, 1, c)
    img.rect(0, 0, w, 3, (9, 9, 11))
    for y in range(4, h, 3):
        for x in range((y * 7) % 11, w, 11):
            img.put(x, y, (20, 21, 26))
    return img


def pillar():
    img = Img(20, 200)
    for k, c in enumerate(("#0c0d10", "#101115", "#16181d", "#1c1f25", "#22252c", "#1a1c22", "#121318")):
        img.rect(1 + k * 2.7, 0, 3, 200, hx(c))
    img.rect(0, 0, 1, 200, (5, 5, 7))
    return img


def truss_tile():
    img = Img(64, 14)
    tube, hi, lo = hx("#4a4d56"), hx("#7a7e88"), hx("#26282e")
    for yy, c in ((0, hi), (1, tube), (2, lo), (10, hi), (11, tube), (12, lo)):
        img.rect(0, yy, 64, 1, c)
    for x0 in range(0, 64, 16):
        for k in range(8):
            img.put(x0 + k, 2 + k, tube)
            img.put(x0 + 15 - k, 2 + k, lo)
    return img


def moving_head():
    img = Img(12, 13)
    body = hx("#2a2b31")
    img.rect(0, 0, 12, 2, hx("#3a3c44"))
    img.rect(0, 2, 2, 8, body)
    img.rect(10, 2, 2, 8, body)
    img.rect(2, 3, 8, 9, hx("#1c1d22"))
    img.rect(2, 3, 8, 1, hx("#4a4c55"))
    img.rect(3, 10, 6, 3, (12, 12, 14))
    return img


def glow_text(s, k, c, rad=5.0, strength=0.28):
    tmp = Img(text_w(s, k) + 2 * int(rad) + 4, 7 * k + 2 * int(rad) + 4)
    off = int(rad) + 2
    text(tmp, s, off, off, (255, 255, 255), k)
    lit = [(x, y) for y in range(tmp.h) for x in range(tmp.w) if tmp.px[y][x][3]]
    glow = {}
    r = int(rad)
    for x, y in lit:
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                d = math.hypot(dx, dy)
                if d <= rad + 0.2:
                    key = (x + dx, y + dy)
                    glow[key] = max(glow.get(key, 0), (rad + 0.5 - d) / (rad + 0.5))
    img = Img(tmp.w, tmp.h)
    for (x, y), g in glow.items():
        img.dith(x, y, c, strength * g * g, 4)
    for x, y in lit:
        img.put(x, y, c)
    for x, y in lit:
        if (x - off) % k == k // 2 and (y - off) % k == k // 2:
            img.put(x, y, mix(tuple(c) + (255,), (255, 255, 255, 255), 0.7))
    return img


def sticker():
    img = Img(44, 30)
    img.rect(0, 0, 44, 30, hx("#e8e4d8"))
    img.rect(1, 1, 42, 28, hx("#d8d2c0"))
    img.rect(10, 7, 24, 15, hx("#16191d"))
    img.rect(15, 5, 8, 2, hx("#16191d"))
    img.disc(22, 14.5, 5, hx("#5a5f68"))
    img.rect(7, 12, 30, 5, hx("#ff4f6d"))
    text(img, "BEZ FOT", 22, 22, hx("#16191d"), 1, True)
    return img


def poster(col, words, w=48, h=44):
    img = Img(w, h)
    c = hx(col)
    img.rect(0, 0, w, h, tuple(int(v * 0.5) for v in c))
    img.rect(2, 4, w - 4, 12, tuple(int(v * 0.25) for v in c))
    for i, ln in enumerate(words):
        text(img, ln, w / 2, 20 + i * 10, hx("#0a0a0c"), 1, True)
    # a torn corner
    for k in range(5):
        img.rect(w - 5 + k, h - 1 - k, 5 - k, 1, (0, 0, 0, 0))
        for x in range(w - 5 + k, w):
            img.px[h - 1 - k][x] = (0, 0, 0, 0)
    return img


def led_bar():
    img = Img(14, 88)
    red = (255, 42, 42)
    for y in range(88):
        for x in range(14):
            d = abs(x - 6.5) / 7
            if 4 <= y < 84:
                img.dith(x, y, red, 0.22 * (1 - d) ** 2, 4)
    img.rect(6, 4, 2, 80, red)
    return img


def bar(w=264, h=72):
    rnd = random.Random(70)
    img = Img(w, h)
    sh_h = 52
    img.rect(0, 0, w, sh_h, hx("#1a130e"))
    for sy in (4, 26):
        img.rect(2, sy + 16, w - 4, 2, hx("#6a4a2a"))
        xx = 4
        while xx < w - 8:
            bh = rnd.choice((12, 14, 16))
            bc = rnd.choice(((80, 140, 60), (160, 90, 40), (200, 200, 210), (60, 90, 160), (140, 40, 40)))
            img.rect(xx, sy + 16 - bh, 5, bh, tuple(int(v * 0.55) for v in bc))
            img.rect(xx + 1, sy + 16 - bh - 3, 3, 3, tuple(int(v * 0.4) for v in bc))
            img.rect(xx + 1, sy + 16 - bh + 3, 1, bh - 5, tuple(min(255, int(v * 1.2)) for v in bc))
            xx += rnd.choice((7, 8, 9))
    for yy in range(sh_h):
        t = yy / sh_h
        for x in range(w):
            o = img.px[yy][x]
            img.px[yy][x] = tuple(min(255, int(o[i] + (255, 170, 60)[i] * 0.3 * t)) for i in range(3)) + (255,)
    img.rect(0, sh_h, w, 4, hx("#8a6a44"))
    img.rect(0, sh_h + 4, w, h - sh_h - 4, hx("#2a1d14"))
    img.rect(0, sh_h + 4, w, 1, mix((42, 29, 20, 255), (255, 176, 32, 255), 0.5))
    return img


def wedge():
    w, h = 80, 22
    img = Img(w, h)
    img.rect(0, 0, w, h, hx("#151518"))
    img.rect(0, 0, w, 1, hx("#3a3c44"))
    img.rect(1, 1, w - 2, h - 2, hx("#0d0d0f"))
    for yy in range(2, h - 1, 2):
        for xx in range(2 + (yy // 2) % 2, w - 2, 2):
            img.put(xx, yy, hx("#1a1a1e"))
    img.disc(w * 0.3, h * 0.55, h * 0.32, hx("#202026"))
    img.disc(w * 0.3, h * 0.55, h * 0.12, hx("#34363e"))
    img.disc(w * 0.72, h * 0.55, h * 0.18, hx("#202026"))
    return img


# Beam slices: one 8-row strip per half-width (2..22 fine px), white, the light falling off to the
# edges, dithered; decks_art.gd stacks them down the cone, tinted by the head's colour.
BEAM_HW = list(range(2, 24, 2))


def beam_slice(hw):
    img = Img(hw * 2, 8)
    for y in range(8):
        for x in range(hw * 2):
            edge = 1 - abs(x + 0.5 - hw) / hw
            img.dith(x, y, (255, 255, 255), 0.35 + 0.65 * edge, 6)
    return img


def pool():
    img = Img(64, 16)
    for y in range(16):
        for x in range(64):
            d = ((x + 0.5 - 32) / 32) ** 2 + ((y + 0.5 - 8) / 8) ** 2
            if d <= 1:
                img.dith(x, y, (255, 255, 255), 1 - d, 6)
    return img


def haze():
    img = Img(256, 16)
    for y in range(16):
        for x in range(256):
            n = 0.5 + 0.5 * math.sin(x / 256 * math.tau * 2 + y * 0.3) * math.sin(x / 256 * math.tau * 3 - y * 0.2 + 2)
            k = math.sin(math.pi * (y + 0.5) / 16)
            img.dith(x, y, (255, 255, 255), n * k, 6)
    return img


def room(out, meta):
    pk = Pack(512)
    pk.add_img("wall", wall_tile())
    pk.add_img("floor", floor_tile())
    pk.add_img("pillar", pillar())
    pk.add_img("truss", truss_tile())
    pk.add_img("head", moving_head())
    pk.add_img("neon", glow_text("SMOŁA", 3, (255, 58, 208)))
    pk.add_img("sticker", sticker())
    pk.add_img("poster_a", poster("#ffd23a", ["TECHNO", "DO RANA"]))
    pk.add_img("poster_b", poster("#3ad8ff", ["PT 23:00", "SB 23:00"]))
    pk.add_img("led", led_bar())
    pk.add_img("bar", bar())
    pk.add_img("white", white())
    for hw in BEAM_HW:
        pk.add_img("beam%d" % hw, beam_slice(hw))
    pk.add_img("pool", pool())
    pk.add_img("haze", haze())
    return pk.save(os.path.join(out, "room.png"), meta, "room")


# --- the desk -----------------------------------------------------------------------------------------

def brushed(img, x, y, w, h, base, rnd):
    for yy in range(y, y + h):
        d = rnd.choice((-3, -1, 0, 0, 1, 2))
        img.rect(x, yy, w, 1, tuple(max(0, min(255, v + d)) for v in base))


def panel(img, x, y, w, h, base, rnd):
    img.rect(x - 1, y - 1, w + 2, h + 2, (6, 6, 8))
    brushed(img, x, y, w, h, base, rnd)
    img.rect(x, y, w, 1, tuple(min(255, v + 30) for v in base))
    img.rect(x, y, 1, h, tuple(min(255, v + 14) for v in base))
    img.rect(x, y + h - 1, w, 1, tuple(max(0, v - 14) for v in base))
    for sx, sy in ((x + 3, y + 3), (x + w - 5, y + 3), (x + 3, y + h - 5), (x + w - 5, y + h - 5)):
        img.rect(sx, sy, 2, 2, tuple(max(0, v - 20) for v in base))
        img.put(sx, sy, tuple(min(255, v + 30) for v in base))


def knob(img, x, y, r, cap, ang):
    img.disc(x, y + 1, r, (6, 6, 8))
    img.disc(x, y, r, hx("#2a2c33"))
    img.disc(x - 0.6, y - 0.6, r - 1.2, hx("#3c3f48"))
    img.disc(x, y, r - 2, hx("#24262c"))
    img.rect(x + math.cos(ang) * (r - 2.5) - 0.5, y + math.sin(ang) * (r - 2.5) - 0.5, 2, 2, cap)


def metal_tile():
    rnd = random.Random(5)
    img = Img(256, 32)
    brushed(img, 0, 0, 256, 32, (24, 25, 30), rnd)
    return img


# The player: 128 x 114 fine (the jog's card, 64 x 57 layout px). The platter's centre in it and its
# radius, the label disc's.
PLAYER_W, PLAYER_H = 128, 114
PLATTER = (72, 60, 46)


def player():
    rnd = random.Random(9)
    img = Img(PLAYER_W, PLAYER_H)
    panel(img, 1, 1, PLAYER_W - 2, PLAYER_H - 2, (34, 36, 42), rnd)
    # the screen: the tempo and a progress bar (the bar's fill is drawn live)
    img.rect(6, 6, 34, 12, hx("#05070a"))
    text(img, "132", 23, 9, hx("#3ad8ff"), 1, True)
    img.rect(6, 21, 34, 3, hx("#0b2a33"))
    cx, cy, r = PLATTER
    img.disc(cx, cy + 2, r + 3, (4, 4, 6))
    img.disc(cx, cy, r + 3, hx("#2a2c33"))
    for k in range(64):
        a = k / 64 * math.tau
        img.put(cx + math.cos(a) * (r + 1.5), cy + math.sin(a) * (r + 1.5), hx("#6a6e78") if k % 2 else hx("#3a3c44"))
    for yy in range(int(cy - r), int(cy + r) + 1):
        for xx in range(int(cx - r), int(cx + r) + 1):
            dx, dy = xx + 0.5 - cx, yy + 0.5 - cy
            d = math.hypot(dx, dy)
            if d > r:
                continue
            groove = 14 if int(d) % 3 == 0 else 10
            sheen = max(0.0, math.cos(2 * (math.atan2(dy, dx) - 0.7))) ** 6
            v = int(groove + sheen * 40 * (d / r))
            img.put(xx, yy, (v, v, v + 3, 255))
    # CUE (orange) and PLAY (green)
    for i, c in enumerate((hx("#ff7a2a"), hx("#5fd38a"))):
        bx, by = 6, 60 + i * 24
        img.disc(bx + 9, by + 8, 9, (6, 6, 8))
        img.disc(bx + 9, by + 7, 9, hx("#202228"))
        img.disc(bx + 9, by + 7, 7, tuple(int(v * 0.7) for v in c))
        img.disc(bx + 8, by + 6, 5, c)
        if i == 1:
            for k in range(7):
                img.rect(bx + 6, by + 3 + k, 1 + min(k, 6 - k), 1, (12, 40, 22))
        else:
            text(img, "C", bx + 8, by + 3, (40, 18, 8), 1, True)
    return img


def label():
    """The platter's label: a white disc (tinted live: the lane's colour, gold on a lock), SMOŁA on it."""
    r = int(PLATTER[2] * 0.36)
    img = Img(r * 2 + 2, r * 2 + 2)
    img.disc(r + 1, r + 1, r, (255, 255, 255))
    img.disc(r, r, r - 2, (255, 255, 255))
    text(img, "SMOŁA", r + 1, r - 2, (40, 36, 30), 1, True)
    img.disc(r + 1, r + 1, 1.6, (120, 120, 124))
    return img


MIXER_W, MIXER_H = 640, 118


def mixer():
    """The mixer's panel at its widest; decks_art.gd crops it to the zone and closes it with `mixer_r`.
    The knobs sit at its left end; the right channel's knobs are on `mixer_r`."""
    rnd = random.Random(12)
    img = Img(MIXER_W, MIXER_H)
    panel(img, 1, 1, MIXER_W + 4, MIXER_H - 2, (30, 32, 38), rnd)
    for k in range(4):
        knob(img, 18, 16 + k * 20, 6, hx("#ff7a2a") if k == 3 else hx("#f2f2ea"), -math.pi / 2 - 0.25 * k)
    return img


def mixer_r():
    rnd = random.Random(13)
    w = 36
    img = Img(w, MIXER_H)
    brushed(img, 0, 1, w - 1, MIXER_H - 2, (30, 32, 38), rnd)
    img.rect(0, 1, w - 1, 1, (60, 62, 68))
    img.rect(w - 2, 1, 1, MIXER_H - 2, (16, 18, 24))
    img.rect(0, MIXER_H - 2, w - 1, 1, (16, 18, 24))
    img.rect(w - 1, 0, 1, MIXER_H, (6, 6, 8))
    img.rect(0, 0, w, 1, (6, 6, 8))
    img.rect(0, MIXER_H - 1, w, 1, (6, 6, 8))
    for k in range(4):
        knob(img, 18, 16 + k * 20, 6, hx("#ff7a2a") if k == 3 else hx("#f2f2ea"), -math.pi / 2 + 0.3 * k)
    return img


PITCH_W, PITCH_H = 42, 140


def pitch_panel():
    rnd = random.Random(14)
    img = Img(PITCH_W, PITCH_H)
    panel(img, 1, 1, PITCH_W - 2, PITCH_H - 2, (34, 36, 42), rnd)
    text(img, "TEMPO", PITCH_W / 2, 5, hx("#9aa6a0"), 1, True)
    return img


def xf_cap():
    img = Img(16, 28)
    img.rect(0, 1, 16, 27, (6, 6, 8))
    img.rect(1, 0, 14, 26, hx("#c9d2d8"))
    img.rect(1, 0, 14, 1, hx("#eef2f4"))
    for k in range(7):
        img.rect(2, 3 + k * 3, 12, 1, hx("#8a929a"))
    img.rect(7, 0, 2, 26, hx("#16191d"))
    return img


def pitch_cap():
    """White, tinted live (chrome, gold when the tempo is right)."""
    img = Img(26, 14)
    img.rect(0, 1, 26, 13, (6, 6, 8))
    img.rect(0, 0, 26, 12, (255, 255, 255))
    for k in range(3):
        img.rect(1, 2 + k * 3, 24, 1, (170, 170, 170))
    img.rect(0, 6, 26, 1, (40, 40, 40))
    return img


def desk(out, meta):
    pk = Pack(1024)
    pk.add_img("white", white())
    pk.add_img("metal", metal_tile())
    pk.add_img("player", player())
    pk.add_img("label", label())
    pk.add_img("mixer", mixer())
    pk.add_img("mixer_r", mixer_r())
    pk.add_img("pitch", pitch_panel())
    pk.add_img("xf_cap", xf_cap())
    pk.add_img("pitch_cap", pitch_cap())
    return pk.save(os.path.join(out, "desk.png"), meta, "desk")


def main():
    out = os.path.join(ROOT, "game", "art", "club_decks")
    for a in sys.argv[1:]:
        if a.startswith("--out="):
            out = a.split("=", 1)[1]
    os.makedirs(out, exist_ok=True)
    meta = {"fine": 2, "platter": list(PLATTER), "beam_hw": BEAM_HW, "looks": len(LOOKS), "poses": POSES,
            "rows": len(ROW_SCALE)}
    for name, fn in (("crowd", crowd), ("room", room), ("desk", desk)):
        w, h = fn(out, meta)
        print("decks_art_sheets: %s.png %d x %d" % (name, w, h))
    path = os.path.join(ROOT, "game", "data", "decks_art.json")
    with open(path, "w", encoding="utf-8") as f:
        json.dump(meta, f, ensure_ascii=False, separators=(",", ":"))
        f.write("\n")
    print("decks_art_sheets: wrote %s" % os.path.relpath(path, ROOT))


if __name__ == "__main__":
    main()
