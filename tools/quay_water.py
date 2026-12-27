#!/usr/bin/env python3
"""The river up to the quay wall at Bella Wiślana and the Patton steps (F, 2026-12-11, his Google
aerial refs/bella_quay/f_aerial_quay.png and the 3D Tiles renders refs/bella_quay/3dtiles: "one
vertical concrete wall from the deck straight down into the river; only the Patton steps go down
to the water").

    python3 -I tools/quay_water.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/quay_water.py --check [game/map/centrum.json]   (exit 1 unless applied)

OpenStreetMap's riverbank runs 3.1 m off the quay's wall along the whole Bella deck and 0.4 m off
the Patton steps' bottom tread, with a natural bank (`shore` n 1: wet sand and foam) and a footway
(6104) in between, where the photos show the wall and the steps standing in the water. On the
finished map data (bake_osm.py calls `apply(out)`; also a command line tool for a baked map),
along WALL, the wall's foot from the steps' south-east end to the deck's north-west end (the
riverward edges of map_builder.gd SUNKEN `pw_quay_low` and `bella_quay_top`, which these points
must match):
- the water areas' vertices in the strip between WALL and REACH m riverward of it go, WALL takes
  their place: the river meets the wall and the bottom tread (water.bin, the car's water test,
  the boats, the drawn water all follow);
- the `shore` runs' parts in that strip go (no granite edge and no wet sand stand in the water),
  and one run along WALL marked `q` takes their place: the wall and the steps are the river's
  edge, so map_builder.gd lays the shore's collider there but no granite edge;
- the footways' vertices in that strip go with their segments (6104 walked the lower quay F says
  is not there), and a footway along the steps' bottom tread lies its half width + 0.1 m inside
  the tread's edge between the steps' ends, so its ribbon never hangs over the water.
Under the strip the drawn ground lies at the river's level: map_builder.gd SUNKEN `quay_water_*`
(game/tools/check_quay_walls.gd asserts both). Idempotent (a second run finds WALL in place and
changes nothing); a map without the place is left as it is. Standard library only. Then
bake_water.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "quay_water"
VERSION = 2
# The wall's foot, south-east to north-west: the Patton steps' bottom tread (SUNKEN `pw_quay_low`'s
# riverward edge), its north-west end up to the Bella deck's corner, then the deck's river edge
# (SUNKEN `bella_quay_top`). The water lies on the left of this way (riverward).
WALL = [(264.58, -1040.93), (216.65, -1083.31), (215.11, -1081.61), (214.03, -1082.54), (195.03, -1099.24),
        (165.23, -1124.74), (151.73, -1136.34), (150.43, -1137.54), (146.23, -1141.04), (134.43, -1150.94),
        (124.43, -1159.24), (122.83, -1160.54), (119.33, -1163.54), (117.63, -1164.94), (111.83, -1169.84),
        (77.73, -1198.34), (77.55, -1198.50)]
# The steps' bottom tread: WALL[0] to WALL[1].
STEPS = 2
# The strip: up to this far riverward of WALL (OSM's bank lies 0.4-3.2 m out).
REACH = 4.5
# A water area's vertex this close to WALL's ends stays (the river's own corners beside the quay).
END_IN = 1.0
# A WALL point already in a water area: within this (m).
ON = 0.02
# A scanned tree in the strip goes this far inside the wall.
TREE_IN = 0.6
# Objects counted (not moved) when they stand in the strip.
POINT_KEYS = ["lamps", "benches", "bins", "bikes", "columns", "pois", "parked", "trees"]


def _pairs(flat):
    return [(flat[i], flat[i + 1]) for i in range(0, len(flat) - 1, 2)]


def _flat(pts):
    return [round(v, 2) for q in pts for v in q]


def _frame(q, wall=WALL):
    """(u, v) of point q: u the metres along `wall` of its nearest point, v the metres riverward
    of it (left of the way), the nearest segment's; u is clamped to the line's ends."""
    best = None
    run = 0.0
    for i in range(len(wall) - 1):
        a, b = wall[i], wall[i + 1]
        dx, dz = b[0] - a[0], b[1] - a[1]
        length = math.hypot(dx, dz)
        t = max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dz) / (length * length)))
        px, pz = a[0] + dx * t, a[1] + dz * t
        dist = math.hypot(q[0] - px, q[1] - pz)
        if best is None or dist < best[0] - 1e-9:
            # Left of the way: (-dz, dx) points riverward for a way running south-east to north-west.
            v = ((q[1] - a[1]) * dx - (q[0] - a[0]) * dz) / length
            best = (dist, run + t * length, v)
        run += length
    return best[1], best[2], run


def in_strip(q, end_in=0.0):
    """Whether q lies in the strip: along WALL (end_in m inside its ends) and 0..REACH m riverward."""
    u, v, total = _frame(q)
    return end_in < u < total - end_in and -ON <= v <= REACH


def _on_wall(q):
    return any(math.dist(q, w) < ON for w in WALL)


def _river_edge(out):
    """Replaces the water areas' vertices in the strip by WALL; returns how many areas changed."""
    changed = 0
    for a in out.get("areas", []):
        if a.get("k") != "water":
            continue
        pts = _pairs(a["p"])
        hit = [i for i, q in enumerate(pts) if in_strip(q, END_IN) or _on_wall(q)]
        if not hit:
            continue
        n = len(pts)
        # The run of hits, cyclic: it must be one run (the strip holds one stretch of the bank).
        start = next(i for i in hit if (i - 1) % n not in hit)
        run = []
        i = start
        while i in hit:
            run.append(i)
            i = (i + 1) % n
        if len(run) != len(hit):
            raise ValueError(f"quay_water: water area's vertices in the strip are not one run: {hit}")
        before = pts[(start - 1) % n]
        wall = WALL if math.dist(before, WALL[0]) <= math.dist(before, WALL[-1]) else WALL[::-1]
        keep = [pts[(run[-1] + 1 + k) % n] for k in range(n - len(run))]
        new = wall + keep
        # Start where the old list started, so a second run writes the same list.
        if pts[0] in keep:
            s = new.index(pts[0])
            new = new[s:] + new[:s]
        if [tuple(q) for q in new] != [tuple(q) for q in pts]:
            a["p"] = _flat(new)
            changed += 1
    return changed


def _clip_out(pts):
    """The pieces of polyline `pts` outside the strip (each at least 2 points), cut where it crosses."""
    pieces = []
    cur = []
    for i in range(len(pts) - 1):
        a, b = pts[i], pts[i + 1]
        length = math.dist(a, b)
        steps = max(1, int(length / 0.1))
        prev_in = in_strip(a)
        if not prev_in and not cur:
            cur = [a]
        for k in range(1, steps + 1):
            t = k / steps
            q = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
            now_in = in_strip(q)
            if now_in != prev_in:
                lo, hi = (k - 1) / steps, t
                for _ in range(30):
                    mid = (lo + hi) / 2
                    m = (a[0] + (b[0] - a[0]) * mid, a[1] + (b[1] - a[1]) * mid)
                    if in_strip(m) == prev_in:
                        lo = mid
                    else:
                        hi = mid
                x = (round(a[0] + (b[0] - a[0]) * lo, 2), round(a[1] + (b[1] - a[1]) * lo, 2))
                if now_in:
                    cur.append(x)
                    pieces.append(cur)
                    cur = []
                else:
                    cur = [x]
                prev_in = now_in
        if not prev_in:
            cur.append(b)
    if cur:
        pieces.append(cur)
    return [p for p in pieces if len(p) >= 2 and sum(math.dist(p[k], p[k + 1]) for k in range(len(p) - 1)) >= 0.5]


def _shores(out):
    """Cuts the `shore` runs out of the strip and lays one along WALL tagged `q` (a quay wall's foot:
    map_builder.gd gives it the shore's collider but no granite edge, the wall and the tread stand there;
    without a run the builder closes the open water edge with its own built run, stone and all, on the
    terrain's heights at the wall's line, deck and water by turns); returns the metres cut."""
    cut = 0.0
    kept = []
    for s in out.get("shore", []):
        if s.get("q"):
            if set(s) - {"p", "q"}:  # another pass's quay run (bulwar_syrenka_ground's, tagged): not this one's
                kept.append(s)
            continue
        pts = _pairs(s["p"])
        if not any(in_strip(q) for q in pts) and not any(
                in_strip(((pts[k][0] + pts[k + 1][0]) / 2, (pts[k][1] + pts[k + 1][1]) / 2)) for k in range(len(pts) - 1)):
            kept.append(s)
            continue
        length = sum(math.dist(pts[k], pts[k + 1]) for k in range(len(pts) - 1))
        pieces = _clip_out(pts)
        left = sum(math.dist(p[k], p[k + 1]) for p in pieces for k in range(len(p) - 1))
        cut += length - left
        for p in pieces:
            item = dict(s)
            item["p"] = _flat(p)
            kept.append(item)
    kept.append({"p": _flat(WALL), "q": 1})
    out["shore"] = kept
    return cut


def _footways(out):
    """Drops the footways' vertices in the strip (with their segments; a split way becomes two),
    then lays a footway along the steps' bottom tread its half width + 0.1 m inside the tread's edge.
    Returns (vertices dropped, vertices moved or added)."""
    dropped = 0
    paths = []
    for p in out.get("paths", []):
        if p.get("k") != "foot":
            paths.append(p)
            continue
        pts = _pairs(p["p"])
        runs = [[]]
        for q in pts:
            if in_strip(q):
                dropped += 1
                if runs[-1]:
                    runs.append([])
            else:
                runs[-1].append(q)
        runs = [r for r in runs if len(r) >= 2]
        if len(runs) == 1 and len(runs[0]) == len(pts):
            paths.append(p)
            continue
        for r in runs:
            item = dict(p)
            item["p"] = _flat(r)
            paths.append(item)
    out["paths"] = paths
    steps = WALL[:STEPS]
    moved = 0
    for p in out["paths"]:
        if p.get("k") != "foot":
            continue
        inside = float(p.get("w", 2.2)) / 2 + 0.1
        pts = _pairs(p["p"])
        new = []
        for i, q in enumerate(pts):
            if i > 0:
                # Where the way crosses the tread's end (u 0 or its length) too near the edge: a vertex
                # there, inside.
                a, b = pts[i - 1], q
                ua, va, total = _line(steps, a)
                ub, vb, _ = _line(steps, b)
                for end in (0.0, total):
                    if (ua - end) * (ub - end) < 0.0 and min(abs(ua - end), abs(ub - end)) > 0.05:
                        t = (end - ua) / (ub - ua)
                        v = va + (vb - va) * t
                        if -inside < v < 0.5:
                            new.append(_at(steps, end, -inside))
                            moved += 1
            u, v, total = _line(steps, q)
            if 0.0 <= u <= total and -inside + 0.01 < v <= 0.5:
                new.append(_at(steps, u, -inside))
                moved += 1
            else:
                new.append(q)
        if new != pts:
            p["p"] = _flat(new)
    return dropped, moved


def _line(seg, q):
    """(u, v, length) of q in the frame of segment `seg`: u along it (not clamped), v riverward."""
    a, b = seg
    dx, dz = b[0] - a[0], b[1] - a[1]
    length = math.hypot(dx, dz)
    return ((q[0] - a[0]) * dx + (q[1] - a[1]) * dz) / length, ((q[1] - a[1]) * dx - (q[0] - a[0]) * dz) / length, length


def _at(seg, u, v):
    """The point u m along segment `seg` and v m riverward of it."""
    a, b = seg
    dx, dz = b[0] - a[0], b[1] - a[1]
    length = math.hypot(dx, dz)
    return (round(a[0] + (dx * u - dz * v) / length, 2), round(a[1] + (dz * u + dx * v) / length, 2))


def _seg_dist(q, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dz) / (dx * dx + dz * dz)))
    return math.hypot(q[0] - a[0] - dx * t, q[1] - a[1] - dz * t)


def _trees(out):
    """Moves the scanned trees standing in the strip TREE_IN m inside the wall (a planter's tree whose
    scanned trunk fell a little past the deck's edge); returns how many."""
    t = out.get("trees3d", [])
    moved = 0
    for i in range(0, len(t) - 5, 6):
        q = (t[i], t[i + 1])
        if not in_strip(q):
            continue
        k = min(range(len(WALL) - 1), key=lambda j: _seg_dist(q, WALL[j], WALL[j + 1]))
        seg = (WALL[k], WALL[k + 1])
        su, sv, _ = _line(seg, q)
        t[i], t[i + 1] = _at(seg, su, -TREE_IN)
        moved += 1
    return moved


def _in_strip_objects(out):
    found = {}
    for key in POINT_KEYS:
        for o in out.get(key, []):
            if isinstance(o, dict) and "x" in o and in_strip((o["x"], o["z"])):
                found[key] = found.get(key, 0) + 1
    t = out.get("trees3d", [])
    for i in range(0, len(t) - 5, 6):
        if in_strip((t[i], t[i + 1])):
            found["trees3d"] = found.get("trees3d", 0) + 1
    return found


def apply(out):
    """Moves the river's edge to the quay; returns a one-line summary. A map without the place is left as it is."""
    if not any(a.get("k") == "water" and any(in_strip(q, END_IN) or _on_wall(q) for q in _pairs(a["p"]))
               for a in out.get("areas", [])):
        return "the place is not in this map, nothing done"
    areas = _river_edge(out)
    cut = _shores(out)
    dropped, moved = _footways(out)
    trees = _trees(out)
    left = _in_strip_objects(out)
    out[STAMP] = VERSION
    extra = (", in the water still: " + ", ".join(f"{k} {n}" for k, n in sorted(left.items()))) if left else ""
    return (f"{areas} water area(s) brought to the quay wall, {cut:.1f} m of shore run cut, {dropped} footway "
            f"vertices dropped, {moved} laid inside the steps' tread, {trees} scanned tree(s) moved onto the quay{extra}")


def check(out):
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if not any(a.get("k") == "water" and all(any(math.dist(q, w) < ON for q in _pairs(a["p"])) for w in WALL)
               for a in out.get("areas", [])):
        return "no water area runs along the quay wall"
    if not any(s.get("q") and _pairs(s["p"]) == [tuple(w) for w in WALL] for s in out.get("shore", [])):
        return "no quay run along the wall"
    for s in out.get("shore", []):
        if s.get("q"):
            continue
        pts = _pairs(s["p"])
        if any(in_strip(((pts[k][0] + pts[k + 1][0]) / 2, (pts[k][1] + pts[k + 1][1]) / 2)) for k in range(len(pts) - 1)):
            return "a shore run lies in the water by the quay wall"
    for p in out.get("paths", []):
        if p.get("k") == "foot" and any(in_strip(q) for q in _pairs(p["p"])):
            return "a footway lies in the water by the quay wall"
    if _in_strip_objects(out):
        return "something stands in the water by the quay wall: " + str(_in_strip_objects(out))
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("quay_water: " + (err or "OK"))
        return 1 if err else 0
    print("quay_water: " + apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
