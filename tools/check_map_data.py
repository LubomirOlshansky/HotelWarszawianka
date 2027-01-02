#!/usr/bin/env python3
"""Check the baked map data and the prebuilt city without opening Godot.

    python3 -I tools/check_map_data.py [--KEY=N] [--fresh]
    python3 -I tools/check_map_data.py --inputs

Checks game/map/centrum.json against the counts the last full bake produced (a re-bake
that changes them must say so and update EXPECTED below in the same change), that the
lane graph and the Palm are present. Loop 3c: the counts over the sectors, after lot edits
(tools/bake_sectors.py: index.json and sectors/<i>_<j>.json; a point thing near a border is in
both sectors' files, so each sector counts the ones standing in its own square), every
sector's file and prebuilt scene there. Checks the shares of dark and saturated road samples
in the baked lamp-light map for each bridge with generated lamps.

Loop 3d-1: the split and the prebuilt sectors (index.json, sectors/*, index.res, proxies.scn,
shared/) are derived and not committed: when they are missing this says "missing: run
tools/setup_map.sh" (a WARN, not a FAIL). Freshness is by content: bake_sectors.py writes
sectors/split.stamp (the SHA-256 of what it read) and bake_city.gd writes sectors/city.stamp
(the split's digest and the SHA-256 of the maps and scripts it builds from); a stamp that
doesn't match today's files is a WARN (stale: re-run, see docs/DEVELOPMENT.md "Sectors and streaming").

--fresh[ --barriers=LOOK][ --fence-v2][ --fence-answers=off|on]: exit 0 when the split and the prebuilt sectors are
there and match their inputs, 3 when either is missing or stale (tools/setup_map.sh
--if-needed and tools/verify.sh use it). The prebuilt resource headers must use 64 KiB zstd blocks.
With --barriers=typed a city stamped with another walls look counts as stale
(tools/export_android.sh --skip-city).
The fence answers must match the data switch or its explicit override.

--inputs: no map needed. Follows game/tools/bake_city.gd through the scripts it reaches (res://
paths, `extends`, class_name uses, comments left out) and fails when a reached script, or a
res://data/ file a reached script names, is not a city input here and in bake_city.gd's
CITY_INPUTS (2026-12-01: 26 scripts and 5 data files were missing, so a change to one of them,
props.gd say, left the prebuilt city "fresh"). A change to a city input needs the usual re-bake.

Prints one line per check: OK / WARN / FAIL. Exits 1 if any check fails.
Reads only; writes nothing.
"""
import io
import ast
import hashlib
import json
import math
import os
import re
import struct
import sys
from collections import Counter
from pathlib import Path

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
MAP = os.path.join(ROOT, "game", "map")
sys.path.insert(0, os.path.join(ROOT, "tools"))
from bake_lights import BRIDGE_MIN_LENGTH, BRIDGE_SPACING, SCALE
from bake_sectors import apply_lot_edits, road_rule_marks
from bake_water import DRY_FOUNTAINS, inside, ring
from check_roads import Pieces, cum_of, pairs
import kladka_ground
import mdm_square_ground
import heli_reel_ground
import krasinskich_ground
import krzyzy_ground
import mlotek_carpark
import nowy_swiat_ground
import radoslawa_ground
import saska_ground
import signal_bindings
from bake_furniture import FIELDS
from check_furniture import verify_map as verify_furniture_map

# The counts after the last full bake (loop 1, 2026-10-28): trees3d holds 6 values per
# tree (12,554 trees), pois are hospitals, beaches, parks, kebab stands, addresses, etc.
# Loop 3b-2: trees3d_crown, one crown scale per scanned tree (12,554: 75 by the roads, up to
# 100 in the parks; bake_osm.py crown_scales).
# Loop 3d-1: the demo box (20.1 km² with the east edge at 21.056, docs/DEVELOPMENT.md "Map data"): 42,578
# scanned trees (the GUGiK sheets cover the whole box, so no OSM trees are left), 3,548 pois.
# Before: 75324 / 1020 / 12554 on the first box; 231420 / 3069 / 38570 with the east edge at 21.050.
# Map north (2026-10-31): the box and its north extension (Rondo Radosława, Arkadia, Forest, Andersa
# to Dworzec Gdański; bake_osm.BBOX_NORTH, 1.04 km²): 44,832 scanned trees (+2,254), 3,601 pois (+53:
# addresses 3,332 -> 3,378, a hospital, a kebab place, a park, four squares). Before: 255468 / 3548 / 42578.
# Content POIs (2026-10-31, tools/bake_street_pois.py, appended after the older ones): 4,572 pois
# (+971: convenience 260, subway_entrance 84, bicycle_rental 92, 11 places' addresses, scooter_zone 56,
# scooter 468; tools/check_pois.py checks them). Before: 3601.
# G8 (2026-11-01): 4,571: one lying Leżak at the Centralny stop had no clear spot once its shelter stood on the kerb (tools/snap_props.py).
# Krajobraz places (2026-11-02, tools/planted_trees.py, appended after the scanned trees): 44,854
# trees (+22 young trees in ul. Bracka's woonerf, planted after the scan). Before: 268992 / 44832.
# Krajobraz K5 (2026-11-02, tools/plaza_gardens.py): 44,975 trees (+121 in the plazas of Skyliner,
# Generation Park and Mennica Legacy Tower; 18+21+12 beds in areas, 11 benches). Before: 269124 / 44854.
# Krajobraz K3 (2026-11-02, planted_trees.py PLACE varso): 44,981 (+6 young trees in Chmielna's
# bare beds by Varso Place). Before: 269850 / 44975.
# Krajobraz K2 (2026-11-02, planted_trees.py PLACE chmielna): 45,046 (+65 young trees in ul.
# Chmielna's tree pits, 85 in its band). Before: 269886 / 44981. Then 45,045: the K5 plaza tree
# through a lying scooter by Skyliner taken out (plaza_gardens.py keeps POI_GAP from POIs now).
# Skwer Linearny na Złotej (F, 2026-11-02, tools/car_free.py): 45,081 (+36 young limes on Złota's
# new park). Before: 270270 / 45045.
# Krajobraz K9 (2026-11-02, planted_trees.py PLACE stadion): 45,161 (+80 trees round the Stadion
# Narodowy: avenue rows, pollarded willows). Before: 270486 / 45081.
# Map review C (2026-11-02): 4,572 again: with the one-lane one-way streets at their real width that
# Leżak finds a clear spot by the Centralny stop. 45,159 trees: two young trees on ul. Pereca by the Skyliner
# plaza drop where the two-lane street is 7 m now and their trunks would touch the carriageway.
# Before: 270966 / 4571 / 45161.
# Krajobraz K6 (2026-11-02, planted_trees.py PLACEs norblin and browary): 45,176 trees (+5 candelabra
# planes in Fabryka Norblina's court, +12 lindens, birches and maples in Browary's Central Garden).
# Before: 270954 / 45159.
# Norblin and Browary courts from the Mac's photo reports (2026-11-02, planted_trees.py): 45,192.
# The first K6 pass's 17 trees (5 planes in the wrong block's court, 12 on the yard west of the
# garden) taken out; the court of "Plater" and the west court of "Galwan" carved open (COURTS);
# +4 candelabra planes, +3 on Żelazna, +3 along the glass street, +2 in the west court, +17 in
# Browary's Central Garden (22 with the scan's 5), +4 by Willa Schielego. Before: 271056 / 45176.
# Plac Centralny (F's photos, 2026-11-05, tools/plac_centralny.py): 45,289 trees (+97 young locusts, ginkgos,
# ashes and magnolias on the new square's lawns and axis; 10 beds in surfaces, 6 benches). Before: 271152 / 45192.
# Plac Pięciu Rogów (F's photos + the ortho, 2026-11-06, tools/car_free.py EXTRA_XZ): 45,292 trees (+3
# field maples the scan lacks: one by Zgoda, two at the Krucza end). Before: 271734 / 45289.
# Dworzec Centralny's car park ramp (F, 2026-11-08, tools/centralny_ramp.py): 45,290 trees (2 scanned
# trees whose trunks stood on the way out at the tunnel's mouth taken out). Before: 271752 / 45292.
# Marszałkowska by the art museum (F, 2026-11-08, road design area marsz_defilad): 45,316 trees (+26
# young columnar elms on the green strips either side of the tram track). Before: 271740 / 45290.
# Trees off the water and the roads (F, 2026-11-08, tools/object_fixes.py T1/T2): 44,991 trees (211 scanned
# trees standing in the river or a pond and 114 with no room off the drawn asphalt out; 1,033 more moved
# up to 3 m off it). Before: 271896 / 45316.
# Trees out of the walls (BACKLOG TR-1, 2026-11-09, tools/object_fixes.py T3): 44,862 trees (129 scanned
# trees standing inside a building outline 2.5 m or higher with no free spot within 3 m taken out; 52
# more moved out of the walls). Before: 269946 / 44991.
# Marszałkowska by Sienkiewicza (F, 2026-11-09, road design area marsz_sienkiewicza): 44,872 trees (+10
# young columnar elms on the west green strip between the tram and the southbound lanes). Before: 269172 / 44862.
# Parked cars (the city objects plan, step 8b, 2026-11-15, tools/parked_thin.py): counted from here on,
# 4 values a car (x, z, yaw, paint). 4,821 cars: of main's 4,893, 49 taken out of the pinched rows
# (every other car where the lane's free width is under 3.6 m) and 23 by a junction's mouth (within
# 15 m of a junction node, the box within 1 m of a lane's edge); 25 bays that reached into a lane
# moved 0.2-0.3 m out of it. Before: 19572.
# Varso's car park (F, 2026-12-03, tools/varso_lot.py v3): the four lots' cars stand in the painted
# bays of one frame along the WKD slot (the bake's rows turned to each lot's longest side): 4,908
# cars, the lots' 98 out, 185 in (the same 0.27 fill of more bays). Before: 19284.
# Warszawa Centralna (2026-12-03, tools/centralna_ground.py) adds six surface polygons,
# 104 paint lines (bays along the lots' whole frontage, taxi ranks) and 4 lot kerb lines, two
# rank symbols and 13 masts (two values each); it paves the trackless ballast under the hall and
# tones the apron's lots, aisles and walks (kind and colour changes, no count). Before (main with
# Varso's lots): 1527 / 11985 / 3355 / 10716.
# North-east area (4 Dec 2026, PR #1319, docs/design/ne-corner.md): the whole rectangle up to Arkadia's
# line is in the map, grafted on main's map (main's elements everywhere away from the corner and its
# 100 m seam band; tools/graft_proof.py), so trees3d 308982 and trees3d_crown 51497 (OSM and GUGiK
# crowns, 6 values a tree), pois 5053, parked 21492, surfaces 1617, markings 13110, symbols 3824 and
# lamps 11560. Before: the line above.
# Frascati street furniture (2026-12-08): nine photo-matched masts replace three mapped ones.
# Nineteen kerb bays replace two parked cars inside the office grounds.
# Commerce layer (living-city phase 2, 2026-12-10, tools/bake_street_pois.py --commerce from
# Geofabrik's extract, appended after every older poi): pois 7527 (+2474: shop 392, food 1434,
# money 453, fuel 12, locker 183; 229 of the 282 convenience shops gain a chain id). Before: 5053.
# Deck tram crossings (2026-12-10, PR #1472, road_smooth.drop_deck_crossings): the paved crossings,
# median noses and nose kerbs that road_smooth had laid on roads and footways under the Poniatowski
# and Gdański viaducts for the trams up on the deck are gone, so tram_xings 116, tram_noses 34 and
# kerbs 9500 are recorded. Before: 129 / 46 / 9512.
# Plac Bankowy car park (2026-12-15, tools/bankowy_ground.py + road_objects.json bankowy_carpark):
# 43 authored parking bays replace 8 old west-row cars (+35 cars = +140 values: parked 21560 -> 21700),
# 117 markings (bay lines, hatched borders/islands, edge lines: 13110 -> 13227) and 11 turn arrows
# (symbols 3827 -> 3838).
# Chain stores (2026-12-20, chain-shops plan PR 1, tools/bake_street_pois.py --commerce): a chain's
# shop mapped underground (level -1, its entrance and sign on the street) or behind its car park
# (door up to 160 m) is kept: +27 shop pois (9 BIEDRONIX, 5 ROSOMAK, 1 HEJ BEJBE, ...); the fresh re-run on today's map also re-poses lockers and drops 2 shops whose street moved: pois 7527 ->
# 7552; the 229 chained convenience shops carry their OSM id. Before: 7527.
# WTS DESKA's garden (2026-12-18, tools/deska_ground.py): 8 thujas against the hall wall (trees3d
# 308982 -> 309030, trees3d_crown 51497 -> 51505), 11 cars in the club's yard (parked 21700 ->
# 21744), the yard, the walk, the forecourt and 3 tree islands (surfaces 1618 -> 1624).
# The car park beside Młotek (2026-12-22, tools/mlotek_carpark.py + road_objects.json mlotek_carpark):
# 73 parked cars where the map had none (parked 21744 -> 22036), 10 surfaces (1624 -> 1634), 79 lines
# (row mouths' dashes, blue bays, kerbs: markings 13227 -> 13306), 5 lamps for 2 (lamps 11572 -> 11578).
# 2026-12-22, Karowa's viaduct and both roads at their surveyed widths (tools/karowa_road.py): kerbs
# 9500 -> 9497, markings 13306 -> 13338 (double line, pit wedge, forecourt), 6 forecourt cars (22036 -> 22060).
# The wood round the cerkiew by Dworzec Wileński (2026-12-22, planted_trees.py PLACE wilenski_church):
# six full-grown trees the scan missed (trees3d 309030 -> 309066, trees3d_crown 51505 -> 51511).
# Plac Powstańców Warszawy as finished in September 2026 (2026-12-22, tools/powstancow_square.py): 54
# young trees where the map had none (trees3d 309030 -> 309354, trees3d_crown 51505 -> 51559), the
# maze's gravel, its granite walk and 4 paving stripes (surfaces 1634 -> 1641).
# The Praga bank at Most Świętokrzyski (2026-12-22, tools/praga_beach.py): 126 trees and 96 bushes between
# the scan's crowns (trees3d 309066 -> 310398, trees3d_crown 51511 -> 51733).
# Plac Konstytucji car park (2026-12-22, tools/mdm_ground.py + road_objects.json mdm_carpark): 65 cars
# in the angled bays for the lot bake's 9 (parked 22060 -> 22284), 88 bay lines and 1 lot kerb
# (markings 13338 -> 13427), the island's asphalt (surfaces 1634 -> 1635).
# Aleje Ujazdowskie before Pod Gigantami (2026-12-23, tools/ujazdowskie_ground.py): the gate's drive of
# setts (surfaces 1635 -> 1636) and two bicycle symbols (symbols 3838 -> 3840).
# St Florian's Cathedral (2026-12-23, tools/florian_ground.py): 24 trees in the park, on the lawns and in
# the church garden (trees3d 310398 -> 310542, trees3d_crown 51733 -> 51757), 43 parked cars on Floriańska
# (parked 22284 -> 22456), the red patch, two walks and 6 rows of setts (surfaces 1636 -> 1645).
# The clipped trees before the Supreme Court's columns (2026-12-23, planted_trees.py PLACE sad_najwyzszy):
# nine small trees (trees3d 310542 -> 310596, trees3d_crown 51757 -> 51766).
# Road layers (2026-12-23, tools/road_layers.py): the white lines along kerbs became 4487 gutter strips
# (edge lines 5605 -> 1618) and the painted lanes got 5526 wheel-track strips (markings 13427 -> 19485).
# Plac Konstytucji round the car park (2026-12-23, tools/mdm_square_ground.py): 92 young and yard trees
# the scan lacks (trees3d 310920 -> 311472, trees3d_crown 51820 -> 51912).
# Plac Powstańców's street lamps (2026-12-23, road_objects.json powstancow_lamps): nine slim lamps along
# both kerbs, where the map had two for the square (lamps 11578 -> 11596).
# The helicopter reel's two places (2026-12-23, tools/heli_reel_ground.py + road_objects.json leszczynska,
# skwer_church_road): 9 parked cars (parked 22456 -> 22492); the bank's five surfaces for its two
# playgrounds and a stone basin (surfaces 1652 -> 1654); two garden trees out, two in.
# Karowa's park and upper street (2026-12-24, tools/karowa_park.py): 127 park, loop, yard and slope trees and
# shrubs (trees3d 311472 -> 312234, trees3d_crown 51912 -> 52039), 26 parked cars (parked 22492 -> 22596),
# walks, plaza, bed, sand and the parking strip for the rubber playground (surfaces 1654 -> 1659), the double
# line and red panels for the dashes (markings 19485 -> 19489).
# Three squares joined on that map (2026-12-24): Rondo Radosława's tree belts (tools/radoslawa_ground.py, 208 trees,
# 43 parked cars), Plac Trzech Krzyży's young limes (tools/krzyzy_ground.py, 33 trees) and Plac Krasińskich
# (tools/krasinskich_ground.py, 22 trees, 33 parked cars, 2 slab pavements, 16 red cycle strips the streets do not have):
# trees3d 312234 -> 313812, trees3d_crown 52039 -> 52302, parked 22596 -> 22900, surfaces 1659 -> 1661,
# markings 19489 -> 19473.
# Round Stadion Leguminy and Torwar (tools/legia_ground.py): 70 trees, 210 parked cars, 2 forecourts. The square round
# POLIN (tools/polin_ground.py): 20 trees, 100 parked cars, 17 surfaces. Plac Zamkowy (tools/plac_zamkowy_ground.py):
# four pavings and two brick lines. trees3d 313812 -> 314352, trees3d_crown 52302 -> 52392, parked 22900 -> 24140,
# surfaces 1661 -> 1686.
# Plac Zbawiciela (16 trees, 5 surfaces), Hala Mirowska (16 trees, 153 parked cars) and Zamek Ujazdowski (195 trees,
# 7 parked cars, 42 surfaces), 2026-12-24: trees3d 314352 -> 315714, trees3d_crown 52392 -> 52619,
# parked 24140 -> 24780, surfaces 1686 -> 1733.
# The car park south of Varso (tools/varso_lot.py v6): a concrete slab with 11 patches, 160 more parked cars and no
# bay lines on it; 22 parked cars on Świętokrzyska (road_objects.json): parked 24780 -> 25500, surfaces 1733 -> 1745,
# markings 19473 -> 18952. The Praga bank by the Abakanowicz footbridge (tools/kladka_ground.py): 147 trees and
# 125 bushes, trees3d 315714 -> 317346, trees3d_crown 52619 -> 52891.
# Lane changes redrawn (2026-12-24, tools/lane_lines.py): 377 places, their lines in fewer or more
# pieces, 637 kerbs back on the edge of the asphalt and 34 yellow kerb lines
# back at the stops (snap_props.py in_lane took the ground past a street's end for its lane) (markings 18952 -> 19044).
# Round the Palace of Culture (2026-12-25, tools/pkin_ground.py): 126 parked cars, 22 garden trees; three building
# sites paved (kind only). trees3d 317346 -> 317478, trees3d_crown 52891 -> 52913, parked 25500 -> 26004.
# Squares batch 3 (2026-12-27), on top of trees3d 317478, trees3d_crown 52913, parked 26004, surfaces 1745:
# - the fountains round the Palace (tools/pkin_ground.py v3), 10 pavings in, 3 fountains that aren't there out: trees3d +0, crowns +0, parked +0, surfaces +7;
# - Plac Teatralny (tools/teatralny_ground.py): trees3d +1140, crowns +190, parked +1036, surfaces +8;
# - Krakowskie Przedmieście by Copernicus (tools/krakowskie_ground.py): trees3d +120, crowns +20, parked +376, surfaces +22;
# - behind Aleje, Centralna to Marszałkowska (tools/aleje_ground.py), markings +184: trees3d +54, crowns +9, parked +1688, surfaces +38;
# - Stadion Narodowy and Most Poniatowskiego (tools/narodowy_ground.py): trees3d +4098, crowns +683, parked +244, surfaces +178;
# - the Old Town and Podwale (tools/stare_miasto_ground.py): trees3d +144, crowns +24, parked +332, surfaces +90;
# - Zachęta, Plac Małachowskiego, Plac Grzybowski (tools/zacheta_ground.py): trees3d +0, crowns +0, parked +1336, surfaces +8;
# - lower Powiśle (tools/powisle_squares_ground.py): trees3d +2646, crowns +441, parked +3028, surfaces +40;
# - Mariensztat and Bednarska (tools/mariensztat_ground.py): trees3d +480, crowns +80, parked +776, surfaces +147;
# - Saska Kępa and Rondo Waszyngtona (tools/saska_ground.py, 7 cars fewer beside Narodowy's): trees3d +4128, crowns +688, parked +1992, surfaces +514;
# - Plac Bankowy's yards (tools/plac_bankowy_ground.py), lamps +2, markings -44 (the old car park's hatching): trees3d +2238, crowns +373, parked +1012, surfaces +315;
# - Arkadia and Dworzec Gdański (tools/gdanska_ground.py): trees3d +3402, crowns +567, parked +584, surfaces +24;
# - Marszałkowska, Złota and Emilii Plater (tools/marszalkowska_ground.py), markings +24: trees3d +510, crowns +85, parked +1120, surfaces +114;
# - western Wola (tools/wola_west_ground.py), lamps +100: trees3d +1212, crowns +202, parked +2444, surfaces +11;
# - Nowy Świat, Chmielna and Krucza (tools/nowy_swiat_ground.py), markings +40: trees3d +1602, crowns +267, parked +2156, surfaces +208.
# Squares batch 4 (2026-12-27), on top of batch 3:
# - Krakowskie Przedmieście by Copernicus, version 3 (lawns, the campus in one stone): trees3d +60, crowns +10, surfaces +9;
# - behind Aleje, version 4 (three cars fewer): parked -12;
# - the Vistula boulevards' left bank (tools/bulwary_ground.py), 54 stone strips and plaza bands: surfaces +54.
EXPECTED = {"trees3d": 339312, "pois": 7552, "trees3d_crown": 56552, "parked": 44088,
            "surfaces": 3532, "markings": 19248, "symbols": 3840, "lamps": 11698,
            "tram_xings": 116, "tram_noses": 34, "kerbs": 9497}
# Street furniture pilot (2026-12-21): 44 supports and heads, 36 mapped rows suppressed,
# and six D-6 boards sharing one payload.
FURNITURE_EXPECTED = {"furniture": 308, "furniture_heads": 264, "furniture_suppressed": 72,
                      "furniture_signs": 42, "furniture_payloads": 1}
# City objects plan step 5 (2026-11-14, tools/object_types.py): the share of fence metres whose type
# is only the default (`tc: default`) may only go down. The pass run on this map without OSM context
# (map evidence only, cloud 2026-11-14): 31.4 % of 188.2 km; walls 46.8 %, hedges 32.4 %; class km
# H 79.3, S 191.0, R 8.5, G 0; hard fences km deck 2.0, drop 3.3, railway 2.0, water 1.1. The full
# re-bake with tools/object_types.py fetch (Overpass context) should land lower: lower this then.
# W3 of the walls look (2026-11-15, tools/object_types.py v2): main's map, typed with the raw OSM
# export, had 9.1 % of 188.2 km of fence and 11.9 % of all 278.8 km of barrier lines (33.0 km) on
# the default; v2's fixes leave 9.1 % and 11.5 % (31.9 km: the square's planter edges 0.9 km, the
# stadium's perimeter 0.2 km). Both ratchets only go down. The walls doc's aim for W3 was 9 % of all
# lines: the bollard-row rule that was to carry most of it failed its 20-sample check (QUESTIONS).
# W10a, the first wall sweep (2026-11-21, object_types v3: 14 lines typed by id from judged photos,
# docs/streets/streets.json `places`): fence default 9.08 -> 9.04 % of 188.0 km, all three kinds
# 11.47 -> 11.29 % of 278.3 km (31.92 -> 31.41 km: Plac Grzybowski's five default plastered "walls"
# that are planter edges 0.44 km, the bar fence on a low wall by the square 0.08 km; the other eight
# typed lines were context, not default). Lowered on purpose to the new numbers.
# North-east area (4 Dec 2026, PR #1319): with main's object_types v5 the whole map measures fence
# default 8.7 % of 218.9 km and all three kinds 11.0 % of 316.5 km, under the ceilings above.
FENCE_DEFAULT_MAX = 9.1
ALL_DEFAULT_MAX = 11.3
# W8 of the walls look (2026-11-20, tools/barrier_gates.py): the gates, counted from the lines' own
# `g` and `ge` (recorded on purpose; a change to the rules or the lines changes them): 761 lines;
# 326 gaps (834 m) where a footway crosses a fence, wall or hedge at OSM's gate node (object_fixes L4's
# strict test never saw them; 0 by a service road: clear_carriageways already cut every line out of a
# drive); 554 gate ends at the openings the bake cut, 244 by paths and 310 by service roads, all
# posts: 0 leaves (the photo check put 6 of 20 service openings as gates, under 16; LEAVES is off).
# Fence check 2026-12-03: 761 -> 759 lines, 556 -> 554 ends; the removed Konopnickiej fences carry no gates.
# North-east area (4 Dec 2026, PR #1319): 856 lines, 372 gaps (951.3 m), 613 gate ends (256 by paths,
# 357 by service roads), 0 leaves. Before: the line above.
# Walls sweep 2 (2026-12-05, object_types v8): 856 -> 854 lines with a gate, 613 -> 611 ends (path
# openings 256 -> 254): the Świętokrzyska promenade's edge at (-1288, -36) is now a ride-over low wall,
# so the path opening between it and the plastered wall at (-1232, -54) is no longer an opening in a
# hard line and both lose their gate end (in the Palace grounds' zone: no gate is drawn there).
# Squares batch 3 (2026-12-27): Nowy Świat to Krucza +6 lines, 2 gaps of 6.8 m, 4 ends; Plac Bankowy's yards +2 lines, 2 ends.
GATES_EXPECTED = {"lines": 861, "gaps": 373, "gap_m": 955.5, "ends": 617, "leaves": 0}
# The low walls (F, 2026-12-03, tools/object_types.py v7, `low_hard` below): the low hard lines kept
# hard on purpose: 182 with a hazard behind (deck 93, drop 66, water 23), 8 landmark site looks on
# Plac Zamkowy, 7 of another thread's (Plac Defilad's south-west corner), 1 the --wander survey's trap
# (a tram stop's railing). Recorded on purpose; a change to the rules or the lines changes it.
# North-east area (4 Dec 2026, PR #1319): 221: main's 195 away from the corner and its seam band, the same
# lines, plus 26 in it (17 by water, 9 by a drop: the river front and the Gdański bridge approaches).
LOW_KEPT = 221
# docs/DEMO.md 7 row 7: the lane graph's strongly connected share at least this.
SCC_SHARE = 0.95

# Loop 3d-1: what tools/bake_city.gd builds the prebuilt sectors from besides the split
# (res:// paths: its CITY_INPUTS; the split itself is covered by split.stamp's digest).
# Shaders are referenced by path, so they need no rebuild.
CITY_INPUTS = ["map/lod2.bin", "map/terrain.json", "map/ao.bin", "map/grounds.bin", "map/lots.json", "map/lights.bin", "map/water.bin",
               "scripts/map_builder.gd", "scripts/tram_look.gd", "scripts/tram_beds.gd", "data/tram_beds.json", "scripts/street_trees.gd", "scripts/road_posts.gd", "scripts/tree_room.gd", "scripts/prop_room.gd", "data/street_plates.json", "scripts/ground_kit.gd", "scripts/shop_dress.gd", "data/shopfronts.json", "data/tree_room.json", "data/places/nowy_swiat_street.json", "data/stand_sites.json", "data/street_details.json", "data/street_bollards.json", "data/powisle_bollards.json", "scripts/furniture_models.gd", "data/street_furniture.json", "scripts/furniture_dressing.gd", "scripts/chunked_surface.gd", "scripts/neon_signs.gd",
               "scripts/landmarks.gd", "scripts/sector_proxies.gd", "scripts/models.gd", "scripts/light_people.gd", "scripts/ogorek.gd", "scripts/fleet_looks.gd", "scripts/lorry_model.gd", "scripts/roof_loads.gd",
               "scripts/pixel_font.gd", "scripts/fine_parts.gd", "scripts/index_pack.gd", "scripts/city_maps.gd",
               "tools/bake_city.gd", "tools/city_pack.gd", "data/courts.json", "scripts/solidity.gd", "data/object_palette.json",
               "scripts/city_barriers.gd", "scripts/barrier_rules.gd", "scripts/facade_kit.gd", "scripts/mlotek_lights.gd", "scripts/panel_rule.gd", "scripts/barrier_cull.gd",
               "scripts/house_types.gd", "scripts/house_entrances.gd", "scripts/blank_walls.gd", "scripts/blank_wall_murals.gd", "data/blank_walls.json", "data/venue_signs.json", "scripts/house_relief.gd", "scripts/facade_sections.gd", "scripts/block_fit.gd", "scripts/block_city.gd", "scripts/tiers.gd",
               "scripts/fence_answers.gd", "data/fence_answers.json", "data/house_types.json", "scripts/glass_profiles.gd", "data/glass_profiles.json",
               # 2026-12-01 (thread "Speed up CI"): the scripts the bake reaches that the list missed,
               # and the data files they read; --inputs fails when another one is missing.
               "scripts/edge_roadworks.gd", "scripts/first_scene.gd", "scripts/fountain_jets.gd", "scripts/palace_basins.gd", "scripts/gpu_quirks.gd", "scripts/instance_buffers.gd",
               "scripts/access.gd", "scripts/gamepad.gd", "scripts/haptics.gd",
               "scripts/lang.gd", "scripts/load_yield.gd", "scripts/map_edge.gd", "scripts/night_look.gd",
               "scripts/old_town_roofs.gd", "scripts/osm_roofs.gd", "scripts/place.gd", "scripts/powisle_houses.gd",
               "scripts/props.gd", "scripts/rail_cut.gd", "scripts/rail_yard.gd", "scripts/ratusz_hub.gd",
               "scripts/roof_dress.gd", "scripts/sector_streamer.gd", "scripts/small_buildings.gd", "scripts/spire_motion.gd",
               "scripts/station_lines.gd", "scripts/tamka.gd", "scripts/tarasy_screen.gd", "scripts/tenement_trim.gd",
               "scripts/trains.gd", "scripts/wall_marks.gd", "data/eastern_wall_shops.json", "data/photo_fronts.json",
               "data/ground_poc.json", "data/ground_classes.json", "data/pkin_grounds.json", "data/road_objects.json", "data/wall_marks.json",
               # 2026-12-20 (chain-shops PR 1): the chain stores' fronts, built with the street
               "scripts/front_kit.gd", "scripts/chain_catalogue.gd", "data/chains.json", "data/chain_stores.json", "data/fuel_stations.json", "data/street_benches.json", "data/street_cars.json",
               "data/shopfronts.json", "data/stand_sites.json", "scripts/ground_kit.gd", "scripts/shop_dress.gd", "scripts/ordinary_shop_dress.gd", "scripts/street_ads.gd", "data/street_ads.json",
               "scripts/street_rows.gd", "scripts/street_row_meta.gd", "data/kebab_stands.json"]
# TD-10 (2026-11-15): and every file of landmarks.gd's base chain, by name (bake_city.gd city_inputs).
CITY_INPUT_DIRS = ["scripts/landmarks", "data/street_fronts", "data/street_blocks", "data/street_rows"]
SETUP = "run tools/setup_map.sh"
# Loop 3d-1 (the user's decision): from GUGiK's data alone, derived like the split: tools/setup_map.sh
# --full rebuilds them from data/raw (tools/fetch_demo.py's downloads and the LoD2 package).
GUGIK_DERIVED = ["lod2.bin", "lod2.json", "terrain.json"]


def check_bus_masks(edges, report):
    masked = [e for e in edges if "bm" in e]
    bad = [e for e in masked if type(e["bm"]) is not int or not 0 < e["bm"] < (1 << min(e["n"], 32))]
    if bad:
        report("FAIL", "bus masks", f"{len(bad)} invalid masks")
    elif not masked:
        report("OK", "bus masks", "legacy graph, eligibility falls back to unrestricted")
    else:
        aleje = sum(e["name"] == "Aleje Jerozolimskie" for e in masked)
        report("OK" if aleje else "FAIL", "bus masks", f"{len(masked)} directed edges, {aleje} on Aleje Jerozolimskie")


def main() -> int:
    expected = dict(EXPECTED)
    if "--inputs" in sys.argv[1:]:
        return inputs_check()
    if "--fresh" in sys.argv[1:]:
        look = next((a.split("=", 1)[1] for a in sys.argv[1:] if a.startswith("--barriers=")), "")
        answers = next((a.split("=", 1)[1] for a in reversed(sys.argv[1:]) if a.startswith("--fence-answers=")), "")
        if answers not in ("", "on", "off"):
            print("--fence-answers expects on or off")
            return 2
        state = freshness(look, "--fence-v2" in sys.argv[1:], answers)
        print("derived map files: %s" % state[1])
        return 0 if state[0] == "OK" else 3
    expected.update(FURNITURE_EXPECTED)
    for arg in sys.argv[1:]:
        key, _, value = arg.lstrip("-").partition("=")
        if key in expected and value.isdigit():
            expected[key] = int(value)
        else:
            print(f"unknown argument {arg!r}; use --KEY=N with one of: {', '.join(expected)}")
            return 2
    failures = 0

    def report(status: str, name: str, detail: str) -> None:
        nonlocal failures
        if status == "FAIL":
            failures += 1
        print(f"{status:<4} {name}: {detail}")

    path = os.path.join(MAP, "centrum.json")
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
    except (OSError, ValueError) as e:
        report("FAIL", "centrum.json", f"can't read {path}: {e}")
        return 1

    for key in EXPECTED:
        want = expected[key]
        got = len(data.get(key, []))
        report("OK" if got == want else "FAIL", key, f"{got} values (expected {want})")

    graph = data.get("graph")
    if isinstance(graph, dict) and graph.get("edges"):
        scc = graph.get("scc", [])
        share = sum(scc) / max(len(scc), 1)
        report("OK" if share >= SCC_SHARE else "FAIL", "graph",
               "%d of %d nodes strongly connected (%.1f %%, at least %.0f %%), %d directed edges, "
               "%d signal controllers, %d portals" % (sum(scc), len(scc), share * 100, SCC_SHARE * 100, len(graph["edges"]),
                                                      len(graph.get("ctrl", [])), len(graph.get("portals", []))))
        check_bus_masks(graph["edges"], report)
    else:
        report("FAIL", "graph", "missing or empty (the lane graph: traffic, races and jobs need it)")

    binding_problems = signal_bindings.validate(data)
    if binding_problems:
        report("FAIL", "signal bindings", f"{len(binding_problems)} violations. " + ". ".join(binding_problems[:5]))
    else:
        report("OK", "signal bindings", f"{len(data.get('signals', [])) // 3} heads with local pairs or documented unbound reasons")

    palm = data.get("palm")
    if palm:
        report("OK", "palm", f"present at {palm[0]}, {palm[1]}")
    else:
        report("FAIL", "palm", "missing (bake_osm.py writes it from GUGIK_NOT_TREES)")

    barrier_types(data, report)
    low_hard(data, report)
    barrier_gates(data, report)
    deck_refs(data, report)
    bridge_light_pools(data, report)
    roof_parts_check(data, report)
    deska_check(data, report)
    rondo = radoslawa_ground.check(data)
    report("FAIL" if rondo else "OK", "rondo radoslawa", rondo or "tree belts, parked cars, the garage drive and the plaza in place")
    saska = saska_ground.check(data)
    report("FAIL" if saska else "OK", "saska kepa", saska or "gardens, yards, beds and parked cars in place")
    powstancow_check(data, report)
    florian_check(data, report)
    zacheta_check(data, report)
    hala_mirowska_check(data, report)
    teatralny_check(data, report)
    ujazdowski_check(data, report)
    zbawiciela_check(data, report)
    legia_check(data, report)
    krakowskie_check(data, report)
    aleje_check(data, report)
    narodowy_check(data, report)
    powisle_squares_check(data, report)
    mariensztat_check(data, report)
    gdanska_check(data, report)
    marszalkowska_check(data, report)
    wola_west_check(data, report)
    polin_check(data, report)
    pkin_check(data, report)
    street = nowy_swiat_ground.check(data)
    report("FAIL" if street else "OK", "Nowy Świat and Chmielna", street or "surveyed ground in place")
    plac_zamkowy_check(data, report)
    stare_miasto_check(data, report)
    square = mdm_square_ground.check(data)
    report("FAIL" if square else "OK", "plac Konstytucji", square or "young trees, slabs and the tram bed in place")
    square = krzyzy_ground.check(data)
    report("FAIL" if square else "OK", "plac Trzech Krzyzy", square or "limes, knee rails, slabs and the grey cycle path in place")
    praga_beach_check(data, report)
    bulwar_syrenka_check(data, report)
    bulwary_check(data, report)
    bank = kladka_ground.check(data)
    report("FAIL" if bank else "OK", "footbridge bank", bank or "wood, groyne and lawns in place, no tree on a way")
    carpark = mlotek_carpark.check(data)
    report("FAIL" if carpark else "OK", "mlotek car park",
           carpark or "cars, lamps, posts and ground as laid out, no car in an aisle or another car")
    bank = heli_reel_ground.check(data)
    report("FAIL" if bank else "OK", "helicopter reel's ground", bank or "the bank's surfaces, the river steps' walkways and the garden lane as laid out")
    square = krasinskich_ground.check(data)
    report("FAIL" if square else "OK", "plac Krasińskich",
           square or "setts, slabs, trees and parked cars as laid out, no cycle strip, no car in a lane")
    bankowy_routes(data, report)
    dry_fountains(data, report)

    if gugik_missing():
        report("WARN", "GUGiK outputs", "missing: %s: run tools/setup_map.sh --full (it needs GUGiK's raw data in "
               "data/raw: tools/fetch_demo.py, docs/DEVELOPMENT.md \"Map data\")" % ", ".join(gugik_missing()))
    layer = {key: data[key] for key in FIELDS if key in data}
    if not layer:
        report("FAIL", "furniture", "missing map records: run python3 -I tools/bake_furniture.py")
    else:
        for key in FURNITURE_EXPECTED:
            got = len(layer.get(key, []))
            report("OK" if got == expected[key] else "FAIL", key, f"{got} values (expected {expected[key]})")
        try:
            lamps, signs = verify_furniture_map(Path(MAP))
            report("OK", "furniture eligibility", f"{lamps} supports and pools, {signs} verified signs")
        except (OSError, ValueError, KeyError) as error:
            report("FAIL", "furniture eligibility", str(error))
    sectors(data, expected, report, layer)
    print("map data: " + ("OK" if failures == 0 else f"{failures} FAILED"))
    return 0 if failures == 0 else 1


def dry_fountains(data, report):
    """The ground renderer and water bake must agree on which mapped rings are dry."""
    path = os.path.join(ROOT, "game", "scripts", "map_builder.gd")
    with open(path, encoding="utf-8") as f:
        declaration = re.search(r"^const DRY_FOUNTAINS: Array\[Vector2\] = (\[[^\]]*\])",
                                f.read(), re.MULTILINE)
    try:
        renderer = ast.literal_eval(declaration[1].replace("Vector2(", "(")) if declaration else None
    except (ValueError, SyntaxError):
        renderer = None
    if renderer is None or set(renderer) != set(DRY_FOUNTAINS):
        report("FAIL", "dry fountain parity", "map_builder.gd and bake_water.py disagree")
    else:
        report("OK", "dry fountain parity", "renderer and water bake agree")

    fountains = [ring(s["p"]) for s in data["surfaces"] if s["k"] == "fountain"]
    markowska = (1316.55, -2289.175)
    dry_markowska = any(inside(markowska, poly) and any(inside(q, poly) for q in DRY_FOUNTAINS)
                        for poly in fountains)
    report("OK" if dry_markowska else "FAIL", "Markowska fountain",
           "mapped ring is dry" if dry_markowska else "mapped ring needs a DRY_FOUNTAINS point")


def barrier_types(data, report):
    """City objects plan step 5 (tools/object_types.py): every wall, fence and hedge carries ty, tc
    and sc; the fences' `tc: default` share stays at or under FENCE_DEFAULT_MAX and that of all
    three kinds at or under ALL_DEFAULT_MAX (W3; both only go down); the metres per type and the hard fences by reason are printed. Before the map is baked
    with the pass (its stamp `object_types` missing) this says so and passes."""
    kinds = ("fence", "wall", "hedge")
    bar = [l for l in data.get("lines", []) if l.get("k") in kinds]
    stamp = data.get("object_types")
    if not stamp:
        report("OK", "barrier types", "not in this centrum.json yet: the next full re-bake writes them "
               "(bake_osm.py runs tools/object_types.py); %d barrier lines" % len(bar))
        return
    untyped = sum(1 for l in bar if not all(k in l for k in ("ty", "tc", "sc")))
    metres = {}
    default = {"fence": 0.0, "all": 0.0}
    total = {"fence": 0.0, "all": 0.0}
    hard = {}
    for l in bar:
        p = l["p"]
        L = sum(math.dist((p[i], p[i + 1]), (p[i + 2], p[i + 3])) for i in range(0, len(p) - 3, 2))
        metres[(l["k"], l.get("ty"))] = metres.get((l["k"], l.get("ty")), 0.0) + L
        total["all"] += L
        if l.get("tc") == "default":
            default["all"] += L
        if l["k"] == "fence":
            total["fence"] += L
            if l.get("tc") == "default":
                default["fence"] += L
            if l.get("hz"):
                hard[l["hz"]] = hard.get(l["hz"], 0.0) + L
    share = 100.0 * default["fence"] / max(total["fence"], 1.0)
    report("OK" if untyped == 0 else "FAIL", "barrier types", "%d of %d lines typed (v%s, %s OSM ways, %s context outlines)"
           % (len(bar) - untyped, len(bar), stamp.get("v"), stamp.get("osm"), stamp.get("ctx")))
    report("OK" if share <= FENCE_DEFAULT_MAX else "FAIL", "fence default",
           "%.1f %% of %.1f km with tc default (at most %.1f %%); hard fences km: %s" % (
               share, total["fence"] / 1000, FENCE_DEFAULT_MAX,
               ", ".join("%s %.1f" % (k, v / 1000) for k, v in sorted(hard.items())) or "none"))
    share_all = 100.0 * default["all"] / max(total["all"], 1.0)
    report("OK" if share_all <= ALL_DEFAULT_MAX else "FAIL", "all default",
           "%.1f %% of %.1f km of walls, fences and hedges with tc default (at most %.1f %%; v2 fixes %s)" % (
               share_all, total["all"] / 1000, ALL_DEFAULT_MAX, stamp.get("fixes", "not run")))
    for kind in kinds:
        rows = sorted(((ty, m) for (k, ty), m in metres.items() if k == kind), key=lambda r: -r[1])
        print("     %s km by type: %s" % (kind, ", ".join("%s %.1f" % (ty, m / 1000) for ty, m in rows)))


# Plac Bankowy's lane graph (2026-12-16, PR #1643): the car park's arrows give three approach edges turn
# codes (tools/bankowy_ground.py, read by lane_links). Traffic and routes must still pass through the square.
BANKOWY_NORTH = (-1448.4, -969.4)    # the square's north entry node (Plac Bankowy from Solidarności)
BANKOWY_ELEKTORALNA = (-1405.2, -919.2)   # the Marszałkowska/Elektoralna junction node


def bankowy_routes(data, report):
    """A route through Plac Bankowy exists (north entry to Elektoralna's far end and on to Marszałkowska
    south; Elektoralna back to Marszałkowska), every approach edge is linked on to an edge that starts at
    its end node, and no node on the square dead-ends."""
    g = data.get("graph") or {}
    nodes, edges = g.get("nodes", []), g.get("edges", [])
    if not edges:
        return

    def node(xz):
        return min(range(len(nodes) // 2), key=lambda i: (nodes[2 * i] - xz[0]) ** 2 + (nodes[2 * i + 1] - xz[1]) ** 2)

    north, junction = node(BANKOWY_NORTH), node(BANKOWY_ELEKTORALNA)
    out = {}
    for e in edges:
        out.setdefault(e["a"], []).append(e["b"])

    def reach(start):
        seen, todo = {start}, [start]
        while todo:
            for b in out.get(todo.pop(), ()):
                if b not in seen:
                    seen.add(b)
                    todo.append(b)
        return seen

    problems = []
    from_north = reach(north)
    # Elektoralna's far end: the node the junction's Elektoralna edge leads to
    far = [e["b"] for e in edges if e["a"] == junction and e.get("name") == "Elektoralna"]
    south = [e["b"] for e in edges if e["a"] == junction and e.get("name") == "Marszałkowska"]
    if not far or not south:
        problems.append("the Marszałkowska/Elektoralna junction lost an exit")
    else:
        if far[0] not in from_north:
            problems.append("no route from the square's north entry to Elektoralna")
        if south[0] not in from_north:
            problems.append("no route from the square's north entry to Marszałkowska south")
        if south[0] not in reach(far[0]):
            problems.append("no route from Elektoralna to Marszałkowska south")
    inn = set()
    for e in edges:
        inn.add(e["b"])
    for e in edges:
        if e.get("name") != "Plac Bankowy":
            continue
        if e["b"] not in out:
            problems.append("Plac Bankowy edge %d dead-ends" % edges.index(e))
        for lk in ([e["lk"]] if e.get("lk") and not isinstance(e["lk"][0], list) else e.get("lk", [])):
            tgt = edges[lk[0]]
            if tgt["a"] != e["b"]:
                problems.append("a link of a Plac Bankowy edge leads to an edge that does not start at its end")
    report("OK" if not problems else "FAIL", "bankowy routes", "; ".join(problems) or "the north entry reaches Elektoralna and Marszałkowska, no dead ends")


def deck_refs(data, report, cell=20.0):
    """Every element that names a deck group (`dk`: lane edges, roads, paths, markings, kerbs, ...) lies by
    that group's pieces: within one 20 m cell of a piece point. Lanes and rails read only their own
    group's pieces (TD-31 PR 4), so a stale number drops a car off a bridge; the north-east graft
    (2026-12-04) carried main's numbers into a map whose corner deck had renumbered the groups."""
    decks = data.get("decks")
    if not isinstance(decks, dict) or not decks.get("pieces"):
        report("OK", "deck refs", "no decks in this centrum.json")
        return
    grid = {}
    for pc in decks["pieces"]:
        p = pc["p"]
        cells = grid.setdefault(pc["g"], set())
        for i in range(0, len(p) - 1, 2):
            cells.add((int(p[i] // cell), int(p[i + 1] // cell)))
    total, bad = 0, {}
    lists = [(k, v) for k, v in data.items() if isinstance(v, list)]
    lists.append(("graph.edges", (data.get("graph") or {}).get("edges", [])))
    for key, lst in lists:
        for e in lst:
            if not isinstance(e, dict) or "dk" not in e or "p" not in e:
                continue
            total += 1
            g, p = grid.get(e["dk"], set()), e["p"]
            if not any((int(p[i] // cell) + dx, int(p[i + 1] // cell) + dz) in g
                       for i in range(0, len(p) - 1, 2) for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
                bad.setdefault(key, []).append((round(p[0]), round(p[1]), e["dk"]))
    n = sum(len(v) for v in bad.values())
    report("OK" if n == 0 else "FAIL", "deck refs",
           "%d elements name a deck group, %d lie away from its pieces%s" % (
               total, n, "".join("; %s %d (first at %s, %s group %s)" % ((k, len(v)) + v[0]) for k, v in sorted(bad.items()))))


def bridge_light_pools(data, report):
    """Sample the centres and both lane offsets of lamped carriageways, per deck group."""
    try:
        with open(os.path.join(MAP, "lights.bin"), "rb") as f:
            header = f.read(20)
            width, height, x0, z0, px = struct.unpack("<IIfff", header)
            size = width * height * 2
            pixels = f.read(size)
        if min(width, height) < 2 or px <= 0 or len(pixels) != size:
            raise ValueError("invalid light grid")
        with open(os.path.join(MAP, "ao.bin"), "rb") as f:
            if f.read(20) != header:
                raise ValueError("ao.bin and lights.bin use different grids")
            ao = f.read(size)
        if len(ao) != size:
            raise ValueError("invalid ambient occlusion grid")
    except (OSError, struct.error, ValueError) as e:
        report("FAIL", "bridge pools", f"can't sample the lamp and occlusion maps: {e}")
        return

    decks = Pieces(data.get("decks", {}).get("pieces", []))
    groups = {}
    labels = {}
    for road in data["roads"]:
        group = road.get("dk")
        if group is None or not road.get("bridge") or road["k"] in ("service", "footway", "path"):
            continue
        pts = pairs(road["p"])
        along = cum_of(pts)
        length = along[-1]
        if length < BRIDGE_MIN_LENGTH:
            continue
        samples = groups.setdefault(group, [])
        if road.get("name"):
            labels.setdefault(group, road["name"])
        # Measure complete lamp intervals. A short way with one station gets a 28 m window
        # around its lamp pair. End joins depend on approach lighting and are reviewed in shots.
        intervals = int(length // BRIDGE_SPACING) - 1
        half_run = max(14.0, intervals * BRIDGE_SPACING * 0.5)
        start, stop = length * 0.5 - half_run, length * 0.5 + half_run
        shift = float(road.get("c", 0.0))
        quarter = float(road.get("w", 7.0)) * 0.25
        for (ax, az), (bx, bz), a, b in zip(pts, pts[1:], along, along[1:]):
            if b <= a:
                continue
            dx, dz = (bx - ax) / (b - a), (bz - az) / (b - a)
            for at in range(math.ceil(max(start, a)), math.ceil(min(stop, b))):
                for lateral in (shift - quarter, shift, shift + quarter):
                    x = ax + dx * (at - a) - dz * lateral
                    z = az + dz * (at - a) + dx * lateral
                    u, v = (x - x0) / px - 0.5, (z - z0) / px - 0.5
                    i, j = math.floor(u), math.floor(v)
                    if not (0 <= i < width - 1 and 0 <= j < height - 1):
                        continue
                    if not any(g == group for _, g, _ in decks.at(x, z)):
                        continue
                    # The building channel marks wall shade and the footprints of structures
                    # under some viaducts. Measure banding on open road beyond their contact shade.
                    nearest = math.floor(v + 0.5) * width + math.floor(u + 0.5)
                    if ao[2 * nearest] < 240:
                        continue
                    # Bilinear RG sampling at texel centres, as city_light_at does.
                    value = 0.0
                    for row, wz in ((j, 1.0 - (v - j)), (j + 1, v - j)):
                        for col, wx in ((i, 1.0 - (u - i)), (i + 1, u - i)):
                            k = 2 * (row * width + col)
                            value += (pixels[k] + pixels[k + 1]) * wx * wz
                    samples.append(value)

    if not groups:
        report("FAIL", "bridge pools", "no bridge carriageways to sample")
    for group, samples in sorted(groups.items()):
        name = f"bridge pools deck {group}" + (f" ({labels[group]})" if group in labels else "")
        if not samples:
            report("FAIL", name, "no road samples over the deck")
            continue
        # In pool_bands, 18/160 is about 0.12 dry pool level and 160/160 is fully saturated.
        # Allow for cast shadows beyond the AO mask and for spill from lamps on nearby streets.
        dark = sum(v < 18.0 for v in samples) / len(samples)
        saturated = sum(v >= SCALE for v in samples) / len(samples)
        report("OK" if dark <= 0.15 and saturated <= 0.25 else "FAIL", name,
               f"{dark:.1%} dark (max 15%), {saturated:.1%} saturated (max 25%), {len(samples)} open-road samples")


def low_hard(data, report):
    """The low walls (F, 2026-12-03, tools/object_types.py v7; v6 before #1312): no barrier line of class H stands
    1.2 m or lower by its setting height `hs` without a reason to stay hard (a drop, water, a deck or
    the tracks behind it, a guard rail's or parapet's type, a landmark site's look, another thread's
    lines, a --wander trap: object_types.soft_low_keep). Before v7: 730 such lines, 21.4 km (rail_tram
    10.7, the housing yards' 1.2 m walls 7.1, the stairs' balustrades 3.6); after: 0 (729 broken, 1
    trap kept), and LOW_KEPT kept hard on purpose. A map not at v7 yet says so and passes."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import object_types
    rows = object_types.low_hard(data)
    traps = [i for i, why in rows if why is None]
    kept = len(rows) - len(traps)
    km = sum(math.dist(*pair) for i in traps for pair in zip(object_types.pairs(data["lines"][i]["p"]),
                                                              object_types.pairs(data["lines"][i]["p"])[1:])) / 1000
    if int((data.get("object_types") or {}).get("v", 0)) < 7:
        report("OK", "low hard", "the map is not at object_types v7 yet: %d lines (%.1f km) hard at 1.2 m or lower "
               "with no reason (tools/object_types.py apply)" % (len(traps), km))
        return
    report("OK" if not traps and kept == LOW_KEPT else "FAIL", "low hard",
           "%d lines (%.2f km) hard at 1.2 m or lower with no reason to be (want 0); %d kept hard on purpose "
           "(expected %d: tools/object_types.py --low-hard lists them)" % (len(traps), km, kept, LOW_KEPT))


def deska_check(data, report):
    """WTS DESKA's garden (tools/deska_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import deska_ground
    problem = deska_ground.check(data)
    report("FAIL" if problem else "OK", "deska garden", problem or "lawn, yard, walk, hedges, thujas and cars in place")


def powstancow_check(data, report):
    """Plac Powstańców Warszawy (tools/powstancow_square.py): applied once, no tree on a way or in a house."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import powstancow_square
    problem = powstancow_square.check(data)
    report("FAIL" if problem else "OK", "powstancow square", problem or "gravel, walks, stripes and trees in place")


def legia_check(data, report):
    """Round Stadion Leguminy and Torwar (tools/legia_ground.py): applied once, no parked car in another or in a tree."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import legia_ground
    problem = legia_ground.check(data)
    report("FAIL" if problem else "OK", "legia ground", problem or "forecourts, cars, trees and steps in place")


def krakowskie_check(data, report):
    """Krakowskie Przedmieście by Copernicus (tools/krakowskie_ground.py): applied once, its cars in place."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import krakowskie_ground
    problem = krakowskie_ground.check(data)
    report("FAIL" if problem else "OK", "krakowskie ground", problem or "slabs, the orbit plaza and the parked cars in place")
def aleje_check(data, report):
    """The streets behind Aleje (tools/aleje_ground.py): applied once, its cars stand free."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import aleje_ground
    problem = aleje_ground.check(data)
    report("FAIL" if problem else "OK", "aleje ground", problem or "yards, street finishes, parked cars and trees in place")
def narodowy_check(data, report):
    """Round Stadion Narodowy and Most Poniatowskiego's towers (tools/narodowy_ground.py): applied once, and the
    promenade's shade map is not the inside of a house (tools/bake_ao.py open_terraces)."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import narodowy_ground
    problem = narodowy_ground.check(data) or narodowy_ground.ao_check(os.path.join(MAP, "ao.bin"))
    report("FAIL" if problem else "OK", "narodowy ground", problem or "kart track, lawns, trees and promenade in place")
def stare_miasto_check(data, report):
    """The Old Town's lanes and yards and Podwale (tools/stare_miasto_ground.py): applied once, its layout holds."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import stare_miasto_ground
    problem = stare_miasto_ground.check(data)
    report("FAIL" if problem else "OK", "stare miasto ground", problem or "setts, yards, trees and parked cars in place")
def powisle_squares_check(data, report):
    """Lower Powiśle (tools/powisle_squares_ground.py): applied once, its cars stand free."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import powisle_squares_ground
    problem = powisle_squares_ground.check(data)
    report("FAIL" if problem else "OK", "powisle squares ground", problem or "parked cars, yards and trees in place")
def mariensztat_check(data, report):
    """Mariensztat and Bednarska (tools/mariensztat_ground.py): applied once, its trees and cars stand free."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import mariensztat_ground
    problem = mariensztat_ground.check(data)
    report("FAIL" if problem else "OK", "mariensztat ground", problem or "the market, streets, lawns, trees and parked cars in place")
def marszalkowska_check(data, report):
    """Marszałkowska, Złota and Emilii Plater (tools/marszalkowska_ground.py): applied once, its cars stand free."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import marszalkowska_ground
    problem = marszalkowska_ground.check(data)
    report("FAIL" if problem else "OK", "marszalkowska ground", problem or "beds, trees, rows and paving in place")


def gdanska_check(data, report):
    """Arkadia and Dworzec Gdański (tools/gdanska_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import gdanska_ground
    problem = gdanska_ground.check(data)
    report("FAIL" if problem else "OK", "gdanska ground", problem or "trees, forecourt, allotments and cars in place")
def wola_west_check(data, report):
    """Western Wola (tools/wola_west_ground.py): applied once, its cars, trees, bins and lamps stand free."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import wola_west_ground
    problem = wola_west_ground.check(data)
    report("FAIL" if problem else "OK", "wola west ground", problem or "cars, lawns, trees, bins and lamps in place")


def zbawiciela_check(data, report):
    """Plac Zbawiciela's ground (tools/zbawiciela_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import zbawiciela_ground
    problem = zbawiciela_ground.check(data)
    report("FAIL" if problem else "OK", "plac Zbawiciela", problem or "beds, paved tracks, pavements, hedges and trees in place")


def ujazdowski_check(data, report):
    """Zamek Ujazdowski's ground (tools/ujazdowski_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import ujazdowski_ground
    problem = ujazdowski_ground.check(data)
    report("FAIL" if problem else "OK", "zamek ujazdowski", problem or "paving, trees, cars and footbridge in place")


def hala_mirowska_check(data, report):
    """Hala Mirowska's ground (tools/hala_mirowska_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import hala_mirowska_ground
    problem = hala_mirowska_ground.check(data)
    report("FAIL" if problem else "OK", "hala mirowska", problem or "parked cars and trees in place")


def teatralny_check(data, report):
    """Plac Teatralny's ground (tools/teatralny_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import teatralny_ground
    problem = teatralny_ground.check(data)
    report("FAIL" if problem else "OK", "plac teatralny", problem or "parked cars, strips and hedges in place")
def zacheta_check(data, report):
    """Zacheta's and Plac Grzybowski's ground (tools/zacheta_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import zacheta_ground
    problem = zacheta_ground.check(data)
    report("FAIL" if problem else "OK", "zacheta and plac grzybowski", problem or "parked cars, courts, walks and hedges in place")


def florian_check(data, report):
    """St Florian's Cathedral's surroundings (tools/florian_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import florian_ground
    problem = florian_ground.check(data)
    report("FAIL" if problem else "OK", "st florian", problem or "park, trees, bays and cars in place")


def polin_check(data, report):
    """The square round the POLIN museum (tools/polin_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import polin_ground
    problem = polin_ground.check(data)
    report("FAIL" if problem else "OK", "polin square", problem or "setts, beds, trees and parked cars in place")


def pkin_check(data, report):
    """Round the Palace of Culture (tools/pkin_ground.py): applied once, its cars and trees stand free."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import pkin_ground
    problem = pkin_ground.check(data)
    report("FAIL" if problem else "OK", "palace surroundings", problem or "finished streets, parked cars and trees in place")


def plac_zamkowy_check(data, report):
    """Plac Zamkowy's pavings (tools/plac_zamkowy_ground.py): applied once, its layout invariants hold."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import plac_zamkowy_ground
    problem = plac_zamkowy_ground.check(data)
    report("FAIL" if problem else "OK", "plac zamkowy", problem or "four pavings, two brick lines, walks toned")


def praga_beach_check(data, report):
    """The Praga bank at Most Świętokrzyski (tools/praga_beach.py): applied once, no tree on a way."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import praga_beach
    problem = praga_beach.check(data)
    report("FAIL" if problem else "OK", "praga beach", problem or "beach, wood floors, trees and bushes in place")


def bulwar_syrenka_check(data, report):
    """The boulevard by the Syrenka (tools/bulwar_syrenka_ground.py): applied once, the river's edge on the bank."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import bulwar_syrenka_ground
    problem = bulwar_syrenka_ground.check(data)
    report("FAIL" if problem else "OK", "syrenka boulevard", problem or "river edge, plaza bands, lawns and green bank in place")


def bulwary_check(data, report):
    """The left bank's boulevards (tools/bulwary_ground.py): applied once, the plazas' bands and the grey cycle path."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import bulwary_ground
    problem = bulwary_ground.check(data)
    report("FAIL" if problem else "OK", "boulevards", problem or "slabs, field stones, plaza bands and grey cycle paths in place")


def roof_parts_check(data, report):
    """tools/roof_parts.py: the Platinum Towers' cores stand at their wall strips' height (2026-12-11:
    a core 3 m lower left the strips as loose fins over the glass bays)."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import roof_parts
    problems = roof_parts.check(data)
    report("FAIL" if problems else "OK", "roof parts",
           "; ".join(problems) if problems else "%d tower cores level with their strips" % len(roof_parts.CORES))


def barrier_gates(data, report):
    """W8 of the walls look (tools/barrier_gates.py): the gaps and gate ends on the lines, counted from
    the lines themselves, against GATES_EXPECTED; by paths and by service roads from the pass's stamp
    (the line keeps no record of the way), which must add up to the same gaps and ends. Before the map
    has the pass (its stamp `barrier_gates` missing) this says so and passes."""
    stamp = data.get("barrier_gates")
    if not stamp:
        report("OK", "barrier gates", "not in this centrum.json yet (bake_osm.py runs tools/barrier_gates.py)")
        return
    lines = gaps = ends = leaves = 0
    gap_m = 0.0
    for l in data.get("lines", []):
        if "g" not in l and "ge" not in l:
            continue
        lines += 1
        for s, w, leaf in l.get("g", []):
            gaps += 1
            gap_m += w
            leaves += leaf != 0
        for v in l.get("ge", []):
            if v:
                ends += 1
                leaves += abs(v) == 2
    by = stamp.get("by", {})
    got = {"lines": lines, "gaps": gaps, "gap_m": round(gap_m, 1), "ends": ends, "leaves": leaves}
    sums = (by.get("gap_path", 0) + by.get("gap_service", 0) == gaps
            and by.get("open_path", 0) + by.get("open_service", 0) == ends)
    good = got == GATES_EXPECTED and sums
    report("OK" if good else "FAIL", "barrier gates",
           "%d lines, %d gaps %.0f m, %d gate ends, %d with leaves (by %s)%s%s" % (
               lines, gaps, gap_m, ends, leaves, ", ".join("%s %d" % kv for kv in sorted(by.items())),
               "" if got == GATES_EXPECTED else "; expected %s" % GATES_EXPECTED,
               "" if sums else "; the stamp's by does not add up to the gaps and ends"))


def sha256_file(path):
    """The file's SHA-256 (hex), or "" when it isn't there."""
    if not os.path.exists(path):
        return ""
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def read_json(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def split_state():
    """("OK" | "MISSING" | "STALE", detail, split digest) for index.json and sectors/*.json."""
    if not os.path.isfile(os.path.join(MAP, "lots.json")):
        return "MISSING", "missing: lots.json (run python3 -I tools/bake_lots.py with raw OSM)", ""
    index_path = os.path.join(MAP, "index.json")
    if not os.path.exists(index_path):
        return "MISSING", "missing: no game/map/index.json (the sector split): " + SETUP, ""
    stamp = read_json(os.path.join(MAP, "sectors", "split.stamp"))
    if not isinstance(stamp, dict):
        return "STALE", "no sectors/split.stamp (split before loop 3d-1): run python3 -I tools/bake_sectors.py", ""
    from bake_sectors import SPLIT_INPUTS, split_inputs
    absent = [f for f in SPLIT_INPUTS if not os.path.isfile(os.path.join(MAP, f))]
    if absent:
        return "MISSING", "missing split input: " + ", ".join(absent) + "; " + SETUP, ""
    now = split_inputs(MAP)
    changed = [f for f, h in sorted(now.items()) if stamp.get("inputs", {}).get(f) != h]
    if changed:
        return "STALE", "made from another %s: run python3 -I tools/bake_sectors.py" % ", ".join(changed), ""
    return "OK", "made from today's %s" % ", ".join(sorted(now)), stamp.get("digest", "")


def look_mismatch(stamp, look):
    """"" when a city.stamp matches the walls look asked for (or none is asked), else what differs."""
    if look and stamp.get("barrier_look") != look:
        return "walls look (%s, not %s)" % (stamp.get("barrier_look", "unstamped"), look)
    return ""


def fence_answers_mismatch(stamp, enabled):
    """Require a stamped boolean even for a city baked with the switch off."""
    baked = stamp.get("fence_answers")
    if baked is not enabled:
        label = {True: "on", False: "off"}[baked] if type(baked) is bool else "unstamped"
        return "fence answers (%s, expected %s)" % (label, "on" if enabled else "off")
    return ""


def removed_inputs(stamped, current):
    """The inputs a city.stamp lists that the tree no longer has."""
    return sorted(set(stamped) - set(current))


def rule_mismatch(stamp, fence_v2):
    from barrier_tiers import RULE_VERSION
    wanted = RULE_VERSION if fence_v2 else 0
    baked = stamp.get("fence_rule_version", 0)
    if type(baked) not in (int, float) or baked != wanted:
        return "fence rule version (%s, expected %d)" % (baked, wanted)
    return ""


def packed_resource(f):
    """Whether an open file is a whole RSCC resource packed with zstd in 64 KiB blocks (the block
    table adds up to the file's length and the closing magic is there; the blocks aren't unpacked)."""
    header = f.read(16)
    if len(header) != 16:
        return False
    magic, mode, block_size, raw_size = struct.unpack("<4sIII", header)
    if magic != b"RSCC" or mode != 2 or block_size != 65536 or raw_size == 0:
        return False
    count = raw_size // block_size + 1
    table = f.read(count * 4)
    if len(table) != count * 4:
        return False
    f.seek(16 + len(table) + sum(struct.unpack("<%dI" % count, table)))
    return f.read() == b"RSCC"


def first_unpacked_resource(map_dir):
    paths = [os.path.join(map_dir, name) for name in ("index.res", "proxies.scn")]
    for folder in ("sectors", "shared"):
        for root, dirs, files in os.walk(os.path.join(map_dir, folder)):
            dirs.sort()
            paths.extend(os.path.join(root, f) for f in sorted(files) if f.endswith((".res", ".scn")))
    for path in paths:
        try:
            with open(path, "rb") as f:
                if packed_resource(f):
                    continue
        except OSError:
            pass
        return os.path.relpath(path, map_dir)
    return ""


def city_state(keys, split_digest, look="", fence_v2=False, answers=""):
    """("OK" | "MISSING" | "STALE", detail) for the prebuilt sectors, index.res, proxies.scn."""
    if not os.path.isfile(os.path.join(MAP, "grounds.bin")):
        return "MISSING", "missing: grounds.bin (run python3 -I tools/bake_ground_mix.py with raw OSM)"
    scenes = [os.path.join(MAP, "sectors", "s_%d_%d.scn" % k) for k in keys]
    scenes += [os.path.join(MAP, "index.res"), os.path.join(MAP, "proxies.scn"), os.path.join(MAP, "shared")]
    absent = [os.path.relpath(p, MAP) for p in scenes if not os.path.exists(p)]
    if absent:
        return "MISSING", "missing: %s%s: %s" % (", ".join(absent[:4]), " and %d more" % (len(absent) - 4) if len(absent) > 4 else "", SETUP)
    rebuild = ("rebuild them with a renderer (godot --path game --resolution 320x180 --script "
               "res://tools/bake_city.gd, never --headless)")
    stamp = read_json(os.path.join(MAP, "sectors", "city.stamp"))
    if not isinstance(stamp, dict):
        return "STALE", "no sectors/city.stamp (built before loop 3d-1): " + rebuild
    changed = [p for p in city_inputs() if stamp.get("inputs", {}).get(p) != sha256_file(os.path.join(ROOT, "game", p))]
    # An input the stamp lists but the tree no longer has (a deleted street-front set) is stale too:
    # the sectors still hold what it drew (Codex review 2026-12-12, platform #4).
    changed += ["%s (removed)" % p for p in removed_inputs(stamp.get("inputs", {}), city_inputs())]
    changed += [p for p, digest in stamp.get("tangent_shaders", {}).items()
                if sha256_file(os.path.join(ROOT, "game", p)) != digest]
    if split_digest and stamp.get("split") != split_digest:
        changed.insert(0, "the sector split")
    # --barriers=LOOK: a city baked in another walls look is not the one asked for (Codex review
    # 2026-12-17, platform #1: Android's --skip-city reused the iOS city with panel fences).
    mismatch = look_mismatch(stamp, look)
    if mismatch:
        changed.insert(0, mismatch)
    mismatch = rule_mismatch(stamp, fence_v2)
    if mismatch:
        changed.insert(0, mismatch)
    default_answers = read_json(os.path.join(ROOT, "game", "data", "fence_answers.json"))
    enabled = answers == "on" if answers else bool((default_answers or {}).get("on", False))
    mismatch = fence_answers_mismatch(stamp, enabled)
    if mismatch:
        changed.insert(0, mismatch)
    if changed:
        return "STALE", "built from another %s: %s" % (", ".join(changed[:4]), rebuild)
    unpacked = first_unpacked_resource(MAP)
    if unpacked:
        return "STALE", "%s has no 64 KiB zstd resource header: %s" % (unpacked, rebuild)
    return "OK", "%d sector scenes, index.res and proxies.scn built from today's split, maps and scripts" % len(keys)


def city_inputs():
    """CITY_INPUTS and the .gd, .json and .bin files of each CITY_INPUT_DIRS folder, sorted by name."""
    out = list(CITY_INPUTS)
    for d in CITY_INPUT_DIRS:
        folder = os.path.join(ROOT, "game", d)
        if os.path.isdir(folder):
            out += [d + "/" + f for f in sorted(os.listdir(folder)) if f.endswith((".gd", ".json", ".bin"))]
    return out


def gd_code(text):
    """GDScript without its comments (a `#` outside a string to the line's end)."""
    out = []
    for line in text.splitlines():
        quote, kept = None, []
        for c in line:
            if quote:
                kept.append(c)
                if c == quote:
                    quote = None
            elif c in "\"'":
                quote = c
                kept.append(c)
            elif c == "#":
                break
            else:
                kept.append(c)
        out.append("".join(kept))
    return "\n".join(out)


def bake_reach(game=None):
    """(scripts, data files) bake_city.gd reaches, as paths under game/: res:// .gd paths,
    `extends "..."`, and class_name names used in code (strings and comments left out)."""
    game = game or os.path.join(ROOT, "game")
    names = {}
    for folder, _dirs, files in os.walk(game):
        if os.sep + "addons" in folder or os.sep + ".godot" in folder:
            continue
        for f in files:
            if f.endswith(".gd"):
                path = os.path.join(folder, f)
                with open(path, encoding="utf-8") as fh:
                    m = re.search(r"^class_name\s+(\w+)", fh.read(), re.M)
                if m:
                    names[m.group(1)] = os.path.relpath(path, game).replace(os.sep, "/")
    seen, data, todo = set(), set(), ["tools/bake_city.gd"]
    while todo:
        rel = todo.pop()
        path = os.path.join(game, rel)
        if rel in seen or not os.path.isfile(path):
            continue
        seen.add(rel)
        with open(path, encoding="utf-8") as fh:
            code = gd_code(fh.read())
        todo += re.findall(r"res://([\w/.-]+\.gd)\b", code)
        data.update(re.findall(r"res://(data/[\w/.-]+\.json)\b", code))
        for ext in re.findall(r'^extends\s+"([^"]+)"', code, re.M):
            todo.append(os.path.normpath(os.path.join(os.path.dirname(rel), ext)).replace(os.sep, "/"))
        bare = re.sub(r'"[^"\n]*"', '""', code)
        todo += [names[w] for w in set(re.findall(r"\b[A-Z]\w*\b", bare)) if w in names]
    return seen, data


def gd_city_inputs():
    """bake_city.gd's CITY_INPUTS and CITY_INPUT_DIRS, read from its source."""
    with open(os.path.join(ROOT, "game", "tools", "bake_city.gd"), encoding="utf-8") as fh:
        text = fh.read()
    lists = []
    for name in ("CITY_INPUTS", "CITY_INPUT_DIRS"):
        m = re.search(r"^const %s := \[(.*?)\]" % name, text, re.M | re.S)
        lists.append(re.findall(r'"([^"]+)"', gd_code(m.group(1))) if m else [])
    return lists


def key_gaps_in(text, listed, prefix="game/"):
    """The city inputs one workflow's map-derived hashFiles key misses; a key it cannot read counts as a gap."""
    import fnmatch
    miss, found = set(), 0
    for m in re.finditer(r"map-derived-\$\{\{\s*hashFiles\(([^)]*)\)", text):
        found += 1
        pats = re.findall(r"'([^']+)'", m.group(1))
        miss.update(p for p in listed if not any(fnmatch.fnmatch(prefix + p, q) for q in pats))
    if len(re.findall(r"map-derived-\$\{\{", text)) != found:  # 2026-12-12, Codex review tools #10
        miss.add("a map-derived key whose hashFiles(...) could not be read")
    return sorted(miss)


def cache_key_gaps(listed):
    """[(workflow, [city inputs its map-derived hashFiles patterns miss])] for every workflow with that key.

    The derived map files are cached under a key hashed from those patterns; a city input left out
    lets a changed input reuse sectors baked from the old one (an exact key hit is never re-saved)."""
    from bake_sectors import SPLIT_SCRIPTS
    out = []
    folder = os.path.join(ROOT, ".github", "workflows")
    for name in sorted(os.listdir(folder)) if os.path.isdir(folder) else []:
        with open(os.path.join(folder, name), encoding="utf-8") as fh:
            text = fh.read()
        missing = sorted(set(key_gaps_in(text, listed) + key_gaps_in(text, SPLIT_SCRIPTS, "tools/")))
        if missing:
            out.append((name, missing))
    return out


def inputs_check():
    """--inputs: every script and data file the bake reaches is a city input, in both lists."""
    scripts, data = bake_reach()
    gd_inputs, gd_dirs = gd_city_inputs()
    listed = set(city_inputs())
    failed = 0
    if (gd_inputs, gd_dirs) != (CITY_INPUTS, CITY_INPUT_DIRS):
        only_py = sorted(set(CITY_INPUTS + CITY_INPUT_DIRS) - set(gd_inputs + gd_dirs))
        only_gd = sorted(set(gd_inputs + gd_dirs) - set(CITY_INPUTS + CITY_INPUT_DIRS))
        print("check_map_data: FAIL: CITY_INPUTS differ between tools/check_map_data.py and game/tools/"
              "bake_city.gd (only here: %s; only there: %s; or the order)" % (", ".join(only_py) or "-", ", ".join(only_gd) or "-"))
        failed += 1
    missing = sorted((scripts | data) - listed)
    if missing:
        print("check_map_data: FAIL: the bake reaches %d file(s) that are not city inputs (add them to "
              "CITY_INPUTS in tools/check_map_data.py and game/tools/bake_city.gd, then re-bake): %s"
              % (len(missing), ", ".join(missing)))
        failed += 1
    gone = sorted(p for p in listed if not os.path.isfile(os.path.join(ROOT, "game", p)) and not p.startswith("map/"))
    if gone:
        print("check_map_data: FAIL: city inputs that don't exist: " + ", ".join(gone))
        failed += 1
    for wf, uncovered in cache_key_gaps(listed):
        # 2026-12-11 (PR #1517): a street-fronts set changed but the CI cache key didn't, so the
        # jobs restored sectors baked from the old set under the same (immutable) key and --fresh failed.
        print("check_map_data: FAIL: %s's map-derived cache key doesn't hash these bake inputs (add them to "
              "its hashFiles list): %s" % (wf, ", ".join(uncovered)))
        failed += 1
    from barrier_tiers import RULE_VERSION
    rule_stamp = {"fence_rule_version": RULE_VERSION}
    if rule_mismatch({}, False) or not rule_mismatch({}, True) or rule_mismatch(rule_stamp, True) or not rule_mismatch(rule_stamp, False):
        print("check_map_data: FAIL: fence rule versions must match the requested mode")
        return 1
    source = open(os.path.join(ROOT, "game", "scripts", "barrier_rules.gd"), encoding="utf-8").read()
    if f"const VERSION := {RULE_VERSION}\n" not in source:
        print("check_map_data: FAIL: Python and Godot fence rule versions differ")
        return 1
    # The walls look is part of a city's freshness when one is asked for (Codex review 2026-12-17).
    if look_mismatch({"barrier_look": "panels"}, "typed") == "" or look_mismatch({}, "typed") == "" \
            or look_mismatch({"barrier_look": "typed"}, "typed") != "" or look_mismatch({"barrier_look": "panels"}, "") != "":
        print("check_map_data: FAIL: --barriers=LOOK must call a city of another look stale and ask nothing without it")
        failed += 1
    if not all(fence_answers_mismatch({"fence_answers": enabled}, enabled) == ""
               and fence_answers_mismatch({"fence_answers": not enabled}, enabled)
               and fence_answers_mismatch({}, enabled) for enabled in (False, True)):
        print("check_map_data: FAIL: the stamped fence answers switch must match the requested mode")
        failed += 1
    # The guards themselves (Codex review 2026-12-12): a key split over lines is still read, a key
    # that cannot be read is a gap, a street-block file is a city input, a deleted input is stale.
    def rscc(mode, block, raw):
        return io.BytesIO(b"RSCC" + struct.pack("<IIII", mode, block, raw, 5) + b"block" + b"RSCC")
    good = rscc(2, 65536, 123).getvalue()
    if not packed_resource(io.BytesIO(good)) or any(packed_resource(f) for f in (
            rscc(2, 4096, 123), rscc(1, 65536, 123), rscc(2, 65536, 0), io.BytesIO(b"RSRC" + good[4:]),
            io.BytesIO(good[:12]), io.BytesIO(good[:16]), io.BytesIO(good[:-1]), io.BytesIO(good[:-4]))):
        print("check_map_data: FAIL: the packed resource check must ask for a whole 64 KiB RSCC zstd file")
        failed += 1
    split_key = "key=map-derived-${{ hashFiles(\n 'game/scripts/**'\n)}}"
    if key_gaps_in(split_key, ["scripts/a.gd", "data/street_blocks/1.bin"]) != ["data/street_blocks/1.bin"]:
        print("check_map_data: FAIL: the cache-key reader misses a street_blocks gap in a key split over lines")
        failed += 1
    if not key_gaps_in("key=map-derived-${{ format('x') }}", ["scripts/a.gd"]):
        print("check_map_data: FAIL: an unreadable map-derived key passes as covered")
        failed += 1
    if not any(p.startswith("data/street_blocks/") and p.endswith(".bin") for p in listed):
        print("check_map_data: FAIL: data/street_blocks is not hashed into the city stamp")
        failed += 1
    if removed_inputs({"data/street_fronts/gone.json": "x", "scripts/a.gd": "y"}, ["scripts/a.gd"]) != ["data/street_fronts/gone.json"]:
        print("check_map_data: FAIL: a deleted city input is not reported as removed")
        failed += 1
    if not failed:
        print("check_map_data: OK (the bake reaches %d scripts and %d data files, all %d city inputs)"
              % (len(scripts), len(data), len(listed)))
    return 1 if failed else 0


def gugik_missing():
    """Loop 3d-1: the GUGiK-only bake outputs (derived, not committed) that aren't there."""
    return [f for f in GUGIK_DERIVED if not os.path.exists(os.path.join(MAP, f))]


def freshness(look="", fence_v2=False, answers=""):
    """--fresh: the GUGiK outputs, the split, then the prebuilt sectors (baked in walls look `look`, when given)."""
    if gugik_missing():
        return "MISSING", "missing: %s: run tools/setup_map.sh --full (it needs GUGiK's raw data)" % ", ".join(gugik_missing())
    state, detail, digest = split_state()
    if state != "OK":
        return state, detail
    index = read_json(os.path.join(MAP, "index.json")) or {}
    keys = [tuple(k) for k in index.get("sectors", {}).get("keys", [])]
    missing = [k for k in keys if not os.path.exists(os.path.join(MAP, "sectors", "%d_%d.json" % k))]
    if not keys or missing:
        return "MISSING", "sector files missing: " + SETUP
    state, detail = city_state(keys, digest, look, fence_v2, answers)
    return state, ("split OK; " if state == "OK" else "") + detail


def sectors(data, expected, report, layer):
    """Loop 3c: the sector split and the prebuilt sectors (loop 3d-1: derived, maybe missing)."""
    state, detail, digest = split_state()
    if state == "MISSING":
        report("WARN", "sector split", detail)
        return
    index_path = os.path.join(MAP, "index.json")
    index = read_json(index_path)
    if not isinstance(index, dict):
        report("FAIL", "index.json", f"can't read {index_path} (run python3 -I tools/bake_sectors.py)")
        return
    keys = [tuple(k) for k in index.get("sectors", {}).get("keys", [])]
    if not keys:
        report("FAIL", "index.json", "no sector grid (run python3 -I tools/bake_sectors.py)")
        return
    size = float(index["sectors"].get("size", 512.0))
    adjusted = dict(data)
    apply_lot_edits(adjusted, read_json(os.path.join(MAP, "lots.json")))
    trees, parked = Counter(), Counter()
    crowns = 0
    lamps = 0
    fixture_rows = Counter()
    expected_drops = set(zip(layer.get("furniture_suppressed", [])[::2],
                             layer.get("furniture_suppressed", [])[1::2]))
    sector_drops_match = True
    effective_lamps = Counter()
    head_rows = Counter()
    heads_match = True
    files, missing = 0, []
    for k in keys:
        s = read_json(os.path.join(MAP, "sectors", "%d_%d.json" % k))
        if not isinstance(s, dict):
            missing.append("%d_%d.json" % k)
            continue
        files += 1
        real = s.get("trees3d", [])
        crown = s.get("trees3d_crown", [])
        for i in range(0, len(real) - 5, 6):
            if (math.floor(real[i] / size), math.floor(real[i + 1] / size)) == k:
                has_crown = i // 6 < len(crown)
                tree = (*real[i:i + 6], crown[i // 6] if has_crown else None)
                trees[tree] += 1
                crowns += has_crown
        cars = s.get("parked", [])
        for i in range(0, len(cars) - 3, 4):
            if (math.floor(cars[i] / size), math.floor(cars[i + 1] / size)) == k:
                parked[tuple(cars[i:i + 4])] += 1
        poles = s.get("lamps", [])
        mapped = list(zip(poles[::2], poles[1::2]))
        flat_drops = s.get("furniture_suppressed", [])
        drops = list(zip(flat_drops[::2], flat_drops[1::2]))
        sector_drops_match &= (len(flat_drops) % 2 == 0
                               and Counter(drops) == Counter(expected_drops.intersection(mapped)))
        drop_set = set(drops)
        for x, z in mapped:
            if (math.floor(x / size), math.floor(z / size)) == k:
                lamps += 1
                if (x, z) not in drop_set:
                    effective_lamps[(x, z, "legacy")] += 1
        fixture_ids = set()
        owned_ids = set()
        fixtures = s.get("furniture", [])
        for i in range(0, len(fixtures), 7):
            row = tuple(fixtures[i:i + 7])
            fixture_ids.add(row[6])
            if (math.floor(row[0] / size), math.floor(row[1] / size)) == k:
                fixture_rows[row] += 1
                effective_lamps[(row[0], row[1], "resolved")] += 1
                owned_ids.add(row[6])
        heads = s.get("furniture_heads", [])
        for i in range(0, len(heads), 6):
            row = tuple(heads[i:i + 6])
            heads_match &= row[4] in fixture_ids
            if row[4] in owned_ids:
                head_rows[row] += 1
    if missing:
        report("WARN", "sectors", "missing: %d sector files (%s): %s" % (len(missing), ", ".join(missing[:4]), SETUP))
        return
    real = adjusted.get("trees3d", [])
    crown = adjusted.get("trees3d_crown", [])
    cars = adjusted.get("parked", [])
    want_trees = Counter((*real[i:i + 6], crown[i // 6] if i // 6 < len(crown) else None)
                         for i in range(0, len(real) - 5, 6))
    want_cars = Counter(tuple(cars[i:i + 4]) for i in range(0, len(cars) - 3, 4))
    report("OK" if trees == want_trees else "FAIL", "sectors trees3d",
           f"{trees.total() * 6} values over {files} sectors (expected {len(real)} after lot edits, including positions and crowns)")
    report("OK" if crowns == len(crown) else "FAIL", "sectors trees3d_crown",
           f"{crowns} over the sectors (expected {len(crown)} after lot edits)")
    report("OK" if parked == want_cars else "FAIL", "sectors parked",
           f"{parked.total() * 4} values over the sectors (expected {len(cars)} after lot edits, including positions)")
    report("OK" if lamps * 2 == expected["lamps"] else "FAIL", "sectors lamps",
           f"{lamps * 2} values over the sectors (expected {expected['lamps']})")
    if layer and state == "OK":
        fixtures = layer["furniture"]
        heads = layer["furniture_heads"]
        want_fixtures = Counter(tuple(fixtures[i:i + 7]) for i in range(0, len(fixtures), 7))
        want_heads = Counter(tuple(heads[i:i + 6]) for i in range(0, len(heads), 6))
        report("OK" if heads_match and fixture_rows == want_fixtures and head_rows == want_heads else "FAIL",
               "sector furniture", f"{fixture_rows.total()} supports own {head_rows.total()} head rows")
        mapped = data["lamps"]
        want_lamps = Counter((x, z, "legacy") for x, z in zip(mapped[::2], mapped[1::2])
                             if (x, z) not in expected_drops)
        want_lamps.update((row[0], row[1], "resolved") for row in want_fixtures.elements())
        report("OK" if sector_drops_match and effective_lamps == want_lamps else "FAIL",
               "effective sector lamps", f"{len(expected_drops)} mapped suppressions including sector margins")
        common_fields = ("furniture_kinds", "furniture_signs", "furniture_payloads")
        report("OK" if all(index.get(k) == layer.get(k) for k in common_fields) else "FAIL",
               "index furniture", "shared kind table, signs and payloads")
    pois = len(index.get("pois", []))
    report("OK" if pois == expected["pois"] else "FAIL", "index pois", f"{pois} (expected {expected['pois']})")
    report("OK" if index.get("graph", {}).get("edges") and index.get("palm") else "FAIL", "index graph, palm",
           "present" if index.get("graph", {}).get("edges") and index.get("palm") else "missing")
    if state == "OK":
        same_graph = index.get("graph") == data.get("graph")
        same_input = index.get("paths") == data.get("paths") and index.get("road_rule_marks") == road_rule_marks(data)
        report("OK" if same_graph and same_input else "FAIL", "index road rules",
               "graph, crossings and paint match centrum.json" if same_graph and same_input
               else "global rule inputs differ from centrum.json: re-run bake_sectors.py")
    report("OK" if state == "OK" else "WARN", "sector files", detail)
    state, detail = city_state(keys, digest)
    report("OK" if state == "OK" else "WARN", "prebuilt sectors", detail)


if __name__ == "__main__":
    sys.exit(main())
