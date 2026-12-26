#!/usr/bin/env python3
"""The ground between the houses of the Old Town and Podwale, as it really is.

    python3 -I tools/stare_miasto_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/stare_miasto_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Evidence (straight-down plans of the 3D view laid beside the map metre by metre, local refs only;
docs/areas/stare_miasto.md): the lanes are dark grey-brown setts from wall to wall, not grey asphalt
with a cream strip; Kanonia is dark setts in big squares of pale slabs; the yards are lawns under
big trees, not bare grey; cars stand along Podwale and in the yards.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map), every surface tagged TAG so a second run first takes out its own:
- LANES: a strip of setts under every wide walk inside LANES_IN (outside MARKET), the walk in its tone;
- KANONIA: the square's setts and its grid of slab lines;
- DUNAJ, WALLS: Szeroki Dunaj cobbled from wall to wall, the walk between the two old walls;
- TERRACE: the viewing terrace above the Vistula slope;
- LAWNS, YARDS, SHRUBS: green yards, light paved yards, the planted bank along Podwale;
- STREET_TONES: roads that are cobbled;
- TREES (TREES_KEY) and ROWS of parked cars (CARS_KEY), placed clear of lanes, houses and crossings.
Standard library only, deterministic. Then run bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "stare_miasto_ground"
VERSION = 1
TAG = "stare"
TREES_KEY = "stare_trees"
CARS_KEY = "stare_cars"
BOX = (-1110.0, -1920.0, -650.0, -1190.0)

LANE = "#a39b90"
# The lanes inside the old walls; the market square and Plac Zamkowy have their own floors.
LANES_IN = [(-745.0, -1552.0), (-712.0, -1546.0), (-690.0, -1572.0), (-664.0, -1650.0), (-668.0, -1700.0), (-700.0, -1760.0),
            (-790.0, -1850.0), (-850.0, -1870.0), (-905.0, -1838.0), (-966.0, -1772.0), (-962.0, -1688.0), (-925.0, -1625.0),
            (-870.0, -1590.0), (-800.0, -1556.0)]
MARKET = [(-792.0, -1690.0), (-733.0, -1740.0), (-792.0, -1812.0), (-864.0, -1757.0)]
LANE_MIN = 2.4
LANE_SIDE = 3.6

KANONIA = [(-704.5, -1683.0), (-683.5, -1702.0), (-675.5, -1698.0), (-672.5, -1661.0), (-679.0, -1659.0), (-687.0, -1672.0)]
KANONIA_TONE = "#8d8983"
KANONIA_LINE = "#c4c0b6"
# Szeroki Dunaj from wall to wall, in the lanes' own tone (their strips lie at the same height).
DUNAJ = [(-957.5, -1752.0), (-945.0, -1764.0), (-909.5, -1722.0), (-918.0, -1712.5)]
# The cobbled walk between the two old walls, from the Barbican round to Waski Dunaj.
WALLS_TONE = "#b3a295"
WALLS = [
    [(-930.0, -1818.5), (-921.0, -1823.0), (-917.5, -1813.5), (-944.0, -1786.0), (-951.0, -1796.0)],
    [(-951.0, -1796.0), (-944.0, -1786.0), (-957.0, -1772.5), (-969.0, -1779.0)],
    [(-969.0, -1779.0), (-957.0, -1772.5), (-972.0, -1753.0), (-983.0, -1758.0)],
    [(-983.0, -1758.0), (-972.0, -1753.0), (-976.0, -1737.0), (-987.0, -1737.0)],
]
# The viewing terrace on Gnojna Gora (Brzozowa): pale slabs, two islands of green in it.
TERRACE_TONE = "#d2ccbe"
TERRACE = [
    [(-701.0, -1770.0), (-697.0, -1775.0), (-690.0, -1777.0), (-683.0, -1775.5), (-675.0, -1769.0), (-690.0, -1758.0)],
    [(-690.0, -1758.0), (-675.0, -1769.0), (-667.5, -1758.0), (-664.0, -1751.0), (-680.0, -1746.0)],
    [(-680.0, -1746.0), (-664.0, -1751.0), (-660.0, -1746.0), (-658.5, -1722.0), (-664.0, -1724.0), (-671.0, -1732.0)],
]
GRASS = "#86ab59"
LAWNS = [
    # behind Piwna: the big shady yard, the garden of St Martin's
    [(-937.0, -1690.0), (-931.0, -1693.0), (-897.0, -1655.0), (-901.0, -1652.0), (-914.0, -1664.0), (-930.0, -1669.0), (-941.0, -1677.0)],
    [(-923.0, -1695.0), (-908.0, -1704.0), (-893.0, -1684.0), (-884.0, -1670.0), (-892.0, -1660.0)],
    [(-849.0, -1598.0), (-840.0, -1605.0), (-824.0, -1590.5), (-829.0, -1586.0), (-838.0, -1592.0)],
    # between the Jesuits' church and the market's south row
    [(-775.0, -1682.0), (-761.0, -1697.0), (-745.0, -1693.0), (-731.0, -1682.0), (-746.0, -1668.5), (-757.0, -1662.0)],
    # by the cathedral's south flank
    [(-692.0, -1622.0), (-678.0, -1622.0), (-668.0, -1606.0), (-686.0, -1590.0), (-697.0, -1601.0)],
    # Podwale's yards
    [(-1047.0, -1652.0), (-1019.0, -1666.0), (-1009.0, -1645.0), (-1034.0, -1637.0)],
    [(-1046.0, -1612.0), (-1019.0, -1645.0), (-1013.0, -1641.0), (-1042.0, -1607.0)],
    [(-1010.0, -1624.0), (-1003.0, -1629.0), (-994.0, -1612.0), (-999.0, -1609.0)],
    [(-986.0, -1597.0), (-979.0, -1601.0), (-966.0, -1581.0), (-974.0, -1574.0)],
    # the islands on Gnojna Gora's terrace
    [(-695.0, -1764.0), (-692.0, -1768.5), (-687.5, -1768.5), (-669.5, -1750.0), (-671.0, -1747.0), (-676.0, -1746.5), (-685.0, -1752.0)],
    [(-674.0, -1741.0), (-668.0, -1741.0), (-666.0, -1737.5), (-668.0, -1733.5), (-671.0, -1734.5)],
    # the court of the palace on Senatorska
    [(-905.0, -1300.0), (-893.0, -1303.0), (-873.0, -1296.0), (-884.0, -1277.0), (-896.0, -1281.0)],
]
YARD = "#b8ad9c"
YARDS = [
    [(-891.0, -1668.0), (-880.0, -1661.0), (-862.0, -1643.0), (-868.0, -1634.0), (-884.0, -1628.0), (-897.0, -1641.0)],
    [(-1006.0, -1612.0), (-992.0, -1607.0), (-972.0, -1573.0), (-985.0, -1563.0), (-1008.0, -1590.0)],
    [(-908.0, -1531.0), (-900.0, -1526.0), (-926.0, -1481.0), (-936.0, -1486.0)],
]
SHRUBS = [[(-979.0, -1664.0), (-975.0, -1666.5), (-951.0, -1631.0), (-927.0, -1598.0), (-931.0, -1595.5), (-955.0, -1629.0)],
    # the planted bank under Podwale by the Barbican, the bed along the inner wall, the one north of the Barbican
    [(-957.0, -1828.0), (-949.0, -1825.0), (-960.5, -1803.0), (-970.0, -1806.0)],
    [(-917.5, -1813.5), (-944.0, -1786.0), (-947.0, -1789.0), (-921.5, -1817.0)],
    [(-957.0, -1772.5), (-972.0, -1753.0), (-974.0, -1754.5), (-960.0, -1774.5)],
    [(-912.0, -1838.0), (-905.0, -1841.0), (-882.0, -1876.0), (-888.0, -1879.0)],
]
SHRUB_TONE = "#5d7747"
STREET_TONES = {"Brzozowa": "#958d84"}

# [x, z, height, crown radius, crown base, kind]: crowns seen in the plan that the scan lacks.
TREES = [
    # behind Piwna
    [-934.0, -1684.0, 15.0, 5.4, 4.2, 0], [-921.0, -1675.0, 16.0, 6.0, 4.4, 0], [-910.0, -1688.0, 12.0, 4.4, 3.4, 0],
    [-903.0, -1673.0, 14.0, 5.0, 4.0, 0], [-892.0, -1673.0, 12.0, 4.4, 3.4, 0], [-886.0, -1637.5, 9.0, 3.6, 2.8, 0],
    [-846.0, -1597.0, 11.0, 4.2, 3.2, 0], [-831.0, -1591.0, 12.0, 4.4, 3.4, 0],
    [-768.0, -1685.0, 14.0, 5.2, 4.0, 0], [-742.0, -1690.0, 14.0, 5.2, 4.0, 0], [-755.0, -1673.0, 15.0, 5.6, 4.2, 0],
    [-735.0, -1679.0, 13.0, 4.6, 3.6, 0], [-690.0, -1609.0, 14.0, 5.6, 4.0, 0], [-683.0, -1596.0, 12.0, 4.6, 3.4, 0],
    # Podwale's yards
    [-1022.0, -1650.0, 12.0, 4.8, 3.4, 0], [-1035.0, -1645.0, 11.0, 4.2, 3.2, 0], [-1030.0, -1629.0, 9.0, 3.6, 2.8, 0],
    [-1038.0, -1617.0, 10.0, 3.8, 3.0, 0], [-1003.0, -1621.0, 11.0, 4.0, 3.2, 0], [-977.0, -1588.0, 13.0, 4.8, 3.8, 0],
    [-971.0, -1577.0, 13.0, 4.8, 3.8, 0], [-1018.0, -1594.0, 12.0, 4.4, 3.4, 0],
    # the court on Senatorska
    [-893.5, -1297.0, 12.0, 4.6, 3.4, 0], [-889.0, -1286.0, 9.0, 3.4, 2.8, 0],
]

# Parked cars beside a street: its name, first and last point beside it, metres of the cars' middles
# from the road's axis, nose-in or along the kerb. Read off the plan; the checks keep them off the lanes.
ROWS = [
    ("Podwale", (-978.0, -1652.0), (-905.0, -1571.0), 6.1, True),
    ("Podwale", (-985.0, -1630.0), (-926.0, -1556.0), 4.0, False),
    ("Podwale", (-895.0, -1562.0), (-846.0, -1523.0), 6.1, True),
]
# Cars in a yard: first and last middle, the way they point.
YARD_CARS = [
    ((-906.0, -1522.0), (-918.0, -1500.0), (0.86, 0.5)),
    ((-838.0, -1477.0), (-852.0, -1450.0), (0.86, 0.5)),
    ((-883.0, -1655.0), (-875.0, -1643.0), (0.8, -0.6)),
    ((-985.0, -1604.0), (-979.0, -1580.0), (0.5, 0.86)),
    ((-950.0, -1749.5), (-943.0, -1741.0), (0.76, 0.65)),
    ((-679.5, -1682.0), (-676.0, -1664.0), (1.0, 0.1)),
    ((-913.0, -1210.0), (-926.0, -1206.0), (0.3, 0.95)),
]
GAPS = {4, 9, 17, 22, 30, 37, 45, 52, 61, 68, 77, 85, 94, 103, 111, 120, 128}


def _flat(pts):
    return [round(c, 2) for p in pts for c in p]


def _pairs(flat):
    return list(zip(flat[0::2], flat[1::2]))


def _inside(p, ring):
    hit = False
    for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
        if (az > p[1]) != (bz > p[1]) and p[0] < (bx - ax) * (p[1] - az) / (bz - az) + ax:
            hit = not hit
    return hit


def _present(out):
    return any(math.dist(a.get("p", [0, 0])[:2], (-700.6, -1685.8)) < 60.0 for a in out.get("buildings", []) if isinstance(a, dict)) \
        and any(r.get("name") == "Kapitulna" for r in out.get("roads", []))


def _strip(a, b, half):
    d = math.dist(a, b)
    ux, uz = (b[0] - a[0]) / d, (b[1] - a[1]) / d
    n = (-uz * half, ux * half)
    # half a metre over each end closes the wedge at a bend
    a, b = (a[0] - ux * 0.5, a[1] - uz * 0.5), (b[0] + ux * 0.5, b[1] + uz * 0.5)
    return [(a[0] + n[0], a[1] + n[1]), (b[0] + n[0], b[1] + n[1]), (b[0] - n[0], b[1] - n[1]), (a[0] - n[0], a[1] - n[1])]


def _lines(ring, along, step, half):
    """Strips `step` apart in direction `along`, each cut to the (convex) ring."""
    d = math.hypot(*along)
    ux, uz = along[0] / d, along[1] / d
    nx, nz = -uz, ux
    offs = [x * nx + z * nz for x, z in ring]
    out = []
    k = math.ceil((min(offs) + 0.4) / step)
    while k * step < max(offs) - 0.4:
        c = k * step
        k += 1
        hits = []
        for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
            oa, ob = ax * nx + az * nz - c, bx * nx + bz * nz - c
            if (oa > 0) != (ob > 0):
                t = oa / (oa - ob)
                x, z = ax + (bx - ax) * t, az + (bz - az) * t
                hits.append(x * ux + z * uz)
        if len(hits) < 2 or max(hits) - min(hits) < 1.5:
            continue
        lo, hi = min(hits), max(hits)
        out.append([(ux * s + nx * (c + o), uz * s + nz * (c + o)) for s, o in ((lo, half), (hi, half), (hi, -half), (lo, -half))])
    return out


def _lanes(out):
    for path in out.get("paths", []):
        if path.get("k") != "foot" or path.get("w", 0.0) < LANE_MIN:
            continue
        q = _pairs(path["p"])
        if len(q) > 1 and all(_inside(p, LANES_IN) for p in q) and not any(_inside(p, MARKET) for p in q):
            yield path, q


def _surfaces(out):
    def s(kind, pts, tone):
        return {"k": kind, "p": _flat(pts), "tone": tone, TAG: 1}
    new = []
    for path, q in _lanes(out):
        half = path["w"] * 0.5 + LANE_SIDE
        new += [s("setts", _strip(a, b, half), LANE) for a, b in zip(q, q[1:]) if math.dist(a, b) > 0.3]
    new += [s("setts", KANONIA, KANONIA_TONE), s("setts", DUNAJ, LANE)]
    new += [s("setts", p, WALLS_TONE) for p in WALLS] + [s("granite", p, TERRACE_TONE) for p in TERRACE]
    for along in ((20.1, -17.6), (17.6, 20.1)):
        new += [s("garden", p, KANONIA_LINE) for p in _lines(KANONIA, along, 5.4, 0.28)]
    new += [s("garden", p, GRASS) for p in LAWNS]
    new += [s("setts", p, YARD) for p in YARDS]
    new += [s("garden", p, SHRUB_TONE) for p in SHRUBS]
    return new


def _cars(out):
    """[[x, z, yaw, paint], ...]: every place of ROWS and YARD_CARS that is really free."""
    from florian_ground import yaw_along
    from object_audit import World
    from deska_ground import _boxes_meet
    from polin_ground import _crossed, _nearest, _by_junction
    import parked_thin
    world, lanes = World(out), parked_thin.Lanes(out)
    p = out.get("parked", [])
    others = [p[i:i + 4] for i in range(0, len(p) - 3, 4) if BOX[0] < p[i] < BOX[2] and BOX[1] < p[i + 1] < BOX[3]]
    trees = [t[:2] for t in TREES]
    places, number = [], 0
    for name, a, b, off, nose in ROWS:
        n = max(1, int(math.dist(a, b) // (3.0 if nose else 5.9)))
        for k in range(n + 1):
            q = (a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n)
            _gap, on, (ux, uz) = _nearest(out, name, q)
            sx, sz = -uz, ux
            if (q[0] - on[0]) * sx + (q[1] - on[1]) * sz < 0:
                sx, sz = -sx, -sz
            places.append((on[0] + sx * off, on[1] + sz * off, (ux * 0.3 + sx, uz * 0.3 + sz) if nose else (ux, uz), nose))
    for a, b, way in YARD_CARS:
        n = max(1, int(math.dist(a, b) // 2.9))
        places += [(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n, way, True) for k in range(n + 1)]
    cars = []
    for x, z, way, nose in places:
        number += 1
        if number in GAPS:
            continue
        x, z = round(x, 2), round(z, 2)
        turn = -1.0 if number % 4 == 0 else 1.0
        car = (x, z, yaw_along(way[0] * turn, way[1] * turn))
        if world.lane_gap((x, z))[0] < (1.7 if nose else 0.9) or world.in_building((x, z), 1.5) or _crossed(out, car) \
                or any(math.dist((x, z), t) < 2.4 for t in trees) \
                or any(math.dist((x, z), c[:2]) < 6.0 and _boxes_meet(car, c[:3]) for c in others + cars) \
                or _by_junction(lanes, car):
            continue
        cars.append([x, z, car[2], (number * 7) % 10])
    return cars


def _undo(out):
    from polin_ground import _take_out
    out["surfaces"] = [s for s in out.get("surfaces", []) if s.get(TAG) != 1]
    trees, gone = _take_out(out.get("trees3d", []), 6, out.pop(TREES_KEY, []))
    out["trees3d"] = trees
    out["trees3d_crown"] = [c for i, c in enumerate(out.get("trees3d_crown", [])) if i not in gone]
    out["parked"], _gone = _take_out(out.get("parked", []), 4, out.pop(CARS_KEY, []))


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map without
    the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return f"{STAMP}: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return f"{STAMP}: already in place"
    _undo(out)
    import bake_osm
    from varso_lot import LOTS
    out["surfaces"] += _surfaces(out)
    lanes = 0
    for path, _q in _lanes(out):
        path["tone"] = LANE
        lanes += 1
    for road in out.get("roads", []):
        if road.get("name") in STREET_TONES:
            road["tone"] = STREET_TONES[road["name"]]
    rows = [v for t in TREES for v in t]
    # Before Plac Krasinskich's own, which that pass takes out and puts back last.
    old = out["trees3d"]
    last = {(round(x, 2), round(z, 2)) for x, z in out.get("krasinskich_trees", [])}
    at = min((i for i in range(0, len(old) - 5, 6) if (round(old[i], 2), round(old[i + 1], 2)) in last), default=len(old))
    out["trees3d"] = old[:at] + rows + old[at:]
    out["trees3d_crown"][at // 6:at // 6] = bake_osm.crown_scales(rows, out.get("roads", []))
    out[TREES_KEY] = [t[:2] for t in TREES]
    cars = _cars(out)
    parked = out["parked"]
    at = len(parked)   # before the cars varso_lot puts last (lots.json numbers the rows)
    while at and any(bake_osm.point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    out["parked"] = parked[:at] + [v for c in cars for v in c] + parked[at:]
    out[CARS_KEY] = [c[:2] for c in cars]
    out[STAMP] = VERSION
    mine = sum(1 for s in out["surfaces"] if s.get(TAG) == 1)
    return f"{STAMP}: {mine} surfaces ({lanes} lanes), {len(TREES)} trees, {len(cars)} parked cars"


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    fixed = len(LAWNS) + len(YARDS) + len(SHRUBS) + len(WALLS) + len(TERRACE) + 2
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) < fixed + 20:
        return "surfaces are missing"
    trees = out["trees3d"]
    if len(out["trees3d_crown"]) * 6 != len(trees):
        return "trees3d and trees3d_crown are out of step"
    import object_audit
    from deska_ground import _boxes_meet
    world = object_audit.World(out)
    near = {(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6) if BOX[0] < trees[i] < BOX[2] and BOX[1] < trees[i + 1] < BOX[3]}
    for t in TREES:
        if (t[0], t[1]) not in near:
            return f"the tree at ({t[0]}, {t[1]}) is missing"
        if world.in_building((t[0], t[1]), 0.0) or world.lane_gap((t[0], t[1]))[0] < 1.0:
            return f"the tree at ({t[0]}, {t[1]}) stands in a building or a lane"
    p = out["parked"]
    cars = [tuple(p[i:i + 3]) for i in range(0, len(p) - 3, 4) if BOX[0] < p[i] < BOX[2] and BOX[1] < p[i + 1] < BOX[3]]
    mine = {tuple(c) for c in out.get(CARS_KEY, [])}
    if len(mine) < 30 or not mine <= {c[:2] for c in cars}:
        return "a parked car is missing"
    for i, a in enumerate(cars):
        if a[:2] in mine and any(j != i and math.dist(a[:2], b[:2]) < 5.0 and _boxes_meet(a, b) for j, b in enumerate(cars)):
            return f"the parked car at ({a[0]}, {a[1]}) overlaps another"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if "--check" in argv:
        err = check(data)
        print(f"{STAMP}: " + (err or "OK"))
        return 1 if err else 0
    print(apply(data))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, separators=(",", ":"), ensure_ascii=False)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
