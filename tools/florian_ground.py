#!/usr/bin/env python3
"""The ground round St Florian's Cathedral (Floriańska 3, Praga), as the real place has it
(F, 2026-12-22: the cathedral as a reel place; docs/landmarks/specs/florianska_houses.md).

    python3 -I tools/florian_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/florian_ground.py --check [game/map/centrum.json]   (exit 1 unless applied)

Evidence (Google 3D Tiles through the game's own camera and from the top, Mapillary street
photos; local refs only): the plot OpenStreetMap tags `playground` between Jagiellońska and
Kłopotowskiego is a small park under tall trees, with one red rubber patch in it, not 1,800 m2 of
coloured rubber; Floriańska has parked cars down both sides, nose-in by the church fence; the
fence is iron bars between brick piers; and none of the plain houses round it carries a colour in
OpenStreetMap, so the game picked bright reds and oranges for walls that are cream and grey.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map), every item tagged TAG so a second run first takes out its own:
- PARK: the playground's outline becomes grass (`garden`), with the red patch and two walks;
- BAYS: setts under the parked cars, CARS in them (CARS_KEY keeps them);
- TREES: the park's and the lawns' missing trees, appended to trees3d (TREES_KEY keeps them), and
  the fir at the forecourt's edge, which the scan had as a broadleaf (FIR);
- FENCE: the church's fence line typed `bars_pier`;
- COLOURS: wall and roof colours (`c`, `rc`) of the plain buildings in the view, from the 3D view.
Standard library only, deterministic. Then run bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")
STAMP = "florian_ground"
VERSION = 4
TAG = "florian"
TREES_KEY = "florian_trees"
CARS_KEY = "florian_cars"

PARK_AT = (766.1, -2032.5)   # the playground outline's first point
PARK_TONE = "#5f8a3e"
PATCH = [(738.0, -2022.0), (747.5, -2015.4), (742.0, -2007.6), (732.8, -2014.6)]
PATCH_TONE = "#a4513f"
WALKS = [[(749.0, -1983.0), (751.2, -1981.4), (766.6, -2029.8), (764.0, -2030.6)],
         [(728.6, -2010.8), (730.2, -2008.6), (781.2, -2000.6), (780.0, -2003.4)]]
WALK_TONE = "#b9ae9a"

# Floriańska's axis past the church (road 8263, OpenStreetMap), west to east.
STREET = [(464.8, -2012.9), (558.4, -1996.3), (581.2, -1992.4), (650.8, -1980.1)]
KERB = 3.5
# (from, to) along the street in metres from its first point, side (+1 the church's, -1 the houses'), nose-in?
BAYS = [(8.0, 48.0, 1, True), (52.0, 86.0, 1, False), (100.0, 150.0, 1, False),
        (10.0, 64.0, -1, False), (70.0, 112.0, -1, False), (128.0, 168.0, -1, False)]
GAPS = {4, 11, 17, 23, 30, 36}   # empty places, by number
BAY_TONE = "#7f7c77"
# The blue place for a disabled driver, drawn by game/scripts/florian_square.gd, stays empty.
BLUE = (516.3, -2010.6)

# [x, z, height, crown radius, crown base, kind (1 = conifer)]
TREES = [
    [752.0, -1995.0, 16.5, 4.6, 5.0, 0], [762.0, -1991.5, 15.0, 4.3, 4.6, 0], [771.0, -2006.0, 17.5, 5.0, 5.4, 0],
    [759.5, -2004.5, 18.0, 5.2, 5.6, 0], [745.0, -1997.0, 15.5, 4.4, 4.8, 0], [752.5, -2017.0, 16.0, 4.8, 5.0, 0],
    [775.5, -1999.0, 14.5, 4.2, 4.4, 0], [762.5, -2018.0, 17.0, 5.0, 5.4, 0], [739.5, -2003.5, 14.0, 4.0, 4.4, 0],
    [733.5, -2006.0, 13.0, 3.8, 4.0, 0],
    # the green island and the street trees by the crossing
    [699.0, -1962.5, 13.0, 4.0, 4.2, 0], [668.0, -1968.0, 14.5, 4.4, 4.6, 0], [645.0, -1971.0, 15.0, 4.6, 4.6, 0],
    [694.0, -1937.0, 14.0, 4.4, 4.4, 0], [680.0, -1931.0, 15.0, 4.6, 4.8, 0],
    # the lawns by the crescent block and al. Solidarności
    [398.0, -1984.0, 15.0, 4.6, 4.6, 0], [389.0, -1978.0, 16.0, 4.8, 5.0, 0], [380.0, -1984.5, 14.5, 4.4, 4.4, 0],
    [371.5, -1976.0, 15.5, 4.8, 4.8, 0], [392.5, -1966.0, 14.0, 4.2, 4.4, 0], [378.0, -1966.0, 15.0, 4.6, 4.6, 0],
    [365.0, -1968.5, 14.0, 4.2, 4.2, 0],
    # the church garden's edge, behind the tower
    [474.0, -1999.5, 12.5, 3.8, 3.8, 0], [486.0, -2000.0, 13.5, 4.0, 4.0, 0],
]
FIR = (428.5, -2001.4)
# The scan's one crown of 15 m by the transept is several trees grown together: it hid the church's east side.
GIANT = (448.9, -1935.3)
FENCE_AT = (429.9, -2010.3)

# building mean point -> (walls, roof)
COLOURS = [
    ((339, -1941), "#e6e3da", "#b7ada0"), ((362, -1921), "#d9cdb4", "#93989b"), ((416, -1917), "#d5c8ae", "#93989b"),
    ((411, -1925), "#d5c8ae", "#8d9294"), ((529, -1914), "#d5c8ae", "#9a9c9c"), ((509, -1950), "#d5c8ae", "#8b8d90"),
    ((526, -1965), "#d5c8ae", "#8b8d90"), ((519, -1945), "#d5c8ae", "#8b8d90"), ((534, -1963), "#8f4b3c", "#878e95"),
    ((632, -1921), "#d8d4c8", "#8b8d90"), ((640, -1940), "#d8d4c8", "#94979a"), ((625, -1957), "#d8d4c8", "#8b8d90"),
    ((721, -1910), "#cbb9a0", "#8a8784"), ((714, -1921), "#cbb9a0", "#77736f"), ((843, -1979), "#d9b8a4", "#55524f"),
    ((863, -2007), "#cdb9aa", "#4e4c4b"), ((817, -1985), "#d2bfae", "#5c5957"), ((848, -1997), "#d2bfae", "#6a6664"),
    ((841, -1990), "#d2bfae", "#6a6664"), ((888, -1955), "#e6e2da", "#8a8a88"), ((874, -1920), "#cdbfae", "#6f6b68"),
    ((823, -1912), "#a5989a", "#5c5857"), ((872, -1913), "#cdbfae", "#5c5857"), ((844, -1927), "#cabbb0", "#6a6664"),
    ((838, -2054), "#a5563f", "#8a8d90"), ((826, -2056), "#a5563f", "#8a8d90"),
]

# A parked car's length runs along its local z (map_builder.gd PARKED_FOOT), Basis(UP, yaw) turns z to
# (sin yaw, cos yaw): a car along axis a has yaw atan2(-ax, -az) (bake_lots.py's rule).
CAR_HALF = (0.9, 2.1)


def yaw_along(ax, az):
    return round(math.atan2(-ax, -az), 3)


def _mean(p):
    n = len(p) // 2
    return sum(p[0::2]) / n, sum(p[1::2]) / n


def _flat(pts):
    return [round(c, 2) for p in pts for c in p]


def on_street(s, off):
    """The point `s` metres along STREET, `off` metres to its right (the church's side), and the axis."""
    for (ax, az), (bx, bz) in zip(STREET, STREET[1:]):
        d = math.dist((ax, az), (bx, bz))
        if s <= d or (bx, bz) == STREET[-1]:
            ux, uz = (bx - ax) / d, (bz - az) / d
            return (ax + ux * s - uz * off, az + uz * s + ux * off), (ux, uz)
        s -= d
    raise ValueError("florian_ground: past the street's end")


def car_rows():
    """[x, z, yaw, paint] of every parked car."""
    rows = []
    number = 0
    for s0, s1, side, nose in BAYS:
        step = 3.0 if nose else 5.7
        s = s0 + step * 0.5
        while s < s1 - step * 0.4:
            number += 1
            (x, z), (ux, uz) = on_street(s, side * (KERB + (2.5 if nose else 1.15)))
            s += step
            if number in GAPS or math.dist((x, z), BLUE) < 4.4:
                continue
            ax, az = (ux * 0.5 - uz * side * 0.866, uz * 0.5 + ux * side * 0.866) if nose else (ux, uz)
            if number % 3 == 0:
                ax, az = -ax, -az
            rows.append([round(x, 2), round(z, 2), yaw_along(ax, az), (number * 7) % 10])
    return rows


def bay_strips():
    out = []
    for s0, s1, side, nose in BAYS:
        wide = 5.2 if nose else 2.4
        near = [on_street(s0 + (s1 - s0) * k / 4, side * KERB)[0] for k in range(5)]
        far = [on_street(s0 + (s1 - s0) * k / 4, side * (KERB + wide))[0] for k in range(5)]
        out.append({"k": "setts", "p": _flat(near + far[::-1]), "tone": BAY_TONE, TAG: 1})
    return out


def _park(out):
    return next((s for s in out.get("surfaces", [])
                 if len(s.get("p", [])) > 4 and math.dist(s["p"][:2], PARK_AT) < 0.5 and s.get(TAG) != 1), None)


def _strip(items):
    return [x for x in items if x.get(TAG) != 1]


def _remove_points(flat_list, stride, keys):
    want = {(round(k[0], 2), round(k[1], 2)) for k in keys}
    out, removed = [], []
    for i in range(0, len(flat_list) - stride + 1, stride):
        row = flat_list[i:i + stride]
        if (round(row[0], 2), round(row[1], 2)) in want:
            removed.append(i // stride)
        else:
            out.extend(row)
    return out, removed


def apply(out):
    """Puts this pass's ground in (its old items out first); returns a one-line summary. A map
    without the place (a test fixture, a scratch bake of another corner) is left as it is."""
    park = _park(out)
    if park is None:
        return "florian_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "florian_ground: already in place"
    park["k"] = "garden"
    park["tone"] = PARK_TONE
    # Drawn in list order after the park's own outline, so the patch and the walks lie on its grass.
    out["surfaces"] = _strip(out["surfaces"]) + [
        {"k": "garden", "p": _flat(PATCH), "tone": PATCH_TONE, TAG: 1}] + [
        {"k": "garden", "p": _flat(w), "tone": WALK_TONE, TAG: 1} for w in WALKS] + bay_strips()

    t, crowns = out.get("trees3d", []), out.get("trees3d_crown", [])
    if len(crowns) * 6 != len(t):
        raise ValueError("florian_ground: trees3d and trees3d_crown are out of step")
    t, gone = _remove_points(t, 6, out.get(TREES_KEY, []))
    for i in reversed(gone):
        del crowns[i]
    for i in range(0, len(t), 6):
        if math.dist(t[i:i + 2], FIR) < 0.5:
            t[i + 2:i + 6] = [15.0, 3.0, 0.8, 1]
        elif math.dist(t[i:i + 2], GIANT) < 0.5:
            t[i + 2:i + 6] = [19.0, 5.2, 6.4, 0]
    # deska_ground (the pass before) takes its own trees out and puts them back last, and its cars first:
    # this pass's trees go before those. Its cars go to the END, before only the ones varso_lot puts last:
    # lots.json names the parked rows it drops and moves by their index, so a car put in earlier shifts
    # every one of those edits by a row (this pass's 43 were dropped so once; check_lots.py guards it).
    last = {(round(x, 2), round(z, 2)) for x, z in out.get("deska_trees", [])}
    at = next((i // 6 for i in range(0, len(t), 6) if (round(t[i], 2), round(t[i + 1], 2)) in last), len(crowns))
    out["trees3d"] = t[:at * 6] + [v for row in TREES for v in row] + t[at * 6:]
    out["trees3d_crown"] = crowns[:at] + [100] * len(TREES) + crowns[at:]
    out[TREES_KEY] = [[r[0], r[1]] for r in TREES]

    parked, _gone = _remove_points(out.get("parked", []), 4, out.get(CARS_KEY, []))
    rows = car_rows()
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    at = len(parked)
    while at and any(point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    out["parked"] = parked[:at] + [v for r in rows for v in r] + parked[at:]
    out[CARS_KEY] = [[r[0], r[1]] for r in rows]

    for line in out.get("lines", []):
        p = line.get("p", [])
        if line.get("k") == "fence" and any(math.dist(p[i:i + 2], FENCE_AT) < 0.5 for i in range(0, len(p) - 1, 2)):
            line["ty"], line["tc"] = "bars_pier", "context"
    done = 0
    for b in out.get("buildings", []):
        x, z = _mean(b["p"])
        for at, wall, roof in COLOURS:
            if abs(x - at[0]) < 1.0 and abs(z - at[1]) < 1.0:
                b["c"], b["rc"] = wall, roof
                done += 1
    out[STAMP] = VERSION
    return (f"florian_ground: the park, {len(TREES)} trees, {len(rows)} parked cars, {len(BAYS)} rows of bays, "
            f"{done} houses coloured")


def check(out):
    park = _park(out)
    if park is None:
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if park["k"] != "garden":
        return "the park is a playground again"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != 1 + len(WALKS) + len(BAYS):
        return "the patch, the walks or the bays are missing or doubled"
    t, p = out.get("trees3d", []), out.get("parked", [])
    if len(out.get("trees3d_crown", [])) * 6 != len(t):
        return "trees3d and trees3d_crown are out of step"
    trees = [(t[i], t[i + 1]) for i in range(0, len(t) - 5, 6) if 330 < t[i] < 830 and -2070 < t[i + 1] < -1900]
    have = {(round(x, 2), round(z, 2)) for x, z in trees}
    if any((round(r[0], 2), round(r[1], 2)) not in have for r in TREES):
        return "a tree is missing"
    cars = [(p[i], p[i + 1], p[i + 2]) for i in range(0, len(p) - 3, 4)
            if 440 < p[i] < 680 and -2060 < p[i + 1] < -1950]
    mine = {(round(x, 2), round(z, 2)) for x, z in out.get(CARS_KEY, [])}
    if len(mine) != len(car_rows()) or not mine <= {(round(x, 2), round(z, 2)) for x, z, _y in cars}:
        return "a parked car is missing"
    # Invariants of the layout: no car in another car, in a tree's trunk or on the carriageway's middle.
    from deska_ground import _boxes_meet, _corners
    for i, a in enumerate(cars):
        own = (round(a[0], 2), round(a[1], 2)) in mine
        for b in cars[i + 1:]:
            if (own or (round(b[0], 2), round(b[1], 2)) in mine) and _boxes_meet(a, b):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
        if own:
            for x, z in trees:
                if math.dist((x, z), a[:2]) < 1.5:
                    return f"the parked car at ({a[0]}, {a[1]}) stands in a tree"
            for x, z in _corners(a):
                if min(_off(x, z, q, r) for q, r in zip(STREET, STREET[1:])) < KERB - 0.35:
                    return f"the parked car at ({a[0]}, {a[1]}) stands in the lane"
    return None


def _off(x, z, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    k = max(0.0, min(1.0, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz)))
    return math.dist((x, z), (a[0] + dx * k, a[1] + dz * k))


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("florian_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1:]))
