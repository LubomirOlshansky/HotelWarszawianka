extends SceneTree
## Capture Circle Back to PNG with a pinned pilot and seed. The bare stage takes simulation seconds in --at.
## With --view, --at takes elapsed frame time from the ready menu or the start of the countdown.
##   godot --path game --fixed-fps 60 --quit-after 72000 --script res://tools/shot_chair3d.gd -- --nosave --view --anchor=menu_ready --out=DIR
## --anchor=loading|menu_ready|count|go|promo|card|replay selects one view phase instead of --at=0,2.5,9.
## --menu defaults to menu_ready and keeps the lobby up. --sheet=appeal|garage|board opens after art is drawn.
## --code=CB1-… fills Form 38A. --laps supplies board rows. --lang=pl|en and --touch select the presentation.
## --pilot=fast|drift|ordinary and --seed=N default to fast and 1. --timeout=SECONDS defaults to 180 wall seconds.
## --mode=cup|trial|appeal selects the race. --ghost=FILE and --save-ghost=FILE read and write trial ghost bytes.
## --clean and --hold style and hold the cards. --promo jumps to promotion at GO. --standings opens the card's
## sheet. --pause and --incident select the pause sheet and replay in wall-time captures.

const Race := preload("res://scripts/chair3d/race.gd")
const Pilots := preload("res://scripts/chair3d/pilots.gd")
const Stage := preload("res://scripts/chair3d/stage.gd")
const Floor := preload("res://scripts/chair3d/floor.gd")
const Tiers := preload("res://scripts/tiers.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")

const ANCHORS := ["loading", "menu_ready", "count", "go", "promo", "card", "replay"]

var _args: PackedStringArray = OS.get_cmdline_user_args()
var _race: Race
var _pilot: Pilots
var _stage: Stage
var _floor: Floor
var _times: Array[float] = [0.0]
var _anchor := ""
var _sheet := ""
var _menu_only := false
var _out := ""
var _seed := 1
var _policy := "fast"
var _deadline_usec := 0
var _checked_art := false
var _tick := 0
var _next := 0
var _drawn := 0
var _draw_from := -1
var _menu_frames_from := -1
var _clock := 0.0
var _view_ready := false
var _incident_requested := false


func _initialize() -> void:
	call_deferred("_setup")


func _finalize() -> void:
	if _deadline_usec > 0:
		_fail("engine quit before all requested shots were written")


func _setup() -> void:
	if not _parse():
		_fail("invalid flags (see shot_chair3d.gd usage)")
		return
	if DirAccess.make_dir_recursive_absolute(_out) != OK:
		_fail("could not create output directory")
		return
	RenderingServer.frame_post_draw.connect(func() -> void: _drawn += 1)
	if "--view" in _args:
		_floor = Floor.new()
		_floor.pause_on_focus = false
		_floor.mode = _value("--mode", "cup")
		_floor.hold_card = not _anchor.is_empty() or "--hold" in _args
		_floor.clean = "--clean" in _args
		if not _value("--tier").is_empty():
			_floor.forced_tier = Tiers.parse(_value("--tier"))
		_floor.prefs["chair3d_alias"] = "Lunch Fairy"
		if "--laps" in _args:
			var rows: Array[Dictionary] = []
			for i in 14:
				var names: Array[String] = ["Denis Litvinov", "Kolega z HR", "Lunch Fairy", "Bea Costa"]
				rows.append({"name": names[i % 4] + ("" if i < 4 else " %d" % i),
					"lap": 16000 + i * 377, "chair": i % 6, "driver": i % 10, "kit": 0})
			_floor.prefs["chair3d_laps_v2"] = {"specialist_0": rows}
		var ghost_path := _value("--ghost")
		if not ghost_path.is_empty():
			_floor.ghost = FileAccess.get_file_as_bytes(ghost_path)
		var save_ghost := _value("--save-ghost")
		if not save_ghost.is_empty():
			_floor.finished.connect(func(result: Dictionary) -> void: _write_ghost(save_ghost, result))
		root.add_child(_floor)
		_floor.open()
		if _anchor == "loading":
			if not _floor._loading or _floor.menu.loading < 0.0:
				_fail("missed the loading menu")
				return
			_floor.set_process(false)  # Hold the initial progress display for the loading shot.
	else:
		SharedArt.request_all()


func _parse() -> bool:
	_out = _value("--out")
	if _out.is_absolute_path():
		_out = ProjectSettings.globalize_path(_out)
	elif not _out.is_empty():
		_out = DirAccess.open(".").get_current_dir().path_join(_out)
	_anchor = _value("--anchor")
	_sheet = _value("--sheet")
	_menu_only = "--menu" in _args or _anchor in ["menu_ready", "loading"]
	var at := _value("--at")
	if _menu_only and _anchor.is_empty() and at.is_empty():
		_anchor = "menu_ready"
	var seed_text := _value("--seed", "1")
	var timeout := _value("--timeout", "180")
	_policy = _value("--pilot", "fast")
	if _out.is_empty() or not seed_text.is_valid_int() or int(seed_text) <= 0 or int(seed_text) > 0xffffffff \
			or not timeout.is_valid_float() or not is_finite(float(timeout)) or float(timeout) <= 0.0 \
			or not _policy in ["fast", "drift", "ordinary"]:
		return false
	_seed = int(seed_text)
	_deadline_usec = Time.get_ticks_usec() + roundi(float(timeout) * 1000000.0)
	if not _anchor.is_empty() and (not _anchor in ANCHORS or not "--view" in _args or not at.is_empty()):
		return false
	if _menu_only and not _anchor in ["", "loading", "menu_ready"]:
		return false
	if not _sheet.is_empty() and (not _menu_only or _anchor == "loading" or not _sheet in ["appeal", "garage", "board"]):
		return false
	if not _value("--code").is_empty() and _sheet != "appeal":
		return false
	if not _value("--mode", "cup") in ["cup", "trial", "appeal"]:
		return false
	if "--promo" in _args and _anchor in ["go", "card", "replay"]:
		return false
	if not _anchor.is_empty() and "--pause" in _args:
		return false
	if not at.is_empty():
		_times.clear()
		for part: String in at.split(","):
			if not part.is_valid_float() or not is_finite(float(part)) or float(part) < 0.0:
				return false
			if not _times.is_empty() and float(part) <= _times[-1]:
				return false
			_times.append(float(part))
	var lang := _value("--lang")
	if not lang.is_empty():
		preload("res://scripts/lang.gd").set_code(lang)
	return true


func _value(flag: String, fallback := "") -> String:
	for arg: String in _args:
		if arg.begins_with(flag + "="):
			return arg.trim_prefix(flag + "=")
	return fallback


func _process(dt: float) -> bool:
	if _deadline_usec == 0:
		return false
	if Time.get_ticks_usec() >= _deadline_usec:
		return _fail("timed out waiting for %s" % (_anchor if not _anchor.is_empty() else str(_times[_next])))
	if _anchor != "loading" and not _checked_art:
		if _floor == null:
			SharedArt.poll()
		if not SharedArt.ready():
			return false
		for part: String in SharedArt.FILES:
			if SharedArt.scene(part) == null:
				return _fail("missing art: %s" % part)
		_checked_art = true
	if _floor == null:
		return _bare_frame()
	if _anchor == "loading":
		return _save("loading") if _drawn >= 2 else false
	if not _view_ready:
		if not _prepare_view():
			return false
	else:
		_clock += dt
	if not _anchor.is_empty():
		return _phase_frame()
	return _wall_frame()


## Require the actual lobby camera and two completed renders before opening a sheet or starting the race.
func _prepare_view() -> bool:
	if _floor._loading or _floor.lobby == null or _floor._vp.get_camera_3d() != _floor.lobby.camera:
		_menu_frames_from = -1
		return false
	if _menu_frames_from < 0:
		_menu_frames_from = _drawn
	if _drawn - _menu_frames_from < 2:
		return false
	if not _sheet.is_empty():
		_floor.press(_sheet)
		if _sheet == "appeal" and not _value("--code").is_empty():
			_floor.sheet._code.text = _value("--code")
	if not _menu_only:
		_floor.auto = _policy
		_floor.start(_seed)
	if "--touch" in _args:
		_floor.device = "touch"
	if _anchor.is_empty():
		_draw_from = _drawn
	elif _anchor == "menu_ready" and _sheet.is_empty():
		_draw_from = _menu_frames_from
	_view_ready = true
	return true


## Select the requested state and wait for two draws of that state, including after opening a sheet.
func _phase_frame() -> bool:
	var phase := _floor.phase
	if "--promo" in _args and _anchor == "promo" and phase == Floor.Phase.RACE:
		_floor._promote()
		return false
	if _anchor in ["card", "replay"] and phase == Floor.Phase.PROMO:
		_floor.end_promotion()
		return false
	if phase == Floor.Phase.CARD and _anchor == "replay" and not _incident_requested:
		_incident_requested = true
		_floor.press("incident")
		if _floor.phase != Floor.Phase.REPLAY:
			return _fail("missed replay: the card has no incident")
		return false
	if phase == Floor.Phase.CARD and _anchor == "card" and "--standings" in _args and not _floor.standings:
		_floor.press("standings")
		return false
	var matched := false
	var missed := false
	match _anchor:
		"menu_ready":
			# Wait for the card's entry motion to settle so the still shows the resting lobby.
			var m: RefCounted = _floor.menu.get("motion") if _floor.menu != null else null
			if phase == Floor.Phase.MENU and m != null and float(m.get("card_t")) < preload("res://scripts/chair3d/motion.gd").ENTRY:
				_draw_from = _drawn
				return false
			matched = phase == Floor.Phase.MENU
		"count":
			matched = phase == Floor.Phase.COUNT
			missed = phase != Floor.Phase.MENU and not matched
		"go":
			matched = phase == Floor.Phase.RACE and _floor.race.time < 0.6
			missed = phase not in [Floor.Phase.MENU, Floor.Phase.COUNT] and not matched
		"promo":
			matched = phase == Floor.Phase.PROMO
		"card":
			# Same as the lobby: shoot the card at rest, after its entry motion.
			var cm: RefCounted = _floor.hud.get("motion") if _floor.hud != null else null
			if phase == Floor.Phase.CARD and cm != null and float(cm.get("card_t")) < preload("res://scripts/chair3d/motion.gd").ENTRY:
				_draw_from = _drawn
				return false
			matched = phase == Floor.Phase.CARD
		"replay":
			matched = phase == Floor.Phase.REPLAY
	if not matched:
		if missed or _draw_from >= 0:
			return _fail("missed capture anchor %s" % _anchor)
		return false
	if _draw_from < 0:
		_draw_from = _drawn
	return _save(_anchor) if _drawn - _draw_from >= 2 else false


func _wall_frame() -> bool:
	var goal := _times[_next]
	if "--promo" in _args and _floor.phase == Floor.Phase.RACE:
		_floor._promote()
		_draw_from = _drawn
		return false
	if "--pause" in _args and _floor.phase == Floor.Phase.RACE and _clock + .2 >= goal:
		_floor.pause()
		_draw_from = _drawn
		return false
	if _floor.phase == Floor.Phase.CARD:
		if "--standings" in _args and not _floor.standings:
			_floor.press("standings")
			_draw_from = _drawn
			return false
		if "--incident" in _args and not _incident_requested:
			_incident_requested = true
			_floor.press("incident")
			if _floor.phase != Floor.Phase.REPLAY:
				return _fail("the card has no incident")
			_draw_from = _drawn
			return false
	if _clock + 1e-6 < goal:
		return false
	if _drawn - _draw_from < 2:
		return false
	if ("--pause" in _args and _floor.phase != Floor.Phase.PAUSED) \
			or ("--standings" in _args and (_floor.phase != Floor.Phase.CARD or not _floor.standings)) \
			or ("--incident" in _args and _floor.phase != Floor.Phase.REPLAY) \
			or ("--promo" in _args and _floor.phase != Floor.Phase.PROMO):
		return _fail("missed the requested state at %.2f s" % goal)
	return _save("%05.2f" % goal)


func _bare_frame() -> bool:
	if _stage == null:
		_race = Race.new({"id": Floor.DENIS, "chair": 0, "kit": 0, "seed": _seed})
		_pilot = Pilots.new(_policy)
		_stage = Stage.new()
		root.add_child(_stage)
		_stage.build(_race)
	var goal := roundi(_times[_next] / Race.TICK)
	if _draw_from < 0:
		while _tick < goal and not _race.done:
			_stage.remember(_race)
			_race.step(Race.TICK, _pilot.command(_race, _tick))
			_tick += 1
		if _tick < goal:
			return _fail("race finished before %.2f s" % _times[_next])
		_race.events.clear()
		_draw_from = _drawn
	_stage.draw(_race, 1.0, 1.0 / 60.0)
	return _save("%05.2f" % _times[_next]) if _drawn - _draw_from >= 8 else false


func _save(label: String) -> bool:
	var img := root.get_texture().get_image()
	var path := _out.path_join("%s_%s.png" % ["view" if _floor != null else "godot", label])
	if img == null or img.is_empty() or img.save_png(path) != OK:
		return _fail("could not write %s" % path)
	print("shot_chair3d: ", path)
	_next += 1
	if _floor == null:
		_draw_from = -1
	if _anchor.is_empty() and _next < _times.size():
		return false
	_deadline_usec = 0
	print("shot_chair3d: OK")
	quit(0)
	return true


func _write_ghost(path: String, result: Dictionary) -> void:
	var bytes: PackedByteArray = result.get("ghost", PackedByteArray())
	var file := FileAccess.open(path, FileAccess.WRITE) if not bytes.is_empty() else null
	if file == null or not file.store_buffer(bytes):
		_fail("could not write ghost %s" % path)


func _fail(reason: String) -> bool:
	_deadline_usec = 0
	printerr("shot_chair3d: FAIL ", reason)
	quit(1)
	return true
