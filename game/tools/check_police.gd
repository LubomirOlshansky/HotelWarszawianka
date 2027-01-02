extends SceneTree
## Loop 3g-1: the police without the city (docs/design/police.md section 15, P11 and P12).
##
## P11, lines and flow: every group and tag police.gd and game/dialogue/police.dialogue use has a
## line in game/data/dialogue.json (the tagged one where it must win); every line has its Polish
## and its English; Polish speech bubbles are at most 70 characters, reply buttons 28; the
## .dialogue file compiles in Dialogue Manager with its two cues, and every `talk.say` in it names
## a group that exists.
##
## P12, the state machine: police.gd driven with synthetic inputs (a straight two-way road, a
## stand-in car, traffic and HUD; Dialogue Manager and dialogue.gd for real; no rendering), at
## 60 steps a second: the first minute gives nothing, the start grace warns but never chases;
## two strikes in 45 s start koguty 1 and a faded one doesn't; first-hour step 2: no countdown on
## the pill (its bar fills with the gap), the chasers tire after 30 s (0.8 to 0.7 of the player's
## top speed), the hidden backstop ends a chase at 120 s, the hiding spots near show on the
## minimap, Mirek's garage unseen ends it as an escape (not while seen); no level rises in the
## backstop's last 10 s; 100 m away searches and 8 s later escapes (+15
## respect, once), 4 s in a hiding spot, and a unit within 50 m brings the chase back; stopping by
## a chaser pulls over in 1.5 s and the conversation ends in a caution in under 10 s; the
## cooldown warns but doesn't chase, and a ram chases anyway; the helicopter ends a chase. In
## every case the złoty never change (the stand-in wallet fails on any write but respect and the
## notebook) and police.gd's source never writes them; chases started = chases ended.
## Police on the minimap (F 2026-12-22): patrols, radars, roadblocks and the limit sign (_police_map).
## Chase regressions: one escalation per patrol hold, roadblock clearance and rollback, sight
## for a pull-over, an eligible pursuer for a chase, and both search distances in the log.
##
## P14, part two (loop 3g-2, police.md 8 and 5.6), the same stand-ins plus a rescue, a race and a
## kebab: nothing perceived on a rescue; accepting one ends a chase (the toast, the cooldown); the
## escort joins (placed ahead out of sight on the first rescue, or the patrol within 200 m), +10 s
## on the clock, waits while the player is over 60 m behind, sets the pace 15-25 m ahead, drops
## behind when overtaken, leaves with its lights off at the hospital, none in the helicopter; a race
## seen pulls in koguty 1 and its escape marks the race (+20 %, rivals.gd's 1.2); the kebab's heat
## stands still while the pull-over card is open; the guards whistle and run 3 s but never start a
## chase or a strike, their car follows at most 25 km/h for 15 s, the zone pill and the 20 km/h
## cap (F's asks, 2026-10-30: with Settings → JAZDA's zone switch on; off by default: no cap, no
## pill, no whistle, the guards still at their posts); the clamp counts down after 20 s parked by a guard, goes on 10 s later, holds the car, comes
## off after 10 s or at once on Przepraszam; the first contact arms after the first race and
## happens once per save.
##
## Prints a line per case, then `check_police: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_police.gd [-- --verbose]

const Car := preload("res://scripts/car.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Police := preload("res://scripts/police.gd")
const Models := preload("res://scripts/models.gd")
const Fakes := preload("res://tools/fakes.gd")
const Access := preload("res://scripts/access.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Hud := preload("res://scripts/hud.gd")
const Radio := preload("res://scripts/radio.gd")
const Unit := preload("res://scripts/police/police_unit.gd")
const Rivals := preload("res://scripts/rivals.gd")
const PedZones := preload("res://scripts/ped_zones.gd")
const Guards := preload("res://scripts/police/guards.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Settings := preload("res://scripts/settings.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const TickTurns := preload("res://scripts/tick_turns.gd")
const DIALOGUE_JSON := "res://data/dialogue.json"
const FLOW := "res://dialogue/police.dialogue"
const SOURCES := ["res://scripts/police.gd", "res://scripts/police/police_unit.gd", "res://scripts/police/police_talk.gd",
		"res://scripts/police/police_balloon.gd", "res://scripts/police/police_tree.gd",
		"res://scripts/police/guards.gd", "res://scripts/police/guard_unit.gd"]
const BUBBLE := 70
const REPLY := 28
const DT := 1.0 / 60.0
## Each case's seed for the global random numbers (see _fresh).
## A unit this far away is out of its own sight (police.gd SIGHT_REACH).
const LOST := Police.SIGHT_REACH + 10.0
const FRESH_SEED := 1955

## Every [group, tag, prefer] police.gd and the conversation ask for (police.md section 6).
const USED := [
	["police_pill", "caught", true],
	["police_warn", "speed", true], ["police_warn", "red", true], ["police_warn", "bump", true],
	["police_chase", "start", true], ["police_chase", "backup", true], ["police_chase", "roadblock", true],
	["police_chase", "", false],
	["police_lost", "escaped", true], ["police_lost", "shift", true], ["police_lost", "heli", true],
	["police_lost", "garage", true],
	["police_stop", "routine", true], ["police_stop", "roosters", true], ["police_stop", "trap", true],
	["police_stop", "kebab", true], ["police_stop", "sloik", true], ["police_stop", "", false],
	["police_reply", "", false], ["police_reply", "trap", true], ["police_reply", "kebab", true],
	["police_caution", "police", false], ["police_caution", "fifth", true],
	["radio_host", "traps", true],
	["police_escort", "", false], ["guard", "", false], ["guard", "oldtown", true], ["guard", "run", true],
	["guard", "clamp", true],
]

var problems: Array[String] = []
var verbose := false


# --- stand-ins -------------------------------------------------------------------------------

class FakeDriver extends RefCounted:
	var active := true
	var shape := 0
	## R0b: a race retarget ends a cut refusal's road-only spell (race_session.gd retarget).
	var cut_pending := false
	var cut_road_edge := -1
	var kind := 4
	var slot := 0
	var pos := Vector3.ZERO
	var yaw := 0.0
	var length := 4.7
	var size := Vector3(1.85, 1.62, 4.7)
	var parked := false
	var held := false
	var lights := false
	var lights_drawn := false
	var chase := false
	var v_cap := 0.0
	var keep_gap := 2.4
	var goal := Vector2.INF
	var route := PackedFloat32Array()
	var finish := -1
	var arrived := false
	var edge_failed := false
	var edge := 0
	var lane := 0
	var s := 0.0
	var off := 0.0
	var v := 0.0
	var clip := 1.0
	var in_conn := false
	var persistent := false
	var patrol := false
	var accel_factor := 1.0
	# Street races R1: the chase's racer mode (police_unit.gd `_racer`).
	var race_accel := 0.0
	var race_lat := 7.0
	var race_top := 0.0
	var race_effort := 1.0
	var pass_t := 0.0
	var squeeze := 0.0
	var ghost := false
	var core_only := false
	# Racer AI step 6b part 2: what the race session arms on a chaser (RaceSession.arm_racer) and
	# its plan (traffic.gd race_to's).
	var speed_factor := 0.95
	var race_share := 1.0
	var race_brake := 0.0
	var race_corner := 1.0
	var race_boost := 1.0
	var race_still := 0.0
	var race_passes := 0
	var cuts := {}
	var race_mistake := 0.0
	var race_wrong := 0
	var race_block := 0.0
	var race_dare := 1.0
	var race_knot := 30.0
	var race_cross_wait := 6.0
	var race_rng: RandomNumberGenerator
	var cuts_taken := 0
	var links_taken := 0
	var mistakes := 0
	var wrong_turns := 0
	var blocks := 0
	var plan = null


class FakeTraffic extends Node3D:
	signal police_spawned(d)
	signal police_released(d)
	signal bumped_police(d, speed: float)
	var last_bump_own := 0.0
	# Racer AI step 6b part 2: the race session's (police/chase_route.gd).
	signal turned_back(d)
	signal hop_refused(d)
	var police_target := 0
	var police_min_dist := 0.0
	var patrol_wait := 0.0
	var cars: Array = []
	var graph
	## Loop 3g-2: false puts the whole road out of sight (the escort and the guards' car spawn).
	var screen := true
	## Simulate running out of pooled police cars between the two roadblock reservations.
	var adds_before_failure := -1
	func on_screen(_p: Vector3, _h: float) -> bool:
		return screen
	func drivers() -> Array:
		return cars
	func remaining(d) -> float:
		if d.route.is_empty():
			return INF
		return graph.remaining(d.route, d.edge, d.s)
	func add_police(e: int, lane: int, s: float, _shape := 0, reserved_scene := false):
		if not reserved_scene and adds_before_failure == 0:
			return null
		if not reserved_scene and adds_before_failure > 0:
			adds_before_failure -= 1
		var d := FakeDriver.new()
		d.edge = e
		d.lane = lane
		d.s = s
		d.persistent = true
		var q: Vector2 = graph.point_at(e, s, graph.lane_offset(e, lane))
		d.pos = Vector3(q.x, 0.0, q.y)
		d.off = graph.lane_offset(e, lane)
		cars.append(d)
		return d
	func add_ghost(e: int, lane: int, s: float):
		var d = add_police(e, lane, s)
		d.ghost = true
		return d
	func remove(d) -> void:
		if d.active:
			d.active = false
			cars.erase(d)
			police_released.emit(d)
	func park(d, e: int, s: float, at: Vector3, yaw: float, _block := -1) -> void:
		d.parked = true
		d.edge = e
		d.s = s
		d.pos = at
		d.yaw = yaw
	func unpark(d, e: int, lane: int, s: float) -> void:
		d.parked = false
		d.edge = e
		d.lane = lane
		d.s = s
	func set_lights(d, on: bool) -> void:
		d.lights = on
	func race_to(d, finish: int, dist: PackedFloat32Array, plan = null) -> void:
		d.route = dist
		d.finish = finish
		d.plan = plan
	func reroute(d, dist: PackedFloat32Array) -> void:
		if not d.route.is_empty():
			d.route = dist
	func race_density() -> float:
		return 0.0
	func stop_racing(d) -> void:
		d.route = PackedFloat32Array()
		d.plan = null


class FakeMap extends "res://scripts/map_builder.gd":
	var hide_at := Vector2.INF
	var wall_x := INF:
		set(x):
			wall_x = x
			if x == INF:
				_roof.clear()
				_roof_nx = 0
				_roof_nz = 0
				return
			_roof_x0 = 450.25
			_roof_z0 = -16.5
			_roof_nx = 32
			_roof_nz = 12
			_roof.resize(_roof_nx * _roof_nz)
			_roof.fill(NO_ROOF)
			var i := floori((x - _roof_x0) / ROOF_CELL)
			for j in _roof_nz:
				_roof[j * _roof_nx + i] = 8.0
	func ground_height(x: float, z: float) -> float:
		return 6.0 if hide_at != Vector2.INF and Vector2(x, z).distance_to(hide_at) < 30.0 else 0.0
	func terrain_height(_x: float, _z: float) -> float:
		return 0.0
	func deck_height(_g: int, _x: float, _z: float, _lanes := false) -> float:
		return 0.0
	func tunnel_height(_t: int, _x: float, _z: float) -> float:
		return 0.0
	func in_tunnel(_x: float, _z: float, _y: float) -> bool:
		return false


class FakeCar extends CharacterBody3D:
	var vel := Vector3.ZERO
	var forward_speed := 0.0
	var in_water := false  # as car.gd: Fotka (main._open_fotka) skips a submerged car
	var max_speed := 30.0
	var top_mult := 1.0
	var throttle := 0.0
	var steer := 0.0
	var braking := false
	var parked := false
	var target_dir := Vector3.ZERO

	## As car.gd: the one teleport (main.gd moves the car through it).
	func relocate(to: Transform3D) -> void:
		vel = Vector3.ZERO
		velocity = Vector3.ZERO
		forward_speed = 0.0
		global_transform = to


class FakeHud extends CanvasLayer:
	var pt := 1.0
	var toasts: Array = []
	func safe_rect() -> Rect2:
		return Rect2(0, 0, 640, 480)
	func add_panel(c: Control, _spot: String) -> void:
		add_child(c)
	func show_panel(_c: Control, _on: bool) -> void:
		pass
	func toast(pl: String, en := "") -> void:
		toasts.append([pl, en])
	func set_koguty(_lit: int, _mode: int) -> void:
		pass
	var pill: Array = ["", "", 0.0, 0]
	var hides := PackedVector2Array()
	func police_pill(pl: String, en: String, gap := 0.0, mode := 0) -> void:
		pill = [pl, en, gap, mode]
	func police_fx(_b: float, _c: PackedVector2Array, _l: Vector2) -> void:
		pass
	var chasers := PackedVector2Array()
	var patrols := PackedVector3Array()
	var radars := PackedVector4Array()
	var blocks := PackedVector4Array()
	## [the limit sign's km/h (0: none), too fast].
	var limit: Array = [0, false]
	func set_police_marks(c: PackedVector2Array, _t: PackedVector2Array, h := PackedVector2Array(),
			patrol := PackedVector3Array(), radar := PackedVector4Array(), block := PackedVector4Array()) -> void:
		chasers = c
		hides = h
		patrols = patrol
		radars = radar
		blocks = block
	var search := Vector3.INF
	func set_search_area(area: Vector3) -> void:
		search = area
	func set_road_limit(kmh: int, over := false) -> void:
		limit = [kmh, over]
	func set_pedals_hidden(_on: bool) -> void:
		pass


class FakeBubbles extends Control:
	func say(_anchor: Variant, _speaker: String, _line: String, _sub := "", _s := 4.0, _a := Color.WHITE, _h := 2.6, _k := 0, _key := "", _small := false, _objective_id := "", _short := []) -> bool:
		return true
	func allows(_k: int, _key := "") -> bool:
		return true
	func is_talking(_anchor: Variant) -> bool:
		return false
	func muted() -> bool:
		return false


## The wallet: respect and the joke notebook may change; any other write is a problem.
class FakeWallet extends Node:
	signal changed(zl: int, respect: int, gained: int)
	var zl := 120
	var respect := 0
	var cautions_today := 0
	var cautions_day := 0
	var escapes_total := 0
	var forbidden := 0
	## Loop 3g-2: the save's kept flags (the first contact) and the saves asked for.
	var keep := {}
	var saves := 0
	func save() -> void:
		saves += 1
	func pay(_amount: int, _gain := 0, _kind := "") -> void:
		forbidden += 1
	func add_respect(gain: int) -> void:
		respect += gain
	func add_caution(today: int) -> int:
		if cautions_day != today:
			cautions_day = today
			cautions_today = 0
		cautions_today += 1
		return cautions_today
	func cautions_on(today: int) -> int:
		return cautions_today if cautions_day == today else 0
	func add_escape() -> void:
		escapes_total += 1


## Loop 3g-2: a rescue (state 3 PICKUP, 4 DROPOFF, 5 RESULT), the hospital at x 1500.
class FakeMissions extends Node:
	signal accepted
	var state := 0
	var number := 9
	var _success := false
	var added := 0.0
	func has_target() -> bool:
		return state == 3 or state == 4
	func target_position() -> Vector3:
		return Vector3(1500.0, 0.0, 6.5)
	func add_time(seconds: float) -> void:
		added += seconds


class InputWorld extends Node3D:
	const Gamepad := preload("res://scripts/gamepad.gd")
	var primary_fallbacks := 0

	func _unhandled_input(event: InputEvent) -> void:
		if Gamepad.command(event) == "primary":
			primary_fallbacks += 1


class FakeRivals extends Node:
	var racing := false
	var did_race := false
	var escape_bonus := false
	func in_race() -> bool:
		return racing
	func raced() -> bool:
		return did_race
	func busy() -> bool:
		return racing


class FakeJobs extends Node:
	var job := 1
	var heat_frozen := false
	func busy() -> bool:
		return true
	func heat() -> float:
		return 0.8


class FakeRadio extends Node:
	signal station_changed(i: int, s: Dictionary)
	var station := 0
	var duck_db := 0.0
	var said: Array = []
	func announce(text: String, sub := "", _priority := 1, on_shown := Callable(), _host := false, _short := []) -> void:
		said.append([text, sub])
		if on_shown.is_valid():
			on_shown.call()


class FakeSfx extends Node3D:
	var siren_at := Vector3.INF
	func police_siren(at: Vector3) -> void:
		siren_at = at
	func police_cue(_kind: String) -> void:
		pass


# --- the run ---------------------------------------------------------------------------------

func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	_lines()
	_flow()
	_sources()
	_check_report()
	_trap_levels()
	_first_contact_retry()
	await _check_halos()
	await _machine()
	await _chase_regressions()
	_chase_target_reversal()
	await _second_reply()
	await _primary_reply()
	_caution_date()
	await _part_two()
	_zone_levels()
	_zone_reverse()
	if _cases == 0:
		problems.append("no cases ran (police.gd didn't load?)")
	if problems.is_empty():
		print("check_police: OK (P11 lines and flow, P12 the state machine, P14 part two: %d cases)" % _cases)
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_police: %d problems" % problems.size())
		quit(1)


class ZoneMap extends Fakes.FlatMap:
	func in_tunnel(_x: float, _z: float, y: float) -> bool:
		return y < -2.0


## A tunnel's floor and the pedestrian street above it share the polygon, but only one has a cap.
func _zone_levels() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var zones := PedZones.new(data["ped_zones"])
	var map := ZoneMap.new()
	var guards := Guards.new()
	guards.police = Police.new()
	guards.zone_cap = true
	var street := Vector3(-707.55, 0.0, -1405.55)
	guards.zone = zones.at_road(street - Vector3.UP * 6.0, map)
	_case("PC08 tunnel below the zone", guards.zone.is_empty() and guards.pill().is_empty(),
			"the tunnel floor gives neither cap nor zone pill")
	guards.zone = zones.at_road(street, map)
	_case("PC08 street in the zone", guards.zone == "oldtown" and not guards.pill().is_empty(),
			"the street gives both the cap and zone pill")
	for n: Node in [guards.police, guards, map]:
		n.free()


## Brake into reverse for five seconds both with and without the pedestrian area's cap.
func _zone_reverse() -> void:
	var road_car := Car.new()
	root.add_child(road_car)
	road_car.set_physics_process(false)
	for handling: int in [Car.Handling.CRUISE, Car.Handling.GROUNDED]:
		road_car.set_handling(handling)
		for cap: float in [PedZones.CAP, INF]:
			road_car.reset_motion()
			road_car.zone_cap = cap
			road_car.braking = true
			for i in 300:
				road_car._step(DT)
			var expected := minf(cap, road_car.reverse_speed)
			_case("PC09 reverse with zone cap %.2f, handling %d" % [cap, handling],
					is_equal_approx(-road_car.forward_speed, expected),
					"reverse %.2f m/s, want %.2f m/s" % [-road_car.forward_speed, expected])
	road_car.free()


func _check_halos() -> void:
	var scene := Node3D.new()
	root.add_child(scene)
	var police := Police.new()
	scene.add_child(police)
	var night := TimeOfDay.new()
	police.tod = night
	var driver_car := FakeCar.new()
	scene.add_child(driver_car)
	police.car = driver_car
	police._build_halos(scene)
	night.lights_on = 1.0
	var unit := Unit.new(1)
	police.add_child(unit)
	police._units.append(unit)
	await _check_light_commit(police, unit)
	var driver := FakeDriver.new()
	driver.lights_drawn = true
	unit.driver = driver
	var saved := Vector2i(int(Access.calm), int(Access.color_safe))
	for pattern: int in Models.Beacon.values():
		Models.set_emergency_pattern(pattern)
		for mode in 4:
			Access.calm = bool(mode & 1)
			Access.color_safe = bool(mode & 2)
			_check_rolling_flashes(police, pattern, mode)
			for t: float in [0.12, 0.49]:
				var sample := Models.emergency_sample(t, pattern, Access.calm)
				Models.set_emergency_sample(sample)
				police._halos_frame()
				var right := Police.HALO_SAFE if Access.color_safe else (Police.HALO_RED if pattern == Models.Beacon.LEGACY else Police.HALO_BLUE)
				var pools: Array[Color] = []
				if sample.x > 0.0:
					pools.append(Color(Police.HALO_BLUE, sample.x))
				if sample.y > 0.0:
					pools.append(Color(right, right.a * sample.y))
				var good := police._halo_mm.visible_instance_count == pools.size()
				for i in pools.size():
					good = good and _pool_color(police, i).is_equal_approx(pools[i])
				_case("beacon pools", good, "pattern %d, access %d, t %.2f match the published gain and palette" % [pattern, mode, t])
	Models.set_emergency_sample(Vector4(0.5, 0.5, 0.5, 0.65))
	Models.set_emergency_pattern(Models.PRODUCTION_BEACON)
	Access.calm = true
	driver.shape = 3
	for safe in [false, true]:
		Access.color_safe = safe
		police._halos_frame()
		var right := Police.HALO_SAFE if safe else Police.HALO_RED
		_case("patrol van pools", police._halo_mm.visible_instance_count == 2
				and _pool_color(police, 0).is_equal_approx(Color(Police.HALO_BLUE, 0.5))
				and _pool_color(police, 1).is_equal_approx(Color(right, right.a * 0.5)),
				"Calm patrol van keeps its steady blue and %s pools" % ("ivory" if safe else "red"))
	driver.shape = 2
	police._halos_frame()
	_case("ambulance pools", _pool_color(police, 1).is_equal_approx(Color(Police.HALO_BLUE, 0.5)), "right side stays blue")
	driver.shape = 1
	police._halos_frame()
	_case("guard pools", not police._halo_mmi.visible, "amber guard submits no pools")
	driver.shape = 0
	driver.clip = 0.0
	police._halos_frame()
	_case("clipped pools", not police._halo_mmi.visible, "clipped unit submits no pools")
	driver.clip = 1.0
	driver.lights_drawn = false
	police._halos_frame()
	_case("off pools", not police._halo_mmi.visible, "pooled slots go dark when a bar is off")
	driver.lights_drawn = true
	driver.active = false
	police._halos_frame()
	_case("released pools", not police._halo_mmi.visible, "released driver submits no pools")
	driver.active = true
	for i in range(1, Police.POOL):
		var added := Unit.new(i + 1)
		police.add_child(added)
		added.driver = driver
		police._units.append(added)
	police.level = 3
	police.phase = Police.Phase.CHASE
	police._halos_frame()
	var search := Police.POOL * 2
	_case("searchlight capacity", police._halo_mm.visible_instance_count == search + 1 \
			and is_equal_approx(_pool_color(police, search).a, 0.35), "full Calm pool leaves one searchlight slot")
	night.lights_on = 0.0
	police._halos_frame()
	_case("day pools", not police._halo_mmi.visible and police._halo_mm.visible_instance_count == 0, "day hides the entire batch")
	Access.calm = bool(saved.x)
	Access.color_safe = bool(saved.y)
	Access.push_lights()
	Models.set_emergency_pattern(Models.PRODUCTION_BEACON)
	Models.set_emergency_sample(Vector4.ZERO)
	night.free()
	scene.free()


func _check_light_commit(police: Police, unit: Unit) -> void:
	var scene := police.get_parent()
	var roads := Fakes.FlatMap.new()
	scene.add_child(roads)
	var camera := Camera3D.new()
	scene.add_child(camera)
	var cars := Traffic.new()
	scene.add_child(cars)
	cars.set_process(false)
	cars.set_physics_process(false)
	await cars.setup(LaneGraph.new(_block_road(2, 3.25, true), roads), roads, camera, {})
	var patrol := cars.add_police(0, 0, 50.0)
	unit.traffic = cars
	unit.build()
	unit.bind(patrol, "crash")
	Models.set_emergency_sample(Vector4(0.5, 0.5, 0.5, 0.65))
	# Traffic submits first. The unit's behavior can change the request before police submits pools.
	for expected: Array in [[4.0, true], [8.0, false], [4.0, false]]:
		cars._write()
		if not expected[1]:
			unit.set_role("patrol")
		unit.tick()
		police._halos_frame()
		var alpha := cars._buf[Traffic.Kind.POLICE][patrol.slot * 16 + 15]
		_case("committed light mode", alpha == expected[0] and patrol.lights == expected[1] \
				and police._halo_mm.visible_instance_count == (2 if alpha == 8.0 else 0),
				"body alpha %.0f, requested %s, pools %d" % [alpha, patrol.lights, police._halo_mm.visible_instance_count])
	unit.unbind()
	unit.traffic = null
	cars.free()
	camera.free()
	roads.free()


## Sum the roof gains and active pool alphas. This checks full pulses in the driving signal.
## Composited frames still need luminance, affected area and red-flash analysis.
func _check_rolling_flashes(police: Police, pattern: int, mode: int) -> void:
	var peak := 0
	for fps: int in [30, 40, 60, 240]:
		var completions: Array[int] = []
		var first := 0
		var seen_dark := false
		var seen_bright := false
		for frame in 8 * fps:
			var t := fposmod(Models.BEACON_WRAP - 2.0 + float(frame) / fps, Models.BEACON_WRAP)
			var sample := Models.emergency_sample(t, pattern, Access.calm)
			Models.emergency_lights = sample
			var pools := police._halo_pair(0, Vector3.ZERO, 0.0, 0)
			var brightness := sample.x + sample.y
			for i in pools:
				brightness += _pool_color(police, i).a
			if brightness <= 0.05:
				if seen_bright:
					completions.append(frame)
				seen_dark = true
				seen_bright = false
			elif seen_dark and brightness >= 1.0:
				seen_bright = true
			while first < completions.size() and completions[first] < frame - fps:
				first += 1
			peak = maxi(peak, completions.size() - first)
	var limit := 0 if Access.calm else 3
	_case("rolling one-second flashes", peak <= limit,
			"%s, access %d: %d combined roof/pool pulses (limit %d)" % [Models.Beacon.keys()[pattern], mode, peak, limit])


static func _pool_color(police: Police, i: int) -> Color:
	var b := 16 * i + 12
	return Color(police._halo_buf[b], police._halo_buf[b + 1], police._halo_buf[b + 2], police._halo_buf[b + 3])


## Use tune itself so the host and the track really do compete in the same frame.
func _check_report() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(2532, 1170)
	root.add_child(vp)
	var screen := Hud.new()
	var station := Radio.new()
	var host := Dialogue.new()
	vp.add_child(screen)
	vp.add_child(station)
	vp.add_child(host)
	var patrol := Police.new()
	patrol.dialogue = host
	patrol.radio = station
	patrol.clock = 125.0
	var trap := {"known": false, "radio": ["Testowa", "Testowa"]}
	patrol.traps = [trap]
	station.connect_hud(screen)
	station.station_changed.connect(patrol._on_station)
	# The full report needs the stopped reading budget, even when the player chose the station.
	screen._messages_tick(screen.Messages.STOP_TIME)
	var before := patrol._traps_announced
	screen.show_status("MATI", "", "100 m", "", 0.0, Color.WHITE)
	screen.radio_touched()
	station.tune(0)
	screen._layout()
	screen._frame(0.5)
	_case("report rejected", patrol._traps_announced == before and not trap["known"] and not "Testowa" in screen._ticker_label.text,
			"a radio touch promoted the report in a quest or spent the cooldown")
	screen.hide_status()
	screen.messages.set_nav_turn_busy(true)
	station.tune(1)
	screen._frame(0.5)
	_case("report waiting", patrol._traps_announced == before and not trap["known"], "a turn spent the cooldown")
	screen.messages.set_nav_turn_busy(false)
	screen._frame(0.1)
	_case("report placement", patrol._traps_announced == before and not trap["known"], "the old caption's placement counted as delivery")
	screen._layout()
	patrol.clock += 1.0
	screen._frame(0.5)
	var report := screen._ticker_label.text
	_case("report visible", "Testowa" in report and screen._ticker_label.is_visible_in_tree() and screen._ticker.modulate.a > 0.0
			and trap["known"] and patrol._traps_announced == patrol.clock, "report '%s', visible %s, alpha %.2f, known %s, cooldown %.1f vs %.1f" % [
					report, screen._ticker_label.is_visible_in_tree(), screen._ticker.modulate.a, trap["known"], patrol._traps_announced, patrol.clock])
	station.next_track()
	screen._frame(screen._ticker_left * 0.8)
	station.tune(0)
	_case("report reading", screen._ticker_left > 0.0 and screen._ticker_label.text == report, "a track cut the report short")
	screen._frame(screen._ticker_left + 0.1)
	station.tune(1)
	_case("report finished", not "Testowa" in screen._ticker_label.text, "the report repeated during cooldown or blocked later tracks")
	patrol.clock += 3601.0
	screen.radio_touched()
	station.tune(0)
	screen._layout()
	screen._frame(0.5)
	_case("report on tune", "Testowa" in screen._ticker_label.text and screen._ticker.visible and patrol._traps_announced == patrol.clock,
			"a synchronous track caption erased the report on a clear road")
	patrol.free()
	vp.free()


func _lines() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_JSON))
	if not data is Dictionary:
		problems.append("dialogue.json doesn't parse")
		return
	var d := Dialogue.new()
	d.lines = {}
	for k in data:
		if not String(k).begins_with("_"):
			d.lines[k] = data[k]
	var count := 0
	for g: String in ["police_warn", "police_chase", "police_lost", "police_stop", "police_reply", "police_caution",
			"police_escort", "guard"]:
		for l: Array in d.lines.get(g, []):
			count += 1
			if l.size() < 2 or String(l[0]).strip_edges() == "" or String(l[1]).strip_edges() == "":
				problems.append("P11 %s: a line without its Polish or English: %s" % [g, l])
				continue
			var limit := REPLY if g == "police_reply" else BUBBLE
			if String(l[0]).length() > limit:
				problems.append("P11 %s: %d characters (at most %d): %s" % [g, String(l[0]).length(), limit, l[0]])
	for u: Array in USED:
		var group: String = u[0]
		var tag: String = u[1]
		var all: Array = d.lines.get(group, [])
		var tagged := all.filter(func(l: Array) -> bool: return d.notes(l).get("only", null) == tag)
		var untagged := all.filter(func(l: Array) -> bool: return not d.notes(l).has("only"))
		if tag != "" and u[2] and tagged.is_empty():
			problems.append("P11 no %s line for the tag \"%s\"" % [group, tag])
		elif tag == "" and untagged.is_empty():
			problems.append("P11 no untagged %s line" % group)
	var host := (d.lines.get("radio_host", []) as Array).filter(func(l: Array) -> bool: return d.notes(l).get("only", null) == "traps")
	if not host.is_empty() and not (String(host[0][0]).contains("{pl}") and String(host[0][1]).contains("{en}")):
		problems.append("P11 the radio host's traps line lacks {pl} / {en}")
	d.free()
	print("P11 lines: %d police lines in 8 groups, %d groups and tags used" % [count, USED.size()])


func _flow() -> void:
	var text := FileAccess.get_file_as_string(FLOW)
	var result = DMCompiler.compile_string(text, "")
	if not result.errors.is_empty():
		for e in result.errors:
			problems.append("P11 police.dialogue line %d: %s" % [e.line_number + 1, DMConstants.get_error_message(e.error)])
	for cue in ["pull_over", "caution", "guard_stop", "guard_caution"]:
		if not result.cues.has(cue):
			problems.append("P11 police.dialogue has no cue ~ %s" % cue)
	var re := RegEx.create_from_string("talk\\.say\\(\"([a-z_]+)\"")
	var groups := {}
	for m in re.search_all(text):
		groups[m.get_string(1)] = true
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_JSON))
	for g in groups:
		if not data.has(g):
			problems.append("P11 police.dialogue says from \"%s\", which dialogue.json doesn't have" % g)
	print("P11 flow: police.dialogue compiles (%d cues), says from %s" % [result.cues.size(), ", ".join(groups.keys())])


## Nothing in the police's code writes the złoty.
func _sources() -> void:
	var re := RegEx.create_from_string("wallet\\.pay\\(|\\bzl\\s*[-+*/]?=[^=]|\\.zl\\s*[-+*/]?=[^=]")
	for path: String in SOURCES:
		var text := FileAccess.get_file_as_string(path)
		var n := 0
		for line in text.split("\n"):
			n += 1
			if not line.strip_edges().begins_with("#") and re.search(line) != null:
				problems.append("P12 %s:%d writes the wallet: %s" % [path.get_file(), n, line.strip_edges()])
	print("P12 sources: no złoty written in %d files" % SOURCES.size())


# --- the state machine -----------------------------------------------------------------------

var _cases := 0
var _world: Node3D
var p
var car: FakeCar
var traffic: FakeTraffic
var wallet: FakeWallet
var hud: FakeHud
var map: FakeMap
var missions: FakeMissions
var rivals: FakeRivals
var _log: Array[String] = []


## A fresh police on a straight two-way road 2 km long (x 0..2000 at z 0), the car at x 500.
## The L-shaped map loop (2026-10-31): the global random numbers are seeded for each case
## (FRESH_SEED), so a case's random draws (the guards' car spot, guards.gd `_spawn_car`) are the
## same on every run: "guard car follows 15 s" failed about 1 run in 12 (alone or under load)
## when 4 tries of 8 random spots in 8 s all missed the one road.
func _fresh(now := false, test_road: Dictionary = {}, city: Dictionary = {}) -> void:
	seed(FRESH_SEED)
	if _world != null:
		_world.free()
	_world = InputWorld.new()
	root.add_child(_world)
	map = FakeMap.new()
	_world.add_child(map)
	var g := {"nodes": [0.0, 0.0, 2000.0, 0.0], "scc": [1, 1], "ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 2000.0, 0.0], "k": "primary", "n": 2, "lw": 3.25, "o": 1.6,
				"v": 13.9, "s0": 1.0, "s1": 1999.0, "name": "Testowa"},
			{"a": 1, "b": 0, "p": [2000.0, 0.0, 0.0, 0.0], "k": "primary", "n": 2, "lw": 3.25, "o": 1.6,
				"v": 13.9, "s0": 1.0, "s1": 1999.0, "name": "Testowa"}]}
	var graph := LaneGraph.new(g if test_road.is_empty() else test_road, map)
	traffic = FakeTraffic.new()
	traffic.graph = graph
	_world.add_child(traffic)
	car = FakeCar.new()
	_world.add_child(car)
	car.global_position = Vector3(500.0, 0.0, 6.5)
	car.rotation.y = -PI * 0.5
	hud = FakeHud.new()
	_world.add_child(hud)
	var bubbles := FakeBubbles.new()
	hud.add_child(bubbles)
	var dialogue := Dialogue.new()
	dialogue.bubbles = bubbles
	_world.add_child(dialogue)
	wallet = FakeWallet.new()
	_world.add_child(wallet)
	var radio := FakeRadio.new()
	_world.add_child(radio)
	var sfx := FakeSfx.new()
	_world.add_child(sfx)
	missions = FakeMissions.new()
	_world.add_child(missions)
	rivals = FakeRivals.new()
	_world.add_child(rivals)
	p = Police.new()
	p.opts = {"now": now, "traffic_level": 0, "log": false}
	_world.add_child(p)
	var nodes := {"map": map, "graph": graph, "traffic": traffic, "car": car, "hud": hud, "bubbles": bubbles,
			"dialogue": dialogue, "wallet": wallet, "radio": radio, "sfx": sfx, "opts": p.opts,
			"missions": missions, "rivals": rivals}
	p.setup(nodes, city, _world)


## A patrol car at x (on the car's road, facing west, towards the car at x 500): a unit.
func _patrol(x: float):
	var d = traffic.add_police(0, 0, x)
	d.pos = Vector3(x, 0.0, 6.5)
	d.yaw = PI * 0.5
	d.persistent = false
	d.patrol = true
	traffic.police_spawned.emit(d)
	return p._unit_of.get(d)


func _steps(seconds: float, each := Callable()) -> void:
	for k in roundi(seconds / DT):
		if each.is_valid():
			each.call()
		p._step(DT)
	await process_frame


## A case: `ok` with a description, or a problem.
func _case(name: String, ok: bool, detail: String) -> void:
	_cases += 1
	if not ok:
		problems.append("P12 %s: %s" % [name, detail])
	elif verbose:
		print("  ok  %s: %s" % [name, detail])


func _machine() -> void:
	# Another timer holding every frame delays a step (ADR-0055) but never loses one: the wrong-way
	# and escape clocks count steps.
	_fresh()
	p.set_process(false)
	p._tick_t = 0.0
	var rival := RefCounted.new()
	var steps := 0
	for k in 120:
		await process_frame
		TickTurns.mine(rival, 0.0)
		var before: float = p._tick_t
		p._step(1.0 / 60.0)
		if p._tick_t < before:
			steps += 1
	_case("turns", steps >= 9 and absf(p._tick_t + steps * Police.TICK - 2.0) < 0.001,
			"%d steps in 2 s, %.3f s left over" % [steps, p._tick_t])
	# The first minute: nothing; then the start grace: warnings, never a chase.
	_fresh()
	var u = _patrol(560.0)
	p.clock = 30.0
	p._offence("speed", u)
	_case("first minute", p.strikes == 0 and p.phase == Police.Phase.CALM, "strikes %d" % p.strikes)
	p.clock = 90.0
	p._offence("speed", u)
	u.warn_wait = 0.0
	p._offence("red", u)
	_case("start grace", p.strikes == 2 and p.phase == Police.Phase.CALM, "2 strikes at 90 s, phase %s" % Police.PHASES[p.phase])
	# Two strikes within 45 s: koguty 1; a strike fades after 45 s.
	_fresh()
	u = _patrol(560.0)
	p.clock = 200.0
	p._offence("speed", u)
	await _steps(46.0)
	u.warn_wait = 0.0
	p._offence("red", u)
	_case("strike fades", p.phase == Police.Phase.CALM and p.strikes == 1, "a second offence 46 s later: %s, strikes %d" % [Police.PHASES[p.phase], p.strikes])
	await _steps(20.0)
	u.warn_wait = 0.0
	p._offence("speed", u)
	_case("two strikes", p.phase == Police.Phase.CHASE and p.level == 1, "two within 45 s: %s L%d" % [Police.PHASES[p.phase], p.level])
	# The wedding quest's leave (`lenient`): speed, a red light and a one-way street are nothing; a ram still is.
	_fresh()
	u = _patrol(560.0)
	p.clock = 200.0
	p.lenient = func() -> bool: return true
	for kind: String in ["speed", "red", "oneway", "speed"]:
		u.warn_wait = 0.0
		p._offence(kind, u)
	_case("with a wedding", p.strikes == 0 and p.phase == Police.Phase.CALM, "%s, strikes %d" % [Police.PHASES[p.phase], p.strikes])
	u.warn_wait = 0.0
	p._offence("ram", u)
	_case("a ram with a wedding", p.strikes > 0 or p.phase != Police.Phase.CALM, "nothing for a ram")
	p.lenient = Callable()
	# First-hour step 2: the chaser stays 30 m behind, in sight, the car moving: the pill reads
	# UCIEKAJ with no clock and its bar at the gap (30 of the 160 m they see); the chasers tire at 30 s; the
	# hidden backstop ends the chase at 120 s, at any level.
	for lvl in [1, 3]:
		_fresh(true)
		u = _patrol(470.0)
		car.vel = Vector3(4.0, 0.0, 0.0)
		p._start_chase(lvl, u, "check")
		var at := {"t0": p.clock, "ended": -1.0, "pill": [], "fresh": -1.0, "tired": -1.0}
		var keep := func() -> void:
			if u.driver != null:
				u.driver.pos = car.global_position - Vector3(30.0, 0.0, 0.0)
			var t: float = p.clock - at["t0"]
			if at["pill"].is_empty() and t > 2.0:
				at["pill"] = hud.pill.duplicate()
			if at["fresh"] < 0.0 and t > 29.0 and u.driver != null:
				at["fresh"] = u.driver.v_cap
			if at["tired"] < 0.0 and t > 31.0 and u.driver != null:
				at["tired"] = u.driver.v_cap
			if at["ended"] < 0.0 and p.phase == Police.Phase.CALM:
				at["ended"] = t
		await _steps(Police.BACKSTOP + 5.0, keep)
		var ended: float = at["ended"]
		_case("backstop L%d" % lvl, ended > 0.0 and absf(ended - Police.BACKSTOP) < 0.1 and hud.toasts.has(["KONIEC ZMIANY", "END OF SHIFT"]),
				"end of shift after %.2f s (backstop %.0f), toasts %s" % [ended, Police.BACKSTOP, hud.toasts])
		var pill: Array = at["pill"]
		var digits := RegEx.create_from_string("[0-9]")
		var no_clock: bool = pill.size() == 4 and digits.search(String(pill[0]) + String(pill[1])) == null
		_case("gap bar L%d" % lvl, no_clock and pill[0] == "UCIEKAJ" and pill[1] == "GET AWAY" and int(pill[3]) == 1
				and absf(float(pill[2]) - 30.0 / Police.SIGHT_REACH) < 0.03, "the pill %s" % [pill])
		_case("tired chasers L%d" % lvl, absf(float(at["fresh"]) - 30.0 * Unit.CHASE_SHARE) < 0.01
				and absf(float(at["tired"]) - 30.0 * Unit.TIRED_SHARE) < 0.01,
				"top speed %.1f m/s before %.0f s, %.1f m/s after" % [at["fresh"], Police.TIRE_AT, at["tired"]])
	# The search empties the bar: LOST m away, the pill SZUKAJĄ CIĘ in mode 2, half left after half of it.
	_fresh(true)
	u = _patrol(470.0)
	p._start_chase(1, u, "check")
	await _steps(Police.UNSEEN_FAR + Police.SEARCH * 0.5 + 0.2, func() -> void:
		if u.driver != null:
			u.driver.pos = car.global_position - Vector3(LOST, 0.0, 0.0))
	var sp: Array = hud.pill.duplicate()
	_case("search bar", p.phase == Police.Phase.SEARCH and sp[0] == "SZUKAJĄ CIĘ" and int(sp[3]) == 2 and absf(float(sp[2]) - 0.5) < 0.05,
			"the pill %s in %s" % [sp, Police.PHASES[p.phase]])
	# Mirek's garage: in the ring while a chaser sees the car, the chase goes on; unseen (the search),
	# it ends as an escape with the respray joke and the respect.
	_fresh(true)
	u = _patrol(470.0)
	car.vel = Vector3(4.0, 0.0, 0.0)
	p.garage_at = func() -> Vector3: return car.global_position + Vector3(2.0, 0.0, 0.0)
	p._start_chase(1, u, "check")
	await _steps(1.0, func() -> void: u.driver.pos = car.global_position - Vector3(30.0, 0.0, 0.0))
	var seen_on: bool = p.phase == Police.Phase.CHASE
	await _steps(0.5, func() -> void:
		if u.driver != null:
			u.driver.pos = car.global_position - Vector3(LOST, 0.0, 0.0))
	_case("garage ends it unseen", seen_on and p.phase == Police.Phase.CALM and wallet.respect == Police.ESCAPE_RESPECT
			and hud.toasts.has(["NOWY LAKIER, KTO PYTA?  +%d" % Police.ESCAPE_RESPECT, "NEW PAINT, WHO'S ASKING?  +%d RESPECT" % Police.ESCAPE_RESPECT]),
			"seen in the ring: chase %s; unseen: %s, respect %d, toasts %s" % [seen_on, Police.PHASES[p.phase], wallet.respect, hud.toasts])
	p.garage_at = Callable()
	# Hiding spots: a deck over the road's middle (x 1000) is found while the chase runs and shows
	# on the minimap 500 m from the car; none outside a chase.
	_fresh(true)
	map.hide_at = Vector2(1000.0, 0.0)
	u = _patrol(470.0)
	car.vel = Vector3(4.0, 0.0, 0.0)
	p._start_chase(1, u, "check")
	await _steps(1.0, func() -> void: u.driver.pos = car.global_position - Vector3(30.0, 0.0, 0.0))
	var shown: PackedVector2Array = hud.hides
	var found_ok: bool = shown.size() == 1 and shown[0].distance_to(Vector2(1000.0, 0.0)) < 30.0
	p._end("shift")
	await _steps(0.25)
	_case("hiding spots on the minimap", found_ok and hud.hides.is_empty(),
			"in the chase %s, after it %s" % [shown, hud.hides])
	map.hide_at = Vector2.INF
	# G13 leftovers: the chasers drive at 0.8 of the player's top speed, the TT's with the engine
	# at level 3 too (it outran every patrol at the fixed 24 m/s), re-read while the chase runs.
	_fresh(true)
	u = _patrol(470.0)
	car.vel = Vector3(4.0, 0.0, 0.0)
	p._start_chase(1, u, "check")
	var hold := func() -> void:
		if u.driver != null:
			u.driver.pos = car.global_position - Vector3(30.0, 0.0, 0.0)
	await _steps(1.0, hold)
	var hatch_cap: float = u.driver.v_cap if u.driver != null else -1.0
	# Street races R1: a chaser drives in racer mode (pull, corners, careful through reds); racer AI
	# step 6b part 2: on the racers' driver, ladder.gd POLICE's numbers, a plan to the player's
	# street, one of the chase's session's racers.
	var racer_accel: float = u.driver.race_accel if u.driver != null else -1.0
	var police_racer: Dictionary = preload("res://scripts/ladder.gd").POLICE
	# On the shared speed curve (pull_curve.gd, RaceSession.arm_racer): the profile's pull converted.
	var police_pull: float = preload("res://scripts/pull_curve.gd").racer_pull(float(police_racer["race_accel"]), float(police_racer["share"]), u.driver.race_top) if u.driver != null else -2.0
	var armed: bool = u.driver != null and absf(racer_accel - police_pull) < 0.01 \
			and absf(u.driver.race_lat - float(police_racer["lat"])) < 0.01 and absf(u.driver.race_brake - float(police_racer["brake"])) < 0.01
	var raced: bool = u.driver != null and u.driver.plan != null and p.chase_route.session.racer_of(u.driver) != null
	_case("chase racer mode", armed and raced, "race_accel %.1f m/s², lat %.1f, brake %.1f, a plan %s, in the chase's session %s" % [
			racer_accel, u.driver.race_lat if u.driver != null else -1.0, u.driver.race_brake if u.driver != null else -1.0,
			u.driver != null and u.driver.plan != null, u.driver != null and p.chase_route.session.racer_of(u.driver) != null])
	var tt: Dictionary = Upgrades.stats("tt", {"engine": Upgrades.MAX_LEVEL})
	car.top_mult = float(tt["top_mult"])
	await _steps(1.0, hold)
	var tt_cap: float = u.driver.v_cap if u.driver != null else -1.0
	var want: float = 30.0 * float(tt["top_mult"]) * 0.8
	_case("chase pace", absf(hatch_cap - 24.0) < 0.01 and absf(tt_cap - want) < 0.01 and absf(p.chase_top() - want) < 0.01,
			"hatch %.1f m/s, TT engine 3 %.1f m/s (want %.1f)" % [hatch_cap, tt_cap, want])
	car.top_mult = 1.0
	# No level rises in the backstop's last 10 s; a ram raises once per 10 s before that.
	_fresh(true)
	u = _patrol(470.0)
	car.vel = Vector3(4.0, 0.0, 0.0)
	p._start_chase(1, u, "check")
	await _steps(5.0, func() -> void: u.driver.pos = car.global_position - Vector3(30.0, 0.0, 0.0))
	p._offence("ram", u)
	var raised: int = p.level
	p._offence("ram", u)
	_case("ram raises once in 10 s", raised == 2 and p.level == 2, "two rams at 5 s: L%d" % p.level)
	await _steps(Police.BACKSTOP - Police.NO_RISE - 4.0, func() -> void: u.driver.pos = car.global_position - Vector3(30.0, 0.0, 0.0))
	p._offence("ram", u)
	_case("no rise in the last 10 s", p.level == 2, "a ram at %.0f s of the %.0f s backstop: L%d" % [p.chase_t, Police.BACKSTOP, p.level])
	# Escape: out of sight and far, the search after UNSEEN_FAR s, the escape SEARCH s later (+15 respect, once).
	_fresh(true)
	u = _patrol(470.0)
	p._start_chase(1, u, "check")
	u.driver.pos = car.global_position - Vector3(LOST, 0.0, 0.0)
	await _steps(Police.UNSEEN_FAR + 0.25)
	var searched: bool = p.phase == Police.Phase.SEARCH
	var e1 := {"t": p.clock, "esc": -1.0}
	await _steps(Police.SEARCH + 1.0, func() -> void:
		if u.driver != null:
			u.driver.pos = car.global_position - Vector3(LOST, 0.0, 0.0)
		if e1["esc"] < 0.0 and p.phase == Police.Phase.CALM:
			e1["esc"] = p.clock - e1["t"])
	var esc: float = e1["esc"]
	_case("escape", searched and absf(esc - Police.SEARCH) < 0.3 and wallet.respect == Police.ESCAPE_RESPECT,
			"search at %.0f m, escaped %.2f s later, respect %d" % [LOST, esc, wallet.respect])
	# Out of sight for UNSEEN s searches too; a hiding spot (under a deck) escapes SEARCH_HIDDEN s later.
	_fresh(true)
	u = _patrol(470.0)
	p._start_chase(1, u, "check")
	map.hide_at = Vector2(500.0, 6.5)
	var h := {"t": p.clock, "hid": -1.0}
	await _steps(10.0, func() -> void:
		if u.driver != null:
			u.driver.pos = car.global_position - Vector3(60.0, 0.0, 0.0)
		if h["hid"] < 0.0 and p.phase == Police.Phase.CALM:
			h["hid"] = p.clock - h["t"])
	var hid: float = h["hid"]
	_case("hiding spot", absf(hid - (Police.UNSEEN + Police.SEARCH_HIDDEN)) < 0.4,
			"under a deck: escaped after %.2f s (%.0f s unseen + %.0f s)" % [hid, Police.UNSEEN, Police.SEARCH_HIDDEN])
	# Seen again within 50 m during the search: back to the chase.
	_fresh(true)
	u = _patrol(470.0)
	p._start_chase(1, u, "check")
	u.driver.pos = car.global_position - Vector3(LOST, 0.0, 0.0)
	await _steps(Police.UNSEEN_FAR + 1.0)
	var was: int = p.phase
	u.driver.yaw = -PI * 0.5
	u.driver.pos = car.global_position - Vector3(30.0, 0.0, 0.0)
	await _steps(0.5)
	_case("seen again", was == Police.Phase.SEARCH and p.phase == Police.Phase.CHASE, "a unit 30 m away in the search: %s" % Police.PHASES[p.phase])
	# Pulled over: stopped 12 m before a chaser for 1.5 s; the conversation ends in a caution
	# in under 10 s, then the cooldown: warnings only, but a ram chases.
	_fresh(true)
	p.now = false
	p.grace_over = true
	u = _patrol(470.0)
	p._start_chase(1, u, "check")
	car.vel = Vector3.ZERO
	u.driver.pos = car.global_position - Vector3(17.0, 0.0, 0.0)
	var pk := {"t": p.clock, "pulled": -1.0, "talked": -1.0, "lines": [] as Array[String]}
	p.log_sink = pk["lines"]
	await _steps(12.0, func() -> void:
		if pk["pulled"] < 0.0 and p.phase == Police.Phase.PULLOVER:
			pk["pulled"] = p.clock - pk["t"]
		if pk["pulled"] > 0.0 and pk["talked"] < 0.0 and p.phase == Police.Phase.CALM:
			pk["talked"] = p.clock - pk["t"] - pk["pulled"])
	var pulled: float = pk["pulled"]
	var talked: float = pk["talked"]
	_case("P4 lines", _p4_problem(pk["lines"]) == "", _p4_problem(pk["lines"]))
	_case("pull-over", absf(pulled - Police.PULL_HOLD) < 0.25 and talked > 0.0 and talked < 10.0 and wallet.cautions_today == 1,
			"pulled over %.2f s after stopping, caution %.1f s later (n=%d)" % [pulled, talked, wallet.cautions_today])
	_case("cooldown", p.cooldown > 170.0, "cooldown %.0f s" % p.cooldown)
	var u2 = _patrol(560.0)
	p._offence("speed", u2)
	u2.warn_wait = 0.0
	p._offence("red", u2)
	_case("cooldown warns", p.phase == Police.Phase.CALM and p.strikes == 2, "2 strikes in the cooldown: %s" % Police.PHASES[p.phase])
	p._offence("ram", u2)
	_case("cooldown ram", p.phase == Police.Phase.CHASE, "a ram in the cooldown: %s" % Police.PHASES[p.phase])
	# The helicopter ends a chase (no bonus).
	var before: int = wallet.respect
	p.flying = true
	await _steps(0.1)
	p.flying = false
	_case("helicopter", p.phase == Police.Phase.CALM and wallet.respect == before, "took off: %s, respect %d" % [Police.PHASES[p.phase], wallet.respect])
	# Every case: the złoty untouched; every chase that started ended.
	_case("wallet", wallet.zl == 120 and wallet.forbidden == 0, "%d zł, %d forbidden writes" % [wallet.zl, wallet.forbidden])
	_case("starts = ends", p.chases_started == p.chases_ended, "%d started, %d ended" % [p.chases_started, p.chases_ended])
	await _stacked_pull_over()
	# PT-75: a stop shorter than PULL_HOLD, then driving off, is no pull-over: the chase goes on.
	_fresh(true)
	p.now = false
	p.grace_over = true
	var ub = _patrol(470.0)
	p._start_chase(1, ub, "check")
	car.vel = Vector3.ZERO
	ub.driver.pos = car.global_position - Vector3(17.0, 0.0, 0.0)
	await _steps(Police.PULL_HOLD * 0.6)
	car.vel = Vector3(8.0, 0.0, 0.0)
	await _steps(Police.PULL_HOLD)
	_case("short stop", p.phase == Police.Phase.CHASE and p._still == 0.0,
			"stopped %.1f s, drove off: %s" % [Police.PULL_HOLD * 0.6, Police.PHASES[p.phase]])
	_world.free()
	print("P12 state machine: %d cases" % _cases)


## Build 19's Mac gate (2026-12-06): P4 failed with "stopped at frame -1" for two days although
## the pull-over and the caution happened, because PT-75 renamed the log line ("stopped by unit"
## -> "stopping by unit") and tools/verify.sh still grepped the old words. So this case reads the
## P4 patterns from verify.sh itself and holds them against the lines this pull-over logged:
## each must match a line, in the run's order (stop, pull-over, caution). "" when all do.
func _p4_problem(lines: Array[String]) -> String:
	var path := ProjectSettings.globalize_path("res://").path_join("../tools/verify.sh").simplify_path()
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return "cannot read %s" % path
	var pats: Array[String] = []
	var inside := false
	var quoted := RegEx.create_from_string("frame_of '([^']+)'")
	for row in f.get_as_text().split("\n"):
		if row.strip_edges().begins_with("police_run "):
			inside = row.strip_edges().begins_with("police_run p4 ")
		elif inside:
			for m in quoted.search_all(row):
				pats.append(m.get_string(1))
	if pats.size() < 3:
		return "found %d frame_of patterns for P4 in verify.sh, want 3 (stop, pull-over, caution)" % pats.size()
	var last := -1
	for pat in pats:
		var re := RegEx.create_from_string(pat)
		var at := -1
		for i in lines.size():
			if re.search(lines[i]) != null:
				at = i
				break
		if at < 0:
			return "verify.sh's P4 pattern '%s' matches none of the %d police lines (%s)" % [pat, lines.size(), " | ".join(lines.slice(0, 6))]
		if at < last:
			return "verify.sh's P4 pattern '%s' matches line %d, before the previous pattern's %d" % [pat, at, last]
		last = at
	return ""


# --- part two (loop 3g-2) --------------------------------------------------------------------

## The escort's car at x on the car's road (edge 0, eastbound): 2000 - x left on its route.
func _put(d, x: float) -> void:
	d.edge = 0
	d.s = x
	d.pos = Vector3(x, 0.0, 6.5)


## A city guard of the posts file moved to (x, z) by the road, staffed (a fixed slot).
func _guard_at(x: float, z: float):
	var g = p.guards.guards[0]
	g.home = Vector2(x, z)
	g.pos = g.home
	g.slot = Guards.SLOT0
	g.set_role("post")
	return g


## A unit on the overpass must neither pull over the player nor mask a unit on the same road.
func _stacked_pull_over() -> void:
	_fresh(true)
	var overhead: Unit = _patrol(495.0)
	p._start_chase(1, overhead, "check")
	overhead.driver.pos = car.global_position + Vector3(-5.0, 6.0, 0.0)
	await _steps(Police.PULL_HOLD + 0.25)
	_case("B-12 overhead chaser", p.phase == Police.Phase.CHASE,
			"stopped below an overpass, phase %s" % Police.PHASES[p.phase])
	if p.phase == Police.Phase.CHASE:
		var same_road: Unit = _patrol(485.0)
		p._engage(same_road, "chaser")
		await _steps(Police.PULL_HOLD + 0.25)
		_case("B-12 same-level chaser", p.phase == Police.Phase.PULLOVER and p._talk_unit == same_road,
				"the nearer overhead unit hid the chaser on the player's road")


## Stop beside a chaser across a roof cell, then open the sightline without moving either car.
func _occluded_pull_over() -> void:
	for distance: float in [17.0, 7.0]:
		_fresh(true)
		var u: Unit = _patrol(500.0 - distance)
		map.wall_x = 500.0 - distance * 0.5
		p._start_chase(1, u, "check")
		await _steps(Police.PULL_HOLD + 0.25)
		_case("CH-05 occluded stop", p.phase == Police.Phase.CHASE and p._still == 0.0 and not u.sees,
				"a chaser %.0f m away behind a wall cannot accumulate the stop timer" % distance)
		map.wall_x = INF
		await _steps(Police.PULL_HOLD + 0.25)
		_case("CH-05 clear stop", p.phase == Police.Phase.PULLOVER and p._talk_unit == u,
				"the same chaser can pull over once it sees the stopped player")


## The player must stop for a fresh hold when a chaser loses sight or switches to SEARCH.
func _interrupted_pull_over() -> void:
	for interruption: String in ["distance", "sight"]:
		_fresh(true)
		var u: Unit = _patrol(493.0)
		p._start_chase(1, u, "check")
		p._chase_frame(Police.PULL_HOLD - 0.2)
		_case("CH-09 partial hold", p.phase == Police.Phase.CHASE and p._still > 0.0,
				"the player had almost stopped long enough")
		if interruption == "distance":
			u.dist = Police.ESCAPE_DIST + 1.0
		else:
			map.wall_x = 496.0
			p._perceive()
		p._chase_frame(DT)
		_case("CH-09 %s interrupted hold" % interruption, p._still == 0.0
				and p.phase == Police.Phase.CHASE,
				"the current stop must expire as soon as the chaser is too far or cannot see")
		map.wall_x = INF
		p._perceive()
		p._chase_frame(DT)
		p._chase_frame(0.3)
		_case("CH-09 %s fresh stop" % interruption, p.phase == Police.Phase.CHASE,
				"briefly stopping after reacquisition must not pull the player over")
		if p.phase == Police.Phase.CHASE:
			p._chase_frame(Police.PULL_HOLD)
			_case("CH-09 %s full stop" % interruption, p.phase == Police.Phase.PULLOVER,
					"an uninterrupted new hold must still pull the player over")


## The officer's stop uses their own sightline, with the same level limit as a chaser.
func _occluded_lizak() -> void:
	for obstruction: String in ["wall", "other level", "clear"]:
		_fresh(true)
		var u: Unit = _patrol(493.0)
		u.set_role("trap")
		var trap := {"id": 1, "unit": u, "officer": Vector2(493.0, 6.5), "dir": Vector2.RIGHT, "limit": 13.9}
		p._lizak(trap, 30.0, 7.0)
		if obstruction == "wall":
			map.wall_x = 496.0
		elif obstruction == "other level":
			car.global_position.y = Police.PULL_LEVEL_GAP + 0.5
		p._lizak_frame(DT)
		var clear := obstruction == "clear"
		var expected := Police.Phase.PULLOVER if clear else Police.Phase.LIZAK
		_case("R05 lizak %s" % obstruction, p.phase == expected and (not clear or p._talk_unit == u),
				"the officer can stop the player at the same level with a clear sightline")


## A night-meet raid supersedes the roadside stop and can be called off with the meet.
func _raid_during_lizak() -> void:
	_fresh(true)
	var u: Unit = _patrol(493.0)
	u.set_role("trap")
	var trap := {"id": 1, "unit": u, "officer": Vector2(493.0, 6.5), "dir": Vector2.RIGHT, "limit": 13.9}
	p._lizak(trap, 30.0, 7.0)
	_case("R10 empty raid", p.raid(car.global_position, 0, 1) == 0 and not p.raid_chase
			and p.phase == Police.Phase.LIZAK and trap["waving"],
			"an empty raid must leave the officer encounter running")
	var sent: int = p.raid(car.global_position, 2, 1, 0.0)
	_case("R10 raid supersedes lizak", sent > 0 and p.phase == Police.Phase.CHASE and p.raid_chase
			and p.chases_started == 1 and not trap["waving"] and p._chaser() != null,
			"the raid needs a real chase and the officer must stop waving")
	if p.phase == Police.Phase.LIZAK:
		car.vel = Vector3.RIGHT * 10.0
		p._lizak_frame(Police.LIZAK_LONGEST + DT)
	p.stand_down()
	_case("R10 raid stands down", p.phase == Police.Phase.CALM and not p.raid_chase and p._engaged.is_empty()
			and p.chases_started == p.chases_ended,
			"giving up the meet must clear the raid and its engaged units")


## A raid renews the chase even when the new patrols are beyond ordinary rediscovery range.
func _raid_during_search() -> void:
	_fresh(true)
	var u: Unit = _patrol(400.0)
	p._start_chase(1, u, "check")
	u.dist = Police.ESCAPE_DIST + 1.0
	u.sees = false
	p._chase_frame(Police.UNSEEN_FAR)
	_case("R10a setup", p.phase == Police.Phase.SEARCH, "the existing chase entered SEARCH")
	p._search_t = Police.SEARCH - DT * 0.25
	p.chase_t = 27.0
	var started: int = p.chases_started
	var ended: int = p.chases_ended
	var sent: int = p.raid(car.global_position, 3, 2, 0.0)
	_case("R10a raid resumes chase", sent > 0 and p.phase == Police.Phase.CHASE
			and p.level == 2 and p.top_level == 2 and p._search_t == 0.0 and p.chase_t == 27.0,
			"the raid must resume at level 2, clear the search timer and preserve chase time")
	p._chase_frame(DT)
	_case("R10a raid survives old deadline", p.phase == Police.Phase.CHASE and p.raid_chase
			and p.chases_started == started and p.chases_ended == ended,
			"the old deadline must not end the raid or count a new chase")
	_check_joined_raid("SEARCH")


func _raid_during_chase() -> void:
	_fresh(true)
	p._start_chase(1, _patrol(470.0), "check")
	var sent: int = p.raid(car.global_position, 3, 2, 0.0)
	_case("S4-4 raid joins CHASE", sent > 0 and p.phase == Police.Phase.CHASE and p.chases_started == 1,
			"the raid must reinforce the running chase")
	_check_joined_raid("CHASE")


func _check_joined_raid(origin: String) -> void:
	var ended: int = p.chases_ended
	p.stand_down()
	_case("S4-4 stand down after " + origin, p.phase == Police.Phase.CHASE and p.chases_ended == ended,
			"quitting the meet must leave the chase that was already on")
	for u: Unit in p._engaged:
		u.dist = 110.0
		u.sees = true
	p._chase_frame(DT)
	_case("S4-4 raid distance after " + origin, p.phase == Police.Phase.CHASE,
			"a reinforced chase must stay active at 110 m")
	for u: Unit in p._engaged:
		u.dist = Police.RAID_ESCAPE
		u.sees = false
	p._chase_frame(Police.UNSEEN_FAR)
	_case("S4-4 raid search after " + origin, p.phase == Police.Phase.SEARCH,
			"the raid must enter SEARCH at 160 m")


func _drag_pull_over() -> void:
	_fresh(true)
	var u: Unit = _patrol(493.0)
	p._start_chase(1, u, "check")
	u.dist = 7.0
	u.sees = true
	p._chase_frame(Police.PULL_HOLD * 0.9)
	p.drag_active = true
	p._chase_frame(Police.PULL_HOLD)
	_case("S3-33 live drag", p.chasing() and not p.control_car(car, DT),
			"a chaser at the line cannot hold the car once the drag takes control")
	if p.chasing():
		p.drag_active = false
		p._chase_frame(Police.PULL_HOLD * 0.5)
		_case("S3-33 stop timer reset", p.chasing(),
				"the stop timer starts fresh when the drag releases control")
		p._chase_frame(Police.PULL_HOLD)
		_case("S3-33 after drag", p.phase == Police.Phase.PULLOVER,
				"an ordinary stop works again once the drag releases control")


## The late searchlight pursuit may reach the line without taking control before staging.
func _stadium_raid_pull_over() -> void:
	_fresh(true)
	var sent: int = p.raid(car.global_position, 3, 2, 0.0, false)
	for u: Unit in p._engaged:
		u.dist = 7.0
		u.sees = true
	p._chase_frame(Police.PULL_HOLD + DT)
	_case("NM04 staging during the stadium pursuit", sent > 0 and p.chasing() and p.can_stage_drag() and p._still == 0.0,
			"the late raid dispatches but a nearby chaser cannot prevent staging")
	p.stand_down()
	var u: Unit = _patrol(493.0)
	p._start_chase(1, u, "check")
	u.dist = 7.0
	u.sees = true
	p._chase_frame(Police.PULL_HOLD + DT)
	_case("NM04 ordinary stop after the stadium pursuit", p.phase == Police.Phase.PULLOVER and not p.can_stage_drag(),
			"the exception ends with the meet pursuit and an ordinary stop still gates staging")


## Build 22 play-test: a car that stands through the raid is not pulled over as the race starts; once
## it has driven off, a stop beside a chaser counts as ever.
func _raid_found_standing() -> void:
	_fresh(true)
	var from: Vector3 = car.global_position
	var sent: int = p.raid(from, 3, 2, 0.0)
	var beside := func() -> void:
		for u: Unit in p._engaged:
			u.dist = 7.0
			u.sees = true
			u.driver.pos.y = car.global_position.y
	beside.call()
	for k in 20:
		if p.phase == Police.Phase.CHASE:
			p._chase_frame(Police.PULL_HOLD)
	_case("raid finds a standing car", sent > 0 and p.phase == Police.Phase.CHASE and not p.control_car(car, DT),
			"a car that has not moved since the raid keeps its pedals")
	car.global_position = from + Vector3.RIGHT * (Police.RAID_LEFT + 1.0)
	beside.call()
	p._chase_frame(DT)
	car.global_position = from
	beside.call()
	p._chase_frame(Police.PULL_HOLD + DT)
	_case("raid stops a car that drove off", p.phase == Police.Phase.PULLOVER, "a stop after driving away is a pull-over, also back at the meet")


## Fill the real police car and unit pools, then release and reuse the dedicated scene slot.
func _stadium_scene_pool() -> void:
	_fresh(true)
	p.set_process(false)
	var road := preload("res://scripts/traffic.gd").new()
	_world.add_child(road)
	road.set_process(false)
	await road.setup(p.graph, map, null, {})
	road.police_released.connect(p._on_released)
	p.traffic = road
	var at := Vector3(500.0, 0.0, 20.0)
	for i in Police.POOL:
		p.scene_car(0, 0, 500.0 + i * 5.0, at + Vector3(i * 5.0, 0.0, 0.0), 0.0, 0)
	_case("NM04 shared scene pool full", p._free.is_empty() and road.add_police(0, 0, 500.0) == null,
			"all shared units and cars are in use")
	for i in 2:
		var d = p.scene_car(0, 0, 500.0, at, 0.0, 0, true)
		_case("NM04 reserved patrol %d" % i, d != null and d.active and d.parked and d.lights and d.reg == -1
				and d.pos == at and p._unit_of.get(d) == p._scene_reserve,
				"the standby car parks lit off the road with its dedicated unit")
		p.phase = Police.Phase.CHASE
		_case("NM04 standby never pursues %d" % i, not p.scene_to_chaser(d) and p._engaged.is_empty(),
				"even an active chase cannot recruit the standby car")
		p.scene_leave(d)
		_case("NM04 reserved patrol released %d" % i, d != null and not d.active and d.slot == -1
				and p._scene_reserve.driver == null and p._free.is_empty() and road.drivers().size() == Police.POOL,
				"releasing returns both reservations and leaves shared capacity intact")


func _lizak_after_relocation() -> void:
	for mode: String in ["map jump", "Fotka", "drive past"]:
		_fresh(true)
		var u: Unit = _patrol(530.0)
		u.set_role("trap")
		var trap := {"id": 1, "unit": u, "officer": Vector2(530.0, 6.5), "dir": Vector2.RIGHT, "limit": 13.9}
		p._lizak(trap, 30.0, 30.0)
		if mode == "map jump":
			car.global_position = Vector3(700.0, 0.0, 40.0)
			car.vel = Vector3.ZERO
			car.reset_physics_interpolation()  # The normal map jump does this after moving the car.
			p._step(DT)
			_case("S3-46 map jump", p.calm() and not trap["waving"] and p.chases_started == 0,
					"relocating the car clears the wave without starting a chase")
			continue
		if mode == "Fotka":
			var game: Node = load("res://scripts/main.gd").new()
			game.car = car
			game.hud = hud
			game.follow = false
			game._started = true
			game.cam = Camera3D.new()
			game.fotka = load("res://scripts/fotka.gd").new()
			_world.add_child(game.cam)
			_world.add_child(game.fotka)
			game.fotka.closed.connect(game._on_fotka_closed)
			var parked: Transform3D = car.global_transform
			game._open_fotka()
			var opened: bool = game.fotka.is_open()
			for i in roundi(2.0 / DT):
				p._step(DT)
			game.fotka.close()
			_case("S3-46 Fotka stationary reset", opened and car.global_transform == parked
					and p.phase == Police.Phase.LIZAK and trap["waving"],
					"opening and closing Fotka at the same position must leave the wave active")
			game.free()
		car.vel = Vector3.RIGHT * 30.0
		for i in 130:
			car.global_position += car.vel * DT
			p._step(DT)
		_case("S3-46 wave after " + mode, p.chases_started == 1 and not trap["waving"],
				"driving past an officer's wave can still start a chase")


## Put two visible patrols in the same perception pass and exercise both hold windows.
func _patrol_hold() -> void:
	_fresh(true)
	p._start_chase(1, _patrol(470.0), "check")
	var a: Unit = _patrol(460.0)
	var b: Unit = _patrol(450.0)
	p.clock += Police.LEVEL_HOLD
	p._perceive()
	_case("CH-08 one raise", a.sees and b.sees and p.level == 2 and p._engaged.size() == 2,
			"two visible patrols can add one pursuer during the hold")
	p._perceive()
	_case("CH-08 hold resets", p.level == 2, "the second patrol still waits")
	p.clock += Police.LEVEL_HOLD
	p._perceive()
	_case("CH-08 next raise", p.level == 3 and p._engaged.size() == 3, "the next hold allows another pursuer")


## Junctions at both ends, with one-way strips or matching lanes in both directions.
func _block_road(lanes: int, width: float, two_way := false) -> Dictionary:
	var offset := width * (0.5 if two_way else (1.0 - lanes * 0.5) - 0.5)
	var edges: Array = []
	for arc: Array in [[0, 1], [1, 2], [1, 3], [1, 0], [0, 4], [0, 5]]:
		if arc == [1, 0] and not two_way:
			break
		var points: Array = [Vector2.ZERO, Vector2(760, 0), Vector2(1000, -100), Vector2(1000, 100),
				Vector2(-240, -100), Vector2(-240, 100)]
		var a: Vector2 = points[arc[0]]
		var b: Vector2 = points[arc[1]]
		var trunk: bool = arc[0] + arc[1] == 1
		edges.append({"a": arc[0], "b": arc[1], "p": [a.x, a.y, b.x, b.y], "k": "primary",
				"n": lanes if trunk else 1, "lw": width if trunk else 3.5, "o": offset if trunk else 1.6,
				"v": 13.9, "s0": 1.0, "s1": a.distance_to(b) - 1.0, "name": "Testowa"})
	return {"nodes": [0.0, 0.0, 760.0, 0.0, 1000.0, -100.0, 1000.0, 100.0, -240.0, -100.0, -240.0, 100.0],
			"scc": [1, 1, 1, 1, 1, 1], "ctrl": [], "poles": [], "portals": [], "edges": edges}


## Check the actual parked boxes by projecting their four corners onto the cross-road axis.
func _parked_span(d: FakeDriver, across := Vector2.DOWN) -> Vector2:
	var span := Vector2(INF, -INF)
	var basis := Basis(Vector3.UP, d.yaw)
	for x: float in [-0.5, 0.5]:
		for z: float in [-0.5, 0.5]:
			var corner := d.pos + basis * Vector3(d.size.x * x, 0.0, d.size.z * z)
			var off := Vector2(corner.x, corner.z).dot(across)
			span.x = minf(span.x, off)
			span.y = maxf(span.y, off)
	return span


func _single_opening(d: FakeDriver, e: int) -> float:
	var g: LaneGraph = traffic.graph
	var across := Vector2.DOWN if e == 0 else Vector2.UP
	var span := _parked_span(d, across)
	var left := g.lane_offset(e, 0) - g.e_lw[e] * 0.5
	var right := g.lane_offset(e, g.e_lanes[e] - 1) + g.e_lw[e] * 0.5
	return maxf(minf(span.x, right) - left, right - maxf(span.y, left))


func _block_approach(edge: int) -> void:
	traffic.screen = false
	p._edge = edge
	p._s = 500.0


## Check L2 and L3 on real narrow widths, including opposite approaches and parked cars.
func _roadblock() -> void:
	for edge: int in [0, 3]:
		for roadblock: bool in [false, true]:
			_fresh(true, _block_road(1, 1.5, true))
			_block_approach(edge)
			var logs: Array[String] = []
			p.log_sink = logs
			if roadblock:
				p._place_roadblock()
			else:
				p._place_blocker()
			_case("R04 1.5 m lanes", traffic.cars.is_empty() and logs.any(
					func(line: String) -> bool: return "too narrow" in line),
					"the %s is skipped and logged on approach %d" % ["V" if roadblock else "single blocker", edge])

			_fresh(true, _block_road(2, 3.0, true))
			_block_approach(edge)
			if roadblock:
				p._place_roadblock()
			else:
				p._place_blocker()
			var single: bool = traffic.cars.size() == 1 and traffic.cars[0].parked and p._engaged[0].role() == "blocker"
			_case("R04 opposing traffic", single and _single_opening(traffic.cars[0], edge) >= 2.799
					and _single_opening(traffic.cars[0], 3 - edge) >= 2.799,
					"a single blocker leaves a full lane both ways, approach %d (L%d)" % [edge, 3 if roadblock else 2])

	_fresh(true, _block_road(2, 3.0))
	_block_approach(0)
	p._place_roadblock()
	_case("R04 2 x 3 m one-way", traffic.cars.size() == 1 and _single_opening(traffic.cars[0], 0) >= 2.799,
			"the roadblock fallback leaves 2.8 m on a one-way road")
	_fresh(true, _block_road(1, 2.5))
	_block_approach(0)
	p._place_blocker()
	_case("R04 minimum-width street", traffic.cars.size() == 1 and _single_opening(traffic.cars[0], 0) >= 2.499,
			"the single blocker stays outside a 2.5 m lane")

	for lanes: int in [2, 3]:
		_fresh(true, _block_road(lanes, 3.25))
		_block_approach(0)
		var logs: Array[String] = []
		p.log_sink = logs
		p._start_chase(2, _patrol(470.0), "check")
		var blocker: Unit = p._engaged[-1]
		p._raise("check")
		_case("R01 L2 to L3 at the same junction", p.level == 3 and blocker.role() == "blocker"
				and traffic.cars.size() == 2 and p._engaged.size() == 2 and logs.any(
				func(line: String) -> bool: return "a parked vehicle occupies the spot" in line),
				"a %d-lane approach keeps the existing blocker and logs the skipped roadblock" % lanes)

	_fresh(true, _block_road(3, 3.25, true))
	_block_approach(0)
	var parked: FakeDriver = traffic.add_police(3, 1, 7.0)
	parked.kind = 0
	traffic.park(parked, 3, 7.0, parked.pos, PI * 0.5)
	p._place_blocker()
	p._place_roadblock()
	_case("R01 other parked car", traffic.cars.size() == 1 and p._engaged.is_empty(),
			"both placements leave a junction occupied by an ordinary car on the reverse edge alone")

	_fresh(true, _block_road(3, 3.25), {"parked": PackedFloat32Array([753.0, 0.0, -PI * 0.5, 0.0])})
	_block_approach(0)
	p._place_blocker()
	p._place_roadblock()
	_case("R01 mapped parked car", traffic.cars.is_empty(), "a city parked car reserves the approach before it streams in")

	_fresh(true, _block_road(3, 3.25))
	_block_approach(0)
	var soft := SoftThings.new()
	_world.add_child(soft)
	p.set("soft_things", soft)
	var moved := SoftThings.Parked.new()
	moved.bay.origin = Vector3(753.0, 0.0, 12.0)
	moved.xf = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(753.0, 0.0, 0.0))
	soft._off_bay.append(moved)
	p._place_blocker()
	p._place_roadblock()
	_case("R01 moved parked car", traffic.cars.is_empty(), "a car pushed out of its bay reserves its current spot")

	_fresh(true, _block_road(3, 3.25))
	_block_approach(0)
	p._start_chase(3, _patrol(470.0), "check")
	var gap := -INF
	if traffic.cars.size() == 3 and traffic.cars[1].parked and traffic.cars[2].parked:
		gap = _parked_span(traffic.cars[2]).x - _parked_span(traffic.cars[1]).y
	_case("R01 direct L3", p._engaged.size() == 3 and gap >= 4.0,
			"the direct chase gets just the two-car V, opening %.2f m" % gap)

	# The V breaks up on screen: its two cars share one station, so the second waits for the first.
	_fresh(true, _block_road(3, 3.25))
	_block_approach(0)
	p._place_roadblock()
	traffic.screen = true
	var arms: Array = p._engaged.duplicate()
	for arm in arms:
		p.dismiss(arm)
	var one_out: bool = arms.size() == 2 and not arms[0].driver.parked and arms[1].driver.parked
	arms[0].driver.s += Police.PULL_CLEAR + 1.0
	p._pull_waiting()
	_case("V pulls out one at a time", one_out and not arms[1].driver.parked,
			"first out %s, second parked %s" % [not arms[0].driver.parked, arms[1].driver.parked])

	_fresh(true, _block_road(3, 3.25))
	_block_approach(0)
	traffic.adds_before_failure = 1
	p._place_roadblock()
	_case("CH-11 roadblock rollback", traffic.adds_before_failure == 0 and traffic.cars.is_empty()
			and p._engaged.is_empty() and p._unit_of.is_empty(),
			"the second add failed and the first reservation was returned")


## Police on the minimap (F 2026-12-22): only a car that can see an offence is a patrol's shield, a
## radar shows its strip only while it could stop the car, the V is one mark with its two cars apart
## from the chasers' dots, and the limit sign is up and red only when the police near would act.
## A radar only stops drivers on the officer's level, and authored traps snap to open roads.
func _trap_levels() -> void:
	_fresh(true)
	var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var fake_graph: LaneGraph = p.graph
	p.graph = LaneGraph.new(city["graph"], map)
	var rows: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Police.TRAPS_PATH))
	for row: Dictionary in rows["traps"]:
		if not row.has("officer"):
			continue
		var trap: Dictionary = p._trap_from(row)
		_case("open radar road %d" % row["id"], not trap.is_empty() and p.graph.e_tn[trap["edge"]] < 0,
				"the officer must snap to an open road")
	p.graph = fake_graph
	var u: Unit = _patrol(525.0)
	u.set_role("trap")
	var t := {"id": 9, "car": Vector2(525.0, 9.0), "officer": Vector2(522.0, 9.0), "dir": Vector2.RIGHT,
			"limit": 13.9, "rearm": 0.0, "unit": u, "slot": -1, "known": true, "waving": false}
	p.traps = [t]
	car.vel = Vector3(100.0 / 3.6, 0.0, 0.0)
	car.position.y = -8.0
	p._traps_frame()
	_case("radar above another road", p.calm() and p.trap_flashes == 0, "a radar measured through the ceiling")
	car.position.y = 0.0
	p._traps_frame()
	_case("radar on the same road", p.phase == Police.Phase.LIZAK and p.trap_flashes == 1,
			"an officer on the driver's road should wave the lizak")


func _police_map() -> void:
	_fresh()
	# A street race sends the patrols home: the traffic level read at every look round must not call them back.
	p.level_now = func() -> int: return 3
	p.off_duty = true
	p._perceive()
	var home: bool = traffic.police_target == 0
	p.off_duty = false
	p._perceive()
	_case("patrols off duty", home and traffic.police_target == Police.PATROLS[3], "home %s, then %d cars" % [home, traffic.police_target])
	p.level_now = Callable()
	var u: Unit = _patrol(600.0)
	p._perceive()
	p._hud_frame()
	_case("map patrol", hud.patrols == PackedVector3Array([Vector3(600.0, 6.5, PI * 0.5)]) and hud.chasers.is_empty(),
			"shields %s, dots %s" % [hud.patrols, hud.chasers])
	_case("limit near a patrol", hud.limit == [50, false], "%s, standing" % [hud.limit])
	car.vel = Vector3(p._limit + Police.SPEED_OVER - 0.2, 0.0, 0.0)
	p._hud_frame()
	var under: bool = hud.limit == [50, false]
	car.vel.x += 0.4
	p._hud_frame()
	_case("limit red where a patrol acts", under and hud.limit == [50, true], "%s at %d km/h" % [hud.limit, roundi(car.vel.x * 3.6)])
	# The hold carries the sign over a junction, and a tow takes the old street's number at once.
	u.driver.pos.x = 900.0
	p.clock += Police.SIGN_HOLD - 0.1
	p._hud_frame()
	var held: bool = hud.limit[0] == 50
	p.clock += 0.2
	p._hud_frame()
	var gone: bool = hud.limit[0] == 0
	u.driver.pos.x = 600.0
	p._hud_frame()
	var back: bool = hud.limit[0] == 50
	p.teleported()
	p._hud_frame()
	_case("limit held and dropped", held and gone and back and hud.limit[0] == 0,
			"held %s, gone %s, back %s, after a tow %s" % [held, gone, back, hud.limit])
	p._perceive()
	missions.state = 3
	p._hud_frame()
	var rescue: bool = hud.limit[0] == 0 and hud.patrols.size() == 1
	missions.state = 0
	p.flying = true
	p._hud_frame()
	_case("map on a rescue and in the air", rescue and hud.limit[0] == 0 and hud.patrols.is_empty(), "no sign on a rescue %s, none of it flying" % rescue)
	p.flying = false
	for role: String in ["club", "crash", "escort", "ambulance", "pursuit", "trap"]:
		u.set_role(role)
		p._hud_frame()
		_case("map no shield for " + role, hud.patrols.is_empty() and hud.blocks.is_empty(), "%s" % [hud.patrols])
	# A radar 100 m ahead, its car (the unit above, a trap now) there.
	var t := {"id": 9, "road": "Testowa", "car": Vector2(603.0, 9.0), "officer": Vector2(600.0, 9.0), "dir": Vector2(1.0, 0.0),
			"limit": 13.9, "edge": 0, "s": 603.0, "radio": ["", ""], "rearm": 0.0, "unit": u, "slot": -1, "known": false, "waving": false}
	p.traps = [t]
	p._hud_frame()
	var unknown: bool = hud.radars.is_empty() and hud.limit[0] == 0
	t["known"] = true
	car.vel = Vector3(p._limit + Police.TRAP_OVER + 0.2, 0.0, 0.0)
	p._hud_frame()
	_case("map armed radar", unknown and hud.radars == PackedVector4Array([Vector4(600.0, 9.0, 1.0, 0.0)]) and hud.limit == [50, true],
			"unknown %s, then %s, sign %s" % [unknown, hud.radars, hud.limit])
	t["rearm"] = p.clock + 5.0
	p._hud_frame()
	var rearming: bool = hud.radars.is_empty()
	t["rearm"] = 0.0
	p.clock += Police.SIGN_HOLD
	car.rotation.y = PI * 0.5
	p._hud_frame()
	_case("map radar rearming or behind", rearming and hud.radars.size() == 1 and hud.limit[0] == 0,
			"rearming %s; driving away from it the sign is %s" % [rearming, hud.limit])
	# The V, then one of its cars gone; the chaser stays a dot.
	_fresh(true, _block_road(3, 3.25))
	_block_approach(0)
	p._start_chase(3, _patrol(470.0), "check")
	p._hud_frame()
	var mid := Vector2.INF
	if traffic.cars.size() == 3:
		mid = (Vector2(traffic.cars[1].pos.x, traffic.cars[1].pos.z) + Vector2(traffic.cars[2].pos.x, traffic.cars[2].pos.z)) * 0.5
	var v: PackedVector4Array = hud.blocks
	_case("map roadblock", v.size() == 1 and Vector2(v[0].x, v[0].y).distance_to(mid) < 0.01 and v[0].w == 1.0
			and hud.chasers.size() == 1 and hud.limit[0] == 0, "marks %s for the V at %s, dots %s" % [v, mid, hud.chasers])
	if traffic.cars.size() == 3:
		traffic.remove(traffic.cars[2])
	p._hud_frame()
	_case("map roadblock, one car left", hud.blocks.size() == 1 and hud.blocks[0].w == 0.0, "%s" % [hud.blocks])


## Koguty 2 and 3 promise a car across the road: when the first place has no room the promise is
## kept at a later try, and the megaphone speaks once the barrier stands, never before.
func _owed_barrier() -> void:
	for lvl: int in [2, 3]:
		var said := "line police_chase/%s" % ("roadblock" if lvl == 3 else "backup")
		_fresh(true, _block_road(3, 3.25))
		_block_approach(0)
		var logs: Array[String] = []
		p.log_sink = logs
		p._start_chase(lvl - 1, _patrol(470.0), "check")
		for u: Unit in p._engaged.duplicate():
			if u.role() == "blocker":
				traffic.remove(u.driver)
		var parked: FakeDriver = traffic.add_police(0, 1, 753.0)
		parked.kind = 0
		traffic.park(parked, 0, 753.0, parked.pos, 0.0)
		p._raise("check")
		p.chase_t = 3.0
		var stands := func() -> bool: return p._engaged.any(func(u: Unit) -> bool: return u.role() in ["blocker", "roadblock"])
		var heard := func() -> int: return logs.filter(func(l: String) -> bool: return said in l).size()
		_case("owed barrier waits L%d" % lvl, p.level == lvl and not stands.call() and heard.call() == 0,
				"no room yet: no barrier and no word of one")
		traffic.remove(parked)
		p._edge = 0
		p._s = 500.0
		p._barrier_wait = 0.0
		p._chase_frame(DT)
		_case("owed barrier comes L%d" % lvl, stands.call() and heard.call() == 1,
				"the barrier stands at the next try and is announced (%d)" % heard.call())
		var cars: int = traffic.cars.size()
		p._barrier_wait = 0.0
		p._chase_frame(DT)
		_case("owed barrier once L%d" % lvl, traffic.cars.size() == cars and heard.call() == 1, "one level, one barrier")
		p._end("escaped")
		_case("chase facts L%d" % lvl, p.last_chase["level"] == lvl and p.last_chase["why"] == "check" and p.last_chase["secs"] == 3,
				"the play stats get the chase's level, length and cause (%s)" % p.last_chase)
		p._end("pullover")
		_case("stop facts L%d" % lvl, p.last_chase["level"] == 0, "a stop with no chase is not counted as one")


## Scene and service cars cannot be recruited directly or as a fallback. A vanished pursuer
## also cannot turn the stopped chase into a paid escape.
func _chase_eligibility() -> void:
	_fresh(true)
	var logs: Array[String] = []
	p.log_sink = logs
	var d: FakeDriver = p.scene_car(0, 0, 505.0, car.global_position + Vector3(5.0, 0.0, 0.0), 0.0, 0)
	var scene: Unit = p._unit_of[d]
	traffic.last_bump_own = Police.RAM + 1.0
	traffic.bumped_police.emit(d, Police.RAM + 1.0)
	await _steps(Police.SEARCH + Police.UNSEEN + 1.0)
	_case("CH-03 crash ram without patrol", p.phase == Police.Phase.CALM and p.chases_started == 0
			and wallet.respect == 0 and wallet.escapes_total == 0
			and logs.any(func(line: String) -> bool: return "no chase: no eligible unit (ram)" in line),
			"a crash-scene ram logs the missing pursuer without starting or rewarding a chase")
	for role: String in ["guard", "club", "pursuit", "crash"]:
		scene.set_role(role)
		p._start_chase(1, scene, "check")
		_case("CH-12 direct %s" % role, p.phase == Police.Phase.CALM and scene.role() == role,
				"a direct start cannot turn this car into a pursuer")
	var patrol: Unit = _patrol(300.0)
	traffic.last_bump_own = Police.RAM + 1.0
	traffic.bumped_police.emit(d, Police.RAM + 1.0)
	await _steps(Police.SEARCH + Police.UNSEEN + 1.0)
	_case("R09 distant fallback", p.phase == Police.Phase.CALM and p.chases_started == 0
			and wallet.respect == 0 and wallet.escapes_total == 0 and logs.any(
			func(line: String) -> bool: return "no eligible unit within %.0f m (ram)" % Police.ESCAPE_DIST in line),
			"a patrol 200 m away cannot give the crash ram a free escape")
	patrol.driver.pos.x = 470.0
	p._start_chase(1, scene, "check")
	_case("CH-12 eligible fallback", p.phase == Police.Phase.CHASE and p._chaser() == patrol and scene.role() == "crash",
			"the patrol is engaged while the scene car stays put")
	traffic.remove(patrol.driver)
	await _steps(Police.SEARCH + Police.UNSEEN + 1.0)
	_case("CH-03 lost pursuer", p.phase == Police.Phase.CALM and wallet.respect == 0 and wallet.escapes_total == 0,
			"losing the last pursuer ends the chase without escape credit")


## The police after someone else (road_life.gd's pursuit): one unit of the shared pool, only with
## PURSUIT_SPARE left, that sees no offence, takes no part in a chase of the player and is hit for free.
func _pursuit_unit() -> void:
	_fresh(true)
	var d: FakeDriver = p.pursuit_car(0, 0, 505.0)
	var u: Unit = p._unit_of.get(d)
	_case("pursuit takes one unit", u != null and u.role() == "pursuit" and d.lights and p._free.size() == Police.POOL - 1,
			"%d units left" % p._free.size())
	if u == null:
		return
	d.pos = car.global_position + Vector3(-12.0, 0.0, 0.0)
	d.yaw = -PI * 0.5
	car.vel = Vector3(p._limit + Police.SPEED_OVER + 8.0, 0.0, 0.0)
	traffic.bumped_police.emit(d, Police.RAM + 1.0)
	await _steps(3.0)
	_case("pursuit ignores the player", p.phase == Police.Phase.CALM and p.strikes == 0 and u.role() == "pursuit" and d.lights,
			"a ram and speeding beside it: phase %d, strikes %d" % [p.phase, p.strikes])
	var patrol: Unit = _patrol(470.0)
	p._start_chase(1, patrol, "check")
	await _steps(Police.LEVEL_HOLD + 2.0)
	_case("pursuit never joins a chase", p.phase == Police.Phase.CHASE and not u in p._engaged and u.role() == "pursuit",
			"beside a chase of the player")
	p.pursuit_leave(d)
	_case("pursuit gives the unit back", d == null or not d.active or u.role() == "patrol", "gone, or a patrol in view")
	_fresh(true)
	for i in Police.POOL - Police.PURSUIT_SPARE:
		p.scene_car(0, 0, 600.0 + i * 10.0, Vector3(600.0 + i * 10.0, 0.0, 12.0), 0.0, 0)
	_case("pursuit leaves units for a chase", p.pursuit_car(0, 0, 505.0) == null and p._free.size() == Police.PURSUIT_SPARE,
			"%d units free" % p._free.size())


## Both kinds of chase report the distance that actually triggered the search.
func _search_distance_log() -> void:
	for raid: bool in [false, true]:
		_fresh(true)
		var logs: Array[String] = []
		p.log_sink = logs
		var u: Unit = _patrol(470.0)
		p._start_chase(1, u, "check")
		p.raid_chase = raid
		var need := Police.RAID_ESCAPE if raid else Police.ESCAPE_DIST
		u.dist = need + 1.0
		u.sees = false
		p._chase_frame(Police.UNSEEN_FAR)
		var expected := "%.0f m away)" % (need + 1.0)
		_case("CH-18 search distance", logs.any(func(line: String) -> bool: return expected in line), expected)


## Smarter police item 2: a chase of one unit, `at` m behind the car.
func _chased(at: float) -> Unit:
	_fresh(true)
	var u: Unit = _patrol(car.global_position.x - at)
	u.driver.yaw = -PI * 0.5
	car.vel = Vector3(12.0, 0.0, 0.0)
	p._start_chase(1, u, "check")
	p._perceive()
	return u


## ... and that chase lost: out of sight until the search is on.
func _searched(at: float) -> Unit:
	var u := _chased(at)
	u.sees = false
	p._chase_frame(Police.UNSEEN)
	return u


## The being-caught bar tells the truth about the stop: none at speed or with the chaser far, empty
## while the car rolls slowly by one (a bump that leaves it faster than that shows none), the share of PULL_HOLD once it stands, gone as it drives off.
func _caught_bar() -> void:
	var bars := {}
	var u := _chased(12.0)
	var bar := func(key: String, v: float, dt: float) -> void:
		car.vel = Vector3(v, 0.0, 0.0)
		p._chase_frame(dt)
		p._hud_frame()
		bars[key] = [int(hud.pill[3]), snappedf(hud.pill[2], 0.01)]
	bar.call("fast", 12.0, DT)
	bar.call("bumped", Police.CATCH_SPEED + 0.5, DT)
	bar.call("slow", Police.CATCH_SPEED - 1.0, DT)
	bar.call("picks up", Police.CATCH_OFF - 0.5, Police.CATCH_KEEP + DT)
	bar.call("half", 0.0, Police.PULL_HOLD * 0.5)
	bar.call("rolls on", Police.CATCH_SPEED - 1.0, DT)
	bar.call("stands again", 0.0, Police.PULL_HOLD * 0.8)
	bar.call("off", 12.0, Police.CATCH_KEEP + DT)
	var held: bool = p.phase == Police.Phase.CHASE
	u.driver.pos = car.global_position - Vector3(60.0, 0.0, 0.0)
	p._perceive()
	bar.call("far", 0.0, 1.0)
	_case("the being-caught bar", held and bars["fast"][0] == 1 and bars["bumped"][0] == 1 and bars["slow"] == [3, 0.0] and bars["picks up"] == [3, 0.0] and bars["half"] == [3, 0.5]
			and bars["rolls on"] == [3, 0.0] and bars["stands again"] == [3, 0.8] and bars["off"][0] == 1 and bars["far"][0] == 1,
			"[mode, share]: %s" % [bars])


## No escape while they still see the car, however far behind they are.
func _no_escape_in_sight() -> void:
	var u := _chased(130.0)
	for k in 40:
		p._chase_frame(0.5)
	p._perceive()
	_case("sight in the chase", p.phase == Police.Phase.CHASE and p.sight_reach() == Police.SIGHT_REACH, "%.0f m after %.0f s" % [p.sight_reach(), p.chase_t])
	p.chase_t = Police.TIRE_AT
	p._perceive()
	_case("tired chasers lose the car sooner", not u.sees and p.sight_reach() == Police.SIGHT_TIRED, "130 m away after %.0f s" % p.chase_t)
	p.chase_t = 20.0
	p._perceive()
	_case("no escape in sight", u.sees and p.phase == Police.Phase.CHASE, "130 m away in plain sight for 20 s: %s" % Police.PHASES[p.phase])


## Out of sight the police know which way the car went for KNOW s, then only where that was: the goal
## stays there while the car drives off, in the chase and in the search.
func _last_seen_only() -> void:
	var u := _chased(60.0)
	map.wall_x = 480.0
	p._perceive()
	car.global_position.x += 20.0
	p._chase_frame(Police.KNOW * 0.5)
	_case("they saw it turn", not u.sees and p.chase_route.live and p._last_seen.x == car.global_position.x, "last seen %s" % p._last_seen)
	p._chase_frame(Police.KNOW)
	var there: Vector3 = p._last_seen
	car.global_position.x = 1700.0
	u.sees = false
	p._chase_frame(Police.UNSEEN)
	p._perceive()
	u.tick()
	p.chase_route.ask(u)
	p._replan_one()
	_case("the last seen place stays", p.phase == Police.Phase.SEARCH and p._last_seen == there and not p.chase_route.live
			and p.search_area.place == Vector2(there.x, there.z) and p.chase_route.goal == 0,  # (the junction nearest that place; the car is by the other)
			"%s, last seen %s (was %s), the car at %s, live %s, goal %d" % [Police.PHASES[p.phase], p._last_seen, there, car.global_position, p.chase_route.live, p.chase_route.goal])
	var circle: Vector3 = p.search_circle()
	p._hud_frame()
	_case("the search circle", Vector2(circle.x, circle.y) == Vector2(there.x, there.z) and circle.z >= 40.0 and hud.search == circle,
			"%s, on the map %s" % [circle, hud.search])
	p._resume_chase()
	p._hud_frame()
	_case("no circle once they see it", hud.search == Vector3.INF, "%s" % hud.search)
	map.wall_x = INF


## In the search the clock stands still while a unit ahead of the car sees it; a glimpse from afar is
## no chase, GLIMPSE s of it are; behind its back it sees nothing; a patrol that comes on the car joins.
func _glimpses() -> void:
	var u := _searched(120.0)
	_case("lost", p.phase == Police.Phase.SEARCH, Police.PHASES[p.phase])
	p._perceive()
	p._chase_frame(Police.GLIMPSE * 0.8)
	var held: bool = p.phase == Police.Phase.SEARCH and p._search_t == 0.0
	p._chase_frame(Police.GLIMPSE * 0.4)
	_case("a far sighting", held and p.phase == Police.Phase.CHASE, "the clock held %s, then %s" % [held, Police.PHASES[p.phase]])
	u = _searched(40.0)
	u.driver.yaw = PI * 0.5
	p._perceive()
	p._chase_frame(1.0)
	_case("behind its back", p.phase == Police.Phase.SEARCH and p._search_t == 1.0, "%s, clock %.1f" % [Police.PHASES[p.phase], p._search_t])
	var other: Unit = _patrol(530.0)
	p._perceive()
	p._chase_frame(DT)
	_case("a patrol joins", p.phase == Police.Phase.CHASE and other in p._engaged and p.level == 1,
			"%s, joined %s, L%d" % [Police.PHASES[p.phase], other in p._engaged, p.level])


## A searching unit drives on as in the chase until it is there, then looks round at its own pace; one
## junction at a time, not a new one every second.
func _look_round() -> void:
	var u := _searched(120.0)
	u.sees = false
	p.search_age = 1.0
	u.tree.blackboard.set_value("phase", "search")
	u.tick()
	var rush: bool = not u.looking() and is_equal_approx(u.driver.v_cap, p.chase_top()) and p.chase_route.session.racer_of(u.driver) != null
	u.driver.pos = p._last_seen
	u.tick()
	p._replan_one()
	var first: int = u.spot
	p.chase_route.ask(u)
	p._replan_one()
	_case("looks round", rush and u.looking() and u.driver.v_cap == Unit.SEARCH_SPEED and first >= 0 and u.spot == first,
			"rushed %s, looks %s at %.1f m/s, junction %d then %d" % [rush, u.looking(), u.driver.v_cap, first, u.spot])
	u.spot_t = Unit.SPOT_LONGEST
	u.tick()
	p._replan_one()
	_case("the next junction", u.spot >= 0 and u.spot_t == 0.0, "junction %d after %.0f s on the way to %d" % [u.spot, Unit.SPOT_LONGEST, first])


## The junctions of a search on a grid of streets 80 m apart: in the circle, ahead first, two units
## never the same, one-way streets kept to.
func _search_spots() -> void:
	var nodes: Array = []
	var scc: Array = []
	var edges: Array = []
	for j in 7:
		for i in 7:
			nodes.append_array([i * 80.0, j * 80.0])
			scc.append(1)
	var street := func(a: int, b: int) -> void:
		edges.append({"a": a, "b": b, "p": [nodes[a * 2], nodes[a * 2 + 1], nodes[b * 2], nodes[b * 2 + 1]], "k": "primary",
				"n": 1, "lw": 3.25, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 79.0, "name": "Testowa"})
	for j in 7:
		for i in 6:
			street.call(j * 7 + i, j * 7 + i + 1)  # east only
	for i in 7:
		for j in 6:
			street.call(j * 7 + i, j * 7 + i + 7)
			street.call(j * 7 + i + 7, j * 7 + i)
	_fresh(true, {"nodes": nodes, "scc": scc, "ctrl": [], "poles": [], "portals": [], "edges": edges})
	var g: LaneGraph = p.graph
	var area := Police.SearchArea.new()
	var at := Vector2(200.0, 240.0)
	area.start(g, 3 * 6 + 2, 40.0, at, Vector2(12.0, 0.0))
	var a := area.spot_for("a", at, 8.0)
	var b := area.spot_for("b", at, 8.0)
	var near_ok := g.node_pos[a].distance_to(at) <= area.radius(8.0) and g.node_pos[b].distance_to(at) <= area.radius(8.0)
	_case("search spots", a != b and near_ok and g.node_pos[a].x > at.x and g.node_pos[b].x > at.x, "%s and %s" % [g.node_pos[a], g.node_pos[b]])
	var west := 0
	for n: int in area.spots:
		west += int(g.node_pos[n].x < at.x)
	_case("search one-way", west == 0 and area.spots.size() > 5, "%d junctions, %d against the one-way streets" % [area.spots.size(), west])
	var seen_all := {a: true}
	for k in 6:
		area.looked("a")
		a = area.spot_for("a", at, 20.0)
		seen_all[a] = true
	_case("search moves on", seen_all.size() == 7, "%d junctions in 7 looks" % seen_all.size())
	area.start(g, 3 * 6 + 2, 40.0, at, Vector2.ZERO)
	_case("search from a standstill", area.spot_for("a", at, 0.0) >= 0, "a car lost at a standstill still has a junction to look at")


## P7 injects a ram in the cooldown with zero ambient police available.
func _scripted_ram() -> void:
	_fresh()
	p.grace_over = true
	p.cooldown = 60.0
	var logs: Array[String] = []
	p.log_sink = logs
	p._offences.assign([[4000, "speed"], [7600, "speed"], [7700, "ram-patrol"]])
	for frame: int in [4000, 7600]:
		p._frame = frame
		p._test_frame()
	_case("R12 scripted cooldown warnings", p.phase == Police.Phase.CALM and logs.filter(
			func(line: String) -> bool: return "warn speed (cooldown)" in line).size() == 2,
			"the two speed offences only warn during cooldown")
	p._frame = 7700
	p._test_frame()
	_case("R12 scripted ram with patrol", p.phase == Police.Phase.CHASE and p.level == 1 and p._chaser() != null,
			"the P7 offence supplies an eligible pursuer during cooldown")


## Play the short chase cases together so they can share the synthetic world and its stand-ins.
func _chase_regressions() -> void:
	await _held_light_bump()
	await _moving_patrol_hits()
	await _moving_patrol_hits(true)
	_patrol_hold()
	_roadblock()
	_police_map()
	_owed_barrier()
	await _occluded_pull_over()
	_interrupted_pull_over()
	_drag_pull_over()
	_raid_found_standing()
	_stadium_raid_pull_over()
	await _stadium_scene_pool()
	_occluded_lizak()
	_lizak_after_relocation()
	_raid_during_lizak()
	_raid_during_search()
	_raid_during_chase()
	await _chase_eligibility()
	await _pursuit_unit()
	_scripted_ram()
	_search_distance_log()
	_autopilot_objective()
	_caught_bar()
	_no_escape_in_sight()
	_last_seen_only()
	_glimpses()
	_look_round()
	_search_spots()
	_world.free()


## Three real physics contacts with a patrol car should count as one light hit.
func _held_light_bump() -> void:
	_fresh()
	p.grace_over = true
	var unit = _patrol(520.0)
	var probe := Car.new()
	probe.collide = probe.CollideRules.MID
	_world.add_child(probe)
	probe.set_physics_process(false)
	var patrol_body := AnimatableBody3D.new()
	patrol_body.sync_to_physics = false
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 1.5, 4.0)
	shape.shape = box
	patrol_body.add_child(shape)
	_world.add_child(patrol_body)
	patrol_body.position = Vector3(0.0, 0.75, -4.02)
	var pressure: Array[float] = []
	probe.bump_pressure.connect(func(body: Object, speed: float) -> void:
		if body == patrol_body:
			pressure.append(speed))
	probe.bumped.connect(func(body: Object, speed: float) -> void:
		if body == patrol_body:
			traffic.last_bump_own = probe.last_hit_own
			traffic.bumped_police.emit(unit.driver, speed))
	await physics_frame
	await physics_frame
	for tick in 3:
		probe.vel = Vector3(0.0, 0.0, -3.0)
		probe._step(DT)
		await physics_frame
	_case("C07 held patrol bump", pressure.size() == 3 and p.strikes == 1 and p.phase == Police.Phase.CALM,
			"%d qualifying contact ticks, %d strikes, phase %s" % [pressure.size(), p.strikes, Police.PHASES[p.phase]])
	probe.position = Vector3(0.0, 0.0, 8.0)
	probe.vel = Vector3.ZERO
	for tick in ceili(probe.CollideRules.BUMP_EPISODE_GAP / DT) + 1:
		probe._step(DT)
		await physics_frame
	probe.position = Vector3.ZERO
	probe.vel = Vector3(0.0, 0.0, -3.0)
	probe._step(DT)
	_case("C07 patrol recontact", pressure.size() == 4 and p.phase == Police.Phase.CHASE,
			"a new touch after the gap can give the second strike")

## Sample the real chase route with a quicker U-turn and an open route round the block.
func _chase_target_reversal() -> void:
	const Graph := preload("res://scripts/lane_graph.gd")
	const Roads := preload("res://scripts/traffic.gd")
	const Planner := preload("res://scripts/race_planner.gd")
	const Chase := preload("res://scripts/police/chase_route.gd")
	const Session := preload("res://scripts/race_session.gd")
	var points := PackedVector2Array([Vector2(-35, 0), Vector2.ZERO, Vector2(55, 0), Vector2(55, 90), Vector2(-35, 90)])
	var data := {"nodes": [], "scc": [1, 1, 1, 1, 1], "ctrl": [], "poles": [], "portals": [], "edges": []}
	for p in points:
		data["nodes"].append_array([p.x, p.y])
	for route: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 2), Vector2i(2, 3), Vector2i(3, 4), Vector2i(4, 0)]:
		var a := points[route.x]
		var b := points[route.y]
		data["edges"].append({"a": route.x, "b": route.y, "p": [a.x, a.y, b.x, b.y],
			"k": "residential", "n": 1, "lw": 3.5, "o": 1.75, "v": 13.9, "s0": 1.0, "s1": a.distance_to(b) - 1.0})
	var map := Node3D.new()
	var g := Graph.new(data, map)
	var roads := Roads.new()
	roads.graph = g
	var planner := Planner.new(g)
	var chaser := Chase.new()
	chaser.setup(g, roads, planner)
	var r := Session.Racer.new()
	r.d = Roads.Driver.new()
	r.d.plan = planner.plan(0, {}, 15.0, {}, 0.0, PackedInt32Array(), Vector2.INF, 0.0, null, false, true)
	chaser.session.racers.append(r)
	roads.player_on_road = true
	roads.player_vel = Vector3.LEFT * 8.0
	chaser.frame()
	_case("idle chase samples no heading", chaser._target_forward == Vector2.ZERO, "idle chase sampled the player")
	chaser.goal = 0
	roads.player_vel = Vector3.RIGHT * 8.0
	chaser.frame()
	roads.player_vel = Vector3.LEFT * 8.0
	g.clock += 0.21
	chaser.frame()
	var plan: Planner.Plan = r.d.plan
	plan.step(0, 5000)
	_case("one chase sample keeps the forward route", plan.choose(0, 12.0, 8.0) == 2, "one sample allowed an early U-turn")
	g.clock += 0.21
	chaser.frame()
	plan.step(0, 5000)
	_case("two chase samples allow the U-turn", plan.choose(0, 12.0, 8.0) == 1, "two agreed samples did not open the reversal")
	roads.free()
	map.free()


## Actual slide contacts forwarded by the traffic owner's production wiring.
func _moving_patrol_hits(trial := false) -> void:
	_fresh()
	p.grace_over = true
	var unit: Unit = _patrol(520.0)
	var probe := Car.new()
	var label := "Mid2" if trial else "legacy"
	if trial:
		probe.collide = Car.CollideRules.MID2
	_world.add_child(probe)
	probe.set_physics_process(false)
	var body := Traffic.PooledBody.new()
	body.sync_to_physics = false
	var shape := CollisionShape3D.new()
	body.box.size = Vector3(2.0, 1.5, 4.0)
	shape.shape = body.box
	body.add_child(shape)
	_world.add_child(body)
	var live := Traffic.new()
	live.collide = probe.collide
	_world.add_child(live)
	live.set_process(false)
	live.set_physics_process(false)
	var d := Traffic.Driver.new()
	d.kind = Traffic.Kind.POLICE
	d.in_conn = true
	d.v = 19.0
	live._ready_done = true
	live._bodies.append(body)
	live._body_driver.append(d)
	body.contact_velocity = Vector3.FORWARD * d.v
	live.bind_player_contacts(probe)
	var bumps: Array[Vector2] = []
	live.bumped_police.connect(func(_driver: Traffic.Driver, closing: float) -> void:
		bumps.append(Vector2(closing, live.last_bump_own))
		traffic.last_bump_own = live.last_bump_own
		traffic.bumped_police.emit(unit.driver, closing))
	body.position = Vector3(0.0, 0.75, -4.02)
	await physics_frame
	await physics_frame
	live.player_vel = Vector3.FORWARD * 20.0
	probe.vel = Vector3(0.0, 0.0, -20.0)
	probe._step(DT)
	var touched := probe.get_slide_collision_count() > 0
	var reaction := d.v > 19.0 and d.daze == Traffic.DAZE_POLICE
	if trial:
		reaction = d.v > 19.0 and d.v < 19.5 and d.hit_flash == 0.0 and probe.vel.length() > 19.5
	_case("C01 moving patrol nudge (%s)" % label, touched and bumps.is_empty() and p.strikes == 0
			and p.phase == Police.Phase.CALM and reaction,
			"touch at about 1 m/s closing, %d bumps, %d strikes, player %.2f m/s, patrol %.2f m/s and %.2f s daze"
			% [bumps.size(), p.strikes, probe.vel.length(), d.v, maxf(d.daze, d.hit_flash)])

	probe.relocate(Transform3D.IDENTITY)
	d.v = 12.0
	body.contact_velocity = Vector3.FORWARD * d.v
	body.position = Vector3(0.0, 0.75, 4.08)
	await physics_frame
	body.position.z -= d.v * DT
	await physics_frame
	probe._step(DT)
	_case("C01 patrol rear-ends stopped player (%s)" % label,
			bumps.size() == 1 and bumps[0].is_equal_approx(Vector2(12.0, 0.0))
			and p.strikes == 0 and p.phase == Police.Phase.CALM,
			"closing/own %s, %d strikes" % [bumps, p.strikes])

	probe.relocate(Transform3D.IDENTITY)
	live._clear_hit(d)
	d.v = 0.0
	body.contact_velocity = Vector3.ZERO
	live.player_vel = Vector3.BACK * 20.0
	body.position = Vector3(0.0, 0.75, -4.02)
	await physics_frame
	probe.vel = Vector3.FORWARD * 10.0
	probe._step(DT)
	_case("C01 ram is independent of the traffic shove sample (%s)" % label,
			(d.v > 0.0 if trial else d.v == 0.0) and p.phase == Police.Phase.CHASE,
			"shove %.2f m/s with the render sample pointing the other way; player approach starts a chase" % d.v)


## A failed test ghost stays stopped for this chase, then the next objective can use a new one.
func _autopilot_objective() -> void:
	_fresh()
	p.auto = "hold"
	p.phase = Police.Phase.CHASE
	_case("autopilot ghost starts", p.control_car(car, DT) and p._ghost != null, "a hold objective gets a ghost")
	if p._ghost == null:
		return
	var stalled = p._ghost
	stalled.edge_failed = true
	_case("autopilot ghost fails", not p.control_car(car, DT) and p._ghost == null and car.collision_mask != 0,
			"the blocked test ghost is dropped and the car's collisions restored")
	p.phase = Police.Phase.SEARCH
	p.phase = Police.Phase.CHASE
	_case("autopilot same objective", not p.control_car(car, DT), "reacquiring does not restart the failed objective")
	p.phase = Police.Phase.CALM
	p.phase = Police.Phase.CHASE
	_case("autopilot new objective", p.control_car(car, DT) and p._ghost != null and p._ghost != stalled,
			"a later chase gets a new ghost")


## Cross an actual red stop line during a rescue, then let a nearby patrol see the player.
func _rescue_red_light() -> void:
	_fresh()
	_patrol(520.0)
	p.clock = 200.0
	car.vel = Vector3(5.0, 0.0, 0.0)
	p._perceive()
	var graph: LaneGraph = traffic.graph
	graph.ctrl_groups.append(1)
	graph.ctrl_offset.append(0.0)
	graph.clock = LaneGraph.PED_GREEN + LaneGraph.AMBER_TIME + 1.0
	graph.e_stops[p._edge] = PackedFloat32Array([p._s + 4.0, 0.0, 0.0])
	missions.state = 4
	car.global_position.x += 5.0
	p._perceive()
	missions.state = 5
	p._perceive()
	_case("B-17 red light during rescue", p.strikes == 0,
			"the first patrol tick after the escort gave %d strike(s) for its red light" % p.strikes)
	car.global_position.x -= 5.0
	p._perceive()
	car.global_position.x += 5.0
	p._perceive()
	_case("B-17 red light after rescue", p.strikes == 1, "a new red-light offence gave %d strike(s)" % p.strikes)


func _part_two() -> void:
	var before := _cases
	_rescue_red_light()
	# On a rescue the police see nothing (PICKUP and DROPOFF).
	for st in [3, 4]:
		_fresh()
		missions.state = st
		var u = _patrol(560.0)
		p.clock = 200.0
		p._offence("speed", u)
		u.warn_wait = 0.0
		p._offence("red", u)
		_case("rescue state %d sees nothing" % st, p.strikes == 0 and p.phase == Police.Phase.CALM,
				"two offences: strikes %d, %s" % [p.strikes, Police.PHASES[p.phase]])
	# Accepting a rescue in a chase ends it: the toast, the cooldown.
	_fresh(true)
	p.now = false
	var cu = _patrol(470.0)
	p._start_chase(1, cu, "check")
	missions.state = 3
	missions.accepted.emit()
	var toasted: bool = hud.toasts.any(func(t: Array) -> bool: return String(t[0]).contains("RATUJESZ"))
	_case("rescue ends the chase", p.phase == Police.Phase.CALM and p.cooldown > 170.0 and toasted
			and p.chases_started == p.chases_ended, "%s, cooldown %.0f s, toast %s" % [Police.PHASES[p.phase], p.cooldown, toasted])
	# A raid's cordon car turns chaser (street_meet.gd, critique-night-quest 3.3): only a scene car, only in a chase.
	_fresh(true)
	p.now = false
	var sc = p.scene_car(0, 0, 470.0, Vector3(470.0, 0.0, 6.5), 0.0, 0)
	var lone: bool = p.scene_to_chaser(sc)
	var su = p._unit_of.get(sc)
	_case("scene car, no chase: stays a scene car", not lone and su != null and su.role() == "crash",
			"no chase: returned %s, role %s" % [lone, su.role() if su != null else "-"])
	var pu = _patrol(560.0)
	p._start_chase(1, pu, "check")
	var plain: bool = p.scene_to_chaser(pu.driver)
	var joined: bool = p.scene_to_chaser(sc)
	_case("scene car joins the chase", joined and not plain and su.role() == "chaser" and not sc.parked,
			"a patrol unit refused %s, the scene car joined %s, role %s, parked %s" % [not plain, joined, su.role(), sc.parked])
	# The escort on the first rescue: none in sight, so one placed 150 m ahead out of sight; +10 s.
	_fresh()
	missions.state = 3
	missions.accepted.emit()
	missions.state = 4
	traffic.screen = false
	await _steps(0.5)
	traffic.screen = true
	var es = p._escort
	_case("escort placed", es != null and es.role() == "escort" and absf(es.driver.s - 650.0) < 15.0 and missions.added == Police.ESCORT_BONUS,
			"unit %s at s %.0f (150 m ahead of 500), clock +%.0f s" % [es.number if es != null else -1, es.driver.s if es != null else -1.0, missions.added])
	if es != null:
		var d = es.driver
		var bb = es.tree.blackboard
		await _steps(0.5)
		_case("escort lights, route", d.lights and d.chase and not d.route.is_empty(), "lights %s, chase %s, on the route %s" % [d.lights, d.chase, not d.route.is_empty()])
		_case("escort waits", bool(bb.get_value("escort_wait", false)) and d.held, "the player %.0f m behind: wait %s" % [es.dist, bb.get_value("escort_wait", false)])
		_put(d, 520.0)
		await _steps(0.5)
		_case("escort leads", not bool(bb.get_value("escort_wait", true)) and absf(float(bb.get_value("escort_v", 0.0)) - Police.ESCORT_PACE) < 0.01,
				"20 m ahead: wait %s, pace %.1f m/s (%.1f)" % [bb.get_value("escort_wait", true), bb.get_value("escort_v", 0.0), Police.ESCORT_PACE])
		_put(d, 508.0)
		await _steps(0.5)
		var close: float = bb.get_value("escort_v", 0.0)
		_put(d, 540.0)
		await _steps(0.5)
		var far: float = bb.get_value("escort_v", 0.0)
		_case("escort pace", close > Police.ESCORT_PACE and far < Police.ESCORT_PACE, "8 m ahead %.1f m/s, 40 m ahead %.1f m/s" % [close, far])
		# Build 19's gate (police part two E1): a town car between the player and the escort. The
		# player can't close up through it, so the escort keeps its pace instead of slowing (it
		# slowed the car too, and all three crawled at 11 km/h).
		var town := FakeDriver.new()
		town.kind = 0
		town.pos = Vector3(520.0, 0.0, 6.5)
		traffic.cars.append(town)
		await _steps(0.5)
		var through: float = bb.get_value("escort_v", 0.0)
		traffic.cars.erase(town)
		town.pos = Vector3(520.0, 0.0, 30.0)
		traffic.cars.append(town)
		await _steps(0.5)
		var aside: float = bb.get_value("escort_v", 0.0)
		traffic.cars.erase(town)
		_case("escort, a car between", through >= Police.ESCORT_PACE and aside < Police.ESCORT_PACE,
				"40 m ahead: a town car between %.1f m/s, one off the line %.1f m/s (alone %.1f)" % [through, aside, far])
		_put(d, 490.0)
		await _steps(1.6)
		_case("escort overtaken", p._escort_state == "behind", "10 m behind the player for 1.6 s: %s" % p._escort_state)
		missions.state = 5
		missions._success = true
		await _steps(0.5)
		_case("escort leaves", p._escort == null and not d.lights and es.role() == "patrol", "at the hospital: lights %s, role %s" % [d.lights, es.role()])
	# A later rescue: the patrol within 200 m joins; none in the helicopter.
	_fresh()
	var near = _patrol(620.0)
	missions.state = 3
	missions.accepted.emit()
	missions.accepted.emit()
	missions.state = 4
	await _steps(0.5)
	_case("escort joins a patrol", p._escort == near, "the patrol 120 m away %s" % ("joined" if p._escort == near else "didn't join"))
	_case("escort sounds before loss", p.sfx.siren_at != Vector3.INF, "the escort's siren is playing")
	traffic.remove(near.driver)
	p._escort_tick()  # the car can go immediately before the escort tick, without an intervening HUD frame
	_case("lost escort clears its state and siren", p._escort == null and p._escort_state == "" and p.sfx.siren_at == Vector3.INF,
			"state %s, siren at %s" % [p._escort_state, p.sfx.siren_at])
	_fresh()
	p.flying = true
	missions.state = 3
	missions.accepted.emit()
	missions.state = 4
	traffic.screen = false
	await _steps(0.5)
	_case("no escort in the helicopter", p._escort == null, "flying: %s" % ("none" if p._escort == null else "one"))
	p.flying = false
	# A race seen by a patrol: koguty 1; escaping marks the race (+20 % on a win, rivals.gd).
	_fresh(true)
	p.clock = 200.0
	rivals.racing = true
	var ru = _patrol(530.0)
	await _steps(0.5)
	_case("race seen", p.phase == Police.Phase.CHASE and p.level == 1, "a patrol 30 m away: %s L%d" % [Police.PHASES[p.phase], p.level])
	await _steps(Police.UNSEEN_FAR + Police.SEARCH + 1.0, func() -> void:
		if ru.driver != null:
			ru.driver.pos = car.global_position - Vector3(LOST, 0.0, 0.0))
	_case("race +20 %", rivals.escape_bonus and is_equal_approx(Rivals.ESCAPE_BONUS, 1.2) and roundi(50 * Rivals.ESCAPE_BONUS) == 60,
			"escaped in the race: marked %s, a 50 zł stake pays %d" % [rivals.escape_bonus, roundi(50 * Rivals.ESCAPE_BONUS)])
	# The kebab's heat stands still while the pull-over card is open.
	_fresh(true)
	p.now = false
	p.grace_over = true
	var jobs := FakeJobs.new()
	_world.add_child(jobs)
	p.jobs = jobs
	var ku = _patrol(470.0)
	p._start_chase(1, ku, "check")
	car.vel = Vector3.ZERO
	ku.driver.pos = car.global_position - Vector3(17.0, 0.0, 0.0)
	var heat := {"card": false, "frozen": true}
	await _steps(12.0, func() -> void:
		if p.phase == Police.Phase.PULLOVER:
			heat["card"] = true
			heat["frozen"] = heat["frozen"] and jobs.heat_frozen)
	_case("kebab heat frozen", heat["card"] and heat["frozen"] and not jobs.heat_frozen,
			"the card open: frozen %s; after it: frozen %s" % [heat["frozen"], jobs.heat_frozen])
	var src := FileAccess.get_file_as_string("res://scripts/jobs.gd")
	_case("kebab heat in jobs.gd", src.contains("job == Job.KEBAB and not heat_frozen"), "the heat's decay skips while frozen")
	_fresh(true)
	jobs = FakeJobs.new()
	_world.add_child(jobs)
	p.jobs = jobs
	jobs.job = 0  # Tajny's Palm leg runs outside the delivery job.
	p._pull_over("", null)
	_case("heat frozen without a delivery", p.phase == Police.Phase.PULLOVER and jobs.heat_frozen,
			"a pull-over freezes heat even when the delivery job is idle")
	await _steps(12.0)
	_case("heat released without a delivery", p.phase != Police.Phase.PULLOVER and not jobs.heat_frozen,
			"releasing the car also releases the heat hold")
	# F's asks (2026-10-30): the zones' cap is off by default: no pill, no whistle, the guard
	# stays at the post; main.gd caps the car only with the switch on.
	_fresh()
	p.clock = 200.0
	var g0 = _guard_at(520.0, 14.0)
	p.zone = "oldtown"
	car.vel = Vector3(6.0, 0.0, 0.0)
	await _steps(1.0)
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_case("zone cap off by default", not Settings.new().zone_cap and not p.zone_cap and p.guards.pill().is_empty()
			and g0.role() == "post" and p.guards._whistled.is_empty() and g0.slot >= 0
			and main_src.contains("ped_zones.at_road(pos, map)")
			and main_src.contains("car.zone_cap = PedZones.CAP if zone != \"\" and zone_cap_on else INF"),
			"setting %s, pill %s, guard %s (shown %s), whistles %d" % [Settings.new().zone_cap, p.guards.pill(), g0.role(),
			g0.slot >= 0, p.guards._whistled.size()])
	# The guards: the whistle and a 3 s run; never a strike or a chase; their car at 25 km/h, 15 s.
	# (With the zone switch on.)
	_fresh()
	p.clock = 200.0
	var g = _guard_at(520.0, 14.0)
	traffic.screen = false
	# The car is placed at a random spot 150-300 m out and retried every 2 s when no road is
	# found there; wait for it (up to 30 s; with FRESH_SEED it comes out on the first try).
	var waited := 0.0
	for _i in 60:
		await _steps(0.5)
		waited += 0.5
		if p.guards._car_unit != null:
			break
	if verbose:
		print("  the guards' car out after %.1f s" % waited)
	traffic.screen = true
	var gcar = p.guards._car_unit
	p.zone = "oldtown"
	p.zone_cap = true
	car.vel = Vector3(6.0, 0.0, 0.0)
	await _steps(0.5)
	var ran: bool = g.role() == "run"
	var pill: Array = p.guards.pill()
	_case("zone pill and cap", pill.size() == 2 and String(pill[0]) == "STREFA PIESZA · 20 KM/H" and is_equal_approx(PedZones.CAP, 20.0 / 3.6),
			"pill %s, cap %.1f km/h" % [pill, PedZones.CAP * 3.6])
	var follow: bool = gcar != null and gcar.role() == "guard_follow"
	await _steps(1.0)
	var capped: bool = gcar != null and gcar.driver != null and gcar.driver.v_cap <= 25.0 / 3.6 + 0.01 and gcar.driver.lights
	await _steps(2.5)
	_case("guard runs 3 s", ran and g.role() == "post", "whistled: run %s, 3.5 s later %s" % [ran, g.role()])
	await _steps(12.0)
	_case("guard car follows 15 s", follow and capped and gcar.role() == "guard",
			"following %s, at most 25 km/h with the beacon %s, after 16 s %s" % [follow, capped, gcar.role() if gcar != null else "none"])
	_case("guards never chase", p.strikes == 0 and p.chases_started == 0 and p.phase == Police.Phase.CALM,
			"strikes %d, chases %d, %s" % [p.strikes, p.chases_started, Police.PHASES[p.phase]])
	if gcar != null:
		p.clock = 200.0
		traffic.last_bump_own = (Police.BUMP + Police.RAM) * 0.5
		for role: String in ["guard", "guard_follow"]:
			p.strikes = 0
			gcar.set_role(role)
			traffic.bumped_police.emit(gcar.driver, traffic.last_bump_own)
			_case("bumping " + role + " gives no strike", p.strikes == 0, "strikes %d" % p.strikes)
	# The clamp: parked 20 s by a guard on a footway, a 10 s countdown, 10 s on (the car held), or off
	# at once on Przepraszam.
	_fresh()
	p.clock = 200.0
	g = _guard_at(500.0, 26.0)
	p.zone = "oldtown"
	car.vel = Vector3.ZERO
	var ct := {"count": -1.0, "on": -1.0, "off": -1.0, "t0": p.clock, "held": false}
	await _steps(42.0, func() -> void:
		var c: String = p.guards.clamp
		var t: float = p.clock - ct["t0"]
		if c == "count" and ct["count"] < 0.0:
			ct["count"] = t
		if c == "on" and ct["on"] < 0.0:
			ct["on"] = t
			ct["held"] = p.guards.holds()
		if c == "" and ct["on"] > 0.0 and ct["off"] < 0.0:
			ct["off"] = t)
	# (The zone reaches the guards at the first 5 Hz tick: the countdown 20.2 s after the start.)
	_case("clamp timing", absf(ct["count"] - Guards.CLAMP_PARK) < 0.25 and absf(ct["on"] - ct["count"] - Guards.CLAMP_COUNT) < 0.1
			and absf(ct["off"] - ct["on"] - Guards.CLAMP_ON) < 0.1 and ct["held"],
			"countdown at %.2f s, on %.2f s later (held %s), off %.2f s later" % [ct["count"], ct["on"] - ct["count"], ct["held"], ct["off"] - ct["on"]])
	p.guards.test_clamp(false)
	await _steps(10.1)
	var on_again: bool = p.guards.clamp == "on"
	var reply: Node = p._balloon._replies.get_child(0)
	p.guards._clamp_frame(DT)
	_case("S3-44 clamp frame", reply == p._balloon._replies.get_child(0),
			"the Sorry button stays mounted across frames")
	p.guards._clamp_frame(1.0)
	_case("S3-44 clamp timer", reply == p._balloon._replies.get_child(0),
			"updating the seconds keeps a held Sorry button alive")
	p.guards.sorry()
	_case("clamp sorry", on_again and p.guards.clamp == "" and not p.guards.holds(), "Przepraszam: %s" % ("off at once" if p.guards.clamp == "" else p.guards.clamp))
	_case("clamp no police", p.strikes == 0 and p.chases_started == 0, "strikes %d, chases %d" % [p.strikes, p.chases_started])
	p.guards.test_clamp(false)
	missions.state = 3
	missions.accepted.emit()
	await _steps(Guards.CLAMP_COUNT + 0.1)
	_case("S3-45 rescue during countdown", p.guards.clamp == "" and not p.guards.holds(),
			"accepting a rescue drops an active clamp countdown")
	car.global_position.x += Guards.CLAMP_MOVE + 1.0
	await _steps(Guards.CLAMP_PARK + Guards.CLAMP_COUNT + 0.5)
	_case("S3-45 parked on rescue", p.guards.clamp == "" and p.guards.park_t == 0.0,
			"parking by a guard during a rescue cannot arm another clamp")
	# The first contact: armed after the first race, once per save.
	_fresh()
	rivals.did_race = true
	await _steps(0.2)
	var armed: bool = p._first_wait > 0.0
	p._first_done("check")
	p._first_done("check again")
	var saved: bool = wallet.saves == 1 and bool(wallet.keep.get(Police.FIRST_KEY, false))
	_fresh()
	wallet.keep[Police.FIRST_KEY] = true
	rivals.did_race = true
	await _steps(10.0)
	_case("first contact once", armed and saved and p._first.is_empty() and p._first_wait < 0.0,
			"armed after the race %s, saved once %s; with it in the save: armed %s, set up %s" % [armed, saved, p._first_wait >= 0.0, not p._first.is_empty()])
	_case("wallet part two", wallet.zl == 120 and wallet.forbidden == 0, "%d zł, %d forbidden writes" % [wallet.zl, wallet.forbidden])
	_world.free()
	_world = null
	print("P14 part two: %d cases" % (_cases - before))


## A short dead end exhausts the quick retries. A later open road still gets the first contact.
func _first_contact_retry() -> void:
	var road := {"nodes": [480.0, 0.0, 540.0, 0.0, 600.0, 0.0, 2000.0, 0.0],
			"scc": [1, 1, 1, 1], "ctrl": [], "poles": [], "portals": [], "edges": [
				{"a": 0, "b": 1, "p": [480.0, 0.0, 540.0, 0.0], "k": "primary", "n": 2, "lw": 3.25,
					"o": 1.6, "v": 13.9, "s0": 1.0, "s1": 59.0, "name": "Krótka"},
				{"a": 2, "b": 3, "p": [600.0, 0.0, 2000.0, 0.0], "k": "primary", "n": 2, "lw": 3.25,
					"o": 1.6, "v": 13.9, "s0": 1.0, "s1": 1399.0, "name": "Długa"}]}
	_fresh(false, road)
	traffic.screen = false
	p._edge = 0
	p._s = 20.0
	p._first_wait = 0.0
	for i in Police.FIRST_TRIES + 1:
		p._first_frame(2.1)
	var waiting: bool = p._first.is_empty() and p.first_armed() and is_equal_approx(p._first_wait, Police.FIRST_RETRY)
	car.position.x = 800.0
	p._edge = 1
	p._s = 200.0
	p._first_frame(Police.FIRST_RETRY + 0.1)
	_case("first contact retries", waiting and not p._first.is_empty() and p._first_tries == 0,
			"a dead end spent the first contact's placement retries")


## Use the existing gamepad command when Dialogue Manager offers two actual replies.
func _second_reply() -> void:
	_fresh(true)
	p.phase = Police.Phase.PULLOVER
	var lines: Array[String] = []
	p.log_sink = lines
	p._start_talk("trap")
	var game: Node = load("res://scripts/main.gd").new()
	game.police = p
	var second := [""]
	await _steps(12.0, func() -> void:
		if second[0].is_empty() and p._line != null:
			var allowed: Array = p._line.responses.filter(func(r) -> bool: return r.is_allowed)
			if allowed.size() == 2:
				second[0] = "reply: " + str(allowed[1].text)
				game._pad_command("secondary"))
	_case("B-13", not second[0].is_empty() and lines.any(func(line: String) -> bool: return line.contains(str(second[0]) + " (frame")),
			"gamepad X cannot select the second police reply")
	game.free()


func _primary_reply() -> void:
	_fresh(true)
	var press := InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_A
	press.pressed = true
	var input_world := _world as InputWorld
	root.push_input(press)
	_case("S3-43 ordinary primary", input_world.primary_fallbacks == 1,
			"free driving still passes A through to the regular action")
	p.phase = Police.Phase.PULLOVER
	var lines: Array[String] = []
	p.log_sink = lines
	p._start_talk("trap")
	var expected := ""
	for i in roundi(12.0 / DT):
		p._step(DT)
		if p._line == null:
			continue
		var allowed: Array = p._line.responses.filter(func(r) -> bool: return r.is_allowed)
		if allowed.size() >= 2:
			expected = "reply: " + str(allowed[0].text) + " (frame"
			root.push_input(press)
			break
	_case("S3-43 police primary", not expected.is_empty() and input_world.primary_fallbacks == 1
			and lines.any(func(line: String) -> bool: return line.contains(expected)),
			"gamepad A selects the first reply without falling through to the rescue action")
	await process_frame


## The launch-day trap seed can be stale when the next caution is taken.
func _caution_date() -> void:
	_fresh()
	p._today = 20000101
	wallet.cautions_day = p._today
	wallet.cautions_today = 4
	p._on_caution()
	var districts: GDScript = load("res://scripts/districts.gd")
	_case("B-23", wallet.cautions_day == districts.today() and wallet.cautions_today == 1,
			"the first caution after midnight increments the launch day's tally (%d, %d)" % [wallet.cautions_day, wallet.cautions_today])
