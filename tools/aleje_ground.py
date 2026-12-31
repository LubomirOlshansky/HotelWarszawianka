#!/usr/bin/env python3
"""Street ground, yards and parked cars between Warszawa Centralna and Marszałkowska.

    python3 -I tools/aleje_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/aleje_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Evidence (the 3D view from above, dated street photos of 2023 to 2026; local refs only): Nowogrodzka,
Poznańska, Pankiewicza, Żurawia, Wspólna and Świętej Barbary are lined with parked cars on both
sides, most of them nose-in on the pavement; the game had one or two cars a block. The limes on the
west side of Marszałkowska are wider than the 2018 scan's crowns.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map):
- ROWS: parked cars (CARS_KEY keeps them), laid beside the road's axis by polin_ground's rules;
- WIDER: the scan's crowns widened (GROWN_KEY keeps the scan's sizes);
- SURFACES, YARD_ROWS and YARD_TREES: the ground and parking behind the street fronts;
- CYCLE_FIELDS and HATCHES: the junction paint seen from the street.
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
VERSION = 4
TAG = "aleje"
CARS_KEY = "aleje_cars"
GROWN_KEY = "aleje_grown"
TREES_KEY = "aleje_trees"
YARD_CARS_KEY = "aleje_yard_cars"
BOX = (-1250.0, 520.0, -680.0, 940.0)
STREET_BOX = (-1200.0, 540.0, -680.0, 920.0)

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

# (x0, z0, x1, z1) the crowns to widen, by how much (crown radius, top) and the widest radius: the limes
# of Marszałkowska, and the old trees of the garden on Wspólna, whose crowns touch in the view from above.
WIDER = [
    ((-815.0, 585.0, -690.0, 900.0), 1.35, 1.1, 4.4),
    ((-990.0, 770.0, -890.0, 836.0), 1.4, 1.0, 6.2),
]
WIDER_FROM = 2.0


# Yards and passages, read from the overhead grids; street photos distinguish asphalt, slabs and setts.
# Separate rings leave the green beds and through passages legible from the driving camera.
CREAM = "#c7bba6"
SLABS = "#c5beb0"
ASPHALT = "#66676a"
DARK = "#595b5d"
LAWN = "#778d50"
SETTS = "#66645f"
SURFACES = {
    # top_c: the telecom offices' rear court, pale apron and asphalt round the service wings.
    "telecom": ("parking", "#8f887c", ((-1039, 690), (-992, 673), (-987, 701), (-950, 688),
        (-943, 728), (-961, 734), (-956, 742), (-1002, 750), (-1008, 723), (-1031, 728))),
    "telecom_apron": ("concrete", CREAM, ((-1033, 690), (-997, 677), (-985, 707), (-998, 712),
        (-1005, 697), (-1030, 705))),
    "telecom_tree_bed": ("garden", LAWN, ((-965, 708), (-958, 706), (-955, 711), (-961, 715))),
    "telecom_service": ("concrete", "#b6ad9d", ((-1070, 700), (-1056, 695), (-1040, 742),
        (-1046, 764), (-1052, 748))),
    # top_c and top_s: the service lot off Żurawia and the planted tenement court behind it.
    "zurawia_lot": ("parking", DARK, ((-897, 718), (-880, 712), (-871, 740), (-884, 745), (-891, 730))),
    "zurawia_court": ("parking", ASPHALT, ((-871, 759), (-856, 753), (-856, 746), (-822, 736),
        (-815, 757), (-812, 764), (-863, 780))),
    "zurawia_tree_bed": ("garden", "#71814f", ((-829, 741), (-822, 739), (-818, 749), (-812, 751),
        (-813, 758), (-826, 762), (-835, 757))),
    # top_s: a light service court, then the wider dark yard, a second service court and the slab's lot.
    "cream_court": ("concrete", "#d0c2aa", ((-856, 822), (-842, 818), (-833, 843), (-845, 848))),
    "south_court": ("parking", ASPHALT, ((-845, 850), (-829, 844), (-821, 866), (-815, 884), (-835, 892))),
    "south_apron": ("concrete", "#b8ad9a", ((-845, 850), (-830, 845), (-825, 858), (-841, 864))),
    "office_416": ("parking", DARK, ((-825, 817), (-817, 814), (-806, 847), (-822, 852), (-826, 840))),
    "long_slab": ("parking", DARK, ((-784, 801), (-758, 793), (-744, 833), (-770, 844))),
    "wspolna_grove": ("garden", LAWN, ((-820, 798), (-784, 787), (-778, 799), (-810, 816))),
    "hoża_court": ("parking", ASPHALT, ((-813, 866), (-782, 857), (-776, 872), (-809, 883))),
    "hoża_garden": ("garden", LAWN, ((-765, 865), (-744, 857), (-740, 873), (-758, 880))),
    "hoża_walk": ("concrete", SLABS, ((-766, 865), (-745, 858), (-744, 860), (-762, 866),
        (-758, 875), (-760, 876))),
    "southwest_court": ("parking", DARK, ((-958, 868), (-927, 858), (-917, 878), (-937, 887), (-945, 882))),
    "poz_court": ("setts", "#898079", ((-916, 850), (-889, 840), (-883, 855), (-910, 865))),
    "poz_back_court": ("parking", ASPHALT, ((-898, 893), (-866, 883), (-857, 910), (-885, 921))),
    # top_sw: four parking faces between the paved aisles and the planted islands.
    "domed_lot": ("parking", ASPHALT, ((-1062, 773), (-1025, 759), (-1010, 765), (-1006, 783),
        (-1017, 792), (-1052, 805))),
    "domed_passage": ("concrete", "#cac2b2", ((-1012, 783), (-1005, 779), (-999, 788), (-993, 805),
        (-982, 834), (-993, 843), (-1002, 812))),
    # top_w: two paved back lots and a smaller yard by the green-roofed block.
    "west_lot": ("parking", "#787674", ((-1207, 626), (-1182, 617), (-1173, 642), (-1197, 651))),
    "west_office_lot": ("parking", ASPHALT, ((-1167, 624), (-1123, 609), (-1115, 632), (-1159, 648))),
    "west_green_roof": ("setts", "#87847b", ((-1157, 650), (-1116, 636), (-1110, 652), (-1150, 667))),
    "west_service_court": ("parking", "#73716b", ((-1191, 675), (-1188, 674), (-1181, 688), (-1186, 690))),
    # top_c and top_w: enclosed light wells and deeper courts along the Aleje frontage.
    "pank_north_court": ("setts", "#858481", ((-1079, 583), (-1064, 577), (-1057, 594), (-1073, 600))),
    "pank_mid_court": ("setts", "#858480", ((-1058, 606), (-1040, 600), (-1035, 617), (-1052, 624))),
    "pank_south_court": ("setts", "#88847b", ((-1047, 623), (-1024, 615), (-1016, 631), (-1038, 640))),
    "mid_front_court": ("setts", "#8b867a", ((-1059, 574), (-1040, 567), (-1035, 581), (-1054, 588))),
    "mid_rear_court": ("setts", "#85817c", ((-1005, 610), (-990, 604), (-984, 620), (-1001, 627))),
    "mid_east_court": ("setts", "#8e8982", ((-1008, 560), (-990, 554), (-985, 569), (-1002, 576))),
    "poz_north_court": ("setts", "#807e7b", ((-937, 564), (-923, 559), (-917, 572), (-932, 579))),
    "poz_south_court": ("setts", "#908980", ((-932, 586), (-914, 580), (-909, 591), (-924, 598))),
    "east_front_court": ("parking", "#68686c", ((-880, 552), (-864, 546), (-850, 577), (-871, 585))),
    # top_c: the office garden, slab passage and a separate leaf-filled circular bed.
    "palace_passage": ("concrete", SLABS, ((-884, 609), (-875, 601), (-869, 612), (-866, 629),
        (-856, 650), (-851, 668), (-841, 693), (-866, 699), (-876, 672), (-882, 652), (-880, 646))),
    "palace_parking": ("parking", "#777779", ((-864, 622), (-847, 617), (-838, 644), (-855, 650))),
    "poz_apron": ("concrete", SLABS, ((-918, 752), (-906, 747), (-900, 765), (-898, 777), (-908, 781))),
}

# The old outline stays registered to its surroundings. Replacing its fill leaves adjoining grass alone.
RECLAIMED = (
    ((-877, 878), "parking", DARK),
    ((-1161, 800), "garden", "#687c49"),
    ((-1182, 756), "parking", "#77736b"),
)

# Trees absent from the scan, with height and crown radius. Existing trees supply the larger groves.
YARD_TREES = {
    "telecom": ((-961.5, 710.2, 7.4, 2.7),),
    "zurawia_court": ((-815.8, 754.5, 8.0, 3.0),),
    "west_lot": ((-1201.8, 626.4, 5.6, 1.9),),
    "reclaimed_grove": ((-1180.0, 811.0, 8.8, 3.7), (-1163.0, 775.4, 9.5, 4.2),
        (-1173.8, 788.8, 11.0, 4.5)),
    "reclaimed_yard": ((-1199.0, 751.0, 6.7, 2.8),),
    "hoża_garden": ((-754.0, 864.5, 5.9, 2.5),),
    "west_green_roof": ((-1148.1, 654.0, 5.9, 2.4),),
}

# Bay centres from one end of a row to the other, standardised spacing, and which bays stand empty.
# Paint is reserved for rows visible in the overhead. The service lanes between double rows stay open.
# The sign of the count faces the cars toward the aisle on the appropriate side of the row.
YARD_ROWS = {
    "telecom": (
        ((-1029, 692), (-1003.0, 683.3), 11, (), True),
        ((-1028, 702), (-999.8, 692.6), -12, (2, 5), True),
        ((-1017.5, 711.1), (-1000.5, 705.4), 8, (4,), True),
        ((-973.0, 719.0), (-949.2, 711.0), 10, (4, 7), True),
        ((-970.0, 728.3), (-949.0, 721.3), -9, (1, 4), True),
        ((-965.0, 737.0), (-947.0, 731.0), 8, (2,), True),
        ((-984.5, 719.1), (-978.7, 736.5), 8, (4, 7), False),
        ((-964.8, 728.3), (-961.2, 739.1), -5, (2,), True),
        ((-1030.12, 719.96), (-1014.97, 714.91), -7, (2,), True),
        ((-1007.4, 712.39), (-987.2, 705.66), 9, (2, 5), True),
        ((-979.63, 703.15), (-949.34, 693.06), 13, (0, 2, 3, 5, 7, 9, 11), True),
    ),
    "zurawia_lot": (
        ((-892.3, 723.4), (-887.3, 738.4), 7, (2, 4), True),
        ((-881.5, 718.0), (-876.5, 733.0), -7, (1, 3, 5), True),
    ),
    "zurawia_court": (
        ((-864.7, 769.2), (-851.7, 764.8), -6, (0, 2), False),
        ((-851.2, 757.8), (-846.0, 756.0), 3, (1,), False),
    ),
    "cream_court": (
        ((-851.5, 826.2), (-845.8, 843.3), -8, (1, 4, 7), False),
        ((-844.7, 823.8), (-838.8, 841.5), 8, (1, 6), False),
        ((-836.25, 833.99), (-833.73, 841.57), -4, (1, 2), False),
    ),
    "south_court": (
        ((-838.3, 853.5), (-827.4, 886.2), -13, (1, 3, 5, 8, 10), False),
        ((-831.0, 852.4), (-828.0, 861.4), 4, (1, 2), False),
    ),
    "office_416": (
        ((-819.95, 828.96), (-814.07, 846.63), 8, (1, 2, 6), True),
        ((-825.17, 830.7), (-823.49, 835.75), -3, (1,), True),
    ),
    "long_slab": (
        ((-772.24, 804.68), (-761.31, 837.49), -14, (0, 2, 4, 6, 8, 9, 11, 12), False),
        ((-762.75, 801.52), (-751.82, 834.33), 14, (0, 1, 3, 5, 6, 7, 9, 12, 13), False),
    ),
    "domed_lot": (
        ((-1055.62, 777.80), (-1022.80, 766.88), -14, (1, 4, 5, 7, 10, 12), False),
        ((-1020.15, 770.73), (-1010.05, 767.37), 5, (1, 2, 3), False),
        ((-1052.14, 788.24), (-1009.23, 773.95), 18, (1, 5, 6, 10, 12, 13, 14, 15, 16), False),
        ((-1050.76, 794.63), (-1007.85, 780.34), -18, (2, 4, 7, 8, 9, 10, 12, 13, 15, 16), False),
    ),
    "west_lot": (
        ((-1200.9, 630.4), (-1195.8, 645.7), 7, (0, 2, 3, 5), True),
        ((-1187.6, 623.5), (-1181.9, 640.6), -8, (2, 3, 5, 6), True),
    ),
    "west_office_lot": (
        ((-1163.61, 629.82), (-1128.27, 618.05), -15, (1, 3, 4, 6, 7, 8, 10, 11, 12), True),
        ((-1160.15, 638.15), (-1119.76, 624.70), 17, (1, 2, 3, 5, 7, 8, 9, 11, 12, 14, 15), True),
    ),
    "reclaimed_poz": (
        ((-886.0, 868.3), (-882.8, 877.9), 5, (1, 2), False),
    ),
    "reclaimed_west": (
        ((-1210.01, 747.85), (-1204.13, 765.52), -8, (1, 2, 4, 5, 7), False),
        ((-1190.9, 765.2), (-1187.5, 775.4), 5, (0, 3), False),
    ),
    "poz_apron": (
        ((-910.0, 755.8), (-904.5, 772.3), -8, (0, 2, 5, 7), False),
    ),
    "southwest_court": (
        ((-942.0, 868.0), (-929.0, 863.6), -6, (2, 3, 5), False),
    ),
    "poz_back_court": (
        ((-894.34, 899.45), (-876.67, 893.57), -8, (1, 3, 5, 7), False),
    ),
}

# Red approaches meet the ends of the existing zebras; the zebra paint keeps its own layer.
CYCLE_FIELDS = (
    ((-944.4, 607.9), (-942.0, 614.8), 2.35),
    ((-940.3, 619.5), (-938.5, 625.1), 2.35),
    ((-938.0, 629.6), (-935.9, 636.4), 2.35),
    ((-1235.9, 709.8), (-1233.8, 715.0), 2.35),
    ((-1231.8, 718.4), (-1229.4, 725.1), 2.35),
    ((-1227.4, 730.2), (-1224.9, 736.9), 2.35),
    ((-1165.1, 905.6), (-1163.7, 910.0), 2.3),
)
# Keep the paint to the little parking noses, away from the crossings themselves.
HATCHES = (
    ((-946.4, 623.1), (-947.2, 620.2), (-950.3, 621.6)),
    ((-931.1, 619.8), (-929.6, 617.6), (-925.6, 617.8)),
    ((-930.15, 633.0), (-928.55, 634.5), (-926.25, 640.4)),
    ((-911.95, 703.85), (-908.65, 707.55), (-906.25, 706.55)),
    ((-908.6, 718.8), (-905.0, 719.7), (-903.7, 723.5)),
    ((-912.2, 754.1), (-915.2, 752.0), (-911.9, 750.6)),
    ((-894.05, 800.55), (-898.75, 802.35), (-898.35, 798.35)),
    ((-884.2, 796.8), (-881.4, 800.0), (-880.4, 795.8)),
    ((-1172.1, 700.4), (-1170.8, 697.8), (-1167.4, 698.8)),
    ((-1215.3, 727.0), (-1218.4, 728.2), (-1216.7, 732.6)),
)


def _here(x, z, box=BOX):
    return box[0] < x < box[2] and box[1] < z < box[3]


def _present(out):
    return any(r.get("name") == "Jana Pankiewicza" for r in out.get("roads", []))


def _others(out):
    p = out.get("parked", [])
    own = {tuple(c) for c in out.get(CARS_KEY, [])}
    return [p[i:i + 4] for i in range(0, len(p) - 3, 4) if _here(p[i], p[i + 1], STREET_BOX) and (p[i], p[i + 1]) not in own]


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
    trunks = [(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6) if _here(trees[i], trees[i + 1], STREET_BOX)]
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


def _flat(points):
    return [round(v, 2) for p in points for v in p]


def _surface(kind, tone, points):
    return {"k": kind, "p": _flat(points), "tone": tone, TAG: 1}


def _surfaces():
    round_bed = [(-867.4 + 2.2 * math.cos(i * math.tau / 14),
                  665.2 + 2.2 * math.sin(i * math.tau / 14)) for i in range(14)]
    return [_surface(*s) for s in SURFACES.values()] + [_surface("flowerbed", "#596e42", round_bed)]


def _reclaimed(surfaces):
    from object_audit import inside, pts
    return [(s, k, tone) for p, k, tone in RECLAIMED for s in surfaces
            if (s["k"] == "construction" or (s.get(TAG) == 1 and s.get("tone") == tone))
            and inside(p, pts(s["p"]))]


def _road_finishes(out):
    """Use the finished roads' own widths and caps, including the tapered ends on Poznańska."""
    for road in out["roads"]:
        p = road["p"]
        z0, z1 = sorted((p[1], p[-1]))
        if road.get("name") == "Poznańska" and 544 <= z0 < z1 <= 812:
            yield road, "setts", SETTS
        elif road["k"] == "service":
            if any(math.dist(p[:2], a) < 0.12 and math.dist(p[-2:], b) < 0.12 for a, b in SLAB_DRIVES):
                yield road, "concrete", SLABS


SLAB_DRIVES = (
    ((-861.1, 702.5), (-865.9, 651.0)),
    ((-850.1, 699.0), (-867.2, 647.0)),
    ((-867.2, 647.0), (-881.2, 606.1)),
    ((-987.1, 840.4), (-1004.7, 792.5)),
    ((-1002.1, 784.6), (-999.4, 791.9)),
    ((-1004.7, 792.5), (-1009.6, 787.3)),
    ((-984.1, 848.6), (-987.1, 840.4)),
    ((-999.4, 791.9), (-994.6, 804.7)),
)


class YardLayout:
    """The same footprint tests choose the bays and audit them on the finished map."""

    def __init__(self, out):
        from object_audit import Grid, World, pts
        from parked_thin import Lanes
        self.world = World(out)
        self.lanes = Lanes(out)
        self.barriers = Grid(pad=3.5)
        self.crossings = Grid(pad=5.0)
        self.hatches = Grid(pad=3.0)
        for hatch in HATCHES:
            self.hatches.add(list(hatch), None)
        for s in out.get("lines", []):
            if s["k"] in ("wall", "retaining_wall", "fence", "hedge", "guard_rail"):
                self._add(self.barriers, pts(s["p"]), 0.25)
        for p in out.get("paths", []):
            if p["k"] in ("zebra", "cyclecross", "cycle"):
                self._add(self.crossings, pts(p["p"]), p.get("w", 2.2) * 0.5)
        for p, q, w in CYCLE_FIELDS:
            self._add(self.crossings, [p, q], w * 0.5)
        trees = out["trees3d"]
        self.trees = {(trees[i], trees[i + 1]) for i in range(0, len(trees), 6)
                      if _here(trees[i], trees[i + 1])}

    @staticmethod
    def _add(grid, points, width):
        x0, z0, x1, z1 = BOX
        for a, b in zip(points, points[1:]):
            if a != b and min(a[0], b[0]) < x1 and max(a[0], b[0]) > x0 \
                    and min(a[1], b[1]) < z1 and max(a[1], b[1]) > z0:
                grid.add([a, b], width)

    def obstacle(self, car, yard=True):
        from deska_ground import _corners
        from object_audit import crosses, inside, seg_d
        from parked_thin import JUNCTION_EDGE, JUNCTION_R, lane_gaps
        p = tuple(car[:2])
        poly = _corners(car[:3])
        edges = list(zip(poly, poly[1:] + poly[:1]))
        samples = poly + [p] + [((a[0] + b[0]) * 0.5, (a[1] + b[1]) * 0.5) for a, b in edges]

        def meets(a, b):
            return inside(a, poly) or inside(b, poly) or any(crosses(a, b, u, v) for u, v in edges)

        def near_segment(a, b, width):
            return meets(a, b) or any(seg_d(q, a, b)[0] < width for q in poly) \
                or any(seg_d(q, u, v)[0] < width for q in (a, b) for u, v in edges)

        buildings = {id(ring): (ring, height) for q in samples
                     for ring, (_, height) in self.world.blds.near(q)}
        for ring, height in buildings.values():
            if height >= 0.5 and (any(inside(q, ring) for q in poly)
                    or any(meets(a, b) for a, b in zip(ring, ring[1:] + ring[:1]))):
                return "a building"
        gap = min((g[0] for g in lane_gaps(self.lanes, car[:3])), default=math.inf)
        if gap < 0.03:
            return "a traffic lane"
        if gap < JUNCTION_EDGE and self.lanes.near_junction(*p, JUNCTION_R):
            return "the lane clearance at a junction"
        if yard and any(self.world.lane_gap(q)[0] < 0.05 for q in samples):
            return "a service aisle or street"
        if any(near_segment(a, b, w) for (a, b), w in self.crossings.near(p)):
            return "a zebra or cycle field"
        if any(near_segment(a, b, w) for (a, b), w in self.barriers.near(p)):
            return "a wall, fence or hedge"
        if any(inside(p, hatch) or any(meets(a, b) for a, b in zip(hatch, hatch[1:] + hatch[:1]))
               for hatch, _ in self.hatches.near(p)):
            return "a hatched corner"
        if any(math.dist(p, t) < 2.65 and (inside(t, poly) or min(seg_d(t, a, b)[0] for a, b in edges) < 0.22)
               for t in self.trees):
            return "a tree trunk"
        return None

    def tree_clear(self, p):
        from object_audit import seg_d
        return not self.world.in_building(p, 0.5) and self.world.lane_gap(p)[0] > 0.6 \
            and not self.world.on_line(self.world.foot, p) \
            and all(seg_d(p, a, b)[0] > w + 0.25 for (a, b), w in self.barriers.near(p))


def _conflict(car, others):
    from deska_ground import _boxes_meet
    # under 2.2 m between centres counts as two cars on one spot (object_audit's P11)
    return next((other for other in others if math.dist(car[:2], other[:2]) < 4.6
                 and (math.dist(car[:2], other[:2]) < 2.2 or _boxes_meet(car[:3], other[:3]))), None)


def _mark(kind, *points, **style):
    return {"k": kind, "p": _flat(points), "src": TAG, **style}


def _street_paint():
    marks = [_mark("cyclefill", a, b, w=w) for a, b, w in CYCLE_FIELDS]
    for tip, a, b in HATCHES:
        marks.append(_mark("parking_bay", tip, a, b, tip))
        for fraction in (0.33, 0.55, 0.77):
            p, q = (tuple(x + (y - x) * fraction for x, y in zip(tip, end)) for end in (a, b))
            marks.append(_mark("stripe", p, q))
    return marks


def _old_cycle_fill(mark):
    """Match the narrow approaches being widened so two red strips never share an edge."""
    from object_audit import pts, seg_d
    if mark["k"] != "cyclefill" or mark.get("src") or mark.get("dk", -1) >= 0:
        return False
    p = pts(mark["p"])
    return any(all(seg_d(q, a, b)[0] < 0.86 for q in p) for a, b, _ in CYCLE_FIELDS)


def _yard_parking(layout, others):
    """Lay bays before cars; an empty bay may still show its paint."""
    from florian_ground import yaw_along
    marks, by_yard = [], {}
    for name, rows in YARD_ROWS.items():
        cars = []
        for a, b, count, empty, paint in rows:
            n = abs(count)
            length = math.dist(a, b)
            ux, uz = (b[0] - a[0]) / length, (b[1] - a[1]) / length
            sign = 1 if count > 0 else -1
            sx, sz = -uz * sign, ux * sign
            step = length / (n - 1)
            yaw = yaw_along(sx, sz)
            dividers = set()
            for i in range(n):
                x, z = (round(a[0] + ux * i * step, 2), round(a[1] + uz * i * step, 2))
                car = [x, z, yaw, (i * 7 + len(cars) + len(by_yard) * 3) % 10]
                if layout.obstacle(car):
                    continue
                if paint:
                    dividers.update((i, i + 1))
                if i not in empty and (x, z) not in EMPTY and not _conflict(car, others):
                    cars.append(car)
                    others.append(car)
            for i in sorted(dividers):
                x, z = a[0] + ux * (i - 0.5) * step, a[1] + uz * (i - 0.5) * step
                marks.append(_mark("parking_bay", (x - sx * 2.25, z - sz * 2.25),
                                   (x + sx * 2.25, z + sz * 2.25)))
        by_yard[name] = cars
    return by_yard, marks


def _local_rows(flat, stride):
    return [flat[i:i + stride] for i in range(0, len(flat), stride) if _here(flat[i], flat[i + 1])]


def _new_trees(out, layout, parked):
    if len(out["trees3d_crown"]) * 6 != len(out["trees3d"]):
        raise ValueError("aleje_ground: trees3d and trees3d_crown are out of step")
    rows = []
    for group in YARD_TREES.values():
        for x, z, h, r in group:
            p = (x, z)
            if not layout.tree_clear(p) or any(math.dist(p, t) < 2.4 for t in layout.trees) \
                    or any(math.dist(p, car[:2]) < 2.5 for car in parked):
                continue
            rows.append([x, z, h, r, round(h * 0.38, 2), 0])
            layout.trees.add(p)
    # Keep the blocks that other passes append at the tail so they stay fixed points.
    flat = out["trees3d"]
    scales = out["trees3d_crown"]
    last = {tuple(t) for key in ("deska_trees", "krasinskich_trees") for t in out.get(key, [])}
    at = len(scales)
    while at and tuple(flat[6 * (at - 1):6 * (at - 1) + 2]) in last:
        at -= 1
    out["trees3d"][6 * at:6 * at] = [v for row in rows for v in row]
    scales[at:at] = [100] * len(rows)
    out[TREES_KEY] = [row[:2] for row in rows]


# Places left empty: a car there would touch its neighbour's doors or stand on a hatched corner.
EMPTY = {(-900.5, 708.66), (-929.83, 638.64), (-908.88, 703.59), (-814.07, 846.63), (-819.95, 828.96)}
# Small corrections to v1 bays whose nominal footprint touches a kerb, trunk or wall.
STREET_ADJUST = {
    (-959.58, 628.74): (-959.58, 628.99),
    (-938.17, 647.73): (-938.67, 647.73),
    (-936.23, 653.57): (-936.48, 653.57),
    (-895.66, 788.82): (-895.91, 788.82),
    (-893.84, 794.69): (-894.09, 794.69),
    (-1087.14, 626.4): (-1087.39, 626.4),
    (-910.2, 815.13): (-910.2, 815.38),
    (-776.29, 787.33): (-776.20, 787.60),
}


def _undo(out):
    """Take this pass's cars, crowns, paint and new surfaces out, leaving the three original rings."""
    from polin_ground import _take_out
    surfaces = out.get("surfaces", [])
    for s, _, _ in _reclaimed(surfaces):
        if s.pop(TAG, None) == 1:
            s["k"] = "construction"
            s.pop("tone", None)
    out["surfaces"] = [s for s in surfaces if s.get(TAG) != 1]
    out["markings"] = [m for m in out.get("markings", []) if m.get("src") != TAG]
    trees, gone = _take_out(out["trees3d"], 6, out.pop(TREES_KEY, []))
    out["trees3d"] = trees
    out["trees3d_crown"] = [c for i, c in enumerate(out["trees3d_crown"]) if i not in gone]
    was = {(x, z): (h, r) for x, z, h, r in out.pop(GROWN_KEY, [])}
    for i in range(0, len(trees) - 5, 6):
        if (trees[i], trees[i + 1]) in was:
            trees[i + 2], trees[i + 3] = was[(trees[i], trees[i + 1])]
    own = out.pop(CARS_KEY, []) + out.pop(YARD_CARS_KEY, [])
    out["parked"], _gone = _take_out(out.get("parked", []), 4, own)


def _widened(x, z, h, r):
    """The top and radius a tree gets from WIDER, or None for a tree that keeps the scan's."""
    for box, wide, tall, widest in WIDER:
        if _here(x, z, box) and WIDER_FROM <= r < widest:
            return round(h * tall, 2), round(min(r * wide, widest), 2)
    return None


def apply(out):
    """Lay the surveyed ground on a finished map, or replace this pass's previous work."""
    if not _present(out):
        return "aleje_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "aleje_ground: already in place"
    from bake_osm import point_in_poly
    from varso_lot import LOTS
    _undo(out)
    trees = out["trees3d"]
    grown = []
    for i in range(0, len(trees) - 5, 6):
        x, z, h, r = trees[i:i + 4]
        wider = _widened(x, z, h, r)
        if wider:
            grown.append([x, z, h, r])
            trees[i + 2], trees[i + 3] = wider
    out[GROWN_KEY] = grown

    layout = YardLayout(out)
    parked = out["parked"]
    existing = _local_rows(parked, 4)
    street = [car for car in car_rows(out) if tuple(car[:2]) not in EMPTY]
    for car in street:
        car[:2] = STREET_ADJUST.get(tuple(car[:2]), car[:2])
    street = [car for i, car in enumerate(street) if _conflict(car, street[:i]) is None]
    _new_trees(out, layout, existing + street)
    by_yard, bay_paint = _yard_parking(layout, existing + street)
    yard = [car for rows in by_yard.values() for car in rows]
    at = len(parked)
    while at and any(point_in_poly(parked[at - 4], parked[at - 3], p) for p in LOTS.values()):
        at -= 4
    parked[at:at] = [v for row in street + yard for v in row]
    out[CARS_KEY], out[YARD_CARS_KEY] = [c[:2] for c in street], [c[:2] for c in yard]

    for surface, kind, tone in _reclaimed(out["surfaces"]):
        surface.update({"k": kind, "tone": tone, TAG: 1})
    out["surfaces"].extend(_surfaces())
    for road, kind, tone in _road_finishes(out):
        road.update(s=kind, tone=tone)

    marks = [m for m in out["markings"] if not _old_cycle_fill(m)]
    # road_layers rebuilds track marks at the end every time it runs.
    at = next((i for i, m in enumerate(marks) if m["k"] == "track"), len(marks))
    marks[at:at] = bay_paint + _street_paint()
    out["markings"] = marks
    out[STAMP] = VERSION
    return (f"aleje_ground: {len(street)} street cars, {len(yard)} yard cars, "
            f"{len(grown)} wider trees, {len(out[TREES_KEY])} new trees")


def check(out):
    """Check the stamped features and each car's full footprint, on the map as served."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    surfaces = out["surfaces"]
    reclaimed = _reclaimed(surfaces)
    if len(reclaimed) != len(RECLAIMED) or any(s["k"] != k or s.get("tone") != tone or s.get(TAG) != 1
                                              for s, k, tone in reclaimed):
        return "one of the three old building sites is missing or still brown earth"
    if [s for s in surfaces if s.get(TAG) == 1 and all(s is not row[0] for row in reclaimed)] != _surfaces():
        return "a yard or passage surface is missing or doubled"
    finishes = list(_road_finishes(out))
    if not finishes or any(r.get("s") != kind or r.get("tone") != tone for r, kind, tone in finishes):
        return "the Poznańska setts or a slab passage has lost its finish"
    trees, scales = out["trees3d"], out["trees3d_crown"]
    if len(scales) * 6 != len(trees):
        return "trees3d and trees3d_crown are out of step"
    layout = YardLayout(out)
    mine = {tuple(p) for p in out.get(TREES_KEY, [])}
    if not mine or not mine <= layout.trees or any(not layout.tree_clear(p) for p in mine):
        return "a yard tree is missing or in a house, passage or lane"
    heights = {(x, z): (h, r) for x, z, h, r, _, _ in _local_rows(trees, 6)}
    grown = out.get(GROWN_KEY, [])
    if not grown or any(heights.get((x, z), 0) != _widened(x, z, h, r) for x, z, h, r in grown):
        return "a Marszałkowska lime or a garden tree has lost its crown"

    street = {tuple(p) for p in out.get(CARS_KEY, [])}
    yard = {tuple(p) for p in out.get(YARD_CARS_KEY, [])}
    parked = _local_rows(out["parked"], 4)
    other = [c for c in parked if tuple(c[:2]) not in yard]
    by_yard, bay_paint = _yard_parking(layout, other)
    expected = {tuple(c[:2]): c[2:] for cars in by_yard.values() for c in cars}
    if not expected or yard != expected.keys():
        return "a surveyed yard row is missing or has lost its parking clearance"
    tagged = [m for m in out["markings"] if m.get("src") == TAG]
    if tagged != bay_paint + _street_paint() or any(_old_cycle_fill(m) for m in out["markings"]):
        return "the bay, hatch or cycle paint is missing or doubled"
    if len(street) < LEAST or not (street | yard) <= {tuple(c[:2]) for c in parked}:
        return "a parked car is missing"
    for i, car in enumerate(parked):
        p = tuple(car[:2])
        if p not in street and p not in yard:
            continue
        obstacle = layout.obstacle(car, yard=p in yard)
        if obstacle:
            return f"the parked car at {p} overlaps {obstacle}"
        if p in yard and car[2:] != expected[p]:
            return f"the parked car at {p} is turned or painted differently from its bay"
        conflict = _conflict(car, parked[:i] + parked[i + 1:])
        if conflict:
            return f"the parked cars at {p} and {tuple(conflict[:2])} overlap"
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
