"""Draws the office-chair race's sprite sheets (docs/design/chair-race.md 13.10, the look upgrade).

Usage: python3 -I tools/chair_art_sheets.py [--out=game/art/chair_race] [--only=riders,fans,props,fx,sky]

Every sprite of the race that has a heading, a pose or a floor footprint is drawn here, by script, so
the art is original (CC BY-NC project art) and the same on every run: a tiny ray caster renders models
built from ellipsoids, capsules and boxes in the race's own 3/4 view (floor depth 0.75 of the width,
heights 0.83, one light from the upper left), shades each material in four tones of one palette and
outlines the silhouette. The skyline and the city below the glass are drawn in 2D.

Writes PNG sheets and game/data/chair_art.json (each sprite's rect and pivot, read by chair_art.gd):
  riders.png   six riders x 8 headings x 4 kick poses, 56 x 68 cells, pivot the wheel hub (28, 52)
  fans.png     four coworkers x 2 facings x 5 poses (idle, cheer, clap, point, slump), 32 x 36 cells
  props.png    the cubicle desks, printer, cooler, ficus, plants, stools, sofa, tables, espresso
               machine, fridge, meeting chairs, cake, in-tray, coffee spill, hazards and item icons
  fx.png       the chair's soft shadow, caster dust, boost streaks
  sky_day.png, sky_dusk.png, sky_night.png   the horizon from floor 45 (Warsaw, the Palace of Culture)
  below_day.png, below_night.png             the city 180 m below, a 3/4 tile
  carpet.png, lane.png, tiles.png, room.png  seamless floor tiles (the navy weave, the lighter track
                                             carpet, the kitchen's tiles, the meeting rooms' floor)

Standard library only (zlib for the PNGs). Colours come from game/scripts/pixel_kit.gd's tokens and
the riders' chair colours from game/data/chair_race.json, so a token change is one re-run.
"""

import json
import math
import os
import random
import struct
import sys
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# --- the view (chair_art.gd mirrors these) --------------------------------------------------------
SIN_A = 0.75
COS_A = math.sqrt(1.0 - SIN_A * SIN_A)
EXAG = 1.25  # heights drawn 1.25x taller than true (0.83 px a px of width)
LIGHT = (-0.55, -0.45, 0.70)  # towards the light: west, north, up (the windows' daylight)
_ll = math.sqrt(sum(c * c for c in LIGHT))
LIGHT = tuple(c / _ll for c in LIGHT)


def hexc(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def tokens():
    """pixel_kit.gd's colour constants by name."""
    out = {}
    path = os.path.join(ROOT, "game", "scripts", "pixel_kit.gd")
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if line.startswith("const ") and 'Color("#' in line:
            name = line.split()[1]
            out[name] = hexc(line.split('Color("')[1].split('"')[0])
        if line.startswith("const SKIN"):
            out["SKIN"] = [hexc(s.split('"')[0]) for s in line.split('Color("#')[1:]]
    return out


K = tokens()
INK = K["INK"]


def mix(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3)) + (255,)


def ramp(base, cool=(40, 50, 90, 255)):
    """Four tones of a material: shadow (cooled), mid shadow, base, highlight."""
    return [mix(mix(base, cool, 0.35), INK, 0.45), mix(mix(base, cool, 0.15), INK, 0.2), base,
            mix(base, (255, 250, 235, 255), 0.35)]


# --- PNG ------------------------------------------------------------------------------------------

def write_png(path, w, h, px):
    """px: a list of rows of (r, g, b, a)."""
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        row = px[y]
        for x in range(w):
            raw.extend(row[x])
    def chunk(tag, data):
        c = tag + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


class Sheet:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.px = [[(0, 0, 0, 0)] * w for _ in range(h)]
        self.rects = {}

    def blit(self, x0, y0, cell):
        for y, row in enumerate(cell):
            for x, c in enumerate(row):
                if c[3] > 0 and 0 <= x0 + x < self.w and 0 <= y0 + y < self.h:
                    self.px[y0 + y][x0 + x] = c

    def put(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            if c[3] >= 255 or self.px[y][x][3] == 0:
                self.px[y][x] = c
            else:
                a = c[3] / 255.0
                o = self.px[y][x]
                self.px[y][x] = tuple(int(o[i] * (1 - a) + c[i] * a) for i in range(3)) + (max(o[3], c[3]),)

    def rect(self, x, y, w, h, c):
        for yy in range(int(y), int(y + h)):
            for xx in range(int(x), int(x + w)):
                self.put(xx, yy, c)

    def save(self, path):
        write_png(path, self.w, self.h, self.px)


# --- the ray caster -------------------------------------------------------------------------------
# Model space: x forward (the nose), y to the model's right, z up; units are canvas px of width.
# World: x east, y south (towards the camera), z up. The camera looks north and down (sin a = 0.75).

def _sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def _norm(a):
    l = math.sqrt(_dot(a, a)) or 1.0
    return (a[0] / l, a[1] / l, a[2] / l)


class Ell:
    """An ellipsoid: centre, radii."""
    def __init__(self, c, r, mat, group=0):
        self.c, self.r, self.mat, self.group = c, r, mat, group
        self.bound = max(r)

    def hit(self, o, d):
        oc = ((o[0] - self.c[0]) / self.r[0], (o[1] - self.c[1]) / self.r[1], (o[2] - self.c[2]) / self.r[2])
        dd = (d[0] / self.r[0], d[1] / self.r[1], d[2] / self.r[2])
        a = _dot(dd, dd)
        b = 2 * _dot(oc, dd)
        cc = _dot(oc, oc) - 1
        disc = b * b - 4 * a * cc
        if disc < 0:
            return None
        t = (-b - math.sqrt(disc)) / (2 * a)
        if t < 0:
            return None
        p = (o[0] + d[0] * t, o[1] + d[1] * t, o[2] + d[2] * t)
        n = ((p[0] - self.c[0]) / (self.r[0] ** 2), (p[1] - self.c[1]) / (self.r[1] ** 2), (p[2] - self.c[2]) / (self.r[2] ** 2))
        return t, _norm(n)


class Cap:
    """A capsule from a to b, radius r."""
    def __init__(self, a, b, r, mat, group=0):
        self.a, self.b, self.r, self.mat, self.group = a, b, r, mat, group
        self.c = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2)
        self.bound = math.sqrt(_dot(_sub(b, a), _sub(b, a))) / 2 + r

    def hit(self, ro, rd):
        ba = _sub(self.b, self.a)
        oa = _sub(ro, self.a)
        baba = _dot(ba, ba)
        bard = _dot(ba, rd)
        baoa = _dot(ba, oa)
        rdoa = _dot(rd, oa)
        oaoa = _dot(oa, oa)
        a = baba - bard * bard
        b = baba * rdoa - baoa * bard
        c = baba * oaoa - baoa * baoa - self.r * self.r * baba
        h = b * b - a * c
        if h >= 0 and a > 1e-9:
            t = (-b - math.sqrt(h)) / a
            y = baoa + t * bard
            if 0 < y < baba and t > 0:
                p = (ro[0] + rd[0] * t, ro[1] + rd[1] * t, ro[2] + rd[2] * t)
                q = (self.a[0] + ba[0] * y / baba, self.a[1] + ba[1] * y / baba, self.a[2] + ba[2] * y / baba)
                return t, _norm(_sub(p, q))
        best = None
        for e in (self.a, self.b):
            s = Ell(e, (self.r, self.r, self.r), None).hit(ro, rd)
            if s and (best is None or s[0] < best[0]):
                best = s
        return best


class Box:
    """An axis-aligned box (model frame): min and max corners."""
    def __init__(self, lo, hi, mat, group=0):
        self.lo, self.hi, self.mat, self.group = lo, hi, mat, group
        self.c = tuple((lo[i] + hi[i]) / 2 for i in range(3))
        self.bound = math.sqrt(sum(((hi[i] - lo[i]) / 2) ** 2 for i in range(3)))

    def hit(self, o, d):
        t0, t1, ax, sg = -1e9, 1e9, 0, 1.0
        for i in range(3):
            if abs(d[i]) < 1e-9:
                if o[i] < self.lo[i] or o[i] > self.hi[i]:
                    return None
                continue
            a = (self.lo[i] - o[i]) / d[i]
            b = (self.hi[i] - o[i]) / d[i]
            s = -1.0
            if a > b:
                a, b = b, a
                s = 1.0
            if a > t0:
                t0, ax, sg = a, i, s
            t1 = min(t1, b)
        if t0 > t1 or t0 < 0:
            return None
        n = [0.0, 0.0, 0.0]
        n[ax] = sg
        return t0, tuple(n)


def _flat(m):
    return isinstance(m, tuple) and isinstance(m[0], int)


def render(prims, w, h, pivot, heading=0.0, outline=True, flat=False, inner=True, ol=None, scale=1.0):
    """The model `prims` seen from the race camera, its floor origin at `pivot` (px in the cell), turned
    `heading` rad (clockwise on screen from east). Returns rows of (r, g, b, a)."""
    ch, sh = math.cos(heading), math.sin(heading)
    v = (0.0, COS_A, SIN_A)  # towards the camera (world)
    # The ray in model space: rotate by -heading, undo the height exaggeration.
    def to_m(p):
        return ((p[0] * ch + p[1] * sh) / scale, (-p[0] * sh + p[1] * ch) / scale, p[2] / EXAG / scale)
    vm = to_m(v)
    rd = _norm((-vm[0], -vm[1], -vm[2]))
    col = [[None] * w for _ in range(h)]
    dep = [[1e18] * w for _ in range(h)]
    grp = [[-1] * w for _ in range(h)]
    mats = [[None] * w for _ in range(h)]
    for pr in prims:
        # The prim's centre on screen and a bound to scan.
        c = (pr.c[0] * scale, pr.c[1] * scale, pr.c[2] * scale)
        wx = c[0] * ch - c[1] * sh
        wy = c[0] * sh + c[1] * ch
        wz = c[2] * EXAG
        sx = wx + pivot[0]
        sy = wy * SIN_A - wz * COS_A + pivot[1]
        r = pr.bound * scale * 1.05 + 1
        ry = pr.bound * scale * (SIN_A + EXAG * COS_A) + 1
        for py in range(max(0, int(sy - ry)), min(h, int(sy + ry) + 2)):
            for px_ in range(max(0, int(sx - r)), min(w, int(sx + r) + 2)):
                X = px_ + 0.5 - pivot[0]
                Y = py + 0.5 - pivot[1]
                # A world point on this pixel's ray (z = 0 plane solved for screen y), then far along v.
                o = (X, Y * SIN_A, -Y * COS_A)
                o = (o[0] + v[0] * 400, o[1] + v[1] * 400, o[2] + v[2] * 400)
                om = to_m(o)
                got = pr.hit(om, rd)
                if got is None:
                    continue
                t, n = got
                if t < dep[py][px_]:
                    dep[py][px_] = t
                    grp[py][px_] = pr.group
                    mats[py][px_] = pr.mat
                    # The normal back to world (inverse transpose of the height scale, then turn).
                    nm = (n[0], n[1], n[2] / EXAG)
                    nw = _norm((nm[0] * ch - nm[1] * sh, nm[0] * sh + nm[1] * ch, nm[2]))
                    col[py][px_] = nw
    out = [[(0, 0, 0, 0)] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            m = mats[y][x]
            if m is None:
                continue
            if _flat(m):
                out[y][x] = m
                continue
            n = col[y][x]
            lam = max(0.0, _dot(n, LIGHT))
            facing = max(0.0, _dot(n, (0.0, COS_A, SIN_A)))
            val = 0.25 + 0.75 * lam + 0.08 * facing
            if flat:
                val = 0.75
            i = 0 if val < 0.42 else (1 if val < 0.66 else (2 if val < 0.93 else 3))
            out[y][x] = m[i]
    if inner:
        # Inner lines: where a nearer part meets a farther one, the farther pixel darkens a tone.
        res = [row[:] for row in out]
        for y in range(h):
            for x in range(w):
                if mats[y][x] is None or _flat(mats[y][x]):
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < w and 0 <= yy < h and mats[yy][xx] is not None:
                        if grp[yy][xx] != grp[y][x] and dep[yy][xx] < dep[y][x] - 2.5:
                            res[y][x] = mats[y][x][0]
                            break
        out = res
    if outline:
        res = [row[:] for row in out]
        for y in range(h):
            for x in range(w):
                if out[y][x][3] != 0:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < w and 0 <= yy < h and out[yy][xx][3] == 255:
                        m = mats[yy][xx]
                        base = m if _flat(m) else m[0]
                        res[y][x] = ol if ol is not None else mix(base, INK, 0.7)
                        break
        out = res
    return out


# --- riders --------------------------------------------------------------------------------------

RW, RH = 56, 68
R_PIVOT = (28, 52)
HEADINGS = 8
POSES = 4
LOOKS = ["you", "olek", "bozena", "brajan", "aga", "marek"]


def chair_colours():
    d = json.load(open(os.path.join(ROOT, "game", "data", "chair_race.json"), encoding="utf-8"))
    out = {"you": K["US"]}
    for b in d.get("bots", []):
        out[str(b["id"])] = hexc(str(b.get("colour", "#e2e6ea")))
    return out


def rider_model(look, pose, seat):
    """A rider on a swivel chair facing +x. `pose` 0 rest (feet planted), 1 reach (heels out front),
    2 pull (the plant dragged back under the seat), 3 tuck (feet up, recovering)."""
    steel = ramp(K["STEEL"])
    chrome = ramp(K["CHROME"])
    rubber = ramp((52, 56, 64, 255))
    seat_r = ramp(seat)
    seat_d = ramp(mix(seat, INK, 0.35))
    skin = ramp(K["SKIN"][{"you": 0, "olek": 0, "bozena": 1, "brajan": 2, "aga": 0, "marek": 3}[look]])
    hair = ramp({"you": K["HAIR_BR"], "olek": K["HAIR_BL"], "bozena": K["HAIR_GR"], "brajan": K["HAIR_BK"],
                 "aga": K["COPPER"], "marek": K["HAIR_BK"]}[look])
    shirt = ramp({"you": K["LINE"], "olek": hexc("#dbe8f6"), "bozena": hexc("#8a62b8"), "brajan": K["LINE"],
                  "aga": hexc("#2c3340"), "marek": hexc("#2a3350")}[look])
    trousers = ramp({"you": K["JEANS"], "olek": hexc("#c9b48a"), "bozena": hexc("#3a3040"), "brajan": hexc("#30343c"),
                     "aga": K["JEANS"], "marek": hexc("#2a3350")}[look])
    shoe = ramp({"you": hexc("#5a3020"), "olek": hexc("#e8e8e0"), "bozena": hexc("#7a2a3a"), "brajan": hexc("#202024"),
                 "aga": hexc("#e8e8e0"), "marek": hexc("#1a1a1e")}[look])
    tie = {"you": ramp(K["US"]), "olek": ramp(K["COBALT_L"]), "brajan": ramp(hexc("#2e7a4a")), "marek": ramp(K["GOLD"])}.get(look)
    eye = mix(INK, (0, 0, 0, 255), 0.3)
    p = []
    # The base: five legs, five castors, the gas post.
    for k in range(5):
        a = math.radians(36 + k * 72)
        tip = (7.5 * math.cos(a), 7.5 * math.sin(a), 2.2)
        p.append(Cap((0, 0, 3.2), tip, 1.1, steel, 1))
        p.append(Ell((tip[0], tip[1], 1.3), (1.6, 1.3, 1.3), rubber, 1))
    p.append(Cap((0, 0, 3), (0, 0, 11.5), 1.3, chrome, 1))
    # The seat and the back.
    p.append(Ell((0.5, 0, 13.8), (8.6, 8.2, 2.6), seat_r, 2))
    p.append(Cap((-3, 0, 13), (-7.8, 0, 17), 1.1, steel, 1))
    p.append(Ell((-8.6, 0, 25.5), (2.3, 7.2, 9.5), seat_r, 3))
    p.append(Ell((-9.4, 0, 25.5), (1.6, 6.6, 8.8), seat_d, 3))
    for s in (-1, 1):
        p.append(Cap((-0.5, s * 8.2, 14), (-0.5, s * 8.2, 19), 0.9, steel, 4))
        p.append(Cap((-3.5, s * 8.3, 19.6), (3.5, s * 8.3, 19.6), 1.3, rubber, 4))
    # The legs by pose: [knee, ankle] per side (y < 0 the left).
    legs = {
        0: [((7.5, -4.0, 18.5), (8.5, -4.4, 2.8)), ((7.5, 4.0, 18.5), (8.5, 4.4, 2.8))],
        1: [((10.0, -4.0, 17.5), (17.5, -4.6, 3.5)), ((8.5, 4.0, 18.5), (12.0, 4.6, 4.0))],
        2: [((7.0, -4.0, 18.5), (4.5, -4.6, 2.6)), ((7.5, 4.0, 18.5), (8.5, 4.4, 2.8))],
        3: [((8.0, -4.0, 21.5), (5.5, -4.6, 8.0)), ((8.0, 4.0, 20.5), (7.0, 4.6, 6.5))],
    }[pose]
    p.append(Ell((-2.0, 0, 17.5), (5.5, 5.8, 3.2), trousers, 5))
    for side, (knee, ank) in zip((-1, 1), legs):
        g = 6 if side < 0 else 7
        p.append(Cap((-1.0, side * 3.2, 17.5), knee, 2.6, trousers, g))
        p.append(Cap(knee, ank, 2.2, trousers, g))
        p.append(Ell((ank[0] + 1.8, ank[1], ank[2] - 0.8), (3.2, 1.9, 1.6), shoe, g))
    # The torso, leaning back a little; the tie or the cardigan's front.
    p.append(Ell((-4.0, 0, 26.5), (4.6, 7.2, 8.2), shirt, 8))
    if tie:
        p.append(Ell((0.4, 0, 26.0), (0.7, 1.1, 5.2), tie, 9))
    if look == "bozena":
        p.append(Ell((0.2, 0, 27.0), (0.6, 2.2, 6.0), ramp(K["LINE"]), 9))
    if look == "marek":
        p.append(Ell((0.3, 0, 30.5), (0.6, 2.0, 2.2), ramp(K["LINE"]), 9))
    if look == "aga":
        p.append(Ell((0.5, 0, 28.0), (0.5, 2.6, 2.0), ramp(hexc("#27c4dc")), 9))
    # The arms: shoulder, elbow on the armrest, the hand on the knee.
    for s in (-1, 1):
        g = 10 if s < 0 else 11
        sh_ = (-4.5, s * 6.8, 31.0)
        el = (-1.0, s * 8.6, 22.0)
        hand = (5.0, s * 6.6, 20.6)
        p.append(Cap(sh_, el, 2.1, shirt, g))
        p.append(Cap(el, hand, 1.8, shirt, g))
        p.append(Ell((hand[0] + 0.8, hand[1], hand[2]), (1.7, 1.5, 1.5), skin, g))
    # The neck, the head (big: it reads at phone size), the hair, the eyes.
    p.append(Cap((-3.8, 0, 33.0), (-3.4, 0, 36.0), 2.1, skin, 12))
    p.append(Ell((-3.0, 0, 41.5), (6.2, 6.0, 6.4), skin, 12))
    hair_c = {"you": ((-4.6, 0, 44.6), (6.2, 6.5, 5.2)), "olek": ((-4.2, 0, 45.2), (6.3, 6.4, 4.8)),
              "bozena": ((-4.8, 0, 44.8), (6.1, 6.6, 5.2)), "brajan": ((-4.6, 0, 45.2), (6.0, 6.3, 4.6)),
              "aga": ((-4.8, 0, 44.4), (6.4, 6.8, 5.6)), "marek": ((-5.0, 0, 45.0), (5.8, 6.3, 4.6))}[look]
    p.append(Ell(hair_c[0], hair_c[1], hair, 13))
    if look == "you":
        p.append(Ell((-1.0, 2.5, 47.5), (3.0, 2.5, 2.0), hair, 13))  # a quiff
    if look == "olek":
        for k in range(3):
            p.append(Ell((-3.0 + k * 2.2, -2.0 + k * 2.0, 48.8), (1.8, 1.8, 2.4), hair, 13))
    if look == "bozena":
        p.append(Ell((-8.6, 0, 47.5), (3.2, 3.2, 3.0), hair, 13))  # the bun
        for s in (-1, 1):
            p.append(Ell((2.9, s * 2.3, 41.6), (0.5, 1.6, 1.4), (90, 60, 120, 255), 14))  # glasses
    if look == "aga":
        p.append(Ell((-7.0, 0, 36.5), (3.6, 5.8, 6.5), hair, 13))  # long hair down the back
        p.append(Cap((-3.0, -6.6, 41.0), (-3.4, 0, 49.6), 0.9, ramp(INK), 15))
        p.append(Cap((-3.4, 0, 49.6), (-3.0, 6.6, 41.0), 0.9, ramp(INK), 15))
        for s in (-1, 1):
            p.append(Ell((-3.0, s * 6.4, 41.0), (1.8, 1.3, 2.2), ramp(hexc("#27c4dc")), 15))
        p.append(Cap((-2.4, -6.4, 40.0), (2.4, -4.0, 37.6), 0.6, ramp(INK), 15))
    if look == "brajan":
        p.append(Ell((-3.0, 0, 37.0), (5.0, 7.0, 2.6), ramp(hexc("#2e7a4a")), 8))  # a hoodie collar
    if look != "bozena":
        for s in (-1, 1):
            p.append(Ell((2.9, s * 2.4, 41.6), (0.7, 0.95, 1.5), eye, 14))
    else:
        for s in (-1, 1):
            p.append(Ell((3.05, s * 2.3, 41.7), (0.5, 0.6, 0.9), eye, 14))
    p.append(Ell((3.05, 0, 38.6), (0.4, 1.4, 0.5), (150, 70, 60, 255), 14))
    return p


def riders(out, meta):
    cols = chair_colours()
    sh = Sheet(RW * HEADINGS * POSES, RH * len(LOOKS))
    for li, look in enumerate(LOOKS):
        for h in range(HEADINGS):
            for pose in range(POSES):
                cell = render(rider_model(look, pose, cols.get(look, K["CHROME"])), RW, RH, R_PIVOT, h * math.pi / 4, scale=1.05)
                sh.blit((h * POSES + pose) * RW, li * RH, cell)
        print("chair_art_sheets: rider %s" % look)
    sh.save(os.path.join(out, "riders.png"))
    meta["riders"] = {"cell": [RW, RH], "pivot": list(R_PIVOT), "headings": HEADINGS, "poses": POSES, "looks": LOOKS}


# --- coworkers -----------------------------------------------------------------------------------

FW, FH = 32, 36
F_PIVOT = (16, 33)
F_POSES = ["idle", "cheer", "clap", "point", "slump"]


def fan_model(look, pose, back):
    """A coworker from the waist up behind a cubicle wall, facing the camera (+x is south here) or,
    `back`, away from it."""
    skin = ramp(K["SKIN"][look % 4])
    hair = ramp([K["HAIR_BR"], K["HAIR_BK"], K["HAIR_BL"], K["COPPER"]][look % 4])
    shirt = ramp([K["LINE"], K["COBALT_L"], K["PEARL"], hexc("#e07a8a")][look % 4])
    tie = ramp([K["CUP"], K["INK"], K["COBALT"], K["GOLD"]][look % 4])
    eye = mix(INK, (0, 0, 0, 255), 0.3)
    p = []
    slump = pose == "slump"
    lean = 2.0 if slump else 0.0
    p.append(Ell((-0.5 + lean * 0.5, 0, 8.0), (4.4, 7.0, 8.0), shirt, 1))
    if not back:
        p.append(Ell((3.7, 0, 8.0), (0.6, 1.0, 5.0), tie, 2))
    hz = 20.5 - lean * 1.5
    hx = 0.5 + lean
    p.append(Cap((0, 0, 14), (hx * 0.6, 0, 16.5), 2.0, skin, 3))
    p.append(Ell((hx, 0, hz), (5.8, 5.6, 6.0), skin, 3))
    p.append(Ell((hx - 1.0, 0, hz + 2.2), (6.0, 6.0, 5.0), hair, 4))
    if not back:
        for s in (-1, 1):
            p.append(Ell((hx + 5.4, s * 2.2, hz - 0.2), (0.6, 0.8, 1.1 if not slump else 0.4), eye, 5))
        if pose in ("cheer", "clap"):
            p.append(Ell((hx + 5.4, 0, hz - 3.0), (0.6, 1.4, 1.0), (120, 40, 40, 255), 5))
    arms = {
        "idle": [((3, -6, 9), (7, -5, 3)), ((3, 6, 9), (7, 5, 3))],
        "cheer": [((0, -9, 18), (1, -10, 27)), ((0, 9, 18), (1, 10, 27))],
        "clap": [((5, -6, 12), (8, -1.5, 18)), ((5, 6, 12), (8, 1.5, 18))],
        "point": [((3, -6, 9), (7, -5, 3)), ((4, 10, 15), (6, 16, 22))],
        "slump": [((2, -7, 6), (3, -6, 0)), ((2, 7, 6), (3, 6, 0))],
    }[pose]
    for side, (el, hand) in zip((-1, 1), arms):
        g = 6 if side < 0 else 7
        sh_ = (-0.5, side * 6.4, 13.0)
        p.append(Cap(sh_, el, 1.9, shirt, g))
        p.append(Cap(el, hand, 1.7, shirt, g))
        p.append(Ell(hand, (1.7, 1.6, 1.7), skin, g))
    return p


def fans(out, meta):
    sh = Sheet(FW * len(F_POSES) * 2, FH * 4)
    for look in range(4):
        for f, back in enumerate((False, True)):
            for pi, pose in enumerate(F_POSES):
                # Facing the camera the model's +x points south (heading 90°); away, north (270°).
                cell = render(fan_model(look, pose, back), FW, FH, F_PIVOT, math.pi / 2 if not back else -math.pi / 2)
                sh.blit((f * len(F_POSES) + pi) * FW, look * FH, cell)
    sh.save(os.path.join(out, "fans.png"))
    meta["fans"] = {"cell": [FW, FH], "pivot": list(F_PIVOT), "poses": F_POSES, "facings": ["s", "n"], "looks": 4}


# --- props ---------------------------------------------------------------------------------------
# Built in metres x M (20 px a metre at the race zoom); the model faces +x, rendered at heading 0 unless
# said, so x is east and y is south.

M = 20.0


def bx(x0, y0, z0, x1, y1, z1, mat, g=0):
    return Box((x0 * M, y0 * M, z0 * M), (x1 * M, y1 * M, z1 * M), mat, g)


def desk_model(face, variant):
    """A cubicle desk 2.4 m wide: the wood top, a partition with its cap on the far side (`face` "s":
    the coworker sits behind it, the partition at the back), monitors, a mug, papers."""
    wood = ramp(K["WOOD_L"])
    wood_d = ramp(K["WOOD"])
    part = ramp([hexc("#8d96a0"), hexc("#7f8a7a"), hexc("#8a8296"), hexc("#7a8ea0")][variant % 4])
    cap = ramp(K["CHROME"])
    scr = ramp(K["SLATE_D"])
    glow = (120, 200, 240, 255) if variant % 2 == 0 else (150, 230, 170, 255)
    p = []
    w = 1.2
    # The top and its legs; the modesty panel.
    p.append(bx(-w, -0.4, 0.70, w, 0.4, 0.75, wood, 1))
    p.append(bx(-w + 0.02, -0.38 if face == "n" else 0.30, 0.05, w - 0.02, -0.30 if face == "n" else 0.38, 0.70, wood_d, 2))
    for sx in (-w + 0.05, w - 0.1):
        p.append(bx(sx, -0.35, 0.0, sx + 0.05, 0.35, 0.7, ramp(K["STEEL_D"]), 2))
    # The partition behind the worker ("s": the worker sits north of the desk, facing us) or across the
    # desk from it ("n": the worker sits south, its back to us).
    py = -1.2 if face == "s" else -0.5
    p.append(bx(-w - 0.05, py, 0.0, w + 0.05, py + 0.06, 1.25, part, 3))
    p.append(bx(-w - 0.07, py - 0.01, 1.25, w + 0.07, py + 0.07, 1.30, cap, 3))
    # Two monitors, facing the worker; a mug, papers, a plant on one variant.
    for k, mx in enumerate((-0.55, 0.45)):
        my = -0.22 if face == "n" else 0.22
        p.append(bx(mx - 0.32, my - 0.03, 0.80, mx + 0.32, my + 0.03, 1.18, scr, 4 + k))
        p.append(bx(mx - 0.04, my - 0.02, 0.75, mx + 0.04, my + 0.02, 0.82, ramp(K["STEEL_D"]), 4 + k))
        if face == "n":
            # The worker faces north: the lit screen is on the monitor's south side, towards us.
            p.append(bx(mx - 0.28, my + 0.031, 0.84, mx + 0.28, my + 0.04, 1.14, (glow, glow, glow, glow), 6 + k))
    mug = ramp([K["LINE"], K["CUP"], K["GOLD"], K["COBALT_L"]][variant % 4])
    p.append(Cap((0.95 * M, 0.15 * M, 0.76 * M), (0.95 * M, 0.15 * M, 0.86 * M), 0.05 * M, mug, 8))
    p.append(bx(-1.05, 0.05, 0.75, -0.75, 0.30, 0.77, ramp(K["LINE"]), 9))
    if variant % 2 == 1:
        p.append(bx(0.0, 0.08, 0.75, 0.25, 0.26, 0.78, ramp(K["FRIES"]), 9))
    # Pinned papers on the partition, the side towards the worker.
    side = py + 0.065
    p.append(bx(-0.9, side, 0.95, -0.65, side + 0.01, 1.18, ramp(K["LINE"]), 10))
    p.append(bx(0.85, side, 1.0, 1.05, side + 0.01, 1.2, ramp(K["FRIES"]), 10))
    return p


def chair_model(col):
    """An office chair seen empty (meeting rooms, desks): seat, back, base."""
    p = []
    seat = ramp(col)
    steel = ramp(K["STEEL"])
    for k in range(5):
        a = math.radians(36 + k * 72)
        p.append(Cap((0, 0, 3), (6 * math.cos(a), 6 * math.sin(a), 2), 1.0, steel, 1))
    p.append(Cap((0, 0, 3), (0, 0, 10), 1.1, steel, 1))
    p.append(Ell((0, 0, 11.5), (6.5, 6.5, 2.0), seat, 2))
    p.append(Ell((-6.5, 0, 19), (1.8, 5.5, 7.0), seat, 3))
    return p


def ficus_model(s, kind):
    pot = ramp(K["BRICK_L"]) if kind == 0 else ramp(hexc("#e8e4dc"))
    leaf = ramp(K["CUCUMBER"])
    leaf2 = ramp(K["LETTUCE"])
    p = [Cap((0, 0, 0), (0, 0, 7 * s), 5 * s, pot, 1), Ell((0, 0, 7 * s), (5.4 * s, 5.4 * s, 1.0 * s), ramp(K["WOOD_D"]), 1)]
    p.append(Cap((0, 0, 7 * s), (0, 0, 18 * s), 0.8 * s, ramp(K["WOOD_D"]), 2))
    rnd = random.Random(7 + int(s * 10) + kind)
    for k in range(9):
        a = rnd.random() * math.tau
        r = rnd.uniform(1.5, 5.5) * s
        z = rnd.uniform(14, 26) * s
        p.append(Ell((r * math.cos(a), r * math.sin(a), z), (4.2 * s, 4.2 * s, 3.4 * s), leaf if k % 3 else leaf2, 3 + k % 2))
    return p


def cooler_model():
    body = ramp(K["LINE"])
    water = ramp(hexc("#7fc6ee"))
    return [Box((-4, -4, 0), (4, 4, 17), body, 1), Box((-4.2, -4.2, 16), (4.2, 4.2, 17.5), ramp(K["CHROME"]), 1),
            Cap((0, 0, 18.5), (0, 0, 27), 3.8, water, 2), Ell((4.1, -1.5, 12), (0.4, 0.8, 0.8), ramp(K["CUP"]), 3),
            Ell((4.1, 1.5, 12), (0.4, 0.8, 0.8), ramp(K["COBALT_L"]), 3)]


def printer_model():
    body = ramp(hexc("#d8dcdc"))
    return [bx(-0.45, -0.3, 0, 0.45, 0.3, 0.75, body, 1), bx(-0.43, -0.28, 0.75, 0.43, 0.28, 0.9, ramp(K["CHROME"]), 2),
            bx(-0.3, 0.1, 0.55, 0.3, 0.31, 0.62, ramp(K["SLATE_D"]), 3), bx(-0.25, 0.0, 0.9, 0.25, 0.25, 0.93, ramp(K["LINE"]), 4),
            bx(0.25, 0.30, 0.66, 0.3, 0.31, 0.7, ((95, 211, 138, 255),) * 4, 5)]


def stool_model():
    return [Cap((0, 0, 0), (0, 0, 14), 1.0, ramp(K["STEEL"]), 1), Ell((0, 0, 0.5), (4, 4, 0.6), ramp(K["STEEL_D"]), 1),
            Cap((0, 0, 15), (0, 0, 16.5), 4.2, ramp(K["WOOD"]), 2)]


def sofa_model():
    c = ramp(K["COBALT"])
    d = ramp(K["COBALT_D"])
    return [bx(-0.9, -0.35, 0.0, 0.9, 0.35, 0.40, c, 1), bx(-0.9, -0.42, 0.0, 0.9, -0.2, 0.85, d, 2),
            bx(-1.0, -0.42, 0.0, -0.82, 0.38, 0.6, d, 3), bx(0.82, -0.42, 0.0, 1.0, 0.38, 0.6, d, 3)]


def table_model(rx, ry, top, cloth=False):
    p = [Cap((0, 0, 0), (0, 0, 14), 1.4, ramp(K["STEEL_D"]), 1), Ell((0, 0, 0.6), (5, 5, 0.6), ramp(K["STEEL_D"]), 1)]
    p.append(Cap((0, 0, 14.5), (0, 0, 15.5), 1, ramp(top), 2))
    p.append(Ell((0, 0, 15), (rx, ry, 1.3), ramp(top), 2))
    if cloth:
        p.append(Ell((0, 0, 13), (rx * 1.02, ry * 1.02, 3), ramp(K["PEARL"]), 2))
    return p


def espresso_model():
    s = ramp(K["CHROME"])
    d = ramp(K["STEEL_D"])
    return [bx(-0.35, -0.22, 0, 0.35, 0.22, 0.45, s, 1), bx(-0.33, 0.1, 0.25, 0.33, 0.23, 0.38, d, 2),
            bx(-0.25, 0.22, 0.30, -0.15, 0.27, 0.36, ramp(INK), 3), bx(0.12, 0.22, 0.30, 0.22, 0.27, 0.36, ramp(INK), 3),
            bx(-0.2, -0.15, 0.45, -0.05, 0.0, 0.52, ramp(K["LINE"]), 4), bx(0.02, -0.15, 0.45, 0.17, 0.0, 0.52, ramp(K["LINE"]), 4),
            bx(-0.28, 0.22, 0.40, -0.1, 0.23, 0.43, ((95, 211, 138, 255),) * 4, 5)]


def fridge_model():
    b = ramp(K["FRIDGE"])
    return [bx(-0.35, -0.3, 0, 0.35, 0.3, 1.8, b, 1), bx(-0.35, 0.3, 1.1, 0.35, 0.31, 1.11, ramp(K["CHALK_D"]), 2),
            bx(0.22, 0.3, 1.25, 0.25, 0.33, 1.6, ramp(K["STEEL_D"]), 3), bx(0.22, 0.3, 0.6, 0.25, 0.33, 1.0, ramp(K["STEEL_D"]), 3),
            bx(-0.25, 0.31, 1.4, -0.12, 0.32, 1.52, ramp(K["FRIES"]), 4)]


def cake_model(tiers):
    p = [Ell((0, 0, 0.4), (8.5, 7.5, 0.8), ramp(K["LINE"]), 1)]
    for k in range(tiers):
        r = 7 - k * 2.0
        p.append(Cap((0, 0, 1 + k * 4.4), (0, 0, 3.6 + k * 4.4), r, ramp(K["SAUCE_P"]), 2 + k))
        p.append(Ell((0, 0, 4.6 + k * 4.4), (r, r, 0.8), ramp(K["PEARL"]), 2 + k))
    top = 5.6 + (tiers - 1) * 4.4
    p.append(Cap((0, 0, top), (0, 0, top + 3), 0.5, ramp(K["LINE"]), 9))
    p.append(Ell((0, 0, top + 3.8), (0.6, 0.6, 0.9), ramp(K["AMBER"]), 9))
    return p


def mug_model(tipped):
    c = ramp(K["LINE"])
    if tipped:
        return [Cap((-2.5, 0, 2), (3, 1, 2), 2.0, c, 1), Ell((3.4, 1.1, 2), (0.6, 1.6, 1.6), ramp(hexc("#4a2a18")), 2)]
    return [Cap((0, 0, 0), (0, 0, 4), 2.0, c, 1), Ell((0, 0, 4.1), (1.6, 1.6, 0.4), ramp(hexc("#4a2a18")), 2)]


def tray_model(full):
    p = [bx(-0.3, -0.2, 0.0, 0.3, 0.2, 0.05, ramp(K["STEEL_D"]), 1)]
    for s in (-0.3, 0.27):
        p.append(bx(s, -0.2, 0.0, s + 0.03, 0.2, 0.12, ramp(K["CHROME"]), 2))
    if full:
        for k in range(3):
            p.append(bx(-0.24 + k * 0.01, -0.16, 0.05 + k * 0.03, 0.22 + k * 0.01, 0.15, 0.07 + k * 0.03, ramp(K["LINE"]), 3 + k))
    return p


def wet_model(down):
    y = ramp(K["FRIES"])
    if down:
        return [bx(-0.3, -0.15, 0, 0.3, 0.15, 0.05, y, 1)]
    return [Box((-1, -5, 0), (1, 5, 16), y, 1), Box((1.0, -2, 4), (1.2, 2, 12), ramp(INK), 2)]


def person_model():
    """The one out of the lift: standing, a box of papers."""
    m = fan_model(3, "idle", False)
    p = [Cap((0, -2.5, 0), (0, -2.5, 14), 2.0, ramp(K["JEANS"]), 8), Cap((0, 2.5, 0), (0, 2.5, 14), 2.0, ramp(K["JEANS"]), 9)]
    for q in m:
        q2 = q
        if isinstance(q, Ell):
            q2 = Ell((q.c[0], q.c[1], q.c[2] + 14), q.r, q.mat, q.group)
        elif isinstance(q, Cap):
            q2 = Cap((q.a[0], q.a[1], q.a[2] + 14), (q.b[0], q.b[1], q.b[2] + 14), q.r, q.mat, q.group)
        p.append(q2)
    p.append(Box((4, -5, 16), (9, 5, 22), ramp(K["KRAFT"]), 10))
    return p


def props(out, meta):
    items = []  # (name, w, h, pivot, prims, heading)
    for face in ("s", "n"):
        for v in range(4):
            items.append(("desk_%s%d" % (face, v), 56, 60, (28, 44), desk_model(face, v), 0.0))
    for name, col in (("mchair", K["SLATE_L"]), ("mchair_b", K["COBALT_D"])):
        for h in range(4):
            items.append(("%s%d" % (name, h), 26, 32, (13, 25), chair_model(col), h * math.pi / 2))
    items.append(("ficus", 26, 40, (13, 36), ficus_model(1.0, 0), 0.0))
    items.append(("plant", 20, 30, (10, 27), ficus_model(0.7, 1), 0.0))
    items.append(("cooler", 14, 34, (7, 30), cooler_model(), 0.0))
    items.append(("printer", 24, 26, (12, 20), printer_model(), 0.0))
    items.append(("stool", 14, 22, (7, 19), stool_model(), 0.0))
    items.append(("sofa", 44, 32, (22, 24), sofa_model(), 0.0))
    items.append(("table_round", 40, 32, (20, 22), table_model(16, 13, K["WOOD_L"], True), 0.0))
    items.append(("table_bar", 32, 28, (16, 22), table_model(13, 7, K["WOOD"]), 0.0))
    items.append(("table_oval", 72, 40, (36, 24), table_model(32, 12, K["WOOD_L"]), 0.0))
    items.append(("espresso", 20, 26, (10, 19), espresso_model(), 0.0))
    items.append(("fridge", 20, 44, (10, 38), fridge_model(), 0.0))
    for t in (1, 2, 3):
        items.append(("cake%d" % t, 22, 26, (11, 21), cake_model(t), 0.0))
    items.append(("mug_tipped", 14, 10, (6, 7), mug_model(True), 0.3))
    items.append(("tray", 18, 14, (9, 9), tray_model(True), 0.0))
    items.append(("tray_empty", 18, 14, (9, 9), tray_model(False), 0.0))
    items.append(("wet", 12, 20, (6, 17), wet_model(False), math.pi / 2))
    items.append(("wet_down", 16, 10, (8, 6), wet_model(True), 0.0))
    items.append(("ficus_standing", 24, 34, (12, 31), ficus_model(0.85, 0), 0.0))
    items.append(("person", 24, 44, (12, 40), person_model(), math.pi / 2))
    sh = Sheet(512, 256)
    x = y = 0
    row_h = 0
    rects = {}
    for name, w, h, piv, prims, head in items:
        if x + w > sh.w:
            x = 0
            y += row_h + 2
            row_h = 0
        cell = render(prims, w, h, piv, head)
        sh.blit(x, y, cell)
        rects[name] = [x, y, w, h, piv[0], piv[1]]
        x += w + 2
        row_h = max(row_h, h)
    y += row_h + 2
    x = 0
    # 2D pieces: the coffee spill, the ficus knocked down, sticky notes, an envelope, a sheet, the arrow,
    # the item icons (32 x 32), the chevron.
    def put(name, w, h, draw):
        nonlocal x, y, row_h
        if x + w > sh.w:
            x = 0
            y += row_h + 2
            row_h = 0
        draw(x, y)
        rects[name] = [x, y, w, h, w // 2, h // 2]
        x += w + 2
        row_h = max(row_h, h)
    row_h = 0
    put("spill", 36, 20, lambda a, b: _spill(sh, a, b, False))
    put("spill_dull", 36, 20, lambda a, b: _spill(sh, a, b, True))
    put("ficus_down", 26, 14, lambda a, b: _ficus_down(sh, a, b))
    put("notes", 24, 20, lambda a, b: _notes(sh, a, b))
    put("env", 13, 10, lambda a, b: _env(sh, a, b))
    put("sheet", 8, 7, lambda a, b: _sheet(sh, a, b))
    put("arrow", 11, 11, lambda a, b: _arrow(sh, a, b))
    for it in ("espresso", "notes", "ooo", "reply_all"):
        put("i_" + it, 32, 32, lambda a, b, it=it: _icon(sh, a, b, it))
    for ph in range(3):
        put("chev%d" % ph, 16, 16, lambda a, b, ph=ph: _chev(sh, a, b, ph))
    sh.h = y + row_h + 2
    sh.px = sh.px[:sh.h]
    sh.save(os.path.join(out, "props.png"))
    meta["props"] = rects


def _spill(sh, x0, y0, dull):
    rnd = random.Random(11)
    dark = hexc("#3a2214") if not dull else hexc("#2e2a2a")
    mid = hexc("#5a3420") if not dull else hexc("#3a3434")
    blobs = [(18, 10, 13, 6), (9, 12, 6, 4), (27, 8, 6, 4), (14, 6, 5, 3), (24, 14, 5, 3)]
    for y in range(20):
        for x in range(36):
            inside = any(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1 for cx, cy, rx, ry in blobs)
            if inside:
                edge = any(0.7 < ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1 for cx, cy, rx, ry in blobs)
                sh.put(x0 + x, y0 + y, (mid if not edge else dark)[:3] + (235,))
    for k in range(5):
        sh.put(x0 + rnd.randint(2, 33), y0 + rnd.randint(1, 18), dark[:3] + (220,))
    if not dull:
        for x in range(12, 21):
            sh.put(x0 + x, y0 + 8 - (x - 12) // 4, (190, 240, 250, 200))
        sh.put(x0 + 22, y0 + 6, (230, 250, 255, 230))


def _ficus_down(sh, x0, y0):
    cell = render(ficus_model(0.8, 0), 26, 40, (13, 36), 0.0)
    # Lay it down: rotate the standing sprite a quarter turn (rows to columns), squashed.
    for y in range(40):
        for x in range(26):
            c = cell[y][x]
            if c[3]:
                nx, ny = 25 - y * 25 // 40, x * 13 // 26
                sh.put(x0 + nx, y0 + ny, c)


def _notes(sh, x0, y0):
    cols = [K["FRIES"], K["SAUCE_P"], K["LETTUCE"], hexc("#7fd4f0")]
    spots = [(2, 3), (10, 1), (15, 8), (4, 11), (12, 13), (1, 15), (18, 15), (19, 3)]
    for k, (nx, ny) in enumerate(spots):
        c = cols[k % 4]
        for y in range(4):
            for x in range(5):
                sh.put(x0 + nx + x, y0 + ny + y, c if y else mix(c, (255, 255, 255, 255), 0.4))
        sh.put(x0 + nx + 4, y0 + ny + 3, mix(c, INK, 0.3))


def _env(sh, x0, y0):
    sh.rect(x0, y0, 13, 10, K["LINE"])
    for x in range(13):
        sh.put(x0 + x, y0, K["ALERT"])
        sh.put(x0 + x, y0 + 9, K["ALERT"])
    for y in range(10):
        sh.put(x0, y0 + y, K["ALERT"])
        sh.put(x0 + 12, y0 + y, K["ALERT"])
    for k in range(6):
        sh.put(x0 + 1 + k, y0 + 1 + k * 4 // 6, K["ALERT"])
        sh.put(x0 + 11 - k, y0 + 1 + k * 4 // 6, K["ALERT"])


def _sheet(sh, x0, y0):
    sh.rect(x0, y0, 8, 7, K["LINE"])
    sh.rect(x0 + 1, y0 + 2, 6, 1, K["CHALK_D"])
    sh.rect(x0 + 1, y0 + 4, 4, 1, K["CHALK_D"])


def _arrow(sh, x0, y0):
    for y in range(11):
        for x in range(11):
            if abs(x - 5) + abs(y - 5) <= 5 and (abs(x - 5) <= 1 or abs(y - 5) <= 1 or abs(x - 5) + abs(y - 5) <= 2):
                sh.put(x0 + x, y0 + y, K["GOLD"])


def _icon(sh, x0, y0, it):
    if it == "espresso":
        cell = render(_cup_icon(), 32, 32, (16, 26), 0.0, ol=INK)
        sh.blit(x0, y0, cell)
        for k, sx in enumerate((12, 16, 20)):
            for yy in range(4):
                sh.put(x0 + sx + (1 if (yy + k) % 2 else 0), y0 + 2 + yy, (230, 230, 230, 200))
    elif it == "notes":
        for k, (ox, oy, c) in enumerate(((10, 4, K["SAUCE_P"]), (5, 9, K["FRIES"]))):
            sh.rect(x0 + ox, y0 + oy, 17, 17, mix(c, INK, 0.5))
            sh.rect(x0 + ox, y0 + oy, 16, 16, c)
            sh.rect(x0 + ox, y0 + oy, 16, 3, mix(c, (255, 255, 255, 255), 0.35))
        for k in range(3):
            sh.rect(x0 + 8, y0 + 15 + k * 3, 10 - k * 3, 1, K["INK"])
    elif it == "ooo":
        for y in range(32):
            for x in range(32):
                d = math.hypot(x - 15.5, y - 15.5)
                if d <= 12:
                    sh.put(x0 + x, y0 + y, K["GO"] if d < 10.5 else mix(K["GO"], INK, 0.5))
        sh.rect(x0 + 15, y0 + 8, 2, 9, K["INK"])
        sh.rect(x0 + 15, y0 + 15, 6, 2, K["INK"])
        sh.rect(x0 + 9, y0 + 9, 3, 2, (255, 255, 255, 120))
    else:
        sh.rect(x0 + 3, y0 + 8, 26, 18, K["LINE"])
        for x in range(26):
            sh.put(x0 + 3 + x, y0 + 8, K["ALERT"])
            sh.put(x0 + 3 + x, y0 + 25, K["ALERT"])
        for y in range(18):
            sh.put(x0 + 3, y0 + 8 + y, K["ALERT"])
            sh.put(x0 + 28, y0 + 8 + y, K["ALERT"])
        for k in range(12):
            sh.put(x0 + 4 + k, y0 + 9 + k * 8 // 12, K["ALERT"])
            sh.put(x0 + 27 - k, y0 + 9 + k * 8 // 12, K["ALERT"])
        for y in range(8):
            for x in range(8):
                if math.hypot(x - 3.5, y - 3.5) <= 4:
                    sh.put(x0 + 21 + x, y0 + 2 + y, K["ALERT"])
        sh.rect(x0 + 24, y0 + 3, 2, 3, K["LINE"])
        sh.rect(x0 + 24, y0 + 7, 2, 1, K["LINE"])


def _cup_icon():
    c = ramp(K["LINE"])
    return [Ell((0, 0, 0.6), (11, 9, 1.2), c, 1), Cap((0, 0, 1.5), (0, 0, 12), 7.5, c, 2),
            Ell((0, 0, 12.6), (6.6, 6.6, 0.8), ramp(hexc("#5a3018")), 3), Cap((0, 8.5, 6), (0, 9.5, 10), 2.2, c, 4)]


def _chev(sh, x0, y0, ph):
    """A gold chevron (pointing +x), phase `ph` lights the tip."""
    for y in range(16):
        for x in range(16):
            d = abs(y - 7.5)
            on = 0 <= x - d * 0.6 - 2 < 6
            if not on:
                continue
            u = x - d * 0.6 - 2
            c = K["AMBER"] if u < 1.5 else (K["GOLD"] if u < 4.5 else K["PEARL"])
            if ph == 1 and u >= 3:
                c = K["PEARL"]
            if ph == 2:
                c = mix(c, K["AMBER"], 0.4)
            sh.put(x0 + x, y0 + y, c)


# --- effects -------------------------------------------------------------------------------------

def fx(out, meta):
    sh = Sheet(128, 24)
    rects = {}
    # The chair's soft shadow, 24 x 9 (three alphas, dithered at the rim).
    for y in range(9):
        for x in range(24):
            d = ((x - 11.5) / 11.5) ** 2 + ((y - 4) / 4.2) ** 2
            if d <= 1:
                a = 110 if d < 0.45 else (80 if d < 0.8 else (55 if (x + y) % 2 == 0 else 0))
                if a:
                    sh.put(x, y, (10, 14, 32, a))
    rects["shadow"] = [0, 0, 24, 9, 12, 4]
    # Caster dust: four puffs, 12 x 8, from dense to gone.
    for k in range(4):
        for y in range(8):
            for x in range(12):
                d = math.hypot((x - 5.5) / (5.5 - k * 0.6), (y - 4) / (3.5 - k * 0.5))
                if d <= 1 and (k < 2 or (x + y + k) % 2 == 0):
                    a = int((220 - k * 50) * (1.0 - d * 0.5))
                    sh.put(26 + k * 14 + x, y, (232, 236, 240, max(0, a)))
        rects["dust%d" % k] = [26 + k * 14, 0, 12, 8, 6, 4]
    # Boost streaks: a long gold stroke fading back, 3 widths.
    for k in range(3):
        for x in range(24):
            for y in range(3 - (1 if k == 2 else 0)):
                a = int(255 * (1 - x / 24.0))
                c = K["PEARL"] if x < 4 else (K["GOLD"] if x < 14 else K["AMBER"])
                sh.put(x, 12 + k * 4 + y, c[:3] + (a,))
        rects["streak%d" % k] = [0, 12 + k * 4, 24, 3, 0, 1]
    # The tow's wake: two faint strokes.
    for x in range(16):
        for y in (0, 4):
            sh.put(30 + x, 13 + y, (207, 238, 242, int(150 * (1 - x / 16.0))))
    rects["wake"] = [30, 12, 16, 7, 0, 3]
    sh.save(os.path.join(out, "fx.png"))
    meta["fx"] = rects


# --- the skyline and the city below --------------------------------------------------------------

SKY_W, SKY_H = 1600, 160


def _palace(sh, cx, base, scale, col, lit, rnd, night):
    """The Palace of Culture and Science, front on: the wide stepped base, the stepped tower, the crown,
    the spire."""
    s = scale
    tiers = [  # (half width, height) from the ground up
        (62, 18), (44, 14), (30, 22), (24, 30), (19, 16), (15, 12), (12, 10), (9, 8), (6.5, 7), (4.5, 6)]
    y = base
    for hw, hh in tiers:
        hw *= s
        hh *= s
        sh.rect(cx - hw, y - hh, hw * 2, hh, col)
        # Pinnacles at the corners of each step.
        sh.rect(cx - hw, y - hh - 2 * s, max(1, 2 * s), 2 * s, col)
        sh.rect(cx + hw - max(1, 2 * s), y - hh - 2 * s, max(1, 2 * s), 2 * s, col)
        # Windows: vertical piers.
        for wx in range(int(cx - hw + 2), int(cx + hw - 1), 3):
            for wy in range(int(y - hh + 2), int(y - 1), 3):
                if night and rnd.random() < 0.35:
                    sh.put(wx, wy, lit)
                elif not night:
                    sh.put(wx, wy, lit)
        y -= hh
    # The spire.
    for k in range(int(28 * s)):
        w = max(1, int((3 - k / (10 * s)) * s))
        sh.rect(cx - w // 2, y - k, max(1, w), 1, col)
    if night:
        sh.put(int(cx), int(y - 28 * s), (255, 80, 80, 255))


def sky(out, meta):
    rnd_all = random.Random(45)
    for kind in ("day", "dusk", "night"):
        rnd = random.Random(45)
        sh = Sheet(SKY_W, SKY_H)
        night = kind == "night"
        top, bot = {"day": (hexc("#6fa8dc"), hexc("#cfe6f2")), "dusk": (hexc("#3a4a8a"), hexc("#f0a070")),
                    "night": (hexc("#0a1028"), hexc("#26365c"))}[kind]
        horizon = 104
        for y in range(SKY_H):
            t = min(1.0, y / float(horizon))
            for x in range(SKY_W):
                # A 4x4 ordered dither between bands, so the gradient stays pixel art.
                bayer = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]][y % 4][x % 4] / 16.0
                tt = min(1.0, int(t * 8 + bayer) / 8.0)
                sh.px[y][x] = mix(top, bot, tt)
        if kind != "night":
            # Clouds: long flat bands.
            for k in range(9):
                cx, cy = rnd.randint(0, SKY_W), rnd.randint(14, 70)
                for j in range(rnd.randint(3, 6)):
                    w = rnd.randint(30, 90)
                    sh.rect(cx + rnd.randint(-40, 40), cy + j * 3, w, 3, (255, 255, 255, 70 if kind == "day" else 50))
        else:
            for k in range(140):
                sh.put(rnd.randint(0, SKY_W - 1), rnd.randint(0, 80), (220, 230, 255, rnd.choice([120, 200, 255])))
        # The far skyline: three layers, farther paler; the Palace once, between the middle layers.
        far = mix(bot, top, 0.35) if not night else hexc("#1a2448")
        mid = mix(far, INK, 0.25) if not night else hexc("#141c38")
        near = mix(far, INK, 0.5) if not night else hexc("#0e1428")
        lit = (255, 220, 140, 255)
        win = mix(near, (255, 255, 255, 255), 0.25) if not night else lit
        for layer, (col, hmin, hmax, wmin, wmax) in enumerate(((far, 6, 22, 8, 26), (mid, 8, 40, 10, 22), (near, 10, 30, 14, 40))):
            x = -rnd.randint(0, 20)
            while x < SKY_W:
                w = rnd.randint(wmin, wmax)
                h = rnd.randint(hmin, hmax)
                if layer == 1 and rnd.random() < 0.12 and abs(x - 470) > 70:
                    h = rnd.randint(46, 64)  # a tower (Wola's glass)
                if abs(x + w * 0.5 - 470) < 60:
                    h = min(h, 12 if layer == 1 else 7)  # the Palace stands clear
                base = horizon + 8 + layer * 10
                sh.rect(x, base - h, w, SKY_H - base + h, col)
                if layer > 0:
                    for wy in range(base - h + 3, base, 4 if layer == 1 else 3):
                        for wx in range(x + 2, x + w - 2, 3):
                            if (not night and rnd.random() < 0.25) or (night and rnd.random() < 0.3):
                                sh.put(wx, wy, win)
                x += w + rnd.randint(0, 4)
            if layer == 1:
                stone = mix(hexc("#b8a88c"), far, 0.45) if not night else hexc("#2a3460")
                _palace(sh, 470, horizon + 22, 0.46, stone, mix(stone, INK, 0.25) if not night else lit, rnd, night)
        # The haze over the bottom.
        for y in range(horizon + 20, SKY_H):
            a = int(90 * (y - horizon - 20) / float(SKY_H - horizon - 20))
            for x in range(SKY_W):
                sh.put(x, y, bot[:3] + (a,))
        sh.save(os.path.join(out, "sky_%s.png" % kind))
    meta["sky"] = {"size": [SKY_W, SKY_H], "horizon": 104, "palace_x": 470}
    # The city below: a 256 x 256 tile of 3/4 blocks (roofs and their south faces), seen from 180 m.
    for kind in ("day", "night"):
        rnd = random.Random(180)
        night = kind == "night"
        sh = Sheet(256, 256)
        street = hexc("#3a3e44") if not night else hexc("#10141e")
        sh.rect(0, 0, 256, 256, street)
        # Streets every 64 px with lamps at night; blocks of buildings.
        for by_ in range(0, 256, 64):
            for bx_ in range(0, 256, 64):
                y = by_ + 6
                while y < by_ + 58:
                    x = bx_ + 6
                    h = rnd.randint(10, 18)
                    while x < bx_ + 58:
                        w = rnd.randint(9, 20)
                        w = min(w, bx_ + 58 - x)
                        tone = rnd.choice([K["CONCRETE"], K["CONCRETE_D"], hexc("#a89c8a"), K["BRICK_D"], hexc("#8a9aa8")])
                        if night:
                            tone = mix(tone, INK, 0.7)
                        face = rnd.randint(3, 6)
                        rh = h - face
                        sh.rect(x, y, w - 1, rh, tone)
                        sh.rect(x, y, w - 1, 1, mix(tone, (255, 255, 255, 255), 0.25))
                        sh.rect(x, y + rh, w - 1, face, mix(tone, INK, 0.35))
                        for wx in range(x + 1, x + w - 2, 2):
                            if (not night) or rnd.random() < 0.45:
                                sh.put(wx, y + rh + 1, (255, 214, 130, 255) if night else mix(tone, hexc("#9cc8e8"), 0.5))
                        if rnd.random() < 0.2 and not night:
                            sh.rect(x + 2, y + 2, 3, 2, K["STEEL_D"])
                        x += w
                    y += h + 1
                if rnd.random() < 0.3:
                    # A courtyard of trees.
                    tx, ty = bx_ + rnd.randint(10, 40), by_ + rnd.randint(10, 40)
                    for k in range(6):
                        c = K["CUCUMBER"] if not night else hexc("#1a2a24")
                        r = rnd.randint(2, 4)
                        cx, cy = tx + rnd.randint(0, 12), ty + rnd.randint(0, 10)
                        for yy in range(-r, r + 1):
                            for xx in range(-r, r + 1):
                                if xx * xx + yy * yy <= r * r:
                                    sh.put(cx + xx, cy + yy, c if yy < 0 else mix(c, INK, 0.3))
            if night:
                for x in range(0, 256, 8):
                    sh.put(x, by_ + 2, (255, 200, 110, 255))
        sh.save(os.path.join(out, "below_%s.png" % kind))


def floors(out, meta):
    """Seamless 64 x 64 weave tiles: a low-contrast twill (two values a tile, a third in flecks) and a
    few darker scuffs, so the carpet reads as carpet without beating the riders."""
    def weave(base, name, seed, scuff):
        rnd = random.Random(seed)
        sh = Sheet(64, 64)
        lo = mix(base, INK, 0.18)
        hi = mix(base, (255, 255, 255, 255), 0.06)
        for y in range(64):
            for x in range(64):
                c = base
                if (x + y * 2) % 6 == 0 or (x * 2 - y) % 9 == 0:
                    c = lo
                elif (x + y) % 11 == 0:
                    c = hi
                if rnd.random() < 0.03:
                    c = mix(c, INK, 0.12)
                sh.px[y][x] = c
        # Carpet tile seams every 32 px, one value darker.
        for k in range(64):
            for t in (0, 32):
                sh.px[t][k] = mix(sh.px[t][k], INK, 0.12)
                sh.px[k][t] = mix(sh.px[k][t], INK, 0.12)
        for k in range(scuff):
            cx, cy = rnd.randint(0, 63), rnd.randint(0, 63)
            for j in range(rnd.randint(4, 9)):
                sh.px[(cy + j // 3) % 64][(cx + j) % 64] = mix(base, INK, 0.25)
        sh.save(os.path.join(out, name))
    weave(K["CARPET"], "carpet.png", 1, 5)
    weave(K["CARPET_L"], "lane.png", 2, 8)
    sh = Sheet(32, 32)
    for y in range(32):
        for x in range(32):
            g = x % 16 == 0 or y % 16 == 0
            t = mix(K["TILE"], hexc("#8a8478"), 0.35)
            sh.px[y][x] = mix(t, INK, 0.25) if g else (t if ((x // 16) + (y // 16)) % 2 == 0 else mix(t, INK, 0.08))
    sh.save(os.path.join(out, "tiles.png"))
    sh = Sheet(32, 32)
    for y in range(32):
        for x in range(32):
            # Pale oak boards, a seam every 8 rows, the joints staggered.
            base = hexc("#a88a64") if (y // 8) % 2 == 0 else hexc("#a2845e")
            seam = y % 8 == 0 or (x + (y // 8) * 11) % 32 == 0
            sh.px[y][x] = mix(base, INK, 0.25) if seam else base
    sh.save(os.path.join(out, "room.png"))


def main():
    out = os.path.join(ROOT, "game", "art", "chair_race")
    only = None
    for a in sys.argv[1:]:
        if a.startswith("--out="):
            out = os.path.join(ROOT, a[6:])
        elif a.startswith("--only="):
            only = a[7:].split(",")
    os.makedirs(out, exist_ok=True)
    meta_path = os.path.join(ROOT, "game", "data", "chair_art.json")
    meta = json.load(open(meta_path)) if os.path.exists(meta_path) else {}
    meta["view"] = {"sin_a": SIN_A, "exag": EXAG, "light": list(LIGHT)}
    for name, fn in (("floors", floors), ("riders", riders), ("fans", fans), ("props", props), ("fx", fx), ("sky", sky)):
        if only is None or name in only:
            fn(out, meta)
    with open(meta_path, "w") as f:
        json.dump(meta, f, indent=1, sort_keys=True)
        f.write("\n")
    print("chair_art_sheets: OK (%s)" % os.path.relpath(out, ROOT))


if __name__ == "__main__":
    main()
