extends "res://scripts/activity.gd"
## Bitok po 200: the hidden hookah night (F 2026-12-11; docs/design/bitok-po-200.md, the lines in
## data/shisha.json). It replaced "Dym u Senatorka" (Ivan and Bogdan, F's joke for friends).
##
## Stas «Hodl», a crypto bro who bought at 69k and still holds, stands at the end of the supercar
## row of the Browary car meet (loud_cars.gd) in the evening, the green glow of his phone on his
## face. Nothing else marks him: no pin, no quest list, no call by itself. Stop the car beside him
## and he leans to the window ("Brat, jest tiemka. Jedziemy na kalik."): BIORĘ / NIE TERAZ. Then
## the drive to SENATOREK (the Warsaw Financial Centre, Emilii Plater 53): his rant in bubbles and
## his Bitcoin ticker on the status line, which follows the driving (fast and clean is a pump, hard
## braking a LIKWIDACJA, a crash a rugpull). At the lounge's entrance (the teal kerb ring and the
## gold ring at the revolving door) the two walk in: lounge.gd plays the face control, the lift,
## the table, the master's mix, the balcony and the pump. Back to Browary, the pay (he offers
## satoshis first).
##
## Replay only by choice: drive up to him again another evening. For the reel (F) the promo flag
## --shisha-call makes him phone instead ("📞 STAS"), then he waits at his kerb.
##
## An activity of the kit (activity.gd, tech-debt TD-1): the kit holds the call, the offer, the
## cards and their presses, the target, the ✕ and the end; this script keeps Stas, his spot, the
## places, the stages, the ticker, the lounge's hand-over and the pay. The stage INSIDE is the
## lounge's: no target, no status line, the run waits for `lounge_done`.
##
## Cost: a 0.25 s step; Stas at the meet is one person instance and his phone one small box (two
## draw calls while the meet is in view, none during the run); during the night the kit's beacon,
## and on the way to the lounge a second ring at the door (`set_mark`).
##
## Flags (dev_flags.gd; `install` and `joined` read them, main.gd the lounge's two): --shisha-call
## (Stas rings now), --shisha-meet (he gets in now), --shisha-spot (the car parked beside him at
## the meet: the hidden start plays), --shisha-door (he is in, the car 25 m from the lounge's
## entrance), --shisha-arrive, --shisha-lounge, --shisha-terrace, --shisha=0 (none), --shisha-log.

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Rave := preload("res://scripts/rave.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const LoudCars := preload("res://scripts/loud_cars.gd")
const Models := preload("res://scripts/models.gd")
const Club := preload("res://scripts/club.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

const DATA := "res://data/shisha.json"
const NAME := ["Bitok po 200", "Bitcoin at 200"]
const FRIEND := "Stas"
const COLOUR := Color("#2fb8a0")        ## the quest's colour: lounge teal
const PICK_COLOUR := Color("#ffc23a")   ## a friend waiting (the rides' amber)
const BUBBLE := Color("#7fe0cf")
const GOLD := Color("#e2bf7a")
const PHONE_GLOW := Color("#3dff7a")
const PUFFER := Color("#16161a")
const PATCH := Color("#c9d23a")   ## the parody compass badge «KAMIEŃ WYSPA» (F 2026-12-11)

## Stas's spot at the Browary meet (loud_cars.gd's frame: 0.6 m along Haberbuscha i Schielego from
## Grzybowska, 14.5 m west of it), beside the white coupe of the meet's back row, on the gate
## square's paving (clear of buildings: check_loud_cars.gd).
const SPOT_ST := Vector2(0.6, -14.5)
## Stopped within this of him (m), under STOP_KMH for HOLD s: he leans to the window.
const SPOT_R := 18.0
## After a no, he waits until the car has gone this far from him (m) and this long (s).
const SPOT_AWAY := 45.0
const SPOT_COOL := 60.0
## The Warsaw Financial Centre's portico on Emilii Plater (Emilii Plater 53).
const LOUNGE_LL := [52.23348, 21.00250]
const LOUNGE_STREET := "Plater"
## The revolving door under the canopy (landmarks.gd `_wcf_street`: WCF_LOW's first edge at
## WCF_DOOR_T), the canopy's front this far out of the facade.
const ENTRY_OUT := 7.5
const ENTRY_R := 6.0

## The quest's hours (any day): from the evening to the small hours.
static var HOURS: Vector2 = Pacer.span("shisha", "hours")
## Stas's own call (the promo ring and tests only: the game never lets it count, `auto`).
static var FIRST_CALL: Vector2 = Pacer.span("shisha", "first_call")
static var NEXT_CALL: Vector2 = Pacer.span("shisha", "next_call")
## A call that could not ring tries again this long after (s).
static var RETRY: float = Pacer.num("shisha", "retry")
const RING_LIFE := 25.0
## Stopping: within these metres of the ring, under STOP_KMH, for HOLD s.
const PICK_R := 7.0
const DOOR_R := 12.0
const STOP_KMH := 9.0
const HOLD := 0.8
## Bubbles: one scene line every SCENE_GAP s.
const SCENE_GAP := 3.4
const BUBBLE_S := 3.2
## Pay: the fare and respect; leaving early pays half and no respect.
const PAY := 120
const RESPECT := 30
const RESULT_LIFE := 14.0

## The ticker (Bitcoin in dollars, F 2026-12-11: about 47k in December 2026, so "po 200" is hope).
const BTC_START := Vector2(46200.0, 48400.0)
## Per 0.25 s step: a hard brake is a drop of BRAKE_KMH or more from over BRAKE_FROM km/h, a crash
## CRASH_KMH or more; a pump is PUMP_KMH or more held PUMP_S s.
const BRAKE_KMH := 7.0
const BRAKE_FROM := 30.0
const CRASH_KMH := 20.0
const PUMP_KMH := 60.0
const PUMP_S := 2.0
## A reaction line at most every REACT_GAP s.
const REACT_GAP := 6.0


## The run's stages (the kit's phases come first: idle, the call, the offer).
enum Stage { TO_STAS, TO_LOUNGE, INSIDE, DROP_STAS, RESULT }

const TICK := 0.25

var graph: LaneGraph
## Into the lounge (main.gd `_enter_lounge`: lounge.gd) with the votes dictionary, empty: the lounge
## asks them at the table and fills this same dictionary (the result card reads the pipe's name).
var enter_lounge: Callable
## Stas phones by himself (the game: never, it is a hidden quest; the promo flag rings him).
var auto := true
## He stands at the meet and leans to a car that stops (the game: on; checks turn it off).
var spot_on := true
var origin := [52.234, 21.024]
## A fixed seed for the call's clock and the ticker (checks); -1: by the dice.
var rng_seed := -1

var stage := Stage.TO_STAS
## Where Stas stands at the meet (game metres, ground height when there is a map).
var spot := Vector3.INF
## The kerbs on this map ({at, side, street, ...} as Rave.kerb_near), {} where none: Stas's (by
## the meet, for the phone's pickup and the drop) and the lounge's door.
var home := {}
var door := {}
## The votes: flavour "stas" / "tima" / "master", strength 1..5, the pipe's name (lounge.gd).
var votes := {}
## The revolving door's point on the pavement (Vector3.INF if no WCF door kerb).
var entry := Vector3.INF
## The lounge's outcome: "smoke", "terrace", "leave"; its score 0..9.
var outcome := ""
var score := 0
var last_pay := {}
var nights := 0
var scenes := {}
## The ticker: the price now and where the night began.
var btc := 47000.0
var btc_open := 47000.0

## Seconds of free play in the quest's hours until Stas phones (only with `auto`).
var call_in := 0.0
var _rng := RandomNumberGenerator.new()
## The 0.25 s step: the time gathered, and the step's length on the frame it falls due (else 0).
var _step_t := 0.0
var _due := 0.0
var _at := Vector3.ZERO
var _kmh := 0.0
var _prev_kmh := 0.0
var _flying := false
var _hold_t := 0.0
var _queue: Array = []
var _scene_t := 0.0
var _react_t := 0.0
var _pump_t := 0.0
## Met at the meet: he gets in at once (`_begin`).
var _met := false
## The spot's own clock: the hold beside him, and after a no the wait and the distance.
var _spot_t := 0.0
var _spot_cool := 0.0
var _spot_armed := true
var _waits := false
## Stas and his phone at the meet (none in checks without a world).
var _figure: MultiMeshInstance3D
var _phone: MeshInstance3D


func _init() -> void:
	tag = "shisha"
	colour = COLOUR
	rescue_calls = RescueCalls.HOLD  # the rescue calls wait for the night and go on after it (the director)
	dark = Color("#16161a")
	card_life = RING_LIFE
	clock = func() -> float: return 20.0


## Wires the night from the game (activity.gd `install`). None with --no-traffic or --shisha=0.
## `car` stays unset: the quest reads the car through `vehicle`. `enter_lounge` is main.gd's hook,
## set after the join (the lounge's room is main.gd's).
func install(ctx: GameCtx) -> bool:
	if ctx.traffic == null or ctx.graph == null or ctx.flags.shisha_flag == "0":
		return false
	super(ctx)
	name = "Shisha"
	dialogue = ctx.dialogue
	graph = ctx.graph as LaneGraph
	origin = ctx.data.get("origin", [52.234, 21.024])
	log_on = ctx.flags.shisha_log
	auto = ctx.flags._shisha_auto
	autopilot = ctx.flags.autopilot
	vehicle = ctx.vehicle
	clock = ctx.hour
	return true


## After the join: the test starts, at the moment main.gd made them. --shisha-call rings a second
## in; --shisha-meet puts the car at Stas's kerb and he gets in; --shisha-spot parks the car beside
## him (the hidden start); --shisha-door and --shisha-arrive have him in, the car up Emilii Plater
## from the lounge or stopped at its kerb. The lounge's own two (--shisha-lounge, --shisha-terrace)
## stay main.gd's, with its room.
func joined(ctx: GameCtx) -> void:
	var how: String = ctx.flags.shisha_flag
	var c: Node3D = ctx.car
	var put := func(p: Vector3, yaw: float) -> void:
		c.global_position = Vector3(p.x, map.ground_height(p.x, p.z), p.z)
		c.rotation.y = yaw
		c.vel = Vector3.ZERO
		c.forward_speed = 0.0
		c.reset_physics_interpolation()
	match how:
		"call":
			get_tree().create_timer(1.0).timeout.connect(func() -> void: ring())
		"meet":
			get_tree().create_timer(1.0).timeout.connect(func() -> void:
				put.call(home["at"], c.rotation.y)
				meet())
		"spot":
			# Parked beside him on Haberbuscha i Schielego: he leans to the window by himself.
			get_tree().create_timer(1.0).timeout.connect(func() -> void:
				var k: Vector3 = home["at"] if spot.distance_to(home["at"]) < SPOT_R else spot + Vector3(6.0, 0.0, 0.0)
				put.call(k, c.rotation.y))
		"door", "arrive":
			# Stas in, the car 25 m up Emilii Plater from the lounge's kerb, facing it; "arrive":
			# stopped in the kerb ring, so they walk in and the lounge plays itself.
			get_tree().create_timer(1.0).timeout.connect(func() -> void:
				meet()
				var k: Dictionary = door
				var yaw: float = k["yaw"]
				var back := 25.0 if how == "door" else 0.0
				put.call(k["at"] - Vector3(sin(yaw), 0.0, cos(yaw)) * back, yaw + PI))


func setup(world: Node3D) -> void:
	run_hours = HOURS
	super.setup(world)
	if rng_seed >= 0:
		_rng.seed = rng_seed
	else:
		_rng.randomize()
	call_in = _rng.randf_range(FIRST_CALL.x, FIRST_CALL.y)
	scenes = load_scenes()
	if graph != null:
		var s2 := LoudCars.at(SPOT_ST.x, SPOT_ST.y)
		spot = Vector3(s2.x, 0.0, s2.y)
		if map != null and map.has_method("ground_height"):
			spot.y = map.ground_height(spot.x, spot.z)
		var f := find_kerbs(graph, origin, Vector2(spot.x, spot.z))
		home = f["home"]
		door = f["door"]
		_build_figure(world)
	_pickup_ring()
	if not door.is_empty():
		entry = entry_point(door["at"])
		if map != null and map.has_method("ground_height"):
			entry.y = map.ground_height(entry.x, entry.z)
	_log("spot %s, home %s, door %s" % [spot, _where(home), _where(door)])


## Stas at the meet: one person in a black puffer (the actors' material, as the lounge's people)
## and his phone's green glow at chest height, facing the street.
func _build_figure(world: Node3D) -> void:
	if spot == Vector3.INF:
		return
	var face := atan2(LoudCars.FRAME_T.x, LoudCars.FRAME_T.y)
	var mat := Models.material().duplicate() as ShaderMaterial
	mat.set_shader_parameter("walk", 0.0)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = Models.person_mesh()
	mm.instance_count = 1
	InstanceBuffers.whiten(mm)
	mm.set_instance_custom_data(0, Color(PUFFER, 0.25))
	mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, face), Vector3.ZERO))
	_figure = MultiMeshInstance3D.new()
	_figure.name = "Stas"
	_figure.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_figure.multimesh = mm
	_figure.material_override = mat
	_figure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_figure.position = spot
	world.add_child(_figure)
	# His phone's green glow at chest height and the «KAMIEŃ WYSPA» compass patch on his left
	# sleeve (F 2026-12-11, the parody badge): one unshaded mesh in his frame, vertex colours.
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.vertex_color_use_as_albedo = true
	_phone = MeshInstance3D.new()
	_phone.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_phone.mesh = badge_mesh()
	_phone.material_override = glow
	_phone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_phone.position = spot
	_phone.rotation = Vector3(0.0, face, 0.0)
	world.add_child(_phone)
	_show_figure(false)


## The phone (green, in his hand at chest height, tilted to his face) and the parody compass
## patch on the puffer's left sleeve (yellow-green, a black compass and two buttons over it), in
## his own frame (+Z his front, +X his left).
static func badge_mesh() -> ArrayMesh:
	var st := Models._begin()
	Club._leaf(st, Vector3(0.0, 1.18, 0.32), Basis(Vector3.RIGHT, -0.6), Vector3(0.09, 0.16, 0.02), PHONE_GLOW)
	Club._leaf(st, Vector3(0.356, 1.27, 0.0), Basis.IDENTITY, Vector3(0.012, 0.11, 0.11), PATCH)
	Club._leaf(st, Vector3(0.363, 1.27, 0.0), Basis.IDENTITY, Vector3(0.006, 0.05, 0.05), Color("#111111"))
	for z: float in [-0.035, 0.035]:
		Club._leaf(st, Vector3(0.358, 1.345, z), Basis.IDENTITY, Vector3(0.012, 0.025, 0.025), Color("#1a1a1a"))
	return st.commit()


func _show_figure(on: bool) -> void:
	if _figure != null and _figure.visible != on:
		_figure.visible = on
		_phone.visible = on


# --- the rules (static: check_shisha.gd runs them) --------------------------------------------

## data/shisha.json: {scenes, taps, jars}.
static func load_data() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	return parsed if parsed is Dictionary else {}


static func load_scenes() -> Dictionary:
	return load_data().get("scenes", {})


## The quest's places on this map: Stas's kerb by the meet (`at`, game metres) and the lounge's
## door on Emilii Plater, each the nearest ground kerb ({} if none).
static func find_kerbs(g: LaneGraph, org: Array, at: Vector2) -> Dictionary:
	var d := Notebook.project(org, float(LOUNGE_LL[0]), float(LOUNGE_LL[1]))
	return {"home": Rave.kerb_near(g, at, 120.0), "door": kerb_named(g, d, 80.0, LOUNGE_STREET)}


## As Rave.kerb_near, but only on a street whose name has `name` in it (falls back to any).
static func kerb_named(g: LaneGraph, q: Vector2, reach: float, name: String) -> Dictionary:
	for r: float in [0.0, 15.0, 30.0, 45.0, 60.0, 80.0]:
		if r > reach:
			break
		for k in (1 if r == 0.0 else 12):
			var p: Vector2 = q + Vector2(r, 0).rotated(TAU * k / 12.0)
			var kerb := Rave.kerb_near(g, p, 20.0)
			if not kerb.is_empty() and name in String(kerb["street"]):
				return kerb
	return Rave.kerb_near(g, q, reach)


## The revolving door's pavement point, under the canopy's front, from landmarks.gd's WCF footprint;
## `toward` (the door kerb) picks the facade's street side.
static func entry_point(toward: Vector3) -> Vector3:
	var a0: Vector2 = Landmarks.WCF_LOW[0]
	var a1: Vector2 = Landmarks.WCF_LOW[1]
	var d := a0.lerp(a1, Landmarks.WCF_DOOR_T)
	var n := (a1 - a0).normalized().orthogonal()
	if n.dot(Vector2(toward.x, toward.z) - d) < 0.0:
		n = -n
	var p := d + n * ENTRY_OUT
	return Vector3(p.x, toward.y, p.y)


## In the quest's hours (they wrap past midnight).
static func open_at(hour: float) -> bool:
	return Rave.in_hours(hour, HOURS)


## The pay: [złoty, respect] for an outcome and the mini-game's score (0..9).
static func pay_for(how: String, mix_score: int) -> Array:
	if how == "leave":
		return [PAY / 2, 0]
	return [PAY, RESPECT + 2 * clampi(mix_score, 0, 9)]


## The votes' defaults when a card times out.
static func default_vote(k: int) -> int:
	return [0, 1, 0][k]


## A vote card at the table: [title pl, title en, body pl, body en, buttons].
static func vote_card(k: int) -> Array:
	match k:
		0:
			return ["KTO WYBIERA SMAK?", "WHO PICKS THE FLAVOUR?",
					"Stas chce coś na x100. Tima ze stolika obok ma 'sprawdzony offer'.", "Stas wants something for x100. The team at the next table has a 'proven offer'.",
					PackedStringArray(["STAS|STAS", "TIMA|THE TEAM", "MISTRZ|MASTER"])]
		1:
			return ["JAK MOCNA?", "HOW STRONG?",
					"Stas: na maksa, jak dźwignia. Mistrz Edik: dźwignia to likwidacja.", "Stas: all the way, like leverage. Master Edik: leverage is liquidation.",
					PackedStringArray(["STABLE|STABLE", "HOLD|HOLD", "X100|X100"])]
		_:
			return ["JAK NAZYWAMY FAJKĘ?", "WHAT DO WE CALL THE PIPE?",
					"Stas już wie. Stas zawsze wie.", "Stas already knows. Stas always knows.",
					PackedStringArray(["HODL|HODL", "MOON|MOON", "LAMBO|LAMBO"])]


## A vote's answer into the votes dictionary.
static func apply_vote(v: Dictionary, k: int, i: int) -> void:
	match k:
		0:
			v["flavour"] = ["stas", "tima", "master"][clampi(i, 0, 2)]
		1:
			v["strength"] = [1, 3, 5][clampi(i, 0, 2)]
		_:
			v["name"] = [["Hodl", "Hodl"], ["Moon", "Moon"], ["Lambo", "Lambo"]][clampi(i, 0, 2)]


## The scene the table plays after a vote.
static func vote_scene(v: Dictionary, k: int) -> String:
	match k:
		0:
			return "flavour_" + String(v.get("flavour", "master"))
		1:
			var s := int(v.get("strength", 3))
			return "strength_low" if s <= 2 else ("strength_high" if s >= 4 else "strength_mid")
	return "name"


## One ticker step: the price after `dt` s at `kmh` (km/h now, `prev` a step ago) and the scene the
## driving earned ("" none): a crash is a rugpull, a hard brake a liquidation, `pump_t` s at
## PUMP_KMH or more a pump. `roll` (0..1) is the dice. [price, scene, pump_t].
static func tick_btc(price: float, kmh: float, prev: float, dt: float, pump_t: float, roll: float) -> Array:
	var drop := prev - kmh
	if drop >= CRASH_KMH:
		return [price - lerpf(1500.0, 3000.0, roll), "rugpull", 0.0]
	if drop >= BRAKE_KMH and prev >= BRAKE_FROM:
		return [price - lerpf(300.0, 900.0, roll), "liquidation", 0.0]
	var p := price + (kmh - 25.0) * 1.6 * dt + lerpf(-12.0, 12.0, roll)
	if kmh >= PUMP_KMH:
		pump_t += dt
		if pump_t >= PUMP_S:
			return [p + lerpf(150.0, 450.0, roll), "pump", 0.0]
		return [p, "", pump_t]
	return [p, "", 0.0]


## The ticker on the status line: "BTC 47 312 $ +0,4%".
static func ticker(price: float, open: float) -> String:
	var n := roundi(price)
	var s := str(n % 1000).pad_zeros(3) if n >= 1000 else str(n)
	if n >= 1000:
		s = "%d %s" % [n / 1000, s]
	var ch := (price - open) / maxf(open, 1.0) * 100.0
	return "BTC %s $ %s%s%%" % [s, "+" if ch >= 0.0 else "-", ("%.1f" % absf(ch)).replace(".", ",")]


# --- the frame ------------------------------------------------------------------------------

## Every frame, in every phase: the quarter-second step. On it the car is read, the next bubble
## is said, Stas's spot is watched (idle), and his own call clock counts (with `auto` only).
func _tick(dt: float) -> void:
	_due = 0.0
	_step_t += dt
	if _step_t < TICK:
		return
	_due = _step_t
	_step_t = 0.0
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	_prev_kmh = _kmh
	_at = v[0]
	_kmh = v[1]
	_flying = v.size() > 2 and bool(v[2])
	_play(_due)
	_spot_tick(_due)
	# By day too (game_time.gd `by_day`, F 2026-11-19): a yes jumps the clock to HOURS (`run_hours`).
	if phase == Phase.IDLE and auto and _may_call() and GameTime.may_call(HOURS, float(clock.call())):
		call_in -= _due
		if call_in <= 0.0 and not (_ring_turn() and ring()):
			call_in = RETRY


## The kit's session clock is not Stas's: see `_tick`.
func _idle_tick(_dt: float) -> void:
	pass


func _may_call() -> bool:
	return bool(free_now.call()) and _has_places()


func _has_places() -> bool:
	return not home.is_empty() and not door.is_empty() and spot != Vector3.INF


## Stas waits at the meet in the quest's hours (by day too with time.by_day, as the call), the
## world free to start something (the player's own start gate). A car stopped beside him for HOLD
## s: he leans to the window (the offer). After a no he waits until the car has gone SPOT_AWAY m
## and SPOT_COOL s have passed.
func _spot_tick(dt: float) -> void:
	var waits := spot_on and phase == Phase.IDLE and _has_places() and GameTime.may_call(HOURS, float(clock.call()))
	_waits = waits
	_show_figure(waits)
	if not waits:
		_spot_t = 0.0
		return
	var d := Vector2(_at.x, _at.z).distance_to(Vector2(spot.x, spot.z))
	_spot_cool = maxf(0.0, _spot_cool - dt)
	if not _spot_armed:
		if d > SPOT_AWAY and _spot_cool <= 0.0:
			_spot_armed = true
		return
	if d <= SPOT_R and _kmh < STOP_KMH and not _flying and String(start_blocker.call()) == "":
		_spot_t += dt
	else:
		_spot_t = 0.0
	if _spot_t >= HOLD:
		_spot_t = 0.0
		lean_in()


## Stas stands at the meet now (his figure shows).
func stas_waits() -> bool:
	return _waits


## Stas leans to the window at the meet: the offer card, no call. False unless idle with places.
func lean_in() -> bool:
	if phase != Phase.IDLE or not _has_places():
		return false
	_met = true
	_spot_armed = false
	_spot_cool = SPOT_COOL
	_log("Stas leans in at the meet")
	_offer()
	return phase == Phase.OFFER


func _run_tick(_dt: float) -> void:
	if _due <= 0.0:
		return
	match stage:
		Stage.TO_STAS:
			_status_to("STAS · Browary Warszawskie", "", ["Zatrzymaj się przy Stasie", "Stop by Stas"], home["at"], PICK_COLOUR)
			if _arrived(_due, _at, _kmh, home["at"], PICK_R):
				_board()
		Stage.TO_LOUNGE:
			_ticker_tick(_due)
			_status_to("SENATOREK · Emilii Plater 53", ticker(btc, btc_open), ["Stań w kręgu: wejście pod złotym SENATOREK",
					"Stop in the ring: the way in is under the gold SENATOREK"], door["at"], COLOUR)
			if at_entrance(_at, _kmh, _due):
				_go_inside()
		Stage.DROP_STAS:
			_ticker_tick(_due)
			_status_to("STAS · na Browary", ticker(btc, btc_open), ["Odwieź Stasa na Browary", "Take Stas back to Browary"], home["at"], PICK_COLOUR)
			if _arrived(_due, _at, _kmh, home["at"], PICK_R):
				_drop()


## The ticker follows the driving; a reaction jumps the bubble queue (at most every REACT_GAP s).
func _ticker_tick(dt: float) -> void:
	_react_t = maxf(0.0, _react_t - dt)
	var r := tick_btc(btc, _kmh, _prev_kmh, dt, _pump_t, _rng.randf())
	btc = maxf(1000.0, float(r[0]))
	_pump_t = float(r[2])
	var said := String(r[1])
	if said != "" and _react_t <= 0.0:
		_react_t = REACT_GAP
		_react(said)
		_log("ticker %s: %s" % [said, ticker(btc, btc_open)])


## The arrow leads to the kerb itself (its own height); the ring stands beside it on the pavement.
func target_position() -> Vector3:
	if not has_target():
		return Vector3.INF
	match stage:
		Stage.TO_STAS, Stage.DROP_STAS:
			return home["at"]
	return door["at"]


func target_colour() -> Color:
	return COLOUR if phase == Phase.RUN and stage == Stage.TO_LOUNGE else PICK_COLOUR


## No stop assist at the kerbs (there was none before the kit).
func stop_spot() -> Vector3:
	return Vector3.INF


func _status_to(title: String, count: String, hint: Array, to: Vector3, tint: Color) -> void:
	var m := roundi(Vector2(_at.x, _at.z).distance_to(Vector2(to.x, to.z)))
	status(title, count, "%d m" % m, hint, _hold_t / HOLD, tint)


## Stopped in the kerb's ring or at the revolving door itself (a car driven up the forecourt).
func at_entrance(at: Vector3, kmh: float, dt: float) -> bool:
	if entry != Vector3.INF and Vector2(at.x, at.z).distance_to(Vector2(entry.x, entry.z)) <= ENTRY_R:
		return _arrived(dt, at, kmh, entry, ENTRY_R)
	return _arrived(dt, at, kmh, door["at"], DOOR_R)


func _arrived(dt: float, at: Vector3, kmh: float, to: Vector3, r: float) -> bool:
	if not _flying and Vector2(at.x, at.z).distance_to(Vector2(to.x, to.z)) <= r and kmh < STOP_KMH:
		_hold_t += dt
	else:
		_hold_t = 0.0
	if _hold_t >= HOLD:
		_hold_t = 0.0
		return true
	return false


# --- the call and the offer ---------------------------------------------------------------------

## The phone rings (the promo flag --shisha-call). False without the places or unless idle, and
## (F 2026-12-03 review) never over another call: it waits while a call's card is up or WEZWANIE
## waits on the context button (check_stuck_offer.gd).
func ring() -> bool:
	if not _has_places():
		return false
	if hud != null and hud.has_method("call_showing") and (hud.call_showing() or hud.pill_shown("call")):
		return false
	_met = false
	return super.ring()


func _call_card() -> Dictionary:
	return {"who": FRIEND, "about": ["Kumpel z Browarów. Kupił po 69. Dalej trzyma.",
			"Your mate from Browary. Bought at 69k. Still holding."]}


func _offer_card() -> Dictionary:
	if _met:
		return {"title": ["👋 STAS", FRIEND], "face": FRIEND,
				"body": ["„Brat, jest tiemka. Bitok po 200, do lata. Jedziemy na kalik do Senatorka, ja stawiam.”",
						"\"Bro, got a thing. Bitcoin at 200k, by summer. Hookah at Senatorek, my treat.\""]}
	return {"title": ["📞 STAS", FRIEND], "face": FRIEND,
			"body": ["„Brat, bitok po 200, jedziemy na kalik! Jestem na Browarach, przy białej furze.”",
					"\"Bro, Bitcoin at 200k, we're going for hookah! I'm at Browary, by the white car.\""]}


func _refused(timed_out: bool) -> void:
	if timed_out:
		hud.toast("Nieodebrane połączenie: %s" % FRIEND, "Missed call: %s" % FRIEND)
	elif phase == Phase.RING:
		hud.toast("Odrzucono. Stas napisze na grupie, że nie wierzysz w projekt.", "Declined. Stas will tell the group chat you don't believe in the project.")
	else:
		hud.toast("Stas: „Spoko, brat. Ty nie w holdzie, ty w strachu.”", "Stas: \"Fine, bro. You're not holding, you're scared.\"")


## Met at his kerb (a test flag, the story start): he gets in at once. False unless idle with places.
func meet() -> bool:
	if phase != Phase.IDLE or not _has_places():
		return false
	_met = true
	return super.meet()


func _met_words() -> String:
	return "met Stas in person"


## BIORĘ: met at the meet, he is in; by the phone, he waits at his kerb.
func _begin() -> void:
	_hold_t = 0.0
	if _met:
		_met = false
		_board()
		return
	stage = Stage.TO_STAS
	_place_pick(home)
	hud.toast("Jedź po Stasa na Browary", "Go and pick up Stas at Browary")
	_log("accepted: to Stas")


func _board() -> void:
	stage = Stage.TO_LOUNGE
	_hold_t = 0.0
	votes = {}
	btc = roundf(_rng.randf_range(BTC_START.x, BTC_START.y))
	btc_open = btc
	_pump_t = 0.0
	_react_t = REACT_GAP
	_prev_kmh = _kmh
	_queue.clear()
	_scene("board")
	_scene("leg", 4)
	_scene("arrive")
	_show_entrance()
	_log("Stas in at %s; to Emilii Plater 53 (kerb %s, door %s)" % [ticker(btc, btc_open), _where(door),
			"-" if entry == Vector3.INF else "%d,%d" % [roundi(entry.x), roundi(entry.z)]])


## The way in: the teal stop ring on the kerb and the gold ring and column at the revolving door.
func _show_entrance() -> void:
	var at: Vector3 = door["at"]
	var side: Vector3 = door["side"]
	_beacon.recolour(COLOUR)
	_beacon.pattern = Beacon.Pattern.SOLID
	set_target(Vector2(at.x, at.z), false, Vector3(side.x, at.y, side.z), PICK_R)
	if entry != Vector3.INF:
		set_mark(entry, ENTRY_R * 0.5, GOLD)


## The kit's beacon as a friend's ring: amber, dashed.
func _pickup_ring() -> void:
	_beacon.recolour(PICK_COLOUR)
	_beacon.pattern = Beacon.Pattern.DASHED


## Stas waits (or gets out) at kerb `k`: the dashed ring on the pavement beside it.
func _place_pick(k: Dictionary) -> void:
	clear_target()
	_pickup_ring()
	var at: Vector3 = k["at"]
	var side: Vector3 = k["side"]
	set_target(Vector2(at.x, at.z), true, Vector3(side.x, at.y, side.z), PICK_R)


# --- the lounge -------------------------------------------------------------------------------

## Stopped at the entrance: the two walk in, straight into the lounge (the face control, the lift
## and the table play inside, lounge.gd), the car waiting at the kerb.
func _go_inside() -> void:
	stage = Stage.INSIDE
	clear_target()
	_pickup_ring()
	hide_status()
	_queue.clear()
	_log("into the lounge")
	if enter_lounge.is_valid():
		enter_lounge.call(votes)
	else:
		for k in 3:
			apply_vote(votes, k, default_vote(k))
		lounge_done("smoke", 5)


## Stas and you are in the lounge (main.gd's test flags put them there).
func inside() -> bool:
	return phase == Phase.RUN and stage == Stage.INSIDE


## Straight into the lounge's stage (--shisha-lounge: main.gd opens the lounge itself).
func skip_inside() -> void:
	stage = Stage.INSIDE
	clear_target()
	hide_status()
	_queue.clear()


## From lounge.gd: how it ended ("smoke", "terrace", "leave") and the mix's score (0..9). The
## pump at the table moved the price: the way back starts from it.
func lounge_done(how: String, mix_score: int) -> void:
	if not inside():
		return
	outcome = how
	score = mix_score
	stage = Stage.DROP_STAS
	_hold_t = 0.0
	if how != "leave":
		btc = roundf(btc * 1.004)
	_prev_kmh = _kmh
	_place_pick(home)
	_scene("leave" if how == "leave" else "after")
	_log("out of the lounge: %s, score %d" % [how, mix_score])


func _drop() -> void:
	clear_target()
	hide_status()
	_queue.clear()
	_scene_t = 0.0
	_scene("drop")
	var p := pay_for(outcome, score)
	last_pay = {"zl": p[0], "respect": p[1], "outcome": outcome, "score": score}
	if wallet != null:
		wallet.pay(p[0], p[1], "shisha")
	nights += 1
	stage = Stage.RESULT
	var pipe: Array = votes.get("name", ["Hodl", "Hodl"])
	var pl := "Stas: „Mogę w satoszach?” +0,00004 BTC (≈ 7 zł). A za kurs: %d zł. +%d szacunku. Fajka „%s” w zeszycie." % [p[0], p[1], pipe[0]]
	var en := "Stas: \"Can I pay in sats?\" +0.00004 BTC (≈ 7 zł). And for the ride: %d zł. +%d respect. The pipe \"%s\" goes in the notebook." % [p[0], p[1], pipe[1]]
	if outcome == "leave":
		pl = "Stas: „Wyszliśmy przed pampem. Klasyka.” Za kurs: %d zł." % p[0]
		en = "Stas: \"We left before the pump. Classic.\" For the ride: %d zł." % p[0]
	show_card(["BITOK PO 200", "BITCOIN AT 200"], [pl, en], PackedStringArray(["OK"]), RESULT_LIFE, true)
	_log("done: %s, score %d, +%d zł +%d respect" % [outcome, score, p[0], p[1]])


## OK on the result card (or its 14 s): the night is over.
func _card_pressed(_index: int) -> void:
	finish()


# --- the end ------------------------------------------------------------------------------------

## The ✕ gives up only on the way there: inside it is the lounge's WYJDŹ, and on the way back Stas
## is taken home.
func _can_abort() -> bool:
	return stage in [Stage.TO_STAS, Stage.TO_LOUNGE]


func drop(by_player: bool) -> void:
	_queue.clear()
	_scene("abort")
	super.drop(by_player)


func _quit_words() -> Array:
	return ["Stas wraca piechotą", "Stas walks back"]


## Back to idle: the rescue calls again, the ring a friend's again, the next call drawn.
func _ended() -> void:
	_pickup_ring()
	_met = false
	_hold_t = 0.0
	_spot_t = 0.0
	call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)


# --- bubbles ------------------------------------------------------------------------------------

## Queues a scene's lines (data/shisha.json), `take` of them picked at random in order (0: all).
func _scene(id: String, take := 0) -> void:
	var rows: Array = scenes.get(id, [])
	if take > 0 and rows.size() > take:
		var pick: Array = []
		var idx := range(rows.size())
		idx.shuffle()
		idx = idx.slice(0, take)
		idx.sort()
		for i: int in idx:
			pick.append(rows[i])
		rows = pick
	_queue.append_array(rows)


## A reaction to the driving: one line of `id` said now, before the queue.
func _react(id: String) -> void:
	var rows: Array = scenes.get(id, [])
	if rows.is_empty():
		return
	_queue.push_front(rows[_rng.randi() % rows.size()])
	_scene_t = 0.0


func _play(dt: float) -> void:
	_scene_t -= dt
	if _scene_t > 0.0 or _queue.is_empty():
		return
	_scene_t = SCENE_GAP
	var row: Array = _queue.pop_front()
	if dialogue == null or dialogue.bubbles == null:
		return
	var anchor := func() -> Vector3:
		var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
		return v[0]
	dialogue.bubbles.say(anchor, String(row[0]), String(row[1]), String(row[2]), BUBBLE_S, BUBBLE, 2.2)


func _where(k: Dictionary) -> String:
	return "-" if k.is_empty() else "%d,%d (%s)" % [roundi(k["at"].x), roundi(k["at"].z), k["street"]]
