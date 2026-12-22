#!/usr/bin/env python3
"""The car park beside Młotek (Smolna / Al. Jerozolimskie, by Powiśle station), as it really is.

    python3 -I tools/mlotek_carpark.py [game/map/centrum.json] [--dry]   (lays the ground on a baked map)
    python3 -I tools/mlotek_carpark.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)
    python3 -I tools/mlotek_carpark.py --write-objects                   (cars, lamps, bollards → road_objects.json)
    python3 -I tools/mlotek_carpark.py --addresses [OUT.json]            (every car and lamp by name, for a light score)

F, 2026-12-22 (the "Młotek" light reel): the game drew one empty asphalt field here. The real place
(3D Tiles from above, Street View 2026-06 and 2022-06, Mapillary 2026; docs/areas/mlotek_carpark.md)
is two double rows and one single row of cars, noses to asphalt aisles, standing on granite setts
with a dashed white line along the aisle; a paved spine with swan-neck double lanterns runs down each
double row, whose ends are rounded paved noses with black bollards; more cars stand along the north
kerb and nose-in to the forecourt.

One layout, in the lot's own frame (`at(u, v)`: u along the rows to the east, v across them towards
the Aleje), feeds both halves, so the paint, the setts and the cars can't drift apart:
- the ground (`surfaces`, `markings`, the aisles' tone), tagged `src` TAG: this pass, idempotent;
- the cars, lamps and bollards: `point_fixes.mlotek_carpark` of game/data/road_objects.json, laid by
  tools/object_fixes.py with the other photographed places. `--check` compares the two.

Every car has an address (row letter and number from the west: B07) and every lamp too (L1...), in
the order of the lists; `--addresses` gives their places, headings and head and tail lamp points.
bake_osm.py and check_post_passes.py call `apply`. Then bake_lights, bake_street_details,
bake_sectors and bake_city. Standard library only, deterministic.
"""
import hashlib
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
OBJECTS = os.path.join(ROOT, "game", "data", "road_objects.json")
STAMP = "mlotek_carpark"
AREA = "mlotek_carpark"
TAG = "mlotek_carpark"
VERSION = 1

ORIGIN = (110.0, 92.0)
ANGLE = math.radians(-18.3)   # the rows and both aisles, east-north-east
EU = (math.cos(ANGLE), math.sin(ANGLE))
EV = (-EU[1], EU[0])

ASPHALT = "#70757c"   # worn, patched, a little lighter than the Aleje
SETTS = "#a19c92"     # grey-beige granite setts
SLABS = "#c2b8a6"     # the noses' and the spine's old concrete slabs, warm
FORECOURT = "#bdb5a7"  # the slabs from the shelter to the station
BLUE = "#2d62a3"      # two bays for disabled drivers at the west end of row E

# The aisles as the map has them (a first and a last point each): the lot's asphalt tone.
AISLES = [((134.0, 78.8), (85.3, 94.8)), ((74.9, 80.8), (134.0, 78.8)),
          ((139.4, 94.4), (91.5, 110.4)), ((134.0, 78.8), (139.4, 94.4))]
LOOP = [(74.9, 80.8), (99.6, 72.4), (107.5, 70.8), (123.1, 69.5), (128.0, 71.0), (130.7, 73.4),
        (134.0, 78.8), (139.4, 94.4)]   # the north and east sides' centreline
AISLE_HALF = 2.25
AISLE_CLEAR = 0.1     # metres every car keeps off an aisle's edge
POST_LANE = 0.3       # metres a bollard keeps off any road's edge

PITCH = 2.4           # metres a bay along a row
CAR = (1.8, 4.2)      # map_builder.gd PARKED_FOOT
HEAD_Z, TAIL_Z, LAMP_X, LAMP_Y = 2.1, 2.1, 0.62, 0.62   # the parked mesh's lamps (front at -z)

# A row: letter, the first and last bay's middle (u), the cars' middle (v), the aisle's side (+1: v
# grows towards it), the bays left empty.
ROWS = [
    ("A", -18.1, 6.0, -15.15, -1, (4, 8)),
    ("B", -18.1, 15.5, -10.2, 1, (2, 8, 9)),
    ("C", -16.8, 21.6, -0.45, -1, (5, 6, 12)),
    ("D", -16.8, 16.8, 5.4, 1, (3, 11)),
    ("E", -3.6, 30.0, 16.25, -1, (4, 8, 9, 13)),
]
TREE = (107.3, 79.3)   # the map's tree on the north block's spine: the bays either side of it stay free
TREE_CLEAR = 1.0       # metres from its trunk to the nearest car
EAST_ROW = ("F", 33.2, (-8.3, 1.0, 3.55, 6.1))   # letter, u, each car's v: the gap is the public toilet (142.5, 77.7)
KERB_ROW = ("G", 3.45, (22.6, 28.0, 33.1, 43.6, 49.2, 56.4))   # letter, metres outside LOOP, each car along it
# Cars out of line: row, (u, v), degrees off the row's own direction. The late one on the middle block's
# nose, two that take two bays each, one along the kerb of the round north-east nose (3D view).
EXTRA = [("D", (20.6, 5.3), 34), ("C", (-3.55, -0.1), 14), ("E", (16.8, 16.35), -19), ("A", (10.7, -14.75), 86)]
# How untidily people park, at most: metres along the row and into the bay, radians of turn.
LOOSE = (0.22, 0.42, 0.12)
CAR_APART = 2.25   # metres between two cars' centres (object_audit.py P11 calls 2.2 a double)
DISABLED = (-10.0, -5.0)                  # u of the two blue bays at the head of row E

# (u from, u to, v north, v south, the west end's and the east end's corner radii, north then south)
BLOCKS = [(-20.7, 17.3, -17.3, -7.95, (1.2, 2.2), (8.4, 5.0)),
          (-19.6, 24.0, -2.65, 7.65, (1.2, 3.4), (3.6, 7.6))]
# The setts under each row: u from, to, v from, to (the spine and the noses stay slabs).
SETT_BEDS = [(-19.4, 7.4, -17.35, -13.0), (-19.4, 16.8, -12.3, -7.95),
             (-18.1, 22.0, -2.65, 1.7), (-18.1, 16.4, 3.25, 7.65),
             (-4.9, 31.3, 14.0, 18.6)]
MOUTHS = [(-19.0, 7.5, -17.2), (-18.4, 14.5, -8.1), (-17.5, 20.5, -2.5), (-15.5, 16.0, 7.5), (-4.5, 31.0, 14.15)]
DASH, GAP = 1.1, 1.3
# The forecourt's far edges: under the park walk to the retaining wall (line 7072), along it to the
# stairs' foot, down the station's front, then back west 0.4 m inside the Aleje's kerb.
STATION_SIDE = [(135.3, 67.7), (133.6, 64.4), (143.0, 68.1), (145.0, 67.4), (147.0, 69.6), (152.0, 76.3),
                (154.2, 76.2), (157.4, 79.0), (159.8, 86.4), (157.0, 90.0), (160.8, 98.0), (163.0, 102.0),
                (164.0, 105.0), (159.4, 106.6)]
KERB_SIDE = [(155.5, 107.2), (152.7, 108.0), (132.4, 114.6), (109.8, 122.2), (101.3, 124.6),
             (96.3, 112.0)]
# The park's walk along the north side (the map's footways 1414 and 2055), west to east, and Smolna's
# centre line from the zebra north: the lot's asphalt ends on their edges.
NORTH_WALK = [(77.5, 73.9), (96.2, 67.4), (106.1, 64.5), (113.6, 63.8), (120.5, 63.3), (124.9, 63.7),
              (130.7, 65.1), (135.7, 66.7), (140.3, 68.9)]
WALK_HALF = 1.1
SMOLNA = [(91.5, 110.4), (85.3, 94.8), (82.1, 86.6), (81.2, 84.7), (79.8, 83.1), (77.5, 81.6)]
CORNER_POSTS = ((96.7, 112.2), (98.2, 115.5))   # black bollards behind Smolna's east kerb, up to the zebra

LAMPS = [("L1", (-9.7, 2.47)), ("L2", (4.7, 2.47)), ("L3", (21.2, 2.47)),
         ("L4", (-7.3, -12.65)), ("L5", (15.0, -13.2))]
HEAD_POWER = 0.5   # of a street lamp, each of a lamp's two lanterns (bake_lights.py): at 1.0 white cars burnt out
OLD_LAMPS = [(127.3, 90.6), (122.9, 75.2)]   # the map's two, a metre or two off; L3 and L5 are their real places

# Blue P signs on the two west noses and meters by the blue bays and on the round nose: [kind, (u, v),
# the way the front looks (u, v)].
FURNITURE = [("parking_sign", (-19.6, -12.65), (-1, 0)), ("parking_sign", (-18.5, 2.47), (-1, 0)),
             ("meter", (-11.0, 15.6), (0, -1)), ("meter", (7.75, -13.0), (0, -1))]

PAINT_MIX = [3, 1, 3, 0, 2, 6, 3, 9, 1, 2, 3, 4, 0, 3, 5, 2, 1, 6, 3, 8, 9, 2, 3, 0, 7, 1, 3, 2, 4]


def at(u, v):
    return (ORIGIN[0] + u * EU[0] + v * EV[0], ORIGIN[1] + u * EU[1] + v * EV[1])


def local(x, z):
    dx, dz = x - ORIGIN[0], z - ORIGIN[1]
    return (dx * EU[0] + dz * EU[1], dx * EV[0] + dz * EV[1])


def flat(points):
    return [round(c, 2) for p in points for c in p]


def yaw_to(dx, dz):
    """The yaw that turns a parked car's front (its local -z) towards (dx, dz)."""
    return math.atan2(-dx, -dz)


def share(*key):
    """A steady 0..1 for a place (no random: the bake must repeat)."""
    return int(hashlib.md5("|".join(str(k) for k in key).encode()).hexdigest()[:8], 16) / 4294967296.0


def along(line, metres, out):
    """The point `metres` along `line`, `out` m to its left (north and east of LOOP), and the way it runs."""
    run = 0.0
    for a, b in zip(line, line[1:]):
        step = math.dist(a, b)
        if run + step >= metres or b == line[-1]:
            t = (metres - run) / step
            dx, dz = (b[0] - a[0]) / step, (b[1] - a[1]) / step
            return ((a[0] + (b[0] - a[0]) * t + dz * out, a[1] + (b[1] - a[1]) * t - dx * out), (dx, dz))
        run += step
    raise ValueError("empty line")


def cars():
    """[{id, x, z, yaw, paint}] in address order. Most noses point in, as the photos show; the bays
    towards the Aleje have a few more backed in, so a view from there meets headlights and tail lights.
    Each car stands as loosely as LOOSE and its neighbours let it: the slack is cut, then turned the other way, until it fits."""
    out = []
    aisles = [LOOP, list(AISLES[0]), list(AISLES[2])]

    def fits(car):
        ring, foot = corners(car), (car["x"], car["z"], car["yaw"])
        return (foot_gap(*TREE, foot) >= TREE_CLEAR
                and all(foot_gap(p["x"], p["z"], foot) >= 0.2 for p in lamps())
                and min(aisle_gap(x, z, aisles) for x, z in ring) >= AISLE_CLEAR
                and all(math.dist(foot[:2], (d["x"], d["z"])) > 5.2
                        or (math.dist(foot[:2], (d["x"], d["z"])) >= CAR_APART
                            and not overlap(corners(car, 0.1), corners(d))) for d in out))

    def put(ident, x, z, yaw, along_row=None):
        paint = PAINT_MIX[int(share("paint", ident) * len(PAINT_MIX))]
        a, b, turn = ((share(k, ident) * 2 - 1) * m for k, m in zip(("aside", "deep", "turn"), LOOSE))
        for slack in (1.0, 0.75, 0.5, 0.25, -0.25, -0.5, -0.75, 0.0) if along_row else (0.0,):
            (ux, uz), k = along_row or EU, slack
            car = {"id": ident, "x": round(x + (ux * a - uz * b) * k, 2), "z": round(z + (uz * a + ux * b) * k, 2),
                   "yaw": round(math.remainder(yaw + turn * k, math.tau), 3), "paint": paint}
            if fits(car):
                break
        out.append(car)

    for row, u0, u1, v, side, empty in ROWS:
        k = 0
        spots = [(u0 + i * PITCH, v, None) for i in range(int(round((u1 - u0) / PITCH)) + 1) if i not in empty]
        spots += [(eu, ev, turn) for erow, (eu, ev), turn in EXTRA if erow == row]
        for u, cv, turn in sorted(spots, key=lambda p: (p[2] is None, p[0])):   # the fixed ones first
            ident = "%s%02d" % (row, 1 + sum(p[0] < u for p in spots))
            out_first = share("nose", ident) < (0.6 if side > 0 else 0.35)
            s = side if out_first else -side
            x, z = at(u, cv)
            put(ident, x, z, yaw_to(EV[0] * s, EV[1] * s) + math.radians(turn or 0), EU if turn is None else None)
    row, u, places = EAST_ROW
    for i, v in enumerate(places):
        ident = "%s%02d" % (row, i + 1)
        s = -1 if share("nose", ident) < 0.5 else 1
        put(ident, *at(u, v), yaw_to(EU[0] * s, EU[1] * s), EV)
    row, off, places = KERB_ROW
    for i, place in enumerate(places):
        ident = "%s%02d" % (row, i + 1)
        (x, z), (dx, dz) = along(LOOP, place, off)
        s = -1 if share("nose", ident) < 0.3 else 1
        turn = (share("turn", ident) - 0.5) * 0.12
        put(ident, x, z, yaw_to(dx * s, dz * s) + turn)
    return sorted(out, key=lambda c: c["id"])


def lamps():
    """[{id, x, z, yaw}]: double swan necks, the arms across the rows (over the cars on both sides)."""
    yaw = math.atan2(-EV[1], EV[0])   # the arm is the pole's local +x
    out = []
    for ident, place in LAMPS:
        x, z = at(*place)
        out.append({"id": ident, "x": round(x, 1), "z": round(z, 1), "yaw": round(yaw, 2)})
    return out


def corner(cu, cv, r, a0, a1, n=6):
    return [(cu + r * math.cos(a0 + (a1 - a0) * i / n), cv + r * math.sin(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]


def block(u0, u1, v0, v1, west, east):
    """A double row's outline: straight sides, each corner with its own radius (north, south)."""
    q = math.pi / 2
    ring = corner(u0 + west[0], v0 + west[0], west[0], 2 * q, 3 * q)
    ring += corner(u1 - east[0], v0 + east[0], east[0], 3 * q, 4 * q)
    south = min(east[1], v1 - v0 - east[0])
    ring += corner(u1 - south, v1 - south, south, 0, q)
    ring += corner(u0 + west[1], v1 - west[1], west[1], q, 2 * q)
    return [at(*p) for p in ring]


def edge_of(line, out):
    """`line` moved `out` metres to its right (z down), corner by corner."""
    ring = []
    for i, (x, z) in enumerate(line):
        a, b = line[max(i - 1, 0)], line[min(i + 1, len(line) - 1)]
        d = math.dist(a, b)
        ring.append((x - (b[1] - a[1]) / d * out, z + (b[0] - a[0]) / d * out))
    return ring


def field():
    """The lot's asphalt: the park walk's near edge north, the slabs east and south, Smolna's kerb west."""
    return (edge_of(NORTH_WALK, WALK_HALF) + [at(35.4, -6.5), at(35.4, 7.6), at(31.3, 8.0), at(31.3, 14.0),
                                              at(-14.5, 14.0), KERB_SIDE[-1]] + edge_of(SMOLNA, 3.6))


def forecourt():
    """The slabs from Smolna's corner past the shelter to the station's side of the lot."""
    return [at(-14.5, 14.0), at(31.3, 14.0), at(31.3, 8.0), at(35.4, 7.6), at(35.4, -6.5), edge_of(NORTH_WALK, WALK_HALF)[-1]] + STATION_SIDE + KERB_SIDE


def rect(u0, u1, v0, v1):
    return [at(u0, v0), at(u1, v0), at(u1, v1), at(u0, v1)]


def surfaces():
    def item(kind, ring, tone):
        return {"k": kind, "p": flat(ring), "tone": tone, "src": TAG}
    out = [item("paving", forecourt(), FORECOURT), item("parking", field(), ASPHALT)]
    out += [item("granite", block(*b), SLABS) for b in BLOCKS]
    out += [item("setts", rect(*b), SETTS) for b in SETT_BEDS]
    out.append(item("setts", rect(*DISABLED, 14.0, 18.6), BLUE))
    return out


def markings():
    """The dashed line along every row's mouth, the blue bays' white frames, the noses' kerbs."""
    out = []
    for u0, u1, v in MOUTHS:
        u = u0
        while u + DASH <= u1 + 0.01:
            out.append({"k": "stripe", "p": flat([at(u, v), at(u + DASH, v)]), "src": TAG})
            u += DASH + GAP
    a, b = DISABLED
    for u in (a, (a + b) / 2, b):
        out.append({"k": "parking_bay", "p": flat([at(u, 14.1), at(u, 18.5)]), "src": TAG})
    for m in (a, (a + b) / 2):
        h = (b - a) / 2
        out.append({"k": "parking_bay", "p": flat([at(m + 0.35, 14.7), at(m + h - 0.35, 18.0)]), "src": TAG})
        out.append({"k": "parking_bay", "p": flat([at(m + h - 0.35, 14.7), at(m + 0.35, 18.0)]), "src": TAG})
    for b in BLOCKS:
        ring = block(*b)
        out.append({"k": "lotkerb", "p": flat(ring + ring[:1]), "src": TAG})
    out.append({"k": "lotkerb", "p": flat(edge_of(NORTH_WALK, WALK_HALF)), "src": TAG})
    return out


def bollards():
    """Black posts round the noses' kerbs and Smolna's corner, 1.7 m apart, as photographed."""
    out = []
    for (u0, u1, v0, v1, west, east), keep in zip(BLOCKS, ((12.0, -19.0), (18.6, -17.6))):
        ring = block(u0 + 0.45, u1 - 0.45, v0 + 0.45, v1 - 0.45, west, east)
        ring.append(ring[0])
        run, nxt = 0.0, 0.0
        for a, b in zip(ring, ring[1:]):
            step = math.dist(a, b)
            while nxt <= run + step and step > 0:
                t = (nxt - run) / step
                p = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
                u = local(*p)[0]
                if u > keep[0] or u < keep[1]:
                    out.append(p)
                nxt += 1.7
            run += step
    (ax, az), (bx, bz) = CORNER_POSTS
    n = int(math.dist(*CORNER_POSTS) / 1.75)
    out += [(ax + (bx - ax) * i / n, az + (bz - az) * i / n) for i in range(n + 1)]
    foots = [(c["x"], c["z"], c["yaw"]) for c in cars()]
    posts = [(l["x"], l["z"]) for l in lamps()]
    return [[round(x, 1), round(z, 1)] for x, z in out
            if all(foot_gap(x, z, f) > 0.3 for f in foots) and all(math.dist((x, z), p) > 0.8 for p in posts)]


def furniture():
    out = []
    for kind, place, (fu, fv) in FURNITURE:
        x, z = at(*place)
        out.append([round(x, 1), round(z, 1), kind, round(fu * EU[0] + fv * EV[0], 2), round(fu * EU[1] + fv * EV[1], 2)])
    return out


def foot_gap(x, z, foot):
    """Metres from a point to a parked car's footprint (0 inside)."""
    dx, dz = x - foot[0], z - foot[1]
    c, s = math.cos(foot[2]), math.sin(foot[2])
    a, b = dx * c - dz * s, dx * s + dz * c
    return math.hypot(max(abs(a) - CAR[0] / 2, 0.0), max(abs(b) - CAR[1] / 2, 0.0))


def corners(car, grow=0.0):
    c, s = math.cos(car["yaw"]), math.sin(car["yaw"])
    w, h = CAR[0] / 2 + grow, CAR[1] / 2 + grow
    return [(car["x"] + a * c + b * s, car["z"] - a * s + b * c) for a, b in ((-w, -h), (w, -h), (w, h), (-w, h))]


def overlap(p, q):
    for poly in (p, q):
        for a, b in zip(poly, poly[1:] + poly[:1]):
            nx, nz = a[1] - b[1], b[0] - a[0]
            pa = [x * nx + z * nz for x, z in p]
            qa = [x * nx + z * nz for x, z in q]
            if max(pa) <= min(qa) or max(qa) <= min(pa):
                return False
    return True


def aisle_gap(x, z, lines):
    best = math.inf
    for line in lines:
        for (ax, az), (bx, bz) in zip(line, line[1:]):
            dx, dz = bx - ax, bz - az
            t = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz or 1.0)))
            best = min(best, math.hypot(x - ax - t * dx, z - az - t * dz))
    return best - AISLE_HALF


def layout_faults():
    """What must hold of the layout itself: no two cars overlap, no car stands in an aisle, no lamp in a car."""
    out = []
    aisles = [LOOP, list(AISLES[0]), list(AISLES[2])]
    foot = [(c, corners(c)) for c in cars()]
    for i, (c, ring) in enumerate(foot):
        for d, other in foot[i + 1:]:
            if math.dist((c["x"], c["z"]), (d["x"], d["z"])) < 5.0 and overlap(ring, other):
                out.append(f"{c['id']} and {d['id']} overlap")
            if math.dist((c["x"], c["z"]), (d["x"], d["z"])) < CAR_APART - 0.02:
                out.append(f"{c['id']} and {d['id']} stand closer than {CAR_APART} m")
        gap = min(aisle_gap(x, z, aisles) for x, z in ring)
        if gap < AISLE_CLEAR:
            out.append(f"{c['id']} stands {-gap:.2f} m into an aisle")
        if foot_gap(*TREE, (c["x"], c["z"], c["yaw"])) < TREE_CLEAR:
            out.append(f"the tree grows out of {c['id']}")
        for lamp in lamps():
            if foot_gap(lamp["x"], lamp["z"], (c["x"], c["z"], c["yaw"])) < 0.2:
                out.append(f"{lamp['id']} stands in {c['id']}")
    return out


def objects():
    """This place's block of road_objects.json `point_fixes`."""
    return {
        "source": "Car park beside Młotek (3D Tiles, Street View 2026-06/2022-06, Mapillary 2026; F 2026-12-22); "
                  "written by tools/mlotek_carpark.py --write-objects",
        "remove_lamps": [list(p) for p in OLD_LAMPS],
        "lamps": [[l["x"], l["z"], l["yaw"], "double_pendant"] for l in lamps()],
        "parked": [[c["x"], c["z"], c["yaw"], c["paint"]] for c in cars()],
        "bollards": bollards(),
        "furniture": furniture(),
        "bollards_beside": "carriageway, parked car, kerb",
    }


def addresses():
    """Every car and lamp by name, with the points a light goes on (game x, height over the ground, z)."""
    out = {"cars": [], "lamps": []}
    for c in cars():
        co, si = math.cos(c["yaw"]), math.sin(c["yaw"])

        def point(a, b):
            return [round(c["x"] + a * co + b * si, 2), LAMP_Y, round(c["z"] - a * si + b * co, 2)]
        out["cars"].append(dict(c, row=c["id"][0], n=int(c["id"][1:]),
                                head=[point(-LAMP_X, -HEAD_Z), point(LAMP_X, -HEAD_Z)],
                                tail=[point(-LAMP_X, TAIL_Z), point(LAMP_X, TAIL_Z)]))
    out["lamps"] = lamps()
    return out


def replaced(items, new):
    """`items` with this pass's rows replaced where they stood (the end on a first run)."""
    first = next((i for i, x in enumerate(items) if x.get("src") == TAG), len(items))
    return ([x for x in items[:first] if x.get("src") != TAG] + new
            + [x for x in items[first:] if x.get("src") != TAG])


def aisle_roads(out):
    found = []
    for a, b in AISLES:
        hits = [r for r in out.get("roads", []) if r.get("k") == "service" and len(r["p"]) >= 4
                and math.dist(r["p"][:2], a) < 1.0 and math.dist(r["p"][-2:], b) < 1.0]
        if len(hits) != 1:
            return None
        found += hits
    return found


def posts_in_lanes(out):
    """The posts closer than POST_LANE m to a drawn carriageway: the test bake_street_details leaves to
    this pass (its own margins are a walker's; these stand right behind the kerbs, as they do in life)."""
    posts = bollards()
    found = set()
    for r in out.get("roads", []):
        line = list(zip(r["p"][::2], r["p"][1::2]))
        if not any(abs(x - ORIGIN[0]) < 90 and abs(z - ORIGIN[1]) < 90 for x, z in line):
            continue
        for x, z in posts:
            if aisle_gap(x, z, [line]) + AISLE_HALF - r["w"] / 2 < POST_LANE:
                found.add((x, z))
    return sorted(found)


def forecourt_walks(out):
    """The mapped footways that cross the forecourt: the slabs' own tone, not white strips over them."""
    ring = forecourt()

    def inside(x, z):
        hit = False
        for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
            if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
                hit = not hit
        return hit
    found = []
    for p in out.get("paths", []):
        if p.get("k") != "foot" or "dk" in p:
            continue
        line = list(zip(p["p"][::2], p["p"][1::2]))
        if not any(abs(x - ORIGIN[0]) < 90 and abs(z - ORIGIN[1]) < 90 for x, z in line):
            continue
        q = [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n)
             for a, b in zip(line, line[1:]) for n in (int(math.dist(a, b) / 2) + 1,) for i in range(n)]
        if sum(inside(*c) for c in q) >= 0.6 * len(q):
            found.append(p)
    return found


def apply(out):
    """Puts the ground in (its old items out first); a one-line summary. A map without the place
    (a test fixture, a scratch bake of another corner) is left as it is."""
    roads = aisle_roads(out)
    if roads is None:
        return "mlotek_carpark: the place is not in this map, nothing done"
    out["surfaces"] = replaced(out.get("surfaces", []), surfaces())
    out["markings"] = replaced(out.get("markings", []), markings())
    for r in roads:
        r["tone"] = ASPHALT
    walks = forecourt_walks(out)
    for p in walks:
        p["tone"] = FORECOURT
    out[STAMP] = VERSION
    return f"{len(surfaces())} surfaces, {len(markings())} markings, {len(roads)} aisles and {len(walks)} walks toned"


def trees_in_cars(out):
    """Trunks of the map's trees that stand in, or closer than TREE_CLEAR to, a parked car (F 2026-12-22)."""
    t, foot = out.get("trees3d", []), [(c["id"], (c["x"], c["z"], c["yaw"])) for c in cars()]
    near = [(t[i], t[i + 1]) for i in range(0, len(t), 6) if 60 < t[i] < 165 and 55 < t[i + 1] < 130]
    return [f"the tree at {x}, {z} grows out of {ident}" for x, z in near for ident, c in foot
            if foot_gap(x, z, c) < TREE_CLEAR]


def check(out):
    """None, or what is wrong: the ground as laid, and the cars, lamps and data file one layout."""
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    for key, want in (("surfaces", surfaces()), ("markings", markings())):
        if [x for x in out.get(key, []) if x.get("src") == TAG] != want:
            return f"the {key} differ from the layout"
    faults = layout_faults() + [f"the post at {x}, {z} stands in a lane" for x, z in posts_in_lanes(out)]
    faults += trees_in_cars(out)
    if faults:
        return "; ".join(faults[:5])
    with open(OBJECTS, encoding="utf-8") as f:
        if json.load(f).get("point_fixes", {}).get(AREA) != objects():
            return "road_objects.json differs from the layout (run --write-objects)"
    have = {tuple(out["parked"][i:i + 4]) for i in range(0, len(out["parked"]), 4)}
    gone = [c["id"] for c in cars() if (c["x"], c["z"], c["yaw"], c["paint"]) not in have]
    if gone:
        return f"cars missing from the map: {', '.join(gone[:8])}"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    if "--addresses" in argv:
        text = json.dumps(addresses(), indent=1)
        if args:
            with open(args[0], "w", encoding="utf-8") as f:
                f.write(text + "\n")
        else:
            print(text)
        return 0
    if "--write-objects" in argv:
        faults = layout_faults()
        if faults:
            print("mlotek_carpark: " + "; ".join(faults))
            return 1
        with open(OBJECTS, encoding="utf-8") as f:
            doc = json.load(f)
        doc["point_fixes"][AREA] = objects()
        with open(OBJECTS, "w", encoding="utf-8") as f:
            f.write(json.dumps(doc, ensure_ascii=False, indent=2) + "\n")
        print(f"mlotek_carpark: {len(cars())} cars, {len(lamps())} lamps, {len(bollards())} bollards written")
        return 0
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("mlotek_carpark: " + (err or "OK"))
        return 1 if err else 0
    print("mlotek_carpark: " + apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
