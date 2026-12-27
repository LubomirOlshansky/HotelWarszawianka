extends SceneTree
## Puchar Wisły: whole heats without a picture, hard knocks, the baked city's hulls and piers beside the lane, the
## heights the water is drawn at, what a wave and a ramp do to a hull, the words, and how the venue gives the car back.

const Sim := preload("res://scripts/river/river_sim.gd")
const View := preload("res://scripts/river/river_view.gd")
const Scene := preload("res://scripts/river/river_scene.gd")
const WaterGrid := preload("res://scripts/river/river_water_grid.gd")
const Race := preload("res://scripts/river_race.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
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
const STYLES := ["careful", "full", "beginner"]
## Each driver runs this often, from starts a few hands apart: one heat is luck, the mean is the balance.
const HEATS := 5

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
	_ride()
	_contacts()
	_recovery()
	_treats()
	_words()
	_venue()
	await _result_layout()
	var times := {}
	var places := {}
	for style: String in STYLES:
		times[style] = 0.0
		places[style] = 0.0
		for heat in HEATS:
			var hull := _play(style, heat)
			times[style] += hull.finish_time / HEATS
			places[style] += float(hull.place) / HEATS
		print("%-8s  %.1f s, place %.1f on average" % [style, times[style], places[style]])
	await _city()
	_ok(times["full"] - times["careful"] >= 1.0, "braking and carving must beat full gas by a second: %.1f against %.1f s" % [times["careful"], times["full"]])
	_ok(places["careful"] <= 2.6, "a careful driver comes %.1f on average (want 2.6 or better)" % places["careful"])
	_ok(places["full"] > places["careful"], "full gas comes in better places than careful driving")
	_ok(times["beginner"] < 72.0, "a beginner needs %.1f s (want under 72)" % times["beginner"])
	for issue in _issues:
		print("FAIL: " + issue)
	print("check_river_race: %s (%.1f s)" % ["OK" if _issues.is_empty() else "FAIL", (Time.get_ticks_msec() - began) * 0.001])
	quit(0 if _issues.is_empty() else 1)


func _new_heat(style := "") -> Sim:
	var heat := Sim.new()
	heat.setup(_data, float(_data["start"]), style)
	return heat


## One whole run. Nobody leaves the lane or the water, hulls never sink into each other or under a crest, and there
## is always something to do and somebody near.
func _play(style: String, nudge: int) -> Sim.Hull:
	var heat := _new_heat(style)
	var hull := heat.boats[0]
	hull.pos += Vector2(0.21, -0.13) * nudge
	var name := "%s, start %d" % [style, nudge]
	var camera := View.new()
	var aspect := 16.0 / 9.0
	var off_water := ""
	var beyond := ""
	var deepest := 0.0
	var together: Dictionary = {}  # pairs that sit in each other, and for how many frames
	var sunk := 0.0
	var out_of_picture := 0
	var frames := 0
	while hull.finish_time == 0.0 and heat.time < 110.0:
		heat.advance(FRAME, Vector3.ZERO)
		frames += 1
		for a in heat.boats.size():
			for b in range(a + 1, heat.boats.size()):
				if absf(heat.boats[a].y - heat.boats[b].y) < 1.4 and heat.boats[a].pos.distance_squared_to(heat.boats[b].pos) < 60.0:
					# One may come down on another; the next moment they must be apart.
					var deep := heat.overlap(heat.boats[a], heat.boats[b])
					var pair := a * 4 + b
					together[pair] = int(together.get(pair, 0)) + 1 if deep > 0.3 else 0
					if together[pair] > 3:
						deepest = maxf(deepest, deep)
		for boat in heat.boats:
			sunk = maxf(sunk, boat.under - boat.y)
			if frames % 8 == 0:
				_driven.append(boat.pos)
			if off_water == "" and not _wet(boat.pos):
				off_water = "%s at %.0f m" % [Sim.KINDS[boat.kind], boat.s]
			var w := heat.widths(boat.s)
			if beyond == "" and (boat.offset < -w.x - 0.3 or boat.offset > w.y + 0.3):
				beyond = "%s at %.0f m, offset %.1f" % [Sim.KINDS[boat.kind], boat.s, boat.offset]
		var lead := clampf(hull.vel.length() * View.LOOK, 9.0, 34.0)
		var pose := camera.pose(Vector3(hull.pos.x, 0.0, hull.pos.y), hull.yaw, hull.vel, heat.direction(minf(hull.s + lead, heat.length - 5.0)),
				hull.steering, hull.burning > 0.0 or hull.run > 0.0, hull.y, FRAME, aspect)
		var seen := pose.affine_inverse() * Vector3(hull.pos.x, hull.y + 0.6, hull.pos.y)
		var reach := -seen.z * tan(deg_to_rad(camera.lens * 0.5))
		if seen.z > -1.0 or absf(seen.x) > reach * aspect * 0.6 or absf(seen.y) > reach * 0.93:
			out_of_picture += 1
	_ok(hull.finish_time > 0.0, "%s never finished, stuck at %.0f m" % [name, hull.s])
	_ok(off_water == "", "%s left the river: %s" % [name, off_water])
	_ok(beyond == "", "%s crossed an edge: %s" % [name, beyond])
	_ok(deepest == 0.0, "%s: hulls stayed in each other by %.2f m" % [name, deepest])
	_ok(sunk <= Sim.DIP + 0.01, "%s: a hull went %.2f m under the water it rides" % [name, sunk])
	_ok(out_of_picture == 0, "%s: the boat left the picture in %d of %d frames" % [name, out_of_picture, frames])
	_ok(hull.jumps >= 8, "%s jumped %d times (want 8 or more)" % [name, hull.jumps])
	_ok(hull.longest_quiet <= 6.0, "%s had %.1f s with nothing to do" % [name, hull.longest_quiet])
	_ok(hull.near_time / maxf(hull.finish_time, 1.0) >= 0.55, "%s was near a rival %.0f%% of the time (want 55)" % [name, 100.0 * hull.near_time / hull.finish_time])
	_ok(hull.resets <= 1, "%s was put back %d times" % [name, hull.resets])
	return hull


## A hull on calm water stays on it; a ramp at speed throws it, and it comes down again on the lane.
func _ride() -> void:
	var heat := _new_heat()
	var hull := heat.boats[0]
	for ramp in heat.ramps:
		var s := ramp[7] - 24.0
		_put(heat, hull, s, ramp[8], 38.0)
		var air := 0.0
		for tick in 240:
			var aim := (heat.point(hull.s + 12.0, ramp[8]) - hull.pos).normalized()
			var steer := clampf(wrapf(Sim.angle(aim) - hull.yaw, -PI, PI) * 3.0, -1.0, 1.0)
			heat.time += Sim.STEP
			heat.drive(hull, Vector3(steer, 0.0, 1.0), false)
			heat._ride(hull)
			air = maxf(air, hull.air)
		_ok(air >= 0.6 and air <= 2.2, "the ramp at %.0f m gives %.2f s in the air (want 0.6 to 2.2)" % [ramp[7], air])
		_ok(hull.air == 0.0 or hull.s > ramp[7] + 60.0, "the boat never came down after the ramp at %.0f m" % ramp[7])


func _put(heat: Sim, hull: Sim.Hull, s: float, offset: float, speed: float) -> void:
	hull.s = s
	hull.offset = offset
	hull.pos = heat.point(s, offset)
	hull.segment = heat.index_at(s)
	hull.yaw = Sim.angle(heat.direction(s))
	hull.vel = heat.direction(s) * speed
	hull.under = heat.surface(hull.pos)
	hull.y = hull.under
	hull.rise = 0.0
	hull.air = 0.0
	hull.steering = 0.0
	hull.carving = false
	hull.run = 0.0
	hull.finish_time = 0.0
	hull.recovering = 0.0
	hull.scraping = false


## At top speed square into both sides all along the lane, and two boats head on: nobody comes through.
func _contacts() -> void:
	var heat := _new_heat()
	var hull := heat.boats[0]
	var s := 60.0
	while s < heat.length - 60.0:
		var w := heat.widths(s)
		var along := heat.direction(s)
		for side: float in [-1.0, 1.0]:
			_put(heat, hull, s, side * ((w.x if side < 0.0 else w.y) - 4.0), 0.0)
			hull.vel = Vector2(-along.y, along.x) * side * 52.0
			for tick in 6:
				heat.drive(hull, Vector3(0.0, 0.0, 1.0), false)
			w = heat.widths(hull.s)
			_ok(hull.offset > -w.x - 0.3 and hull.offset < w.y + 0.3 and _wet(hull.pos), "52 m/s through the edge at %.0f m, side %.0f" % [s, side])
		s += 60.0
	var other := heat.boats[1]
	for i in [2, 3]:
		heat.boats[i].pos = Vector2(-500.0, -500.0 * i)
	hull.pos = Vector2(120.0, 120.0)
	hull.yaw = 0.0
	hull.vel = Vector2(0.0, 45.0)
	other.pos = hull.pos + Vector2(0.01, 7.05)
	other.yaw = PI
	other.vel = Vector2(0.0, -45.0)
	hull.y = 0.0
	other.y = 0.0
	for tick in 20:
		hull.pos += hull.vel * Sim.STEP
		other.pos += other.vel * Sim.STEP
		heat._touches()
		_ok(heat.overlap(hull, other) <= 0.05, "two boats head on went into each other")


func _recovery() -> void:
	var heat := _new_heat()
	var hull := heat.boats[0]
	_put(heat, hull, 300.0, 5.0, 0.0)
	hull.clean = 200.0
	heat.recover(hull)
	_ok(is_equal_approx(hull.s, 300.0 - Sim.RECOVERY_LIMIT) and hull.recovering > 0.0, "a reset costs at most %.0f m" % Sim.RECOVERY_LIMIT)
	for tick in 120:
		heat.drive(hull, Vector3(0.0, 0.0, 1.0), false)
	_ok(hull.recovering == 0.0 and hull.vel.length() > 5.0, "a boat drives on after a reset")
	heat.boats[3].pos = hull.pos
	heat.boats[3].s = hull.s
	hull.clean = hull.s
	heat.recover(hull)
	_ok(hull.pos.distance_to(heat.boats[3].pos) > 3.0, "a boat is put back into another one")
	# Whoever holds the brake may stand still, and nobody is put back on a ramp.
	var calm := _new_heat()
	var still := calm.boats[0]
	var ramp: Array = _data["ramps"][2]
	_put(calm, still, 300.0, 0.0, 0.0)
	calm.time = 10.0
	for tick in 240:
		calm.drive(still, Vector3(0.0, 1.0, 0.0), false)
		calm._race(still)
	_ok(still.resets == 0, "a boat that brakes to a stop was put back %d times" % still.resets)
	_put(calm, still, float(ramp[0]) + 4.0, 0.0, 0.0)
	still.clean = still.s
	calm.recover(still)
	_ok(still.s < float(ramp[0]) - 10.0, "a boat is put back at %.0f m, on the ramp at %.0f m" % [still.s, ramp[0]])
	# Rivals bend towards the race, but never in the last stretch.
	var rival := heat.boats[1]
	hull.s = 900.0
	rival.s = 700.0
	_ok(heat._rival_pace(rival) > Sim.PACE[1] and heat._rival_pace(rival) <= Sim.PACE[1] * (1.001 + Sim.CATCH_UP), "a rival left behind catches up a little")
	hull.s = heat.finish - 50.0
	_ok(is_equal_approx(heat._rival_pace(rival), Sim.PACE[1]), "no help for a rival in the home stretch")


## What lies in the lane can be reached, and pays or throws once.
func _treats() -> void:
	var heat := _new_heat()
	var hull := heat.boats[0]
	for i in [1, 2, 3]:
		heat.boats[i].pos = Vector2(-500.0, -500.0 * i)
	for i in heat.sprats.size():
		var sprat := heat.sprats[i]
		var w := heat.widths(sprat.w)
		var at := (Vector2(sprat.x, sprat.y) - heat.point(sprat.w)).length()
		_ok(at < minf(w.x, w.y) - 1.0, "the sprat at %.0f m lies outside the lane" % sprat.w)
	_put(heat, hull, heat.sprats[0].w, 0.0, 30.0)
	hull.energy = 0.0
	heat._meet(hull)
	var paid := hull.energy
	heat._meet(hull)
	_ok(paid > 0.0 and hull.energy == paid, "a golden sprat pays once")
	for row: Array in _data["bumpers"]:
		_put(heat, hull, row[0], row[1], 34.0)
		hull.pos -= heat.direction(row[0]) * 1.5
		heat._meet(hull)
		_ok(hull.air > 0.0 and hull.vel.length() > 20.0, "the flamingo at %.0f m throws a boat without stopping it" % row[0])
	for row: Array in _data["gates"]:
		if row[0] != "sprat":
			continue
		_put(heat, hull, row[1], 0.0, 34.0)
		heat._meet(hull)
		_ok(hull.run > 0.0, "the giant sprat's mouth at %.0f m gives a push" % row[1])
	for row: Array in _data["fans"]:
		var p := Vector2(row[2], row[3])
		var w := heat.widths(row[1])
		_ok(_wet(p) and p.distance_to(heat.point(row[1])) > minf(w.x, w.y) + 2.0, "fans at %.0f m lie in the lane or on land" % row[1])


## Whoever may cry out has words in both languages.
func _words() -> void:
	var keys := ["name", "stay", "reset", "wrong_way", "again", "back", "place", "time", "caught", "longest", "seconds",
			"lead", "carve", "air", "perfect", "sprats", "gate", "boar", "flamingo", "duck", "boar_guest"]
	keys.append_array(Scene.FANS)
	keys.append_array(Scene.Bank.SCENES)
	for row: Array in _data["sets"]:
		keys.append(row[0])
	for key: String in keys:
		var pair: Array = Dialogue.words("river_race", key)
		_ok(pair.size() >= 2 and str(pair[0]) != "" and str(pair[1]) != "", "no words for %s" % key)


func _wet(p: Vector2) -> bool:
	var cell := (p - _origin) / _pixel
	var x := floori(cell.x)
	var z := floori(cell.y)
	var index := 20 + (x + z * _width) * 4
	return x >= 0 and x < _width and z >= 0 and index < _bytes.size() and _bytes[index] > 0


func _city() -> void:
	var packed := load("res://map/index.res") as PackedScene if ResourceLoader.exists("res://map/index.res") else null
	_ok(packed != null, "prebuilt city index is needed for the physics check")
	if packed == null:
		return
	var map: Node3D = packed.instantiate()
	root.add_child(map)
	map.hydrate_heights()
	for x in [-1, 0, 1]:
		for z in [0, -1, -2, -3]:
			if x == -1 and z > -2:
				continue
			var path := "res://map/sectors/s_%d_%d.scn" % [x, z]
			var sector := load(path) as PackedScene if ResourceLoader.exists(path) else null
			_ok(sector != null, "missing sector %d, %d" % [x, z])
			if sector != null:
				map.add_child(sector.instantiate())
	await physics_frame
	await physics_frame
	var heat := _new_heat()
	var first: Array = _data["line"][0]
	var at := Vector2(first[0], first[1])
	var level: float = map.terrain_height(at.x, at.y)
	var space := map.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var probe := SphereShape3D.new()
	probe.radius = 1.2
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


## The sheet: flat inside the lane, never over a moored deck, and it stops under the quay's top.
func _shore(heat: Sim, map: Node3D, level: float) -> void:
	var grid := WaterGrid.new()
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/river_water.gdshader")
	grid.build(heat, map, level, material)
	var moored := 0.0
	for row: Array in _data["hulls"]:
		var c := Vector2(row[2], row[3])
		var axis := Vector2(row[4], row[5])
		for a: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			for b: float in [-1.0, 0.0, 1.0]:
				moored = maxf(moored, grid.sheet_extra_height(grid.local(c + axis * float(row[6]) * a + axis.orthogonal() * float(row[7]) * b)))
	var lane := 0.0
	var dry := -INF
	var dry_at := 0.0
	for s in range(4, floori(heat.length) - 4, 4):
		var w := heat.widths(s)
		for offset: float in [-w.x + 0.3, -w.x * 0.5, 0.0, w.y * 0.5, w.y - 0.3]:
			var p := heat.point(s, offset)
			lane = maxf(lane, grid.sheet_extra_height(grid.local(p)))
			var over: float = map.terrain_height(p.x, p.y) - level - grid.still_at(p)
			if over > dry:
				dry = over
				dry_at = s
	_ok(moored < 0.01, "the water stands %.2f m over a moored hull" % moored)
	_ok(lane < 0.01, "the bank lifts the water in the lane by %.2f m" % lane)
	# The city's own water lies on its ground: where that is higher than the sheet, a pale slab covers the lane.
	_ok(dry < 0.05, "the city's ground stands %.2f m over the race's water at %.0f m" % [dry, dry_at])
	print("water: %.3f m over moored hulls, %.3f m in the lane" % [moored, lane])


func _overlaps_hull(space: PhysicsDirectSpaceState3D, query: PhysicsShapeQueryParameters3D, p: Vector2, level: float) -> bool:
	query.transform.origin = Vector3(p.x, level + 0.2, p.y)
	for hit in space.intersect_shape(query, 16):
		var body: Object = hit["collider"]
		if body.get_meta(&"solid", &"") in [&"landmark", &"pier"]:
			return true
	return false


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
	activity._parse("go:still:nohud:bot:beginner:from:819.2481")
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
			and cam.fov > 50.0 and cam.fov < 75.0 and is_equal_approx(cam.far, 140.0), "the river uses the shared Low lens and boat sound")
	_ok(_focus.is_equal_approx(scene.at(hull, activity._grid)) and _focus.is_equal_approx(car.position),
			"on the grid, the streamer and car must follow the player hull")
	_ok(hud.status == "" and hud.hint_en == "" and hud.badge == "", ":still hides the first hint and the grid has no place badge")
	_ok(not car.visible and car.process_mode == Node.PROCESS_MODE_DISABLED and car.collision_mask == 0 and hud.race_view and not hud.visible,
			"the hidden proxy and race HUD are in effect")
	_wave_height(scene)
	_drawn(scene)
	activity._grid = 0.0
	scene.sim.driver = ""
	hull.energy = 200.0
	hud.nitro_held = true
	activity._run_tick(FRAME)
	_ok(is_equal_approx(hull.energy, 100.0) and hull.burning > 1.5, "a boost press spends one charge")
	hull.burning = 0.0
	activity._run_tick(FRAME)
	_ok(is_equal_approx(hull.energy, 100.0) and hull.burning == 0.0, "holding boost will not fire a second charge")
	scene.sim.time = maxf(scene.sim.time, 5.0)
	hull.backwards = 1.01
	activity._show_status("0:02")
	_ok(hud.status == "Zła strona!" and hud.hint_en == "Wrong way!", "driving backwards shows the wrong-way line: %s" % hud.status)
	activity.recover_player()
	activity._show_status("0:02")
	_ok(hud.hint_en == Dialogue.words("river_race", "reset")[1], "recovery shows its line")
	scene.sim.time += Race.RESET_MESSAGE + 0.02
	activity._show_status("0:03")
	_ok(hud.hint_en == "", "the recovery line clears")
	for event: String in ["boost", "carve", "land", "splash", "sprat", "gate", "boar", "flamingo", "duck", "stone", "roller", "bump", "quack", "block", "shove"]:
		for who in 4:
			scene.sim.events.assign([[event, who, 1.0]])
			activity._feedback(hull)
	venues.view(cam, 0.0, FRAME)
	activity.abort()
	eye.release(cam, sun)
	_ok(venues.inside_name() == "" and not eye.on and car.global_transform.is_equal_approx(at) and car.collision_layer == 3
			and car.collision_mask == 11 and car.visible and car.vel == Vector3(1, 0, 2) and not hud.race_view and hud.visible,
			"✕ restores the car, HUD and city lens")
	for way in ["BACK on the result card", "the tree going away"]:
		activity._parse("go:still:nohud:bot:beginner:from:819.2481")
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
		activity._grid = 2.0
		for language in [Lang.PL, Lang.EN]:
			Lang.set_code(language)
			activity._show_status("2")
			await process_frame
			var tip := hud._status_tip
			var pair: Array = Dialogue.words("river_race", "stay")
			var expected := Lang.pick(pair[0], pair[1])
			_ok(tip.is_visible_in_tree() and tip.text == expected and tip.get_line_count() == tip.get_visible_line_count()
					and hud.status_rect().encloses(tip.get_global_rect())
					and hud.status_now()["badge"] == "", "grid hint at %s %s: visible %s, %d/%d lines, tip %s, card %s, badge %s" % [
						resolution, language, tip.is_visible_in_tree(), tip.get_visible_line_count(), tip.get_line_count(),
						tip.get_global_rect(), hud.status_rect(), hud.status_now()["badge"]])
		player.place = 2
		player.finish_time = 94.87
		player.sprats = 71
		player.top_air = 1.42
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
			_ok(rows.size() == 4, "the result card has four result rows at " + expected)
			var values := ["2/4", "1:34.87", "71/%d" % heat.sprats.size(), "1.4 s"]
			var labels := [Lang.pick("Miejsce", "Place"), Lang.pick("Czas", "Time"), Lang.pick("Szprotki", "Sprats"), Lang.pick("Najdłuższy skok", "Longest jump")]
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


## The sheet's shader and the hulls read one water: the same sum, from the numbers the material got.
func _wave_height(scene: Scene) -> void:
	var wave := scene.sim.waves
	wave.set_tub(Vector2(580.0, -810.0), Vector2(0.6, 0.8), 26.0)
	var material := scene.water.material_override as ShaderMaterial
	for t: float in [0.0, 1.3, 11.7]:
		wave.uniforms(material, t)
		var chop: Vector4 = material.get_shader_parameter("chop")
		var cross_chop: Vector4 = material.get_shader_parameter("cross_chop")
		var tub: Vector3 = material.get_shader_parameter("tub")
		var wake: Vector4 = material.get_shader_parameter("wake")
		var gain: float = material.get_shader_parameter("wake_gain")
		var side: Vector4 = material.get_shader_parameter("swell_side")
		var probes: Array[Vector2] = [Vector2(574.6, -817.2), Vector2(600.0, -790.0)]
		for i in wave.TRAINS:
			var at: Vector4 = material.get_shader_parameter("swell_at_%d" % i)
			probes.append(Vector2(at.x, at.y) + Vector2(at.z, at.w) * 7.0)
			probes.append(Vector2(at.x, at.y) + Vector2(-at.w, at.z) * 21.0)
		for p in probes:
			var draw := chop.x + chop.y + 0.001 + sin(p.dot(Vector2(chop.z, cross_chop.x)) + t * cross_chop.z) * chop.x
			draw += sin(p.dot(Vector2(cross_chop.y, chop.w)) + t * cross_chop.w) * chop.y
			var d := p - Vector2(wake.x, wake.y)
			draw += maxf(0.0, 1.0 - absf(-d.dot(Vector2(wake.z, wake.w)) - tub.y) / tub.y) * maxf(0.0, 1.0 - absf(d.dot(Vector2(-wake.w, wake.z))) / tub.z) * gain * tub.x
			for i in wave.TRAINS:
				var at: Vector4 = material.get_shader_parameter("swell_at_%d" % i)
				var shape: Vector4 = material.get_shader_parameter("swell_shape_%d" % i)
				d = p - Vector2(at.x, at.y)
				var along := d.dot(Vector2(at.z, at.w))
				var full := smoothstep(0.0, side.z, shape.x - absf(along)) * (1.0 - smoothstep(side.x, side.y, absf(d.dot(Vector2(-at.w, at.z)))))
				draw += 2.0 * shape.y * full * pow(maxf(0.5 + 0.5 * sin(along * shape.z + t * shape.w), 0.0001), side.w)
			_ok(absf(draw - wave.height(p.x, p.y, t)) < 0.001, "the hulls and the sheet disagree about the water at %s" % p)


## What the race adds to the picture stays bounded, wherever the boat is and at the lowest level.
func _drawn(scene: Scene) -> void:
	var most := 0
	for s in range(110, 2280, 60):
		var hull := scene.sim.boats[0]
		_put(scene.sim, hull, s, 0.0, 30.0)
		scene.frame(scene.at(hull) + Vector3.UP * 3.0, FRAME, 0.0)
		var nodes := 0
		for node in scene.find_children("*", "GeometryInstance3D", true, false):
			nodes += int((node as GeometryInstance3D).is_visible_in_tree())
		most = maxi(most, nodes)
	_ok(most <= 62, "the race draws %d things at once (want 62 or fewer)" % most)
	print("drawn: at most %d things of the race at once at Low, crowd of %d" % [most, scene.bank.crowd.count])
