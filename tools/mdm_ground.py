#!/usr/bin/env python3
"""The Plac Konstytucji (MDM) car park as the real one is laid out (F, 2026-12-14: "model it properly,
it's unclear where you can drive"; build 23).

    python3 -I tools/mdm_ground.py [MAP_DIR] [--check]     (rewrites MAP_DIR/centrum.json in place)
    python3 -I tools/mdm_ground.py --cars                  (rewrites the cars in road_objects.json)

Evidence (Google 3D Tiles top view and eight orbits of 2026-12-14, local refs/mdm_parking/ only):
the car park is the long kerbed island between Marszałkowska's west roadway and the tram tracks,
OpenStreetMap's way/5477501, about 130 m long. One aisle runs up its middle with a row of angled
bays on each side, nose in to the kerbs, the west row following the roadway's curve; at the wide
south end a back-to-back block stands in the middle; the only way in is from the square at the
south end, between the stone bollards by the candelabras. It is packed all day. There is no
fence: the kerbs and the bollards are its edge. The lot bake drew it as straight rows across the
island (tools/bake_lots.py) with a handful of cars, so it read as a grey field with no way in.

What this does on the finished map data (bake_osm.py calls `apply(out)`; check_post_passes.py
re-runs it), every item tagged so a second run first takes out its own:
- GROUND: the island (OSM's outline) as one `parking` surface in the real lot's paler asphalt;
- BAYS: `parking_bay` dividers for the two angled rows and the middle block;
- KERBS: `lotkerb` lines along the island's tram side and north end, where no street kerb runs.
The lot bake leaves the island alone (game/data/ground_skip.json `mdm_island`), so this pass is the
car park's one owner. Its cars are hand-kept bays: road_objects.json point_fixes `mdm_carpark`
(object_fixes.apply_point_fixes puts them in `parked` and `parked_authored`), written from CARS
below by `--cars`; `--check` fails when the two differ, a car overlaps another or leaves the island.
The square's bollards and parking meters stay in game/scripts/mdm_square.gd.
Standard library only, deterministic. Then run bake_lots (from tools/lot_candidates.json),
bake_sectors.py and bake_city.gd.
"""
import json
import math
from pathlib import Path
import sys

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parent
OVERRIDES = ROOT / "game" / "data" / "road_objects.json"

STAMP = "mdm_ground"
VERSION = 1
TAG = "mdm_carpark"   # markings' `src`
SURFACE_KEY = "mdm"   # the surface's own flag (not "dk": that key is a bridge deck index)
POINT_FIXES = "mdm_carpark"

# The island's frame: the lot bake's own for way/5477501. s runs north along the tram side (the
# island's straight east kerb), t east across it; (0, 0) lies on the square's north kerb.
ORIGIN = (-545.4227, 1366.782)
AXIS_S = (-0.338849, -0.940841)
AXIS_T = (0.940841, -0.338849)

# OpenStreetMap's outline of the island (lots.json way/5477501 in the frame): the straight tram
# side at t 44, the north end at s 131.8, the west kerb along the roadway's curve, the south edge
# by the bollards and the mouth to the square (t 20.4 to 26.6) down to its kerb at s 0.
ISLAND = [(13.0, 44.0), (131.8, 44.0), (131.9, 26.4), (77.1, 26.6), (67.3, 25.5), (57.3, 22.6),
          (29.0, 8.2), (17.4, 2.0), (15.1, 0.8), (12.7, 0.0), (12.7, 20.4), (4.9, 20.6), (2.6, 20.2),
          (0.0, 18.7), (0.1, 23.5), (0.1, 28.8), (0.8, 27.6), (1.9, 26.9), (2.9, 26.6), (13.0, 26.6)]
# The real car park's asphalt is a paler, more worn grey than the roadways round it (3D view).
TONE = "#8a8c8f"
# The west roadway's kerb (centrum.json kerbs, the island's west side) and the tram side.
WEST_KERB = [(15.1, 0.8), (17.4, 2.0), (29.0, 8.2), (57.3, 22.6), (67.3, 25.5), (77.1, 26.6), (140.7, 26.4)]
EAST_KERB = [(10.0, 44.0), (140.0, 44.0)]
# Angled bays, nose in to the kerb and leaning north, the way a car coming up the aisle from the
# square turns in (3D view: both rows lean the same way along the one aisle).
ANGLE = math.radians(70.0)
STALL_W = 2.5      # across the stall
STALL_L = 5.0      # divider length
KERB_GAP = 0.3     # the dividers start this far off the kerb
CAR_IN = 2.8       # a car's centre this far along the divider from the kerb end (its nose 0.6 m off)
# The aisles are OpenStreetMap's service ways on the island, drawn as asphalt roads: the main one
# (roads 744) up from the square's mouth at t 23.4, bending east to the island's middle (t 35.7)
# by s 70, and two cross aisles at s 20.8 (roads 2825, the whole width) and s 37 (roads 2824,
# east of the main one). The rows keep off all three (check()).
WEST_ROW = (27.5, 129.5)   # s range of the west row, north of the s 20.8 cross aisle
EAST_ROW = (41.0, 129.5)   # north of the s 37 cross aisle
# Between the two cross aisles, east of the main one: two perpendicular rows back to back, the
# south one entered from the s 20.8 aisle (noses north), the north one from the s 37 aisle.
BLOCK_ROWS = [(23.3, 28.3, +1), (34.5, 29.5, -1)]   # (aisle edge s, back s, nose direction in s)
BLOCK_T = (29.0, 44.0)
# The entrance and the s 20.8 aisle stay clear; the bollard line by the candelabras (mdm_square.gd)
# runs at s 15.5.
SOUTH_CLEAR = 23.0
AISLE_CLEAR = 0.2  # a car keeps this far off an aisle's asphalt
# PARKED_FOOT (map_builder.gd): half width and half length.
CAR_HALF = (0.9, 2.1)
# The west row's south end lies by the junction of the Plac Konstytucji link road, whose lanes
# reach the island's kerb there: parked_thin's rules (no car in a lane, none within 1 m of a lane by
# a junction; verify step parkedthin) keep its bays south of this s empty, as they are paint only.
WEST_EMPTY_S = 54.0
# Empty bays (every n-th, offset by row) so the lot reads busy but real, not a pattern.
GAPS = {"w": (11, 4), "e": (9, 2), "b": (7, 5)}
PAINTS = [3, 0, 6, 9, 2, 1, 4, 3, 9, 5, 6, 0, 3, 1, 2, 8, 9, 4, 3, 0, 6, 2, 5, 9, 7, 1, 0, 3]
# The cars the map had on the island before (the generic lot cars), taken out for the bays.
OLD_CARS = [[-537.8, 1333.5], [-538.6, 1331.1], [-526.9, 1316.3], [-513.8, 1338.1], [-526.5, 1302.8],
            [-527.3, 1300.5], [-528.2, 1298.1], [-529.9, 1293.4], [-530.7, 1291.1]]


def pt(s, t):
    return (round(ORIGIN[0] + s * AXIS_S[0] + t * AXIS_T[0], 2),
            round(ORIGIN[1] + s * AXIS_S[1] + t * AXIS_T[1], 2))


def flat(pts):
    return [c for p in pts for c in pt(*p)]


def _walk(line, s0, s1, step):
    """Stations along polyline `line` (frame points, s rising) from where it crosses s0 to s1, every
    `step` m of its length: (point, unit tangent) pairs."""
    segs = []
    for a, b in zip(line, line[1:]):
        ln = math.dist(a, b)
        segs.append((a, b, ln))
    # length position of s on the line
    def at_s(s):
        acc = 0.0
        for a, b, ln in segs:
            if a[0] <= s <= b[0]:
                return acc + ln * (s - a[0]) / (b[0] - a[0])
            acc += ln
        raise ValueError(f"s {s} off the kerb")
    def at_len(d):
        acc = 0.0
        for a, b, ln in segs:
            if d <= acc + ln:
                u = (d - acc) / ln
                tan = ((b[0] - a[0]) / ln, (b[1] - a[1]) / ln)
                return (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u), tan
            acc += ln
        a, b, ln = segs[-1]
        return b, ((b[0] - a[0]) / ln, (b[1] - a[1]) / ln)
    d0, d1 = at_s(s0), at_s(s1)
    n = int((d1 - d0) / step)
    return [at_len(d0 + i * step) for i in range(n + 1)]


def angled_row(line, s_range, inward):
    """One angled row along a kerb: (dividers, cars), each car (s, t, nose_s, nose_t).
    `inward` is +1 when the lot lies on the +t side of the kerb (the west kerb), -1 otherwise."""
    step = STALL_W / math.sin(ANGLE)
    stations = _walk(line, s_range[0], s_range[1], step)
    dividers, cars = [], []
    sa, ca = math.sin(ANGLE), math.cos(ANGLE)

    def frame(p, tan):
        n = (-tan[1] * inward, tan[0] * inward)
        n = (n[0] / math.hypot(*n), n[1] / math.hypot(*n))
        # into the lot and back south: the divider's direction from the kerb
        d = (n[0] * sa - tan[0] * ca, n[1] * sa - tan[1] * ca)
        base = (p[0] + n[0] * KERB_GAP, p[1] + n[1] * KERB_GAP)
        return base, d

    for p, tan in stations:
        base, d = frame(p, tan)
        dividers.append([base, (base[0] + d[0] * STALL_L, base[1] + d[1] * STALL_L)])
    for (p0, t0), (p1, t1) in zip(stations, stations[1:]):
        mid = ((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2)
        tan = ((t0[0] + t1[0]) / 2, (t0[1] + t1[1]) / 2)
        base, d = frame(mid, tan)
        c = (base[0] + d[0] * CAR_IN, base[1] + d[1] * CAR_IN)
        cars.append((c[0], c[1], -d[0], -d[1]))
    return dividers, cars


def block():
    """The back-to-back block: (dividers, cars). Cars nose in from their aisle to the back line."""
    n = int(round((BLOCK_T[1] - BLOCK_T[0]) / STALL_W))
    dividers, cars = [], []
    for edge, back, nose in BLOCK_ROWS:
        dividers.append([(back, BLOCK_T[0]), (back, BLOCK_T[1])])
        dividers += [[(edge, BLOCK_T[0] + i * STALL_W), (back, BLOCK_T[0] + i * STALL_W)] for i in range(n)]
        for i in range(n):
            cars.append((back - nose * 2.5, BLOCK_T[0] + (i + 0.5) * STALL_W, float(nose), 0.0))
    return dividers, cars


def layout():
    """(dividers, cars by row) in the frame."""
    wd, wc = angled_row(WEST_KERB, WEST_ROW, +1)
    ed, ec = angled_row(EAST_KERB, EAST_ROW, -1)
    bd, bc = block()
    return wd + ed + bd, {"w": wc, "e": ec, "b": bc}


def _world_dir(ds, dt):
    return (ds * AXIS_S[0] + dt * AXIS_T[0], ds * AXIS_S[1] + dt * AXIS_T[1])


def build_cars():
    """The bays' cars as point-fix rows [x, z, yaw, paint]: a car's length runs along its local z
    and its nose is at -z (models.gd _parked_saloon), so a nose along (nx, nz) is yaw atan2(-nx, -nz)."""
    _, rows = layout()
    out = []
    k = 0
    for name in ("w", "e", "b"):
        every, offset = GAPS[name]
        for i, (s, t, ns, nt) in enumerate(rows[name]):
            if (i + offset) % every == 0 or (name == "w" and s < WEST_EMPTY_S):
                continue
            x, z = pt(s, t)
            nx, nz = _world_dir(ns, nt)
            out.append([x, z, round(math.atan2(-nx, -nz), 3), PAINTS[k % len(PAINTS)]])
            k += 1
    return out


def build_features():
    dividers, _ = layout()
    marks = [{"k": "parking_bay", "p": flat(line), "src": TAG} for line in dividers]
    marks.append({"k": "lotkerb", "p": flat([(SOUTH_CLEAR + 0.3, 44.0), (131.8, 44.0), (131.9, 26.4)]),
                  "src": TAG})
    surface = {"k": "parking", "p": flat(ISLAND), "tone": TONE, SURFACE_KEY: 1}
    return marks, surface


def _replace_tagged(items, new, tagged):
    """`items` without this pass's rows, `new` put where the old rows began (the end on a first run)."""
    at = next((i for i, x in enumerate(items) if tagged(x)), len(items))
    return [x for x in items[:at] if not tagged(x)] + new + [x for x in items[at:] if not tagged(x)]


def apply(data):
    """Idempotently lay this pass's surface and paint on `data`."""
    marks, surface = build_features()
    data["markings"] = _replace_tagged(data.get("markings", []), marks, lambda m: m.get("src") == TAG)
    data["surfaces"] = _replace_tagged(data.get("surfaces", []), [surface], lambda s: s.get(SURFACE_KEY))
    data[STAMP] = VERSION
    return f"{len(marks)} markings, 1 surface, {len(build_cars())} cars (point fixes {POINT_FIXES})"


def _inside(poly, x, z):
    hit = False
    n = len(poly)
    for i in range(n):
        (ax, az), (bx, bz) = poly[i], poly[(i + 1) % n]
        if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
            hit = not hit
    return hit


def _corners(car):
    x, z, yaw = car[:3]
    s, c = math.sin(yaw), math.cos(yaw)
    return [(x + lx * c + lz * s, z - lx * s + lz * c)
            for lx, lz in ((-CAR_HALF[0], -CAR_HALF[1]), (CAR_HALF[0], -CAR_HALF[1]),
                           (CAR_HALF[0], CAR_HALF[1]), (-CAR_HALF[0], CAR_HALF[1]))]


def _clearance(car, line):
    """The least distance from a car's footprint (corners and centre) to polyline `line` (flat x, z)."""
    q = list(zip(line[0::2], line[1::2]))
    best = math.inf
    for px, pz in _corners(car) + [(car[0], car[1])]:
        for (ax, az), (bx, bz) in zip(q, q[1:]):
            vx, vz = bx - ax, bz - az
            u = max(0.0, min(1.0, ((px - ax) * vx + (pz - az) * vz) / (vx * vx + vz * vz or 1.0)))
            best = min(best, math.hypot(px - ax - u * vx, pz - az - u * vz))
    return best


def _boxes_meet(a, b):
    ca, cb = _corners(a), _corners(b)
    for q in (ca, cb):
        for k in range(2):
            ex, ez = q[k + 1][0] - q[k][0], q[k + 1][1] - q[k][1]
            nx, nz = -ez, ex
            pa = [px * nx + pz * nz for px, pz in ca]
            pb = [px * nx + pz * nz for px, pz in cb]
            if max(pa) <= min(pb) or max(pb) <= min(pa):
                return False
    return True


def check(data, fixes):
    """None when the map and road_objects.json hold this pass as built, else the first problem."""
    marks, surface = build_features()
    if data.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if [m for m in data.get("markings", []) if m.get("src") == TAG] != marks:
        return "the bay paint differs from the pass"
    if [s for s in data.get("surfaces", []) if s.get(SURFACE_KEY)] != [surface]:
        return "the island's surface is missing, doubled or changed"
    cars = build_cars()
    area = fixes.get(POINT_FIXES, {})
    if area.get("parked") != cars or area.get("remove_parked") != OLD_CARS:
        return "road_objects.json point_fixes mdm_carpark differs from the pass (run --cars)"
    island = [pt(*p) for p in ISLAND]
    aisles = [r for r in data.get("roads", []) if r.get("k") == "service"
              and any(_inside(island, r["p"][i], r["p"][i + 1]) for i in range(0, len(r["p"]) - 1, 2))]
    if len(aisles) < 3:
        return f"the island has {len(aisles)} of its 3 service ways (the aisles the rows are laid along)"
    p = data.get("parked", [])
    have = {(p[i], p[i + 1]) for i in range(0, len(p) - 3, 4)}
    for car in cars:
        if (car[0], car[1]) not in have:
            return f"the car at ({car[0]}, {car[1]}) is not in the map's parked list"
        if not all(_inside(island, x, z) for x, z in _corners(car)):
            return f"the car at ({car[0]}, {car[1]}) stands off the island"
        s = (car[0] - ORIGIN[0]) * AXIS_S[0] + (car[1] - ORIGIN[1]) * AXIS_S[1]
        if s < SOUTH_CLEAR:
            return f"the car at ({car[0]}, {car[1]}) blocks the entrance"
        for road in aisles:
            if _clearance(car, road["p"]) < road["w"] / 2 + AISLE_CLEAR:
                return f"the car at ({car[0]}, {car[1]}) stands on an aisle (a service way on the island)"
    # Every car on the island, ours and any other row's, stands clear of every other.
    near = [(p[i], p[i + 1], p[i + 2]) for i in range(0, len(p) - 3, 4)
            if _inside(island, p[i], p[i + 1]) or math.dist((p[i], p[i + 1]), pt(70, 30)) < 90]
    mine = {(c[0], c[1]) for c in cars}
    for i, a in enumerate(near):
        for b in near[i + 1:]:
            if ((a[0], a[1]) in mine or (b[0], b[1]) in mine) and _boxes_meet(a, b):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
    for x, z in OLD_CARS:
        if (x, z) in have:
            return f"the old lot car at ({x}, {z}) is still on the island"
    return None


def write_cars():
    doc = json.loads(OVERRIDES.read_text(encoding="utf-8"))
    doc.setdefault("point_fixes", {})[POINT_FIXES] = {
        "source": "Plac Konstytucji car park (3D Tiles mdm_parking_top.png + orbits 2026-12-14, F 2026-12-14); "
                  "rows from tools/mdm_ground.py --cars",
        "remove_parked": OLD_CARS,
        "parked": build_cars(),
    }
    OVERRIDES.write_text(json.dumps(doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return len(build_cars())


def main(argv):
    if "--cars" in argv:
        print(f"mdm_ground: {write_cars()} cars written to {OVERRIDES.relative_to(ROOT)}")
        return 0
    args = [a for a in argv if not a.startswith("-")]
    map_dir = Path(args[0]) if args else ROOT / "game" / "map"
    path = map_dir / "centrum.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    if "--check" in argv:
        fixes = json.loads(OVERRIDES.read_text(encoding="utf-8")).get("point_fixes", {})
        err = check(data, fixes)
        print("mdm_ground: " + (err or "OK"))
        return 1 if err else 0
    note = apply(data)
    path.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print("mdm_ground: " + note)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
