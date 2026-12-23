extends "res://scripts/activity.gd"
## Dead electric cars (F's ask, 2026-11-06): range anxiety, Warsaw edition.
##
## **The call.** Now and then, with nothing else on, the phone rings: BARTEK DZWONI. Answer it and
## Bartek, a mate from school, explains that his TESŁO Cyberżuk (our parody: an angular bare-steel
## electric pickup with green plates) stands at 0 % on a street across town. LECĘ! takes the player up
## in the helicopter at once (the car is left where it stands, as with the vehicle button). Fly
## to the car (Bartek waves next to it: the dashed pickup ring), come down until the sling hooks
## on, then carry the car on its rope to a charger by a real place (Elektrownia Powiśle, Hala
## Koszyki, Złote Tarasy, the Palace's car park), lower it onto the bay and it is set down and
## plugged in. On the way Bartek, who climbed in beside the pilot, talks: winter range, green
## plates and free parking, a diesel Pasatini blocking the charger, door handles that hide,
## updates, "ironic, burning kerosene to save the planet" (dialogue.json `ev_tow`). Swing the car
## too hard and he begs you to stop. ✕ sets the car down where it hangs (no pay).
##
## **The stranded ones.** Every few minutes a dead TESŁO stands with its hazards blinking in the
## kerb lane of a main road ahead (the crash scenes' spot rules: crash_scenes.gd `pick_spot`),
## traffic going round it (an invisible parked traffic car holds the lane: traffic.gd
## add_parked_car), its driver complaining in bubbles (`ev_stranded`) and KEBAB FM reading it
## out (`radio_host`, tag `ev`). From the helicopter, with nothing else on, come down over one
## and it hooks on as well: a shorter carry to the nearest charger for a tip.
##
## The car on the rope is a damped pendulum under the helicopter (`swing_step`, static: the check
## runs it), resting on whatever is under it (ground, deck or roof: map `top_height`). Cost: the
## car is one mesh (one draw call, the models' material) plus its hazards (one more, blinking),
## the rope a thin box (one), the charger a totem (one); only while a car is out. Idle: a timer.
##
## An activity of the kit (activity.gd, tech-debt TD-1): the call's two cards and their buttons,
## the target the arrow leads to, the ✕ and the end are the kit's. This script keeps what is the
## tow's own: Bartek's call clock (it stands while something else is on), the stranded cars, the
## sling, the carry and the pay. It is the kit's first activity that is flown (`flown`).
##
## Flags (main.gd): --ev-call (the call rings at once), --ev-tow (accepted at once, the
## helicopter over the car), --ev-tow=carry (the car already on the rope), --ev-stranded (a
## stranded car about 30 m ahead now), --ev=0 (none of it), --ev-log.

const Models := preload("res://scripts/models.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const CrashScenes := preload("res://scripts/crash_scenes.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Messages := preload("res://scripts/messages.gd")

const NAME := "TESŁO"
const MODEL := "Cyberżuk"
const CALLER := "Bartek"
## His questline's id (main.gd `_build_stories`, story_arc.json chapter 2 since 2026-12-10).
const STORY_ID := "tesla"
const COLOUR := Color("#3fd17a")        ## the job's colour: charger green
const PICK_COLOUR := Color("#ffc23a")   ## the car to pick up (the rescues' amber)
const FAIL_COLOUR := Color("#e2574c")
const BUBBLE := Color("#3fd17a")

## The call: seconds of free play before the first, then between calls (declined or done).
static var FIRST_CALL: Vector2 = Pacer.span("ev_tow", "first_call")
static var NEXT_CALL: Vector2 = Pacer.span("ev_tow", "next_call")
## A call that could not ring tries again this long after (s).
static var RETRY: float = Pacer.num("ev_tow", "retry")
## The ringing card waits this long before Bartek gives up.
const RING_LIFE := 25.0
## Where his car stands: a main road this far from the player.
const CAR_FROM := 450.0
const CAR_TO := 1050.0
## The sling: rope length (helicopter skids to the car's roof), hooking reach and speed.
const ROPE := 10.0
const HOOK_R := 7.0
const HOOK_SPEED := 8.0      ## m/s, the helicopter no faster than this
const HOOK_HOLD := 0.8
## Setting down: the car this close to the bay, resting on the ground, for DROP_HOLD s.
const DROP_R := 9.0
const DROP_HOLD := 0.6
## Near the bay the hanging car turns to lie along it, whichever way round is the shorter turn, and the
## last bit onto its middle is eased (F 2026-12-23: "when it lands the car changes direction").
const BAY_TURN_R := 45.0
const SETTLE := 0.5          ## s, and SETTLE_M more for each metre it is off the bay's middle
const SETTLE_M := 0.1
const REST := 0.35           ## the car's floor this close to the ground counts as resting
## A stalled push takes a second of near-zero horizontal speed to count as a blockage.
const ROOF_HINT_SPEED := 1.0  ## m/s
const ROOF_HINT_HOLD := 1.0
const ROOF_HINT_GAP := 8.0
## The pendulum: the air's drag on the car (per second: what makes it trail behind a flying
## helicopter, about 25° at full speed), the swing's own damping (its motion relative to the hook,
## so it doesn't add to the trail) and how far (radians) counts as a wild swing.
const AIR_DRAG := 0.15
const SWING_DAMP := 0.9
const SWING_WILD := 0.6
const SWING_GAP := 9.0
## Bartek talks every TALK_GAP s during the carry.
const TALK_GAP := Vector2(7.5, 11.0)
## Pay: the call, a stranded stranger's tip; a quick carry (under QUICK s from hooking) adds BONUS.
const PAY := 180
const RESPECT := 30
const TIP := 60
const TIP_RESPECT := 10
const QUICK := 150.0
const BONUS := 60
const RESULT_LIFE := 10.0
## The story result's handoff card waits this long for GRAJ / PÓŹNIEJ (then PÓŹNIEJ), as padel's does.
const HANDOFF_LIFE := 30.0
## The stranded cars: the first after FIRST_STRAND s, the next GAP_STRAND s after one clears.
static var FIRST_STRAND: Vector2 = Pacer.span("ev_tow", "first_strand")
static var GAP_STRAND: Vector2 = Pacer.span("ev_tow", "strand_gap")
const STRAND_LIFE := Vector2(170.0, 280.0)
const STRAND_TALK_R := 45.0
const STRAND_FAR := 650.0
const TICK := 0.25

## The chargers: next to these real places (map metres of a point of the landmark; the bay is the
## kerb lane of the nearest road, `setup`). Elektrownia Powiśle is the old power station: Bartek
## likes the name.
const CHARGERS := [
	{"id": "elektrownia", "place": "Elektrownia Powiśle", "at": Vector2(247.4, -772.6)},
	{"id": "koszyki", "place": "Hala Koszyki", "at": Vector2(-896.6, 1334.9)},
	{"id": "tarasy", "place": "Złote Tarasy", "at": Vector2(-1558.6, 461.2)},
	{"id": "palac", "place": "Pałac Kultury", "at": Vector2(-1080.0, 250.0)},
	{"id": "leguminy", "place": "Stadion Leguminy", "at": Vector2(1200.0, 1380.0)},
]
## The story's chapter 2 (F 2026-12-10: "Kebabulo, then the heli, landing somewhere close to padel";
## "the dead TESŁO near MDM, it's a nice area"): while TESŁO is the story's next chapter, Bartek's car
## always stands on Plac Konstytucji in front of MDM (STORY_CAR, the square's carriageway nearest it)
## and goes to the charger by Stadion Leguminy (STORY_CHARGER), ~430 m from WTS DESKA, where padel
## (chapter 3) starts. Any later call is the old one: a road 450-1050 m away, the charger by distance.
## F 2026-12-20 playtest ("it stands somehow under a house; put it in the middle, in front of MDM,
## so it can be seen"): STORY_CAR was (-560, 1355) with a 90 m reach, which found Waryńskiego's
## kerb by the west houses, hidden behind their roofs from the camera. Now the open middle of the
## square north of Hotel MDM (the west carriageway past the island, ~40 m from every house), and a reach of STORY_NEAR (check_ev_tow.gd keeps the
## car within it).
const STORY_CAR := Vector2(-548.0, 1300.0)
const STORY_CHARGER := "leguminy"
## How far round STORY_CAR a road for the car is looked for, and the shortest edge that holds it.
const STORY_REACH := 20.0
const STORY_EDGE := 20.0

## The car's size (x wide over the wheel arches, y high at the roof's peak, z long) and the paints.
## Another car is another `car_mesh` and its SIZE: the collider, the hook and the hazards follow.
const SIZE := Vector3(2.1, 1.82, 5.6)
const STEEL := Color("#a9b1b8")        ## the bare steel of the doors and the roof rails
const STEEL_DARK := Color("#939ba3")   ## the panels under the shoulder crease
const STEEL_LIGHT := Color("#b4bbc2")  ## the bonnet and the tailgate
const SEAM := Color("#4b5258")
const TRIM := Color("#24272b")         ## the bumpers, sills and arches, raw plastic
const COVER := Color("#3a4046")        ## the bed's roller cover
const GLASS := Color("#151b22")
## The bay's paint: this far over the road (m), and drawn as if this much nearer (m), as the road's own
## lines are (map_builder.gd `_drape_bias`: 0.38). Paint without it lies under the asphalt from above.
const PAINT_UP := 0.05
const PAINT_BIAS := 0.55
const STATION_GREEN := Color("#1fa85a")  ## the charging station's paint
const TYRE := Color("#141416")
const RIM := Color("#5c636b")
const PLATE := Color("#3fa34d")   ## Polish EV plates are green
const TAIL := Color("#d8202a")
const LAMP := Color("#ffffff")
const AMBER := Color("#ffae1a")

## The run's own stages (the kit has the call and the offer): flying to the car, the car on the
## rope, the car on the bay with the result card.
enum Stage { NONE, FLY, CARRY, RESULT }

var graph: LaneGraph
var traffic: Node3D
var radio: Node
var heli: Node3D
## Takes the player up in the helicopter (main.gd `_take_off`).
var take_off: Callable
var enabled := true
## The call (and the stranded cars) on their timers (off in test runs but for the flags).
var auto := true

var stage := Stage.NONE
var call_in := 0.0
## During the opening HELI is hidden until the first success. No loan for this tow.
var heli_available: Callable
## The road graph is fixed. Only an explicit call reserves this pickup out of order.
var _story_spot := {}
var _chapter_call := false
var strand_in := 0.0
## The car on the job: {at: Vector3, yaw, e, lane, s, driver, street, stranger: bool}; {} none.
var job := {}
## The stranded car out now (same keys), {} none.
var strand := {}
## The chargers found on the map: {id, place, at: Vector3 (the bay), yaw, side: Vector3 (the
## totem's spot)}.
var chargers: Array[Dictionary] = []
var target := -1
## Calls answered and carries finished this session (the check, the log).
var calls := 0
var carried := 0
var last_pay := {}

## The pendulum: the car's rope point (its roof) and velocity.
var hang := Vector3.ZERO
var hang_v := Vector3.ZERO
var _hook_t := 0.0
var _drop_t := 0.0
var _carry_clock := 0.0
var _roof_push := 0.0
var _roof_hint_shown := false
var _roof_hint_at := -INF
var _talk_t := 0.0
var _swing_t := 0.0
var _result_t := 0.0
## The quarter-second step's own time, and the session's clock for the log.
var _acc := 0.0
var _clock := 0.0
var _blink := 0.0
var _said_low := false
## A tow is on (from LECĘ! or the hook on a stranger's car to the end): `_ended` clears it.
var _towing := false
var _rng := RandomNumberGenerator.new()
var _heli_anchor := func() -> Vector3: return heli.global_position

var _car: MeshInstance3D
var _hazards: MeshInstance3D
var _body: StaticBody3D
var _rope: MeshInstance3D
var _totem: MeshInstance3D
var _bay_paint: MeshInstance3D
## The set-down car on its way to the bay's middle: {from, to: Transform3D, t, secs}; {} none.
var _settle := {}
var _strand_car: MeshInstance3D
var _strand_hazards: MeshInstance3D
var _strand_body: StaticBody3D
var spent_usec := 0


func _init() -> void:
	tag = "ev"
	colour = COLOUR
	rescue_calls = RescueCalls.HOLD  # the rescue calls wait for a tow and go on after it (the director)
	dark = Color("#2f6fb5")  # Bartek's shirt, in the pickup ring
	card_life = RING_LIFE
	flown = true


func setup(world: Node3D, seed_value := -1) -> void:
	super.setup(world)
	if seed_value >= 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	call_in = _rng.randf_range(FIRST_CALL.x, FIRST_CALL.y)
	strand_in = _rng.randf_range(FIRST_STRAND.x, FIRST_STRAND.y)
	var mesh := car_mesh()
	var lights := hazard_mesh()
	_car = _node(world, mesh)
	_hazards = _node(_car, lights)
	_body = _collider(_car)
	_strand_car = _node(world, mesh)
	_strand_hazards = _node(_strand_car, lights)
	_strand_body = _collider(_strand_car)
	_rope = _node(world, rope_mesh())
	_totem = _node(world, charger_mesh())
	_bay_paint = _node(_totem, bay_mesh())
	if map.get("flat_material") != null:
		_bay_paint.material_override = map.flat_material  # the road's own lines and paint
	_bay_paint.visible = true
	if graph != null:
		chargers = find_chargers(graph, map)
		_story_spot = story_spot(graph)
	var names := PackedStringArray()
	for c in chargers:
		names.append("%s %d,%d" % [c["id"], roundi(c["at"].x), roundi(c["at"].z)])
	_log("%d chargers (%s); first call in %.0f s, first stranded car in %.0f s" % [chargers.size(), ", ".join(names), call_in, strand_in])


## Wires the tow from the game (activity.gd `install`; main.gd's `_build_ev_tow` until TD-4 b2).
## None with --no-traffic or --ev=0. `car` and `autopilot` stay unset, as they always were.
func install(ctx: GameCtx) -> bool:
	if ctx.traffic == null or ctx.flags.ev_flag == "0":
		return false
	super(ctx)
	name = "EvTow"
	dialogue = ctx.dialogue
	graph = ctx.graph as LaneGraph
	traffic = ctx.traffic
	radio = ctx.radio
	heli = ctx.heli
	log_on = ctx.flags.ev_log
	auto = ctx.flags._ev_auto
	vehicle = ctx.vehicle
	take_off = ctx.take_off
	return true


## The --ev-* test starts, a second into the drive (main.gd's `_ev_start` until TD-4 b2).
func joined(ctx: GameCtx) -> void:
	var mode: String = ctx.flags.ev_flag
	if mode == "":
		return
	var at_car: Node3D = ctx.car
	var focus_at: Callable = ctx.focus_at
	get_tree().create_timer(1.0).timeout.connect(func() -> void: _test_start(mode, at_car, focus_at))


## `call`: Bartek rings. `stranded`: a stranded car ahead of the player's. `tow`: the call taken,
## the helicopter over his car, low enough to hook; `tow=carry`: 22 m up, the rope lifting it.
func _test_start(mode: String, at_car: Node3D, focus_at: Callable) -> void:
	match mode:
		"call":
			ring()
		"stranded":
			var p := at_car.global_position
			var f := -at_car.global_transform.basis.z
			place_stranded(Vector2(p.x, p.z), Vector2(f.x, f.z).normalized(), true)
		_:
			ring()
			card_pressed(0)  # the call answered
			card_pressed(0)  # LECĘ!
			if job.is_empty():
				return
			var at: Vector3 = job["at"]
			if not bool(vehicle.call()[2]):
				take_off.call()
			var carry := mode == "tow=carry"
			heli.place(at + Vector3(-3.0, 0.0, 2.0), heli.rotation.y, 22.0 if carry else ROPE + SIZE.y - 0.5)
			focus_at.call(heli.global_position)
			if carry:
				_hook()


func _node(parent: Node, mesh: Mesh) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = Models.material()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	m.visible = false
	parent.add_child(m)
	return m


## The car's box for the player's car to bump into (layer 1, as the walls), off while it hangs.
func _collider(parent: Node3D) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.set_meta(&"solid", &"parked")
	var s := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = SIZE
	s.shape = box
	s.position = Vector3(0, SIZE.y * 0.5, 0)
	b.add_child(s)
	b.process_mode = Node.PROCESS_MODE_DISABLED
	parent.add_child(b)
	return b


func _set_body(b: StaticBody3D, on: bool) -> void:
	b.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	b.collision_layer = 1 if on else 0


# --- meshes ---------------------------------------------------------------------------------

## The TESŁO Cyberżuk: a folded-steel wedge that reads from the air and across a street: one straight
## line up the bonnet and windscreen to a sharp peak, one down the roof and the bed's cover to the
## tail, a shoulder crease, black slab arches, a white light bar right across the nose and a red one
## across the tail; no grille, no handles, green plates. Local frame: +Z forward, origin on the
## ground (the rope ties on at the roof's middle, SIZE.y: the lifting eye).
static func car_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	var steel := Models.fin(STEEL)
	var dark := Models.fin(STEEL_DARK)
	var light := Models.fin(STEEL_LIGHT)
	var trim := Models.fin(TRIM)
	var seam := Models.fin(SEAM)
	var glass := Models.fin(GLASS)
	var nose := SIZE.z * 0.5
	# The cross-sections from nose to tail: z, then half-width and height of the sill, the shoulder
	# crease and the roof line.
	var cuts := [
		[nose - 0.06, 0.90, 0.52, 0.97, 0.95, 0.94, 1.04],   # the nose
		[1.72, 0.92, 0.46, 1.00, 1.03, 0.88, 1.33],          # the windscreen's foot
		[0.38, 0.92, 0.46, 1.00, 1.09, 0.70, SIZE.y - 0.02],  # the peak
		[-0.95, 0.92, 0.46, 1.00, 1.14, 0.76, 1.62],         # the cab's back
		[-nose + 0.05, 0.90, 0.62, 0.97, 1.21, 0.88, 1.36]]  # the tail
	var at := func(cut: int, row: int, sx: float) -> Vector3:
		var c: Array = cuts[cut]
		return Vector3(sx * float(c[1 + row * 2]), c[2 + row * 2], c[0])
	for sx: float in [-1.0, 1.0]:
		var out := Vector3(sx, 0, 0)
		for i in 4:
			s.quad_flat(at.call(i, 0, sx), at.call(i + 1, 0, sx), at.call(i + 1, 1, sx), at.call(i, 1, sx), dark, out)
			s.quad_flat(at.call(i, 1, sx), at.call(i + 1, 1, sx), at.call(i + 1, 2, sx), at.call(i, 2, sx), steel, out)
		# The side glass: one dark blade from the windscreen's foot, under the peak, to a point in the
		# bed's sail, with the steel roof rail left above it.
		var blade := func(cut: int, u: float, v: float) -> Vector3:
			var low: Vector3 = at.call(cut, 1, sx).lerp(at.call(cut + 1, 1, sx), u)
			var top: Vector3 = at.call(cut, 2, sx).lerp(at.call(cut + 1, 2, sx), u)
			return low.lerp(top, v) + Vector3(0.018 * sx, 0.006, 0)
		s.quad(blade.call(1, 0.12, 0.10), blade.call(1, 1.0, 0.10), blade.call(1, 1.0, 0.86), blade.call(1, 0.12, 0.72), glass, out)
		s.quad(blade.call(2, 0.0, 0.10), blade.call(2, 1.0, 0.12), blade.call(2, 1.0, 0.80), blade.call(2, 0.0, 0.86), glass, out)
		s.tri(blade.call(3, 0.0, 0.12), blade.call(3, 0.36, 0.42), blade.call(3, 0.0, 0.80), glass, out)
		# The door pillar over the glass and the shut lines under it.
		s.quad(blade.call(2, 0.10, 0.08) + out * 0.01, blade.call(2, 0.16, 0.08) + out * 0.01,
				blade.call(2, 0.16, 0.88) + out * 0.01, blade.call(2, 0.10, 0.88) + out * 0.01, seam, out)
		for z: float in [1.18, 0.22, -0.86]:
			s.quad(Vector3(sx * 0.942, 0.56, z - 0.018), Vector3(sx * 0.942, 0.56, z + 0.018),
					Vector3(sx * 1.012, 1.08, z + 0.018), Vector3(sx * 1.012, 1.08, z - 0.018), seam, out)
		s.box(Vector3(sx * 0.93, 0.42, 0.0), Vector3(0.14, 0.2, 2.5), trim)  # the sill
		# The black slab arches (straight cuts, no curve) over big covered wheels.
		for z: float in [1.78, -1.80]:
			var x := sx * SIZE.x * 0.5
			var arch := [Vector2(-0.68, 0.40), Vector2(-0.50, 0.90), Vector2(-0.30, 1.02), Vector2(0.30, 1.02), Vector2(0.50, 0.90), Vector2(0.68, 0.40)]
			for k in 5:
				var a: Vector2 = arch[k]
				var b: Vector2 = arch[k + 1]
				var ai := a * Vector2(0.78, 0.88)
				var bi := b * Vector2(0.78, 0.88)
				s.quad(Vector3(x, a.y, z + a.x), Vector3(x, b.y, z + b.x), Vector3(x, bi.y, z + bi.x), Vector3(x, ai.y, z + ai.x), trim, out)
				s.quad(Vector3(x, a.y, z + a.x), Vector3(x, b.y, z + b.x), Vector3(sx * 0.88, b.y, z + b.x), Vector3(sx * 0.88, a.y, z + a.x),
						trim, Vector3(0, (a.y + b.y) * 0.5 - 0.4, (a.x + b.x) * 0.5))
				# The dark of the well behind the wheel.
				s.tri(Vector3(sx * 1.014, 0.4, z), Vector3(sx * 1.014, a.y, z + a.x), Vector3(sx * 1.014, b.y, z + b.x), Models.fin(Models.WELL), out)
			s.wheel(Vector3(sx * 0.89, 0.44, z), 0.44, 0.29, 10, sx, Models.fin(TYRE), Models.fin(RIM))
			for turn in 3:  # the wheel cover's three dark slots
				var dir := Vector2.from_angle(PI / 3.0 * turn + PI / 6.0)
				var n := dir.orthogonal() * 0.035
				var cx := sx * 1.049
				var p := [dir * 0.24 + n, dir * 0.24 - n, -dir * 0.24 - n, -dir * 0.24 + n]
				s.quad(Vector3(cx, 0.44 + p[0].y, z + p[0].x), Vector3(cx, 0.44 + p[1].y, z + p[1].x),
						Vector3(cx, 0.44 + p[2].y, z + p[2].x), Vector3(cx, 0.44 + p[3].y, z + p[3].x), Models.fin(TYRE), out)
	# The top: bonnet, windscreen, glass roof, the bed's roller cover; steel rails run beside the glass.
	var tops := [light, steel, steel, steel]
	for i in 4:
		s.quad_flat(at.call(i, 2, -1.0), at.call(i, 2, 1.0), at.call(i + 1, 2, 1.0), at.call(i + 1, 2, -1.0), tops[i], Vector3.UP)
	for row: Array in [[1, 0.03, 0.97, 0.90, glass], [2, 0.05, 0.97, 0.86, glass], [3, 0.02, 0.96, 0.86, Models.fin(COVER)]]:
		var i: int = row[0]
		var pts: Array[Vector3] = []
		for q: Array in [[-1.0, row[1]], [1.0, row[1]], [1.0, row[2]], [-1.0, row[2]]]:
			var p: Vector3 = at.call(i, 2, q[0]).lerp(at.call(i + 1, 2, q[0]), q[1])
			pts.append(Vector3(p.x * float(row[3]), p.y + 0.015, p.z))
		s.quad(pts[0], pts[1], pts[2], pts[3], row[4], Vector3.UP)
		if i == 3:  # the slats
			for k in range(1, 6):
				var l := pts[0].lerp(pts[3], k / 6.0) + Vector3(0, 0.008, 0)
				var r := pts[1].lerp(pts[2], k / 6.0) + Vector3(0, 0.008, 0)
				s.quad(l, r, r + Vector3(0, 0.003, 0.03), l + Vector3(0, 0.003, 0.03), Models.fin(TRIM), Vector3.UP)
	s.box(Vector3(0, SIZE.y - 0.05, 0.0), Vector3(0.3, 0.1, 0.3), trim)  # the lifting eye the rope ties on
	# The nose and the tail: steel, black below, the light bars from edge to edge.
	for e: Array in [[0, 1.0], [4, -1.0]]:
		var i: int = e[0]
		var f: float = e[1]
		var out := Vector3(0, 0, f)
		s.quad_flat(at.call(i, 0, -1.0), at.call(i, 0, 1.0), at.call(i, 1, 1.0), at.call(i, 1, -1.0), light, out)
		s.quad_flat(at.call(i, 1, -1.0), at.call(i, 1, 1.0), at.call(i, 2, 1.0), at.call(i, 2, -1.0), light, out)
		s.box(Vector3(0, 0.52, f * (nose - 0.19)), Vector3(1.9, 0.26, 0.38), trim)
		s.box(Vector3(0, 0.53, f * nose), Vector3(0.52, 0.12, 0.03), Models.fin(PLATE))
	s.box(Vector3(0, 0.86, nose - 0.05), Vector3(1.94, 0.28, 0.05), trim)
	s.box(Vector3(0, 0.94, nose - 0.04), Vector3(1.96, 0.1, 0.07), Models.fin(LAMP, Models.HEAD_LAMP))
	s.box(Vector3(0, 1.17, -nose + 0.04), Vector3(1.94, 0.09, 0.06), Models.fin(TAIL, Models.TAIL_LAMP))
	# The floor, seen when it swings.
	s.quad(Vector3(-0.9, 0.42, nose - 0.2), Vector3(0.9, 0.42, nose - 0.2), Vector3(0.9, 0.42, -nose + 0.2), Vector3(-0.9, 0.42, -nose + 0.2), trim, Vector3.DOWN)
	return s.mesh()


## The hazard lights: four amber corners (a second node, blinked by toggling it).
static func hazard_mesh() -> ArrayMesh:
	var st := Models._begin()
	for f: float in [-1.0, 1.0]:
		for x: float in [-1.0, 1.0]:
			# Small at the nose, so that by day the white bar reads as the headlights.
			var at := Vector3(x * 0.86, 0.80, SIZE.z * 0.5 - 0.01) if f > 0.0 else Vector3(x * 0.78, 1.04, 0.01 - SIZE.z * 0.5)
			Models.box(st, at, Vector3(0.18 if f > 0.0 else 0.3, 0.08, 0.06), AMBER, Models.LIT_SIGN)
	return st.commit()


## The rope: a dark 12 cm box (thick enough to read from the follow camera) one metre long from y 0 down to -1 (scaled to the length).
static func rope_mesh() -> ArrayMesh:
	var st := Models._begin()
	Models.box(st, Vector3(0, -0.5, 0), Vector3(0.12, 1.0, 0.12), Color("#2b2620"))
	return st.commit()


## The charging station, made to be known at once from the helicopter (F 2026-12-23, "it must be plain
## that this is a charger"): a kerb bay painted green with a white bolt, two charging posts under a
## green roof with the same bolt on top, and a tall lit sign at its end. Local frame: +Z towards the
## bay, whose middle on the road is `bay`. One mesh, no canopy over the bay (the car comes from above).
static func charger_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	var white := Models.fin(Color("#f4f4f2"))
	var green := Models.fin(STATION_GREEN)
	var dark := Models.fin(TRIM)
	var lit := Models.fin(Color("#f4fff6"), Models.LIT_SIGN)
	var lit_green := Models.fin(COLOUR, Models.LIT_SIGN)
	# The roof on two posts behind the kerb, a lit edge towards the road, the bolt on top.
	for x: float in [-2.3, 2.9]:
		s.box(Vector3(x, 1.6, -0.75), Vector3(0.16, 3.2, 0.16), white)
	s.box(Vector3(0.3, 3.3, -0.35), Vector3(6.4, 0.2, 2.1), green)
	s.box(Vector3(0.3, 3.3, 0.71), Vector3(6.4, 0.2, 0.04), lit_green)
	_bolt(s, Vector3(0.3, 3.42, -0.35), Vector3.BACK * 0.85, Vector3.RIGHT * 2.0, white, Vector3.UP)
	# Two charging posts: a dark screen, a green band, the cable in its holster.
	for x: float in [-1.1, 1.7]:
		s.box(Vector3(x, 0.95, -0.2), Vector3(0.75, 1.9, 0.5), white)
		s.box(Vector3(x, 1.93, -0.2), Vector3(0.79, 0.1, 0.54), green)
		s.box(Vector3(x, 1.42, 0.06), Vector3(0.5, 0.42, 0.03), lit)
		s.box(Vector3(x + 0.44, 0.95, -0.1), Vector3(0.14, 0.34, 0.16), dark)
		s.box(Vector3(x + 0.44, 0.45, -0.04), Vector3(0.07, 0.8, 0.07), dark)
	# The sign: 6 m tall, green over white, a lit bolt on both faces.
	s.box(Vector3(-3.6, 3.0, -0.45), Vector3(1.7, 6.0, 0.36), white)
	for f: float in [1.0, -1.0]:
		var face := Vector3(-3.6, 4.7, -0.45 + f * 0.19)
		s.box(face, Vector3(1.6, 2.4, 0.03), lit_green)
		_bolt(s, face + Vector3(0, 0, f * 0.03), Vector3.RIGHT * 0.95, Vector3.UP * 1.0, lit, Vector3(0, 0, f))
	return s.mesh()


## The painted bay round `bay` (from the station, +z the road): a white frame, green inside, the bolt along
## it. In the ground's own terms (ground.gdshader: UV = depth bias and layer), so it lies on the
## asphalt; `slope` is the street's rise per metre along x and z.
static func bay_mesh(bay := Vector3(0.0, -0.12, 2.5), slope := Vector2.ZERO) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var at := bay + Vector3(0.0, PAINT_UP, 0.0)
	var white := Color("#f4f4f2")
	var bolt := PackedVector2Array([Vector2(0.3, 1.0), Vector2(-0.75, -0.12), Vector2(-0.05, -0.12), Vector2(0.05, 0.12)])
	var layers := [[white, _rect(8.6, 3.5)], [STATION_GREEN, _rect(8.2, 3.1)]]
	for k: float in [1.0, -1.0]:
		var half := PackedVector2Array()
		for q in bolt:
			half.append(Vector2(q.y * 2.2, q.x * 0.9) * k)
		layers.append([white, half])
	for i in layers.size():
		var p: PackedVector2Array = layers[i][1]
		var up := 0.01 * mini(i, 2)
		st.set_color(layers[i][0])
		st.set_uv(Vector2(PAINT_BIAS + up, MapBuilder.L_MARK))
		st.set_uv2(Vector2.ZERO)
		for t: Vector3i in [Vector3i(0, 1, 2), Vector3i(0, 2, 3)]:
			var a := p[t.x]
			var b := p[t.y]
			var c := p[t.z]
			for q: Vector2 in ([a, b, c] if (b - a).cross(c - a) > 0.0 else [a, c, b]):
				st.add_vertex(at + Vector3(q.x, up + q.dot(slope), q.y))
	return st.commit()


static func _rect(x: float, z: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-x, -z) * 0.5, Vector2(x, -z) * 0.5, Vector2(x, z) * 0.5, Vector2(-x, z) * 0.5])


## A lightning bolt round `at`: `across` its half width, `up` its half height, facing `out`.
static func _bolt(s: Models.Shape, at: Vector3, across: Vector3, up: Vector3, f: Array, out: Vector3) -> void:
	for k: float in [1.0, -1.0]:
		var p: Array[Vector3] = []
		for q: Vector2 in [Vector2(0.3, 1.0), Vector2(-0.75, -0.12), Vector2(-0.05, -0.12), Vector2(0.05, 0.12)]:
			p.append(at + across * q.x * k + up * q.y * k)
		s.tri(p[0], p[1], p[2], f, out)
		s.tri(p[0], p[2], p[3], f, out)


# --- static rules (check_ev_tow.gd runs them) ---------------------------------------------------

## One step of the car on the rope: `p` the rope's end (the car's roof), `v` its velocity, the
## helicopter's hook at `anchor` moving at `anchor_v`, `rope` long; `floor_y` is the top of whatever is under the car
## (its roof can't go below floor_y + SIZE.y). Gravity, damping, the rope's pull (it never
## stretches), the ground's push and friction. Returns [p, v, resting].
static func swing_step(p: Vector3, v: Vector3, anchor: Vector3, anchor_v: Vector3, rope: float, dt: float, floor_y: float) -> Array:
	v += Vector3(0, -9.8, 0) * dt
	v *= exp(-AIR_DRAG * dt)
	v = anchor_v + (v - anchor_v) * exp(-SWING_DAMP * dt)
	p += v * dt
	var d := p - anchor
	var len := d.length()
	if len > rope and len > 0.001:
		var n := d / len
		p = anchor + n * rope
		var out := v.dot(n)
		if out > 0.0:
			v -= n * out
	var resting := false
	var low := floor_y + SIZE.y
	if p.y <= low:
		p.y = low
		if v.y < 0.0:
			v.y = 0.0
		v.x *= exp(-6.0 * dt)
		v.z *= exp(-6.0 * dt)
		resting = true
	return [p, v, resting]


## The swing's angle from straight down (radians), 0 when the rope is slack or the car rests.
static func swing_angle(p: Vector3, anchor: Vector3) -> float:
	var d := p - anchor
	if d.length() < 0.5:
		return 0.0
	return d.angle_to(Vector3.DOWN)


## An edge that can hold a dead car: the crash scenes' rule (a main or secondary road of 2+ lanes,
## off bridges, decks and tunnels, long enough), so the traffic can go round it.
static func fits(g: LaneGraph, e: int) -> bool:
	return CrashScenes.fits(g, e)


## A spot for Bartek's car: a fitting edge crossing a point `lo`..`hi` m from `from` (any way),
## its kerb lane, the car in the middle of the edge's free part: {e, lane, s} or {}.
static func pick_car_spot(g: LaneGraph, from: Vector2, lo: float, hi: float, rng: RandomNumberGenerator, tries := 40) -> Dictionary:
	for k in tries:
		var q := from + Vector2.UP.rotated(rng.randf_range(-PI, PI)) * rng.randf_range(lo, hi)
		var edges: PackedInt32Array = g.grid.get(LaneGraph.cell_key(q), PackedInt32Array())
		if edges.is_empty():
			continue
		var k0 := rng.randi() % edges.size()
		for j in edges.size():
			var e := edges[(k0 + j) % edges.size()]
			if not fits(g, e):
				continue
			var s := clampf(g.project(e, q), g.e_s0[e] + CrashScenes.END_ROOM, g.e_s1[e] - CrashScenes.END_ROOM)
			# Never at the map's edge (lane_graph.gd `in_play`).
			if not g.in_play(g.point_at(e, s)):
				continue
			return {"e": e, "lane": g.e_lanes[e] - 1, "s": s}
	return {}


## The car's pose at spot {e, lane, s}: [position (on the road), yaw], nudged 0.4 m to the kerb.
static func pose(g: LaneGraph, spot: Dictionary) -> Array:
	var e: int = spot["e"]
	var s: float = spot["s"]
	var p := g.point_at(e, s, g.lane_offset(e, int(spot["lane"])) + 0.4)
	var d := g.direction(e, s)
	return [Vector3(p.x, g.height(e, s), p.y), atan2(d.x, d.y)]


## The chargers on this map: for each of CHARGERS, the kerb lane of the nearest ground road (off
## tunnels and bridges) within 180 m of its place; the totem stands on the pavement beside the bay.
static func find_chargers(g: LaneGraph, m: Node3D) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in CHARGERS:
		# snap() looks about a cell round its point: rings of points round the place, the hit
		# nearest the place wins.
		var hit: Array = []
		var best := INF
		for r: float in [0.0, 40.0, 80.0, 120.0, 160.0]:
			for k in (1 if r == 0.0 else 8):
				var q: Vector2 = c["at"] + Vector2(r, 0).rotated(TAU * k / 8.0)
				var h: Array = g.snap(q, 60.0, Vector2.ZERO, false, true, true)
				if h.is_empty() or g.e_dk[h[0]] >= 0 or g.e_s1[h[0]] - g.e_s0[h[0]] < 16.0:
					continue
				var d: float = g.point_at(h[0], h[2]).distance_to(c["at"])
				if d < best:
					best = d
					hit = h
			if not hit.is_empty():
				break
		if hit.is_empty():
			continue
		var e: int = hit[0]
		var lane := g.e_lanes[e] - 1
		var s := clampf(float(hit[2]), g.e_s0[e] + 6.0, g.e_s1[e] - 6.0)
		var lo := g.lane_offset(e, lane)
		var p := g.point_at(e, s, lo + 0.4)
		var side := g.point_at(e, s, lo + g.e_lw[e] * 0.5 + 1.1)
		var d := g.direction(e, s)
		var y := g.height(e, s)
		var sy: float = m.ground_height(side.x, side.y) if m != null and m.has_method("ground_height") else y
		out.append({"id": c["id"], "place": c["place"], "at": Vector3(p.x, y, p.y), "yaw": atan2(d.x, d.y), "e": e, "lane": lane, "s": s,
				"side": Vector3(side.x, maxf(sy, y), side.y), "face": atan2(p.x - side.x, p.y - side.y)})
	return out


## The charger for a car at `from`: the nearest at least `lo` m away (else the farthest), the
## stranger's tow (`near`) the nearest of all. -1 if there are none.
static func pick_charger(list: Array, from: Vector2, lo: float, near := false) -> int:
	var best := -1
	var best_d := INF
	var far := -1
	var far_d := -1.0
	for i in list.size():
		var at: Vector3 = list[i]["at"]
		var d := from.distance_to(Vector2(at.x, at.z))
		if d > far_d:
			far_d = d
			far = i
		if (near or d >= lo) and d < best_d:
			best_d = d
			best = i
	return best if best >= 0 else far


## The index of the charger `id` in `list` (-1 when the map has none there).
static func charger_index(list: Array, id: String) -> int:
	for i in list.size():
		if str(list[i]["id"]) == id:
			return i
	return -1


## The story's spot for Bartek's car (chapter 2): the kerb lane of the ground road of two lanes or
## more nearest STORY_CAR (within STORY_REACH m, an edge of STORY_EDGE m or longer, off tunnels,
## decks and bridges), the car in the middle of the edge: {e, lane, s}, or {} when there is none.
static func story_spot(g: LaneGraph) -> Dictionary:
	if g == null:
		return {}
	var best := {}
	var best_d := STORY_REACH
	for e in g.e_s0.size():
		if g.e_lanes[e] < 2 or g.e_tn[e] >= 0 or g.e_dk[e] >= 0 or g.e_bridge[e] != 0:
			continue
		var s0: float = g.e_s0[e]
		var s1: float = g.e_s1[e]
		if s1 - s0 < STORY_EDGE:
			continue
		var s := (s0 + s1) * 0.5
		var d := g.point_at(e, s).distance_to(STORY_CAR)
		if d < best_d:
			best_d = d
			best = {"e": e, "lane": g.e_lanes[e] - 1, "s": s}
	return best


## The dead TESŁO's lane on the map while its chapter is next (story_quests.gd `_gold_at`).
func gold_spot() -> Vector2:
	return Vector2.INF if _story_spot.is_empty() else graph.point_at(int(_story_spot["e"]), float(_story_spot["s"]))


## QUESTS and the phone can choose this chapter out of order. Preview never reserves the slot.
func story_ready() -> bool:
	return enabled and graph != null and not _story_spot.is_empty() and charger_index(chargers, STORY_CHARGER) >= 0 \
			and _flight_ready()


## Both Bartek entry points use the director's chapter gate and the vehicle's eligibility.
func _flight_ready() -> bool:
	return bool(opening_settled.call()) and (not heli_available.is_valid() or bool(heli_available.call()))


func story_ring() -> bool:
	if not idle() or not story_ready():
		return false
	_chapter_call = true
	return super.ring()


func rings_for(story: String) -> bool:
	return story == STORY_ID or (story == "" and not _story_run())


func ring_again(story: String) -> bool:
	return story_ring() if story == STORY_ID else ring()


## An explicit chapter or the next chapter in order.
func _story_run() -> bool:
	return _chapter_call or (wallet != null and "intro" in wallet and story_next(wallet.intro, wallet.jobs))


## The pay for a carry: [złoty, respect, bonus], a stranger's tip or Bartek's, quick or not.
static func pay(stranger: bool, secs: float) -> Array:
	var bonus := BONUS if secs <= QUICK else 0
	if stranger:
		return [TIP + bonus / 2, TIP_RESPECT, bonus / 2]
	return [PAY + bonus, RESPECT, bonus]


# --- the frame ------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not enabled or dt <= 0.0:
		return
	var t0 := Time.get_ticks_usec()
	super._process(dt)
	spent_usec += Time.get_ticks_usec() - t0


## Every frame, whatever the phase: the hazards' blink, the pendulum, and the quarter-second step.
func _tick(dt: float) -> void:
	_clock += dt
	_blink += dt
	var on := fmod(_blink, 0.9) < 0.45
	if _hazards.visible != on and _car.visible and stage != Stage.RESULT:
		_hazards.visible = on
	if _strand_car.visible and _strand_hazards.visible != on:
		_strand_hazards.visible = on
	if stage == Stage.CARRY:
		_carry(dt)
	elif not _settle.is_empty():
		_settle_down(dt)
	_acc += dt
	if _acc >= TICK:
		step(_acc)
		_acc = 0.0


## The slow part, every TICK s: the stranded cars, Bartek's own call clock, the run's stages.
func step(dt: float) -> void:
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	var at: Vector3 = v[0]
	var flying: bool = v[2]
	_strand_tick(dt, at, flying)
	if phase == Phase.IDLE:
		var invitation := STORY_ID if _story_run() else ""
		# F's rule (a finished mission's character never calls again; phone review 2026-12-20 B06):
		# once his chapter is done Bartek's own call stays quiet; strangers' cars and replay stay.
		var done := invitation == "" and story_closed_now(STORY_ID)
		if auto and not done and automatic_story(invitation) and _free():
			call_in -= dt
			# Not again straight after its own call while another's waits (TD-3's variety): retry.
			if call_in <= 0.0 and not (_ring_turn(invitation) and ring()):
				call_in = RETRY
		_stranger_hook(dt, at, flying)
		return
	match stage:
		Stage.FLY:
			_fly(dt, at, flying)
		Stage.CARRY:
			_carry_status()
		Stage.RESULT:
			# The car stays on the bay for a moment, the card up or already closed, then it goes.
			_result_t += dt
			var asking := str(job.get("next", "")) != "" and _card_up  # the handoff waits for its answer
			if (_result_t > RESULT_LIFE and not asking) or Vector2(at.x, at.z).distance_to(Vector2(job["at"].x, job["at"].z)) > 220.0:
				finish()


## The kit's call clock is not used: Bartek's own (`call_in`, in `step`) stands while something
## else is on, and the stranded cars share the step.
func _idle_tick(_dt: float) -> void:
	pass


func _free() -> bool:
	return free_now.is_valid() and bool(free_now.call()) and chargers.size() > 0


## Bartek's run waits for the helicopter: flying to his car (a player who landed on the way is
## on the ground). hints.gd's "tesla" points at the HELI chip then (main.gd `_hints_frame`).
func needs_heli() -> bool:
	return phase == Phase.RUN and stage == Stage.FLY


## Bartek's TESŁO is the story's next chapter (story_arc.gd), for the same hint before his call.
static func story_next(intro: Dictionary, jobs: Dictionary) -> bool:
	return StoryArc.next_id(intro, jobs) == STORY_ID


## The car hangs on the rope: the vehicle button can't land (main.gd).
func carrying() -> bool:
	return stage == Stage.CARRY


## The arrow's point: the car to pick up, then the charger's bay, at their own height (a car on
## a bridge deck stands above the ground the kit's target is put on).
func target_position() -> Vector3:
	if stage == Stage.CARRY and target >= 0:
		return chargers[target]["at"]
	return job.get("at", Vector3.ZERO)


func target_colour() -> Color:
	return COLOUR if stage == Stage.CARRY else PICK_COLOUR


## No stop assist: the rings are for the helicopter.
func stop_spot() -> Vector3:
	return Vector3.INF


# --- the call -------------------------------------------------------------------------------

## The phone rings (--ev-call too): the first card, ANSWER / DECLINE. False with no chargers.
func ring() -> bool:
	if _story_run():
		return story_ring()
	if chargers.is_empty() or graph == null or not _flight_ready():
		return false
	return super.ring()


func _call_card() -> Dictionary:
	return {"who": CALLER, "about": ["Kumpel z liceum. Ma elektryka. Mówi tylko o nim.", "School mate. Went electric. Talks of nothing else."]}


## He talks: where the car is and where it must go; LECĘ! / NIE TERAZ. Nothing ({}: no offer)
## when no road has room for his car.
func _offer_card() -> Dictionary:
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	var from := Vector2((v[0] as Vector3).x, (v[0] as Vector3).z)
	var story := _story_run()
	if story and not story_ready():
		return {}
	var spot := _story_spot if story else pick_car_spot(graph, from, CAR_FROM, CAR_TO, _rng)
	var bay := charger_index(chargers, STORY_CHARGER) if story else -1
	if not story and spot.is_empty():
		spot = pick_car_spot(graph, from, 150.0, CAR_TO * 1.6, _rng)
	if spot.is_empty():
		return {}
	var p := pose(graph, spot)
	job = {"at": p[0], "yaw": p[1], "e": spot["e"], "lane": spot["lane"], "s": spot["s"], "street": graph.e_name[spot["e"]],
			"stranger": false, "driver": null, "story": story}
	target = bay if story else pick_charger(chargers, Vector2(p[0].x, p[0].z), 600.0)
	var street: String = job["street"] if job["street"] != "" else "jakiejś bocznej"
	var street_en: String = job["street"] if job["street"] != "" else "some side street"
	var place: String = chargers[target]["place"]
	_log("offer: car on %s at %d,%d, charger %s %.0f m on" % [street_en, roundi(p[0].x), roundi(p[0].z), chargers[target]["id"],
			Vector2(p[0].x, p[0].z).distance_to(Vector2(chargers[target]["at"].x, chargers[target]["at"].z))])
	# Chapter 2's call names the square and the charger (dialogue.json `ev_tow`, tag "story_offer";
	# without that line the ordinary call below, which names the street and the place too).
	var said: Array = dialogue.line("ev_tow", "story_offer", true) if story and dialogue != null else []
	if said.size() >= 2:
		return {"title": ["📞 %s" % CALLER.to_upper(), CALLER], "face": CALLER,
				"body": StoryArc.prepend(StoryArc.hook(STORY_ID, "opening"),
						[str(said[0]).replace("{car}", NAME), str(said[1]).replace("{car}", NAME)])}
	return {"title": ["📞 %s" % CALLER.to_upper(), CALLER], "face": CALLER,
			"body": ["„Siema! Słuchaj, mam sprawę… Moje %s stanęło na %s. Zero procent. Aplikacja mówiła, że dojadę, ale chyba liczyła latem. Podepniesz go helikopterem na linę i zaniesiesz pod ładowarkę przy %s? Stawiam kawę. Dwie. Ładowanie i tak potrwa.”" % [NAME, street, place],
			"\"Hey! Listen, I need a favour… My %s died on %s. Zero percent. The app said I'd make it, but I think it was counting in summer. Can you hook it on a rope under the helicopter and fly it to the charger by %s? Coffee's on me. Two. Charging takes ages anyway.\"" % [NAME, street_en, place]]}


## Bartek's words when the call or the offer is turned down, or nobody answers.
func _refused(timed_out: bool) -> void:
	if _story_run():
		return  # Bartek's SMS is the pinned chapter's subtitle.
	if timed_out and phase == Phase.RING:
		hud.toast("Nieodebrane połączenie: %s" % CALLER, "Missed call: %s" % CALLER)
	elif phase == Phase.RING:
		hud.toast("Odrzucono. %s odłożył telefon." % CALLER, "Declined. %s put his phone down." % CALLER)
	else:
		hud.toast("„Spoko, poczekam. Mam 0 %%, czasu mam dużo.”", "\"No worries, I'll wait. I've got 0 %%, I've got time.\"")


## Only the authored route can mark or finish the chapter. A stranger's tow and Bartek's
## ordinary calls stay ordinary even when a chapter is unfinished.
func _invite() -> Array:
	# At idle the director still needs the chapter id for priority and completed-call suppression.
	if phase == Phase.IDLE:
		return super()
	return super() if _chapter_call and not bool(job.get("stranger", false)) else []


## The run begins: LECĘ! (--ev-tow too), his car on the road, the helicopter up, the pickup ring
## with Bartek; or a stranger's car already hooked on (`_stranger_hook`), straight to the carry.
func _begin() -> void:
	_towing = true
	if bool(job.get("stranger", false)):
		_hook()
		return
	calls += 1
	_show_car(_car, _hazards, _body, job)
	job["driver"] = _hold_lane(job)
	var car_at: Vector3 = job["at"]
	_beacon.pattern = Beacon.Pattern.DASHED
	_beacon.waving = true
	_beacon.recolour(PICK_COLOUR)
	set_target(Vector2(car_at.x, car_at.z), true, car_at + Vector3(-1.6, 0, 1.2).rotated(Vector3.UP, float(job["yaw"])), HOOK_R)
	stage = Stage.FLY
	_hook_t = 0.0
	_said_low = false
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	if not bool(v[2]) and take_off.is_valid():
		take_off.call()
	# Onboarding pass 19 Dec: LECĘ! has just put the player in the air (above), so the old "Do
	# śmigłowca!" told a player already flying, often for the first time, to go and find it. A player
	# who lands again gets that from the status line (`_fly`).
	hud.toast("W górę! Leć do %s i zniż się nad auto" % NAME, "You're up! Fly to the %s and come down over it" % NAME)
	_log("accepted: flying to the car")


# --- flying to the car and hooking ------------------------------------------------------------

func _fly(dt: float, at: Vector3, flying: bool) -> void:
	var car_at: Vector3 = job["at"]
	var flat := Vector2(at.x, at.z).distance_to(Vector2(car_at.x, car_at.z))
	var above := at.y - (car_at.y + SIZE.y)
	var hint := "Zniż się nad %s (▼), aż lina zaczepi" % NAME
	var hint_en := "Come down over the %s (▼) until the sling hooks on" % NAME
	if not flying:
		hint = "Do śmigłowca! (przycisk pojazdu)"
		hint_en = "Take the helicopter (the vehicle button)"
		_hook_t = 0.0
	elif can_hook(flat, above, heli.speed()):
		_hook_t += dt
		if _hook_t >= HOOK_HOLD:
			_hook()
			return
	else:
		_hook_t = maxf(0.0, _hook_t - dt)
		if flat < 40.0 and not _said_low:
			_said_low = true
			_say("hello")
	status("%s %s · 0%%" % [NAME, MODEL], "", "%d m" % roundi(flat), [hint, hint_en], _hook_t / HOOK_HOLD, PICK_COLOUR)


## The sling hooks on: the helicopter within HOOK_R m of the car, its hook no more than the rope
## above the roof (and not inside it), going no faster than HOOK_SPEED.
static func can_hook(flat: float, above: float, speed: float) -> bool:
	return flat <= HOOK_R and above >= 0.5 and above <= ROPE + 2.0 and speed <= HOOK_SPEED


func _hook() -> void:
	# A landing begun over the car sinks the helicopter through the hook band: hooked, it must not
	# go on and touch down with the car on the rope (H can't cancel it once carrying).
	if "landing" in heli:
		heli.landing = false
	_release_lane(job)
	_set_body(_body, false)
	hang = job["at"] + Vector3(0, SIZE.y, 0)
	hang_v = Vector3.ZERO
	_rope.visible = true
	heli.sling = 1.0
	stage = Stage.CARRY
	_carry_clock = 0.0
	_roof_push = 0.0
	_roof_hint_shown = false
	_talk_t = 5.0
	_swing_t = 5.0  # the first yank is expected
	_drop_t = 0.0
	var c: Dictionary = chargers[target]
	var side: Vector3 = c["side"]
	var on_road: Vector3 = c["at"]
	var on := Basis(Vector3.UP, float(c["face"]))
	var rise := func(way: Vector3, reach: float) -> float:
		var a := on_road + on * way * reach
		var b := on_road - on * way * reach
		return (map.ground_height(a.x, a.z) - map.ground_height(b.x, b.z)) / (2.0 * reach)
	_bay_paint.mesh = bay_mesh(Vector3(0.0, on_road.y - side.y, Vector2(on_road.x - side.x, on_road.z - side.z).length()),
			Vector2(rise.call(Vector3.RIGHT, 4.0), rise.call(Vector3.BACK, 1.2)))
	_totem.global_transform = Transform3D(on, side)
	_totem.visible = true
	var bay: Vector3 = c["at"]
	_beacon.pattern = Beacon.Pattern.SOLID
	_beacon.waving = false
	_beacon.recolour(COLOUR)
	set_target(Vector2(bay.x, bay.z), false, bay, DROP_R)
	_say("elektrownia" if c["id"] == "elektrownia" and not bool(job["stranger"]) else "hook", true)
	Access.buzz(30, 0.4)
	_log("hooked (%s) -> %s" % ["a stranger's car" if job["stranger"] else "Bartek's car", c["id"]])


# --- the carry --------------------------------------------------------------------------------

## Every frame while the car hangs: the pendulum, the car's pose, the rope.
func _carry(dt: float) -> void:
	_roof_hint(dt)
	var anchor := _anchor()
	var before := hang
	var floor_y := _floor(hang, anchor)
	var hv: Vector3 = heli.vel
	var r := swing_step(hang, hang_v, anchor, Vector3(hv.x, heli.vy, hv.z), ROPE, minf(dt, 0.05), floor_y)
	hang = r[0]
	hang_v = r[1]
	# A roof the car can't sit on under the hook is a wall (Autopilot run, 2026-11-06: swung over
	# a 108 m tower's footprint the car "rested" on its roof, 50 m above the helicopter): the car
	# stays where it was across, losing its sideways speed.
	if map != null and is_wall(map.top_height(hang.x, hang.z, 1.2), anchor.y):
		hang.x = before.x
		hang.z = before.z
		hang_v.x = 0.0
		hang_v.z = 0.0
	var resting: bool = r[2]
	job["resting"] = resting
	# The car turns with the helicopter, slowly, and tilts with the rope while it hangs; near the bay
	# it turns to lie along it.
	var bay: Vector3 = chargers[target]["at"]
	var near := Vector2(hang.x - bay.x, hang.z - bay.z).length() < BAY_TURN_R
	var yaw := lerp_angle(float(job["yaw"]), _bay_yaw() if near else heli.rotation.y + PI, 1.0 - exp(-1.2 * dt))
	job["yaw"] = yaw
	var up := Vector3.UP if resting else (anchor - hang).normalized().lerp(Vector3.UP, 0.6).normalized()
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	var right := up.cross(fwd).normalized()
	fwd = right.cross(up).normalized()
	var b := Basis(right, up, fwd)
	_car.global_transform = Transform3D(b, hang - up * SIZE.y)
	job["at"] = hang - Vector3(0, SIZE.y, 0)
	var d := anchor - hang
	var len := d.length()
	if len > 0.05:
		var ry := d / len
		var rz := (Vector3.RIGHT if absf(ry.x) < 0.9 else Vector3.FORWARD).cross(ry).normalized()
		var rx := ry.cross(rz).normalized()
		# rope_mesh runs from 0 down to -1: its local +y is the way up the rope (car to hook).
		_rope.global_transform = Transform3D(Basis(rx, ry, rz) * Basis.from_scale(Vector3(1, len, 1)), anchor)
	_carry_clock += dt


## The way the car lies on its bay: along the lane, nose first or tail first, the nearer to how it
## hangs now.
func _bay_yaw() -> float:
	var yaw: float = chargers[target]["yaw"]
	return yaw if absf(angle_difference(float(job["yaw"]), yaw)) <= PI * 0.5 else yaw + PI


## The set-down car eases from where it touched the ground onto the bay's middle.
func _settle_down(dt: float) -> void:
	_settle["t"] = float(_settle["t"]) + dt
	var k := smoothstep(0.0, 1.0, float(_settle["t"]) / float(_settle["secs"]))
	_car.global_transform = (_settle["from"] as Transform3D).interpolate_with(_settle["to"], k)
	if k >= 1.0:
		_settle = {}


## PT-70: tell the player to climb after a roof holds the loaded helicopter against the stick.
func _roof_hint(dt: float) -> void:
	if not heli.blocked or heli.input_dir == Vector3.ZERO or heli.speed() >= ROOF_HINT_SPEED:
		_roof_push = 0.0
		_roof_hint_shown = false
		return
	if _roof_hint_shown:
		return
	_roof_push += dt
	if _roof_push < ROOF_HINT_HOLD or _clock - _roof_hint_at < ROOF_HINT_GAP:
		return
	var words: Array = dialogue.line("ev_tow", "roof_blocked", true) if dialogue != null else []
	if words.is_empty():
		return
	_roof_hint_shown = true
	_roof_hint_at = _clock
	hud.toast(words[0], words[1], Messages.ALERT)
	_log("roof blocked: %s / %s" % [words[0], words[1]])


## The floor under the hanging car at `p`: the top of whatever is there (ground, deck, roof),
## or the ground where that top is a wall (`is_wall`).
func _floor(p: Vector3, anchor: Vector3) -> float:
	if map == null:
		return 0.0
	var top: float = map.top_height(p.x, p.z, 1.2)
	return map.ground_height(p.x, p.z) if is_wall(top, anchor.y) else top


## A surface `top` high is a wall for a car hanging from a hook at `anchor_y`, not a floor: the
## car on it would stand level with the hook or above it.
static func is_wall(top: float, anchor_y: float) -> bool:
	return top + SIZE.y > anchor_y - 0.5


## The rope's top: under the helicopter's belly, drawn where the helicopter is drawn.
func _anchor() -> Vector3:
	var t: Transform3D = heli.get_global_transform_interpolated() if heli.is_inside_tree() else heli.global_transform
	return t.origin + Vector3(0, 0.2, 0)


func _carry_status() -> void:
	var c: Dictionary = chargers[target]
	var car_at: Vector3 = job["at"]
	var flat := Vector2(car_at.x, car_at.z).distance_to(Vector2(c["at"].x, c["at"].z))
	var resting := bool(job.get("resting", false))
	if flat <= DROP_R and resting:
		_drop_t += TICK
		if _drop_t >= DROP_HOLD:
			_set_down()
			return
	else:
		_drop_t = 0.0
	var dist := "%d m" % roundi(flat) if flat < 1000.0 else "%.1f km" % (flat / 1000.0)
	var hint := "Ładowarka przy: %s" % c["place"]
	var hint_en := "Charger by %s" % c["place"]
	if flat < 60.0:
		hint = "Opuść %s na stanowisko (▼)" % NAME
		hint_en = "Lower the %s onto the bay (▼)" % NAME
	status("%s %s · 0%%" % [NAME, MODEL], "%d:%02d" % [int(_carry_clock) / 60, int(_carry_clock) % 60], dist, [hint, hint_en],
			_drop_t / DROP_HOLD)
	# Bartek talks; a wild swing gets its own line.
	_swing_t -= TICK
	if swing_angle(hang, _anchor()) > SWING_WILD and _swing_t <= 0.0:
		_swing_t = SWING_GAP
		_say("swing", true)
		return
	_talk_t -= TICK
	if _talk_t <= 0.0:
		_talk_t = _rng.randf_range(TALK_GAP.x, TALK_GAP.y)
		_say("carry")


## On the bay: the car eases onto its middle, plugged in; the pay and the card.
func _set_down() -> void:
	var c: Dictionary = chargers[target]
	var to := Transform3D(Basis(Vector3.UP, _bay_yaw()), c["at"])
	_settle = {"from": _car.global_transform, "to": to, "t": 0.0,
			"secs": SETTLE + SETTLE_M * _car.global_position.distance_to(to.origin)}
	_rope.visible = false
	clear_target()
	heli.sling = 0.0
	hide_status()
	job["at"] = c["at"]
	job["yaw"] = c["yaw"]
	job["e"] = c["e"]
	job["lane"] = c["lane"]
	job["s"] = c["s"]
	job["driver"] = _hold_lane(job)
	_hazards.visible = false
	_set_body(_body, true)
	var p := pay(bool(job["stranger"]), _carry_clock)
	last_pay = {"zl": p[0], "respect": p[1], "bonus": p[2], "secs": _carry_clock}
	result = Result.GOLD if p[2] > 0 else Result.SILVER  # Bartek's chapter: gold for the quick-flight bonus
	pay_and_bank(p[0], p[1], "ev_tow")  # paid: the chapter's result now, one write (S1-1, A03)
	carried += 1
	_said_low = false
	var title := "NAŁADOWANE: 3 %"
	var bonus_pl := " (+%d zł za szybki lot)" % p[2] if p[2] > 0 else ""
	var bonus_en := " (+%d zł for a quick flight)" % p[2] if p[2] > 0 else ""
	stage = Stage.RESULT
	_result_t = 0.0
	if bool(job["stranger"]):
		show_card([title, "CHARGED: 3 %"], ["Kierowca obcego %s płaci %d zł%s. „Pan z nieba! Napiszę na grupie, że diesle nie mają takiego serwisu.”" % [NAME, p[0], bonus_pl],
				"The stranger pays %d zł%s. \"A man from the sky! I'm posting in the group that diesels get no service like this.\"" % [p[0], bonus_en]],
				PackedStringArray(["OK"]))
	elif bool(job.get("story", false)):
		# Chapter 2's end hands over to chapter 3 at once (F 2026-12-10: "then DESKA"): the line under
		# the result and GRAJ 3/6 / PÓŹNIEJ, as padel's own result does (activity.gd `handoff_*`).
		# The words: dialogue.json `ev_tow`, tag "story_done" ({who} {zl} {bonus} {respect}).
		var said: Array = dialogue.line("ev_tow", "story_done", true) if dialogue != null else []
		if said.size() < 2:
			said = ["{who}: +{zl}{bonus}, +{respect}", "{who}: +{zl}{bonus}, +{respect}"]
		var body := [_fill(str(said[0]), p, bonus_pl), _fill(str(said[1]), p, bonus_en)]
		var nid := handoff_id()
		job["next"] = nid
		var buttons := PackedStringArray(["OK"])
		if nid != "":
			var offer := handoff_offer(nid)
			job["next"] = offer["id"]
			var nl: Array = offer["line"]
			body = ["%s\n%s" % [body[0], nl[0]], "%s\n%s" % [body[1], nl[1]]]
			buttons = offer["buttons"]
		show_card([title, "CHARGED: 3 %"], body, buttons, HANDOFF_LIFE if nid != "" else 0.0)
	else:
		show_card([title, "CHARGED: 3 %"], ["%s płaci %d zł%s i +%d szacunku. „40 minut i jestem jak nowy. Kawa i rogal na mnie. A szwagrowi z Pasatini ani słowa!”" % [CALLER, p[0], bonus_pl, p[1]],
				"%s pays %d zł%s and +%d respect. \"40 minutes and I'm good as new. Coffee and a croissant on me. And not a word to my brother-in-law with the Pasatini!\"" % [CALLER, p[0], bonus_en, p[1]]],
				PackedStringArray(["OK"]))
	_log("set down at %s after %.0f s: +%d zł" % [c["id"], _carry_clock, p[0]])


## A story line's blanks: {who} Bartek, {zl} the pay, {bonus} the quick-flight words, {respect}.
func _fill(line: String, p: Array, bonus: String) -> String:
	return line.replace("{who}", CALLER).replace("{zl}", str(p[0])).replace("{bonus}", bonus).replace("{respect}", str(p[1]))


## The story result's handoff (chapter 2 to 3): GRAJ starts padel now, PÓŹNIEJ leaves Kuba owed.
## Any other result card (OK) changes nothing: the run ends on its own clock.
func _card_pressed(index: int) -> void:
	var nid := str(job.get("next", ""))
	if stage == Stage.RESULT and nid != "":
		job["next"] = ""
		hand_off(nid, index == 0)


## A handoff nobody answered is PÓŹNIEJ (a chapter never starts by itself), anything else its OK.
func _card_expired() -> void:
	_card_pressed(1 if str(job.get("next", "")) != "" else 0)


## The ✕ only while flying to the car or carrying it (not over the result card).
func _can_abort() -> bool:
	return stage == Stage.FLY or stage == Stage.CARRY


## ✕: the car is set down where it is (on the ground under it), no pay; Bartek sighs.
func drop(by_player: bool) -> void:
	if stage == Stage.CARRY:
		_say("drop", true)
	_log("given up")
	super.drop(by_player)


## Back to idle (the kit's `_end` has taken down the status line, the card and the ring): after
## a tow the car, the rope and the charger's totem go and the rescue calls come back; after a
## call or an offer nobody took, only the next call's time is drawn.
func _ended() -> void:
	_chapter_call = false
	var was_stranger := bool(job.get("stranger", false))
	stage = Stage.NONE
	if not _towing:
		job = {}
		call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)
		_log("next call in %.0f s" % call_in)
		return
	_towing = false
	_settle = {}
	_release_lane(job)
	heli.sling = 0.0
	_car.visible = false
	_hazards.visible = false
	_set_body(_body, false)
	_totem.visible = false
	_rope.visible = false
	job = {}
	target = -1
	if not was_stranger:
		call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)


# --- the stranded cars -------------------------------------------------------------------------

func _strand_tick(dt: float, at: Vector3, flying: bool) -> void:
	if traffic == null or graph == null:
		return
	if strand.is_empty():
		if not auto:
			return
		strand_in -= dt
		if strand_in <= 0.0 and not place_stranded(Vector2(at.x, at.z), _heading(at), false):
			strand_in = 5.0
		return
	strand["age"] = float(strand["age"]) + dt
	var m: Vector3 = strand["at"]
	var dist := Vector2(at.x, at.z).distance_to(Vector2(m.x, m.z))
	if (float(strand["age"]) > float(strand["life"]) or dist > STRAND_FAR) and not traffic.on_screen(m, 2.0):
		clear_stranded()
		strand_in = _rng.randf_range(GAP_STRAND.x, GAP_STRAND.y)
		return
	if dist < STRAND_TALK_R and not flying and dialogue != null:
		strand["talk"] = float(strand["talk"]) - dt
		if float(strand["talk"]) <= 0.0:
			strand["talk"] = _rng.randf_range(4.0, 6.5)
			if not strand.has("anchor"):
				var head := m
				strand["anchor"] = func() -> Vector3: return head
			dialogue.say_ambient(strand["anchor"], "", "ev_stranded", "", 3.6, BUBBLE, 2.2)


var _last_at := Vector3.INF
var _head := Vector2.ZERO


func _heading(at: Vector3) -> Vector2:
	if _last_at != Vector3.INF and Vector2(at.x - _last_at.x, at.z - _last_at.z).length() > 0.5:
		_head = Vector2(at.x - _last_at.x, at.z - _last_at.z).normalized()
	_last_at = at
	return _head


## A stranded TESŁO ahead of `from` (out of sight; `near`: about 30 m ahead for shots), in the kerb
## lane of a main road with the traffic going round. True if one was placed.
func place_stranded(from: Vector2, heading: Vector2, near: bool) -> bool:
	if not strand.is_empty():
		clear_stranded()
	for attempt in 6:
		var spot: Dictionary
		if near:
			spot = pick_car_spot(graph, from + (heading if heading != Vector2.ZERO else Vector2.UP) * 32.0, 0.0, 10.0, _rng)
		else:
			var cs := CrashScenes.pick_spot(graph, from, heading, _rng)
			if cs.is_empty():
				continue
			spot = {"e": cs["e"], "lane": cs["lane"], "s": float(cs["s0"]) + CrashScenes.SPAN * 0.5}
		if spot.is_empty():
			continue
		var p := pose(graph, spot)
		if not near and traffic.on_screen(p[0], 2.0):
			continue
		var s: float = spot["s"]
		if not traffic.lane_free(spot["e"], spot["lane"], s - 4.0, s + 4.0, 8.0):
			continue
		strand = {"at": p[0], "yaw": p[1], "e": spot["e"], "lane": spot["lane"], "s": s, "street": graph.e_name[spot["e"]],
				"stranger": true, "driver": null, "age": 0.0, "life": _rng.randf_range(STRAND_LIFE.x, STRAND_LIFE.y), "talk": 0.5}
		_show_car(_strand_car, _strand_hazards, _strand_body, strand)
		strand["driver"] = _hold_lane(strand)
		_announce(str(strand["street"]))
		_log("stranded car at %d,%d (%s, %.0f m away)" % [roundi(p[0].x), roundi(p[0].z), strand["street"], from.distance_to(Vector2(p[0].x, p[0].z))])
		return true
	return false


func clear_stranded() -> void:
	if strand.is_empty():
		return
	_release_lane(strand)
	_strand_car.visible = false
	_strand_hazards.visible = false
	_set_body(_strand_body, false)
	if dialogue != null and dialogue.bubbles != null and strand.has("anchor"):
		dialogue.bubbles.hush(strand["anchor"])
	strand = {}


## From the helicopter, with nothing else on: low over the stranded car it hooks on (a stranger's
## tow to the nearest charger).
func _stranger_hook(dt: float, at: Vector3, flying: bool) -> void:
	if strand.is_empty() or not flying or chargers.is_empty() or not (free_now.is_valid() and bool(free_now.call())):
		_hook_t = 0.0
		return
	var m: Vector3 = strand["at"]
	var flat := Vector2(at.x, at.z).distance_to(Vector2(m.x, m.z))
	if flat < 60.0 and not bool(strand.get("hinted", false)):
		strand["hinted"] = true
		hud.toast("Rozładowane %s! Zniż się nad nie, żeby je podczepić" % NAME, "A dead %s! Come down over it to hook it on" % NAME)
	if can_hook(flat, at.y - (m.y + SIZE.y), heli.speed()):
		_hook_t += dt
		if _hook_t >= HOOK_HOLD:
			# The stranded car becomes the job's car.
			job = strand.duplicate()
			strand = {}
			_strand_car.visible = false
			_strand_hazards.visible = false
			_set_body(_strand_body, false)
			_show_car(_car, _hazards, _body, job)
			target = pick_charger(chargers, Vector2(m.x, m.z), 0.0, true)
			start()  # the kit's run, with no call: `_begin` hooks the car on
			strand_in = _rng.randf_range(GAP_STRAND.x, GAP_STRAND.y)
	else:
		_hook_t = 0.0


# --- shared bits --------------------------------------------------------------------------------

func _show_car(node: MeshInstance3D, lights: MeshInstance3D, body: StaticBody3D, c: Dictionary) -> void:
	node.global_transform = Transform3D(Basis(Vector3.UP, float(c["yaw"])), c["at"])
	node.visible = true
	lights.visible = true
	_set_body(body, true)


## An invisible parked traffic car in the dead car's lane, so the traffic queues and goes round.
func _hold_lane(c: Dictionary):
	if traffic == null or int(c.get("e", -1)) < 0:
		return null
	var d = traffic.add_parked_car(int(c["e"]), float(c["s"]), c["at"], float(c["yaw"]) + PI, int(c["lane"]), 1, STEEL)
	if d != null:
		d.ghost = true
		d.visible = false
	return d


func _release_lane(c: Dictionary) -> void:
	if c.is_empty() or c.get("driver") == null or traffic == null:
		return
	traffic.drop_parked(c["driver"])
	c["driver"] = null


## Bartek's line (dialogue.json `ev_tow`, tag), over the helicopter (he's in it) or by his car.
func _say(kind: String, prefer := true) -> void:
	if dialogue == null:
		return
	# One anchor per place he talks from, so his next line replaces the last (bubbles.gd).
	if stage == Stage.FLY:
		var at: Vector3 = job["at"]
		if not job.has("anchor"):
			job["anchor"] = func() -> Vector3: return at
	var anchor: Callable = job["anchor"] if stage == Stage.FLY else _heli_anchor
	var who := "Kierowca" if bool(job.get("stranger", false)) else CALLER
	var t := kind
	if bool(job.get("stranger", false)) and kind in ["hook", "carry"]:
		t = "stranger"
	var l: Array = dialogue.say(anchor, who, "ev_tow", t, 4.6, BUBBLE, 3.0, prefer)
	if not l.is_empty():
		_log("%s: %s" % [who, l[0]])


## KEBAB FM reads a stranded car out (radio_host lines tagged "ev"; {street}).
func _announce(street: String) -> void:
	if radio == null or dialogue == null or radio.station < 0:
		return
	var l: Array = dialogue.line("radio_host", "ev", true)
	if l.is_empty() or dialogue.notes(l).get("only", "") != "ev":
		return
	var pl := street if street != "" else "Ulica bez nazwy"
	var en := street if street != "" else "A street with no name"
	dialogue.broadcast(radio, l, {"{street}": [pl, en]})


func _log(text: String) -> void:
	if log_on:
		print("ev: %s (%.1f s)" % [text, _clock])
