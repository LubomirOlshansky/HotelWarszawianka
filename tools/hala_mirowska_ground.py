#!/usr/bin/env python3
"""The parked cars and missing trees round Plac Mirowski, as the real street has them (F, 2026-12-22: Hala Mirowska as a
reel place; docs/landmarks/specs/mirowska.md).

    python3 -I tools/hala_mirowska_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/hala_mirowska_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (Google 3D Tiles through the game's own camera, Mapillary 2019 to 2025, Street View of May 2026;
local refs only): cars stand nose-in and nearly bumper to bumper down both sides of the street by the halls,
and fill the car parks east of Hala Gwardii and between the tall blocks. The bake had kept about a third.

What this does on the finished map data: CARS stand in the empty places of the rows that were already there
(same line, same heading), about one place in thirteen stays empty. CARS_KEY keeps them, so a second run
takes out its own first. TREES (kept in TREES_KEY the same way) are the clump by the pavilion at the avenue
and the crowns that close the park's edge behind the market stalls. Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "hala_mirowska_ground"
VERSION = 1
CARS_KEY = "hala_mirowska_cars"
TREES_KEY = "hala_mirowska_trees"
PLACE = (-1894.0, -1384.0, -650.0, -500.0)   # x0, x1, z0, z1 of the view's streets

# (x, z, yaw)
CARS = [
    (-1862.88, -550.61, -2.9), (-1855.6, -552.42, -2.9), (-1850.75, -553.63, -2.9), (-1848.33, -554.24, -2.9), (-1845.9, -554.84, -2.9),
    (-1838.62, -556.65, -2.9), (-1836.2, -557.26, -2.9), (-1831.35, -558.47, -2.9), (-1828.92, -559.08, -2.9), (-1826.5, -559.68, -2.9),
    (-1824.08, -560.28, -2.9), (-1819.22, -561.5, -2.9), (-1816.8, -562.1, -2.9), (-1814.38, -562.71, -2.9), (-1811.95, -563.31, -2.9),
    (-1809.53, -563.91, -2.9), (-1807.1, -564.52, -2.9), (-1799.83, -566.34, -2.9), (-1797.4, -566.94, -2.9), (-1790.12, -568.75, -2.9),
    (-1785.28, -569.97, -2.9), (-1782.85, -570.57, -2.9), (-1780.42, -571.17, -2.9), (-1778.0, -571.78, -2.9), (-1775.58, -572.38, -2.9),
    (-1773.15, -572.99, -2.9), (-1765.88, -574.8, -2.9), (-1761.03, -576.01, -2.9), (-1758.6, -576.62, -2.9), (-1756.17, -577.23, -2.9),
    (-1753.75, -577.83, -2.9), (-1748.9, -579.04, -2.9), (-1746.47, -579.64, -2.9), (-1741.62, -580.86, -2.9), (-1731.92, -583.27, -2.9),
    (-1724.65, -585.09, -2.9), (-1722.23, -585.69, -2.9), (-1719.8, -586.3, -2.9), (-1717.38, -586.9, -2.9), (-1714.95, -587.51, -2.9),
    (-1712.53, -588.12, -2.9), (-1710.1, -588.72, -2.9), (-1705.25, -589.93, -2.9), (-1702.83, -590.53, -2.9), (-1700.4, -591.14, -2.9),
    (-1697.98, -591.75, -2.9), (-1695.55, -592.35, -2.9), (-1693.12, -592.95, -2.9), (-1690.7, -593.56, -2.9), (-1688.28, -594.16, -2.9),
    (-1685.85, -594.77, -2.9), (-1683.43, -595.38, -2.9), (-1681.0, -595.98, -2.9), (-1678.58, -596.58, -2.9), (-1673.73, -597.79, -2.9),
    (-1671.3, -598.4, -2.9), (-1668.88, -599.0, -2.9), (-1666.45, -599.61, -2.9), (-1664.03, -600.21, -2.9), (-1661.6, -600.82, -2.9),
    (-1659.18, -601.42, -2.9), (-1656.75, -602.03, -2.9), (-1654.33, -602.63, -2.9), (-1651.9, -603.24, -2.9), (-1649.48, -603.85, -2.9),
    (-1647.05, -604.45, -2.9), (-1630.08, -608.68, -2.9), (-1686.72, -608.89, 0.25), (-1689.15, -608.29, 0.25), (-1691.58, -607.68, 0.25),
    (-1696.42, -606.48, 0.25), (-1698.85, -605.87, 0.25), (-1701.27, -605.26, 0.25), (-1703.7, -604.66, 0.25), (-1708.55, -603.45, 0.25),
    (-1710.97, -602.85, 0.25), (-1718.25, -601.03, 0.25), (-1720.67, -600.42, 0.25), (-1723.1, -599.82, 0.25), (-1725.52, -599.22, 0.25),
    (-1727.95, -598.61, 0.25), (-1730.38, -598.0, 0.25), (-1742.5, -594.98, 0.25), (-1744.92, -594.38, 0.25), (-1747.35, -593.77, 0.25),
    (-1749.77, -593.16, 0.25), (-1752.2, -592.56, 0.25), (-1754.62, -591.96, 0.25), (-1757.05, -591.35, 0.25), (-1759.47, -590.75, 0.25),
    (-1761.9, -590.14, 0.25), (-1764.32, -589.53, 0.25), (-1766.75, -588.93, 0.25), (-1771.6, -587.72, 0.25), (-1778.88, -585.9, 0.25),
    (-1781.3, -585.3, 0.25), (-1783.72, -584.69, 0.25), (-1786.15, -584.09, 0.25), (-1791.0, -582.88, 0.25), (-1795.85, -581.67, 0.25),
    (-1798.27, -581.06, 0.25), (-1807.97, -578.64, 0.25), (-1812.82, -577.43, 0.25), (-1815.25, -576.83, 0.25), (-1817.67, -576.23, 0.25),
    (-1589.3, -590.12, -1.33), (-1589.9, -592.55, -1.33), (-1590.5, -594.98, -1.33), (-1591.1, -597.41, -1.33), (-1586.28, -598.62, 1.81),
    (-1570.8, -581.82, -1.33), (-1572.0, -586.66, -1.33), (-1573.8, -593.94, -1.33), (-1575.0, -598.78, -1.33), (-1575.6, -601.21, -1.33),
    (-1565.36, -580.61, 1.81), (-1565.95, -583.04, 1.81), (-1566.55, -585.46, 1.81), (-1567.14, -587.89, 1.81), (-1568.91, -595.17, 1.81),
    (-1609.26, -574.44, -1.32), (-1609.89, -576.86, -1.32), (-1610.51, -579.29, -1.32), (-1611.14, -581.71, -1.32), (-1611.77, -584.13, -1.32),
    (-1612.4, -586.55, -1.32), (-1614.29, -593.81, -1.32), (-1616.17, -601.08, -1.32), (-1398.24, -536.51, 1.82), (-1401.36, -548.59, 1.82),
    (-1403.23, -555.85, 1.82), (-1446.5, -564.52, 1.81), (-1447.1, -566.95, 1.81), (-1448.9, -574.23, 1.81), (-1449.5, -576.65, 1.81),
    (-1450.1, -579.08, 1.81), (-1413.02, -574.02, -1.32), (-1413.63, -576.43, -1.32), (-1523.73, -635.03, -2.9), (-1516.43, -636.88, -2.9),
    (-1522.48, -630.2, 0.25),
    (-1648.16, -619.56, 0.25), (-1650.54, -618.76, 0.25), (-1652.89, -617.86, 0.25), (-1655.27, -617.06, 0.25), (-1657.65, -616.26, 0.25),
    (-1662.38, -614.57, 0.25), (-1664.73, -613.67, 0.25), (-1667.1, -612.87, 0.25), (-1669.51, -612.17, 0.25), (-1671.93, -611.57, 0.25),
    (-1674.36, -610.96, 0.25), (-1679.21, -609.75, 0.25),
]

# [x, z, height, crown radius, crown's foot, kind], as in trees3d
TREES = [
    [-1873.32, -605.26, 11, 3.6, 3.6, 0],
    [-1882.91, -602.05, 12.5, 4, 4.1, 0],
    [-1868.35, -597.43, 10.5, 3.5, 3.5, 0],
    [-1890.04, -598.55, 12, 4, 4.0, 0],
    [-1892.71, -586.8, 9.5, 3.2, 3.1, 0],
    [-1889.71, -578.93, 10, 3.4, 3.3, 0],
    [-1881.27, -571.05, 12, 4, 4.0, 0],
    [-1878.04, -567.09, 11, 3.7, 3.6, 0],
    [-1598.12, -542.32, 15, 4.6, 5.0, 0],
    [-1609.26, -538.0, 13, 4.2, 4.3, 0],
    [-1621.28, -535.39, 16, 5, 5.3, 0],
    [-1633.86, -531.61, 14, 4.5, 4.6, 0],
    [-1649.86, -528.78, 15, 4.8, 5.0, 0],
    [-1663.92, -525.08, 13, 4.2, 4.3, 0],
    [-1677.98, -521.39, 14, 4.5, 4.6, 0],
    [-1579.18, -544.97, 12, 4, 4.0, 0],
]


def car_rows():
    """[x, z, yaw, paint] of every car this pass adds."""
    return [[x, z, yaw, (n * 7 + n // 5) % 10] for n, (x, z, yaw) in enumerate(CARS)]


def _here(x, z):
    return PLACE[0] < x < PLACE[1] and PLACE[2] < z < PLACE[3]


def _key(row):
    return (round(row[0], 2), round(row[1], 2))


def _rows(flat, stride):
    return [flat[i:i + stride] for i in range(0, len(flat) - stride + 1, stride)]


def apply(out):
    """Puts the cars in (its old ones out first); returns a one-line summary. A map without the place (a
    test fixture, a scratch bake of another corner) is left as it is."""
    parked = _rows(out.get("parked", []), 4)
    if not any(_here(r[0], r[1]) for r in parked):
        return "hala_mirowska_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "hala_mirowska_ground: already in place"
    old = {_key(r) for r in out.get(CARS_KEY, [])}
    parked = [r for r in parked if _key(r) not in old]
    # At the end, before only the cars varso_lot puts last: lots.json names the parked rows it drops and moves
    # by their index, so a car put in earlier shifts every one of those edits by a row (see florian_ground.py).
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    at = len(parked)
    while at and any(point_in_poly(parked[at - 1][0], parked[at - 1][1], poly) for poly in LOTS.values()):
        at -= 1
    rows = car_rows()
    out["parked"] = [v for r in parked[:at] + rows + parked[at:] for v in r]
    out[CARS_KEY] = [[r[0], r[1]] for r in rows]
    trees, crowns = _rows(out["trees3d"], 6), out["trees3d_crown"]
    if len(trees) != len(crowns):
        raise ValueError("hala_mirowska_ground: trees3d and trees3d_crown are out of step")
    gone = {_key(r) for r in out.get(TREES_KEY, [])}
    kept = [(t, c) for t, c in zip(trees, crowns) if _key(t) not in gone]
    # deska_ground takes its own trees out and puts them back last: ours go before those (see florian_ground.py).
    last = {_key(r) for r in out.get("deska_trees", [])}
    at = len(kept)
    while at and _key(kept[at - 1][0]) in last:
        at -= 1
    kept[at:at] = [(t, 100) for t in TREES]
    out["trees3d"] = [v for t, _ in kept for v in t]
    out["trees3d_crown"] = [c for _, c in kept]
    out[TREES_KEY] = [[t[0], t[1]] for t in TREES]
    out[STAMP] = VERSION
    return f"hala_mirowska_ground: {len(rows)} parked cars, {len(TREES)} trees"


def check(out):
    """None when the pass is in and its cars stand free, else what is wrong."""
    from deska_ground import _boxes_meet
    parked = [r for r in _rows(out.get("parked", []), 4) if _here(r[0], r[1])]
    if not parked:
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    mine = {_key(r) for r in out.get(CARS_KEY, [])}
    if len(mine) != len(CARS) or not mine <= {_key(r) for r in parked}:
        return "a parked car is missing"
    if len(out.get("trees3d_crown", [])) * 6 != len(out.get("trees3d", [])):
        return "trees3d and trees3d_crown are out of step"
    rows = _rows(out.get("trees3d", []), 6)
    if not {_key(t) for t in TREES} <= {_key(t) for t in rows}:
        return "a tree is missing"
    trees = [(t[0], t[1]) for t in rows if _here(t[0], t[1])]
    for i, a in enumerate(parked):
        for b in parked[i + 1:]:
            if (_key(a) in mine or _key(b) in mine) and _boxes_meet(a[:3], b[:3]):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
        if _key(a) in mine and any(math.dist(t, a[:2]) < 1.5 for t in trees):
            return f"the parked car at ({a[0]}, {a[1]}) stands in a tree"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("hala_mirowska_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1:]))
