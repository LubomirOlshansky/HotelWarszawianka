extends SceneTree
## The story's driving goals (Tajny klient's three legs, the kino and dekalog tours' stops, Vipkac's two questlines) stand where
## the player can arrive (2026-12-03, the goal ring):
##   - the goal is at most LANE_M from a drivable lane (the kerb ring of Kemal's and of the Palm,
##     the ring the beacon draws), so the ring and the arrival zone are on the road, not in a building;
##   - it passes the game's in_play test (lane_graph.gd `in_play`: TARGET_PAD m inside the outline);
##   - the lane graph has a route to it from the leg's start (`distances_to`, portals off like the
##     player's own routes).
## One line per failing goal; KNOWN lists goals that fail today with the reason (check_story_pins.gd
## keeps the wider route audit).
##   godot --headless --path game --script res://tools/check_story_goals.gd -- --nosave

const Car := preload("res://scripts/car.gd")
const Crowds := preload("res://scripts/crowds.gd")
const Fakes := preload("res://tools/fakes.gd")
const Jobs := preload("res://scripts/jobs.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Tour := preload("res://scripts/tour.gd")
const TrendJob := preload("res://scripts/trend_job.gd")
const Vipkac := preload("res://scripts/vipkac.gd")

## A goal this far from a drivable lane or less (m) is on the road.
const LANE_M := 3.0
## A route is looked for from the leg's start snapped within this reach (m).
const START_SNAP := 60.0
## Goals that fail today, "label": why. Fill only with a reason; a new failure is a real one.
## The dekalog tour's three stops sit on the real film places, 28-45 m from the nearest connected lane,
## and the tour arrives within StopAssist.RING (13 m) of the point, so the car cannot arrive there today.
## Moving a stop is game-designer's call (the data's words and shots); filed in the change note.
const KNOWN := {
	"Padel / Klub DESKA gate": "the new gate at (1628, 1328) needs the Zaruskiego service road in the lane graph (map lane)",
	"dekalog tour / Uniwersytet": "45 m from the nearest connected lane (Traugutta)",
	"dekalog tour / Postój przy Europejskim": "28 m from the nearest connected lane (Karowa)",
	"dekalog tour / Krakowskie Przedmieście 27": "31 m from the nearest connected lane (Kozia)",
}

## The new player's first delivery ends here (jobs.gd FIRST_DOOR_NAME), and the road from it to Kemal's stop is at most this (m).
const PAWILON := Vector2(-1203.0, -93.0)
const SHOP_ROAD_M := 1450.0

var _goals: Array[Dictionary] = []
var _broken := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary or not data.has("graph"):
		print("check_story_goals: FAIL (no lane graph in map/centrum.json)")
		quit(1)
		return
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var graph := LaneGraph.new(data["graph"], map)
	var origin: Array = data["origin"]
	var spawn := Vector2(data["spawn"]["x"], data["spawn"]["z"])
	_tajny(graph, map, data, origin, spawn)
	_tours(spawn)
	_vipkac(spawn)
	# Kuba's padel at Klub DESKA (trend_job.gd): the gate by Zaruskiego 8, across two roads from the lanes.
	_goal("Padel / Klub DESKA gate", TrendJob.DESKI_GATE, spawn, TrendJob.DESKI_GATE, 0.0, true)
	var failures := _broken
	var known := 0
	for g: Dictionary in _goals:
		var label: String = g["name"]
		_island_note(graph, g)
		if g["info"]:
			_lane_info(graph, g)
		var problem := _problem(graph, g)
		if problem.is_empty():
			continue
		if KNOWN.has(label):
			known += 1
			print("KNOWN | %s | %s | %s" % [label, problem, KNOWN[label]])
			continue
		failures += 1
		print("FAIL | %s at %.1f,%.1f | %s" % [label, g["at"].x, g["at"].y, problem])
	print("check_story_goals: %s (%d goals, %d known, %d failures)" % [
			"OK" if failures == 0 else "FAIL", _goals.size(), known, failures])
	quit(int(failures != 0))


## Prints an ISLAND line for a goal whose anchor stands off every lane (an island, median or roundabout
## centre): the kerb point the ring shows and the island area that counts. Not a failure by itself.
func _island_note(graph: LaneGraph, g: Dictionary) -> void:
	var anchor: Vector2 = g["anchor"]
	if not anchor.is_finite() or not graph.snap(anchor, LANE_M, Vector2.ZERO, true).is_empty():
		return
	var at: Vector2 = g["at"]
	print("ISLAND | %s | kerb point %.1f,%.1f (%.1f m from the anchor) counts; island area within %.0f m of %.1f,%.1f counts" % [
			g["name"], at.x, at.y, at.distance_to(anchor), g["area_r"], anchor.x, anchor.y])


## An INFO line for a goal under watch: the lanes round it by street name with the first reach that finds
## each (the roads between the goal and the lane that must be crossed), and the route from the start.
func _lane_info(graph: LaneGraph, g: Dictionary) -> void:
	var at: Vector2 = g["at"]
	var seen := {}
	for reach in range(5, 125, 5):
		var hit := graph.snap(at, float(reach), Vector2.ZERO, false)
		if not hit.is_empty() and not seen.has(graph.e_name[hit[0]]):
			seen[graph.e_name[hit[0]]] = reach
	var scc := graph.snap(at, 200.0, Vector2.ZERO, true)
	var ground := graph.snap(at, 120.0, Vector2.ZERO, true, true)
	seen["ground-level lane within 120 m"] = "none" if ground.is_empty() else graph.e_name[ground[0]]
	var route := "no SCC lane within 200 m"
	if not scc.is_empty():
		var start := graph.snap(g["from"], START_SNAP, Vector2.ZERO, true)
		var dist := graph.distances_to(graph.e_a[int(scc[0])], INF, false)
		route = "route from the start %s (nearest connected lane: %s)" % [
				"exists" if not start.is_empty() and dist[graph.e_b[int(start[0])]] != INF else "MISSING", graph.e_name[scc[0]]]
	print("INFO | %s | lanes within 120 m, street: first reach m %s | %s" % [g["name"], seen, route])


## What is wrong with a goal, "" when nothing: off the lanes, out of play, or no route from `from`.
func _problem(graph: LaneGraph, g: Dictionary) -> String:
	var at: Vector2 = g["at"]
	if not at.is_finite():
		return "no goal (the generator found no kerb)"
	var near := graph.snap(at, LANE_M, Vector2.ZERO, true)
	if near.is_empty():
		var far := graph.snap(at, 200.0, Vector2.ZERO, true)
		if far.is_empty():
			return "more than %.0f m from a lane (none within 200 m)" % LANE_M
		var q := graph.point_at(far[0], far[2], graph.lane_offset(far[0], far[1]))
		return "more than %.0f m from a lane (nearest %s, about %.1f m)" % [LANE_M, graph.e_name[far[0]], q.distance_to(at)]
	if not graph.in_play(at):
		return "outside in_play (nearer the map's edge than %.0f m)" % LaneGraph.TARGET_PAD
	var start := graph.snap(g["from"], START_SNAP, Vector2.ZERO, true)
	if start.is_empty():
		return "the leg's start has no lane within %.0f m" % START_SNAP
	var dist := graph.distances_to(graph.e_a[int(near[0])], INF, false)
	if dist[graph.e_b[int(start[0])]] == INF:
		return "no route from the leg's start"
	return ""


## `anchor` and `area_r`: the landmark the goal belongs to and the area round it that also counts as
## arriving (an island between carriageways: tajny_klient.gd PALM, PALM_AREA_R).
func _goal(label: String, at: Vector2, from: Vector2, anchor := Vector2.INF, area_r := 0.0, info := false) -> void:
	_goals.append({"name": label, "at": at, "from": from, "anchor": anchor, "area_r": area_r, "info": info})


func _xz(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## Tajny klient: Kemal's kerb ring (leg 1 from the spawn), the Palm's kerb ring (leg 2 from Kemal's) and
## the race back to Kemal's (leg 3 from the Palm, its finish circle's middle, `race_finish`), the rings
## tajny_klient.gd sets its beacon on.
func _tajny(graph: LaneGraph, map: Node3D, data: Dictionary, origin: Array, spawn: Vector2) -> void:
	var jobs := Jobs.new()
	jobs.graph = graph
	jobs.map = map
	jobs.hud = Fakes.Hud.new()
	var car := Car.new()
	jobs.car = car
	map.add_child(jobs.hud)
	map.add_child(jobs)
	jobs.map_data = data
	jobs.rescue_busy = func() -> bool: return false
	jobs.setup(map)
	var crowds := Crowds.new()
	var ll: Array = Storefronts.HYPE[Crowds.KEMAL_ID]
	crowds._add_site({"id": Crowds.KEMAL_ID, "at": Notebook.project(origin, ll[0], ll[1]), "kind": "trend", "max": 1})
	crowds._scan_paths(data, [], [])
	for site: Dictionary in crowds.sites:
		crowds._place_site(site)
	var tajny := Tajny.new()
	tajny.jobs = jobs
	tajny.crowds = crowds
	tajny.graph = graph
	var shop := tajny._kerb_at(Tajny.SITE)
	var palm := tajny._find_palm_kerb()
	var shop_at := _xz(shop["ring"]) if shop.has("ring") else Vector2.INF
	var palm_at := _xz(palm["ring"]) if palm.has("ring") else Vector2.INF
	_goal("Tajny klient leg 1 / Kemal's kerb", shop_at, spawn)
	_goal("Tajny klient leg 2 / the Palm's kerb", palm_at, shop_at if shop_at.is_finite() else spawn, Tajny.PALM, Tajny.PALM_AREA_R)
	# The race back's finish circle: across both carriageways of Aleje Jerozolimskie (`race_finish`).
	if shop.has("ring"):
		_both_sides(graph, shop, palm_at)
	var race_at := Tajny.race_finish(graph, shop_at, int(shop["edge"]), float(shop["s"])) if shop.has("ring") else Vector2.INF
	_goal("Tajny klient leg 3 / race back to Kemal's", race_at, palm_at if palm_at.is_finite() else spawn)
	tajny.free()
	crowds.free()
	jobs.free()
	car.free()


## Kemal's stop from both sides of Aleje Jerozolimskie (24 Dec: his door is on the far side for a new
## player, and going round to it cost 600 m on the first drive): from the Pawilon the stop is the
## near carriageway and well under the old 1.9 km; a car level with the shop in any lane of either
## carriageway has arrived, and one 40 m before it has not; the
## car the counter leaves at his kerb faces the shorter way to the Palm.
func _both_sides(graph: LaneGraph, shop: Dictionary, palm_at: Vector2) -> void:
	var ring := _xz(shop["ring"])
	var e := int(shop["edge"])
	var s := float(shop["s"])
	var across := Tajny.far_side(graph, ring, e, s)
	if across.is_empty():
		_rule(false, "Kemal's street has no other carriageway any more")
		return
	var lanes: Array = [[e, s], across]
	var stops := Tajny.shop_stops(graph, ring, e, s, PAWILON, Vector2.ZERO)
	var from_home := stops[0]
	var home := graph.snap(PAWILON, START_SNAP, Vector2.ZERO, true)
	var metres := Tajny.road_to(graph, home, across[0], across[1])
	_goal("Tajny klient leg 1 / Kemal's from across the street", from_home, PAWILON)
	_rule(from_home.distance_to(graph.point_at(across[0], across[1], 0.0)) < from_home.distance_to(ring) and metres < SHOP_ROAD_M,
			"from the Pawilon the stop is across the street and %.0f m away (limit %.0f; his own kerb %.0f)" % [
			metres, SHOP_ROAD_M, Tajny.road_to(graph, home, e, s)])
	var own := Tajny.shop_stops(graph, ring, e, s, graph.point_at(e, s - 30.0, 0.0), graph.direction(e, s))[0]
	_rule(own == ring, "a car already on Kemal's side is sent to his kerb")
	for side: Array in lanes:
		for lane in graph.e_lanes[side[0]]:
			var gap := func(back: float) -> float:
				var p := graph.point_at(side[0], side[1] - back, graph.lane_offset(side[0], lane))
				return minf(p.distance_to(stops[0]), p.distance_to(stops[1]))
			_rule(gap.call(0.0) <= Tajny.SHOP_R and gap.call(40.0) > Tajny.SHOP_R, "edge %d lane %d: level with the shop %.1f m from a stop, 40 m before %.1f m (circle %.0f)" % [
					side[0], lane, gap.call(0.0), gap.call(40.0), Tajny.SHOP_R])
	var pose := Tajny.kerb_pose(graph, e, s)
	var nose := -pose.basis.z
	var palm := graph.snap(palm_at, LANE_M, Vector2.ZERO, true)
	if palm.is_empty():
		return
	var start := graph.snap(_xz(pose.origin), 3.0, Vector2(nose.x, nose.z), true)
	_rule(not start.is_empty() and int(start[0]) == e, "the car after the counter stands in a lane of Kemal's side, facing its way")
	if not start.is_empty():
		var kerb_m := Tajny.road_to(graph, start, palm[0], palm[2])
		var far_m := Tajny.road_to(graph, [across[0], 0, across[1]], palm[0], palm[2])
		_rule(kerb_m < far_m, "to the Palm %.0f m from Kemal's kerb, %.0f m from across" % [kerb_m, far_m])


func _rule(ok: bool, what: String) -> void:
	print("%s | %s" % ["ok" if ok else "FAIL", what])
	if not ok:
		_broken += 1


## The kino and dekalog tours' pickups and stops (data/kino_tour.json, dekalog_tour.json), from the spawn.
func _tours(spawn: Vector2) -> void:
	for id: String in ["kino", "dekalog"]:
		var tour := Tour.load_data(id)
		var pick: Array = tour.get("pickup", {}).get("at", [])
		if pick.size() == 2:
			_goal("%s tour / pickup" % id, Tour.spot(pick), spawn)
		for stop: Dictionary in tour.get("stops", []):
			var at: Array = stop.get("at", [])
			if at.size() == 2:
				_goal("%s tour / %s" % [id, str(stop.get("name", stop.get("id", "?")))], Tour.spot(at), spawn)


## Vipkac's two questlines (vipkac.gd): the shopper's door, the Bristol, the door again and the Szeraton,
## each leg from the one before; Fabian, each queue sitter from him, and the door from each sitter.
func _vipkac(spawn: Vector2) -> void:
	_goal("Vipkac shop / the door (pickup)", Vipkac.DOOR, spawn)
	_goal("Vipkac shop / Hotel Bristol", Vipkac.BRISTOL, Vipkac.DOOR)
	_goal("Vipkac shop / back to the door (swap)", Vipkac.DOOR, Vipkac.BRISTOL)
	_goal("Vipkac shop / Hotel Szeraton", Vipkac.SZERATON, Vipkac.DOOR)
	_goal("Vipkac drop / Fabian", Vipkac.FABIAN_AT, spawn)
	for st: Dictionary in Vipkac.SITTERS:
		_goal("Vipkac drop / %s" % st["name"], st["at"], Vipkac.FABIAN_AT)
		_goal("Vipkac drop / the queue from %s" % st["name"], Vipkac.DOOR, st["at"])
