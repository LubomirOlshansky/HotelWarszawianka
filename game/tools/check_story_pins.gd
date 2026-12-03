extends SceneTree
## PT-63: audit the fixed and map-derived road targets that main.gd feeds to the minimap.
## Flying-only targets, procedural delivery addresses and moving rivals have their own route rules.

const BarCrawl := preload("res://scripts/bar_crawl.gd")
const BoatRace := preload("res://scripts/boat_race.gd")
const Car := preload("res://scripts/car.gd")
const CityLife := preload("res://scripts/city_life.gd")
const CoffeeRun := preload("res://scripts/coffee_run.gd")
const Crowds := preload("res://scripts/crowds.gd")
const DriftEvent := preload("res://scripts/drift_event.gd")
const EvTow := preload("res://scripts/ev_tow.gd")
const Fakes := preload("res://tools/fakes.gd")
const Garage := preload("res://scripts/garage.gd")
const Jobs := preload("res://scripts/jobs.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Rave := preload("res://scripts/rave.gd")
const Shisha := preload("res://scripts/shisha.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const StreetMeet := preload("res://scripts/street_meet.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Tapczan := preload("res://scripts/tapczan.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Tour := preload("res://scripts/tour.gd")
const TrendJob := preload("res://scripts/trend_job.gd")
const Zaglebie := preload("res://scripts/zaglebie.gd")

## PT-63: identify known off-graph pins by label and position so a new pin cannot inherit an exception.
## Distances are to the nearest SCC lane reachable from the map spawn.
const KNOWN_OFF_GRAPH: Array[String] = [
	# The nearest lanes are on Sokola, across railway fences. The plaza needs its actual entrance.
	"Parking pod Narodowym gate at 1326.0,-787.0", # 136.5 m
	"Chapter 4 / meet2 race finish at 1326.0,-787.0", # 136.5 m
	"meet2 start / exit at 1316.0,-795.3", # 123.6 m
	# The boat parking spot needs an access lane. The closest connected lane is across water.
	"Szymek / boat CAR_SPOT at 1446.0,716.0", # 164.0 m
	# The rave door snaps onto the depot's isolated pocket, with no in-map route from spawn.
	"Rave door / zajezdnia at 1246.4,-2029.7", # 201.4 m
	# Existing gaps at rescue doors and kebab stands, including an unreachable job ring.
	"hospital / Ibis at -2988.5,-743.4", # 63.5 m
	"hospital / Wojewódzki Szpital Chirurgii Urazowej at -3078.1,1639.4", # 64.3 m
	"hospital / Szpital Praski at 346.9,-1880.5", # 72.4 m
	"kebab anchor / -702.5,214.8 at -702.5,214.8", # 72.8 m
	"kebab anchor / -355.5,1667.2 at -355.5,1667.2", # 86.5 m
	"kebab ring / Kebab · Kebab 24h at -369.4,1672.3 at -369.4,1672.3", # 84.5 m
]
## Both tours must generate every stop used by their authored itinerary.
const TOUR_STOPS := {
	"kino": ["amondo", "atlantic", "kinoteka", "muranow"],
	"dekalog": ["noakowskiego", "trzech_krzyzy", "uniwersytet", "europejski", "kawiarnia", "osiedle"],
}

var _pins: Array[Dictionary] = []


func _initialize() -> void:
	_run.call_deferred()


## Use the same graph as the minimap and check reachability over roads inside the map.
func _run() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary or not data.has("graph"):
		print("check_story_pins: FAIL (no lane graph in map/centrum.json)")
		quit(1)
		return
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var graph := LaneGraph.new(data["graph"], map)
	var notes := Notebook.new()
	notes.setup(data)
	var places := {}
	for p: Dictionary in notes.places:
		places[str(p["id"])] = p["at"]
	notes.free()
	_story_pins(graph, map, data["origin"], places)
	_poi_pins(graph, map, data, places)
	var spawn: Dictionary = data["spawn"]
	var anchor := graph.nearest_node(Vector2(spawn["x"], spawn["z"]))
	var from_spawn := graph.distances_from(anchor, false)
	var to_spawn := graph.distances_to(anchor, INF, false)
	var failures := 0
	var warnings := 0
	var exceptions := 0
	for pin: Dictionary in _pins:
		var at: Vector2 = pin["at"]
		var label: String = pin["name"]
		if not at.is_finite():
			print("FAIL | %s | missing pin" % label)
			failures += 1
			continue
		# PT-63: use TargetRoute's original snap rule and RouteLine's in-map road search.
		var hit := graph.snap(at, TargetRoute.SNAP_M, Vector2.ZERO, true)
		var problem := ""
		if hit.is_empty():
			problem = "no 60 m SCC snap"
		elif from_spawn[graph.e_a[int(hit[0])]] == INF:
			problem = "no route from spawn"
		elif bool(pin["check_exit"]) and to_spawn[graph.e_b[int(hit[0])]] == INF:
			problem = "no route back to spawn"
		if problem.is_empty():
			continue
		var key := "%s at %.1f,%.1f" % [label, at.x, at.y]
		var status := "FAIL"
		if bool(pin["scenic"]):
			status = "WARN"
			warnings += 1
		elif key in KNOWN_OFF_GRAPH:
			status = "KNOWN"
			exceptions += 1
		else:
			failures += 1
		var nearest := _nearest_scc(graph, at, from_spawn)
		var edge := int(nearest[0])
		print("%s | %s | %s | %.1f m to nearest reachable SCC lane | %s" % [
			status, key, problem, float(nearest[1]), graph.e_name[edge] if edge >= 0 else ""])
	# PT-77 (Autopilot 2026-12-01): Kebabulo's errands pay by the lane graph's road, not straight
	# × 1.3. Kebabulo's van by the Palm → his Plac Trzech Krzyży spot (trend_job.gd ML_SPOTS) is
	# 358 m straight and ~1.1 km by road (the one-way grid): the errand's road must say the long way.
	var tj := TrendJob.new()
	tj.graph = graph
	var ra := Vector2(-233.0, 202.0)
	var rb := Vector2(-135.5, 546.1)
	var road: float = tj._road_m(ra, rb)
	tj.free()
	if road < ra.distance_to(rb) * 2.0:
		print("FAIL | trend job road | the Palm → Plac Trzech Krzyży: %.0f m, straight %.0f m: not the lane graph's road (PT-77)" % [road, ra.distance_to(rb)])
		failures += 1
	print("check_story_pins: %s (%d pins, %d known off-graph, %d warnings, %d failures; trend job road %.0f m)" % [
		"OK" if failures == 0 else "FAIL", _pins.size(), exceptions, warnings, failures, road])
	quit(int(failures != 0))


## Diagnose failed snaps with the nearest reachable lane, even outside the router's grid and cutoff.
func _nearest_scc(graph: LaneGraph, at: Vector2, from_spawn: PackedFloat32Array) -> Array:
	var best_e := -1
	var best_d := INF
	for e in graph.e_a.size():
		var from := graph.e_a[e]
		if from_spawn[from] == INF or not graph.node_out[from].has(e) \
				or graph.node_scc[from] == 0 or graph.node_scc[graph.e_b[e]] == 0:
			continue
		var first := graph.e_first[e]
		for k in range(first, first + graph.e_count[e] - 1):
			var a := graph.pts[k]
			var b := graph.pts[k + 1]
			var p := Geometry2D.get_closest_point_to_segment(at, a, b)
			if p.distance_to(at) > best_d + 32.0:
				continue
			var s0 := maxf(graph.e_s0[e], graph.cum[k])
			var s1 := minf(graph.e_s1[e], graph.cum[k + 1])
			if s0 > s1:
				continue
			for lane: int in graph.e_lanes[e]:
				var off := graph.lane_offset(e, lane)
				var la := graph.point_at(e, s0, off)
				var lb := graph.point_at(e, s1, off)
				var d := at.distance_to(Geometry2D.get_closest_point_to_segment(at, la, lb))
				if d < best_d:
					best_d = d
					best_e = e
	return [best_e, best_d]


## Record required targets and the optional scenic pins that only warrant a warning.
func _pin(label: String, at: Vector2, scenic := false, check_exit := false) -> void:
	_pins.append({"name": label, "at": at, "scenic": scenic, "check_exit": check_exit})


func _xz(at: Vector3) -> Vector2:
	return Vector2(at.x, at.z)


## Record a missing kerb as a failed pin, so failures in the generators cannot shrink the audit.
func _kerb(label: String, point: Dictionary) -> void:
	_pin(label, _xz(point.get("at", Vector3.INF)))


## Look up generated rows from the authored roster, including any row the generator omitted.
func _by_key(rows: Array, key: String = "id") -> Dictionary:
	var out: Dictionary = {}
	for row: Dictionary in rows:
		out[row[key]] = row
	return out


## Convert a tour stop if its data exists, so a missing stop reaches the same failure report.
func _tour_spot(row: Dictionary) -> Vector2:
	var at: Array = row.get("at", [])
	return Tour.spot(at) if at.size() == 2 else Vector2.INF


## Read the story roster and fixed activity stops from the same definitions the game uses.
func _story_pins(graph: LaneGraph, map: Node3D, origin: Array, places: Dictionary) -> void:
	for id: String in TOUR_STOPS:
		var tour := Tour.load_data(id)
		_pin(id + " pickup", _tour_spot(tour.get("pickup", {})))
		var stops := _by_key(tour.get("stops", []))
		for stop_id: String in TOUR_STOPS[id]:
			if not stops.has(stop_id):
				_pin("%s / %s" % [id, stop_id], Vector2.INF)
		for stop_id: String in stops:
			var stop: Dictionary = stops[stop_id]
			_pin(str(stop.get("name", stop_id)), _tour_spot(stop))
	_pin("Szymek / boat CAR_SPOT", BoatRace.CAR_SPOT)
	_pin("Parking pod Narodowym gate", DriftEvent.gate_point(origin))
	_kerb("Darek / night meet start", StreetMeet.find_start(graph, origin))
	var meets := _by_key(StreetMeet.find_meets(graph, map, origin))
	for row: Dictionary in StreetMeet.MEETS:
		var label := String(row["id"])
		var meet: Dictionary = meets.get(label, {})
		_kerb(label + " access road", meet.get("door", {}))
		if label == "narodowy":
			_pin("Chapter 4 / meet2 race finish", _xz(meet.get("at", Vector3.INF)))
			_pin("meet2 start / exit", _xz(meet.get("gap", Vector3.INF)), false, true)
		else:
			_pin(label + " ring gap", _xz(meet.get("gap", Vector3.INF)))
	var strip := StreetMeet.find_strip(graph, map, origin)
	var strip_ok := bool(strip.get("ok", false))
	_pin("Zieleniecka drag watch", _xz(strip.get("watch", Vector3.INF)) if strip_ok else Vector2.INF)
	_pin("Zieleniecka drag line", strip.get("start", Vector2.INF) if strip_ok else Vector2.INF)
	_pin("Kuba / Deska gate", TrendJob.DESKI_GATE)
	_pin("Zuzia / coffee dock", CoffeeRun.DOCK)
	for i in CoffeeRun.STOPS.size():
		_pin(String(CoffeeRun.STOPS[i]["name"]), CoffeeRun.stop_at(i, places))
	for pair: Array in [["Mati / rave start", Rave.HOME_LL], ["Mati / Smoła start", Rave.SMOLA_START_LL]]:
		var ll: Array = pair[1]
		_kerb(pair[0], Rave.kerb_near(graph, Notebook.project(origin, ll[0], ll[1]), 120.0))
	_kerb("Smoła door", Rave.find_club(graph, map, origin).get("door", {}))
	var raves := _by_key(Rave.find_spots(graph, map, origin))
	for row: Dictionary in Rave.SPOTS:
		_kerb("Rave door / " + str(row["id"]), raves.get(row["id"], {}).get("door", {}))
	var chargers := _by_key(EvTow.find_chargers(graph, map))
	for row: Dictionary in EvTow.CHARGERS:
		_kerb("TESŁO charger / " + str(row["id"]), chargers.get(row["id"], {}))
	var routes := _by_key(BarCrawl.find_routes(graph, map, origin))
	for row: Dictionary in BarCrawl.ROUTES:
		var stops := _by_key(routes.get(row["id"], {}).get("stops", []), "name")
		for stop: Dictionary in row["stops"]:
			_kerb("Bar crawl / " + str(stop["name"]), stops.get(stop["name"], {}).get("at", {}))
	var shisha := Shisha.find_kerbs(graph, origin)
	for id: String in ["home", "court", "door"]:
		_kerb("Shisha / " + id, shisha.get(id, {}))
	_pin("Mirek's garage", Garage.SPOT)
	_pin("Tapczan", Tapczan.door())


## Audit the baked rescue anchors and the actual job rings (the latter are generated from doors).
func _poi_pins(graph: LaneGraph, map: Node3D, data: Dictionary, places: Dictionary) -> void:
	var pois: Array = data["pois"].duplicate()
	pois.append_array(Zaglebie.extra_pois(data["origin"]))
	for p: Dictionary in pois:
		var kind := String(p["k"])
		var name := String(p.get("name", ""))
		var at := Vector2(p["x"], p["z"])
		match kind:
			"hospital":
				_pin("%s / %s" % [kind, name], Tour.spot(p["door"]))
			"square", "park", "beach", "shore":
				_pin("%s / %s" % [kind, name], at, true)
			"kebab":
				_pin("%s anchor / %s" % [kind, name if not name.is_empty() else "%.1f,%.1f" % [at.x, at.y]], at)
	var jobs := Jobs.new()
	jobs.graph = graph
	jobs.map = map
	jobs.hud = Fakes.Hud.new()
	var jobs_car := Car.new()
	jobs.car = jobs_car
	map.add_child(jobs.hud)
	map.add_child(jobs)
	jobs.map_data = data
	jobs.rescue_busy = func() -> bool: return false
	jobs.setup(map)
	for place: Dictionary in jobs.offer_places():
		var label := str(place["name"][0])
		var at: Vector2 = place["at"]
		if label == "Kebab · Kebab 24h":
			label += " at %.1f,%.1f" % [at.x, at.y]
		_pin(str(place["group"]) + " ring / " + label, at)
	_city_job_pins(jobs, data, places)
	jobs.free()
	jobs_car.free()


## The openings and trend targets use footway doors before the jobs choose a car kerb.
func _city_job_pins(jobs: Jobs, data: Dictionary, places: Dictionary) -> void:
	var crowds := Crowds.new()
	var origin: Array = data["origin"]
	for id: String in CityLife.SLOTS:
		if places.has(id):
			crowds._add_site({"id": id, "at": places[id], "kind": "trend", "max": Crowds.TRENDS[id]})
	for id: String in [Crowds.KEMAL_ID, Crowds.PISTACJA_ID]:
		var ll: Array = Storefronts.HYPE[id] if id == Crowds.KEMAL_ID else Storefronts.TRENDY[id]
		crowds._add_site({"id": id, "at": Notebook.project(origin, ll[0], ll[1]), "kind": "trend", "max": 1})
	crowds._scan_paths(data, [], [])
	for site: Dictionary in crowds.sites:
		crowds._place_site(site)
	var sites := _by_key(crowds.sites)
	for id: String in CityLife.SLOTS + [Crowds.PISTACJA_ID]:
		_pin("Trend job / " + id, sites.get(id, {}).get("door", Vector2.INF))
	var tajny := Tajny.new()
	tajny.jobs = jobs
	tajny.crowds = crowds
	tajny.graph = jobs.graph
	for pit: Array in [["Chapter 1 / Kemal and race finish", tajny._kerb_at(Tajny.SITE)],
			["Chapter 1 / Palm", tajny._find_palm_kerb()]]:
		var kerb: Dictionary = pit[1]
		_pin(pit[0], _xz(kerb["ring"]) if kerb.has("ring") else Vector2.INF)
	tajny.free()
	crowds.free()
