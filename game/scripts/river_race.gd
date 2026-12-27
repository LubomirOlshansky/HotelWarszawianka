extends "res://scripts/activity.gd"
## Puchar Wisły, a DEV-only race on the city's river. The kit owns its start gate,
## status, card and exit. The course, solver and river objects first load at the grid.

const Lang := preload("res://scripts/lang.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Messages := preload("res://scripts/messages.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Tiers := preload("res://scripts/tiers.gd")
const BUS := &"RiverBridge"
const COURSE := "res://data/river_race.json"
const SIM := "res://scripts/river/river_sim.gd"
const SCENE := "res://scripts/river/river_scene.gd"
const VIEW := "res://scripts/river/river_view.gd"
const TALK := "res://scripts/river/river_talk.gd"
const CHART := "res://scripts/river/river_chart.gd"
const COUNT := 3.0
const REQUEST_WINDOW := 60.0
const RESET_MESSAGE := 1.5
## A cry carries this far ahead of the boat (m), and there is this much quiet between two (s).
const CRY_AHEAD := 42.0
## The same cry is not heard again for this long.
const SAME_CRY := 24.0
const CRY_GAP := 2.6
## Sprats caught this soon after each other (s) count as one run, called out from the fourth on.
const RUN_GAP := 0.75

var _world: Node3D
var _driver_car: CharacterBody3D
var _sfx: Node
var _focus_at: Callable
var _cut_view: Callable
var _lens: Callable
var _sim: RefCounted
var _view: RefCounted
var _scene: Node3D
var _course: Dictionary
var _sim_script: Script
var _scene_script: Script
var _view_script: Script
var _parked: Dictionary
var _flag := false
var _waiting := 0.0
var _bot := ""
var _from := NAN
var _grid := 0.0
var _roll := -1.0
var _boost := false

var _bridge := false
var _train := false
var _talk: CanvasLayer
var _chart: Control
var _cries: Array[Array] = []  ## [distance along the course, dialogue key, place], in order
var _next_cry := 0
var _cry_until := 0.0
var _run_of := 0
var _run_until := 0.0
var _place := 4
var _cheer_until := 0.0
var _said: Dictionary = {}
var _guest_spoke := false
var _still := false
var _nohud := false
var _resets := 0
var _reset_until := 0.0
var _steering := 0.0
var _veil: ColorRect


func install(ctx: GameCtx) -> bool:
	super(ctx)
	tag = "river"
	colour = UiKit.GOLD
	commit_on_start = false
	cards_hold = false
	rescue_calls = RescueCalls.RESTART
	_world = ctx.world
	_driver_car = ctx.car
	_sfx = ctx.sfx
	vehicle = ctx.vehicle
	_focus_at = ctx.focus_at
	_cut_view = ctx.cut_view
	_lens = ctx.venue_lens
	if ctx.flags != null:
		_parse(str(ctx.flags.river_race_flag) + str(ctx.flags.river_filming))
		log_on = bool(ctx.flags.river_log)
	return true


func setup(world: Node3D) -> void:
	super(world)
	var panel: Control = hud.get("settings_panel")
	if panel != null and panel.has_signal("river_race_requested"):
		panel.connect("river_race_requested", _request)


## A DEV request can outlast an unanswered call or a card, but never a quest or a police
## chase: pressed during one it is turned down, and one that begins while it waits clears it. It must
## not jump in when a mission or a chase ends.
func _request() -> void:
	if phase == Phase.IDLE and not _quest_on():
		_waiting = REQUEST_WINDOW


## Something the player took is on (main.gd's own answer, through the HUD), or the police are after the car.
func _quest_on() -> bool:
	return (hud.quest_on.is_valid() and bool(hud.quest_on.call())) or int(hud.context_now()) >= Messages.CHASE


func other_started(_a: Node) -> void:
	_waiting = 0.0


func _idle_tick(dt: float) -> void:
	if not _flag and _waiting <= 0.0:
		return
	_waiting = 0.0 if _quest_on() else maxf(0.0, _waiting - dt)
	if (_flag or _waiting > 0.0) and start_blocker.call() == "":
		_flag = false
		_waiting = 0.0
		start()


func _parse(flag: String) -> void:
	var parts := flag.split(":", false)
	if parts.is_empty() or parts[0] not in ["go", "bot"]:
		return
	_flag = true
	var i := int(parts[0] == "go")
	while i < parts.size():
		match parts[i]:
			"still":
				_still = true
			"nohud":
				_nohud = true
			"bot":
				_bot = "careful"
				if i + 1 < parts.size() and parts[i + 1] in ["careful", "full", "beginner", "simple"]:
					i += 1
					_bot = parts[i]
			"from":
				if i + 1 < parts.size() and parts[i + 1].is_valid_float() and is_finite(float(parts[i + 1])):
					i += 1
					_from = float(parts[i])
		i += 1


func _load_river() -> bool:
	if _sim_script != null and _scene_script != null and _view_script != null and not _course.is_empty():
		return true
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(COURSE))
	if not parsed is Dictionary or not parsed.has("line"):
		push_error("river_race: could not read the course")
		return false
	_course = parsed
	_sim_script = load(SIM) as Script
	_scene_script = load(SCENE) as Script
	_view_script = load(VIEW) as Script
	return _sim_script != null and _scene_script != null and _view_script != null


func _begin() -> void:
	if not _load_river():
		finish("failed")
		return
	_clear_scene()
	if _parked.is_empty():
		_park_car()
	_sim = _sim_script.new()
	_sim.setup(_course, float(_course["start"]) if is_nan(_from) else _from, _bot)
	_view = _view_script.new()
	_scene = _scene_script.new()
	_scene.name = "RiverHeat"
	_world.add_child(_scene)
	var first: Array = _course["line"][0]
	_scene.build(_sim, map.terrain_height(first[0], first[1]), map, Tiers.level)
	_talk = (load(TALK) as Script).new()
	_scene.add_child(_talk)
	_chart = (load(CHART) as Script).new()
	_chart.setup(_sim, hud.get_node_or_null("minimap") as Control)
	hud.add_child(_chart)
	hud.move_child(_chart, 0)
	_plan_cries()
	_grid = COUNT
	_roll = -1.0
	_boost = _boost_held()
	_bridge = false
	_train = false
	_run_of = 0
	_place = 4
	_cry_until = 0.0
	_cheer_until = 0.0
	_said.clear()
	_resets = 0
	_reset_until = 0.0
	_steering = 0.0
	hud.race_view = true
	if _nohud:
		hud.hide()
	hud.capture_nitro_taps = true
	hud.consume_nitro_taps()
	hud.hide_pill()
	_fade()
	var echo := AudioEffectReverb.new()
	echo.room_size = 0.63
	echo.wet = 0.27
	Sfx.add_scene_bus(BUS, &"SFX", [echo])
	_proxy()
	_show_status(str(int(COUNT)))
	hud.cue("count")
	_talk.pop(str(int(COUNT)), UiKit.GOLD, true)
	_log("grid, %.0f m, %s" % [float(_course["start"]) if is_nan(_from) else _from, "hands" if _bot == "" else _bot])


func _park_car() -> void:
	_parked = {"pose": _driver_car.global_transform, "layer": _driver_car.collision_layer,
			"mask": _driver_car.collision_mask, "process": _driver_car.process_mode,
			"visible": _driver_car.visible, "interpolation": _driver_car.physics_interpolation_mode,
			"vel": _driver_car.vel, "velocity": _driver_car.velocity, "forward": _driver_car.forward_speed,
			"nitro": _driver_car.nitro_hold, "race_view": hud.race_view, "nitro_taps": hud.capture_nitro_taps,
			"hud_visible": hud.visible}
	_driver_car.visible = false
	_driver_car.process_mode = Node.PROCESS_MODE_DISABLED
	_driver_car.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_driver_car.collision_layer = 0
	_driver_car.collision_mask = 0


func _fade() -> void:
	if _veil == null:
		var layer := CanvasLayer.new()
		layer.layer = 25
		add_child(layer)
		_veil = ColorRect.new()
		_veil.color = Color.BLACK
		_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_veil)
		_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil.show()
	_veil.modulate.a = 1.0


func _tick(_dt: float) -> void:
	if _veil != null and _veil.visible:
		_veil.modulate.a = clampf((_grid - 2.65) / 0.35, 0.0, 1.0)
		if _veil.modulate.a == 0.0:
			_veil.hide()


func _words(key: String) -> Array:
	return Dialogue.words("river_race", key)


func _boost_held() -> bool:
	return hud.nitro_held or Input.is_physical_key_pressed(KEY_SHIFT) or Gamepad.nitro()


func _run_tick(dt: float) -> void:
	if not inside() or _card_up:
		return
	if _grid > 0.0:
		var before := ceili(_grid)
		_grid = maxf(0.0, _grid - dt)
		if ceili(_grid) != before:
			hud.cue("go" if _grid == 0.0 else "count")
			_talk.pop(str(ceili(_grid)) if _grid > 0.0 else Lang.pick("START", "GO"), UiKit.GOLD, true)
			_show_status(str(ceili(_grid)) if _grid > 0.0 else Lang.pick("START", "GO"))
		_boost = _boost_held()
		hud.consume_nitro_taps()
		return
	var hull: RefCounted = _sim.boats[0]
	var held := _boost_held()
	var tapped: bool = hud.consume_nitro_taps() > 0
	var target: Vector3 = _driver_car.target_dir
	_steering = float(_driver_car.steer)
	if target.length_squared() > 0.04:
		_steering = clampf(wrapf(atan2(target.x, target.z) - float(hull.yaw), -PI, PI) * 2.9, -1.0, 1.0)
	var brake := bool(_driver_car.braking)
	# The car's pedals still come from the active scheme. This grid has auto-gas when they are idle.
	var gas := 1.0 if not brake else clampf(float(_driver_car.throttle), 0.0, 1.0)
	_sim.advance(dt, Vector3(_steering, float(brake), gas), (tapped or (held and not _boost)) and _roll < 0.0)
	_boost = held
	_feedback(hull)
	if hull.finish_time > 0.0:
		_show_status(_clock(float(hull.finish_time)))
		_roll += dt if _roll >= 0.0 else 1.0
		if _roll >= 2.35:
			_finish_card(hull)
	elif _sim.time > 0.42:
		_show_status(_clock(float(_sim.time)))


## Who cries out where: the scenes on the bank and the floating ones, by the place on the course they stand at.
func _plan_cries() -> void:
	_cries.clear()
	_next_cry = 0
	for scene: Array in _scene.bank.scenes:
		var at: Vector3 = scene[2]
		_cries.append([_along(Vector2(at.x, at.z)), scene[0], at + Vector3.UP * 2.6])
	for row: Array in _course["sets"]:
		_cries.append([float(row[1]), row[0], Vector3(row[2], _scene.water_y + 5.5, row[3])])
	for i in range(0, (_course["fans"] as Array).size(), 4):
		var row: Array = _course["fans"][i]
		_cries.append([float(row[1]), _scene.FANS[int(row[0])], Vector3(row[2], _scene.water_y + 3.0, row[3])])
	_cries.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])


## The course's distance nearest to a place.
func _along(p: Vector2) -> float:
	var best := INF
	var found := 0
	var line: Array = _course["line"]
	for i in line.size():
		var d := p.distance_squared_to(Vector2(line[i][0], line[i][1]))
		if d < best:
			best = d
			found = i
	return found * float(_course["step"])


func _say(key: String, where: Callable, gap := CRY_GAP) -> bool:
	if _sim.time < _cry_until or not _talk.quiet():
		return false
	var pair := _words(key)
	_talk.shout(Lang.pick(pair[0], pair[1]), where)
	_cry_until = _sim.time + gap
	return true


## A rival says a thing once in a while, not every time.
func _rival_says(who: int, what: String) -> void:
	var key: String = ["", "szymek", "kamil", "zdzisiek"][who] + "_" + what
	if _sim.time < float(_said.get(key, 0.0)):
		return
	var rival: RefCounted = _sim.boats[who]
	if absf(float(rival.s) - float(_sim.boats[0].s) - 14.0) > 32.0:
		return
	if _say(key, func() -> Vector3: return _scene.at(rival) + Vector3.UP * 2.7):
		_said[key] = _sim.time + 11.0


func _pop(key: String, colour: Color, value: Variant = null) -> void:
	var pair := _words(key)
	var text := Lang.pick(pair[0], pair[1])
	_talk.pop(text if value == null else text % value, colour)


func _feedback(hull: RefCounted) -> void:
	if int(hull.resets) > _resets:
		_resets = int(hull.resets)
		_reset_until = _sim.time + RESET_MESSAGE
	for event: Array in _sim.events:
		_scene.happened(event[0], event[1], event[2])
		if int(event[1]) == 0:
			_mine(event[0], event[2])
		else:
			_theirs(event[0], event[1], event[2])
	var now: int = _sim.place(hull)
	if now == 1 and _place > 1 and _sim.time > 3.0 and hull.finish_time == 0.0:
		_pop("lead", UiKit.GOLD)
		hud.cue("checkpoint")
	_place = now
	if hull.guest > 0.0 and hull.guest < _sim.GUEST - 1.6 and hull.guest > 5.0 and not _guest_spoke:
		_guest_spoke = _say("boar_guest", func() -> Vector3: return _scene.at(hull) + Vector3.UP * 1.6)
	elif hull.guest <= 0.0:
		_guest_spoke = false
	while _next_cry < _cries.size() and float(_cries[_next_cry][0]) < float(hull.s) + CRY_AHEAD:
		var cry: Array = _cries[_next_cry]
		_next_cry += 1
		if float(cry[0]) > float(hull.s) + 8.0 and hull.finish_time == 0.0:
			var spot: Vector3 = cry[2]
			# The same words twice in a row sound like a machine.
			if _sim.time >= float(_said.get(cry[1], 0.0)) and _say(cry[1], func() -> Vector3: return spot):
				_said[cry[1]] = _sim.time + SAME_CRY
	if _sfx == null:
		return
	var motor: bool = hull.burning > 0.0 and not hull.scraping
	var bridge := bool(_sim.under_bridge(hull.s))
	_sfx.boat_nitro = motor
	_sfx.motor_pitch = (1.13 if motor else (0.94 if bridge else 1.0)) + (0.16 if hull.air > 0.12 else 0.0)
	var bus := BUS if bridge else &"SFX"
	if bridge and not _bridge:
		_sfx.play("thump_hard", -17.0, 0.66, bus)
		if not _train:
			# The first bridge is the railway's.
			_train = true
			_sfx.play_at("train_bridge", _scene.at(hull) + Vector3.UP * 9.0, -9.0)
	_bridge = bridge
	if _sim.time > _cheer_until and hull.finish_time == 0.0:
		_cheer_until = _sim.time + 4.6
		_sfx.play(["rally_cheer", "crowd_cheer", "wedding_cheer"][int(_sim.time / 4.6) % 3], -13.0)


## What the player's own boat did.
func _mine(what: String, value: float) -> void:
	match what:
		"boost":
			_sound("nitro_whoosh", -2.0)
		"carve":
			_pop("carve", UiKit.NEON_CYAN)
			_sound("boat_pass_whoosh", -5.0)
		"land", "splash":
			_view.jolt(value * 7.0)
			_sound("thump_hard", -9.0, 0.7)
			_sound("boat_spray", -8.0)
			if value >= 0.75:
				_pop("perfect" if what == "land" else "air", UiKit.GOLD if what == "land" else UiKit.INK, "%.1f" % value)
				_sound("rally_cheer" if value < 1.1 else "crowd_eee", -7.0)
		"sprat":
			_run_of = _run_of + 1 if _sim.time < _run_until else 1
			_run_until = _sim.time + RUN_GAP
			_sound("boat_gate_tick", -8.0, minf(1.0 + _run_of * 0.07, 1.9))
			if _run_of >= 4:
				_pop("sprats", UiKit.GOLD, _run_of)
		"gate":
			_pop("gate", UiKit.NEON_CYAN)
			_sound("boat_charge_ready", -4.0)
			_sound("rally_cheer", -7.0)
		"boar", "flamingo", "duck":
			_view.jolt(4.0)
			_pop(what, UiKit.NEON_PINK)
			_sound("thump_hard", -10.0, 1.5)
			_sound("crowd_eee", -9.0)
		"stone", "roller", "bump":
			_view.jolt(3.5)
			_sound("thump_hard", -8.0, 0.8 if what == "stone" else 1.25)
			if what == "bump":
				_rival_says(int(value), "bump")


func _theirs(what: String, who: int, value: float) -> void:
	match what:
		"block", "shove", "quack":
			_rival_says(who, what)
		"land":
			if who == 2 and value > 0.8:
				_rival_says(who, "air")


func _sound(name: String, db: float, pitch := 1.0) -> void:
	if _sfx != null:
		_sfx.play(name, db, pitch, BUS if _bridge else &"SFX")


func _show_status(count: String) -> void:
	var hull: RefCounted = _sim.boats[0]
	var tip: Array = ["", ""]
	var urgent := false
	if _sim.time < _reset_until:
		tip = _words("reset")
		urgent = true
	elif hull.backwards > 1.000001:
		tip = _words("wrong_way")
		urgent = true
	elif not _still and _sim.time < 4.0:
		tip = _words("stay")
	var left := clampf(float(_sim.finish) - float(hull.s), 0.0, 9999.0)
	var badge := Lang.place_badge(_sim.place(hull), 4) if _grid == 0.0 else ""
	status("%d m" % (int(left / 10.0) * 10), count, "", tip, 0.0, colour,
			badge, {}, true, {"urgent": urgent, "tip_row": not urgent})


static func _clock(seconds: float) -> String:
	var centis := roundi(seconds * 100.0)
	return "%d:%02d.%02d" % [floori(centis / 6000.0), floori(centis / 100.0) % 60, centis % 100]


func _finish_card(hull: RefCounted) -> void:
	hull.burning = 0.0
	if _sfx != null:
		_sfx.stop_boat_nitro()
	var ranked: Array = _sim.boats.duplicate()
	ranked.erase(hull)
	ranked.sort_custom(func(a: RefCounted, b: RefCounted) -> bool: return _sim.place(a) < _sim.place(b))
	var rival: RefCounted = ranked[0]
	var time := _clock(hull.finish_time)
	var place: int = _sim.place(hull)
	var quote := _words(["", "szymek", "kamil", "zdzisiek"][rival.kind])
	_log("finish %d/4, %s, %d sprats, %d jumps, longest %.2f s, %d carves, resets %d" % [place, time, hull.sprats,
			hull.jumps, hull.top_air, hull.carves, hull.resets])
	hud.cue("win" if place == 1 else "go")
	hide_status()
	card_ticket = {"width": 340.0, "lines": [
		[_words("place"), "%d/%d" % [place, _sim.boats.size()]],
		[_words("time"), time],
		[_words("caught"), "%d/%d" % [hull.sprats, _sim.sprats.size()]],
		[_words("longest"), Lang.pick(_words("seconds")[0], _words("seconds")[1]) % ("%.1f" % hull.top_air)],
	]}
	show_card(_words("name"), quote,
			PackedStringArray(["|".join(_words("again")), "|".join(_words("back"))]), 2.4 if _bot != "" else 0.0, false, colour, true)


func _card_pressed(index: int) -> void:
	if index == 0:
		_begin()
	else:
		finish()


func _card_expired() -> void:
	finish()


## The venue owns its lens and follows the hidden car proxy before the city's streaming step.
func inside() -> bool:
	return phase == Phase.RUN and is_instance_valid(_scene)


func view(cam: Camera3D, _pitch: float, dt: float) -> bool:
	if not inside():
		return false
	var hull: RefCounted = _sim.boats[0]
	_proxy()
	var p: Vector2 = hull.pos
	var lead := clampf(float(hull.vel.length()) * float(_view.LOOK), 9.0, 34.0)
	var aim: Vector2 = _sim.direction(minf(float(hull.s) + lead, float(_sim.length) - 5.0))
	var at := Vector3(p.x, _scene.level_at(p), p.y)
	var viewport := cam.get_viewport().get_visible_rect().size
	var burning: bool = hull.burning > 0.0 and not hull.scraping
	var pose: Transform3D = _view.pose(at, hull.yaw, hull.vel, aim, float(hull.steering), burning or hull.run > 0.0,
			float(hull.y), dt, viewport.aspect(), _grid / COUNT)
	_lens.call(cam, pose, float(_view.lens))
	_scene.frame(pose.origin, dt, _grid)
	_talk.step(dt, cam)
	_chart.step(dt)
	hud.set_nitro(true, float(hull.energy) / 200.0, 2, burning)
	return true


func _proxy() -> Vector3:
	var hull: RefCounted = _sim.boats[0]
	var at: Vector3 = _scene.at(hull, _grid)
	var v: Vector2 = hull.vel
	_driver_car.global_position = at
	_driver_car.rotation.y = float(hull.yaw) + PI
	_driver_car.vel = Vector3(v.x, 0.0, v.y)
	_driver_car.forward_speed = v.length()
	_focus_at.call(at)
	return at


func recover_player() -> bool:
	if not inside():
		return false
	var hull: RefCounted = _sim.boats[0]
	_sim.recover(hull)
	_feedback(hull)
	_proxy()
	return true


func _clear_scene() -> void:
	if is_instance_valid(_scene):
		_scene.hide()
		_scene.queue_free()
	_scene = null
	if is_instance_valid(_chart):
		_chart.get_parent().remove_child(_chart)
		_chart.queue_free()
	_chart = null
	if _veil != null:
		_veil.hide()


func _ended() -> void:
	_clear_scene()
	if _parked.is_empty():
		return
	if _sfx != null and is_instance_valid(_sfx):
		_sfx.stop_boat_nitro()
	Sfx.drop_scene_bus(BUS)
	if is_instance_valid(_driver_car):
		_driver_car.global_transform = _parked["pose"]
		_driver_car.visible = _parked["visible"]
		_driver_car.collision_layer = _parked["layer"]
		_driver_car.collision_mask = _parked["mask"]
		_driver_car.process_mode = _parked["process"]
		_driver_car.physics_interpolation_mode = _parked["interpolation"]
		_driver_car.vel = _parked["vel"]
		_driver_car.velocity = _parked["velocity"]
		_driver_car.forward_speed = _parked["forward"]
		_driver_car.nitro_hold = _parked["nitro"]
		_driver_car.reset_physics_interpolation()
		if is_instance_valid(hud):
			hud.visible = bool(_parked["hud_visible"])
			hud.race_view = bool(_parked["race_view"])
			hud.capture_nitro_taps = bool(_parked["nitro_taps"])
			hud.consume_nitro_taps()
			hud.set_nitro(_driver_car.nitro_fitted(), _driver_car.nitro_charge, _driver_car.nitro_bottles, _driver_car.nitro_on)
		if _cut_view.is_valid():
			_cut_view.call()
	_parked.clear()
	_log("back at the car")
	_sim = null
	_view = null


func _exit_tree() -> void:
	_ended()
