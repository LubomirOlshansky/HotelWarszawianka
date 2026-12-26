#!/usr/bin/env python3
"""The ground round Teatr Wielki as the real one has it: a full car park on Plac Teatralny, cars nosed in along
Moliera, Trebacka, Fredry, Niecala and Canaletta, the yards behind them, clipped hedges before the opera's wings (squares plan, place F5; docs/areas/plac_teatralny.md).

    python3 -I tools/teatralny_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/teatralny_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence: street photos from Mapillary (Moliera, 2019 to 2025), the city's aerial photo and the 3D view (local refs
only). The car park is full on a working day and the bake kept one car in five; Moliera has nose-in cars on both
sides, on a paved strip outside the kerb; the four beds along the arcades are clipped hedges, not lawns.

BAYS names the painted bays of the car park's lot (tools/lot_candidates.json, way/8610150: row origin, axis, bay
count, parallel or not), so a car stands inside its paint. CARS_KEY keeps the cars and TAG marks the surfaces and
hedges, so a second run takes out its own first. Standard library only, deterministic. Runs in bake_osm.py before the
passes that put their cars last, then bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "teatralny_ground"
TAG = "tea"
VERSION = 2
CARS_KEY = "teatralny_cars"
BOX = (-1190.0, -690.0, -1200.0, -840.0)   # x0, x1, z0, z1

# the lot's rows: origin, axis along the row, bays, parallel (5 m bays, 2.5 deep) or square on (2.5 m, 5 deep)
BAYS = [
    ((-1001.365, -1096.681), (0.817616, -0.575764), 50, False),
    ((-996.884, -1091.059), (0.818282, -0.574817), 25, True),
    ((-1033.967, -1068.064), (0.818282, -0.574817), 15, False),
    ((-953.917, -1141.726), (0.817616, -0.575764), 12, True),
    ((-1036.395, -1072.069), (0.817669, -0.575689), 7, True),
    ((-1041.951, -1079.788), (0.817669, -0.575689), 7, True),
    ((-983.522, -1120.918), (0.818226, -0.574897), 5, True),
]
EMPTY = 7            # one bay in seven stays free
EMPTY_LONG = 2       # and every other one along the parallel rows: bake_lots draws the rows where the cars stand, and a
                     # full parallel row beside the long square-on one swaps the two and loses a bay
# Rows along a street: name, the two points they run between, which sides (1: right hand of from-to), how. "nose" is
# nosed in on a paved strip outside the kerb, "along" stands along the kerb on the pavement.
STREETS = [
    ("Moliera", (-869.0, -1146.0), (-822.0, -1040.0), (-1, 1), "nose", 3.1),
    ("Trębacka", (-771.0, -1029.0), (-718.0, -1045.0), (-1,), "nose", 2.9),
    ("Trębacka", (-752.0, -1033.0), (-722.0, -1043.0), (1,), "along", 2.9),
    ("Aleksandra Fredry", (-949.0, -932.0), (-978.0, -856.0), (1,), "nose", 3.3),
    ("Aleksandra Fredry", (-949.0, -932.0), (-976.0, -862.0), (-1,), "along", 3.3),
    ("Niecała", (-1001.0, -984.0), (-1096.0, -860.0), (-1,), "nose", 2.9),   # the east side only, bollards on the west
    ("Canaletta", (-1046.0, -960.0), (-1122.0, -1000.0), (1,), "nose", 2.9),
    ("Canaletta", (-1046.0, -960.0), (-1165.0, -1036.0), (-1,), "along", 2.9),
]
NOSE_OFF = 2.5       # a nosed-in car's middle from the kerb
NOSE_STEP = 2.9
ALONG_OFF = 1.6      # and one that stands along it, on the pavement
ALONG_STEP = 7.2
# Cars in the yards: x, z and the way they point (x, z)
YARDS = [
    (-803.6, -1086.0, 0.3, 1.0), (-799.4, -1077.0, 0.3, 1.0), (-797.6, -1090.5, 0.3, 1.0), (-791.8, -1066.4, 0.3, 1.0),
    (-783.6, -1064.0, 1.0, -0.3), (-1032.6, -995.2, 0.7, 0.7), (-1035.4, -987.0, 0.4, 0.9), (-1096.0, -953.6, 0.5, -0.86),
    (-1092.9, -951.9, 0.5, -0.86), (-1089.9, -950.3, 0.5, -0.86), (-1083.8, -947.0, 0.5, -0.86), (-742.8, -1088.4, 0.3, 1.0),
    (-735.6, -1081.0, 0.3, 1.0),
]
YARD_PAVING = [(-810.0, -1098.0), (-797.0, -1101.0), (-788.6, -1078.0), (-781.4, -1055.0), (-791.6, -1051.6)]
YARD_TONE = "#8f7266"
STRIPS = 1 + sum(len(s[3]) for s in STREETS if s[4] == "nose")
BAY_TONE = "#a5a19a"
HEDGE_BEDS = [(-921.0, -1120.5), (-895.4, -1139.8), (-1011.7, -1058.1), (-985.3, -1076.8)]   # the beds' middles
HEDGE_INSET = 0.7


def _rows(flat, stride):
    return [flat[i:i + stride] for i in range(0, len(flat) - stride + 1, stride)]


def _here(x, z):
    return BOX[0] < x < BOX[1] and BOX[2] < z < BOX[3]


def _key(row):
    return (round(row[0], 2), round(row[1], 2))


def _mean(p):
    n = len(p) // 2
    return sum(p[0::2]) / n, sum(p[1::2]) / n


def _present(out):
    return any(a.get("name") == "Teatr Wielki" for a in out.get("landmarks", []))


def _bay_cars():
    """[x, z, yaw, paint] of the car park, bay by bay."""
    from florian_ground import yaw_along
    cars = []
    number = 0
    for (ox, oz), (ux, uz), count, parallel in BAYS:
        long, deep = (5.0, 2.5) if parallel else (2.5, 5.0)
        nx, nz = -uz, ux
        for k in range(count):
            number += 1
            if (number * 5) % (EMPTY_LONG if parallel else EMPTY) == 0:
                continue
            a, b = (k + 0.5) * long, deep * 0.5
            along = (ux, uz) if parallel else (nx, nz)
            if number % 3 == 0:
                along = (-along[0], -along[1])
            cars.append([round(ox + ux * a + nx * b, 2), round(oz + uz * a + nz * b, 2), yaw_along(*along), (number * 7) % 10])
    return cars


def _street_cars(out):
    """The cars along the streets round the squares and the paved strips under the nosed-in ones."""
    from florian_ground import yaw_along
    from polin_ground import _nearest
    cars, strips = [], []
    for row, (name, (x0, z0), (x1, z1), sides, how, kerb) in enumerate(STREETS):
        nose = how == "nose"
        n = int(math.hypot(x1 - x0, z1 - z0) // (NOSE_STEP if nose else ALONG_STEP))
        for side in sides:
            near, far = [], []
            for k in range(n + 1):
                _gap, on, (ux, uz) = _nearest(out, name, (x0 + (x1 - x0) * k / n, z0 + (z1 - z0) * k / n))
                if ux * (x1 - x0) + uz * (z1 - z0) < 0:
                    ux, uz = -ux, -uz
                sx, sz = -uz * side, ux * side
                near.append((on[0] + sx * kerb, on[1] + sz * kerb))
                far.append((on[0] + sx * (kerb + NOSE_OFF + 2.6), on[1] + sz * (kerb + NOSE_OFF + 2.6)))
                if (k * 3 + side + row) % (8 if nose else 5) == 0:
                    continue
                off = kerb + (NOSE_OFF if nose else ALONG_OFF)
                ax, az = (ux * 0.3 + sx * 0.95, uz * 0.3 + sz * 0.95) if nose else (-ux * side, -uz * side)
                cars.append([round(on[0] + sx * off, 2), round(on[1] + sz * off, 2), yaw_along(ax, az), (k * 7 + side + row) % 10])
            if nose:
                strips.append({"k": "setts", "p": [round(c, 2) for q in near + far[::-1] for c in q], "tone": BAY_TONE, TAG: 1})
    strips.append({"k": "setts", "p": [c for q in YARD_PAVING for c in q], "tone": YARD_TONE, TAG: 1})
    cars += [[x, z, yaw_along(dx, dz), (k * 3 + 1) % 10] for k, (x, z, dx, dz) in enumerate(YARDS)]
    return cars, strips


def _free(out, cars, others):
    """The cars that stand clear of lanes, houses, crossings, stairs and the cars already there."""
    import parked_thin
    from deska_ground import _boxes_meet
    from object_audit import World
    from polin_ground import _by_junction, _crossed
    from bake_osm import point_in_poly
    world = World(out)
    lanes = parked_thin.Lanes(out)
    greens = [a["p"] for a in out["areas"] if a.get("k") == "grass" and _here(*_mean(a["p"]))]
    kept = []
    for car in cars:
        spot = (car[0], car[1])
        if world.lane_gap(spot)[0] < 1.7 or world.in_building(spot, 1.6) or _crossed(out, car) or _by_junction(lanes, car[:3]):
            continue
        if any(point_in_poly(spot[0], spot[1], [tuple(q) for q in _rows(g, 2)]) for g in greens):
            continue
        if any(math.dist(spot, c[:2]) < 6.0 and _boxes_meet(car[:3], c[:3]) for c in others + kept):
            continue
        kept.append(car)
    return kept


def _hedges(out):
    """Two lines of clipped hedge along each bed and one across each end: a low green block from above."""
    lines = []
    for spot in HEDGE_BEDS:
        bed = min((a for a in out["areas"] if a.get("k") == "grass"), key=lambda a: math.dist(_mean(a["p"]), spot))
        if math.dist(_mean(bed["p"]), spot) > 4.0:
            raise ValueError(f"teatralny_ground: no bed at {spot}")
        cx, cz = _mean(bed["p"])
        ring = []
        for x, z in _rows(bed["p"], 2):
            d = math.dist((x, z), (cx, cz))
            k = (d - HEDGE_INSET * 1.4) / d
            ring.append((cx + (x - cx) * k, cz + (z - cz) * k))
        lines.append({"k": "hedge", "p": [round(c, 2) for q in ring + ring[:1] for c in q], "ty": "hedge_low", "tc": "photo", "sc": "S", "hs": 0.8, TAG: 1})
    return lines


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map without the place (a
    test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return "teatralny_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "teatralny_ground: already in place"
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    old = {_key(r) for r in out.get(CARS_KEY, [])}
    parked = [r for r in _rows(out["parked"], 4) if _key(r) not in old]
    out["surfaces"] = [s for s in out["surfaces"] if s.get(TAG) != 1]
    out["lines"] = [s for s in out["lines"] if s.get(TAG) != 1]
    street, strips = _street_cars(out)
    cars = _free(out, _bay_cars() + street, [r for r in parked if _here(r[0], r[1])])
    # before the cars varso_lot puts last: lots.json names the rows by number (see florian_ground.py)
    at = len(parked)
    while at and any(point_in_poly(parked[at - 1][0], parked[at - 1][1], poly) for poly in LOTS.values()):
        at -= 1
    out["parked"] = [v for r in parked[:at] + cars + parked[at:] for v in r]
    out[CARS_KEY] = [r[:2] for r in cars]
    out["surfaces"] += strips
    out["lines"] += _hedges(out)
    out[STAMP] = VERSION
    return f"teatralny_ground: {len(cars)} parked cars, {len(strips)} strips of setts, {len(HEDGE_BEDS)} hedges"


def check(out):
    """None when the pass is in and its cars stand free, else what is wrong."""
    from deska_ground import _boxes_meet
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != STRIPS or sum(1 for s in out["lines"] if s.get(TAG) == 1) != len(HEDGE_BEDS):
        return "a strip or a hedge is missing or doubled"
    parked = [r for r in _rows(out["parked"], 4) if _here(r[0], r[1])]
    mine = {_key(r) for r in out.get(CARS_KEY, [])}
    if len(mine) < 60 or not mine <= {_key(r) for r in parked}:
        return "a parked car is missing"
    for i, a in enumerate(parked):
        for b in parked[i + 1:]:
            if (_key(a) in mine or _key(b) in mine) and math.dist(a[:2], b[:2]) < 6.0 and _boxes_meet(a[:3], b[:3]):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("teatralny_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    err = check(out)
    if err:
        print("teatralny_ground: " + err)
        return 1
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1:]))
