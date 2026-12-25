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

- the car park's entrance (F's photo, 2026-12-03): OSM draws its two service bridges over the WKD
  slot as 8 m decks, but the slot is ~12 m from rim to rim (rail_cut.gd: the floor and the walls'
  2.5 m feet), so each bridge's south end stood over the floor and the car dropped 7 m into it.
  SLOT_BRIDGES: each deck piece and its bridge way run from rim to rim (and RIM_MARGIN on), the ways
  that met the old ends are trimmed to the new ones, the approach fill trimmed, and the bake's
  retaining walls for the old approach (down in the slot now) taken out, and the footway along the
  south rim moved out of the walls' feet (check_rail_cut step 9, check_roads C3).

- the big lot east of SLAB_U (F, 2026-12-24: "like in real life"; the city orthophoto and F's aerial
  photos) is not asphalt with painted bays but an old pale concrete slab: a `concrete` surface in
  SLAB_TONE with worn and damp patches (`setts`, SLAB_PATCHES), no bay lines, its rows fuller and
  a little crooked, and its service aisles undrawn (`hide`: cars still drive them). West of it the asphalt with white bays stays.

Re-running is safe: what it added before (tagged `lot`) is taken out first. ODbL: the outlines are
OpenStreetMap's (ways in LOTS).
"""
import json
import math
import sys

VERSION = 6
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
SLAB_LOT = 237761500
SLAB_U = 100.0   # m along AXIS from ORIGIN: the seam between the concrete slab (east) and the asphalt
SLAB_TONE = "#a5a4a0"
PAVING_TONE = "#b6b4ae"  # the pale grey slabs between the lots, Varso and the slot
SLAB_FILL = 0.6  # share of the slab's places with a car (the photos' rows are nearly full)
# The slab's patches, from the orthophoto: middle (x, z), half length and width along the rows, tone.
SLAB_PATCHES = [
    (-1626.0, 628.0, 9.0, 5.0, "#aeada8"), (-1605.0, 640.0, 7.0, 6.0, "#9a9994"), (-1650.0, 634.0, 8.0, 4.0, "#9b9a95"),
    (-1668.0, 650.0, 10.0, 5.5, "#adaca7"), (-1634.0, 655.0, 11.0, 4.0, "#98968f"), (-1596.0, 664.0, 8.0, 5.0, "#acaba5"),
    (-1690.0, 668.0, 7.0, 5.0, "#999790"), (-1662.0, 676.0, 12.0, 5.0, "#abaaa5"), (-1700.0, 690.0, 9.0, 6.0, "#9c9a95"),
    (-1676.0, 697.0, 10.0, 3.5, "#97958e"), (-1645.0, 693.0, 7.0, 4.0, "#aeada7"),
]
LINE = 0.2       # m: a bay line's paint (MARK_STYLE edge)
MIN_AREA = 60.0  # bake_osm.py: smaller lots get no rows


# The two service bridges into the car park over the WKD slot: the deck piece's middle point (kept),
# and its new south and north ends, on the piece's own line, RIM_MARGIN past the slot's rims (the
# first point at the street's height beside the slot, the runtime builder's heights, 2026-12-03).
RIM_MARGIN = 1.0
SLOT_BRIDGES = [
    # The east one, into the car park (OSM bridge 8.07 m, rims at 7.86 m south and 5.84 m north of its middle).
    {"mid": (-1714.65, 733.2), "south": (-1711.67, 741.59), "north": (-1716.94, 726.75)},
    # The west one, out of the car park (8.10 m; rims 7.40 m south, 6.24 m north).
    {"mid": (-1722.0, 735.7), "south": (-1719.10, 743.58), "north": (-1724.50, 728.91)},
]
# A service way of the west lot that OSM runs on into the slot's north rim (a dead end, in no lane
# graph): its end, and how far back it now stops, on the street's side of the rim.
SLOT_DEAD_ENDS = [((-1757.7, 743.1), 3.0)]
# The footway along the slot's south rim: OSM runs it through the old bridges' ends, so three of its
# points (and one by the west mouth) lay in the walls' 3 m feet (11.6-12.0 m, 1.4 m under the new decks' ends: check_roads C3).
# Moved 3 m off the slot (its normal, towards the street), onto the rim past the decks' ends.
SLOT_PATH_POINTS = {
    (-1712.4, 739.5): (-1711.43, 742.34),
    (-1716.3, 740.8): (-1715.33, 743.64),
    (-1719.8, 742.1): (-1718.83, 744.94),
    # By the west tunnel mouth its 60 m run to here closed in on the slot (2.4 m past the floor's
    # edge, in the wall's foot, 2.4 m low): 2 m off the slot it keeps 4 m or more.
    (-1780.3, 762.9): (-1779.65, 764.79),
}
# The bake's retaining walls along the west bridge's old approach, down in the slot now.
SLOT_WALL_ZONE = ((-1724.0, 737.0), (-1716.0, 750.0))


# The WKD's two tracks by the east tunnel mouth (F, 2026-12-17: "a crooked tunnel" at the car park).
# OSM ends the northern track 18 m short of the southern one, in the open slot, while both run on into
# the tunnel under the hall; the mouth (map_builder.gd `_build_rail_portals`) averages every track end
# near it, so the headwall came out 17 m wide, off-square, over one track and a gap. The short track
# is run on along its own direction to the line square to the southern track at its end.
# TRACK_FROM: the short track's end as OSM has it; TRACK_REF: the southern track's last point inside
# the tunnel polygon (trains.gd TUNNEL_WKD_EAST) and the direction it runs in there.
TRACK_FROM = (-1629.1, 702.2)
TRACK_REF = (-1611.1, 697.0)
TRACK_REF_DIR = (0.89, -0.45)


def _track_goal():
    """Where the short track ends: on its own line, on the plane through TRACK_REF square to the
    southern track."""
    ex, ez = TRACK_FROM
    ax, az = (TRACK_FROM[0] - (-1631.4), TRACK_FROM[1] - 703.0)
    n = math.hypot(ax, az)
    ax, az = ax / n, az / n
    t = ((TRACK_REF[0] - ex) * TRACK_REF_DIR[0] + (TRACK_REF[1] - ez) * TRACK_REF_DIR[1]) / (ax * TRACK_REF_DIR[0] + az * TRACK_REF_DIR[1])
    return (round(ex + ax * t, 2), round(ez + az * t, 2))


def join_tracks(out):
    """Runs the short WKD track on to the mouth's line (TRACK_FROM). Idempotent: a track that already
    ends at the goal is left. Returns the metres added."""
    goal = _track_goal()
    for r in out.get("rails", []):
        p = r["p"]
        if _near((p[0], p[1]), goal, 0.05):
            return 0.0
        if _near((p[0], p[1]), TRACK_FROM, 0.05):
            r["p"] = [goal[0], goal[1]] + p
            return math.hypot(goal[0] - TRACK_FROM[0], goal[1] - TRACK_FROM[1])
    return 0.0


def _near(a, b, r=0.6):
    return math.hypot(a[0] - b[0], a[1] - b[1]) < r


def _trim_to(flat, end, at_start):
    """The polyline `flat` cut so it starts (at_start) or ends at `end`: the points on the far side of
    `end`'s projection dropped, `end` put in their place. Returns (new flat, metres removed)."""
    pts = list(zip(flat[0::2], flat[1::2]))
    if not at_start:
        pts = pts[::-1]
    best = None
    run = 0.0
    for i in range(len(pts) - 1):
        a, b = pts[i], pts[i + 1]
        dx, dz = b[0] - a[0], b[1] - a[1]
        l2 = dx * dx + dz * dz
        seg = math.sqrt(l2)
        if l2 > 1e-9:
            u = max(0.0, min(1.0, ((end[0] - a[0]) * dx + (end[1] - a[1]) * dz) / l2))
            q = (a[0] + dx * u, a[1] + dz * u)
            dist = math.hypot(q[0] - end[0], q[1] - end[1])
            if best is None or dist < best[0]:
                best = (dist, i, run + seg * u)
        run += seg
    _d, i, removed = best
    pts = [end] + pts[i + 1:]
    if not at_start:
        pts = pts[::-1]
    return [round(c, 2) for q in pts for c in q], removed


def span_slot(out):
    """The service bridges over the WKD slot from rim to rim (SLOT_BRIDGES). Idempotent: the ends
    are absolute and a way already ending there is left as it is. Returns the bridges spanned."""
    pieces = out.get("decks", {}).get("pieces", [])
    roads = out.get("roads", [])
    done = 0
    for br in SLOT_BRIDGES:
        piece = next((pc for pc in pieces if len(pc["p"]) >= 6 and _near(pc["p"][2:4], br["mid"])), None)
        if piece is None:
            continue
        p = piece["p"]
        # The piece runs one way or the other: its first point is the end nearer the south one.
        first_south = math.hypot(p[0] - br["south"][0], p[1] - br["south"][1]) < math.hypot(p[-2] - br["south"][0], p[-1] - br["south"][1])
        a_end, b_end = (br["south"], br["north"]) if first_south else (br["north"], br["south"])
        old_a, old_b = (p[0], p[1]), (p[-2], p[-1])
        p[0], p[1] = a_end
        p[-2], p[-1] = b_end
        g = piece.get("g")
        for r in roads:
            rp = r["p"]
            ends = [(rp[0], rp[1]), (rp[-2], rp[-1])]
            if r.get("dk") == g and r.get("bridge"):
                # The bridge way itself (it holds the piece's two ends, either way round).
                if any(_near(e, old_a) or _near(e, a_end) for e in ends) and any(_near(e, old_b) or _near(e, b_end) for e in ends):
                    a0 = _near(ends[0], old_a) or _near(ends[0], a_end)
                    r["p"] = [*(a_end if a0 else b_end), *(b_end if a0 else a_end)]
                continue
            for old, new in ((old_a, a_end), (old_b, b_end)):
                if _near(ends[0], old, 0.3) and not _near(ends[0], new, 0.05):
                    r["p"], removed = _trim_to(rp, new, True)
                    if r.get("hide"):
                        r["hide"] = [[max(0.0, round(h0 - removed, 2)), round(h1 - removed, 2)] for h0, h1 in r["hide"] if h1 - removed > 0.0]
                elif _near(ends[1], old, 0.3) and not _near(ends[1], new, 0.05):
                    r["p"], _removed = _trim_to(rp, new, False)
                    if r.get("hide"):
                        total = sum(math.hypot(r["p"][i + 2] - r["p"][i], r["p"][i + 3] - r["p"][i + 1]) for i in range(0, len(r["p"]) - 3, 2))
                        r["hide"] = [[round(min(h0, total), 2), round(min(h1, total), 2)] for h0, h1 in r["hide"] if h0 < total]
                rp = r["p"]
                ends = [(rp[0], rp[1]), (rp[-2], rp[-1])]
        # The approach fill that started at the old end: from the new one.
        for f in out.get("fills", []):
            fp = f["p"]
            for old, new, at_start in ((old_a, a_end, True), (old_b, b_end, True), (old_a, a_end, False), (old_b, b_end, False)):
                e = (fp[0], fp[1]) if at_start else (fp[-2], fp[-1])
                if _near(e, old, 0.3) and not _near(e, new, 0.05):
                    pts = list(zip(fp[0::2], fp[1::2]))
                    hs = f["h"]
                    if not at_start:
                        pts, hs = pts[::-1], hs[::-1]
                    # Drop the points the new end passed (nearer the bridge's middle than it is).
                    keep = [(q, h) for q, h in zip(pts, hs)
                            if math.hypot(q[0] - br["mid"][0], q[1] - br["mid"][1]) > math.hypot(new[0] - br["mid"][0], new[1] - br["mid"][1])]
                    pts = [new] + [q for q, _h in keep]
                    hs = [keep[0][1] if keep else hs[-1]] + [h for _q, h in keep]
                    if not at_start:
                        pts, hs = pts[::-1], hs[::-1]
                    f["p"] = [round(c, 2) for q in pts for c in q]
                    f["h"] = hs
                    fp = f["p"]
        done += 1
    for end, back in SLOT_DEAD_ENDS:
        for r in roads:
            rp = r["p"]
            for at_start in (True, False):
                e = (rp[0], rp[1]) if at_start else (rp[-2], rp[-1])
                o = (rp[2], rp[3]) if at_start else (rp[-4], rp[-3])
                if not _near(e, end, 0.05):
                    continue
                seg = math.hypot(e[0] - o[0], e[1] - o[1])
                if seg <= back + 1.0:
                    continue
                q = [round(e[0] + (o[0] - e[0]) * back / seg, 2), round(e[1] + (o[1] - e[1]) * back / seg, 2)]
                if at_start:
                    rp[0], rp[1] = q
                else:
                    rp[-2], rp[-1] = q
    for path in out.get("paths", []):
        pp = path["p"]
        for i in range(0, len(pp) - 1, 2):
            for old, new in SLOT_PATH_POINTS.items():
                if _near((pp[i], pp[i + 1]), old, 0.05):
                    pp[i], pp[i + 1] = new
    (x0, z0), (x1, z1) = SLOT_WALL_ZONE
    out["walls"] = [w for w in out.get("walls", [])
                    if not all(x0 <= x <= x1 and z0 <= z <= z1 for x, z in zip(w["p"][0::2], w["p"][1::2]))]
    return done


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


def _u(x, z):
    return (x - ORIGIN[0]) * AXIS[0] + (z - ORIGIN[1]) * AXIS[1]


def _split(poly, east):
    """The part of `poly` east (u < SLAB_U) or west of the seam."""
    out = []
    for a, b in zip(poly, poly[1:] + poly[:1]):
        da, db = _u(*a) - SLAB_U, _u(*b) - SLAB_U
        if (da < 0.0) == east:
            out.append(a)
        if (da < 0.0) != (db < 0.0):
            t = da / (da - db)
            out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
    return out


def _patches(slab):
    """SLAB_PATCHES as uneven seven-cornered rings; every corner lies on the slab."""
    ux, uz, vx, vz = _frame()
    out = []
    for n, (x, z, hu, hv, tone) in enumerate(SLAB_PATCHES):
        ring = []
        for k in range(7):
            r = 0.45 + 0.55 * ((math.sin(n * 7.3 + k * 2.9) * 43758.5453) % 1.0)
            du, dv = math.cos(math.tau * k / 7) * hu * r, math.sin(math.tau * k / 7) * hv * r
            ring.append((x + ux * du + vx * dv, z + uz * du + vz * dv))
        if all(point_in_poly(qx, qz, slab) for qx, qz in ring):
            out.append((ring, tone))
    return out


def slab_cars(poly):
    """The slab's parked cars: the common frame's rows, SLAB_FILL of the places, each car a little
    off its place and its line (no paint keeps them straight)."""
    cars = []
    ux, uz, vx, vz = _frame()
    for cx, cz, _v, odd, _u0 in _bays(poly):
        h = (math.sin(cx * 3.1 + cz * 1.7) * 43758.5453) % 1.0
        j = (math.sin(cx * 9.7 - cz * 4.3) * 24634.6345) % 1.0
        # A gap of two or three places now and then, not single holes only.
        gap = (math.sin(math.floor(cx / 8.0) * 5.1 + math.floor(cz / 8.0) * 3.3) * 1375.31) % 1.0
        if h > SLAB_FILL * (0.35 if gap < 0.2 else 1.15):
            continue
        yaw = math.atan2(-vx, -vz) + (math.pi if odd else 0.0) + (j - 0.5) * 0.12
        cars += [round(cx + vx * (j - 0.5) * 0.7, 1), round(cz + vz * (j - 0.5) * 0.7, 1), round(yaw, 2), int(h * 1000) % CAR_COLOURS]
    return cars


HIDE_GAP = 15.0  # m: an aisle that leaves the slab for less than this stays undrawn there too


def _trim_footways(out):
    """The two footways from Varso that end inside the lots stop at the paving along Varso: their pale
    ends lay across the parked rows. Returns how many it trimmed (0 once they do)."""
    lots = list(LOTS.values())
    n = 0
    for r in out.get("paths", []):
        p = list(zip(r["p"][0::2], r["p"][1::2]))
        if len(p) != 2 or r.get("k") != "foot":
            continue
        (ax, az), (bx, bz) = p
        lot = next((q for q in lots if point_in_poly(bx, bz, q)), None)
        if lot is None or point_in_poly(ax, az, lot):
            continue
        lo, hi = 0.0, 1.0
        for _ in range(20):
            t = (lo + hi) / 2
            if point_in_poly(ax + (bx - ax) * t, az + (bz - az) * t, lot):
                hi = t
            else:
                lo = t
        r["p"] = [r["p"][0], r["p"][1], round(ax + (bx - ax) * lo * 0.45, 2), round(az + (bz - az) * lo * 0.45, 2)]
        n += 1
    return n


def _hidden(road, slab):
    """The stretches (metres along it) of a service aisle that run on the slab: cars drive there, but
    no strip of asphalt lies on the concrete."""
    p = list(zip(road["p"][0::2], road["p"][1::2]))
    out = []
    run = 0.0
    for a, b in zip(p, p[1:]):
        seg = math.hypot(b[0] - a[0], b[1] - a[1])
        n = max(1, round(seg / 0.5))
        for k in range(n):
            t = (k + 0.5) / n
            if point_in_poly(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, slab):
                lo, hi = run + seg * k / n, run + seg * (k + 1) / n
                if out and lo - out[-1][1] < HIDE_GAP:
                    out[-1][1] = hi
                else:
                    out.append([lo, hi])
        run += seg
    return [[round(lo, 2), round(hi, 2)] for lo, hi in out]


def apply(out):
    # What a run before added (tagged `lot`) comes out, and the new comes back in its place, not at the
    # end: another pass that appends its own surfaces (tools/lim_bridge.py) keeps its place in the list,
    # so both stay fixed points (tools/check_post_passes.py).
    old_s = out.get("surfaces", [])
    old_m = out.get("markings", [])
    at_s = next((i for i, s in enumerate(old_s) if s.get("lot")), None)
    at_m = next((i for i, m in enumerate(old_m) if m.get("lot")), None)
    surfaces = [s for s in old_s if not s.get("lot")]
    markings = [m for m in old_m if not m.get("lot")]
    new_s = []
    new_m = []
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
    slab = _split(LOTS[SLAB_LOT], True)
    painted = {wid: _split(poly, False) if wid == SLAB_LOT else poly for wid, poly in LOTS.items()}
    for c in [lot_cars(poly) for poly in painted.values()] + [slab_cars(slab)]:
        keep += c
        cars += len(c) // 4
    # Already in place: keep their order, a later pass's cars may stand after them in the list.
    if sorted(zip(*[iter(keep)] * 4)) != sorted(zip(*[iter(parked)] * 4)):
        out["parked"] = keep
    lines = 0
    new_s.append({"k": "concrete", "p": [round(c, 2) for q in slab for c in q], "tone": SLAB_TONE, "lot": SLAB_LOT})
    for ring, tone in _patches(slab):
        new_s.append({"k": "setts", "p": [round(c, 2) for q in ring for c in q], "tone": tone, "lot": SLAB_LOT})
    for wid, poly in painted.items():
        new_s.append({"k": "parking", "p": [round(c, 2) for q in poly for c in q], "lot": wid})
        for x0, z0, x1, z1 in bay_lines(poly):
            new_m.append({"k": "edge", "p": [round(x0, 2), round(z0, 2), round(x1, 2), round(z1, 2)], "lot": wid})
            lines += 1
    at_s = len(surfaces) if at_s is None else min(at_s, len(surfaces))
    at_m = len(markings) if at_m is None else min(at_m, len(markings))
    out["surfaces"] = surfaces[:at_s] + new_s + surfaces[at_s:]
    out["markings"] = markings[:at_m] + new_m + markings[at_m:]
    for s in out["surfaces"]:
        if s.get("k") == "paving" and point_in_poly(RAIL_LAND[0], RAIL_LAND[1], list(zip(s["p"][0::2], s["p"][1::2]))):
            s["tone"] = PAVING_TONE
    spanned = span_slot(out)
    for r in out.get("roads", []):
        if r.get("k") == "service" and not r.get("bridge"):
            stretches = _hidden(r, slab)
            if stretches:
                r["hide"] = stretches
    _trim_footways(out)
    joined = join_tracks(out)
    # (No `paved` count in the stamp: a re-run finds nothing left to pave, and the stamp stays a fixed
    # point, tools/check_post_passes.py.)
    out["varso_lot"] = {"v": VERSION, "lots": len(LOTS), "lines": lines, "cars": cars, "bridges": spanned}
    return (f"{len(LOTS)} lots, {lines} bay lines, {cars} cars in their bays, {paved} railway land outline as paving, "
            f"{spanned} slot bridges rim to rim, {joined:.1f} m of WKD track joined to the mouth (v{VERSION})")


def check(out):
    problems = []
    meta = out.get("varso_lot", {})
    if meta.get("v") != VERSION:
        problems.append(f"the map holds varso_lot v{meta.get('v')}, not v{VERSION}: run tools/varso_lot.py")
    have = {s.get("lot") for s in out.get("surfaces", []) if s.get("k") == "parking"}
    for wid in LOTS:
        if wid not in have:
            problems.append(f"lot {wid} is not a parking surface")
    if not any(s.get("lot") == SLAB_LOT and s.get("k") == "concrete" for s in out.get("surfaces", [])):
        problems.append("the big lot's concrete slab is missing (SLAB_U)")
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
    pieces = out.get("decks", {}).get("pieces", [])
    for br in SLOT_BRIDGES:
        piece = next((pc for pc in pieces if len(pc["p"]) >= 6 and _near(pc["p"][2:4], br["mid"])), None)
        if piece is None:
            problems.append(f"no deck over the WKD slot by ({br['mid'][0]:.0f}, {br['mid'][1]:.0f})")
            continue
        ends = [(piece["p"][0], piece["p"][1]), (piece["p"][-2], piece["p"][-1])]
        if not all(any(_near(e, want, 0.05) for e in ends) for want in (br["south"], br["north"])):
            problems.append(f"the bridge over the WKD slot by ({br['mid'][0]:.0f}, {br['mid'][1]:.0f}) stops short of the rims")
    for path in out.get("paths", []):
        pp = path["p"]
        if any(_near((pp[i], pp[i + 1]), old, 0.05) for i in range(0, len(pp) - 1, 2) for old in SLOT_PATH_POINTS):
            problems.append("the footway along the slot still dips into its walls' feet (SLOT_PATH_POINTS)")
    for end, _back in SLOT_DEAD_ENDS:
        if any(_near((r["p"][0], r["p"][1]), end, 0.05) or _near((r["p"][-2], r["p"][-1]), end, 0.05) for r in out.get("roads", [])):
            problems.append(f"a service way still ends in the WKD slot at ({end[0]:.0f}, {end[1]:.0f})")
    goal = _track_goal()
    if not any(_near((r["p"][0], r["p"][1]), goal, 0.05) for r in out.get("rails", [])):
        problems.append(f"the short WKD track does not reach the mouth's line at ({goal[0]:.0f}, {goal[1]:.0f}) (TRACK_FROM)")
    if any(_near((r["p"][0], r["p"][1]), TRACK_FROM, 0.05) for r in out.get("rails", [])):
        problems.append("a WKD track still ends in the open slot 18 m short of the mouth (TRACK_FROM)")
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
