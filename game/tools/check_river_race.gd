extends SceneTree
## Six full heats at 20 Hz, directed top-speed contacts, the baked city's hulls and the venue's
## focus and car handback. The renderer's height equation is checked using the sheet's uniforms.

const Sim := preload("res://scripts/river/river_sim.gd")
const View := preload("res://scripts/river/river_view.gd")
const Scene := preload("res://scripts/river/river_scene.gd")
const WaterGrid := preload("res://scripts/river/river_water_grid.gd")
const Bank := preload("res://scripts/river/river_bank.gd")
const Race := preload("res://scripts/river_race.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const Eye := preload("res://scripts/eye_view.gd")
const Venues := preload("res://scripts/venues.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Hud := preload("res://scripts/hud.gd")
const Lang := preload("res://scripts/lang.gd")
const Car := preload("res://scripts/car.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Fakes := preload("res://tools/fakes.gd")
const FRAME := 0.05
const STYLES := ["careful", "full", "beginner", "gaps", "outside", "simple"]

class RaceHud extends Fakes.Hud:
	var race_view := false
	var context := 0

	func context_now() -> int:
		return context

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
	var lap_length := float(_data["length"])
	_ok(lap_length >= 1670.0 and lap_length <= 1710.0, "lap is %.1f m" % lap_length)
	var heat := _new_heat()
	_contacts(heat)
	_turns_and_recovery()
	_rivals_beside_player()
	_pace(heat)
	_arch_passage()
	_venue()
	await _result_layout()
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
	var simple: Sim.Hull = results["simple"]
	if careful.laps.size() == 2 and full.laps.size() == 2:
		var difference := (full.finish_time - careful.finish_time) / 2.0
		_ok(difference >= 3.5, "full gas vs careful averages %+.2f s/lap (want at least +3.5)" % difference)
		for lap in careful.laps.size():
			_ok(full.laps[lap] - careful.laps[lap] >= 2.5, "full gas vs careful on lap %d: %+.2f s (want at least +2.5)" % [lap + 1, full.laps[lap] - careful.laps[lap]])
			_ok(careful.laps[lap] >= 44.0 and careful.laps[lap] <= 52.0, "careful lap %.2f s (want 44–52)" % careful.laps[lap])
	_ok(full.place > 1, "full gas must finish behind the winner")
	_ok(simple.place >= 1 and simple.place <= 3, "simple finished in place %d (want 1–3)" % simple.place)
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


func _in_lens(inverse: Transform3D, p: Vector3, scale: float, aspect: float) -> bool:
	var v := inverse * p
	var width := -v.z * scale
	return v.z < -0.3 and v.z > -140.0 and absf(v.x) <= width * aspect and absf(v.y) <= width


func _play(style: String, ranks: Dictionary) -> Sim.Hull:
	var heat := _new_heat(style)
	var hull := heat.boats[0]
	var camera := View.new()
	var pose := Transform3D.IDENTITY
	var aspect := 16.0 / 9.0
	heat.seen = func(p: Vector2) -> bool:
		return _in_lens(_camera_pose(camera, heat, 0.0, aspect).affine_inverse(),
				Vector3(p.x, 0.0, p.y), tan(deg_to_rad(camera.lens * 0.5)), aspect)
	var off_water := ""
	var beyond := ""
	var last_rank := 0
	var changes := 0
	var last_air := 0.0
	var max_x := 0.0
	var min_y := 1.0
	var max_y := 0.0
	var lowest := 0.0
	var return_frames := PackedInt32Array([0, 0])
	var bow_frames := PackedInt32Array([0, 0])
	var szymek_frames := PackedInt32Array([0, 0])
	var rail_passes := 0
	var last_gap := 0.0
	var max_step := 0.0
	var max_pace := 0.0
	var home_pace := 0.0
	var previous := PackedVector2Array()
	for boat in heat.boats:
		previous.append(boat.pos)
	for _frame in 2900:
		heat.advance(FRAME, Vector3.ZERO)
		pose = _camera_pose(camera, heat, FRAME, aspect)
		var viewing := pose.affine_inverse()
		var centre := viewing * Vector3(hull.pos.x, 0.18 + hull.lift() + heat.ramp_height(hull), hull.pos.y)
		var stern := hull.pos - hull.forward() * float(Sim.HALF_LENGTH[0])
		var aft := viewing * Vector3(stern.x, 0.02 + hull.lift(), stern.y)
		var scale := tan(deg_to_rad(camera.lens * 0.5))
		if style == "careful":
			var szymek := heat.boats[1]
			var gap := szymek.progress - hull.progress
			if hull.s >= _data["hairpins"][1][0] - 45.0 and last_gap > 0.0 and gap <= 0.0 and hull.offset > szymek.offset:
				rail_passes += 1
			last_gap = gap
		if style == "careful" and hull.s >= _data["hairpins"][0][1] and hull.s < _data["hairpins"][1][0]:
			var lap := hull.laps.size()
			var ahead := false
			return_frames[lap] += 1
			for rival: Sim.Hull in heat.boats.slice(1):
				var gap := rival.progress - hull.progress
				var bow := Vector3(rival.pos.x, rival.lift() + 0.8, rival.pos.y)
				if gap > 3.0 and gap <= 60.0 and _in_lens(viewing, bow, scale, aspect):
					ahead = true
					if rival.kind == 1 and gap >= 12.0 and gap <= 30.0:
						szymek_frames[lap] += 1
			bow_frames[lap] += int(ahead)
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
			if style == "careful":
				max_step = maxf(max_step, boat.pos.distance_to(previous[boat.kind]))
				previous[boat.kind] = boat.pos
				var change := absf(boat.pace / float(Sim.PACE[boat.kind]) - 1.0)
				max_pace = maxf(max_pace, change)
				if maxf(boat.progress, hull.progress) >= heat.length * heat.laps_to_run - Sim.HOME:
					home_pace = maxf(home_pace, change)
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
		_ok(changes >= 4, "careful changed places %d times (want at least 4)" % changes)
		_ok(rail_passes == 2, "careful passed Szymek on the inside at the railway %d times" % rail_passes)
		_ok(heat.place(hull) == 1, "careful finished in place %d" % heat.place(hull))
		_ok(max_step <= 3.2, "a careful heat hull moved %.2f m in 50 ms" % max_step)
		_ok(max_pace <= 0.12001 and home_pace < 0.0002, "rival pace deviated %.3f%% overall and %.3f%% in the final 200 m" % [100.0 * max_pace, 100.0 * home_pace])
		for lap in return_frames.size():
			var visible := 100.0 * bow_frames[lap] / maxi(1, return_frames[lap])
			var szymek := 100.0 * szymek_frames[lap] / maxi(1, return_frames[lap])
			_ok(visible >= 55.0, "return lap %d: rival ahead in frame %.1f%% (want 55%%)" % [lap + 1, visible])
			_ok(szymek >= 55.0, "return lap %d: Szymek in frame at 12–30 m %.1f%% (want 55%%)" % [lap + 1, szymek])
			print("return lap %d: rival ahead in frame %.1f%%, Szymek in frame at 12–30 m %.1f%%" % [lap + 1, visible, szymek])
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
	print("%-8s  laps %s  longest quiet %.2f s  rival within 40 m %.1f%%  place %d (%d changes)  gaps %d  resets %d  clean turns %d" % [
			style, ", ".join(lap_times), hull.longest_quiet, hull.near_time * 100.0 / (hull.finish_time if hull.finish_time > 0.0 else heat.time), heat.place(hull), changes, hull.gap_count, hull.resets, hull.clean_turns])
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
	rival.s = 500.0
	player.progress = 800.0
	player.pos = Vector2.ZERO
	rival.progress = 900.0
	rival.pos = Vector2(100.0, 0.0)
	_ok(is_equal_approx(heat._rival_pace(rival), base), "an unseen leader 100 m ahead holds its pace")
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


func _arch_passage() -> void:
	var heat := _new_heat()
	for gate: Array in _data["arches"]:
		var s := float(gate[0])
		var before := s - 0.23
		var forward := heat.direction(s)
		var hull := _point_hull(heat, before, 0.0, forward * 40.0)
		hull.progress = before
		heat.drive(hull, Vector3(0, 0, 1), false)
		_ok(hull.arch_passes == 1 and hull.arch_run > 1.0, "arch at %.0f m awards a speed run" % s)
		if is_equal_approx(s, 860.0):
			for tick in 6:
				heat.drive(hull, Vector3(0, 0, 1), false)
			_ok(hull.vel.length() >= 40.5, "the sprat arch adds speed under throttle")
		hull.progress = before
		heat._arches(hull, before - 0.1)
		heat._arches(hull, before + 0.1)
		_ok(hull.arch_passes == 1, "arch at %.0f m cannot be farmed or taken backwards" % s)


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
	_shore(heat, map, level)
	map.free()


func _shore(heat: Sim, map: Node3D, level: float) -> void:
	var grid := WaterGrid.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/river_water.gdshader")
	grid.build(heat, map, level, mat)
	var bank := Bank.new()
	bank._map = map
	bank._water = level
	bank._lane(_data)
	bank._moorings(_data, map.index_data)
	bank._survey(PackedVector2Array(), _data, grid)
	var runs := bank._wall_sections()
	var longest_hull_lift := 0.0
	var inland_difference := 0.0
	var lowest_wall := INF
	for z in range(861):
		var cuts := grid.cuts(z)
		var wall := grid.extra_height(Vector2(cuts.x, z))
		inland_difference = maxf(inland_difference, absf(wall - grid.extra_height(Vector2(cuts.x - 0.48, z))))
		var chop: Vector4 = heat.waves.CHOP
		lowest_wall = minf(lowest_wall, bank._point(z).y - grid.sheet_extra_height(Vector2(cuts.x, z))
				- 2.0 * (chop.x + chop.y) - 0.001)
	for row: Array in _data["hulls"]:
		var c := Vector2(row[2], row[3])
		var axis := Vector2(row[4], row[5])
		var u := axis * float(row[6])
		var v := axis.orthogonal() * float(row[7])
		for a: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			for b: float in [-1.0, 0.0, 1.0]:
				var p := grid.local(c + u * a + v * b)
				longest_hull_lift = maxf(longest_hull_lift, grid.sheet_extra_height(p))
	for run in runs:
		_ok(run.y - run.x >= 8.0, "a quay run is shorter than 8 m")
		for s in range(int(run.x), int(run.y), Bank.STEP):
			_ok(not bank._wall_touches_hull(s, s + Bank.STEP), "a drawn quay section touches a hull at %d m" % s)
	var beach_cast := 100 - int(grid.start)
	var beach_edge := grid._shore_rows[beach_cast][0]
	_ok(beach_edge > grid.cuts(100.0).x + 5.0, "the mapped beach shore is distinct from the retaining wall")
	var mask: Texture2D = mat.get_shader_parameter("shore_mask")
	var shore_image := mask.get_image()
	if shore_image != null:
		var shore_x := roundi(beach_edge - WaterGrid.CROSS_MIN)
		_ok(shore_image.get_pixel(shore_x - 2, beach_cast).r == 0.0
				and shore_image.get_pixel(shore_x + 2, beach_cast).r == 1.0, "the race sheet stops at the mapped beach")
	var lane_lift := 0.0
	for s in range(0, floori(heat.length), 2):
		var w := heat.widths(s)
		for offset: float in [-w.x + 0.15, -w.x * 0.5, 0.0, w.y * 0.5, w.y - 0.15]:
			lane_lift = maxf(lane_lift, grid.sheet_extra_height(grid.local(heat.point(s, offset))))
	_ok(inland_difference < 0.002, "terrain behind the wall adds %.3f m of lift" % inland_difference)
	_ok(longest_hull_lift < 0.002, "a moored hull is covered by %.3f m of bank lift" % longest_hull_lift)
	_ok(lane_lift < 0.00001, "shore adds %.4f m inside the race booms" % lane_lift)
	_ok(lowest_wall >= 0.7, "coping shows %.3f m above the sheet (want 0.7 m)" % lowest_wall)
	print("water: %d quay runs, maximum moored lift %.4f m, maximum lane lift %.4f m, lowest coping %.3f m" % [
			runs.size(), longest_hull_lift, lane_lift, lowest_wall])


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
	hull.progress = s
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


func _turns_and_recovery() -> void:
	var heat := _new_heat()
	var bend: Array = _data["hairpins"][1]
	var entry := float(bend[0])
	var exit := float(bend[1])
	var rival := heat.boats[1]
	rival.energy = 100.0
	rival.before_step = entry - 0.2
	rival.progress = entry
	heat._clean_turn(rival)
	rival.progress = exit + 14.99
	heat._clean_turn(rival)
	_ok(rival.energy == 100.0, "the railway clean turn waits past the lap seam")
	rival.progress = exit + 15.0
	heat._clean_turn(rival)
	_ok(rival.energy == 150.0 and rival.clean_turns == 1, "a rival gets half a bottle after a clean turn")
	heat._clean_turn(rival)
	_ok(rival.energy == 150.0, "crossing the same turn again cannot refill the bottle")

	var player := heat.boats[0]
	player.before_step = entry - 0.1
	player.progress = entry
	heat._clean_turn(player)
	player.pos = Vector2(50.0, 50.0)
	player.yaw = 0.0
	rival.pos = player.pos + Vector2(2.0, 0.0)
	rival.yaw = 0.0
	heat._touches(false)
	player.progress = exit + 15.0
	heat._clean_turn(player)
	_ok(player.clean_turns == 1, "a rival leaning on the boat doesn't spoil a clean turn")
	player.rewarded_turns[1] = -2
	player.before_step = entry - 0.1
	player.progress = entry
	heat._clean_turn(player)
	player.touched = true
	player.progress = exit + 10.0
	heat._clean_turn(player)
	player.touched = false
	player.progress = exit + 15.0
	heat._clean_turn(player)
	_ok(player.clean_turns == 1, "a boom touched before 15 m past the exit cancels a clean turn")

	var impact_at := entry + 30.0
	var forward := heat.direction(impact_at)
	var side := Vector2(-forward.y, forward.x)
	var boom := _point_hull(heat, impact_at, heat.widths(impact_at).y, side * 18.0)
	heat._edges(boom)
	_ok(is_equal_approx(boom.drive_cut, Sim.HARD_BOOM_CUT) and boom.touched, "a hard hairpin boom hit cuts drive")
	var glancing := _point_hull(heat, impact_at, heat.widths(impact_at).y, side * 9.5)
	heat._edges(glancing)
	_ok(glancing.drive_cut == 0.0 and glancing.touched, "a light boom touch costs the clean turn without cutting drive")

	var safe := _point_hull(heat, 130.0, 9.0, heat.direction(130.0) * 4.0)
	safe.clean = 80.0
	heat._race(safe)
	_ok(safe.clean == 130.0, "a forward hull with room at the edge records a clean point")
	heat.recover(safe)
	_ok(safe.pos.is_equal_approx(heat.point(130.0)), "a reset recentres the hull at its clean distance")
	var stuck := _point_hull(heat, heat.length + 8.0, 9.0, Vector2.ZERO)
	stuck.clean = heat.length - 80.0
	heat.recover(stuck)
	_ok(is_equal_approx(stuck.progress, heat.length - 17.0) and stuck.pos.is_equal_approx(heat.point(heat.length - 17.0)),
			"even across the lap line recovery moves the hull back at most 25 m")


## A rival with the player beside it must still steer round what is moored in the lane, and two
## boats put back at the same metre must not end up inside each other.
func _rivals_beside_player() -> void:
	for spot in _new_heat()._moored:
		for kind in [1, 2, 3]:
			for offset: float in range(-7, 10):
				var heat := _new_heat()
				var player := heat.boats[0]
				var rival := heat.boats[kind]
				rival.progress = spot.x - 62.0
				rival.clean = rival.progress
				rival.s = rival.progress
				rival.offset = offset + 3.4
				rival.pos = heat.point(rival.s, rival.offset)
				rival.segment = heat.index_at(rival.s)
				rival.yaw = Sim.angle(heat.direction(rival.s))
				rival.vel = heat.direction(rival.s) * 36.0
				for tick in 240:
					# The player holds its line just behind, close enough to claim its room.
					player.progress = rival.progress - 5.0
					player.offset = offset
					rival.air = 0.0
					heat.drive(rival, heat.pilot(rival, "rival"), false)
				_ok(rival.impacts == 0 and rival.resets == 0 and rival.progress > spot.x + 20.0,
						"rival %d with the player at offset %.0f runs into the hull moored at %.0f m" % [kind, offset, spot.x])
	var heat := _new_heat()
	for i in [0, 3]:
		var hull := heat.boats[i]
		hull.progress = 300.0
		hull.clean = 300.0
		heat.recover(hull)
	var apart := heat.boats[0].pos.distance_to(heat.boats[3].pos)
	_ok(is_zero_approx(heat.boats[0].offset) and apart > 3.4, "two boats reset at the same metre are %.1f m apart" % apart)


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
	var director := Activities.new()
	director.world_free = func() -> bool: return true
	director.add(activity)
	var caller := Activity.new()
	caller.install(ctx)
	world.add_child(caller)
	caller.setup_in(ctx)
	director.add(caller)
	var venues := Venues.new()
	venues.join("river", activity, "boat")
	activity._parse("go:still:nohud:bot:beginner:laps:1:from:819.2481")
	activity._flag = false
	caller.phase = Activity.Phase.RING
	activity._request()
	activity._idle_tick(60.0)
	caller.phase = Activity.Phase.IDLE
	activity._idle_tick(FRAME)
	_ok(activity.idle(), "the DEV request expires after 60 s behind a phone call")
	hud.quest_on = func() -> bool: return true
	activity._request()
	_ok(activity._waiting == 0.0, "the DEV request is turned down while a mission runs")
	hud.quest_on = func() -> bool: return false
	hud.context = Race.Messages.CHASE
	activity._request()
	_ok(activity._waiting == 0.0, "the DEV request is turned down while the police chase the car")
	hud.context = Race.Messages.FREE
	caller.phase = Activity.Phase.RING
	activity._request()
	hud.context = Race.Messages.CHASE
	activity._idle_tick(FRAME)
	_ok(activity._waiting == 0.0, "a police chase clears the pending DEV request")
	hud.context = Race.Messages.FREE
	caller.phase = Activity.Phase.IDLE
	activity._request()
	caller.start()
	_ok(activity._waiting == 0.0, "another activity starting cancels the pending DEV request")
	caller.abort()
	caller.phase = Activity.Phase.RING
	activity._request()
	activity._idle_tick(59.0)
	_ok(activity.idle() and activity._waiting > 0.0, "an unanswered call defers the DEV request for 59 s")
	caller.phase = Activity.Phase.IDLE
	activity._idle_tick(FRAME)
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
	_ok(hud.status == "" and hud.hint_en == "" and hud.badge == "", ":still hides the first hint and the grid has no place badge")
	_ok(not car.visible and car.process_mode == Node.PROCESS_MODE_DISABLED and car.collision_mask == 0 and hud.race_view and not hud.visible,
			"the hidden proxy and race HUD are in effect")
	_wave_height(scene)
	_arch_meshes(scene)
	activity._grid = 0.0
	scene.sim.driver = ""
	hull.energy = 200.0
	hud.nitro_held = true
	activity._run_tick(FRAME)
	_ok(is_equal_approx(hull.energy, 100.0) and hull.burning > 2.2, "a boost press spends one charge")
	_ok(is_equal_approx(hud.nitro_display[1], hull.energy / 200.0), "the gauge shows one full bottle of two after a boost")
	hull.burning = 0.0
	activity._run_tick(FRAME)
	_ok(is_equal_approx(hull.energy, 100.0) and hull.burning == 0.0, "holding boost will not fire a second charge")
	hull.clean_turns += 1
	activity._feedback(hull)
	activity._show_status("0:01")
	_ok(hud.cues[-1] == "checkpoint" and hud.status == "Czysty zakręt!" and hud.hint_en == "Clean turn!" and hud.badge != "",
			"the clean turn cues once and appears in the running status")
	scene.sim.time += 1.19
	activity._show_status("0:02")
	_ok(hud.hint_en == "Clean turn!", "the clean turn stays up for 1.2 s")
	scene.sim.time += 0.02
	activity._show_status("0:02")
	_ok(hud.hint_en == "", "the clean turn line clears")
	hull.backwards = 1.01
	activity._show_status("0:02")
	_ok(hud.status == "Zła strona!" and hud.hint_en == "Wrong way!", "driving backwards shows the wrong-way line")
	activity.recover_player()
	var clean := scene.sim.point(hull.clean)
	_ok(hull.pos.is_equal_approx(clean) and is_equal_approx(hull.recovering, 1.5), "recovery uses the last clean point for at most 1.5 s")
	activity._show_status("0:02")
	_ok(hud.status == "Wracasz na tor" and hud.hint_en == "Back on course", "recovery shows the back-on-course line")
	scene.sim.time += 1.49
	activity._show_status("0:03")
	_ok(hud.hint_en == "Back on course", "the recovery line stays up for 1.5 s")
	scene.sim.time += 0.02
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
	for way in ["BACK on the result card", "the tree going away"]:
		activity._parse("go:still:nohud:bot:beginner:laps:1:from:819.2481")
		activity._flag = false
		activity.start()
		var built := activity._scene as Scene
		_ok(built != null and activity.inside() and hud.race_view, "the race starts again before %s" % way)
		if way.begins_with("BACK"):
			activity._card_pressed(1)
			_ok(activity.idle(), "BACK ends the race")
		else:
			activity._exit_tree()
		_ok(activity._scene == null and built.is_queued_for_deletion() and not activity.inside() and car.visible and car.collision_layer == 3
				and car.global_transform.is_equal_approx(at) and not hud.race_view and hud.visible, "%s frees the race and gives the car and HUD back" % way)
	world.free()


func _arch_meshes(scene: Scene) -> void:
	var counts := PackedInt32Array()
	_ok(scene._arches.size() == 3, "the start, sprat exit and return bend each have an arch")
	for i in scene._arches.size():
		var arch := scene._arches[i]
		var width := scene.sim.widths(_data["arches"][i][0])
		var surface := arch.mesh as ArrayMesh
		var triangles := surface.surface_get_array_index_len(0) / 3
		var vertices: PackedVector3Array = surface.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var height := INF
		for vertex in vertices:
			if vertex.x > -width.y and vertex.x < width.x:
				height = minf(height, vertex.y)
		counts.append(triangles)
		_ok(surface.get_surface_count() == 1 and surface.surface_get_material(0) != null and triangles <= 1500,
				"arch %d has one material and at most 1500 triangles" % i)
		_ok(height >= Sim.ARCH_HEADROOM - 0.001, "arch %d lane clearance %.2f m" % [i, height])
	var spectators := 0
	for batch: Array in scene._moorings:
		for base: Transform3D in batch:
			spectators += 1
			_ok(_wet(Vector2(base.origin.x, base.origin.z)), "spectator boat is on land at %s" % base.origin)
	print("furniture: arch triangles %s, %d spectator boats" % [str(counts), spectators])


func _result_layout() -> void:
	var old_language := Lang.code
	for resolution in [Vector2i(900, 416), Vector2i(2532, 1170)]:
		var viewport := SubViewport.new()
		viewport.size = resolution
		viewport.disable_3d = true
		root.add_child(viewport)
		var hud := Hud.new()
		viewport.add_child(hud)
		hud.race_view = true
		hud.set_speed(44)
		var activity := Race.new()
		var heat := _new_heat()
		activity.hud = hud
		activity._sim = heat
		var player := heat.boats[0]
		var camera := View.new()
		var inverse := _camera_pose(camera, heat, 0.0, Vector2(resolution).aspect()).affine_inverse()
		var projection: float = resolution.y * 0.5 / tan(deg_to_rad(camera.lens * 0.5))
		var boat_pose := Transform3D(Basis(Vector3.UP, player.yaw), Vector3(player.pos.x, 0.0, player.pos.y))
		var boat_bounds := AABB(Vector3(-1.4, -0.6, -3.5), Vector3(2.8, 3.0, 7.0))
		var boat_rect := Rect2(Vector2(resolution) * 0.5, Vector2.ZERO)
		for corner in 8:
			var p := inverse * boat_pose * boat_bounds.get_endpoint(corner)
			boat_rect = boat_rect.expand(Vector2(resolution) * 0.5 + Vector2(p.x, -p.y) * (projection / -p.z))
		activity._grid = 2.0
		for language in [Lang.PL, Lang.EN]:
			Lang.set_code(language)
			activity._show_status("2")
			await process_frame
			var tip := hud._status_tip
			var expected := Lang.pick("Trzymaj się między nabrzeżem a bojami.", "Stay between the quay and the buoys.")
			_ok(tip.is_visible_in_tree() and tip.text == expected and tip.get_line_count() == tip.get_visible_line_count()
					and hud.status_rect().encloses(tip.get_global_rect()) and not tip.get_global_rect().intersects(boat_rect)
					and hud.status_now()["badge"] == "", "grid hint at %s %s: visible %s, %d/%d lines, tip %s, card %s, boat %s, badge %s" % [
						resolution, language, tip.is_visible_in_tree(), tip.get_visible_line_count(), tip.get_line_count(),
						tip.get_global_rect(), hud.status_rect(), boat_rect, hud.status_now()["badge"]])
		player.place = 2
		player.finish_time = 94.87
		player.laps.assign([48.16, 46.71])
		heat.boats[1].place = 1
		heat.boats[1].finish_time = 94.45
		for language in [Lang.PL, Lang.EN]:
			Lang.set_code(language)
			activity._finish_card(player)
			for i in 4:
				await process_frame
			var bounds := Rect2(Vector2.ZERO, Vector2(resolution))
			var card_rect := hud._card.get_global_rect()
			var scroll_rect := hud._card_scroll.get_global_rect()
			var body := hud._card_body
			var expected := "%s %s" % [str(resolution), language]
			_ok(hud.card_is(activity) and hud.card_showing() and bounds.encloses(card_rect.grow(-0.5)),
					"the moving result card is on screen at " + expected)
			_ok(body.is_visible_in_tree() and scroll_rect.grow(0.5).encloses(body.get_global_rect())
					and body.text == Lang.pick("Szymek: Prąd dziś chyba z nami.", "Szymek: I think the current was on our side."),
					"the complete rival line is visible at " + expected)
			var rows := hud._card_lines.get_children()
			_ok(rows.size() == 3, "the result card has three result rows at " + expected)
			var values := ["2/4", "1:34.87", "0:46.71"]
			var labels := [Lang.pick("Miejsce", "Place"), Lang.pick("Czas", "Time"), Lang.pick("Najlepsze okrążenie", "Best lap")]
			for i in mini(rows.size(), values.size()):
				var row := rows[i] as Control
				_ok(row.is_visible_in_tree() and card_rect.encloses(row.get_global_rect())
						and row.get_child(0).text == labels[i] and row.get_child(1).text == values[i],
						"result row %d is readable at %s" % [i + 1, expected])
			_ok(hud._card_buttons.get_child_count() == 2 and card_rect.encloses(hud._card_buttons.get_global_rect()),
					"both result actions are on screen at " + expected)
		activity.free()
		viewport.free()
	Lang.set_code(old_language)
	print("HUD: checked countdown and results in Polish and English at 900×416 and 2532×1170")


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
