extends Node3D
## A herd of toy boars that do Warsaw things (a coffee rave, yoga), answer a horn, leap into a trailer and ride in it
## (F 2026-12-26; docs/plans/2026-12-26-boar-roundup.md). No rules of play here: the owner (boar_rush.gd) says which
## boar is caught and when the herd is called, and hears `landed`. Two draws: the boars are one MultiMesh of
## boar_models.gd's boar posed with whole-body moves, and everything they wear and use is boxes in another.
##
## A boar: ACT (its trick), COME (called: it looks up, then gallops to the truck for COME_S), LEAP (LEAP_S, to a seat
## that follows the moving truck; the seat is taken before the leap), ABOARD. A call that ran out leaves it where it
## stands, looking about (its trick is "stand" from then on), and it can be caught or called again.
##
## One that `spill` throws off (F 2026-12-26: "turn hard and a few tumble out"): FALL (it tumbles, gets up, shakes itself),
## CHASE (it gallops along the trailer's own way, so never through a house, and the owner takes it again once it is near).
## After CHASE_S it has had enough and sits there with its back to the road; the horn still fetches it.

const BoarModels := preload("res://scripts/boar_models.gd")
const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Gags := preload("res://scripts/boar_gags.gd")

enum State { ACT, COME, LEAP, ABOARD, FALL, CHASE, DRIFT, OUT }

signal landed(count: int, kind: int)
## The truck went through a stall or the DJ's booth.
signal smashed(at: Vector3)

const LEAP_S := 0.4
const LEAP_H := 1.5
## From further than LEAP_NEAR (m) it is a vault, over the car's roof to the trailer: so much longer and higher a metre (s, m).
const LEAP_NEAR := 4.0
const VAULT_S := 0.03
const VAULT_H := 0.22
## A called boar looks up for HEAR_S, then runs for COME_S at this speed, or this much faster than the truck (m/s).
const HEAR_S := 0.12
const COME_S := 3.0
const RUN := 20.0
const RUN_OVER := 7.0
## The one that fell over: gets up for this long, then runs this much faster than the others.
const GET_UP_S := 0.75
const LATE_RUN := 1.2
## Over life size on the ground, as the city's dogs and boars (dziki.gd): grown, young. The young one's mesh is about
## YOUNG of the grown one's.
const SCALE := [1.45, 1.9]
const YOUNG := 0.55
const BEAT := 2.1          # beats a second: the rave's and the full truck's
const DOG := -0.5          # yoga's two poses: nose down, and stood up (radians)
const TREE := 1.4
const YOGA_S := 4.6        # one round of them
const TURN := 14.0
## Off the trailer: so fast outwards and up (m/s), tumbling and up again within so long (s), then after it for so long (s) at
## this speed (m/s; the car with the trailer does 18): it stays behind on a straight and catches up in the next turn.
const THROW := 7.5
const THROW_UP := 5.0
const FALL_S := 1.15
const CHASE_S := 9.0
const CHASE := 15.0
## The trailer's way is remembered every so many metres, so many of them.
const CRUMB := 1.5
const CRUMBS := 160
## A group that is gone comes back to its place after so long (s), unseen: with the truck this far off (m).
const BACK_S := 7.0
const BACK_M := 58.0
## The pile leans against the truck's push: a spring (1/s², 1/s), the most (m at the second layer), and so much more a layer.
const SWAY_K := 60.0
const SWAY_D := 6.0
const SWAY_MOST := 0.26
## The queue: the piglet strolls past everybody, waits at the front and goes back (s).
const QUEUE_S := 6.0

## Under an umbrella it sinks this fast (m/s). Out of the trailer: a jump so long (s), then as fast as Gags.CATCH to its place behind somebody.
const SINK := 7.0
const OUT_S := 0.75

const RED := Color("#e2574c")
const INK := Color("#1b1e23")
const GREY := Color("#5a616b")
const RIM := Color("#c9ccd0")
const WOOD := Color("#c9955c")
const PAPER := Color("#f7f2e6")
const STALL_PX := 0.105
const LETTERS := Color("#8a2f52")
const PINK := Color("#f08cb0")
const GLAZE := Color("#c47a35")
const MINT := Color("#3ecf8e")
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
	## Its group's own point.
	var middle := Vector3.ZERO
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
	## Round a ring ("run", "ride"): its middle, how wide, how fast (m/s) and how far behind the first (m).
	var ring := Vector3.ZERO
	var lag := 0.0
	var haste := 1.0
	var seat := -1
	## Thrown off: its flight (m/s), and the next crumb of the trailer's way. `sulks`: it gave up.
	var vel := Vector3.ZERO
	var crumb := 0
	var sulks := false
	## How far its leap was when it began, past LEAP_NEAR (m).
	var far := 0.0
	## Where its leap (or its answer to the horn) began, and this frame's pose.
	var from := Transform3D.IDENTITY
	var xf := Transform3D.IDENTITY

	func loose() -> bool:
		return state in [State.ACT, State.COME, State.CHASE]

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
	## "scooter": the boar it carries. `breaks`: the truck sends it flying.
	var rider := -1
	var breaks := false
	## The stall or booth of group `set_of` (-1: none), how it stood there, and how it tumbles once hit.
	var set_of := -1
	var stood := Transform3D.IDENTITY
	var spin := Vector3.ZERO


var boars: Array[Boar] = []
## boar_trailer.gd's `seats` (or another carrier's), and the ground: (x, z) -> y, and near a height: (x, z, y) -> y.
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
var _scared := 0.0
## Since the trailer stands on the lawn (s).
var _lawn_t := 0.0
var _roof: Callable
## The middle of the DJ's table: who runs into it jumps over.
var _table := Vector3.INF
var _gone: Array[float] = []
var _sway := Vector2.ZERO
var _sway_v := Vector2.ZERO
var _vel := Vector3.ZERO
## The carrier, a frame ago.
var _at := Transform3D.IDENTITY
## Where it went, the oldest first, and how many crumbs have been dropped from the front.
var _way: Array[Vector3] = []
var _way_from := 0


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
	_sway = Vector2.ZERO
	_sway_v = Vector2.ZERO
	_vel = Vector3.ZERO
	_way.clear()
	_way_from = 0
	_gone.clear()
	_gone.resize(_groups.size())
	_gone.fill(0.0)
	for g in _groups.size():
		_fill(g, true)
	_fit()
	tick(0.0, Transform3D.IDENTITY, Vector3.ZERO)


## Group `g` at its place; `first`: with the things that stand there.
func _fill(g: int, first: bool) -> void:
	var group: Dictionary = _groups[g]
	var at := Vector2(group["at"][0], group["at"][1])
	var look := (Vector2(group["toward"][0], group["toward"][1]) - at).normalized()
	var right := Vector2(-look.y, look.x)
	for th in _things:
		if th.set_of == g and not th.breaks:  # driven through: it stands again
			th.breaks = true
			th.xf = th.stood
			th.what = "cone" if th.what == "cone_down" else ""
	for d: Dictionary in group["boars"]:
		var b := Boar.new()
		b.kind = BoarModels.PIGLET if str(d["kind"]) == "piglet" else BoarModels.SOW
		b.trick = str(d["trick"])
		b.group = g
		b.size = SCALE[b.kind]
		b.phase = fposmod(boars.size() * 0.37, 1.0)
		b.tone = fposmod(0.3 + boars.size() * 0.41, 1.0)
		var spot := Vector2(d["spot"][0], d["spot"][1])
		var p := at + right * spot.x + look * spot.y
		if group.has("ring"):
			b.ring = Vector3(at.x, float(group["ring"][0]) + spot.x, at.y)
			b.haste = float(group["ring"][1])
			b.lag = -spot.y
			p = at + Vector2(b.ring.y, 0.0)
		b.home = Vector3(p.x, ground.call(p.x, p.y), p.y)
		b.home_yaw = atan2(-look.x, -look.y)
		b.middle = Vector3(at.x, ground.call(at.x, at.y), at.y)
		b.at = b.home
		b.yaw = b.home_yaw
		_dress(b, boars.size(), first)
		boars.append(b)


## As many instances as there are boars and boxes. A new count wipes every instance, so only `reset` and `_draw` call it:
## anywhere else the whole herd is gone from the picture until the next `tick`.
func _fit() -> void:
	if _mm.instance_count != boars.size():
		_mm.instance_count = boars.size()
	if _boxes.instance_count != _things.size():
		_boxes.instance_count = _things.size()
	for i in _things.size():
		_boxes.set_instance_color(i, _colours[i])


## Groups caught whole come back to their places, out of the player's sight. How many boars came.
func refill(dt: float, truck: Vector3) -> int:
	var here: Array[bool] = []
	here.resize(_groups.size())
	here.fill(false)
	for b in boars:
		here[b.group] = here[b.group] or b.state in [State.ACT, State.COME] and not b.sulks
	var had := boars.size()
	for g in _groups.size():
		_gone[g] = 0.0 if here[g] else _gone[g] + dt
		var at: Array = _groups[g]["at"]
		if _gone[g] > BACK_S and Vector2(truck.x - at[0], truck.z - at[1]).length() > BACK_M:
			_gone[g] = 0.0
			_fill(g, false)
	return boars.size() - had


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
	# The lowest layer with room, there a place made for its size, else any.
	var low := 99
	for s in seats.size():
		var layer := int(seats[s].get("layer", 0))
		if _taken[s] or layer > low:
			continue
		var own := bool(seats[s]["young"]) == (b.kind == BoarModels.PIGLET)
		if layer < low or own and bool(seats[seat]["young"]) != (b.kind == BoarModels.PIGLET):
			seat = s
			low = layer
	if seat < 0:
		return false
	_taken[seat] = true
	b.seat = seat
	b.state = State.LEAP
	b.sulks = false
	b.haste = 1.0
	b.t = 0.0
	b.from = b.xf
	b.far = clampf(b.xf.origin.distance_to(_seat(b, _at).origin) - LEAP_NEAR, 0.0, 6.0)
	_drop_cup(i)
	return true


## The topmost one on side `way` (1: the right, -1: the left) loses its hold. False: nobody is aboard long enough.
func spill(way: float, vel: Vector3) -> bool:
	var who: Boar = null
	var most := -INF
	for b in boars:
		if b.state == State.ABOARD and b.t > 0.35:
			var at: Vector3 = seats[b.seat]["at"]
			var high := float(seats[b.seat].get("layer", 0)) * 10.0 + at.x * way
			if high > most:
				most = high
				who = b
	if who == null:
		return false
	_taken[who.seat] = false
	who.seat = -1
	who.state = State.FALL
	who.t = 0.0
	who.from = who.xf
	who.vel = vel * 0.55 + _at.basis.orthonormalized().x * way * THROW + Vector3.UP * THROW_UP
	who.crumb = _way_from + _way.size()
	return true


## In the air: for so long (s) everybody aboard runs, and gets nowhere.
func scare(s: float) -> void:
	_scared = maxf(_scared, s)


## The topmost one leaves by umbrella, over whatever `top` ((x, z, r) -> y) says is under it. False: nobody is aboard.
func bail(vel: Vector3, top: Callable) -> bool:
	var who := -1
	var most := -INF
	for i in boars.size():
		if boars[i].state == State.ABOARD:
			var s := seats[boars[i].seat]
			var high := float(s.get("layer", 0)) * 10.0 + (s["at"] as Vector3).z
			if high > most:
				most = high
				who = i
	if who < 0:
		return false
	var b := boars[who]
	_taken[b.seat] = false
	b.seat = -1
	b.state = State.DRIFT
	b.t = 0.0
	b.from = b.xf
	b.at = b.xf.origin
	b.yaw = _at.basis.get_euler().y
	b.vel = Vector3(vel.x * 0.6, 5.0, vel.z * 0.6)
	_roof = top
	# Its umbrella, in the boar's own frame: a stick and a stepped canopy in two colours.
	var h := 1.0 if b.kind == BoarModels.SOW else 0.75
	_put(who, Transform3D.IDENTITY, Vector3(0, h + 0.55, 0), Vector3(0.05, 1.3, 0.05), INK, "umbrella")
	_put(who, Transform3D.IDENTITY, Vector3(0, h + 1.3, 0), Vector3(0.7, 0.1, 0.7), PAPER, "umbrella")
	_put(who, Transform3D.IDENTITY, Vector3(0, h + 1.2, 0), Vector3(1.25, 0.1, 1.25), RED, "umbrella")
	_put(who, Transform3D.IDENTITY, Vector3(0, h + 1.1, 0), Vector3(1.7, 0.1, 1.7), PAPER, "umbrella")
	_put(who, Transform3D.IDENTITY, Vector3(0, h + 1.0, 0), Vector3(2.0, 0.1, 2.0), RED, "umbrella")
	return true


## Down on the lawn round `mid`: one after the other they jump out and run after the people there, then calm down to yoga and a rave.
func settle(mid: Vector3) -> void:
	var n := 0
	_lawn_t = 0.0
	for b in boars:
		if b.state != State.ABOARD:
			continue
		b.trick = "hunt"
		b.ring = Vector3(mid.x, n % Gags.CHASES.size(), mid.z)
		b.lag = Gags.HEELS + (n / Gags.CHASES.size()) * Gags.NEXT
		b.home = mid
		_hunt(b)
		b.t = -0.11 * n
		b.state = State.OUT
		b.from = b.xf
		n += 1


## Its place behind its human now.
func _hunt(b: Boar) -> void:
	var p := Gags.chase_at(int(b.ring.y), b.lag, _lawn_t)
	b.home = Vector3(b.ring.x + p.x, b.home.y, b.ring.z + p.z)
	b.home.y = ground_near.call(b.home.x, b.home.z, b.home.y)
	b.home_yaw = p.y


## Out of breath: it stays where it is and has a better idea, its face to the trailer.
func _calm(b: Boar, i: int) -> void:
	b.trick = "rave" if i % 2 == 0 else ("yoga" if b.kind == BoarModels.SOW else "fall")
	b.home = b.at
	b.home_yaw = atan2(b.at.x - b.ring.x, b.at.z - b.ring.z)
	b.t = 0.0


## Which groups have somebody at their trick.
func performing() -> Array[bool]:
	var out: Array[bool] = []
	out.resize(_groups.size())
	out.fill(false)
	for b in boars:
		out[b.group] = out[b.group] or b.state == State.ACT and b.trick != "stand"
	return out


## The middle of each group's loose ones: [[point, its index]]. The gags between the groups are left out: a surprise.
func groups_left() -> Array[Array]:
	var out: Array[Array] = []
	for g in _groups.size():
		if _groups[g].has("gag"):
			continue
		var sum := Vector3.ZERO
		var n := 0
		for b in boars:
			if b.group == g and b.state in [State.ACT, State.COME] and not b.sulks:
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
	_at = truck
	_lean(dt, truck, vel)
	if _way.is_empty() or _way[-1].distance_to(truck.origin) > CRUMB:
		_way.append(truck.origin)
		if _way.size() > CRUMBS:
			_way.pop_front()
			_way_from += 1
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
			State.FALL:
				_fall(b, dt)
			State.CHASE:
				_chase(b, dt)
			State.DRIFT:
				_drift(b, i, dt)
			State.OUT:
				_get_out(b, i, dt, truck)
	_scared = maxf(_scared - dt, 0.0)
	_lawn_t += dt
	_draw(dt)


## Stood up or nose down by `a` (radians), turned by `yaw`, rolled by `roll`: it pivots on its rump or its front feet,
## so neither sinks.
func _up(b: Boar, a: float, yaw: float, roll := 0.0, lift := 0.0) -> Transform3D:
	var turn := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, a)
	var h := (0.38 if a > 0.0 else -0.27) * sin(a) * b.size * b.share()
	return Transform3D(turn.scaled(Vector3.ONE * b.size), b.at + Vector3(0, h + lift, 0))


## The pile swings against the truck's push, like a tower on a spring.
func _lean(dt: float, truck: Transform3D, vel: Vector3) -> void:
	if dt <= 0.0:
		return
	var push := (vel - _vel).limit_length(20.0 * dt) / dt
	_vel = vel
	var side := truck.basis.orthonormalized().inverse() * push
	for step in 2:
		var h := minf(dt * 0.5, 0.03)
		_sway_v += (-Vector2(side.x, side.z) * 1.1 - _sway * SWAY_K - _sway_v * SWAY_D) * h
		_sway = (_sway + _sway_v * h).limit_length(SWAY_MOST)


## Where it is on its ring now, looking along it.
func _round(b: Boar, dt: float) -> void:
	var a := (_clock * b.haste - b.lag) / b.ring.y
	var p := Vector2(b.ring.x + cos(a) * b.ring.y, b.ring.z + sin(a) * b.ring.y)
	b.at = Vector3(p.x, ground_near.call(p.x, p.y, b.at.y), p.y)
	b.yaw = atan2(sin(a), -cos(a))
	if b.trick == "run":
		b.phase = BoarModels.step(b.phase, b.haste * dt, b.haste, b.size, b.kind)
		b.gait = BoarModels.gait(b.haste, b.size, b.kind)


func _act(b: Boar, i: int, dt: float) -> void:
	b.gait = 0.0
	b.graze = 0.0
	b.phase = BoarModels.idle(b.phase, dt)
	var young := b.kind == BoarModels.PIGLET
	# The beat, every other dancer against it.
	var s := sin(_clock * BEAT * PI + (PI if i % 2 == 1 else 0.0))
	match b.trick:
		"hunt":
			_hunt(b)
			b.at = b.home
			b.yaw = rotate_toward(b.yaw, b.home_yaw, TURN * dt)
			b.phase = BoarModels.step(b.phase, Gags.FLEE * dt, Gags.FLEE, b.size, b.kind)
			b.gait = BoarModels.gait(Gags.FLEE, b.size, b.kind)
			b.xf = _up(b, sin(_clock * 19.0 + i) * 0.06, b.yaw, 0.0, absf(sin(_clock * 9.5 + i * 0.35)) * 0.25)
			if _lawn_t > Gags.FLEE_S + 0.35:
				_calm(b, i)
		"dj":
			b.xf = _up(b, 0.95 + s * 0.1, b.home_yaw, s * 0.12, 0.3 + absf(s) * 0.12)
		"rave", "spin":
			var yaw := b.home_yaw + PI + (_clock * 5.0 if b.trick == "spin" else s * 0.35)
			b.xf = _up(b, 0.18 * s if young else 0.75 + s * 0.12, yaw, s * 0.22, absf(s) * (0.7 if young else 0.3))
		"yoga":
			_yoga(b, i, false)
		"fall":
			_yoga(b, i, true)
		"run":
			_round(b, dt)
			var hop := absf(sin(_clock * 9.5 + i * 0.35)) * 0.2
			b.xf = _up(b, sin(_clock * 19.0 + i) * 0.05, b.yaw + (sin(_clock * 7.0) * 0.2 if young else 0.0), 0.0, hop)
		"ride":
			_round(b, dt)
			var sway := sin(_clock * 3.4)
			b.xf = _up(b, 0.8 + sin(_clock * 6.0 + i) * 0.05, b.yaw + sway * 0.12, sway * 0.14 + 0.12, 0.42)
		"queue", "first":
			# In line, politely; the first one shakes its head once somebody has pushed in.
			var cross := _cross() if b.trick == "first" else 0.0
			b.xf = _up(b, absf(sin(_clock * 16.0)) * 0.14 * cross, b.home_yaw + sin(_clock * 3.0 + i * 1.7) * 0.12 - 0.9 * cross,
					0.0, absf(sin(_clock * (6.0 + 3.0 * cross) + i)) * (0.12 + 0.5 * cross))
		"cut":
			_cut_in(b, dt)
		"drag", "chase", "bull", "groom":
			_gag(b, dt)
		"sulk":
			# Sat down, its back to the road, shaking its head.
			b.xf = _up(b, 0.5, b.yaw + PI + 0.5 * sin(b.t * 5.0) * float(fposmod(b.t, 3.0) < 1.3))
		_:
			b.graze = 0.5 + 0.5 * sin(b.t * 1.3)
			b.xf = _up(b, 0.0, b.yaw)


## One of the gags between the groups (boar_gags.gd has the people).
func _gag(b: Boar, dt: float) -> void:
	var now := Gags.pose(b.trick, _clock, b.home_yaw, b.ring, b.haste)
	var mid := b.middle + (now["at"] as Vector3)
	b.at = Vector3(mid.x, ground_near.call(mid.x, mid.z, b.middle.y), mid.z)
	b.yaw = now["yaw"]
	var speed: float = now["speed"]
	if speed > 0.5:
		b.phase = BoarModels.step(b.phase, speed * dt, speed, b.size, b.kind)
		b.gait = BoarModels.gait(speed, b.size, b.kind)
	b.xf = _up(b, now["up"], b.yaw, 0.0, now["hop"])


## How cross the first of the queue is: 1 while the piglet stands before it.
func _cross() -> float:
	var t := fposmod(_clock, QUEUE_S)
	return smoothstep(2.4, 2.6, t) * (1.0 - smoothstep(3.8, 4.0, t))


## Past the whole queue to the counter, as if nobody stood there, and back for the next one.
func _cut_in(b: Boar, dt: float) -> void:
	var t := fposmod(_clock, QUEUE_S)
	var k := smoothstep(0.0, 2.3, t) - smoothstep(4.0, QUEUE_S, t)
	var walks := t < 2.3 or t > 4.0
	var ahead := Basis(Vector3.UP, b.home_yaw) * Vector3(0, 0, -8.2)
	b.at = Vector3(b.home.x + ahead.x * k, b.home.y, b.home.z + ahead.z * k)
	if walks:
		b.phase = BoarModels.step(b.phase, 3.6 * dt, 3.6, b.size, b.kind)
		b.gait = BoarModels.gait(3.6, b.size, b.kind)
	b.xf = _up(b, 0.0, b.home_yaw + (PI if t > 4.0 else 0.0), 0.0, absf(sin(_clock * 12.0)) * 0.14 if walks else 0.0)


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


## Head over heels to the ground, a bounce, then up on its feet and a shake.
func _fall(b: Boar, dt: float) -> void:
	b.gait = 1.5
	b.phase = fposmod(b.phase + 2.0 * dt, 1.0)
	b.graze = 0.0
	b.vel.y -= 16.0 * dt
	b.at += b.vel * dt
	var floor_y: float = ground_near.call(b.at.x, b.at.z, _at.origin.y)
	if b.at.y < floor_y:
		b.at.y = floor_y
		b.vel = Vector3(b.vel.x * 0.55, absf(b.vel.y) * 0.35, b.vel.z * 0.55)
	var k := clampf(b.t / FALL_S, 0.0, 1.0)
	var rolls := smoothstep(0.0, 0.72, k)
	b.yaw = atan2(-b.vel.x, -b.vel.z) if Vector2(b.vel.x, b.vel.z).length() > 0.5 else b.yaw
	var shake := sin(b.t * 46.0) * 0.3 * smoothstep(0.72, 0.78, k) * (1.0 - smoothstep(0.92, 1.0, k))
	var turn := Basis(Vector3.UP, b.yaw + shake) * Basis(Vector3.RIGHT, -TAU * 2.0 * rolls)
	# It turns about its belly, not its feet.
	var belly := 0.45 * b.size * b.share() * float(rolls < 1.0)
	b.xf = Transform3D(turn.scaled(Vector3.ONE * b.size), b.at + Vector3(0, belly, 0) - turn.y * belly)
	if k >= 1.0:
		b.state = State.CHASE
		b.t = 0.0
		b.from = b.xf


## After the trailer, offended, along the way it went.
func _chase(b: Boar, dt: float) -> void:
	b.crumb = maxi(b.crumb, _way_from)
	var move := CHASE * smoothstep(0.0, 0.5, b.t) * dt
	var left := move
	while left > 0.0 and b.crumb - _way_from < _way.size():
		var to := (_way[b.crumb - _way_from] - b.at) * Vector3(1, 0, 1)
		if to.length() > 0.05:
			b.yaw = rotate_toward(b.yaw, atan2(-to.x, -to.z), TURN * dt)
		var step := minf(left, to.length())
		b.at += to.normalized() * step
		left -= maxf(step, 0.01)
		if to.length() - step < 0.4:
			b.crumb += 1
	b.at.y = move_toward(b.at.y, ground_near.call(b.at.x, b.at.z, b.at.y), 8.0 * dt)
	b.phase = BoarModels.step(b.phase, move, CHASE, b.size, b.kind)
	b.gait = BoarModels.gait(CHASE, b.size, b.kind)
	b.xf = _up(b, sin(b.t * 17.0) * 0.08, b.yaw, 0.0, absf(sin(b.t * 10.0)) * 0.3)
	if b.t > CHASE_S:
		b.state = State.ACT
		b.trick = "sulk"
		b.sulks = true
		b.t = 0.0


## Down under its umbrella, swinging, legs running; on its feet it folds it and looks about.
func _drift(b: Boar, i: int, dt: float) -> void:
	b.vel = Vector3(b.vel.x * exp(-0.9 * dt), maxf(b.vel.y - 16.0 * dt, -SINK), b.vel.z * exp(-0.9 * dt))
	b.at += b.vel * dt
	b.gait = 1.2
	b.phase = fposmod(b.phase + 1.4 * dt, 1.0)
	var swing := sin(b.t * 2.6) * 0.3 * exp(-b.t * 0.15)
	var turn := Basis(Vector3.UP, b.yaw + b.t * 0.5) * Basis(Vector3.BACK, swing)
	var k := smoothstep(0.0, 0.3, b.t)
	b.xf = Transform3D(turn.scaled(Vector3.ONE * lerpf(b.from.basis.get_scale().x, b.size, k)), b.at)
	var floor_y := float(_roof.call(b.at.x, b.at.z, 0.5))
	if b.at.y <= floor_y:
		b.at.y = floor_y
		b.state = State.ACT
		b.trick = "stand"
		b.yaw += b.t * 0.5
		b.t = 0.0
		for th in _things:
			if th.on == i and th.what == "umbrella":
				th.xf = Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO)


## Its turn: over the boards in a jump, then off to its own place on the lawn.
func _get_out(b: Boar, i: int, dt: float, truck: Transform3D) -> void:
	if b.t < 0.0:
		b.xf = _seat(b, truck)
		b.from = b.xf
		return
	_hunt(b)
	var way := (b.home - truck.origin) * Vector3(1, 0, 1)
	b.graze = 0.0
	if b.t < OUT_S:
		var k := b.t / OUT_S
		var to := truck.origin + way.limit_length(4.2)
		to.y = b.home.y
		b.yaw = atan2(-way.x, -way.z)
		var turn := b.from.basis.get_rotation_quaternion().slerp(Quaternion(Vector3.UP, b.yaw), smoothstep(0.0, 0.8, k))
		var nose := Quaternion(Vector3.RIGHT, 0.7 * cos(k * PI))
		b.at = b.from.origin.lerp(to, k)
		b.gait = 2.5
		b.phase = fposmod(b.phase + 2.0 * dt, 1.0)
		b.xf = Transform3D(Basis(turn * nose).scaled(Vector3.ONE * lerpf(b.from.basis.get_scale().x, b.size, k)), b.at + Vector3(0, sin(k * PI) * 1.6, 0))
		if b.seat >= 0:
			_taken[b.seat] = false
			b.seat = -1
		return
	var left := (b.home - b.at) * Vector3(1, 0, 1)
	var move := minf(Gags.CATCH * dt, left.length())
	if left.length() > 0.1:
		b.yaw = rotate_toward(b.yaw, atan2(-left.x, -left.z), TURN * dt)
	b.at += left.normalized() * move
	b.at.y = ground_near.call(b.at.x, b.at.z, b.home.y)
	b.phase = BoarModels.step(b.phase, move, Gags.CATCH, b.size, b.kind)
	b.gait = BoarModels.gait(Gags.CATCH, b.size, b.kind)
	b.xf = _up(b, 0.0, b.yaw, 0.0, absf(sin(b.t * 11.0 + i)) * 0.3)
	if left.length() - move < 0.15:
		b.state = State.ACT


## Its place in the back now.
func _seat(b: Boar, truck: Transform3D) -> Transform3D:
	var s := seats[b.seat]
	# A young one on the pile is as large as those on the wheel boxes.
	var k := maxf(float(s["scale"]), 1.45 if b.kind == BoarModels.PIGLET else 0.0)
	var high := pow(float(s.get("layer", 0)), 1.35)
	var lean := Basis(Vector3.BACK, -_sway.x * high * 0.28) * Basis(Vector3.RIGHT, _sway.y * high * 0.28)
	return truck * Transform3D(lean * Basis(Vector3.UP, float(s["yaw"])).scaled(Vector3.ONE * k), (s["at"] as Vector3) + Vector3(_sway.x, 0, _sway.y) * high)


func _leap(b: Boar, truck: Transform3D) -> void:
	var k := clampf(b.t / (LEAP_S + b.far * VAULT_S), 0.0, 1.0)
	var to := _seat(b, truck)
	var turn := b.from.basis.get_rotation_quaternion().slerp(to.basis.get_rotation_quaternion(), smoothstep(0.1, 0.9, k))
	var nose := Quaternion(Vector3.RIGHT, 0.7 * cos(k * PI) * (1.0 - smoothstep(0.8, 1.0, k)))
	var size := lerpf(b.from.basis.get_scale().x, to.basis.get_scale().x, k)
	b.xf = Transform3D(Basis(turn * nose).scaled(Vector3.ONE * size), b.from.origin.lerp(to.origin, k) + Vector3(0, sin(k * PI) * (LEAP_H + b.far * VAULT_H), 0))
	b.at = b.xf.origin
	b.gait = 2.5
	b.phase = fposmod(b.phase + 0.03, 1.0)
	if k >= 1.0:
		b.state = State.ABOARD
		# Light and dark storeys, so the tower reads as one.
		b.tone = 0.1 if int(seats[b.seat].get("layer", 0)) % 2 == 0 else 0.95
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
	if _scared > 0.0:
		b.gait = 2.5
		b.phase = fposmod(b.phase + 2.4 * dt, 1.0)
	b.xf = _seat(b, truck) * Transform3D(own, Vector3(0, nod * (0.2 if b.kind == BoarModels.PIGLET else 0.05), 0))
	b.at = b.xf.origin


func _draw(dt: float) -> void:
	if _mm.instance_count != boars.size() or _boxes.instance_count != _things.size():
		_fit()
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
			if th.what == "bang":
				xf = xf.scaled_local(Vector3.ONE * maxf(_cross() if boars[th.on].state == State.ACT else 0.0, 0.001))
		elif th.what == "cone":
			xf = Transform3D(xf.basis.scaled_local(Vector3(beat, beat, 1.0)), xf.origin)
		elif th.what == "scooter":
			var rider := boars[th.rider]
			if rider.state == State.ACT:
				var way := Basis(Vector3.UP, rider.yaw + sin(_clock * 3.4) * 0.12) * Basis(Vector3.BACK, sin(_clock * 3.4) * 0.12 + 0.12)
				xf = Transform3D(way, rider.at) * xf
			else:
				# Left where they jumped off, on its side: as everywhere in Warsaw.
				th.what = ""
				th.xf = Transform3D(Basis(Vector3.UP, rider.yaw) * Basis(Vector3.BACK, 1.3), rider.from.origin * Vector3(1, 0, 1) + Vector3(0, rider.at.y + 0.42, 0)) * xf
				xf = th.xf
		elif th.what in ["piece", "cone_down"]:
			xf = _tumble(th, dt)
		elif th.what == "cup" and (th.vel.y > 0.0 or xf.origin.y > th.floor_y):
			th.vel.y -= 14.0 * dt
			th.xf = Transform3D(Basis(Vector3.RIGHT, 7.0 * dt) * xf.basis, xf.origin + th.vel * dt)
			th.xf.origin.y = maxf(th.xf.origin.y, th.floor_y)
			xf = th.xf
		box = box.expand(xf.origin)
		_boxes.set_instance_transform(i, xf)
	_boxes.custom_aabb = box.grow(3.0)


## A flying piece of a stall: it comes to lie on its nearest side, on the ground and not in it.
func _tumble(th: Thing, dt: float) -> Transform3D:
	if th.vel == Vector3.ZERO:
		return th.xf
	th.vel.y -= 14.0 * dt
	var turn := Basis(th.spin.normalized(), th.spin.length() * dt) if th.spin != Vector3.ZERO else Basis.IDENTITY
	th.xf = Transform3D(turn * th.xf.basis, th.xf.origin + th.vel * dt)
	var b := th.xf.basis
	if th.vel.y < 0.0 and th.xf.origin.y - (absf(b.x.y) + absf(b.y.y) + absf(b.z.y)) * 0.5 < th.floor_y:
		var up := 0
		for k in 3:
			if absf(b[k].normalized().y) > absf(b[up].normalized().y):
				up = k
		var was := b[up].normalized()
		var level := Basis(Quaternion(was, Vector3(0, signf(was.y), 0)))
		th.xf.basis = level * b
		th.xf.origin.y = th.floor_y + b[up].length() * 0.5
		th.vel = Vector3.ZERO
	return th.xf


# --- what they wear and use --------------------------------------------------------------------------

func _put(on: int, frame: Transform3D, at: Vector3, size: Vector3, colour: Color, what := "", tilt := Basis.IDENTITY) -> Thing:
	var th := Thing.new()
	th.on = on
	th.what = what
	th.xf = frame * Transform3D(tilt * Basis.from_scale(size), at)
	_things.append(th)
	_colours.append(colour)
	return th


func _dress(b: Boar, i: int, first: bool) -> void:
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
			if first:
				_booth(place)
				_brittle(b)
		"rave", "spin":
			var big := 1.0 / sqrt(k)
			_put(i, worn, Vector3(0, 0.66, -1.2), Vector3(0.3, 0.46, 0.3) * big, PAPER, "cup")
			_put(i, worn, Vector3(0, 0.66, -1.2), Vector3(0.33, 0.2, 0.33) * big, COFFEE, "cup")
			_put(i, worn, Vector3(0, 0.66 + 0.26 * big, -1.2), Vector3(0.36, 0.1, 0.36) * big, INK, "cup")
		"yoga", "fall", "run":
			var c := BANDS[i % BANDS.size()]
			# A sweatband that follows the head's cut corners, its knot and two ends behind the ear.
			var brow := worn if b.kind == BoarModels.SOW else Transform3D(Basis.from_scale(Vector3.ONE * 0.58), Vector3(0, -0.058, 0.024))
			_put(i, brow, Vector3(0, 1.045, -0.5), Vector3(0.36, 0.06, 0.15), c)
			for s: float in [-1.0, 1.0]:
				_put(i, brow, Vector3(0.245 * s, 0.965, -0.5), Vector3(0.2, 0.06, 0.15), c, "", Basis(Vector3.BACK, -0.785 * s))
				_put(i, brow, Vector3(0.32 * s, 0.8, -0.49), Vector3(0.05, 0.2, 0.15), c)
			_put(i, brow, Vector3(0.36, 0.86, -0.36), Vector3(0.1, 0.1, 0.12), c)
			_put(i, brow, Vector3(0.39, 0.74, -0.27), Vector3(0.05, 0.26, 0.1), c, "", Basis(Vector3.RIGHT, 0.6))
			if b.trick == "run":
				# A start number on each flank, turned up to whoever looks from above.
				for s: float in [-1.0, 1.0]:
					var lean := Basis(Vector3.BACK, 0.4 * s)
					_put(i, worn, Vector3(0.4 * s, 0.86, 0.1), Vector3(0.05, 0.44, 0.62), PAPER, "", lean)
					_put(i, worn, Vector3(0.425 * s, 0.87, 0.1), Vector3(0.05, 0.26, 0.12), INK, "", lean)
				return
			if not first:
				return
			var grown := b.kind == BoarModels.SOW
			var size := Vector3(1.7, 0.05, 3.3) if grown else Vector3(1.5, 0.05, 2.7)
			_put(-1, place, Vector3(0, 0.04, 0), size, MATS[(i + 1) % MATS.size()])
			_put(-1, place, Vector3(0, 0.045, 0), Vector3(size.x - 0.3, 0.05, size.z - 0.3), MATS[(i + 1) % MATS.size()].lightened(0.18))


		"drag":
			_put(i, worn, Vector3(0, 0.72, -0.42), Vector3(0.66, 0.62, 0.12), RED)
		"groom":
			# A top hat that sits straight once it stands up, and a bow tie.
			var hat := worn * Transform3D(Basis(Vector3.RIGHT, -0.82), Vector3(0, 1.0, -0.62))
			_put(i, hat, Vector3(0, 0.06, 0), Vector3(0.72, 0.07, 0.72), INK)
			_put(i, hat, Vector3(0, 0.34, 0), Vector3(0.46, 0.52, 0.46), INK)
			_put(i, hat, Vector3(0, 0.16, 0), Vector3(0.49, 0.12, 0.49), PINK)
			for s: float in [-1.0, 1.0]:
				_put(i, worn, Vector3(0.17 * s, 0.3, -0.62), Vector3(0.26, 0.2, 0.2), RED, "", Basis(Vector3.FORWARD, 0.3 * s))
		"ride":
			if b.kind == BoarModels.SOW:
				_scooter(i)
		"first":
			_put(i, worn, Vector3(0, 2.3, -0.5), Vector3(0.26, 0.75, 0.26), RED, "bang")
			_put(i, worn, Vector3(0, 1.72, -0.5), Vector3(0.26, 0.24, 0.26), RED, "bang")
			if first:
				_stall(place, str(_groups[b.group].get("word", "")))
				_brittle(b)


## A hired electric scooter, two up.
func _scooter(rider: int) -> void:
	for q: Array in [[Vector3(0, 0.26, 0.2), Vector3(0.36, 0.1, 2.6), INK], [Vector3(0, 0.3, 0.2), Vector3(0.46, 0.14, 2.3), MINT],
			[Vector3(0, 1.05, -1.1), Vector3(0.12, 1.6, 0.12), MINT], [Vector3(0, 1.85, -1.1), Vector3(1.1, 0.12, 0.12), INK],
			[Vector3(0, 0.22, -1.15), Vector3(0.14, 0.44, 0.44), INK], [Vector3(0, 0.22, 1.5), Vector3(0.14, 0.44, 0.44), INK]]:
		_put(-1, Transform3D.IDENTITY, q[0] + Vector3(0, 0, 0.35), q[1], q[2], "scooter").rider = rider


## The doughnut stall the queue stands for, with one doughnut nobody can miss from above.
func _stall(at: Transform3D, word: String) -> void:
	for k in 4:
		_put(-1, at, Vector3(-1.5 + k, 0.6, -3.4), Vector3(1.0, 1.2, 1.3), PAPER)
	# What it sells: a doughnut here has no hole, so the word says it and the ring is for the view from above.
	var wide := PixelFont.width(word) * 0.5
	for r: Rect2i in Models._text_rects(word):
		_put(-1, at, Vector3((r.position.x + r.size.x * 0.5 - wide) * STALL_PX, 1.08 - (r.position.y + r.size.y * 0.5) * STALL_PX, -2.74),
				Vector3(r.size.x * STALL_PX, r.size.y * STALL_PX, 0.03), LETTERS)
	_put(-1, at, Vector3(0, 1.25, -3.3), Vector3(4.2, 0.1, 1.6), WOOD)
	for s: float in [-1.0, 1.0]:
		_put(-1, at, Vector3(1.9 * s, 1.9, -3.9), Vector3(0.12, 1.3, 0.12), GREY)
	for k in 6:
		_put(-1, at, Vector3(-1.75 + k * 0.7, 2.6, -3.7), Vector3(0.7, 0.1, 1.5), PINK if k % 2 == 0 else PAPER, "", Basis(Vector3.RIGHT, 0.3))
		_put(-1, at, Vector3(-1.5 + k * 0.6, 1.38, -2.95), Vector3(0.4, 0.16, 0.4), GLAZE if k % 2 == 0 else PINK)
	for k in 8:
		var a := TAU * k / 8.0
		_put(-1, at, Vector3(cos(a) * 0.75, 3.75 + sin(a) * 0.75, -3.9), Vector3(0.66, 0.5, 0.5), PINK if k in [1, 2, 3] else GLAZE, "", Basis(Vector3.BACK, a + PI * 0.5))


## What stands on the ground and belongs to nobody yet is group `b.group`'s: it flies when the truck comes through.
func _brittle(b: Boar) -> void:
	for th in _things:
		if th.on < 0 and th.rider < 0 and th.set_of < 0 and th.what in ["", "cone"] and th.xf.origin.distance_to(b.home) < 9.0:
			th.breaks = true
			th.set_of = b.group
			th.stood = th.xf
			th.floor_y = b.home.y


## The truck at `at`, `v` fast: what stands in its way flies off.
func crash(at: Vector3, v: Vector3) -> void:
	if Vector2(v.x, v.z).length() < 3.0:
		return
	var hit := -1
	for i in _things.size():
		var th := _things[i]
		var off := Vector2(th.xf.origin.x - at.x, th.xf.origin.z - at.z)
		if not th.breaks or off.length() > 2.6 or absf(th.floor_y - at.y) > 2.5:
			continue
		hit = th.set_of
		break
	if hit < 0:
		return
	# All of it goes at once, every piece its own way.
	for i in _things.size():
		var th := _things[i]
		if th.set_of != hit or not th.breaks:
			continue
		th.breaks = false
		th.what = "cone_down" if th.what == "cone" else "piece"
		var out := Vector2(th.xf.origin.x - at.x, th.xf.origin.z - at.z).normalized() * 2.5
		var way := fposmod(i * 0.618, 1.0)
		th.vel = Vector3(v.x * (0.35 + 0.5 * way) + out.x, 3.0 + 4.5 * fposmod(i * 0.37, 1.0), v.z * (0.35 + 0.5 * way) + out.y)
		th.spin = Vector3(sin(i * 1.9), 0.4 * sin(i * 0.7), cos(i * 1.9)) * (4.0 + 7.0 * way)
	smashed.emit(at)


## The DJ's table (in front of it), two decks, two loudspeakers, coffee to take away.
func _booth(at: Transform3D) -> void:
	_table = at * Vector3(0, 0, -1.5)
	_put(-1, at, Vector3(0, 0.55, -1.5), Vector3(3.3, 1.1, 0.95), Color("#2b2f36"))
	_put(-1, at, Vector3(0, 1.14, -1.5), Vector3(3.5, 0.09, 1.1), WOOD)
	# The coffee, big enough for the view from above.
	_put(-1, at, Vector3(2.55, 3.12, -1.5), Vector3(0.74, 1.04, 0.74), PAPER)
	_put(-1, at, Vector3(2.55, 3.1, -1.5), Vector3(0.8, 0.36, 0.8), COFFEE)
	_put(-1, at, Vector3(2.55, 3.69, -1.5), Vector3(0.88, 0.16, 0.88), INK)
	_put(-1, at, Vector3(2.55, 3.83, -1.5), Vector3(0.6, 0.14, 0.6), INK)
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
