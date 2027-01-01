extends Node
## The road route to the active destination published by main.gd and MapMarkers. The guide owns
## the displayed direction and remaining road distance. A delivery, race or ride can supply the
## geometry for its current leg. An ordinary ride hands guidance back after a missed turn.
##
## It only reads the registry and the HUD's car (`minimap_car`, `minimap_heading`, `flying`) and
## writes the HUD's route slot under the owner "target" (hud.gd `set_minimap_route`), so it needs
## no wiring but its node (main.gd `_build_side_jobs`). In the air there is no road route (the
## helicopter flies straight). The search (LaneGraph.distances_to, ~6-11 ms on the cloud CPU) runs
## once per goal; a goal that moves (a rival's pin) is searched again only after it has moved
## REGOAL_M and REGOAL_S have passed. Between searches a re-plan is only a walk down that distance
## field from the car's lane (no search), every RouteLine.REFRESH s at most.
##
## The road arrow (F 2026-12-03: "the arrow must help, not command", Burnout Paradise's turn
## indicator and street name before the junction, quiet while on route). `guide_point` is a point
## on the route selected for the current leg, about
## LOOK_S seconds ahead (LOOK_MIN..LOOK_MAX m), pinned PAST_TURN m past the next turn so the edge
## arrow points into the turn, not across the corner; `hud.set_guide` gets its direction on the
## screen, whether the car is on the route, the road metres left and the turn hint (the side and
## the next street's name, timed by speed before the turn). The edge cases (guidance-edge-cases.md):
##   - re-plan hysteresis: all cues show a provisional walk after a missed turn. It replaces
##     the accepted route after OFF_S beyond OFF_M, or when the walk saves BETTER_SHARE / BETTER_M;
##   - the car's lane is looked for ahead along its velocity (not its nose) and at its level (a
##     road under a bridge, a tunnel);
##   - off the roads: to the road entry that leads best toward the goal, or straight at the goal
##     when it is near over clear ground; in the last FINAL_M straight at the goal when the line
##     there is clear (an island goal: Klub DESKA, the Palm);
##   - a teleport (a tow, a respawn) re-plans at once and the HUD's arrow jumps with it;
##   - counters for the checks: `replans`, `arrow_flips` (the arrow turning over FLIP_DEG within
##     FLIP_S).

const RouteLine := preload("res://scripts/route_line.gd")
const RouteTrack := preload("res://scripts/route_track.gd")
const RouteAhead := preload("res://scripts/route_ahead.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const TurnMark := preload("res://scripts/turn_mark.gd")
const Access := preload("res://scripts/access.gd")

## The owner name on the HUD's route slot.
const OWNER := "target"
## The usual search radius (m). Fixed map pins can fall back to a lane farther away.
const SNAP_M := 60.0
## A goal that moved more than this (m) since its search is searched again...
const REGOAL_M := 40.0
## ...but not more often than this (s).
const REGOAL_S := 3.0

## The road arrow (2026-12-03). The guide point's lookahead: the car's speed times LOOK_S, kept
## within LOOK_MIN..LOOK_MAX metres along the route.
const LOOK_S := 3.5
const LOOK_MIN := 60.0
const LOOK_MAX := 160.0
## The guide point stops this far (m) past the next turn, or at the turn when that point lies more than
## BACK_DEG off the car's way (a turn that bends back).
const PAST_TURN := 20.0
const BACK_DEG := 100.0
## The hint shows HINT_S seconds ahead, clamped to HINT_MIN..HINT_MAX road metres.
const HINT_S := 5.0
const HINT_MIN := 55.0
## A street-level view needs more warning before the road turns out of sight.
const LENS_HINT_MIN := 70.0
const HINT_MAX := 150.0
## Road metres to the turn (the exit for a ring) and seconds to fade after clearing it.
const ENTRANCE_RANGE := 40.0
const ENTRANCE_FADE_S := 0.20
## The street name's sight test must hold a new answer this long (s) before the name shows or goes
## (F 2026-12-14, Rondo Czterdziestolatka under the Jana Pawła II viaduct: the camera's ray to the
## exit grazed the deck's edge and the name blinked on and off every few frames while driving).
const ENTRANCE_STEADY_S := 0.3
## On the route: within this (m) of it and heading along it (the quiet look).
const ON_ROUTE_M := 12.0
## A car this far (m) from the line and moving across its way has missed the turn: off the route.
const MISSED_M := 6.0
## A re-plan: the car this far (m) off the route on show for OFF_S...
const OFF_M := 30.0
const OFF_S := 1.5
## ...or a walk from the car shorter than what is left by BETTER_SHARE of it or BETTER_M m, whichever
## is less, but at least BETTER_FLOOR m (a walk starts AHEAD m on, so a few metres mean nothing).
const BETTER_SHARE := 0.1
const BETTER_M := 50.0
const BETTER_FLOOR := 15.0
## Off the roads: no lane within this (m) of the car.
const OFFROAD_M := 20.0
## Off the roads, a goal this near (m) over clear ground is pointed at straight.
const OPEN_M := 150.0
## The last stretch (m): straight at the goal when the line there is clear.
const FINAL_M := 60.0
## The slot's route serves the arrow when it ends this near (m) the target.
const END_M := 60.0
## Beyond this distance, reaching the end of the dotted route alone does not complete the leg.
const LEG_ARRIVE_M := 12.0
## A car that moved more than this (m) in one step was moved (a tow, a respawn): re-plan at once.
const JUMP_M := 40.0
## Re-planning waits while the car rises or falls faster than this (m/s) or stands under PINNED (m/s).
const AIR_VS := 3.0
const PINNED := 0.5
## An arrow flip: the arrow's way turned more than FLIP_DEG within FLIP_S s.
const FLIP_DEG := 90.0
const FLIP_S := 2.0
const FLIP_CAR_DEG := 45.0
## The off-route slew (SLEW_OFF for FLIP_S) turns the arrow exactly FLIP_DEG: that calm, wanted
## turn sat on the counter's edge and counted on some CPUs (CI 13 Dec, -756,-194). A flip must beat
## the threshold by this margin, so only a swing the slew limit cannot explain counts.
const FLIP_MARGIN_DEG := 1.0
## Where each counted flip happened (for the checks' messages; written only on a flip).
var flip_log := PackedStringArray()
## The arrow's fastest turn on the map (rad/s): on the route, and off it (a re-plan's swing).
const SLEW_ON := PI
const SLEW_OFF := PI / 4.0
## The arrow's route turns back at a node only when going round is longer than this (m) more
## (guidance-edge-cases.md 13: to the next legal turn, no U-turn glyph).
const UTURN_M := 250.0

var hud: Node
var graph: LaneGraph
var _line: RouteLine
## The goal of the last search (INF: none) and the time since it.
var _goal := Vector2.INF
## Where the road route ends for a pin beyond the local lane search.
var _lane_goal := Vector2.INF
var _since := 0.0
var _measured_leg := 0
var _measured_goal := Vector2.INF
## How many searches so far (a check reads it).
var searches := 0
## The road arrow (2026-12-03). The vehicle's position (main.gd `_vehicle_position`; null in the
## checks: no level test) and the camera's projection of a world point to HUD pixels (null: no HUD
## arrow, the checks read `guide_point`).
var vehicle: Callable
var project: Callable
## The camera's visible projection for an entrance, INF behind the view or hidden by the city.
var project_entrance: Callable
## The entrance's place on screen without the sight test (INF behind the camera or off the safe area).
var entrance_projection: Callable
var _entrance_ray: PhysicsRayQueryParameters3D
var _entrance := Vector3.INF
var _entrance_street := ""
var _entrance_fade := 0.0
## The sight test's answer as shown (ENTRANCE_STEADY_S), the point it was for, and how long the raw
## answer has differed from it.
var _entrance_seen := false
var _entrance_seen_at := Vector3.INF
var _entrance_seen_t := 0.0
var _camera: Camera3D
var _turn_mark: TurnMark
## Whether the straight line between two map points is clear (no building, wall or fence on it);
## the physics ray `_ray_clear` by default, a check sets the buildings' footprints.
var line_clear: Callable
## Counters for the checks: re-plans (a new route on show after the first), arrow flips.
var replans := 0
var arrow_flips := 0
## The arrow's way on the map (unit; zero: none yet), what the HUD draws and `arrow_flips` measures.
var arrow_way := Vector2.ZERO
## The guide's state, as the HUD got it last: the point (INF: none, the HUD points straight),
## whether the car is on the route, the road metres left, the turn hint (side -1 left, +1 right,
## 0 none; the second turn's side; the street, "" unnamed; the roundabout's exit, 0 none), and
## whether the arrow points straight at the goal (the last stretch, open ground).
var guide := Vector2.INF
var on_route := false
var road_m := -1.0
var hint_side := 0
var hint_then := 0
var hint_street := ""
var hint_exit := 0
var turn_m := -1.0
var straight := false
## The accepted route and the walk shown provisionally during a missed turn. The selected track
## drives every cue and is published to the HUD slot.
var _main: RouteTrack
var _alt: RouteTrack
var _shown: RouteTrack
var _shown_revision := -1
var _route_revision := 0
var _next := -1
## The lane test for routes with no lane IDs and for connectors across open ground.
var _lane_test_at := Vector3.INF
var _lane_test_t := -INF
var _lane_near := false
var _off_t := 0.0
var _plan_t := 0.0
## The car: last position, smoothed speed (m/s), its way of moving, vertical speed; a jump seen.
var _car_prev := Vector2.INF
var _y_prev := NAN
var _speed := 0.0
var _vs := 0.0
var _velocity := Vector2.ZERO
var _jumped := false
## Astra bug hunt 2026-12-07 C15: the guide and the HUD still need the jump after the line updates.
var _arrow_jump := false
## The car's distance from the accepted route, for the re-plan hysteresis.
var _off_d := INF
## When the last walk was made (`_clock`), and how soon a car off the route may walk again (s).
var _fresh := PackedVector2Array()
var _fresh_ids := PackedInt32Array()
var _fresh_at := -INF
const FRESH_S := 0.25
## The arrow's recent ways for `arrow_flips`: times and angles.
var _clock := 0.0
var _flip_t := PackedFloat32Array()
var _flip_a := PackedFloat32Array()
var _flip_h := PackedFloat32Array()
var _flip_next := 0.0
## The last-stretch line test, kept CLEAR_EVERY s.
const CLEAR_EVERY := 0.25
var _clear_t := 0.0
var _clear_ok := false


func _init(the_hud: Node = null, lane_graph: LaneGraph = null, vehicle_at := Callable(),
		to_screen := Callable(), camera: Camera3D = null, eyes: RefCounted = null) -> void:
	hud = the_hud
	graph = lane_graph
	vehicle = vehicle_at
	project = to_screen
	if camera != null:
		_camera = camera
		if hud != null and hud.has_method("bind_street_camera"):
			hud.bind_street_camera(camera, vehicle, project, eyes)
		_turn_mark = TurnMark.new()
		_attach_turn_mark.call_deferred()
		project_entrance = _visible_entrance.bind(camera)
		entrance_projection = _entrance_on_screen.bind(camera)
		_entrance_ray = PhysicsRayQueryParameters3D.new()
		_entrance_ray.collision_mask = 1
	line_clear = _ray_clear
	name = "target_route"
	add_to_group("route_guide")  # The first delivery reads its spoken turn cue.
	if graph != null:
		_line = RouteLine.new(graph)
		_main = RouteTrack.new(graph)
		_alt = RouteTrack.new(graph)


## The mark is in world space, beside the camera. Its lifetime still follows this route guide.
func _attach_turn_mark() -> void:
	if is_instance_valid(_camera) and _camera.get_parent() != null and _turn_mark.get_parent() == null:
		_camera.get_parent().add_child(_turn_mark)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_turn_mark):
		if _turn_mark.get_parent() == null:
			_turn_mark.free()
		else:
			_turn_mark.hide()
			_turn_mark.queue_free()


func _process(dt: float) -> void:
	tick(dt)


## One step: the route to the registry's target from the HUD's car, or none; then the guide.
func tick(dt: float) -> void:
	if hud == null or _line == null:
		return
	var markers: MapMarkers = hud.markers
	var at := markers.destination
	_car_tick(dt)
	var route: PackedVector2Array = hud.minimap_route()
	var owner: String = hud.minimap_route_owner()
	var new_target := markers.target_generation != _measured_leg
	if new_target:
		_off()
		_arrow_jump = true
		_clear_t = 0.0
	var other := markers.target_by_road and owner != OWNER and route.size() >= 2 and at.is_finite() and route[-1].distance_to(at) <= END_M
	if other and not hud.flying:
		if _goal.is_finite():
			_off()
		_main.set_route(route, hud.minimap_route_ids())
		_main.project(hud.minimap_car())
		if hud.minimap_route_replans() and (_main.off_d > OFF_M or _leaving(_main, _heading())):
			hud.clear_minimap_route(owner)
			_off()
			other = false
	if not other and owner != OWNER and not route.is_empty() and hud.minimap_route_owner() == owner:
		hud.clear_minimap_route(owner, false)
	var refreshed := false
	if at == Vector2.INF or bool(hud.flying) or other or not markers.target_by_road:
		if _goal.is_finite():
			_off()
	else:
		_since += dt
		if _goal == Vector2.INF or (at.distance_to(_goal) > REGOAL_M and _since >= REGOAL_S) or at.distance_to(_goal) > 400.0:
			if not new_target:
				_off()
			_search(at, markers.target_height, markers.target_lane_fallback)
		if _line.active():
			refreshed = _plan(dt)
	_measured_leg = markers.target_generation
	_measured_goal = markers.destination
	_guide_tick(dt, at, markers.destination_colour(), other, refreshed)


## Search to the goal's lane on its own level. A goal without a lane stays cached until it moves.
func _search(at: Vector2, height: float, lane_fallback := false) -> void:
	_goal = at
	var hit := graph.snap(at, SNAP_M, Vector2.ZERO, true, false, false, false, height)
	var off_road := hit.is_empty()
	if off_road and lane_fallback:
		hit = graph.snap_far(at, height)
		if hit.is_empty():
			hit = graph.snap_far(at)
	if hit.is_empty():
		return
	if off_road or graph.works_at(at):
		_lane_goal = graph.point_at(hit[0], hit[2], graph.lane_offset(hit[0], hit[1]))
	searches += 1
	_jumped = true
	_arrow_jump = true
	var t0 := Time.get_ticks_usec()
	_line.to_lane(int(hit[0]), float(hit[2]), _lane_goal if _lane_goal.is_finite() else at)
	print("target route: search %d to %d,%d in %.1f ms" % [searches, roundi(at.x), roundi(at.y), (Time.get_ticks_usec() - t0) / 1000.0])


func _off() -> void:
	_line.clear()
	_goal = Vector2.INF
	_lane_goal = Vector2.INF
	_since = 0.0
	_off_d = INF
	_off_t = 0.0
	_plan_t = 0.0
	_fresh = PackedVector2Array()
	_fresh_ids = PackedInt32Array()
	_fresh_at = -INF
	_main.set_route(PackedVector2Array(), PackedInt32Array())
	_alt.set_route(PackedVector2Array(), PackedInt32Array())
	hud.clear_minimap_route(OWNER)


## The car's speed, way of moving and vertical speed from its last positions (the velocity, not the
## nose: a car going backwards, drifting or spinning still has one way); a jump is a teleport.
func _car_tick(dt: float) -> void:
	var car: Vector2 = hud.minimap_car()
	var y := _car_y()
	if _car_prev != Vector2.INF and dt > 0.0:
		var step := car.distance_to(_car_prev)
		if step > JUMP_M:
			_jumped = true
			_arrow_jump = true
			_speed = 0.0
			_velocity = Vector2.ZERO
			_vs = 0.0
		else:
			_speed = lerpf(_speed, step / dt, 1.0 - exp(-dt * 4.0))
			_velocity = _velocity.lerp((car - _car_prev) / dt, 1.0 - exp(-dt * 6.0))
			if not is_nan(y) and not is_nan(_y_prev):
				_vs = lerpf(_vs, (y - _y_prev) / dt, 1.0 - exp(-dt * 6.0))
	_car_prev = car
	_y_prev = y


func _car_y() -> float:
	if not vehicle.is_valid():
		return NAN
	return (vehicle.call() as Vector3).y


## The car's way: its velocity when it moves, else the HUD's heading.
func _heading() -> Vector2:
	if _velocity.length_squared() > 2.25:
		return _velocity.normalized()
	return (hud.minimap_heading() as Vector2).normalized()


## Walk from the car at most every REFRESH seconds. Keep the accepted route until the car has
## been off it for long enough, or the new walk saves enough road distance.
func _plan(dt: float) -> bool:
	_off_t = _off_t + dt if _off_d > OFF_M else 0.0
	_plan_t += dt
	if _plan_t < RouteLine.REFRESH and not _jumped:
		return false
	_plan_t = 0.0
	var frozen := absf(_vs) > AIR_VS or (_speed < PINNED and not _main.pts.is_empty() and _off_d < OFF_M)
	if not frozen or _jumped:
		_refresh_walk()
		if _main.pts.size() < 2 or _jumped:
			_main.set_route(_fresh, _fresh_ids)
			_off_t = 0.0
			return true
		var left := _main.total() - _main.along
		var better := maxf(BETTER_FLOOR, minf(BETTER_M, left * BETTER_SHARE))
		var length := 0.0
		for k in range(1, _fresh.size()):
			length += _fresh[k - 1].distance_to(_fresh[k])
		var end := _lane_goal if _lane_goal.is_finite() else _goal
		if _fresh.size() >= 2 and (_off_t > OFF_S or (_fresh[-1].distance_to(end) <= END_M and length < left - better)):
			replans += 1
			_off_t = 0.0
			print("target route: re-plan %d (%.0f m off, %.0f m left, %.0f m new)" % [replans, _off_d, left, length])
			_main.set_route(_fresh, _fresh_ids)
			return true
	_main.trim()
	return true


func _refresh_walk() -> void:
	_fresh = _candidate(hud.minimap_car())
	_fresh_ids = _line.ids
	_fresh_at = _clock


## Only build the provisional track's turn geometry when the car leaves the accepted route.
func _project_walk(car: Vector2) -> void:
	_alt.set_route(_fresh, _fresh_ids, true)
	_fresh = _alt.pts
	_fresh_ids = _alt.ids
	_alt.project(car)


## The walk from the car now: from its lane (ahead along its way, at its level), or off the roads
## to a road entry or a nearby goal over clear ground.
func _candidate(car: Vector2) -> PackedVector2Array:
	var heading := _heading()
	if graph.snap(car, OFFROAD_M, Vector2.ZERO, true, false, false, false, _snap_height()).is_empty():
		if not _lane_goal.is_finite() and car.distance_to(_goal) <= OPEN_M and line_clear.call(car, _goal):
			return _line.from_lane(-1, 0.0, PackedVector2Array([car]), 0.0, line_clear)
		var entry := _entry(car)
		if not entry.is_empty():
			return _line.from_lane(int(entry[0]), float(entry[2]), PackedVector2Array([car]), UTURN_M, line_clear)
	var hit := _snap_car(car, heading)
	if hit.is_empty():
		return _line.from_lane(-1, 0.0)
	return _line.from_lane(int(hit[0]), float(hit[2]), PackedVector2Array(), UTURN_M, line_clear)


## The car's lane point: ahead along its way first, then round it; one at the car's level (a road
## under a bridge or in a tunnel is not the car's) before any other.
func _snap_car(car: Vector2, heading: Vector2) -> Array:
	return _line.snap_car(car, heading, _snap_height())


func _snap_height() -> float:
	var y := _car_y()
	return y if is_finite(y) else INF


## Off the roads: the lane point round the car that leads best to the goal (the way there over the
## ground, weighed up, plus the road metres from it), in play and over clear ground.
func _entry(car: Vector2) -> Array:
	var best: Array = []
	var best_cost := INF
	for r: float in [25.0, 50.0, 90.0, 140.0]:
		for k in 12:
			var p := car + Vector2.from_angle(k * TAU / 12.0) * r
			var hit := graph.snap(p, 30.0, Vector2.ZERO, true, false, false, false, _snap_height())
			if hit.is_empty():
				continue
			var q := graph.point_at(int(hit[0]), float(hit[2]))
			if not graph.in_play(q):
				continue
			var left := _line.remaining(int(hit[0]), float(hit[2]))
			if left == INF:
				continue
			var cost := car.distance_to(q) * 1.5 + left
			if cost < best_cost and line_clear.call(car, q):
				best_cost = cost
				best = hit
	return best


## The polyline shared by the map slot and the guide, and its lane edges where known.
func shown_route() -> PackedVector2Array:
	return _shown.pts if _shown != null else PackedVector2Array()


func shown_ids() -> PackedInt32Array:
	return _shown.ids if _shown != null else PackedInt32Array()


## The current estimate for observers such as Packs. Callers only read its polyline and progress.
func shown_track() -> RouteTrack:
	return _shown


## Read-only encounter geometry from the actual displayed travel path, including a provisional
## reroute. Ask at placement time. Empty when the current target has no measured route.
## It reaches `distance` metres ahead: a caller that looks farther than the usual (road works) says so.
func route_snapshot(distance := RouteAhead.MAX_DISTANCE) -> Dictionary:
	if not route_snapshot_valid(_measured_leg, _route_revision):
		return {}
	var snapshot := _shown.ahead_snapshot(distance)
	snapshot["generation"] = _measured_leg
	snapshot["revision"] = _route_revision
	snapshot.make_read_only()
	return snapshot


## A preparation can outlive a refresh. A destination change or a different path invalidates it.
func route_snapshot_valid(generation: int, revision: int) -> bool:
	return hud != null and not hud.flying and _shown != null and _shown.pts.size() >= 2 \
			and _shown.revision == _shown_revision and revision == _route_revision \
			and generation == _measured_leg and generation == hud.markers.target_generation \
			and _measured_goal.is_finite() and hud.markers.destination == _measured_goal


## The next manoeuvre on the shown route, independent of hint visibility. Distance is measured
## along the road and stays at zero from entry to exit for a roundabout. The entrance is on
## the outgoing road at lane height (INF when unknown). Empty when there is no manoeuvre.
func next_turn() -> Dictionary:
	if _next < 0:
		return {}
	var t: Dictionary = _shown.turns[_next]
	return {"at": t["junction"], "dist_m": maxf(0.0, float(t["at"]) - _shown.along),
			"side": t["side"], "then": _following_side(_shown, _next), "street": _shown.street_of(t, PAST_TURN),
			"exit": t["exit"], "entrance": _shown.entrance_of(t)}


## The point that tells the HUD where to point: the route's guide point, or none (INF) when there is
## no road route that ends at the target (the air, no road near the goal).
## It lies along the arrow as drawn (`arrow_way`, slewed), as far out as the guide point.
func guide_point() -> Vector3:
	if guide == Vector2.INF:
		return Vector3.INF
	var y := _car_y()
	var car: Vector2 = hud.minimap_car()
	var p := guide if arrow_way == Vector2.ZERO else car + arrow_way * maxf(1.0, car.distance_to(guide))
	return Vector3(p.x, 0.0 if is_nan(y) else y, p.y)


## The active destination and its road metres (-1 until measured; measured while its pin shows,
## whoever draws the route). The start generation stays the same through route searches and moving-target updates.
func leg() -> Dictionary:
	if hud == null:
		return {}
	var markers: MapMarkers = hud.markers
	var id := markers.target_generation if markers.destination.is_finite() else 0
	var left := road_m if id != 0 and id == _measured_leg and markers.destination == _measured_goal else -1.0
	var complete := left == 0.0 and markers.destination.distance_to(hud.minimap_car()) <= LEG_ARRIVE_M
	return {"id": id, "goal": markers.destination, "left": left, "complete": complete, "revision": _route_revision}


## Display distance only. A pending route or a previous goal cannot override current proximity.
static func display_metres(snapshot: Dictionary, goal: Vector2, straight: int) -> int:
	var left := float(snapshot.get("left", -1.0))
	if int(snapshot.get("id", 0)) <= 0 or not goal.is_finite() or snapshot.get("goal", Vector2.INF) != goal or not is_finite(left) or left < 0.0:
		return straight
	if left == 0.0 and not snapshot.get("complete", false):
		return straight
	return roundi(left)


## Select the shared track before measuring the trip or deriving any cue.
func _guide_tick(dt: float, at: Vector2, colour: Color, other: bool, refreshed: bool) -> void:
	_clock += dt
	guide = Vector2.INF
	on_route = false
	road_m = -1.0
	turn_m = -1.0
	hint_side = 0
	hint_then = 0
	hint_street = ""
	hint_exit = 0
	straight = false
	_next = -1
	var car: Vector2 = hud.minimap_car()
	var previous := _shown
	_shown = null
	if at.is_finite() and not bool(hud.flying):
		if _main.pts.size() >= 2:
			var heading := _heading()
			if not other:
				_main.project(car)
			_off_d = _main.off_d
			var leaving := _leaving(_main, heading)
			_shown = _main
			if not other and (_off_d > ON_ROUTE_M or leaving):
				_project_walk(car)
				if (_alt.off_d > ON_ROUTE_M or _leaving(_alt, heading)) and _clock - _fresh_at >= FRESH_S:
					_refresh_walk()
					_project_walk(car)
					refreshed = true
				if _alt.pts.size() >= 2 and _alt.pts != _main.pts:
					_shown = _alt
			var way := _main.way()
			# A refreshed centreline can start with two coincident points at a join.
			# Keep the lens hint through that refresh using the road just ahead.
			if way == Vector2.ZERO and _street_view():
				way = (_main.point_along(_main.along + 1.0) - _main.point_along(_main.along)).normalized()
			on_route = _shown == _main and _off_d <= ON_ROUTE_M and not leaving and heading.dot(way) > 0.5
		if not other and (refreshed or previous != _shown or (_shown != null and hud.minimap_route_owner() != OWNER)):
			hud.set_minimap_route(shown_route(), colour, OWNER, shown_ids(), _measured_leg)
	if _shown != null:
		var end := _lane_goal if _lane_goal.is_finite() else at
		if _shown.pts[-1].distance_to(end) <= END_M:
			road_m = maxf(0.0, _shown.total() - _shown.along)
		_next = _shown.next_turn()
		if car.distance_to(at) <= FINAL_M and _clear_to(dt, car, at):
			guide = at
			straight = true
		else:
			_guide_on(_shown)
	else:
		_off_d = INF
		_clear_t = 0.0
	var revision := _shown.revision if _shown != null else -1
	if previous != _shown or revision != _shown_revision:
		_route_revision += 1
		_shown_revision = revision
	# The minimap's next-junction dot (nav rethink 2026-12-13), from the one shared route.
	hud.set_minimap_turn(_shown.turns[_next]["junction"] if _next >= 0 else Vector2.INF)
	_turn_arrow(car, at, dt)
	_flips(car)
	_to_hud(car, at, dt)
	if _turn_mark != null:
		_turn_mark_tick()
	if project_entrance.is_valid():
		_entrance_tick(dt)
	_arrow_jump = false
	_jumped = false


## Drop invalid paint at once. A completed turn fades on its own, even after trim drops its hint.
func _turn_mark_tick() -> void:
	var missed := _turn_mark.visible and not on_route and (_off_d > ON_ROUTE_M or _leaving(_main, _heading()))
	if _arrow_jump or _shown != _main or missed:
		_turn_mark.hide_now(true)
	elif not _street_view() or Access.nav_hints == Access.Hints.QUIET or not hud.turn_entrance_enabled():
		_turn_mark.hide_now()
	elif straight:
		_turn_mark.fade_out()
	else:
		var turn: Dictionary = _shown.turns[_next] if _next >= 0 else {}
		if _turn_mark.holds(_shown, turn):
			return
		if hint_side != 0 or hint_exit > 0:
			_turn_mark.show_turn(_shown, turn, _y_prev if is_finite(_y_prev) else INF)
		else:
			_turn_mark.fade_out()


func _street_view() -> bool:
	return is_instance_valid(_camera) and _camera.projection == Camera3D.PROJECTION_PERSPECTIVE


## Project only the nearby entrance or the one fading after the 8 m hold. A route change or
## jump drops the old point, and a second close turn waits for the first marker's fade.
func _entrance_tick(dt: float) -> void:
	var had_entrance := _entrance.is_finite()
	var near := false
	if _next >= 0 and _shown.off_d <= ON_ROUTE_M:
		var t: Dictionary = _shown.turns[_next]
		var approach := float(t["end"] if int(t["exit"]) > 0 else t["at"])
		near = approach - _shown.along <= ENTRANCE_RANGE and (int(t["side"]) != 0 or int(t["exit"]) > 0)
	if not near and not had_entrance:
		return
	if _arrow_jump or _shown == null or _shown.off_d > ON_ROUTE_M or not hud.turn_entrance_enabled():
		_entrance = Vector3.INF
		_entrance_fade = 0.0
	else:
		var nearby := Vector3.INF
		var street := ""
		var passed := false
		if near:
			var t: Dictionary = _shown.turns[_next]
			nearby = _shown.entrance_of(t)
			passed = _shown.along >= float(t.get("entrance_start", t["end"])) + RouteTrack.TURN_PAST
			if passed:
				nearby = Vector3.INF
			street = t.get("entrance_street", "")
		if had_entrance and nearby != _entrance and _entrance_fade == 0.0:
			var past := (_next if _next >= 0 else _shown.turns.size()) - 1
			if passed:
				past = _next
			if past >= 0 and _shown.turns[past].get("entrance", Vector3.INF) == _entrance:
				_entrance_fade = ENTRANCE_FADE_S
		if _entrance_fade > 0.0:
			_entrance_fade = maxf(0.0, _entrance_fade - dt)
			if _entrance_fade == 0.0:
				_entrance = Vector3.INF
		else:
			_entrance = nearby
			_entrance_street = street
	if _entrance.is_finite():
		var screen := _steady_entrance(project_entrance.call(_entrance), dt)
		var alpha := _entrance_fade / ENTRANCE_FADE_S if _entrance_fade > 0.0 else 1.0
		hud.set_turn_entrance(screen, _entrance_street, alpha)
	elif had_entrance:
		hud.set_turn_entrance(Vector2.INF, "", 0.0)


## The sight test held steady: a new entrance takes the raw answer at once; after that the answer
## flips only once the raw one has stayed different ENTRANCE_STEADY_S. While it holds "seen" through a
## brief block, the name stays at the entrance's plain projection (INF behind the camera).
func _steady_entrance(raw: Vector2, dt: float) -> Vector2:
	var seen := raw.is_finite()
	if _entrance != _entrance_seen_at:
		_entrance_seen_at = _entrance
		_entrance_seen = seen
		_entrance_seen_t = 0.0
	elif seen != _entrance_seen:
		_entrance_seen_t += dt
		if _entrance_seen_t >= ENTRANCE_STEADY_S:
			_entrance_seen = seen
			_entrance_seen_t = 0.0
	else:
		_entrance_seen_t = 0.0
	if not _entrance_seen:
		return Vector2.INF
	if seen:
		return raw
	return entrance_projection.call(_entrance) if entrance_projection.is_valid() else Vector2.INF


## Main's HUD projection of the entrance, INF behind the camera or off the safe area.
func _entrance_on_screen(at: Vector3, camera: Camera3D) -> Vector2:
	if camera.is_position_behind(at):
		return Vector2.INF
	var screen: Vector2 = project.call(at)
	return screen if (hud.safe_rect() as Rect2).has_point(screen) else Vector2.INF


## Use main's HUD projection and check the camera's sightline just above the lane surface.
## The lift keeps the road collider out of the test for the roof or deck covering it.
func _visible_entrance(at: Vector3, camera: Camera3D) -> Vector2:
	var screen := _entrance_on_screen(at, camera)
	if not screen.is_finite():
		return Vector2.INF
	_entrance_ray.to = at + Vector3.UP * 0.35
	_entrance_ray.from = camera.project_ray_origin(camera.unproject_position(_entrance_ray.to))
	var space := camera.get_world_3d().direct_space_state
	return screen if space.intersect_ray(_entrance_ray).is_empty() else Vector2.INF


## A missed turn can be apparent before the car is fully off the line.
func _leaving(track: RouteTrack, heading: Vector2) -> bool:
	if track.pts.size() < 2 or track.off_d <= MISSED_M or _speed <= 3.0:
		return false
	# Both segments can project to the same corner. Read the road ahead of that point.
	var here := track.point_along(track.along)
	var next := track.point_along(track.along + 1.0)
	var way := (next - here).normalized() if next != here else track.way()
	return heading.dot(way) < 0.3


## The arrow's way on the map (`arrow_way`), turned toward the guide point (else straight at the goal)
## at most SLEW_ON rad/s on the route and SLEW_OFF off it: a player who goes their own way sees the
## arrow come round calmly, never snap (guidance-edge-cases.md 11, 12); a new goal or a tow at once.
func _turn_arrow(car: Vector2, at: Vector2, dt: float) -> void:
	var aim := guide if guide != Vector2.INF else at
	if aim == Vector2.INF or aim.distance_to(car) < 1.0:
		return
	var want := (aim - car).normalized()
	if _arrow_jump or arrow_way == Vector2.ZERO:
		arrow_way = want
		return
	var rate := SLEW_ON if on_route else SLEW_OFF
	arrow_way = Vector2.from_angle(rotate_toward(arrow_way.angle(), want.angle(), rate * dt))


## The guide point ahead and the turn hint (only on the route), on `track`.
func _guide_on(track: RouteTrack) -> void:
	var a := track.along
	var look := clampf(_speed * LOOK_S, LOOK_MIN, LOOK_MAX)
	var g := a + look
	if _next >= 0:
		var t: Dictionary = track.turns[_next]
		var look_at := float(t.get("look_at", t["at"]))
		if not bool(t.get("trimmed", false)) and look_at < a + look:
			g = minf(g, float(t.get("look_end", t["end"])) + PAST_TURN)
			# A turn that bends back (two turns at a dual carriageway, a slip road): past it the point
			# lies behind the car, so the arrow points at the junction itself until the car is there.
			var head := _heading()
			var p := track.point_along(minf(g, track.total()))
			if head != Vector2.ZERO and look_at > a + 3.0 and absf(head.angle_to(p - car_at())) > deg_to_rad(BACK_DEG):
				g = minf(g, look_at + 3.0)
		var d := maxf(0.0, float(t["at"]) - a)
		if on_route and d <= _hint_range() and (int(t["side"]) != 0 or int(t["exit"]) > 0):
			turn_m = d
			hint_side = int(t["side"])
			hint_exit = int(t["exit"])
			hint_street = track.street_of(t, PAST_TURN)
			hint_then = _following_side(track, _next)
	guide = track.point_along(minf(g, track.total()))


func _hint_range() -> float:
	return clampf(_speed * HINT_S, LENS_HINT_MIN if _street_view() else HINT_MIN, HINT_MAX)


func _following_side(track: RouteTrack, next: int) -> int:
	if next + 1 < track.turns.size():
		var following: Dictionary = track.turns[next + 1]
		if float(following["at"]) - float(track.turns[next]["end"]) <= _hint_range():
			return int(following["side"])
	return 0


## The last stretch's line test, kept CLEAR_EVERY s.
func _clear_to(dt: float, car: Vector2, at: Vector2) -> bool:
	_clear_t -= dt
	if _clear_t <= 0.0:
		_clear_t = CLEAR_EVERY
		_clear_ok = bool(line_clear.call(car, at))
	return _clear_ok


## The physics ray at the car's height over the ground (buildings, walls, fences, kerb barriers),
## from a few metres out (not the car itself) to the goal.
func _ray_clear(a: Vector2, b: Vector2) -> bool:
	if not is_inside_tree() or a.distance_to(b) < 6.0:
		return true
	var world := get_viewport().find_world_3d()
	if world == null:
		return true
	var y := _car_y()
	if is_nan(y):
		return true
	var from := a + (b - a).normalized() * 4.0
	var q := PhysicsRayQueryParameters3D.create(Vector3(from.x, y + 1.0, from.y), Vector3(b.x, y + 1.0, b.y))
	return world.direct_space_state.intersect_ray(q).is_empty()


func car_at() -> Vector2:
	return hud.minimap_car()


## The registry's target (INF: none).
func markers_target() -> Vector2:
	return (hud.markers as MapMarkers).destination


## `arrow_flips`: the arrow's way (`arrow_way`) and the car's way
## sampled every 0.25 s; the arrow turning more than FLIP_DEG from a way it had within FLIP_S while
## the car itself turned less than FLIP_CAR_DEG (a swing the car's own turn does not explain: a
## re-plan's, a flip-flop's) counts once.
func _flips(car: Vector2) -> void:
	if arrow_way == Vector2.ZERO or markers_target() == Vector2.INF:
		_flip_t = PackedFloat32Array()
		_flip_a = PackedFloat32Array()
		_flip_h = PackedFloat32Array()
		return
	if _clock < _flip_next:
		return
	_flip_next = _clock + 0.25
	var ang := arrow_way.angle()
	var head := _heading().angle()
	for i in _flip_t.size():
		if _clock - _flip_t[i] <= FLIP_S and absf(angle_difference(_flip_a[i], ang)) > deg_to_rad(FLIP_DEG + FLIP_MARGIN_DEG) \
				and absf(angle_difference(_flip_h[i], head)) < deg_to_rad(FLIP_CAR_DEG):
			arrow_flips += 1
			flip_log.append("%d,%d at %.1f s %.0f°>%.0f° %s" % [roundi(car.x), roundi(car.y), _clock, rad_to_deg(_flip_a[i]), rad_to_deg(ang), "straight" if straight else "road"])
			print("target route: arrow flip %d at %d,%d (%.0f° to %.0f°, %.0f m off the route, %s)" % [arrow_flips, roundi(car.x), roundi(car.y),
					rad_to_deg(_flip_a[i]), rad_to_deg(ang), _off_d, "straight" if straight else "on the road"])
			_flip_t = PackedFloat32Array()
			_flip_a = PackedFloat32Array()
			_flip_h = PackedFloat32Array()
			break
	_flip_t.append(_clock)
	_flip_a.append(ang)
	_flip_h.append(head)
	while _flip_t.size() > 0 and _clock - _flip_t[0] > FLIP_S:
		_flip_t.remove_at(0)
		_flip_a.remove_at(0)
		_flip_h.remove_at(0)


## The HUD's road arrow: the guide's way on the screen (from the car's spot to the guide point's),
## on route or not, the road metres, the hint; a jump (a new goal, a tow) turns it at once.
func _to_hud(car: Vector2, at: Vector2, dt: float) -> void:
	if not hud.has_method("set_guide"):
		return
	var ok := at.is_finite() and guide != Vector2.INF and project.is_valid() and arrow_way != Vector2.ZERO
	var dir := Vector2.ZERO
	var s0 := Vector2.INF
	var near_lane := false
	var y := _y_prev if is_finite(_y_prev) else 0.0
	var car_world := Vector3(car.x, y, car.y)
	var roof := Vector2.INF
	var lens := _street_view()
	var inside := lens and _camera.near < 0.1
	if ok or (project.is_valid() and hud.has_method("needs_nav_car_screen") and hud.needs_nav_car_screen()):
		s0 = project.call(car_world)
		if lens and not inside:
			roof = project.call(car_world + Vector3.UP * 1.7)
	if ok:
		var s1: Vector2 = project.call(Vector3(car.x + arrow_way.x * 30.0, y, car.y + arrow_way.y * 30.0))
		dir = (s1 - s0).normalized()
		ok = dir != Vector2.ZERO
		near_lane = on_route and _near_road(car_world)
	var junction: Vector2 = _shown.turns[_next]["junction"] if _next >= 0 else Vector2.INF
	var measured := -1.0 if road_m == 0.0 and at.distance_to(car) > LEG_ARRIVE_M else road_m
	hud.set_guide(ok, dir, on_route, measured, hint_side if not straight else 0, hint_then, hint_street, hint_exit,
			dt, _arrow_jump or at == Vector2.INF, turn_m, s0, near_lane, junction, _measured_leg, roof, inside)


## A point on a lane-backed route segment is already within ON_ROUTE_M of the road.
## For other segments, check the actual road so an open-ground connector keeps the edge arrow.
func _near_road(car: Vector3) -> bool:
	var ids := _shown.ids
	var k := _shown.seg
	if not ids.is_empty() and ids[k] >= 0 and ids[k + 1] >= 0:
		return true
	if _clock >= _lane_test_t or car.distance_squared_to(_lane_test_at) >= 25.0 or _arrow_jump:
		_lane_test_t = _clock + FRESH_S
		_lane_test_at = car
		_lane_near = not graph.snap(Vector2(car.x, car.z), OFFROAD_M, Vector2.ZERO, false, false,
				false, false, car.y if vehicle.is_valid() else INF).is_empty()
	return _lane_near
