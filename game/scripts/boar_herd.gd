extends Node3D
## A herd of toy boars that do Warsaw things (a coffee rave, yoga), answer a horn, leap into a truck and ride in it
## (F 2026-12-26; docs/plans/2026-12-26-boar-roundup.md). No rules of play here: the owner (boar_rush.gd) says which
## boar is caught and when the herd is called, and hears `landed`. Two draws: the boars are one MultiMesh of
## boar_models.gd's boar posed with whole-body moves, and everything they wear and use is boxes in another.
##
## A boar: ACT (its trick), COME (called: it looks up, then gallops to the truck for COME_S), LEAP (LEAP_S, to a seat
## that follows the moving truck; the seat is taken before the leap), ABOARD. A call that ran out leaves it where it
## stands, looking about (its trick is "stand" from then on), and it can be caught or called again.

const BoarModels := preload("res://scripts/boar_models.gd")

enum State { ACT, COME, LEAP, ABOARD }

signal landed(count: int, kind: int)

const LEAP_S := 0.55
const LEAP_H := 1.5
## A called boar looks up for HEAR_S, then runs for COME_S at this speed, or this much faster than the truck (m/s).
const HEAR_S := 0.25
const COME_S := 3.0
const RUN := 13.0
const RUN_OVER := 4.0
## The one that fell over: gets up for this long, then runs this much faster than the others.
const GET_UP_S := 0.9
const LATE_RUN := 1.35
## Over life size on the ground, as the city's dogs and boars (dziki.gd): grown, young. The young one's mesh is about
## YOUNG of the grown one's.
const SCALE := [1.45, 1.9]
const YOUNG := 0.55
const BEAT := 2.1          # beats a second: the rave's and the full truck's
const DOG := -0.5          # yoga's two poses: nose down, and stood up (radians)
const TREE := 1.4
const YOGA_S := 4.6        # one round of them
const TURN := 14.0

const RED := Color("#e2574c")
const INK := Color("#1b1e23")
const GREY := Color("#5a616b")
const RIM := Color("#c9ccd0")
const WOOD := Color("#c9955c")
const PAPER := Color("#f7f2e6")
const COFFEE := Color("#7a4a2a")
const BANDS: Array[Color] = [Color("#ff5f8f"), Color("#3ec6d6"), Color("#ffd23f")]
const MATS: Array[Color] = [Color("#c86fa0"), Color("#4f8fb8"), Color("#e0a13c")]

class Boar:
	var kind := 0
	var trick := "stand"
	var state := State.ACT
	var group := 0
	var home := Vector3.ZERO
	var home_yaw := 0.0
	var at := Vector3.ZERO
	var yaw := 0.0
	var phase := 0.0
	var gait := 0.0
	var graze := 0.0
	var tone := 0.5
	var size := 1.0
	var t := 0.0
	## Called: how long it takes to get going, and its speed against the others'.
	var wait := HEAR_S
	var haste := 1.0
	var seat := -1
	## Where its leap (or its answer to the horn) began, and this frame's pose.
	var from := Transform3D.IDENTITY
	var xf := Transform3D.IDENTITY

	func loose() -> bool:
		return state == State.ACT or state == State.COME

	## Its height against the grown one's.
	func share() -> float:
		return YOUNG if kind == BoarModels.PIGLET else 1.0


## A box of what they wear and use: on boar `on` (in its frame), or in the world (-1).
class Thing:
	var on := -1
	var xf := Transform3D.IDENTITY
	## "cup": drops when its boar is called; "cone": beats with the music.
	var what := ""
	var vel := Vector3.ZERO
	var floor_y := 0.0


var boars: Array[Boar] = []
## boar_truck.gd's SEATS (or another carrier's), and the ground: (x, z) -> y, and near a height: (x, z, y) -> y.
var seats: Array[Dictionary] = []
var ground: Callable
var ground_near: Callable

var _groups: Array = []
var _taken: Array[bool] = []
var _clock := 0.0
var _mm: MultiMesh
var _things: Array[Thing] = []
var _colours: PackedColorArray = []
var _boxes: MultiMesh
## The middle of the DJ's table: who runs into it jumps over.
var _table := Vector3.INF


func setup(groups: Array, places: Array[Dictionary], first: Callable, near: Callable) -> void:
	_groups = groups
	seats = places
	ground = first
	ground_near = near
	_mm = _multi(BoarModels.mesh(), BoarModels.material(), true)
	var box := BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.9
	_boxes = _multi(box, mat, false)
	reset()


func _multi(mesh: Mesh, mat: Material, custom: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = custom
	mm.use_colors = not custom
	mm.mesh = mesh
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mm


## Everybody back to their place and trick, every seat free, every cup in its hand.
func reset() -> void:
	boars.clear()
	_things.clear()
	_colours.clear()
	_taken.clear()
	_taken.resize(seats.size())
	_taken.fill(false)
	_clock = 0.0
	for g in _groups.size():
		var group: Dictionary = _groups[g]
		var at := Vector2(group["at"][0], group["at"][1])
		var look := (Vector2(group["toward"][0], group["toward"][1]) - at).normalized()
		var right := Vector2(-look.y, look.x)
		for d: Dictionary in group["boars"]:
			var b := Boar.new()
			b.kind = BoarModels.PIGLET if str(d["kind"]) == "piglet" else BoarModels.SOW
			b.trick = str(d["trick"])
			b.group = g
			b.size = SCALE[b.kind]
			b.phase = fposmod(boars.size() * 0.37, 1.0)
			b.tone = fposmod(0.3 + boars.size() * 0.41, 1.0)
			var p := at + right * float(d["spot"][0]) + look * float(d["spot"][1])
			b.home = Vector3(p.x, ground.call(p.x, p.y), p.y)
			b.home_yaw = atan2(-look.x, -look.y)
			b.at = b.home
			b.yaw = b.home_yaw
			_dress(b, boars.size())
			boars.append(b)
	if _mm.instance_count != boars.size():
		_mm.instance_count = boars.size()
	if _boxes.instance_count != _things.size():
		_boxes.instance_count = _things.size()
	for i in _things.size():
		_boxes.set_instance_color(i, _colours[i])
	tick(0.0, Transform3D.IDENTITY, Vector3.ZERO)


# --- what the owner asks and says ------------------------------------------------------------------

func aboard() -> int:
	var n := 0
	for b in boars:
		n += int(b.state == State.ABOARD)
	return n


## Seconds since the last `reset`: the beat's clock.
func clock() -> float:
	return _clock


func leaping() -> bool:
	return boars.any(func(b: Boar) -> bool: return b.state == State.LEAP)


## How many of those that perform would hear a horn at `at`.
func hearing(at: Vector3, r: float) -> int:
	var n := 0
	for b in boars:
		n += int(b.state == State.ACT and _near(b, at, r))
	return n


## The horn: everybody within `r` who performs comes, and with them all of their group. How many.
func summon(at: Vector3, r: float) -> int:
	var whole := {}
	for b in boars:
		if b.state == State.ACT and _near(b, at, r):
			whole[b.group] = true
	var n := 0
	for i in boars.size():
		var b := boars[i]
		if b.state != State.ACT or not whole.has(b.group):
			continue
		var fell := b.trick == "fall"
		b.state = State.COME
		b.t = -0.05 * n
		b.wait = GET_UP_S if fell else HEAR_S
		b.haste = LATE_RUN if fell else 1.0
		b.from = b.xf
		_drop_cup(i)
		n += 1
	return n


## Boar `i` leaps into the back. False: it already has, or no seat is free.
func take(i: int) -> bool:
	var b := boars[i]
	if not b.loose():
		return false
	var seat := -1
	for own: bool in [true, false]:
		for s in seats.size():
			if seat < 0 and not _taken[s] and (not own or bool(seats[s]["young"]) == (b.kind == BoarModels.PIGLET)):
				seat = s
	if seat < 0:
		return false
	_taken[seat] = true
	b.seat = seat
	b.state = State.LEAP
	b.t = 0.0
	b.from = b.xf
	_drop_cup(i)
	return true


## The middle of each group's loose ones: [[point, its index]].
func groups_left() -> Array[Array]:
	var out: Array[Array] = []
	for g in _groups.size():
		var sum := Vector3.ZERO
		var n := 0
		for b in boars:
			if b.group == g and b.loose():
				sum += b.at
				n += 1
		if n > 0:
			out.append([sum / n, g])
	return out


func _near(b: Boar, at: Vector3, r: float) -> bool:
	return Vector2(b.at.x - at.x, b.at.z - at.z).length() < r and absf(b.at.y - at.y) < 3.0


# --- every frame -----------------------------------------------------------------------------------

func tick(dt: float, truck: Transform3D, vel: Vector3) -> void:
	_clock += dt
	for i in boars.size():
		var b := boars[i]
		b.t += dt
		match b.state:
			State.ACT:
				_act(b, i, dt)
			State.COME:
				_come(b, dt, truck, vel)
			State.LEAP:
				_leap(b, truck)
			State.ABOARD:
				_ride(b, dt, truck)
	_draw(dt)


## Stood up or nose down by `a` (radians), turned by `yaw`, rolled by `roll`: it pivots on its rump or its front feet,
## so neither sinks.
func _up(b: Boar, a: float, yaw: float, roll := 0.0, lift := 0.0) -> Transform3D:
	var turn := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, a)
	var h := (0.38 if a > 0.0 else -0.27) * sin(a) * b.size * b.share()
	return Transform3D(turn.scaled(Vector3.ONE * b.size), b.at + Vector3(0, h + lift, 0))


func _act(b: Boar, i: int, dt: float) -> void:
	b.gait = 0.0
	b.graze = 0.0
	b.phase = BoarModels.idle(b.phase, dt)
	var young := b.kind == BoarModels.PIGLET
	# The beat, every other dancer against it.
	var s := sin(_clock * BEAT * PI + (PI if i % 2 == 1 else 0.0))
	match b.trick:
		"dj":
			b.xf = _up(b, 0.95 + s * 0.1, b.home_yaw, s * 0.12, 0.3 + absf(s) * 0.12)
		"rave", "spin":
			var yaw := b.home_yaw + PI + (_clock * 5.0 if b.trick == "spin" else s * 0.35)
			b.xf = _up(b, 0.18 * s if young else 0.75 + s * 0.12, yaw, s * 0.22, absf(s) * (0.7 if young else 0.3))
		"yoga":
			_yoga(b, i, false)
		"fall":
			_yoga(b, i, true)
		_:
			b.graze = 0.5 + 0.5 * sin(b.t * 1.3)
			b.xf = _up(b, 0.0, b.yaw)


## Nose down, up into the tree and back; the smallest loses it, lies there and thinks.
func _yoga(b: Boar, i: int, falls: bool) -> void:
	var t := fposmod(_clock, YOGA_S)
	var up := smoothstep(1.0 + i % 3 * 0.1, 1.4 + i % 3 * 0.1, t) * (1.0 - smoothstep(4.0, 4.4, t))
	var wobble := sin(_clock * (13.0 if falls else 9.0)) * (0.22 if falls else 0.04) * up
	var fall := smoothstep(2.0, 2.3, t) * (1.0 - smoothstep(4.0, 4.4, t)) if falls else 0.0
	b.xf = _up(b, lerpf(DOG, TREE, up) * (1.0 - fall), b.home_yaw, wobble * (1.0 - fall) - PI * 0.5 * fall)
	# Stood up, it stands on the middle of its mat.
	b.xf.origin -= Basis(Vector3.UP, b.home_yaw).z * 0.4 * b.size * b.share() * up * (1.0 - fall)
	if fall > 0.0:
		var bounce := exp(-maxf(t - 2.3, 0.0) * 6.0) * absf(sin((t - 2.3) * 14.0)) * 0.35
		b.gait = 0.5 * fall
		b.xf.origin += b.xf.basis.y.normalized() * -0.2 * fall + Vector3(0, (0.3 + bounce) * fall, 0)


func _come(b: Boar, dt: float, truck: Transform3D, vel: Vector3) -> void:
	var to := truck.origin + truck.basis.z * 1.0 - b.at
	to.y = 0.0
	b.graze = 0.0
	b.yaw = rotate_toward(b.yaw, atan2(-to.x, -to.z), TURN * dt)
	if b.t < b.wait:
		# Out of its pose and round to the horn, with a jump.
		var k := clampf(b.t / b.wait, 0.0, 1.0)
		var turn := b.from.basis.get_rotation_quaternion().slerp(Quaternion(Vector3.UP, b.yaw), smoothstep(0.0, 1.0, k))
		b.gait = 0.0
		b.xf = Transform3D(Basis(turn).scaled(Vector3.ONE * b.size), b.from.origin.lerp(b.at, k) + Vector3(0, sin(k * PI) * 0.5, 0))
		return
	if b.t > b.wait + COME_S:
		b.state = State.ACT
		b.trick = "stand"
		b.t = 0.0
		return
	var speed := maxf(RUN, Vector2(vel.x, vel.z).length() + RUN_OVER) * b.haste
	var move := minf(speed * dt, maxf(to.length() - 1.5, 0.0))
	var p := Vector2(b.at.x, b.at.z) + Vector2(to.x, to.z).normalized() * move
	b.at = Vector3(p.x, move_toward(b.at.y, ground_near.call(p.x, p.y, b.at.y), 6.0 * dt), p.y)
	b.phase = BoarModels.step(b.phase, move, speed, b.size, b.kind)
	b.gait = BoarModels.gait(speed, b.size, b.kind)
	var over := 1.0 - smoothstep(1.0, 3.2, Vector2(b.at.x - _table.x, b.at.z - _table.z).length()) if _table != Vector3.INF else 0.0
	b.xf = _up(b, 0.0, b.yaw, 0.0, over * 1.6)


## Its place in the back now.
func _seat(b: Boar, truck: Transform3D) -> Transform3D:
	var s := seats[b.seat]
	var k := float(s["scale"])
	return truck * Transform3D(Basis(Vector3.UP, float(s["yaw"])).scaled(Vector3.ONE * k), s["at"])


func _leap(b: Boar, truck: Transform3D) -> void:
	var k := clampf(b.t / LEAP_S, 0.0, 1.0)
	var to := _seat(b, truck)
	var turn := b.from.basis.get_rotation_quaternion().slerp(to.basis.get_rotation_quaternion(), smoothstep(0.1, 0.9, k))
	var nose := Quaternion(Vector3.RIGHT, 0.7 * cos(k * PI) * (1.0 - smoothstep(0.8, 1.0, k)))
	var size := lerpf(b.from.basis.get_scale().x, to.basis.get_scale().x, k)
	b.xf = Transform3D(Basis(turn * nose).scaled(Vector3.ONE * size), b.from.origin.lerp(to.origin, k) + Vector3(0, sin(k * PI) * LEAP_H, 0))
	b.at = b.xf.origin
	b.gait = 2.5
	b.phase = fposmod(b.phase + 0.03, 1.0)
	if k >= 1.0:
		b.state = State.ABOARD
		b.t = 0.0
		landed.emit(aboard(), b.kind)


## Aboard: a squash as it lands, then all nod to the same radio.
func _ride(b: Boar, dt: float, truck: Transform3D) -> void:
	b.phase = BoarModels.idle(b.phase, dt)
	b.gait = 0.0
	var nod := pow(absf(sin(_clock * PI * BEAT * 0.5 + 0.5 * float(b.kind))), 2.0)
	var squash := exp(-b.t * 6.0) * cos(b.t * 22.0) * 0.3
	b.graze = (1.0 - nod) * 0.25
	var own := Basis(Vector3.RIGHT, 0.07 - 0.16 * (1.0 - nod)).scaled(Vector3(1.0 + squash * 0.5, 1.0 - squash, 1.0 + squash * 0.5))
	b.xf = _seat(b, truck) * Transform3D(own, Vector3(0, nod * (0.2 if b.kind == BoarModels.PIGLET else 0.05), 0))
	b.at = b.xf.origin


func _draw(dt: float) -> void:
	var box := AABB(boars[0].xf.origin, Vector3.ZERO)
	for i in boars.size():
		var b := boars[i]
		box = box.expand(b.xf.origin)
		_mm.set_instance_transform(i, b.xf)
		_mm.set_instance_custom_data(i, BoarModels.custom(b.kind, b.phase, b.gait, b.graze, true, b.tone))
	_mm.custom_aabb = box.grow(3.0)
	var beat := 1.0 + (1.0 - absf(sin(_clock * BEAT * PI))) * 0.22
	for i in _things.size():
		var th := _things[i]
		var xf := th.xf
		if th.on >= 0:
			xf = boars[th.on].xf * xf
		elif th.what == "cone":
			xf = Transform3D(xf.basis.scaled_local(Vector3(beat, beat, 1.0)), xf.origin)
		elif th.what == "cup" and (th.vel.y > 0.0 or xf.origin.y > th.floor_y):
			th.vel.y -= 14.0 * dt
			th.xf = Transform3D(Basis(Vector3.RIGHT, 7.0 * dt) * xf.basis, xf.origin + th.vel * dt)
			th.xf.origin.y = maxf(th.xf.origin.y, th.floor_y)
			xf = th.xf
		box = box.expand(xf.origin)
		_boxes.set_instance_transform(i, xf)
	_boxes.custom_aabb = box.grow(3.0)


# --- what they wear and use --------------------------------------------------------------------------

func _put(on: int, frame: Transform3D, at: Vector3, size: Vector3, colour: Color, what := "", tilt := Basis.IDENTITY) -> void:
	var th := Thing.new()
	th.on = on
	th.what = what
	th.xf = frame * Transform3D(tilt * Basis.from_scale(size), at)
	_things.append(th)
	_colours.append(colour)


func _dress(b: Boar, i: int) -> void:
	var k := b.share()
	var worn := Transform3D(Basis.from_scale(Vector3.ONE * k), Vector3.ZERO)
	var place := Transform3D(Basis(Vector3.UP, b.home_yaw), b.home)
	match b.trick:
		"dj":
			_put(i, worn, Vector3(0, 1.17, -0.32), Vector3(0.78, 0.08, 0.13), RED)
			for s: float in [-1.0, 1.0]:
				_put(i, worn, Vector3(0.38 * s, 1.0, -0.32), Vector3(0.08, 0.36, 0.13), RED)
				_put(i, worn, Vector3(0.4 * s, 0.86, -0.34), Vector3(0.16, 0.34, 0.32), INK)
				_put(i, worn, Vector3(0.49 * s, 0.86, -0.34), Vector3(0.04, 0.22, 0.2), RED)
			_booth(place)
		"rave", "spin":
			var big := 1.0 / sqrt(k)
			_put(i, worn, Vector3(0, 0.66, -1.2), Vector3(0.3, 0.46, 0.3) * big, PAPER, "cup")
			_put(i, worn, Vector3(0, 0.66, -1.2), Vector3(0.33, 0.17, 0.33) * big, COFFEE, "cup")
			_put(i, worn, Vector3(0, 0.66 + 0.26 * big, -1.2), Vector3(0.36, 0.08, 0.36) * big, PAPER, "cup")
		"yoga", "fall":
			var c := BANDS[i % BANDS.size()]
			# A sweatband that follows the head's cut corners, its knot and two ends behind the ear.
			var brow := worn if b.kind == BoarModels.SOW else Transform3D(Basis.from_scale(Vector3.ONE * 0.58), Vector3(0, -0.058, 0.024))
			_put(i, brow, Vector3(0, 1.045, -0.5), Vector3(0.36, 0.06, 0.15), c)
			for s: float in [-1.0, 1.0]:
				_put(i, brow, Vector3(0.245 * s, 0.965, -0.5), Vector3(0.2, 0.06, 0.15), c, "", Basis(Vector3.BACK, -0.785 * s))
				_put(i, brow, Vector3(0.32 * s, 0.8, -0.49), Vector3(0.05, 0.2, 0.15), c)
			_put(i, brow, Vector3(0.36, 0.86, -0.36), Vector3(0.1, 0.1, 0.12), c)
			_put(i, brow, Vector3(0.39, 0.74, -0.27), Vector3(0.05, 0.26, 0.1), c, "", Basis(Vector3.RIGHT, 0.6))
			var grown := b.kind == BoarModels.SOW
			var size := Vector3(1.7, 0.05, 3.3) if grown else Vector3(1.5, 0.05, 2.7)
			_put(-1, place, Vector3(0, 0.04, 0), size, MATS[(i + 1) % MATS.size()])
			_put(-1, place, Vector3(0, 0.045, 0), Vector3(size.x - 0.3, 0.05, size.z - 0.3), MATS[(i + 1) % MATS.size()].lightened(0.18))


## The DJ's table (in front of it), two decks, two loudspeakers, coffee to take away.
func _booth(at: Transform3D) -> void:
	_table = at * Vector3(0, 0, -1.5)
	_put(-1, at, Vector3(0, 0.55, -1.5), Vector3(3.3, 1.1, 0.95), Color("#2b2f36"))
	_put(-1, at, Vector3(0, 1.14, -1.5), Vector3(3.5, 0.09, 1.1), WOOD)
	# The coffee, big enough for the view from above.
	_put(-1, at, Vector3(2.55, 3.12, -1.5), Vector3(0.74, 1.04, 0.74), PAPER)
	_put(-1, at, Vector3(2.55, 3.1, -1.5), Vector3(0.8, 0.42, 0.8), COFFEE)
	_put(-1, at, Vector3(2.55, 3.69, -1.5), Vector3(0.88, 0.14, 0.88), PAPER)
	for s: float in [-1.0, 1.0]:
		_put(-1, at, Vector3(0.8 * s, 1.22, -1.5), Vector3(0.78, 0.08, 0.72), INK)
		_put(-1, at, Vector3(0.8 * s, 1.27, -1.5), Vector3(0.5, 0.04, 0.5), GREY, "", Basis(Vector3.UP, 0.5))
		_put(-1, at, Vector3(0.8 * s, 1.3, -1.5), Vector3(0.18, 0.04, 0.18), RED)
		_put(-1, at, Vector3(2.55 * s, 1.3, -1.5), Vector3(1.15, 2.6, 1.0), INK)
		_put(-1, at, Vector3(2.55 * s, 0.85, -2.01), Vector3(0.84, 0.84, 0.06), RIM, "cone")
		_put(-1, at, Vector3(2.55 * s, 0.85, -2.05), Vector3(0.5, 0.5, 0.06), INK, "cone")
		_put(-1, at, Vector3(2.55 * s, 1.9, -2.01), Vector3(0.54, 0.54, 0.06), RIM, "cone")
		_put(-1, at, Vector3(2.55 * s, 1.9, -2.05), Vector3(0.28, 0.28, 0.06), INK, "cone")
		_put(-1, at, Vector3(0.18 * s, 1.32, -1.75), Vector3(0.18, 0.3, 0.18), PAPER)


## Called or caught: the coffee flies out of its mouth and lies where it falls.
func _drop_cup(i: int) -> void:
	var b := boars[i]
	for th in _things:
		if th.on == i and th.what == "cup":
			th.xf = b.xf * th.xf
			th.on = -1
			th.vel = Vector3(sin(i * 2.4), 4.5, cos(i * 2.4))
			th.floor_y = b.at.y + 0.1
