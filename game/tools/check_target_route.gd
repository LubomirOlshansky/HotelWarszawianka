extends SceneTree
## The road route to the active target (target_route.gd, TD-13 step 4) on the real lane graph
## (map/centrum.json) with the HUD stand-in (fakes.gd Hud) and the real marker registry:
##   1. no target, no route and no search;
##   2. a target across the centre: one search, the route on the HUD under the owner "target" in the
##      target's colour, from the car's lane to the target, by road (longer than the straight line,
##      no jump over 250 m);
##   3. many frames on one goal: no second search (the line is only walked again);
##   4. a goal that moves: under REGOAL_M no search, over it only once REGOAL_S have passed;
##   5. another owner's route (a delivery's) wins, and the target's comes back when it goes;
##   6. in the air, without a target, or with a goal far from every road: no route;
##   7. a tracked place (the full map's track, map_track.gd: the quest pin is the registry's TARGET mark
##      main.gd `_put_target` puts): the route follows it in its colour, goes when it is untracked and
##      comes to the next place tracked, with a search each.
## Usage: godot --headless --path game --script res://tools/check_target_route.gd

const LaneGraph := preload("res://scripts/lane_graph.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const RouteAhead := preload("res://scripts/route_ahead.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const RouteLine := preload("res://scripts/route_line.gd")
const RouteTrack := preload("res://scripts/route_track.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const MapTrack := preload("res://scripts/map_track.gd")
const Fakes := preload("res://tools/fakes.gd")

var problems: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _run() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		print("check_target_route: FAIL (no map/centrum.json)")
		quit(1)
		return
	var map := Fakes.FlatMap.new()
	map.roof_level = -INF
	root.add_child(map)
	var graph := LaneGraph.new(data["graph"], map)
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var markers: MapMarkers = hud.markers
	var tr := TargetRoute.new(hud, graph)
	var cam := Camera3D.new()
	root.add_child(cam)
	for projection: int in [Camera3D.PROJECTION_ORTHOGONAL, Camera3D.PROJECTION_PERSPECTIVE]:
		cam.projection = projection
		_expect(tr._entrance_on_screen(Vector3.BACK * 10.0, cam) == Vector2.INF,
				"an entrance behind either projection cannot appear over the road")
	cam.free()
	# The car and the goal: two lane points of the drivable network about a kilometre apart.
	var car_hit := graph.snap(Vector2(-300, 0), 200.0, Vector2.ZERO, true)
	var goal_hit := graph.snap(Vector2(500, 300), 200.0, Vector2.ZERO, true)
	if car_hit.is_empty() or goal_hit.is_empty():
		print("check_target_route: FAIL (no lane near the test points)")
		quit(1)
		return
	var car: Vector2 = graph.point_at(int(car_hit[0]), float(car_hit[2]))
	var goal: Vector2 = graph.point_at(int(goal_hit[0]), float(goal_hit[2])) + Vector2(6, 0)  # a door beside the road
	hud.car_at = car
	hud.heading = (graph.point_at(int(car_hit[0]), float(car_hit[2]) + 1.0) - car).normalized()
	# 1.
	_frames(tr, 5)
	_expect(hud.route.is_empty() and tr.searches == 0, "no target: no route, no search")
	# 2.
	markers.set_target(goal, Color.ORANGE, "moving test target", true)
	_expect(TargetRoute.display_metres(tr.leg(), goal, 265) == 265, "pending road uses proximity")
	var measured := {"id": 7, "goal": goal, "left": 342.6}
	_expect(TargetRoute.display_metres(measured, goal, 265) == 343, "one rounded road distance for the door")
	_expect(TargetRoute.display_metres(measured, car, 265) == 265, "wrong destination uses proximity")
	for invalid: Dictionary in [{}, {"id": 0, "goal": goal, "left": 343.0}]:
		_expect(TargetRoute.display_metres(invalid, goal, 265) == 265, "unmeasured leg uses proximity")
	for left: float in [-1.0, NAN, INF, 0.0]:
		measured.left = left
		_expect(TargetRoute.display_metres(measured, goal, 265) == 265, "invalid or incomplete road uses proximity")
	var t0 := Time.get_ticks_usec()
	_frames(tr, 1)
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	var pts := hud.route
	_expect(tr.searches == 1, "a new target: one search (%d)" % tr.searches)
	_expect(pts.size() >= 3 and hud.route_owner == TargetRoute.OWNER and hud.route_colour == Color.ORANGE,
			"the route on the HUD under \"target\" in the target's colour (%d points, %s)" % [pts.size(), hud.route_owner])
	var length := 0.0
	var step := 0.0
	for k in pts.size() - 1:
		length += pts[k].distance_to(pts[k + 1])
		step = maxf(step, pts[k].distance_to(pts[k + 1]))
	if pts.size() >= 2:
		_expect(pts[0].distance_to(car) < 1.0 and pts[pts.size() - 1] == goal, "from the car's lane (%.1f m) to the target" % pts[0].distance_to(car))
	_expect(length >= car.distance_to(goal) and step < 250.0, "by road: %.0f m against %.0f m straight, longest step %.0f m" % [length, car.distance_to(goal), step])
	# 3.
	var set_before: int = hud.routes_set
	_frames(tr, 300)
	_expect(tr.searches == 1, "300 frames on one goal: still one search (%d)" % tr.searches)
	_expect(hud.routes_set - set_before >= 3 and hud.routes_set - set_before <= 6, "the line walked again about once a second (%d in 5 s)" % (hud.routes_set - set_before))
	# 4.
	markers.set_target(goal + Vector2(20, 0), Color.ORANGE, "moving test target", true)
	_expect(TargetRoute.display_metres(tr.leg(), goal + Vector2(20, 0), 265) == 265, "no previous metres after a goal change")
	_frames(tr, 240)
	_expect(tr.searches == 1, "a goal moved %d m: no new search" % 20)
	markers.set_target(goal + Vector2(0, 70), Color.ORANGE, "moving test target", true)
	_frames(tr, 1)
	var early := tr.searches
	_frames(tr, 100)
	_expect(early == 2 and tr.searches == 2, "a goal moved 70 m after 4 s: one search at once, then none (%d, %d)" % [early, tr.searches])
	markers.set_target(goal + Vector2(0, 140), Color.ORANGE, "moving test target", true)
	_frames(tr, 60)
	_expect(tr.searches == 2, "moved again within REGOAL_S: no search yet (%d)" % tr.searches)
	_frames(tr, 150)
	_expect(tr.searches == 3, "after REGOAL_S: one more (%d)" % tr.searches)
	var nearby := markers.target() + Vector2(2, 0)
	var old_route := hud.route
	markers.set_target(nearby, Color.BLUE, "different target just beside the last one")
	_expect(TargetRoute.display_metres(tr.leg(), nearby, 265) == 265, "no previous metres after a goal change")
	_frames(tr, 1)
	_expect(tr.searches == 4 and hud.route != old_route and hud.route_colour == Color.BLUE and hud.route[-1] == nearby,
			"a different nearby target discards the old geometry and searches immediately")
	# 5.
	var activity_ids := hud.route_ids
	hud.set_minimap_route(hud.route, Color.RED, "jobs", activity_ids, markers.target_generation)
	_frames(tr, 1)
	_expect(tr.shown_route() == hud.route and tr.shown_ids() == activity_ids and activity_ids.size() == hud.route.size(),
			"the current activity leg supplies its points and lane ids")
	var stale_generation := markers.target_generation
	var next_goal := nearby + Vector2(2, 0)
	markers.set_target(next_goal, Color.BLUE, "next activity leg close to the previous door")
	_expect(float(tr.leg().left) < 0.0, "a new leg has no old road distance even before the guide ticks")
	_frames(tr, 1)
	_expect(hud.route_owner == TargetRoute.OWNER and not hud.route.is_empty() and hud.route[-1] == next_goal,
			"a stale activity route with a nearby endpoint yields immediately")
	hud.set_minimap_route(PackedVector2Array([car, car + Vector2(50, 0)]), Color.RED, "jobs", PackedInt32Array(), stale_generation)
	_frames(tr, 1)
	_expect(hud.route_owner == TargetRoute.OWNER and not tr.shown_route().is_empty(),
			"a stale distant route cannot suppress a replacement search")
	# 6.
	hud.flying = true
	_frames(tr, 2)
	_expect(hud.route.is_empty(), "in the air: no road route")
	hud.flying = false
	_frames(tr, 70)
	_expect(hud.route_owner == TargetRoute.OWNER, "back on the road: the route again")
	markers.set_target(Vector2.INF, Color.WHITE)
	_frames(tr, 2)
	_expect(hud.route.is_empty(), "the target gone: the route gone")
	var n := tr.searches
	markers.set_target(Vector2(90000, 90000), Color.ORANGE)
	_frames(tr, 300)
	_expect(hud.route.is_empty() and tr.searches == n, "a goal far from every road: no route, no search")
	# R17-G2: a pin republished every frame at a height a 32-bit float cannot hold stays one leg
	markers.set_target(Vector2(300, 200), Color.ORANGE, "track:1", false, true, 12.345678901234)
	var gen := markers.target_generation
	for _i in 100:
		markers.set_target(Vector2(300, 200), Color.ORANGE, "track:1", false, true, 12.345678901234)
	_expect(markers.target_generation == gen, "the same pin republished at a non-float height: one generation")
	# 7.
	var pin := MapTrack.entry_of("garage", goal)
	var n7 := tr.searches
	markers.set_target(pin["at"], pin["colour"])  # the tracked pin, as `_put_target` puts it
	_frames(tr, 2)
	_expect(tr.searches == n7 + 1 and hud.route.size() >= 3 and hud.route_colour == pin["colour"] and hud.route[hud.route.size() - 1] == goal,
			"a tracked place: the route to it in its colour (%d points, %d searches)" % [hud.route.size(), tr.searches - n7])
	markers.set_target(Vector2.INF, Color.WHITE)  # untracked
	_frames(tr, 2)
	_expect(hud.route.is_empty(), "untracked: the route is gone")
	var other := graph.point_at(int(car_hit[0]), float(car_hit[2]) + 60.0) + Vector2(6, 0)
	markers.set_target(other, pin["colour"])
	_frames(tr, 2)
	_expect(tr.searches == n7 + 2 and hud.route.size() >= 2, "the next place tracked: a new search and its route (%d)" % (tr.searches - n7))
	# A tow beyond the tracked place flips the aim while the road line is replanned.
	tr.line_clear = func(_from: Vector2, _to: Vector2) -> bool: return true
	hud.car_at = other - Vector2(0, 24)
	_frames(tr, 90)
	hud.car_at = other + Vector2(0, 24)
	_frames(tr, 1)
	var want := (other - hud.car_at).normalized()
	_expect(tr.straight and tr.arrow_way.dot(want) > 0.999,
			"C15: the guide arrow slews after a tow instead of snapping to its new heading")
	_missed_turn(map)
	_bridge_goal(data)
	_boar_start(data, car, hud.heading)
	_interior_change(graph)
	tr.free()
	hud.queue_free()
	map.queue_free()
	if problems.is_empty():
		print("check_target_route: OK (route %.0f m by road for %.0f m straight, %d points, first frame %.1f ms with the search)"
				% [length, car.distance_to(goal), pts.size(), ms])
		quit(0)
	else:
		for p: String in problems.slice(0, 30):
			print("FAIL: " + p)
		print("check_target_route: FAIL (%d problems)" % problems.size())
		quit(1)


## `n` frames of 1/60 s.
func _frames(tr: Node, n: int) -> void:
	for i in n:
		tr.call("tick", 1.0 / 60.0)


## A 20 m wrong turn is enough to show a provisional route, below the accepted-route threshold.
func _missed_turn(map: Node3D) -> void:
	var data := {"nodes": [0, 0, 100, 0, 100, 150, 200, 0, 200, 150, 100, 200], "scc": [1, 1, 1, 1, 1, 1],
		"ctrl": [], "poles": [], "portals": [], "edges": []}
	for ends: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(1, 3), Vector2i(3, 4), Vector2i(4, 2), Vector2i(2, 5)]:
		var a := ends.x * 2
		var b := ends.y * 2
		var p: Array = data["nodes"]
		(data["edges"] as Array).append({"a": ends.x, "b": ends.y, "p": [p[a], p[a + 1], p[b], p[b + 1]],
				"k": "primary", "n": 1, "lw": 3.2, "o": 0.0, "v": 15.0, "s0": 0.0,
				"s1": Vector2(p[a], p[a + 1]).distance_to(Vector2(p[b], p[b + 1]))})
	var graph := LaneGraph.new(data, map)
	var hud := Fakes.Hud.new()
	var tr := TargetRoute.new(hud, graph)
	hud.car_at = Vector2(90, 0)
	hud.heading = Vector2.RIGHT
	hud.markers.set_target(Vector2(100, 180), Color.ORANGE)
	tr.tick(0.05)
	var before := hud.route
	var original := tr.route_snapshot()
	for x in range(91, 124):
		hud.car_at = Vector2(x, 0)
		tr.tick(0.05)
	_expect(tr.replans == 0 and hud.route != before and tr.shown_route() == hud.route and tr.shown_ids() == hud.route_ids,
			"a missed turn publishes the provisional walk to the slot without accepting a reroute yet")
	var shown := tr.route_snapshot()
	_expect(tr._shown == tr._alt and shown.get("edges", PackedInt32Array()) == tr._alt.ids.slice(tr._alt.seg, tr._alt.cum.bsearch(tr._alt.along + RouteAhead.MAX_DISTANCE) + 1),
			"the route snapshot uses the displayed alternate track")
	_expect(shown.get("generation") == original.get("generation")
			and not tr.route_snapshot_valid(original["generation"], original["revision"]),
			"rerouting the same destination invalidates its previous preparation")
	var req := RouteAhead.Request.new()
	var player := Vector3(hud.car_at.x, 0, hud.car_at.y)
	var matching := RouteAhead.candidates(graph, shown, player, Vector2.RIGHT, 8.0, req)
	_expect(not matching.is_empty() and matching[0]["edge"] == 2
			and matching[0]["arrival"] >= req.arrival.x and matching[0]["arrival"] <= req.arrival.y
			and matching[0]["route_revision"] == shown["revision"],
			"lookahead must sample the provisional road in the requested arrival window")
	graph.e_off0[2] = 2.0
	req.arrival.y = 9.0
	req.route_distance = 1.0
	_expect(RouteAhead.candidates(graph, shown, player, Vector2.RIGHT, 8.0, req).is_empty(),
			"the candidate lane itself must be within the requested distance of the shown path")
	req.arrival.y = 12.0
	req.route_distance = 12.0
	graph.e_off0[2] = 0.0
	graph.e_shut[2] = graph.project(2, hud.car_at) + 12.0
	_expect(RouteAhead.candidates(graph, shown, player, Vector2.RIGHT, 8.0, req).is_empty()
			and RouteAhead.candidates(graph, {}, player, Vector2.RIGHT, 8.0, req).is_empty(),
			"guided and free lookahead both stop at barriers")
	graph.e_shut[2] = INF
	_expect(RouteAhead.candidates(graph, {}, player + Vector3.UP * 20.0, Vector2.RIGHT, 8.0, req).is_empty(),
			"free lookahead must start on the driver's road level")
	var walking := RouteTrack.new(graph)
	walking.set_route(PackedVector2Array([Vector2(125, 0), Vector2(200, 0), Vector2(200, 150)]),
			PackedInt32Array([2, 2, 3]))
	var walking_revision := walking.revision
	walking.set_route(PackedVector2Array([Vector2(150, 0), Vector2(200, 0), Vector2(200, 150)]),
			PackedInt32Array([2, 2, 3]), true)
	_expect(walking.revision == walking_revision, "advancing along an unchanged provisional path keeps its revision")
	var slot := RouteTrack.new(graph)
	slot.set_route(hud.route, hud.route_ids)
	slot.project(hud.car_at)
	_expect(tr.guide.x > hud.car_at.x and is_equal_approx(tr.road_m, slot.total() - slot.along),
			"the arrow aims along the new road and the trip metres come from the slot's walk")
	var goal := hud.markers.destination
	hud.car_at = Vector2(90, 0)
	var authored := PackedVector2Array([Vector2(90, 0), Vector2(100, 0), Vector2(100, 150), goal])
	var corner := RouteTrack.new(graph)
	corner.set_route(authored, PackedInt32Array())
	corner.project(Vector2(108, 0))
	_expect(corner.seg == 0 and tr._leaving(corner, Vector2.RIGHT),
			"a projection tied at the corner reads the outgoing road for a missed turn")
	hud.set_minimap_route(authored, Color.RED, "ride", PackedInt32Array(), hud.markers.target_generation,
			Vector3.INF, "", true)
	tr.tick(0.05)
	for x in range(91, 124):
		hud.car_at = Vector2(x, 0)
		tr.tick(0.05)
	_expect(hud.route_owner == TargetRoute.OWNER and tr.guide.x > hud.car_at.x and tr.road_m > 0.0,
			"an ordinary ride replans when the car misses the turn")
	hud.set_minimap_route(authored, Color.RED, "gps waypoint", PackedInt32Array(), hud.markers.target_generation)
	tr.tick(0.05)
	_expect(hud.route_owner == "gps waypoint" and tr.shown_route() == authored,
			"an intentional GPS waypoint keeps its authored line")
	var prior := tr.route_snapshot()
	hud.markers.set_target(goal, Color.RED, "new_generation", true)
	_expect(not tr.route_snapshot_valid(prior["generation"], prior["revision"]),
			"a new target at the same coordinates invalidates the old preparation before the next route tick")
	tr.free()
	hud.free()


## Beneath the Trasa and its bridge approaches, find a real lane crossing where the flat snap
## would choose the deck over the ground road just beside it.
func _bridge_goal(data: Dictionary) -> void:
	var map := MapBuilder.new()
	map._setup(data, ShaderMaterial.new(), ShaderMaterial.new())
	var graph := LaneGraph.new(data["graph"], map)
	var at := Vector2.INF
	var lower: Array = []
	var level := 0.0
	for crossing: Vector2 in [Vector2(847.4, 1330.5), Vector2(790.5, 1349.8), Vector2(1356.0, 1068.9), Vector2(822.4, -85.5)]:
		for offset in range(-8, 9, 2):
			var p := crossing + Vector2(offset, 0)
			var flat := graph.snap(p, 15.0, Vector2.ZERO, true)
			if flat.is_empty() or graph.e_dk[int(flat[0])] < 0:
				continue
			level = map.terrain_height(p.x, p.y)
			lower = graph.snap(p, 15.0, Vector2.ZERO, true, false, false, false, level)
			if not lower.is_empty() and graph.e_dk[int(lower[0])] < 0:
				at = p
				break
		if at.is_finite():
			break
	_expect(at.is_finite(), "the Warsaw lane graph supplies a ground-road target that a flat snap puts on a bridge")
	if at.is_finite():
		var hud := Fakes.Hud.new()
		var e := int(lower[0])
		var s := maxf(0.0, float(lower[2]) - 12.0)
		hud.car_at = graph.point_at(e, s)
		hud.heading = graph.direction(e, s)
		var tr := TargetRoute.new(hud, graph, func() -> Vector3: return Vector3(at.x, level, at.y))
		var origin := tr._line.snap_car(at, Vector2.ZERO, level)
		_expect(not origin.is_empty() and graph.e_dk[int(origin[0])] < 0,
				"a route starting beneath the deck snaps to the ground lane")
		hud.markers.set_target(at, Color.ORANGE, "under a bridge", false, true, level)
		tr.tick(0.05)
		var goal_edge := tr._line._e
		_expect(goal_edge >= 0 and graph.e_dk[goal_edge] < 0 \
				and absf(graph.height(goal_edge, tr._line._s) - level) <= LaneGraph.ROAD_LEVEL_GAP,
				"a target under the Warsaw bridge searches to the lower road at %s" % at)
		tr.free()
		hud.free()
	map.free()


func _boar_start(data: Dictionary, car: Vector2, heading: Vector2) -> void:
	var map := MapBuilder.new()
	map._setup(data, ShaderMaterial.new(), ShaderMaterial.new())
	var graph := LaneGraph.new(data["graph"], map)
	var place: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/boar_rush.json"))
	var at := Vector2(place["start"][0], place["start"][1])
	var level := map.terrain_height(at.x, at.y)
	var hud := Fakes.Hud.new()
	hud.car_at = car
	hud.heading = heading
	var tr := TargetRoute.new(hud, graph)
	hud.markers.set_target(at, Color.ORANGE, "track:1", false, true, level, true)
	tr.tick(0.05)
	var route := tr.shown_route()
	var nearest := INF
	for q: Vector2 in graph.pts:
		nearest = minf(nearest, q.distance_to(at))
	var end := route[-1] if not route.is_empty() else Vector2.INF
	_expect(route.size() >= 2 and tr.road_m > 0.0 and absf(end.distance_to(at) - nearest) < 8.0 and end.distance_to(at) > TargetRoute.SNAP_M
			and hud.markers.target() == at, "the boar START route ends on the nearest lane and keeps its pin (%d points, end %s)" % [route.size(), end])
	if end.is_finite():
		print("check_target_route: boar START %.0f m by road, nearest lane %.0f m from the pin" % [tr.road_m, end.distance_to(at)])
	var searches := tr.searches
	hud.markers.set_target(at, Color.ORANGE, "boar herd", true, true, level, true, false)
	_frames(tr, 3)
	_expect(tr.searches == searches and hud.route.is_empty() and tr.guide_point() == Vector3.INF
			and tr.road_m < 0.0 and hud.markers.target() == at,
			"the herd keeps its pin but drops the road, turn arrow and road distance")

	# However the round ends, the car stands in a lane, its nose along the traffic: the start is 155 m from a street.
	var out := Vector2(place["exit"][0], place["exit"][1])
	var way := (Vector2(place["exit_toward"][0], place["exit_toward"][1]) - out).normalized()
	var hit: Array = graph.snap(out, 10.0, way, true, true)
	_expect(not hit.is_empty(), "the boar round leaves the car by a lane")
	if not hit.is_empty():
		var lies := graph.point_at(hit[0], hit[2], graph.lane_offset(hit[0], hit[1])).distance_to(out)
		_expect(lies < 1.0, "the boar round leaves the car in its lane, %.1f m off it" % lies)

	tr.free()
	hud.free()
	map.free()


## Identical ends and count can still describe a different road or lane.
func _interior_change(graph: LaneGraph) -> void:
	var track := RouteTrack.new(graph)
	var route := PackedVector2Array([Vector2.ZERO, Vector2(50, 0), Vector2(100, 0)])
	track.set_route(route, PackedInt32Array())
	route[1] = Vector2(50, 50)
	track.set_route(route, PackedInt32Array())
	_expect(track.total() > 140.0 and track.turns.size() == 1, "changing only an interior point rebuilds distances and turns")
	var ids := PackedInt32Array([0, 0, 0])
	track.set_route(route, ids)
	ids[1] = 1
	track.set_route(route, ids)
	_expect(track.ids == ids, "changing only the lane ids also rebuilds the track")
