extends SceneTree
## The road arrow (F 2026-12-03, target_route.gd `guide_point`): drives legs of the real lane graph
## (map/centrum.json) with the HUD stand-in (fakes.gd Hud), the real marker registry and the real
## target route, a simulated car on the lanes that picks its way at each junction, and the buildings'
## footprints as the "clear line" test. F's legs: Rondo ONZ's corner to Kebab u Kemala's kerb (the
## Tajny klient leg), the Palm to Kemal, the Palm to Klub DESKA (the island goal by Most
## Łazienkowski). Drivers (the arrow-driver brief, 2026-12-03):
##   follower  takes, at each junction, the way the arrow points (and drives straight at the goal
##             when the arrow does: the last stretch, an island);
##   shortcut  takes another way than the arrow at 3 junctions and cuts once across open ground;
##   stubborn  ignores the arrow for 20 s (random ways), then follows it.
## Each run passes when the car arrives within MAX_S, the arrow flipped (over 90° within 2 s) at most
## MAX_FLIPS times, there was no stall over STALL_S caused by the arrow (no guide, or the car going
## round one edge again and again), the guide point stood near a lane (LANE_SHARE of its samples),
## and the arrow pointed across a building at most BLOCK_SHARE of the time (the straight arrow's share
## is printed beside it). The follower on F's leg also sees at least one turn hint with a street name
## before a turn, and none while off the route.
## Usage: godot --headless --path game --script res://tools/check_road_arrow.gd

const LaneGraph := preload("res://scripts/lane_graph.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const RouteLine := preload("res://scripts/route_line.gd")
const RouteTrack := preload("res://scripts/route_track.gd")
const TurnMark := preload("res://scripts/turn_mark.gd")
const Access := preload("res://scripts/access.gd")
const Fakes := preload("res://tools/fakes.gd")
const Jobs := preload("res://scripts/jobs.gd")

const DT := 1.0 / 20.0
const SPEED := 12.0
const OFFROAD_SPEED := 7.0
const ARRIVE_M := 25.0
const MAX_S := 900.0
const MAX_FLIPS := 2
const STALL_S := 3.0
const LANE_SHARE := 0.95
const BLOCK_SHARE := 0.25
const CELL := 32.0

const ONZ := Vector2(-1738, 111)
const KEMAL := Vector2(-1642, 765)
const PALM := Vector2(-214, 238)
const DESKA := Vector2(1474, 985)

## A shallow slope lets the entrance check distinguish lane height from a flat marker.
class RoadMap extends Fakes.FlatMap:
	func terrain_height(x: float, _z: float) -> float:
		return 4.0 + x * 0.001


class GuideHud extends Fakes.Hud:
	var turn_m := -1.0
	var trip_m := -1.0
	var exit_hint := 0
	var junction := Vector2.INF
	var lane_near := false

	func turn_entrance_enabled() -> bool:
		return true

	func set_guide(ok: bool, _dir: Vector2, _on_route: bool, road_m: float, _side: int, _then: int, _street: String, exit: int, _dt: float, _jump := false, distance: float = -1.0, _car_screen := Vector2.INF, near_lane := false, turn_at := Vector2.INF, _generation := -1, _roof := Vector2.INF, _inside := false) -> void:
		turn_m = distance if ok else -1.0
		trip_m = road_m if ok else -1.0
		exit_hint = exit if ok else 0
		junction = turn_at
		lane_near = near_lane

var problems: Array[String] = []
var graph: LaneGraph
## The buildings' footprints and a grid of them (cell key -> indices).
var shapes: Array[PackedVector2Array] = []
var cells := {}
var rng := RandomNumberGenerator.new()
var _entrance_sides := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_reverse_heading()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		print("check_road_arrow: FAIL (no map/centrum.json)")
		quit(1)
		return
	var map := RoadMap.new()
	map.roof_level = -INF
	root.add_child(map)
	graph = LaneGraph.new(data["graph"], map)
	_footprints(data["buildings"])
	_hint_timing(6.0)
	_hint_timing(20.0)
	_hint_timing(40.0)
	_roundabout_exit()
	_pavilion_turn(data["pois"])
	_offroad_connector()
	_blocked_tail()
	rng.seed = 20261203
	var runs := [["onz-kemal", ONZ, KEMAL, "follower"], ["onz-kemal", ONZ, KEMAL, "shortcut"], ["onz-kemal", ONZ, KEMAL, "stubborn"],
			["palm-kemal", PALM, KEMAL, "follower"], ["palm-deska", PALM, DESKA, "follower"], ["palm-kemal", PALM, KEMAL, "shortcut"]]
	# Guard (13 Dec): the arrow's off-route slew over the flip window must stay under the flip
	# threshold with its margin, or a calm wanted turn counts as a flip by float rounding (CI only).
	var slew_deg := rad_to_deg(TargetRoute.SLEW_OFF * TargetRoute.FLIP_S)
	_expect(slew_deg <= TargetRoute.FLIP_DEG + TargetRoute.FLIP_MARGIN_DEG * 0.5,
			"the off-route slew (%.1f° in %.1f s) stays clear of the flip threshold" % [slew_deg, TargetRoute.FLIP_S])
	var lines: Array[String] = []
	for r: Array in runs:
		lines.append(_drive(r[0], r[1], r[2], r[3]))
	_expect(_entrance_sides.has(-1) and _entrance_sides.has(1), "onz-kemal supplies both a road-backed left and right turn")
	for l in lines:
		print("check_road_arrow: " + l)
	map.queue_free()
	if problems.is_empty():
		print("check_road_arrow: OK (%d runs)" % runs.size())
		quit(0)
	else:
		for p in problems:
			print("check_road_arrow: PROBLEM %s" % p)
		print("check_road_arrow: FAIL (%d problems; first: %s)" % [problems.size(), problems[0]])
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


## A smoothed travel heading must converge when the car reverses along the same axis.
func _reverse_heading() -> void:
	var hud := Fakes.Hud.new()
	var tr := TargetRoute.new(hud)
	hud.heading = Vector2.RIGHT
	tr._car_tick(0.1)
	for i in 8:
		hud.car_at += Vector2.RIGHT
		tr._car_tick(0.1)
	for i in 8:
		hud.car_at += Vector2.LEFT
		tr._car_tick(0.1)
	_expect(tr._heading().dot(Vector2.LEFT) > 0.9, "reversing on the same axis changes the travel heading")
	hud.car_at += Vector2.DOWN * 300.0
	tr._car_tick(0.1)
	hud.car_at += Vector2.DOWN
	tr._car_tick(0.1)
	_expect(tr._heading().dot(Vector2.DOWN) > 0.9, "a tow clears the old travel direction")
	tr.free()
	hud.free()


## The hint starts within one simulation step of its speed-scaled range, then reaches zero and
## expires 8 m beyond the corner. The trip still has 200 m to go at that corner.
func _hint_timing(speed: float) -> void:
	var hud := GuideHud.new()
	var tr := TargetRoute.new(hud, graph, Callable(), _screen)
	var bend := Vector2(120, -30)
	var corner := Vector2(200, 0)
	var goal := Vector2(200, 200)
	var approach := bend.length() + bend.distance_to(corner)
	hud.heading = bend.normalized()
	hud.markers.set_target(goal, Color.ORANGE)
	hud.set_minimap_route(PackedVector2Array([Vector2.ZERO, bend, corner, goal]), Color.RED, "jobs")
	var first := -1.0
	var first_straight := 0.0
	var previous := INF
	var decreasing := true
	var s := 0.0
	while s < approach:
		hud.car_at = bend.normalized() * s if s < bend.length() else bend.move_toward(corner, s - bend.length())
		tr.tick(DT)
		if hud.turn_m >= 0.0:
			if first < 0.0:
				first = hud.turn_m
				first_straight = hud.car_at.distance_to(corner)
			decreasing = decreasing and hud.turn_m < previous
			previous = hud.turn_m
		s += speed * DT
	var want := clampf(speed * TargetRoute.HINT_S, TargetRoute.HINT_MIN, TargetRoute.HINT_MAX)
	_expect(absf(first - want) <= speed * DT + 1.0 and decreasing,
			"at %.0f m/s the hint counts down from %.1f m (want %.0f m)" % [speed, first, want])
	if speed >= TargetRoute.HINT_MAX / TargetRoute.HINT_S:
		_expect(first > first_straight + 1.0, "the hint measures the bend in the approach as road distance")
	hud.car_at = corner
	tr.tick(DT)
	_expect(absf(hud.turn_m) < 0.01 and is_equal_approx(hud.trip_m, 200.0) and tr.next_turn().get("at") == corner,
			"the junction's turn metres reach zero while the trip still has road left")
	hud.heading = Vector2.DOWN
	for metres: float in [7.0, 9.0]:
		hud.car_at = corner + Vector2(0, metres)
		tr.tick(1.0)
		_expect(hud.turn_m == (0.0 if metres == 7.0 else -1.0), "the hint expires 8 m beyond the junction (at %.0f m)" % metres)
		_expect(hud.junction == (corner if metres == 7.0 else Vector2.INF),
				"the HUD gets the turn's junction until the car clears 8 m past it")
	tr.free()
	hud.free()


## An activity redraws its route from each new ring position. Once on the ring, each suffix
## must keep the number of the exit announced at entry, even after passing earlier exits.
func _roundabout_exit() -> void:
	var from := graph.snap(ONZ, 80.0, Vector2.ZERO, true)
	var hud := GuideHud.new()
	var tr := _lens_guide(hud)
	hud.car_at = graph.point_at(int(from[0]), float(from[2]))
	hud.heading = graph.direction(int(from[0]), float(from[2]))
	hud.markers.set_target(KEMAL, Color.ORANGE)
	tr.line_clear = _clear
	tr.tick(DT)
	var route := tr.shown_route()
	var ids := tr.shown_ids()
	var track := RouteTrack.new(graph)
	track.set_route(route, ids)
	var first := track.next_turn()
	_expect(first >= 0 and tr.next_turn().get("exit", 0) > 1, "Rondo ONZ has an original exit number greater than one")
	if first >= 0:
		var ring: Dictionary = track.turns[first]
		var number := int(ring["exit"])
		var entry: Vector2 = ring["junction"]
		var entrance: Vector3 = tr.next_turn().get("entrance", Vector3.INF)
		_check_entrance(track, ring, entrance, "onz-kemal roundabout exit")
		hud.set_minimap_route(route, Color.RED, "jobs", ids)
		tr.tick(DT)
		var paint := _check_mark(tr, "Rondo ONZ")
		var stable := hud.exit_hint == number
		var stable_paint := paint != null
		for k in range(int(ring["first"]) + 1, int(ring["i"])):
			if route[k].distance_to(route[k + 1]) < 0.01:
				continue
			hud.car_at = route[k]
			hud.heading = (route[k + 1] - route[k]).normalized()
			if k == int(ring["first"]) + 1:
				# Trim first, then let the activity supply its own refreshed suffix.
				tr._shown.project(hud.car_at.lerp(route[k + 1], 0.5))
				tr._shown.trim()
				hud.set_minimap_route(tr._shown.pts, Color.RED, "jobs", tr._shown.ids)
				tr.tick(0.0)
				stable_paint = stable_paint and tr._turn_mark.mesh == paint and tr._turn_mark.visible
			hud.set_minimap_route(route.slice(k), Color.RED, "jobs", ids.slice(k))
			tr.tick(0.0)
			var manoeuvre := tr.next_turn()
			stable = stable and hud.exit_hint == number and manoeuvre.get("at") == entry and manoeuvre.get("dist_m") == 0.0
			stable = stable and hud.junction == entry and manoeuvre.get("entrance") == entrance
			stable_paint = stable_paint and tr._turn_mark.mesh == paint and tr._turn_mark.visible
		_expect(stable, "Rondo ONZ keeps the original entry and exit through the whole ring as the activity redraws its line")
		_expect(stable_paint, "Rondo ONZ keeps the same visible paint through route refreshes inside the ring")
		if paint != null:
			_check_mark_exit(tr, track, ring, hud)
	tr._camera.free()
	tr.free()
	hud.free()


## The world point is on the turn's next lane edge, at that edge's road height, and 4–6 m
## down the route from the junction where the car enters the selected street.
func _check_entrance(track: RouteTrack, turn: Dictionary, at: Vector3, label: String) -> void:
	_expect(at.is_finite(), label + " has a cached entrance")
	if not at.is_finite():
		return
	var k := int(turn["i"])
	var edge := int(turn.get("exit_edge", track.ids[k + 1]))
	var p := Vector2(at.x, at.z)
	var s := graph.project(edge, p)
	_expect(p.distance_to(graph.point_at(edge, s)) < 0.02 and is_equal_approx(at.y, graph.height(edge, s)),
			label + " is on the outgoing lane edge at road height")
	var junction := track.pts[k] if int(turn["exit"]) > 0 else turn["junction"] as Vector2
	var past := s - graph.project(edge, junction)
	_expect(past >= 4.0 and past <= 6.0, label + " is 4–6 m inside the outgoing road (%.2f m)" % past)


## Use a real perspective camera for the paint gate. The separate entrance check above covers
## the street-name anchor, so this fixture needs no sight ray through a rendered city.
func _lens_guide(hud: GuideHud) -> TargetRoute:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	root.add_child(camera)
	var tr := TargetRoute.new(hud, graph, Callable(), _screen, camera)
	tr.project_entrance = Callable()
	tr._attach_turn_mark()
	return tr


## Check the road-relative geometry from the actual indexed surface.
func _check_mark(tr: TargetRoute, label: String) -> ArrayMesh:
	var mark := tr._turn_mark
	var paint := mark.mesh as ArrayMesh
	_expect(mark.visible and mark.get_parent() == tr._camera.get_parent() and paint != null,
			label + " has road paint beside the lens")
	if paint == null:
		return null
	mark._process(TurnMark.FADE_IN * 0.5)
	_expect(is_equal_approx(mark._alpha, 0.5), label + " fades in over a quarter second")
	mark._process(TurnMark.FADE_IN * 0.5)
	_expect(not mark.is_processing(), label + " stops processing at full opacity")
	var surface := paint.surface_get_arrays(0)
	var v: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = surface[Mesh.ARRAY_INDEX]
	# The headless renderer keeps the original surface data. Inspect the bytes submitted for the fade.
	var alpha_at := mark._colour_at + 3
	_expect(paint.get_surface_count() == 1 and mark._attributes[alpha_at] == 0
			and mark._attributes[(v.size() - 1) * mark._stride + alpha_at] == roundi(255.0 * TurnMark.ALPHA),
			label + " uses one surface and fades up from a soft start")
	var track := tr._shown
	var turn: Dictionary = track.turns[tr._next]
	var start := maxf(0.0, float(turn["at"]) - TurnMark.BEFORE)
	var stop := minf(track.total(), float(turn["end"]) + TurnMark.AFTER)
	var centres := PackedVector2Array()
	var max_height := 0.0
	for i in range(0, v.size() - 3, 2):
		var p := (v[i] + v[i + 1]) * 0.5
		centres.append(Vector2(p.x, p.z))
	centres.append(Vector2(v[-1].x, v[-1].z))
	var start_on_road := false
	var end_on_road := false
	for i in v.size():
		var p := Vector2(v[i].x, v[i].z)
		var best := INF
		var dy := INF
		for e: int in track.ids:
			if e < 0:
				continue
			var s := graph.project(e, p)
			var d := p.distance_squared_to(graph.point_at(e, s))
			var height_error := absf(v[i].y - graph.height(e, s))
			if d < best or (is_equal_approx(d, best) and height_error < dy):
				best = d
				dy = height_error
		max_height = maxf(max_height, dy)
		if i == 0:
			start_on_road = best < 2.0
		elif i == v.size() - 1:
			end_on_road = best < 2.0
	_expect(start_on_road and end_on_road and centres[0].distance_to(track.point_along(start)) < 0.01
			and centres[-1].distance_to(track.point_along(stop)) < 0.01, label + " paint starts and ends on its route's roads")
	_expect(max_height < 0.4, "%s paint stays within 0.4 m of road height (%.3f m)" % [label, max_height])
	var widest := 0.0
	for i in range(1, centres.size() - 2):
		var before := centres[i] - centres[i - 1]
		var after := centres[i + 1] - centres[i]
		widest = maxf(widest, absf(rad_to_deg(before.angle_to(after))))
	_expect(widest < 25.0, "%s paint bends by under 25° per step (%.1f°)" % [label, widest])
	var tip_way := centres[-1] - centres[-2]
	var road_way := track.point_along(stop) - track.point_along(stop - 1.0)
	_expect(absf(rad_to_deg(tip_way.angle_to(road_way))) < 15.0, label + " arrowhead points down the outgoing street")
	var winding := true
	for i in range(0, indices.size(), 3):
		var a := v[indices[i]]
		winding = winding and (v[indices[i + 1]] - a).cross(v[indices[i + 2]] - a).y < 0.0
	_expect(winding, label + " has consistently wound triangles")
	return paint


## Check the compatibility gates without consuming the current turn or its cached geometry.
func _check_mark_views(tr: TargetRoute, paint: ArrayMesh) -> void:
	var mode := Access.nav_hints
	tr._camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	tr.tick(0.0)
	_expect(not tr._turn_mark.visible, "orthographic camera hides road paint immediately")
	tr._camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	Access.nav_hints = Access.Hints.QUIET
	tr.tick(0.0)
	_expect(not tr._turn_mark.visible, "Quiet hints hide road paint")
	Access.nav_hints = mode
	tr.tick(DT)
	_expect(tr._turn_mark.visible and tr._turn_mark.mesh == paint, "the same paint returns to the lens")


## The old geometry remains through the turn and fades out once the route clears its 8 m hold.
func _check_mark_exit(tr: TargetRoute, track: RouteTrack, turn: Dictionary, hud: GuideHud) -> void:
	var mark := tr._turn_mark
	var paint := mark.mesh
	var end := float(turn["end"])
	for past: float in [RouteTrack.TURN_PAST - 1.0, RouteTrack.TURN_PAST + 1.0]:
		hud.car_at = track.point_along(end + past)
		hud.heading = (track.point_along(end + past + 1.0) - hud.car_at).normalized()
		tr.tick(0.0)
		mark._process(TurnMark.FADE_IN if past < RouteTrack.TURN_PAST else TurnMark.FADE_OUT)
		_expect(mark.visible == (past < RouteTrack.TURN_PAST) and mark.mesh == paint,
				"road paint at %.0f m beyond %s follows its hold and fade (next %d, hint %d/%d, on %s, off %.1f, straight %s)" %
				[past, turn["junction"], tr._next, tr.hint_side, tr.hint_exit, tr.on_route, tr._off_d, tr.straight])


## A left off Marszałkowska at a wide crossing (the first delivery went here until 2027-01-01).
func _pavilion_turn(pois: Array) -> void:
	var door := {}
	for poi: Dictionary in pois:
		if poi.get("id") == "n1272611815":
			door = {"at": Vector2(poi["door"][0], poi["door"][1])}
			break
	_expect(not door.is_empty(), "the pavilion on Świętokrzyska is on the map")
	if door.is_empty():
		return
	var hit := graph.snap(door["at"], 30.0, Vector2.ZERO, true, true, true)
	var goal := graph.point_at(hit[0], hit[2], graph.lane_offset(hit[0], graph.e_lanes[hit[0]] - 1) + 0.75)
	var line := RouteLine.new(graph)
	line.to_lane(hit[0], hit[2], goal)
	var approach := 4965
	var hud := GuideHud.new()
	var tr := _lens_guide(hud)
	hud.markers.set_target(goal, Color.ORANGE)
	var paint: ArrayMesh
	for metres: float in [66.0, 48.0, 31.0, 18.0, 14.0, 8.0]:
		var s: float = graph.e_len[approach] - metres
		hud.car_at = graph.point_at(approach, s, graph.lane_offset(approach, 0))
		hud.heading = graph.direction(approach, s)
		var route := line.candidate(hud.car_at, hud.heading)
		hud.set_minimap_route(route, Color.RED, "jobs", line.ids)
		tr.tick(DT)
		var turn := tr.next_turn()
		var label := "pavilion at %.0f m" % metres
		if metres == 66.0:
			_expect(hud.turn_m > TargetRoute.HINT_MIN, "the street-level cue starts before the overhead hint")
			tr.tick(DT)
			paint = _check_mark(tr, "pavilion")
			if paint != null:
				_check_mark_views(tr, paint)
		elif paint != null:
			tr._turn_mark._process(TurnMark.FADE_IN)
			_expect(tr._turn_mark.mesh == paint and tr._turn_mark.visible, label + " keeps the same painted mesh")
		_expect(turn.get("side") == -1 and hud.junction.is_finite(), label + " keeps the left cue and junction dot")
		if turn.get("side") == -1:
			_check_entrance(tr._shown, tr._shown.turns[tr._next], turn["entrance"], label)
			_expect(turn.get("street") == "Świętokrzyska", label + " names Świętokrzyska")
	if paint != null:
		var track := tr._shown
		_check_mark_exit(tr, track, track.turns[tr._next], hud)
	var west := 3085
	hud.car_at = graph.point_at(west, 25.0, graph.lane_offset(west, 0))
	hud.heading = graph.direction(west, 25.0)
	var passed := line.candidate(hud.car_at, hud.heading)
	hud.set_minimap_route(passed, Color.RED, "jobs", line.ids)
	tr.tick(DT)
	_expect(tr.next_turn().is_empty() and not hud.junction.is_finite(), "the pavilion crossing cue clears once past it")
	var straight := 260
	hud.car_at = graph.point_at(approach, graph.e_len[approach] - 8.0, graph.lane_offset(approach, 0))
	hud.heading = graph.direction(approach, graph.e_s1[approach])
	line.to_lane(straight, graph.e_s0[straight] + 20.0)
	var bypass := line.candidate(hud.car_at, hud.heading)
	hud.markers.set_target(bypass[-1], Color.ORANGE)
	hud.set_minimap_route(bypass, Color.RED, "jobs", line.ids)
	tr.tick(DT)
	_expect(tr.next_turn().is_empty(), "a route that continues on Marszałkowska clears the pavilion turn")
	_expect(not tr._turn_mark.visible, "a new route hides old paint immediately")
	tr._camera.free()
	tr.free()
	hud.free()


## A route can contain an open-ground link. Being on that line does not put the car on a lane.
func _offroad_connector() -> void:
	var hud := GuideHud.new()
	var tr := TargetRoute.new(hud, graph, Callable(), _screen)
	var car := Vector2(-4200.0, -4200.0)
	var goal := car + Vector2(100.0, 0.0)
	hud.car_at = car
	hud.heading = Vector2.RIGHT
	hud.markers.set_target(goal, Color.WHITE)
	hud.set_minimap_route(PackedVector2Array([car, goal]), Color.WHITE, "jobs", PackedInt32Array([-1, -1]))
	tr.tick(DT)
	_expect(tr.on_route and not hud.lane_near, "an open-ground route segment keeps the edge arrow")
	tr.free()
	hud.free()


## Force a walk to end at the next node, with a real building between it and the selected tail.
func _blocked_tail() -> void:
	var hit := graph.snap(KEMAL, 40.0, Vector2.ZERO, true)
	var e := int(hit[0])
	var end := graph.point_at(e, graph.e_len[e])
	var goal := Vector2.INF
	for k in 36:
		var p := end + Vector2.from_angle(TAU * float(k) / 36.0) * 35.0
		if not _clear(end, p):
			goal = p
			break
	_expect(goal.is_finite(), "the failed road walk fixture has a building blocking its final link")
	var distances := PackedFloat32Array()
	distances.resize(graph.node_pos.size())
	distances.fill(INF)
	var line := RouteLine.new(graph)
	line.to_node((graph.e_b[e] + 1) % graph.node_pos.size(), goal, distances)
	for clear: Callable in [Callable(), _clear]:
		var route := line.from_lane(e, float(hit[2]), PackedVector2Array(), TargetRoute.UTURN_M, clear)
		_expect(route[-1] == end and line.ids[-1] == e, "a failed walk stops at the last lane point when its tail is unchecked or blocked")
	var checked := line.from_lane(e, float(hit[2]), PackedVector2Array(), 0.0,
			func(_a: Vector2, _b: Vector2) -> bool: return true)
	_expect(goal.is_finite() and checked[-1] == goal and line.ids[-1] == -1,
			"a failed walk can append a tail after a clear-ray result")


func _screen(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## One leg with one driver; its summary line (problems go to `problems`).
func _drive(leg: String, from: Vector2, goal: Vector2, mode: String) -> String:
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var tr := TargetRoute.new(hud, graph)
	tr.line_clear = _clear
	var start := graph.snap(from, 80.0, Vector2.ZERO, true)
	if start.is_empty():
		problems.append("%s %s: no lane near the start" % [leg, mode])
		return "%s %s: no start" % [leg, mode]
	var e := int(start[0])
	var s := float(start[2])
	var car := graph.point_at(e, s)
	hud.car_at = car
	hud.heading = graph.direction(e, s)
	hud.markers.set_target(goal, Color.ORANGE)
	var t := 0.0
	var no_guide := 0.0
	var worst_gap := 0.0
	var samples := 0
	var near_lane := 0
	var blocked := 0
	var blocked_straight := 0
	var sample_t := 0.0
	var visits := {}
	var looped := false
	var deviations := 0
	var junctions := 0
	var cut_done := false
	var cut_to := Vector2.INF
	var cut_t := 0.0
	var hints := {}
	var hint_off_route := 0
	var first_hint := ""
	var arrived := false
	var tick_us := 0
	var ticks := 0
	var straight_drive := false
	while t < MAX_S:
		var t0 := Time.get_ticks_usec()
		tr.tick(DT)
		tick_us += Time.get_ticks_usec() - t0
		ticks += 1
		t += DT
		if car.distance_to(goal) <= ARRIVE_M:
			arrived = true
			break
		# The arrow's samples.
		if tr.guide == Vector2.INF:
			no_guide += DT
			worst_gap = maxf(worst_gap, no_guide)
		else:
			no_guide = 0.0
		if tr.hint_side != 0 or tr.hint_exit != 0:
			if not tr.on_route:
				hint_off_route += 1
			if leg == "onz-kemal" and tr.hint_exit == 0 and not tr.hint_street.is_empty() and not _entrance_sides.has(tr.hint_side):
				var track: RouteTrack = tr._shown
				var label := "onz-kemal left turn" if tr.hint_side < 0 else "onz-kemal right turn"
				_check_entrance(track, track.turns[tr._next], tr.next_turn().get("entrance", Vector3.INF), label)
				_entrance_sides[tr.hint_side] = true
			var key := "%s %s" % ["→" if tr.hint_side > 0 else ("←" if tr.hint_side < 0 else "o%d" % tr.hint_exit), tr.hint_street]
			if not hints.has(key):
				hints[key] = roundi(car.distance_to(graph.point_at(e, s)))
				if first_hint == "" and tr.hint_street != "":
					first_hint = "%s at %d,%d" % [key, roundi(car.x), roundi(car.y)]
		sample_t += DT
		if sample_t >= 0.5 and tr.guide != Vector2.INF and not tr.straight:
			sample_t = 0.0
			samples += 1
			if not graph.snap(tr.guide, 15.0, Vector2.ZERO, true).is_empty():
				near_lane += 1
			if not _clear(car, tr.guide):
				blocked += 1
			if not _clear(car, goal):
				blocked_straight += 1
		# The car.
		if cut_to != Vector2.INF or straight_drive:
			var aim := cut_to if cut_to != Vector2.INF else tr.guide
			if aim == Vector2.INF:
				aim = goal
			var step := minf(OFFROAD_SPEED * DT, car.distance_to(aim))
			var way := (aim - car).normalized()
			car += way * step
			hud.heading = way
			cut_t += DT
			if cut_to != Vector2.INF and (car.distance_to(cut_to) < 0.5 or cut_t > 20.0):
				cut_to = Vector2.INF
				var back := graph.snap(car, 30.0, way, true)
				if back.is_empty():
					back = graph.snap(car, 60.0, Vector2.ZERO, true)
				e = int(back[0])
				s = float(back[2])
				car = graph.point_at(e, s)
			elif straight_drive and not tr.straight and tr.guide != Vector2.INF:
				straight_drive = false  # the arrow went back to the road: back on a lane
				var back2 := graph.snap(car, 40.0, Vector2.ZERO, true)
				if not back2.is_empty():
					e = int(back2[0])
					s = float(back2[2])
					car = graph.point_at(e, s)
			hud.car_at = car
			continue
		if mode != "stubborn" or t > 20.0:
			if tr.straight and car.distance_to(goal) <= TargetRoute.FINAL_M:
				straight_drive = true
				continue
		if mode == "shortcut" and not cut_done and t > 25.0:
			var cut := _open_cut(car, goal)
			if cut != Vector2.INF:
				cut_done = true
				cut_to = cut
				cut_t = 0.0
				print("check_road_arrow: %s %s cuts across open ground %d,%d -> %d,%d" % [leg, mode, roundi(car.x), roundi(car.y), roundi(cut.x), roundi(cut.y)])
				continue
		s += SPEED * DT
		while s >= graph.e_len[e]:
			s -= graph.e_len[e]
			var n: int = graph.e_b[e]
			var opts := _options(e, n)
			if opts.is_empty():
				problems.append("%s %s: a dead end at node %d" % [leg, mode, n])
				break
			var pick := opts[0]
			var aim2 := tr.guide if tr.guide != Vector2.INF else goal
			var ranked := _rank(opts, n, aim2)
			pick = ranked[0]
			if opts.size() >= 2:
				junctions += 1
				if mode == "stubborn" and t <= 20.0:
					pick = opts[rng.randi() % opts.size()]
				elif mode == "shortcut" and deviations < 3 and junctions % 3 == 2:
					pick = ranked[1]
					deviations += 1
			e = pick
			visits[e] = int(visits.get(e, 0)) + 1
			if int(visits[e]) > 4:
				looped = true
		car = graph.point_at(e, minf(s, graph.e_len[e]))
		hud.car_at = car
		hud.heading = graph.direction(e, minf(s, graph.e_len[e]))
	var tag := "%s %s" % [leg, mode]
	if not arrived:
		problems.append("%s: did not arrive in %.0f s (%.0f m left)" % [tag, MAX_S, car.distance_to(goal)])
	if tr.arrow_flips > MAX_FLIPS:
		problems.append("%s: %d arrow flips (at most %d): %s" % [tag, tr.arrow_flips, MAX_FLIPS, "; ".join(_newest_first(tr.flip_log))])
	if worst_gap > STALL_S:
		problems.append("%s: no guide for %.1f s" % [tag, worst_gap])
	if looped:
		problems.append("%s: the car went round one edge more than 4 times" % tag)
	var lane_share := float(near_lane) / maxf(1.0, float(samples))
	var block_share := float(blocked) / maxf(1.0, float(samples))
	var straight_share := float(blocked_straight) / maxf(1.0, float(samples))
	if lane_share < LANE_SHARE:
		problems.append("%s: the guide point near a lane %.0f %% of the time (want %.0f %%)" % [tag, lane_share * 100.0, LANE_SHARE * 100.0])
	if block_share > BLOCK_SHARE:
		problems.append("%s: the arrow across a building %.0f %% of the time (want under %.0f %%)" % [tag, block_share * 100.0, BLOCK_SHARE * 100.0])
	if hint_off_route > 0:
		problems.append("%s: a turn hint while off the route (%d frames)" % [tag, hint_off_route])
	if mode == "follower" and leg == "onz-kemal" and first_hint == "":
		problems.append("%s: no turn hint with a street name" % tag)
	if mode == "shortcut" and (deviations < 3 or (leg == "onz-kemal" and not cut_done)):
		problems.append("%s: the shortcut driver did %d detours, cut %s" % [tag, deviations, cut_done])
	var line := "%s: %s in %.0f s, flips %d, replans %d, searches %d, no-guide max %.1f s, guide near a lane %.0f %%, across a building %.0f %% (straight arrow %.0f %%), hints %d (first %s), %.0f us a tick" % [
			tag, "arrived" if arrived else "NOT arrived", t, tr.arrow_flips, tr.replans, tr.searches, worst_gap, lane_share * 100.0,
			block_share * 100.0, straight_share * 100.0, hints.size(), first_hint, float(tick_us) / maxf(1.0, float(ticks))]
	print("check_road_arrow: %s hints: %s" % [tag, ", ".join(hints.keys())])
	tr.free()
	hud.queue_free()
	return line


## The ways on from node `n` coming by edge `e`: in the connected network and in play, not closed,
## not back the way it came unless nothing else.
func _options(e: int, n: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var back := -1
	for f in graph.node_out[n]:
		if graph.node_scc[graph.e_b[f]] == 0 or not graph.in_play(graph.node_pos[graph.e_b[f]]) or graph.closed_at(f, minf(1.0, graph.e_len[f])):
			continue
		if f == graph.e_reverse[e]:
			back = f
			continue
		out.append(f)
	if out.is_empty() and back >= 0:
		out.append(back)
	return out


## The options best first by how well their first 15 m agree with the way to `aim`.
func _rank(opts: PackedInt32Array, n: int, aim: Vector2) -> PackedInt32Array:
	var at := graph.node_pos[n]
	var want := (aim - at).normalized()
	var scored: Array = []
	for f in opts:
		var p := graph.point_at(f, minf(15.0, graph.e_len[f]))
		scored.append([(p - at).normalized().dot(want), f])
	scored.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var out := PackedInt32Array()
	for x: Array in scored:
		out.append(int(x[1]))
	if out.size() == 1:
		out.append(out[0])
	return out


## A cut across open ground: a clear straight 40-70 m from the car toward the goal (within 50° of it)
## that ends near a lane; INF when there is none here.
func _open_cut(car: Vector2, goal: Vector2) -> Vector2:
	var want := (goal - car).normalized()
	for deg: float in [0.0, 20.0, -20.0, 40.0, -40.0]:
		for l: float in [70.0, 55.0, 40.0]:
			var to := car + want.rotated(deg_to_rad(deg)) * l
			if not _clear(car, to):
				continue
			var mid := car.lerp(to, 0.5)
			if not graph.snap(mid, 12.0, Vector2.ZERO, true).is_empty():
				continue  # along a road: not a cut across open ground
			if graph.snap(to, 25.0, Vector2.ZERO, true).is_empty():
				continue
			return to
	return Vector2.INF


func _footprints(list: Array) -> void:
	for b: Dictionary in list:
		var p: Array = b.get("p", [])
		if p.size() < 6:
			continue
		var poly := PackedVector2Array()
		var lo := Vector2.INF
		var hi := -Vector2.INF
		for i in range(0, p.size() - 1, 2):
			var v := Vector2(float(p[i]), float(p[i + 1]))
			poly.append(v)
			lo = lo.min(v)
			hi = hi.max(v)
		var idx := shapes.size()
		shapes.append(poly)
		for cx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
			for cz in range(floori(lo.y / CELL), floori(hi.y / CELL) + 1):
				var key := Vector2i(cx, cz)
				var here: PackedInt32Array = cells.get(key, PackedInt32Array())
				here.append(idx)
				cells[key] = here


## No building footprint on the straight line from a to b.
func _clear(a: Vector2, b: Vector2) -> bool:
	var seen := {}
	var n := maxi(1, ceili(a.distance_to(b) / (CELL * 0.5)))
	for k in n + 1:
		var p := a.lerp(b, float(k) / float(n))
		var key := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
		if not cells.has(key):
			continue
		for idx in cells[key]:
			if seen.has(idx):
				continue
			seen[idx] = true
			var poly: PackedVector2Array = shapes[idx]
			for i in poly.size():
				if Geometry2D.segment_intersects_segment(a, b, poly[i], poly[(i + 1) % poly.size()]) != null:
					return false
			if Geometry2D.is_point_in_polygon(b, poly):
				return false
	return true


## The flips newest first, so a cut message still shows the one that crossed the limit.
func _newest_first(log: PackedStringArray) -> PackedStringArray:
	var out := log.duplicate()
	out.reverse()
	return out
