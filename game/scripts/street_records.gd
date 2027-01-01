extends Node
## Passive lane timing and speed-camera receipts. The director and Messages retain their gates.

const Rules := preload("res://scripts/street_record_rules.gd")
const Pacer := preload("res://scripts/pacer.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Messages := preload("res://scripts/messages.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const STREET_KEY := "street_pb_v1"
const RADAR_KEY := "radar_pb_v1"
const RECENT_KEY := "street_last_v1"
const RECEIPT_ID := "street-record"
const SAMPLE := 0.1
const MAX_HOLE := 0.28
const CAMERA_RADIUS := 24.0
const CAMERA_REARM := 36.0
const REACTION_WAIT := 0.15
const CAMERA_SHIFT_STEP := 4.0
const CAMERA_SHIFT_STEPS := 24
const APPROACH_DISTANCES := [8.0, 12.0, 16.0, 20.0]
const APPROACH_SPEED := 40.0 / 3.6
const STOCK_TOP_SPEED := 30.0

static var unsafe_s := Pacer.num("street_records", "unsafe")
static var receipt_life := Pacer.num("street_records", "receipt_life")

signal exposure(stage: String, row: Dictionary)

var graph: LaneGraph
var map: Node3D
var zones: RefCounted
var hud: CanvasLayer
var wallet: Node
var car: CharacterBody3D
var director: RefCounted
var guide: Node
var control: Callable
var vehicle: Callable
var eligible_edges := {}
var street_names := {}
var cameras := {}
var cameras_by_edge := {}
var _settings := {"cameras": [], "bands_kmh": [25, 50]}
var _street_limit := 192
var _clock := 0.0
var spent_usec := 0
var measuring: Callable
var _unsafe_at := -INF
var _incident_pending := false
var _previous := {}
var _attempt := {}
var _pending: Array[Dictionary] = []
var _approaches := {}
var _serial := 0
var _receipt := {}
var _shown := {}
var _target := {}
var _focused := true
var _admitted := false
var _hint_edge := -1


static func make(game: Node) -> Node:
	if not game.flags.street_records or game.graph == null:
		return null
	var ctx: GameCtx = game._build_ctx()
	var roads := new()
	roads.install(ctx, game.activities, game.first10, game.ped_zones)
	if not ctx.flags.bench and not ctx.flags.probe:
		roads.control = func() -> bool:
			return game._started and not game._opening_on and game.car.visible \
					and not (game.fotka != null and game.fotka.is_open()) \
					and not (game.promo != null and game.promo.holds_car()) \
					and not (game.moments != null and game.moments.playing())
	for owner: Node in [game.walkers, game.life, game.fans]:
		if owner != null:
			owner.person_disturbed.connect(roads._unsafe)
	ctx.world.add_child(roads)
	roads._place_cameras(ctx.world, ctx.data, ctx.flags.street_records_log)
	return roads


func install(ctx: GameCtx, activity_director: RefCounted, opening_guide: Node, ped_zones: RefCounted) -> void:
	name = "StreetRecords"
	# Main, the moving people and activity offers update before crossings can be committed.
	process_priority = 10
	map = ctx.map
	graph = ctx.graph
	zones = ped_zones
	hud = ctx.hud
	wallet = ctx.wallet
	car = ctx.car
	vehicle = ctx.vehicle
	director = activity_director
	guide = opening_guide
	var config: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/street_records.json"))
	if config is Dictionary and config.get("version") == 1:
		if config.get("cameras") is Array:
			_settings.cameras = config.cameras
		if Rules.whole(config.get("street_limit"), _street_limit):
			_street_limit = int(config.street_limit)
		var bands: Variant = config.get("bands_kmh")
		if bands is Array and bands.size() == 2 and Rules.whole(bands[0], Rules.MAX_KMH) \
				and Rules.whole(bands[1], Rules.MAX_KMH) and bands[0] < bands[1]:
			_settings.bands_kmh = bands
	_index_edges()
	car.relocated.connect(_interrupt)
	car.impact.connect(func(_other: Object, _speed: float) -> void: _interrupt())
	car.splashed.connect(func(_speed: float) -> void: _interrupt())
	hud.messages.caption_displayed.connect(_caption_displayed)
	hud.messages.caption_discarded.connect(_caption_discarded)
	hud.messages.ended.connect(_caption_ended)


func _in_zone(p: Vector2) -> bool:
	return zones != null and zones.at(p.x, p.y) != ""


func _index_edges() -> void:
	for e in graph.e_name.size():
		if not Rules.eligible(graph, e):
			continue
		var clear := true
		var pieces := ceili((graph.e_s1[e] - graph.e_s0[e]) / 12.0)
		for i in range(pieces + 1):
			var p: Vector2 = graph.point_at(e, lerpf(graph.e_s0[e], graph.e_s1[e], float(i) / pieces))
			if not graph.in_play(p) or _in_zone(p):
				clear = false
				break
		if clear:
			var street := Rules.street_name(graph.e_name[e])
			eligible_edges[e] = street
			street_names[street] = true


func resolve_cameras(rows: Array, data := {}) -> void:
	cameras.clear()
	cameras_by_edge.clear()
	var shelter_sectors := {}
	for row: Variant in rows:
		if not row is Dictionary or not row.get("id") is String or not row.get("street") is String:
			push_warning("street records: camera row needs an id and street")
			continue
		var id: String = row.id
		var seed := _pair_vector(row.get("near"))
		var heading := _pair_vector(row.get("dir"))
		if id.is_empty() or cameras.has(id) or not seed.is_finite() or not heading.is_finite() or heading.is_zero_approx():
			push_warning("street records: %s needs a unique id, position and heading" % id)
			continue
		heading = heading.normalized()
		var matches := []
		for e: int in graph.grid.get(graph.cell_key(seed), []):
			if eligible_edges.get(e, "") != row.street:
				continue
			var s: float = graph.project(e, seed)
			if s <= graph.e_s0[e] + 18.0 or s >= graph.e_s1[e] - 18.0:
				continue
			if (graph.point_at(e, s) as Vector2).distance_to(seed) <= 8.0 and graph.direction(e, s).dot(heading) >= 0.9:
				matches.append([e, s])
		if matches.size() != 1:
			push_warning("street records: %s has %d matching lanes near its seed" % [id, matches.size()])
			continue
		var e: int = matches[0][0]
		var shelters := _near_shelters(seed, data, shelter_sectors)
		var camera := _roadside_camera(id, e, float(matches[0][1]), data, shelters)
		if camera.is_empty():
			push_warning("street records: %s has no clear roadside position near its lane" % id)
			continue
		cameras[id] = camera
		if not cameras_by_edge.has(e):
			cameras_by_edge[e] = []
		cameras_by_edge[e].append(cameras[id])
	if cameras.size() < 3:
		push_warning("street records: %d validated cameras, expected at least three" % cameras.size())


static func _pair_vector(raw: Variant) -> Vector2:
	if raw is Array and raw.size() == 2 and (raw[0] is float or raw[0] is int) and (raw[1] is float or raw[1] is int):
		return Vector2(raw[0], raw[1])
	return Vector2.INF


## The current city index carries these triples. Older local bakes can read the same
## furniture rows from their nearby sector sources, without rebuilding any meshes.
static func _near_shelters(seed: Vector2, data: Dictionary, cache: Dictionary) -> Array:
	if data.has("shelter_footprints") or data.has("shelters"):
		return data.get("shelter_footprints", data.get("shelters", []))
	var shelters := []
	var pad := Vector2.ONE * (CAMERA_SHIFT_STEP * CAMERA_SHIFT_STEPS + 18.0)
	var lo := ((seed - pad) / MapBuilder.SECTOR).floor()
	var hi := ((seed + pad) / MapBuilder.SECTOR).floor()
	for x in range(int(lo.x), int(hi.x) + 1):
		for z in range(int(lo.y), int(hi.y) + 1):
			var key := Vector2i(x, z)
			if not cache.has(key):
				var path := MapBuilder.SECTOR_DIR + "%d_%d.json" % [x, z]
				var sector: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
				cache[key] = sector.get("shelters", []) if sector is Dictionary else []
			shelters.append_array(cache[key])
	return shelters


func _roadside_camera(id: String, e: int, seed: float, data: Dictionary, shelters: Array) -> Dictionary:
	# Search the driver's kerb first, then the far kerb if the approach is blocked.
	var views := {}
	for side_sign: float in [1.0, -1.0]:
		for step in 2 * CAMERA_SHIFT_STEPS + 1:
			var shift := float((step + 1) / 2) * CAMERA_SHIFT_STEP * (1.0 if step % 2 == 1 else -1.0)
			var s := seed + shift
			if s < graph.e_s0[e] + APPROACH_DISTANCES.back() or s >= graph.e_s1[e] - 18.0:
				continue
			var d: Vector2 = graph.direction(e, s)
			var side := Vector2(-d.y, d.x) * side_sign
			var kerb := _kerb(e, s, side_sign)
			var aimed := d.rotated(deg_to_rad(12.0 * side_sign))
			var basis := Basis(Vector3.UP, atan2(aimed.x, aimed.y))
			for clearance: float in [1.5, 2.3, 1.25, 3.1, 5.6, 1.0]:
				var p := kerb + side * clearance
				var y: float = map.terrain_height(p.x, p.y)
				if not is_finite(y) or absf(y - graph.height(e, s)) > 1.2 or _in_zone(p) or map.in_water(p.x, p.y, y):
					continue
				if not graph.snap(p, 2.5).is_empty():
					continue
				var sign_pose := Transform3D(basis, Vector3(p.x, y, p.y))
				if not _sign_clear(sign_pose, data, shelters):
					continue
				if not views.has(step):
					views[step] = _approach_views(e, s)
				if _approach_clear(sign_pose, views[step]):
					return {"id": id, "edge": e, "s": s, "at": sign_pose.origin, "pose": sign_pose}
	return {}


func _kerb(e: int, s: float, side: float) -> Vector2:
	var reverse: int = graph.e_reverse[e]
	if side < 0.0 and reverse >= 0:
		var opposite_s: float = graph.project(reverse, graph.point_at(e, s))
		return graph.point_at(reverse, opposite_s, graph.lane_offset(reverse, graph.e_lanes[reverse] - 1) + graph.e_lw[reverse] * 0.5)
	var lane: int = graph.e_lanes[e] - 1 if side > 0.0 else 0
	return graph.point_at(e, s, graph.lane_offset(e, lane) + side * graph.e_lw[e] * 0.5)


func _approach_views(e: int, s: float) -> Array[Transform3D]:
	var views: Array[Transform3D] = []
	var offset: float = graph.lane_offset(e, 0)
	var first: float = maxf(graph.e_s0[e], s - APPROACH_DISTANCES.back() - APPROACH_SPEED * 2.0)
	var follow := FollowCamera.new()
	var focus := _approach_car(e, first, offset)
	var direction: Vector2 = graph.direction(e, first)
	var yaw := rad_to_deg(atan2(-direction.x, -direction.y))
	var size := FollowCamera.START_VIEW
	var last := first
	# Run the default Classic camera through the lane towards the sign.
	var distances := APPROACH_DISTANCES.duplicate()
	distances.reverse()
	for gap: float in distances:
		var along := s - gap
		var steps := maxi(1, ceili((along - last) / APPROACH_SPEED * 30.0))
		var dt := (along - last) / (APPROACH_SPEED * steps)
		for i in range(1, steps + 1):
			var sample := lerpf(last, along, float(i) / steps)
			direction = graph.direction(e, sample)
			var heading := rad_to_deg(atan2(-direction.x, -direction.y))
			yaw = follow.follow_yaw(yaw, heading, APPROACH_SPEED, false, false, 0.0, FollowCamera.FULL_SPEED, dt)
			var pitch := follow.pitch_now(-FollowCamera.DEFAULT_PITCH)
			var basis := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0.0))
			var forward := Vector3(-basis.z.x, 0, -basis.z.z).normalized()
			var zoom := follow.speed_zoom(FollowCamera.START_VIEW, APPROACH_SPEED, STOCK_TOP_SPEED, false, dt)
			size = follow.zoom_step(size, FollowCamera.START_VIEW, zoom, dt)
			follow.lead_rate = FollowCamera.lead_pace(FollowCamera.LEAD_RATE, size)
			var lead := follow.lead_step(Vector3(direction.x, 0, direction.y) * APPROACH_SPEED, STOCK_TOP_SPEED,
					size, dt, forward, FollowCamera.lead_share(size))
			focus = follow.focus_step(focus, _approach_car(e, sample, offset) + lead, basis, size, FollowCamera.FOCUS_RATE, dt)
		views.append(FollowCamera.free_view(focus, yaw, follow.pitch_now(-FollowCamera.DEFAULT_PITCH), size, FollowCamera.CAMERA_DISTANCE))
		last = along
	return views


func _approach_car(e: int, along: float, offset: float) -> Vector3:
	var p: Vector2 = graph.point_at(e, along, offset)
	return Vector3(p.x, map.drive_height(p.x, p.y, graph.height(e, along)), p.y)


func _approach_clear(sign_pose: Transform3D, views: Array[Transform3D]) -> bool:
	var box_top := Vector3(0, Props.RADAR_HEAD_Y + Props.RADAR_HEAD.y * 0.5, Props.RADAR_FRONT)
	var box_face := Vector3(0, Props.RADAR_HEAD_Y, Props.RADAR_FRONT)
	var plate_edge := Vector3.RIGHT * Props.RADAR_PLATE_WIDTH * 0.45
	for view in views:
		var back := view.basis.z
		if sign_pose.basis.z.dot(back) >= 0.0:
			return false
		for local: Vector3 in [box_top, box_face, Props.RADAR_PLATE, Props.RADAR_PLATE - plate_edge, Props.RADAR_PLATE + plate_edge]:
			var point := sign_pose * local
			var on_screen := view.affine_inverse() * point
			if absf(on_screen.y) > FollowCamera.START_VIEW * 0.5 or on_screen.z >= -1.0:
				return false
			# Orthographic rays meet the camera plane at this point's screen coordinates.
			# A ray to the camera's centre would cut across the street from the kerb.
			var end := point - back * on_screen.z
			if not map.roof_line_clear(point, end):
				return false
			var q := point + back
			while q.y < minf(end.y, FollowCamera.CROWN_CEIL):
				if map.crown_covers(q.x, q.y, q.z):
					return false
				q += back
	return true


func _sign_clear(pose: Transform3D, data: Dictionary, shelters: Array) -> bool:
	var p := Vector2(pose.origin.x, pose.origin.z)
	var y := pose.origin.y
	var half_width := Props.RADAR_HEAD.x * 0.5
	var half_depth := -Props.RADAR_FRONT + 0.15 * Props.RADAR_SCALE
	for local: Vector2 in [Vector2.ZERO, Vector2(half_width, -half_depth), Vector2(-half_width, -half_depth),
			Vector2(half_width, half_depth), Vector2(-half_width, half_depth)]:
		var q := pose * Vector3(local.x, 0, local.y)
		if map.roof_height(q.x, q.z) > y + 0.5 or map.crown_over(q.x, q.z):
			return false
	var shelter_box := MapBuilder.SHELTER_FOOTPRINT.grow(Vector2(half_width, half_depth).length())
	for i in range(0, shelters.size() - 2, 3):
		var delta := p - Vector2(shelters[i], shelters[i + 1])
		if delta.length_squared() <= 16.0 and shelter_box.has_point(delta.rotated(float(shelters[i + 2]))):
			return false
	# The cabinet clears heads over the pavement. Keep the pole out of the walking
	# line, the full width of any cycle track, and the space occupied by parked cars.
	for path: Dictionary in data.get("paths", []):
		var kind: String = path.k
		if kind not in ["foot", "cross", "cycle", "cyclecross"] or int(path.get("dk", -1)) >= 0:
			continue
		var line: Array = path.p
		var keep := 0.82 if kind in ["foot", "cross"] else float(path.w) * 0.5 + 0.4
		for i in range(0, line.size() - 3, 2):
			var a := Vector2(line[i], line[i + 1])
			var b := Vector2(line[i + 2], line[i + 3])
			if Rect2(a, Vector2.ZERO).expand(b).grow(3.0).has_point(p) \
					and p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < keep:
				return false
	var parked: Array = data.get("parked", [])
	for i in range(0, parked.size() - 3, 4):
		var delta := p - Vector2(parked[i], parked[i + 1])
		if delta.length_squared() >= 20.0:
			continue
		var local := delta.rotated(float(parked[i + 2]))
		if absf(local.x) < 1.2 and absf(local.y) < 2.55:
			return false
	return true


func _place_cameras(world: Node3D, data: Dictionary, log_positions: bool) -> void:
	resolve_cameras(_settings.cameras, data)
	if cameras.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Props.speed_camera(words("sign")[0])
	InstanceBuffers.prepare(mm)
	mm.instance_count = cameras.size()
	var i := 0
	for camera: Dictionary in cameras.values():
		var at: Vector3 = camera.at
		mm.set_instance_transform(i, camera.pose)
		if log_positions:
			print("street_records: camera %s at (%.2f, %.2f, %.2f)" % [camera.id, at.x, at.y, at.z])
		i += 1
	InstanceBuffers.whiten(mm)
	var signs := MultiMeshInstance3D.new()
	signs.name = "FotoradarSigns"
	signs.multimesh = mm
	signs.material_override = Models.material()
	signs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(signs)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_PAUSED, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if what != NOTIFICATION_PAUSED:
			_focused = false
		_interrupt()
	elif what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		_focused = true


func _world_admitted() -> bool:
	return _focused and control.is_valid() and control.call() and hud.street_control() and director.passive_admitted() \
			and (guide == null or (not guide.guide_on() and not guide.guided())) and not hud.messages.new_player_quiet()


func _clean() -> bool:
	return _clock - _unsafe_at >= unsafe_s


func _can_show() -> bool:
	return _clean() and _world_admitted()


func _process(dt: float) -> void:
	var started := Time.get_ticks_usec()
	_frame(dt)
	spent_usec += Time.get_ticks_usec() - started


func _frame(dt: float) -> void:
	if not _focused or not control.is_valid() or not control.call():
		if _admitted:
			_interrupt()
		_admitted = false
		return
	_clock += dt
	if _incident_pending:
		_unsafe_at = _clock
		_incident_pending = false
	var v: Array = vehicle.call()
	var ground: bool = not bool(v[2]) and not car.in_water
	_admitted = ground and _world_admitted()
	var clean := _admitted and _clean()
	if not clean:
		_cancel_entries()
	var speed := Vector2(car.vel.x, car.vel.z).length() * 3.6
	if clean and speed > 3.0 and measuring.is_valid() and measuring.call() and hud.street_readable():
		exposure.emit("moving", {"dt": dt, "eligible": true})
	if not ground:
		_interrupt()
		return
	if _previous.is_empty() or _clock - float(_previous.t) + 0.000001 >= SAMPLE:
		var heading := Vector2(car.global_basis.z.x, car.global_basis.z.z).normalized()
		_sample(v[0], -heading, speed, float(v[3]), clean)
	if not _pending.is_empty() and _clock >= float(_pending[0].ready):
		_commit()


func _unsafe() -> void:
	_unsafe_at = _clock
	_incident_pending = is_inside_tree()
	_cancel_entries()
	# The next observed approach must start after the safety window.
	if not _previous.is_empty():
		_previous.clean = false


func _interrupt() -> void:
	_cancel_entries()
	_previous = {}


func _forget_attempt(suppressed: bool) -> void:
	if not _attempt.is_empty():
		if suppressed and not _shown.has(_attempt.token):
			exposure.emit("suppressed", {})
		if suppressed:
			_shown.erase(_attempt.token)
			if _receipt.get("token") == _attempt.token:
				_withdraw_receipt(false)
		_attempt = {}
	_hint_edge = -1


func _cancel_entries() -> void:
	_forget_attempt(true)
	for row: Dictionary in _pending:
		if not _shown.erase(row.token):
			exposure.emit("suppressed", {})
	_pending.clear()
	for id: String in _approaches:
		if int(_approaches[id]) > 0:
			_approaches[id] = 0
			exposure.emit("suppressed", {})
	_withdraw_receipt()


func _sample(p: Vector3, heading: Vector2, speed: float, forward: float, clean: bool) -> void:
	if not p.is_finite() or not heading.is_finite() or not is_finite(speed) or not is_finite(forward):
		_interrupt()
		return
	var xz := Vector2(p.x, p.z)
	var prev := _previous
	var edge := -1
	# The road graph is fixed. A stationary car at the same height and heading has the same snap.
	if not prev.is_empty() and p == prev.p and heading == prev.heading:
		edge = int(prev.edge)
	else:
		var hit: Array = graph.snap(xz, 5.0, heading, true, true, true, true, p.y)
		if not hit.is_empty():
			edge = int(hit[0])
	var sample := {"p": p, "xz": xz, "t": _clock, "kmh": speed, "clean": clean, "edge": edge, "heading": heading}
	_previous = sample
	if prev.is_empty():
		return
	var dt := _clock - float(prev.t)
	if dt > MAX_HOLE or p.distance_to(prev.p) > maxf(speed, prev.kmh) / 3.6 * dt + 1.2:
		_interrupt()
		return
	if _in_zone(xz):
		_cancel_entries()
		_previous.clean = false
		return
	var move: Vector2 = xz - prev.xz
	var forward_motion := forward > 0.25 and move.dot(heading) > 0.02
	var allowed: bool = clean and prev.clean
	if not _attempt.is_empty():
		_track_block(prev, sample, heading, forward)
	if forward_motion and eligible_edges.has(edge):
		_check_entry(edge, prev, sample, heading, allowed)
	var camera_edge := edge
	if not _attempt.is_empty() and cameras_by_edge.has(_attempt.edge):
		camera_edge = _attempt.edge
	_check_cameras(camera_edge, prev, sample, heading, forward_motion, allowed)


func _check_entry(e: int, prev: Dictionary, now: Dictionary, heading: Vector2, allowed: bool) -> void:
	if not _attempt.is_empty():
		return
	var s: float = graph.e_s0[e]
	var u := Rules.crossing(Rules.signed_distance(graph, e, s, prev.xz), Rules.signed_distance(graph, e, s, now.xz))
	if u < 0.0 or not Rules.advance(graph, e, (prev.p as Vector3).lerp(now.p, u), heading, s):
		return
	var incoming: int = prev.edge
	var connected: bool = incoming >= 0 and incoming != graph.e_reverse[e] and graph.e_b[incoming] == graph.e_a[e]
	if not connected and not Rules.advance(graph, e, prev.p, heading, s):
		return
	var token := _candidate()
	if not allowed:
		exposure.emit("suppressed", {})
		return
	var cm := roundi((graph.e_s1[e] - s) * 100.0)
	var street: String = eligible_edges[e]
	var best: Dictionary = _streets().get(street, {})
	_attempt = {"edge": e, "t": lerpf(prev.t, now.t, u), "token": token, "cm": cm, "s": s}
	_hint_edge = e
	_target = {"street": street, "ms": Rules.time_to_beat(best, cm), "friend": friend_name(street, wallet.intro, wallet.jobs)}
	var pair := words("first")
	if not best.is_empty():
		# Long friend names fit in Collection. The moving toast uses only time and label.
		pair = format_time("target", _target.ms)
	if _receipt.is_empty():
		_submit_receipt(token, pair, true)


func _track_block(prev: Dictionary, now: Dictionary, heading: Vector2, forward: float) -> void:
	var e: int = _attempt.edge
	var end: float = graph.e_s1[e]
	var projected: float = graph.project(e, now.xz)
	var u := Rules.crossing(Rules.signed_distance(graph, e, end, prev.xz), Rules.signed_distance(graph, e, end, now.xz))
	var step: Vector2 = now.xz - prev.xz
	var valid: bool = now.clean and prev.clean and forward >= -0.25 and projected >= float(_attempt.s) - 0.35 \
			and step.dot(graph.direction(e, projected)) >= -0.28 and _clock - float(_attempt.t) <= Rules.MAX_MS / 1000.0
	if valid and u >= 0.0 and projected >= end - 5.0:
		var next: int = now.edge
		valid = (next == e or next < 0 or (graph.e_a[next] == graph.e_b[e] and next != graph.e_reverse[e])) \
				and Rules.advance(graph, e, (prev.p as Vector3).lerp(now.p, u), heading, end)
		if valid:
			var ms := roundi((lerpf(prev.t, now.t, u) - float(_attempt.t)) * 1000.0)
			_stage({"kind": "street", "id": eligible_edges[e], "ms": ms, "cm": _attempt.cm, "token": _attempt.token})
			_forget_attempt(false)
			return
	if not valid or projected > end + 0.5 or not Rules.advance(graph, e, now.p, heading, projected):
		_forget_attempt(true)
	else:
		_attempt.s = maxf(float(_attempt.s), projected)


func _check_cameras(e: int, prev: Dictionary, now: Dictionary, heading: Vector2, moving: bool, allowed: bool) -> void:
	for id: String in _approaches.keys():
		var row: Dictionary = cameras[id]
		if (graph.point_at(row.edge, row.s) as Vector2).distance_to(now.xz) > CAMERA_REARM:
			if int(_approaches[id]) > 0:
				exposure.emit("suppressed", {})
			_approaches.erase(id)
	if not cameras_by_edge.has(e):
		return
	for camera: Dictionary in cameras_by_edge[e]:
		var id: String = camera.id
		var s: float = camera.s
		var a := Rules.signed_distance(graph, e, s, prev.xz)
		var b := Rules.signed_distance(graph, e, s, now.xz)
		if not _approaches.has(id) and moving and a <= -2.0 and a >= -CAMERA_RADIUS \
				and Rules.advance(graph, e, prev.p, heading, graph.project(e, prev.xz)):
			var approach := _candidate()
			_approaches[id] = approach if allowed else 0
			if not allowed:
				exposure.emit("suppressed", {})
		var u := Rules.crossing(a, b)
		var token := int(_approaches.get(id, 0))
		if token == 0 or u < 0.0:
			continue
		_approaches[id] = 0
		var kmh := roundi(lerpf(prev.kmh, now.kmh, u))
		if allowed and moving and Rules.whole(kmh, Rules.MAX_KMH) \
				and Rules.advance(graph, e, (prev.p as Vector3).lerp(now.p, u), heading, s):
			_stage({"kind": "radar", "id": id, "kmh": kmh, "token": token})
		else:
			exposure.emit("suppressed", {})


func _candidate() -> int:
	_serial += 1
	exposure.emit("candidate", {})
	return _serial


func _stage(row: Dictionary) -> void:
	row.ready = _clock + REACTION_WAIT
	_pending.append(row)


func _streets() -> Dictionary:
	return Rules.clean_saved(wallet.keep.get(STREET_KEY), street_names, _street_limit)


func _radar() -> Dictionary:
	return Rules.clean_saved(wallet.keep.get(RADAR_KEY), cameras, cameras.size(), true)


func _commit() -> void:
	var streets := _streets()
	var radar := _radar()
	var street_changed := false
	var radar_changed := false
	var recent := ""
	var receipt := {}
	while not _pending.is_empty() and _clock >= float(_pending[0].ready):
		var row: Dictionary = _pending.pop_front()
		var id: String = row.id
		var pb: bool
		var repeat: bool
		var band: String
		var pair: Array
		if row.kind == "radar":
			repeat = radar.has(id)
			pb = row.kmh > radar.get(id, 0)
			if pb:
				radar[id] = row.kmh
				radar_changed = true
			band = Rules.speed_band(row.kmh, _settings.bands_kmh)
			pair = words("photo_" + band).map(func(line: String) -> String: return line % row.kmh)
		else:
			if _receipt.get("token") == row.token and _receipt.entry:
				_withdraw_receipt(false)
			repeat = streets.has(id)
			pb = Rules.better(row.ms, row.cm, streets.get(id, {}))
			if pb:
				if not repeat and streets.size() >= _street_limit:
					var ordered := streets.keys()
					ordered.sort()
					streets.erase(ordered.back())
				streets[id] = {"ms": row.ms, "cm": row.cm}
				recent = id
				street_changed = true
			band = "short" if row.ms < 15_000 else ("medium" if row.ms < 30_000 else "long")
			pair = format_time("best" if pb else "time", row.ms)
		var result := {"kind": row.kind, "pb": pb, "repeat": repeat, "band": band}
		if _shown.has(row.token):
			result.shown = true
		exposure.emit("completed", result)
		var offered := {"pair": pair, "token": row.token, "shown": _shown.has(row.token), "photo": row.kind == "radar"}
		if not receipt.is_empty() and receipt.photo and not offered.photo:
			if not offered.shown:
				exposure.emit("suppressed", {})
		else:
			if not receipt.is_empty() and not receipt.shown:
				exposure.emit("suppressed", {})
			receipt = offered
		_shown.erase(row.token)
	if street_changed or radar_changed:
		wallet.settle(func() -> void:
			if street_changed:
				wallet.keep_set(STREET_KEY, streets)
				wallet.keep_set(RECENT_KEY, recent)
			if radar_changed:
				wallet.keep_set(RADAR_KEY, radar))
	if not receipt.is_empty():
		_submit_receipt(receipt.token, receipt.pair, false, receipt.shown, receipt.photo)


func _submit_receipt(token: int, pair: Array, entry: bool, already_shown := false, photo := false) -> void:
	var shown: bool = _shown.has(token) or (_receipt.get("token") == token and _receipt.get("shown", false))
	_withdraw_receipt()
	_receipt = {"token": token, "entry": entry, "shown": shown or already_shown, "photo": photo}
	if hud.street_receipt(RECEIPT_ID, pair, receipt_life, _can_show) == Messages.DROP:
		_withdraw_receipt()


func _show_once(token: int) -> void:
	if not _shown.has(token):
		_shown[token] = true
		exposure.emit("shown", {})


func _caption_displayed(item: Dictionary) -> void:
	if item.id != RECEIPT_ID or _receipt.is_empty() or _receipt.shown:
		return
	_receipt.shown = true
	if _receipt.photo:
		hud.street_flash()
	if _receipt.entry:
		_show_once(_receipt.token)
	else:
		exposure.emit("shown", {})


func _caption_discarded(item: Dictionary) -> void:
	if item.id == RECEIPT_ID and not _receipt.is_empty():
		if not _receipt.entry and not _receipt.shown:
			exposure.emit("suppressed", {})
		_receipt = {}


func _caption_ended(item: Dictionary) -> void:
	if item.id == RECEIPT_ID and item.seen:
		_receipt = {}


func _withdraw_receipt(suppressed := true) -> void:
	if _receipt.is_empty():
		return
	if suppressed and not _receipt.entry and not _receipt.shown:
		exposure.emit("suppressed", {})
	_receipt = {}
	hud.withdraw(RECEIPT_ID)


func hint_active() -> bool:
	return _hint_edge >= 0 and _can_show()


func hint_ready() -> bool:
	return hint_active() and graph.e_s1[_hint_edge] - float(_attempt.s) >= 45.0 and hud.street_readable()


func book_facts() -> Dictionary:
	var streets := _streets()
	var radar := _radar()
	if streets.is_empty() and radar.is_empty() and _target.is_empty():
		return {}
	var out := {"rows": [], "title": words("title")}
	var recent: Variant = wallet.keep.get(RECENT_KEY, "")
	if not recent is String:
		recent = ""
	if not streets.is_empty() and not streets.has(recent):
		var ordered := streets.keys()
		ordered.sort()
		recent = ordered.front()
	if streets.has(recent):
		var row: Dictionary = streets[recent]
		var times := format_time("best", row.ms)
		out.rows.append([[recent, recent], ["%s · %d m" % [times[0], roundi(row.cm / 100.0)], "%s · %d m" % [times[1], roundi(row.cm / 100.0)]]])
	if not _target.is_empty():
		var target: Array = words("first") if _target.ms == 0 else format_time("target", _target.ms)
		out.rows.append([[_target.street, _target.street], target])
		if _target.ms > 0:
			out.rows.append([words("beat"), _target.friend])
	if not radar.is_empty():
		var kmh := "%d km/h" % radar.values().max()
		out.rows.append([words("sign"), [kmh, kmh]])
	return out


static func friend_name(street: String, intro: Dictionary, jobs: Dictionary) -> Array:
	var friends: Array = []
	for chapter: Dictionary in StoryArc.chapters():
		if StoryArc.is_done(chapter.id, intro, jobs):
			friends.append(chapter.friend)
	return words("neutral") if friends.is_empty() else friends[posmod(street.hash(), friends.size())]


static func words(key: String) -> Array:
	return Dialogue.words("street_records", key)


static func format_time(key: String, ms: int) -> Array:
	var sec := "%.1f" % (ms / 1000.0)
	var pair := words(key)
	return [pair[0] % sec.replace(".", ","), pair[1] % sec]
