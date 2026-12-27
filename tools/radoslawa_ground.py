#!/usr/bin/env python3
"""Rondo Radosława's tree belts, parked rows and two map slips.

    python3 -I tools/radoslawa_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/radoslawa_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

The roundabout stands in a ring of dense trees (Google's 3D view; Mapillary street photos of March and
November 2026): the wood between the roundabout and Forest, the belt on the lawn by Kłopot, the green
corner under Babka, the clumps by the memorial. The laser scan gives each of them a handful of trees.
- BELTS: outlines in game x, z; trees go in on a jittered grid, clear of roads, tracks, walks, houses
  and the trees already there, and are appended to `trees3d`; TREES_KEY keeps them, so a re-run takes
  its own out first;
- ROWS: the cars that stand in front of the red-towered estate and beside the hotel, appended to
  `parked`; CARS_KEY keeps them;
- DRIVE: the garage drive under Babka is mapped 15.65 m wide, a black patch on the avenue: 5 m;
- PLAZA_DRIVE: the service way over the mall's round plaza runs on its paving, not on black asphalt;
- FENCE: a hoarding round nothing on the lawn (its building site is gone) is taken out.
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
STAMP = "radoslawa_ground"
TREES_KEY = "radoslawa_trees"
CARS_KEY = "radoslawa_cars"
VERSION = 1

DRIVE = (-2769.0, -2203.4)
DRIVE_W = 5.0
PLAZA_DRIVE = (-2687.6, -2355.9)
PLAZA_TONE = "#a7a29a"
FENCE = (-2856.2, -2177.2)
MATCH = 0.6

# name: (outline, step between trunks, tree tops from-to)
BELTS = {
    "wood by Forest": ([(-2868.7, -2359.7), (-2877.5, -2329.8), (-2901.1, -2317.4), (-2898.2, -2295.4), (-2893.3, -2252.4), (-2913.4, -2248.8),
        (-2942.0, -2282.6), (-2928.1, -2308.6), (-2925.2, -2324.3), (-2924.4, -2342.3), (-2918.3, -2361.0), (-2925.1, -2393.5),
        (-2927.7, -2421.4), (-2922.8, -2447.6), (-2910.4, -2472.0), (-2897.1, -2467.2), (-2886.9, -2424.8), (-2880.1, -2392.3)], 6.4, 9.5, 14.5),
    "lawn by Kłopot, west": ([(-2820.1, -2214.8), (-2794.8, -2173.6), (-2788.2, -2153.9), (-2803.4, -2148.2), (-2821.5, -2166.0), (-2833.0, -2194.1),
        (-2837.4, -2205.1), (-2853.0, -2184.1), (-2862.3, -2197.1), (-2860.0, -2223.0), (-2837.7, -2224.3)], 6.2, 9.0, 14.0),
    "lawn by Kłopot, east": ([(-2829.7, -2132.4), (-2832.0, -2123.8), (-2856.0, -2133.8), (-2879.7, -2159.2), (-2865.9, -2174.3), (-2853.2, -2162.3),
        (-2847.8, -2150.1)], 6.2, 8.0, 12.5),
    "under Babka, south": ([(-2750.9, -2214.6), (-2732.5, -2171.2), (-2735.5, -2166.3), (-2752.1, -2187.5), (-2762.3, -2212.6), (-2774.2, -2231.7),
        (-2765.7, -2246.1), (-2751.7, -2231.1)], 5.6, 5.5, 9.5),
    "under Babka, corner": ([(-2745.5, -2278.0), (-2746.4, -2249.0), (-2759.8, -2245.2), (-2769.7, -2258.4), (-2755.7, -2281.0)], 5.6, 5.5, 10.0),
    "memorial, north": ([(-2753.6, -2341.7), (-2768.4, -2323.6), (-2783.3, -2342.1), (-2785.7, -2357.2), (-2767.3, -2354.8)], 6.2, 8.0, 12.5),
    "memorial, south": ([(-2797.4, -2380.8), (-2796.9, -2366.1), (-2816.1, -2367.7), (-2828.1, -2375.9), (-2829.3, -2400.8), (-2812.2, -2395.1)], 6.2, 8.0, 13.0),
    "memorial, far": ([(-2818.2, -2421.9), (-2824.0, -2401.4), (-2835.1, -2412.7), (-2836.4, -2435.2)], 6.2, 8.0, 12.0),
    "Okopowa corner": ([(-2898.6, -2199.9), (-2902.9, -2187.3), (-2916.8, -2189.5), (-2916.0, -2207.5)], 6.2, 8.0, 12.0),
    "Okopowa, warehouse side": ([(-2898.5, -2245.4), (-2898.4, -2221.7), (-2906.4, -2220.8), (-2918.5, -2235.4), (-2914.6, -2256.4)], 6.2, 8.5, 13.0),
    "behind the red roof": ([(-2964.4, -2287.7), (-2978.3, -2261.8), (-3020.3, -2300.4), (-3024.0, -2335.9), (-2997.5, -2321.6), (-2988.1, -2295.8)], 6.4, 8.0, 13.0),
    "hotel, avenue side": ([(-2764.4, -2111.1), (-2764.7, -2095.7), (-2776.0, -2104.7), (-2774.3, -2117.0)], 6.0, 6.5, 10.0),
    "behind the hotel": ([(-2729.4, -2061.7), (-2742.6, -2034.3), (-2760.5, -2028.3), (-2770.0, -2043.2), (-2760.9, -2053.9), (-2745.7, -2069.0)], 6.2, 8.0, 13.0),
    "Stawki side": ([(-2727.5, -2035.4), (-2709.0, -2002.9), (-2696.0, -1971.8), (-2695.3, -1955.2), (-2712.5, -1973.7), (-2731.7, -2016.3),
        (-2741.9, -2033.6)], 6.4, 9.0, 14.0),
}
# The hotel's car park on the avenue (lots.json way outline): no trunk in or right by its bays.
CAR_PARK = [(-2753.0, -2056.0), (-2787.0, -2122.0), (-2782.0, -2124.0), (-2773.0, -2120.0), (-2742.0, -2061.0)]
CLEAR = 1.0        # metres a trunk keeps off a road's kerb line, a track, a house
WALK_CLEAR = 0.8   # and off the edge of a walk or cycle path
TREE_GAP = 4.2     # and off another trunk

# Rows of parked cars: (first x, z, last x, z, heading in radians, cars left out)
ROWS = [
    (-2703.0, -2110.0, -2695.9, -2097.2, 2.79, ()),
    (-2692.9, -2091.4, -2681.9, -2070.6, 2.79, (3,)),
    (-2678.7, -2064.4, -2666.5, -2042.2, 2.79, (5,)),
    (-2645.2, -2174.0, -2624.3, -2180.2, 2.75, (2,)),
    (-2597.6, -2164.6, -2578.6, -2142.6, 2.55, (4,)),
    (-2793.2, -2092.0, -2797.2, -2063.0, 1.71, (3, 7)),
    (-2801.9, -2095.0, -2805.9, -2063.0, 1.71, (5,)),
]
CAR_STEP = 2.75
KINDS = 8


def _pairs(p):
    return list(zip(p[0::2], p[1::2]))


def _near(item, spot):
    return math.dist((item["p"][0], item["p"][1]), spot) < MATCH


def _present(out):
    return any(r.get("k") == "service" and _near(r, DRIVE) for r in out.get("roads", []))


def _inside(ring, x, z):
    hit = False
    for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
        if (az > z) != (bz > z) and x < ax + (bx - ax) * (z - az) / (bz - az):
            hit = not hit
    return hit


def _seg(x, z, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz or 1.0)))
    return math.dist((x, z), (a[0] + dx * t, a[1] + dz * t))


class Ground:
    """What a trunk or a parked car must keep clear of, near the roundabout only."""

    BOX = (-3080.0, -2660.0, -2540.0, -1980.0)

    def __init__(self, out):
        self.lines, self.walks, self.houses = [], [], []
        for r in out["roads"]:
            self._line(self.lines, r["p"], r["w"] * 0.5, r.get("c", 0.0))
        for t in out.get("trams", []):
            self._line(self.lines, t["p"], 1.8, 0.0)
        for p in out.get("paths", []):
            self._line(self.walks, p["p"], p.get("w", 2.0) * 0.5, 0.0)
        for c in out.get("carriage", []):
            ring = _pairs(c["p"])
            if self._mine(ring):
                self.houses.append(ring)
        for b in out["buildings"]:
            ring = _pairs(b["p"])
            if self._mine(ring):
                self.houses.append(ring)

    def _mine(self, pts):
        x0, z0, x1, z1 = self.BOX
        return any(x0 < x < x1 and z0 < z < z1 for x, z in pts)

    def _line(self, to, flat, half, shift):
        pts = _pairs(flat)
        if not self._mine(pts):
            return
        for a, b in zip(pts, pts[1:]):
            n = math.dist(a, b)
            if n < 0.01:
                continue
            ox, oz = -(b[1] - a[1]) / n * shift, (b[0] - a[0]) / n * shift
            to.append(((a[0] + ox, a[1] + oz), (b[0] + ox, b[1] + oz), half))

    def clear(self, x, z, road, walk):
        if any(_seg(x, z, a, b) < half + road for a, b, half in self.lines):
            return False
        if walk is not None and any(_seg(x, z, a, b) < half + walk for a, b, half in self.walks):
            return False
        for ring in self.houses:
            if _inside(ring, x, z) or any(_seg(x, z, a, b) < 2.2 for a, b in zip(ring, ring[1:] + ring[:1])):
                return False
        return True


def _hash(i, j, k):
    v = math.sin(i * 12.9898 + j * 78.233 + k * 37.719) * 43758.5453
    return v - math.floor(v)


def _off_the_paths(out):
    """The test check_tree_paths.py makes: a trunk clear of every walk, cycle path and zebra (bake_lots.py
    TreePaths), and none in a kerbside pavement, where a tree needs a pit."""
    import bake_lots
    walks = bake_lots.read(bake_lots.GROUND_POC).get("walks", []) if bake_lots.GROUND_POC.exists() else []
    paths, sidewalks = bake_lots.TreePaths(out, walks), bake_lots.Sidewalks(out)
    return lambda p: paths.offender(p) is None and sidewalks.hit(p) is None


def _belt_trees(out, ground):
    """[x, z, top, crown radius, crown base] of every new tree."""
    off_paths = _off_the_paths(out)
    flat = out["trees3d"]
    box = Ground.BOX
    old = [(flat[i], flat[i + 1]) for i in range(0, len(flat) - 5, 6)
           if box[0] < flat[i] < box[2] and box[1] < flat[i + 1] < box[3]]
    rows = []
    for ring, step, low, high in BELTS.values():
        xs, zs = [p[0] for p in ring], [p[1] for p in ring]
        for i in range(math.floor(min(xs) / step), math.ceil(max(xs) / step) + 1):
            for j in range(math.floor(min(zs) / step), math.ceil(max(zs) / step) + 1):
                x = round((i + 0.5 * (j % 2) + 0.7 * (_hash(i, j, 1) - 0.5)) * step, 2)
                z = round((j + 0.7 * (_hash(i, j, 2) - 0.5)) * step, 2)
                if not _inside(ring, x, z) or not ground.clear(x, z, CLEAR, WALK_CLEAR):
                    continue
                if any(math.dist((x, z), o) < TREE_GAP for o in old) or not off_paths((x, z)):
                    continue
                if _inside(CAR_PARK, x, z) or any(_seg(x, z, a, b) < 2.5 for a, b in zip(CAR_PARK, CAR_PARK[1:] + CAR_PARK[:1])):
                    continue
                size = _hash(i, j, 3)
                top = low + (high - low) * size
                rows.append([x, z, round(top, 2), round(step * (0.5 + 0.16 * size), 2), round(top * 0.24, 2)])
                old.append((x, z))
    return rows


def _cars(ground):
    rows = []
    for x0, z0, x1, z1, yaw, left_out in ROWS:
        length = math.dist((x0, z0), (x1, z1))
        dx, dz = (x1 - x0) / length, (z1 - z0) / length
        # A slanted car takes more of the row than a square one.
        slant = abs(math.sin(yaw - math.atan2(dx, dz)))
        step = CAR_STEP / max(slant, 0.5)
        for k in range(int(length / step) + 1):
            x, z = round(x0 + dx * step * k, 2), round(z0 + dz * step * k, 2)
            if k not in left_out and ground.clear(x, z, 1.4, None):
                rows.append([x, z, yaw, int(_hash(k, x0, 5) * KINDS)])
    return rows


def _drop(out):
    """Takes the pass's own trees and cars out; returns the index each block started at (the end when
    there was none). Later passes append behind it, so a re-run puts its block back in its place."""
    tree_at, car_at = len(out["trees3d"]) // 6, len(out["parked"]) // 4
    own = {(x, z) for x, z in out.get(TREES_KEY, [])}
    if own:
        keep, scales = [], []
        flat, crowns = out["trees3d"], out["trees3d_crown"]
        for i in range(0, len(flat) - 5, 6):
            if (flat[i], flat[i + 1]) in own:
                tree_at = min(tree_at, i // 6)
                continue
            keep.extend(flat[i:i + 6])
            scales.append(crowns[i // 6])
        out["trees3d"], out["trees3d_crown"] = keep, scales
    cars = {(x, z) for x, z in out.get(CARS_KEY, [])}
    if cars:
        flat = out["parked"]
        rows = [flat[i:i + 4] for i in range(0, len(flat) - 3, 4)]
        car_at = next((i for i, row in enumerate(rows) if (row[0], row[1]) in cars), car_at)
        out["parked"] = [v for row in rows if (row[0], row[1]) not in cars for v in row]
    return tree_at, car_at


def apply(out):
    """Puts this pass's items in (its old ones out first); returns a one-line summary. A map without
    the place (a test fixture, a bake of another corner) is left as it is."""
    if not _present(out):
        return "radoslawa_ground: the place is not in this map, nothing done"
    import bake_osm
    if len(out["trees3d_crown"]) * 6 != len(out["trees3d"]):
        raise ValueError("radoslawa_ground: trees3d and trees3d_crown are out of step")
    tree_at, car_at = _drop(out)
    for road in out["roads"]:
        if road.get("k") == "service" and _near(road, DRIVE):
            road["w"] = DRIVE_W
            road.pop("c", None)
        elif road.get("k") == "service" and _near(road, PLAZA_DRIVE):
            road["tone"] = PLAZA_TONE
    out["lines"] = [line for line in out["lines"] if not (line.get("k") == "fence" and _near(line, FENCE))]
    ground = Ground(out)
    rows = [v for x, z, top, r, base in _belt_trees(out, ground) for v in (x, z, top, r, base, 0)]
    out["trees3d"][tree_at * 6:tree_at * 6] = rows
    out["trees3d_crown"][tree_at:tree_at] = bake_osm.crown_scales(rows, out["roads"])
    out[TREES_KEY] = [[rows[i], rows[i + 1]] for i in range(0, len(rows), 6)]
    cars = _cars(ground)
    out["parked"][car_at * 4:car_at * 4] = [v for car in cars for v in car]
    out[CARS_KEY] = [car[:2] for car in cars]
    out[STAMP] = VERSION
    return f"radoslawa_ground: {len(rows) // 6} trees in {len(BELTS)} belts, {len(cars)} parked cars, the garage drive and the old hoarding put right"


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    ground = Ground(out)
    flat = out["trees3d"]
    have = {(flat[i], flat[i + 1]) for i in range(0, len(flat) - 5, 6)}
    for x, z in out.get(TREES_KEY, []):
        if (x, z) not in have:
            return f"the tree at ({x}, {z}) is missing"
        if not ground.clear(x, z, 0.5, 0.3):
            return f"the tree at ({x}, {z}) stands on a road, a walk or a house"
    if any(line.get("k") == "fence" and _near(line, FENCE) for line in out["lines"]):
        return "the hoarding round nothing is back"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("radoslawa_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
