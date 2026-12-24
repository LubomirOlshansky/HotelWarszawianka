#!/usr/bin/env python3
"""Plac Krasińskich's ground as it is since the square was relaid: grey setts, pale slabs, no cycle strips.

    python3 -I tools/krasinskich_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/krasinskich_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)
    python3 -I tools/krasinskich_ground.py --write-objects                   (cars, lamps, posts → road_objects.json)

The map drew a beige square with white strips across it, a plaster wall along the planted bed, brick-red
cycle strips down both kerbs, bare asphalt between the 1960s blocks and an empty Długa. From the 2025
orthophoto and street photos of 2024 to 2026 (Mapillary; docs/areas/plac_krasinskich.md):
- SQUARE, SLABS: the square is one field of grey setts, every pavement round it pale granite slabs;
- STREET_TONE: the carriageways are dark grey setts, not black asphalt;
- CYCLE: there are no painted cycle strips on this stretch;
- WALL: the bed has a low stone kerb (part of the monument's model), not a 1.6 m plaster wall;
- YARD: the yard between Długa 19, Miodowa 23 and Schillera 4 is grass under old trees;
- WALKS: footways that ran through the monument's terrace go round it;
- TREES: the red plum by the monument, more birches in the bed, the thicket behind the court.
The parked cars of Długa, the cast-iron lamps and the kerb posts are `point_fixes.plac_krasinskich` of
game/data/road_objects.json, laid by tools/object_fixes.py; `--write-objects` writes them from this file.
The sand lot behind the court is a surface fix of tools/bake_lots.py.
bake_osm.py and check_post_passes.py call `apply`. Standard library only, deterministic.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.dirname(HERE)
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
OBJECTS = os.path.join(ROOT, "game", "data", "road_objects.json")
STAMP = "krasinskich_ground"
AREA = "plac_krasinskich"
TAG = "krasinskich_ground"
TREES_KEY = "krasinskich_trees"
VERSION = 1

BOX = (-1290.0, -1712.0, -1165.0, -1600.0)   # x0, z0, x1, z1: the walks that take the slabs' tone
SETTS = "#97979a"         # the square's grey setts
SLABS = "#c9c8c4"         # pale granite pavements
STREET_TONE = "#66696f"   # the carriageway's dark setts
SAND = "#b9b2a3"          # the sand lot's own tone (map_builder's gravel lots)
MATCH = 0.7
SQUARE = (-1241.0, -1682.4)   # the paving's first point
CYCLE = [(-1292.4, -1682.5), (-1292.9, -1681.9), (-1293.7, -1696.0), (-1293.1, -1696.4),
         # over the junction with Długa and down Miodowa
         (-1228.6, -1639.0), (-1228.1, -1639.5), (-1234.3, -1632.0), (-1234.8, -1631.4), (-1211.2, -1624.1),
         (-1210.7, -1624.7), (-1215.0, -1618.2), (-1215.5, -1617.6), (-1201.5, -1617.7), (-1201.1, -1618.3),
         (-1205.3, -1611.8), (-1205.8, -1611.2)]
WALL = (-1254.3, -1678.2)
STREETS = [(-1273.5, -1670.3), (-1290.5, -1687.0), (-1216.3, -1623.3), (-1113.8, -1753.4)]
AISLES = [(-1224.9, -1756.5), (-1217.2, -1773.2), (-1160.7, -1815.6)]   # the sand lot's tracks
BED = (-1223.8, -1651.1)      # the bed's lawn: the model draws the bed, the slabs run up to it
# The paved ground on both sides of the street, up to the square, the bed and the houses.
PAVEMENTS = [
    [(-1215.4, -1631.6), (-1229.5, -1642.9), (-1256.8, -1665.3), (-1269.1, -1675.6), (-1276.0, -1681.8),
     (-1283.6, -1689.6), (-1279.8, -1692.3), (-1275.5, -1688.6), (-1264.9, -1680.7), (-1259.9, -1687.0),
     (-1255.5, -1680.6), (-1244.5, -1682.0), (-1241.0, -1682.4), (-1236.2, -1675.4), (-1239.3, -1673.2),
     (-1234.3, -1666.4), (-1231.4, -1668.5), (-1221.5, -1654.4), (-1221.8, -1653.8), (-1217.0, -1649.9),
     (-1208.5, -1660.4), (-1190.7, -1682.2), (-1189.8, -1683.6), (-1174.6, -1702.4), (-1167.0, -1693.6),
     (-1196.4, -1657.2), (-1212.5, -1635.4)],
    [(-1277.0, -1665.0), (-1264.6, -1654.6), (-1237.4, -1632.2), (-1222.8, -1620.2), (-1229.6, -1609.4),
     (-1265.9, -1554.4), (-1270.8, -1557.8), (-1266.0, -1565.6), (-1246.6, -1595.8), (-1232.2, -1618.6),
     (-1246.7, -1627.3), (-1254.4, -1625.1), (-1251.3, -1629.9), (-1266.2, -1641.3), (-1277.8, -1650.5),
     (-1282.0, -1657.2), (-1279.6, -1661.4)],
]
YARD = [(-1246.0, -1534.0), (-1217.7, -1575.9), (-1214.0, -1586.4), (-1188.0, -1569.3), (-1190.2, -1557.7),
        (-1218.3, -1516.1), (-1213.0, -1505.0), (-1240.0, -1499.0), (-1251.0, -1524.0)]
# First point -> the whole new line, for the walks that crossed the terrace.
WALKS = {
    (-1216.5, -1713.6): [(-1216.5, -1713.6), (-1213.7, -1709.3), (-1216.4, -1701.6), (-1217.0, -1697.6), (-1229.1, -1690.6), (-1239.0, -1683.6)],
    (-1237.5, -1690.7): [(-1262.2, -1687.4), (-1258.4, -1680.6), (-1264.3, -1677.3)],
    (-1219.0, -1703.1): [(-1216.4, -1701.6), (-1215.6, -1699.0)],
    (-1231.7, -1694.5): [(-1229.1, -1690.6), (-1228.5, -1689.7)],
}
# x, z, height, crown radius, crown base, conifer.
TREES = [(-1249.6, -1678.8, 7.6, 2.6, 2.0, 0), (-1242.6, -1669.0, 12.6, 3.1, 3.6, 0), (-1230.0, -1657.4, 10.8, 2.8, 3.2, 0),
         (-1189.6, -1678.6, 6.4, 1.9, 2.2, 0),
         (-1219.4, -1747.2, 14.5, 4.4, 3.8, 0), (-1212.4, -1741.6, 12.2, 3.7, 3.2, 0), (-1204.6, -1746.4, 13.4, 4.0, 3.4, 0),
         (-1222.4, -1737.6, 15.2, 4.4, 4.0, 0), (-1213.6, -1732.4, 13.8, 4.1, 3.6, 0), (-1206.0, -1726.6, 12.4, 3.8, 3.2, 0),
         (-1228.4, -1757.0, 14.0, 4.2, 3.6, 0), (-1236.4, -1762.4, 15.4, 4.5, 4.0, 0), (-1243.4, -1788.4, 13.2, 4.0, 3.2, 0),
         (-1228.2, -1790.6, 11.6, 3.5, 3.0, 0), (-1231.0, -1801.0, 12.8, 3.9, 3.2, 0), (-1203.6, -1766.6, 11.2, 3.3, 3.0, 0),
         (-1252.4, -1786.6, 15.0, 4.4, 3.8, 0), (-1236.2, -1775.6, 14.6, 4.3, 3.8, 0), (-1197.4, -1754.8, 13.4, 4.0, 3.4, 0),
         (-1207.0, -1558.6, 15.6, 4.6, 4.4, 0), (-1222.6, -1541.2, 16.4, 4.8, 4.6, 0), (-1213.4, -1524.6, 14.8, 4.4, 4.2, 0)]
TRUNK_CLEAR = 0.6     # metres a trunk keeps off any lane edge

# The kerbs of Długa, from Miodowa down the street: the house side with cars at 45 degrees, the blocks'
# side with cars along the kerb; and the cathedral side of the square's street.
KERB_WEST = ((-1221.78, -1619.92), (-1265.79, -1553.38))
KERB_EAST = ((-1217.19, -1616.9), (-1262.05, -1549.07))
KERB_CATHEDRAL = ((-1207.53, -1631.74), (-1191.52, -1653.42))
KERB_SQUARE = ((-1214.0, -1631.9), (-1195.88, -1656.78))
KERB_STOP = ((-1229.9, -1641.94), (-1257.18, -1664.33))
KERB_CORNER = ((-1222.6, -1620.7), (-1237.5, -1632.66))
KERB_SHOPS = ((-1205.35, -1610.03), (-1155.29, -1575.76))
CAR = (1.9, 4.5)      # width, length
# The city's cast-iron lamps stand where the map has its lamps: [x, z, heads].
LAMPS = [(-1265.8, -1675.6, 1), (-1243.7, -1657.3, 2), (-1221.2, -1636.6, 2), (-1206.8, -1629.8, 1), (-1229.7, -1623.7, 1),
         (-1255.2, -1640.8, 1), (-1202.3, -1658.7, 1), (-1279.6, -1660.4, 1), (-1282.9, -1688.9, 1)]
PAINTS = (3, 0, 8, 1, 6, 9, 0, 3, 5, 2, 4, 8, 0, 7, 3, 1, 9, 6)   # models.gd's parked paints, no two alike side by side


def _first(item):
    return (item["p"][0], item["p"][1])


def _at(item, spot, tol=MATCH):
    return math.dist(_first(item), spot) < tol


def _flat(points):
    return [v for p in points for v in p]


def _kerb(kerb, metres, out):
    """A point `metres` along the kerb, `out` metres to its right-hand side seen from its start (negative: left)."""
    (ax, az), (bx, bz) = kerb
    n = math.dist(*kerb)
    dx, dz = (bx - ax) / n, (bz - az) / n
    return (ax + dx * metres - dz * out, az + dz * metres + dx * out), (dx, dz)


def _yaw(dx, dz):
    """The yaw that turns a parked car's front (its local -z) towards (dx, dz)."""
    return math.atan2(-dx, -dz)


def cars():
    """[(x, z, yaw, paint)] in order down each kerb; the gaps are gates, crossings and free bays."""
    rows = []

    def row(kerb, spots, out, turn):
        side = 1.0 if out > 0 else -1.0
        for k in spots:
            (x, z), (dx, dz) = _kerb(kerb, k, out)
            nx, nz = -dz * side, dx * side
            c, s = math.cos(turn), math.sin(turn)
            wob = 0.035 * (((len(rows) * 7) % 5) - 2)
            rows.append((round(x, 2), round(z, 2), round(math.remainder(_yaw(dx * c + nx * s, dz * c + nz * s) + wob, math.tau), 3),
                         PAINTS[len(rows) % len(PAINTS)]))
    # Nose in at 45 degrees under the customs house and the red roofs, 18 of the 21 bays taken.
    row(KERB_WEST, [15.0 + 3.05 * k for k in range(20) if k not in (6, 13)], 2.75, math.radians(48))
    # Every other bay: the lane between the two rows is narrow (parked_thin.py's rule for a pinched row).
    row(KERB_EAST, [38.0 + 11.4 * k for k in range(4)], -1.35, 0.0)
    row(KERB_CATHEDRAL, [12.0 + 3.05 * k for k in range(5)], 2.75, math.radians(48))
    row(KERB_SHOPS, [6.0 + 5.8 * k for k in range(8) if k not in (2, 6)], 1.35, 0.0)
    return rows


def bollards():
    """The black posts behind the kerbs, about every 2.4 m; none where a crossing meets the kerb."""
    posts = []

    def line(kerb, start, stop, out):
        n = int((stop - start) / 2.4)
        for k in range(n + 1):
            (x, z), _d = _kerb(kerb, start + 2.4 * k, out)
            posts.append([round(x, 1), round(z, 1)])
    line(KERB_STOP, 3.0, 17.4, 0.75)
    line(KERB_SQUARE, 8.0, 28.5, -0.75)
    line(KERB_CORNER, 2.0, 6.8, -0.75)
    line(KERB_WEST, 3.0, 12.0, 0.75)
    return posts


def _present(out):
    return any(p.get("k") == "paving" and _at(p, SQUARE) for p in out.get("surfaces", []))


def _drop_own_trees(out):
    own = {(round(x, 2), round(z, 2)) for x, z in out.get(TREES_KEY, [])}
    if not own:
        return
    trees, crowns = out["trees3d"], out["trees3d_crown"]
    keep, scales = [], []
    for i in range(0, len(trees) - 5, 6):
        if (round(trees[i], 2), round(trees[i + 1], 2)) in own:
            continue
        keep.extend(trees[i:i + 6])
        scales.append(crowns[i // 6])
    out["trees3d"], out["trees3d_crown"] = keep, scales


def _plant(out):
    # Appended, never put between: tools/bake_lots.py's tree edits name trees by their place in the list.
    import bake_osm
    trees = out.setdefault("trees3d", [])
    crowns = out.setdefault("trees3d_crown", [])
    if len(crowns) * 6 != len(trees):
        raise ValueError("krasinskich_ground: trees3d and trees3d_crown are out of step")
    _drop_own_trees(out)
    rows = [v for tree in TREES for v in tree]
    out["trees3d"].extend(rows)
    out["trees3d_crown"].extend(bake_osm.crown_scales(rows, out.get("roads", [])))
    out[TREES_KEY] = [[t[0], t[1]] for t in TREES]


def _replaced(items, new):
    """`items` with this pass's rows replaced where they stood (the end on a first run)."""
    first = next((i for i, x in enumerate(items) if x.get("src") == TAG), len(items))
    return ([x for x in items[:first] if x.get("src") != TAG] + new
            + [x for x in items[first:] if x.get("src") != TAG])


def apply(out):
    """Lays this place's ground (its old items out first); returns a one-line summary. A map without
    the place (a test fixture, a bake of another corner) is left as it is."""
    if not _present(out):
        return "the place is not in this map, nothing done"
    done = out.get(STAMP) == VERSION
    _plant(out)
    for surface in out["surfaces"]:
        if surface.get("k") == "paving" and _at(surface, SQUARE):
            surface["tone"] = SETTS
    out["surfaces"] = _replaced(out["surfaces"], [{"k": "paving", "tone": SLABS, "p": _flat(ring), "src": TAG} for ring in PAVEMENTS])
    areas = [a for a in out["areas"] if not (a.get("k") == "grass" and _at(a, BED))]
    out["areas"] = _replaced(areas, [{"k": "grass", "p": _flat(YARD), "src": TAG}])
    marks = [m for m in out["markings"] if not (m.get("k") in ("cycle", "cyclefill") and any(_at(m, c) for c in CYCLE))]
    lines = [line for line in out["lines"] if not (line.get("k") == "wall" and _at(line, WALL))]
    gone = (len(out["markings"]) - len(marks), len(out["lines"]) - len(lines))
    if not done and gone != (len(CYCLE), 1):
        raise ValueError(f"krasinskich_ground: {gone[0]} of {len(CYCLE)} cycle strips and {gone[1]} of 1 wall found")
    out["markings"], out["lines"] = marks, lines
    streets = 0
    for road in out["roads"]:
        if road.get("name") in ("Plac Krasińskich", "Długa", "Miodowa") and any(_at(road, s) for s in STREETS):
            road["tone"] = STREET_TONE
            streets += 1
        elif road.get("k") == "service" and any(_at(road, s) for s in AISLES):
            road["tone"] = SAND
    walks = 0
    for path in out["paths"]:
        if path.get("k") != "foot":
            continue
        for spot, line in WALKS.items():
            if not done and _at(path, spot):
                path["p"] = _flat(line)
                path["krs"] = 1
                break
        q = path["p"]
        if all(BOX[0] <= q[i] <= BOX[2] and BOX[1] <= q[i + 1] <= BOX[3] for i in range(0, len(q) - 1, 2)):
            on_square = _at(path, (-1229.1, -1690.6))
            path["tone"] = SETTS if on_square else SLABS
            walks += 1
    out[STAMP] = VERSION
    return (f"{len(TREES)} trees, {len(PAVEMENTS)} pavements, {streets} streets in setts, {walks} walks in slabs, "
            f"{len(CYCLE)} cycle strips and the plaster wall out")


def _overlap(p, q):
    for poly in (p, q):
        for a, b in zip(poly, poly[1:] + poly[:1]):
            nx, nz = a[1] - b[1], b[0] - a[0]
            pa = [x * nx + z * nz for x, z in p]
            qa = [x * nx + z * nz for x, z in q]
            if max(pa) <= min(qa) or max(qa) <= min(pa):
                return False
    return True


def _corners(car):
    x, z, yaw = car[:3]
    c, s = math.cos(yaw), math.sin(yaw)
    w, h = CAR[0] / 2, CAR[1] / 2
    return [(x + a * c + b * s, z - a * s + b * c) for a, b in ((-w, -h), (w, -h), (w, h), (-w, h))]


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if any(m.get("k") in ("cycle", "cyclefill") and any(_at(m, c) for c in CYCLE) for m in out["markings"]):
        return "a cycle strip is back"
    if any(line.get("k") == "wall" and _at(line, WALL) for line in out["lines"]):
        return "the plaster wall is back"
    import object_audit
    world = object_audit.World(out)
    trees = out["trees3d"]
    have = {(round(trees[i], 2), round(trees[i + 1], 2)) for i in range(0, len(trees) - 5, 6)}
    for tree in TREES:
        spot = (tree[0], tree[1])
        if spot not in have:
            return f"the tree at {spot} is missing"
        if world.in_building(spot, 0.0):
            return f"the tree at {spot} stands in a building"
        gap, _road = world.lane_gap(spot)
        if gap < TRUNK_CLEAR:
            return f"the tree at {spot} is {gap:.1f} m from a lane"
    rings = [_corners(car) for car in cars()]
    for i, ring in enumerate(rings):
        for other in rings[i + 1:]:
            if _overlap(ring, other):
                return f"parked cars overlap at {ring[0]}"
        for corner in ring:
            if world.in_building(corner, 0.0):
                return f"a parked car stands in a building at {corner}"
            gap, _road = world.lane_gap(corner)
            if gap < 0.0:
                return f"a parked car stands {-gap:.2f} m in a lane at {corner}"
    parked = out["parked"]
    spots = {(parked[i], parked[i + 1]) for i in range(0, len(parked) - 3, 4)}
    if any((car[0], car[1]) not in spots for car in cars()):
        return "a parked car of road_objects.json is not on the map (run object_fixes.py)"
    return None


def objects(data):
    """This place's block of road_objects.json `point_fixes`: each lamp's arm reaches over the nearest road."""
    import object_audit
    world = object_audit.World(data)
    lamps = []
    for x, z, heads in LAMPS:
        road = world.lane_gap((x, z))[1]
        line = list(zip(road["p"][::2], road["p"][1::2]))
        best = None
        for a, b in zip(line, line[1:]):
            dx, dz = b[0] - a[0], b[1] - a[1]
            t = max(0.0, min(1.0, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz or 1.0)))
            foot = (a[0] + dx * t, a[1] + dz * t)
            if best is None or math.dist(foot, (x, z)) < math.dist(best, (x, z)):
                best = foot
        yaw = math.atan2(-(best[1] - z), best[0] - x)
        lamps.append([x, z, round(yaw, 2), "double_pendant" if heads == 2 else "single_pendant"])
    import bake_street_details
    beside = "carriageway, parked car, kerb"
    pavement = bake_street_details.Placer(data)   # leaves out the posts a crossing or a signal takes the place of
    return {
        "source": "Plac Krasińskich and Długa (orthophoto 2025, Mapillary 2024-2026); written by "
                  "tools/krasinskich_ground.py --write-objects",
        "lamps": lamps,
        "parked": [list(car) for car in cars()],
        "bollards": [p for p in bollards() if pavement.clear("ball_bollard", *p, skip=tuple(beside.split(", ")))],
        "bollards_beside": beside,
    }


def write_objects():
    with open(MAP, encoding="utf-8") as f:
        data = json.load(f)
    with open(OBJECTS, encoding="utf-8") as f:
        text = f.read()
    whole = json.loads(text)
    whole["point_fixes"][AREA] = objects(data)
    indent = 1 if text.startswith("{\n \"") else 2
    with open(OBJECTS, "w", encoding="utf-8") as f:
        json.dump(whole, f, ensure_ascii=False, indent=indent)
        f.write("\n")
    print(f"krasinskich_ground: {len(cars())} cars, {len(LAMPS)} lamps, {len(whole['point_fixes'][AREA]['bollards'])} posts in road_objects.json")


def main(argv):
    if "--write-objects" in argv:
        write_objects()
        return 0
    path = next((a for a in argv if not a.startswith("--")), MAP)
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if "--check" in argv:
        fault = check(data)
        print("krasinskich_ground: " + (fault or "OK"))
        return 1 if fault else 0
    print("krasinskich_ground: " + apply(data))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
