"""Check painted lot coverage, protected surfaces and alignment with parked cars.

Usage: python3 -I tools/check_lots.py [--osm PATH]
Pass raw Overpass JSON to verify the committed candidate fixture against its source.
"""
import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_lots import (CANDIDATES, MAP, OUTPUT, bounds, describe, describe_skips, from_osm,
                       local, parked_cars, point_in_poly, points, read, select)

MIN_ALIGNMENT = 0.90


def check(raw):
    city = read(MAP / "centrum.json")
    candidates = read(CANDIDATES)
    if raw is not None:
        source, counts = from_osm(raw, city)
        print("lots before overlap: " + describe(counts, ("parking type", "under 60 m²", "outside map", "no surviving car")))
        if source != candidates:
            return ["OSM candidate fixture is stale (run tools/bake_lots.py with raw OSM)"]
    expected, skips = select(candidates, city)
    lots = read(OUTPUT)
    if lots != expected:
        return [f"lots.json differs from the eligible OSM lots ({len(lots)} entries, expected {len(expected)})"]
    if not lots:
        return ["no eligible surface parking lots"]

    cars = parked_cars(city)
    aligned = total = 0
    lowest = 1.0
    failures = []
    ids = {tuple(lot["p"]): ident for ident, _, lot in candidates}
    for lot in lots:
        poly = points(lot["p"])
        left, top, right, bottom = bounds(poly)
        here = [local(x, z, lot["o"], lot["u"]) for x, z, _, _ in cars
                if left <= x <= right and top <= z <= bottom and point_in_poly(x, z, poly)]
        matches = sum(0 < v % 16 < 10 and abs(u % 2.5 - 1.25) <= 0.3 for u, v in here)
        share = matches / len(here) if here else 0.0
        if share < MIN_ALIGNMENT:
            failures.append(f"{ids[tuple(lot['p'])]}: {matches}/{len(here)} cars aligned ({share:.1%}, minimum {MIN_ALIGNMENT:.0%})")
        lowest = min(lowest, share)
        aligned += matches
        total += len(here)

    print(f"check_lots counts: {len(lots)} kept of {len(candidates)} with parked cars, "
          f"{aligned}/{total} cars aligned ({aligned / max(total, 1):.2%}), lowest lot {lowest:.2%}")
    print(f"check_lots skipped: {describe_skips(skips)}")
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--osm", type=Path)
    args = parser.parse_args()
    try:
        failures = check(args.osm)
    except (OSError, ValueError) as error:
        failures = [str(error)]
    if failures:
        for failure in failures:
            print(f"check_lots: FAIL {failure}")
        return 1
    print("check_lots: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
