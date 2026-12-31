extends "res://scripts/activity.gd"
## Bokiem na Narodowym, the place (docs/plans/2026-12-26-drift-rebuild.md; first built 2026-11-27): the inside of the
## National Stadium, far off the map at PLACE (the club, the lounge and THE TAPCZAN hold the other three corners). An
## activity of the kit with no call of its own: the DEV page's BOKIEM button or `--drift=free` starts the practice, the
## quest on top of it is drift_event.gd's. The driving, its camera, points and screen are drift_drive.gd's.
##   - Inside: the city's HUD aside, the player's car waiting at its spot with its process off, sfx.gd's engine and
##     tyres on the stadium's own car, the camera through the venue owner (venues.gd `view`, main.gd's camera line).
##   - The floor (one mesh, the actors' material): the asphalt, the track's own road and islands, the painted line of
##     drift_line.gd, the start and finish. What can be knocked over stands on it by itself (drift_yard.gd).
##   - The Stadion Narodowy round it (drift_venue.gd builds it on the first visit): two tiers in red and white, the
##     roof ring and the spire with its screen cube, the crowd (one MultiMesh, the tier's cap, phones at night, a wave
##     round the bowl on a big bank or a zone), the LED ring and banners with parody sponsors (drift_tracks.json
##     `boards`), the islands with their stages, screens and flame jets (FLAME_* , a pool fired by a zone).
##   - Four tracks (drift_tracks.json, dressed by drift_dress.gd) share it: `lay` changes the floor's and the bowl's
##     meshes, the jets and what is solid. drift_picker.gd is where the player chooses.
##   - Light: the bowl, crowd and boards are unshaded (drift_venue.gdshader: the time of day from the city's
##     globals); the floor and the cars, in the actors' lit material, get the venue's own floodlight at night (a
##     DirectionalLight3D with no shadow, FLOOD_* , on only inside); the sun lights them by day. Only the cars cast shadows.
##   - Tiers (tiers.gd DRIFT, read on each run): smoke 64 / 40 / 24 (tyre_smoke.gd), crowd 1,500 / 900 / 400, flames.
## Flags (dev_flags.gd): --drift=free (straight into the practice), --drift=free:bot (it drives itself), --drift=0 (no
## stadium). With any of them the run's lines are logged ("drift: ...").
## Add-ons: Beehave and Dialogue Manager not used (a car and a score; no NPC, no conversation).

const DriftLine := preload("res://scripts/drift_line.gd")
const Skids := preload("res://scripts/skids.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Models := preload("res://scripts/models.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

## The place, the driving and its screen: 4,000 lines loaded as the player first goes in, not with the game
## (check_load_memory.gd). Nothing here may ask for one of them before the visit (check_architecture.py, OPENED_LATER).
static var DriftVenue: GDScript:
	get: return _part("drift_venue")
static var DriftDress: GDScript:
	get: return _part("drift_dress")
static var DriftPaddock: GDScript:
	get: return _part("drift_paddock")
static var DriftDrive: GDScript:
	get: return _part("drift_drive")
static var DriftUi: GDScript:
	get: return _part("drift_ui")
static var DriftPicker: GDScript:
	get: return _part("drift_picker")
static var _parts := {}

const PLACE := Vector3(-9000.0, 0.0, -9000.0)
const TRACK := "osemka"
## `--drift=free` (`:bot` drives itself): the practice, as the DEV page's BOKIEM.
const FREE := "free"
## The floor (m), centred on PLACE.
const FLOOR := Vector2(150.0, 90.0)
## The tyre marks kept.
const MARKS := 8192
## PR 2: the flame jets on a zone: each jet two instances (core and outer), FLAME_LIFE s, FLAME_H m high.
const FLAME_LIFE := 0.6
const FLAME_H := 5.0
## PR 2: the crowd's wave (drift_venue.gdshader WAVE_LIFE) and the venue's floodlight at night (change 14).
const WAVE_LIFE := 2.4
const FLOOD_ENERGY := 0.85
const FLOOD_COLOUR := Color("#fff1dc")
## The stadium's budget (0b.4 and the PR review): its main pass and the shadow pass (the cars only).
const MAIN_DRAWS := 20
const SHADOW_DRAWS := 8
## The floodlight's own render layer (20): only the floor, the marks and the stadium's cars are on it, so
## the light touches nothing of the city round the stadium (the PR review).
const FLOOD_LAYER := 1 << 19
## The floor's colours and their night glow (the actors' HERO part's UV.y).
const ASPHALT := Color("#3b3d42")
const GRASS := Color("#4f7d3c")
const PAINT := Color("#ece6d6")
const GLOW_FLOOR := 0.35
const GLOW_PAINT := 0.9

var sfx: Node
var cam: Camera3D
var world_node: Node3D
var line: RefCounted
var best := 0
var runs := 0
## The last run reached the finish.
var finished := false

var _flag := ""
var _bot := false
var _built := false
var _inside := false
var _root: Node3D
var _floor: MeshInstance3D
## The glow-up's fx (flares and confetti) and searchlights (drift_paddock.gd), and the confetti's clock (s).
var _fx: MultiMeshInstance3D
var _fx_mat: ShaderMaterial
var _beams: MultiMeshInstance3D
var _burst_t := 99.0
var _bowl: MeshInstance3D
var _spire: MeshInstance3D
var _crowd: MultiMeshInstance3D
var _crowd_mat: ShaderMaterial
var _flames: MultiMeshInstance3D
var _flame_spots: Array[Vector3] = []
var _flame_t: Array[float] = []
var _flame_cap := 16
var _wave_t := 99.0
var _flood: DirectionalLight3D
var _tod: Node
var _skids: Node
var _player_car: Node3D
var _sfx_car: Node
var _hud_was := true
var _ui_layer: CanvasLayer
## The screen and the controls (drift_pad.gd), the drive's.
var _ui: Control
var _clock := 0.0
var _frame_noted := false
var _set_awake_on := false
## The cars, the driving, the points and the camera (drift_drive.gd).
var drive: Node3D
## The stadium's cars, the only ones that may cast a shadow (the player's; drift_event.gd adds Hrabia's).
var _cars: Array[Node3D] = []


## A script of the stadium, loaded once and kept.
static func _part(script: String) -> GDScript:
	if not _parts.has(script):
		_parts[script] = load("res://scripts/%s.gd" % script)
	return _parts[script]


func install(ctx: GameCtx) -> bool:
	_flag = str(ctx.flags.drift_flag) if "drift_flag" in ctx.flags else ""
	if _flag == "0" or str(ctx.flags.solo_site) != "":
		return false
	super(ctx)
	name = "DriftStadium"
	tag = "drift"
	colour = UiKit.GO
	dark = UiKit.CARD_SOLID
	rescue_calls = RescueCalls.HOLD
	log_on = _flag != ""
	autopilot = ctx.flags.autopilot
	vehicle = ctx.vehicle
	clock = ctx.hour
	sfx = ctx.sfx
	_tod = ctx.tod
	_player_car = ctx.car
	world_node = ctx.world
	return true


func setup(world: Node3D) -> void:
	super.setup(world)
	line = DriftLine.load_track(TRACK)
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == "drift":
				_ask_in.call_deferred())


## The DEV page's BOKIEM: in only when the director says the player is free (its `free_now`: no other
## activity on, nothing of main.gd's `_free_block`); refused with a toast saying why (the PR review).
## Not from the air: the helicopter has no stadium car to swap with.
func _ask_in() -> void:
	if phase != Phase.IDLE:
		return
	var why := ""
	if vehicle.is_valid() and bool(vehicle.call()[2]):
		why = "air"
	elif not free_now.call():
		why = "busy"
	if why != "":
		var words := DriftLine.word(why)
		hud.toast(str(words[0]), str(words[1]))
		_log("refused: " + why)
		return
	start()


func joined(ctx: GameCtx) -> void:
	cam = ctx.world.get_viewport().get_camera_3d() if ctx.world != null else null
	var parts := _flag.split(":")
	if parts.is_empty() or parts[0] != FREE:
		return
	_bot = parts.has("bot")
	get_tree().create_timer(1.0).timeout.connect(func() -> void:
		if phase == Phase.IDLE:
			start())


## No call: the DEV page or the flag starts it.
func _idle_tick(_dt: float) -> void:
	pass


# --- the visit ---------------------------------------------------------------------------------

func _begin() -> void:
	_enter_stadium()


## Into the stadium: the HUD aside, the player's car parked with its process off, the stadium's car on
## sfx.gd, the floor shown, a run begun (PR 3: drift_event.gd enters it at the gate, not at the run's start).
func _enter_stadium() -> void:
	if not _built:
		_build()
	_inside = true
	_hud_was = hud.visible
	hud.visible = false
	if _player_car != null:
		_player_car.set("vel", Vector3.ZERO)
		_player_car.set("forward_speed", 0.0)
		_player_car.set("slip", 0.0)
		_player_car.process_mode = Node.PROCESS_MODE_DISABLED
	if sfx != null:
		_sfx_car = sfx.get("car")
		sfx.set("car", drive.car)
	if cam == null and world_node != null and world_node.is_inside_tree():
		cam = world_node.get_viewport().get_camera_3d()
	_root.visible = true
	_skids.visible = true
	# The floodlight waits for _venue_frame (the PR review): no flash of the last visit's energy.
	_flood.light_energy = 0.0
	_flood.visible = false
	_beams.visible = false
	_ui_layer.visible = true
	_set_awake(true)
	if hud.get("messages") != null:
		hud.messages.discard_channel("toast", true)  # the way here is over: it came up in the city afterwards
	drive.enter(hud, _tod.get("sun") as DirectionalLight3D if _tod != null else null, _bot)
	best = _best_run()
	_entered()
	_log("in: %s, %.0f m, %d zones" % [line.key, line.length, line.zones.size()])


func _ended() -> void:
	_exit_stadium()


## In: the practice's first run, with how to drive it (drift_event.gd: the quest's stages).
func _entered() -> void:
	_new_run()
	_ui.say("", DriftUi.w("free_tip"), 9.0)


## Out of the stadium, back where the player's car was parked (once: drift_event.gd leaves at the gate
## before its run ends).
func _exit_stadium() -> void:
	if not _inside and not _set_awake_on:
		return
	_inside = false
	if drive != null:
		drive.leave()
	if _root != null:
		_root.visible = false
		_skids.visible = false
		_flood.visible = false
		_beams.visible = false
	if _ui_layer != null:
		_ui.hide_result()  # a card or the chooser left open would lie over the next visit
		_ui_layer.visible = false
	_set_awake(false)
	hud.visible = _hud_was
	if sfx != null and _sfx_car != null:
		sfx.set("car", _sfx_car)
	if _player_car != null:
		_player_car.process_mode = Node.PROCESS_MODE_INHERIT
	_log("out: %d runs, best %d" % [runs, best])


## The best run so far (drift_event.gd keeps it in the save).
func _best_run() -> int:
	return best


## The stadium's nodes process only on a visit (the PR review: after one visit the car, the marks and
## the UI kept running in the city); the hidden HUD takes no touch meanwhile (hud.gd `away`).
func _set_awake(on: bool) -> void:
	_set_awake_on = on
	var mode := Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	for n: Node in [_root, _skids, _ui_layer]:
		if n != null:
			n.process_mode = mode
	hud.set("away", on)


## The ✕ is the stadium's own (the city's HUD is hidden).
func _can_abort() -> bool:
	return false


func grounded() -> Array:
	return DriftLine.word("grounded") if phase == Phase.RUN else []


func stop_spot() -> Vector3:
	return Vector3.INF


## The player is on the stadium's floor (venues.gd).
func inside() -> bool:
	return _inside and phase == Phase.RUN


func _new_run() -> void:
	_clock = 0.0
	drive.start()
	_apply_tiers()
	hud.cue("go")


func _retry() -> void:
	if inside():
		_new_run()


func _leave() -> void:
	if phase == Phase.RUN:
		finish()


## A button of the stadium's own card other than PONÓW and WYJDŹ (drift_event.gd's stages).
func _card_button(_id: String) -> void:
	pass


# --- the frame ---------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	if inside() and drive != null:
		_clock += dt
		drive.tick(dt)


## More of a frame after the car and the points (drift_event.gd: the warm-up's tips). `said` is what they said.
func _tick_more(_dt: float, _said: Array[String]) -> void:
	pass


## The bot's practice starts over by itself after a run (drift_event.gd: the quest's bot presses the cards).
func bot_again() -> bool:
	return true


## A run is over (drift_drive.gd): its card, and the best (of those that reached the finish).
func run_over(total: int, done: bool) -> void:
	runs += 1
	finished = done
	var fresh := finished and _counts() and total > best
	if fresh:
		best = total
	_run_card(total, fresh)
	if finished and _cheers(total):
		_confetti()
	_log("run over: %d points, %s%s" % [total, "finished" if finished else "out of time", ", bot" if _bot else ""])


## This run's points can be the best (drift_event.gd: not every stage's).
func _counts() -> bool:
	return true


## Confetti for this run (drift_event.gd: not for one that failed).
func _cheers(_total: int) -> bool:
	return true


## The run's card: the practice's points and records (drift_event.gd: the stage's own).
func _run_card(total: int, fresh: bool) -> void:
	_ui.show_card(drive.report(total, best, fresh), [["retry", "retry"], ["leave", "leave"]])
	hud.cue("win" if finished else "fail")


func _process(dt: float) -> void:
	super(dt)
	if not inside():
		return
	drive.frame(dt)
	_ui.best = best
	_venue_frame(dt)
	if log_on and not _frame_noted and _clock > 6.0:
		_frame_noted = true
		_log("frame: %d draw calls, %d objects, %d primitives, %d marks · %s: crowd %d, flames %d" % [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
				(_skids as MultiMeshInstance3D).multimesh.visible_instance_count,
				Tiers.NAMES[Tiers.level], _crowd.multimesh.visible_instance_count, _flame_cap])
		_frame_budget()


## The review's budget gate, once a visit with the frame note: the stadium's own draws (its visible meshes'
## surfaces, an upper bound of its main pass, counted without a renderer too) and the renderer's main and
## shadow passes when there is one, and every shadow caster but the stadium's car. A breach is a push_error,
## so the drift-free-run step (headless: the count and the casters) and a shot run (the passes) fail on it.
func _frame_budget() -> void:
	var draws := 0
	var casters: Array[String] = []
	var todo: Array[Node] = [self]
	while not todo.is_empty():
		var n: Node = todo.pop_back()
		todo.append_array(n.get_children())
		if not n is GeometryInstance3D or not (n as GeometryInstance3D).is_visible_in_tree():
			continue
		var g := n as GeometryInstance3D
		var m: Mesh = null
		if g is MeshInstance3D:
			m = (g as MeshInstance3D).mesh
		elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null \
				and (g as MultiMeshInstance3D).multimesh.visible_instance_count != 0:
			m = (g as MultiMeshInstance3D).multimesh.mesh
		if m == null:
			continue
		draws += m.get_surface_count()
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and not _cars.any(func(c: Node3D) -> bool: return c.is_ancestor_of(g)):
			casters.append(str(g.name))
	var vp := get_viewport().get_viewport_rid()
	var main := RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	var shadow := RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	_log("budget: %d stadium draws, main pass %d, shadow pass %d, %d other casters (main <= %d, shadow <= %d)" % [
			draws, main, shadow, casters.size(), MAIN_DRAWS, SHADOW_DRAWS])
	if draws > MAIN_DRAWS or main > MAIN_DRAWS or shadow > SHADOW_DRAWS or not casters.is_empty():
		push_error("drift: over the stadium's budget: %d stadium draws, main %d, shadow %d, casters %s" % [
				draws, main, shadow, casters])


## The tiers (tiers.gd DRIFT at the level main.gd applies): the crowd, the flames.
func _apply_tiers() -> void:
	var mm := _crowd.multimesh
	mm.visible_instance_count = mini(int(Tiers.value(Tiers.level, "drift_crowd", Tiers.DRIFT["drift_crowd"])), mm.instance_count)
	_flame_cap = clampi(int(Tiers.value(Tiers.level, "drift_flames", Tiers.DRIFT["drift_flames"])), 0, _flames.multimesh.instance_count)


## A zone: the jets on the island nearest the car fire for FLAME_LIFE s (as many as the tier's cap allows).
func _fire_flames() -> void:
	var at: Vector3 = drive.car.global_position - PLACE
	var best_d := INF
	var best_i := 0
	for i in _flame_spots.size():
		var d := Vector2(_flame_spots[i].x, _flame_spots[i].z).distance_to(Vector2(at.x, at.z))
		if d < best_d:
			best_d = d
			best_i = i
	if _flame_spots.is_empty():
		return
	var per: int = DriftVenue.FLAMES_PER_ISLAND
	var first := best_i - best_i % per
	# Two instances a jet: Low's cap of 4 fires two of the island's jets.
	for k in mini(per, _flame_cap >> 1):
		_flame_t[first + k] = 0.0
	_flames.visible = _flame_cap > 0


## A zone or a run's end (the glow-up): confetti shot up over the car.
func _confetti() -> void:
	_burst_t = 0.0
	_fx_mat.set_shader_parameter("burst_at", drive.car.global_position - PLACE)
	_fx_mat.set_shader_parameter("burst_age", 0.0)


## A bank or a zone: the crowd's wave starts at the car's side of the bowl.
func _wave() -> void:
	var at: Vector3 = drive.car.global_position - PLACE
	_wave_t = 0.0
	_crowd_mat.set_shader_parameter("wave_from", atan2(at.z, at.x))


## The venue's frame: the flames' pool, the wave's clock, the floodlight by the time of day.
func _venue_frame(dt: float) -> void:
	if _wave_t < WAVE_LIFE:
		_wave_t += dt
		_crowd_mat.set_shader_parameter("wave_age", _wave_t)
	if _flames.visible:
		var mm := _flames.multimesh
		var alive := false
		for i in _flame_spots.size():
			var t := _flame_t[i]
			var on := t < FLAME_LIFE
			if on:
				_flame_t[i] = t + dt
				alive = true
			var k := clampf(t / 0.08, 0.0, 1.0) * clampf((FLAME_LIFE - t) / 0.15, 0.0, 1.0) if on else 0.0
			var flick := 0.85 + 0.15 * sin(t * 60.0 + i)
			var p := _flame_spots[i]
			for layer in 2:
				var h := FLAME_H * k * flick * (1.0 if layer == 0 else 0.6)
				var w := (2.2 if layer == 0 else 1.2) * maxf(k, 0.01)
				mm.set_instance_transform(i * 2 + layer, Transform3D(Basis().scaled(Vector3(w, maxf(h, 0.01), w)), p))
		_flames.visible = alive
	if _tod != null:
		var night := 1.0 - clampf(float(_tod.get("daylight")), 0.0, 1.0)
		_flood.light_energy = FLOOD_ENERGY * night
		_flood.visible = flood_on(_inside, night)
		_beams.visible = _flood.visible
	if _burst_t < DriftPaddock.BURST_LIFE:
		_burst_t += dt
		_fx_mat.set_shader_parameter("burst_age", _burst_t)


# --- the camera (venues.gd asks) -----------------------------------------------------------------

## Behind the car (drift_drive.gd). True: placed.
func view(c: Camera3D, _pitch: float, dt: float) -> bool:
	if not inside() or drive == null:
		if drive != null:
			drive.give_back()  # however the visit ended
		return false
	return drive.view(c, dt)


# --- the build (on the first visit) --------------------------------------------------------------

func _build() -> void:
	_built = true
	_root = Node3D.new()
	_root.name = "DriftFloor"
	_root.position = PLACE
	add_child(_root)
	_floor = MeshInstance3D.new()
	_floor.name = "Floor"
	_floor.mesh = floor_mesh(line)
	_floor.material_override = Models.material()
	_floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # only the cars cast (0b.4)
	_root.add_child(_floor)
	_build_venue()
	_floor.layers |= FLOOD_LAYER
	_skids = Skids.new()
	_skids.name = "DriftMarks"
	_skids.max_marks = MARKS
	_skids.along_velocity = true
	_skids.ground_height = func(_x: float, _z: float) -> float: return PLACE.y
	_skids.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ctx_mat: Variant = _ground_mat()
	if ctx_mat is Material:
		_skids.material_override = ctx_mat
	# The marks are stamped in world coordinates: the node sits at the world's origin, not under _root.
	add_child(_skids)
	_skids.layers |= FLOOD_LAYER
	_skids.visible = false
	_ui_layer = CanvasLayer.new()
	_ui_layer.name = "DriftUiLayer"
	_ui_layer.layer = 20
	var parent: Node = hud.get_parent() if hud != null and hud.get_parent() != null else self
	parent.add_child(_ui_layer)
	drive = DriftDrive.new()
	_root.add_child(drive)
	drive.build(self, line, _ui_layer, float(hud.get("pt")) if hud.get("pt") != null else 1.0)
	_flood_lit(drive.car)
	_flood_lit(drive.props)
	_cars.append(drive.car)
	_skids.car = drive.car
	_ui = drive.pad
	_ui.retry_pressed.connect(_retry)
	_ui.leave_pressed.connect(_leave)
	_ui.card_button.connect(_card_button)
	var picker: Control = DriftPicker.new()
	_ui.add_child(picker)
	picker.build(_ui.pt)
	picker.pressed.connect(_card_button)
	_ui.sheet = picker
	_root.visible = false
	_ui_layer.visible = false


## PR 2: the Stadion Narodowy round the floor (drift_venue.gd): the bowl and the spire in the venue's
## unshaded material, the crowd, the flame jets' pool, the floodlight. Nothing of it casts a shadow.
func _build_venue() -> void:
	var tex: Texture2D = DriftVenue.atlas()
	var mat: ShaderMaterial = DriftVenue.material(tex, false)
	_bowl = MeshInstance3D.new()
	_bowl.name = "Bowl"
	_bowl.mesh = DriftVenue.bowl_mesh(line, DriftPaddock.prints.bind(line))
	_bowl.material_override = mat
	_bowl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(_bowl)
	_spire = MeshInstance3D.new()
	_spire.name = "Spire"
	_spire.mesh = DriftVenue.spire_mesh()
	_spire.material_override = mat
	_spire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(_spire)
	_crowd_mat = DriftVenue.material(tex, true)
	_crowd = MultiMeshInstance3D.new()
	_crowd.name = "Crowd"
	_crowd.multimesh = DriftVenue.crowd(int(Tiers.DRIFT["drift_crowd"]))
	_crowd.multimesh.custom_aabb = _crowd.multimesh.get_aabb().grow(1.0)  # the wave lifts them 0.5 m (review)
	_crowd.material_override = _crowd_mat
	_crowd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(_crowd)
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA  # mixed, not added: a lit floor washed added flames white
	fmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	fmat.vertex_color_use_as_albedo = true
	fmat.render_priority = 1  # after the post-process quad, as the smoke
	var fm := MultiMesh.new()
	fm.transform_format = MultiMesh.TRANSFORM_3D
	fm.mesh = DriftVenue.flame_mesh()
	fm.custom_aabb = AABB(Vector3(-FLOOR.x * 0.5, 0.0, -FLOOR.y * 0.5), Vector3(FLOOR.x, 8.0, FLOOR.y))
	_flames = MultiMeshInstance3D.new()
	_flames.name = "Flames"
	_flames.multimesh = fm
	_flames.material_override = fmat
	_flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flames.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_flames.visible = false
	_root.add_child(_flames)
	_place_flames()
	# The glow-up (2026-12-04): the flares' smoke and the confetti (one draw), the searchlights at night (one).
	var glow := make_glow(_root)
	_fx = glow[0]
	_fx_mat = _fx.material_override as ShaderMaterial
	_beams = glow[1]
	# Change 14: the floodlight from the roof for the lit floor and cars, at night, inside only; no shadow.
	# Its cull mask is a layer only the floor, the marks and the stadium's cars carry (the review).
	_flood = make_flood()
	add_child(_flood)
	_apply_tiers()


## The jets round this track's stages (none without one).
func _place_flames() -> void:
	_flame_spots = DriftVenue.flame_spots(line)
	_flame_t.resize(_flame_spots.size())
	_flame_t.fill(99.0)
	var fm := _flames.multimesh
	fm.instance_count = _flame_spots.size() * 2
	for i in fm.instance_count:
		fm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.01), _flame_spots[i >> 1]))


## Another track on the same floor: the floor's and the bowl's meshes, the jets, what is solid, the boards. The same
## draws. The old marks go with the old floor.
func lay(track: String) -> void:
	if line.key == track:
		return
	var t := Time.get_ticks_msec()
	line = DriftLine.load_track(track)
	_floor.mesh = floor_mesh(line)
	_bowl.mesh = DriftVenue.bowl_mesh(line, DriftPaddock.prints.bind(line))
	_place_flames()
	drive.lay(line)
	_flood_lit(drive.props)
	_skids.clear()
	_apply_tiers()
	_log("track: %s, %.0f m, laid in %d ms" % [track, line.length, Time.get_ticks_msec() - t])


## The glow-up's fx and searchlights as built (check_drift V9), under `root` (the floor's root, hidden when the
## player leaves, so both go with it): [fx, beams], no shadow, the beams hidden until a night visit.
static func make_glow(root: Node3D) -> Array[MultiMeshInstance3D]:
	var fx := MultiMeshInstance3D.new()
	fx.name = "Fx"
	fx.multimesh = DriftPaddock.fx()
	fx.material_override = DriftPaddock.fx_material()
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(fx)
	var beams := MultiMeshInstance3D.new()
	beams.name = "Beams"
	beams.multimesh = DriftPaddock.beams()
	beams.material_override = DriftPaddock.beam_material()
	beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beams.visible = false
	root.add_child(beams)
	return [fx, beams]


## The floodlight as built (check_drift V8): dark, hidden, no shadow, lighting only FLOOD_LAYER.
static func make_flood() -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.name = "Floodlight"
	l.light_color = FLOOD_COLOUR
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	l.rotation = Vector3(deg_to_rad(-62.0), deg_to_rad(20.0), 0.0)
	l.visible = false
	l.light_cull_mask = FLOOD_LAYER
	return l


## Whether the floodlight shows (check_drift V8): only inside the stadium, and only at night.
static func flood_on(inside_now: bool, night: float) -> bool:
	return inside_now and night > 0.02


## Puts the floodlight's layer on `n` and every mesh under it (the stadium's car gets its model on each
## visit, so _begin calls this again).
func _flood_lit(n: Node) -> void:
	if n is VisualInstance3D:
		(n as VisualInstance3D).layers |= FLOOD_LAYER
	for c in n.get_children():
		_flood_lit(c)


## The marks' material: the actors' (dark vertex colour, lit like the floor).
func _ground_mat() -> Material:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	# Lit by the day sun the marks' vertex colour reads lighter than the floor's shader: darkened.
	m.albedo_color = Color(0.45, 0.45, 0.45)
	m.roughness = 0.9
	return m


# --- meshes (static: check_drift builds them with no scene) --------------------------------------

## One face of a quad, wound so it faces `n` (Godot's front faces are clockwise).
static func _quad(st: SurfaceTool, q: Array, n: Vector3, colour: Color, glow: float) -> void:
	var pts := q.duplicate()
	if ((pts[1] as Vector3) - (pts[0] as Vector3)).cross((pts[2] as Vector3) - (pts[0] as Vector3)).dot(n) > 0.0:
		pts = [pts[0], pts[3], pts[2], pts[1]]
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_color(colour)
		st.set_normal(n)
		st.set_uv(Vector2(Models.HERO, glow))
		st.add_vertex(pts[k])


## A flat strip along the line from s0 to s1 between lateral offsets a and b (m, + left), at height y.
static func _strip(st: SurfaceTool, ln: RefCounted, s0: float, s1: float, a: float, b: float, y: float, colour: Color, glow: float) -> void:
	var s := s0
	while s < s1 - 0.01:
		var s2 := minf(s + 1.0, s1)
		var p0: Vector2 = ln.at(s)
		var p1: Vector2 = ln.at(s2)
		var l0: Vector2 = DriftLine.left(float(ln.yaw_at(s)))
		var l1: Vector2 = DriftLine.left(float(ln.yaw_at(s2)))
		var q := [p0 + l0 * a, p0 + l0 * b, p1 + l1 * b, p1 + l1 * a]
		_quad(st, [Vector3(q[0].x, y, q[0].y), Vector3(q[1].x, y, q[1].y), Vector3(q[2].x, y, q[2].y), Vector3(q[3].x, y, q[3].y)],
				Vector3.UP, colour, glow)
		s = s2


## The floor in the stadium's own coordinates (PLACE is its 0): one mesh, one draw call.
## The zones' boards and cones stand on it by themselves (drift_yard.gd): the car knocks them down.
static func floor_mesh(ln: RefCounted) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx := FLOOR.x * 0.5
	var hz := FLOOR.y * 0.5
	_quad(st, [Vector3(-hx, 0, -hz), Vector3(hx, 0, -hz), Vector3(hx, 0, hz), Vector3(-hx, 0, hz)], Vector3.UP, ASPHALT, GLOW_FLOOR)
	DriftDress.paint(st, ln, GLOW_FLOOR)  # the track's own road and arrows
	# Islands (ellipses): grass, or Wisła's sandbanks.
	for isl: Array in ln.islands:
		var c := Vector3(float(isl[0]), 0.01, float(isl[1]))
		var n := 28
		for i in n:
			var a0 := TAU * i / n
			var a1 := TAU * (i + 1) / n
			var e0 := c + Vector3(cos(a0) * float(isl[2]), 0, sin(a0) * float(isl[3]))
			var e1 := c + Vector3(cos(a1) * float(isl[2]), 0, sin(a1) * float(isl[3]))
			_quad(st, [c, e0, e1, c.lerp(e1, 0.001)], Vector3.UP, DriftDress.soil(isl), GLOW_FLOOR)
	# The ideal line.
	var turn: float = ln.length if ln.second < 0 else float(ln.segments[ln.second]["s0"])
	_strip(st, ln, 0.0, turn, -0.13, 0.13, 0.017, PAINT, GLOW_PAINT)
	# The second lap's in dashes, so that the first one's is the road to take.
	var dash := turn
	while dash < ln.length:
		_strip(st, ln, dash, minf(dash + 1.6, ln.length), -0.13, 0.13, 0.018, DriftDress.ARROW, GLOW_PAINT)
		dash += 3.4
	# Start and finish: a checker across the line.
	for s0 in [0.4, ln.length - 1.4]:
		for i in 8:
			for j in 2:
				var col := PAINT if (i + j) % 2 == 0 else ASPHALT.darkened(0.4)
				_strip(st, ln, s0 + j * 0.5, s0 + j * 0.5 + 0.5, -3.2 + i * 0.8, -3.2 + (i + 1) * 0.8, 0.021, col, GLOW_PAINT)
	# PR 2: the apron to the stands, the track wall, tyres, kerbs, stages and flame posts (drift_venue.gd).
	DriftVenue.dress(st, ln, GLOW_FLOOR)
	# The glow-up (2026-12-04): skid marks, barriers, the META arch, the paddock and its people (drift_paddock.gd).
	DriftPaddock.dress(st, ln, GLOW_FLOOR)
	DriftDress.dress(st, ln, GLOW_FLOOR)
	st.index()
	return st.commit()
