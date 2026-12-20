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
## CH-07: a racer at the map edge waits for a safe landing and keeps its race.
## Prints "check_traffic_bodies: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_traffic_bodies.gd [-- --verbose]

const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Trams := preload("res://scripts/trams.gd")
const Fakes := preload("res://tools/fakes.gd")
const Main := preload("res://scripts/main.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const Ladder := preload("res://scripts/ladder.gd")
const WalkerIndex := preload("res://scripts/walker_index.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Crowds := preload("res://scripts/crowds.gd")
const First10 := preload("res://scripts/first10.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const Models := preload("res://scripts/models.gd")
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


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 90.0
	root.add_child(cam)
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	Models.rich_road = false
	await _check_startup(traffic, g, map, cam)
	if not Models._car_bodies.has(false) or not Models._police_bodies.has(false) \
			or Models._car_bodies.has(true) or Models._police_bodies.has(true):
		problems.append("cold lean setup did not build just the two lean body meshes")
	_check_road_meshes()
	_check_look_tables()
	_check_custom_packing()
	await _check_spawn_contract(data, map, cam)
	_check_avoidance_reset(traffic)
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
	var bodies: Array = traffic._bodies
	var before: Array = []
	before.resize(Traffic.BODIES)
	for f in 60 * SECONDS:
		traffic.call("_process", 1.0 / 60.0)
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
		usec += Time.get_ticks_usec() - t0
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
	if wrong > 0:
		problems.append("1: %d of %d steps gave the bodies to other cars than the %d nearest" % [wrong, 60 * SECONDS, Traffic.BODIES])
	if misplaced > 0:
		problems.append("1: %d body-steps with a body not at its car, or a free body with a layer" % misplaced)
	if swaps > 0:
		problems.append("2: %d times a body went to another car while its own was still among the nearest" % swaps)
	if crowded == 0:
		problems.append("3: never more than %d cars within %.0f m at %s (most %d): the stand is not a crowded one" % [Traffic.BODIES, Traffic.BODY_RANGE, AT, most])
	traffic.player_on_road = false
	traffic.call("_bodies_step", 1.0 / 60.0)
	for body: AnimatableBody3D in bodies:
		if body.collision_layer != 0:
			problems.append("4: a body keeps its layer with the player off the road")
			break
	_landing_spot(traffic)
	await _blocked_tow()
	_stacked_roads(traffic)
	await _check_driver_clearance(map, cam)
	await _check_cut_clearance(g, map, cam)
	_check_edge_replacement(g, map, cam)
	await _check_clear_start(g, map, cam)
	await _sample_submissions(data, map, cam)
	# The level cases need real ramp, deck and terrain heights: the sector split (verify step
	# trafficlevels, CI group smoke). The quick tier has only centrum.json.
	if ResourceLoader.exists("res://map/index.res"):
		await _check_map_clearance(data, cam)
	else:
		print("traffic bodies: level cases skipped (no game/map/index.res; step trafficlevels runs them)")
	if verbose:
		print("traffic bodies: %.1f µs a step" % (float(usec) / (60 * SECONDS)))
	for c in root.get_children():
		c.queue_free()
	await process_frame
	if problems.is_empty():
		print("check_traffic_bodies: OK (PT-66 setup stayed idle; %d s at %s: most %d cars in %.0f m, %d crowded steps, the %d nearest bodied every step, no body handed over; %.1f µs a step)" % [
				SECONDS, AT, most, Traffic.BODY_RANGE, crowded, Traffic.BODIES, float(usec) / (60 * SECONDS)])
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_traffic_bodies: %d problems" % problems.size())
		quit(1)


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
		_check_family("BUS day " + level, Models.bus_mesh(rich), 780 if rich else 700, 1600 if rich else 1528, Traffic.Kind.BUS)
		_check_family("BUS night " + level, Traffic.night_bus_mesh(rich), 820 if rich else 740, 1750 if rich else 1723, Traffic.Kind.BUS)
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
		if uv.x < Models.PAINT or uv.x > Models.DRESS_WEDDING or uv != base.uv[j + 1] or uv != base.uv[j + 2]:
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


const PARENT_SPAWN_DIGEST := "81dcf6952fe276e04798f285cb0301c547ad784eed78d7897c3dbc85477da916"
const PARENT_PAINT_DIGEST := "bf717947146aba701ad83292420eec5ea7337ac785e94ca4ec062c0bf14c7167"


func _check_spawn_contract(data: Dictionary, map: Node3D, cam: Camera3D) -> void:
	var first := ""
	for repeat in 2:
		var graph := LaneGraph.new(data["graph"], map)
		var traffic := Traffic.new()
		root.add_child(traffic)
		traffic.set_process(false)
		traffic.set_physics_process(false)
		await traffic.setup(graph, map, cam, {})
		var digests := _spawn_digests(traffic)
		if repeat == 0:
			_check_pooled_looks(traffic)
		if digests[0] != PARENT_SPAWN_DIGEST:
			problems.append("spawn digest differs from the parent " + digests[0])
		if digests[1] != PARENT_PAINT_DIGEST:
			problems.append("spawn paint digest differs from the parent " + digests[1])
		if repeat == 0:
			first = digests[1]
		elif digests[1] != first:
			problems.append("same-seed traffic looks diverged after pool reuse")
		traffic.free()
	print("traffic spawn digest %s; same-seed paint digest %s" % [PARENT_SPAWN_DIGEST, first])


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
		rows.append("%d,%d,%d,%d,%d,%d,%d,%.4f,%.4f,%.4f" % [
				attempt, d.kind, d.shape, d.edge, d.lane, d.dress, d.crazy, d.s, d.speed_factor, d.accel_factor])
		var packed := d.upload_paint
		looks.append(str(packed))
		var generated := d.kind == Traffic.Kind.CAR and d.dress == Traffic.DRESS_NONE
		if generated:
			seen[Vector2i(d.shape, floori(packed.r * 0.5))] = true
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
	if count <= 0 or count % 3 != 0 or count / 3 > tri_cap or vertices.size() > vert_cap:
		problems.append("%s: %d triangles and %d vertices exceed caps %d / %d" % [
				label, count / 3, vertices.size(), tri_cap, vert_cap])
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


## A clear start (F 2026-12-14, Traffic BEHIND_*): a new game's first fill around a standing
## player's car, then CLEAR_SECONDS s with the car still. No traffic car may wait in the lane
## behind it longer than CLEAR_WAIT s at the guided start (First10.START, put on its kerb lane as
## main.gd _put_at_kerb does) or CLEAR_WAIT_ANY s at CLEAR_SPOTS other main-road spots (a queue at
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
		var traffic := Traffic.new()
		root.add_child(traffic)
		traffic.setup(g, map, cam, {})
		traffic.set_process(false)
		traffic.set_physics_process(false)
		traffic.player_on_road = true
		traffic.player_pos = Vector3(p.x, y, p.y)
		traffic.player_vel = Vector3.ZERO
		var focus := Vector3(p.x, y, p.y)
		cam.global_transform = Transform3D(Basis.IDENTITY, focus + Vector3(0.0, 80.0, 60.0)).looking_at(focus, Vector3.UP)
		var waited := {}
		var early := 0
		var t_us := 0
		for f in 60 * CLEAR_SECONDS:
			var t0 := Time.get_ticks_usec()
			traffic.call("_process", 1.0 / 60.0)
			t_us += Time.get_ticks_usec() - t0
			for d in traffic.drivers():
				if d.ghost or d.v > 0.5:
					continue
				var rel := p - Vector2(d.pos.x, d.pos.z)
				var along := rel.dot(way)
				if along <= 0.0 or along > CLEAR_BEHIND or absf(rel.cross(way)) > CLEAR_LANE or absf(d.pos.y - y) > 3.0:
					continue
				waited[d] = float(waited.get(d, 0.0)) + 1.0 / 60.0
				if f < 60.0 * CLEAR_FIRST:
					early += 1
		var most := 0.0
		for d in waited:
			most = maxf(most, waited[d])
		worst = maxf(worst, most)
		if verbose:
			print("clear start at %s (%s): longest wait behind %.1f s, %d early frames, %.1f µs a step" % [at, g.e_name[e], most, early, float(t_us) / (60 * CLEAR_SECONDS)])
		if early > 0:
			problems.append("clear start at %s (%s): a car waits behind the standing player in the first %.0f s" % [at, g.e_name[e], CLEAR_FIRST])
		elif most > (CLEAR_WAIT if spot == spots[0] else CLEAR_WAIT_ANY):
			problems.append("clear start at %s (%s): a car waited %.1f s behind the standing player" % [at, g.e_name[e], most])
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
	traffic.remove(d)
	var reused := traffic.add_police(0, 0, traffic.graph.e_s0[0])
	if reused != d or reused.squeeze != 0.0 or reused.pass_t != 0.0 or reused.cross_ignore != 0.0 or reused.cross_wait != 0.0:
		problems.append("CH-10: a reused driver kept its avoidance timers")
	traffic.remove(reused)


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

	var traffic := Traffic.new()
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
	game.car.free()
	game.map.free()
	game.free()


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
	var traffic := Traffic.new()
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
		problems.append("CH-07 race: physical retry, leg advance or finish order failed")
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
func _check_driver_clearance(map: Node3D, cam: Camera3D) -> void:
	var data := {"nodes": [0.0, 0.0, 200.0, 0.0, 400.0, 0.0], "scc": [1, 1, 1],
		"ctrl": [], "poles": [], "portals": [], "edges": [
			{"a": 0, "b": 1, "p": [0.0, 0.0, 200.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 199.0},
			{"a": 1, "b": 2, "p": [200.0, 0.0, 400.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 199.0},
		]}
	var g := LaneGraph.new(data, map)
	var traffic := Traffic.new()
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
	_check_tram_crossing(traffic, car)
	_check_moving_tram(traffic, car)
	_check_player_level(traffic, car)
	traffic.queue_free()
	await process_frame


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
	traffic.player_on_road = false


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


func _check_map_clearance(data: Dictionary, cam: Camera3D) -> void:
	var map: Node3D
	if ResourceLoader.exists("res://map/index.res"):
		map = (load("res://map/index.res") as PackedScene).instantiate()
		map.data = map.index_data
		map.hydrate_heights()
	else:
		map = Main.MapBuilder.new()
		map.setup_streamed(data, ShaderMaterial.new(), ShaderMaterial.new())
	root.add_child(map)
	var g := LaneGraph.new(map.data["graph"], map)
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	var car := Node3D.new()
	traffic.add_child(car)
	_check_ramp(traffic, car)
	_check_ramp_pass(traffic, car)
	_check_bridge_tram(traffic, car)
	traffic.queue_free()
	map.queue_free()
	await process_frame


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
	for node: Node in [obstacle, game.car, game.hud, game.map, game]:
		node.free()


class BlockedTow extends Main:
	func _lane_spot(at: Vector3, yaw: float) -> Array:
		return [at, yaw]

	func _node_spot(_at: Vector3) -> Array:
		return [Vector3(40.0, 0.0, 0.0), 0.0]
