#!/usr/bin/env python3
"""The left bank's boulevard from Most Świętokrzyski to the railway bridge, as it is since 2019: the
river's real edge, the green bank, the striped plaza by the Syrenka, the lawn behind the long steps.

    python3 -I tools/bulwar_syrenka_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/bulwar_syrenka_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (2026-12-23, local refs only): GUGiK's current orthophoto (0.11 m a pixel), its 1 m terrain
model and Mapillary panoramas of December 2025 and August 2026. Google's 3D Tiles still show the
building site there. OpenStreetMap maps the walls and paths well, but none of the ground between them,
so the bare ground's grey ran from the street to the water; and south of the water station it draws
the river's edge along the lower quay, where a green bank with riprap about 7 m wide lies in between.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool for a
baked map), every item tagged TAG so a second run first takes out its own:
- the water area's edge and the `shore` runs: the quay walls from the bridge to the water station's far
  end (`q`: map_builder.gd SUNKEN `bs_w_rows`, `bs_m_*` stand there, no granite edge), then the green
  bank's foot (`n`: a natural edge) to the railway bridge;
- `roads`: the living street over the plaza in the slabs' own tone;
- `areas`: the plaza's pale slabs with the dark bands across it, the garden's paving, the path along the
  steps' top, the lawn and the green bank; `sand`: the riprap at the bank's foot.
The steps, walls and quays themselves are map_builder.gd SUNKEN `bs_*` and the site `bulwar_syrenka`
(landmarks/river.gd). Standard library only, idempotent. Then bake_water.py, bake_sectors.py and
bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "bulwar_syrenka_ground"
VERSION = 1
TAG = "bs"

# The quay's foot, south-east to north-west (OSM's own line, kept): the water station's far end, the
# upper steps' end, the bridge.
QUAY = [(641.5, -656.6), (608.0, -697.4), (564.35, -748.22)]
# The green bank's foot, from the railway bridge to the quay (orthophoto): 18.3 m off the steps' top.
BANK = [(796.78, -454.79), (706.17, -578.84), (676.68, -619.22), (662.52, -638.6), (655.6, -645.6), (649.0, -652.4)]
# OSM's edge between them (along the lower quay): these water vertices go.
OLD_EDGE = [(738.6, -523.0), (686.2, -594.1), (651.7, -637.5), (638.6, -654.2)]
ON = 0.6

# The plaza: from the bridge to the garden, between the river wall and the Syrenka's basin.
PLAZA = [(552.3, -748.8), (522.5, -728.0), (538.5, -706.5), (541.0, -701.5), (546.5, -695.2), (556.0, -689.6),
         (565.5, -692.5), (574.5, -678.5), (577.0, -676.0), (584.0, -681.0), (599.7, -690.7)]
# Its bands run square to the river wall (A to B): [start, end] m in each PERIOD along the wall.
WALL_A, WALL_B = (536.45, -767.64), (602.0, -692.3)
PERIOD = 9.4
BANDS = [(0.0, 1.8, 1), (1.8, 4.7, 0), (4.7, 6.9, 1), (6.9, 9.4, 0)]
TONES = ["#c6c3bb", "#8b8e94"]
# The living street runs over the plaza on the same slabs (no asphalt there): its two ways' first points.
STREETS = [(533.8, -735.4), (581.8, -673.5)]
STREET_KIND = "living_street"
# The garden's pale paving, from the plaza to the lawn (the mapped beds lie over it).
GARDEN = [(599.7, -690.7), (606.0, -683.2), (609.0, -679.6), (616.5, -670.2), (641.4, -639.7), (643.0, -633.9),
          (640.0, -630.5), (626.0, -612.0), (619.0, -617.0), (606.0, -632.5), (590.0, -656.5), (577.0, -676.0),
          (584.0, -681.0)]
# The light path along the long steps' top, the lawn between it and the street, the bank below the quay.
TOP_PATH = [(643.44, -633.7), (782.0, -444.0), (778.45, -441.4), (639.9, -631.1)]
LAWN = [(647.89, -620.48), (775.07, -446.37), (735.6, -482.3), (710.9, -512.5), (627.0, -614.8), (640.0, -630.5)]
GREEN_BANK = [(638.6, -654.2), (652.8, -640.54), (791.37, -450.84), (797.67, -455.44), (677.5, -619.9), (663.4, -639.2),
              (656.3, -646.4), (649.6, -653.3), (641.5, -656.6)]
RIPRAP = [(795.24, -453.67), (675.1, -618.1), (661.0, -637.4), (654.3, -644.2), (649.0, -650.0), (649.8, -653.5),
          (656.5, -646.6), (663.6, -639.4), (677.7, -620.1), (797.67, -455.44)]


def _pairs(p):
    return [(p[i], p[i + 1]) for i in range(0, len(p) - 1, 2)]


def _flat(pts):
    return [round(v, 2) for q in pts for v in q]


def _near(q, pts, reach=ON):
    return any(math.dist(q, p) < reach for p in pts)


def _half(poly, o, n, sign):
    """`poly` on the side of the line through o where sign * (q - o).n >= 0 (Sutherland-Hodgman)."""
    out = []
    for i, b in enumerate(poly):
        a = poly[i - 1]
        da = sign * ((a[0] - o[0]) * n[0] + (a[1] - o[1]) * n[1])
        db = sign * ((b[0] - o[0]) * n[0] + (b[1] - o[1]) * n[1])
        if (da >= 0) != (db >= 0):
            t = da / (da - db)
            out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
        if db >= 0:
            out.append(b)
    return out


def _area(q):
    return abs(sum(q[i - 1][0] * q[i][1] - q[i][0] * q[i - 1][1] for i in range(len(q)))) / 2


def stripes():
    """The plaza's bands: [(polygon, tone index)], none over another."""
    length = math.dist(WALL_A, WALL_B)
    u = ((WALL_B[0] - WALL_A[0]) / length, (WALL_B[1] - WALL_A[1]) / length)
    along = [(q[0] - WALL_A[0]) * u[0] + (q[1] - WALL_A[1]) * u[1] for q in PLAZA]
    out = []
    k = math.floor(min(along) / PERIOD)
    while k * PERIOD < max(along):
        for s0, s1, tone in BANDS:
            a = (WALL_A[0] + u[0] * (k * PERIOD + s0), WALL_A[1] + u[1] * (k * PERIOD + s0))
            b = (WALL_A[0] + u[0] * (k * PERIOD + s1), WALL_A[1] + u[1] * (k * PERIOD + s1))
            piece = _half(_half(PLAZA, a, u, 1), b, u, -1)
            if len(piece) >= 3 and _area(piece) > 0.5:
                out.append((piece, tone))
        k += 1
    return out


def _surfaces():
    rows = [{"k": "plaza", "p": _flat(q), "tone": TONES[tone], TAG: 1} for q, tone in stripes()]
    rows += [{"k": "plaza", "p": _flat(q), "tone": TONES[0], TAG: 1} for q in (GARDEN, TOP_PATH)]
    rows += [{"k": "grass", "p": _flat(q), TAG: 1} for q in (LAWN, GREEN_BANK)]
    return rows


def _streets(out):
    return [r for r in out.get("roads", []) if r.get("k") == STREET_KIND and _near(_pairs(r["p"])[0], STREETS)
            and not _near(_pairs(r["p"])[-1], [(622.7, -611.3)])]


def _strip(items):
    at = next((i for i, x in enumerate(items) if x.get(TAG)), len(items))
    kept = [x for x in items if not x.get(TAG)]
    return kept, min(at, len(kept))


def _present(out):
    return any(a.get("k") == "water" and any(_near(q, OLD_EDGE + BANK) for q in _pairs(a["p"]))
               for a in out.get("areas", []))


def _river_edge(out):
    """The water's edge along the lower quay goes out to the bank's foot."""
    for a in out["areas"]:
        if a.get("k") != "water":
            continue
        pts = _pairs(a["p"])
        hit = [i for i, q in enumerate(pts) if _near(q, OLD_EDGE)]
        if not hit:
            continue
        if hit != list(range(hit[0], hit[0] + len(hit))) or not _near(pts[hit[-1] + 1], QUAY[:1]):
            raise ValueError(f"bulwar_syrenka_ground: the old edge is not one run up to the quay: {hit}")
        a["p"] = _flat(pts[:hit[0]] + BANK + pts[hit[-1] + 1:])


def _shores(out):
    """OSM's one run along the quay becomes two: the bank's natural foot and the quay wall's."""
    kept = []
    at = None
    for s in out.get("shore", []):
        if s.get(TAG) or any(_near(q, OLD_EDGE) for q in _pairs(s["p"])):
            at = len(kept) if at is None else at
            continue
        kept.append(s)
    at = len(kept) if at is None else at
    out["shore"] = kept[:at] + [{"p": _flat(BANK + QUAY[:1]), "n": 1, TAG: 1}, {"p": _flat(QUAY), "q": 1, TAG: 1}] + kept[at:]


def apply(out):
    """Puts the bank in; returns a one-line summary. A map without the place is left as it is."""
    if not _present(out):
        return "bulwar_syrenka_ground: the place is not in this map, nothing done"
    _river_edge(out)
    _shores(out)
    rows = _surfaces()
    areas, at = _strip(out["areas"])
    out["areas"] = areas[:at] + rows + areas[at:]
    sand, at = _strip(out.setdefault("sand", []))
    out["sand"] = sand[:at] + [{"p": _flat(RIPRAP), "g": 1, TAG: 1}] + sand[at:]
    for r in _streets(out):
        r["tone"] = TONES[0]
    out[STAMP] = VERSION
    return f"bulwar_syrenka_ground: the bank's edge, {len(rows)} surfaces and the riprap laid"


def check(out):
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if [a for a in out["areas"] if a.get(TAG)] != _surfaces():
        return "the plaza's bands, paving or lawns are not this pass's"
    if sum(1 for s in out.get("sand", []) if s.get(TAG)) != 1:
        return "the riprap is missing or doubled"
    if sorted((s.get("n", 0), s.get("q", 0)) for s in out.get("shore", []) if s.get(TAG)) != [(0, 1), (1, 0)]:
        return "the bank's two shore runs are missing or doubled"
    if len(_streets(out)) != len(STREETS) or any(r.get("tone") != TONES[0] for r in _streets(out)):
        return "the living street over the plaza is not on its slabs"
    for a in out["areas"]:
        if a.get("k") == "water" and any(_near(q, OLD_EDGE) for q in _pairs(a["p"])):
            return "the river still runs along the lower quay"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        problem = check(out)
        print("bulwar_syrenka_ground: " + (problem or "OK"))
        return 1 if problem else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
