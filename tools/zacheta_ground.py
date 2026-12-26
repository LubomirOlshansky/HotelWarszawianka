#!/usr/bin/env python3
"""The ground round Zacheta and Plac Grzybowski as the real one has it: the parked rows of Zielna, Prozna, Bagno,
Plac Dabrowskiego and Swietokrzyska, the school's red courts, the squares' paving, sand walks and hedges
(squares plan, places F6 and E7; docs/areas/zacheta_grzybowski.md).

    python3 -I tools/zacheta_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/zacheta_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (local refs only): the 3D view of both squares laid flat in game metres, and Mapillary street photos.

ROWS are the parked rows, read off that flat view: the row's two ends, how the cars stand, and one place in how many
stays free. CARS_KEY keeps the cars and TAG marks the surfaces and hedges, so a second run takes out its own first.
Standard library only, deterministic. Runs in bake_osm.py before the passes that put their cars last, then
bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "zacheta_ground"
TAG = "zac"
VERSION = 1
CARS_KEY = "zacheta_cars"
BOXES = ((-1091.0, -682.0, -725.0, -285.0), (-1500.0, -1091.0, -330.0, 95.0))   # x0, x1, z0, z1

NOSE_STEP = 2.8      # a car nosed in needs this much of the row
ALONG_STEP = 6.2     # and one that stands along the kerb this much
# x0, z0, x1, z1 (the line through the cars' middles), the cars' slant in degrees from the row (0: along it),
# one place in N is free
ROWS = [
    # Plac Grzybowski, east side; the short row below Prozna; by the church; the kerb of Twarda
    (-1396.5, -311.0, -1373.0, -257.0, 72, 9), (-1358.5, -229.0, -1347.0, -205.0, 72, 5),
    (-1370.0, -188.0, -1363.5, -173.0, 72, 5), (-1352.5, -178.0, -1340.0, -181.5, 90, 9),
    (-1411.5, -309.0, -1417.5, -281.0, 0, 5), (-1448.5, -236.0, -1446.5, -227.0, 0, 9),
    # Bagno's lower end (Raoula Wallenberga): nosed in on the east, along the kerb on the west
    (-1354.0, -153.0, -1339.5, -109.0, 78, 8), (-1363.0, -133.0, -1352.5, -101.0, 0, 5),
    # Swietokrzyska: slanted bays on the north, single bays between the trees on the south
    (-1428.5, -23.0, -1400.0, -32.5, 58, 6), (-1380.5, -38.0, -1354.0, -48.0, 58, 6), (-1288.5, -70.5, -1268.0, -77.5, 58, 7),
    (-1400.5, -9.5, -1362.0, -22.0, 0, 6), (-1341.5, -28.0, -1334.0, -30.5, 0, 9), (-1279.5, -49.5, -1259.0, -56.0, 0, 9),
    # Prozna: slanted on the north, along the kerb on the south; the yard car park behind it
    (-1279.0, -285.8, -1226.0, -307.0, 50, 9), (-1270.0, -276.8, -1236.0, -290.4, 0, 4),
    (-1286.0, -303.5, -1273.0, -308.5, 80, 7), (-1336.0, -303.5, -1308.0, -315.0, 80, 6), (-1303.5, -326.0, -1299.5, -314.0, 80, 6),
    # Zielna: nosed in on the east by the lawn and on the west by the meadow, along the kerb elsewhere
    (-1197.5, -304.0, -1182.0, -261.5, 80, 11), (-1207.5, -293.0, -1176.0, -206.0, 0, 5), (-1173.9, -241.8, -1146.9, -166.8, 0, 6),
    (-1176.1, -206.8, -1157.1, -156.8, 80, 12),
    # the car park east of Zielna, what Central Point has left of it
    (-1137.0, -234.0, -1118.0, -184.0, 84, 2),
    # Plac Dabrowskiego: north, west side of the lane, garden side, south
    (-1039.0, -385.3, -1006.4, -396.2, 84, 9), (-1060.5, -386.0, -1031.0, -302.0, 80, 9), (-1041.3, -366.8, -1019.0, -304.8, 76, 8),
    (-1008.0, -290.8, -969.0, -305.0, 60, 6),
    # Krolewska 27 to 45: before the long house and in its yard; the lay-by before Zacheta
    (-1062.0, -511.0, -1046.0, -518.0, 64, 5), (-1020.0, -526.5, -999.0, -536.0, 64, 6), (-1021.0, -536.0, -1005.0, -543.0, 64, 5),
    (-988.0, -552.0, -963.0, -563.0, 64, 5), (-995.0, -495.5, -973.5, -505.0, 60, 9), (-971.0, -507.5, -943.0, -519.5, 60, 6),
    (-874.0, -608.5, -850.0, -619.5, 0, 5),
    # Kredytowa below the church, Traugutta, Mazowiecka's bays, Plac Malachowskiego
    (-842.0, -467.2, -806.0, -480.5, 0, 5), (-884.0, -442.0, -954.0, -416.5, 0, 6), (-744.0, -525.2, -690.0, -541.5, 0, 5),
    (-742.0, -516.4, -690.0, -532.0, 0, 6), (-759.5, -436.0, -739.0, -296.0, 0, 4), (-750.0, -436.0, -729.5, -296.0, 0, 5),
    (-802.0, -578.0, -795.0, -571.0, 40, 9), (-776.5, -592.0, -771.0, -566.0, 0, 7),
]
# Single cars in the yards: x, z, the way they point (x, z)
YARDS = [
    (-1262.0, -249.0, 0.94, -0.35), (-1255.0, -252.0, 0.94, -0.35), (-1312.0, -229.0, 0.4, 0.9), (-1316.0, -226.5, 0.4, 0.9),
    (-856.0, -548.0, 0.3, 0.95), (-840.5, -557.0, 0.95, -0.3), (-977.0, -474.0, 0.4, 0.9), (-906.0, -346.0, 0.3, 0.95),
    (-899.0, -344.5, 0.3, 0.95), (-776.0, -290.5, 0.2, 0.98), (-770.5, -288.0, 0.2, 0.98), (-764.5, -287.0, 0.2, 0.98),
]
SHIFTS = (0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5, 2.0, -2.0, 2.6, -2.6, 3.2, -3.2)
RED = "#a5574a"
BLUE = "#2d62a3"
SLABS = "#c6c4be"
EARTH = "#b9ae9a"
SAND = "#c9ae8c"
# kind, tone, ring
SURFACES = [
    # the small court, blue with a red end: two pieces side by side, since surfaces that lie over each other flicker
    ("setts", RED, [(-813.0, -376.7), (-808.5, -377.9), (-805.7, -365.9), (-810.2, -364.7)]),
    ("setts", BLUE, [(-808.5, -377.9), (-788.5, -383.4), (-785.7, -371.4), (-805.7, -365.9)]),
    ("paving", SLABS, [(-1386.0, -258.0), (-1378.0, -256.5), (-1359.0, -212.0), (-1377.0, -204.5), (-1398.5, -253.0)]),
]
HEDGE = {"k": "hedge", "ty": "hedge_low", "tc": "photo", "sc": "S", "hs": 0.8}
HEDGES = [   # Plac Dabrowskiego's beds
    [(-1020.5, -328.8), (-1007.5, -324.8), (-1011.5, -305.0)], [(-1018.0, -368.6), (-1012.3, -373.0), (-1004.0, -375.2)],
    [(-1025.0, -361.5), (-1024.6, -352.0), (-1022.8, -341.0)],
]
WALKS = (-1040.0, -958.0, -386.0, -298.0)   # the garden of Plac Dabrowskiego: its walks are sand


def _rows(flat, stride):
    return [flat[i:i + stride] for i in range(0, len(flat) - stride + 1, stride)]


def _here(x, z):
    return any(b[0] < x < b[1] and b[2] < z < b[3] for b in BOXES)


def _key(row):
    return (round(row[0], 2), round(row[1], 2))


def _mean(p):
    n = len(p) // 2
    return sum(p[0::2]) / n, sum(p[1::2]) / n


def _present(out):
    return any(a.get("name", "").startswith("Zachęta") for a in out.get("landmarks", []))


def _garden_walks(out):
    return [p for p in out["paths"] if p.get("k") in ("footway", "path", "pedestrian", "foot")
            and all(WALKS[0] < x < WALKS[1] and WALKS[2] < z < WALKS[3] for x, z in _rows(p["p"], 2))]


def _courts(out):
    """The schools' court areas (OSM pitches) behind Kredytowa 6 and by Królewska: the real ones are red."""
    pitches = [(a, _mean(a["p"])) for a in out["areas"] if a.get("k") == "pitch"]
    return [a for a, (x, z) in pitches if (-825 < x < -765 and -365 < z < -320) or (-935 < x < -900 and -580 < z < -540)]


def _row_cars(row, shift):
    """The cars of ROWS[row], the whole row moved `shift` metres across."""
    from florian_ground import yaw_along
    x0, z0, x1, z1, slant, empty = ROWS[row]
    long = math.hypot(x1 - x0, z1 - z0)
    ux, uz = (x1 - x0) / long, (z1 - z0) / long
    n = int(long // (ALONG_STEP if slant == 0 else NOSE_STEP / math.sin(math.radians(slant)))) + 1
    c, s = math.cos(math.radians(slant)), math.sin(math.radians(slant))
    cars = []
    for k in range(n):
        if (k * 3 + row) % empty == empty - 1:
            continue
        t = long * (k + 0.5) / n
        ax, az = ux * c - uz * s, uz * c + ux * s
        if slant and (k * 5 + row) % 6 == 0:
            ax, az = -ax, -az
        cars.append([round(x0 + ux * t - uz * shift, 2), round(z0 + uz * t + ux * shift, 2), yaw_along(ax, az), (k * 7 + row * 3) % 10])
    return cars


class Room:
    """What a parked car must stand clear of: lanes, houses, crossings, junctions and the cars already there."""

    def __init__(self, out, others):
        import parked_thin
        from object_audit import World
        self.out, self.world, self.lanes, self.cars = out, World(out), parked_thin.Lanes(out), others

    def why_not(self, car, mates):
        import parked_thin
        from deska_ground import _boxes_meet
        from polin_ground import _by_junction, _crossed
        spot = (car[0], car[1])
        if self.world.lane_gap(spot)[0] < 1.7 or parked_thin.in_lane(self.lanes, car[:3]):
            return "lane"
        if self.world.in_building(spot, 1.6):
            return "house"
        if _crossed(self.out, car):
            return "crossing"
        if _by_junction(self.lanes, car[:3]):
            return "junction"
        if any(math.dist(spot, c[:2]) < 6.0 and _boxes_meet(car[:3], c[:3]) for c in self.cars + mates):
            return "car"
        return None

    def fit(self, cars, why=None):
        kept = []
        for car in cars:
            no = self.why_not(car, kept)
            if no is None:
                kept.append(car)
            elif why is not None:
                why.append((no, car))
        return kept


def _free(out, others, why=None):
    """Every row where most of its cars find room. Our lanes are a little wider than the real ones, so a row may move
    across by up to SHIFTS metres, all its cars together."""
    from florian_ground import yaw_along
    room = Room(out, list(others))
    start = len(others)
    for row in range(len(ROWS)):
        best = max(SHIFTS, key=lambda d: len(room.fit(_row_cars(row, d))) - 1.3 * abs(d))
        room.cars += room.fit(_row_cars(row, best), None if why is None else why.setdefault((row, best), []))
    room.cars += room.fit([[x, z, yaw_along(dx, dz), (k * 3 + 1) % 10] for k, (x, z, dx, dz) in enumerate(YARDS)])
    return room.cars[start:]


def apply(out, why=None):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map without the place (a
    test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return "zacheta_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "zacheta_ground: already in place"
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    old = {_key(r) for r in out.get(CARS_KEY, [])}
    parked = [r for r in _rows(out["parked"], 4) if _key(r) not in old]
    out["surfaces"] = [s for s in out["surfaces"] if s.get(TAG) != 1]
    out["lines"] = [s for s in out["lines"] if s.get(TAG) != 1]
    cars = _free(out, [r for r in parked if _here(r[0], r[1])], why)
    # before the cars varso_lot puts last: lots.json names the rows by number (see florian_ground.py)
    at = len(parked)
    while at and any(point_in_poly(parked[at - 1][0], parked[at - 1][1], poly) for poly in LOTS.values()):
        at -= 1
    out["parked"] = [v for r in parked[:at] + cars + parked[at:] for v in r]
    out[CARS_KEY] = [r[:2] for r in cars]
    for court in _courts(out):
        out["surfaces"].append({"k": "setts", "p": list(court["p"]), "tone": RED, TAG: 1})
    out["surfaces"] += [{"k": k, "p": [c for q in ring for c in q], "tone": tone, TAG: 1} for k, tone, ring in SURFACES]
    out["lines"] += [dict(HEDGE, p=[c for q in line for c in q], **{TAG: 1}) for line in HEDGES]
    for walk in _garden_walks(out):
        walk["tone"] = SAND
    out[STAMP] = VERSION
    return f"zacheta_ground: {len(cars)} parked cars, {len(_courts(out))} courts, {len(_garden_walks(out))} sand walks, {len(HEDGES)} hedges"


def check(out):
    """None when the pass is in and its cars stand free, else what is wrong."""
    from deska_ground import _boxes_meet
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != len(SURFACES) + len(_courts(out)) \
            or sum(1 for s in out["lines"] if s.get(TAG) == 1) != len(HEDGES):
        return "a surface or a hedge is missing or doubled"
    if any(w.get("tone") != SAND for w in _garden_walks(out)):
        return "a walk of Plac Dabrowskiego lost its sand"
    parked = [r for r in _rows(out["parked"], 4) if _here(r[0], r[1])]
    mine = {_key(r) for r in out.get(CARS_KEY, [])}
    if len(mine) < 150 or not mine <= {_key(r) for r in parked}:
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
        print("zacheta_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    err = check(out)
    if err:
        print("zacheta_ground: " + err)
        return 1
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1:]))
