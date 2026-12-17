#!/usr/bin/env python3
"""Lay Plac Bankowy's car park bay paint, hatched borders, edge lines and junction arrows on the baked map.

    python3 -I tools/bankowy_ground.py [MAP_DIR] [--check]

MAP_DIR defaults to game/map. Apply once to centrum.json, or use --check to verify
the stamped markings without writing. bake_osm calls apply(out) next to centralna_ground.
All coordinates come from the Plac Bankowy 3D Tiles top view (refs/bankowy_area/3dtiles/bankowy_area_top.png)
and Street View inside the car park. Roads and tram tracks stay untouched. The 11 arrows are read by
tools/lane_links.py as turn:lanes, so this pass runs BEFORE it (bake_osm.py, check_post_passes.py): three
Plac Bankowy lane edges (1703, 2031, 3046) thereby get turn codes `tl`, and edge 2031's custom link `lk` is
recomputed from them.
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
    # 1. West row of diagonal bays (along west side of west aisle road[7665], t = -7.2 .. -2.8)
    marks += bay_row(2.5, 33.1, -7.2, -2.8, 2.55)
    # 2. Central double back-to-back rows (between west aisle t=0 and east aisle t=14.8),
    #    clear of center island areas[9465] and south curved island areas[9466].
    #    Main double block: s = 0.0 .. 25.5, spine at t = 7.4 (west t 2.8..7.4, east t 7.4..12.0)
    marks += bay_row(0.0, 25.5, 7.4, 2.8, 2.55)
    marks += bay_row(0.0, 25.5, 7.4, 12.0, 2.55)
    #    South-east end bays tucked cleanly on the south asphalt loop around areas[9466]
    marks += bay_row(36.0, 46.2, 16.5, 12.2, 2.55)
    # 3. East outer row (east side of east aisle road[7663] t=14.8, cleanly on asphalt s=22..34.75)
    marks += bay_row(22.0, 34.75, 20.4, 16.2, 2.55)
    # 4. Słowacki monument row at north end of car park (cleanly on paved apron, s = -16.5..-12.0)
    marks.append({"k": "parking_bay", "p": flat([pt(-16.5, -3.5), pt(-16.5, 9.0)]), "src": TAG})
    for k in range(6):
        tk = -3.5 + k * 2.5
        marks.append({"k": "parking_bay", "p": flat([pt(-16.5, tk), pt(-12.0, tk)]), "src": TAG})
    # 5. White edge lines & hatched zebra border separating the car park from Plac Bankowy carriageway
    marks += hatch_strip(pt(-4.0, 21.8), pt(39.0, 21.8), pt(-4.0, 23.3), pt(39.0, 23.4), 1.9)
    #    Curved white perimeter edge line around south loop of the car park toward Elektoralna
    marks.append({"k": "edge", "p": flat([
        pt(39.0, 21.8), pt(46.0, 20.4), pt(50.5, 16.0), pt(51.8, 9.5), pt(49.5, 3.0)
    ]), "src": TAG})
    #    North hatched gore separating car park entry from Plac Bankowy southbound lane
    marks += hatch_triangle(pt(-18.0, 14.5), pt(-4.0, 21.8), pt(-4.0, 17.6), 1.7)
    # 6. Hatched triangular islands at the junctions with Senatorska and Elektoralna (bankowy_area_top.png)
    marks += hatch_triangle((-1432.5, -909.2), (-1424.0, -914.0), (-1427.8, -918.2), 1.5)
    marks += hatch_triangle((-1414.5, -935.5), (-1403.5, -927.0), (-1408.5, -923.5), 1.5)
    marks += hatch_triangle((-1406.0, -915.0), (-1398.5, -907.5), (-1403.5, -904.5), 1.5)

    # 7. Turn arrows on Plac Bankowy southbound, northbound and Elektoralna approaches
    sb = [0.64, 0.77]   # southbound Plac Bankowy direction (towards Marszałkowska)
    nb = [-0.64, -0.77] # northbound Plac Bankowy direction (towards Solidarności)
    el = [0.87, -0.50]  # eastbound Elektoralna approaching Plac Bankowy
    symbols = [
        {"k": "arrow", "t": "R", "x": -1432.31, "z": -944.74, "d": sb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1429.74, "z": -946.74, "d": sb, "src": TAG},
        {"k": "arrow", "t": "LT", "x": -1426.2, "z": -949.6, "d": sb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1444.0, "z": -969.21, "d": sb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1442.4, "z": -970.4, "d": sb, "src": TAG},
        {"k": "arrow", "t": "L", "x": -1415.87, "z": -955.25, "d": nb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1413.4, "z": -957.2, "d": nb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1410.6, "z": -959.4, "d": nb, "src": TAG},
        {"k": "arrow", "t": "T", "x": -1432.0, "z": -976.5, "d": nb, "src": TAG},
        {"k": "arrow", "t": "R", "x": -1427.0, "z": -904.6, "d": el, "src": TAG},
        {"k": "arrow", "t": "LT", "x": -1428.8, "z": -907.4, "d": el, "src": TAG},
    ]
    return marks, symbols


def build_parked_cars():
    """Return authored parked car rows [x, z, yaw, paint_index] aligned with the bays.

    Mix of colours from Models.PARKED_PAINT: mostly dark (3, 6, 2) and white/silver (0, 9, 1),
    a few blues (4, 5), green (8), and a warm yellow-sand vehicle (7) near the south end.
    All positions sit cleanly on asphalt/paving, outside grass islands and carriageways.
    """
    yaw_w = -1.04
    yaw_e = 2.10
    yaw_s = 0.52
    cars = []
    mix = [3, 0, 6, 9, 2, 1, 4, 3, 9, 5, 6, 0, 3, 1, 2, 8, 9, 4, 3, 0, 6, 2, 5, 9]
    idx = 0

    def add(s, t, yaw, paint=None):
        nonlocal idx
        p = pt(s, t)
        c = paint if paint is not None else mix[idx % len(mix)]
        idx += 1
        cars.append([round(p[0], 1), round(p[1], 1), yaw, c])

    # 1. West row (11 cars along t = -5.0, replacing the old 8 cars with realistic fill)
    for k in [0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11]:
        add(2.5 + (k + 0.5) * 2.55, -5.0, yaw_w)
    # 2a. Central north double row (west side t = 5.1, east side t = 9.7; 9+9 = 18 cars)
    for k in [0, 1, 2, 3, 5, 6, 7, 8, 9]:
        add(0.0 + (k + 0.5) * 2.55, 5.1, yaw_w)
    for k in [0, 1, 3, 4, 5, 6, 7, 8, 9]:
        add(0.0 + (k + 0.5) * 2.55, 9.7, yaw_e)
    # 2b. South-east end row (4 cars cleanly on south asphalt east of areas[9466], yellow van near south end!)
    for k in [0, 1, 2, 3]:
        paint = 7 if k == 3 else None  # warm yellow-sand van/car near the south end
        add(36.0 + (k + 0.5) * 2.55, 14.3, yaw_e, paint)
    # 3. East outer row (5 cars cleanly on asphalt east of east aisle, s = 22..34.75)
    for k in [0, 1, 2, 3, 4]:
        add(22.0 + (k + 0.5) * 2.55, 18.3, yaw_e)
    # 4. Słowacki monument row (5 cars cleanly along monument paved edge)
    for k in [0, 1, 2, 3, 4]:
        add(-14.2, -3.5 + (k + 0.5) * 2.5, yaw_s)
    return cars


def _cross(a, b, c, e):
    def o(p, q, r):
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
    return o(a, b, c) * o(a, b, e) < 0 and o(c, e, a) * o(c, e, b) < 0


def trim_to_kerbs(marks, kerbs, gap=0.4):
    """Edge lines never run over a kerb (road_smooth's edge-lines-across-kerbs ratchet): a segment
    that crosses a kerb is cut there and each half stops `gap` m short of it."""
    ks = []
    for k in kerbs:
        q = k["p"]
        pts = [(q[i], q[i + 1]) for i in range(0, len(q) - 1, 2)]
        ks += list(zip(pts, pts[1:]))
    out = []
    for m in marks:
        if m["k"] != "edge":
            out.append(m)
            continue
        q = m["p"]
        pts = [(q[i], q[i + 1]) for i in range(0, len(q) - 1, 2)]
        cur = [pts[0]]
        for a, b in zip(pts, pts[1:]):
            hit = None
            for c, e in ks:
                if _cross(a, b, c, e):
                    ux, uz = e[0] - c[0], e[1] - c[1]
                    dx, dz = b[0] - a[0], b[1] - a[1]
                    den = dx * uz - dz * ux
                    if abs(den) < 1e-9:
                        continue
                    t = ((c[0] - a[0]) * uz - (c[1] - a[1]) * ux) / den
                    hit = t if hit is None else min(hit, t)
            if hit is None:
                cur.append(b)
                continue
            L = math.hypot(b[0] - a[0], b[1] - a[1])
            t0, t1 = max(0.0, hit - gap / L), min(1.0, hit + gap / L)
            cur.append((round(a[0] + (b[0] - a[0]) * t0, 2), round(a[1] + (b[1] - a[1]) * t0, 2)))
            if len(cur) > 1:
                out.append({"k": "edge", "p": flat(cur), "src": TAG})
            cur = [(round(a[0] + (b[0] - a[0]) * t1, 2), round(a[1] + (b[1] - a[1]) * t1, 2)), b]
        if len(cur) > 1:
            out.append({"k": "edge", "p": flat(cur), "src": TAG})
    return out


def _replace_tagged(items, new):
    """`items` without this script's rows, `new` put where the old rows began (the end on a first
    run), so a later pass that appends rows never makes this one reorder the list."""
    at = next((i for i, x in enumerate(items) if x.get("src") == TAG), len(items))
    before = [x for x in items[:at] if x.get("src") != TAG]
    after = [x for x in items[at:] if x.get("src") != TAG]
    return before + new + after


def apply(data):
    """Idempotently replace this script's markings and symbols on `data`."""
    marks, syms = build_features()
    marks = trim_to_kerbs(marks, data.get("kerbs", []))
    data["markings"] = _replace_tagged(data.get("markings", []), marks)
    data["symbols"] = _replace_tagged(data.get("symbols", []), syms)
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
        marks = trim_to_kerbs(marks, data.get("kerbs", []))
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
