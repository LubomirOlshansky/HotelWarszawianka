extends SceneTree
## Five full heats at 20 Hz, directed top-speed contacts, the baked city's hulls and the venue's
## focus and car handback. The renderer's height equation is checked using the sheet's uniforms.

const Sim := preload("res://scripts/river/river_sim.gd")
const View := preload("res://scripts/river/river_view.gd")
const Scene := preload("res://scripts/river/river_scene.gd")
const Race := preload("res://scripts/river_race.gd")
const Eye := preload("res://scripts/eye_view.gd")
const Venues := preload("res://scripts/venues.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Car := preload("res://scripts/car.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Fakes := preload("res://tools/fakes.gd")
const FRAME := 0.05
const STYLES := ["careful", "full", "beginner", "gaps", "outside"]

class RaceHud extends Fakes.Hud:
	var race_view := false

var _issues: Array[String] = []
var _data: Dictionary
var _bytes: PackedByteArray
var _width: int
var _origin: Vector2
var _pixel: float
var _focus := Vector3.INF
var _driven := PackedVector2Array()
var _careful_margin := 0.0
var _careful_jumps := 0
var _largest_overlap := 0.0


func _initialize() -> void:
	_run.call_deferred()


func _ok(rules: bool, description: String) -> void:
	if not rules:
		_issues.append(description)


func _run() -> void:
	var began := Time.get_ticks_msec()
	var course: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/river_race.json"))
	_bytes = FileAccess.get_file_as_bytes("res://map/water.bin")
	if not course is Dictionary or _bytes.size() < 20:
		print("check_river_race: FAIL course or city water is missing (tools/setup_map.sh)")
		quit(1)
		return
	_data = course
	_width = _bytes.decode_u32(0)
	_origin = Vector2(_bytes.decode_float(8), _bytes.decode_float(12))
	_pixel = _bytes.decode_float(16)
	var lap := float(_data["length"])
	_ok(lap >= 1670.0 and lap <= 1710.0, "lap is %.1f m" % lap)
	var heat := _new_heat()
	_contacts(heat)
	_pace(heat)
	_venue()
	var results := {}
	var ranks := {}
	for style: String in STYLES:
		results[style] = _play(style, ranks)
	print("hull contacts: maximum driven overlap %.3f m" % _largest_overlap)
	await _city(heat)
	var careful: Sim.Hull = results["careful"]
	var full: Sim.Hull = results["full"]
	var beginner: Sim.Hull = results["beginner"]
	var gaps: Sim.Hull = results["gaps"]
	if careful.laps.size() == 2 and full.laps.size() == 2:
		var difference := (full.finish_time - careful.finish_time) / 2.0
		_ok(difference >= 2.0 and difference <= 3.0, "full gas vs careful averages %+.2f s/lap (want +2 to +3)" % difference)
		for seconds in careful.laps:
			_ok(seconds >= 44.0 and seconds <= 52.0, "careful lap %.2f s (want 44–52)" % seconds)
	for seconds in beginner.laps:
		_ok(seconds < 62.0, "beginner lap %.2f s (want under 62)" % seconds)
	if careful.finish_time > 0.0:
		_ok(careful.near_time / careful.finish_time >= 0.60, "careful near a rival %.1f%% (want 60%%)" % (100.0 * careful.near_time / careful.finish_time))
		_ok(_careful_margin >= 0.3 and _careful_margin <= 2.0, "careful winning margin %.2f s (want 0.3–2 s)" % _careful_margin)
		_ok(_careful_jumps == 2, "careful uses the jetty on both laps")
	_ok(_largest_overlap <= 0.05, "moving race hulls overlapped by %.2f m" % _largest_overlap)
	if beginner.finish_time > 0.0:
		_ok(beginner.near_time / beginner.finish_time >= 0.65, "beginner near a rival %.1f%% (want 65%%)" % (100.0 * beginner.near_time / beginner.finish_time))
	_ok(gaps.gap_count >= 6, "the gaps pilot must pass the three marked gaps on both laps")
	_ok(ranks.size() == 4, "the pilots encounter all four places")
	var elapsed := (Time.get_ticks_msec() - began) * 0.001
	_ok(elapsed < 60.0, "guard took %.2f seconds (want under 60)" % elapsed)
	for issue in _issues:
		print("FAIL: " + issue)
	print("check_river_race: %s (%.2f s)" % ["OK" if _issues.is_empty() else "FAIL", elapsed])
	quit(0 if _issues.is_empty() else 1)


func _new_heat(style := "") -> Sim:
	var heat := Sim.new()
	heat.setup(_data, 2, 0.0, style)
	return heat


func _wet(p: Vector2) -> bool:
	var cell := (p - _origin) / _pixel
	var x := floori(cell.x)
	var z := floori(cell.y)
	var index := 20 + (x + z * _width) * 4
	return x >= 0 and x < _width and z >= 0 and index < _bytes.size() and _bytes[index] > 0


func _play(style: String, ranks: Dictionary) -> Sim.Hull:
	var heat := _new_heat(style)
	var hull := heat.boats[0]
	var camera := View.new()
	var pose := Transform3D.IDENTITY
	var aspect := 16.0 / 9.0
	heat.seen = func(p: Vector2) -> bool:
		var v := _camera_pose(camera, heat, 0.0, aspect).affine_inverse() * Vector3(p.x, 0.0, p.y)
		var width := -v.z * tan(deg_to_rad(camera.lens * 0.5))
		return v.z < -0.3 and v.z > -140.0 and absf(v.x) <= width * aspect and absf(v.y) <= width
	var off_water := ""
	var beyond := ""
	var last_rank := 0
	var changes := 0
	var last_air := 0.0
	var max_x := 0.0
	var min_y := 1.0
	var max_y := 0.0
	var lowest := 0.0
	for _frame in 2900:
		heat.advance(FRAME, Vector3.ZERO)
		pose = _camera_pose(camera, heat, FRAME, aspect)
		var viewing := pose.affine_inverse()
		var centre := viewing * Vector3(hull.pos.x, 0.18 + hull.lift() + heat.ramp_height(hull), hull.pos.y)
		var stern := hull.pos - hull.forward() * float(Sim.HALF_LENGTH[0])
		var aft := viewing * Vector3(stern.x, 0.02 + hull.lift(), stern.y)
		var scale := tan(deg_to_rad(camera.lens * 0.5))
		max_x = maxf(max_x, absf(centre.x / (-centre.z * scale * aspect) * 0.5))
		var y := 0.5 - centre.y / (-centre.z * scale) * 0.5
		min_y = minf(y, min_y)
		max_y = maxf(y, max_y)
		lowest = maxf(lowest, 0.5 - aft.y / (-aft.z * scale) * 0.5)
		if style == "careful" and hull.air_total > 0.8 and hull.air > last_air:
			_careful_jumps += 1
			_ok(hull.air_total <= 1.0, "jetty airtime stays in the 0.8–1.0 s window")
		last_air = hull.air
		for a in heat.boats.size():
			for b in range(a + 1, heat.boats.size()):
				if heat.boats[a].pos.distance_squared_to(heat.boats[b].pos) < 7.6 * 7.6:
					_largest_overlap = maxf(_largest_overlap, heat.overlap(heat.boats[a], heat.boats[b]))
		var rank := heat.place(hull)
		ranks[rank] = true
		if last_rank != 0 and last_rank != rank:
			changes += 1
		last_rank = rank
		for boat in heat.boats:
			if _frame % 8 == 0:
				_driven.append(boat.pos)
			if off_water == "" and not _wet(boat.pos):
				off_water = "%s at %.1f m (%s)" % [Sim.KINDS[boat.kind], boat.s, str(boat.pos)]
			var row: Array = heat.data["line"][boat.segment]
			var next: Array = heat.data["line"][(boat.segment + 1) % heat.data["line"].size()]
			if beyond == "" and (boat.offset < -maxf(row[2], next[2]) - 0.22 or boat.offset > maxf(row[3], next[3]) + 0.22):
				beyond = "%s at %.1f m, offset %.2f" % [Sim.KINDS[boat.kind], boat.s, boat.offset]
		if hull.finish_time > 0.0:
			break
	if style == "careful":
		_ok(max_x <= 0.20 and lowest <= 0.98, "chase framing loses the hull (centre x %.3f, stern y %.3f)" % [max_x, lowest])
		print("camera: centre x up to %.1f%% from middle, centre y %.1f–%.1f%%, stern y at most %.1f%%" % [max_x * 100, min_y * 100, max_y * 100, lowest * 100])
		if hull.finish_time > 0.0:
			for i in 420:
				heat.advance(FRAME, Vector3.ZERO)
				for rival: Sim.Hull in heat.boats.slice(1):
					if rival.finish_time > 0.0:
						var margin := rival.finish_time - hull.finish_time
						_careful_margin = margin if _careful_margin == 0.0 else minf(_careful_margin, margin)
				if _careful_margin != 0.0:
					break
			print("careful: winner margin %+.2f s, jetty launches %d" % [_careful_margin, _careful_jumps])
	_ok(off_water == "", "%s left the river: %s" % [style, off_water])
	_ok(beyond == "", "%s crossed an edge: %s" % [style, beyond])
	_ok(hull.laps.size() == 2, "%s finished %d laps, last at %.1f m" % [style, hull.laps.size(), hull.s])
	_ok(hull.longest_quiet <= 6.01, "%s has %.2f s without a decision (want at most 6)" % [style, hull.longest_quiet])
	var lap_times := PackedStringArray()
	for seconds in hull.laps:
		lap_times.append("%.2f" % seconds)
	print("%-8s  laps %s  longest quiet %.2f s  rival within 40 m %.1f%%  place %d (%d changes)  gaps %d  resets %d" % [
			style, ", ".join(lap_times), hull.longest_quiet, hull.near_time * 100.0 / (hull.finish_time if hull.finish_time > 0.0 else heat.time), heat.place(hull), changes, hull.gap_count, hull.resets])
	heat.seen = Callable()
	return hull


func _camera_pose(camera: View, heat: Sim, dt: float, aspect: float) -> Transform3D:
	var hull := heat.boats[0]
	var lead := clampf(hull.vel.length() * View.LOOK, 9.0, 34.0)
	return camera.pose(Vector3(hull.pos.x, 0.19, hull.pos.y), hull.yaw, heat.direction(hull.s + lead), hull.steering,
			hull.burning > 0.0 and not hull.scraping, hull.lift() + heat.ramp_height(hull), dt, aspect)


func _pace(heat: Sim) -> void:
	var player := heat.boats[0]
	var rival := heat.boats[1]
	var base: float = Sim.PACE[1]
	player.progress = 800.0
	player.pos = Vector2.ZERO
	rival.progress = 900.0
	rival.pos = Vector2(100.0, 0.0)
	_ok(is_equal_approx(heat._rival_pace(rival), base * 0.88), "an unseen leader can ease up by 12%")
	rival.progress = 700.0
	_ok(is_equal_approx(heat._rival_pace(rival), base * 1.12), "an unseen follower can gain 12%")
	heat.seen = func(_p: Vector2) -> bool: return true
	_ok(is_equal_approx(heat._rival_pace(rival), base), "a visible rival holds its own pace")
	heat.seen = Callable()
	rival.progress = 775.0
	_ok(is_equal_approx(heat._rival_pace(rival), base), "no pace adjustment within 25 m along the course")
	rival.progress = 700.0
	rival.pos = Vector2(25.0, 0.0)
	_ok(is_equal_approx(heat._rival_pace(rival), base), "no pace adjustment within 25 m across the booms")
	rival.pos = Vector2(100.0, 0.0)
	player.progress = heat.length * heat.laps_to_run - 200.0
	_ok(is_equal_approx(heat._rival_pace(rival), base), "no pace adjustment in the final 200 m")


func _city(heat: Sim) -> void:
	var packed := load("res://map/index.res") as PackedScene if ResourceLoader.exists("res://map/index.res") else null
	_ok(packed != null, "prebuilt city index is needed for the physics check")
	if packed == null:
		return
	var map: Node3D = packed.instantiate()
	root.add_child(map)
	map.hydrate_heights()
	for x in [0, 1]:
		for z in [-1, -2, -3]:
			var path := "res://map/sectors/s_%d_%d.scn" % [x, z]
			var sector := load(path) as PackedScene if ResourceLoader.exists(path) else null
			_ok(sector != null, "missing sector %d, %d" % [x, z])
			if sector != null:
				map.add_child(sector.instantiate())
	await physics_frame
	await physics_frame
	var at := heat.point(0.0)
	var level: float = map.terrain_height(at.x, at.y)
	var space := map.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var probe := SphereShape3D.new()
	probe.radius = 1.20
	query.shape = probe
	var hulls_seen := 0
	for row: Array in _data["hulls"]:
		var at_hull := Vector2(row[2], row[3])
		var across := Vector2(row[5], -float(row[4])) * float(row[7])
		if _overlaps_hull(space, query, at_hull + across, level) or _overlaps_hull(space, query, at_hull - across, level):
			hulls_seen += 1
	_ok(hulls_seen > 0, "city physics returned no moored hull at all")
	for row: Array in _data["line"]:
		var p := Vector2(row[0], row[1])
		_ok(not _overlaps_hull(space, query, p, level), "baked city hull or pier in the centre of the lane at %s" % p)
	var overlaps := PackedStringArray()
	var found := 0
	for p in _driven:
		if _overlaps_hull(space, query, p, level):
			found += 1
			if overlaps.size() < 5:
				overlaps.append(str(p))
	_ok(found == 0, "%d driven samples intersect baked city hulls or piers, first at %s" % [found, ", ".join(overlaps)])
	print("city: physics checked %d centreline and %d driven samples, found %d/%d mapped hulls" % [
			_data["line"].size(), _driven.size(), hulls_seen, _data["hulls"].size()])
	map.free()


func _overlaps_hull(space: PhysicsDirectSpaceState3D, query: PhysicsShapeQueryParameters3D, p: Vector2, level: float) -> bool:
	query.transform.origin = Vector3(p.x, level + 0.2, p.y)
	for hit in space.intersect_shape(query, 16):
		var body: Object = hit["collider"]
		if body.get_meta(&"solid", &"") in [&"landmark", &"pier"]:
			return true
	return false


func _point_hull(heat: Sim, s: float, offset: float, velocity: Vector2) -> Sim.Hull:
	var hull := Sim.Hull.new()
	hull.s = s
	hull.clean = s
	hull.segment = heat.index_at(s)
	hull.offset = offset
	hull.pos = heat.point(s, offset)
	hull.vel = velocity
	hull.yaw = Sim.angle(velocity.normalized())
	return hull


func _contacts(heat: Sim) -> void:
	var edge_checks := 0
	for at: float in [92.0, 390.0, 770.0, 810.0, 980.0, 1320.0, 1650.0]:
		var dir := heat.direction(at)
		var right := Vector2(-dir.y, dir.x)
		var row: Array = _data["line"][heat.index_at(at)]
		for side: float in [-1.0, 1.0]:
			var width := float(row[2] if side < 0.0 else row[3])
			var hull := _point_hull(heat, at, side * (width - 3.9), right * 52.0 * side)
			for i in 3:
				heat.drive(hull, Vector3(0, 0, 1), false)
			_ok(absf(hull.offset) < width and _wet(hull.pos), "52 m/s edge hit at %.0f m, side %.0f" % [at, side])
			edge_checks += 1
	var pier := Vector2(582.6, -790.7)
	_shoot(heat, 430.0, pier, 2.0, "bridge pier")
	for row: Array in _data["props"]:
		if row[0] == "water_tram":
			_shoot(heat, float(row[1]), Vector2(row[2], row[3]), 3.0, "moored water tram")
	var stopped := _point_hull(heat, 130.0, 0.0, heat.direction(130.0))
	heat.time = 3.0
	heat.recover(stopped)
	for i in 91:
		heat.drive(stopped, Vector3(0, 0, 1), false)
		heat._race(stopped)
	_ok(stopped.recovering == 0.0 and stopped.resets == 1 and stopped.vel.length() > 0.0,
			"an idle hull resumes drive after one 1.5 s recovery")
	var lead := heat.boats[0]
	var follower := heat.boats[1]
	for i in [2, 3]:
		heat.boats[i].pos = Vector2(-500.0, -500.0)
	lead.pos = Vector2(120.0, 120.0)
	lead.yaw = 0.0
	lead.vel = Vector2(0.0, 35.0)
	follower.pos = lead.pos + Vector2(1.2, -4.0)
	follower.yaw = 0.0
	follower.vel = Vector2(0.0, 40.0)
	var separation := lead.pos.distance_squared_to(follower.pos)
	heat._touches()
	_ok(lead.bump == 1 and follower.bump == 1 and lead.vel.length() > 34.0 and follower.vel.length() > 39.0
			and lead.pos.distance_squared_to(follower.pos) > separation and heat.overlap(lead, follower) <= 0.01,
			"boat-to-boat contact is a soft push with no remaining overlap")
	lead.pos = Vector2(120.0, 120.0)
	lead.yaw = 0.0
	lead.vel = Vector2(0.0, 52.0)
	follower.pos = lead.pos + Vector2(0.01, 7.05)
	follower.yaw = PI
	follower.vel = Vector2(0.0, -52.0)
	for frame in 3:
		for step in 3:
			lead.pos += lead.vel * Sim.STEP
			follower.pos += follower.vel * Sim.STEP
			heat._touches()
			_ok(heat.overlap(lead, follower) <= 0.01, "no hull overlap during a 52 m/s head-on pass")
	_ok(absf(lead.pos.x - follower.pos.x) >= 2.0 * Sim.RADIUS and lead.vel.length() >= 51.0 and follower.vel.length() >= 51.0,
			"two oncoming boats at 52 m/s must pass on opposite sides without losing their drive")

	for i in range(1, 5):
		lead.progress = 100.0
		for j in range(1, 4):
			heat.boats[j].progress = 110.0 if j < i else 90.0
		_ok(heat.place(lead) == i, "place %d can be made and lost by changing track order" % i)
	print("contacts: %d edge probes, a city pier, the tram and a moving boat pair" % edge_checks)


func _shoot(heat: Sim, s: float, target: Vector2, radius: float, label: String) -> void:
	var dir := heat.direction(s)
	var reach := Vector2(-dir.y, dir.x)
	var hull := _point_hull(heat, s, 0.0, reach * 52.0)
	hull.pos = target - reach * (radius + 3.8)
	heat.track(hull)
	for i in 3:
		heat.drive(hull, Vector3(0, 0, 1), false)
	_ok((hull.pos - target).dot(reach) <= -radius and hull.vel.length() < 27.0, "52 m/s through %s" % label)


func _venue() -> void:
	Gamepad.install()
	var world := Node3D.new()
	root.add_child(world)
	var car := Car.new()
	var hud := RaceHud.new()
	var map := Fakes.BuilderMap.new()
	var eye := Eye.new()
	var sun := DirectionalLight3D.new()
	var cam := Camera3D.new()
	for node in [map, car, hud, sun, cam]:
		world.add_child(node)
	var at := Transform3D(Basis(Vector3.UP, 0.37), Vector3(12, 3, -23))
	car.global_transform = at
	car.collision_layer = 3
	car.collision_mask = 11
	car.vel = Vector3(1, 0, 2)
	var ctx := GameCtx.new()
	ctx.world = world
	ctx.hud = hud
	ctx.car = car
	ctx.map = map
	ctx.focus_at = func(p: Vector3) -> void: _focus = p
	ctx.cut_view = func() -> void: _focus = car.position
	ctx.seen = cam.is_position_in_frustum
	ctx.venue_lens = func(c: Camera3D, xf: Transform3D, fov: float) -> void: eye.venue_lens(c, sun, Tiers.LOW, xf, fov)
	var activity := Race.new()
	activity.install(ctx)
	world.add_child(activity)
	activity.setup_in(ctx)
	var venues := Venues.new()
	venues.join("river", activity, "boat")
	activity._parse("go:still:nohud:bot:beginner:laps:1:from:819.2481")
	activity.start()
	var viewed := venues.view(cam, 0.0, FRAME)
	var scene := activity._scene as Scene
	if scene == null:
		_ok(false, "venue did not mount its scene")
		world.free()
		return
	var hull := scene.sim.boats[0]
	_ok(viewed and eye.on and venues.sound_mode() == "boat" and cam.projection == Camera3D.PROJECTION_PERSPECTIVE
			and is_equal_approx(cam.fov, 56.0) and is_equal_approx(cam.far, 140.0), "the river uses the shared Low lens and boat sound")
	_ok(absf(hull.s - 819.2481) < 0.02 and _focus.is_equal_approx(scene.at(hull, activity._grid)) and _focus.is_equal_approx(car.position),
			"at the sprat, the streamer and car must follow the player hull")
	_ok(hud.status == "" and hud.hint_en == "", ":still hides the first-start instruction")
	_ok(not car.visible and car.process_mode == Node.PROCESS_MODE_DISABLED and car.collision_mask == 0 and hud.race_view and not hud.visible,
			"the hidden proxy and race HUD are in effect")
	_wave_height(scene)
	activity._grid = 0.0
	scene.sim.driver = ""
	hull.energy = 200.0
	hud.nitro_held = true
	activity._run_tick(FRAME)
	_ok(is_equal_approx(hull.energy, 100.0) and hull.burning > 2.2, "a boost press spends one charge")
	hull.burning = 0.0
	activity._run_tick(FRAME)
	_ok(is_equal_approx(hull.energy, 100.0) and hull.burning == 0.0, "holding boost will not fire a second charge")
	activity.recover_player()
	var clean := scene.sim.point(hull.clean, hull.clean_offset)
	_ok(hull.pos.is_equal_approx(clean) and is_equal_approx(hull.recovering, 1.5), "recovery uses the last clean point for at most 1.5 s")
	hull.progress = scene.sim.length - 199.0
	activity._show_status("0:01")
	_ok(hud.status == "Ostatnia prosta" and hud.hint_en == "Home straight", "the last 200 m display the home-straight line")
	scene.sim.time += 4.1
	activity._show_status("0:05")
	_ok(hud.status == "" and hud.hint_en == "", "the home-straight line appears once")
	activity.abort()
	eye.release(cam, sun)
	_ok(venues.inside_name() == "" and not eye.on and car.global_transform.is_equal_approx(at) and car.collision_layer == 3
			and car.collision_mask == 11 and car.visible and car.vel == Vector3(1, 0, 2) and not hud.race_view and hud.visible,
			"✕ restores the car, HUD and city lens")
	world.free()


func _wave_height(scene: Scene) -> void:
	var wave := scene.sim.waves
	wave.set_tub(Vector2(580.0, -810.0), Vector2(0.6, 0.8), 26.0)
	var material := scene.water.material_override as ShaderMaterial
	for t: float in [0.0, 1.3, 11.7]:
		wave.uniforms(material, t)
		var chop: Vector4 = material.get_shader_parameter("chop")
		var cross_chop: Vector4 = material.get_shader_parameter("cross_chop")
		var crest: Vector4 = material.get_shader_parameter("crest")
		var tub: Vector4 = material.get_shader_parameter("tub")
		var wake: Vector4 = material.get_shader_parameter("wake")
		var gain: float = material.get_shader_parameter("wake_gain")
		var marks: Array[Vector4] = []
		for key: String in ["crest_a", "crest_b", "crest_c"]:
			marks.append(material.get_shader_parameter(key))
		var probes: Array[Vector2] = [Vector2(574.6, -817.2), Vector2(600.0, -790.0), Vector2(350.0, -1010.0)]
		for m in marks:
			probes.append(Vector2(m.x, m.y))
			probes.append(Vector2(m.x + m.z * 0.8, m.y + m.w * 0.8))
		for p in probes:
			var draw := chop.x + chop.y + 0.001 + sin(Vector2(chop.z, cross_chop.x).dot(p) + t * cross_chop.z) * chop.x
			draw += sin(Vector2(cross_chop.y, chop.w).dot(p) + t * cross_chop.w) * chop.y
			var high := 0.0
			for m in marks:
				var d := p - Vector2(m.x, m.y)
				var direction := Vector2(m.z, m.w)
				high = maxf(high, maxf(0.0, 1.0 - absf(d.dot(direction)) / crest.y) *
						maxf(0.0, 1.0 - absf(direction.cross(d)) / crest.z))
			var d := p - Vector2(wake.x, wake.y)
			var heading := Vector2(wake.z, wake.w)
			var ramp := (maxf(0.0, 1.0 - absf(-d.dot(heading) - tub.y) / tub.y) *
					maxf(0.0, 1.0 - absf(heading.cross(d)) / tub.z))
			draw += high * crest.x + ramp * gain * tub.x
			_ok(absf(draw - wave.height(p.x, p.y, t)) < 0.0001, "wave height differs from the sheet at %s" % p)
