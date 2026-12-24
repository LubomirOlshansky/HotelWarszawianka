#!/usr/bin/env python3
"""The Praga bank under the footbridge (Kladka Abakanowicz): a riverside wood instead of grey ground.

    python3 -I tools/kladka_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/kladka_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (2026-12-24, the still reel's frame 9789): Google 3D Tiles from the game's own camera and
thirty street panoramas from the bridge of June 2026 (local refs only) show a closed wood of willows
and poplars with bushes from Wybrzeze Szczecinskie down to the water on both sides of the bridge, low
bushes on the stone groyne, and lawns with old trees round the two blocks at the foot of Okrzei.
OpenStreetMap maps only patches of it, so the bare ground's asphalt grey showed between them.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for
a baked map), every item tagged TAG so a second run first takes out its own:
- FLOOR: `park` areas under the wood, the groyne and the two lawns;
- WOODS: trees in the gaps between the scan's crowns, and bushes at their feet;
- PATH: the dyke path's ground stays under the deck it crosses (`_path_under`);
- GROYNE: bushes only, on the stones along the water.
All on a fixed jittered grid, clear of roads, paths, houses, water, the bridge and each other; appended
to trees3d with a trees3d_crown scale and kept in TREES_KEY so a re-run takes them out first.
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "kladka_ground"
VERSION = 1
TAG = "kg"
TREES_KEY = "kladka_ground_trees"   # [x, z] of every tree and bush this pass planted

# The bank: along the river road's cycle path, down to the water (the river is drawn over it), round
# the backwater. Then the lawns round Klopotowskiego 2 and at the foot of Okrzei, between the walks.
BANK = [(139.0, -1597.0), (152.0, -1613.0), (158.0, -1619.0), (172.0, -1626.0), (184.0, -1623.0), (216.0, -1599.0),
        (306.0, -1554.5), (347.0, -1535.5), (392.0, -1503.0), (403.0, -1496.0), (400.0, -1491.0), (380.0, -1486.5),
        (340.0, -1476.5), (308.0, -1467.5), (303.5, -1461.0), (250.0, -1453.5), (215.0, -1454.5), (180.0, -1460.0),
        (140.0, -1478.0), (118.0, -1488.0), (110.0, -1491.5), (111.0, -1496.0), (140.0, -1484.6), (152.0, -1490.9),
        (178.0, -1488.7), (200.2, -1502.6), (194.8, -1512.6), (192.6, -1525.4), (187.9, -1541.3), (179.0, -1549.0),
        (165.5, -1553.2), (153.6, -1566.1), (136.0, -1579.2), (134.6, -1587.1)]
LAWNS = [[(267.0, -1614.0), (276.0, -1627.0), (287.0, -1639.0), (318.0, -1660.5), (331.0, -1669.0), (336.0, -1657.0),
          (331.5, -1645.0), (328.5, -1623.0), (325.5, -1602.5), (314.0, -1597.5), (297.0, -1598.0)],
         [(331.5, -1615.0), (342.0, -1614.0), (352.0, -1615.0), (371.0, -1628.0), (374.5, -1622.0), (373.0, -1617.0),
          (335.0, -1588.0), (328.5, -1600.0)],
         [(299.0, -1594.5), (314.0, -1594.5), (324.0, -1597.0), (327.0, -1586.0), (321.0, -1583.5), (312.0, -1587.0)]]
FLOOR = [BANK] + LAWNS
# Where trees may stand: the bank but for the groyne, whose stones carry bushes only.
GROYNE = [(110.0, -1497.0), (140.0, -1484.6), (178.0, -1488.7), (205.0, -1481.0), (250.0, -1476.0), (300.0, -1477.0),
          (340.0, -1482.0), (400.0, -1496.0), (400.0, -1489.0), (340.0, -1474.0), (303.5, -1459.0), (250.0, -1453.0),
          (215.0, -1454.0), (180.0, -1460.0), (110.0, -1489.0)]
GRID = 6.6
WAY_CLEAR = 3.6        # m from a road's or path's middle line to a trunk, over half its width
PATH_NEAR = 6.0        # m from the deck's line: the dyke path's ground under it
UNDER = 0.15           # m it stays below the walk
WALL_CLEAR = 4.0       # m from a house's wall
SHORE_CLEAR = 1.5      # m from the backwater's and the river's edge
BRIDGE_TREE = 13.0     # m from the bridge's middle line: the wide bays, their arch and a crown
BRIDGE_BUSH = 9.0
BRIDGE = [(165.0, -1430.0), (215.0, -1484.0), (303.0, -1554.0)]
SPAN = (90.0, 430.0, -1690.0, -1420.0)   # x from, to, z from, to


def flat(pts):
    return [c for p in pts for c in p]


def _inside(q, x, z):
    hit = False
    n = len(q)
    for i in range(n):
        (ax, az), (bx, bz) = q[i], q[(i + 1) % n]
        if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
            hit = not hit
    return hit


def _to_segment(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    d2 = dx * dx + dz * dz
    t = 0.0 if d2 == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / d2))
    return math.dist(p, (a[0] + t * dx, a[1] + t * dz))


def _rand(i, j, k):
    v = math.sin(i * 127.1 + j * 311.7 + k * 74.7) * 43758.5453
    return v - math.floor(v)


def _near(q):
    return max(q[::2]) > SPAN[0] and min(q[::2]) < SPAN[1] and max(q[1::2]) > SPAN[2] and min(q[1::2]) < SPAN[3]


def _present(out):
    """The place is in this map: the footbridge (tools/kladka.py) and its Praga bank."""
    return "kladka" in out and any(_to_segment((270.0, -1527.7), (q[i], q[i + 1]), (q[i + 2], q[i + 3])) < 8.0
                                   for r in out.get("roads", []) for q in [r.get("p", [])] for i in range(0, len(q) - 3, 2))


def _strip(items):
    at = next((i for i, x in enumerate(items) if x.get(TAG)), len(items))
    kept = [x for x in items if not x.get(TAG)]
    return kept, min(at, len(kept))


def _ways(out):
    segments = []
    for r in list(out.get("roads", [])) + list(out.get("paths", [])):
        q = r.get("p", [])
        for i in range(0, len(q) - 3, 2):
            a, b = (q[i], q[i + 1]), (q[i + 2], q[i + 3])
            if _near([*a, *b]):
                segments.append((a, b, float(r.get("w", 2.0)) * 0.5))
    return segments


def _rings(out):
    """Water and houses near the place, as rings a tree keeps off, with the distance."""
    rings = [(a["p"], SHORE_CLEAR) for a in out.get("areas", []) if a.get("k") == "water" and _near(a["p"])]
    rings += [(b["p"], WALL_CLEAR) for b in out.get("buildings", []) if len(b.get("p", [])) > 5 and _near(b["p"])]
    return [(list(zip(q[::2], q[1::2])), d) for q, d in rings]


def _bridge(p):
    return min(_to_segment(p, a, b) for a, b in zip(BRIDGE, BRIDGE[1:]))


def _off(p, rings):
    """`p` stands clear of every ring (outside it, and its distance from the edge)."""
    for ring, clear in rings:
        if _inside(ring, *p) or any(_to_segment(p, ring[i - 1], ring[i]) < clear for i in range(len(ring))):
            return False
    return True


def _plant(out, scan):
    """The new rows (x, z, height, crown radius, crown share, kind) between the scan's own trees."""
    ways, rings = _ways(out), _rings(out)
    crowns = [(scan[i], scan[i + 1], scan[i + 3]) for i in range(0, len(scan), 6)
              if SPAN[0] < scan[i] < SPAN[1] and SPAN[2] < scan[i + 1] < SPAN[3]]
    rows = []
    for i in range(int((SPAN[1] - SPAN[0]) / GRID) + 1):
        for j in range(int((SPAN[3] - SPAN[2]) / GRID) + 1):
            x = round(SPAN[0] + (i + 0.15 + 0.7 * _rand(i, j, 1)) * GRID, 2)
            z = round(SPAN[2] + (j + 0.15 + 0.7 * _rand(i, j, 2)) * GRID, 2)
            if not any(_inside(f, x, z) for f in FLOOR):
                continue
            low = _inside(GROYNE, x, z)
            deck = _bridge((x, z))
            if deck < BRIDGE_BUSH or any(_to_segment((x, z), a, b) < half + (1.6 if low else WAY_CLEAR) for a, b, half in ways):
                continue
            if not _off((x, z), rings):
                continue
            free = min((math.dist((x, z), (c[0], c[1])) - c[2] * 0.55 for c in crowns), default=99.0)
            if free > 3.0 and not low and deck > BRIDGE_TREE:
                r = round(min(5.2, 2.5 + 0.5 * free) * (0.85 + 0.3 * _rand(i, j, 3)), 2)
                h = round(r * 2.4 + 2.5 + 3.0 * _rand(i, j, 4), 2)
            elif free > 1.2 and _rand(i, j, 5) < (0.7 if low else 0.8):
                r = round(1.3 + 1.1 * _rand(i, j, 3), 2)
                h = round(2.2 + 1.9 * _rand(i, j, 4), 2)
            else:
                continue
            crowns.append((x, z, r))
            rows.append([x, z, h, r, 0.8, 0])
    return rows


def _path_under(out):
    """The dyke path crosses the deck's Praga end at its own level: its ground held 2 to 7 cm over the walk, a
    pale patch in the concrete. Under the deck it now stays UNDER below it. Returns how many points moved."""
    line, moved = out["kladka"]["line"], 0
    for f in out.get("fills", []):
        for i, h in enumerate(f.get("h", [])):
            x, z = f["p"][i * 2], f["p"][i * 2 + 1]
            d, y = min((math.hypot(x - line[k], z - line[k + 1]), line[k + 2]) for k in range(0, len(line), 3))
            if d < PATH_NEAR and abs(h - y) < 0.4 and h > y - UNDER + 0.001:
                f["h"][i] = round(y - UNDER, 2)
                moved += 1
    return moved


def apply(out):
    """Puts this pass's bank in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return "kladka_ground: the place is not in this map, nothing done"
    _path_under(out)
    areas, at = _strip(out.setdefault("areas", []))
    out["areas"] = areas[:at] + [{"k": "park", "p": flat(q), TAG: 1} for q in FLOOR] + areas[at:]

    t, crowns = out.get("trees3d", []), out.get("trees3d_crown", [])
    if len(crowns) * 6 != len(t):
        raise ValueError("kladka_ground: trees3d and trees3d_crown are out of step")
    mine = {(round(x, 2), round(z, 2)) for x, z in out.get(TREES_KEY, [])}
    own = [i for i in range(len(crowns)) if (round(t[i * 6], 2), round(t[i * 6 + 1], 2)) in mine]
    taken = set(own)
    keep = [i for i in range(len(crowns)) if i not in taken]
    scan = [c for i in keep for c in t[i * 6:i * 6 + 6]]
    # A re-run puts the trees back where they were. The first time they go in before deska_ground's
    # thujas, which that pass keeps last, so both stay fixed points (tools/check_post_passes.py).
    last = {(round(x, 2), round(z, 2)) for x, z in out.get("deska_trees", [])}
    at = own[0] if own else len(keep)
    while not own and at and (round(scan[at * 6 - 6], 2), round(scan[at * 6 - 5], 2)) in last:
        at -= 1
    rows = _plant(out, scan)
    kept_crowns = [crowns[i] for i in keep]
    out["trees3d"] = scan[:at * 6] + [c for r in rows for c in r] + scan[at * 6:]
    out["trees3d_crown"] = kept_crowns[:at] + [100] * len(rows) + kept_crowns[at:]
    out[TREES_KEY] = [r[:2] for r in rows]
    out[STAMP] = VERSION
    bushes = sum(1 for r in rows if r[2] < 4.0)
    return f"kladka_ground: {len(FLOOR)} green floors, {len(rows) - bushes} trees and {bushes} bushes"


def check(out):
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for a in out.get("areas", []) if a.get(TAG)) != len(FLOOR):
        return "a green floor is missing or doubled"
    t = out.get("trees3d", [])
    have = {(round(t[i], 2), round(t[i + 1], 2)) for i in range(0, len(t) - 5, 6)}
    planted = out.get(TREES_KEY, [])
    if not planted or any((round(x, 2), round(z, 2)) not in have for x, z in planted):
        return "a planted tree is missing"
    ways = _ways(out)
    for p in planted:
        if _bridge(p) < BRIDGE_BUSH - 0.01:
            return f"the tree at {p} stands under the bridge"
        if any(_to_segment(p, a, b) < half + 1.59 for a, b, half in ways):
            return f"the tree at {p} stands on a road or a path"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        problem = check(out)
        print("kladka_ground: " + (problem or "OK"))
        return 1 if problem else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
