"""Checks game/data/park_details.json against the map (step `parkdetails`): the file is the one
tools/bake_park_details.py writes from today's centrum.json (`src`), every kind is known, the
count is inside the budget and no solid piece stands on a road, in a building or in water.
Fixed anchors must stay at their surveyed spots, and bridges must reach both banks.

    python3 -I tools/check_park_details.py
"""
import json
import math
import os
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
sys.path.insert(0, TOOLS)
import bake_park_details as B  # noqa: E402
import bake_street_pois as P  # noqa: E402

SOLID = ("statue", "fountain", "carousel", "playground", "gazebo", "sundial", "ropecourse")
FIXED = ("footbridge", "fountain", "statue")
ANCHOR_TOLERANCE = 1.0  # metres
BRIDGE_HALF_LENGTH = 3.5  # park_props_water.gd's footbridge, abutment to abutment
KRASINSKICH_BASIN = (-1409.1, -1663.8)


def check_anchors(baker, items, problems):
    for kind, x, z, yaw, col, park in B.ANCHORS:
        spot = baker.snap(kind, x, z, park)
        if kind in FIXED:
            label = f"{park} {kind} at ({x:g}, {z:g})"
            if spot is None:
                problems.append(f"{label}: snap found no spot")
            elif (moved := math.dist((x, z), spot)) > ANCHOR_TOLERANCE:
                problems.append(f"{label}: snap moved the fixed anchor {moved:.2f} m")
            if not any(item[0] == kind and math.dist((x, z), item[1:3]) <= ANCHOR_TOLERANCE
                       for item in items):
                problems.append(f"{label}: no baked item within {ANCHOR_TOLERANCE:g} m")
        if spot is not None:
            baker.put(kind, *spot, yaw, col)

    water = [P.pairs(a["p"]) for a in baker.data["areas"] if a["k"] == "water"]
    for kind, x, z, yaw, _ in items:
        if kind != "footbridge":
            continue
        wet = [any(P.point_in_poly(x + d * math.sin(yaw), z + d * math.cos(yaw), ring)
                   for ring in water) for d in (-BRIDGE_HALF_LENGTH, 0.0, BRIDGE_HALF_LENGTH)]
        if wet != [False, True, False]:
            problems.append(f"footbridge at ({x:g}, {z:g}) does not span water between two banks")


def main():
    doc = json.load(open(B.OUT))
    data = json.load(open(os.path.join(ROOT, "game", "map", "centrum.json")))
    problems = []
    if doc["src"] != B.src_hash(data):
        problems.append("stale: re-run tools/bake_park_details.py")
    items = doc["items"]
    if not 0 < len(items) <= B.MAX_ITEMS:
        problems.append("%d items" % len(items))
    baker = B.Baker(data)
    check_anchors(baker, items, problems)
    for kind, x, z, yaw, col in items:
        if kind not in B.KINDS:
            problems.append("unknown kind %s" % kind)
        elif kind in SOLID:
            if kind == "fountain" and math.dist((x, z), KRASINSKICH_BASIN) < 10.0:
                problems.append("Krasińskich basin already belongs to the map and formal garden")
            what = baker.solids.blocked(x, z, B.RADIUS[kind] * 0.5, skip=("tree", "bench", "pole", "bin"))
            if what in ("carriageway", "building", "water", "tram track", "rail"):
                problems.append("%s at %.0f, %.0f is on %s" % (kind, x, z, what))
    counts = {}
    for it in items:
        counts[it[0]] = counts.get(it[0], 0) + 1
    for k in ("footbridge", "carousel", "playground", "gazebo", "ropecourse", "duck", "seated", "picnic"):
        if k not in counts:
            problems.append("no %s" % k)
    if problems:
        print("\n".join(problems[:20]))
        print("check_park_details: FAIL (%d)" % len(problems))
        sys.exit(1)
    print("check_park_details: OK %d items %s" % (len(items), json.dumps(counts, sort_keys=True)))


main()
