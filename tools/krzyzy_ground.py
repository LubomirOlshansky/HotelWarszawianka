#!/usr/bin/env python3
"""Plac Trzech Krzyży after the 2023-2025 rebuild: its limes, low rails, slabs and grey cycle path.

    python3 -I tools/krzyzy_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/krzyzy_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)
    python3 -I tools/krzyzy_ground.py --write-objects                   (the lamps → road_objects.json)

OpenStreetMap has the rebuilt square's beds and paths; the tree scan and the barrier typing are older.
From street photos of 2026 (Mapillary, May to September) and ZDM's account of the works (28 trees
planted in 2023, ten limes and one more tree in 2025):
- TREES: the limes on the Bracka/Żurawia triangle, along the Ethos front, by Prusa and in front of the
  ministry, added to trees3d; TREES_KEY keeps them, so a re-run takes its own out first;
- RAILS: the triangle's fence is a black knee rail, not a 1.8 m one, and the monument island has the same;
- GREY_PATHS: the cycle path along Ethos and past Prusa is grey asphalt, not brick red;
- SLAB: the walks and paved corners are one grey-beige slab, not white bands on grey ground.
The black cast-iron lamps (the city's "pastorał") are `point_fixes.plac3krzyzy` of
game/data/road_objects.json, laid by tools/object_fixes.py; `--write-objects` writes them from this
file's list and the map. The flower beds, bollards, tubs and people are game/scripts/krzyzy_square.gd.
bake_osm.py and check_post_passes.py call `apply`. Standard library only, deterministic.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.dirname(HERE)
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
OBJECTS = os.path.join(ROOT, "game", "data", "road_objects.json")
STAMP = "krzyzy_ground"
AREA = "plac3krzyzy"
TAG = "krz"
TREES_KEY = "krzyzy_trees"
VERSION = 1

BOX = (-192.0, 476.0, -44.0, 677.0)   # x0, z0, x1, z1: the square's own walks
SLAB = "#c6c4be"      # grey-beige concrete slabs
ASPHALT = "#73767b"   # the grey cycle path
MATCH = 0.6
GREY_PATHS = [(-59.5, 603.9), (-49.9, 676.2)]   # cycle paths by their first point
SLAB_SURFACES = [(-120.5, 482.1), (-144.8, 530.2), (-51.3, 676.3), (-56.4, 616.5)]
RAIL = "low_lawn"
RAIL_H = 0.4
RAIL_CLEAR = 0.9     # metres a rail keeps off any lane edge: a bus swings out on the bend
TRIANGLE_FENCES = [(-182.22, 524.58), (-163.6, 496.3), (-181.77, 510.18)]
# The monument island's rail, inside the kerb. OSM's lawn edge can't be followed on the west: it lies
# half a metre over the drawn carriageway, and a rail there stands in the lane (check_drive).
ISLAND_RAIL = [(-94.5, 650.6), (-95.5, 645.9), (-96.7, 639.4), (-98.1, 631.2), (-98.7, 627.7), (-98.6, 624.6),
               (-97.0, 621.0), (-93.5, 618.4), (-89.0, 617.2), (-84.8, 617.9), (-81.5, 619.7),
               (-78.0, 624.2), (-77.5, 626.4), (-76.6, 634.3), (-75.5, 643.0)]
LIME = (8.2, 2.25, 2.6)   # top, crown radius, crown base of a lime three summers after planting
TREES = {
    "triangle": [(-178.0, 505.0), (-160.0, 505.0), (-141.5, 491.5), (-141.5, 501.0), (-151.0, 502.5),
                 (-143.5, 510.0), (-168.5, 510.5), (-159.5, 514.5), (-151.0, 512.5), (-146.0, 519.0),
                 (-154.0, 522.5), (-148.0, 537.0)],
    "ethos": [(-97.05, 486.0), (-93.35, 494.2), (-89.65, 502.4), (-85.95, 510.6), (-82.25, 518.8),
              (-78.55, 527.0), (-74.85, 535.2)],   # clear of the cycle path (check_tree_paths)
    "prusa": [(-66.0, 552.0), (-61.2, 570.0), (-55.6, 581.6), (-58.4, 592.0)],
    "ministry": [(-149.8, 561.5), (-147.2, 575.0), (-138.2, 573.0), (-133.4, 584.0), (-129.8, 594.0),
                 (-126.8, 604.0), (-123.6, 614.5), (-120.2, 631.0), (-117.4, 641.0), (-114.4, 653.0)],
}
CROWN_CLEAR = 1.2     # metres a trunk keeps off any lane edge

# Black "pastorał" lamps on the poles OpenStreetMap maps: two heads by the monuments, the church and
# Prusa (photos of 2024 and 2026), one elsewhere.
LAMP_BOX = (-192.0, 476.0, -44.0, 690.0)
DOUBLE_LAMPS = [(-99.3, 625.0), (-78.4, 622.9), (-95.2, 648.7), (-55.6, 667.7), (-116.7, 507.6), (-110.5, 591.3),
                (-126.7, 559.6), (-81.3, 596.5), (-68.0, 577.0), (-62.1, 618.5), (-113.0, 490.0), (-75.8, 542.4)]

def _first(p):
    return (p["p"][0], p["p"][1])


def _near(p, spots):
    return any(math.dist(_first(p), s) < MATCH for s in spots)


def _mine(p, box=BOX):
    """Every point of the path lies in the square."""
    q = p["p"]
    return all(box[0] <= q[i] <= box[2] and box[1] <= q[i + 1] <= box[3] for i in range(0, len(q) - 1, 2))


def _present(out):
    return any(p.get("k") == "cycle" and _near(p, GREY_PATHS[:1]) for p in out.get("paths", []))


def _trees():
    return [spot for group in TREES.values() for spot in group]


def _drop_own_trees(out):
    own = {(round(x, 2), round(z, 2)) for x, z in out.get(TREES_KEY, [])}
    if not own:
        return
    trees, crowns = out["trees3d"], out["trees3d_crown"]
    keep, scales = [], []
    for i in range(0, len(trees) - 5, 6):
        if (round(trees[i], 2), round(trees[i + 1], 2)) in own:
            continue
        keep.extend(trees[i:i + 6])
        scales.append(crowns[i // 6])
    out["trees3d"], out["trees3d_crown"] = keep, scales


def _plant(out):
    import bake_osm
    trees = out.setdefault("trees3d", [])
    crowns = out.setdefault("trees3d_crown", [])
    if len(crowns) * 6 != len(trees):
        raise ValueError("krzyzy_ground: trees3d and trees3d_crown are out of step")
    rows = []
    for k, (x, z) in enumerate(_trees()):
        grow = 0.92 + 0.04 * ((k * 7) % 5)   # no two neighbours the same size
        rows.extend([x, z, round(LIME[0] * grow, 2), round(LIME[1] * grow, 2), LIME[2], 0])
    scales = bake_osm.crown_scales(rows, out.get("roads", []))
    # The limes keep their places in the list when they all stand in it: other passes put their trees in
    # by place too, so taking these out and in again swapped them with powstancow_square's at every run
    # (check_post_passes), and lots.json names trees by number. New limes go in at the end.
    spots = {(round(x, 2), round(z, 2)): k for k, (x, z) in enumerate(_trees())}
    at = {}
    if out.get(TREES_KEY) == [[x, z] for x, z in _trees()]:
        for i in range(0, len(trees) - 5, 6):
            k = spots.get((round(trees[i], 2), round(trees[i + 1], 2)))
            if k is not None:
                at[k] = i
    if len(at) == len(spots):
        for k, i in at.items():
            trees[i:i + 6] = rows[k * 6:k * 6 + 6]
            crowns[i // 6] = scales[k]
    else:
        _drop_own_trees(out)
        out["trees3d"].extend(rows)
        out["trees3d_crown"].extend(scales)
    out[TREES_KEY] = [[x, z] for x, z in _trees()]


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map without
    the place (a test fixture, a bake of another corner) is left as it is."""
    if not _present(out):
        return "krzyzy_ground: the place is not in this map, nothing done"
    _plant(out)
    lines = out.setdefault("lines", [])
    railed = 0
    for line in lines:
        if line.get("k") == "fence" and _near(line, TRIANGLE_FENCES):
            line.update({"ty": RAIL, "hs": RAIL_H})
            railed += 1
    if railed != len(TRIANGLE_FENCES):
        raise ValueError(f"krzyzy_ground: {railed} of the triangle's {len(TRIANGLE_FENCES)} fences found")
    # A rail already in place keeps what later passes added to it (barrier_gates' gaps).
    rail = [v for p in ISLAND_RAIL for v in p]
    mine = [line for line in lines if line.get(TAG)]
    if [line["p"] for line in mine] != [rail]:
        lines[:] = [line for line in lines if not line.get(TAG)]
        lines.append({"k": "fence", "p": rail, "ty": RAIL, "tc": "context",
                      "sc": "S", "hs": RAIL_H, TAG: 1})
    grey = walks = 0
    for path in out.get("paths", []):
        if path.get("k") == "cycle" and _near(path, GREY_PATHS):
            path["tone"] = ASPHALT
            grey += 1
        elif path.get("k") == "foot" and _mine(path):
            path["tone"] = SLAB
            walks += 1
    if grey != len(GREY_PATHS):
        raise ValueError(f"krzyzy_ground: {grey} of {len(GREY_PATHS)} cycle paths found")
    paved = 0
    for surface in out.get("surfaces", []):
        if surface.get("k") == "paving" and _near(surface, SLAB_SURFACES):
            surface["tone"] = SLAB
            paved += 1
    out[STAMP] = VERSION
    return (f"krzyzy_ground: {len(_trees())} limes, {railed + 1} knee rails, {grey} grey cycle paths, "
            f"{walks} walks and {paved} corners in slabs")


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    import object_audit
    world = object_audit.World(out)
    trees = out["trees3d"]
    have = {(round(trees[i], 2), round(trees[i + 1], 2)) for i in range(0, len(trees) - 5, 6)}
    for x, z in _trees():
        if (round(x, 2), round(z, 2)) not in have:
            return f"the lime at ({x}, {z}) is missing"
        if world.in_building((x, z), 0.0):
            return f"the lime at ({x}, {z}) stands in a building"
        gap, _road = world.lane_gap((x, z))
        if gap < CROWN_CLEAR:
            return f"the lime at ({x}, {z}) is {gap:.1f} m from a lane"
    for line in out.get("lines", []):
        if (line.get(TAG) or (line.get("k") == "fence" and _near(line, TRIANGLE_FENCES))) and line.get("ty") != RAIL:
            return "a knee rail turned back into a tall fence"
        if line.get(TAG):
            q = line["p"]
            for i in range(0, len(q) - 3, 2):
                steps = max(1, math.ceil(math.dist(q[i:i + 2], q[i + 2:i + 4])))
                for k in range(steps + 1):
                    spot = tuple(q[i + a] + (q[i + 2 + a] - q[i + a]) * k / steps for a in (0, 1))
                    gap, _road = world.lane_gap(spot)
                    if gap < RAIL_CLEAR:
                        return f"the island's rail at ({spot[0]:.1f}, {spot[1]:.1f}) is {gap:.1f} m from a lane"
    return None


def objects(data):
    """The `point_fixes` area: every mapped lamp of the square as a pastorał, its arm over the nearest road."""
    import object_audit
    world = object_audit.World(data)
    lamps = []
    flat = data["lamps"]
    for i in range(0, len(flat) - 1, 2):
        x, z = flat[i], flat[i + 1]
        if not (LAMP_BOX[0] <= x <= LAMP_BOX[2] and LAMP_BOX[1] <= z <= LAMP_BOX[3]):
            continue
        road = world.lane_gap((x, z))[1]
        yaw = 0.0
        if road is not None:
            q = road["p"]
            best = min((_foot(x, z, q[j:j + 4]) for j in range(0, len(q) - 3, 2)), key=lambda f: math.dist(f, (x, z)))
            yaw = round(math.atan2(-(best[1] - z), best[0] - x), 2)   # the arm is the model's +x
        double = any(math.dist((x, z), d) < 1.5 for d in DOUBLE_LAMPS)
        lamps.append([x, z, yaw, "double_pendant" if double else "single_pendant"])
    return {"source": "Plac Trzech Krzyży after the rebuild (Mapillary 2026-05 to 09, ZDM; F 2026-12-22); "
                      "written by tools/krzyzy_ground.py --write-objects",
            "lamps": lamps}


def _foot(x, z, seg):
    ax, az, bx, bz = seg
    dx, dz = bx - ax, bz - az
    t = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz or 1.0)))
    return (ax + dx * t, az + dz * t)


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("krzyzy_ground: " + (err or "OK"))
        return 1 if err else 0
    if "--write-objects" in argv:
        with open(OBJECTS, encoding="utf-8") as f:
            text = f.read()
        book = json.loads(text)
        area = objects(out)
        book["point_fixes"][AREA] = area
        with open(OBJECTS, "w", encoding="utf-8") as f:
            f.write(json.dumps(book, ensure_ascii=False, indent=2) + ("\n" if text.endswith("\n") else ""))
        print(f"krzyzy_ground: {len(area['lamps'])} lamps written")
        return 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
