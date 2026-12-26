#!/usr/bin/env python3
"""Parked cars and street trees between Warszawa Centralna and Marszałkowska, south of the avenue.

    python3 -I tools/aleje_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/aleje_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Evidence (the 3D view from above, dated street photos of 2023 to 2026; local refs only): Nowogrodzka,
Poznańska, Pankiewicza, Żurawia, Wspólna and Świętej Barbary are lined with parked cars on both
sides, most of them nose-in on the pavement; the game had one or two cars a block. The limes on the
west side of Marszałkowska are wider than the 2018 scan's crowns.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map):
- ROWS: parked cars (CARS_KEY keeps them), laid beside the road's axis by polin_ground's rules;
- WIDER: the scan's crowns widened (GROWN_KEY keeps the scan's sizes).
Standard library only, deterministic. Then run bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "aleje_ground"
VERSION = 1
CARS_KEY = "aleje_cars"
GROWN_KEY = "aleje_grown"
BOX = (-1200.0, 540.0, -680.0, 920.0)

# Rows of parked cars: road (its name), first and last point beside it, nose-in or along the kerb.
ROWS = [
    ("Żurawia", (-905.1, 704.1), (-872.5, 695.9), True),
    ("Żurawia", (-845.3, 690.5), (-792.7, 676.0), True),
    ("Żurawia", (-890.6, 719.5), (-832.6, 700.5), False),
    ("Nowogrodzka", (-917.9, 613.8), (-885.6, 602.8), True),
    ("Nowogrodzka", (-929.6, 628.6), (-890.3, 614.8), True),
    ("Nowogrodzka", (-1068.9, 665.1), (-957.5, 625.5), True),
    ("Nowogrodzka", (-1058.7, 675.4), (-957.5, 639.5), False),
    ("Nowogrodzka", (-1143.7, 690.8), (-1083.6, 671.0), True),
    ("Nowogrodzka", (-1132.0, 701.9), (-1076.3, 682.8), True),
    ("Poznańska", (-957.5, 577.1), (-941.3, 612.3), True),
    ("Poznańska", (-966.1, 577.1), (-956.5, 597.7), False),
    ("Poznańska", (-930.0, 638.7), (-908.0, 703.3), True),
    ("Poznańska", (-941.3, 635.8), (-920.8, 700.3), False),
    ("Poznańska", (-901.5, 768.1), (-890.2, 800.0), True),
    ("Jana Pankiewicza", (-1096.3, 597.7), (-1075.7, 660.7), False),
    ("Jana Pankiewicza", (-1104.1, 606.5), (-1085.1, 660.7), False),
    ("Świętej Barbary", (-977.7, 779.2), (-910.6, 755.6), False),
    ("Świętej Barbary", (-977.7, 771.0), (-910.6, 747.3), False),
    ("Wspólna", (-950.5, 832.5), (-900.8, 813.5), True),
    ("Wspólna", (-868.9, 802.9), (-781.9, 775.7), False),
    ("Wspólna", (-865.3, 812.1), (-776.4, 787.0), False),
]
SETBACK = {True: 3.3, False: 1.25}   # metres from the carriageway's edge to a car's middle
STEP = {True: 3.0, False: 6.0}
GAPS = {4, 9, 17, 23, 32, 38, 45, 57, 63, 74, 86, 99, 111, 124}   # empty places, by number
LEAST = 90   # cars that must stand once the mouths, zebras and lanes have taken theirs

# (x0, z0, x1, z1) the crowns to widen, and by how much (crown radius, top): the limes of Marszałkowska.
WIDER = ((-815.0, 585.0, -690.0, 900.0), 1.35, 1.1)
WIDER_FROM = 2.0
WIDEST = 4.4


def _here(x, z):
    return BOX[0] < x < BOX[2] and BOX[1] < z < BOX[3]


def _present(out):
    return any(r.get("name") == "Jana Pankiewicza" for r in out.get("roads", []))


def _others(out):
    p = out.get("parked", [])
    own = {tuple(c) for c in out.get(CARS_KEY, [])}
    return [p[i:i + 4] for i in range(0, len(p) - 3, 4) if _here(p[i], p[i + 1]) and (p[i], p[i + 1]) not in own]


def _half(out, name, on):
    """Half the carriageway of the road `name` where its axis passes `on`."""
    best = (1e9, 2.75)
    for r in out["roads"]:
        if r.get("name") != name:
            continue
        p = r["p"]
        for i in range(0, len(p) - 3, 2):
            dx, dz = p[i + 2] - p[i], p[i + 3] - p[i + 1]
            d2 = dx * dx + dz * dz or 1.0
            k = max(0.0, min(1.0, ((on[0] - p[i]) * dx + (on[1] - p[i + 1]) * dz) / d2))
            best = min(best, (math.dist(on, (p[i] + dx * k, p[i + 1] + dz * k)), r["w"] * 0.5))
    return best[1]


def car_rows(out):
    """[[x, z, yaw, paint], ...] of every row; a place in a lane, a house, a zebra or another car stays empty."""
    from florian_ground import yaw_along
    from object_audit import World
    from deska_ground import _boxes_meet
    from polin_ground import _by_junction, _crossed, _nearest
    import parked_thin
    world = World(out)
    lanes = parked_thin.Lanes(out)
    others = _others(out)
    trees = out["trees3d"]
    trunks = [(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6) if _here(trees[i], trees[i + 1])]
    cars = []
    number = 0
    for name, a, b, nose in ROWS:
        n = max(1, int(math.dist(a, b) // STEP[nose]))
        for k in range(n + 1):
            q = (a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n)
            _gap, on, (ux, uz) = _nearest(out, name, q)
            off = _half(out, name, on) + SETBACK[nose]
            sx, sz = -uz, ux
            if (q[0] - on[0]) * sx + (q[1] - on[1]) * sz < 0:
                sx, sz = -sx, -sz
            number += 1
            if number in GAPS:
                continue
            x, z = round(on[0] + sx * off, 2), round(on[1] + sz * off, 2)
            ax, az = (ux * 0.42 + sx * 0.91, uz * 0.42 + sz * 0.91) if nose else (ux, uz)
            if nose and number % 5 == 0:
                ax, az = -ax, -az
            car = (x, z, yaw_along(ax, az))
            if world.lane_gap((x, z))[0] < (1.7 if nose else 0.9) or world.in_building((x, z), 1.5) or _crossed(out, car) \
                    or any(math.dist((x, z), t) < (1.9 if nose else 1.3) for t in trunks) \
                    or any(math.dist((x, z), c[:2]) < 6.0 and _boxes_meet(car, c[:3]) for c in others + cars) \
                    or _by_junction(lanes, car) or parked_thin.in_lane(lanes, car):
                continue
            cars.append([x, z, car[2], (number * 7) % 10])
    return cars


def _undo(out):
    """The map without this pass's cars and wider crowns."""
    from polin_ground import _take_out
    trees = out["trees3d"]
    was = {(x, z): (h, r) for x, z, h, r in out.pop(GROWN_KEY, [])}
    for i in range(0, len(trees) - 5, 6):
        if (trees[i], trees[i + 1]) in was:
            trees[i + 2], trees[i + 3] = was[(trees[i], trees[i + 1])]
    out["parked"], _gone = _take_out(out.get("parked", []), 4, out.pop(CARS_KEY, []))


def apply(out):
    """Puts this pass in (its old items out first); returns a one-line summary. A map without the
    place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return "aleje_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "aleje_ground: already in place"
    _undo(out)
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    trees = out["trees3d"]
    box, wide, tall = WIDER
    grown = []
    for i in range(0, len(trees) - 5, 6):
        x, z, h, r = trees[i:i + 4]
        if box[0] < x < box[2] and box[1] < z < box[3] and WIDER_FROM <= r < WIDEST:
            grown.append([x, z, h, r])
            trees[i + 2], trees[i + 3] = round(h * tall, 2), round(min(r * wide, WIDEST), 2)
    out[GROWN_KEY] = grown
    cars = car_rows(out)
    parked = out["parked"]
    at = len(parked)   # before the cars varso_lot puts last, as florian_ground does (lots.json numbers the rows)
    while at and any(point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    out["parked"] = parked[:at] + [v for c in cars for v in c] + parked[at:]
    out[CARS_KEY] = [c[:2] for c in cars]
    out[STAMP] = VERSION
    return f"aleje_ground: {len(cars)} parked cars, {len(grown)} wider trees"


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    from deska_ground import _boxes_meet
    from object_audit import World
    parked = out["parked"]
    cars = [tuple(parked[i:i + 3]) for i in range(0, len(parked) - 3, 4) if _here(parked[i], parked[i + 1])]
    mine = {tuple(c) for c in out.get(CARS_KEY, [])}
    if len(mine) < LEAST or not mine <= {c[:2] for c in cars}:
        return f"parked cars are missing ({len(mine)} of at least {LEAST})"
    world = World(out)
    for i, a in enumerate(cars):
        if a[:2] not in mine:
            continue
        if world.in_building(a[:2], 0.5) or world.lane_gap(a[:2])[0] < 0.8:
            return f"the parked car at ({a[0]}, {a[1]}) stands in a building or a lane"
        for j, b in enumerate(cars):
            if i != j and math.dist(a[:2], b[:2]) < 5.0 and _boxes_meet(a, b):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print("aleje_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    err = check(out)
    if err:
        print("aleje_ground: " + err)
        return 1
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
