extends SceneTree
## Circle Back's floor 38 against the host's contracts (docs/design/chair3d-spec.md §10, chair_race.gd):
## - the gate: floor 38 is offered only with the setting on and the graphics level at High or above, so
##   Low and Medium phones keep the pixel race (`offers_3d`), and the host never preloads the 3D floor
##   (only `_make_floor3d` loads it, after the gate);
## - one whole visit from the lobby menu with a test pilot: `started` once at GO, `finished` once, before
##   the card and with a finished result, back to the menu, then `closed` once; the menu never pays;
## - the packed art stays under ART_BUDGET_MB;
## - the art loads on worker threads, never on the main thread (Godot 4.7.2's shader-compile deadlock, the A56
##   freeze, shared_art.gd `request_all`): the lobby waits for it, nothing is loaded on the main thread, and the
##   skyline is packed with fog off (a switch at run time would make new shaders on the main thread);
## - the sleeves never use a dynamic vertex buffer;
## - the rider rig composes each employee on each chair with every joint it poses;
## - the web game's solo modes (floor.gd `mode`), each a visit of its own after the cup: a Time Trial alone
##   records the ghost of the run (ghost.gd, about HZ samples a second, the decoded run ends at the line),
##   a second Time Trial races that ghost (the see-through rider is drawn) and an Appeal runs one lap with
##   its three sector splits; the CB1 code reads a code the web game made and round-trips our own;
## - the Promotion List (board_sheet.gd): a finished cup's best lap is posted, one fastest row per name;
## - Procurement (garage.gd): a locked chair is bought only after CONFIRM and only with enough credits, the
##   balance and the owned chairs are kept, the measured ratings table is whole; the test drive races the look
##   and ends back in Procurement; Form 38A turns a colleague's code into the Appeal's benchmark.
## Usage: godot --headless --path game --fixed-fps 60 --script res://tools/check_chair3d_flow.gd -- --nosave

const Floor := preload("res://scripts/chair3d/floor.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")
const Tiers := preload("res://scripts/tiers.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const Ghost := preload("res://scripts/chair3d/ghost.gd")
const Appeal := preload("res://scripts/chair3d/appeal.gd")
const Garage := preload("res://scripts/chair3d/garage.gd")
const Hud := preload("res://scripts/chair3d/hud.gd")
const Menu := preload("res://scripts/chair3d/menu.gd")
const Race := preload("res://scripts/chair3d/race.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Words := preload("res://scripts/chair3d/words.gd")
## The visits, one after another: the cup, then the solo modes.
const VISITS := ["cup", "trial", "trial", "appeal"]
## A CB1 code the web game's `codeFor` makes for ["Zażółć Ja", 20000, 5000, 10000, 12000] (UTF-8 JSON, base64url).
const WEB_CODE := "CB1-WyJaYcW8w7PFgsSHIEphIiwyMDAwMCw1MDAwLDEwMDAwLDEyMDAwXQ"
const LIMIT_S := 400.0
## Circle Back's packed art (res://art/chair3d), all files: about 8 MB since the download diet.
const ART_BUDGET_MB := 10

var _fails: Array[String] = []
var _floor: CanvasLayer
var _t := 0.0
var _started := 0
## The cup's pause Restart was pressed once, 4 s into the race (audit, #1699).
var _restarted := false
var _finished := 0
var _closed := 0
var _phase_at_finish := -1
var _result: Dictionary = {}
var _composed := false
var _saw_menu_after := false
var _visit := 0
var _results: Array = []
var _ghost_seen := false
## View incident on the cup's card: asked once, then how far the replay played and how it moved.
var _replay_asked := false
var _replay_clip := Vector2.ZERO
var _replay_last := -1.0
var _replay_moved := false
var _replay_s0 := -1.0


## Set once the visits are over: _finish waits a few frames (the floor freed) before it quits.
var _finishing := false


class MenuReceiver extends Node:
	var actions: Array[String] = []

	func pl(_polish: String, english: String) -> String:
		return english

	func press(action: String) -> void:
		actions.append(action)


func _initialize() -> void:
	preload("res://tools/fakes.gd").require_fixed_fps(self, "check_chair3d_flow")
	_round_one_ui.call_deferred()


func _init() -> void:
	_gate()
	_floor = Floor.new()
	_floor.auto = "fast"
	_floor.pause_on_focus = false
	root.add_child(_floor)
	# Every `started` counts, a Restart's too: the host takes a paid Cup slot on each, so the pause's
	# Restart 4 s after GO (_restart) must emit none (build 21 review E2: it booked a second slot).
	_floor.started.connect(func(_again: bool) -> void: _started += 1)
	_floor.finished.connect(func(r: Dictionary) -> void:
		_finished += 1
		_result = r
		_phase_at_finish = _floor.phase)
	_floor.closed.connect(func() -> void: _closed += 1)
	_floor.open()
	if _floor.phase != Floor.Phase.MENU:
		_fails.append("open() did not show the lobby menu")
	if SharedArt.ready() or _floor.menu.loading < 0.0 or _floor.lobby != null:
		_fails.append("open() built the lobby before its art loaded on worker threads")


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


## The baked office reads its prototypes on the CPU (SurfaceTool.append_from read each one back from the
## GPU per placement: 69 s on the A56) and lights its faces from the right side: a vertex normal facing away
## from its triangle shows a wrongly turned normal (the plain basis on a scaled box, 2026-12-18).
func _baked() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/chair3d/shared_art.gd")
	if src.contains(".append_from("):
		_fails.append("shared_art.gd bakes with SurfaceTool.append_from: a GPU read-back per placement")
	for part in ["floor", "office"]:
		var node: Node = SharedArt.scene(part).instantiate()
		SharedArt.bake(node)
		var tris := 0
		var away := 0
		for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			if m.mesh == null or m.mesh.get_surface_count() == 0 or str(node.get_path_to(m)).contains("protos"):
				continue
			var a := m.mesh.surface_get_arrays(0)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var nrm: Variant = a[Mesh.ARRAY_NORMAL]
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			if not nrm is PackedVector3Array or idx.is_empty():
				continue
			for k in range(0, idx.size() - 2, 3):
				var face := (v[idx[k + 1]] - v[idx[k]]).cross(v[idx[k + 2]] - v[idx[k]])
				if face.length_squared() < 1e-10:
					continue
				tris += 1
				var nv: Vector3 = nrm[idx[k]] + nrm[idx[k + 1]] + nrm[idx[k + 2]]
				if absf(face.normalized().dot(nv.normalized())) < 0.5:
					away += 1
		node.free()
		if tris == 0 or away * 200 > tris:
			_fails.append("%s: %d of %d baked triangles have normals off their face (over 0.5 %%)" % [part, away, tris])


## The skyline's materials keep the fog off as packed (pack_chair3d_art.gd `fogless`).
func _fogless() -> void:
	var city: Node = SharedArt.scene("city").instantiate()
	var on := 0
	for m: MeshInstance3D in city.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var mat := m.mesh.surface_get_material(i) as BaseMaterial3D
			if mat != null and not mat.disable_fog:
				on += 1
	city.free()
	if on > 0:
		_fails.append("%d skyline materials have fog on: pack them with pack_chair3d_art.gd `fogless`" % on)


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
			# The A56 froze on a dynamic vertex buffer (2026-12-18): the sleeves use a plain one,
			# and their packed normals come from the CPU, never read back from the GPU.
			if rig._cloth_on and (rig._mesh.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE) != 0:
				missing.append("a plain sleeve buffer (it is dynamic)")
			if rig._cloth_on and not rig._gpu_ready:
				missing.append("CPU-packed sleeve normals")
			if not missing.is_empty():
				_fails.append("employee %d on chair %d lacks %s" % [id, chair, ", ".join(missing)])
			n.free()


func _process(dt: float) -> bool:
	_t += dt
	if not _composed and SharedArt.ready():
		_composed = true
		_compose()
		_fogless()
		_baked()
	if _finishing:
		return false
	if _floor.phase == Floor.Phase.MENU and _finished > 0:
		_saw_menu_after = true
	_replay()
	if not _restarted and _visit == 0 and _floor.phase == Floor.Phase.RACE and _floor.race != null and _floor.race.time > 4.0:
		_round_one_items()
		_restart()
	if _floor.stage != null and _floor.stage.get("_ghost_rider") != null and _floor.stage._ghost_rider.visible:
		_ghost_seen = true
	if _closed > _visit and _visit + 1 < VISITS.size():
		_results.append(_result)
		_visit += 1
		_floor.mode = VISITS[_visit]
		if _visit == 2:  # the second trial races the first one's ghost
			_floor.ghost = _results[1].get("ghost", PackedByteArray())
			_floor.ghost_t = float(_results[1].get("time", INF))
		_floor.open()
		return false
	if (_closed >= VISITS.size() or _t > LIMIT_S) and not _finishing:
		_finishing = true
		_finish()
	return false


## Click each visible menu action through the viewport, including both entry points for trial and board.
func _menu_clicks(vp: SubViewport, safe: Rect2) -> Array[String]:
	var receiver := MenuReceiver.new()
	var menu := Menu.new()
	menu.view = receiver
	menu.after_hours = true
	menu.size = Vector2(vp.size)
	vp.add_child(receiver)
	vp.add_child(menu)
	await process_frame
	await process_frame
	var k := safe.size.y / 390.0
	var misses: Array[String] = []
	var buttons := [["trial", safe.position + Vector2(140, 215) * k], ["trial", safe.position + Vector2(87, 257) * k],
		["appeal", safe.position + Vector2(198, 257) * k], ["garage", safe.position + Vector2(87, 289) * k],
		["board", safe.position + Vector2(198, 289) * k], ["board", Vector2(safe.end.x - 104 * k, safe.position.y + 45 * k)],
		["leave", safe.position + Vector2(140, 327) * k],
		["prev", Vector2(safe.position.x + safe.size.x * .62 - 79 * k, safe.end.y - 34 * k)],
		["next", Vector2(safe.position.x + safe.size.x * .62 + 79 * k, safe.end.y - 34 * k)]]
	for button: Array in buttons:
		receiver.actions.clear()
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = button[1]
		ev.pressed = true
		vp.push_input(ev, true)
		ev = ev.duplicate() as InputEventMouseButton
		ev.pressed = false
		vp.push_input(ev, true)
		if receiver.actions != [button[0]]:
			misses.append("%s at %s (%s)" % [button[0], button[1], receiver.actions])
	menu.free()
	receiver.free()
	return misses


## Draw the touch HUD at the iPhone 12 reference size and verify the live hit regions.
func _round_one_ui() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(844, 390)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var misses := await _menu_clicks(vp, Rect2(Vector2.ZERO, Vector2(vp.size)))
	if not misses.is_empty():
		_fails.append("CB04 menu pointer misses: %s" % str(misses))
	vp.size = Vector2i(2532, 1170)
	var safe: Rect2 = ScreenPoints.measure(Vector2(vp.size))["safe"]
	misses = await _menu_clicks(vp, safe)
	var view := Floor.new()
	view.race = Race.new({"id": 8, "seed": 2008})
	view.phase = Floor.Phase.RACE
	view.device = "touch"
	var hud := Hud.new()
	hud.view = view
	hud.size = Vector2(vp.size)
	vp.add_child(hud)
	await process_frame
	await process_frame
	for pad: String in ["pause", "stick", "back", "item_card", "nitro", "brake", "drift", "item", "recover"]:
		if not hud._pads.has(pad) or not safe.encloses(hud._pads[pad]):
			misses.append("HUD " + pad)
	if not misses.is_empty():
		_fails.append("CB05 iPhone safe-area controls: %s" % str(misses))
	var race: Race = view.race
	var me := race.player()
	for rider: Race.Rider in race.riders:
		rider.s = 30.0 if rider.slot == 0 else (32.0 if rider.slot == 1 else 60.0)
		rider.x = 0.0
	me.item = 4
	race._use(me)
	if hud.status_note(race, me) != Words.w("note_hr_file") % "June Bell":
		_fails.append("CB02 lock on June shows %s" % hud.status_note(race, me))
	me.drifting = true
	var drift_misses: Array[float] = []
	for probe: Vector3 in [Vector3(.359, .359 / .36, 0), Vector3(.36, 1, 0), Vector3(.555, 1, .5),
			Vector3(.749, 1, .389 / .39), Vector3(.75, 1, 1), Vector3(1, 1, 1)]:
		me.charge = probe.x
		if not is_equal_approx(Hud.drift_fill(me, 0), probe.y) or not is_equal_approx(Hud.drift_fill(me, 1), probe.z):
			drift_misses.append(probe.x)
	if not drift_misses.is_empty():
		_fails.append("CB03 Overtime cells differ at %s" % str(drift_misses))
	vp.free()
	view.free()


## The headless renderer keeps the visible count but omits GPU transforms. Read the same
## cached transforms the stage submits, restricted to the visible prefix of the real batch.
func _item_centres(name: String) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var layer := _floor.stage.get_node_or_null(name) as MultiMeshInstance3D
	if layer == null:
		return out
	var items: RefCounted = _floor.stage.get("_items")
	for i in layer.multimesh.visible_instance_count:
		var at: Vector3
		match name:
			"Trays": at = items._tray_poses[items._tray_slots[i]].origin
			"Mail": at = items._mail_poses[i].origin
			"WetFloor": at = items._wet_poses[i].origin
		out.append(Vector2(at.x, at.z))
	return out


func _round_one_items() -> void:
	var stage: Node3D = _floor.stage
	var race := Race.new({"id": 8, "seed": 2008})
	var me := race.player()
	var tray: Race.Tray = race.trays[0]
	stage.draw(race, 1.0, 0.0)
	var trays := _item_centres("Trays")
	var trays_match := trays.size() == 30
	var surfaces := 0
	var shadow_surfaces := 0
	for batch: MultiMeshInstance3D in stage.find_children("*", "MultiMeshInstance3D", false, false):
		var n := batch.multimesh.mesh.get_surface_count()
		surfaces += n
		if batch.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow_surfaces += n
	print("chair3d items: %d batch surfaces, %d casting shadows" % [surfaces, shadow_surfaces])
	trays_match = trays_match and surfaces == 4 and shadow_surfaces == 0
	if trays_match:
		for i in trays.size():
			var t: Race.Tray = race.trays[i]
			var p: Vector3 = race.track.world(t.s, t.x)
			trays_match = trays_match and trays[i].distance_to(Vector2(p.x, p.z)) < .02
	me.s = tray.s
	me.x = tray.x
	race._trays(me, Race.TICK)
	stage.draw(race, 1.0, 0.0)
	trays_match = trays_match and _item_centres("Trays").size() == 29
	race._documents(1.25)
	stage.draw(race, 1.0, 0.0)
	trays_match = trays_match and _item_centres("Trays") == trays
	# The solo simulation has an empty tray set.
	race.trays.clear()
	stage.draw(race, 1.0, 0.0)
	if not trays_match or not _item_centres("Trays").is_empty():
		_fails.append("CB01 trays are missing, displaced or fail to follow pickup and respawn")
	me.item = 1
	race._use(me)
	me.cool = 0.0
	me.item = 2
	race._use(me)
	stage.draw(race, 1.0, 0.0)
	var start_mail := _item_centres("Mail")
	var start_wet := _item_centres("WetFloor")
	race._documents(.2)
	stage.draw(race, 1.0, 0.0)
	var mail := _item_centres("Mail")
	var hazards_match := start_mail.size() == 3 and mail.size() == 3 and start_wet.size() == 1 and _item_centres("WetFloor") == start_wet
	if hazards_match:
		for i in mail.size():
			var hazard: Race.Hazard = race.hazards[i]
			var p: Vector3 = race.track.world(hazard.s, hazard.x)
			hazards_match = hazards_match and mail[i].distance_to(Vector2(p.x, p.z)) < .02 and mail[i].distance_to(start_mail[i]) > 1.0
		var other: Race.Rider = race.riders[1]
		var sign: Race.Hazard = race.hazards[3]
		other.s = sign.s
		other.x = sign.x
		race._documents(0.0)
		stage.draw(race, 1.0, 0.0)
		hazards_match = hazards_match and _item_centres("WetFloor") == start_wet and other.wet > 0.0
	race._documents(5.25)
	stage.draw(race, 1.0, 0.0)
	if not hazards_match or not _item_centres("Mail").is_empty() or not _item_centres("WetFloor").is_empty():
		_fails.append("CB01 hazards are missing or fail to follow motion, contact or expiry")


## The cup's card plays its incident once (replay.gd): it runs from the clip's start to its end on the
## kept poses, the chairs move, and the card comes back without another result.
func _replay() -> void:
	if _visit == 0 and _floor.phase == Floor.Phase.CARD and not _replay_asked:
		_replay_asked = true
		if _floor.tape != null:
			_replay_clip = _floor.tape.clip()
		if _replay_clip != Vector2.ZERO:
			_floor.press("incident")
			if _floor.phase != Floor.Phase.REPLAY:
				_fails.append("View incident did not start the replay")
	if _floor.phase == Floor.Phase.REPLAY and _floor.get("_replay_race") != null:
		_replay_last = _floor.replay_t
		var s: float = _floor._replay_race.player().s
		if _replay_s0 < 0.0:
			_replay_s0 = s
		elif absf(s - _replay_s0) > 1.0:
			_replay_moved = true


func _fail_test_end(frames: int) -> void:
	_fails.append("the test drive's time did not end it back in Procurement (phase %d after %d frames)" % [_floor.phase, frames])


## The pad's A and B over an open sheet (review R19-G5): they start no Cup and leave nothing; on the bare
## menu A still starts the race.
func _pad_over_sheet() -> void:
	_floor.mode = "cup"
	_floor.open()
	_floor._sheet("board")
	for b: int in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = b as JoyButton
		ev.pressed = true
		_floor._unhandled_input(ev)
	if _floor.phase != Floor.Phase.MENU or not _floor.inside or not _floor.board.visible:
		_fails.append("the pad's A, B or Start acted through the open Promotion List (phase %d, inside %s)" % [_floor.phase, _floor.inside])
	_floor.board.visible = false


## The trial card's slip rows (three after-hours medals at most, plus a line): each on its own line, no
## two closer than a 13 pt line (review R19-G6: they were all drawn at one height).
func _slip_rows() -> void:
	for k: float in [1.0, 1.9]:
		var ys: PackedFloat32Array = Hud.slip_row_ys(ChairRace.MEDALS + 1, 40.0 * k, k)
		for i in range(1, ys.size()):
			if ys[i] - ys[i - 1] < 13.0 * k:
				_fails.append("the trial card's slip rows %d and %d overlap at scale %.1f" % [i - 1, i, k])
		# The most rows a slip can hold (every after-hours medal at once, plus one) stay above the stamp.
		for n in ChairRace.MEDALS + 2:
			var y := Hud.stamp_y(n, 36.0 * k, 120.0 * k, k)
			if n > 0 and y + Hud.stamp_top(k) < Hud.slip_row_ys(n, 36.0 * k, k)[n - 1] + 4.0 * k:
				_fails.append("the trial card's stamp covers slip row %d at scale %.1f" % [n, k])


## The pause's Restart (ui.js `restart`): the same race from the grid, its clock at 0, a fresh incident
## tape, no standings sheet and no replay left over.
func _restart() -> void:
	_restarted = true
	var old: RefCounted = _floor.tape
	_floor.pause()
	if _floor.phase != Floor.Phase.PAUSED:
		_fails.append("the cup did not pause at %.1f s" % _floor.race.time)
		return
	_floor.standings = true  # as if the sheet had been up: Restart must clear it
	_floor.press("restart")
	if _floor.phase != Floor.Phase.COUNT or _floor.race == null or _floor.race.time != 0.0:
		_fails.append("Restart did not go back to the countdown at 0 s (phase %d)" % _floor.phase)
	if _floor.tape == null or _floor.tape == old or not _floor.tape.frames.is_empty():
		_fails.append("Restart did not start a fresh incident tape")
	if _floor.standings or _floor._replay_race != null or _floor.replay_t != 0.0:
		_fails.append("Restart left the standings or the replay's state behind")


## The solo modes' results: the trial's ghost, the ghost raced, the Appeal's lap and splits, the codes.
func _modes() -> void:
	var trial: Dictionary = _results[1]
	var g: PackedByteArray = trial.get("ghost", PackedByteArray())
	var t := float(trial.get("time", 0.0))
	if str(trial.get("mode", "")) != "trial" or not bool(trial.get("finished", false)) or (trial.get("laps", []) as Array).size() != 3:
		_fails.append("the Time Trial did not finish three laps alone: %s" % str(trial).left(200))
	var n := Ghost.count(g)
	if n < int(t * Ghost.HZ) or n > int(t * Ghost.HZ) + 3:
		_fails.append("the trial's ghost has %d samples for %.2f s (about %d a second)" % [n, t, int(Ghost.HZ)])
	elif Ghost.rider_at(g, t - 0.05) == null or Ghost.rider_at(g, t + 1.0) != null:
		_fails.append("the ghost does not run to the line and stop there")
	elif absf(Ghost.rider_at(g, t - 0.01).s - 3.0 * _floor.race.track.length) > 1.0 if _floor.race != null else false:
		_fails.append("the ghost's last sample is not at the finish line")
	if Ghost.count(Ghost.from_text(Ghost.to_text(g))) != n:
		_fails.append("the ghost does not survive the save's base64")
	if not _ghost_seen:
		_fails.append("the second Time Trial never drew the first one's ghost")
	var ap: Dictionary = _results[3]
	if str(ap.get("mode", "")) != "appeal" or not bool(ap.get("finished", false)) or (ap.get("laps", []) as Array).size() != 1:
		_fails.append("the Appeal did not finish one lap: %s" % str(ap).left(200))
	var sp: Array = ap.get("splits", [])
	if sp.size() != 3 or not (float(sp[0]) < float(sp[1]) and float(sp[1]) < float(sp[2]) and float(sp[2]) < float(ap.get("time", 0.0))):
		_fails.append("the Appeal's splits are not three rising times before the line: %s" % str(sp))
	else:
		var code := Appeal.code_for("Denis", float(ap["time"]), sp)
		var back := Appeal.read_code("https://example.invalid/#" + code)
		if back.get("name", "") != "Denis" or int(back.get("ms", 0)) != roundi(float(ap["time"]) * 1000.0):
			_fails.append("our CB1 code does not read back: %s -> %s" % [code, back])
	var web := Appeal.read_code(WEB_CODE)
	if web.get("name", "") != "Zażółć Ja" or int(web.get("ms", 0)) != 20000 or web.get("splits", []) != [5000, 10000, 12000]:
		_fails.append("the web game's CB1 code does not read: %s" % web)
	if not Appeal.read_code("CB1-WyJ4IiwxLDIsMyw0XQ").is_empty() or Appeal.nickname("admin2") != "" or Appeal.nickname("ab") != "":
		_fails.append("the CB1 reader or the nickname rules accept what the web game refuses")


## A damaged save (audit, #1692): every chair3d_* key of the wrong type or range, and broken ghost strings,
## open the lobby on defaults instead of an error.
func _damaged() -> void:
	var bad := {"chair3d_name": 42, "chair3d_alias": ["x"], "chair3d_duel": "yes", "chair3d_balance": "999",
			"chair3d_setup": {"id": 99, "chair": -3, "kits": {"9": 7, "x": "y", "1": 9.0}, "owned": [7, "a", 4.0]},
			"chair3d_laps": [{"name": "", "lap": 5}, "row", {"name": "Ok", "lap": 20000.0, "chair": 77}]}
	var c: Dictionary = Floor.clean_prefs(bad)
	var setup: Dictionary = c.get("chair3d_setup", {})
	if c.has("chair3d_name") or c.has("chair3d_alias") or c.has("chair3d_duel") or c.has("chair3d_balance") \
			or int(setup.get("id", -1)) != 8 or int(setup.get("chair", -1)) != 0 or setup.get("owned", []) != [0, 1, 2, 4] \
			or setup.get("kits", {}) != {"1": 3} or (c.get("chair3d_laps", []) as Array).size() != 1 \
			or int(c["chair3d_laps"][0]["chair"]) != 0 or not Floor.clean_prefs("junk").is_empty():
		_fails.append("a damaged [keep] is not cleaned to safe values: %s" % str(c))
	for radio: Variant in [3, -1, "1", 1.5e9, null]:
		if Floor.clean_prefs({"chair3d_radio": radio}).has("chair3d_radio"):
			_fails.append("a damaged chair3d_radio %s is kept: it must be a station 0..2" % str(radio))
	if Floor.clean_prefs({"chair3d_radio": 2.0}).get("chair3d_radio", -1) != 2:
		_fails.append("chair3d_radio 2 (a float from JSON) is not kept as station 2")
	# The incident tape keeps only what a clip can use (replay.gd `_prune`), however long the race.
	var Tape: GDScript = load("res://scripts/chair3d/replay.gd")
	var tape: RefCounted = Tape.new()
	var long_race: RefCounted = load("res://scripts/chair3d/race.gd").new({"id": 9, "chair": 0, "kit": 0, "seed": 77})
	for i in 30 * 300:  # five minutes of snapshots, a scored moment at 60 s
		long_race.tick = i * Tape.EVERY
		long_race.time = i / 30.0
		tape.capture(long_race)
		if i == 1800:
			tape.note({"type": "circle", "slot": 0}, long_race)
	var clip: Vector2 = tape.clip()
	if tape.frames.size() > Tape.MAX_FRAMES or tape.frames.size() > 30 * 30:
		_fails.append("the incident tape kept %d snapshots of a five-minute race (it must prune)" % tape.frames.size())
	elif absf(clip.x - (60.0 - Tape.BEFORE)) > .1 or absf(clip.y - (60.0 + Tape.AFTER)) > .1:
		_fails.append("the pruned tape lost the best clip: %s" % clip)
	_floor.prefs = bad
	_floor.open()  # must not error: the lobby with the defaults
	if _floor.rider_id != 8 or _floor.chair != 0:
		_fails.append("the lobby did not fall back to the default rider on a damaged save")
	for t: String in ["", "@@@@", "AAAA", Marshalls.raw_to_base64(PackedByteArray([1, 200, 99]) + PackedByteArray([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]))]:
		var g := Ghost.from_text(t)
		if Ghost.count(g) > 0 and (int(Ghost.who(g)[0]) > 9 or int(Ghost.who(g)[1]) > 5 or int(Ghost.rider_at(g, 0.0).chair) > 5):
			_fails.append("a damaged ghost seats a rider or chair that does not exist: %s" % t)
	var huge := PackedByteArray([1, 0, 0])
	huge.resize(3 + 11 * (Ghost.MAX + 1))
	if Ghost.count(huge) != 0:
		_fails.append("a ghost longer than MAX samples is accepted")


## Procurement and Form 38A on the floor after the visits (its art is in, so a start builds a race).
func _procurement() -> void:
	var laps: Array = _floor.prefs.get("chair3d_laps", [])
	if laps.size() != 1 or int(laps[0].get("lap", 0)) != roundi(float(_results[0].get("best_lap", 0.0)) * 1000.0):
		_fails.append("the cup's best lap is not on the Promotion List: %s" % str(laps))
	else:
		_floor._post_lap(int(laps[0]["lap"]) + 500, 1)  # slower, same name: kept out
		_floor.prefs["chair3d_name"] = "Kolega"
		_floor._post_lap(int(laps[0]["lap"]) - 500, 2)  # another name, faster: first
		laps = _floor.prefs["chair3d_laps"]
		if laps.size() != 2 or str(laps[0]["name"]) != "Kolega" or int(laps[1]["lap"]) != int(laps[0]["lap"]) + 500:
			_fails.append("the Promotion List does not keep one fastest row per name, fastest first: %s" % str(laps))
	_damaged()
	var kept := {}
	var writes := [0]  # one per signal: the host saves once per remember or remember_all
	_floor.remember.connect(func(k: String, v: Variant) -> void:
		kept[k] = v
		writes[0] += 1)
	_floor.remember_all.connect(func(d: Dictionary) -> void:
		kept.merge(d, true)
		writes[0] += 1)
	if (Garage.data().get("ratings", []) as Array).size() != 240 or Garage.ratings(8, 0, 0).size() != 4:
		_fails.append("Procurement's ratings table is not 10 drivers x 6 chairs x 4 kits")
	_floor.prefs = {"chair3d_balance": 3000}
	var g: Control = _floor.garage
	g.open(_floor._wallet())
	g.press("tab1")
	g.press("opt4")  # Partner Reserve, 4200: too dear
	g.press("equip")
	g.press("equip")
	if kept.has("chair3d_setup") or _floor.chair == 4:
		_fails.append("Procurement sold a chair the balance cannot pay")
	g.press("opt3")  # Audit Sprint, 2500
	g.press("equip")
	if kept.has("chair3d_setup"):
		_fails.append("Procurement bought a chair without CONFIRM")
	writes[0] = 0
	g.press("equip")
	if writes[0] != 1:
		_fails.append("a purchase and its debit reached the save in %d writes, not one (R19-G4)" % writes[0])
	var setup: Dictionary = kept.get("chair3d_setup", {})
	if int(kept.get("chair3d_balance", -1)) != 500 or not 3 in (setup.get("owned", []) as Array) or _floor.chair != 3:
		_fails.append("buying Audit Sprint for 2500 of 3000 did not keep 500, own it and equip it: %s" % kept)
	_floor.test_drive(2, 5, 3)
	if _floor.race == null or not _floor.race.trial or _floor.race.player().chair != 5:
		_fails.append("the test drive does not race the look alone")
	# Its 18 s run out inside a long frame's ticks (review R19-G2: the end freed the race and the clock the
	# running advance still used): frames of 0.1 s, so ticks follow the end in the same advance.
	var frames := 0
	while _floor.phase != Floor.Phase.MENU and frames < 400:
		_floor._process(0.1)
		frames += 1
	if _floor.phase != Floor.Phase.MENU or _floor.race != null or not g.visible:
		_fail_test_end(frames)
	if _floor.mode != "cup" or not g.visible or int(g.look.get("chair", -1)) != 5:
		_fails.append("the test drive did not end back in Procurement on the look")
	g.visible = false
	_pad_over_sheet()
	_floor.sheet.show_for("", {}, "Lunch Fairy", false)
	_floor.sheet._code.text = WEB_CODE
	_floor.sheet.press("go")
	if _floor.mode != "appeal" or int(_floor.goal.get("ms", 0)) != 20000:
		_fails.append("Form 38A did not start the Appeal against the colleague's code")


func _finish() -> void:
	if _t > LIMIT_S:
		_fails.append("the visit did not end within %d s (phase %d)" % [int(LIMIT_S), _floor.phase])
	_results.append(_result)
	if _started != VISITS.size():
		_fails.append("started fired %d times (once at GO of each of %d visits; the pause's Restart after GO must not fire it again)" % [_started, VISITS.size()])
	if _finished != VISITS.size():
		_fails.append("finished fired %d times (once per race)" % _finished)
	elif not bool(_results[0].get("finished", false)) or int(_results[0].get("place", 0)) < 1:
		_fails.append("the result is not a finished race: %s" % _results[0])
	else:
		_modes()
		_result = _results[0]
	_procurement()
	if _replay_clip == Vector2.ZERO:
		_fails.append("the cup's card offered no incident to view (replay.gd kept nothing)")
	elif _replay_last < _replay_clip.y - .25 or not _replay_moved:
		_fails.append("the incident replay stopped at %.2f of %s, or its chairs never moved" % [_replay_last, _replay_clip])
	if _phase_at_finish != Floor.Phase.COAST:
		_fails.append("finished fired in phase %d, not before the card" % _phase_at_finish)
	if not _saw_menu_after:
		_fails.append("the card did not return to the lobby menu")
	if _closed != VISITS.size():
		_fails.append("closed fired %d times (once per visit)" % _closed)
	_slip_rows()
	if not _restarted:
		_fails.append("the cup never reached 4 s of racing for the Restart case")
	if not _composed:
		_fails.append("the art never finished loading")
	var loads: int = load("res://scripts/threaded_art.gd").main_loads
	if loads > 0:
		_fails.append("%d art files loaded on the main thread (the 4.7.2 deadlock): ask SharedArt.request_all first" % loads)
	for k in ["verdict_1", "verdict_2", "verdict_mid", "verdict_last", "stamp_promoted", "stamp_cup_winner", "stamp_review_filed", "promo_punch_won", "promo_punch_d"]:  # the review card's verdict line by place (hud.gd _result_card)
		var pair: Variant = (JSON.parse_string(FileAccess.get_file_as_string("res://data/chair3d_ui.json")) as Dictionary)["words"].get(k)
		if not (pair is Array and (pair as Array).size() == 2 and str(pair[0]) != "" and str(pair[1]) != ""):
			_fails.append("the result card's %s has no Polish and English line" % k)
	# The promotion card's title shrinks to fit the card (hud.gd _promotion, 260 units inside at any scale):
	# even at its smallest size each language's title must fit, or it runs off the paper.
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Noto Serif", "Times New Roman", "serif"])
	serif.font_weight = 700
	var ui_words: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/chair3d_ui.json")) as Dictionary)["words"]
	for k in ["promo_won", "promo_review"]:
		for line: Variant in ui_words.get(k, []):
			if serif.get_string_size(str(line), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > 260.0:
				_fails.append("the promotion card's title \"%s\" does not fit the card even at its smallest size" % str(line))
	# The Appeal started above is left before the quit, and the audio thread gets real time to drop the
	# stopped streams (--fixed-fps runs frames faster than it mixes): a playback still on the server when
	# the engine exits is reported as leaked, which CI read as a failure (#1692).
	_floor.leave()
	for i in 3:
		await process_frame
		OS.delay_msec(100)
	if _fails.is_empty():
		print("check_chair3d_flow: OK (visits %.1f s, cup P%d %.3f s, trial %.3f s with a ghost of %d samples, then %.3f s, appeal %.3f s)" % [_t,
				int(_result.get("place", 0)), float(_result.get("time", 0.0)), float(_results[1].get("time", 0.0)),
				Ghost.count(_results[1].get("ghost", PackedByteArray())), float(_results[2].get("time", 0.0)), float(_results[3].get("time", 0.0))])
		quit(0)
	else:
		for f in _fails:
			print("check_chair3d_flow: FAIL ", f)
		quit(1)
