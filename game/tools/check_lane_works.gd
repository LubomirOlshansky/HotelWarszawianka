extends SceneTree
## Works that take one lane of a street for a while (lane_graph.gd `close_lane`, `reopen_lane`,
## `works_fit`): what the graph refuses, what keeps out of the closed stretch (targets, the drawn
## route, lane changes, parked cars), and cars on four real streets that merge past it, none inside,
## none stuck, and use the lane again once it is open.
## The long check compares four minutes of BUSY inflow with and without works on each of twelve streets.
##   godot --headless --path game --quit-after 1000000 --script res://tools/check_lane_works.gd -- --nosave --long

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Models := preload("res://scripts/models.gd")
const Works := preload("res://scripts/lane_works.gd")
const Buses := preload("res://scripts/buses.gd")
const IndexPack := preload("res://scripts/index_pack.gd")
const Trams := preload("res://scripts/trams.gd")
const Settings := preload("res://scripts/settings.gd")
const DT := 1.0 / 60.0
const LONG := 30.0
const STREETS := 4
const CARS := 10
## A car may wait this long for a gap, no more.
const PATIENCE := 20.0
const LONG_STREETS := 12
const MINUTES := 4
const BUSY_HEADWAY := 6.8
const BUSY_WAIT := 25.0


## Keep the city's real outline and closures on a flat traffic world.
class FlatCity extends "res://scripts/map_builder.gd":
	func ground_height(_x: float, _z: float) -> float:
		return 0.0

	func terrain_height(_x: float, _z: float) -> float:
		return 0.0

	func deck_height(_g: int, _x: float, _z: float, _lanes := false) -> float:
		return 0.0

	func tunnel_height(_t: int, _x: float, _z: float) -> float:
		return 0.0


var failures: Dictionary[String, bool] = {}
var graph: LaneGraph


func _initialize() -> void:
	_run.call_deferred()


func _expect(ok: bool, problem: String) -> void:
	if not ok:
		failures[problem] = true


func _run() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := FlatCity.new()
	var b: Array = data["bounds"]
	map.bounds = Rect2(b[0], b[1], float(b[2]) - float(b[0]), float(b[3]) - float(b[1]))
	for o: Array in data.get("outside", []):
		map.outside.append(Rect2(o[0], o[1], float(o[2]) - float(o[0]), float(o[3]) - float(o[1])))
	root.add_child(map)
	graph = LaneGraph.new(data["graph"], map, data)
	var stage := Works.new()
	stage.graph = graph
	stage.map = map
	root.add_child(stage)
	IndexPack.pack(data)
	stage.setup(data, false)
	var warm_peak := 0
	while true:
		var t := Time.get_ticks_usec()
		var ready := stage.warm()
		warm_peak = maxi(warm_peak, Time.get_ticks_usec() - t)
		if ready:
			break
		await process_frame
	print("check_lane_works: city transit index peak %d us/frame" % warm_peak)
	var fit_sites := await _census(stage, data)
	stage.queue_free()
	var fit := PackedInt32Array()
	for e in graph.e_len.size():
		var from := graph.e_s0[e] + LaneGraph.WORKS_CLEAR + 5.0
		if graph.works_fit(e, from, from + LONG):
			fit.append(e)
	_expect(fit.size() >= 20, "only %d streets have room for passing works" % fit.size())
	if not fit.is_empty():
		_rules(fit)
	var town := Traffic.new()
	var cam := Camera3D.new()
	root.add_child(cam)
	root.add_child(town)
	town.set_process(false)
	town.set_physics_process(false)
	town.spawning = false
	town.player_on_road = false
	Models.rich_road = false
	await town.setup(graph, map, cam, data)
	var longest := 0.0
	if not fit.is_empty():
		for i in STREETS:
			longest = maxf(longest, await _drive(town, cam, fit[(fit.size() - 1) * i / (STREETS - 1)]))
	if "--long" in OS.get_cmdline_user_args():
		await _busy_table(town, cam, fit_sites, data)
	town.queue_free()
	cam.queue_free()
	map.queue_free()
	await process_frame
	for p in failures:
		print("check_lane_works: ", p)
	if failures.is_empty():
		print("check_lane_works: OK (%d streets fit, longest wait %.1f s)" % [fit.size(), longest])
	quit(0 if failures.is_empty() else 1)


func _rules(fit: PackedInt32Array) -> void:
	var one := graph.e_lanes.find(1)
	_expect(not graph.close_lane(one, 0, graph.e_s0[one], graph.e_s1[one]), "the only lane of a street was closed")
	for e in fit:
		var kerb := graph.e_lanes[e] - 1
		var from := graph.e_s0[e] + LaneGraph.WORKS_CLEAR + 5.0
		var to := from + LONG
		var mid := (from + to) * 0.5
		_expect(not graph.close_lane(e, kerb, to, from) and not graph.close_lane(e, kerb + 1, from, to), "nonsense was closed")
		_expect(graph.close_lane(e, kerb, from, to), "edge %d fits but did not close" % e)
		_expect(not graph.works_fit(e, from, to), "edge %d takes works twice" % e)
		_expect(not graph.close_lane(e, kerb - 1, from, to), "a second lane of edge %d was closed" % e)
		var inside := graph.point_at(e, mid, graph.lane_offset(e, kerb))
		var hit := graph.snap(inside, graph.e_lw[e] + 1.5, graph.direction(e, mid))
		_expect(not hit.is_empty() and not (hit[0] == e and hit[1] == kerb), "a target snaps into the works on edge %d" % e)
		_expect(graph.works_at(inside) and not graph.works_at(graph.point_at(e, mid, graph.lane_offset(e, 0))),
				"works_at is wrong on edge %d" % e)
		_expect(not graph.lateral_move_allowed(e, kerb - 1, kerb, mid - 3.0, mid + 3.0),
				"a lane change enters the works on edge %d" % e)
		_expect(absf(graph.guide_offset(e) - graph.lane_offset(e, kerb)) > 0.5,
				"the drawn route runs through the works on edge %d" % e)
		for node_in in graph.node_in[graph.e_a[e]]:
			for lane in graph.e_lanes[node_in]:
				if graph.lane_allows(node_in, lane, e):
					_expect(graph.next_lane(node_in, lane, e) in range(0, kerb),
							"a turn from %d lands in the works' lane of %d" % [node_in, e])
		_expect(graph.reopen_lane(e, kerb, from, to) and not graph.has_lane_works(e), "edge %d stayed closed" % e)
		_expect(not graph.reopen_lane(e, kerb, from, to), "edge %d opened twice" % e)
	# A lane two places away cannot serve a closure next to a bus lane.
	for three: int in fit:
		if graph.e_lanes[three] != 3:
			continue
		var saved := graph.bus_mask[three]
		var s := graph.e_s0[three] + LaneGraph.WORKS_CLEAR
		graph.bus_mask[three] = 2
		var shut := graph.close_lane(three, 2, s, s + LONG)
		_expect(not shut, "a bus lane counted as an ordinary passing lane")
		if shut:
			graph.reopen_lane(three, 2, s, s + LONG)
		graph.bus_mask[three] = saved
		break
	# The first delivery's customer who comes to meet the player, and the drawn guide's end.
	var e := fit[0]
	var kerb := graph.e_lanes[e] - 1
	var at := graph.e_s0[e] + LaneGraph.WORKS_CLEAR + 5.0
	graph.close_lane(e, kerb, at, at + LONG)
	var ring := Jobs.closer_spot(graph, e, at + 5.0 - Jobs.COME_NEAR) if at + 5.0 >= Jobs.COME_NEAR else {}
	_expect(ring.is_empty() or not graph.works_at(ring["ring"]), "the customer waits in the works")
	var guide := TargetRoute.new(null, graph)
	guide._search(graph.point_at(e, at + 15.0, graph.lane_offset(e, kerb)), 0.0, true)
	var tail := guide._line.goal_tail()
	_expect(tail.is_finite() and not graph.works_at(tail), "the guide ends in the works")
	guide.free()
	graph.reopen_lane(e, kerb, at, at + LONG)


## Cars in every lane of one street. The works appear before them, stay until all are past, then go.
func _drive(town: Traffic, cam: Camera3D, e: int) -> float:
	var kerb := graph.e_lanes[e] - 1
	var from := graph.e_s0[e] + LaneGraph.WORKS_CLEAR + 5.0
	var to := from + LONG
	var m := graph.point_at(e, from)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 160.0
	cam.look_at_from_position(Vector3(m.x + 5.0, 140, m.y), Vector3(m.x, 0, m.y))
	town.player_pos = Vector3(m.x + 40.0, 0, m.y + 40.0)
	graph.close_lane(e, kerb, from, to)
	var active: Dictionary[Traffic.Driver, float] = {}
	var sent := 0
	var past := 0
	var longest := 0.0
	for tick in 90 * 60:
		if tick % 70 == 0 and sent < CARS:
			var lane := kerb - sent % 2
			var s := graph.e_s0[e] + 5.0
			var d := town.add_car(e, lane, s, 0, Color.WHITE) if _room(active, e, s) else null
			if d != null:
				d.v = 7.0
				active[d] = 0.0
				sent += 1
		town._process(DT)
		for d: Traffic.Driver in active.keys():
			if not d.active:
				_expect(false, "a car vanished before the works on edge %d" % e)
				active.erase(d)
			elif d.edge != e or d.s > to + 6.0:
				past += 1
				_retire(town, d)
				active.erase(d)
			else:
				_expect(not graph.works_at(Vector2(d.pos.x, d.pos.z)), "a car drove into the works on edge %d" % e)
				active[d] = active[d] + DT if d.v < 0.3 else 0.0
				longest = maxf(longest, active[d])
		if sent == CARS and active.is_empty():
			break
		if tick % 240 == 0:
			await process_frame
	_expect(past == CARS, "%d of %d cars passed the works on edge %d" % [past, CARS, e])
	_expect(longest <= PATIENCE, "a car waited %.1f s at the works on edge %d" % [longest, e])
	graph.reopen_lane(e, kerb, from, to)
	var again := town.add_car(e, kerb, from + 5.0, 0, Color.WHITE)
	_expect(again != null and again.lane == kerb, "the lane of edge %d is not used again" % e)
	if again != null:
		_retire(town, again)
	# Works that appear in front of cars already in that lane, one behind the other, others beside them.
	for shift in 3:
		var there: Array[Traffic.Driver] = []
		for i in 4:
			var at := graph.e_s0[e] + 7.0 + 12.0 * int(i / 2) + shift
			var d := town.add_car(e, kerb - i % 2, at, 0, Color.WHITE)
			if d != null:
				d.v = 7.0
				there.append(d)
		_expect(there.size() >= 3 and there[0].lane == kerb and graph.close_lane(e, kerb, from, to),
				"no cars before new works on edge %d" % e)
		for tick in 40 * 60:
			town._process(DT)
			for d: Traffic.Driver in there.duplicate():
				if d.active and d.edge == e and d.s <= to + 6.0:
					_expect(not graph.works_at(Vector2(d.pos.x, d.pos.z)), "a car before new works drove into them on edge %d" % e)
				else:
					_expect(d.active, "a car before new works vanished on edge %d" % e)
					_retire(town, d)
					there.erase(d)
			if there.is_empty():
				break
		for d in there:
			_expect(false, "a car before new works on edge %d never passed (lane %d, s %.1f of %.1f)" % [e, d.lane, d.s, from])
			_retire(town, d)
		graph.reopen_lane(e, kerb, from, to)
	print("  edge %d: %d lanes, %d cars past, longest wait %.1f s" % [e, kerb + 1, past, longest])
	return longest


## Scan all stations, then audit accepted strips against the raw tram polylines and mapped stops.
func _census(stage: Works, data: Dictionary) -> Array[Dictionary]:
	var tracks: Array[PackedVector2Array] = []
	var track_bounds: Array[Rect2] = []
	for row: Dictionary in data.get("trams", []):
		var line := PackedVector2Array()
		var flat: Variant = row["p"]
		for k in range(0, flat.size() - 1, 2):
			line.append(Vector2(flat[k], flat[k + 1]))
		if line.size() < 2:
			continue
		var bounds := Rect2(line[0], Vector2.ZERO)
		for p in line:
			bounds = bounds.expand(p)
		tracks.append(line)
		track_bounds.append(bounds.grow(0.1))
	var stops := {}
	var shelters: Array = data.get("shelter_footprints", data.get("shelters", []))
	for k in range(0, shelters.size() - 2, 3):
		var p := Vector2(shelters[k], shelters[k + 1])
		var stop := Buses.stop_from(graph, p)
		if not stop.is_empty():
			var e: int = stop["e"]
			if not stops.has(e):
				stops[e] = PackedFloat32Array()
			stops[e].append(graph.project(e, p))
	var safe_sites: Array[Dictionary] = []
	var edges := {}
	var samples := 0
	for e in graph.e_len.size():
		for s in range(0, ceili(graph.e_len[e]), 10):
			samples += 1
			var lay := stage.find(e, s)
			if lay.is_empty():
				continue
			var length: float = lay["span"]
			var low := s - Works.BEFORE
			var high := s + length
			var crosses := false
			for r in range(graph._move_first[e], graph._move_first[e] + graph._move_count[e]):
				if graph._move_type[r] in [LaneGraph.Restriction.ZEBRA, LaneGraph.Restriction.CYCLE_CROSSING] \
						and graph.move_exclusions[2 * r] <= high and graph.move_exclusions[2 * r + 1] >= low:
					crosses = true
			_expect(not crosses, "census: edge %d at %d overlaps a crossing" % [e, s])
			for st: float in stops.get(e, PackedFloat32Array()):
				_expect(st < s - Works.STOP_BEFORE or st > high + Works.STOP_AFTER,
						"census: edge %d at %d overlaps a bus stop" % [e, s])
			lay["bus"] = stops.has(e)
			lay["tram"] = false
			var bounds: Rect2 = (lay["bounds"] as Rect2).grow(22.0)
			for i in tracks.size():
				if not bounds.intersects(track_bounds[i]):
					continue
				var distance := _track_distance(lay, tracks[i])
				_expect(distance + 0.07 >= Works.TRAM_CLEAR, "census: edge %d at %d reaches a tram alignment" % [e, s])
				if distance < 16.0:
					lay["tram"] = true
			safe_sites.append(lay)
			edges[e] = true
		if e % 400 == 0:
			await process_frame
	_expect(not safe_sites.is_empty(), "census: no places found")
	print("check_lane_works: census %d places on %d edges (%d stations on %d edges)" % [
			safe_sites.size(), edges.size(), samples, graph.e_len.size()])
	return safe_sites


## Independent point-to-segment samples of the closed strip and the crossed-out paint.
func _track_distance(lay: Dictionary, line: PackedVector2Array) -> float:
	var e: int = lay["e"]
	var start: float = lay["s0"]
	var width := maxf(graph.e_lw[e], Works.Kit.DEEP + 0.65)
	var closest := INF
	var step := 0.5
	for i in ceili((float(lay["span"]) + Works.BEFORE) / step) + 1:
		var at := minf(start + float(lay["span"]), start - Works.BEFORE + step * i)
		for off: float in [0.0, -width * 0.5, -width]:
			var p := graph.point_at(e, at, float(lay["kerb"]) + off)
			for k in range(1, line.size()):
				var q := Geometry2D.get_closest_point_to_segment(p, line[k - 1], line[k])
				closest = minf(closest, p.distance_squared_to(q))
	return sqrt(closest)


## Use different street names and spread the samples by distance. Keep transit cases in the set.
func _busy_sites(sites: Array[Dictionary]) -> Array[Dictionary]:
	var chosen: Array[Dictionary] = []
	var used := {}
	for key: String in ["tram", "bus"]:
		for site: Dictionary in sites:
			var name := graph.e_name[site["e"]]
			if site[key] and not name.is_empty() and not used.has(name):
				chosen.append(site)
				used[name] = true
				break
	if chosen.size() < 2:
		_expect(false, "busy: the city sample must include a tram street and a bus street")
		return chosen
	while chosen.size() < LONG_STREETS:
		var best := {}
		var far := -1.0
		for site: Dictionary in sites:
			var name := graph.e_name[site["e"]]
			if used.has(name) or name.is_empty():
				continue
			var near := INF
			for other: Dictionary in chosen:
				near = minf(near, (site["mid"] as Vector2).distance_squared_to(other["mid"]))
			if near > far:
				far = near
				best = site
		if best.is_empty():
			break
		chosen.append(best)
		used[graph.e_name[best["e"]]] = true
	return chosen


func _busy_table(town: Traffic, cam: Camera3D, sites: Array[Dictionary], data: Dictionary) -> void:
	town.density = Settings.TRAFFIC[-1]
	var rails := Trams.new()
	root.add_child(rails)
	rails.set_process(false)
	rails.player_on_road = false
	await rails.setup(graph, town.map, data)
	# The fixture needs one tram beside the measured street, running the city's real alignment.
	var tram := rails.trams[0]
	rails.trams.assign([tram])
	var chosen := _busy_sites(sites)
	_expect(chosen.size() == LONG_STREETS, "busy: only %d streets tested" % chosen.size())
	print("street | edge | transit | open cars/min | works cars/min | open max s | works max s | incursions | kerb returns")
	var returned := 0
	for lay: Dictionary in chosen:
		if lay == chosen[0]:
			town.trams = rails
			rails.traffic = town
		var base := await _busy_drive(town, cam, lay, false)
		var result := await _busy_drive(town, cam, lay, true)
		var e: int = lay["e"]
		var transit := "tram, bus" if lay["tram"] and lay["bus"] else "tram" if lay["tram"] else "bus" if lay["bus"] else "—"
		print("%s | %d | %s | %.2f | %.2f | %.1f | %.1f | %d | %d" % [
				graph.e_name[e], e, transit, float(base.past) / MINUTES, float(result.past) / MINUTES,
				base.wait, result.wait, result.inside, result.returns])
		returned += int(result.returns)
		_expect(result.inside == 0, "busy: a driver entered the closed strip on edge %d" % e)
		# One lane fewer may slow a street, not stop it (Okopowa keeps three quarters, the others all).
		_expect(result.past > 0 and result.past >= int(base.past * 0.5),
				"busy: %d cars passed the works on edge %d, %d without them" % [result.past, e, base.past])
		_expect(result.wait <= maxf(BUSY_WAIT, base.wait), "busy: %.1f s standing with works on edge %d (open %.1f s)" % [result.wait, e, base.wait])
		if lay["bus"]:
			_expect(base.buses > 0 and result.buses >= base.buses - 1, "busy: buses could not pass on edge %d" % e)
		if town.trams != null:
			_expect(base.tram_m > 20.0 and result.tram_m > 20.0, "busy: the tram did not run beside the measured street")
			town.trams = null
	rails.queue_free()
	_expect(returned > 0, "busy: no car merged back into the kerb lane")


## Same demand and driver seed in the two runs. The measurement ends beyond the end of the site,
## with the connector still ahead. On the bus street a bus joins that demand once a minute.
func _busy_drive(town: Traffic, cam: Camera3D, lay: Dictionary, closed: bool) -> Dictionary:
	var e: int = lay["e"]
	var kerb: int = lay["lane"]
	var start: float = lay["s0"]
	var end := start + float(lay["span"])
	var first := graph.e_s0[e] + 5.0
	var last := minf(end + 72.0, graph.e_s1[e] - 7.0)
	var p: Vector2 = lay["mid"]
	var aim := Vector3(p.x, 0.0, p.y)
	cam.size = maxf(180.0, graph.e_len[e] * 1.25)
	cam.look_at_from_position(aim + Vector3(5.0, 140.0, 5.0), aim)
	town.player_pos = aim + Vector3(30.0, 0.0, 30.0)
	town._rng.seed = 312 + e
	town._manner_rng.seed = 583 + e
	var rails := town.trams
	var tram_m := 0.0
	if rails != null:
		rails._rng.seed = 1908
		var aim_dir := graph.direction(e, start)
		if not rails.place_near(rails.trams[0], p, -22.0, aim_dir, Trams.CRUISE * 0.8):
			_expect(rails.place_near(rails.trams[0], p, -22.0, -aim_dir, Trams.CRUISE * 0.8), "busy: no parallel tram track for the fixture")
	var active: Dictionary[Traffic.Driver, Vector2] = {}
	var past := 0
	var longest := 0.0
	var returns := 0
	var buses := 0
	var inside := 0
	if closed:
		_expect(graph.close_lane(e, kerb, start, end), "busy: edge %d refused its closure" % e)
	for frame in MINUTES * 60 * 60:
		var every := roundi(BUSY_HEADWAY / DT / (kerb + 1))
		if frame % every == 0:
			var n := frame / every
			var lane := kerb - n % (kerb + 1)
			var bus: bool = lay["bus"] and n % (9 * (kerb + 1)) == 0
			if bus:
				lane = graph.open_lane(e, kerb, first - 5.0, graph.e_s1[e], LaneGraph.VehicleClass.BUS)
			if graph.lane_available_for(e, lane, LaneGraph.VehicleClass.ORDINARY) \
					and town.lane_free(e, lane, first, first + 10.0, 5.0):
				var d := town.add_bus(e, lane, first) if bus else town.add_car(e, lane, first, 0, Color.WHITE)
				if d != null:
					d.v = graph.e_speed[e] * 0.65
					active[d] = Vector2.ZERO
		town._process(DT)
		if rails != null:
			rails._process(DT)
			var tram := rails.trams[0]
			if (Vector2(tram.pos.x, tram.pos.z) - p).length_squared() < 70.0 * 70.0:
				tram_m += tram.v * DT
		for d: Traffic.Driver in active:
			var stats: Vector2 = active[d]
			if not d.active or d.in_conn or d.edge != e or d.s >= last:
				past += int(d.active)
				buses += int(d.active and d.kind == Traffic.Kind.BUS)
				returns += int(stats.y > 0.0)
				continue
			var at := Vector2(d.pos.x, d.pos.z)
			if closed and graph.works_at(at) and stats.y >= 0.0:
				inside += 1
				stats.y = -1.0
			elif stats.y == 0.0 and d.s > end + d.length * 0.5 and d.lane == kerb:
				stats.y = 1.0
			stats.x = stats.x + DT if d.v < 0.3 else 0.0
			longest = maxf(longest, stats.x)
			active[d] = stats
		# Remove the measured drivers after the pass, so downstream lights don't change the inlet.
		for d: Traffic.Driver in active.keys():
			if not d.active or d.in_conn or d.edge != e or d.s >= last:
				if d.active:
					_retire(town, d)
				active.erase(d)
		if frame % 300 == 0:
			await process_frame
	for d: Traffic.Driver in active:
		_retire(town, d)
	if closed:
		graph.reopen_lane(e, kerb, start, end)
	return {"past": past, "wait": longest, "inside": inside, "returns": returns, "buses": buses, "tram_m": tram_m}


func _retire(town: Traffic, d: Traffic.Driver) -> void:
	# Test drivers use town slots but stay persistent until counted.
	d.persistent = false
	town.remove(d)


func _room(active: Dictionary[Traffic.Driver, float], e: int, s: float) -> bool:
	for d: Traffic.Driver in active:
		if d.edge == e and absf(d.s - s) < 10.0:
			return false
	return true
