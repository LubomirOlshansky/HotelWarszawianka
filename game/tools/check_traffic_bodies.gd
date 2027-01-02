extends SceneTree
## PT-55 (Aura, 2026-11-16): the kinematic bodies traffic.gd gives the town's cars round the
## player (`_bodies_step`, BODIES of them within BODY_RANGE), headless, from the committed map
## (map/centrum.json); seeded. With the player's car standing in the eastbound lane of Książęca at
## Kruczkowskiego, where 17 cars come within BODY_RANGE, 90 s of real traffic:
##   1. every physics step the cars with a body are the BODIES nearest (all of them when fewer are
##      in range), each body where its car is, the rest parked out of reach with no layer;
##   2. a car keeps its body while it stays among the nearest (a body handed to another car jumps
##      metres in a step, which the physics reads as its speed against the player's car);
##   3. the stand is a crowded one (more cars in range than bodies), or 1 proves nothing;
##   4. with the player off the road, no body has a layer.
## PT-66: an unpaused traffic node stays idle when setup yields before the pools exist.
## CH-02/CH-10: ending a race and reusing a pooled driver clear its transient avoidance.
## R0b: walkers on a retained cut's footway span make planned and planless racers refuse it.
## A clear crossing is taken, with braking for late entrants and clearance by level and direction.
## RA-B01: links watch for walkers before and after entry. A hop holds its street until backed out.
## CH-07: a racer at the map edge waits for a safe landing and keeps its race.
## S5m: lane-graph road rules, topology and sector parity, setup size and query cost.
## Prints "check_traffic_bodies: OK (...)" or the problems (exit 1).
##   godot --headless --path game --quit-after 200000 --script res://tools/check_traffic_bodies.gd -- --nosave [--verbose|--stand-only|--only-near]

const Traffic := preload("res://scripts/traffic.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Manners := preload("res://scripts/traffic_manners.gd")
const TrafficCensus := preload("res://scripts/traffic_census.gd")
const Models := preload("res://scripts/models.gd")
const NearCars := preload("res://scripts/near_cars.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const IndexPack := preload("res://scripts/index_pack.gd")
const Trams := preload("res://scripts/trams.gd")
const Fakes := preload("res://tools/fakes.gd")
const Main := preload("res://scripts/main.gd")
const Sfx := preload("res://scripts/sfx.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const Ladder := preload("res://scripts/ladder.gd")
const WalkerIndex := preload("res://scripts/walker_index.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Crowds := preload("res://scripts/crowds.gd")
const First10 := preload("res://scripts/first10.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Settings := preload("res://scripts/settings.gd")

## The player's car: Aura run B's stop (bug log PT-55), in the eastbound lane.
const AT := Vector2(419.0, 427.0)
const SECONDS := 90

var problems: Array[String] = []
var verbose := false


## Dry ground for the landing spot search, with no static obstacles.
class LandingMap extends Fakes.FlatMap:
	func drive_height(_x: float, _z: float, _near_y: float) -> float:
		return 0.0

	func in_water(_x: float, _z: float, _y: float) -> bool:
		return false

	## Metres into the water (0 on land): main.gd `_free_car_spot` keeps the car off the river (#1435).
	func shore_distance(_x: float, _z: float) -> float:
		return 0.0


	func nearest_dry(x: float, z: float) -> Vector2:
		return Vector2(x, z)


## Snapshot the first packed transform at each real upload. The dummy
## renderer cannot read the submitted buffers back.
class UploadTraffic extends Traffic:
	var capture := false
	var sent := {}

	func _send(mm: MultiMesh, k: int) -> void:
		if capture:
			sent[mm] = _buf[k].slice(0, 12)
		super._send(mm, k)


## The living town's rules are off in the shipped game (traffic.gd TOWN_MANNERS). They are checked here with them on.
func _living_traffic() -> UploadTraffic:
	var traffic := UploadTraffic.new()
	traffic.town_manners = true
	return traffic


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var stand_only := "--stand-only" in OS.get_cmdline_user_args()
	var only_near := "--only-near" in OS.get_cmdline_user_args()
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map, data)
	if not stand_only and not only_near:
		_check_road_rules(data, g, map)
	var cam := Camera3D.new()
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 90.0
	root.add_child(cam)
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	Models.rich_road = false
	if only_near:
		_check_near_meshes()
	await _check_startup(traffic, g, map, cam)
	if not stand_only:
		if not only_near:
			_check_near_meshes()
		_check_near_fleet(traffic, cam)
		_check_near_rows(traffic, cam)
		_bench_near(traffic, cam)
		_check_near_parking(traffic, cam)
		_bench_near_parking(traffic, cam)
	if only_near:
		traffic.free()
		cam.free()
		map.free()
		for p in problems:
			print("  PROBLEM " + p)
		print("check_traffic_bodies: OK (near cars)" if problems.is_empty() else "check_traffic_bodies: %d problems" % problems.size())
		quit(int(not problems.is_empty()))
		return
	if not Models._car_bodies.has(false) or not Models._police_bodies.has(false) \
			or Models._car_bodies.has(true) or Models._police_bodies.has(true):
		problems.append("cold lean setup did not build just the two lean body meshes")
	_check_road_meshes()
	_check_look_tables()
	_check_liveries()
	_check_custom_packing()
	await _check_spawn_contract(data, map, cam)
	_check_avoidance_reset(traffic)
	_check_lamp_contract(traffic)
	_check_lens_rows(traffic, cam)
	_check_manner_profiles()
	var focus := Vector3(AT.x, 0.0, AT.y)
	cam.global_transform = Transform3D(Basis.IDENTITY, focus + Vector3(0.0, 80.0, 60.0)).looking_at(focus, Vector3.UP)
	traffic.player_on_road = true
	traffic.player_pos = focus
	traffic.player_vel = Vector3.ZERO
	var most := 0
	var crowded := 0
	var wrong := 0
	var swaps := 0
	var misplaced := 0
	var usec := 0
	var stand_times := PackedInt32Array()
	stand_times.resize(60 * SECONDS)
	var stand_total := 0
	var stand_drivers := 0
	var stand_visible := 0
	var bodies: Array = traffic._bodies
	var before: Array = []
	before.resize(Traffic.BODIES)
	for f in 60 * SECONDS:
		traffic.call("_process", 1.0 / 60.0)
		stand_drivers += traffic.drivers().size()
		stand_visible += traffic.visible_count
		var near: Array = []
		for d in traffic.drivers():
			if d.ghost:
				continue
			var dist := Vector2(d.pos.x, d.pos.z).distance_to(AT)
			if dist <= Traffic.BODY_RANGE:
				near.append([dist, d])
		near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		most = maxi(most, near.size())
		if near.size() > Traffic.BODIES:
			crowded += 1
		var want := {}
		for i in mini(near.size(), Traffic.BODIES):
			want[near[i][1]] = near[i][0]
		var still_near := want.duplicate()
		var t0 := Time.get_ticks_usec()
		traffic.call("_bodies_step", 1.0 / 60.0)
		var bodies_usec := Time.get_ticks_usec() - t0
		usec += bodies_usec
		stand_times[f] = traffic.last_usec + bodies_usec
		stand_total += stand_times[f]
		var got := {}
		for k in Traffic.BODIES:
			var d = traffic._body_driver[k]
			var body: AnimatableBody3D = bodies[k]
			if d == null:
				if body.collision_layer != 0:
					misplaced += 1
				continue
			got[d] = true
			if body.collision_layer != 1 or Vector2(body.global_position.x, body.global_position.z).distance_to(Vector2(d.pos.x, d.pos.z)) > 0.01:
				misplaced += 1
			# 2: the car this body had is still among the nearest, but another one has it now.
			if before[k] != null and before[k] != d and still_near.has(before[k]):
				swaps += 1
			before[k] = d
		for k in Traffic.BODIES:
			if traffic._body_driver[k] == null:
				before[k] = null
		var bad := got.size() != want.size()
		for d in want:
			if not got.has(d):
				bad = true
				if verbose and wrong < 5:
					print("frame %d: the car %.1f m away has no body" % [f, want[d]])
		if bad:
			wrong += 1
	stand_times.sort()
	print("traffic stand: mean %.3f ms, p95 %.3f ms, worst %.3f ms" % [
			float(stand_total) / stand_times.size() / 1000.0,
			stand_times[ceili(0.95 * stand_times.size()) - 1] / 1000.0,
			stand_times[-1] / 1000.0])
	print("traffic stand workload: %.2f drivers, %.2f visible" % [
			float(stand_drivers) / stand_times.size(), float(stand_visible) / stand_times.size()])
	print("traffic stand road-rule warmup: worst frame %.3f ms" % (traffic._lane_moves.warm_peak_usec / 1000.0))
	if wrong > 0:
		problems.append("1: %d of %d steps gave the bodies to other cars than the %d nearest" % [wrong, 60 * SECONDS, Traffic.BODIES])
	if misplaced > 0:
		problems.append("1: %d body-steps with a body not at its car, or a free body with a layer" % misplaced)
	if swaps > 0:
		problems.append("2: %d times a body went to another car while its own was still among the nearest" % swaps)
	if crowded == 0:
		problems.append("3: never more than %d cars within %.0f m at %s (most %d): the stand is not a crowded one" % [Traffic.BODIES, Traffic.BODY_RANGE, AT, most])
	if stand_only:
		for p in problems:
			print(p)
		quit(int(not problems.is_empty()))
		return
	traffic.player_on_road = false
	traffic.call("_bodies_step", 1.0 / 60.0)
	for body: AnimatableBody3D in bodies:
		if body.collision_layer != 0:
			problems.append("4: a body keeps its layer with the player off the road")
			break
	_landing_spot(traffic)
	_ghosted_body_reuse(traffic)
	await _check_mid2_aftermath(traffic, g)
	await _blocked_tow()
	_stacked_roads(traffic)
	await _check_driver_clearance(map, cam)
	await _check_lane_reservations(map, cam)
	await _check_overtakes(g, map, cam)
	await _check_cut_clearance(g, map, cam)
	_check_edge_replacement(g, map, cam)
	await _check_clear_start(g, map, cam)
	await _sample_submissions(data, map, cam)
	await _check_census(g, map, cam)
	await _check_coming_player(g, map, cam)
	# The level cases need real ramp, deck and terrain heights: the sector split (verify step
	# trafficlevels, CI group smoke). The quick tier has only centrum.json.
	var runtime_levels := "--runtime-levels" in OS.get_cmdline_user_args()
	if runtime_levels or ResourceLoader.exists("res://map/index.res"):
		await _check_map_clearance(cam, runtime_levels)
	else:
		print("traffic bodies: level cases skipped (no game/map/index.res; step trafficlevels runs them)")
	await _check_racer_recovery(g, map, cam)
	await _check_recovery_junction(map, cam)
	await _check_recovery_street_crossing(map, cam)
	if verbose:
		print("traffic bodies: %.1f µs a step" % (float(usec) / (60 * SECONDS)))
	for c in root.get_children():
		c.queue_free()
	await process_frame
	if problems.is_empty():
		print("check_traffic_bodies: OK (lamp buffer round-trips; PT-66 setup stayed idle; %d s at %s: most %d cars in %.0f m, %d crowded steps, the %d nearest bodied every step, no body handed over; %.1f µs a step)" % [
				SECONDS, AT, most, Traffic.BODY_RANGE, crowded, Traffic.BODIES, float(usec) / (60 * SECONDS)])
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_traffic_bodies: %d problems" % problems.size())
		quit(1)


## Every body and its final morph stream share one set of finishes and the correct outward faces.
func _check_near_meshes() -> void:
	var cold := NearCars._meshes.is_empty()
	for cabin in NearCars.CABINS:
		var bodies: Array[Models.Shape] = []
		var start := Time.get_ticks_usec()
		var mesh := NearCars.family_mesh(cabin)
		var triangles := mesh.surface_get_array_index_len(0) / 3
		if cold:
			print("street cabin %d mesh: %d triangles, %.2f ms cold" % [
					cabin, triangles, (Time.get_ticks_usec() - start) / 1000.0])
		else:
			print("street cabin %d mesh: %d triangles (cached)" % [cabin, triangles])
		if mesh.get_surface_count() != 1 or triangles > 1250:
			problems.append("street cabin %d exceeds the family cap" % cabin)
		for chassis in NearCars.BODIES.size():
			var s := NearCars.body(chassis, cabin)
			bodies.append(s)
			_check_near_shape(NearCars.BODIES[chassis][cabin], s, Models.TRAFFIC[0][chassis]["size"])
		var shapes := NearCars.align(bodies)
		var first := shapes[0]
		for i in shapes.size():
			var s := shapes[i]
			if s.col != first.col or s.uv != first.uv or s.pos.size() != first.pos.size():
				problems.append("street cabin %d shape %d has a different morph finish stream" % [cabin, i])
			var real := 0
			for triangle in s.solid.size():
				var v := triangle * 3
				if s.solid[triangle]:
					real += 1
				elif s.pos[v] != s.pos[v + 1] or s.pos[v] != s.pos[v + 2]:
					problems.append("street padding triangle has area")
					break
			if real != bodies[i].solid.count(1):
				problems.append("street cabin %d shape %d lost triangles during alignment" % [cabin, i])


func _check_near_shape(id: String, s: Models.Shape, size: Vector3) -> void:
	var bounds := AABB(s.pos[0], Vector3.ZERO)
	var tyre_y := PackedFloat32Array([INF, INF, INF, INF])
	var seen := {}
	var winding := 0
	var triangles := 0
	var reflectors := 0
	var head_low := PackedFloat32Array([INF, INF])
	var head_high := PackedFloat32Array([-INF, -INF])
	var front_tail := false
	for t in s.solid.size():
		if s.solid[t] == 0:
			continue
		triangles += 1
		var i := t * 3
		var normal := s.nrm[i]
		var cross := (s.pos[i + 2] - s.pos[i]).cross(s.pos[i + 1] - s.pos[i])
		if not normal.is_finite() or cross.dot(normal) <= 0.0:
			winding += 1
		var part := s.uv[i]
		var centre := (s.pos[i] + s.pos[i + 1] + s.pos[i + 2]) / 3.0
		var right := centre.x > 0.0
		for v in range(i, i + 3):
			var p := s.pos[v]
			if part.x not in [Models.DRESS_L, Models.DRESS_WEDDING]:
				bounds = bounds.expand(p)
			if s.col[v] == Models.TYRE:
				var wheel := (2 if p.z > 0.0 else 0) + int(p.x > 0.0)
				tyre_y[wheel] = minf(tyre_y[wheel], p.y)
			if s.col[v] == Color("#536579"):
				seen["sky"] = true
		if part.x == Models.HEAD_LAMP and part.y == Models.ROAD_LAMP_FACE and centre.z < 0.0 and normal.z < -0.35:
			seen["head" + str(right)] = true
			if normal.z < -0.98:
				for v in range(i, i + 3):
					head_low[int(right)] = minf(head_low[int(right)], s.pos[v].y)
					head_high[int(right)] = maxf(head_high[int(right)], s.pos[v].y)
		elif part.x == Models.TAIL_LAMP and part.y == Models.ROAD_LAMP_FACE and centre.z > 0.0 and normal.z > 0.35:
			seen["tail" + str(right)] = true
		elif part.x == Models.TRAFFIC_SIGNAL:
			var signal_id := 1 + int(right) + (2 if centre.z > 0.0 else 0)
			if part.y == signal_id and absf(normal.z) > 0.35:
				seen[signal_id] = true
		elif part.x in [Models.DRESS_L, Models.DRESS_WEDDING]:
			seen[part.x] = true
		if s.col[i] == Color("#781c24") and normal.z > 0.35:
			reflectors |= 1 << int(right)
		if part.x == Models.TAIL_LAMP and not front_tail:
			front_tail = _tail_seen_from_front(s, centre, normal)
	print("%s: %d triangles, %.3f × %.3f m" % [id, triangles, bounds.size.x, bounds.size.z])
	if triangles > 950 or absf(bounds.size.x - size.x) > 0.12 or absf(bounds.size.z - size.z) > 0.12:
		problems.append("%s: body cap or footprint exceeded" % id)
	if winding or absf(bounds.position.y) > 0.002:
		problems.append("%s: %d inward faces, lowest point %.4f m" % [id, winding, bounds.position.y])
	for y in tyre_y:
		if absf(y) > 0.002:
			problems.append("%s: at least one tyre misses the ground" % id)
			break
	for finish: Variant in ["headfalse", "headtrue", "tailfalse", "tailtrue", 1, 2, 3, 4, Models.DRESS_L, Models.DRESS_WEDDING, "sky"]:
		if not seen.has(finish):
			problems.append("%s: missing visible finish %s" % [id, finish])
	if reflectors != 3:
		problems.append("%s: needs both rear reflectors" % id)
	if front_tail:
		problems.append("%s: a tail lamp shows from the front three-quarter view" % id)
	var big_nose := id in ["small_crossover", "compact_suv", "coupe_crossover", "mpv", "pickup"]
	for side in 2:
		if head_high[side] - head_low[side] < (0.16 if big_nose else 0.12):
			problems.append("%s: headlamp on side %d has too little upright lens" % [id, side])
	for angle in [17.0, 25.0]:
		var rear := Vector3.BACK.rotated(Vector3.LEFT, deg_to_rad(angle))
		if not _rear_tyre_exposed(s, rear, -1.0) or not _rear_tyre_exposed(s, rear, 1.0):
			problems.append("%s: a rear tyre is hidden at %.0f degrees" % [id, angle])


func _tail_seen_from_front(s: Models.Shape, at: Vector3, normal: Vector3) -> bool:
	for yaw in [-25.0, 0.0, 25.0]:
		var front := Vector3.FORWARD.rotated(Vector3.RIGHT, deg_to_rad(24.0)).rotated(Vector3.UP, deg_to_rad(yaw))
		if normal.dot(front) > 0.001 and not _body_blocks_ray(s, at + front * 0.001, front):
			return true
	return false


func _body_blocks_ray(s: Models.Shape, at: Vector3, direction: Vector3) -> bool:
	for j in range(0, s.pos.size(), 3):
		if s.uv[j].x < Models.DRESS_L or s.uv[j].x > Models.DRESS_WEDDING:
			if Geometry3D.ray_intersects_triangle(at, direction, s.pos[j], s.pos[j + 1], s.pos[j + 2]) != null:
				return true
	return false


func _rear_tyre_exposed(s: Models.Shape, rear: Vector3, side: float) -> bool:
	for i in range(0, s.pos.size(), 3):
		if s.solid[i / 3] == 0 or s.col[i] != Models.TYRE or s.nrm[i].dot(rear) < 0.25:
			continue
		var a := s.pos[i]
		var b := s.pos[i + 1]
		var c := s.pos[i + 2]
		var centre := (a + b + c) / 3.0
		if centre.x * side <= 0.0 or centre.z <= 0.0:
			continue
		var edge := a
		if b.x * side > edge.x * side:
			edge = b
		if c.x * side > edge.x * side:
			edge = c
		var start := centre.lerp(edge, 0.8) + rear * 0.001
		if not _body_blocks_ray(s, start, rear):
			return true
	return false


## The dummy renderer has no buffer readback. Read the exact row handed to its near submission.
func _near_row(near: NearCars, d: Traffic.Driver) -> PackedFloat32Array:
	var index := near._selected.find(d)
	if index < 0 or near._draw_at[index] < 0:
		return PackedFloat32Array()
	var at := near._draw_at[index]
	var bank := at / NearCars.CAPACITY
	var row := at % NearCars.CAPACITY
	if row >= near.batches[bank].visible_instance_count:
		return PackedFloat32Array()
	var offset := row * near._stride
	var buf := near._buffers[bank]
	var result := buf.slice(offset, offset + 12)
	result.append_array(buf.slice(offset + near._stride - 4, offset + near._stride))
	return result


func _near_once(t: Traffic, d: Traffic.Driver, expected: PackedFloat32Array, near: bool, step: String) -> void:
	var body := _near_row(t._near_cars, d)
	var far := t._buf[Traffic.Kind.CAR].slice(d.row * 16, (d.row + 1) * 16)
	var folded := far.slice(0, 12) == InstanceBuffers.HOLE.slice(0, 12)
	if (near and (body != expected or not folded)) or (not near and (not body.is_empty() or far != expected)):
		problems.append("street row: %s did not submit the complete row to exactly one body" % step)


## Taxis and the rest: only the nearest few of a kind get the street body, each row drawn by exactly one body, and none
## is left behind when its driver goes or the level turns them off.
func _check_near_fleet(t: UploadTraffic, cam: Camera3D) -> void:
	var fleet := t._near_fleet
	var far := t._buf[Traffic.Kind.TAXI]
	var was_level := Tiers.level
	Tiers.level = Tiers.HIGH
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.position = Vector3.ZERO
	cam.rotation = Vector3.ZERO
	cam.far = 140.0
	var was_active := t._active.duplicate()
	var taxis: Array[Traffic.Driver] = []
	for k in 5:
		var d := Traffic.Driver.new()
		d.kind = Traffic.Kind.TAXI
		d.slot = k
		d.active = true
		d.generation = 900 + k
		d.edge = -1
		d.pos = Vector3(0, 0, -60.0 + 10.0 * k)  # 60, 50, 40, 30 and 20 m ahead
		taxis.append(d)
	t._active.assign(taxis)
	var most := int(Tiers.value(Tiers.level, "lens_fleet", 4))
	var mm: MultiMesh = fleet.batches[Traffic.Kind.TAXI]
	t.street_view = true
	t._update_view()
	fleet._tick = 0
	t._write(0.1)
	for k in 5:
		var d := taxis[k]
		var folded := d.row >= 0 and far[d.row * 16 + 5] == 0.0
		if d.row < 0 or folded != (k >= 5 - most):
			problems.append("near fleet: the taxi %d m ahead is drawn by the wrong body (row %d)" % [60 - 10 * k, d.row])
	if mm.visible_instance_count != most or not fleet._nodes[Traffic.Kind.TAXI].visible or fleet._nodes[Traffic.Kind.VAN].visible:
		problems.append("near fleet: %d street taxis drawn, %d wanted, or an empty batch left on" % [mm.visible_instance_count, most])
	taxis[4].active = false
	fleet.drop(taxis[4])
	if mm.visible_instance_count != 0:
		problems.append("near fleet: a freed taxi kept its street body")
	t._active.erase(taxis[4])
	Tiers.overrides["lens_fleet"] = 0
	t._write(0.1)
	if mm.visible_instance_count != 0 or far[taxis[3].row * 16 + 5] == 0.0:
		problems.append("near fleet: lens_fleet=0 left a street body or hid a plain one")
	Tiers.overrides.erase("lens_fleet")
	t._active.assign(was_active)
	far.fill(0.0)
	Tiers.level = was_level
	t.street_view = false
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	t._update_view()
	t._write()


func _check_near_rows(t: UploadTraffic, cam: Camera3D) -> void:
	var kind := Traffic.Kind.CAR
	var saved_level := Tiers.level
	var saved_blocks := Tiers.blocks
	Tiers.level = Tiers.LOW
	Tiers.blocks = false
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.position = Vector3.ZERO
	cam.far = 140.0
	var hidden := t.add_car(0, 0, t.graph.e_s0[0], 3, Color.WHITE)
	var d := t.add_car(0, 0, t.graph.e_s0[0], 2, Color.WHITE, Traffic.DRESS_WEDDING)
	hidden.pos = Vector3(120, 0, -20)
	d.pos = Vector3(0, 0, -35)
	d.upload_paint = FleetLooks.pack(FleetLooks.SWATCHES[12], 2, 3)
	d.yaw = 0.3
	d.hit_yaw = -0.2
	d.hit_shift = Vector3(0.6, 0.2, -0.4)
	d.clip = 0.82
	d.brake_lamp = true
	d.indicator = Traffic.Indicator.RIGHT
	t._update_view()
	t._write()
	var expected := t._buf[kind].slice(d.row * 16, (d.row + 1) * 16)
	t.carriers.append(d)
	t.street_view = true
	t._update_view()
	t._write()
	_near_once(t, d, expected, true, "hit pose and clipped, compact row")
	# What rides on the roof follows the pose the car had before its far row was folded (roof_cargo.gd).
	if not d.drawn.basis.y.is_equal_approx(Vector3(expected[1], expected[5], expected[9])) or not d.drawn.origin.is_equal_approx(Vector3(expected[3], expected[7], expected[11])):
		problems.append("near rows: a roof load lost its car's pose when the near body took over (%s)" % d.drawn)
	t.carriers.erase(d)
	if d.row != 0 or hidden.row != -1 or t._near_cars.batches[2].visible_instance_count != 1:
		problems.append("street row: wrong compact row or cabin")
	if t._near_cars.batches[2].custom_aabb != t.cars_box:
		problems.append("street row: near batches lost traffic's bounds")
	_check_near_brake_bits(t, d)
	d.brake_pitch = 0.11
	t._brake_visuals.append(d)
	# Compare with the stable layout. The same car has a different render row there.
	t.street_view = false
	t._update_view()
	t._write()
	expected = t._buf[kind].slice(d.row * 16, (d.row + 1) * 16)
	t.street_view = true
	t._update_view()
	t._write()
	_near_once(t, d, expected, true, "pitched hit pose and clipped, compact row")
	# Start inside 55 m, retain throughout the hysteresis band, release beyond it and stay far on return.
	for step: Array in [[58.0, true], [63.0, false], [58.0, false], [54.0, true]]:
		d.pos.z = -step[0]
		for f in NearCars.PICK_EVERY:
			t._write()
		var has_near := not _near_row(t._near_cars, d).is_empty()
		var has_far := t._buf[kind][d.row * 16 + 5] != 0.0
		if has_near != step[1] or has_far == has_near:
			problems.append("street row: wrong handoff at %.0f m (near expected: %s)" % step)
	while t._near_cars._tick != 0:
		t._write()
	var slot := d.slot
	var generation := d.generation
	t._release(d)
	if not _near_row(t._near_cars, d).is_empty() or t._near_cars.batches[2].visible_instance_count != 0 or t._near_cars._nodes[2].visible:
		problems.append("street row: a removed driver kept a near body")
	d = t.add_car(0, 0, t.graph.e_s0[0], 0, Color.WHITE)
	d.pos = Vector3(0, 0, -23)
	t._near_cars._tick = 1
	t._write()
	if d.slot != slot or d.generation == generation or not _near_row(t._near_cars, d).is_empty() or t._buf[kind][d.row * 16 + 5] != 1.0:
		problems.append("street row: a reused slot inherited its previous owner's near body")
	for f in NearCars.PICK_EVERY:
		t._write()
	if _near_row(t._near_cars, d).is_empty():
		problems.append("street row: reused car was still far after selection")
	Tiers.blocks = true
	t._update_view()
	t._write()
	if not _near_row(t._near_cars, d).is_empty() or t._buf[kind][d.row * 16 + 5] != 1.0:
		problems.append("street row: Blocks drew a near body")
	Tiers.blocks = saved_blocks
	for f in NearCars.PICK_EVERY:
		t._update_view()
		t._write()
	Tiers.overrides["lens_cars"] = 0
	t._write()
	if not _near_row(t._near_cars, d).is_empty():
		problems.append("street row: lens_cars=0 did not turn the near bodies off")
	Tiers.overrides.erase("lens_cars")
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	t._update_view()
	t._write()
	if not _near_row(t._near_cars, d).is_empty() or t._buf[kind][d.row * 16 + 5] != 1.0:
		problems.append("street row: view from above failed to restore the far body")
	for mm in t._near_cars.batches:
		if mm.visible_instance_count != 0:
			problems.append("street row: an inactive near batch still draws")
	for node in t._near_cars._nodes:
		if node.visible:
			problems.append("street row: an empty near batch still costs a draw")
	t._release(d)
	t._release(hidden)
	t.street_view = false
	Tiers.level = saved_level
	t._update_view()
	t._write()


## Day and night use the same packed bit. Exercise the ordinary driver's live lamp update and upload.
func _check_near_brake_bits(t: Traffic, d: Traffic.Driver) -> void:
	var clock := t.graph.clock
	d.visible = true
	d.brake_lamp = false
	for state: Array in [[10.0, 0.0, false, false], [5.0, -4.0, false, true],
			[0.0, 0.0, true, true], [8.0, 0.0, false, false]]:
		d.v = state[0]
		d.accel_now = state[1]
		t.graph.clock += Manners.BRAKE_HOLD + 0.1
		t._road_brake_visuals(d, false, d.v, state[2], 1.0 / 60.0)
		t._write()
		var row := _near_row(t._near_cars, d)
		if row.size() != 16 or bool(int(row[15]) & Traffic.BRAKE_BIT) != state[3]:
			problems.append("street row: wrong brake bit at %.1f m/s (waiting %s)" % [state[0], state[2]])
	t.graph.clock = clock
	d.brake_lamp = true


## Build through the city path to exercise the original row packing even with the dummy renderer.
func _parking_tiles(spots: Array[Transform3D], terrain: Node3D, parking: SoftThings) -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/foliage.gdshader")
	material.set_shader_parameter("sway", 0.0)
	var paints: Array[Color] = []
	for i in spots.size():
		var paint: Color = FleetLooks.SWATCHES[i % FleetLooks.SWATCHES.size()]
		paint.a = (255.0 - float(i % 16)) / 255.0
		paints.append(paint)
	var builder := MapBuilder.new()
	builder._tree_multimesh(Models.parked_mesh(), material, spots, paints, [], terrain, MapBuilder.PARKED_TILE)
	builder.free()
	parking.add_sector(terrain)


func _parked_body(near: NearCars, tile: SoftThings.ParkedTile, slot: int, detailed: bool, step: String) -> void:
	var src := slot * MapBuilder.PARKED_ROW_SIZE
	var far := tile.rows if tile.draw.is_empty() else tile.draw
	var far_on := far.is_empty() or far[src + 5] >= 0.01
	var count := 0
	for i in near._parked_size:
		var p := near._parked[i]
		if p.tile != tile or p.slot != slot:
			continue
		var bank := p.draw_at / NearCars.CAPACITY
		var at := p.draw_at % NearCars.CAPACITY
		if p.draw_at < 0 or at >= near.batches[bank].visible_instance_count:
			continue
		count += 1
		var row := near._buffers[bank]
		var dst := at * near._stride
		var shape := clampi(roundi((1.0 - tile.base[src + 15]) * 255.0), 0, 15)
		var paint := FleetLooks.pack(Color(tile.base[src + 12], tile.base[src + 13], tile.base[src + 14],
				-1.0 - float(shape >> 2)), p.cabin, shape & 3)
		if not MapBuilder.parked_pose(row, dst).is_equal_approx(MapBuilder.parked_pose(tile.rows, src)) \
				or not Color(row[dst + near._stride - 4], row[dst + near._stride - 3],
						row[dst + near._stride - 2], row[dst + near._stride - 1]).is_equal_approx(paint):
			problems.append("parked row: %s changed the pose, finish or lights-off packing" % step)
	if count != int(detailed) or far_on == detailed:
		problems.append("parked row: %s expected near %s, had %d near and far %s" % [step, detailed, count, far_on])


func _check_near_parking(t: UploadTraffic, cam: Camera3D) -> void:
	var parking := SoftThings.new()
	parking.no_soft = true
	root.add_child(parking)
	var terrain := Node3D.new()
	terrain.visible = false
	var spots: Array[Transform3D] = []
	for i in 16:
		spots.append(Transform3D(Basis(Vector3.FORWARD, 0.02 * i), Vector3(0.5 + i % 4, 0.0, -32.0 - i / 4)))
	_parking_tiles(spots, terrain, parking)
	var tile := parking.parked_tiles[0]
	terrain.remove_child(tile.node)
	root.add_child(terrain)
	var near := t._near_cars
	near.bind_parking(parking)
	var saved_level := Tiers.level
	var saved_blocks := Tiers.blocks
	var saved_overrides := Tiers.overrides.duplicate()
	Tiers.level = Tiers.ULTRA
	Tiers.blocks = false
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 50.0
	cam.position = Vector3(0.0, 0.0, 1.0)
	t.street_view = true
	t._update_view()
	t._write()
	if near._parked_size != 0 or not tile.rows.is_empty():
		problems.append("parked row: an unfinished sector lent a parked body")
	terrain.add_child(tile.node)
	terrain.visible = true
	parking.add_sector(terrain)
	cam.position.z = 8.0
	t._write()
	_parked_body(near, tile, 0, false, "before approach")
	cam.position.z = 1.0
	t._update_view()
	t._write()
	_parked_body(near, tile, 0, true, "approach")
	var pick := near._parked_camera
	cam.position.z = 2.0
	cam.rotation.y = deg_to_rad(8.0)
	t._write()
	if near._parked_camera != pick:
		problems.append("parked row: a small camera move repicked the kerb")
	cam.rotation.y = deg_to_rad(11.0)
	t._write()
	if near._parked_camera == pick:
		problems.append("parked row: turning past 10 degrees did not pick again")
	cam.rotation.y = 0.0
	cam.position.z = 6.0
	t._write()
	_parked_body(near, tile, 0, true, "inside the leave band")
	cam.position.z = 9.0
	t._write()
	_parked_body(near, tile, 0, false, "beyond 40 m")
	cam.position.z = 6.0
	t._write()
	_parked_body(near, tile, 0, false, "outside the entry band")
	cam.position.z = -4.0
	t._write()
	if near._parked_size != NearCars.PARKED_LIMIT:
		problems.append("parked row: could not fill the full quota")
	_parked_body(near, tile, 4, true, "saloon body")
	_parked_body(near, tile, 8, true, "estate body")
	_parked_body(near, tile, 12, true, "SUV body")
	for i in NearCars.LIMIT:
		var d := t.add_car(0, 0, t.graph.e_s0[0], i % 4, Color.WHITE)
		d.pos = Vector3((i % 4 - 1.5) * 2.5, 0.0, -19.0 - i / 4 * 4.0)
		d.upload_paint = FleetLooks.pack(FleetLooks.SWATCHES[i], 0, 0)
	for frame in NearCars.PICK_EVERY:
		t._write()
	var total := 0
	for batch in near.batches:
		total += batch.visible_instance_count
	if total != NearCars.CAPACITY or near._size != NearCars.LIMIT or near._parked_size != NearCars.PARKED_LIMIT:
		problems.append("parked row: parked cars took a traffic slot at full quota")
	while not t._active.is_empty():
		t._release(t._active.back())
	var pushed := Transform3D(Basis(Vector3.UP, 0.47), spots[0].origin + Vector3(0.1, 0.0, 0.3))
	parking._set_parked_slot_transform(tile.mm, 0, pushed)
	t._write()
	_parked_body(near, tile, 0, true, "pushed with fixed camera")
	parking._set_parked_slot_transform(tile.mm, 0, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), pushed.origin))
	if tile.draw[5] >= 0.01 or tile.masked[0] != 0 or near._parked_size != NearCars.PARKED_LIMIT - 1:
		problems.append("parked row: a tow kept one of the two bodies alive")
	parking._set_parked_slot_transform(tile.mm, 0, pushed)
	t._write()
	_parked_body(near, tile, 0, true, "returned after tow")
	var outside := pushed
	outside.origin.z -= 20.0
	parking._set_parked_slot_transform(tile.mm, 0, outside)
	t._write()
	_parked_body(near, tile, 0, false, "pushed out of range")
	parking._set_parked_slot_transform(tile.mm, 0, pushed)
	cam.position.z -= 2.1
	t._write()
	_parked_body(near, tile, 0, true, "approach after the push")
	Tiers.level = Tiers.LOW
	t._write()
	if near._parked_size != int(Tiers.value(Tiers.LOW, "lens_parked_near", 99)):
		problems.append("parked row: Low did not reduce the live quota")
	for key: String in ["lens_parked_near", "lens_cars"]:
		Tiers.overrides = Tiers.parse_overrides(key + "=0")
		t._write()
		_parked_body(near, tile, 0, false, key + "=0")
		if tile.masked.count(1) != 0 or near._parked_size != 0 or tile.draw != tile.rows:
			problems.append("parked row: %s=0 did not restore all parked tile rows" % key)
		Tiers.overrides.clear()
		t._write()
	Tiers.blocks = true
	t._write()
	_parked_body(near, tile, 0, false, "Blocks")
	Tiers.blocks = false
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	t._update_view()
	t._write()
	_parked_body(near, tile, 0, false, "view from above")
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	t._update_view()
	t._write()
	terrain.free()
	if near._parked_size != 0 or not parking.parked_tiles.is_empty() or tile.masked.count(1) != 0:
		problems.append("parked row: unloaded tile did not give back its far slots")
	for batch in near.batches:
		if batch.visible_instance_count != 0:
			problems.append("parked row: a body survived its tile")
	# The same street streamed in again lends its cars afresh, each drawn once.
	var again := Node3D.new()
	root.add_child(again)
	_parking_tiles(spots, again, parking)
	t._write()
	var drawn := 0
	for slot in spots.size():
		var lent: bool = not parking.parked_tiles[0].masked.is_empty() and parking.parked_tiles[0].masked[slot] != 0
		drawn += int(lent)
		_parked_body(near, parking.parked_tiles[0], slot, lent, "loaded again")
	if drawn != near._parked_size or drawn == 0:
		problems.append("parked row: %d loans after the street came back, %d hidden far rows" % [near._parked_size, drawn])
	again.free()
	var aborted := Node3D.new()
	_parking_tiles(spots, aborted, parking)
	var queued := aborted.get_child(0)
	aborted.remove_child(queued)
	root.add_child(aborted)
	queued.free()
	aborted.free()
	if not parking.parked_tiles.is_empty():
		problems.append("parked row: an aborted sector left its queued tile indexed")
	near.bind_parking(null)
	parking.free()
	t.street_view = false
	Tiers.level = saved_level
	Tiers.blocks = saved_blocks
	Tiers.overrides = saved_overrides
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.position = Vector3.ZERO
	t._update_view()
	t._write()


## Time the extra work at full quota, with every thirtieth sample crossing a pick
## threshold. Also stress a cold pick and the full-capacity swap between two sets.
func _bench_near_parking(t: Traffic, cam: Camera3D) -> void:
	var near := t._near_cars
	var parking := SoftThings.new()
	root.add_child(parking)
	var terrain := Node3D.new()
	root.add_child(terrain)
	var spots: Array[Transform3D] = []
	for i in 200:
		spots.append(Transform3D(Basis.IDENTITY, Vector3((i % 10 - 4.5) * 1.45, 0.0, -31.0 + float(i / 10))))
	_parking_tiles(spots, terrain, parking)
	near.bind_parking(parking)
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 50.0
	cam.position = Vector3(0.0, 6.5, 0.0)
	cam.rotation.x = deg_to_rad(-17.0)
	var far := t._buf[Traffic.Kind.CAR]
	var at := Time.get_ticks_usec()
	near.upload(NearCars.LIMIT, t._active, cam, far, NearCars.PARKED_LIMIT)
	var cold := Time.get_ticks_usec() - at
	if near._parked_size != NearCars.PARKED_LIMIT:
		problems.append("parked bench: the 200-car fixture did not fill the quota")
	var nearest_far := INF
	var furthest_near := 0.0
	for tile in parking.parked_tiles:
		for slot in tile.mm.instance_count:
			var pose := MapBuilder.parked_pose(tile.rows, slot * MapBuilder.PARKED_ROW_SIZE)
			var dist := cam.position.distance_squared_to(pose.origin)
			if tile.masked.is_empty() or tile.masked[slot] == 0:
				nearest_far = minf(nearest_far, dist)
			else:
				furthest_near = maxf(furthest_near, dist)
	if nearest_far + 0.001 < furthest_near:
		problems.append("parked bench: closer distance %.4f m² was missed for %.4f m²" % [nearest_far, furthest_near])
	const FRAMES := 6000
	var off_usec := 0
	var on_usec := 0
	var picks := PackedInt32Array()
	picks.resize(FRAMES / 30)
	for i in FRAMES:
		at = Time.get_ticks_usec()
		near.upload(NearCars.LIMIT, t._active, cam, far, 0)
		off_usec += Time.get_ticks_usec() - at
	near.upload(NearCars.LIMIT, t._active, cam, far, NearCars.PARKED_LIMIT)
	for i in FRAMES:
		var step := i % 30
		var side := -4.0 if i % 60 < 30 else 4.0
		cam.position.x = side + 0.018 * step
		at = Time.get_ticks_usec()
		near.upload(NearCars.LIMIT, t._active, cam, far, NearCars.PARKED_LIMIT)
		var took := Time.get_ticks_usec() - at
		on_usec += took
		if step == 0:
			picks[i / 30] = took
	picks.sort()
	print("parked lens (200 cars): %.4f ms off, %.4f ms on, %.3f ms worst pick, %.3f ms pick p95, %.3f ms cold" % [
			float(off_usec) / FRAMES / 1000.0, float(on_usec) / FRAMES / 1000.0, picks[-1] / 1000.0,
			picks[picks.size() * 95 / 100] / 1000.0, cold / 1000.0])
	near.upload(0, t._active, cam, far)
	near.bind_parking(null)
	terrain.free()
	parking.free()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.position = Vector3.ZERO
	cam.rotation = Vector3.ZERO
	t._update_view()


## Measure selection, row copies, folding and submissions at a full quota across all three batches.
func _bench_near(t: Traffic, cam: Camera3D) -> void:
	var near := t._near_cars
	var kind := Traffic.Kind.CAR
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.far = 140.0
	for i in 60:
		var d := t.add_car(0, 0, t.graph.e_s0[0], i % 4, Color.WHITE)
		d.pos = Vector3((i % 6 - 3) * 2.6, 0, -18.0 - ((i * 7) % 60) * 0.55)
		d.upload_paint = FleetLooks.pack(FleetLooks.SWATCHES[i % 28], i % 3, i % 4)
	t._update_view()
	t._write()
	var source := t._buf[kind]
	var samples := PackedInt32Array()
	const FRAMES := 6000
	samples.resize(FRAMES)
	var inactive_start := Time.get_ticks_usec()
	for i in FRAMES:
		near.upload(0, t._active, cam, source)
	var inactive_ms := float(Time.get_ticks_usec() - inactive_start) / FRAMES / 1000.0
	var sum := 0
	for i in FRAMES:
		var buffer := source.duplicate()
		var start := Time.get_ticks_usec()
		near.upload(NearCars.LIMIT, t._active, cam, buffer)
		var usec := Time.get_ticks_usec() - start
		samples[i] = usec
		sum += usec
	samples.sort()
	print("street selection + copy + send (60 cars): %.4f ms inactive, %.3f ms mean, %.3f ms p95" % [
			inactive_ms, float(sum) / FRAMES / 1000.0, samples[FRAMES * 95 / 100] / 1000.0])
	var selected := 0
	for mm in near.batches:
		selected += mm.visible_instance_count
	if selected != NearCars.LIMIT:
		problems.append("street bench: did not fill the 12 slots")
	var distances: Array[float] = []
	for d in t._active:
		distances.append(d.pos.distance_squared_to(cam.position))
	distances.sort()
	for i in near._size:
		var d := near._selected[i]
		if d.pos.distance_squared_to(cam.position) > distances[NearCars.LIMIT - 1]:
			problems.append("street bench: selected a car outside the nearest twelve")
			break
	# A level's smaller share (tiers.gd `lens_cars`) still takes the nearest cars.
	near.upload(0, t._active, cam, source)
	near.upload(4, t._active, cam, source.duplicate())
	if near._size != 4:
		problems.append("street bench: a level that asks for 4 cars drew %d" % near._size)
	for i in near._size:
		var at := near._draw_at[i]
		var bank := at / NearCars.CAPACITY
		var index := at % NearCars.CAPACITY
		if at >= 0 and index < near.batches[bank].visible_instance_count - 1:
			near.drop(near._selected[i])
			for k in 12:
				if near._buffers[bank][index * near._stride + k] != 0.0:
					problems.append("street bench: a car freed in the middle of a batch still has its row")
					break
			break
	for i in near._size:
		if near._selected[i].pos.distance_squared_to(cam.position) > distances[3]:
			problems.append("street bench: a level's 4 cars are not the nearest")
			break
	while not t._active.is_empty():
		t._release(t._active.back())
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	t._update_view()
	t._write()


func _check_road_meshes() -> void:
	for rich in [false, true]:
		_check_car_banks(Models._road_cars(rich), rich)
		var taxis: Array = []
		for shape in 4:
			taxis.append(Models._taxi(shape, false, rich))
		_check_taxi_parts(taxis)
		var police: Array = []
		for shape in 4:
			police.append(Models._police(shape, rich))
		_check_raw_family("POLICE", police, rich)
		_check_lineup(rich)
		var level := "rich" if rich else "lean"
		_check_family("CAR " + level, Models.traffic_mesh(Traffic.Kind.CAR, rich), 320 if rich else 224, 772 if rich else 520)
		_check_family("TAXI " + level, Models.traffic_mesh(Traffic.Kind.TAXI, rich), 468 if rich else 384, 0x7fffffff)
		_check_family("POLICE " + level, Models.police_mesh(rich), 780 if rich else 698, 2163 if rich else 1366)
		_check_family("VAN " + level, Models.traffic_mesh(Traffic.Kind.VAN, rich), 560 if rich else 452, 1400 if rich else 1049, Traffic.Kind.VAN)
		_check_family("BUS day " + level, Models.bus_mesh(rich), 1860 if rich else 1430, 3610 if rich else 2830, Traffic.Kind.BUS)
		_check_family("BUS night " + level, Traffic.night_bus_mesh(rich), 1900 if rich else 1470, 3710 if rich else 2920, Traffic.Kind.BUS)
		var vans: Array[Models.Shape] = []
		var buses: Array[Models.Shape] = []
		var night_buses: Array[Models.Shape] = []
		for shape in 4:
			vans.append(Models._van(shape, rich))
		for shape in 3:
			buses.append(Models.bus_shape(shape, rich))
			night_buses.append(Traffic._night_bus_shape(shape, rich))
		_check_service_streams("VAN " + level, vans)
		_check_service_streams("BUS day " + level, buses)
		_check_service_streams("BUS night " + level, night_buses)
		_check_delivery_geometry(vans[Models.VAN_PANEL], vans[Models.VAN_BOX])
	for shape in 4:
		if Traffic.body_alpha(Traffic.Kind.CAR, shape) != shape \
				or Traffic.body_alpha(Traffic.Kind.CAR, shape, false, Traffic.DRESS_ELKA) != shape + 12 \
				or Traffic.body_alpha(Traffic.Kind.CAR, shape, false, Traffic.DRESS_WEDDING) != shape + 16:
			problems.append("CAR %d: packed dress mode changed" % shape)


func _check_delivery_geometry(panel: Models.Shape, box: Models.Shape) -> void:
	var seam_z := INF
	var glass_z := -INF
	for i in range(0, panel.pos.size(), 3):
		if panel.pos[i] == panel.pos[i + 1] or panel.nrm[i].z < 0.99:
			continue
		if panel.col[i] == Color("#353940"):
			seam_z = minf(seam_z, panel.pos[i].z)
		elif panel.col[i] == Models.GLASS:
			glass_z = maxf(glass_z, panel.pos[i].z)
	if seam_z == INF or glass_z == -INF or seam_z - glass_z < 0.003:
		problems.append("panel van: split-door seam lacks clearance over the rear glass")

	var end: float = Models.TRAFFIC[Traffic.Kind.VAN][Models.VAN_BOX]["size"].z * 0.5
	var box_bottom := INF
	var chassis_top := -INF
	for i in box.pos.size():
		var v := box.pos[i]
		if not is_equal_approx(v.z, end):
			continue
		if is_equal_approx(absf(v.x), 1.04):
			box_bottom = minf(box_bottom, v.y)
		elif is_equal_approx(absf(v.x), 0.99):
			chassis_top = maxf(chassis_top, v.y)
	if absf(box_bottom - chassis_top) > 0.001:
		problems.append("box van: cargo base height %s misses chassis height %s at the tail" % [box_bottom, chassis_top])


func _check_service_streams(label: String, shapes: Array[Models.Shape]) -> void:
	var base := shapes[0]
	var winding := {}
	for shape in shapes:
		if shape.uv != base.uv or shape.col != base.col:
			problems.append(label + ": raw colour or UV stream differs from shape zero")
			return
		for t in shape.flip.size():
			var i := t * 3
			var cross := (shape.pos[i + 1] - shape.pos[i]).cross(shape.pos[i + 2] - shape.pos[i])
			if cross.length_squared() <= 1e-12:
				continue
			if winding.has(t) and winding[t] != shape.flip[t]:
				problems.append("%s: triangle %d winding differs across shapes" % [label, t])
			winding[t] = shape.flip[t]


## family() takes UV and colour from shape zero, so compare each source before packing.
## Independently count real and collapsed geometry by finish, including the beacon beats.
func _check_raw_family(label: String, shapes: Array, rich: bool) -> void:
	var base: Models.Shape = shapes[0]
	for j in range(0, base.uv.size(), 3):
		var uv := base.uv[j]
		if uv.x < Models.PAINT or (uv.x > Models.DRESS_WEDDING and uv.x != Models.TRAFFIC_SIGNAL) or uv != base.uv[j + 1] or uv != base.uv[j + 2]:
			problems.append("%s: invalid raw part at triangle %d" % [label, j / 3])
			return
	for i in shapes.size():
		var shape: Models.Shape = shapes[i]
		var detail := "%s %s shape %d" % [label, "rich" if rich else "lean", i]
		if shape.uv != base.uv or shape.col != base.col:
			problems.append(detail + ": raw colour or UV stream differs from shape zero")
			continue
		var visible := {}
		for j in range(0, shape.pos.size(), 3):
			var cross := (shape.pos[j + 1] - shape.pos[j]).cross(shape.pos[j + 2] - shape.pos[j])
			if cross.length_squared() > 1e-12:
				var finish := [shape.uv[j], shape.col[j]]
				visible[finish] = visible.get(finish, 0) + 1
		var pilot := i == 0
		var pilot_rich := pilot and rich
		_check_accessories(detail, visible, [
			["tyres", Models.FIXED, Models.TYRE, 0.0, 88 if rich else 64],
			["hubs", Models.FIXED, Models.HUB, 0.0, 24 if rich else 16],
			["plate strips", Models.FIXED, Models.L_BLUE, 0.0, 4 if pilot else 0],
			["DRLs", Models.HEAD_LAMP, Color("#e0edff"), 0.0, 4 if pilot_rich else 0],
			["secondary tails", Models.TAIL_LAMP, Color("#e34c42"), 0.0, 4 if pilot_rich else 0],
			["arch lips", Models.FIXED, Color("#262a30"), 0.0, 12 if pilot_rich else 0],
			["mirror wedges", Models.FIXED, Color("#30343b"), 0.0, 6 if pilot_rich else 0],
		])
		_check_accessories(detail, visible, [
			["police door field", Models.FIXED, Color("#1f4fd8"), 0.0, 4 if i in [0, 3] else 0],
			["door lettering", Models.FIXED, Models.POLICE_WHITE, 0.0, 116 if i in [0, 3] else 0],
			["bonnet field", Models.FIXED, Color("#2254dd"), 0.0, 2 if pilot else 0],
			["bonnet lettering", Models.FIXED, Color("#f5f6ef"), 0.0, 58 if pilot else 0],
			["fluorescent stripes", Models.FIXED, Color("#d4e74a"), 0.0, 4 if pilot else 0],
			["patrol checks", Models.FIXED, Color("#e5ebf2"), 0.0, 16 if pilot else 0],
			["quarter glass", Models.FIXED, Color("#232e3c"), 0.0, 4 if pilot else 0],
			["patrol shoulders", Models.FIXED, Color("#aebac9"), 0.0, 4 if pilot else 0],
			["guard band", Models.FIXED, Color("#7a2430"), 0.0, 6 if i == 1 else 0],
			["ambulance band", Models.FIXED, Color("#c52429"), 0.0, 4 if i == 2 else 0],
			["ambulance side glazing", Models.FIXED, Color("#3c4651"), 0.0, 4 if i == 2 else 0],
			["ambulance roof stripe", Models.FIXED, Color("#bd2529"), 0.0, 4 if i == 2 else 0],
			["ambulance lettering", Models.FIXED, Models.AMBULANCE_RED, 0.0, 136 if i == 2 else 0],
			["van checks", Models.FIXED, Color("#1a45bd"), 0.0, 24 if i == 3 else 0],
			["van skirt", Models.FIXED, Color("#2a2d33"), 0.0, 4 if i == 3 else 0],
			["van windows", Models.FIXED, Color("#1d2025"), 0.0, 4 if i == 3 else 0],
		])
		var expected := {0.0: Models.BEACON_AMBER, 4.0: Models.BEACON_AMBER} if i == 1 else {
			0.0: Models.BEACON_BLUE, 2.0: Models.BEACON_BLUE, 4.0: Models.BEACON_BLUE,
			0.5: Models.BEACON_BLUE if i == 2 else Models.BEACON_RED,
			2.5: Models.BEACON_BLUE if i == 2 else Models.BEACON_RED,
			4.5: Models.BEACON_BLUE if i == 2 else Models.BEACON_RED,
		}
		var found := {}
		for finish: Array in visible:
			var uv: Vector2 = finish[0]
			if uv.x != Models.BLINK:
				continue
			if expected.get(uv.y) != finish[1]:
				problems.append("%s: unexpected beacon colour or phase %s" % [detail, finish])
			found[uv.y] = true
		if found.size() != expected.size():
			problems.append("%s: missing beacon phases %s, found %s" % [detail, expected.keys(), found.keys()])

		if pilot:
			_check_patrol_margin(detail, shape)


func _check_patrol_margin(detail: String, shape: Models.Shape) -> void:
	var field := Rect2()
	var lettering := Rect2()
	for i in shape.pos.size():
		var p := shape.pos[i]
		if p.x <= 0.0:
			continue
		var point := Vector2(p.z, p.y)
		if shape.col[i] == Color("#1f4fd8"):
			field = Rect2(point, Vector2.ZERO) if field == Rect2() else field.expand(point)
		elif shape.col[i] == Models.POLICE_WHITE:
			lettering = Rect2(point, Vector2.ZERO) if lettering == Rect2() else lettering.expand(point)
	var required := lettering.grow_individual(0.12, 0.04, 0.12, 0.04)
	if not field.encloses(required):
		problems.append(detail + ": POLICJA lacks the required blue door margins")


func _check_accessories(detail: String, visible: Dictionary, cases: Array) -> void:
	for c: Array in cases:
		var count: int = visible.get([Vector2(c[1], c[3]), c[2]], 0)
		if count != c[4]:
			problems.append("%s: %s has %d visible triangles, wanted %d" % [detail, c[0], count, c[4]])


func _check_car_banks(shapes: Array, rich: bool) -> void:
	var base: Models.Shape = shapes[0]
	for chassis in shapes.size():
		var s: Models.Shape = shapes[chassis]
		if s.uv != base.uv or s.col != base.col or s.flip != base.flip:
			problems.append("CAR %d: moulds disagree on UV, colour or winding order" % chassis)
		var roofs: Array[Rect2] = [Rect2(), Rect2(), Rect2()]
		var visible := {}
		for j in range(0, s.uv.size(), 3):
			var uv := s.uv[j]
			var tag := int(-uv.y) - 16
			var tagged := tag >= 0 and tag < 16 and uv.x in [Models.PAINT, Models.FIXED]
			if uv != s.uv[j + 1] or uv != s.uv[j + 2] or (uv.x == Models.PAINT or uv.y < 0.0) and not tagged:
				problems.append("CAR %d: invalid selector on triangle %d" % [chassis, j / 3])
				return
			if tagged and tag % 4 == 1:
				var cabin := tag / 4 - 1
				for k in range(j, j + 3):
					var v := Vector2(s.pos[k].x, s.pos[k].z)
					roofs[cabin] = Rect2(v, Vector2.ZERO) if roofs[cabin] == Rect2() else roofs[cabin].expand(v)
			var cross := (s.pos[j + 1] - s.pos[j]).cross(s.pos[j + 2] - s.pos[j])
			if cross.length_squared() > 1e-12:
				var finish := [uv, s.col[j]]
				visible[finish] = visible.get(finish, 0) + 1
		if roofs[0] == roofs[1] or roofs[1] == roofs[2] or roofs[0] == roofs[2]:
			problems.append("CAR %d: cabin roofs need distinct footprints" % chassis)
		_check_accessories("CAR %d" % chassis, visible, [
			["tyres", Models.FIXED, Models.TYRE, 0.0, 88 if rich else 56],
			["hubs", Models.FIXED, Models.HUB, -19.0, 24 if rich else 16],
			["learner box", Models.DRESS_L, Models.L_BLUE, 0.0, 10],
			["learner letters", Models.DRESS_L, Color("#f4f4f0"), 0.0, 8],
			["wedding ribbons", Models.DRESS_WEDDING, Color("#f8f8f4"), 0.0, 8],
			["wedding bows", Models.DRESS_WEDDING, Color("#f0eee8"), 0.0, 4],
			["bouquet", Models.DRESS_WEDDING, Color.WHITE, 0.0, 10],
			["flowers", Models.DRESS_WEDDING, Color("#f29bb8"), 0.0, 4],
			["cabin A rails", Models.FIXED, Models.TRIM, -22.0, 4 if chassis >= 2 else 0],
			["cabin A mirrors", Models.FIXED, Color("#30343b"), -22.0, 6 if rich else 0],
			["cabin C tonneau", Models.FIXED, Color("#51545a"), -28.0, 2 if chassis == 2 else 0],
			["plate strips", Models.FIXED, Models.L_BLUE, 0.0, 4 if rich else 0],
			["DRLs", Models.HEAD_LAMP, Color("#e0edff"), 0.0, 4 if rich else 0],
			["secondary tails", Models.TAIL_LAMP, Color("#e34c42"), 0.0, 4 if rich else 0],
		])
		_check_car_contact(s, chassis, rich)


## Signed clearance from a fitting to its body, on a ray coming in from outside.
func _surface_gap(s: Models.Shape, point: Vector3, out: Vector3, surface: PackedInt32Array) -> float:
	var origin := point + out * 0.25
	var gap := INF
	for j in surface:
		var hit: Variant = Geometry3D.ray_intersects_triangle(origin, -out, s.pos[j], s.pos[j + 1], s.pos[j + 2])
		if hit != null:
			gap = minf(gap, origin.distance_to(hit) - 0.25)
	return gap


func _check_car_contact(s: Models.Shape, chassis: int, rich: bool) -> void:
	var detail := "CAR %d %s" % [chassis, "rich" if rich else "lean"]
	var shell := PackedInt32Array()
	var tread := PackedInt32Array()
	for j in range(0, s.pos.size(), 3):
		if s.uv[j].y == -16.0 or s.uv[j].y == -18.0 or s.col[j] == Models.WELL:
			shell.append(j)
		if s.col[j] == Models.TYRE and absf(s.nrm[j].x) < 0.01:
			tread.append(j)
	for j in range(0, s.pos.size(), 3):
		var ribbon := s.uv[j].x == Models.DRESS_WEDDING and s.col[j] == Color("#f8f8f4")
		if not ribbon and not (s.uv[j].x == Models.FIXED and s.col[j] in [Models.PLATE, Models.L_BLUE]):
			continue
		var centre := (s.pos[j] + s.pos[j + 1] + s.pos[j + 2]) / 3.0
		for k in range(j, j + 3):
			var point := centre.lerp(s.pos[k], 0.90)
			var gap := _surface_gap(s, point, Vector3.UP if ribbon else s.nrm[j], shell)
			if gap < 0.003 or gap > 0.024:
				problems.append("%s: %s clearance %.3f m at %s" % [detail, "ribbon" if ribbon else "plate", gap, point])
				break
	if rich:
		return
	var spec := Models.spec(Models.TRAFFIC[0][chassis]["name"])
	var r: float = spec["r"]
	var wc := r * cos(PI / 6.0)
	for side: float in [-1.0, 1.0]:
		var view := Vector3(side * 0.04, 0.55, 1.0).normalized()
		for axle: float in [spec["axle_f"], spec["axle_r"]]:
			var x: float = side * (spec["W"] + 0.014)
			# Sample the low rear tread and the raised crown from above and behind the wheel.
			for point: Vector3 in [Vector3(x, wc * 1.12, axle + r * 0.94), Vector3(x, wc * 2.0, axle)]:
				if absf(_surface_gap(s, point, view, tread)) > 0.001 or _surface_gap(s, point, view, shell) <= 0.0:
					problems.append("%s: open or obscured tread at %s" % [detail, point])


func _check_taxi_parts(shapes: Array) -> void:
	var base: Models.Shape = shapes[0]
	for i in shapes.size():
		var s: Models.Shape = shapes[i]
		if s.col != base.col or s.uv != base.uv:
			problems.append("TAXI %d: morph streams disagree" % i)
		var visible := {}
		for j in range(0, s.pos.size(), 3):
			var cross := (s.pos[j + 1] - s.pos[j]).cross(s.pos[j + 2] - s.pos[j])
			if cross.length_squared() > 1e-12:
				var finish := [s.uv[j], s.col[j]]
				visible[finish] = visible.get(finish, 0) + 1
		_check_accessories("TAXI %d" % i, visible, [
			["city sign", Models.LIT_SIGN, Color("#f3c72b"), 0.0, 10 if i == Models.TAXI_CITY else 0],
			["checker band", Models.FIXED, Color("#f3c72b"), 0.0, 4 if i == Models.TAXI_CITY else 0],
			["phone screens", Models.LIT_SIGN, Color("#e8f4ff"), 0.0, 4 if i == Models.TAXI_APP else 0],
			["nose grille", Models.FIXED, Models.GRILLE, 0.0, [12, 0, 2, 2][i]],
			["wing top band", Models.FIXED, Color("#bfc3c7"), 0.0, 2 if i == Models.TAXI_SUPERCAR else 0],
			["wedge exhaust rims", Models.FIXED, Color("#7d8086"), 0.0, 8 if i == Models.TAXI_SUPERCAR else 0],
			["wagon exhaust rims", Models.FIXED, Color("#c9ccd1"), 0.0, 4 if i == Models.TAXI_PASAT else 0],
			["wagon stacked lamps", Models.TAIL_LAMP, Color("#e35342"), 0.0, 8 if i == Models.TAXI_PASAT else 0],
		])
		if i in [Models.TAXI_SUPERCAR, Models.TAXI_PASAT]:
			_check_wild_bumpers(s, i)


func _check_wild_bumpers(s: Models.Shape, shape: int) -> void:
	var shell := PackedInt32Array()
	for j in range(0, s.pos.size(), 3):
		if s.uv[j].x == Models.PAINT or s.col[j] == Models.TRIM:
			shell.append(j)
	var exposed := 0
	for j in range(0, s.pos.size(), 3):
		var centre := (s.pos[j] + s.pos[j + 1] + s.pos[j + 2]) / 3.0
		var out := s.nrm[j]
		if shape == Models.TAXI_PASAT and s.col[j] == Color("#141518") and centre.y < 0.5 and out.z > 0.5:
			var gap := _surface_gap(s, centre, out, shell)
			if gap >= 0.003 and gap <= 0.02:
				exposed += 1
		elif shape == Models.TAXI_SUPERCAR and s.col[j] == Color("#1c1d20") and centre.y < 0.25 and out.y > 0.5:
			if absf(centre.z) > 2.2 and _surface_gap(s, centre, out, shell) > 0.002:
				exposed += 1
	var wanted := 6 if shape == Models.TAXI_SUPERCAR else 4
	if exposed != wanted:
		problems.append("TAXI %d: %d of %d splitter, diffuser or bumper panel triangles are exposed" % [shape, exposed, wanted])


## Courier liveries: the shares fill 100, the blue channel carries the id and gives the colour
## back, red and green stay the body's own, and every courier's name fits its plate.
func _check_liveries() -> void:
	var share := 0
	for id in FleetLooks.LIVERIES.size():
		var row: Dictionary = FleetLooks.LIVERIES[id]
		share += int(row["share"])
		if FleetLooks.livery(share - 1) != id:
			problems.append("livery %d does not fill its share" % id)
		if id == 0:
			continue
		var body: Color = row["body"]
		var packed := FleetLooks.pack_livery(id)
		if floori(packed.b * 0.5) != id or not is_equal_approx(packed.b - 2.0 * id, body.b) or packed.r != body.r or packed.g != body.g:
			problems.append("livery %d does not survive the blue channel" % id)
		var name := FleetLooks.courier_name(id)
		if name.is_empty() or PixelFont.width(name) > FleetLooks.NAME_COLS:
			problems.append("courier %s has no name that fits a van's plate" % row["id"])
	if share != 100:
		problems.append("courier shares add up to %d, not 100" % share)


func _check_look_tables() -> void:
	for c: Color in FleetLooks.SWATCHES:
		if c.s > 0.5 and (c.h < 0.11 or c.h > 0.95 or (c.h > 0.55 and c.h < 0.7)):
			problems.append("ordinary fleet uses reserved paint " + c.to_html(false))
	for kind in Models.TRAFFIC.size():
		var rows: Array = Models.TRAFFIC[kind]
		var boundary := 0.0
		var last := 0
		for i in rows.size():
			var share: float = rows[i]["share"]
			if share > 0.0:
				if FleetLooks.body_shape(rows, boundary) != i or FleetLooks.body_shape(rows, boundary + share * 0.5) != i:
					problems.append("family %d shape %d: wrong choice at boundary %.2f" % [kind, i, boundary])
				boundary += share
				last = i
		if FleetLooks.body_shape(rows, 1.0) != last:
			problems.append("family %d: inclusive endpoint chose a reserved shape" % kind)
	for van in [false, true]:
		var rows := FleetLooks.VAN_ROWS if van else FleetLooks.CAR_ROWS
		for shape in rows.size():
			var weight := 0
			for row: Array in rows[shape]:
				weight += row[0]
			var counts := {}
			for roll in FleetLooks.TABLE_SIZE:
				var code := FleetLooks.sample(shape, roll, van)
				var cabin := code >> 7
				var swatch := code & 31
				var finish := (code >> 5) & 3
				var light: bool = FleetLooks.SWATCHES[swatch].get_luminance() >= 0.48
				if cabin >= rows[shape].size() or (van and finish != 0) or (finish >= 2 and finish != (2 if light else 3)):
					problems.append("bad look table entry %d for shape %d" % [code, shape])
					return
				counts[code] = counts.get(code, 0) + 1
			for cabin in rows[shape].size():
				var row: Array = rows[shape][cabin]
				var expected := float(FleetLooks.TABLE_SIZE * row[0]) / weight
				var cabin_total := 0
				var cabin_contrast := 0
				var cabin_chrome := 0
				for swatch in FleetLooks.SWATCHES.size():
					var total := 0
					var contrast := 0
					var chrome := 0
					for finish in 4:
						var count: int = counts.get(swatch | (finish << 5) | (cabin << 7), 0)
						total += count
						chrome += count if finish == 1 else 0
						contrast += count if finish >= 2 else 0
					cabin_total += total
					cabin_contrast += contrast
					cabin_chrome += chrome
					if absf(total - expected * row[1][swatch / 4] / 400.0) > 1.1:
						problems.append("look distribution: shape %d cabin %d swatch %d" % [shape, cabin, swatch])
				if (absf(cabin_total - expected) > 1.01
						or absf(cabin_contrast - cabin_total * row[2] / 100.0) > 0.51
						or (not van and absf(cabin_chrome - (cabin_total - cabin_contrast) * 0.35) > 0.51)):
					problems.append("finish distribution: shape %d cabin %d" % [shape, cabin])


func _paint_round_trip(rgb: Vector3, paint: Color, cabin: int, finish: int, tolerance: float) -> bool:
	var bank := floori(rgb.x * 0.5)
	var treatment := floori(rgb.y * 0.5)
	var unpacked := rgb - Vector3(2 * bank, 2 * treatment, 0)
	var error := (unpacked - Vector3(paint.r, paint.g, paint.b)).abs()
	return bank == cabin and treatment == finish and error[error.max_axis_index()] <= tolerance


func _check_custom_packing() -> void:
	var half := PackedByteArray()
	half.resize(2)
	var raw := PackedFloat32Array()
	var fixtures: Array[Color] = []
	for cabin in 4:
		for finish in 4:
			for byte in 256:
				var paint := Color8(byte, 255 - byte, (byte * 17) % 256)
				for mode in [0, 4, 8, 12, 16]:
					paint.a = float(mode + byte % 4)
					var packed := FleetLooks.pack(paint, cabin, finish)
					var mobile := PackedFloat32Array([packed.r, packed.g, packed.b, packed.a])
					var wide := Vector3(mobile[0], mobile[1], mobile[2])
					if not _paint_round_trip(wide, paint, cabin, finish, 0.000001) or mobile[3] != paint.a:
						problems.append("Mobile look or alpha round trip failed")
						return
					for axis in 3:
						half.encode_half(0, mobile[axis])
						wide[axis] = half.decode_half(0)
					half.encode_half(0, mobile[3])
					var alpha := roundi(half.decode_half(0))
					# Godot's encoder truncates to binary16. Its largest step here is 1/256.
					if (not _paint_round_trip(wide, paint, cabin, finish, 1.0 / 256.0)
							or alpha != int(paint.a) or alpha % 4 != byte % 4):
						problems.append("binary16 look or beam alpha round trip failed")
						return
					if byte == 137:
						raw.resize(raw.size() + 12)
						raw.append_array(mobile)
						fixtures.append(packed)
	if not _paint_round_trip(Vector3.ONE, Color.WHITE, 0, 0, 0.0):
		problems.append("unencoded white paint changed")
	var compat := Models.InstanceBuffers.widen
	Models.InstanceBuffers.widen = true
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	Models.InstanceBuffers.prepare(mm)
	mm.instance_count = fixtures.size()
	Models.InstanceBuffers.send(mm.get_rid(), raw)
	for i in fixtures.size():
		var p := fixtures[i]
		var wide := Models.InstanceBuffers._wide
		var expected := PackedFloat32Array([1, 1, 1, 1, p.r, p.g, p.b, p.a])
		if not mm.use_colors or wide.slice(i * 20 + 12, i * 20 + 20) != expected:
			problems.append("Compatibility whitening changed the packed custom floats")
			break
	Models.InstanceBuffers.widen = compat


## The rolls land on the lane graph, so a road added to or taken from it changes this one on purpose; the
## paint digest below must stay, unless a street crosses the 50 m of `_spawn_digests` and moves every later
## roll (say so here). 2026-12-24: the street under the Institute's bridge (open_passages.py). Same day:
## the lane graph bent through the lane changes (lane_lines.py), 2171 -> 2172 streets over 50 m, so both.
const PARENT_SPAWN_DIGEST := "50fc56802a1c77b3973a04838e2eb3d8e7ca663bab46d5f905e3e1a5e7bbec8b"
const PARENT_PAINT_DIGEST := "026f83935bb95cdf64bdceac6ffad898c16116c86c34d431de3eab11d3045fc3"


func _check_spawn_contract(data: Dictionary, map: Node3D, cam: Camera3D) -> void:
	var first := ""
	for repeat in 2:
		var graph := LaneGraph.new(data["graph"], map)
		var traffic := Traffic.new()
		root.add_child(traffic)
		traffic.set_process(false)
		traffic.set_physics_process(false)
		await traffic.setup(graph, map, cam, {})
		# The long-haul lorries take their own dice (check_lorries.gd): with none wanted, every other
		# spawn is what it was.
		traffic.lorries.most = 0
		var digests := _spawn_digests(traffic)
		if repeat == 0:
			_check_pooled_looks(traffic)
		if digests[0] != PARENT_SPAWN_DIGEST:
			problems.append("spawn digest differs from the parent " + digests[0])
		if digests[1] != PARENT_PAINT_DIGEST:
			problems.append("spawn paint digest differs from the parent " + digests[1])
		if repeat == 0:
			first = digests[1]
			_check_unseen_parked(traffic)
			_check_clear_lens(traffic, cam)
		elif digests[1] != first:
			problems.append("same-seed traffic looks diverged after pool reuse")
		traffic.free()
	print("traffic spawn digest %s; same-seed paint digest %s" % [PARENT_SPAWN_DIGEST, first])


## The same road slot must be rejected down the clear lens and accepted just off screen.
## A stalled car at that slot goes back to the pool only once it leaves the picture.
func _check_clear_lens(t: Traffic, cam: Camera3D) -> void:
	var before := cam.global_transform
	var was := Tiers.level
	Tiers.level = Tiers.HIGH
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	t.street_view = true
	var slot := t._slot_e.size() >> 1
	var e := t._slot_e[slot]
	var s := t._slot_s[slot]
	var q := t.graph.point_at(e, s)
	var at := Vector3(q.x, t.graph.height(e, s), q.y)
	cam.global_transform = Transform3D(Basis.IDENTITY, at + Vector3(0.0, 1.0, 150.0))
	t.player_pos = cam.global_position
	t._update_view()
	t._slot_e = PackedInt32Array([e])
	t._slot_s = PackedFloat32Array([s])
	t._slot_sum = PackedFloat32Array([1.0])
	var rolls := t._rng.state
	if t.on_screen(at, 1.8) or not t.birth_visible(at, 1.8) or t._try_spawn(false):
		problems.append("High street allowed a birth 150 m down the clear lens or raised the simulation sight")
	var off_screen := Vector3(35.0, 0.0, -175.0)
	cam.position += off_screen
	t.player_pos = cam.global_position
	t._update_view()
	t._rng.state = rolls
	if not t._try_spawn(false):
		problems.append("High street rejected the same nearby off-screen road slot")
	else:
		var d := t.drivers().back() as Traffic.Driver
		d.still = 46.0
		d.visible = false
		t.density = 0.0
		cam.position -= off_screen
		t._update_view()
		t._manage()
		if not d.active:
			problems.append("High street recycled a stalled car 150 m down the clear lens")
		else:
			cam.position += off_screen
			t._update_view()
			t._manage()
			if d.active:
				problems.append("High street held the stalled car after it left the lens")
	_check_long_spawn_band(t, cam)
	t.street_view = false
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.global_transform = before
	Tiers.level = was


## The clear Max lens reaches past the normal band on Marszałkowska. There must still be lane
## samples beyond it, with the same population target as the normal band.
func _check_long_spawn_band(t: Traffic, cam: Camera3D) -> void:
	Tiers.level = Tiers.EXPERIMENTAL
	t.density = 0.22
	t.player_pos = Vector3(-756.0, 0.0, 713.0)
	cam.global_transform = Transform3D(Basis.IDENTITY, t.player_pos + Vector3(0.0, 6.5, 11.5))
	t._update_view()
	var target := t._count_target()
	var far := false
	for k in range(t._local_slots, t._slot_e.size()):
		var e := t._slot_e[k]
		var s := t._slot_s[k]
		var p := t.graph.point_at(e, s)
		if (Vector3(p.x, t.graph.height(e, s), p.y) - cam.global_position).dot(-cam.global_basis.z) > 265.0:
			far = true
			break
	t.birth_front = 0.0
	if not far or t._count_target() != target:
		problems.append("Max street needs slots beyond the clear lens with the original density target")


## A lane held by an unseen parked car (ev_tow.gd `_hold_lane`) gives its driver back: each one kept made the
## pool smaller until the street had no cars.
func _check_unseen_parked(traffic: Traffic) -> void:
	var free := traffic._free.size()
	for i in 5:
		var d := traffic.add_parked_car(0, traffic.graph.e_len[0] * 0.5, Vector3.ZERO, 0.0, 0, 1, Color.GRAY)
		if d == null:
			problems.append("no parked car to hold a lane with")
			return
		d.ghost = true
		d.visible = false
		traffic.drop_parked(d)
	if traffic._free.size() != free:
		problems.append("five unseen parked cars took %d drivers out of the pool" % (free - traffic._free.size()))


func _spawn_digests(traffic: Traffic) -> PackedStringArray:
	var graph := traffic.graph
	traffic.player_pos = Vector3.INF
	traffic.loud_target = 1
	traffic.crazy_target = 1
	traffic.elka_share = 0.1
	for e in graph.e_len.size():
		if graph.e_class[e] <= 2 and graph.e_s1[e] - graph.e_s0[e] > 50.0:
			traffic._slot_e.append(e)
			traffic._slot_s.append((graph.e_s0[e] + graph.e_s1[e]) * 0.5)
			traffic._slot_sum.append(float(traffic._slot_e.size()))
	var rows := PackedStringArray()
	var looks := PackedStringArray()
	var seen := {}
	for attempt in 400:
		if not traffic._try_spawn(true):
			continue
		var d := traffic.drivers().back() as Traffic.Driver
		# The parent digest records the rolls before the independent town-manners profile.
		var pace := d.manner_base_speed if d.manner_profile else d.speed_factor
		var pull := d.manner_base_accel if d.manner_profile else d.accel_factor
		rows.append("%d,%d,%d,%d,%d,%d,%d,%.4f,%.4f,%.4f" % [
				attempt, d.kind, d.shape, d.edge, d.lane, d.dress, d.crazy, d.s, pace, pull])
		var packed := d.upload_paint
		looks.append(str(packed))
		var generated := d.kind == Traffic.Kind.CAR and d.dress == Traffic.DRESS_NONE
		var livery := floori(packed.b * 0.5)
		if generated:
			seen[Vector2i(d.shape, floori(packed.r * 0.5))] = true
		elif livery > 0:
			if (d.kind != Traffic.Kind.VAN or d.shape >= Models.VAN_TOW or livery >= FleetLooks.LIVERIES.size()
					or d.paint != FleetLooks.LIVERIES[livery]["body"]):
				problems.append("only a panel or box van wears a courier livery, over its body colour")
		elif d.upload_paint != d.paint:
			problems.append("a non-CAR or dressed driver uploaded a generated cabin or finish")
		traffic._release(d)
	if seen.size() != 12:
		problems.append("spawn fixture missed a cabin")

	rows.append(str([traffic._rng.state, traffic._looks.state, traffic._loud_rng.state,
			traffic._crazy_rng.state, traffic._elka_rng.state, traffic._tow_rng.state]))
	return PackedStringArray(["\n".join(rows).sha256_text(), "\n".join(looks).sha256_text()])


func _check_pooled_looks(traffic: Traffic) -> void:
	for attempt in 128:
		if not traffic._try_spawn(true):
			continue
		var d := traffic.drivers().back() as Traffic.Driver
		var packed := d.upload_paint
		if d.kind != Traffic.Kind.CAR or packed == d.paint:
			traffic._release(d)
			continue
		var edge := d.edge
		var lane := d.lane
		var distance := d.s
		var pose := d.pos
		var yaw := d.yaw
		var shape := d.shape
		traffic._write()
		var at := d.slot * 16 + 12
		var expected := PackedFloat32Array([packed.r, packed.g, packed.b, float(shape)])
		if traffic._buf[d.kind].slice(at, at + 4) != expected:
			problems.append("live CAR upload lost its paint, cabin, finish or shape")
		traffic.teleport(d, edge, lane, distance)
		if d.upload_paint != packed:
			problems.append("teleport lost the generated look")
		traffic._release(d)
		if d.upload_paint != d.paint:
			problems.append("release retained a generated appearance")
		var wreck := traffic.add_parked_car(edge, distance, pose, yaw, lane, shape, Color.WHITE)
		if wreck != d or wreck.upload_paint != Color.WHITE:
			problems.append("scripted wreck inherited paint from its previous pool occupant")
		traffic.drop_parked(wreck)
		var wedding := traffic.add_car(edge, lane, distance, shape, Color.WHITE, Traffic.DRESS_WEDDING)
		traffic._write()
		at = wedding.slot * 16 + 12
		if traffic._buf[wedding.kind].slice(at, at + 4) != PackedFloat32Array([1, 1, 1, shape + 16]):
			problems.append("scripted wedding car did not upload its authored A/0 look and mode")
		return
	problems.append("pool fixture could not find a generated look")


func _check_lineup(rich: bool) -> void:
	var old_detail := Models.rich_road
	Models.rich_road = rich
	var harness := load("res://scripts/dev_harness.gd") as GDScript
	var entries: Array = harness._lineup_layout()
	var names := {}
	for i in entries.size():
		var entry: Array = entries[i]
		names[entry[5]] = true
		var footprint: Rect2 = entry[6]
		for j in range(i):
			if footprint.intersects(entries[j][6]):
				problems.append("lineup: %s overlaps %s" % [entry[5], entries[j][5]])
	for name in ["supercar", "pasatini", "tow truck", "tow truck loaded", "fire engine",
			"compact hatch", "city car", "small crossover", "pilot saloon", "liftback", "2000s saloon",
			"modern estate", "older wagon", "utility pickup", "compact SUV", "coupé crossover", "MPV",
			"meet bawarka", "meet porsze", "meet skajlajner", "meet show_a", "meet show_b", "quest porsze"]:
		if not names.has(name):
			problems.append("lineup: missing " + name)
	print("lineup %s: checked %d vehicle footprints" % ["rich" if rich else "lean", entries.size()])
	Models.rich_road = old_detail


func _check_family(label: String, mesh: ArrayMesh, tri_cap: int, vert_cap: int, kind := -1) -> void:
	if mesh.get_surface_count() != 1:
		problems.append(label + ": expected one body surface")
		return
	var arrays := mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var count := indices.size() if not indices.is_empty() else vertices.size()
	# The prior mesh budgets still apply to the body. Cap the additional lenses separately.
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var body_vertices := {}
	var lamp_triangles := 0
	for t in range(0, indices.size(), 3):
		var tag := uv[indices[t]]
		if tag.x == Models.MORPH + Models.TRAFFIC_SIGNAL or (tag.x in [Models.MORPH + Models.HEAD_LAMP,
				Models.MORPH + Models.TAIL_LAMP] and tag.y == Models.ROAD_LAMP_LIP):
			lamp_triangles += 1
		else:
			for k in range(t, t + 3):
				body_vertices[indices[k]] = true
	# The buses' family has the lorry's four lamps too.
	var lamp_budget := 60 if kind == Traffic.Kind.BUS else (52 if kind == Traffic.Kind.VAN else 40)
	if count <= 0 or count % 3 != 0 or count / 3 - lamp_triangles > tri_cap or body_vertices.size() > vert_cap:
		problems.append("%s: %d body triangles and %d body vertices exceed caps %d / %d" % [
				label, count / 3 - lamp_triangles, body_vertices.size(), tri_cap, vert_cap])
	if lamp_triangles != lamp_budget or vertices.size() - body_vertices.size() > lamp_budget * 3:
		problems.append("%s: extra lamps use %d triangles and %d vertices (budget %d / %d)" % [
				label, lamp_triangles, vertices.size() - body_vertices.size(), lamp_budget, lamp_budget * 3])
	print("%s body budget: %d triangles, %d unique vertices" % [label, count / 3, vertices.size()])
	for shape in 4:
		var pos := vertices
		var nrm := normals
		if shape > 0:
			var packed = arrays[Mesh.ARRAY_CUSTOM0 + shape - 1]
			if not packed is PackedFloat32Array or packed.size() != 4 * vertices.size():
				problems.append("%s: missing RGBA float morph channel for shape %d" % [label, shape])
				return
			pos = PackedVector3Array()
			nrm = PackedVector3Array()
			for i in vertices.size():
				pos.append(Vector3(packed[4 * i], packed[4 * i + 1], packed[4 * i + 2]))
				nrm.append(_unpack_normal(packed[4 * i + 3]))
		_check_shape(label, shape, pos, nrm, indices, kind)


func _unpack_normal(packed: float) -> Vector3:
	var hi := floorf(packed / 4096.0)
	var e := Vector2(hi, packed - hi * 4096.0) / 4095.0 * 2.0 - Vector2.ONE
	var normal := Vector3(e.x, e.y, 1.0 - absf(e.x) - absf(e.y))
	if normal.z < 0.0:
		normal.x = (1.0 - absf(e.y)) * (1.0 if e.x >= 0.0 else -1.0)
		normal.y = (1.0 - absf(e.x)) * (1.0 if e.y >= 0.0 else -1.0)
	return normal.normalized()


func _check_shape(label: String, shape: int, pos: PackedVector3Array, nrm: PackedVector3Array,
		idx: PackedInt32Array, kind: int) -> void:
	var bounds := AABB(pos[0], Vector3.ZERO)
	for i in pos.size():
		if not pos[i].is_finite() or not nrm[i].is_finite():
			problems.append("%s %d: nonfinite vertex or normal" % [label, shape])
			return
		bounds = bounds.expand(pos[i])
	var min_height := 1.10 if label.begins_with("TAXI") and shape == Models.TAXI_SUPERCAR else 1.2
	var minimum := Vector3(1.5, min_height, 3.8)
	var maximum := Vector3(2.4, 3.0, 5.5)
	if kind in [Traffic.Kind.VAN, Traffic.Kind.BUS]:
		var looks: Array = Models.TRAFFIC[kind]
		var size: Vector3 = looks[shape % looks.size()]["size"]
		minimum = size - Vector3(0.10, 0.30, 0.05)
		# Mirrors and the laweta's ramp extend beyond the chassis. Bus trim has shorter overhangs.
		maximum = size + (Vector3(0.30, 0.15, 0.68) if kind == Traffic.Kind.VAN else Vector3(0.10, 0.10, 0.30))
		if kind == Traffic.Kind.BUS and shape % 4 == Models.BUS_LORRY:
			maximum = size + Vector3(0.50, 0.10, 0.30)  # its mirrors stand well out
	if absf(bounds.position.y) > 0.002 \
			or bounds.size.x < minimum.x or bounds.size.y < minimum.y or bounds.size.z < minimum.z \
			or bounds.size.x > maximum.x or bounds.size.y > maximum.y or bounds.size.z > maximum.z:
		problems.append("%s %d: bad body bounds %s" % [label, shape, bounds])
	var count := idx.size() if not idx.is_empty() else pos.size()
	for i in range(0, count, 3):
		var a := idx[i] if not idx.is_empty() else i
		var b := idx[i + 1] if not idx.is_empty() else i + 1
		var c := idx[i + 2] if not idx.is_empty() else i + 2
		var cross := (pos[b] - pos[a]).cross(pos[c] - pos[a])
		if cross.length_squared() <= 1e-12:
			continue
		if not nrm[a].is_finite() or cross.normalized().dot(nrm[a]) > -0.01:
			problems.append("%s %d: winding disagrees with its normal at triangle %d" % [label, shape, i / 3])
			return


## Fixed city views with default traffic, the top governor share and the committed lane graph.
## Sample once per simulated second, including submitted holes up to each family's last slot.
func _sample_submissions(data: Dictionary, map: Node3D, cam: Camera3D) -> void:
	var old_size := cam.size
	var old_detail := Models.rich_road
	var default_traffic := float(Settings.TRAFFIC[Settings.new().traffic])
	cam.size = 40.0
	for level in [Tiers.LOW, Tiers.MEDIUM, Tiers.HIGH, Tiers.ULTRA]:
		Models.rich_road = level >= Tiers.HIGH
		for spot: Vector2 in [First10.START, Vector2(-1392.0, 652.0), AT]:
			var graph := LaneGraph.new(data["graph"], map)
			var traffic := Traffic.new()
			root.add_child(traffic)
			traffic.set_process(false)
			traffic.set_physics_process(false)
			await traffic.setup(graph, map, cam, {})
			var focus := Vector3(spot.x, 0.0, spot.y)
			cam.global_transform = Transform3D(Basis.IDENTITY, focus + Vector3(0.0, 20.0, 34.64)).looking_at(focus, Vector3.UP)
			traffic.player_pos = focus
			traffic.density = default_traffic * float(Tiers.value(level, "traffic"))
			traffic.police_target = 1
			var live := []
			var cabins := PackedFloat32Array()
			cabins.resize(12)
			var slots := PackedFloat32Array()
			slots.resize(Traffic.POOL.size())
			for k in Traffic.POOL.size():
				live.append(Vector4.ZERO)
			for frame in SECONDS * 60:
				traffic._process(1.0 / 60.0)
				if frame % 60 != 59:
					continue
				for d in traffic.drivers():
					if d.kind < Traffic.POOL.size() and not d.ghost:
						live[d.kind][d.shape] += 1.0 / SECONDS
						if d.kind == Traffic.Kind.CAR:
							cabins[d.shape * 3 + floori(d.upload_paint.r * 0.5)] += 1.0 / SECONDS
				for k in slots.size():
					slots[k] += float(traffic._mm[k].visible_instance_count) / SECONDS
			var tris := 0.0
			var verts := 0.0
			for k in slots.size():
				var mesh: ArrayMesh = traffic._mm[k].mesh
				var indexed := mesh.surface_get_array_index_len(0)
				var unique := mesh.surface_get_array_len(0)
				tris += slots[k] * float(indexed if indexed > 0 else unique) / 3.0
				verts += slots[k] * unique
			print("traffic sample %s at %s: mean live by shape %s, CAR cabins %s, submitted by family %s, %d triangles / %d vertices" % [
					Tiers.NAMES[level], spot, live, cabins, slots, roundi(tris), roundi(verts)])
			traffic.free()
			await process_frame
	cam.size = old_size
	Models.rich_road = old_detail


func _check_road_rules(data: Dictionary, original: LaneGraph, map: Node3D) -> void:
	_check_road_rule_fixture()
	var rules := _bench_road_rule_setup(data, map)
	var eager := LaneGraph.new(data["graph"], map)
	var start := Time.get_ticks_usec()
	eager._build_road_rules_eager(data["graph"]["edges"], data)
	var eager_ms := (Time.get_ticks_usec() - start) / 1000.0
	if not rules.move_exclusions.is_empty() or not rules.merge_links.is_empty() or rules._move_first.count(-1) != rules.e_a.size():
		problems.append("road rules: setup populated the lazy cache")
	_bench_cold_road_rules(rules, data, map)
	if not _same_road_rules(rules, eager):
		problems.append("road rules differ between lazy and eager construction")
	else:
		print("road rules: lazy and eager agree on all %d edges" % rules.e_a.size())
	if rules.e_lane0 != original.e_lane0 or rules.lane_count != original.lane_count \
			or rules.e_lanes != original.e_lanes or rules.e_a != original.e_a or rules.e_b != original.e_b \
			or rules.node_in != original.node_in or rules.node_out != original.node_out or rules.grid != original.grid \
			or rules.e_reverse != original.e_reverse or rules.pts != original.pts or rules.nrm != original.nrm \
			or rules.e_len != original.e_len or rules.cum != original.cum \
			or rules.e_s0 != original.e_s0 or rules.e_s1 != original.e_s1 \
			or rules.e_off0 != original.e_off0 or rules.e_lw != original.e_lw:
		problems.append("road rules changed lane IDs, adjacency or distances")
	var index_path := "res://map/index.json"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--road-rules-index="):
			index_path = arg.trim_prefix("--road-rules-index=")
	if FileAccess.file_exists(index_path):
		var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(index_path))
		if index.has("road_rule_marks"):
			var runtime := LaneGraph.new(index["graph"], map, index)
			_warm_road_rules(runtime)
			IndexPack.pack(index)
			var packed := LaneGraph.new(index["graph"], map, index)
			_warm_road_rules(packed)
			if not _same_road_rules(rules, runtime) or not _same_road_rules(runtime, packed):
				problems.append("road rules differ between centrum, the sector index and the packed sector index")
			else:
				print("road rules: centrum, runtime sector index and packed sector index agree")
		else:
			print("road rules: legacy sector index has no global paint; run bake_sectors.py for parity")
	if ResourceLoader.exists("res://map/index.res"):
		var prebuilt := (load("res://map/index.res") as PackedScene).instantiate()
		var index: Dictionary = prebuilt.index_data
		if index.has("road_rule_marks"):
			var saved := LaneGraph.new(index["graph"], map, index)
			_warm_road_rules(saved)
			if not _same_road_rules(rules, saved):
				problems.append("road rules differ between centrum and the saved prebuilt index")
		prebuilt.free()
	var aleje := 0
	var aleje_lanes := 0
	var buses := 0
	var probes := PackedInt32Array()
	var counts := PackedInt32Array()
	counts.resize(LaneGraph.Restriction.size())
	for kind in rules._move_type:
		counts[kind] += 1
	for kind in range(1, counts.size()):
		if counts[kind] == 0:
			problems.append("road rules: centrum has no exclusions of type %d" % kind)
	for e in rules.e_a.size():
		if rules.bus_mask[e] != 0:
			buses += 1
		if rules.e_name[e] == "Aleje Jerozolimskie" and rules.e_cf[e] == 0:
			aleje_lanes += rules.e_lanes[e]
			for lane in rules.e_lanes[e]:
				if not rules.lane_available_for(e, lane, LaneGraph.VehicleClass.ORDINARY):
					aleje += 1
					if not rules.lane_available_for(e, lane, LaneGraph.VehicleClass.BUS):
						problems.append("road rules: an Aleje bus lane rejected a bus")
				elif (rules.bus_mask[e] & (1 << lane)) != 0:
					problems.append("road rules: an Aleje bus lane admitted an ordinary car")
		if rules.e_lanes[e] >= 2 and rules.e_s1[e] - rules.e_s0[e] >= 30.0 and rules.e_cf[e] == 0:
			probes.append(e)
		for i in range(rules._move_first[e], rules._move_first[e] + rules._move_count[e]):
			var first := rules.move_exclusions[2 * i]
			var last := rules.move_exclusions[2 * i + 1]
			if first < 0.0 or first > last or last > rules.e_len[e] \
					or (i > rules._move_first[e] and first < rules.move_exclusions[2 * (i - 1)]):
				problems.append("road rules: invalid or unsorted exclusion on edge %d" % e)
				break
	if aleje_lanes == 0 or (buses > 0 and aleje == 0):
		problems.append("road rules: expected an ordinary-car exclusion from a bus mask on Aleje")
	if not rules.opp_pass.is_empty():
		problems.append("road rules: an opposing corridor was enabled without survey evidence")
	for e in [2892, 461, 4472, 4473]:
		var name := "Wilcza" if e == 461 else "Hoża"
		if e >= rules.e_name.size() or rules.e_name[e] != name \
				or rules.opposing_interval(e, rules.e_len[e] * 0.5) != LaneGraph.NO_OPPOSING_INTERVAL:
			problems.append("road rules: missing or enabled opposing-pass fixture %s %d" % [name, e])
		elif e in [4472, 4473] and (rules.e_reverse[e] != (4473 if e == 4472 else 4472) \
				or rules.e_lw[e] >= LaneGraph.OPPOSING_MIN_WIDTH or rules._opposing_width_ok(e)):
			problems.append("road rules: Hoża %d passed the opposing width test" % e)
	var merge_bytes := 0
	var merge_lanes := 0
	for key: Vector2i in rules.merge_links:
		var landings: PackedInt32Array = rules.merge_links[key]
		merge_bytes += 8 + landings.size() * 4
		for lane in landings.size():
			if landings[lane] >= 0:
				merge_lanes += 1
				if landings[lane] != original.next_lane(key.x, lane, key.y):
					problems.append("road rules: merge disagrees with the existing lane link %s" % key)
	var cell_bytes := 0
	for key: Vector3i in rules._road_index.cells:
		cell_bytes += 12 + rules._road_index.cells[key].size() * 4
	print("road rules: eager setup +%.3f ms; source %d features/%d cells/%d B of keys and IDs" % [
		eager_ms, rules._road_index.geometry.size(), rules._road_index.cells.size(), cell_bytes])
	print("road rules: bus %d B/%d edges/%d Aleje lanes; move %d B/%d (%s); merge %d B/%d links/%d lanes; opposing %d" % [
		rules.bus_mask.size() * 4, buses, aleje,
		rules.move_exclusions.size() * 4 + (rules._move_first.size() + rules._move_count.size()) * 4
				+ rules._move_type.size() + rules._move_boundary.size(),
		rules._move_type.size(), counts, merge_bytes, rules.merge_links.size(), merge_lanes, rules.opp_pass.size()])
	_bench_road_rules(rules, probes)


## Pair full constructors so the measurement includes launching and joining the source index job.
func _bench_road_rule_setup(data: Dictionary, map: Node3D) -> LaneGraph:
	var baseline := PackedInt32Array()
	var indexed := PackedInt32Array()
	var added := PackedInt32Array()
	var sample: LaneGraph
	for pair in 9:
		var base_usec := 0
		var indexed_usec := 0
		for pass_index in 2:
			if pass_index == pair % 2:
				var start := Time.get_ticks_usec()
				var graph := LaneGraph.new(data["graph"], map)
				base_usec = Time.get_ticks_usec() - start
			else:
				sample = null
				var start := Time.get_ticks_usec()
				sample = LaneGraph.new(data["graph"], map, data)
				indexed_usec = Time.get_ticks_usec() - start
		baseline.append(base_usec)
		indexed.append(indexed_usec)
		added.append(indexed_usec - base_usec)
	var first := added[0]
	baseline.sort()
	indexed.sort()
	added.sort()
	print("road rules: baseline construction %.3f ms, lazy construction %.3f ms, paired lazy setup %+.3f ms (first pair %+.3f ms)" % [
		baseline[4] / 1000.0, indexed[4] / 1000.0, added[4] / 1000.0, first / 1000.0])
	return sample


func _same_road_rules(a: LaneGraph, b: LaneGraph) -> bool:
	if a.bus_mask != b.bus_mask or a._move_count != b._move_count or a.merge_links != b.merge_links or a.opp_pass != b.opp_pass:
		return false
	for e in a.e_a.size():
		var first_a := a._move_first[e]
		var first_b := b._move_first[e]
		if first_a < 0 or first_b < 0:
			return false
		for offset in a._move_count[e]:
			var i := first_a + offset
			var j := first_b + offset
			if a.move_exclusions[2 * i] != b.move_exclusions[2 * j] or a.move_exclusions[2 * i + 1] != b.move_exclusions[2 * j + 1] \
					or a._move_type[i] != b._move_type[j] or a._move_boundary[i] != b._move_boundary[j]:
				return false
	return true


func _warm_road_rules(graph: LaneGraph) -> void:
	for e in graph.e_a.size():
		graph.next_restriction(e, 0, 0.0)


## Exercise public first-touch queries in reverse edge order, then time the builder itself.
func _bench_cold_road_rules(graph: LaneGraph, data: Dictionary, map: Node3D) -> void:
	var times := PackedInt32Array()
	var total := 0
	for e in range(graph.e_a.size() - 1, -1, -1):
		var start := Time.get_ticks_usec()
		graph.next_restriction(e, 0, 0.0)
		var elapsed := Time.get_ticks_usec() - start
		times.append(elapsed)
		total += elapsed
	times.sort()
	var cold := LaneGraph.new(data["graph"], map, data)
	var worst_build := -1
	var worst_edge := -1
	for e in cold.e_a.size():
		var start := Time.get_ticks_usec()
		cold._build_edge_road_rules(e)
		var elapsed := Time.get_ticks_usec() - start
		if elapsed > worst_build:
			worst_build = elapsed
			worst_edge = e
	print("road rules: first query mean %.2f µs, p95 %d µs, max %d µs; worst single-edge build %d µs (edge %d)" % [
		float(total) / times.size(), times[ceili(times.size() * 0.95) - 1], times[-1], worst_build, worst_edge])


func _bench_road_rules(rules: LaneGraph, probes: PackedInt32Array) -> void:
	if probes.is_empty():
		problems.append("road rules: no edges for the lateral query benchmark")
		return
	var runs := PackedFloat32Array()
	var allowed := 0
	var total_ms := 0.0
	for batch in 21:
		var start := Time.get_ticks_usec()
		for i in 10000:
			var e := probes[i % probes.size()]
			var s := rules.e_s0[e] + 2.0 + i % 20
			allowed += int(rules.lateral_move_allowed(e, 0, 1, s, s + 5.0))
		if batch > 0:
			var elapsed_ms := (Time.get_ticks_usec() - start) / 1000.0
			runs.append(elapsed_ms)
			total_ms += elapsed_ms
	runs.sort()
	if allowed == 0 or allowed == 210000 or runs[18] > 150.0:
		problems.append("road rules: lateral benchmark must exercise both outcomes and stay under 150 ms per 10,000 calls")
	print("road rules: 10,000 lateral queries per batch, mean %.3f ms, p95 %.3f ms (%d allowed across all batches)" % [
		total_ms / runs.size(), runs[18], allowed])


func _check_road_rule_fixture() -> void:
	var base := {"k": "secondary", "n": 3, "lw": 3.0, "o": 0.0, "s0": 2.0, "s1": 98.0, "name": "Test", "v": 10.0}
	var graph := {"nodes": [0, 0, 100, 0, 200, 0, 0, 0, 100, 0, 200, 0], "scc": [1, 1, 1, 1, 1, 1], "ctrl": [],
		"edges": [
			base.merged({"a": 0, "b": 1, "p": [0, 0, 100, 0], "bm": 4}),
			base.merged({"a": 1, "b": 2, "p": [100, 0, 200, 0], "n": 2}, true),
			base.merged({"a": 3, "b": 4, "p": [0, 0, 100, 0], "dk": 7, "br": 1}),
			base.merged({"a": 4, "b": 5, "p": [100, 0, 200, 0], "dk": 8, "br": 1, "n": 2}, true),
		]}
	var city := {"graph": graph, "paths": [
		{"k": "zebra", "w": 2.0, "p": [40, -4, 40, 10]},
		{"k": "cyclecross", "w": 2.0, "p": [78, -4, 78, 10]}], "road_rule_marks": [
		{"k": "solid", "p": [25, 1.5, 70, 1.5]},
		{"k": "solid", "p": [184, 1.5, 198, 1.5]},
		{"k": "stop", "p": [55, -1, 55, 7], "dk": 7}]}
	var g := LaneGraph.new(graph, null, city)
	g.ctrl_groups.append(2)
	g.e_stops[1] = PackedFloat32Array([97.0, 0.0, 0.0])
	g.e_stops[2] = PackedFloat32Array([97.0, 0.0, 0.0])
	var cold_merge := g.merge_target(0, 2, 1)
	var offset := g._move_first[0]
	if cold_merge != 1 or offset < 0 or g._move_first.count(-1) != 3:
		problems.append("road rules: a merge query must build and cache only its source edge")
	if not g.lateral_move_allowed(2, 0, 1, 15.0, 20.0) or g._move_first[2] < 0 or g._move_first.count(-1) != 2:
		problems.append("road rules: a lateral query must build and cache only its source edge")
	if g.lane_available_for(0, 2, LaneGraph.VehicleClass.ORDINARY) \
			or not g.lane_available_for(0, 2, LaneGraph.VehicleClass.BUS) \
			or not g.lane_available_for(0, 2, LaneGraph.VehicleClass.POLICE) \
			or not g.lane_available_for(0, 2, LaneGraph.VehicleClass.EMERGENCY) \
			or not g.lane_available_for(2, 2, LaneGraph.VehicleClass.ORDINARY):
		problems.append("road rules: bus eligibility or absent-mask fallback")
	if g.lateral_move_allowed(0, 1, 2, 15.0, 20.0) \
			or not g.lateral_move_allowed(0, 1, 2, 15.0, 20.0, LaneGraph.VehicleClass.BUS) \
			or g.lateral_move_allowed(0, 2, 0, 15.0, 20.0) or g.lateral_move_allowed(-1, 0, 1, 15.0, 20.0) \
			or g.lateral_move_allowed(0, 0, 1, 0.0, 1.0) or g.lateral_move_allowed(0, 0, 1, 99.0, 100.0):
		problems.append("road rules: bus target, adjacency or connector exclusion")
	if g.lateral_move_allowed(0, 0, 1, 27.0, 29.0) \
			or not g.lateral_move_allowed(0, 2, 1, 27.0, 29.0) \
			or g.lateral_move_allowed(0, 2, 1, 32.0, 48.0) or g.lateral_move_allowed(0, 2, 1, 72.0, 72.0) \
			or not g.lateral_move_allowed(2, 0, 1, 32.0, 48.0) \
			or g.lateral_move_allowed(2, 0, 1, 50.0, 60.0) or not g.lateral_move_allowed(0, 2, 1, 50.0, 60.0):
		problems.append("road rules: solid boundary, swept crossing buffer or stacked paint")
	if g.next_restriction(0, 2, 31.0) != Vector2(3.0, LaneGraph.Restriction.ZEBRA) \
			or g.next_restriction(0, 2, 42.0) != Vector2(0.0, LaneGraph.Restriction.ZEBRA) \
			or g.next_restriction(2, 1, 50.0) != Vector2(4.5, LaneGraph.Restriction.STOP_LINE) \
			or g.next_restriction(0, 0, 101.0) != Vector2(INF, LaneGraph.Restriction.NONE):
		problems.append("road rules: next restriction type, distance or sentinel")
	if g.merge_target(0, 2, 1) != 1 or g.merge_target(0, 1, 1) != -1 or g.merge_target(2, 2, 3) != -1 \
			or g.merge_target(0, 2, 3) != -1 or g._move_first[0] != offset:
		problems.append("road rules: lane reduction landing or stacked-deck merge")
	var ordinary := LaneGraph.VehicleClass.ORDINARY
	if not g.lateral_move_allowed(2, 0, 1, 83.0, 86.0, ordinary, false, false, 4.0) \
			or g.lateral_move_allowed(2, 0, 1, 83.0, 86.0, ordinary, false, false, 12.0):
		problems.append("road rules: a signal approach without paint must grow with speed")
	if not g.lateral_move_allowed(1, 0, 1, 80.0, 83.0, ordinary, false, false, 15.0) \
			or g.lateral_move_allowed(1, 0, 1, 80.0, 85.0, ordinary, false, false, 4.0) \
			or g.lateral_move_allowed(1, 0, 1, 97.0, 99.0, ordinary, false, false, 4.0):
		problems.append("road rules: authored approach paint and connector trim must gate moving cars")


## Exercise the real writer and evaluate the shader's shape and mode expressions on its output.
func _check_lamp_contract(traffic: Traffic) -> void:
	var shader := FileAccess.get_file_as_string("res://shaders/actor.gdshader")
	var raw_decode := _shader_expression(shader.replace("INSTANCE_CUSTOM.a", "alpha"), "instance_bits", "alpha")
	var shape_decode := _shader_expression(shader, "shape")
	var mode_decode := _shader_expression(shader, "siren_mode")
	if raw_decode == null or shape_decode == null or mode_decode == null:
		return
	for mask: String in ["instance_bits & 32", "instance_bits & 256", "side == 1 ? 64 : 128"]:
		if not shader.contains(mask):
			problems.append("traffic lamp shader lost " + mask)
	var d := Traffic.Driver.new()
	d.slot = 0
	var dirs := [Traffic.Indicator.OFF, Traffic.Indicator.LEFT, Traffic.Indicator.RIGHT, Traffic.Indicator.HAZARDS]
	traffic._active.append(d)
	# Mode 5–7 are reserved. Use synthetic dress modes to exercise those low bits as well.
	for mode in 8:
		d.kind = Traffic.Kind.POLICE if mode in [1, 2] else Traffic.Kind.CAR
		d.lights = mode == 2
		d.dress = mode - 2 if mode >= 3 else Traffic.DRESS_NONE
		for shape in 4:
			d.shape = shape
			for flags in 16:
				d.brake_lamp = (flags & 1) != 0
				d.indicator = dirs[(flags >> 1) & 3]
				d.flash = (flags & 8) != 0
				traffic._write()
				var alpha := traffic._buf[d.kind][15]
				var packed: int = raw_decode.execute([alpha], null, false)
				if packed != alpha or packed != shape + 4 * mode + 32 * flags \
						or shape_decode.execute([packed], null, false) != shape \
						or mode_decode.execute([packed], null, false) != mode:
					problems.append("lamp round-trip failed at shape %d mode %d flags %d (alpha %d)" % [shape, mode, flags, packed])
				d.road_lights_off = true
				traffic._write()
				var lifted := traffic._buf[d.kind][15]
				if lifted != -1.0 - alpha or raw_decode.execute([lifted], null, false) != packed:
					problems.append("lifted body lost its packed alpha at shape %d mode %d flags %d" % [shape, mode, flags])
				d.road_lights_off = false
	# Exercise the other legacy mode-2 senders with the new flags overlaid.
	for kind: int in [Traffic.Kind.VAN, Traffic.Kind.BUS]:
		d.kind = kind
		d.hazard = kind == Traffic.Kind.VAN
		d.lights = kind == Traffic.Kind.BUS
		for shape in Models.TRAFFIC[kind].size():
			d.shape = shape
			var mode := 2 if d.hazard or shape == Models.BUS_FIRE else 0
			traffic._write()
			if int(traffic._buf[kind][15]) != shape + 4 * mode + 480:
				problems.append("legacy hazard or fire mode changed at kind %d shape %d" % [kind, shape])
	d.kind = Traffic.Kind.CAR
	d.shape = 0
	d.dress = Traffic.DRESS_NONE
	d.indicator = Traffic.Indicator.LEFT
	traffic._write(Traffic.INDICATOR_PERIOD * 0.55)
	if int(traffic._buf[d.kind][15]) != 352:
		problems.append("a new indicator did not start lit")
	traffic._write(Traffic.INDICATOR_PERIOD * 0.5)
	if int(traffic._buf[d.kind][15]) != 288:
		problems.append("indicator off beat changed the brake/flash flags")
	traffic._write()
	if int(traffic._buf[d.kind][15]) != 352:
		problems.append("the CPU indicator did not complete its 1.5 Hz beat")
	# Compatibility inserts white instance colour before RGB and the packed alpha.
	var widen := InstanceBuffers.widen
	InstanceBuffers.widen = true
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.instance_count = 1
	var buf := traffic._buf[d.kind].slice(0, 16)
	InstanceBuffers.send(mm.get_rid(), buf)
	var expected := buf.slice(0, 12)
	expected.append_array(PackedFloat32Array([1, 1, 1, 1]))
	expected.append_array(buf.slice(12, 16))
	if InstanceBuffers._wide != expected:
		problems.append("Compatibility moved a transform, paint channel or packed alpha")
	InstanceBuffers.widen = widen
	for child in traffic.find_children("*", "MultiMeshInstance3D", true, false):
		var batch := child as MultiMeshInstance3D
		if batch.multimesh in traffic._mm or batch.multimesh in traffic._near_cars.batches or batch.multimesh in traffic._near_fleet.batches.values():
			if batch.material_override != Models.material():
				problems.append("traffic family lost its shared actor material")
		elif batch.multimesh not in traffic._beam_mm and batch.multimesh not in traffic._lamps and batch.multimesh not in traffic._halos \
				and not (traffic.bikes != null and traffic.bikes.is_ancestor_of(batch)):  # the bike crash pool's two (hidden when empty)
			problems.append("unexpected traffic batch outside the vehicles, beams and junction signals")
		elif (batch.multimesh in traffic._lamps or batch.multimesh in traffic._halos) and maxf(batch.multimesh.custom_aabb.size.x, batch.multimesh.custom_aabb.size.z) > Traffic.LAMP_CELL + 5.0:
			problems.append("the junction signals' lamps are one batch past %.0f m: drawn wherever the view is (ADR-0053)" % Traffic.LAMP_CELL)
	if not traffic.find_children("*", "Light3D", true, false).is_empty():
		problems.append("traffic lamp rendering added a light node")
	traffic._active.erase(d)
	for k in traffic._buf.size():
		for i in 16:
			traffic._buf[k][i] = 0.0
	traffic._write()


## Hide slot zero, give its render row to slot one, release and reuse zero.
## Night fans precede body pitch. Going back above must clear the packed holes.
func _check_lens_rows(t: UploadTraffic, cam: Camera3D) -> void:
	var old := Tiers.level
	Tiers.level = Tiers.LOW
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.far = 140.0
	t._update_view()
	if t._compact:
		problems.append("lens rows: a borrowed camera packed the traffic")
	t.street_view = true
	t._update_view()
	var kind := Traffic.Kind.CAR
	var a := t.add_car(0, 0, t.graph.e_s0[0], 0, Color.RED)
	var b := t.add_car(0, 0, t.graph.e_s0[0], 1, Color.BLUE)
	a.pos = Vector3(0, 0, 80)
	a.indicator = Traffic.Indicator.LEFT
	b.pos = Vector3(3, 0, -12)
	b.visible = true
	b.brake_pitch = 0.1
	b.hazard_lamp_until = t.graph.clock + Manners.BUMP_HAZARDS
	t._brake_visuals.append(b)
	t._beam_mmi[kind].visible = true
	t.profile = true
	t.capture = true
	t._write(0.1)
	t.capture = false
	var fan: PackedFloat32Array = t.sent.get(t._beam_mm[kind], PackedFloat32Array())
	var body := _near_row(t._near_cars, b)
	var folded: PackedFloat32Array = t.sent.get(t._mm[kind], PackedFloat32Array())
	if fan.size() != 12 or body.size() != 16 or fan[5] != 1.0 or fan[6] != 0.0 or fan[7] != b.pos.y \
			or not Vector3(fan[3], fan[7], fan[11]).is_equal_approx(b.pos) \
			or not is_equal_approx(body[5], cos(b.brake_pitch)) or body[6] <= 0.0 or body[7] <= fan[7] \
			or folded != InstanceBuffers.HOLE.slice(0, 12):
		problems.append("lens rows: only the submitted body should pitch on the packed fan row")
	t.sent.clear()
	if a.row != -1 or b.row != 0 or b.slot == 0 or t._drawn[kind] != 1 or a._indicator_age <= 0.0:
		problems.append("lens rows: the hidden slot took a row or stopped blinking")
	if t._beam_mm[kind].visible_instance_count != 1 or body.is_empty() \
			or int(t._buf[kind][15]) & Traffic.INDICATOR_MASK != Traffic.INDICATOR_MASK:
		problems.append("lens rows: hazard, brake pitch or night beam missed the packed car")
	if t.costs.bytes != 2 * Traffic.POOL[kind] * (80 if InstanceBuffers.widen else 64):
		problems.append("lens rows: empty families should send nothing, occupied ones the full buffer")
	var hidden := Traffic.Driver.new()
	hidden.kind = Traffic.Kind.BIKE
	hidden.slot = 0
	hidden.pos = a.pos
	hidden.yaw = 0.2
	hidden.v = 12.0
	t._active.append(hidden)
	t._write(0.1)
	if hidden.row >= 0 or hidden.lean_yaw != hidden.yaw or hidden.lean == 0.0:
		problems.append("lens rows: a hidden bike stopped leaning")
	hidden.kind = Traffic.Kind.POLICE
	hidden.lights_drawn = true
	t._write()
	if hidden.lights_drawn:
		problems.append("lens rows: a hidden police car left a halo")
	t._active.pop_back()
	hidden.kind = Traffic.Kind.BUS
	hidden.lorry = true
	if not t._submit(hidden):
		problems.append("lens rows: the tractor alone hid an articulated trailer")
	var before := t._buf[kind].slice(0, 16)
	t._release(a)
	if before != t._buf[kind].slice(0, 16):
		problems.append("lens rows: release erased a neighbour")
	a = t.add_car(0, 0, t.graph.e_s0[0], 0, Color.RED)
	a.pos = Vector3(0, 0, 14)
	t._write()
	if a.slot != 0 or a.row != 1 or t._drawn[kind] != 2:
		problems.append("lens rows: a fan reaching the lens from behind was dropped on slot reuse")
	t._beam_mmi[kind].visible = false
	t._write()
	if a.row != -1 or t._drawn[kind] != 1:
		problems.append("lens rows: the day retained an offscreen fan")
	a.pos = Vector3(0, 0, -137)
	t._write()
	if a.row < 0:
		problems.append("lens rows: simulation sight clipped the far road")
	t._release(a)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	t._update_view()
	t._write()
	if b.row != b.slot or t._buf[kind][5] != 0.0 or t._buf[kind][b.slot * 16 + 7] <= 0.0:
		problems.append("lens rows: returning above left a ghost or lost the pitched car")
	t._release(b)
	t._write()
	if t._drawn[kind] or t._beam_mm[kind].visible_instance_count:
		problems.append("lens rows: empty family still draws")
	t.profile = false
	t.street_view = false
	Tiers.level = old


func _shader_expression(source: String, name: String, argument := "instance_bits") -> Expression:
	var assignment := RegEx.create_from_string("\\b%s = ([^;]+);" % name).search_all(source)
	var expr := Expression.new()
	if assignment.size() < 2 or expr.parse(assignment[1].get_string(1), [argument]) != OK:
		problems.append("could not read the actor shader's %s decoder" % name)
		return null
	return expr


## Watch real successful lane mutations in a short seeded drive, including one rejected request.
func _check_census(g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	var edge := -1
	var nearest := INF
	for e in g.e_len.size():
		if g.e_lanes[e] < 2 or g.e_class[e] != 0 or g.e_s1[e] - g.e_s0[e] < 50.0:
			continue
		var at := (g.e_s0[e] + g.e_s1[e]) * 0.5
		if not g.lateral_move_allowed(e, 0, 1, at - 3.0, at + 18.0):
			continue
		var distance := g.point_at(e, at).distance_squared_to(AT)
		if distance < nearest:
			nearest = distance
			edge = e
	if edge < 0:
		problems.append("traffic census: no multi-lane test road")
		return
	var old_view := cam.global_transform
	var old_clock := g.clock
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.spawning = false
	traffic._rng.seed = 17
	var at := (g.e_s0[edge] + g.e_s1[edge]) * 0.5
	var d := traffic.add_car(edge, 0, at, 0, Color.WHITE)
	var side := g.direction(edge, at).orthogonal()
	traffic.player_pos = d.pos + Vector3(side.x, 0.0, side.y) * 15.0
	traffic.player_on_road = true
	_edge_view(traffic, d.pos)
	d.visible = true
	# Pick a legal road independently of the fixture's wandering roll.
	for f in g.node_out[g.e_b[edge]]:
		if g.lane_allows(edge, 1, f):
			traffic._bind_next_lane(d, f)
			break
	var census := TrafficCensus.new(traffic)
	traffic.census_lane_change = census.lane_changed
	traffic.census_reservation = census.reservation_accepted
	var rows: Array[Dictionary] = []
	census.window_ready.connect(func(row: Dictionary) -> void: rows.append(row))
	census.horn(d.pos, Sfx.HornReason.NPC_STALL, false, false)
	census.horn(d.pos, Sfx.HornReason.NPC_STALL, true, false)
	census.horn(d.pos, Sfx.HornReason.BUMP, true, true)
	traffic._change_lane(d, 1000.0)
	traffic._lane_moves.step(traffic)
	if d.move_state != Manners.Move.FOLLOW:
		problems.append("traffic census: a request with impossible room was accepted")
	d.move_retry = 0.0
	traffic._change_lane(d, 12.0)
	var expected := 0
	var previous_lane := d.lane
	for i in 6 * 60:
		traffic._process(1.0 / 60.0)
		expected += int(d.edge == edge and d.lane != previous_lane)
		previous_lane = d.lane
		census.advance(1.0 / 60.0)
	if expected == 0:
		problems.append("traffic census: the free adjacent lane never received a commit")
	d.manner_profile = true
	traffic.player_on_road = true
	traffic.player_pos = d.pos
	_edge_view(traffic, d.pos)
	d.accel_now = -8.0
	census.brake(d, 12.0)
	census.brake(d, 11.0)
	d.accel_now = 0.0
	census.brake(d, 10.0)
	d.accel_now = -8.0
	census.brake(d, 9.0)
	census.advance(TrafficCensus.SAMPLE_SECONDS)
	census.finish()
	if rows.size() != 1 or rows[0]["samples"] <= 0 or rows[0]["speed_samples"] <= 0 or rows[0]["town_cars_seen"] <= 0:
		problems.append("traffic census: a short seeded window produced no car data")
	else:
		var row := rows[0]
		if row["lane_changes"] != expected:
			problems.append("traffic census: counted %d lane changes, observed %d commits" % [row["lane_changes"], expected])
		for gate in ["multiple_owners_of_one_gap", "stale_reservations", "route_rerolls_from_lane_change",
				"accepted_moves_crossing_protected_intervals"]:
			if row[gate] != 0:
				problems.append("traffic census: gate %s was %d" % [gate, row[gate]])
		if row["hard_brakes"] != 1 or row["brake_car_minutes"] <= 0.0 \
				or not is_equal_approx(row["hard_brakes_per_car_minute"], 1.0 / row["brake_car_minutes"]):
			problems.append("traffic census: the hard-brake episode or exposure was counted incorrectly")
		var horns: Dictionary = row["horns_by_reason"]
		if horns["npc_stall"] != {"requested": 2, "admitted": 1, "played": 0} \
				or horns["bump"] != {"requested": 1, "admitted": 1, "played": 1}:
			problems.append("traffic census: the horn counts mixed decisions, playback or causes")
		for value: Variant in row.values() + row["speed_ratio"].values():
			if (value is float or value is int) and (not is_finite(float(value)) or value < 0):
				problems.append("traffic census: negative or non-finite metric")
		var speed: Dictionary = row["speed_ratio"]
		if speed["p10"] == null or speed["p50"] == null or speed["p90"] == null \
				or speed["p10"] > speed["p50"] or speed["p50"] > speed["p90"]:
			problems.append("traffic census: missing or unordered speed percentiles")
	traffic.queue_free()
	await process_frame
	cam.global_transform = old_view
	g.clock = old_clock


## A clear start (F 2026-12-14, Traffic BEHIND_*): a new game's first fill around a standing
## player's car, then CLEAR_SECONDS s with the car still. No traffic car may wait in the lane
## behind it with an open, legal bypass longer than CLEAR_WAIT s at the guided start (First10.START,
## put on its kerb lane as main.gd _put_at_kerb does) or CLEAR_WAIT_ANY s at other main-road spots (a queue at
## the lights in the next lane may hold it a while, never for good), and none may be waiting there
## in the first CLEAR_FIRST s (the fill put it there). Before the fix the guided start held one
## 11-14 s: the start stood between two lanes and nobody could go round.
const CLEAR_SECONDS := 20
const CLEAR_WAIT := 3.5
const CLEAR_WAIT_ANY := 10.0
const CLEAR_FIRST := 6.0
const CLEAR_SPOTS := 6
const CLEAR_LANE := 2.5
const CLEAR_BEHIND := 30.0


func _check_clear_start(g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	# [spot, heading]: the guided start as main.gd puts it down, then road centrelines (between the
	# lanes on purpose: main.gd _put_at_kerb moves any start onto the kerb lane first).
	var h := deg_to_rad(First10.START_HEADING)
	var spots: Array = [[First10.START, Vector2(sin(h), -cos(h))]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026121
	var mains: Array[int] = []
	for e in g.e_len.size():
		var mid := g.point_at(e, (g.e_s0[e] + g.e_s1[e]) * 0.5)
		if g.e_class[e] == 0 and g.e_lanes[e] >= 2 and g.e_len[e] > 80.0 and not g.e_access[e] \
				and absf(mid.x + 1000.0) < 1500.0 and absf(mid.y) < 1500.0:
			mains.append(e)
	while spots.size() <= CLEAR_SPOTS and not mains.is_empty():
		var e: int = mains[rng.randi() % mains.size()]
		var s := (g.e_s0[e] + g.e_s1[e]) * 0.5
		spots.append([g.point_at(e, s), g.direction(e, s)])
	var old_size := cam.size
	cam.size = 90.0
	var worst := 0.0
	for spot in spots:
		var at: Vector2 = spot[0]
		var hit := g.kerb_spot(at, 12.0, spot[1])
		if hit.is_empty():
			problems.append("clear start: no lane at %s" % at)
			continue
		var p: Vector2 = hit[0]
		var e: int = hit[1]
		var s: float = hit[2]
		var way := (g.point_at(e, minf(s + 2.0, g.e_s1[e])) - g.point_at(e, maxf(s - 2.0, g.e_s0[e]))).normalized()
		var y := g.height(e, s)
		var traffic := _living_traffic()
		root.add_child(traffic)
		traffic.setup(g, map, cam, {})
		traffic.set_process(false)
		traffic.set_physics_process(false)
		traffic.player_on_road = true
		traffic.player_pos = Vector3(p.x, y, p.y)
		traffic.player_vel = Vector3.ZERO
		traffic.player_yaw = atan2(-way.x, -way.y)
		var focus := Vector3(p.x, y, p.y)
		cam.global_transform = Transform3D(Basis.IDENTITY, focus + Vector3(0.0, 80.0, 60.0)).looking_at(focus, Vector3.UP)
		var waited := {}
		var open_wait := {}
		var longest_open := 0.0
		var early := 0
		var t_us := 0
		for f in 60 * CLEAR_SECONDS:
			var t0 := Time.get_ticks_usec()
			traffic.call("_process", 1.0 / 60.0)
			t_us += Time.get_ticks_usec() - t0
			for d in traffic.drivers():
				if d.ghost or d.v > 0.5:
					open_wait.erase(d)
					continue
				var rel := p - Vector2(d.pos.x, d.pos.z)
				var along := rel.dot(way)
				if along <= 0.0 or along > CLEAR_BEHIND or absf(rel.cross(way)) > CLEAR_LANE or absf(d.pos.y - y) > 3.0:
					open_wait.erase(d)
					continue
				waited[d] = float(waited.get(d, 0.0)) + 1.0 / 60.0
				var edge := d.edge
				var lane := d.lane - 1
				if edge == e and d.lane == g.e_lanes[e] - 1 and lane >= 0 and not d.in_conn \
						and (d.next_edge < 0 or g.lane_allows(edge, lane, d.next_edge)) \
						and g.road_rules_ready(edge) and g.lateral_move_allowed(edge, d.lane, lane, d.s - 3.0, d.s + 14.0) \
						and traffic.lane_free(edge, lane, d.s - 16.0, d.s + 22.0, 0.0):
					var duration := float(open_wait.get(d, 0.0)) + 1.0 / 60.0
					open_wait[d] = duration
					longest_open = maxf(longest_open, duration)
				else:
					open_wait.erase(d)
				if f < 60.0 * CLEAR_FIRST:
					early += 1
		var most := 0.0
		for d in waited:
			most = maxf(most, waited[d])
		worst = maxf(worst, most)
		if verbose:
			print("clear start at %s (%s): longest wait %.1f s, open bypass %.1f s, %d early frames, %.1f µs a step" % [
					at, g.e_name[e], most, longest_open, early, float(t_us) / (60 * CLEAR_SECONDS)])
		if early > 0:
			problems.append("clear start at %s (%s): a car waits behind the standing player in the first %.0f s" % [at, g.e_name[e], CLEAR_FIRST])
		elif longest_open > (CLEAR_WAIT if spot == spots[0] else CLEAR_WAIT_ANY):
			problems.append("clear start at %s (%s): a car waited %.1f s with an open bypass" % [at, g.e_name[e], longest_open])
		traffic.queue_free()
		await process_frame
	cam.size = old_size
	if verbose:
		print("clear start: the longest wait behind a standing player at %d spots: %.1f s" % [spots.size(), worst])


## PT-66: force the first loading yield and call both callbacks before the coroutine resumes.
func _check_startup(traffic: Traffic, g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	LoadYield.begin()
	OS.delay_msec(LoadYield.GAP_MS)
	traffic.setup(g, map, cam, {})
	if not traffic._mm.is_empty():
		problems.append("PT-66: setup did not yield before building the pools")
	traffic._process(1.0 / 60.0)
	traffic._physics_process(1.0 / 60.0)
	if g.clock != 0.0 or traffic.spent_usec != 0:
		problems.append("PT-66: traffic ran while setup was still building the pools")
	if traffic.add_police(0, 0, 0.0) != null:
		problems.append("PT-66: a driver spawned while setup was still building the pools")
	traffic.night_sign = true
	LoadYield.finish()
	await process_frame
	if traffic._mm[Traffic.Kind.BUS].mesh != Traffic.night_bus_mesh(traffic._rich_bodies):
		problems.append("PT-66: the bus sign requested during setup was not applied")
	traffic.night_sign = false


## Exercise stop_racing and the real pool's release and add paths with stale avoidance timers.
func _check_avoidance_reset(traffic: Traffic) -> void:
	var d := traffic.add_police(0, 0, traffic.graph.e_s0[0])
	d.route = PackedFloat32Array([1.0])
	d.squeeze = 2.0
	d.pass_t = 2.0
	d.cross_ignore = 2.0
	d.cross_wait = 2.0
	d.block_t = 1.0
	d.block_off = traffic.graph.lane_offset(d.edge, d.lane) + 1.0
	d.block_wait = 3.0
	traffic.stop_racing(d)
	if d.squeeze != 0.0 or d.pass_t != 0.0 or d.cross_ignore != 0.0 or d.cross_wait != 0.0:
		problems.append("CH-02: a stopped racer kept its avoidance timers")
	if d.block_t != 0.0 or d.block_off != 0.0 or d.block_wait != 0.0:
		problems.append("R11: a race ended mid-block but kept its blocking timer, offset or cooldown")
	d.squeeze = 2.0
	d.pass_t = 2.0
	d.cross_ignore = 2.0
	d.cross_wait = 2.0
	d.indicator = Traffic.Indicator.HAZARDS
	d.brake_lamp = true
	d.flash = true
	d.hazard_ttc = 0.9
	d.hazard_generation = 37
	d.hazard_until = 2.0
	d.brake_lamp_hold = 0.25
	d.brake_pitch = deg_to_rad(2.4)
	d.hard_brake_active = true
	d.skid_ready_at = 8.0
	d.hazard_lamp_until = 2.5
	d.nervous_stop_until = 3.0
	traffic.remove(d)
	var reused := traffic.add_police(0, 0, traffic.graph.e_s0[0])
	if reused != d or reused.squeeze != 0.0 or reused.pass_t != 0.0 or reused.cross_ignore != 0.0 or reused.cross_wait != 0.0:
		problems.append("CH-10: a reused driver kept its avoidance timers")
	if reused.indicator != Traffic.Indicator.OFF or reused.brake_lamp or reused.flash or reused._lamp_bits != 0:
		problems.append("a reused driver kept its lamp requests")
	if reused.hazard_ttc != INF or reused.hazard_generation != -1 or reused.hazard_until != 0.0 \
			or reused.brake_lamp_hold != 0.0 or reused.brake_pitch != 0.0 or reused.hard_brake_active \
			or reused.skid_ready_at != 0.0 or reused.hazard_lamp_until != 0.0 or reused.nervous_stop_until != 0.0:
		problems.append("a reused driver kept its brake or bump state")
	traffic.remove(reused)


func _check_manner_profiles() -> void:
	const DRAWS := 10000
	var rng := RandomNumberGenerator.new()
	var repeat := RandomNumberGenerator.new()
	rng.seed = Manners.SEED
	repeat.seed = Manners.SEED
	var d := Traffic.Driver.new()
	var same := Traffic.Driver.new()
	var car_speeds := PackedFloat32Array()
	for row: Array in [
		[Traffic.Kind.CAR, 0, [0.25, 0.50, 0.15, 0.10]],
		[Traffic.Kind.TAXI, 0, [0.12, 0.46, 0.37, 0.05]],
		[Traffic.Kind.VAN, 0, [0.18, 0.48, 0.28, 0.06]],
		[Traffic.Kind.VAN, Models.VAN_TOW, [0.65, 0.35, 0.0, 0.0]],
		[Traffic.Kind.VAN, Models.VAN_TOW_LOADED, [0.65, 0.35, 0.0, 0.0]],
		[Traffic.Kind.CAR, 0, [0.0, 0.0, 0.0, 1.0], Traffic.DRESS_ELKA],
		[Traffic.Kind.BUS, 0, [1.0, 0.0, 0.0, 0.0]],
	]:
		d.kind = row[0]
		d.shape = row[1]
		d.dress = row[3] if row.size() > 3 else Traffic.DRESS_NONE
		same.kind = d.kind
		same.shape = d.shape
		same.dress = d.dress
		var counts := [0, 0, 0, 0]
		var fixed_pace := d.kind == Traffic.Kind.BUS or d.dress == Traffic.DRESS_ELKA
		var laweta := d.kind == Traffic.Kind.VAN and d.shape in [Models.VAN_TOW, Models.VAN_TOW_LOADED]
		d.speed_factor = 0.85 if d.kind == Traffic.Kind.BUS else Traffic.ELKA_PACE
		d.accel_factor = 0.7 if d.kind == Traffic.Kind.BUS else Traffic.ELKA_ACCEL
		same.speed_factor = d.speed_factor
		same.accel_factor = d.accel_factor
		for i in DRAWS:
			Manners.assign(d, rng)
			Manners.assign(same, repeat)
			var profile := d.temperament
			if not d.manner_profile or profile != same.temperament or d.speed_factor != same.speed_factor \
					or d.accel_factor != same.accel_factor or d.decision_phase != same.decision_phase:
				problems.append("manners: fixed seed did not reproduce pace and profile")
				return
			counts[profile] += 1
			if fixed_pace:
				var speed := 0.85 if d.kind == Traffic.Kind.BUS else Traffic.ELKA_PACE
				var accel := 0.7 if d.kind == Traffic.Kind.BUS else Traffic.ELKA_ACCEL
				if d.speed_factor != speed or d.accel_factor != accel:
					problems.append("manners: a bus or learner lost its existing pace")
					return
				continue
			var speed: Vector2 = Manners.SPEED[profile]
			var accel: Vector2 = Manners.ACCEL[profile]
			var speed_max := minf(speed.y, 1.0) if laweta else speed.y
			if d.speed_factor < speed.x - 0.000001 or d.speed_factor > speed_max + 0.000001 \
					or d.accel_factor < accel.x - 0.000001 or d.accel_factor > accel.y + 0.000001:
				problems.append("manners: kind %d shape %d profile %d rolled factors out of bounds" % [d.kind, d.shape, profile])
				return
			if d.kind == Traffic.Kind.CAR:
				car_speeds.append(d.speed_factor)
		for profile in counts.size():
			var share: float = row[2][profile]
			var tolerance := 0.0 if share <= 0.0 or share >= 1.0 else 0.015
			if absf(float(counts[profile]) / DRAWS - share) > tolerance:
				problems.append("manners: kind %d shape %d got %s profiles, expected shares %s" % [d.kind, d.shape, counts, row[2]])
	car_speeds.sort()
	var spread := car_speeds[8999] - car_speeds[999]
	if spread < 0.28 or spread > 0.32:
		problems.append("manners: ordinary CAR desired speed spread %.3f is outside 0.28–0.32" % spread)
	if verbose:
		print("manners: %d ordinary CAR desired factors p10/p50/p90 %.3f/%.3f/%.3f" % [
			DRAWS, car_speeds[999], car_speeds[4999], car_speeds[8999]])
	d.speed_factor = 1.22
	if not is_equal_approx(Manners.speed_factor(d, 2), 1.10) or not is_equal_approx(Manners.speed_factor(d, 3), 1.00):
		problems.append("manners: an impatient driver exceeded a residential or living-street cap")

	# This checkout has no BIKE enum yet. Use the actual value when it lands.
	for spec: Dictionary in [
		{"kind": Traffic.Kind.get("BIKE", 100)},
		{"kind": Traffic.Kind.POLICE},
		{"kind": Traffic.Kind.NODE},
		{"ghost": true},
		{"loud": true},
		{"crazy": 1},
		{"race_accel": 1.0},
		{"dress": Traffic.DRESS_WEDDING},
		{"kind": Traffic.Kind.BUS, "shape": Models.BUS_FIRE},
	]:
		d = Traffic.Driver.new()
		d.speed_factor = 1.31
		d.accel_factor = 1.42
		for key: String in spec:
			d.set(key, spec[key])
		var before := rng.state
		Manners.assign(d, rng)
		if d.manner_profile or d.speed_factor != 1.31 or d.accel_factor != 1.42 or rng.state != before:
			problems.append("manners: an excluded driver changed its profile, pace, or RNG %s" % spec)


## Drive the same approach with and without a person. Use a retained central cut with an
## interior crossing the time planner actually prefers, and a road alternative.
func _check_cut_clearance(g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	var cuts := RaceCuts.new()
	cuts.load_cuts(g)
	var planner := RacePlanner.new(g)
	var profile := Ladder.racer(4)
	var table: Dictionary = cuts.links(1.0, 0)[0]
	var pair := Vector2i(-1, -1)
	var edges := Vector2i(-1, -1)
	var reverse_exit := -1
	var crossing := 0.0
	for i in cuts.first_link:
		var a := cuts.a[i]
		var b := cuts.b[i]
		if g.node_pos[a].length() > 1500.0 or cuts.exits_ba[i].is_empty() or RaceCuts.footways(Vector2i(b, a)).is_empty():
			continue
		var spans := RaceCuts.footways(Vector2i(a, b))
		for k in range(0, spans.size(), 2):
			var s := (spans[k] + spans[k + 1]) * 0.5
			if s >= 16.0 and s <= cuts.length[i] - 16.0:
				crossing = s
				break
		if crossing == 0.0:
			continue
		for e: int in g.node_in[a]:
			if g.e_s1[e] - g.e_s0[e] < 20.0 or g.e_tn[e] >= 0 or g.e_bridge[e] != 0:
				continue
			for f: int in cuts.exits_ab[i]:
				var plan := planner.plan(g.e_b[f], profile, 30.0, table, 0.0)
				while not plan.step(e, Traffic.PLAN_SLICE):
					pass
				if plan.choose(e, g.e_s1[e] - 6.0, 8.0) == f and plan.chosen_cut:
					edges = Vector2i(e, f)
					pair = Vector2i(a, b)
					reverse_exit = cuts.exits_ba[i][0]
					break
			if pair.x >= 0:
				break
		if pair.x >= 0:
			break
		crossing = 0.0
	if pair.x < 0:
		problems.append("R0b: no viable mapped cut with an interior crossing for the runtime fixture")
		return

	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.spawning = false
	await _check_walker_index(traffic, map, cam)
	var car := Node3D.new()
	traffic.add_child(car)
	var group := WalkerIndex.Layer.PAVEMENT
	for planned: bool in [true, false]:
		var race := RaceSession.new()
		race.setup(g, traffic, planner, cuts)
		race.course(PackedInt32Array([g.e_b[edges.y], g.e_b[edges.y]]))
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, g.e_s1[edges.x] - 6.0)
		d.v = 8.0
		var r := race.add(d, "Crossing fixture", profile, Vector2.ONE, {"cuts_of": {"cuts": 1.0}, "plan": planned})
		race.prepare()
		race.start(r)
		if not d.on_cut or d.next_edge != edges.y:
			problems.append("R0b: the fixture's open cut was not chosen (planned %s)" % planned)
			race.end()
			traffic.remove(d)
			continue
		var at := _walker_on_cut(traffic, d, pair, crossing)
		var before: PackedFloat32Array = d.route
		var old_future := race.distances(r, 1)
		var searches: int = d.plan.searches if planned else 0
		traffic.walker_index.add(group, Vector3(at.x, 0.0, at.y))
		traffic._drive(d, 1.0 / 60.0)
		if d.on_cut or d.in_conn or d.next_edge not in g.node_out[pair.x] or d.cuts_taken != 0 or d.cuts_refused != 1:
			problems.append("R0b: occupied cut was not refused for a road (planned %s)" % planned)
		if d.no_cut.size() != 1 or not d.no_cut.has(pair) or (planned and d.plan.searches != searches):
			problems.append("R0b: refusal did not record its exclusion immediately or restarted synchronously")
		if not d.cut_pending or d.route != r.safe_dists[0]:
			problems.append("R0b: refusal did not put the driver on the precomputed road route")
		d.held = true
		for frame in 360:
			traffic._process(1.0 / 60.0)
			if traffic._cut_refresh.is_empty():
				break
		if d.cut_pending or (planned and d.plan.searches != searches + 1):
			problems.append("R0b: sliced plan did not complete")
		var reverse_choices: PackedFloat32Array = d.cuts.get(pair.y, PackedFloat32Array())
		if not float(reverse_exit) in reverse_choices:
			problems.append("R0b: refusing the forward cut also removed its reverse direction")
		if d.route[pair.x] <= before[pair.x] or race.distances(r, 1)[pair.x] <= old_future[pair.x] \
				or d.cuts != r.table or not race.ready() or r.after.size() != race.legs.size():
			problems.append("R0b: refusal left stale driver or future-leg distances")
		race.end()
		traffic.remove(d)
		traffic.walker_index.clear(group)

	# A retarget in the middle of a refusal's road-only spell ends it (it is for the old leg).
	var again := RaceSession.new()
	again.setup(g, traffic, planner, cuts)
	again.course(PackedInt32Array([g.e_b[edges.y], g.e_b[edges.y]]))
	var rd := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, g.e_s1[edges.x] - 6.0)
	rd.v = 8.0
	var rr := again.add(rd, "Crossing fixture", profile, Vector2.ONE, {"cuts_of": {"cuts": 1.0}, "plan": true})
	again.prepare()
	again.start(rr)
	if rd.on_cut:
		var spot := _walker_on_cut(traffic, rd, pair, crossing)
		traffic.walker_index.add(group, Vector3(spot.x, 0.0, spot.y))
		traffic._drive(rd, 1.0 / 60.0)
		traffic.walker_index.clear(group)
		if not rd.cut_pending:
			problems.append("R0b retarget: the occupied cut was not refused")
		again.retarget(g.e_b[edges.y])
		if rd.cut_pending or rd.cut_road_edge >= 0 or rr.refresh_leg >= 0:
			problems.append("R0b retarget: the racer stayed on roads only after a retarget")
		elif not again._refresh_cut_step():
			problems.append("R0b retarget: a cut refresh was left half done after a retarget")
	else:
		problems.append("R0b retarget: the fixture's open cut was not chosen")
	# The people index is wanted while a racer is out, and only then (its publishers skip adds).
	traffic._process(1.0 / 60.0)
	if not traffic.walker_index.wanted:
		problems.append("R0b: the people index was not wanted with a racer out")
	again.end()
	traffic.remove(rd)
	traffic._process(1.0 / 60.0)
	if traffic.walker_index.wanted:
		problems.append("R0b: the people index stayed wanted with no racer out")

	var clear_race := RaceSession.new()
	clear_race.setup(g, traffic, planner, cuts)
	clear_race.course(PackedInt32Array([g.e_b[edges.y]]))
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, g.e_s1[edges.x] - 6.0)
	d.v = 8.0
	clear_race.start(clear_race.add(d, "Clear crossing", profile, Vector2.ONE, {"cuts_of": {"cuts": 1.0}}))
	var at := _walker_on_cut(traffic, d, pair, crossing)
	var away := (g.node_pos[pair.y] - g.node_pos[pair.x]).normalized().orthogonal()
	traffic.walker_index.add(group, Vector3(at.x, 3.0, at.y))
	if not traffic._cut_clear(d, pair):
		problems.append("R0b: a walker 3 m above the cut blocked it")
	traffic.walker_index.clear(group)
	traffic.walker_index.add(group, Vector3(at.x + away.x * 3.0, 0.0, at.y + away.y * 3.0), Vector3(-away.x * 3.0, 0.0, -away.y * 3.0))
	if traffic._cut_clear(d, pair):
		problems.append("R0b: the next second of walker movement was missed")
	traffic.walker_index.clear(group)
	for f in 180:
		traffic._drive(d, 1.0 / 60.0)
		if d.in_conn and d.pos.distance_to(Vector3(at.x, 0.0, at.y)) < 8.0:
			break
	if not d.in_conn or not d.on_cut:
		problems.append("R0b: the racer did not enter the cleared cut")
	else:
		traffic.walker_index.add(group, Vector3(at.x, 0.0, at.y))
		var speed := d.v
		for f in 32:
			traffic._drive(d, 1.0 / 60.0)
		if not d.in_conn or d.v >= speed or d.pos.distance_to(Vector3(at.x, 0.0, at.y)) < d.length * 0.5 or d.cuts_refused != 0:
			problems.append("R0b: a late walker was driven through or caused a mid-cut replan")
		traffic.walker_index.clear(group)
		for f in 360:
			traffic._drive(d, 1.0 / 60.0)
			if d.edge == edges.y:
				break
		if d.edge != edges.y:
			problems.append("R0b: a late walker cleared the cut but the racer stayed stopped")
	clear_race.end()
	traffic.remove(d)

	_check_cut_retreat(traffic, planner, cuts, car, pair, edges)
	_check_retreat_resume(traffic, planner, cuts, car, pair, edges)
	await _check_cut_demand(traffic, planner, cuts, car, pair, edges, crossing, map, cam)
	_check_link_walkers(traffic, planner, cuts, car, "yard", {"cuts": 0.0, "yards": 1.0, "narrow": 0.0})
	_check_link_walkers(traffic, planner, cuts, car, "wrong", {"cuts": 0.0, "hops": 1.0})
	if "--cut-pack-profile" in OS.get_cmdline_user_args():
		_profile_cut_pack(traffic, planner, cuts, car, pair, edges, crossing)

	var reverse := Vector2i(pair.y, pair.x)
	var reverse_spans := RaceCuts.footways(reverse)
	var rev_in := int(g.node_in[pair.y][0])
	var rev := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), rev_in, 0, maxf(g.e_s0[rev_in], g.e_s1[rev_in] - 6.0))
	traffic._cut_to(rev, rev_in, reverse_exit)
	var rev_at := _walker_on_cut(traffic, rev, reverse, (reverse_spans[0] + reverse_spans[1]) * 0.5)
	traffic.walker_index.add(group, Vector3(rev_at.x, 0.0, rev_at.y))
	if traffic._cut_clear(rev, reverse):
		problems.append("R0b: a walker was missed on the reverse curve")
	traffic.walker_index.clear(group)
	traffic.remove(rev)
	traffic.queue_free()
	await process_frame


func _check_link_walkers(traffic: Traffic, planner: RacePlanner, cuts: RaceCuts, car: Node3D, kind: String, knowledge: Dictionary) -> void:
	var g := traffic.graph
	var profile := Ladder.racer(4)
	var table: Dictionary = cuts.links(knowledge["cuts"], 0, knowledge.get("yards", 0.0),
			knowledge.get("narrow", 99.0), knowledge.get("hops", 0.0))[0]
	var edges := Vector2i(-1, -1)
	for i in range(cuts.first_link, cuts.a.size()):
		if cuts.kind[i] != kind or cuts.length[i] < 25.0:
			continue
		var street := RaceCuts.hop(cuts.a[i], cuts.b[i])
		if kind == "wrong" and street < 0:
			continue
		for f: int in cuts.exits_ab[i]:
			var plan := planner.plan(g.e_b[f], profile, 30.0, table, 0.0)
			for e: int in g.node_in[cuts.a[i]]:
				if e == street or g.e_s1[e] - g.e_s0[e] < 20.0 or g.e_tn[e] >= 0 or g.e_bridge[e] != 0:
					continue
				plan.step(e, 1 << 30)  # (`choose` only reads a search that has got here.)
				if plan.choose(e, g.e_s1[e] - 6.0, 8.0) == f and plan.chosen_cut:
					edges = Vector2i(e, f)
					break
			if edges.x >= 0:
				break
		if edges.x >= 0:
			break
	if edges.x < 0:
		problems.append("RA-B01: no viable mapped %s link for the runtime fixture" % kind)
		return

	var pair := Vector2i(g.e_b[edges.x], g.e_a[edges.y])
	var hop := RaceCuts.hop(pair.x, pair.y)
	var index := traffic.walker_index
	var layer := WalkerIndex.Layer.CROWD_SITES
	for late: bool in [false, true]:
		var race := RaceSession.new()
		race.setup(g, traffic, planner, cuts)
		race.course(PackedInt32Array([g.e_b[edges.y]]))
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, g.e_s1[edges.x] - 6.0)
		d.v = 8.0
		race.start(race.add(d, "%s link" % kind, profile, Vector2.ONE, {"cuts_of": knowledge}))
		if not d.on_cut or d.next_edge != edges.y or not RaceCuts.is_link(d.conn) or not RaceCuts.footways(pair).is_empty():
			problems.append("RA-B01: the fixture did not choose a chained link without footway spans")
		elif not late:
			var s := d.conn_len * 0.5
			var at := traffic._cut_point(d, g.e_s1[d.edge] - d.s, s)
			index.add(layer, Vector3(at.x, lerpf(d.conn_y0, d.conn_y1, 0.5), at.y))
			traffic._process(1.0 / 60.0)
			if not index.wanted:
				problems.append("RA-B01: a racer that only knows links did not request the walker index")
			if d.on_cut or d.in_conn or not d.no_cut.has(pair):
				problems.append("RA-B01: a walker on the link did not cause refusal on approach")
		else:
			for frame in 180:
				traffic._process(1.0 / 60.0)
				if d.in_conn and d.cu >= 3.0:
					break
			if not d.on_cut or not d.in_conn or d.conn_len - d.cu < 8.0:
				problems.append("RA-B01: the racer did not enter the clear link")
			else:
				var s := d.cu + 6.0
				var at := traffic._cut_point(d, -d.cu, s)
				var walker := Vector3(at.x, lerpf(d.conn_y0, d.conn_y1, s / d.conn_len), at.y)
				if not traffic._committed_cuts.has(d) or not traffic.cut_corridor_occupied(walker):
					problems.append("RA-B01: the committed link did not reserve its crowd corridor")
				index.add(layer, walker)
				for frame in 360:
					traffic._process(1.0 / 60.0)
					if d.cut_reversing or d.cu >= s or d.edge != edges.x:
						break
				if not d.cut_reversing or d.cu >= s or d.pos.distance_to(walker) < d.length * 0.5:
					problems.append("RA-B01: the racer passed or failed to retreat from a walker on the link")
				elif hop >= 0:
					for frame in 360:
						if not d.hop_go or traffic._hop_held.get(hop) != d:
							problems.append("RA-B01: the street was released while the racer was still reversing inside the hop")
							break
						traffic._process(1.0 / 60.0)
						if not d.cut_reversing:
							break
					if d.in_conn or d.cut_reversing or d.edge != edges.x:
						problems.append("RA-B01: the racer did not back out of the hop onto its approach edge")
					elif d.hop_go or traffic._hop_held.has(hop):
						problems.append("RA-B01: the street stayed held after the racer backed out of the hop")
		index.clear(layer)
		race.end()
		traffic.remove(d)
		traffic._process(1.0 / 60.0)


func _check_walker_index(traffic: Traffic, map: Node3D, cam: Camera3D) -> void:
	var people := Pedestrians.new()
	root.add_child(people)
	people.set_process(false)
	await people.setup(map, cam, traffic, {"paths": [{"k": "foot", "p": [0, 0, 20, 0], "w": 2.0}]})
	people.limit = 1
	people._alive[0] = 1
	people._alive_count = 1
	people._hi[0] = 20.0
	people._s[0] = 5.0
	people._pos[0] = Vector3(5.0, 0.0, 0.0)
	people._dir[0] = 1.0
	people._speed[0] = 1.0
	people._process(0.25)
	var index := traffic.walker_index
	var a := Vector2(6.0, -2.0)
	var b := Vector2(6.0, 2.0)
	var hit := index.first_hit(a, b, 0.0, 0.0, 0.2)
	var position := people._pos[0]
	people._process(0.0)
	if not is_finite(hit) or index.first_hit(a, b, 0.0, 0.0, 0.2) != hit or people._pos[0] != position:
		problems.append("R0b: a zero-delta pedestrian frame changed the walker or its indexed prediction")
	people.free()
	var layer := WalkerIndex.Layer.PAVEMENT
	for invalid: float in [NAN, INF]:
		index.add(layer, Vector3(0.0, invalid, 0.0))
		index.add(layer, Vector3.ZERO, Vector3(0.0, invalid, 0.0))
	if not index.is_empty():
		problems.append("R0b: the walker index accepted a non-finite position or velocity")
	index.clear(layer)


## Place a walker at the point of the driven curve whose chord projection is in the baked span.
func _walker_on_cut(traffic: Traffic, d: Traffic.Driver, cut: Vector2i, metres: float) -> Vector2:
	var g := traffic.graph
	var origin := g.node_pos[cut.x]
	var dir := origin.direction_to(g.node_pos[cut.y])
	var best := Vector2.INF
	var error := INF
	for j in ceili(d.conn_len * 2.0):
		var q := traffic._way_at(d, g.e_s1[d.edge] - d.s + j * 0.5)
		var miss := absf((q - origin).dot(dir) - metres)
		if miss < error:
			best = q
			error = miss
	return best


## A stationary occupant stays ahead. A second walker steps into the reverse path, then leaves.
func _check_cut_retreat(traffic: Traffic, planner: RacePlanner, cuts: RaceCuts, car: Node3D, pair: Vector2i, edges: Vector2i) -> void:
	var graph := traffic.graph
	var race := RaceSession.new()
	race.setup(graph, traffic, planner, cuts)
	race.course(PackedInt32Array([graph.e_b[edges.y]]))
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, graph.e_s1[edges.x] - 6.0)
	d.v = 8.0
	race.start(race.add(d, "Stationary crossing", Ladder.racer(4), Vector2.ONE, {"cuts_of": {"cuts": 1.0}}))
	for f in 180:
		traffic._drive(d, 1.0 / 60.0)
		if d.in_conn and d.cu >= 7.0:
			break
	if not d.on_cut or not d.in_conn or d.conn_len - d.cu < 8.0:
		problems.append("R0b: the retreat fixture did not reach the cut")
	else:
		var point := traffic._cut_point(d, -d.cu, d.cu + 6.0)
		var front := Vector3(point.x, 0.0, point.y)
		var crowds := Crowds.new()
		crowds._cut_corridor = traffic.cut_corridor_occupied
		crowds._walker_index = traffic.walker_index  # as setup() does
		traffic.walker_index.wanted = true  # the racer is out (traffic._process sets this each frame)
		crowds._cells[Vector2i.ZERO] = {}
		var site := {"n": 1, "kind": "chill", "id": "cut fixture", "cell": Vector2i.ZERO, "inst": [],
				"slots": [{"p": point, "y": 0.0, "yaw": 0.0, "shirt": Color.WHITE}]}
		crowds._place_site_figures(site, true)
		if not site["cut_held"] or not site["inst"].is_empty() or traffic.cut_corridor_occupied(front + Vector3.UP * 3.0):
			problems.append("R0b: static crowd placement ignored the committed corridor or its level")
		var index := traffic.walker_index
		index.add(WalkerIndex.Layer.CROWD_SITES, front)
		for f in 360:
			traffic._drive(d, 1.0 / 60.0)
			if d.cut_reversing:
				break
		if not d.cut_reversing or d.pos.distance_to(front) < d.length * 0.5:
			problems.append("R0b: the racer hit or failed to retreat from a stationary walker")
		else:
			var rear := traffic._reverse_point(d, 6.0)
			var initial_gap := d.pos.distance_to(rear)
			index.add(WalkerIndex.Layer.PAVEMENT, rear)
			for f in 120:
				traffic._drive(d, 1.0 / 60.0)
			if initial_gap <= d.length * 0.5 or not d.in_conn or not d.cut_reversing or d.back_v > 0.1 or d.pos.distance_to(rear) < d.length * 0.5:
				problems.append("R0b: reverse movement drove through a walker (conn %s, reversing %s, at %s rear %s, gap %.3f from %.3f, remaining %.3f)" % [d.in_conn, d.cut_reversing, d.pos, rear, d.pos.distance_to(rear), initial_gap, d.cu])
			index.clear(WalkerIndex.Layer.PAVEMENT)
			for f in 600:
				race._refresh_cut_step()
				traffic._drive(d, 1.0 / 60.0)
				if not d.cut_reversing:
					break
			if d.cut_reversing or d.on_cut or d.next_edge not in graph.node_out[pair.x] or not d.no_cut.has(pair):
				problems.append("R0b: the racer did not back onto the road with the cut excluded")
			crowds._place_site_figures(site, true)
			if site["cut_held"] or site["inst"].size() != 1:
				problems.append("R0b: an abandoned cut still reserved its crowd slots")
		index.clear(WalkerIndex.Layer.CROWD_SITES)
		crowds.free()
	race.end()
	traffic.remove(d)


## Review R20-G3: a retreat whose rear is held (here the player's car right behind) looks
## forward again once stalled, and drives on through the cut when the walker ahead has left.
func _check_retreat_resume(traffic: Traffic, planner: RacePlanner, cuts: RaceCuts, car: Node3D, pair: Vector2i, edges: Vector2i) -> void:
	var graph := traffic.graph
	var race := RaceSession.new()
	race.setup(graph, traffic, planner, cuts)
	race.course(PackedInt32Array([graph.e_b[edges.y]]))
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, graph.e_s1[edges.x] - 6.0)
	d.v = 8.0
	race.start(race.add(d, "Held retreat", Ladder.racer(4), Vector2.ONE, {"cuts_of": {"cuts": 1.0}}))
	for f in 180:
		traffic._drive(d, 1.0 / 60.0)
		if d.in_conn and d.cu >= 7.0:
			break
	var index := traffic.walker_index
	var on_road := traffic.player_on_road
	if not d.on_cut or not d.in_conn or d.conn_len - d.cu < 8.0:
		problems.append("R20-G3: the held-retreat fixture did not reach the cut")
	else:
		var point := traffic._cut_point(d, -d.cu, d.cu + 6.0)
		var front := Vector3(point.x, 0.0, point.y)
		index.add(WalkerIndex.Layer.CROWD_SITES, front)
		for f in 360:
			traffic._drive(d, 1.0 / 60.0)
			if d.cut_reversing:
				break
		if not d.cut_reversing:
			problems.append("R20-G3: the racer did not retreat from a stationary walker")
		else:
			var fwd := Vector3(-sin(d.yaw), 0.0, -cos(d.yaw))
			traffic.player_on_road = true
			traffic.player_pos = Vector3(d.pos.x, 0.0, d.pos.z) - fwd * (d.length * 0.5 + 0.4)
			var held_at := d.cu
			for f in 150:
				traffic._drive(d, 1.0 / 60.0)
			if not d.cut_reversing or absf(d.cu - held_at) > 0.01:
				problems.append("R20-G3: the held racer moved or gave up the retreat with the walker still ahead")
			index.clear(WalkerIndex.Layer.CROWD_SITES)
			var taken := d.cuts_taken
			for f in 600:
				race._refresh_cut_step()
				traffic._drive(d, 1.0 / 60.0)
				if d.edge == edges.y:
					break
			if d.cut_reversing or d.edge != edges.y:
				problems.append("R20-G3: a retreat held from behind never drove on through the cleared cut (reversing %s, edge %d)" % [d.cut_reversing, d.edge])
			elif d.cuts_taken != taken + 1:
				problems.append("R20-G3: the resumed cut was not counted as taken again")
	index.clear(WalkerIndex.Layer.CROWD_SITES)
	traffic.player_on_road = on_road
	traffic.player_pos = Vector3.ZERO
	race.end()
	traffic.remove(d)


## Review R20-G1/G2, through Traffic's own frame: the index fills on the flip to wanted (a real
## pedestrian publisher, nothing published before), so the very first commitment sees a walker;
## and a race cancelled mid-cut keeps the index wanted until the ex-rival leaves the cut.
func _check_cut_demand(traffic: Traffic, planner: RacePlanner, cuts: RaceCuts, car: Node3D, pair: Vector2i, edges: Vector2i, crossing: float, map: Node3D, cam: Camera3D) -> void:
	var graph := traffic.graph
	var index := traffic.walker_index
	var people := Pedestrians.new()
	root.add_child(people)
	people.set_process(false)
	await people.setup(map, cam, traffic, {"paths": [{"k": "foot", "p": [0, 0, 20, 0], "w": 2.0}]})
	traffic._process(1.0 / 60.0)  # nobody racing: not wanted
	for layer in [WalkerIndex.Layer.PAVEMENT, WalkerIndex.Layer.CROWD_WALKERS, WalkerIndex.Layer.CROWD_SITES, WalkerIndex.Layer.CITY_LIFE]:
		index.clear(layer)
	if index.wanted:
		problems.append("R20-G1: the people index was wanted with no racer out")
	# A crowd walk that ended while nobody read the index must not leave its figures there.
	var crowd := Crowds.new()
	crowd._walker_index = index
	index.add_publisher(crowd._publish_now)
	index.add(WalkerIndex.Layer.CROWD_WALKERS, Vector3(5.0, 0.0, 5.0))
	index.set_wanted(true)
	if not index.is_empty():
		problems.append("R20 crowds: the flip to wanted kept an ended crowd walk's figures in the index")
	index.set_wanted(false)
	crowd.free()
	# G1: the racer is put at the cut's mouth so its first frame commits.
	var race := RaceSession.new()
	race.setup(graph, traffic, planner, cuts)
	race.course(PackedInt32Array([graph.e_b[edges.y]]))
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, graph.e_s1[edges.x] - 0.05)
	d.v = 8.0
	race.start(race.add(d, "First commit", Ladder.racer(4), Vector2.ONE, {"cuts_of": {"cuts": 1.0}}))
	if not d.on_cut or d.next_edge != edges.y:
		problems.append("R20-G1: the first-commit fixture's cut was not chosen")
	else:
		var at := _walker_on_cut(traffic, d, pair, crossing)
		people.limit = 1
		people._alive[0] = 1
		people._alive_count = 1
		people._pos[0] = Vector3(at.x, 0.0, at.y)
		traffic._process(1.0 / 60.0)
		if not index.wanted or index.is_empty():
			problems.append("R20-G1: the flip to wanted did not publish the pedestrians at once")
		if d.on_cut or traffic._committed_cuts.has(d) or not d.no_cut.has(pair):
			problems.append("R20-G1: the first commitment took an occupied cut before any publisher's tick")
	people._alive[0] = 0
	people._alive_count = 0
	index.clear(WalkerIndex.Layer.PAVEMENT)
	race.end()
	traffic.remove(d)
	people.free()
	# G2: enter a clear cut, then cancel the race the way rivals.gd does (end + _cruise).
	var cancel := RaceSession.new()
	cancel.setup(graph, traffic, planner, cuts)
	cancel.course(PackedInt32Array([graph.e_b[edges.y]]))
	var c := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, graph.e_s1[edges.x] - 6.0)
	c.v = 8.0
	cancel.start(cancel.add(c, "Cancelled mid-cut", Ladder.racer(4), Vector2.ONE, {"cuts_of": {"cuts": 1.0}}))
	for f in 180:
		traffic._process(1.0 / 60.0)
		if c.in_conn and c.cu >= 3.0:
			break
	if not c.in_conn or not c.on_cut or c.conn_len - c.cu < 6.0:
		problems.append("R20-G2: the cancel fixture did not reach the cut")
	else:
		cancel.end()
		c.race_accel = 0.0  # rivals.gd _cruise
		c.cuts = {}
		traffic._process(1.0 / 60.0)
		if not c.in_conn or not index.wanted:
			problems.append("R20-G2: cancelling the race mid-cut switched the people index off (in cut %s)" % c.in_conn)
		var point := traffic._cut_point(c, -c.cu, c.cu + 4.0)
		var front := Vector3(point.x, 0.0, point.y)
		index.add(WalkerIndex.Layer.CROWD_SITES, front)
		for f in 120:
			traffic._process(1.0 / 60.0)
		if c.pos.distance_to(front) < c.length * 0.5:
			problems.append("R20-G2: the cancelled rival drove through a walker in its cut")
		index.clear(WalkerIndex.Layer.CROWD_SITES)
		for f in 600:
			traffic._process(1.0 / 60.0)
			if not c.in_conn:
				break
		traffic._process(1.0 / 60.0)
		if c.in_conn or index.wanted:
			problems.append("R20-G2: the people index stayed wanted after the ex-rival left its cut (in cut %s)" % c.in_conn)
	cancel.end()
	traffic.remove(c)
	traffic._process(1.0 / 60.0)


## Eight Street Meet profiles on the same mapped crossing, with 60 Hz pavement, 15 Hz city life,
## 10 Hz crowd walkers and a stationary crowd publication every 0.5 s. Time only the index and
## approach clearance paths. Hold the approach positions fixed to keep the workload repeatable.
func _profile_cut_pack(traffic: Traffic, planner: RacePlanner, cuts: RaceCuts, car: Node3D, pair: Vector2i, edges: Vector2i, crossing: float) -> void:
	const FRAMES := 600
	var g := traffic.graph
	var race := RaceSession.new()
	race.setup(g, traffic, planner, cuts)
	race.course(PackedInt32Array([g.e_b[edges.y], g.e_b[edges.y]]))
	race.round_robin = true
	var pack: Array[Traffic.Driver] = []
	for i in 8:
		var lane := i % g.e_lanes[edges.x]
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, lane, g.e_s1[edges.x] - 6.0)
		d.v = 8.0
		var profile := Ladder.club(i)
		race.start(race.add(d, "Meet %d" % i, profile, Ladder.CLUB_PACE, {"top": 30.0, "cuts_of": profile}))
		traffic._cut_to(d, edges.x, edges.y)
		traffic._line_sync(d)
		pack.append(d)
	var point := _walker_on_cut(traffic, pack[0], pair, crossing)
	var index := traffic.walker_index
	var periods := [1, 6, 30, 4]
	var counts := [60, 30, 32, 16]
	var samples := PackedInt32Array()
	var query_sum := 0
	var index_sum := 0
	var checks := 0
	for frame in FRAMES:
		g.clock += 1.0 / 60.0
		var start := Time.get_ticks_usec()
		for layer: int in periods.size():
			if frame % periods[layer] != 0:
				continue
			index.clear(layer)
			for i in counts[layer]:
				var at := Vector3(point.x + i % 8, 0.0, point.y + 90.0 + i / 8)
				index.add(layer, at, Vector3(1.0, 0.0, -1.0) if layer != WalkerIndex.Layer.CROWD_SITES else Vector3.ZERO)
			index.add(layer, Vector3(point.x, 3.0, point.y))
		var built := Time.get_ticks_usec()
		for d in pack:
			var previous := d.cut_check_slot
			if not traffic._cut_look(d):
				problems.append("R0b: the meet timing fixture refused a clear crossing")
			checks += int(d.cut_check_slot != previous)
		var done := Time.get_ticks_usec()
		index_sum += built - start
		query_sum += done - built
		samples.append(done - start)
	samples.sort()
	var commit := Time.get_ticks_usec()
	for d in pack:
		traffic._cut_look(d, true)
	var commit_cost := Time.get_ticks_usec() - commit
	print("traffic bodies: R0b 8-car meet, %d frames, %d approach checks, %.1f µs/frame clearance + %.1f µs/frame index, p95 %d µs, max %d µs, all 8 committing %.0f µs" % [
			FRAMES, checks, float(query_sum) / FRAMES, float(index_sum) / FRAMES, samples[ceili(FRAMES * 0.95) - 1], samples[-1], commit_cost])
	if checks < 790 or checks > 820:
		problems.append("R0b: the pack did not run its staggered 10 Hz checks")

	var at := Vector3(point.x, 0.0, point.y)
	index.add(WalkerIndex.Layer.PAVEMENT, at)
	var start := Time.get_ticks_usec()
	for d in pack:
		traffic._cut_look(d, true)
	var refusal_cost := Time.get_ticks_usec() - start
	for d in pack:
		if not d.cut_pending or d.on_cut or not d.plan.cut_restart_pending or d.next_edge not in g.node_out[pair.x]:
			problems.append("R0b: a simultaneous refusal did not choose the road and defer its search")
	var refresh_peak := 0
	for frame in 1000:
		start = Time.get_ticks_usec()
		var done := race._refresh_cut_step()
		refresh_peak = maxi(refresh_peak, Time.get_ticks_usec() - start)
		if done:
			break
	for d in pack:
		if d.cut_pending:
			problems.append("R0b: a pack replan remained pending")
	if race._filtered_distances.size() != 2:
		problems.append("R0b: equivalent pack exclusions did not share distance searches across two legs")
	print("traffic bodies: R0b 8 simultaneous refusals %d µs, most refresh work in one frame %d µs" % [refusal_cost, refresh_peak])
	race.end()
	for d in pack:
		traffic.remove(d)
	for layer: int in periods.size():
		index.clear(layer)


## The landing search runs while moving traffic still has its collision layers disabled.
func _landing_spot(traffic: Traffic) -> void:
	var game := Main.new()
	game.map = LandingMap.new()
	game.car = Main.Car.new()
	root.add_child(game.car)
	game.traffic = traffic
	game.flying = true
	var queued := Traffic.Driver.new()
	queued.pos = Vector3(AT.x, 0.0, AT.y)
	traffic.drivers().assign([queued])
	traffic._bodies_step(0.0)
	var landing := queued.pos
	var spot: Vector3 = game._free_car_spot(landing, 0.0)
	if not spot.is_equal_approx(landing + Vector3(4.0, 0.0, 0.0)):
		problems.append("B-08 landing with traffic bodies off picked %s beside a queued car at %s" % [spot, landing])
	traffic.drivers().clear()
	var soft := Main.SoftThings.new()
	var sector := Node3D.new()
	sector.name = "s_0_0"
	sector.set_meta(&"soft_cars", {"cars": PackedFloat64Array([AT.x, AT.y, 0.4, 0.0, 1.0, 0.0, 0.0, -1.0])})
	soft.add_sector(sector)
	game.soft_things = soft
	spot = game._free_car_spot(landing, 0.0)
	if spot == landing or spot == Vector3.INF:
		problems.append("C04 landing did not find a clear spot around a parked car with no solid layer")
	soft.free()
	sector.free()
	game.car.free()
	game.map.free()
	game.free()


## A traffic collider is reused while the old driver's ghost timer is still running.
func _ghosted_body_reuse(traffic: Traffic) -> void:
	var car := Main.Car.new()
	root.add_child(car)
	traffic.body_released.connect(car.release_traffic_body)
	var old := Traffic.Driver.new()
	old.pos = traffic.player_pos
	old.v = 12.0
	traffic.player_on_road = true
	traffic.drivers().assign([old])
	traffic._bodies_step(0.0)
	var slot := traffic._body_driver.find(old)
	if slot < 0:
		problems.append("C02 fixture did not assign the old driver a body")
	else:
		var body := traffic._bodies[slot]
		car.add_collision_exception_with(body)
		car._ghosted[body] = car.GHOST_TIME
		car._bump_episodes[body.get_instance_id()] = 1.0
		traffic._bodies_step(0.0)
		if not car.get_collision_exceptions().has(body):
			problems.append("C02 a driver keeping its collider lost its ghost exception")
		var next := Traffic.Driver.new()
		next.pos = old.pos + Vector3.RIGHT
		next.yaw = PI / 2.0
		next.back_v = 3.0
		old.pos.x += Traffic.BODY_RANGE * 2.0
		traffic.drivers().append(next)
		traffic._bodies_step(0.0)
		if traffic._body_driver[slot] != next or car.get_collision_exceptions().has(body) \
				or car._ghosted.has(body) or car._bump_episodes.has(body.get_instance_id()):
			problems.append("C02 recycled traffic body kept the previous driver's contact state")
		if not body.contact_velocity.is_equal_approx(Vector3.RIGHT * next.back_v):
			problems.append("C01 recycled traffic body did not publish the new driver's backing velocity")
		# H04 (hunt 26 Dec): a car still parked but steered out of its driveway moves; its body says so.
		next.back_v = 0.0
		next.parked = true
		next.v = 4.2
		traffic._bodies_step(0.0)
		if not body.contact_velocity.is_equal_approx(Vector3(-sin(next.yaw), 0.0, -cos(next.yaw)) * 4.2):
			problems.append("H04 a parked car pulling out published no velocity (a light touch read as a crash)")
		next.v = 0.0
		traffic._bodies_step(0.0)
		if not body.contact_velocity.is_zero_approx():
			problems.append("H04 a parked car at rest published a velocity")
	traffic.player_on_road = false
	traffic._bodies_step(0.0)
	traffic.drivers().clear()
	car.free()


## A side hit uses the contact's incoming speed even with a zero render sample. Exercise the
## pooled collider, the draw buffer and recovery in the same physics pose, then try a bus.
func _check_mid2_aftermath(traffic: Traffic, g: LaneGraph) -> void:
	const DT := 1.0 / 60.0
	var d := Traffic.Driver.new()
	for e in g.e_len.size():
		if g.e_len[e] > 80.0 and g.e_lanes[e] > 1 and g.e_bridge[e] == 0 and g.e_cf[e] == 0:
			d.edge = e
			break
	if d.edge < 0:
		problems.append("Mid2 no open two-lane test edge")
		return
	d.s = g.e_len[d.edge] * 0.5
	var p := g.point_at(d.edge, d.s, g.lane_offset(d.edge, 0))
	d.pos = Vector3(p.x, g.height(d.edge, d.s), p.y)
	var dir := g.direction(d.edge, d.s)
	d.yaw = atan2(-dir.x, -dir.y)
	d.slot = 0
	traffic.player_pos = d.pos
	traffic.player_vel = Vector3.ZERO
	traffic.player_on_road = true
	traffic.collide = Traffic.CollideRules.MID2
	traffic.drivers().assign([d])
	traffic._bodies_step(0.0)
	var slot := traffic._body_driver.find(d)
	var body := traffic._bodies[slot]
	var basis := body.global_basis
	var point := body.global_position - basis.x - basis.z
	traffic._on_mover_contact(body, 12.0, basis.x * 12.0, -basis.x, point)
	if d.hit_slide <= 0.0 or d.hit_flash <= 0.0:
		problems.append("Mid2 ignored the pre-move contact velocity")
	var peak_yaw := 0.0
	var peak_shift := 0.0
	var return_speed := 0.0
	var done := 0.0
	for tick in 180:
		traffic._bodies_step(DT)
		peak_yaw = maxf(peak_yaw, absf(d.hit_yaw))
		peak_shift = maxf(peak_shift, absf(d.hit_offset))
		if d.hit_flash == 0.0:
			return_speed = maxf(return_speed, d.hit_velocity.length())
		if tick == 15:
			traffic._write()
			var buf := traffic._buf[Traffic.Kind.CAR]
			if not body.global_basis.z.is_equal_approx(Vector3(buf[2], buf[6], buf[10])):
				problems.append("Mid2 drawn and collidable hit yaw differ")
		if traffic._hit_drivers.is_empty():
			done = (tick + 1) * DT
			break
	if peak_yaw <= 0.0 or peak_yaw > PI / 6.0 or peak_shift <= 0.0 or peak_shift > 2.0 \
			or return_speed > 2.501 or done <= 0.0 or done > 2.5:
		problems.append("Mid2 hit pose did not stay within its yaw, offset or recovery limits")
	d.v = 10.0
	traffic._on_mover_contact(body, 0.5, -basis.z * 10.5, basis.z, point, false)
	if not is_equal_approx(d.v, 10.2) or not traffic._hit_drivers.is_empty() or d.hit_flash != 0.0:
		problems.append("Mid2 light rear pressure must transfer speed without starting another reaction")
	# Hunt 26 Dec (guided race seed 1, a 1.1 s stall): a car rammed square from behind swerves
	# out of the player's way in Mid2 as in Medium, on the first hit and while it is pushed, and
	# is not pushed down the road into the queue ahead.
	for began: bool in [true, false]:
		d.slide = 0.0
		traffic._clear_hit(d)
		traffic.player_pos = body.global_position + basis.z * 4.4
		traffic.player_vel = -basis.z * 18.0
		traffic._on_mover_contact(body, 8.0, -basis.z * 18.0, basis.z, body.global_position + basis.z * 2.2, began)
		if d.slide == 0.0 or absf(d.slide) > Traffic.SHOVE_SLIDE:
			problems.append("Mid2 square rear %s did not swerve the car aside (slide %.2f m/s)" % ["hit" if began else "push", d.slide])
	d.slide = 0.0
	traffic._clear_hit(d)
	traffic.player_pos = d.pos
	traffic.player_vel = Vector3.ZERO
	var obstacle := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 2.0, 8.0)
	shape.shape = box
	obstacle.add_child(shape)
	root.add_child(obstacle)
	obstacle.global_transform = Transform3D(basis, body.global_position + basis.x * (d.size.x * 0.5 + 0.6))
	await physics_frame
	traffic._on_mover_contact(body, 12.0, basis.x * 12.0, -basis.x, body.global_position - basis.x)
	for tick in 12:
		traffic._bodies_step(DT)
	if d.hit_offset <= 0.0 or d.hit_offset > 0.16:
		problems.append("Mid2 world probe must allow the free part of a shove and stop at the obstacle (offset %.3f m)" % d.hit_offset)
	obstacle.free()
	traffic._clear_hit(d)
	d.kind = Traffic.Kind.BUS
	d.v = 10.0
	traffic._bodies_step(0.0)
	traffic._on_mover_contact(body, 20.0, -basis.z * 30.0, basis.z, point)
	if not body.get_meta(&"heavy") or d.v != 10.0 or d.hit_flash != 0.0 or not traffic._hit_drivers.is_empty():
		problems.append("Mid2 shoved a heavy bus")
	traffic.collide = Traffic.CollideRules.V1
	traffic.player_on_road = false
	traffic._bodies_step(0.0)
	traffic.drivers().clear()
	print("traffic bodies: Mid2 peak %.2f m / %.1f°, recovered in %.2f s (%.2f m/s return), bus stays put" % [
		peak_shift, rad_to_deg(peak_yaw), done, return_speed])


## Spokojna has a progress-neutral portal, and a shorter portal which would award progress.
## Use the map's own distances and force stale visibility on the exact boundary step.
func _check_edge_replacement(g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	const OUT := 791
	const IN := 792
	const BACK := 4590
	const ONWARD := 4591
	const FINISH := 15
	var links := g.e_portals[OUT]
	var safe := -1
	var gain := -1
	for i in links:
		if g.portal_to[i] == 790:
			safe = i
		elif g.portal_to[i] == 2226:
			gain = i
	if g.e_name[OUT] != "Spokojna" or g.e_reverse[OUT] != IN or safe < 0 or gain < 0:
		problems.append("CH-07: the Spokojna portal fixture is missing")
		return
	var shut := g.e_shut[OUT]
	var old_size := cam.size
	cam.size = 20.0
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.player_on_road = false
	var planner := RacePlanner.new(g)
	var route := g.distances_to(FINISH)
	for mode in ["edge", "roadworks", "portal"]:
		g.e_shut[OUT] = g.e_len[OUT] - 12.0 if mode != "edge" else INF
		g.e_portals[OUT] = PackedInt32Array([safe]) if mode == "portal" else PackedInt32Array()
		var car := Node3D.new()
		traffic.add_child(car)
		var boundary := minf(g.e_len[OUT], g.e_shut[OUT] - 1.0) - 2.1
		var start := boundary + 1.25 if mode == "roadworks" else boundary - 0.001
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.2), OUT, 0, start)
		var scout := traffic.add_police(OUT, 0, g.e_len[OUT] * 0.5)
		var plan := planner.plan(FINISH, RaceSession.race_stats_of(Ladder.DEFAULT_RACER), 30.0)
		traffic.race_to(d, FINISH, route, plan)
		d.next_edge = -1
		d.next_reg = -1
		d.v = 1.0
		d.run_red = true
		d.turns_back = 2
		_edge_view(traffic, d.pos)
		d.visible = false
		_edge_tick(traffic, d)
		if not d.visible or d.edge_wait < 0.0 or d.edge != OUT or d.s < start or absf(d.ls - d.s) > 0.01:
			problems.append("CH-07 %s: crossing used stale visibility or rewound s (%.3f from %.3f)" % [mode, d.s, start])
		var held := d.pos
		var left := traffic.remaining(d)
		_edge_tick(traffic, d, 0.2)
		if d.v != 0.0 or d.pos.distance_to(held) > 0.1 or traffic.remaining(d) != left:
			problems.append("CH-07 %s: visible hold moved or counted progress" % mode)
		d.away_debt = 2.0
		d.away_pace = 0.7
		var order := traffic.drivers().duplicate()
		if mode == "portal":
			var f := g.portal_to[safe]
			var s := maxf(g.e_s0[f], g.e_open[f] + d.length * 0.5)
			var q := g.point_at(f, s, g.lane_offset(f, 0))
			_edge_view(traffic, Vector3(q.x, g.height(f, s), q.y))
			_edge_tick(traffic, d)
			if d.edge != OUT or d.pos.distance_to(held) > 0.1:
				problems.append("CH-07 portal: racer moved into a visible landing")
			_edge_view(traffic, Vector3(9000.0, 0.0, 9000.0))
			var blocker := traffic.add_police(f, 0, s)
			_edge_tick(traffic, d, Traffic.EDGE_RETRY)
			if d.edge != OUT:
				problems.append("CH-07 portal: racer moved into an occupied landing")
			traffic.remove(blocker)
			_edge_tick(traffic, d)
			if d.edge != OUT:
				problems.append("CH-07 portal: blocked landing was retried on the next frame")
			g.e_portals[OUT] = PackedInt32Array([gain])
			_edge_tick(traffic, d, Traffic.EDGE_RETRY)
			if d.edge != OUT or traffic.remaining(d) != left:
				problems.append("CH-07 portal: a replacement gave the racer progress")
			g.e_portals[OUT] = PackedInt32Array([safe])
			d.finish_zone = Vector4(q.x, q.y, 5.0, 0.0)
			_edge_tick(traffic, d, Traffic.EDGE_RETRY)
			if d.edge != OUT or d.arrived:
				problems.append("CH-07 portal: a replacement landed inside the finish circle")
			d.finish_zone = Vector4.ZERO
		_edge_view(traffic, Vector3(9000.0, 0.0, 9000.0))
		for i in ceili(Traffic.EDGE_RETRY * 60.0) + 2:
			_edge_tick(traffic, d)
			if d.edge_wait < 0.0:
				break
		var to := g.portal_to[safe] if mode == "portal" else OUT
		if d.edge != to or d.pos.distance_to(held) < 5.0 or d.visible or d.arrived or traffic.remaining(d) < left:
			problems.append("CH-07 %s: no safe off-screen landing without progress" % mode)
		if d.finish != FINISH or d.route != route or d.plan != plan or not d.run_red or d.turns_back != 2 				or d.away_debt != 2.0 or d.away_pace != 0.7 or traffic.drivers() != order:
			problems.append("CH-07 %s: replacement lost race state or changed driver iteration order" % mode)
		if mode != "portal" and d.edge_wait < 0.0:
			# Revisit after the first rewind. It must stay put and then drive through the U-turn.
			d.next_edge = -1
			d.next_reg = -1
			d.s = boundary
			d.ls = d.s
			traffic._place(d)
			_edge_tick(traffic, d)
			if d.s < boundary or d.edge_wait < 0.0:
				problems.append("CH-07 %s: a repeated visit rewound the same edge again" % mode)
			for i in 60 * 20:
				_edge_tick(traffic, d)
				if d.edge != OUT:
					break
			if d.edge != IN:
				problems.append("CH-07 %s: a repeated visit did not complete a physical turnaround" % mode)
		traffic.remove(scout)
		traffic.remove(d)
		car.free()
	# A genuine finish at the boundary takes precedence over any recovery.
	g.e_shut[OUT] = INF
	g.e_portals[OUT] = PackedInt32Array()
	var d := traffic.add_ghost(OUT, 0, g.e_s1[OUT] - 3.01)
	var finish: int = g.e_b[OUT]
	traffic.race_to(d, finish, g.distances_to(finish))
	d.next_edge = -1
	d.v = 4.0
	_edge_tick(traffic, d)
	if not d.arrived or not d.edge_visits.is_empty():
		problems.append("CH-07: genuine boundary arrival lost to recovery")
	var boundary := g.e_len[OUT] - d.length * 0.5
	var at := g.point_at(OUT, boundary, g.lane_offset(OUT, 0))
	traffic.teleport(d, OUT, 0, boundary)
	var race := RaceSession.new()
	race.setup(g, traffic, planner, null)
	race.course(PackedInt32Array([FINISH]), at, 1.0)
	var racer := race.add(d, "circle", Ladder.DEFAULT_RACER, Vector2.ONE, {"cuts": false, "plan": false})
	race.start(racer)
	d.next_edge = -1
	_edge_tick(traffic, d)
	race.advance(g.clock)
	if not racer.home or not d.edge_visits.is_empty() or absf(d.s - boundary) > 0.1:
		problems.append("CH-07: genuine circle arrival lost to recovery")
	traffic.remove(d)
	g.e_portals[OUT] = links
	g.e_shut[OUT] = g.e_len[OUT] - 12.0
	_check_portal_cycle(traffic, OUT, IN, FINISH)
	_check_edge_race(traffic, planner, OUT, IN, BACK, ONWARD)
	_check_edge_ghost(traffic, OUT, IN)
	_check_blocked_uturn(traffic, OUT, IN)
	g.e_shut[OUT] = shut
	cam.size = old_size
	traffic.free()
	print("traffic bodies: CH-07 map edge and roadworks, real portal cycle, two-racer legs/ranking, followed ghosts and a blocked U-turn retry")


## On the real graph Spokojna's portal can send a driver round the slip lanes back to its
## departure. Let it make the full circuit, turn round and drive onto the rerouted road.
func _check_portal_cycle(traffic: Traffic, out: int, inward: int, finish: int) -> void:
	var g := traffic.graph
	var car := Node3D.new()
	traffic.add_child(car)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.2), out, 0, g.e_shut[out] - 3.1)
	var baseline := g.distances_to(finish)
	traffic.race_to(d, finish, baseline)
	_edge_view(traffic, Vector3(9000.0, 0.0, 9000.0))
	var pair := Vector2i(out, inward)
	_edge_tick(traffic, d, 0.2)
	if d.edge != inward or not d.edge_visits.has(pair):
		problems.append("CH-07 cycle: the real first portal visit did not take place")
	g.clock += 100.0  # The same objective still owns the pair after a long delay.
	var returned := false
	var turned := false
	var detoured := false
	for i in 60 * 180:
		_edge_tick(traffic, d)
		returned = returned or (d.edge == out and d.edge_wait >= 0.0)
		turned = turned or (returned and d.back == Traffic.BACK_UTURN)
		detoured = detoured or (turned and d.edge != out and d.edge != inward and d.next_edge >= 0 and traffic.remaining(d) < INF)
		if returned and d.edge == inward and d.back == Traffic.BACK_NONE and not turned:
			problems.append("CH-07 cycle: racer jumped through the same departure/landing pair again")
			break
		if detoured or d.arrived or d.edge_failed:
			break
	if not returned or not turned or not detoured or not d.edge_exits.has(out) or d.route == baseline:
		problems.append("CH-07 cycle: racer did not return, reject the portal and physically take a reachable detour")
	var next_goal: int = g.e_b[d.edge]
	traffic.race_to(d, next_goal, g.distances_to(next_goal))
	if not d.edge_visits.is_empty():
		problems.append("CH-07 cycle: a new objective inherited the previous portal visits")
	traffic.remove(d)
	car.free()


## Another racer keeps driving while the boundary driver waits and retries a blocked U-turn.
## Both drive through two real legs and retain their earned order.
func _check_edge_race(traffic: Traffic, planner: RacePlanner, out: int, inward: int, rear: int, onward: int) -> void:
	var g := traffic.graph
	var race := RaceSession.new()
	race.setup(g, traffic, planner, null)
	race.course(PackedInt32Array([g.e_a[out], g.e_b[onward]]))
	traffic.turned_back.connect(race.turned_back)
	var car := Node3D.new()
	var peer := Node3D.new()
	traffic.add_child(car)
	traffic.add_child(peer)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.2), out, 0, g.e_shut[out] - 3.0)
	var other := traffic.add_node_driver(peer, d.size, rear, 0, g.e_s0[rear])
	var racer := race.add(d, "boundary", Ladder.DEFAULT_RACER, Vector2.ONE, {"cuts": false})
	var leader := race.add(other, "leader", Ladder.DEFAULT_RACER, Vector2.ONE, {"cuts": false})
	race.start(racer)
	race.start(leader)
	var blocker := traffic.add_police(inward, 0, g.e_len[out] - d.s)
	var left := INF
	var tried := false
	var backed := false
	var advanced := false
	for i in 60 * 65:
		_edge_view(traffic, d.pos)
		_edge_tick(traffic, d)
		traffic._drive(other, 1.0 / 60.0)
		race.advance(i / 60.0)
		if leader.home and not other.route.is_empty():
			# The live pack releases finishers to traffic so the line stays clear.
			traffic.stop_racing(other)
		race.plan_tick(false)
		race.rank(200.0)
		if i == 30:
			left = racer.left
			if d.edge_wait < 0.0 or race.place_of(racer.left) <= race.place_of(leader.left):
				problems.append("CH-07 race: the held racer gained a place over the leader")
		if i == 90 and (racer.leg != 0 or racer.home or racer.left != left):
			problems.append("CH-07 race: the boundary hold was credited with distance or a leg")
		tried = tried or d.back != Traffic.BACK_NONE
		if tried and blocker != null and d.back == Traffic.BACK_NONE:
			traffic.remove(blocker)
			blocker = null
			_edge_tick(traffic, d)
			if d.back != Traffic.BACK_NONE:
				problems.append("CH-07 race: a failed U-turn retried without backoff")
		backed = backed or d.back == Traffic.BACK_UTURN
		advanced = advanced or (backed and racer.leg > 0)
		if racer.home and leader.home:
			break
	if blocker != null:
		traffic.remove(blocker)
	if not tried or not backed or not advanced or not racer.home or not leader.home 			or leader.place >= racer.place or race.place_of(INF) <= racer.place or not d.edge_visits.is_empty():
		problems.append("CH-07 race: retry %s, U-turn %s, leg advance %s, home %s/%s, places %d/%d, visits %s" %
				[tried, backed, advanced, racer.home, leader.home, racer.place, leader.place, d.edge_visits])
	traffic.turned_back.disconnect(race.turned_back)
	traffic.remove(other)
	traffic.remove(d)
	peer.free()
	car.free()


## The ghost remains in the view it drives, including with the player's car on its own footprint.
## It must finish by driving, and also report a terminal failure when its only turn stays blocked.
func _check_edge_ghost(traffic: Traffic, out: int, inward: int) -> void:
	var g := traffic.graph
	var finish: int = g.e_a[out]
	for blocked in [false, true]:
		var d := traffic.add_ghost(out, 0, g.e_shut[out] - 3.0)
		traffic.race_to(d, finish, g.distances_to(finish))
		var blocker := traffic.add_police(inward, 0, g.e_len[out] - d.s) if blocked else null
		var turned := false
		var continuous := true
		for i in ceili((Traffic.EDGE_GIVE_UP + Traffic.EDGE_RETRY + 1.0) * 60.0):
			var before := d.pos
			_edge_view(traffic, before)
			traffic.player_on_road = true
			traffic.player_pos = before
			_edge_tick(traffic, d)
			turned = turned or d.back == Traffic.BACK_UTURN
			continuous = continuous and d.pos.distance_to(before) < 1.0
			if d.arrived or d.edge_failed:
				break
		if not continuous or not d.edge_visits.is_empty() or (blocked and (not d.edge_failed or d.arrived)) 				or (not blocked and (not turned or not d.arrived or d.edge_failed)):
			problems.append("CH-07 ghost: camera-followed %s did not complete safely" % ("blocked turn" if blocked else "U-turn"))
		if blocker != null:
			traffic.remove(blocker)
		traffic.remove(d)
	traffic.player_on_road = false


## A player enters the path after clearance. The driver waits, retreats and tries again.
func _check_blocked_uturn(traffic: Traffic, out: int, inward: int) -> void:
	var g := traffic.graph
	var car := Node3D.new()
	traffic.add_child(car)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.2), out, 0, g.e_shut[out] - 3.0)
	var finish: int = g.e_a[out]
	traffic.race_to(d, finish, g.distances_to(finish))
	_edge_view(traffic, d.pos)
	for i in 600:
		_edge_tick(traffic, d)
		if d.back == Traffic.BACK_UTURN and d.cu > 0.4:
			break
	if d.back != Traffic.BACK_UTURN or d.cu <= 0.4:
		problems.append("CH-07 U-turn: driver never entered a clear turn")
	else:
		var p := LaneGraph.bezier(d.conn, 0.65)
		var away := (p - d.conn[0]).normalized()
		p += 2.0 * away
		traffic.player_pos = Vector3(p.x, d.pos.y, p.y)
		traffic.player_on_road = true
		var stopped := d.cu
		_edge_tick(traffic, d, 1.0)
		if absf(d.cu - stopped) > 0.01 or d.v > 0.01:
			problems.append("CH-07 U-turn: driver moved into the player's sweep")
		var retreated := false
		var backed_off := false
		for i in 600:
			_edge_tick(traffic, d)
			retreated = retreated or (d.back == Traffic.BACK_UTURN_REVERSE and d.cu < stopped)
			if d.back == Traffic.BACK_ROOM and d.back_wait < 0.0:
				backed_off = true
				break
		if not retreated or not backed_off or d.edge != out:
			problems.append("CH-07 U-turn: watchdog did not retreat and pause off the sweep")
		traffic.player_on_road = false
		var turned := false
		for i in 1800:
			_edge_tick(traffic, d)
			turned = turned or d.edge == inward
			if d.arrived:
				break
		if not turned or not d.arrived:
			problems.append("CH-07 U-turn: driver never completed the retry after the player moved")
	traffic.remove(d)
	car.free()


func _edge_tick(traffic: Traffic, d: Traffic.Driver, seconds := 1.0 / 60.0) -> void:
	var frames := roundi(seconds * 60.0)
	for i in frames:
		traffic.graph.clock += 1.0 / 60.0
		traffic._drive(d, 1.0 / 60.0)


func _edge_view(traffic: Traffic, at: Vector3) -> void:
	traffic.cam.global_position = at + Vector3(0.0, 80.0, 60.0)
	traffic.cam.look_at(at)
	traffic._update_view()


## A three-lane road with two exits and a protected stop line farther along.
func _check_lane_reservations(map: Node3D, cam: Camera3D) -> void:
	var data := {"nodes": [0.0, 0.0, 240.0, 0.0, 420.0, 0.0, 240.0, -100.0], "scc": [1, 1, 1, 1],
		"ctrl": [], "poles": [], "portals": [], "edges": [
			{"a": 0, "b": 1, "p": [0.0, 0.0, 240.0, 0.0], "k": "primary", "n": 3,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 239.0},
			{"a": 1, "b": 2, "p": [240.0, 0.0, 420.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 179.0},
			{"a": 1, "b": 3, "p": [240.0, 0.0, 240.0, -100.0], "k": "primary", "n": 1,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 99.0},
		]}
	var g := LaneGraph.new(data, map, {"graph": data})
	g.e_stops[0] = PackedFloat32Array([108.0, 0.0, 0.0])
	g.ctrl_groups.append(2)
	g.ctrl_offset.append(0.0)
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.spawning = false
	var focus := Vector3(70.0, 0.0, 0.0)
	var moves: Manners.LaneMoves = traffic._lane_moves
	traffic.player_pos = Vector3(234.0, 0.0, 0.0)
	var cold := g._move_first.count(-1)
	moves.step(traffic)
	if g._move_first.count(-1) != cold - 1:
		problems.append("reservations: sliced warmup did not build exactly one of the nearby cold edges")
	moves.step(traffic)
	if g._move_first.count(-1) != cold - 2:
		problems.append("reservations: sliced warmup did not drain the next queued edge")
	traffic.player_pos = focus + Vector3(0.0, 0.0, 19.0)
	traffic.player_on_road = true
	_edge_view(traffic, focus)
	var a := _brake_driver(traffic, 65.0, 0)
	var b := _brake_driver(traffic, 65.0, 2)
	# Equal waiting times and priority. Invert both the request and driver order.
	for reverse: bool in [false, true]:
		if reverse:
			traffic._active.reverse()
		for d: Traffic.Driver in ([b, a] if reverse else [a, b]):
			traffic._change_lane_to(d, 1, Manners.MoveReason.BLOCKED)
		moves.step(traffic)
		if a.move_state != Manners.Move.SIGNAL_AND_CHECK or b.move_state != Manners.Move.FOLLOW or moves.owner_count != 1:
			problems.append("reservations: opposing requests did not give the middle gap to the same generation")
		if a.indicator != Traffic.Indicator.RIGHT or traffic.lane_free(0, 1, 63.0, 67.0, 0.0) \
				or not traffic.lane_free(0, 1, 210.0, 215.0, 0.0) or a.lane != 0:
			problems.append("reservations: signalling did not hold only the nearby gap with the source registered")
		traffic.teleport(a, 0, 0, 65.0)
		traffic.teleport(b, 0, 2, 65.0)
		if moves.owner_count != 0 or not traffic.lane_free(0, 1, 63.0, 67.0, 0.0):
			problems.append("reservations: teleport left a claim or its lane blocked")

	traffic.teleport(b, 0, 0, 73.0)
	b.blocked = 3.0
	traffic._change_lane_to(a, 1, Manners.MoveReason.BLOCKED)
	traffic._change_lane_to(b, 1, Manners.MoveReason.BLOCKED)
	moves.step(traffic)
	if b.move_reservation < 0 or a.move_reservation >= 0:
		problems.append("reservations: the vehicle waiting longer did not win a following gap conflict")
	traffic.park(b, 0, b.s, b.pos + Vector3(0.0, 0.0, 15.0), b.yaw)
	if b.move_reservation >= 0 or b.near_occupant < 0 or not traffic.lane_free(0, 1, 63.0, 80.0, 0.0):
		problems.append("reservations: parking did not replace the claim with an off-rail footprint")
	traffic.unpark(b, 0, 1, 42.0)
	traffic.teleport(a, 0, 0, 70.0)
	traffic._change_lane_to(a, 1, Manners.MoveReason.BLOCKED)
	moves.step(traffic)
	if a.move_state != Manners.Move.SIGNAL_AND_CHECK or b.near_occupant >= 0:
		problems.append("reservations: a clear gap was refused or unpark kept the parked footprint")
	b.v = 16.0
	traffic.graph.clock += 0.20
	moves.step(traffic)
	if a.move_state != Manners.Move.FOLLOW or a.indicator != Traffic.Indicator.OFF:
		problems.append("reservations: an accelerating target follower did not cancel signalling")
	traffic.teleport(a, 0, 0, 70.0)
	traffic.teleport(b, 0, 1, 70.0)
	traffic._change_lane_to(a, 1)  # a siren yield also reserves and signals first
	moves.step(traffic)
	if a.move_state != Manners.Move.FOLLOW:
		problems.append("reservations: a siren yield started into an occupied target")
	# The same follower has now gone past. Its old presence must not poison the gap.
	traffic.teleport(b, 0, 1, 101.0)
	traffic.teleport(a, 0, 0, 70.0)
	traffic._change_lane_to(a, 1, Manners.MoveReason.BLOCKED)
	moves.step(traffic)
	if a.move_state != Manners.Move.SIGNAL_AND_CHECK:
		problems.append("reservations: the passed car could not reserve the lane after the other car cleared")
	traffic.player_pos = Vector3(71.0, 0.0, g.lane_offset(0, 1))
	traffic.player_yaw = -PI * 0.5
	moves.step(traffic)
	if a.move_state != Manners.Move.FOLLOW or a.lane != 0:
		problems.append("reservations: the player's oriented footprint entering the target did not cancel signalling")
	traffic.remove(b)
	traffic.player_pos = focus + Vector3(0.0, 0.0, 19.0)

	# The narrow occupant traverses both lane centres before the first 0.25 s sample.
	traffic.teleport(a, 0, 0, 70.0)
	var right := _brake_driver(traffic, 70.0, 2)
	var bike := traffic.add_near_occupant(Vector3(71.0, 0.0, -10.0), Vector3(0.0, 0.0, 100.0), PI,
			Vector2(1.8, 0.45))
	traffic._change_lane_to(a, 1)
	traffic._change_lane_to(right, 1)
	moves.step(traffic)
	if a.move_state != Manners.Move.FOLLOW or right.move_state != Manners.Move.FOLLOW:
		problems.append("reservations: a narrow actor crossing between sweep samples was missed")
	traffic.remove_near_occupant(bike)
	traffic.remove(right)
	traffic.teleport(a, 0, 0, 104.0)
	traffic._change_lane_to(a, 1)
	moves.step(traffic)
	if a.move_state != Manners.Move.FOLLOW:
		problems.append("reservations: a stop-line interval was reserved")
	# A car already at its desired pace has room to cross before the line. A
	# constant 3 m/s² forecast covered the line and rejected this viable bypass.
	traffic.teleport(a, 0, 0, 72.0)
	a.v = 8.0
	a.speed_factor = a.v / g.e_speed[0]
	traffic._change_lane_to(a, 1, Manners.MoveReason.BLOCKED)
	moves.step(traffic)
	var line := a.s + g.next_restriction(0, 0, a.s).x
	if a.move_state != Manners.Move.SIGNAL_AND_CHECK or a.move_span.y >= line:
		problems.append("reservations: the at-pace bypass before the stop line was refused or reached the line")
	for i in 360:
		traffic._process(1.0 / 60.0)
		if a.move_reservation < 0:
			break
	if a.lane != 1 or a.move_reservation >= 0 or a.s + a.length * 0.5 >= line:
		problems.append("reservations: the at-pace bypass did not finish and clear its claim before the stop line")
	traffic.teleport(a, 0, 0, 70.0)
	a.speed_factor = 1.0
	g._turn_codes[0] = PackedStringArray(["T", "L", "T"])
	traffic._bind_next_lane(a, 1)
	traffic._change_lane_to(a, 1)
	moves.step(traffic)
	if a.move_state != Manners.Move.FOLLOW:
		problems.append("reservations: a lane arrow incompatible with the chosen exit was accepted")
	g._turn_codes.erase(0)
	g.bus_mask[0] = 2
	traffic.teleport(a, 0, 0, 70.0)
	traffic._change_lane_to(a, 1)
	moves.step(traffic)
	if a.move_state != Manners.Move.FOLLOW:
		problems.append("reservations: a car reserved a marked bus lane")
	var bus := traffic.add_bus(0, 0, 70.0)
	bus.visible = true
	bus.v = 5.0
	bus.v_cap = 5.0
	traffic._change_lane_to(bus, 1, Manners.MoveReason.BUS_STOP)
	moves.step(traffic)
	if bus.move_state != Manners.Move.SIGNAL_AND_CHECK:
		problems.append("reservations: a bus could not reserve its marked lane")
	for i in 180:
		traffic._process(1.0 / 60.0)
		if bus.move_progress > 0.10:
			break
	if bus.move_state != Manners.Move.CROSS or bus.lane != 0:
		problems.append("reservations: bus release fixture did not reach the first half of its arc")
	var kerb := bus.off_target
	traffic.let_go(bus)
	if bus.off_target != kerb or bus.move_state != Manners.Move.CROSS:
		problems.append("reservations: releasing a bus order reversed its committed steering")
	traffic.remove(bus)
	g.bus_mask[0] = 0

	traffic.teleport(a, 0, 0, 70.0)
	traffic._bind_next_lane(a, 2)
	a.run_red = true
	a.finish = 3
	a.route = g.distances_to(3)
	a.wrong_edge = a.edge
	var rng_state := traffic._rng.state
	traffic._change_lane_to(a, 1, Manners.MoveReason.BLOCKED)
	moves.step(traffic)
	var saw_tail := false
	var follower := Traffic.Driver.new()
	follower.edge = 0
	follower.lane = 0
	var bad_registration := false
	for i in 360:
		traffic._process(1.0 / 60.0)
		if a.reg != g.e_lane0[0] + a.lane or not traffic._lane_cars[a.reg].has(a) \
				or traffic._lane_cars[g.e_lane0[0] + (1 - a.lane)].has(a):
			bad_registration = true
		if a.lane == 1 and a.move_source_held:
			saw_tail = saw_tail or not traffic.lane_free(0, 0, a.s, a.s, 0.1)
		if a.lane == 1 and a.move_state == Manners.Move.FOLLOW:
			break
	if bad_registration or not saw_tail or a.lane != 1 or a.move_state != Manners.Move.FOLLOW \
			or not traffic.lane_free(0, 0, a.s, a.s, 0.1):
		problems.append("reservations: centre crossing or keeping and releasing the old lane's tail was incorrect")
	if a.next_edge != 2 or a.finish != 3 or not a.run_red or a.wrong_edge != 0 \
			or traffic._rng.state != rng_state or traffic.route_rerolls_from_lane_change != 0:
		problems.append("reservations: lane commit re-rolled route, destination, red permission or turn memory")

	traffic.teleport(a, 0, 0, 70.0)
	traffic._change_lane_to(a, 1)
	moves.step(traffic)
	for i in 100:
		traffic._process(1.0 / 60.0)
		if a.move_state == Manners.Move.CROSS:
			break
	if a.move_state != Manners.Move.CROSS:
		problems.append("reservations: release fixture failed to start a move")
	var generation := a.generation
	a.persistent = false
	traffic.remove(a)
	var reuse := traffic.add_car(0, 2, 72.0, 0, Color.WHITE)
	if reuse != a or reuse.generation == generation or reuse.move_reservation >= 0 \
			or reuse.indicator != Traffic.Indicator.OFF or moves.owner_count != 0:
		problems.append("reservations: a new generation inherited the released slot's move")
	_check_connector_claim(traffic, reuse, true, Manners.Move.FOLLOW)
	for racer: bool in [false, true]:
		_check_connector_claim(traffic, reuse, racer, Manners.Move.CROSS)
		_check_connector_claim(traffic, reuse, racer, Manners.Move.DISPLACED)
	_check_smooth_move(traffic, reuse, focus)
	traffic.queue_free()
	await process_frame
	await _check_smooth_merge(map, cam)


## The actual town drive step observes lead time and trajectory on every update.
func _check_smooth_move(traffic: Traffic, d: Traffic.Driver, focus: Vector3) -> void:
	var g := traffic.graph
	var moves: Manners.LaneMoves = traffic._lane_moves
	var dt := 1.0 / 60.0
	traffic.player_pos = Vector3(212.0, 0.0, 19.0)
	_edge_view(traffic, Vector3(212.0, 0.0, 0.0))
	traffic.teleport(d, 0, 0, 209.0)
	d.v = 10.0
	traffic._change_lane_to(d, 1)
	moves.step(traffic)
	if d.move_state != Manners.Move.FOLLOW or d.indicator != Traffic.Indicator.OFF:
		problems.append("smooth move: projected nose entered a junction approach")
	traffic.player_pos = Vector3(10.0, 0.0, 19.0)
	_edge_view(traffic, Vector3(10.0, 0.0, 0.0))
	traffic.teleport(d, 0, 0, g.e_s0[0] + 5.0)
	traffic._change_lane_to(d, 1)
	moves.step(traffic)
	if d.move_state != Manners.Move.FOLLOW or d.indicator != Traffic.Indicator.OFF:
		problems.append("smooth move: the rear was still inside the departure buffer")

	traffic.player_pos = focus + Vector3(0.0, 0.0, 19.0)
	_edge_view(traffic, focus)
	traffic.teleport(d, 0, 0, 43.0)
	d.v = 5.0
	d.v_cap = 5.0
	traffic._change_lane_to(d, 1, Manners.MoveReason.BLOCKED)
	moves.step(traffic)
	var first_side := false
	var paused := false
	var protected := false
	var first_lamp := g.clock if d.indicator != Traffic.Indicator.OFF else INF
	for i in 360:
		var s := d.s
		var off := d.off
		traffic._process(dt)
		var lateral := absf(d.off - off)
		if lateral > 0.000001:
			if not first_side and (g.clock - first_lamp < Manners.SIGNAL_LEAD[d.temperament] - 0.001 \
					or d.indicator == Traffic.Indicator.OFF):
				problems.append("smooth move: lateral motion began before the signal lead")
			first_side = true
			if lateral > 2.6 * dt + 0.0001 or d.s <= s:
				problems.append("smooth move: stationary slide or a step above the lateral speed cap")
				break
		if not paused and d.move_progress > 0.15:
			paused = true
			d.held = true
			d.v = 0.0
			off = d.off
			s = d.s
			for j in 5:
				traffic._process(dt)
			d.held = false
			if d.off != off or d.s != s:
				problems.append("smooth move: an already committed car continued sideways while held")
		if not protected and d.move_progress > 0.25:
			protected = true
			var end := g.e_s1[0]
			g.e_s1[0] = d.s + d.length * 0.5 + 6.0
			off = d.off
			traffic._process(dt)
			g.e_s1[0] = end
			if d.off != off:
				problems.append("smooth move: an already committed car crossed a newly prohibited box")
			var source_player := g.point_at(0, d.s + 8.0, d.move_from_off)
			traffic.player_pos = Vector3(source_player.x, 0.0, source_player.y)
			traffic.player_yaw = -PI * 0.5
			moves._offer_return(traffic, d)
			traffic.player_pos = focus + Vector3(0.0, 0.0, 19.0)
			if d.move_state != Manners.Move.CROSS:
				problems.append("smooth move: returning to the source treated the standing player as clear")
		if d.move_state == Manners.Move.FOLLOW:
			break
	if not first_side or not paused or not protected or d.lane != 1 or d.move_state != Manners.Move.FOLLOW:
		problems.append("smooth move: the stationary and box fixture did not finish after both cleared")

	traffic.teleport(d, 0, 0, 43.0)
	d.v = 5.0
	traffic._change_lane_to(d, 1, Manners.MoveReason.BLOCKED)
	moves.step(traffic)
	for i in 180:
		traffic._process(dt)
		if d.move_progress > 0.47:
			break
	# Park the player's footprint just clear of the front of the crossing body.
	# Keep it across the target while the driver brakes or finds a clear return.
	var player_s := d.s + (d.length + Traffic.PLAYER_LONG) * 0.5 + 0.3
	var player_off := g.lane_offset(0, 1)
	var p := g.point_at(0, player_s, player_off)
	traffic.player_pos = Vector3(p.x, 0.0, p.y)
	traffic.player_yaw = -PI * 0.5
	var clear := true
	for i in 180:
		traffic._process(dt)
		if absf(d.s - player_s) < (d.length + Traffic.PLAYER_LONG) * 0.5 \
				and absf(d.off - player_off) < (d.size.x + Traffic.PLAYER_WIDE) * 0.5:
			clear = false
			break
	if not clear or d.s > player_s and d.lane == 1:
		problems.append("smooth move: committed corridor advanced through the player's footprint")


## An S5m lane ending feeds the same adjacent reservation while keeping its exit.
func _check_smooth_merge(map: Node3D, cam: Camera3D) -> void:
	var data := {"nodes": [0, 0, 200, 0, 400, 0], "scc": [1, 1, 1], "ctrl": [], "edges": [
		{"a": 0, "b": 1, "p": [0, 0, 200, 0], "k": "secondary", "name": "Test", "n": 3,
			"lw": 3.0, "o": 0.0, "s0": 2.0, "s1": 198.0, "v": 10.0},
		{"a": 1, "b": 2, "p": [200, 0, 400, 0], "k": "secondary", "name": "Test", "n": 2,
			"lw": 3.0, "o": 0.0, "s0": 2.0, "s1": 198.0, "v": 10.0},
	]}
	var g := LaneGraph.new(data, map, {"graph": data})
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.spawning = false
	traffic.player_pos = Vector3(155.0, 0.0, 18.0)
	traffic.player_on_road = true
	_edge_view(traffic, Vector3(155.0, 0.0, 0.0))
	var d := _brake_driver(traffic, 137.0, 2)
	d.v = 7.0
	d.v_cap = 7.0
	traffic._bind_next_lane(d, 1)
	var saw_signal := false
	for i in 360:
		traffic._process(1.0 / 60.0)
		saw_signal = saw_signal or (d.move_reason == Manners.MoveReason.MERGE \
				and d.move_state == Manners.Move.SIGNAL_AND_CHECK and d.indicator == Traffic.Indicator.LEFT)
		if d.lane == 1 and d.move_state == Manners.Move.FOLLOW:
			break
	if not saw_signal or d.edge != 0 or d.in_conn or d.lane != 1 or d.next_edge != 1 or d.next_lane != 1:
		problems.append("smooth merge: the ending lane failed to signal and merge before its existing exit")
	traffic.queue_free()
	await process_frame


enum OvertakeCase {
	TAXI, LEARNER, BUS, FAST_REAR, CONTEST, TURN, ARROWS, RED, BOUNDARY, PLAYER, BUS_STOP, STRAIGHT,
	SEAM, REAL_BOX, MOVING_TARGET_LEAD, BRAKING_TARGET_LEAD, PLAYER_OPENING, PLAYER_CLOSING, BALANCE, CULL,
}


## Exercise the town policy through the normal drive loop on real roads and Testowa.
func _check_overtakes(warsaw: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	var gd := {"nodes": [0, 0, 250, 0, 850, 0, 250, -200], "scc": [1, 1, 1, 1], "ctrl": [],
		"edges": [
			{"a": 0, "b": 1, "p": [0, 0, 250, 0], "k": "primary", "n": 2, "lw": 3.25, "o": 1.625,
				"v": 13.9, "s0": 2.0, "s1": 248.0, "name": "Testowa"},
			{"a": 1, "b": 2, "p": [250, 0, 850, 0], "k": "primary", "n": 2, "lw": 3.25, "o": 1.625,
				"v": 13.9, "s0": 2.0, "s1": 598.0, "name": "Testowa"},
			{"a": 1, "b": 3, "p": [250, 0, 250, -200], "k": "primary", "n": 2, "lw": 3.25, "o": 1.625,
				"v": 13.9, "s0": 2.0, "s1": 198.0, "name": "Boczna"},
		]}
	var testowa := LaneGraph.new(gd, map)
	var split_data := gd.duplicate(true)
	var split_edges: Array = split_data["edges"]
	split_edges.pop_back()
	var split := LaneGraph.new(split_data, map)
	testowa.ctrl_groups.append(2)
	testowa.ctrl_offset.append(0.0)
	var clear_trials := 0
	var passed := 0
	var return_trials := 0
	var returned := 0
	for fixture: OvertakeCase in OvertakeCase.values():
		var real := fixture == OvertakeCase.TAXI or fixture == OvertakeCase.ARROWS
		var g := warsaw if real else split if fixture == OvertakeCase.SEAM else testowa
		var old_clock := g.clock
		g.clock = LaneGraph.GREEN_TIME + LaneGraph.AMBER_TIME + 1.0 if fixture == OvertakeCase.RED else 0.0
		var edge := 1793 if fixture == OvertakeCase.TAXI else (4965 if fixture == OvertakeCase.ARROWS else 0)
		var home := 1
		var start := 42.0 if fixture != OvertakeCase.STRAIGHT and fixture != OvertakeCase.TURN else 145.0
		if fixture == OvertakeCase.SEAM or fixture == OvertakeCase.REAL_BOX:
			start = 215.0
		var traffic := _living_traffic()
		root.add_child(traffic)
		traffic.set_process(false)
		traffic.set_physics_process(false)
		await traffic.setup(g, map, cam, {})
		traffic.spawning = false
		var d := _overtake_taxi(traffic, edge, home, start) if fixture == OvertakeCase.TAXI else _brake_driver(traffic, start, home, edge)
		if d == null:
			problems.append("overtake taxi: seeded spawn never produced an ordinary taxi")
			traffic.queue_free()
			await process_frame
			continue
		d.temperament = Manners.Temperament.IMPATIENT
		d.manner_headway = float(Manners.HEADWAY[d.temperament])
		d.speed_factor = 1.20
		d.v = 11.0
		var moving_player := fixture in [OvertakeCase.PLAYER_OPENING, OvertakeCase.PLAYER_CLOSING]
		var balancing := fixture == OvertakeCase.BALANCE
		if moving_player:
			d.v = 7.0
		elif balancing:
			traffic.teleport(d, edge, 0, start)
		var lead: Traffic.Driver
		if fixture == OvertakeCase.BUS or fixture == OvertakeCase.BUS_STOP:
			lead = traffic.add_bus(edge, home, start + 26.0)
			if fixture == OvertakeCase.BUS_STOP:
				traffic.send_to_stop(lead, edge, lead.s + lead.length * 0.5, g.distances_to(g.e_b[edge]), INF, 0.0)
				lead.halting = true
		else:
			var dress := Traffic.DRESS_ELKA if fixture == OvertakeCase.LEARNER else Traffic.DRESS_NONE
			lead = traffic.add_car(edge, home, start + 18.0, 0, Color.WHITE, dress)
		lead.speed_factor = Traffic.ELKA_PACE if fixture == OvertakeCase.LEARNER else 0.80
		if fixture == OvertakeCase.BUS:
			lead.speed_factor = 0.72
		lead.v = g.e_speed[edge] * lead.speed_factor if fixture != OvertakeCase.BUS_STOP else 0.0
		if moving_player:
			lead.speed_factor = 6.5 / g.e_speed[edge]
			lead.v = 6.5
		elif balancing:
			traffic.remove(lead)
		if not real:
			traffic._bind_next_lane(d, 1)
			if fixture != OvertakeCase.BUS_STOP and not balancing:
				traffic._bind_next_lane(lead, 1)
		if fixture == OvertakeCase.STRAIGHT or fixture == OvertakeCase.TURN:
			# The driver has to cross the connector with a live objective.
			lead.speed_factor = 0.85
			lead.v = g.e_speed[edge] * lead.speed_factor
			traffic._bind_next_lane(d, 1)
			traffic._bind_next_lane(lead, 1)
		var exit := d.next_edge
		if fixture == OvertakeCase.ARROWS:
			exit = 260  # straight on Marszałkowska, with a right-only kerb lane
			traffic._bind_next_lane(d, exit)
			traffic._bind_next_lane(lead, exit)
			var queue_head := _brake_driver(traffic, lead.s + 22.0, home, edge)
			queue_head.speed_factor = lead.speed_factor
			queue_head.v = lead.v
			traffic._bind_next_lane(queue_head, exit)
			if not g.lane_allows(edge, home, exit) or g.lane_allows(edge, home + 1, exit):
				problems.append("overtake arrows: fixture lost the through lane or its right-only neighbour")
		if fixture == OvertakeCase.RED:
			g.e_stops[0] = PackedFloat32Array([86.0, 0.0, 0.0])
			if g.light(0, 0) != LaneGraph.RED:
				problems.append("overtake red: fixture did not begin at a red signal")
		var rear: Traffic.Driver
		if fixture == OvertakeCase.FAST_REAR:
			rear = _brake_driver(traffic, start - 21.0, home - 1)
			rear.speed_factor = 1.35
			rear.v = 17.0
		elif balancing:
			rear = _brake_driver(traffic, start - 28.0, home)
			rear.speed_factor = 0.75
			rear.v = 10.0
			traffic._bind_next_lane(rear, exit)
		var target_lead: Traffic.Driver
		if fixture in [OvertakeCase.MOVING_TARGET_LEAD, OvertakeCase.BRAKING_TARGET_LEAD]:
			target_lead = _brake_driver(traffic, start + 28.0, home - 1)
			target_lead.v_cap = 14.7
			target_lead.v = target_lead.v_cap
			traffic._bind_next_lane(target_lead, exit)
		var bike := -1
		var bike_s := start + 1.0
		var boundary := (g.lane_offset(edge, home) + g.lane_offset(edge, home - 1)) * 0.5 - 0.3
		if fixture == OvertakeCase.BOUNDARY:
			bike = traffic.add_near_occupant(Vector3(bike_s, 0.0, boundary), Vector3(d.v, 0.0, 0.0),
					-PI * 0.5, Vector2(1.8, 0.45))
		traffic.player_on_road = true
		var census := TrafficCensus.new(traffic)
		traffic.census_reservation = census.reservation_accepted
		traffic.census_move_start = census.move_started
		traffic.census_move_step = census.move_step
		traffic.census_move_completed = census.move_completed
		traffic.census_overtake = census.overtake_event
		traffic.census_overtake_look = census.overtake_look
		traffic.census_overtake_admission = census.overtake_admission
		traffic.census_overtake_sweep = census.overtake_sweep
		traffic.census_overtake_brake = census.overtake_brake
		var rows: Array[Dictionary] = []
		census.window_ready.connect(func(row: Dictionary) -> void: rows.append(row))
		var label := String(OvertakeCase.find_key(fixture)).to_lower()
		if fixture == OvertakeCase.CONTEST:
			_check_overtake_contention(traffic, d, lead)
			traffic.queue_free()
			await process_frame
			continue
		var legal_exit := true
		var kept_at_join := false
		var dropped_turn := false
		var leader_changed_exit := false
		var saw_early_return := false
		var last_settled := INF
		var abrupt_settle := false
		var crossed_seam := false
		var crossed_box := false
		var conditional_signal := false
		var player_s := start + 4.5
		var player_speed := 7.5
		var signal_with_old_veto := false
		var no_player_contact := true
		var checked_cull := false
		for frame in 24 * 60:
			var side := g.direction(d.edge, minf(d.s, g.e_len[d.edge])).orthogonal()
			traffic.player_pos = d.pos + Vector3(side.x, 0.0, side.y) * 18.0
			if fixture == OvertakeCase.PLAYER or fixture == OvertakeCase.ARROWS:
				var p := g.point_at(edge, d.s + 2.0, g.lane_offset(edge, home - 1))
				var heading := g.direction(edge, d.s)
				traffic.player_pos = Vector3(p.x, 0.0, p.y)
				traffic.player_yaw = atan2(-heading.x, -heading.y)
				traffic.player_vel = Vector3(heading.x, 0.0, heading.y) * d.v
			elif moving_player:
				if fixture == OvertakeCase.PLAYER_CLOSING and signal_with_old_veto:
					player_speed = maxf(2.0, player_speed - 6.0 / 60.0)
				elif fixture == OvertakeCase.PLAYER_OPENING and d.lane != home:
					player_speed = minf(15.0, player_speed + 2.0 / 60.0)
				player_s += player_speed / 60.0
				traffic.player_pos = Vector3(player_s, 0.0, g.lane_offset(edge, home - 1))
				traffic.player_yaw = -PI * 0.5
				traffic.player_vel = Vector3(player_speed, 0.0, 0.0)
			if bike >= 0:
				traffic.update_near_occupant(bike, Vector3(bike_s, 0.0, boundary), Vector3(d.v, 0.0, 0.0),
						-PI * 0.5, Vector2(1.8, 0.45))
				bike_s += d.v / 60.0
			_edge_view(traffic, d.pos)
			var was_crossing := d.move_state == Manners.Move.CROSS
			var previous_edge := d.edge
			var generation := d.move_generation
			var previous_progress := d.move_progress
			var old_pos := d.pos
			var speed := d.v
			traffic._process(1.0 / 60.0)
			if fixture == OvertakeCase.CULL and not checked_cull and d.move_state == Manners.Move.CROSS and d.move_progress > 0.0:
				checked_cull = true
				_edge_view(traffic, d.pos + Vector3(0.0, 0.0, 180.0))
				d.visible = false
				traffic._target_at = traffic.view_centre
				traffic._target = 0
				traffic._manage()
				if not d.active or d.move_state != Manners.Move.CROSS:
					problems.append("overtake cull: turning the camera away retired a crossing driver")
					break
			if moving_player:
				no_player_contact = no_player_contact and not Manners.LaneMoves.player_body_contact(traffic, d)
				if not signal_with_old_veto and d.move_state == Manners.Move.SIGNAL_AND_CHECK:
					var signal_left := d.move_started_at - g.clock
					var horizon := signal_left + d.move_duration
					var front := d.move_span.y - Manners.LaneMoves._nose(d)
					signal_with_old_veto = not traffic._lane_moves.non_lane_clear(traffic, d, d.move_to_off,
							signal_left, d.move_duration, horizon, true, front)
			if target_lead != null and not conditional_signal and d.move_state == Manners.Move.SIGNAL_AND_CHECK:
				var horizon := d.move_started_at - g.clock + d.move_duration
				var front := d.move_span.y - Manners.LaneMoves._nose(d)
				# The full forecast would veto this signal. The real gap must pass
				# that same forecast once the signal has finished.
				conditional_signal = traffic._lane_moves._target_room(traffic, d, home - 1, horizon, front) <= 0.0
				if fixture == OvertakeCase.BRAKING_TARGET_LEAD:
					target_lead.v = 0.0
					target_lead.held = true
			if balancing and not conditional_signal and d.move_state == Manners.Move.SIGNAL_AND_CHECK:
				var horizon := d.move_started_at - g.clock + d.move_duration
				var front := d.move_span.y - Manners.LaneMoves._nose(d)
				conditional_signal = traffic._lane_moves._target_room(traffic, d, home, horizon, front) <= 0.0
			if previous_edge == 0 and d.edge == 1 and was_crossing:
				crossed_seam = d.move_generation == generation and d.move_state == Manners.Move.CROSS \
						and d.move_progress > previous_progress and d.pos.distance_to(old_pos) < 0.45 \
						and d.move_before == Vector3i(0, home, home - 1)
			if d.edge == 0 and d.move_reservation >= 0:
				crossed_box = crossed_box or d.move_span.y >= g.town_approach_end(0, maxi(d.move_from_lane, d.move_to_lane), d.v)
			if fixture == OvertakeCase.TURN and not leader_changed_exit and d.move_state == Manners.Move.CROSS:
				traffic._bind_next_lane(lead, 2)
				leader_changed_exit = true
			census.advance(1.0 / 60.0)
			if was_crossing and d.move_state == Manners.Move.FOLLOW and speed - d.v > 1.0:
				abrupt_settle = true
			legal_exit = legal_exit and (d.edge != edge or d.next_edge == exit)
			kept_at_join = kept_at_join or (d.edge == 1 and d.ovt_leader_id != 0 and d.ovt_home_lane == home)
			dropped_turn = dropped_turn or (lead.in_conn and lead.next_edge == 2 and d.ovt_leader_id == 0)
			if d.move_state == Manners.Move.FOLLOW and d.lane == home - 1 and last_settled == INF:
				last_settled = g.clock
			if d.move_state == Manners.Move.SIGNAL_AND_CHECK and d.move_reason == Manners.MoveReason.RETURN:
				saw_early_return = saw_early_return or g.clock < last_settled + Manners.OVT_SETTLED_SECONDS
			if fixture == OvertakeCase.FAST_REAR and (rear.s > d.s or frame == 3 * 60):
				break
			if fixture in [OvertakeCase.ARROWS, OvertakeCase.RED, OvertakeCase.BOUNDARY, OvertakeCase.PLAYER] and frame == 4 * 60:
				break
			if fixture == OvertakeCase.BRAKING_TARGET_LEAD and frame == 5 * 60:
				break
			if fixture == OvertakeCase.PLAYER_CLOSING and signal_with_old_veto and d.move_state == Manners.Move.FOLLOW:
				break
		census.finish()
		var row := rows[0]
		print("overtake fixture %s: opportunities %d, accepted %d, passed %d, returns %d/%d" % [
				label, row["overtake_opportunities"], row["accepted_overtakes"], row["town_overtakes"],
				row["safe_returns"], row["return_opportunities"]])
		if not legal_exit or saw_early_return or abrupt_settle or row["overtake_follower_brakes_below_minus_4"] != 0 \
				or row["route_rerolls_from_lane_change"] != 0 or row["immediate_lane_reversals"] != 0 \
				or row["lane_move_player_contacts"] != 0 or not no_player_contact:
			problems.append("overtake %s: exit kept %s, early return %s, abrupt settle %s, hard follower brakes %d, "
					% [label, legal_exit, saw_early_return, abrupt_settle, row["overtake_follower_brakes_below_minus_4"]]
					+ "rerolls %d, reversals %d, player clear %s" % [row["route_rerolls_from_lane_change"],
						row["immediate_lane_reversals"], no_player_contact and row["lane_move_player_contacts"] == 0])
		if moving_player and not signal_with_old_veto:
			problems.append("overtake %s: no signal on a gap the uncapped sweep would veto" % label)
		if fixture == OvertakeCase.PLAYER_CLOSING:
			var player_veto := false
			for veto: Dictionary in row["overtake_sweep_rejections"]:
				player_veto = player_veto or (veto["blocker"] == "player" and veto["during_signal"])
			if not player_veto or row["ordinary_move_starts"] != 0:
				problems.append("overtake player closing: the moving player must veto the signalled crossing")
		if fixture == OvertakeCase.PLAYER_OPENING and row["town_overtakes_in_view"] != 1:
			problems.append("overtake player opening: the pass did not finish in view")
		if balancing and (not conditional_signal or row["completed_ordinary_lane_changes_in_view"] != 1):
			problems.append("lane balance: the clear right lane must signal under the rolling forecast and settle in view")
		if fixture == OvertakeCase.SEAM and (not crossed_seam or row["accepted_overtakes"] < 1
				or row["accepted_moves_crossing_protected_intervals"] != 0 or row["junction_box_lateral_moves"] != 0 or row["stale_reservations"] != 0):
			problems.append("overtake seam: crossing failed to carry a live, legal reservation and continuous progress")
		if fixture == OvertakeCase.REAL_BOX and (crossed_box or crossed_seam):
			problems.append("overtake real box: a passing reservation reached the protected junction margin")
		if target_lead != null:
			var funnel: Dictionary = row["overtake_funnel"]
			var expected := int(fixture == OvertakeCase.MOVING_TARGET_LEAD)
			if not conditional_signal or funnel["accepted"] != expected:
				problems.append("overtake %s: the conditional signal or its commitment check failed" % label)
		if fixture in [OvertakeCase.TAXI, OvertakeCase.LEARNER, OvertakeCase.BUS, OvertakeCase.BUS_STOP,
				OvertakeCase.STRAIGHT, OvertakeCase.SEAM, OvertakeCase.MOVING_TARGET_LEAD, OvertakeCase.PLAYER_OPENING,
				OvertakeCase.CULL]:
			clear_trials += 1
			passed += int(row["town_overtakes"] == 1)
			return_trials += int(row["return_opportunities"])
			returned += int(row["safe_returns"])
		elif fixture == OvertakeCase.TURN:
			if row["accepted_overtakes"] != 1 or not dropped_turn or row["safe_returns"] != 0:
				problems.append("overtake turn: the abandoned objective survived the leader's turn")
		elif fixture not in [OvertakeCase.REAL_BOX, OvertakeCase.BRAKING_TARGET_LEAD, OvertakeCase.PLAYER_CLOSING] \
				and row["accepted_overtakes"] != 0:
			problems.append("overtake %s: an unsafe or illegal passing gap was accepted" % label)
		if fixture == OvertakeCase.STRAIGHT and not kept_at_join:
			problems.append("overtake straight: the objective did not survive a compatible lane link")
		if fixture == OvertakeCase.CULL and not checked_cull:
			problems.append("overtake cull: the fixture never reached a live crossing")
		if fixture in [OvertakeCase.LEARNER, OvertakeCase.BUS]:
			var funnel: Dictionary = row["overtake_funnel"]
			if funnel["eligible"] <= 0 or funnel["permitted_lane"] <= 0 or funnel["accepted"] != 1:
				problems.append("overtake %s: the diagnostic funnel missed the accepted moving pass" % label)
		if fixture == OvertakeCase.BUS and (lead.move_reason == Manners.MoveReason.OVERTAKE or lead.length != 18.0):
			problems.append("overtake bus: the fixture lost the articulated bus or made it an overtaker")
		if bike >= 0:
			traffic.remove_near_occupant(bike)
		g.e_stops[edge] = PackedFloat32Array() if fixture == OvertakeCase.RED else g.e_stops[edge]
		g.clock = old_clock
		traffic.queue_free()
		await process_frame
	print("overtake fixtures: clear passes %d/%d, safe returns %d/%d" % [passed, clear_trials, returned, return_trials])
	if passed < 0.90 * clear_trials or return_trials == 0 or returned < 0.75 * return_trials:
		problems.append("overtake fixtures: clear-pass or safe-return gate missed")


## Use a real ambient spawn so the taxi keeps its own slot, profile and dimensions.
func _overtake_taxi(traffic: Traffic, edge: int, home: int, s: float) -> Traffic.Driver:
	traffic._slot_e = PackedInt32Array([edge])
	traffic._slot_s = PackedFloat32Array([s])
	traffic._slot_sum = PackedFloat32Array([1.0])
	traffic._rng.seed = 17
	for attempt in 64:
		if not traffic._try_spawn(true):
			continue
		var d := traffic.drivers().back() as Traffic.Driver
		if d.kind == Traffic.Kind.TAXI and d.manner_profile:
			traffic.teleport(d, edge, home, s)
			return d
		traffic.remove(d)
	return null


## Submit two qualifying observations from one snapshot and check that only one
## claimant gets the corridor, regardless of their insertion order.
func _check_overtake_contention(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver) -> void:
	var follower := _brake_driver(traffic, d.s - 8.0, d.lane)
	follower.temperament = d.temperament
	follower.speed_factor = d.speed_factor
	follower.v = d.v
	lead.v = 6.0
	var g := traffic.graph
	g.warm_road_rules(d.edge)
	_edge_view(traffic, d.pos)
	var moves: Manners.LaneMoves = traffic._lane_moves
	var slow_gap := lead.s - d.s - (lead.length + d.length) * 0.5
	traffic.player_pos = d.pos + Vector3(0.0, 0.0, 65.0)
	lead.v = 15.6
	moves.consider_overtake(traffic, d, lead, slow_gap, 16.0, true)
	var observed_at := d.slow_leader_since
	g.clock += float(Manners.OVT_OBSERVE[d.temperament]) + Manners.OVT_LOOK_INTERVAL
	lead.v = 6.0
	moves.consider_overtake(traffic, d, lead, slow_gap, 16.0, true)
	if d.move_request >= 0:
		problems.append("overtake observation: a moving pass was requested outside the admission radius")
	traffic.player_pos = d.pos + Vector3(0.0, 0.0, 18.0)
	g.clock += Manners.OVT_LOOK_INTERVAL + 0.01
	moves.consider_overtake(traffic, d, lead, slow_gap, 16.0, true)
	if d.move_request < 0 or d.slow_leader_since != observed_at:
		problems.append("overtake observation: entering range with enough advantage restarted the same leader's timer")
	moves.detach(d)
	for car: Traffic.Driver in [follower, d]:
		car.slow_leader_generation = lead.generation
		car.slow_leader_since = g.clock - 2.0
		car.ovt_check_at = g.clock
		var gap := lead.s - car.s - (lead.length + car.length) * 0.5
		moves.consider_overtake(traffic, car, lead, gap, 16.0, true)
	if moves.request_count != 2:
		problems.append("overtake contention: the two drivers did not request the same lead's gap")
	moves.step(traffic)
	if moves.owner_count != 1 or d.move_reservation < 0 or follower.move_reservation >= 0:
		problems.append("overtake contention: the shared gap did not get one deterministic owner")


## Exercise queued, crossing and recentering claims at the handoff to the connector.
func _check_connector_claim(traffic: Traffic, d: Traffic.Driver, racer: bool, state: Manners.Move) -> void:
	var g := traffic.graph
	var station := g.e_s1[0] - 40.0
	traffic.stop_racing(d)
	traffic.teleport(d, 0, 0, station)
	traffic.player_pos = Vector3(station, 0.0, 19.0)
	_edge_view(traffic, Vector3(station, 0.0, 0.0))
	d.visible = true
	if racer:
		var plan := RacePlanner.new(g).plan(2, {}, 15.0)
		traffic.race_to(d, 2, g.distances_to(2), plan)
	else:
		traffic.turn_next(d, 1)
	var label := "%s/%s" % ["racer" if racer else "town", Manners.Move.keys()[state]]
	var census := TrafficCensus.new(traffic)
	var rows: Array[Dictionary] = []
	census.window_ready.connect(func(row: Dictionary) -> void: rows.append(row))
	if not traffic._lane_moves.request(traffic, d, Manners.MoveReason.BLOCKED, 1, 4.0) \
			or d.move_request < 0 or (racer and (d.commit == null or d.commit.locked)):
		problems.append("reservations: %s could not queue its approach move" % label)
		return
	if state != Manners.Move.FOLLOW:
		traffic._lane_moves.step(traffic)
		if d.move_state != Manners.Move.SIGNAL_AND_CHECK or d.move_reservation < 0:
			problems.append("reservations: %s could not start its crossing" % label)
			return
		d.move_state = Manners.Move.CROSS
		d.off_target = d.move_to_off
		d.off = lerpf(d.move_from_off, d.move_to_off, 0.6)
		traffic._commit_lane(d, d.move_to_lane, false)
		if state == Manners.Move.DISPLACED:
			traffic._lane_moves.interrupt(traffic, d, true)
	else:
		d.s = g.e_s1[0] - 9.0
		d.ls = d.s
		d.v = 8.0
		traffic._place(d)
		traffic._drive(d, 1.0 / 60.0)
		if not d.commit.locked or d.in_conn or d.move_request < 0:
			problems.append("reservations: approach lock cancelled the lane request")
			return
	d.s = g.e_s1[0]
	d.ls = d.s
	d.v = 8.0
	traffic._place(d)
	traffic._drive(d, 1.0 / 60.0)
	# (A crossing car is held inside its reserved stretch, which this fixture put it beyond: it
	# waits that one step. The others must keep rolling.)
	var stopped := d.v <= 0.0 and state != Manners.Move.CROSS
	if not d.in_conn or stopped or d.move_request >= 0 or d.move_reservation >= 0:
		problems.append("reservations: %s stopped or carried a lane claim into the connector (connector %s, %.1f m/s, request %d, claim %d, edge %d, seam %s)" % [label, d.in_conn, d.v, d.move_request, d.move_reservation, d.edge, d.move_after])
	traffic._lane_moves.step(traffic)
	census.advance(TrafficCensus.SAMPLE_SECONDS)
	census.finish()
	if rows.size() != 1 or rows[0]["stale_reservations"] != 0:
		problems.append("reservations: %s connector handoff left stale claims" % label)


## Twelve closer cars under a viaduct must leave a collider for the car on the player's deck.
func _stacked_roads(traffic: Traffic) -> void:
	traffic.player_on_road = true
	traffic.player_pos = Vector3(AT.x, 6.0, AT.y)
	traffic.drivers().clear()
	for lane in 4:
		for row in 3:
			var below := Traffic.Driver.new()
			below.pos = Vector3(AT.x + (lane - 1.5) * 3.2, 0.0, AT.y + (row - 1) * 5.0)
			traffic.drivers().append(below)
	var beside := Traffic.Driver.new()
	beside.pos = traffic.player_pos + Vector3(0.0, 0.0, 8.0)
	traffic.drivers().append(beside)
	traffic._bodies_step(0.0)
	if not traffic._body_driver.has(beside):
		problems.append("D05 twelve cars below the viaduct took every collider from the car on the deck")


## Put isolated drivers on a straight approach so their braking and available room can be measured.
## Keep the gap behind blocked until the ladder starts, then open the other lane.
func _check_racer_recovery(g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.spawning = false
	var edge := 193 # Leona Kruczkowskiego
	var dt := 1.0 / 60.0
	var car := Node3D.new()
	traffic.add_child(car)
	for rear_s: float in [32.9, 25.0]:
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edge, 0, 40.0)
		d.race_accel = 4.0
		traffic.race_to(d, g.e_b[edge], g.distances_to(g.e_b[edge]))
		_edge_view(traffic, d.pos)
		traffic.player_on_road = true
		traffic.player_pos = d.pos + Vector3(0, 0, -25)
		d.visible = true
		var lead := traffic.add_car(edge, 0, 46.0, 0, Color.WHITE)
		var rear := traffic.add_car(edge, 0, rear_s, 0, Color.WHITE)
		var side := traffic.add_car(edge, 1, 40.0, 0, Color.WHITE)
		var horn := [0]
		var listen := func(driver: Traffic.Driver) -> void:
			if driver == d:
				horn[0] += 1
		traffic.obstruction_horn.connect(listen)
		var reverse := 0.0
		var safe := true
		var overlap := false
		for frame in 660:
			if frame == 390:
				traffic.remove(side)
			g.clock += dt
			traffic._lane_moves.step(traffic)
			var before := d.s
			traffic._drive(d, dt)
			if d.edge != edge or d.in_conn:
				break
			if d.s < before:
				reverse += before - d.s
				safe = safe and before - d.s <= 1.51 * dt and d.s - rear.s >= (d.length + rear.length) * 0.5
			for other: Traffic.Driver in [lead, rear, side]:
				var rel := Vector2(other.pos.x - d.pos.x, other.pos.z - d.pos.z)
				if other.active and Traffic._boxes_overlap(d, other, rel):
					overlap = true
		var free_rear := rear_s < 30.0
		if horn[0] != 1 or not safe or reverse > 4.01 or (reverse < 3.9 if free_rear else reverse > 0.3) \
				or overlap or (d.edge == edge and d.lane != 1):
			problems.append("C6b Kruczkowskiego: rear %.1f, %d horn(s), %.2f m reverse, safe %s, overlap %s, lane %d" %
					[rear_s, horn[0], reverse, safe, overlap, d.lane])
		traffic.obstruction_horn.disconnect(listen)
		for other: Traffic.Driver in [lead, rear, d]:
			traffic.remove(other)
	_check_recovery_release_at_uturn_entry(traffic, car)
	traffic.queue_free()
	await process_frame


## A later gridlock can catch the racer before it has moved onto a U-turn arc.
func _check_recovery_release_at_uturn_entry(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var edge := 2938 # Ludna
	var finish := g.e_b[edge]
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edge, 0, g.e_s0[edge] + 12.0)
	d.race_accel = 4.0
	traffic.race_to(d, finish, g.distances_to(finish), RacePlanner.new(g).plan(finish, {}, 15.0))
	traffic.player_on_road = false
	_edge_view(traffic, d.pos)
	if not traffic._u_turn(d):
		problems.append("C6b repeat release: could not set up the U-turn")
	else:
		var lead := traffic.add_car(d.next_edge, 0, d.conn_end, 0, Color.WHITE)
		lead.held = true
		d.recovery.failed = true
		d.recovery.set("_gridlock_wait", 36.0)
		d.recovery.set("_gridlock_at", d.pos)
		var knots := traffic.knots_broken
		_edge_tick(traffic, d)
		if traffic.knots_broken != knots + 1 or d.in_conn or d.edge != edge or not d.recovery.failed:
			problems.append("C6b repeat release: bypass %s, still on U-turn %s, edge %d, failed %s" %
					[d.recovery.releasing, d.in_conn, d.edge, d.recovery.failed])
		traffic.remove(lead)
		if not d.in_conn and traffic._u_turn(d):
			d.back = Traffic.BACK_UTURN_REVERSE
			traffic._reverse_uturn(d, 1.0 / 60.0)
			if d.in_conn or d.back != Traffic.BACK_NONE:
				problems.append("C6b repeat release: retreat retried the obsolete U-turn")
	traffic.remove(d)


## Two perpendicular approaches and a through lane in each direction.
func _check_recovery_junction(map: Node3D, cam: Camera3D) -> void:
	var data := {"nodes": [-40.0, 0.0, 0.0, 0.0, 40.0, 0.0, 0.0, -40.0, 0.0, 40.0],
		"scc": [1, 1, 1, 1, 1], "ctrl": [], "poles": [], "portals": [], "edges": [
			{"a": 0, "b": 1, "p": [-40.0, 0.0, 0.0, 0.0], "k": "residential", "n": 1,
				"lw": 1.8, "o": 0.0, "v": 8.3, "s0": 1.0, "s1": 37.0},
			{"a": 1, "b": 2, "p": [0.0, 0.0, 40.0, 0.0], "k": "residential", "n": 1,
				"lw": 1.8, "o": 0.0, "v": 8.3, "s0": 3.0, "s1": 39.0},
			{"a": 3, "b": 1, "p": [0.0, -40.0, 0.0, 0.0], "k": "residential", "n": 1,
				"lw": 1.8, "o": 0.0, "v": 8.3, "s0": 1.0, "s1": 34.0},
			{"a": 1, "b": 4, "p": [0.0, 0.0, 0.0, 40.0], "k": "residential", "n": 1,
				"lw": 1.8, "o": 0.0, "v": 8.3, "s0": 6.0, "s1": 39.0},
		]}
	var g := LaneGraph.new(data, map)
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.spawning = false
	traffic.player_on_road = false
	_edge_view(traffic, Vector3.ZERO)
	var car := Node3D.new()
	var crossing := Node3D.new()
	traffic.add_child(car)
	traffic.add_child(crossing)
	_check_recovery_mutual_knot(traffic, car, crossing)
	_check_recovery_stalled_turn_back(traffic, car)
	_check_recovery_gridlock_release(traffic, car)
	traffic.queue_free()
	await process_frame


func _check_recovery_street_crossing(map: Node3D, cam: Camera3D) -> void:
	var data := {"nodes": [-40.0, 0.0, 0.0, 0.0, 40.0, 0.0, 0.0, 40.0, -9.0, -20.0, -9.0, 4.0],
		"scc": [1, 1, 1, 1, 1, 1], "ctrl": [], "poles": [], "portals": [], "edges": [
			{"a": 0, "b": 1, "p": [-40.0, 0.0, 0.0, 0.0], "k": "residential", "n": 1,
				"lw": 3.0, "o": 1.5, "v": 8.3, "s0": 24.0, "s1": 38.0},
			{"a": 1, "b": 2, "p": [0.0, 0.0, 40.0, 0.0], "k": "residential", "n": 1,
				"lw": 3.0, "o": 1.5, "v": 8.3, "s0": 2.0, "s1": 38.0},
			{"a": 1, "b": 3, "p": [0.0, 0.0, 0.0, 40.0], "k": "residential", "n": 1,
				"lw": 3.0, "o": 1.5, "v": 8.3, "s0": 2.0, "s1": 38.0},
			{"a": 3, "b": 2, "p": [0.0, 40.0, 40.0, 0.0], "k": "residential", "n": 1,
				"lw": 3.0, "o": 1.5, "v": 8.3, "s0": 2.0, "s1": 54.0},
			{"a": 1, "b": 0, "p": [0.0, 0.0, -40.0, 0.0], "k": "residential", "n": 1,
				"lw": 3.0, "o": 1.5, "v": 8.3, "s0": 2.0, "s1": 38.0},
			{"a": 0, "b": 3, "p": [-40.0, 0.0, 0.0, 40.0], "k": "residential", "n": 1,
				"lw": 3.0, "o": 1.5, "v": 8.3, "s0": 2.0, "s1": 54.0},
			{"a": 4, "b": 5, "p": [-9.0, -20.0, -9.0, 4.0], "k": "residential", "n": 1,
				"lw": 3.0, "o": 0.0, "v": 8.3, "s0": 2.0, "s1": 23.0},
		]}
	var g := LaneGraph.new(data, map)
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.spawning = false
	traffic.player_on_road = false
	_edge_view(traffic, Vector3.ZERO)
	var car := Node3D.new()
	var crossing := Node3D.new()
	traffic.add_child(car)
	traffic.add_child(crossing)
	_check_held_crossing_priority(traffic, car, crossing)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 27.5)
	var q := traffic.add_node_driver(crossing, Vector3(1.8, 1.5, 4.0), 6, 0, 21.0)
	q.held = true
	d.race_accel = 4.0
	traffic.race_to(d, 2, g.distances_to(2), RacePlanner.new(g).plan(2, {}, 15.0))
	var started := false
	var overlap := false
	for frame in 1200:
		traffic._process(1.0 / 60.0)
		overlap = overlap or _recovery_boxes_overlap(d, q)
		if frame == 0:
			started = d.look_seen and d.cross_gap <= Traffic.HELD_GAP and traffic._edge_on_screen(d, d.pos)
		if overlap or d.edge != 0:
			break
	if not started or overlap or d.edge != 4 or not d.plan.shut.has(0):
		problems.append("C6b street crossing: initial wait %s, overlap %s, exit edge %d at %.2f m" %
				[started, overlap, d.edge, d.s])
	traffic.remove(d)
	traffic.remove(q)
	_check_locked_parked_exit(traffic, car)
	traffic.queue_free()
	await process_frame


## A parked blocker appears after commitment. Recovery backs out and excludes the movement.
func _check_locked_parked_exit(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, g.e_s1[0] - 0.1)
	d.race_accel = 4.0
	var plan := RacePlanner.new(g).plan(2, {}, 15.0)
	traffic.race_to(d, 2, g.distances_to(2), plan)
	d.v = 7.0
	traffic._drive(d, 1.0 / 30.0)
	if not d.in_conn or d.commit == null or not d.commit.locked or d.next_edge != 1:
		problems.append("C6a parked exit: fixture did not enter the committed connector")
		traffic.remove(d)
		return
	var station := g.e_s0[1] + 5.0
	var q := traffic.add_car(1, 0, station, 0, Color.WHITE)
	traffic.park(q, 1, station, q.pos, q.yaw, 0)
	var retreat := false
	var overlap := false
	for frame in 1800:
		traffic._process(1.0 / 60.0)
		retreat = retreat or (d.back == Traffic.BACK_CURVE and plan.failed.has(Vector2i(0, 1)))
		overlap = overlap or _recovery_boxes_overlap(d, q)
		if d.edge == 2 or overlap:
			break
	if not retreat or d.edge != 2 or overlap:
		problems.append("C6a parked exit: directed retreat %s, edge %d, overlap %s" % [retreat, d.edge, overlap])
	traffic.remove(q)
	traffic.remove(d)


func _check_held_crossing_priority(traffic: Traffic, car: Node3D, crossing: Node3D) -> void:
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 30.2)
	d.held = true
	var q := traffic.add_node_driver(crossing, Vector3(1.8, 1.5, 4.0), 6, 0, 12.0)
	q.v = 6.0
	var overlap := false
	for frame in 900:
		traffic._process(1.0 / 60.0)
		overlap = _recovery_boxes_overlap(d, q)
		if overlap:
			break
	if overlap or q.cross_gap == INF or q.v >= 0.2:
		problems.append("C6b held grid: overlap %s, crossing gap %.2f m, approach speed %.2f m/s" %
				[overlap, q.cross_gap, q.v])
	traffic.remove(d)
	traffic.remove(q)


func _check_recovery_gridlock_release(traffic: Traffic, car: Node3D) -> void:
	const DT := 1.0 / 60.0
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 20.0)
	d.race_accel = 4.0
	traffic.race_to(d, 2, g.distances_to(2), RacePlanner.new(g).plan(2, {}, 15.0))
	var lead := traffic.add_car(0, 0, 26.0, 0, Color.WHITE)
	var rear := traffic.add_car(0, 0, 15.0, 0, Color.WHITE)
	lead.held = true
	rear.held = true
	var knots := traffic.knots_broken
	# Keep the gap binding while presenting the speed of a moving queue.
	lead.v = 0.5
	_edge_tick(traffic, d, 50.0)
	if traffic.knots_broken != knots or d.recovery.get("failed") == true:
		problems.append("C6b boxed racer gridlock: released into a moving queue")
	lead.v = 0.0
	# Even a rival allowed to run the red waits for green to use the release.
	d.run_red = true
	var stops := g.e_stops[0]
	g.e_stops[0] = PackedFloat32Array([d.s + d.length * 0.5 + 1.5, g.ctrl_groups.size(), 0.0])
	g.ctrl_groups.append(1)
	g.ctrl_offset.append(0.0)
	for frame in 3300:
		g.ctrl_offset[-1] = LaneGraph.PED_GREEN + LaneGraph.AMBER_TIME + 1.0 - g.clock - DT
		_edge_tick(traffic, d, DT)
	if traffic.knots_broken != knots or d.recovery.get("failed") == true:
		problems.append("C6b boxed racer gridlock: released at a red")
	g.e_stops[0] = stops
	g.ctrl_groups.resize(g.ctrl_groups.size() - 1)
	g.ctrl_offset.resize(g.ctrl_offset.size() - 1)
	var released_at := -1.0
	for frame in 3300:
		traffic._process(DT)
		if released_at < 0.0 and d.visible and traffic.knots_broken > knots and d.squeeze > 0.0:
			released_at = (frame + 1) * DT
			# The release leaves no S5c1 lane claim behind (the census counts stale reservations).
			if d.move_request >= 0 or d.move_reservation >= 0:
				problems.append("C6b boxed racer gridlock: a lane claim survived the release")
		if d.edge == 1:
			break
	var left := d.edge == 1
	for frame in 360:
		traffic._process(DT)
	if released_at < 30.0 or not left or d.recovery.get("failed") != true:
		problems.append("C6b boxed racer gridlock: release %.2f s, exit edge %d, failed %s" %
				[released_at, d.edge, d.recovery.get("failed")])
	for driver in [lead, rear, d]:
		traffic.remove(driver)


func _check_recovery_mutual_knot(traffic: Traffic, car: Node3D, crossing: Node3D) -> void:
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 36.62)
	d.race_accel = 4.0
	traffic.race_to(d, 2, g.distances_to(2), RacePlanner.new(g).plan(2, {}, 15.0))
	var rear := traffic.add_car(0, 0, 30.0, 0, Color.WHITE)
	rear.held = true
	var q := traffic.add_node_driver(crossing, Vector3(2.5, 1.5, 4.0), 2, 0, g.e_s1[2])
	traffic._bind_next_lane(q, 3)
	q.in_conn = true
	q.cu = 2.95
	q.ls = g.e_s0[3] - (q.conn_len - q.cu)
	traffic._register(q, q.next_reg)
	traffic._place(q)
	q.yaw = PI
	var overlap := false
	var gave_up := false
	var started := false
	for frame in 720:
		traffic._process(1.0 / 60.0)
		overlap = overlap or _recovery_boxes_overlap(d, q) or _recovery_boxes_overlap(d, rear)
		gave_up = gave_up or q.cross_ignore > 0.0
		if frame == 0:
			started = d.cross_gap <= Traffic.HELD_GAP and q.v < 0.1 \
					and traffic._edge_on_screen(d, d.pos) and traffic._edge_on_screen(q, q.pos)
		if d.edge == 1 and q.edge == 3:
			break
	if not started or gave_up or overlap or d.edge != 1 or q.edge != 3:
		problems.append("C6b mutual knot: initial wait %s, ignored crossing %s, overlap %s, exit edges %d/%d" % [started, gave_up, overlap, d.edge, q.edge])
	for driver in [d, rear, q]:
		traffic.remove(driver)


func _check_recovery_stalled_turn_back(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 28.0)
	d.race_accel = 4.0
	traffic.race_to(d, 2, g.distances_to(2), RacePlanner.new(g).plan(2, {}, 15.0))
	var rear := traffic.add_car(0, 0, 22.0, 0, Color.WHITE)
	rear.held = true
	traffic._bind_next_lane(d, -1)
	d.back = Traffic.BACK_OUT
	d.edge_wait = Traffic.EDGE_TURN_WAIT
	var overlap := false
	for frame in 720:
		traffic._process(1.0 / 60.0)
		overlap = overlap or _recovery_boxes_overlap(d, rear)
		if d.edge == 1:
			break
	if overlap or d.edge != 1:
		problems.append("C6b stalled turn-back: overlap %s, exit edge %d, back %d, wait %.2f" % [overlap, d.edge, d.back, d.edge_wait])
	traffic.remove(rear)
	traffic.remove(d)
	_check_recovery_turn_back_no_way(traffic, car)


## With no way to the finish from where it stands, a stalled turn-back stays a turn-back:
## resume_turn_back must leave `back` and the boundary wait as they were.
func _check_recovery_turn_back_no_way(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var plan := RacePlanner.new(g).plan(2, {}, 15.0)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 28.0)
	traffic.race_to(d, 2, g.distances_to(2), plan)
	(load("res://scripts/race_recovery.gd") as GDScript).call("entered_race", d, true)
	plan.block(PackedInt32Array([0]))
	d.back = Traffic.BACK_OUT
	d.back_v = 0.0
	var wait := Traffic.EDGE_TURN_WAIT + 4.0
	d.edge_wait = wait
	d.recovery.resume_turn_back(traffic, d)
	if d.back != Traffic.BACK_OUT or d.edge_wait != wait:
		problems.append("C6b turn-back with no way: back %d (want %d), wait %.2f (want %.2f)" % [d.back, Traffic.BACK_OUT, d.edge_wait, wait])
	traffic.remove(d)


func _recovery_boxes_overlap(d: Traffic.Driver, q: Traffic.Driver) -> bool:
	var dir := Vector2(-sin(d.yaw), -cos(d.yaw))
	var other_dir := Vector2(-sin(q.yaw), -cos(q.yaw))
	var rel := Vector2(q.pos.x - d.pos.x, q.pos.z - d.pos.z)
	return Traffic._sat(dir, d.length, d.size.x, other_dir, q.length, q.size.x, rel, 0.0)


## A town car ran its nose into the racer's side (Busy Kebabulo stood 75 s that way): the racer
## slides out along it. A body it would drive deeper into still holds it.
func _check_recovery_scrape(traffic: Traffic, car: Node3D) -> void:
	const RaceRecovery := preload("res://scripts/race_recovery.gd")
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 2, 0, 60.0)
	traffic.race_to(d, 0, g.distances_to(0), RacePlanner.new(g).plan(0, {}, 20.0))
	var q := traffic.add_car(2, 0, 90.0, 0, Color.WHITE)
	var ahead := Vector3(-sin(d.yaw), 0.0, -cos(d.yaw))
	var beside := Vector3(-ahead.z, 0.0, ahead.x)
	const DEEP := 0.4
	q.yaw = d.yaw + PI * 0.5
	q.pos = d.pos + ahead * 0.7 + beside * ((d.size.x + q.length) * 0.5 - DEEP)
	var along := RaceRecovery.crawl_room(traffic, d, 1.0 / 60.0, false, true)
	q.yaw = d.yaw
	q.pos = d.pos + ahead * ((d.length + q.length) * 0.5 - DEEP)
	var into := RaceRecovery.crawl_room(traffic, d, 1.0 / 60.0, false, true)
	if along <= 0.0 or into > 0.0:
		problems.append("C6b contact: %.2f m free along a car in its side (want some), %.2f m into the car ahead (want 0)" % [along, into])
	traffic.remove(q)
	traffic.remove(d)


## A one-lane street that is still blocked on a return visit.
func _check_recovery_player(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	const EDGE := 2
	var planner := RacePlanner.new(g)
	var memory := RacePlanner.RoadMemory.new()
	var saved_reverse := g.e_reverse[EDGE]
	g.e_reverse[EDGE] = -1 # A one-way fixture.
	var plan := planner.plan(2, {}, 20.0, {}, 0.0, PackedInt32Array(), Vector2.INF, 0.0, memory)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), EDGE, 0, 60.0)
	d.race_accel = 4.0
	traffic.race_to(d, 2, g.distances_to(2), plan)
	plan.block(PackedInt32Array([EDGE]))
	d.turns_back = Traffic.BACK_TRIES
	var player := g.point_at(EDGE, 66.0, d.off)
	traffic.player_pos = Vector3(player.x, d.pos.y, player.y)
	traffic.player_yaw = d.yaw
	traffic.player_vel = Vector3.ZERO
	traffic.player_on_road = true
	_edge_view(traffic, d.pos)
	var safe := true
	for frame in 660:
		_edge_tick(traffic, d, 1.0 / 60.0)
		safe = safe and d.shoulder == 0.0
		if d.turns_back > Traffic.BACK_TRIES:
			break
	if not safe or d.turns_back <= Traffic.BACK_TRIES or not memory.blocked.has(EDGE):
		problems.append("C6b parked player: safe road offset %s, route retries %d, cursor %.2f m" % [safe, d.turns_back, d.s])
	traffic.remove(d)
	g.e_reverse[EDGE] = saved_reverse
	traffic.player_on_road = false


## A blocker pins the only road to the finish and a rear car prevents any reverse.
func _check_recovery_dead_end(traffic: Traffic, car: Node3D, parked_wall: bool) -> void:
	const EDGE := 2
	const DT := 1.0 / 60.0
	var g := traffic.graph
	var rev := g.e_reverse[EDGE]
	g.e_reverse[EDGE] = -1
	var plan := RacePlanner.new(g).plan(0, {}, 20.0)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), EDGE, 0, 60.0)
	d.race_accel = 4.0
	traffic.race_to(d, 0, g.distances_to(0), plan)
	var rear := traffic.add_car(EDGE, 0, 54.0, 0, Color.WHITE)
	var player := g.point_at(EDGE, 66.0, d.off)
	traffic.player_pos = Vector3(player.x, d.pos.y, player.y)
	traffic.player_yaw = d.yaw
	traffic.player_vel = Vector3.ZERO
	traffic.player_on_road = not parked_wall
	var wall: Traffic.Driver
	if parked_wall:
		wall = traffic.add_parked_car(EDGE, 66.0, traffic.player_pos, d.yaw, 0, 0, Color.WHITE)
	_edge_view(traffic, d.pos)
	var horn_times: Array[float] = []
	var listen := func(driver: Traffic.Driver) -> void:
		if driver == d:
			horn_times.append(g.clock)
	traffic.obstruction_horn.connect(listen)
	var last_action := g.clock
	var longest_idle := 0.0
	var safe := true
	var checked_squeeze := false
	for frame in 2040:
		var count := horn_times.size()
		var before := d.s
		_edge_tick(traffic, d, DT)
		if d.v > 0.001 or d.s != before or horn_times.size() != count:
			last_action = g.clock
		longest_idle = maxf(longest_idle, g.clock - last_action)
		safe = safe and traffic._edge_on_screen(d, d.pos) and d.edge == EDGE and not d.in_conn \
				and d.back == Traffic.BACK_NONE and d.squeeze <= 0.0 and d.s >= before
		if d.recovery.age >= 30.0:
			checked_squeeze = true
			safe = safe and not d.recovery.allow_squeeze(traffic, d, 6.0)
		if not safe:
			break
	var cooldown_ok := true
	for i in range(1, horn_times.size()):
		cooldown_ok = cooldown_ok and horn_times[i] - horn_times[i - 1] >= Manners.HORN_COOLDOWN[d.temperament] - 0.001
	if not safe or not checked_squeeze or not cooldown_ok or longest_idle >= 30.0 \
			or not plan.shut.has(EDGE) or plan.has_way_from(0, g.e_s1[0]):
		problems.append("C6b seen dead end: safe %s, squeeze checked %s, cooldown %s, %.1f s without action, %d horns" %
				[safe, checked_squeeze, cooldown_ok, longest_idle, horn_times.size()])
	else:
		print("traffic bodies: C6b seen dead end, %.1f s max without action, %d horns in 34 s" % [longest_idle, horn_times.size()])
	traffic.obstruction_horn.disconnect(listen)
	traffic.drop_parked(wall)
	traffic.remove(rear)
	traffic.remove(d)
	g.e_reverse[EDGE] = rev
	traffic.player_on_road = false


func _check_recovery_reverse_clearance(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 60.0)
	d.race_accel = 4.0
	traffic.race_to(d, 2, g.distances_to(2))
	var target := traffic._reverse_point(d, 1.0)
	var bike_node := Node3D.new()
	traffic.add_child(bike_node)
	var bike := traffic.add_node_driver(bike_node, Vector3(0.6, 1.6, 1.8), 0, 0, 54.0, Traffic.Kind.BIKE)
	bike.v = 5.0
	if traffic._lane_moves.reverse_clear(traffic, d, target, 1.0):
		problems.append("C6b reverse: missed an approaching lane bike")
	bike_node.queue_free()
	traffic.remove(bike)
	# A town car queued 3 m behind in the same lane: the lane sweep sees every lane driver, not only bikes.
	var queued := traffic.add_car(0, 0, d.s - d.length - 3.0, 0, Color.WHITE)
	queued.held = true
	queued.v = 0.0
	if traffic._lane_moves.reverse_clear(traffic, d, traffic._reverse_point(d, 4.0), 1.0):
		problems.append("C6b reverse: missed a town car stopped 3 m behind in its lane")
	traffic.remove(queued)
	var fwd := Vector3(-sin(d.yaw), 0.0, -cos(d.yaw))
	var life := CityLife.new()
	life.view = traffic
	var rider := CityLife.Mover.new()
	rider.p3 = traffic._reverse_point(d, 6.0)
	rider.yaw = d.yaw
	rider.udir = Vector2(fwd.x, fwd.z)
	rider.v = 5.0
	life._riders.append(rider)
	life._publish_riders()
	if traffic._lane_moves.reverse_clear(traffic, d, target, 1.0):
		problems.append("C6b reverse: missed an approaching bike in the near-occupant index")
	life._riders.clear()
	life._publish_riders()
	if not traffic._lane_moves.reverse_clear(traffic, d, target, 1.0):
		problems.append("C6b reverse: a removed bike still occupies the reverse path")
	life.free()
	var side := fwd.cross(Vector3.UP)
	var parked := traffic.add_parked_car(0, d.s - 2.0, d.pos - 2.0 * fwd + 2.6 * side,
			d.yaw + PI * 0.5, 0, 0, Color.WHITE)
	if parked != null:
		traffic.park(parked, parked.edge, parked.s, parked.pos, parked.yaw)
	if parked == null or traffic._room_behind(d).x <= 0.0 or traffic._lane_moves.reverse_clear(traffic, d, target, 1.0):
		problems.append("C6b reverse: off-lane parked scene car needs the near-occupant sweep")
	traffic.drop_parked(parked)
	traffic.walker_index.add(WalkerIndex.Layer.PAVEMENT, traffic._reverse_point(d, 2.2))
	if d.recovery._reverse_step(traffic, d, 1.0 / 60.0):
		problems.append("C6b reverse: moved into a walker behind")
	traffic.walker_index.clear(WalkerIndex.Layer.PAVEMENT)
	var limit := g.e_s0[d.edge] + d.length * 0.5
	traffic.teleport(d, d.edge, d.lane, limit + 0.25)
	traffic.race_to(d, 2, g.distances_to(2))
	var moved: bool = d.recovery._reverse_step(traffic, d, 1.0)
	if not moved or absf(d.s - limit) > 0.001 or d.recovery._reverse_step(traffic, d, 1.0) or d.in_conn:
		problems.append("C6b reverse: did not stop with its tail at the edge start (s %.3f, bound %.3f)" % [d.s, limit])
	traffic.remove(d)


## The same obstruction becomes eligible only after the controlling wait clears.
func _check_recovery_yield(traffic: Traffic, car: Node3D, tram: bool) -> void:
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 190.0)
	d.race_accel = 4.0
	traffic.race_to(d, 2, g.distances_to(2))
	var rear := traffic.add_car(0, 0, 182.0, 0, Color.WHITE)
	var lead := traffic.add_car(0, 0, 196.0, 0, Color.WHITE)
	d.run_red = false
	var old_stops := g.e_stops[0]
	var old_clock := g.clock
	var trams: Trams
	if tram:
		trams = _crossing_tram(traffic, Vector2(194.25, 1.6), Vector2.UP, 0.0)
		var train := trams.trams[0]
		train.s = 1005.25
		trams._pose(train)
	else:
		g.e_stops[0] = PackedFloat32Array([193.0, g.ctrl_groups.size(), 0.0])
		g.ctrl_groups.append(1)
		g.ctrl_offset.append(LaneGraph.PED_GREEN + LaneGraph.AMBER_TIME + 1.0 - old_clock)
	var controlled := true
	for frame in 240:
		if tram:
			traffic._junction_conflicts()
		controlled = controlled and (d.tram_gap < INF if tram else traffic._red_ahead(d) < INF)
		_edge_tick(traffic, d, 1.0 / 60.0)
	var before: Variant = d.get("recovery")
	var quiet: bool = before == null or before.episodes == 0
	if tram:
		traffic.trams = null
		trams.queue_free()
	else:
		g.e_stops[0] = old_stops
		g.ctrl_groups.resize(g.ctrl_groups.size() - 1)
		g.ctrl_offset.resize(g.ctrl_offset.size() - 1)
	d.tram_gap = INF
	_edge_tick(traffic, d, 4.0)
	var after: Variant = d.get("recovery")
	if not controlled or not quiet or after == null or after.episodes != 1:
		var count: int = -1 if after == null else after.episodes
		problems.append("C6b %s wait: controlled %s, quiet %s, %d episode(s)" %
				["tram" if tram else "red", controlled, quiet, count])
	for other: Traffic.Driver in [d, lead, rear]:
		traffic.remove(other)


## C6b audit: a queue at a light excuses a racer's stand only while the light is red. The
## lights run on graph.clock, which every traffic tick moves, so no red lasts; at green the
## same stopped queue is no traffic control (the Kebabulo check's STAND_MOST then counts),
## and a held (broken) car at the stop line never is.
func _check_recovery_queue_light(traffic: Traffic) -> void:
	const RaceRecovery := preload("res://scripts/race_recovery.gd")
	var g := traffic.graph
	var front := traffic.add_car(0, 0, 180.0, 0, Color.WHITE)
	var back := traffic.add_car(0, 0, 173.0, 0, Color.WHITE)
	front.v = 0.0
	back.v = 0.0
	var old_stops := g.e_stops[0]
	g.e_stops[0] = PackedFloat32Array([front.s + front.length * 0.5 + 1.0, g.ctrl_groups.size(), 0.0])
	g.ctrl_groups.append(2)
	g.ctrl_offset.append(0.0)
	var states := {}
	for phase: Array in [["red", LaneGraph.GREEN_TIME + LaneGraph.AMBER_TIME + 1.0], ["green", 2.0]]:
		g.ctrl_offset[-1] = float(phase[1]) - g.clock
		states[phase[0]] = RaceRecovery.controlled_queue(traffic, back)
	front.held = true
	g.ctrl_offset[-1] = LaneGraph.GREEN_TIME + LaneGraph.AMBER_TIME + 1.0 - g.clock
	states["held"] = RaceRecovery.controlled_queue(traffic, back)
	front.held = false
	var before := g.clock
	traffic._process(1.0 / 60.0)
	var ticks := g.clock > before
	g.e_stops[0] = old_stops
	g.ctrl_groups.resize(g.ctrl_groups.size() - 1)
	g.ctrl_offset.resize(g.ctrl_offset.size() - 1)
	if not states["red"] or states["green"] or states["held"] or not ticks:
		problems.append("C6b queue at a light: red %s, green %s, held car %s, clock runs %s" %
				[states["red"], states["green"], states["held"], ticks])
	# (The whole tick can also spawn town cars: none may stay for the fixtures that follow.)
	for other: Traffic.Driver in traffic.drivers().duplicate():
		traffic.remove(other)


## A rival yielding to a knot of crossing cars that creep a metre now and then still reaches the
## last rung (Mike, heavy traffic, seed 18: 250 s at Leona Kruczkowskiego, each creep restarted
## the count). A lane leader that moves on still restarts it: that queue is advancing.
func _check_recovery_crossing_knot(traffic: Traffic) -> void:
	const RaceRecovery := preload("res://scripts/race_recovery.gd")
	const DT := 1.0 / 60.0
	var d := traffic.add_car(0, 0, 150.0, 0, Color.WHITE)
	var other := traffic.add_car(1, 0, 20.0, 0, Color.WHITE)
	d.v = 0.0
	other.v = 0.0
	var released := {}
	for crossing: bool in [true, false]:
		var rec := RaceRecovery.new()
		rec.refused_turn_back()
		var at := 0.0
		released[crossing] = false
		for frame in int((RaceRecovery.GRIDLOCK_WAIT + 4.0) / DT):
			if frame % 300 == 299:
				other.pos.x += 1.5
			if rec.gridlocked(traffic, d, DT, 0.3, 0.0, other, INF, INF, INF, false, crossing):
				released[crossing] = true
				at = frame * DT
				break
	if not released[true] or released[false]:
		problems.append("C6b crossing knot: last rung behind creeping crossing cars %s, behind a moving leader %s" %
				[released[true], released[false]])
	for car: Traffic.Driver in [d, other]:
		traffic.remove(car)


func _check_driver_clearance(map: Node3D, cam: Camera3D) -> void:
	var data := {"nodes": [0.0, 0.0, 200.0, 0.0, 400.0, 0.0], "scc": [1, 1, 1],
		"ctrl": [], "poles": [], "portals": [], "edges": [
			{"a": 0, "b": 1, "p": [0.0, 0.0, 200.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 199.0},
			{"a": 1, "b": 2, "p": [200.0, 0.0, 400.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 199.0},
			{"a": 1, "b": 0, "p": [200.0, 0.0, 0.0, 0.0], "k": "primary", "n": 1,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 199.0},
		]}
	var g := LaneGraph.new(data, map)
	var traffic := _living_traffic()
	traffic.spawning = false
	traffic.set_process(false)
	traffic.set_physics_process(false)
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.player_on_road = false
	var car := Node3D.new()
	traffic.add_child(car)
	var to := Vector3(185.0, 0.0, 0.0)
	cam.global_transform = Transform3D(Basis.IDENTITY, to + Vector3(0.0, 80.0, 60.0)).looking_at(to, Vector3.UP)
	traffic._update_view()
	await process_frame
	_check_manner_spawn(traffic)
	_check_manner_episodes(traffic)
	_check_horn_causes(traffic)
	_check_scene_glances(traffic)
	_check_predictive_brake(traffic)
	_check_brake_contacts(traffic)
	_check_crossing_budget(traffic)
	_check_manners_switch(traffic)
	_check_skid_cooldown(traffic)
	_check_bump_recovery(traffic)
	_check_junction_sweep(traffic)
	_check_swerve_braking(traffic, car)
	_check_tram_crossing(traffic, car)
	_check_moving_tram(traffic, car)
	_check_player_level(traffic, car)
	for d: Traffic.Driver in traffic.drivers().duplicate():
		traffic.remove(d)
	_check_recovery_yield(traffic, car, true)
	_check_recovery_yield(traffic, car, false)
	_check_recovery_queue_light(traffic)
	_check_recovery_crossing_knot(traffic)
	_check_recovery_scrape(traffic, car)
	_check_recovery_player(traffic, car)
	_check_recovery_dead_end(traffic, car, false)
	_check_recovery_dead_end(traffic, car, true)
	_check_recovery_reverse_clearance(traffic, car)
	traffic.queue_free()
	await process_frame


## The real ambient and dedicated bus spawn paths preserve their special pace.
func _check_manner_spawn(traffic: Traffic) -> void:
	traffic._slot_e.append(0)
	traffic._slot_s.append(100.0)
	traffic._slot_sum.append(1.0)
	traffic.elka_share = 1.0
	traffic.player_pos = Vector3(185.0, 0.0, 0.0)
	var learner: Traffic.Driver
	for i in 24:
		if not traffic._try_spawn(true):
			continue
		var d := traffic.drivers().back() as Traffic.Driver
		if d.kind == Traffic.Kind.CAR:
			learner = d
			break
		traffic.remove(d)
	if learner == null:
		problems.append("manners: the seeded ambient fixture never spawned a learner")
	else:
		var phase := learner.decision_phase
		var generation := learner.generation
		learner.reverse_used = true
		learner.horn_ready_at = 20.0
		traffic.teleport(learner, 0, 0, 100.0)
		if not learner.manner_profile or learner.temperament != Manners.Temperament.NERVOUS \
				or learner.dress != Traffic.DRESS_ELKA or learner.speed_factor != Traffic.ELKA_PACE \
				or learner.accel_factor != Traffic.ELKA_ACCEL or learner.decision_phase != phase:
			problems.append("manners: relocation changed a learner's profile, dress or pace")
		if learner.generation == generation or learner.reverse_used or learner.horn_ready_at != 0.0:
			problems.append("manners: relocation kept transient decisions or the old generation")
		traffic.remove(learner)
	traffic.elka_share = 0.0
	traffic._slot_e.clear()
	traffic._slot_s.clear()
	traffic._slot_sum.clear()
	var bus := traffic.add_bus(0, 0, 100.0)
	if not bus.manner_profile or bus.temperament != Manners.Temperament.PATIENT \
			or bus.speed_factor != 0.85 or bus.accel_factor != 0.7:
		problems.append("manners: an explicit bus lost its patient profile or original factors")
	traffic.remove(bus)
	var wedding := traffic.add_car(0, 0, 100.0, 0, Color.WHITE, Traffic.DRESS_WEDDING)
	if wedding.manner_profile or wedding.speed_factor != 1.0 or wedding.accel_factor != 1.0:
		problems.append("manners: the owner's wedding pace was overridden")
	traffic.remove(wedding)


## Hold a normal driver behind two successively parked cars on the same lane.
func _check_manner_episodes(traffic: Traffic) -> void:
	var g := traffic.graph
	var clock_was := g.clock
	var rng_was := traffic._horn_rng.state
	_horn_roll(traffic._horn_rng, Manners.STALL_HORN_CHANCE[Manners.Temperament.NORMAL], true)
	var d := traffic.add_car(0, 0, 178.0, 0, Color.WHITE)
	d.manner_profile = true
	var horns: Array[int] = []
	var watch := func(who: Traffic.Driver) -> void:
		if who == d:
			horns.append(who.obstruction_generation)
	traffic.obstruction_horn.connect(watch)
	var lead := _park_for_manners(traffic, 183.0, 0)
	var beside := _park_for_manners(traffic, 178.0, 1)
	_manner_frames(traffic, d, 108)
	if not is_equal_approx(d.blocked, 1.8) or d.obstruction_generation != lead.generation:
		problems.append("manners: first parked leader did not accumulate 1.8 s")
	traffic.drop_parked(lead)
	var replacement := _park_for_manners(traffic, 183.0, 0)
	_manner_frames(traffic, d, 42)
	if not is_equal_approx(d.blocked, 0.7) or not horns.is_empty() or d.obstruction_generation != replacement.generation:
		problems.append("manners: a new parked generation inherited the previous obstruction time")
	_manner_frames(traffic, d, 110)
	if d.obstruction_horn_state != Manners.Horn.REQUESTED or horns != [replacement.generation]:
		problems.append("manners: a normal driver did not honk after waiting 2.5 s on the same blockage")
	_manner_frames(traffic, d, 30 * 60)
	if horns.size() != 1:
		problems.append("manners: a continuous blockage produced another horn after the cooldown")

	# The signal stop line is nearer than the parked leader, then the tram and the junction take over.
	g.ctrl_groups.append(2)
	g.ctrl_offset.append(0.0)
	g.e_stops[0] = PackedFloat32Array([180.8, 0.0, 0.0])
	g.clock = LaneGraph.GREEN_TIME + LaneGraph.AMBER_TIME + 0.5
	_manner_frames(traffic, d, 60)
	if d.blocked != 0.0 or d.obstruction_reason != Manners.Obstruction.NONE or d.manner_stop_reason != Manners.Stop.CONTROL:
		problems.append("manners: red-light waiting advanced the obstruction episode")
	g.e_stops[0] = PackedFloat32Array()
	g.ctrl_groups.resize(0)
	g.ctrl_offset.resize(0)
	d.tram_gap = 0.0
	_manner_frames(traffic, d, 60)
	if d.blocked != 0.0 or d.manner_stop_reason != Manners.Stop.CONTROL:
		problems.append("manners: tram waiting advanced the obstruction episode")
	d.tram_gap = INF
	d.cross_gap = 0.0
	_manner_frames(traffic, d, 60)
	if d.blocked != 0.0 or d.manner_stop_reason != Manners.Stop.CONTROL:
		problems.append("manners: junction waiting advanced the obstruction episode")
	d.cross_gap = INF

	# Replace the wreck with a slow learner. A queue stop propagates to the follower,
	# while the same leader stationary on a free road starts a new stall episode.
	traffic.drop_parked(replacement)
	var learner := traffic.add_car(0, 0, 183.0, 0, Color.WHITE)
	learner.manner_profile = true
	learner.still = 1.0
	learner.manner_stop_reason = Manners.Stop.TRAFFIC
	_manner_frames(traffic, d, 30)
	if d.blocked != 0.0:
		problems.append("manners: a queued learner was treated as a free stall")
	learner.manner_stop_reason = Manners.Stop.FREE
	_manner_frames(traffic, d, 30)
	if not is_equal_approx(d.blocked, 0.5) or d.obstruction_reason != Manners.Obstruction.STALL:
		problems.append("manners: a stationary, free-to-move learner did not start a stall episode")

	d.reverse_used = true
	d.persistent = false
	traffic.remove(d)
	var reused := traffic.add_bus(0, 0, 100.0)
	if reused != d or reused.blocked != 0.0 or reused.obstruction_reason != Manners.Obstruction.NONE \
			or reused.obstruction_generation != -1 or reused.obstruction_edge != -1 or reused.obstruction_lane != -1 \
			or reused.obstruction_horn_state != Manners.Horn.UNCHECKED or reused.horn_ready_at != 0.0 \
			or reused.attempt_ready_at != 0.0 or reused.reverse_used:
		problems.append("manners: a released and reused driver kept obstruction state")
	traffic.remove(reused)
	traffic.remove(learner)
	traffic.drop_parked(beside)
	traffic.obstruction_horn.disconnect(watch)
	g.clock = clock_was
	traffic._horn_rng.state = rng_was


## Exercise the real obstruction decisions with binding gaps and no available passing lane.
func _check_horn_causes(traffic: Traffic) -> void:
	var g := traffic.graph
	var clock_was := g.clock
	var rng_was := traffic._horn_rng.state
	var d := traffic.add_car(0, 0, 172.0, 0, Color.WHITE)
	var lead := traffic.add_car(0, 0, 178.0, 0, Color.WHITE)
	var tail := traffic.add_car(0, 0, 166.0, 0, Color.WHITE)
	for who in [d, lead, tail]:
		who.manner_profile = true
		who.visible = true
		who.v = 0.0
		who.attempt_ready_at = INF
	lead.still = 2.0
	var npc: Array[Traffic.Driver] = []
	var player: Array[Traffic.Driver] = []
	var npc_watch := func(who: Traffic.Driver) -> void: npc.append(who)
	var player_watch := func(who: Traffic.Driver) -> void: player.append(who)
	traffic.obstruction_horn.connect(npc_watch)
	traffic.blocked_by_player.connect(player_watch)
	var wait: float = Manners.HORN_WAIT[d.temperament]
	var stall_chance: float = Manners.STALL_HORN_CHANCE[d.temperament]
	var player_chance: float = Manners.PLAYER_HORN_CHANCE[d.temperament]
	_horn_roll(traffic._horn_rng, stall_chance, true)
	lead.v = 1.0
	Manners.observe(traffic, d, lead, 2.0, 2.0, INF, false, wait)
	lead.v = 0.0
	lead.halting = true
	lead.parked = true
	Manners.observe(traffic, d, lead, 2.0, 2.0, INF, false, wait)
	lead.halting = false
	Manners.clear_obstruction(d)
	lead.kind = Traffic.Kind.POLICE
	Manners.observe(traffic, d, lead, 2.0, 2.0, INF, false, wait)
	lead.kind = Traffic.Kind.CAR
	lead.parked = false
	lead.manner_stop_reason = Manners.Stop.CONTROL
	Manners.observe(traffic, d, lead, 2.0, 2.0, INF, false, wait)
	if not npc.is_empty():
		problems.append("horn: slow traffic, boarding, police or a controlled leader caused a horn")
	lead.manner_stop_reason = Manners.Stop.FREE
	Manners.observe(traffic, d, lead, 2.0, 2.0, INF, false, wait)
	d.still = 2.0
	Manners.observe(traffic, tail, d, 2.0, 2.0, INF, false, wait)
	if npc != [d] or not player.is_empty() or tail.horn_ready_at != 0.0:
		problems.append("horn: a direct stall reaction crossed to the player or spread back through the queue")

	_horn_roll(traffic._horn_rng, stall_chance, false)
	var stalled := d.horn_ready_at
	g.clock = stalled + 1.0
	Manners.clear_obstruction(d)
	Manners.observe(traffic, d, lead, 2.0, 2.0, INF, false, wait)
	var after_roll := traffic._horn_rng.state
	Manners.observe(traffic, d, lead, 2.0, 2.0, INF, false, 30.0)
	if npc != [d] or d.obstruction_horn_state != Manners.Horn.DECLINED or traffic._horn_rng.state != after_roll:
		problems.append("horn: an unwilling driver rolled again during the same episode")

	# A player in front of a nearby red binds before the line in IDM. It still cannot cause a horn.
	Manners.clear_obstruction(d)
	g.ctrl_groups.append(2)
	g.ctrl_offset.append(0.0)
	g.e_stops[0] = PackedFloat32Array([184.0, 0.0, 0.0])
	g.clock = ceilf(g.clock / LaneGraph.CYCLE) * LaneGraph.CYCLE + LaneGraph.GREEN_TIME + LaneGraph.AMBER_TIME + 0.5
	_horn_roll(traffic._horn_rng, player_chance, true)
	Manners.observe(traffic, d, null, 2.0, INF, 2.0, false, wait)
	if not player.is_empty():
		problems.append("horn: the binding player drew a horn at a nearby red")
	g.e_stops[0] = PackedFloat32Array()
	g.ctrl_groups.resize(0)
	g.ctrl_offset.resize(0)

	# A green joke and a general player reaction compete for one request in both orders.
	Manners.clear_obstruction(d)
	Manners.observe(traffic, d, null, 2.0, INF, 2.0, false, wait)
	if player != [d] or Manners.claim_green_horn(traffic, d) or npc != [d]:
		problems.append("horn: a player block did not stay player-directed or allowed a second green horn")
	g.clock = d.horn_ready_at + 1.0
	Manners.clear_obstruction(d)
	Manners.observe(traffic, d, null, 2.0, INF, 2.0, false, 0.1)
	if not Manners.claim_green_horn(traffic, d):
		problems.append("horn: a fresh player obstruction could not be claimed by the green joke")
	g.clock = d.horn_ready_at + 1.0
	Manners.observe(traffic, d, null, 2.0, INF, 2.0, false, wait)
	if player != [d]:
		problems.append("horn: a general player horn followed the green joke during one obstruction")

	Manners.clear_obstruction(d)
	Manners.observe(traffic, d, null, 2.0, INF, 2.0, false, 0.1)
	Manners.claim_green_horn(traffic, d)
	var ready := d.horn_ready_at
	# A fresh stall appears during d's cooldown. The other driver is also tested
	# as its direct follower, with an independent clock.
	_horn_roll(traffic._horn_rng, stall_chance, true)
	Manners.observe(traffic, d, lead, 2.0, 2.0, INF, false, wait)
	Manners.observe(traffic, tail, lead, 2.0, 2.0, INF, false, wait)
	if npc != [d, tail] or d.horn_ready_at != ready or tail.horn_ready_at <= g.clock:
		problems.append("horn: callers shared a cooldown or a new episode bypassed a driver's cooldown")
	traffic.obstruction_horn.disconnect(npc_watch)
	traffic.blocked_by_player.disconnect(player_watch)
	for who in [d, lead, tail]:
		traffic.remove(who)
	g.clock = clock_was
	traffic._horn_rng.state = rng_was


func _horn_roll(rng: RandomNumberGenerator, chance: float, willing: bool) -> void:
	for seed_value in 100:
		rng.seed = seed_value
		var before := rng.state
		if (rng.randf() < chance) == willing:
			rng.state = before
			return
	problems.append("horn: fixture did not find a seed for the requested chance")


func _park_for_manners(traffic: Traffic, s: float, lane: int) -> Traffic.Driver:
	var p := traffic.graph.point_at(0, s, traffic.graph.lane_offset(0, lane))
	return traffic.add_parked_car(0, s, Vector3(p.x, 0.0, p.y), -PI * 0.5, lane, 0, Color.WHITE)


func _manner_frames(traffic: Traffic, d: Traffic.Driver, frames: int) -> void:
	for i in frames:
		traffic.graph.clock += 1.0 / 60.0
		traffic._drive(d, 1.0 / 60.0)


## The switch: off by default, and off leaves a town car its plain driving (no lane claims, no
## crossing look, no horn, its base speed) with no race about.
func _check_manners_switch(traffic: Traffic) -> void:
	var fresh := Traffic.new()
	if fresh.town_manners:
		problems.append("switch: the living town is on by default; it ships off until it costs less")
	fresh.free()
	var d := _brake_driver(traffic, 40.0)
	d.temperament = Manners.Temperament.IMPATIENT
	if not Manners.LaneMoves.uses_lane_reservation(traffic, d):
		problems.append("switch: the fixture's town car claims no lane with the living town on")
	traffic.town_manners = false
	if Manners.LaneMoves.uses_lane_reservation(traffic, d):
		problems.append("switch: a town car still claims lanes with the living town off")
	traffic.brake_lane_movers.clear()
	Manners.note_lane_mover(traffic, d)
	if not traffic.brake_lane_movers.is_empty():
		problems.append("switch: cars are still noted for the crossing look with the living town off")
	d.obstruction_reason = Manners.Obstruction.NONE
	_manner_frames(traffic, d, 30)
	if d.obstruction_reason != Manners.Obstruction.NONE or d.manner_stop_reason != Manners.Stop.FREE:
		problems.append("switch: a town car still keeps manners' notes with the living town off")
	traffic.town_manners = true
	traffic.remove(d)


## A pooled car with the town policy and repeatable pull on the straight fixture.
func _brake_driver(traffic: Traffic, s: float, lane := 0, edge := 0) -> Traffic.Driver:
	var d := traffic.add_car(edge, lane, s, 0, Color.WHITE)
	d.manner_profile = true
	d.manner_headway = 1.12
	d.visible = true
	return d


func _step_brake(traffic: Traffic, d: Traffic.Driver, dt: float) -> void:
	traffic.graph.clock += dt
	if traffic.town_manners and traffic._race_traffic_owner == null and traffic.player_on_road:
		Manners.look_crossings(traffic)
	traffic._drive(d, dt)


## Put the player's across-the-road rectangle at the requested future overlap.
func _brake_crossing(traffic: Traffic, d: Traffic.Driver, ttc: float, speed: float, y := 0.0) -> void:
	traffic.player_on_road = true
	traffic.player_yaw = 0.0
	traffic.player_vel = Vector3(0.0, 0.0, -speed)
	var nose_gap := ttc * d.v + (d.length + Traffic.PLAYER_WIDE) * 0.5
	traffic.player_pos = d.pos + Vector3(nose_gap, y, ttc * speed + 0.15)


func _check_scene_glances(traffic: Traffic) -> void:
	var g := traffic.graph
	var hint: Manners.SceneHint = traffic.scene_hint
	hint.edge = 0
	hint.lane = 1
	hint.span = Vector2(140.0, 155.0)
	var at := 125.0
	var speed := 12.0
	var d := _brake_driver(traffic, at)
	d.v = speed
	d.temperament = Manners.Temperament.NERVOUS
	d.decision_phase = 0.8
	var original_player := traffic.player_pos
	var on_road := traffic.player_on_road
	traffic.player_pos = d.pos + Vector3(0.0, 0.0, -12.0)
	traffic.player_on_road = true
	while posmod(d.generation * 7853 + hint.generation * 5147, 10007) / 10007.0 >= 0.35 or hint.generation == 0:
		hint.generation += 1
	var dt := 1.0 / 60.0
	var rear := _brake_driver(traffic, at - 7.0)
	rear.v = speed + 1.0
	if Manners.scene_accel(traffic, d, null, INF, INF, speed, false, dt) != INF or d.scene_glance != 0:
		problems.append("scene glance: slowed in front of a closely following faster driver")
	traffic.remove(rear)
	var siren := _brake_driver(traffic, at - 12.0, 1)
	traffic.set_lights(siren, true)
	if Manners.scene_accel(traffic, d, null, INF, INF, speed, false, dt) != INF or d.scene_glance != 0:
		problems.append("scene glance: hesitated as a nearby siren approached")
	traffic.set_lights(siren, false)
	traffic.remove(siren)
	if Manners.scene_accel(traffic, d, null, INF, 12.0, speed, true, dt) != INF or d.scene_glance != 0:
		problems.append("scene glance: slowed under an existing traffic constraint")
	traffic.player_pos.y += 7.0
	if Manners.scene_accel(traffic, d, null, INF, INF, speed, false, dt) != INF or d.scene_glance != 0:
		problems.append("scene glance: reacted to an incident on a different level")
	traffic.player_pos = d.pos + Vector3(0.0, 0.0, -12.0)
	var opposite := _brake_driver(traffic, 200.0 - at, 0, 2)
	opposite.v = speed
	if Manners.scene_accel(traffic, opposite, null, INF, INF, speed, false, dt) != INF or opposite.scene_glance != 0:
		problems.append("scene glance: reacted from the opposing carriageway")
	traffic.remove(opposite)
	var brake := Manners.scene_accel(traffic, d, null, INF, INF, speed, false, dt)
	if brake >= 0.0 or brake < -Manners.GLANCE_DECEL or d.scene_glance != hint.generation:
		problems.append("scene glance: first look did not use the bounded same-level slowdown")
	var until := d.scene_glance_until
	var clock := g.clock
	var min_pace := 1.0
	while g.clock < until:
		var a := Manners.scene_accel(traffic, d, null, INF, INF, speed, false, dt)
		d.v += minf(0.0, a) * dt
		min_pace = minf(min_pace, d.v / speed)
		g.clock += dt
	if min_pace < Manners.GLANCE_SPEED.x - 0.0001 or min_pace > Manners.GLANCE_SPEED.y + 0.0001:
		problems.append("scene glance: the whole slowdown fell outside the allowed pace range")
	print("scene glance fixture: minimum voluntary pace %.1f %%" % (100.0 * min_pace))
	g.clock = until + 0.01
	if Manners.scene_accel(traffic, d, null, INF, INF, speed, false, dt) != INF or d.scene_glance_until != until:
		problems.append("scene glance: the same driver reacted twice to one occurrence")
	Manners.reset(d, true)
	if Manners.scene_accel(traffic, d, null, INF, INF, speed, false, dt) != INF:
		problems.append("scene glance: relocation made the same driver repeat its reaction")
	g.clock = clock
	hint.edge = -1
	traffic.remove(d)
	traffic.player_on_road = on_road
	traffic.player_pos = original_player


func _check_predictive_brake(traffic: Traffic) -> void:
	var g := traffic.graph
	var clock_was := g.clock
	for dt: float in [1.0 / 60.0, 1.0 / 30.0, 0.12]:
		var d := _brake_driver(traffic, 140.0)
		for ttc: float in [1.5, 1.1, 0.9, 2.25]:
			traffic.teleport(d, 0, 0, 140.0)
			d.visible = true
			d.v = 13.0
			_brake_crossing(traffic, d, ttc, 5.0)
			_step_brake(traffic, d, dt)
			var want := -8.0 if ttc < 1.2 else -5.0 if ttc <= 2.0 else 0.0
			if (want == 0.0 and (d.hazard_ttc < INF or d.accel_now < -0.01 or d.brake_lamp)) \
					or (want != 0.0 and (absf(d.accel_now - want) > 0.05 or not d.brake_lamp \
					or absf(d.hazard_ttc - ttc) > 0.03 or d.brake_pitch <= 0.0)):
				problems.append("predictive %.2fs at %.3fs step: TTC %.2f, acceleration %.2f, lamp %s" % [
						ttc, dt, d.hazard_ttc, d.accel_now, d.brake_lamp])
		traffic.teleport(d, 0, 0, 140.0)
		d.visible = true
		d.v = 13.0
		_brake_crossing(traffic, d, 0.9, 5.0)
		_step_brake(traffic, d, dt)
		traffic.player_vel = Vector3.ZERO
		traffic.player_pos.z += 20.0
		_step_brake(traffic, d, dt)
		if d.hazard_ttc >= INF or d.accel_now > -7.9:
			problems.append("predictive: an established hazard did not survive a brief clear look")
		# Hold expires before the lamp hold. Dip follows actual deceleration, then returns to zero.
		var peak := rad_to_deg(d.brake_pitch)
		var lamp_held := false
		for i in ceili(0.9 / dt):
			_step_brake(traffic, d, dt)
			peak = maxf(peak, rad_to_deg(d.brake_pitch))
			lamp_held = lamp_held or (d.hazard_ttc == INF and d.accel_now > -2.0 and d.brake_lamp)
		if peak < 2.0 or peak > 2.41 or not lamp_held or d.brake_lamp or d.brake_pitch != 0.0:
			problems.append("predictive: peak pitch %.2f°, lamp hold %s or recovery failed" % [peak, lamp_held])
		traffic.teleport(d, 0, 0, 140.0)
		d.visible = true
		d.v = 13.0
		_brake_crossing(traffic, d, 2.01, 5.0)
		var response := INF
		for i in ceili(0.25 / dt):
			_step_brake(traffic, d, dt)
			if d.hazard_ttc < INF:
				# The first update is the look with TTC still above the horizon.
				response = i * dt
				break
			traffic.player_pos += traffic.player_vel * dt
		if response < dt or response > 0.15:
			problems.append("predictive: entering the horizon after a clear look took %.3f s" % response)
		traffic.remove(d)

	var follower := _brake_driver(traffic, 140.0)
	var leader := _brake_driver(traffic, 166.0)
	traffic.player_pos = follower.pos + Vector3(0.0, 0.0, -20.0)
	traffic.player_vel = Vector3.ZERO
	follower.v = 13.0
	_step_brake(traffic, follower, 1.0 / 60.0)
	if follower.hazard_generation != leader.generation or follower.accel_now > -5.0:
		problems.append("predictive: a stationary leader 26 m ahead did not bind")
	traffic.teleport(follower, 0, 0, 140.0)
	follower.visible = true
	traffic.teleport(leader, 0, 0, follower.s + 20.0 + (leader.length + follower.length) * 0.5)
	follower.v = 13.0
	leader.v = 12.0
	_step_brake(traffic, follower, 1.0 / 60.0)
	if follower.hazard_ttc < INF:
		problems.append("predictive: matched following speed caused a false trigger")
	leader.v = 2.5
	_step_brake(traffic, follower, 1.0 / 60.0)
	if follower.hazard_ttc > 2.0 or follower.accel_now > -5.0:
		problems.append("predictive: a slowing leader did not bind after its speed changed")
	traffic.remove(leader)

	for intruding: bool in [false, true]:
		traffic.teleport(follower, 0, 0, 140.0)
		follower.visible = true
		follower.v = 13.0
		leader = _brake_driver(traffic, 33.0, 0, 2)
		leader.v = 7.0
		if intruding:
			leader.off = -follower.off
			leader.off_target = leader.off
			traffic._place(leader)
		_step_brake(traffic, follower, 1.0 / 60.0)
		if (follower.hazard_generation == leader.generation) != intruding:
			problems.append("predictive: oncoming traffic with corridor entry %s had the wrong result" % intruding)
		traffic.remove(leader)

	traffic.teleport(follower, 0, 0, 140.0)
	follower.visible = true
	follower.v = 13.0
	leader = _brake_driver(traffic, 140.0 + 13.0 * 1.5 + follower.length, 1)
	_step_brake(traffic, follower, 1.0 / 60.0)
	# Inject a legacy cut-in to exercise braking independently of reservation admission.
	leader.off_target = traffic.graph.lane_offset(0, 0)
	traffic._commit_lane(leader, 0, false)
	_step_brake(traffic, follower, 1.0 / 60.0)
	if follower.hazard_generation != leader.generation or follower.accel_now > -5.0:
		problems.append("predictive: a committed adjacent car was missed while moving across")
	for i in 120:
		traffic._drive(leader, 1.0 / 60.0)
		_step_brake(traffic, follower, 1.0 / 60.0)
		var rel := Vector2(leader.pos.x - follower.pos.x, leader.pos.z - follower.pos.z)
		if traffic._boxes_overlap(follower, leader, rel):
			problems.append("predictive: the two town bodies overlapped during a committed lane change")
			break
	traffic.remove(leader)

	traffic.teleport(follower, 0, 0, 140.0)
	follower.visible = true
	follower.v = 8.0
	leader = _brake_driver(traffic, 160.0)
	leader.manner_stop_reason = Manners.Stop.CONTROL
	_step_brake(traffic, follower, 1.0 / 60.0)
	if follower.hazard_ttc < INF:
		problems.append("predictive: a controlled stationary queue with room to brake caused a TTC intervention")
	traffic.remove(leader)

	traffic.teleport(follower, 0, 0, 140.0)
	follower.visible = true
	follower.v = 13.0
	# At x overlap the player has already left the road. The broad phase still sees it.
	_brake_crossing(traffic, follower, 1.5, 4.0)
	traffic.player_pos.z = follower.pos.z + 4.0
	traffic.player_vel.z = -12.0
	_step_brake(traffic, follower, 1.0 / 60.0)
	if follower.hazard_ttc < INF or follower.accel_now < -0.01:
		problems.append("predictive: crossing paths at different times caused braking")

	var race := RefCounted.new()
	traffic.use_race_traffic(race, true)
	traffic.teleport(follower, 0, 0, 140.0)
	follower.visible = true
	follower.v = 13.0
	_brake_crossing(traffic, follower, 0.9, 5.0)
	_step_brake(traffic, follower, 1.0 / 60.0)
	if follower.hazard_ttc < INF or follower.brake_lamp or follower.brake_pitch != 0.0 or follower.accel_now < -0.01:
		problems.append("predictive: race-owned town traffic inherited the new braking")
	traffic.use_race_traffic(race, false)

	traffic.teleport(follower, 0, 0, 172.0)
	follower.visible = true
	traffic.player_pos = follower.pos + Vector3(0.0, 0.0, -12.0)
	traffic.player_vel = Vector3.ZERO
	g.ctrl_groups.append(2)
	g.ctrl_offset.append(0.0)
	g.e_stops[0] = PackedFloat32Array([follower.s + follower.length * 0.5 + 1.2, 0.0, 0.0])
	g.clock = LaneGraph.GREEN_TIME + LaneGraph.AMBER_TIME + 0.5
	leader = _brake_driver(traffic, 175.0, 1)
	leader.v = 8.0
	_step_brake(traffic, follower, 1.0 / 60.0)
	if not follower.brake_lamp or follower.hazard_ttc < INF or follower.brake_pitch != 0.0:
		problems.append("predictive: a red with an adjacent moving queue got the wrong brake feedback")
	traffic.remove(leader)
	traffic.remove(follower)
	g.e_stops[0] = PackedFloat32Array()
	g.ctrl_groups.resize(0)
	g.ctrl_offset.resize(0)
	g.clock = clock_was
	traffic.player_on_road = false


## Compare the same cut-ins with the predictive look enabled and with the town driver
## just outside its candidate view. Count geometric contacts using the real lane integrator.
func _check_brake_contacts(traffic: Traffic) -> void:
	var saved_clock := traffic.graph.clock
	var contacts := Vector2i.ZERO
	var late := 0
	var new_contacts := 0
	for dt: float in [1.0 / 60.0, 1.0 / 30.0, 0.12]:
		for conflict: float in [0.9, 1.1, 1.3, 1.5]:
			var baseline_hit := false
			for enabled: bool in [false, true]:
				var d := _brake_driver(traffic, 140.0)
				d.v = 13.0
				_brake_crossing(traffic, d, conflict, 1.3)
				# The front corner reaches the lane before the player's centre
				# enters the old centreline look.
				traffic.player_pos.z += 2.45
				for frame in ceili(4.0 / dt):
					d.visible = enabled
					_step_brake(traffic, d, dt)
					var rel := traffic.player_pos - d.pos
					if absf(rel.x) < (d.length + Traffic.PLAYER_WIDE) * 0.5 \
							and absf(rel.z) < (d.size.x + Traffic.PLAYER_LONG) * 0.5:
						contacts[int(enabled)] += 1
						if enabled and not baseline_hit:
							new_contacts += 1
						baseline_hit = true
						break
					traffic.player_pos += traffic.player_vel * dt
					if enabled and frame == 0 and d.hazard_ttc == INF:
						late += 1
				traffic.remove(d)
	if contacts.x == 0 or contacts.y > contacts.x * 0.7 or late > 0 or new_contacts > 0:
		problems.append("predictive contacts: %d baseline, %d with braking, %d new, %d late" % [
				contacts.x, contacts.y, new_contacts, late])
	else:
		print("traffic brakes: %d baseline contacts, %d with prediction, all recognized in the first step" % [contacts.x, contacts.y])
	traffic.graph.clock = saved_clock
	traffic.player_on_road = false


## All these probes can see the same conflict. The scan must advance through
## them in batches even when every slot can consume a crossing look.
func _check_crossing_budget(traffic: Traffic) -> void:
	var cars: Array[Traffic.Driver] = []
	var cursor := traffic.brake_look_cursor
	traffic.brake_look_cursor = 0
	for i in 14:
		var d := _brake_driver(traffic, 140.0)
		d.v = 13.0
		cars.append(d)
	_brake_crossing(traffic, cars[0], 1.5, 5.0)
	for frame in 4:
		Manners.look_crossings(traffic)
		var seen := 0
		for d in cars:
			if d.hazard_ttc < INF:
				seen += 1
		if seen != mini(4 * (frame + 1), cars.size()):
			problems.append("predictive: crossing look budget or round robin failed on frame %d" % frame)
			break
	for d in cars:
		traffic.remove(d)
	traffic.brake_look_cursor = cursor
	traffic.player_on_road = false
	traffic.player_vel = Vector3.ZERO


func _check_skid_cooldown(traffic: Traffic) -> void:
	var saved_clock := traffic.graph.clock
	var d := _brake_driver(traffic, 140.0)
	d.v = 12.0
	var requests: Array[Vector3] = []
	var skid := func(at: Vector3) -> void: requests.append(at)
	traffic.hard_braked.connect(skid)
	d.accel_now = -8.0
	Manners.brake_feedback(traffic, d, 9.0, false, 0.1)
	if not requests.is_empty():
		problems.append("predictive skid: played at the speed threshold")
	for t: float in [0.0, 1.0, 7.99, 8.01]:
		traffic.graph.clock = saved_clock + t
		d.accel_now = 0.0
		Manners.brake_feedback(traffic, d, 12.0, false, 0.1)
		d.accel_now = -8.0
		Manners.brake_feedback(traffic, d, 12.0, false, 0.1)
		Manners.brake_feedback(traffic, d, 12.0, false, 0.1)
	if requests.size() != 2:
		problems.append("predictive skid: expected two hard-brake onsets separated by the local cooldown")
	traffic.hard_braked.disconnect(skid)
	traffic.remove(d)
	traffic.graph.clock = saved_clock


## Bump a real collision body halfway through a lane change and check the render buffer.
func _check_bump_recovery(traffic: Traffic) -> void:
	var saved_clock := traffic.graph.clock
	var d := _brake_driver(traffic, 140.0, 1)
	d.temperament = Manners.Temperament.NERVOUS
	traffic.player_pos = d.pos + Vector3(0.0, 0.0, 16.0)
	traffic.player_on_road = true
	traffic.player_vel = Vector3.ZERO
	traffic.graph.warm_road_rules(0)
	traffic._change_lane_to(d, 0)
	traffic._lane_moves.step(traffic)
	for i in 360:
		traffic.graph.clock += 1.0 / 60.0
		traffic._lane_moves.step(traffic)
		traffic._drive(d, 1.0 / 60.0)
		if d.lane == 0:
			break
	if d.lane != 0 or d.move_state != Manners.Move.CROSS or not d.move_source_held:
		problems.append("bump: the reserved move did not reach centre crossing")
	d.v = 7.0
	traffic.player_pos = d.pos + Vector3(-4.0, 0.0, 0.0)
	traffic.player_vel = Vector3(12.0, 0.0, 0.0)
	traffic.player_on_road = true
	traffic._bodies_step(0.0)
	var body_id := traffic._body_driver.find(d)
	if body_id < 0:
		problems.append("bump: the mid-lane-change car had no collision body")
		traffic.remove(d)
		return
	var requests: Array[int] = []
	var reaction := func(who: Traffic.Driver) -> void: requests.append(who.generation)
	traffic.bumped_driver.connect(reaction)
	var body := traffic._bodies[body_id]
	var bump_clock := traffic.graph.clock
	# The car's first contact tick: the shove (traffic_contact), then the one hit event (bumped).
	traffic._on_player_contact(body, Traffic.FULL_HIT)
	traffic.on_player_bump(body, Traffic.FULL_HIT, Traffic.FULL_HIT)
	var recover := d.nervous_stop_until
	if d.move_state != Manners.Move.DISPLACED or d.move_reservation < 0 or d.indicator != Traffic.Indicator.OFF:
		problems.append("bump: a shove did not interrupt a committed move and retain the physical occupancy")
	# The car's first contact tick: the shove (traffic_contact), then the one hit event (bumped).
	traffic._on_player_contact(body, Traffic.BRUSH_HIT)
	traffic.on_player_bump(body, Traffic.BRUSH_HIT, Traffic.BRUSH_HIT)
	# The car's first contact tick: the shove (traffic_contact), then the one hit event (bumped).
	traffic._on_player_contact(body, Traffic.FULL_HIT)
	traffic.on_player_bump(body, Traffic.FULL_HIT, Traffic.FULL_HIT)
	var b := d.slot * 16
	traffic._write()
	if not (int(traffic._buf[d.kind][b + 15]) & Traffic.INDICATOR_MASK) \
			or not is_equal_approx(d.hazard_lamp_until - bump_clock, 2.5) \
			or d.daze < Traffic.DAZE or recover != d.nervous_stop_until \
			or requests != [d.generation, d.generation, d.generation]:
		problems.append("bump: hazard lamps, daze, capped recovery or existing bump signals failed")
	var braking_dt := 0.1
	_step_brake(traffic, d, braking_dt)
	traffic._bodies_step(0.0)
	traffic._write(braking_dt)
	var render := traffic._buf[d.kind]
	if absf(render[b + 6]) < 0.001 or render[b + 7] <= d.pos.y or absf(body.global_transform.basis.z.y) > 0.001:
		problems.append("bump: the nose dip did not stay in the visual transform")
	while traffic.graph.clock < recover - 0.05:
		_step_brake(traffic, d, 0.05)
	if d.v > 0.01 or d.lane != 0:
		problems.append("bump: the car abandoned the committed lane or failed to stop to recover")
	for i in 20:
		_step_brake(traffic, d, 0.05)
	traffic._write()
	if int(traffic._buf[d.kind][b + 15]) & Traffic.INDICATOR_MASK or d.v <= 0.1 or absf(d.off - d.off_target) > 0.12 \
			or d.move_reservation >= 0:
		problems.append("bump: hazards or stationary recovery outlived the episode")
	traffic.bumped_driver.disconnect(reaction)
	traffic.remove(d)
	traffic.player_on_road = false
	traffic.player_vel = Vector3.ZERO
	traffic.graph.clock = saved_clock


## Compare the projected rejections and early return with every original metre
## sample. Include short end steps and cars approaching in both directions.
func _check_junction_sweep(traffic: Traffic) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4357
	var p := Traffic.Driver.new()
	var q := Traffic.Driver.new()
	for i in 2000:
		p.length = rng.randf_range(2.5, 8.0)
		q.length = rng.randf_range(2.5, 8.0)
		q.v = rng.randf_range(0.0, 20.0)
		var pf := Vector2.from_angle(rng.randf_range(-PI, PI))
		var qf := Vector2.from_angle(rng.randf_range(-PI, PI))
		var rel := Vector2(rng.randf_range(-14.0, 14.0), rng.randf_range(-14.0, 14.0))
		var want := INF
		var front := p.length * 0.5
		var reach := (p.size.x + q.size.x) * 0.5 + Traffic.PATH_MARGIN
		var offset := -q.length * 0.5
		var last := q.length * 0.5 + q.v * Traffic.PATH_LOOK
		while true:
			var point := rel + qf * minf(offset, last)
			var along := point.dot(pf) - front
			if along > -front and along < Traffic.PATH_AHEAD and absf(point.cross(pf)) < reach:
				want = minf(want, along - q.size.x * 0.5)
			if offset >= last:
				break
			offset += 1.0
		if traffic._path_gap(p, pf, q, qf, rel) != want:
			problems.append("junction sweep: candidate %d changed the legacy sampled clearance" % i)
			return
## A stopped junction car still binds the gap while the racer moves out of its way.
func _check_swerve_braking(traffic: Traffic, car: Node3D) -> void:
	const DT := 1.0 / 60.0
	traffic._tick = 0
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 188.0)
	d.race_top = 30.0
	d.race_accel = 7.0
	traffic.race_to(d, 2, traffic.graph.distances_to(2))
	d.v = 4.0
	var obstacle := Traffic.Driver.new()
	obstacle.edge = 1
	obstacle.in_conn = true
	obstacle.reg = d.next_reg
	obstacle.size = d.size
	obstacle.length = d.length
	obstacle.pos = d.pos + Vector3(6.5, 0.0, -1.3)
	obstacle.yaw = d.yaw
	traffic.junction_cars.append(obstacle)
	traffic._drive(d, DT)
	if absf(d.swerve - d.swerve_now) < 0.5:
		problems.append("swerve brake: the fixture requested %.2f m at %.2f m offset" % [d.swerve, d.swerve_now])
	elif d.v >= 4.0:
		problems.append("swerve brake: the racer sped up before clearing the stopped car")
	# Also start the move from rest, with enough space for a shallow diagonal.
	d.v = 0.0
	var crawl_start := 0.0
	var overlapped := false
	var slow_steps := 0
	var slow_side_speed := 0.0
	var worst_turn := 0.0
	for frame in 6 * 60:
		var before_v := d.v
		var before_off := d.off
		traffic._tick += 1
		traffic._drive(d, DT)
		if maxf(before_v, d.v) < 0.5 and d.swerve != 0.0:
			slow_steps += 1
			slow_side_speed = maxf(slow_side_speed, absf(d.off - before_off) / DT)
		var rel := obstacle.pos - d.pos
		overlapped = overlapped or Traffic._boxes_overlap(d, obstacle, Vector2(rel.x, rel.z))
		if not d.in_conn:
			var way := traffic.graph.direction(d.edge, minf(d.s, traffic.graph.e_len[d.edge]))
			worst_turn = maxf(worst_turn, absf(Vector2(-sin(d.yaw), -cos(d.yaw)).angle_to(way)))
		if d.pos.x > obstacle.pos.x + d.length:
			break
		if frame == 45:
			crawl_start = d.pos.x
		if frame == 75 and d.pos.x <= crawl_start + 0.1:
			problems.append("swerve brake: the racer did not creep while steering")
	if overlapped:
		problems.append("swerve brake: the racer overlapped the stopped car")
	if slow_steps == 0 or slow_side_speed > Traffic.SIDE_SLOPE * 0.5 + 0.001:
		problems.append("swerve brake: lateral speed %.3f m/s over %d crawl steps" % [slow_side_speed, slow_steps])
	if d.pos.x <= obstacle.pos.x + d.length:
		problems.append("swerve brake: the racer did not get past the stopped car in 6 seconds")
	# (Rondo Dmowskiego, night meet: a racer edging aside at a crawl turned to 45° and stood
	# with its corner in the next lane, where the pack drove through it.)
	if worst_turn > Traffic.CRAWL_TURN_MOST + 0.05:
		problems.append("swerve brake: the crawling racer turned %.0f° from its road" % rad_to_deg(worst_turn))
	traffic.junction_cars.erase(obstacle)
	# A standing racer moved aside (its line shifted beside a car) keeps its nose to the road.
	d.v = 0.2
	for step in 20:
		d.off -= 0.05
		traffic._place(d)
	var way := traffic.graph.direction(d.edge, minf(d.s, traffic.graph.e_len[d.edge]))
	var stood := absf(Vector2(-sin(d.yaw), -cos(d.yaw)).angle_to(way))
	if stood > Traffic.CRAWL_TURN_MOST + 0.05:
		problems.append("swerve brake: a standing racer moved aside turned %.0f° from its road" % rad_to_deg(stood))
	traffic.remove(d)


## A tram perpendicular to the road holds a racer even when the road-car look finds open space.
func _check_tram_crossing(traffic: Traffic, car: Node3D) -> void:
	var trams := _crossing_tram(traffic, Vector2(194.25, 1.6), Vector2.UP, 0.0)
	var tram := trams.trams[0]
	for mode: String in ["fresh look", "cached look", "ignore", "squeeze"]:
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 190.0)
		d.race_accel = 4.0
		traffic.race_to(d, 2, traffic.graph.distances_to(2))
		d.v = 8.0
		var clearance := 0.16
		tram.s = 1005.25
		trams._pose(tram)
		if mode == "cached look":
			traffic._tick = 1 - (d.slot & 1)
			d.look_tick = traffic._tick - 1
			d.look_gap = INF
			d.look_seen = false
		elif mode == "ignore":
			d.cross_ignore = 3.0
		elif mode == "squeeze":
			d.squeeze = 3.0
		var start := d.s
		traffic._junction_conflicts()
		traffic._drive(d, 1.0 / 60.0)
		if d.s > start + clearance or d.v > 0.01:
			problems.append("CH-01 %s: racer drove %.2f m into the tram clearance at %.1f m/s" % [mode, d.s - start, d.v])
		tram.s = 1050.0
		trams._pose(tram)
		traffic._junction_conflicts()
		traffic._drive(d, 1.0 / 60.0)
		if d.v <= 0.01:
			problems.append("CH-01 %s: the racer still waited after the tram cleared" % mode)
		traffic.remove(d)
	var town := _brake_driver(traffic, 190.0)
	town.v = 8.0
	traffic.player_pos = town.pos + Vector3(0.0, 0.0, -10.0)
	traffic.player_on_road = true
	tram.s = 1005.25
	trams._pose(tram)
	traffic._junction_conflicts()
	_step_brake(traffic, town, 1.0 / 60.0)
	if town.tram_gap == INF or town.s > 190.16 or town.v > 0.01 or not town.brake_lamp:
		problems.append("CH-01: town braking disturbed the tram stop or missed its brake lamps")
	traffic.remove(town)
	traffic.player_on_road = false
	# Code review 13 Dec: a stopped player across the rails, centre 2.8 m off the track but the 4 m box reaching
	# 0.8 m from it (inside the tram's half width), stops the tram like a road car does.
	trams.player_on_road = true
	trams.player_yaw = PI * 0.5
	var stops := {}
	for off: float in [2.8, 4.5]:  # 4.5 m: the box clears the tram, nothing to stop for
		tram.s = 998.2  # the nose ~3.4 m short of the crossing, going towards it
		tram.v = 8.0
		tram.sweep.clear()
		trams._pose(tram)
		trams.player_pos = Vector3(194.25 + off, 0.0, 1.6)
		trams._move(tram, 1.0 / 60.0)
		stops[off] = tram.v
	if float(stops[2.8]) > 0.01 or float(stops[4.5]) < 0.5:
		problems.append("review 13 Dec: tram vs a player across the rails (2.8 m off: v %.2f, 4.5 m off: v %.2f)" % [stops[2.8], stops[4.5]])
	# The sightseeing bus is 8 m long: at 4.5 m its nose is on the rails.
	var car_size := trams.player_size
	trams.player_size = Vector2(2.3, 8.0)
	tram.s = 998.2
	tram.v = 8.0
	tram.sweep.clear()
	trams._pose(tram)
	trams.player_pos = Vector3(194.25 + 4.5, 0.0, 1.6)
	trams._move(tram, 1.0 / 60.0)
	if tram.v > 0.01:
		problems.append("a tram drives into the sightseeing bus's nose (v %.2f)" % tram.v)
	trams.player_size = car_size
	# A distant player leaves the sweep empty (no box test far from the tram).
	tram.s = 998.2
	tram.v = 8.0
	tram.sweep.clear()
	trams._pose(tram)
	trams.player_pos = Vector3(194.25 + 300.0, 0.0, 1.6)
	trams._move(tram, 1.0 / 60.0)
	if not tram.sweep.is_empty() or tram.v < 7.0:
		problems.append("review 13 Dec: a player 300 m away sweeps or slows the tram (v %.2f)" % tram.v)
	# A heli landing box on the tram's body overlaps; one 30 m off does not.
	tram.s = 1005.25
	trams._pose(tram)
	var on_tram: Vector3 = tram.crossing_at[0]
	var landing := Vector3(2.2, 1.0, 4.4)
	if not trams.overlaps_car_box(Transform3D(Basis.IDENTITY, on_tram + Vector3(0, 0.9, 0)), landing) \
			or trams.overlaps_car_box(Transform3D(Basis.IDENTITY, on_tram + Vector3(30.0, 0.9, 30.0)), landing):
		problems.append("review 13 Dec: tram footprint vs a landing box (on it must overlap, 30 m off must not)")
	# A shorter set than its built cars (n_cars < cars.size()): the footprint has n_cars entries; reading
	# past them was an out-of-bounds error on the teleport run (14 Dec).
	var built := tram.n_cars
	tram.n_cars = maxi(1, tram.cars.size() - 1)
	tram.footprint_current = false
	var short_ok: bool = not trams.overlaps_car_box(Transform3D(Basis.IDENTITY, on_tram + Vector3(30.0, 0.9, 30.0)), landing)
	if tram.crossing_half.size() != tram.n_cars or not short_ok:
		problems.append("trams: a set shorter than its built cars must keep its footprint to n_cars")
	tram.n_cars = built
	tram.footprint_current = false
	trams.player_on_road = false
	traffic.trams = null
	trams.queue_free()


## Place the player on, above or below the same projected line and exercise each driving response.
func _check_player_level(traffic: Traffic, car: Node3D) -> void:
	traffic.player_on_road = true
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 100.0)
	var at := d.pos
	var curve := PackedVector2Array()
	for k in 4:
		curve.append(Vector2(at.x + k, at.z))
	for y: float in [0.0, -6.0, 6.0]:
		var same := y == 0.0
		traffic.player_pos = at + Vector3(0.0, y, 0.0)
		var side := traffic._side_room(d, d.off, d.off + 0.5)
		if is_equal_approx(side, d.off + 0.5) == same or traffic._player_in(d, curve) != same:
			problems.append("CH-06 y=%+.0f: player affected sideways or turning room on the wrong level" % y)
		traffic.player_pos.x = at.x - 4.0
		if (traffic._room_behind(d).y == 2.0) != same:
			problems.append("CH-06 y=%+.0f: wrong player level for reversing room" % y)
		traffic.player_pos.x = at.x + 3.0
		if traffic._coming_out(d, -1) != same:
			problems.append("CH-06 y=%+.0f: wrong player level for waiting before reversing" % y)
		traffic._pass_cars(d, d.s)
		if (not traffic._pl_rear.is_empty()) != same:
			problems.append("CH-06 y=%+.0f: wrong player level for passing" % y)
		d.v = 4.0
		traffic._drive(d, 1.0 / 60.0)
		if (d.v < 4.0) != same:
			problems.append("CH-06 y=%+.0f: wrong player level for braking" % y)
		traffic.teleport(d, 0, 0, 100.0)
	traffic.remove(d)
	for y: float in [-6.0, 0.0, 6.0]:
		d = _brake_driver(traffic, 145.0)
		d.v = 13.0
		_brake_crossing(traffic, d, 1.1, 5.0, y)
		_step_brake(traffic, d, 1.0 / 30.0)
		if (d.hazard_ttc < INF) != (y == 0.0) or d.brake_lamp != (y == 0.0):
			problems.append("predictive: player cut-in on deck y=%+.0f affected the wrong level" % y)
		traffic.remove(d)
	traffic.player_on_road = false
	traffic.player_vel = Vector3.ZERO


## Run the actual tram integrator on a long track through the road fixture.
func _crossing_tram(traffic: Traffic, at: Vector2, axis: Vector2, y: float) -> Trams:
	var trams := Trams.new()
	traffic.add_child(trams)
	trams.set_process(false)
	trams.traffic = traffic
	trams.player_on_road = false
	traffic.trams = trams
	trams._pts.append(PackedVector2Array([at - axis * 1000.0, at + axis * 1000.0]))
	trams._cum.append(PackedFloat32Array([0.0, 2000.0]))
	trams._len.append(2000.0)
	trams._pred.append(PackedInt32Array())
	trams._halts.append(PackedFloat32Array())
	var heights := PackedFloat32Array()
	heights.resize(252)
	heights.fill(y)
	trams._heights.append(heights)
	trams._height_rates.append(1.0 / Trams.HEIGHT_STEP)
	var tram := Trams.Tram.new()
	tram.trail.append(0)
	for k in 3:
		var body := AnimatableBody3D.new()
		body.sync_to_physics = false
		trams.add_child(body)
		body.add_child(Node3D.new())
		tram.cars.append(body)
	trams.trams.append(tram)
	return trams


func _check_moving_tram(traffic: Traffic, car: Node3D) -> void:
	var home := traffic.view_centre
	for mode: String in ["mutual wait", "inside sweep", "camera away", "nose past crossing"]:
		traffic.view_centre = home
		var offscreen := mode == "camera away"
		var nose_past := mode == "nose past crossing"
		var crossing := Vector2(189.05 if nose_past else 194.05, 1.6)
		var trams := _crossing_tram(traffic, crossing, Vector2.UP, 0.0)
		var tram := trams.trams[0]
		var start := 190.0
		tram.s = 999.0
		match mode:
			"nose past crossing":
				start = 184.8
				tram.s = 1000.2
				tram.v = 0.5
			"mutual wait":
				start = 186.0
			"inside sweep":
				start = 190.45
				tram.v = 0.5
			"camera away":
				tram.s = 1005.25
				tram.v = 5.0
		trams._pose(tram)
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, start)
		d.race_accel = 4.0
		traffic.race_to(d, 2, traffic.graph.distances_to(2))
		d.v = 12.0 if mode == "mutual wait" or nose_past else 0.0
		if offscreen:
			traffic.view_centre = home + Vector2(600.0, 0.0)
		var waited := false
		for k in 60 * 30:
			traffic._tick += 1
			traffic._junction_conflicts()
			traffic._drive(d, 1.0 / 60.0)
			trams._process(1.0 / 60.0)
			if k == 0 and mode == "inside sweep" and tram.v > 0.0:
				problems.append("CH-01a the tram did not wait for the racer inside its sweep")
			if k == 29:
				waited = d.s <= start + 0.1 and tram.s <= 999.1
				if nose_past and (tram.s <= 1000.3 or d.s + d.length * 0.5 > crossing.x - Trams.HALF_WIDTH - Trams.SWEEP):
					problems.append("CH-01d the tram nose arrived first but the racer did not yield")
			if offscreen and k == 59 and d.s > start + 0.1:
				problems.append("CH-01b camera away: racer entered while the simulated tram occupied the crossing")
			if d.edge == 1 and d.s > 3.0 and tram.s > 1035.0:
				break
		if d.edge != 1 or tram.s <= 1035.0:
			problems.append("CH-01 %s: crossing did not clear (racer edge %d at %.2f, tram at %.2f)" % [mode, d.edge, d.s, tram.s])
		if mode == "inside sweep" and waited:
			problems.append("CH-01a a racer already in the tram sweep waited instead of clearing")
		traffic.remove(d)
		traffic.trams = null
		trams.queue_free()
	traffic.view_centre = home


func _check_map_clearance(cam: Camera3D, runtime: bool) -> void:
	var map: Node3D
	if not runtime:
		map = (load("res://map/index.res") as PackedScene).instantiate()
		map.data = map.index_data
		map.hydrate_heights()
	else:
		var index: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
		if not index is Dictionary:
			problems.append("traffic levels: runtime index is missing, run tools/bake_sectors.py")
			return
		map = Main.MapBuilder.new()
		map.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	root.add_child(map)
	var g := LaneGraph.new(map.data["graph"], map)
	var traffic := _living_traffic()
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	var car := Node3D.new()
	traffic.add_child(car)
	_check_ramp(traffic, car)
	_check_ramp_pass(traffic, car)
	_check_bridge_tram(traffic, car)
	_check_wheels_on_road(traffic)
	traffic.queue_free()
	map.queue_free()
	await process_frame


## The four wheels of a car and of a long bus, written as the game draws them, against the real map's road: they stood level
## on every slope, a bus with its back wheels up to 30 cm under the street (2027-01-01).
func _check_wheels_on_road(traffic: Traffic) -> void:
	const SUNK := 0.1
	const SUNK_SHARE := 0.02  # (the road bends within a vehicle's length here and there; level ones had 2.8 and 5.4 %)
	var g := traffic.graph
	var was := traffic._active.duplicate()
	for size: Vector3 in [Vector3(1.8, 1.5, 4.3), Vector3(2.5, 3.0, 12.0)]:
		var wheels := 0
		var sunk := 0
		var level := 0
		var worst := 0.0
		var where := Vector3.ZERO
		for e in range(0, g.e_len.size(), 5):
			if g.e_len[e] < 30.0 or g.e_dk[e] >= 0 or g.e_tn[e] >= 0:
				continue
			var d := Traffic.Driver.new()
			d.kind = Traffic.Kind.CAR
			d.slot = 0
			d.edge = e
			d.s = g.e_len[e] * 0.5
			d.size = size
			d.length = size.z
			var way := g.direction(e, d.s)
			var at := g.point_at(e, d.s, g.lane_offset(e, 0))
			d.pos = Vector3(at.x, g.height(e, d.s), at.y)
			d.yaw = atan2(-way.x, -way.y)
			traffic._active.assign([d])
			traffic._write(0.0)
			if d.row < 0:
				continue
			var b := d.row * 16
			var buf := traffic._buf[d.kind]
			var drawn := Transform3D(Vector3(buf[b], buf[b + 4], buf[b + 8]), Vector3(buf[b + 1], buf[b + 5], buf[b + 9]),
					Vector3(buf[b + 2], buf[b + 6], buf[b + 10]), Vector3(buf[b + 3], buf[b + 7], buf[b + 11]))
			var flat := Transform3D(Basis(Vector3.UP, d.yaw), d.pos)
			for x: float in [-0.4, 0.4]:
				for z: float in [-Traffic.AXLE_REACH, Traffic.AXLE_REACH]:
					var foot := Vector3(x * size.x, 0.0, z * size.z)
					var p := drawn * foot
					var under := traffic.map.terrain_height(p.x, p.z) - p.y as float
					wheels += 1
					sunk += int(under > SUNK)
					level += int(traffic.map.terrain_height(p.x, p.z) - (flat * foot).y > SUNK)
					if under > worst:
						worst = under
						where = p
		print("traffic wheels, %.0f m long: %d of %d over %.0f cm under the road (level they would be %d), worst %.2f m at %s" % [
				size.z, sunk, wheels, SUNK * 100.0, level, worst, where])
		if wheels < 400 or sunk > wheels * SUNK_SHARE:
			problems.append("wheels: %d of %d of a %.0f m vehicle lie more than %.0f cm under the road" % [sunk, wheels, size.z, SUNK * 100.0])
	traffic._active.assign(was)
	traffic._buf[Traffic.Kind.CAR].fill(0.0)


## The car ahead is stopped on the same uphill lane of the real map.
func _check_ramp(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 742, 0, 2.0)
	var q := g.point_at(742, 31.0, g.lane_offset(742, 0))
	traffic.player_pos = Vector3(q.x, g.height(742, 31.0), q.y)
	traffic.player_on_road = true
	d.v = 12.0
	traffic._drive(d, 1.0 / 60.0)
	var rise := traffic.player_pos.y - d.pos.y
	if rise < 3.0 or d.v >= 12.0:
		problems.append("CH-06a ramp 742: %.2f m uphill and 29 m ahead, driver went from 12 to %.3f m/s" % [rise, d.v])
	traffic.remove(d)
	d = _brake_driver(traffic, 2.0, 0, 742)
	d.v = 17.0
	traffic.player_yaw = d.yaw
	traffic.player_vel = Vector3.ZERO
	_step_brake(traffic, d, 1.0 / 30.0)
	if d.hazard_ttc == INF or not d.brake_lamp:
		problems.append("predictive: the stationary player on the same uphill lane was missed")
	traffic.remove(d)
	traffic.player_on_road = false


## A stationary leader and a player further down the same lane leave no room to pass.
func _check_ramp_pass(traffic: Traffic, car: Node3D) -> void:
	const EDGE := 4027
	var g := traffic.graph
	var player := g.point_at(EDGE, 70.0, g.lane_offset(EDGE, 0))
	var lead := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), EDGE, 0, 55.0)
	lead.v = 0.0
	var finish := g.nearest_node(Vector2.ZERO)
	var route := g.distances_to(finish)
	for same_level: bool in [true, false]:
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), EDGE, 0, 25.0)
		d.v = 18.0
		d.race_top = 30.0
		d.race_accel = 7.0
		traffic.race_to(d, finish, route)
		var lane_y := g.height(EDGE, 70.0)
		traffic.player_pos = Vector3(player.x, lane_y if same_level else lane_y + 7.0, player.y)
		traffic.player_on_road = true
		if d.pos.y - lane_y <= LaneGraph.ROAD_LEVEL_GAP:
			problems.append("CH-06b edge 4027 fixture lacks the height drop")
		traffic._drive(d, 1.0 / 60.0)
		if (d.pass_t > 0.0) == same_level:
			problems.append("CH-06b edge 4027: wrong passing decision with same lane level = %s" % same_level)
		traffic.remove(d)
		d = _brake_driver(traffic, 25.0, 0, EDGE)
		d.v = 18.0
		traffic.player_yaw = d.yaw
		_step_brake(traffic, d, 1.0 / 30.0)
		if (d.hazard_generation == lead.generation and d.brake_lamp) != same_level:
			problems.append("predictive: stationary downhill leader, wrong player level scope")
		traffic.remove(d)
	traffic.remove(lead)
	traffic.player_on_road = false


## The rails cross the Andersa overpass in plan view, about 6.6 m below its deck.
func _check_bridge_tram(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var at := Vector2(-1936.0, -2674.8)
	var axis := Vector2(0.9096, -0.4155).normalized()
	var trams := _crossing_tram(traffic, at, axis, traffic.map.terrain_height(at.x, at.y))
	var tram := trams.trams[0]
	tram.s = 1005.25
	trams._pose(tram)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 2537, 0, g.project(2537, at) - 4.1)
	var finish := g.nearest_node(Vector2.ZERO)
	d.race_accel = 4.0
	traffic.race_to(d, finish, g.distances_to(finish))
	d.v = 8.0
	traffic._junction_conflicts()
	traffic._drive(d, 1.0 / 60.0)
	if d.tram_gap < INF or absf(d.pos.y - tram.pos.y) < 5.0:
		problems.append("CH-01c Andersa 2537: the bridge racer yielded to the tram below")
	# Give the tram a car right above the rails, where height is the only separation.
	tram.s = 998.0
	tram.v = 0.0
	trams._pose(tram)
	d.pos = Vector3(at.x, d.pos.y, at.y)
	trams._process(1.0 / 60.0)
	if tram.v <= 0.0:
		problems.append("CH-01c Andersa 2537: the tram yielded to a stationary racer on the deck")
	traffic.remove(d)
	traffic.trams = null
	trams.queue_free()


## A 2 m alley fits the 1.8 m car but none of the 2.2 m clearance boxes. The junction is open.
func _blocked_tow() -> void:
	var game := BlockedTow.new()
	game.car = Main.Car.new()
	game.car.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game.car)
	game.map = LandingMap.new()
	game.hud = Fakes.Hud.new()
	var obstacle := StaticBody3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(26.0, 2.0, 54.0)
	for x in [-14.0, 14.0]:
		var shape := CollisionShape3D.new()
		shape.shape = box
		shape.position.x = x
		obstacle.add_child(shape)
	root.add_child(obstacle)
	await physics_frame
	await physics_frame
	game._tow_to_lane("check")
	if game.car.global_position.distance_to(Vector3(40.0, 0.0, 0.0)) > 0.01:
		problems.append("B-22 roadside assistance reports success at the original blocked spot")
	obstacle.global_position.x = 40.0
	box.size = Vector3(110.0, 2.0, 54.0)
	await physics_frame
	await physics_frame
	var before := game.car.global_transform
	if game._free_car_spot(before.origin, 0.0) != Vector3.INF:
		problems.append("C04 exhausted placement search returned an occupied spot")
	game._tow_to_lane("check")
	if game.car.global_transform != before:
		problems.append("C04 roadside assistance moved the car with no clear candidate")
	game.car.in_water = true
	game._last_dry = before.origin
	game._tow_out_of_water()
	if game.car.global_transform != before or not game.car.in_water or game.car.water_tow_wait <= 0.0:
		problems.append("C04 water recovery failed to wait for a clear candidate")
	game.heli = Main.Heli.new()
	root.add_child(game.heli)
	game.heli.set_physics_process(false)
	game.heli.global_position = before.origin
	game.flying = true
	game._on_heli_landed()
	if not game.flying or game.car.global_transform != before or game.heli.alt_target < Main.Heli.CRUISE:
		problems.append("C04 blocked landing did not return the helicopter to flight")
	for node: Node in [obstacle, game.heli, game.car, game.hud, game.map, game]:
		node.free()


class BlockedTow extends Main:
	func _lane_spot(at: Vector3, yaw: float) -> Array:
		return [at, yaw]

	func _node_spot(_at: Vector3) -> Array:
		return [Vector3(40.0, 0.0, 0.0), 0.0]


## Play 1 (2027-01-01): a car changed lane into the side of a player coming up from behind it. The
## old lane-change rule looked only 4 m back for the player's car; one that arrives during the slide
## keeps the lane too, and one far enough back does not.
func _check_coming_player(g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	var edge := -1
	var nearest := INF
	for e in g.e_len.size():
		if g.e_lanes[e] != 2 or g.e_class[e] != 0 or g.e_s1[e] - g.e_s0[e] < 80.0:
			continue
		var mid := (g.e_s0[e] + g.e_s1[e]) * 0.5
		if not g.lateral_move_allowed(e, 0, 1, mid - 20.0, mid + 30.0):
			continue
		var distance := g.point_at(e, mid).distance_squared_to(AT)
		if distance < nearest:
			nearest = distance
			edge = e
	if edge < 0:
		problems.append("coming player: no two-lane test road")
		return
	for behind: float in [14.0, 60.0]:
		var traffic := UploadTraffic.new()  # the old lane rule, which the game drives by (TOWN_MANNERS off)
		root.add_child(traffic)
		traffic.set_process(false)
		traffic.set_physics_process(false)
		await traffic.setup(g, map, cam, {})
		traffic.spawning = false
		var at := (g.e_s0[edge] + g.e_s1[edge]) * 0.5
		var d := traffic.add_car(edge, 0, at, 0, Color.WHITE)
		d.v = 7.0
		var way := g.direction(edge, at)
		var flat := g.point_at(edge, at - behind, g.lane_offset(edge, 1))
		traffic.player_pos = Vector3(flat.x, d.pos.y, flat.y)
		traffic.player_vel = Vector3(way.x, 0.0, way.y) * 15.0
		traffic.player_yaw = atan2(-way.x, -way.y)
		traffic.player_long = Traffic.PLAYER_LONG
		traffic.player_wide = Traffic.PLAYER_WIDE
		traffic.player_on_road = true
		var moved := traffic._change_lane(d, 12.0)
		if behind < 30.0 and moved:
			problems.append("coming player: a car moved into the lane of a player arriving from behind")
		elif behind > 30.0 and not moved:
			problems.append("coming player: a car refused a lane that the player is far behind in")
		traffic.queue_free()
		await process_frame
