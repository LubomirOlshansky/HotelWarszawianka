#!/usr/bin/env python3
"""The car park south of Varso and the parking strips by the WKD slot, as asphalt with painted bays
(F, 2026-12-03: "rework the parking near the Varso and the railroads properly").

    python3 -I tools/varso_lot.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/varso_lot.py --check [game/map/centrum.json]
        exit 1 unless the map holds the lots (VERSION) and the railway land is not gravel there
        (verify.sh step `varsolot`).

In the game the whole ground between Varso Place and Aleje Jerozolimskie was brown gravel:
OpenStreetMap's `landuse=railway` outline (the cross-city line's tunnel and the WKD's slot run
under and beside it) became a `ballast` surface, and the car parks mapped on it (`amenity=parking`)
only gave the bake its parked cars, which then stood on stones. Street View (April 2026, from
Aleje Jerozolimskie) shows today's ground: one big asphalt car park from the slot's fence to
Varso, cars in rows, and a strip of nose-in parking between the carriageway and the slot.

What this does, on the finished map data (bake_osm.py calls `apply(out)`; this file is also a
command line tool for a baked map):

- the `ballast` surface that holds RAIL_LAND becomes `paving` (the pavements and the forecourts
  round the lots; the slot's floor is the cutting's own, map_builder.gd `_build_cut_floor`);
- each lot in LOTS (OSM way ids, outlines as OSM has them) becomes a `parking` surface (asphalt,
  map_builder.gd SURFACE_STYLE), tagged `lot` with its id;
- the bays the bake parks its cars in (bake_osm.py's rows: 2.5 m bays in double rows along the
  lot's longest side, a 6 m aisle between pairs) get white separator lines as `edge` markings
  (0.2 m), tagged `lot`, so the painted bays and the cars agree.

- map-wide (F, 2026-12-03: "do we have other places with such problem"): any other `ballast` area
  from `landuse=railway` of TRACKLESS_AREA m2 or more that holds under one metre of track (rails
  or trams) per TRACKLESS_RATIO m2 becomes `paving` too. OSM's railway land covers stations, car
  parks and the ground over tunnels; gravel belongs only where trains run. In the 2026-12-03 map
  every yard with tracks holds 1 m per 3-15 m2; the trackless ones were by Varso and south of
  Złote Tarasy (way 575701389, 24,094 m2, three car parks on it, 0 m of track).

Re-running is safe: what it added before (tagged `lot`) is taken out first. ODbL: the outlines are
OpenStreetMap's (ways in LOTS).
"""
import json
import math
import sys

VERSION = 3
# A point inside the railway land's outline (OSM way 1064841724) and inside no other ballast.
RAIL_LAND = (-1700.0, 680.0)
# OSM ways (amenity=parking), projected as bake_osm.py does; the order of the outline kept.
LOTS = {
    # The big car park between Varso and the WKD slot (parking=surface, fee).
    237761500: [(-1649.2, 614.5), (-1666.7, 622.8), (-1672.9, 628.0), (-1692.4, 642.4), (-1751.1, 690.0),
                (-1742.0, 713.8), (-1757.9, 718.9), (-1750.2, 741.2), (-1723.5, 731.7), (-1716.1, 729.0),
                (-1596.3, 688.3), (-1596.8, 686.9), (-1598.4, 687.1), (-1600.3, 681.3), (-1568.2, 670.9),
                (-1569.1, 668.1), (-1593.8, 607.1), (-1598.2, 608.5), (-1600.1, 603.5), (-1609.1, 607.0),
                (-1612.6, 597.0), (-1631.5, 604.9)],
    # Its west part by Plac Starynkiewicza.
    1064841723: [(-1801.5, 724.2), (-1790.9, 755.1), (-1750.2, 741.2), (-1757.9, 718.9), (-1742.0, 713.8),
                 (-1751.1, 690.0), (-1778.1, 710.2), (-1786.6, 716.0), (-1796.9, 722.1)],
    # The nose-in strips between Aleje Jerozolimskie and the slot (parking=street_side).
    237751912: [(-1653.3, 722.6), (-1648.6, 726.2), (-1697.0, 742.9), (-1700.6, 738.9)],
    237751911: [(-1731.5, 749.2), (-1726.8, 753.0), (-1784.1, 773.1), (-1784.4, 773.2), (-1785.2, 770.8),
                (-1764.4, 763.5), (-1765.2, 761.4)],
}
TRACKLESS_AREA = 1500.0  # m2: smaller ballast pieces (a siding's bed) are left as they are
TRACKLESS_RATIO = 30.0   # m2 of ballast per metre of track: over this, the area is not a track bed
LINE = 0.2       # m: a bay line's paint (MARK_STYLE edge)
MIN_AREA = 60.0  # bake_osm.py: smaller lots get no rows


def ring_area(poly):
    return sum(poly[i][0] * poly[(i + 1) % len(poly)][1] - poly[(i + 1) % len(poly)][0] * poly[i][1]
               for i in range(len(poly))) / 2.0


def point_in_poly(x, z, poly):
    inside = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, zi = poly[i]
        xj, zj = poly[j]
        if (zi > z) != (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi) + xi:
            inside = not inside
        j = i
    return inside


def _track_points(out, step=5.0):
    """Points every `step` m along the map's rails and tram tracks."""
    pts = []
    for r in out.get("rails", []) + out.get("trams", []):
        p = r["p"]
        q = list(zip(p[0::2], p[1::2]))
        for a, b in zip(q, q[1:]):
            n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1]) / step))
            pts.extend((a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n) for k in range(n))
    return pts, step


def trackless(out):
    """The ground `ballast` surfaces (no deck) of TRACKLESS_AREA m2 or more with under 1 m of track
    per TRACKLESS_RATIO m2: [(surface, area, metres of track)]."""
    pts, step = _track_points(out)
    found = []
    for s in out.get("surfaces", []):
        if s.get("k") != "ballast" or s.get("dk", -1) >= 0:
            continue
        poly = list(zip(s["p"][0::2], s["p"][1::2]))
        area = abs(ring_area(poly))
        if area < TRACKLESS_AREA:
            continue
        xs = [p[0] for p in poly]
        zs = [p[1] for p in poly]
        x0, x1, z0, z1 = min(xs), max(xs), min(zs), max(zs)
        metres = step * sum(1 for x, z in pts if x0 <= x <= x1 and z0 <= z <= z1 and point_in_poly(x, z, poly))
        if area > TRACKLESS_RATIO * metres:
            found.append((s, area, metres))
    return found


# The rows' common frame (F, 2026-12-03: "strange angles"): every lot's rows run along the WKD slot,
# as on Street View (April 2026), from one origin, so the four lots' bays line up instead of each
# turning to its own longest side (the west lot's crossed the big one's at 40 degrees).
AXIS = (-0.94675, 0.32174)   # along the slot, westward
ORIGIN = (-1608.0, 701.0)    # the slot's east end
PERIOD = 16.0                # a double row: 5 m between the two rows' centres, then 11 m to the next pair
CAR_COLOURS = 10             # bake_osm.py's
PARKED_FILL = 0.27           # bake_osm.py's: share of bays with a car
BAY = 2.5


def _frame():
    ux, uz = AXIS
    return ux, uz, -uz, ux


def _rows(vmin, vmax):
    """Row centres (v, row parity) of the common frame inside vmin + 2.5 .. vmax - 2.5."""
    out = []
    k = math.floor((vmin - 2.5) / PERIOD) - 1
    while True:
        base = 2.5 + k * PERIOD
        for v, odd in ((base, 0), (base + 5.0, 1)):
            if vmin + 2.5 <= v < vmax - 2.5:
                out.append((v, odd))
        if base > vmax:
            return out
        k += 1


def _bays(poly):
    """The bays of one lot: [(centre x, z, v of its row, odd row, u)], each 2.5 x 4.6 m inside it."""
    if abs(ring_area(poly)) < MIN_AREA:
        return []
    ux, uz, vx, vz = _frame()
    us = [(p[0] - ORIGIN[0]) * ux + (p[1] - ORIGIN[1]) * uz for p in poly]
    vs = [(p[0] - ORIGIN[0]) * vx + (p[1] - ORIGIN[1]) * vz for p in poly]
    out = []
    for v, odd in _rows(min(vs), max(vs)):
        u = math.floor(min(us) / BAY) * BAY + BAY / 2
        while u < max(us):
            cx, cz = ORIGIN[0] + ux * u + vx * v, ORIGIN[1] + uz * u + vz * v
            corners = [(cx + ux * du + vx * dv, cz + uz * du + vz * dv) for du in (-1.1, 1.1) for dv in (-2.3, 2.3)]
            if all(point_in_poly(x, z, poly) for x, z in corners):
                out.append((cx, cz, v, odd, u))
            u += BAY
    return out


def bay_lines(poly):
    """The separators between a lot's bays: a line across the row at each end of every bay,
    [(x0, z0, x1, z1)], each once."""
    ux, uz, vx, vz = _frame()
    seen = set()
    out = []
    for _cx, _cz, v, _odd, u in _bays(poly):
        for e in (u - BAY / 2, u + BAY / 2):
            key = (round(v, 1), round(e, 2))
            if key in seen:
                continue
            seen.add(key)
            ends = [(ORIGIN[0] + ux * e + vx * (v + dv), ORIGIN[1] + uz * e + vz * (v + dv)) for dv in (-2.4, 2.4)]
            out.append((ends[0][0], ends[0][1], ends[1][0], ends[1][1]))
    return out


def lot_cars(poly):
    """bake_osm.py's parked cars, in the common frame's bays: [x, z, yaw, colour] flat."""
    ux, uz, vx, vz = _frame()
    cars = []
    for cx, cz, _v, odd, _u in _bays(poly):
        h = (math.sin(cx * 3.1 + cz * 1.7) * 43758.5453) % 1.0
        if h < PARKED_FILL:
            yaw = math.atan2(-vx, -vz) + (math.pi if odd else 0.0)
            cars += [round(cx, 1), round(cz, 1), round(yaw, 2), int(h * 1000) % CAR_COLOURS]
    return cars


def apply(out):
    surfaces = [s for s in out.get("surfaces", []) if not s.get("lot")]
    markings = [m for m in out.get("markings", []) if not m.get("lot")]
    paved = 0
    for s in surfaces:
        if s.get("k") == "ballast" and s.get("dk", -1) < 0 \
                and point_in_poly(RAIL_LAND[0], RAIL_LAND[1], list(zip(s["p"][0::2], s["p"][1::2]))):
            s["k"] = "paving"
            paved += 1
    for s, _area, _metres in trackless({"surfaces": surfaces, "rails": out.get("rails", []), "trams": out.get("trams", [])}):
        s["k"] = "paving"
        paved += 1
    # The parked cars in the lots: the bake's own (rows along each lot's longest side) out, the
    # common frame's in, so they stand in the painted bays.
    parked = out.get("parked", [])
    keep = []
    for i in range(0, len(parked) - 3, 4):
        x, z = parked[i], parked[i + 1]
        if not any(point_in_poly(x, z, poly) for poly in LOTS.values()):
            keep += parked[i:i + 4]
    cars = 0
    for poly in LOTS.values():
        c = lot_cars(poly)
        keep += c
        cars += len(c) // 4
    out["parked"] = keep
    lines = 0
    for wid, poly in LOTS.items():
        surfaces.append({"k": "parking", "p": [round(c, 2) for q in poly for c in q], "lot": wid})
        for x0, z0, x1, z1 in bay_lines(poly):
            markings.append({"k": "edge", "p": [round(x0, 2), round(z0, 2), round(x1, 2), round(z1, 2)], "lot": wid})
            lines += 1
    out["surfaces"] = surfaces
    out["markings"] = markings
    out["varso_lot"] = {"v": VERSION, "lots": len(LOTS), "lines": lines, "paved": paved, "cars": cars}
    return f"{len(LOTS)} lots as asphalt, {lines} bay lines, {cars} cars in their bays, {paved} railway land outline as paving (v{VERSION})"


def check(out):
    problems = []
    meta = out.get("varso_lot", {})
    if meta.get("v") != VERSION:
        problems.append(f"the map holds varso_lot v{meta.get('v')}, not v{VERSION}: run tools/varso_lot.py")
    have = {s.get("lot") for s in out.get("surfaces", []) if s.get("k") == "parking"}
    for wid in LOTS:
        if wid not in have:
            problems.append(f"lot {wid} is not a parking surface")
    for s in out.get("surfaces", []):
        if s.get("k") == "ballast" and point_in_poly(RAIL_LAND[0], RAIL_LAND[1], list(zip(s["p"][0::2], s["p"][1::2]))):
            problems.append("the railway land south of Varso is gravel again")
    for s, area, metres in trackless(out):
        p = s["p"]
        problems.append(f"gravel with no tracks: {area:.0f} m2 by ({sum(p[0::2]) / (len(p) // 2):.0f}, "
                        f"{sum(p[1::2]) / (len(p) // 2):.0f}) holds {metres:.0f} m of track (railway land is paving where no train runs)")
    ux, uz, vx, vz = _frame()
    parked = out.get("parked", [])
    for i in range(0, len(parked) - 3, 4):
        x, z, yaw = parked[i], parked[i + 1], parked[i + 2]
        if any(point_in_poly(x, z, poly) for poly in LOTS.values()):
            fx, fz = math.sin(yaw), math.cos(yaw)
            if abs(fx * vx + fz * vz) < 0.98:
                problems.append(f"a parked car at ({x:.0f}, {z:.0f}) stands across the bays (yaw {yaw:.2f})")
    lines = sum(1 for m in out.get("markings", []) if m.get("lot"))
    if lines < 100:
        problems.append(f"only {lines} bay lines")
    return problems, lines


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else "game/map/centrum.json"
    with open(path) as f:
        out = json.load(f)
    if "--check" in argv:
        problems, lines = check(out)
        for p in problems:
            print("  PROBLEM " + p)
        print(f"varso_lot: {'OK' if not problems else 'FAIL'} ({len(LOTS)} lots, {lines} bay lines)")
        return 0 if not problems else 1
    print("varso_lot: " + apply(out))
    if "--dry" not in argv:
        with open(path, "w") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
