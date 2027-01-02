"""Loop 3c: split the baked map into 512 m sectors, so the game can stream the city.

    python3 -I tools/bake_sectors.py [MAP_DIR]          (MAP_DIR defaults to game/map)

Run it after the bake chain (bake_osm.py, bake_gugik.py, bake_ao.py, bake_lights.py,
bake_water.py) and before the prebuilt city (tools/bake_city.gd), as docs/DEVELOPMENT.md "Map data"
says. It reads centrum.json, lots.json, lod2.bin, lod2.json and the terrain grid bounds, and writes:

  index.json             the global index (docs/DEMO.md 2.4): what the whole map needs at
                         once: the lane graph, decks, approaches and tunnels, the points of
                         interest and addresses, the landmark outlines, the water's edge, the
                         kerbs and islands the car feels, and what the minimap, traffic,
                         trams, people, missions and easter eggs read (roads, paths, areas,
                         trams, signals, platforms, guard rails, columns, parked cars, the
                         scanned trees); `site_parts` (the building parts landmarks.gd finds
                         its sites in) and `sectors` (the grid).
  sectors/<i>_<j>.json   one sector's features, in the same shape as centrum.json: every
                         feature that comes within MARGIN of the sector (a way crossing a
                         border goes to both, with its full geometry, so kerbs and markings
                         meet), and every point thing (trees, lamps, parked cars, props)
                         within POINT_MARGIN. The map builder keeps only the triangles,
                         instances and colliders whose centre lies in the sector, so the
                         sectors together are the monolithic city exactly.
                         Its `lod2_runs` are the LoD2 buildings (whole ones) that come within
                         MARGIN: pairs of vertex indices into lod2.bin, one pair per building
                         (the builder's runs of one style seed, found here once on the whole
                         file, so a building never merges with a neighbour of the same seed).

Sector (i, j) covers x in [i * 512, (i + 1) * 512) and z in [j * 512, (j + 1) * 512), from the
map's origin (bake_osm.py LAT0/LON0; the origin and the box are unchanged by this loop).
The AO, lamp-light and surface maps stay whole (one texture each, shared by every sector):
see docs/DEVELOPMENT.md "Sectors and streaming" for why, and what loop 3d does instead.

Loop 3d-1: these files are derived and not committed (.gitignore); a fresh clone makes them
with tools/setup_map.sh. It also writes sectors/split.stamp: the SHA-256 of what it read (SPLIT_INPUTS),
so tools/check_map_data.py tells a stale split by content, not by file times (a checkout
scrambles those).

Standard library only; prints what it wrote.
"""
import hashlib
import json
import math
import os
import re
import struct
import sys
from array import array

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import map_shape  # noqa: E402  (map north: the box and its north extension)

SECTOR = 512.0
BUILDING_SLACK = 6.0   # bake_osm.py keeps buildings hanging this far over the map's edge
# Loop 3d-1: the map files and Python sources hashed into sectors/split.stamp.
SPLIT_INPUTS = ["centrum.json", "lots.json", "lod2.bin", "lod2.json", "terrain.json"]
SPLIT_SCRIPTS = ["bake_sectors.py", "map_shape.py"]
# Features (ways, areas, buildings) go to every sector within this many metres of their box:
# their own triangles reach a road's width beyond its line (27.5 m wide, 10 m off its line at
# most), and the builder looks round them (a shop sign looks up to ~33 m ahead for a street).
# A part that may float (min_height >= 10 m, map_builder.gd FLOAT_MIN) brings along whatever
# could carry it (the parts and LoD2 footprints under it, however far it reaches).
MARGIN = 48.0
FLOAT_MIN = 10.0
FLOAT_SLACK = 2.5
# A shop sign looks this far from its building for a street, and this far for a roof in front.
SIGN_STREET = 40.0
SIGN_FRONT = 8.0
# Point things (trees, lamps, props, parked cars): their instances are filed by position,
# but a lamp's halo hangs 1.2 m off it and a parked car's collider reaches 2.1 m.
POINT_MARGIN = 8.0
# Map north: a sector is kept when it meets the map grown by this (the ground's 10 m cells on the
# map's edge, and the 6 m a building may hang over it).
GROUND_CELL = 10.0

# Per-sector feature lists of dictionaries, and where each keeps its geometry.
SECTOR_LISTS = {
    "roads": "p", "paths": "p", "trams": "p", "areas": "p", "buildings": "p", "markings": "p",
    "carriage": "p", "kerbs": "p", "medians": "s", "guards": "p", "symbols": "xz", "sand": "p",
    "sandbars": "p", "rails": "p", "platforms": "p", "islands": "p", "lines": "p", "surfaces": "p",
    "steps": "p", "walls": "p", "garage_doors": "c", "tram_xings": "p", "asphalt_fills": "p", "tram_noses": "p",
    "citywalls": "p", "lots": "p",
}
# Flat point lists: values per thing.
SECTOR_POINTS = {"trees": 4, "lamps": 2, "signals": 3, "parked": 4, "benches": 3, "bins": 3,
                 "bikes": 3, "columns": 3, "shelters": 3, "tree_pits": 3, "lamp_fixtures": 4, "parked_authored": 2,
                 "furniture": 7, "furniture_suppressed": 2}
# Small whole-map lists every sector's builder reads as they are.
SECTOR_WHOLE = ["lod2_cuts", "lod2_open"]
# Keys only the sectors need (the rest of centrum.json goes to the index). The rails stay in the
# index too: trains.gd runs on the whole network (docs/design/railway.md T1). So do the crossings
# paved over tram beds: rail_feel.gd asks the whole map where the sleepers are covered.
SECTOR_ONLY = {"buildings", "markings", "carriage", "symbols", "sand", "sandbars", "surfaces",
               "steps", "lines", "walls", "garage_doors", "lamps", "lamp_fixtures", "benches", "bins",
               "bikes", "shelters", "trees", "trees3d_crown", "asphalt_fills", "tram_noses",
               "citywalls", "lots", "tree_pits", "parked_authored", "furniture", "furniture_heads",
               "furniture_suppressed"}

# Where landmarks.gd looks for the building parts its sites are made of (it reads every
# building whose centre lies inside one of these): the outlines it finds by name and the
# areas it searches by position (landmarks.gd _find_sites, _find_stadium, _find_centralna,
# _find_towers, _palace_frame). tools/bake_city.gd checks the sites found from `site_parts`
# against the whole map's, so a landmark added there without a line here fails the bake.
SITE_NAMES = ["Polski Związek Niewidomych", "Pałac Kultury i Nauki", "Złote Tarasy", "Lumen", "Skylight", "Rotunda PKO", "Varso Tower",
              # Bella Wiślana (landmarks/river.gd _find_bella_italia, 2026-12-10): the OSM ring `Bella Italia`
              "Bella Italia",
              "Ministerstwo Finansów",
              # Varso Place (Krajobraz K3, 2026-11-02): the roof terraces on Varso 1 and 2 (landmarks.gd
              # _build_varso_place reads their parts' heights; the buildings stay the map's)
              "Varso I", "Varso II",
              # the skyline's towers (landmarks.gd TOWERS, the landmarks loop)
              "Złota 44", "Warsaw Spire", "Q22", "Rondo 1", "InterContinental", "Cosmopolitan",
              "Warsaw Trade Tower", "Skyliner", "Warsaw Unit", "Mennica Legacy Tower", "Generation Park Y",
              # RD-3 (2026-11-06): the roof terraces on Generation Park Z and X (landmarks.gd _find_terraces)
              "Generation Park Z", "Generation Park X",
              "Skysawa", "Błękitny Wieżowiec", "Warszawskie Centrum Finansowe", "Centrum LIM", "Chałubińskiego 8",
              "Spektrum Tower", "The Bridge", "Bellona", "Hilton Warsaw City", "The Westin Warsaw", "Novotel Warszawa Centrum", "Centrum Marszałkowska",
              "Central Tower", "Ilmet", "Platinum Tower A", "Platinum Tower B", "Pekao Tower", "Łucka City", "Prosta Tower", "Widok Towers", "PZU Tower", "JM Tower",
              "Babka Tower",  # Babka Tower (landmarks.gd TOWERS babka, 2026-11-15)
              # map north (2026-10-31): Arkadia, for the landmarks lane (docs/DEMO.md 2.2)
              "Westfield Arkadia", "Klif",
              # first scene item 3 (2026-10-31): the Eastern Wall's stores (landmarks.gd DTC)
              "Junior", "Sawa", "Wars",
              # the Copernicus Science Centre (2026-11-01): its low wings and the overhanging corner
              "Centrum Nauki Kopernik",
              # the University Library (2026-10-31): its roof houses and round lights
              "Biblioteka Uniwersytecka",
              # Hotel Metropol (rebuilt whole from its parts: landmarks.gd _build_metropol_sign)
              "Hotel Metropol",
              # The two rail pavilions and the street kiosk on the south edge of their plaza.
              "PKP Warszawa Śródmieście", "Lussi",
              # Ujazdowski Castle (2026-11-01): a model on its mapped outline
              "Zamek Ujazdowski",
              "Pałac Staszica",  # Whole palace and the court (landmarks/kp_staszic.gd).
              # HOTEL PIURE's rooftop sign LORETKA (landmarks.gd _build_loretka reads its parts' height)
              "Puro Warszawa Centrum",
              # Level 26, the rooftop club on the Atlas Tower (landmarks.gd _build_level26_club reads its crown)
              "Atlas Tower",
              # Hortus (2026-11-02): its tenement-style flats on Drewniana, unnamed in OSM, found
              # by landmarks.gd HORTUS_FLATS_AT next to the outline
              "Hortus",
              # Plac Bankowy (2026-11-02): the Ratusz's colonnades stand on its mapped columns
              # (landmarks.gd _build_ratusz reads the building=column parts by the outline)
              "Urząd Miasta Stołecznego Warszawy",
              "Muzeum Wodociągów i Kanalizacji",
              "Telewizja Polska", "Naczelny Sąd Administracyjny",
              'Dom Katolicki "Roma"',  # Named outline, west wing and auditorium.
              "Urząd Dzielnicy Śródmieście",  # nowogrodzka_palac and its court parts
              "Mercure Warszawa Grand", "Mercure Warszawa Centrum",
              "Polska Grupa Energetyczna", "Centrum Giełdowe",
              "Central Point",  # Row 205: tower, podium and recessed ground-floor parts
              "Motel One Warsaw-Chopin", "Holiday Inn Warszawa City Centre", "Wise Point", "Life Building",  # Row 208
              "Kamienica Lilpopów", "Rezydencja Warecka", "Centrum Handlowe Arkada",  # Row 209
              "Prokuratura Rejonowa Warszawa-Praga Północ", "Kamienica Juliana Różyckiego",  # Row 210
              "Ibis Warszawa Stare Miasto",  # Row 211
              "Warsaw Towers", "Dworzec Warszawa Gdańska",  # Row 212
              "Kolmex", "Prime Corporate Center",  # Row 215: upper L, shaft, wing and crown
              "Miejskie Przedsiębiorstwo Wodociągów i Kanalizacji",  # Row 218
              "Dom Dziennikarza", "Allegro", "Katakumby",  # Row 219
              "The Nest",  # Piękna 49 (landmarks/the_nest.gd)
              "Fort Legionów",  # Row 220: the two unnamed radial projections reach beyond the redoubt.
              "Salzburg Center",  # Row 230: the named courtyard return and upper overhang at Grójecka 5.
              "Biblioteka Publiczna m.st. Warszawy",  # Koszykowa library's unnamed rear halls
              "XVIII Liceum Ogólnokształcące im. Jana Zamoyskiego",
              'Trybuna "Kamienna"',
              "Wolf Marszałkowska", "PKO BP",  # Aleje offices (landmarks/aleje_offices.gd)
              ]
SITE_PAD = 12.0
# Building kinds landmarks.gd finds wherever they lie (the barges, 2026-11-01: _find_barges).
SITE_KINDS = ("boat", "houseboat")
# Buildings on the water that landmarks.gd turns into a hull by name (river.gd SAUNA_NAME: the
# floating sauna, mapped as a pavilion; build 20 M5, 2026-12-10).
SITE_BUILDING_NAMES = ("Sauna Wisła", "Pałac Kossakowskich")
SITE_AREAS = [
    # wola_karolkowa.gd: unnamed apartment and historic outlines.
    (-3101.0, 138.0, -3013.0, 200.0),  # wk_grzybowska85
    (-3093.0, 201.0, -3008.0, 242.0),  # wk_grzybowska85a
    (-3003.0, 188.0, -2977.0, 226.0),  # wk_przyokopowa35
    (-3109.0, 828.0, -3088.0, 856.0),  # wk_przyokopowa10
    (-3090.0, 583.0, -3063.0, 620.0),  # noho_office
    (-3060.0, 388.0, -2999.0, 430.0),  # wk_hrubieszowska6a and the two attached ranges
    (-3062.0, 444.0, -3035.0, 466.0),  # wk_hrubieszowska7
    (-3089.0, 449.0, -3057.0, 472.0),  # wk_hrubieszowska9
    (1438.0, -174.0, 1440.0, -172.0), (1464.0, -136.0, 1466.0, -134.0),
    (1481.0, -134.0, 1484.0, -132.0), (1427.5, -160.5, 1430.0, -158.0),  # nar_wybrzeze
    (1293.0, -414.5, 1295.5, -412.0), (1272.5, -446.5, 1275.0, -444.0),  # nar_toalety
    (1649.0, -441.0, 1651.0, -439.0), (1666.0, -431.0, 1668.0, -429.0),  # nar_pawilon
    (1710.5, -459.5, 1713.0, -457.0), (1689.5, -448.0, 1692.0, -445.5),  # nar_wentylatornia
    (1442.0, -408.0, 1445.0, -406.0), (1287.0, -672.0, 1290.0, -669.0),  # nar_brama
    (-365.6, -517.8, -365.2, -517.4),  # kp_obozna, the unnamed L-shaped range
    (-408.8, -579.6, -408.3, -579.2),  # kp_sewerynow_tall
    (-336.6, -486.5, -336.1, -486.0),  # kopernika_block
    (-470.0, -508.0, -424.0, -342.0),  # Nowy Świat palace and its north neighbour (kp_zamoyski.gd)
    (-563.0, -551.0, -560.0, -548.0),  # traugutta_block (landmarks/kp_krolewska.gd)
    # Krakowskie Przedmieście 4 to 26 with their yards (krakowskie_rows.gd).
    (-445.0, -640.0, -363.0, -500.0),
    # The seminary behind the Carmelites, Res Sacra Miser with its court, Bednarska 2 (the same file).
    (-533.0, -1100.0, -529.0, -1096.0), (-618.0, -1233.0, -600.0, -1215.0), (-600.0, -1184.0, -592.0, -1176.0),
    # The University yard (the same file) and the block between Traugutta and Czackiego (czackiego_rows.gd).
    (-456.0, -790.0, -410.0, -680.0), (-370.0, -765.0, -220.0, -580.0), (-740.0, -520.0, -636.0, -350.0),
    # Pałac Wesslów, the Kozia wing and the row on the east side of Kozia (landmarks/kp_wessel.gd).
    (-724.0, -1182.0, -679.0, -1056.0),
    (-1065.4, 715.4, -1063.3, 717.5),  # roma_office (landmarks/nowogrodzka_offices.gd)
    (-1135.0, 670.3, -1132.9, 672.4),  # nowogrodzka_urzad (former Bank Rolny)
    (-762.0, 1165.0, -730.0, 1250.0),  # poznanska_office and its neighbours' columns (landmarks/poznanska_office.gd)
    (-830.0, 645.0, -797.0, 672.0),  # wolf_marszalkowska podium, plant and east frontage
    (-842.0, 606.0, -810.0, 640.0),  # pko_marszalkowska shaft, podium and service court
    (-781.0, 719.0, -770.0, 735.0),  # marszalkowska_87 footprint has no OSM building
    (-746.0, 821.0, -742.0, 825.0),  # marszalkowska_85, unnamed outline 1567
    (-798.0, 833.0, -795.0, 836.0),  # wspolna_47, unnamed outline 416
    (126, -1112, 244, -1003), (254, -1043, 385, -918),  # bulwar_kopernik
    (253, -1067, 333, -990),  # statki_powisle, including the suppressed boat outline
    (781.0, -448.0, 884.0, -289.0), (869.0, -309.0, 972.0, -172.0),  # bulwar_solec
    (846.0, -378.0, 949.0, -228.0),  # barki_solec
    (-1563.0, 762.0, -1555.0, 770.0), (-1554.0, 792.0, -1546.0, 800.0),  # jerozolimskie_83
    (-1080.1, 582.5, -1078.1, 584.5),  # jerozolimskie_53 (landmarks/jerozolimskie.gd)
    (-1067.0, 585.5, -1065.0, 587.5),  # jerozolimskie_53 (landmarks/jerozolimskie.gd)
    (-1015.7, 590.0, -1013.7, 592.0),  # jerozolimskie_49 (landmarks/jerozolimskie.gd)
    (-993.5, 545.4, -991.5, 547.4),  # jerozolimskie_47 (landmarks/jerozolimskie.gd)
    (-981.9, 552.2, -979.9, 554.2),  # jerozolimskie_47 (landmarks/jerozolimskie.gd)
    (-1007.2, 563.9, -1005.2, 565.9),  # jerozolimskie_47 (landmarks/jerozolimskie.gd)
    (-995.8, 570.0, -993.8, 572.0),  # jerozolimskie_47 (landmarks/jerozolimskie.gd)
    (-1001.1, 540.0, -999.1, 542.0),  # jerozolimskie_47's bay over the gate (landmarks/jerozolimskie.gd)
    (-981.8, 534.6, -979.8, 536.6),  # jerozolimskie_47's corner turret (landmarks/jerozolimskie.gd)
    # Towarowa 25A and 25: nameless outlines (daszynski.gd, 2026-12-26)
    (-2862.0, 340.0, -2852.0, 362.0), (-2846.0, 308.0, -2836.0, 324.0),
    # Wronia 31 and the white street fronts by Plac Europejski.
    (-2650.0, 150.0, -2595.0, 225.0), (-2595.0, 105.0, -2495.0, 200.0),
    (-2634.0, 110.5, -2618.0, 112.0), (-2610.5, 146.0, -2609.0, 147.2),
    (-1728.2, -540.3, -1726.2, -538.3),  # mirow_market (landmarks/mirowska.gd)
    (-1735.0, -567.3, -1733.0, -565.3),  # mirow_market (landmarks/mirowska.gd)
    (-1758.3, -561.4, -1756.3, -559.4),  # mirow_market (landmarks/mirowska.gd)
    (-1751.5, -534.5, -1749.5, -532.5),  # mirow_market (landmarks/mirowska.gd)
    (-1739.8, -537.4, -1737.8, -535.4),  # mirow_market (landmarks/mirowska.gd)
    (-1746.7, -564.4, -1744.7, -562.4),  # mirow_market (landmarks/mirowska.gd)
    (-1775.7, -487.9, -1773.7, -485.9),  # mirow_market (landmarks/mirowska.gd)
    (-1809.8, -489.8, -1807.8, -487.8),  # mirow_market (landmarks/mirowska.gd)
    (-1734.5, -517.4, -1732.5, -515.4),  # mirow_market (landmarks/mirowska.gd)
    (-1735.4, -511.7, -1733.4, -509.7),  # mirow_market (landmarks/mirowska.gd)
    (-1749.3, -514.8, -1747.3, -512.8),  # mirow_market (landmarks/mirowska.gd)
    (-1669.0, -537.7, -1667.0, -535.7),  # mirow_stalls (landmarks/mirowska.gd)
    (-1367.6, -559.2, -1365.6, -557.2),  # marszalkowska_111a (landmarks/mirowska.gd)
    (-1367.5, -559.2, -1365.5, -557.2),  # marszalkowska_111a (landmarks/mirowska.gd)
    (-1436.4, -498.5, -1434.4, -496.5),  # graniczna_4 (landmarks/mirowska.gd)
    (-1436.3, -498.4, -1434.3, -496.4),  # graniczna_4 (landmarks/mirowska.gd)
    (-1906.8, -646.2, -1904.8, -644.2),  # jpii_32 (landmarks/mirowska.gd)
    (-1911.1, -643.8, -1909.1, -641.8),  # jpii_32 (landmarks/mirowska.gd)
    (883.9, 1546.2, 885.9, 1548.2),  # legia_tennis (landmarks/lazienkowska.gd)
    (946.8, 1549.6, 948.8, 1551.6),  # legia_tennis (landmarks/lazienkowska.gd)
    (918.4, 1584.5, 920.4, 1586.5),  # legia_tennis (landmarks/lazienkowska.gd)
    (901.9, 1586.8, 903.9, 1588.8),  # legia_tennis (landmarks/lazienkowska.gd)
    (1058.0, 1702.8, 1060.0, 1704.8),  # uk_embassy (landmarks/lazienkowska.gd)
    (1103.8, 1704.6, 1105.8, 1706.6),  # uk_embassy (landmarks/lazienkowska.gd)
    (1079.0, 1712.1, 1081.0, 1714.1),  # uk_embassy (landmarks/lazienkowska.gd)
    (1114.5, 1707.1, 1116.5, 1709.1),  # uk_embassy (landmarks/lazienkowska.gd)
    (-2650.5, -2153.5, -2648.5, -2151.5),  # radoslawa_osiedle (landmarks/radoslawa.gd)
    (-2673.5, -2097.5, -2671.5, -2095.5),  # radoslawa_osiedle (landmarks/radoslawa.gd)
    (-2598.5, -2102.5, -2596.5, -2100.5),  # radoslawa_osiedle (landmarks/radoslawa.gd)
    (-2598.5, -2142.5, -2596.5, -2140.5),  # radoslawa_osiedle (landmarks/radoslawa.gd)
    (-2486.94, -2406.88, -2485.94, -2405.88),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2490.20, -2410.18, -2489.20, -2409.18),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2484.01, -2413.44, -2483.01, -2412.44),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2476.83, -2422.90, -2475.83, -2421.90),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2475.22, -2432.07, -2474.22, -2431.07),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2489.65, -2403.09, -2488.65, -2402.09),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2482.53, -2405.78, -2481.53, -2404.78),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2466.40, -2429.60, -2465.40, -2428.60),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2496.00, -2415.65, -2495.00, -2414.65),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2494.20, -2408.58, -2493.20, -2407.58),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2490.70, -2403.25, -2489.70, -2402.25),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2486.16, -2396.54, -2485.16, -2395.54),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2472.74, -2403.88, -2471.74, -2402.88),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2475.80, -2402.12, -2474.80, -2401.12),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2478.78, -2400.40, -2477.78, -2399.40),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2477.55, -2400.61, -2476.55, -2399.61),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2486.05, -2427.97, -2485.05, -2426.97),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2478.51, -2421.71, -2477.51, -2420.71),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2471.00, -2441.87, -2470.00, -2440.87),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2473.38, -2440.27, -2472.38, -2439.27),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2486.88, -2433.88, -2485.88, -2432.88),  # slominskiego19 (landmarks/slominskiego.gd)
    (-2542.11, -2404.90, -2541.11, -2403.90),  # slominskiego17 (landmarks/slominskiego.gd)
    (-2545.01, -2402.50, -2544.01, -2401.50),  # slominskiego17 (landmarks/slominskiego.gd)
    (-2997.5, -2488.5, -2995.5, -2486.5),  # burakowska_16 (landmarks/radoslawa.gd)
    (-2997.5, -2545.5, -2995.5, -2543.5),  # burakowska_16 (landmarks/radoslawa.gd)
    (-3053.5, -2488.5, -3051.5, -2486.5),  # burakowska_16 (landmarks/radoslawa.gd)
    (-3008.5, -2605.5, -3006.5, -2603.5),  # burakowska_16 (landmarks/radoslawa.gd)
    (-3036.5, -2549.5, -3034.5, -2547.5),  # burakowska_16 (landmarks/radoslawa.gd)
    (-3050.5, -2579.5, -3048.5, -2577.5),  # burakowska_16 (landmarks/radoslawa.gd)
    (-2784.5, -2070.5, -2782.5, -2068.5),  # klopot_hotel (landmarks/radoslawa.gd)
    (-2780.5, -2094.5, -2778.5, -2092.5),  # klopot_hotel (landmarks/radoslawa.gd)
    (-2788.5, -2104.5, -2786.5, -2102.5),  # klopot_hotel (landmarks/radoslawa.gd)
    (-2947.5, -2302.5, -2945.5, -2300.5),  # burakowska_yard (landmarks/radoslawa.gd)
    (-2940.5, -2295.5, -2938.5, -2293.5),  # burakowska_yard (landmarks/radoslawa.gd)
    (-2941.5, -2318.5, -2939.5, -2316.5),  # burakowska_yard (landmarks/radoslawa.gd)
    (-2951.5, -2288.5, -2949.5, -2286.5),  # burakowska_yard (landmarks/radoslawa.gd)
    (-2953.5, -2317.5, -2951.5, -2315.5),  # burakowska_yard (landmarks/radoslawa.gd)
    (-2991.5, -2298.5, -2989.5, -2296.5),  # burakowska_yard (landmarks/radoslawa.gd)
    (-2975.5, -2306.5, -2973.5, -2304.5),  # burakowska_yard (landmarks/radoslawa.gd)
    (-2502.6, -2720.7, -2442.7, -2670.5),  # central_garden north shell
    (-2502.8, -2644.9, -2439.4, -2580.5),  # central_garden south shell
    (-2010.4, -2314.1, -2008.8, -2312.5),  # inflancka_estate (landmarks/inflancka_estate.gd)
    (-1994.1, -2229.1, -1992.5, -2227.5),  # stawki_triangle (landmarks/inflancka_estate.gd)
    (-1943.2, -2209.8, -1941.7, -2208.2),  # stawki_triangle (landmarks/inflancka_estate.gd)
    (-1963.2, -2254.0, -1961.7, -2252.4),  # stawki_triangle (landmarks/inflancka_estate.gd)
    (-1933.4, -2251.5, -1931.8, -2249.9),  # stawki_triangle (landmarks/inflancka_estate.gd)
    (-1958.3, -2229.4, -1956.7, -2227.8),  # stawki_triangle (landmarks/inflancka_estate.gd)
    (-2152.0, -2654.5, -2150.3, -2652.9),  # carwash_slominskiego (landmarks/gdanska_small.gd)
    (-1979.7, -2729.4, -1978.1, -2727.8),  # gdanska_huts (landmarks/gdanska_small.gd)
    (-1967.9, -2728.0, -1966.3, -2726.4),  # gdanska_huts (landmarks/gdanska_small.gd)
    (-2091.0, -2687.6, -2089.4, -2685.9),  # gdanska_sheds (landmarks/gdanska_small.gd)
    (-2352.9, -2407.4, -2351.3, -2405.8),  # inflancka_small (landmarks/gdanska_small.gd)
    (-2323.0, -2423.1, -2321.4, -2421.5),  # inflancka_small (landmarks/gdanska_small.gd)
    (-2362.3, -2357.9, -2360.7, -2356.3),  # inflancka_small (landmarks/gdanska_small.gd)
    (-2011.2, -2695.5, -2009.2, -2693.5),  # dworzec_gdanski bar (landmarks/gdanska.gd)
    (-2008.9, -2718.8, -2006.9, -2716.8),  # dworzec_gdanski hall (landmarks/gdanska.gd)
    (-2020.2, -2715.6, -2018.2, -2713.6),  # dworzec_gdanski west wing (landmarks/gdanska.gd)
    (-1992.3, -2720.7, -1990.3, -2718.7),  # dworzec_gdanski east wing (landmarks/gdanska.gd)
    (-2002.5, -2733.0, -2000.5, -2731.0),  # dworzec_gdanski stub (landmarks/gdanska.gd)
    (-2029.3, -2726.9, -2027.3, -2724.9),  # dworzec_gdanski stair (landmarks/gdanska.gd)
    (-2017.9, -2488.2, -2016.3, -2486.6),  # gbc (landmarks/inflancka.gd)
    (-1997.3, -2429.4, -1995.7, -2427.8),  # gbc (landmarks/inflancka.gd)
    (-2081.8, -2384.9, -2080.2, -2383.3),  # gbc (landmarks/inflancka.gd)
    (-2105.5, -2429.2, -2103.9, -2427.6),  # gbc (landmarks/inflancka.gd)
    (-2049.9, -2571.4, -2048.3, -2569.8),  # slominskiego5 (landmarks/inflancka.gd)
    (-2043.7, -2562.9, -2042.1, -2561.3),  # slominskiego5 (landmarks/inflancka.gd)
    (-2089.8, -2549.7, -2088.2, -2548.1),  # slominskiego5 (landmarks/inflancka.gd)
    (-2078.4, -2562.2, -2076.8, -2560.6),  # slominskiego5 (landmarks/inflancka.gd)
    (-2093.3, -2529.6, -2091.7, -2528.0),  # slominskiego5 (landmarks/inflancka.gd)
    (-2111.5, -2537.1, -2109.9, -2535.5),  # slominskiego5 garden deck
    (-2112.1, -2537.7, -2110.5, -2536.1),  # slominskiego5 garage base
    (-2075.8, -2546.1, -2074.2, -2544.5),  # slominskiego5 (landmarks/inflancka.gd)
    (-2155.3, -2538.2, -2153.7, -2536.6),  # slominskiego7 (landmarks/inflancka.gd)
    (-2193.3, -2528.0, -2191.7, -2526.4),  # slominskiego7 (landmarks/inflancka.gd)
    (-2150.5, -2525.8, -2148.9, -2524.2),  # slominskiego7 (landmarks/inflancka.gd)
    (-2189.8, -2515.1, -2188.2, -2513.5),  # slominskiego7 (landmarks/inflancka.gd)
    (-2144.0, -2502.2, -2142.4, -2500.6),  # slominskiego7 (landmarks/inflancka.gd)
    (-2185.4, -2490.0, -2183.8, -2488.4),  # slominskiego7 (landmarks/inflancka.gd)
    (-2174.7, -2537.2, -2173.1, -2535.6),  # slominskiego7 (landmarks/inflancka.gd)
    (-2171.5, -2525.4, -2169.9, -2523.8),  # slominskiego7 (landmarks/inflancka.gd)
    (-2171.7, -2527.2, -2170.1, -2525.6),  # slominskiego7 (landmarks/inflancka.gd)
    (-2348.1, -2364.4, -2346.5, -2362.8),  # inflancka_pools (landmarks/inflancka.gd)
    (-341.0, -1491.0, -338.0, -1488.0),  # Dom Schichta: the U-shaped office outline (landmarks/dom_schichta.gd)
    (-470.0, -932.0, -400.0, -855.0),  # karowa_yard: the convent's work yard outbuildings (landmarks/karowa_yard.gd)
    (-667.5, 1173.3, -665.5, 1175.3),  # piekna_44 (landmarks/mdm_houses.gd)
    (-701.6, 1186.7, -699.6, 1188.7),  # piekna_46 (landmarks/mdm_houses.gd)
    (-712.9, 1158.8, -710.9, 1160.8),  # piekna_46 (landmarks/mdm_houses.gd)
    (-672.3, 1141.7, -670.3, 1143.7),  # willa_struvego (landmarks/mdm_houses.gd)
    (-404.6, 1424.7, -402.6, 1426.7),  # mokotowska_25 (landmarks/mdm_houses.gd)
    (-412.2, 1323.4, -410.2, 1325.4),  # koszykowa_35 (landmarks/mdm_houses.gd)
    (-387.8, 1319.8, -385.8, 1321.8),  # koszykowa_35 (landmarks/mdm_houses.gd)
    (-413.9, 1355.2, -411.9, 1357.2),  # mokotowska_29a (landmarks/mdm_houses.gd)
    (-395.1, 1376.9, -393.1, 1378.9),  # mokotowska_29a (landmarks/mdm_houses.gd)
    (-376.5, 1376.3, -374.5, 1378.3),  # mokotowska_29a (landmarks/mdm_houses.gd)
    (-489.4, 1645.5, -487.4, 1647.5),  # mokotowska_13 (landmarks/zbawiciela_houses.gd)
    (-465.3, 1632.9, -463.3, 1634.9),  # mokotowska_15 (landmarks/zbawiciela_houses.gd)
    (-508.1, 1621.9, -506.1, 1623.9),  # mokotowska_15a (landmarks/zbawiciela_houses.gd)
    (-516.9, 1640.4, -514.9, 1642.4),  # jaworzynska_4 (landmarks/zbawiciela_houses.gd)
    (-330.0, 1499.8, -328.0, 1501.8),  # wyzwolenia_14a (landmarks/zbawiciela_houses.gd)
    (-338.8, 1540.7, -336.8, 1542.7),  # wyzwolenia_16 (landmarks/zbawiciela_houses.gd)
    (29.0, 28.0, 32.0, 31.0),  # smolna_10a (landmarks/okolnik.gd)
    (-151.0, -111.0, -149.0, -109.0),  # szczygla_slab (landmarks/okolnik.gd)
    (-109.0, -40.0, -107.0, -38.0),  # foksal_10 (landmarks/okolnik.gd)
    (-120.0, -70.0, -118.0, -68.0),  # foksal_city (landmarks/okolnik.gd)
    (-151.0, -120.0, -149.0, -118.0),  # okolnik_9 (landmarks/okolnik.gd)
    (-166.0, -161.0, -164.0, -159.0),  # okolnik_9a (landmarks/okolnik.gd)
    (-162.0, -60.0, -160.0, -58.0),  # szczygla_8 (landmarks/okolnik.gd)
    (-178.0, -52.0, -176.0, -50.0),  # kopernika_6 (landmarks/okolnik.gd)
    (-194.0, -155.0, -192.0, -153.0),  # kopernika_8 (landmarks/okolnik.gd)
    (-384.0, 1451.0, -382.0, 1453.0),  # mokotowska_23 (landmarks/mokotowska.gd)
    (-393.0, 1471.0, -391.0, 1473.0),  # mokotowska_21 (landmarks/mokotowska.gd)
    (-412.0, 1496.0, -410.0, 1498.0),  # mokotowska_19 (landmarks/mokotowska.gd)
    (-370.0, 1491.0, -368.0, 1493.0),  # mokotowska_14 (landmarks/mokotowska.gd)
    (-377.0, 1514.0, -375.0, 1516.0),  # mokotowska_12 (landmarks/mokotowska.gd)
    (-84.0, 433.0, -82.0, 435.0),  # ksiazeca_6 (landmarks/krzyzy_houses.gd)
    (-109.0, 436.0, -107.0, 438.0),  # nowy_swiat_2 (landmarks/krzyzy_houses.gd)
    (-91.0, 408.0, -89.0, 410.0),  # nowy_swiat_4 (landmarks/krzyzy_houses.gd)
    # --- mazowiecka_houses ---
    (-729.5, -503.1, -727.5, -501.1),  # traugutta_7_9 (10692)
    (-676.1, -513.3, -674.1, -511.3),  # traugutta_7_9 (10690)
    (-726.8, -498.5, -724.8, -496.5),  # traugutta_7_9 (10693)
    (-678.8, -507.4, -676.8, -505.4),  # traugutta_7_9 (10691)
    (-740.4, -457.4, -738.4, -455.4),  # mazowiecka_14 (10686)
    (-724.8, -462.7, -722.8, -460.7),  # mazowiecka_14 (10685)
    (-742.8, -457.0, -740.8, -455.0),  # mazowiecka_14 (10715)
    (-734.4, -416.4, -732.4, -414.4),  # mazowiecka_12 (10687)
    (-721.0, -424.9, -719.0, -422.9),  # mazowiecka_12 (9566)
    (-771.1, -410.8, -769.1, -408.8),  # mazowiecka_11a (10717)
    (-783.2, -406.9, -781.2, -404.9),  # mazowiecka_11a (10716)
    (-759.2, -420.9, -757.2, -418.9),  # mazowiecka_11a (10726)
    (-756.9, -403.7, -754.9, -401.7),  # mazowiecka_11a (10727)
    (-757.2, -406.3, -755.2, -404.3),  # mazowiecka_11a (10728)
    (-757.8, -410.5, -755.8, -408.5),  # mazowiecka_11a (10729)
    (-758.3, -414.7, -756.3, -412.7),  # mazowiecka_11a (10730)
    (-758.7, -419.1, -756.7, -417.1),  # mazowiecka_11a (10731)
    (-758.0, -411.7, -756.0, -409.7),  # mazowiecka_11a (10785, arcade lintel)
    (-764.2, -383.1, -762.2, -381.1),  # mazowiecka_11 (878)
    (-758.4, -350.9, -756.4, -348.9),  # mazowiecka_9 (872)
    (-754.3, -322.2, -752.3, -320.2),  # mazowiecka_7 (875)
    (-729.9, -364.4, -727.9, -362.4),  # mazowiecka_6_8 (10722)
    (-727.5, -353.2, -725.5, -351.2),  # mazowiecka_6_8 (10721)
    (-720.2, -341.2, -718.2, -339.2),  # mazowiecka_6_8 (10723)
    (-697.9, -346.3, -695.9, -344.3),  # mazowiecka_6_8 (10720)
    (-722.0, -349.3, -720.0, -347.3),  # mazowiecka_6_8 (10689)
    (-722.5, -314.4, -720.5, -312.4),  # mazowiecka_2_4 (10725)
    (-725.9, -307.6, -723.9, -305.6),  # mazowiecka_2_4 (10724)
    (-727.0, -306.7, -725.0, -304.7),  # mazowiecka_2_4 (6787)
    # --- malachowskiego_houses ---
    (-897.79, -482.58, -895.79, -480.58),  # kredytowa_2
    (-923.08, -471.65, -921.08, -469.65),  # kredytowa_4
    (-978.36, -442.17, -976.36, -440.17),  # kredytowa_8
    (-906.85, -530.97, -904.85, -528.97),  # plac_malachowskiego_1 classrooms
    (-900.30, -564.57, -898.30, -562.57),  # plac_malachowskiego_1 gym
    (-943.41, -556.21, -941.41, -554.21),  # krolewska_23
    (-950.89, -469.10, -948.89, -467.10),  # kredytowa_6
    (-968.75, -475.25, -966.75, -473.25),  # kredytowa_6 return
    (-984.21, -489.63, -982.21, -487.63),  # kredytowa_6 yard range
    (-948.50, -501.20, -946.50, -499.20),  # kredytowa_6 annex
    (-964.77, -503.98, -962.77, -501.98),  # kredytowa_6 service
    # --- kredytowa_houses ---
    (-960.7, -407.6, -958.7, -405.6),  # kredytowa_9
    (-921.8, -404.8, -919.8, -402.8),  # kredytowa_7
    (-896.2, -421.8, -894.2, -419.8),  # kredytowa_5
    (-940.3, -328.4, -938.3, -326.4),  # plac_dabrowskiego_2_4
    (-1064.1, -420.5, -1062.1, -418.5),  # plac_dabrowskiego_12
    (-1063.9, -364.4, -1061.9, -362.4),  # plac_dabrowskiego_7
    (-1044.2, -308.4, -1042.2, -306.4),  # plac_dabrowskiego_5
    (-1030.3, -451.7, -1028.3, -449.7),  # plac_dabrowskiego_10
    (-871.1, -371.5, -869.1, -369.5),  # kredytowa_3a
    (-861.1, -329.7, -859.1, -327.7),  # swietokrzyska_18a_wing
    (-835.3, -310.9, -833.3, -308.9),  # swietokrzyska_18a
    (-812.9, -400.5, -810.9, -398.5),  # kredytowa_1a
    # --- prozna_houses ---
    (-1347.0, -276.0, -1345.0, -274.0),  # prozna_14
    (-1313.0, -289.0, -1311.0, -287.0),  # prozna_12
    (-1299.0, -292.0, -1297.0, -290.0),  # prozna_10
    (-1337.0, -236.0, -1335.0, -234.0),  # prozna_9
    (-1288.0, -256.0, -1286.0, -254.0),  # prozna_7
    (-1260.0, -270.0, -1258.0, -268.0),  # prozna_5
    (-1220.0, -280.0, -1218.0, -278.0),  # zielna_41_43
    (-1204.0, -234.0, -1202.0, -232.0),  # zielna_37
    (-1192.0, -216.0, -1190.0, -214.0),  # zielna_37b
    (-1340.0, -215.0, -1338.0, -213.0),  # plac_grzybowski_2
    (-1372.0, -282.0, -1370.0, -280.0),  # plac_grzybowski_6
    (-1378.0, -329.0, -1376.0, -327.0),  # krolewska_47
    (-1332.0, -355.0, -1325.0, -345.0),  # krolewska_45
    (-1237.0, -334.0, -1235.0, -332.0),  # zielna_45
    (-1238.0, -311.0, -1236.0, -309.0),  # zielna_45 shop wing
    # --- twarda_houses ---
    (-1418.4, -57.8, -1416.4, -55.8),  # swietokrzyska_32_34 full outline
    (-1417.5, -58.7, -1415.5, -56.7),  # swietokrzyska_32_34 shop base
    (-1425.8, -55.7, -1423.8, -53.7),  # swietokrzyska_32_34 upper bar
    (-1426.2, -56.9, -1424.2, -54.9),  # swietokrzyska_32_34 shop-base strip
    (-1465.4, -118.9, -1463.4, -116.9),  # twarda_1
    (-1431.1, -140.4, -1429.1, -138.4),  # mapped shell of the west church arcade
    (-1383.3, -159.8, -1381.3, -157.8),  # mapped shell of the east church arcade
    (-1481.7, -79.8, -1479.7, -77.8),  # emilii_plater_36 main range
    (-1473.8, -52.0, -1471.8, -50.0),  # emilii_plater_36 lower end
    (-1335.5, -151.1, -1333.5, -149.1),  # bagno_7 slab
    (-1334.5, -165.5, -1332.5, -163.5),  # bagno_7 north entrance
    (-1337.0, -129.5, -1335.0, -127.5),  # bagno_7 west entrance
    (-1279.7, -165.6, -1277.7, -163.6),  # bagno_5 slab
    (-1279.5, -181.3, -1277.5, -179.3),  # bagno_5 north entrance
    (-1282.4, -145.6, -1280.4, -143.6),  # bagno_5 west entrance
    (-1223.7, -180.0, -1221.7, -178.0),  # bagno_3 slab
    (-1224.4, -197.2, -1222.4, -195.2),  # bagno_3 north entrance
    (-1227.7, -161.2, -1225.7, -159.2),  # bagno_3 west entrance
    (-1433.5, -93.3, -1431.5, -91.3),  # twarda_1_rozdzielnia
    (-1490.1, -181.9, -1488.1, -179.9),  # twarda_2 office
    (-1501.0, -172.8, -1499.0, -170.8),  # twarda_2 canopy
    (-128.0, 686.0, -126.0, 688.0),  # hoza_1 (landmarks/krzyzy_houses.gd)
    (-126.0, 702.0, -124.0, 704.0),  # mokotowska_73 (landmarks/krzyzy_houses.gd)
    (-131.0, 721.0, -129.0, 723.0),  # mokotowska_71 (landmarks/krzyzy_houses.gd)
    (-129.0, 777.0, -127.0, 779.0),  # mokotowska_67 (landmarks/krzyzy_houses.gd)
    (-125.0, 742.0, -123.0, 744.0),  # mokotowska_69 (landmarks/krzyzy_houses.gd)
    (-89.0, 729.0, -87.0, 731.0),  # mokotowska_64 (landmarks/krzyzy_houses.gd)
    (-89.0, 706.0, -87.0, 708.0),  # mokotowska_64 (landmarks/krzyzy_houses.gd)
    (-76.0, 725.0, -74.0, 727.0),  # mokotowska_64 (landmarks/krzyzy_houses.gd)
    (-154.0, 454.0, -152.0, 456.0),  # plac3krzyzy_16 (landmarks/krzyzy_houses.gd)
    (-170.0, 461.0, -168.0, 463.0),  # plac3krzyzy_16 (landmarks/krzyzy_houses.gd)
    (-496.0, -950.0, -486.0, -932.0),  # Karowa 20, unnamed office outline (landmarks/karowa.gd).
    (-420.0, -996.0, -412.0, -982.0),  # Karowa 14/16, unnamed apartments outline.
    (-1460.0, -775.0, -1400.0, -672.0),  # mbpr: the 86 m slab of the Mazowieckie Biuro Planowania Regionalnego (landmarks/muranow.gd)
    (440.0, -821.0, 448.0, -813.0),  # Pawilon 512 (river.gd PAV_AT, 2026-12-18)
    (-330.0, 1515.0, -75.0, 1630.0),  # mdm_wyzwolenia: Osiedle Latawiec along Aleja Wyzwolenia (pass B).
    (-277.0, 225.0, -275.0, 227.0),  # Nowy Świat 15/17, unnamed retail outline.
    (-310.0, 245.0, -308.0, 247.0),  # Al. Jerozolimskie 28, unnamed commercial outline.
    (-253.0, 148.0, -218.0, 189.0),  # Pałac Branickich at Nowy Świat and its unnamed pavilions.
    (35.0, 107.0, 38.0, 110.0),  # Aleje 2 apartment slab.
    (55.0, 105.0, 58.0, 107.0),  # Aleje 2 culture-centre podium.
    (-25.0, 125.0, -22.0, 128.0),  # Grey house, Smolna return.
    (-19.0, 135.0, -17.0, 137.0),  # Grey house, avenue range.
    (-3.0, 119.0, 0.0, 121.0),  # White house, Smolna returns.
    (2.0, 128.0, 5.0, 130.0),  # White house, avenue range.
    (-56.0, 145.0, -54.0, 147.0),  # SOWA and Aleje 6 share this commercial outline.
    (-78.0, 161.0, -77.0, 162.0),  # SOWA west annex.
    (77.0, 689.0, 243.0, 900.0),  # Frascati, Wiejska and Nullo rings (landmarks/frascati.gd)
    (253.0, 538.0, 270.0, 567.0),  # Willa Pniewskiego
    (1696.0, -2142.0, 1709.0, -2132.0),  # Jamnik, Kijowska 11
    # Row 230: the vertex means of the unnamed outlines used by row230.gd.
    (524.0, -2663.0, 526.0, -2661.0),      # Ratuszowa 11
    (-2462.0, 1169.0, -2460.0, 1171.0),   # Grójecka 1/3
    (-2475.0, 1216.0, -2473.0, 1219.0),   # Grójecka 5
    (-3069.0, -207.0, -3066.0, -204.0),   # Solidarności 171
    (-2522.0, 1312.0, -2520.0, 1315.0),   # Grójecka 17
    (-2516.0, 1320.0, -2513.0, 1323.0),   # Grójecka 17 rear annex
    (-446.0, 509.0, -444.0, 512.0),       # Krucza 38/42
    (-1318.0, 1102.0, -1282.0, 1153.0),  # Row 231 M6: three ministry ranges and the annex roof.
    (-869.0, -229.0, -865.0, -225.0),     # Row 231 M8: Świętokrzyska 18.
    (-2848.0, 503.0, -2844.0, 506.0),     # Row 231 M9: former Prosta 69 main slab.
    (-2793.0, 511.0, -2789.0, 514.0),     # Row 231 M9: its east service return.
    (-2350.0, -2061.0, -2345.0, -2056.0),  # Row 231 M10: Stawki 10.
    (-2285.0, -2049.0, -2280.0, -2044.0),  # Row 231 M10: Stawki 5/7.
    (510, -1910, 605, -1838),      # m11: Praga-Północ district offices
    (806.0, -2402.0, 811.0, -2398.0),  # targowa74: Targowa 74, the former railway directorate (praga2.gd)
    # The houses round St Florian's cathedral (landmarks/florianska.gd FK_SITES), boxes round their centroids
    (651.2, -2010.3, 654.2, -2007.3),   # florianska_6
    (550.5, -2015.4, 553.5, -2012.4),   # florianska_8
    (511.9, -2024.7, 514.9, -2021.7),   # florianska_10
    (486.6, -2030.0, 489.6, -2027.0),   # florianska_10
    (575.8, -1967.8, 578.8, -1964.8),   # florianska_3a
    (701.9, -1989.9, 704.9, -1986.9),   # florianska_2a
    (687.6, -2011.1, 690.6, -2008.1),   # florianska_2a
    (674.1, -1993.3, 677.1, -1990.3),   # florianska_2a
    (447.3, -2050.7, 450.3, -2047.7),   # weteranow_1
    (450.0, -2036.1, 453.0, -2033.1),   # weteranow_1
    (476.0, -2057.4, 479.0, -2054.4),   # weteranow_tyl
    (493.1, -2047.5, 496.1, -2044.5),   # weteranow_tyl
    (511.0, -2046.5, 514.0, -2043.5),   # weteranow_tyl
    (484.5, -2070.0, 487.5, -2067.0),   # weteranow_tyl
    (834.4, -2000.5, 837.4, -1997.5),   # klopotowskiego_36
    (861.6, -2009.0, 864.6, -2006.0),   # klopotowskiego_36, the corner house (it starts at the first one's point)
    (841.4, -1980.7, 844.4, -1977.7),   # klopotowskiego_36
    (815.0, -1986.4, 818.0, -1983.4),   # klopotowskiego_36
    (734.1, -2063.7, 737.1, -2060.7),   # klopotowskiego_school
    (713.1, -2052.1, 716.1, -2049.1),   # klopotowskiego_school
    (722.5, -2037.9, 725.5, -2034.9),   # klopotowskiego_school
    (716.4, -2033.8, 719.4, -2030.8),   # klopotowskiego_school
    (710.2, -2036.6, 713.2, -2033.6),   # klopotowskiego_school
    (701.5, -2063.7, 704.5, -2060.7),   # klopotowskiego_school
    (797.3, -2018.1, 800.3, -2015.1),   # klopotowskiego_manor
    (790.1, -2034.3, 793.1, -2031.3),   # klopotowskiego_manor
    (782.0, -2026.8, 785.0, -2023.8),   # klopotowskiego_manor
    (779.5, -2032.6, 782.5, -2029.6),   # klopotowskiego_manor
    (806.9, -2036.1, 809.9, -2033.1),   # hotel_hit
    (241.6, -1901.7, 244.6, -1898.7),   # sor_praski
    (593.0, -2323.0, 597.0, -2318.0),  # cyryla_metodego_4: the housing block behind the parish house (praga3.gd)
    (-149.0, -920.0, 27.0, -805.0),    # dobra55: UW Faculty of Modern Languages, Dobra 55 (dobra55.gd)
    (-1493.0, 1550.0, -1402.0, 1637.0),  # nowowiejska: XIV LO Staszic & Internat, Nowowiejska 37A (nowowiejska.gd)
    (2010.0, -2502.0, 2190.0, -2364.0),  # kaw: Zajezdnia Tramwajowa Praga, Kaweczynska 16A (kaw.gd)
    (375.0, -774.0, 442.0, -712.0),    # pwt: Pracownia Przewrotu Kopernikańskiego, Wybrzeże Kościuszkowskie 18 (pwt.gd)
    (-2610, -2025, -2505, -1945),   # m12: printing school
    (252, -631, 281, -581),        # m13: Dobra apartments and Zajęcza office
    (-2923, -521, -2915, -513),    # m14: Leszno 12; Leszno 14 has its own outline
    (-1355, 1446, -1348, 1454),    # m15: Niepodległości 235/237
    (591.0, -2614.0, 595.0, -2610.0),      # Row 233: Targowa 86 school
    (-2374.0, 1425.0, -2370.0, 1429.0),   # Raszyńska 22 school
    (-1602.0, -2690.0, -1598.0, -2686.0), # Słomińskiego 1
    (1482.0, -2485.0, 1486.0, -2481.0),   # Nieporęcka, north office
    (1530.0, -2381.0, 1534.0, -2377.0),   # Nieporęcka, south office
    (-486.0, 648.0, -482.0, 652.0),       # Ministry's Krucza wing
    (-2935, -22, -2926, 9),       # M21: Towarowa retail halls.
    (-180, -1272, -120, -1184),   # M22: hospital wards and service wings on Karowa.
    (441, -159, 459, -130),       # M23: Solec hospital and its centre wing.
    (-583, 637, -482, 693),       # M24: four ranges of the ministry on Żurawia and Wspólna.
    (1235, -1811, 1334, -1778),   # M25: Kijowska and the Targowa return.
    # Row 235: the centres of the four selected unnamed replacement outlines.
    (-2751.0, -1965.0, -2748.0, -1962.0),  # M26, school and workshops.
    (-3113.0, -1544.0, -3110.0, -1541.0),  # M28, Okopowa 55.
    (-915.0, -264.0, -912.0, -261.0),     # M29, Jasna 24.
    (-287.0, 1035.0, -284.0, 1038.0),     # M30, southern Krucza 6/14.
    (-2068, -1926, -2064, -1922),  # Row 236: Dubois 5A.
    (-2275, -37, -2271, -33),      # Żelazna 61, the low wing only.
    (-379, 528, -375, 532),        # Żurawia 6/12, long frontage.
    (-329, 504, -325, 508),        # Żurawia 6/12, shorter east wing.
    (-2997, 155, -2992, 160),      # Grzybowska 81.
    (1794, -1453, 1798, -1449),    # Jana Zamoyskiego, factory street range.
    (1480.0, -135.0, 1484.0, -131.0),  # M36, riverside retail bar
    (2036.0, -1516.0, 2040.0, -1512.0),  # M37, Grochowska school
    (200.0, -868.0, 207.0, -863.0),  # Wybrzeże blocks A (Skwer Cubryny front)
    (152.0, -829.0, 159.0, -823.0),  # Wybrzeże blocks B (rear courtyard block)
    (190.7, -742.9, 196.7, -736.9),  # wk_back A new slab beside the power station (ring 6905)
    (102.8, -828.6, 108.8, -822.6),  # wk_back B sand west wing (ring 2302)
    (33.2, -844.8, 39.2, -838.8),  # wk_back C Lipowa white house (ring 2282)
    (44.6, -815.0, 50.6, -809.0),  # wk_back D Lipowa grey house (ring 2280)
    (76.0, -782.4, 82.0, -776.4),  # wk_back E red-roofed house 1 (ring 2289)
    (87.2, -756.6, 93.2, -750.6),  # wk_back E red-roofed house 2 (ring 2298)
    (-2140.0, 315.0, -2136.0, 320.0),  # M38, Pańska 73
    (-2212.0, 350.0, -2208.0, 354.0),  # M39, main office
    (-2254.0, 351.0, -2250.0, 355.0),  # M39, low west connector
    (-2275.0, 364.0, -2272.0, 368.0),  # M39, west office range
    (-2164.0, 326.0, -2160.0, 330.0),  # M39, east annex
    (-1081.0, 1581.0, -1077.0, 1585.0),  # M40, Nowowiejska hospital wings
    (-54.0, -2.0, -49.0, 3.0),  # Row 219: the unnamed Dom Dziennikarza veranda.
    (-2412.0, 375.0, -2307.0, 455.0),  # The Form, Pańska 97 (wola.gd)
    (-1544.0, -622.0, -1527.0, -583.0),   # Row 214: Lubomirski Palace's unnamed body and arcade parts.
    (-764.0, -550.0, -713.0, -538.0),     # Row 214: four unnamed Krasiński tenement parts.
    (-1469.0, -621.0, -1466.0, -618.0),   # Row 213: Kościuszko's mapped monument shell.
    # Row 210: unnamed outlines for the glass vault office, Helvetia, ZUS and the Różycki wings.
    (-1043.0, -1162.0, -1039.0, -1158.0),  # Unnamed theatre-square office with the glass vault.
    (-239.0, -470.0, -235.0, -466.0),       # Helvetia's unnamed office outline.
    (-889.0, -1327.0, -846.0, -1298.0),    # Five office outlines at Senatorska 6/8.
    (691.0, -1894.0, 695.0, -1890.0),      # The tenement's east court wing.
    (678.0, -1871.0, 682.0, -1867.0),      # The low end of the tenement's west wing.
    (1590.0, 1192.0, 1689.0, 1305.0),       # WTS DESKA hall, squash club, annexe and parking shed
    (1458.0, 906.0, 1506.0, 945.0),         # Przystań Warszafka's two beach-club pavilions
    (1389, 663, 1419, 701),      # port_majami
    (1383, 738, 1480, 902),      # port_halls and port_wtw
    (1302, 743, 1326, 783),      # port_boatyard
    (-1841.0, -1094.0, -1837.0, -1089.0),  # Opera: west slab
    (-1797.0, -1140.0, -1792.0, -1136.0),  # Opera: palace range
    (-1771.0, -1080.0, -1766.0, -1076.0),  # Opera: east slab
    (-1600.0, -88.0, -1520.0, -9.0),      # Igrek's slab, stairs and low court wings
    (-1444.0, -331.0, -1429.0, -293.0),   # Brenkin's two adjoining ranges
    (-1982.0, -826.0, -1978.0, -822.0),   # Trachtenberg's courtyard outline
    (-1094.0, 758.0, -1086.0, 765.0),       # Dom Katolicki Roma: unnamed rear stage and dressing wing
    (-253.0, -1350.0, -250.0, -1347.0),     # Bednarska 2/4: the unnamed hall in the bathhouse's LoD2 run
    (-725.0, -1668.0, -641.0, -1580.0),  # Plac Zamkowy north: individual unnamed building outlines in SKINS
    (-1660.0, 811.0, -1647.0, 823.0),       # Aleje Jerozolimskie 89 (Kemal): the long unnamed slab
    # The Koszykowa library's parts beyond SITE_PAD: Plomba and the two stack-wing outlines.
    (-400.0, 1282.0, -397.0, 1286.0),
    (-394.5, 1251.0, -391.5, 1254.5),
    (-398.0, 1228.0, -394.5, 1231.0),
    (-1592.0, 784.0, -1587.0, 788.0),      # No. 85: attached rear addition
    (-1627.0, 777.0, -1623.0, 781.0),      # No. 87: main office
    (-1695.0, 785.0, -1691.0, 790.0),      # No. 91: ribbed avenue house
    (-1683.0, 824.0, -1679.0, 828.0),      # No. 91: attached rear range
    (-798.0, -142.0, -787.0, -132.0),       # TVP's attached Moniuszki return, in the same LoD2 run
    (-2320.0, 1144.0, -1620.0, 1660.0),  # Filtry precinct (ujazdow.gd FT_BOUNDARY filters by the wall)
    (-2624.0, -380.0, -2621.0, -377.0),    # Ogrodowa 51A court's unnamed outline (wola.gd SAD_51A_AT)
    (-383.0, -931.0, -378.0, -925.0),    # Karowa 31A, the unnamed wing attached to Polskie Towarzystwo Higieniczne
    (443.0, -2546.0, 449.0, -2539.0),  # Ratuszowa 10
    (505.0, -2584.0, 514.0, -2554.0),  # Ratuszowa 12 and the north bar of no. 14
    (526.0, -2594.0, 532.0, -2587.0),  # Ratuszowa 14, pavilion return
    (574.0, -2514.0, 580.0, -2508.0),  # Targowa 83, the wave house
    (599.0, -2450.0, 624.0, -2413.0),  # Targowa 81, its rear podium and garage roofs
    (641.0, -2226.0, 704.0, -2128.0),  # Jagiellońska 38: the school and courtyard range
    (581.0, -2127.0, 641.0, -2069.0),  # Jagiellońska west frontage, Solidarności to no. 23
    (656.0, -2119.0, 706.0, -2059.0),  # Jagiellońska 30–36 and court wings
    (551.0, -2288.0, 557.0, -2282.0),  # Jagiellońska 40: the rectory
    (1635.0, -964.0, 1707.0, -877.0),  # padel_blonia: padel hall, south clubhouse and NW kiosk on the Błonia
    (405.0, -2482.0, 511.0, -2318.0),  # Jagiellońska 42–46, including 44A and 44B
    (918.0, -2213.0, 964.0, -2175.0),  # Białostocka 4, 6 and 8
    (1006.0, -2244.0, 1049.0, -2209.0),  # Białostocka 10/18: school, sports hall and link
    (778.0, -2775.0, 906.0, -2690.0),  # stalowa_north
    (816.0, -2710.0, 872.0, -2662.0),  # stalowa_south_west
    (863.0, -2770.0, 990.0, -2690.0),  # stalowa_south_east
    (799.0, -2776.0, 846.0, -2705.0),  # listopada_east
    (1010.0, -2776.0, 1055.0, -2716.0),  # konopacka_west
    (1074.0, -2747.0, 1123.0, -2693.0),  # konopacka_east
    (687.0, -2508.0, 793.0, -2401.0),  # wilenska_north_targowa
    (753.0, -2556.0, 864.0, -2456.0),  # wilenska_north_inzynierska
    (886.0, -2623.0, 974.0, -2538.0),  # wilenska_north_zaokopowa
    (965.0, -2729.0, 1090.0, -2593.0),  # wilenska_north_konopacka
    (1083.0, -2775.0, 1177.0, -2691.0),  # wilenska_north_srodkowa
    (878.0, -2555.0, 1018.0, -2464.0),  # wilenska_south_west
    (1040.0, -2717.0, 1209.0, -2547.0),  # wilenska_south_east
    (749.0, -2619.0, 884.0, -2505.0),  # inzynierska_west_wilenska
    (725.0, -2662.0, 796.0, -2587.0),  # inzynierska_west_listopada
    (846.0, -2652.0, 929.0, -2552.0),  # inzynierska_east_wilenska
    (776.0, -2691.0, 871.0, -2582.0),  # inzynierska_east_listopada
    (-930.0, 30.0, -870.0, 90.0),         # the Eastern Wall's middle tower and its parts (centre.gd TOWER_WHITE_AT)
    (-1015.0, -165.0, -950.0, -95.0),     # the Eastern Wall's north tower and its parts
    (-850.0, 225.0, -790.0, 285.0),       # Chmielna 35 and its parts (tower75)
    (1376.0, -793.0, 1380.0, -789.0),    # Narodowe Centrum Sportu's attached service wing
    (-1260.0, -234.0, -1210.0, -213.0),  # Atelier Residence and its attached east core
    (-3044.0, -1538.0, -2975.0, -1495.0),   # Klif's unnamed office tower and parking deck
    (943.0, -2145.0, 1061.0, -2079.0),   # Ząbkowska odd numbers 3–9
    (1057.0, -2200.0, 1120.0, -2132.0),  # Ząbkowska odd numbers 11–13
    (1002.0, -2071.0, 1044.0, -2028.0),  # Ząbkowska even numbers 4–6
    (1080.0, -2130.0, 1160.0, -2050.0),  # Ząbkowska 12, 14 and Brzeska 29/31
    (821.0, -2216.0, 956.0, -2068.0),    # Targowa 62–70 and the small part kept in no. 62's court
    (1202.0, -2245.0, 1243.0, -2224.0),  # Ząbkowska 23/25 and the 17/19 court
    (1195.0, -2146.0, 1199.0, -2143.0),  # Ząbkowska 18 at Brzeska
    (1265.0, -2163.0, 1268.0, -2159.0),  # Ząbkowska 22/24/26
    (1293.0, -2208.0, 1336.0, -2184.0),  # Ząbkowska 28 and 30, Markowska 13
    (1178.0, -2059.0, 1265.0, -1948.0),  # Brzeska 23 through 15/17
    (1265.0, -1948.0, 1385.0, -1830.0),  # Brzeska 13 through Kijowska 3
    (1198.0, -2121.0, 1341.0, -2016.0),  # Brzeska 20 through the former railway hospital
    (1315.0, -1997.0, 1432.0, -1882.0),  # Brzeska 10 through Kijowska 5
    (1776.0, -2407.0, 1867.0, -2346.0),  # Kawęczyńska 4 and the south infill
    (1809.0, -2490.0, 1948.0, -2416.0),  # Kawęczyńska 7–17, north front
    (1918.0, -2450.0, 1953.0, -2406.0),  # Former school at Kawęczyńska 12
    (1978.0, -2497.0, 2049.0, -2377.0),  # Kawęczyńska 16–18, depot gate and hall gable
    (2052.0, -2535.0, 2148.0, -2466.0),  # Kawęczyńska east, south front
    (2008.0, -2560.0, 2060.0, -2519.0),  # Music school at Kawęczyńska 23/25
    (2152.0, -2629.0, 2182.0, -2575.0),  # Kawęczyńska east, north front
    (1746.0, -2436.0, 1810.0, -2379.0),  # Radzymińska 2–4 corner
    (1799.0, -2508.0, 1859.0, -2440.0),  # Radzymińska infill south of Folwarczna
    (1858.0, -2642.0, 1929.0, -2578.0),  # Radzymińska, Wołomińska infill
    (1877.0, -2719.0, 1968.0, -2633.0),  # Radzymińska east-side houses
    (1853.0, -2755.0, 1907.0, -2669.0),  # Radzymińska west-side tenements
    (370.0, -1745.0, 690.0, -1575.0),     # Port Praski's tenement blocks (praga.gd PP_BLOCKS)
    (-26.0, -2272.0, 7.0, -2245.0),      # Ratuszowa zoo gate's two unnamed ticket pavilions
    (495.0, -1510.0, 632.0, -1403.0),     # and its basin's tower, pump houses and sheds (PP_BASIN)
    (-1250.0, -2490.0, -1047.0, -2355.0),   # PWPW's unnamed ranges and reception (old_town.gd _find_pwpw)
    (-1300.0, -1630.0, -1160.0, -1505.0),   # the houses down Długa and Miodowa by plac Krasińskich (unnamed; plac_krasinskich.gd)
    (-1240.0, -1850.0, -1168.0, -1682.0),   # and Długa 22 and Świętojerska 9 behind it
    (-1345.0, -1812.0, -1200.0, -1690.0),   # Sąd Najwyższy: its wings, columns and beams (unnamed in OSM; sad_najwyzszy.gd)
    (-1026.0, -991.0, -1022.0, -987.0),    # Wierzbowa city hall
    (-1101.0, -974.0, -1095.0, -968.0),    # Niecała 6
    (-1066.0, -1003.0, -1060.0, -997.0),   # detached municipal office
    (-998.0, -914.0, -991.0, -882.0),      # Fredry 6/8 and the low courtyard range
    (-1400.0, -1785.0, -1335.0, -1728.0),   # and the IPN wing with the bridge over the street
    (-270.0, -1510.0, -20.0, -1260.0),      # the boulevards' bar pavilions (landmarks.gd BULWAR_PAW_BOX)
    (1015.0, -1845.0, 1152.0, -1714.0),     # Pasaż Targowa 33A's podium and the flats it keeps (unnamed in OSM; praga.gd TG_PODIUM_AT)
    (300.0, 995.0, 335.0, 1025.0),          # Stary Dom Poselski's east drum (unnamed in OSM; ujazdow.gd _find_stary_dom_poselski reads it by height)
    (-1580.0, -869.0, -1574.0, -863.0),    # Central Office of Measures (urzad_miar: unnamed office outline)
    (-1448.0, -1082.0, -1348.0, -956.0),    # Plac Bankowy 4 east block (bankowy_east: unnamed slab, stair towers, south wing)
    (-1456.0, -846.0, -1397.0, -773.0),  # Marszałkowska 115 bank (old_town.gd, unnamed outline 386)
    (25.0, -1110.0, 65.0, -1065.0),         # and their containers and kiosks (BULWAR_BAR_BOXES)
    (195.0, -1068.0, 245.0, -1025.0),
    (670.0, -575.0, 712.0, -525.0),
    (1250.0, -820.0, 1700.0, -370.0),       # Stadion Narodowy's masts (Rect2(1250, -820, 450, 450))
    (-1030.0, -1795.0, -1012.0, -1780.0),   # the Archiwum's Kilińskiego wing (old_town.gd AG_KIL_BOX, 2026-11-29)
    (-1520.0, 472.5, -1320.0, 672.5),       # Warszawa Centralna (CENTRALNA ± its 146 x 92 m zone)
    (910.0, -165.0, 950.0, -105.0),         # Most Poniatowskiego's towers (the fallback search)
    (1398.0, -332.0, 1443.0, -267.0),
    (1085.0, 1470.0, 1120.0, 1515.0),       # Stadion Leguminy's bowl (landmarks.gd LEGIA_AT, the 27 m outline: its vertices average near 1100, 1492)
    (-7.0, 235.0, 13.0, 255.0),             # Muzeum Narodowe (its outline's centre, by landmarks.gd MUZEUM)
    (-819.0, -446.0, -767.0, -429.0),      # Muzeum Etnograficzne (two unnamed ranges and the two court infills)
    (-730.0, 1060.0, -350.0, 1620.0),       # MDM (Piękna and Koszykowa wings, Plac Konstytucji to Plac Zbawiciela)
    (-2690.0, 170.0, -2655.0, 215.0),       # Warsaw Spire's east wing (landmarks.gd TOWERS spire "with")
    (-2765.0, 135.0, -2735.0, 170.0),       # and its north-west wing
    (-2748.0, -2282.0, -2657.0, -2167.0),   # Babka Tower's 34 m office block (landmarks.gd TOWERS babka "with")
    (-2700.0, 560.0, -2655.0, 650.0),       # The Warsaw HUB's towers (landmarks.gd TOWERS "at")
    (-2723.0, 487.0, -2689.0, 538.0),       # and its round-ended hotel tower (TOWERS crowne "at")
    (-3085.0, 690.0, -2745.0, 915.0),       # Wola's 19. Dzielnica estate (wola.gd D19_ESTATE's box)
    # wola_d19_east: the three houses west of the lawn, and H03 in the north-east ring.
    (-2879.0, 690.0, -2768.5, 881.0),
    (-2797.0, 647.0, -2722.0, 707.0),
    (-2992.0, 892.0, -2935.0, 926.0),       # kolejowa43: Kolejowa 43, southern wing of 19. Dzielnica (wola.gd)
    (-2884.0, 526.0, -2738.0, 656.0),       # and Asbud's Towarowa Towers quarter (ASBUD_ZONE's box)
    (-2795.0, 805.0, -2465.0, 1000.0),  # Stacja Muzeum, its sidings and Nocny Targ
    (-3112.0, 928.0, -2928.0, 1046.0),  # Kolejowa 8/10, the pinball museum, the teal club
    (-260.0, 325.0, -240.0, 345.0),         # the BGK building, Al. Jerozolimskie 7 (unnamed in OSM; landmarks.gd BGK_AT)
    (-290.0, 356.0, -288.0, 358.0),         # BGK's stray roof part by Bracka (srodmiescie.gd BGK_STRAY_PARTS)
    (-313.0, 363.0, -311.0, 365.0),         # the other one
    (-1053.0, 795.0, -995.0, 852.0),        # Ufficio Primo, Wspólna 62 (unnamed in OSM; srodmiescie.gd UP_AT, _find_ufficio_primo)
    (-997, 782, -927, 796),                # Wspólna street set: the glass pavilion by Ufficio Primo.
    (-1115, 855, -966, 925),               # Wspólna west: the square frontage and courtyard wings.
    (-981, 828, -873, 925),                # Wspólna and Poznańska, including the red-roof court.
    (-882, 804, -744, 903),                # The wings between Wspólna and Hoża, behind the office.
    (-887, 711, -775, 803),                # Żurawia and the north side of Wspólna.
    (-1066, 930, -925, 977),               # The Hoża mansard row.
    (-775, 899, -700, 919),                # Hoża east and the Marszałkowska slab.
    (-165.0, 55.0, -155.0, 65.0),           # Foksal 13 (unnamed in OSM; landmarks.gd _find_foksal, its address point)
    (-193.0, 46.0, -183.0, 56.0),           # and Foksal 15
    (70.0, 20.0, 100.0, 45.0),              # Młotek, Smolna 8 (landmarks.gd ML_AT)
    (-820.0, -1185.0, -790.0, -1160.0),     # Kozia 9 (unnamed in OSM; landmarks.gd KZ_AT)
    (-853.0, -1155.0, -699.0, -1030.0),     # Moliera, Trębacka and Kozia houses (moliera.gd)
    (-729.0, -1030.0, -706.0, -981.0),      # Trębacka 3 office across the road
    (546.0, -460.0, 602.0, -366.0),         # Teatr Ateneum (unnamed in OSM; powisle2.gd ATE_AT)
    (94.0, -903.0, 127.0, -876.0),          # Lipowa 1A (unnamed in OSM; powisle2.gd L1A_AT)
    (-2412.0, 375.0, -2307.0, 455.0),       # The Form, Pańska 97 (wola.gd _find_the_form)
    (-815.0, -115.0, -770.0, -78.0),        # the blue glass office north of Hotel Warszawa (unnamed in OSM; landmarks.gd TOWERS powstancow_blue)
    (-690.0, 525.0, -628.0, 635.0),         # Cyfrowy Parking Novotel, Nowogrodzka 27 (landmarks.gd CP_AT)
    (-475.0, -960.0, -450.0, -940.0),       # Karowa 18a (unnamed in OSM; landmarks.gd KR_AT)
    (-137.0, 126.0, -135.0, 128.0),         # Smolna 36
    (-113.0, 119.0, -111.0, 121.0),         # Smolna 34
    (-90.0, 108.0, -88.0, 110.0),           # Smolna 32
    (-101.0, 85.0, -99.0, 87.0),            # Smolna 30, north hall
    (-120.0, 83.0, -118.0, 85.0),           # Smolna 30, low connecting range
    (-13.0, 33.0, -11.0, 35.0),           # Smolna 20, Kopernika frontage
    (-6.0, 51.0, -3.0, 54.0),             # Smolna 18, Kopernika frontage
    (-0.5, 69.0, 1.0, 71.0),               # Smolna 16
    (9.0, 82.0, 11.0, 84.0),               # Smolna 14, former Chopin skin
    (34.0, 78.0, 37.0, 81.0),              # Smolna 12
    (20.0, 56.0, 23.0, 58.0),              # Smolna 12, court links
    (15.0, 26.0, 17.0, 28.0),              # Smolna 12, rear service room
    (41.0, 71.0, 44.0, 73.0),              # Smolna 10
    (53.0, 73.0, 56.0, 76.0),              # Smolna 10, low wing
    (-175.0, 125.0, -145.0, 150.0),         # Smolna 38 (building=office, no name; landmarks.gd S38_AT)
    (-128.0, 169.0, -124.0, 173.0),         # Smolna 23 (OSM apartment outline by the Aleje stop)
    (-1062.0, -918.0, -1015.0, -868.0),     # Niecała 7, Rezydencja Opera (unnamed in OSM; landmarks/niecala.gd N7_AT)
    (-1068.0, -927.0, -1067.0, -925.0),     # Niecała 8, north tower of niecala_wieza
    (-1080.0, -918.0, -1078.0, -916.0),     # Niecała 10, middle house of niecala_wieza
    (-1086.0, -904.0, -1084.0, -902.0),     # Niecała 12, south tower of niecala_wieza
    (-1164.0, -1170.0, -1162.0, -1168.0),   # canaletta_sw, tower block on Senatorska
    (-1098.0, -1148.0, -1096.0, -1146.0),   # canaletta_se
    (-1092.0, -1205.0, -1090.0, -1203.0),   # canaletta_n
    (-1108.0, -1114.0, -1106.0, -1112.0),   # senatorska_corner, the white corner house
    (-1143.0, -1147.0, -1141.0, -1145.0),   # canaletta_pavilion
    (-857.0, -1182.0, -855.0, -1180.0),     # moliera8: slab only, clear of the Senatorska neighbour
    (-1071.0, -861.0, -1068.0, -858.0),     # Niecała 9 (niecala_park)
    (-1141.0, -899.0, -1139.0, -897.0),     # niecala_szkola: L-shaped main building
    (-1158.0, -923.0, -1155.0, -921.0),     # niecala_szkola: pavilion
    (-3105.0, -2455.0, -2920.0, -2335.0),   # map north: the Forest tower's office block (unnamed in OSM; docs/DEMO.md 2.2)
    (440.0, -580.0, 465.0, -555.0),         # Flisac, Tamka 2: the 14 m wings and the 7.6 m garden block in the elbow (unnamed in OSM; landmarks.gd FLISAC_AT, FLISAC_PODIUM_AT)
    (-445.0, 1605.0, -395.0, 1680.0),       # Kościół Najświętszego Zbawiciela (landmarks.gd ZB_NAVE_AT, ZB_TOWER_AT)
    (-2335.0, 125.0, -2165.0, 235.0),       # Norblin: Plater, Galwan and the old works (landmarks/norblin.gd NB_OUTLINES)
    (-2254.0, 232.0, -2234.0, 252.0),       # and its glazed hall on Prosta ("Verit")
    (-2316.0, 234.0, -2278.0, 270.0),       # and its food hall (unnamed in OSM)
    (-2410.0, 160.0, -2345.0, 265.0),       # Prosta 28's tower, annex and wings (unnamed in OSM; landmarks.gd P28_BOX)
    (430.0, -580.0, 470.0, -540.0),         # Wybrzeże Kościuszkowskie 41, the power company's L-block (unnamed in OSM; landmarks.gd _find_eon41)
    (385.0, -660.0, 435.0, -590.0),         # Flisac's two parts and Wybrzeże Kościuszkowskie 43 (unnamed in OSM; landmarks.gd _find_flisac, _find_wk43)
    (470.0, -515.0, 520.0, -455.0),         # the Academy of Fine Arts' school and new wing (unnamed in OSM; landmarks.gd _find_asp37)
    # behind the Eastern Wall (landmarks.gd _find_behind): the 75 m tower and the four 1960s
    # slabs, unnamed in OSM, found by the outline under TOWER75_AT and SLAB_AT (their bboxes)
    (-837.0, 245.0, -804.0, 270.0),
    (-875.0, 66.0, -851.0, 108.0),
    (-874.0, 149.0, -841.0, 215.0),
    (-826.0, 185.0, -800.0, 229.0),
    (-793.0, 287.0, -764.0, 333.0),
    # Pasaż Wiecha's pavilions (landmarks.gd _find_wiecha, 2026-11-02): the four outlines whose
    # vertex average is WIECHA_AT (their bboxes)
    (-879.0, 144.0, -840.0, 219.0),
    (-835.0, 215.0, -818.0, 236.0),
    (-854.0, 167.0, -805.0, 197.0),
    (-823.0, 291.0, -777.0, 344.0),
    # Osiedle Za Żelazną Bramą (landmarks.gd _find_zelazna): eleven unnamed blocks, bboxes of
    # the outlines under ZELAZNA_AT
    (-2099.0, 285.0, -2070.0, 326.0),
    (-2046.0, 267.0, -2017.0, 307.0),
    (-1993.0, 249.0, -1964.0, 288.0),
    (-1940.0, 230.0, -1909.0, 270.0),
    (-2062.0, 320.0, -2031.0, 361.0),
    (-2032.0, 297.0, -1962.0, 352.0),
    (-1872.0, 300.0, -1851.0, 334.0),
    (-1873.0, 244.0, -1852.0, 278.0),
    (-1858.0, 202.0, -1837.0, 236.0),
    (-1889.0, 361.0, -1864.0, 409.0),
    (-1858.0, 350.0, -1832.0, 395.0),
    # Apartamenty Murano, site pokorna2 (muranow.gd MURANO_BOX): its seven parts, unnamed in OSM
    (-2285.0, -2298.0, -2105.0, -2152.0),
    # I Oddział PKO (landmarks.gd _find_pko_branch, 2026-11-09): the branch's ~26 parts, replaced by one block
    (-1000.0, -70.0, -890.0, 30.0),
    # The Dekalog estate and the Inflancka pools (landmarks.gd DE_AT, IP_*): the six slabs, the dome and the decks
    (-2720.0, -2370.0, -2200.0, -2110.0),
    (-2390.0, -2450.0, -2200.0, -2340.0),
    # Nowogrodzka 31 (landmarks.gd _find_nowogrodzka31, 2026-11-07): the office block's two outlines under
    # N31_AT and N31_AT2 (OSM buildings 445 and 444)
    (-742.0, 555.0, -687.0, 605.0),
    (-718.0, 605.0, -676.0, 643.0),
    # Marszałkowska 99 (landmarks.gd _find_marszalkowska99): OSM building 5505 under M99_AT
    (-756.0, 566.0, -726.0, 650.0),
    # Kino Muranów (landmarks.gd _find_kino_muranow): podium (2018), north/south blocks (2014, 2904),
    # and both corner pavilions (north 10102 unnamed at -1704,-1273; south 7281 named at -1631,-1137)
    (-1725.0, -1290.0, -1620.0, -1125.0),
    # The 14 unnamed Jana Pawła II retail partitions and the Nowolipie 17B slab.
    (-2119.0, -1033.0, -2074.0, -966.0),
    (-2043.0, -945.0, -2037.0, -939.0),  # Femina crossing, the north-east house
    (-2151.0, -882.0, -2145.0, -876.0),  # Femina crossing, the north-west house
    (-2103.0, -816.0, -2097.0, -810.0),  # Femina crossing, the south-west house
    (-2024.0, -887.0, -1987.0, -837.0),  # Femina corner, the east wing and cinema
    (-2217.0, -1047.0, -2214.0, -1043.0),  # Pasaż Muranów: unnamed south retail outline
    (-2174.0, -1405.0, -2169.0, -1401.0),  # SP 210: unnamed covered link beside the named school and gym
    (-450.0, 1580.0, -385.0, 1670.0),       # Kościół Zbawiciela's nave and towers (landmarks.gd ZB_*; MDM's box ends at z 1620)
    (-490.0, 1525.0, -350.0, 1615.0),       # Plac Zbawiciela's colonnades (landmarks.gd _find_zbawiciela_plac: the 7.6 m roof parts)
    # the church kit (landmarks.gd CHURCHES): the outline under each church's `at` point
    (-853, -1629, -749, -1525),   # church_sw_marcin
    (-1019, -1461, -938, -1380),   # church_kapucyni
    (-676, -1276, -610, -1210),   # church_niepokalanego
    (-1210, -1693, -1121, -1604),   # church_katedra_polowa
    (-1060, -1881, -968, -1789),   # church_duch
    (-1048, -1993, -930, -1875),   # church_jacek
    (-1253, -1036, -1133, -916),   # church_antoniego
    (-1120, -1173, -1029, -1082),   # church_alberta
    (-1805, -1165, -1706, -1066),   # church_reformowany
    (936, 1286, 1031, 1381),   # church_jerozolimska
    (-1942, 276, -1846, 373),   # church_zielonoswiatkowy
    (-1869, 936, -1784, 1021),   # church_dzieciatka
    (-2007, -1014, -1926, -933),   # church_narodzenia
    (-2191, -510, -2100, -419),   # church_karol
    (-2478, -1240, -2362, -1124),   # church_augustyn
    (-2792, -733, -2704, -645),   # church_miloserdzie
    (-1172, 772, -1064, 879),   # church_piotr_pawel
    (1023, 229, 1102, 308),   # church_trojca_praga
    (1081, 813, 1173, 906),   # church_czestochowska
    (1914, -1434, 2018, -1330),   # church_zwycieska
    (-1058, -1559, -985, -1487),   # church_cerkiew
    (-1609, -268, -1529, -188),   # church_nozykow
    (-2650, -780, -2585, -695),   # church_rodziny_maryi
    (1720, -1725, 1800, -1655),   # church_pallotyni
    (1695, -1705, 1760, -1645),   # church_chrystusa_krola
    (-2275, -380, -2235, -335),   # church_baptysci
    (-1115, 858, -1086, 892),   # church_barbara
    (-541, -590, -466, -545),   # kp_misjonarze_dom (7141)
    (-543, -639, -497, -630),   # asp_north (474 and 7087)
    (-523, -620, -490, -596),   # asp_south (475 and 6663)
    (-95, -780, -45, -725),   # church_misjonarze_radna
    (-1040, -1432, -974, -1380),   # church_kapucyni_klasztor
    (-810, -1590, -752, -1533),   # church_franciszkanki_piwna
    (-2812, 1558, -2775, 1584),   # church_sala_faustyny
    (-465, -868, -378, -796),   # church_wizytki_klasztor
    (-1205, -1040, -1135, -965),   # church_reformaci_klasztor
    (-1175, -1693, -1129, -1645),   # church_plebania_katedra_polowa
    (-2428, -1133, -2392, -1097),   # church_plebania_augustyn
    (-2925, -682, -2872, -625),   # church_uczennice_boskiego_mistrza
    (-222, -545, -175, -496),   # church_sluzki_dom_generalny
    (-2820, -712, -2762, -673),   # church_siostry_milosierdzia_zytnia
    (-2781, -728, -2700, -643),   # faustyna_klasztor
    (53, -294, 115, -243),   # szarytki_zaulek
    (-1184, 716, -1143, 779),   # dom_parafialny_barbara
    (1060, 282, 1097, 314),   # solec_dom
    (-531, -568, -502, -527),   # misjonarze_tyl
    (-2004, -989, -1976, -964),   # plebania_leszno
    (-2623, -776, -2586, -752),   # rodziny_maryi_pawilon
    (1121, 829, 1164, 867),   # plebania_zagorna
    (1721, -1667, 1763, -1627),   # pallotyni_dom
    (1698, -1686, 1720, -1663),   # plebania_pallotynow
    (1912, -1385, 1942, -1339),   # plebania_zwycieskiej
    (451, -2008, 468, -1991),   # church_kaplica_florianska
    (-2267, 61, -2247, 83),   # church_kaplica_lucka
    (-1018, 1015, -997, 1043),   # church_kaplica_hoza
    (519, -1995, 559, -1936),   # church_plebania_florian
    (527, -1822, 579, -1775),   # church_klopotowskiego_18
    # Sienkiewicza 4, Harczyk's tenement and the block opposite (landmarks.gd _find_sienkiewicza4, _find_harczyk,
    # _find_sienkiewicza3): the outlines found by probe points, boxes round their centroids
    (-812.0, -64.0, -806.0, -57.0),
    (-783.0, -66.0, -776.0, -60.0),
    (-791.0, -79.0, -784.0, -73.0),
    (-788.0, -75.0, -782.0, -69.5),
    (-764.0, -29.0, -757.0, -22.0),
    (-768.0, -26.0, -762.0, -20.5),
    (-756.0, -33.0, -750.0, -26.5),
    (-1264, 566, -1098, 670),   # jerozolimskie57 (the row's five outlines and the pavement strip)
    (2011, -1375, 2056, -1345),   # church_zwycieska_klasztor
    (-2704, -752, -2654, -720),   # church_zytnia_dom_zakonny
    (-2685, -722, -2609, -688),   # church_zytnia_dom_zakonny_tyl
    (-1616, -2176, -1579, -2127), # jana_bozego, the two unnamed Bonifraterska wings
    (-1511, -2040, -1504, -2033), # bonifraterska_10
    (-745.0, -190.0, -718.0, -146.0),   # powstancow_pergola: the car park's two unnamed pavilions
    (-704.0, -80.0, -691.0, -68.0),   # powstancow_pavilion (powstancow.gd): the car park's unnamed glass stairs
    (-792.0, -279.0, -741.0, -245.0),   # swietokrzyska14 (powstancow.gd): the brown house's unnamed parts
    (-668.0, -87.0, -616.0, -56.0),   # warecka_hotel (powstancow.gd _find_warecka_hotel): the unnamed hotel outline
    (302.0, -1645.0, 329.0, -1605.0),   # klopotowskiego_2 (kladka_houses.gd): the unnamed slab outline
    (380.0, -1657.0, 407.0, -1634.0),   # okrzei_1a (kladka_houses.gd): the unnamed tower outline
    # wola_okopowa.gd: boxes enclose the means of the parts selected by each site's finder.
    (-2864, -230, -2860, -226),  # wo_chlodna64
    (-2806, -287, -2782, -234),  # wo_unia
    (-2882, -317, -2822, -277),  # wo_ogrodowa
    (-2739, 66, -2712, 71),      # wo_grzybowska
    # wola_przyokopowa.gd: narrow boxes round the unnamed outline centres, including joined parts.
    (-3068, -70, -3066, -68), (-3065, -8, -3063, -6), (-3057, 31, -3055, 33),
    (-3096, -112, -3094, -110), (-3009, -84, -3007, -82), (-3035, -133, -3033, -131),
    (-2992, -122, -2990, -120), (-2952, 82, -2950, 84), (-2930, 85, -2928, 87),
    (-2918, 74, -2916, 76), (-2922, 63, -2920, 65), (-2973, -37, -2971, -35),
    (-2979, 45, -2977, 47), (-2977, 40, -2975, 41), (-2979, 60, -2978, 61),
    (-3007, 49, -3005, 51), (-3103, 90, -3101, 92),
    (-112.0, -1180.0, -55.0, -1128.0),   # karowa_corner_pavilions (kladka_west.gd): the four unnamed outlines
    (-1642, -2082, -1634, -2075), # bonifraterska_13
    (-1710, -2144, -1665, -2137), # bonifraterska_15 and its Muranowska arm
    (-1565, -2140, -1558, -2135), # bonifraterska_10b
    (-1600, -2195, -1592, -2187), # bonifraterska_16
    (-1407, -2367, -1398, -2358), # konwiktorska_4
    (-1483, -2252, -1475, -2244), # konwiktorska_9
    (32, -222, 111, -100),   # szarytki
    (-102, -74, -63, -31),   # adwentysci
    (-860, -1600, -810, -1545),   # elzbietanki
    (1575.0, 1570.0, 1605.0, 1610.0),       # the sailing marina's club house (landmarks.gd MARINA_AT, unnamed in OSM)
    (1715.0, 1295.0, 1755.0, 1345.0),       # the Monkey Love garden (landmarks.gd MONKEY_AT, built as Małpi Love)
    (1385.0, 670.0, 1480.0, 900.0),         # Port Czerniakowski's spit: Majami, WTW and the halls (landmarks.gd PORT_TIP, PORT_WTW, PORT_HALLS)
    (1025.0, -2032.0, 1135.0, -1962.0),     # Bazar Różyckiego's stalls (landmarks.gd BAZAR_BOX, unnamed retail outlines)
    (1305.0, -2455.0, 1506.0, -2280.0),     # Koneser's historic works (praga.gd, north-east graft)
    (-2365.0, -5.0, -2295.0, 100.0),        # Unique Tower's two unnamed outlines (wola.gd UNIQUE_NORTH_AT, UNIQUE_SOUTH_AT)
    (-1164.0, -1111.0, -1137.0, -1081.0),   # Bielańska 1 bar pavilion (niecala.gd _find_resort, unnamed retail outline 3364)
]


def bbox_flat(flat):
    xs = flat[0::2]
    zs = flat[1::2]
    if not xs:
        return None
    return (min(xs), min(zs), max(xs), max(zs))


def extent(item, how):
    if how == "xz":
        return (item["x"], item["z"], item["x"], item["z"])
    if how == "c":
        c = item["c"]
        return (c[0], c[1], c[0], c[1])
    return bbox_flat(item.get(how, []))


class Grid:
    def __init__(self, bounds, shape=None):
        self.i0 = math.floor(bounds[0] / SECTOR)
        self.i1 = math.floor(bounds[2] / SECTOR)
        self.j0 = math.floor(bounds[1] / SECTOR)
        self.j1 = math.floor(bounds[3] / SECTOR)
        # Map north: the sectors that meet the map (grown by a ground cell: the 10 m grid's cells
        # on its edge reach past it); those wholly in a part left `outside` are no sectors.
        self.shape = shape
        self._keys = [(i, j) for j in range(self.j0, self.j1 + 1) for i in range(self.i0, self.i1 + 1)
                      if shape is None or shape.meets((i * SECTOR, j * SECTOR, (i + 1) * SECTOR, (j + 1) * SECTOR))]
        self._have = set(self._keys)

    def keys(self):
        return list(self._keys)

    def touching(self, box, margin):
        """Sectors whose square grown by `margin` meets the box (x0, z0, x1, z1)."""
        if box is None:
            return []
        i0 = max(self.i0, math.floor((box[0] - margin) / SECTOR))
        i1 = min(self.i1, math.floor((box[2] + margin) / SECTOR))
        j0 = max(self.j0, math.floor((box[1] - margin) / SECTOR))
        j1 = min(self.j1, math.floor((box[3] + margin) / SECTOR))
        return [(i, j) for j in range(j0, j1 + 1) for i in range(i0, i1 + 1) if (i, j) in self._have]


def carry_closure(buildings, footprints, chosen, fp_chosen):
    """Per sector, add what could carry a floating part (map_builder.gd _part_bottoms): every
    part and LoD2 footprint whose box meets the box (grown by FLOAT_SLACK) of a part in the
    sector that starts FLOAT_MIN or more up, until nothing more comes in."""
    boxes = [bbox_flat(b["p"]) for b in buildings]
    fp_boxes = [bbox_flat(fp) for fp in footprints]

    def meets(a, b):
        return a is not None and b is not None and a[0] <= b[2] and b[0] <= a[2] and a[1] <= b[3] and b[1] <= a[3]

    high = [i for i, b in enumerate(buildings) if float(b.get("mh", 0)) >= FLOAT_MIN and boxes[i] is not None]
    under = {}
    for i in high:
        g = (boxes[i][0] - FLOAT_SLACK, boxes[i][1] - FLOAT_SLACK, boxes[i][2] + FLOAT_SLACK, boxes[i][3] + FLOAT_SLACK)
        under[i] = ([j for j, b in enumerate(boxes) if j != i and meets(g, b)],
                    [j for j, b in enumerate(fp_boxes) if meets(g, b)])
    added = 0
    for k, members in chosen.items():
        todo = [i for i in members if i in under]
        while todo:
            i = todo.pop()
            parts, fps = under[i]
            for j in parts:
                if j not in members:
                    members.add(j)
                    added += 1
                    if j in under:
                        todo.append(j)
            fp_chosen[k].update(fps)
    return added


class BoxIndex:
    """Boxes (x0, z0, x1, z1) in CELL-metre cells, for 'which boxes meet this one'."""
    CELL = 64.0

    def __init__(self, boxes):
        self.boxes = boxes
        self.cells = {}
        for i, b in enumerate(boxes):
            if b is None:
                continue
            for c in self._cells(b):
                self.cells.setdefault(c, []).append(i)

    def _cells(self, b):
        for cz in range(math.floor(b[1] / self.CELL), math.floor(b[3] / self.CELL) + 1):
            for cx in range(math.floor(b[0] / self.CELL), math.floor(b[2] / self.CELL) + 1):
                yield (cx, cz)

    def meeting(self, b):
        out = set()
        for c in self._cells(b):
            for i in self.cells.get(c, ()):
                o = self.boxes[i]
                if o[0] <= b[2] and b[0] <= o[2] and o[1] <= b[3] and b[1] <= o[3]:
                    out.add(i)
        return out


def grow(b, r):
    return (b[0] - r, b[1] - r, b[2] + r, b[3] + r)


def sign_context(data, footprints, chosen, fp_chosen, grid):
    """Shop signs (map_builder.gd _build_neon): a building picks the longest of all its walls
    with a street ahead (up to ~33 m off) and nothing built 4.5 m in front of it, so each of a
    sector's buildings brings the roads within SIGN_STREET of it and the buildings and LoD2
    footprints within SIGN_FRONT, however far it reaches out of the sector. Returns per sector
    the box of all that (the builder also builds the landmarks in it, for their roofs)."""
    buildings = data.get("buildings", [])
    bboxes = [bbox_flat(b["p"]) for b in buildings]
    roads = BoxIndex([bbox_flat(r["p"]) for r in data.get("roads", [])])
    parts = BoxIndex(bboxes)
    fps = BoxIndex([bbox_flat(fp) for fp in footprints])
    contexts = {}
    for k, members in chosen["buildings"].items():
        box = (k[0] * SECTOR - MARGIN, k[1] * SECTOR - MARGIN, (k[0] + 1) * SECTOR + MARGIN, (k[1] + 1) * SECTOR + MARGIN)
        for i in list(members):
            b = bboxes[i]
            if b is None:
                continue
            chosen["roads"][k] |= roads.meeting(grow(b, SIGN_STREET))
            members |= parts.meeting(grow(b, SIGN_FRONT))
            fp_chosen[k] |= fps.meeting(grow(b, SIGN_FRONT))
            g = grow(b, SIGN_STREET)
            box = (min(box[0], g[0]), min(box[1], g[1]), max(box[2], g[2]), max(box[3], g[3]))
        contexts[k] = box
    return contexts


def name(key):
    return "%d_%d" % key


SECTOR_JSON = re.compile(r"^-?\d+_-?\d+\.json$")


def clear_old_sectors(out_dir):
    """Removes the sector files of an earlier split (`<i>_<j>.json`) and nothing else. A `sectors`
    folder that is a link is refused and a linked file is unlinked, never followed (daily review
    2026-12-17, tools #2: the old cleanup took every .json of whatever folder the link led to)."""
    if os.path.islink(out_dir):
        raise SystemExit("bake_sectors: %s is a link; refusing to clean it" % out_dir)
    for old in os.listdir(out_dir):
        path = os.path.join(out_dir, old)
        if SECTOR_JSON.match(old) and (os.path.islink(path) or os.path.isfile(path)):
            os.remove(path)


def lod2_runs(f, n):
    """The builder's buildings in lod2.bin: runs of triangles sharing a style seed (UV2.x),
    each within 300 m of its first vertex (map_builder.gd _build_lod2 / _clip_lod2)."""
    o_u2 = n * 12
    runs = []
    near = 0
    t0 = 0
    while t0 < n:
        seed = f[o_u2 + t0 * 2]
        fx, fz = f[t0 * 3], f[t0 * 3 + 2]
        t1 = t0
        while t1 < n and f[o_u2 + t1 * 2] == seed:
            d = math.hypot(f[t1 * 3] - fx, f[t1 * 3 + 2] - fz)
            if abs(d - 300.0) < 0.01:
                near += 1
            if d >= 300.0:
                break
            t1 += 3
        runs.append((t0, t1))
        t0 = t1
    return runs, near


def reach(bounds, map_dir):
    """Loop 3d-1: the rectangle the builder may draw in: the map's bounds grown by the 6 m a
    building may hang over the edge (bake_osm.py) and the terrain grid's extent (the demo box's
    grid reaches 4 m past its north edge, which lies 2.4 m inside sector row -4: ground and
    buildings there were in no sector, check_streaming's identity)."""
    x0, z0, x1, z1 = bounds[0] - BUILDING_SLACK, bounds[1] - BUILDING_SLACK, bounds[2] + BUILDING_SLACK, bounds[3] + BUILDING_SLACK
    tp = os.path.join(map_dir, "terrain.json")
    if os.path.exists(tp):
        with open(tp) as fh:
            t = json.load(fh)
        x0, z0 = min(x0, t["x0"]), min(z0, t["z0"])
        x1, z1 = max(x1, t["x0"] + (t["nx"] - 1) * t["step"]), max(z1, t["z0"] + (t["nz"] - 1) * t["step"])
    return [x0, z0, x1, z1]


def lot_records(document):
    """Read the geometry from a current lot bake or an older bare array of lots."""
    return document["lots"] if isinstance(document, dict) else document


def apply_lot_edits(data, document):
    """Apply the lot bake's source-row edits before filing point things or baking their AO."""
    lots = lot_records(document)
    car_drops = {i for lot in lots for i in lot.get("c", [])}
    car_moves = {i: [x, z, yaw] for lot in lots for i, x, z, yaw in lot.get("cm", [])}
    edits = document.get("tree_edits", []) if isinstance(document, dict) else (
        edit for lot in lots for edit in lot.get("t", []))
    tree_edits = {edit[0]: edit[1:] for edit in edits}
    if car_drops or car_moves:
        cars = data["parked"]
        data["parked"] = [v for i in range(0, len(cars), 4) if i // 4 not in car_drops
                          for v in [*car_moves.get(i // 4, cars[i:i + 3]), cars[i + 3]]]
    if tree_edits:
        trees = data["trees3d"]
        kept = [i for i in range(len(trees) // 6) if tree_edits.get(i, True)]
        data["trees3d"] = [v for i in kept for v in [*tree_edits.get(i, trees[i*6:i*6 + 2]),
                                                     *trees[i*6 + 2:i*6 + 6]]]
        for key in ("trees3d_crown", "trees3d_kind"):
            values = data.get(key, [])
            if values:
                data[key] = [values[i] for i in kept if i < len(values)]


# rail_cut.gd BOXES (x, z, w, h), grown by its SCAN: where the cutting's banks can meet a mapped wall.
CUT_BOXES = [(-3140.0, 740.0, 1250.0, 460.0), (-1790.0, 685.0, 190.0, 85.0)]
CUT_SCAN = 28.0


def _near_cut(flat):
    """Whether any point of a flat x, z list lies within CUT_SCAN of a cut box."""
    for i in range(0, len(flat) - 1, 2):
        x, z = flat[i], flat[i + 1]
        for bx, bz, bw, bh in CUT_BOXES:
            if bx - CUT_SCAN <= x <= bx + bw + CUT_SCAN and bz - CUT_SCAN <= z <= bz + bh + CUT_SCAN:
                return True
    return False


def road_rule_marks(data):
    """The small paint subset the lane graph needs before any sector loads."""
    return [{key: m[key] for key in ("k", "p", "dk", "tn") if key in m}
            for m in data.get("markings", []) if m["k"] in ("solid", "bus", "centre", "stop")]


def main(map_dir):
    with open(os.path.join(map_dir, "centrum.json"), encoding="utf-8") as fh:
        data = json.load(fh)
    with open(os.path.join(map_dir, "lots.json"), encoding="utf-8") as fh:
        lot_bake = json.load(fh)
    data["lots"] = lot_records(lot_bake)
    data["tree_pits"] = [value for pit in lot_bake.get("tree_pits", []) for value in pit] if isinstance(lot_bake, dict) else []
    if isinstance(lot_bake, dict):
        # The global kerb-feel index and the sector mesh use the same driveway mouths.
        data["lot_entries"] = lot_bake.get("lot_entries", [])
    # centrum.json is the unchanged source. File the corrected trunks and cars in
    # the sector at their final position, keeping each crown beside its trunk.
    apply_lot_edits(data, lot_bake)
    shape = map_shape.of(data)
    grid = Grid(reach(data["bounds"], map_dir), shape.grow(GROUND_CELL) if shape.outside else None)
    keys = grid.keys()
    sectors = {k: {"sector": list(k)} for k in keys}
    counts = {k: 0 for k in keys}

    keep = None
    footprints = []
    meta_path = os.path.join(map_dir, "lod2.json")
    if os.path.exists(meta_path):
        with open(meta_path, encoding="utf-8") as fh:
            meta = json.load(fh)
        keep = set(meta.get("keep_osm", []))
        footprints = meta.get("footprints", [])

    chosen = {}
    for key, how in SECTOR_LISTS.items():
        chosen[key] = {k: set() for k in keys}
        for index, item in enumerate(data.get(key, [])):
            for k in grid.touching(extent(item, how), MARGIN):
                chosen[key][k].add(index)
    fp_chosen = {k: set() for k in keys}
    for index, fp in enumerate(footprints):
        for k in grid.touching(bbox_flat(fp), MARGIN):
            fp_chosen[k].add(index)
    carry_closure(data.get("buildings", []), footprints, chosen["buildings"], fp_chosen)
    contexts = sign_context(data, footprints, chosen, fp_chosen, grid)
    carry_closure(data.get("buildings", []), footprints, chosen["buildings"], fp_chosen)
    for key in SECTOR_LISTS:
        items = data.get(key, [])
        for k in keys:
            out = []
            for index in sorted(chosen[key][k]):
                item = items[index]
                if key == "buildings" and keep is not None and index in keep:
                    item = dict(item)
                    item["keep"] = 1
                out.append(item)
            sectors[k][key] = out
            counts[k] += len(out)

    for key, stride in SECTOR_POINTS.items():
        for s in sectors.values():
            s[key] = []
        flat = data.get(key, [])
        for i in range(0, len(flat) - stride + 1, stride):
            x, z = flat[i], flat[i + 1]
            for k in grid.touching((x, z, x, z), POINT_MARGIN):
                sectors[k][key].extend(flat[i:i + stride])
                counts[k] += 1

    # The head's world coordinates may fall in a neighbour. Copy its record
    # wherever its support is filed, so transforms, halos and wet records agree.
    heads = data.get("furniture_heads", [])
    heads_at = {}
    for i in range(0, len(heads), 6):
        heads_at.setdefault(heads[i + 4], []).extend(heads[i:i + 6])
    for sector in sectors.values():
        furniture = sector["furniture"]
        if furniture:
            sector["furniture_heads"] = [v for i in range(6, len(furniture), 7) for v in heads_at.get(furniture[i], [])]

    # The scanned trees and their crown scales, one scale per tree, kept in step.
    real = data.get("trees3d", [])
    crowns = data.get("trees3d_crown", [])
    kinds = data.get("trees3d_kind", [])
    for s in sectors.values():
        s["trees3d"] = []
        s["trees3d_crown"] = []
        s["trees3d_kind"] = []
    for i in range(0, len(real) - 5, 6):
        x, z = real[i], real[i + 1]
        for k in grid.touching((x, z, x, z), POINT_MARGIN):
            sectors[k]["trees3d"].extend(real[i:i + 6])
            if i // 6 < len(crowns):
                sectors[k]["trees3d_crown"].append(crowns[i // 6])
            if i // 6 < len(kinds):
                sectors[k]["trees3d_kind"].append(kinds[i // 6])
            counts[k] += 1

    # Structures: the deck piers, the tunnels' portal frames and roads (their heights stay global).
    for s in sectors.values():
        s["decks"] = {"piers": []}
        s["tunnels"] = {"frames": [], "roads": []}
        s["lod2_footprints"] = []
        for key in SECTOR_WHOLE:
            s[key] = data.get(key, [])
    for p in data.get("decks", {}).get("piers", []):
        c = p["c"]
        for k in grid.touching((c[0], c[1], c[0], c[1]), MARGIN):
            sectors[k]["decks"]["piers"].append(p)
    for f in data.get("tunnels", {}).get("frames", []):
        c = f["c"]
        for k in grid.touching((c[0], c[1], c[0], c[1]), MARGIN):
            sectors[k]["tunnels"]["frames"].append(f)
    for r in data.get("tunnels", {}).get("roads", []):
        for k in grid.touching(bbox_flat(r["p"]), MARGIN):
            sectors[k]["tunnels"]["roads"].append(r)
    for k in keys:
        sectors[k]["lod2_footprints"] = [footprints[i] for i in sorted(fp_chosen[k])]
        sectors[k]["context"] = [round(v, 2) for v in contexts[k]]

    # LoD2: whole buildings (runs) to every sector they come near, as vertex ranges of lod2.bin.
    lod_counts = {k: 0 for k in keys}
    for s in sectors.values():
        s["lod2_runs"] = []
    bin_path = os.path.join(map_dir, "lod2.bin")
    if os.path.exists(bin_path):
        with open(bin_path, "rb") as fh:
            raw = fh.read()
        n = struct.unpack("<I", raw[:4])[0]
        f = array("f")
        f.frombytes(raw[4:4 + n * 14 * 4])
        runs, near = lod2_runs(f, n)
        if near:
            print("bake_sectors: warning: %d LoD2 triangles start ~300 m from their building's "
                  "first vertex (float rounding could split them differently in Godot)" % near)
        run_boxes = []
        for t0, t1 in runs:
            xs = f[t0 * 3:t1 * 3:3]
            zs = f[t0 * 3 + 2:t1 * 3:3]
            run_boxes.append((min(xs), min(zs), max(xs), max(zs)))
        per = {k: set() for k in keys}
        for r, b in enumerate(run_boxes):
            for k in grid.touching(b, MARGIN):
                per[k].add(r)
        # ...and the ones in front of a sector's buildings' walls (their roofs: sign_context).
        index = BoxIndex(run_boxes)
        bboxes = [bbox_flat(b["p"]) for b in data.get("buildings", [])]
        for k in keys:
            for i in chosen["buildings"][k]:
                if bboxes[i] is not None:
                    per[k] |= index.meeting(grow(bboxes[i], SIGN_FRONT))
        for k in keys:
            for r in sorted(per[k]):
                sectors[k]["lod2_runs"].extend(list(runs[r]))
                lod_counts[k] += 1

    out_dir = os.path.join(map_dir, "sectors")
    os.makedirs(out_dir, exist_ok=True)
    clear_old_sectors(out_dir)

    sizes = {}
    for k, s in sectors.items():
        path = os.path.join(out_dir, name(k) + ".json")
        with open(path, "w", encoding="utf-8") as fh:
            json.dump(s, fh, separators=(",", ":"), ensure_ascii=False)
        sizes[k] = os.path.getsize(path)

    index = {key: value for key, value in data.items() if key not in SECTOR_ONLY}
    index["road_rule_marks"] = road_rule_marks(data)
    # Dry-weather mirrors still include fountains. Their surface geometry stays in each sector.
    index["reflection_fountains"] = [a["p"] for a in data.get("surfaces", []) if a["k"] == "fountain"]
    # The parts landmarks.gd finds its sites in (see SITE_AREAS).
    named = []
    for lm in data.get("landmarks", []):
        if lm["name"] not in SITE_NAMES:
            continue
        b = bbox_flat(lm["p"])
        if b:
            named.append((b[0] - SITE_PAD, b[1] - SITE_PAD, b[2] + SITE_PAD, b[3] + SITE_PAD))
    site_parts = []
    for bld in data.get("buildings", []):
        p = bld["p"]
        if len(p) < 6:
            continue
        cx = sum(p[0::2]) / (len(p) // 2)
        cz = sum(p[1::2]) / (len(p) // 2)
        # The river's barges and houseboats (landmarks.gd _find_barges reads them by kind).
        if bld.get("kind") in SITE_KINDS or bld.get("name") in SITE_BUILDING_NAMES or any(a[0] <= cx <= a[2] and a[1] <= cz <= a[3] for a in named + SITE_AREAS):
            site_parts.append(bld)
    index["site_parts"] = site_parts
    # The broad flights (landmarks/praga.gd lights the stadium's stairs; the prebuilt city's landmarks
    # get no sector data, so they ride in the index).
    index["steps_wide"] = [st for st in data.get("steps", []) if float(st.get("w", 0.0)) >= 7.0 and len(st["p"]) >= 4]
    # The mapped retaining walls, city-wide: the railway cutting's banks end at them (rail_cut.gd
    # `setup`, map_builder.gd `_cut_walls`; build 20 M2). The index builds the cut, the lines are per sector.
    # Only those near the cut's boxes (rail_cut.gd BOXES grown by its SCAN, 28 m): the rest never meet a bank.
    index["cut_walls"] = [{"k": ln["k"], "ty": ln.get("ty", ""), "p": ln["p"]} for ln in data.get("lines", [])
                          if (ln.get("k") == "wall" or (ln.get("k") == "fence" and str(ln.get("ty", "")).startswith("parapet")))
                          and _near_cut(ln["p"])]
    # Roadside placement can check the same oriented shelter footprint before loading any sector.
    index["shelter_footprints"] = data.get("shelters", [])
    # The car parks' outlines, city-wide: props and billboards keep off them (eggs.gd).
    index["lots"] = [{"k": a["k"], "p": a["p"]} for a in data.get("surfaces", []) if a["k"] == "parking"]
    index["sectors"] = {"size": SECTOR, "margin": MARGIN, "point_margin": POINT_MARGIN,
                        "i": [grid.i0, grid.i1], "j": [grid.j0, grid.j1],
                        "keys": [list(k) for k in keys]}
    with open(os.path.join(map_dir, "index.json"), "w", encoding="utf-8") as fh:
        json.dump(index, fh, separators=(",", ":"), ensure_ascii=False)

    with open(os.path.join(out_dir, "split.stamp"), "w", encoding="utf-8") as fh:
        json.dump(split_stamp(map_dir), fh, indent=1, sort_keys=True)

    total = sum(sizes.values())
    print("bake_sectors: %d sectors of %d m (i %d..%d, j %d..%d), margin %d m (points %d m)" % (
        len(keys), SECTOR, grid.i0, grid.i1, grid.j0, grid.j1, MARGIN, POINT_MARGIN))
    print("bake_sectors: index.json %.2f MB (%d site parts), sector files %.2f MB (largest %s %.2f MB)" % (
        os.path.getsize(os.path.join(map_dir, "index.json")) / 1e6, len(site_parts), total / 1e6,
        name(max(sizes, key=sizes.get)), max(sizes.values()) / 1e6))
    for k in keys:
        print("  %-6s %6d features %6.2f MB  %4d LoD2 buildings" % (name(k), counts[k], sizes[k] / 1e6, lod_counts[k]))
    return 0


def sha256_file(path):
    """The file's SHA-256 (hex), or "" when it isn't there."""
    if not os.path.exists(path):
        return ""
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def split_inputs(map_dir):
    inputs = {f: sha256_file(os.path.join(map_dir, f)) for f in SPLIT_INPUTS}
    tools = os.path.dirname(os.path.abspath(__file__))
    inputs.update({f: sha256_file(os.path.join(tools, f)) for f in SPLIT_SCRIPTS})
    return inputs


def split_stamp(map_dir):
    """Loop 3d-1: the inputs' hashes and one digest over them (the prebuilt city's stamp
    records the digest, so a new split makes the prebuilt sectors stale too)."""
    inputs = split_inputs(map_dir)
    digest = hashlib.sha256("".join("%s=%s\n" % kv for kv in sorted(inputs.items())).encode()).hexdigest()
    return {"inputs": inputs, "digest": digest}


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(
        os.path.dirname(os.path.abspath(__file__)), "..", "game", "map")))
