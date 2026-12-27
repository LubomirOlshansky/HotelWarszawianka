extends Node3D
## Twelve occupied portable toilets on the trailer of a big rig (F 2026-12-26; docs/plans/2026-12-26-toilet-truck.md): how they
## look, fly, run and leap back. How they lean and when one goes over is toilet_load.gd's; the rules of the run are toilet_run.gd's.
##
## One that goes over (`fell`) turns once in the air, lands on its feet, slides, stretches two legs in red trainers and runs
## after the truck, along the way the trailer itself drove, so that no house, wall or other level is ever between them, and
## over the roof of a car that stands in it. At the trailer's tail it leaps back into its place (`boarded`). Left GIVE_UP behind it stops, tired (`tired`), until the truck is near.
##
## The parody make is TUP TUP: the sound of small feet. Six draws: bodies and doors, blue
## and gold, the legs, the trailer (toilet_rig.gd), which boar_trailer.gd drags by its hitch.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Rig := preload("res://scripts/toilet_rig.gd")
const Trailer := preload("res://scripts/boar_trailer.gd")
const Balance := preload("res://scripts/toilet_load.gd")
const Cast := preload("res://scripts/cast_models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")

enum State { ABOARD, FLY, LAND, RUN, TIRED, LEAP, OUT }

signal fell(i: int)
signal boarded(count: int)
signal tired(i: int)
signal door_open(i: int)

## The tractor of the firm: car.gd lends it as this model.
const MODEL := "toilet_truck"

## A toilet's width, depth and height (m); its door is on -Z.
const W := 0.95
const D := 1.08
const H := 2.25
const LEG := 1.0
## Thrown out: a share of the truck's speed, outwards and up (m/s), under a softer gravity (m/s²), one turn in FLIP_S.
const KEEP := 0.8
const OUT := 3.4
const UP := 3.6
## No two fly the same: each takes a share of this much more or less of the three (`_unlike`).
const KEEP_BY := 0.12
const OUT_BY := 2.0
const UP_BY := 1.3
const FALLING := 12.0
const FLIP_S := 0.95
const SLIDE := 11.0
## After the landing: when the legs begin to show, and when it runs (s).
const LEGS_S := 0.3
const STAND_S := 0.6
## 76 km/h in trainers while the truck is on the gas: flat out it leaves them behind. Off the gas they see its brake lights
## and give all they have. Above the pace they set off at they gain GAIN m/s each second.
const RUN := 21.0
const SPURT := 32.0
const SETS_OFF := 9.0
const GAIN := 16.0
## Several run side by side, three abreast (m apart), and set off one after the other (s).
const LANE := 0.95
const EACH_S := 0.15
const LEAP_M := 6.0
const LEAP_S := 0.6
const LEVEL := 2.5
## The trailer never folds against the tractor by more than this (radians).
const FOLD := 1.25
## A step of the trailer longer than this (m): it was put somewhere, and nobody feels it.
const JUMP := 5.0
## How fast the trailer's own pace is followed (1/s): its place comes frame by frame.
const PACE := 12.0
## One that runs hops this high over a car in its way (m), up and down at so many metres a second.
const OVER_CAR := 1.75
const HOP := 7.0
## This near the truck it runs straight to it (m); else along the truck's own way, a point every TRAIL_M.
const STRAIGHT := 12.0
const TRAIL_M := 1.5
const TRAIL_MOST := 900
const GIVE_UP := 95.0
const WAKE := 32.0
## The unloading: one after the other, then the doors, the gold one's last (s).
const HOP_EACH := 0.32
const HOP_S := 0.6
const DOORS_AT := 3.2
const STAR_AFTER := 2.4
const OUT_S := 7.6
## The star doesn't get off with the others: over to the stage, higher and longer (s).
const STAR_HOP_S := 1.1
## With nobody aboard there is nothing to see: the end comes after this (s).
const EMPTY_S := 1.5
## So long after it opened (s) a door shuts again, behind somebody from the queue.
const SHUTS_S := 3.2
const ROW := 1.42
const PEOPLE: Array[String] = ["beer_laugher", "dancer", "texter", "beer_teller", "passenger", "beer_skirt"]

class One:
	var state := State.ABOARD
	var t := 0.0
	var seat := Vector3.ZERO
	var face := 0.0
	var at := Vector3.ZERO
	var vel := Vector3.ZERO
	var yaw := 0.0
	var spin := Vector3.RIGHT
	var from := Transform3D.IDENTITY
	var goal := Transform3D.IDENTITY
	var way := 0
	var xf := Transform3D.IDENTITY
	var legs := false
	var swing := 0.0
	var door := 0.0
	var door_v := 0.0
	var opened := false
	var who: MeshInstance3D
	## Somebody got in on the way.
	var guest := false
	var hop := 0.0
	## The leap began here, in the trailer's own frame: the trailer drives on under it.
	var off := Transform3D.IDENTITY


var toilets: Array[One] = []
var balance := Balance.new()
## The truck is off the gas: whoever runs after it gives all he has.
var easy := false
var trailer: Trailer
## (x, z, near) -> y, (from, to) -> bool: nothing solid between, and (place) -> bool: a car stands there.
var ground: Callable
var clear: Callable
var car_at := Callable()
## The trailer's frame: its hitch at the origin, its bed behind it.
var frame := Transform3D.IDENTITY

var _middle := Vector3.INF
var _put := true

var _trail := PackedVector3Array()
var _vel := Vector3.ZERO
var _clock := 0.0
var _unloading := -1.0
var _body: MultiMesh
var _doors: MultiMesh
var _gold: MultiMesh
var _gold_door: MultiMesh
var _legs: MultiMesh


static func truck_meshes() -> Array[ArrayMesh]:
	return Rig.tractor()


func setup(height: Callable, free: Callable) -> void:
	ground = height
	clear = free
	for i in Balance.COUNT:
		var o := One.new()
		var left := i % 2 == 0
		o.face = PI * 0.5 if left else -PI * 0.5
		o.seat = Vector3((-0.5 if left else 0.5) * (D + 0.1), Rig.BED, -0.55 + (i / 2) * (W + 0.62))
		toilets.append(o)
	var blue := _cabin(false)
	var gold := _cabin(true)
	_body = _multi(blue[0], Balance.COUNT - 1)
	_doors = _multi(blue[1], Balance.COUNT - 1)
	_gold = _multi(gold[0], 1)
	_gold_door = _multi(gold[1], 1)
	_legs = _multi(_leg(), Balance.COUNT * 2)
	trailer = Trailer.new(Rig.trailer())
	trailer.nose = 0.0
	trailer.axle = Rig.AXLE
	trailer.hitch = Rig.HITCH
	trailer.fold = FOLD
	trailer.box = Vector3(2.5, 0.9, Rig.REAR - Rig.FRONT)
	trailer.box_at = (Rig.REAR + Rig.FRONT) * 0.5
	add_child(trailer)
	reset()


func _multi(mesh: Mesh, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Models.material()
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mm


## All in their places, nobody on the road.
func reset() -> void:
	balance.reset()
	_trail.clear()
	_vel = Vector3.ZERO
	_middle = Vector3.INF
	_put = true
	_unloading = -1.0
	for o in toilets:
		o.state = State.ABOARD
		o.guest = false
		o.hop = 0.0
		o.t = 0.0
		o.legs = false
		o.door = 0.0
		o.door_v = 0.0
		o.opened = false
		if o.who != null:
			o.who.queue_free()
			o.who = null


## The truck was put somewhere (the tow, the start): nobody falls from that.
func settle() -> void:
	balance.settle()
	_vel = Vector3.ZERO
	_middle = Vector3.INF
	_put = true


## In the back, or in the air on the way there.
func aboard() -> int:
	return toilets.filter(func(o: One) -> bool: return o.state in [State.ABOARD, State.LEAP, State.OUT]).size()


## Still on the way back by itself.
func coming() -> int:
	return toilets.filter(func(o: One) -> bool: return o.state in [State.FLY, State.LAND, State.RUN, State.LEAP]).size()


## Where those stand who are not in the back.
func outside() -> PackedVector3Array:
	var out := PackedVector3Array()
	for o in toilets:
		if o.state in [State.FLY, State.LAND, State.RUN, State.TIRED]:
			out.append(o.at)
	return out


## The one on its way back that is nearest to `at`, or INF: the view opens the trees over it.
func nearest_coming(at: Vector3) -> Vector3:
	var best := Vector3.INF
	for o in toilets:
		if o.state in [State.FLY, State.LAND, State.RUN] and o.at.distance_to(at) < best.distance_to(at):
			best = o.at
	return best


func unloaded() -> bool:
	return _unloading > OUT_S


## One frame, after the tractor's own move.
func tick(dt: float, tractor: Node3D, pace: Vector3) -> void:
	_clock += dt
	if _put:
		_put = false
		trailer.stand(tractor)
	trailer.tick(dt, tractor, pace, ground)
	frame = trailer.transform
	var middle := frame * Vector3(0.0, 0.0, Rig.AXLE * 0.5)
	var vel := _vel
	if dt > 0.0 and _middle.is_finite() and _middle.distance_to(middle) < JUMP:
		vel = _vel.lerp((middle - _middle) / dt, 1.0 - exp(-PACE * dt))
	_middle = middle
	if dt > 0.0 and _unloading < 0.0:
		var push := frame.basis.inverse() * ((vel - _vel) / dt)
		for i in balance.step(dt, push, vel.length()):
			_throw(i, vel)
	_vel = vel
	_mark_way(tail())
	if _unloading >= 0.0:
		_unloading += dt
	for i in toilets.size():
		_step(i, dt)
	_draw()


## The end of the trailer, on the ground: where the runners aim.
func tail() -> Vector3:
	return frame * Vector3(0.0, 0.0, Rig.REAR)


## Somebody gets in with one of those in the last row.
func take_in() -> void:
	for i in range(toilets.size() - 1, -1, -1):
		var o := toilets[i]
		if o.state == State.ABOARD and not o.guest and i != Balance.GOLD:
			o.guest = true
			o.door_v = 16.0
			return


## The way the trailer drove, for those who run after it.
func _mark_way(at: Vector3) -> void:
	if not _trail.is_empty() and _trail[-1].distance_to(at) < TRAIL_M:
		return
	_trail.append(at)
	if _trail.size() > TRAIL_MOST:
		var cut := TRAIL_MOST / 3
		_trail = _trail.slice(cut)
		for o in toilets:
			o.way = maxi(o.way - cut, 0)


func _throw(i: int, vel: Vector3) -> void:
	var o := toilets[i]
	var lean := balance.lean[i]
	var side := (frame.basis * Vector3(lean.x, 0.0, lean.y)).normalized()
	o.state = State.FLY
	o.t = 0.0
	o.from = frame * _place(o, lean)
	o.at = o.from.origin
	o.vel = vel * (KEEP + KEEP_BY * _unlike(i, 0)) + side * (OUT + OUT_BY * _unlike(i, 1)) + Vector3.UP * (UP + UP_BY * _unlike(i, 2))
	o.yaw = o.from.basis.get_euler().y
	o.spin = Vector3.UP.cross(side).normalized()
	o.way = maxi(_trail.size() - 1, 0)
	fell.emit(i)


## -1 to 1, another one for each toilet, the same in every run.
static func _unlike(i: int, k: int) -> float:
	return sin(i * 2.4 + k * 1.9)


## Somebody inside `i` bangs on the door.
func knock(i: int) -> void:
	toilets[i].door_v = 9.0


func _step(i: int, dt: float) -> void:
	var o := toilets[i]
	o.t += dt
	o.legs = false
	match o.state:
		State.ABOARD:
			var lean := balance.lean[i]
			var up := balance.high[i]
			_swing_door(o, dt, lean.length() * 2.2 + minf(up, 0.6) * 2.4)
			# In the air everybody inside looks for the floor.
			o.legs = up > 0.12
			o.swing = sin(_clock * 24.0 + i) * 0.8
			o.xf = frame * _place(o, lean, up)
			o.at = o.xf.origin
		State.FLY:
			_fly(o, dt)
		State.LAND:
			_slide(o, dt)
			if o.t > STAND_S + EACH_S * (Balance.COUNT - 1 - i):
				_set_off(o)
		State.RUN:
			_run(i, o, dt)
		State.TIRED:
			o.legs = true
			o.swing = 0.0
			o.xf = Transform3D(Basis(Vector3.UP, o.yaw) * Basis(Vector3.RIGHT, sin(_clock * 5.0) * 0.05), o.at + Vector3.UP * LEG)
			_swing_door(o, dt, 0.5 + 0.3 * sin(_clock * 5.0))
			if _near(o.at, tail(), WAKE):
				_set_off(o)
		State.LEAP:
			var q := clampf(o.t / LEAP_S, 0.0, 1.0)
			var to := frame * _place(o, Vector2.ZERO)
			o.legs = true
			o.xf = _leap(frame * o.off, to, q, 1.8)
			o.at = o.xf.origin
			_swing_door(o, dt, 0.0)
			if q >= 1.0:
				o.state = State.ABOARD
				o.t = 0.0
				o.legs = false
				balance.land(i)
				boarded.emit(balance.count())
		State.OUT:
			_get_off(i, o, dt)


func _fly(o: One, dt: float) -> void:
	o.vel.y -= FALLING * dt
	_move(o, dt)
	var g: float = ground.call(o.at.x, o.at.z, o.at.y)
	if o.at.y <= g and o.vel.y < 0.0:
		o.at.y = g
		if o.vel.y < -3.5:
			o.vel = Vector3(o.vel.x * 0.6, 2.2, o.vel.z * 0.6)
		else:
			o.state = State.LAND
			o.t = 0.0
			o.vel.y = 0.0
	var roll := Basis(o.spin, minf(o.t / FLIP_S, 1.0) * TAU)
	var mid := Vector3.UP * H * 0.5
	o.xf = Transform3D(roll * o.from.basis, o.at + mid - roll * mid)
	_swing_door(o, dt, 1.4)


## Upright and turning as it slides; the legs come out once it stands.
func _slide(o: One, dt: float) -> void:
	o.yaw += o.vel.length() * 0.55 * dt
	o.vel = o.vel.move_toward(Vector3.ZERO, SLIDE * dt)
	_move(o, dt)
	o.at.y = ground.call(o.at.x, o.at.z, o.at.y)
	o.legs = o.t > LEGS_S
	o.swing = 0.0
	var up := smoothstep(LEGS_S, 1.0, o.t) * LEG
	o.xf = Transform3D(Basis(Vector3.UP, o.yaw) * Basis(Vector3.BACK, sin(o.t * 18.0) * 0.1 * maxf(0.0, 1.0 - o.t)), o.at + Vector3.UP * up)
	_swing_door(o, dt, 0.0)


## Along the ground; a wall, a parapet or a house stops it.
func _move(o: One, dt: float) -> void:
	var by := Vector3(o.vel.x, 0.0, o.vel.z) * dt
	var reach := by + by.normalized() * W * 0.6
	var mid := o.at + Vector3.UP
	if by != Vector3.ZERO and not bool(clear.call(mid, mid + reach)):
		o.vel.x = 0.0
		o.vel.z = 0.0
		by = Vector3.ZERO
	o.at += by + Vector3.UP * o.vel.y * dt


## It begins from the point of the truck's way nearest to it.
func _set_off(o: One) -> void:
	o.state = State.RUN
	o.t = 0.0
	var best := INF
	for k in range(o.way, _trail.size()):
		var d := _trail[k].distance_squared_to(o.at)
		if d < best:
			best = d
			o.way = k


func _run(i: int, o: One, dt: float) -> void:
	var end := tail()
	var gap := end.distance_to(o.at)
	var goal := end
	var lane := (i % 3 - 1) * LANE
	if not _near(o.at, end, STRAIGHT) or not bool(clear.call(o.at + Vector3.UP, end + Vector3.UP * 1.3)):
		while o.way < _trail.size() and _flat(_beside(o.way, lane) - o.at).length() < 1.2:
			o.way += 1
		if o.way < _trail.size():
			goal = _beside(o.way, lane)
	var to := _flat(goal - o.at)
	var speed := minf(SPURT if easy else RUN, SETS_OFF + o.t * GAIN)
	o.at += to.limit_length(speed * dt)
	o.at.y = ground.call(o.at.x, o.at.z, lerpf(o.at.y, goal.y, clampf(speed * dt / maxf(to.length(), 0.1), 0.0, 1.0)))
	if to.length() > 0.2:
		o.yaw = lerp_angle(o.yaw, atan2(-to.x, -to.z), 1.0 - exp(-9.0 * dt))
	var high := OVER_CAR if car_at.is_valid() and bool(car_at.call(o.at + to.limit_length(1.5))) else 0.0
	o.hop = move_toward(o.hop, high, HOP * dt)
	var beat := o.t * 26.0
	o.legs = true
	o.swing = sin(beat) * 0.95
	o.xf = Transform3D(Basis(Vector3.UP, o.yaw) * Basis(Vector3.BACK, sin(beat) * 0.24) * Basis(Vector3.RIGHT, -0.12),
			o.at + Vector3.UP * (LEG + o.hop + absf(sin(beat)) * 0.3))
	_swing_door(o, dt, 0.35 + 0.35 * sin(beat))
	if _near(o.at, end, LEAP_M):
		o.state = State.LEAP
		o.t = 0.0
		o.off = frame.affine_inverse() * o.xf
	elif gap > GIVE_UP:
		o.state = State.TIRED
		o.t = 0.0
		tired.emit(i)


## Point `k` of the truck's way, `lane` metres to the right of it.
func _beside(k: int, lane: float) -> Vector3:
	var d := _flat(_trail[mini(k + 1, _trail.size() - 1)] - _trail[maxi(k - 1, 0)]).normalized()
	return _trail[k] + Vector3(-d.z, 0.0, d.x) * lane


static func _near(a: Vector3, b: Vector3, m: float) -> bool:
	return absf(a.y - b.y) < LEVEL and _flat(a - b).length() < m


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func _leap(from: Transform3D, to: Transform3D, q: float, high: float) -> Transform3D:
	return Transform3D(from.basis.orthonormalized().slerp(to.basis.orthonormalized(), smoothstep(0.0, 1.0, q)),
			from.origin.lerp(to.origin, q) + Vector3.UP * sin(q * PI) * high)


## In its place, leaning about the edge of its floor that it goes over.
func _place(o: One, lean: Vector2, up := 0.0) -> Transform3D:
	var a := lean.length()
	var upright := Basis(Vector3.UP, o.face)
	if a < 0.0005:
		return Transform3D(upright, o.seat + Vector3.UP * up)
	var seat := o.seat + Vector3.UP * up
	var tip := Basis(Vector3(lean.y, 0.0, -lean.x).normalized(), a)
	var edge := Vector3(signf(lean.x) * D * 0.5, 0.0, signf(lean.y) * W * 0.5) * clampf(a * 12.0, 0.0, 1.0)
	return Transform3D(tip * upright, seat + edge - tip * edge)


func _swing_door(o: One, dt: float, want: float) -> void:
	# The spring is stiff: no step of it longer than 1/60 s.
	var left := dt
	while left > 0.0:
		var s := minf(left, 1.0 / 60.0)
		left -= s
		o.door_v += ((want - o.door) * 160.0 - o.door_v * 11.0) * s
		o.door = clampf(o.door + o.door_v * s, 0.0, 2.1)


# --- the end of the way ---------------------------------------------------------------------------------------------

## They hop off into a row round `middle`, one beside the other, with their doors to `face` (x, z), and the gold one onto the
## stage (`star`); then the doors open, the star's last.
func unload(middle: Vector3, face: Vector2, star: Transform3D) -> void:
	_unloading = 0.0 if aboard() > 0 else OUT_S - EMPTY_S
	var row: Array[One] = []
	for o in toilets:
		if o.state == State.ABOARD and o != toilets[Balance.GOLD]:
			row.append(o)
	var along := Vector3(-face.y, 0.0, face.x).normalized()
	for k in row.size():
		var o := row[k]
		var p := middle + along * (k - (row.size() - 1) * 0.5) * ROW
		p.y = ground.call(p.x, p.z, middle.y)
		o.state = State.OUT
		o.t = -HOP_EACH * (k + 1)
		o.goal = Transform3D(Basis(Vector3.UP, atan2(-face.x, -face.y)), p)
	var vip := toilets[Balance.GOLD]
	if vip.state == State.ABOARD:
		vip.state = State.OUT
		vip.t = -HOP_EACH * (row.size() + 1)
		vip.goal = star


func _get_off(i: int, o: One, dt: float) -> void:
	if o.t <= dt:  # still on the bed, which may roll on a little
		o.from = frame * _place(o, Vector2.ZERO)
	var star := i == Balance.GOLD
	var q := clampf(o.t / (STAR_HOP_S if star else HOP_S), 0.0, 1.0)
	o.legs = q > 0.0 and q < 1.0
	o.swing = sin(o.t * 24.0) * 0.8
	o.xf = _leap(o.from, o.goal, q, 5.0 if star else 2.0)
	o.at = o.xf.origin
	var after := _unloading - DOORS_AT - (STAR_AFTER if i == Balance.GOLD else 0.12 * i)
	if after < 0.0:
		_swing_door(o, dt, 0.0)
		return
	_swing_door(o, dt, 1.9 if after < SHUTS_S or i == Balance.GOLD else 0.0)
	if not o.opened:
		o.opened = true
		o.who = MeshInstance3D.new()
		o.who.mesh = Cast.mesh(PEOPLE[i % 6])
		o.who.material_override = Cast.material(Cast.beat_of(PEOPLE[i % 6]))
		o.who.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(o.who)
		if o.guest:
			# The jogger who got in on the way comes out too, still running.
			var mate := MeshInstance3D.new()
			mate.mesh = RiderModels.runner_mesh()
			mate.material_override = RiderModels.material()
			mate.position = Vector3(0.0, 0.0, -1.3)
			o.who.add_child(mate)
		door_open.emit(i)
	var walk := smoothstep(0.0, 1.0, clampf((after - 0.25) / 1.1, 0.0, 1.0))
	o.who.global_transform = o.goal * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.1 - 0.1 * walk, -walk * (0.8 if i == Balance.GOLD else 1.5)))


# --- the drawing ----------------------------------------------------------------------------------------------------

func _draw() -> void:
	var none := Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO)
	for i in toilets.size():
		var o := toilets[i]
		var hinge := o.xf * Transform3D(Basis(Vector3.UP, o.door), Vector3(-W * 0.5, 0.0, -D * 0.5))
		if i == Balance.GOLD:
			_gold.set_instance_transform(0, o.xf)
			_gold_door.set_instance_transform(0, hinge)
		else:
			_body.set_instance_transform(i, o.xf)
			_doors.set_instance_transform(i, hinge)
		for g in 2:
			var side := g * 2.0 - 1.0
			_legs.set_instance_transform(i * 2 + g, o.xf * Transform3D(Basis(Vector3.RIGHT, o.swing * side), Vector3(side * 0.26, 0.05, 0.0))
					if o.legs else Transform3D(none.basis, o.xf.origin))


## [the cabin with an open front, its door hung on x 0].
static func _cabin(gold: bool) -> Array[ArrayMesh]:
	var paint := Models.fin(Color("#e0a92a") if gold else Color("#2f7fd6"))
	var deep := Models.fin(Color("#b07d12") if gold else Color("#2563ad"))
	var dark := Models.fin(Color("#23262b"))
	var white := Models.fin(Color("#f4f4ef"))
	var s := Models.Shape.new()
	s.box(Vector3(0, 0.05, 0), Vector3(W + 0.06, 0.1, D + 0.06), dark, true)
	s.box(Vector3(0, 1.12, D * 0.5 - 0.04), Vector3(W, 2.05, 0.08), paint)
	for g: float in [-1.0, 1.0]:
		s.box(Vector3(g * (W * 0.5 - 0.04), 1.12, 0), Vector3(0.08, 2.05, D), paint)
		for k in 3:
			s.box(Vector3(g * (W * 0.5 + 0.012), 1.05, -0.3 + k * 0.3), Vector3(0.03, 1.7, 0.09), deep)
		s.box(Vector3(g * (W * 0.5 - 0.02), 1.95, 0), Vector3(0.07, 0.12, D * 0.7), Models.fin(Color("#1b2a3a")))
	s.box(Vector3(0, 0.45, 0.25), Vector3(W - 0.2, 0.7, 0.45), Models.fin(Color("#d9dde0")))
	s.box(Vector3(0, H - 0.05, 0), Vector3(W + 0.1, 0.12, D + 0.1), white)
	s.box(Vector3(0, H + 0.05, 0), Vector3(W * 0.66, 0.1, D * 0.7), white)
	s.box(Vector3(W * 0.3, H + 0.2, D * 0.3), Vector3(0.13, 0.4, 0.13), dark)
	var d := Models.Shape.new()
	d.box(Vector3(W * 0.5, 1.12, 0), Vector3(W - 0.04, 2.0, 0.06), Models.fin(Color("#f0c24a")) if gold else deep)
	d.box(Vector3(W * 0.8, 1.15, -0.05), Vector3(0.2, 0.14, 0.05), Models.fin(Color("#e23b30")))  # the lock says OCCUPIED
	var word := "VIP" if gold else "TUP"
	var px := 0.05
	var wide := PixelFont.width(word) * px
	for line in 1 if gold else 2:
		PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
			d.box(Vector3(W * 0.5 + wide * 0.5 - (x + 0.5) * px, 1.9 - line * 0.4 - row * px, -0.045), Vector3(px, px, 0.02), Models.fin(Color.WHITE)))
	return [s.mesh(), d.mesh()]


static func _leg() -> ArrayMesh:
	var s := Models.Shape.new()
	s.box(Vector3(0, -0.42, 0), Vector3(0.3, 0.84, 0.3), Models.fin(Color("#f0bd94")))
	s.box(Vector3(0, -0.8, 0), Vector3(0.34, 0.16, 0.34), Models.fin(Color.WHITE))
	s.box(Vector3(0, -0.99, -0.16), Vector3(0.46, 0.26, 0.92), Models.fin(Color("#ff2f2f")), true)
	return s.mesh()
