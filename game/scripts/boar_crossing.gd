extends RefCounted
## A sow and her piglets cross a straight piece of road on the street-moment beat. Traffic owns
## their stop lines. The family has no physics bodies and uses the park boars' single toy mesh.

const Models := preload("res://scripts/boar_models.gd")
const Boars := preload("res://scripts/dziki_rules.gd")
const Buffers := preload("res://scripts/instance_buffers.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Ahead := preload("res://scripts/route_ahead.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")

const KIND := &"boar_crossing"
const COUNT := 7
const HARD_END := 12.0
## The old four-lane crossing cleared in 7.5 s. Keep that limit if nobody comes within waiting range.
const UNATTENDED_END := 7.5
const UNATTENDED_EXIT := 3.2
const START_NEAR := 55.0
const START_FAR := 85.0
const ARRIVE := 24.0
const WAIT_NEAR := 40.0
const WAIT_MAX := 6.0
const LEAVE_TIME := 4.0
const BOLT_NEAR := 12.0
const BUNCH_GAP := 0.48
const TURN_BACK := 0.38
const SOW_SCALE := 1.15
const PIGLET_SCALE := 1.25
const MOUTH := 13.0
const VERGE := 1.5
const COLOUR := Color("#d1a56c")

var life: Node
var on := true
var ready_at := 0.0
var sent := 0
var age := 0.0
var site := {}
var positions := PackedVector3Array()
var fleeing := false
var _rails: Array[PackedVector2Array] = []
var _rail_bounds: Array[Rect2] = []
var _parks: Array[PackedVector2Array] = []
var _park_bounds: Array[Rect2] = []
var _family: Array[Dictionary] = []
var _cursor := PackedFloat32Array()
var _phases := PackedFloat32Array()
var _escape := PackedFloat32Array()
var _mm: MultiMesh
var _instance: RID
var _material: ShaderMaterial
var _buf := PackedFloat32Array()
var _pause_at := INF
var _arrive_at := INF
var _leave_at := INF
var _clear_at := INF
var _walk_out := 0.0
var _tail_turn := 0.0
var _stopped := 0.0
var _last_closing := 0.0
var _honk_until := -INF
var _said := false
var _player_near := false
var _last_horn := 0.0
var _honks := 0
var _honk_limit := 2
var _speaker: Traffic.Driver
var _speaker_generation := -1


func _init(owner: Node) -> void:
	life = owner


func setup(world: World3D, data: Dictionary) -> void:
	for row: Dictionary in data.get("trams", []):
		if int(row.get("dk", -1)) < 0:
			_index_shape(row["p"], _rails, _rail_bounds)
	for row: Dictionary in data.get("areas", []):
		if String(row.get("k", "")) in ["park", "grass", "wood"]:
			_index_shape(row["p"], _parks, _park_bounds)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	Buffers.prepare(_mm)
	_mm.mesh = Models.mesh()
	_mm.instance_count = COUNT
	_mm.visible_instance_count = 0
	_buf.resize(COUNT * 16)
	_cursor.resize(COUNT)
	_phases.resize(COUNT)
	_escape.resize(COUNT)
	positions.resize(COUNT)
	_material = Models.material().duplicate() as ShaderMaterial
	_material.set_shader_parameter(&"street_family", true)
	if world != null:
		_instance = RenderingServer.instance_create2(_mm.get_rid(), world.scenario)
		RenderingServer.instance_geometry_set_material_override(_instance, _material.get_rid())
		RenderingServer.instance_geometry_set_cast_shadows_setting(_instance, RenderingServer.SHADOW_CASTING_SETTING_OFF)
		RenderingServer.instance_set_visible(_instance, false)


func dispose() -> void:
	if _instance.is_valid():
		RenderingServer.free_rid(_instance)
		_instance = RID()


static func _index_shape(flat: Array, shapes: Array[PackedVector2Array], bounds: Array[Rect2]) -> void:
	if flat.size() < 4:
		return
	var points := PackedVector2Array()
	var box := Rect2(Vector2(flat[0], flat[1]), Vector2.ZERO)
	for i in range(0, flat.size() - 1, 2):
		var p := Vector2(flat[i], flat[i + 1])
		points.append(p)
		box = box.expand(p)
	shapes.append(points)
	bounds.append(box)


func active() -> bool:
	return not site.is_empty()


func rested() -> bool:
	return life._clock >= ready_at


## Aim five seconds down the route, with room for the family to step out from the verge.
func send(v: Array, near: bool, peers: Array) -> bool:
	if not on or life._big_out() or life._peer_active() or not rested() or not _family.is_empty() or life._quiet_new(v) or _mm == null:
		return false
	var car: Node3D = life.car
	var facing := -car.global_basis.z
	var p: Vector3 = v[0]
	var ask := Ahead.Request.new()
	ask.arrival = Vector2(START_NEAR, START_FAR)
	var wanted := clampf(float(v[1]) / 3.6 * 5.0, START_NEAR, START_FAR)
	ask.end_room = MOUTH
	var best := {}
	var best_score := INF
	for c: Dictionary in Ahead.candidates(life.graph, {}, p, Vector2(facing.x, facing.z), 1.0, ask):
		var trial := _site(c["edge"], c["s"], c["lane"])
		if trial.is_empty():
			continue
		var at := _flat(trial["mid"])
		var gap := at.distance_to(_flat(p))
		if gap < START_NEAR - 0.1 or gap > START_FAR or (not near and not Rules.site_free(at, true, life._recency, peers)):
			continue
		var score := absf(gap - wanted) - 5.0 * int(trial["verge"])
		if score < best_score:
			best_score = score
			best = trial
	if best.is_empty():
		return false
	_begin(best)
	return true


func _site(e: int, s: float, lane := 0) -> Dictionary:
	var g: LaneGraph = life.graph
	var traffic: Traffic = life.traffic
	var mid := g.point_at(e, s)
	var direction := g.direction(e, s)
	var side := Vector2(-direction.y, direction.x)
	var low := g.lane_offset(e, 0) - g.e_lw[e] * 0.5
	var high := g.lane_offset(e, g.e_lanes[e] - 1) + g.e_lw[e] * 0.5
	var lines: Dictionary[int, float] = {e: s}
	var rev := g.e_reverse[e]
	if rev >= 0:
		var rs := g.project(rev, mid)
		var other := g.point_at(rev, rs)
		var shift := (other - mid).dot(side)
		if other.distance_to(mid) > 4.0 or g.direction(rev, rs).dot(direction) > -0.98:
			return {}
		lines[rev] = rs
		low = minf(low, shift - g.lane_offset(rev, g.e_lanes[rev] - 1) - g.e_lw[rev] * 0.5)
		high = maxf(high, shift - g.lane_offset(rev, 0) + g.e_lw[rev] * 0.5)
	for edge: int in lines:
		var at := lines[edge]
		if g.e_lanes[edge] > 2 or g.e_tn[edge] >= 0 or g.e_dk[edge] >= 0 or g.e_bridge[edge] != 0 				or at < g.e_s0[edge] + MOUTH or at > g.e_s1[edge] - MOUTH 				or g.closed_at(edge, at - 5.0) or g.closed_at(edge, at + 5.0) 				or g.direction(edge, at - 9.0).dot(g.direction(edge, at + 9.0)) < 0.98 				or not g.crossing_site_clear(edge, at, 5.0):
			return {}
	# Endpoints stand on the pavement. Painted lane centres give the edges even on an asymmetric way.
	var start := mid + side * (low - VERGE)
	var finish := mid + side * (high + VERGE)
	var span := start.distance_to(finish)
	if span > 19.0 or _rails_cross(start, finish) or not traffic.crossing_clear(lines, true):
		return {}
	var y := g.height(e, s)
	var from := _verge(start, -side, y, lines)
	var to := _verge(finish, side, y, lines)
	if from < 0 or to < 0:
		return {}
	# Start from the kerb closest to the player's lane, so the sow reaches it before the driver.
	var lane_centre := g.point_at(e, s, g.lane_offset(e, lane))
	var to_lane := start.distance_to(lane_centre)
	if to_lane > span * 0.5 or (is_equal_approx(to_lane, span * 0.5) and from < to):
		to_lane = finish.distance_to(lane_centre)
		var swap := start
		start = finish
		finish = swap
	var a := _on_ground(start, y)
	var b := _on_ground(finish, y)
	var world := traffic.get_world_3d()
	if world != null:
		var ray := PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.55, b + Vector3.UP * 0.55, 1)
		if not world.direct_space_state.intersect_ray(ray).is_empty():
			return {}
	return {"start": a, "finish": b, "mid": Vector3(mid.x, y, mid.y), "span": span, "wait": to_lane, "lines": lines, "verge": maxi(from, to)}


func _rails_cross(from: Vector2, to: Vector2) -> bool:
	var box := Rect2(from, Vector2.ZERO).expand(to).grow(2.0)
	for i in _rails.size():
		if not _rail_bounds[i].grow(1.8).intersects(box):
			continue
		var rail := _rails[i]
		for j in rail.size() - 1:
			var near := Geometry2D.get_closest_points_between_segments(from, to, rail[j], rail[j + 1])
			if near[0].distance_squared_to(near[1]) < 2.25:
				return true
	return false


## Keep the pavement clear of adjoining roads and shores. Prefer a park, then a wide verge.
func _verge(p: Vector2, out: Vector2, y: float, edges: Dictionary[int, float]) -> int:
	var traffic: Traffic = life.traffic
	var g: LaneGraph = life.graph
	var map := traffic.map
	if not g.in_play(p) or (map != null and map.has_method("shore_distance") and map.shore_distance(p.x, p.y) > 0.0):
		return -1
	for metres: float in [0.0, 3.0]:
		var q := p + out * metres
		var hit := g.snap(q, 3.0, Vector2.ZERO, false, false, false, false, y)
		if not hit.is_empty() and not edges.has(hit[0]):
			return -1 if metres == 0.0 else 0
	var behind := p + out * 3.0
	for i in _parks.size():
		if _park_bounds[i].has_point(behind) and Geometry2D.is_point_in_polygon(behind, _parks[i]):
			return 2
	if map != null and map.has_method("ground_mix_at"):
		var mix: Vector2 = map.ground_mix_at(behind)
		if mix.x > 0.35:
			return 2
		if mix.y > 0.3:
			return 0
	return 1


func _on_ground(p: Vector2, road_y: float) -> Vector3:
	var map: Node3D = life.traffic.map
	var y: float = map.ground_height(p.x, p.y) if map != null else road_y
	return Vector3(p.x, clampf(y + 0.04, road_y - 0.1, road_y + 0.2), p.y)


func _begin(chosen: Dictionary) -> void:
	site = chosen
	age = 0.0
	fleeing = false
	_honks = 0
	_pause_at = INF
	_arrive_at = INF
	_leave_at = INF
	_clear_at = HARD_END
	_stopped = 0.0
	_last_closing = 0.0
	_honk_until = -INF
	_said = false
	_player_near = false
	_speaker = null
	_speaker_generation = -1
	_last_horn = -INF
	var rng: RandomNumberGenerator = life._rng
	_family = Boars.family(rng, COUNT, false, 5)
	_honk_limit = rng.randi_range(2, 3)
	positions.fill(Vector3.INF)
	for i in _family.size():
		_cursor[i] = -0.35 - float(i) * 0.69
	_phases.fill(0.0)
	var traffic: Traffic = life.traffic
	traffic.crossing_lines = site["lines"]
	life._recency.reset_action()
	sent += 1
	_mm.custom_aabb = AABB(site["start"], Vector3.ZERO).expand(site["finish"]).grow(2.5)
	if _instance.is_valid():
		RenderingServer.instance_set_visible(_instance, true)
	var serial := sent
	_report(Exposure.Stage.PLACED)
	_report(Exposure.Stage.ACTION, func() -> Array[Vector3]:
		return [positions[0], positions[1]] if active() and sent == serial else [])
	life._log("boars %d on %s, %s" % [sent, life.graph.e_name[traffic.crossing_lines.keys()[0]], str(site["mid"])])


## The first horn holds the look for a beat, then another sends the family on. A horn in the
## danger zone still scares them away immediately.
func honk(at: Vector3) -> void:
	if not active() or fleeing or at.distance_squared_to(site["mid"]) > Boars.HORN_M * Boars.HORN_M:
		return
	var p := _flat(at)
	var line := Geometry2D.get_closest_point_to_segment(p, _flat(site["start"]), _flat(site["finish"]))
	if p.distance_squared_to(line) <= BOLT_NEAR * BOLT_NEAR:
		_flee(site["span"])
		return
	if is_finite(_leave_at):
		return
	if is_finite(_honk_until):
		_depart()
	else:
		_honk_until = age + 1.0
		_report(Exposure.Stage.RESPONDED)


func _flee(span: float) -> void:
	if fleeing:
		return
	fleeing = true
	for i in _family.size():
		_escape[i] = 0.0 if _cursor[i] < span * 0.5 else span
	_report(Exposure.Stage.RESPONDED)
	if life.sfx != null:
		life.sfx.play_at("boar_grunt", site["mid"])


func _depart() -> void:
	_leave_at = age
	var limit := HARD_END if _player_near else UNATTENDED_END
	_clear_at = minf(limit, minf(_arrive_at, age) + LEAVE_TIME)
	var tail := _family.size() - 1
	var span: float = site["span"]
	_tail_turn = maxf(0.0, _cursor[tail] - 0.7)
	_walk_out = maxf(1.8, (span - _cursor[tail - 1]) / maxf(_clear_at - age - 0.2, 0.1))


## Use closing speed to start the bolt well before a fast car reaches the stripe. A driver
## already braking to a stop outside the danger zone can still see the sow waiting.
func _approach(dt: float, here: Vector2, vel: Vector2, from: Vector2, to: Vector2, span: float) -> bool:
	var nearest := Geometry2D.get_closest_point_to_segment(here, from, to)
	var gap := here.distance_to(nearest)
	var closing := vel.dot(nearest - here) / maxf(gap, 0.01)
	var brake := maxf((_last_closing - closing) / dt, 0.0)
	_last_closing = closing
	var too_fast := closing > 2.0 and gap < 4.5 + closing and closing * closing > 2.0 * brake * (gap - BOLT_NEAR)
	if closing > 0.65 and (gap <= BOLT_NEAR or too_fast):
		_flee(span)
	var soon := here + vel * maxf(dt * 2.0, 0.12)
	var sweep := Geometry2D.get_closest_points_between_segments(here, soon, from, to)
	if sweep[0].distance_squared_to(sweep[1]) < 4.2 * 4.2:
		return false
	_player_near = _player_near or gap <= WAIT_NEAR
	_stopped = _stopped + dt if gap <= WAIT_NEAR and vel.length_squared() <= 0.65 * 0.65 else 0.0
	if not is_finite(_arrive_at):
		if gap <= ARRIVE:
			_arrive_at = age
		elif _stopped >= 1.0:
			_arrive_at = age - _stopped
	return true


func frame(dt: float) -> void:
	if dt <= 0.0:
		return
	age = minf(age + dt, HARD_END)
	var traffic: Traffic = life.traffic
	if age >= _clear_at or not traffic.crossing_clear(traffic.crossing_lines, false):
		end()
		return
	var car: Node3D = life.car
	var me := car.global_position
	var from: Vector3 = site["start"]
	var to: Vector3 = site["finish"]
	var span: float = site["span"]
	var hold_m: float = site["wait"]
	var here := _flat(me)
	if absf(me.y - from.y) < 2.0 and not _approach(dt, here, _flat(traffic.player_vel), _flat(from), _flat(to), span):
		end()
		return
	if not fleeing and not is_finite(_leave_at) and is_finite(_pause_at):
		var timed_out := age - _pause_at >= WAIT_MAX
		var unattended := not _player_near and age >= UNATTENDED_END - UNATTENDED_EXIT
		if timed_out or unattended or (is_finite(_arrive_at) and age >= _honk_until):
			_depart()
	var dir := _flat(to - from).normalized()
	var yaw := Boars.yaw_of(dir)
	var drawn := 0
	for i in _family.size():
		var old := _cursor[i]
		var t := _advance(i, old, hold_m, span, dt)
		_cursor[i] = t
		if t < 0.0 or t >= span or (fleeing and t <= 0.0):
			positions[i] = Vector3.INF
			continue
		var at := from.lerp(to, t / span)
		if i > 0 and not fleeing:
			var spread := 0.29 if i % 2 == 0 else -0.29
			at += Vector3(-dir.y, 0.0, dir.x) * spread * sin(PI * t / span)
		positions[i] = at
		var face := yaw + PI if t < old else yaw
		var speed := absf(t - old) / dt
		var kind := Models.SOW if i == 0 else Models.PIGLET
		var size := SOW_SCALE if i == 0 else PIGLET_SCALE
		var waiting := not fleeing and not is_finite(_leave_at) and is_finite(_pause_at)
		var look := 0.0
		if i == 0 and waiting:
			var head := Boars.yaw_of((here - _flat(at)).normalized())
			look = clampf(wrapf(head - yaw, -PI, PI), -1.38, 1.38) * clampf((age - _pause_at) * 5.0, 0.0, 1.0)
		var gait := Models.gait(speed, size, kind)
		if i == 0 and not fleeing:
			gait = minf(gait, 1.0)
		if speed > 0.02:
			_phases[i] = fposmod(_phases[i] + absf(t - old) / Models.stride(gait, size, kind), 1.0)
		else:
			_phases[i] = Models.idle(_phases[i], dt)
		var custom := Models.custom(kind, _phases[i], gait, 0.0, i > 0, _family[i]["tone"])
		custom.b = look
		if waiting and speed <= 0.02 and (i == _family.size() - 1 or (i == 0 and age < _honk_until)):
			custom.a += 4.0
		CityLife.put(_buf, drawn, at, face, Vector3.ONE * size, custom, custom.a)
		drawn += 1
	if drawn == 0:
		# At the start they are still behind the verge. Leave the batch hidden until the sow steps out.
		if fleeing or is_finite(_leave_at):
			end()
		return
	_mm.visible_instance_count = drawn
	Buffers.send(_mm.get_rid(), _buf)


func _advance(i: int, old: float, hold_m: float, span: float, dt: float) -> float:
	if fleeing:
		return old if old < 0.0 or old >= span else move_toward(old, _escape[i], Boars.SPEED[Boars.FLEE] * dt)
	if not is_finite(_leave_at):
		var target := maxf(0.05, hold_m - float(i) * BUNCH_GAP)
		var pace := maxf(1.55, hold_m / 2.7) + (0.18 if i > 0 else 0.0)
		var next := move_toward(old, target, pace * dt)
		if i == 0 and next >= target and not is_finite(_pause_at):
			_pause_at = age
		return next
	if i < _family.size() - 1:
		return minf(span, old + _walk_out * dt)
	if age - _leave_at < TURN_BACK:
		return move_toward(old, _tail_turn, 3.4 * dt)
	var ahead := _cursor[i - 1]
	var limit := span if ahead >= span else maxf(old, ahead - BUNCH_GAP)
	return minf(limit, old + maxf(Boars.SPEED[Boars.FLEE], (span - old) / maxf(_clear_at - age - 0.08, dt)) * dt)


func step(dt: float, v: Array) -> void:
	var traffic: Traffic = life.traffic
	var me: Vector3 = v[0]
	if life._quiet_new(v):
		end()
		return
	var visible := positions[0].is_finite() and positions[1].is_finite() 			and traffic.moment_visible(positions[0], me.y) and traffic.moment_visible(positions[1], me.y)
	life._recency.observe(visible, dt, KIND, _flat(site["mid"]), true)
	if not _said and _stopped >= 0.2 and not fleeing:
		var waiting := traffic.crossing_waiter(null, me)
		if waiting != null:
			life._street_line(waiting, "boar_crossing", COLOUR)
			_said = true
	if fleeing or age < 1.8 or _honks >= _honk_limit or age - _last_horn < 1.1:
		return
	var driver := traffic.crossing_waiter(_speaker if _speaker != null and _speaker.generation == _speaker_generation else null)
	if driver == null:
		driver = traffic.crossing_waiter()
	if driver == null:
		return
	_honks += 1
	_last_horn = age
	if life.sfx != null:
		life.sfx.try_traffic_horn(driver.pos, false, -3.0, Sfx.HornReason.BOAR_CROSSING)

	_speaker = driver
	_speaker_generation = driver.generation


func end() -> void:
	var traffic: Traffic = life.traffic
	traffic.crossing_lines = {}
	_family.clear()
	site = {}
	positions.fill(Vector3.INF)
	_mm.visible_instance_count = 0
	if _instance.is_valid():
		RenderingServer.instance_set_visible(_instance, false)
	life._rest_crossing()
	_report(Exposure.Stage.CLEARED)
	life._log("boars clear in %.2f s" % age)


func _report(stage: Exposure.Stage, anchor: Variant = null) -> void:
	Exposure.report(&"road_life", KIND, sent, stage, anchor, false, "", Exposure.Moment.MAJOR, 2)


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
