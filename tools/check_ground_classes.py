#!/usr/bin/env python3
"""Check the photo-ground fixture without shipping or reopening the orthophoto.

    python3 -I tools/check_ground_classes.py --selftest
"""
import argparse
from collections import Counter, defaultdict
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from classify_ground import (CLASSES, CONFIDENCE, EPS, LABELS, MAP, MIN_AREA, OUTPUT, PILOTS, SAMPLES, SECTOR,
                             UNKNOWN, Obstructions, Raster, bounds, cross, crown_fill, edges, exclusions,
                             in_box, intersects, load_inputs, local_shape, passes, photo_masks, polygons, predict,
                             read, rectangle, ring_area, ring_key, ring_pairs, score, shape_area, valid_shape,
                             smooth_ring, validate_samples)

# Native bare m² and classified m², after subtracting holes, measured with map pack 3's LoD2
# (2026-12-13; the first numbers came from a stale LoD2 pack). Coverage may move by at most two
# percentage points per pilot.
COVERAGE = {
    "konopnickiej": (4071.67, 2800.94),
    "wojtowska": (10395.81, 8685.24),
    "praga": (12893.65, 8301.04),
}
MAX_STAIRCASE = 0.05


def check_staircase(rings):
    """Count short outgoing edges at near-right turns, including the closing edge."""
    steps = total = 0
    for ring in rings:
        total += len(ring)
        for i, b in enumerate(ring):
            a, c = ring[i - 1], ring[(i + 1) % len(ring)]
            if math.dist(b, c) >= 1.0:
                continue
            dot = (b[0] - a[0]) * (c[0] - b[0]) + (b[1] - a[1]) * (c[1] - b[1])
            angle = math.degrees(math.atan2(abs(cross(a, b, c)), dot))
            if 80 <= angle <= 100:
                steps += 1
    share = steps / total
    if share > MAX_STAIRCASE:
        raise ValueError(f"staircase {steps}/{total} ({share:.2%}) exceeds {MAX_STAIRCASE:.0%}")
    return share


def check_polygon(row, fixed):
    for ring in (row["p"], *row["holes"]):
        if len(ring) < 6 or len(ring) % 2 or not all(type(c) in (int, float) and math.isfinite(c) for c in ring):
            raise ValueError("invalid ring coordinates")
    outer, holes = ring_pairs(row, "holes")
    if not valid_shape(outer, holes):
        raise ValueError("invalid or intersecting rings")
    if not in_box(PILOTS[row["pilot"]], bounds(outer)):
        raise ValueError("outside pilot box")
    i, j = row["sector"]
    if type(i) is not int or type(j) is not int or not in_box(
            (i * SECTOR, j * SECTOR, (i + 1) * SECTOR, (j + 1) * SECTOR), bounds(outer)):
        raise ValueError("crosses sector border")
    if obstruction := fixed.overlap(outer, holes):
        raise ValueError(f"overlaps {obstruction}")
    return outer, holes


def shared_edges(rows, axis, seam):
    """Occupied runs along one side of a sector border, ignoring redundant vertices."""
    spans = []
    for outer, holes in rows:
        for ring in (outer, *holes):
            spans.extend(sorted((a[1 - axis], b[1 - axis])) for a, b in edges(ring)
                         if abs(a[axis] - seam) <= EPS and abs(b[axis] - seam) <= EPS)
    merged = []
    for lo, hi in sorted(spans):
        if merged and lo <= merged[-1][1] + EPS:
            merged[-1][1] = max(hi, merged[-1][1])
        else:
            merged.append([lo, hi])
    return merged


def check_seams(patches):
    for patch, tiles in patches.items():
        for (i, j), rows in tiles.items():
            for axis, next_key in enumerate(((i + 1, j), (i, j + 1))):
                if next_key not in tiles:
                    continue
                seam = next_key[axis] * SECTOR
                if shared_edges(rows, axis, seam) != shared_edges(tiles[next_key], axis, seam):
                    raise ValueError(f"patch {patch} has unmatched edges at sector border {seam}")


def check(doc, samples, map_dir):
    validate_samples(samples)
    if (doc["version"] != 1 or doc["threshold"] != CONFIDENCE
            or {k: tuple(v) for k, v in doc["pilots"].items()} != PILOTS):
        raise ValueError("fixture version, threshold or pilot extent changed")
    city, lots, lod2 = load_inputs(map_dir)
    known = {ring_key(ring_pairs(b, "holes")[0]) for b in city["buildings"]}
    for b in doc["osm_courtyards"]:
        outer, holes = ring_pairs(b, "holes")
        if ring_key(outer) not in known or not holes or not local_shape(outer):
            raise ValueError("OSM courtyard has no pilot building")
        # The source relation can give either winding.
        if not valid_shape(orient(outer, True), [orient(h, False) for h in holes]):
            raise ValueError("invalid OSM courtyard geometry")
    authored = exclusions(city, lots, lod2, doc["osm_courtyards"])
    fixed = Obstructions([*(shape for shape in authored if local_shape(shape[1])), *photo_masks(city, samples)])
    rows = doc["polygons"]
    if not rows:
        raise ValueError("empty pilot fixture")
    area = Counter()
    totals = Counter()
    patch_class = {}
    patches = defaultdict(lambda: defaultdict(list))
    shapes = []
    for n, row in enumerate(rows):
        try:
            kind, pilot = row["class"], row["pilot"]
            if kind not in CLASSES:
                raise ValueError(f"unexpected class {kind}")
            outer, holes = check_polygon(row, fixed)
            box = bounds(outer)
            nearby = Obstructions(("another photo polygon", p, h) for p, h, b in shapes if intersects(box, b))
            if nearby.overlap(outer, holes):
                raise ValueError("overlaps another photo polygon")
            shapes.append((outer, holes, box))
            value = shape_area(outer, holes)
            area[pilot, kind] += value
            patch = pilot, row["patch"]
            if type(patch[1]) is not int or patch[1] < 0 or patch_class.setdefault(patch, kind) != kind:
                raise ValueError("inconsistent patch id or class")
            totals[patch] += value
            patches[patch][tuple(row["sector"])].append((outer, holes))
        except (ValueError, KeyError, TypeError) as exc:
            raise ValueError(f"polygon {n}: {exc}") from exc
    if any(m2 < MIN_AREA - EPS for m2 in totals.values()):
        raise ValueError("patch below 30 square metres")
    check_seams(patches)
    staircase = check_staircase(ring for outer, holes, _ in shapes for ring in (outer, *holes))

    for pilot, box in PILOTS.items():
        coverage = doc["coverage"][pilot]
        if any(not math.isclose(coverage[k], area[pilot, k], abs_tol=0.01) for k in CLASSES):
            raise ValueError(f"{pilot}: reported areas disagree with the polygons")
        bare = coverage["bare_m2"]
        unknown = coverage["unknown_m2"]
        expected_bare, baseline = COVERAGE[pilot]
        classified = sum(area[pilot, k] for k in CLASSES)
        if bare != expected_bare or classified < 0.60 * bare or abs(classified - baseline) > 0.02 * bare:
            raise ValueError(f"{pilot}: bare denominator or coverage outside tolerance ({classified:.2f} m²)")
        if not (0 <= unknown <= bare <= shape_area(rectangle(box))
                and abs(bare - unknown - classified) <= 0.02):
            raise ValueError(f"{pilot}: inconsistent unknown area")
    check_validation(doc, samples, {r["class"] for r in rows})
    return len(rows), sum(len(h) for _, h, _ in shapes), staircase


def orient(ring, positive):
    return ring if (ring_area(ring) > 0) == positive else ring[::-1]


def check_validation(doc, samples, emitted):
    held = samples["held_out"]
    raw, vectors = doc["pixel_predictions"], doc["polygon_predictions"]
    for predictions in (raw, vectors):
        if len(predictions) != len(held) or any(p not in LABELS for p in predictions):
            raise ValueError("invalid held-out prediction list")
    pixel_score, polygon_score = score(held, raw), score(held, vectors)
    for k in CLASSES:
        wanted = {"pixel": pixel_score[k], "polygon": polygon_score[k], "emitted": k in emitted}
        if doc["validation"][k] != wanted:
            raise ValueError(f"{k}: recorded held-out precision disagrees with its predictions")
        if k in emitted and not (passes(pixel_score[k]) and passes(polygon_score[k])):
            raise ValueError(f"{k}: held-out precision or support missed the threshold")
    for sample, candidate in zip(held, vectors):
        expected = candidate if candidate in emitted else UNKNOWN
        if predict((sample["x"], sample["z"]), doc["polygons"]) != expected:
            raise ValueError("held-out prediction disagrees with the shipped polygons")


def selftest():
    # A diagonal lawn in native pixels has a right turn at every stair tread.
    raw = [(0, 0)] + [(0.87 * x, 0.87 * z) for x in range(1, 13) for z in (x - 1, x)] + [(0, 10.44)]
    try:
        check_staircase([raw])
    except ValueError as exc:
        if "staircase" not in str(exc):
            raise
    else:
        raise ValueError("selftest: raw pixel staircase passed")
    locked = {raw[12], raw[-1]}
    smooth = smooth_ring(raw, (-10, -10, 20, 20), locked, [], 1.2, 0.7)
    check_staircase([smooth])
    if not locked.issubset(smooth) or not valid_shape(smooth, []):
        raise ValueError("selftest: smoothing moved a locked vertex or broke the outline")

    # A courtyard tree surrounded by pavement should retain the pavement.
    # Change just the 2–4 m annulus to grass and it should revert to lawn.
    axis = list(range(-7, 8))
    for ring, expected in (("paving", "paving"), ("asphalt", "asphalt"), ("lawn", "lawn"), ("dirt", "lawn")):
        labels = [[LABELS.index(ring if 4 <= math.hypot(x, z) <= 6 else "paving")
                   for x in range(-7, 7)] for z in range(-7, 7)]
        labels[7][7] = -1
        labels[7][8] = 0  # Car under the crown.
        crown_fill(axis, axis, [(0.5, 0.5, 2)], labels, [[0.0] * 14 for _ in range(14)])
        if labels[7][7] != LABELS.index(expected) or labels[7][8] != 0:
            raise ValueError("selftest: crown fill lost its ring majority or painted a car")

    # One courtyard hole and a patch that survives on both sides of z=512.
    hole = rectangle((13, 505, 17, 509))
    fixed = Obstructions([("building", hole, [])])
    xs, zs = list(range(10, 21)), list(range(502, 518))
    labels = [[1 if not (13 <= x < 17 and 505 <= z < 509) else 0 for x in xs[:-1]] for z in zs[:-1]]
    rows = polygons(Raster(xs, zs, labels, 134.0), "konopnickiej", fixed, [], [], CLASSES)
    holed = [row for row in rows if row["holes"]]
    if len(rows) != 2 or len(holed) != 1 or predict((15, 507), rows) != UNKNOWN:
        raise ValueError("selftest: contour or sector clip lost the courtyard hole")
    patches = {0: {tuple(row["sector"]): [check_polygon(row, fixed)] for row in rows}}
    check_seams(patches)
    north, south = patches[0][(0, 0)], patches[0][(0, 1)]
    if shared_edges(north, 1, 512) != [[10, 20]] or shared_edges(south, 1, 512) != [[10, 20]]:
        raise ValueError("selftest: a sector border moved")
    try:
        check_polygon(dict(holed[0], holes=[]), fixed)
    except ValueError as exc:
        if "overlaps building" not in str(exc):
            raise
    else:
        raise ValueError("selftest: a filled hole passed the overlap check")

    building_with_court = Obstructions([("building", rectangle((1, 1, 9, 9)), [rectangle((3, 3, 7, 7))])])
    if building_with_court.hit(rectangle((4, 4, 5, 5))) or not building_with_court.hit(rectangle((2, 2, 4, 4))):
        raise ValueError("selftest: a building footprint did not preserve its courtyard")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--selftest", action="store_true")
    parser.add_argument("--fixture", type=Path, default=OUTPUT)
    parser.add_argument("--map-dir", type=Path, default=MAP)
    args = parser.parse_args()
    try:
        if args.selftest:
            selftest()
        count, holes, staircase = check(read(args.fixture), read(SAMPLES), args.map_dir)
    except (OSError, KeyError, TypeError, ValueError, IndexError, AttributeError) as exc:
        print(f"check_ground_classes: FAIL {exc}")
        return 1
    print(f"check_ground_classes: OK ({count} polygons, {holes} holes, {staircase:.2%} staircase, "
          "coverage and held-out precision)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
