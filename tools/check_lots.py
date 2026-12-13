"""Check closed parking rows, grid clearance, lot surfaces and point edits.

Usage: python3 -I tools/check_lots.py [--osm PATH] [--min-run N]
Pass raw Overpass JSON to verify the committed candidate fixture against its source.
"""
import argparse
from collections import Counter, defaultdict
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_lots import (BAY_DEPTH, CANDIDATES, GRID_CLEARANCE, MAP, MIN_RUN, OUTPUT,
                       LotObstacles, apply_lot_edits, apply_rules, axes_differ, bay_outline,
                       bay_runs, bounds, deep_lots, describe, describe_skips, edges, from_osm,
                       grow, indexed, local, lot_neighbours, lot_shapes, lot_surface, nearby,
                       parked_cars, polygon_hits, read, read_obstacles, row_paint, row_start,
                       select, trunk_index)
from bake_sectors import lot_records
from bake_lots import ROOT, has_parked_car, lot_frame
from bake_osm import centroid, inside
from map_shape import Shape

MIN_ALIGNMENT = 0.90


def check_rows(lot, min_run):
    """Compare the paint's unit edges with each run's closed frame and dividers."""
    failures = []
    expected = set()
    ends = defaultdict(lambda: -1)
    if lot["s"] != "asphalt" and (lot["r"] or lot["m"]):
        failures.append(f"{lot['s']} has painted bays")
    slots = []
    for run in lot["r"]:
        if (len(run) != 3 or any(type(n) is not int for n in run)
                or min(run) < 0 or run[1] >= run[2]):
            failures.append("malformed run")
            continue
        row, first, end = run
        if end - first < min_run:
            failures.append(f"row {row}: run shorter than {min_run} bays")
        if first <= ends[row]:
            failures.append(f"row {row}: runs overlap or touch")
        ends[row] = end
        front = row_start(row)
        back = front + BAY_DEPTH
        slots.extend((col, row) for col in range(first, end))
        expected.update((col, v, col + 1, v) for col in range(first, end) for v in (front, back))
        expected.update((col, v, col, v + 1) for col in range(first, end + 1) for v in range(front, back))

    actual = Counter()
    for line in lot["m"]:
        if len(line) != 4 or any(type(n) is not int or n < 0 for n in line):
            failures.append("malformed paint segment")
            continue
        u, v, end_u, end_v = line
        if v == end_v and u < end_u:
            actual.update((x, v, x + 1, v) for x in range(u, end_u))
        elif u == end_u and v < end_v:
            actual.update((u, x, u, x + 1) for x in range(v, end_v))
        else:
            failures.append("paint segment is diagonal, reversed or empty")
    if set(actual) != expected:
        failures.append("run is open or paint extends beyond a run")
    if any(count > 1 for count in actual.values()):
        failures.append("painted edges overlap")
    return failures, slots


def check_grids(lots, lot_index, all_bays, original_axes):
    shapes, _ = lot_index
    paint = [indexed(bays) for bays in all_bays]
    for i, larger in lot_neighbours(lot_index):
        for j in larger:
            if lots[j]["s"] != "asphalt":
                continue
            separated = (axes_differ(lots[i]["u"], lots[j]["u"])
                         or axes_differ(original_axes[i], original_axes[j]))
            clearance = GRID_CLEARANCE if separated else 0.0
            for bay in all_bays[i]:
                perimeter = edges(bay)
                if separated and shapes[j].hits_bay(bay, perimeter):
                    yield f"lot {i + 1}: smaller grid spills into lot {j + 1}"
                    break
                if any(polygon_hits(bay, perimeter, other, edges(other), clearance)
                       for other in nearby(paint[j], grow(bounds(bay), clearance))):
                    yield f"lot {i + 1}: grid crosses or is too close to lot {j + 1}"
                    break


def check_rules(bake, city, obstacles, min_run=MIN_RUN, original_axes=None):
    lots = lot_records(bake)
    corrected = dict(city)
    apply_lot_edits(corrected, bake)
    trunks = trunk_index(corrected)
    lot_index = lot_shapes(lots)
    failures = []
    all_bays = []
    for i, (lot, shape) in enumerate(zip(lots, lot_index[0])):
        row_failures, slots = check_rows(lot, min_run)
        failures.extend(f"lot {i + 1}: {f}" for f in row_failures)
        bays = [bay_outline(lot, col, row) for col, row in slots]
        all_bays.append(bays)
        for (col, row), bay in zip(slots, bays):
            reason = obstacles.bay_conflict(bay, shape, trunks)
            if reason:
                failures.append(f"lot {i + 1}, bay {col},{row}: too close to {reason}")
    failures.extend(check_grids(lots, lot_index, all_bays, original_axes or [lot["u"] for lot in lots]))
    for tree in trunks[0]:
        p = tree[:2]
        for i in deep_lots(p, lot_index):
            if not obstacles.green_at(p):
                failures.append(f"lot {i + 1}: trunk at {p} is more than 2 m inside")
    return failures, corrected


def selftest():
    def with_runs(lot, runs):
        return dict(lot, r=runs, m=list(row_paint(runs)))

    lot = {"p": [0, 0, 30, 0, 30, 20, 0, 20], "o": [0, 0], "u": [1, 0],
           "s": "asphalt"}
    lot = with_runs(lot, [[1, 1, 5]])
    empty = LotObstacles({}, [], [])
    assert not check_rules([lot], {}, empty)[0]
    assert "edge" in check_rules([with_runs(lot, [[1, 0, 4]])], {}, empty)[0][0]
    assert "shorter" in check_rules([with_runs(lot, [[1, 1, 4]])], {}, empty)[0][0]
    assert "open" in check_rules([dict(lot, m=lot["m"][:-1])], {}, empty)[0][0]
    assert "open" in check_rules([dict(lot, m=lot["m"] + [[5, 5, 6, 5]])], {}, empty)[0][0]
    assert list(bay_runs([(col, 1) for col in [1, 2, 3, 4, 6, 7, 8, 9]])) == [[1, 1, 5], [1, 6, 10]]
    double = with_runs(dict(lot, p=[0, -2, 30, -2, 30, 20, 0, 20]), [[0, 1, 6], [1, 3, 8]])
    assert not check_rules([double], {}, empty)[0]
    assert [line for line in double["m"] if line[1] == line[3] == 5] == [[1, 5, 8, 5]]
    assert "overlap" in check_rules([dict(double, m=double["m"] + [[3, 5, 6, 5]])], {}, empty)[0][0]
    concave = dict(lot, p=[0, 0, 30, 0, 30, 20, 4.3, 20, 4.3, 8.5, 3.8, 8.5, 3.8, 20, 0, 20])
    assert "edge" in check_rules([concave], {}, empty)[0][0]
    holed = dict(lot, h=[[3, 7, 4, 7, 4, 8, 3, 8]])
    assert "edge" in check_rules([holed], {}, empty)[0][0]
    near_fence = {"k": "fence", "ty": "bars_black", "p": [5.4, 4, 5.4, 11]}
    for kind in ("fence", "wall", "hedge"):
        barrier = dict(near_fence, k=kind)
        assert "barrier" in check_rules([lot], {}, LotObstacles({"lines": [barrier]}, [], []))[0][0]
    removed = dict(near_fence, ty="removed")
    assert not check_rules([lot], {}, LotObstacles({"lines": [removed]}, [], []))[0]
    blocked_bay = LotObstacles({"lines": [dict(near_fence, p=[15, 4, 15, 11])]}, [], [])
    split, _, _ = apply_rules([lot], {"parked": []}, blocked_bay)
    assert split["lots"][0]["r"] == [[1, 1, 5], [1, 7, 11]]
    walk = {"p": [4, 3, 4, 6], "w": 2.2, "k": "foot"}
    assert "path" in check_rules([lot], {}, LotObstacles({"paths": [walk]}, [], []))[0][0]
    bld = [3, 7, 4, 7, 4, 8, 3, 8]  # A building entirely within the bay.
    for city, lod2 in [({"buildings": [{"p": bld}]}, []), ({}, [bld])]:
        assert "building" in check_rules([lot], {}, LotObstacles(city, lod2, []))[0][0]
    trunk = [2, 8, 12, 3, 4, 0]  # Centre outside the bay, trunk inside its clearance.
    assert "trunk" in check_rules([lot], {"trees3d": trunk}, empty)[0][0]
    for tag, surface in [(None, "asphalt"), ("asphalt", "asphalt"), ("concrete", "asphalt"),
                         ("gravel", "gravel"), ("fine_gravel", "gravel"), ("compacted", "gravel"),
                         ("dirt", "gravel"), ("ground", "gravel"), ("unpaved", "gravel"),
                         ("paving_stones", "pavers"), ("sett", "pavers")]:
        assert lot_surface(tag) == surface
    for surface in ("gravel", "pavers"):
        assert "painted bays" in check_rules([dict(lot, s=surface)], {}, empty)[0][0]

    unmoved = [10, 6, 12, 3, 4, 0]
    blocked = [20, 6, 12, 3, 4, 0]
    neighbour = [20, -1, 12, 3, 4, 0]
    on_island = [15, 8, 12, 3, 4, 0]
    city = {"trees3d": unmoved + blocked + neighbour + on_island, "trees3d_crown": [75, 80, 85, 90],
            "parked": [4, 7.5, 0, 0, 8, 7.5, 0, 0],
            "lines": [dict(near_fence, p=[3.9, 6, 3.9, 9])],
            "islands": [{"p": [14, 7, 16, 7, 16, 9, 14, 9]}]}
    obstacles = LotObstacles(city, [], [])
    assert sum("more than 2 m" in f for f in check_rules([lot], city, obstacles)[0]) == 2
    bake, _, trees = apply_rules([dict(lot, s="gravel")], city, obstacles)
    assert trees["lot"] == {"moved": 1, "dropped": 1}
    assert not bake["lots"][0]["r"]
    failures, corrected = check_rules(bake, city, obstacles)
    assert not failures
    assert corrected["trees3d"] == [10, 1.2, *unmoved[2:], *neighbour, *on_island]
    assert corrected["trees3d_crown"] == [75, 85, 90]
    assert corrected["parked"] == [8, 7.5, 0, 0]
    assert city["trees3d"][:2] == [10, 6]

    city = {"trees3d": unmoved + [1.6, 7.5, 12, 3, 4, 0],
            "parked": [10, 1.2, 0, 0, 2.35, 7.5, 0, 0]}
    bake, _, trees = apply_rules([lot], city, empty)
    assert trees["lot"] == {"dropped": 1}  # The car at the nearest inset prevents the move.
    assert bake["lots"][0]["c"] == [1]  # The other car overlaps the trunk already at the edge.

    large = dict(lot, p=[0, -1, 40, -1, 40, 24, 0, 24])
    small = with_runs(dict(lot, p=[30, 6, 59, 6, 59, 40, 30, 40],
                           u=[0, 1], o=[45, 6]), [[1, 1, 5]])
    crossed = with_runs(large, [[1, 10, 15]])
    assert any("spills" in f for f in check_rules([crossed, small], {}, empty)[0])
    parallel = with_runs(dict(small, o=[30, 4], u=[1, 0]), [[1, 1, 5]])
    assert any("grid crosses" in f for f in check_rules([crossed, parallel], {}, empty)[0])
    clean, _, _ = apply_rules([large, small], {"parked": []}, empty)
    assert not check_rules(clean, {}, empty, original_axes=[large["u"], small["u"]])[0]
    clean = clean["lots"]
    assert clean[1]["u"] == large["u"] and clean[1]["r"]
    nearby_lot = with_runs(dict(small, p=[40.75, 6, 62, 6, 62, 40, 40.75, 40],
                                o=[52.75, 6]), [[1, 1, 5]])
    large = with_runs(dict(large, o=[1.9, 0]), [[1, 11, 15]])
    assert not check_rules([large, nearby_lot], {}, empty)[0]
    close = dict(nearby_lot, o=[52.15, 6])
    assert any("too close to lot" in f for f in check_rules([large, close], {}, empty)[0])
    moved, _, _ = apply_rules([large, nearby_lot], {"parked": [43.8, 14.75, 1.57, 2]}, empty)
    failures, corrected = check_rules(moved, {"parked": [43.8, 14.75, 1.57, 2]}, empty)
    moved = moved["lots"]
    assert moved[1]["u"] == large["u"] and moved[1]["cm"][0][0] == 0
    assert not failures and corrected["parked"] == moved[1]["cm"][0][1:] + [2]


def missed_outlines(city, candidates):
    """Large OSM car parks (ground_mix_parking.json) inside the city with a parked car that never
    became a candidate. The lot bake once used an outline without the north-east rectangle, so
    every car park there was dropped as "outside map" (Astra review, 2026-12-13)."""
    rect = Shape(city["bounds"], city.get("outside", []))
    near = defaultdict(list)
    for car in parked_cars(city):
        for i in range(int(car[0] - 0.7) - 1, int(car[0] + 0.7) + 2):
            for j in range(int(car[1] - 0.7) - 1, int(car[1] + 0.7) + 2):
                near[i, j].append(car)
    # Relations become one candidate per outer ring (relation/<id>/<ring>).
    known = {row[0] for row in candidates} | {row[0].rsplit("/", 1)[0] for row in candidates}
    missed = []
    for ident, rings in read(ROOT / "tools/ground_mix_parking.json"):
        ring = [tuple(p) for p in rings[0]]
        if ident in known or not inside(rect, *centroid(ring)):
            continue
        if has_parked_car(ring, rect, lot_frame(ring), near):
            missed.append(ident)
    return missed


def dry_lots(lots):
    """Lots whose centre water.bin does not call road or paving (B 128 or 64): they darken in
    rain but would hold no puddles or reflections (bake_water.py, Astra review 2026-12-13)."""
    import struct
    blob = (MAP / "water.bin").read_bytes()
    w, h, x0, z0, px = struct.unpack_from("<IIfff", blob)
    dry = []
    for lot in lots:
        ring = list(zip(lot["p"][0::2], lot["p"][1::2]))
        x, z = centroid(ring)
        i, j = int((x - x0) / px), int((z - z0) / px)
        if not (0 <= i < w and 0 <= j < h and blob[20 + 4 * (j * w + i) + 2] in (64, 128)):
            dry.append(lot["id"])
    return dry


def check(raw, min_run):
    import map_pack
    if not map_pack.have_pack(map_pack.load_manifest()):
        return ["game/map is not the map pack tools/map_pack.json names: lots.json can't be "
                "compared with a bake on another LoD2 (python3 -I tools/map_pack.py fetch)"]
    city = read(MAP / "centrum.json")
    candidates = read(CANDIDATES)
    missed = missed_outlines(city, candidates)
    if missed:
        return [f"{len(missed)} car parks inside the city with parked cars are not lot candidates "
                f"(first {missed[0]}): bake_lots.py must use the city's own outline"]
    if raw is not None:
        source, counts = from_osm(raw, city)
        print("lots before overlap: " + describe(counts, ("parking type", "under 60 m²", "outside map", "no surviving car")))
        if source != candidates:
            return ["OSM candidate fixture is stale (run tools/bake_lots.py with raw OSM)"]
    eligible, skips = select(candidates, city)
    obstacles = read_obstacles(city)
    expected, bays, trees = apply_rules(eligible, city, obstacles, min_run)
    bake = read(OUTPUT)
    lots = lot_records(bake)
    if not lots:
        return ["no eligible surface parking lots"]
    if any(not {"id", "s", "r", "m"}.issubset(lot) for lot in lots):
        return ["lots.json needs the surface, run and paint fields from tools/bake_lots.py"]
    axes = {lot["id"]: lot["u"] for lot in eligible}
    failures, corrected = check_rules(bake, city, obstacles, min_run,
                                      [axes.get(lot["id"], lot["u"]) for lot in lots])
    if bake != expected:
        return failures + [f"lots.json differs from the bake ({len(lots)} lots, expected {len(expected['lots'])})"]

    dry = dry_lots(lots)
    if len(dry) > len(lots) // 20:
        failures.append(f"{len(dry)} of {len(lots)} lots are dry in water.bin (first {dry[0]}): re-run tools/bake_water.py")
    cars = parked_cars(corrected)
    aligned = total = 0
    lowest = 1.0
    for lot, shape in zip(lots, lot_shapes(lots)[0]):
        left, top, right, bottom = bounds(shape.outline)
        here = [local(x, z, lot["o"], lot["u"]) for x, z, _, _ in cars
                if left <= x <= right and top <= z <= bottom and shape.contains((x, z))]
        if not here:
            continue
        matches = sum(0 < v % 16 < 10 and abs(u % 2.5 - 1.25) <= 0.3 for u, v in here)
        share = matches / len(here) if here else 0.0
        if share < MIN_ALIGNMENT:
            failures.append(f"{lot['id']}: {matches}/{len(here)} cars aligned ({share:.1%}, minimum {MIN_ALIGNMENT:.0%})")
        lowest = min(lowest, share)
        aligned += matches
        total += len(here)

    print(f"check_lots counts: {len(lots)} kept of {len(candidates)} with parked cars, "
          f"{aligned}/{total} cars aligned ({aligned / max(total, 1):.2%}), lowest lot {lowest:.2%}")
    print(f"check_lots rows: {bays['runs']} closed runs, {bays['kept']} bays, "
          f"{bays['short runs']} short runs dropped ({bays['short bays']} bays)")
    print("check_lots grids: "
          f"{bays['aligned lots']} lots realigned with {sum(len(lot.get('cm', [])) for lot in lots)} cars moved, "
          f"{trees['lot']['moved']} lot trees moved and {trees['lot']['dropped']} dropped")
    print(f"check_lots skipped: {describe_skips(skips)}")
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--osm", type=Path)
    parser.add_argument("--min-run", type=int, default=MIN_RUN)
    parser.add_argument("--selftest", action="store_true", help="run only the geometry selftests")
    args = parser.parse_args()
    if args.min_run < 1:
        parser.error("--min-run must be positive")
    try:
        selftest()
        failures = [] if args.selftest else check(args.osm, args.min_run)
    except (OSError, ValueError, AssertionError) as error:
        failures = [str(error) or "lot geometry selftest failed"]
    if failures:
        for failure in failures:
            print(f"check_lots: FAIL {failure}")
        return 1
    print("check_lots: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
