extends Node3D
## Moped and motorbike riders (F 2026-12-20: "where are the moped riders and bikers you can knock
## down? they should zoom about; model a moped and a couple of different bikes, give each its own
## character, and when you hit one the rider flies off and the car feels it, lightly").
##
## The bikes themselves are a traffic kind (traffic.gd Kind.BIKE: lanes, lights and gaps like any
## car, one MultiMesh for all of them); their four shapes, sizes, paints and characters are
## models.gd TRAFFIC[Kind.BIKE]. This script holds their meshes and the crash: when the player's car
## hits a bike, traffic.gd takes it out of the lanes and calls `throw`; the rider is launched over
## the car's line, tumbles, lands, slides, lies a moment, sits up, gets up shaking his fist (the
## `rider_up` signal: main.gd gives him his line, dialogue.json "bike_rider") and, once his bike lies
## still, runs a few metres back to it when the way is clear (`_run_step`). Two small MultiMeshes (bikes, riders) drawn only while a crash is on.
## No reward for it (the fun-drives tone rule): the bump is the joke.

const Models := preload("res://scripts/models.gd")
const MotoModels := preload("res://scripts/moto_models.gd")
const FigureDetail := preload("res://scripts/figure_detail.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Access := preload("res://scripts/access.gd")

## The shapes (models.gd TRAFFIC[Kind.BIKE] in this order).
const SKUTER := 0
const DOSTAWA := 1
const SCIGACZ := 2
const CHOPPER := 3

## Crashes at once (a new one takes the oldest's place).
const MOST := 4
## The fall (m/s²: a little over g, so the flight reads quick and arcade-like at 40 m).
const FALL := 14.0
## The rider's launch (Astra 6.3 reactions plan 20 Dec, section 4, Opus-reviewed): his pelvis starts
## LAUNCH_Y up; up speed at no closing speed, per m/s of it, its most; the shares of the car's and the
## bike's speed both carry (COMMON_MOST at most); SIDE_V m/s sideways away from the car, the bike
## BIKE_SIDE_V the other way, so the two part at once.
const LAUNCH_Y := 0.93
const UP_BASE := 4.2
const UP_PER := 0.18
const UP_MOST := 7.8
const CARRY_CAR := 0.42
const CARRY_BIKE := 0.35
const COMMON_MOST := 13.5
const SIDE_V := 2.2
const BIKE_SIDE_V := 0.9
## The planned turn: under TUMBLE_FROM m/s closing a backward quarter-turn into a seated skid; from it
## a forward three-quarter tumble that lands on his back (one bounce); past HARD_FROM a corkscrew of up
## to 45 degrees on top. The turn is done by TURN_DONE of the flight, the rest holds for the landing.
## LAND_Y: his pelvis over the road when he lands on his back (the flight's planned length).
const TUMBLE_FROM := 6.0
const HARD_FROM := 16.0
const TURN_DONE := 0.84
const LAND_Y := 0.18
## The first touch keeps this share of his speed along; the one bounce goes up at BOUNCE_UP m/s.
const KEEP_FIRST := 0.55
const BOUNCE_UP := 2.4
## Ground slide braking (m/s²) of the rider and of the bike on its side; under SIT_SPEED m/s he sits up.
const RIDER_SLIP := 15.0
const BIKE_SLIP := 5.0
const SIT_SPEED := 3.0
## A wall met on the way keeps this share of the speed, turned back.
const WALL_KEEP := 0.25
## Stopped: SIT_T s sitting (a hand to his helmet), then up (his line), standing until out of view or
## LIFE has passed.
const SIT_T := 0.3
const LIFE := 14.0
const SEEN_AFTER := 6.0
## Back on his feet he goes for his bike (Astra's plan 4.7, Road Rash's run back): RUN_AFTER s after
## standing, if the bike lies still and the way is clear (no wall, same deck, no water, no car crossing
## it: `way_clear`), he runs at RUN_V m/s, at most RUN_MOST m or RUN_T s, and stops RUN_STOP m short of
## it. The way is asked again every RUN_LOOK s; blocked, he just turns to his bike and waits (RUN_GIVE_UP
## s at most). Running he leans RUN_LEAN forward and bobs RUN_BOB m at RUN_STEPS steps a second.
const RUN_AFTER := 0.7
const RUN_V := 3.4
const RUN_MOST := 4.0
const RUN_T := 1.3
const RUN_STOP := 0.8
const RUN_LOOK := 0.2
const RUN_GIVE_UP := 3.0
const RUN_LEAN := 0.2
const RUN_BOB := 0.08
const RUN_STEPS := 2.6
## A run's states: not yet, running, over (stopped by the bike, out of way or time, or given up).
const RUN_NOT := 0
const RUN_GO := 1
const RUN_OVER := 2

## The rider poses (`rider_mesh` shapes, POSES): spread in the air, tucked, sitting, standing with a
## raised fist.
const POSE_STAR := 0
const POSE_TUCK := 1
const POSE_SIT := 2
const POSE_UP := 3
## Each shape's tag for its rider's lines (dialogue.json "bike_rider").
const TAGS := ["skuter", "dostawa", "scigacz", "chopper"]
## Clothes of each bike's rider in a crash (the riding mesh has them in the bike's own slots; the
## sport rider's suit is his bike's paint).
const SUIT := [Color("#c9b48f"), Color("#20b2a0"), Color.WHITE, Color("#2b2c2f")]
## The one table of the thrown rider's boxes (metres about his pelvis, facing -Z; Astra's plan 4.4):
## per pose [centre, size] of thigh L R, shin L R, boot L R, torso, face, helmet, upper arm L, forearm
## L, upper arm R, forearm R. rider_mesh draws it, low_reach reads it: the two never disagree.
const POSES := [
	[[Vector3(-0.21, -0.15, -0.10), Vector3(0.17, 0.40, 0.18)], [Vector3(0.22, -0.19, 0.09), Vector3(0.17, 0.43, 0.18)],
		[Vector3(-0.34, -0.45, -0.03), Vector3(0.14, 0.38, 0.15)], [Vector3(0.33, -0.54, 0.17), Vector3(0.14, 0.41, 0.15)],
		[Vector3(-0.36, -0.65, -0.06), Vector3(0.16, 0.13, 0.25)], [Vector3(0.37, -0.76, 0.13), Vector3(0.16, 0.13, 0.25)],
		[Vector3(0, 0.27, 0), Vector3(0.44, 0.56, 0.28)], [Vector3(0, 0.68, -0.02), Vector3(0.23, 0.24, 0.23)],
		[Vector3(0, 0.77, 0), Vector3(0.32, 0.18, 0.34)],
		[Vector3(-0.36, 0.46, 0), Vector3(0.31, 0.13, 0.15)], [Vector3(-0.64, 0.55, -0.03), Vector3(0.30, 0.12, 0.14)],
		[Vector3(0.36, 0.40, 0), Vector3(0.31, 0.13, 0.15)], [Vector3(0.64, 0.29, 0.09), Vector3(0.30, 0.12, 0.14)]],
	[[Vector3(-0.14, 0.02, -0.19), Vector3(0.16, 0.17, 0.42)], [Vector3(0.14, 0.02, -0.19), Vector3(0.16, 0.17, 0.42)],
		[Vector3(-0.14, -0.15, -0.36), Vector3(0.14, 0.35, 0.15)], [Vector3(0.14, -0.15, -0.36), Vector3(0.14, 0.35, 0.15)],
		[Vector3(-0.14, -0.33, -0.40), Vector3(0.16, 0.13, 0.24)], [Vector3(0.14, -0.33, -0.40), Vector3(0.16, 0.13, 0.24)],
		[Vector3(0, 0.24, -0.03), Vector3(0.46, 0.49, 0.31)], [Vector3(0, 0.57, -0.14), Vector3(0.23, 0.24, 0.23)],
		[Vector3(0, 0.66, -0.12), Vector3(0.32, 0.18, 0.34)],
		[Vector3(-0.25, 0.36, -0.13), Vector3(0.13, 0.15, 0.33)], [Vector3(-0.20, 0.53, -0.27), Vector3(0.13, 0.30, 0.14)],
		[Vector3(0.25, 0.36, -0.13), Vector3(0.13, 0.15, 0.33)], [Vector3(0.20, 0.53, -0.27), Vector3(0.13, 0.30, 0.14)]],
	[[Vector3(-0.13, -0.02, -0.21), Vector3(0.16, 0.16, 0.44)], [Vector3(0.13, -0.02, -0.21), Vector3(0.16, 0.16, 0.44)],
		[Vector3(-0.13, -0.05, -0.61), Vector3(0.14, 0.14, 0.38)], [Vector3(0.13, -0.05, -0.61), Vector3(0.14, 0.14, 0.38)],
		[Vector3(-0.13, 0, -0.81), Vector3(0.16, 0.23, 0.14)], [Vector3(0.13, 0, -0.81), Vector3(0.16, 0.23, 0.14)],
		[Vector3(0, 0.27, 0.04), Vector3(0.43, 0.54, 0.28)], [Vector3(0, 0.67, 0.03), Vector3(0.23, 0.24, 0.23)],
		[Vector3(0, 0.76, 0.05), Vector3(0.32, 0.18, 0.34)],
		[Vector3(-0.27, 0.32, 0.11), Vector3(0.13, 0.31, 0.14)], [Vector3(-0.31, 0.07, 0.16), Vector3(0.13, 0.28, 0.14)],
		[Vector3(0.27, 0.46, -0.07), Vector3(0.13, 0.31, 0.14)], [Vector3(0.20, 0.67, -0.09), Vector3(0.12, 0.27, 0.14)]],
	[[Vector3(-0.11, -0.21, 0), Vector3(0.16, 0.44, 0.18)], [Vector3(0.11, -0.21, 0), Vector3(0.16, 0.44, 0.18)],
		[Vector3(-0.11, -0.62, 0), Vector3(0.14, 0.42, 0.16)], [Vector3(0.11, -0.62, 0), Vector3(0.14, 0.42, 0.16)],
		[Vector3(-0.11, -0.85, -0.05), Vector3(0.16, 0.13, 0.25)], [Vector3(0.11, -0.85, -0.05), Vector3(0.16, 0.13, 0.25)],
		[Vector3(0, 0.28, 0), Vector3(0.44, 0.57, 0.28)], [Vector3(0, 0.69, -0.01), Vector3(0.23, 0.24, 0.23)],
		[Vector3(0, 0.78, 0.01), Vector3(0.32, 0.18, 0.34)],
		[Vector3(-0.28, 0.35, 0), Vector3(0.13, 0.32, 0.15)], [Vector3(-0.29, 0.09, -0.05), Vector3(0.12, 0.28, 0.14)],
		[Vector3(0.28, 0.48, -0.03), Vector3(0.13, 0.32, 0.15)], [Vector3(0.31, 0.76, -0.04), Vector3(0.13, 0.31, 0.15)]],
]
## Swept reach ahead of the centre for the wall rays: the rider's half span, a bike's half length.
const RIDER_REACH := 0.5
const BIKE_REACH := 1.2

## A thrown rider is back on his feet at `at` (`shape`: his bike, for his line).
signal rider_up(at: Vector3, shape: int)
## Crash `id`'s bike has come to rest at `at` facing `yaw` (traffic.gd blocks its lane with it), and
## crash `id` is over (the lane frees). Phase B of the reactions plan (Opus review: wrecks block).
signal bike_down(id: int, at: Vector3, yaw: float)
signal bike_cleared(id: int)

class Crash:
	var on := false
	## The rider's helmet and jacket (moto_models.gd rider_bits).
	var looks := 0
	var shape := 0
	var paint := Color.WHITE
	var t := 0.0
	var ground := 0.0
	## The road under the bike (its own: it slides elsewhere).
	var b_ground := 0.0
	## The rider: pelvis, speed, his turn as drawn and his pose, on the ground.
	var rp := Vector3.ZERO
	var rv := Vector3.ZERO
	var r_basis := Basis.IDENTITY
	var pose := POSE_TUCK
	## The planned flight: its length (s), time in the air, the turn and corkscrew it ends with, and
	## whether it touched, bounces, bounced.
	var flight := 1.0
	var air := 0.0
	var turn := 0.0
	var cork := 0.0
	var touched := false
	var bounce := false
	var bounced := false
	var r_down := false
	var r_still := -1.0
	var said := false
	var face := 0.0
	## The bike: ground point, speed, yaw and its spin, roll onto its side (target side ±1).
	var bp := Vector3.ZERO
	var bv := Vector3.ZERO
	var b_yaw := 0.0
	var b_spin := 0.0
	var b_roll := 0.0
	var b_side := 1.0
	var b_up := 0.0
	## Its bike has stopped (bike_down sent).
	var b_down := false
	## The run back to the bike: state (RUN_*), time and metres run, the next look at the way.
	var run := RUN_NOT
	var run_t := 0.0
	var run_m := 0.0
	var run_look := 0.0

var crashes: Array[Crash] = []
## Every crash thrown (for the checks and the bench).
var thrown := 0
var risen := 0
## Off for headless checks with no world (no wall rays).
var rays := true
## Whether a rider may run from `from` to `to` now (traffic.gd: no car or the player crossing that line
## soon). Unset: only walls, decks and water are asked.
var way_clear: Callable
## Runs to the bike started (the checks).
var ran := 0
var cam: Camera3D
## The map (map_builder.gd: `drive_height` for the road under each, `in_water`); null: flat.
var map: Node3D
## Microseconds spent stepping crashes (bench.gd "bike crashes").
var spent_usec := 0
var _bike_mm: MultiMesh
var _rider_mm: MultiMesh
var _bike_mi: MultiMeshInstance3D
var _rider_mi: MultiMeshInstance3D
var _bike_buf := PackedFloat32Array()
## Every crash on was at rest and written so last step (`step` skips the writes); a throw or an
## ending crash sets `_dirty` to write again.
var _rested := false
## Steps that wrote the instance buffers (the checks).
var writes := 0
var _dirty := false
var _rider_buf := PackedFloat32Array()


## Wires the game to the bikes (main.gd calls it once the world is built): their share of the
## town's spawns (dev_flags `bike_share`: --bikes=X, none in test runs), the busy-pool demo
## (--bike-throws), a thrown rider's answer (traffic.gd `bike_hit`: the car's light answer through
## car.gd `apply_soft_cost`, a clatter, a soft thump, a short buzz) and a rider back up saying his line
## (dialogue.json "bike_rider", chatter key "bike"). `main` is read when each happens.
static func wire(main: Node) -> void:
	var traffic: Node = main.get("traffic")
	if traffic == null:
		return
	var flags: Object = main.get("flags")
	traffic.bike_share = flags.bike_share(traffic.BIKE_SHARE)
	if flags.bike_throws:
		traffic.bikes.start_demo(func() -> Transform3D: return main.car.global_transform)
	if main.get("sfx") == null:
		return
	traffic.bike_hit.connect(func(at: Vector3, closing: float, keep: float, nudge: Vector3) -> void:
		main.car.apply_soft_cost(keep, nudge)
		main.sfx.play_at("scooter_clatter", at, clampf((closing - 8.0) * 0.4, -4.0, 3.0))
		main.sfx.play_at("thump_soft", at)
		Access.buzz(60, 0.5))
	traffic.bikes.rider_up.connect(func(at: Vector3, shape: int) -> void:
		var dlg: Node = main.get("dialogue")
		if dlg != null:
			dlg.say_reaction(at + Vector3(0, 2.0, 0), "", "bike_rider", TAGS[shape], 3.5, Color("#f2efe8"), 2.0, false, "bike"))


func _ready() -> void:
	for i in MOST:
		crashes.append(Crash.new())
	_bike_mm = _pool(bike_mesh(false))
	_rider_mm = _pool(rider_mesh())
	_bike_mi = _show(_bike_mm)
	_rider_mi = _show(_rider_mm)
	_bike_buf.resize(MOST * 16)
	_rider_buf.resize(MOST * 16)
	set_process(false)  # asleep until a throw


func _pool(mesh: Mesh) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = MOST
	mm.visible_instance_count = 0
	return mm


func _show(mm: MultiMesh) -> MultiMeshInstance3D:
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Models.material()
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mi.visible = false
	add_child(mi)
	return mi


## --bike-throws (dev_flags.gd): every DEMO_EVERY s a rider of the next kind is thrown DEMO_AHEAD m
## ahead of the transform `where` gives (the player's car), as by a 12 m/s hit, so a probe or bench
## measures the pool busy and the shots see every kind. A test flag only.
const DEMO_EVERY := 3.0
const DEMO_AHEAD := 6.0
var _demo_n := 0


func start_demo(where: Callable) -> void:
	var timer := Timer.new()
	timer.wait_time = DEMO_EVERY
	timer.autostart = true
	timer.timeout.connect(func() -> void:
		var x: Transform3D = where.call()
		var fwd := -x.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD
		var at := x.origin + fwd * DEMO_AHEAD
		var shape := _demo_n % TAGS.size()
		_demo_n += 1
		throw(shape, Color("#c8c2b4"), at, atan2(-fwd.x, -fwd.z), fwd * 8.0, fwd * 20.0, x.origin, 12.0))
	add_child(timer)


## Any crash on (the rider still flying, lying or standing by).
func busy() -> bool:
	for c in crashes:
		if c.on:
			return true
	return false


## The player's car (going `car_v`) hit bike `shape` in `paint` at ground point `at`, facing `yaw`,
## going `bike_v`; `closing` is the speed they met at (m/s). The rider is thrown away from the car's
## centre `car_at`. `looks`: his helmet and jacket (moto_models.gd rider_bits).
func throw(shape: int, paint: Color, at: Vector3, yaw: float, bike_v: Vector3, car_v: Vector3, car_at: Vector3, closing: float, looks := 0) -> void:
	var c := _free_crash()
	if c.on and c.b_down:
		bike_cleared.emit(crashes.find(c))  # the oldest crash taken over: its wreck leaves the lane
	c.b_down = false
	c.on = true
	c.shape = shape
	c.paint = paint
	c.looks = looks
	c.t = 0.0
	c.ground = at.y
	c.b_ground = at.y
	c.said = false
	c.r_down = false
	c.r_still = -1.0
	c.run = RUN_NOT
	c.run_t = 0.0
	c.run_m = 0.0
	c.run_look = 0.0
	var flat_bike := Vector3(bike_v.x, 0.0, bike_v.z)
	var common := Vector3(car_v.x, 0.0, car_v.z) * CARRY_CAR + flat_bike * CARRY_BIKE
	if common.length() > COMMON_MOST:
		common = common.normalized() * COMMON_MOST
	var fwd := common.normalized() if common.length() > 0.5 else Vector3(-sin(yaw), 0.0, -cos(yaw))
	# Sideways away from the car; a hit dead behind or ahead picks a side by the bike's kind.
	var side := Vector3(-fwd.z, 0.0, fwd.x)
	var lean := side.dot(Vector3(at.x - car_at.x, 0.0, at.z - car_at.z))
	if lean < 0.0 or (absf(lean) < 0.05 and shape % 2 == 1):
		side = -side
	var up := minf(UP_BASE + closing * UP_PER, UP_MOST)
	c.rp = at + Vector3(0.0, LAUNCH_Y, 0.0)
	var hv := common + side * SIDE_V
	c.rv = hv + Vector3(0.0, up, 0.0)
	c.face = atan2(-hv.x, -hv.z)
	c.flight = flight_time(up)
	c.air = 0.0
	c.turn = PI * 0.5 if closing < TUMBLE_FROM else -PI * 1.5
	c.cork = clampf((closing - HARD_FROM) / HARD_FROM, 0.0, 1.0) * PI * 0.25 * (1.0 if lean >= 0.0 else -1.0)
	c.bounce = closing >= TUMBLE_FROM
	c.touched = false
	c.bounced = false
	c.pose = POSE_TUCK
	c.r_basis = flight_basis(c.face, c.turn, c.cork, 0.0, c.flight)
	c.bp = at
	var away := -side
	c.bv = common + away * BIKE_SIDE_V + Vector3(0.0, minf(1.0 + closing * 0.05, 2.5), 0.0)
	c.b_yaw = yaw
	c.b_spin = (2.0 + closing * 0.15) * (1.0 if away.cross(Vector3(-sin(yaw), 0.0, -cos(yaw))).y > 0.0 else -1.0)
	c.b_roll = 0.0
	c.b_side = 1.0 if away.dot(Vector3(cos(yaw), 0.0, -sin(yaw))) > 0.0 else -1.0
	c.b_up = 0.0
	thrown += 1
	_dirty = true
	set_process(true)


func _free_crash() -> Crash:
	var oldest: Crash = crashes[0]
	for c in crashes:
		if not c.on:
			return c
		if c.t > oldest.t:
			oldest = c
	return oldest


func _process(dt: float) -> void:
	step(dt)


## One step of every crash (the checks call it with their own clock).
func step(dt: float) -> void:
	if dt <= 0.0:
		return
	var t0 := Time.get_ticks_usec()
	var n := 0
	var still := true
	for c in crashes:
		if not c.on:
			continue
		c.t += dt
		_rider_step(c, dt)
		_bike_step(c, dt)
		if c.t > LIFE or (c.t > SEEN_AFTER and c.r_still >= 0.0 and not _seen(c)):
			c.on = false
			_dirty = true
			if c.b_down:
				c.b_down = false
				bike_cleared.emit(crashes.find(c))
			continue
		if not c.b_down and c.t > 0.5 and c.b_up <= 0.0 and Vector2(c.bv.x, c.bv.z).length_squared() < 0.01:
			c.b_down = true
			bike_down.emit(crashes.find(c), c.bp, c.b_yaw)
		still = still and at_rest(c)
		n += 1
	# Release bench 22 Dec: a rider standing by his bike lying still (most of a crash's 14 s) changes
	# nothing drawn: once every crash is at rest and written so, no buffer is written or sent again.
	if still and _rested and not _dirty:
		spent_usec += Time.get_ticks_usec() - t0
		return
	_rested = still
	_dirty = false
	writes += 1
	var k := 0
	for c in crashes:
		if c.on:
			_put_bike(c, k)
			_put_rider(c, k)
			k += 1
	_bike_mm.visible_instance_count = n
	_rider_mm.visible_instance_count = n
	_bike_mi.visible = n > 0
	_rider_mi.visible = n > 0
	if n == 0:
		set_process(false)
	if n > 0:
		InstanceBuffers.send(_bike_mm.get_rid(), _bike_buf)
		InstanceBuffers.send(_rider_mm.get_rid(), _rider_buf)
		var box := AABB()
		var first := true
		for c in crashes:
			if c.on:
				box = AABB(c.bp, Vector3.ZERO) if first else box.expand(c.bp)
				box = box.expand(c.rp)
				first = false
		var grown := box.grow(3.0)
		_bike_mm.custom_aabb = grown
		_rider_mm.custom_aabb = grown
	spent_usec += Time.get_ticks_usec() - t0


## Crash `c` draws the same as last step: its rider up and standing, its bike flat and still.
static func at_rest(c: Crash) -> bool:
	return c.r_still >= SIT_T and c.pose == POSE_UP and c.run != RUN_GO and c.b_up <= 0.0 and c.bv.y <= 0.0 \
			and c.bv.x == 0.0 and c.bv.z == 0.0 and c.b_spin == 0.0 and absf(c.b_roll - 1.42 * c.b_side) < 1e-4


## The road under (x, z) near height `near` (the deck it was on, not one overhead).
func _ground(x: float, z: float, near: float) -> float:
	if map != null and is_instance_valid(map) and map.has_method("drive_height"):
		var y: float = map.drive_height(x, z, near)
		if is_finite(y):
			return y
	return near


## How far below his pelvis the rider in `pose`, turned by `bas`, reaches (his lowest box corner).
static func low_reach(bas: Basis, pose := POSE_STAR) -> float:
	var most := 0.0
	for b: Array in POSES[pose]:
		most = maxf(most, box_reach(bas, b[0], (b[1] as Vector3) * 0.5))
	return most


## Vertical clearance of a transformed box, shared by the cartoon crash poses.
static func box_reach(bas: Basis, centre: Vector3, half: Vector3) -> float:
	return absf(bas.x.y) * half.x + absf(bas.y.y) * half.y + absf(bas.z.y) * half.z - (bas * centre).y


## The planned flight's length (s) for up speed `up`: from LAUNCH_Y down to LAND_Y on level ground.
static func flight_time(up: float) -> float:
	return arc_time(up, FALL, LAUNCH_Y - LAND_Y)


## Ballistic time to a floor below the launch point. Scooters choose their own gravity.
static func arc_time(up: float, gravity: float, drop := 0.0) -> float:
	return (up + sqrt(up * up + 2.0 * gravity * drop)) / gravity


static func arc_lift(e: float, up: float, gravity: float) -> float:
	return maxf(0.0, e * (up - 0.5 * gravity * e))


## A slide covers the same fraction of its distance as a constant brake to rest.
static func slide_speed(speed: float, brake: float, e: float) -> float:
	return maxf(speed - brake * e, 0.0)


static func slide_share(e: float, span: float) -> float:
	var u := clampf(e / span, 0.0, 1.0)
	return u * (1.0 + slide_speed(1.0, 1.0, u))


## Ease the change of posture at both ends of getting up.
static func rise_share(e: float, span: float) -> float:
	return smoothstep(0.0, span, e)


static func run_bob(e: float) -> float:
	return RUN_BOB * absf(sin(e * PI * RUN_STEPS))


## The thrown rider's turn `air` s into a `flight` s flight: facing `face`, turned about his own across
## axis to `turn` by TURN_DONE of the flight (a tumble opens fast, holds its spread pose a moment, then
## tucks round onto his back; a quarter-turn just eases), with the corkscrew there and back.
static func flight_basis(face: float, turn: float, cork: float, air: float, flight: float) -> Basis:
	var u := clampf(air / (TURN_DONE * flight), 0.0, 1.0)
	return Basis(Vector3.UP, face) * Basis(Vector3.RIGHT, flight_pitch(turn, u)) * Basis(Vector3.BACK, cork * sin(PI * u))


## The two passengers turn through the same pitch, with their own corkscrews layered over it.
static func flight_pitch(turn: float, u: float) -> float:
	if turn >= 0.0:
		return turn * rise_share(u, 1.0)
	if u < 0.37:
		return turn * (0.28 * u / 0.37)
	if u < 0.65:
		return turn * (0.28 + 0.15 * (u - 0.37) / 0.28)
	return turn * (0.43 + 0.57 * smoothstep(0.65, 1.0, u))


## His pose `air` s into a `flight` s flight: tucked as he leaves the seat, spread at the top, tucked
## again for the landing (the beats scale with the flight; the plan's reference flight is 1.01 s).
static func flight_pose(air: float, flight: float) -> int:
	var k := flight / 1.01
	if air < 0.07 * k or air >= 0.55 * k:
		return POSE_TUCK
	return POSE_STAR


func _seen(c: Crash) -> bool:
	if cam == null or not is_instance_valid(cam):
		return false
	return cam.is_position_in_frustum(c.rp) or cam.is_position_in_frustum(c.bp)


## The rider: the planned flight, one bounce, the slide on his back, sitting up as it slows; stopped,
## a hand to his helmet, then up facing the car's way back (his line).
func _rider_step(c: Crash, dt: float) -> void:
	if c.r_still >= 0.0:
		c.r_still += dt
		if c.r_still >= SIT_T and c.pose != POSE_UP:
			c.pose = POSE_UP
			c.r_basis = Basis(Vector3.UP, c.face + PI)
			c.rp.y = c.ground + low_reach(c.r_basis, POSE_UP)
			if not c.said:
				c.said = true
				risen += 1
				rider_up.emit(Vector3(c.rp.x, c.ground, c.rp.z), c.shape)
		if c.pose == POSE_UP:
			_run_step(c, dt)
		return
	var from := c.rp
	if not c.r_down:
		c.rv.y -= FALL * dt
		c.air += dt
		c.r_basis = flight_basis(c.face, c.turn, c.cork, c.air, c.flight)
		if not c.bounced:
			c.pose = flight_pose(c.air, c.flight)
	c.rp += c.rv * dt
	_wall(from, c.rp, c, true)
	c.ground = _ground(c.rp.x, c.rp.z, c.ground)
	if map != null and is_instance_valid(map) and map.has_method("in_water") and map.in_water(c.rp.x, c.rp.z, c.ground + 0.1):
		c.t = LIFE + 1.0  # into the river: gone (no swimming rider)
		return
	# Contact by his lowest point as turned and posed (a shoulder, a boot), not his pelvis.
	var lie := low_reach(c.r_basis, c.pose)
	if not c.r_down and c.rp.y <= c.ground + lie:
		c.rp.y = c.ground + lie
		if not c.touched:
			c.touched = true
			c.rv.x *= KEEP_FIRST
			c.rv.z *= KEEP_FIRST
		if c.bounce and not c.bounced and c.air >= TURN_DONE * c.flight and c.rv.y < -3.0:
			c.bounced = true
			c.rv.y = BOUNCE_UP
		else:
			c.r_down = true
			c.rv.y = 0.0
	if c.r_down:
		var hv := Vector2(c.rv.x, c.rv.z)
		var sp := slide_speed(hv.length(), RIDER_SLIP, dt)
		hv = hv.normalized() * sp if sp > 0.0 else Vector2.ZERO
		c.rv = Vector3(hv.x, 0.0, hv.y)
		# On his back feet first along the slide, sitting up (facing on) once it slows.
		var target := Basis(Vector3.UP, c.face) * Basis(Vector3.RIGHT, PI * 0.5)
		c.pose = POSE_TUCK
		if sp < SIT_SPEED:
			target = Basis(Vector3.UP, c.face)
			c.pose = POSE_SIT
		c.r_basis = c.r_basis.slerp(target, minf(1.0, dt * 10.0)).orthonormalized()
		if sp <= 0.0:
			c.r_still = 0.0
			c.r_basis = target
		c.rp.y = c.ground + low_reach(c.r_basis, c.pose)


## Up and his bike lying still: run to it if the way is clear, else turn to it and wait.
func _run_step(c: Crash, dt: float) -> void:
	if c.run == RUN_OVER or c.r_still - SIT_T < RUN_AFTER or not c.b_down:
		return
	var to := Vector2(c.bp.x - c.rp.x, c.bp.z - c.rp.z)
	var left := to.length() - RUN_STOP
	var face := atan2(-to.x, -to.y)
	if left <= 0.0:
		_run_end(c, face)
		return
	c.run_look -= dt
	if c.run_look <= 0.0:
		c.run_look = RUN_LOOK
		var goal := Vector3(c.rp.x, c.ground, c.rp.z) + Vector3(to.x, 0.0, to.y).normalized() * minf(left, RUN_MOST - c.run_m)
		if not _way_ok(c, goal):
			if c.run == RUN_GO or c.r_still - SIT_T > RUN_AFTER + RUN_GIVE_UP:
				_run_end(c, face)
			else:
				c.r_basis = Basis(Vector3.UP, face)  # blocked: he turns to his bike and waits
				_dirty = true
			return
		if c.run == RUN_NOT:
			c.run = RUN_GO
			ran += 1
	if c.run != RUN_GO:
		return
	var step := minf(RUN_V * dt, minf(left, RUN_MOST - c.run_m))
	c.run_t += dt
	if step <= 0.0 or c.run_t > RUN_T:
		_run_end(c, face)
		return
	var dir := to / to.length()
	c.rp.x += dir.x * step
	c.rp.z += dir.y * step
	c.run_m += step
	c.ground = _ground(c.rp.x, c.rp.z, c.ground)
	c.r_basis = Basis(Vector3.UP, face) * Basis(Vector3.RIGHT, -RUN_LEAN)
	_dirty = true
	c.rp.y = c.ground + low_reach(c.r_basis, POSE_UP) + run_bob(c.run_t)


func _run_end(c: Crash, face: float) -> void:
	c.run = RUN_OVER
	c.r_basis = Basis(Vector3.UP, face)
	_dirty = true
	c.rp.y = c.ground + low_reach(c.r_basis, POSE_UP)


## The way from the rider to `goal`: no wall, the same deck, dry, and (traffic) no car crossing it.
func _way_ok(c: Crash, goal: Vector3) -> bool:
	var from := Vector3(c.rp.x, c.ground, c.rp.z)
	if absf(_ground(goal.x, goal.z, c.ground) - c.ground) > 0.4:
		return false
	if map != null and is_instance_valid(map) and map.has_method("in_water") and map.in_water(goal.x, goal.z, c.ground + 0.1):
		return false
	if rays and is_inside_tree():
		var lift := Vector3(0.0, 0.5, 0.0)
		var q := PhysicsRayQueryParameters3D.create(from + lift, goal + lift, 1)
		if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			return false
	return not way_clear.is_valid() or bool(way_clear.call(from, goal))


## The bike: a short hop, the spin, onto its side, the slide.
func _bike_step(c: Crash, dt: float) -> void:
	var from := c.bp
	if c.b_up > 0.0 or c.bv.y > 0.0:
		c.bv.y -= FALL * dt
		c.b_up = maxf(c.b_up + c.bv.y * dt, 0.0)
		if c.b_up <= 0.0:
			c.bv.y = 0.0
	var hv := Vector2(c.bv.x, c.bv.z)
	var sp := maxf(hv.length() - (BIKE_SLIP * dt if c.b_up <= 0.0 else 0.0), 0.0)
	hv = hv.normalized() * sp if sp > 0.0 else Vector2.ZERO
	c.bv.x = hv.x
	c.bv.z = hv.y
	c.bp += Vector3(c.bv.x, 0.0, c.bv.z) * dt
	_wall(from, c.bp, c, false)
	c.b_ground = _ground(c.bp.x, c.bp.z, c.b_ground)
	c.bp.y = c.b_ground
	c.b_yaw += c.b_spin * dt
	c.b_spin = move_toward(c.b_spin, 0.0, 3.0 * dt)
	c.b_roll = move_toward(c.b_roll, 1.42 * c.b_side, 4.5 * dt)


## A wall between `from` and `to` (layer 1: the city's solids): back to `from`, the speed turned.
func _wall(from: Vector3, to: Vector3, c: Crash, rider: bool) -> void:
	var step := Vector3(to.x - from.x, 0.0, to.z - from.z)
	if not rays or not is_inside_tree() or step.length_squared() < 1e-6:
		return  # (a wreck at rest asks nothing)
	# Swept with the leading edge (a half span ahead of the centre), at the bike's middle height.
	var lift := Vector3(0.0, 0.45 + c.b_up, 0.0) if not rider else Vector3.ZERO
	var hit := wall_hit(get_world_3d().direct_space_state, from + lift, to + lift, RIDER_REACH if rider else BIKE_REACH)
	if hit.is_empty():
		return
	var n: Vector3 = hit["normal"]
	n.y = 0.0
	if n.length() < 0.1:
		return
	n = n.normalized()
	if rider:
		c.rp = from
		var h := Vector3(c.rv.x, 0.0, c.rv.z)
		h = (h - 2.0 * h.dot(n) * n) * WALL_KEEP
		c.rv = Vector3(h.x, minf(c.rv.y, 0.0), h.z)
	else:
		c.bp = from
		var v := Vector3(c.bv.x, 0.0, c.bv.z)
		v = (v - 2.0 * v.dot(n) * n) * WALL_KEEP
		c.bv = Vector3(v.x, c.bv.y, v.z)


## Layer 1 holds the city's solids. Cast a body half-span past the planned end.
static func wall_hit(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, reach: float) -> Dictionary:
	var ahead := Vector3(to.x - from.x, 0.0, to.z - from.z).normalized() * reach
	var q := PhysicsRayQueryParameters3D.create(from, to + ahead, 1)
	return space.intersect_ray(q)


func _put_bike(c: Crash, i: int) -> void:
	var bas := Basis(Vector3.UP, c.b_yaw) * Basis(Vector3.BACK, c.b_roll)
	# On its side its middle lies a half-width up: lift by the roll so it rests on the ground.
	var at := Vector3(c.bp.x, c.b_ground + c.b_up + absf(sin(c.b_roll)) * 0.22, c.bp.z)
	put(_bike_buf, i, bas, at, c.paint, c.shape)


func _put_rider(c: Crash, i: int) -> void:
	var suit: Color = c.paint if c.shape == SCIGACZ else SUIT[c.shape]
	if c.looks & MotoModels.COAT_BIT and c.shape != DOSTAWA and FigureDetail.is_fine(_rider_mm):
		suit = MotoModels.COAT
	put(_rider_buf, i, c.r_basis, c.rp, suit, c.pose | c.looks)


## One instance into `buf` at `i`: the basis's columns in the rows, its paint, its shape.
static func put(buf: PackedFloat32Array, i: int, bas: Basis, at: Vector3, paint: Color, shape: int) -> void:
	var b := i * 16
	var x := bas.x
	var y := bas.y
	var z := bas.z
	buf[b] = x.x
	buf[b + 1] = y.x
	buf[b + 2] = z.x
	buf[b + 3] = at.x
	buf[b + 4] = x.y
	buf[b + 5] = y.y
	buf[b + 6] = z.y
	buf[b + 7] = at.y
	buf[b + 8] = x.z
	buf[b + 9] = y.z
	buf[b + 10] = z.z
	buf[b + 11] = at.z
	buf[b + 12] = paint.r
	buf[b + 13] = paint.g
	buf[b + 14] = paint.b
	buf[b + 15] = float(shape)


# --- the meshes ------------------------------------------------------------------------------

## The parts every bike shape is made of (one box each; a shape without the part leaves it out),
## and their colour and code (PAINT: the bike's paint, the instance colour).
const PARTS := {
	"fw_a": ["tyre"], "fw_b": ["tyre"], "rw_a": ["tyre"], "rw_b": ["tyre"],
	"front": ["paint"], "mid": ["paint"], "rear": ["paint"], "fender": ["paint"],
	"seat": ["seat"], "fork": ["metal"], "bars": ["metal"], "riser": ["metal"],
	"head": ["lamp"], "tail": ["tail"], "engine": ["engine"], "exhaust": ["chrome"],
	"screen": ["glass"], "box": ["teal"], "box_lid": ["teal_dark"], "sissy": ["chrome"],
	# Astra's 40 m silhouette pass (plan 5.2): the skuter's cream shield cheeks and mirrors, the
	# delivery box's cream band, the sport bike's fairing cheeks, the chopper's second pipe.
	"trim_l": ["cream"], "trim_r": ["cream"], "mirror_l": ["metal"], "mirror_r": ["metal"],
	"cheek_l": ["paint"], "cheek_r": ["paint"], "band": ["cream"], "pipe2": ["chrome"],
	# The rider (the riding mesh only).
	"thigh_l": ["legs"], "thigh_r": ["legs"], "shin_l": ["boots"], "shin_r": ["boots"],
	"torso_paint": ["paint"], "torso_coat": ["coat"], "torso_teal": ["teal"], "torso_leather": ["leather"],
	"arm_l": ["sleeve"], "arm_r": ["sleeve"], "face": ["skin"], "helmet": ["helmet"],
	"visor": ["glass"], "beard": ["beard"],
}
const RIDER_PARTS := ["thigh_l", "thigh_r", "shin_l", "shin_r", "torso_paint", "torso_coat", "torso_teal",
		"torso_leather", "arm_l", "arm_r", "face", "helmet", "visor", "beard"]
const COLOURS := {
	"tyre": [Models.TYRE, Models.FIXED], "paint": [Color.WHITE, Models.PAINT], "seat": [Color("#1d1e21"), Models.FIXED],
	"metal": [Color("#3a3b3f"), Models.FIXED], "lamp": [Models.HEADLIGHT, Models.HEAD_LAMP],
	"tail": [Models.TAIL, Models.TAIL_LAMP], "engine": [Color("#2f3034"), Models.FIXED],
	"chrome": [Color("#c9ccd1"), Models.FIXED], "glass": [Models.GLASS, Models.FIXED],
	"teal": [Color("#20b2a0"), Models.FIXED], "teal_dark": [Color("#137a6e"), Models.FIXED],
	"legs": [Color("#2b3442"), Models.FIXED], "boots": [Color("#1a1a1c"), Models.FIXED],
	"coat": [Color("#c9b48f"), Models.FIXED], "leather": [Color("#1f1f22"), Models.FIXED],
	"sleeve": [Color("#2b2c2f"), Models.FIXED], "skin": [Color("#e2b48c"), Models.FIXED],
	"helmet": [Color("#e9e9e6"), Models.FIXED], "beard": [Color("#8a7a66"), Models.FIXED],
	"cream": [Color("#efe6cf"), Models.FIXED],
}

## The four bikes, facing -z, the ground at y 0, [centre, size] per part. Two crossed boxes make a
## wheel read round from the side at the driving zoom.
static func _wheel(z: float, y: float, r: float, w: float) -> Array:
	return [[Vector3(0, y, z), Vector3(w, r * 2.0, r * 1.4)], [Vector3(0, y, z), Vector3(w, r * 1.4, r * 2.0)]]


static func shapes() -> Array:
	# The skuter: a 50 cc step-through (leg shield, floorboard, the round rear), a rider in a camel
	# coat and an open helmet, sitting up.
	var fw := _wheel(-0.62, 0.22, 0.22, 0.11)
	var rw := _wheel(0.62, 0.22, 0.22, 0.13)
	var skuter := {
		"fw_a": fw[0], "fw_b": fw[1], "rw_a": rw[0], "rw_b": rw[1],
		"front": [Vector3(0, 0.68, -0.44), Vector3(0.54, 0.66, 0.13)], "mid": [Vector3(0, 0.32, -0.06), Vector3(0.42, 0.1, 0.7)],
		"rear": [Vector3(0, 0.54, 0.43), Vector3(0.57, 0.43, 0.65)], "fender": [Vector3(0, 0.47, -0.62), Vector3(0.16, 0.07, 0.4)],
		"trim_l": [Vector3(-0.24, 0.65, -0.42), Vector3(0.09, 0.48, 0.22)], "trim_r": [Vector3(0.24, 0.65, -0.42), Vector3(0.09, 0.48, 0.22)],
		"mirror_l": [Vector3(-0.31, 1.2, -0.48), Vector3(0.12, 0.12, 0.12)], "mirror_r": [Vector3(0.31, 1.2, -0.48), Vector3(0.12, 0.12, 0.12)],
		"seat": [Vector3(0, 0.77, 0.32), Vector3(0.3, 0.09, 0.64)], "fork": [Vector3(0, 0.56, -0.58), Vector3(0.06, 0.62, 0.06)],
		"bars": [Vector3(0, 1.02, -0.5), Vector3(0.64, 0.05, 0.07)], "riser": [Vector3(0, 1.0, -0.53), Vector3(0.2, 0.12, 0.12)],
		"head": [Vector3(0, 1.01, -0.62), Vector3(0.22, 0.17, 0.07)], "tail": [Vector3(0, 0.62, 0.77), Vector3(0.18, 0.07, 0.03)],
		"engine": [Vector3(0.13, 0.28, 0.52), Vector3(0.12, 0.15, 0.36)], "exhaust": [Vector3(-0.17, 0.2, 0.55), Vector3(0.07, 0.07, 0.4)],
		"thigh_l": [Vector3(-0.12, 0.88, 0.08), Vector3(0.14, 0.14, 0.44)], "thigh_r": [Vector3(0.12, 0.88, 0.08), Vector3(0.14, 0.14, 0.44)],
		"shin_l": [Vector3(-0.12, 0.6, -0.16), Vector3(0.13, 0.5, 0.14)], "shin_r": [Vector3(0.12, 0.6, -0.16), Vector3(0.13, 0.5, 0.14)],
		"torso_coat": [Vector3(0, 1.18, 0.24), Vector3(0.42, 0.58, 0.28)],
		"arm_l": [Vector3(-0.25, 1.14, -0.12), Vector3(0.1, 0.12, 0.62)], "arm_r": [Vector3(0.25, 1.14, -0.12), Vector3(0.1, 0.12, 0.62)],
		"face": [Vector3(0, 1.6, 0.2), Vector3(0.22, 0.24, 0.22)], "helmet": [Vector3(0, 1.68, 0.22), Vector3(0.28, 0.16, 0.3)],
	}
	# The dostawa: the same moped as a delivery rider's, the big teal food box on the rack, its rider
	# in the box's teal, leaning in a hurry.
	var dostawa := skuter.duplicate()
	dostawa.erase("torso_coat")
	dostawa.erase("mirror_l")
	dostawa.erase("mirror_r")
	dostawa["torso_teal"] = [Vector3(0, 1.16, 0.11), Vector3(0.44, 0.56, 0.29)]
	dostawa["face"] = [Vector3(0, 1.55, 0.03), Vector3(0.22, 0.24, 0.22)]
	dostawa["helmet"] = [Vector3(0, 1.64, 0.01), Vector3(0.32, 0.19, 0.34)]
	dostawa["box"] = [Vector3(0, 1.08, 0.65), Vector3(0.64, 0.52, 0.55)]
	dostawa["band"] = [Vector3(0, 1.09, 0.65), Vector3(0.66, 0.11, 0.57)]
	dostawa["box_lid"] = [Vector3(0, 1.38, 0.65), Vector3(0.66, 0.08, 0.57)]
	dostawa["seat"] = [Vector3(0, 0.77, 0.24), Vector3(0.3, 0.09, 0.5)]
	# The ścigacz: a sport bike (nose fairing, fat tank, a high tail), the rider tucked in over the
	# tank in a suit of the bike's paint, a full-face helmet with a dark visor, a little screen.
	var sfw := _wheel(-0.7, 0.3, 0.3, 0.12)
	var srw := _wheel(0.7, 0.3, 0.3, 0.25)
	var scigacz := {
		"fw_a": sfw[0], "fw_b": sfw[1], "rw_a": srw[0], "rw_b": srw[1],
		"front": [Vector3(0, 0.79, -0.63), Vector3(0.56, 0.43, 0.43)], "mid": [Vector3(0, 0.75, -0.13), Vector3(0.51, 0.43, 0.64)],
		"rear": [Vector3(0, 1.02, 0.55), Vector3(0.3, 0.17, 0.58)],
		"cheek_l": [Vector3(-0.245, 0.64, -0.36), Vector3(0.12, 0.35, 0.51)], "cheek_r": [Vector3(0.245, 0.64, -0.36), Vector3(0.12, 0.35, 0.51)], "fender": [Vector3(0, 0.62, -0.72), Vector3(0.15, 0.05, 0.3)],
		"seat": [Vector3(0, 0.93, 0.22), Vector3(0.28, 0.07, 0.34)], "fork": [Vector3(0, 0.58, -0.7), Vector3(0.07, 0.5, 0.07)],
		"bars": [Vector3(0, 0.94, -0.46), Vector3(0.52, 0.05, 0.06)],
		"head": [Vector3(0, 0.82, -0.85), Vector3(0.28, 0.08, 0.03)], "tail": [Vector3(0, 1.0, 0.84), Vector3(0.16, 0.06, 0.03)],
		"engine": [Vector3(0, 0.42, 0.0), Vector3(0.32, 0.3, 0.5)], "exhaust": [Vector3(0.14, 0.62, 0.62), Vector3(0.1, 0.1, 0.36)],
		"screen": [Vector3(0, 1.08, -0.64), Vector3(0.3, 0.2, 0.04)],
		"thigh_l": [Vector3(-0.15, 0.98, 0.08), Vector3(0.14, 0.15, 0.42)], "thigh_r": [Vector3(0.15, 0.98, 0.08), Vector3(0.14, 0.15, 0.42)],
		"shin_l": [Vector3(-0.17, 0.72, 0.28), Vector3(0.12, 0.44, 0.13)], "shin_r": [Vector3(0.17, 0.72, 0.28), Vector3(0.12, 0.44, 0.13)],
		"torso_paint": [Vector3(0, 1.18, -0.06), Vector3(0.4, 0.3, 0.56)],
		"arm_l": [Vector3(-0.22, 1.03, -0.34), Vector3(0.1, 0.1, 0.36)], "arm_r": [Vector3(0.22, 1.03, -0.34), Vector3(0.1, 0.1, 0.36)],
		"helmet": [Vector3(0, 1.34, -0.34), Vector3(0.34, 0.32, 0.36)], "visor": [Vector3(0, 1.34, -0.52), Vector3(0.3, 0.13, 0.05)],
	}
	# The chopper: a long low cruiser (raked fork, a teardrop tank, ape-hanger bars, chrome V-twin and
	# pipes, a sissy bar), its rider laid back in black leather, feet forward, a half helmet and a
	# grey beard.
	var cfw := _wheel(-0.92, 0.3, 0.3, 0.1)
	var crw := _wheel(0.72, 0.3, 0.3, 0.22)
	var chopper := {
		"fw_a": cfw[0], "fw_b": cfw[1], "rw_a": crw[0], "rw_b": crw[1],
		"mid": [Vector3(0, 0.86, -0.32), Vector3(0.32, 0.22, 0.56)], "rear": [Vector3(0, 0.66, 0.72), Vector3(0.32, 0.08, 0.62)],
		"fender": [Vector3(0, 0.64, -0.95), Vector3(0.14, 0.05, 0.42)],
		"seat": [Vector3(0, 0.7, 0.16), Vector3(0.38, 0.1, 0.52)], "fork": [Vector3(0, 0.76, -0.82), Vector3(0.11, 1.0, 0.12)],
		"bars": [Vector3(0, 1.35, -0.58), Vector3(0.92, 0.1, 0.1)], "riser": [Vector3(0, 1.16, -0.62), Vector3(0.06, 0.36, 0.06)],
		"head": [Vector3(0, 0.98, -0.86), Vector3(0.22, 0.2, 0.06)], "tail": [Vector3(0, 0.74, 1.03), Vector3(0.12, 0.05, 0.03)],
		"engine": [Vector3(0, 0.53, -0.16), Vector3(0.43, 0.4, 0.45)], "exhaust": [Vector3(0.25, 0.32, 0.34), Vector3(0.12, 0.12, 1.05)],
		"pipe2": [Vector3(0.25, 0.47, 0.36), Vector3(0.12, 0.12, 1.05)],
		"sissy": [Vector3(0, 1.02, 0.48), Vector3(0.3, 0.5, 0.04)],
		"thigh_l": [Vector3(-0.14, 0.8, -0.1), Vector3(0.14, 0.14, 0.44)], "thigh_r": [Vector3(0.14, 0.8, -0.1), Vector3(0.14, 0.14, 0.44)],
		"shin_l": [Vector3(-0.17, 0.6, -0.38), Vector3(0.12, 0.42, 0.13)], "shin_r": [Vector3(0.17, 0.6, -0.38), Vector3(0.12, 0.42, 0.13)],
		"torso_leather": [Vector3(0, 1.09, 0.24), Vector3(0.46, 0.58, 0.3)],
		"arm_l": [Vector3(-0.3, 1.26, -0.2), Vector3(0.1, 0.1, 0.66)], "arm_r": [Vector3(0.3, 1.26, -0.2), Vector3(0.1, 0.1, 0.66)],
		"face": [Vector3(0, 1.52, 0.2), Vector3(0.22, 0.24, 0.22)], "helmet": [Vector3(0, 1.62, 0.21), Vector3(0.26, 0.09, 0.28)],
		"beard": [Vector3(0, 1.41, 0.045), Vector3(0.24, 0.21, 0.12)],
	}
	return [skuter, dostawa, scigacz, chopper]


## The bikes as traffic draws them (`rider` true: with their riders) or as a crash's bike alone
## (with its underside: it lies on its side). One models.gd family, the shapes in TRAFFIC's order.
static func bike_mesh(rider := true) -> ArrayMesh:
	var out: Array = []
	for sh: Dictionary in shapes():
		var s := Models.Shape.new()
		for name: String in PARTS:
			if not rider and RIDER_PARTS.has(name):
				continue  # the riderless family has no rider slots at all (Astra plan 5.1)
			var f: Array = COLOURS[PARTS[name][0]]
			var fin := Models.fin(f[0], f[1])
			if sh.has(name):
				s.box(sh[name][0], sh[name][1], fin, not rider)
			else:
				s.box(Vector3(0, 0.5, 0), Vector3.ZERO, fin, not rider)
		out.append(s)
	return Models.figure(Models.family(out), "moto" if rider else "bare_moto")


## A thrown rider (his clothes the instance colour), the four POSES about his pelvis, facing -z:
## spread in the air, tucked (also lying on his back, turned), sitting with a hand to his helmet,
## standing with a raised fist. 13 boxes, 156 triangles.
static func rider_mesh() -> ArrayMesh:
	var clothes := [Color.WHITE, Models.PAINT]
	var parts := [COLOURS["legs"], COLOURS["legs"], COLOURS["legs"], COLOURS["legs"], COLOURS["boots"], COLOURS["boots"],
			clothes, COLOURS["skin"], COLOURS["helmet"], COLOURS["sleeve"], COLOURS["sleeve"], COLOURS["sleeve"], COLOURS["sleeve"]]
	var out: Array = []
	for pose: Array in POSES:
		var s := Models.Shape.new()
		for k in parts.size():
			s.box(pose[k][0], pose[k][1], Models.fin(parts[k][0], parts[k][1]), true)
		out.append(s)
	return Models.figure(Models.family(out), "thrown")
