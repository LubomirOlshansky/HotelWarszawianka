#!/usr/bin/env python3
"""Nowy Świat, Foksal and Chmielna from the gridded overheads and street photographs.

    python3 -I tools/nowy_swiat_ground.py [MAP.json] [--dry | --check]

Parts live in nowy_swiat_ground.json. Trees use x, z, top, radius; cars use x, z,
yaw (Godot radians). Named groups follow the courtyards and street faces in the
reference pack. Coordinates are in world metres.
"""
import argparse
import json
import math
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
MAP = HERE.parent / "game" / "map" / "centrum.json"
STAMP = "nowy_swiat_ground"
TAG = "ns_ground"
TREES_KEY = "nowy_swiat_trees"
CARS_KEY = "nowy_swiat_cars"
DATA = json.loads(Path(__file__).with_suffix(".json").read_text(encoding="utf-8"))
CROWN_CLEAR = 1.2
CROSS_CLEAR = 2.4
TREE_MATCH = 2.8


def rows(flat, width):
    return [flat[i:i + width] for i in range(0, len(flat), width)]


def entries(part, kind):
    return [row for group in part.get(kind, {}).values() for row in group]


def _starts(row, at, kind):
    return kind in (row.get("name"), row.get("k")) and math.dist(row["p"][:2], at) < 0.6


def _parts(out):
    active = []
    for part in DATA["parts"]:
        key, kind, at = part["probe"]
        # A surface may already have its authored kind on a finished or partial bake.
        kinds = {kind, *(patch.get("k", kind) for pos, old, patch in part.get("tune", {}).get(key, [])
                         if pos == at and kind == old)}
        if any(_starts(row, at, k) for row in out.get(key, []) for k in kinds):
            active.append(part)
    return active


def _tree_rows(parts):
    return [[x, z, h, radius, round(h * 0.34, 2), 0]
            for part in parts for x, z, h, radius in entries(part, "trees")]


def _car_rows(parts):
    return [[x, z, yaw, (i * 7 + i // 5) % 10]
            for part in parts for i, (x, z, yaw) in enumerate(entries(part, "cars"))]


def _clearings(parts):
    from object_audit import pts

    return [pts(p) for part in parts for p in entries(part, "clear_trees")]


def _cleared(spot, parts, clearings):
    from object_audit import inside

    kept = [p for part in parts for p in part.get("keep_trees", [])]
    return not any(math.dist(spot, p) < 0.6 for p in kept) and any(inside(spot, p) for p in clearings)


def _plant(out, parts):
    existing = rows(out["trees3d"], 6)
    crowns = out["trees3d_crown"]
    if len(existing) != len(crowns):
        raise ValueError(f"{STAMP}: trees and crown scales are out of step")
    mine = _tree_rows(parts)
    previous = {tuple(p) for p in out.get(TREES_KEY, [])}
    clearings = _clearings(parts)
    slots = [i for i, row in enumerate(existing)
             if tuple(row[:2]) in previous or _cleared(row[:2], parts, clearings)
             or any(math.dist(row[:2], tree[:2]) <= TREE_MATCH for tree in mine)]
    # Reuse the closest scanned positions first, then move the false street trees into the
    # remaining surveyed yards. Other trees keep their indices for lots.json and the sectors.
    free = set(slots)
    todo = []
    for tree in mine:
        i = min(free, key=lambda j: (math.dist(existing[j][:2], tree[:2]), j), default=-1)
        if i >= 0 and math.dist(existing[i][:2], tree[:2]) <= TREE_MATCH:
            existing[i], crowns[i] = tree, 100
            free.remove(i)
        else:
            todo.append(tree)
    if len(free) > len(todo):
        raise ValueError(f"{STAMP}: too few yard positions to reuse the cleared tree slots")
    for i, tree in zip(sorted(free), todo):
        existing[i], crowns[i] = tree, 100
    rest = todo[len(free):]
    # DESKA and Krasińskich append their rows when they reapply. Keep those tail slots together.
    appenders = {tuple(p) for key in ("deska_trees", "krasinskich_trees") for p in out.get(key, [])}
    tail = len(existing)
    while tail and tuple(existing[tail - 1][:2]) in appenders:
        tail -= 1
    existing[tail:tail] = rest
    crowns[tail:tail] = [100] * len(rest)
    out["trees3d"] = [v for row in existing for v in row]
    out[TREES_KEY] = [r[:2] for r in mine]
    return len(mine), len(rest)


def _park(out, parts):
    from bake_osm import point_in_poly
    from varso_lot import LOTS

    mine = _car_rows(parts)
    old = {tuple(p) for p in out.get(CARS_KEY, [])}
    parked = rows(out["parked"], 4)
    positions = {tuple(row[:2]): i for i, row in enumerate(parked)}
    if old == {tuple(row[:2]) for row in mine} and old <= positions.keys():
        for row in mine:
            parked[positions[tuple(row[:2])]] = row
    else:
        parked = [row for row in parked if tuple(row[:2]) not in old]
        at = len(parked)
        while at and any(point_in_poly(*parked[at - 1][:2], poly) for poly in LOTS.values()):
            at -= 1
        parked[at:at] = mine
    out["parked"] = [v for row in parked for v in row]
    # Authored bays bypass the district's decorative parking thinning in the city builder.
    authored = [p for p in rows(out.get("parked_authored", []), 2) if tuple(p) not in old]
    out["parked_authored"] = [v for p in authored + [r[:2] for r in mine] for v in p]
    out[CARS_KEY] = [r[:2] for r in mine]
    return len(mine)


def _authored(parts):
    return {
        "surfaces": [{"k": kind, "tone": tone, "p": p, "src": TAG}
                     for part in parts for kind, tone, p in entries(part, "surfaces")],
        "lines": [{"k": kind, "ty": style, "tc": "context", "sc": "S", "hs": height, "p": p, "src": TAG}
                  for part in parts for kind, style, height, p in entries(part, "barriers")],
        "markings": [{"k": "road_joint", "p": p, "w": width, "src": TAG}
                     for part in parts for width, p in entries(part, "joints")],
    }


def _patches(out, parts):
    for part in parts:
        for key, specs in part.get("tune", {}).items():
            for at, kind, patch in specs:
                matched = [row for row in out.get(key, [])
                           if _starts(row, at, kind) or _starts(row, at, patch.get("k", kind))]
                for row in matched:
                    yield row, patch


def _reconcile(items, authored, before=None):
    """Keep downstream metadata such as barrier audit and gate cuts on unchanged geometry."""
    old = [r for r in items if r.get("src") == TAG]
    if len(old) == len(authored) and all(all(a.get(k) == v for k, v in b.items()) for a, b in zip(old, authored)):
        return
    at = next((i for i, row in enumerate(items) if row.get("src") == TAG or row.get("k") == before), len(items))
    items[:] = [r for r in items if r.get("src") != TAG]
    items[at:at] = authored


def apply(out):
    parts = _parts(out)
    if not parts:
        return f"{STAMP}: the place is not in this map, nothing done"
    if out.get(STAMP) == DATA["version"] and check(out) is None:
        return f"{STAMP}: already in place"
    trees, added = _plant(out, parts)
    cars = _park(out, parts)
    for row, patch in _patches(out, parts):
        row.update(patch)
    authored = _authored(parts)
    for key, new in authored.items():
        # road_layers regenerates tracks at the very end of the markings list.
        _reconcile(out.setdefault(key, []), new, before="track" if key == "markings" else None)
    from road_layers import tone_wear
    tone_wear(out)
    out[STAMP] = DATA["version"]
    return (f"{STAMP}: {trees} trees ({added} new rows), {cars} parked cars, "
            f"{len(authored['surfaces'])} ground surfaces, {len(authored['lines'])} barrier runs, "
            f"{len(authored['markings'])} asphalt joints")


def lane_clearance(lanes, point, search):
    """Distance to the nearest lane corridor, including its ends."""
    x, z = point
    # The lane grid pads by four metres. Query the neighbouring cells too for a wide crown.
    candidates = {i for dx in (-search, 0, search) for dz in (-search, 0, search)
                  for i in lanes.near(x + dx, z + dz)}
    gap = math.inf
    for i in candidates:
        ax, az, bx, bz, low, high, _ = lanes.segs[i]
        dx, dz = bx - ax, bz - az
        length = math.hypot(dx, dz)
        along = ((x - ax) * dx + (z - az) * dz) / length
        side = ((z - az) * dx - (x - ax) * dz) / length
        gap = min(gap, math.hypot(max(0, -along, along - length), max(0, low - side, side - high)))
    return gap


def check(out):
    from bake_lots import TreePaths
    from object_audit import World, crosses, pts, seg_d
    import parked_thin as parking

    parts = _parts(out)
    if not parts:
        return None
    if out.get(STAMP) != DATA["version"]:
        return "the map lacks the pass (stamp)"
    for row, patch in _patches(out, parts):
        if any(row.get(k) != v for k, v in patch.items()):
            return f"ground finish missing at {row['p'][:2]}"
    for key, expected in _authored(parts).items():
        actual = [r for r in out[key] if r.get("src") == TAG]
        if len(actual) != len(expected) or any(any(a.get(k) != v for k, v in b.items())
                                               for a, b in zip(actual, expected)):
            return f"{key} differ from the surveyed rows"

    x0, z0, x1, z1 = DATA["box"]

    def local(row):
        return x0 - 8 <= row[0] <= x1 + 8 and z0 - 8 <= row[1] <= z1 + 8

    if len(out["trees3d"]) != 6 * len(out["trees3d_crown"]):
        return "trees and crown scales are out of step"
    local_trees = [(t, c) for t, c in zip(rows(out["trees3d"], 6), out["trees3d_crown"])
                   if local(t)]
    tree_at = {tuple(t[:2]): (t, c) for t, c in local_trees}
    clearings = _clearings(parts)
    for t, _ in local_trees:
        if _cleared(t[:2], parts, clearings):
            return f"a tree still stands on the clear pavement at {t[:2]}"
    world = World(out)
    lanes = parking.Lanes(out)
    walks = TreePaths(out, [])
    for tree in _tree_rows(parts):
        p = tuple(tree[:2])
        if tree_at.get(p) != (tree, 100):
            return f"tree or crown missing at {p}"
        if world.in_building(p) or walks.offender(p) is not None:
            return f"a tree stands in a building or within walk clearance at {p}"
        reach = tree[3] + CROWN_CLEAR
        if lane_clearance(lanes, p, reach) < reach:
            return f"a crown is within {CROWN_CLEAR} m of a lane at {p}"

    cars = [r for r in rows(out["parked"], 4) if local(r)]
    authored_bays = {tuple(p) for p in rows(out.get("parked_authored", []), 2)}
    for row in _car_rows(parts):
        car = row[:3]
        if row not in cars:
            return f"parked car missing at {car[:2]}"
        if tuple(car[:2]) not in authored_bays:
            return f"authored parking bay missing at {car[:2]}"
        gap = min((g[0] for g in parking.lane_gaps(lanes, car)), default=math.inf)
        if gap <= 0 or (gap < parking.JUNCTION_EDGE and lanes.near_junction(*car[:2], parking.JUNCTION_R)):
            return f"a car reaches into a lane at {car[:2]}"
        if any(world.in_building(p) or world.on_line(world.zebras, p, pad=-0.15)
               for p in parking.box_points(*car)):
            return f"a car stands in a building or a crossing at {car[:2]}"
        if any(math.dist(car[:2], other[:2]) < 5 and parking.boxes_meet(car, other[:3])
               for other in cars if other != row):
            return f"parked cars overlap at {car[:2]}"
        if any(parking.in_box(tree[:2], car) for tree, _ in local_trees):
            return f"a car stands around a trunk at {car[:2]}"

    for line in out["lines"]:
        if line.get("src") != TAG:
            continue
        points = pts(line["p"])
        for a, b in zip(points, points[1:]):
            steps = max(1, math.ceil(math.dist(a, b)))
            for i in range(steps + 1):
                p = tuple(x + (y - x) * i / steps for x, y in zip(a, b))
                if lane_clearance(lanes, p, 0.45) < 0.45:
                    return f"a yard barrier reaches a lane at {p}"
    for mark in out["markings"]:
        if mark.get("src") != TAG:
            continue
        a, b = pts(mark["p"])
        for line, _ in world.zebras.near_seg(a, b):
            if any(seg_d(p, a, b)[0] < CROSS_CLEAR for p in line) or any(
                    crosses(a, b, u, v) or min(seg_d(a, u, v)[0], seg_d(b, u, v)[0]) < CROSS_CLEAR
                    for u, v in zip(line, line[1:])):
                return f"an asphalt joint reaches a crossing at {a}"
    return None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("map", type=Path, nargs="?", default=MAP)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--dry", action="store_true")
    mode.add_argument("--check", action="store_true")
    args = parser.parse_args(argv)
    with args.map.open(encoding="utf-8") as f:
        out = json.load(f)
    if args.check:
        problem = check(out)
        print(f"{STAMP}: {problem or 'OK'}")
        return int(bool(problem))
    report = apply(out)
    print(report)
    if not args.dry and report not in (f"{STAMP}: already in place",
                                       f"{STAMP}: the place is not in this map, nothing done"):
        with args.map.open("w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, str(HERE))
    sys.exit(main())
