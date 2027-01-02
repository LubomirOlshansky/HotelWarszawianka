extends SceneTree
## The museum and Plac Piłsudskiego loop (2026-10-31): the landmarks built in code at Muzeum
## Narodowe and on Plac Piłsudskiego's edges, checked headless from the committed map data alone
## (map/centrum.json; no terrain, LoD2 or sectors needed, so it runs in CI too):
##   - each site is found (muzeum, europejski, grob), and the museum is a model now, not a skin;
##   - what each replaces is dropped (the museum's OpenStreetMap outline, the LoD2 model's centre
##     in its forecourt, Hotel Europejski's outline, the Tomb's tiny 3D parts) and what stands
##     next to it is kept (the museum's garages, the papal cross, the Metropolitan's parts);
##   - built alone (`landmarks.gd`, a stub map with flat ground), its triangles are within
##     BUDGET, every one carries a landmark material code (UV2.x >= 2: the city's one building
##     material, so no draw call of its own), lies within the site's box + SITE_REACH (so a
##     sector that builds the site keeps all of it), and it adds car walls and tap cells;
##   - its tap ID resolves to its info card, with a name and Polish and English lines of at most 70 characters.
## Plac Piłsudskiego, part 2 (2026-10-31): the Metropolitan (a model now, not the fin skin) and
## Hotel Wiktoria (the 1976 hotel on Królewska, under a parody name: no card says the real one)
## the same way; the Królewska edge's skins (Dom bez Kantów, the Departament, the unnamed block on
## the square's south-east corner) are found and give the buildings under them their stone, and
## the unnamed one has no card (so it isn't on the picking grid).
## Overlaps: no street block, photo-front house or other site may stand inside a landmark's outline
## (two models of one building) beyond DRESSES_BLOCK and NESTED (2026-11-26).
## Prints a line per site, then `check_sites: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_sites.gd
## `--index=PATH` checks a sector split made in a scratch directory.

const Landmarks := preload("res://scripts/landmarks.gd")
const FirstScene := preload("res://scripts/first_scene.gd")
const Elektoralna := preload("res://scripts/landmarks/elektoralna.gd")
const AlejeOffices := preload("res://scripts/landmarks/aleje_offices.gd")
const NowogrodzkaOffices := preload("res://scripts/landmarks/nowogrodzka_offices.gd")
const MarszalkowskaSlabs := preload("res://scripts/landmarks/marszalkowska_slabs.gd")
const Mdm := preload("res://scripts/landmarks/mdm.gd")
const Florianska := preload("res://scripts/landmarks/florianska.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const Fakes := preload("res://tools/fakes.gd")
const MlotekLights := preload("res://scripts/mlotek_lights.gd")
const Railway := preload("res://scripts/landmarks/railway.gd")
const TrendJob := preload("res://scripts/trend_job.gd")
## The baseline held 1,503 keys on 2026-12-14; fewer than this many means the file was cut, not that sites went.
const MIN_BASELINE_KEYS := 1000
## The two offices replace specific mapped volumes and their measured LoD2 runs.
const ALEJE_OFFICES := {
	"wolf_marszalkowska": [8041, 8048, 8040, 8049, 8047, 8046],
	"pko_marszalkowska": [8050, 8052, 8042, 8043, 8054, 8055, 8051, 8053, 8056],
}
## Each row pairs the measured LoD2 run centre with the map footprints it replaces.
const NOWOGRODZKA_OFFICES := {
	"roma_office": [Vector2(-1066.65, 720.36), 750],
	"nowogrodzka_urzad": [Vector2(-1126.47, 670.57), 1517],
	"nowogrodzka_palac": [Vector2(-893.72, 679.42), 12787, 8044, 8045],
}
## The mapped parts surveyed for the western Nowogrodzka street set, including its court wings.
const WESTERN_FRONT_PARTS := [
	12634, 9184, 9185, 9183, 9187, 12635, 9182, 12870,
	8165, 8072, 8106, 8101, 8119, 8108, 8060, 8073, 8099, 8100, 8103, 8104, 8012,
	1526, 1518, 1522, 1519, 1524, 8023, 8025, 1534, 1539, 1527,
]
const MARSZALKOWSKA_SITES := ["marszalkowska_87", "marszalkowska_85", "wspolna_47"]
## The Wspólna survey leaves four footprints with their existing whole-building owners.
const WSPOLNA_FRONT_PARTS := [
	1568, 1565, 1574, 1564, 1551, 1552, 1554, 1550, 1555, 1558, 1562,
	12638, 1566, 8675, 8667, 8679, 8686, 8668,
	1572, 1571, 1569, 74, 1570, 1563, 1573, 8689,
	1530, 1529, 12636, 1528, 1536, 1540, 1531,
	1557, 1546, 1547, 1559, 2104, 2103, 5508, 1491,
]
## Triangles a site may hold (the museum and Plac loop's own models).
const BUDGET := {
	"dtc": 52000,
	"wiecha": 7500,
	"scena_relax": 600,
		"marsz138": 6500,
		"marsz140": 11399,  # Round 2 frontage: 10,857 measured, with up to 5% headroom.
		"wolf_marszalkowska": 5000, "pko_marszalkowska": 5000,
		"poznanska_office": 2600,
		"marszalkowska_87": 6000, "marszalkowska_85": 6000, "wspolna_47": 4500,
		"bulwar_kopernik": 7000, "statki_powisle": 7000,
		"bulwar_stone_a": 9000, "bulwar_stone_b": 9000,
		"grzybowska63": 2150, "platinum_a": 1800, "platinum_b": 1800, "jm": 1350,
		# The Aleje north front for the time-and-weather reel (2026-12-13).
		"aleje2": 3350, "aleje4": 2150, "aleje4a": 1600, "sowa": 2300, "jerozolimskie6": 1700,
		"nordic_park": 3000,
		"plac3krzyzy_crosses": 520, "nepomuk": 1100, "aleksander": 3300,
		# Frascati and Wiejska, from the pre-build site specs.
		"frascati_3": 2300, "frascati_4": 1900, "frascati_6": 1350,
		"frascati_8_10": 1900, "frascati_8_10a": 1400, "frascati_12": 2450,
		"frascati_14": 1250, "nullo_13": 1600, "konopnickiej_3": 1600,
		"konopnickiej_5": 2000, "wiejska_12": 1300, "wiejska_12a": 1950,
		"wiejska_14": 2200, "sejm_fr_front_wing": 1250, "wiejska_10": 2850,
		"frascati_gate_north": 330, "frascati_gate_south": 330, "willa_pniewskiego": 2400,
		"m1": 3000, "m2": 2700, "m3": 2280, "m4": 2800, "m5": 2850,  # Row 230
		"m6": 2650, "m8": 2800, "m9": 1980, "m10": 2930,  # Row 231 spec budgets.
		"m11": 1900, "m12": 1300, "m13": 1900, "m14": 1600, "m15": 1600,  # Row 232 pre-build budgets
		"m16": 1800, "m17": 1450, "m18": 750, "m19": 1650, "m20": 4700,  # Row 233 spec budgets.
		"m21": 750, "m22": 2800, "m23": 2400, "m24": 16500, "m25": 1700,  # Row 234 spec budgets
		"m26": 1275, "m28": 1150, "m29": 900, "m30": 1375,  # Row 235 spec budgets
		"m31": 2500, "m32": 2250, "m33": 3000, "m34": 2200, "m35": 1500,  # Row 236 spec budgets.
		"m37": 1750, "m38": 800, "m39": 2950, "m40": 2550,  # Row 237 spec budgets.
		"swedecenter": 2300, "collegium_anatomicum": 3000, "park_avenue": 2200,  # Row 206
		"astoria": 3000, "centrum_jasna": 2000, "hotel_mazowiecki": 1325,  # Row 207
		"motel_one": 2500, "holiday_inn": 2450, "wise_point": 2200, "life_building": 2300,  # Row 208
		"wk_blocks_a": 15200, "wk_blocks_b": 15300, "bulwar_plac": 8500, "wk_back_a": 1160, "wk_back_b": 3480, "wk_back_c": 1500, "wk_back_d": 780, "wk_back_e": 2900,  # Wybrzeże blocks: blocks_a re-measured 3416 with the roof plant (2026-12-11), +20 %
		"lilpopow_warecka": 2075, "rezydencja_warecka": 1800, "arkada": 1480,  # Row 209
		"biurowiec_sklepienie": 1450, "prokuratura_praga": 1250, "kamienica_rozyckiego": 1250,
		"helvetia": 2650, "zus_senatorska": 2650, "mbpr": 3000,  # Row 210, Phase 1 spec budgets.
		"resort": 2200,  # Bielańska 1 modernist bar pavilion (docs/landmarks/specs/resort.md).
		"bank_marszalkowska": 3000,
		"ibis_stare_miasto": 2650,  # Row 211
		"warsaw_towers": 1825, "dworzec_gdanski": 6234,  # Warszawa Gdańska L3, 5195 + 20%
		"palac_lubomirskich": 2950, "kamienica_krasinskich": 3000,  # Row 214 spec budgets
		"concept_tower": 2775, "kolmex_prime": 2700,  # Row 215 spec budgets
		"mpwik": 1450,  # Row 218 spec budget
		"dom_schichta": 8100,
		"dom_dziennikarza": 1400, "allegro": 3000, "katakumby": 800,  # Row 219 spec budgets
		"fort_legionow": 1050, "zoo_sloniarnia": 1050, "zoo_ptaszarnia": 900,
		"zoo_malpy": 820, "zoo_akwarium": 450, "zoo_zabinscy": 450,  # Row 220 pre-build specs
		"gis": 1525, "poczta_praga": 1750, "urzad_marszalkowski": 2475,  # Row 221 spec budgets
		"arte_praga": 2700, "burke": 400, "medyczna": 950,
		"pomnik_reagana": 240,
		"pomnik_dmowskiego": 280,
		"pomnik_roweckiego": 190,
		"pomnik_paderewskiego": 290,
		"pomnik_korfantego": 420,
		"pomnik_daszynskiego": 280,
		"pomnik_kosciuszki": 740,
		"pomnik_solidarnosci": 320,
		"memorial_wolnego_slowa": 170,
		"plac_zamkowy_north": 5000,
		# deski 2900 -> 3100 (2026-12-19 DESKA garden): mesh cage, swan-neck lamps, clubhouse stair; 0 extra draws
		"deski": 3100, "plaza_przystan": 1850,
		"port_majami": 4200,
		"port_wtw": 1400,
		"port_boatyard": 1800,
		"zaglebie_row": 4800, "femina_corner": 7600, "nowolipie17b": 2250,
		"dziennikarstwa": 1650, "artes_liberales": 1350,
		"kamienica_muranow": 2600,
		"pasaz_muranow": 1250,
		"plywalnia_foka": 570,
		"impan": 2000,
		"wydzial_pedagogiczny": 2100,
		"biblioteka_publiczna_sc": 2050,
		"neofilologii": 1900,
		"socjologii": 950,
		"centrum_informatyczne_uw": 1320,
		"ethos": 3000,
		"nautilus": 2500,
		"nbp_centrala": 6200,  # 2026-12-22 exception, docs/landmarks/specs/nbp_centrala.md section 7
		"min_aktywow": 3000,
		"min_funduszy": 4400,
		"cyfryzacja": 3000,  # Row 45, spec min_cyfryzacji: signed shell, facades and night kit.
		"auditorium_maximum": 2750,
		"radisson_coll": 2800,
		"atelier": 2950,
		"muzeum_niepodleglosci": 5000,
		"muzeum_etnograficzne": 4400,
		"crown_square": 4000, "crown_tower": 4000, "crown_point": 4000,
		"wola_center": 5500, "v_tower": 4300,
		"sienna_center": 3000, "feniks": 2250,
		"klif": 2900,
		"jer85": 2650,
		"jer87": 2650,
		"jer91": 2900,
		"kemal": 2700,
		"prosta_office": 3000,
		"zegar": 1650,
		"sanepid": 1550,
		"kai": 1375,
		"komuna_warszawa": 1400,
		"muzeum_zoologii": 1220,
		"pod_strzelcem": 2980,
		"instytut_pileckiego": 1300,
		"moxy_city": 2125,
		"ibis_styles_city": 1550,
		"tyszkiewicz_potocki": 1950,
		"mniszchow": 5600,
		"church_reformowany": 8000,
		"grodzicki": 2000,
		"boduen": 2400,
		"rostkowski": 3000,
		"prima_court": 1375,
		"krongold": 2850,
		"wsa": 1550,
		"hoserow": 5910,
		"wcc": 2100,
		"pw_elektrotechniki": 2400,
		"pw_fizyki": 2800,
		"nowa_kreslarnia": 2550,
		"pw_mechaniki": 1550,
		"pw_lotniczy": 1625,
		"pw_nowy_lotniczy": 1250,
		"pw_aerodynamiki": 1300,
		"przezdziecki": 1500,
		"bibl_krasinskich": 1200,
		"bbn": 600,
		"pth_higieniczne": 3750,
		"solec_residence": 2850,
		"gfk_polonia": 2500,
		"pod_gryfami": 1900,
		"indigo": 1950,
		"brzozowski": 1450,
		"metropoint": 2200,
		"pauza_ochota": 2450,
		"polityka_bldg": 1600,
		"znp": 2150,
		"carpathia": 1500,
		"bfg": 1900,
		"dsp": 2100,
		"rez_symfonia": 2900,
		"symfonia": 1300,
		"stacja_dializ": 1450,
		"pracownia_sztuk": 740,
		"usc_praga": 1290,
		"desa_unicum": 600,
		"vizja_park": 1900,
		"intraco_prime": 1750,
		"rez_foksal": 2700,
		"restaura_gorskiego": 3000,
		"mokotowska_square": 3000,
		"stratos": 1900,
		"norway_house": 2200,
		"rpo": 1400,
		"radziwillowa": 1350,
		"sad_rejonowy_ogrodowa": 1450,
		"nobu_hotel": 2550,
		"sww": 1200,
		"teppera_duckerta": 2175,
		"villa_bogoria": 2300,
		"bagienski": 2075,
		"tvp_powstancow": 2400,
		"nsa": 3900,
		"pw_elektroniki": 2990,
		"itb": 1580,
		"szkola_biznesu": 1400,
		"kancelaria_wum": 775,
		"klinika_dermatologiczna": 2200,
		"stolowka_pw": 770,
		"bazar_polna": 640,
		"polna_corner": 2850,
		"ambasada_wloch": 1925,
		"brain_embassy": 1875,
		"dom_technika": 2075,
		"nowa_dziekanka": 1300,
		"dziekanka": 1150,
		"departament_mecenatu": 1300,
		"bialy_palacyk": 1375,
		"rezydencja_orlowicza": 2700,
		"urzad_telekom": 2800,
		"cst": 2450,
		"roma_office": 5000, "nowogrodzka_urzad": 5000, "nowogrodzka_palac": 5000,
		"dom_katolicki_roma": 2650,
		"pasaz_saski": 2650,
		"saski_park": 2700,
		"grzybowska_park": 2800,
		"min_nauki": 3000,
		"kiersnowska": 2750,
		"architektura": 2800,
		"srodmiescie": 3000, "lussi": 135,
		"inz_srodowiska": 2400,
		"krakowiacy": 1450,
		"dom_oficerski": 1800,
		"breslauer": 1400,
		"ncs": 800, "padel_blonia": 1550, "wschodnia_podm": 780,
		"torwar2": 1150,
		"ibis_styles": 1900,
		"ibis_budget": 2200,
		"atrium2": 3000, "mlt_west": 2400, "pereca": 3000,
		"dosir": 1200, "szpital_praski": 3000,
		"nik": 5000, "hotel_saski": 7200, "palac_blekitny": 5600, "city_gate": 3500, "meridian": 3500, "oxygen": 3500, "muzeum": 7600, "europejski": 9900, "grob": 600, "metropolitan": 8000, "wiktoria": 6800,
		"hotel_kasztel": 400, "hotel_canaletto": 400, "hotel_starowka": 400, "polonia": 1700, "ujazdowski": 7600, "ujazdowski_lab": 1500, "sobieski": 1500,
		"palac_pod_blacha": 3650, "biblioteka_krolewska": 1150,
		"zamek": 24500, "arkady": 2400, "kino_muranow": 16000, "intraco": 3000, "dekalog_estate": 18000, "inflancka_pools": 1409, "zamkowy": 8300,
		"gpxz": 14000, "centrum_praha": 2300, "targowa33a": 3000, "rainbow_center": 2500, "pod_sowami": 3500,
		"manufaktura_praska": 5000, "na_okrzei": 3500, "polskie_radio": 3000,
		"dom_poselski": 5000, "stary_dom_poselski": 7000,
		"rembielinskiego": 2800, "willa_raua": 2000, "dziewulskich": 1600, "pod_karczochem": 2800,
		"ambasada_wegier": 2800, "leszczynskich": 2800, "szelechowa": 2800, "wielopolskich": 2400,
		"ministerstwo_sprawiedliwosci": 5000, "witos": 700, "pomnik_ak": 1300,
		"kancelaria_senatu": 4500, "wolf_nullo": 3000, "karskich": 4500, "lindelfelda": 5500,
		"prymasowski": 7000, "jablonowskich": 7500,
		"dom_pod_krolami": 2200, "palac_blanka": 2250,
		"paca": 9000, "chodkiewicz": 4500,
		"petyskus": 2350, "reduta_bp": 1450, "puro_hotel": 2200,
		"urzad_miar": 8000,
		"mik": 1550, "kamienica_osnosa": 2150,
		"strzelnica_legia": 205,
		"wiselka": 850,
		"bursa_salezjanska": 2420,
		"graniczna_a": 2800,
		"graniczna_b": 2750,
		"dom_studencki_4": 1550,
		"bursa_6": 1700,
		"sp_210": 1750,
		"mercure_grand": 3800, "mercure_centrum": 2450,
		"pge_hq": 1850, "centrum_gieldowe": 2750,
		# Row 203
		"atrium_centrum": 2100, "atrium_plaza": 2050, "deloitte_house": 1800,
		# Row 204
		"ministerstwo_rozwoju": 3650, "urzad_miasta": 1900, "uokik": 2475,
		# Row 205
		"opera_kameralna": 2232, "central_point": 2500, "igrek": 2490,
		"kam_brenkina": 1480, "kam_trachtenberga": 825,
		"jp2_wschod": 7600,
		"biskupow_krakowskich": 5500, "branickich": 6500, "szaniawski": 2500, "mlodziejowski": 7000, "senatorska_srebrny": 6500, "archiwum_agad": 8500, "gmach_chemii": 7500, "itc": 5500}  # 8,500: the Kilińskiego wing joined archiwum_agad (spec). itc raised to 5500 for 3D Tiles courtyard industrial hall and skylight strips
## Kept skins: key -> a point in a building the skin must cover.
const SKINNED := {"foksal": Vector2(-161.4, 60.1)}
## Words no card may hold (the hotel's real brand and name).
const DENY := ["sofitel", "victoria"]
const MAX_LINE := 70

var problems: Array[String] = []
var sector_index: Dictionary = {}


## A stand-in for the city's building surface: keeps what the landmark emits.
class Recorder:
	var pos := PackedVector3Array()
	var codes := PackedFloat32Array()
	var colours := PackedColorArray()
	var record_colours := false
	var _uv2 := Vector2.ZERO
	var _colour := Color.WHITE

	func set_color(c: Color) -> void:
		_colour = c

	func set_normal(_n: Vector3) -> void:
		pass

	func set_uv(_uv: Vector2) -> void:
		pass

	func set_uv2(uv2: Vector2) -> void:
		_uv2 = uv2

	func add_vertex(p: Vector3) -> void:
		pos.append(p)
		codes.append(_uv2.x)
		if record_colours:
			colours.append(_colour)


func _initialize() -> void:
	var text := FileAccess.get_file_as_string("res://map/centrum.json")
	var data: Variant = JSON.parse_string(text)
	if not data is Dictionary:
		print("check_sites: 1 problem\n  map/centrum.json missing or unreadable")
		quit(1)
		return
	var map := Fakes.BuilderMap.new()
	var bounds: Array = data.get("bounds", [-3200.0, -2200.0, 3200.0, 2200.0])
	map._roof_x0 = float(bounds[0])
	map._roof_z0 = float(bounds[1])
	map._roof_nx = ceili((float(bounds[2]) - float(bounds[0])) / map.ROOF_CELL)
	map._roof_nz = ceili((float(bounds[3]) - float(bounds[1])) / map.ROOF_CELL)
	var marks = Landmarks.new(map, data)
	var index_path := "res://map/index.json"
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--index="):
			index_path = arg.trim_prefix("--index=")
	var index: Variant = JSON.parse_string(FileAccess.get_file_as_string(index_path)) if FileAccess.file_exists(index_path) else null
	if index is Dictionary:
		sector_index = index
	elif index_path != "res://map/index.json":
		problems.append("cannot read the requested sector index")
	var streamed: Variant = null
	if not sector_index.is_empty():
		var parts := {"buildings": sector_index.get("site_parts", []), "steps": sector_index.get("steps_wide", []),
				"kladka": sector_index.get("kladka", {})}
		for k: String in ["landmarks", "towers", "areas", "platforms"]:
			parts[k] = sector_index.get(k, [])
		streamed = Landmarks.new(map, parts)
	_check_zones(marks, data)
	_check_aleje_offices(marks, map, data)
	_check_nowogrodzka_offices(marks, map, data, streamed)
	_check_marszalkowska_sites(marks, map, data)
	_check_marsz138_ownership(marks)
	_check_marsz140_ownership(marks, data)
	if streamed != null:
		_check_marsz138_ownership(streamed)
		_check_marsz140_ownership(streamed, data)
	_check_aleje_pick_join(marks, map)
	for key: String in BUDGET:
		_check_site(marks, map, key)
	_check_wyzwolenia_piers(marks, map)
	_check_mlotek_panes(marks)
	_check_prosta28_gate(marks, map)
	_check_skins(marks, data)
	_check_block_overlaps(marks)
	_check_boats(marks, data)
	_check_twin_starts(marks, data, streamed)
	_check_street_set("nowogrodzka_zachod", WESTERN_FRONT_PARTS, data,
			marks if streamed == null else streamed, map, "runtime" if streamed == null else "streamed")
	_check_street_set("wspolna", WSPOLNA_FRONT_PARTS, data, marks, map, "runtime")
	if streamed != null:
		_check_street_set("wspolna", WSPOLNA_FRONT_PARTS, data, streamed, map, "streamed")
	# The low court garage has its own LoD2 roof beside Wspólna's new wings.
	var wspolna_garage := Vector2(-1006.43, 897.76)
	if marks.replaces(wspolna_garage) or (streamed != null and streamed.replaces(wspolna_garage)):
		problems.append("wspolna: the court garage next to 1558 would lose its LoD2 roof")
	_check_roof_props(marks, data, map)
	_check_baseline(marks)
	_check_address_anchors(marks)
	map.free()
	if problems.is_empty():
		print("check_sites: OK")
		quit(0)
	else:
		print("check_sites: %d problems" % problems.size())
		for p in problems:
			print("  " + p)
		quit(1)


## Modelled houses never get lost (F, 2026-12-14, ADR-0041): game/data/site_keys.txt lists every
## site key that has ever been committed; a key that leaves the code must be in site_retired.json
## with a reason (replaced by KEY, or removed and who decided). New keys are not a failure; the
## note says how many are unlisted. `-- --baseline-add` appends them (run it in the PR that adds sites).
func _check_baseline(marks) -> void:
	var now := {}
	for s: Dictionary in marks.sites:
		now[s["key"]] = true
	var path := "res://data/site_keys.txt"
	var listed: PackedStringArray = []
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		if not line.strip_edges().is_empty():
			listed.append(line.strip_edges())
	var retired: Dictionary = {}
	var rj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/site_retired.json"))
	if rj is Dictionary:
		retired = (rj as Dictionary).get("retired", {})
	_expect_ok(listed.size() >= MIN_BASELINE_KEYS, "site_keys.txt is read (%d keys)" % listed.size())
	var known := {}
	for k in listed:
		known[k] = true
		if not now.has(k) and not retired.has(k):
			problems.append("site '%s' is gone from the code and not in data/site_retired.json (a modelled house was lost: restore it, or add it there with the reason)" % k)
	for k: String in retired:
		if now.has(k):
			problems.append("site_retired.json lists '%s' but it is a site again: remove the row" % k)
		if str(retired[k]).strip_edges().is_empty():
			problems.append("site_retired.json '%s' has no reason" % k)
	var fresh: PackedStringArray = []
	for k: String in now:
		if not known.has(k):
			fresh.append(k)
	fresh.sort()
	if "--baseline-add" in OS.get_cmdline_user_args() and not fresh.is_empty():
		var all: PackedStringArray = listed.duplicate()
		all.append_array(fresh)
		all.sort()
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string("\n".join(all) + "\n")
		f.close()
		print("check_sites: baseline-add wrote %d new keys" % fresh.size())
	elif not fresh.is_empty():
		print("check_sites: note: %d sites not in site_keys.txt yet (run with -- --baseline-add): %s" % [fresh.size(), ", ".join(fresh.slice(0, 8))])


## Houses that carry a street address stand on that address's parcel (F, 2026-12-18: a reel patch glued
## Apteka Ujazdowska, Al. Ujazdowskie 47, onto Pod Gigantami, Al. Ujazdowskie 24, on the other side of
## the avenue). key -> [x, z, tolerance m, evidence]. The two stand 60 m apart, one each side of the avenue.
const ADDRESS_ANCHORS := {
	"ujazdowskie47": [-80.0, 782.0, 18.0, "Al. Ujazdowskie 47: Street View of June 2026 from the pano at (-46.4, 780.9) looking west shows the door plate 47 and the pharmacy arches here"],
	"gigantami": [-12.0, 776.0, 24.0, "Kamienica Pod Gigantami (Al. Ujazdowskie 24), east side of the avenue, OSM landmark outline"],
}


func _check_address_anchors(marks) -> void:
	var centres := {}
	for key: String in ADDRESS_ANCHORS:
		var found := false
		for s: Dictionary in marks.sites:
			if s["key"] != key:
				continue
			found = true
			var c := _ring_centre(s["zone"])
			centres[key] = c
			var a: Array = ADDRESS_ANCHORS[key]
			var want := Vector2(float(a[0]), float(a[1]))
			_expect_ok(c.distance_to(want) <= float(a[2]),
					"site '%s' centre %.1f, %.1f is %.0f m from its address (%.1f, %.1f; %s)" % [key, c.x, c.y, c.distance_to(want), want.x, want.y, a[3]])
		_expect_ok(found, "address anchor site '%s' does not exist" % key)
	if centres.has("ujazdowskie47") and centres.has("gigantami"):
		_expect_ok((centres["ujazdowskie47"] as Vector2).distance_to(centres["gigantami"]) > 40.0,
				"ujazdowskie47 and gigantami stand on one parcel: they are opposite houses, 60 m apart")


func _expect_ok(cond: bool, msg: String) -> void:
	if not cond:
		problems.append(msg)


## The angled houses share party walls. Picking must follow the footprint across the join.
func _check_aleje_pick_join(marks, map: Node3D) -> void:
	marks.build(Recorder.new(), Rect2(-85, 85, 170, 87))
	var roofs := {
		Vector2(-62.6, 155.8): "sowa",
		Vector2(-35.8, 140.2): "jerozolimskie6",
		Vector2(-20.54, 132.43): "aleje4a",
		Vector2(1.42, 123.83): "aleje4",
		Vector2(42.57, 109.13): "aleje2",
	}
	for at: Vector2 in roofs:
		var x := floori((at.x - map._roof_x0) / map.ROOF_CELL)
		var z := floori((at.y - map._roof_z0) / map.ROOF_CELL)
		var id: int = marks.pick_grid().decode_u16((z * map._roof_nx + x) * 2) - 1
		if id < 0 or id >= marks.info.size() or marks.info[id]["key"] != roofs[at]:
			problems.append("Aleje north front: the roof tap at %s belongs to %s" % [at, roofs[at]])


func _centre(flat: Array) -> Vector2:
	var c := Vector2.ZERO
	for i in range(0, flat.size() - 1, 2):
		c += Vector2(flat[i], flat[i + 1])
	return c / maxf(flat.size() / 2, 1)


func _check_zones(marks, data: Dictionary) -> void:
	# Building 80's vertex mean falls in the court. The neighbouring garage also
	# falls inside the replacement hull, but its own footprint is a keep area.
	var schicht := _ring_centre([marks._pts(data["buildings"][80]["p"])])
	var garage := _ring_centre([marks._pts(data["buildings"][6972]["p"])])
	if not marks.replaces(schicht) or _host_at(marks, schicht, {}).get("key") != "dom_schichta":
		problems.append("dom_schichta: the generic office block would stay")
	if marks.replaces(garage):
		problems.append("dom_schichta: the mapped garage would be dropped")

	# The towers replace their LoD2 runs. The stepped gallery and eastern neighbour stay in LoD2.
	var grzybowska_parts := {
		Vector2(-2581.2, 50.2): "grzybowska63",
		Vector2(-2569.8, 75.3): "grzybowska63",
		Vector2(-2515.4, 79.5): "platinum_a",
		Vector2(-2464.8, 67.45): "platinum_b",
	}
	for at: Vector2 in grzybowska_parts:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != grzybowska_parts[at]:
			problems.append("Grzybowska 61–63: the part at %s belongs to %s" % [at, grzybowska_parts[at]])
	if marks.replaces(Vector2(-2495.35, 64.7)):
		problems.append("Platinum's LoD2 gallery would be dropped")
	if marks.replaces(Vector2(-2430.65, 50.75)):
		problems.append("Platinum's eastern neighbour would be dropped")

	var aleje6_parts := {
		Vector2(-55.2, 145.59): "sowa",  # OSM commercial ring
		Vector2(-52.0, 146.65): "sowa",  # LoD2 podium run
		Vector2(-77.55, 161.4): "sowa",  # lawn annex
		Vector2(-35.85, 140.1): "jerozolimskie6",
	}
	for at: Vector2 in aleje6_parts:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != aleje6_parts[at]:
			problems.append("Aleje 6: the mapped part at %s belongs to %s" % [at, aleje6_parts[at]])
	var aleje_parts := {
		Vector2(-20.54, 132.43): "aleje4a",  # LoD2 runs, west to east
		Vector2(1.42, 123.83): "aleje4",
		Vector2(42.57, 109.13): "aleje2",
		Vector2(48.78, 109.65): "aleje2",
		Vector2(-23.8, 126.6): "aleje4a",  # OSM's concave Smolna outlines
		Vector2(-1.6, 120.1): "aleje4",
	}
	for at: Vector2 in aleje_parts:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != aleje_parts[at]:
			problems.append("Aleje north front: the mapped part at %s belongs to %s" % [at, aleje_parts[at]])
	if marks.replaces(Vector2(56.6, 134.2)):
		problems.append("Aleje 6: the old venue point on the avenue is still claimed")
	var pavilion: Dictionary = _host_at(marks, Vector2(-65.0, 152.0), {})
	var end_block: Dictionary = _host_at(marks, Vector2(-35.85, 140.1), {})
	for a: PackedVector2Array in pavilion.get("zone", []):
		for b: PackedVector2Array in end_block.get("zone", []):
			if not Geometry2D.intersect_polygons(a, b).is_empty():
				problems.append("Aleje 6: pavilion and end block exclusion polygons overlap")

	# Łucka City's low east part (spec lucka_hall.md): its OSM centre and the LoD2 run that hides it are
	# replaced by `lucka`, which holds its outline as `hall`; the school and the office slab are not.
	for at: Vector2 in [Vector2(-2451.0, 240.0), Vector2(-2465.6, 233.7)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "lucka":
			problems.append("lucka: the mapped part at %s would stay or belong to another site" % at)
	for at: Vector2 in [Vector2(-2455.2, 199.1), Vector2(-2422.4, 210.6)]:
		if marks.replaces(at) and _host_at(marks, at, {}).get("key") == "lucka":
			problems.append("lucka: the neighbour at %s is dropped by lucka" % at)
	var lucka: Dictionary = _host_at(marks, Vector2(-2451.0, 240.0), {})
	if (lucka.get("hall", PackedVector2Array()) as PackedVector2Array).size() < 3:
		problems.append("lucka: the site holds no hall ring (the garden podium and stone annexe would not be drawn)")

	# The OSM vertex mean is in the open L. Both that mean and the LoD2 run's
	# bounds centre must be replaced, while the white Al. 3 Maja tenement stays.
	for at: Vector2 in [Vector2(490.93, -53.70), Vector2(482.10, -47.46)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "nordic_park":
			problems.append("nordic_park: the OSM shell or LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(533.0, -57.0), Vector2(529.32, -65.40)]:
		if marks.replaces(at):
			problems.append("nordic_park: the neighbouring tenement at %s would be dropped" % at)
	# LoD2 tests use the bounds centres (map_builder), including the joint in the tree court.
	for at: Vector2 in [Vector2(-712.18, -1595.10), Vector2(-701.02, -1584.54),
			Vector2(-679.03, -1627.47), Vector2(-669.09, -1595.60), Vector2(-657.25, -1608.06),
			Vector2(-681.97, -1584.56), Vector2(-648.14, -1637.44),
			Vector2(-660.56, -1652.65), Vector2(-650.38, -1660.21)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "plac_zamkowy_north":
			problems.append("plac_zamkowy_north: LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(-707.04, -1640.60), Vector2(-717.8, -1608.9),
			Vector2(-741.75, -1656.25), Vector2(-629.43, -1617.06), Vector2(-666.55, -1670.95)]:
		if _host_at(marks, at, {}).get("key") == "plac_zamkowy_north":
			problems.append("plac_zamkowy_north: neighbour at %s would be dropped" % at)
	for entry: Array in [["zamek", Vector2(-635.0, -1556.0)], ["arkady", Vector2(-563.0, -1581.0)],
			["mansjonaria", Vector2(-690.12, -1575.71)]]:
		if _host_at(marks, entry[1], {}).get("key") != entry[0]:
			problems.append("plac_zamkowy_north: %s lost its outline" % entry[0])
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_151852489"):
		problems.append("plac_zamkowy_north: the library street block is missing")
	# The 14 retail partitions and the 17B OSM shell belong to the two whole models.
	for i in range(7127, 7141):
		var at := _centre(data["buildings"][i]["p"])
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "zaglebie_row":
			problems.append("zaglebie_row: retail outline %d is not replaced by its model" % i)
	var flats := _centre(data["buildings"][1421]["p"])
	var lod2_flats := Vector2(-2076.65, -998.0)
	for at: Vector2 in [flats, lod2_flats]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "nowolipie17b":
			problems.append("nowolipie17b: the shell at %s is not replaced by its model" % at)
	# Keep the corners, the second parallel slab and the adjacent service outlines.
	for i: int in [1427, 1429, 6990, 10099]:  # 1279, the corner house, is femina_crossing's
		var at := _centre(data["buildings"][i]["p"])
		if marks.replaces(at) or not _host_at(marks, at, {}).is_empty():
			problems.append("Nowolipie: the neighbouring outline %d would be replaced" % i)
	# sw27 (2026-12-22): the glass block between the north white tower and Poczta Główna is drawn by
	# `tower_white` (its infill); the post office's yard roof, the slab to the south and the next building stay the map's.
	for at: Vector2 in [Vector2(-958.2, -126.1), Vector2(-961.8, -128.9), Vector2(-962.9, -115.2)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "tower_white":
			problems.append("tower_white: the glass block's point %s is not replaced by the site" % at)
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "tower_white" and s.has("infill")):
		problems.append("tower_white: the north tower's site has no infill (the glass block)")
	for at: Vector2 in [Vector2(-942.3, -128.1), Vector2(-948.0, -92.2), Vector2(-921.7, -137.6)]:
		if marks.replaces(at):
			problems.append("tower_white: the neighbour at %s would be replaced" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b7134"):
		problems.append("zaglebie_row: the replaced retail photo front is still a site")
	# Row 84: there is no LoD2 run for the modern flats or the two retail rings.
	# Foka claims both its OSM shell and the pool hall run beside the school.
	var muranow_replacements := {
		Vector2(-2940.02, -1042.98): "kamienica_muranow",
		Vector2(-2252.08, -1115.43): "pasaz_muranow",
		Vector2(-2215.47, -1044.88): "pasaz_muranow",
		Vector2(-3015.66, -1092.18): "plywalnia_foka",
		Vector2(-3022.10, -1089.65): "plywalnia_foka",
	}
	for at: Vector2 in muranow_replacements:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
				or _host_at(marks, at, {}).get("key") != muranow_replacements[at]:
			problems.append("%s: its shell or LoD2 run is not replaced at %s" % [muranow_replacements[at], at])
	var muranow_neighbours := {
		Vector2(-2971.74, -1063.88): "Pawia 69",
		Vector2(-2994.75, -1055.18): "Pawia 71",
		Vector2(-2955.62, -1012.74): "Dzielna 74",
		Vector2(-2267.63, -1094.51): "Nowolipki 19",
		Vector2(-2218.78, -1025.84): "Nowolipie 16",
		Vector2(-2157.00, -944.00): "retail south of Nowolipie",
		Vector2(-2982.31, -1118.76): "the school and its east deck",
	}
	for at: Vector2 in muranow_neighbours:
		if marks.replaces(at):
			problems.append("row 84: %s would be dropped at %s" % [muranow_neighbours[at], at])
	if _host_at(marks, Vector2(-1661.50, -1209.80), {}).get("key") != "kino_muranow":
		problems.append("row 84: Kino Muranów lost its separate cinema site")
	# Row 85: the LoD2 run centres and the OSM vertex means used by the two replacement passes.
	var south_centre := {
		"impan": [Vector2(-625.46, 1372.52), Vector2(-626.94, 1377.37)],
		"wydzial_pedagogiczny": [Vector2(-333.14, 1441.83), Vector2(-336.02, 1443.0)],
		"biblioteka_publiczna_sc": [
			Vector2(-396.54, 1232.03), Vector2(-393.41, 1256.74), Vector2(-395.80, 1284.66),
			Vector2(-368.54, 1264.76), Vector2(-357.42, 1245.16), Vector2(-358.55, 1261.57),
			Vector2(-370.29, 1282.96), Vector2(-398.51, 1284.34), Vector2(-396.00, 1229.50),
			Vector2(-365.58, 1264.41), Vector2(-392.94, 1252.64),
		],
	}
	for key: String in south_centre:
		for at: Vector2 in south_centre[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key", "") != key:
				problems.append("%s: mapped shell or LoD2 run at %s survives its replacement" % [key, at])
	for at: Vector2 in [
		Vector2(-600.75, 1359.9), Vector2(-654.15, 1394.5), Vector2(-657.9, 1365.3),
		Vector2(-365.45, 1410.9), Vector2(-309.8, 1390.75), Vector2(-392.35, 1472.05),
		Vector2(-328.0, 1281.9), Vector2(-324.8, 1259.65), Vector2(-367.6, 1198.7),
	]:
		var owner: String = _host_at(marks, at, {}).get("key", "")
		if south_centre.has(owner):
			problems.append("%s: the neighbouring building at %s would be replaced" % [owner, at])
	if _host_at(marks, Vector2(-600.75, 1359.9), {}).get("key", "") != "mdm":
		problems.append("impan: the northeast neighbour would leave the MDM model")
	for s: Dictionary in marks.sites:
		if s["key"] in ["muzeum", "metropolitan", "dosir", "szpital_praski", "atrium2", "mlt_west", "pereca",
				"cyfryzacja", "radisson_coll", "atelier", "ethos", "nautilus", "architektura",
				"inz_srodowiska", "min_funduszy", "min_aktywow", "mokotowska_square", "stratos",
				"norway_house", "ibis_styles", "ibis_budget", "rpo", "nobu_hotel", "sww",
				"teppera_duckerta", "villa_bogoria", "bagienski", "dom_pod_krolami", "palac_blanka",
				"pod_strzelcem", "instytut_pileckiego", "petyskus", "reduta_bp", "puro_hotel",
				"ambasada_wloch", "brain_embassy", "dom_technika", "nowa_dziekanka", "dziekanka",
				"departament_mecenatu", "bialy_palacyk", "rezydencja_orlowicza",
				"moxy_city", "ibis_styles_city", "tyszkiewicz_potocki", "grodzicki", "mniszchow",
				"boduen", "rostkowski", "krongold", "metropoint", "pauza_ochota", "polityka_bldg",
				"znp", "carpathia", "bfg", "dsp", "mik", "kamienica_osnosa",
				"strzelnica_legia", "wiselka", "bursa_salezjanska"] and s.has("skin"):
			problems.append("%s: still a skin site, not a model" % s["key"])
	var dropped := 0
	var kept := 0
	for bld: Dictionary in data["buildings"]:
		var c := _centre(bld["p"])
		var name := str(bld.get("name", ""))
		var zlota_civic := name == "Zarząd Dróg Miejskich" and c.distance_to(Vector2(-1909, 621)) < 1.0
		if zlota_civic and _host_at(marks, c, {}).get("key") != "sf_zlota_w_1961":
			problems.append("Chmielna: the civic wing lost its Złota west model")
		var architecture_garden := str(bld["kind"]) in ["university", "apartments"] and (
				c.distance_to(Vector2(-720.63, 1322.87)) < 1.0 or c.distance_to(Vector2(-720.98, 1350.86)) < 1.0
				or c.distance_to(Vector2(-744.62, 1360.23)) < 1.0)
		# The museum (its outline round the courtyards), Hotel Europejski, the Tomb's parts.
		var port_outline := c.round() in [Vector2(1404, 687), Vector2(1395, 755), Vector2(1420, 794),
				Vector2(1420, 805), Vector2(1425, 835), Vector2(1429, 825), Vector2(1450, 864),
				Vector2(1456, 890), Vector2(1468, 883)]
		var want_drop := zlota_civic or port_outline or (Rect2(-60, 170, 215, 135).has_point(c) and (bld["p"] as Array).size() > 40) \
				or name in [Landmarks.INFO["lilpopow_warecka"][0], Landmarks.INFO["rezydencja_warecka"][0], Landmarks.INFO["arkada"][0]] \
				or name == "Hotel Europejski" \
				or (Rect2(-871.0, -776.0, 11.0, 15.0).has_point(c) and float(bld["h"]) < 7.0) \
				or (str(bld["c"]) in ["#9cafb3", "#a9adb2"] and Rect2(-870, -1000, 130, 120).has_point(c)) \
				or (str(bld.get("kind", "")) == "roof" and Rect2(-735, -670, 20, 15).has_point(c)) \
				or name in ["Atrium 2", "Mennica Legacy Tower Budynek Zachodni", "Apartamenty Pereca"] \
				or name in ["Biały Pałacyk", "Rezydencja Orłowicza", "Pałac Mniszchów", "Teatr Narodowy"] \
				or name == "Kamienica Bagieńskiego" \
				or name in ["Kamienica pod Gryfami", "Indigo", "Pałac Brzozowskich"] \
				or name in ["Mokotowska Square", "Stratos Office Center", "Norway House"] \
				or name in ["Nobu Hotel Warsaw", "Służba Wywiadu Wojskowego"] \
				or name in ["Pałac Teppera-Dückerta", "Villa Bogoria"] \
				or name in ["Ibis Styles", "Ibis Budget Warszawa Centrum"] \
				or name in ["Moxy Warsaw City", "Ibis Styles Warszawa City"] \
				or name in ["Metropoint Office", "Pauza Ochota", "Polityka"] \
				or name in ["Ministerstwo Aktywów Państwowych", "Ministerstwo Cyfryzacji", "Ethos", "Nautilus"] \
				or name == "Ministerstwo Funduszy i Polityki Regionalnej" \
				or name in ["Zachęta", "Szpitalny Oddział Ratunkowy", "Pałac Prezydencki", "DOSIR \"Prawy Brzeg\"", "Budynek A", "Torwar II"] \
				or name in ["Gmach Architektury", "Gmach Inżynierii Środowiska"] or architecture_garden \
				or name in ["Gmach Mechaniki", "Gmach Lotniczy", "Gmach Nowy Lotniczy", "Gmach Aerodynamiki"] \
				or name in ["Narodowe Centrum Sportu", "Warszawa Wschodnia (podmiejski)"] \
				or name in ["Rezydencja Symfonia", "Symfonia", "Stacja Dializ"] \
				or name in ["Biuro Bezpieczeństwa Narodowego", "Polskie Towarzystwo Higieniczne"] \
				or c.distance_to(Vector2(-380.54, -928.13)) < 0.25 \
				or name in ["Solec Residence", "GfK Polonia"] \
				or name in ["Związek Nauczycielstwa Polskiego", "Carpathia Office House"] \
				or name in ["Pracownia Sztuk Plastycznych", "Urząd Stanu Cywilnego Warszawa Praga-Północ", "Desa Unicum"] \
				or (name == Landmarks.RPO_NAME and c.distance_to(Landmarks.RPO_AT) < 2.0) \
				or name in ["Vizja Park", "Intraco Prime", "Rezydencja Foksal", "Restaura Górskiego"] \
				or name in ["Atelier Residence", "Radisson Collection Hotel"] \
				or name in ["Dom Pod Królami", "Pałac Blanka", "Kamienica \"Pod Strzelcem\"", "Instytut Pileckiego"] \
				or name in ["Kamienica Petyskusa", "Reduta Bank Polski", "PURO Warszawa Stare Miasto"] \
				or name in ["Wydział Neofilologii", "Wydział Socjologii", "Dawne Centrum Informatyczne UW"] \
				or name in ["Mazowiecki Instytut Kultury", "Kamienica Lejba Osnosa"] \
				or name in ["Strzelnica Legia", "Wisełka"] \
				or (str(bld.get("kind", "")) == "garage" and c.distance_to(Vector2(-2120.31, 391.46)) < 0.25) \
				or (name.is_empty() and c.distance_to(Vector2(-1215.11, -228.91)) < 1.0) \
				or (name.is_empty() and (c.distance_to(Vector2(1378, -790.82)) < 0.25 \
						or c.distance_to(Vector2(1955.45, -1874.95)) < 0.25)) \
				or (name == "Kościół Świętej Trójcy" and Rect2(-880, -535, 50, 55).has_point(c))
		var want_keep: bool = (name == "Krzyż Papieski") or (str(bld.get("kind", "")) == "garage" and Rect2(80, 260, 40, 25).has_point(c)) \
				or name in ["Pałac Potockich", "Przychodnia przyszpitalna"] \
				or name in ["Budynek Starej Kotłowni", "Muzeum Politechniki Warszawskiej", "Biuro Legia Sekcja Strzelecka"] \
				or c.distance_to(Vector2(986.0, 135.89)) < 0.25 \
				or c.distance_to(Vector2(983.32, 118.45)) < 0.25 \
				or c.distance_to(Vector2(904.60, 94.64)) < 0.25 \
				or name == "Ambasada Kanady Wydział Wizowy i Imigracji" \
				or name == "Izba Wytrzeźwień" \
				or (name == Landmarks.RPO_NAME and c.distance_to(Landmarks.RPO_AT) >= 2.0) \
				or c.distance_to(Vector2(-3043.17, -1819.11)) < 0.25 \
				or (bld.get("u") == "metro_vent" and c.distance_to(Vector2(-1097.28, 1483.81)) < 1.0) \
				or name in ["Koleje Mazowieckie", "Stacja elektroenergetyczna 110/15 kV „RPZ Warszawa Stadion”"] \
				or c.distance_to(Vector2(-362.27, -1099.72)) < 0.25 \
				or c.distance_to(Vector2(-392.17, -1049.55)) < 0.25 \
				or c.distance_to(Vector2(-427.88, -923.75)) < 0.25 \
				or (name == "Zarząd Dróg Miejskich" and not zlota_civic) \
				or (str(bld.get("kind", "")) == "outbuilding" and Rect2(-735, -610, 25, 15).has_point(c))
		if want_drop:
			dropped += 1
			if marks.keeps_building(bld):
				problems.append("%s at %s is still drawn under a landmark" % [name if name != "" else "a building", c.round()])
		elif want_keep:
			kept += 1
			if not marks.keeps_building(bld):
				problems.append("%s at %s is dropped, but stands outside the landmarks" % [name if name != "" else str(bld.get("kind", "")), c.round()])
	var palace_run := Vector2(-1382.09, -1074.58)  # Senatorska 34, LoD2 run 3250
	if not marks.replaces(palace_run) or _host_at(marks, palace_run, {}).get("key") != "mniszchow":
		problems.append("mniszchow: the palace model must replace its LoD2 run")
	# The museum's LoD2 model is one run round its courtyards: its box's centre is in one.
	if not marks.replaces(Vector2(47.5, 237.5)):
		problems.append("muzeum: a model centred in its east courtyard (the LoD2 run) would stay")
	# The Metropolitan's LoD2 model centres in its courtyard; the hotel's in its plot.
	if not marks.replaces(Landmarks.METRO_COURT):
		problems.append("metropolitan: a model centred in its courtyard (the LoD2 run) would stay")
	if not marks.replaces(Vector2(-720.0, -638.0)):
		problems.append("wiktoria: a model centred in the hotel's plot (the LoD2 run) would stay")
	# The campus runs are L-shaped and their bounds centres are in their gardens.
	for at: Vector2 in [Vector2(-744.11, 1322.06), Vector2(-1099.92, 1479.48)]:
		if not marks.replaces(at):
			problems.append("Politechnika: the LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(-1050.97, 1481.87), Vector2(-749.69, 1380.60)]:
		if marks.replaces(at):
			problems.append("Politechnika: the neighbouring LoD2 run at %s would be dropped" % at)
	# Row 79: the named shells, their attached parts, and the LoD2 bounds centres on both paths.
	var pw_replacements := {
		"pw_elektrotechniki": [Vector2(-1225.37, 1386.81), Vector2(-1203.99, 1386.81),
			Vector2(-1227.22, 1425.15), Vector2(-1215, 1384.7), Vector2(-1229.9, 1425.2)],
		"pw_fizyki": [Vector2(-1142.25, 1386.73), Vector2(-1170.1, 1375.94),
			Vector2(-1142.4, 1388.6), Vector2(-1170, 1376)],
		"nowa_kreslarnia": [Vector2(-1090.82, 1287.13), Vector2(-1088.5, 1288.7),
			Vector2(-1071.9, 1319.0), Vector2(-1091.2, 1329.2)],
	}
	for key: String in pw_replacements:
		for at: Vector2 in pw_replacements[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the shell or full LoD2 run at %s would stay" % [key, at])
	for at: Vector2 in [Vector2(-1249.52, 1428.5), Vector2(-1262, 1382), Vector2(-1232, 1356),
			Vector2(-1234, 1427), Vector2(-1158.95, 1315.55), Vector2(-1169, 1340),
			Vector2(-1108.38, 1249.21), Vector2(-1054, 1255), Vector2(-831, 1667),
			Vector2(-1040, 1708), Vector2(-984, 1666)]:
		if _host_at(marks, at, {}).get("key") in pw_replacements:
			problems.append("Row 79: the campus neighbour at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_b11", "blk_23486005"]):
		problems.append("Row 79: the replaced Elektrotechniki front or Fizyki street block is still a site")
	# Row 94: whole replacement runs and the three buildings on the shared aviation mesh.
	var row94_centres := {
		Vector2(-1087.26, 1459.41): "pw_mechaniki",
		Vector2(-1251.05, 1439.96): "pw_lotniczy",
		Vector2(-1261.70, 1382.19): "pw_nowy_lotniczy",
		Vector2(-1225.46, 1473.76): "pw_aerodynamiki",
	}
	for at: Vector2 in row94_centres:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
				or _host_at(marks, at, {}).get("key") != row94_centres[at]:
			problems.append("row 94: outline or independent LoD2 run not claimed at %s" % at)
	# Nocny Targ (kolejowa spec): the post office shed and the white block's run are kept, and the
	# warehouses under the canopies stay replaced.
	for at: Vector2 in [Vector2(-2622.6, 837.9), Vector2(-2563.2, 817.8), Vector2(-2607.0, 840.8)]:
		if marks.replaces(at):
			problems.append("nocny: the post office shed or white block at %s is replaced" % at)
	for at: Vector2 in [Vector2(-2643.1, 856.0), Vector2(-2669.3, 854.7), Vector2(-2687.8, 879.5), Vector2(-2592.2, 875.3)]:
		if not marks.replaces(at):
			problems.append("nocny: the warehouse at %s is no longer replaced" % at)
	var aviation_run := Vector2(-1249.52, 1428.50)
	var museum_run := Vector2(-1223.39, 1503.12)
	var shed_run := Vector2(-1252.35, 1468.72)
	if marks.replaces(aviation_run) or marks.replaces(museum_run) or marks.replaces(shed_run):
		problems.append("row 94: whole shared run, museum or shed claimed")
	var aviation_cut := false
	for cut: Array in marks.lod2_tops:
		if cut[2] != aviation_run:
			continue
		var ring: PackedVector2Array = cut[0]
		aviation_cut = float(cut[1]) < 0.0
		for at: Vector2 in [Vector2(-1275, 1361), Vector2(-1275, 1436), Vector2(-1228, 1476)]:
			if not Geometry2D.is_point_in_polygon(at, ring):
				problems.append("row 94: visible aviation roof remains in the source mesh at %s" % at)
		for at: Vector2 in [museum_run, shed_run, Vector2(-1227.22, 1425.15)]:
			if Geometry2D.is_point_in_polygon(at, ring):
				problems.append("row 94: clipping reaches a campus neighbour at %s" % at)
	if not aviation_cut:
		problems.append("row 94: missing below-grade aviation cut")
	# LoD2 uses each run's bounds centre, including the one across the hospital's curved street wall.
	for at: Vector2 in [Vector2(803.17, -1771.39), Vector2(347.58, -1947.60), Vector2(260.32, -1907.82)]:
		if not marks.replaces(at):
			problems.append("Praga: the LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(858.58, -1752.24),
			Vector2(365.94, -1915.01), Vector2(376.35, -1903.09)]:
		if marks.replaces(at):
			problems.append("Praga: the neighbouring LoD2 run at %s would be dropped" % at)
	# Holy Trinity's parish house (Solec 61) wraps round the chancel: its LoD2 run's centre sits in the church's
	# chancel, so the site's zone must hold the house's ring, and the run beside it (solec_dom) must stay.
	for at: Vector2 in [Vector2(1055.3, 269.0), Vector2(1058.7, 271.3)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "church_trojca_praga":
			problems.append("Solec: the parish house's LoD2 run at %s would stay" % at)
	for s: Dictionary in marks.sites:
		if s["key"] == "church_trojca_praga" and (s.get("house", PackedVector2Array()) as PackedVector2Array).size() < 3:
			problems.append("Solec: church_trojca_praga has no house ring")
	if marks.replaces(Vector2(1079.7, 297.8)):
		problems.append("Solec: the solec_dom run at (1079.7, 297.8) would be dropped")
	# Row 44: the homes, offices and hospital pavilion each replace one LoD2 run.
	for at: Vector2 in [Vector2(618.14, -1817.88), Vector2(595.98, -1836.91), Vector2(425.03, -1882.46)]:
		if not marks.replaces(at):
			problems.append("Praga row 44: the LoD2 run at %s would stay" % at)
	if marks.replaces(Vector2(600, -1818)):
		problems.append("Symfonia: the shared courtyard would be covered by a replacement zone")
	# West of the shared court and across the hospital's internal drive.
	for at: Vector2 in [Vector2(573.46, -1815.40),
			Vector2(587.97, -1787.76), Vector2(385.52, -1857.15), Vector2(417.62, -1857.85),
			Vector2(417.97, -1918.65)]:
		if marks.replaces(at):
			problems.append("Praga row 44: the neighbouring LoD2 run at %s would be dropped" % at)
	# Finlandzka 10 takes the office, the low wings and stair run. Finlandzka 12 and the flats are not its own (street set rondo_waszyngtona has them).
	for at: Vector2 in [Vector2(1808.64, -339.23), Vector2(1822.21, -339.81),
			Vector2(1794.69, -338.57), Vector2(1808.62, -347.01)]:
		if not marks.replaces(at):
			problems.append("pracownia_sztuk: the LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(1802.83, -358.52), Vector2(1850.43, -344.92),
			Vector2(1801.96, -311.70), Vector2(1845.25, -299.33), Vector2(1836.57, -341.72)]:
		if _host_at(marks, at, {}).get("key") == "pracownia_sztuk":
			problems.append("pracownia_sztuk: the neighbour at %s would be dropped" % at)
	# Kłopotowskiego 1/3 replaces the old Water Chamber's run, inside three separate housing slabs.
	if not marks.replaces(Vector2(259.59, -1648.17)):
		problems.append("usc_praga: the Water Chamber's LoD2 run would stay")
	for at: Vector2 in [Vector2(228.93, -1675.44), Vector2(287.40, -1697.36)]:
		if marks.replaces(at):
			problems.append("usc_praga: the neighbouring LoD2 run at %s would be dropped" % at)
	# The third slab, Kłopotowskiego 2, is a site of its own since 2026-12-24.
	if _host_at(marks, Vector2(314.91, -1624.64), {}).get("key") != "klopotowskiego_2":
		problems.append("usc_praga: the slab at Kłopotowskiego 2 belongs to another site")
	# Desa Unicum replaces its OSM shell above. Keep the runs across Piękna and Johna Lennona
	# and the small mapped service buildings at the corner and in the park.
	for at: Vector2 in [Vector2(118.99, 1068.69), Vector2(226.65, 1135.89),
			Vector2(160.32, 1082), Vector2(210.61, 1106.51), Vector2(163.41, 1177.96)]:
		if marks.replaces(at):
			problems.append("desa_unicum: the neighbour at %s would be dropped" % at)
	# Row 51 replaces OSM shells above. Vizja Park keeps the LoD2 range and service yard to its north.
	for at: Vector2 in [Vector2(-3050.14, -1892.02), Vector2(-3082.02, -1916.31)]:
		if marks.replaces(at):
			problems.append("vizja_park: the neighbouring LoD2 run at %s would be dropped" % at)
	# Intraco Prime keeps the western housing; the wing west of it is Trójkąt przy Stawki's since
	# December 2026. The older Intraco tower and podium are already modelled, so their LoD2 run
	# centres must still belong to Intraco.
	if marks.replaces(Vector2(-1912.99, -2273.93)):
		problems.append("intraco_prime: the neighbouring LoD2 run at (-1912.99, -2273.93) would be dropped")
	if _host_at(marks, Vector2(-1930.54, -2249.26), {}).get("key") != "stawki_triangle":
		problems.append("stawki_triangle: the LoD2 run at (-1930.54, -2249.26) is not its own")
	for at: Vector2 in [Vector2(-1864.41, -2278.80), Vector2(-1863.42, -2267.55)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "intraco":
			problems.append("intraco_prime: the existing Intraco no longer owns the LoD2 run at %s" % at)
	# Row 53 replaces both LoD2 runs, including Restaura's run centred in the open court.
	if not marks.replaces(Vector2(-245.35, -59.03)):
		problems.append("rez_foksal: the LoD2 run would stay")
	for at: Vector2 in [Vector2(-276.45, -83.54), Vector2(-284.62, -95.20), Vector2(-239.46, -105.26)]:
		if marks.replaces(at):
			problems.append("rez_foksal: the neighbouring LoD2 run at %s would be dropped" % at)
	if not marks.replaces(Vector2(-550.39, -19.08)):
		problems.append("restaura_gorskiego: the LoD2 run would stay")
	for at: Vector2 in [Vector2(-560.10, -59.90), Vector2(-530.69, 37.94)]:
		if _swallowed(marks, at):
			problems.append("restaura_gorskiego: the neighbouring building at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool:
			return s["key"] in ["pf_b7050", "blk_1076972425", "blk_14557466", "blk_154718759"]):
		problems.append("Landmark rows 51 and 53: a replaced photo front or street block is still a site")
	# LoD2 has separate bounds centres for the mall, parking run and office shaft.
	for at: Vector2 in [Vector2(-3027.55, -1415.18), Vector2(-2992.78, -1497.99), Vector2(-3030.48, -1514.65)]:
		if not marks.replaces(at):
			problems.append("klif: the LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(-2923, -1368), Vector2(-3050, -1276), Vector2(-2983, -1565), Vector2(-3094, -1224)]:
		if marks.replaces(at):
			problems.append("klif: the neighbour at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b1095"):
		problems.append("klif: the old photo front is still registered")
	# Row 41 takes its named outline and the courtyard-centred LoD2 run.
	for at: Vector2 in [Vector2(-379.96, 612.25), Vector2(-379.95, 614.18)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "min_aktywow":
			problems.append("min_aktywow: the ministry run or outline at %s would stay" % at)
	if _host_at(marks, Vector2(-281.96, 570.99), {}).get("key") != "min_funduszy":
		problems.append("min_aktywow: the east ministry lost its own LoD2 run")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "aktywa"):
		problems.append("min_aktywow: the old ministry model is still registered")
	# Row 47: the Ethos run and the separate Nautilus prow and tower runs.
	var row47_runs := {Vector2(-65.35, 512.69): "ethos", Vector2(-426.63, 477.65): "nautilus",
			Vector2(-408.36, 506.59): "nautilus"}
	for at: Vector2 in row47_runs:
		var key: String = row47_runs[at]
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: does not replace its LoD2 run at %s" % [key, at])
	# The palace and curved garden office stay separate. The church keeps its own model.
	for at: Vector2 in [Vector2(-18.90, 473.94), Vector2(-4.86, 521.16)]:
		if marks.replaces(at):
			problems.append("ethos: the neighbouring LoD2 run at %s would be dropped" % at)
	if _host_at(marks, Vector2(-111.0, 541.0), {}).get("key") != "aleksander":
		problems.append("ethos: St Alexander's Church no longer owns its outline")
	# Row 230 replaces the Krucza range. It still belongs to a different site from Nautilus.
	var krucza_run := Vector2(-443.87, 513.38)
	if _host_at(marks, krucza_run, {}).get("key") != "m5" or not marks.replaces(krucza_run):
		problems.append("m5: the Krucza range must be replaced independently of Nautilus")
	# The Nowogrodzka tenement and the offices east of Nautilus stay as mapped.
	for at: Vector2 in [Vector2(-392.34, 462.08), Vector2(-375.27, 494.09)]:
		if _taken_from(marks, at):
			problems.append("nautilus: the neighbouring LoD2 run at %s would be dropped" % at)
	# Row 230: raw OSM means and LoD2 run centres, including centres in open elbows.
	var row230_replaced := {
		"m1": [Vector2(524.73, -2662.32), Vector2(542.4, -2671.9)],
		"m2": [Vector2(-2461.03, 1169.94), Vector2(-2474.27, 1217.54), Vector2(-2463.72, 1220.21),
			Vector2(-2495.6, 1241.4), Vector2(-2465.88, 1221.3), Vector2(-2446.8, 1231.3), Vector2(-2449.6, 1226.3)],
		"m3": [Vector2(-3068, -205)],
		"m4": [Vector2(-2520.75, 1313.37), Vector2(-2514.54, 1321.45), Vector2(-2511.10, 1314.02)],
		"m5": [Vector2(-445.11, 510.4)],  # the LoD2 run is checked against Nautilus above
	}
	for key: String in row230_replaced:
		for at: Vector2 in row230_replaced[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the mapped part or LoD2 run at %s would stay" % [key, at])
	var row230_neighbours := {
		"m1": [Vector2(469, -2723), Vector2(518, -2713), Vector2(593, -2612)],
		"m2": [Vector2(-2432.74, 1220.2), Vector2(-2441.33, 1206.93), Vector2(-2460.73, 1252.18)],
		"m3": [Vector2(-3031.85, -130.38), Vector2(-3117, -215)],
		"m4": [Vector2(-2540.87, 1371.42), Vector2(-2491.37, 1324.83), Vector2(-2501.39, 1342.09)],
		"m5": [Vector2(-382.48, 532.15), Vector2(-408.36, 506.59), Vector2(-426.63, 477.65)],
	}
	for key: String in row230_neighbours:
		for at: Vector2 in row230_neighbours[key]:
			if _host_at(marks, at, {}).get("key") in row230_replaced:
				problems.append("%s: row 230 would replace neighbouring geometry at %s" % [key, at])
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_b736", "pf_b441"]):
		problems.append("Ethos or Nautilus: an old photo front is still registered")
	# Wspólna 2/4 replaces its whole courtyard run and leaves the gap and the other frontages.
	if not marks.replaces(Vector2(-281.96, 570.99)):
		problems.append("min_funduszy: the LoD2 run would stay")
	for at: Vector2 in [Vector2(-199.98, 530.52), Vector2(-219.9, 574.47)]:
		if _taken_from(marks, at):
			problems.append("min_funduszy: the neighbour at %s would be dropped" % at)
	# These small eastern parts belong to the development ministry.
	for at: Vector2 in [Vector2(-194.53, 564.67), Vector2(-204.75, 611.08), Vector2(-203.72, 614.65)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "ministerstwo_rozwoju":
			problems.append("min_funduszy: the neighbouring ministry no longer owns the part at %s" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_13743479"):
		problems.append("min_funduszy: the replaced street block is still a site")
	for key: String in ["min_aktywow", "ministerstwo_rozwoju"]:
		if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == key):
			problems.append("min_funduszy: the neighbouring site %s is missing" % key)
	# The padel site moved south. Only the two beach pavilions replace shells north of the bridge.
	for fixture: Array in [["deski", [7068, 5447, 1801, 7067]], ["plaza_przystan", [6636, 6637]]]:
		for index: int in fixture[1]:
			var at := _centre(data["buildings"][index]["p"])
			if _host_at(marks, at, {}).get("key") != fixture[0]:
				problems.append("%s: should replace mapped outline %d at %s" % [fixture[0], index, at])
	for at: Vector2 in [Vector2(1610.54, 1255.66), Vector2(1617.98, 1286.12), Vector2(1681.38, 1294.51)]:
		if _host_at(marks, at, {}).get("key") != "deski":
			problems.append("deski: the old LoD2 run at %s would stay" % at)
	for index: int in [5444, 5446, 7066, 7074, 7075]:
		var at := _centre(data["buildings"][index]["p"])
		if _host_at(marks, at, {}).get("key") in ["deski", "plaza_przystan"]:
			problems.append("port clubs: outline %d at %s belongs to a neighbour" % [index, at])
	if _host_at(marks, Vector2(1475.0, 985.0), {}).get("key") == "deski":
		problems.append("deski: the old north-bank site still claims part of the beach")
	# Row 78: each LoD2 run and OSM centre belongs to its own model.
	var row78_centres := {
		Vector2(-1068.65, 613.65): "wsa", Vector2(-1068.36, 610.33): "wsa",
		Vector2(-1049.25, 574.65): "hoserow", Vector2(-1050.49, 575.32): "hoserow",
		Vector2(-1215.30, 695.55): "wcc", Vector2(-1212.22, 696.13): "wcc",
		Vector2(-1040.2, 600.25): "sf_nowogrodzka_zachod_9182",
		Vector2(-1058.9, 641.7): "sf_nowogrodzka_zachod_12635",
		Vector2(-1180.4, 693.7): "sf_nowogrodzka_zachod_1526",
		Vector2(-1220.65, 667.1): "sf_nowogrodzka_zachod_1522",
	}
	for at: Vector2 in row78_centres:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
				or _host_at(marks, at, {}).get("key") != row78_centres[at]:
			problems.append("%s: its LoD2 run or OSM shell at %s would stay" % [row78_centres[at], at])
	# A low wing behind WCC still uses LoD2.
	if marks.replaces(Vector2(-1200.05, 680.25)):
		problems.append("Row 78: the neighbouring LoD2 run behind WCC would be dropped")
	if marks.sites.any(func(s: Dictionary) -> bool:
			return s["key"] in ["pf_b12808", "blk_1027411715", "blk_32132422"]):
		problems.append("Row 78: a superseded frontage or street block is still registered")
	# The two street blocks beside it are whole houses since 2026-12-25.
	for neighbour: String in ["jerozolimskie_53", "jerozolimskie_49"]:
		if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == neighbour):
			problems.append("Row 78: the neighbouring house %s is missing" % neighbour)
	# The palace's LoD2 centre is in the open court. The Library and both castle neighbours
	# have independent zones, including where the gardens' broad ARK_BOX reaches the Library.
	var castle_south := {
		Vector2(-551.15, -1462.96): "palac_pod_blacha",
		Vector2(-533.4, -1468.5): "palac_pod_blacha",
		Vector2(-561.6, -1475.1): "palac_pod_blacha",
		Vector2(-540.3, -1450.6): "palac_pod_blacha",
		Vector2(-559.56, -1482.11): "biblioteka_krolewska",
		Vector2(-557.9, -1487.0): "biblioteka_krolewska",
		Vector2(-598.4, -1471.1): "zamek",
		Vector2(-595.2, -1462.8): "zamek",
		Vector2(-519.2, -1500.0): "arkady",
	}
	for at: Vector2 in castle_south:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != castle_south[at]:
			problems.append("%s: wrong replacement of the castle precinct at %s" % [castle_south[at], at])
	for at: Vector2 in [Vector2(-566.0, -1464.0), Vector2(-534.0, -1501.0), Vector2(-516.0, -1449.0)]:
		if marks.replaces(at):
			problems.append("castle precinct: open ground at %s is in a replacement zone" % at)
	# Queue #49 (Wola): the three named runs go, their neighbours and street blocks as checked.
	for at: Vector2 in [Vector2(-2301.0, -448.0), Vector2(-2446.0, -388.0), Vector2(-2847.0, -677.0)]:
		if not marks.replaces(at):
			problems.append("Wola #49: the LoD2 run at %s would stay" % at)
	# Chłodna's east wing, west box and slabs; the Żelazna housing and corner; KAI's sisters' house and wings.
	for at: Vector2 in [Vector2(-2246.0, -450.0), Vector2(-2349.0, -432.0), Vector2(-2252.0, -498.0),
			Vector2(-2382.0, -425.0), Vector2(-2474.0, -344.0), Vector2(-2437.0, -428.0),
			Vector2(-2832.0, -656.0), Vector2(-2842.0, -621.0)]:
		if marks.replaces(at):
			problems.append("Wola #49: the neighbour at %s would be dropped" % at)
	# The southwest slab by Chłodna and the sisters' house by KAI keep their own models.
	for key: String in ["blk_168011453", "church_uczennice_boskiego_mistrza"]:
		if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == key):
			problems.append("Wola #49: the neighbouring site %s is missing" % key)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_6831881", "blk_947208936"]):
		problems.append("Wola #49: a replaced street block is still a site")
	# Row 52: bounds centres of both Mokotowska Square runs, Stratos under its
	# open court, and Norway House, with their separate neighbouring shells.
	var south_centre_runs := {
		"mokotowska_square": [Vector2(-249.4, 1072.0), Vector2(-279.0, 1058.1)],
		"stratos": [Vector2(-560.2, 884.2)],
		"norway_house": [Vector2(-791.4, 1238.0)],
	}
	var south_centre_neighbours := {
		"mokotowska_square": [Vector2(-216.9, 1053.6)],
		"stratos": [Vector2(-586.3, 857.0), Vector2(-570.6, 859.6), Vector2(-601.0, 900.4),
				Vector2(-576.9, 882.0)],
		"norway_house": [Vector2(-813.0, 1238.5)],
	}
	for key: String in south_centre_runs:
		for at: Vector2 in south_centre_runs[key]:
			if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the LoD2 run at %s is not replaced by its model" % [key, at])
		for at: Vector2 in south_centre_neighbours[key]:
			if _swallowed(marks, at):
				problems.append("%s: the neighbouring building at %s would be dropped" % [key, at])
	if marks.sites.any(func(s: Dictionary) -> bool:
			return s["key"] in ["blk_28895071", "blk_30258364", "pf_b748"]):
		problems.append("South Centre #52: an old street block or photo front is still registered")
	# Row 54: Styles is newer than the LoD2 survey. Its OSM centre is in the courtyard.
	# Budget takes its LoD2 run. The adjoining Sawicki tenement and outbuilding keep theirs.
	var ibis_runs := {"ibis_styles": Vector2(1198.42, 848.38), "ibis_budget": Vector2(1224.04, 817.71)}
	for key: String in ibis_runs:
		var at: Vector2 = ibis_runs[key]
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: the mapped shell at %s is not replaced by its model" % [key, at])
	for at: Vector2 in [Vector2(1178.50, 841.10), Vector2(1167.13, 848.80),
			Vector2(1175.34, 837.78), Vector2(1166.70, 848.55)]:
		if marks.replaces(at):
			problems.append("Zagórna #54: the neighbouring building at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_b6853", "pf_b2068"]):
		problems.append("Zagórna #54: a replaced photo front is still registered")
	# Mokotowska's two centres are outside its bent outline. Myśliwiecka and Górnośląska share one run.
	for at: Vector2 in [Vector2(-195.24, 956.99), Vector2(-196.48, 959.01), Vector2(431.71, 1089.91),
			Vector2(481.21, 1128.10), Vector2(379.63, 1044.27)]:
		if not marks.replaces(at):
			problems.append("Embassy row 3: the run or shell centred at %s would stay" % at)
	var embassy_row: Array = marks.sites.filter(
			func(s: Dictionary) -> bool: return s["key"] in ["krakowiacy", "dom_oficerski", "breslauer"])
	for at: Vector2 in [Vector2(-166.29, 930.64), Vector2(-220.42, 945.35), Vector2(-207.61, 981.45),
			Vector2(-186.96, 930.40), Vector2(379.40, 1022.75), Vector2(401.52, 1041.67),
			Vector2(336.59, 1056.21)]:
		for site: Dictionary in embassy_row:
			for ring: PackedVector2Array in site["zone"]:
				if Geometry2D.is_point_in_polygon(at, ring):
					problems.append("%s overlaps the neighbouring building at %s" % [site["key"], at])
	if marks.sites.any(func(s: Dictionary) -> bool:
			return s["key"] in ["blk_630544014", "blk_194448938", "blk_12966425"]):
		problems.append("Embassy row 3: a replaced street block is still a site")
	# Queue #40: each landmark takes its own roof run and stops short of its neighbours.
	for at: Vector2 in [Vector2(1352.12, -825.06), Vector2(1965.67, -1868.03)]:
		if not marks.replaces(at):
			problems.append("Praga #40: the LoD2 run at %s would stay" % at)
	if marks.replaces(Vector2(1931.69, -1855.59)):
		problems.append("wschodnia_podm: the neighbouring Koleje Mazowieckie LoD2 run would be dropped")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_238605131"):
		problems.append("wschodnia_podm: the replaced hall's street block is still a site")
	_check_suburban_hall(marks, data)
	_check_railway_plaza(marks)
	_check_zbp_corner_house(marks, data)
	# The rink replaces its LoD2 run. The arena and its annexes belong to the older site.
	if not marks.replaces(Vector2(1133.2, 1292.2)):
		problems.append("torwar2: the rink's LoD2 run would stay")
	for at: Vector2 in [Vector2(1010.45, 1318.4), Vector2(1006.0, 1300.0),
			Vector2(1015.0, 1351.0), Vector2(1036.0, 1349.0), Vector2(1165.0, 1364.0)]:
		if marks.replaces(at):
			problems.append("torwar2: the neighbouring run at %s would be dropped" % at)
	for site: Dictionary in marks.sites:
		if site["key"] != "torwar2":
			continue
		for at: Vector2 in [Vector2(1201.2, 1262.55), Vector2(1199.0, 1314.0),
				Vector2(1240.9, 1323.6), Vector2(1244.4, 1263.95)]:
			for zone: PackedVector2Array in site["zone"]:
				if Geometry2D.is_point_in_polygon(at, zone):
					problems.append("torwar2: claims the neighbouring arena at %s" % at)
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "torwar"):
		problems.append("torwar2: the neighbouring site torwar is missing")
	for key: String in ["blk_25844884", "blk_25844922"]:
		if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == key):
			problems.append("torwar, torwar2: the replaced street block %s is still a site" % key)
	# The adjoining avenue buildings replace their own main runs and attached parts.
	var jerozolimskie := {
		"jer85": [Vector2(-1591.50, 768.17), Vector2(-1588.93, 785.94)],
		"jer87": [Vector2(-1620.08, 780.27), Vector2(-1624.99, 779.11), Vector2(-1616.57, 761.50)],
		"kemal": [Vector2(-1653.07, 815.68)],
		"jer91": [Vector2(-1683.17, 814.09), Vector2(-1693.07, 787.39), Vector2(-1680.72, 826.41)],
	}
	for key: String in jerozolimskie:
		for at: Vector2 in jerozolimskie[key]:
			var host := _host_at(marks, at, {}).get("key", "") as String
			if not marks.replaces(at) or host != key:
				problems.append("Jerozolimskie: %s should replace the run or part at %s (host %s)" % [key, at, host])
	# The fictional shop is outside the original No. 89 replacement polygon.
	var shop_host := _host_at(marks, Landmarks.KEMAL_DOOR, {}).get("key", "") as String
	if shop_host in ["jer85", "jer87", "jer91"]:
		problems.append("Jerozolimskie: %s claims Kemal's approach" % shop_host)
	for site: Dictionary in marks.sites:
		if site["key"] in ["pf_b12625", "pf_b10371", "pf_b7696"]:
			problems.append("Jerozolimskie: an older photo front remains over a whole building")
	# Shed, east court, WIG/Nowogrodzka Square fragment and the north-side street outline.
	for at: Vector2 in [Vector2(-1670.19, 806.71), Vector2(-1579.95, 802.81),
			Vector2(-1581.9, 824.2), Vector2(-1572.92, 827.63), Vector2(-1710.92, 788.24), Vector2(-1605, 700)]:
		if marks.replaces(at):
			problems.append("Jerozolimskie: the neighbouring run or part at %s would be dropped" % at)
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "wkd_srodmiescie"):
		problems.append("Jerozolimskie: the WKD station site is missing")
	for at: Vector2 in [Vector2(-1722, 728), Vector2(-1632, 711)]:
		if _host_at(marks, at, {}).get("key") in jerozolimskie:
			problems.append("Jerozolimskie: a building claims the WKD station at %s" % at)
	# Row 45: the ministry and the detached kindergarten own separate runs.
	var ministry_run := Vector2(-1029.83, -498.30)
	if not marks.replaces(ministry_run) or _host_at(marks, ministry_run, {}).get("key") != "cyfryzacja":
		problems.append("cyfryzacja: does not replace its LoD2 run")
	var kindergarten_run := Vector2(-1028.66, -450.56)
	if not marks.replaces(kindergarten_run) or marks.keeps_lod2_roof(kindergarten_run) \
			or _host_at(marks, kindergarten_run, {}).get("key") != "plac_dabrowskiego_10":
		problems.append("plac_dabrowskiego_10: the kindergarten run does not belong to its own model")
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_238772839"):
		problems.append("cyfryzacja: the corner tower's street block is missing")
	for site: Dictionary in marks.sites:
		if site["key"] != "cyfryzacja":
			continue
		# The south housing and courtyard ranges, and the taller east street wall, have their own sites.
		for at: Vector2 in [Vector2(-1063, -420), Vector2(-977, -441),
				Vector2(-950, -468), Vector2(-942, -555)]:
			for zone: PackedVector2Array in site["zone"]:
				if Geometry2D.is_point_in_polygon(at, zone):
					problems.append("cyfryzacja: claims the neighbour at %s" % at)
	# Row 43: the hotel, Atelier's residential ranges and the attached east core.
	var grzybowska_runs := {Vector2(-1733.0, -288.72): "radisson_coll", Vector2(-1267.81, -223.2): "atelier",
			Vector2(-1287.51, -219.3): "atelier", Vector2(-1217.76, -226.07): "atelier"}
	for at: Vector2 in grzybowska_runs:
		var key: String = grzybowska_runs[at]
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: does not replace its LoD2 run at %s" % [key, at])
	if _host_at(marks, Vector2(-1792.13, -289.43), {}).get("key") != "pzu":
		problems.append("radisson_coll: PZU Tower no longer owns its outline")
	if _host_at(marks, Vector2(-1205.85, -255.0), {}).get("key") != "pasta":
		problems.append("atelier: PAST-a no longer owns its outline")
	var grzybowska_sites: Array = marks.sites.filter(
			func(s: Dictionary) -> bool: return s["key"] in ["radisson_coll", "atelier"])
	for at: Vector2 in [Vector2(-1788.36, -275.10), Vector2(-1206, -255),
			Vector2(-1198.0, -233.56), Vector2(-1190.32, -213.87),
			Vector2(-1221.51, -176.68), Vector2(-1276.13, -160.84),
			Vector2(-1251.02, -270.42), Vector2(-1297.13, -256.16)]:
		for site: Dictionary in grzybowska_sites:
			for ring: PackedVector2Array in site["zone"]:
				if Geometry2D.is_point_in_polygon(at, ring):
					problems.append("%s overlaps the neighbouring building at %s" % [site["key"], at])
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_b784", "blk_6947575"]):
		problems.append("Grzybowska: an old front still overlaps a whole-building site")
	# Row 55 keeps both Długa 27 runs and the separate office of the same name on Solidarności.
	var rpo_run := Vector2(-1263.71, -1490.02)
	if not marks.replaces(rpo_run) or marks.keeps_lod2_roof(rpo_run) \
			or _host_at(marks, rpo_run, {}).get("key") != "rpo":
		problems.append("rpo: Długa 23/25's LoD2 run would stay")
	for at: Vector2 in [Vector2(-1287.91, -1472.56), Vector2(-1294.47, -1448.52),
			Vector2(-1290.0, -1460.4), Vector2(-1418.0, -1164.0)]:
		if marks.replaces(at):
			problems.append("rpo: the retained building or run at %s would be dropped" % at)
	# Row 56: both hotel LoD2 runs go. SWW has an OSM shell and a photo front.
	for at: Vector2 in [Vector2(-1123.01, 1215.27), Vector2(-1082.33, 1205.88)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != "nobu_hotel":
			problems.append("nobu_hotel: LoD2 run at %s is not fully replaced" % at)
	var sww_shell := Vector2(-1334.21, 1366.93)
	if not marks.replaces(sww_shell) or _host_at(marks, sww_shell, {}).get("key") != "sww":
		problems.append("sww: the named avenue shell is not replaced")
	# Koszykowa 70's LoD2 run and shell, the buildings across Wilcza and Koszykowa,
	# and the independent yard volumes at Aleja Niepodległości stay.
	for at: Vector2 in [Vector2(-1075.97, 1220.51), Vector2(-1077.68, 1220.17),
			Vector2(-1131.12, 1242.0),
			Vector2(-1382.51, 1366.7),
			Vector2(-1357.59, 1327.2), Vector2(-1350.47, 1325.08), Vector2(-1366.1, 1294.75)]:
		if marks.replaces(at):
			problems.append("South Centre #56: the neighbouring volume at %s would be dropped" % at)
	# Wilcza 72 already replaces its own LoD2 run with a street block.
	if not _host_at(marks, Vector2(-1124.69, 1182.17), {}).is_empty() or not marks.sites.any(
			func(s: Dictionary) -> bool: return s["key"] == "blk_118255653"):
		problems.append("nobu_hotel: the neighbouring Wilcza 72 street block was taken over")
	if marks.sites.any(func(s: Dictionary) -> bool:
			return s["key"] in ["blk_118255654", "pf_b7719"]):
		problems.append("South Centre #56: an old street block or photo front is still registered")
	# Row 57: the palace's LoD2 run is centred in its open court. Villa Bogoria
	# postdates the survey and replaces its mapped shell and photo front.
	var dluga_sources := {
		"teppera_duckerta": Vector2(-1347.71, -1443.51),
		"villa_bogoria": Vector2(-1488.26, -1329.94),
	}
	for key: String in dluga_sources:
		var at: Vector2 = dluga_sources[key]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: the run or shell at %s is not replaced by its model" % [key, at])
	# Długa 36 and 42, the southwest service pavilion, Stare Nalewki 4 and
	# the Pasaż Simonsa frontage retain their own shells or LoD2 runs.
	for at: Vector2 in [Vector2(-1311.83, -1467.22), Vector2(-1358.96, -1409.10),
			Vector2(-1405.65, -1408.33), Vector2(-1508.7, -1363.3),
			Vector2(-1458.66, -1362.16)]:
		if marks.replaces(at):
			problems.append("Długa #57: the neighbour at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b12871"):
		problems.append("villa_bogoria: the old photo front is still registered")
	# The Christmas market stands on the car park: a building the map still has in its aisles (a ticket
	# booth) would show as a plain box among the chalets (F, 2026-12-26).
	for booth: Vector2 in [Vector2(-975.35, 303.38), Vector2(-956.75, 349.25)]:
		if not marks.replaces(booth):
			problems.append("jarmark: the car park's old booth at %s still stands in the market" % booth)
	# The bar's tent by the south obelisk is a building in the map; undrawn by the site it is a brown hut.
	if not marks.replaces(Vector2(-1034.6, 385.8)):
		problems.append("obeliski: the map's hut still stands beside the south obelisk")
	# Chmielna 122 has one LoD2 run. The adjoining flats, offices, and service roofs have their own.
	var bagienski_run := Vector2(-1944.42, 618.54)
	if not marks.replaces(bagienski_run) or marks.keeps_lod2_roof(bagienski_run) \
			or _host_at(marks, bagienski_run, {}).get("key") != "bagienski":
		problems.append("bagienski: its LoD2 run would stay or be claimed by another site")
	# The neighbouring runs kept their LoD2 before Złota west. They now belong to their own
	# street-front sites, outside the Bagieński and Krongold replacement zones.
	var zlota_w_runs := {
		Vector2(-1968.72, 565.03): 1959, Vector2(-1972.38, 597.52): 12835,
		Vector2(-1968.44, 611.31): 1960, Vector2(-1983.22, 623.70): 9037,
		Vector2(-1919.44, 588.01): 9041, Vector2(-1936.98, 585.66): 1964,
		Vector2(-1936.19, 593.33): 1964, Vector2(-1976.98, 583.17): 12835,
		Vector2(-1988.52, 587.49): 12835, Vector2(-1968.71, 588.17): 12835,
		Vector2(-1910.03, 625.05): 1961, Vector2(-1925.33, 602.18): 1962,
		Vector2(-1966.87, 639.74): 1963, Vector2(-2020.53, 604.94): 4358,
	}
	for at: Vector2 in zlota_w_runs:
		var key := "sf_zlota_w_%d" % zlota_w_runs[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: does not replace its LoD2 run at %s" % [key, at])
	var estate_plot := _host_at(marks, Vector2(-1806, 535), {})
	if estate_plot.get("key") != "sf_zlota_w_10759" or not estate_plot.has("look"):
		problems.append("Złota west: Chmielna Duo is not on its plot")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b12654"):
		problems.append("bagienski: the old photo front is still registered")
	var filtry_tower := Vector2(-1951.0, 1206.0)
	if not marks.replaces(filtry_tower) or _host_at(marks, filtry_tower, {}).get("key") != "filtry":
		problems.append("filtry: the tower is outside the precinct replacement")
	for at: Vector2 in [Vector2(-2018.00, 1225.00), Vector2(-2260.00, 1521.00)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != "filtry":
			problems.append("filtry: the museum run or Sokrates shell at %s would survive" % at)
	var koszykowa_houses := [Vector2(-2068.85, 1120.88), Vector2(-2040.47, 1126.06),
			Vector2(-2002.53, 1134.16), Vector2(-2023.98, 1142.25)]
	var koszykowa_kept := 0
	for at: Vector2 in koszykowa_houses:
		if marks.replaces(at):
			problems.append("filtry: the house north of Koszykowa at %s would be dropped" % at)
		else:
			koszykowa_kept += 1
	print("check_sites: filtry zones: %d/%d Koszykowa neighbours keep their map buildings" %
			[koszykowa_kept, koszykowa_houses.size()])
	# Rows 59–61. Blanka and Petyskusa have runs centred in their courts.
	# Jabłonowskich keeps its own model. The institute's main shell is OSM.
	var model_runs := {
		Vector2(-1113.29, -1268.22): "dom_pod_krolami",
		Vector2(-937.53, -1209.75): "palac_blanka",
		Vector2(-1025.1, -1439.1): "paca", Vector2(-1057.9, -1444.3): "paca", Vector2(-985.7, -1452.25): "paca",
		Vector2(-993.55, -1492.65): "chodkiewicz",
		# The separate courtyard ranges beside Pałac Blanka have their own measured site.
		Vector2(-906.63, -1252.88): "senatorska_rog",
		Vector2(-911.24, -1287.10): "senatorska_rog",
		Vector2(-902.16, -1255.14): "senatorska_rog",
		Vector2(-1017.65, -1656.79): "podwale_polnoc",
		Vector2(-1014.59, -1651.40): "podwale_polnoc",
		Vector2(-1005.91, -1573.27): "podwale_dziedziniec",
		Vector2(-1007.98, -1573.96): "podwale_dziedziniec",
		Vector2(-985.58, -1185.83): "jablonowskich",
		Vector2(-2109.62, 397.06): "pod_strzelcem",
		Vector2(-2119.50, 391.01): "instytut_pileckiego",
		Vector2(-1109.41, -1048.92): "petyskus",
		Vector2(-1209.49, -1186.81): "reduta_bp",
		Vector2(-1088.46, -1003.90): "puro_hotel",
		Vector2(-1098.59, -1016.68): "puro_hotel",
		# Round Plac Teatralny (2026-12-26): once kept neighbours, now models of their own.
		Vector2(-1090.95, -1203.32): "canaletta_n",
		Vector2(-1096.36, -1146.50): "canaletta_se",
		Vector2(-1065.40, -1001.54): "ratusz_biuro",
		Vector2(-714.0, -1014.0): "trebacka_biuro",
		Vector2(-982.0, -950.0): "teatr_narodowy",
	}
	for at: Vector2 in model_runs:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
				or _host_at(marks, at, {}).get("key") != model_runs[at]:
			problems.append("%s: does not replace its LoD2 run at %s" % [model_runs[at], at])
	# Hipoteczna and Nowy Przejazd, the Sienna neighbours, and the Wierzbowa,
	# Canaletta and Bielańska neighbours (including both Senator runs).
	var neighbour_runs := {
		Vector2(-1169.50, -1278.48): "dom_pod_krolami",
		Vector2(-2132.61, 373.16): "pod_strzelcem",
		Vector2(-2160.22, 388.33): "instytut_pileckiego",
		Vector2(-2195.49, 414.79): "instytut_pileckiego",
		Vector2(-1045.68, -1028.35): "petyskus",
		Vector2(-1188.90, -1193.53): "reduta_bp",
		Vector2(-1221.39, -1205.97): "reduta_bp",
		Vector2(-1259.81, -1234.32): "reduta_bp",
		Vector2(-1177.12, -1216.02): "reduta_bp",
	}
	for at: Vector2 in neighbour_runs:
		if marks.replaces(at):
			problems.append("%s: the neighbouring LoD2 run at %s would be dropped" % [neighbour_runs[at], at])
	for site: Dictionary in marks.sites:
		if site["key"] in ["pf_b12755", "blk_84866914", "pf_b1493", "pf_b12865", "pf_b392"]:
			problems.append("%s: the replaced photo front or street block is still registered" % site["key"])
	# Row 68: the named OSM centres and the LoD2 run centres, including the palace annex.
	var dabrowskiego_runs := {
		"ambasada_wloch": [Vector2(-936.73, -356.69), Vector2(-941.14, -363.19), Vector2(-921.61, -346.96)],
		"kredytowa_9": [Vector2(-951.83, -394.97)],
		"plac_dabrowskiego_2_4": [Vector2(-939.0, -327.28)],
		"kredytowa_7": [Vector2(-913.53, -385.10)],
		"swietokrzyska_18a": [Vector2(-842.53, -301.34)],  # one survey run across both school wings
		"brain_embassy": [Vector2(-644.41, -392.92), Vector2(-646.91, -389.67)],
		"dom_technika": [Vector2(-631.19, -328.98), Vector2(-632.63, -327.82)],
	}
	var dabrowskiego_neighbours := {
		"brain_embassy": [Vector2(-641.31, -416.84), Vector2(-639.21, -357.04)],
		"dom_technika": [Vector2(-639.21, -357.04)],
	}
	for key: String in dabrowskiego_runs:
		for at: Vector2 in dabrowskiego_runs[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the run or outline at %s is not replaced by its model" % [key, at])
		for at: Vector2 in dabrowskiego_neighbours.get(key, []):
			if _lost(marks, at, key):
				problems.append("%s: the neighbouring building at %s would be dropped" % [key, at])
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_b883", "blk_28619385"]):
		problems.append("Row 68: a superseded photo front or street block is still registered")
	# The Świętokrzyska neighbour stays in its own street-block model.
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_30831997") \
			or not _host_at(marks, Vector2(-666.33, -290.15), {}).is_empty():
		problems.append("dom_technika: the neighbouring Świętokrzyska street block is missing")
	# Row 69: each named shell and its LoD2 run has the same owner on the Royal Route.
	var royal_route := {
		"nowa_dziekanka": [Vector2(-605.10, -1152.17), Vector2(-596.364, -1151.55)],
		"dziekanka": [Vector2(-584.23, -1108.18), Vector2(-578.066, -1109.943)],
		"departament_mecenatu": [Vector2(-686.23, -1034.04), Vector2(-684.85, -1034.85)],
	}
	for key: String in royal_route:
		for at: Vector2 in royal_route[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the shell or LoD2 run at %s is not fully replaced" % [key, at])
	# The Bednarska block and Krakowskie 19 photo fronts keep their own models (Bednarska 2 is kp_bednarska_2 since 2026-12-26).
	var royal_neighbours := {
		"kp_bednarska_2": Vector2(-594.864, -1180.182),
		"blk_137087748": Vector2(-573.553, -1186.951),
		"pf_b307": Vector2(-667.00, -1000.00),
		"pf_b308": Vector2(-673.21, -1017.30),
	}
	for key: String in royal_neighbours:
		if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == key) \
				or _host_at(marks, royal_neighbours[key], {}).get("key", key) != key:
			problems.append("Royal Route #69: neighbouring %s would be taken over" % key)
	for at: Vector2 in [Vector2(-531.0, -1098.0), Vector2(-698.58, -1073.17)]:
		if _lost(marks, at):
			problems.append("Royal Route #69: the seminary or palace run at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_b1458", "pf_b12660"]):
		problems.append("Royal Route #69: an old Dziekanka photo front is still registered")
	# Row 70: the palace replaces its LoD2 run. The residence postdates LoD2.
	var powisle_sources := {
		"bialy_palacyk": Vector2(317.02, 553.43),
		"willa_pniewskiego": Vector2(261.91, 552.32),
		"rezydencja_orlowicza": Vector2(589.20, 306.0),
	}
	for key: String in powisle_sources:
		var at: Vector2 = powisle_sources[key]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: the old building at %s is not replaced by its model" % [key, at])
	# The villa outbuilding, garage court and surrounding flats stay.
	for at: Vector2 in [Vector2(266.82, 537.64), Vector2(263, 572),
			Vector2(609.2, 346.1), Vector2(628.24, 271.77), Vector2(643.23, 318.01),
			Vector2(550.1, 305.1), Vector2(562.0, 341.5)]:
		if marks.replaces(at):
			problems.append("Powiśle #70: the neighbouring building at %s would be dropped" % at)
	# Row 65: the two contemporary hotel shells postdate the LoD2 survey.
	# The old office run overlaps the Moxy head, but its centre and visible portion are on the neighbouring plot.
	var wola_hotel_shells := {"moxy_city": Vector2(-2844.9, -38.0), "ibis_styles_city": Vector2(-2167.0, -62.9)}
	for key: String in wola_hotel_shells:
		var at: Vector2 = wola_hotel_shells[key]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: the mapped shell at %s is not replaced by its hotel model" % [key, at])
	for at: Vector2 in [Vector2(-2843.27, -75.05), Vector2(-2838.4, -77.4),
			Vector2(-2834.5, -56.6), Vector2(-2828.5, -37.4), Vector2(-2797.8, -51.2),
			Vector2(-2797.9, -77.6), Vector2(-2877.2, -83.0),
			Vector2(-2200.0, -17.2), Vector2(-2153.1, -20.4)]:
		if marks.replaces(at):
			problems.append("Wola #65: the neighbouring building or run at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_1312753929", "blk_449271424"]):
		problems.append("Wola #65: a replaced street block is still registered")
	# Row 66: Grodzicki's run is independent. The palace is one part of the campus run shared
	# with the archive and Uruski, so it uses a local below-grade cut and keeps the run centre.
	var grodzicki_run := Vector2(-522.04, -672.90)
	var palace_shell := Vector2(-492.0, -726.0)
	for key: String in ["grodzicki", "tyszkiewicz_potocki"]:
		var at := grodzicki_run if key == "grodzicki" else palace_shell
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: its mapped shell or independent roof run would stay" % key)
	var campus_run := Vector2(-469.39, -712.73)
	if marks.replaces(campus_run) or marks.skin_of("uruski").is_empty():
		problems.append("tyszkiewicz_potocki: the shared campus run or its Uruski skin would be lost")
	var palace_cuts: Array = marks.lod2_tops.filter(func(cut: Array) -> bool:
		return Geometry2D.is_point_in_polygon(palace_shell, cut[0]) and float(cut[1]) < 0.0)
	if palace_cuts.size() != 1:
		problems.append("tyszkiewicz_potocki: the palace portion of the campus run would stay")
	for at: Vector2 in [Vector2(-468.0, -758.0), Vector2(-449.0, -746.0),
			Vector2(-540.0, -635.0), Vector2(-503.0, -634.0), Vector2(-592.0, -704.0)]:
		if _lost(marks, at):
			problems.append("Royal Route #66: the neighbour at %s would be dropped" % at)
		for cut: Array in palace_cuts:
			if Geometry2D.is_point_in_polygon(at, cut[0]):
				problems.append("tyszkiewicz_potocki: the palace cut reaches a neighbour at %s" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_24881939", "pf_b7088"]):
		problems.append("Royal Route #66: a replaced street block or photo front is still registered")
	# Row 67: named shells and surveyed LoD2 run centres. Rostkowski has only the mapped shell.
	var row67_runs := {Vector2(-2122.14, 1095.45): "boduen", Vector2(-2111.02, 1094.18): "boduen",
			Vector2(-1810.06, 846.87): "rostkowski", Vector2(-1997.32, 554.68): "krongold",
			Vector2(-1991.71, 560.71): "krongold"}
	for at: Vector2 in row67_runs:
		var key: String = row67_runs[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: does not replace its shell or run at %s" % [key, at])
	# The school and slab at Boduen and the rear and west blocks at Rostkowski.
	var row67_neighbours := {Vector2(-2058.0, 1123.07): "boduen", Vector2(-2162.54, 1035.25): "boduen",
			Vector2(-1839.96, 865.66): "rostkowski",
			Vector2(-1789.94, 849.54): "rostkowski"}
	for at: Vector2 in row67_neighbours:
		if marks.replaces(at):
			problems.append("%s: the neighbouring run at %s would be dropped" % [row67_neighbours[at], at])
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_1899148", "pf_b12783"]):
		problems.append("row 67: the replaced Krongold street block or Rostkowski photo front is still registered")
	# Row 62 owns the two CST runs, the bridge, and the Telegraph Office's
	# courtyard-centred main run, south range and low service wing.
	var row62_parts := {
		"urzad_telekom": [Vector2(-973.11, 670.55), Vector2(-964.08, 671.24),
			Vector2(-926.05, 717.43), Vector2(-926.4, 721.6), Vector2(-937.45, 716.28), Vector2(-938.8, 718.2)],
		"cst": [Vector2(-1023.7, 681.5), Vector2(-1022.18, 678.93),
			Vector2(-1021.40, 726.70), Vector2(-1020.6, 725.7), Vector2(-1038.0, 699.6)],
		"sf_nowogrodzka_zachod_12635": [Vector2(-1058.91, 641.70)],
		"sf_nowogrodzka_zachod_1539": [Vector2(-936.54, 743.81)],
		"sf_nowogrodzka_zachod_1534": [Vector2(-959.29, 746.00)],
	}
	for key: String in row62_parts:
		for at: Vector2 in row62_parts[key]:
			if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: does not replace its run or outline at %s" % [key, at])
	for at: Vector2 in [Vector2(-972, 726), Vector2(-978.09, 726.97),
			Vector2(-1006.23, 744.79), Vector2(-991, 727)]:
		if marks.replaces(at):
			problems.append("Nowogrodzka 45/47: the neighbour at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_lod5633", "blk_32131003"]):
		problems.append("urzad_telekom: the old photo front or street block is still registered")
	# Row 63: the two Grzybowska runs go. Saski Park takes its shell and cuts only its
	# own triangle centres out of the shared GUGiK run with Saski Point.
	var row63_owners := {
		Vector2(-1642.80, -359.03): "pasaz_saski", Vector2(-1639.60, -352.95): "pasaz_saski",
		Vector2(-1598.55, -305.23): "grzybowska_park", Vector2(-1593.60, -307.82): "grzybowska_park",
		Vector2(-1281.63, -475.15): "saski_park", Vector2(-1271.0, -503.0): "saski_park",
	}
	for at: Vector2 in row63_owners:
		var owner: String = row63_owners[at]
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != owner:
			problems.append("%s: does not replace its shell or LoD2 at %s" % [owner, at])
	for at: Vector2 in [Vector2(-1690.87, -351.81), Vector2(-1598, -366), Vector2(-1629.34, -259.82),
			Vector2(-1291.84, -501.75), Vector2(-1306, -534)]:
		if marks.replaces(at):
			problems.append("row 63: claims the neighbour or shared run at %s" % at)
	if _host_at(marks, Vector2(-1528.24, -293.25), {}).get("key") == "grzybowska_park":
		problems.append("grzybowska_park: claims the east housing slab")
	var saski_cut := PackedVector2Array()
	for cut: Array in marks.lod2_tops:
		if cut[2] == Vector2(-1280, -480) and float(cut[1]) <= 0.0:
			saski_cut = cut[0]
	if not Geometry2D.is_point_in_polygon(Vector2(-1278, -469), saski_cut) or not Geometry2D.is_point_in_polygon(Vector2(-1271, -503), saski_cut):
		problems.append("saski_park: the curve or the north head is missing from the LoD2 cut")
	for at: Vector2 in [Vector2(-1306, -534), Vector2(-1327.05, -463.60)]:
		if Geometry2D.is_point_in_polygon(at, saski_cut):
			problems.append("saski_park: LoD2 cut reaches a neighbouring office at %s" % at)
	if marks.skin_of("saski").is_empty():
		problems.append("saski_park: the separate Saski Crescent skin is missing")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_320248206", "pf_b2778"]):
		problems.append("row 63: a replaced street block or photo front is still a site")
	# Row 64 replaces one LoD2 run and one OSM shell for each building. The ministry's
	# LoD2 centre is in its open U, so testing just the named polygon would miss it.
	var row64_owned := {
		Vector2(-256.921, 678.172): "min_nauki", Vector2(-260.70, 674.44): "min_nauki",
		Vector2(-450.255, 240.437): "kiersnowska", Vector2(-442.11, 235.42): "kiersnowska",
		Vector2(-419.41, 271.406): "bracka16",   # the neighbour has its own model since 2026-12-25 (landmarks/aleje_mid.gd)
	}
	for at: Vector2 in row64_owned:
		var key: String = row64_owned[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: its mapped shell or LoD2 run at %s would stay" % [key, at])
	for at: Vector2 in [Vector2(-308.028, 709.956), Vector2(-315.48, 653.86),
			Vector2(-216.503, 717.958),
			Vector2(-428.529, 208.217), Vector2(-486.16, 211.01)]:
		if _swallowed(marks, at):
			problems.append("Row 64: the neighbour at %s would be dropped" % at)
	# These two OSM fragments across Bracka already belong to the neighbouring CEDET site.
	for at: Vector2 in [Vector2(-497.06, 260.96), Vector2(-478.52, 270.48)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "cedet":
			problems.append("kiersnowska: the neighbouring CEDET site lost its part at %s" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_1026418146", "pf_b12779"]):
		problems.append("Row 64: the superseded ministry block or Bracka 18 front is still registered")
	# Row 77: the LoD2 run and OSM shell centres of each site are distinct.
	var row77_sources := {
		"radziwillowa": [Vector2(-1297.53, -1580.61), Vector2(-1299.60, -1582.00)],
		"sad_rejonowy_ogrodowa": [Vector2(-2619.74, -369.17), Vector2(-2622.70, -378.40)],
		# The palace's neighbours down Długa got their own models (landmarks/plac_krasinskich.gd, 2026-12-23).
		"dluga_red_row": [Vector2(-1270.30, -1575.89), Vector2(-1257.21, -1586.45), Vector2(-1282.98, -1611.60)],
		"komora_celna": [Vector2(-1245.58, -1611.33)],
	}
	for key: String in row77_sources:
		for at: Vector2 in row77_sources[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the LoD2 run or OSM shell at %s is not replaced" % [key, at])
	# Keep the forecourt ranges around the palace.
	# Keep both court-side rows, the apartment abutter and the foreground roof.
	for at: Vector2 in [
		Vector2(-1290.90, -1549.50), Vector2(-1295.70, -1529.47),
		Vector2(-2633.54, -402.55), Vector2(-2597.77, -375.94), Vector2(-2570.65, -396.67),
		Vector2(-2654.31, -429.58), Vector2(-2634.52, -439.76), Vector2(-2674.27, -369.95),
	]:
		if marks.replaces(at):
			problems.append("Row 77: the neighbouring LoD2 run at %s would be dropped" % at)
	# Row 73: the palace head is outside its concave ring. The library's attached wings
	# have other source runs. Check both named OSM shells and the two LoD2 centres.
	var row73_sources := {
		"przezdziecki": [Vector2(-60.18, -73.10), Vector2(-60.81, -80.38)],
		"bibl_krasinskich": [Vector2(-153.16, -140.59), Vector2(-157.06, -140.47)],
	}
	for key: String in row73_sources:
		for at: Vector2 in row73_sources[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the run or shell at %s is not replaced by its model" % [key, at])
	var row73_neighbours := {
		"przezdziecki": [Vector2(-82.52, -52.95), Vector2(-82.99, -81.46),
				Vector2(-23.43, -92.56), Vector2(-24.59, -64.59), Vector2(-9.48, -76.67)],
		"bibl_krasinskich": [Vector2(-179.64, -177.51)],
	}
	for key: String in row73_neighbours:
		for at: Vector2 in row73_neighbours[key]:
			if marks.replaces(at):
				problems.append("%s: the neighbouring run or shell at %s would be dropped" % [key, at])
	var foksal8: Dictionary = marks.skin_of("adwentysci")
	if foksal8.is_empty() or not is_same(foksal8, marks.skin_at(Rect2(-82.62, -53.05, 0.2, 0.2))):
		problems.append("przezdziecki: Foksal 8 lost its existing skin")
	# The houses round the library and Foksal 10 are their own sites since 2026-12-22 (landmarks/okolnik.gd).
	var okolnik := {
		Vector2(-165.09, -157.61): "okolnik_9a", Vector2(-147.98, -118.56): "okolnik_9",
		Vector2(-144.81, -109.24): "szczygla_slab", Vector2(-108.04, -38.24): "foksal_10",
		Vector2(-190.26, -156.22): "kopernika_8", Vector2(-119.0, -69.0): "foksal_city",
		Vector2(-161.45, -59.46): "szczygla_8", Vector2(-177.0, -51.0): "kopernika_6",
		Vector2(30.48, 29.48): "smolna_10a",
	}
	# Mokotowska by plac Zbawiciela (landmarks/mokotowska.gd, 2026-12-23): 19 and 12 used to wear the square's fronts.
	okolnik.merge({
		Vector2(-383.0, 1452.0): "mokotowska_23", Vector2(-392.5, 1472.0): "mokotowska_21",
		Vector2(-411.0, 1497.0): "mokotowska_19", Vector2(-369.0, 1494.0): "mokotowska_14",
		Vector2(-376.0, 1515.0): "mokotowska_12",
		# Piękna 49 (landmarks/the_nest.gd, 2026-12-24) used to wear a photo front.
		Vector2(-921.3, 1240.8): "the_nest",
	})
	for at: Vector2 in okolnik:
		var key: String = okolnik[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: the run or shell at %s is not replaced by its model" % [key, at])
	# The block across Okólnik already has its own street model.
	for neighbour: Array in [[Vector2(-90.11, -178.07), "blk_1390127"]]:
		var at: Vector2 = neighbour[0]
		var block: String = neighbour[1]
		if not _host_at(marks, at, {}).is_empty() or not marks.replaces(at) or not marks.sites.any(
				func(s: Dictionary) -> bool: return s["key"] == block):
			problems.append("bibl_krasinskich: the neighbouring street model %s was taken over" % block)
	# Row 74 replaces both named LoD2 roofs and Karowa 31A's unnamed OSM wing.
	var karowa_sources := {
		Vector2(-355.49, -1060.57): "bbn",
		Vector2(-407.46, -939.71): "pth_higieniczne",
		Vector2(-380.54, -928.13): "pth_higieniczne",
	}
	# Karowa 20 and 14/16 have their own models (F's Karowa pilot, 2026-12-22).
	karowa_sources[Vector2(-415.75, -992.10)] = "karowa_14_16"
	for at: Vector2 in karowa_sources:
		var key: String = karowa_sources[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: the run or shell at %s is not replaced by its model" % [key, at])
	for at: Vector2 in [Vector2(-359.72, -1101.39), Vector2(-392.28, -1049.48)]:
		if marks.replaces(at):
			problems.append("Karowa: the neighbouring LoD2 run at %s would be dropped" % at)
	# The convent yard's long range replaces the LoD2 run centred inside it (karowa_yard.gd).
	if not marks.replaces(Vector2(-426.47, -898.74)):
		problems.append("karowa_yard: the LoD2 run at the long range would stay")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b764"):
		problems.append("bbn: the replaced photo front is still a site")
	# Row 86: the Karowa 14/16 run and the PTH site are already covered by Row 74 above.
	var uw_sources := {
		Vector2(-297.10, -572.76): "neofilologii",
		Vector2(-443.60, -979.13): "socjologii",
		Vector2(-292.17, -794.10): "centrum_informatyczne_uw",
	}
	for at: Vector2 in uw_sources:
		var key: String = uw_sources[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: the LoD2 run at %s is not replaced by its model" % [key, at])
	for at: Vector2 in [Vector2(-448.0, -998.4), Vector2(-275.50, -618.44), Vector2(-250.41, -599.69),
			Vector2(-272.56, -541.37), Vector2(-447.72, -998.79), Vector2(-467.88, -986.47),
			Vector2(-333.66, -743.73), Vector2(-367.40, -806.70)]:
		if _lost(marks, at) and not marks.keeps_lod2_roof(at):
			problems.append("UW: the neighbouring LoD2 run at %s would be dropped" % at)
	for neighbour: Array in [[Vector2(-461.44, -951.99), "karowa18a"],
			[Vector2(-352.13, -784.57), "auditorium_maximum"]]:
		if _host_at(marks, neighbour[0], {}).get("key") != neighbour[1]:
			problems.append("UW: the neighbouring landmark %s was taken over" % neighbour[1])
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b369"):
		problems.append("socjologii: the replaced photo front is still a site")
	# Row 75 replaces the two mapped shells above. Solec has no usable LoD2 roof.
	# Solec replaces its mapped shell only. The Solec 20A tenement, the adjoining office's
	# two LoD2 runs and the villa across the street sit outside the replacement polygon.
	for at: Vector2 in [Vector2(981.04, 141.44), Vector2(979.33, 124.72),
			Vector2(999.26, 116.68), Vector2(993.2, 208.2)]:
		if marks.replaces(at):
			problems.append("solec_residence: the neighbouring LoD2 run at %s would be dropped" % at)
	if marks.replaces(Vector2(1030, 184)):
		problems.append("solec_residence: the courtyard opening is covered by the replacement zone")
	# Ludna 2 replaces its own office run. The buildings beyond the service passage keep theirs.
	var ludna_run := Vector2(942.61, 101.38)
	if not marks.replaces(ludna_run) or marks.keeps_lod2_roof(ludna_run) or _host_at(marks, ludna_run, {}).get("key") != "gfk_polonia":
		problems.append("gfk_polonia: the office LoD2 run is not replaced by its model")
	for at: Vector2 in [Vector2(906.09, 94.2), Vector2(874.8, 37.22)]:
		if marks.replaces(at):
			problems.append("gfk_polonia: the neighbouring LoD2 run at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_886788999", "pf_28542685"]):
		problems.append("Solec: a replaced photo front is still a site")
	# Row 76 claims each LoD2 bounds centre and leaves the nearby runs and frontage sites.
	var row74_76_route := {
		"pod_gryfami": [Vector2(-197.14, 472.76), [Vector2(-224.62, 458.62)]],
		"indigo": [Vector2(-187.06, 143.34), []],
		"brzozowski": [Vector2(-458.214, 202.701), [Vector2(-437.14, 186.93)]],
	}
	for key: String in row74_76_route:
		var run: Vector2 = row74_76_route[key][0]
		if not marks.replaces(run) or marks.keeps_lod2_roof(run) or _host_at(marks, run, {}).get("key") != key:
			problems.append("%s: its LoD2 run would stay or be claimed by another site" % key)
		for at: Vector2 in row74_76_route[key][1]:
			if _taken_from(marks, at):
				problems.append("%s: the neighbouring LoD2 run at %s would be dropped" % [key, at])
	# The adjacent runs already have whole-building models from earlier rows.
	if _host_at(marks, Vector2(-158.65, 134.84), {}).get("key") != "smolna38":
		problems.append("indigo: the adjoining run no longer belongs to Smolna 38")
	if _host_at(marks, Vector2(-450.255, 240.437), {}).get("key") != "kiersnowska":
		problems.append("brzozowski: the adjoining run no longer belongs to Bracka 18")
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "plac3krzyzy_16"):
		problems.append("row 76: neighbouring site plac3krzyzy_16 is missing")
	# Behind the MDM blocks: each house owns its mapped block by the mean of its corners (the old white
	# Piękna 44 stood through the new one: the mean of its U-shaped outline lies in the yard).
	var behind_mdm := {"piekna_44": [Vector2(-666.48, 1174.26)], "piekna_46": [Vector2(-700.59, 1187.69), Vector2(-711.9, 1159.84)],
			"willa_struvego": [Vector2(-671.29, 1142.65)], "mokotowska_25": [Vector2(-403.57, 1425.69)],
			# Plac Mirowski: one point per old market roof, slab and tower part under the new models.
			"mirow_market": [Vector2(-1728.4, -544.3), Vector2(-1733.3, -563.7), Vector2(-1756.7, -557.8), Vector2(-1751.8, -538.4),
					Vector2(-1740.1, -541.4), Vector2(-1744.9, -560.8), Vector2(-1790.7, -482.4), Vector2(-1803.3, -491.6),
					Vector2(-1734.2, -516.0), Vector2(-1729.7, -506.3), Vector2(-1749.2, -512.3)], "mirow_stalls": [Vector2(-1666.8, -534.9)],
			"marszalkowska_111a": [Vector2(-1366.6, -558.2)], "graniczna_4": [Vector2(-1435.4, -497.4)],
			"jpii_32": [Vector2(-1901.0, -646.0), Vector2(-1911.0, -642.0)]}
	for key: String in behind_mdm:
		for at: Vector2 in behind_mdm[key]:
			if _host_at(marks, at, {}).get("key") != key or marks.keeps_lod2_roof(at):
				problems.append("%s: the old block or roof at %s would stay" % [key, at])
	# Plac Trzech Krzyży: each house owns its mapped block and its measured roof (the middle of a bent
	# outline's box falls in the yard: the old roof of Książęca 6 stood through the new one).
	var krzyzy := {"ksiazeca_6": [Vector2(-83.21, 434.38), Vector2(-85.83, 435.62)], "nowy_swiat_2": [Vector2(-107.69, 437.04),
			Vector2(-106.7, 436.95)], "nowy_swiat_4": [Vector2(-89.93, 408.88), Vector2(-95.98, 409.5)],
			"plac3krzyzy_16": [Vector2(-168.24, 464.34)]}
	for key: String in krzyzy:
		for at: Vector2 in krzyzy[key]:
			if _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the old block or roof at %s would stay" % [key, at])
	for at: Vector2 in [Vector2(-219.35, 165.64), Vector2(-246.72, 186.37), Vector2(-257.99, 155.35),
			Vector2(-251.08, 149.28)]:
		if _host_at(marks, at, {}).get("key") != "branicki_ns" or marks.keeps_lod2_roof(at):
			problems.append("branicki_ns: the mapped palace or pavilion does not belong to the model")
	for at: Vector2 in [Vector2(-249.54, 138.96), Vector2(-246.0, 168.0)]:
		if marks.replaces(at):
			problems.append("branicki_ns: replacement overlaps No. 20 or the west courtyard")
	if _host_at(marks, Vector2(-187.06, 143.34), {}).get("key") != "indigo":
		problems.append("branicki_ns: the neighbouring Indigo run lost its owner")
	if marks.sites.any(func(s: Dictionary) -> bool:
			return s["key"] in ["blk_30620658", "pf_28126423", "blk_28513084", "blk_28251553", "blk_28923906"]):
		problems.append("row 76: a superseded street block or photo front is still registered")
	# Row 80 replaces named OSM shells. LoD2 only has neighbouring runs at these three plots.
	for pair: Array in [["metropoint", Vector2(-3039.60, 377.52)], ["pauza_ochota", Vector2(-2994.29, 1598.85)],
			["polityka_bldg", Vector2(-2839.99, 1480.18)]]:
		if not marks.replaces(pair[1]) or _host_at(marks, pair[1], {}).get("key") != pair[0]:
			problems.append("%s: its mapped shell is no longer owned by the site" % pair[0])
	for pair: Array in [["metropoint", Vector2(-3043.93, 408.67)], ["pauza_ochota", Vector2(-2956.09, 1599.57)],
			["polityka_bldg", Vector2(-2867.0, 1490.26)], ["polityka_bldg", Vector2(-2862.16, 1444.41)]]:
		if marks.replaces(pair[1]):
			problems.append("%s: the neighbouring LoD2 run at %s would be dropped" % pair)
	if _host_at(marks, Vector2(-2997.76, 358.89), {}).get("key") != "crown_square":
		problems.append("metropoint: the adjacent office run no longer belongs to Crown Square")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_217950024"):
		problems.append("polityka_bldg: the old street block is still registered")
	if marks.replaces(Vector2(-2995.0, 1607.0)):
		problems.append("pauza_ochota: the open courtyard would be covered by a replacement zone")
	# Row 82: the 2018 GUGiK run spans the ZNP tower, assembly hall and ceremonial frontage.
	# Carpathia postdates the local survey coverage. It replaces its named OSM shell and photo front.
	for at: Vector2 in [Vector2(520.47, -441.53), Vector2(529.85, -444.69), Vector2(543.71, -470.01)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != "znp":
			problems.append("znp: the joint run or its attached shell at %s would stay" % at)
	var carpathia_shell := Vector2(64.865, -450.760)
	if not marks.replaces(carpathia_shell) or _host_at(marks, carpathia_shell, {}).get("key") != "carpathia":
		problems.append("carpathia: the Zajęcza 15 shell would stay")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b6124"):
		problems.append("carpathia: its old photo front would stay")
	for at: Vector2 in [Vector2(535.20, -410.90), Vector2(502.20, -452.10),
			Vector2(553.01, -407.28), Vector2(479.34, -434.32), Vector2(127.0, -446.0)]:
		if _swallowed(marks, at):
			problems.append("Powiśle row 82: the neighbouring shell or run at %s would be dropped" % at)
	for neighbour: Array in [[Vector2(19.5, -485.2), "piano_house"],
			[Vector2(575.82, -419.51), "ateneum"]]:
		if _host_at(marks, neighbour[0], {}).get("key") != neighbour[1]:
			problems.append("Powiśle row 82: the neighbour %s lost its own outline" % neighbour[1])
	# Row 83: Skorupki's LoD2 run and its two OSM appendages are all part of the bank.
	for at: Vector2 in [Vector2(-563.86, 943.87), Vector2(-577.93, 942.45), Vector2(-562.38, 928.98)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != "bfg":
			problems.append("bfg: the run or appendage at %s is not replaced" % at)
	for at: Vector2 in [Vector2(-605.17, 956.97), Vector2(-536.41, 923.17), Vector2(-556.50, 969.23)]:
		if marks.replaces(at):
			problems.append("bfg: the neighbouring LoD2 run at %s would be dropped" % at)
	# Żurawia's OSM shell and the LoD2 run it shares with Poznańska 38 are both replaced: each house has
	# its own model, and the run's plain walls stood over their fronts (2026-12-26).
	var dsp_shell := Vector2(-863.18, 736.83)
	if not marks.replaces(dsp_shell) or _host_at(marks, dsp_shell, {}).get("key") != "dsp":
		problems.append("dsp: the OSM shell would stay")
	if not marks.replaces(Vector2(-868.12, 737.86)):
		problems.append("dsp: the old LoD2 run would stand over the new fronts")
	if marks.replaces(Vector2(-850.49, 734.03)):
		problems.append("dsp: the low neighbour east of the arm would be dropped")
	var dsp_neighbours := {Vector2(-869.0, 755.0): "sf_wspolna_1529", Vector2(-835.44, 725.82): "sf_wspolna_12636"}
	for at: Vector2 in dsp_neighbours:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != dsp_neighbours[at]:
			problems.append("dsp: the neighbour at %s is missing its Wspólna model" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b1532"):
		problems.append("dsp: the old photo front is still registered")
	# Browarna 6 (-85.33, -752.58) and the yard garage (-71.45, -768.80) sit beside Radna 14;
	# church_misjonarze_radna's narrowed zone replaces Radna 14's front and chapel parts only.
	for at: Vector2 in [Vector2(-69.64, -752.48), Vector2(-66.25, -746.45), Vector2(-71.60, -757.90)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "church_misjonarze_radna":
			problems.append("church_misjonarze_radna: Radna 14 part at %s is not replaced" % at)
	for at: Vector2 in [Vector2(-85.33, -752.58), Vector2(-84.99, -752.59), Vector2(-71.45, -768.80)]:
		if _swallowed(marks, at):
			problems.append("church_misjonarze_radna: neighbour at %s would be dropped" % at)
	if dropped < 3 or kept < 3:
		problems.append("the zone test found %d buildings to drop and %d to keep (map changed?)" % [dropped, kept])
	print("check_sites: zones: %d buildings dropped under the sites, %d neighbours kept" % [dropped, kept])
	# Row 71: TVP and its Moniuszki return share a run. NSA replaces both court
	# buildings and the small Jasna service wing, including centres in the rear notch.
	var powstancow_runs := {
		Vector2(-781.85, -149.89): "tvp_powstancow",
		Vector2(-777.75, 22.12): "nsa",
		Vector2(-772.91, 6.07): "nsa",
		Vector2(-728.36, 38.9): "nsa",
	}
	for at: Vector2 in powstancow_runs:
		var key: String = powstancow_runs[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
				or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: does not replace its LoD2 run at %s" % [key, at])
	for at: Vector2 in [Vector2(-762.19, -156.97), Vector2(-792.46, -136.7),
			Vector2(-776.12, 17.07), Vector2(-771.5, 7.82), Vector2(-728.96, 36.88),
			Vector2(-691.48, 26.07), Vector2(-765.9, 52.61)]:
		var host: String = _host_at(marks, at, {}).get("key", "")
		if host not in ["tvp_powstancow", "nsa"] or not marks.replaces(at):
			problems.append("row 71: fallback shell would stay at %s" % at)
	if _host_at(marks, Vector2(-776.15, -186.07), {}).get("key") != "hotel_warszawa":
		problems.append("tvp_powstancow: the Prudential no longer owns its run")
	for at: Vector2 in [Vector2(-791.13, -7.76), Vector2(-746.24, 13.57), Vector2(-724.83, 56.71)]:
		if marks.replaces(at):
			problems.append("row 71: neighbouring LoD2 run would be dropped at %s" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["pf_b6843", "pf_b361", "blk_263930393"]):
		problems.append("row 71: a replaced photo front or Boduena street block still has a site")
	# Row 72: the Electronics comb and six LoD2 annex runs, the ITB slab and the canteen.
	# The OSM shell centres are included because the ITB connector shifts its vertex mean.
	var nowowiejska_runs := {
		"pw_elektroniki": [Vector2(-829.60, 1666.87), Vector2(-829.29, 1658.54),
			Vector2(-829.99, 1669.29), Vector2(-784.61, 1671.49), Vector2(-783.54, 1642.66),
			Vector2(-872.88, 1637.47), Vector2(-873.85, 1666.41), Vector2(-829.40, 1669.97)],
		"itb": [Vector2(-1049.61, 1712.13), Vector2(-1029.31, 1715.69)],
		"stolowka_pw": [Vector2(-989.66, 1666.84), Vector2(-986.42, 1664.40)],
	}
	var nowowiejska_neighbours := {
		"pw_elektroniki": [Vector2(-744.50, 1715.0), Vector2(-786.02, 1709.13), Vector2(-842.52, 1725.5)],
		"itb": [Vector2(-1081.02, 1731.94), Vector2(-962.28, 1711.73), Vector2(-962.98, 1712.76)],
		"stolowka_pw": [Vector2(-1047.85, 1660.7), Vector2(-1098.00, 1673.07), Vector2(-988.19, 1641.17)],
	}
	for key: String in nowowiejska_runs:
		for at: Vector2 in nowowiejska_runs[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: its LoD2 run or OSM shell would stay at %s" % [key, at])
		for at: Vector2 in nowowiejska_neighbours[key]:
			if marks.replaces(at):
				problems.append("%s: the neighbouring shell at %s would be dropped" % [key, at])
	if _host_at(marks, Vector2(-987.0, 1605.0), {}).get("key") != "itc" \
			or marks.skin_of("politechnika").is_empty():
		problems.append("row 72: a neighbouring Politechnika landmark lost its original owner")
	# Row 87: the market and glass office have named shells. Polna Corner also
	# takes the two restored tenement shells and both historic LoD2 runs.
	var polna_shells := {"bazar_polna": [90], "polna_corner": [6169, 6170, 6171]}
	for key: String in polna_shells:
		for i: int in polna_shells[key]:
			var at := _centre(data["buildings"][i]["p"])
			if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: OSM shell at %s is not replaced" % [key, at])
	for at: Vector2 in [Vector2(-622.057, 1678.103), Vector2(-627.120, 1709.539)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != "polna_corner":
			problems.append("polna_corner: historic LoD2 run at %s is not fully replaced" % at)
	# The detached market pavilion, red and green roofs and west corner house stay.
	for at: Vector2 in [Vector2(-744.183, 1715.109), Vector2(-648.186, 1701.112),
			Vector2(-640.398, 1682.392), Vector2(-656.164, 1678.214), Vector2(-680.660, 1655.194)]:
		if marks.replaces(at):
			problems.append("Polna row 87: neighbouring LoD2 run at %s would be dropped" % at)
	# Row 88 owns the Prima Court run and all four Roma runs.
	var row88_runs := {
		"prima_court": [Vector2(-1789.33, 908.41), Vector2(-1793.3, 905.4)],
		"dom_katolicki_roma": [Vector2(-1116.32, 715.65), Vector2(-1121.79, 749.4),
				Vector2(-1098.71, 733.07), Vector2(-1091.87, 763.25)],
	}
	for owner: String in row88_runs:
		for at: Vector2 in row88_runs[owner]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != owner:
				problems.append("row 88: %s does not replace its shell or run at %s" % [owner, at])
	# The adjacent garage roofs and parish ranges keep their map geometry.
	for at: Vector2 in [Vector2(-1777.21, 886.31), Vector2(-1770.01, 877.41),
			Vector2(-1756.06, 932.40), Vector2(-1776.58, 941.05),
			Vector2(-1154.13, 765.13), Vector2(-1166.68, 738.5)]:
		if marks.replaces(at):
			problems.append("row 88: neighbouring run or shell %s would be dropped" % at)
	if _host_at(marks, Vector2(-1126.47, 670.57), {}).get("key") == "dom_katolicki_roma":
		problems.append("row 88: Roma claims the former Bank Rolny across Nowogrodzka")
	if marks.sites.any(func(s: Dictionary) -> bool:
			return s["key"] in ["blk_118254319", "pf_lod4810", "pf_lod4811"]):
		problems.append("row 88: a superseded Roma front is still registered")
	# Row 91: the three named shells and their surveyed runs, with the surrounding yards and roofs kept.
	var row91_centres := {
		"szkola_biznesu": [Vector2(-1591.71, 1227.12), Vector2(-1592.32, 1225.87)],
		"kancelaria_wum": [Vector2(-1538.37, 1026.38), Vector2(-1535.14, 1021.54)],
		"klinika_dermatologiczna": [Vector2(-1692.65, 1152.74), Vector2(-1681.33, 1152.49)],
	}
	for key: String in row91_centres:
		for at: Vector2 in row91_centres[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the original shell or LoD2 run at %s would stay" % [key, at])
	# Row 206 now checks the former neighbour at (-1503.28, 1068.48) as Forensic Medicine.
	for at: Vector2 in [Vector2(-1604.39, 1316.81), Vector2(-1567.18, 1082.51),
			Vector2(-1672.42, 1120.11), Vector2(-1590.39, 1125.81),
			Vector2(-1649.63, 1130.90)]:
		if marks.replaces(at) and not marks.keeps_lod2_roof(at):
			problems.append("row 91: the neighbouring run at %s would be replaced" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_961448731"):
		problems.append("kancelaria_wum: the old street block is still registered")
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_961448765"):
		problems.append("kancelaria_wum: the neighbouring Oczki street block is missing")
	# Row 92: both OSM shell centres, and the bounds centre of each LoD2 run.
	var powisle_replacements := {
		"dziennikarstwa": [Vector2(-244.73, -1324.36), Vector2(-251.72, -1348.58),
			Vector2(-243.96, -1345.11)],
		"artes_liberales": [Vector2(-60.39, -1090.31), Vector2(-62.51, -1089.74),
			Vector2(-44.82, -1091.67), Vector2(-38.83, -1097.77), Vector2(-56.18, -1092.33),
			Vector2(-55.38, -1080.69), Vector2(-77.63, -1091.77), Vector2(-67.70, -1073.19)],
		# The Dobra neighbours now have their own surveyed rows (2894 and 2874).
		"mariensztat_dobra": [Vector2(-299.57, -1295.51), Vector2(-314.62, -1322.79)],
	}
	for key: String in powisle_replacements:
		for at: Vector2 in powisle_replacements[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: shell or LoD2 run at %s would survive its model" % [key, at])
	# The remaining mapped neighbours by Dom Ogrodnika and Dobra 72.
	for at: Vector2 in [Vector2(-19.36, -1133.55), Vector2(-106.10, -1072.15)]:
		if _swallowed(marks, at):
			problems.append("UW Powiśle: the neighbouring shell at %s would be dropped" % at)
	# The annex at (-106, -1134) has its own model since 2026-12-24 (kladka_west.gd).
	if _host_at(marks, Vector2(-106.24, -1134.46), {}).get("key") != "karowa_corner_pavilions":
		problems.append("karowa_corner_pavilions: the annex at (-106.24, -1134.46) would lose its own model")
	if _host_at(marks, Vector2(-162.70, -1401.03), {}).get("key") != "bulwary_pawilony":
		problems.append("dziennikarstwa: the bridge-approach pavilion would lose its own model")
	# Row 95: Komuna owns its two west attachments. Wilcza 64 owns only the former museum.
	for at: Vector2 in [Vector2(-1276.02, 787.14), Vector2(-1278.69, 787.44),
			Vector2(-1305.12, 803.88), Vector2(-1305.45, 805.58),
			Vector2(-1301.28, 792.77), Vector2(-1300.99, 792.95)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
				or _host_at(marks, at, {}).get("key") != "komuna_warszawa":
			problems.append("komuna_warszawa: owned shell or LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(-1015.19, 1115.49), Vector2(-1016.05, 1111.82)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
				or _host_at(marks, at, {}).get("key") != "muzeum_zoologii":
			problems.append("muzeum_zoologii: owned shell or LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(-1284.7, 839.3), Vector2(-1016.0, 1125.0),
			Vector2(-1000.0, 1107.7), Vector2(-998.75, 1108.0), Vector2(-988.3, 1098.7)]:
		if marks.replaces(at):
			problems.append("row 95: the forecourt or neighbouring shell/run at %s would be covered" % at)
	# No. 29 stays a separate school street block. The two superseded street blocks are skipped.
	if not marks.sites.any(func(s: Dictionary) -> bool:
			var centre := Vector2(-1263.5, 833.3)
			return s.has("block") and Geometry2D.is_point_in_polygon(centre, s["raw"])):
		problems.append("komuna_warszawa: Emilii Plater 29 lost its own street block")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_118252397", "blk_13384786"]):
		problems.append("row 95: a superseded street block would still draw")
	# Row 96 owns the institute's named run and Osnos's court-centred run.
	var row96_runs := {Vector2(-1761.95, -739.59): "mik", Vector2(-1840.51, 75.96): "kamienica_osnosa"}
	for at: Vector2 in row96_runs:
		var key: String = row96_runs[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: does not replace its full LoD2 run at %s" % [key, at])
	# Keep the school and its service pieces, and the run and shell of Ciepła 3.
	for at: Vector2 in [Vector2(-1783.74, -769.39), Vector2(-1773.68, -774.46),
			Vector2(-1736.22, -761.28), Vector2(-1720.83, -717.0), Vector2(-1847.53, 46.33),
			Vector2(-1843.56, 44.94)]:
		if row96_runs.values().has(_host_at(marks, at, {}).get("key")):
			problems.append("row 96: the neighbouring building at %s would be dropped" % at)
	# Row 97: the named OSM shell and the LoD2 bounds centre belong to each replacement.
	var lazienkowska_runs := {
		"strzelnica_legia": [Vector2(1395.42, 1521.0), Vector2(1390.85, 1521.76)],
		"wiselka": [Vector2(2082.25, 937.43), Vector2(2086.02, 933.61)],
	}
	for key: String in lazienkowska_runs:
		for at: Vector2 in lazienkowska_runs[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: its OSM shell or LoD2 run would stay at %s" % [key, at])
	# Preserve the section office and its kiosk, plus the red-roofed house and its outbuildings.
	for at: Vector2 in [Vector2(1353.97, 1489.9), Vector2(1352.44, 1492.02), Vector2(1349, 1478),
			Vector2(2128.57, 979.25), Vector2(2127, 980), Vector2(2141, 978),
			Vector2(2146, 992), Vector2(2140, 1001), Vector2(2149, 985), Vector2(2153, 990)]:
		if marks.replaces(at):
			problems.append("row 97: the office or neighbouring shell/run at %s would be dropped" % at)
	# Row 98 replaces the OSM shell at Wiślana 6, which has no dedicated LoD2 run.
	# The adjoining No. 4 gatehouse and No. 8 keep their LoD2 runs.
	var bursa_shells := 0
	for bld: Dictionary in data["buildings"]:
		if bld.get("name", "") == "Bursa Salezjańska dla Młodzieży Męskiej imienia Księdza Siemca":
			bursa_shells += 1
			var at := _centre(bld["p"])
			if marks.keeps_building(bld) or not marks.replaces(at) \
					or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != "bursa_salezjanska":
				problems.append("bursa_salezjanska: the Wiślana 6 OSM shell would stay")
	if bursa_shells != 1:
		problems.append("bursa_salezjanska: expected one mapped Wiślana 6 outline")
	for at: Vector2 in [Vector2(-94.00, -897.54), Vector2(-152.59, -880.96),
			Vector2(-94.4, -897.8), Vector2(-152.5, -882.3),
			Vector2(-57.61, -915.59), Vector2(-38.57, -934.19), Vector2(-51.6, -923),
			Vector2(-68, -933), Vector2(-32, -925)]:
		if _swallowed(marks, at):
			problems.append("bursa_salezjanska: the neighbouring shell or LoD2 run at %s would be dropped" % at)
	# The demolished shell at (-115.0, -837.0) sits inside Dobra 55 Stage 2 and is now replaced by dobra55.
	if not marks.replaces(Vector2(-115.0, -837.0)) or _host_at(marks, Vector2(-115.0, -837.0), {}).get("key") != "dobra55":
		problems.append("dobra55: the demolished box at (-115.0, -837.0) inside Stage 2 should be replaced by dobra55")
	# Nowowiejska 37A replaces the plain map boxes inside the school + Internat zone while leaving outside neighbours untouched.
	for at: Vector2 in [Vector2(-1449.4, 1618.1), Vector2(-1483.7, 1555.8)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != "nowowiejska":
			problems.append("nowowiejska: plain map box at %s should be replaced by nowowiejska" % at)
	for at: Vector2 in [Vector2(-1457.4, 1641.0), Vector2(-1392.2, 1556.9), Vector2(-1522.3, 1597.0)]:
		if marks.replaces(at):
			problems.append("nowowiejska: neighbouring building at %s should not be dropped" % at)
	# Row 99 divides one OSM shell and its four LoD2 runs at the passage between the blocks.
	var graniczna_runs := {
		"graniczna_a": [Vector2(-1434.52, -395.15), Vector2(-1457.92, -390.88)],
		"graniczna_b": [Vector2(-1442.2, -414.6), Vector2(-1445.84, -427.14), Vector2(-1422.10, -415.59)],
	}
	for key: String in graniczna_runs:
		for at: Vector2 in graniczna_runs[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: estate shell or LoD2 run at %s is not replaced by its model" % [key, at])
	for at: Vector2 in [Vector2(-1507.29, -455.21),
			Vector2(-1500.0, -415.76), Vector2(-1522.75, -381.94), Vector2(-1383.6, -402.1),
			Vector2(-1370.8, -410.3), Vector2(-1377.8, -393.9), Vector2(-1367.2, -463.9),
			Vector2(-1396.2, -439.6)]:
		if marks.replaces(at):
			problems.append("Graniczna row 99: the neighbouring run or outline at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b2162"):
		problems.append("Graniczna row 99: the old estate photo front is still registered")
	# Row 100: target the OSM centres and the LoD2 run centres independently.
	var row_100_replacements := {
		Vector2(-1961.0, -1815.0): "dom_studencki_4",
		Vector2(-1960.55, -1814.82): "dom_studencki_4",
		Vector2(-3093.07, -1605.81): "bursa_6",
		Vector2(-3099.30, -1615.66): "bursa_6",
		Vector2(-3093.09, -1587.77): "bursa_6",
		Vector2(-3114.8, -1620.0): "bursa_6", # The low west link is in the north LoD2 run.
		Vector2(-2168.46, -1420.83): "sp_210",
		Vector2(-2168.11, -1422.18): "sp_210",
		Vector2(-2196.90, -1398.95): "sp_210",
		Vector2(-2201.00, -1398.89): "sp_210",
		Vector2(-2172.05, -1403.25): "sp_210", # Unnamed bridge.
		Vector2(-1986.96, -1765.64): "sf_muranow_polin_1331", # Zamenhofa 10 has its own fronts since 2026-12-24.
	}
	for at: Vector2 in row_100_replacements:
		var key: String = row_100_replacements[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: its shell or LoD2 run is not replaced at %s" % [key, at])
	var row_100_kept := {
		Vector2(-1936.54, -1878.27): "dormitory yard building",
		Vector2(-1879.09, -1819.38): "housing east of the dormitory",
		Vector2(-3118.5, -1599.0): "Konarski school",
		Vector2(-3098.0, -1611.0): "Bursa courtyard",
		Vector2(-2243.48, -1482.93): "slab north of the pitch",
		Vector2(-2108.77, -1449.38): "housing across Karmelicka",
		Vector2(-2251.55, -1356.95): "Pawiak grounds",
		Vector2(-2191.0, -1420.0): "SP 210 courtyard",
	}
	for at: Vector2 in row_100_kept:
		if marks.replaces(at) or not _host_at(marks, at, {}).is_empty():
			problems.append("row 100: %s would be replaced at %s" % [row_100_kept[at], at])
	# Row 201: each hotel owns its LoD2 runs and its mapped wings and podium.
	var hotel_centres := {
		"mercure_grand": [Vector2(-348.89, 697.91), Vector2(-353.07, 699.29),
			Vector2(-370.28, 719.47), Vector2(-338.10, 713.68), Vector2(-373.13, 679.11)],
		"mercure_centrum": [Vector2(-1553.87, 339.44), Vector2(-1554.42, 344.34),
			Vector2(-1556.17, 334.70), Vector2(-1548.63, 355.68)],
	}
	for key: String in hotel_centres:
		for at: Vector2 in hotel_centres[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: its LoD2 run or OSM shell at %s would stay" % [key, at])
	# Preserve the service shed, apartment, school and tenements that the city draws.
	for at: Vector2 in [Vector2(-308.03, 709.96), Vector2(-440.91, 724.55), Vector2(-310.89, 757.02),
			Vector2(-1607.39, 290.98), Vector2(-1586.93, 285.31)]:
		if _swallowed(marks, at):
			problems.append("Row 201: the neighbouring run at %s would be dropped" % at)
	# Złota 44 and the mall already have their own model owners.
	for at: Vector2 in [Vector2(-1470.08, 307.17), Vector2(-1482.51, 401.18)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key", "") in hotel_centres:
			problems.append("mercure_centrum: the neighbouring landmark at %s lost its replacement" % at)
	# Row 202: the named Mysia wing has no complete LoD2 run in this snapshot.
	# BGK already drops the two elevated OSM roof parts now built on Mysia.
	var row202_replacements := {
		Vector2(-274.0, 365.0): "pge_hq",
		Vector2(-289.0, 357.0): "bgk",
		Vector2(-312.0, 364.0): "bgk",
		Vector2(-248.70, 324.28): "bgk",
		Vector2(-354.99, 367.81): "vitkac",
		Vector2(-42.28, 416.97): "centrum_gieldowe",
		Vector2(-39.60, 402.04): "centrum_gieldowe",
		Vector2(-41.60, 432.41): "centrum_gieldowe",
		Vector2(-65.35, 512.69): "ethos",
	}
	for at: Vector2 in row202_replacements:
		var owner: String = row202_replacements[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != owner:
			problems.append("Row 202: %s does not own the replacement at %s" % [owner, at])
	for at: Vector2 in [Vector2(-255.93, 412.87), Vector2(-228.20, 387.31),
			Vector2(-62.79, 402.59)]:
		if _taken_from(marks, at):
			problems.append("Row 202: the neighbouring building at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b9159"):
		problems.append("centrum_gieldowe: the replaced exchange photo front is still registered")
	# Row 203 replaces each named office and the LoD2 or OSM parts of its main volumes.
	var atrium_runs := {
		"atrium_centrum": [Vector2(-1943.15, -426.55), Vector2(-1946.25, -448.36),
			Vector2(-1946.34, -399.06), Vector2(-1922.40, -396.07)],
		"atrium_plaza": [Vector2(-1991.90, -549.50), Vector2(-1969.14, -546),
			Vector2(-1997.40, -546.40), Vector2(-2014.28, -537.25)],
		"deloitte_house": [Vector2(-1858.58, -101.08), Vector2(-1867.60, -83.20),
			Vector2(-1847.95, -56.71)],
	}
	for key: String in atrium_runs:
		for at: Vector2 in atrium_runs[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: its mapped shell or LoD2 run would stay at %s" % [key, at])
	# The red-roof houses and the square stay with the base city.
	for at: Vector2 in [Vector2(-1995, -471), Vector2(-1940, -496),
			Vector2(-2006, -506), Vector2(-1903, -58)]:
		if marks.replaces(at):
			problems.append("row 203: the neighbouring building or square at %s would be covered" % at)
	# The west slab stays a street block. Row 208 checks that Wise Point owns its outline.
	var west_slab := Vector2(-1995, -407)
	if not marks.sites.any(func(site: Dictionary) -> bool:
			return site["key"] == "blk_947215039" and site.has("block") \
					and Geometry2D.is_point_in_polygon(west_slab, site["raw"])) \
			or not _host_at(marks, west_slab, {}).is_empty():
		problems.append("row 203: the neighbouring western block would lose its outline")
	if _host_at(marks, Vector2(-1864, -152), {}).get("key") != "jp2_21":
		problems.append("deloitte_house: Westin would lose its own outline")

	# Row 204: include the courtyard-centred City Hall run and the UOKiK low service wing.
	var row204_runs := {
		"ministerstwo_rozwoju": [Vector2(-175.8, 612.5)],
		"urzad_miasta": [Vector2(-869.9, -415.0)],
		"uokik": [Vector2(-739.1, -54.6), Vector2(-737.0, -11.4)],
	}
	var row204_parts := {
		"ministerstwo_rozwoju": [12851, 12850, 11197, 11196],
		"urzad_miasta": [3202],
		"uokik": [11764, 11706, 11707, 7237, 11722],
	}
	for key: String in row204_runs:
		var centres: Array = row204_runs[key].duplicate()
		for part: int in row204_parts[key]:
			centres.append(_centre(data["buildings"][part]["p"]))
		for at: Vector2 in centres:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: its LoD2 run or OSM shell at %s would stay" % [key, at])
	# Protect the existing owners as well as the unmodelled runs beyond the site boundaries.
	for at: Vector2 in [Vector2(-174.1, 550.2), Vector2(-899.8, -424.3), Vector2(-868.2, -358.9),
			Vector2(-751.7, 0.2), Vector2(-762.4, -25.4), Vector2(-793.0, -95.8), Vector2(-802.6, -438.1)]:
		if _host_at(marks, at, {}).get("key", "") in row204_runs:
			problems.append("Row 204: the neighbouring run at %s would be replaced" % at)
	var row204_neighbours := {Vector2(-281.96, 570.99): "min_funduszy",
		Vector2(-111.0, 541.0): "aleksander", Vector2(-817.14, -430.74): "muzeum_etnograficzne"}
	for at: Vector2 in row204_neighbours:
		if _host_at(marks, at, {}).get("key") != row204_neighbours[at]:
			problems.append("Row 204: the neighbouring model at %s lost its run" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_1503421", "blk_221747819", "blk_28892242"]):
		problems.append("Row 204: a replaced street block is still registered")

	# Row 205: LoD2 run centres and the OSM shell points captured by the landmark zones.
	var row205_replacements := {
		Vector2(-1844.7, -1104.3): "opera_kameralna",
		Vector2(-1813.5, -1105.65): "opera_kameralna",
		Vector2(-1792.9, -1136.15): "opera_kameralna",
		Vector2(-1774.0, -1090.3): "opera_kameralna",
		Vector2(-1122.0, -152.0): "central_point",
		Vector2(-1122.0, -162.0): "central_point",
		Vector2(-1137.0, -141.0): "central_point",
		Vector2(-1552.15, -10.4): "igrek",
		Vector2(-1550.65, -51.3): "igrek",
		Vector2(-1596.1, -48.6): "igrek",
		Vector2(-1559.0, -67.0): "igrek",
		Vector2(-1437.2, -304.8): "kam_brenkina",
		Vector2(-1442.0, -295.0): "kam_brenkina",
		Vector2(-1432.0, -329.0): "kam_brenkina",
		Vector2(-1980.4, -822.3): "kam_trachtenberga",
		Vector2(-1970.0, -829.0): "kam_trachtenberga",
		Vector2(-1957.4, -755.4): "jp2_wschod",
		Vector2(-1960.1, -754.8): "jp2_wschod",
	}
	for at: Vector2 in row205_replacements:
		var owner: String = row205_replacements[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != owner:
			problems.append("Row 205: %s does not own the replaced shell or run at %s" % [owner, at])
	for at: Vector2 in [Vector2(-1840.0, -1132.0), Vector2(-1585.6, -15.75),
			Vector2(-1997.95, -829.5)]:
		if marks.replaces(at):
			problems.append("Row 205: the neighbouring building at %s would be dropped" % at)
	if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_98345944") \
			or not _host_at(marks, Vector2(-1481.75, -327.5), {}).is_empty():
		problems.append("Row 205: Brenkin's stepped neighbour lost its separate street-block model")
	var row205_other_sites := {
		Vector2(-1751.0, -1108.1): "church_reformowany",
		Vector2(-1205.85, -255.0): "pasta",
	}
	for at: Vector2 in row205_other_sites:
		if _host_at(marks, at, {}).get("key") != row205_other_sites[at]:
			problems.append("Row 205: %s lost its separate site at %s" % [row205_other_sites[at], at])
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b374"):
		problems.append("opera_kameralna: the replaced photo front is still registered")

	# Row 206: the whole SwedeCenter slab, both medical buildings and Park Avenue's L.
	var row206_replacements := {
		"swedecenter": [Vector2(-1859.19, 769.69), Vector2(-1870.96, 780.15), Vector2(-1858.25, 785.55),
			Vector2(-1910.91, 788.89), Vector2(-1798.27, 746.80)],
		"collegium_anatomicum": [Vector2(-1503.28, 1068.48), Vector2(-1509.42, 1067.34),
			Vector2(-1458.28, 981.74), Vector2(-1449.02, 984.60)],
		"park_avenue": [Vector2(-1263.71, 908.44), Vector2(-1264.34, 912.59), Vector2(-1269.95, 910.58),
			Vector2(-1275.87, 936.06), Vector2(-1298.70, 943.68), Vector2(-1284.62, 945.98)],
	}
	for key: String in row206_replacements:
		for at: Vector2 in row206_replacements[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("row 206: %s leaves an original shell or LoD2 run at %s" % [key, at])
	for at: Vector2 in [Vector2(-1893.31, 733.76), Vector2(-1885.93, 728.69),
			Vector2(-1567.18, 1082.51), Vector2(-1448.99, 1045.78), Vector2(-1495.80, 987.69),
			Vector2(-1255.79, 962.86), Vector2(-1328.47, 922.70)]:
		if marks.replaces(at):
			problems.append("row 206: neighbouring shell or LoD2 run at %s would be replaced" % at)

	# Row 207: Astoria postdates its LoD2 coverage. Its three OSM ranges and
	# recessed base are replaced. Jasna and the hotel also replace LoD2 runs.
	var row207_replacements := {
		"astoria": [Vector2(-729, 98), Vector2(-693, 75), Vector2(-659, 70), Vector2(-746, 96)],
		"centrum_jasna": [Vector2(-857.14, -141.89), Vector2(-864, -159), Vector2(-871, -148)],
		"hotel_mazowiecki": [Vector2(-720.79, -381.52), Vector2(-728, -382), Vector2(-715, -383)],
		# The hotel's two neighbours in the row have models of their own.
		"mazowiecka_12": [Vector2(-734.66, -419.75)],
		"mazowiecka_6_8": [Vector2(-727, -352)],
	}
	var row207_neighbours := {
		"astoria": [Vector2(-724.83, 56.71), Vector2(-653.17, 114.66)],
		"centrum_jasna": [Vector2(-882.25, -111.92)],
		"hotel_mazowiecki": [Vector2(-687.13, -394.98)],
	}
	for key: String in row207_replacements:
		for at: Vector2 in row207_replacements[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the run or outline at %s is not fully replaced by its model" % [key, at])
		for at: Vector2 in row207_neighbours.get(key, []):
			if _lost(marks, at, key):
				problems.append("%s: the neighbouring run at %s would be dropped" % [key, at])
	if _host_at(marks, Vector2(-678.08, 122.88), {}).get("key") != "sf_zgoda_12249":
		problems.append("astoria: the neighbouring Zgoda house lost its street-front site")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_306124863", "pf_b11867"]):
		problems.append("Row 207: a superseded street block or photo front is still registered")

	# Row 208: the two old Tamka LoD2 runs, the hotel shells, and the two avenue office plots.
	var row208_runs := {
		"motel_one": [Vector2(-104.5, -319.6), Vector2(-73.2, -330.2)],
		"holiday_inn": [Vector2(-2015.4, 492.6), Vector2(-2019.6, 470.1)],
		"wise_point": [Vector2(-1829.2, -2.2), Vector2(-1849.2, 3.9)],
		"life_building": [Vector2(-1918.4, -338.5)],
	}
	for key: String in row208_runs:
		for at: Vector2 in row208_runs[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: its mapped shell or LoD2 run at %s would stay" % [key, at])
	for at: Vector2 in [Vector2(-106.6, -347.3), Vector2(-73.6, -353.6),
			Vector2(-132.3, -318.3), Vector2(-1847.5, 46.3), Vector2(-1901, -294)]:
		if _swallowed(marks, at):
			problems.append("row 208: the neighbouring run at %s would be dropped" % at)
	var row208_neighbours := {
		Vector2(-2011.5, 429.3): "sienna_center", Vector2(-1997, 555): "krongold",
		Vector2(-1847.95, -56.71): "deloitte_house", Vector2(-1943.15, -426.55): "atrium_centrum",
	}
	for at: Vector2 in row208_neighbours:
		if _host_at(marks, at, {}).get("key") != row208_neighbours[at]:
			problems.append("row 208: %s would lose its own outline at %s" % [row208_neighbours[at], at])
	if marks.sites.any(func(site: Dictionary) -> bool: return site["key"] in ["blk_242689576", "blk_32125677"]):
		problems.append("row 208: an old avenue street block is still registered")

	# Row 209: the OSM means and LoD2 bounds centres must belong to their own sites.
	var row209_runs := {
		"lilpopow_warecka": [Vector2(-655.78, 171.58), Vector2(-655.72, 171.11)],
		"rezydencja_warecka": [Vector2(-575.25, -52.92), Vector2(-574.26, -47.42)],
		"arkada": [Vector2(576.65, -19.25), Vector2(577.69, -19.37)],
	}
	for key: String in row209_runs:
		for at: Vector2 in row209_runs[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: OSM or LoD2 at %s has no replacement" % [key, at])
	# The two neighbours are now whole street fronts and still own their runs at the party wall.
	var warecka_neighbours := {
		Vector2(-683.15, 183.71): "sf_chmielna_plater_342",
		Vector2(-690.46, 154.14): "sf_chmielna_plater_346",
	}
	for at: Vector2 in warecka_neighbours:
		if _host_at(marks, at, {}).get("key") != warecka_neighbours[at]:
			problems.append("lilpopow_warecka: %s would lose its run at %s" % [warecka_neighbours[at], at])
	# The viaduct's west gate building and south housing stay ordinary city fabric.
	for at: Vector2 in [Vector2(497.63, 19.34), Vector2(635.82, 1.09)]:
		if marks.replaces(at):
			problems.append("Row 209: the neighbouring LoD2 run at %s would be dropped" % at)
	if _host_at(marks, Vector2(-550.39, -19.08), {}).get("key") != "restaura_gorskiego":
		problems.append("rezydencja_warecka: Restaura's separate replacement zone would be lost")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_29021441"):
		problems.append("lilpopow_warecka: the replaced street block is still registered")
	# Row 210: OSM shell vertex means and LoD2 run bounds centres. Row 92 below covers both UW sites.
	var row_210 := {
		"biurowiec_sklepienie": [Vector2(-1041.30, -1160.20), Vector2(-1040.34, -1162.89)],
		"helvetia": [Vector2(-237.00, -467.80), Vector2(-244.90, -466.26),
			Vector2(-225.46, -483.47), Vector2(-220.60, -459.20)],
		"zus_senatorska": [Vector2(-873.92, -1319.55), Vector2(-886.50, -1325.20),
			Vector2(-877.50, -1317.50), Vector2(-869.40, -1313.40), Vector2(-860.50, -1307.70),
			Vector2(-848.50, -1300.00)],
		"prokuratura_praga": [Vector2(909.20, -1723.10), Vector2(908.21, -1720.91)],
		"kamienica_rozyckiego": [Vector2(675.90, -1888.00), Vector2(674.94, -1888.52),
			Vector2(692.90, -1891.90), Vector2(692.80, -1890.68),
			Vector2(680.20, -1869.30), Vector2(679.19, -1867.67)],
	}
	for key: String in row_210:
		for at: Vector2 in row_210[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: OSM shell or LoD2 run at %s survives its replacement" % [key, at])
	# Ordinary shells and runs beside the row keep their map geometry.
	for at: Vector2 in [
			Vector2(-268.22, -504.45), Vector2(-236.03, -498.65), Vector2(-232.29, -489.05),
			Vector2(-861.49, -1280.81), Vector2(-875.85, -1260.35), Vector2(885.06, -1702.42),
			Vector2(695.99, -1869.00), Vector2(703.51, -1904.83)]:
		if _swallowed(marks, at) and not marks.keeps_lod2_roof(at):
			problems.append("Row 210: neighbouring shell or run at %s would be dropped" % at)
	for entry: Array in [["jablonowskich", Vector2(-985.58, -1185.83)],
			["church_alberta", Vector2(-1074.93, -1126.85)],
			["biskupow_krakowskich", Vector2(-831.85, -1342.59)], ["na_okrzei", Vector2(658.10, -1862.60)]]:
		if _host_at(marks, entry[1], {}).get("key") != entry[0]:
			problems.append("row 210: the neighbouring %s site lost its outline" % entry[0])
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b914"):
		problems.append("prokuratura_praga: the replaced photo front is still registered")
	# Bielańska 1 bar pavilion (resort): replaces OSM building 3364, keeps the 4-storey flats behind it.
	if not marks.replaces(Vector2(-1151.0, -1094.0)) or _host_at(marks, Vector2(-1151.0, -1094.0), {}).get("key") != "resort":
		problems.append("resort: OSM box 3364 at (-1151, -1094) is not replaced by resort")
	if _host_at(marks, Vector2(-1170.2, -1099.4), {}).get("key") == "resort":
		problems.append("resort: neighbouring apartment block at (-1170, -1099) would be dropped")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "pf_b3364"):
		problems.append("resort: superseded photo front pf_b3364 is still registered")

	# Marszałkowska 115 owns outline 386 and the LoD2 run centred inside its court.
	for at: Vector2 in [Vector2(-1432.13, -805.38), Vector2(-1427.55, -809.05)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != "bank_marszalkowska":
			problems.append("bank_marszalkowska: the map box or LoD2 run at %s survives" % at)
	for at: Vector2 in [Vector2(-1425.0, -875.0), Vector2(-1427.0, -723.0)]:
		if _host_at(marks, at, {}).get("key") == "bank_marszalkowska":
			problems.append("bank_marszalkowska: replacement reaches the neighbouring building at %s" % at)

	# Row 211: the hotel has no LoD2 run. Replace its named envelope and all twelve OSM parts,
	# including the arcade piers and the low cover at the court's north edge.
	for at: Vector2 in [Vector2(-1718.1, -2226.6), Vector2(-1730.08, -2241.90),
			Vector2(-1728.40, -2244.96), Vector2(-1706.80, -2249.68), Vector2(-1709.10, -2218.70),
			Vector2(-1715.18, -2217.90), Vector2(-1721.13, -2217.05), Vector2(-1727.10, -2216.20),
			Vector2(-1733.10, -2215.40), Vector2(-1739.10, -2214.60), Vector2(-1746.10, -2213.83),
			Vector2(-1751.45, -2213.10), Vector2(-1756.80, -2212.38)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
				or _host_at(marks, at, {}).get("key") != "ibis_stare_miasto":
			problems.append("ibis_stare_miasto: mapped hotel part at %s would stay" % at)
	for at: Vector2 in [Vector2(-1774.25, -2213.57), Vector2(-1730.0, -2262.0)]:
		if marks.replaces(at):
			problems.append("ibis_stare_miasto: the kiosk or service lane at %s would be dropped" % at)
	var north_gate := Vector2(-1749.53, -2279.47)
	var north_gate_kept := false
	for site: Dictionary in marks.sites:
		if site["key"] == "blk_1495277448":
			for zone: PackedVector2Array in site["zone"]:
				north_gate_kept = north_gate_kept or Geometry2D.is_point_in_polygon(north_gate, zone)
	if not north_gate_kept or not marks.replaces(north_gate) or not _host_at(marks, north_gate, {}).is_empty():
		problems.append("ibis_stare_miasto: North Gate lost its separate street-block replacement")

	# Row 212: LoD2 bounds centres and OSM shell centres for the two named whole buildings.
	var row_212_runs := {
		"warsaw_towers": [Vector2(-1488.98, 251.92), Vector2(-1512.05, 263.33),
			Vector2(-1491.5, 252.1), Vector2(-1506.5, 259.2), Vector2(-1522.9, 280.8)],
		"dworzec_gdanski": [Vector2(-2005.93, -2707.18), Vector2(-2007.9, -2717.8),
			Vector2(-2010.2, -2694.5), Vector2(-2028.3, -2725.9),
			Vector2(-2019.2, -2714.6), Vector2(-1991.3, -2719.7), Vector2(-2001.5, -2732.0)],
	}
	for key: String in row_212_runs:
		for at: Vector2 in row_212_runs[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: LoD2 run or OSM shell at %s would stay" % [key, at])
	for at: Vector2 in [Vector2(-1553.66, 207.12), Vector2(-1545.76, 272.2),
			Vector2(-2051.3, -2675.8)]:
		if marks.replaces(at):
			problems.append("row 212: neighbouring shell or rail service building at %s would be replaced" % at)
	# The two service huts by the viaduct have their own model (landmarks/gdanska_small.gd).
	for at: Vector2 in [Vector2(-1966.95, -2727.92), Vector2(-1978.53, -2728.33)]:
		if _host_at(marks, at, {}).get("key") != "gdanska_huts":
			problems.append("gdanska_huts: the hut at %s is not its own" % at)
	# The east parcel already has city treatment of its own.
	if _host_at(marks, Vector2(-1446.0, 247.7), {}).get("key") == "warsaw_towers":
		problems.append("warsaw_towers: the east parcel belongs to another site")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_239291184"):
		problems.append("warsaw_towers: the replaced street block is still a site")
	# Row 213: the OSM artwork points and the sole mapped monument shell belong to their sites.
	# The small artwork zones have no LoD2 runs. Keep the nearby buildings on their existing paths.
	for sample: Array in [
		["pomnik_reagana", Vector2(11.16, 1034.21), Vector2(-26.95, 1049.38)],
		["pomnik_dmowskiego", Vector2(70.49, 1712.29), Vector2(145.31, 1667.62)],
		["pomnik_roweckiego", Vector2(-17.96, 1242.66), Vector2(-22.79, 1282.40)],
		["pomnik_paderewskiego", Vector2(86.36, 1319.77), Vector2(12.11, 1366.35)],
		["pomnik_korfantego", Vector2(136.03, 1711.67), Vector2(163.07, 1733.60)],
		["pomnik_daszynskiego", Vector2(-15.32, 1703.67), Vector2(-39.87, 1615.98)],
		["pomnik_kosciuszki", Vector2(-1461.94, -619.42), Vector2(-1526.35, -635.40)],
		["pomnik_solidarnosci", Vector2(-274.63, -333.08), Vector2(-317.42, -304.65)],
		["memorial_wolnego_slowa", Vector2(-270.42, 400.18), Vector2(-252.25, 416.33)],
	]:
		var at: Vector2 = sample[1]
		var neighbour: Vector2 = sample[2]
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != sample[0]:
			problems.append("%s: OSM artwork point %s is outside its site" % [sample[0], at])
		if _taken_from(marks, neighbour):
			problems.append("%s: adjacent outline at %s would be replaced" % [sample[0], neighbour])
	var iron_gate_shell := false
	for b: Dictionary in data["buildings"]:
		if b.get("u", "") != "historic" or b["p"].size() != 50:
			continue
		var at := _centre(b["p"])
		if at.distance_to(Vector2(-1467.85, -619.49)) < 0.5:
			iron_gate_shell = marks.replaces(at) and _host_at(marks, at, {}).get("key") == "pomnik_kosciuszki"
			break
	if not iron_gate_shell:
		problems.append("pomnik_kosciuszki: the mapped granite shell would stay")
	for at: Vector2 in [Vector2(-226.64, 389.40), Vector2(-192.32, 370.98), Vector2(-207.10, 363.30)]:
		if _host_at(marks, at, {}).get("key") == "memorial_wolnego_slowa":
			problems.append("memorial_wolnego_slowa: ribbon zone would claim a neighbouring shell at %s" % at)

	# Row 214: retain replacement of both survey runs and the attached mapped parts.
	var row_214 := {
		"palac_lubomirskich": [Vector2(-1543.56, -600.31), Vector2(-1542.95, -598.52),
			Vector2(-1532.91, -603.30), Vector2(-1530.50, -602.32)],
		"kamienica_krasinskich": [Vector2(-750.77, -553.44), Vector2(-750.56, -548.67),
			Vector2(-713.75, -541.05), Vector2(-762.74, -545.67),
			Vector2(-715.40, -538.53)],
	}
	for key: String in row_214:
		for at: Vector2 in row_214[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: mapped part or LoD2 run at %s would survive" % [key, at])
	for at: Vector2 in [Vector2(-1596.0, -661.0), Vector2(-1562.0, -668.0),
			Vector2(-728.0, -502.0), Vector2(-726.0, -497.0), Vector2(-722.25, -601.30)]:
		if _host_at(marks, at, {}).get("key", "") in row_214:
			problems.append("Row 214: site claims the neighbouring map geometry at %s" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_34627281", "blk_2055160"]):
		problems.append("Row 214: a replaced street block is still registered")

	# Row 215: Concept and Karolkowa have no LoD2 or generic OSM parts at the western edge.
	# Kolmex has a LoD2 run as well as an OSM shell. The three Prime parts are OSM only.
	var row_215 := {
		"concept_tower": [Vector2(-3130.2, 180.7), Vector2(-3124.1, 258.3)],
		"kolmex_prime": [Vector2(-2793.7, 14.2), Vector2(-2794.35, 10.25),
				Vector2(-2724.05, -7.7), Vector2(-2723.6, -5.05), Vector2(-2722.03, 7.44)],
	}
	for key: String in row_215:
		for at: Vector2 in row_215[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the shell or LoD2 run at %s survives its model" % [key, at])
	for at: Vector2 in [Vector2(-3062, 172), Vector2(-3047, 217), Vector2(-3107, 318),
			Vector2(-2798, -51), Vector2(-2835, -57), Vector2(-2770, -62)]:
		if row_215.has(_host_at(marks, at, {}).get("key", "")):
			problems.append("row 215: neighbouring building at %s would be replaced" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "blk_389854111"):
		problems.append("kolmex_prime: the replaced Prime street block is still registered")

	# Row 218. The MPWiK OSM centroid is inside the shell. The LoD2 bounds centre is in the yard.
	# The existing Filtry and Row 80 cases above cover the other sites in this row.
	for at: Vector2 in [Vector2(-1961.34, 964.76), Vector2(-1966.20, 964.18)]:
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != "mpwik":
			problems.append("mpwik: its OSM shell or LoD2 run at %s would stay" % at)
	for at: Vector2 in [Vector2(-1954.29, 905.10), Vector2(-1977.84, 915.70),
			Vector2(-2009.69, 918.58), Vector2(-2020.77, 952.41)]:
		if marks.replaces(at):
			problems.append("mpwik: the neighbouring map run at %s would be dropped" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] in ["blk_b7812", "pf_b7812"]):
		problems.append("mpwik: an old street block or photo front is still registered")
	# Row 219: Foksal has two LoD2 runs and an unmapped pavilion. Allegro and Katakumby
	# have named rings but no generic building or LoD2 payload inside the surveyed outlines.
	var row_219 := {
		"dom_dziennikarza": [Vector2(-38.09, 3.90), Vector2(-51.59, 0.80), Vector2(-59.5, 4.4)],
		"allegro": [Vector2(2154.38, -1368.79), Vector2(2136.21, -1338.48), Vector2(2182.58, -1339.78)],
		"katakumby": [Vector2(-3268, -2051), Vector2(-3162.6, -2039.4), Vector2(-3057, -2027.7)],
	}
	for key: String in row_219:
		for at: Vector2 in row_219[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the mapped shell or volume at %s survives its model" % [key, at])
	for at: Vector2 in [Vector2(-25.58, 26.10), Vector2(-42.79, 33.50), Vector2(-11, -20),
			Vector2(2132, -1378), Vector2(2084, -1368), Vector2(2158.91, -1344.21), Vector2(2191.74, -1340.86),
			Vector2(-3147, -1941), Vector2(-3147, -2129), Vector2(-3090, -2020)]:
		if row_219.has(_host_at(marks, at, {}).get("key", "")):
			problems.append("Row 219: a neighbour or open court at %s is inside the replacement zone" % at)
	# Row 220: one named OSM shell per site and two unnamed radial parts at the fort.
	# These survey boxes have no LoD2 runs, but a run centred here follows the same ownership.
	var row_220_centres := {
		Vector2(-1181.99, -2576.07): "fort_legionow",
		Vector2(-1147.2, -2560.9): "fort_legionow",
		Vector2(-1191.1, -2539.7): "fort_legionow",
		Vector2(-23.01, -2642.81): "zoo_sloniarnia",
		Vector2(83.90, -2519.52): "zoo_ptaszarnia",
		Vector2(149.03, -2619.63): "zoo_malpy",
		Vector2(179.0, -2407.88): "zoo_akwarium",
		Vector2(-3.18, -2377.42): "zoo_zabinscy",
	}
	for at: Vector2 in row_220_centres:
		var key: String = row_220_centres[at]
		if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
			problems.append("%s: the OSM shell or roof at %s would stay" % [key, at])
	# Entrance court and moat, the owl and crane enclosures, ape yard shelter,
	# old monkey house by the aquarium, and the villa's neighbouring bird enclosure.
	for at: Vector2 in [Vector2(-1199, -2596), Vector2(-1220, -2570), Vector2(-70, -2654),
			Vector2(41, -2551), Vector2(157, -2564), Vector2(152, -2443), Vector2(12, -2345)]:
		if marks.replaces(at):
			problems.append("row 220: the adjoining yard or enclosure at %s would be dropped" % at)
	# Row 221: OSM means and replacement bounds centres. The local LoD2 pack predates the
	# northeast expansion. GIS replaces both mapped centres inside the otherwise open courtyard.
	var row_221 := {
		"gis": [Vector2(783.8, -2115.6), Vector2(780.3, -2114.9)],
		"poczta_praga": [Vector2(733.7, -2205.8), Vector2(732.7, -2213.8)],
		"urzad_marszalkowski": [Vector2(344.9, -2746.7), Vector2(346.85, -2750.0)],
		"arte_praga": [Vector2(1440.2, -2148.1), Vector2(1444.35, -2150.75)],
		"burke": [Vector2(2130.7, -2516.5), Vector2(2130.8, -2516.55)],
		"medyczna": [Vector2(1655.65, -2241.9)],
	}
	for key: String in row_221:
		for at: Vector2 in row_221[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the shell or LoD2 run at %s survives its model" % [key, at])
	for at: Vector2 in [Vector2(778.2, -2139.2), Vector2(794.2, -2093.9), Vector2(808.0, -2105.9),
			Vector2(701.3, -2222.9), Vector2(755.9, -2178.3), Vector2(303.3, -2778.4),
			Vector2(388.1, -2724.0), Vector2(1401.0, -2195.0), Vector2(2138.4, -2513.0),
			Vector2(2119.9, -2505.5), Vector2(1734.3, -2240.6), Vector2(2172.3, -2620.9)]:
		if row_221.has(_host_at(marks, at, {}).get("key", "")):
			problems.append("row 221: neighbouring shell at %s would be replaced" % at)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "swietochowski"):
		problems.append("row 221: the east-edge villa is parked")

	# Row 231: sample the OSM shells and the bounds centres used to replace LoD2 runs.
	var row_231 := {
		"m6": [Vector2(-1315.0, 1113.0), Vector2(-1295.0, 1127.0), Vector2(-1302.0, 1150.0),
			Vector2(-1297.86, 1114.56), Vector2(-1301.94, 1149.85)],
		"m8": [Vector2(-865.0, -228.0), Vector2(-853.70, -232.65)],
		"m9": [Vector2(-2843.0, 515.0), Vector2(-2793.5, 512.6), Vector2(-2839.30, 512.01)],
		"m10": [Vector2(-2333.0, -2066.0), Vector2(-2284.0, -2048.0),
			Vector2(-2341.23, -2061.22), Vector2(-2281.26, -2043.69)],
	}
	for key: String in row_231:
		for at: Vector2 in row_231[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the mapped shell or LoD2 run at %s survives its model" % [key, at])
	for at: Vector2 in [Vector2(-1284.73, 1103.77), Vector2(-1268.0, 1145.0), Vector2(-1301.0, 1168.0),
			Vector2(-903.0, -236.5), Vector2(-871.36, -252.33), Vector2(-854.0, -268.0),
			Vector2(-2781.0, 484.0), Vector2(-2867.0, 543.0), Vector2(-2781.15, 563.56),
			Vector2(-2253.91, -2032.68), Vector2(-2388.82, -2065.01), Vector2(-2326.0, -2046.0)]:
		if row_231.has(_host_at(marks, at, {}).get("key", "")):
			problems.append("Row 231: a neighbouring building or open street at %s is inside the replacement zone" % at)
	for key: String in ["blk_997580750", "blk_997580794"]:
		if not marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == key and s.has("block")):
			problems.append("m6: the neighbouring annex %s has lost its street block" % key)
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "m7"):
		problems.append("row 231: m7 is parked")

	# Row 232 uses whole-building zones. Preserve the separate Leszno 14 tower.
	var row_232_points := {
		"m11": [Vector2(558.11, -1872.79)],
		"m12": [Vector2(-2598.15, -1966.77), Vector2(-2542.49, -1996.21), Vector2(-2583.28, -1974.42)],
		"m13": [Vector2(273.48, -625.76), Vector2(255.5, -584.82)],
		"m14": [Vector2(-2903.06, -521.77)],
		"m15": [Vector2(-1351.85, 1449.86)],
	}
	for key: String in row_232_points:
		for at: Vector2 in row_232_points[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the original volume at %s would stay" % [key, at])
	# The earlier Symfonia and SWW checks cover those neighbours' existing owners.
	var row_232_neighbours := {
		"m11": [Vector2(573.46, -1815.40)],
		"m12": [Vector2(-2517, -2040), Vector2(-2615, -1994), Vector2(-2613, -1937)],
		"m13": [Vector2(237, -645), Vector2(242, -653), Vector2(246, -645), Vector2(319, -568)],
		"m14": [Vector2(-2934.04, -531.62)],
		"m15": [Vector2(-1330, 1509), Vector2(-1344, 1508)],
	}
	for key: String in row_232_neighbours:
		for at: Vector2 in row_232_neighbours[key]:
			if _lost(marks, at, key):
				problems.append("%s: its neighbour at %s would be dropped" % [key, at])

	# Row 233: five OSM replacements, including both Nieporęcka wings, and a complete school run.
	var row_233 := {
		"m16": [Vector2(592.89, -2612.06)],
		"m17": [Vector2(-2372.27, 1427.28), Vector2(-2371.8, 1423.7)],
		"m18": [Vector2(-1600.40, -2688.03)],
		"m19": [Vector2(1531.60, -2379.41), Vector2(1483.97, -2482.96)],
		"m20": [Vector2(-484.42, 649.67)],
	}
	for key: String in row_233:
		for at: Vector2 in row_233[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: OSM shell or LoD2 run at %s survives its replacement" % [key, at])
	for at: Vector2 in [Vector2(623.8, -2617.5), Vector2(-2358.5, 1381.7),
			Vector2(-2356.2, 1380.4), Vector2(-1600.2, -2660.1), Vector2(1563, -2408)]:
		if marks.replaces(at) and not marks.keeps_lod2_roof(at):
			problems.append("Row 233: neighbouring shell or run at %s would be dropped" % at)
	for at: Vector2 in [Vector2(1498.8, -2390.7), Vector2(1457.9, -2445.3)]:
		if _host_at(marks, at, {}).get("key") != "koneser_works":
			problems.append("m19: historic Koneser neighbour at %s lost its previous owner" % at)
	var m20_cut := PackedVector2Array()
	for cut: Array in marks.lod2_tops:
		if cut[2] == Vector2(-467.5, 602.6) and cut[1] == -2.0:
			m20_cut = cut[0]
			break
	for at: Vector2 in [Vector2(-463, 649), Vector2(-491, 670)]:
		if not Geometry2D.is_point_in_polygon(at, m20_cut):
			problems.append("m20: Krucza or Wspólna LoD2 triangles at %s escape the L cut" % at)
	for at: Vector2 in [Vector2(-541.9, 656.4), Vector2(-519, 658)]:
		if Geometry2D.is_point_in_polygon(at, m20_cut):
			problems.append("m20: shared LoD2 run at %s is inside the L cut" % at)

	# Row 234: LoD2 bounds centres and OSM vertex means are tested by separate replacement passes.
	var row_234 := {
		"m21": [[2755, 3119], [Vector2(-2927.6, -25.7), Vector2(-2922.8, 17.4)],
				[Vector2(-2969.1, -37.9), Vector2(-2946.3, 39.0)]],
		"m22": [[10194, 10198, 10195, 10200, 10197],
				[Vector2(-137.0, -1227.6), Vector2(-121.6, -1270.7), Vector2(-132.6, -1255.5),
				Vector2(-143.4, -1249.6), Vector2(-175.0, -1185.9)],
				[Vector2(-178.7, -1250.2), Vector2(-132.8, -1284.4)]],
		"m23": [[120, 9793, 9795],
				[Vector2(451.0, -153.6), Vector2(444.3, -143.9), Vector2(457.8, -132.5)],
				[Vector2(418.1, -191.5), Vector2(421.8, -105.7), Vector2(448.4, -121.3)]],
		"m24": [[418, 417, 9122], [Vector2(-541.9, 656.4), Vector2(-535.4, 678.4)],
				[Vector2(-587.6, 567.2), Vector2(-559.0, 592.9)]],
		"m25": [[8828, 8846, 1729, 1658], [Vector2(1304.9, -1791.0), Vector2(1258.5, -1778.2)],
				[Vector2(1280.7, -1815.9), Vector2(1260.2, -1805.7)]],
	}
	for key: String in row_234:
		var entry: Array = row_234[key]
		var centres: Array = entry[1].duplicate()
		for id: int in entry[0]:
			centres.append(_centre(data["buildings"][id]["p"]))
		for at: Vector2 in centres:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: its OSM shell or LoD2 run at %s would stay" % [key, at])
		for at: Vector2 in entry[2]:
			if _lost(marks, at, key):
				problems.append("%s: neighbouring building at %s would be dropped" % [key, at])
	var brzeska_garage := Vector2(1351.5, -1830.5)
	if not marks.replaces(brzeska_garage) \
			or _host_at(marks, brzeska_garage, {}).get("key") != "brzeska_west_south":
		problems.append("m25: the garage at the office seam lost its separate Brzeska model")

	# Row 235: each selected shell and LoD2 run goes, with the surrounding volumes kept separate.
	var row_235_owned := {
		"m26": [Vector2(-2749.37, -1963.42), Vector2(-2756.59, -1968.70)],
		"m28": [Vector2(-3111.16, -1542.00), Vector2(-3107.14, -1545.62)],
		"m29": [Vector2(-913.33, -262.60), Vector2(-911.70, -260.12)],
		"m30": [Vector2(-285.84, 1036.59), Vector2(-288.83, 1026.61)],
	}
	for key: String in row_235_owned:
		for at: Vector2 in row_235_owned[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) \
					or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the mapped shell or LoD2 run survives at %s" % [key, at])
	for at: Vector2 in [Vector2(-2811.63, -1920.58), Vector2(-2699.67, -1915.51),
			Vector2(-255.33, 1033.56)]:
		if marks.replaces(at):
			problems.append("row 235: the neighbouring city shell at %s would be dropped" % at)
	# The runs beside Centrum Jasna, the TVP studio and row 235 that were neighbours to keep until the
	# street set of Plac Powstańców modelled their houses (2026-12-23): each belongs to its own house.
	var jasna_front_runs := {
		"sf_powstancow_11882": [Vector2(-826.43, -151.53)],
		"sf_powstancow_3199": [Vector2(-958.13, -274.52)],
		"sf_powstancow_3205": [Vector2(-900.17, -234.05)],
		"sf_powstancow_3212": [Vector2(-924.96, -291.96), Vector2(-913.25, -296.65)],
		"sf_powstancow_4650": [Vector2(-928.33, -226.96)],
	}
	for key: String in jasna_front_runs:
		for at: Vector2 in jasna_front_runs[key]:
			if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: the run at %s is not replaced by its own house" % [key, at])
	var krucza_north := Vector2(-307.18, 968.08)
	var kept_north: bool = marks.sites.any(func(s: Dictionary) -> bool:
		return (s["key"] == "blk_30861531" and s.has("block")
				and Geometry2D.is_point_in_polygon(krucza_north, s["zone"][0])))
	if not _host_at(marks, krucza_north, {}).is_empty() or not kept_north:
		problems.append("m30: the Krucza street block north of the party wall lost its run")
	if marks.sites.any(func(s: Dictionary) -> bool: return s["key"] == "m27"):
		problems.append("m27: a second site was built for the parked chemistry building")
	# Row 236 checks each OSM shell and the independent bounds centre of every replaced LoD2 run.
	# Żurawia now owns the runs the Nautilus and Wspólna checks formerly expected unmodelled.
	var row236 := [
		["m31", [1237], [Vector2(-2063.99, -1916.09)], [Vector2(-2060, -1973), Vector2(-2110, -1909)]],
		["m32", [7456], [Vector2(-2274.55, -28.21)], [Vector2(-2258, 7), Vector2(-2326, -36)]],
		["m33", [443, 8484], [Vector2(-382.48, 532.15), Vector2(-319.37, 511.49), Vector2(-333.13, 502.14)],
			[Vector2(-365, 488), Vector2(-337.04, 485.87)]],
		["m34", [4209], [Vector2(-2995.83, 159.85)], [Vector2(-2991, 207)]],
		["m35", [10258], [Vector2(1790.71, -1454.95)], [Vector2(1752, -1457), Vector2(1820, -1403)]],
	]
	for fixture: Array in row236:
		var key: String = fixture[0]
		var owned: Array = (fixture[2] as Array).duplicate()
		for index: int in fixture[1]:
			owned.append(_centre(data["buildings"][index]["p"]))
		for at: Vector2 in owned:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: run or OSM shell at %s would stay" % [key, at])
		for at: Vector2 in fixture[3]:
			if _lost(marks, at, key):
				problems.append("%s: neighbouring shell at %s would be dropped" % [key, at])
	for neighbour: Array in [["jm", Vector2(-2297.55, -22.9)], ["nautilus", Vector2(-408.36, 506.59)],
			["min_funduszy", Vector2(-281.96, 570.99)], ["mpw", Vector2(-2955, 145)]]:
		if _host_at(marks, neighbour[1], {}).get("key") != neighbour[0]:
			problems.append("Row 236: neighbouring model %s lost its LoD2 run" % neighbour[0])
	# Row 237: OSM means and LoD2 run bounds centres, including the five outside the rings.
	var row_237 := {
		"m37": [Vector2(2037.95, -1513.95), Vector2(2040.73, -1512.48)],
		"m38": [Vector2(-2137.91, 317.60), Vector2(-2140.97, 315.90)],
		"m39": [Vector2(-2210.04, 352.15), Vector2(-2273.56, 365.68),
				Vector2(-2251.79, 352.74), Vector2(-2161.83, 328.30), Vector2(-2211.19, 353.28),
				Vector2(-2275.97, 361.31), Vector2(-2255.57, 352.15), Vector2(-2164.59, 326.53)],
		"m40": [Vector2(-1078.90, 1582.91), Vector2(-1078.64, 1592.59)],
	}
	for key: String in row_237:
		for at: Vector2 in row_237[key]:
			if not marks.replaces(at) or marks.keeps_lod2_roof(at) or _host_at(marks, at, {}).get("key") != key:
				problems.append("%s: mapped shell or LoD2 run at %s would survive" % [key, at])
	# School hall, courtyard infill on Pańska and hospital service ranges.
	for at: Vector2 in [
			Vector2(2041.33, -1548.32), Vector2(2037.47, -1543.16), Vector2(1993.40, -1540.22),
			Vector2(-2130.91, 344.86), Vector2(-2241.93, 354.33), Vector2(-2171.33, 334.37),
			Vector2(-2274.90, 379.00), Vector2(-1103.89, 1579.23), Vector2(-1043.84, 1595.58),
			Vector2(-1116.43, 1634.47)]:
		if marks.replaces(at):
			problems.append("Row 237: neighbouring mapped shell or LoD2 run at %s would be dropped" % at)


func _check_railway_plaza(marks) -> void:
	var pavilion_key := "srodmiescie"
	var kiosk_key := "lussi"
	for at: Vector2 in [Vector2(-1152.0, 520.0), Vector2(-1086.0, 495.0)]:
		if not marks.replaces(at) or _host_at(marks, at, {}).get("key") != pavilion_key:
			problems.append("srodmiescie: pavilion at %s has lost its own zone" % at)
	var kiosk := Vector2(-1108.5, 525.1)
	if not marks.replaces(kiosk) or _host_at(marks, kiosk, {}).get("key") != kiosk_key:
		problems.append("lussi: the mapped kiosk must be replaced by its own site")
	var railway: Array = marks.sites.filter(func(s: Dictionary) -> bool: return s["key"] in [pavilion_key, kiosk_key])
	var pavilion_rings: Array = []
	var kiosk_rings: Array = []
	for site: Dictionary in railway:
		var target := pavilion_rings if site["key"] == pavilion_key else kiosk_rings
		target.append_array(site["zone"])
	for pavilion: PackedVector2Array in pavilion_rings:
		for ring: PackedVector2Array in kiosk_rings:
			if not Geometry2D.intersect_polygons(pavilion, ring).is_empty():
				problems.append("lussi: its zone overlaps a Śródmieście pavilion")
	var rec := Recorder.new()
	var first_face: int = marks.map._wall_faces.size()
	marks.build(rec, Rect2(), pavilion_key)
	var collision: PackedVector3Array = marks.map._wall_faces.slice(first_face)
	var axis := Railway.SRD_STREET.normalized()
	var out := Vector2(-axis.y, axis.x)
	for site: Dictionary in railway:
		for hall: Array in site.get("halls", []):
			var centre: Vector2 = hall[0]
			var half: Vector2 = hall[1]
			var left := 2.0 * half.y * 0.18
			var pitch := (2.0 * (half.y - left) + Railway.SRD_PIER) / 5.0
			for side: float in [-1.0, 1.0]:
				for bay in 5:
					var u := -half.y + left + pitch * bay + (pitch - Railway.SRD_PIER) * 0.5
					var mouth := centre + axis * half.x * side + out * u
					var hit := _srd_wall_depth(collision, mouth, axis * side)
					if absf(hit - Railway.SRD_RECESS) > 0.06:
						problems.append("srodmiescie: bay %d at %s blocks at %.2f m instead of its recessed glass" % [bay, mouth, hit])
					if bay < 4:
						var pier := mouth + out * pitch * 0.5
						if absf(_srd_wall_depth(collision, pier, axis * side)) > 0.06:
							problems.append("srodmiescie: no car wall at pier %s" % pier)
			var ends := PackedVector3Array()
			for p: Vector3 in rec.pos:
				var local := Vector2(p.x, p.z) - centre
				if absf(local.dot(axis)) < half.x and local.dot(out) > half.y + 0.5 and p.y > 0.15 and p.y < 0.6:
					ends.append(p)
			var covered := not ends.is_empty()
			for p: Vector3 in ends:
				var matched := false
				for q: Vector3 in collision:
					if p.distance_squared_to(q) < 0.0001:
						matched = true
						break
				covered = covered and matched
			if not covered:
				problems.append("srodmiescie: the projecting portal step at %s lacks a matching low collider" % centre)
	for well: Dictionary in MapBuilder.SUNKEN:
		if not String(well["key"]).begins_with("mw_cen_"):
			continue
		var well_ring := PackedVector2Array(well["ring"])
		for site: Dictionary in railway:
			for ring: PackedVector2Array in site["zone"]:
				if not Geometry2D.intersect_polygons(ring, well_ring).is_empty():
					problems.append("%s: zone overlaps metro well %s" % [site["key"], well["key"]])


## Intersect the vertical car-wall strips at bumper height in the flat site fixture.
func _srd_wall_depth(faces: PackedVector3Array, mouth: Vector2, out: Vector2) -> float:
	var nearest := -INF
	for i in range(0, faces.size(), 6):
		var a := faces[i]
		var b := faces[i + 1]
		if maxf(a.y, faces[i + 2].y) < 0.8 or a.y > 0.8:
			continue
		var hit: Variant = Geometry2D.segment_intersects_segment(mouth + out * 0.25, mouth - out * 2.0,
				Vector2(a.x, a.z), Vector2(b.x, b.z))
		if hit != null:
			nearest = maxf(nearest, ((hit as Vector2) - mouth).dot(out))
	return nearest


## Plac Zbawiciela's northwest corner house (#1514): its body is one simple ring, it stays out of
## Kamienica Domańskich's outline and keeps that shell standing, and its arcade back line has one
## edge per `ZBP_HOUSE_BAYS` entry (the window table is read by edge).
func _check_zbp_corner_house(marks, data: Dictionary) -> void:
	var front: PackedVector2Array = marks._run(&"_zbp_front_points", [Mdm.ZBP_ARCADES[0]])
	var back: PackedVector2Array = marks._run(&"_zbp_offset", [front, float(Mdm.ZBP_DEPTHS[0])])
	if back.size() - 1 != Mdm.ZBP_HOUSE_BAYS.size():
		problems.append("zbawiciela_plac: the corner house's back line has %d edges, ZBP_HOUSE_BAYS %d" % [
				back.size() - 1, Mdm.ZBP_HOUSE_BAYS.size()])
	var body: PackedVector2Array = marks._run(&"_zbp_body", [0, front, back])
	if Geometry2D.triangulate_polygon(body).is_empty():
		problems.append("zbawiciela_plac: the corner house's body is not a simple ring")
	for bld: Dictionary in data["buildings"]:
		if str(bld.get("name", "")) != "Kamienica Domańskich":
			continue
		var ring := PackedVector2Array()
		var p: Array = bld["p"]
		for k in range(0, p.size() - 1, 2):
			ring.append(Vector2(float(p[k]), float(p[k + 1])))
		if not Geometry2D.intersect_polygons(body, ring).is_empty():
			problems.append("zbawiciela_plac: the corner house's body overlaps Kamienica Domańskich")
		if marks.replaces(Vector2(-457.0, 1527.0)):
			problems.append("zbawiciela_plac: Kamienica Domańskich's shell would be dropped")


func _check_suburban_hall(marks, data: Dictionary) -> void:
	var suburban: Dictionary = {}
	var main: Dictionary = {}
	for s: Dictionary in marks.sites:
		match s["key"]:
			"wschodnia_podm":
				suburban = s
			"wschodnia":
				main = s
	if suburban.is_empty() or main.is_empty():
		problems.append("wschodnia_podm: the suburban and Kijowska halls must both be registered")
		return
	for ring: PackedVector2Array in suburban["zone"]:
		for other: PackedVector2Array in main["zone"]:
			if not Geometry2D.intersect_polygons(ring, other).is_empty():
				problems.append("wschodnia_podm: the suburban hall overlaps the Kijowska hall")
		for platform: Array in main["platforms"]:
			if not Geometry2D.intersect_polygons(ring, platform[0]).is_empty():
				problems.append("wschodnia_podm: the suburban hall overlaps a railway roof's platform")
		var box: Rect2 = marks._box_of([ring])
		for cut: Array in data.get("outside", []):
			var outside := Rect2(cut[0], cut[1], cut[2] - cut[0], cut[3] - cut[1])
			if box.intersects(outside):
				problems.append("wschodnia_podm: the suburban hall reaches the north-east map cut")


## Sites with a walkable roof deck (2026-12-18, PR 1688 follow-up): the map's street props (benches, bins,
## bike racks, lamps, columns, shelters, signals, parked cars) never stand inside such a site's outline, so none
## ends up on the grass roof. The owner is the object audit's P1 rule (tools/object_fixes.py, "inside a
## building or landmark"), which already drops them from centrum.json; this guards that it stays true for the
## site's outline. Props baked only into sector files (street details) are checked by check_city_zfight.
const ROOF_DECK_SITES := ["pawilon_512"]
const ROOF_PROP_STRIDE := {"lamps": 2, "signals": 3, "benches": 3, "bins": 3, "bikes": 3, "columns": 3, "shelters": 3, "parked": 4}


func _check_roof_props(marks, data: Dictionary, map: Fakes.BuilderMap) -> void:
	for s: Dictionary in marks.sites:
		if not ROOF_DECK_SITES.has(str(s["key"])):
			continue
		# The roof is flush with the park's lawn (PR 1688 audit): a car may drive onto it from the park, so no
		# car wall stands on the inland edge (the line x - z = 1256 of pawilon_512's outline), only the river
		# face and the ends. The site is built alone on the stub map and its car walls read.
		marks.st = Recorder.new()
		var from := map._wall_faces.size()
		marks._run(&"_build_" + StringName(str(s["key"])), [s])
		var walls := (map._wall_faces.size() - from) / 6
		if walls < 4:
			problems.append("%s: %d car walls (the river face and the ends need some)" % [s["key"], walls])
		for f in range(from, map._wall_faces.size() - 2, 3):
			var on_edge := true
			for v in 3:
				var q: Vector3 = map._wall_faces[f + v]
				if absf((q.x - q.z) - 1256.0) > 0.35:
					on_edge = false
			if on_edge:
				problems.append("%s: a car wall stands on the roof's inland edge (an invisible wall at the lawn)" % s["key"])
				break
		for ring: PackedVector2Array in s["zone"]:
			for key: String in ROOF_PROP_STRIDE:
				var list: Array = data.get(key, [])
				var st: int = ROOF_PROP_STRIDE[key]
				for i in range(0, list.size() - st + 1, st):
					if Geometry2D.is_point_in_polygon(Vector2(float(list[i]), float(list[i + 1])), ring):
						problems.append("%s: a map %s at (%.1f, %.1f) stands on the roof deck" % [
								s["key"], key, float(list[i]), float(list[i + 1])])


func _check_site(marks, map: Fakes.BuilderMap, key: String) -> void:
	var k := -1
	for i in marks.sites.size():
		if marks.sites[i]["key"] == key:
			if k >= 0:
				problems.append("%s: site registered more than once" % key)
			k = i
	if k < 0:
		problems.append("%s: site not found" % key)
		return
	var s: Dictionary = marks.sites[k]
	var pick_id := int(s.get("pick_id", 0))
	var rec := Recorder.new()
	rec.record_colours = key == "dtc"
	marks.st = rec
	marks._pick.resize(map._roof_nx * map._roof_nz * 2)  # 16-bit ids, two bytes a cell
	marks._pick.fill(0)
	marks._id = pick_id
	var walls0 := map._wall_faces.size()
	marks._r2 = {"site": key}  # as landmarks.gd sets it: the kit draws some sites their own way (PLATE_SITES)
	match key:
		"dtc", "wiecha":
			marks.build(rec, Rect2(), key)
			_check_wiecha_lane(key, map._wall_faces, walls0)
			if key == "wiecha":
				_check_wiecha_fascia(rec)
			else:
				_check_sawa(marks.signs, rec, map._wall_faces.slice(walls0))
		"mw_cen":
			marks.build(rec, Rect2(), key)
			_check_sawa_stair(map._wall_faces.slice(walls0))
		"scena_relax":
			marks.build(rec, Rect2(), key)
			_check_wiecha_lane(key, map._wall_faces, walls0)
		"wolf_marszalkowska", "pko_marszalkowska", "dom_schichta", "poznanska_office":
			marks.build(rec, Rect2(), key)
		"marszalkowska_87", "marszalkowska_85", "wspolna_47", "marsz138", "marsz140":
			marks.build(rec, Rect2(), key)
		"grzybowska63", "platinum_a", "platinum_b", "jm":
			marks.build(rec, Rect2(), key)
		"sowa", "jerozolimskie6", "aleje2", "aleje4", "aleje4a":
			marks.build(rec, Rect2(), key)
		"frascati_3", "frascati_4", "frascati_6", "frascati_8_10", \
				"frascati_8_10a", "frascati_12", "frascati_14", "nullo_13", \
				"konopnickiej_3", "konopnickiej_5", "wiejska_12", "wiejska_12a", \
				"wiejska_14", "sejm_fr_front_wing", "wiejska_10", "frascati_gate_north", \
				"frascati_gate_south", "willa_pniewskiego":
			marks.build(rec, Rect2(), key)
		"m1", "m2", "m3", "m4", "m5", "m6", "m8", "m9", "m10", \
		"m11", "m12", "m13", "m14", "m15", \
		"m16", "m17", "m18", "m19", "m20", \
		"m21", "m22", "m23", "m24", "m25", \
		"m26", "m28", "m29", "m30", \
		"m31", "m32", "m33", "m34", "m35", \
		"m37", "m38", "m39", "m40", \
		"mpwik", "dom_dziennikarza", "allegro", "katakumby":
			marks.build(rec, Rect2(), key)
		"fort_legionow", "zoo_sloniarnia", "zoo_ptaszarnia", "zoo_malpy", "zoo_akwarium", "zoo_zabinscy":
			marks.build(rec, Rect2(), key)
		"gis", "poczta_praga", "urzad_marszalkowski", "arte_praga", "burke", "medyczna":
			marks.build(rec, Rect2(), key)
		"palac_lubomirskich", "kamienica_krasinskich", "concept_tower", "kolmex_prime":
			marks.build(rec, Rect2(), key)
		"biurowiec_sklepienie", "prokuratura_praga", "kamienica_rozyckiego", "helvetia", "zus_senatorska", "resort", "mbpr":
			marks.build(rec, Rect2(), key)
		"bank_marszalkowska":
			marks.build(rec, Rect2(), key)
		"swedecenter", "collegium_anatomicum", "park_avenue", "astoria", "centrum_jasna", "hotel_mazowiecki":
			marks.build(rec, Rect2(), key)
		"ibis_stare_miasto", "warsaw_towers", "dworzec_gdanski", \
				"pomnik_reagana", "pomnik_dmowskiego", "pomnik_roweckiego", "pomnik_paderewskiego", \
				"pomnik_korfantego", "pomnik_daszynskiego", "pomnik_kosciuszki", "pomnik_solidarnosci", \
				"memorial_wolnego_slowa":
			marks.build(rec, Rect2(), key)
		"opera_kameralna", "central_point", "igrek", "kam_brenkina", "kam_trachtenberga", "jp2_wschod":
			marks.build(rec, Rect2(), key)
		"nordic_park", "motel_one", "wk_blocks_a", "wk_blocks_b", "wk_back_a", "wk_back_b", "wk_back_c", "wk_back_d", "wk_back_e", "holiday_inn", "wise_point", "life_building", \
		"lilpopow_warecka", "rezydencja_warecka", "arkada":
			marks.build(rec, Rect2(), key)
		"port_majami":
			marks._run(&"_build_port_majami", [s])
		"port_wtw":
			marks._run(&"_build_port_wtw", [s])
		"port_boatyard":
			marks._run(&"_build_port_boatyard", [s])
		"bazar_polna", "polna_corner", "prima_court", "dom_katolicki_roma", \
		"szkola_biznesu", "kancelaria_wum", "klinika_dermatologiczna":
			marks.build(rec, Rect2(), key)
		"nik":
			marks._run(&"_build_nik", [s])
		"srodmiescie":
			marks._run(&"_build_srodmiescie", [s])
		"lussi":
			marks._run(&"_build_lussi", [s])
		"muzeum":
			marks._run(&"_build_muzeum", [s])
		"europejski":
			marks._run(&"_build_europejski", [s])
		"grob":
			marks._run(&"_build_grob", [s])
		"metropolitan":
			marks._run(&"_build_metropolitan", [s])
		"wiktoria":
			marks._run(&"_build_wiktoria", [s])
		"polonia":
			marks._run(&"_build_polonia", [s])
		"ujazdowski":
			marks._run(&"_build_ujazdowski", [s])
		"ujazdowski_lab":
			marks._run(&"_build_ujazdowski_lab", [s])
		"pomnik_ak":
			marks._run(&"_build_pomnik_ak", [])
		"sobieski":
			marks._run(&"_build_sobieski", [s])
		"plac_zamkowy_north":
			marks._run(&"_build_plac_zamkowy_north", [s])
		"zamek":
			marks._run(&"_build_zamek", [s])
		"palac_pod_blacha", "biblioteka_krolewska":
			marks.build(rec, Rect2(), key)
		"arkady":
			marks._run(&"_build_arkady", [s])
		"zamkowy":
			marks._run(&"_build_zamkowy", [s])
		"prymasowski":
			marks._run(&"_build_prymasowski", [s])
		"jablonowskich":
			marks._run(&"_build_jablonowskich", [s])
		"dom_pod_krolami":
			marks._run(&"_build_dom_pod_krolami", [s])
		"paca", "chodkiewicz":
			marks._run(&"_build_miodowa_zachod", [s])
		"palac_blanka":
			marks._run(&"_build_palac_blanka", [s])
		"petyskus":
			marks._run(&"_build_petyskus", [s])
		"reduta_bp":
			marks._run(&"_build_reduta_bp", [s])
		"puro_hotel":
			marks._run(&"_build_puro_hotel", [s])
		"biskupow_krakowskich", "branickich", "szaniawski", "mlodziejowski", "senatorska_srebrny":
			marks.build(rec, Rect2(), key)
		"archiwum_agad":
			marks._run(&"_build_archiwum_agad", [s])
		"gmach_chemii":
			marks._run(&"_build_gmach_chemii", [s])
		"itc":
			marks._run(&"_build_itc", [s])
		"architektura":
			marks._run(&"_build_architektura", [s])
		"inz_srodowiska":
			marks._run(&"_build_inz_srodowiska", [s])
		"dekalog_estate":
			marks._run(&"_build_dekalog_estate", [s])
		"inflancka_pools":
			marks._run(&"_build_inflancka_pools", [s])
		"kino_muranow":
			marks._run(&"_build_kino_muranow", [s])
		"femina_corner":
			marks._run(&"_build_femina_corner", [s])
		"zaglebie_row":
			marks._run(&"_build_zaglebie_row", [s])
		"nowolipie17b":
			marks._run(&"_build_nowolipie17b", [s])
		"intraco":
			marks._run(&"_build_intraco", [s])
		"gpxz":
			marks._run(&"_build_gpxz", [s])
		"centrum_praha":
			marks._run(&"_build_centrum_praha", [s])
		"dosir":
			marks._run(&"_build_dosir", [s])
		"szpital_praski":
			marks._run(&"_build_szpital_praski", [s])
		"targowa33a":
			marks._run(&"_build_targowa33a", [s])
		"rainbow_center":
			marks._run(&"_build_rainbow_center", [s])
		"pod_sowami":
			marks._run(&"_build_pod_sowami", [s])
		"manufaktura_praska":
			marks._run(&"_build_manufaktura_praska", [s])
		"na_okrzei":
			marks._run(&"_build_na_okrzei", [s])
		"polskie_radio":
			marks._run(&"_build_polskie_radio", [s])
		"city_gate":
			marks._run(&"_build_city_gate", [s])
		"meridian":
			marks._run(&"_build_meridian", [s])
		"oxygen":
			marks._run(&"_build_oxygen", [s])
		"crown_square":
			marks._run(&"_build_crown_square", [s])
		"crown_tower":
			marks._run(&"_build_crown_tower", [s])
		"crown_point":
			marks._run(&"_build_crown_point", [s])
		"wola_center":
			marks._run(&"_build_wola_center", [s])
		"min_aktywow":
			marks._run(&"_build_min_aktywow", [s])
		"min_funduszy":
			marks._run(&"_build_min_funduszy", [s])
		"ethos":
			marks._run(&"_build_ethos", [s])
		"nautilus":
			marks._run(&"_build_nautilus", [s])
		"sienna_center":
			marks._run(&"_build_sienna_center", [s])
		"klif":
			marks._run(&"_build_klif", [s])
		"feniks":
			marks._run(&"_build_feniks", [s])
		"jer85":
			marks._run(&"_build_jer85", [s])
		"jer87":
			marks._run(&"_build_jer87", [s])
		"jer91":
			marks._run(&"_build_jer91", [s])
		"kemal":
			marks._run(&"_build_kemal", [s])
		"prosta_office":
			marks._run(&"_build_prosta_office", [s])
		"deski":
			marks._run(&"_build_deski", [s])
		"plaza_przystan":
			marks._run(&"_build_plaza_przystan", [s])
		"zegar":
			marks._run(&"_build_zegar", [s])
		"sanepid":
			marks._run(&"_build_sanepid", [s])
		"wsa":
			marks._run(&"_build_wsa", [s])
		"hoserow":
			marks._run(&"_build_hoserow", [s])
		"wcc":
			marks._run(&"_build_wcc", [s])
		"kai":
			marks._run(&"_build_kai", [s])
		"pod_strzelcem":
			marks._run(&"_build_pod_strzelcem", [s])
		"instytut_pileckiego":
			marks._run(&"_build_instytut_pileckiego", [s])
		"tvp_powstancow":
			marks._mark_zone({"box": s["box"], "zone": marks._run(&"_build_tvp_powstancow", [s])})
			var hotel_roof := Vector2(-783.0, -177.0)
			var i := floori((hotel_roof.x - map._roof_x0) / map.ROOF_CELL)
			var j := floori((hotel_roof.y - map._roof_z0) / map.ROOF_CELL)
			if marks._pick.decode_u16((j * map._roof_nx + i) * 2) == marks._id:
				problems.append("tvp_powstancow: its card reaches the Prudential roof")
		"nsa":
			marks._run(&"_build_nsa", [s])
		"rez_symfonia":
			marks._run(&"_build_rez_symfonia", [s])
		"symfonia":
			marks._run(&"_build_symfonia", [s])
		"stacja_dializ":
			marks._run(&"_build_stacja_dializ", [s])
		"pracownia_sztuk":
			marks._run(&"_build_pracownia_sztuk", [s])
		"usc_praga":
			marks._run(&"_build_usc_praga", [s])
		"desa_unicum":
			marks._run(&"_build_desa_unicum", [])
		"vizja_park":
			marks._run(&"_build_vizja_park", [s])
		"intraco_prime":
			marks._run(&"_build_intraco_prime", [s])
		"rez_foksal":
			marks._run(&"_build_rez_foksal", [s])
		"restaura_gorskiego":
			marks._run(&"_build_restaura_gorskiego", [s])
		"mokotowska_square":
			marks._run(&"_build_mokotowska_square", [s])
		"stratos":
			marks._run(&"_build_stratos", [s])
		"norway_house":
			marks._run(&"_build_norway_house", [s])
		"rpo", "radziwillowa", "sad_rejonowy_ogrodowa", \
				"nobu_hotel", "sww", "teppera_duckerta", "villa_bogoria", "bagienski", \
				"ambasada_wloch", "brain_embassy", "dom_technika", \
				"nowa_dziekanka", "dziekanka", "departament_mecenatu", \
				"bialy_palacyk", "rezydencja_orlowicza", "mniszchow", "church_reformowany":
			marks.build(rec, Rect2(), key)
		"roma_office", "nowogrodzka_urzad", "nowogrodzka_palac":
			marks.build(rec, Rect2(), key)
		"moxy_city", "ibis_styles_city", "tyszkiewicz_potocki", "grodzicki", "boduen", "rostkowski", "krongold", "urzad_telekom", "cst", "pasaz_saski", "saski_park", "grzybowska_park", "min_nauki", "kiersnowska", "pw_elektroniki", "itb", "stolowka_pw", \
				"pw_elektrotechniki", "pw_fizyki", "nowa_kreslarnia", \
				"pw_mechaniki", "pw_lotniczy", "pw_nowy_lotniczy", "pw_aerodynamiki":
			marks.build(rec, Rect2(), key)
		"kamienica_muranow", "pasaz_muranow", "plywalnia_foka", \
				"impan", "wydzial_pedagogiczny", "biblioteka_publiczna_sc", \
				"neofilologii", "socjologii", "centrum_informatyczne_uw":
			marks.build(rec, Rect2(), key)
		"przezdziecki", "bibl_krasinskich", "bbn", "pth_higieniczne", "solec_residence", "gfk_polonia", "pod_gryfami", "indigo", "brzozowski":
			marks.build(rec, Rect2(), key)
		"metropoint", "pauza_ochota", "polityka_bldg", "znp", "carpathia", "bfg", "dsp":
			marks.build(rec, Rect2(), key)
		"dziennikarstwa", "artes_liberales", "komuna_warszawa", "muzeum_zoologii", \
				"mik", "kamienica_osnosa", "strzelnica_legia", "wiselka", "bursa_salezjanska":
			marks.build(rec, Rect2(), key)
		"graniczna_a", "graniczna_b", "dom_studencki_4", "bursa_6", "sp_210":
			marks.build(rec, Rect2(), key)
		"urzad_miar":
			marks.build(rec, Rect2(), key)
		"mercure_grand", "mercure_centrum", "pge_hq", "centrum_gieldowe", \
		"ministerstwo_rozwoju", "urzad_miasta", "uokik":
			marks.build(rec, Rect2(), key)
		"krakowiacy":
			marks._run(&"_build_krakowiacy", [s])
		"dom_oficerski":
			marks._run(&"_build_dom_oficerski", [s])
		"breslauer":
			marks._run(&"_build_breslauer", [s])
		"ncs":
			marks._run(&"_build_ncs", [s])
		"padel_blonia":
			marks._run(&"_build_padel_blonia", [s])
		"wschodnia_podm":
			marks._run(&"_build_wschodnia_podm", [s])
		"torwar2":
			marks._run(&"_build_torwar2", [s])
		"ibis_styles":
			marks._run(&"_build_ibis_styles", [s])
		"ibis_budget":
			marks._run(&"_build_ibis_budget", [s])
		"cyfryzacja":
			marks._run(&"_build_cyfryzacja", [s])
		"atrium2":
			marks._run(&"_build_atrium2", [s])
		"atrium_centrum", "atrium_plaza", "deloitte_house":
			marks.build(rec, Rect2(), key)
		"mlt_west":
			marks._run(&"_build_mlt_west", [s])
		"pereca":
			marks._run(&"_build_pereca", [s])
		"v_tower":
			marks._run(&"_build_v_tower", [s])
		"dom_poselski":
			marks._run(&"_build_dom_poselski", [s])
		"stary_dom_poselski":
			marks._run(&"_build_stary_dom_poselski", [s])
		"rembielinskiego":
			marks._run(&"_build_rembielinskiego", [s])
		"willa_raua":
			marks._run(&"_build_willa_raua", [s])
		"dziewulskich":
			marks._run(&"_build_dziewulskich", [s])
		"pod_karczochem":
			marks._run(&"_build_pod_karczochem", [s])
		"ambasada_wegier":
			marks._run(&"_build_ambasada_wegier", [s])
		"leszczynskich":
			marks._run(&"_build_leszczynskich", [s])
		"szelechowa":
			marks._run(&"_build_szelechowa", [s])
		"wielopolskich":
			marks._run(&"_build_wielopolskich", [s])
		"ministerstwo_sprawiedliwosci":
			marks._run(&"_build_ministerstwo_sprawiedliwosci", [s])
		"plac3krzyzy_crosses", "nepomuk", "aleksander":
			marks.build(rec, Rect2(), key)
		"witos":
			marks._run(&"_build_witos", [s])
		"kancelaria_senatu":
			marks._run(&"_build_kancelaria_senatu", [s])
		"wolf_nullo":
			marks._run(&"_build_wolf_nullo", [s])
		"karskich":
			marks._run(&"_build_karskich", [s])
		"lindelfelda":
			marks._run(&"_build_lindelfelda", [s])
		"radisson_coll":
			marks._run(&"_build_radisson_coll", [s])
		"atelier":
			marks._run(&"_build_atelier", [s])
		"hotel_saski":
			marks._run(&"_build_hotel_saski", [s])
		"palac_blekitny":
			marks._run(&"_build_palac_blekitny", [s])
		"nbp_centrala":
			marks._run(&"_build_nbp_centrala", [s])
		"muzeum_niepodleglosci":
			marks._run(&"_build_muzeum_niepodleglosci", [s])
		"auditorium_maximum":
			marks._run(&"_build_auditorium_maximum", [s])
		"muzeum_etnograficzne":
			marks._run(&"_build_muzeum_etnograficzne", [s])
		"hotel_kasztel", "hotel_canaletto", "hotel_starowka":
			marks._run(&"_build_hotel", [s])
		"bulwar_kopernik", "statki_powisle":
			marks.build(rec, Rect2(), key)
		"bulwar_stone_a", "bulwar_stone_b":
			marks._run(&"_build_bulwar_stone", [s])
		"bulwar_plac":
			marks._run(&"_build_bulwar_plac", [s])
	marks._id = 0
	if key == "m10":
		# Both roofs, on opposite sides of Stawki, must point to this site's one card.
		for at: Vector2 in [Vector2(-2333.0, -2066.0), Vector2(-2284.0, -2048.0)]:
			var x := floori((at.x - map._roof_x0) / map.ROOF_CELL)
			var z := floori((at.y - map._roof_z0) / map.ROOF_CELL)
			if marks._pick.decode_u16((z * map._roof_nx + x) * 2) != pick_id:
				problems.append("m10: the school roof at %s does not point to its shared card" % at)
	var tris := rec.pos.size() / 3
	var reach: Rect2 = (s["box"] as Rect2).grow(Landmarks.SITE_REACH)
	var outside := 0
	var plain := 0
	var tiles := {}
	for t in tris:
		var c := (rec.pos[t * 3] + rec.pos[t * 3 + 1] + rec.pos[t * 3 + 2]) / 3.0
		if not reach.has_point(Vector2(c.x, c.z)):
			outside += 1
		# 0.3 is the building shader's own tile and sheet roof (rynek_houses.gd RH_ROOF_MODE, miodowa_wschod.gd
		# MW_ROOF_MODE): it joins the city's building surface, so it is no draw call of its own.
		if rec.codes[t * 3] < 2.0 and absf(rec.codes[t * 3] - 0.3) > 0.001:
			plain += 1
		tiles[Chunked.tile_of(c)] = true
	if key == "kemal":
		_check_kemal_shop(rec)
	if key == "kamienica_osnosa":
		_check_osnosa_lane(map._wall_faces, walls0)
	if key == "padel_blonia":
		_check_palety_ring(s, rec, map._wall_faces, walls0)
	if key == "m25":
		# The office roof is bent around the old tower. A tap on the tower must never get the office card.
		var x := floori((1288.0 - map._roof_x0) / map.ROOF_CELL)
		var z := floori((-1805.0 - map._roof_z0) / map.ROOF_CELL)
		if marks._pick.decode_u16((z * map._roof_nx + x) * 2) > 0:
			problems.append("m25: its picking grid reaches the neighbouring tower")
	if key == "memorial_wolnego_slowa":
		var x := floori((-230.0 - map._roof_x0) / map.ROOF_CELL)
		var z := floori((377.0 - map._roof_z0) / map.ROOF_CELL)
		if marks._pick.decode_u16((z * map._roof_nx + x) * 2) == pick_id:
			problems.append("memorial_wolnego_slowa: the ribbon gives the adjacent roof a memorial card")
	if key == "urzad_miar":
		_check_gum_courts(map, rec)
	var cells := 0
	var wrong_id := false
	for c in map._roof_nx * map._roof_nz:
		var actual_id: int = marks._pick.decode_u16(c * 2)
		if actual_id == 0:
			continue
		if actual_id == pick_id:
			cells += 1
		else:
			wrong_id = true
	var walls := (map._wall_faces.size() - walls0) / 6
	print("check_sites: %-10s %5d triangles (budget %d), %d tiles of the city mesh, %d car walls, %d tap cells" % [
			key, tris, BUDGET[key], tiles.size(), walls, cells])
	if tris == 0 or tris > BUDGET[key]:
		problems.append("%s: %d triangles (budget %d)" % [key, tris, BUDGET[key]])
	if outside > 0:
		problems.append("%s: %d triangles outside its box + SITE_REACH (a sector would cut them)" % [key, outside])
	if plain > 0:
		problems.append("%s: %d triangles without a landmark material code" % [key, plain])
	if walls < 4:
		problems.append("%s: no car walls" % key)
	if key in ["desa_unicum", "scena_relax", "poznanska_office"] and s.has("quiet"):
		if wrong_id:
			problems.append("%s: quiet site adds a landmark card" % key)
		return
	if key in ["marsz138", "marsz140"]:
		_expect_ok(s.has("quiet") and not wrong_id and cells == 0, "%s stays off the picking grid" % key)
		return
	if key in NOWOGRODZKA_OFFICES:
		if cells != 0 or wrong_id:
			problems.append("%s: the quiet office has tap cells" % key)
		return
	if key in MARSZALKOWSKA_SITES:
		var top := 0.0
		for p: Vector3 in rec.pos:
			top = maxf(top, p.y)
		_expect_ok(top >= 29.0, "%s reaches its main roof on flat ground" % key)
		_expect_ok(s.has("quiet") and not wrong_id and cells == 0, "%s stays off the picking grid" % key)
		return
	if cells < 4:
		problems.append("%s: only %d tap cells" % [key, cells])
	if pick_id < 1 or pick_id > marks.info.size() or marks.info[pick_id - 1]["key"] != key or wrong_id:
		problems.append("%s: its tap ID does not resolve to its info card" % key)
	var card: Array = Landmarks.INFO.get(key, [])
	if card.size() != 3 or str(card[0]) == "":
		problems.append("%s: no info card" % key)
	elif key not in ["dtc", "wiecha"]:
		# These two existing descriptions use the full info card. Here the site and
		# picking checks verify that each still resolves to its established card.
		_check_card(key, card)


## On the flat stub the fascia runs from 3.8 to 4.2 m. Local boards and brackets
## can have horizontal faces there, but no gallery-length cap or soffit.
func _check_wiecha_fascia(rec: Recorder) -> void:
	for i in range(0, rec.pos.size(), 3):
		var a := rec.pos[i]
		var b := rec.pos[i + 1]
		var c := rec.pos[i + 2]
		if (is_equal_approx(a.y, 3.8) or is_equal_approx(a.y, 4.2)) \
				and is_equal_approx(a.y, b.y) and is_equal_approx(a.y, c.y) \
				and a.distance_to(b) > 5.0 and (b - a).cross(c - a).length() > 1.0:
			problems.append("wiecha: a projecting slab interrupts the flush gallery fascia")
			return

## The metro stair by Sawa: its long parapet stops a car at the coping's height.
func _check_sawa_stair(walls: PackedVector3Array) -> void:
	var across := Vector3(0.94, 0.0, -0.35)
	var coping := Vector3(-917.61, 1.10, 191.40)
	var under := coping - Vector3.UP * 0.04
	var over := coping + Vector3.UP * 0.04
	if not _sawa_edge_hit(walls, under - across, under + across) \
			or _sawa_edge_hit(walls, over - across, over + across):
		problems.append("mw_cen: the stair by Sawa: the collider does not reach the coping height")


## Sample Sawa's visible edges and their car collision on the check's flat terrain.
func _check_sawa(signs: Array, rec: Recorder, walls: PackedVector3Array) -> void:
	if not signs.any(func(row: Array) -> bool: return row[0] == "SAWKA"):
		problems.append("dtc: Sawa is missing its lit SAWKA roof sign")
	# Across the middle of each exposed bridge flank, at bumper height.
	for p: Vector3 in [Vector3(-873.91, 1.0, 252.19), Vector3(-867.35, 1.0, 269.80)]:
		var along := Vector3(0.35, 0.0, 0.94)
		if not _sawa_edge_hit(walls, p - along, p + along):
			problems.append("dtc: a link flank has no ground-floor collision near %s" % p)
	var riser := Vector3(-871.78, 17.05, 261.43)
	var across := Vector3(0.94, 0.0, -0.35)
	if not _sawa_edge_hit(rec.pos, riser - across, riser + across):
		problems.append("dtc: the link roof step is open")
	_check_sawa_link_frame(rec)


## The tall sides and long edges of the west link frame must retain their own red ink at night.
func _check_sawa_link_frame(rec: Recorder) -> void:
	var frame_triangles := 0
	for i in range(0, rec.pos.size(), 3):
		var a := rec.pos[i]
		var b := rec.pos[i + 1]
		var c := rec.pos[i + 2]
		var p := (a + b + c) / 3.0
		var delta := Vector2(p.x, p.z) - FirstScene.FRAME_O
		if not (delta.dot(FirstScene.FRAME_S) > -81.0 and delta.dot(FirstScene.FRAME_S) < -61.0 \
				and delta.dot(FirstScene.FRAME_T) > 33.0 and delta.dot(FirstScene.FRAME_T) < 36.0):
			continue
		var height := maxf(a.y, maxf(b.y, c.y)) - minf(a.y, minf(b.y, c.y))
		var span := maxf(a.distance_to(b), maxf(a.distance_to(c), b.distance_to(c)))
		if (height < 7.0 and not (height > 0.21 and height < 0.28 and span > 8.0)) \
				or p.y < 5.94 or p.y > 16.18:
			continue
		var ink := rec.colours[i]
		if is_equal_approx(rec.codes[i], Landmarks.M_MEMBRANE + 0.5) and ink.r >= 0.50 and ink.r <= 0.72 \
				and maxf(ink.g, ink.b) <= 0.15:
			frame_triangles += 1
	if frame_triangles != 8:
		problems.append("dtc: the four link frame faces must use a low-glow deep red (%d of 8 triangles)" % frame_triangles)


func _sawa_edge_hit(faces: PackedVector3Array, a: Vector3, b: Vector3) -> bool:
	for i in range(0, faces.size(), 3):
		if Geometry3D.segment_intersects_triangle(a, b, faces[i], faces[i + 1], faces[i + 2]) != null:
			return true
	return false


## Keep the passage's middle six metres and the cross street between Sawa and Junior free
## of building walls. Each collision quad contributes two triangles, walking one facade edge.
func _check_wiecha_lane(key: String, walls: PackedVector3Array, first: int) -> void:
	var clear := [Rect2(-172.0, 65.5, 288.0, 6.0), Rect2(42.5, 25.0, 25.0, 53.0)]
	if key == "dtc":
		for item: Array in FirstScene.ITEMS:
			if item[0] == "garden" and float(item[2]) + FirstScene.WIECHA_GARDEN_HALF_DEPTH > clear[0].position.y:
				problems.append("dtc: planted box at s %.1f reaches into the passage lane" % item[1])
	if key == "wiecha":
		var cafes := 0
		for item: Array in FirstScene.ITEMS:
			if item[0] != "cafe" or absf(float(item[1])) > 36.0 or float(item[2]) < 60.0:
				continue
			cafes += 1
			if float(item[2]) - 1.3 < clear[0].end.y:
				problems.append("wiecha: a Złota 11 parasol reaches into the passage lane")
		if cafes != 3:
			problems.append("wiecha: Złota 11 has %d of its 3 café sets" % cafes)
	for j in range(first, walls.size(), 6):
		var a := Vector2(walls[j].x, walls[j].z) - FirstScene.FRAME_O
		var b := Vector2(walls[j + 1].x, walls[j + 1].z) - FirstScene.FRAME_O
		var p := Vector2(a.dot(FirstScene.FRAME_S), a.dot(FirstScene.FRAME_T))
		var q := Vector2(b.dot(FirstScene.FRAME_S), b.dot(FirstScene.FRAME_T))
		for area: Rect2 in clear:
			var tl := area.position
			var br := area.end
			var tr := Vector2(br.x, tl.y)
			var bl := Vector2(tl.x, br.y)
			if area.has_point(p) or area.has_point(q) \
					or Geometry2D.segment_intersects_segment(p, q, tl, tr) != null \
					or Geometry2D.segment_intersects_segment(p, q, tr, br) != null \
					or Geometry2D.segment_intersects_segment(p, q, br, bl) != null \
					or Geometry2D.segment_intersects_segment(p, q, bl, tl) != null:
				problems.append("%s: building wall from %s to %s blocks the passage or the crossing" % [key, p, q])
				return


## PALETY PADEL's walk-in ring (TrendJob.PALETY_GATE, a fixed point apart from the site): it must stand
## by the hall within the site's reach, in the open (under no triangle of the site: not inside the
## clubhouse, kiosk or hall) and at least 2 m clear of every car wall, or the player cannot walk onto it.
func _check_palety_ring(s: Dictionary, rec: Variant, faces: PackedVector3Array, first: int) -> void:
	var g: Vector2 = TrendJob.PALETY_GATE
	if not (s["box"] as Rect2).grow(Landmarks.SITE_REACH).has_point(g):
		problems.append("padel_blonia: the walk-in ring %s is outside the site's reach" % g)
	for t in rec.pos.size() / 3:
		var a: Vector3 = rec.pos[t * 3]
		var b: Vector3 = rec.pos[t * 3 + 1]
		var c: Vector3 = rec.pos[t * 3 + 2]
		if Geometry2D.point_is_inside_triangle(g, Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z)):
			problems.append("padel_blonia: the walk-in ring %s is under the site's geometry (%.1f m up)" % [g, (a.y + b.y + c.y) / 3.0])
			break
	var near := INF
	for i in range(first, faces.size() - 1):
		var p := Geometry2D.get_closest_point_to_segment(g, Vector2(faces[i].x, faces[i].z), Vector2(faces[i + 1].x, faces[i + 1].z))
		near = minf(near, p.distance_to(g))
	if near < 2.0:
		problems.append("padel_blonia: the walk-in ring %s is %.1f m from a car wall (needs 2 m)" % [g, near])


## The front of the lane 0 test car at the Twarda dead end, in plan (check_drive, edge 2878).
func _check_osnosa_lane(faces: PackedVector3Array, first: int) -> void:
	var left := Vector2(-1827.046, 85.283)
	var right := Vector2(-1826.908, 83.288)
	for i in range(first, faces.size(), 6):
		var a := Vector2(faces[i].x, faces[i].z)
		var b := Vector2(faces[i + 1].x, faces[i + 1].z)
		if Geometry2D.segment_intersects_segment(a, b, left, right) != null:
			problems.append("kamienica_osnosa: the Twarda car wall crosses the dead-end lane at (-1827, 84)")
			return


## The map keeps only this block's outer ring, so a filled outline puts one flat roof over both
## courtyards. The courts (beside their planted trees) stay open to the sky, and the wings round them roofed.
func _check_gum_courts(map: Fakes.BuilderMap, rec: Recorder) -> void:
	for probe: Array in [
			["east court", 22.0, 24.0, false], ["east court", 42.0, 24.0, false],
			["west court", 66.0, 28.0, false], ["west court", 82.0, 44.0, false],
			["street wing", 50.0, 6.0, true], ["middle wing", 54.0, 34.0, true]]:
		var p: Vector2 = Elektoralna.GUM_O + float(probe[1]) * Elektoralna.GUM_U + float(probe[2]) * Elektoralna.GUM_V
		var top := -INF
		for i in range(0, rec.pos.size(), 3):
			var a := rec.pos[i]
			var b := rec.pos[i + 1]
			var c := rec.pos[i + 2]
			if Geometry2D.point_is_inside_triangle(p, Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z)):
				top = maxf(top, maxf(a.y, maxf(b.y, c.y)))
		var ground: float = map.terrain_height(p.x, p.y)
		if (top > ground + 9.0) != bool(probe[3]):
			problems.append("urzad_miar: %s at (%.0f, %.0f) should be %s (top %.1f m over the ground)" % [
					probe[0], probe[1], probe[2], "roofed" if probe[3] else "open", top - ground])


## Verify that a lit entrance still reaches the existing queue and there is a tube fascia above it.
func _check_kemal_shop(rec: Recorder) -> void:
	var door := Vector2(-1643.0, 765.2)
	var glass := 0
	var tubes := 0
	for i in range(0, rec.pos.size(), 3):
		var p := (rec.pos[i] + rec.pos[i + 1] + rec.pos[i + 2]) / 3.0
		var d := door.distance_to(Vector2(p.x, p.z))
		var material := rec.codes[i]
		if material == Landmarks.M_PAVILION and p.y < 2.8 and d < 2.0:
			glass += 1
		if material == Landmarks.M_LAMP and p.y > 3.1 and p.y < 4.4 and d < 6.0:
			tubes += 1
	if glass < 2 or tubes < 20:
		problems.append("kemal: missing lit entrance or tube fascia (glass %d, tubes %d)" % [glass, tubes])
	else:
		print("check_sites: kemal shopfront: %d queue-side glass triangles, %d fascia triangles" % [glass, tubes])


## The light table a reel rig reads (mlotek_lights.gd `panes`) lies on the glass that is built: every
## pane's four corners are corners of the mesh, to 2 cm.
func _check_mlotek_panes(marks) -> void:
	var rec := Recorder.new()
	marks.build(rec, Rect2(), "mlotek")
	var built := {}
	for p in rec.pos:
		built[Vector3i((p * 100.0).round())] = true
	var panes: Array[Dictionary] = MlotekLights.panes(MlotekLights.ground)
	var astray := 0
	for pane in panes:
		var c: Vector3 = pane["centre"]
		for s: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
			var at: Vector3 = c + (pane["right"] as Vector3) * float(pane["width"]) * s.x + Vector3.UP * float(pane["height"]) * s.y
			if not _near_corner(built, Vector3i((at * 100.0).round())):
				astray += 1
				break
	print("check_sites: mlotek light table: %d panes, %d off the built glass" % [panes.size(), astray])
	if panes.is_empty() or astray > 0:
		problems.append("mlotek: %d of %d panes of its light table are not on the built glass" % [astray, panes.size()])


static func _near_corner(built: Dictionary, at: Vector3i) -> bool:
	for x in range(-2, 3):
		for y in range(-2, 3):
			for z in range(-2, 3):
				if built.has(at + Vector3i(x, y, z)):
					return true
	return false


func _check_card(key: String, card: Array) -> void:
	for line: String in [card[1], card[2]]:
		if line == "" or line.length() > MAX_LINE:
			problems.append("%s: card line of %d characters: %s" % [key, line.length(), line])
	for word: String in DENY:
		if (" ".join(card)).to_lower().contains(word):
			problems.append("%s: its card names %s" % [key, word])


## Landmarks over another model of their building (found 2026-11-26, the Ufficio Primo pilot): a
## street block's model stood in the new site's outline and drew its own dome and windows over it,
## in both city paths, and no single-site check saw it (the turntable builds the site alone). The 17
## older pairs were looked at in the city on 2026-11-26: where the landmark is the better model the
## block went to `_find_blocks`'s skip list (LM_BLOCKS, like CM_BLOCK, MP_BLOCK and UP_BLOCK); where
## the block is better the tower builds only its sign on it (TOWERS `on_block`). What is left draws
## on top of the block by design: the landmark is dress over the block's mass (its spec says so).
const DRESSES_BLOCK := ["blk_2250406 dom_chlopa"]
## Other sites inside a landmark's outline that are one scene by design (a statue on its square, a
## barge in its dock, a church in its precinct), as "guest host".
const NESTED := ["bulwary_bary kopernik",
		"wronia31 europejski_fronts",  # the forecourt's shop fronts and hedges are laid round the kept office
		# The offices on both sides of Brain Embassy: only their common middle falls inside it.
		"czackiego_biura brain_embassy", "bulwar_plac bella_italia",
		"bulwary_pomosty bella_italia",  # one of the deck strips lies on the pavilion's sand deck
		"church_bazylianie church_cerkiew", "rynek syrenka", "syrenka rynek",
		"inflancka_small inflancka_pools",  # three pavilions round the dome: their middle lies in it
		"zygmunt zamkowy", "hotel_canaletto rynek_dekerta", "hotel_starowka rynek_barssa", "rynek_swieta rynek", "zamkowy_swieta zamkowy",  # the Christmas 2026 dressings on their squares
		"marszalkowska_85 sf_wspolna_1573",  # the slab bends round the court block behind it
		"zyletkowiec sf_wspolna_419",  # the fins and the roof lid dress the street set's house
		"nar_brama stadium",  # the car park gates stand under the podium's edge
		"sf_saska_ne_10618 sf_saska_ne_657",  # the low annexe fills a notch of the tall block
		"kapitulna mlodziejowski",  # the row's one house on Senatorska pulls its middle into the palace
		"sf_muranow_polin_1156 sf_muranow_polin_10017",  # the low school wing bends round the main block's corner
		# Lower Powiśle: a shop podium round its tower, mapped as two outlines of their own heights
		"sf_powisle_lipowa_9732 sf_powisle_lipowa_2292", "sf_powisle_tamka_9780 sf_powisle_smulikowskiego_9778",
		"sf_powisle_zajecza_9781 sf_powisle_zajecza_2359", "sf_powisle_zajecza_9816 sf_powisle_zajecza_1341",
		# and one office house mapped as a core, the glazed body round it and the set-back floor on top
		"sf_powisle_zajecza_12846 sf_powisle_zajecza_10783", "sf_powisle_zajecza_10783 sf_powisle_zajecza_12846",
		"sf_powisle_zajecza_10784 sf_powisle_zajecza_12846"]


func _ring_centre(zone: Array) -> Vector2:
	var c := Vector2.ZERO
	var n := 0
	for z: PackedVector2Array in zone:
		for q in z:
			c += q
			n += 1
	return c / maxf(n, 1)


## True when a landmark takes the building at `at` away without a model of its own there. A street set's
## house (`street_front`) replaces exactly its own building, so a neighbour that got one is not lost.
func _swallowed(marks, at: Vector2) -> bool:
	return marks.replaces(at) and not _host_at(marks, at, {}).get("street_front", false)


## True when the neighbour at `at` would vanish: something drops it and no model stands there instead,
## or the site `key` itself reaches over it. A neighbour that has a model of its own by now is fine.
func _lost(marks, at: Vector2, key := "") -> bool:
	var host: String = _host_at(marks, at, {}).get("key", "")
	return marks.replaces(at) if host == "" else host == key


## The model site (not a skin, a street block or photo fronts) whose zone holds `c`, other than `guest`.
func _host_at(marks, c: Vector2, guest: Dictionary) -> Dictionary:
	for s: Dictionary in marks.sites:
		if s == guest or s.has("block") or s.has("skin") or not (s["box"] as Rect2).has_point(c):
			continue
		for z: PackedVector2Array in s["zone"]:
			if Geometry2D.is_point_in_polygon(c, z):
				return s
	return {}


## On the phone the map has no building outlines. Check that both offices still register
## their own volumes and that the old model's two LoD2 centres fall in the new zones.
func _check_aleje_offices(marks: Landmarks, map: Fakes.BuilderMap, data: Dictionary) -> void:
	var prebuilt := AlejeOffices.new()
	prebuilt.map = map
	prebuilt.data = {"buildings": []}
	prebuilt._find_aleje_offices()
	var centres := {
		"wolf_marszalkowska": Vector2(-823.05, 661.05),
		"pko_marszalkowska": Vector2(-829.8, 622.7),
	}
	var neighbour := _centre(data["buildings"][12787]["p"])
	for city: Variant in [marks, prebuilt]:
		for key: String in ALEJE_OFFICES:
			var site: Dictionary = {}
			for s: Dictionary in city.sites:
				if s["key"] == key:
					site = s
					break
			_expect_ok(not site.is_empty() and not site.has("skin"), "%s registers as a model" % key)
			for id: int in ALEJE_OFFICES[key]:
				var p := _centre(data["buildings"][id]["p"])
				_expect_ok(_host_at(city, p, {}).get("key") == key,
						"%s replaces part %d" % [key, id])
			_expect_ok(_host_at(city, centres[key], {}).get("key") == key, "%s replaces its LoD2 run" % key)
			for ring: PackedVector2Array in site.get("zone", []):
				_expect_ok(not Geometry2D.is_point_in_polygon(neighbour, ring), "%s leaves the courtyard neighbour" % key)
	print("check_sites: Aleje offices replace their map parts and LoD2 runs with or without building outlines")


## The three replacements cover both the mapped parts and measured LoD2 run centres
## in the full map, the split index and the empty-building prebuilt path.
func _check_nowogrodzka_offices(marks: Landmarks, map: Fakes.BuilderMap, data: Dictionary, streamed: Variant) -> void:
	var prebuilt := NowogrodzkaOffices.new()
	prebuilt.map = map
	prebuilt.data = {"buildings": []}
	prebuilt._find_nowogrodzka_offices()
	var cities: Array = [marks, prebuilt]
	if streamed != null:
		cities.append(streamed)
	for city: Variant in cities:
		for key: String in NOWOGRODZKA_OFFICES:
			var run: Vector2 = NOWOGRODZKA_OFFICES[key][0]
			_expect_ok(_host_at(city, run, {}).get("key") == key, "%s replaces its LoD2 run" % key)
			for id: int in NOWOGRODZKA_OFFICES[key].slice(1):
				var at := _centre(data["buildings"][id]["p"])
				_expect_ok(_host_at(city, at, {}).get("key") == key, "%s replaces part %d" % [key, id])
		_expect_ok(not city.sites.any(func(s: Dictionary) -> bool:
			return s["key"] in ["blk_32132419", "blk_118252374", "blk_28823435"]),
			"Nowogrodzka office blocks are retired")
	print("check_sites: Nowogrodzka offices checked against mapped parts and LoD2 runs")


## The missing slab has a complete footprint on both paths. The two replacements cover
## the mapped outline means and the LoD2 box centres without taking the neighbouring buildings.
func _check_marszalkowska_sites(marks: Landmarks, map: Fakes.BuilderMap, data: Dictionary) -> void:
	var prebuilt := MarszalkowskaSlabs.new()
	prebuilt.map = map
	prebuilt.data = {"buildings": []}
	prebuilt._find_marszalkowska_slabs()
	var probes := {
		"marszalkowska_87": [Vector2(-778.0, 728.0), Vector2(-768.6, 726.0)],
		"marszalkowska_85": [_centre(data["buildings"][1567]["p"]), Vector2(-743.9, 825.3)],
		"wspolna_47": [_centre(data["buildings"][416]["p"]), Vector2(-794.5, 836.4)],
	}
	var plot := PackedVector2Array(MarszalkowskaSlabs.M87_PLAN)
	for id: int in [11145, 1528, 1536, 1531, 1573, 8689, 1570]:
		var building: Array = data["buildings"][id]["p"]
		_expect_ok(Geometry2D.intersect_polygons(plot, marks._pts(building)).is_empty(),
				"Marszałkowska 87 stays clear of mapped part %d" % id)
		for city: Variant in [marks, prebuilt]:
			var owner := str(_host_at(city, _centre(building), {}).get("key", ""))
			_expect_ok(owner not in MARSZALKOWSKA_SITES, "Marszałkowska sites leave neighbour %d" % id)
	for city: Variant in [marks, prebuilt]:
		for key: String in probes:
			for at: Vector2 in probes[key]:
				var site := _host_at(city, at, {})
				_expect_ok(site.get("key") == key and site.has("quiet"), "%s owns its footprint at %s" % [key, at])
		for clear: Array in [city.tree_free, city.parked_free, city.prop_free, city.site_free]:
			var in_clear := false
			for entry: Array in clear:
				if entry[0] is PackedVector2Array and Geometry2D.is_point_in_polygon(probes["marszalkowska_87"][1], entry[0]):
					in_clear = true
			_expect_ok(in_clear, "Marszałkowska 87 clears ground clutter under the shop strip")
		var sidewalk_prop := [-758.0, 726.0, 0.0]
		var racks := [-776.3, 759.3, -3.04] + sidewalk_prop
		_expect_ok(MapBuilder._open_prop_rows(racks, city.prop_free) == sidewalk_prop,
				"Marszałkowska 87 removes the rack inside its wall and leaves the sidewalk clear")
	print("check_sites: Marszałkowska slabs and the Wspólna office register with or without building outlines")


## The OSM centre and the main LoD2 run belong to 138. The sister house and the
## lower building in the north-east yard have their own footprint centres.
func _check_marsz138_ownership(marks: Landmarks) -> void:
	for at: Vector2 in [Vector2(-1050.90, -227.87), Vector2(-1049.68, -225.14)]:
		_expect_ok(_host_at(marks, at, {}).get("key") == "marsz138", "marsz138 replaces the shell at %s" % at)
	_expect_ok(_host_at(marks, Vector2(-1033.8, -180.5), {}).get("key") == "marsz136",
			"marsz138 leaves the neighbouring portico to marsz136")
	_expect_ok(_host_at(marks, Vector2(-1032.54, -256.53), {}).get("key") != "marsz138",
			"marsz138 leaves the north-east yard building")


## The house replaces the five mapped outlines and the LoD2 runs, without taking
## the yard between it and the three separate blocks to the east.
func _check_marsz140_ownership(marks: Landmarks, data: Dictionary) -> void:
	for i: int in [11574, 11591, 11592, 11593, 11594]:
		var centre := _centre(data["buildings"][i]["p"])
		_expect_ok(marks.replaces(centre) and _host_at(marks, centre, {}).get("key") == "marsz140",
				"marsz140 owns mapped part %d at %s" % [i, centre])
	for at: Vector2 in [Vector2(-1072.83, -295.15), Vector2(-1087.16, -321.84),
			Vector2(-1107.13, -373.73), Vector2(-1091.07, -350.36), Vector2(-1113.38, -406.05)]:
		_expect_ok(marks.replaces(at) and _host_at(marks, at, {}).get("key") == "marsz140",
				"marsz140 owns the LoD2 run at %s" % at)
	for at: Vector2 in [Vector2(-1080.0, -352.0), Vector2(-1043.22, -307.4),
			Vector2(-1062.86, -363.38), Vector2(-1063.14, -419.51)]:
		_expect_ok(_host_at(marks, at, {}).get("key") != "marsz140",
				"marsz140 leaves the yard and neighbouring buildings at %s" % at)


## Two mapped houses that start at one point (Kłopotowskiego 36 and 38, at their shared wall): a site that
## finds its houses by their first point took the first and left the other standing inside its own model.
## Every house that starts where one of florianska.gd's does is replaced, by the sites the streamed city finds
## in the sector index too when the derived index is here.
func _check_twin_starts(marks, data: Dictionary, streamed: Variant) -> void:
	var n := 0
	var twins := 0
	for key: String in Florianska.FK_SITES:
		var firsts := {}
		for first: Vector2 in Florianska.FK_SITES[key]:
			firsts[first] = true
		for first: Vector2 in firsts:
			var here := 0
			for bld: Dictionary in data.get("buildings", []):
				var p: Array = bld["p"]
				if p.size() < 6 or Vector2(p[0], p[1]).distance_to(first) >= 0.15:
					continue
				here += 1
				var c := _centre(p)
				if not marks.replaces(c):
					problems.append("%s: the house at %s is left standing in the site's model (FK_SITES)" % [key, c])
				if streamed != null and not streamed.replaces(c):
					problems.append("%s: the house at %s is left standing in the streamed city (bake_sectors.py SITE_AREAS)" % [key, c])
			n += here
			twins += 1 if here > 1 else 0
	print("florianska: %d mapped houses replaced, %d starts shared by two%s" % [n, twins, "" if streamed != null else " (no sector index here)"])


## The surveyed footprints are replaced in the full map and the split. The model's car walls
## follow the individual wings, including where one mapped footprint encloses an open court.
func _check_street_set(set_name: String, parts: Array, data: Dictionary, model: Landmarks,
		map: Fakes.BuilderMap, path: String) -> void:
	var prefix := "sf_" + set_name + "_"
	var covered := 0
	for i: int in parts:
		var part: Dictionary = data["buildings"][i]
		var at := _centre(part["p"])
		var host := _host_at(model, at, {})
		if model.keeps_building(part) or not str(host.get("key", "")).begins_with(prefix):
			problems.append("%s: mapped part %d is missing from the set's zones (%s)" % [set_name, i, path])
		else:
			covered += 1
	var count := 0
	var edges := 0
	for site: Dictionary in model.sites:
		var key := str(site["key"])
		if not key.begins_with(prefix):
			continue
		count += 1
		var walls0 := map._wall_faces.size()
		var recorder := Recorder.new()
		model.build(recorder, Rect2(), key)
		var part_edges := 0
		for part: Dictionary in site["parts"]:
			var outline: PackedVector2Array = model._mf_outline(part, site["look"])
			part_edges += outline.size()
		var walls := (map._wall_faces.size() - walls0) / 6
		if walls < part_edges or recorder.pos.is_empty():
			problems.append("%s: missing geometry or car walls (%d walls for %d edges)" % [key, walls, part_edges])
		edges += part_edges
	print("%s: %d whole houses, %d mapped parts, %d wall edges (%s)" % [
		set_name, count, covered, edges, path])


## Whether a landmark swallows the ordinary house at `at`. A street-fronts house standing there itself
## (fronts.gd, game/data/street_fronts) is no loss: it is that house, built whole.
func _taken_from(marks, at: Vector2) -> bool:
	var host := _host_at(marks, at, {})
	if host.get("street_front", false):
		return false
	return marks.replaces(at) or not host.is_empty()


## Boats on the river (build 20 M5, 2026-12-10): River Cafe, a mapped `boat`, missed the barge list
## and stood in the Vistula as a 14 m house. Every `boat` and `houseboat` outline and the floating
## sauna lie in a site's zone (a barge, the houseboats), so none falls back to a building; River Cafe
## is two hulls, and Kaskada's outline holds one vessel (the old `kaskada` site drew a second).
func _check_boats(marks, data: Dictionary) -> void:
	# The sectored city reads its sites from the index's `site_parts` (tools/bake_sectors.py), not
	# from centrum.json: a boat missing there stays a building in the river on the phone (the sauna,
	# 2026-12-10). Checked when the derived index is here (setup_map).
	var parts := {}
	for part: Dictionary in sector_index.get("site_parts", []):
		parts[str(_centre(part["p"]))] = true
	var n := 0
	for bld: Dictionary in data.get("buildings", []):
		var kind := str(bld.get("kind", ""))
		var name := str(bld.get("name", ""))
		if kind != "boat" and kind != "houseboat" and name != "Sauna Wisła":
			continue
		n += 1
		var c := _centre(bld["p"])
		if not sector_index.is_empty() and not parts.has(str(c)):
			problems.append("boats: %s at %s is missing from index.json site_parts (bake_sectors.py SITE_KINDS / SITE_BUILDING_NAMES)" % [name, c])
		var host := _host_at(marks, c, {})
		if host.is_empty() or not marks.replaces(c):
			problems.append("boats: %s %s at %s is no barge or houseboat (a building would stand in the river)"
					% [kind, name if name != "" else "(unnamed)", c])
		elif not str(host["key"]).begins_with("barka_") and host["key"] != "houseboats":
			problems.append("boats: %s at %s sits in site %s, not a barge" % [name, c, host["key"]])
	var cafe: Array = marks.sites.filter(func(s: Dictionary) -> bool: return s["key"] == "barka_rzeczna")
	if cafe.size() != 1 or (cafe[0] as Dictionary).get("frames", []).size() != 2:
		problems.append("boats: River Cafe should be one site with two hulls")
	for s: Dictionary in marks.sites:
		if s["key"] == "kaskada":
			problems.append("boats: the old kaskada vessel is back over barka_kaskada")
	print("boats: %d outlines on the water, each a barge or a houseboat" % n)


## Two models of one building (z-fighting walls, two roofs): a street block, a house's photo fronts or
## another landmark whose outline's centre lies in a landmark's zone. A street block under a tower
## that leaves its body to it (`on_block`), dress over a block and the NESTED scenes pass.
func _check_block_overlaps(marks) -> void:
	var counts := {"block": 0, "fronts": 0, "site": 0}
	for b: Dictionary in marks.sites:
		if b.has("skin") and not b.has("fronts"):
			continue  # a skin only colours what stays: no geometry of its own
		var kind := "block" if b.has("block") else ("fronts" if b.has("fronts") else "site")
		var c: Vector2 = _ring_centre([b["raw"]]) if b.has("block") else _ring_centre(b["zone"])
		var s := _host_at(marks, c, b)
		if s.is_empty():
			continue
		var pair := "%s %s" % [b["key"], s["key"]]
		if kind == "block" and (s.get("tower", {}) as Dictionary).has("on_block"):
			continue
		if pair in DRESSES_BLOCK or pair in NESTED:
			continue
		counts[kind] += 1
		match kind:
			"block":
				problems.append("%s stands in %s's outline: two models of one building (skip the block in fronts.gd LM_BLOCKS, or `on_block` for a tower)" % [b["key"], s["key"]])
			"fronts":
				problems.append("%s (photo fronts) stand in %s's outline: two models of one building (drop the house from photo_fronts.json)" % [b["key"], s["key"]])
			_:
				problems.append("%s stands in %s's outline: two models of one building (or add the pair to NESTED)" % [b["key"], s["key"]])
	print("check_sites: overlaps: %d blocks, %d photo fronts, %d sites over a landmark (%d dress a block, %d nested by design)" % [
			counts["block"], counts["fronts"], counts["site"], DRESSES_BLOCK.size(), NESTED.size()])


## Each skin site is found, gives the building at its point its own colours
## and mode, and has a card when it is on the picking grid.
func _check_skins(marks, data: Dictionary) -> void:
	for key: String in SKINNED:
		var site: Dictionary = {}
		for s: Dictionary in marks.sites:
			if s["key"] == key:
				site = s
		if site.is_empty() or not site.has("skin"):
			problems.append("%s: skin site not found" % key)
			continue
		var at: Vector2 = SKINNED[key]
		var found := false
		for bld: Dictionary in data["buildings"]:
			var q := PackedVector2Array()
			for i in range(0, (bld["p"] as Array).size() - 1, 2):
				q.append(Vector2(bld["p"][i], bld["p"][i + 1]))
			if q.size() < 3 or not Geometry2D.is_point_in_polygon(at, q):
				continue
			found = true
			var box := Rect2(q[0], Vector2.ZERO)
			for v in q:
				box = box.expand(v)
			if not marks.keeps_building(bld):
				problems.append("%s: the building at %s is dropped (a skin keeps it)" % [key, at])
			var skin: Dictionary = marks.skin_at(box)
			if skin.is_empty() or skin["wall"] != site["skin"]["wall"]:
				problems.append("%s: the building at %s doesn't take its skin" % [key, at])
		if not found:
			problems.append("%s: no building at %s (map changed?)" % [key, at])
		var card: Array = Landmarks.INFO.get(key, [])
		if card.size() != 3:
			problems.append("%s: no info card" % key)
		else:
			_check_card(key, card)
		print("check_sites: %-12s skin %s, mode %.2f, %s" % [key, (site["skin"]["wall"] as Color).to_html(false),
				float(site["skin"]["mode"]), "no card" if card.is_empty() else "card"])


## The Wyzwolenia arcade's front piers are at street level in front of the recessed ground wall
## (review 2026-12-19: a car clipped through a pier before it reached the wall). Builds the site
## and probes its car walls along the same frame the kit draws in: a probe 2 m out in front of
## each pier's face must hit a wall within 2.15 m (the pier's own footprint), and one into the
## middle of each opening, down to 20 cm short of the recessed wall, must hit nothing.
func _check_wyzwolenia_piers(marks, map: Fakes.BuilderMap) -> void:
	var k := -1
	for i in marks.sites.size():
		if marks.sites[i]["key"] == "mdm_wyzwolenia":
			k = i
	if k < 0:
		problems.append("mdm_wyzwolenia: site not found (pier probe)")
		return
	var rec := Recorder.new()
	marks.st = rec
	marks._pick.resize(map._roof_nx * map._roof_nz * 2)
	marks._pick.fill(0)
	marks._id = k + 1
	var walls0 := map._wall_faces.size()
	marks._run(&"_build_mdm_wyzwolenia", [marks.sites[k]])
	marks._id = 0
	var segs: Array[PackedVector2Array] = []
	var faces := map._wall_faces
	for i in range(walls0, faces.size() - 5, 6):
		segs.append(PackedVector2Array([Vector2(faces[i].x, faces[i].z), Vector2(faces[i + 1].x, faces[i + 1].z)]))
	var consts: Dictionary = (load("res://scripts/landmarks/mdm.gd") as GDScript).get_script_constant_map()
	var wings: Dictionary = consts["WYZW_WINGS"]
	var depth: float = consts["WYZW_ARCADE_D"]
	var probed := 0
	for name: String in wings:
		var cfg: Dictionary = wings[name]
		var ring := PackedVector2Array(cfg["ring"])
		var ti: int = cfg["throat"]
		var a := ring[ti]
		var b := ring[(ti + 1) % ring.size()]
		var dir := (b - a).normalized()
		var left := Vector2(-dir.y, dir.x)
		# The wing's outward side of the throat edge: away from the ring's centre.
		var c := Vector2.ZERO
		for p in ring:
			c += p
		c /= ring.size()
		var out := left if left.dot((a + b) * 0.5 - c) > 0.0 else -left
		var o := a
		var u := dir
		if left.dot(out) < 0.0:
			o = b
			u = -dir
		var tw := a.distance_to(b)
		var piers: Array[Vector4] = marks.kit_arcade_piers(0.35, tw - 0.35, 3, depth, 0.90)
		for j in piers.size():
			var uc := (piers[j].x + piers[j].y) * 0.5
			if _probe_walls(segs, o + u * uc + out * 2.0, o + u * uc - out * 0.2) > 2.15:
				problems.append("mdm_wyzwolenia %s: no car wall at front pier %d (a car clips through it)" % [name, j])
			probed += 1
			if j + 1 < piers.size():
				var oc := (piers[j].y + piers[j + 1].x) * 0.5
				var gap := _probe_walls(segs, o + u * oc + out * 2.0, o + u * oc - out * (depth - 0.2))
				if gap < INF:
					problems.append("mdm_wyzwolenia %s: a car wall blocks arcade opening %d (%.2f m from the front)" % [name, j, gap])
	if probed == 0:
		problems.append("mdm_wyzwolenia: the pier probe found no arcade")
	print("check_sites: mdm_wyzwolenia piers: %d probed" % probed)


## Prosta 28's glass gate block (spec prosta28_piece.md): the built site has a flat roof over
## (-2382, 260) more than 20 m above the ground (the stub's ground is flat, so its roof sits at gh + 26),
## and no car wall crosses the mapped service road through the gate, from (-2387.0, 265.7) to
## (-2390.5, 253.7) (the whole outline must never be collided).
func _check_prosta28_gate(marks, map: Fakes.BuilderMap) -> void:
	var k := -1
	for i in marks.sites.size():
		if marks.sites[i]["key"] == "prosta28":
			k = i
	if k < 0:
		problems.append("prosta28: site not found (gate block)")
		return
	var rec := Recorder.new()
	marks.st = rec
	marks._pick.resize(map._roof_nx * map._roof_nz * 2)
	marks._pick.fill(0)
	marks._id = k + 1
	var walls0 := map._wall_faces.size()
	marks._run(&"_build_prosta28", [marks.sites[k]])
	marks._id = 0
	var spot := Vector2(-2382.0, 260.0)
	var roofed := false
	for i in range(0, rec.pos.size() - 2, 3):
		var a := rec.pos[i]
		if a.y < 20.0 or absf(rec.pos[i + 1].y - a.y) > 0.01 or absf(rec.pos[i + 2].y - a.y) > 0.01:
			continue
		var tri := PackedVector2Array([Vector2(a.x, a.z), Vector2(rec.pos[i + 1].x, rec.pos[i + 1].z), Vector2(rec.pos[i + 2].x, rec.pos[i + 2].z)])
		if Geometry2D.is_point_in_polygon(spot, tri):
			roofed = true
			break
	if not roofed:
		problems.append("prosta28: no roof over (-2382, 260) more than 20 m up (the gate block is missing)")
	var segs: Array[PackedVector2Array] = []
	var faces := map._wall_faces
	for i in range(walls0, faces.size() - 5, 6):
		segs.append(PackedVector2Array([Vector2(faces[i].x, faces[i].z), Vector2(faces[i + 1].x, faces[i + 1].z)]))
	var hit := _probe_walls(segs, Vector2(-2387.0, 265.7), Vector2(-2390.5, 253.7))
	if hit < INF:
		problems.append("prosta28: a car wall crosses the service road through the gate (%.2f m along)" % hit)
	print("check_sites: prosta28 gate block: roof %s, %d car walls" % ["over the spot" if roofed else "MISSING", segs.size()])


## Distance along from -> to to the first wall segment crossed (INF when none).
func _probe_walls(segs: Array[PackedVector2Array], from: Vector2, to: Vector2) -> float:
	var best := INF
	for sg in segs:
		var hit: Variant = Geometry2D.segment_intersects_segment(from, to, sg[0], sg[1])
		if hit != null:
			best = minf(best, from.distance_to(hit as Vector2))
	return best
