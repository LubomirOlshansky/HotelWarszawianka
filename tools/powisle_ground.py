#!/usr/bin/env python3
"""The ground round Powiśle station's saucer and under Most Poniatowskiego at Kruczkowskiego,
as Street View shows it (F, 2026-12-11, pins on the Powiśle reel's frames: "the pavement is drawn
white here", "paint the cycle path as it really looks, here it is only red").

    python3 -I tools/powisle_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/powisle_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Street View (2018-04, under the viaduct at Kruczkowskiego and on the cycle path by the saucer):
the ground between the car-park lane under the arches and Kruczkowskiego's west kerb is one paved
area of light grey concrete slabs with black bollards; the map had no surface there, so the empty
ground's blue-grey showed with OpenStreetMap's footway drawn over it as a lone white strip. The
cycle path along Kruczkowskiego by the saucer is grey asphalt with white bikes, not the red
asphalt most of Warsaw's paths (and the game's) have.

What this does, on the finished map data (bake_osm.py calls `apply(out)`; also a command line
tool for a baked map), every item tagged `pw` so a second run first takes out its own:
- PAVING: a `paving` surface toned SLAB under the arches (drawn under the paths, over the ground);
- the cycle paths in GREY_PATHS (matched by an end point within MATCH m) get `tone` ASPHALT;
- BIKES: white bike pictograms (`symbols` kind `bike`) along them, facing the way they run;
- ZEBRA: the crossing over the Al. 3 Maja slip road by the saucer sat on the slip's bend, so its
  stripes ran crooked to the kerbs and past them (F 2026-12-11, "the zebra stands crooked"): it
  is laid square across the straight just up the slip, as long as the slip is wide (v6 skewed it
  30 degrees on F's reading of "along the dark lines"; F's take-4 pin, "why isn't it turned the way
  the road goes": v7 is square again, its stripes along the road); ZEBRA2: the OSM crossing over
  the service road west of the south-west viaduct house sat 43 degrees off square (F's pin on
  take 4, the same words): laid square across that road;
- HOUSE_CORNERS: the footway that ran through the south-west viaduct house's old passage (the
  house is solid since 2026-12-11) loses its corner there and runs straight past the house;
- FLAT_PATHS: the walk between the two crossings at the east tower's foot is plain grey asphalt
  (F 2026-12-11 from Street View, "grey, without the white that shows a pedestrian walk"):
  `tone` ASPHALT and `flat` 1, which map_builder draws on the road layer (no paver joints);
- TREES: the young scanned trees (4-7 m) round the saucer and the gate towers read as toys next to
  the 13-30 m planes (F 2026-12-11, "these micro trees: make them full-size or don't"): every tree
  under TREE_MIN in TREE_BOX is grown to TREE_TO, its two crown sizes scaled with it, as far as
  its drawn crown (crown radius x trees3d_crown's scale) stays CROWN_GAP clear of any
  carriageway (the road's strip and the `carriage` polygons) or cycle path. Each grown tree's
  scanned size is kept in TREES_KEY, so a re-run grows from the scan again, never from a grown
  tree; a map stamped by an older version without that record is refused (bake it from raw).
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "powisle_ground"
VERSION = 7
TAG = "pw"
SLAB = "#c4c3be"      # Street View's concrete slabs under the viaduct (lighter than the asphalt)
ASPHALT = "#73767b"   # the cycle path's grey asphalt (Street View 2018, Kruczkowskiego by the saucer)
MATCH = 0.5
# Between the car-park lane under the arches (its east edge) and Kruczkowskiego's west kerb,
# from Aleja 3 Maja's service lane by the saucer to the one along the viaduct's south side.
PAVING = [(414.6, 14.6), (420.6, 12.4), (425.8, 8.4), (431.0, 4.2), (434.0, 15.8), (436.7, 24.2),
          (438.5, 29.8), (441.0, 37.5), (437.5, 46.5), (432.5, 44.9), (428.3, 44.7), (424.8, 45.9)]
# The cycle paths' first points: the one past the saucer, north, and the one under the viaduct.
GREY_PATHS = [(418.7, 7.9), (426.9, 41.9)]
# North of the cross-city line by the station the railway land's ballast ran 4 m past the outer
# track, a grey band between the sleepers and the grass bank (F: "behind it green grass and a
# fence, ours something unclear"; 3D Tiles: grass up to the fence by the track). Its outline's
# points inside BANK_X x BANK_Z past BANK_PAST m beyond the northmost rail come back to that line.
BANK_X = (300.0, 402.0)
BANK_Z = (-80.0, 20.0)
BANK_PAST = 1.6
BANK_N = (-0.49, -0.87)   # across the line, to the north (the tracks run (0.87, -0.49) here)
ZEBRA_OLD = (423.3, 8.4)            # the OSM crossing's midpoint, on the bend
ZEBRA = ((424.36, 5.23), (426.94, 7.29))   # v7: square across the straight (432.8,-2.7)-(424.9,7.2), 3.3 m: stripes along the road
ZEBRA2_OLD = (438.2, 49.07)          # the crossing over the service road by the south-west house
ZEBRA2 = ((437.29, 50.50), (439.11, 47.64))   # v7: square across that road (it runs 32.5 deg), 3.4 m
HOUSE_CORNERS = [(462.4, 35.4)]   # foot-path vertices inside the south-west viaduct house (its old passage)
FLAT_PATHS = [(455.0, 55.3)]   # foot paths by a first point: Kruczkowskiego by the east tower
TREE_BOX = (380.0, 510.0, -70.0, 95.0)   # x0, x1, z0, z1: the reel's frame and round it
TREE_MIN = 9.0
TREE_TO = 13.0
CROWN_GAP = 0.5
TREES_KEY = "powisle_trees"   # [x, z, h, crown r, crown h] as scanned, per grown tree
BIKES = [((418.0, -4.0), (0.0, -1.0)), ((418.3, -18.0), (0.0, -1.0)), ((424.4, 30.0), (-0.21, -0.98))]


def _first(p):
    return (p["p"][0], p["p"][1])


def _bank_line(out):
    """The northmost rail point between BANK_X along BANK_N, plus BANK_PAST."""
    best = None
    for r in out.get("rails", []):
        q = r["p"]
        for i in range(0, len(q) - 1, 2):
            if BANK_X[0] < q[i] < BANK_X[1] and BANK_Z[0] < q[i + 1] < BANK_Z[1]:
                s = q[i] * BANK_N[0] + q[i + 1] * BANK_N[1]
                best = s if best is None else max(best, s)
    return None if best is None else best + BANK_PAST


def _trim_ballast(out):
    line = _bank_line(out)
    if line is None:
        return 0
    moved = 0
    for s in out.get("surfaces", []):
        if s.get("k") != "ballast" or s.get("dk", -1) >= 0:
            continue
        q = s["p"]
        for i in range(0, len(q) - 1, 2):
            if BANK_X[0] < q[i] < BANK_X[1] and BANK_Z[0] < q[i + 1] < BANK_Z[1]:
                over = q[i] * BANK_N[0] + q[i + 1] * BANK_N[1] - line
                if over > 0.05:
                    q[i] = round(q[i] - BANK_N[0] * over, 2)
                    q[i + 1] = round(q[i + 1] - BANK_N[1] * over, 2)
                    moved += 1
    return moved


def _mid(p):
    q = p.get("p", [])
    return ((q[0] + q[-2]) * 0.5, (q[1] + q[-1]) * 0.5)


def _square_zebra(out):
    for old, line in ((ZEBRA_OLD, ZEBRA), (ZEBRA2_OLD, ZEBRA2)):
        new_mid = ((line[0][0] + line[1][0]) * 0.5, (line[0][1] + line[1][1]) * 0.5)
        hits = [p for p in out.get("paths", []) if p.get("k") == "zebra" and len(p.get("p", [])) == 4
                and min(math.dist(_mid(p), old), math.dist(_mid(p), new_mid)) < 1.0]
        if len(hits) != 1:
            raise ValueError(f"powisle_ground: {len(hits)} zebras found at {old}, 1 expected")
        hits[0]["p"] = [line[0][0], line[0][1], line[1][0], line[1][1]]


def _seg_dist(px, pz, a, b, c, e):
    dx, dz = c - a, e - b
    ll = dx * dx + dz * dz or 1.0
    u = max(0.0, min(1.0, ((px - a) * dx + (pz - b) * dz) / ll))
    return math.hypot(px - a - u * dx, pz - b - u * dz)


def _near(q, j, x, z, reach):
    """True when the segment q[j..j+3]'s box comes within reach of (x, z)."""
    return (min(q[j], q[j + 2]) - reach <= x <= max(q[j], q[j + 2]) + reach
            and min(q[j + 1], q[j + 3]) - reach <= z <= max(q[j + 1], q[j + 3]) + reach)


def _inside(q, x, z):
    hit = False
    n = len(q) // 2
    for i in range(n):
        ax, az, bx, bz = q[2 * i], q[2 * i + 1], q[2 * ((i + 1) % n)], q[2 * ((i + 1) % n) + 1]
        if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
            hit = not hit
    return hit


def _clear_of_lanes(out, x, z, reach=40.0):
    """Metres from (x, z) to the nearest carriageway (road strip or `carriage` polygon) or cycle
    path edge; 0 inside a carriageway, inf when none is within reach."""
    best = math.inf
    for key in ("roads", "paths"):
        for r in out.get(key, []):
            if key == "paths" and r.get("k") != "cycle":
                continue
            q = r.get("p", [])
            half = float(r.get("w", 3.0)) * 0.5
            for j in range(0, len(q) - 3, 2):
                if _near(q, j, x, z, reach + half):
                    best = min(best, _seg_dist(x, z, q[j], q[j + 1], q[j + 2], q[j + 3]) - half)
    for c in out.get("carriage", []):
        q = c.get("p", [])
        if len(q) < 6:
            continue
        ring = q + q[:2]
        near = False
        for j in range(0, len(ring) - 3, 2):
            if _near(ring, j, x, z, reach):
                near = True
                best = min(best, _seg_dist(x, z, ring[j], ring[j + 1], ring[j + 2], ring[j + 3]))
        if near and _inside(q, x, z):
            return 0.0
    return best


def _drawn_scale(out, i):
    """trees3d_crown's drawn crown scale for the tree at trees3d[i] (1 when none)."""
    crowns = out.get("trees3d_crown", [])
    return crowns[i // 6] / 100.0 if i // 6 < len(crowns) else 1.0


def _grow_trees(out):
    """Grows the young trees (crown sizes with them) as far as TREE_TO, but no drawn crown past
    CROWN_GAP short of a carriageway or cycle path (the audit: a grown crown over a lane). Grows
    from the scanned sizes in TREES_KEY when a tree was grown before."""
    t = out.get("trees3d", [])
    scanned = {(round(r[0], 2), round(r[1], 2)): r for r in out.get(TREES_KEY, [])}
    if out.get(STAMP) not in (None, VERSION) and not scanned and out.get(STAMP, 0) >= 3:
        raise ValueError("powisle_ground: the map holds trees grown by an older version without "
                         "their scanned sizes; bake it from raw (tools/bake_osm.py)")
    record = []
    x0, x1, z0, z1 = TREE_BOX
    grown = 0
    for i in range(0, len(t) - 5, 6):
        if not (x0 < t[i] < x1 and z0 < t[i + 1] < z1):
            continue
        key = (round(t[i], 2), round(t[i + 1], 2))
        if key in scanned:
            t[i + 2], t[i + 3], t[i + 4] = scanned[key][2], scanned[key][3], scanned[key][4]
        if t[i + 2] >= TREE_MIN:
            continue
        room = _clear_of_lanes(out, t[i], t[i + 1]) - CROWN_GAP
        k = min(TREE_TO / t[i + 2], room / max(t[i + 3] * _drawn_scale(out, i), 0.1))
        if k <= 1.0:
            continue
        record.append([t[i], t[i + 1], t[i + 2], t[i + 3], t[i + 4]])
        t[i + 2] = round(t[i + 2] * k, 2)
        t[i + 3] = round(t[i + 3] * k, 2)
        t[i + 4] = round(t[i + 4] * k, 2)
        grown += 1
    out[TREES_KEY] = record
    return grown


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not any(p.get("k") == "cycle" and math.dist(_first(p), GREY_PATHS[0]) < MATCH
               for p in out.get("paths", [])):
        return "powisle_ground: the place is not in this map, nothing done"
    surfaces = out.setdefault("surfaces", [])
    symbols = out.setdefault("symbols", [])
    at = next((i for i, s in enumerate(surfaces) if s.get(TAG)), len(surfaces))
    surfaces[:] = [s for s in surfaces if not s.get(TAG)]
    surfaces.insert(min(at, len(surfaces)), {"k": "paving", "p": [v for pt in PAVING for v in pt], "tone": SLAB, TAG: 1})
    symbols[:] = [m for m in symbols if not m.get(TAG)]
    for (x, z), (dx, dz) in BIKES:
        symbols.append({"k": "bike", "x": x, "z": z, "d": [dx, dz], "on": "pw-path", TAG: 1})
    trimmed = _trim_ballast(out)
    _square_zebra(out)
    grown = _grow_trees(out)
    toned = 0
    for p in out.get("paths", []):
        if p.get("k") == "cycle" and any(math.dist(_first(p), g) < MATCH for g in GREY_PATHS):
            p["tone"] = ASPHALT
            toned += 1
    if toned != len(GREY_PATHS):
        raise ValueError(f"powisle_ground: {toned} of {len(GREY_PATHS)} cycle paths found")
    for p in out.get("paths", []):
        if p.get("k") == "foot":
            pts = p["p"]
            keep = [v for i in range(0, len(pts) - 1, 2) for v in (pts[i], pts[i + 1])
                    if not any(math.dist((pts[i], pts[i + 1]), c) < MATCH for c in HOUSE_CORNERS)]
            if len(keep) >= 4:
                p["p"] = keep
    flat = 0
    for p in out.get("paths", []):
        if p.get("k") == "foot" and any(math.dist(_first(p), g) < MATCH for g in FLAT_PATHS):
            p["tone"] = ASPHALT
            p["flat"] = 1
            flat += 1
    if flat != len(FLAT_PATHS):
        raise ValueError(f"powisle_ground: {flat} of {len(FLAT_PATHS)} walks found")
    out[STAMP] = VERSION
    return f"1 paved area, {toned} cycle paths toned grey, {len(BIKES)} bikes, {trimmed} ballast points pulled to the track, {grown} young trees grown"


def check(out):
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out.get("surfaces", []) if s.get(TAG)) != 1:
        return "the paved area is missing or doubled"
    grey = [p for p in out.get("paths", []) if p.get("k") == "cycle" and p.get("tone") == ASPHALT
            and any(math.dist(_first(p), g) < MATCH for g in GREY_PATHS)]
    if len(grey) != len(GREY_PATHS):
        return "a cycle path lost its grey tone"
    if sum(1 for p in out.get("paths", []) if p.get("k") == "foot" and p.get("flat") == 1
           and any(math.dist(_first(p), g) < MATCH for g in FLAT_PATHS)) != len(FLAT_PATHS):
        return "the grey walk by the east tower lost its tone"
    if any(p.get("k") == "foot" and any(math.dist((p["p"][i], p["p"][i + 1]), c) < MATCH
           for i in range(0, len(p["p"]) - 1, 2) for c in HOUSE_CORNERS) for p in out.get("paths", [])):
        return "a footway still runs through the south-west viaduct house"
    if not all(any(p.get("k") == "zebra" and p.get("p") == [z[0][0], z[0][1], z[1][0], z[1][1]]
               for p in out.get("paths", [])) for z in (ZEBRA, ZEBRA2)):
        return "the slip-road zebra is not square across the slip"
    t = out.get("trees3d", [])
    at = {(round(t[i], 2), round(t[i + 1], 2)): i for i in range(0, len(t) - 5, 6)}
    for x, z, h, r, _ch in out.get(TREES_KEY, []):
        i = at.get((round(x, 2), round(z, 2)))
        if i is None or t[i + 2] <= h:
            return "a grown tree is missing or back at its scanned size"
        if t[i + 3] * _drawn_scale(out, i) > _clear_of_lanes(out, x, z) - CROWN_GAP + 0.01:
            return f"the grown crown at ({x}, {z}) reaches within {CROWN_GAP} m of a lane"
    x0, x1, z0, z1 = TREE_BOX
    for i in range(0, len(t) - 5, 6):
        if x0 < t[i] < x1 and z0 < t[i + 1] < z1 and t[i + 2] < TREE_MIN:
            room = _clear_of_lanes(out, t[i], t[i + 1]) - CROWN_GAP
            if room > t[i + 3] * _drawn_scale(out, i) * 1.01:
                return "a young tree in the reel's frame is still a toy"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("powisle_ground: " + (err or "OK"))
        return 1 if err else 0
    print("powisle_ground: " + apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
