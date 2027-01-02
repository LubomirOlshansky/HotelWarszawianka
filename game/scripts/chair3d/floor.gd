extends CanvasLayer
## Circle Back's floor 38 (docs/design/chair3d-spec.md): the 3D race the Spire's lift opens beside the
## pixel race on 45. One full-screen view with the same contract as chair_match.gd, so chair_race.gd stays
## the one host: `start(seed, again)`, `leave()`, `inside`, `slip` (the host's payslip, set on `finished`),
## and the signals `started(again)` at GO (the day's slot is taken there, never at the countdown),
## `finished(result)` once when the player crosses the line, and `closed` when the view hands back.
## The race runs only through clock.gd (fixed 1/120 s ticks); this view reads input, stamps it into the
## clock, draws the stage (stage.gd, its own World3D in a SubViewport) and the HUD. chair_race.gd loads this
## script with `load()` only when the `chairs_3d` setting is on, so the gate off loads no 3D asset.

signal started(again: bool)
signal finished(result: Dictionary)
signal closed
## A choice to keep (the nickname, the garage's picks): the host writes it to wallet.gd's [keep] under `key`
## (always "chair3d_..."), and hands the kept values back in `prefs` on the next open.
signal remember(key: String, value: Variant)
## Settings that must land together: the host writes every key before saving once.
signal remember_all(values: Dictionary)

## The host writes Procurement's new setup and credit balance and confirms them together.
var buy_chair := Callable()

const Race := preload("res://scripts/chair3d/race.gd")
const Clock := preload("res://scripts/chair3d/clock.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Stage := preload("res://scripts/chair3d/stage.gd")
const Pilots := preload("res://scripts/chair3d/pilots.gd")
const Hud := preload("res://scripts/chair3d/hud.gd")
const Lang := preload("res://scripts/lang.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Access := preload("res://scripts/access.gd")
const Sound := preload("res://scripts/chair3d/sound.gd")
const LobbyRoom := preload("res://scripts/chair3d/lobby_room.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")
const Menu := preload("res://scripts/chair3d/menu.gd")
const Ghost := preload("res://scripts/chair3d/ghost.gd")
const Replay := preload("res://scripts/chair3d/replay.gd")
const CupRules := preload("res://scripts/chair3d/cup_rules.gd")
const Words := preload("res://scripts/chair3d/words.gd")
const AppealSheet := preload("res://scripts/chair3d/appeal_sheet.gd")
const Appeal := preload("res://scripts/chair3d/appeal.gd")
const Garage := preload("res://scripts/chair3d/garage.gd")
const BoardSheet := preload("res://scripts/chair3d/board_sheet.gd")

enum Phase {OFF, MENU, COUNT, RACE, COAST, CARD, PAUSED, PROMO, REPLAY}

## The countdown before GO (main.js `count`: three).
const COUNT_S := 3.0
## After the line the race runs on this long before the card (main.js `finish`: 1.12 s).
const COAST_S := 1.12
## A test pilot's card stays this long before LIFT DOWN.
const AUTO_CARD_S := 2.0
## The promotion (ui.js `promote`, F 2026-12-18): after the line the lobby comes back with the player's
## manager in the front chair, and the decision card says who got promoted. A test pilot's stays this long.
const AUTO_PROMO_S := 3.0
## A test pilot waits this long on the menu before it presses RACE (or leaves after its race).
const AUTO_MENU_S := 1.5
## Denis Litvinov, the player's own colleague on the menu (people[8]).
const DENIS := 8
## The Appeal's fixed course (appeal.js `appealSetup`: seed 5071, June Bell's standing start).
const APPEAL_SEED := 5071
## The Appeal's sector lines (appeal.js `sectors`, metres).
const SECTORS := [132.0, 270.0, 316.0]

var inside := false
## A visit through the staff door (the host's payslip on the card) rather than a DEV race.
var visit := false
## The host's payslip for the card: {"rows": [[pl, en, zł]], "total": int, "record": String}; {} none.
var slip: Dictionary = {}
## The player's colleague, chair (0..5) and kit (0..3).
var rider_id := DENIS
var chair := 0
var kit := 0
## The race the next `start` runs (the web game's modes, multiplayer left out): "cup" the eight-chair
## cup, "trial" the Time Trial (three laps alone on the Mesh task, Factory kit, no trays, against `ghost`:
## also floor 38's after hours), "appeal" one lap from the standing start (appeal.js `appealSetup`).
var mode := "cup"
## The Time Trial's ghost to race (ghost.gd bytes, the host's saved best; empty none) and its time.
var ghost := PackedByteArray()
var ghost_t := INF
## A test pilot's races in one visit (`--chairs=...:trial` runs two: the second races the first's ghost, the
## phone bench with the ghost off then on); `_auto_done` counts the starts.
var auto_runs := 1
var _auto_done := 0
## Form 38A (appeal_sheet.gd), over the menu or an Appeal's card.
var sheet: Control
## Procurement (garage.gd), over the lobby.
var garage: Control
## The Promotion List (board_sheet.gd), over the menu.
var board: Control
## The garage look a test drive rides ({} none): its 18 s end back in Procurement (main.js `testSetup`).
var _testing := {}
## The kept choices from the host ([keep] "chair3d_*": name, alias, duel, the garage's picks).
var prefs := clean_prefs({})
## The cup's rivals: Two challengers (sim `duel`) instead of the standard field.
var duel := false
var cup_rules := CupRules.V2
var cup_level := CupRules.DEFAULT_LEVEL
## After hours (21:00 on, chair_race.gd): RACE is the Time Trial against the ghost, the floor empty.
var after_hours := false
## The Appeal's colleague benchmark ({name, ms, splits} from a CB1 code, appeal.js `readCode`; {} the first).
var goal := {}
## A test pilot for slot 0 (pilots.gd mode: "fast", "drift", "ordinary"); "" the player's hands.
var auto := ""
## Seed for the automatic benchmark runs. Zero keeps the usual fresh grid.
var auto_seed := 0
## Features turned off by the `--chairs=...:off:a+b` dev flag, to find what a phone's GPU driver chokes on
## (the A56 freeze, 2026-12-18): msaa, shadow, fog, cloth, anim (the lobby stands still), view (no 3D drawn).
var off := PackedStringArray()
## A scripted card stays up (shots) instead of waiting for a button.
var hold_card := false
## The HUD's reel frame (hud.gd `clean`), set before the floor is built.
var clean := false

var race: RefCounted
var clock: RefCounted
var stage: Stage
var hud: Control
var sound_fx: Node
var phase := Phase.OFF:
	set(value):
		if phase == value:
			return
		phase = value
		_cancel_ui()
		nitro_guide = false
		if hud != null:
			hud.page_changed()
var nitro_guide := false
var count := 0.0
var seed := 0
var result: Dictionary = {}
## A test drive's time ran out inside a clock tick; _advance ends it once the clock has returned.
var _test_over := false
## The card's Final standings sheet is up (ui.js `standings`).
var standings := false
## The fastest floor 38 lap on this phone (the host's records), shown on the menu's board.
var cup_bests: Dictionary = {}
var lobby: LobbyRoom
var menu: Control
## A race has run since the lift came up: the next one from the menu is a rematch.
var _raced := false
var _menu_t := 0.0
var _menu_frames := 0
## The art is loading on worker threads (open); the lobby and races wait for it.
var _loading := false
var quality: Callable
var forced_tier := Tiers.AUTO
var _tier := Tiers.HIGH
var _profile := Tiers.floor38(Tiers.HIGH)
var _baked_meshes := {}
## Wall time spent waiting for the art during this open, excluding lobby construction.
var art_load_usec := 0
var _load_started_usec := 0
## Wall time spent in the most recent Stage.build().
var stage_build_usec := 0
## A start asked for while the art loaded: [seed, again].
var _start_after := []
var _launch_frames := 0
var _beat := 0
var _recorder: RefCounted
## The cup's incident tape (replay.gd) and, while one plays, its race of poses and its clock.
var tape: RefCounted
var _replay_race: RefCounted
var replay_t := 0.0
var _replay_i := -1
var _replay_event_i := 0
## The already tapped part of the live event buffer, which is still delivered once after advance.
var _tapped_events := 0
var _last_s := 0.0
var _ghost_r: RefCounted
## Frame times (ms) and draw calls of the race's frames, for the result's `frames` (the bench line).
var _frame_ms := PackedFloat32Array()
var _draws := 0

var _root: Control
var _view: SubViewportContainer
var _vp: SubViewport
var _pilot: RefCounted
var _coast := 0.0
## Seconds since the promotion came up (hud.gd draws the stamp and the punch line on it).
var promo_t := 0.0
var _was: Phase = Phase.OFF
var _again := false
## This race already went (GO emitted `started`, the host took the day's slot there). The pause's Restart
## runs the same race again (`_restarting`), so its GO emits nothing: a restart never books a second slot
## (build 21 review E2: two Restarts after GO spent the day's three Cup slots).
var _went := false
var _restarting := false
## Keyboard and gamepad state as last stamped into the clock.
var _sent := {}
var _keys := {}
var _pad := {}
var _pad_id := -1
var _touch_available := false
## Which hands the player uses now ("touch", "keyboard", "pad"): touch rides with the gas on.
var device := "keyboard"
## Losing focus pauses the race (a phone call, the app switcher); off for tools that render unfocused.
var pause_on_focus := true


func _ready() -> void:
	# Test flag through the release-safe owner: empty in a store build (check_dev_flags).
	if "--rules=reference" in preload("res://scripts/release.gd").game_args():
		cup_rules = CupRules.REFERENCE
	layer = 40
	_touch_available = DisplayServer.is_touchscreen_available()
	if _touch_available:
		device = "touch"
	Input.joy_connection_changed.connect(_joy_connection_changed)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_view = SubViewportContainer.new()
	_view.stretch = true
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_view)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.handle_input_locally = false
	_view.add_child(_vp)
	_vp.size_changed.connect(_resize_3d)
	sound_fx = Sound.new()
	add_child(sound_fx)
	sound_fx.caption = func(text: String, who: String, t: float) -> void: hud.caption(text, who, t)
	var layout := Layout.new()
	hud = Hud.new()
	hud.view = self
	hud.layout = layout
	hud.clean = clean
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(hud)
	garage = Garage.new()
	garage.view = self
	garage.layout = layout
	garage.set_anchors_preset(Control.PRESET_FULL_RECT)
	garage.visible = false
	board = BoardSheet.new()
	board.view = self
	board.layout = layout
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.visible = false
	sheet = AppealSheet.new()
	sheet.view = self
	sheet.layout = layout
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.visible = false
	menu = Menu.new()
	menu.view = self
	menu.layout = layout
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.visible = false
	_root.add_child(menu)
	_root.add_child(sheet)
	_root.add_child(garage)
	_root.add_child(board)
	for panel: Control in [sheet, board, garage]:
		panel.visibility_changed.connect(_sheet_visibility)


## Starts loading the art while the lift panel offers floor 38 (chair_race.gd), so the lobby is usually
## ready when the lift arrives.
func warm() -> void:
	SharedArt.request_all()
	if phase == Phase.OFF and not SharedArt.settled():
		set_process(true)


## A Cup whose booking failed goes back to the menu, ready for another press of RACE.
func refuse_start() -> void:
	if phase != Phase.RACE:
		return
	auto = ""
	_raced = _again
	open()


## The lift opens on floor 38: the lobby with the menu, where RACE starts a race and LIFT DOWN leaves.
## The first visit loads the art on worker threads first (shared_art.gd `request_all`: on the main thread
## Godot 4.7.2 can deadlock); the menu shows the loading and RACE waits for it.
func open() -> void:
	prefs = clean_prefs(prefs)
	tape = null  # the card's incident goes with the card
	_replay_race = null
	if _root == null:
		_build()
	_drop_race()
	for panel: Control in [sheet, garage, board]:
		panel.hide()
	_launch_frames = 0
	_start_after.clear()
	_load_started_usec = Time.get_ticks_usec()
	art_load_usec = 0
	SharedArt.request_all()
	menu.preparing = false
	menu.loading = SharedArt.poll()
	_loading = not SharedArt.settled()
	menu.art_failed = not _loading and not SharedArt.ready()
	if not _loading:
		menu.loading = -1.0
	var setup := Garage.equipped(_wallet())
	rider_id = int(setup["id"])
	chair = int(setup["chair"])
	kit = int(setup["kit"])
	if not _loading and not menu.art_failed:
		_show_lobby()
	menu.rider_id = rider_id
	cup_level = prefs["chair3d_level"]
	menu.trial_best = ghost_t
	duel = bool(prefs.get("chair3d_duel", false))
	if sound_fx != null:
		sound_fx.radio = int(prefs.get("chair3d_radio", sound_fx.radio))
	menu.after_hours = after_hours
	menu.visible = true
	hud.visible = false
	if not inside:
		_raced = false
		Sfx.duck("chairs3d")
		Sfx.scene_hold("chairs3d", true)
	inside = true
	visible = true
	phase = Phase.MENU
	_menu_t = 0.0
	_menu_frames = 0
	_cancel_ui()
	menu.motion.enter()
	_release(true)
	set_process(true)
	menu.queue_redraw()


## Configure the shared viewport and rig settings before constructing either scene.
func _configure_rendering() -> void:
	_tier = forced_tier if forced_tier != Tiers.AUTO else (int(quality.call()) if quality.is_valid() else Tiers.HIGH)
	_profile = Tiers.floor38(_tier)
	_vp.msaa_3d = Viewport.MSAA_DISABLED if "msaa" in off else _profile.msaa
	_vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	_resize_3d()
	_view.visible = not "view" in off
	RiderRig.cloth_off = "cloth" in off


func _resize_3d() -> void:
	_vp.scaling_3d_scale = 1.0 if "scale" in off else Tiers.floor38_scale(_profile, _vp.size)


## Read and verify the live lights, environment, viewport and cloth after construction.
func _verify_rendering(key: DirectionalLight3D, scene: Node3D) -> Dictionary:
	var env := scene.get_world_3d().environment
	assert(key != null and env != null, "floor 38 needs its key light and environment")
	assert(key.shadow_enabled == (_profile.shadow_m > 0.0 and not "shadow" in off), "floor 38 shadow override did not apply")
	assert(key.directional_shadow_mode == _profile.shadow_mode, "floor 38 shadow splits differ from the profile")
	assert(env.fog_enabled == (not "fog" in off), "floor 38 fog override did not apply")
	assert(_vp.msaa_3d == (Viewport.MSAA_DISABLED if "msaa" in off else _profile.msaa), "floor 38 MSAA override did not apply")
	assert(_view.visible == (not "view" in off), "floor 38 viewport override did not apply")
	assert(RiderRig.cloth_off == ("cloth" in off), "floor 38 cloth override did not apply")
	return {"tier": Tiers.NAMES[_tier], "shadow": key.shadow_enabled,
		"shadow_m": key.directional_shadow_max_distance if key.shadow_enabled else 0.0,
		"shadow_mode": key.directional_shadow_mode, "fog": env.fog_enabled, "msaa_3d": _vp.msaa_3d,
		"scale_3d": _vp.scaling_3d_scale, "view": _view.visible, "cloth": not RiderRig.cloth_off}


## The lobby's room, built once the art is held.
func _show_lobby() -> void:
	_configure_rendering()
	if lobby != null and (lobby.profile != _profile or lobby.skip != off):
		_vp.remove_child(lobby)
		lobby.queue_free()
		lobby = null
	if lobby == null:
		lobby = LobbyRoom.new()
		lobby.profile = _profile
		lobby.skip = off.duplicate()
		lobby.baked_meshes = _baked_meshes
		_vp.add_child(lobby)
	lobby.t = 0.0
	lobby.opening = 0.0
	lobby.seat(rider_id, chair)
	var config := _verify_rendering(lobby.key, lobby)
	if auto != "" or not off.is_empty():
		print("chairs3d: lobby config ", JSON.stringify(config))


func _drop_race() -> void:
	if stage != null:
		if stage.get_parent() == _vp:
			_vp.remove_child(stage)
		stage.queue_free()
		stage = null
	if sound_fx != null:
		sound_fx.stop()
	race = null
	clock = null


func _drop_lobby() -> void:
	if lobby != null:
		_vp.remove_child(lobby)
		lobby.queue_free()
		lobby = null
	if menu != null:
		menu.visible = false
	if sheet != null:
		sheet.visible = false
	if garage != null:
		garage.visible = false
	if board != null:
		board.visible = false


## Let the loading card draw before a cold bake. Warm starts rebuild only the scene nodes.
func _request_start(seed_value: int, again: bool) -> void:
	var needs_bake := ("floor" not in off and not _baked_meshes.has("floor")) \
		or ("office" not in off and not _baked_meshes.has("office"))
	if phase != Phase.MENU or _loading or not needs_bake:
		start(seed_value, again)
		return
	if _launch_frames > 0:
		return
	_start_after = [seed_value, again]
	_launch_frames = 2
	_cancel_ui()
	sheet.visible = false
	garage.visible = false
	board.visible = false
	menu.visible = true
	menu.preparing = true
	menu.queue_redraw()


## A race begins: a fresh grid, the countdown, then GO. `again` is a rematch from the card.
func start(seed_value := 0, again := false) -> void:
	standings = false
	replay_t = 0.0
	_test_over = false
	if _root == null:
		_build()
	if not SharedArt.ready():
		# The art is still loading (open): the race starts when it is in.
		if phase == Phase.OFF:
			open()
		_start_after = [seed_value, again]
		return
	seed = seed_value if seed_value != 0 else randi() % 1000000 + 1
	_auto_done += 1
	_again = again or _raced
	_raced = true
	if not _restarting:
		_went = false
	_drop_lobby()
	hud.visible = true
	var trial := mode != "cup"
	if mode == "appeal":
		race = Race.new({"id": 0, "chair": 0, "kit": 0, "seed": APPEAL_SEED, "trial": true, "appeal": true})
	elif mode == "test":
		race = Race.new({"id": int(_testing["id"]), "chair": int(_testing["chair"]), "kit": int(_testing["kit"]),
				"seed": int(Garage.data().get("test_seed", 2008)), "trial": true, "cupHandling": true})
	elif _restarting and not trial:
		race = Race.new({"cup_config": race.cup_config})
	else:
		race = Race.new({"id": rider_id, "chair": 0 if trial else chair, "kit": 0 if trial else kit,
				"seed": seed, "trial": trial, "duel": duel and not trial, "rules": cup_rules, "level": cup_level})
	clock = Clock.new(race)
	_recorder = Ghost.new(rider_id, 0) if mode == "trial" else null
	tape = Replay.new() if mode == "cup" and not "tape" in off else null  # `:off:tape`, the bench without the recorder
	_replay_race = null
	_ghost_r = null
	_last_s = race.player().s
	clock.on_tick = func(_cmd: RefCounted) -> void: _tick()
	if auto != "":
		_pilot = Pilots.new(auto)
		clock.pilot = _pilot.command
	clock.before_tick = func() -> void: stage.remember(race)
	if stage != null:
		if stage.get_parent() == _vp:
			_vp.remove_child(stage)
		stage.queue_free()
	_configure_rendering()
	stage = Stage.new()
	stage.trace = auto != ""
	stage.skip = off
	stage.profile = _profile
	stage.reduced = motion_reduced()
	stage.baked_meshes = _baked_meshes
	if mode == "trial" and Ghost.count(ghost) > 0:
		var w := Ghost.who(ghost)
		stage.ghost_who = Vector2i(int(w[0]), int(w[1]))
	stage.intro_t = 0.0
	stage.skip_intro = _again or mode == "test"  # main.js: a rematch and a test drive skip the caster shot
	_vp.add_child(stage)
	var build_started := Time.get_ticks_usec()
	stage.build(race)
	stage_build_usec = Time.get_ticks_usec() - build_started
	var config := _verify_rendering(stage.sun, stage)
	if auto != "" or not off.is_empty():
		var player: RefCounted = race.player()
		config.merge({"seed": race.seed, "pilot": auto, "mode": mode, "driver": player.id,
			"chair": player.chair, "kit": player.kit, "duel": race.duel, "riders": race.riders.size(),
			"ghost": stage.ghost_who.x >= 0, "off": Array(off)})
		if not trial:
			config["cup_config"] = race.cup_config
		print("chairs3d: race config ", JSON.stringify(config))
		print("chairs3d: stage built in %.1f ms" % (stage_build_usec / 1000.0))
	result = {}
	slip = {}
	count = COUNT_S
	_coast = 0.0
	_release()
	hud.reset()
	sound_fx.reset()
	if not inside:
		Sfx.duck("chairs3d")
		Sfx.scene_hold("chairs3d", true)
	inside = true
	visible = true
	phase = Phase.COUNT
	_frame_ms.clear()
	_draws = 0
	set_process(true)
	_cue("count", {"n": 3})


## The ✕ or LIFT DOWN: the race ends at once, unfinished if it was running, and the view hands back.
func leave() -> void:
	if not inside:
		return
	_close()


func _close() -> void:
	tape = null
	_replay_race = null
	_loading = false
	_start_after = []
	_launch_frames = 0
	menu.preparing = false
	_drop_lobby()
	Sfx.release("chairs3d")
	Sfx.scene_hold("chairs3d", false)
	inside = false
	phase = Phase.OFF
	set_process(false)
	_release(true)
	_drop_race()
	_baked_meshes = {}
	visible = false
	closed.emit()


func pause() -> void:
	if phase == Phase.COUNT or phase == Phase.RACE:
		_was = phase
		phase = Phase.PAUSED
		clock.pause()
		sound_fx.pause(true)
		_release()


func resume() -> void:
	if phase == Phase.PAUSED:
		phase = _was
		clock.resume()
		sound_fx.pause(false)


func again() -> void:
	if phase == Phase.CARD:
		start(CupRules.rematch_seed(race.seed) if mode == "cup" else seed + 1, true)


func _process(dt: float) -> void:
	if phase == Phase.OFF:
		# Warming (`warm`): the art loads while the lift panel is up.
		SharedArt.poll()
		if SharedArt.settled():
			set_process(false)
		return
	if auto != "":
		_beat += 1
		if _beat % 120 == 0:
			print("chairs3d: frame %d, phase %d, %.1f ms" % [_beat, phase, dt * 1000.0])  # the test pilot's heartbeat
	if hud.layout.update(_root.size):
		for control: Control in [hud, menu, garage, board, sheet]:
			if control.visible:
				control.queue_redraw()
	if stage != null:
		stage.reduced = motion_reduced()
	if phase == Phase.MENU:
		_menu_step(dt)
		return
	if race == null:
		return
	match phase:
		Phase.COUNT:
			var before := ceili(count)
			count -= dt
			stage.intro_t = COUNT_S - count
			if count <= 0.0:
				count = 0.0
				phase = Phase.RACE
				if not _went:  # a Restart of a race that already went is the same booked race
					_went = true
					started.emit(_again)
					if phase != Phase.RACE or stage == null:
						return
				_cue("go")
			elif ceili(count) < before:
				_cue("count", {"n": ceili(count)})
		Phase.RACE:
			_frame_ms.append(dt * 1000.0)
			_draws = maxi(_draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			_controls()
			_advance(dt)
			if race == null or phase != Phase.RACE:
				return  # the test drive ended in this frame's ticks: the menu is up
			if race.done:
				_finished()
		Phase.COAST:
			_advance(dt)
			_coast += dt
			if _coast >= COAST_S:
				_cue("verdict")
				_promote()
				return  # the stage has left the viewport: no draw this frame (look_at needs the tree)
		Phase.PROMO:
			promo_t += dt
			if lobby != null:
				lobby.step(dt, _vp.size.x / maxf(1.0, float(_vp.size.y)), Access.calm or "anim" in off)
			if _pilot != null and not hold_card and promo_t >= AUTO_PROMO_S:
				end_promotion()
			hud.queue_redraw()
			return
		Phase.CARD:
			# A test pilot's card closes by itself (the visit's goodbye follows), unless it is held for shots.
			_coast += dt
			if _pilot != null and not hold_card and _coast >= COAST_S + AUTO_CARD_S:
				open()
				return
		Phase.REPLAY:
			_replay_step(dt)
			hud.queue_redraw()
			return
	var alpha: float = clock.alpha() if phase == Phase.RACE or phase == Phase.COAST else 1.0
	var view_mode := "count" if phase == Phase.COUNT or (phase == Phase.PAUSED and _was == Phase.COUNT) else "race"
	stage.draw(race, alpha, dt if phase != Phase.PAUSED else 0.0, view_mode)
	if mode == "trial":
		var shown := phase == Phase.RACE or phase == Phase.COAST
		_ghost_r = Ghost.rider_at(ghost, race.time, _ghost_r) if shown else null
		stage.draw_ghost(_ghost_r, dt if phase != Phase.PAUSED else 0.0)
	if phase != Phase.PAUSED:
		sound_fx.update(race, dt)
	hud.queue_redraw()


## The player's manager (ui.js `promote`: Martin Hale, or Bea Costa when the player rides as Martin).
func manager_id() -> int:
	return 4 if rider_id == 3 else 3


## The promotion: the race's stage leaves the viewport (kept, the review card is drawn over it next) and
## the lobby stands with the manager in the front chair.
func _promote() -> void:
	phase = Phase.PROMO
	promo_t = 0.0
	_release()
	if stage != null and stage.get_parent() == _vp:
		_vp.remove_child(stage)
	_show_lobby()
	lobby.seat(manager_id(), 4)  # Partner Reserve, the boss's chair
	lobby.t = 2.0  # no intro sweep: the room is already there
	hud.queue_redraw()


## A tap on the promotion (or its time for a test pilot): the stage comes back and the review card shows.
func end_promotion() -> void:
	if phase != Phase.PROMO:
		return
	_drop_lobby()
	if stage != null and stage.get_parent() == null:
		_configure_rendering()
		stage.skip = off
		stage.reduced = motion_reduced()
		stage.apply_profile(_profile)
		_vp.add_child(stage)
		stage.camera.current = true
		_verify_rendering(stage.sun, stage)
	phase = Phase.CARD
	_release()
	hud.queue_redraw()


## The lobby turns while the menu waits; a test pilot races once from it, then takes the lift down.
func _menu_step(dt: float) -> void:
	if _loading:
		_menu_t += dt
		menu.loading = SharedArt.poll()
		menu.queue_redraw()
		if not SharedArt.settled():
			return
		art_load_usec = Time.get_ticks_usec() - _load_started_usec
		_loading = false
		menu.loading = -1.0
		menu.art_failed = not SharedArt.ready()
		if menu.art_failed:
			return
		if auto != "":
			print("chairs3d: art in after %d ms in the lobby" % roundi(_menu_t * 1000.0))
		_show_lobby()
		menu.motion.enter()
		_menu_t = 0.0
		if not _start_after.is_empty():
			_request_start(_start_after[0], _start_after[1])
			if _launch_frames == 0:
				_start_after.clear()
			return
	if _launch_frames > 0:
		_launch_frames -= 1
		if _launch_frames == 0:
			menu.preparing = false
			start(_start_after[0], _start_after[1])
			_start_after.clear()
		return
	if menu.art_failed:
		return
	_menu_t += dt
	_menu_frames += 1
	if auto != "" and _menu_frames <= 5:
		print("chairs3d: menu frame %d" % _menu_frames)  # a test pilot's heartbeat (a phone that hangs stops here)
	if lobby != null:
		menu.layout.update(menu.size)
		var boxes: Dictionary = menu.layout.menu(after_hours)
		var picker: Rect2 = boxes["picker"]
		var card: Rect2 = boxes["card"]
		var aspect := _vp.size.x / maxf(1.0, float(_vp.size.y))
		lobby.step(dt, aspect, Access.calm or "anim" in off, picker.position.y / maxf(1.0, menu.size.y),
			card.end.x / maxf(1.0, menu.size.x))
	if auto != "" and _menu_t >= AUTO_MENU_S:
		if _raced and _auto_done >= auto_runs:
			leave()
		else:
			_request_start(auto_seed, false)


func _advance(dt: float) -> void:
	_tapped_events = 0
	clock.advance(dt)
	if _test_over:
		# The test drive's time ran out inside a tick: end it here, after the clock has returned, since
		# _end_test frees the race and the clock the running advance still uses (review R19-G2).
		_test_over = false
		_end_test()
		return
	for e: Dictionary in race.events:
		sound_fx.event(e, race)
		_event(e)
	race.events.clear()


## After each tick: the ghost's sample (a Time Trial) and the Appeal's sector lines (main.js: the split's
## exact time between the ticks, and its gap to the colleague's split).
func _tick() -> void:
	var me: RefCounted = race.player()
	if _test_over:
		return
	if mode == "test" and race.time >= float(Garage.data().get("test_s", 18.0)) and phase == Phase.RACE:
		_test_over = true
		return
	for i in range(_tapped_events, race.events.size()):
		var e: Dictionary = race.events[i]
		hud.event(e)
		if tape != null:
			tape.note(e, race)
	_tapped_events = race.events.size()
	if tape != null:
		tape.capture(race)
	if _recorder != null and me.finish <= 0.0:
		_recorder.add(me, race.time)
	if race.appeal and me.splits.size() < SECTORS.size():
		var line: float = SECTORS[me.splits.size()]
		if _last_s < line and me.s >= line:
			var t: float = race.time - Clock.TICK * (me.s - line) / (me.s - _last_s)
			me.splits.append(t)
			var gs: Array = goal.get("splits", [])
			var text := Words.w("split_d") % me.splits.size() + "  ·  "
			if gs.size() >= me.splits.size():
				var d := roundi(t * 1000.0) - int(gs[me.splits.size() - 1])
				text += Words.signed_ms(d)
			else:
				text += Hud.clock_text(t)
			hud.event({"type": "split", "slot": 0, "text": text})
	_last_s = me.s


## View incident (main.js `replay`): the best moment of the cup, played from its poses on a race of the
## same riders and furniture, then back to the card.
func _replay_start() -> void:
	if tape == null or tape.clip() == Vector2.ZERO:
		return
	_replay_race = Race.new({"cup_config": race.cup_config})
	replay_t = tape.clip().x
	_replay_i = -1
	_replay_event_i = 0
	while _replay_event_i < tape.events.size() and float(tape.events[_replay_event_i][0]) < replay_t:
		_replay_event_i += 1
	sound_fx.reset()
	_release()
	phase = Phase.REPLAY
	_replay_step(0.0)


func _replay_step(dt: float) -> void:
	var clip: Vector2 = tape.clip()
	replay_t += dt * tape.speed(replay_t, stage.reduced)
	if replay_t >= clip.y:
		_replay_end()
		return
	var i: int = tape.index_at(replay_t)
	if i != _replay_i:
		tape.apply(i, _replay_race)
		stage.remember(_replay_race)
		tape.apply(i + 1, _replay_race, true)
		_replay_i = i
	while _replay_event_i < tape.events.size():
		var e: Array = tape.events[_replay_event_i]
		if float(e[0]) > replay_t:
			break
		sound_fx.event(e[1], _replay_race)
		_replay_event_i += 1
	var t0: float = tape.frames[i][0]
	var t1: float = tape.frames[mini(i + 1, tape.frames.size() - 1)][0]
	var alpha := clampf((replay_t - t0) / maxf(1e-4, t1 - t0), 0.0, 1.0)
	stage.draw(_replay_race, alpha, dt, "race")
	sound_fx.update(_replay_race, dt)


func _replay_end() -> void:
	phase = Phase.CARD
	_replay_race = null
	sound_fx.reset()
	stage.remember(race)
	stage.draw(race, 1.0, 0.0)
	_release()


## The player crossed the line: the result goes to the host once, before the card, and the race
## runs on a moment so the line is seen.
func _finished() -> void:
	if phase != Phase.RACE:
		return
	var me: RefCounted = race.player()
	var best := INF
	for t: float in me.laps:
		best = minf(best, t)
	result = {"place": me.rank, "finished": me.finish > 0.0, "time": me.finish, "best_lap": best,
			"track": "floor38", "floor": 38, "n": race.riders.size(), "seed": race.seed, "again": _again,
			"bonus": int(me.stats.get("bonus", 0)), "passes": int(me.stats.get("passes", 0)), "frames": frames(),
			"mode": mode, "laps": me.laps.duplicate(), "splits": me.splits.duplicate(), "goal": goal}
	if mode == "cup":
		result["cup_config"] = race.cup_config
	if mode == "cup" and race.cup_config.rules == CupRules.V2 and me.finish > 0.0 and me.laps.size() == 3:
		_finish_cup(me, roundi(best * 1000.0))
	if _recorder != null:
		_recorder.add(me, race.time)
		result["ghost"] = _recorder.encode()
		result["ghost_was"] = ghost_t
	phase = Phase.COAST
	_coast = 0.0
	_release()
	finished.emit(result)


## The race's frames so far: {n, p50, p95, p99 (ms), draws (the most in one frame)}; the bench line the
## host logs with `--chairs-log` (a phone run reads it from the engine log).
func frames() -> Dictionary:
	var a := _frame_ms.duplicate()
	a.sort()
	if a.is_empty():
		return {"n": 0}
	var at := func(q: float) -> float: return snappedf(a[mini(a.size() - 1, int(q * a.size()))], .01)
	return {"n": a.size(), "p50": at.call(.5), "p95": at.call(.95), "p99": at.call(.99), "draws": _draws}


func _event(e: Dictionary) -> void:
	if int(e.get("slot", -1)) != 0:
		return
	match str(e["type"]):
		"bump", "hit", "flip":
			Access.buzz(25, 0.6)


## A sound cue of the view's own (the countdown, GO, the card's verdict) for the player's chair.
func _cue(type: String, extra := {}) -> void:
	var e := extra.duplicate()
	e["type"] = type
	e["slot"] = 0
	sound_fx.event(e, race)


# --- input -------------------------------------------------------------------------------------------

## Every held control off, stamped and local (screen changes, pause, focus loss).
func _release(forget_pointers := false) -> void:
	_keys.clear()
	_pad.clear()
	_sent.clear()
	if hud != null:
		hud.release(forget_pointers)
	if clock != null:
		clock.release_all()


func motion_reduced() -> bool:
	return Access.calm


func _cancel_ui() -> void:
	if menu != null:
		menu.motion.clear()
		menu.focused = ""
		menu.queue_redraw()
	if hud != null:
		hud.cancel_page_input()
	for panel: Control in [sheet, board]:
		if panel != null:
			panel.cancel_motion()
	if garage != null:
		garage.cancel_motion()
	if lobby != null:
		lobby.cancel_switch()


func _sheet_visibility() -> void:
	menu.motion.clear()
	hud.cancel_page_input()
	menu.queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if pause_on_focus and (phase == Phase.RACE or phase == Phase.COUNT):
			pause()
		_cancel_ui()
		_release(true)


const KEYS := {
	KEY_UP: "gas", KEY_W: "gas", KEY_DOWN: "brake", KEY_S: "brake", KEY_LEFT: "left", KEY_A: "left",
	KEY_RIGHT: "right", KEY_D: "right", KEY_SPACE: "drift", KEY_B: "back", KEY_SHIFT: "nitro",
	KEY_E: "item", KEY_R: "recover",
}


## The floor owns gameplay keys and pad events while its local sheets are closed.
func _input(ev: InputEvent) -> void:
	if not inside:
		return
	if ev is InputEventKey:
		var k := ev as InputEventKey
		if k.echo:
			return
		var code := k.physical_keycode if k.physical_keycode != 0 else k.keycode
		var modal := _active_sheet()
		if modal != null:
			var field := get_viewport().gui_get_focus_owner()
			if field is LineEdit and code not in [KEY_ESCAPE, KEY_TAB]:
				return
			_page_input("close" if code == KEY_ESCAPE else "", _keyboard_direction(k, code),
				code in [KEY_ENTER, KEY_SPACE], "key%d" % code, k.pressed)
			return
		if _on_page():
			var action := ""
			if phase == Phase.MENU:
				action = {KEY_ESCAPE: "leave", KEY_LEFT: "prev", KEY_A: "prev",
					KEY_RIGHT: "next", KEY_D: "next"}.get(code, "")
			elif code in [KEY_ESCAPE, KEY_P]:
				action = _page_back()
			var direction := _keyboard_direction(k, code)
			if code in [KEY_PAGEUP, KEY_PAGEDOWN] and k.pressed and phase == Phase.CARD:
				hud.scroll_results(-1 if code == KEY_PAGEUP else 1)
				get_viewport().set_input_as_handled()
			_page_input(action, direction, code in [KEY_ENTER, KEY_SPACE], "key%d" % code, k.pressed)
			return
		if k.pressed and code in [KEY_ESCAPE, KEY_P]:
			get_viewport().set_input_as_handled()
			pause()
			return
		if KEYS.has(code) and phase in [Phase.COUNT, Phase.RACE]:
			get_viewport().set_input_as_handled()
			if k.pressed:
				_use_device("keyboard")
			if device != "keyboard":
				return
			var act: String = KEYS[code]
			var was_down := bool(_keys.get(act, false))
			_keys[act] = k.pressed
			if k.pressed and not was_down and _edge_available(act):
				clock.push(act, true)
	elif ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
		_pad_input(ev)


static func _keyboard_direction(k: InputEventKey, code: int) -> int:
	if code == KEY_TAB:
		return -1 if k.shift_pressed else 1
	return int(code == KEY_DOWN) - int(code == KEY_UP)


func _use_device(next: String, pad_id := -1) -> void:
	if device == next and _pad_id == pad_id:
		return
	_release()
	device = next
	_pad_id = pad_id


func touch_input() -> void:
	_touch_available = true
	_use_device("touch")


func _joy_connection_changed(id: int, connected: bool) -> void:
	if not connected and device == "pad" and _pad_id == id:
		_use_device("touch" if _touch_available else "keyboard")


const PAD_BUTTONS := {
	JOY_BUTTON_A: "a_gas", JOY_BUTTON_B: "b_brake", JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right",
	JOY_BUTTON_RIGHT_SHOULDER: "drift", JOY_BUTTON_X: "back", JOY_BUTTON_Y: "nitro",
	JOY_BUTTON_LEFT_SHOULDER: "item", JOY_BUTTON_BACK: "recover", JOY_BUTTON_START: "pause",
}
const PAD_AXES := {
	JOY_AXIS_LEFT_X: "steer", JOY_AXIS_TRIGGER_RIGHT: "gas", JOY_AXIS_TRIGGER_LEFT: "brake",
}


func _edge_available(action: String) -> bool:
	return phase == Phase.RACE and action in Clock.EDGES and (action != "item" or not race.trial)


## Meaningful new input selects the controller. Neutral events only clear that controller's state.
func _pad_input(ev: InputEvent) -> void:
	if _on_page() or sheet_open():
		if ev is InputEventJoypadButton:
			var action := ""
			if sheet_open():
				action = "close" if ev.button_index == JOY_BUTTON_B else ""
			elif phase == Phase.MENU:
				action = {JOY_BUTTON_B: "leave", JOY_BUTTON_START: "race", JOY_BUTTON_DPAD_LEFT: "prev",
					JOY_BUTTON_DPAD_RIGHT: "next"}.get(ev.button_index, "")
			elif ev.button_index in [JOY_BUTTON_B, JOY_BUTTON_START]:
				action = _page_back()
			var direction := int(ev.button_index == JOY_BUTTON_DPAD_DOWN) - int(ev.button_index == JOY_BUTTON_DPAD_UP)
			if ev.pressed and not sheet_open() and phase == Phase.CARD and ev.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
				hud.scroll_results(-1 if ev.button_index == JOY_BUTTON_LEFT_SHOULDER else 1)
				get_viewport().set_input_as_handled()
			_page_input(action, direction, ev.button_index == JOY_BUTTON_A,
				"pad%d:%d" % [ev.device, ev.button_index], ev.pressed, ev.device)
		return
	if phase not in [Phase.COUNT, Phase.RACE]:
		return
	var act := ""
	var value := 0.0
	if ev is InputEventJoypadMotion:
		act = PAD_AXES.get(ev.axis, "")
		if act == "steer":
			value = ev.axis_value if absf(ev.axis_value) > .13 else 0.0
		elif ev.axis_value > .23:
			value = 1.0
	else:
		act = PAD_BUTTONS.get(ev.button_index, "")
		value = float(ev.pressed)
	if act.is_empty():
		return
	if value != 0.0:
		_use_device("pad", ev.device)
	if device != "pad" or ev.device != _pad_id:
		return
	get_viewport().set_input_as_handled()
	var pressed := value != 0.0 and not bool(_pad.get(act, false))
	_pad[act] = value
	if pressed:
		if act == "pause":
			pause()
		elif _edge_available(act):
			clock.push(act, true)


func _on_page() -> bool:
	return phase in [Phase.MENU, Phase.PAUSED, Phase.PROMO, Phase.CARD, Phase.REPLAY]


func _page_back() -> String:
	match phase:
		Phase.PAUSED:
			return "guide_back" if nitro_guide else "resume"
		Phase.CARD:
			return "standings" if standings else "menu"
		Phase.REPLAY:
			return "incident"
		Phase.PROMO:
			return "promo"
	return ""


func _page_input(action: String, direction: int, accept: bool, source: String, down: bool, pad_id := -1) -> void:
	if action.is_empty() and direction == 0 and not accept:
		return
	get_viewport().set_input_as_handled()
	var owner := _active_sheet()
	if owner == null:
		owner = menu if phase == Phase.MENU else hud
	var hits: Dictionary = hud.page_hits() if owner == hud else owner._hits
	if hits.is_empty():
		return
	var actions: Array = owner.focus_order() if owner.has_method("focus_order") else hits.keys()
	if down:
		_use_device("keyboard" if pad_id < 0 else "pad", pad_id)
	if direction != 0 and down and owner.motion.source.is_empty() and owner.motion.pending.is_empty():
		var i := actions.find(owner.focused)
		owner.focused = actions[posmod((0 if direction < 0 and i < 0 else i) + direction, actions.size())]
		if owner.has_method("focus_field"):
			owner.focus_field(owner.focused)
		owner.queue_redraw()
	elif down and direction == 0:
		if accept:
			action = str(owner.focused) if hits.has(owner.focused) else str(hits.keys()[0])
		if hits.has(action) and owner.motion.press(action, source):
			owner.focused = action
			owner.queue_redraw()
	elif not down:
		var released: String = owner.motion.release(source, hits.has(owner.motion.button))
		if not released.is_empty():
			owner.activate(released)


## Form 38A, Procurement or the Promotion List is up over the menu: it owns the keys and the pad's A and B,
## so they never start a Cup or leave the floor behind it.
func sheet_open() -> bool:
	return _active_sheet() != null


func _active_sheet() -> Control:
	for panel: Control in [sheet, garage, board]:
		if panel != null and panel.visible:
			return panel
	return null


## The held state from every hand this frame, stamped into the clock where it changed.
func _controls() -> void:
	var touch := device == "touch"
	var h: Dictionary = hud.held() if touch else {}
	var steer := float(h.get("steer", 0.0))
	if device == "pad":
		steer = float(_pad.get("steer", 0.0))
		if is_zero_approx(steer):
			steer = float(_pad.get("right", 0.0)) - float(_pad.get("left", 0.0))
	elif device == "keyboard":
		steer = float(int(bool(_keys.get("right", false)))) - float(int(bool(_keys.get("left", false))))
	var want := {
		"steer": steer,
		"gas": touch or bool(_keys.get("gas", false)) or bool(_pad.get("gas", false)) or bool(_pad.get("a_gas", false)),
		"brake": bool(_keys.get("brake", false)) or bool(_pad.get("brake", false)) or bool(_pad.get("b_brake", false)),
		"drift": bool(_keys.get("drift", false)) or bool(_pad.get("drift", false)) or bool(h.get("drift", false)),
		"back": bool(_keys.get("back", false)) or bool(_pad.get("back", false)) or bool(h.get("back", false)),
		"sustain": bool(_keys.get("nitro", false)) or bool(_pad.get("nitro", false)) or bool(h.get("nitro", false)),
		"coast": touch and bool(h.get("brake", false)),
	}
	for k: String in want:
		if not _sent.has(k) or _sent[k] != want[k]:
			_sent[k] = want[k]
			clock.push(k, want[k])

## A sheet over the menu or the card: "appeal" (Form 38A: the name and a colleague's code, or the code of
## the Appeal just run to send), "garage" (Procurement), "board" (the Promotion List).
func _sheet(what: String) -> void:
	match what:
		"board":
			board.show_boards(prefs.get("chair3d_laps_v2", {}), prefs.get("chair3d_laps", []),
				_my_name(), cup_level, duel, cup_bests)
		"garage":
			menu.visible = false  # Procurement takes the menu's place, the lobby's figure shows the look
			garage.open(_wallet())
		"appeal":
			var lap := {}
			if phase == Phase.CARD and race != null and race.appeal:
				lap = {"time": race.player().finish, "splits": race.player().splits.duplicate(), "goal": goal}
			sheet.show_for(str(prefs.get("chair3d_name", "")), lap, alias(), duel, not after_hours)


## Keep any lobby card that would be cut by the modal out of its backdrop.
func menu_sheet_rect() -> Rect2:
	if board.visible:
		return menu.layout.board()["sheet"]
	if sheet.visible:
		return menu.layout.appeal(false)["sheet"]
	return Rect2()


## The office alias an empty nickname rides under (nickname.js `officeAlias`), fixed per save.
func alias() -> String:
	if not prefs.has("chair3d_alias"):
		prefs["chair3d_alias"] = Appeal.office_alias(randf())
		remember.emit("chair3d_alias", prefs["chair3d_alias"])
	return str(prefs["chair3d_alias"])


## Form 38A's APPEAL NOW / SET MY TIME (appeal_sheet.gd): the nickname kept, one lap from the standing start.
func appeal_go(name: String, benchmark: Dictionary) -> void:
	if name != str(prefs.get("chair3d_name", "")) and name != alias():
		prefs["chair3d_name"] = name
		remember.emit("chair3d_name", name)
	goal = benchmark
	mode = "appeal"
	if phase == Phase.CARD:
		start(seed, true)
	else:
		_request_start(0, false)


## Form 38A's rivals switch: the cup races Two challengers (sim `duel`) or the standard field.
func set_duel(on: bool) -> void:
	if phase == Phase.MENU and not after_hours:
		duel = on
		_remember_cup()


func _remember_cup() -> void:
	var choices := {"chair3d_level": cup_level, "chair3d_duel": duel}
	prefs.merge(choices, true)
	remember_all.emit(choices)
	menu.queue_redraw()


## No Cup finished on this save yet: no lap on any board. The race explains DRIFT then (hud.gd `_drift_tip`).
var new_to_cups: bool:
	get:
		return mode == "cup" and not after_hours and (prefs.get("chair3d_laps_v2", {}) as Dictionary).values().all(
				func(board: Variant) -> bool: return (board as Array).is_empty())


static func cup_board_key(level: String, with_duel: bool) -> String:
	return "%s_%d" % [level, int(with_duel)]


static func cup_record_keys(board_key: String) -> Array:
	if board_key == "previous":
		return ["chair_gp_lap_floor38_r2", "chair_gp_floor38_r2"]
	return ["chair_gp_lap_floor38_f2_" + board_key, "chair_gp_floor38_f2_" + board_key]


## The kept "chair3d_" values as the floor may trust them (audit, #1692): each key checked by type and range,
## anything else dropped, so a damaged or hand-edited save opens the lobby with defaults instead of an error.
static func clean_prefs(raw: Variant) -> Dictionary:
	var out := {}
	if not raw is Dictionary:
		return out
	var d: Dictionary = raw
	var name: Variant = d.get("chair3d_name")
	if name is String and Appeal.nickname(name) == name:
		out["chair3d_name"] = name
	var alias_v: Variant = d.get("chair3d_alias")
	if alias_v is String and (alias_v as String).length() in range(1, 41):
		out["chair3d_alias"] = alias_v
	var radio_v: Variant = d.get("chair3d_radio")
	if (radio_v is int or radio_v is float) and int(radio_v) in range(3):
		out["chair3d_radio"] = int(radio_v)
	if d.get("chair3d_duel") is bool:
		out["chair3d_duel"] = d["chair3d_duel"]
	var bal: Variant = d.get("chair3d_balance")
	if bal is int or bal is float:
		out["chair3d_balance"] = clampi(int(bal), 0, 10000000)
	var setup: Variant = d.get("chair3d_setup")
	if setup is Dictionary:
		var kits := {}
		var kits_v: Variant = (setup as Dictionary).get("kits", {})
		if kits_v is Dictionary:
			for c: Variant in kits_v:
				var kv: Variant = (kits_v as Dictionary)[c]
				if str(c).is_valid_int() and int(str(c)) in range(6) and (kv is int or kv is float):
					kits[str(int(str(c)))] = clampi(int(kv), 0, 3)
		var owned: Array = [0, 1, 2]
		var owned_v: Variant = (setup as Dictionary).get("owned", [])
		if owned_v is Array:
			for c: Variant in owned_v:
				if (c is int or c is float) and int(c) in range(6) and not int(c) in owned:
					owned.append(int(c))
		var ch := _int_in((setup as Dictionary).get("chair"), 6, 0)
		out["chair3d_setup"] = {"id": _int_in((setup as Dictionary).get("id"), 10, DENIS),
				"chair": ch if ch in owned else 0, "kits": kits, "owned": owned}
	var level: Variant = d.get("chair3d_level")
	out["chair3d_level"] = level if level is String and level in CupRules.LEVELS else CupRules.DEFAULT_LEVEL
	var saved_wins: Variant = d.get("chair3d_wins_v2")
	var saved_boards: Variant = d.get("chair3d_laps_v2")
	var wins := {}
	var boards := {}
	for key: String in CupRules.LEVELS:
		var count: Variant = saved_wins.get(key) if saved_wins is Dictionary else null
		wins[key] = int(count) if _whole_between(count, 0, 2147483647) else 0
		for with_duel: bool in [false, true]:
			var board_key := cup_board_key(key, with_duel)
			boards[board_key] = _clean_board(saved_boards.get(board_key) if saved_boards is Dictionary else null)
	out["chair3d_wins_v2"] = wins
	out["chair3d_laps_v2"] = boards
	var laps_v: Variant = d.get("chair3d_laps")
	if laps_v is Array:
		var rows: Array = []
		for row: Variant in laps_v:
			if not row is Dictionary:
				continue
			var nm: Variant = (row as Dictionary).get("name")
			var lap: Variant = (row as Dictionary).get("lap")
			if nm is String and (nm as String).length() in range(1, 41) and _whole_between(lap, 1000, 3600000):
				rows.append({"name": nm, "lap": int(lap), "chair": _int_in((row as Dictionary).get("chair"), 6, 0)})
		rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["lap"]) < int(b["lap"]))
		out["chair3d_laps"] = rows.slice(0, BoardSheet.LIMIT)
	return out


## `v` as an int in 0..n-1, else `fallback`.
static func _int_in(v: Variant, n: int, fallback: int) -> int:
	return int(v) if (v is int or v is float) and int(v) >= 0 and int(v) < n else fallback


static func _whole_between(value: Variant, lo: int, hi: int) -> bool:
	return (value is int or value is float) and is_finite(value) \
		and value >= lo and value <= hi and value == int(value)


static func _clean_board(raw: Variant) -> Array:
	var by_name := {}
	if raw is Array:
		for row: Variant in raw:
			if not row is Dictionary:
				continue
			var name: Variant = row.get("name")
			if not name is String or name.length() not in range(1, 41) or name.strip_edges().is_empty() \
					or name.contains("\n") or name.contains("\r"):
				continue
			if not _whole_between(row.get("lap"), 1000, 3600000) or not _whole_between(row.get("chair"), 0, 5) \
					or not _whole_between(row.get("driver"), 0, 9) or not _whole_between(row.get("kit"), 0, 3):
				continue
			if not by_name.has(name) or row.lap < by_name[name].lap:
				by_name[name] = {"name": name, "lap": int(row.lap), "chair": int(row.chair),
					"driver": int(row.driver), "kit": int(row.kit)}
	return _top_rows(by_name.values())


static func _top_rows(rows: Array) -> Array:
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.name < b.name if a.lap == b.lap else a.lap < b.lap)
	return rows.slice(0, BoardSheet.LIMIT)


## The name the Promotion List knows you by: the nickname (Form 38A) or the driver.
func _my_name(driver := -1) -> String:
	var name := str(prefs.get("chair3d_name", ""))
	return name if not name.is_empty() else str(Words.employee(rider_id if driver < 0 else driver)["name"])


func _finish_cup(me: Race.Rider, lap_ms: int) -> void:
	var setup: Dictionary = race.cup_config
	var board_key := cup_board_key(setup.level, setup.duel)
	var boards: Dictionary = prefs["chair3d_laps_v2"]
	var name := _my_name(me.id)
	var previous := float(cup_bests.get(board_key, [INF, INF])[0])
	for row: Dictionary in boards[board_key]:
		if row.name == name:
			previous = float(row.lap) / 1000.0
			break
	if is_finite(previous):
		result["pb_delta_ms"] = lap_ms - roundi(previous * 1000.0)
	var kept := {}
	if _post_lap(board_key, {"name": name, "lap": lap_ms, "chair": me.chair, "driver": me.id, "kit": me.kit}):
		kept["chair3d_laps_v2"] = prefs["chair3d_laps_v2"]
	if me.rank == 1:
		var wins: Dictionary = prefs["chair3d_wins_v2"].duplicate()
		result["try_director"] = setup.level == CupRules.DEFAULT_LEVEL and wins[setup.level] == 0
		wins[setup.level] = mini(wins[setup.level] + 1, 2147483647)
		prefs["chair3d_wins_v2"] = wins
		kept["chair3d_wins_v2"] = wins
	result["keep"] = kept


## Store a faster lap for the same name. Equal times retain the earlier setup.
func _post_lap(board_key: String, entry: Dictionary) -> bool:
	if not _whole_between(entry.lap, 1000, 3600000):
		return false
	var boards: Dictionary = prefs["chair3d_laps_v2"]
	var previous: Array = boards[board_key]
	for row: Dictionary in previous:
		if row.name == entry.name and row.lap <= entry.lap:
			return false
	var rows := previous.filter(func(row: Dictionary) -> bool: return row.name != entry.name)
	rows.append(entry)
	rows = _top_rows(rows)
	if rows == previous:
		return false
	prefs["chair3d_laps_v2"] = boards.duplicate()
	prefs["chair3d_laps_v2"][board_key] = rows
	return true


## The kept setup and wallet (Procurement): {id, chair, kits {chair: kit}, owned, balance}.
func _wallet() -> Dictionary:
	var w: Dictionary = (prefs.get("chair3d_setup", {}) as Dictionary).duplicate(true)
	w["id"] = int(w.get("id", DENIS))
	w["chair"] = int(w.get("chair", 0))
	if not w.has("kits"):
		w["kits"] = {}
	var owned: Array = []
	for c: Variant in w.get("owned", Garage.data().get("owned", [0, 1, 2])):
		owned.append(int(c))
	w["owned"] = owned
	w["balance"] = int(prefs.get("chair3d_balance", 0))
	return w


## Procurement's look shown on the lobby's figure (garage.gd `inspect`).
func look_at(id: int, chair_no: int) -> void:
	if lobby != null:
		lobby.switch_seat(id, chair_no, Access.calm or "anim" in off)


## Procurement's EQUIP / BUY & EQUIP (allocation.js `equip`): one coherent record, the cost paid from the
## race bonus balance; the menu's tag and the next cup race use it.
func equip(id: int, chair_no: int, kit_no: int, cost: int) -> void:
	var w := _wallet()
	var balance := int(w["balance"]) - cost
	if balance < 0:
		return
	var owned: Array = w["owned"]
	if not chair_no in owned:
		owned.append(chair_no)
	(w["kits"] as Dictionary)[str(chair_no)] = kit_no
	var setup := {"id": id, "chair": chair_no, "kits": w["kits"], "owned": owned}
	if cost > 0 and buy_chair.is_valid() and not bool(buy_chair.call(setup, balance)):
		if garage != null:
			garage.show()
		return
	prefs["chair3d_setup"] = setup
	if cost > 0:
		prefs["chair3d_balance"] = balance
	else:
		remember.emit("chair3d_setup", setup)
	rider_id = id
	chair = chair_no
	kit = kit_no
	if menu != null and not menu.visible:
		sheet_closed()
	if lobby != null:
		lobby.switch_seat(rider_id, chair, Access.calm or "anim" in off)
	if menu != null:
		menu.rider_id = rider_id
		menu.queue_redraw()


## Procurement's TEST DRIVE: 18 s alone with the look (cup handling, the web game's seed), then back.
func test_drive(id: int, chair_no: int, kit_no: int) -> void:
	_testing = {"id": id, "chair": chair_no, "kit": kit_no}
	mode = "test"
	_request_start(0, false)


## The test drive's end (its 18 s, or LEAVE from its pause): back to the menu with Procurement open on it.
func _end_test() -> void:
	mode = "cup"
	var look := _testing
	open()
	_testing = {}
	_sheet("garage")
	if not look.is_empty():
		garage.look = look.duplicate()
		garage.pinned = look.duplicate()
		garage._show()


func sheet_closed() -> void:
	if menu != null and phase == Phase.MENU:
		menu.visible = true
		menu.motion.enter()
		menu.queue_redraw()


## The touch HUD's edge buttons (item, recover, nitro) arrive here as presses.
func press(what: String) -> void:
	if phase == Phase.MENU:
		if sheet_open():
			return
		if menu.art_failed:
			if what == "leave":
				leave()
			elif what in ["retry", "race"]:
				SharedArt.retry_failed()
				_load_started_usec = Time.get_ticks_usec()
				_loading = true
				menu.loading = 0.0
				menu.art_failed = false
				menu.queue_redraw()
			return
		if (_launch_frames > 0 and what != "leave") or (_loading and what not in ["race", "trial", "leave"]):
			return
		if not after_hours and what in CupRules.LEVELS and what != cup_level:
			cup_level = what
			_remember_cup()
			return
		match what:
			"race":
				mode = "trial" if after_hours else "cup"
				_request_start(0, false)
			"trial":
				mode = "trial"
				_request_start(0, false)
			"appeal", "garage", "board":
				_sheet(what)
			"leave":
				leave()
			"prev", "next":
				# The tag's arrows cycle the driver: Procurement's Driver tab in one step (allocation.js `cycle`).
				equip(posmod(rider_id + (1 if what == "next" else -1), 10), chair, kit, 0)
		return
	if what == "promo":
		end_promotion()
		return
	if what == "menu":
		if phase == Phase.CARD:
			open()
		return
	if what == "incident" and phase == Phase.CARD:
		_replay_start()
		return
	if what in ["incident", "menu"] and phase == Phase.REPLAY:
		_replay_end()
		return
	if what == "standings" and phase == Phase.CARD:
		standings = not standings
		hud.page_changed()
		return
	if what == "restart" and phase == Phase.PAUSED:
		_restarting = true
		start(seed, true)  # ui.js `restart`: the same race again (its slot stays the one taken at the first GO)
		_restarting = false
		return
	if what in ["guide", "guide_back"] and phase == Phase.PAUSED:
		nitro_guide = what == "guide"
		hud.page_changed()
		return
	if what == "station" and phase == Phase.PAUSED and sound_fx != null:
		sound_fx.radio = posmod(int(sound_fx.radio) + 1, 3)
		prefs["chair3d_radio"] = sound_fx.radio
		remember.emit("chair3d_radio", sound_fx.radio)
		hud.queue_redraw()
		return
	if what == "skip":
		if stage != null:
			stage.skip_intro = true
		return
	if _edge_available(what):
		clock.push(what, true)
	elif what == "pause":
		if phase == Phase.PAUSED:
			resume()
		else:
			pause()
	elif what == "resume":
		resume()
	elif what == "leave" and mode == "test":
		_end_test()
	elif what == "leave":
		leave()
	elif what == "again":
		again()
	elif what == "copy" and phase == Phase.CARD and race != null and race.appeal:
		_sheet("appeal")


func pl(p: String, e: String) -> String:
	return Lang.pick(p, e)
