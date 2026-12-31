#!/usr/bin/env python3
"""Triangle budget of a facade plan, before the build (docs/design/facade-kit.md section 9).

    python3 -I tools/facade_budget.py PART:COUNT[:EXTRA] ... [--base=N] [--budget=N]
    python3 -I tools/facade_budget.py --list

A plan is what the spec's facade section says, counted: so many windows, loggias, shop bays.
PART is a lean kit part without `kit_` (casement, loggia, balcony_run ...), COUNT how many, and
EXTRA the part's own multiplier where its cost grows (floors of an oriel or a stair strip, bays
of a ribbon or a shop band, openings of an arcade, panes of a curtain wall). --base adds the
massing (walls, roofs, parapets: about 2 triangles a wall, 12 a box); --budget fails over it.

    python3 -I tools/facade_budget.py casement:240 loggia:36 shop_band:6:5 --base=600 --budget=3000

Prints one line a part and the total; exits 1 over --budget or on an unknown part. The site's
BUDGET in game/tools/check_mesh_quality.gd is set from this total (rounded up about a tenth)
before the build, and is not raised after it. `tools/check_facade_kit.py` fails when a lean part
of facade_kit.gd has no row in COST.
"""
import sys

# part: (triangles each, triangles per EXTRA, what EXTRA counts). The numbers are the parts'
# doc comments in game/scripts/facade_kit.gd.
COST = {
    "casement": (6, 0, ""),            # bare; +2 sill, +2 surround, +2..6 bars: use casement_dressed
    "casement_dressed": (12, 0, ""),   # frame, lip, pane, sill and a cross of bars
    "plain_sides": (0, 8, "windows; a balcony door adds a balcony_run"),
    "hooded_pane": (4, 0, ""),        # +4 hood, +2 mullion
    "home_window": (4, 2, "sashes"),   # +2 sill
    "proud_window": (34, 2, "sashes"),  # +8 with a hood
    "proud_block": (6, 0, ""),         # +2 with a lid
    "balcony_flush": (8, 0, ""),
    "trough": (6, 0, ""),
    "reel_site": (0, 0, ""),           # the reel's light table, draws nothing
    "reel_tag": (0, 0, ""),
    "tenement_window": (20, 0, ""),    # HOOD; 16 LINTEL, 24 GABLE, 22 ARCH
    "french_balcony": (18, 0, ""),
    "french_balcony_glass": (38, 0, ""),
    "loggia": (10, 0, ""),
    "deep_loggia": (10, 0, "the opening, floor and ceiling are the caller's"),
    "framed_loggia": (12, 2, "mullions"),
    "lattice_loggia": (12, 2, "mullions"),
    "panel_loggias": (4, 6, "stack returns, before glazing and the four triangles per shared floor band"),
    "panel_loggia_stack": (8, 10, "one mixed-front loggia column, per storey"),
    "balcony_run": (20, 0, ""),
    "balcony_pickets": (6, 2, "pickets including returns"),
    "balcony_balusters": (12, 4, "balusters across the front and returns"),
    "curved_balcony_run": (50, 2, "pickets"),
    "terrace_rail": (0, 4, "edges"),
    "balcony_cells": (20, 4, "partitions"),
    "shade": (2, 0, ""),
    "shop_band": (2, 2, "bays"),
    "shopfront": (10, 0, ""),
    "shop_awning": (2, 0, ""),
    "u_window": (22, 0, ""),
    "display_window": (8, 0, ""),    # shop glass split at the transom, with a door mullion
    "display_shelves": (8, 0, ""),   # two shelves and their boxes behind a display window
    "letters": (0, 2, "merged pixel rectangles"),
    "canopy": (14, 0, ""),
    "sloped_canopy": (12, 2, "coloured fascias"),
    "corbel_run": (0, 4, "brackets"),
    "pleated_canopy": (4, 10, "folds"),
    "raked_lattice_canopy": (116, 0, ""),
    "roof_service_well": (18, 2, "extra deck corners"),
    "cooling_row": (10, 16, "units"),
    "hedge_planter": (20, 0, ""),
    "play_deck": (60, 0, ""),
    "bent_duct": (60, 0, ""),
    "gateway": (12, 0, ""),
    "blind_arch": (28, 0, ""),
    "figure_relief": (3, 0, ""),
    "open_portal": (58, 36, "trim sets"),
    "arcade": (4, 6, "openings"),
    "open_arcade": (14, 26, "openings"),
    "arcade_piers": (0, 0, ""),        # a query for the piers' footprints, draws nothing
    "oriel": (12, 8, "floors"),
    "bowed_oriel": (8, 52, "floors"),
    "lesenes": (0, 2, "strips"),
    "fluted_lesenes": (0, 12, "pilasters"),  # with the default 3 flutes
    "metope_frieze": (4, 2, "metopes"),
    "shield_frieze": (4, 3, "shields"),
    "proud_lesenes": (0, 6, "piers"),
    "cartouche": (16, 0, ""),
    "railing": (6, 2, "bars"),
    "stone_ball": (16, 0, ""),
    "joints": (0, 2, "lines"),
    "stair_strip": (2, 2, "floors"),
    "ribbon": (4, 2, "bays"),
    "ribbon_ring": (0, 2, "edge-ribbon pairs"),
    "curtain_grid": (2, 2, "panes"),
    "fin_curtain": (0, 8, "fin bays"),  # 4–5 a fin, up to 4 per facet/storey and 2 a glass run
    "panel_screen_ring": (0, 22, "facets"),
    "curtain": (2, 2, "panes and mullions"),
    "hotel_curtain": (2, 2, "piers and twice the floor count"),
    "slotted_wall": (12, 10, "slots"),
    "ring_spandrels": (12, 22, "arc segments"),
    "raked_curtain": (2, 2, "panes"),   # +6 a fin
    "flagstones": (0, 2, "cells"),
    "slab_cladding": (0, 2, "slabs"),
    "faceted_ashlar": (0, 2, "squares"),
    "check_film": (0, 1, "cells"),
    "louvre_curtain": (42, 2, "panes and mullions"),
    "standing_seam": (2, 2, "strips"),
    "deep_window": (26, 0, ""),
    "double_skin": (42, 10, "bays"),
    "solar_rack": (88, 12, "panels"),
    "chimney": (12, 0, ""),
    "depot_bays": (14, 22, "bays"),
    "intake": (2, 2, "blades"),
    "cafe_awning": (6, 0, ""),
    "glass_vault": (24, 12, "ribs"),  # one third for a straight gable
    "shed_lantern": (22, 0, ""),
    "roof_parapet": (24, 0, ""),
    "panes": (2, 0, ""),               # kit_panes: one bare lit pane
    "slot_window": (6, 0, ""),
    "segmental_panel": (12, 2, "mullions"),
    "moulded_cornice_ring": (0, 6, "corners"),
    "archivolt": (4, 2, "arch segments"),  # subtract the legs for a head alone
    "arch_jambs": (4, 0, ""),
    "arch_glass": (6, 0, ""),
    "oculus": (24, 0, ""),
    "hex_oculus": (12, 0, ""),
    "bracket_lantern": (111, 0, ""),
    "arch_wall": (2, 24, "arches"),    # 4 segments, one face; +16 an arch with `back`
    "arch_lattice": (0, 2, "bars"),
    "night_pane": (6, 0, ""),          # 2 for a square one
    "silhouette": (4, 6, "segments"),
    "scroll_crest": (10, 18, "merlons"),  # +25 for each ball
    "finial_ball": (25, 0, ""),
    "light": (0, 0, ""),               # a list entry, nothing drawn
    "lights_reset": (0, 0, ""),
    "pier_windows": (0, 2, "panes"),   # kit_pier_windows: tall panes between piers, a row at a time
}


def main(argv: list[str]) -> int:
    if "--list" in argv:
        for name, (each, per, what) in COST.items():
            print("%-18s %3d each%s" % (name, each, ("  + %d a %s" % (per, what.rstrip("s"))) if per else ""))
        return 0
    base = 0
    budget = 0
    total = 0
    bad = 0
    for arg in argv:
        if arg.startswith("--base="):
            base = int(arg.split("=", 1)[1])
            continue
        if arg.startswith("--budget="):
            budget = int(arg.split("=", 1)[1])
            continue
        bits = arg.split(":")
        name = bits[0].removeprefix("kit_")
        if name not in COST or len(bits) < 2:
            print("facade_budget: unknown part or no count: %s (--list shows the parts)" % arg)
            bad += 1
            continue
        count = int(bits[1])
        extra = int(bits[2]) if len(bits) > 2 else 0
        each, per, what = COST[name]
        cost = count * (each + per * extra)
        total += cost
        print("%-18s %5d x %3d%s = %6d" % (name, count, each + per * extra,
                                             (" (%d %s)" % (extra, what)) if per else "", cost))
    if bad or not argv:
        if not argv:
            print(__doc__)
        return 1
    if base:
        print("%-18s %25s" % ("massing", base))
    total += base
    print("facade_budget: %d triangles%s" % (total, (" of %d" % budget) if budget else ""))
    if budget and total > budget:
        print("facade_budget: over the budget by %d: thin the bars, skin the faces off the street, widen the bays" % (total - budget))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
