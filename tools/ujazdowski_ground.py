#!/usr/bin/env python3
"""Zamek Ujazdowski and the terrace by Kanał Piaseczyński: paving, car park, park trees, footbridge deck.

    python3 -I tools/ujazdowski_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/ujazdowski_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

The ground of a still reel's place (F, 2026-12-24); the houses and the bridge's arch are
game/scripts/landmarks/ujazdowski.gd and game/scripts/ujazdowski_park.gd. Read off the 3D view from
above and Street View of June 2026 (local refs/ only). The map had green lawns with thin walks where the
real place is paved:
- TERRACE: one paved square of 39 x 117 m between the castle and the canal; its lawns, beds and two basins
  are the map's own areas, so the paving is laid in bands round them;
- FORECOURT and CAR PARK: grey pavers from wall to wall, the service ways across them in the same grey;
- WALKS: the terrace's and the forecourt's walks take their paving, the cycle path by the canal and on the footbridge is grey asphalt;
- CARS: five more parked cars along the car park's north side;
- TREES: the park is a closed wood in the 3D view, the tree scan has gaps. New trees stand between the
  scan's crowns, off every way, wall, stair and mapped lawn;
- FOOTBRIDGE (over Trasa Łazienkowska): the deck is a gentle hump with a pale steel railing (`rail`,
  map_builder.gd _build_bridge_structures); the bake had sunk it on the road between its ends.
bake_osm.py and check_post_passes.py call `apply`. Standard library only, deterministic.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "ujazdowski_ground"
TREES_KEY = "ujazdowski_trees"
CARS_KEY = "ujazdowski_cars"
TAG = "zamek_uj"
VERSION = 2          # 2: a tree off the footbridge

SLAB = "#cec7ba"       # the terrace's pale warm slabs
PAVERS = "#a7a39b"     # the forecourt's grey pavers
CARPARK = "#8b8b8c"
ASPHALT = "#8f8e8a"    # the cycle paths
DECK = "#aaa69d"       # the footbridge's walkway
RAILING = "#c3cbc6"
PITCH = "#4f8a66"      # the Agrykola pitch's blue green
COURT = "#a84f42"
GREENS = [((653.0, 1700.7), PITCH), ((701.4, 1730.7), COURT), ((691.8, 1732.7), COURT), ((710.7, 1731.5), COURT)]   # pitches by the middle of their box

# The terrace's frame: u east, v south.
ORIGIN = (591.6, 1607.0)
TURN = math.radians(2.15)
HALF_U = 19.5
HALF_V = 58.5
COLUMNS = [(-14.7, -5.9), (-3.25, 3.7), (6.5, 15.4)]
# Rows of lawns, north to south; the two rows of flower beds have no middle one.
ROWS = [(-54.9, -46.15, 3), (-42.8, -35.5, 3), (-33.1, -24.7, 3), (-19.5, -10.95, 2),
        (11.5, 20.1, 2), (25.2, 34.0, 3), (36.9, 44.0, 3), (47.0, 55.6, 3)]
LANDING = (19.5, 26.0, -28.0, 30.0)   # the wider middle towards the canal: u0, u1, v0, v1

FORECOURT = [(413.8, 1563.5), (428.6, 1567.6), (426.6, 1590.2), (431.6, 1595.4), (431.2, 1609.6), (425.4, 1620.4),
             (425.0, 1631.0), (433.6, 1634.6), (433.4, 1641.0), (400.0, 1640.6), (394.4, 1631.6), (394.6, 1601.2),
             (402.0, 1597.8), (408.4, 1586.0), (408.7, 1569.0)]
YARD = [(438.1, 1543.8), (480.9, 1551.2), (486.4, 1564.2), (484.6, 1571.6), (436.0, 1569.9), (429.6, 1566.4),
        (436.2, 1557.5)]
# Service ways by their first and last point.
WAYS = {
    PAVERS: [((416.2, 1636.7), (417.8, 1593.8)), ((417.8, 1593.8), (397.4, 1639.9)), ((417.8, 1593.8), (418.6, 1568.4)),
             ((397.4, 1639.9), (416.2, 1636.7)), ((418.6, 1568.4), (436.8, 1566.3)), ((416.2, 1636.7), (416.8, 1720.3))],
    CARPARK: [((436.8, 1566.3), (436.8, 1566.3))],
}
WALKS_BOX = (568.0, 1545.0, 617.0, 1669.0)   # x0, z0, x1, z1: walks wholly inside are the terrace's
FORECOURT_WALKS = [((343.8, 1597.6), (433.1, 1600.7)), ((417.9, 1587.7), (407.2, 1587.2)), ((396.3, 1548.3), (418.6, 1568.4))]
WEST_SLABS = [(543.9, 1585.7), (539.0, 1610.0), (560.3, 1596.0)]   # the two landings above it
PROMENADE = (612.0, 1500.0, 640.0, 1720.0)   # the cycle path by the canal crosses this box
BRIDGE = ((368.9, 1472.3), (394.7, 1536.0))
BRIDGE_ENDS = (9.4, 9.45)
HUMP = 1.15            # metres over the straight line in the middle
BRIDGE_HALF = 1.75

# x, z, yaw (map_builder.gd PARKED_FOOT: the length lies along local z), paint.
CARS = [(455.6, 1549.4, -0.17, 4), (458.6, 1549.9, 2.97, 7), (461.7, 1550.4, -0.17, 3), (467.7, 1551.5, 2.97, 9),
        (470.8, 1552.0, -0.17, 2), (473.9, 1552.5, 2.97, 1), (477.0, 1553.0, -0.17, 0)]
CAR_CLEAR = 2.35

# Crown radius, then trunks as (x, z), west to east.
TREES = {
    5.6: [
        (336.2, 1571.8), (347.1, 1583.9), (373.4, 1475.5), (386.9, 1641.1), (390.8, 1547.6), (410.7, 1509.3),
        (418, 1555), (423.6, 1656.4), (424.3, 1647.1), (436.4, 1498.6), (446.8, 1529.2), (481.1, 1520.9),
        (495.6, 1563.4), (510.4, 1561.9), (518.3, 1535.1), (521, 1675.1), (522.7, 1659.1), (527.2, 1695.1),
        (528, 1533.8), (532.7, 1614.9), (534, 1601), (539, 1647.1), (541.7, 1571.3), (544.4, 1654.9), (545.2,
        1562.2), (555.1, 1564.3), (561.9, 1690), (562.8, 1559.6), (573.2, 1676.7), (587.7,
        1671.5), (594, 1685), (599.2, 1722.3), (600.8, 1704.3), (627.4, 1645.5)],
    5.2: [
        (337.7, 1603.3), (340, 1563.3), (364.9, 1555.1), (368.6, 1533.8), (377.5, 1529.1), (378.9, 1602.7),
        (381.6, 1553.5), (394.7, 1517.2), (396.2, 1532.7), (400.2, 1646.6), (405.1, 1551.8), (409.3, 1519.1),
        (411.5, 1651.2), (419.5, 1527.2), (420.7, 1505.5), (429, 1515.5), (432.9, 1558.2), (434.1, 1548.7),
        (438.9, 1650.3), (463, 1526.9), (473.7, 1531), (494.2, 1599.7), (494.5, 1643.9), (498.4, 1532.3),
        (506.3, 1644.4), (507.8, 1663.6), (531.5, 1587.3), (541.6, 1584.2), (548.2, 1646.8), (548.6, 1547),
        (558.6, 1546.6), (563.8, 1667.5), (568.2, 1659.4), 
        (576.6, 1689), (577.4, 1667.5), (587.4, 1704.1), (590.6, 1712.3), (595.2, 1694.7), (596.1, 1669.3)],
    4.8: [
        (337.4, 1620.4), (346.3, 1611.2), (347, 1546.7), (348.9, 1626.1), (350.1, 1573.8), (353.9, 1534.5),
        (361.6, 1528), (364.8, 1587.8), (365, 1605.2), (369.1, 1635.4), (372.5, 1610.3), (373.6, 1591.6),
        (374.8, 1538.9), (382.3, 1487.3), (386.9, 1574.6), (393.1, 1482.2), (403.2, 1513.3), (403.4, 1541.1),
        (426.8, 1545.3), (436.5, 1534.7), (450.1, 1540.5), (451.7, 1504.7), (455.4, 1514.8), (467.4, 1536.4),
        (471, 1522.8), (496, 1591.7), (498, 1609), (499.2, 1662.4), (505, 1573.3), (510, 1685.2), (510.1,
        1672.8), (519.1, 1568.2), (531.2, 1627.9), (533.1, 1637.4), (534.3, 1665.6), (534.7, 1655.2), (537.7,
        1699), (540.7, 1634.5), (546.9, 1698.8), (550.3, 1579.8), (551.4, 1556.4), (553, 1654.4), (554.6,
        1700.9), (558.1, 1617.5), (558.3, 1598.1), (560.5, 1642.2), (562.5, 1679.3), (569.8, 1706.2), (579.2, 1697.5), (614.3, 1649), (616.6, 1673)],
    4.0: [
        (331.1, 1614.8), (364.1, 1595.6), (453.3, 1533.9), (494.6, 1622.1), (497.4, 1539.6), (498.9, 1628.4),
        (512.3, 1542.6), (514.9, 1667.3), (524.9, 1666.6), (540.4, 1619.4), (557.7, 1624.7), (565.5, 1698.4)],
    3.4: [
        (353.7, 1541.2), (357.5, 1603.2), (371.9, 1603.4), (373.7, 1570.2), (399.9, 1519), (411, 1557.2),
        (416.4, 1514.2), (433.3, 1541.7), (436.4, 1522.8), (444.8, 1505.8), (458.7, 1521), (465.8, 1546.3),
        (485.2, 1675), (490.6, 1627.6), (491.5, 1582), (492.2, 1673.2), (496, 1669), (497.7, 1615.8), (505.5,
        1526.4), (513.5, 1554.9), (513.8, 1679.6), (523.6, 1562.9), (534.8, 1563.6), (537.5, 1578.4), (543.1,
        1554.9), (544.7, 1629.2), (548.5, 1638.1), (550.2, 1570.7), (558.9, 1658.5), (562.8, 1634.4), (566.9,
        1571.4), (569.9, 1690.6), (576.4, 1703.7), (580.6, 1708.3), (586.1, 1678.6), (591.6, 1677.7), (600.5,
        1679.8), (650.4, 1581.8)],
}
# The slope down to Trasa Łazienkowska and the two trees on the forecourt, crown radius by tree.
SLOPE = [(347.9, 1533.2, 3.4), (343.1, 1539.2, 4.4), (330.8, 1540.9, 5.2), (327.1, 1548.8, 4.8), (319.7, 1545.2, 4.4),
         (313.5, 1552.2, 5.2), (321.2, 1552.8, 3.4), (303.3, 1558.7, 4.4), (297.3, 1554.0, 4.4), (293.7, 1571.7, 4.8),
         (285.3, 1570.8, 4.4), (281.0, 1560.8, 5.2), (307.2, 1590.8, 4.8), (318.3, 1591.4, 5.2), (326.3, 1589.7, 4.8),
         (301.3, 1599.3, 5.2), (405.8, 1590.2, 3.4), (406.0, 1602.6, 3.2)]
# Poplars between Trasa Łazienkowska and its slip road: tall and narrow.
POPLARS = [(314.6, 1503.0), (310.6, 1503.6), (306.0, 1503.2)]
TOP = 3.55             # a tree's height over its crown radius, as the scan's trees here have it
WAY_CLEAR = 2.5


def _world(u, v):
    c, s = math.cos(TURN), math.sin(TURN)
    return (round(ORIGIN[0] + c * u - s * v, 2), round(ORIGIN[1] + s * u + c * v, 2))


def _rect(u0, u1, v0, v1):
    return [_world(u0, v0), _world(u1, v0), _world(u1, v1), _world(u0, v1)]


def terrace():
    """The paving's pieces: bands between the rows of lawns, and what is left inside each row."""
    out, v = [], -HALF_V
    for v0, v1, n in ROWS:
        out.append(_rect(-HALF_U, HALF_U, v, v0))
        cols = COLUMNS if n == 3 else [COLUMNS[0], COLUMNS[2]]
        u = -HALF_U
        for u0, u1 in cols:
            out.append(_rect(u, u0, v0, v1))
            u = u1
        out.append(_rect(u, HALF_U, v0, v1))
        v = v1
    out.append(_rect(-HALF_U, HALF_U, v, HALF_V))
    out.append(_rect(*LANDING))
    return out


def _surfaces():
    rows = [("paving", ring, SLAB) for ring in terrace()]
    rows += [("paving", FORECOURT, PAVERS), ("paving", YARD, CARPARK)]
    return [{"k": k, "p": [v for pt in ring for v in pt], "tone": tone, TAG: 1} for k, ring, tone in rows]


def _spots():
    return [spot for spots in TREES.values() for spot in spots] + [t[:2] for t in SLOPE] + POPLARS


def _tree_rows():
    """trees3d rows: x, z, top, crown radius, crown base, 0 (a leaf tree)."""
    rows = []
    groups = [[(x, z, crown) for x, z in spots] for crown, spots in TREES.items()] + [SLOPE]
    for spots in groups:
        for k, (x, z, crown) in enumerate(spots):
            grow = 0.9 + 0.05 * ((k * 7) % 5)   # no two neighbours the same size
            rows.append([x, z, round(crown * TOP * grow, 2), round(crown * grow, 2), round(crown * 1.15 * grow, 2), 0])
    rows += [[x, z, 17.0 + k % 2, 1.9, 1.6, 0] for k, (x, z) in enumerate(POPLARS)]
    return rows


def _first_row(flat, step, spots):
    """The index of the first row standing on one of `spots`, else the number of rows."""
    want = {(round(x, 2), round(z, 2)) for x, z in spots}
    n = len(flat) // step
    return next((i for i in range(n) if (round(flat[i * step], 2), round(flat[i * step + 1], 2)) in want), n)


def _plant(out):
    """Trees and cars go in once, before St Florian's: florian_ground.py takes its own out and puts them
    back at the end on every run, and lots.json names earlier rows by number."""
    import bake_osm
    trees, crowns = out.setdefault("trees3d", []), out.setdefault("trees3d_crown", [])
    if len(crowns) * 6 != len(trees):
        raise ValueError("ujazdowski_ground: trees3d and trees3d_crown are out of step")
    if TREES_KEY in out:
        raise ValueError("ujazdowski_ground: other trees of this pass are in the map: bake it again")
    flat = [v for row in _tree_rows() for v in row]
    at = min(_first_row(trees, 6, out.get(key, [])) for key in ("florian_trees", "mdm_square_trees", "deska_trees"))
    out["trees3d"] = trees[:at * 6] + flat + trees[at * 6:]
    out["trees3d_crown"] = crowns[:at] + bake_osm.crown_scales(flat, out.get("roads", [])) + crowns[at:]
    out[TREES_KEY] = [[x, z] for x, z in _spots()]
    parked = out.setdefault("parked", [])
    at = _first_row(parked, 4, out.get("florian_cars", []))
    out["parked"] = parked[:at * 4] + [v for car in CARS for v in car] + parked[at * 4:]
    out[CARS_KEY] = [[c[0], c[1]] for c in CARS]


def _ends(item):
    p = item["p"]
    return ((p[0], p[1]), (p[-2], p[-1]))


def _way(items, ends):
    return [r for r in items if max(math.dist(a, b) for a, b in zip(_ends(r), ends)) < 0.6]


def _box_hit(item, box, whole):
    p = item["p"]
    inside = [box[0] <= p[i] <= box[2] and box[1] <= p[i + 1] <= box[3] for i in range(0, len(p) - 1, 2)]
    return all(inside) if whole else sum(inside) >= 2


def _deck(out):
    found = [d for d in out.get("decks", {}).get("pieces", []) if d.get("k") == "path" and _way([d], BRIDGE)]
    return found[0] if found else None


def _deck_heights(p):
    pts = [(p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)]
    length = math.dist(pts[0], pts[-1])
    out = []
    for q in pts:
        f = math.dist(pts[0], q) / length
        out.append(round(BRIDGE_ENDS[0] + (BRIDGE_ENDS[1] - BRIDGE_ENDS[0]) * f + HUMP * 4.0 * f * (1.0 - f), 2))
    return out


def _present(out):
    return _deck(out) is not None


def apply(out):
    """Puts this pass's ground in; returns a one-line summary. A map without the place (a test fixture, a
    bake of another corner) is left as it is."""
    if not _present(out):
        return "ujazdowski_ground: the place is not in this map, nothing done"
    if out.get(TREES_KEY) != [[x, z] for x, z in _spots()]:
        _plant(out)
    surfaces = out.setdefault("surfaces", [])
    at = next((i for i, s in enumerate(surfaces) if s.get(TAG)), len(surfaces))
    surfaces[:] = [s for s in surfaces if not s.get(TAG)]
    surfaces[at:at] = _surfaces()
    for s in surfaces:
        if s.get("k") == "paving" and any(math.dist((s["p"][0], s["p"][1]), q) < 0.6 for q in WEST_SLABS):
            s["tone"] = SLAB
    for tone, ways in WAYS.items():
        for ends in ways:
            found = _way(out["roads"], ends)
            if len(found) != 1:
                raise ValueError(f"ujazdowski_ground: {len(found)} service ways from {ends[0]} to {ends[1]}")
            found[0]["tone"] = tone
    for area in out["areas"]:
        for (x, z), tone in GREENS:
            xs, zs = area["p"][0::2], area["p"][1::2]
            if area["k"] == "pitch" and math.dist(((min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2), (x, z)) < 2.0:
                area["tone"] = tone
    walks = 0
    for path in out["paths"]:
        if path["k"] == "foot" and _box_hit(path, WALKS_BOX, True):
            path["tone"] = SLAB
            walks += 1
        elif path["k"] == "foot" and any(_way([path], ends) for ends in FORECOURT_WALKS):
            path["tone"] = PAVERS
        elif path["k"] == "cycle" and _box_hit(path, PROMENADE, False):
            path["tone"] = ASPHALT
        elif path["k"] == "cycle" and _way([path], BRIDGE):
            path["tone"] = DECK
            path["w"] = round(2.0 * BRIDGE_HALF - 0.1, 2)
    deck = _deck(out)
    deck.update(h=_deck_heights(deck["p"]), l=BRIDGE_HALF, r=BRIDGE_HALF, rail=RAILING)
    out[STAMP] = VERSION
    return f"ujazdowski_ground: {len(_surfaces())} paved pieces, {walks} walks, {len(_spots())} trees, {len(CARS)} cars, the footbridge"


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG)) != len(_surfaces()):
        return "the paving is missing or doubled"
    if _deck(out).get("h") != _deck_heights(_deck(out)["p"]):
        return "the footbridge lost its hump"
    import object_audit
    world = object_audit.World(out)
    trees, parked = out["trees3d"], out["parked"]
    have = {(round(trees[i], 2), round(trees[i + 1], 2)) for i in range(0, len(trees) - 5, 6)}
    for x, z in _spots():
        if (round(x, 2), round(z, 2)) not in have:
            return f"the tree at ({x}, {z}) is missing"
        if world.in_building((x, z), 0.0) or world.on_steps((x, z)):
            return f"the tree at ({x}, {z}) stands in a building or on stairs"
        gap, _road = world.lane_gap((x, z))
        if gap < WAY_CLEAR:
            return f"the tree at ({x}, {z}) is {gap:.1f} m from a lane"
    cars = [(parked[i], parked[i + 1]) for i in range(0, len(parked) - 3, 4)]
    for x, z, _yaw, _paint in CARS:
        mates = sum(1 for c in cars if math.dist(c, (x, z)) < CAR_CLEAR)
        if mates != 1:
            return f"{mates} parked cars stand at ({x}, {z}), not one"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("ujazdowski_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
