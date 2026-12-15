#!/usr/bin/env python3
"""Lay Plac Bankowy's car park bay paint, hatched borders, edge lines and junction arrows on the baked map.

    python3 -I tools/bankowy_ground.py [MAP_DIR] [--check]

MAP_DIR defaults to game/map. Apply once to centrum.json, or use --check to verify
the stamped markings without writing. bake_osm calls apply(out) next to centralna_ground.
All coordinates come from the Plac Bankowy 3D Tiles top view (refs/bankowy_area/3dtiles/bankowy_area_top.png)
and Street View inside the car park; roads, tram tracks and lane graphs stay untouched.
Standard library only.
"""
import json
import math
from pathlib import Path
import sys

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parent

STAMP = "bankowy_ground"
VERSION = 1
TAG = "bankowy_carpark"

# Local frame aligned with Plac Bankowy's car park aisles (road[7665] west aisle, road[7663] east aisle):
# origin at north end of west aisle (-1466.9, -951.8); s runs NNW->SSE along the aisle (+0.500, +0.866),
# t runs WSW->ENE across the car park toward the carriageway (+0.866, -0.500).
ORIGIN = (-1466.9, -951.8)
AXIS_S = (0.500, 0.866)
AXIS_T = (0.866, -0.500)


def pt(s, t):
    x = ORIGIN[0] + s * AXIS_S[0] + t * AXIS_T[0]
    z = ORIGIN[1] + s * AXIS_S[1] + t * AXIS_T[1]
    return (round(x, 2), round(z, 2))


def flat(pts):
    return [v for p in pts for v in p]


def bay_row(s0, s1, t_back, t_front, step=2.55):
    """Return `parking_bay` lines: back line plus perpendicular bay dividers every `step` m."""
    lines = [{"k": "parking_bay", "p": flat([pt(s0, t_back), pt(s1, t_back)]), "src": TAG}]
    n = max(1, int(round((s1 - s0) / step)))
    ds = (s1 - s0) / n
    for i in range(n + 1):
        s = s0 + i * ds
        lines.append({"k": "parking_bay", "p": flat([pt(s, t_back), pt(s, t_front)]), "src": TAG})
    return lines


def hatch_strip(p0, p1, p2, p3, step=1.8):
    """Hatched border strip between edge (p0->p1) and edge (p2->p3): outline edge + diagonal stripes."""
    lines = [
        {"k": "edge", "p": flat([p0, p1]), "src": TAG},
        {"k": "edge", "p": flat([p2, p3]), "src": TAG},
    ]
    length = math.hypot(p1[0] - p0[0], p1[1] - p0[1])
    n = max(2, int(length / step))
    for i in range(1, n):
        u0 = i / n
        u1 = min(1.0, (i + 0.7) / n)
        a = (round(p0[0] + (p1[0] - p0[0]) * u0, 2), round(p0[1] + (p1[1] - p0[1]) * u0, 2))
        b = (round(p2[0] + (p3[0] - p2[0]) * u1, 2), round(p2[1] + (p3[1] - p2[1]) * u1, 2))
        lines.append({"k": "stripe", "p": flat([a, b]), "src": TAG})
    return lines


def hatch_triangle(apex, b0, b1, step=1.6):
    """Hatched triangular traffic island: solid perimeter edge + interior stripes."""
    lines = [
        {"k": "edge", "p": flat([apex, b0, b1, apex]), "src": TAG},
    ]
    length = max(math.hypot(b0[0] - apex[0], b0[1] - apex[1]), math.hypot(b1[0] - apex[0], b1[1] - apex[1]))
    n = max(2, int(length / step))
    for i in range(1, n):
        u = i / n
        a = (round(apex[0] + (b0[0] - apex[0]) * u, 2), round(apex[1] + (b0[1] - apex[1]) * u, 2))
        b = (round(apex[0] + (b1[0] - apex[0]) * u, 2), round(apex[1] + (b1[1] - apex[1]) * u, 2))
        lines.append({"k": "stripe", "p": flat([a, b]), "src": TAG})
    return lines


def build_features():
    """Return (markings, symbols) for Plac Bankowy car park and adjacent junctions."""
    marks = []
    # 1. West row of diagonal bays (along west side of west aisle road[7665], t = -7.6 .. -3.0)
    marks += bay_row(2.0, 35.15, -7.5, -2.9, 2.55)
    # 2. Central double back-to-back rows (between west aisle t=0 and east aisle t=14.8),
    #    split cleanly at cross-aisle road[7664] (s = 28.5 .. 34.5).
    #    North double block: s = 0.0 .. 26.5, spine at t = 7.4 (west t 2.8..7.4, east t 7.4..12.0)
    marks += bay_row(0.0, 26.5, 7.4, 2.8, 2.55)
    marks += bay_row(0.0, 26.5, 7.4, 12.0, 2.55)
    #    South double block: s = 35.5 .. 48.25, spine at t = 7.4 (west t 3.0..7.4, east t 7.4..12.0)
    marks += bay_row(35.5, 48.25, 7.4, 3.0, 2.55)
    marks += bay_row(35.5, 48.25, 7.4, 12.0, 2.55)
    # 3. East outer row (east side of east aisle road[7663] t=14.8, bays t = 17.3 .. 21.8, s = 8.0 .. 33.5)
    marks += bay_row(8.0, 33.5, 21.8, 17.3, 2.55)
    # 4. Słowacki monument row at north end of car park (s = -17.5 .. -12.8, t = -7.5 .. 7.8)
    marks.append({"k": "parking_bay", "p": flat([pt(-17.4, -7.2), pt(-17.4, 7.8)]), "src": TAG})
    for k in range(7):
        tk = -7.2 + k * 2.5
        marks.append({"k": "parking_bay", "p": flat([pt(-17.4, tk), pt(-12.8, tk)]), "src": TAG})
    # 5. White edge lines & hatched zebra border separating the car park from Plac Bankowy carriageway
    marks += hatch_strip(pt(-4.0, 22.8), pt(40.0, 23.0), pt(-4.0, 25.0), pt(40.0, 25.4), 1.9)
    #    Curved white perimeter edge line around south loop of the car park toward Elektoralna
    marks.append({"k": "edge", "p": flat([
        pt(40.0, 23.0), pt(47.0, 21.2), pt(51.5, 16.5), pt(52.5, 9.5), pt(49.5, 3.0)
    ]), "src": TAG})
    #    North hatched gore separating car park entry from Plac Bankowy southbound lane
    marks += hatch_triangle(pt(-18.0, 14.5), pt(-4.0, 22.8), pt(-4.0, 18.2), 1.7)
    # 6. Hatched triangular islands at the junctions with Senatorska and Elektoralna (bankowy_area_top.png)
    #    Elektoralna south-west nose between car park exit and southbound carriageway
    marks += hatch_triangle((-1432.5, -906.8), (-1423.8, -912.0), (-1427.5, -916.2), 1.5)
    #    Senatorska east junction triangular gore (southbound/eastbound split)
    marks += hatch_triangle((-1414.5, -935.5), (-1403.5, -927.0), (-1408.5, -923.5), 1.5)
    #    Northbound/southbound median hatched tip south of Bankowy
    marks += hatch_triangle((-1406.0, -915.0), (-1398.5, -907.5), (-1403.5, -904.5), 1.5)

    # 7. Turn arrows on Plac Bankowy southbound, northbound and Elektoralna approaches
    sb = [0.64, 0.77]   # southbound Plac Bankowy direction (towards Marszałkowska)
    nb = [-0.64, -0.77] # northbound Plac Bankowy direction (towards Solidarności)
    el = [0.87, -0.50]  # eastbound Elektoralna approaching Plac Bankowy
    symbols = [
        # Southbound lanes approaching Elektoralna / Senatorska
        {"k": "arrow", "t": "R", "x": -1434.2, "z": -944.0, "d": sb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1431.4, "z": -946.2, "d": sb, "src": TAG},
        {"k": "arrow", "t": "LT", "x": -1428.5, "z": -948.4, "d": sb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1447.8, "z": -967.0, "d": sb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1445.0, "z": -969.2, "d": sb, "src": TAG},
        # Northbound lanes along Plac Bankowy east side
        {"k": "arrow", "t": "L", "x": -1416.2, "z": -955.0, "d": nb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1413.4, "z": -957.2, "d": nb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1410.6, "z": -959.4, "d": nb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1432.0, "z": -976.5, "d": nb, "src": TAG},
        # Elektoralna eastbound approaching Plac Bankowy
        {"k": "arrow", "t": "R", "x": -1427.5, "z": -906.2, "d": el, "src": TAG},
        {"k": "arrow", "t": "LT", "x": -1429.2, "z": -909.0, "d": el, "src": TAG},
    ]
    return marks, symbols


def build_parked_cars():
    """Return authored parked car rows [x, z, yaw, paint_index] aligned with the bays.

    Mix of colours from Models.PARKED_PAINT: mostly dark (3, 6, 2) and white/silver (0, 9, 1),
    a few blues (4, 5), green (8), and a warm yellow-sand vehicle (7) near the south end.
    """
    # Perpendicular to AXIS_S (+0.500, +0.866): yaw = -1.04 faces WSW, yaw = +2.10 faces ENE.
    # Słowacki row faces SSE/NNW: yaw = 0.52 / -2.62.
    yaw_w = -1.04
    yaw_e = 2.10
    yaw_s = 0.52
    cars = []
    # Mix sequence (darks 3,6,2; whites/silvers 0,9,1; blues 4,5; green 8)
    mix = [3, 0, 6, 9, 2, 1, 4, 3, 9, 5, 6, 0, 3, 1, 2, 8, 9, 4, 3, 0, 6, 2, 5, 9]
    idx = 0

    def add(s, t, yaw, paint=None):
        nonlocal idx
        p = pt(s, t)
        c = paint if paint is not None else mix[idx % len(mix)]
        idx += 1
        cars.append([round(p[0], 1), round(p[1], 1), yaw, c])

    # 1. West row (12 cars along t = -5.2, replacing/expanding the old 8 cars with realistic gaps)
    for k in [0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12]:
        add(2.0 + (k + 0.5) * 2.55, -5.2, yaw_w)
    # 2a. Central north double row (west side t = 5.1, east side t = 9.7; 9+9 = 18 cars)
    for k in [0, 1, 2, 3, 5, 6, 7, 8, 9]:
        add(0.0 + (k + 0.5) * 2.55, 5.1, yaw_w)
    for k in [0, 1, 3, 4, 5, 6, 7, 8, 9]:
        add(0.0 + (k + 0.5) * 2.55, 9.7, yaw_e)
    # 2b. Central south double row (west side t = 5.2, east side t = 9.7; 4+5 = 9 cars, yellow van near south end!)
    for k in [0, 1, 2, 4]:
        add(35.5 + (k + 0.5) * 2.55, 5.2, yaw_w)
    for k in [0, 1, 2, 3, 4]:
        paint = 7 if k == 4 else None  # warm yellow-sand van/car near the south end (3D Tiles top view)
        add(35.5 + (k + 0.5) * 2.55, 9.7, yaw_e, paint)
    # 3. East outer row (east of east aisle, t = 19.5; 8 cars cleanly inside hatched border)
    for k in [0, 1, 2, 4, 5, 6, 7, 9]:
        add(8.0 + (k + 0.5) * 2.55, 19.5, yaw_e)
    # 4. Słowacki monument row (north end along monument edge, s = -15.1; 5 cars)
    for k in [0, 1, 2, 4, 5]:
        add(-15.1, -7.2 + (k + 0.5) * 2.5, yaw_s)
    return cars


def apply(data):
    """Idempotently replace this script's markings and symbols on `data`."""
    marks, syms = build_features()
    old_m = [m for m in data.get("markings", []) if m.get("src") != TAG]
    old_s = [s for s in data.get("symbols", []) if s.get("src") != TAG]
    data["markings"] = old_m + marks
    data["symbols"] = old_s + syms
    data[STAMP] = VERSION
    return f"{len(marks)} markings, {len(syms)} symbols"


def main(argv):
    check = "--check" in argv
    args = [a for a in argv if not a.startswith("-")]
    map_dir = Path(args[0]) if args else ROOT / "game" / "map"
    path = map_dir / "centrum.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    if check:
        marks, syms = build_features()
        got_m = [m for m in data.get("markings", []) if m.get("src") == TAG]
        got_s = [s for s in data.get("symbols", []) if s.get("src") == TAG]
        ok = data.get(STAMP) == VERSION and got_m == marks and got_s == syms
        print(f"bankowy_ground: {'OK' if ok else 'FAIL'} ({len(got_m)} markings, {len(got_s)} symbols)")
        return 0 if ok else 1
    note = apply(data)
    path.write_text(json.dumps(data, separators=(",", ":")), encoding="utf-8")
    print(f"bankowy_ground: {note}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
