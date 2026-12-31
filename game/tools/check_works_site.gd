extends SceneTree
## Guards the authored Femina works against changes to the committed map and places.
## Exercises the real traffic and tram drivers at fixed 60 Hz.
## godot --headless --path game --quit-after 60000 --script res://tools/check_works_site.gd -- --nosave

const Site := preload("res://scripts/works_site.gd")
const Map := preload("res://scripts/map_builder.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Trams := preload("res://scripts/trams.gd")
const Buses := preload("res://scripts/buses.gd")
const Jobs := preload("res://scripts/jobs.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Places := preload("res://scripts/place_scenes.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const SceneProps := preload("res://scripts/scene_props.gd")
const Models := preload("res://scripts/models.gd")
const Lang := preload("res://scripts/lang.gd")
const Zaglebie := preload("res://scripts/zaglebie.gd")
const Notebook := preload("res://scripts/notebook.gd")
const DT := 1.0 / 60.0
const TRACK_MARGIN := 0.6
const CAR_COUNT := 30
const BUS_COUNT := 2
const SHOT_RADIUS := 90.0


var failures: Dictionary[String, bool] = {}
var map: Map
var graph: LaneGraph
var edge := -1
var closed_lane := -1
var footprint: Array[PackedVector2Array]
var nearest_track := INF
var completed := Vector3i.ZERO
var peak_cars := 0
var longest_stop := 0.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var data := _json("res://map/centrum.json") as Dictionary
	map = Map.new()
	root.add_child(map)
	graph = LaneGraph.new(data["graph"], map, data)
	edge = Site.find_edge(graph)
	if edge < 0:
		quit(1)
		print("check_works_site: northbound site edge moved")
		return
	closed_lane = graph.e_lanes[edge] - 1
	footprint = Site.footprint(graph, edge)
	_lanes()
	_tracks(data)
	_places(data)
	await _art()
	if failures.is_empty():
		await _drive(data)
	map.queue_free()
	await process_frame
	if failures.is_empty():
		print("check_works_site: OK (%d/%d cars, peak %d, max site stop %.2f s, %d/%d buses, %d trams, %.2f m tram clearance)" %
				[completed.x, CAR_COUNT, peak_cars, longest_stop, completed.y, BUS_COUNT, completed.z, nearest_track - Trams.HALF_WIDTH])
	else:
		for p in failures:
			print("check_works_site: ", p)
	quit(0 if failures.is_empty() else 1)


func _json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _expect(value: bool, problem: String) -> void:
	if not value:
		failures[problem] = true


func _inside(p: Vector2) -> bool:
	for poly in footprint:
		if Geometry2D.is_point_in_polygon(p, poly):
			return true
	return false


func _lanes() -> void:
	_expect(Site.END - Site.START >= 35.0 and Site.END - Site.START <= 50.0, "works length")
	_expect(graph.lane_end(edge, closed_lane, Site.START - 1.0) == Site.START, "lane must end at the taper")
	_expect(graph.lane_end(edge, closed_lane, Site.END + 1.0) == INF, "lane never reopened")
	var s := (Site.START + Site.END) * 0.5
	_expect(not graph.closed_at(edge, s), "entire road was closed")
	var d := graph.direction(edge, s)
	var hit := graph.snap(graph.point_at(edge, s, graph.lane_offset(edge, closed_lane)), 5.0, d)
	_expect(not hit.is_empty() and hit[0] == edge and hit[1] != closed_lane, "snap enters works")
	var guide := TargetRoute.new(null, graph)
	guide._search(graph.point_at(edge, s, graph.lane_offset(edge, closed_lane)), 0.0, true)
	var tail := guide._line.goal_tail()
	_expect(tail.is_finite() and not _inside(tail), "road guide ends inside the works")
	guide.free()
	_expect(not graph.lateral_move_allowed(edge, closed_lane - 1, closed_lane, s - 3.0, s + 3.0), "lane change enters works")
	for e in graph.e_a.size():
		var at := maxf(graph.project(e, Site.CROSSING) - SHOT_RADIUS, graph.e_s0[e])
		var end := minf(graph.e_s1[e], at + SHOT_RADIUS * 2.0)
		while at <= end:
			if graph.point_at(e, at).distance_to(Site.CROSSING) <= SHOT_RADIUS:
				var open := 0
				for lane in graph.e_lanes[e]:
					if not graph.lane_closed(e, lane, at, at):
						open += 1
						_expect(not _inside(graph.point_at(e, at, graph.lane_offset(e, lane))), "works in live lane %d/%d" % [e, lane])
				_expect(open >= maxi(1, graph.e_lanes[e] - 1), "lost lanes on edge %d" % e)
			at += 1.0
	for node in graph.node_pos.size():
		if graph.node_pos[node].distance_to(Site.CROSSING) > 35.0:
			continue
		for e in graph.node_in[node]:
			for f in graph.node_out[node]:
				for lane in graph.e_lanes[e]:
					if not graph.lane_allows(e, lane, f):
						continue
					var j := graph.next_lane(e, lane, f)
					_expect(j >= 0 and not graph.lane_closed(f, j, graph.e_s0[f], graph.e_s0[f] + 4.0),
							"crossing movement %d/%d -> %d has no lane" % [e, lane, f])
					if j < 0:
						continue
					var curve := graph.connector(e, lane, f, j)
					for i in 17:
						_expect(not _inside(graph.bezier(curve, i / 16.0)), "works inside junction connector")


func _ring(flat: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0, flat.size() - 1, 2):
		points.append(Vector2(flat[i], flat[i + 1]))
	return points


func _tracks(data: Dictionary) -> void:
	for key in ["trams", "rails"]:
		for row: Dictionary in data[key]:
			var path := _ring(row["p"])
			for i in path.size() - 1:
				var a := path[i]
				var b := path[i + 1]
				if Geometry2D.get_closest_point_to_segment(Site.CROSSING, a, b).distance_to(Site.CROSSING) > 130.0:
					continue
				for poly in footprint:
					for j in poly.size():
						var x := poly[j]
						var y := poly[(j + 1) % poly.size()]
						var pair := Geometry2D.get_closest_points_between_segments(a, b, x, y)
						nearest_track = minf(nearest_track, pair[0].distance_to(pair[1]))
					_expect(not Geometry2D.is_point_in_polygon(a, poly), "live rail enters works")
	_expect(nearest_track >= Trams.HALF_WIDTH + TRACK_MARGIN and nearest_track < INF, "tram body has less than 0.6 m clearance")


func _places(data: Dictionary) -> void:
	for poi: Dictionary in data["pois"] + Zaglebie.extra_pois(data["origin"]):
		var p := Vector2(float(poi.get("x", 0.0)), float(poi.get("z", 0.0)))
		_expect(not _inside(p), "POI in works at %s" % p)
		if poi.has("door") and poi["door"].size() == 2:
			_expect(not _inside(Vector2(poi["door"][0], poi["door"][1])), "door in works")
	var femina := Zaglebie.femina_at(data["origin"])
	_expect(not _inside(femina) and not graph.snap(femina, 30.0).is_empty(), "Kino Femina's entrance is blocked")
	for poi: Dictionary in Zaglebie.extra_pois(data["origin"]):
		_expect(not graph.snap(Vector2(poi["x"], poi["z"]), 30.0).is_empty(), "stand loses its road access")
	for key in ["parked", "parked_authored", "shelters", "tram_halts"]:
		var rows: Array = data[key]
		var stride: int = {"parked": 4, "parked_authored": 2, "shelters": 3, "tram_halts": 2}[key]
		for i in range(0, rows.size() - 1, stride):
			var p := Vector2(rows[i], rows[i + 1])
			if p.distance_squared_to(Site.CROSSING) > 130.0 * 130.0:
				continue
			_expect(not _inside(p), "%s in works at %s" % [key, p])
			if key.begins_with("parked"):
				_expect(not Site.keeps_clear(p), "parked car's box can reach the works")
			if key == "shelters":
				var stop := Buses.stop_from(graph, p)
				if not stop.is_empty():
					var e: int = stop["e"]
					var s: float = stop["s"]
					_expect(not graph.lane_closed(e, graph.e_lanes[e] - 1, s - 13.0, s + 4.0), "bus stop swept by closure")
	for p: Dictionary in data["platforms"]:
		var ring := _ring(p["p"])
		for poly in footprint:
			_expect(Geometry2D.intersect_polygons(ring, poly).is_empty(), "platform in works")
	var spawn: Dictionary = data["spawn"]
	_expect(not _inside(Vector2(spawn["x"], spawn["z"])), "city spawn in works")
	_scan_data("res://data", data["origin"])
	# From the south approach the first delivery's moving customer used the kerb
	# 80 m ahead, roughly station 35 of the works edge.
	var start := graph.e_len[3527] + graph.e_len[1583] + 35.0 - Jobs.COME_NEAR
	var closer := Jobs.closer_spot(graph, 3527, start)
	_expect(closer.is_empty() or not _inside(closer["ring"]), "first delivery retargets into the works")


## Check authored coordinate pairs as well as the map owners above. Both XY and lat/lon are
## used by missions and race routes. File and array index make moved data easy to trace.
func _scan_data(dir: String, origin: Array) -> void:
	for name in DirAccess.get_directories_at(dir):
		_scan_data(dir.path_join(name), origin)
	for name in DirAccess.get_files_at(dir):
		if name.ends_with(".json") and name not in ["femina.json", "dialogue.json"]:
			var path := dir.path_join(name)
			_scan_points(_json(path), path, origin)


func _scan_points(value: Variant, path: String, origin: Array) -> void:
	if value is Dictionary:
		if value.has("x") and value.has("z") and _number(value["x"]) and _number(value["z"]):
			_expect(not _inside(Vector2(value["x"], value["z"])), "mission point in " + path)
		for k in value:
			_scan_points(value[k], path, origin)
	elif value is Array:
		for i in value.size():
			if i + 1 < value.size() and _number(value[i]) and _number(value[i + 1]):
				var p := Vector2(value[i], value[i + 1])
				if p.x > 52.23 and p.x < 52.27 and p.y > 20.96 and p.y < 21.02:
					p = Notebook.project(origin, p.x, p.y)
				if p.distance_squared_to(Site.CROSSING) < 120.0 * 120.0:
					_expect(not _inside(p), "mission point %d in %s at %s" % [i, path, p])
			elif value[i] is Array or value[i] is Dictionary:
				_scan_points(value[i], path, origin)


func _number(v: Variant) -> bool:
	return v is int or v is float


func _art() -> void:
	var ctx := GameCtx.new()
	ctx.map = map
	ctx.graph = graph
	var scenes := Places.make(ctx, root, null, Callable()) as Places
	if scenes == null:
		_expect(false, "the permanent site was skipped with traffic off")
		return
	scenes.set_process(false)
	var site: Site = scenes._works
	var surfaces := 0
	for child in site.get_children():
		if child is MeshInstance3D:
			surfaces += child.mesh.get_surface_count()
			_expect(child.visibility_range_end == Site.REACH and child.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					"site distance or shadow budget")
	_expect(surfaces == 1, "expected one static surface")
	var barriers := site.get_node(^"Barriers") as StaticBody3D
	_expect(barriers.get_child_count() > 15, "missing barrier colliders")
	await physics_frame
	await physics_frame
	var s := Site.START + 0.65 + 1.78 * 8
	var left := graph.point_at(edge, s, graph.lane_offset(edge, closed_lane - 1))
	var right := graph.point_at(edge, s, 4.7)
	var ray := PhysicsRayQueryParameters3D.create(Vector3(left.x, 0.5, left.y), Vector3(right.x, 0.5, right.y))
	var hit := map.get_world_3d().direct_space_state.intersect_ray(ray)
	_expect(hit.get("collider") == barriers, "a bumper-height ray missed the water barrier")
	var mesh: Mesh = site.get_node(^"Site").mesh
	var old := Lang.code
	Lang.set_code(Lang.PL if Lang.is_en() else Lang.EN)
	site.refresh_language()
	_expect(mesh != site.get_node(^"Site").mesh, "signs ignore the language")
	Lang.set_code(old)
	var show := scenes.shows[0]
	var words: Dictionary = _json("res://data/dialogue.json")
	var lines: Array = words[show.cast.spec["lines"]]
	_expect(lines.size() >= 6, "missing passing dialogue")
	for line: Array in lines:
		_expect(line[0].length() <= 32 and line[1].length() <= 32, "overlong passing dialogue")
	_expect(show.cast._people.multimesh.instance_count == 6 and show.cast._things.multimesh.instance_count == 3,
			"missing workers, rail or digger arms")
	scenes._wake(show)
	var arm := show.cast.at("red_arm")
	var before := show.cast._lean[show.cast._ids["red_arm"]]
	show.cast.pose(2.0)
	_expect(arm.is_finite() and not is_equal_approx(show.cast._lean[show.cast._ids["red_arm"]], before), "arm stays fixed")
	var ducks := {}
	for frame in int(show.cast.spec["loop"] / DT):
		show.cast.pose(DT)
		for i in 5:
			var id := "watch%d" % (i + 1)
			if show.cast._pose[show.cast._ids[id]] == SceneProps.POSES["down"]:
				ducks[id] = true
	_expect(ducks.size() == 5, "the watchers do not all duck")
	site.queue_free()
	scenes.queue_free()
	await process_frame


func _drive(data: Dictionary) -> void:
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 165.0
	cam.look_at_from_position(Vector3(-2102, 140, -904), Vector3(-2081, 0, -912))
	var town := Traffic.new()
	root.add_child(town)
	town.set_process(false)
	town.set_physics_process(false)
	town.spawning = false
	town.player_pos = Vector3(-2098, 0, -939)
	town.player_on_road = false
	Models.rich_road = false
	await town.setup(graph, map, cam, data)
	var trams := Trams.new()
	root.add_child(trams)
	trams.set_process(false)
	trams.player_on_road = false
	await trams.setup(graph, map, data)
	town.trams = trams
	trams.traffic = town
	# Run both live tracks beside the site, with real stops, light phases and road conflicts.
	var tracks: Array[Trams.Tram] = [trams.trams[0], trams.trams[1]]
	trams.trams = tracks.duplicate()
	for i in tracks.size():
		var tram := tracks[i]
		var way := graph.direction(edge, Site.START) * (1.0 if i == 0 else -1.0)
		var at := graph.point_at(edge, -4.0 if i == 0 else 95.0, Site.TRACK_OFF - 5.5)
		var moved := trams.place_near(tram, at, 25.0, way, 7.0)
		_expect(moved, "could not seed nearby tram")
	# Feed both available lanes continuously just beyond the box. A third feed takes the
	# right turn from east Solidarności, where the old connector landed in lane 2.
	var approach := 3210
	_expect(graph.e_b[approach] == graph.e_a[edge], "busy approach moved")
	var next := 0
	var active: Dictionary[Traffic.Driver, float] = {}
	var tram_start := PackedVector2Array([tracks[0].mid, tracks[1].mid])
	var tram_pass := PackedByteArray([0, 0])
	for tick in 100 * 60:
		if tick % 50 == 0 and next < CAR_COUNT + BUS_COUNT:
			for stream in 3:
				var e := approach if stream == 2 else edge
				var lane := mini(stream, 1)
				var s := graph.e_s0[e] + 5.0
				if next >= CAR_COUNT + BUS_COUNT or not town.lane_free(e, lane, s - 9.0, s + 9.0, 0.0):
					continue
				var bus := next == 7 or next == 20
				var driver := town.add_bus(e, lane, s) if bus else town.add_car(e, lane, s, 0, Color.WHITE)
				if driver != null:
					if stream == 2:
						town.turn_next(driver, edge)
					driver.v = 6.0
					active[driver] = 0.0
					next += 1
		town._process(DT)
		trams._process(DT)
		peak_cars = maxi(peak_cars, active.size())
		for driver in active.keys():
			if not driver.active:
				_expect(false, "driver despawned before passing")
				active.erase(driver)
			elif driver.edge == edge and not driver.in_conn:
				if driver.s >= Site.END + 8.0:
					if driver.kind == Traffic.Kind.BUS:
						completed.y += 1
					else:
						completed.x += 1
					town.remove(driver)
					active.erase(driver)
					continue
				var p := Vector2(driver.pos.x, driver.pos.z)
				_expect(not _inside(p), "traffic entered the site")
				if driver.s >= Site.START - 6.0:
					active[driver] = active[driver] + DT if driver.v < 0.3 else 0.0
					longest_stop = maxf(longest_stop, active[driver])
		for i in tracks.size():
			var station := graph.project(edge, tracks[i].mid)
			var origin := graph.project(edge, tram_start[i])
			if (i == 0 and origin < Site.START and station >= Site.END) \
					or (i == 1 and origin > Site.END and station <= Site.START):
				tram_pass[i] = 1
		if next == CAR_COUNT + BUS_COUNT and active.is_empty() and tram_pass[0] + tram_pass[1] == 2:
			break
		if tick % 120 == 0:
			await process_frame
	completed.z = tram_pass[0] + tram_pass[1]
	_expect(completed.x == CAR_COUNT and completed.y == BUS_COUNT, "passed %d cars and %d buses, of %d dispatches" % [completed.x, completed.y, next])
	_expect(completed.z == 2, "live trams did not pass")
	_expect(peak_cars >= 8, "only %d vehicles at peak load" % peak_cars)
	_expect(longest_stop <= 20.0, "a car stopped for %.2f s at the site" % longest_stop)
	town.trams = null
	trams.queue_free()
	_merge(town)
	town.queue_free()
	cam.queue_free()
	await process_frame

## An incumbent on an ending lane uses the actual signal, gap reservation and steering.
## Install a test interval on a long clear exit after dispatch so the driver is still in that lane.
func _merge(town: Traffic) -> void:
	var e := 1440
	var k := graph.e_lanes[e] - 1
	var driver := town.add_car(e, k, 47.0, 0, Color.WHITE)
	if driver == null:
		_expect(false, "could not dispatch the merge case")
		return
	_expect(driver.lane == k and graph.close_lane(e, k, 89.0, 103.0), "could not set up an ending lane")
	driver.v = 6.0
	var signalled := false
	for tick in 16 * 60:
		town._process(DT)
		signalled = signalled or driver.move_reservation >= 0
		if not driver.active or driver.s > 94.0:
			break
	_expect(signalled and driver.edge == e and driver.lane == k - 1 and driver.s > 94.0,
			"incumbent did not merge around the ending lane (reservation %s, edge %d, lane %d, s %.1f)" %
			[signalled, driver.edge, driver.lane, driver.s])
	town.remove(driver)
