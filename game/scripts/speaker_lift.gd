extends "res://scripts/activity.gd"
## Loudspeakers for the rave (story `speakers`, F 2026-12-26: "Mati calls, the speakers have to get to the rave; you fly
## with them, the music blasting, lower them and see the scene of the rave with the police"; docs/design/heli-speakers.md).
## An activity of the kit, flown:
##   - the call: Mati phones by the kit's clock (pacing.json `speaker_lift`), or the player picks it in QUESTS; neither
##     before the helicopter is open. A yes by day waits for 22:00 (GameCtx.night_now);
##   - the run: the stack and Mati on top of it hang on the shared rope (sling.gd). The music starts as the rope tightens
##     and plays all the way; a wild swing loses the bass. By the way, a sound check over Plac Teatralny;
##   - the ring on the Praga bank beside Most Śląsko-Dąbrowski, where the people wait in silence. It is paid as it stands;
##   - then the police scene (rave_scene.gd): CISZA!, and the officers bring the bass back. It pays nothing and nothing
##     in it fails; the card can show it again.
## Result: stars for arriving, a calm flight and the sound check; all three are GOLD.
## Flags (dev_flags.gd): --speakers=call (Mati rings), =fly (taken, near the stack), =carry (hooked on), =check (before
## Plac Teatralny), =drop (over the ring), =scene (the police scene at once), =0; --speakers-log.
## Cost: idle, the kit's call clock; on a run the stack, Mati, the rope, the waiting people and the sound's rings (5 draw calls). The meshes and
## the scene's script load with the run (TD-55).

const Sling := preload("res://scripts/sling.gd")
const Models := preload("res://scripts/models.gd")
const First10 := preload("res://scripts/first10.gd")
const Heli := preload("res://scripts/heli.gd")
const Lang := preload("res://scripts/lang.gd")
const Sfx := preload("res://scripts/sfx.gd")

enum Stage { NONE, FLY, CARRY, SCENE, RESULT }

const STORY := "speakers"
const JOB := "speaker_lift"
const MATI := "Mati"
const PATROL := "Patrol"
const COLOUR := Color("#7dff5a")        ## his glow stick
const PICK_COLOUR := Color("#ffc23a")   ## the pickup ring, as every flown pickup
const ART := "res://art/rave/party.res"
const ThreadedArt := preload("res://scripts/threaded_art.gd")
const SCENE := "res://scripts/rave_scene.gd"
const MUSIC := "res://audio/rave/lekko_techno.ogg"
const BUS := &"Speakers"

static var HOURS: Vector2 = Pacer.span("speaker_lift", "hours")
static var FIRST_CALL: Vector2 = Pacer.span("speaker_lift", "first_call")
static var CALL_COOL: float = Pacer.num("speaker_lift", "call_cool")

## The grass behind Mati's block at Zielna: nothing near is tall enough to stand between the helicopter's view and the
## loudspeakers, whichever way it looks (the first yard, at Twarda, lay among towers; check_speaker_lift.gd measures it).
const HOME := Vector2(-1228.0, -400.0)
const HOME_YAW := 0.6
## The grass between the river and the inlet, 30 m north of the bridge.
const DROP := Vector2(-54.0, -1786.0)
const DROP_R := 8.0
const DROP_HOLD := 0.6
## Drawn this much over life, so the stack and Mati read from the helicopter's view (cow.gd SIZE).
const SIZE := 1.8
const TALL := 5.05 * SIZE
const TOP := 2.33               ## the rug Mati stands on, in life

## The sound check: any pass this near (m) the middle of Plac Teatralny.
const CHECK := Vector2(-1023.0, -1082.0)
const CHECK_R := 75.0
const CHECK_SHOWN := 450.0

const PAY := 220
const STAR_PAY := 50
const RESPECT := 30

## Near a ring the view looks this much lower (cow_lift.gd); as the rope tightens it comes in for a moment.
const LOOK_DOWN := 15.0
const LOOK_NEAR := 60.0
const FIRST_KICK := 2.2
const KICK_NEAR := 0.6
## With the loudspeakers down the view is on the party, under the card.
const CARD_UP := 5.0
const CARD_NEAR := 0.45
## The people get this long with their loudspeakers before the picture goes to the scene.
const CHEER := 1.6

const TICK := 0.25
const SWING_GAP := 14.0
const ANSWER := 3.4             ## s from a line to the one that answers it
const QUIET_R := 200.0
const LINGER := 40.0
const LINGER_R := 230.0
## The music without its bass: the filter's edge (Hz) on a calm rope and on a wild one, and how fast it moves (1/s).
const BASS := 20.0
const NO_BASS := 1100.0
const BASS_RATE := 7.0
const LOUD := -7.0
## The music seen from above: a green ring leaves the stack on every beat, WAVES on the way at once, out to WAVE_R m.
const WAVES := 3
const WAVE_R := 17.0
## What is said once, over a place: [middle, radius, [who, tag], [who answers, tag]].
const SIGHTS: Array[Array] = [
	[Vector2(-1080.0, -720.0), 170.0, [PATROL, "top_floor"], [PATROL, "over_head"]],
	[Vector2(-520.0, -1310.0), 230.0, [PATROL, "left_bank"], [PATROL, "right_bank"]],
]

var stage := Stage.NONE
var heli: Node3D
var take_off: Callable
var sfx: Node
var sling: Sling
var drop_at := Vector3.ZERO
## The last run (a check reads it): calm, checked, stars, pay, secs.
var last := {}
var checked := false
var scene: Node3D               ## rave_scene.gd while it plays

var _night_now: Callable
var _live_up: Callable
var _scene_script: GDScript
var _asked := {}
var _in := {}
var _art: RavePartyArt
var _rig: Node3D
var _mati: MeshInstance3D
var _crowd: MultiMesh
var _waves: MultiMesh
var _crowd_node: MultiMeshInstance3D
var _music: AudioStreamPlayer
var _filter: AudioEffectHighPassFilter
var _cut := BASS
var _at := Vector3.ZERO
var _yaw := 0.0
var _clock := 0.0
var _slow := 0.0
var _hook_t := 0.0
var _drop_t := 0.0
var _show_t := 0.0
var _kick_t := 0.0
var _swing_t := 0.0
var _linger := 0.0
var _seen := {}
var _next_line := []            ## [who, tag] that answers the last one
var _next_in := 0.0
var _flag := ""
var _wc := {}


func install(ctx: GameCtx) -> bool:
	_flag = str(ctx.flags.speakers_flag)
	if _flag == "0" or str(ctx.flags.solo_site) != "":
		return false
	super(ctx)
	name = "SpeakerLift"
	tag = JOB
	colour = COLOUR
	dark = Color("#1b1822")
	hours = HOURS
	first_call = randf_range(FIRST_CALL.x, FIRST_CALL.y)
	call_cool = CALL_COOL
	rescue_calls = RescueCalls.HOLD
	flown = true
	early_call = true
	log_on = bool(ctx.flags.speakers_log)
	vehicle = ctx.vehicle
	clock = ctx.hour
	dialogue = ctx.dialogue
	heli = ctx.heli
	take_off = ctx.take_off
	sfx = ctx.sfx
	_night_now = ctx.night_now
	_live_up = ctx.live_up
	return true


func setup(world: Node3D) -> void:
	super(world)
	drop_at = Vector3(DROP.x, _ground(DROP), DROP.y)
	sling = Sling.new()
	sling.map = map
	world.add_child(sling)


## The test starts, a second into the drive.
func joined(ctx: GameCtx) -> void:
	if _flag in ["call", "fly", "carry", "check", "drop", "scene"]:
		var focus_at: Callable = ctx.focus_at
		get_tree().create_timer(1.0).timeout.connect(func() -> void: _test_start(focus_at))


func _test_start(focus_at: Callable) -> void:
	if _flag == "call":
		super.ring()
		return
	start()
	var at := _at + Vector3(0, Sling.ROPE + TALL - 0.5, 0)
	if _flag == "fly":
		at += Vector3(-45.0, 14.0, 12.0)
	heli.place(at, PI * 0.5, at.y - _ground(Vector2(at.x, at.z)))
	if _flag != "fly":
		_hook()
	if _flag in ["drop", "scene", "check"]:
		var to := CHECK + Vector2(-150.0, 150.0) if _flag == "check" else DROP + Vector2(5.0, -3.0)
		var over := Vector3(to.x, _ground(to) + Heli.CRUISE, to.y)
		heli.place(over, PI * 0.5, Heli.CRUISE)
		sling.p = over - Vector3(0, Sling.ROPE, 0)
	focus_at.call(heli.global_position)
	if _flag == "scene":
		sling.p = drop_at + Vector3(0, TALL, 0)
		_set_down()


# --- the questline and the calls ------------------------------------------------------------------

func story_def() -> Dictionary:
	return {"id": STORY, "pl": _w("name")[0], "en": _w("name")[1], "who": [MATI, MATI],
			"hello": ["", ""], "closed": ["", ""], "blurb": _w("blurb"), "at": Vector2.INF, "map_at": HOME, "colour": colour,
			"hours": Vector2(0.0, 24.0), "days": [], "shown": open, "ready": open,
			"unlock": QuestBook.words.bind("unlock_heli_after_opening"), "call": ring, "meet": func() -> bool: return false, "busy": busy, "idle": idle}


## The helicopter is the player's and the first minutes are over, as for the other flights.
func open() -> bool:
	return First10.heli_available(wallet, hud.vehicle_shown) \
			and (not opening_settled.is_valid() or bool(opening_settled.call()))


func ring() -> bool:
	return open() and super()


func can_call() -> bool:
	return open()


## The words of tag `t` (dialogue.json group `speaker_lift`), kept once read; `args` fill its {0}, {1}...
func _w(t: String, args: Array = []) -> Array:
	if not _wc.has(t):
		var l: Array = dialogue.line("speaker_lift", t, true) if dialogue != null else []
		_wc[t] = [str(l[0]), str(l[1])] if l.size() >= 2 else ["", ""]
	var out: Array = _wc[t]
	return out if args.is_empty() else [str(out[0]).format(args), str(out[1]).format(args)]


func _call_card() -> Dictionary:
	return {"who": MATI, "about": _w("call")}


func _offer_card() -> Dictionary:
	return {"title": _w("offer_title"), "body": _w("offer_body"), "face": MATI}


func _quit_words() -> Array:
	return _w("quit")


## The stack hangs on the rope: the vehicle button may not land (activities.gd `load_words`).
func load_words() -> Array:
	return _w("no_landing") if phase == Phase.RUN and stage == Stage.CARRY else []


func needs_heli() -> bool:
	return phase == Phase.RUN and stage == Stage.FLY


func target_colour() -> Color:
	return COLOUR if stage == Stage.CARRY else PICK_COLOUR


## No stop assist: the rings are for the helicopter.
func stop_spot() -> Vector3:
	return Vector3.INF


## [złoty, respect, stars] for a flight.
static func pay(calm: bool, check: bool) -> Array:
	var stars := Sling.stars(calm, check)
	return [PAY + STAR_PAY * (stars - 1), RESPECT, stars]


static func is_night(hour: float) -> bool:
	return hour >= 21.0 or hour < 4.5


func close_shot(focus: Vector3) -> Vector4:
	if stage == Stage.NONE or phase == Phase.IDLE or not bool(vehicle.call()[2]):
		return Vector4(focus.x, focus.y, focus.z, 1.0)
	if stage == Stage.CARRY and _kick_t > 0.0:
		return Vector4(_at.x, _at.y + TALL * 0.6, _at.z, KICK_NEAR)
	if stage in [Stage.SCENE, Stage.RESULT]:
		# main.gd aims up to half the flying height under the point it is given: that comes back here.
		return Vector4(drop_at.x, drop_at.y + CARD_UP + (focus.y - drop_at.y) * 0.5, drop_at.z, CARD_NEAR)
	var ring := _at if stage == Stage.FLY else drop_at
	return Vector4(focus.x, focus.y - (LOOK_DOWN if _flat(focus, ring) < LOOK_NEAR else 0.0), focus.z, 1.0)


## Paid already: the scene and its card are not given up.
func _can_abort() -> bool:
	return stage != Stage.SCENE and super()


# --- the run --------------------------------------------------------------------------------------

## Keep the art and scene requests serial. A retry still owns the previous request until it is taken.
func _ask(path: String) -> void:
	if _asked.is_empty() and ThreadedArt.on_worker() and ResourceLoader.load_threaded_request(path) == OK:
		_asked[path] = true


func _take(path: String) -> Resource:
	_in.erase(path)
	if _asked.erase(path):
		return ResourceLoader.load_threaded_get(path)
	return load(path)


## Wait one frame after completion so the worker can release its token (TD-22).
func _ready_to_take(path: String) -> bool:
	if not _asked.has(path):
		return false
	if _in.has(path):
		return true
	if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_in[path] = true
	return false


func _begin() -> void:
	_put_away()
	_ask(ART)
	_at = Vector3(HOME.x, _ground(HOME), HOME.y)
	_yaw = HOME_YAW
	stage = Stage.FLY
	last = {}
	checked = false
	_hook_t = 0.0
	_drop_t = 0.0
	_kick_t = 0.0
	_swing_t = 0.0
	_seen = {}
	_next_line = []
	sling.uncoach()
	_beacon.pattern = Beacon.Pattern.DASHED
	_beacon.recolour(PICK_COLOUR)
	set_target(HOME, false, Vector3.INF, Sling.HOOK_R)
	if clock.is_valid() and not is_night(float(clock.call())) and _night_now.is_valid():
		_night_now.call()
	if not bool(vehicle.call()[2]) and take_off.is_valid():
		take_off.call()
	_fly(0.0)
	_log("to Mati's yard")


## The stack, Mati and the people at the ring, once their meshes are in.
func _build() -> bool:
	_art = _take(ART) as RavePartyArt
	if _art == null:
		drop(false)
		return false
	if _scene_script == null:
		_ask(SCENE)
	var world := _beacon.get_parent()
	_rig = Node3D.new()
	_rig.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # moved every frame (its children too)
	world.add_child(_rig)
	_shown(_art.things["stack"])
	_mati = _shown(_art.figures["MATI_STILL"][0])
	_mati.position.y = TOP * SIZE
	_crowd = MultiMesh.new()
	_crowd.transform_format = MultiMesh.TRANSFORM_3D
	_crowd.use_custom_data = true
	_crowd.mesh = _art.figures["CROWD_STILL"][0]
	var spots := crowd_spots()
	_crowd.instance_count = spots.size()
	for i in spots.size():
		var s: Vector2 = spots[i]
		var at := Vector3(s.x, _ground(s), s.y)
		var yaw := atan2(s.x - DROP.x, s.y - DROP.y) + 0.35 * sin(i * 5.1)
		_crowd.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * SIZE), at))
		# Black clothes, each a different look (rave_scene.gd HAIR, DRESS).
		var look: int = [0, 32, 4, 64, 128][i % 5] | [256, 768, 257, 0][i % 4] | 8 | (2 if i % 3 == 0 else 0)
		_crowd.set_instance_custom_data(i, Color(0.09, 0.09, 0.1, 16.0 * look + 2.0))
	_crowd_node = MultiMeshInstance3D.new()
	_crowd_node.multimesh = _crowd
	_crowd_node.material_override = Models.material()
	_crowd_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_crowd_node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.add_child(_crowd_node)
	_waves = MultiMesh.new()
	_waves.transform_format = MultiMesh.TRANSFORM_3D
	_waves.use_colors = true
	_waves.mesh = _wave_mesh()
	_waves.instance_count = WAVES
	var air := MultiMeshInstance3D.new()
	air.multimesh = _waves
	air.material_override = Models.glow_material()
	air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	air.top_level = true
	air.visible = false
	_rig.add_child(air)
	return true


## One flat ring, a metre across its middle, soft at both edges.
static func _wave_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 28:
		for band: Array in [[0.8, 0.0, 0.95, 1.0], [0.95, 1.0, 1.0, 0.0]]:
			for q: Array in [[i, 0], [i + 1, 0], [i + 1, 2], [i, 0], [i + 1, 2], [i, 2]]:
				var a := TAU * float(q[0]) / 28.0
				st.set_color(Color(1, 1, 1, band[q[1] + 1]))
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2.ZERO)
				st.add_vertex(Vector3(sin(a), 0, cos(a)) * float(band[q[1]]))
	return st.commit()


## The rings on their way, none while the bass is away.
func _wave() -> void:
	var bass := 1.0 - clampf((_cut - BASS) / (NO_BASS * 0.5), 0.0, 1.0)
	for i in WAVES:
		var far := fposmod(_beats() + i, WAVES) / WAVES
		_waves.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * lerpf(2.5, WAVE_R, far)), _at + Vector3(0, TALL * 0.25, 0)))
		_waves.set_instance_color(i, Color(COLOUR, 0.6 * (1.0 - far) * (1.0 - far) * bass))


func _shown(mesh: Mesh) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = Models.material()
	m.scale = Vector3.ONE * SIZE
	_rig.add_child(m)
	return m


## Where the people wait: round the ring, clear of it, along the strip of land between the river and the inlet.
static func crowd_spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in 34:
		var a := i * 2.399963
		var p := DROP + Vector2(sin(a), cos(a)) * (DROP_R + 1.8 + 5.5 * fmod(i * 0.618, 1.0))
		if absf(p.x - DROP.x) < 9.0:
			out.append(p)
	return out


func _picture(row: String) -> Mesh:
	var pictures: Array = _art.figures[row]
	return pictures[posmod(int(_beats() / 2.0 * pictures.size()), pictures.size())]


func _beats() -> float:
	var secs := _music.get_playback_position() + AudioServer.get_time_since_last_mix() if _music != null and _music.playing else _clock
	return secs * 138.05 / 60.0


## Every frame, whatever the phase: the pose, the rope, the music, and the last minute at the ring.
func _tick(dt: float) -> void:
	if _ready_to_take(SCENE):
		_scene_script = _take(SCENE) as GDScript
		if stage == Stage.FLY and _rig == null:
			_ask(ART)
	if stage == Stage.NONE:
		if _ready_to_take(ART):
			_take(ART)
		return
	if _rig == null:
		if _asked.has(SCENE) or (_asked.has(ART) and ResourceLoader.load_threaded_get_status(ART) == ResourceLoader.THREAD_LOAD_IN_PROGRESS):
			return
		if not _build():
			return
	_clock += dt
	_kick_t -= dt
	(_rig.get_child(-1) as Node3D).visible = _music != null
	if _music != null:
		_wave()
	if stage == Stage.CARRY and phase == Phase.RUN:
		sling.fly(dt, heli, drop_at, DROP_R)
		_yaw = lerp_angle(_yaw, heli.rotation.y + PI, 1.0 - exp(-1.2 * dt))
		var pose := sling.pose(Sling.anchor_of(heli), _yaw)
		_rig.global_transform = pose
		_at = pose.origin
		var wild := sling.swing == Sling.Swing.WILD
		_cut = lerpf(_cut, NO_BASS if wild else BASS, 1.0 - exp(-BASS_RATE * dt))
		if _filter != null:
			_filter.cutoff_hz = _cut
		_mati.mesh = _picture("MATI_STILL" if wild else "MATI_GROOVE")
	else:
		_rig.global_transform = Transform3D(Basis(Vector3.UP, _yaw), _at)
		if stage != Stage.FLY:
			_mati.mesh = _picture("MATI_PUMP")
			_crowd.mesh = _picture("CROWD_PUMP")
	if stage == Stage.SCENE and phase == Phase.RUN and _show_t >= 0.0:
		_show_t += dt
		if _show_t >= CHEER:
			_show_t = -1.0  # once
			_play_scene()
	if phase == Phase.IDLE:
		_linger -= dt
		if _linger <= 0.0 or _flat(vehicle.call()[0], _at) > LINGER_R:
			_put_away()


func _run_tick(dt: float) -> void:
	_slow += dt
	if _slow < TICK or _rig == null:
		return
	var step := _slow
	_slow = 0.0
	match stage:
		Stage.FLY:
			_fly(step)
		Stage.CARRY:
			_carry(step)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _metres(d: float) -> String:
	return "%d m" % roundi(d) if d < 1000.0 else "%.1f km" % (d / 1000.0)


func _fly(dt: float) -> void:
	var v: Array = vehicle.call()
	var at: Vector3 = v[0]
	var d := _flat(at, _at)
	var hint := _w("hint_down" if d < 120.0 else "hint_home")
	var cue := []
	if not bool(v[2]):
		hint = _w("hint_heli")
		_hook_t = 0.0
		sling.uncoach()
	elif Sling.can_hook(d, at.y - _at.y - TALL, heli.speed()):
		_hook_t += dt
		if _hook_t >= Sling.HOOK_HOLD:
			_hook()
			return
	else:
		_hook_t = maxf(0.0, _hook_t - dt)
	if bool(v[2]):
		sling.coach(dt, at, heli.vel, _at + Vector3(0, TALL, 0))
		cue = sling.cue_words(dialogue)
	flight_status(_w("title"), "", _metres(d), hint if cue.is_empty() else cue, _hook_t / Sling.HOOK_HOLD, PICK_COLOUR)


## The rope is tight: the first kick of the music, and up they go.
func _hook() -> void:
	if _rig == null and not _build():
		return
	heli.landing = false
	heli.alt_target = maxf(heli.alt_target, Heli.CRUISE)
	heli.sling = 1.0
	sling.hook(_at, TALL)
	stage = Stage.CARRY
	_kick_t = FIRST_KICK
	_swing_t = 4.0
	_play_music()
	_beacon.pattern = Beacon.Pattern.SOLID
	_beacon.recolour(COLOUR)
	set_target(DROP, false, drop_at, DROP_R)
	set_mark(Vector3(CHECK.x, _ground(CHECK), CHECK.y), CHECK_R * 0.5, PICK_COLOUR)
	flight_status(_w("flight"), Sling.star_text(Sling.stars(true, checked)), _metres(_flat(heli.global_position, drop_at)), _w("hint_drop"))
	Access.buzz(40, 0.6)
	_line(MATI, "hook")
	_log("hooked on")


func _carry(dt: float) -> void:
	var d := _flat(heli.global_position, drop_at)
	if sling.stands_on(drop_at, DROP_R):
		_drop_t += dt
		if _drop_t >= DROP_HOLD:
			_set_down()
			return
	else:
		_drop_t = 0.0
	var to_check := Vector2(_at.x, _at.z).distance_to(CHECK)
	if not checked and to_check < CHECK_R:
		checked = true
		_unmark()
		hud.cue("ping")
		_sound("crowd_cheer", 0.0)
		_line(MATI, "bis")
		_log("sound check")
	var hint := _w("hint_drop")
	if sling.needs_reposition(drop_at, DROP_R):
		hint = QuestBook.words("flight_clear_load")
	elif sling.lowering:
		hint = _w("hint_lower" if sling.too_high(Sling.anchor_of(heli), drop_at) else "hint_hold")
	elif sling.swing == Sling.Swing.WILD:
		hint = _w("hint_swing")
	elif d < 90.0:
		hint = _w("hint_ring")
	elif not checked and to_check < CHECK_SHOWN:
		hint = _w("hint_check")
	var calm := sling.churn < Sling.CAREFUL
	flight_status(_w("flight"), Sling.star_text(Sling.stars(calm, checked)), _metres(d), hint,
			clampf(sling.churn / Sling.CAREFUL, 0.0, 1.0), COLOUR if calm else PICK_COLOUR)
	_chat(dt)


## A few short lines a run (F 2026-12-23: too much text): the first kick, two sights, a wild swing.
func _chat(dt: float) -> void:
	_swing_t -= dt
	_next_in -= dt
	if sling.swing == Sling.Swing.WILD and _swing_t <= 0.0:
		_swing_t = SWING_GAP
		_next_line = []
		_line(MATI, "swing")
		return
	if sling.lowering or _flat(_at, drop_at) < QUIET_R:
		_next_line = []
		return
	if not _next_line.is_empty():
		if _next_in <= 0.0:
			_line(_next_line[0], _next_line[1])
			_next_line = []
		return
	for i in SIGHTS.size():
		var s := SIGHTS[i]
		if not _seen.has(i) and _next_in <= 0.0 and Vector2(_at.x, _at.z).distance_to(s[0]) < float(s[1]):
			_seen[i] = true
			_line(s[2][0], s[2][1])
			_next_line = s[3]
			return


## Every line hangs on the stack, the patrol's too (their radio, over the music): it goes when the stack goes.
func _line(who: String, t: String) -> void:
	_next_in = ANSWER
	if dialogue != null and _rig != null:
		dialogue.say(_rig, who, "speaker_lift_mati" if who == MATI else "speaker_lift_patrol", t, 3.0, colour if who == MATI else Color("#7fb2ff"), TALL + 1.0, true)


func _sound(called: String, db: float) -> void:
	if sfx != null:
		sfx.play(called, db)


# --- the music ------------------------------------------------------------------------------------

func _play_music() -> void:
	_stop_music()
	_filter = AudioEffectHighPassFilter.new()
	_filter.cutoff_hz = BASS
	_filter.resonance = 0.4
	_cut = BASS
	Sfx.add_scene_bus(BUS, &"Music", [_filter] as Array[AudioEffect])
	Sfx.duck("speakers")
	_music = AudioStreamPlayer.new()
	_music.stream = load(MUSIC)
	_music.bus = BUS
	_music.volume_db = LOUD
	_music.process_mode = Node.PROCESS_MODE_ALWAYS  # on through the scene, where the game stands still
	add_child(_music)
	_music.play()


func _stop_music() -> void:
	if _music == null:
		return
	_music.stop()
	_music.queue_free()
	_music = null
	_filter = null
	Sfx.release("speakers")
	Sfx.drop_scene_bus(BUS)


# --- the ring and the scene -----------------------------------------------------------------------

func _set_down() -> void:
	stage = Stage.SCENE
	_show_t = 0.0
	_at = drop_at + Vector3(sling.p.x - drop_at.x, 0.0, sling.p.z - drop_at.z)
	var calm := sling.churn < Sling.CAREFUL
	var churn := sling.churn
	var secs := sling.secs
	sling.release()
	heli.sling = 0.0
	if _filter != null:
		_filter.cutoff_hz = BASS
	clear_target()
	_unmark()
	flight_status(_w("title"), "", "", _w("landed"))
	var p := pay(calm, checked)
	last = {"calm": calm, "checked": checked, "stars": p[2], "pay": p[0], "secs": secs, "churn": churn}
	result = Result.GOLD if p[2] == 3 else Result.SILVER
	pay_and_bank(p[0], p[1], JOB)
	_sound("crowd_cheer", 3.0)
	Access.buzz(50, 0.7)
	_log("set down: churn %.1f, %.0f s, sound check %s, %d stars, pay %d" % [churn, secs, checked, p[2], p[0]])


func _unmark() -> void:
	if _mark != null:
		_mark.visible = false


## The police scene over the stopped game, the HUD away; then the card. Without a screen or a camera (a check) the card
## comes at once.
func _play_scene() -> void:
	var cam := _beacon.get_viewport().get_camera_3d() if _beacon.is_inside_tree() else null
	if cam == null or not _live_up.is_valid() or scene != null:
		_card()
		return
	if _scene_script == null:
		_scene_script = _take(SCENE) as GDScript
	if _scene_script == null:
		_card()
		return
	scene = _scene_script.new()
	_beacon.get_parent().add_child(scene)
	scene.call("setup", _art, cam)
	scene.set("music", _music)
	scene.set("words", {"hush": Lang.pick(_w("hush")[0], _w("hush")[1]), "skip": Lang.pick(_w("skip")[0], _w("skip")[1])})
	var hud_was: bool = hud.visible
	hud.release_all()
	hud.visible = false
	_live_up.call(true)
	Sfx.scene_hold("speakers", true)
	scene.connect("finished", func() -> void:
		scene.queue_free()
		scene = null
		hud.visible = hud_was
		Sfx.scene_hold("speakers", false)
		_live_up.call(false)
		_card(), CONNECT_ONE_SHOT)
	scene.call("begin", hud.get_parent())
	_log("the police scene")


func _card() -> void:
	stage = Stage.RESULT
	var title := _w("done_title")
	var tally := _w("tally", ["★" if last["calm"] else "☆", "★" if last["checked"] else "☆"])
	var paid := _w("paid", [last["pay"], RESPECT])
	var stars := Sling.star_text(last["stars"])
	var body := ["%s\n%s" % [tally[0], paid[0]], "%s\n%s" % [tally[1], paid[1]]]
	var buttons := PackedStringArray(["DALEJ|NEXT", "%s|%s" % _w("replay_scene")])
	if int(last["stars"]) < 3:
		var missed := _w("missed_check" if last["calm"] else ("missed_calm" if last["checked"] else "missed_both"))
		for i in 2:
			body[i] += "\n" + str(missed[i])
		buttons.append("%s|%s" % _w("fly_again"))
	show_card(["%s %s" % [title[0], stars], "%s %s" % [title[1], stars]], body, buttons)


## The second button shows the scene again; it pays nothing.
func _card_pressed(index: int) -> void:
	if stage != Stage.RESULT:
		return
	if index == 1:
		stage = Stage.SCENE
		_play_scene()
	elif index == 2 and int(last["stars"]) < 3:
		finish()
		intent = "again"
		start()
	else:
		finish()


## The party goes on at the ring for a while after a delivery; any other end takes everything away.
func _ended() -> void:
	_unmark()
	if stage == Stage.CARRY:
		heli.sling = 0.0
		sling.release()
	if stage in [Stage.SCENE, Stage.RESULT]:
		_linger = LINGER
	else:
		_put_away()


func _put_away() -> void:
	_stop_music()
	if _rig != null:
		_rig.queue_free()
		_crowd_node.queue_free()
		_rig = null
		_mati = null
		_crowd = null
		_crowd_node = null
	_art = null
	stage = Stage.NONE


func _exit_tree() -> void:
	for path: String in _asked.keys():
		_take(path)
	_stop_music()
	if scene != null:
		Sfx.scene_hold("speakers", false)
