"""Check closed parking rows, street access, lot surfaces and point edits.

Usage: python3 -I tools/check_lots.py [--osm PATH] [--min-run N]
Pass raw Overpass JSON to verify the committed candidate fixture against its source.
"""
import argparse
import math
from collections import Counter, defaultdict
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bake_lots import (BAY_DEPTH, CAR_MOVE_LIMIT, CANDIDATES, GRID_CLEARANCE, MAP, MIN_RUN, OUTPUT,
                       LotObstacles, apply_lot_edits, apply_rules, axes_differ, bay_outline,
                       bay_pose, bay_runs, bounds, car_fits_bay, car_outline, car_owners, deep_lots, describe,
                       describe_skips, edges, from_osm, grow, hits_index, indexed, lot_neighbours,
                       lot_shapes, lot_surface, nearby,
                       parked_cars, polygon_hits, read, read_obstacles, realign_cars, row_paint, row_start,
                       select, trunk_index)
from bake_sectors import lot_records
from bake_lots import ROOT, has_parked_car, lot_frame
from bake_osm import centroid, inside
from map_shape import Shape


# The city fixture must retain the measured coverage as well as meeting the
# 10% limit. Count original car centres once, even in overlapping outlines.
# 7643 -> 7618 and 257 -> 256 on 23 Dec: the lot behind the Supreme Court (way/1021108488, 25 bays) is sand, not asphalt.
# 7618 -> 7582 and 256 -> 255 on 24 Dec: the POLIN museum's car park (way/256928180, 36 bays) is setts, not asphalt.
# 7582 -> 7567 and 255 -> 254 on 26 Dec: the car park behind Bednarska (Mariensztat, 15 bays) is slabs in a red lattice, not asphalt.
MIN_PAINTED_BAYS = 7567  # map pack 3 LoD2 (7764 was a stale pack); 7721 -> 7697 on 19 Dec: the Plac Bankowy
MIN_PAINTED_LOTS = 254  # remodel (#1643) paints its own car park (way/1408143874, 24 bays), so the lot bake leaves it;
# 7697/258 -> 7643/257 on 22 Dec: tools/mdm_ground.py lays the Plac Konstytucji island (way/5477501, 54
# straight bays) as the real angled rows (ground_skip.json mdm_island).
MAX_CAR_DROPS = 188
REQUIRED_ROWS = {"way/886805976": "Powiśle", "way/1015858141": "Koneser", "way/380885030": "Wójtowska"}


def check_counts(lots, source_cars):
    painted = {lot["id"]: lot for lot in lots if lot["s"] == "asphalt" and lot["r"] and lot["m"]}
    bays = sum(end - first for lot in painted.values() for _, first, end in lot["r"])
    drops = sum(len(lot.get("c", [])) for lot in lots)
    if drops > MAX_CAR_DROPS or drops * 10 > source_cars:
        yield f"dropped {drops} of {source_cars} cars in kept lots (limit {MAX_CAR_DROPS} and 10%)"
    if bays < MIN_PAINTED_BAYS or len(painted) < MIN_PAINTED_LOTS:
        yield f"only {bays} painted bays in {len(painted)} lots (minimum {MIN_PAINTED_BAYS} in {MIN_PAINTED_LOTS})"
    for ident, name in REQUIRED_ROWS.items():
        if ident not in painted:
            yield f"{name} lost its painted rows"
    surfaces = Counter(lot["s"] for lot in lots)
    if surfaces["gravel"] < 7 or surfaces["pavers"] < 13:
        yield "lost gravel or paver lots (minimum 7 gravel and 13 pavers)"
    field = next((lot for lot in lots if lot["id"] == "way/296392910"), None)
    if not field or field["s"] != "gravel":
        yield "way/296392910 lost its gravel surface"


def check_rows(lot, min_run):
    if lot["s"] != "asphalt" and (lot["r"] or lot["m"] or lot.get("frames")):
        return [f"{lot['s']} has a bay grid or paint"], []
    if "frames" not in lot:
        return check_grid(lot, min_run)
    failures = []
    slots = []
    frames = lot["frames"]
    paint = defaultdict(list)
    for line in lot["m"]:
        if len(line) != 5 or type(line[4]) is not int or not 0 <= line[4] < len(frames):
            failures.append("paint has no row frame")
            continue
        paint[line[4]].append(line[:4])
    if len(lot["r"]) != len(frames):
        failures.append("run and frame counts differ")
    for i, (frame, run) in enumerate(zip(frames, lot["r"])):
        if (len(frame) != 5 or type(frame[4]) is not bool
                or not math.isclose(math.hypot(*frame[2:4]), 1, abs_tol=1e-8)):
            failures.append(f"row {i}: invalid unit vector")
            continue
        if len(run) != 3 or run[0] != i:
            failures.append(f"row {i}: invalid run")
            continue
        grid = {"r": [[0, *run[1:]]], "m": paint[i]}
        problems, cols = check_grid(grid, min_run)
        failures.extend(problems)
        slots.extend((col, i) for col, _ in cols)
    return failures, slots


def check_grid(lot, min_run):
    """Compare the paint's unit edges with each run's closed frame and dividers."""
    failures = []
    expected = set()
    ends = defaultdict(lambda: -1)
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


def check_cars(city, lots, lot_index, all_slots, all_bays, access):
    cars = parked_cars(city)
    owners = list(car_owners(cars, lot_index, lot_neighbours(lot_index), [indexed(bays) for bays in all_bays]))
    edits = {}
    for i, lot in enumerate(lots):
        for car_id, *target in [*([j] for j in lot.get("c", [])), *lot.get("cm", [])]:
            if not 0 <= car_id < len(cars) or owners[car_id] != i or car_id in edits:
                yield f"lot {i + 1}: invalid or duplicate parked car edit {car_id}"
                continue
            if lot["s"] != "asphalt" or not access[i][0]:
                yield f"lot {i + 1}: edited a car on an unpainted surface"
            if target and math.dist(target[:2], cars[car_id][:2]) > CAR_MOVE_LIMIT:
                yield f"lot {i + 1}: car {car_id} moved over {CAR_MOVE_LIMIT} m"
            edits[car_id] = target
    occupied = set()
    for car_id, (car, owner) in enumerate(zip(cars, owners)):
        p = edits.get(car_id, car[:3])
        if owner is None or not p:
            continue
        lot = lots[owner]
        if lot["s"] != "asphalt" or not access[owner][0]:
            continue
        slot = next(((owner, col, row) for col, row in all_slots[owner]
                     if car_fits_bay(p, lot, col, row)), None)
        if slot is None:
            yield f"lot {owner + 1}: parked car {car_id} footprint is outside a kept bay"
        elif slot in occupied:
            yield f"lot {owner + 1}: two cars in bay {slot[1:]}"
        else:
            occupied.add(slot)

    # A maximum matching can never leave a reachable, unobstructed space
    # empty beside a dropped car. Check against the final parked footprints.
    if any(not target for target in edits.values()):
        bodies = indexed([car_outline(target) for i, car in enumerate(cars)
                          if (target := edits.get(i, car[:3]))])
        for car_id, target in edits.items():
            if target:
                continue
            owner = owners[car_id]
            for col, row in all_slots[owner]:
                if (owner, col, row) in occupied:
                    continue
                centre, (ux, uz) = bay_pose(lots[owner], col, row)
                if math.dist(centre, cars[car_id][:2]) > CAR_MOVE_LIMIT:
                    continue
                if not hits_index(car_outline((*centre, math.atan2(uz, -ux))), bodies):
                    yield f"lot {owner + 1}: car {car_id} dropped beside a free bay"
                    break


def check_rules(bake, city, obstacles, min_run=MIN_RUN, original_axes=None):
    lots = lot_records(bake)
    corrected = dict(city)
    apply_lot_edits(corrected, bake)
    trunks = trunk_index(corrected)
    lot_index = lot_shapes(lots)
    failures = []
    all_bays = []
    all_slots = []
    access, aisles, _ = obstacles.roads.lot_access(lot_index[0])
    for i, (lot, shape) in enumerate(zip(lots, lot_index[0])):
        row_failures, slots = check_rows(lot, min_run)
        failures.extend(f"lot {i + 1}: {f}" for f in row_failures)
        all_slots.append(slots)
        bays = [bay_outline(lot, col, row) for col, row in slots]
        all_bays.append(bays)
        for (col, row), bay in zip(slots, bays):
            reason = obstacles.bay_conflict(bay, shape, trunks, aisles)
            if reason:
                failures.append(f"lot {i + 1}, bay {col},{row}: too close to {reason}")
        if bays and not access[i][0]:
            failures.append(f"lot {i + 1}: no access edge within 3 m")
        if not bays and lot["s"] == "asphalt" and access[i][0]:
            failures.append(f"lot {i + 1}: accessible asphalt has no painted run")
        if "frames" in lot:
            _, index = indexed(bays)
            for j, bay in enumerate(bays):
                for k in index.meeting(bounds(bay)):
                    if k < j and slots[k][1] != slots[j][1] and polygon_hits(bay, edges(bay), bays[k], edges(bays[k])):
                        failures.append(f"lot {i + 1}: rows intersect")
    failures.extend(check_grids(lots, lot_index, all_bays, original_axes or [lot["u"] for lot in lots]))
    failures.extend(check_cars(city, lots, lot_index, all_slots, all_bays, access))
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
    street = {"p": [-8, -20, -8, 45], "w": 8, "k": "residential"}
    drive = {"p": [-8, 16, 6, 16], "w": 3, "k": "service"}
    access_city = {"roads": [street, drive]}
    empty = LotObstacles(access_city, [], [])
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
        assert "barrier" in check_rules([lot], {}, LotObstacles(dict(access_city, lines=[barrier]), [], []))[0][0]
    removed = dict(near_fence, ty="removed")
    assert not check_rules([lot], {}, LotObstacles(dict(access_city, lines=[removed]), [], []))[0]
    blocked_bay = LotObstacles(dict(access_city, roads=[street, dict(drive, p=[-8, 16, 35, 16])],
                                    lines=[dict(near_fence, p=[15, 4, 15, 11])]), [], [])
    split, _, _ = apply_rules([lot], {"parked": []}, blocked_bay)
    assert len(split["lots"][0]["r"]) == 2
    assert not check_rules(split, {}, blocked_bay)[0]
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
        assert "bay grid" in check_rules([dict(lot, s=surface)], {}, empty)[0][0]

    unmoved = [10, 6, 12, 3, 4, 0]
    blocked = [20, 6, 12, 3, 4, 0]
    neighbour = [20, -1, 12, 3, 4, 0]
    on_island = [15, 8, 12, 3, 4, 0]
    city = {"trees3d": unmoved + blocked + neighbour + on_island, "trees3d_crown": [75, 80, 85, 90],
            "parked": [4, 7.5, 0, 0, 8, 7.5, 0, 0],
            "lines": [dict(near_fence, p=[3.9, 6, 3.9, 9])],
            "islands": [{"p": [14, 7, 16, 7, 16, 9, 14, 9]}]}
    obstacles = LotObstacles({**access_city, **city}, [], [])
    assert sum("more than 2 m" in f for f in check_rules([lot], city, obstacles)[0]) == 2
    bake, _, trees = apply_rules([dict(lot, s="gravel")], city, obstacles)
    assert trees["lot"] == {"moved": 1, "dropped": 1}
    assert not bake["lots"][0]["m"]
    failures, corrected = check_rules(bake, city, obstacles)
    assert not failures
    assert corrected["trees3d"] == [10, 1.2, *unmoved[2:], *neighbour, *on_island]
    assert corrected["trees3d_crown"] == [75, 85, 90]
    assert corrected["parked"] == city["parked"]
    assert city["trees3d"][:2] == [10, 6]

    city = {"trees3d": unmoved + [1.6, 7.5, 12, 3, 4, 0],
            "parked": [10, 1.2, 0, 0, 2.35, 7.5, 0, 0]}
    bake, _, trees = apply_rules([lot], city, empty)
    assert trees["lot"] == {"dropped": 1}  # The car at the nearest inset prevents the move.
    assert not check_rules(bake, city, empty)[0]

    large = dict(lot, p=[0, -1, 40, -1, 40, 24, 0, 24])
    small = with_runs(dict(lot, p=[30, 6, 59, 6, 59, 40, 30, 40],
                           u=[0, 1], o=[45, 6]), [[1, 1, 5]])
    east = dict(street, p=[67, -20, 67, 45])
    east_drive = dict(drive, p=[67, 35, 55, 35])
    empty = LotObstacles({"roads": [street, drive, east, east_drive]}, [], [])
    crossed = with_runs(large, [[1, 10, 15]])
    assert any("spills" in f for f in check_rules([crossed, small], {}, empty)[0])
    parallel = with_runs(dict(small, o=[30, 4], u=[1, 0]), [[1, 1, 5]])
    assert any("grid crosses" in f for f in check_rules([crossed, parallel], {}, empty)[0])
    clean, _, _ = apply_rules([large, small], {"parked": []}, empty)
    assert not check_rules(clean, {}, empty, original_axes=[large["u"], small["u"]])[0]
    clean = clean["lots"]
    assert clean[1]["r"]
    nearby_lot = with_runs(dict(small, p=[40.75, 6, 62, 6, 62, 40, 40.75, 40],
                                o=[52.75, 6]), [[1, 1, 5]])
    large = with_runs(dict(large, o=[1.9, 0]), [[1, 11, 15]])
    assert not check_rules([large, nearby_lot], {}, empty)[0]
    close = dict(nearby_lot, o=[52.15, 6])
    assert any("too close to lot" in f for f in check_rules([large, close], {}, empty)[0])
    moved, _, _ = apply_rules([large, nearby_lot], {"parked": [43.8, 14.75, 1.57, 2]}, empty)
    failures, corrected = check_rules(moved, {"parked": [43.8, 14.75, 1.57, 2]}, empty)
    moved = moved["lots"]
    assert moved[1]["cm"][0][0] == 0
    assert not failures and corrected["parked"] == moved[1]["cm"][0][1:] + [2]

    # This crossed a valid closed row in the old check. It is neither an OSM path
    # nor a lot edge, so checking only their clearance let it pass.
    traced = {"p": [[8, 4], [8, 11]], "w": 2}
    assert any("traced walk" in f for f in check_rules(
        [lot], {}, LotObstacles(access_city, [], [], [traced]))[0])
    apron = {"p": [8, 2], "dir": [0, 2], "w": 4}
    assert any("entry" in f for f in check_rules(
        [lot], {}, LotObstacles(access_city, [], [], entries=[apron]))[0])
    through = dict(street, p=[8, -8, 8, 25], w=2.5)
    assert any("road" in f for f in check_rules(
        [lot], {}, LotObstacles({"roads": [through]}, [], []))[0])
    between = dict(drive, p=[-8, 16, -2, 16])
    inside_drive = dict(drive, p=[-2, 16, 26, 16])
    source = {"roads": [street, between, inside_drive], "parked": []}
    blocks = LotObstacles(source, [], [])
    assert not check_rules([lot], source, blocks)[0]  # Two separately baked road segments.
    # Local access needs a ground-level edge, even on a disconnected service way.
    assert not check_rules([lot], {}, LotObstacles({"roads": [inside_drive]}, [], []))[0]
    for kind in ("service", "residential"):
        road = dict(drive, k=kind, p=[-4.5, 10, -4.5, 26])
        access = LotObstacles({"roads": [road]}, [], [])
        baked, _, _ = apply_rules([lot], {}, access)
        assert baked["lots"][0]["r"] and not check_rules(baked, {}, access)[0]
        for invalid in (dict(road, dk=0), dict(road, bridge=True), dict(road, c=0.01)):
            isolated = LotObstacles({"roads": [invalid]}, [], [])
            assert any("no access edge" in f for f in check_rules([lot], {}, isolated)[0])
            source_car = {"parked": [4, 7, 0, 1]}
            no_access, _, _ = apply_rules([lot], source_car, isolated)
            assert not no_access["lots"][0]["r"] and not no_access["lots"][0].get("c")
            assert check_rules(no_access, source_car, isolated)[1]["parked"] == source_car["parked"]
    fence = dict(near_fence, p=[-3.5, 8, -3.5, 24])
    gate = dict(fence, g=[[5, 6, 0]])
    assert LotObstacles(dict(source, lines=[fence]), [], []).roads.blocked(((-4, 16), (0, 16)))
    assert not LotObstacles(dict(source, lines=[gate]), [], []).roads.blocked(((-4, 16), (0, 16)))
    narrow_drive = dict(drive, p=[-8, 13.4, 25, 13.4], w=2)
    assert any("aisle" in f for f in check_rules(
        [lot], {}, LotObstacles({"roads": [street, narrow_drive]}, [], []))[0])
    swept = with_runs(dict(lot, o=[0, 7]), [[1, 1, 5]])
    assert any("aisle" in f for f in check_rules([swept], source, blocks)[0])
    taper = dict(inside_drive, cv=[0, -4], wv=[3, 8])
    assert any("aisle" in f for f in check_rules(
        [lot], {}, LotObstacles({"roads": [street, between, taper]}, [], []))[0])

    bay_car = [3.75, 7.5, 0, 0]
    assert not check_rules([lot], dict(source, parked=bay_car), blocks)[0]
    for parked in ([3.75, 7.5, 1.57, 0], [10, 12, 0, 0]):
        assert any("footprint" in f for f in check_rules([lot], dict(source, parked=parked), blocks)[0])
    assert any("two cars" in f for f in check_rules(
        [lot], dict(source, parked=bay_car + bay_car), blocks)[0])
    straddled = dict(lot, p=[0, 4.4, 30, 4.4, 30, 20, 0, 20])
    assert any("footprint" in f for f in check_rules(
        [straddled], dict(source, parked=[3.75, 4.2, 0, 0]), blocks)[0])
    parked = [*bay_car, 6.25, 9, 1.57, 2, 26, 17, 0, 3]
    baked, _, _ = apply_rules([lot], dict(source, parked=parked), blocks)
    assert not baked["lots"][0].get("c") and 2 in {m[0] for m in baked["lots"][0]["cm"]}
    assert not check_rules(baked, dict(source, parked=parked), blocks)[0]
    assert any("free bay" in f for f in check_rules(
        [dict(lot, c=[0])], dict(source, parked=[5, 14, 0, 1]), blocks)[0])
    far = dict(lot, cm=[[0, 11.9, 7.5, 0]])
    assert any("moved over" in f for f in check_rules([far], dict(source, parked=bay_car), blocks)[0])

    # A transverse lot frame must not turn rows across a mapped aisle.
    for width, parallel in ((25, False), (14, True)):
        edge = dict(lot, p=[0, 0, 50, 0, 50, width, 0, width], u=[0, 1])
        road = dict(drive, p=[-6, width / 2, 56, width / 2])
        car = [18, width / 2, 0, 1]
        city = {"roads": [road], "parked": car}
        obstacles = LotObstacles(city, [], [])
        result, counts, _ = apply_rules([edge], city, obstacles)
        assert not check_rules(result, city, obstacles)[0]
        row_lot = result["lots"][0]
        assert counts["alongside"] == len(row_lot["r"]) == 2
        assert all(frame[2:] == [1, 0, parallel] for frame in row_lot["frames"])
        assert row_lot["frames"][0][1] < width / 2 < row_lot["frames"][1][1]
        nearest = min(math.dist(car[:2], bay_pose(row_lot, col, row)[0])
                      for row, first, end in row_lot["r"] for col in range(first, end))
        assert math.isclose(math.dist(car[:2], row_lot["cm"][0][1:3]), nearest)
        for surface in ("gravel", "pavers"):
            unpainted, _, _ = apply_rules([dict(edge, s=surface)], city, obstacles)
            assert unpainted["lots"][0]["s"] == surface
            assert check_rules(unpainted, city, obstacles) == ([], city)

    # Allow an off-centre fit within the spare 40 cm at the end of a bay.
    single = {(1, 1): bay_outline(lot, 1, 1)}
    car = (3.75, 15.8, 0, 2)
    match, = realign_cars(lot, single, [0], [car], indexed([]), indexed([]))
    assert math.dist(match[1:3], car[:2]) <= CAR_MOVE_LIMIT and car_fits_bay(match[1:], lot, 1, 1)
    assert not realign_cars(lot, single, [0], [(3.75, 16, 0, 2)], indexed([]), indexed([]))

    tiny = dict(lot, p=[0, 0, 9.6, 0, 9.6, 8.1, 0, 8.1])
    tiny_city = {"roads": [dict(street, p=[-6, -5, -6, 10])], "parked": bay_car}
    tiny_obstacles = LotObstacles(tiny_city, [], [])
    skipped, counts, _ = apply_rules([tiny], tiny_city, tiny_obstacles)
    assert not skipped["lots"] and counts["no run"] == 1
    assert check_rules(skipped, tiny_city, tiny_obstacles) == ([], tiny_city)
    unpainted = dict(tiny, r=[], m=[])
    assert any("accessible asphalt" in f for f in check_rules([unpainted], tiny_city, tiny_obstacles)[0])
    failures = list(check_counts([dict(lot, id="test", c=[0])], 9))
    assert any("dropped" in f for f in failures) and any("painted bays" in f for f in failures)
    assert all(any(name in f for f in failures) for name in REQUIRED_ROWS.values())
    assert any("gravel surface" in f for f in failures)
    too_many = dict(lot, id="test", c=list(range(MAX_CAR_DROPS + 1)))
    assert any("dropped" in f for f in check_counts([too_many], 10000))

    overlap_lot = ["test", [15, 10], lot]
    cross = dict(through, w=8)
    assert select([overlap_lot], {"areas": [], "roads": [dict(cross, k="service")]})[0]
    assert select([overlap_lot], {"areas": [], "roads": [cross]})[1] == {"through roads": 1}
    for kind in ("service", "residential"):
        roads = [dict(cross, k=kind, w=3)]
        baked, _, _ = apply_rules([lot], {"parked": []}, LotObstacles({"roads": roads}, [], []))
        assert bool(baked["lots"][0].get("q")) == (kind == "residential")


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

    shapes, index = lot_shapes(lots)
    source_cars = sum(any(shapes[i].contains(car[:2]) for i in index.meeting(bounds([car[:2]])))
                      for car in parked_cars(city))
    failures.extend(check_counts(lots, source_cars))
    dry = dry_lots(lots)
    if len(dry) > len(lots) // 20:
        failures.append(f"{len(dry)} of {len(lots)} lots are dry in water.bin (first {dry[0]}): re-run tools/bake_water.py")
    print(f"check_lots counts: {len(lots)} kept of {len(candidates)} candidates, "
          f"{sum(bool(lot['r']) for lot in lots)} with bays and street access, "
          f"{len(parked_cars(city)) - len(parked_cars(corrected))} of {source_cars} cars dropped")
    print(f"check_lots rows: {bays['runs']} closed runs ({bays['alongside']} alongside service ways), "
          f"{bays['kept']} painted bays ({bays['parallel']} parallel spaces)")
    print(f"check_lots edits: {sum(len(lot.get('cm', [])) for lot in lots)} cars moved, "
          f"{trees['lot']['moved']} lot trees moved and {trees['lot']['dropped']} dropped")
    print(f"check_lots skipped: {describe_skips(skips)}, no whole run {bays['no run']}")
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
