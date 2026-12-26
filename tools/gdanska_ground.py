#!/usr/bin/env python3
"""The ground between Arkadka and Dworzec Gdański (Słomińskiego, squares B1 and C1), as the real place has it.

    python3 -I tools/gdanska_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/gdanska_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Evidence (the 3D view from above, dated street photos of 2021 to 2026; local refs only; the truth
table is docs/areas/gdanska.md): the land on both sides of Słomińskiego east of the mall is allotment
gardens and overgrown plots under closed trees, which the map leaves blank, so the game drew grey
paving with a few trees; the field behind the unfinished houses is rough meadow with thickets on its
edges, not a lawn; the forecourt of the station is paved in grey blocks, not track gravel; the car
parks of the estate, the offices and the station stand nearly full.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for
a baked map), every new item tagged TAG so a second run first takes out its own:
- GREEN: the allotments and the scrub as grass in their own tones, the field in a meadow's tone;
- BEDS: vegetable beds in the open plots;
- FORECOURT: grey blocks over the gravel round the station, a lawn by its low wing;
- TRACKSIDE: rough grass between the car park and the tracks, not track gravel;
- BELTS: trees inside outlines, clear of roads, tracks, walks, houses, car parks and other trees
  (TREES_KEY keeps them); ROWS_T: the row of old maples along the allotments' fence;
- SIDE_ROAD, ISLANDS: the street in front of Słomińskiego 17 narrowed to one lane, which uncovers the
  mapped tree islands beside it: a tree on each, cars between them;
- HEDGES: the overgrown fence on the avenue; HOARDING: the building site's fence is a hoarding;
- BAY_ROWS, FREE_ROWS, COMBS: a car in most painted bays and between the tree islands (CARS_KEY keeps them).
Standard library only, deterministic. Then run bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "gdanska_ground"
VERSION = 1
TAG = "gdanska"
TREES_KEY = "gdanska_trees"
CARS_KEY = "gdanska_cars"
BOX = (-2760.0, -2790.0, -1880.0, -2290.0)

FIELD_AT = (-2505.3, -2723.5)   # the first point of the field's outline
HOARDING_AT = (-2501.5, -2563.8)

MEADOW = "#8b9c55"
PLOTS = "#6d8a45"
SCRUB = "#64793f"
BED = "#6e5a41"
BLOCKS = "#a19f9b"
LAWN = "#7c9a50"

# The allotments north of the avenue (inside the chain-link fence) and the two overgrown plots south of it.
GARDENS = [-2502.0, -2564.0, -2506.3, -2512.7, -2472.3, -2522.3, -2446.4, -2529.4, -2419.2, -2536.6, -2394.6, -2543.3,
           -2339.6, -2558.2, -2288.9, -2572.0, -2244.2, -2584.4, -2215.7, -2592.3, -2190.3, -2600.2, -2168.8, -2608.3,
           -2170.9, -2611.6, -2210.5, -2634.0, -2224.0, -2641.4, -2228.2, -2641.9, -2290.4, -2623.9, -2361.0, -2603.8,
           -2440.5, -2581.2]
THICKET = [-2456.3, -2451.8, -2424.8, -2467.1, -2406.2, -2474.7, -2315.6, -2500.3, -2264.4, -2515.0, -2219.1, -2527.8,
           -2180.4, -2460.6, -2194.2, -2452.1, -2163.2, -2400.3, -2194.4, -2379.6, -2243.8, -2461.4, -2308.6, -2443.6,
           -2428.1, -2410.8, -2446.3, -2405.9, -2447.5, -2420.0, -2450.4, -2438.7]
# The rough grass between the station's car park and the tracks.
TRACKSIDE = [-2182.6, -2742.1, -2106.5, -2742.1, -2073.9, -2740.8, -2030.4, -2741.7, -1980.4, -2744.7,
         -1968.5, -2734.7, -1972.2, -2733.8, -1983.0, -2733.8, -1990.2, -2734.7, -2020.6, -2733.0,
         -2033.9, -2729.1, -2041.3, -2731.2, -2052.2, -2729.1, -2073.9, -2718.2, -2093.0, -2709.9,
         -2110.9, -2704.5, -2120.6, -2700.8, -2128.3, -2698.2, -2146.1, -2700.8, -2154.3, -2710.4,
         -2182.6, -2711.0]
GREEN = [(GARDENS, PLOTS), (THICKET, SCRUB)]

FORECOURT = [-2093.0, -2709.6, -2057.3, -2727.9, -2040.8, -2731.0, -2034.4, -2727.6, -2030.9, -2706.4, -2026.8, -2692.6,
             -2024.1, -2683.8, -2030.7, -2686.0, -2039.0, -2682.6, -2042.6, -2676.0, -2039.0, -2669.6, -2061.0, -2666.8,
             -2074.0, -2663.6]
LAWNS = [[-2033.6, -2706.5, -2031.0, -2694.5, -2035.6, -2693.0, -2040.6, -2704.6]]

# name: (outline, step between trunks, tree tops from-to, crown share of the step)
BELTS = {
    "allotments": (GARDENS, 7.4, 4.5, 9.0, 0.44),
    "thicket": (THICKET, 6.6, 7.0, 13.0, 0.52),
    "field, west edge": ([-2446.0, -2729.0, -2441.0, -2680.0, -2436.0, -2640.0, -2424.0, -2640.0, -2426.0, -2700.0, -2425.0, -2729.0],
                         6.2, 4.0, 8.5, 0.54),
    "field, north edge": ([-2425.0, -2729.0, -2340.0, -2725.0, -2341.0, -2711.0, -2372.0, -2716.0, -2425.0, -2713.0],
                          6.4, 4.5, 9.5, 0.52),
    "field, south edge": ([-2495.0, -2569.0, -2440.5, -2583.0, -2361.0, -2606.0, -2292.5, -2626.0, -2293.5, -2646.0,
                           -2362.0, -2622.0, -2428.0, -2592.0, -2470.0, -2577.0], 6.4, 5.5, 11.5, 0.54),
    "field, middle": ([-2404.0, -2690.0, -2378.0, -2694.0, -2370.0, -2676.0, -2388.0, -2664.0, -2408.0, -2672.0],
                      7.4, 3.5, 7.0, 0.5),
    "by the tracks": ([-2156.5, -2722.5, -2128.3, -2728.2, -2119.1, -2716.5, -2123.9, -2701.2,
                                  -2143.5, -2701.2, -2154.3, -2711.0],
                      6.6, 5.0, 9.5, 0.52),
    "west of the car park": ([-2182.6, -2707.8, -2154.3, -2708.6, -2145.6, -2699.5, -2125.6, -2698.2,
                                 -2117.4, -2704.7, -2096.5, -2707.8, -2085.6, -2683.4, -2077.8, -2664.7,
                                 -2114.8, -2653.0, -2130.4, -2679.5, -2156.5, -2670.8, -2182.6, -2662.1],
                             6.8, 6.5, 12.0, 0.52),
}
# Rows of trees: from, to, step, tree tops from-to, crown radius. The old maples stand just inside the fence.
ROWS_T = [((-2500.0, -2516.6), (-2396.0, -2545.6), 8.6, 11.0, 15.0, 4.3),
          ((-2388.0, -2547.6), (-2206.0, -2597.6), 8.6, 11.5, 15.5, 4.4)]
# Open plots stay free of trees: x, z of the middle, half-size along and across.
PLOTS_OPEN = [(-2471.0, -2549.0, 9.0, 7.0), (-2430.0, -2563.0, 9.0, 6.0), (-2385.0, -2571.0, 10.0, 7.0), (-2345.0, -2586.0, 10.0, 7.0),
              (-2303.0, -2592.0, 9.0, 7.0), (-2262.0, -2606.0, 10.0, 7.0), (-2218.0, -2616.0, 9.0, 6.0)]
PLOT_U = (0.9640, -0.2660)      # the gardens' long direction

HEDGES = [([-2505.0, -2513.9, -2472.0, -2523.2, -2419.0, -2537.5, -2397.5, -2543.4], 1.9),
          ([-2389.5, -2545.6, -2339.4, -2559.1, -2288.7, -2572.9, -2215.5, -2593.3, -2172.0, -2608.0], 1.9)]

# The side road along Słomińskiego 17 is one lane with cars beside it; the map draws it as wide as the avenue.
SIDE_ROAD_AT, SIDE_ROAD_W, SIDE_ROAD_C = (-2667.6, -2343.9), 5.5, 2.0   # c: metres south of the mapped line
# The crossing over that road ended at the wide road's kerb; now it ends at the narrow one's.
ZEBRA_AT, ZEBRA_END = (-2521.1, -2461.1), (-2507.9, -2438.3)

# The little green islands between the avenue and that road: a tree on each, two cars nose-in between two.
ISLANDS = [(-2625.7, -2367.2), (-2619.8, -2372.2), (-2613.2, -2377.2), (-2609.0, -2380.5), (-2604.8, -2384.7),
           (-2599.8, -2388.8), (-2595.2, -2392.2), (-2588.2, -2397.2), (-2581.2, -2402.2), (-2574.5, -2406.3),
           (-2569.0, -2410.5), (-2561.2, -2415.5), (-2554.0, -2420.5), (-2548.2, -2423.8), (-2541.2, -2428.3),
           (-2534.5, -2433.0), (-2526.5, -2438.0)]
ISLAND_AXIS = (0.37, -0.93)

CLEAR, WALK_CLEAR, TREE_GAP = 1.0, 0.8, 4.0

# Painted rows (bake_lots.py's frames of way/91341669, way/368449760, way/279986240; a bay is 2.5 x 5 m,
# its depth to the right of the direction): first corner, direction, bays, parallel to the row?
BAY_ROWS = [
    (-2605.567, -2338.039, 0.84950, -0.52759, 23, False),
    (-2512.669, -2407.590, 0.70321, 0.71098, 9, False),
    (-2522.711, -2400.665, 0.70321, 0.71098, 7, False),
    (-2550.411, -2382.178, 0.64475, 0.76439, 4, False),
    (-2535.907, -2392.223, 0.66924, 0.74305, 5, False),
    (-2540.356, -2388.885, 0.64475, 0.76439, 4, False),
    (-2073.040, -2668.692, -0.37252, -0.92803, 7, True),
    (-2053.671, -2703.001, -0.88630, 0.46311, 8, False),
    (-2077.472, -2710.548, 0.89113, -0.45374, 4, True),
    (-2074.684, -2701.295, 0.89113, -0.45374, 4, True),
    (-2042.349, -2683.608, -0.09853, -0.99513, 4, True),
    (-2160.198, -2315.343, -0.52188, -0.85302, 8, True),
    (-2159.109, -2331.786, -0.52188, -0.85302, 13, False),
    (-2190.688, -2366.298, -0.22573, -0.97419, 5, False),
    # Inflancka, nose-in on the green's edge.
    (-2440.700, -2361.600, -0.65900, -0.75300, 11, False),
    (-2416.600, -2333.700, -0.65400, -0.75650, 13, False),
]
# Rows that stand where no bay is painted (the station's car park): first car, last car, how many, where they point.
FREE_ROWS = [
    ((-2079.04, -2708.69), (-2058.27, -2719.75), 11, (0.45, 0.89)),
    ((-2050.44, -2723.52), (-2046.4, -2727.3), 3, (0.45, 0.89)),
    ((-2072.56, -2701.14), (-2053.95, -2709.77), 10, (0.4, 0.92)),
    ((-2069.86, -2696.28), (-2053.14, -2704.64), 8, (0.4, 0.92)),
    ((-2066.63, -2684.95), (-2052.6, -2692.77), 8, (0.45, 0.89)),
    ((-2061.77, -2683.33), (-2057.19, -2673.35), 5, (0.92, -0.38)),
    ((-2043.16, -2710.31), (-2038.3, -2685.49), 11, (0.97, -0.22)),
    ((-2039.38, -2708.69), (-2034.53, -2688.19), 5, (0.2, 0.98)),
    # The yard behind Słomińskiego 17 (along the fence, along the green) and Inflancka before the estate.
    ((-2609.29, -2343.86), (-2570.0, -2368.29), 18, (0.53, 0.85)),
    ((-2541.43, -2363.57), (-2521.43, -2370.0), 8, (0.31, 0.95)),
    ((-2511.43, -2372.71), (-2488.57, -2374.57), 9, (0.08, 0.99)),
    ((-1997.21, -2379.36), (-1960.62, -2399.99), 16, (0.49, 0.87)),
    ((-2089.55, -2327.31), (-2054.7, -2346.95), 14, (0.49, 0.87)),
]
# Where bake_lots.py finds no free bay for a car of these rows: it would take the car away again (check_lots counts it).
NO_BAY = [
    (-2609.29, -2343.86), (-2488.57, -2374.57), (-2173.48, -2339.45), (-2188.53, -2368.08), (-2189.1, -2370.52),
    (-2064.5, -2716.43), (-2062.42, -2717.54), (-2060.35, -2718.64), (-2066.63, -2684.95), (-2064.63, -2686.07),
    (-2062.62, -2687.18), (-2060.62, -2688.3), (-2058.61, -2689.42), (-2056.61, -2690.54), (-2054.6, -2691.65),
    (-2042.19, -2705.35),
]
BAY = (2.5, 5.0)
EMPTY = 7           # one bay in EMPTY stays free
PAINTS = 10
NEAR_CAR = 3.1      # from a car that stands there already: bake_lots.py sets that one straight into its bay
# The tree islands along the service road by the offices: the bays between them, by the island's outline.
COMBS = [(-2138.0, -2565.8), (-2208.8, -2551.6)]
COMB_BAY = (4.7, 5.7)
LEAST_CARS, LEAST_TREES = 90, 400


def _pairs(p):
    return list(zip(p[0::2], p[1::2]))


def _here(out):
    return any(math.dist(a["p"][:2], FIELD_AT) < 1.0 for a in out.get("areas", []))


def _in_box(x, z):
    return BOX[0] < x < BOX[2] and BOX[1] < z < BOX[3]


def _open_plot(x, z):
    ux, uz = PLOT_U
    for cx, cz, a, b in PLOTS_OPEN:
        dx, dz = x - cx, z - cz
        if abs(dx * ux + dz * uz) < a and abs(-dx * uz + dz * ux) < b:
            return True
    return False


def bed_rows():
    """The beds of the open plots: three strips each, with a walk between."""
    ux, uz = PLOT_U
    rows = []
    for cx, cz, a, b in PLOTS_OPEN:
        for k in (-1, 0, 1):
            off, half = k * b * 0.62, b * 0.22
            ring = []
            for along, across in ((-a * 0.7, off - half), (a * 0.7, off - half), (a * 0.7, off + half), (-a * 0.7, off + half)):
                ring += [round(cx + ux * along - uz * across, 2), round(cz + uz * along + ux * across, 2)]
            rows.append(ring)
    return rows


def _ground(out):
    from radoslawa_ground import Ground

    class Here(Ground):
        BOX = BOX
    return Here(out)


def _off_lanes(ground, x, z, gap):
    from radoslawa_ground import _seg
    return all(_seg(x, z, a, b) >= half + gap for a, b, half in ground.lines)


def _belt_trees(out, ground):
    """[x, z, top, crown radius, crown base] of every new tree."""
    from radoslawa_ground import _hash, _inside, _off_the_paths, _seg
    off_paths = _off_the_paths(out)
    flat = out["trees3d"]
    old = [(flat[i], flat[i + 1]) for i in range(0, len(flat) - 5, 6) if _in_box(flat[i], flat[i + 1])]
    parked = out["parked"]
    cars = [(parked[i], parked[i + 1]) for i in range(0, len(parked) - 3, 4) if _in_box(parked[i], parked[i + 1])]
    rows = []

    def put(x, z, top, r, gap, island=False):
        # An island lies inside the carriageway's outline, so only the lanes themselves count there.
        free = _off_lanes(ground, x, z, 0.7) if island else ground.clear(x, z, CLEAR, WALK_CLEAR)
        if not free or any(math.dist((x, z), o) < gap for o in old) \
                or any(math.dist((x, z), c) < 3.0 for c in cars) or not off_paths((x, z)):
            return
        rows.append([x, z, round(top, 2), round(r, 2), round(top * 0.24, 2)])
        old.append((x, z))

    for (x0, z0), (x1, z1), step, low, high, crown in ROWS_T:
        n = int(math.dist((x0, z0), (x1, z1)) / step)
        for k in range(n + 1):
            size = _hash(k, x0, 4)
            put(round(x0 + (x1 - x0) * k / n, 2), round(z0 + (z1 - z0) * k / n, 2), low + (high - low) * size,
                crown * (0.85 + 0.3 * size), 3.2)
    for k, (x, z) in enumerate(ISLANDS):
        size = _hash(k, x, 6)
        put(x, z, 6.5 + 3.0 * size, 2.2 + 0.7 * size, 3.2, True)
    for flat_ring, step, low, high, share in BELTS.values():
        ring = _pairs(flat_ring)
        xs, zs = [p[0] for p in ring], [p[1] for p in ring]
        for i in range(math.floor(min(xs) / step), math.ceil(max(xs) / step) + 1):
            for j in range(math.floor(min(zs) / step), math.ceil(max(zs) / step) + 1):
                x = round((i + 0.5 * (j % 2) + 0.6 * (_hash(i, j, 1) - 0.5)) * step, 2)
                z = round((j + 0.6 * (_hash(i, j, 2) - 0.5)) * step, 2)
                edge = min(_seg(x, z, a, b) for a, b in zip(ring, ring[1:] + ring[:1]))
                if not _inside(ring, x, z) or edge < 1.2 or _open_plot(x, z):
                    continue
                size = _hash(i, j, 3)
                put(x, z, low + (high - low) * size, step * (share + 0.14 * size), TREE_GAP)
    return rows


def _bays(out):
    """[x, z, yaw, number] of every bay a car may stand in."""
    number = 0
    for x, z, ux, uz, count, parallel in BAY_ROWS:
        wide, deep = BAY[::-1] if parallel else BAY
        for i in range(count):
            number += 1
            along, off = (i + 0.5) * wide, deep * 0.5
            ax, az = (ux, uz) if parallel else (-uz, ux)
            yield x + ux * along - uz * off, z + uz * along + ux * off, math.atan2(-ax, -az), number
    for (x0, z0), (x1, z1), count, (ax, az) in FREE_ROWS:
        for i in range(count):
            number += 1
            t = i / (count - 1)
            yield x0 + (x1 - x0) * t, z0 + (z1 - z0) * t, math.atan2(-ax, -az), number
    for (x0, z0), (x1, z1) in zip(ISLANDS, ISLANDS[1:]):
        for t in (0.33, 0.67) if math.dist((x0, z0), (x1, z1)) > 7.0 else (0.5,):
            number += 1
            yield x0 + (x1 - x0) * t, z0 + (z1 - z0) * t, math.atan2(-ISLAND_AXIS[0], -ISLAND_AXIS[1]), number
    for at in COMBS:
        comb = next(a for a in out["areas"] if math.dist(a["p"][:2], at) < 1.0)
        ring = _pairs(comb["p"])
        for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
            n = math.dist((ax, az), (bx, bz))
            if not COMB_BAY[0] < n < COMB_BAY[1]:
                continue
            ux, uz = (bx - ax) / n, (bz - az) / n
            nx, nz = (-uz, ux) if ux > 0 else (uz, -ux)      # south, to the service road
            for side in (-1.28, 1.28):
                number += 1
                mx, mz = (ax + bx) * 0.5 + ux * side, (az + bz) * 0.5 + uz * side
                yield mx + nx * 2.7, mz + nz * 2.7, math.atan2(nx, nz), number


def car_rows(out):
    """[x, z, yaw, paint]; a place in a lane, a house, a tree or another car stays empty."""
    import parked_thin
    from deska_ground import _boxes_meet
    from object_audit import World
    world, lanes = World(out), parked_thin.Lanes(out)
    parked, trees = out["parked"], out["trees3d"]
    taken = [tuple(parked[i:i + 3]) for i in range(0, len(parked) - 3, 4) if _in_box(parked[i], parked[i + 1])]
    trunks = [(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6) if _in_box(trees[i], trees[i + 1])]
    rows = []
    for x, z, yaw, number in _bays(out):
        if (number * 5) % (EMPTY * 5 + 1) % EMPTY == 3:
            continue
        if number % 4 == 1:
            yaw += math.pi if yaw <= 0 else -math.pi
        car = (round(x, 2), round(z, 2), round(yaw, 3))
        if any(math.dist(car[:2], n) < 0.1 for n in NO_BAY):
            continue
        if any(math.dist(car[:2], c[:2]) < NEAR_CAR or _boxes_meet(car, c) for c in taken) \
                or any(_boxes_meet(car, r[:3]) for r in rows) or any(math.dist(car[:2], t) < 1.7 for t in trunks) \
                or world.in_building(car[:2], 1.2) or world.lane_gap(car[:2])[0] < 1.0 or parked_thin.in_lane(lanes, car):
            continue
        rows.append([*car, (number * 7 + number // 5) % PAINTS])
    return rows


def _strip(items):
    return [x for x in items if x.get(TAG) != 1]


def _undo(out):
    from legia_ground import _remove_points
    for key in ("areas", "surfaces", "lines"):
        out[key] = _strip(out[key])
    flat, gone = _remove_points(out["trees3d"], 6, out.pop(TREES_KEY, []))
    out["trees3d"] = flat
    for i in reversed(gone):
        del out["trees3d_crown"][i]
    out["parked"], _gone = _remove_points(out["parked"], 4, out.pop(CARS_KEY, []))


def _side_road(out):
    return [r for r in out["roads"] if r.get("k") == "service" and math.dist(r["p"][:2], SIDE_ROAD_AT) < 1.0]


def _zebra(out):
    return [p for p in out["paths"] if p.get("k") == "zebra" and math.dist(p["p"][:2], ZEBRA_AT) < 0.5]


def _hoardings(out):
    return [ln for ln in out["lines"] if ln.get("k") == "fence" and math.dist(ln["p"][:2], HOARDING_AT) < 1.0 and len(ln["p"]) > 12
            and ln.get("ty") in ("bars_black", "hoarding")]


def apply(out):
    """Puts this pass in (its old items out first); returns a one-line summary. A map without the
    place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _here(out):
        return "gdanska_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "gdanska_ground: already in place"
    if len(out["trees3d_crown"]) * 6 != len(out["trees3d"]):
        raise ValueError("gdanska_ground: trees3d and trees3d_crown are out of step")
    _undo(out)
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    for a in out["areas"]:
        if math.dist(a["p"][:2], FIELD_AT) < 1.0:
            a["tone"] = MEADOW
    for road in _side_road(out):
        road["w"], road["c"] = SIDE_ROAD_W, SIDE_ROAD_C
    for zebra in _zebra(out):
        zebra["p"][-2:] = ZEBRA_END
    out["areas"] += [{"k": "grass", "p": list(p), "tone": tone, TAG: 1} for p, tone in GREEN]
    out["surfaces"] += [{"k": "granite", "p": list(FORECOURT), "tone": BLOCKS, TAG: 1}] \
        + [{"k": "garden", "p": list(p), "tone": LAWN, TAG: 1} for p in LAWNS] \
        + [{"k": "garden", "p": list(TRACKSIDE), "tone": MEADOW, TAG: 1}] \
        + [{"k": "garden", "p": p, "tone": BED, TAG: 1} for p in bed_rows()]
    out["lines"] += [{"k": "hedge", "p": list(p), "ty": "hedge_tall", "tc": "context", "sc": "S", "hs": h, TAG: 1} for p, h in HEDGES]
    for line in _hoardings(out):
        line["ty"], line["hs"] = "hoarding", 2.0

    rows = _belt_trees(out, _ground(out))
    flat, crowns = out["trees3d"], out["trees3d_crown"]
    # deska_ground takes its own trees out and puts them back last: this pass's go before those.
    last = {(round(x, 2), round(z, 2)) for x, z in out.get("deska_trees", [])}
    at = next((i // 6 for i in range(0, len(flat), 6) if (round(flat[i], 2), round(flat[i + 1], 2)) in last), len(crowns))
    flat[at * 6:at * 6] = [v for r in rows for v in (*r, 0)]
    crowns[at:at] = [100] * len(rows)
    out[TREES_KEY] = [r[:2] for r in rows]

    cars = car_rows(out)
    parked = out["parked"]
    at = len(parked)   # before the cars varso_lot puts last (lots.json numbers the rows)
    while at and any(point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    parked[at:at] = [v for c in cars for v in c]
    out[CARS_KEY] = [c[:2] for c in cars]
    out[STAMP] = VERSION
    return (f"gdanska_ground: {len(rows)} trees, {len(cars)} parked cars, allotments, thicket, meadow, "
            f"{len(PLOTS_OPEN)} open plots, the station's forecourt")


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _here(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for a in out["areas"] if a.get(TAG) == 1) != len(GREEN):
        return "the allotments or the thicket are missing or doubled"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != 2 + len(LAWNS) + 3 * len(PLOTS_OPEN):
        return "the forecourt, a lawn or a bed is missing or doubled"
    if sum(1 for ln in out["lines"] if ln.get(TAG) == 1) != len(HEDGES):
        return "the avenue's hedge is missing or doubled"
    if any(r["w"] != SIDE_ROAD_W for r in _side_road(out)):
        return "the side road by Słomińskiego 17 is wide again"
    if any(tuple(z["p"][-2:]) != ZEBRA_END for z in _zebra(out)):
        return "the crossing by Słomińskiego 17 runs past the narrow road"
    if len(out["trees3d_crown"]) * 6 != len(out["trees3d"]):
        return "trees3d and trees3d_crown are out of step"
    from deska_ground import _boxes_meet
    from object_audit import World
    flat, parked = out["trees3d"], out["parked"]
    have = {(flat[i], flat[i + 1]) for i in range(0, len(flat) - 5, 6)}
    mine_t = [tuple(t) for t in out.get(TREES_KEY, [])]
    if len(mine_t) < LEAST_TREES or any(t not in have for t in mine_t):
        return f"trees are missing ({len(mine_t)} of at least {LEAST_TREES})"
    ground = _ground(out)
    for x, z in mine_t:
        if not ground.clear(x, z, 0.5, 0.3) and not ((x, z) in ISLANDS and _off_lanes(ground, x, z, 0.5)):
            return f"the tree at ({x}, {z}) stands on a road, a walk or a house"
    cars = [tuple(parked[i:i + 3]) for i in range(0, len(parked) - 3, 4) if _in_box(parked[i], parked[i + 1])]
    mine = {tuple(c) for c in out.get(CARS_KEY, [])}
    if len(mine) < LEAST_CARS or not mine <= {c[:2] for c in cars}:
        return f"parked cars are missing ({len(mine)} of at least {LEAST_CARS})"
    world = World(out)
    for i, a in enumerate(cars):
        if a[:2] not in mine:
            continue
        if world.in_building(a[:2], 0.5) or world.lane_gap(a[:2])[0] < 0.8:
            return f"the parked car at ({a[0]}, {a[1]}) stands in a building or a lane"
        for j, b in enumerate(cars):
            if i != j and math.dist(a[:2], b[:2]) < 5.0 and _boxes_meet(a, b):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("gdanska_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    err = check(out)
    if err:
        print("gdanska_ground: " + err)
        return 1
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
