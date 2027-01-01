extends SceneTree
## Loop MW-2 (docs/design/parodies.md 2-10, vision.md 3.0 and section 5 row 3): the storefronts
## and parodies (scripts/storefronts.gd, the Pędzik couriers in scripts/city_life.gd), headless,
## from the committed map data (map/centrum.json) and data/places.json; seeded, no clock of its own:
##   1. the rules: the stamp card (one a shop a day, ten a day, the 10th the free hot dog), the
##      `detour` passenger's half star once (ride_rules.gd), the couriers' counts by day and night,
##      every venue line fits the neon atlas;
##   2. the city's picks: the Frogs (at a junction, 70 m apart off the triple corners, the density
##      caps, no landmark, two in the Old Town at most, three at each triple corner 60° apart), a
##      building's wall within the ray's reach of each (2D, from the buildings' outlines: the game's
##      rays need the sector colliders), the 17 venues with their names, the Leżaks and the metro
##      entrances off the lanes, one standing Leżak, the named kebab stands' places;
##   3. the words: no real brand (data/brand_denylist.json) in any sign, venue or line; every
##      line PL + EN, the Polish ≤ 70 characters (the house rule for bubbles); every world-text letter in the pixel font;
##   4. the wall ray on a synthetic facade (a box under a sector root): the sign on its face, 0.14 m
##      out (within 0.3 m), a wall too short for a shop refused;
##   5. the hooks on synthetic inputs: a stop at a Frogs door stamps once, not at speed, the free
##      hot dog on the 10th pays once; a car at a lying Leżak knocks it 1-3 m with one aside a
##      minute; the eggs easter_rechotka and easter_lezak fire on their stops only, each pays once;
##   6. the cost: the setup's ms, the hook's µs a frame, the meshes' triangles (parodies.md 8).
## Prints "check_parodies: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_parodies.gd [-- --verbose]

const Storefronts := preload("res://scripts/storefronts.gd")
const CityLife := preload("res://scripts/city_life.gd")
const RideRules := preload("res://scripts/ride_rules.gd")
const Notebook := preload("res://scripts/notebook.gd")
const EggBook := preload("res://scripts/egg_book.gd")
const Wallet := preload("res://scripts/wallet.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Neon := preload("res://scripts/neon_signs.gd")
const Props := preload("res://scripts/props.gd")
const Fakes := preload("res://tools/fakes.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")

## Two older kebab_order lines (loop 2b) over the Polish bubbles' 70: not this loop's words to
## change (BACKLOG "From loop MW-2").
const OLD_LONG := ["Zamówienie dla pana Krzysztofa z Powiśla. W uwagach: „dużo czosnkowego”.",
		"Powiśle, kamienica bez windy. Klientka prosi: „tylko nie trąbić, sąsiedzi”."]
## The dialogue groups the parodies speak or show.
const GROUPS := ["rechotka", "easter_rechotka", "pedzik", "lezak", "easter_lezak", "kebab_vendor", "kebab_order", "signs",
		"column_posters", "mrozulo_review", "mrozulo_owner", "office", "taxi_rank"]


## Flat ground; a roof over the synthetic facade's box (z < -5 round x 0) for the wall test.
class FakeMap extends Fakes.FlatMap:
	func top_height(x: float, z: float, _r := 0.0) -> float:
		return 12.0 if z < -5.0 and z > -15.0 and absf(x - 5000.0) < 10.0 else 0.0


var problems: Array[String] = []
var verbose := false
var veh: Array = [Vector3.INF, 0.0, false]


## Whether the metro entrance `m` stands on the middle of a flight of `steps`, along it.
func _over_flight(steps: Array, m: Dictionary) -> bool:
	var at := Vector2(m["at"].x, m["at"].z)
	var down := Vector2(sin(m["yaw"]), cos(m["yaw"]))
	for s: Dictionary in steps:
		var f: Array = s["p"]
		var a := Vector2(float(f[0]), float(f[1]))
		var b := Vector2(float(f[-2]), float(f[-1]))
		if at.distance_to((a + b) * 0.5) < 0.5 and absf((b - a).normalized().dot(down)) > 0.98:
			return true
	return false


## How far `at` is from the nearest carriageway's edge, in metres.
func _to_road(roads: Array, at: Vector2) -> float:
	var best := INF
	for r: Dictionary in roads:
		var p: Array = r["p"]
		for i in range(0, p.size() - 2, 2):
			var on := Geometry2D.get_closest_point_to_segment(at, Vector2(p[i], p[i + 1]), Vector2(p[i + 2], p[i + 3]))
			best = minf(best, at.distance_to(on) - float(r["w"]) * 0.5)
	return best


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


## Venues whose wall the game's rays don't find: no name hangs there.
const NO_WALL := ["koszta_marszalkowska"]
## OP21-F2: how far a venue's wall ray must stay from a chain store's front (m): a venue sign is ~3 m wide.
const VENUE_CLEAR := 1.5


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _run() -> void:
	await process_frame
	_check_rules()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var book: Notebook = Notebook.new()
	root.add_child(book)
	if not data is Dictionary or not book.setup(data):
		print("check_parodies: PROBLEM (no map/centrum.json or places.json)")
		quit(1)
		return
	var dlg := Fakes.Dialogue.new()
	dlg.say_words = ["…", "…"]
	dlg.bubbles = Fakes.Bubbles.new()
	dlg.add_child(dlg.bubbles)
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	root.add_child(dlg)
	var wallet: Wallet = Wallet.new()
	wallet.persistent = false
	root.add_child(wallet)
	var eggs: EggBook = EggBook.new()
	eggs.wallet = wallet
	root.add_child(eggs)
	eggs.set_process(false)
	_expect(eggs.load_eggs(), "data/eggs.json doesn't load")
	var map := FakeMap.new()
	root.add_child(map)
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var graph := LaneGraph.new(data["graph"], map)
	var sf: Storefronts = Storefronts.new()
	sf.map = map
	sf.graph = graph
	sf.dialogue = dlg
	sf.hud = hud
	sf.wallet = wallet
	sf.egg_book = eggs
	sf.log_on = verbose
	sf.vehicle = func() -> Array: return veh
	root.add_child(sf)
	sf.set_process(false)
	sf.set_physics_process(false)
	var t0 := Time.get_ticks_usec()
	sf.setup(data, book.places)
	var setup_ms := (Time.get_ticks_usec() - t0) / 1000.0
	_check_picks(sf, data, book, graph)
	_check_words(lines)
	_check_fields(lines)
	_check_glow()
	var wall := await _check_wall(sf)
	await _check_venue_surveys(sf)
	var tick_us := _check_hooks(sf, dlg, hud, wallet, eggs)
	var tris := _check_meshes()
	await _check_sector_steps(sf)
	_check_sector_budget(sf)
	await _check_signs_reader(sf)
	if problems.is_empty():
		print("check_parodies: OK (stamp card, detour once, couriers; %d Frogs, %d at 2 triple corners, %d venues, %d Leżaks in %d zones, %d metro entrances, %d Rowerilo docks; no brand, lines ≤ 70, font; wall %.2f m; stamps, free hot dog once, knock, eggs easter_rechotka easter_lezak once; setup %.0f ms, hook %.1f µs a frame; Frogs %d, Leżak %d, Pędzik %d, wedge %d triangles)" % [
				sf.shops.size(), _triple_n, sf.venues.size(), sf.scooters.size(), sf.zones.size(), sf.metros.size(), sf.docks.size(), wall,
				setup_ms, tick_us, tris[0], tris[1], tris[2], tris[6]])
		quit(0)
	else:
		for p in problems:
			print("  problem: ", p)
		print("check_parodies: %d problems" % problems.size())
		quit(1)


var _triple_n := 0


# 1. ------------------------------------------------------------------------------------------

func _check_rules() -> void:
	# The card: a shop once a day, ten stamps a day, the 10th stamp the free hot dog.
	var r := Storefronts.stamp_rule("n301", [], 0)
	_expect(r["stamp"] and not r["free"], "stamp_rule: a first stamp %s" % r)
	r = Storefronts.stamp_rule("n301", ["n301"], 1)
	_expect(not r["stamp"], "stamp_rule: the same shop twice a day stamps (%s)" % r)
	r = Storefronts.stamp_rule("n402", ["n301"], 9)
	_expect(r["stamp"] and r["free"], "stamp_rule: the 10th stamp isn't the free one (%s)" % r)
	var ten: Array = []
	for k in Storefronts.STAMPS_DAY:
		ten.append("n%d" % (100 + k))
	r = Storefronts.stamp_rule("n5", ten, 2)
	_expect(not r["stamp"], "stamp_rule: an 11th stamp in a day (%s)" % r)
	# A save from before the ids (today's list held list positions): the old entries match no id
	# but still count toward the day's ten until midnight.
	r = Storefronts.stamp_rule("n3", [3, 7], 2)
	_expect(r["stamp"], "stamp_rule: an old position entry blocks a shop by id (%s)" % r)
	var old_nine: Array = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
	r = Storefronts.stamp_rule("n3", old_nine, 2)
	_expect(not r["stamp"], "stamp_rule: ten old position entries do not fill the day (%s)" % r)
	# The detour passenger: half a star once.
	var rr := RideRules.new()
	var b0 := rr.bonus
	_expect(rr.detour() and not rr.detour(), "ride_rules.detour: not once")
	_expect(absf(rr.bonus - b0 - RideRules.BONUS) < 0.001, "ride_rules.detour: bonus %.2f (want %.2f)" % [rr.bonus - b0, RideRules.BONUS])
	# The couriers: 4 by day, 6 at night (× 1.5), Low's half, the pool.
	_expect(CityLife.pedzik_count(13.0) == 4 and CityLife.pedzik_count(1.0) == 6 and CityLife.pedzik_count(22.0) == 6,
			"pedzik_count: day %d, night %d (want 4, 6)" % [CityLife.pedzik_count(13.0), CityLife.pedzik_count(1.0)])
	_expect(CityLife.pedzik_count(13.0, 0.5) == 2 and CityLife.pedzik_count(1.0, 10.0) == CityLife.PEDZIK_CAP,
			"pedzik_count: the half and the cap")
	# Every venue line in the atlas's width.
	for id: String in Storefronts.VENUES:
		for l: String in Storefronts.VENUES[id][0]:
			_expect(Storefronts.line_px(l) <= Neon.ATLAS_W, "venue %s: \"%s\" is %d px (the atlas is %d)" % [id, l, Storefronts.line_px(l), Neon.ATLAS_W])


# 2. ------------------------------------------------------------------------------------------

func _check_picks(sf: Storefronts, data: Dictionary, book: Notebook, graph: LaneGraph) -> void:
	_expect(sf.triple_at.size() == Storefronts.TRIPLES.size(), "triple corners: %d junctions found (want %d)" % [sf.triple_at.size(), Storefronts.TRIPLES.size()])
	_expect(sf.shops.size() >= 130, "Frogs: %d picked (want 130 or more)" % sf.shops.size())
	var lm := Storefronts.landmark_index(data.get("landmarks", []))
	var per_triple := {}
	var plain: Array[Vector2] = []
	for s in sf.shops:
		var r: Vector2 = s["road"]
		if s["triple"] != "":
			if not s["spare"]:
				per_triple[s["triple"]] = int(per_triple.get(s["triple"], 0)) + 1
				_triple_n += 1
			continue
		plain.append(r)
		# chain-shops plan v2 PR 2: every plain Frogs is a placed FROGS of the store table (its id,
		# its door), so the stamp stop stands at the front the city builder drew
		_expect(s.get("real", false) and s.get("table", false), "Frogs at %.0f, %.0f is not a store of the chain table" % [r.x, r.y])
		_expect(str(s.get("id", "")).length() > 1 and str(s["id"]).substr(1).is_valid_int(), "Frogs at %.0f, %.0f: id %s is no OSM id" % [r.x, r.y, s.get("id", "")])
	# Every placed FROGS of the table stands (no 70 m thinning of real stores, plan v2's default) and
	# every Frogs has its own id (the stamps are kept by id).
	var placed_frogs := Storefronts.table_frogs(Storefronts.CHAIN_STORES_PATH).size()
	_expect(plain.size() == placed_frogs, "Frogs: %d plain of %d placed FROGS in the store table" % [plain.size(), placed_frogs])
	var ids := {}
	for s in sf.shops:
		_expect(not ids.has(s["id"]), "Frogs: id %s twice" % s["id"])
		ids[s["id"]] = true
	for id: String in Storefronts.TRIPLES:
		_expect(int(per_triple.get(id, 0)) == 3, "triple corner %s: %d Frogs (want 3)" % [id, per_triple.get(id, 0)])
		var angs: Array[float] = []
		for s in sf.shops:
			if s["triple"] == id and not s["spare"]:
				angs.append(((s["bld"] as Vector2) - sf.triple_at[id]).angle())
		for a in angs.size():
			for b in range(a + 1, angs.size()):
				_expect(absf(angle_difference(angs[a], angs[b])) >= deg_to_rad(59.0), "triple corner %s: two Frogs within 60°" % id)
	# No Frogs on a landmark's wall: every triple-corner site's rays (its own and the swings round
	# the junction, like _place_shop) that meet a landmark outline first are refused by wall_ok
	# (the Frogs on Plac Zbawiciela's church, F 2026-12-10).
	var grid := _building_grid(data.get("buildings", []))
	var lm_hits := 0
	for s in sf.shops:
		if s["triple"] == "":
			continue
		var j: Vector2 = s["j"]
		var far := Storefronts.CORNER_FAR if s.has("corner") else Storefronts.RAY_FAR
		for turn: float in [0.0, 0.35, -0.35, 0.7, -0.7]:
			var road := j + ((s["road"] as Vector2) - j).rotated(turn)
			var bld := j + ((s["bld"] as Vector2) - j).rotated(turn)
			var hit := _first_landmark_wall(lm, grid, data["buildings"], road, bld, far)
			if hit.is_empty():
				continue
			lm_hits += 1
			_expect(not Storefronts.wall_ok(lm, hit["p"], hit["n"]), "triple corner %s: a Frogs may hang on a landmark wall at %.0f, %.0f" % [
					s["triple"], (hit["p"] as Vector2).x, (hit["p"] as Vector2).y])
	_expect(lm_hits > 0, "triple corners: no site's ray meets a landmark (the church guard is not exercised)")
	# The wall the game's ray found on the church's front (3 m proud of its outline), 2026-12-10.
	_expect(not Storefronts.wall_ok(lm, Vector2(-418.8, 1609.1), Vector2(0.0, -1.0)), "Frogs: the Plac Zbawiciela church front is not refused")
	# A building's wall within reach of each (2D): the game's rays (_wall) find it on the colliders.
	var walled := 0
	var n := 0
	for s in sf.shops:
		if s.has("corner") or s.get("table", false):
			continue   # a table store's wall is fitted and checked by tools/chain_stores.py
		n += 1
		if _hit_building(grid, data["buildings"], s["road"], s["bld"], Storefronts.RAY_FAR, Storefronts.SHOP_ROOF):
			walled += 1
	_expect(walled >= n * 0.8, "Frogs: %d of %d have a building's wall within reach (want 80 %%)" % [walled, n])
	# The venues: every one, its name, its wall.
	var at := {}
	for p: Dictionary in book.places:
		at[str(p["id"])] = p
	var seen := {}
	for v in sf.venues:
		seen[v["id"]] = true
		if (Storefronts.CAFES.has(v["id"]) or Storefronts.LOUNGES.has(v["id"]) or Storefronts.TRENDY.has(v["id"])):
			continue
		# The food-hype venues (Storefronts.HYPE) aren't notebook places: no name to match, the wall still.
		if not Storefronts.HYPE.has(v["id"]) and not Storefronts.CINEMAS.has(v["id"]) and not Storefronts.NOWY_SWIAT.has(v["id"]) and not Storefronts.POWISLE.has(v["id"]) and not Storefronts.MARSZALKOWSKA.has(v["id"]) and not Storefronts.KRAKOWSKIE.has(v["id"]) and not Storefronts.ZBAWICIELA.has(v["id"]) and not Storefronts.NOWOGRODZKA.has(v["id"]) and not Storefronts.MAZOWIECKA.has(v["id"]) and not Storefronts.WILCZA.has(v["id"]) and not Storefronts.PRAGA.has(v["id"]) and not Storefronts.VIADUKT.has(v["id"]) and not Storefronts.zaglebie_table().has(v["id"]) and not str(v["id"]).begins_with("kawa_"):
			var name := str(at[v["id"]]["name_pl"]).to_upper()
			var joined := " ".join(v["lines"] as Array)
			_expect(joined == name or name.begins_with(joined + " "), "venue %s: the sign says \"%s\", places.json \"%s\"" % [v["id"], joined, name])
		var ok := false
		var road: Vector2 = v["road"]
		for turn: float in [0.0, 0.3, -0.3, 0.6, -0.6, 1.0, -1.0, 1.57, -1.57, 2.2, -2.2, PI]:
			if _hit_building(grid, data["buildings"], road, road + ((v["bld"] as Vector2) - road).rotated(turn), Storefronts.CORNER_FAR, 2.0):
				ok = true
				break
		_expect(ok, "venue %s: no building's wall within reach of %.0f, %.0f" % [v["id"], road.x, road.y])
	# The tired tube hashes its seed: interpolated, it differs in the last bits and the word breaks up into dots.
	_expect(FileAccess.get_file_as_string("res://shaders/neon.gdshader").contains("varying flat vec4 info"), "neon.gdshader: the sign's seed isn't flat")
	# OP21-F2: no chain store's front stands on a venue's wall stretch (the FROGS built over U WUJKA
	# ERDALA's neon and door): a venue's wall ray within a sign's reach of a placed table front.
	var table: Variant = JSON.parse_string(FileAccess.get_file_as_string(Storefronts.CHAIN_STORES_PATH))
	for r: Dictionary in (table.get("stores", []) if table is Dictionary else []):
		if str(r.get("state", "")) != "placed":
			continue
		var fa := Vector2(r["a"][0], r["a"][1])
		var fb := Vector2(r["b"][0], r["b"][1])
		for v in sf.venues:
			# the venue's wall ray runs from its pavement point to its aim inside the building
			var pts := Geometry2D.get_closest_points_between_segments(v["road"], v["bld"], fa, fb)
			var near := (pts[0] as Vector2).distance_to(pts[1])
			_expect(near > VENUE_CLEAR, "chain store %s's front stands %.1f m from venue %s's wall (the venue's sign and door are there; skip or move the store in its card)" % [r["id"], near, v["id"]])
	# The coffee run's café front (F 2026-11-08): small, and every one of its cafés has a sign to hang under.
	var cafe_tris := Props.cafe_front().get_faces().size() / 3
	_expect(cafe_tris <= 400, "the café front has %d triangles (≤ 400)" % cafe_tris)
	for id: String in Storefronts.CAFE_FRONT_IDS:
		_expect(Storefronts.VENUES.has(id), "café front %s has no venue sign" % id)
	for id: String in Storefronts.VENUES:
		if (Storefronts.CAFES.has(id) or Storefronts.LOUNGES.has(id) or Storefronts.TRENDY.has(id)):
			continue
		if id == "kemal_kebab":
			continue  # its sign is the `kemal` landmark's fascia (check_sites guards that site), not a venue sign
		_expect(seen.has(id), "venue %s: not placed (no address, poi or road)" % id)
	var want_signs := 17 + Storefronts.CAFES.size() + Storefronts.LOUNGES.size() + Storefronts.TRENDY.size() + Storefronts.HYPE.size() + Storefronts.zaglebie_table().size() + Storefronts.CINEMAS.size() + Storefronts.NOWY_SWIAT.size() + Storefronts.POWISLE.size() + Storefronts.MARSZALKOWSKA.size() + Storefronts.KRAKOWSKIE.size() + Storefronts.ZBAWICIELA.size() + Storefronts.NOWOGRODZKA.size() + Storefronts.MAZOWIECKA.size() + Storefronts.WILCZA.size() + Storefronts.PRAGA.size() + Storefronts.VIADUKT.size() + 3  # + the coffee run's three cafés (KROPKA., STORCZYK, MANTRA)
	_expect(sf.venues.size() == want_signs, "venues: %d signs (want %d: 16 venues, Glon twice, %d Coffeechairs, %d shisha lounges, %d trend spots, %d food-hype spots, %d Zagłębie Kebabowe, %d cinemas, %d Nowy Świat shops, %d Powiśle shops, %d Marszałkowska shops, %d Krakowskie shops, %d Plac Zbawiciela cafés, %d Nowogrodzka bars, %d Mazowiecka clubs, %d Wilcza bars, %d Praga bars, %d viaduct bars, 3 coffee-run cafés)" % [sf.venues.size(), want_signs, Storefronts.CAFES.size(), Storefronts.LOUNGES.size(), Storefronts.TRENDY.size(), Storefronts.HYPE.size(), Storefronts.zaglebie_table().size(), Storefronts.CINEMAS.size(), Storefronts.NOWY_SWIAT.size(), Storefronts.POWISLE.size(), Storefronts.MARSZALKOWSKA.size(), Storefronts.KRAKOWSKIE.size(), Storefronts.ZBAWICIELA.size(), Storefronts.NOWOGRODZKA.size(), Storefronts.MAZOWIECKA.size(), Storefronts.WILCZA.size(), Storefronts.PRAGA.size(), Storefronts.VIADUKT.size()])
	# Leżaks and metro entrances: off the lanes; one standing.
	var standing := 0
	for s in sf.scooters:
		var p: Vector3 = s["at"]
		standing += int(s["up"])
		_expect(graph.snap(Vector2(p.x, p.z), 2.0).is_empty(), "Leżak on a lane at %.1f, %.1f" % [p.x, p.z])
	_expect(standing == 1, "Leżaks: %d standing (want 1, easter_lezak)" % standing)
	var nz := 0
	var nl := 0
	var nm := 0
	for p: Dictionary in data.get("pois", []):
		var k := str(p.get("k", ""))
		nz += int(k == "scooter_zone")
		nl += int(k == "scooter")
		nm += int(Storefronts.has_street_entrance(p))
	_expect(sf.scooters.size() == nl and sf.zones.size() == nz, "Leżaks: %d in %d zones (the data has %d and %d)" % [sf.scooters.size(), sf.zones.size(), nl, nz])
	_expect(sf.metros.size() == nm and nm >= 60, "metro entrances: %d (the data has %d street ones)" % [sf.metros.size(), nm])
	var nd := 0
	for p: Dictionary in data.get("pois", []):
		nd += int(str(p.get("k", "")) == "bicycle_rental")
	_expect(sf.docks.size() == nd and nd >= 80, "Rowerilo docks: %d (the data has %d)" % [sf.docks.size(), nd])
	for d in sf.docks:
		_expect(int(d["n"]) >= 4 and int(d["n"]) <= 8, "a dock with %d bikes" % int(d["n"]))
	var stood := 0
	for z in sf.zones:
		stood += int(z["standing"])
	_expect(stood == 1, "zones: %d standing (want 1)" % stood)
	var roofs := 0
	for s in sf.scooters:
		var p: Vector3 = s["at"]
		roofs += int(p.y > sf.map.ground_height(p.x, p.z) + 2.0)
	# 12 until the north-east area (4 Dec 2026) added a stop whose shelter roof gets one.
	_expect(roofs == 13, "Leżaks: %d on a shelter roof (want 13)" % roofs)
	for m in sf.metros:
		_expect(str(m["station"]) != "", "a metro entrance without a station")
		if m["station"] == Storefronts.GDANSKA and m["ref"] in Storefronts.GDANSKA_FLIGHTS:
			_expect(m["form"] == "wedge" and not m["lift"], "Dworzec Gdański ref %s: wrong canopy" % m["ref"])
			var down := Vector2(sin(m["yaw"]), cos(m["yaw"]))
			for offset: float in [-5.5, 0.0, 5.5]:
				var centre := Vector2(m["at"].x, m["at"].z) + offset * down
				_expect(_to_road(data["roads"], centre) >= 2.45, "Dworzec Gdański ref %s: wedge in road" % m["ref"])
		# Dworzec Wileński's glass stands over a mapped stair (centrum.json `steps`), its deep end at the
		# entrance point's end of the flight; "canopy" or "steps" is the fallback of a ref without a row.
		if str(m["station"]) == Storefronts.WILENSKI:
			_expect(str(m["form"]).begins_with("shard") and _over_flight(data["steps"], m),
				"Dworzec Wileński ref %s: %s not over its stair" % [m["ref"], m["form"]])
			var room := _to_road(data["roads"], Vector2(m["at"].x, m["at"].z)) - Props.shard_half_width(m["form"]) - 0.18
			_expect(room > -0.15, "Dworzec Wileński ref %s: %s stands %.1f m into the road" % [m["ref"], m["form"], -room])
		# The central M2 stations' glass wings: on the numbered stairs of the table, off the road, and with
		# no mapped cycle stand, bench, bin, lamp or shelter inside what stops the car.
		if Storefronts.METRO_BUTTERFLIES.has(m["station"]):
			var wings: Dictionary = Storefronts.METRO_BUTTERFLIES[m["station"]][1]
			_expect((m["form"] == "butterfly") == wings.has(m["ref"]), "%s ref %s: form %s" % [m["station"], m["ref"], m["form"]])
		if m["form"] in ["butterfly", "lift"]:
			var stand := Storefronts._stand_xf(m)
			for box: AABB in Props.metro_solids(m["form"], m["size"]):
				for corner in 8:
					var at3 := stand * box.get_endpoint(corner)
					_expect(_to_road(data["roads"], Vector2(at3.x, at3.z)) > 0.3,
							"%s ref %s: %s stands in the road at %.1f,%.1f" % [m["station"], m["ref"], m["form"], at3.x, at3.z])
				for kind: Array in [["bikes", 3], ["benches", 3], ["bins", 3], ["lamps", 2], ["shelters", 3]]:
					var rows: Array = data.get(kind[0], [])
					for i in range(0, rows.size() - 1, kind[1]):
						if absf(rows[i] - m["at"].x) + absf(rows[i + 1] - m["at"].z) > 30.0:
							continue
						var q := stand.affine_inverse() * Vector3(rows[i], m["at"].y, rows[i + 1])
						_expect(not box.has_point(q), "%s ref %s: %s at %.1f,%.1f inside the %s" % [m["station"], m["ref"], kind[0], rows[i], rows[i + 1], m["form"]])
		# Rondo ONZ's entrances are the mw_onz site's wells and OSM lift boxes: no generic tent, wall or
		# lift prop of Storefronts stands in the station's box (F 2026-12-20, "unclear blocks").
		if str(m["station"]) == "Rondo ONZ":
			var mp: Vector3 = m["at"]
			_expect(not Storefronts.in_onz_wells_box(mp.x, mp.z) or m["form"] == "none",
				"Rondo ONZ metro prop (%s) at %.0f,%.0f over the mw_onz wells" % [m["form"], mp.x, mp.z])
	for id: String in Storefronts.NAMED_STANDS:
		_expect(at.has(id), "named kebab stand %s: no place" % id)
	for id: String in Storefronts.STAND_TAGS:
		_expect(at.has(id), "kebab stand tag %s: no place" % id)
	for w: String in Storefronts.BILLBOARDS:
		_expect(at.has(Storefronts.BILLBOARDS[w][0]), "billboard %s: no place %s" % [w, Storefronts.BILLBOARDS[w][0]])


func _building_grid(blds: Array) -> Dictionary:
	var grid := {}
	for i in blds.size():
		var p: Array = blds[i]["p"]
		var lo := Vector2(INF, INF)
		var hi := -lo
		for k in range(0, p.size(), 2):
			lo = lo.min(Vector2(p[k], p[k + 1]))
			hi = hi.max(Vector2(p[k], p[k + 1]))
		for cx in range(floori(lo.x / 64.0), floori(hi.x / 64.0) + 1):
			for cz in range(floori(lo.y / 64.0), floori(hi.y / 64.0) + 1):
				var c := Vector2i(cx, cz)
				if not grid.has(c):
					grid[c] = []
				(grid[c] as Array).append(i)
	return grid


## Where the segment from `road` towards `bld` (up to `far` m) meets a landmark outline before any
## building outline: {"p": the hit, "n": the wall's normal towards the road}; {} otherwise.
func _first_landmark_wall(lm: Dictionary, grid: Dictionary, blds: Array, road: Vector2, bld: Vector2, far: float) -> Dictionary:
	var to := road + (bld - road).normalized() * minf(far, road.distance_to(bld) + 25.0)
	var best := INF
	var out := {}
	var polys: Array = lm["polys"]
	for poly: PackedVector2Array in polys:
		var m := poly.size()
		for e in m:
			var a := poly[e]
			var b := poly[(e + 1) % m]
			var x: Variant = Geometry2D.segment_intersects_segment(road, to, a, b)
			if x != null and road.distance_to(x) < best:
				best = road.distance_to(x)
				var n := (b - a).orthogonal().normalized()
				if n.dot(road - (x as Vector2)) < 0.0:
					n = -n
				out = {"p": x, "n": n}
	if out.is_empty():
		return {}
	var seen := {}
	var steps := ceili(road.distance_to(to) / 32.0) + 1
	for k in steps + 1:
		var q := road.lerp(to, float(k) / steps)
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for i: int in grid.get(Vector2i(floori(q.x / 64.0) + dx, floori(q.y / 64.0) + dz), []):
					if seen.has(i):
						continue
					seen[i] = true
					var p: Array = blds[i]["p"]
					var mm := p.size() / 2
					for e in mm:
						var x: Variant = Geometry2D.segment_intersects_segment(road, to,
								Vector2(p[e * 2], p[e * 2 + 1]), Vector2(p[(e + 1) % mm * 2], p[(e + 1) % mm * 2 + 1]))
						if x != null and road.distance_to(x) < best - 0.5:
							return {}
	return out


## The first building outline the segment from `road` towards `bld` (up to `far` m) crosses is
## at least `tall` m high.
func _hit_building(grid: Dictionary, blds: Array, road: Vector2, bld: Vector2, far: float, tall: float) -> bool:
	var dir := (bld - road).normalized()
	var reach := minf(far, road.distance_to(bld) + 25.0)
	var to := road + dir * reach
	var best := INF
	var best_h := 0.0
	var seen := {}
	var steps := ceili(reach / 32.0) + 1
	for k in steps + 1:
		var q := road.lerp(to, float(k) / steps)
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for i: int in grid.get(Vector2i(floori(q.x / 64.0) + dx, floori(q.y / 64.0) + dz), []):
					if seen.has(i):
						continue
					seen[i] = true
					var p: Array = blds[i]["p"]
					var m := p.size() / 2
					for e in m:
						var a := Vector2(p[e * 2], p[e * 2 + 1])
						var b := Vector2(p[(e + 1) % m * 2], p[(e + 1) % m * 2 + 1])
						var x: Variant = Geometry2D.segment_intersects_segment(road, to, a, b)
						if x != null:
							var d := road.distance_to(x)
							if d < best:
								best = d
								best_h = float(blds[i]["h"])
	return best < INF and best_h >= tall


# 3. ------------------------------------------------------------------------------------------

## A line's tubes and their glow in the atlas: the bytes `_draw_line` writes are what the plain
## picture gives (each pixel takes the brightest of the tubes near it), and it keeps to its row.
func _check_glow() -> void:
	var h := Neon.ROW_H * 3
	for glow: bool in [true, false]:
		var img := Image.create_empty(Neon.ATLAS_W, h, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 1))
		var px := img.get_data()
		Storefronts._draw_line(px, "ŻÓŁĆ 24 · gjpq", Neon.ROW_H, glow)
		var tube := {}
		PixelFont.each_pixel("ŻÓŁĆ 24 · gjpq", Neon.PAD, func(x: int, row: int) -> void:
			if x < Neon.ATLAS_W:
				tube[Vector2i(x, Neon.ROW_H + row)] = true)
		for p: Vector2i in tube:
			for d in (25 if glow else 0):
				var q := p + Vector2i(d % 5 - 2, d / 5 - 2)
				if q.x >= 0 and q.x < Neon.ATLAS_W and q.y >= Neon.ROW_H and q.y < Neon.ROW_H * 2:
					var g := 1.0 - (absi(q.x - p.x) + absi(q.y - p.y)) / 4.0
					img.set_pixelv(q, Color(0, maxf(img.get_pixelv(q).g, g), 0, 1))
		for p: Vector2i in tube:
			img.set_pixelv(p, Color(1, 1, 0, 1))
		_expect(not tube.is_empty() and px == img.get_data(), "a sign line's %s differs from the plain drawing" % ("glow" if glow else "sharp letters"))


## In every group of the file, a line's Polish and English take the same number of values (%s, %d), and so do all
## lines with the same {"only": key}. A wedding shout filed among the closed race's words broke its "AHEAD %s %s s".
func _check_fields(lines: Dictionary) -> void:
	var field := RegEx.create_from_string("%[+\\-0-9.]*[sdf]")
	for g: String in lines:
		if not lines[g] is Array:
			continue
		var by_key := {}
		for l: Variant in lines[g]:
			if not l is Array or (l as Array).size() < 2 or not l[0] is String or not l[1] is String:
				continue
			var n := field.search_all(str(l[0]).replace("%%", "")).size()
			_expect(field.search_all(str(l[1]).replace("%%", "")).size() == n, "%s: PL and EN take different values: %s" % [g, l])
			if (l as Array).size() < 3 or not l[2] is Dictionary or not (l[2] as Dictionary).has("only"):
				continue
			var key := str(l[2]["only"])
			_expect(int(by_key.get_or_add(key, n)) == n, "%s: a line for \"%s\" takes other values than its first: %s" % [g, key, l[0]])


func _check_words(lines: Dictionary) -> void:
	var sign: Array = preload("res://scripts/dialogue.gd").words("street_records", "sign")
	_expect(sign == ["FOTORADAR", "SPEED CAMERA"], "the lens sign uses a generic bilingual parody label")
	var deny := _denylist()
	var world: Array[String] = ["FROGS", "24", "M", "HOT DOG GRATIS! · FREE HOT DOG!"]
	for id: String in Storefronts.VENUES:
		for l: String in Storefronts.VENUES[id][0]:
			world.append(l)
	for id: String in Storefronts.NAMED_STANDS:
		world.append(Storefronts.NAMED_STANDS[id][0])
	for w: String in Storefronts.BILLBOARDS:
		world.append(w)
	# The landmarks' own signs (towers' crowns, Centrum LIM's tenants, the roof screens' adverts).
	for w: String in Neon.LANDMARK_WORDS:
		world.append(w)
	for shops: Array in Neon.MDM_SHOPS.values():
		for shop: Array in shops:
			world.append(shop[4])
			_expect(str(shop[5]) != "", "MDM shop without an English gloss: %s" % shop[4])
	for g: String in GROUPS:
		_expect(lines.has(g), "dialogue.json: no group %s" % g)
		for l: Array in lines.get(g, []):
			_expect(l.size() >= 2 and str(l[0]) != "" and str(l[1]) != "", "%s: a line without PL + EN (%s)" % [g, l])
			var pl := str(l[0])
			_expect(pl.length() <= 70 or pl in OLD_LONG, "%s: %d characters: %s" % [g, pl.length(), pl])
			for k in mini(2, l.size()):
				var hit := _deny_hit(str(l[k]), deny)
				_expect(hit == "", "%s: a real name (%s) in \"%s\"" % [g, hit, l[k]])
			# The parodies' own signs and posters (the older ones are eggs.gd's: BACKLOG).
			if g in ["signs", "column_posters"]:
				for w in ["FROGS", "ŁUBER", "PĘDZIK", "LEŻAK"]:
					if pl.to_upper().contains(w):
						world.append(pl.to_upper())
						break
	for s in world:
		var hit := _deny_hit(s, deny)
		_expect(hit == "", "a real name (%s) on a sign: \"%s\"" % [hit, s])
		for c in s.to_upper():
			_expect(c == " " or PixelFont.GLYPHS.has(c) or PixelFont.MARKED.has(c), "the pixel font has no \"%s\" (in \"%s\")" % [c, s])


func _denylist() -> Array[String]:
	var out: Array[String] = []
	var json: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	if not json is Dictionary:
		problems.append("data/brand_denylist.json is missing or does not parse")
		return out
	for key in ["names", "rejected"]:
		for n in json.get(key, []):
			out.append(str(n).to_lower())
	return out


## The denylisted name `text` holds as a whole word or phrase (check_places.gd's rule), or "".
static func _deny_hit(text: String, deny: Array[String]) -> String:
	var low := text.to_lower()
	for n in deny:
		var from := 0
		while true:
			var i := low.find(n, from)
			if i < 0:
				break
			var before := low[i - 1] if i > 0 else " "
			var after := low[i + n.length()] if i + n.length() < low.length() else " "
			if not _wordy(before) and not _wordy(after):
				return n
			from = i + 1
	return ""


static func _wordy(c: String) -> bool:
	return c.to_upper() != c.to_lower() or c.is_valid_int()


# 4. ------------------------------------------------------------------------------------------

## A 20 m facade (a 20 × 10 × 10 m box under a sector root, its face at z = -5, x 4990-5010).
func _check_wall(sf: Storefronts) -> float:
	var sector := Node3D.new()
	sector.name = "s_9_0"
	root.add_child(sector)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(20.0, 10.0, 10.0)
	shape.shape = box
	body.add_child(shape)
	body.position = Vector3(5000.0, 5.0, -10.0)
	sector.add_child(body)
	var small := StaticBody3D.new()
	var sshape := CollisionShape3D.new()
	var sbox := BoxShape3D.new()
	sbox.size = Vector3(2.0, 10.0, 2.0)
	sshape.shape = sbox
	small.add_child(sshape)
	small.position = Vector3(5100.0, 5.0, -6.0)
	sector.add_child(small)
	await physics_frame
	await physics_frame
	var space := sf.get_world_3d().direct_space_state
	var w := sf._wall(space, Vector2(5003.0, 4.0), Vector2(5001.0, -10.0), Storefronts.SHOP_SIDE, Storefronts.SHOP_ROOF)
	var off := INF
	if w.is_empty():
		problems.append("wall: no wall found on the synthetic facade")
	else:
		var p: Vector3 = w["p"]
		var n: Vector3 = w["n"]
		_expect(absf(p.z + 5.0) < 0.05 and n.distance_to(Vector3(0, 0, 1)) < 0.01, "wall: at %s facing %s (want z -5, +z)" % [p, n])
		off = absf(p.z + 5.0) + 0.14
		_expect(off <= 0.3, "wall: a sign %.2f m off the facade (want within 0.3)" % off)
	var w2 := sf._wall(space, Vector2(5100.0, 4.0), Vector2(5100.0, -8.0), Storefronts.SHOP_SIDE, 0.5)
	_expect(w2.is_empty(), "wall: a 2 m wall taken for a shop's %.1f m" % (Storefronts.SHOP_SIDE * 2.0))
	sector.queue_free()
	return off


## A sector that comes in while driving gets its sites over some frames, one that the game waits for
## at once; one that leaves half-way leaves nothing behind. And neither owner reads a MultiMesh back
## the plain way when a sector comes in: that waits for the graphics chip (a jolt of 10 ms and more
## on the phones at every sector, 2026-12-31; headless there is no chip, so the source is read).
func _check_sector_steps(sf: Storefronts) -> void:
	for path in ["res://scripts/storefronts.gd", "res://scripts/buses.gd"]:
		var source := FileAccess.get_file_as_string(path)
		_expect(not source.is_empty() and not source.contains(".get_instance_transform("), "%s reads a MultiMesh's instances back" % path)
	var key := Vector2i.ZERO
	var most := 0
	for k: Vector2i in sf._by_key:
		var n: int = (sf._by_key[k]["metros"] as Array).size()
		if n > most:
			most = n
			key = k
	var made := []
	for now: bool in [false, true, false]:
		var sector := Node3D.new()
		sector.name = "s_%d_%d" % [key.x, key.y]
		root.add_child(sector)
		await physics_frame
		sf.on_sector_ready(sector, now)
		_expect((sector.get_node_or_null("StreetProps") != null) == now, "sector steps: the props %s" % ("wait although the game waits for the sector" if now else "are all made in the frame the sector comes in"))
		if made.size() == 2:
			sector.free()
		var frames := 0
		while (not sf._steps.is_empty() or not sf._urgent_steps.is_empty()) and frames < 1000:
			sf._physics_process(1.0 / 60.0)
			frames += 1
		_expect(sf._steps.is_empty() and sf._urgent_steps.is_empty(), "sector steps: work remains after 1,000 frames")
		_expect(not now or frames == 1, "sector steps: %d frames for a sector the game waits for" % frames)
		if made.size() == 2:
			break
		var props := sector.get_node_or_null("StreetProps") as MeshInstance3D
		made.append(props.mesh.get_aabb() if props != null else AABB())
		sector.free()
	_expect(most > 0 and made[0] == made[1] and (made[0] as AABB).size.length() > 1.0, "sector steps: other props in steps %s than at once %s" % made)


## Force a second sector while ordinary work already exceeds a physics frame's budget.
func _check_sector_budget(sf: Storefronts) -> void:
	var keys: Array = sf._by_key.keys()
	var ordinary := Node3D.new()
	var forced := Node3D.new()
	for sector: Node3D in [ordinary, forced]:
		var key: Vector2i = keys.pop_back()
		sector.name = "s_%d_%d" % [key.x, key.y]
		root.add_child(sector)
	sf.on_sector_ready(ordinary)
	var regular: Callable = sf._steps[0][2]
	sf._steps[0][2] = func() -> void:
		var until := Time.get_ticks_usec() + Storefronts.STEPS_USEC
		regular.call()
		while Time.get_ticks_usec() < until:
			pass
	var deferred := [false]
	sf._steps.append([Storefronts._root_key(ordinary), ordinary.get_instance_id(),
			func() -> void: deferred[0] = true])
	sf.on_sector_ready(forced, true)
	sf._physics_process(1.0 / 60.0)
	_expect(not deferred[0], "a forced sector leaves ordinary work over budget for the next physics frame")
	_expect(sf._urgent_steps.is_empty() and sf._steps.all(func(step: Array) -> bool: return step[1] == ordinary.get_instance_id()),
			"the forced sector finishes in the first physics frame")
	for i in 1000:
		if sf._steps.is_empty():
			break
		sf._physics_process(1.0 / 60.0)
	_expect(deferred[0], "ordinary work resumes after the forced sector")
	ordinary.free()
	forced.free()
	sf._physics_process(1.0 / 60.0)


## The answer with a sector's baked signs: it adds the new ones, and it may come after the sector has
## left (a script error then, which verify.sh counts as a failure; PR #2332 had one).
func _check_signs_reader(sf: Storefronts) -> void:
	var adds: Array[Array] = [[Transform3D.IDENTITY, Color.WHITE, Color.WHITE]]
	var had := PackedFloat32Array()
	had.resize(Storefronts.SIGN_FLOATS)
	for leaves: bool in [false, true]:
		var mmi := MultiMeshInstance3D.new()
		mmi.material_override = ShaderMaterial.new()
		sf._add_signs(mmi, PackedFloat32Array(), adds)
		var read := sf._signs_reader(mmi, adds)
		if leaves:
			mmi.free()
		read.call(had.to_byte_array())
		await process_frame
		if not leaves:
			_expect(mmi.multimesh.instance_count == 2, "signs: %d after the read of one and one more (want 2)" % mmi.multimesh.instance_count)
			mmi.free()


## Resolve the same rays as the game, with the prebuilt heights and colliders beside the
## venue approaches. Compare the reservation with the actual line transforms after fitting.
func _check_venue_surveys(sf: Storefronts) -> void:
	var surveyed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/venue_signs.json"))
	_expect(surveyed is Dictionary, "data/venue_signs.json can't be read")
	if not surveyed is Dictionary:
		return
	var rows: Dictionary = surveyed.duplicate()
	var can_resolve := ResourceLoader.exists(SectorStreamer.INDEX_SCENE)
	var keys := {}
	for venue: Dictionary in sf.venues:
		if not (venue["facade_sign"] as Dictionary).is_empty():
			continue
		var id: String = venue.id
		var row: Array = rows.get(id, [])
		_expect(id in NO_WALL or row.size() == 7, "venue %s: no row in data/venue_signs.json" % id)
		_expect(row.is_empty() or row.size() == 7 and Array(row[6]) == Array(venue.lines), "venue %s: its words differ from data/venue_signs.json" % id)
		var road: Vector2 = venue.road
		if not can_resolve:
			if row.size() == 7:
				var widest := 0
				for line: String in venue.lines:
					widest = maxi(widest, Storefronts.line_px(line))
				_expect(float(row[4]) >= widest * Storefronts.VENUE_PX_MIN - 0.01, "venue %s: its name outgrew its survey" % id)
				_expect(Vector2(row[0], row[1]).distance_to(road) <= Storefronts.CORNER_FAR + 5.0,
						"venue %s: its surveyed wall is out of reach" % id)
			continue
		var reach := Storefronts.CORNER_FAR + 12.0
		var lo := MapBuilder.sector_of(road.x - reach, road.y - reach)
		var hi := MapBuilder.sector_of(road.x + reach, road.y + reach)
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				keys[Vector2i(x, z)] = true
	if not can_resolve:
		print("venue sign survey: transform check skipped (no prebuilt sectors)")
		return
	var map: Node3D = (load(SectorStreamer.INDEX_SCENE) as PackedScene).instantiate()
	root.add_child(map)
	map.data = map.index_data
	map.hydrate_heights()
	for key in keys:
		var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
		if not ResourceLoader.exists(path):
			continue
		var sector := (load(path) as PackedScene).instantiate()
		for child in sector.get_children():
			if not child is StaticBody3D or child.is_in_group(MapBuilder.XMAS_SET):
				child.free()
		map.add_child(sector)
	await physics_frame
	await physics_frame
	var flat := sf.map
	sf.map = map
	var space := map.get_world_3d().direct_space_state
	var checked := 0
	for i in sf.venues.size():
		var venue: Dictionary = sf.venues[i]
		if not (venue["facade_sign"] as Dictionary).is_empty():
			continue
		var id: String = venue.id
		var row: Array = rows.get(id, [])
		rows.erase(id)
		sf.venues[i] = venue.duplicate()
		sf._place_venue(i, space)
		var signs: Array = sf.venues[i].get("xfs", [])
		sf.venues[i] = venue
		if signs.is_empty():
			_expect(id in NO_WALL and row.is_empty(), "venue %s: its recorded sign has no resolved wall" % id)
			continue
		checked += 1
		var actual := _venue_rectangle(signs)
		_expect(_same_venue_rectangle(row.slice(0, 6), actual),
				"venue %s: venue_signs.json %s differs from resolved %s" % [id, row, actual])
	for id: String in rows:
		_expect(false, "venue %s: unused row in data/venue_signs.json" % id)
	sf.map = flat
	map.free()
	print("venue sign survey: %d resolved rectangles checked" % checked)


static func _venue_rectangle(signs: Array) -> Array:
	var first: Transform3D = signs[0]
	var normal := first.basis.z
	var wall := first.origin - normal * Neon.WALL_OFFSET
	var width := 0.0
	var top := -INF
	for sign: Transform3D in signs:
		width = maxf(width, sign.basis.x.length())
		top = maxf(top, sign.origin.y + sign.basis.y.length() * 0.5)
	return [wall.x, wall.z, normal.x, normal.z, width, top]


static func _same_venue_rectangle(row: Array, actual: Array) -> bool:
	if row.size() != actual.size():
		return false
	for i in row.size():
		var tolerance := 0.0002 if i in [2, 3] else 0.012
		if absf(float(row[i]) - float(actual[i])) > tolerance:
			return false
	return true


# 5. ------------------------------------------------------------------------------------------

func _check_hooks(sf: Storefronts, dlg: Fakes.Dialogue, hud: Fakes.Hud, wallet: Wallet, eggs: EggBook) -> float:
	# Twelve shops "on their walls" (the game's rays do this at sector load).
	var picked: Array[int] = []
	for i in sf.shops.size():
		if sf.shops[i]["triple"] != "" or picked.size() >= 12:
			continue
		var r: Vector2 = sf.shops[i]["road"]
		sf.shops[i]["door"] = r
		sf.shops[i]["state"] = 1
		picked.append(i)
	sf._index_doors()
	sf.stamps = 0
	wallet.keep["frogs_today"] = []
	wallet.keep["frogs_day"] = EggBook.today()
	var door: Vector2 = sf.shops[picked[0]]["door"]
	# At 30 km/h past the door: nothing.
	veh = [Vector3(door.x, 0.0, door.y), 30.0, false]
	_frames(sf, 4.0)
	_expect(sf.stamps == 0, "stamps: %d at 30 km/h (want 0)" % sf.stamps)
	# Stopped 3 s: one stamp, its toast and line.
	veh = [Vector3(door.x + 1.0, 0.0, door.y), 0.0, false]
	_frames(sf, 3.0)
	_expect(sf.stamps == 1 and hud.toasts.size() == 1 and dlg.count("rechotka", "stamp") == 1,
			"stamps: %d, %d toasts, %d stamp lines after a stop (want 1 each)" % [sf.stamps, hud.toasts.size(), dlg.count("rechotka", "stamp")])
	# Staying, and coming back: no second stamp today.
	_frames(sf, 5.0)
	veh = [Vector3(door.x + 300.0, 0.0, door.y), 0.0, false]
	_frames(sf, 1.0)
	veh = [Vector3(door.x + 1.0, 0.0, door.y), 0.0, false]
	_frames(sf, 3.0)
	_expect(sf.stamps == 1, "stamps: %d after the same shop again (want 1)" % sf.stamps)
	# The card at 9: the next shop is the free hot dog (+10 respect once), then a new card.
	sf.preset_stamps(9)
	var r0 := wallet.respect
	var d2: Vector2 = sf.shops[picked[1]]["door"]
	veh = [Vector3(d2.x, 0.0, d2.y), 0.0, false]
	_frames(sf, 3.0)
	_expect(wallet.respect - r0 == Storefronts.FREE_RESPECT and sf.stamps == 0 and hud.notes.size() == 1,
			"free hot dog: +%d respect, card %d, %d notes (want +%d, 0, 1)" % [wallet.respect - r0, sf.stamps, hud.notes.size(), Storefronts.FREE_RESPECT])
	_frames(sf, 4.0)
	_expect(wallet.respect - r0 == Storefronts.FREE_RESPECT, "free hot dog: paid again (+%d)" % (wallet.respect - r0))
	# The knock: the car through a lying Leżak at 20 km/h moves it 1-3 m, one aside a minute.
	var li := -1
	for i in sf.scooters.size():
		if not sf.scooters[i]["up"]:
			li = i
			break
	var at0: Vector3 = sf.scooters[li]["at"]
	veh = [at0 + Vector3(0.5, 0.0, 0.0), 20.0, false]
	sf._process(1.0 / 60.0)
	var moved := Vector2(at0.x, at0.z).distance_to(Vector2(sf.scooters[li]["at"].x, sf.scooters[li]["at"].z))
	_expect(moved >= 0.29 and moved <= 3.01, "knock: the Leżak moved %.2f m (want 1-3, or 0.3 by a lane)" % moved)
	_expect((dlg.bubbles as Fakes.Bubbles).said.size() == 1, "knock: %d asides (want 1)" % (dlg.bubbles as Fakes.Bubbles).said.size())
	var at1: Vector3 = sf.scooters[li]["at"]
	veh = [at1 + Vector3(0.3, 0.0, 0.0), 20.0, false]
	sf._process(1.0 / 60.0)
	_expect((dlg.bubbles as Fakes.Bubbles).said.size() == 1, "knock: a second aside within the minute")
	# The eggs on synthetic stops: within their reach, still, 2 s.
	for id: String in ["easter_rechotka", "easter_lezak"]:
		_expect(eggs.by_id.has(id), "eggs.json: no %s card" % id)
		if not eggs.by_id.has(id):
			continue
		var e: Dictionary = eggs.eggs[eggs.by_id[id]]
		var pos: Vector2 = e.get("at", Vector2.INF)
		_expect(pos != Vector2.INF, "%s: not placed (move_egg)" % id)
		if pos == Vector2.INF:
			continue
		var mem := {}
		var fired := false
		for k in 6:
			fired = EggBook.step(e, {"pos": Vector3(pos.x + 3.0, 0.0, pos.y), "kmh": 0.0, "hour": 23.0, "weekday": 5}, mem, 0.5) or fired
		_expect(fired, "%s: didn't fire on a 3 s stop at its place" % id)
		var mem2 := {}
		var bad := false
		for k in 10:
			bad = EggBook.step(e, {"pos": Vector3(pos.x + 3.0, 0.0, pos.y), "kmh": 40.0, "hour": 23.0, "weekday": 5}, mem2, 0.5) or bad
			bad = EggBook.step(e, {"pos": Vector3(pos.x + 80.0, 0.0, pos.y), "kmh": 0.0, "hour": 23.0, "weekday": 5}, mem2, 0.5) or bad
		_expect(not bad, "%s: fired at 40 km/h or 80 m away" % id)
		var rb := wallet.respect
		_expect(eggs.record(id) and not eggs.record(id), "%s: not recorded once" % id)
		_expect(wallet.respect - rb == int(e["reward"]["respect"]), "%s: paid %d (want %d)" % [id, wallet.respect - rb, e["reward"]["respect"]])
	# The cost: the hook a frame, moving past the doors (the 2 Hz tick and the knock's cells).
	sf.spent_usec = 0
	var frames := 3000
	for k in frames:
		var q := door + Vector2(float(k % 600) * 0.3, 0.0)
		veh = [Vector3(q.x, 0.0, q.y), 25.0, false]
		sf._process(1.0 / 60.0)
	var us := float(sf.spent_usec) / frames
	_expect(us < 50.0, "cost: %.1f µs a frame (budget 50)" % us)
	return us


func _frames(sf: Storefronts, seconds: float) -> void:
	for k in roundi(seconds * 60.0):
		sf._process(1.0 / 60.0)


# 6. ------------------------------------------------------------------------------------------

func _check_meshes() -> Array[int]:
	var out: Array[int] = []
	# The courier's wheels are rings (Models.tyre_ring): 168 triangles more than two flat squares.
	var rows: Array = [[Props.frogs_shop(), 600, "Frogs shop"], [Props.lezak(), 120, "Leżak"], [Props.pedzik_rider(), 350, "Pędzik rider"]]
	# Exercise the whole prop including any common treads, lift and post.
	for form: String in ["canopy", "steps", "footway", "wedge"]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		Props.add_metro_entrance(st, Transform3D.IDENTITY, form, true)
		var entrance := st.commit()
		if form == "wedge":
			var size := entrance.get_aabb().size
			_expect(entrance.get_surface_count() == 1 and size.z >= 11.0 and size.x >= 4.8 and size.y >= 4.5,
					"Dworzec Gdański: expected one long, tall wedge")
		rows.append([entrance, 250 if form == "wedge" else 900, "metro entrance " + form])
	for form: Array in [["butterfly", 620], ["lift", 270]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		Props.add_metro_entrance(st, Transform3D.IDENTITY, form[0])
		rows.append([st.commit(), form[1], "metro entrance " + str(form[0])])
	for row: Array in rows:
		var m: ArrayMesh = row[0]
		var n := 0
		for s in m.get_surface_count():
			var a := m.surface_get_arrays(s)
			var idx: Variant = a[Mesh.ARRAY_INDEX]
			n += (idx as PackedInt32Array).size() / 3 if idx != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
		_expect(n <= int(row[1]), "%s: %d triangles (budget %d)" % [row[2], n, row[1]])
		out.append(n)
	return out
