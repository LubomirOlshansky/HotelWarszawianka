extends Node3D
## What the player drives past between the groups of the boar round-up (F 2026-12-26: "something funny should happen by the
## Palace while we drive between"; boar_rush.gd): a boar that drags its owner on a leash, a city guard who chases a boar
## until it chases him, a boar that charges at a man with a red cloth, and a boar in the groom's place in a wedding photo.
##
## Each is a group of the data with "gag": its boar is one of the herd's (boar_herd.gd asks `pose` where it is), so it can
## be called and caught like any other. Here are only the people and what they hold: boxes, built anew every frame, one draw.
## They never stand in the way (they jump aside for the car), and once their boar has left they are glad about it.

## `what` ("ole", "flash", "flip") happens at `at`.
signal happened(what: String, at: Vector3)

const TRICKS: Array[String] = ["drag", "chase", "bull", "groom"]
## People are drawn this much over life size, as the boars are, and only this near (m).
const SIZE := 1.35
const SEEN := 110.0
const MOST := 128

## The leash (m), and one round of the owner's: on his belly, up on his heels like a water-skier, down again (s).
const LEASH := 4.2
const DRAG_S := 7.0
## The guard's: there and back in twice so long (s), so many metres each way, and how far he is behind the boar (m).
const CHASE_S := 4.0
const CHASE_M := 17.0
const CHASE_GAP := 3.6
## The bull's: one charge with its run-up (s), and how far to either side of the man it stops (m).
const BULL_S := 3.4
const BULL_M := 8.5
## The photographer's flash comes every so often (s).
const FLASH_S := 1.9
## This far from the car's middle they are out of its way (m); they jump so fast (m/s), so long before it is there (s).
const CLEAR := 2.7
const JUMP := 13.0
const NOTICE := 0.5

## On the lawn the people run and the boars run after them (F 2026-12-27), one behind the other, round the trailer: each chase's ring
## (m), which way round, and the angle where its human stands before. They run for FLEE_S at FLEE (m/s), then all calm down.
const CHASES: Array[Vector3] = [Vector3(8.5, 1, -1.3), Vector3(13.0, -1, -0.6), Vector3(8.5, 1, 0.8), Vector3(13.0, -1, -2.7),
		Vector3(8.5, 1, 2.9), Vector3(13.0, -1, 1.5)]
const FLEE := 5.6
const FLEE_S := 5.6
## The first boar behind its human, and the next behind it (m); how fast one catches up with its place (m/s).
const HEELS := 2.7
const NEXT := 1.9
const CATCH := 11.0

const SKIN := Color("#e8b48c")
const HAIR := Color("#4a3426")
const INK := Color("#23262c")
const WHITE := Color("#f7f4ec")
const RED := Color("#d8332f")
const GOLD := Color("#e6b23a")
const VEST := Color("#d6ea3c")
const NAVY := Color("#26385c")
const JEANS := Color("#4a6c9b")
const HOODIE := Color("#f08a3c")
const GREY := Color("#8a9099")
const ROSE := Color("#ef6f9a")

class Gag:
	var trick := ""
	var group := -1
	var at := Vector3.ZERO
	var yaw := 0.0
	var ring := Vector3.ZERO
	var haste := 0.0
	## The herd's clock while its boar is here, and where that stood when it left; how long ago that was (s, 0: it is here).
	var clock := 0.0
	var gone := 0.0
	## How far the car made each of its people jump.
	var aside: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	## Where they stand now.
	var feet: Array[Vector3] = [Vector3.INF, Vector3.INF, Vector3.INF]


var gags: Array[Gag] = []
## Two groups of three who watch the lawn, none while nobody has landed there.
var _lawn: Array[Gag] = []
var _shot := 0.0
var _flees := false
var _ground: Callable

var _boxes: MultiMesh
var _n := 0
var _g: Gag
var _who := 0
var _cars: Array[Vector3] = []
var _vel := Vector3.ZERO
var _dt := 0.0


func setup(groups: Array, ground: Callable) -> void:
	gags.clear()
	for i in groups.size():
		var d: Dictionary = groups[i]
		if not d.has("gag"):
			continue
		var g := Gag.new()
		g.trick = str(d["gag"])
		g.group = i
		g.at = Vector3(d["at"][0], ground.call(d["at"][0], d["at"][1]), d["at"][1])
		g.yaw = atan2(d["at"][0] - d["toward"][0], d["at"][1] - d["toward"][1])
		if d.has("ring"):
			g.ring = Vector3(g.at.x, d["ring"][0], g.at.z)
			g.haste = d["ring"][1]
		gags.append(g)
	if _boxes != null:
		return
	_boxes = MultiMesh.new()
	_boxes.transform_format = MultiMesh.TRANSFORM_3D
	_boxes.use_colors = true
	_boxes.mesh = BoxMesh.new()
	_boxes.instance_count = MOST
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.9
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _boxes
	mi.material_override = mat
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)


# --- where their boars are ---------------------------------------------------------------------------

## The boar of a gag at `clock`: {"at" (from the group's middle, m), "yaw", "speed" (m/s), "up" (stood up, radians), "hop" (m)}.
static func pose(trick: String, clock: float, yaw: float, ring: Vector3, haste: float) -> Dictionary:
	match trick:
		"drag":
			return _on_ring(clock * haste, ring.y, 1.0).merged({"speed": haste, "up": 0.0, "hop": absf(sin(clock * 11.0)) * 0.3})
		"chase":
			var way := sin(PI * clock / CHASE_S)
			return _on_ring(_to_and_fro(clock), ring.y, way).merged({"speed": absf(way) * CHASE_M * 0.5 * PI / CHASE_S, "up": 0.0, "hop": absf(sin(clock * 12.0)) * 0.3 * absf(way)})
		"bull":
			var t := fposmod(clock, BULL_S) / BULL_S
			var dir := 1.0 if int(floorf(clock / BULL_S)) % 2 == 0 else -1.0
			var run := smoothstep(0.32, 0.8, t)
			var about := smoothstep(0.86, 1.0, t)
			# It scrapes the ground, runs, and turns round.
			var paws := 1.0 - smoothstep(0.28, 0.34, t)
			return {"at": Basis(Vector3.UP, yaw) * Vector3(0, 0, BULL_M * dir * (1.0 - 2.0 * run)), "yaw": yaw + (0.0 if dir > 0.0 else PI) + PI * about,
					"speed": 12.0 if t > 0.32 and t < 0.8 else 0.0, "up": -0.22 * paws * absf(sin(clock * 9.0)), "hop": absf(sin(clock * 14.0)) * 0.25 * float(run > 0.0 and run < 1.0)}
		_:
			# The groom: upright beside the bride, proud, a little taller for every picture.
			return {"at": Basis(Vector3.UP, yaw) * Vector3(0.75, 0, 0), "yaw": yaw, "speed": 0.0, "up": 0.82, "hop": 0.12 * maxf(sin(TAU * clock / FLASH_S), 0.0)}


static func _to_and_fro(clock: float) -> float:
	return CHASE_M * 0.5 * (1.0 - cos(PI * clock / CHASE_S))


## `m` metres along the ring, looking the way it goes (`way` below 0: back).
static func _on_ring(m: float, r: float, way: float) -> Dictionary:
	var a := m / r
	return {"at": Vector3(cos(a) * r, 0, sin(a) * r), "yaw": atan2(sin(a), -cos(a)) + PI * (1.0 - smoothstep(-0.25, 0.25, way))}


# --- the people --------------------------------------------------------------------------------------

## After the herd's own frame. `here`: which groups still have their boar at its trick; `cars`: what people jump
## away from (the car first), driving at `vel`.
func tick(dt: float, clock: float, here: Array[bool], cars: Array[Vector3], vel := Vector3.ZERO) -> void:
	_n = 0
	_dt = dt
	_cars = cars
	_vel = vel
	for g in gags:
		_g = g
		var was := g.clock
		if here[g.group]:
			g.clock = clock
			g.gone = 0.0
		else:
			g.gone += dt
		if not cars.is_empty() and cars[0].distance_to(g.at) > SEEN:
			continue
		_tell(g, was)
		match g.trick:
			"drag":
				_owner(g)
			"chase":
				_guard(g)
			"bull":
				_bullfighter(g)
			"groom":
				_wedding(g)
	for i in _lawn.size():
		_g = _lawn[i]
		_g.clock += dt * float(_flees)
		_watchers(_g, i * 3)
	if _flees and not _lawn.is_empty():
		_shot -= dt
		if _shot <= 0.0:
			_shot = 0.9
			happened.emit("film", _lawn[0].at)
	_boxes.visible_instance_count = _n
	if _n > 0:
		var box := AABB(_boxes.get_instance_transform(0).origin, Vector3.ZERO)
		for i in range(1, _n):
			box = box.expand(_boxes.get_instance_transform(i).origin)
		_boxes.custom_aabb = box.grow(2.0)


func _tell(g: Gag, was: float) -> void:
	if g.gone > 0.0 or g.clock <= was:
		return
	var each: Array = {"bull": ["ole", BULL_S, 0.56], "groom": ["flash", FLASH_S, 0.0], "chase": ["flip", CHASE_S, 0.0]}.get(g.trick, [])
	if not each.is_empty() and floorf(g.clock / each[1] - each[2]) > floorf(was / each[1] - each[2]):
		happened.emit(each[0], g.at)


## The boar has the leash and its owner has the other end: on his belly, then on his heels, then on his belly again.
func _owner(g: Gag) -> void:
	_who = 0
	var look := {"top": HOODIE, "legs": JEANS, "hair": HAIR}
	var a := (g.clock * g.haste - LEASH) / g.ring.y
	var at := g.at + Vector3(cos(a), 0, sin(a)) * g.ring.y
	if g.gone > 0.0:
		_glad(g, at, atan2(sin(a), -cos(a)), look)
		return
	var boar := pose("drag", g.clock, g.yaw, g.ring, g.haste)
	var to: Vector3 = g.at + boar["at"] - at
	var t := fposmod(g.clock, DRAG_S)
	var up := smoothstep(3.2, 3.7, t) * (1.0 - smoothstep(6.5, 6.9, t))
	var yaw := atan2(-to.x, -to.z) + sin(g.clock * 5.0) * 0.18 * (1.0 - up)
	var p := _stand(at, yaw, lerpf(-PI * 0.5, 0.5, up), lerpf(0.24 + absf(sin(g.clock * 13.0)) * 0.22, 0.05, up))
	var kick := sin(g.clock * 17.0) * 0.5 * (1.0 - up)
	_person(p, look, Vector2(lerpf(PI, 1.9, up), 0.1), Vector2(lerpf(PI, 1.9, up), 0.1), kick + 0.2 * up, -kick + 0.2 * up)
	_line(p * Vector3(0, lerpf(2.0, 1.35, up), lerpf(0.0, -0.7, up)), g.at + boar["at"] + Vector3(0, 1.0 + float(boar["hop"]), 0), 0.09, RED)


## A city guard with a net runs after a boar. Then the boar turns round.
func _guard(g: Gag) -> void:
	_who = 0
	var look := {"top": VEST, "legs": NAVY, "hair": NAVY, "cap": NAVY}
	var way := sin(PI * g.clock / CHASE_S)
	var on := _on_ring(_to_and_fro(g.clock) - CHASE_GAP, g.ring.y, way)
	if g.gone > 0.0:
		_glad(g, g.at + on["at"], on["yaw"], look)
		return
	var hunts := smoothstep(-0.15, 0.15, way)
	var step := sin(g.clock * 15.0) * minf(absf(way) * 1.6, 1.0)
	var p := _stand(g.at + on["at"], on["yaw"], -0.22 * absf(way), absf(step) * 0.12)
	# After it the net is in front of him; from it, his arms are in the air.
	var wave := sin(g.clock * 19.0) * 0.5
	var arm := Vector2(lerpf(2.8, 1.5, hunts), lerpf(0.5 + wave, 0.1, hunts))
	_person(p, look, arm, Vector2(lerpf(2.8, 1.4, hunts), lerpf(0.5 - wave, 0.1, hunts)), step, -step)
	var net := p * Transform3D(Basis(Vector3.RIGHT, lerpf(0.7, -1.15, hunts)), Vector3(0.36, lerpf(1.9, 1.3, hunts), lerpf(0.0, -0.6, hunts)))
	_box(net, Vector3(0, 0.55, 0), Vector3(0.07, 1.5, 0.07), GREY)
	_box(net, Vector3(0, 1.55, 0), Vector3(0.85, 0.85, 0.1), WHITE)
	_box(net, Vector3(0, 1.55, 0.02), Vector3(0.6, 0.6, 0.14), GREY)


## Olé: the boar means the red cloth, the man steps out of its way at the last moment and bows.
func _bullfighter(g: Gag) -> void:
	_who = 0
	var look := {"top": GOLD, "legs": INK, "hair": INK, "cap": INK}
	if g.gone > 0.0:
		_glad(g, g.at, g.yaw, look)
		return
	var boar := pose("bull", g.clock, g.yaw, g.ring, g.haste)
	var t := fposmod(g.clock, BULL_S) / BULL_S
	var aside := smoothstep(0.42, 0.54, t) * (1.0 - smoothstep(0.9, 1.0, t))
	var bow := smoothstep(0.68, 0.76, t) * (1.0 - smoothstep(0.88, 0.96, t))
	var right := Basis(Vector3.UP, g.yaw).x
	var to: Vector3 = boar["at"] - right * 1.7
	var p := _stand(g.at + right * lerpf(0.9, 1.7, aside), atan2(-to.x, -to.z), 0.12 * aside - 0.95 * bow, 0.0)
	_person(p, look, Vector2(1.3, 0.35), Vector2(0.4 + 2.2 * bow, 0.9), 0.0, 0.0)
	# The cloth hangs where the man no longer is.
	var hand := g.at + g.aside[0] - right * 0.1 + Vector3(0, 1.0 + 0.9 * aside, 0)
	var swing := Basis(Vector3.UP, g.yaw) * Basis(Vector3.RIGHT, sin(g.clock * 8.0) * 0.18 + 1.0 * aside * sin(t * TAU * 2.0))
	_box(Transform3D(swing, hand), Vector3.ZERO, Vector3(1.5, 1.45, 0.1), RED)
	_box(Transform3D(swing, hand), Vector3(0, 0.76, 0), Vector3(1.7, 0.08, 0.14), GOLD)


## The bride, a photographer who has noticed nothing, and the groom, who has.
func _wedding(g: Gag) -> void:
	var facing := Basis(Vector3.UP, g.yaw)
	var here := g.gone <= 0.0
	_who = 0
	var bride := _stand(g.at + facing * Vector3(-0.75, 0, 0), g.yaw, 0.0, 0.0)
	_person(bride, {"top": WHITE, "legs": WHITE, "hair": GOLD}, Vector2(0.9, 0.0), Vector2(0.9, 0.0), 0.0, 0.0)
	_box(bride, Vector3(0, 0.4, 0.04), Vector3(1.0, 0.8, 0.95), WHITE)
	_box(bride, Vector3(0, 0.75, 0.02), Vector3(0.72, 0.4, 0.62), WHITE)
	_box(bride, Vector3(0, 1.35, 0.27), Vector3(0.62, 1.15, 0.08), WHITE)
	_box(bride, Vector3(0, 1.08, -0.42), Vector3(0.34, 0.3, 0.3), ROSE)
	_who = 1
	var groom := {"top": INK, "legs": INK, "hair": HAIR}
	if here:
		# His place is taken.
		var hop := absf(sin(g.clock * 9.0))
		var wave := sin(g.clock * 18.0) * 0.45
		_person(_stand(g.at + facing * Vector3(3.3, 0, -0.8), g.yaw + 1.35, 0.0, hop * 0.4), groom, Vector2(2.7, 0.5 + wave), Vector2(2.7, 0.5 - wave), 0.0, 0.0)
	else:
		var in_place := smoothstep(0.4, 1.6, g.gone)
		var step := sin(g.gone * 15.0) * float(in_place > 0.0 and in_place < 1.0)
		_person(_stand(g.at + facing * Vector3(3.3, 0, -0.8).lerp(Vector3(0.2, 0, 0), in_place), g.yaw + (1.35 if in_place < 1.0 else 0.0), 0.0, 0.0), groom,
				Vector2(0.2, 0.1), Vector2(0.2, 0.1), step, -step)
	_who = 2
	var p := _stand(g.at + facing * Vector3(0, 0, -5.6), g.yaw + PI, -0.2, 0.0)
	_person(p, {"top": RED, "legs": JEANS, "hair": HAIR}, Vector2(1.6, -0.2), Vector2(1.6, -0.2), 0.5, -0.4)
	_box(p, Vector3(0, 1.62, -0.45), Vector3(0.36, 0.28, 0.3), INK)
	var since := fposmod(g.clock + g.gone, FLASH_S)
	if since < 0.12:
		_box(p, Vector3(0, 1.75, -0.75), Vector3.ONE * 1.1, WHITE)


## Where the human of chase `k` is `t` s after the landing, or who runs `back` m behind: x and z from the trailer, y the yaw.
static func chase_at(k: int, back: float, t: float) -> Vector3:
	var c := CHASES[k]
	# First straight away from the trailer, then round it.
	var r := c.x - 2.5 * (1.0 - smoothstep(0.0, 0.9, t))
	var a := c.z + c.y * (FLEE * clampf(t - 0.35, 0.0, FLEE_S) - back) / c.x
	return Vector3(cos(a) * r, atan2(sin(a), -cos(a)) + (PI if c.y < 0.0 else 0.0), sin(a) * r)


## People on the lawn at `mid`, who look up at the helicopter until `flee`; INF: they go home.
func watch(mid: Vector3, ground: Callable) -> void:
	_lawn.clear()
	_ground = ground
	_flees = false
	if mid == Vector3.INF:
		return
	_shot = FLEE_S + 1.6
	for i in 2:
		var g := Gag.new()
		g.at = mid
		_lawn.append(g)


## The boars are out: run.
func flee() -> void:
	_flees = true


## Run from the boars, both arms in the air, round and round (boar_herd.gd `chase_at`); then bent double for breath, then the
## phones come out. One of them does yoga along.
func _watchers(g: Gag, from: int) -> void:
	for k in 3:
		_who = k
		var i := from + k
		var t := g.clock
		var place := chase_at(i, 0.0, t)
		var at := Vector3(g.at.x + place.x, g.at.y, g.at.z + place.z)
		at.y = _ground.call(at.x, at.z)
		var runs := smoothstep(0.1, 0.4, t) * (1.0 - smoothstep(FLEE_S + 0.2, FLEE_S + 0.5, t))
		var tired := smoothstep(FLEE_S + 0.3, FLEE_S + 0.6, t) * (1.0 - smoothstep(FLEE_S + 1.2, FLEE_S + 1.5, t))
		var films := smoothstep(FLEE_S + 1.3, FLEE_S + 1.7, t)
		var step := sin(t * 17.0 + i) * 0.85 * runs
		var yaw := lerp_angle(atan2(place.x, place.z), place.y, runs)
		var p := _stand(at, yaw, -0.6 * tired - 0.12 * runs, absf(sin(t * 17.0 + i)) * 0.18 * runs)
		var look := {"top": [HOODIE, ROSE, NAVY, GOLD, WHITE, VEST][i], "legs": [JEANS, INK, GREY, JEANS, NAVY, INK][i], "hair": [HAIR, INK, GOLD, HAIR, INK, HAIR][i]}
		var wave := sin(t * 21.0 + i) * 0.45 * runs
		var up := 2.75 * runs + 0.8 * tired
		if i == 2:
			var sway := sin(t * 2.0) * 0.12
			_person(p, look, Vector2(up + 3.05 * films, 0.2 * runs + sway + wave), Vector2(up + 3.05 * films, 0.2 * runs - sway - wave), step, -step + 0.9 * films)
			continue
		# The one with the hand over the eyes looks up at what is coming.
		var looks := 2.3 * float(i % 2 == 0) * (1.0 - smoothstep(0.0, 0.3, t))
		_person(p, look, Vector2(up + 1.75 * films + looks, 0.2 * runs + wave), Vector2(up + 1.6 * films, 0.2 * runs - wave), step, -step)
		if films > 0.0:
			_box(p, Vector3(-0.3, 1.62, -0.66), Vector3(0.3, 0.46, 0.07) * films, INK)
			_box(p, Vector3(-0.3, 1.62, -0.7), Vector3(0.12, 0.12, 0.05) * films, WHITE)


## The boar is gone: up on their feet, both arms in the air, then they look after it.
func _glad(g: Gag, at: Vector3, yaw: float, look: Dictionary) -> void:
	var up := smoothstep(0.2, 0.7, g.gone)
	var joy := up * (1.0 - smoothstep(3.6, 4.2, g.gone))
	var lies := (1.0 - up) if g.trick == "drag" else 0.0
	var hop := absf(sin(g.gone * 9.0)) * 0.45 * joy
	var wave := sin(g.gone * 16.0) * 0.3 * joy
	_person(_stand(at, yaw, -PI * 0.5 * lies, 0.24 * lies + hop), look, Vector2(2.8 * joy, 0.15 + wave), Vector2(2.8 * joy, 0.15 - wave), 0.0, 0.0)


# --- boxes -------------------------------------------------------------------------------------------

## A person's feet at `at`, tilted by `a` (above 0: back), or beside it if a car comes.
func _stand(at: Vector3, yaw: float, a: float, lift: float) -> Transform3D:
	var off := _g.aside[_who]
	var want := Vector3.ZERO
	var v := _vel * Vector3(1, 0, 1)
	for c in _cars:
		if absf(at.y - c.y) > 3.0:
			continue
		var from := (at + off - c) * Vector3(1, 0, 1)
		if v.length() < 2.0:
			if from.length() < CLEAR:
				want = off + from.normalized() * (CLEAR - from.length())
			continue
		# Out of its way to the side they are on, before it is there.
		var ahead := from.dot(v.normalized())
		var side := v.normalized().cross(Vector3.UP)
		if ahead > -CLEAR and ahead < CLEAR + v.length() * NOTICE and absf(from.dot(side)) < CLEAR + 0.1:
			want = side * ((CLEAR if from.dot(side) >= 0.0 else -CLEAR) - (at - c).dot(side))
	var moved := off
	off = off.move_toward(want, (JUMP if want != Vector3.ZERO else 2.0) * _dt)
	_g.aside[_who] = off
	_g.feet[_who] = at + off
	var hop := 0.6 * float(want != Vector3.ZERO and moved.distance_to(off) > 0.02)
	return Transform3D((Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, a)).scaled(Vector3.ONE * SIZE), at + off + Vector3(0, lift + hop, 0))


## `look`: "top", "legs", "hair" and maybe "cap" (colours). An arm: how far forward and up (0 hangs, PI straight up) and out
## (radians); a leg: forward.
func _person(p: Transform3D, look: Dictionary, left: Vector2, right: Vector2, leg_l: float, leg_r: float) -> void:
	_box(p, Vector3(0, 1.14, 0), Vector3(0.5, 0.62, 0.3), look["top"])
	_box(p, Vector3(0, 1.64, 0), Vector3(0.32, 0.34, 0.32), SKIN)
	_box(p, Vector3(0, 1.82, 0.03), Vector3(0.38, 0.14, 0.38), look["hair"])
	if look.has("cap"):
		_box(p, Vector3(0, 1.79, -0.24), Vector3(0.36, 0.05, 0.22), look["cap"])
	for s: float in [-1.0, 1.0]:
		var arm := left if s < 0.0 else right
		var at_arm := p * Transform3D(Basis(Vector3.BACK, arm.y * s) * Basis(Vector3.RIGHT, arm.x), Vector3(0.33 * s, 1.38, 0))
		_box(at_arm, Vector3(0, -0.26, 0), Vector3(0.16, 0.5, 0.17), look["top"])
		_box(at_arm, Vector3(0, -0.58, 0), Vector3(0.15, 0.16, 0.16), SKIN)
		var leg := p * Transform3D(Basis(Vector3.RIGHT, leg_l if s < 0.0 else leg_r), Vector3(0.13 * s, 0.86, 0))
		_box(leg, Vector3(0, -0.4, 0), Vector3(0.2, 0.8, 0.22), look["legs"])


## A taut line of `wide` metres.
func _line(from: Vector3, to: Vector3, wide: float, colour: Color) -> void:
	var way := to - from
	if way.length() < 0.1:
		return
	_box(Transform3D(Basis.looking_at(way.normalized(), Vector3.UP), (from + to) * 0.5), Vector3.ZERO, Vector3(wide, wide, way.length()), colour)


func _box(frame: Transform3D, at: Vector3, size: Vector3, colour: Color) -> void:
	if _n >= MOST:
		return
	_boxes.set_instance_transform(_n, frame * Transform3D(Basis.from_scale(size), at))
	_boxes.set_instance_color(_n, colour)
	_n += 1
