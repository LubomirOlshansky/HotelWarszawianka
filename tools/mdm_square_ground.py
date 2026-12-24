#!/usr/bin/env python3
"""Plac Konstytucji (MDM) round its car park: the young trees, pale slabs and paved tram bed.

    python3 -I tools/mdm_square_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/mdm_square_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

The square's car park is tools/mdm_ground.py; this is the ground round it (F, 2026-12-22: the place of
a still reel, "add what makes it live"). Read off the 3D view's top pictures and street photos of 2026
(local refs/mdm/ only):
- TREES: the tree scan has none of the young trees on the two long pavements, on Marszałkowska's east
  side and in the yards behind the blocks. Appended to trees3d; TREES_KEY keeps them, so a re-run takes
  its own out first and no other tree changes its number (lots.json edits trees by number);
- SLAB: the pavements of the square are one pale warm slab (the red pattern on it is
  game/scripts/mdm_square.gd);
- TRAM BED: across the square the tracks lie in pale concrete slabs without sleepers, south of it in
  grass; the map had gravel.
bake_osm.py and check_post_passes.py call `apply`. Standard library only, deterministic.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "mdm_square_ground"
TREES_KEY = "mdm_square_trees"
VERSION = 1

MATCH = 0.6
LANE_CLEAR = 1.2      # metres a trunk keeps off any lane edge
SLAB = "#bab2a5"      # the pavements' pale warm slab
TRAM_SLAB = "#a5a199"  # the concrete round the rails
TRAM_GRASS = "#4f6233"
# Surfaces and tram beds by their first point.
SLAB_SURFACES = [(-446.8, 1291.9), (-577.1, 1336.3), (-425.1, 1353.3), (-550.0, 1149.5), (-576.5, 1183.7),
                 (-536.9, 1222.4)]
SQUARE_BEDS = [(-542.9, 1215.9), (-553.1, 1207.8), (-495.8, 1343.9), (-488.5, 1364.4), (-487.0, 1368.7)]
GRASS_BEDS = [(-484.8, 1374.5)]
BOX = (-630.0, 1040.0, -395.0, 1530.0)   # x0, z0, x1, z1: footways wholly inside get the slab
TRACKS = [(-433.9, 1518.6), (-573.4, 1174.9)]   # the two tracks through the square: no sleepers

# (top, crown radius, crown base), then trunks as (x, z).
TREES = {
    # the long north-east pavement, young trees in two loose rows
    "ne": ((7.2, 2.9, 2.0), [
        (-525, 1199), (-521.4, 1207.4), (-514.6, 1211.5), (-518.5, 1218.5), (-511.6, 1219.5),
        (-511.3, 1229), (-513, 1236), (-506, 1238.5), (-510.5, 1242.5), (-504, 1245.5), (-505.5, 1251.5),
        (-499.6, 1252), (-503.6, 1257.5), (-498.6, 1259.5), (-500.6, 1265.5), (-494, 1267),
        (-497.6, 1271.5), (-490.6, 1279), (-487.6, 1287), (-481, 1299.5)]),
    # the north-west pavement, both sides of its cycle path
    "nw": ((7.0, 2.7, 2.0), [
        (-598.2, 1233.5), (-594.8, 1241.9), (-593.4, 1247.5), (-592.6, 1252.8), (-588.8, 1260.5),
        (-586.2, 1266.8), (-584, 1273.5), (-581.8, 1279.8), (-580, 1285.2), (-577, 1292), (-574.6, 1298),
        (-571.5, 1305.5), (-589.4, 1236.5), (-586, 1245.5), (-581.3, 1259), (-577.8, 1268),
        (-575.6, 1274.5), (-571, 1286), (-567.8, 1296)]),
    # Marszałkowska's east pavement north of the square
    "north_e": ((7.4, 2.5, 2.2), [
        (-592, 1072), (-585.6, 1089), (-581, 1094.5), (-577.9, 1098.5), (-577, 1107), (-578.2, 1112.5),
        (-570, 1127.5), (-568, 1134), (-567, 1141), (-564.6, 1147), (-562, 1156.5), (-558.5, 1161)]),
    # the old grove before the east block
    "forecourt": ((17.5, 4.4, 5.5), [
        (-446.2, 1319), (-444.4, 1326.5), (-441.6, 1334), (-438, 1342), (-447.5, 1329.5), (-445, 1340.5)]),
    # the yard of Mokotowska 25
    "yard_e": ((12.0, 3.4, 3.6), [
        (-396, 1352), (-383, 1356), (-367, 1356), (-361, 1361), (-391, 1361), (-380.8, 1385.5),
        (-408.5, 1386), (-392, 1392.5), (-384.5, 1396.5), (-399, 1399.4), (-385.5, 1411.5), (-380.5, 1418),
        (-385, 1425), (-385, 1433), (-413, 1409), (-404, 1471.5)]),
    # the yards by Willa Struvego and Koszykowa
    "yard_n": ((11.0, 3.3, 3.2), [
        (-673, 1112), (-669.5, 1118.5), (-662, 1114), (-658.5, 1121), (-671, 1129), (-662.5, 1129),
        (-655, 1141.5), (-660.5, 1144), (-642.5, 1150.5), (-685.5, 1143.5), (-684.5, 1149.5), (-666, 1106),
        (-675.5, 1105), (-712.5, 1211.5), (-706, 1215.5)]),
    # the west block's court
    "court_w": ((10.0, 3.0, 3.0), [
        (-516, 1441), (-513, 1450), (-518, 1458), (-512.5, 1464)]),
}


def _first(item):
    return (item["p"][0], item["p"][1])


def _near(item, spots):
    return any(math.dist(_first(item), s) < MATCH for s in spots)


def _inside(item):
    q = item["p"]
    return all(BOX[0] <= q[i] <= BOX[2] and BOX[1] <= q[i + 1] <= BOX[3] for i in range(0, len(q) - 1, 2))


def _present(out):
    return any(s.get("k") == "ballast" and _near(s, SQUARE_BEDS[:1]) for s in out.get("surfaces", []))


def _trees():
    return [spot for _size, spots in TREES.values() for spot in spots]


def _rows():
    """trees3d rows: x, z, top, crown radius, crown base, 0 (a leaf tree)."""
    rows = []
    for (top, crown, base), spots in TREES.values():
        for k, (x, z) in enumerate(spots):
            grow = 0.88 + 0.05 * ((k * 7) % 5)   # no two neighbours the same size
            rows.extend([x, z, round(top * grow, 2), round(crown * grow, 2), round(base * grow, 2), 0])
    return rows


def _plant(out):
    import bake_osm
    trees = out.setdefault("trees3d", [])
    crowns = out.setdefault("trees3d_crown", [])
    if len(crowns) * 6 != len(trees):
        raise ValueError("mdm_square_ground: trees3d and trees3d_crown are out of step")
    # Its own trees out first, each the last one on its spot: a scanned tree that lots.json moves can
    # stand on the very same numbers, and taking that one out shifts every tree edit after it.
    own = {(round(x, 2), round(z, 2)) for x, z in out.get(TREES_KEY, [])}
    gone = set()
    for i in range(len(crowns) - 1, -1, -1):
        spot = (round(trees[i * 6], 2), round(trees[i * 6 + 1], 2))
        if spot in own:
            own.discard(spot)
            gone.add(i)
    if gone:
        trees = [v for i in range(len(crowns)) if i not in gone for v in trees[i * 6:i * 6 + 6]]
        crowns = [c for i, c in enumerate(crowns) if i not in gone]
    rows = _rows()
    out["trees3d"] = trees + rows
    out["trees3d_crown"] = crowns + bake_osm.crown_scales(rows, out.get("roads", []))
    out[TREES_KEY] = [[x, z] for x, z in _trees()]


def _planted(out):
    """True when the map holds exactly this file's trees (their rows, not only their places)."""
    if out.get(TREES_KEY) != [[x, z] for x, z in _trees()]:
        return False
    trees, rows = out["trees3d"], _rows()
    have = {tuple(trees[i:i + 6]) for i in range(0, len(trees) - 5, 6)}
    return all(tuple(rows[i:i + 6]) in have for i in range(0, len(rows), 6))


def _tone(items, kind, spots, tone):
    found = [s for s in items if s.get("k") == kind and _near(s, spots)]
    if len(found) != len(spots):
        raise ValueError(f"mdm_square_ground: {len(found)} of {len(spots)} {kind} surfaces found")
    for s in found:
        s["tone"] = tone


def apply(out):
    """Puts this pass's ground in (its old trees out first); returns a one-line summary. A map without
    the place (a test fixture, a bake of another corner) is left as it is."""
    if not _present(out):
        return "mdm_square_ground: the place is not in this map, nothing done"
    if not _planted(out):   # else they stay where they are: another pass may have appended after them
        _plant(out)
    surfaces = out["surfaces"]
    _tone(surfaces, "paving", SLAB_SURFACES, SLAB)
    _tone(surfaces, "ballast", SQUARE_BEDS, TRAM_SLAB)
    _tone(surfaces, "ballast", GRASS_BEDS, TRAM_GRASS)
    walks = 0
    for path in out.get("paths", []):
        if path.get("k") == "foot" and _inside(path):
            path["tone"] = SLAB
            walks += 1
    tracks = [t for t in out.get("trams", []) if _near(t, TRACKS)]
    if len(tracks) != len(TRACKS):
        raise ValueError(f"mdm_square_ground: {len(tracks)} of {len(TRACKS)} tracks found")
    for t in tracks:
        t.pop("bed", None)
    out[STAMP] = VERSION
    return f"mdm_square_ground: {len(_trees())} trees, {walks} walks in slabs, {len(tracks)} tracks without sleepers"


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
            return f"the tree at ({x}, {z}) is missing"
        if world.in_building((x, z), 0.0):
            return f"the tree at ({x}, {z}) stands in a building"
        gap, _road = world.lane_gap((x, z))
        if gap < LANE_CLEAR:
            return f"the tree at ({x}, {z}) is {gap:.1f} m from a lane"
    if any("bed" in t for t in out.get("trams", []) if _near(t, TRACKS)):
        return "the square's tracks have sleepers again"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("mdm_square_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
