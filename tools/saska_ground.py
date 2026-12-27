#!/usr/bin/env python3
"""The ground of Saska Kępa round Francuska, from Rondo Waszyngtona to Plac Przymierza (F, 2026-12-26: a
square is finished with its yards, roads and small things, not only its houses).

    python3 -I tools/saska_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/saska_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (Google 3D Tiles from above, Mapillary of May and November 2026; local refs only): every house
stands in its own garden, the streets between them are lined with parked cars on both sides, and a few
yards are paved. OpenStreetMap has the houses, fences and trees but not the gardens, so the baked ground
between the fences was bare grey, and the district had twelve parked cars.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for a
baked map), from tools/saska_ground.json; every item is tagged TAG so a second run first takes out its own:
- GARDENS: a plot of lawn round each house in one of six greens, and a few paved yards. The plots stop at
  the pavements, drives, walks and tracks, and run on under the house, which hides that part;
- PLAYGROUND: OpenStreetMap's playground south of the red-roofed house (x 2048 to 2116, z -185 to -155) covers a
  whole garden of big trees; it becomes lawn, with a small play corner left in it;
- TREES: garden trees and low bushes on those lawns. The scan (GUGiK LoD1) has the street's trees and few of
  the gardens', where from above half the district is leaves. South of a house they stay low, so its front
  shows from the usual view, and every third lawn stays open;
- CARS: a row along each kerb, clear of lanes, junctions, zebras, drives, stops and trunks.
The layout was drawn once from the map and compared with the view from above; it is data, so a new bake
of OpenStreetMap does not move it. Cars that a later street would put in a lane are left out here
(parked_thin.py's own test), so a changed road never leaves a car standing in traffic.
Standard library only, deterministic. Then run bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
DATA = os.path.join(ROOT, "tools", "saska_ground.json")
STAMP = "saska_ground"
VERSION = 1
TAG = "saska"
CARS_KEY = "saska_cars"
TREES_KEY = "saska_trees"
PLAYGROUND = (2048.5, -174.1)   # the first corner of the mapped one
PLAY_LAWN = "#6f9247"
PLAY_CORNER = [2084.0, -172.0, 2096.0, -174.2, 2097.6, -165.6, 2085.6, -163.6]
BOX = (1773.0, -505.0, 2181.7, 310.0)


def _layout():
    with open(DATA, encoding="utf-8") as f:
        return json.load(f)


def _present(out):
    """Francuska inside the box: a test fixture or another corner's bake has none."""
    return any(r.get("name") == "Francuska" and BOX[0] < r["p"][0] < BOX[2] and BOX[1] < r["p"][1] < BOX[3]
               for r in out.get("roads", []))


def _drop(out):
    """Takes the pass's own items out; returns the row its cars started at (the end when it had none)."""
    out["surfaces"] = [s for s in out["surfaces"] if TAG not in s]
    trees, planted = out["trees3d"], {(x, z) for x, z in out.pop(TREES_KEY, [])}
    if planted:
        keep = [i for i in range(len(trees) // 6) if (trees[i * 6], trees[i * 6 + 1]) not in planted]
        out["trees3d"] = [v for i in keep for v in trees[i * 6:i * 6 + 6]]
        out["trees3d_crown"] = [out["trees3d_crown"][i] for i in keep]
    flat = out["parked"]
    rows = [flat[i:i + 4] for i in range(0, len(flat) - 3, 4)]
    own = {(x, z) for x, z in out.get(CARS_KEY, [])}
    at = next((i for i, row in enumerate(rows) if (row[0], row[1]) in own), len(rows)) if own else len(rows)
    if own:
        out["parked"] = [v for row in rows if (row[0], row[1]) not in own for v in row]
    return at


def _cars(out, layout):
    """The layout's cars that stand clear of every lane and of the cars that are already there."""
    import parked_thin as thin
    lanes = thin.Lanes(out)
    flat = out["parked"]
    old = [(flat[i], flat[i + 1]) for i in range(0, len(flat) - 3, 4)
           if BOX[0] - 5 < flat[i] < BOX[2] + 5 and BOX[1] - 5 < flat[i + 1] < BOX[3] + 5]
    rows = []
    for x, z, yaw, paint in layout["cars"]:
        car = (x, z, yaw)
        gaps = thin.lane_gaps(lanes, car)
        if thin.in_lane(lanes, car) or any(math.dist((x, z), o) < 4.6 for o in old):
            continue
        if gaps and min(g[0] for g in gaps) < thin.JUNCTION_EDGE and lanes.near_junction(x, z, thin.JUNCTION_R):
            continue
        rows.append([x, z, yaw, paint])
    return rows


def apply(out):
    """Puts this pass's items in (its old ones out first); returns a one-line summary. A map without
    the place is left as it is."""
    if not _present(out):
        return "saska_ground: the place is not in this map, nothing done"
    layout = _layout()
    at = _drop(out)
    out["surfaces"] += [{"k": "garden", "p": p, "tone": tone, TAG: 1} for p, tone in layout["gardens"]]
    out["surfaces"] += [{"k": "paving", "p": p, "tone": tone, TAG: 1} for p, tone in layout["paved"]]
    for s in out["surfaces"]:
        if s["k"] == "playground" and tuple(s["p"][:2]) == PLAYGROUND:
            s["k"], s["tone"] = "garden", PLAY_LAWN
    out["surfaces"].append({"k": "playground", "p": PLAY_CORNER, TAG: 1})
    if len(out["trees3d_crown"]) * 6 != len(out["trees3d"]):
        raise ValueError("saska_ground: trees3d and trees3d_crown are out of step")
    # Right before Plac Krasinskich's: that pass takes its own out and puts them back last on every run.
    last = {(round(x, 2), round(z, 2)) for x, z in out.get("krasinskich_trees", [])}
    t = out["trees3d"]
    at_tree = next((i for i in range(0, len(t) - 5, 6) if (round(t[i], 2), round(t[i + 1], 2)) in last), len(t))
    t[at_tree:at_tree] = [v for tree in layout["trees"] for v in tree]
    out["trees3d_crown"][at_tree // 6:at_tree // 6] = [100] * len(layout["trees"])
    out[TREES_KEY] = [tree[:2] for tree in layout["trees"]]
    cars = _cars(out, layout)
    out["parked"][at * 4:at * 4] = [v for car in cars for v in car]
    out[CARS_KEY] = [car[:2] for car in cars]
    out[STAMP] = VERSION
    return (f"saska_ground: {len(layout['gardens'])} gardens, {len(layout['paved'])} paved yards, "
            f"{len(layout['trees'])} garden trees, {len(cars)} parked cars")


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    layout = _layout()
    have = sum(1 for s in out["surfaces"] if TAG in s)
    want = len(layout["gardens"]) + len(layout["paved"]) + 1
    if have != want:
        return f"{have} of its {want} gardens and yards are in the map"
    trees = out["trees3d"]
    stand = {(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6)}
    if any((x, z) not in stand for x, z, *_ in layout["trees"]):
        return "some of its garden trees are missing"
    flat = out["parked"]
    cars = {(flat[i], flat[i + 1]) for i in range(0, len(flat) - 3, 4)}
    gone = sum(1 for x, z in out.get(CARS_KEY, []) if (x, z) not in cars)
    if gone > len(out.get(CARS_KEY, [])) // 10:
        return f"{gone} of its parked cars are gone"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    sys.path.insert(0, os.path.join(ROOT, "tools"))
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("saska_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
