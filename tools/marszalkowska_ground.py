#!/usr/bin/env python3
"""Ground details from the December 2026 aerials of Plater, Złota and the Eastern Wall.

    python3 -I tools/marszalkowska_ground.py [MAP.json] [--dry|--check]

The survey row numbers match the overhead pairs in refs/pairs. Coordinates are
ground metres, with z increasing south. Parking counts include existing bays.
"""
import json
import math
from collections import Counter
from pathlib import Path
import sys

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))

from bake_lots import (GROUND_POC, Sidewalks, TreePaths, edges, meets_edges,
                       point_in_poly, polygon_hits, read)
from bankowy_ground import flat
from deska_ground import _boxes_meet
from object_audit import Grid, World, seg_d
from parked_thin import Lanes, box_points, lane_gaps
import pkin_ground

MAP = TOOLS.parent / "game/map/centrum.json"
STAMP = "marszalkowska_ground"
VERSION = 1
CARS_KEY = "marszalkowska_cars"
TREES_KEY = "marszalkowska_trees"
BOX = (-1800, 90, -681, 515)

# Name, centreline start, centreline end, planted width. Keep the paved noses and
# the gaps under the crossings. The south island bends slightly near z = 405.
MEDIAN = [
    ("north of Śliska", (-1444.3, 90.4), (-1432.1, 124.8), 4.6),
    ("Śliska south", (-1426.1, 139.7), (-1410.8, 183.4), 4.9),
    ("north of the hotel crossing", (-1404.7, 201.6), (-1393.1, 234.3), 4.7),
    ("Congress Hall", (-1382.9, 262.4), (-1351.5, 350.0), 4.5),
    ("Tarasy north", (-1345.0, 367.5), (-1332.7, 403.7), 5.4),
    ("Tarasy south", (-1332.7, 403.7), (-1316.6, 452.6), 5.4),
]

# Row, location, start, end, maximum occupancy, angle to the row (degrees),
# bay pitch (metres), signed outward offset options in metres. Each offset
# applies to the entire bank. Interrupted frontages are entered separately.
PARKING = [
    ("02", "Złota north, west", (-1786, 444), (-1728, 424), 23, 90, 2.65, (0, 1, -1, 2, -2)),
    ("02", "Złota north, east", (-1725, 423), (-1662, 402), 23, 72, 2.7, (0, 1, -1, 2, -2)),
    ("03", "Złota south, west", (-1785, 460), (-1735, 444), 19, 59, 3.05, (0, -1, 1, -2, 2)),
    ("03", "Złota south, east", (-1732, 443), (-1678, 424), 17, 59, 3.05, (0, -1, 1, -2, 2)),
    ("04", "Widok north", (-811, 348), (-721, 318), 15, 0, 5.7, (0, -1, 1, -2, -3)),
    ("04", "Widok south", (-810, 356), (-749, 335), 10, 0, 5.8, (0, 1, -1, 2, 3)),
    ("08", "Tarasy west bank", (-1477, 338), (-1460, 333), 6, 62, 3.0, (0, -1, -2, 1, 2)),
    ("08", "Tarasy east bank", (-1452, 329), (-1411, 313), 17, 62, 3.0, (0, -1, -2, 1, 2)),
    ("09", "Plater service loop west", (-1404, 268), (-1396, 291), 6, 0, 5.2, (0, 1, -1, 2)),
    ("09", "Plater service loop east", (-1399, 264), (-1391, 288), 6, 0, 5.2, (0, -1, 1, -2)),
    ("09", "Plater service loop wall", (-1409, 278), (-1402, 298), 8, 65, 2.9, (0, 1, 2, 3)),
    ("11", "Palace north road, west", (-1369, 136), (-1339, 125), 9, 90, 2.65, (0, -1, -2, 1)),
    ("11", "Palace north road, east", (-1317, 117), (-1291, 108), 8, 90, 2.65, (0, -1, -2, 1)),
    ("12", "Palace northwest west bank", (-1362, 154), (-1345, 201), 15, 90, 2.65, (0, -1, 1, -2, 2)),
    ("17", "Plater 49 service head", (-1477, 210), (-1464, 215), 6, 65, 2.9, (0, -1, 1, -2)),
    ("17", "Plater 49 west bank", (-1464, 217), (-1447, 269), 14, 90, 2.65, (0, 1, 2, -1, 3)),
    ("21", "Palace south frontage west", (-1190, 387), (-1169, 379), 9, 90, 2.6, (0,)),
    ("21", "Palace south frontage middle", (-1162, 378), (-1142, 371), 9, 90, 2.6, (0,)),
    ("21", "Palace south frontage east", (-1114, 360), (-1082, 348), 14, 90, 2.6, (0,)),
    ("22", "Palace south opposite west", (-1128, 380), (-1103, 370), 10, 90, 2.6, (0,)),
    ("22", "Palace south opposite east", (-1092, 367), (-1077, 361), 6, 90, 2.6, (0,)),
    ("25", "Widok far east north", (-721, 318), (-682, 304), 11, 0, 5.7, (0, -1, -2, -3)),
    ("25", "Widok far east south", (-744, 334), (-683, 313), 14, 64, 3.0, (0, 1, 2, 3)),
    ("26", "Eastern Widok yard wall", (-687, 331), (-692, 349), 5, 90, 2.7, (0, 1, -1, 2)),
    ("26", "Eastern Widok yard south", (-701, 354), (-684, 348), 2, 0, 5.5, (0, -1, 1, -2)),
    ("27", "Aleje north", (-701, 399), (-683, 393), 8, 62, 3.0, (0, -1, -2, 1, -3)),
    ("31", "Złota east, north bank", (-1586, 376), (-1574, 372), 5, 61, 3.05, (0, -1, -2, 1)),
    ("31", "Złota east, south bank", (-1582, 388), (-1557, 379), 9, 61, 3.05, (0, 1, 2, -1)),
    ("32", "Złota east, north kerb", (-1549, 366), (-1500, 349), 8, 0, 5.8, (0, -1, -2, 1)),
    ("33", "Hotel drop-off", (-1436, 165), (-1430, 184), 4, 0, 5.8, (0, 1, -1, 2, 3)),
    ("33", "Hotel drop-off south", (-1433, 192), (-1423, 207), 5, 60, 3.0, (0, 1, -1, 2, 3)),
    ("34", "Palace taxi rank", (-1400, 165), (-1384, 211), 5, 0, 6.0, (0, -1, 1, -2, 2)),
    ("36", "Palace north road ordinary bays", (-1327, 135), (-1303, 128), 9, 90, 2.7, (0, 1, 2, -1)),
    ("37", "Palace north apron west", (-1292, 134), (-1280, 180), 7, 90, 2.8, (0, -1, 1, -2)),
    ("37", "Palace north apron east", (-1229, 114), (-1214, 153), 5, 0, 5.8, (0, 1, -1, 2)),
    ("38", "Northwest wing loading edge", (-1343, 181), (-1333, 208), 3, 0, 5.9, (0, -1, 1, -2)),
    ("39", "Southwest wing north end", (-1275, 356), (-1270, 369), 2, 63, 3.1, (0, -1, 1, -2)),
    ("39", "Southwest wing south end", (-1261, 389), (-1256, 403), 3, 63, 3.1, (0, -1, 1, -2)),
    ("40", "South entrance, west wall", (-1214, 337), (-1203, 333), 2, 90, 2.8, (0, -1, 1, 2)),
    ("40", "South entrance, east wall", (-1168, 320), (-1157, 316), 2, 90, 2.8, (0, -1, 1, 2)),
    ("43", "Chmielna rear side lane", (-1681, 505), (-1677, 513), 4, 90, 2.7, (0, 1, -1, 2)),
    ("43", "Chmielna rear court", (-1666, 505), (-1646, 507), 7, 90, 2.7, (0, 1, -1, 2)),
    ("46", "Eastern Wall lower court", (-798, 190), (-779, 200), 3, 90, 2.7, (0, -1, 1, -2)),
    ("47", "Eastern Wall wall bays", (-735, 161), (-722, 153), 5, 90, 2.7, (0, -1, 1, 2)),
    ("47", "Eastern Wall island bays", (-726, 173), (-715, 169), 4, 90, 2.7, (0, -1, 1, 2)),
    ("47", "Eastern Wall far court", (-697, 172), (-688, 166), 2, 90, 2.7, (0, -1, 1, 2)),
    ("48", "South of pedestrian Złota, west", (-747, 269), (-740, 279), 3, 90, 2.7, (0, 1, -1, 2)),
    ("48", "South of pedestrian Złota, east", (-716, 253), (-702, 242), 3, 90, 2.7, (0, -1, 1, 2)),
    ("49", "Zgoda northern recess", (-741, 108), (-726, 114), 7, 61, 3.0, (0, -1, 1, -2, 2)),
    ("49", "Zgoda southern kerb", (-717, 121), (-684, 136), 5, 0, 5.8, (0, 1, -1, 2, -2)),
]

# Row, start, end, count, pitch, height and crown radius. Lateral variations
# follow the bed where present. Existing trees remain in the gaps.
TREES = [
    ("05", (-958, 377), (-947, 414), 6, 7.0, 12.8, 4.8),
    ("05", (-949, 428), (-891, 427), 10, 6.2, 13.4, 5.1),
    ("05", (-942, 434), (-907, 435), 4, 8.5, 11.8, 4.4),
    ("07", (-1387, 159), (-1364, 224), 10, 7.1, 14.5, 2.6),
    ("07", (-1381, 169), (-1363, 218), 7, 7.3, 14.0, 4.0),
    ("07", (-1318, 357), (-1296, 419), 9, 7.1, 15.0, 2.6),
    ("07", (-1313, 360), (-1293, 416), 7, 7.1, 13.2, 4.0),
    ("19", (-1079, 296), (-1066, 337), 6, 7.2, 14.0, 4.6),
    ("19", (-1071, 306), (-1058, 339), 5, 7.0, 13.8, 4.5),
    ("28", (-725, 397), (-685, 388), 7, 6.4, 11.8, 4.2),
    ("30", (-924, 175), (-889, 274), 13, 8.0, 5.8, 1.55),
    ("30", (-872, 309), (-858, 352), 6, 8.2, 5.6, 1.55),
    ("44", (-1773, 348), (-1765, 368), 3, 7.1, 12.4, 4.6),
    ("44", (-1744, 358), (-1704, 344), 6, 7.6, 13.0, 4.8),
    ("44", (-1730, 373), (-1707, 365), 4, 7.0, 12.7, 4.5),
    ("45", (-1651, 442), (-1644, 467), 4, 7.6, 13.8, 5.1),
    ("45", (-1677, 421), (-1654, 414), 2, 9.5, 13.0, 4.9),
    ("46", (-808, 147), (-793, 178), 5, 7.5, 13.0, 4.7),
    ("48", (-749, 256), (-732, 286), 5, 7.0, 14.0, 5.4),
    ("48", (-718, 255), (-700, 246), 3, 8.2, 14.8, 5.6),
]

# Row, start, end, width, surface type and tone. Patio colour strips sit
# inside the wider stone fields. Rondo's service loop has planting only.
RIBBONS = [
    ("05", (-952, 430), (-898, 429), 5.0, "garden", "#536043"),
    ("06", (-1396, 159), (-1373, 228), 9.5, "granite", "#c5c0b5"),
    ("06", (-1367, 256), (-1338, 338), 10.5, "granite", "#c7c2b8"),
    ("06", (-1330, 354), (-1308, 419), 9.5, "granite", "#c5c0b5"),
    ("07", (-1387, 159), (-1363, 223), 4.8, "garden", "#606747"),
    ("07", (-1317, 355), (-1295, 419), 5.0, "garden", "#585f41"),
    ("09", (-1402.2, 263.9), (-1393.1, 290.3), 3.0, "granite", "#aaa69e"),
    ("09", (-1402.2, 264.4), (-1393.0, 289.8), 1.0, "granite", "#b8b4aa"),
    ("13", (-1369, 158), (-1351, 206), 3.4, "garden", "#565d3e"),
    ("13", (-1301, 360), (-1282, 414), 3.0, "garden", "#575c3d"),
    ("19", (-1077, 309), (-1067, 336), 5.3, "garden", "#596247"),
    ("26", (-705, 333), (-696, 355), 2.4, "concrete", "#96948e"),
    ("28", (-718, 393), (-685, 383), 3.0, "garden", "#525d40"),
    ("29", (-896, 144), (-870, 219), 9.8, "granite", "#c4c2bd"),
    ("29", (-870, 219), (-841, 268), 10.6, "granite", "#bdbdb8"),
    ("29", (-841, 268), (-824, 302), 10.6, "granite", "#c4c2bd"),
    ("37", (-1291, 136), (-1279, 172), 6.4, "concrete", "#a4a19d"),
    ("37", (-1230, 113), (-1215, 152), 5.5, "concrete", "#a9a6a1"),
    ("37", (-1292, 138), (-1282, 166), 2.9, "setts", "#a18278"),
    ("38", (-1343, 182), (-1334, 207), 2.8, "setts", "#a7887e"),
    ("44", (-1743, 358), (-1705, 345), 5.2, "garden", "#566345"),
    ("45", (-1650, 446), (-1643, 467), 6.5, "garden", "#596549"),
    ("46", (-808, 146), (-797, 180), 5.8, "setts", "#9a7566"),
    ("46", (-809, 183), (-786, 191), 9.5, "parking", "#626262"),
    ("47", (-737, 162), (-719, 155), 8.4, "parking", "#666563"),
    ("47", (-734, 172), (-719, 168), 4.0, "garden", "#5e6649"),
    ("47", (-701, 171), (-686, 166), 5.6, "parking", "#6b6966"),
    ("48", (-752, 260), (-738, 283), 4.0, "garden", "#576246"),
]

# Row, centreline start and end, hedge height (metres).
SHRUBS = [
    ("05", (-952, 430), (-898, 429), 1.20),
    ("13", (-1369, 158), (-1351, 206), 1.08),
    ("13", (-1301, 360), (-1282, 414), 1.05),
    ("19", (-1077, 311), (-1069, 330), 0.92),
    ("20", (-701, 469), (-693, 496), 0.90),
    ("28", (-718, 393), (-685, 383), 0.86),
    ("44", (-1740, 364), (-1728, 360), 1.0),
    ("45", (-1651, 449), (-1649, 462), 1.05),
    ("48", (-752, 260), (-740, 278), 1.05),
]

# The Palace's north court: worn grey slabs, not a cream floor (event tents stand on it at times).
NORTH_COURT = [
    (-1238.2, 116.8), (-1233.1, 130.7), (-1231.9, 133.9), (-1226.3, 149.0), (-1270.8, 165.1),
    (-1272.1, 161.4), (-1274.7, 162.3), (-1277.4, 155.1), (-1274.8, 154.2), (-1282.6, 133.0),
    (-1276.4, 130.8), (-1260.4, 124.9), (-1244.4, 119.1),
]

# The north obelisk's round terrace (the south one is on the map): the walk round it and the
# hedge that frames the lawn behind it.
TERRACE_WALK = [
    (-1152.0, 36.7), (-1155.1, 28.3), (-1157.0, 25.6), (-1159.5, 23.5), (-1162.6, 22.3),
    (-1165.9, 22.1), (-1169.1, 22.9), (-1171.8, 24.4), (-1173.9, 26.7), (-1175.3, 29.5),
    (-1175.8, 32.5), (-1175.5, 35.6), (-1172.4, 44.0),
]
TERRACE_HEDGES = [
    [(-1170.3, 46.9), (-1166.4, 56.7), (-1162.9, 58.2), (-1147.6, 53.1), (-1151.6, 41.3)],
]

# Accessible spaces: row, two points along the kerb-side edge, bay count.
BLUE_BAYS = [
    ("36", (-1344, 142.6), (-1330, 137.5), 4),
    ("40", (-1208, 340), (-1201.2, 337.5), 2),
    ("40", (-1176.6, 328), (-1169.8, 325.5), 2),
]

# Row, model from street_details, start and end, count and pitch. The Tarasy
# terrace starts beyond the umbrellas already built into the landmark.
FURNITURE = [
    ("34", "planter", (-1400.8, 160.8), (-1382.0, 212.6), 18, 2.8),
    ("35", "planter", (-1366.4, 260.0), (-1339.8, 336.0), 29, 2.8),
    ("55", "ball_bollard", (-1383.1, 319.6), (-1364.1, 359.6), 24, 1.82),
    ("55", "ball_bollard", (-1310.6, 421.8), (-1292.6, 427.8), 11, 1.8),
    ("58", "cafe", (-1410.5, 473.0), (-1394.0, 470.0), 5, 3.55),
    ("58", "cafe", (-1394, 472.4), (-1377.5, 467.0), 5, 3.55),
    ("58", "cafe", (-1394, 477.4), (-1378, 472.0), 5, 3.55),
    ("58", "planter", (-1397.5, 481.2), (-1377.2, 474.1), 7, 3.3),
    ("59", "ball_bollard", (-1203.5, 368.1), (-1193.6, 364.4), 6, 1.85),
    ("59", "ball_bollard", (-1163.7, 351.4), (-1153.6, 347.6), 6, 1.85),
]

# The mapped trunk at the centre of the little service loop already has a
# workable planting spot. Use it for the mature canopy in the overhead.
LOOP_TREE = (-719.3, 456.2)
LOOP_CROWN = [15.5, 6.1, 4.5]

PAINT = (3, 9, 6, 0, 2, 4, 1, 3, 5, 9, 6, 0, 2, 3)
JITTER = (0.00, 0.12, -0.07, 0.18, -0.10, 0.03, -0.12, 0.07)


def point(p):
    return tuple(round(x, 2) for x in p)


def here(p, inset=0):
    x, z = p
    return BOX[0] + inset <= x <= BOX[2] - inset and BOX[1] + inset <= z <= BOX[3] - inset


def rows(seq, stride):
    return [seq[i:i + stride] for i in range(0, len(seq), stride)]


def frame(a, b):
    length = math.dist(a, b)
    return (b[0] - a[0]) / length, (b[1] - a[1]) / length, length


def at(a, ux, uz, along, across=0):
    return point((a[0] + ux * along - uz * across, a[1] + uz * along + ux * across))


def strip(a, b, width, end_width=None):
    ux, uz, length = frame(a, b)
    w0, w1 = width * 0.5, (width if end_width is None else end_width) * 0.5
    return [at(a, ux, uz, s, t) for s, t in ((0, -w0), (length, -w1), (length, w1), (0, w0))]


def surface(row, kind, tone, ring, **extra):
    return {"k": kind, "p": flat(ring), "tone": tone, STAMP: row, **extra}


def bed_distance(p, ring):
    return 0 if point_in_poly(*p, ring) else min(seg_d(p, a, b)[0] for a, b in edges(ring))


def terrace():
    """The north obelisk's floor and the lawn's hedge. No wall round it: F had the walls taken out of
    this semicircle on 2026-11-17, and tools/defilad_obelisk.py --check keeps them out."""
    lines = [{"k": "hedge", "p": flat(h), "ty": "hedge_low", "tc": "default", "sc": "S", "hs": 1.1, STAMP: "61"}
             for h in TERRACE_HEDGES]
    return surface("61", "granite", "#b4ada0", TERRACE_WALK), lines


def present(data):
    # Both fixed end anchors must be present. Small-box test bakes can touch
    # the Palace without including this corridor.
    anchors = ((-1432.1, 124.8), (-1316.6, 452.6))
    return all(any(point_in_poly(*p, rows(i["p"], 2)) for i in data.get("islands", []))
               for p in anchors)


def build_surfaces():
    result = []
    for i, (_, a, b, width) in enumerate(MEDIAN):
        ux, uz, length = frame(a, b)
        # Chamfer the ends within the island's original granite kerb.
        ring = [at(a, ux, uz, s, t * width) for s, t in
                ((0, -.31), (1.2, -.5), (length - 1.2, -.5), (length, -.31),
                 (length, .31), (length - 1.2, .5), (1.2, .5), (0, .31))]
        if i in (4, 5):
            ring = strip(a, b, width, 5.8 if i == 4 else 5.4)
            if i == 5:
                # Match the preceding strip's end across the bend with a
                # shared edge, so the longest island reads as a single bed.
                prev = rows(result[-1]["p"], 2)
                ring[0], ring[3] = prev[1], prev[2]
        ring = [(x, max(BOX[1], z)) for x, z in ring]
        result.append(surface("01", "garden", "#53583b", ring, raised_island=1))

    for row, a, b, width, kind, tone in RIBBONS:
        ring = strip(a, b, width)
        if all(here(p) for p in ring):
            extra = {"raised_island": 1} if row == "09" and width == 1.0 else {}
            result.append(surface(row, kind, tone, ring, **extra))
        if row not in ("06", "29"):
            continue
        ux, uz, length = frame(a, b)
        pitch = 8 if row == "29" else 12
        for n in range(1, int(length // pitch) + 1):
            s = n * pitch
            if s + 1.2 >= length:
                continue
            if row == "29":
                p, q = at(a, ux, uz, s - .42), at(a, ux, uz, s + .42)
                result.append(surface(row, "setts", "#9b9994", strip(p, q, width - 0.6)))
            else:
                for side in (-1, 1):
                    p = at(a, ux, uz, s - .7, side * 2.8)
                    q = at(a, ux, uz, s + .7, side * 2.8)
                    result.append(surface(row, "setts", "#a8a39a", strip(p, q, 1.4)))
        if row == "06":
            p = at(a, ux, uz, .35, -3.8)
            q = at(a, ux, uz, length - .35, -3.8)
            result.append(surface(row, "setts", "#b7aa8f", strip(p, q, .28)))
    result.append(terrace()[0])
    result.insert(0, surface("62", "concrete", "#aaa69d", NORTH_COURT))
    return result


def accessible_bays(site):
    surfaces, markings = [], []
    for row, a, b, count in BLUE_BAYS:
        ux, uz, length = frame(a, b)
        for i in range(count):
            lo, hi = i * length / count, (i + 1) * length / count
            ring = [at(a, ux, uz, s, t) for s, t in
                    ((lo, 0), (hi, 0), (hi, 4.8), (lo, 4.8))]
            if any(site.lanes.in_any(p) or site.polygon_at(site.buildings, p, .15)
                   for p in ring + [at(a, ux, uz, (lo + hi) * .5, 2.4)]):
                continue
            surfaces.append(surface(row, "setts", "#408dc0", ring))
            for line in (ring + ring[:1], [ring[0], ring[2]], [ring[1], ring[3]]):
                markings.append({"k": "parking_bay", "p": flat(line), STAMP: row})
    return surfaces, markings


def widok_yard(data):
    """Replace the western part of the one construction outline spanning the boundary."""
    def clip(ring, west):
        cropped = []
        for a, b in edges(ring):
            inside = (a[0] < BOX[2]) == west
            if inside:
                cropped.append(a)
            if inside != ((b[0] < BOX[2]) == west):
                t = (BOX[2] - a[0]) / (b[0] - a[0])
                cropped.append(point((BOX[2], a[1] + t * (b[1] - a[1]))))
        return cropped

    for s in data["surfaces"]:
        if s["k"] != "construction":
            continue
        ring = rows(s["p"], 2)
        if point_in_poly(-702, 339, ring):
            west, east = clip(ring, True), clip(ring, False)
            if len(west) >= 3 and len(east) >= 3:
                return s, flat(east), surface("26", "parking", "#5c5d5e", west)
    return None


class Site:
    def __init__(self, data, map_dir, surfaces):
        self.lanes = Lanes(data, map_dir)
        self.world = World(data)
        self.paths = TreePaths(data, read(GROUND_POC).get("walks", []) if GROUND_POC.exists() else [])
        self.sidewalks = Sidewalks(data)
        self.buildings = Grid(pad=4)
        self.blockers = Grid(pad=5)
        self.gardens = Grid(pad=5)
        for b in data["buildings"]:
            if not b.get("br") and b.get("mh", 0) < 2.3:
                ring = rows(b["p"], 2)
                self.buildings.add(ring, edges(ring))
        for key, default in (("paths", 2), ("trams", 3.6), ("rails", 3.6), ("steps", 2), ("lines", 0.8)):
            for obj in data.get(key, []):
                if obj.get("dk", -1) >= 0 or obj.get("tn", -1) >= 0:
                    continue
                if key == "paths" and obj["k"] not in ("zebra", "cyclecross", "cycle"):
                    continue
                if obj.get(STAMP):
                    continue
                width = max(obj.get("w", default), default) if key != "paths" else max(2, obj["w"])
                line = rows(obj["p"], 2)
                for a, b in zip(line, line[1:]):
                    self.blockers.add([a, b], width * .5)
        for s in surfaces:
            if s["k"] == "garden":
                ring = rows(s["p"], 2)
                self.gardens.add(ring, edges(ring))
        self.trees = {tuple(t[:2]) for t in rows(data.get("trees3d", []), 6) if here(t[:2], -8)}
        self.trees.update(tuple(t[:2]) for t in pkin_ground.TREES if here(t[:2], -8))
        self.cars = {tuple(t) for t in rows(data.get("parked", []), 4) if here(t[:2], -8)}
        self.cars.update(tuple(t) for t in pkin_ground.car_rows() if here(t[:2], -8))
        self.fixed_cars = sorted(self.cars)

    def polygon_at(self, grid, p, clearance):
        return any(bed_distance(p, ring) < clearance for ring, _ in grid.near(p))

    def car_ok(self, car, other_cars):
        p = tuple(car[:2])
        box = box_points(*car[:3])[:4]
        perimeter = edges(box)
        if not all(here(q) for q in box):
            return "boundary"
        if min((g[0] for g in lane_gaps(self.lanes, car[:3])), default=10) < 1.06:
            return "lane"
        if any(polygon_hits(box, perimeter, ring, boundary, .12)
               for grid in (self.buildings, self.gardens) for ring, boundary in grid.near(p)):
            return "building or bed"
        if self.world.in_water(p) or self.world.on_island(p) or self.world.under_deck(p):
            return "water, island or deck"
        if any(meets_edges(perimeter, [tuple(seg)], radius + .18) or point_in_poly(*seg[0], box)
               for seg, radius in self.blockers.near(p)):
            return "crossing, cycle, track or barrier"
        if any(math.dist(tree, p) < 3.0 and bed_distance(tree, box) < .43 for tree in self.trees):
            return "tree"
        if any(math.dist(c[:2], p) < 4.7 and
               (math.dist(c[:2], p) < 2.2 or _boxes_meet(car[:3], c[:3])) for c in other_cars):
            return "car"
        return None

    def tree_ok(self, p):
        return (here(p) and not self.lanes.in_any(p) and not self.world.on_road(p)
                and not self.world.in_water(p) and not self.world.under_deck(p)
                and not self.paths.offender(p)
                and not self.polygon_at(self.buildings, p, .42)
                and not any(seg_d(p, *seg)[0] < radius + .3 for seg, radius in self.blockers.near(p))
                and not any(math.dist(p, c[:2]) < 3.0 and
                            bed_distance(p, box_points(*c[:3])[:4]) < .43 for c in self.cars)
                and all(math.dist(p, t) >= 3.1 for t in self.trees)
                and all(m[0] >= 2.0 for m in self.sidewalks.matches(p)))

    def hedge_ok(self, p):
        return (here(p, .45) and not self.world.on_road(p) and not self.world.in_water(p)
                and not self.lanes.in_any(p) and not self.paths.offender(p)
                and not self.polygon_at(self.buildings, p, .8)
                and not any(seg_d(p, *seg)[0] < radius + .65 for seg, radius in self.blockers.near(p))
                and not any(math.dist(p, c[:2]) < 3.2 and
                            bed_distance(p, box_points(*c[:3])[:4]) < .75 for c in self.cars))


def add_trees(site):
    result = []
    median_trees = [("01", a, b, 0, 7.4, 10.7, 3.25) for _, a, b, _ in MEDIAN]
    for row, a, b, count, pitch, height, crown in median_trees + TREES:
        ux, uz, length = frame(a, b)
        n = min(count or math.ceil(length / pitch), max(1, math.ceil(length / pitch)))
        for i in range(n):
            s = (i + 0.5) * length / n + JITTER[i % 8] * (1 if row in ("01", "30") else 7)
            p = at(a, ux, uz, s)
            if any(math.dist(p, t) < (4.3 if row == "01" else min(5.5, pitch * .72))
                   for t in site.trees):
                continue
            if row == "01":
                offsets = (0, .7, -.7)
            else:
                first = JITTER[(i + int(row)) % 8] * 9
                offsets = (first, 0, .9, -.9, 1.8, -1.8, 2.7, -2.7, 3.6, -3.6)
            for shift in offsets:
                p = at(a, ux, uz, s, shift)
                if site.tree_ok(p):
                    h = round(height + JITTER[(i + 3) % 8] * 5, 1)
                    r = round(crown + JITTER[i % 8] * 1.5, 1)
                    # The six values are x, z, height, crown radius, crown
                    # base and scan shape. A clipped tree needs room below.
                    base = min(h - 1.5, 2.5) if row == "30" else round(h * .32, 1)
                    result.append((row, [*p, h, r, base, 0]))
                    site.trees.add(p)
                    break
    return result


# Hedge runs left out, (row, a point on the run). PT-47: a car that drifts off the median's bed south of the
# Congress Hall caught this 5 m piece's end and had to be turned out (check_stuck_spots.gd, 2026-12-27).
NO_HEDGE = [("01", (-1362.1, 322.8))]


def add_hedges(site):
    result = []
    table = [("01", a, b, 1.22) for _, a, b, _ in MEDIAN] + SHRUBS
    for row, a, b, height in table:
        offsets = (-.84, .84) if row == "01" else (0,)
        ux, uz, length = frame(a, b)
        for shift in offsets:
            run = []
            n = math.ceil(length)
            for i in range(n + 1):
                p = at(a, ux, uz, i * length / n, shift)
                clear = site.hedge_ok(p)
                if clear:
                    run.append(p)
                if i == n or not clear:
                    if len(run) >= 4 and not any(r == row and seg_d(q, run[0], run[-1])[0] < 0.3 for r, q in NO_HEDGE):
                        points = [run[0], run[-1]]
                        result.append({"k": "hedge", "p": flat(points), "ty": "hedge_low",
                                       "tc": "context", "sc": "S", "hs": height, STAMP: row})
                    run = []
    return result


def parking_bank(site, row, a, b, cap, angle, pitch, offsets):
    ux, uz, length = frame(a, b)
    heading = math.atan2(ux, uz) + math.radians(angle)
    n = min(cap, max(1, int(length / pitch) + 1))
    # Adjacent regular slots are occasionally left empty, with varied phase.
    vacant = (int(row) * 3 + round(length)) % 8
    best = ([], 0, 0)
    for offset in offsets:
        origin = at(a, ux, uz, 0, offset)
        end = at(b, ux, uz, 0, offset)
        nearby = [c for c in site.fixed_cars if seg_d(c[:2], origin, end)[0] <= 2.25]
        remaining = min(cap - len(nearby), n - n // 8 - len(nearby))
        picked = []
        for i in range(n):
            if len(picked) >= remaining:
                break
            if i % 8 == vacant and n >= 8:
                continue
            s = (length - (n - 1) * pitch) * .5 + i * pitch + JITTER[i % 8]
            p = at(a, ux, uz, s, offset)
            yaw = heading + (math.pi if (i + int(row)) % 5 == 0 else 0)
            car = [*p, round(math.remainder(yaw, math.tau), 4), PAINT[(int(row) + i * 3) % len(PAINT)]]
            if site.car_ok(car, site.cars | {tuple(c) for c in picked}) is None:
                picked.append(car)
        if len(picked) + len(nearby) > len(best[0]) + best[2]:
            best = picked, offset, len(nearby)
    return best


def on_open_terrace(x, z):
    """Whether (x, z) is on a café row of FURNITURE (its line, and the 1.6 m a set may step aside)."""
    for _row, kind, a, b, _n, _pitch in FURNITURE:
        if kind != "cafe":
            continue
        ux, uz, length = frame(a, b)
        along, aside = (x - a[0]) * ux + (z - a[1]) * uz, (z - a[1]) * ux - (x - a[0]) * uz
        if -0.2 <= along <= length + 0.2 and abs(aside) <= 1.8:
            return True
    return False


def add_street_details(placer, sector_limit):
    """Add the photographed small props to the city's existing furniture list."""
    if placer.data.get(STAMP) != VERSION:
        return {}
    counts = Counter()
    paths = TreePaths(placer.data, [])
    for row, kind, a, b, n, pitch in FURNITURE:
        ux, uz, length = frame(a, b)
        n = min(n, int(length / pitch) + 1)
        for i in range(n):
            s = (length - (n - 1) * pitch) * .5 + i * pitch
            for offset in (0, -.8, .8, -1.6, 1.6):
                p = tuple(round(v, 1) for v in at(a, ux, uz, s, offset))
                if not here(p, 1.5) or paths.offender(p) or not placer.clear(kind, *p, sector_limit=sector_limit):
                    continue
                if row == "59" and placer.solids.blocked(*p, .52):
                    continue
                if kind == "planter":
                    colour = "#586949" if i % 2 == 0 else "long"
                elif kind == "cafe":
                    colour = "#eee7d5" if i % 3 != 1 else "open"
                elif row == "59":
                    colour = "granite" if i not in (0, n - 1) else "hemisphere"
                else:
                    colour = ""
                placer.add(kind, *p, (-uz, ux), colour)
                counts[row, kind] += 1
                break
    return dict(counts)


def layout(data, map_dir):
    surfaces = build_surfaces()
    site = Site(data, map_dir, surfaces)
    bays, markings = accessible_bays(site)
    surfaces.extend(bays)
    yard = widok_yard(data)
    if yard:
        surfaces.append(yard[2])
    trees = add_trees(site)
    for row, tree in trees:
        if row == "30":
            x, z = tree[:2]
            grate = strip((x, z - .72), (x, z + .72), 1.44)
            surfaces.append(surface(row, "setts", "#67675f", grate))
    hedges = add_hedges(site) + terrace()[1]
    cars = []
    report = []
    for row, name, a, b, cap, angle, pitch, offsets in PARKING:
        picked, shift, existing = parking_bank(site, row, a, b, cap, angle, pitch, offsets)
        cars.extend((row, c) for c in picked)
        site.cars.update(map(tuple, picked))
        report.append((row, name, len(picked), shift, existing))
    return surfaces, hedges, trees, cars, report, markings, yard


def tree_insert(data):
    # Powstańców reinserts its row immediately before DESKA whenever it runs.
    # Inserting ahead of both lets each pass keep the same ordering.
    later = {tuple(p) for key in ("powstancow_trees", "deska_trees") for p in data.get(key, [])}
    t = data.get("trees3d", [])
    return next((i for i in range(0, len(t), 6) if tuple(t[i:i + 2]) in later), len(t))


def apply(data, map_dir=None):
    if not present(data):
        return f"{STAMP}: the place is not in this map"
    if data.get(STAMP) == VERSION:
        return f"{STAMP}: already in place"
    surfaces, hedges, trees, cars, _, markings, yard = layout(data, map_dir)
    if yard:
        yard[0]["p"] = yard[1]
    data["surfaces"].extend(surfaces)
    data["lines"].extend(hedges)
    # road_layers rebuilds the wheel tracks after all the paint.
    marks = data["markings"]
    paint_at = next((i for i, mark in enumerate(marks) if mark["k"] == "track"), len(marks))
    marks[paint_at:paint_at] = markings

    # Preserve the parallel crown list, and insert ahead of DESKA on a map
    # where its trees have already been laid. Varso keeps its car rows last.
    t = data["trees3d"]
    for i in range(0, len(t), 6):
        if tuple(t[i:i + 2]) == LOOP_TREE:
            t[i + 2:i + 5] = LOOP_CROWN
            data["trees3d_crown"][i // 6] = 100
            break
    at = tree_insert(data)
    data["trees3d"][at:at] = flat([t for _, t in trees])
    data["trees3d_crown"][at // 6:at // 6] = [100] * len(trees)
    if len(data.get("trees3d_kind", [])) > at // 6:
        data["trees3d_kind"][at // 6:at // 6] = [0] * len(trees)
    from varso_lot import LOTS
    parked = data["parked"]
    at = len(parked)
    while at and any(point_in_poly(*parked[at - 4:at - 2], poly) for poly in LOTS.values()):
        at -= 4
    parked[at:at] = flat([c for _, c in cars])

    data[CARS_KEY] = [c[:2] for _, c in cars]
    data.setdefault("parked_authored", []).extend(flat(data[CARS_KEY]))
    data[TREES_KEY] = [t[:2] for _, t in trees]
    data[STAMP] = VERSION
    return f"{STAMP}: {len(surfaces)} surfaces, {len(hedges)} hedges, {len(trees)} trees, {len(cars)} cars"


def check(data, map_dir=None):
    if not present(data):
        return "the place is missing"
    if data.get(STAMP) != VERSION:
        return "the pass stamp is missing"
    expected = build_surfaces()
    authored = [s for s in data["surfaces"] if s.get(STAMP)]
    if authored[:len(expected)] != expected:
        return "authored surfaces are missing or doubled"
    crowns = data["trees3d_crown"]
    trunks = rows(data["trees3d"], 6)
    if len(crowns) != len(trunks):
        return "tree rows and crown sizes are out of step"
    for tree, scale in zip(trunks, crowns):
        if tuple(tree[:2]) == LOOP_TREE and (tree[2:5] != LOOP_CROWN or scale != 100):
            return "the service loop's canopy is missing"
    tree_spots = set(map(tuple, data[TREES_KEY]))
    car_spots = set(map(tuple, data[CARS_KEY]))
    if not tree_spots or not car_spots or len(tree_spots) != len(data[TREES_KEY]) or len(car_spots) != len(data[CARS_KEY]):
        return "tree or car coordinates are missing or doubled"
    local = Site(data, map_dir, authored)
    bays, markings = accessible_bays(local)
    if ([s for s in authored if s.get("tone") == "#408dc0"] != bays or
            [m for m in data["markings"] if m.get(STAMP)] != markings):
        return "accessible bays are missing or doubled"
    if not tree_spots <= local.trees or not car_spots <= {c[:2] for c in local.cars}:
        return "an authored tree or car is missing"
    if not car_spots <= set(map(tuple, rows(data.get("parked_authored", []), 2))):
        return "an authored car can be thinned by the district"
    for p in tree_spots:
        local.trees.remove(p)
        if not local.tree_ok(p):
            return f"tree at {p} no longer stands clear"
        local.trees.add(p)
    for c in local.cars:
        if c[:2] in car_spots and (why := local.car_ok(c, local.cars - {c})):
            return f"car at {c[:2]} conflicts with {why}"
    if not any(line.get(STAMP) == "01" for line in data["lines"]):
        return "the median hedges are missing"
    if [line["p"] for line in data["lines"] if line.get(STAMP) == "61"] != [line["p"] for line in terrace()[1]]:
        return "the hedge by the obelisk's terrace is missing"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = Path(args[0]) if args else MAP
    data = read(path)
    if "--check" in argv:
        problem = check(data, path.parent)
        if not problem:
            before = json.dumps(data, separators=(",", ":"))
            apply(data, path.parent)
            apply(data, path.parent)
            if json.dumps(data, separators=(",", ":")) != before:
                problem = "applying twice changes the map"
        print(f"{STAMP}: " + (f"FAIL {problem}" if problem else "OK (geometry, two applications unchanged)"))
        return int(problem is not None)
    if "--dry" in argv:
        surfaces, hedges, trees, cars, report, _, _ = layout(data, path.parent)
        for records in (surfaces, hedges, trees, cars):
            print(dict(sorted(Counter(r.get(STAMP) if isinstance(r, dict) else r[0] for r in records).items())))
        for item in report:
            print(*item)
        return 0
    in_place = data.get(STAMP) == VERSION
    print(apply(data, path.parent))
    if not in_place and data.get(STAMP) == VERSION:
        path.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
