#!/usr/bin/env python3
"""Karowa's two roads at Wiadukt Markiewicza at their real width (F, 2026-12-22: "make the bridge more exact").

    python3 -I tools/karowa_road.py [MAP_DIR]            applies the pass to MAP_DIR/centrum.json (stamp-guarded)
    python3 -I tools/karowa_road.py --check [MAP_DIR]    verify step `karowaroad` (with karowa_heights.py's)

Why. OpenStreetMap gives these ways no width, so the bake drew the loop and the viaduct 5.5 m wide and
the lower road 7 m. The survey (Marecki) has an 11.20 m roadway between two pavements on the viaduct, and
the 2023 orthophoto measures the same 11.2 m there, 9.5 to 10.5 m round the loop and about 10.5 m on the lower
road, whose OSM line runs near its outer kerb instead of in its middle (docs/landmarks/specs/wiadukt_markiewicza.md
"Ground"). The two one-way passages under the viaduct keep their lines (the arches stand on them) and get a
6 m roadway between the walks. Inside the loop (the pit) and in front of the outer face (the forecourt) the
real street is one sheet of setts, not two thin arms.

What it writes, only on the ways listed in WAYS (all of them Karowa or the viaduct, x -360..-270, z -985..-880):
  roads      per-vertex width and centre offset (`wv`, `cv`), the lines themselves untouched
  tunnels    the two passages' road, corridor and frame widths
  kerbs      cut from the new ribbons' edges, left out inside each other and inside the two sheets
  markings   the double centre line (no dashes), the pit's hatched wedge, the forecourt's lines, the zebra's
             length; the edge lines the real setts don't have end where the setts begin
  graph      lane width and offset of the same ways' edges (nodes and lines untouched)
  decks, fills, aprons, guards   as wide as the new roadway
  asphalt_fills   the pit and the forecourt
  lamps, trees3d  what would stand in the new roadway, moved behind its kerb
The forecourt's row of cars is hand-kept in game/data/road_objects.json (point_fixes "karowa_forecourt").

The model of the viaduct (game/scripts/landmarks/karowa.gd, MK_KERB) and the setts (ground.gdshader KR_LINE,
printed by --setts) use the same numbers; --check compares them.

tools/bake_osm.py runs `apply` after road_profiles. Then tools/bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, ".."))
KEY = "karowa_road"
VERSION = 1

C = (-336.0, -939.0)            # the ring's centre (landmarks/shared.gd MK_C)
RING_OUT = 50.4                 # MK_OUT
ARCH = (37.9, 68.3)             # MK_ARCH: the passages' bearings
DECK_W = 11.2                   # the survey's roadway on the viaduct
LOOP_W = 10.5
STREET_W = 7.0                  # Karowa above the viaduct, west of this pass's box (unchanged)
LOWER = (10.2, 1.9)             # the lower road: width, centre to the right of its line (towards the viaduct)
PASS_W = 6.0
ARM_W = 6.4                     # the one-way lane round the forecourt
PART = 4                        # pieces of a line of setts the shader measures behind one box test
DOUBLE = 0.17                   # the double line's halves this far off the centre
# The ways by their first and last points: name -> (start, end, ((width, offset) at the start, at the end)).
WAYS = {
    "loop": ((-337.6, -934.8), (-298.5, -928.1), ((LOOP_W, 0.0), (DECK_W, 0.0))),
    "deck": ((-298.5, -928.1), (-335.0, -899.3), ((DECK_W, 0.0), (DECK_W, 0.0))),
    "top": ((-335.0, -899.3), (-355.8, -916.1), ((DECK_W, 0.0), (STREET_W, 0.0))),
    "pit_w": ((-337.6, -934.8), (-325.2, -911.4), ((PASS_W, 0.0), (PASS_W, 0.0))),
    "pit_e": ((-312.8, -920.9), (-337.6, -934.8), ((PASS_W, 0.0), (PASS_W, 0.0))),
    "arm_e": ((-282.9, -907.2), (-296.3, -908.2), ((ARM_W, 0.0), (PASS_W, 0.0))),
    "arm_w": ((-317.1, -892.1), (-282.9, -907.2), ((PASS_W, 0.0), (ARM_W, 0.0))),
    "low_n": ((-293.0, -974.5), (-280.4, -949.5), ((STREET_W, 0.0), LOWER)),
    "low": ((-280.4, -949.5), (-282.9, -907.2), (LOWER, LOWER)),
}
PASSES = (((-296.3, -908.2), (-312.8, -920.9)), ((-325.2, -911.4), (-317.1, -892.1)))
# Where the cars drive (metres right of the way's line), for the edges whose lane centre would step aside.
OFFSETS = (
    ((-278.1, -1060.7), (-293.0, -974.5), 1.0),    # Karowa's one-way half, coming down
    ((-293.0, -974.5), (-280.4, -949.5), 2.7), ((-280.4, -949.5), (-293.0, -974.5), 1.1),
    ((-280.4, -949.5), (-282.9, -907.2), 3.15),
    ((-298.5, -928.1), (-335.0, -899.3), 2.5), ((-335.0, -899.3), (-298.5, -928.1), 2.4),
)
# The loop along its length (metres from the pit): width, centre to the right (inwards). Its far side is
# narrower and lies inside its OSM line, as on the photo, and keeps off the footway round it.
LOOP = ((0.0, LOOP_W, 0.0), (28.0, LOOP_W, 0.0), (42.0, 9.4, 0.8), (122.0, 9.4, 0.8), (138.5, DECK_W, 0.0))
CHAINS = (("loop", "deck", "top"), ("low_n", "low", None))  # ways whose edges run on into each other


# --- geometry ------------------------------------------------------------------------------

def pairs(p):
    return list(zip(p[0::2], p[1::2]))


def flat(pts, nd=2):
    return [round(v, nd) for p in pts for v in p]


def near(a, b, r=0.15):
    return math.hypot(a[0] - b[0], a[1] - b[1]) < r


def polar(r, deg):
    a = math.radians(deg)
    return (C[0] + r * math.cos(a), C[1] + r * math.sin(a))


def bearing(p):
    return math.degrees(math.atan2(p[1] - C[1], p[0] - C[0]))


def radius(p):
    return math.hypot(p[0] - C[0], p[1] - C[1])


def cum(pts):
    s = [0.0]
    for a, b in zip(pts, pts[1:]):
        s.append(s[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
    return s


def ease(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3.0 - 2.0 * t)


def offset(pts, off, before=None, after=None):
    """pts moved off[i] metres to its right (map_builder.gd _offset_var, so the kerb is the asphalt's edge).
    before/after: the line's next point past each end, so a way's edge meets the next way's."""
    out = []
    n = len(pts)
    for i, p in enumerate(pts):
        def unit(a, b):
            d = math.hypot(b[0] - a[0], b[1] - a[1])
            return ((b[0] - a[0]) / d, (b[1] - a[1]) / d)
        back = unit(pts[i - 1], p) if i else unit(before, p) if before else unit(p, pts[1])
        ahead = unit(p, pts[i + 1]) if i < n - 1 else unit(p, after) if after else back
        r0, r1 = (-back[1], back[0]), (-ahead[1], ahead[0])
        m = (r0[0] + r1[0], r0[1] + r1[1])
        d = math.hypot(*m) or 1.0
        m = (m[0] / d, m[1] / d)
        k = off[i] / max(m[0] * r1[0] + m[1] * r1[1], 0.5)
        out.append((p[0] + m[0] * k, p[1] + m[1] * k))
    return out


def inside(p, ring):
    hit = False
    for a, b in zip(ring, ring[1:] + ring[:1]):
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            hit = not hit
    return hit


def dense(pts, step=0.25):
    out = []
    for a, b in zip(pts, pts[1:]):
        n = max(1, math.ceil(math.hypot(b[0] - a[0], b[1] - a[1]) / step))
        out += [(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n) for k in range(n)]
    return out + [pts[-1]]


def thin(pts, tol=0.02):
    """Douglas-Peucker."""
    if len(pts) < 3:
        return pts
    a, b = pts[0], pts[-1]
    d = math.hypot(b[0] - a[0], b[1] - a[1])
    best, at = -1.0, 0
    for i in range(1, len(pts) - 1):
        p = pts[i]
        e = abs((b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])) / d if d > 1e-6 else math.hypot(p[0] - a[0], p[1] - a[1])
        if e > best:
            best, at = e, i
    if best < tol:
        return [a, b]
    return thin(pts[:at + 1], tol)[:-1] + thin(pts[at:], tol)


def runs_outside(pts, rings, min_len=0.6):
    """The stretches of pts outside every ring."""
    out, cur = [], []
    for p in dense(pts):
        if any(inside(p, r) for r in rings):
            if len(cur) > 1:
                out.append(cur)
            cur = []
        else:
            cur.append(p)
    if len(cur) > 1:
        out.append(cur)
    return [thin(r) for r in out if cum(r)[-1] >= min_len]


# --- the plan --------------------------------------------------------------------------------

def ribbon(name, pts):
    """The way's width and centre offset at each of its points."""
    (w0, c0), (w1, c1) = WAYS[name][2]
    s = cum(pts)
    L = s[-1]
    ws, cs = [], []
    for v in s:
        if name == "loop":
            k = max(i for i in range(len(LOOP) - 1) if LOOP[i][0] <= v + 1e-6)
            (s0, a0, b0), (s1, a1, b1) = LOOP[k], LOOP[k + 1]
            t = ease((v - s0) / (s1 - s0))
            ws.append(round(a0 + (a1 - a0) * t, 3))
            cs.append(round(b0 + (b1 - b0) * t, 3))
            continue
        t = ease(v / L)
        ws.append(round(w0 + (w1 - w0) * t, 3))
        cs.append(round(c0 + (c1 - c0) * t, 3))
    return ws, cs


def edges(pts, ws, cs, before=None, after=None):
    left = offset(pts, [c - w * 0.5 for w, c in zip(ws, cs)], before, after)
    right = offset(pts, [c + w * 0.5 for w, c in zip(ws, cs)], before, after)
    return left, right


def way_edges(ways, name):
    """The way's edges, mitred into the way before it and after it."""
    before = after = None
    for ch in CHAINS:
        if name in ch:
            k = ch.index(name)
            before = ways[ch[k - 1]][1][-2] if k else None
            after = ways[ch[k + 1]][1][1] if k < 2 and ch[k + 1] else None
    _, pts, ws, cs = ways[name]
    return edges(pts, ws, cs, before, after)


def pit_ring(ways):
    """The sheet of setts inside the loop: from the loop's end, as wide as it is, to the inner face, from
    the far kerb of one passage to the far kerb of the other. Its first and last sides are kerbs."""
    left, right = way_edges(ways, "loop")
    half = math.degrees(PASS_W * 0.5 / 29.6)
    b0, b1 = ARCH[0] - half, ARCH[1] + half
    return [right[0]] + [polar(29.6, b0 + (b1 - b0) * k / 10.0) for k in range(11)] + [left[0]]


def forecourt_ring(ways):
    """The sheet in front of the outer face: arch to arch, out to the middle of the one-way lane."""
    return [polar(50.6, b) for b in range(36, 69, 4)] + ways["arm_w"][1][1:] + ways["arm_e"][1][1:-1]


def find_way(roads, name):
    a, b = WAYS[name][:2]
    for r in roads:
        p = pairs(r["p"])
        if near(p[0], a) and near(p[-1], b) and r.get("name") in ("Karowa", "Wiadukt Markiewicza"):
            return r
    raise SystemExit("karowa_road: way %s not found (%s to %s)" % (name, a, b))


def plan(out):
    ways = {}
    for name in WAYS:
        r = find_way(out["roads"], name)
        pts = pairs(r["p"])
        ways[name] = (r, pts) + ribbon(name, pts)
    return ways


def apply(out, map_dir=None):
    if KEY in out:
        return "already applied"
    if not any(r.get("name") == "Wiadukt Markiewicza" for r in out["roads"]):
        return "no Karowa bridge on this map"  # (a test's scratch bake: tools/corner_rules_test.py)
    ways = plan(out)
    rings = {}
    for name, (r, pts, ws, cs) in ways.items():
        l, rt = way_edges(ways, name)
        rings[name] = l + rt[::-1]
    sheets = [pit_ring(ways), forecourt_ring(ways)]
    n = {}
    n["kerbs"] = _kerbs(out, ways, rings, sheets)
    for name, (r, pts, ws, cs) in ways.items():
        r["wv"], r["cv"] = ws, cs
        r["w"] = round(max(ws), 2)
    n["marks"] = _markings(out, ways)
    n["edges"] = _graph(out, ways)
    _tunnels(out)
    n["bridge"] = _bridge(out, ways)
    n["path"] = _lower_path(out)
    n["level"] = _loop_level(out)
    # `g`: laid on the ground grid's own triangles (map_builder.gd), or the pit's grass cuts through.
    out["asphalt_fills"] += [{"p": flat(s), "g": 1} for s in sheets]
    # The grass bed between the pit's old two arms: the real pit is one sheet of setts.
    out["medians"] = [v for v in out["medians"] if not any(near(v["s"][i:i + 2], (-333.0, -929.43)) for i in range(0, len(v["s"]) - 1, 2))]
    # The deck's walks are small grey setts, not the city's pale slabs (Mapillary 170408941629760).
    for q in out["paths"]:
        if q["k"] == "foot" and "dk" in q and all(29.0 < math.dist(v, C) < 50.4 for v in pairs(q["p"])):
            q["tone"] = "#99958e"
    n["moved"] = _clear(out, ways)
    out[KEY] = dict({"v": VERSION}, **n)
    return ", ".join("%s %s" % kv for kv in n.items())


def _kerbs(out, ways, rings, sheets):
    """The old kerbs of these ways out, the new ribbons' edges in (the road on a kerb's left)."""
    old = 0
    keep = []
    lines = [pts for _, pts, _, _ in ways.values()]
    ends = [(-355.8, -916.1), (-293.0, -974.5)]
    for k in out["kerbs"]:
        p = pairs(k["p"])
        d = [min(_dist(q, ln) for ln in lines) for q in (p[0], p[len(p) // 2], p[-1])]
        box = all(-364 < q[0] < -268 and -990 < q[1] < -878 for q in (p[0], p[-1]))
        if box and max(d) < 4.6:
            old += 1
            continue
        if min(d) < 4.6 and box is False:
            # The street's own kerbs beyond: they start where the new ones end.
            p = [q for q in p if not any(_dist(q, ln) < 4.3 and not any(near(q, e, 5.0) for e in ends) for ln in lines)] or p
        keep.append(k)
    new = []
    for name, (r, pts, ws, cs) in ways.items():
        others = [v for k, v in rings.items() if k != name] + sheets
        l, rt = way_edges(ways, name)
        for ln in (rt, l[::-1]):
            for run in runs_outside(ln, others):
                k = {"p": flat(run)}
                if "dk" in r:
                    k["dk"] = r["dk"]
                new.append(k)
    pit = sheets[0]
    new += [{"p": flat([pit[1], pit[0]])}, {"p": flat([pit[-1], pit[-2]])}]
    out["kerbs"] = keep + new
    return "%d->%d" % (old, len(new))


def _dist(q, line):
    best = 1e9
    for a, b in zip(line, line[1:]):
        dx, dz = b[0] - a[0], b[1] - a[1]
        t = max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dz) / (dx * dx + dz * dz)))
        best = min(best, math.hypot(q[0] - a[0] - dx * t, q[1] - a[1] - dz * t))
    return best


def _markings(out, ways):
    marks = []
    gone = 0
    starts = {tuple(WAYS[k][0]) for k in ("loop", "deck", "low_n", "low")}
    for m in out["markings"]:
        p = pairs(m["p"])
        if m["k"] == "lane" and p[0] in starts and p[0] != (-293.0, -974.5):
            gone += 1
            marks.append(None)
            continue
        if m["k"] == "lane" and p[0] == (-293.0, -974.5) and p[-1][1] > -920:
            gone += 1  # the lower road's centre line, both of its ways
            marks.append(None)
            continue
        if m["k"] == "lane" and near(p[0], (-335.0, -899.3)):
            # The dashes start where the setts end.
            m["p"] = flat([(-355.8, -916.1)] + [q for q in p if q[0] < -355.9])
        elif m["k"] == "edge" and any(near(p[i], e, 0.05) for i in (0, -1) for e in ((-335.5, -896.2), (-334.5, -902.4))):
            m["p"] = flat([q for q in p if q[0] < -356.5])
        elif m["k"] == "edge" and near(p[0], (-295.8, -973.1), 0.05):
            gone += 1
            marks.append(None)
            continue
        elif m["k"] == "edge" and near(p[0], (-280.2, -905.6), 0.05):
            m["p"] = flat([q for q in p if q[1] < -977.0])
        marks.append(m)
    add = []

    def line(k, pts, dk=None, hatch=False):
        m = {"k": k, "p": flat(thin(pts))}
        if hatch:
            m["hatch"] = 1
        if dk is not None:
            m["dk"] = dk
        add.append(m)

    # The double centre line (3D view, Mapillary 170408941629760), on the middle of the new roadway.
    for name in ("loop", "deck", "top", "low_n", "low"):
        r, pts, ws, cs = ways[name]
        for s in (-DOUBLE, DOUBLE):
            ln = offset(pts, [c + s for c in cs])
            if name == "loop":  # it opens into the pit's wedge
                ln = [q for q in dense(ln, 1.0) if not near(q, (-337.6, -934.8), 5.5)]
            if name == "low":
                ln = [q for q in dense(ln, 1.0) if not near(q, (-282.9, -907.2), 4.0)]
            line("centre", ln, r.get("dk"))
    # The pit's hatched wedge: its tip up the loop, its foot round the pier's walk (Mapillary 216494163335177).
    tip = (-338.6, -936.6)
    a, b = polar(26.0, 46.5), polar(26.0, 59.7)
    line("centre", [tip, a])
    line("centre", [tip, b])
    n = 12
    for k in range(2, n):
        t = k / n
        p = (tip[0] + (a[0] - tip[0]) * t, tip[1] + (a[1] - tip[1]) * t)
        q = (tip[0] + (b[0] - tip[0]) * min(1.0, t + 0.06), tip[1] + (b[1] - tip[1]) * min(1.0, t + 0.06))
        line("edge", [p, q], hatch=True)
    # The forecourt: the bays' outer line, the hatched ends, the solid pair that turns into the east arch.
    line("lane", [polar(59.4, d) for d in range(60, 27, -2)])
    for d0, d1, turn in ((42.4, 45.4, 1.0), (62.2, 65.0, -1.0)):
        line("edge", [polar(53.4, d0 if turn > 0 else d1), polar(59.0, d1 if turn > 0 else d0)], hatch=True)
        line("edge", [polar(53.4, d1 if turn > 0 else d0), polar(59.0, d1 if turn > 0 else d0)], hatch=True)
        for k in range(4):
            r0 = 54.2 + k * 1.2
            t = (r0 - 53.4) / 5.6
            near_d = d1 if turn > 0 else d0
            far_d = (d0 if turn > 0 else d1) + (near_d - (d0 if turn > 0 else d1)) * t
            line("edge", [polar(r0, far_d), polar(r0 + 0.5, near_d)], hatch=True)
    line("centre", [polar(r, d) for r, d in ((51.5, 42.0), (54.5, 40.6), (57.0, 38.0), (58.8, 34.0), (59.6, 29.5), (59.8, 25.5))])
    # The new lines take the old ones' places first: furniture and boarding owners name markings by index.
    n_add = len(add)
    marks = [m if m is not None else add.pop(0) for m in marks]
    out["markings"] = marks + add
    # The zebra at the west arch crosses the whole new roadway.
    for q in out["paths"]:
        if q["k"] == "zebra" and near(q["p"][:2], (-318.5, -888.7), 0.3):
            q["p"] = [-319.0, -888.45, -313.2, -891.3]
            q["w"] = 3.2
    return "-%d+%d" % (gone, n_add)


def _graph(out, ways):
    n = 0
    for e in out["graph"]["edges"]:
        p = pairs(e["p"])
        for name, (r, pts, ws, cs) in ways.items():
            fwd = near(p[0], pts[0]) and near(p[-1], pts[-1])
            back = near(p[0], pts[-1]) and near(p[-1], pts[0])
            if not (fwd or back) or e.get("name") != r["name"]:
                continue
            w, c = sum(ws) / len(ws), sum(cs) / len(cs)
            if name == "top":
                w = 8.6
            if r["oneway"]:
                e["lw"], e["o"] = round(w, 2), round(c, 2)
            else:
                e["lw"] = round(w * 0.5, 2)
                e["o"] = round(w * 0.25 + (c if fwd else -c), 2)
            n += 1
        for a, b in PASSES:
            if near(p[0], a) and near(p[-1], b):
                e["lw"] = PASS_W
                n += 1
    # The lanes run on from way to way without a step (road_truth R3, lane_changes): where the road widens
    # the cars keep nearer the middle than the wide lane's centre.
    for e in out["graph"]["edges"]:
        p = pairs(e["p"])
        for a, b, o in OFFSETS:
            if near(p[0], a) and near(p[-1], b) and e.get("name") in ("Karowa", "Wiadukt Markiewicza"):
                e["o"] = o
    return n


def _tunnels(out):
    t = out["tunnels"]
    half = PASS_W * 0.5 + 0.2
    for r in t["roads"]:
        p = pairs(r["p"])
        if any(near(p[0], a) and near(p[-1], b) for a, b in PASSES):
            r["w"] = PASS_W
    for pc in t["pieces"]:
        p = pairs(pc["p"])
        if any(near(p[0], a) and near(p[-1], b) for a, b in PASSES):
            pc["l"] = pc["r"] = half
    for f in t["frames"]:
        if any(near(f["c"], q) for pq in PASSES for q in pq):
            f["w"] = 2.0 * half
    for a in out["aprons"]:
        p = pairs(a["p"])
        if -300 < p[0][0] < -298 and -912 < p[0][1] < -909 or any(near(p[0], q, 6.0) for pq in PASSES for q in pq) and a["l"] == 2.0:
            a["l"] = a["r"] = half


# Ground levelled under the wider road where the slope beside the old one would cover it: the line, its
# heights (the road's own), and the reach left and right of travel. Two one-sided halves have no round
# end (map_builder.gd _fill_base), so the west one stops where the slope across the road is least.
CORRIDORS = (
    ([(-349.3, -906.8), (-353.4, -912.6), (-355.8, -916.1), (-358.1, -919.4), (-360.7, -923.1)], [-1.61, -1.3, -1.16, -1.05, -0.98], 6.8, 0.05),
    ([(-349.3, -906.8), (-353.4, -912.6), (-355.8, -916.1), (-358.1, -919.4), (-360.7, -923.1)], [-1.61, -1.3, -1.16, -1.05, -0.98], 0.05, 6.8),
    ([(-277.2, -940.7), (-276.0, -935.1), (-275.6, -930.0), (-275.5, -925.3), (-275.9, -923.45)], [-9.94, -9.78, -9.6, -9.41, -9.32], 0.05, 7.6),
    ([(-335.9, -933.1), (-337.6, -934.8), (-339.0, -936.2)], [-7.18, -7.13, -6.92], 7.0, 5.4),
)

# The loop's own level round its north-east side (x, z, height): beside the bank the 10 m grid tears
# into the wider road (road_profiles --scan). It lies 0.2 m over the outer footway, whose level and wall stay:
# lifting those instead stands the grass in teeth before the wall.
LOOP_LEVEL = (
    (-337.2, -984.2, -4.86), (-333.4, -983.7, -4.93), (-329.8, -982.5, -5.04),
    (-326.5, -980.6, -5.12), (-323.7, -978.1, -5.1), (-321.3, -975.2, -4.99), (-319.0, -970.8, -4.8), (-317.0, -967.2, -4.54),
    (-315.0, -963.6, -4.2), (-313.0, -960.0, -3.84), (-311.1, -956.3, -3.56), (-309.1, -952.7, -3.36), (-307.1, -949.1, -3.16),
    (-305.1, -945.5, -2.95), (-303.1, -941.9, -2.82), (-301.0, -938.4, -2.84), (-299.1, -933.5, -2.99), (-298.6, -930.4, -3.22),
    (-298.5, -928.1, -3.47),
)
# The same from the pit up its west side, where the outer footway's bank lay 0.6 m high on the road's edge.
WEST_LEVEL = (
    (-340.4, -937.6, -6.69), (-344.6, -941.7, -6.43), (-348.8, -945.9, -6.21), (-352.1, -950.1, -6.03), (-354.6, -953.6, -5.88),
    (-356.2, -955.9, -5.78), (-357.4, -958.5, -5.68), (-358.1, -961.2, -5.6), (-358.4, -964.1, -5.54), (-358.2, -967.1, -5.46),
)


def _loop_level(out):
    """The loop's roadway lies on its own level, and the footway inside it comes down with it."""
    q = [v[:2] for v in LOOP_LEVEL]
    hs = [v[2] for v in LOOP_LEVEL]

    def level(p, h):
        best = (7.5, None)
        for i, (a, b) in enumerate(zip(q, q[1:])):
            dx, dz = b[0] - a[0], b[1] - a[1]
            t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / (dx * dx + dz * dz)))
            d = math.dist(p, (a[0] + dx * t, a[1] + dz * t))
            if d < best[0]:
                best = (d, hs[i] + (hs[i + 1] - hs[i]) * t)
        return h if best[1] is None else round(best[1] - 0.05, 2)
    n = 0
    for f in out["fills"]:
        if f.get("k") == "path" and near(f["p"][:2], (-306.3, -933.0)):
            f["h"] = [level(p, h) for p, h in zip(pairs(f["p"]), f["h"])]
            n += 1
        elif f.get("k") == "path" and near(f["p"][:2], (-291.0, -923.5)):
            # The outer one only where it stood over the road, by the deck's end. Its ground moves out with
            # the footway (_lower_path), or the slabs' far edge hangs over the bank and the bank shows through.
            for was, now in (((-293.2, -934.7), (-292.45, -935.1)), ((-296.1, -939.9), (-295.35, -940.3)),
                             ((-299.0, -945.2), (-298.7, -945.4))):
                f["p"] = flat([now if math.dist(p, was) < 0.3 else p for p in pairs(f["p"])])
            f["h"] = [min(h, level(p, h + 0.05)) for p, h in zip(pairs(f["p"]), f["h"])]
            n += 1
    # Two halves have no round caps to reach past the ends, but no round joins either: outside each bend a
    # wedge kept the grid (a 0.36 m step, check_drive). A whole one, kept off both ends, fills those.
    for line, l, r in ((LOOP_LEVEL, 4.6, 5.9), (WEST_LEVEL, 5.3, 5.3)):
        for part, a, b in ((line, l, 0.05), (line, 0.05, r), (line[1:-2], 4.6, 4.6)):
            out["fills"].append({"p": flat([v[:2] for v in part]), "h": [v[2] for v in part], "l": a, "r": b, "k": "road", "s": 1})
    return n


def _bridge(out, ways):
    """The deck's piece, the guard lines on the roadway's edges and the ground's corridors."""
    deck = ways["deck"][0]
    half = round(DECK_W * 0.5 + 0.2, 2)
    n = 0
    for pc in out["decks"]["pieces"]:
        if pc["k"] == "road" and pc.get("g") == deck["dk"]:
            pc["l"] = pc["r"] = half
            n += 1
    for a in out["aprons"]:
        if a["l"] == 3.15 and (near(a["p"][:2], (-299.09, -924.14)) or near(a["p"][:2], (-331.0, -899.44))):
            a["l"] = a["r"] = half
    left, right = way_edges(ways, "deck")
    for g in out["guards"]:
        if g.get("dk") != deck["dk"]:
            continue
        p = pairs(g["p"])
        inner = radius(p[0]) < 40.0
        ln = right if radius(right[3]) < 40.0 else left
        if not inner:
            ln = left if ln is right else right
        ln = ln[1:-1]
        if (p[0][0] - p[-1][0]) * (ln[0][0] - ln[-1][0]) < 0:
            ln = ln[::-1]
        g["p"] = flat(ln)
        n += 1
    lines = {k: ways[k][1] for k in WAYS}
    for f in out["fills"]:
        if f.get("k") != "road":
            continue
        p = pairs(f["p"])
        if not (-364 < p[0][0] < -268 and -990 < p[0][1] < -878):
            continue
        for name, ln in lines.items():
            if max(_dist(q, ln) for q in p) > 0.3:
                continue
            w, c = max(ways[name][2]), max(ways[name][3], key=abs)
            along = (p[-1][0] - p[0][0]) * (ln[-1][0] - ln[0][0]) + (p[-1][1] - p[0][1]) * (ln[-1][1] - ln[0][1]) >= 0
            c = c if along else -c
            if f["l"] > 1.0:
                f["l"] = max(f["l"], round(w * 0.5 - c + 0.6, 2))
            if f["r"] > 1.0:
                f["r"] = max(f["r"], round(w * 0.5 + c + 0.6, 2))
            n += 1
            break
    out["fills"] += [{"p": flat(p), "h": h, "l": l, "r": r, "k": "road", "s": 1} for p, h, l, r in CORRIDORS]
    # The bake's one pier under this deck stood in the east passage; the model has the real piers.
    out["decks"]["piers"] = [p for p in out["decks"]["piers"] if radius(p["c"]) > RING_OUT or not 12.0 < bearing(p["c"]) < 92.0]
    return n


def _lower_path(out):
    """The footway and its low wall between the lower road and the embankment step back from the new kerb."""
    n = 0
    lim = RING_OUT + 1.3

    def back(q):
        r = radius(q)
        if not (52.0 < r < 58.0 and -20.0 < bearing(q) < 34.0):
            return q
        r1 = r - 1.9 if bearing(q) < 12.0 else max(lim, r - 1.9)
        return (C[0] + (q[0] - C[0]) * r1 / r, C[1] + (q[1] - C[1]) * r1 / r)
    for q in out["paths"]:
        if q["k"] == "foot" and near(q["p"][:2], (-293.0, -912.8)):
            q["p"] = flat([back(p) for p in pairs(q["p"])], 1)
            n += 1
    # The loop's outer footway steps clear of the deck's wider end.
    for q in out["paths"]:
        if q["k"] == "foot" and near(q["p"][:2], (-291.0, -923.5)):
            p = pairs(q["p"])
            i = next(k for k, v in enumerate(p) if near(v, (-293.2, -934.7)))
            p[i:i + 1] = [(-292.5, -935.1), (-296.3, -942.1), (-298.8, -945.3)]
            q["p"] = flat(p, 1)
            n += 1
    for w in out["walls"]:
        if near(w["p"][:2], (-286.44, -911.6)):
            w["p"] = flat([back(p) for p in pairs(w["p"])])
            n += 1
    # The low walls beside the wider roadway stop a car, as they look like they do (check_colliders kind T).
    for w in out["walls"]:
        if any(near(w["p"][:2], at) for at in ((-288.1, -912.52), (-334.35, -921.61), (-337.86, -928.25))):
            w["f"] = [f | 1 for f in w["f"]]
            n += 1
    return n


def _clear(out, ways):
    """Lamps and trees the new roadway would swallow stand behind its kerb."""
    moved = []
    for key, st, gap in (("lamps", 2, 0.7), ("trees3d", 6, 1.5)):
        l = out[key]
        for i in range(0, len(l), st):
            q = (l[i], l[i + 1])
            if not (-364 < q[0] < -268 and -990 < q[1] < -878):
                continue
            for _ in range(3):
                for name, (r, pts, ws, cs) in ways.items():
                    q2 = _push(q, pts, ws, cs, gap)
                    if q2 != q:
                        q = q2
            if (l[i], l[i + 1]) != q:
                moved.append([key, l[i], l[i + 1], round(q[0], 1), round(q[1], 1)])
                l[i], l[i + 1] = round(q[0], 1), round(q[1], 1)
    return len(moved)


def _push(q, pts, ws, cs, gap):
    best = None
    s = cum(pts)
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        dx, dz = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dz)
        t = max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dz) / (L * L)))
        f = (a[0] + dx * t, a[1] + dz * t)
        d = math.hypot(q[0] - f[0], q[1] - f[1])
        if best is None or d < best[0]:
            lat = (q[0] - f[0]) * -dz / L + (q[1] - f[1]) * dx / L
            best = (d, lat, f, (-dz / L, dx / L), ws[i] + (ws[i + 1] - ws[i]) * t, cs[i] + (cs[i + 1] - cs[i]) * t)
    d, lat, f, n, w, c = best
    if d - abs(lat) > 0.5:
        return q  # past the way's end
    lo, hi = c - w * 0.5 - gap, c + w * 0.5 + gap
    if not lo < lat < hi:
        return q
    to = lo if lat < c else hi
    return (f[0] + n[0] * to, f[1] + n[1] * to)


# --- the setts and the check ---------------------------------------------------------------------

def setts(out):
    """ground.gdshader's KR_LINE for this plan: chains of [x, z, half width]."""
    ways = plan(out)
    chains = []
    r0 = ways
    up = []
    for name in ("loop", "deck", "top"):
        _, pts, ws, cs = r0[name]
        mid = offset(pts, cs)
        up += [(p[0], p[1], w * 0.5) for p, w in zip(mid, ws)][1 if up else 0:]
    chains.append(_thin3(up))
    w_in = [(p[0], p[1], PASS_W * 0.5) for p in ways["pit_w"][1]]
    arm = [(p[0], p[1], w * 0.5) for p, w in zip(ways["arm_w"][1], ways["arm_w"][2])]
    chains.append(_thin3(w_in + arm))
    e_in = [(p[0], p[1], w * 0.5) for p, w in zip(ways["arm_e"][1], ways["arm_e"][2])] + [(-312.8, -920.9, 3.0), (-337.6, -934.8, 3.0)]
    chains.append(_thin3(e_in))
    low = []
    for name in ("low_n", "low"):
        _, pts, ws, cs = ways[name]
        low += [(p[0], p[1], w * 0.5) for p, w in zip(offset(pts, cs), ws)][1 if low else 0:]
    chains.append(_thin3([q for q in low if q[1] > -968.0]))
    # The two sheets, each a wide stroke under the lanes.
    chains.append([(-334.5, -934.5, 1.5), polar(17.0, 53.1) + (5.5,), polar(24.5, 53.1) + (8.5,)])
    chains.append([polar(26.0, b) + (4.2,) for b in (42, 53, 64)])
    chains.append([polar(56.0, b) + (6.8,) for b in (29, 36, 44, 52, 60, 68, 74)])
    return chains


def _thin3(q, tol=0.3):
    keep = {p for p in thin([(a[0], a[1]) for a in q], tol)}
    out = [a for i, a in enumerate(q) if (a[0], a[1]) in keep or i in (0, len(q) - 1)]
    return out


def check(out):
    bad = []
    if out.get(KEY, {}).get("v") != VERSION:
        return ["the pass is not applied"]
    ways = {}
    for name in WAYS:
        r = find_way(out["roads"], name)
        pts = pairs(r["p"])
        ws, cs = ribbon(name, pts)
        ways[name] = (r, pts, ws, cs)
        if r.get("wv") != ws or r.get("cv") != cs:
            bad.append("%s is not at its measured width" % name)
    # Nothing solid stands in the roadway.
    for key, st in (("lamps", 2), ("trees3d", 6)):
        l = out[key]
        for i in range(0, len(l), st):
            q = (l[i], l[i + 1])
            if -364 < q[0] < -268 and -990 < q[1] < -878:
                for name, (r, pts, ws, cs) in ways.items():
                    if math.dist(q, _push(q, pts, ws, cs, 0.2)) > 0.05:
                        bad.append("%s at %s stands in %s" % (key, q, name))
    with open(os.path.join(ROOT, "game/scripts/landmarks/karowa.gd"), encoding="utf-8") as f:
        m = re.search(r"MK_KERB := Vector2\(([\d.]+), ([\d.]+)\)", f.read())
    if not m or abs(float(m[2]) - float(m[1]) - DECK_W) > 0.11:
        bad.append("karowa.gd MK_KERB is not the deck's %.1f m roadway" % DECK_W)
    with open(os.path.join(ROOT, "game/shaders/ground.gdshader"), encoding="utf-8") as f:
        src = f.read()
    if setts_glsl(out) not in src:
        bad.append("ground.gdshader KR_LINE is not this plan's setts (--setts prints it)")
    return bad


def setts_glsl(out):
    """The chains' points, and the chains cut into parts of at most PART pieces: each part's box (with
    its widest half round it) and [first point, last point, metres along the list where it starts], so a
    pixel measures only the few pieces near it and not the whole street."""
    points, boxes, parts, run = [], [], [], 0.0
    for c in setts(out):
        c = [(round(x, 1), round(z, 1), round(h, 2)) for x, z, h in c]
        n = len(c) - 1
        m = math.ceil(n / PART)
        run += math.dist(points[-1][:2], c[0][:2]) if points else 0.0
        for j in range(m):
            i0, i1 = n * j // m, n * (j + 1) // m
            q = c[i0:i1 + 1]
            h = max(v[2] for v in q) + 0.1
            boxes.append((min(v[0] for v in q) - h, max(v[0] for v in q) + h, min(v[1] for v in q) - h, max(v[1] for v in q) + h))
            parts.append((len(points) + i0, len(points) + i1, run))
            run += sum(math.dist(u[:2], v[:2]) for u, v in zip(q, q[1:]))
        points += c
    return "\n".join(("const int KR_PARTS = %d;" % len(parts),
                      _glsl_array("KR_LINE", "vec3(%.1f, %.1f, %.2f)", points),
                      _glsl_array("KR_PART_BOX", "vec4(%.1f, %.1f, %.1f, %.1f)", boxes),
                      _glsl_array("KR_PART", "vec3(%d.0, %d.0, %.2f)", parts)))


def _glsl_array(name, form, rows):
    lines = ["\t" + ", ".join(form % r for r in rows[i:i + 4]) for i in range(0, len(rows), 4)]
    kind = form[:4]
    return "const %s %s[%d] = %s[%d](\n%s);" % (kind, name, len(rows), kind, len(rows), ",\n".join(lines))


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = os.path.join(args[0] if args else os.path.join(ROOT, "game", "map"), "centrum.json")
    with open(path, encoding="utf-8") as f:
        text = f.read()
    out = json.loads(text)
    if "--setts" in argv:
        print(setts_glsl(out))
        return 0
    if "--check" in argv:
        sys.path.insert(0, HERE)
        import karowa_heights  # the same street's heights, and that their corridors are wider than these roadways
        bad = check(out) + karowa_heights.check(out)
        for b in bad:
            print("  " + b)
        print("karowa_road: " + ("OK" if not bad else "FAIL (%d)" % len(bad)))
        return 1 if bad else 0
    print("karowa_road: " + apply(out, os.path.dirname(path)))
    with open(path, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
        if text.endswith("\n"):
            f.write("\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
