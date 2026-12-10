"""Area pass helper: what the map holds in one place, and the slop flags there.

Usage:
  python3 -I tools/area_pass.py --at=X,Z [--r=60] --dump        # every feature in the circle, by layer, ids kept
  python3 -I tools/area_pass.py --at=X,Z [--r=60] --check       # flags A1-A5 with --at= spots; exit 1 on any
  python3 -I tools/area_pass.py --at=X,Z [--r=60] --map [--cell=1]  # ASCII plan: solids, stairs, parked cars, lots

The area pass (skill area-pass) rebuilds a whole place (a forecourt, a square, a terminus) from the
3D Tiles view and photos. This is its step 1 inventory and step 5 check on game/map/centrum.json
(the baked map, so run the bake chain first). Lines are listed with their index in `lines`
(the index street_pass.py verdicts and the shots' `line N` labels use) and their stable id
(`barrier:KIND:X:Z`, the key road_objects.json verdicts take). A line's hardness is the bake's
class after those verdicts (REMOVE, REPLACE and SOFTEN clear it, HARD and `hard_lines` set it), as
city_barriers.gd builds it.

Flags:
  A1  a stair whose foot or top end lies within 1 m of a hard line (sc H) that is not its own
      balustrade: the stair leads into a wall
  A2  a line whose type is a guess (tc context or none): every line in a pass gets a real type
  A3  a hard line over 40 m long that runs along a drivable surface (car park, service road,
      paving): the shape of the Centralna south trap (line 329, 2026-12-03)
  A4  a car park whose edge facing a road has no gap of 3 m or more between parked cars: the car
      cannot drive out where the kerb is (check_stuck_spots needs a line through each gap)
  A5  a walkable surface over 600 m2 with no bench, bin, lamp or tree in it: an empty plaza
Each flag is a lead, not a verdict: the truth map (docs/areas/SLUG.md) says KEEP or what changes.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
POINT_LAYERS = {"lamps": 4, "benches": 3, "bins": 3, "bikes": 3, "columns": 3, "shelters": 4, "signals": 3}
WALKABLE = ("paving", "granite", "pedestrian", "plaza")


def pts(flat):
    return list(zip(flat[0::2], flat[1::2]))


def seg_dist(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    ll = dx * dx + dz * dz
    t = 0.0 if ll == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / ll))
    return math.hypot(a[0] + t * dx - p[0], a[1] + t * dz - p[1])


def line_dist(p, ps):
    if len(ps) == 1:
        return math.hypot(ps[0][0] - p[0], ps[0][1] - p[1])
    return min(seg_dist(p, ps[i], ps[i + 1]) for i in range(len(ps) - 1))


def length(ps):
    return sum(math.hypot(ps[i + 1][0] - ps[i][0], ps[i + 1][1] - ps[i][1]) for i in range(len(ps) - 1))


def area(ps):
    return abs(sum(ps[i][0] * ps[(i + 1) % len(ps)][1] - ps[(i + 1) % len(ps)][0] * ps[i][1] for i in range(len(ps)))) / 2


def inside(p, ps):
    x, z = p
    c = False
    j = len(ps) - 1
    for i in range(len(ps)):
        if (ps[i][1] > z) != (ps[j][1] > z) and x < (ps[j][0] - ps[i][0]) * (z - ps[i][1]) / (ps[j][1] - ps[i][1]) + ps[i][0]:
            c = not c
        j = i
    return c


def line_id(a, ps):
    """city_barriers.gd barrier_id (tools/object_types.py stable_id): the points' mean on a 2 m grid."""
    cx = sum(p[0] for p in ps) / len(ps)
    cz = sum(p[1] for p in ps) / len(ps)
    return "barrier:%s:%d:%d" % (a.get("k", "?"), int(math.floor(cx / 2.0 + 0.5)) * 2, int(math.floor(cz / 2.0 + 0.5)) * 2)


def verdicts():
    """road_objects.json: the street passes' verdicts by id ({id: [VERDICT, style, place]}) and the hand-kept hard lines."""
    with open(os.path.join(ROOT, "game", "data", "road_objects.json")) as f:
        r = json.load(f)
    return r.get("items", {}), r.get("hard_lines", {})


def is_hard(a, ps, items, hard_ids):
    """Whether the line stops the car in the game: the bake's class H, after the verdicts by id."""
    lid = line_id(a, ps)
    if lid in hard_ids or (lid in items and items[lid][0] == "HARD"):
        return True
    if lid in items and items[lid][0] in ("REMOVE", "REPLACE", "SOFTEN"):
        return False
    return a.get("sc") == "H"


def parked(d):
    p = d.get("parked", [])
    return [(p[i], p[i + 1], p[i + 2]) for i in range(0, len(p), 4)]


def points(d, key):
    v = d.get(key, [])
    if v and isinstance(v[0], (int, float)):
        step = POINT_LAYERS.get(key, 3)
        return [(v[i], v[i + 1]) for i in range(0, len(v) - 1, step)]
    out = []
    for a in v:
        if isinstance(a, dict) and "x" in a:
            out.append((a["x"], a["z"]))
        elif isinstance(a, list) and len(a) >= 2:
            out.append((a[0], a[1]))
    return out


def near_items(d, c, r):
    """(layer, index, feature, points) for every polyline feature touching the circle."""
    for key, v in d.items():
        if not isinstance(v, list) or not v or not isinstance(v[0], dict):
            continue
        for i, a in enumerate(v):
            flat = a.get("p")
            if not isinstance(flat, list) or len(flat) < 2 or not isinstance(flat[0], (int, float)):
                continue
            ps = pts(flat)
            if line_dist(c, ps) <= r or (len(ps) > 2 and inside(c, ps)):
                yield key, i, a, ps


def dump(d, c, r):
    vitems, hard_ids = verdicts()
    rows = {}
    for key, i, a, ps in near_items(d, c, r):
        rows.setdefault(key, []).append((i, a, ps))
    for key in sorted(rows):
        print("\n## %s (%d)" % (key, len(rows[key])))
        for i, a, ps in rows[key]:
            tags = " ".join("%s=%s" % (k, a[k]) for k in a if k not in ("p", "wv", "cv", "hide") and not isinstance(a[k], (list, dict)))
            extra = ""
            if key == "lines":
                lid = line_id(a, ps)
                extra = " id=%s%s" % (lid, (" verdict=" + "/".join(str(v) for v in vitems[lid][:2])) if lid in vitems else
                                     (" HARD by hand" if lid in hard_ids else ""))
            print("  %5d  %5.0f m  %s%s  from %.0f,%.0f" % (i, length(ps), tags, extra, ps[0][0], ps[0][1]))
    cars = [p for p in parked(d) if math.hypot(p[0] - c[0], p[1] - c[1]) <= r]
    print("\n## parked (%d)" % len(cars))
    for key in POINT_LAYERS:
        n = sum(1 for p in points(d, key) if math.hypot(p[0] - c[0], p[1] - c[1]) <= r)
        print("## %s: %d" % (key, n))


def check(d, c, r):
    flags = []
    items = list(near_items(d, c, r))
    vitems, hard_ids = verdicts()
    hard = [(i, a, ps) for k, i, a, ps in items if k == "lines" and is_hard(a, ps, vitems, hard_ids)]
    for k, i, a, ps in items:
        if k == "steps" and len(ps) >= 2:
            for end in (ps[0], ps[-1]):
                for j, b, qs in hard:
                    if "balustrade" in str(b.get("ty", "")):
                        continue
                    if line_dist(end, qs) < 1.0:
                        flags.append(("A1", end, "stair %d ends at hard line %d (%s)" % (i, j, b.get("ty"))))
        if k == "lines" and a.get("tc") in (None, "", "context"):
            flags.append(("A2", ps[len(ps) // 2], "line %d %s type is a guess (tc %s)" % (i, a.get("ty"), a.get("tc"))))
    drive = [ps for k, i, a, ps in items if (k == "surfaces" and a.get("k") in ("parking",) + WALKABLE) or
             (k == "roads" and a.get("k") in ("service", "living_street"))]
    for j, b, qs in hard:
        if length(qs) < 40 or "balustrade" in str(b.get("ty", "")):
            continue
        mid = qs[len(qs) // 2]
        if any(line_dist(mid, ps) < 3.0 or (len(ps) > 2 and inside(mid, ps)) for ps in drive):
            flags.append(("A3", mid, "hard line %d %s, %.0f m along a drivable surface (%s)" % (j, b.get("ty"), length(qs), line_id(b, qs))))
    cars = parked(d)
    roads = [ps for k, i, a, ps in items if k == "roads" and a.get("k") not in ("service", "living_street", "footway")]
    for k, i, a, ps in items:
        if k != "surfaces" or a.get("k") != "parking":
            continue
        edge_cars = [p for p in cars if inside((p[0], p[1]), ps) or line_dist((p[0], p[1]), ps) < 1.5]
        for e in range(len(ps)):
            A, B = ps[e], ps[(e + 1) % len(ps)]
            L = math.hypot(B[0] - A[0], B[1] - A[1])
            if L < 12:
                continue
            m = ((A[0] + B[0]) / 2, (A[1] + B[1]) / 2)
            if not any(line_dist(m, q) < 25 for q in roads):
                continue
            ux, uz = (B[0] - A[0]) / L, (B[1] - A[1]) / L
            on = sorted((p[0] - A[0]) * ux + (p[1] - A[1]) * uz for p in edge_cars if seg_dist((p[0], p[1]), A, B) < 3.5)
            if len(on) < 2:
                continue
            gaps = [on[n + 1] - on[n] - 4.5 for n in range(len(on) - 1)]
            if max(gaps) < 3.0:
                flags.append(("A4", m, "car park %d: its %.0f m edge to the road has no 3 m gap in %d parked cars" % (i, L, len(on))))
    furn = []
    for key in ("benches", "bins", "lamps"):
        furn += points(d, key)
    trees = d.get("trees3d", [])
    if trees and isinstance(trees[0], (int, float)):
        furn += [(trees[n], trees[n + 1]) for n in range(0, len(trees) - 1, 4)]
    for k, i, a, ps in items:
        if k == "surfaces" and a.get("k") in WALKABLE and len(ps) > 2 and area(ps) > 600:
            bx = [p for p in furn if inside(p, ps)]
            if not bx:
                cx = sum(p[0] for p in ps) / len(ps)
                cz = sum(p[1] for p in ps) / len(ps)
                flags.append(("A5", (cx, cz), "surface %d %s, %.0f m2 with no bench, bin, lamp or tree" % (i, a["k"], area(ps))))
    for f, at, what in flags:
        print("%s  %s  (--at=%.0f,%.0f)" % (f, what, at[0], at[1]))
    print("area_pass: %d flags" % len(flags) if flags else "area_pass: OK")
    return 1 if flags else 0


def plan(d, c, r, cell):
    vitems, hard_ids = verdicts()
    n = int(2 * r / cell)
    g = [[" "] * n for _ in range(n)]

    def put(x, z, ch, over=True):
        gx, gz = int((x - c[0] + r) / cell), int((z - c[1] + r) / cell)
        if 0 <= gx < n and 0 <= gz < n and (over or g[gz][gx] == " "):
            g[gz][gx] = ch

    def draw(ps, ch, over=True):
        for i in range(len(ps) - 1):
            L = max(1, int(math.hypot(ps[i + 1][0] - ps[i][0], ps[i + 1][1] - ps[i][1]) / (cell / 2)))
            for t in range(L + 1):
                put(ps[i][0] + (ps[i + 1][0] - ps[i][0]) * t / L, ps[i][1] + (ps[i + 1][1] - ps[i][1]) * t / L, ch, over)

    for k, i, a, ps in near_items(d, c, r):
        if k == "surfaces" and a.get("k") == "parking":
            draw(ps + ps[:1], ".", False)
        elif k == "roads":
            draw(ps, "-", False)
    for k, i, a, ps in near_items(d, c, r):
        if k == "lines":
            draw(ps, "B" if "balustrade" in str(a.get("ty")) else ("=" if is_hard(a, ps, vitems, hard_ids) else "~"))
        elif k == "steps":
            draw(ps, "S")
    for p in parked(d):
        put(p[0], p[1], "#")
    print("x %.0f..%.0f (columns, %.1f m), z %.0f..%.0f (rows, south down)" % (c[0] - r, c[0] + r, cell, c[1] - r, c[1] + r))
    print("= hard line (after the verdicts)  ~ soft or drawn line  B balustrade  S stair  # parked car  . car park edge  - road")
    for row in g:
        print("".join(row).rstrip())


def main(argv):
    at, r, cell, mode = None, 60.0, 1.0, None
    for a in argv:
        if a.startswith("--at="):
            at = tuple(float(v) for v in a[5:].split(","))
        elif a.startswith("--r="):
            r = float(a[4:])
        elif a.startswith("--cell="):
            cell = float(a[7:])
        elif a in ("--dump", "--check", "--map"):
            mode = a
    if at is None or mode is None or len(at) != 2:
        print(__doc__)
        return 2
    with open(MAP) as f:
        d = json.load(f)
    if mode == "--dump":
        dump(d, at, r)
    elif mode == "--check":
        return check(d, at, r)
    else:
        plan(d, at, r, cell)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
