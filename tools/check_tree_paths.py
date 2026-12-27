"""Check effective trunks against drawn walks and kerbside tree pits.

Usage: python3 -I tools/check_tree_paths.py [--selftest]
"""
import argparse
from collections import Counter
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_lots import (GROUND_POC, MAP, OUTPUT, PATH_CLEARANCE, POSITION_EPSILON,
                       SIDEWALK_TREE_INSET, SIDEWALK_TREE_SPACING, TREE_PIT_HALF,
                       LotObstacles, Sidewalks, TreePaths, apply_lot_edits, apply_rules,
                       footprint, point_in_poly, read)


def check(city, bake, walks):
    effective = dict(city)
    apply_lot_edits(effective, bake)
    paths = TreePaths(effective, walks)
    sidewalks = Sidewalks(effective)
    records = bake.get("tree_pits", []) if isinstance(bake, dict) else []
    pits = {(x, z): angle for x, z, angle in records}
    checked_pits = []
    flat = effective.get("trees3d", [])
    trunks = {tuple(flat[i:i + 2]) for i in range(0, len(flat), 6)}
    failures = Counter()
    examples = {}

    def fail(kind, p):
        failures[kind] += 1
        examples.setdefault(kind, list(p))

    for i in range(0, len(flat), 6):
        p = tuple(flat[i:i + 2])
        path = paths.offender(p)
        if path is not None:
            fail(f"{path.kind} ribbon clearance violations", p)
        if p not in pits and sidewalks.hit(p) is not None:
            fail("sidewalk trunks without a kerbside pit", p)

    if len(records) != len(pits):
        fail("duplicate tree pit centres", next(iter(pits)))
    for p, angle in pits.items():
        axis = math.cos(angle), math.sin(angle)
        matches = []
        for lateral, run, _, kerb, _, paving in sidewalks.matches(p):
            segment = sidewalks.kerbs[kerb][2]
            if (abs(lateral - SIDEWALK_TREE_INSET) <= POSITION_EPSILON
                    and math.dist(axis, segment.axis) <= POSITION_EPSILON
                    and all(point_in_poly(*corner, sidewalks.paving[paving])
                            for corner in footprint(p, axis, TREE_PIT_HALF, TREE_PIT_HALF))):
                matches.append(run)
        if not matches or p not in trunks:
            fail("tree pits without a trunk and valid kerb offset", p)
            continue
        if any(math.dist(p, prev) < SIDEWALK_TREE_SPACING - POSITION_EPSILON
               and (run in matches or sum(a * b for a, b in zip(axis, prev_axis)) > 0)
               for prev, prev_axis, run in checked_pits):
            fail("kerbside trunks spaced under 4 m", p)
        checked_pits.append((p, axis, matches[0]))

    return len(flat) // 6, [f"{count} {kind}, first at {examples[kind]}"
                            for kind, count in failures.items()]


def selftest():
    foot = {"p": [0, 0, 20, 0], "w": 2, "k": "foot"}
    tree = [5, 1.9, 12, 3, 4, 0]  # The trunk is 0.9 m beyond the drawn edge.
    offset = 1 + PATH_CLEARANCE
    city = {"paths": [foot], "trees3d": tree, "parked": []}
    assert check(city, [], [])[1] == ["1 foot ribbon clearance violations, first at [5, 1.9]"]
    assert check(dict(city, trees3d=[-1.1, 1.2, *tree[2:]]), [], [])[1]  # Square cap.
    assert not check(dict(city, trees3d=[5, offset, *tree[2:]]), [], [])[1]

    def bake_case(source, walks=(), lots=()):
        bake, _, counts = apply_rules(lots, source, LotObstacles(source, [], [], walks))
        assert not check(source, bake, walks)[1]
        return bake, counts

    bake, counts = bake_case(city)
    assert bake["tree_edits"] == [[0, 5, offset]] and counts["foot"] == {"moved": 1}
    assert not check(city, [{"t": [[0, 5, offset]]}], [])[1]

    crossing = {"p": [5, 4.5, 5, 6], "w": 0.6, "k": "cyclecross"}
    building = {"p": [4, 2.05, 6, 2.05, 6, 2.3, 4, 2.3]}
    walk = {"p": [[5, 3.65], [5, 5]], "w": 1}
    road = {"p": [0, 0, 20, 0], "c": 2.2, "w": 1}
    for source, walks in ((dict(city, buildings=[building]), []),
                          (dict(city, paths=[foot, crossing]), []),
                          (city, [walk]), (dict(city, roads=[road]), [])):
        bake, _ = bake_case(source, walks)
        assert bake["tree_edits"] == [[0, 5, -offset]]

    survivor = [6, 1.5, *tree[2:]]
    spacing_case = dict(city, trees3d=tree + survivor)
    bake, _ = bake_case(spacing_case)
    assert bake["tree_edits"] == [[0, 5, offset], [1, 6, -offset]]
    bake, _ = bake_case(dict(city, trees3d=tree + [5, 3.5, *tree[2:]]))
    assert bake["tree_edits"] == [[0, 5, -offset]]

    lot = {"p": [-2, 1.4, 26, 1.4, 26, 7.9, -2, 7.9], "o": [0, 2.05], "u": [1, 0], "s": "asphalt"}
    street = {"p": [33, 0, 33, 20], "w": 6, "k": "residential"}
    drive = {"p": [33, 5, 25, 5], "w": 3, "k": "service"}
    bake, _ = bake_case(dict(city, roads=[street, drive]), lots=[lot])
    assert bake["lots"][0]["r"]
    assert bake["tree_edits"] == [[0, 5, -offset]]

    other = [12, 5, *tree[2:]]
    blocked = dict(city, trees3d=tree + other, trees3d_crown=[75, 80], trees3d_kind=[1, 2],
                   paths=[dict(foot, k="zebra"), foot],
                   buildings=[dict(building, p=[4, 2.85, 6, 2.85, 6, 3.2, 4, 3.2])],
                   roads=[dict(road, c=-3)])
    bake, counts = bake_case(blocked)
    assert bake["tree_edits"] == [[0]] and counts["zebra"] == {"dropped": 1}
    apply_lot_edits(blocked, bake)
    assert blocked["trees3d"] == other and blocked["trees3d_crown"] == [80] and blocked["trees3d_kind"] == [2]

    for kind in ("cycle", "cyclecross", "zebra"):
        _, counts = bake_case(dict(city, paths=[dict(foot, k=kind)]))
        assert counts[kind] == {"moved": 1}
    cross_city = dict(city, paths=[dict(foot, k="cyclecross", w=1.5)])
    assert check(dict(cross_city, trees3d=[5, 2.4, *tree[2:]]), [], [])[1]
    assert not check(dict(cross_city, trees3d=[5, 2.5, *tree[2:]]), [], [])[1]
    _, counts = bake_case(dict(city, paths=[]), [{"p": [[0, 0], [20, 0]], "w": 2}])
    assert counts["traced walk"] == {"moved": 1}
    wide = dict(city, paths=[dict(foot, w=2.2)])
    bake, counts = bake_case(wide, [{"p": [[0, 0], [20, 0]], "w": 2}])
    assert bake["tree_edits"] == [[0, 5, 2.3]] and counts["traced walk"] == {"moved": 1}

    paving = {"p": [0, 0, 20, 0, 20, 4, 0, 4], "k": "paving"}
    kerb = {"p": [0, 0, 10, 0, 20, 0]}
    sidewalk = {"paths": [], "parked": [], "surfaces": [paving], "kerbs": [kerb],
                "roads": [dict(road, c=-2, w=4)]}
    sidewalk["trees3d"] = [12, 3, *tree[2:], 6, 3, *tree[2:], 9, 3, *tree[2:],
                           16, 3, *tree[2:], 18, 4.5, *tree[2:]]
    assert "sidewalk trunks without a kerbside pit" in check(sidewalk, [], [])[1][0]
    bake, counts = bake_case(sidewalk)
    assert bake["tree_edits"] == [[0, 12, 0.9], [1, 6, 0.9], [2], [3, 16, 0.9]]
    assert bake["tree_pits"] == [[6, 0.9, 0], [12, 0.9, 0], [16, 0.9, 0]]
    assert counts["sidewalk"] == {"moved": 3, "dropped": 1}
    assert check(sidewalk, dict(bake, tree_pits=[]), [])[1]
    assert check(sidewalk, dict(bake, tree_pits=[[6, 1.1, 0], *bake["tree_pits"][1:]]), [])[1]
    # A hand-set row on a square stays off the kerb, but not one that stands by it.
    square = dict(sidewalk, trees3d=[12, 3, *tree[2:], 6, 1.5, *tree[2:]], mdm_square_trees=[[12, 3], [6, 1.5]])
    bake, _ = bake_case(square)
    assert bake["tree_edits"] == [[1, 6, 0.9]] and bake["tree_pits"] == [[6, 0.9, 0]]
    raised = dict(sidewalk, kerbs=[dict(kerb, dk=0)])
    _, counts = bake_case(raised)
    assert "sidewalk" not in counts
    narrow = dict(sidewalk, surfaces=[dict(paving, p=[0, 0, 20, 0, 20, 0.8, 0, 0.8])],
                  trees3d=[6, 0.5, *tree[2:]])
    bake, counts = bake_case(narrow)
    assert bake["tree_edits"] == [[0]] and counts["sidewalk"] == {"dropped": 1}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--selftest", action="store_true", help="run only the geometry selftests")
    args = parser.parse_args()
    try:
        selftest()
        if args.selftest:
            print("check_tree_paths: OK (selftest)")
            return 0
        walks = read(GROUND_POC).get("walks", []) if GROUND_POC.exists() else []
        count, failures = check(read(MAP / "centrum.json"), read(OUTPUT), walks)
    except (OSError, ValueError, AssertionError) as error:
        failures = [str(error) or "tree path geometry selftest failed"]
    if failures:
        for failure in failures:
            print(f"check_tree_paths: FAIL {failure}")
        return 1
    print(f"check_tree_paths counts: {count:,} effective trunks, 0 walk clearance or kerbside pit violations")
    print("check_tree_paths: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
