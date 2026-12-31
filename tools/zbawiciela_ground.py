#!/usr/bin/env python3
"""Plac Zbawiciela's ground: planted beds, paved tram tracks, one pavement tone, hedges and trees.

    python3 -I tools/zbawiciela_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/zbawiciela_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

The place of a still reel (F, 2026-12-24). Read off the 3D view from the reel's camera and Street View
of June and August 2026 (local refs/ only):
- BEDS: the wedges of the round lawn that OpenStreetMap calls a park are dark planted beds, not grass;
- TRAMS: the tracks across the circle and round the bend to Nowowiejska lie in brownish slabs, without
  open sleepers;
- PAVE: every pavement round the circle is one beige slab up to the kerb; the map had cream patches
  that stopped short of it, with bare grey between (CORNERS fills that, tagged `zb`);
- HEDGES along the north-east arc, tagged `zb`;
- TREES: the clipped round trees and balls of the café garden, the small cone-shaped evergreens in the
  beds and the trees by the tram bend. Scanned trees that stand for one of them are moved in place
  (MOVED), so no other tree changes its number; the rest are appended and kept in TREES_KEY.
The round pattern, parasols and the power box are game/scripts/zbawiciela_square.gd.
bake_osm.py and check_post_passes.py call `apply`. Standard library only, deterministic.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "zbawiciela_ground"
TREES_KEY = "zbawiciela_trees"
TAG = "zb"
VERSION = 1

MATCH = 0.6
LANE_CLEAR = 1.2      # metres a trunk keeps off any lane edge
BED = "#4b4038"
PAVE = "#b9b1a4"
TRAM_SLAB = "#a3968b"
# Areas, surfaces and tracks by their first point.
BEDS = [(-433.2, 1575.1), (-400.0, 1568.0), (-400.3, 1561.2), (-394.3, 1557.8)]
PAVED = [(-434.4, 1513.6), (-425.9, 1510.3), (-425.4, 1612.2), (-358.6, 1561.6), (-387.6, 1603.6)]
TRAM_BEDS = [(-426.8, 1551.9), (-437.9, 1524.5), (-439.9, 1515.5), (-409.8, 1598.8)]
TRACKS = [(-410.6, 1582.7), (-437.1, 1518.9), (-464.6, 1561.1), (-413.0, 1584.8)]
TRACK_COUNT = 7       # some of them start at one switch
SOUTH_TRACK = (-354.4, 1736.0)   # comes up Marszałkowska; only its last piece, on the circle, is paved
SOUTH_END = 150.0     # metres along it
# The pavement between a paved patch and the kerb: the patch's edge, then back along the kerb.
CORNERS = [
    # north, before Mokotowska 19
    [(-398.7, 1514.5), (-402.0, 1521.7), (-403.9, 1525.7), (-405.9, 1529.0), (-407.6, 1531.0),
     (-409.6, 1531.6), (-412.3, 1531.8), (-409.6, 1533.5), (-405.0, 1534.7), (-404.4, 1534.3),
     (-399.6, 1522.1), (-396.6, 1514.5)],
    # north-east, before the café garden
    [(-389.9, 1518.7), (-392.6, 1524.6), (-393.6, 1527.9), (-393.9, 1531.4), (-393.4, 1535.7),
     (-391.4, 1539.4), (-386.1, 1540.3), (-379.7, 1549.6), (-380.6, 1554.6), (-379.6, 1557.1),
     (-377.1, 1559.0), (-373.6, 1560.5), (-380.5, 1561.3), (-381.7, 1555.0), (-383.1, 1551.4),
     (-387.1, 1545.0), (-390.7, 1540.9), (-396.7, 1537.4), (-397.6, 1536.1), (-391.7, 1521.4)],
    # south-east, before Marszałkowska 37
    [(-374.1, 1570.3), (-377.4, 1571.3), (-380.9, 1574.0), (-380.9, 1579.0), (-387.9, 1589.6),
     (-392.1, 1591.2), (-393.4, 1595.0), (-393.9, 1598.4), (-394.3, 1591.1), (-392.6, 1589.6),
     (-387.0, 1582.6), (-382.9, 1574.3), (-381.4, 1570.7), (-380.9, 1568.7), (-371.4, 1569.0)],
    # south-west, before the round house's arcade
    [(-461.3, 1565.0), (-460.9, 1570.9), (-460.7, 1576.1), (-461.3, 1576.2), (-457.4, 1587.6),
     (-451.1, 1596.1), (-444.4, 1601.8), (-438.9, 1604.1), (-433.2, 1602.9), (-430.0, 1592.6),
     (-434.1, 1589.3), (-438.4, 1583.6), (-441.2, 1578.1), (-441.9, 1571.3), (-443.2, 1573.4),
     (-445.4, 1568.9), (-448.6, 1566.3), (-453.6, 1565.1)],
    # west, inside the tram bend
    [(-439.9, 1515.5), (-438.0, 1524.4), (-437.7, 1529.6), (-438.0, 1533.9), (-439.1, 1537.9),
     (-440.7, 1541.4), (-444.4, 1547.1), (-446.6, 1549.3), (-450.0, 1551.6), (-455.6, 1554.5),
     (-460.9, 1554.6), (-459.9, 1544.4), (-456.9, 1542.1), (-453.4, 1537.4), (-446.6, 1529.6),
     (-441.4, 1526.3), (-440.8, 1525.7), (-444.6, 1514.6)],
]
# The yard wings of Mokotowska 14 are a tenement; mapped as an office they got ribbon windows.
YARD_HOUSE = (-352.3, 1512.8)
YARD_KIND = "apartments"
YARD_WALL = "#e2d8bf"
YARD_ROOF = "#5f5d62"
HEDGES = [
    [(-387.8, 1535.5), (-385.7, 1536.1), (-383.3, 1537.6), (-380.3, 1540.8)],
    [(-378.5, 1543.4), (-377.0, 1546.5), (-376.4, 1549.8), (-376.9, 1552.3)],
]

# Tree rows are x, z, top, crown radius, crown base, kind (0 a leaf tree, 1 a conifer).
MOVED = [   # the scanned tree's spot, then the tree that really stands there
    ((-389.8, 1530.5), (-386.8, 1530.4, 5.0, 1.9, 1.7, 0)),
    ((-383.9, 1534.6), (-381.7, 1534.7, 5.2, 2.0, 1.7, 0)),
    ((-375.3, 1545.8), (-373.6, 1545.2, 5.0, 1.9, 1.7, 0)),
    ((-415.2, 1548.7), (-414.1, 1547.6, 2.6, 0.7, 0.2, 1)),
]
TREES = [
    (-377.6, 1539.0, 5.1, 2.0, 1.7, 0),
    (-389.8, 1532.9, 2.1, 1.0, 0.3, 0), (-374.2, 1555.1, 2.1, 1.0, 0.3, 0),
    (-410.1, 1550.4, 2.7, 0.7, 0.2, 1), (-405.5, 1553.9, 2.9, 0.75, 0.2, 1), (-401.0, 1557.2, 2.5, 0.65, 0.2, 1),
    (-406.6, 1570.4, 2.4, 0.6, 0.2, 1), (-420.3, 1578.6, 3.1, 0.7, 0.2, 1), (-424.7, 1581.0, 2.6, 0.7, 0.2, 1),
    (-442.6, 1536.6, 12.6, 3.6, 3.8, 0), (-441.6, 1530.4, 13.4, 3.7, 4.2, 0), (-447.4, 1543.6, 11.8, 3.4, 3.6, 0),
    # the yard behind the round house, and the old tree south-west of the church
    (-480.0, 1613.2, 12.4, 3.6, 3.8, 0), (-475.5, 1612.0, 11.2, 3.3, 3.4, 0), (-471.5, 1599.5, 12.0, 3.7, 4.0, 0),
    (-441.0, 1655.5, 15.0, 4.2, 4.6, 0),
]


def _first(item):
    return (item["p"][0], item["p"][1])


def _near(item, spots):
    return any(math.dist(_first(item), s) < MATCH for s in spots)


def _flat(points):
    return [v for p in points for v in p]


def _present(out):
    return any(a.get("k") == "park" and _near(a, BEDS[:1]) for a in out.get("areas", []))


def _tone(items, kind, spots, tone):
    found = [s for s in items if s.get("k") == kind and not s.get(TAG) and _near(s, spots)]
    if len(found) != len(spots):
        raise ValueError(f"zbawiciela_ground: {len(found)} of {len(spots)} {kind} pieces found")
    for s in found:
        s["tone"] = tone


def _own(items, rows):
    """Puts this pass's rows where its old ones stood (the end on a first run): later passes append."""
    at = next((i for i, s in enumerate(items) if s.get(TAG)), len(items))
    items[:] = [s for s in items if not s.get(TAG)]
    items[at:at] = rows


def _plant(out):
    import bake_osm
    trees = out["trees3d"]
    crowns = out["trees3d_crown"]
    if len(crowns) * 6 != len(trees):
        raise ValueError("zbawiciela_ground: trees3d and trees3d_crown are out of step")
    for spot, row in MOVED:
        at = [i for i in range(len(crowns)) if math.dist(trees[i * 6:i * 6 + 2], spot) < 0.05]
        if len(at) != 1:
            raise ValueError(f"zbawiciela_ground: {len(at)} scanned trees at {spot}")
        trees[at[0] * 6:at[0] * 6 + 6] = row
        crowns[at[0]] = bake_osm.crown_scales(list(row), out.get("roads", []))[0]
    rows = _flat(TREES)
    trees.extend(rows)
    crowns.extend(bake_osm.crown_scales(rows, out.get("roads", [])))
    out[TREES_KEY] = _spots()


def _spots():
    return [[t[0], t[1]] for t in TREES + [row for _spot, row in MOVED]]


def apply(out):
    """Puts this pass's ground in; returns a one-line summary. A map without the place (a test fixture,
    a bake of another corner) is left as it is."""
    if not _present(out):
        return "zbawiciela_ground: the place is not in this map, nothing done"
    if TREES_KEY not in out:   # else they stay where they are: another pass may have appended after them
        _plant(out)
    _tone(out["areas"], "park", BEDS, BED)
    surfaces = out["surfaces"]
    _tone(surfaces, "paving", PAVED, PAVE)
    _tone(surfaces, "ballast", TRAM_BEDS, TRAM_SLAB)
    _own(surfaces, [{"k": "paving", "p": _flat(c), "tone": PAVE, TAG: 1} for c in CORNERS])
    if not any(line.get(TAG) for line in out["lines"]):   # barrier_tiers has typed them since
        out["lines"].extend({"k": "hedge", "p": _flat(h), "ty": "hedge_low", "tc": "default", "sc": "S",
                             "hs": 0.9, TAG: 1} for h in HEDGES)
    tracks = [t for t in out.get("trams", []) if _near(t, TRACKS)]
    if len(tracks) != TRACK_COUNT:
        raise ValueError(f"zbawiciela_ground: {len(tracks)} of {TRACK_COUNT} tracks found")
    for t in tracks:
        t.pop("bed", None)
    for t in out["trams"]:
        if _near(t, [SOUTH_TRACK]) and "bed" in t:
            t["bed"] = [span for span in t["bed"] if span[0] < SOUTH_END]
    for b in out["buildings"]:
        if _near(b, [YARD_HOUSE]) and b["kind"] == "office":
            b["kind"] = YARD_KIND
            b["c"] = YARD_WALL
            b["rc"] = YARD_ROOF
    out[STAMP] = VERSION
    return (f"zbawiciela_ground: {len(BEDS)} beds, {len(CORNERS)} pavements to the kerb, {len(HEDGES)} hedges, "
            f"{len(TREES)} new trees, {len(MOVED)} moved, {len(tracks)} tracks without sleepers")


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
    for x, z in _spots():
        if (round(x, 2), round(z, 2)) not in have:
            return f"the tree at ({x}, {z}) is missing"
        if world.in_building((x, z), 0.0):
            return f"the tree at ({x}, {z}) stands in a building"
        gap, _road = world.lane_gap((x, z))
        if gap < LANE_CLEAR:
            return f"the tree at ({x}, {z}) is {gap:.1f} m from a lane"
    if any(a.get("tone") != BED for a in out["areas"] if a.get("k") == "park" and _near(a, BEDS)):
        return "a planted bed is grass again"
    if any("bed" in t for t in out.get("trams", []) if _near(t, TRACKS)):
        return "the circle's tracks have sleepers again"
    if any(b["kind"] == "office" for b in out["buildings"] if _near(b, [YARD_HOUSE])):
        return "Mokotowska 14's yard wings are an office again"
    if sum(1 for s in out["surfaces"] if s.get(TAG)) != len(CORNERS):
        return "a pavement by the kerb is missing or doubled"
    if sum(1 for line in out["lines"] if line.get(TAG)) != len(HEDGES):
        return "a hedge is missing or doubled"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("zbawiciela_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
