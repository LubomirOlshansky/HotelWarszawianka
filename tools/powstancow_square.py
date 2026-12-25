#!/usr/bin/env python3
"""Plac Powstańców Warszawy as finished in September 2026: the ground and the trees of Ogród
Muzyki (the maze garden in the south) and Plac pod Pergolami (over the car park, in the north).

    python3 -I tools/powstancow_square.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/powstancow_square.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (photos of 12 September 2026 and the published site plan; reference only, never
committed): the maze's walks are golden mineral gravel between raised beds with rusted steel
edges, one straight walk of grey granite slabs runs down its middle, slim young trees stand in the
beds, in a row along both long sides and round the pergola, and light granite stripes cross the
paving by Świętokrzyska. OpenStreetMap already had the beds and the walks; both were drawn in the
city's plain grass and pavement grey, and there was not one tree.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map), every item tagged TAG so a second run first takes out its own:
- GRAVEL: one gravel surface under the maze, either side of the granite walk (SLABS), and light
  STRIPES in the paving at the north end;
- the maze's mapped walks take the gravel's colour (`tone`), the straight one the granite's;
- TREES: young street trees (trees3d + trees3d_crown), kept in TREES_KEY so a re-run takes them
  out first. None may stand on a walk, a drive or in a building (--check).
What stands on the ground (raised beds, benches, instruments, people) is the place script
game/scripts/plac_powstancow.gd, and the pergola a landmark site (powstancow.gd
`powstancow_pergola`). Standard library only, deterministic. Then run bake_sectors.py and
bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "powstancow_square"
VERSION = 1
TAG = "powst"
TREES_KEY = "powstancow_trees"
DESKA_KEY = "deska_trees"   # tools/deska_ground.py TREES_KEY

# The square's frame, the bank hall's own (landmarks/works.gd NBP_O, NBP_A): u south along the
# square, v west from the hall's front.
ORIGIN = (-703.2, -225.0)
AXIS_U = (0.32948, 0.94416)
AXIS_V = (-AXIS_U[1], AXIS_U[0])

MAZE_U = (78.2, 130.4)
MAZE_V = (40.4, 70.2)
WALK_V = (58.4, 61.7)      # the granite walk down the maze
GRAVEL = "#d9b780"
SLABS = "#b7b9b8"
STRIPE = "#dcdcd8"
STRIPES = [(2.0 + 2.4 * k, 42.0, 56.0) for k in range(4)]   # u, v from, v to; 1.1 m wide

# Young trees: [u, v, height, crown radius, crown base].
LIME = (8.2, 1.7, 2.6)
MULTI = (6.4, 2.0, 1.3)
TREES = [(u, 74.6) + LIME for u in (80.0, 85.0, 90.4, 95.6, 105.0, 110.2, 120.4, 125.4, 130.0)]
TREES += [(u, 35.6) + LIME for u in (80.0, 86.0, 92.0, 98.0, 104.0, 110.0, 116.0, 122.0, 128.0, 134.0)]
TREES += [(80.4, 54.8) + MULTI, (90.4, 54.6) + MULTI, (103.6, 55.0) + MULTI, (127.4, 55.0) + MULTI,
          (117.0, 55.2) + MULTI, (124.0, 65.6) + MULTI, (97.4, 65.0) + MULTI, (110.6, 42.2) + MULTI,
          (103.6, 46.2) + MULTI, (91.2, 42.1) + MULTI, (109.2, 68.0) + MULTI, (81.0, 66.0) + MULTI]
# Plac pod Pergolami: silver limes in pairs at the north end, along the drive's bank and the west side.
TREES += [(u, v) + LIME for u, v in ((4.0, 37.0), (16.0, 45.0), (15.6, 55.0), (27.4, 54.6), (33.4, 54.6),
                                     (46.0, 55.0), (52.0, 55.2), (63.4, 34.6), (70.0, 34.6), (14.6, 35.0),
                                     (20.0, 36.2), (71.5, 43.0), (71.5, 49.5), (3.6, 47.0))]
# The clipped columns before the television house.
COLUMNS = [(32.6 + 2.6 * k, 72.6) for k in range(9)]


def w(u, v):
    return (round(ORIGIN[0] + u * AXIS_U[0] + v * AXIS_V[0], 2),
            round(ORIGIN[1] + u * AXIS_U[1] + v * AXIS_V[1], 2))


def local(x, z):
    dx, dz = x - ORIGIN[0], z - ORIGIN[1]
    return dx * AXIS_U[0] + dz * AXIS_U[1], dx * AXIS_V[0] + dz * AXIS_V[1]


def rect(u0, u1, v0, v1):
    return [c for p in ((u0, v0), (u1, v0), (u1, v1), (u0, v1)) for c in w(*p)]


def _present(out):
    """The place is in this map: OSM's south-west maze bed near (-728, -86)."""
    return any(a.get("k") == "park" and len(a["p"]) == 8 and math.dist(a["p"][:2], (-730.3, -90.7)) < 1.5
               for a in out.get("areas", []))


def _strip(items):
    at = next((i for i, x in enumerate(items) if x.get(TAG)), len(items))
    kept = [x for x in items if not x.get(TAG)]
    return kept, min(at, len(kept))


def _walks(out):
    """The maze's mapped walks: [path, granite?], every vertex inside the garden (0.5 m of play)."""
    for p in out.get("paths", []):
        if p.get("k") != "foot":
            continue
        q = [local(p["p"][i], p["p"][i + 1]) for i in range(0, len(p["p"]) - 1, 2)]
        if all(MAZE_U[0] - 0.5 <= u <= MAZE_U[1] + 0.5 and 38.9 < v < 72.5 for u, v in q):
            yield p, all(WALK_V[0] <= v <= WALK_V[1] for _u, v in q)


def rows():
    """Every tree as a trees3d row: [x, z, height, crown radius, crown base, kind]."""
    out = []
    for k, (u, v, h, r, base) in enumerate(TREES):
        grow = 1.0 + 0.05 * (k * 7 % 5 - 2)   # no two neighbours alike
        out.append([*w(u, v), round(h * grow, 2), round(r * grow, 2), round(base, 2), 0])
    for k, (u, v) in enumerate(COLUMNS):
        out.append([*w(u, v), 4.4 + 0.2 * (k % 3), 0.8, 0.4, 1])
    return out


def apply(out):
    """Puts this pass's ground and trees in (its old items out first); returns a one-line summary."""
    if not _present(out):
        return "powstancow_square: the place is not in this map, nothing done"
    surfaces, at = _strip(out.setdefault("surfaces", []))
    new = [{"k": "setts", "p": rect(*MAZE_U, MAZE_V[0], WALK_V[0]), "tone": GRAVEL, TAG: 1},
           {"k": "setts", "p": rect(*MAZE_U, WALK_V[1], MAZE_V[1]), "tone": GRAVEL, TAG: 1},
           {"k": "granite", "p": rect(*MAZE_U, *WALK_V), "tone": SLABS, TAG: 1}]
    new += [{"k": "granite", "p": rect(u, u + 1.1, v0, v1), "tone": STRIPE, TAG: 1} for u, v0, v1 in STRIPES]
    out["surfaces"] = surfaces[:at] + new + surfaces[at:]
    walks = 0
    for p, granite in _walks(out):
        p["tone"] = SLABS if granite else GRAVEL
        walks += 1

    t = out.get("trees3d", [])
    crowns = out.get("trees3d_crown", [])
    if len(crowns) * 6 != len(t):
        raise ValueError("powstancow_square: trees3d and trees3d_crown are out of step")
    old = {(round(x, 2), round(z, 2)) for x, z in out.get(TREES_KEY, [])}
    # The trees keep their place in the list, before the first of deska_ground's on a new map:
    # that pass takes its own out and appends them, so whatever stands after them would swap
    # places at its every run (tools/check_post_passes.py).
    deska = {(round(x, 2), round(z, 2)) for x, z in out.get(DESKA_KEY, [])}
    keep_t, keep_c = [], []
    at = None
    for i in range(0, len(t), 6):
        if at is None and (round(t[i], 2), round(t[i + 1], 2)) in deska:
            at = len(keep_c)
        if old and (round(t[i], 2), round(t[i + 1], 2)) in old:
            continue
        keep_t.extend(t[i:i + 6])
        keep_c.append(crowns[i // 6])
    trees = rows()
    at = len(keep_c) if at is None else at
    keep_t[at * 6:at * 6] = [v for r in trees for v in r]
    keep_c[at:at] = [100] * len(trees)
    out["trees3d"], out["trees3d_crown"] = keep_t, keep_c
    out[TREES_KEY] = [r[:2] for r in trees]
    out[STAMP] = VERSION
    return f"powstancow_square: {len(new)} surfaces, {walks} walks toned, {len(trees)} trees"


def _inside(q, x, z):
    hit = False
    n = len(q) // 2
    for i in range(n):
        ax, az, bx, bz = q[2 * i], q[2 * i + 1], q[2 * ((i + 1) % n)], q[2 * ((i + 1) % n) + 1]
        if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
            hit = not hit
    return hit


def _to_line(x, z, p):
    best = 1e9
    for i in range(0, len(p) - 3, 2):
        ax, az, bx, bz = p[i:i + 4]
        ln2 = (bx - ax) ** 2 + (bz - az) ** 2 or 1e-9
        k = max(0.0, min(1.0, ((x - ax) * (bx - ax) + (z - az) * (bz - az)) / ln2))
        best = min(best, math.hypot(x - ax - (bx - ax) * k, z - az - (bz - az) * k))
    return best


def check(out):
    """None, or what is wrong: applied once, and no tree on a walk, a drive or in a house."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out.get("surfaces", []) if s.get(TAG)) != 3 + len(STRIPES):
        return "the gravel, the walk or the stripes are missing or doubled"
    if any("tone" not in p for p, _g in _walks(out)):
        return "a walk of the maze lost its colour"
    t = out.get("trees3d", [])
    have = {}
    for i in range(0, len(t) - 5, 6):
        have[(t[i], t[i + 1])] = have.get((t[i], t[i + 1]), 0) + 1
    want = [tuple(p) for p in out.get(TREES_KEY, [])]
    if len(want) != len(rows()) or any(have.get(p) != 1 for p in want):
        return "a tree is missing or doubled"
    near = lambda p: abs(p[0] - ORIGIN[0]) < 200 and abs(p[1] - ORIGIN[1]) < 300
    ways = [(r["p"], r["w"] * 0.5 + 0.4) for k in ("roads", "paths") for r in out[k] if near(r["p"])]
    houses = [b["p"] for b in out["buildings"] if near(b["p"])]
    for x, z in want:
        for p, half in ways:
            if _to_line(x, z, p) < half:
                return "the tree at (%.1f, %.1f), u %.1f v %.1f, stands on a road or a walk" % (x, z, *local(x, z))
        if any(_inside(q, x, z) for q in houses):
            return "the tree at (%.1f, %.1f) stands in a house" % (x, z)
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("powstancow_square: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    err = check(out)
    if err:
        print("powstancow_square: " + err)
        return 1
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
