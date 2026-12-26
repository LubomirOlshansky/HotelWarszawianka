#!/usr/bin/env python3
"""The ground north and east of the Palace of Culture as it is in December 2026 (F's route pass, 2026-12-25;
docs/areas/plac_defilad.md).

    python3 -I tools/pkin_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/pkin_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

OpenStreetMap had three building sites here. Two are finished and the game drew them as brown earth: Sienkiewicza
(opened again on 30 November 2026, pale setts and slabs) and Plac Mlynarskiego by the Filharmonia (the music garden).
The third, behind the skatepark's wall, is the theatre site's yard: grey gravel.

What this does on the finished map data:
  - re-kinds and tones those surfaces (SURFACES);
  - gives the two lanes that end at Sienkiewicza its setts' tone (LANES);
  - gives the walks over the Palace's south square its slabs' tone and drops a walk's loose end by the theatre site;
  - hides the 14 m block that the outline of the round timber pergola had become ("br", as the bridges the game skips;
    the building stays in the list, because lod2.json counts on the order): music_garden.gd builds the pergola;
  - round the fountains (F, 2026-12-26; palace_fountains.gd builds them): lays the paved PLAZAS that lay open as lawn or
    bare earth, with the brick RING round the park basin, cuts the walks that cross them and hides the pieces on the paving, widens the four
    FLIGHTS by them to their real width, turns the walled pool by the museum into the flat film of water it is (POND), and drops
    the GHOSTS, fountains on the map that no dated photo shows;
  - adds the TREES of the new gardens and the rows of parked CARS that the photos and the 3D view show and the bake
    had left out. Both keep a list (TREES_KEY, CARS_KEY), so a second run takes its own out first.
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "pkin_ground"
VERSION = 3
CARS_KEY = "pkin_cars"
TREES_KEY = "pkin_trees"
PLACE = (-1400.0, -780.0, -200.0, 620.0)   # x0, x1, z0, z1

# A building site: (x, z) inside its outline's box, box size, (new kind, tone)
SURFACES = [
    ("sienkiewicza", (-970.0, -800.0, -45.0, 62.0), "paving", "#cfcbc1"),
    ("mlynarskiego", (-925.0, -880.0, -66.0, 2.0), "paving", "#cfcbc1"),
    ("theatre yard", (-1126.0, -1068.0, -13.0, 33.0), "paving", "#a8a69f"),
]
# Two lanes that end at Sienkiewicza keep its setts, not black asphalt: a point near the end that meets the street.
LANES = [(-889.2, 5.1), (-869.9, -2.7)]
LANE_TONE = "#b9b5ab"
# The Palace's south square: its slabs run on under the walks the bake drew in cream, so every walk that lies less than
# half on a lawn takes the slabs' own tone.
SQUARE = (-1300.0, -1010.0, 330.0, 560.0)
WALK_TONE = "#b3b2b1"
# A walk that ended in the middle of the asphalt by the theatre site: its loose end goes.
LOOSE_END = (-1126.0, 18.0)
PERGOLA = (-901.3, 36.9)

# The paving round the fountains, traced between the map's own lawns: (name, tone, outline). `made` marks a row this pass adds.
MADE = "pkin"
PLAZAS = [
    ("park", "#cdc8be", [
        (-1326.5, -23.0), (-1321.4, -8.7), (-1320.0, -1.9), (-1315.8, 9.3), (-1321.5, 21.5), (-1319.5, 27.8), (-1317.0, 35.1),
        (-1315.0, 41.0), (-1301.2, 46.7), (-1290.6, 42.9), (-1281.4, 39.5), (-1275.9, 26.9), (-1283.1, 7.3), (-1296.1, 1.8),
        (-1300.1, -8.2), (-1302.5, -14.4), (-1306.9, -23.4), (-1309.3, -28.7), (-1311.6, -27.9)]),
    ("north-east court", "#9f9d9a", [
        (-1215.8, 77.5), (-1217.6, 76.2), (-1220.9, 67.1), (-1220.8, 63.9), (-1222.4, 59.4), (-1205.0, 53.1), (-1203.4, 57.5),
        (-1200.2, 70.0), (-1199.6, 71.6), (-1198.9, 73.5), (-1215.1, 79.4)]),
    ("north-west court", "#9f9d9a", [
        (-1345.3, 112.5), (-1346.3, 109.8), (-1347.9, 105.4), (-1331.9, 99.6), (-1330.3, 104.0), (-1328.0, 106.2),
        (-1324.7, 115.2), (-1325.4, 117.4), (-1324.7, 119.4), (-1340.6, 125.3), (-1341.3, 123.3), (-1343.3, 122.0)]),
    ("south-east court", WALK_TONE, [
        (-1106.2, 378.3), (-1105.4, 376.4), (-1106.1, 374.5), (-1090.0, 368.5), (-1089.3, 370.4), (-1087.5, 371.4),
        (-1084.1, 380.6), (-1084.1, 383.6), (-1082.5, 388.0), (-1098.9, 394.1), (-1100.5, 389.7), (-1102.8, 387.6)]),
    ("south-west court", WALK_TONE, [
        (-1231.8, 424.3), (-1231.4, 422.3), (-1232.0, 420.7), (-1214.4, 414.3), (-1213.8, 415.9), (-1209.9, 426.6),
        (-1210.2, 429.7), (-1208.6, 434.1), (-1224.6, 440.2), (-1226.2, 435.8), (-1228.6, 433.4)]),
    # From the top of each corner flight a paved avenue as wide as the flight runs on to the park's cross walk.
    ("north-east avenue", "#cdc8be", [(-1220.0, 54.7), (-1209.6, 50.9), (-1215.9, 34.0), (-1226.2, 37.8)]),
    ("north-west avenue", "#cdc8be", [(-1346.0, 100.6), (-1335.6, 96.8), (-1342.0, 78.9), (-1352.5, 82.7)]),
]
# The dusky brick band round the park basin: middle, radii, tone.
RING = ((-1298.8, 24.0), 12.3, 14.4, "#8d7a72")
RING_SIDES = 40
# The map's own paving that runs on from the park plaza to the flight takes its tone: a point in it.
PLAZA_ON = (-1285.0, 60.0)
FOUNTAINS = (-1420.0, -1180.0, -60.0, 200.0)   # x0, x1, z0, z1: where walks are cut at the plazas' edges
SCRAP = 0.6   # metres: a shorter piece of a walk isn't worth its own row
# Fountain rings that dated photos (September 2024) don't show: a point in each.
GHOSTS = [(-1298.8, 24.0), (-1170.9, 205.4), (-1154.5, 250.7)]
GHOST_REACH = 4.0   # and no wider than this: the basin round the first one is an `areas` water, not a surface
# The shallow rainwater pond of June 2025, flush with its slabs.
POND = (-1070.0, 156.0)
POND_TONE = "#8fabac"
# Its slabs: a border of about a metre round the water's ragged outline.
POND_EDGE = ("#a9a59b", [(-1087.6, 153.9), (-1058.6, 143.2), (-1052.9, 158.5), (-1081.9, 169.2)])
# Flights by the fountains, as wide as the 3D view shows: (an end of the flight, metres).
FLIGHTS = [((-1277.9, 76.8), 30.0), ((-1213.4, 56.6), 11.0), ((-1339.4, 102.6), 11.0), ((-1215.4, 440.2), 11.0)]

# (x, z, height, crown radius per metre of height)
TREES = [
    (-951.4, 24.8, 7.5, 0.33), (-915.0, 10.7, 7.5, 0.33), (-884.3, -1.2, 7.5, 0.33), (-861.9, -9.9, 7.5, 0.33), (-948.6, 34.8, 6.8, 0.33),
    (-850.7, -3.0, 6.8, 0.33), (-917.1, -48.8, 8.5, 0.36), (-915.0, -42.6, 7.5, 0.36), (-912.3, -34.0, 8.0, 0.36), (-907.0, -18.9, 8.5, 0.36),
    (-901.8, -6.5, 9.0, 0.36), (-906.9, -42.2, 7.0, 0.36), (-901.2, -26.2, 7.5, 0.36), (-908.8, -54.0, 6.5, 0.36), (-894.6, -12.0, 7.5, 0.36),
    (-917.5, 27.5, 8.0, 0.34), (-918.0, 43.5, 8.5, 0.34), (-904.5, 34.2, 6.0, 0.34), (-898.0, 39.6, 5.6, 0.34), (-880.5, 51.0, 7.0, 0.34),
    (-885.0, 40.0, 7.5, 0.34), (-909.5, 53.2, 6.5, 0.34),
]
# (x, z, yaw): the rows by the Palace's south road and its two side roads, Marszalkowska by the museum,
# Sienkiewicza's bays. About one place in eleven stays empty.
CARS = [
    (-1249.0, 411.0, 0.36), (-1246.66, 410.13, 0.36), (-1244.31, 409.26, 0.36), (-1241.97, 408.39, 0.36), (-1237.28, 406.65, 0.36),
    (-1234.94, 405.78, -2.78), (-1232.6, 404.91, 0.36), (-1230.25, 404.04, 0.36), (-1227.91, 403.17, 0.36), (-1225.56, 402.3, 0.36),
    (-1223.22, 401.42, 0.36), (-1220.88, 400.55, 0.36), (-1218.53, 399.68, -2.78), (-1216.19, 398.81, 0.36), (-1190.65, 387.13, 0.36),
    (-1188.31, 386.27, 0.36), (-1185.96, 385.4, 0.36), (-1183.62, 384.54, 0.36), (-1181.27, 383.67, -2.78), (-1178.93, 382.8, 0.36),
    (-1176.58, 381.94, 0.36), (-1174.24, 381.07, 0.36), (-1166.0, 378.0, 0.36), (-1163.66, 377.13, 0.36), (-1158.97, 375.4, -2.78),
    (-1156.62, 374.53, 0.36), (-1154.28, 373.66, 0.36), (-1151.93, 372.79, 0.36), (-1149.59, 371.93, 0.36), (-1147.24, 371.06, 0.36),
    (-1120.0, 361.0, 0.36), (-1117.66, 360.13, -2.78), (-1115.31, 359.26, 0.36), (-1112.97, 358.39, 0.36), (-1108.28, 356.64, 0.36),
    (-1105.94, 355.77, 0.36), (-1103.6, 354.9, 0.36), (-1101.25, 354.03, -2.78), (-1098.91, 353.16, 0.36), (-1096.57, 352.29, 0.36),
    (-1094.22, 351.41, 0.36), (-1091.88, 350.54, 0.36), (-1089.54, 349.67, 0.36), (-1249.0, 425.0, -2.78), (-1244.31, 423.26, -2.78),
    (-1241.97, 422.39, -2.78), (-1239.63, 421.52, -2.78), (-1237.28, 420.65, -2.78), (-1234.94, 419.78, -2.78), (-1232.6, 418.91, -2.78),
    (-1212.0, 411.2, 0.36), (-1209.66, 410.33, -2.78), (-1207.31, 409.47, -2.78), (-1204.97, 408.6, -2.78), (-1200.28, 406.87, -2.78),
    (-1197.93, 406.0, -2.78), (-1195.59, 405.13, 0.36), (-1193.24, 404.27, -2.78), (-1190.9, 403.4, -2.78), (-1131.0, 381.0, -2.78),
    (-1128.65, 380.14, -2.78), (-1126.31, 379.27, -2.78), (-1123.96, 378.41, -2.78), (-1121.62, 377.54, 0.36), (-1116.92, 375.82, -2.78),
    (-1114.58, 374.95, -2.78), (-1112.23, 374.09, -2.78), (-1109.89, 373.23, -2.78), (-1286.14, 359.45, -1.24), (-1285.29, 361.8, 1.9),
    (-1280.14, 375.89, -1.24), (-1279.28, 378.24, 1.9), (-1278.43, 380.58, 1.9), (-1276.71, 385.28, 1.9), (-1275.85, 387.63, 1.9),
    (-1275.0, 389.98, 1.9), (-1274.14, 392.33, -1.24), (-1273.28, 394.67, 1.9), (-1269.85, 404.07, 1.9), (-1070.49, 326.9, -1.2),
    (-1068.79, 331.6, -1.2), (-1067.08, 336.3, -1.2), (-1064.52, 343.35, -1.2), (-1063.67, 345.7, -1.2), (-1062.81, 348.05, -1.2),
    (-1061.96, 350.4, -1.2), (-1061.11, 352.75, -1.2), (-1059.4, 357.45, 1.94), (-1058.55, 359.8, -1.2), (-1055.99, 366.85, -1.2),
    (-1055.14, 369.2, -1.2), (-994.61, 73.63, 0.34), (-990.73, 84.14, -2.8), (-986.85, 94.65, -2.8), (-982.97, 105.15, -2.8),
    (-942.71, 22.31, -1.2), (-937.3, 20.22, -1.2), (-906.8, 8.43, -1.2), (-901.49, 6.37, -1.2),
    (-896.17, 4.32, -1.2), (-890.85, 2.26, -1.2), (-875.93, -3.51, -1.2), (-870.52, -5.6, -1.2), (-940.97, 30.97, 1.94),
    (-935.56, 28.88, 1.94), (-930.16, 26.78, 1.94), (-919.52, 22.67, 1.94), (-914.11, 20.58, 1.94), (-900.4, 15.28, 1.94),
    (-876.34, 5.98, 1.94), (-1106.5, 371.9, -2.78), (-1101.82, 370.15, -2.78), (-1099.48, 369.27, 0.36), (-1097.13, 368.4, -2.78),
    (-1094.79, 367.52, -2.78), (-1092.45, 366.65, -2.78), (-1090.11, 365.77, -2.78), (-1087.77, 364.9, -2.78), (-1085.43, 364.02, -2.78),
    (-1226.66, 416.73, -2.78), (-1224.31, 415.86, -2.78), (-1221.97, 415.0, -2.78), (-1219.62, 414.13, -2.78), (-1256.4, 427.7, -2.78),
    (-1254.05, 426.84, -2.78), (-1251.71, 425.98, 0.36),
]


def _rows(flat, stride):
    return [flat[i:i + stride] for i in range(0, len(flat) - stride + 1, stride)]


def _key(row):
    return (round(row[0], 2), round(row[1], 2))


def _here(x, z):
    return PLACE[0] < x < PLACE[1] and PLACE[2] < z < PLACE[3]


def _sites(out):
    """[(surface, row of SURFACES)] of the building sites, found by their outline's box, done or not."""
    found = []
    for s in out.get("surfaces", []):
        if s["k"] != "construction" and s.get("tone") not in {r[3] for r in SURFACES}:
            continue
        xs, zs = s["p"][0::2], s["p"][1::2]
        for row in SURFACES:
            x0, x1, z0, z1 = row[1]
            if x0 <= min(xs) and max(xs) <= x1 and z0 <= min(zs) and max(zs) <= z1:
                found.append((s, row))
                break
    return found


def _lanes(out):
    return [r for r in out.get("roads", []) if any(math.dist(e, at) < 1.0 for at in LANES for e in (r["p"][:2], r["p"][-2:]))]


def _square_walks(out):
    """The foot walks of the south square that run over its slabs, not over a lawn."""
    from bake_osm import point_in_poly
    x0, x1, z0, z1 = SQUARE
    lawns = [a["p"] for a in out.get("areas", []) if a["k"] in ("park", "grass", "garden", "meadow", "scrub") and x0 < a["p"][0] < x1 and z0 < a["p"][1] < z1]
    lawns = [(min(p[0::2]), max(p[0::2]), min(p[1::2]), max(p[1::2]), [(p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)]) for p in lawns]
    walks = []
    for w in out.get("paths", []):
        pts = _rows(w["p"], 2)
        if w["k"] != "foot" or not all(x0 < x < x1 and z0 < z < z1 for x, z in pts):
            continue
        on = n = 0
        for (ax, az), (bx, bz) in zip(pts, pts[1:]):
            steps = max(1, round(math.dist((ax, az), (bx, bz))))
            for i in range(steps):
                x, z = ax + (bx - ax) * (i + 0.5) / steps, az + (bz - az) * (i + 0.5) / steps
                n += 1
                on += any(a < x < b and c < z < d and point_in_poly(x, z, poly) for a, b, c, d, poly in lawns)
        if n and on < n * 0.5:
            walks.append(w)
    return walks


def _in(x, z, ring):
    from bake_osm import point_in_poly
    return point_in_poly(x, z, ring)


def _centre(flat):
    xs, zs = flat[0::2], flat[1::2]
    return (min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2


def _paving():
    """The surfaces this pass adds: the plazas, then the brick band in two halves (a fill has no holes)."""
    rows = [{"k": "paving", "tone": tone, "made": MADE, "p": [v for q in ring for v in q]} for _, tone, ring in PLAZAS]
    rows.append({"k": "paving", "tone": POND_EDGE[0], "made": MADE, "p": [v for q in POND_EDGE[1] for v in q]})
    (cx, cz), r0, r1, tone = RING
    for half in (0, 1):
        turn = [math.pi * (half + i / (RING_SIDES // 2)) for i in range(RING_SIDES // 2 + 1)]
        ring = [(cx + r1 * math.cos(a), cz + r1 * math.sin(a)) for a in turn] + [(cx + r0 * math.cos(a), cz + r0 * math.sin(a)) for a in reversed(turn)]
        rows.append({"k": "setts", "tone": tone, "made": MADE, "p": [round(v, 2) for q in ring for v in q]})
    return rows


def _ghosts(out):
    return [s for s in out["surfaces"] if s["k"] == "fountain" and max(s["p"][0::2]) - min(s["p"][0::2]) < GHOST_REACH * 2
            and any(math.dist(_centre(s["p"]), g) < 1.5 for g in GHOSTS)]


def _pond(out):
    return next((s for s in out["surfaces"] if s["k"] in ("fountain", "wet") and _in(*POND, _rows(s["p"], 2))), None)


def _plaza_on(out):
    return next((s for s in out["surfaces"] if s["k"] == "paving" and s.get("made") != MADE and _in(*PLAZA_ON, _rows(s["p"], 2))), None)


def _plaza_rings(out):
    """The outlines of the paving that its walks run over (the south square's walks have its tone already)."""
    rings = [ring for _, tone, ring in PLAZAS if tone != WALK_TONE]
    more = _plaza_on(out)
    if more is not None:
        rings.append(_rows(more["p"], 2))
    return rings


def _on_plaza(rings, a, b):
    """True when the middle of a..b lies on a plaza."""
    x, z = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    return any(_in(x, z, ring) for ring in rings)


def _pieces(pts, rings):
    """A walk cut where it enters or leaves a plaza: [(points, on a plaza)]. A piece shorter than SCRAP joins the one before."""
    cut = [pts[0]]
    for a, b in zip(pts, pts[1:]):
        at = []
        for ring in rings:
            for c, d in zip(ring, ring[1:] + ring[:1]):
                det = (b[0] - a[0]) * (d[1] - c[1]) - (b[1] - a[1]) * (d[0] - c[0])
                if abs(det) < 1e-9:
                    continue
                t = ((c[0] - a[0]) * (d[1] - c[1]) - (c[1] - a[1]) * (d[0] - c[0])) / det
                u = ((c[0] - a[0]) * (b[1] - a[1]) - (c[1] - a[1]) * (b[0] - a[0])) / det
                if 0 < t < 1 and 0 <= u <= 1:
                    at.append(t)
        cut += [(round(a[0] + (b[0] - a[0]) * t, 1), round(a[1] + (b[1] - a[1]) * t, 1)) for t in sorted(at)] + [b]
    out = []
    for a, b in zip(cut, cut[1:]):
        if a == b:
            continue
        on = _on_plaza(rings, a, b)
        if out and (out[-1][1] == on or math.dist(a, b) < SCRAP):
            out[-1][0].append(b)
        else:
            out.append(([a, b], on))
    return out


def _cut_walks(out):
    """Cuts the foot walks at the plazas' edges and hides the pieces on them ("hide": people still walk them, the paving is
    all one sees). A walk's first piece keeps its row and the others go last: walks are named by their index elsewhere."""
    rings = _plaza_rings(out)
    more = []
    for w in out.get("paths", []):
        pts = [tuple(q) for q in _rows(w["p"], 2)]
        if w["k"] != "foot" or w.get("made") == MADE or not _near(pts):
            continue
        parts = _pieces(pts, rings)
        for i, (line, on) in enumerate(parts):
            row = w if i == 0 else {k: v for k, v in w.items() if k not in ("p", "hide")}
            row["p"] = [v for q in line for v in q]
            if on:
                row["hide"] = 1
            if i:
                row["made"] = MADE
                more.append(row)
    out.get("paths", []).extend(more)


def _near(pts):
    return any(FOUNTAINS[0] < x < FOUNTAINS[1] and FOUNTAINS[2] < z < FOUNTAINS[3] for x, z in pts)


def _cream(out):
    """The first walk still drawn over a plaza, or None."""
    rings = _plaza_rings(out)
    for w in out.get("paths", []):
        pts = [tuple(q) for q in _rows(w["p"], 2)]
        if w["k"] == "foot" and _near(pts):
            for a, b in zip(pts, pts[1:]):
                if _on_plaza(rings, a, b) and not w.get("hide") and math.dist(a, b) >= SCRAP * 2:
                    return w
    return None


def _flights(out):
    return [(s, wide) for at, wide in FLIGHTS for s in out.get("steps", []) if math.dist(s["p"][:2], at) < 0.5]


def _pergola(out):
    for b in out.get("buildings", []):
        xs, zs = b["p"][0::2], b["p"][1::2]
        if b["kind"] == "construction" and math.dist(((min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2), PERGOLA) < 2.0:
            return b
    return None


def car_rows():
    """[x, z, yaw, paint] of every car this pass adds."""
    return [[x, z, yaw, (n * 7 + n // 5) % 10] for n, (x, z, yaw) in enumerate(CARS)]


def apply(out):
    """Rewrites the place (its own old rows out first); returns a one-line summary. A map without the place (a test
    fixture, a scratch bake of another corner) is left as it is."""
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    sites = _sites(out)
    if not sites:
        return f"{STAMP}: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return f"{STAMP}: already in place"
    for s, row in sites:
        s["k"], s["tone"] = row[2], row[3]
    for r in _lanes(out):
        r["tone"] = LANE_TONE
    for w in _square_walks(out):
        w["tone"] = WALK_TONE
    for w in out.get("paths", []):
        if len(w["p"]) > 4 and math.dist(w["p"][:2], LOOSE_END) < 1.0:
            del w["p"][:2]
    gone = {id(s) for s in _ghosts(out)}
    out["surfaces"] = [s for s in out["surfaces"] if s.get("made") != MADE and id(s) not in gone] + _paving()
    pond = _pond(out)
    if pond is not None:
        pond["k"], pond["tone"] = "wet", POND_TONE
    if _plaza_on(out) is not None:
        _plaza_on(out)["tone"] = PLAZAS[0][1]
    _cut_walks(out)
    for s, wide in _flights(out):
        s["w"], s["bare"] = wide, 1
    block = _pergola(out)
    if block is not None:
        block["br"] = 1
    old = {_key(r) for r in out.get(CARS_KEY, [])}
    was = _rows(out.get("parked", []), 4)
    parked = [r for r in was if _key(r) not in old]
    # At the end, before only the cars varso_lot puts last: lots.json names parked rows by their index (florian_ground.py).
    at = len(parked)
    while at and any(point_in_poly(parked[at - 1][0], parked[at - 1][1], poly) for poly in LOTS.values()):
        at -= 1
    if old:   # a second run keeps the rows' place, or the passes after this one would see their own rows moved
        at = next((i for i, r in enumerate(was) if _key(r) in old), at)
    rows = car_rows()
    out["parked"] = [v for r in parked[:at] + rows + parked[at:] for v in r]
    out[CARS_KEY] = [[r[0], r[1]] for r in rows]
    trees, crowns = _rows(out["trees3d"], 6), out["trees3d_crown"]
    if len(trees) != len(crowns):
        raise ValueError(f"{STAMP}: trees3d and trees3d_crown are out of step")
    gone = {_key(r) for r in out.get(TREES_KEY, [])}
    kept = [(t, c) for t, c in zip(trees, crowns) if _key(t) not in gone]
    # deska_ground takes its own trees out and puts them back last: ours go before those.
    last = {_key(r) for r in out.get("deska_trees", [])}
    at = len(kept)
    while at and _key(kept[at - 1][0]) in last:
        at -= 1
    if gone:
        at = next((i for i, t in enumerate(trees) if _key(t) in gone), at)
    mine = tree_rows()
    kept[at:at] = [(t, 100) for t in mine]
    out["trees3d"] = [v for t, _ in kept for v in t]
    out["trees3d_crown"] = [c for _, c in kept]
    out[TREES_KEY] = [[t[0], t[1]] for t in mine]
    out[STAMP] = VERSION
    return f"{STAMP}: {len(sites)} finished sites, {len(rows)} parked cars, {len(mine)} trees"


def tree_rows():
    """[x, z, height, trunk side, crown radius, shape]: the map's own proportions for a height."""
    return [[x, z, h, round(h * 0.28, 1), round(h * k, 1), 0] for x, z, h, k in TREES]


def check(out):
    """None when the pass is in and its cars and trees stand free, else what is wrong."""
    from deska_ground import _boxes_meet
    sites = _sites(out)
    if not sites:
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if any(s["k"] == "construction" for s, _ in sites):
        return "a finished site is still brown earth"
    if any(r.get("tone") != LANE_TONE for r in _lanes(out)):
        return "a lane at Sienkiewicza has lost its tone"
    if any(w.get("tone") != WALK_TONE for w in _square_walks(out)):
        return "a walk over the south square has lost its tone"
    if _ghosts(out):
        return "a fountain that isn't there is back"
    if [s for s in out["surfaces"] if s.get("made") == MADE] != _paving():
        return "the paving round the fountains has changed"
    pond = _pond(out)
    if pond is not None and pond["k"] != "wet":
        return "the pond by the museum has its wall again"
    if _cream(out) is not None:
        return "a walk is drawn over the fountains' paving"
    if any(s.get("w") != wide for s, wide in _flights(out)):
        return "a flight by the fountains is narrow again"
    block = _pergola(out)
    if block is not None and not block.get("br"):
        return "the pergola is still a 14 m block"
    parked = [r for r in _rows(out.get("parked", []), 4) if _here(r[0], r[1])]
    mine = {_key(r) for r in out.get(CARS_KEY, [])}
    if len(mine) != len(CARS) or not mine <= {_key(r) for r in parked}:
        return "a parked car is missing"
    if len(out.get("trees3d_crown", [])) * 6 != len(out.get("trees3d", [])):
        return "trees3d and trees3d_crown are out of step"
    rows = _rows(out.get("trees3d", []), 6)
    if not {_key(t) for t in TREES} <= {_key(t) for t in rows}:
        return "a tree is missing"
    trees = [(t[0], t[1]) for t in rows if _here(t[0], t[1])]
    for i, a in enumerate(parked):
        for b in parked[i + 1:]:
            if (_key(a) in mine or _key(b) in mine) and _boxes_meet(a[:3], b[:3]):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
        if _key(a) in mine and any(math.dist(t, a[:2]) < 1.5 for t in trees):
            return f"the parked car at ({a[0]}, {a[1]}) stands in a tree"
    return None


def main(argv):
    if "--help" in argv or "-h" in argv:
        print(__doc__)
        return 0
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print(f"{STAMP}: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1:]))
