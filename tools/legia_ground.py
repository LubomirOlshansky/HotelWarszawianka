#!/usr/bin/env python3
"""The ground round Stadion Leguminy and Torwar (Łazienkowska), as the real place has it
(F, 2026-12-24: the Legia frame as a reel place; docs/landmarks/specs/legia.md, torwar.md).

    python3 -I tools/legia_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/legia_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (Google 3D Tiles through the game's own camera, Street View 2026; local refs only): the car
parks by both halls stand nearly full, every bay row nose-in; the forecourts of Torwar and Torwar II
are red brick paving, not grey; the Piaseczyński canal runs between closed rows of tall trees; the
land across the Czerniakowski harbour is a rough meadow with trees, which OpenStreetMap leaves blank;
and the terraces beside the stadium's decks are pale steps in lawns, which the bake read as black
railings.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for
a baked map), every item tagged TAG so a second run first takes out its own:
- CARS: a car in most bays of BAY_ROWS (the rows bake_lots.py paints), at the end of `parked`,
  because lots.json names the parked rows it moves by their index (CARS_KEY keeps them);
- PAVING: the two forecourts, red;
- MEADOW: the grass across the harbour;
- TREES: the canal's rows and wood and the meadow's trees, before the last passes' own (TREES_KEY);
- STEPS: the terraces' lines typed `low_wall`, half a metre high.
Standard library only, deterministic. Then run bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "legia_ground"
VERSION = 1
TAG = "legia"
TREES_KEY = "legia_trees"
CARS_KEY = "legia_cars"

HALL_AT = (1268.8, 1316.8)   # the first point of Torwar's outline

# The painted rows: first corner, direction, bays, parallel to the row? (bake_lots.py's frames, lots
# way/23491223, way/436173997, way/436173999, way/1489189975; a bay is 2.5 x 5 m, its depth to the right.)
BAY_ROWS = [
    (1309.315, 1282.874, 0.99639, 0.08487, 19, False),
    (1308.323, 1303.712, 0.99650, 0.08357, 21, False),
    (1307.840, 1294.802, 0.99639, 0.08487, 21, False),
    (1305.792, 1336.652, 0.99681, 0.07981, 22, False),
    (1305.107, 1345.491, 0.99639, 0.08487, 22, False),
    (1304.059, 1247.059, -0.07387, 0.99727, 22, True),
    (1310.520, 1274.081, 0.99675, 0.08051, 14, False),
    (1311.168, 1262.085, 0.99675, 0.08051, 16, False),
    (1348.246, 1261.170, -0.99686, -0.07916, 11, False),
    (1331.437, 1326.657, 0.99681, 0.07981, 12, False),
    (1307.117, 1315.663, 0.99650, 0.08357, 11, True),
    (1306.378, 1324.650, 0.99681, 0.07981, 9, False),
    (1328.641, 1359.549, 0.99639, 0.08487, 6, True),
    (1305.333, 1357.563, 0.99639, 0.08487, 4, True),
    (1149.527, 1248.661, 0.08305, -0.99655, 13, False),
    (1131.318, 1247.499, -0.12050, -0.99271, 14, False),
    (1118.964, 1245.396, -0.12050, -0.99271, 9, False),
    (1161.512, 1249.467, 0.08305, -0.99655, 13, False),
    (1182.665, 1234.069, -0.05580, 0.99844, 6, False),
    (1167.366, 1257.259, 0.99705, 0.07670, 4, False),
    (1181.159, 1259.971, -0.06714, 0.99774, 4, True),
    (1151.799, 1216.398, -0.10611, 0.99435, 13, False),
    (1113.688, 1245.501, -0.12050, -0.99271, 9, False),
    (1156.400, 1335.703, -0.07125, 0.99746, 11, False),
    (1110.442, 1333.144, -0.08196, 0.99664, 9, False),
    (1165.873, 1336.565, -0.07125, 0.99746, 5, True),
    (1119.867, 1334.569, -0.08196, 0.99664, 5, True),
    (1138.919, 1335.804, -0.07148, 0.99744, 5, True),
    (1129.428, 1335.192, -0.07148, 0.99744, 5, True),
    (1094.184, 1356.358, -0.99680, -0.07997, 6, True),
    (1095.391, 1346.914, -0.99680, -0.07997, 6, True),
    (1218.440, 1392.384, -0.99627, -0.08630, 8, False),
    (1187.059, 1389.677, -0.99627, -0.08630, 8, False),
]
BAY = (2.5, 5.0)
EMPTY = 7          # one bay in EMPTY stays free
PAINTS = 10

BRICK = "#b0705c"
PAVING = [
    [1271.3, 1334.5, 1281.5, 1352.0, 1281.2, 1371.2, 1268.4, 1383.3, 1258.3, 1385.3, 1175.0, 1371.3,
     1176.0, 1356.2, 1188.2, 1341.8, 1172.5, 1342.7, 1169.7, 1326.2, 1178.7, 1312.6, 1204.6, 1320.5,
     1226.0, 1338.6],
    [1075.7, 1318.9, 1104.3, 1334.4, 1117.3, 1334.8, 1171.5, 1324.1, 1175.6, 1331.1, 1167.5, 1336.7,
     1135.4, 1343.0, 1098.2, 1357.4, 1063.2, 1345.4, 1043.7, 1360.6, 1027.8, 1375.4],
]
MEADOW_TONE = "#87a457"
MEADOW = [1490, 1055, 1484, 1025, 1505, 1012, 1545, 990, 1571, 1026, 1602, 1060, 1598, 1089, 1616, 1100, 1637, 1122,
          1656, 1132, 1678, 1178, 1715, 1218, 1738, 1238, 1737, 1263, 1696, 1290, 1627, 1330, 1609, 1294, 1559, 1201,
          1540, 1169]

# [x, z, height, crown radius, crown base, kind (1 = conifer)]
TREES = [
    [893.5, 1632.2, 18.2, 5.3, 5.5, 0], [990.9, 1644.2, 17.0, 4.9, 5.1, 0], [997.7, 1644.9, 14.4, 4.2, 4.3, 0],
    [1004.1, 1646.4, 15.4, 4.5, 4.6, 0],
    [1011.4, 1645.8, 18.1, 5.3, 5.4, 0], [1078.6, 1647.1, 16.4, 4.8, 4.9, 0], [1100.2, 1650.7, 16.3, 4.7, 4.9, 0],
    [1146.1, 1650.7, 15.0, 4.4, 4.5, 0],
    [1153.7, 1651.5, 14.9, 4.3, 4.5, 0], [1122.4, 1650.9, 14.8, 4.3, 4.4, 0], [1041.4, 1645.3, 15.8, 4.6, 4.7, 0],
    [1055.6, 1645.7, 16.2, 4.7, 4.8, 0],
    [1016.6, 1644.5, 16.9, 4.9, 5.1, 0], [964.9, 1640.5, 15.4, 4.5, 4.6, 0], [985.2, 1645.0, 13.9, 4.0, 4.2, 0],
    [889.3, 1670.0, 17.0, 4.9, 5.1, 0],
    [896.8, 1670.2, 16.2, 4.7, 4.9, 0], [907.2, 1667.7, 19.1, 5.5, 5.7, 0], [911.3, 1677.3, 18.6, 5.4, 5.6, 0],
    [915.0, 1683.6, 15.4, 4.5, 4.6, 0],
    [950.2, 1662.5, 18.9, 5.5, 5.7, 0], [951.9, 1669.7, 19.3, 5.6, 5.8, 0], [950.4, 1684.5, 15.4, 4.5, 4.6, 0],
    [957.7, 1675.9, 17.5, 5.1, 5.2, 0],
    [972.3, 1667.8, 15.6, 4.5, 4.7, 0], [973.5, 1675.5, 16.3, 4.7, 4.9, 0], [982.3, 1676.4, 17.1, 5.0, 5.1, 0],
    [990.0, 1689.5, 17.2, 5.0, 5.2, 0],
    [1002.7, 1682.7, 16.6, 4.8, 5.0, 0], [1016.4, 1682.8, 17.7, 5.1, 5.3, 0], [1489.5, 1056.1, 14.6, 4.2, 4.4, 0],
    [1486.9, 1071.4, 14.6, 4.2, 4.4, 0],
    [1488.6, 1084.6, 14.4, 4.2, 4.3, 0], [1489.9, 1096.9, 11.6, 3.4, 3.5, 0], [1501.6, 1058.5, 14.2, 4.1, 4.3, 0],
    [1503.0, 1069.5, 14.6, 4.2, 4.4, 0],
    [1501.0, 1084.5, 13.6, 3.9, 4.1, 0], [1501.3, 1097.1, 12.5, 3.6, 3.7, 0], [1502.6, 1109.9, 13.1, 3.8, 3.9, 0],
    [1513.4, 1059.4, 13.5, 3.9, 4.1, 0],
    [1512.5, 1069.6, 11.9, 3.5, 3.6, 0], [1514.0, 1082.6, 13.4, 3.9, 4.0, 0], [1514.6, 1094.5, 14.8, 4.3, 4.4, 0],
    [1515.0, 1109.2, 13.3, 3.9, 4.0, 0],
    [1515.8, 1134.8, 12.8, 3.7, 3.8, 0], [1527.9, 1056.2, 14.1, 4.1, 4.2, 0], [1527.8, 1070.8, 13.5, 3.9, 4.1, 0],
    [1528.6, 1082.8, 13.4, 3.9, 4.0, 0],
    [1527.4, 1095.6, 11.7, 3.4, 3.5, 0], [1524.6, 1105.9, 11.8, 3.4, 3.5, 0], [1528.6, 1121.7, 14.8, 4.3, 4.4, 0],
    [1527.2, 1134.2, 14.1, 4.1, 4.2, 0],
    [1528.9, 1147.3, 11.7, 3.4, 3.5, 0], [1526.8, 1161.7, 14.6, 4.2, 4.4, 0], [1522.0, 1170.0, 12.5, 3.6, 3.7, 0],
    [1538.0, 1069.2, 14.6, 4.2, 4.4, 0],
    [1539.1, 1085.4, 13.0, 3.8, 3.9, 0], [1541.0, 1098.2, 12.8, 3.7, 3.9, 0], [1541.6, 1107.8, 12.5, 3.6, 3.7, 0],
    [1540.5, 1123.3, 11.6, 3.4, 3.5, 0],
    [1539.6, 1134.6, 13.1, 3.8, 3.9, 0], [1538.6, 1162.6, 14.5, 4.2, 4.3, 0], [1552.3, 1084.9, 13.6, 3.9, 4.1, 0],
    [1554.1, 1095.2, 14.0, 4.1, 4.2, 0],
    [1553.6, 1110.4, 13.6, 4.0, 4.1, 0], [1553.5, 1122.5, 14.4, 4.2, 4.3, 0], [1551.8, 1135.2, 12.3, 3.6, 3.7, 0],
    [1551.3, 1147.9, 11.8, 3.4, 3.5, 0],
    [1566.0, 1123.8, 14.8, 4.3, 4.4, 0], [1564.7, 1134.6, 14.1, 4.1, 4.2, 0],
]
# The terraces: x0, x1, z0, z1 of a box that holds the whole line.
STEPS = [(1236.0, 1257.5, 1408.0, 1427.0), (1220.5, 1240.0, 1589.0, 1608.0), (1041.0, 1060.0, 1393.0, 1412.0),
         (1025.9, 1056.0, 1572.3, 1606.0)]
STEP_H = 0.45


def car_rows():
    """[x, z, yaw, paint] of every bay's car, a free bay here and there."""
    rows = []
    number = 0
    for x, z, ux, uz, count, parallel in BAY_ROWS:
        wide, deep = BAY[::-1] if parallel else BAY
        for i in range(count):
            number += 1
            if (number * 5) % (EMPTY * 5 + 1) % EMPTY == 3:
                continue
            along, off = (i + 0.5) * wide, deep * 0.5
            ax, az = (ux, uz) if parallel else (-uz, ux)
            if number % 4 == 1:
                ax, az = -ax, -az
            rows.append([round(x + ux * along - uz * off, 2), round(z + uz * along + ux * off, 2),
                         round(math.atan2(-ax, -az), 3), (number * 7 + number // 5) % PAINTS])
    return rows


def _strip(items):
    return [x for x in items if x.get(TAG) != 1]


def _remove_points(flat_list, stride, keys):
    want = {(round(k[0], 2), round(k[1], 2)) for k in keys}
    out, removed = [], []
    for i in range(0, len(flat_list) - stride + 1, stride):
        row = flat_list[i:i + stride]
        if (round(row[0], 2), round(row[1], 2)) in want:
            removed.append(i // stride)
        else:
            out.extend(row)
    return out, removed


def _here(out):
    return any(math.dist(b["p"][:2], HALL_AT) < 1.0 for b in out.get("buildings", []) if len(b.get("p", [])) > 4)


def _step_lines(out):
    for line in out.get("lines", []):
        p = line.get("p", [])
        if line.get("k") != "fence" or len(p) < 4 or line.get("h"):
            continue
        if any(all(x0 <= p[i] <= x1 and z0 <= p[i + 1] <= z1 for i in range(0, len(p) - 1, 2)) for x0, x1, z0, z1 in STEPS):
            yield line


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _here(out):
        return "legia_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "legia_ground: already in place"
    out["surfaces"] = _strip(out["surfaces"]) + [{"k": "setts", "p": list(p), "tone": BRICK, TAG: 1} for p in PAVING]
    out["areas"] = _strip(out["areas"]) + [{"k": "grass", "p": list(MEADOW), "tone": MEADOW_TONE, TAG: 1}]

    t, crowns = out.get("trees3d", []), out.get("trees3d_crown", [])
    if len(crowns) * 6 != len(t):
        raise ValueError("legia_ground: trees3d and trees3d_crown are out of step")
    t, gone = _remove_points(t, 6, out.get(TREES_KEY, []))
    for i in reversed(gone):
        del crowns[i]
    # deska_ground takes its own trees out and puts them back last: this pass's go before those.
    last = {(round(x, 2), round(z, 2)) for x, z in out.get("deska_trees", [])}
    at = next((i // 6 for i in range(0, len(t), 6) if (round(t[i], 2), round(t[i + 1], 2)) in last), len(crowns))
    out["trees3d"] = t[:at * 6] + [v for row in TREES for v in row] + t[at * 6:]
    out["trees3d_crown"] = crowns[:at] + [100] * len(TREES) + crowns[at:]
    out[TREES_KEY] = [[r[0], r[1]] for r in TREES]

    parked, _gone = _remove_points(out.get("parked", []), 4, out.get(CARS_KEY, []))
    # The bays with a car already keep it: lots.json knows it by its index.
    from deska_ground import _boxes_meet
    taken = [(parked[i], parked[i + 1], parked[i + 2]) for i in range(0, len(parked) - 3, 4)
             if 1050 < parked[i] < 1400 and 1200 < parked[i + 1] < 1410]
    rows = [r for r in car_rows() if all(math.dist(r[:2], c[:2]) > CLEAR and not _boxes_meet(r[:3], c) for c in taken)]
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    at = len(parked)
    while at and any(point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    out["parked"] = parked[:at] + [v for r in rows for v in r] + parked[at:]
    out[CARS_KEY] = [[r[0], r[1]] for r in rows]

    steps = 0
    for line in _step_lines(out):
        line["ty"], line["tc"], line["hs"] = "low_wall", "context", STEP_H
        line.pop("ft", None)
        steps += 1
    out[STAMP] = VERSION
    return (f"legia_ground: {len(rows)} parked cars, {len(TREES)} trees, {len(PAVING)} brick forecourts, "
            f"the meadow, {steps} terrace steps")


# A new car keeps this far from a car that already stands there: bake_lots.py sets the old one straight
# into its bay, up to 1.3 m from where the bake put it.
CLEAR = 3.1


def check(out):
    if not _here(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != len(PAVING):
        return "a brick forecourt is missing or doubled"
    if sum(1 for a in out["areas"] if a.get(TAG) == 1) != 1:
        return "the meadow across the harbour is missing or doubled"
    t, p = out.get("trees3d", []), out.get("parked", [])
    if len(out.get("trees3d_crown", [])) * 6 != len(t):
        return "trees3d and trees3d_crown are out of step"
    trees = {(round(t[i], 2), round(t[i + 1], 2)) for i in range(0, len(t) - 5, 6)}
    if any((round(r[0], 2), round(r[1], 2)) not in trees for r in TREES):
        return "a tree is missing"
    near = [(x, z) for x, z in trees if 1050 < x < 1400 and 1200 < z < 1410]
    cars = [(p[i], p[i + 1], p[i + 2]) for i in range(0, len(p) - 3, 4)
            if 1050 < p[i] < 1400 and 1200 < p[i + 1] < 1410]
    mine = {(round(x, 2), round(z, 2)) for x, z in out.get(CARS_KEY, [])}
    if not mine or not mine <= {(round(x, 2), round(z, 2)) for x, z, _y in cars}:
        return "a parked car is missing"
    from deska_ground import _boxes_meet
    for i, a in enumerate(cars):
        own = (round(a[0], 2), round(a[1], 2)) in mine
        for b in cars[i + 1:]:
            if (own or (round(b[0], 2), round(b[1], 2)) in mine) and math.dist(a[:2], b[:2]) < 5.0 and _boxes_meet(a, b):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
        if own and any(math.dist(tree, a[:2]) < 1.3 for tree in near):
            return f"the parked car at ({a[0]}, {a[1]}) stands in a tree"
    if any(line["ty"] != "low_wall" for line in _step_lines(out)):
        return "a terrace step is a railing again"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("legia_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1:]))
