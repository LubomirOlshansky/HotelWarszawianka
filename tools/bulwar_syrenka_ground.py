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
- `roads`, `paths`: the living street and four walks over the plaza are kept but not drawn (`hide`);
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
VERSION = 2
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
PLAZA = [(552.3, -748.8), (522.5, -728.0), (538.5, -706.5), (540.22, -707.99), (555.97, -689.87), (560.12, -693.47),
         (565.5, -692.5), (574.5, -678.5), (577.0, -676.0), (584.0, -681.0), (599.7, -690.7)]
# Its bands run square to the river wall (A to B): [start, end, tone] in m along the wall from A, each read off the
# orthophoto; pale slabs between them. The widest is the grey-blue slab before the Syrenka, wall to monument.
WALL_A, WALL_B = (536.45, -767.64), (602.0, -692.3)
BANDS = [(31.4, 34.4, 1), (39.7, 40.4, 1), (43.2, 44.6, 1), (50.4, 51.9, 1), (54.4, 55.4, 1), (56.1, 57.9, 1), (59.1, 59.9, 1),
         (62.8, 73.2, 2), (76.5, 79.1, 1), (80.5, 81.8, 1), (84.0, 85.3, 1), (86.3, 87.2, 1), (92.5, 95.5, 1), (98.2, 99.2, 1)]
TONES = ["#c6c3bb", "#a2a4a6", "#a1a8ae"]
# The living street and the walks over the plaza are on the same slabs (nothing marks them there): kept for the
# people and the lanes, not drawn. The street's way by its first point, the walks by both ends.
STREET = (581.8, -673.5)
STREET_KIND = "living_street"
WALKS = [((535.3, -754.6), (640.7, -635.5)), ((536.9, -711.4), (557.6, -729.4)), ((594.5, -691.9), (575.0, -676.7)),
         ((601.1, -691.5), (594.5, -691.9)), ((642.1, -640.1), (620.0, -672.0))]
# The square over the plaza, round the Syrenka's basin and the water mirror (2026-12-23, orthophoto and street
# photos): a dark carpet from the mirror to her basin on her axis, pale slabs either side, and to the north-west the
# same bands as the plaza's below. Boxes in her frame: metres to the river from SQUARE_O along SQUARE_U, then along
# the bank to the metro: [u0, u1, v0, v1, tone].
SQUARE_O, SQUARE_U = (550.8, -692.0), (0.755, -0.656)
SQUARE_CARPET = "#7f8186"
SQUARE = [(-22.0, -2.75, -4.45, 5.1, 3), (-79.0, -1.0, 5.1, 9.9, 0), (-79.0, -22.0, -8.6, -4.45, 0), (-22.0, -1.5, -6.6, -4.45, 0),
          (-29.0, -1.5, -7.4, -6.6, 1), (-29.0, -1.5, -8.6, -7.4, 0), (-29.0, -1.5, -10.4, -8.6, 1), (-29.0, -1.5, -11.1, -10.4, 0),
          (-29.0, -1.5, -12.1, -11.1, 1), (-29.0, -1.5, -14.6, -12.1, 0), (-29.0, -1.5, -16.1, -14.6, 1), (-21.8, -10.6, 9.9, 22.0, 0)]
SQUARE_WALKS = [((-79.1, -5.9), (-12.5, -6.5)), ((-19.4, 7.0), (-13.0, 7.1)), ((-80.8, 6.9), (-19.4, 7.0)), ((-13.2, 13.6), (-7.7, -16.0))]
# The cycle way across it is the same slabs; only its line on the map differs.
SQUARE_CYCLE = ((-18.5, -49.2), (-20.2, 26.6))
# The Syrenka's pool on the map is a plain rectangle that runs under her river wall, so its water and stone edge were
# drawn across the wall's arches. The site draws the real basin; the mapped ring is drawn in under her platform.
POOL_REACH = (2.7, 5.3)
POOL_BOX = (-2.1, 1.1, -3.5, 1.1)
# The garden's pale paving, from the plaza to the lawn (the mapped beds lie over it).
GARDEN = [(599.7, -690.7), (606.0, -683.2), (609.0, -679.6), (616.5, -670.2), (641.4, -639.7), (643.0, -633.9),
          (640.0, -630.5), (626.0, -612.0), (619.0, -617.0), (606.0, -632.5), (590.0, -656.5), (577.0, -676.0),
          (584.0, -681.0)]
# The light path along the long steps' top, the lawn between it and the street, the bank below the quay.
TOP_PATH = [(643.44, -633.7), (782.0, -444.0), (778.45, -441.4), (639.9, -631.1)]
LAWN = [(647.89, -620.48), (775.07, -446.37), (735.6, -482.3), (710.9, -512.5), (627.0, -614.8), (640.0, -630.5)]
GREEN_BANK = [(638.6, -654.2), (652.8, -640.54), (791.37, -450.84), (797.67, -455.44), (677.5, -619.9), (663.4, -639.2),
              (656.3, -646.4), (649.6, -653.3), (641.5, -656.6)]
BANK_TONE = "#7c8450"  # rough scrub and dry reeds, not a mown lawn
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
    cuts = [min(along) - 1.0] + [v for band in BANDS for v in band[:2]] + [max(along) + 1.0]
    out = []
    for i in range(len(cuts) - 1):
        a, b = ((WALL_A[0] + u[0] * v, WALL_A[1] + u[1] * v) for v in cuts[i:i + 2])
        piece = _half(_half(PLAZA, a, u, 1), b, u, -1)
        if len(piece) >= 3 and _area(piece) > 0.5:
            out.append((piece, BANDS[i // 2][2] if i % 2 else 0))
    return out


def _square(u, v):
    return (round(SQUARE_O[0] + SQUARE_U[0] * u - SQUARE_U[1] * v, 2), round(SQUARE_O[1] + SQUARE_U[1] * u + SQUARE_U[0] * v, 2))


def _local(x, z):
    dx, dz = x - SQUARE_O[0], z - SQUARE_O[1]
    return dx * SQUARE_U[0] + dz * SQUARE_U[1], -dx * SQUARE_U[1] + dz * SQUARE_U[0]


def _pool_rings(out):
    """The mapped pool under the Syrenka: its water area and its edge line."""
    rows = [a for a in out.get("areas", []) if a.get("k") == "water"] + out.get("shore", [])
    found = []
    for r in rows:
        flat = r["p"] if isinstance(r, dict) else r
        if len(flat) <= 20 and all(abs(u) < POOL_REACH[0] and abs(v) < POOL_REACH[1] for u, v in (_local(*q) for q in _pairs(flat))):
            found.append(flat)
    return found


def _shrink_pool(out):
    u0, u1, v0, v1 = POOL_BOX
    for flat in _pool_rings(out):
        flat[:] = _flat([_square(min(max(u, u0), u1), min(max(v, v0), v1)) for u, v in (_local(*q) for q in _pairs(flat))])


def _square_rows():
    tones = TONES + [SQUARE_CARPET]
    return [{"k": "plaza", "p": _flat([_square(a, c), _square(b, c), _square(b, d), _square(a, d)]), "tone": tones[t], TAG: 1}
            for a, b, c, d, t in SQUARE]


def _surfaces():
    rows = [{"k": "plaza", "p": _flat(q), "tone": TONES[tone], TAG: 1} for q, tone in stripes()]
    rows += [{"k": "plaza", "p": _flat(q), "tone": TONES[0], TAG: 1} for q in (GARDEN, TOP_PATH)]
    rows += _square_rows()
    rows += [{"k": "grass", "p": _flat(q), TAG: 1} for q in (LAWN,)]
    rows.append({"k": "grass", "p": _flat(GREEN_BANK), "tone": BANK_TONE, TAG: 1})
    return rows


def _streets(out):
    return [r for r in out.get("roads", []) if r.get("k") == STREET_KIND and _near(_pairs(r["p"])[0], [STREET])
            and not _near(_pairs(r["p"])[-1], [(622.7, -611.3)])]


def _ways(out, ends):
    return [p for p in out.get("paths", []) if any(_near(_pairs(p["p"])[0], [a]) and _near(_pairs(p["p"])[-1], [b])
                                                   for a, b in ends)]


def _walks(out):
    return _ways(out, WALKS + [(_square(*a), _square(*b)) for a, b in SQUARE_WALKS])


def _cycle(out):
    return _ways(out, [tuple(_square(*q) for q in SQUARE_CYCLE)])


def _under(r):
    """`hide` over the whole way (map_builder.gd draws no strip there)."""
    q = _pairs(r["p"])
    return [[0.0, round(sum(math.dist(q[i], q[i + 1]) for i in range(len(q) - 1)) + 1.0, 1)]]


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
    _shrink_pool(out)
    for r in _streets(out):
        r["hide"] = _under(r)
    for p in _walks(out):
        p["hide"] = 1
    for p in _cycle(out):
        p["tone"] = TONES[0]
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
    if len(_streets(out)) != 1 or any(r.get("hide") != _under(r) for r in _streets(out)):
        return "the living street is drawn over the plaza"
    if any(_local(*q)[0] > POOL_BOX[1] + 0.05 for flat in _pool_rings(out) for q in _pairs(flat)):
        return "the Syrenka's mapped pool runs through her river wall"
    if len(_cycle(out)) != 1 or any(p.get("tone") != TONES[0] for p in _cycle(out)):
        return "the cycle way across the square is drawn red"
    if len(_walks(out)) != len(WALKS) + len(SQUARE_WALKS) or any(p.get("hide") != 1 for p in _walks(out)):
        return "a walk is drawn over the plaza"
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
