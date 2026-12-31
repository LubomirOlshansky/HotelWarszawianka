#!/usr/bin/env python3
"""The ground round WTS DESKA's outdoor padel court (Zaruskiego 8, Port Czerniakowski), as the
real club has it (F, 2026-12-18: "it looks dull"; plan by Astra 6.3, build by Opus).

    python3 -I tools/deska_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/deska_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (F's 8 photos of 2026-12-18 in /mnt/project-files/deska-area/f-photos/; Google 3D Tiles
orbits and Street View 2026-06, local refs only): one long bright-green mown lawn, about 70 x 25 m,
runs the whole length of the tennis hall's south-east wall; the padel cage stands on it with a
grass strip of deckchairs and a grey paved walk on the car park side; a tall dark thuja hedge
closes the lawn off from an irregular, pale, tree-studded car park about 1.5 m lower; woodland
beyond. The map had none of it: no area at all, so the bare ground's grey ran from the hall to
the car park (the landmark drew a grey apron with painted bays over it, now gone).

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line
tool for a baked map), every item tagged TAG so a second run first takes out its own:
- LAWN: `grass` areas in mowing stripes (`tone`, honoured by map_builder's _build_areas), and a
  plain grass floor under the woodland east of the car park (WOOD);
- WALK: a `paving` surface along the lawn's car park side, its link through the hedge gap, and
  the clubhouse FORECOURT's grey paving;
- YARD: the car park as one `parking` surface (pale asphalt tone), its outline OpenStreetMap's
  way/854697556 (tools/lot_candidates.json) cut back to the hedge; ISLANDS of grass (`garden`,
  drawn over the parking) round the trees that stand in it;
- HEDGES: `hedge` lines typed `hedge_tall` (city_barriers.gd draws and softens them);
- CONIFERS: a row of small thujas against the hall wall (F's photos, behind the cage), appended
  to trees3d with a trees3d_crown scale; their positions are kept in TREES_KEY so a re-run takes
  them out first;
- CARS: parked cars in the yard's nose-in rows (CARS_KEY keeps them, same rule).
The hall-side saplings become poplars and the yard's saplings full trees through the landmark's
tree_set (landmarks/ujazdow.gd _find_deski), not here: those are the scan's own trees.
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "deska_ground"
VERSION = 2
TAG = "deska"   # not "dk": that key is a surface's bridge deck index (map_builder _build_surfaces)
TREES_KEY = "deska_trees"
CARS_KEY = "deska_cars"

# The club's hall frame (landmarks/ujazdow.gd DESKI_ORIGIN / DESKI_AXIS): u along the hall's long
# wall to the north-east, v out of it to the south-east, towards the lawn and the car park.
ORIGIN = (1613.4, 1229.1)
_n = math.hypot(0.88, -0.475)
AXIS_U = (0.88 / _n, -0.475 / _n)
AXIS_V = (-AXIS_U[1], AXIS_U[0])

LAWN_U = (1.5, 73.5)
LAWN_V = (40.6, 64.6)
STRIPES = 14
LAWN_TONES = ("#7aab45", "#8ebc55")   # the 3D view's striped mowing, two close greens
WOOD = [(26.5, 65.6), (74.0, 65.6), (74.0, 92.0), (60.0, 100.0), (27.5, 96.0)]
WOOD_TONE = "#6f9845"
WALK = [(-13.8, 61.0), (60.0, 61.0), (60.0, 62.8), (14.4, 62.8), (14.4, 66.6), (12.0, 66.6),
        (12.0, 62.8), (-13.8, 62.8)]
WALK_TONE = "#aaa9a1"   # F's photo: grey rectangular concrete slabs by the chairs
# The clubhouse forecourt between its front, the hall and the terrace (F's photo: grey paving).
FORECOURT = [(-16.0, 26.8), (-0.2, 26.8), (-0.2, 41.0), (-16.0, 41.0)]
FORECOURT_TONE = "#a5a29c"
YARD = [(24.6, 66.2), (26.2, 82.0), (19.7, 83.2), (20.7, 89.5), (23.0, 95.3), (-9.1, 106.1),
        (-20.8, 106.5), (-21.0, 101.0), (-21.3, 95.5), (-18.8, 95.4), (-19.3, 86.5),
        (-9.8, 70.4), (-0.2, 70.2), (-0.3, 66.2)]
YARD_TONE = "#8e908b"   # Street View: pale weathered asphalt and concrete, not the city's dark grey
ISLANDS = [(5.9, 84.0, 2.2), (-11.6, 70.6, 2.0), (24.7, 67.6, 1.8)]
ISLAND_TONE = "#6d9443"
HEDGE_H = 2.6
HEDGES = [[(-1.4, 65.0), (11.8, 65.0)], [(14.6, 65.0), (73.5, 65.0), (73.5, 41.5)]]
# Thujas against the hall wall, between the poplars (u along the wall). ujazdow.gd keeps trees
# COURT_CLEAR m off the court's middle (tree_free), so none may stand nearer (it would be baked and
# then dropped by the city: review 2026-12-19 R19-S3).
COURT_MID = (27.0, 53.0)
COURT_CLEAR = 11.0
CONIFERS = [6.0, 14.5, 34.0, 41.0, 50.5, 56.5, 62.5, 68.5]
CONIFER_V = 43.0
# Nose-in cars: [u, v, paint]; every one with its axis along u.
CARS = [(-5.2, 84.0, 3), (-5.2, 86.6, 0), (-5.2, 91.8, 6), (-5.2, 94.4, 9), (3.2, 70.6, 2),
        (3.2, 73.2, 1), (3.2, 78.4, 4), (3.2, 87.0, 5), (19.0, 73.2, 8), (19.0, 75.8, 0),
        (19.0, 78.4, 3)]
# A parked car's length runs along its local z (map_builder.gd PARKED_FOOT) and Basis(UP, yaw) turns z
# to (sin yaw, cos yaw), so a car along axis a has yaw atan2(-ax, -az) (bake_lots.py's rule). The first
# cut had atan2(-ax, az), a mirror that set the cars across their row into each other (R19-M1).
YAW_U = round(math.atan2(-AXIS_U[0], -AXIS_U[1]), 3)
# PARKED_FOOT: half width and half length.
CAR_HALF = (0.9, 2.1)


def w(u, v):
    return (round(ORIGIN[0] + u * AXIS_U[0] + v * AXIS_V[0], 2),
            round(ORIGIN[1] + u * AXIS_U[1] + v * AXIS_V[1], 2))


def flat(pts):
    return [c for p in pts for c in w(*p)]


def rect(u0, u1, v0, v1):
    return flat([(u0, v0), (u1, v0), (u1, v1), (u0, v1)])


def ring(u, v, r, n=8):
    return flat([(u + r * math.cos(i * math.tau / n), v + r * math.sin(i * math.tau / n)) for i in range(n)])


def _present(out):
    """The place is in this map: OSM's yard-side spur (road 7009 runs (1645, 1290) - (1657, 1313))."""
    for r in out.get("roads", []):
        q = r.get("p", [])
        if len(q) >= 4 and math.dist((q[0], q[1]), (1645.0, 1290.0)) < 3.0 and r.get("k") == "service":
            return True
    return False


def _strip(items):
    at = next((i for i, x in enumerate(items) if x.get(TAG)), len(items))
    kept = [x for x in items if not x.get(TAG)]
    return kept, min(at, len(kept))


def _remove_points(flat_list, stride, keys):
    """flat_list without the rows whose first two values match `keys` (rounded to 0.01 m)."""
    want = {(round(k[0], 2), round(k[1], 2)) for k in keys}
    out = []
    removed = []
    for i in range(0, len(flat_list) - stride + 1, stride):
        row = flat_list[i:i + stride]
        if (round(row[0], 2), round(row[1], 2)) in want:
            removed.append(i // stride)
            continue
        out.extend(row)
    return out, removed


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return "deska_ground: the place is not in this map, nothing done"
    areas, at = _strip(out.setdefault("areas", []))
    width = (LAWN_U[1] - LAWN_U[0]) / STRIPES
    new_areas = []
    for i in range(STRIPES):
        u0 = LAWN_U[0] + i * width
        new_areas.append({"k": "grass", "p": rect(u0, u0 + width, *LAWN_V), "tone": LAWN_TONES[i % 2], TAG: 1})
    new_areas.append({"k": "grass", "p": flat(WOOD), "tone": WOOD_TONE, TAG: 1})
    out["areas"] = areas[:at] + new_areas + areas[at:]

    surfaces, at = _strip(out.setdefault("surfaces", []))
    new_surf = [{"k": "parking", "p": flat(YARD), "tone": YARD_TONE, TAG: 1},
                {"k": "paving", "p": flat(WALK), "tone": WALK_TONE, TAG: 1},
                {"k": "paving", "p": flat(FORECOURT), "tone": FORECOURT_TONE, TAG: 1}]
    for u, v, r in ISLANDS:
        new_surf.append({"k": "garden", "p": ring(u, v, r), "tone": ISLAND_TONE, TAG: 1})
    out["surfaces"] = surfaces[:at] + new_surf + surfaces[at:]

    # A hedge already in place keeps what later passes added to it (barrier_gates' gaps), so the
    # bake chain stays a fixed point (tools/check_post_passes.py).
    old = {tuple(x["p"]): x for x in out.get("lines", []) if x.get(TAG)}
    lines, at = _strip(out.setdefault("lines", []))
    new_lines = [old.get(tuple(flat(h))) or {"k": "hedge", "p": flat(h), "ty": "hedge_tall", "tc": "context",
                 "sc": "S", "hs": HEDGE_H, TAG: 1} for h in HEDGES]
    out["lines"] = lines[:at] + new_lines + lines[at:]

    # Trees: the thujas keep their places in the list when they are in it already (other passes append
    # after them, and lots.json names trees by number), else they go in at the end.
    t = out.get("trees3d", [])
    crowns = out.get("trees3d_crown", [])
    if len(crowns) * 6 != len(t):
        raise ValueError("deska_ground: trees3d and trees3d_crown are out of step")
    rows = []
    for k, u in enumerate(CONIFERS):
        x, z = w(u, CONIFER_V + (0.4 if k % 2 else -0.3))
        rows.append([x, z, round(6.2 + (k % 3) * 0.6, 2), 1.35, 0.6, 1])
    record = [row[:2] for row in rows]
    mine = {(round(x, 2), round(z, 2)): k for k, (x, z) in enumerate(record)}
    at = {}
    if out.get(TREES_KEY) == record:
        for i in range(0, len(t), 6):
            k = mine.get((round(t[i], 2), round(t[i + 1], 2)))
            if k is not None:
                at[k] = i
    if len(at) == len(rows):
        for k, i in at.items():
            t[i:i + 6] = rows[k]
            crowns[i // 6] = 100
    else:
        t, gone = _remove_points(t, 6, out.get(TREES_KEY, []))
        for i in reversed(gone):
            del crowns[i]
        for row in rows:
            t.extend(row)
            crowns.append(100)
    out["trees3d"] = t
    out["trees3d_crown"] = crowns
    out[TREES_KEY] = record

    # The yard's cars go first in the list: varso_lot (later in the chain) re-appends its own at the
    # end, so the order stays the same on every run.
    parked, _gone = _remove_points(out.get("parked", []), 4, out.get(CARS_KEY, []))
    cars = []
    rows = []
    for u, v, paint in CARS:
        x, z = w(u, v)
        rows.extend([x, z, YAW_U, paint])
        cars.append([x, z])
    out["parked"] = rows + parked
    out[CARS_KEY] = cars
    out[STAMP] = VERSION
    return (f"deska_ground: {STRIPES} lawn stripes + wood floor, yard, walk, {len(ISLANDS)} islands, "
            f"{len(HEDGES)} hedges, {len(CONIFERS)} thujas, {len(CARS)} cars")


def check(out):
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for a in out.get("areas", []) if a.get(TAG)) != STRIPES + 1:
        return "the lawn stripes are missing or doubled"
    if sum(1 for s in out.get("surfaces", []) if s.get(TAG)) != 3 + len(ISLANDS):
        return "the yard, walk or islands are missing or doubled"
    if sum(1 for line in out.get("lines", []) if line.get(TAG) and line.get("ty") == "hedge_tall") != len(HEDGES):
        return "the hedges are missing, doubled or retyped"
    t = out.get("trees3d", [])
    if len(out.get("trees3d_crown", [])) * 6 != len(t):
        return "trees3d and trees3d_crown are out of step"
    have = {(round(t[i], 2), round(t[i + 1], 2)) for i in range(0, len(t) - 5, 6)}
    if len(out.get(TREES_KEY, [])) != len(CONIFERS) or any((round(x, 2), round(z, 2)) not in have
                                                          for x, z in out.get(TREES_KEY, [])):
        return "a thuja is missing"
    p = out.get("parked", [])
    cars = {(round(p[i], 2), round(p[i + 1], 2)) for i in range(0, len(p) - 3, 4)}
    if len(out.get(CARS_KEY, [])) != len(CARS) or any((round(x, 2), round(z, 2)) not in cars
                                                     for x, z in out.get(CARS_KEY, [])):
        return "a parked car in the yard is missing"
    # Invariants of the layout: the court's foundation (u 16.7-37.3, v 47.7-58.3) is clear of
    # cars and thujas, and every car stands on the yard, off the lawn.
    for x, z in out.get(CARS_KEY, []) + out.get(TREES_KEY, []):
        dx, dz = x - ORIGIN[0], z - ORIGIN[1]
        u, v = dx * AXIS_U[0] + dz * AXIS_U[1], dx * AXIS_V[0] + dz * AXIS_V[1]
        if 16.0 < u < 38.0 and 47.0 < v < 59.0:
            return f"({x}, {z}) stands on the padel court"
    for x, z in out.get(CARS_KEY, []):
        if not _inside(flat(YARD), x, z):
            return f"the car at ({x}, {z}) is off the yard"
    for x, z in out.get(TREES_KEY, []):
        dx, dz = x - ORIGIN[0], z - ORIGIN[1]
        u, v = dx * AXIS_U[0] + dz * AXIS_U[1], dx * AXIS_V[0] + dz * AXIS_V[1]
        if math.dist((u, v), COURT_MID) < COURT_CLEAR:
            return f"the thuja at ({x}, {z}) is inside the court's tree-free circle (the city drops it)"
    # The yard's cars, as built (map_builder.gd PARKED_FOOT turned by each row's own yaw), stand
    # clear of each other and of every other parked car near them.
    mine = {(round(x, 2), round(z, 2)) for x, z in out.get(CARS_KEY, [])}
    boxes = [(p[i], p[i + 1], p[i + 2]) for i in range(0, len(p) - 3, 4)
             if math.dist((p[i], p[i + 1]), w(*COURT_MID)) < 90.0]
    for i, a in enumerate(boxes):
        for b in boxes[i + 1:]:
            if ((round(a[0], 2), round(a[1], 2)) in mine or (round(b[0], 2), round(b[1], 2)) in mine) \
                    and _boxes_meet(a, b):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
    return None


def _corners(car):
    x, z, yaw = car
    s, c = math.sin(yaw), math.cos(yaw)
    # local (lx, lz) -> world: Basis(UP, yaw) * (lx, 0, lz) = (lx*cos + lz*sin, -lx*sin + lz*cos)
    return [(x + lx * c + lz * s, z - lx * s + lz * c)
            for lx, lz in ((-CAR_HALF[0], -CAR_HALF[1]), (CAR_HALF[0], -CAR_HALF[1]),
                           (CAR_HALF[0], CAR_HALF[1]), (-CAR_HALF[0], CAR_HALF[1]))]


def _boxes_meet(a, b):
    """Two parked cars' footprints overlap (separating axis test on the two rectangles)."""
    ca, cb = _corners(a), _corners(b)
    for q in (ca, cb):
        for k in range(2):
            ex, ez = q[k + 1][0] - q[k][0], q[k + 1][1] - q[k][1]
            nx, nz = -ez, ex
            pa = [px * nx + pz * nz for px, pz in ca]
            pb = [px * nx + pz * nz for px, pz in cb]
            if max(pa) <= min(pb) or max(pb) <= min(pa):
                return False
    return True


def _inside(q, x, z):
    hit = False
    n = len(q) // 2
    for i in range(n):
        ax, az, bx, bz = q[2 * i], q[2 * i + 1], q[2 * ((i + 1) % n)], q[2 * ((i + 1) % n) + 1]
        if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
            hit = not hit
    return hit


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("deska_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
