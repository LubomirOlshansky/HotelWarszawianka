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
## - profiling switches reach the lobby and the race, and reopening restores defaults;
## - the rider rig composes each employee on each chair with every joint it poses;
## - the web game's solo modes (floor.gd `mode`), each a visit of its own after the cup: a Time Trial alone
##   records the ghost of the run (ghost.gd, about HZ samples a second, the decoded run ends at the line),
##   a second Time Trial races that ghost (the see-through rider is drawn) and an Appeal runs one lap with
##   its three sector splits; the CB1 code reads a code the web game made and round-trips our own;
## - the Promotion List (board_sheet.gd): a finished cup's best lap is posted, one fastest row per name;
## - Procurement (garage.gd): a locked chair is bought only after CONFIRM and only with enough credits, the
##   balance and the owned chairs are kept, the measured ratings table is whole; the test drive races the look
##   and ends back in Procurement; Form 38A turns a colleague's code into the Appeal's benchmark.
## Usage: godot --headless --path game --fixed-fps 60 --quit-after 30000 --script res://tools/check_chair3d_flow.gd -- --nosave

const Floor := preload("res://scripts/chair3d/floor.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")
const Tiers := preload("res://scripts/tiers.gd")
const ThreadedArt := preload("res://scripts/threaded_art.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const Ghost := preload("res://scripts/chair3d/ghost.gd")
const Appeal := preload("res://scripts/chair3d/appeal.gd")
const Garage := preload("res://scripts/chair3d/garage.gd")
const Motion := preload("res://scripts/chair3d/motion.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Access := preload("res://scripts/access.gd")
const Lang := preload("res://scripts/lang.gd")
const Race := preload("res://scripts/chair3d/race.gd")
const Hud := preload("res://scripts/chair3d/hud.gd")
const Clock := preload("res://scripts/chair3d/clock.gd")
const Replay := preload("res://scripts/chair3d/replay.gd")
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
var _checked_tray_draw := false
var _checked_solo_draws: Array[int] = []
var _live_hazard_peaks := Vector2i.ZERO
var _live_replay_tick := -1


## Set once the visits are over: _finish waits a few frames (the floor freed) before it quits.
var _finishing := false


func _initialize() -> void:
	preload("res://tools/fakes.gd").require_fixed_fps(self, "check_chair3d_flow")


func _init() -> void:
	_gate()
	_floor = Floor.new()
	_floor.auto = "fast"
	_floor.auto_seed = 2008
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
	_floor.press("intern")
	if _floor.cup_level != "specialist":
		_fails.append("the loading lobby accepted a Cup level change")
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
		SharedArt.bake(node, part == "office")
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
			var n := RiderRig.compose(id, chair)
			var rig := RiderRig.new()
			rig.setup(n, id, chair)
			var missing: Array[String] = []
			for what in ["body", "seat", "torso", "head", "proxy"]:
				if rig.get(what) == null:
					missing.append(what)
			if rig.pivots.has(null) or rig.pivots.size() != 5:
				missing.append("casters")
			if rig.proxy != null and rig.proxy.visible:
				missing.append("a hidden far proxy")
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
	if _finishing:
		return false
	_t += dt
	if not _composed and SharedArt.ready():
		_composed = true
		_compose()
		_fogless()
		_baked()
		_render_switches()
		_profiles()
		_missing_art()
		_control_inputs()
	if _finishing:
		return false
	if _floor.phase == Floor.Phase.MENU and _finished > 0:
		_saw_menu_after = true
	_replay()
	if not _restarted and _visit == 0 and _floor.phase == Floor.Phase.RACE and _floor.race != null and _floor.race.time > 4.0:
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


func _profiles() -> void:
	var host := ChairRace.new()
	var active := [Tiers.HIGH]
	host._quality = func() -> int: return active[0]
	host._make_floor3d(root)
	var floor: Floor = host.floor3d
	floor._build()
	floor._view.stretch = false
	floor._vp.size = Vector2i(2560, 1440)
	for tier: String in ["low", "medium", "high", "ultra"]:
		host._opts = ChairRace.parse("gp:floor:38:tier:" + tier)
		host._start_floor38()
		var expected: int = ["low", "medium", "high", "ultra"].find(tier)
		if floor.lobby == null or floor._tier != expected:
			_fails.append("host did not apply forced %s before building the lobby" % tier)
			break
		_check_profile(floor, expected)
		floor.lobby.step(.016, 1.6)
		var limits := [1, 2, 4, 5]
		if floor.lobby.animated_staff != limits[expected]:
			_fails.append("%s updates the wrong number of lobby staff" % tier)
		floor.start(2008)
		_check_profile(floor, expected)
		if expected == Tiers.LOW:
			_check_distance_profiles(floor)
	var floor_cache: Array = floor._baked_meshes["floor"].chunks
	var mesh: Mesh = floor_cache[0][3]
	for part: String in ["floor", "office", "props", "lobby"]:
		var packed := SharedArt.scene(part).instantiate()
		for child: MeshInstance3D in packed.find_children("*", "MeshInstance3D", true, false):
			if child.mesh == null:
				continue
			for i in child.mesh.get_surface_count():
				var mat := child.mesh.surface_get_material(i) as BaseMaterial3D
				if mat != null and mat.has_meta("webp") and mat.albedo_texture != null:
					_fails.append("%s leaves decoded textures in the packed-scene cache" % part)
		packed.free()
	floor.forced_tier = Tiers.AUTO
	active[0] = Tiers.MEDIUM
	floor.start(2008, true)
	_check_profile(floor, Tiers.MEDIUM)
	if not floor.stage.find_children("*", "MeshInstance3D", true, false).any(func(n: MeshInstance3D) -> bool: return n.mesh == mesh):
		_fails.append("rematch rebuilt the visit's floor meshes")
	floor._promote()
	_check_profile(floor, Tiers.MEDIUM)
	active[0] = Tiers.LOW
	floor.end_promotion()
	_check_profile(floor, Tiers.LOW)
	floor._vp.size = Vector2i(640, 360)
	if not is_equal_approx(floor._vp.scaling_3d_scale, .75):
		_fails.append("floor scale did not update when its viewport resized")
	floor.leave()
	if not floor._baked_meshes.is_empty() or floor.stage != null or floor.lobby != null:
		_fails.append("exit kept the assembled floor or its baked meshes")
	floor.queue_free()
	host.free()


func _check_profile(floor: Floor, level: int) -> void:
	var profile := Tiers.floor38(level)
	var scene: Node3D = floor.lobby if floor.phase in [Floor.Phase.MENU, Floor.Phase.PROMO] else floor.stage
	var key: DirectionalLight3D = scene.find_children("*", "DirectionalLight3D", false, false)[0]
	var viewport := floor._vp
	var expected_scale := Tiers.floor38_scale(profile, viewport.size)
	if (viewport.msaa_3d != profile.msaa
			or viewport.scaling_3d_mode != Viewport.SCALING_3D_MODE_BILINEAR
			or floor._view.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR
			or not is_equal_approx(viewport.scaling_3d_scale, expected_scale)
			or floor.hud.get_viewport() == viewport or floor.menu.get_viewport() == viewport):
		_fails.append("%s viewport or sibling controls use the wrong floor profile" % Tiers.NAMES[level])
	var shadows: bool = profile.shadow_m > 0.0
	if (key.shadow_enabled != shadows or key.directional_shadow_mode != profile.shadow_mode
			or (shadows and not is_equal_approx(key.directional_shadow_max_distance, profile.shadow_m))
			or not scene.get_world_3d().environment.fog_enabled):
		_fails.append("%s shadows or fog differ from the profile" % Tiers.NAMES[level])
	if scene == floor.lobby and scene.find_children("*", "OmniLight3D", false, false).size() != int(profile.omnis):
		_fails.append("%s lobby built the wrong number of omnis" % Tiers.NAMES[level])
	if scene == floor.stage:
		if floor.stage._office_layered != (profile.office_close_m > 0.0):
			_fails.append("%s race built the wrong office variant" % Tiers.NAMES[level])
		for rig: RiderRig in floor.stage._rigs:
			if rig.detail_m != profile.detail_m or rig.proxy_m != profile.proxy_m:
				_fails.append("%s race rig carries the wrong detail distances" % Tiers.NAMES[level])


func _check_distance_profiles(floor: Floor) -> void:
	var stage := floor.stage
	var detail := [0, 0, 0]
	for mesh: MeshInstance3D in stage.find_children("*", "MeshInstance3D", true, false):
		var role: int = mesh.get_meta("office_detail", SharedArt.OfficeDetail.SHELL)
		detail[role] += 1
		if mesh.visibility_range_end != [0.0, 48.0, 24.0][role]:
			_fails.append("Low office mesh %s uses the wrong distance" % mesh.name)
	if detail.has(0) or stage.get_node_or_null("SeatContacts") == null:
		_fails.append("Low office split or seat contacts are missing")
	for mesh: MeshInstance3D in stage._skyline:
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.get_active_material(i) as BaseMaterial3D
			if mat != null and mat.has_meta("webp") and mat.albedo_texture == null:
				_fails.append("Low skyline lost an atlas while switching meshes")
	var rig: RiderRig = stage._rigs[0]
	var pose := RiderRig.RestRider.new()
	rig.update(pose, 0.0, .016, 11.0)
	var intermediate := rig.body.visible and not rig.proxy.visible
	rig.update(pose, .016, .016, 12.0)
	if not intermediate or rig.body.visible or not rig.proxy.visible:
		_fails.append("Low rig did not switch from its body to its far proxy")


func _missing_art() -> void:
	var path := SharedArt.ART + "floor.scn"
	ThreadedArt.take(path)
	var held: Dictionary = ThreadedArt._held[path]
	var lobby_held := SharedArt.scene("lobby")
	ThreadedArt._hold(path, null)
	var floor := Floor.new()
	root.add_child(floor)
	floor.open()
	floor.start(2008)
	floor.press("garage")
	if not floor.menu.art_failed or floor.lobby != null or floor.race != null or floor.garage.visible:
		_fails.append("missing critical art did not block the lobby, garage and race")
	floor.press("leave")
	if floor.inside or floor.phase != Floor.Phase.OFF:
		_fails.append("the missing art sheet could not leave")
	floor.open()
	floor.start(2008)
	floor.press("retry")
	if not floor._loading or ThreadedArt._held.has(path) or SharedArt.scene("lobby") != lobby_held:
		_fails.append("retry did not requeue exactly the failed art")
	for i in 300:
		if not floor._loading:
			break
		floor._menu_step(.016)
		OS.delay_msec(1)
	if floor._launch_frames > 0:
		floor._menu_step(.016)
		floor._menu_step(.016)
	if floor.menu.art_failed or floor.phase != Floor.Phase.COUNT or not SharedArt.ready():
		_fails.append("retry did not resume the pending race after critical art loaded")
	floor.leave()
	floor.queue_free()
	ThreadedArt._held[path] = held


## Inspect built nodes so a requested feature cut cannot pass without taking effect.
func _render_switches() -> void:
	var floor: Floor = Floor.new()
	root.add_child(floor)
	for option: String in ["shadow", "fog", "msaa", "shadow+fog+msaa+cloth+view"]:
		floor.off = option.split("+", false)
		floor.open()
		_check_render_switches(floor, floor.lobby, "lobby", option)
		floor.start(2008)
		_check_render_switches(floor, floor.stage, "race", option)
	floor.open()
	floor.off.clear()
	floor.open()
	_check_render_switches(floor, floor.lobby, "reopened lobby", "")
	floor.start(2008)
	_check_render_switches(floor, floor.stage, "reopened race", "")
	floor.leave()
	floor.queue_free()


func _check_render_switches(floor: Floor, scene: Node3D, context: String, option: String) -> void:
	var label := "%s with %s" % [context, option if not option.is_empty() else "defaults"]
	var light := scene.find_children("*", "DirectionalLight3D", false, false)[0] as DirectionalLight3D
	var world := scene.find_children("*", "WorldEnvironment", false, false)[0] as WorldEnvironment
	if floor._vp.find_world_3d().environment != world.environment:
		_fails.append("%s does not own the active environment" % label)
	if light.shadow_enabled == ("shadow" in floor.off):
		_fails.append("%s has shadow_enabled=%s" % [label, light.shadow_enabled])
	if world.environment.fog_enabled == ("fog" in floor.off):
		_fails.append("%s has fog_enabled=%s" % [label, world.environment.fog_enabled])
	var msaa := Viewport.MSAA_DISABLED if "msaa" in floor.off else Viewport.MSAA_2X
	if floor._vp.msaa_3d != msaa or floor._view.visible == ("view" in floor.off):
		_fails.append("%s has MSAA=%d and view.visible=%s" % [label, floor._vp.msaa_3d, floor._view.visible])
	if RiderRig.cloth_off != ("cloth" in floor.off):
		_fails.append("%s has cloth_off=%s" % [label, RiderRig.cloth_off])


## The cup's card plays its incident once (replay.gd): it runs from the clip's start to its end on the
## kept poses, the chairs move, and the card comes back without another result.
func _replay() -> void:
	if _visit == 0 and _floor.phase == Floor.Phase.RACE and not _checked_tray_draw:
		_checked_tray_draw = true
		var trays := _floor.stage.get_node_or_null("DocumentTrays") as MultiMeshInstance3D
		if trays == null or trays.multimesh.visible_instance_count != _floor.race.trays.size():
			_fails.append("occupied Cup tray locations have no pooled stage draw")
	if _floor.phase == Floor.Phase.RACE and _visit != 0 and _visit not in _checked_solo_draws:
		_checked_solo_draws.append(_visit)
		if _floor.stage.get_node_or_null("DocumentTrays") != null:
			_fails.append("solo mode built the Cup document pools")
	elif _floor.phase == Floor.Phase.RACE and _visit == 0:
		var mail := 0
		var wet := 0
		for p: Race.Hazard in _floor.race.hazards:
			mail += int(p.mail)
			wet += int(not p.mail)
		_live_hazard_peaks = _live_hazard_peaks.max(Vector2i(mail, wet))
	if _visit == 0 and _floor.phase == Floor.Phase.CARD and not _replay_asked:
		_replay_asked = true
		if _floor.tape != null:
			_replay_payload(_floor.tape, _floor.race)
			_replay_fixture()
			_event_timing()
			_replay_clip = _floor.tape.clip()
		if _replay_clip != Vector2.ZERO:
			_live_replay_tick = _floor.race.tick
			_floor.press("incident")
			if _floor.phase != Floor.Phase.REPLAY:
				_fails.append("View incident did not start the replay")
			elif not is_same(_floor._replay_race.cup_config, _floor.race.cup_config):
				_fails.append("View incident did not reuse the Cup setup")
	if _floor.phase == Floor.Phase.REPLAY and _floor.get("_replay_race") != null:
		_replay_last = _floor.replay_t
		var s: float = _floor._replay_race.player().s
		if _replay_s0 < 0.0:
			_replay_s0 = s
		elif absf(s - _replay_s0) > 1.0:
			_replay_moved = true
	if _live_replay_tick >= 0 and _floor.phase == Floor.Phase.CARD:
		if _floor.race.tick != _live_replay_tick or _floor._replay_race != null:
			_fails.append("View incident advanced the live race or kept its replay race after exit")
		_live_replay_tick = -1


## Exercise the real View incident entry point with states on each side of a snapshot boundary.
func _replay_fixture() -> void:
	var live: Race = _floor.race
	var saved: Replay = _floor.tape
	var fixture := Race.new({"id": _floor.rider_id, "chair": _floor.chair, "kit": _floor.kit,
			"seed": _floor.seed, "duel": _floor.duel})
	var tape := Replay.new()
	var tray: Race.Tray = fixture.trays[0]
	var mail := Race.Hazard.new()
	mail.s = .12
	mail.x = -1.3
	mail.life = 1.2
	var wet := Race.Hazard.new()
	wet.mail = false
	wet.s = 224.0
	wet.x = 1.5
	wet.life = 2.0
	fixture.hazards.assign([mail, wet])
	fixture.player().s = 224.0
	fixture.badge_until = 4.05
	fixture.tick = 480
	fixture.time = 4.0
	tray.active = false
	tray.item = 7
	tape.note({"type": "circle", "slot": 0, "tick": fixture.tick}, fixture)
	tape.capture(fixture)
	fixture.tick += Replay.EVERY
	fixture.time += Replay.EVERY * Race.TICK
	mail.s = fixture.track.wrap_s(mail.s - 7.0 * Replay.EVERY * Race.TICK)
	tape.capture(fixture)
	fixture.tick += Replay.EVERY
	fixture.time += Replay.EVERY * Race.TICK
	fixture.hazards.clear()
	tray.active = true
	tray.item = 1
	tape.capture(fixture)
	fixture.tick += Replay.EVERY
	fixture.time += Replay.EVERY * Race.TICK
	tape.capture(fixture)
	_floor.tape = tape
	_floor.press("incident")
	var copy: Race = _floor._replay_race
	var stage: Node3D = _floor.stage
	var door := stage.get("_dyn").get("glassDoor") as Node3D
	var trays: MultiMesh = _batch(stage, "DocumentTrays")
	var empties: MultiMesh = _batch(stage, "EmptyTrays")
	var envelopes: MultiMesh = _batch(stage, "ReplyAll")
	var puddles: MultiMesh = _batch(stage, "WetFloor")
	if copy == null or door == null or trays == null or empties == null or envelopes == null or puddles == null:
		_fails.append("incident fixture needs the replay race, door and four document batches")
	else:
		if door.visible or copy.badge_until <= copy.time or copy.trays[0].active or copy.trays[0].item != 7:
			_fails.append("incident failed to restore the badge-open door and consumed tray")
		if (trays.visible_instance_count != 29 or empties.visible_instance_count != 1
				or envelopes.visible_instance_count != 1 or puddles.visible_instance_count != 1):
			_fails.append("incident draws disagree with the recorded document state")
		if (copy.hazards.size() != 2 or absf(copy.hazards[0].s - .12) > .05
				or copy.hazards[1].mail or absf(copy.hazards[1].x - wet.x) > .05):
			_fails.append("incident failed to restore the initial mail and puddle poses")
		_floor.replay_t = tape.frames[1][0]
		_floor._replay_step(0.0)
		if copy.hazards.size() != 2 or absf(copy.track.diff(copy.hazards[0].s, mail.s)) > .05:
			_fails.append("incident failed to move the envelope across the wrapped finish line")
		_floor.replay_t = tape.frames[2][0]
		_floor._replay_step(0.0)
		if (not door.visible or not copy.trays[0].active or copy.trays[0].item != 1
				or envelopes.visible_instance_count != 0 or puddles.visible_instance_count != 0 or not copy.hazards.is_empty()):
			_fails.append("incident failed to close the door, respawn the tray or remove expired hazards")
		if copy.tick != 0:
			_fails.append("the replay race was stepped")
	_floor._replay_end()
	_floor.tape = saved
	if _floor.phase != Floor.Phase.CARD or _floor.race != live or _floor._replay_race != null:
		_fails.append("leaving the fixture incident did not restore the live card")


## Check the per-tick recorder through Floor._advance, including state that changes inside a 30 fps frame.
func _event_timing() -> void:
	var floor := Floor.new()
	root.add_child(floor)
	floor._build()
	var signatures: Array = []
	for fps in [30, 120]:
		var race := Race.new({"seed": 2008})
		floor.race = race
		floor.clock = Clock.new(race)
		floor.tape = Replay.new()
		floor.clock.on_tick = func(_cmd: RefCounted) -> void:
			if race.tick == 1:
				for i in range(1, 5):
					race.riders[i].busy = true
				race._emit("busy", race.player())
			elif race.tick == 2:
				for i in range(1, 5):
					race.riders[i].busy = false
				race._emit("perfect", race.player())
			floor._tick()
		for frame in int(fps / 30.0):
			floor._advance(1.0 / float(fps))
		signatures.append([floor.tape.events, floor.tape.best])
		floor.clock.on_tick = Callable()
	if signatures[0] != signatures[1] or signatures[0][0].size() < 2:
		_fails.append("incident event sequence differs at 30 and 120 fps")
	else:
		var event_times := {}
		for e: Array in signatures[0][0]:
			event_times[e[1]["type"]] = e[0]
		if event_times.get("busy") != Race.TICK or event_times.get("perfect") != 2.0 * Race.TICK:
			_fails.append("incident events use frame time instead of their individual ticks")
		if signatures[0][1].get("t") != Race.TICK or signatures[0][1].get("key") != "inc_team_at_work":
			_fails.append("the incident did not score the busy riders on the event's own tick")
	_hud_item_feedback(floor)
	floor.sound_fx.reset()
	floor.queue_free()


## Review 2026-12-22: a newcomer's Cup says how to drift at a corner, until the first drift boost; a save
## with a finished Cup never hears it.
func _drift_tip(floor: Floor) -> void:
	var race: Race = floor.race
	var me: Race.Rider = race.player()
	var was := [me.s, race.time, me.finish, me.stats["driftBoosts"], floor.prefs["chair3d_laps_v2"], floor.mode]
	var corner := -1.0
	var straight := -1.0
	for k in int(race.track.length):
		if corner < 0.0 and absf(race.track.bend(k)) > Hud.TIP_BEND * 1.5:
			corner = k
		if straight < 0.0 and maxf(absf(race.track.bend(k)), absf(race.track.bend(k + Hud.TIP_AHEAD))) < Hud.TIP_BEND * .5:
			straight = k
	race.time = maxf(race.time, 1.0)
	me.finish = 0.0
	me.stats["driftBoosts"] = 0
	floor.mode = "cup"
	floor.prefs["chair3d_laps_v2"] = {"normal_0": []}
	me.s = corner
	if floor.hud.status_note(race, me) != Words.w("tip_drift"):
		_fails.append("a first Cup's corner does not explain DRIFT")
	me.s = straight
	if floor.hud.status_note(race, me) == Words.w("tip_drift"):
		_fails.append("the DRIFT line stays on a straight")
	me.s = corner
	me.stats["driftBoosts"] = 1
	if floor.hud.status_note(race, me) == Words.w("tip_drift"):
		_fails.append("the DRIFT line stays after a drift boost")
	me.stats["driftBoosts"] = 0
	floor.prefs["chair3d_laps_v2"] = {"normal_0": [{"name": "A", "lap": 20000}]}
	if floor.hud.status_note(race, me) == Words.w("tip_drift"):
		_fails.append("a save with a finished Cup is still taught DRIFT")
	me.s = was[0]
	race.time = was[1]
	me.finish = was[2]
	me.stats["driftBoosts"] = was[3]
	floor.prefs["chair3d_laps_v2"] = was[4]
	floor.mode = was[5]


func _hud_item_feedback(floor: Floor) -> void:
	var race: Race = floor.race
	var me: Race.Rider = race.player()
	race.riders[2].id = 9
	me.target = 9
	me.file_seat = 2
	me.lock = 1.0
	if floor.hud.status_note(race, me) != Words.w("note_hr_file") % str(Words.employee(9)["name"]):
		_fails.append("HR target ID 9 in slot 2 is not named")
	me.target = 8
	if floor.hud.status_note(race, me) != Words.w("note_hr_file") % Words.w("note_pending"):
		_fails.append("HR target status trusts a slot containing the wrong driver")
	me.lock = 0.0
	floor.hud.event({"type": "spin", "slot": 0})
	if floor.hud.status_note(race, me) != Words.w("spinout"):
		_fails.append("the collision spin does not say Spinout")
	floor.hud.reset()
	floor.hud.event({"type": "clock", "slot": 0})
	if floor.hud.status_note(race, me) != Words.w("good_start"):
		_fails.append("an earned start boost says nothing")
	floor.hud.reset()
	_drift_tip(floor)
	floor.hud.event({"type": "circle", "slot": 0})
	floor.hud.event({"type": "nitroGain", "slot": 0, "source": "spin", "gain": 26})
	if floor.hud.status_note(race, me) != Words.w("full_circle"):
		_fails.append("the kick release does not say Full Circle over nitro feedback")
	floor.hud.event({"type": "split", "slot": 0, "text": "split"})
	floor.hud.event({"type": "pay", "slot": 0, "key": "Full Circle", "value": 150})
	if floor.hud.status_note(race, me) != "split":
		_fails.append("a split lost priority to an award")
	if Hud.nitro_cells(1.0) != Vector2(1, 0) or Hud.nitro_cells(1.5) != Vector2(1, .5) or Hud.nitro_cells(2.0) != Vector2.ONE:
		_fails.append("the second nitro cell does not fill from one to two charges")
	var mail := Race.Hazard.new()
	mail.owner = 9
	mail.s = race.track.wrap_s(me.s + 3.0)
	mail.x = me.x - 1.0
	mail.seen = 1 << me.id
	race.hazards.append(mail)
	var warning := {"type": "warning", "slot": 1, "item": 1, "source": 9, "tick": race.tick}
	floor.hud.event(warning)
	if floor.hud._warning_active(race):
		_fails.append("an opponent's warning reached slot 0")
	warning["slot"] = 0
	floor.hud.event(warning)
	floor.hud.event({"type": "pay", "slot": 0, "key": "", "value": 5})
	if floor.hud.status_note(race, me) != "✉ ←  %s · %s" % [Words.list("items")[1], Words.w("warning_left")]:
		_fails.append("slot 0's left-hand mail warning lost priority to a pay stamp")
	race.time = race.tick * Race.TICK + .549
	if not floor.hud._warning_active(race):
		_fails.append("the warning ended before 0.55 seconds")
	race.time += .002
	if floor.hud._warning_active(race):
		_fails.append("the warning lasted past 0.55 seconds")


func _touch(hud: Hud, index: int, at: Vector2, down := true) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = down
	hud._input(e)


func _drag(hud: Hud, index: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = at
	hud._input(e)


func _axis(floor: Floor, axis: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = 1
	e.axis = axis
	e.axis_value = value
	floor._input(e)


func _control_inputs() -> void:
	var floor := Floor.new()
	root.add_child(floor)
	floor.start(2008)
	floor.set_process(false)
	var hud: Hud = floor.hud
	hud.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hud.size = Vector2(1792, 828)
	hud.layout.update(hud.size)
	var hits := hud.layout.race_hits
	var stick := hits["stick"]
	var outside := Vector2(-100, -100)
	var used: Array[Race.Cmd] = []
	floor.clock.on_tick = func(cmd: Race.Cmd) -> void: used.append(cmd)

	# Neutral, unused-axis and sub-threshold input must preserve touch auto gas.
	floor.touch_input()
	_axis(floor, JOY_AXIS_LEFT_X, .07)
	_axis(floor, JOY_AXIS_RIGHT_X, 1.0)
	_axis(floor, JOY_AXIS_TRIGGER_RIGHT, .1)
	if floor.device != "touch":
		_fails.append("controller noise disabled touch")
	_axis(floor, JOY_AXIS_LEFT_X, .8)
	if floor.device != "pad":
		_fails.append("meaningful controller steering failed to take over")
	floor._joy_connection_changed(1, false)
	if floor.device != "touch":
		_fails.append("disconnect did not restore touch")
	_axis(floor, JOY_AXIS_TRIGGER_RIGHT, .8)
	_touch(hud, 9, stick.get_center() + Vector2(stick.size.x * .02, 0))
	if floor.device != "touch" or hud.held()["steer"] != 0.0:
		_fails.append("first real touch did not take over or entered the .09 dead zone")
	_drag(hud, 9, stick.end)
	_touch(hud, 10, hits["item"].get_center())
	_touch(hud, 11, hits["nitro"].get_center())
	_touch(hud, 12, hits["recover"].get_center())
	_touch(hud, 13, hits["drift"].get_center())
	floor.count = Race.TICK
	floor._process(Race.TICK)
	if floor.phase != Floor.Phase.RACE or floor.clock.ticks != 0:
		_fails.append("countdown did not reach GO without advancing the race clock")
	floor._process(2 * Race.TICK)
	if used.size() != 2 or used[0].steer != 1.0 or not used[0].gas or not used[0].drift or used[0].back != 0:
		_fails.append("GO lost held countdown steering, drift or touch gas")
	for cmd: Race.Cmd in used:
		if cmd.item or cmd.recover or cmd.nitro:
			_fails.append("an edge pressed before GO was spent on GO")
	for i in [10, 11, 12]:
		_touch(hud, i, outside, false)

	# A second index cannot steal steering or Drift. Dragging over Kick keeps steering.
	_touch(hud, 15, stick.get_center())
	_touch(hud, 16, hits["drift"].get_center())
	_touch(hud, 15, hits["back"].get_center())
	_drag(hud, 9, hits["back"].get_center())
	_touch(hud, 15, outside, false)
	_touch(hud, 16, outside, false)
	floor._controls()
	floor.clock.advance(Race.TICK)
	if used[-1].steer >= 0.0 or not used[-1].drift or used[-1].back != 0:
		_fails.append("drag over Kick or duplicate fingers changed ownership")
	_touch(hud, 9, outside, false)
	_touch(hud, 13, outside, false)
	_touch(hud, 14, hits["back"].get_center())
	floor._controls()
	floor.clock.advance(Race.TICK)
	if used[-1].steer != 0.0 or used[-1].drift or used[-1].back != 1:
		_fails.append("release outside stuck, or Kick was mapped to Drift")
	_touch(hud, 14, outside, false)

	# Count the edges delivered by one physical press and its duplicate events.
	used.clear()
	for action in ["item", "recover", "nitro"]:
		var at: Vector2 = hits[action].get_center()
		_touch(hud, 0, at)
		var mouse := InputEventMouseButton.new()
		mouse.device = InputEvent.DEVICE_ID_EMULATION
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.position = at
		mouse.pressed = true
		hud._input(mouse)
		_touch(hud, 0, at)
		_touch(hud, 1, at)
		_touch(hud, 0, outside, false)
		hud._input(mouse)
		_touch(hud, 1, at)
		_touch(hud, 1, outside, false)
	floor._controls()
	floor.clock.advance(4 * Race.TICK)
	for action: String in Clock.EDGES:
		var count := 0
		for cmd: Race.Cmd in used:
			count += int(cmd.get(action))
		if count != 1:
			_fails.append("%s fired %d times for one touch and its duplicates" % [action, count])

	hud.caption("line", "staff", 2.0)
	hud.event({"type": "split", "slot": 0, "text": "split"})
	var remaining: float = hud._ticker.until - floor.race.time
	_touch(hud, 0, hits["recover"].get_center())
	_touch(hud, 1, stick.end)
	floor.pause()
	hud._process(5.0)
	floor.clock.advance(5.0)
	if hud._cap_t != 2.0 or not is_equal_approx(hud._ticker.until - floor.race.time, remaining):
		_fails.append("pause spent caption or ticker time")
	floor.resume()
	_drag(hud, 1, stick.end)
	floor._controls()
	floor.clock.advance(Race.TICK)
	if used[-1].recover or used[-1].steer != 0.0:
		_fails.append("pause retained a pending edge or held steering")
	_touch(hud, 0, outside, false)
	_touch(hud, 1, outside, false)
	_touch(hud, 0, hits["item"].get_center())
	_touch(hud, 1, hits["drift"].get_center())
	floor._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	if floor.phase != Floor.Phase.PAUSED:
		_fails.append("focus loss failed to pause")
	floor.resume()
	floor._controls()
	floor.clock.advance(Race.TICK)
	if used[-1].drift or used[-1].item:
		_fails.append("focus loss retained a held pad or pending edge")
	floor.leave()
	floor.queue_free()


## Packed float payload and separately retained sound event records for the actual Cup.
func _replay_payload(tape: Replay, race: Race) -> void:
	var bytes := 0
	for f: PackedFloat32Array in tape.frames:
		bytes += f.size() * 4
	var baseline := (1 + race.riders.size() * Replay.RIDER.size() + race.props.size() * Replay.PROP.size()) * 4
	var extra := bytes - baseline * tape.frames.size()
	print("check_chair3d_flow: cup snapshot payload %d bytes (%d added), %d events (%d encoded bytes), peak %d mail/%d puddles" %
			[bytes, extra, tape.events.size(), var_to_bytes(tape.events).size(), _live_hazard_peaks.x, _live_hazard_peaks.y])
	if bytes > 2 * 1024 * 1024 or extra > 512 * 1024:
		_fails.append("the normal Cup incident exceeds its snapshot payload budget")


func _batch(stage: Node3D, label: String) -> MultiMesh:
	var node := stage.get_node_or_null(label) as MultiMeshInstance3D
	if node == null:
		return null
	if node.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or node.multimesh.mesh.get_surface_count() != 1:
		_fails.append("%s adds a shadow pass or more than one draw surface" % label)
	return node.multimesh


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
		_floor._input(ev)
	if _floor.phase != Floor.Phase.MENU or not _floor.inside or not _floor.board.visible:
		_fails.append("the pad's A, B or Start acted through the open Promotion List (phase %d, inside %s)" % [_floor.phase, _floor.inside])
	_floor.board.visible = false
	var sheet: Control = _floor.sheet
	sheet.show_for("", {}, "Lunch Fairy", false)
	sheet._hits.assign({"close": Rect2(), "go": Rect2(), "duel": Rect2()})
	var tab := InputEventKey.new()
	tab.physical_keycode = KEY_TAB
	tab.pressed = true
	for id: String in ["name", "code", "close", "go", "duel", "name"]:
		_floor._input(tab)
		var owner := _floor.get_viewport().gui_get_focus_owner()
		var field: bool = owner == sheet._name if id == "name" else owner == sheet._code
		var good: bool = field if id in ["name", "code"] else owner == null and sheet.focused == id
		if not good:
			_fails.append("IN-06 Tab must reach %s on Form 38A" % id)
	tab.shift_pressed = true
	_floor._input(tab)
	if sheet.focused != "duel":
		_fails.append("IN-06 Shift-Tab must go back from the name to the last button")
	sheet.visible = false


## Payouts remain separate scroll rows beneath the result's reserved stamp.
func _slip_rows() -> void:
	var hud := Hud.new()
	hud.view = _floor
	hud.layout.update(Vector2(1334, 750))
	var slip: Dictionary = _floor.slip
	_floor.slip = {"rows": [["slip_base", 1], ["slip_bonus", 2], ["slip_league", 3], ["slip_fund", -1]],
		"total": 5, "record": "0:59.999"}
	var rows: Array = []
	hud._payout_rows(rows)
	if rows.size() != 5:
		_fails.append("four payout lines and the record did not produce five review rows")
	else:
		for i in 4:
			if rows[i][0][1] != "%+d %s" % [[1, 2, 3, -1][i], Words.w("pln")]:
				_fails.append("payout %d lost its value or its own row" % i)
	var before := Lang.code
	var spent: Array = Hud.Sim.ui("slip_spent")
	for code: String in Lang.CODES:
		Lang.set_code(code)
		var entry := [[Lang.pick(spent[0], spent[1]), ""]]
		for paid_out: bool in [false, true]:
			_floor.slip["spent"] = paid_out
			var displayed: Array = []
			hud._payout_rows(displayed)
			if displayed.size() != rows.size() + int(paid_out) or displayed.has(entry) != paid_out:
				_fails.append("MONEY-06: the slip must show the spent line exactly when the flag is set, in " + code)
	Lang.set_code(before)
	_floor.slip = slip
	hud.free()


func _time_format() -> void:
	for fixture: Array in [[59.99949, "0:59.999"], [59.9995, "1:00.000"], [119.9995, "2:00.000"]]:
		if Hud.clock_text(fixture[0]) != fixture[1] or Words.clock(fixture[0]) != fixture[1]:
			_fails.append("clock did not carry rounded time %.5f across the minute" % fixture[0])
	var goal := {"ms": 60000}
	for fixture: Array in [[59.99949, "stamp_approved", "appeal_approved_by", "−0.001 s"],
			[59.9995, "stamp_filed", "appeal_dead_heat", "0.000 s"],
			[60.00049, "stamp_filed", "appeal_dead_heat", "0.000 s"],
			[60.0005, "stamp_retry", "appeal_denied_by", "+0.001 s"]]:
		var ms := roundi(float(fixture[0]) * 1000.0)
		var verdict := Words.w(fixture[2])
		if verdict.contains("%s"):
			verdict = verdict % "0.001"
		if Appeal.stamp_key(ms, goal) != fixture[1] or Appeal.verdict(ms, goal) != verdict \
				or Words.signed_ms(ms - int(goal["ms"])) != fixture[3]:
			_fails.append("Appeal stamp, verdict or delta disagreed at %.5f" % fixture[0])


## The pause's Restart (ui.js `restart`): the same race from the grid, its clock at 0, a fresh incident
## tape, no standings sheet and no replay left over.
func _restart() -> void:
	_restarted = true
	if int(_floor.race.seed) != _floor.auto_seed:
		_fails.append("the automatic Cup ignored the pinned seed %d" % _floor.auto_seed)
	var old: RefCounted = _floor.tape
	var setup: Dictionary = _floor.race.cup_config
	_floor.hud.layout.update(_floor.hud.size)
	_floor.touch_input()
	var old_hits: Dictionary[String, Rect2] = _floor.hud.layout.race_hits
	_touch(_floor.hud, 0, old_hits["recover"].get_center())
	_touch(_floor.hud, 1, old_hits["stick"].end - Vector2.ONE)
	_floor.pause()
	if _floor.phase != Floor.Phase.PAUSED:
		_fails.append("the cup did not pause at %.1f s" % _floor.race.time)
		return
	_floor.standings = true  # as if the sheet had been up: Restart must clear it
	_floor.duel = not _floor.duel
	_floor.cup_level = "director"
	_floor.press("restart")
	_floor.duel = setup.duel
	_floor.cup_level = setup.level
	if _floor.phase != Floor.Phase.COUNT or _floor.race == null or _floor.race.time != 0.0:
		_fails.append("Restart did not go back to the countdown at 0 s (phase %d)" % _floor.phase)
	elif not is_same(_floor.race.cup_config, setup) or _floor.race.duel != setup.duel:
		_fails.append("Restart did not reuse the Cup setup")
	if _floor.tape == null or _floor.tape == old or not _floor.tape.frames.is_empty():
		_fails.append("Restart did not start a fresh incident tape")
	if _floor.standings or _floor._replay_race != null or _floor.replay_t != 0.0:
		_fails.append("Restart left the standings or the replay's state behind")

	_drag(_floor.hud, 1, old_hits["stick"].position)
	if not _floor.clock._queue.is_empty() or _floor.hud.held() != {"steer": 0.0}:
		_fails.append("Restart retained a pressed edge or the old steering finger")
	_touch(_floor.hud, 0, Vector2.ZERO, false)
	_touch(_floor.hud, 1, Vector2.ZERO, false)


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
	if ap.get("seed", 0) != Floor.APPEAL_SEED:
		_fails.append("the Appeal result did not report the effective seed")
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
	for i in 64:  # two full hazard batches at each snapshot, for a worst case of the default pools
		var p := Race.Hazard.new()
		p.mail = i < 32
		p.life = 1.0
		long_race.hazards.append(p)
	for i in 30 * 300:  # five minutes of snapshots, a scored moment at 60 s
		long_race.tick = i * Tape.EVERY
		long_race.time = i / 30.0
		tape.capture(long_race)
		if i == 1800:
			tape.note({"type": "circle", "slot": 0, "tick": long_race.tick}, long_race)
	var clip: Vector2 = tape.clip()
	if tape.frames.size() > Tape.MAX_FRAMES or tape.frames.size() > 30 * 30:
		_fails.append("the incident tape kept %d snapshots of a five-minute race (it must prune)" % tape.frames.size())
	elif absf(clip.x - (60.0 - Tape.BEFORE)) > .1 or absf(clip.y - (60.0 + Tape.AFTER)) > .1:
		_fails.append("the pruned tape lost the best clip: %s" % clip)
	var bytes := 0
	for f: PackedFloat32Array in tape.frames:
		bytes += f.size() * 4
	print("check_chair3d_flow: five-minute snapshot payload %d bytes in %d frames" % [bytes, tape.frames.size()])
	if bytes > 2 * 1024 * 1024:
		_fails.append("the five-minute tape exceeds its snapshot payload budget")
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
	var board_key := "specialist_0"
	var laps: Array = _floor.prefs.chair3d_laps_v2[board_key]
	if laps.size() != 1 or int(laps[0].lap) != roundi(float(_results[0].get("best_lap", 0.0)) * 1000.0):
		_fails.append("the Cup's best lap is missing from the Specialist board: %s" % str(laps))
	else:
		_floor._post_lap(board_key, laps[0].merged({"lap": laps[0].lap + 500, "chair": 1}, true))
		_floor._post_lap(board_key, laps[0].merged({"lap": laps[0].lap - 500, "name": "Kolega", "chair": 2}, true))
		laps = _floor.prefs.chair3d_laps_v2[board_key]
		if laps.size() != 2 or laps[0].name != "Kolega" or laps[1].lap != laps[0].lap + 500:
			_fails.append("the Promotion List did not keep one fastest row per name: %s" % str(laps))
	_damaged()
	var kept := {}
	var writes := [0]  # the host confirms a purchase with one write
	var approve := [false]
	_floor.remember.connect(func(k: String, v: Variant) -> void:
		kept[k] = v
		writes[0] += 1)
	_floor.buy_chair = func(setup: Dictionary, balance: int) -> bool:
		if not approve[0]:
			return false
		kept.merge({"chair3d_setup": setup, "chair3d_balance": balance}, true)
		writes[0] += 1
		return true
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
	if not g.visible or _floor.chair == 3 or _floor.prefs.get("chair3d_balance") != 3000:
		_fails.append("a refused Procurement purchase must leave its confirmation available")
	approve[0] = true
	g.press("equip")
	if writes[0] != 1:
		_fails.append("a purchase and its debit reached the save in %d writes, not one (R19-G4)" % writes[0])
	var setup: Dictionary = kept.get("chair3d_setup", {})
	if int(kept.get("chair3d_balance", -1)) != 500 or not 3 in (setup.get("owned", []) as Array) or _floor.chair != 3:
		_fails.append("buying Audit Sprint for 2500 of 3000 did not keep 500, own it and equip it: %s" % kept)
	_floor.test_drive(2, 5, 3)
	if _floor._launch_frames > 0:
		if not _floor.menu.preparing or not _floor.menu.visible:
			_fails.append("cold test drive did not show its loading card")
		_floor._menu_step(.016)
		_floor._menu_step(.016)
	if _floor.race == null or not _floor.race.trial or _floor.race.player().chair != 5:
		_fails.append("the test drive does not race the look alone")
	elif _floor.stage.get_node_or_null("DocumentTrays") != null:
		_fails.append("the test drive built the Cup document pools")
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
	_time_format()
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

	# The Appeal started above is left before the quit, and the audio thread gets real time to drop the
	# stopped streams (--fixed-fps runs frames faster than it mixes): a playback still on the server when
	# the engine exits is reported as leaked, which CI read as a failure (#1692).
	_floor.leave()
	await _page_motion()
	await _layout_matrix()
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


func _mouse_action(owner: Control, at: Vector2, down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	ev.position = at
	owner._input(ev)


func _menu_key(floor: Floor, code: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = down
	floor._input(ev)


func _menu_pad(floor: Floor, button: JoyButton, down: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = down
	floor._input(ev)


func _page_motion() -> void:
	var saved := Access.calm
	Access.calm = false
	var floor := Floor.new()
	floor.off = PackedStringArray(["floor", "office"])
	root.add_child(floor)
	floor.open()
	floor.set_process(false)
	floor.menu.set_process(false)
	floor.hud.set_process(false)
	await process_frame
	await process_frame
	var menu: Control = floor.menu
	var race_hit: Rect2 = menu._hits["race"]
	_mouse_action(menu, race_hit.get_center(), true)
	menu._process(Motion.PRESS)
	await process_frame
	if floor.phase != Floor.Phase.MENU or menu.motion.inset("race", false) != 2.0 or menu._hits["race"] != race_hit:
		_fails.append("press animated the lobby hit or started a race before release")
	_mouse_action(menu, race_hit.end + Vector2(20, 0), false)
	menu._process(Motion.RELEASE)
	if not menu.motion.button.is_empty() or not menu.motion.pending.is_empty():
		_fails.append("a release outside the lobby button did not return to rest")
	_mouse_action(menu, race_hit.get_center(), true)
	_mouse_action(menu, race_hit.get_center(), false)
	menu._process(Motion.EXIT * .5)
	if floor.phase != Floor.Phase.MENU or menu.motion.pending != "race":
		_fails.append("the lobby did not hold its phase through card exit")
	floor._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	menu._process(Motion.EXIT)
	if floor.phase != Floor.Phase.MENU or not menu.motion.pending.is_empty():
		_fails.append("focus loss allowed an interrupted lobby exit to start a race")

	_menu_key(floor, KEY_DOWN, true)
	if menu.focused != "race":
		_fails.append("the keyboard did not focus Race first")
	_menu_key(floor, KEY_ENTER, true)
	floor._sheet("board")
	await process_frame
	await process_frame
	_menu_key(floor, KEY_ENTER, false)
	if not floor.board.visible or floor.phase != Floor.Phase.MENU:
		_fails.append("a held key leaked through an opened modal")
	_menu_pad(floor, JOY_BUTTON_B, true)
	_menu_pad(floor, JOY_BUTTON_B, false)
	if floor.board.visible:
		_fails.append("the pad could not close the Promotion List")
	await process_frame
	await process_frame

	var saves: Array[Dictionary] = []
	floor.remember_all.connect(func(values: Dictionary) -> void: saves.append(values))
	menu.focused = "race"
	_menu_key(floor, KEY_DOWN, true)
	_menu_key(floor, KEY_ENTER, true)
	if floor.cup_level != "specialist":
		_fails.append("the level changed before keyboard release")
	_menu_key(floor, KEY_ENTER, false)
	_menu_pad(floor, JOY_BUTTON_DPAD_DOWN, true)
	_menu_pad(floor, JOY_BUTTON_A, true)
	_menu_pad(floor, JOY_BUTTON_A, false)
	var setting := "input_devices/pointing/emulate_mouse_from_touch"
	var original: bool = ProjectSettings.get_setting(setting)
	ProjectSettings.set_setting(setting, false)
	for down: bool in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.pressed = down
		touch.position = menu._hits["director"].get_center()
		menu._input(touch)
	ProjectSettings.set_setting(setting, original)
	if saves != [{"chair3d_level": "intern", "chair3d_duel": false},
			{"chair3d_level": "specialist", "chair3d_duel": false},
			{"chair3d_level": "director", "chair3d_duel": false}]:
		_fails.append("level selection did not save once per keyboard, pad and touch release")

	var id := floor.rider_id
	_menu_pad(floor, JOY_BUTTON_DPAD_RIGHT, true)
	_menu_pad(floor, JOY_BUTTON_DPAD_RIGHT, false)
	floor._menu_step(Motion.DRIVER * .25)
	if floor.rider_id == id or floor.lobby.rider_id != id:
		_fails.append("the equipped driver or the animated occupant changed at the wrong time")
	floor._menu_step(Motion.DRIVER * .25)
	if floor.lobby.rider_id != floor.rider_id or not is_equal_approx(floor.lobby._turn, deg_to_rad(8.0)):
		_fails.append("the lobby did not change occupant at 90 ms with an 8-degree turn")
	floor._menu_step(Motion.DRIVER * .5)
	if floor.lobby._turn != 0.0:
		_fails.append("the lobby switch did not settle by 180 ms")

	floor._sheet("garage")
	floor.garage.press("tab2")
	floor.garage._process(Motion.TAB * .5)
	if floor.garage._tab_at <= 1.0 or floor.garage._tab_at >= 2.0:
		_fails.append("Procurement underline did not travel between tab selections")
	floor.garage._process(Motion.TAB * .5)
	if floor.garage._tab_at != 2.0:
		_fails.append("Procurement underline did not settle by 130 ms")
	floor.garage.press("close")
	await process_frame
	await process_frame

	for i in 2:
		_mouse_action(menu, race_hit.get_center(), true)
		_mouse_action(menu, race_hit.get_center(), false)
		floor.leave()
		menu._process(Motion.EXIT)
		if floor.inside or floor.stage != null or not menu.motion.pending.is_empty():
			_fails.append("closing the floor left a scheduled lobby transition")
		floor.open()
		floor.set_process(false)
		await process_frame
		await process_frame
	_menu_pad(floor, JOY_BUTTON_A, true)
	if floor.phase != Floor.Phase.MENU:
		_fails.append("the pad activated Race on press")
	_menu_pad(floor, JOY_BUTTON_A, false)
	menu._process(Motion.EXIT)
	if floor.phase != Floor.Phase.COUNT:
		_fails.append("the pad did not start the countdown after release")
	else:
		if floor.race.cup_config.level != "director" or floor.race.cup_config.rules != "v2":
			_fails.append("the next Cup did not use the saved Director level and v2 rules")
		floor._view.stretch = false
		for pixels: Vector2i in [Vector2i(1792, 828), Vector2i(1080, 1920)]:
			floor._vp.size = pixels
			for t: float in [0.0, .51, 1.019]:
				floor.count = Floor.COUNT_S - t
				floor._process(0.0)
				var bounds := _project_employee(floor.stage.riders[0], floor.stage.camera)
				if floor.stage._mode != "caster" or not Rect2(Vector2.ZERO, Vector2(pixels)).encloses(bounds):
					_fails.append("caster clipped the full chair at %.3f s in %s" % [t, pixels])
			floor.count = Floor.COUNT_S - 1.021
			floor._process(0.0)
			if floor.stage._mode == "caster":
				_fails.append("caster survived the 1.02-second handoff")
		Access.calm = true
		floor.count = Floor.COUNT_S
		floor._process(0.0)
		if floor.stage._mode == "caster" or floor.stage._pulse != 0.0 or RiderRig.cloth_off:
			_fails.append("calm did not bypass caster and pulse independently of cloth quality")

		_menu_pad(floor, JOY_BUTTON_START, true)
		_menu_pad(floor, JOY_BUTTON_START, false)
		await process_frame
		await process_frame
		if floor.phase != Floor.Phase.PAUSED or floor.hud._pads.keys() != ["resume", "restart", "station", "guide", "leave"]:
			_fails.append("pause did not show its five actions")
		else:
			var guide_at: Vector2 = floor.hud._pads["guide"].get_center()
			_mouse_action(floor.hud, guide_at, true)
			if floor.nitro_guide:
				_fails.append("Nitro Guide opened on press")
			_mouse_action(floor.hud, guide_at, false)
			await process_frame
			await process_frame
			if not floor.nitro_guide or floor.hud._pads.keys() != ["guide_back"]:
				_fails.append("Nitro Guide did not replace the pause actions")
			_menu_pad(floor, JOY_BUTTON_B, true)
			_menu_pad(floor, JOY_BUTTON_B, false)
			await process_frame
			await process_frame
			_menu_key(floor, KEY_ESCAPE, true)
			_menu_key(floor, KEY_ESCAPE, false)
			if floor.phase != Floor.Phase.COUNT or floor.nitro_guide or floor.count != Floor.COUNT_S:
				_fails.append("leaving the guide and resuming spent countdown time")
	if Motion.cue_pose(0.0, true, false) != Vector2(1.12, 1.0) \
			or Motion.cue_pose(Motion.COUNT, true, false) != Vector2(1.0, 0.0) \
			or Motion.cue_pose(.28, false, false) != Vector2.ONE \
			or not is_zero_approx(Motion.cue_pose(.42, false, false).y) \
			or Motion.cue_pose(.09, true, true) != Vector2.ONE:
		_fails.append("count or GO motion missed one of its timing anchors")
	floor.open()
	floor.press("intern")
	floor.press("race")
	if floor.phase != Floor.Phase.COUNT or floor.race.cup_config.level != "intern":
		_fails.append("switching to Intern before a subsequent Cup did not change the grid")
	else:
		var starts := [0]
		floor.started.connect(func(_again: bool) -> void: starts[0] += 1)
		floor._process(Floor.COUNT_S)
		floor.pause()
		floor.press("restart")
		floor._process(Floor.COUNT_S)
		if starts[0] != 1 or floor.race.cup_config.level != "intern":
			_fails.append("Restart changed the level or booked another Cup at GO")
		floor.phase = Floor.Phase.CARD
		floor.again()
		floor._process(Floor.COUNT_S)
		if starts[0] != 2 or floor.race.cup_config.level != "intern":
			_fails.append("Race Again did not book a new Cup at the chosen level")

	floor.leave()
	floor.free()
	Access.calm = saved


## Full pixel resolutions exercise ScreenPoints' known-phone rows. Android injections use
## representative density and insets. Physical A56 and Nothing measurements belong to the device pass.
func _layout_matrix() -> void:
	var floor := Floor.new()
	root.add_child(floor)
	floor._build()
	floor.set_process(false)
	floor._view.stretch = false
	if SharedArt.ready():
		floor._show_lobby()
	var controls: Array[Control] = [floor.menu, floor.garage, floor.board, floor.sheet, floor.hud]
	var layout: RefCounted = floor.menu.layout
	layout.audit_text = true
	var saved := [Lang.code, Access.text_scale, Access.left_handed, Access.calm]
	var fixtures := {
		"iPhone 11": [Vector2(1792, 828), Vector2(800, 393)],
		"6.1 inch": [Vector2(2532, 1170), Vector2(750, 369)],
		"iPhone 16 Pro": [Vector2(2622, 1206), Vector2(750, 381)],
		"Compact": [Vector2(2340, 1080), Vector2(680, 339)],
		"SE": [Vector2(1334, 750), Vector2(667, 375)],
		"4:3 tablet": [Vector2(2732, 2048), Vector2(1366, 1004)],
		"portrait reel": [Vector2(1080, 1920), Vector2.ZERO],
		"A56 proxy": [Vector2(2340, 1080), Vector2.ZERO, 450, Rect2(88, 0, 2196, 1032)],
		"Nothing proxy": [Vector2(2400, 1080), Vector2.ZERO, 400, Rect2(96, 0, 2236, 1036)],
	}
	var rows: Array = []
	for i in 25:
		rows.append({"name": "Zażółć Ja" if i == 24 else "Ł Ż ź ą ę %d" % i, "lap": 59999 + i, "chair": i % 6})
	floor.menu.trial_best = 59.999
	floor.menu.rider_id = 9
	floor.promo_t = 3.0
	floor.device = "touch"
	var cases := 0
	for fixture: String in fixtures:
		var spec: Array = fixtures[fixture]
		var pixels: Vector2 = spec[0]
		var measured := ScreenPoints.measure(pixels)
		if spec.size() == 4:
			measured["pt"] = ScreenPoints.android_pt(int(spec[2]), 1.0)
			measured["safe"] = spec[3]
		var expected: Vector2 = spec[1]
		for control: Control in controls:
			control.set_anchors_preset(Control.PRESET_TOP_LEFT)
			control.position = Vector2.ZERO
			control.size = pixels
			control.show()
		layout.update(pixels, measured)
		if floor.lobby != null:
			_layout_lobby(floor, layout, fixture)
		for lang: String in ["pl", "en"]:
			Lang.set_code(lang)
			for scale: float in [1.0, Access.LARGE_TEXT]:
				Access.text_scale = scale
				for handed: bool in [false, true]:
					Access.left_handed = handed
					for calm: bool in [false, true]:
						Access.calm = calm
						cases += 1
						layout.update(pixels, measured)
						if expected != Vector2.ZERO and layout.points != expected:
							_fails.append("%s measured %s safe points, expected %s" % [fixture, layout.points, expected])
						var tag := "%s %s %.2f handed=%s calm=%s" % [fixture, lang, scale, handed, calm]
						await _layout_views(floor, layout, rows, controls, tag)
	Lang.set_code(saved[0])
	Access.text_scale = saved[1]
	Access.left_handed = saved[2]
	Access.calm = saved[3]
	for failure: String in layout.text_audit:
		_fails.append("layout text " + failure)
	floor.queue_free()
	await process_frame
	print("check_chair3d_flow: layout matrix %d variants across %d fixtures" % [cases, fixtures.size()])


func _layout_views(floor: CanvasLayer, layout: RefCounted, rows: Array, controls: Array[Control], tag: String) -> void:
	floor.garage.hide()
	floor.sheet.hide()
	floor.board.hide()
	floor.phase = Floor.Phase.MENU
	floor.cup_level = "director"
	floor.menu.queue_redraw()
	await process_frame
	await process_frame
	_layout_hits(floor.menu._hits, layout, tag + " menu.gd", true, 44.0)
	if floor.menu._hits.size() != 11:
		_fails.append(tag + " lobby menu is missing actions")
	floor.menu.after_hours = true
	floor.menu.queue_redraw()
	await process_frame
	await process_frame
	_layout_hits(floor.menu._hits, layout, tag + " after-hours menu")
	if not floor.menu._hits.has("race") or not floor.menu._hits.has("board") or floor.menu._hits.has("trial") or floor.menu._hits.has("director"):
		_fails.append(tag + " after-hours Trial and Leaderboard actions are missing or duplicated")
	floor.menu.after_hours = false
	floor.menu.queue_redraw()
	await process_frame
	await process_frame
	layout.sheet_audit.clear()
	floor.board.show_boards({}, [], "", "specialist", false, {})
	await process_frame
	await process_frame
	if floor.board._hits.keys() != ["intern", "specialist", "director", "previous", "modifier", "close"]:
		_fails.append(tag + " empty Promotion List has extra actions")
	var covered: Rect2 = floor.menu_sheet_rect()
	for hit: Rect2 in floor.menu._hits.values():
		if hit.intersects(covered):
			_fails.append(tag + " Promotion List cuts across a visible lobby action")
	var empty_fill: Color = layout.sheet_audit.get(floor.board, Color.TRANSPARENT)
	if empty_fill.a != 1.0:
		_fails.append(tag + " empty Promotion List is translucent")
	layout.sheet_audit.clear()
	floor.garage.open({"id": 9, "chair": 0, "owned": [0, 1, 2], "balance": 2500}, 0)
	floor.board.show_boards({"specialist_0": rows}, rows, "Zażółć Ja", "specialist", false, {})
	floor.sheet.show_for("Zażółć Ja", {}, "Applicant", true)
	floor.race = Race.new()
	floor.race.player().finish = 59.999
	floor.race.player().laps.assign([20.0, 19.0, 20.999])
	floor.phase = Floor.Phase.PAUSED
	for control: Control in controls:
		control.queue_redraw()
	await process_frame
	await process_frame
	for sheet: Control in [floor.garage, floor.board, floor.sheet]:
		var fill: Color = layout.sheet_audit.get(sheet, Color.TRANSPARENT)
		if fill.a != 1.0:
			_fails.append(tag + " " + sheet.get_script().resource_path.get_file() + " sheet is translucent")
	for control: Control in controls:
		if control == floor.menu:
			continue
		var hits: Dictionary = control._pads if control == floor.hud else control._hits
		_layout_hits(hits, layout, tag + " " + control.get_script().resource_path.get_file(), true,
			44.0 if control == floor.board else 48.0)
	floor.press("guide")
	await process_frame
	await process_frame
	_layout_hits(floor.hud._pads, layout, tag + " pause guide")
	floor.press("guide_back")
	var form: Dictionary = floor.sheet._hits.duplicate()
	form["name"] = Rect2(floor.sheet._name.position, floor.sheet._name.size)
	form["code"] = Rect2(floor.sheet._code.position, floor.sheet._code.size)
	_layout_hits(form, layout, tag + " Form 38A with fields")
	if floor.board._pinned != 24:
		_fails.append(tag + " Promotion List did not pin the player outside the visible rows")
	floor.board.activate("previous")
	await process_frame
	await process_frame
	if floor.board._hits.has("modifier") or floor.board._board_key() != "previous":
		_fails.append(tag + " Previous Cups exposes an active modifier")
	floor.board._scroll(25)
	await process_frame
	await process_frame
	if floor.board._last != 25 or floor.board._pinned != -1:
		_fails.append(tag + " Promotion List cannot scroll to its last row")
	floor.garage.press("tab1")
	floor.garage.press("opt3")
	floor.garage.press("equip")
	floor.sheet.show_for("Zażółć Ja", {"time": 59.999, "splits": [12.0, 20.0, 44.0],
		"goal": {}}, "Applicant", false)
	floor.phase = Floor.Phase.CARD
	floor.standings = false
	floor.slip = {"rows": [["slip_base", 1], ["slip_bonus", 2], ["slip_league", 3], ["slip_fund", -1]],
		"total": 5, "record": "0:59.999"}
	floor.hud.queue_redraw()
	await process_frame
	await process_frame
	for rank in [1, 2, 8]:
		var me: Race.Rider = floor.race.player()
		me.rank = rank
		var expected_key := "verdict_1" if rank == 1 else ("verdict_2" if rank == 2 else "verdict_last")
		if Hud.verdict_key(rank, 8) != expected_key:
			_fails.append(tag + " wrong Cup verdict for place %d" % rank)
		floor.prefs = {} if rank == 8 else {"chair3d_balance": 10000000}
		floor.result = {"pb_delta_ms": -1001}
		var body: Array = []
		var stamp: String = floor.hud._cup_card(body, floor.race, me)
		var data: Dictionary = {}
		for row: Array in body:
			for values: Array in row:
				data[values[0]] = values[1]
		if data.get(Words.w("result_time")) != "0:59.999" or data.get(Words.w("result_pb_delta")) != "−1.001 s" \
				or not data.has(Words.w("result_bonus")) or not data.has(Words.w("result_city")) \
				or data.has(Words.w("result_balance")) != (rank != 8):
			_fails.append(tag + " result values merged, missing or invented")
		var g: Dictionary = layout.review(false, false, false)
		var box: Rect2 = floor.hud.stamp_box(stamp, g["stamp"], 1.0)["bounds"]
		if not g["stamp"].encloses(box) or box.intersects(g["header"]) or box.intersects(g["body"]):
			_fails.append(tag + " stamp left its reserved box")
		floor.hud._scroll = 0
		floor.hud.queue_redraw()
		await process_frame
		await process_frame
		_layout_hits(floor.hud._pads, layout, tag + " Cup review P%d" % rank)
		if floor.hud._pads.has("incident") or not floor.hud._pads.has("standings") or floor.hud._pads["again"].position.y == floor.hud._pads["standings"].position.y:
			_fails.append(tag + " Cup actions misplaced or an unavailable incident appeared")
	_layout_hits(floor.garage._hits, layout, tag + " chair confirmation")
	floor.garage.press("tab2")
	var review_form: Dictionary = floor.sheet._hits.duplicate()
	review_form["code"] = Rect2(floor.sheet._code.position, floor.sheet._code.size)
	_layout_hits(review_form, layout, tag + " Form 38A review")
	var me: Race.Rider = floor.race.player()
	me.stats["awards"] = {"Apex": 10, "Back Pay": 20, "Fast Track": 40, "Full Circle": 60,
		"Handshake": 100, "Landing": 5, "Overtime": 12, "Paper Cut": 15, "Refund": 25, "Transfer": 30,
		"Zażółć gęślą jaźń podczas ostatniego okrążenia": 110}
	var rival: Race.Rider = floor.race.riders[1]
	rival.finish = me.finish + .001
	rival.lap = 2
	if Hud.standing_time(rival, me, false) != "+0.001 s":
		_fails.append(tag + " standings lost a finished rival's gap")
	floor.race.riders[2].lap = 2
	if Hud.standing_time(floor.race.riders[2], me, false) != Words.w("result_lap") % [2, 3]:
		_fails.append(tag + " standings lost an unfinished rival's current lap")
	floor.press("standings")
	floor.hud.queue_redraw()
	await process_frame
	await process_frame
	_layout_hits(floor.hud._pads, layout, tag + " standings")
	if floor.hud._scroll_max <= 0:
		_fails.append(tag + " standings did not expose scrolling for the long award list")
	floor.hud.scroll_results(999)
	await process_frame
	await process_frame
	if floor.hud._scroll != floor.hud._scroll_max or floor.hud._pads.has("scroll_down"):
		_fails.append(tag + " standings could not reach the last award")
	_layout_hits(floor.hud._pads, layout, tag + " standings last award")
	_layout_hits(floor.garage._hits, layout, tag + " kit")
	floor.phase = Floor.Phase.PROMO
	floor.hud.clean = true
	for rank in [1, 2, 8]:
		floor.race.player().rank = rank
		floor.hud.queue_redraw()
		await process_frame
		await process_frame
		_layout_hits(floor.hud._pads, layout, tag + " promotion", false)

	floor.clean = false
	floor.hud.clean = false
	floor.phase = Floor.Phase.RACE
	floor.hud.queue_redraw()
	await process_frame
	await process_frame
	_layout_hits(floor.hud._pads, layout, tag + " driving")
	_race_layout(layout, tag)
	var expected: Dictionary[String, Rect2] = {}
	for key in ["pause", "stick", "back", "item", "nitro", "drift", "brake", "recover"]:
		expected[key] = layout.race_hits[key]
	if floor.hud._pads != expected:
		_fails.append(tag + " driving hits differ from their layout rectangles")
	floor.race.player().snag = 1.0
	floor.hud.queue_redraw()
	await process_frame
	await process_frame
	if floor.hud._pads.get("recover") != layout.race_hits["recover_wide"]:
		_fails.append(tag + " a snag did not expand the Recover action")
	floor.hud.clean = true
	floor.hud.queue_redraw()
	await process_frame
	await process_frame
	if not floor.hud._pads.is_empty():
		_fails.append(tag + " clean reel retained driving hits")
	floor.hud.clean = false
	floor.race = Race.new({"trial": true, "appeal": true})
	if floor.hud._race_actions(floor.race.player(), true).has("item"):
		_fails.append(tag + " solo mode kept an item hit area")
	floor.race.player().finish = 59.999
	floor.race.player().splits.assign([12.0, 20.0, 44.0])
	floor.slip = {}
	floor.result = {"goal": Appeal.read_code(WEB_CODE)}
	floor.phase = Floor.Phase.CARD
	floor.standings = false
	floor.hud.queue_redraw()
	await process_frame
	await process_frame
	_layout_hits(floor.hud._pads, layout, tag + " Appeal review")


func _race_layout(layout: Layout, tag: String) -> void:
	var w := layout.points.x
	var h := layout.points.y
	var compact := h < 356.0
	var wide := minf(320.0, w - 432.0)
	var expected := {
		"pause": Rect2(8, 8, 48, 48), "standing": Rect2(64, 8, 144, 52),
		"map": Rect2(8, 64, 64, 64) if compact else Rect2(8, 68, 88, 88),
		"ticker": Rect2((w - wide) * .5, 8, wide, 48),
		"back": Rect2(12, h - (184.0 if compact else 192.0), 128, 52),
		"stick": Rect2(8, h - (120.0 if compact else 128.0), 236, 120),
		"stick_face": Rect2(20, h - 64, 212, 48),
		"item": Rect2(w - 104, h - 268, 96, 56), "nitro": Rect2(w - 96, h - 200, 88, 84),
		"drift": Rect2(w - 96, h - 104, 88, 96), "brake": Rect2(w - 196, h - 80, 88, 72),
		"recover": Rect2(w - 196, h - 140, 48, 48),
		"speed": Rect2((w - 104) * .5, h - 52, 104, 44),
	}
	for key: String in expected:
		var r: Rect2 = expected[key]
		if Access.left_handed and key in ["map", "back", "stick", "stick_face", "item", "nitro", "drift", "brake", "recover"]:
			r.position.x = w - r.end.x
		if layout.race_hits[key] != layout.rect(r.position.x, r.position.y, r.size.x, r.size.y):
			_fails.append(tag + " %s differs from the A04 point geometry" % key)
	# Review 2026-12-21, OP21-D1: the numbers above copy the layout's own, so also ask that no control
	# lies on the floor plan, in either hand.
	for key: String in ["pause", "standing", "ticker", "back", "stick", "item", "nitro", "drift", "brake", "recover", "recover_wide", "speed", "skip"]:
		if layout.race_hits["map"].intersects(layout.race_hits[key]):
			_fails.append(tag + " %s covers the race mini-map" % key)


func _layout_lobby(floor: CanvasLayer, layout: RefCounted, fixture: String) -> void:
	floor._vp.size = Vector2i(layout.viewport)
	var cards: Dictionary = layout.menu()
	var names := ["card", "picker"]
	for i in names.size():
		var card: Rect2 = cards[names[i]]
		if not layout.safe.encloses(card):
			_fails.append("%s lobby %s is outside the safe area" % [fixture, names[i]])
		for j in range(i):
			if card.intersects(cards[names[j]]):
				_fails.append("%s lobby %s overlaps %s" % [fixture, names[i], names[j]])
	var lobby: Node3D = floor.lobby
	for id in 10:
		for chair in 6:
			lobby.seat(id, chair)
			for time: float in [0.0, 0.5, 2.0, 5.0, 9.0]:
				lobby.t = time
				floor._menu_step(0.0)
				var employee := _project_employee(lobby._me, lobby.camera)
				if not employee.has_area():
					_fails.append("%s lobby employee %d has no projected bounds" % [fixture, id])
					continue
				for key: String in names:
					if employee.intersects(cards[key]):
						_fails.append("%s lobby %s %s overlaps employee %d on chair %d %s at %.1f s" %
							[fixture, key, cards[key], id, chair, employee, time])


func _project_employee(employee: Node3D, camera: Camera3D) -> Rect2:
	var low := Vector2(INF, INF)
	var high := -low
	for mesh: MeshInstance3D in employee.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null or not mesh.is_visible_in_tree():
			continue
		var bounds := mesh.get_aabb()
		for i in 8:
			var point := camera.unproject_position(mesh.global_transform * bounds.get_endpoint(i))
			low = low.min(point)
			high = high.max(point)
	return Rect2(low, high - low) if low.is_finite() and high.is_finite() else Rect2()


func _layout_hits(hits: Dictionary, layout: RefCounted, at: String, size_check := true, hit_pt := 48.0) -> void:
	if hits.is_empty():
		_fails.append(at + " produced no hit rectangles")
	var area: Rect2 = layout.safe
	var names := hits.keys()
	for i in names.size():
		var hit: Rect2 = hits[names[i]]
		if not hit.has_area() or not area.grow(0.51).encloses(hit) or hit != Layout.snap(hit):
			_fails.append("%s %s has invalid bounds %s in %s" % [at, names[i], hit, area])
		if size_check and minf(hit.size.x, hit.size.y) < floorf(hit_pt * layout.pt) - 1.0:
			_fails.append("%s %s is smaller than %d pt: %s" % [at, names[i], hit_pt, hit])
		for j in range(i):
			if hit.intersects(hits[names[j]]):
				_fails.append("%s %s overlaps %s" % [at, names[i], names[j]])
