"""Write game/data/house_types.json and building.gdshader's HOUSE_TYPES rows (docs/design/house-types.md): the zones as lat/lon boxes
turned into map metres (tools/bake_osm.py's projection), the types and their palettes.

Usage: python3 -I tools/house_zones.py [--check] (edit the source tables, then regenerate the JSON)
"""
import json, math, os, re, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import house_wall_roles

GAME = Path(__file__).resolve().parents[1] / "game"
LAT0, LON0 = 52.2340, 21.0240
MLAT = 110574.0; MLON = 111320.0 * math.cos(math.radians(LAT0))
def P(lat, lon): return [round((lon - LON0) * MLON, 1), round((LAT0 - lat) * MLAT, 1)]
def box(s, w, n, e): return [*P(s, w), *P(s, e), *P(n, e), *P(n, w)]
Z = [
 ("mdm", "MDM: Marszałkowska, Plac Konstytucji, Plac Zbawiciela (1950-56 socrealism)", box(52.2188, 21.0118, 52.2248, 21.0168), {"5": 8, "1": 2}),
 ("sciana_wschodnia", "Ściana Wschodnia: Marszałkowska east, Świętokrzyska to Jerozolimskie (1960s)", box(52.2303, 21.0102, 52.2352, 21.0150), {"11": 6, "7": 4}),
 ("za_zelazna_brama", "Za Żelazną Bramą estate (1965-72 slabs and point blocks)", box(52.2338, 20.9930, 52.2402, 21.0045), {"9": 55, "8": 20, "10": 25}),
 ("stawki", "Stawki and Inflancka estates north of Muranów", box(52.2535, 20.9880, 52.2600, 21.0060), {"9": 60, "8": 20, "10": 20}),
 ("muranow", "Muranów (Lachert's 1950s blocks on the ghetto's rubble)", box(52.2385, 20.9830, 52.2540, 21.0040), {"6": 75, "7": 10, "13": 15}),
 ("wola_offices", "Wola office belt: Prosta, Grzybowska, Rondo Daszyńskiego to ONZ", box(52.2280, 20.9780, 52.2340, 21.0000), {"12": 4, "13": 4, "11": 2}),
 ("mirow", "Mirów and east Wola: 1950s-60s blocks and new builds", box(52.2338, 20.9780, 52.2385, 20.9930), {"7": 3, "9": 3, "13": 4}),
 ("srodmiescie_polnoc", "Śródmieście Północne: Świętokrzyska, Królewska, Grzybowski square", box(52.2305, 21.0000, 52.2400, 21.0200), {"7": 35, "11": 25, "1": 20, "13": 20}),
 ("solec_ludna", "Solec, Ludna, Czerniakowska estates", box(52.2225, 21.0300, 52.2300, 21.0460), {"7": 3, "9": 5, "13": 2}),
 ("powisle", "Powiśle: pre-war and interwar houses, post-war blocks, new builds", box(52.2300, 21.0230, 52.2420, 21.0420), {"3": 3, "1": 3, "7": 2, "13": 2}),
 ("jazdow", "Osiedle Jazdów: the 1945 Finnish timber houses in the gardens behind Park Ujazdowski", box(52.22075, 21.02640, 52.22300, 21.03055), {"1": 5, "3": 3, "11": 2}),
 ("ujazdow", "Ujazdów and Frascati: villas, interwar houses, embassies", box(52.2150, 21.0230, 52.2290, 21.0360), {"1": 5, "3": 3, "11": 2}),
 ("srodmiescie_poludnie", "Śródmieście Południowe: Hoża, Wilcza, Poznańska, Koszyki (pre-war kamienice)", box(52.2160, 20.9980, 52.2305, 21.0270), {"1": 85, "3": 10, "13": 5}),
 ("ochota", "Ochota by Plac Narutowicza: interwar blocks", box(52.2150, 20.9780, 52.2280, 20.9980), {"3": 6, "1": 2, "9": 2}),
 ("port_praski", "Praga riverside and Port Praski: new builds by old brick", box(52.2440, 21.0270, 52.2505, 21.0360), {"13": 6, "2": 4}),
 ("praga_polnoc", "Praga Północ: Ząbkowska, Targowa, Brzeska, Stalowa (brick kamienice)", box(52.2440, 21.0270, 52.2620, 21.0600), {"2": 65, "9": 15, "13": 10, "15": 10}),
 ("kamionek", "Kamionek and Praga Południe west: blocks, brick, new builds", box(52.2280, 21.0400, 52.2440, 21.0600), {"9": 4, "2": 3, "13": 3}),
 ("nowe_miasto", "Nowe Miasto and the Bonifraterska/Konwiktorska strip, north of the old map seam (rebuilt houses, 1950s blocks)", box(52.2525, 21.0040, 52.2593, 21.0137), {"4": 55, "6": 25, "1": 10, "7": 10}),
]
TYPES = {
 "1": {"name": "kamienica", "rhythm": 1, "family": "prewar", "walls": ["#d9c7a0", "#c9b38a", "#bfb8a8", "#e3d3b0", "#d1a77f", "#c8a89a", "#a9a89a", "#d8cdb8", "#b8a184", "#cfc0a2"]},
 "2": {"name": "praga_brick", "rhythm": 1, "family": "prewar", "walls": ["#9a4f3c", "#8c4a3a", "#a5604a", "#7e4436", "#b06a4f", "#94574a", "#a8a196"]},
 "3": {"name": "modernist", "rhythm": 1, "family": "prewar", "walls": ["#ece6d6", "#e8e0cc", "#f1ece0", "#d9d4c6", "#e5dcc5"]},
 "4": {"name": "old_town", "rhythm": 0, "family": "prewar", "walls": []},
 "5": {"name": "mdm", "rhythm": 1, "family": "prewar", "walls": ["#d6c7a6", "#cdbd99", "#c9b48e", "#bfb39c", "#d9ccb0"]},
 "6": {"name": "muranow", "rhythm": 2, "family": "postwar", "walls": ["#c9aea0", "#bf9f90", "#c7b39f", "#b89a8a", "#d1bba8", "#a89386"]},
 "7": {"name": "postthaw", "rhythm": 2, "family": "postwar", "walls": ["#e6e4dc", "#dcdad2", "#e9e0c8", "#cfd6d6", "#e4d2c2"]},
 "8": {"name": "panel", "rhythm": 2, "family": "postwar", "walls": ["#bdbab2", "#b1aea6", "#c7c3b9", "#a9a69e"]},
 "9": {"name": "docieplony", "rhythm": 2, "family": "postwar", "walls": ["#f0e6b8", "#e9d7a1", "#d8e3c3", "#cfe0e6", "#f2d4c2", "#e8e8e2", "#f1e2c6", "#d9d2e6"]},
 "10": {"name": "point_block", "rhythm": 2, "family": "postwar", "walls": ["#e8e8e2", "#f0e6b8", "#cfe0e6", "#bdbab2", "#f2d4c2"]},
 "11": {"name": "prl_office", "rhythm": 3, "family": "office", "walls": ["#b9b6ad", "#a8a59c", "#c4bfb2", "#9d9a92"]},
 "12": {"name": "postmodern", "rhythm": 3, "family": "office", "walls": ["#b8a99a", "#9c8f84", "#c6b8a5", "#8e8a86"]},
 "13": {"name": "developer", "rhythm": 2, "family": "postwar", "walls": ["#eeeeec", "#e4e3df", "#d9d8d4", "#6a6c71", "#f0ebe0"]},
 "14": {"name": "modern_glass_office", "rhythm": 3, "family": "office", "walls": ["#425765", "#506975", "#485e61"]},
 "15": {"name": "factory", "rhythm": 0, "family": "prewar", "walls": ["#9a4f3c", "#8a4636", "#a5604a"]},
 "16": {"name": "low_house", "rhythm": 0, "family": "low", "walls": []},
}
# PR 2a: each type's drawn facade, read by building.gdshader's house_facade() from the const
# block this script writes there (HOUSE_A..HOUSE_D and HOUSE_N, row = type, 16 in row 0). Metres unless noted.
#   A: ground floor height, upper floor height, window axis spacing, cornice depth (0 none)
#   B: window half width, window height, window foot over the floor line, surround width (0 none)
#   C: share of ground-floor axes with a shop window, ribbon (1 = one band of glass), panel joints
#      (0..1), share of bays with a loggia
#   D: rusticated ground floor (0/1), mix towards pale panel concrete (0..1), preview window height
#      lost per storey (positive) or reduction of a pair's narrow half-width (negative), roof
#      (0 by the photo's colour, 1 tar paper, 2 membrane). Only preview types read D.z.
#   N: night class (0 homes, 1 work), share of the class's lit windows (NIGHT below), white window
#      frames on every floor (0/1, WHITE_FRAMES below), preview reveal depth in metres
# Low houses (type 16, the tables' row 0, house_types.gd low_type): a zone's own wall colours by OpenStreetMap kind.
# Jazdów from street photos (2026-12-22): board walls stained near black-brown, white windows, tar
# roofs; the two-storey ward in the middle is red brick. A kind listed here is a low house in this
# zone even where the city's rule cannot tell ("yes").
TIMBER = ["#4a382b", "#40302a", "#54402e", "#4c3a33", "#5a4634"]
LOW = {"jazdow": {**{k: TIMBER for k in ("detached", "house", "yes", "outbuilding", "garage", "ruins", "guardhouse")},
                  "hospital": ["#ad5c46"]}}

# The share of the bake's parked cars a zone keeps (map_builder.gd, seeded by place): the estates
# and the pre-war streets stay full, the office belt (garages under the towers), MDM's wide paid
# avenues, the embassies of Ujazdów and the Ściana Wschodnia's shopping street run thinner.
PARKED = {"jazdow": 0.65, "wola_offices": 0.55, "sciana_wschodnia": 0.6, "mdm": 0.75, "ujazdow": 0.65,
          "srodmiescie_polnoc": 0.75, "port_praski": 0.8}

FACADE = {
 "1":  [4.4, 3.7, 2.8, 0.9,  0.55, 2.1, 0.85, 0.18,  0.75, 0.0, 0.0, 0.0,  1.0, 0.0, 0.34, 0.0],
 "2":  [3.8, 3.4, 2.5, 0.6,  0.45, 1.9, 0.8, 0.12,   0.45, 0.0, 0.0, 0.0,  0.0, 0.0, 0.32, 0.0],
 "3":  [3.4, 3.2, 3.0, 0.0,  0.75, 1.5, 0.95, 0.0,   0.4, 0.0, 0.0, 0.15,  0.0, 0.0, 0.34, 0.0],
 "4":  [3.6, 3.2, 2.5, 0.8,  0.45, 1.6, 0.8, 0.15,   0.7, 0.0, 0.0, 0.0,   0.0, 0.0, 0.34, 0.0],
 "5":  [6.2, 3.6, 2.6, 1.3,  0.55, 1.8, 0.9, 0.2,    0.9, 0.0, 0.0, 0.0,   1.0, 0.0, 0.34, 0.0],
 "6":  [3.0, 2.9, 2.6, 0.35, 0.5, 1.5, 0.9, 0.1,     0.1, 0.0, 0.0, 0.0,   0.0, 0.0, 0.34, 1.0],
 "7":  [3.0, 2.8, 3.0, 0.0,  0.75, 1.45, 0.9, 0.0,   0.3, 0.0, 0.0, 0.15,  0.0, 0.1, 0.34, 1.0],
 "8":  [2.8, 2.8, 3.2, 0.0,  0.8, 1.4, 0.95, 0.0,    0.05, 0.0, 1.0, 0.35, 0.0, 0.35, 0.34, 1.0],
 "9":  [2.8, 2.8, 3.2, 0.0,  0.8, 1.4, 0.95, 0.0,    0.05, 0.0, 0.1, 0.3, 0.0, 0.0, 0.34, 1.0],
 "10": [2.8, 2.8, 2.9, 0.0,  0.7, 1.4, 0.95, 0.0,    0.05, 0.0, 0.5, 0.45, 0.0, 0.2, 0.34, 1.0],
 "11": [3.8, 3.3, 1.5, 0.0,  0.7, 1.7, 0.9, 0.0,     0.9, 1.0, 0.0, 0.0,   0.0, 0.0, 0.42, 2.0],
 "12": [4.2, 3.5, 2.7, 0.3,  0.8, 1.6, 0.9, 0.08,    0.9, 0.0, 0.0, 0.0,   0.0, 0.0, 0.42, 2.0],
 "13": [3.6, 3.0, 3.4, 0.0,  1.0, 1.9, 0.3, 0.0,     0.4, 0.0, 0.0, 0.5,   0.0, 0.0, 0.34, 2.0],
 "14": [4.5, 3.7, 1.5, 0.0,  0.70, 2.65, 0.65, 0.0,  0.65, 1.0, 0.0, 0.0,  0.0, 0.0, 0.42, 2.0],
 "15": [4.5, 4.5, 3.6, 0.5,  0.9, 2.6, 1.0, 0.15,    0.0, 0.0, 0.0, 0.0,   0.0, 0.0, 0.2, 1.0],
 "16": [3.6, 3.0, 2.9, 0.0,  0.55, 1.15, 0.95, 0.12, 0.0, 0.0, 0.0, 0.0,   0.6, 0.0, 0.34, 0.0],
}
WINDOW_PROFILE = {"1": 0.28, "2": 0.25, "3": -0.34, "5": 0.24, "6": -0.20, "7": -0.31, "8": -0.35, "9": -0.42, "10": -0.31}
WINDOW_REVEAL = {"1": 0.34, "2": 0.31, "3": 0.22, "5": 0.33, "6": 0.19, "7": 0.13, "8": 0.10, "9": 0.09, "10": 0.11}
for k, profile in WINDOW_PROFILE.items():
	FACADE[k][14] = profile
# Night build plan B3: each type's night, the fifth row HOUSE_N: (class: 0 homes, 1 work; the
# share of the night clock's lit windows it takes; 0, 0). house_facade() and old_town_facade()
# light a room while its rank < share x night_share's class column, so the offices empty by the
# hour and at the weekend and the flats keep a few warm windows at 03:00.
NIGHT = {"11": [1.0, 1.0], "12": [1.0, 1.0], "14": [1.0, 1.0], "15": [1.0, 0.5], "8": [0.0, 0.9], "4": [0.0, 0.8]}
WHITE_FRAMES = {"16": 1.0}
for k in FACADE:
	FACADE[k] = FACADE[k][:16] + NIGHT.get(k, [0.0, 1.0]) + [WHITE_FRAMES.get(k, 0.0), WINDOW_REVEAL.get(k, 0.0)]
for k, t in TYPES.items():
	t["facade"] = FACADE[k]

# Houses whose look from before the house types F keeps (house_types.gd keeps_look): a point inside
# the OpenStreetMap house in map metres; the zones leave it its R4 rhythm and the bake's own colour.
KEEP_LOOK = [
 ([-126.0, 171.0], "Smolna 23 (OSM apartments, 24 m, the new house by the Aleje tram stop before Rondo de Gaulle'a): "
                   "its cool grey look from before the house types, F 2026-12-13"),
]

# The surveyed office corridors, in map metres. They are evidence for rule c, separate
# from the house-type zones and their weighted mixes. Służewiec is south of this map cut.
MODERN_OFFICE_DISTRICTS = {
 "wola": [-3150, -275, -1950, -275, -1950, 540, -2460, 750, -3150, 750],
 "jerozolimskie_west": [-3150, 1040, -2360, 1010, -2360, 1240, -3150, 1450],
 "sluzewiec": box(52.169, 20.986, 52.193, 21.017),
}
MODERN_OFFICE_NAME = r"(?i)\b(?:office|business|cent(?:er|re)|centrum\s+biurowe|plaza|park|tower|point|house|square|gate)\b"

# The OSM inventory identifies these parent ways as building=office. Their constituent
# building:part=yes outlines survive the map bake separately. Never promote other generic
# shells just because they are close to a named office.
OFFICE_PARENTS = {
 "vibe": {"parent": "Vibe", "osm_way": 1257119453, "kind": "yes", "year": 2024, "source": "https://ghelamco.com/pl/projects/poland/vibe/"},
 "ipc": {"parent": "IPC Business Centre", "osm_way": 242713561, "kind": "yes", "year": 1993, "source": "https://archiwumlat90.pl/obiekty/obiekt/?id=139"},
 "zaulek": {"parent": "Zaułek Piękna", "osm_way": 242697478, "kind": "yes", "year": 2005, "source": "https://www.ghelamco.com/site/assets/files/25737/ir_pol-3-55c4707f1d863.pdf#page=146"},
}

inventory_path = os.path.join(os.path.dirname(__file__), "..", "docs", "inventory", "osm_candidates.json")
with open(inventory_path, encoding="utf-8") as inventory_file:
	inventory = json.load(inventory_file)
ways = {element["id"]: element.get("tags", {}) for element in inventory["elements"] if element["type"] == "way"}
for parent in OFFICE_PARENTS.values():
	tags = ways.get(parent["osm_way"], {})
	use = tags.get("building", "")
	is_office = use in ("office", "commercial") or tags.get("office", "no") not in ("", "no")
	dates = (tags.get(key, "") for key in ("start_date", "construction:year"))
	excluded = any(str(tags.get(key, "")).lower() not in ("", "no", "0")
	               for key in ("historic", "heritage", "protect_class"))
	excluded |= any(int(year) < 1990 for value in dates for year in re.findall(r"\b[12]\d{3}\b", value))
	excluded |= use in ("apartments", "residential", "house", "terrace", "detached", "dormitory", "hotel")
	if tags.get("name") != parent["parent"] or not is_office or excluded:
		raise ValueError(f'Modern office parent {parent["parent"]} needs an eligible OSM office way')

# Audited parts. A uses a construction date; B an OSM building name and a flat LoD2
# roof; C a flat LoD2 roof inside a surveyed office corridor. Record the exact baked
# outlines (the b-IDs are census labels), and any LoD2 run to which the evidence applies.
# OSM-only parts have no GUGiK counterpart and are drawn by the map's OSM fallback.
MODERN_OFFICES = [
 {"id": "b104", "name": "Centrum Zielna, new wing at Zielna 37A", "rule": "a",
  "year": 2006,
  "source": "https://fwpn.org.pl/wp-content/uploads/legacy-fwpn/assets/Publikacje/Sprawozdania/2005_PL/Sprawozdanie_2005.pdf#page=53",
  "lod2_vertices": [901932, 902226], "lod2": [-1201.7, -225.3, -1179.0, -202.4],
  "p": [-1185.6, -225.4, -1185.3, -224.8, -1184.9, -223.9, -1183.4, -219.8, -1182.1,
        -216.4, -1181.6, -215.2, -1179.2, -208.6, -1179.6, -208.5, -1195.6, -202.6,
        -1195.9, -203.3, -1197.6, -208.0, -1198.5, -210.4, -1199.8, -213.7, -1201.3,
        -217.5, -1201.8, -218.7, -1202.0, -219.3]},
 {"id": "b184", "name": "Wolf Zielna", "rule": "a",
  "year": 1998,
  "source": "https://www.wolfimmobilien.pl/budynek-biurowy-zielna-pl.html",
  "lod2_vertices": [867996, 868278], "lod2": [-1235.0, -287.4, -1201.2, -258.8],
  "p": [-1235.4, -279.7, -1232.7, -281.5, -1229.1, -283.3, -1224.7, -285.4, -1220.9,
        -286.8, -1218.1, -287.7, -1218.0, -287.1, -1213.9, -286.4, -1210.7, -285.5,
        -1208.8, -286.3, -1207.0, -282.2, -1205.8, -278.1, -1205.3, -278.2, -1201.5,
        -267.9, -1225.5, -259.0, -1229.5, -269.6, -1231.2, -269.1, -1232.2, -271.4]},
 {"id": "b432", "name": "Bliski Centrum, Żurawia 8", "rule": "a",
  "year": 2000,
  "source": "https://www.pb.pl/otwarto-biurowiec-bliski-centrum-31547",
  "lod2_vertices": [968808, 969960], "lod2": [-398.9, 473.2, -351.7, 515.0],
  "p": [-390.3, 514.8, -393.5, 505.2, -392.4, 504.8, -394.4, 499.3, -394.8, 499.4,
        -399.2, 486.8, -362.1, 473.8, -359.7, 472.9, -358.8, 475.8, -359.0, 476.0,
        -359.4, 476.3, -359.7, 476.7, -360.0, 477.1, -360.3, 477.5, -360.6, 477.9,
        -360.8, 478.4, -361.0, 478.8, -361.2, 479.3, -361.4, 479.7, -361.5, 480.2,
        -361.7, 480.7, -361.8, 481.2, -361.9, 481.7, -361.9, 482.2, -361.9, 482.7,
        -361.4, 482.8, -361.5, 483.1, -361.3, 483.1, -360.8, 483.3, -360.3, 483.4,
        -359.8, 483.6, -359.4, 483.8, -358.9, 484.0, -358.5, 484.3, -358.1, 484.5,
        -357.7, 484.8, -357.3, 485.2, -356.9, 485.5, -356.6, 485.8, -356.2, 486.2,
        -355.9, 486.6, -355.6, 487.0, -355.3, 487.4, -355.1, 487.8, -354.8, 488.2,
        -354.6, 488.7, -354.4, 489.1, -352.1, 495.7, -358.4, 498.0, -359.9, 493.6,
        -366.1, 495.8, -366.4, 495.1, -367.0, 494.8, -367.8, 494.5, -368.7, 494.6,
        -369.9, 491.3, -369.8, 491.5, -369.8, 492.0, -369.9, 492.4, -370.1, 492.9,
        -370.4, 493.3, -370.6, 493.5, -371.0, 493.8, -371.4, 494.1, -371.9, 494.2,
        -370.6, 498.0, -368.2, 505.0, -369.2, 507.0, -377.3, 510.2]},
 {"id": "b1349", "name": "Leszno 14", "rule": "a",
  "year": 2000,
  "source": "https://www.officefinder.pl/pp-leszno-14/Leszno%2014.pdf#page=1",
  "lod2_vertices": [323916, 324183], "lod2": [-2945.9, -545.4, -2922.1, -517.9],
  "p": [-2927.4, -545.4, -2923.3, -527.1, -2922.2, -522.3, -2928.0, -521.1, -2927.9,
        -520.3, -2936.1, -518.8, -2940.1, -517.9, -2940.9, -518.2, -2946.0, -541.3]},
 {"id": "b4076", "name": "Zaułek Piękna", "rule": "a",
  **OFFICE_PARENTS["zaulek"],
  "lod2_vertices": [1467477, 1468065], "lod2": [-275.4, 1098.8, -228.8, 1136.8],
  "p": [-266.6, 1104.2, -237.8, 1103.5, -249.0, 1128.9, -249.4, 1129.5, -249.7, 1129.9,
        -250.1, 1130.1, -250.6, 1130.3, -251.1, 1130.4, -256.0, 1131.1, -256.8, 1131.1,
        -257.4, 1131.0, -258.0, 1130.7, -258.4, 1130.3, -258.7, 1130.0, -259.0, 1129.4,
        -259.2, 1128.9]},
 {"id": "b4110", "name": "IPC Business Centre, south wing", "rule": "b",
  **OFFICE_PARENTS["ipc"],
  "lod2_vertices": [1406328, 1407255], "lod2": [-759.4, 1214.6, -716.1, 1246.2],
  "p": [-738.4, 1215.5, -738.6, 1218.6, -739.1, 1223.7, -732.1, 1224.2, -728.7, 1224.4,
        -729.2, 1233.6, -730.0, 1245.9, -744.8, 1244.9, -744.8, 1245.1, -751.1, 1244.5,
        -751.1, 1244.2, -751.0, 1243.1, -750.8, 1240.5, -750.3, 1235.9, -755.3, 1235.5,
        -757.9, 1235.3, -759.2, 1235.2, -759.4, 1235.2, -759.1, 1229.4, -758.9, 1229.4,
        -758.0, 1217.4, -750.3, 1217.9, -750.1, 1214.8]},
 {"id": "b4111", "name": "IPC Business Centre, north wing", "rule": "a",
  **OFFICE_PARENTS["ipc"],
  "lod2_vertices": [1351605, 1352349], "lod2": [-752.5, 1166.4, -727.4, 1205.5],
  "p": [-751.7, 1174.5, -752.2, 1174.6, -752.4, 1170.8, -751.9, 1170.7, -750.3, 1170.6,
        -748.9, 1170.5, -749.1, 1168.9, -749.2, 1167.4, -749.2, 1166.9, -745.0, 1166.5,
        -744.6, 1170.0, -741.0, 1169.7, -740.6, 1173.2, -737.1, 1173.0, -736.7, 1178.4,
        -735.9, 1188.3, -732.2, 1188.0, -731.7, 1194.0, -735.5, 1194.4, -735.1, 1201.7,
        -735.1, 1201.9, -735.9, 1201.9, -736.2, 1204.9, -738.9, 1205.1, -739.0, 1205.5,
        -743.8, 1205.2, -743.8, 1204.6, -744.9, 1204.5, -744.9, 1203.9, -746.1, 1203.9,
        -746.1, 1203.8, -746.4, 1199.3, -747.6, 1199.4, -748.5, 1188.7, -749.6, 1188.7,
        -750.3, 1181.6, -750.4, 1181.6, -750.5, 1181.6, -750.5, 1181.6, -751.0, 1181.6,
        -751.6, 1174.5]},
 {"id": "b10937", "name": "Vibe", "rule": "a",
  **OFFICE_PARENTS["vibe"],
  "p": [-2581.2, 720.7, -2575.9, 730.5, -2575.6, 730.6, -2575.2, 730.8, -2574.8, 731.1,
        -2574.6, 731.6, -2574.6, 732.1, -2574.8, 732.5, -2572.6, 736.8, -2578.0, 739.7,
        -2576.0, 743.4, -2573.6, 747.9, -2575.1, 748.7, -2579.5, 751.2, -2580.7, 751.9,
        -2594.6, 760.0, -2601.1, 748.0, -2604.0, 749.5, -2608.0, 742.0, -2597.1, 736.2,
        -2600.0, 730.9]},
 {"id": "b10938", "name": "Vibe", "rule": "a",
  **OFFICE_PARENTS["vibe"],
  "p": [-2600.0, 730.9, -2600.5, 731.1, -2601.0, 730.3, -2600.8, 730.3, -2600.9, 730.1,
        -2602.1, 728.0, -2609.3, 714.6, -2612.7, 708.2, -2593.5, 697.9, -2581.2, 720.7]},
 {"id": "b11849", "name": "Vibe", "rule": "a",
  **OFFICE_PARENTS["vibe"],
  "p": [-2578.0, 739.7, -2576.0, 743.4, -2573.6, 747.9, -2575.1, 748.7, -2576.7, 745.7,
        -2576.3, 745.4, -2576.1, 745.0, -2575.9, 744.5, -2576.0, 744.0, -2576.2, 743.5,
        -2576.5, 743.2, -2577.0, 742.9, -2577.5, 742.9, -2577.9, 742.9, -2578.2, 743.0,
        -2579.5, 740.5]},
 {"id": "b11850", "name": "Vibe", "rule": "a",
  **OFFICE_PARENTS["vibe"],
  "p": [-2593.5, 697.9, -2591.2, 696.6, -2578.9, 719.4, -2581.2, 720.7]},
 {"id": "b11851", "name": "Vibe", "rule": "a",
  **OFFICE_PARENTS["vibe"],
  "p": [-2581.2, 720.7, -2578.9, 719.4, -2573.1, 730.2, -2570.2, 735.5, -2572.6, 736.8,
        -2574.8, 732.5, -2574.6, 732.1, -2574.6, 731.6, -2574.8, 731.1, -2575.2, 730.8,
        -2575.6, 730.6, -2575.9, 730.5]},
 {"id": "b11852", "name": "Vibe", "rule": "a",
  **OFFICE_PARENTS["vibe"],
  "p": [-2600.0, 730.9, -2597.1, 736.2, -2608.0, 742.0, -2604.0, 749.5, -2601.1, 748.0,
        -2594.6, 760.0, -2597.5, 761.5, -2598.4, 762.0, -2599.7, 762.8, -2611.2, 741.1,
        -2613.0, 737.7, -2611.6, 737.0, -2600.5, 731.1]},
 {"id": "b12556", "name": "Aleje Jerozolimskie 133A, office wing", "rule": "c",
  "district": "jerozolimskie_west",
  "source": "https://www.urbanity.pl/mazowieckie/warszawa/hdi-asekuracja%2Cb6359",
  "lod2_vertices": [484053, 484332], "lod2": [-2701.7, 1181.7, -2657.6, 1220.7],
  "p": [-2668.6, 1181.7, -2662.2, 1195.8, -2657.6, 1205.9, -2664.5, 1209.0, -2669.1,
        1198.9, -2695.2, 1210.8, -2701.7, 1196.6, -2700.0, 1195.8, -2697.5, 1194.7,
        -2696.2, 1194.1, -2690.2, 1191.4, -2674.3, 1184.2]},
]

out = {
 "_about": "House types (docs/design/house-types.md, PR 1). zones: first match wins; mix = type weights inside the zone. "
           "Zone outlines are boxes drawn from Warsaw's building history (lat/lon to map metres like tools/bake_osm.py), "
           "not yet photo-checked (phase 4). types: rhythm = the roof dress class (0 generic, 1 tenement chimneys, 2 slab, 3 office coping), "
           "facade = the drawn facade (tools/house_zones.py FACADE, copied into building.gdshader), "
           "4 old_town is drawn by its own street list (map_builder _tenement_facades), never picked by a zone; "
           "16 low_house is never in a mix: HouseTypes.low_type gives it to low houses, sheds, garages and low schools, a zone's low = their wall colours by kind; "
           "family = what floor height and shape can tell (prewar, postwar, office), walls = sRGB palette.",
 "floor_prewar": 3.6, "floor_postwar": 3.05,
 "default_mix": {"1": 5, "9": 3, "13": 2},
 "family_default": {"prewar": "1", "postwar": "9", "office": "11"},
 "keep_look": [{"at": at, "about": a} for at, a in KEEP_LOOK],
 "modern_offices": MODERN_OFFICES,
 "modern_office_districts": MODERN_OFFICE_DISTRICTS,
 "modern_office_name": MODERN_OFFICE_NAME,
 "types": TYPES,
 "zones": [{"id": i, "about": a, "p": p, "mix": m, "grey_override": True, "parked": PARKED.get(i, 1.0),
            **({"low": LOW[i]} if i in LOW else {})} for i, a, p, m in Z],
}
try:
    out["districts"] = house_wall_roles.bake(
        json.loads((GAME / "map/centrum.json").read_text()),
        json.loads((GAME / "data/courts.json").read_text()),
    )
except ValueError as error:
    sys.exit(f"house_zones: FAIL: {error}")
data_path = GAME / "data/house_types.json"
catalogue = json.dumps(out, ensure_ascii=False, indent="\t") + "\n"
if sys.argv[1:] == ["--check"]:
    if data_path.read_text() != catalogue:
        sys.exit("house_zones: FAIL: house_types.json is stale (run tools/house_zones.py)")
    print("house_zones: OK")
    sys.exit(0)
data_path.write_text(catalogue, encoding="utf-8")

def shader_block():
	"""building.gdshader's const rows, between the HOUSE_TYPES markers (check_house_types compares)."""
	lines = ["// HOUSE_TYPES_BEGIN (written by tools/house_zones.py from FACADE; do not edit by hand)"]
	for i, name in enumerate("ABCDN"):
		rows = ", ".join("vec4(%s)" % ", ".join("%g" % v for v in FACADE[str(t or 16)][i * 4:i * 4 + 4]) for t in range(16))
		lines.append("const vec4 HOUSE_%s[16] = vec4[16](%s);" % (name, rows))
	lines.append("// HOUSE_TYPES_END")
	return "\n".join(lines)

sh = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game', 'shaders', 'building.gdshader')
code = open(sh, encoding='utf-8').read()
a, b = code.find("// HOUSE_TYPES_BEGIN"), code.find("// HOUSE_TYPES_END")
if a >= 0 and b > a:
	code = code[:a] + shader_block() + code[b + len("// HOUSE_TYPES_END"):]
	open(sh, 'w', encoding='utf-8').write(code)
else:
	print("house_zones: no HOUSE_TYPES markers in building.gdshader")
