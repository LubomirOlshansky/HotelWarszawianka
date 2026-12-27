#!/usr/bin/env python3
"""The ground round the POLIN museum and the Ghetto Heroes Monument (Muranów), as the real place has it.

    python3 -I tools/polin_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/polin_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Evidence (the GUGiK orthophoto and the 3D view through the game's own camera; local refs only): the
plaza between the museum and Zamenhofa is one even field of pale grey setts with a dark line inlaid
across it, not grey asphalt crossed by cream strips; the museum's car park, the drive to its dock
and the walks beside them are the same pale setts; two beds of brown mulch with trees stand by the
monument; the park's walks are pale grey slabs; the trees are wider than the 2018 scan's crowns;
and rows of parked cars line Zamenhofa, Lewartowskiego and Karmelicka, where the game had four cars.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map), every surface tagged TAG so a second run first takes out its own:
- SETTS, INLAY, BEDS, BLUE, LAWNS: the plaza, its line, the mulch beds, the two blue places, the school's lawns;
- WALK_TONE, PLAZA_TONE, DRIVE: tones of the walks, of the ones that cross the plaza, of the drive;
- ROWS: parked cars (CARS_KEY keeps them) on strips of setts where they stand off the carriageway;
- WIDER, TREES: the scan's crowns widened to the orthophoto's (GROWN_KEY keeps the scan's sizes) and
  the trees it lacks (TREES_KEY keeps them), appended to trees3d so no other tree changes its number.
The car park's own setts are a line in bake_lots.py (SEEN_SURFACES).
Standard library only, deterministic. Then run bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "polin_ground"
VERSION = 5
TAG = "polin"
TREES_KEY = "polin_trees"
CARS_KEY = "polin_cars"
GROWN_KEY = "polin_grown"

# The sun of the game warms a tone; these come out as the photo's pale neutral grey.
SETT = "#afb7bc"
WALK_TONE = "#bac2c6"
BAY_TONE = "#a2a9ad"
# Plaza, the walk down to Anielewicza and the walk up to Lewartowskiego, which share edges.
SETTS = [
    [(-2082.9, -1747.8), (-2052.4, -1763.7), (-2032.2, -1778.0), (-1998.0, -1720.4), (-2040.1, -1696.5),
     (-2048.1, -1691.6), (-2059.0, -1686.7), (-2092.6, -1746.0)],
    [(-2059.0, -1686.7), (-2048.1, -1691.6), (-2029.8, -1647.7), (-2035.4, -1647.7), (-2047.5, -1679.4), (-2052.4, -1681.3)],
    [(-2107.9, -1790.0), (-2102.4, -1790.0), (-2082.9, -1747.8), (-2092.6, -1746.0), (-2098.0, -1755.8)],
    # the drive down to the loading dock
    [(-2140.3, -1770.8), (-2133.0, -1775.5), (-2130.6, -1769.2), (-2130.6, -1753.3), (-2128.1, -1744.2),
     (-2121.8, -1731.4), (-2129.7, -1726.5), (-2135.1, -1743.6), (-2141.8, -1755.8), (-2154.4, -1762.5), (-2147.7, -1766.8)],
]
INLAY = [(-2082.9, -1747.8), (-2050.0, -1696.4), (-2049.6, -1696.7), (-2082.5, -1748.1)]
INLAY_TONE = "#5b5a58"
BEDS = [[(-2039.5, -1767.4), (-2031.6, -1771.9), (-2024.3, -1761.3), (-2028.0, -1758.0), (-2030.4, -1761.6), (-2034.7, -1758.9)],
        [(-2016.9, -1733.2), (-2010.8, -1737.4), (-2003.5, -1724.7), (-2011.4, -1720.4)]]
BED_TONE = "#5c4a44"
BLUE = [(-2053.0, -1667.2), (-2047.5, -1671.4), (-2044.8, -1667.2), (-2050.5, -1664.4)]
BLUE_TONE = "#4d8fb4"
# Lawns before the school and its clinic on Karmelicka, where the game had bare pavement.
LAWNS = [[(-2328.3, -1828.3), (-2335.4, -1841.5), (-2330.1, -1844.4), (-2323.0, -1831.2)],
         [(-2337.1, -1844.6), (-2351.6, -1871.4), (-2341.4, -1876.9), (-2326.9, -1850.1)]]
PLAZA_BOX = (-2094.0, -1779.0, -2003.0, -1690.0)
WALKS_BOX = (-2235.0, -1800.0, -1995.0, -1600.0)
DRIVE_AT = [(-2140.7, -1787.6), (-2100.4, -1630.8), (-2055.0, -1645.7)]   # service ways, by their first point

# Rows of parked cars: road (its name), first and last point beside it, metres of the cars' middles from
# the road's axis, nose-in or along the kerb. Read off the orthophoto; the kerb keeps them off the lanes.
ROWS = [
    ("Ludwika Zamenhofa", (-2047.0, -1836.0), (-1986.0, -1735.0), 6.7, True),
    ("Ludwika Zamenhofa", (-2050.0, -1806.0), (-1996.0, -1714.0), 4.65, False),
    ("Józefa Lewartowskiego", (-2150.0, -1794.0), (-2170.0, -1780.0), 6.9, True),
    ("Józefa Lewartowskiego", (-2186.5, -1766.5), (-2214.0, -1748.5), 6.9, True),
    ("Józefa Lewartowskiego", (-2158.0, -1771.0), (-2246.0, -1713.0), 4.65, False),
    ("Karmelicka", (-2333.0, -1826.0), (-2360.0, -1876.0), 6.2, True),
    ("Karmelicka", (-2322.0, -1770.0), (-2290.0, -1712.0), 4.65, False),
]
HALF_ROAD = 3.5
GAPS = {3, 11, 18, 24, 31, 40, 47, 58, 66, 71, 83}   # empty places, by number

# (x0, z0, x1, z1) the crowns to widen, and by how much (crown radius, top).
WIDER = ((-2232.0, -1800.0, -1994.0, -1596.0), 1.3, 1.1)
WIDER_FROM = 2.9
# [x, z, height, crown radius, crown base, kind]
TREES = [
    [-2069.7, -1762.4, 15.0, 5.0, 4.2, 0], [-2058.4, -1768.0, 14.5, 5.0, 4.2, 0], [-2077.4, -1758.2, 15.0, 4.8, 4.2, 0],
    [-2027.9, -1699.8, 14.0, 5.0, 4.0, 0], [-2022.4, -1703.0, 15.0, 4.8, 4.2, 0], [-2007.7, -1709.9, 14.5, 5.0, 4.0, 0],
    [-2036.0, -1696.3, 13.0, 4.4, 3.6, 0], [-2153.0, -1750.5, 14.0, 5.2, 4.0, 0], [-2199.0, -1733.0, 16.0, 5.6, 4.6, 0],
    [-2205.0, -1740.0, 15.0, 5.2, 4.4, 0],
    [-2109.2, -1635.4, 5.2, 1.9, 1.8, 0], [-2101.2, -1623.2, 5.0, 1.8, 1.8, 0], [-2043.2, -1670.2, 5.2, 1.9, 1.8, 0],
    [-2034.6, -1653.7, 5.2, 1.9, 1.8, 0],
    [-2030.5, -1666.6, 7.0, 2.6, 2.0, 0], [-2023.0, -1662.9, 7.2, 2.7, 2.0, 0], [-2018.1, -1660.4, 6.8, 2.5, 2.0, 0],
    [-2105.5, -1773.5, 5.6, 2.2, 1.8, 0], [-2101.5, -1767.0, 5.8, 2.2, 1.8, 0], [-2082.0, -1770.8, 6.4, 2.5, 2.0, 0],
]


def _flat(pts):
    return [round(c, 2) for p in pts for c in p]


def _mean(p):
    n = len(p) // 2
    return sum(p[0::2]) / n, sum(p[1::2]) / n


def _box(item, box):
    q = item["p"]
    return all(box[0] <= q[i] <= box[2] and box[1] <= q[i + 1] <= box[3] for i in range(0, len(q) - 1, 2))


def _present(out):
    return any(a.get("name") == "Muzeum Historii Żydów Polskich Polin" for a in out.get("landmarks", []))


def _segments(out, name):
    for r in out.get("roads", []):
        if r.get("name") == name:
            p = r["p"]
            for i in range(0, len(p) - 3, 2):
                yield (p[i], p[i + 1]), (p[i + 2], p[i + 3])


def _nearest(out, name, q):
    """The road's point nearest `q`, its axis there."""
    best = None
    for a, b in _segments(out, name):
        dx, dz = b[0] - a[0], b[1] - a[1]
        d = math.hypot(dx, dz)
        if d < 0.5:
            continue
        k = max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dz) / (d * d)))
        p = (a[0] + dx * k, a[1] + dz * k)
        gap = math.dist(p, q)
        if best is None or gap < best[0]:
            best = (gap, p, (dx / d, dz / d))
    return best


def car_rows(out):
    """[[x, z, yaw, paint], ...] of every row, and the row's strip of setts beside the carriageway."""
    from florian_ground import yaw_along
    from object_audit import World
    from deska_ground import _boxes_meet
    import parked_thin
    world = World(out)
    lanes = parked_thin.Lanes(out)
    others = _others(out)
    cars, strips = [], []
    number = 0
    for name, a, b, off, nose in ROWS:
        length = math.dist(a, b)
        step = 3.1 if nose else 5.9
        n = int(length // step)
        near, far = [], []
        deep = (HALF_ROAD + 0.1, off + 2.5) if nose else (HALF_ROAD + 0.1, off + 1.1)
        for k in range(n + 1):
            q = (a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n)
            _gap, on, (ux, uz) = _nearest(out, name, q)
            sx, sz = -uz, ux
            if (q[0] - on[0]) * sx + (q[1] - on[1]) * sz < 0:
                sx, sz = -sx, -sz
            near.append((on[0] + sx * deep[0], on[1] + sz * deep[0]))
            far.append((on[0] + sx * deep[1], on[1] + sz * deep[1]))
            number += 1
            x, z = round(on[0] + sx * off, 2), round(on[1] + sz * off, 2)
            if number in GAPS:
                continue
            ax, az = (ux * 0.42 + sx * 0.91, uz * 0.42 + sz * 0.91) if nose else (ux, uz)
            if not nose and (ux * sz - uz * sx) < 0 or nose and number % 4 == 0:
                ax, az = -ax, -az
            car = (x, z, yaw_along(ax, az))
            # a side street's mouth, a house, a zebra or a car already there leaves the place empty
            if world.lane_gap((x, z))[0] < (1.7 if nose else 0.9) or world.in_building((x, z), 1.6) or _crossed(out, car) \
                    or any(math.dist((x, z), c[:2]) < 6.0 and _boxes_meet(car, c[:3]) for c in others + cars):
                continue
            if _by_junction(lanes, car):
                continue
            cars.append([x, z, car[2], (number * 7) % 10])
        strips.append({"k": "setts", "p": _flat(near + far[::-1]), "tone": BAY_TONE, TAG: 1})
    return cars, strips


def _by_junction(lanes, car):
    """True where parked_thin takes a car away: by a junction, too near a lane."""
    import parked_thin
    gaps = parked_thin.lane_gaps(lanes, car)
    return bool(gaps) and min(g[0] for g in gaps) < parked_thin.JUNCTION_EDGE \
        and lanes.near_junction(car[0], car[1], parked_thin.JUNCTION_R)


def _others(out):
    p = out.get("parked", [])
    own = {tuple(c) for c in out.get(CARS_KEY, [])}
    return [p[i:i + 4] for i in range(0, len(p) - 3, 4)
            if -2400 < p[i] < -1950 and -1900 < p[i + 1] < -1590 and (p[i], p[i + 1]) not in own]


def _crossed(out, car):
    """True when a crossing or a cycle way runs through the car."""
    for path in out.get("paths", []):
        if path.get("k") not in ("zebra", "cyclecross", "cycle"):
            continue
        p = path["p"]
        for i in range(0, len(p) - 3, 2):
            dx, dz = p[i + 2] - p[i], p[i + 3] - p[i + 1]
            d2 = dx * dx + dz * dz or 1.0
            k = max(0.0, min(1.0, ((car[0] - p[i]) * dx + (car[1] - p[i + 1]) * dz) / d2))
            if math.dist(car[:2], (p[i] + dx * k, p[i + 1] + dz * k)) < 2.2 + path.get("w", 2.0) * 0.5:
                return True
    return False


def _take_out(rows, stride, spots):
    """`rows` without the last row on each of `spots`, and the numbers of the ones that went."""
    left = {(round(x, 2), round(z, 2)) for x, z in spots}
    gone = set()
    for i in range(len(rows) // stride - 1, -1, -1):
        spot = (round(rows[i * stride], 2), round(rows[i * stride + 1], 2))
        if spot in left:
            left.discard(spot)
            gone.add(i)
    return [v for i in range(len(rows) // stride) if i not in gone for v in rows[i * stride:i * stride + stride]], gone


def _undo(out):
    """The map without this pass's surfaces, trees, wider crowns and cars."""
    out["surfaces"] = [s for s in out.get("surfaces", []) if s.get(TAG) != 1]
    trees, gone = _take_out(out.get("trees3d", []), 6, out.pop(TREES_KEY, []))
    out["trees3d"] = trees
    out["trees3d_crown"] = [c for i, c in enumerate(out.get("trees3d_crown", [])) if i not in gone]
    was = {(x, z): (h, r) for x, z, h, r in out.pop(GROWN_KEY, [])}
    for i in range(0, len(trees) - 5, 6):
        if (trees[i], trees[i + 1]) in was:
            trees[i + 2], trees[i + 3] = was[(trees[i], trees[i + 1])]
    out["parked"], _gone = _take_out(out.get("parked", []), 4, out.pop(CARS_KEY, []))


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map without
    the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return "polin_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "polin_ground: already in place"
    _undo(out)
    import bake_osm
    trees = out["trees3d"]
    crowns = out["trees3d_crown"]
    if len(crowns) * 6 != len(trees):
        raise ValueError("polin_ground: trees3d and trees3d_crown are out of step")
    box, wide, tall = WIDER
    grown = []
    for i in range(0, len(trees) - 5, 6):
        x, z, h, r = trees[i:i + 4]
        if box[0] < x < box[2] and box[1] < z < box[3] and r >= WIDER_FROM:
            grown.append([x, z, h, r])
            trees[i + 2], trees[i + 3] = round(h * tall, 2), round(min(r * wide, 7.4), 2)
    out[GROWN_KEY] = grown
    rows = [v for t in TREES for v in t]
    out["trees3d"] = trees + rows
    out["trees3d_crown"] = crowns + bake_osm.crown_scales(rows, out.get("roads", []))
    out[TREES_KEY] = [t[:2] for t in TREES]

    cars, strips = car_rows(out)
    from varso_lot import LOTS
    parked = out["parked"]
    at = len(parked)   # before the cars varso_lot puts last, as florian_ground does (lots.json numbers the rows)
    while at and any(bake_osm.point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    out["parked"] = parked[:at] + [v for c in cars for v in c] + parked[at:]
    out[CARS_KEY] = [c[:2] for c in cars]

    def surface(kind, pts, tone):
        return {"k": kind, "p": _flat(pts), "tone": tone, TAG: 1}
    out["surfaces"] += [surface("setts", p, SETT) for p in SETTS] + strips + [
        surface("garden", INLAY, INLAY_TONE), surface("garden", BLUE, BLUE_TONE)] + [
        surface("garden", b, BED_TONE) for b in BEDS] + [{"k": "garden", "p": _flat(p), "tone": "#8fbd58", TAG: 1} for p in LAWNS]
    walks = 0
    for path in out.get("paths", []):
        if path.get("k") == "foot" and _box(path, WALKS_BOX):
            path["tone"] = SETT if _box(path, PLAZA_BOX) else WALK_TONE
            walks += 1
    for road in out.get("roads", []):
        if road.get("k") == "service" and any(math.dist(road["p"][:2], d) < 0.6 for d in DRIVE_AT):
            road["tone"] = SETT
    out[STAMP] = VERSION
    return (f"polin_ground: {len(SETTS)} fields of setts, {walks} walks, {len(TREES)} trees and {len(grown)} wider ones, "
            f"{len(cars)} parked cars")


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != len(SETTS) + len(ROWS) + 2 + len(BEDS) + len(LAWNS):
        return "a surface is missing or doubled"
    trees, parked = out["trees3d"], out["parked"]
    if len(out["trees3d_crown"]) * 6 != len(trees):
        return "trees3d and trees3d_crown are out of step"
    import object_audit
    world = object_audit.World(out)
    near = [(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6)
            if -2400 < trees[i] < -1950 and -1900 < trees[i + 1] < -1590]
    for t in TREES:
        if (t[0], t[1]) not in near:
            return f"the tree at ({t[0]}, {t[1]}) is missing"
        if world.in_building((t[0], t[1]), 0.0) or world.lane_gap((t[0], t[1]))[0] < 1.0:
            return f"the tree at ({t[0]}, {t[1]}) stands in a building or a lane"
    from deska_ground import _boxes_meet
    cars = [(parked[i], parked[i + 1], parked[i + 2]) for i in range(0, len(parked) - 3, 4)
            if -2400 < parked[i] < -1950 and -1900 < parked[i + 1] < -1590]
    mine = {tuple(c) for c in out.get(CARS_KEY, [])}
    if len(mine) < 40 or not mine <= {c[:2] for c in cars}:
        return "a parked car is missing"
    for i, a in enumerate(cars):
        if a[:2] not in mine:
            continue
        for j, b in enumerate(cars):
            if i != j and math.dist(a[:2], b[:2]) < 5.0 and _boxes_meet(a, b):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("polin_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    err = check(out)
    if err:
        print("polin_ground: " + err)
        return 1
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
