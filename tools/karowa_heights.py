#!/usr/bin/env python3
"""Karowa's bend at its real heights (F, 2026-12-25: "check that the road and the heights are right on this street").

    python3 -I tools/karowa_heights.py [MAP_DIR]            applies the pass to MAP_DIR/centrum.json (stamp-guarded)
    python3 -I tools/karowa_heights.py --check [MAP_DIR]    verify step `karowaroad` runs it too

Why. Measured every metre against the 1 m survey (GUGiK NMT, data/raw/demo/gugik/nmt1_box), the lower road and
the upper street were within 0.1 to 0.2 m, but the loop between them was not: the 10 m grid blurs the embankment
into it, so it lay up to 0.9 m too low, fell into a 0.7 m hole at (-348, -981) and climbed out again, and the
viaduct's deck stood 1.0 m (lower end) and 0.5 m (upper end) under the real one. The ground's corridors were also
narrower than the roadway (4.6 and 5.3 m against 5.25 m and the kerb), so the asphalt's outer corners stood on the
bank and its middle was drawn up to 0.4 m over the level the cars drive at: wheels sank into the street.

What it writes, only on Karowa's bend (x -430..-285, z -995..-885):
  fills   the loop, the top of the viaduct and the upper street to (-425, -957) on their surveyed level, in corridors
          wider than the roadway; the footways beside them on theirs
  decks   the viaduct's road and walks (landmarks/karowa.gd MK_DECK is the same line; --check compares them)
  aprons  the ground under the deck's two ends
  walls   the footways' retaining walls, their tops moved as much as the footway they hold
  fills   (version 2, 2026-12-26) the ground in the viaduct's two passages, on their floor from wall to wall. The cars
          drive the tunnels' floor there, but the ground was still the blurred 10 m grid, up to 0.9 m over it: a slope
          of paving lay on the right half of the lane

It changes no line, width or index. Runs after karowa_road (whose corridors for the same ways it replaces).
"""
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, ".."))
sys.path.insert(0, HERE)
import karowa_road  # noqa: E402
from karowa_road import bearing, flat, near, pairs  # noqa: E402

KEY = "karowa_heights"
VERSION = 2                     # 2 (2026-12-26): the ground under the viaduct's two passages

# The deck's walk height: (bearing round the ring's centre, height there, rise a degree westwards).
DECK = (16.2, -2.42, 0.0062)
ROAD_SIDE = 6.2                 # the corridors' half width on the loop and the viaduct's top (roadway up to 5.6 m)
STREET_SIDE = 4.4               # the same on the upper street (roadway 3.5 m)
PASS_SIDE = 7.0                 # the passages' (their walls stand 5.95 m out; the drawn ground slopes over 1 m more)
WALL_MIN = 0.25                 # a wall that would hold less than this is laid flat with its footway

# Surveyed levels (x, z, height): the median across the roadway, averaged over 8 m along it.
LOOP = (
    (-340.4, -937.6, -6.66), (-344.6, -941.7, -6.42), (-348.8, -945.9, -6.23), (-352.1, -950.1, -6.04), (-354.6, -953.6, -5.88),
    (-356.2, -955.9, -5.78), (-357.4, -958.5, -5.69), (-358.1, -961.2, -5.63), (-358.4, -964.1, -5.54), (-358.2, -967.1, -5.47),
    (-357.5, -970.0, -5.4), (-356.3, -972.7, -5.35), (-354.7, -975.1, -5.29), (-352.7, -977.3, -5.23), (-350.2, -979.8, -5.15),
    (-347.3, -981.7, -5.06), (-344.1, -983.1, -4.96), (-340.7, -984.0, -4.86), (-337.2, -984.2, -4.76), (-333.4, -983.7, -4.64),
    (-329.8, -982.5, -4.53), (-326.5, -980.6, -4.42), (-323.7, -978.1, -4.32), (-321.3, -975.2, -4.2), (-319.0, -970.8, -4.03),
    (-303.1, -941.9, -2.67), (-301.0, -938.4, -2.53), (-299.1, -933.5, -2.4), (-298.6, -930.4, -2.37), (-298.5, -928.1, -2.42),
)
TOP = (
    (-335.0, -899.3, -1.96), (-338.0, -899.8, -1.93), (-341.3, -900.8, -1.88), (-344.1, -902.3, -1.81), (-346.8, -904.0, -1.72),
    (-349.7, -907.2, -1.55), (-355.8, -916.1, -1.11),
)
# Ends on the grid's own height, which is right from there up.
STREET = (
    (-355.8, -916.1, -1.11), (-370.9, -937.8, -0.18), (-374.8, -943.0, -0.02), (-380.4, -950.8, 0.22), (-383.8, -954.5, 0.38),
    (-386.6, -956.3, 0.48), (-389.9, -958.1, 0.61), (-395.8, -960.5, 0.9), (-401.4, -961.8, 1.17), (-407.3, -962.0, 1.41),
    (-412.2, -961.7, 1.65), (-417.4, -960.4, 1.89), (-425.6, -956.7, 2.36),
)
# The footways, by their fill's first point.
WALKS = (
    (
        (-337.8, -907.3, -2.03), (-340.55, -908.5, -1.95), (-343.3, -909.7, -1.77), (-346.65, -913.35, -1.57), (-350.0, -917.0, -1.34),
        (-353.23, -921.6, -1.13), (-356.46, -926.2, -0.93), (-359.69, -930.8, -0.75), (-362.91, -935.4, -0.58), (-366.14, -940.0, -0.43),
        (-369.37, -944.6, -0.29), (-372.6, -949.2, -0.15), (-375.67, -952.27, -0.02), (-378.73, -955.33, 0.12), (-381.8, -958.4, 0.27),
        (-385.2, -961.7, 0.43), (-388.6, -965.0, 0.56), (-392.0, -968.3, 0.69), (-395.0, -969.5, 0.88), (-399.2, -971.3, 1.08),
        (-402.65, -971.85, 1.29), (-406.1, -972.4, 1.41), (-410.0, -974.4, 1.54), (-413.5, -973.0, 1.66),
    ),  # the upper street, park side
    (
        (-291.0, -923.5, -2.32), (-290.8, -925.7, -2.31), (-291.0, -927.8, -2.3), (-291.8, -930.5, -2.61), (-292.45, -935.1, -2.81),
        (-295.35, -940.3, -3.05), (-298.7, -945.4, -3.1), (-301.94, -950.41, -3.28), (-304.85, -955.65, -3.45), (-307.76, -960.89, -3.66),
        (-310.68, -966.13, -3.86), (-313.59, -971.36, -4.06), (-316.5, -976.6, -4.21), (-318.3, -979.2, -4.36), (-321.2, -982.7, -4.47),
        (-324.8, -985.5, -4.59), (-328.9, -987.5, -4.69), (-332.7, -988.7, -4.78), (-336.6, -989.1, -4.86), (-340.5, -989.0, -4.94),
        (-344.4, -988.2, -5.03), (-349.0, -986.5, -5.14), (-353.5, -983.8, -5.22), (-356.2, -981.9, -5.27), (-358.9, -980.0, -5.3),
        (-361.3, -977.6, -5.32), (-363.3, -974.9, -5.34), (-364.8, -971.9, -5.37), (-365.8, -968.7, -5.44), (-366.2, -965.3, -5.51),
        (-366.0, -961.9, -5.56), (-365.2, -958.6, -5.6), (-363.9, -955.5, -5.67), (-362.0, -952.25, -5.75), (-360.1, -949.0, -5.88),
        (-357.47, -945.63, -6.02), (-354.83, -942.27, -6.17), (-352.2, -938.9, -6.32), (-348.7, -934.67, -6.51), (-345.2, -930.43, -6.71),
        (-341.7, -926.2, -6.91), (-339.2, -923.2, -7.09), (-336.7, -920.2, -7.25), (-334.0, -916.8, -7.4), (-331.5, -913.3, -7.4),
        (-329.4, -909.9, -7.4),
    ),  # the loop, outer
    (
        (-306.3, -933.0, -2.39), (-308.1, -936.55, -2.44), (-309.9, -940.1, -2.58), (-312.62, -944.98, -2.78), (-315.33, -949.87, -3.03),
        (-318.05, -954.75, -3.24), (-320.77, -959.63, -3.44), (-323.48, -964.52, -3.61), (-326.2, -969.4, -3.8), (-328.4, -972.15, -4.0),
        (-330.6, -974.9, -4.19), (-334.4, -976.9, -4.35), (-337.2, -977.4, -4.49), (-340.7, -976.9, -4.64), (-344.6, -974.7, -4.82),
        (-348.1, -971.6, -5.0), (-349.7, -968.2, -5.15), (-350.2, -964.5, -5.3), (-349.1, -960.8, -5.46), (-347.3, -958.1, -5.64),
        (-345.5, -955.4, -5.8), (-343.5, -953.15, -5.95), (-341.5, -950.9, -6.12), (-337.17, -947.53, -6.3), (-332.83, -944.17, -6.52),
        (-328.5, -940.8, -6.75), (-324.17, -937.43, -6.99), (-319.83, -934.07, -7.22), (-315.5, -930.7, -7.43), (-312.8, -927.9, -7.48),
        (-310.1, -925.1, -7.49),
    ),  # the loop, inner
    (
        (-332.2, -891.6, -2.17), (-335.3, -891.4, -2.06), (-338.4, -891.5, -1.83), (-341.2, -892.1, -1.78), (-343.8, -893.1, -1.71),
        (-345.8, -894.6, -1.66), (-349.83, -898.7, -1.58), (-353.85, -902.8, -1.44), (-357.88, -906.9, -1.21), (-361.9, -911.0, -0.96),
        (-365.03, -915.47, -0.72), (-368.16, -919.94, -0.52), (-371.29, -924.41, -0.34), (-374.41, -928.89, -0.15), (-377.54, -933.36, 0.0),
        (-380.67, -937.83, 0.15), (-383.8, -942.3, 0.21),
    ),  # the upper street, east side
)
# Where the two roads under the viaduct run into the loop. The grid held them 0.2 to 0.4 m low and then climbed 14 %
# in three metres. By their fill's first two points.
JOINS = (
    ((-337.6, -934.8, -6.78), (-336.72, -933.14, -6.88), (-335.84, -931.47, -6.96), (-334.95, -929.81, -7.04), (-334.07, -928.15, -7.12),
     (-333.19, -926.48, -7.2), (-332.31, -924.82, -7.28), (-331.43, -923.15, -7.34)),
    ((-337.6, -934.8, -6.78), (-339.0, -936.19, -6.72), (-340.4, -937.57, -6.66)),
    ((-326.03, -928.31, -7.42), (-327.68, -929.24, -7.32), (-329.33, -930.17, -7.22), (-330.99, -931.09, -7.12), (-332.64, -932.02, -7.04),
     (-334.29, -932.95, -6.95), (-335.95, -933.87, -6.86), (-337.6, -934.8, -6.78)),
    ((-335.9, -933.1, -6.88), (-337.6, -934.8, -6.78), (-339.0, -936.2, -6.72)),
)
# The bank outside the loop starts a step beyond the footway's wall. At the old 1.4 m it started before the wall
# (1.7 m out), and the grass stood up in teeth against the wall's face.
OUTER_WALK = (-291.0, -923.5)
OUTER_SIDE = 3.2


def level(line, p):
    """The height of `line` ((x, z, h), ...) at its point nearest to p, and how far off that is."""
    best = (math.inf, None)
    for (ax, az, ah), (bx, bz, bh) in zip(line, line[1:]):
        dx, dz = bx - ax, bz - az
        t = max(0.0, min(1.0, ((p[0] - ax) * dx + (p[1] - az) * dz) / max(dx * dx + dz * dz, 1e-9)))
        d = math.dist(p, (ax + dx * t, az + dz * t))
        if d < best[0]:
            best = (d, ah + (bh - ah) * t)
    return best[1], best[0]


def deck_y(p):
    a = max(10.0, min(94.0, bearing(p)))
    return round(DECK[1] + (a - DECK[0]) * DECK[2], 2)


def corridors():
    """Each line as two halves with flat ends (no round cap over the deck or the pit) and a whole one inside them,
    which closes the wedge two halves leave outside a bend."""
    out = []
    for line, side in ((LOOP, ROAD_SIDE), (TOP, ROAD_SIDE), (STREET, STREET_SIDE)):
        for part, l, r in ((line, side, 0.05), (line, 0.05, side), (line[2:-2], side, side)):
            out.append({"p": flat([v[:2] for v in part]), "h": [v[2] for v in part], "l": l, "r": r, "k": "road", "s": 1})
    return out


def passages(out):
    """The passages' corridors, on their tunnels' own floor: two halves with flat ends, so none reaches past the arches."""
    fills = []
    for pc in out["tunnels"]["pieces"]:
        p = pairs(pc["p"])
        if any(near(p[0], a) and near(p[-1], b) for a, b in karowa_road.PASSES):
            for l, r in ((PASS_SIDE, 0.05), (0.05, PASS_SIDE)):
                fills.append({"p": list(pc["p"]), "h": list(pc["h"]), "l": l, "r": r, "k": "road", "s": 1})
    return fills


def _replaced(f):
    """karowa_road's own corridors on these ways (its LOOP_LEVEL, WEST_LEVEL and the first two of CORRIDORS)."""
    if f.get("k") != "road" or not f.get("s") or "rp" in f:
        return False
    first = f["p"][:2]
    ours = [karowa_road.LOOP_LEVEL[i] for i in (0, 1)] + [karowa_road.WEST_LEVEL[i] for i in (0, 1)] + [karowa_road.CORRIDORS[0][0][0]]
    return any(near(first, v[:2]) for v in ours) and len(f["h"]) > 4


def _join(out, line):
    return next(f for f in out["fills"] if "p" in f and len(f["p"]) == 2 * len(line) and near(f["p"][:2], line[0][:2]) and near(f["p"][2:4], line[1][:2]))


def apply(out, map_dir=None):
    if out.get(KEY, {}).get("v") == VERSION:
        return "already applied"
    if karowa_road.KEY not in out:
        return "no Karowa bridge on this map"
    done = _bend(out) if KEY not in out else "the bend as it was"
    out["fills"] += passages(out)
    out[KEY] = {"v": VERSION}
    return "%s, passages %d" % (done, len(passages(out)))


def _bend(out):
    """Version 1: the loop, the deck, the upper street and what stands beside them."""
    n = {"decks": 0, "aprons": 0, "walks": 0, "walls": 0}
    dk = karowa_road.find_way(out["roads"], "deck")["dk"]
    for pc in out["decks"]["pieces"]:
        if pc.get("g") == dk:
            pc["h"] = [deck_y(p) for p in pairs(pc["p"])]
            n["decks"] += 1
    for a in out["aprons"]:
        if near(a["p"][:2], (-299.09, -924.14)) or near(a["p"][:2], (-331.0, -899.44)):
            a["h"] = deck_y(LOOP[-1][:2] if a["p"][0] > -315.0 else TOP[0][:2])
            n["aprons"] += 1
    was = []
    for line in WALKS:
        f = next(f for f in out["fills"] if f.get("k") == "path" and near(f["p"][:2], line[0][:2]) and near(f["p"][2:4], line[1][:2]))
        was.append([(p[0], p[1], h) for p, h in zip(pairs(f["p"]), f["h"])])
        f["h"][:len(line)] = [v[2] for v in line]
        if near(line[0][:2], OUTER_WALK):
            f["r"] = OUTER_SIDE
        n["walks"] += 1
    for w in out["walls"]:
        if w["k"] != "concrete" or not (-430.0 < w["p"][0] < -285.0 and -995.0 < w["p"][1] < -885.0):
            continue
        top = list(w["t"])
        for i, p in enumerate(pairs(w["p"])):
            for old, line in zip(was, WALKS):
                h, d = level(old, p)
                if d < 4.0 and abs(h - w["t"][i]) < 0.12:
                    moved = level(line, p)[0] - h if level(line, p)[1] < 4.0 else 0.0
                    top[i] = round(max(w["t"][i] + moved, w["b"][i] + 0.02 if w["t"][i] + moved < w["b"][i] + WALL_MIN else -1e9), 2)
                    break
        if top != w["t"]:
            w["t"] = top
            n["walls"] += 1
    for f in out["fills"]:
        if f.get("rp") == "karowa_m336_m900":
            f["h"] = [round(level(TOP, p)[0], 2) for p in pairs(f["p"])]
    for line in JOINS:
        _join(out, line)["h"] = [v[2] for v in line]
    keep = [f for f in out["fills"] if not _replaced(f)]
    n["fills"] = "%d for %d" % (len(corridors()), len(out["fills"]) - len(keep))
    out["fills"] = keep + corridors()
    return ", ".join("%s %s" % kv for kv in n.items())


def check(out):
    bad = []
    if out.get(KEY, {}).get("v") != VERSION:
        return ["the pass is not applied"]
    for c in corridors():
        if c not in out["fills"]:
            bad.append("a corridor from %s is not in the map" % c["p"][:2])
    under = passages(out)
    if len(under) != 2 * len(karowa_road.PASSES) or any(c not in out["fills"] for c in under):
        bad.append("the ground under the viaduct is not on its passages' floor")
    # A roadway corner outside its corridor stands on the bank, and the asphalt is drawn over the driving level.
    for name, side in (("loop", ROAD_SIDE), ("top", ROAD_SIDE)):
        r = karowa_road.find_way(out["roads"], name)
        if max(r["wv"]) * 0.5 + 0.4 > side:
            bad.append("the %s's corridor is narrower than its roadway" % name)
    for line in JOINS:
        if _join(out, line)["h"] != [v[2] for v in line]:
            bad.append("the road under the viaduct lost its level at %s" % (line[0][:2],))
    for name, line in (("loop", LOOP), ("top", TOP), ("street", STREET)):
        for a, b in zip(line, line[1:]):
            if not -0.03 <= (b[2] - a[2]) / math.dist(a[:2], b[:2]) <= 0.09:
                bad.append("the %s is not one steady climb at %s" % (name, a[:2]))
    for end, line in ((LOOP[-1], "loop"), (TOP[0], "top")):
        if abs(deck_y(end[:2]) - end[2]) > 0.06:
            bad.append("the %s meets the deck with a step" % line)
    with open(os.path.join(ROOT, "game/scripts/landmarks/karowa.gd"), encoding="utf-8") as f:
        m = re.search(r"MK_DECK := Vector3\(([\d.]+), (-?[\d.]+), ([\d.]+)\)", f.read())
    if not m or tuple(float(v) for v in m.groups()) != DECK:
        bad.append("karowa.gd MK_DECK is not the deck's line %s" % (DECK,))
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
        print("karowa_heights: " + ("OK" if not bad else "FAIL (%d)" % len(bad)))
        return 1 if bad else 0
    print("karowa_heights: " + apply(out, os.path.dirname(path)))
    with open(path, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
        if text.endswith("\n"):
            f.write("\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
