#!/usr/bin/env python3
"""Karowa's park, trees and upper street as they are (F, 2026-12-22, the Karowa still-shot reel).

    python3 -I tools/karowa_park.py [MAP_DIR]            applies the pass to MAP_DIR/centrum.json (stamp-guarded)
    python3 -I tools/karowa_park.py --check [MAP_DIR]    verify step `karowapark`

Why. The park east of the viaduct was one bright rubber "playground" 31 x 54 m behind a black fence, which
does not exist: the real place is lawn, low hedges, a round paved plaza with a small round bed and a
grey-sand play spot about 10 m across (3D view and street photos, 2026-12-22). Upper Karowa had no parked
cars, a dashed centre line, no south parking strip and a zebra that ignored it.

What it writes:
  surfaces  the rubber playground out; the plaza, its bed, the sand spot, two paved walks, the parking strip
  lines     the playground's fence out; low hedges round the play spot
  trees     crowns at full size round the loop and in the park (bake_osm.py shrinks them near roads), and the
            canopy the scan missed, in the loop and beside it
  markings  upper Karowa's dashes become the double white line; a red panel on each side of the zebra
  paths     the zebra runs on over the parking strip
  kerbs     the south kerb moves behind the parking strip
The parked cars are hand-kept in game/data/road_objects.json (point_fixes "karowa_street").

tools/bake_osm.py runs `apply` after karowa_road. On a baked map run, in order: this, tools/barrier_tiers.py,
tools/barrier_gates.py (the new hedges), tools/bake_sectors.py, then bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, ".."))
sys.path.insert(0, HERE)
import deska_ground  # noqa: E402
import object_fixes  # noqa: E402
import varso_lot  # noqa: E402

KEY = "karowa_park"
VERSION = 1

# Upper Karowa's line (the road's OSM centre), east to west, from the bend's end to the Krakowskie end.
STREET = ((-425.6, -956.7), (-488.6, -919.6), (-540.4, -889.6), (-552.2, -880.7))
HALF = 3.5                  # the two driving lanes
STRIP = (3.4, 8.7)          # the angled parking, metres to the south of the line
DOUBLE = 0.17               # the double line's halves this far off the centre
# The zebra's south end: the strip stops there and the pavement comes out to the kerb line.
ZEBRA_BAY = (-486.2, -491.2)
PANELS = ((-497.0, -491.5), (-486.5, -480.5))   # the red panels, west and east of the zebra
PANEL_OFF, PANEL_W = 6.0, 2.8
ZEBRA_CLEAR = 2.6           # the double line stops this far from the zebra's middle (road_smooth ZEBRA_CUT 2.4)

PLAY_AT = (-232.0, -915.0)  # inside the rubber outline, and nothing else of its kind nearby
PLAZA = ((-238.6, -916.0), 5.2)
BED_R = 1.3
SAND = ((-224.4, -903.6), 4.6, 5.6)  # centre, half-width, half-length of the sand spot
SAND_TONE = "#bcb4a3"
# Paved walks: the north one down to the plaza, and on from the plaza past the sand to the south path.
WALKS = (
    ((-245.4, -942.6), (-240.6, -926.0), (-238.6, -920.5)),
    ((-236.2, -912.0), (-231.0, -906.5), (-229.5, -899.0), (-230.5, -892.5)),
)
WALK_W = 2.6
HEDGES = (
    ((-239.0, -944.6), (-229.0, -923.4)),
    ((-227.4, -895.4), (-216.0, -891.4)),
)

# Crowns at full size: (x0, z0, x1, z1). The loop with its slopes, the park and its play spot, the
# convent-side garden square by Krakowskie, the old trees between the convent yard and Karowa.
FULL = ((-378.0, -1002.0, -270.0, -912.0), (-270.0, -950.0, -200.0, -880.0), (-520.0, -885.0, -455.0, -835.0),
        (-475.0, -932.0, -418.0, -895.0))
# The canopy the laser scan missed: x, z, top, crown radius, crown base.
NEW_TREES = (
    (-344.5, -975.5, 16.0, 4.6, 5.0), (-337.0, -958.0, 17.0, 5.0, 5.5), (-330.0, -951.0, 15.0, 4.4, 5.0),
    (-322.5, -946.0, 16.0, 4.8, 5.2), (-333.0, -967.0, 14.0, 4.2, 4.6),
    (-367.0, -969.0, 14.0, 4.2, 4.6), (-371.0, -955.0, 15.0, 4.6, 5.0), (-366.0, -944.0, 13.0, 3.8, 4.4),
    (-296.0, -955.0, 14.0, 4.0, 4.8), (-299.0, -966.0, 15.0, 4.4, 5.0),
    (-262.0, -941.0, 15.0, 4.6, 5.0), (-258.0, -929.0, 16.0, 5.0, 5.4), (-259.0, -911.0, 14.0, 4.4, 4.8),
    (-249.0, -927.0, 13.0, 3.8, 4.4), (-246.0, -906.0, 12.0, 3.6, 4.2),
    # Outside the convent's walls, over the grey yard (F, 2026-12-22: the left of the reel's frame).
    (-446.0, -910.0, 21.0, 6.4, 6.5), (-439.0, -915.0, 19.0, 5.8, 6.0), (-433.0, -909.0, 20.0, 6.0, 6.2),
    (-443.5, -922.0, 17.0, 5.0, 5.5), (-452.0, -919.0, 18.0, 5.4, 5.8),
)


def line_at(x):
    """The street's point at this x, with the unit normal pointing south of it."""
    pts = STREET
    for i in range(len(pts) - 1):
        a, b = pts[i], pts[i + 1]
        if b[0] <= x <= a[0] or (i == 0 and x > a[0]) or (i == len(pts) - 2 and x < b[0]):
            break
    t = (x - a[0]) / (b[0] - a[0])
    p = (x, a[1] + (b[1] - a[1]) * t)
    d = math.dist(a, b)
    n = ((b[1] - a[1]) / d, -(b[0] - a[0]) / d)
    return p, (n if n[1] > 0 else (-n[0], -n[1]))


def south(x, off):
    p, n = line_at(x)
    return [round(p[0] + n[0] * off, 2), round(p[1] + n[1] * off, 2)]


def along(x0, x1, off):
    """The line `off` m south of the street from x0 west to x1, through the bends between."""
    xs = [x0] + [p[0] for p in STREET if x1 < p[0] < x0] + [x1]
    return [v for x in xs for v in south(x, off)]


def circle(at, r, n=20):
    return [round(v, 2) for i in range(n) for v in
            (at[0] + r * math.cos(i * math.tau / n), at[1] + r * math.sin(i * math.tau / n))]


def ribbon(pts, w):
    """A closed outline `w` wide along the polyline."""
    sides = ([], [])
    for i, p in enumerate(pts):
        a, b = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]
        d = math.dist(a, b)
        n = (-(b[1] - a[1]) / d, (b[0] - a[0]) / d)
        for s, side in zip((0.5, -0.5), sides):
            side.append((round(p[0] + n[0] * w * s, 2), round(p[1] + n[1] * w * s, 2)))
    return [v for p in sides[0] + sides[1][::-1] for v in p]


def pairs(p):
    return list(zip(p[0::2], p[1::2]))


def inside(q, flat):
    n, hit = pairs(flat), False
    for a, b in zip(n, n[1:] + n[:1]):
        if (a[1] > q[1]) != (b[1] > q[1]) and q[0] < a[0] + (q[1] - a[1]) / (b[1] - a[1]) * (b[0] - a[0]):
            hit = not hit
    return hit


def the_playground(a):
    return a.get("k") == "playground" and inside(PLAY_AT, a["p"])


def the_fence(a):
    p = a.get("p", [])
    return a.get("k") == "fence" and len(p) > 2 and math.dist((p[0], p[1]), (-231.7, -891.6)) < 1.0


def street_marking(m):
    """Upper Karowa's dashed centre line: a `lane` marking lying on the street's line."""
    if m.get("k") != "lane":
        return False
    return all(-560.0 < x < -354.0 and -970.0 < z < -870.0 and
               (x > STREET[0][0] or math.dist((x, z), tuple(south(x, 0.0))) < 1.2)
               for x, z in pairs(m["p"]))


def put(rows, gone, new):
    """`rows` with each row `gone` picks replaced, in its slot, by the next of `new`, the rest of `new`
    appended: later rows keep their index (the street furniture points into these lists by it)."""
    new = list(new)
    out = [new.pop(0) if new and gone(a) else a for a in rows]
    return [a for a in out if not gone(a)] + new


# The woods on the slopes and inside the loop, where the real crowns touch (the 3D view through the reel's
# camera, 2026-12-22): outlines read off the top view.
WOODS = (
    ((-353.0, -973.2), (-342.2, -977.6), (-330.7, -974.5), (-323.1, -963.0), (-311.6, -951.5), (-310.4, -942.6),
     (-318.0, -935.0), (-325.6, -929.9), (-332.0, -940.1), (-340.9, -952.8), (-351.1, -963.0)),
    ((-381.7, -989.8), (-361.3, -988.5), (-358.7, -973.2), (-360.0, -957.9), (-351.1, -940.1), (-348.5, -927.4),
     (-356.2, -923.5), (-366.4, -932.5), (-375.3, -954.1), (-382.9, -973.2)),
    ((-352.4, -1005.0), (-307.8, -1006.0), (-300.2, -985.9), (-300.2, -957.9), (-307.8, -960.5),
     (-315.5, -985.9), (-330.7, -993.6), (-348.5, -994.8)),
    ((-305.3, -969.4), (-296.4, -956.6), (-288.7, -940.1), (-286.2, -928.6), (-292.6, -932.5), (-301.5, -951.5)),
    ((-292.5, -1008.0), (-278.5, -1004.0), (-276.0, -973.0), (-267.0, -958.0), (-268.5, -943.0), (-276.0, -950.0),
     (-285.0, -974.5), (-291.0, -992.0)),
    ((-269.6, -945.2), (-254.3, -940.1), (-248.0, -922.3), (-245.4, -893.0), (-256.9, -889.0), (-267.1, -896.8),
     (-270.9, -922.3)),
    ((-311.6, -877.7), (-292.5, -885.4), (-273.4, -889.2), (-254.3, -884.1), (-244.1, -871.4), (-254.3, -858.6),
     (-305.3, -858.6), (-318.0, -866.3)),
    ((-338.4, -881.5), (-318.0, -880.3), (-311.6, -873.9), (-323.1, -861.2), (-337.1, -865.0)),
    # The bank inside the loop, under the upper road.
    ((-354.0, -944.0), (-338.0, -940.0), (-322.0, -928.0), (-318.0, -916.0), (-332.0, -912.0), (-346.0, -922.0)),
)
SPACING = 6.8
# The lawn strip inside the loop, between the upper and the lower road: really all thicket and trees up to
# the kerb. The park at the frame's lower right: crowns that touch (the lower left stays open lawn).
STRIP_WOOD = ((-340.8, -912.6), (-351.3, -920.7), (-359.2, -929.2), (-365.6, -941.0), (-371.9, -951.0),
              (-361.3, -946.5), (-349.0, -935.4), (-335.9, -925.9), (-336.7, -918.9))
PARK_WOOD = ((-268.9, -918.3), (-282.2, -965.0), (-244.0, -958.2), (-249.2, -913.0))
# (outlines, spacing, top from and span, crown radius from and span, crown base as a share of the top,
#  clearance past a road's half width, past a walk or wall, least distance between trunks)
PATCHES = (
    (WOODS, SPACING, 11.0, 7.0, 3.8, 1.6, 0.32, 2.2, 1.2, 4.5),
    ((STRIP_WOOD,), 7.5, 9.0, 4.0, 3.0, 0.8, 0.32, 0.8, 0.6, 4.0),     # its few trees
    ((STRIP_WOOD,), 2.6, 2.6, 1.0, 1.7, 0.5, 0.15, 0.5, 0.3, 2.0),     # the thicket under them
    ((PARK_WOOD,), 5.6, 12.0, 6.0, 4.4, 1.2, 0.32, 1.6, 0.6, 3.8),
)
# The reel's camera (shots.md): its target, the ground directions up and right on screen, pixels per metre.
CAM_AT, CAM_FWD, CAM_RIGHT = (-401.43, -938.58), (-0.984, -0.177), (0.177, -0.984)
ARCHES = (130.0, 1380.0, 640.0, 1640.0)     # the two arches and the gallery on that screen


def hides_arches(x, z, radius, top):
    """Whether a crown here would stand between the reel's camera and the viaduct's outer face."""
    d = (x - CAM_AT[0], z - CAM_AT[1])
    far = d[0] * CAM_FWD[0] + d[1] * CAM_FWD[1]
    u = 540.0 + 11.46 * (d[0] * CAM_RIGHT[0] + d[1] * CAM_RIGHT[1])
    if far > -100.0:
        return False
    low = 960.0 - 11.46 * (far * 0.43 - 5.0 * 0.9)          # the ground there, about 5 m under the target
    high = low - 11.46 * top * 0.9
    x0, y0, x1, y1 = ARCHES
    r = 11.46 * radius * 0.8
    return u + r > x0 and u - r < x1 and low > y0 and high < y1


def seg_dist(q, a, b):
    d = (b[0] - a[0], b[1] - a[1])
    n = d[0] * d[0] + d[1] * d[1]
    t = max(0.0, min(1.0, ((q[0] - a[0]) * d[0] + (q[1] - a[1]) * d[1]) / n)) if n else 0.0
    return math.dist(q, (a[0] + d[0] * t, a[1] + d[1] * t))


def woods(out):
    """Each of PATCHES filled with a tree about every `spacing` m (a hex grid, shaken by a fixed hash), clear
    of the streets, walks, walls, buildings, the other trees and the arches."""
    box = (-390.0, -1012.0, -240.0, -852.0)

    def near(p):
        return any(box[0] - 20 < x < box[2] + 20 and box[1] - 20 < z < box[3] + 20 for x, z in pairs(p))
    lanes = []
    for key in ("roads", "paths", "lines"):
        for r in out.get(key, []):
            if near(r["p"]):
                pts = pairs(r["p"])
                half = max(r.get("wv") or [r.get("w", 0.0)]) * 0.5
                lanes += [(a, b, half, key == "roads") for a, b in zip(pts, pts[1:])]
    closed = [a["p"] for key in ("buildings", "surfaces", "asphalt_fills") for a in out.get(key, []) if isinstance(a, dict) and a.get("p") and near(a["p"])]
    t = out["trees3d"]
    taken = [(t[i], t[i + 1]) for i in range(0, len(t) - 5, 6)
             if box[0] - 10 < t[i] < box[2] + 10 and box[1] - 10 < t[i + 1] < box[3] + 10]
    new = []
    for number, (outlines, step, top0, top1, r0, r1, base, road, walk, apart) in enumerate(PATCHES):
        rows = int((box[3] - box[1]) / (step * 0.87)) + 1
        for j in range(rows):
            for i in range(int((box[2] - box[0]) / step) + 1):
                h = math.modf(abs(math.sin(i * 12.9898 + j * 78.233 + number * 3.1) * 43758.5453))[0]
                k = math.modf(h * 57.31)[0]
                q = (round(box[0] + (i + 0.5 * (j % 2)) * step + (h - 0.5) * step * 0.35, 1),
                     round(box[1] + j * step * 0.87 + (k - 0.5) * step * 0.35, 1))
                top, radius = round(top0 + top1 * h, 1), round(r0 + r1 * k, 1)
                if not any(inside(q, [v for p in w for v in p]) for w in outlines):
                    continue
                if any(seg_dist(q, a, b) < half + (road if is_road else walk) for a, b, half, is_road in lanes) \
                        or any(inside(q, c) for c in closed):
                    continue
                if any(math.dist(q, p) < apart for p in taken) or hides_arches(q[0], q[1], radius, top):
                    continue
                taken.append(q)
                new.append((q[0], q[1], top, radius, round(top * base, 1)))
    return new


def upper_karowa(r):
    return r.get("name") == "Karowa" and math.dist((r["p"][0], r["p"][1]), (-355.8, -916.1)) < 0.5


def far_edge(x0, x1, inner):
    """The strip's kerb side from x0 west to x1, brought in to `inner` m at the zebra."""
    a, b = ZEBRA_BAY
    return along(x0, a, STRIP[1]) + south(a, inner) + south(b, inner) + along(b, x1, STRIP[1])


def apply(out):
    if out.get(KEY) == VERSION:
        return "already applied"
    if not any(upper_karowa(r) for r in out["roads"]):
        return "no upper Karowa on this map"    # (a test's scratch bake: tools/corner_rules_test.py)
    # The playground.
    add = [{"k": "paving", "p": ribbon(list(w), WALK_W)} for w in WALKS]
    add.append({"k": "paving", "p": circle(PLAZA[0], PLAZA[1])})
    add.append({"k": "flowerbed", "p": circle(PLAZA[0], BED_R, 12)})
    (cx, cz), hw, hl = SAND
    add.append({"k": "paving", "tone": SAND_TONE, "p": [round(v, 2) for i in range(16) for v in
                (cx + hw * math.cos(i * math.tau / 16), cz + hl * math.sin(i * math.tau / 16))]})
    out["surfaces"] = put(out["surfaces"], the_playground, add)
    out["lines"] = put(out["lines"], the_fence, [{"k": "hedge", "p": [a[0], a[1], b[0], b[1]], "ty": "hedge_low", "tc": "context",
                      "sc": "S", "hs": 0.8} for a, b in HEDGES])
    # Trees.
    t, crowns = out["trees3d"], out["trees3d_crown"]
    for i in range(0, len(t) - 5, 6):
        if any(x0 < t[i] < x1 and z0 < t[i + 1] < z1 for x0, z0, x1, z1 in FULL):
            crowns[i // 6] = 100
    for x, z, top, r, base in NEW_TREES:
        t += [x, z, top, r, base, 0]
        crowns.append(100)
    wood = woods(out)
    for x, z, top, r, base in wood:
        t += [x, z, top, r, base, 0]
        crowns.append(100)
    # The street: parking strip, double line, red panels.
    out["surfaces"].append({"k": "parking", "p": along(-425.0, -541.0, STRIP[0]) +
                            [v for p in pairs(far_edge(-425.0, -541.0, STRIP[0] + 0.05))[::-1] for v in p]})
    paint = []
    # The double line runs on the road's own points: paint and asphalt then cut the terrain into the same
    # pieces (with points of its own it sank under the road every 18 m).
    road = next(r["p"] for r in out["roads"] if upper_karowa(r))
    pts = pairs(road)
    mid = next(i for i, q in enumerate(pts) if math.dist(q, STREET[1]) < 0.5)
    west = next(i for i, q in enumerate(pts) if math.dist(q, STREET[-1]) < 0.5)
    # (the zebra crosses at STREET[1]: the line stops short of it on both sides)
    for run in (short_of(pts[:mid + 1], ZEBRA_CLEAR), short_of(pts[mid:west + 1][::-1], ZEBRA_CLEAR)[::-1]):
        base = [v for q in run for v in q]
        paint += [{"k": "centre", "p": offset_line(base, off)} for off in (-DOUBLE, DOUBLE)]
    for x0, x1 in PANELS:
        paint.append({"k": "cyclefill", "w": PANEL_W, "p": along(x1, x0, PANEL_OFF)})
    out["markings"] = put(out["markings"], street_marking, paint)
    # The south kerb, behind the parking strip.
    for k in out["kerbs"]:
        pts = pairs(k["p"])
        if any(math.dist(p, (-486.83, -916.58)) < 0.3 for p in pts):
            k["p"] = [v for p in bay_kerb(pts) for v in p]
    object_fixes.apply_point_fixes(out)
    # Two later passes keep their own trees and cars at the end of the lists: run them again, so ours sit
    # before theirs and both stay fixed points (tools/check_post_passes.py).
    deska_ground.apply(out)
    varso_lot.apply(out)
    out[KEY] = VERSION
    return "park, %d new trees, the street's parking strip and lines" % (len(NEW_TREES) + len(wood))


def short_of(pts, gap):
    """The polyline without its last `gap` metres."""
    pts = list(pts)
    while len(pts) > 2 and math.dist(pts[-2], pts[-1]) <= gap:
        gap -= math.dist(pts[-2], pts.pop())
    (ax, az), (bx, bz) = pts[-2:]
    t = 1.0 - gap / math.dist(pts[-2], pts[-1])
    return pts[:-1] + [(round(ax + (bx - ax) * t, 2), round(az + (bz - az) * t, 2))]


def offset_line(flat, off):
    """The polyline moved `off` m to one side."""
    pts, out = pairs(flat), []
    for i, p in enumerate(pts):
        a, b = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]
        d = math.dist(a, b)
        out += [round(p[0] - (b[1] - a[1]) / d * off, 2), round(p[1] + (b[0] - a[0]) / d * off, 2)]
    return out


def bay_kerb(pts):
    """The south kerb (west to east) moved behind the parking strip between x -541 and -424."""
    west = [p for p in pts if p[0] < -541.0]
    east = [p for p in pts if p[0] > -424.5]
    bay = [south(-541.0, HALF)] + pairs(far_edge(-425.0, -540.6, HALF))[::-1] + [south(-424.6, HALF)]
    return west + bay + east


def check(out):
    bad = []
    if out.get(KEY) != VERSION:
        return ["the map is not stamped %s %d (run tools/karowa_park.py)" % (KEY, VERSION)]
    if any(the_playground(a) for a in out["surfaces"]) or any(the_fence(a) for a in out["lines"]):
        bad.append("the rubber playground or its fence is back")
    cars = out.get("parked", [])
    along_street = 0
    for i in range(0, len(cars) - 3, 4):
        x, z = cars[i], cars[i + 1]
        if -545.0 < x < -415.0 and math.dist((x, z), tuple(south(x, 0.0))) < 9.0:
            along_street += 1
            if math.dist((x, z), tuple(south(x, 0.0))) < HALF + 0.9:
                bad.append("a parked car at (%.1f, %.1f) stands in Karowa's driving lanes" % (x, z))
    if along_street < 20:
        bad.append("only %d parked cars along upper Karowa (20 wanted)" % along_street)
    t = out["trees3d"]
    for i in range(0, len(t) - 5, 6):
        x, z = t[i], t[i + 1]
        if -545.0 < x < -425.0 and -965.0 < z < -880.0:
            off = math.dist((x, z), tuple(south(x, 0.0)))
            if off < STRIP[1]:
                bad.append("a tree at (%.1f, %.1f) stands in the street or its parking strip" % (x, z))
    return bad


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = os.path.join(args[0] if args else os.path.join(ROOT, "game", "map"), "centrum.json")
    with open(path, encoding="utf-8") as f:
        text = f.read()
    out = json.loads(text)
    if "--check" in argv:
        bad = check(out)
        for b in bad:
            print("  " + b)
        print("karowa_park: " + ("OK" if not bad else "FAIL (%d)" % len(bad)))
        return 1 if bad else 0
    print("karowa_park: " + apply(out))
    with open(path, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
        if text.endswith("\n"):
            f.write("\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
