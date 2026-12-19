"""Guard: balcony stacks, loggias and oriels keep clear of wall ends in the Hoża-Poznańska pilot.

Usage: python3 -I tools/check_house_relief.py [--list]

Reads game/data/house_types.json (wall roles, the `relief` margins that facade_kit.gd's
_district_bay also reads) and game/map/centrum.json (outlines). For every street-role wall of
a pilot outline (length >= 8 m) it cuts the wall back to the stretch no neighbour touches (the
same 0.5 m sampling as HouseTypes.free_span), then takes every slab centre the kit may choose:
[rail_half + end_bays * bay, stretch - that], with the smallest bay any street type can draw
(row[2] less the 8 % the grid varies). It asserts each slab edge (centre +- 1.4775 m) stays at
least MIN_CLEAR from the stretch ends, from every outline corner (turn > 20 degrees) of the
house and of a neighbour within 3 m of the wall line, so the margin cannot silently shrink in
the data or the kit. --list prints each wall's slab range; offenders are printed either way.
Prints `check_house_relief: OK` or `check_house_relief: FAIL ...`.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from bake_street_pois import pairs, point_in_poly  # noqa: E402
from house_wall_roles import FRONT, CORNER, edges, footprint_key, bounds  # noqa: E402

MIN_CLEAR = 3.2  # metres of bare wall between a slab edge and a corner or a neighbour's end
SLAB_HALF = 1.4775  # kit_balcony_run's widest part: 1.45 plus the end rail posts
MIN_WALL = 8.0  # facade_kit.gd district_wall: shorter walls get no relief
FREE_REACH = 3.0  # HouseTypes.FREE_REACH
GRID_LOW = 0.92  # HouseTypes.facade_grid varies the bay by +-8 %


def free_stretches(a, b, out, neighbours, step=0.5):
    """All stretches (from, to) in metres of the wall a-b that no neighbour touches."""
    length = math.dist(a, b)
    count = max(1, math.ceil(length / step))
    runs, start = [], None
    for i in range(count + 1):
        f = i / count
        px, pz = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
        touched = any(point_in_poly(px + out[0] * d, pz + out[1] * d, ring)
                      for ring in neighbours for d in (0.35, 0.8, FREE_REACH))
        if touched:
            if start is not None:
                runs.append((start * length, (i - 1) / count * length))
            start = None
        elif start is None:
            start = f
    if start is not None:
        runs.append((start * length, length))
    return runs


def corners(ring):
    out = []
    for i, p in enumerate(ring):
        a, b = ring[i - 1], ring[(i + 1) % len(ring)]
        v1, v2 = (p[0] - a[0], p[1] - a[1]), (b[0] - p[0], b[1] - p[1])
        n1, n2 = math.hypot(*v1), math.hypot(*v2)
        if n1 < 0.05 or n2 < 0.05:
            continue
        cos = (v1[0] * v2[0] + v1[1] * v2[1]) / (n1 * n2)
        if cos < math.cos(math.radians(20)):
            out.append(p)
    return out


def main():
    data = json.load(open(os.path.join(ROOT, "game/data/house_types.json")))
    relief = data["relief"]
    centrum = json.load(open(os.path.join(ROOT, "game/map/centrum.json")))
    spacing = min(float(t["facade"][2]) for t in data["types"].values() if t.get("rhythm") in (1, 2)) * GRID_LOW
    pad = relief["rail_half"] + relief["end_bays"] * spacing
    district = data["districts"]["hoza_poznanska"]
    rings = []
    for bld in centrum["buildings"]:
        ring = pairs(bld["p"])
        if len(ring) >= 3:
            rings.append((bld, ring, bounds(ring)))
    houses = [(b, r, bb) for b, r, bb in rings if footprint_key(r) in district["walls"]]
    bad, walls, slabs = [], 0, 0
    for bld, ring, bb in houses:
        roles = district["walls"][footprint_key(ring)][0]
        neighbours = [o for ob, o, (x0, z0, x1, z1) in rings
                      if ob is not bld and ob["h"] > 2 and ob["mh"] < 1 and ob.get("u") not in ("part", "none")
                      and x0 < bb[2] + 1 and z0 < bb[3] + 1 and x1 > bb[0] - 1 and z1 > bb[1] - 1
                      and not all(point_in_poly(*p, o) for p in ring)]
        winding = math.copysign(1, sum(p[0] * q[1] - q[0] * p[1] for p, q in edges(ring)))
        own = corners(ring)
        theirs = [c for o in neighbours for c in corners(o)]
        for i, (a, b) in enumerate(edges(ring)):
            length = math.dist(a, b)
            if int(roles[i]) not in (FRONT, CORNER) or length < MIN_WALL:
                continue
            dx, dz = (b[0] - a[0]) / length, (b[1] - a[1]) / length
            out = (winding * dz, -winding * dx)
            walls += 1
            for lo, hi in free_stretches(a, b, out, neighbours):
                if hi - lo < 2 * pad:
                    continue  # no slab fits: the kit returns before drawing
                slabs += 1
                for c in (lo + pad, hi - pad):  # the extreme centres: nearest to an end
                    for edge in (c - SLAB_HALF, c + SLAB_HALF):
                        p = (a[0] + dx * edge, a[1] + dz * edge)
                        ends = min(edge - lo, hi - edge) if lo <= edge <= hi else 0.0
                        # Own corners count when on the wall's line (its ends, near-collinear
                        # vertices); a neighbour's within 3 m in front of it (not behind).
                        near = [math.dist(p, k) for k, reach in [(k, 0.5) for k in own] + [(k, 3.0) for k in theirs]
                                if -0.5 < (k[0] - a[0]) * out[0] + (k[1] - a[1]) * out[1] < reach]
                        clear = min([ends] + near)
                        if clear < MIN_CLEAR:
                            bad.append((footprint_key(ring), i, round(c, 1), round(clear, 2)))
                            break
    if "--list" in sys.argv:
        print(f"{walls} street walls, {slabs} stretches with room for a stack, pad {pad:.2f} m")
    if bad:
        for key, i, c, clear in bad:
            print(f"  house {key} edge {i}: slab centre {c} m along the free stretch, {clear} m clear (< {MIN_CLEAR})")
        print(f"check_house_relief: FAIL {len(bad)} slab positions under {MIN_CLEAR} m from a corner or neighbour")
        return 1
    print(f"check_house_relief: OK ({walls} street walls, {slabs} stretches, pad {pad:.2f} m, slab edge >= {pad - SLAB_HALF:.2f} m from a wall end)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
