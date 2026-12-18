extends SceneTree
## Circle Back's floor 38 against the host's contracts (docs/design/chair3d-spec.md §10, chair_race.gd):
## - the gate: floor 38 is offered only with the setting on and the graphics level at High or above, so
##   Low and Medium phones keep the pixel race (`offers_3d`), and the host never preloads the 3D floor
##   (only `_make_floor3d` loads it, after the gate);
## - one whole visit from the lobby menu with a test pilot: `started` once at GO, `finished` once, before
##   the card and with a finished result, back to the menu, then `closed` once; the menu never pays;
## - the packed art stays under ART_BUDGET_MB;
## - the rider rig composes each employee on each chair with every joint it poses.
## Usage: godot --headless --path game --fixed-fps 60 --script res://tools/check_chair3d_flow.gd -- --nosave

const Floor := preload("res://scripts/chair3d/floor.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")
const Tiers := preload("res://scripts/tiers.gd")
const LIMIT_S := 150.0
## Circle Back's packed art (res://art/chair3d), all files: about 8 MB since the download diet.
const ART_BUDGET_MB := 10

var _fails: Array[String] = []
var _floor: CanvasLayer
var _t := 0.0
var _started := 0
var _finished := 0
var _closed := 0
var _phase_at_finish := -1
var _result: Dictionary = {}
var _saw_menu_after := false


func _initialize() -> void:
	preload("res://tools/fakes.gd").require_fixed_fps(self, "check_chair3d_flow")


func _init() -> void:
	_gate()
	_compose()
	_floor = Floor.new()
	_floor.auto = "fast"
	_floor.pause_on_focus = false
	root.add_child(_floor)
	_floor.started.connect(func(_again: bool) -> void: _started += 1)
	_floor.finished.connect(func(r: Dictionary) -> void:
		_finished += 1
		_result = r
		_phase_at_finish = _floor.phase)
	_floor.closed.connect(func() -> void: _closed += 1)
	_floor.open()
	if _floor.phase != Floor.Phase.MENU:
		_fails.append("open() did not show the lobby menu")


func _gate() -> void:
	for level in [Tiers.LOW, Tiers.MEDIUM]:
		if ChairRace.offers_3d(true, level):
			_fails.append("floor 38 offered at %s: weak phones must keep the pixel race" % Tiers.NAMES[level])
	for level in [Tiers.HIGH, Tiers.ULTRA]:
		if not ChairRace.offers_3d(true, level):
			_fails.append("floor 38 not offered at %s" % Tiers.NAMES[level])
	if ChairRace.offers_3d(false, Tiers.ULTRA):
		_fails.append("floor 38 offered with the setting off")
	# The level is read when the panel opens, not at the join: a phone Auto drops to Low after the join
	# offers floor 45 only (audit, PR 1671).
	var level := [Tiers.HIGH]
	var quality := func() -> int: return level[0]
	var st := {"chairs_3d": true}
	if not ChairRace.floors_now(st, quality):
		_fails.append("floor 38 not offered at High with the setting on")
	for low in [Tiers.LOW, Tiers.MEDIUM]:
		level[0] = low
		if ChairRace.floors_now(st, quality):
			_fails.append("floor 38 still offered after the level dropped to %s: the gate must be read when the panel opens" % Tiers.NAMES[low])
	level[0] = Tiers.ULTRA
	st["chairs_3d"] = false
	if ChairRace.floors_now(st, quality):
		_fails.append("floor 38 offered with the setting switched off after the join")
	# The download (F 2026-12-18: the original is 2.4 MB): the packed art stays small, repeated pieces once.
	var bytes := 0
	for f in DirAccess.get_files_at("res://art/chair3d"):
		if f.ends_with(".scn"):
			bytes += FileAccess.get_file_as_bytes("res://art/chair3d/" + f).size()
	if bytes > ART_BUDGET_MB * 1024 * 1024:
		_fails.append("the packed art is %.1f MB, over %d MB: keep repeated pieces as placements (shared_art.gd)" % [bytes / 1048576.0, ART_BUDGET_MB])
	var src := FileAccess.get_file_as_string("res://scripts/chair_race.gd")
	if src.contains("preload(\"res://scripts/chair3d") or src.contains("preload(\"res://art/chair3d"):
		_fails.append("chair_race.gd preloads the 3D floor: it must load only after the gate")


func _compose() -> void:
	for id in 10:
		for chair in [0, 1, 2, 3, 4, 5]:
			if id != 8 and id != chair and chair != 0:
				continue  # every employee on the stock chair, every chair under someone
			var n := RiderRig.compose(id, chair)
			var rig := RiderRig.new()
			rig.setup(n, id, chair)
			var missing: Array[String] = []
			for what in ["body", "seat", "torso", "head", "proxy"]:
				if rig.get(what) == null:
					missing.append(what)
			if rig.pivots.has(null) or rig.pivots.size() != 5:
				missing.append("casters")
			if not rig._cloth_on:
				missing.append("cloth")
			if not missing.is_empty():
				_fails.append("employee %d on chair %d lacks %s" % [id, chair, ", ".join(missing)])
			n.free()


func _process(dt: float) -> bool:
	_t += dt
	if _floor.phase == Floor.Phase.MENU and _finished > 0:
		_saw_menu_after = true
	if _closed > 0 or _t > LIMIT_S:
		_finish()
		return true
	return false


func _finish() -> void:
	if _t > LIMIT_S:
		_fails.append("the visit did not end within %d s (phase %d)" % [int(LIMIT_S), _floor.phase])
	if _started != 1:
		_fails.append("started fired %d times (once at GO)" % _started)
	if _finished != 1:
		_fails.append("finished fired %d times (once per race)" % _finished)
	elif not bool(_result.get("finished", false)) or int(_result.get("place", 0)) < 1:
		_fails.append("the result is not a finished race: %s" % _result)
	if _phase_at_finish != Floor.Phase.COAST:
		_fails.append("finished fired in phase %d, not before the card" % _phase_at_finish)
	if not _saw_menu_after:
		_fails.append("the card did not return to the lobby menu")
	if _closed != 1:
		_fails.append("closed fired %d times" % _closed)
	if _fails.is_empty():
		print("check_chair3d_flow: OK (visit %.1f s, P%d %.3f s)" % [_t, int(_result.get("place", 0)), float(_result.get("time", 0.0))])
		quit(0)
	else:
		for f in _fails:
			print("check_chair3d_flow: FAIL ", f)
		quit(1)
