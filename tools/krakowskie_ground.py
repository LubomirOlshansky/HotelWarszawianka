#!/usr/bin/env python3
"""Krakowskie Przedmieście by Copernicus: pale slabs to the kerbs, the orbit plaza, the brick car park.

    python3 -I tools/krakowskie_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/krakowskie_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Read off the open GUGiK orthophoto (0.137 m a pixel) and checked on Street View of June 2026 (local
refs/ only). The map had pale slabs on the street's west side only; everything east of the roadway and
the whole square before Pałac Staszica was bare grey ground. This pass lays:
- EAST: the same pale slabs on the east pavement, from Hotel Bristol's corner to Oboźna;
- SQUARE: greyer granite slabs before the palace and along both sides of Nowy Świat to Świętokrzyska;
- PLAZA: the round red-brown plaza of Copernicus with its pale orbit rings (the statue stands on the
  circle's south side, as in the photo; the statue itself is the landmark `staszic`);
- LANES: the brick yard east of the car park, towards Kopernika (the car park's own lane is a map road);
- CARS: the cars that fill the marked bays there (a free bay here and there).
bake_osm.py and check_post_passes.py call `apply`. Standard library only, deterministic.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "krakowskie_ground"
CARS_KEY = "krakowskie_cars"
TAG = "kpg"
VERSION = 1

GREY = "#c4c0b9"
RED = "#a98b84"
RING = "#d9cfc7"
BRICK = "#a5817b"
EAST = [
    (-519.4, -734.3), (-480.1, -633.7), (-442.4, -534.8), (-438.1, -522.1), (-434.7, -509.5), (-432.3, -493.6),
    (-431.9, -487.5), (-411.6, -487.5), (-412.3, -497.9), (-413.6, -499.8), (-423.4, -522.2), (-426.5, -530.7),
    (-439.3, -570.5), (-455.3, -616.3), (-455.1, -617.0), (-459.7, -630.7), (-457.6, -631.6), (-465.6, -652.5),
    (-468.8, -651.1), (-477.1, -671.5), (-481.7, -681.9), (-482.5, -682.1), (-486.5, -691.3), (-487.3, -693.3),
    (-507.4, -739.1)]
SQUARE = [
    # before the palace and down its west side
    [(-399.6, -474.0), (-400.0, -478.8), (-398.0, -484.3), (-398.0, -487.5), (-431.9, -487.5), (-430.4, -465.2),
     (-429.4, -465.3), (-417.0, -378.9), (-410.9, -379.8), (-416.1, -412.2), (-416.7, -412.7), (-421.0, -431.2),
     (-410.1, -435.5), (-399.0, -439.6), (-383.7, -445.1), (-380.6, -445.4), (-378.1, -448.5), (-394.7, -466.4),
     (-397.2, -469.6)],
    [(-406.4, -353.4), (-410.9, -379.8), (-417.0, -378.9), (-412.9, -351.7), (-410.4, -341.7), (-402.4, -344.0),
     (-404.8, -353.7)],
    # the pavement of the long west row
    [(-443.8, -468.2), (-442.8, -457.4), (-438.8, -429.4), (-435.4, -411.7), (-431.3, -412.2), (-438.6, -464.3),
     (-438.0, -469.4)],
    [(-422.9, -338.0), (-419.4, -339.0), (-422.1, -350.1), (-431.3, -412.2), (-435.4, -411.6), (-432.9, -392.5),
     (-430.6, -377.2), (-426.1, -347.1), (-429.7, -345.9), (-427.7, -338.0)],
]
PLAZA = (-413.3, -466.6)
PLAZA_R = 13.0
RINGS = [4.3, 6.8, 9.0, 11.0, 12.75]    # radii of the orbits' pale lines
RING_W = 0.4
SEGMENTS = 40
LANES = [((-345.6, -463.6), (-329.4, -470.6), 9.0)]
# A row of bays: the first and the last car's middle, how many, the cars' own direction (x, z).
BAYS = [((-377.0, -480.6), (-367.5, -460.0), 8, (0.91, -0.41)), ((-366.8, -486.7), (-349.4, -448.4), 15, (0.91, -0.41)),
        ((-387.6, -456.0), (-374.8, -441.6), 7, (-0.75, 0.66)), ((-360.4, -437.0), (-339.4, -434.2), 8, (0.13, -0.99))]
# OSM draws the walks to the statue as ribbons across the orbits; there the plaza itself is the walk, so each
# ends at the plaza's edge: a point of the old line -> the new line.
SPOKES = [((-407.4, -477.7), [(-407.4, -477.7), (-406.9, -478.8)]),
          ((-423.2, -466.0), [(-427.0, -466.0), (-426.0, -466.0)]),
          ((-423.1, -474.1), [(-401.8, -472.7), (-400.7, -473.4)])]
STATUE = (-413.0, -465.8)
# A mapped walk that lies whole in this box is part of the grey slabs, not a pale ribbon on them.
WALKS = (-430.0, -486.0, -380.0, -429.0)
EMPTY = 6           # one bay in EMPTY stays free
PAINTS = 10
CLEAR = 3.0         # from a car that already stands there, and
LANE = 1.0          # from a lane's edge


def _flat(points):
    return [round(v, 2) for p in points for v in p]


def _circle(r):
    step = 2.0 * math.pi / SEGMENTS
    return [(PLAZA[0] + r * math.cos(i * step), PLAZA[1] + r * math.sin(i * step)) for i in range(SEGMENTS)]


def _rings():
    """The orbits as half rings (one closed band would need a hole)."""
    half = SEGMENTS // 2
    for r in RINGS:
        out, inn = _circle(r + RING_W * 0.5), _circle(r - RING_W * 0.5)
        yield out[:half + 1] + inn[half::-1]
        yield out[half:] + out[:1] + inn[:1] + inn[:half - 1:-1]


def _lane(a, b, w):
    d = math.dist(a, b)
    nx, nz = -(b[1] - a[1]) / d * w * 0.5, (b[0] - a[0]) / d * w * 0.5
    return [(a[0] - nx, a[1] - nz), (b[0] - nx, b[1] - nz), (b[0] + nx, b[1] + nz), (a[0] + nx, a[1] + nz)]


def surfaces():
    rows = [{"k": "paving", "p": _flat(EAST)}]
    rows += [{"k": "paving", "p": _flat(s), "tone": GREY} for s in SQUARE]
    rows.append({"k": "granite", "p": _flat(_circle(PLAZA_R)), "tone": RED})
    rows += [{"k": "setts", "p": _flat(r), "tone": RING} for r in _rings()]
    rows += [{"k": "setts", "p": _flat(_lane(*x)), "tone": BRICK} for x in LANES]
    for r in rows:
        r[TAG] = 1
    return rows


def _here(out):
    return any(b.get("n") == "Pałac Staszica" or b.get("name") == "Pałac Staszica"
               for b in out.get("buildings", []) + out.get("landmarks", []))


def _own(items, rows):
    """Puts this pass's rows where its old ones stood (the end on a first run): later passes append."""
    at = next((i for i, s in enumerate(items) if s.get(TAG)), len(items))
    items[:] = [s for s in items if not s.get(TAG)]
    items[at:at] = rows


def car_rows(out):
    """[x, z, yaw, paint] of each bay's car that has room beside the cars and lanes of the map."""
    import object_audit
    import parked_thin
    from deska_ground import _boxes_meet
    world = object_audit.World(out)
    lanes = parked_thin.Lanes(out)
    p = out.get("parked", [])
    taken = [(p[i], p[i + 1], p[i + 2]) for i in range(0, len(p) - 3, 4)
             if -420 < p[i] < -310 and -510 < p[i + 1] < -410]
    t = out.get("trees3d", [])
    trees = [(t[i], t[i + 1]) for i in range(0, len(t) - 5, 6) if -420 < t[i] < -310 and -510 < t[i + 1] < -410]
    rows = []
    number = 0
    for a, b, count, (ax, az) in BAYS:
        for i in range(count):
            number += 1
            if number % EMPTY == 4:
                continue
            f = i / (count - 1)
            x, z = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            s = -1.0 if number % 4 == 1 else 1.0
            row = [round(x, 2), round(z, 2), round(math.atan2(-ax * s, -az * s), 3), (number * 7 + number // 5) % PAINTS]
            if any(math.dist(row[:2], c[:2]) < CLEAR or _boxes_meet(row[:3], c) for c in taken):
                continue
            if any(math.dist(row[:2], c) < 2.0 for c in trees) or world.lane_gap((x, z))[0] < LANE + 1.0 \
                    or parked_thin.in_lane(lanes, row[:3]):
                continue
            taken.append(tuple(row[:3]))
            rows.append(row)
    return rows


def _walks(out):
    """The walks of the square: none across the orbits, the rest in the slabs' tone."""
    x0, z0, x1, z1 = WALKS
    for path in out["paths"]:
        p = path["p"]
        if path.get("k") != "foot" or not (x0 <= p[0] <= x1 and z0 <= p[1] <= z1):
            continue
        points = list(zip(p[::2], p[1::2]))
        if STATUE in points:
            for spot, line in SPOKES:
                if spot in points:
                    path["p"] = _flat(line)
        q = path["p"]
        if all(x0 <= x <= x1 and z0 <= z <= z1 for x, z in zip(q[::2], q[1::2])):
            path["tone"] = GREY


def _park(out):
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    parked = out["parked"]
    rows = car_rows(out)
    at = len(parked)   # varso_lot keeps its own cars last
    while at and any(point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    parked[at:at] = [v for r in rows for v in r]
    out[CARS_KEY] = [[r[0], r[1]] for r in rows]


def apply(out):
    """Puts this pass's ground in; returns a one-line summary. A map without the place (a test fixture,
    a bake of another corner) is left as it is."""
    if not _here(out):
        return "krakowskie_ground: the place is not in this map, nothing done"
    _own(out["surfaces"], surfaces())
    _walks(out)
    if CARS_KEY not in out:   # else they stay where they are: another pass may have appended after them
        _park(out)
    out[STAMP] = VERSION
    return f"krakowskie_ground: {len(surfaces())} surfaces, {len(out[CARS_KEY])} parked cars"


def check(out):
    """None when the pass is in the map and holds, else what is wrong."""
    if not _here(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if [s for s in out["surfaces"] if s.get(TAG)] != surfaces():
        return "a surface is missing, doubled or changed"
    if any(STATUE in zip(w["p"][::2], w["p"][1::2]) for w in out["paths"]):
        return "a walk crosses the orbits again"
    p = out.get("parked", [])
    have = {(round(p[i], 2), round(p[i + 1], 2)) for i in range(0, len(p) - 3, 4)}
    if any((x, z) not in have for x, z in out.get(CARS_KEY, [])):
        return "a parked car is missing"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("krakowskie_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
