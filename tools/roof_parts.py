#!/usr/bin/env python3 -I
"""Closed roofs for mapped towers whose wall strips stand above their core (F, 2026-12-11).

    python3 -I tools/roof_parts.py [MAP.json] [--dry]   # rewrites the map in place (idempotent)
    python3 -I tools/roof_parts.py --check [MAP.json]   # exit 1 when a listed core is lower than its strips

Why. The Platinum Towers (Browary Warszawskie, Grzybowska / Haberbuscha i Schielego) are mapped in
OpenStreetMap as one 80 m core part (8 corners) plus four 1 m wide, 17 m long wall strips at 83 m
standing on the core's four long edges. In the game the strips rose 3 m above the core's roof as
loose fins with the window rows on them, the glass bays stopped lower, and the four chamfered
corners between the strips were open (F's shot at the street meet, 2026-12-11: "what's up with the
roof here"). The 3D view (Google tiles) and the LoD2 roofs (82 m and 80 m main levels, a 86 m / 85 m
top terrace) show one closed top with a low rim, so the core goes up to its strips' level and the
roof reads as one slab, the strips' tops flush with it.

What. CORES lists each core by its outline's centre and the height its strips stand at; `apply`
sets the core's `h` to it. Nothing else changes, so the building count and every other building
are as the bake left them. Standard library only. bake_osm.py runs `apply` after building_heights.
"""
import json
import math
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "game", "map", "centrum.json")

# (x, z) of the core's outline centre (map metres), the height its strips stand at, a name.
CORES = [
    (-2515.0, 80.0, 83.0, "Platinum Tower A"),
    (-2465.0, 68.0, 83.0, "Platinum Tower B"),
]
REACH = 8.0  # the core's centre is found within this many metres of the row's x z


def centre(b: dict) -> tuple:
    p = b["p"]
    xs, zs = p[0::2], p[1::2]
    return (min(xs) + max(xs)) / 2.0, (min(zs) + max(zs)) / 2.0


def find(buildings: list, x: float, z: float, strip_h: float) -> int:
    """The index of the core: the 8-corner part nearest (x, z) that is a core, not a strip."""
    best, best_d = -1, REACH
    for i, b in enumerate(buildings):
        if len(b["p"]) < 12 or b["h"] < 20.0:
            continue
        cx, cz = centre(b)
        d = math.hypot(cx - x, cz - z)
        if d < best_d and abs(b["h"] - strip_h) <= 8.0:
            best, best_d = i, d
    return best


def apply(data: dict, dry: bool = False) -> str:
    buildings = data["buildings"]
    lifted = 0
    for x, z, h, name in CORES:
        i = find(buildings, x, z, h)
        if i < 0:
            return "roof_parts: no core near %.0f, %.0f (%s): the map changed, update CORES" % (x, z, name)
        if buildings[i]["h"] != h:
            lifted += 1
            if not dry:
                buildings[i]["h"] = h
    return "%d of %d tower cores lifted to their strips" % (lifted, len(CORES))


def check(data: dict) -> list:
    """Problems: a core missing or lower than its strips."""
    out = []
    buildings = data["buildings"]
    for x, z, h, name in CORES:
        i = find(buildings, x, z, h)
        if i < 0:
            out.append("%s: no core near %.0f, %.0f" % (name, x, z))
        elif buildings[i]["h"] < h:
            out.append("%s: core %d is %.1f m, its strips stand at %.1f m" % (name, i, buildings[i]["h"], h))
    return out


def main() -> int:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if "--check" in sys.argv[1:]:
        problems = check(data)
        print("roof_parts: " + ("OK" if not problems else "; ".join(problems)))
        return 1 if problems else 0
    dry = "--dry" in sys.argv[1:]
    print("roof_parts: " + apply(data, dry))
    if not dry:
        # The map file is one line of compact JSON; write it back the way bake_osm.py does.
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, separators=(",", ":"), ensure_ascii=False)
    return 0


if __name__ == "__main__":
    sys.exit(main())
