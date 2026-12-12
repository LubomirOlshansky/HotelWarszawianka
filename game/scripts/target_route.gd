extends Node
## The road route to the active target (TD-13 step 4, docs/architecture/map-markers.md): every
## target the maps pin (the marker registry's TARGET mark, main.gd `_put_target`) gets the dotted
## way there by road on the minimap and the full map, not only the ones whose activity draws its
## own (jobs.gd's deliveries, the street races, Łuber; those keep theirs and this one steps
## aside while one is on). Before it, a rescue, a tour stop, a quest pin or the guide's next place
## had only the straight edge arrow, through blocks and against one-way streets.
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
## on the route (whichever owner's route holds the HUD's slot, when it ends at the target) about
## LOOK_S seconds ahead (LOOK_MIN..LOOK_MAX m), pinned PAST_TURN m past the next turn so the edge
## arrow points into the turn, not across the corner; `hud.set_guide` gets its direction on the
## screen, whether the car is on the route, the road metres left and the turn hint (the side and
## the next street's name, HINT_M before the turn). The edge cases (guidance-edge-cases.md):
##   - re-plan hysteresis: the route on show changes only when the car has been OFF_M off it for
##     OFF_S, or a walk from the car is shorter by BETTER_SHARE / BETTER_M (so it never flips
##     between two near-equal ways); not while the car jumps, falls or stands pinned;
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
const LaneGraph := preload("res://scripts/lane_graph.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")

## The owner name on the HUD's route slot.
const OWNER := "target"
## A goal further than this from every road (m) gets no route (the straight arrow and pin only).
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
## The turn hint shows this far (m) before the turn; a second turn this close after it shows too
## ("← potem →").
const HINT_M := 80.0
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
## A lane at another level than the car (m) is not the car's (a road under a bridge, a tunnel).
const LEVEL_M := 4.0
## A car that moved more than this (m) in one step was moved (a tow, a respawn): re-plan at once.
const JUMP_M := 40.0
## Re-planning waits while the car rises or falls faster than this (m/s) or stands under PINNED (m/s).
const AIR_VS := 3.0
const PINNED := 0.5
## An arrow flip: the arrow's way turned more than FLIP_DEG within FLIP_S s.
const FLIP_DEG := 90.0
const FLIP_S := 2.0
const FLIP_CAR_DEG := 45.0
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
var _since := 0.0
var _measured_leg := 0
## How many searches so far (a check reads it).
var searches := 0
## The road arrow (2026-12-03). The vehicle's position (main.gd `_vehicle_position`; null in the
## checks: no level test) and the camera's projection of a world point to HUD pixels (null: no HUD
## arrow, the checks read `guide_point`).
var vehicle: Callable
var project: Callable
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
var straight := false
## The route on show (ours) and its points' edges; the off-route timer and the re-plan timer.
var _shown := PackedVector2Array()
var _shown_ids := PackedInt32Array()
var _off_t := 0.0
var _plan_t := 0.0
## The car: last position, smoothed speed (m/s), its way of moving, vertical speed; a jump seen.
var _car_prev := Vector2.INF
var _y_prev := NAN
var _speed := 0.0
var _vs := 0.0
var _move_dir := Vector2.ZERO
var _jumped := false
## Astra bug hunt 2026-12-07 C15: the guide and the HUD still need the jump after the line updates.
var _arrow_jump := false
## The slot's route as the arrow sees it (route_track.gd), the last walk from the car (ours, every
## REFRESH s) and its view, and the car's distance from the route on show.
var _main: RouteTrack
var _fresh := PackedVector2Array()
var _fresh_ids := PackedInt32Array()
var _alt: RouteTrack
var _off_d := INF
## When the last walk was made (`_clock`), and how soon a car off the route may walk again (s).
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


func _init(the_hud: Node = null, lane_graph: LaneGraph = null, vehicle_at := Callable(), to_screen := Callable()) -> void:
	hud = the_hud
	graph = lane_graph
	vehicle = vehicle_at
	project = to_screen
	line_clear = _ray_clear
	name = "target_route"
	add_to_group("route_guide")  # crash_scenes.gd places its scenes along this route
	if graph != null:
		_line = RouteLine.new(graph)
		_main = RouteTrack.new(graph)
		_alt = RouteTrack.new(graph)


func _process(dt: float) -> void:
	tick(dt)


## One step: the route to the registry's target from the HUD's car, or none; then the guide.
func tick(dt: float) -> void:
	if hud == null or _line == null:
		return
	var markers: MapMarkers = hud.markers
	var at := markers.target()
	_car_tick(dt)
	var other: bool = not (hud.minimap_route() as PackedVector2Array).is_empty() and hud.minimap_route_owner() != OWNER
	if at == Vector2.INF or bool(hud.flying) or other:
		_off()
	else:
		_since += dt
		if _goal == Vector2.INF or (at.distance_to(_goal) > REGOAL_M and _since >= REGOAL_S) or at.distance_to(_goal) > 400.0:
			if not _search(at):
				_off()
				_goal = at  # no road near: don't search again until it moves
		if _line.active():
			_plan(dt, markers.target_colour())
	_guide_tick(dt, at)
	_measured_leg = markers.target_generation


## The search to the goal's nearest lane point; false when no road is near it.
func _search(at: Vector2) -> bool:
	_goal = at
	_since = 0.0
	_shown = PackedVector2Array()
	_jumped = true
	_arrow_jump = true
	var hit := graph.snap(at, SNAP_M, Vector2.ZERO, true)
	if hit.is_empty():
		return false
	searches += 1
	var t0 := Time.get_ticks_usec()
	_line.to_lane(int(hit[0]), float(hit[2]), at)
	print("target route: search %d to %d,%d in %.1f ms" % [searches, roundi(at.x), roundi(at.y), (Time.get_ticks_usec() - t0) / 1000.0])
	return true


func _off() -> void:
	if _line != null and _line.active():
		_line.clear()
	_goal = Vector2.INF
	_shown = PackedVector2Array()
	_shown_ids = PackedInt32Array()
	_fresh = PackedVector2Array()
	if hud != null:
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
		else:
			_speed = lerpf(_speed, step / dt, 1.0 - exp(-dt * 4.0))
			if step > 0.02:
				_move_dir = _move_dir.lerp((car - _car_prev) / step, 1.0 - exp(-dt * 6.0)).normalized()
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
	if _speed > 1.5 and _move_dir != Vector2.ZERO:
		return _move_dir
	return (hud.minimap_heading() as Vector2).normalized()


## The re-plan (ours only): every REFRESH s a walk from the car (no search), shown when it is the
## first, the car was moved, it has been off the route on show, or it is clearly shorter; else the
## route on show is trimmed to the car and kept.
func _plan(dt: float, colour: Color) -> void:
	_off_t = _off_t + dt if _off_d > OFF_M else 0.0
	_plan_t += dt
	if not _shown.is_empty() and _plan_t < RouteLine.REFRESH and not _jumped:
		return
	_plan_t = 0.0
	var car: Vector2 = hud.minimap_car()
	var frozen := absf(_vs) > AIR_VS or (_speed < PINNED and not _shown.is_empty() and _off_d < OFF_M)
	if frozen and not _jumped:
		_publish(_trimmed(), _shown_ids_trimmed(), colour)
		return
	var cand := _candidate(car)
	var ids := _line.ids
	_fresh = cand
	_fresh_ids = ids
	_fresh_at = _clock
	if _shown.is_empty() or _jumped:
		_jumped = false
		_publish(cand, ids, colour)
		return
	var left := _left()
	var better := maxf(BETTER_FLOOR, minf(BETTER_M, left * BETTER_SHARE))
	if _off_t > OFF_S or _length(cand) < left - better:
		replans += 1
		_off_t = 0.0
		print("target route: re-plan %d (%.0f m off, %.0f m left, %.0f m new)" % [replans, _off_d, left, _length(cand)])
		_publish(cand, ids, colour)
	else:
		_publish(_trimmed(), _shown_ids_trimmed(), colour)


func _publish(pts: PackedVector2Array, ids: PackedInt32Array, colour: Color) -> void:
	_shown = pts
	_shown_ids = ids
	hud.set_minimap_route(pts, colour, OWNER)


## The walk from the car now: from its lane (ahead along its way, at its level), or off the roads
## to the best road entry or straight at a near goal over clear ground.
func _candidate(car: Vector2) -> PackedVector2Array:
	var heading := _heading()
	if graph.snap(car, OFFROAD_M, Vector2.ZERO, true).is_empty():
		if car.distance_to(_goal) <= OPEN_M and line_clear.call(car, _goal):
			return _line.from_lane(-1, 0.0, PackedVector2Array([car]))
		var entry := _entry(car)
		if not entry.is_empty():
			return _line.from_lane(int(entry[0]), float(entry[2]), PackedVector2Array([car]), UTURN_M)
	var hit := _snap_car(car, heading)
	if hit.is_empty():
		return _line.from_lane(-1, 0.0, PackedVector2Array([car]))
	return _line.from_lane(int(hit[0]), float(hit[2]), PackedVector2Array(), UTURN_M)


## The car's lane point: ahead along its way first, then round it; one at the car's level (a road
## under a bridge or in a tunnel is not the car's) before any other.
func _snap_car(car: Vector2, heading: Vector2) -> Array:
	var y := _car_y()
	var tries: Array = []
	if heading != Vector2.ZERO:
		tries.append([car, RouteLine.SNAP, heading])
		tries.append([car + heading * RouteLine.AHEAD, RouteLine.SNAP, heading])
	tries.append([car, RouteLine.SNAP * 1.5, Vector2.ZERO])
	var first: Array = []
	for t: Array in tries:
		for level: bool in [false, true]:
			var hit := graph.snap(t[0], t[1], t[2], true, level, level)
			if hit.is_empty():
				continue
			if is_nan(y) or absf(graph.height(int(hit[0]), float(hit[2])) - y) < LEVEL_M:
				return hit
			if first.is_empty():
				first = hit
	return first


## Off the roads: the lane point round the car that leads best to the goal (the way there over the
## ground, weighed up, plus the road metres from it), in play, preferring one over clear ground.
func _entry(car: Vector2) -> Array:
	var best: Array = []
	var best_cost := INF
	for r: float in [25.0, 50.0, 90.0, 140.0]:
		for k in 12:
			var p := car + Vector2.from_angle(k * TAU / 12.0) * r
			var hit := graph.snap(p, 30.0, Vector2.ZERO, true)
			if hit.is_empty():
				continue
			var q := graph.point_at(int(hit[0]), float(hit[2]))
			if not graph.in_play(q):
				continue
			var left := _line.remaining(int(hit[0]), float(hit[2]))
			if left == INF:
				continue
			var cost := car.distance_to(q) * 1.5 + left
			if cost < best_cost and not line_clear.call(car, q):
				cost += 300.0
			if cost < best_cost:
				best_cost = cost
				best = hit
	return best


## The route on show from the car's spot on it (the part behind dropped).
func _trimmed() -> PackedVector2Array:
	if _shown.size() < 2 or _main.seg <= 0 or _main.pts != _shown:
		return _shown
	return _shown.slice(_main.seg)


func _shown_ids_trimmed() -> PackedInt32Array:
	if _shown_ids.size() != _shown.size() or _main.seg <= 0 or _main.pts != _shown:
		return _shown_ids
	return _shown_ids.slice(_main.seg)


static func _length(pts: PackedVector2Array) -> float:
	var l := 0.0
	for k in pts.size() - 1:
		l += pts[k].distance_to(pts[k + 1])
	return l


## The metres left along the route on show from the car's spot on it.
func _left() -> float:
	if _main.pts != _shown or _shown.size() < 2:
		return _length(_shown)
	return _main.total() - _main.along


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
	var left := road_m if id != 0 and id == _measured_leg else -1.0
	var complete := left == 0.0 and markers.destination.distance_to(hud.minimap_car()) <= LEG_ARRIVE_M
	return {"id": id, "goal": markers.destination, "left": left, "complete": complete}


## The guide (every frame, no search): the car's spot on the slot's route, the guide point ahead,
## the turn hint, on route or not; then the HUD. Off the route on show (ours) while a re-plan waits
## for its hysteresis, the arrow already follows the last walk from the car (`_fresh`), so it never
## points back at the old route and then forward again (no "wrong way", no swing).
func _guide_tick(dt: float, at: Vector2) -> void:
	_clock += dt
	guide = Vector2.INF
	on_route = false
	road_m = -1.0
	hint_side = 0
	hint_then = 0
	hint_street = ""
	hint_exit = 0
	straight = false
	var car: Vector2 = hud.minimap_car()
	var route: PackedVector2Array = hud.minimap_route()
	if at != Vector2.INF and not bool(hud.flying) and route.size() >= 2 and route[route.size() - 1].distance_to(at) <= END_M:
		var ours: bool = hud.minimap_route_owner() == OWNER
		_main.set_route(route, _shown_ids if ours else PackedInt32Array())
		_main.project(car)
		_off_d = _main.off_d
		var track := _main
		# Off the route: too far from it, or past a turn the car did not take (still near the line,
		# but going across the route's way: the arrow would point back at the junction just passed).
		var leaving := _off_d > MISSED_M and _speed > 3.0 and _heading().dot(_main.way()) < 0.3
		if ours and (_off_d > ON_ROUTE_M or leaving) and _line.active():
			if _fresh.size() >= 2:
				_alt.set_route(_fresh, _fresh_ids)
				_alt.project(car)
			var stale := _fresh.size() < 2 or _alt.off_d > ON_ROUTE_M or (_alt.off_d > MISSED_M and _heading().dot(_alt.way()) < 0.3)
			if stale and _clock - _fresh_at >= FRESH_S:
				# The last walk is from before the car left: walk again from where it is now.
				_fresh = _candidate(car)
				_fresh_ids = _line.ids
				_fresh_at = _clock
				_alt.set_route(_fresh, _fresh_ids)
				_alt.project(car)
			if _fresh.size() >= 2 and _fresh != route:
				track = _alt
		road_m = maxf(0.0, track.total() - track.along)
		on_route = track == _main and _off_d <= ON_ROUTE_M and not leaving and _heading().dot(track.way()) > 0.5
		if car.distance_to(at) <= FINAL_M and _clear_to(dt, car, at):
			guide = at
			straight = true
		else:
			_guide_on(track)
	else:
		_off_d = INF
		_clear_t = 0.0
	_turn_arrow(car, at, dt)
	_flips(car)
	_to_hud(car, at, dt)
	_arrow_jump = false
	_jumped = false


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
	var next := track.next_turn()
	if next >= 0:
		var t: Dictionary = track.turns[next]
		if float(t["at"]) < a + look:
			g = minf(g, float(t["end"]) + PAST_TURN)
			# A turn that bends back (two turns at a dual carriageway, a slip road): past it the point
			# lies behind the car, so the arrow points at the junction itself until the car is there.
			var head := _heading()
			var p := track.point_along(minf(g, track.total()))
			if head != Vector2.ZERO and float(t["at"]) > a + 3.0 and absf(head.angle_to(p - car_at())) > deg_to_rad(BACK_DEG):
				g = minf(g, float(t["at"]) + 3.0)
		if on_route and float(t["at"]) - a <= HINT_M and (int(t["side"]) != 0 or int(t["exit"]) > 0):
			hint_side = int(t["side"])
			hint_exit = int(t["exit"])
			hint_street = track.street_of(t, PAST_TURN)
			if next + 1 < track.turns.size():
				var t2: Dictionary = track.turns[next + 1]
				if float(t2["at"]) - float(t["end"]) <= HINT_M:
					hint_then = int(t2["side"])
	guide = track.point_along(minf(g, track.total()))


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
	return (hud.markers as MapMarkers).target()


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
		if _clock - _flip_t[i] <= FLIP_S and absf(angle_difference(_flip_a[i], ang)) > deg_to_rad(FLIP_DEG) \
				and absf(angle_difference(_flip_h[i], head)) < deg_to_rad(FLIP_CAR_DEG):
			arrow_flips += 1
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
	if ok:
		var y := _car_y()
		y = 0.0 if is_nan(y) else y
		var s0: Vector2 = project.call(Vector3(car.x, y, car.y))
		var s1: Vector2 = project.call(Vector3(car.x + arrow_way.x * 30.0, y, car.y + arrow_way.y * 30.0))
		dir = (s1 - s0).normalized()
		ok = dir != Vector2.ZERO
	hud.set_guide(ok, dir, on_route, road_m, hint_side if not straight else 0, hint_then, hint_street, hint_exit,
			dt, _arrow_jump or at == Vector2.INF)
