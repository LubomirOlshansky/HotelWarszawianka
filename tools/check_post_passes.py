"""Are the bake's post-passes a fixed point on the committed map?

The rule (docs/architecture/decisions.md): the map changes only through stamp-guarded, idempotent
post-passes on main's centrum.json, each listed in this file (`passes()` below). A new pass joins
that list in the same change.

Usage: python3 -I tools/check_post_passes.py [MAP_DIR] [--only=a,b] [--verbose]

bake_osm.py ends with passes that each run on a finished map (road_fixes, lane_tapers,
zamek_ramps, defilad_obelisk, object_fixes, ..., lane_links, object_types, parked_thin, barrier_tiers, barrier_gates, signal_bindings, bake_furniture last) and the same code is re-run on main's map whenever its rules
change. A pass that is not idempotent drifts the map every time it is run, so a re-bake and a
re-run disagree. This runs each pass once, alone, on a fresh copy of MAP_DIR/centrum.json (default
game/map; nothing is written) and fails when the map changed. It needs no raw data, only
centrum.json, terrain.json and lod2.* (tools/map_pack.py fetch). Verify step `postpasses`.
The from-scratch comparison with the raw data (Mac only) is `tools/diff_map.py`, see
docs/changes/2026-11-14-bake-reproduces-main.md.
"""
import copy
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)


def canon(d):
    return json.dumps(d, sort_keys=True, separators=(",", ":"))


def passes(map_dir):
    import road_fixes, lane_tapers, lane_lines, road_layers, open_passages, zamek_ramps, defilad_obelisk, kladka, kladka_ground, lim_bridge, object_fixes, road_profiles, rail_covers, lane_links, parked_thin, object_types, varso_lot, barrier_gates, barrier_tiers, powisle_ground, quay_water, roof_parts, bankowy_ground, deska_ground, mlotek_carpark, praga_beach, karowa_road, karowa_heights, ujazdowskie_ground, mdm_ground, florian_ground, hala_mirowska_ground, teatralny_ground, ujazdowski_ground, plac_zamkowy_ground, polin_ground, pkin_ground, powstancow_square, mdm_square_ground, zbawiciela_ground, heli_reel_ground, bulwar_syrenka_ground, bulwary_ground, krasinskich_ground, legia_ground, krzyzy_ground, radoslawa_ground, karowa_park, krakowskie_ground, aleje_ground, narodowy_ground, stare_miasto_ground, zacheta_ground, powisle_squares_ground, mariensztat_ground, saska_ground, gdanska_ground, wola_west_ground
    import plac_bankowy_ground
    import nowy_swiat_ground
    import signal_bindings
    import bake_furniture
    import marszalkowska_ground
    return [
        ("road_fixes", lambda d: road_fixes.apply(d)),
        ("lane_tapers", lambda d: lane_tapers.apply(d)),
        ("zamek_ramps", lambda d: zamek_ramps.apply(d, map_dir)),
        ("defilad_obelisk", lambda d: defilad_obelisk.apply(d, map_dir)),
        ("kladka", lambda d: kladka.apply(d, map_dir)),
        ("lim_bridge", lambda d: lim_bridge.apply(d, map_dir)),
        ("object_fixes", lambda d: object_fixes.apply(d)),
        ("road_profiles", lambda d: road_profiles.apply(d, map_dir)),
        # Karowa's bridge and roads at their surveyed widths (2026-12-22), stamped, replaces its own
        ("karowa_road", lambda d: karowa_road.apply(d, map_dir)),
        # The bend and the deck at their surveyed heights (2026-12-25), stamped, replaces karowa_road's corridors
        ("karowa_heights", lambda d: karowa_heights.apply(d, map_dir)),
        # Karowa's park, trees and upper street (2026-12-22), stamped, keeps every list index
        ("karowa_park", lambda d: karowa_park.apply(d)),
        ("rail_covers", lambda d: rail_covers.apply(d, map_dir)),
        # Plac Bankowy's car park markings and arrows (2026-12-16), stamped, replaces its own src; before
        # lane_links, which reads the arrows as the approaches' turn codes
        ("bankowy_ground", lambda d: bankowy_ground.apply(d)),
        # The streets under open buildings (2026-12-23), before lane_links (it reads the joined graph)
        ("open_passages", lambda d: open_passages.apply(d)),
        ("lane_links", lambda d: lane_links.apply(d)),
        # W3 of the walls look (TD-25): on a typed map only its v2 fixes run, once (the stamp's v)
        ("object_types", lambda d: object_types.apply(d, map_dir)),
        ("parked_thin", lambda d: parked_thin.apply(d, map_dir)),
        # Rondo Radosława and Arkadia (2026-12-23), before varso_lot and deska_ground (they append behind it)
        ("radoslawa_ground", lambda d: radoslawa_ground.apply(d)),
        # Saska Kępa's gardens and parked cars (2026-12-26), after parked_thin, replaces its own tag
        ("saska_ground", lambda d: saska_ground.apply(d)),
        ("plac_bankowy_ground", plac_bankowy_ground.apply),
        ("marszalkowska_ground", lambda d: marszalkowska_ground.apply(d, map_dir)),
        ("nowy_swiat_ground", lambda d: nowy_swiat_ground.apply(d)),
        ("varso_lot", lambda d: varso_lot.apply(d)),
        # The Praga bank at Most Świętokrzyski (2026-12-22): beach and woods, replaces its own tag
        ("praga_beach", lambda d: praga_beach.apply(d)),
        # The Praga bank at the footbridge (2026-12-24): wood, groyne and lawns, replaces its own tag
        ("kladka_ground", lambda d: kladka_ground.apply(d)),
        # WTS DESKA's garden, lawn and car park (2026-12-18), before barrier_gates (it reads the hedges)
        ("deska_ground", lambda d: deska_ground.apply(d)),
        # Plac Trzech Krzyży after its rebuild (2026-12-22), before barrier_gates (it reads the rails)
        ("krzyzy_ground", lambda d: krzyzy_ground.apply(d)),
        # The Plac Konstytucji (MDM) car park's surface, bays and lot kerbs (2026-12-22)
        ("mdm_ground", lambda d: mdm_ground.apply(d)),
        # The square round it: young trees, slabs, tram bed (2026-12-23), stamped, keeps its own trees
        ("mdm_square_ground", lambda d: mdm_square_ground.apply(d)),
        # Plac Zbawiciela (F 2026-12-24, a reel frame), stamped, replaces its own
        ("zbawiciela_ground", lambda d: zbawiciela_ground.apply(d)),
        # The park, trees, cars and house colours round St Florian's Cathedral (2026-12-23), same place
        ("florian_ground", lambda d: florian_ground.apply(d)),
        # Zacheta and Plac Grzybowski (squares plan F6 and E7, 2026-12-26), stamped, replaces its own
        ("zacheta_ground", lambda d: zacheta_ground.apply(d)),
        # Hala Mirowska (F 2026-12-24, a reel frame), stamped, replaces its own
        ("hala_mirowska_ground", lambda d: hala_mirowska_ground.apply(d)),
        # Plac Teatralny and Moliera (squares plan F5, 2026-12-26), stamped, replaces its own
        ("teatralny_ground", lambda d: teatralny_ground.apply(d)),
        # Zamek Ujazdowski (F 2026-12-24, a reel frame), stamped, replaces its own
        ("ujazdowski_ground", lambda d: ujazdowski_ground.apply(d)),
        # The square round the POLIN museum (2026-12-24), stamped, replaces its own tag, trees and cars
        ("polin_ground", lambda d: polin_ground.apply(d)),
        # Round the Palace of Culture (2026-12-25), stamped, replaces its own cars and trees
        ("pkin_ground", lambda d: pkin_ground.apply(d)),
        # Plac Zamkowy's pavings (2026-12-24), replaces its own tag
        ("plac_zamkowy_ground", lambda d: plac_zamkowy_ground.apply(d)),
        # The Old Town's lanes and yards and Podwale (2026-12-26), replaces its own tag
        ("stare_miasto_ground", lambda d: stare_miasto_ground.apply(d)),
        ("powisle_ground", lambda d: powisle_ground.apply(d)),
        # Aleje Ujazdowskie before Pod Gigantami (2026-12-23), stamped, replaces its own tag
        ("ujazdowskie_ground", lambda d: ujazdowskie_ground.apply(d)),
        # The helicopter reel's bank and garden lane (2026-12-23), stamped, replaces its own tag
        ("heli_reel_ground", lambda d: heli_reel_ground.apply(d)),
        # The car park beside Młotek (2026-12-22), stamped, replaces its own src
        ("mlotek_carpark", lambda d: mlotek_carpark.apply(d)),
        # Plac Powstańców Warszawy's gravel, walks and trees (2026-12-22), stamped, replaces its own
        ("powstancow_square", lambda d: powstancow_square.apply(d)),
        # Plac Krasińskich's setts, slabs, trees and walks (2026-12-23), stamped, replaces its own src
        ("krasinskich_ground", lambda d: krasinskich_ground.apply(d)),
        # The ground round Stadion Leguminy and Torwar (2026-12-24), stamped, replaces its own tag
        ("legia_ground", lambda d: legia_ground.apply(d)),
        # Krakowskie Przedmieście by Copernicus (2026-12-26), replaces its own tag, its cars stay
        ("krakowskie_ground", lambda d: krakowskie_ground.apply(d)),
        # The streets behind Aleje (2026-12-26), stamped, replaces its own cars
        ("aleje_ground", lambda d: aleje_ground.apply(d)),
        # Round Stadion Narodowy and Most Poniatowskiego's towers (2026-12-26), stamped, replaces its own tag
        ("narodowy_ground", lambda d: narodowy_ground.apply(d)),
        # Lower Powiśle's streets and yards (2026-12-26), stamped, replaces its own cars, trees and lawns
        ("powisle_squares_ground", lambda d: powisle_squares_ground.apply(d)),
        # Mariensztat and Bednarska (2026-12-26), stamped, replaces its own tag, trees and cars
        ("mariensztat_ground", lambda d: mariensztat_ground.apply(d)),
        # Arkadia and Dworzec Gdański (2026-12-26), stamped, replaces its own tag
        ("gdanska_ground", lambda d: gdanska_ground.apply(d)),
        # Western Wola: the museum, 19. Dzielnica, Rondo Daszyńskiego (2026-12-26), stamped, replaces its own
        ("wola_west_ground", lambda d: wola_west_ground.apply(d)),
        # The river up to the Bella Wiślana quay wall and the Patton steps (2026-12-11)
        ("quay_water", lambda d: quay_water.apply(d)),
        # Lane lines and the lane graph led through every lane change (2026-12-24), stamped by node
        ("lane_lines", lambda d: lane_lines.apply(d)),
        # Beds, kerb lines, lane lines and wheel tracks made to fit the finished asphalt (2026-12-23)
        ("road_layers", lambda d: road_layers.apply(d)),
        # The boulevard from Most Świętokrzyski to the railway bridge (2026-12-23), replaces its own tag
        ("bulwar_syrenka_ground", lambda d: bulwar_syrenka_ground.apply(d)),
        ("bulwary_ground", lambda d: bulwary_ground.apply(d)),
        # The Platinum Towers' cores up to their wall strips (2026-12-11)
        ("roof_parts", lambda d: roof_parts.apply(d)),
        ("barrier_tiers", lambda d: barrier_tiers.apply(d, map_dir)),
        # W8 of the walls look (TD-25): the gates and gaps, after every line pass (they read the lines' final sc and hz)
        ("barrier_gates", lambda d: barrier_gates.apply(d, map_dir)),
        ("signal_bindings", signal_bindings.apply),
        ("bake_furniture", lambda d: bake_furniture.apply(d, map_dir)),
    ]


def changed_keys(a, b):
    return [k for k in sorted(set(a) | set(b)) if canon(a.get(k)) != canon(b.get(k))]


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    opt = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "1") for a in argv if a.startswith("--"))
    map_dir = os.path.abspath(args[0] if args else os.path.join(HERE, "..", "game", "map"))
    with open(os.path.join(map_dir, "centrum.json"), encoding="utf-8") as f:
        base = json.load(f)
    only = opt["only"].split(",") if "only" in opt else None
    bad = 0
    for name, run in passes(map_dir):
        if only and name not in only:
            continue
        d = copy.deepcopy(base)
        msg = run(d)
        keys = changed_keys(base, d)
        if opt.get("verbose") and msg:
            print("  %s: %s" % (name, str(msg)[:300]))
        print("%-13s %s" % (name, "fixed point" if not keys else "CHANGES the map: " + ", ".join(keys)))
        bad += bool(keys)
    print("check_post_passes: %s" % ("OK" if not bad else "FAIL (%d passes drift)" % bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
