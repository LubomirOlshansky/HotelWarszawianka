extends Node3D
## The owner of the place scripts (pipeline review item 7, 2026-11-13; docs/design/building-pipeline-review.md
## way B, weak place W7). Every place (first scene, the Patelnia, Tamka ...) is a script that
## extends place.gd plus one row of TABLE; main.gd calls `build` once and wires nothing by hand.
##
## What it does that the hand wiring did not:
##  - a place's static dressing (`Place.pour`) is merged here into ONE MeshInstance3D per map
##    CELL and shadow setting (`places_<cx>_<cz>`), in the actors' material, so dressing costs
##    one draw call per cell however many places stand in it (before: one per place and, for
##    street_details, park_details and Tamka, one per 256 m cell of their own);
##  - every row has a triangle budget and a count of the draw items of its own it may add
##    (`own`: a mesh with its own material, a mover), which check_places.gd holds it to.
##
## No distance visibility range (decisions.md, "Places: merged per sector, no range"): the camera is
## orthographic and sits 500 m back at every play zoom, so a range in metres from the camera cannot
## tell near from far on screen, and the frustum already culls what is off screen.
## One node, named "Places", child of the world, built once at load (an awaitable setup step).

const MapBuilderRef := preload("res://scripts/map_builder.gd")
const Models := preload("res://scripts/models.gd")
const ChunkedSurface := preload("res://scripts/chunked_surface.gd")
const Place := preload("res://scripts/place.gd")
const Weather := preload("res://scripts/weather.gd")
const Tiers := preload("res://scripts/tiers.gd")

## The merge cell: a quarter of a map sector (2026-12-22, graphics.md "Tiles"; a whole one before
## sent some 40,000 triangles off the screen in the main pass and again in the shadows). Both city paths use
## the same cells, so the merged meshes are the same on the runtime build and the prebuilt sectors.
const CELL := MapBuilderRef.INSTANCE_CELL
## A CELL whose dressing is over ChunkedSurface.HEAVY triangles becomes a mesh for each square of this many m, by where
## each poured model starts: the Christmas market sent 43,000 triangles for the 2,700 in the picture (2026-12-26).
const PART := 64.0

## At the Blocks level (tiers.gd) a triangle with no side longer than this, metres, is left out of the merged
## dressing: a pixel of its picture is about 0.2 m of street.
const SPECK := 0.35

## One row per place, in the order the places were built by hand (Tamka last):
##   key    short id (the log line, the check's facts)
##   script the place script (extends place.gd), a preload: loaded with the rest of the game's code.
##          Loaded one by one at build time, each place made the engine parse models.gd, props.gd and
##          place.gd again (it drops a parsed file when nothing that is loading holds it): 30 times,
##          half of this step's time (2026-12-22). A `study` row, which players never see, keeps its path
##   node   the node's name under "Places"
##   tris   the triangle budget of everything the place makes, poured and own (measured on
##          check_places' flat stub map and on the real city, plus about 20 %: raise on purpose only)
##   own    how many draw items of its own (`Place.part` meshes) the place may add
##   solo   optional: the `--solo=` site keys the place is still built for (every other place is
##          skipped while a solo site is set)
const TABLE: Array[Dictionary] = [
	{"key": "first_scene", "script": preload("res://scripts/first_scene.gd"), "node": "FirstScene", "tris": 19800, "own": 0},
	{"key": "skwer_zlota", "script": preload("res://scripts/skwer_zlota.gd"), "node": "SkwerZlota", "tris": 5300, "own": 0},
	{"key": "centralny_ramp", "script": preload("res://scripts/centralny_ramp.gd"), "node": "CentralnyRamp", "tris": 5900, "own": 0},
	{"key": "centralna_north", "script": preload("res://scripts/centralna_north.gd"), "node": "CentralnaNorth", "tris": 7000, "own": 1},
	{"key": "centralna_taxis", "script": preload("res://scripts/centralna_taxis.gd"), "node": "CentralnaTaxis", "tris": 780, "own": 0},
	{"key": "zbawiciela_night", "script": preload("res://scripts/zbawiciela_night.gd"), "node": "ZbawicielaNight", "tris": 800, "own": 0},
	{"key": "aleje_mid_life", "script": preload("res://scripts/aleje_mid_life.gd"), "node": "AlejeMidLife", "tris": 2600, "own": 0},
	{"key": "trasa_wz", "script": preload("res://scripts/trasa_wz.gd"), "node": "TrasaWZ", "tris": 20300, "own": 0},
	{"key": "patelnia", "script": preload("res://scripts/patelnia.gd"), "node": "Patelnia", "tris": 19300, "own": 0},
	{"key": "plac_pieciu_rogow", "script": preload("res://scripts/plac_pieciu_rogow.gd"), "node": "PlacPieciuRogow", "tris": 10200, "own": 0},
	{"key": "tarasy_screen", "script": preload("res://scripts/tarasy_screen.gd"), "node": "TarasyScreen", "tris": 8, "own": 1},
	{"key": "arkadia_screen", "script": preload("res://scripts/arkadia_screen.gd"), "node": "ArkadiaScreen", "tris": 4, "own": 1},
	{"key": "dtc_screen", "script": preload("res://scripts/dtc_screen.gd"), "node": "DtcScreen", "tris": 4, "own": 1},
	{"key": "spire_motion", "script": preload("res://scripts/spire_motion.gd"), "node": "SpireMotion", "tris": 7300, "own": 2,
			"solo": ["spire"]},
	{"key": "street_details", "script": preload("res://scripts/street_details.gd"), "node": "StreetDetails", "tris": 96200, "own": 0},
	{"key": "ratusz_hub", "script": preload("res://scripts/ratusz_hub.gd"), "node": "RatuszHub", "tris": 14000, "own": 0},
	{"key": "furniture_dressing", "script": preload("res://scripts/furniture_dressing.gd"), "node": "FurnitureDressing", "tris": 900, "own": 0},
	{"key": "park_details", "script": preload("res://scripts/park_details.gd"), "node": "ParkDetails", "tris": 142000, "own": 0},
	{"key": "light_garden", "script": preload("res://scripts/light_garden.gd"), "node": "LightGarden", "tris": 25000, "own": 1},
	{"key": "pkin_hoardings", "script": preload("res://scripts/pkin_hoardings.gd"), "node": "PkinHoardings", "tris": 6000, "own": 0},
	{"key": "tamka", "script": preload("res://scripts/tamka.gd"), "node": "Tamka", "tris": 138300, "own": 2},
	{"key": "bulwar_food", "script": preload("res://scripts/bulwar_food.gd"), "node": "BulwarFood", "tris": 2950, "own": 0},
	{"key": "bulwary_life", "script": preload("res://scripts/bulwary_life.gd"), "node": "BulwaryLife", "tris": 30000, "own": 0},
	{"key": "jarmark_rides", "script": preload("res://scripts/jarmark_rides.gd"), "node": "JarmarkRides", "tris": 4500, "own": 1,
			"solo": ["jarmark"]},
	{"key": "syrenka_plaza", "script": preload("res://scripts/syrenka_plaza.gd"), "node": "SyrenkaPlaza", "tris": 4000, "own": 0},
	{"key": "norblin_lane", "script": preload("res://scripts/norblin_lane.gd"), "node": "NorblinLane", "tris": 31500, "own": 0,
			"solo": ["norblin"]},
	{"key": "towarowa22_life", "script": preload("res://scripts/towarowa22_life.gd"), "node": "Towarowa22Life", "tris": 32200, "own": 0,
			"solo": ["towarowa22"]},
	{"key": "spire_staff_door", "script": preload("res://scripts/spire_staff_door.gd"), "node": "SpireStaffDoor", "tris": 1700, "own": 0},
	{"key": "park_fontann", "script": preload("res://scripts/park_fontann.gd"), "node": "ParkFontann", "tris": 11800, "own": 2},
	{"key": "resort_terrace", "script": preload("res://scripts/resort_terrace.gd"), "node": "ResortTerrace", "tris": 4800, "own": 0,
			"solo": ["resort"]},
	{"key": "bankowy_east_strip", "script": preload("res://scripts/bankowy_east_strip.gd"), "node": "BankowyEastStrip", "tris": 6400, "own": 0,
			"solo": ["bankowy_east"]},
	{"key": "wilenski_square", "script": preload("res://scripts/wilenski_square.gd"), "node": "WilenskiSquare", "tris": 11500, "own": 0},
	{"key": "blekitny_plaza", "script": preload("res://scripts/blekitny_plaza.gd"), "node": "BlekitnyPlaza", "tris": 6400, "own": 0,
			"solo": ["blekitny"]},
	{"key": "mdm_square", "script": preload("res://scripts/mdm_square.gd"), "node": "MdmSquare", "tris": 2400, "own": 0,
			"solo": ["mdm"]},
	{"key": "radoslawa_square", "script": preload("res://scripts/radoslawa_square.gd"), "node": "RadoslawaSquare", "tris": 12500, "own": 0},
	{"key": "gdanska_life", "script": preload("res://scripts/gdanska_life.gd"), "node": "GdanskaLife", "tris": 30000, "own": 0},
	{"key": "rynek_square", "script": preload("res://scripts/rynek_square.gd"), "node": "RynekSquare", "tris": 40000, "own": 1,
			"solo": ["rynek", "rynek_swieta"]},
	{"key": "mdm_life", "script": preload("res://scripts/mdm_life.gd"), "node": "MdmLife", "tris": 22600, "own": 0,
			"solo": ["mdm"]},
	{"key": "zbawiciela_square", "script": preload("res://scripts/zbawiciela_square.gd"), "node": "ZbawicielaSquare", "tris": 1600, "own": 0,
			"solo": ["zbawiciela_plac"]},
	{"key": "plac_powstancow", "script": preload("res://scripts/plac_powstancow.gd"), "node": "PlacPowstancow", "tris": 11000, "own": 0},
	{"key": "krasinskich_square", "script": preload("res://scripts/krasinskich_square.gd"), "node": "KrasinskichSquare", "tris": 2900, "own": 0},
	{"key": "krzyzy_square", "script": preload("res://scripts/krzyzy_square.gd"), "node": "KrzyzySquare", "tris": 60000, "own": 0},
	{"key": "nowy_swiat_street", "script": preload("res://scripts/nowy_swiat_street.gd"), "node": "NowySwiatStreet", "tris": 66000, "own": 0},
	{"key": "zamkowy_summer", "script": preload("res://scripts/zamkowy_summer.gd"), "node": "ZamkowySummer", "tris": 12000, "own": 0,
			"solo": ["zamkowy"]},
	{"key": "stare_miasto_things", "script": preload("res://scripts/stare_miasto_things.gd"), "node": "StareMiastoThings", "tris": 13500, "own": 0},
	{"key": "praga_campfire", "script": preload("res://scripts/praga_campfire.gd"), "node": "PragaCampfire", "tris": 2000, "own": 1},
	{"key": "deska_garden", "script": preload("res://scripts/deska_garden.gd"), "node": "DeskaGarden", "tris": 1230, "own": 0,
			"solo": ["deski"]},
	{"key": "ujazdowski_park", "script": preload("res://scripts/ujazdowski_park.gd"), "node": "UjazdowskiPark", "tris": 3000, "own": 0,
			"solo": ["ujazdowski"]},
	{"key": "florian_square", "script": preload("res://scripts/florian_square.gd"), "node": "FlorianSquare", "tris": 14000, "own": 0,
			"solo": ["florian"]},
	{"key": "legia_courts", "script": preload("res://scripts/legia_courts.gd"), "node": "LegiaCourts", "tris": 9000, "own": 0,
			"solo": ["legia_tennis"]},
	{"key": "legia_bowl", "script": preload("res://scripts/legia_bowl.gd"), "node": "LegiaBowl", "tris": 6000, "own": 0,
			"solo": ["legia"]},
	{"key": "music_garden", "script": preload("res://scripts/music_garden.gd"), "node": "MusicGarden", "tris": 17200, "own": 0},
	{"key": "museum_strip", "script": preload("res://scripts/museum_strip.gd"), "node": "MuseumStrip", "tris": 4000, "own": 0},
	{"key": "palace_forecourt", "script": preload("res://scripts/palace_forecourt.gd"), "node": "PalaceForecourt", "tris": 8200, "own": 0},
	{"key": "palace_fountains", "script": preload("res://scripts/palace_fountains.gd"), "node": "PalaceFountains", "tris": 22800, "own": 1},
	{"key": "skatepark", "script": preload("res://scripts/skatepark.gd"), "node": "Skatepark", "tris": 11200, "own": 0},
	{"key": "port_jetty", "script": preload("res://scripts/port_jetty.gd"), "node": "PortJetty", "tris": 2200, "own": 0},
	{"key": "mlotek_yard", "script": preload("res://scripts/mlotek_yard.gd"), "node": "MlotekYard", "tris": 1600, "own": 0,
			"solo": ["mlotek"]},
	{"key": "karowa_garden", "script": preload("res://scripts/karowa_garden.gd"), "node": "KarowaGarden", "tris": 3500, "own": 0},
	{"key": "saska_kepa", "script": preload("res://scripts/saska_kepa.gd"), "node": "SaskaKepa", "tris": 9000, "own": 0},
	{"key": "krakowskie_life", "script": preload("res://scripts/krakowskie_life.gd"), "node": "KrakowskieLife", "tris": 7800, "own": 0},
	{"key": "aleje_yards", "script": preload("res://scripts/aleje_yards.gd"), "node": "AlejeYards", "tris": 16000, "own": 0},
	# The fronts study (front_kit.gd): built only with --front-study (`study` rows wait for their flag).
	{"key": "front_study", "script": "res://scripts/front_study.gd", "node": "FrontStudy", "tris": 9000, "own": 0,
			"study": true},
	{"key": "teatralny_square", "script": preload("res://scripts/teatralny_square.gd"), "node": "TeatralnySquare", "tris": 16000, "own": 0},
]

## Per place key: {"tris": triangles (poured and own), "own": draw items of its own, "ms": build ms}.
var facts := {}
## The merged sector meshes, after `build`.
var sector_meshes: Array[MeshInstance3D] = []
## The poured arrays waiting for the merge: [surface arrays, shadows, sector anchor, set's group or &""].
var _poured: Array = []
## The merged summer sets (Place.pour_summer): shown in Lato, hidden in Zima (bind_season).
var summer_meshes: Array[MeshInstance3D] = []
## The merged winter sets (Place.pour_winter): the other way round.
var winter_meshes: Array[MeshInstance3D] = []
## The merged Christmas sets (Place.pour_xmas): the map shows and hides them (map_builder.gd `show_xmas`).
var xmas_meshes: Array[MeshInstance3D] = []
## Triangles of the merged meshes (what the merge kept), for the log line and the check.
var merged_tris := 0
## The city (`build`): its Christmas set takes `xmas_meshes` in.
var _map: Node3D


## Builds every place of TABLE (all of them, or with `solo_site` set only the rows that name it),
## then merges the poured dressing. `ctx` is what main.gd hands every place (place.gd).
func build(map: Node3D, ctx: Dictionary, solo_site := "") -> void:
	var t_all := Time.get_ticks_usec()
	_map = map
	# The places read the map's data (`map.data`): on the prebuilt city it is the index only once
	# SectorStreamer.open has handed it over; empty, places come out bare there and nowhere else.
	if "index_data" in map and not (map.index_data as Dictionary).is_empty() and (map.data as Dictionary).is_empty():
		push_error("places: the map's data is empty but its index is not (the prebuilt city's data not handed over)")
	var built := 0
	var tris_all := 0
	var own_all := 0
	for row: Dictionary in TABLE:
		if solo_site != "" and not (row.get("solo", []) as Array).has(solo_site):
			continue
		if row.get("study", false) and str((ctx.get("logs", {}) as Dictionary).get(row["key"], "")) == "":
			continue
		var t0 := Time.get_ticks_usec()
		var script: GDScript = row["script"] if row["script"] is GDScript else load(row["script"])
		var place := script.new() as Node3D
		place.name = row["node"]
		place.set("map", map)
		place.set("ctx", ctx)
		place.set("hub", self)
		add_child(place)
		await place.call("build")  # a place may let frames through under the title (tamka.gd)
		var ms := float(Time.get_ticks_usec() - t0) / 1000.0
		var tris := int(place.call("total_triangles"))
		var own := int(place.get("own_parts"))
		facts[row["key"]] = {"tris": tris, "own": own, "ms": ms}
		tris_all += tris
		own_all += own
		built += 1
		print("places: %s %d triangles, %d own parts, %.1f ms" % [row["key"], tris, own, ms])
		await LoadYield.tick("place %s" % row["key"])
	_merge()
	bind_season(ctx.get("weather") as Node)
	print("places: %d places, %d triangles, %d sector meshes, %d own parts, built in %.0f ms" % [
			built, tris_all, sector_meshes.size(), own_all, float(Time.get_ticks_usec() - t_all) / 1000.0])


## In the horn's group (buses.gd HORN_GROUP), so the player's horn reaches the places.
func _ready() -> void:
	add_to_group("horn_listeners")


## The player's horn at `at` (buses.gd `honk`, after its rate limit, through HORN_GROUP): every place
## hears it (Place.honk; the fountain park's jets burst).
func honk(at: Vector3) -> void:
	for c in get_children():
		if c.has_method("honk"):
			c.call("honk", at)


## Takes poured arrays (Place.pour) with the point that names their sector: kept until `_merge` puts
## them all into their sector's mesh.
func take(arrays: Array, shadows: bool, sector_anchor: Vector2) -> void:
	_poured.append([arrays, shadows, sector_anchor, &""])


## Takes a set that comes and goes, merged apart: "summer_set" (Place.pour_summer), shown in Lato only
## (bind_season), "winter_set" (Place.pour_winter), the other way round, or "xmas_set" (Place.pour_xmas), which goes with the city's Christmas.
func take_set(arrays: Array, shadows: bool, sector_anchor: Vector2, set_group: StringName) -> void:
	_poured.append([arrays, shadows, sector_anchor, set_group])


## One MeshInstance3D per (cell, shadows): the poured arrays concatenated as they are (positions,
## normals, colours and both UV sets are copied value for value, so the actors' material reads
## exactly what it read before). Nothing is read back from the graphics chip.
func _merge() -> void:
	var groups := {}  # "cx_cz_shadows" -> {"cx", "cz", "shadows", "set", "part", "surfaces"}
	var corners := {}  # the same key -> its corners
	for rec: Array in _poured:
		var gk := _group_key(rec)
		corners[gk] = int(corners.get(gk, 0)) + _corners(rec[0])
	for rec: Array in _parted(_poured):
		var anchor: Vector2 = rec[2]
		var gk := _group_key(rec)
		var part := ""
		if int(corners[gk]) > ChunkedSurface.HEAVY * 3:  # a full square of dressing: the driving view shows a corner of it
			var at: Vector3 = (rec[0][Mesh.ARRAY_VERTEX] as PackedVector3Array)[0]
			part = "_%d_%d" % [floori(at.x / PART), floori(at.z / PART)]
		gk += part
		if not groups.has(gk):
			groups[gk] = {"cx": floori(anchor.x / CELL), "cz": floori(anchor.y / CELL), "shadows": rec[1], "set": rec[3],
					"part": part, "surfaces": []}
		(groups[gk]["surfaces"] as Array).append(rec[0])
	_poured.clear()
	var list: Array = groups.values()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["cx"] != b["cx"]:
			return a["cx"] < b["cx"]
		if a["cz"] != b["cz"]:
			return a["cz"] < b["cz"]
		if a["set"] != b["set"]:
			return String(a["set"]) < String(b["set"])
		if a["part"] != b["part"]:
			return a["part"] < b["part"]
		return a["shadows"] and not b["shadows"])
	for g: Dictionary in list:
		var merged := _concat(g["surfaces"] as Array)
		(g["surfaces"] as Array).clear()  # the arrays go as each mesh is made, not all at the end
		var mi := MeshInstance3D.new()
		mi.name = "places_%d_%d%s%s%s" % [g["cx"], g["cz"], g["part"], "" if g["shadows"] else "_ns", String(g["set"]).trim_suffix("_set").insert(0, "_") if g["set"] != &"" else ""]
		mi.mesh = merged
		mi.material_override = Models.material()
		if not g["shadows"]:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		if g["set"] == &"summer_set":
			mi.add_to_group(&"summer_set")
			summer_meshes.append(mi)
		elif g["set"] == &"winter_set":
			mi.add_to_group(&"winter_set")
			winter_meshes.append(mi)
		elif g["set"] == &"xmas_set":
			if _map != null and _map.has_method("join_xmas"):
				_map.call("join_xmas", mi)
			xmas_meshes.append(mi)
		else:
			sector_meshes.append(mi)
		merged_tris += Place.mesh_triangles(merged)


## `poured` with each surface over ChunkedSurface.HEAVY triangles (a whole market in one) cut into squares of the map.
static func _parted(poured: Array) -> Array:
	var out := []
	for rec: Array in poured:
		if _corners(rec[0]) <= ChunkedSurface.HEAVY * 3:
			out.append(rec)
			continue
		var plain: Array = rec[0]
		var shared: bool = plain[Mesh.ARRAY_INDEX] != null
		if shared:
			var st := SurfaceTool.new()
			st.create_from_arrays(plain, Mesh.PRIMITIVE_TRIANGLES)
			st.deindex()
			plain = st.commit_to_arrays()
		for piece: Array in ChunkedSurface.cut_heavy([plain]):
			out.append([ChunkedSurface.index_arrays(piece) if shared else piece, rec[1], rec[2], rec[3]])
	return out


static func _group_key(rec: Array) -> String:
	var anchor: Vector2 = rec[2]
	return "%d_%d_%d_%s" % [floori(anchor.x / CELL), floori(anchor.y / CELL), 1 if rec[1] else 0, rec[3]]


static func _corners(arrays: Array) -> int:
	if arrays[Mesh.ARRAY_INDEX] != null:
		return (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
	return (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()


## One mesh from several surfaces' arrays, appended in order. An attribute some meshes have
## and others lack is filled with the engine's default for the ones without (white, zero, up).
func _concat(surfaces: Array) -> ArrayMesh:
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var idx := PackedInt32Array()
	var has_n := false
	var has_c := false
	var has_u := false
	var has_u2 := false
	var has_i := false
	for a: Array in surfaces:
		has_n = has_n or a[Mesh.ARRAY_NORMAL] != null
		has_c = has_c or a[Mesh.ARRAY_COLOR] != null
		has_u = has_u or a[Mesh.ARRAY_TEX_UV] != null
		has_u2 = has_u2 or a[Mesh.ARRAY_TEX_UV2] != null
		has_i = has_i or a[Mesh.ARRAY_INDEX] != null
	for a: Array in surfaces:
		var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n := p.size()
		var base := pos.size()
		pos.append_array(p)
		if has_n:
			nor.append_array(a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] != null else _fill3(n, Vector3.UP))
		if has_c:
			col.append_array(a[Mesh.ARRAY_COLOR] if a[Mesh.ARRAY_COLOR] != null else _fillc(n))
		if has_u:
			uv.append_array(a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else _fill2(n))
		if has_u2:
			uv2.append_array(a[Mesh.ARRAY_TEX_UV2] if a[Mesh.ARRAY_TEX_UV2] != null else _fill2(n))
		if has_i:
			if a[Mesh.ARRAY_INDEX] != null:
				for i: int in (a[Mesh.ARRAY_INDEX] as PackedInt32Array):
					idx.append(i + base)
			else:
				for i in n:
					idx.append(base + i)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	if Tiers.blocks:
		if not has_i:
			idx = PackedInt32Array(range(pos.size()))
			has_i = true
		idx = _without_specks(pos, idx)
	arrays[Mesh.ARRAY_VERTEX] = pos
	if has_n:
		arrays[Mesh.ARRAY_NORMAL] = nor
	if has_c:
		arrays[Mesh.ARRAY_COLOR] = col
	if has_u:
		arrays[Mesh.ARRAY_TEX_UV] = uv
	if has_u2:
		arrays[Mesh.ARRAY_TEX_UV2] = uv2
	if has_i:
		arrays[Mesh.ARRAY_INDEX] = idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


## `idx` less the triangles smaller than SPECK (all of it when nothing would be left).
static func _without_specks(pos: PackedVector3Array, idx: PackedInt32Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	for t in range(0, idx.size() - 2, 3):
		var a := pos[idx[t]]
		var b := pos[idx[t + 1]]
		var c := pos[idx[t + 2]]
		if maxf(a.distance_squared_to(b), maxf(b.distance_squared_to(c), c.distance_squared_to(a))) > SPECK * SPECK:
			out.append_array([idx[t], idx[t + 1], idx[t + 2]])
	return out if not out.is_empty() else idx


func _fill3(n: int, v: Vector3) -> PackedVector3Array:
	var a := PackedVector3Array()
	a.resize(n)
	a.fill(v)
	return a


func _fill2(n: int) -> PackedVector2Array:
	var a := PackedVector2Array()
	a.resize(n)
	return a


func _fillc(n: int) -> PackedColorArray:
	var a := PackedColorArray()
	a.resize(n)
	a.fill(Color.WHITE)
	return a


## Shows the summer sets in Lato and the winter sets in Zima, now and whenever the season flips
## (weather.gd `season_changed`; the Map's snowflake, Settings "Pora roku", --season=winter).
func bind_season(w: Node) -> void:
	if w == null:
		return
	if not w.season_changed.is_connected(_on_season):
		w.season_changed.connect(_on_season)
	_on_season(w.season)


func _on_season(season: int) -> void:
	for mi: MeshInstance3D in summer_meshes:
		mi.visible = season != Weather.SEASON_WINTER
	for mi: MeshInstance3D in winter_meshes:
		mi.visible = season == Weather.SEASON_WINTER
	for place in get_children():
		for n in place.get_children():
			if n is CollisionObject3D and n.is_in_group(&"winter_set"):
				(n as CollisionObject3D).collision_layer = 1 if season == Weather.SEASON_WINTER else 0
