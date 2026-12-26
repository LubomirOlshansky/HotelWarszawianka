#!/usr/bin/env python3
"""The ground round Stadion Narodowy and the west towers of Most Poniatowskiego, as the real place
has it (F, 2026-12-26: the squares plan, place 6; docs/landmarks/specs/stadium.md, poniatowski.md).

    python3 -I tools/narodowy_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/narodowy_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (GUGiK orthophoto, Google 3D Tiles and Street View 2026; local refs only): the yard west of
the stadium is a go-kart track, dark asphalt with red and white kerbs, not a grey field; the slip
road's loops by the west towers are lawns full of trees; and the banks under the stadium's
promenade are plain mown grass, not the emerald OpenStreetMap paints their building parts; the
promenade itself is grey asphalt.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for
a baked map), every item tagged TAG so a second run first takes out its own:
- the kart track: the plot's asphalt and both kerbs of a lap of our own design in the real plot;
- LAWNS and TREES in the loops and by the east towers, before the last passes' own trees (TREES_KEY);
- the green building parts of the stadium in the lawns' own tone, the promenade in RING_TONE.
- the podium's edge as a low wall, not nets;
- WOODS (F, 2026-12-26: the whole square, not only its houses): the flood-plain wood under and south of
  the bridge, the double rows along Aleja Poniatowskiego and the belt behind the ramp, which the scan
  left half empty: trees and bushes on a fixed jittered grid in the gaps between the scan's crowns,
  clear of every road, path, track, building and the bridge itself;
- CAR_STREETS: the cars that stand along Saska Kępa's side streets (none were on the map), only where
  parked_thin.py's own rules leave a driver his lane (CARS_KEY).
bake_ao.py's `open_terraces` belongs to it: without a fresh ao.bin the promenade stays in the dark
(`--check` samples it).
Standard library only, deterministic. Then run bake_ao.py, bake_lots.py, bake_sectors.py, bake_city.gd.
"""
import json
import math
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "narodowy_ground"
VERSION = 2
TAG = "narodowy"
TREES_KEY = "narodowy_trees"
CARS_KEY = "narodowy_cars"

STADIUM = (1480.5, -605.1)
RING_R = 156.0   # a circle on the promenade, outside the skin

# --- the kart track ---------------------------------------------------------------------------------
PLOT = [1276.7, -764.5, 1314.1, -731.2, 1281.6, -687.1, 1271.8, -673.1, 1238.0, -699.2, 1245.0, -708.0,
        1237.9, -715.5]
ASPHALT = "#4d5156"
PLOT_AT = (1276.7, -764.5)
PLOT_U = (-0.621, 0.784)   # down the plot's long side
PLOT_V = (0.784, 0.621)
# The lap's centre line in the plot's own metres, closed.
LAP = [(7, 7), (34, 7), (55, 9), (55, 20), (40, 19), (37, 27), (54, 32), (54, 40), (30, 40), (23, 31),
       (27, 18), (17, 16), (15, 28), (17, 39), (7, 38)]
TRACK_W = 6.0
KERB_W = 0.8
KERB_DASH = 2.4            # a red block, then a white one as long
KERB_WHITE, KERB_RED = "#eceae4", "#c8322e"

# --- the lawns in the slip road's loops ---------------------------------------------------------------
LAWN_TONE = "#83ae52"
LAWNS = [
    [866.6, -172.0, 874.0, -180.0, 887.6, -181.8, 910.0, -176.4, 917.6, -171.0, 919.4, -160.6, 917.8, -152.0,
     914.0, -150.4, 907.0, -153.8, 895.6, -157.6, 887.0, -161.0, 877.2, -164.8],
    [862.6, -165.6, 873.2, -159.4, 872.4, -147.0, 859.4, -141.6, 851.8, -139.4, 847.4, -132.4, 845.4, -134.6,
     845.2, -140.6, 847.4, -147.6],
    [1410.0, -348.8, 1431.0, -353.8, 1433.4, -343.8, 1429.2, -333.2, 1417.2, -329.4, 1412.6, -326.2, 1402.6, -323.4,
     1398.0, -336.4, 1403.0, -345.4],
    [1441.6, -287.2, 1445.6, -290.2, 1442.0, -277.4, 1434.6, -276.8, 1434.6, -282.6],
]
# The gardens between Saska Kępa's houses and the bank's meadow: OpenStreetMap leaves both blank, and blank
# ground is drawn as grey pavement. Whole blocks, from one street's pavement to the next: houses, drives and
# streets are drawn over them.
YARD_TONE = "#86aa58"
MEADOW_TONE = "#9aab62"
YARDS = [
    [1590.0, -304.0, 1602.0, -220.5, 1675.5, -220.5, 1675.5, -341.0, 1630.0, -324.5, 1591.0, -310.0],
    [1690.5, -346.5, 1735.0, -363.0, 1773.0, -377.0, 1774.0, -285.0, 1690.5, -280.5],
    [1690.5, -265.0, 1774.0, -270.0, 1774.0, -220.5, 1690.5, -220.5],
    [1530.0, -288.0, 1573.0, -303.0, 1587.5, -214.0, 1593.5, -170.0, 1599.0, -122.0, 1558.0, -96.0, 1549.0, -150.0,
     1557.0, -205.0, 1541.0, -240.0],
]
# The strip of lawn along the riverside huts and behind the hall.
YARDS += [
    [1441.0, -160.5, 1444.5, -163.5, 1456.5, -147.0, 1453.0, -144.5],
    [1467.0, -122.0, 1477.0, -115.0, 1488.0, -104.5, 1483.0, -101.5, 1477.5, -103.5],
]
MEADOWS = [
    [1262.0, -229.0, 1283.0, -238.0, 1312.0, -231.0, 1330.0, -190.0, 1346.0, -145.0, 1352.0, -118.0, 1368.0, -92.0,
     1386.0, -62.0, 1380.0, -40.0, 1360.0, -38.0, 1318.0, -66.0, 1296.0, -93.0, 1265.0, -118.0, 1247.0, -138.0,
     1248.0, -156.0, 1236.0, -198.0, 1240.0, -214.0],
]
# [x, z, height, crown radius, crown base, kind (1 = conifer)]
TREES = [
    [877.0, -174.0, 11.5, 3.9, 3.0, 0], [884.5, -177.0, 12.8, 4.3, 3.4, 0], [893.0, -174.5, 13.5, 4.6, 3.6, 0],
    [902.0, -172.0, 12.2, 4.2, 3.2, 0], [909.5, -168.5, 13.8, 4.7, 3.7, 0], [887.5, -168.0, 10.8, 3.7, 2.8, 0],
    [898.0, -164.5, 11.6, 4.0, 3.0, 0], [908.0, -159.5, 12.4, 4.2, 3.3, 0], [913.5, -163.5, 10.2, 3.5, 2.6, 0],
    [863.5, -159.0, 12.0, 4.1, 3.2, 0], [856.0, -150.0, 11.0, 3.8, 2.9, 0], [866.0, -150.5, 12.6, 4.3, 3.4, 0],
    [849.5, -142.0, 9.6, 3.3, 2.5, 0],
    [1408.5, -341.5, 11.8, 4.0, 3.1, 0], [1418.5, -345.5, 12.6, 4.3, 3.4, 0], [1426.0, -340.0, 11.2, 3.8, 2.9, 0],
    [1412.0, -333.5, 10.4, 3.5, 2.7, 0],
]

# --- the woods ------------------------------------------------------------------------------------------
# Drawn over the 3D Tiles top views of 2026-12-26 (the place's own metres).
WOODS = [
    # the bank south of the bridge, from the meadow's edge to Wybrzeże Szczecińskie's service road
    [(1283, -238), (1312, -230), (1352, -224), (1394, -237), (1410, -216), (1412, -192), (1424, -166), (1440, -132),
     (1468, -92), (1494, -46), (1400, -46), (1384, -62), (1366, -92), (1350, -118), (1342, -142), (1320, -176),
     (1298, -206)],
    [(1336, -268), (1354, -266), (1402, -283), (1412, -264), (1400, -242), (1350, -247)],
    # the bank north of the bridge, round the playgrounds, and the spit beyond the creek
    [(1262, -340), (1274, -312), (1298, -292), (1372, -314), (1346, -362), (1318, -385), (1292, -420), (1284, -440),
     (1222, -440), (1240, -400), (1258, -386), (1255, -364)],
    [(1150, -440), (1166, -420), (1182, -400), (1195, -374), (1206, -354), (1222, -371), (1206, -400), (1190, -440)],
    # the wedge between the slip road and the ramp, and by the east towers
    [(1404, -338), (1440, -329), (1502, -346), (1553, -362), (1552, -373), (1520, -379), (1440, -363), (1410, -352)],
    [(1444, -290), (1504, -298), (1500, -262), (1484, -226), (1468, -226), (1450, -252)],
    # the double rows between the ramp and Jakubowska, then the belt behind the slip road
    [(1514, -318), (1560, -329), (1620, -347), (1700, -372), (1766, -394), (1770, -385), (1735, -374), (1680, -355),
     (1600, -327), (1522, -299), (1512, -302)],
    [(1514, -285), (1544, -292), (1552, -262), (1562, -238), (1556, -206), (1552, -152), (1546, -166), (1552, -200),
     (1536, -236), (1522, -264)],
    # Aleja Poniatowskiego's stadium side
    [(1621, -413), (1627, -388), (1680, -405), (1738, -425), (1758, -436), (1752, -443), (1690, -426)],
    # the grove between the stadium's hedges and Siwca's car park
    [(1675, -678), (1702, -652), (1742, -596), (1756, -566), (1684, -560), (1692, -600), (1664, -606), (1670, -640)],
    # south of the riverside hall
    [(1492, -104), (1508, -94), (1528, -62), (1534, -46), (1500, -46), (1482, -84)],
]
GRID = 5.6
WAY_CLEAR = 2.6            # from a road's or a path's middle line, plus half its width
WALL_CLEAR = 3.0
BRIDGE = ((949.0, -132.2), (1410.5, -285.7))
BRIDGE_CLEAR = 21.0
WOOD_BOX = (1130.0, -690.0, 1790.0, -30.0)

# --- the parked cars --------------------------------------------------------------------------------------
# street, the box its cars stand in (x0, z0, x1, z1), the sides (-1 left of the way it is drawn, 1 right)
CAR_STREETS = [
    ("Jakubowska", (1584.0, -384.0, 1770.0, -314.0), (1,)),
    ("Łotewska", (1580.0, -308.0, 1612.0, -96.0), (-1, 1)),
    ("Estońska", (1676.0, -340.0, 1690.0, -222.0), (-1, 1)),
    ("Berezyńska", (1604.0, -220.0, 1772.0, -206.0), (-1,)),
    ("Lipska", (1692.0, -284.0, 1772.0, -266.0), (1,)),
    ("Finlandzka", (1770.0, -374.0, 1792.0, -100.0), (-1, 1)),
]
CAR_STEP = 5.9
CAR_OUT = 1.2              # the car's middle this far outside the kerb: off the lane, on the pavement's edge as they park there
CAR_TAKEN = 0.72           # the share of the places with a car in the afternoon
CAR_COLOURS = 12

# The podium's edge: OpenStreetMap has it as sixteen 6.2 m fences, which the bake read as ball-stop nets.
# Street View 2026 shows a low pale kerb wall.
EDGE_REACH = 200.0
EDGE_H = 0.8   # the most a low_wall may be (object_palette.json low_max)

# The promenade round the bowl is grey asphalt; its stairs and the gates' forecourts stay pale stone.
RING_TONE = "#97989b"

# The stadium's green building parts, as OpenStreetMap colours them.
OSM_GREEN = "#009933"
BANK_TONE = "#9ccb62"   # roofs draw a shade darker than the ground: this one meets the lawns beside it


def _here(out):
    return any(b.get("kind") == "stadium" and math.dist(b["p"][:2], STADIUM) < 320.0 for b in out.get("buildings", []))


def _strip(items):
    return [x for x in items if x.get(TAG) != 1]


def lap_line(step=0.6):
    """The lap as a closed smooth line (Catmull-Rom through LAP), a point about every `step` metres."""
    pts, n = [], len(LAP)
    for i in range(n):
        a, b, c, d = (LAP[(i + k - 1) % n] for k in range(4))
        parts = max(2, int(math.dist(b, c) / step))
        for j in range(parts):
            t = j / parts
            pts.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
                                    + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return pts


def _world(p):
    return (round(PLOT_AT[0] + PLOT_U[0] * p[0] + PLOT_V[0] * p[1], 2),
            round(PLOT_AT[1] + PLOT_U[1] * p[0] + PLOT_V[1] * p[1], 2))


def kerbs():
    """The kerbs' blocks, red and white in turn: [tone, flat ring]. Both edges of the track."""
    line, out = lap_line(), []
    n = len(line)
    normal = []
    for i in range(n):
        a, b = line[i - 1], line[(i + 1) % n]
        size = math.dist(a, b)
        normal.append(((b[1] - a[1]) / size, (a[0] - b[0]) / size))
    for side in (-1.0, 1.0):
        rims = [[(line[i][0] + normal[i][0] * side * r, line[i][1] + normal[i][1] * side * r) for i in range(n)]
                for r in (TRACK_W * 0.5, TRACK_W * 0.5 + KERB_W)]
        start, run, red = 0, 0.0, True
        for i in range(1, n + 1):
            run += math.dist(rims[1][i - 1], rims[1][i % n])
            if run < KERB_DASH and i < n:
                continue
            near = [rims[0][k % n] for k in range(start, i + 1)]
            far = [rims[1][k % n] for k in range(start, i + 1)]
            # A bend's middle points keep the block's curve; the ends are enough on a straight.
            keep = [near[0], near[-1], far[-1], far[0]]
            out.append([KERB_RED if red else KERB_WHITE, [v for p in keep for v in _world(p)]])
            start, run, red = i, 0.0, not red
    return out


def _track():
    items = [{"k": "parking", "p": list(PLOT), "tone": ASPHALT, TAG: 1}]
    return items + [{"k": "granite", "p": ring, "tone": tone, TAG: 1} for tone, ring in kerbs()]


def _green_parts(out):
    for b in out.get("buildings", []):
        if b.get("rc") == OSM_GREEN and math.dist(b["p"][:2], STADIUM) < 260.0:
            yield b


def _lawns():
    return [(p, LAWN_TONE) for p in LAWNS] + [(p, YARD_TONE) for p in YARDS] + [(p, MEADOW_TONE) for p in MEADOWS]


def _old_lawns(out):
    """(area, tone) of OpenStreetMap's own lawns inside the new ones: two lawns at one height flicker, so
    both wear one tone."""
    for a in out["areas"]:
        if a["k"] not in ("grass", "park", "garden") or a.get(TAG) == 1 or len(a["p"]) > 200:
            continue
        mid = (sum(a["p"][0::2]) * 2.0 / len(a["p"]), sum(a["p"][1::2]) * 2.0 / len(a["p"]))
        for p, tone in _lawns()[len(LAWNS):]:
            if _inside(list(zip(p[0::2], p[1::2])), *mid):
                yield a, tone
                break


def _ring(out):
    """The promenade: the plaza all round the bowl."""
    for a in out["areas"]:
        p = a["p"]
        if a["k"] == "plaza" and max(p[0::2]) - min(p[0::2]) > 280.0 and min(p[0::2]) < STADIUM[0] < max(p[0::2]) \
                and min(p[1::2]) < STADIUM[1] < max(p[1::2]):
            yield a


def _edge(out):
    for line in out.get("lines", []):
        if line.get("k") == "fence" and math.dist(line["p"][:2], STADIUM) < EDGE_REACH \
                and (line.get(TAG) == 1 or (line.get("h") == 6.2 and line.get("ty") in ("ball_net", "low_wall"))):
            yield line


def _rand(i, j, k):
    v = math.sin(i * 127.1 + j * 311.7 + k * 74.7) * 43758.5453
    return v - math.floor(v)


def _inside(q, x, z):
    inside, j = False, len(q) - 1
    for i in range(len(q)):
        if (q[i][1] > z) != (q[j][1] > z) and x < (q[j][0] - q[i][0]) * (z - q[i][1]) / (q[j][1] - q[i][1]) + q[i][0]:
            inside = not inside
        j = i
    return inside


def _to_segment(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    size = dx * dx + dz * dz
    t = 0.0 if size == 0.0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / size))
    return math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dz * t)


def _in_box(q, box, grow=0.0):
    return max(q[0::2]) > box[0] - grow and min(q[0::2]) < box[2] + grow \
        and max(q[1::2]) > box[1] - grow and min(q[1::2]) < box[3] + grow


def _pairs(q, closed=False):
    pts = list(zip(q[0::2], q[1::2]))
    return list(zip(pts, pts[1:] + pts[:1] if closed else pts[1:]))


def _ways(out):
    """(a, b, distance to keep) of everything people, cars and trams move along."""
    found = []
    for key, width in (("roads", 6.0), ("paths", 2.0), ("trams", 3.0), ("steps", 2.0)):
        for r in out.get(key, []):
            q = r.get("p", [])
            if len(q) >= 4 and _in_box(q, WOOD_BOX):
                clear = WAY_CLEAR + float(r.get("w", width)) * 0.5 - (0.8 if key == "paths" else 0.0)
                found += [(a, b, clear) for a, b in _pairs(q)]
    return found


def _planted(out, scan):
    """The woods' rows [x, z, height, crown radius, crown base, kind] in the gaps of the scan's own trees."""
    ways = _ways(out)
    walls = [list(zip(b["p"][0::2], b["p"][1::2])) for b in out.get("buildings", []) if _in_box(b["p"], WOOD_BOX)]
    water = [list(zip(a["p"][0::2], a["p"][1::2])) for a in out.get("areas", [])
             if a.get("k") == "water" and _in_box(a["p"], WOOD_BOX)]
    # A wood ends at a car park: a tree on its painted rows takes the bays away (check_lots counts them).
    with open(os.path.join(ROOT, "tools", "lot_candidates.json"), encoding="utf-8") as f:
        walls += [list(zip(lot["p"][0::2], lot["p"][1::2])) for _name, _at, lot in json.load(f) if _in_box(lot["p"], WOOD_BOX)]
    crowns = [(scan[i], scan[i + 1], scan[i + 3]) for i in range(0, len(scan), 6)
              if _in_box(scan[i:i + 2], WOOD_BOX)] + [(r[0], r[1], r[3]) for r in TREES]
    rows = []
    for i in range(int((WOOD_BOX[2] - WOOD_BOX[0]) / GRID) + 1):
        for j in range(int((WOOD_BOX[3] - WOOD_BOX[1]) / GRID) + 1):
            x = round(WOOD_BOX[0] + (i + 0.15 + 0.7 * _rand(i, j, 1)) * GRID, 2)
            z = round(WOOD_BOX[1] + (j + 0.15 + 0.7 * _rand(i, j, 2)) * GRID, 2)
            if not any(_inside(w, x, z) for w in WOODS) or _to_segment((x, z), *BRIDGE) < BRIDGE_CLEAR:
                continue
            free = min((math.hypot(x - c[0], z - c[1]) - c[2] * 0.6 for c in crowns), default=99.0)
            if free <= 1.0:
                continue
            if any(_to_segment((x, z), a, b) < clear for a, b, clear in ways) or any(_inside(w, x, z) for w in water):
                continue
            if any(_inside(w, x, z) or any(_to_segment((x, z), a, b) < WALL_CLEAR for a, b in zip(w, w[1:] + w[:1]))
                   for w in walls):
                continue
            if free > 2.6:
                r = round(min(4.4, 2.3 + 0.5 * free) * (0.85 + 0.3 * _rand(i, j, 3)), 2)
                rows.append([x, z, round(r * 2.4 + 2.2 + 2.5 * _rand(i, j, 4), 2), r, round(r * 0.75, 2), 0])
            elif _rand(i, j, 5) < 0.6:
                r = round(1.3 + 0.9 * _rand(i, j, 3), 2)
                rows.append([x, z, round(2.2 + 1.6 * _rand(i, j, 4), 2), r, 0.4, 0])
            else:
                continue
            crowns.append((x, z, r))
    return rows


# A parcel locker or a lying e-scooter of the street pois stands here (check_pois.py Q4): the place stays empty.
POI_HERE = {(1785.87, -332.75)}


def _car_rows(out, parked):
    """[x, z, yaw, colour] of the cars along CAR_STREETS, a place kept only where parked_thin.py would keep it."""
    import parked_thin as pt
    from deska_ground import _boxes_meet
    lanes = pt.Lanes(out)
    mouths = [(a, b, float(r.get("w", 3.0)) * 0.5, r.get("name", "")) for r in out["roads"] if _in_box(r["p"], (1560, -400, 1800, -80))
              for a, b in _pairs(r["p"])]
    taken = [tuple(parked[i:i + 3]) for i in range(0, len(parked) - 3, 4) if _in_box(parked[i:i + 2], (1560, -400, 1800, -80))]
    rows = []
    for name, box, sides in CAR_STREETS:
        for r in out["roads"]:
            if r.get("name") != name or not _in_box(r["p"], box):
                continue
            half = float(r["w"]) * 0.5
            for a, b in _pairs(r["p"]):
                size = math.dist(a, b)
                if size < CAR_STEP:
                    continue
                ux, uz = (b[0] - a[0]) / size, (b[1] - a[1]) / size
                for side in sides:
                    for k in range(int(size / CAR_STEP)):
                        s = (k + 0.5) * size / int(size / CAR_STEP)
                        x = round(a[0] + ux * s - uz * side * (half + CAR_OUT), 2)
                        z = round(a[1] + uz * s + ux * side * (half + CAR_OUT), 2)
                        seed = (round(x), round(z))
                        yaw = round(math.atan2(-ux, -uz) + (math.pi if _rand(*seed, 7) < 0.2 else 0.0), 3)
                        car = (x, z, yaw)
                        if not (box[0] <= x <= box[2] and box[1] <= z <= box[3]) or _rand(*seed, 6) > CAR_TAKEN:
                            continue
                        # A drive or a side street opens here: its middle line comes within a car's length.
                        if any(other != name and _to_segment((x, z), p, q) < w + 2.6 for p, q, w, other in mouths):
                            continue
                        gaps = pt.lane_gaps(lanes, car)
                        if any(g[0] < 0.25 for g in gaps) or lanes.near_junction(x, z, pt.JUNCTION_R):
                            continue
                        # Beside a lane under parked_thin's FREE_MIN every other place stays empty (its PAIR rule).
                        beside = min((g for g in gaps if g[2] != 0), default=None)
                        tight = beside and beside[0] + float(lanes.edges[lanes.segs[beside[1]][6]]["lw"]) < pt.FREE_MIN
                        if tight and any(math.dist(car[:2], c[:2]) < 7.6 for c in taken):
                            continue
                        if any(math.dist(car[:2], c[:2]) < 8.0 and _boxes_meet(car, c) for c in taken):
                            continue
                        if car[:2] in POI_HERE:
                            continue
                        taken.append(car)
                        rows.append([x, z, yaw, int(_rand(*seed, 8) * CAR_COLOURS)])
    return rows


def ao_check(path):
    """The promenade lies in the open: the buildings' shade (ao.bin's first channel) on a circle round
    the bowl. Before 2026-12-26 the podium's own outline shaded all of it (71 of 255)."""
    with open(path, "rb") as f:
        w, h, x0, z0, px = struct.unpack("<IIfff", f.read(20))
        data = f.read()
    got = []
    for k in range(72):
        i = int((STADIUM[0] + math.cos(k * math.pi / 36) * RING_R - x0) / px)
        j = int((STADIUM[1] + math.sin(k * math.pi / 36) * RING_R - z0) / px)
        if 0 <= i < w and 0 <= j < h:
            got.append(data[(j * w + i) * 2])
    got.sort()
    if got and got[len(got) // 2] < 200:
        return f"the promenade is shaded like the inside of a house ({got[len(got) // 2]} of 255): run tools/bake_ao.py"
    return None


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _here(out):
        return "narodowy_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "narodowy_ground: already in place"
    from legia_ground import _remove_points
    track = _track()
    out["surfaces"] = _strip(out["surfaces"]) + track
    out["areas"] = _strip(out["areas"]) + [{"k": "grass", "p": list(p), "tone": tone, TAG: 1} for p, tone in _lawns()]
    t, crowns = out.get("trees3d", []), out.get("trees3d_crown", [])
    if len(crowns) * 6 != len(t):
        raise ValueError("narodowy_ground: trees3d and trees3d_crown are out of step")
    t, gone = _remove_points(t, 6, out.get(TREES_KEY, []))
    for i in reversed(gone):
        del crowns[i]
    # powstancow_square and deska_ground take their trees out and put them back last on every run: this
    # pass's go before those, or the next run moves everyone's row numbers.
    last = {(round(x, 2), round(z, 2)) for key in ("powstancow_trees", "deska_trees") for x, z in out.get(key, [])}
    at = next((i // 6 for i in range(0, len(t), 6) if (round(t[i], 2), round(t[i + 1], 2)) in last), len(crowns))
    rows = TREES + _planted(out, t)
    out["trees3d"] = t[:at * 6] + [v for row in rows for v in row] + t[at * 6:]
    out["trees3d_crown"] = crowns[:at] + [100] * len(rows) + crowns[at:]
    out[TREES_KEY] = [[r[0], r[1]] for r in rows]
    parked, _gone = _remove_points(out.get("parked", []), 4, out.get(CARS_KEY, []))
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    end = len(parked)   # varso_lot puts its own cars last on every run: these go before them
    while end and any(point_in_poly(parked[end - 4], parked[end - 3], poly) for poly in LOTS.values()):
        end -= 4
    cars = _car_rows(out, parked)
    out["parked"] = parked[:end] + [v for r in cars for v in r] + parked[end:]
    out[CARS_KEY] = [[r[0], r[1]] for r in cars]
    greens = 0
    for b in _green_parts(out):
        b["rc"] = BANK_TONE
        greens += 1
    for a, tone in _old_lawns(out):
        a["tone"] = tone
    for a in _ring(out):
        a["tone"] = RING_TONE
    edges = 0
    for line in _edge(out):
        line["ty"], line["tc"], line["hs"] = "low_wall", "context", EDGE_H
        line["h"], line[TAG] = EDGE_H, 1   # the drawn height; the tag finds the line again
        edges += 1
    out[STAMP] = VERSION
    return (f"narodowy_ground: the kart track ({len(track) - 1} kerb blocks), {len(_lawns())} lawns, "
            f"{len(rows)} trees and bushes, {len(cars)} parked cars, {greens} bank parts in the lawns' tone, {edges} edge walls")


def check(out):
    if not _here(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != len(_track()):
        return "the kart track is missing, doubled or half there"
    if sum(1 for a in out["areas"] if a.get(TAG) == 1) != len(_lawns()):
        return "a lawn, a block's gardens or the meadow is missing or doubled"
    t = out.get("trees3d", [])
    if len(out.get("trees3d_crown", [])) * 6 != len(t):
        return "trees3d and trees3d_crown are out of step"
    trees = {(round(t[i], 2), round(t[i + 1], 2)) for i in range(0, len(t) - 5, 6)}
    planted = out.get(TREES_KEY, [])
    if len(planted) <= len(TREES) or any((round(x, 2), round(z, 2)) not in trees for x, z in planted):
        return "a tree is missing"
    ways = _ways(out)
    for p in planted[len(TREES):]:
        if _to_segment(p, *BRIDGE) < BRIDGE_CLEAR:
            return f"the tree at {p} stands under the bridge"
        if any(_to_segment(p, a, b) < clear - 0.01 for a, b, clear in ways):
            return f"the tree at {p} stands on a road, a track or a path"
    q = out.get("parked", [])
    stands = {(round(q[i], 2), round(q[i + 1], 2)) for i in range(0, len(q) - 3, 4)}
    if not out.get(CARS_KEY) or any((round(x, 2), round(z, 2)) not in stands for x, z in out[CARS_KEY]):
        return "a parked car of Saska Kępa's side streets is missing"
    if any(True for _b in _green_parts(out)):
        return "a bank of the stadium is emerald again"
    if any(a.get("tone") != tone for a, tone in _old_lawns(out)):
        return "an old lawn shows its own tone through a new one"
    if any(a.get("tone") != RING_TONE for a in _ring(out)):
        return "the promenade lost its asphalt"
    if any(line["ty"] != "low_wall" or line["h"] != EDGE_H for line in _edge(out)):
        return "a net stands on the podium's edge again"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        shade = os.path.join(os.path.dirname(path), "ao.bin")
        err = check(out) or (ao_check(shade) if _here(out) and os.path.isfile(shade) else None)
        print("narodowy_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1:]))
