"""Check whole bays, lot surfaces, effective tree positions and car alignment.

Usage: python3 -I tools/check_lots.py [--osm PATH]
Pass raw Overpass JSON to verify the committed candidate fixture against its source.
"""
import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_lots import (CANDIDATES, MAP, OUTPUT, LotObstacles, apply_lot_edits, apply_rules,
                       bay_outline, bounds, deep_lots, describe, describe_skips, from_osm,
                       local, lot_shapes, lot_surface, parked_cars, read,
                       read_obstacles, select, trunk_index)

MIN_ALIGNMENT = 0.90


def check_rules(lots, city, obstacles):
    corrected = dict(city)
    apply_lot_edits(corrected, lots)
    trunks = trunk_index(corrected)
    lot_index = lot_shapes(lots)
    failures = []
    for i, (lot, shape) in enumerate(zip(lots, lot_index[0])):
        bays = lot.get("b", [])
        if lot["s"] != "asphalt" and bays:
            failures.append(f"lot {i + 1}: {lot['s']} has painted bays")
        slots = list(zip(bays[::2], bays[1::2]))
        if len(bays) % 2 or len(set(slots)) != len(slots):
            failures.append(f"lot {i + 1}: malformed or duplicate bay slots")
        for col, row in slots:
            reason = obstacles.bay_conflict(bay_outline(lot, col, row), shape, trunks)
            if reason:
                failures.append(f"lot {i + 1}, bay {col},{row}: too close to {reason}")
    for tree in trunks[0]:
        p = tree[:2]
        for i in deep_lots(p, lot_index):
            if not obstacles.green_at(p):
                failures.append(f"lot {i + 1}: trunk at {p} is more than 2 m inside")
    return failures, corrected


def selftest():
    lot = {"p": [0, 0, 30, 0, 30, 20, 0, 20], "o": [0, 0], "u": [1, 0],
           "s": "asphalt", "b": [1, 1]}
    empty = LotObstacles({}, [], [])
    assert not check_rules([lot], {}, empty)[0]
    assert "edge" in check_rules([dict(lot, b=[0, 1])], {}, empty)[0][0]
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
    lots, _, trees = apply_rules([dict(lot, s="gravel")], city, obstacles)
    assert trees == {"moved": 1, "dropped": 1}
    assert not lots[0]["b"]
    failures, corrected = check_rules(lots, city, obstacles)
    assert not failures
    assert corrected["trees3d"] == [10, 1.2, *unmoved[2:], *neighbour, *on_island]
    assert corrected["trees3d_crown"] == [75, 85, 90]
    assert corrected["parked"] == [8, 7.5, 0, 0]
    assert city["trees3d"][:2] == [10, 6]

    city = {"trees3d": unmoved + [1.6, 7.5, 12, 3, 4, 0],
            "parked": [10, 1.2, 0, 0, 2.35, 7.5, 0, 0]}
    lots, _, trees = apply_rules([lot], city, empty)
    assert trees == {"dropped": 1}  # The car at the nearest inset prevents the move.
    assert lots[0]["c"] == [1]  # The other car overlaps the trunk already at the edge.


def check(raw):
    city = read(MAP / "centrum.json")
    candidates = read(CANDIDATES)
    if raw is not None:
        source, counts = from_osm(raw, city)
        print("lots before overlap: " + describe(counts, ("parking type", "under 60 m²", "outside map", "no surviving car")))
        if source != candidates:
            return ["OSM candidate fixture is stale (run tools/bake_lots.py with raw OSM)"]
    eligible, skips = select(candidates, city)
    obstacles = read_obstacles(city)
    expected, bays, trees = apply_rules(eligible, city, obstacles)
    lots = read(OUTPUT)
    if not lots:
        return ["no eligible surface parking lots"]
    if any("s" not in lot or "b" not in lot for lot in lots):
        return ["lots.json needs the surface and bay fields from tools/bake_lots.py"]
    failures, corrected = check_rules(lots, city, obstacles)
    if lots != expected:
        return failures + [f"lots.json differs from the bake ({len(lots)} entries, expected {len(expected)})"]

    cars = parked_cars(corrected)
    aligned = total = 0
    lowest = 1.0
    ids = {tuple(lot["p"]): ident for ident, _, lot in candidates}
    for lot, shape in zip(lots, lot_shapes(lots)[0]):
        left, top, right, bottom = bounds(shape.outline)
        here = [local(x, z, lot["o"], lot["u"]) for x, z, _, _ in cars
                if left <= x <= right and top <= z <= bottom and shape.contains((x, z))]
        if not here:
            continue
        matches = sum(0 < v % 16 < 10 and abs(u % 2.5 - 1.25) <= 0.3 for u, v in here)
        share = matches / len(here) if here else 0.0
        if share < MIN_ALIGNMENT:
            failures.append(f"{ids[tuple(lot['p'])]}: {matches}/{len(here)} cars aligned ({share:.1%}, minimum {MIN_ALIGNMENT:.0%})")
        lowest = min(lowest, share)
        aligned += matches
        total += len(here)

    print(f"check_lots counts: {len(lots)} kept of {len(candidates)} with parked cars, "
          f"{aligned}/{total} cars aligned ({aligned / max(total, 1):.2%}), lowest lot {lowest:.2%}")
    print(f"check_lots clearance: {bays['kept']} bays kept, {bays.total() - bays['kept']} dropped, "
          f"{trees['moved']} trees moved and {trees['dropped']} dropped")
    print(f"check_lots skipped: {describe_skips(skips)}")
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--osm", type=Path)
    parser.add_argument("--selftest", action="store_true", help="run only the geometry selftests")
    args = parser.parse_args()
    try:
        selftest()
        failures = [] if args.selftest else check(args.osm)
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
