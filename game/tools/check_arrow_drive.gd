extends SceneTree
## The arrow-follower baseline (2026-12-03): how a player who follows only the HUD's target arrow
## does on the story's first legs. Players say they hit walls and get stuck doing that: the arrow
## (hud.gd `set_target`, `edge_pointer`) points straight at the goal, while the road route exists
## only as the minimap's line (target_route.gd, route_line.gd over LaneGraph.distances_to). This
## measures that, as the baseline for the road arrow that comes next.
##
## The legs: the Tajny klient opening's drives (tajny_klient.gd), their goals found by its own code
## (`_kerb_at` the kerb before KEBAB U KEMALA's door, `_find_palm_kerb` the meeting's kerb by the
## Palm, over crowds.gd's door on the footway and jobs.gd's `_kerb`, as check_story_pins.gd does):
##   1. the map's spawn (where the call finds a fresh save's car) to KEBAB U KEMALA,
##   2. Kemal's kerb to the Palm's kerb (the kebab, warm),
##   3. the Palm's kerb back to Kemal's (the race home);
## and first, `onz_kemal` (F 2026-12-03, where F got stuck): from Rondo ONZ (the Rondo 1 corner,
## ONZ_LL, snapped to the nearest lane; the run prints the streets round it) to Kemal's kerb. Its
## shortcut driver cuts across the Centralna area (CENTRALNA, the box another thread owns: this
## only records what happens there) instead of looking for a plaza.
## Then the edge cases' legs (docs: drivable-city-2 guidance-edge-cases.md, F 2026-12-03):
## - `deska` (cases 1 and 6): the Palm's kerb to WTS DESKA's gate (trend_job.gd DESKI_GATE, the
##   drive at Zaruskiego 8, on the spit south of Most Łazienkowski);
## - `tunnel` (case 6): through Tunel Wisłostrady, from TUNNEL_IN m before its first end to
##   TUNNEL_IN m past its far one (the way traffic may drive it);
## - `kemal_north` (case 2): to Kemal's kerb (on the south carriageway of Aleje Jerozolimskie) from
##   Aleje Jerozolimskie's westbound carriageway NORTH_EAST m east of it, the north side.
## A leg is reached within Tajny.ARRIVE_R m of its goal (the stop itself is not driven: the driver
## never brakes).
##
## The car: the real one (car.gd, Cruise, no traffic), full gas, steered by the stick (`target_dir`,
## the point-to-steer input); car.gd's own `_unstick` (after Car.UNSTICK_TIME s pinned) is the only
## help. Where the arrow points comes from the same place the HUD's arrow and the minimap's route
## read it: the marker registry's target (MapMarkers `target`, written as main.gd `_put_target`
## writes it), so the straight arrow is the bearing from the car to that point. --arrow=road steers
## at target_route.gd's `guide_point()` instead (the road arrow); until that exists the run says so
## and skips.
##
## The drivers (--driver=follower|shortcut|stubborn; all three by default, F 2026-12-03: a player
## who leaves the guidance must not make it glitch):
## - follower: the stick toward the arrow, all the way;
## - shortcut: takes another turn than the arrow's at SHORTCUTS junctions (the out-lane nearest
##   straight on among those the arrow does not point down, held SHORTCUT_M m), and once a leg
##   cuts across a plaza (the map's `plaza` areas) whose middle is within PLAZA_NEAR m and not
##   behind the arrow; the arrow the rest of the time;
## - stubborn: ignores the arrow for STUBBORN_S s, driving on along the road (straight on at
##   every junction), then follows it.
##
## Per leg and driver: arrived or not, the seconds, the metres driven, the wall contacts
## (contact_log.gd's episodes against anything fixed; fences stay hard, as the game's default), the
## unsticks, the tow offers (car.gd `stalled` past Car.STALL_TIME, where stuck_offer.gd offers the
## tow), the longest stall (under STALL m/s) and where it was, the arrow's flips (its direction
## turning over FLIP_DEG within FLIP_S s, sampled each frame from the point the driver reads, not
## while the HUD hides it within ARROW_HIDE m) and the route's replans (target_route.gd's `replans`
## when it has one, else n/a; the route is ticked as the game ticks it). Then a verdict line: PASS
## when it arrived with at most PASS_FLIPS flips and no stall over PASS_STALL s, else WARN. A leg
## stops at CAP s (--cap=S).
##
## Missed turns (F 2026-12-03: at some interchanges the slip road is hard to find): every TURN_EVERY s
## the road route's first turn ahead (the minimap's line from target_route.gd, a bend over TURN_DEG
## between the TURN_SPAN m before and after it, within TURN_AHEAD m) is watched; when the car has
## come within TURN_NEAR m of it and leaves it TURN_LEAVE m behind not along the route's way out
## (TURN_TAKEN cosine), that is a missed turn, and a re-plan when the route walked from the car no
## longer passes it. The run's line counts them; at the end a table per junction (x,z, the streets
## in and out, how many runs missed it, by driver) and the top TURNS_TOP, a follower's miss first
## (the important signal: the arrow gave no hint of the turn).
##
## It is a measurement: it prints `check_arrow_drive: OK` whenever it ran and fails only when it cannot run (no map, no kerb). The city round the car is built (or loaded
## with --prebuilt) as it goes, a sector's neighbours before the car gets there.
##
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_arrow_drive.gd -- --nosave [--arrow=straight|road] [--driver=follower|shortcut|stubborn] [--leg=N] [--cap=S] [--prebuilt] [--verbose]

const LaneGraph := preload("res://scripts/lane_graph.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const Car := preload("res://scripts/car.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Solidity := preload("res://scripts/solidity.gd")
const IndexPack := preload("res://scripts/index_pack.gd")
const ContactLog := preload("res://scripts/contact_log.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const Crowds := preload("res://scripts/crowds.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Fakes := preload("res://tools/fakes.gd")
const TrendJob := preload("res://scripts/trend_job.gd")

const DRIVERS: Array[String] = ["follower", "shortcut", "stubborn"]
## A leg's time cap (s; --cap=S).
const CAP := 240.0
## Slower than this (m/s) is a stall; the first STALL_GRACE s of a leg (the start) never are.
const STALL := 2.0
const STALL_GRACE := 2.0
## In the water this long (s): the game tows the car out (main.gd `_tow_out_of_water`), the leg ends.
const WATER_TOW := 2.0
## The sectors this far (m) round the legs' ends are built before the kerbs are looked for (the
## kerb wants the roofs: jobs.gd `_kerb` keeps off a roof).
const END_REACH := 300.0
## A flip: the arrow's direction turned over FLIP_DEG within FLIP_S s. Nearer the goal than
## ARROW_HIDE m the HUD shows no arrow (main.gd `_show_target`: `ma > 12`).
const FLIP_DEG := 90.0
const FLIP_S := 2.0
const ARROW_HIDE := 12.0
## The verdict: PASS when arrived, at most PASS_FLIPS flips and no stall over PASS_STALL s.
const PASS_FLIPS := 2
const PASS_STALL := 3.0
## The road follower's look ahead along the lane (m) and its reach to snap the car to a lane (m).
const LOOK := 9.0
const SNAP := 12.0
## shortcut: the junctions it turns off at, how near the junction it decides (m), the metres it
## holds the other turn, the least time between two (s), the plaza's reach (m), how near its middle
## counts as across (m), the longest it tries (s) and the smallest plaza (m²).
const SHORTCUTS := 3
const DECIDE_M := 20.0
const SHORTCUT_M := 45.0
const SHORTCUT_GAP := 6.0
const PLAZA_NEAR := 70.0
const PLAZA_IN := 6.0
const PLAZA_S := 15.0
const PLAZA_MIN := 300.0
## onz_kemal: its start (lat, lon) and how far a lane may be from it (m); the Centralna area's
## middle (the box x -1570..-1250, z 455..700) its shortcut driver cuts across, and the longest
## it tries (s).
const ONZ_LL := Vector2(52.2330, 20.9985)
const ONZ_SNAP := 40.0
const CENTRALNA := Vector2(-1410.0, 577.5)
const CUT_S := 60.0
## tunnel: the street's name and the metres before and after it; kemal_north: the street and how
## far east of the kerb it starts (m; east of the Centralna box, x -1250).
const TUNNEL := "Tunel Wisłostrady"
const TUNNEL_IN := 80.0
const NORTH_STREET := "Aleje Jerozolimskie"
const NORTH_EAST := 450.0
## Missed turns: see the header.
const TURN_EVERY := 0.5
const TURN_DEG := 25.0
const TURN_SPAN := 8.0
const TURN_AHEAD := 60.0
const TURN_NEAR := 18.0
const TURN_LEAVE := 25.0
const TURN_TAKEN := 0.6
const TURN_ON_ROUTE := 10.0
const TURN_GIVE_UP := 120.0
const TURNS_TOP := 10
## stubborn: the seconds it ignores the arrow.
const STUBBORN_S := 20.0

var prebuilt := false
var verbose := false
## "straight" (the HUD's arrow today) or "road" (target_route.gd `guide_point()`).
var arrow := "straight"
## The drivers to run (--driver=NAME: that one).
var drivers: Array[String] = DRIVERS.duplicate()
## --leg=X: only that leg (its index from 0, or the start of its name: onz_kemal, 1, 2, 3, deska,
## tunnel, kemal_north; all by default).
var only_leg := ""
var cap := CAP
var map: Node3D
var graph: LaneGraph
var hud: Node
var route: Node
var soft: SoftThings
var clog: ContactLog
var car: CharacterBody3D
## The legs: {"name", "from": Vector3, "yaw", "goal": Vector2}; the runs: [driver, leg] pairs.
var legs: Array[Dictionary] = []
var runs: Array = []
var results: Array[Dictionary] = []
## The plazas' middles (the shortcut's open areas).
var plazas := PackedVector2Array()
var _have := {}
var _loaded := {}
var _r := -1
var _driver := ""
var _leg: Dictionary
var _t := 0.0
var _metres := 0.0
var _last := Vector3.ZERO
var _stall := 0.0
var _worst := 0.0
var _worst_at := Vector3.ZERO
var _tow_offers := 0
var _offered := false
var _wet := 0.0
## The arrow's samples ([t, direction]) over the last FLIP_S s, and the flips.
var _arrow_hist: Array = []
var _flips := 0
## shortcut's state: the turns taken, the edge held now (-1 none) and the metres at its start, the
## junctions decided, the time of the last, the plaza (INF none, done once crossed or given up) and
## its clock.
var _turns := 0
var _hold_e := -1
var _hold_m0 := 0.0
var _decided := {}
var _last_turn := -INF
var _plaza := Vector2.INF
var _plaza_done := false
var _plaza_t := 0.0
## What the cut across the plaza (or the Centralna area) came to, for the run's line.
var _cut_note := ""
## The route's turn watched now ({} none: "at", "out", "names", "near") and its clock; the run's
## missed turns and re-plans; every miss by junction (key "x,z" on a 10 m grid: {"at", "names",
## "by": {driver: n}, "legs": {name: true}}).
var _turn := {}
var _turn_t := 0.0
var _missed := 0
var _replanned := 0
var misses := {}
## The contact log's first line of this run.
var _ep0 := 0
var _frames := 0
var _over := false
var _errors := 0


func _initialize() -> void:
	Fakes.require_fixed_fps(self, "check_arrow_drive")
	Solidity.barrier_look_from(OS.get_cmdline_user_args())
	for a in OS.get_cmdline_user_args():
		if a == "--prebuilt":
			prebuilt = true
		elif a == "--verbose":
			verbose = true
		elif a.begins_with("--arrow="):
			arrow = a.trim_prefix("--arrow=")
		elif a.begins_with("--driver="):
			drivers = [a.trim_prefix("--driver=")]
		elif a.begins_with("--leg="):
			only_leg = a.trim_prefix("--leg=")
		elif a.begins_with("--cap="):
			cap = float(a.trim_prefix("--cap="))
	if not arrow in ["straight", "road"]:
		_stop("--arrow= is straight or road, not %s" % arrow)
		return
	if not DRIVERS.has(drivers[0]):
		_stop("--driver= is %s, not %s" % ["|".join(DRIVERS), drivers[0]])
		return
	var t0 := Time.get_ticks_msec()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary or not FileAccess.file_exists(SectorStreamer.INDEX_JSON):
		_stop("no map/centrum.json or map/index.json (tools/setup_map.sh)")
		return
	CityBarriers.soft_off = false
	soft = SoftThings.new()
	soft.no_soft = true  # the game's default: fences and hedges hard (Settings → Łamliwe płoty off)
	root.add_child(soft)
	if prebuilt:
		map = (load(SectorStreamer.INDEX_SCENE) as PackedScene).instantiate()
		root.add_child(map)
		SectorStreamer.ready_prebuilt(map)
	else:
		map = MapBuilder.new()
		root.add_child(map)
		map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(SectorStreamer.INDEX_JSON)), ShaderMaterial.new(), ShaderMaterial.new())
	map.data = map.index_data
	graph = LaneGraph.new(map.data["graph"], map)
	soft.graph = graph
	soft.ground_at = map.terrain_height
	for k: Array in map.index_data["sectors"]["keys"]:
		_have[Vector2i(int(k[0]), int(k[1]))] = true
	# The arrow's source: the HUD's marker registry (and its route, for --arrow=road).
	hud = Fakes.Hud.new()
	root.add_child(hud)
	route = TargetRoute.new(hud, graph)
	if arrow == "road" and not route.has_method("guide_point"):
		print("check_arrow_drive: road arrow not built yet (target_route.gd has no guide_point()): skipped")
		print("check_arrow_drive: OK (nothing driven)")
		_over = true
		_free_route()
		quit(0)
		return
	_find_plazas(data)
	# The legs' ends first: the spawn, Kemal's shop, the Palm, with the city round them.
	var spawn: Dictionary = data["spawn"]
	var origin: Array = data["origin"]
	var ll: Array = Storefronts.HYPE[Crowds.KEMAL_ID]
	var shop: Vector2 = Notebook.project(origin, ll[0], ll[1])
	var start := Vector2(float(spawn["x"]), float(spawn["z"]))
	for p: Vector2 in [start, shop, Tajny.PALM]:
		_load_round(p, END_REACH)
	if not prebuilt:
		map.measure_sectors()
	IndexPack.pack(map.index_data)
	var kerbs := _story_kerbs(data, shop)
	if kerbs.is_empty():
		return
	var kemal: Dictionary = kerbs[0]
	var palm: Dictionary = kerbs[1]
	var kr: Vector3 = kemal["ring"]
	var pr: Vector3 = palm["ring"]
	var onz := _onz_start(origin)
	if onz.is_empty():
		return
	legs.append({"name": "onz_kemal", "from": onz["at"], "yaw": float(onz["yaw"]), "goal": Vector2(kr.x, kr.z), "cut": CENTRALNA})
	legs.append({"name": "1 spawn → KEBAB U KEMALA", "from": Vector3(start.x, map.ground_height(start.x, start.y), start.y),
			"yaw": float(spawn["yaw"]), "goal": Vector2(kr.x, kr.z)})
	legs.append({"name": "2 Kemal → the Palm", "from": kr, "yaw": _yaw(kemal["heading"]), "goal": Vector2(pr.x, pr.z)})
	legs.append({"name": "3 the Palm → Kemal (race)", "from": pr, "yaw": _yaw(palm["heading"]), "goal": Vector2(kr.x, kr.z)})
	legs.append({"name": "deska", "from": pr, "yaw": _yaw(palm["heading"]), "goal": TrendJob.DESKI_GATE})
	var tun := _tunnel_leg()
	if not tun.is_empty():
		legs.append(tun)
	var north := _north_start(kemal)
	if not north.is_empty():
		legs.append({"name": "kemal_north", "from": north["at"], "yaw": float(north["yaw"]), "goal": Vector2(kr.x, kr.z)})
	for d: String in drivers:
		for i in legs.size():
			if only_leg == "" or only_leg == str(i) or (legs[i]["name"] as String).begins_with(only_leg):
				runs.append([d, legs[i]])
	if runs.is_empty():
		_stop("--leg=%s: no such leg (an index from 0, or a name's start: onz_kemal, 1, 2, 3, deska, tunnel, kemal_north)" % only_leg)
		return
	clog = ContactLog.new()
	clog.street_at = _street_at
	clog.echo = verbose
	soft.contacts = clog
	print("check_arrow_drive: %d runs (%s × %d legs), %s arrow, %s city, %d sectors in %d ms; Kemal's door %.0f,%.0f, kerb %.0f,%.0f; the Palm's kerb %.0f,%.0f; %d plazas" % [
			runs.size(), ", ".join(drivers), 1 if only_leg != "" else legs.size(), arrow, "prebuilt" if prebuilt else "runtime",
			_loaded.size(), Time.get_ticks_msec() - t0, kemal["door"].x, kemal["door"].y, kr.x, kr.z, pr.x, pr.z, plazas.size()])


## Kemal's kerb and the Palm's, by tajny_klient.gd's own code ([kemal + {"door"}, palm]; [] when
## either is missing, which stops the run).
func _story_kerbs(data: Dictionary, shop: Vector2) -> Array:
	var crowds := Crowds.new()
	crowds._add_site({"id": Crowds.KEMAL_ID, "at": shop, "kind": "trend", "max": 1})
	crowds._scan_paths(data, [], [])
	for site: Dictionary in crowds.sites:
		crowds._place_site(site)
	var jobs := Jobs.new()
	jobs.graph = graph
	jobs.map = map
	var tajny := Tajny.new()
	tajny.jobs = jobs
	tajny.crowds = crowds
	tajny.graph = graph
	var kemal := tajny._kerb_at(Tajny.SITE)
	var palm := tajny._find_palm_kerb()
	var door: Vector2 = crowds.sites[crowds.by_id[Crowds.KEMAL_ID]].get("door", Vector2.INF)
	tajny.free()
	jobs.free()
	crowds.free()
	if kemal.is_empty() or palm.is_empty():
		_stop("no kerb %s (tajny_klient.gd `_kerb_at` / `_find_palm_kerb`)" % ("by Kemal's door" if kemal.is_empty() else "by the Palm"))
		return []
	kemal["door"] = door
	return [kemal, palm]


## onz_kemal's start: ONZ_LL on the map, snapped to the nearest lane within ONZ_SNAP m, facing
## along it ({"at": Vector3, "yaw"}; {} when no lane is near, which stops the run). Prints the
## streets of the lanes within ONZ_SNAP m so the log shows the spot is Rondo ONZ.
func _onz_start(origin: Array) -> Dictionary:
	var q: Vector2 = Notebook.project(origin, ONZ_LL.x, ONZ_LL.y)
	var hit := graph.snap(q, ONZ_SNAP, Vector2.ZERO, true, true)
	if hit.is_empty():
		_stop("onz_kemal: no lane within %.0f m of %.0f,%.0f" % [ONZ_SNAP, q.x, q.y])
		return {}
	var e := int(hit[0])
	var s := float(hit[2])
	var p := graph.point_at(e, s, graph.lane_offset(e, int(hit[1])))
	var names := {}
	for f in graph.e_a.size():
		if graph.e_name[f] != "" and not names.has(graph.e_name[f]):
			var g0 := graph.e_first[f]
			for k in range(g0, g0 + graph.e_count[f] - 1):
				if Geometry2D.get_closest_point_to_segment(q, graph.pts[k], graph.pts[k + 1]).distance_to(q) < ONZ_SNAP:
					names[graph.e_name[f]] = true
					break
	print("check_arrow_drive: onz_kemal starts at %.0f,%.0f (lat %.4f, lon %.4f → %.0f,%.0f) on %s; streets within %.0f m: %s" % [
			p.x, p.y, ONZ_LL.x, ONZ_LL.y, q.x, q.y, graph.e_name[e], ONZ_SNAP, ", ".join(PackedStringArray(names.keys()))])
	return {"at": Vector3(p.x, graph.height(e, s), p.y), "yaw": _yaw(graph.direction(e, s))}


## The tunnel leg: the first of TUNNEL's lanes with a street into it and out of it (the tunnel
## is one edge a direction), from TUNNEL_IN m up the street in to TUNNEL_IN m down the street out
## ({} with a line when the map has none: the leg is left out, not a failure).
func _tunnel_leg() -> Dictionary:
	for e in graph.e_a.size():
		if graph.e_name[e] != TUNNEL or graph.node_scc[graph.e_a[e]] == 0:
			continue
		var into := -1
		for f: int in graph.node_in[graph.e_a[e]]:
			if graph.e_name[f] != TUNNEL and f != graph.e_reverse[e]:
				into = f
		var out := _straightest(e)
		if into < 0 or out < 0 or graph.e_name[out] == TUNNEL:
			continue
		var s0 := maxf(graph.e_s0[into], graph.e_s1[into] - TUNNEL_IN)
		var p0 := graph.point_at(into, s0, graph.lane_offset(into, 0))
		var goal := graph.point_at(out, minf(graph.e_s0[out] + TUNNEL_IN, graph.e_s1[out]), graph.lane_offset(out, 0))
		print("check_arrow_drive: tunnel from %.0f,%.0f on %s through %s (%.0f m) to %.0f,%.0f on %s" % [p0.x, p0.y,
				graph.e_name[into], TUNNEL, graph.e_len[e], goal.x, goal.y, graph.e_name[out]])
		return {"name": "tunnel", "from": Vector3(p0.x, graph.height(into, s0), p0.y), "yaw": _yaw(graph.direction(into, s0)), "goal": goal}
	print("check_arrow_drive: no lane of %s with a street into it and out of it: the tunnel leg is left out" % TUNNEL)
	return {}


## kemal_north's start: on NORTH_STREET's westbound carriageway (the north one), the lane point
## nearest NORTH_EAST m east of Kemal's kerb ({"at", "yaw"}; {} with a line when there is none: the
## leg is left out).
func _north_start(kemal: Dictionary) -> Dictionary:
	var kr: Vector3 = kemal["ring"]
	var q := Vector2(kr.x + NORTH_EAST, kr.z)
	var best_e := -1
	var best_s := 0.0
	var best_d := INF
	for e in graph.e_a.size():
		if graph.e_name[e] != NORTH_STREET or graph.node_scc[graph.e_a[e]] == 0:
			continue
		var s := graph.project(e, q)
		if graph.direction(e, s).x > -0.5:
			continue  # not westbound
		var d := graph.point_at(e, s).distance_to(q)
		if d < best_d:
			best_d = d
			best_e = e
			best_s = s
	if best_e < 0:
		print("check_arrow_drive: no westbound %s: kemal_north is left out" % NORTH_STREET)
		return {}
	var p := graph.point_at(best_e, best_s, graph.lane_offset(best_e, 0))
	var dir := graph.direction(best_e, best_s)
	print("check_arrow_drive: kemal_north from %.0f,%.0f on %s heading %.2f,%.2f (the kerb at %.0f,%.0f: the start %s of it)" % [
			p.x, p.y, NORTH_STREET, dir.x, dir.y, kr.x, kr.z, "north" if p.y < kr.z else "south"])
	return {"at": Vector3(p.x, graph.height(best_e, best_s), p.y), "yaw": _yaw(dir)}


## The middles of the map's plazas of PLAZA_MIN m² or more (centrum.json `areas`, kind `plaza`).
func _find_plazas(data: Dictionary) -> void:
	for a: Dictionary in data.get("areas", []):
		if str(a.get("k", "")) != "plaza":
			continue
		var flat: Array = a.get("p", [])
		var poly := PackedVector2Array()
		for i in range(0, flat.size() - 1, 2):
			poly.append(Vector2(float(flat[i]), float(flat[i + 1])))
		if poly.size() < 3:
			continue
		var area := 0.0
		var mid := Vector2.ZERO
		for i in poly.size():
			area += poly[i].cross(poly[(i + 1) % poly.size()]) * 0.5
			mid += poly[i]
		if absf(area) >= PLAZA_MIN:
			plazas.append(mid / float(poly.size()))


## The car's yaw for a heading on the map (x, z).
static func _yaw(h: Vector2) -> float:
	return atan2(-h.x, -h.y)


## Every sector within `reach` m of `p` built (or loaded) once.
func _load_round(p: Vector2, reach: float) -> void:
	var lo := MapBuilder.sector_of(p.x - reach, p.y - reach)
	var hi := MapBuilder.sector_of(p.x + reach, p.y + reach)
	for x in range(lo.x, hi.x + 1):
		for z in range(lo.y, hi.y + 1):
			_load(Vector2i(x, z))


func _load(key: Vector2i) -> void:
	if _loaded.has(key) or not _have.has(key):
		return
	var sector: Node3D = (load("res://map/sectors/%s.scn" % MapBuilder.sector_name(key)) as PackedScene).instantiate() \
			if prebuilt else map.build_sector(key)
	map.add_child(sector)
	soft.add_sector(sector)
	_loaded[key] = sector
	if verbose:
		print("   sector %d,%d %s" % [key.x, key.y, "loaded" if prebuilt else "built"])


## The contact log's street: the lane under the car, if any.
func _street_at(x: float, z: float) -> Array:
	var hit := graph.snap(Vector2(x, z), 8.0)
	if hit.is_empty():
		return ["", 0.0]
	return [graph.e_name[int(hit[0])], graph.e_speed[int(hit[0])]]


func _next() -> bool:
	if car != null:
		car.queue_free()
		car = null
	_r += 1
	if _r >= runs.size():
		return false
	_driver = runs[_r][0]
	_leg = runs[_r][1]
	var from: Vector3 = _leg["from"]
	_load_round(Vector2(from.x, from.z), MapBuilder.SECTOR)
	# As main.gd `_put_target`: the target's pin in the registry the arrow and the routes read; the
	# route starts again for the new leg.
	(hud.markers).set_target(Vector2.INF, Tajny.COLOUR)
	route.tick(0.0)
	(hud.markers).set_target(_leg["goal"], Tajny.COLOUR)
	car = Car.new()
	car.ground_height = map.drive_height
	car.water_at = map.in_water
	car.kerb_feel = map.kerb_feel
	root.add_child(car)
	car.global_position = from
	car.rotation.y = float(_leg["yaw"])
	car.reset_physics_interpolation()
	soft.car = car
	soft.reset_motion()
	clog.reset()
	clog.tag = "%s %s" % [_driver, _leg["name"]]
	_ep0 = clog.lines.size()
	_t = 0.0
	_metres = 0.0
	_last = from
	_stall = 0.0
	_worst = 0.0
	_worst_at = from
	_tow_offers = 0
	_offered = false
	_wet = 0.0
	_arrow_hist.clear()
	_flips = 0
	_turns = 0
	_hold_e = -1
	_decided.clear()
	_last_turn = -INF
	_plaza = Vector2.INF
	_plaza_done = false
	_cut_note = ""
	_turn = {}
	_turn_t = 0.0
	_missed = 0
	_replanned = 0
	return true


## Where the arrow points now (a point on the map): the registry's target, or with --arrow=road
## target_route.gd's guide point (the target when it has none). The route ticks as in the game.
func _arrow_point(dt: float) -> Vector2:
	var goal: Vector2 = (hud.markers).target()
	hud.car_at = Vector2(car.global_position.x, car.global_position.z)
	hud.heading = _fwd()
	route.tick(dt)
	if arrow != "road":
		return goal
	var g: Variant = route.call("guide_point")
	if g is Vector3:  # target_route.gd's guide_point() is a world point (Vector3.INF: none)
		g = Vector2((g as Vector3).x, (g as Vector3).z)
	return g if g is Vector2 and (g as Vector2).is_finite() else goal


## The car's heading on the map.
func _fwd() -> Vector2:
	return Vector2(-sin(car.rotation.y), -cos(car.rotation.y))


## The arrow's flips: its direction now against the samples of the last FLIP_S s.
func _watch_arrow(dir: Vector2) -> void:
	while not _arrow_hist.is_empty() and _t - float(_arrow_hist[0][0]) > FLIP_S:
		_arrow_hist.pop_front()
	for s: Array in _arrow_hist:
		if absf(rad_to_deg((s[1] as Vector2).angle_to(dir))) > FLIP_DEG:
			_flips += 1
			_arrow_hist.clear()
			if verbose:
				print("   arrow flip %d at t=%.1f %.0f,%.0f" % [_flips, _t, car.global_position.x, car.global_position.z])
			break
	_arrow_hist.append([_t, dir])


## On along the road: the lane under the car LOOK m on, and past its end the way on nearest
## straight. INF when no lane is near (then the car keeps its heading).
func _road_ahead(p: Vector2, fwd: Vector2) -> Vector2:
	var hit := graph.snap(p, SNAP, fwd)
	if hit.is_empty():
		return Vector2.INF
	var e := int(hit[0])
	var s := float(hit[2]) + LOOK
	var off := graph.lane_offset(e, int(hit[1]))
	if s <= graph.e_s1[e]:
		return graph.point_at(e, s, off)
	var g := _straightest(e)
	if g < 0:
		return graph.point_at(e, graph.e_s1[e], off)
	return graph.point_at(g, minf(graph.e_s0[g] + s - graph.e_s1[e], graph.e_s1[g]), graph.lane_offset(g, 0))


## The way on from edge e's end nearest straight on (not back the way it came); -1 none.
func _straightest(e: int, but := -1) -> int:
	var d := graph.direction(e, graph.e_s1[e])
	var best := -1
	var best_dot := -0.5
	for g: int in graph.node_out[graph.e_b[e]]:
		if g == graph.e_reverse[e] or g == but:
			continue
		var dot := graph.direction(g, graph.e_s0[g]).dot(d)
		if dot > best_dot:
			best_dot = dot
			best = g
	return best


## shortcut's own aim this frame, or INF to follow the arrow: an edge it holds, a plaza it
## crosses, or a new turn off the arrow's way at the junction ahead.
func _shortcut_aim(p: Vector2, fwd: Vector2, arrow_dir: Vector2) -> Vector2:
	if _hold_e >= 0:
		var s := graph.project(_hold_e, p)
		if _metres - _hold_m0 < SHORTCUT_M and s < graph.e_s1[_hold_e] - 2.0:
			return graph.point_at(_hold_e, minf(s + LOOK, graph.e_s1[_hold_e]), graph.lane_offset(_hold_e, 0))
		_hold_e = -1
	if _plaza != Vector2.INF:
		_plaza_t += 1.0 / 60.0
		var limit := CUT_S if _leg.has("cut") else PLAZA_S
		if p.distance_to(_plaza) > PLAZA_IN and _plaza_t < limit:
			return _plaza
		_cut_note = "%s the %s at %.0f,%.0f after %.1f s (%.0f m from its middle)" % [
				"reached" if p.distance_to(_plaza) <= PLAZA_IN else "gave up on", "Centralna area" if _leg.has("cut") else "plaza",
				_plaza.x, _plaza.y, _plaza_t, p.distance_to(_plaza)]
		print("   shortcut: %s" % _cut_note)
		_plaza = Vector2.INF
		_plaza_done = true
	if not _plaza_done and _leg.has("cut"):
		# onz_kemal: straight for the Centralna area from the start.
		_plaza = _leg["cut"]
		_plaza_t = 0.0
		return _plaza
	if not _plaza_done:
		for q: Vector2 in plazas:
			if q.distance_to(p) < PLAZA_NEAR and (q - p).normalized().dot(arrow_dir) > 0.0:
				_plaza = q
				_plaza_t = 0.0
				if verbose:
					print("   shortcut: the plaza at %.0f,%.0f (t=%.1f)" % [q.x, q.y, _t])
				return q
	if _turns >= SHORTCUTS or _t - _last_turn < SHORTCUT_GAP:
		return Vector2.INF
	var hit := graph.snap(p, SNAP, fwd)
	if hit.is_empty():
		return Vector2.INF
	var e := int(hit[0])
	var n := graph.e_b[e]
	if graph.e_s1[e] - float(hit[2]) > DECIDE_M or _decided.has(n):
		return Vector2.INF
	_decided[n] = true
	# The arrow's way: the out-lane whose start points most along the arrow; the other turn: the
	# one nearest straight on among the rest.
	var arrow_way := -1
	var best := -2.0
	for g: int in graph.node_out[n]:
		if g == graph.e_reverse[e]:
			continue
		var dot := graph.direction(g, graph.e_s0[g]).dot(arrow_dir)
		if dot > best:
			best = dot
			arrow_way = g
	var other := _straightest(e, arrow_way)
	if arrow_way < 0 or other < 0:
		return Vector2.INF
	_turns += 1
	_last_turn = _t
	_hold_e = other
	_hold_m0 = _metres
	if verbose:
		print("   shortcut %d: at %.0f,%.0f onto %s, not %s (t=%.1f)" % [_turns, p.x, p.y, graph.e_name[other], graph.e_name[arrow_way], _t])
	return graph.point_at(other, graph.e_s0[other] + LOOK, graph.lane_offset(other, 0))


func _physics_process(dt: float) -> bool:
	_frames += 1
	if _frames < 3 or _over:
		return false
	if car == null:
		if not _next():
			_finish()
		return false
	_t += dt
	var p := car.global_position
	var p2 := Vector2(p.x, p.z)
	var key := MapBuilder.sector_of(p.x, p.z)
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			_load(key + Vector2i(dx, dz))
	clog.observe(car, dt)  # before the car's step, as main.gd does
	_metres += Vector2(p.x - _last.x, p.z - _last.z).length()
	_last = p
	var goal: Vector2 = _leg["goal"]
	var left := p2.distance_to(goal)
	var to_arrow := _arrow_point(dt) - p2
	var arrow_dir := to_arrow.normalized() if to_arrow.length() > 0.5 else _fwd()
	if left > ARROW_HIDE:
		_watch_arrow(arrow_dir)
	_watch_turns(dt, p2)
	var aim := Vector2.INF
	match _driver:
		"stubborn":
			if _t < STUBBORN_S:
				aim = _road_ahead(p2, _fwd())
				if aim == Vector2.INF:
					aim = p2 + _fwd() * LOOK
		"shortcut":
			aim = _shortcut_aim(p2, _fwd(), arrow_dir)
	var dir := (aim - p2).normalized() if aim != Vector2.INF and aim.distance_to(p2) > 0.5 else arrow_dir
	car.target_dir = Vector3(dir.x, 0.0, dir.y)
	car.throttle = 1.0
	car.braking = false
	var v := Vector2(car.vel.x, car.vel.z).length()
	_stall = _stall + dt if v < STALL and _t > STALL_GRACE else 0.0
	if _stall > _worst:
		_worst = _stall
		_worst_at = p
	if car.stalled >= Car.STALL_TIME and not _offered:
		_tow_offers += 1
	_offered = car.stalled >= Car.STALL_TIME
	_wet = _wet + dt if car.in_water else 0.0
	if verbose and _frames % 120 == 0:
		print("   t=%.0f at %.0f,%.0f %.1f m/s, %.0f m to go%s" % [_t, p.x, p.z, v, left,
				"  touching" if car.get_slide_collision_count() > 0 else ""])
	var arrived := left <= Tajny.ARRIVE_R
	var why := ""
	if _wet > WATER_TOW:
		why = "in the water"
	elif _t >= cap:
		why = "cap"
	if arrived or why != "":
		_end_run(arrived, why, left)
	return false


## The point `d` m along the polyline `pts` (its ends beyond them).
static func _along(pts: PackedVector2Array, cum: PackedFloat32Array, d: float) -> Vector2:
	if d <= 0.0:
		return pts[0]
	for i in range(1, pts.size()):
		if cum[i] >= d:
			var f := (d - cum[i - 1]) / maxf(cum[i] - cum[i - 1], 0.001)
			return pts[i - 1].lerp(pts[i], f)
	return pts[pts.size() - 1]


## The route's first turn ahead: {"at", "in", "out"} (the sharpest point of the first bend over
## TURN_DEG within TURN_AHEAD m), or {}.
static func _first_turn(pts: PackedVector2Array) -> Dictionary:
	if pts.size() < 3:
		return {}
	var cum := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		cum.append(cum[i - 1] + pts[i].distance_to(pts[i - 1]))
	var best := {}
	var best_a := 0.0
	for i in range(1, pts.size() - 1):
		if cum[i] < TURN_SPAN:
			continue
		if cum[i] > TURN_AHEAD or (not best.is_empty() and cum[i] > float(best["d"]) + TURN_SPAN):
			break
		var a_in := (pts[i] - _along(pts, cum, cum[i] - TURN_SPAN)).normalized()
		var a_out := (_along(pts, cum, cum[i] + TURN_SPAN) - pts[i]).normalized()
		var ang := absf(rad_to_deg(a_in.angle_to(a_out)))
		if ang > TURN_DEG and ang > best_a:
			best_a = ang
			best = {"at": pts[i], "in": a_in, "out": a_out, "d": cum[i],
					"back": _along(pts, cum, cum[i] - TURN_SPAN), "ahead": _along(pts, cum, cum[i] + TURN_SPAN)}
	return best


## The route passes within TURN_ON_ROUTE m of `q`.
static func _passes(pts: PackedVector2Array, q: Vector2) -> bool:
	for i in range(1, pts.size()):
		if Geometry2D.get_closest_point_to_segment(q, pts[i - 1], pts[i]).distance_to(q) < TURN_ON_ROUTE:
			return true
	return false


## The street of the lane nearest `q` ("?" none).
func _street(q: Vector2, dir: Vector2) -> String:
	var hit := graph.snap(q, 10.0, dir)
	if hit.is_empty() or graph.e_name[int(hit[0])] == "":
		return "?"
	return graph.e_name[int(hit[0])]


## Missed turns: the route's next turn watched, judged when the car has passed it.
func _watch_turns(dt: float, p: Vector2) -> void:
	if not _turn.is_empty():
		var d := p.distance_to(_turn["at"])
		_turn["near"] = minf(float(_turn["near"]), d)
		if float(_turn["near"]) < TURN_NEAR and d > TURN_LEAVE:
			var way := (p - (_turn["at"] as Vector2)).normalized()
			if way.dot(_turn["out"]) < TURN_TAKEN:
				_miss(_turn, not _passes(hud.route, _turn["at"]))
			_turn = {}
		elif float(_turn["near"]) >= TURN_NEAR and d > TURN_GIVE_UP:
			_turn = {}
	_turn_t -= dt
	if _turn_t > 0.0:
		return
	_turn_t = TURN_EVERY
	if not _turn.is_empty():
		# The route moved off it before the car got there (it turned earlier, or a new walk): let go.
		if float(_turn["near"]) >= TURN_NEAR and not _passes(hud.route, _turn["at"]):
			_turn = {}
		return
	var t := _first_turn(hud.route)
	if t.is_empty():
		return
	t["near"] = p.distance_to(t["at"])
	t["names"] = "%s → %s" % [_street(t["back"], t["in"]), _street(t["ahead"], t["out"])]
	_turn = t


func _miss(t: Dictionary, replanned: bool) -> void:
	_missed += 1
	_replanned += 1 if replanned else 0
	var at: Vector2 = t["at"]
	var key := "%d,%d" % [roundi(at.x / 10.0) * 10, roundi(at.y / 10.0) * 10]
	if not misses.has(key):
		misses[key] = {"at": at, "names": t["names"], "by": {}, "legs": {}, "n": 0}
	var m: Dictionary = misses[key]
	m["n"] = int(m["n"]) + 1
	m["by"][_driver] = int(m["by"].get(_driver, 0)) + 1
	m["legs"][str(_leg["name"])] = true
	print("   missed turn (%s, %s): at %.0f,%.0f, %s, the car %.0f m past it%s" % [_driver, _leg["name"], at.x, at.y,
			t["names"], car.global_position.distance_to(Vector3(at.x, car.global_position.y, at.y)), ", re-planned" if replanned else ""])


## target_route.gd's replans when it counts them, else "n/a".
func _replans() -> String:
	return str(int(route.get("replans"))) if "replans" in route else "n/a"


func _end_run(arrived: bool, why: String, left: float) -> void:
	clog.flush()
	var contacts := 0
	var dead := 0
	for i in range(_ep0, clog.lines.size()):
		var line := clog.lines[i]
		if line.begins_with("contact\t") and not line.contains("flags=soft"):
			contacts += 1
			dead += 1 if line.contains("dead_stop") else 0
	var from: Vector3 = _leg["from"]
	var goal: Vector2 = _leg["goal"]
	var ok := arrived and _flips <= PASS_FLIPS and _worst <= PASS_STALL
	var r := {"driver": _driver, "name": _leg["name"], "arrived": arrived, "t": _t, "m": _metres, "contacts": contacts,
			"dead": dead, "unsticks": int(car.unsticks), "tows": _tow_offers, "stall": _worst, "at": _worst_at,
			"flips": _flips, "replans": _replans(), "pass": ok, "missed": _missed}
	results.append(r)
	print("run %s, leg %s: arrived %s in %.1f s, %.0f m driven (%.0f m straight), %d wall contacts (%d dead stops), %d unsticks, %d tow offers, longest stall %.1f s at %.0f,%.0f, %d arrow flips, replans %s, %d missed turns (%d re-planned)%s%s  (--at=%.0f,%.0f)" % [
			_driver, r["name"], "yes" if arrived else "NO", _t, _metres, Vector2(from.x, from.z).distance_to(goal), contacts, dead,
			r["unsticks"], _tow_offers, _worst, _worst_at.x, _worst_at.z, _flips, r["replans"], _missed, _replanned,
			", %d other turns%s" % [_turns, ", " + _cut_note if _cut_note != "" else ""] if _driver == "shortcut" else "",
			"" if arrived else " · %s, %.0f m short" % [why, left], from.x, from.z])
	var not_why: Array[String] = []
	if not arrived:
		not_why.append("not arrived")
	if _flips > PASS_FLIPS:
		not_why.append("%d arrow flips" % _flips)
	if _worst > PASS_STALL:
		not_why.append("stalled %.1f s" % _worst)
	print("%s %s / leg %s%s" % ["PASS" if ok else "WARN", _driver, r["name"], "" if ok else ": " + ", ".join(not_why)])
	if not _next():
		_finish()


func _finish() -> void:
	if _over:
		return
	_over = true
	print("check_arrow_drive: | driver | leg | arrived | s | m driven | contacts | unsticks | tow offers | longest stall s | worst spot | arrow flips | replans | missed turns | verdict |")
	var passed := 0
	for r: Dictionary in results:
		passed += 1 if bool(r["pass"]) else 0
		var at: Vector3 = r["at"]
		print("check_arrow_drive: | %s | %s | %s | %.0f | %.0f | %d | %d | %d | %.1f | %.0f,%.0f | %d | %s | %d | %s |" % [r["driver"], r["name"],
				"yes" if r["arrived"] else "no", float(r["t"]), float(r["m"]), int(r["contacts"]), int(r["unsticks"]), int(r["tows"]),
				float(r["stall"]), at.x, at.z, int(r["flips"]), r["replans"], int(r["missed"]), "PASS" if r["pass"] else "WARN"])
	_turn_table()
	print("check_arrow_drive: %s arrow, %d of %d runs PASS (a measurement: WARN does not fail it)" % [arrow, passed, results.size()])
	if _errors == 0:
		print("check_arrow_drive: OK")
	_free_route()
	quit(1 if _errors > 0 else 0)


## The route node lives outside the tree (the check ticks it by hand): freed before quitting.
func _free_route() -> void:
	if route != null:
		route.free()
		route = null


## The missed turns by junction, then the top TURNS_TOP (a follower's miss first).
func _turn_table() -> void:
	var keys: Array = misses.keys()
	keys.sort_custom(func(a: String, b: String) -> bool:
		var ma: Dictionary = misses[a]
		var mb: Dictionary = misses[b]
		var fa := int(ma["by"].get("follower", 0))
		var fb := int(mb["by"].get("follower", 0))
		return fa > fb or (fa == fb and int(ma["n"]) > int(mb["n"])))
	print("check_arrow_drive: missed turns: %d junctions" % keys.size())
	print("check_arrow_drive: | x,z | streets | missed (runs) | follower | shortcut | stubborn | legs |")
	for k: String in keys:
		var m: Dictionary = misses[k]
		print("check_arrow_drive: | %s | %s | %d | %d | %d | %d | %s |" % [k, m["names"], int(m["n"]), int(m["by"].get("follower", 0)),
				int(m["by"].get("shortcut", 0)), int(m["by"].get("stubborn", 0)), ", ".join(PackedStringArray(m["legs"].keys()))])
	for i in mini(TURNS_TOP, keys.size()):
		var m: Dictionary = misses[keys[i]]
		var f := int(m["by"].get("follower", 0))
		print("check_arrow_drive: top missed %d: %s (%s), %d runs%s  (--at=%s)" % [i + 1, keys[i], m["names"], int(m["n"]),
				", %d by the follower" % f if f > 0 else "", keys[i]])


## A problem that stops the run (it cannot measure): the reason and exit 1.
func _stop(why: String) -> void:
	print("check_arrow_drive: FAIL %s" % why)
	_errors += 1
	_over = true
	_free_route()
	quit(1)
