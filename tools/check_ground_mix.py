"""Check the ground-mix grid, bare-ground coverage and every large surface car park.

Usage: python3 -I tools/check_ground_mix.py [--osm PATH]
By default the parking outlines come from the bake's committed CI fixture.
Pass raw Overpass JSON to verify the fixture against its source as well.
"""
import argparse
import json
import math
from pathlib import Path
import struct
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_ground_mix import (Grid, HEADER, MAP, PARKING, POLYGON_PARKING, PX,
                             bare_mask, coverage, osm_polygons, playable_mask)

# G7: share of bare ground the OSM mix colours (green or asphalt).
# Ratchet: measured 30.61 % on 2026-12-03 (OSM margins: 3 m by roads, 2 m by walls); raise, never lower.
# 2026-12-13: set to 28 % on the merged main, 28.82 % in all. The north-east rectangle (#1319, z < -2045)
# added 261,414 bare texels at 17.67 % (OSM has little landuse there); the rest still measures 30.90 %.
MIN_COVERAGE = 0.28
MIN_PARKING = 0.80


def check(raw):
    ao = Grid.from_header(MAP / "ao.bin")
    path = MAP / "grounds.bin"
    grid = Grid.from_header(path)
    expected = Grid(math.ceil(ao.width * ao.px / PX), math.ceil(ao.height * ao.px / PX),
                    ao.x0, ao.z0, PX)
    if grid != expected or path.stat().st_size != HEADER.size + 2 * grid.size:
        return ["G6: grounds.bin must share ao.bin's origin and extent at 2 m per texel"]

    city = json.loads((MAP / "centrum.json").read_bytes())
    texels = path.read_bytes()[HEADER.size:]
    green, asphalt = texels[::2], texels[1::2]
    total, g, a, union = coverage(bare_mask(city, grid), green, asphalt)
    failures = []
    if not total:
        return ["G7: there are no bare texels"]
    print(f"check_ground_mix counts: {total:,} bare texels, green {g / total:.2%}, "
          f"asphalt {a / total:.2%}, either {union / total:.2%}")
    if union / total < MIN_COVERAGE:
        failures.append(f"G7: {union / total:.2%} of bare texels have green or asphalt, minimum {MIN_COVERAGE:.0%}")

    lots = json.loads(PARKING.read_bytes())
    if raw is not None:
        source = {ident: rings for kind, ident, rings, area in osm_polygons(raw) if kind == 5 and area > 300}
        fixture = {ident: [[tuple(p) for p in ring] for ring in rings] for ident, rings in lots}
        if source != fixture:
            failures.append("G8: large surface parking fixture is stale (re-run tools/bake_ground_mix.py)")
    playable = playable_mask(city, grid)
    shares = []
    for ident, rings in lots:
        size = painted = 0
        for first, end in grid.polygon(rings):
            for inside, value in zip(playable[first:end], asphalt[first:end]):
                size += inside
                painted += inside and (value > 127 or value == POLYGON_PARKING)
        if size:
            share = painted / size
            shares.append(share)
            if share < MIN_PARKING:
                failures.append(f"G8: {ident} has {share:.2%} asphalt, minimum {MIN_PARKING:.0%}")
    if shares:
        print(f"check_ground_mix parking: {len(shares)} lots over 300 m², lowest asphalt share {min(shares):.2%}")
    else:
        failures.append("G8: no large surface parking lots overlap the playable map")
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--osm", type=Path)
    args = parser.parse_args()
    try:
        failures = check(args.osm)
    except (OSError, ValueError, struct.error) as error:
        failures = [str(error)]
    if failures:
        for failure in failures:
            print(f"check_ground_mix: FAIL {failure}")
        return 1
    print("check_ground_mix: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
