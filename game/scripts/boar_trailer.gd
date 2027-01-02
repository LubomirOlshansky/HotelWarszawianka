extends Node3D
## The zoo's little open trailer of the boar round-up, behind the player's own car (F 2026-12-26: "a trailer on the car
## that the boars jump into, not a truck"; boar_rush.gd). Faded blue, planks, "ZOO" on its tailgate for the view from
## behind, no badge. One draw.
##
## It hangs on the car's tail: `tick` drags its axle after the hitch, so it cuts a bend as a real one does. It never folds
## past FOLD, and backing up straightens it, so a beginner can't jackknife. It has no body of its own: what it would run
## into pushes its axle aside, and what can't be got round it goes through, so it never holds the car. `join` rolls it up to
## the hitch by itself (`joined`). `seats` are its places, in its own frame (front -Z, the coupling at NOSE).
## Another job's trailer is this one with its own mesh (`new(mesh)`) and measures (`nose` to `box_at`), set before `stand`.

signal joined

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const BLUE := Color("#6f9dbb")
const BLUE_DARK := Color("#4d7894")
const LETTERS := Color("#1f3a52")
const CREAM := Color("#efe6cf")
const FRAME := Color("#2c3036")
const PLANK := Color("#b08a5a")
const PLANK_DARK := Color("#8f6d45")
const CHROME := Color("#c9ccd0")
const TYRE := Color("#2a2a2e")
const LAMP := Color("#d8463c")

## The floor of the back and the top of its boards (m).
const FLOOR := 0.84
const BOARD := 1.36
const WORD := "ZOO"
const TAIL_PX := 0.07

## The zoo's own measures. The coupling and the axle along the trailer (m), how far behind the car's tail it hooks on, and
## that tail if the car has no body to measure.
const NOSE := -2.75
const AXLE := 1.05
const GAP := 0.12
const TAIL := 2.0
## The flat tread of the ten-sided tyre sits on the ground.
const TYRE_RADIUS := 0.4
const TYRE_SIDES := 10
const HUB_HEIGHT := TYRE_RADIUS * cos(PI / TYRE_SIDES)
## The most it turns against the car (radians), and how fast backing up straightens it (1/s).
const FOLD := 1.05
const STRAIGHTEN := 3.0
## A car that went so far in one frame was put somewhere: the trailer stands straight behind it (m).
const JUMP := 6.0
## `join`: it stands so far back and takes so long (m, s).
const ROLL_M := 3.6
const ROLL_S := 0.8
## What it goes round: its box and the box's middle along it (m), and how fast it is pushed aside (m/s).
const BOX := Vector3(1.8, 0.9, 3.3)
const BOX_AT := 0.8
const ASIDE := 9.0
## A landing: how deep the springs go for one unit of `dip` (m), how they come back (1/s², 1/s).
const SPRING := 190.0
const DAMP := 11.0

## The eight in the back: {"at", "yaw" (0: looks ahead), "young": who it is for, "scale": of that animal}. The grown ones
## stand crossways with their heads over the boards, the young ones on the boxes beside their rumps.
const SEATS: Array[Dictionary] = [
	{"at": Vector3(0.12, FLOOR, -0.45), "yaw": PI * 0.5, "young": false, "scale": 1.12},
	{"at": Vector3(-0.12, FLOOR, 0.35), "yaw": -PI * 0.5, "young": false, "scale": 1.12},
	{"at": Vector3(0.12, FLOOR, 1.15), "yaw": PI * 0.5, "young": false, "scale": 1.12},
	{"at": Vector3(-0.12, FLOOR, 1.95), "yaw": -PI * 0.5, "young": false, "scale": 1.12},
	{"at": Vector3(0.45, FLOOR + 0.35, 1.15), "yaw": -PI * 0.5, "young": true, "scale": 1.45},
	{"at": Vector3(-0.45, FLOOR + 0.35, 0.35), "yaw": PI * 0.5, "young": true, "scale": 1.45},
	{"at": Vector3(-0.45, FLOOR + 0.35, 1.95), "yaw": PI * 0.5, "young": true, "scale": 1.45},
	{"at": Vector3(0.45, FLOOR + 0.35, -0.45), "yaw": -PI * 0.5, "young": true, "scale": 1.45},
]
## Over them they stand on one another's backs: so many in each layer, and each layer so much further back, or the pile
## would hide the car from the view behind it.
const PILE: Array[int] = [6, 5, 5]
const LAYER_H := 0.86
const LAYER_BACK := 0.2

static var _mesh: ArrayMesh

## This trailer's measures; `hitch`: the coupling behind the car's middle (m), below 0: behind its tail, as measured.
var nose := NOSE
var axle := AXLE
var hitch := -1.0
var fold := FOLD
var box := BOX
var box_at := BOX_AT

## Its axle in the world, INF until it first follows; how far `join` still has to roll it (s, below 0: hooked on).
var _axle := Vector3.INF
var _hook := Vector3.INF
var _rolling := -1.0
var _dip := 0.0
var _dip_v := 0.0
var _shape: PhysicsShapeQueryParameters3D


func _init(own_mesh: Mesh = null) -> void:
	name = "BoarTrailer"
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var mi := MeshInstance3D.new()
	mi.mesh = own_mesh if own_mesh != null else mesh()
	mi.material_override = Models.material()
	add_child(mi)


## Every place: the eight in the back, then the pile. "layer" 0 is the back itself.
static func seats() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in SEATS:
		out.append(s.merged({"layer": 0}))
	for l in range(1, PILE.size() + 1):
		var n := PILE[l - 1]
		for i in n:
			var side := 1.0 if (i + l) % 2 == 0 else -1.0
			out.append({"at": Vector3(0.12 * side, FLOOR + 0.16 + LAYER_H * l, 0.75 + LAYER_BACK * l + (i - (n - 1) * 0.5) * 0.58), "yaw": PI * 0.5 * side,
					"young": false, "scale": 1.12, "layer": l})
	return out


# --- behind the car --------------------------------------------------------------------------------

## Straight behind the car, hooked on.
func stand(car: Node3D) -> void:
	_axle = Vector3.INF
	_rolling = -1.0
	_dip = 0.0
	_dip_v = 0.0
	tick(0.0, car, Vector3.ZERO, Callable())


## It rolls up from behind and hooks on by itself.
func join(car: Node3D) -> void:
	stand(car)
	_rolling = ROLL_S
	tick(0.0, car, Vector3.ZERO, Callable())


func hooked() -> bool:
	return _rolling < 0.0


## A boar of this weight lands in the back.
func bump(by: float) -> void:
	_dip_v -= by


## After the car's own move. `ground`: (x, z, near) -> y, invalid: level with the car.
func tick(dt: float, car: Node3D, vel: Vector3, ground: Callable) -> void:
	var c := car.get_global_transform_interpolated() if car.is_inside_tree() else car.transform
	var fwd := (-c.basis.z * Vector3(1, 0, 1)).normalized()
	if _rolling >= 0.0 and dt > 0.0:
		# Whoever drives off at once has it on at once.
		_rolling = _rolling - dt if vel.length() < 0.5 else -1.0
		if _rolling < 0.0:
			_dip_v -= 1.2
			joined.emit()
	var back := 1.0 - pow(1.0 - _rolling / ROLL_S, 2.0) if _rolling > 0.0 else 0.0
	var hook := c.origin - fwd * ((hitch if hitch >= 0.0 else tail_of(car) + GAP) + ROLL_M * back)
	if _axle == Vector3.INF or _rolling >= 0.0 or hook.distance_to(_hook) > JUMP:
		_axle = hook - fwd * (axle - nose)
	_hook = hook
	var way := heading(fwd, hook, _axle, vel.dot(fwd) < -0.3, dt, fold)
	_axle = hook - way * (axle - nose)
	_axle.y = float(ground.call(_axle.x, _axle.z, c.origin.y)) if ground.is_valid() else c.origin.y
	if dt > 0.0:
		_go_round(dt, way)
	# Its nose at the car's height, its wheels on the ground.
	var line := (hook - _axle).normalized()
	_dip_v += (-SPRING * _dip - DAMP * _dip_v) * minf(dt, 0.033)
	_dip = clampf(_dip + _dip_v * minf(dt, 0.033), -0.2, 0.12)
	global_transform = Transform3D(Basis.looking_at(line, Vector3.UP), hook + line * nose + Vector3(0, _dip, 0))


## Where the trailer points: from its axle to the hitch, no further from the car's own way than `most`.
static func heading(fwd: Vector3, hook: Vector3, at: Vector3, backing: bool, dt: float, most: float) -> Vector3:
	var yaw := atan2(-fwd.x, -fwd.z)
	var off := clampf(angle_difference(yaw, atan2(at.x - hook.x, at.z - hook.z)), -most, most)
	if backing:
		off *= exp(-STRAIGHTEN * dt)
	return Vector3(-sin(yaw + off), 0, -cos(yaw + off))


## The end of the car's body behind its middle (m): the player's cars differ.
static func tail_of(car: Node3D) -> float:
	var body: Node3D = car.inside() if car.has_method("inside") else null
	if body == null or body.get_child_count() == 0 or not body.get_child(0) is MeshInstance3D or (body.get_child(0) as MeshInstance3D).mesh == null:
		return TAIL
	return clampf((body.get_child(0) as MeshInstance3D).get_aabb().end.z, 1.5, 3.2)


## Lamps, trunks, walls and other cars push its axle aside.
func _go_round(dt: float, way: Vector3) -> void:
	if not is_inside_tree():
		return
	if _shape == null:
		_shape = PhysicsShapeQueryParameters3D.new()
		var shape := BoxShape3D.new()
		shape.size = box
		_shape.shape = shape
		_shape.collision_mask = 1
	var middle := _axle - way * (box_at - axle)
	_shape.transform = Transform3D(Basis.looking_at(way, Vector3.UP), Vector3(middle.x, _axle.y + 1.0, middle.z))
	var side := way.cross(Vector3.UP)
	var push := 0.0
	# Pairs: a point of the box, and where it would have to be to touch no more.
	var hits := get_world_3d().direct_space_state.collide_shape(_shape, 6)
	for i in range(0, hits.size() - 1, 2):
		var out := (hits[i + 1] - hits[i]).dot(side)
		if absf(out) > absf(push):
			push = out
	_axle += side * clampf(push, -ASIDE * dt, ASIDE * dt)


# --- its shape -------------------------------------------------------------------------------------

## Built at the first run.
static func mesh() -> ArrayMesh:
	if _mesh == null:
		var s := Models.Shape.new()
		_build(s)
		_mesh = s.mesh(true)
	return _mesh


static func _build(s: Models.Shape) -> void:
	var blue := Models.fin(BLUE)
	var deep := Models.fin(BLUE_DARK)
	var cream := Models.fin(CREAM)
	var frame := Models.fin(FRAME)
	# The drawbar and its coupling, the frame, the little wheel it stands on.
	s.box(Vector3(0, 0.55, (NOSE - 0.95) * 0.5), Vector3(0.14, 0.12, -NOSE - 0.9), frame)
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * 0.35, 0.6, -1.2), Vector3(0.1, 0.1, 0.7), frame)
	# The bumper is recessed at coupling height. Keep the joint's pivot where it is and
	# let the coupling's housing reach forward to the bumper.
	s.box(Vector3(0, 0.6, NOSE - 0.075), Vector3(0.24, 0.2, 0.64), Models.fin(CHROME))
	s.box(Vector3(0.2, 0.42, -1.75), Vector3(0.09, 0.6, 0.09), Models.fin(CHROME))
	s.box(Vector3(0, 0.62, 0.8), Vector3(1.5, 0.16, 3.5), frame)
	s.box(Vector3(0, HUB_HEIGHT, AXLE), Vector3(2.12, 0.09, 0.1), frame)
	for x: float in [-0.65, 0.65]:
		s.box(Vector3(x, (HUB_HEIGHT + 0.54) * 0.5, AXLE), Vector3(0.12, 0.21, 0.16), frame)
	# The back: planks, boxes for the young ones, low boards all round with a cream rail.
	s.box(Vector3(0, FLOOR - 0.06, 0.8), Vector3(1.96, 0.12, 3.56), Models.fin(PLANK))
	for k in 5:
		s.box(Vector3(-0.72 + k * 0.36, FLOOR + 0.004, 0.8), Vector3(0.03, 0.01, 3.4), Models.fin(PLANK_DARK))
	for seat in SEATS:
		if seat["young"]:
			s.box(Vector3(signf(seat["at"].x) * 0.72, FLOOR + 0.17, seat["at"].z), Vector3(0.44, 0.34, 0.7), Models.fin(PLANK_DARK))
	var mid := (FLOOR + BOARD) * 0.5
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * 0.97, mid, 0.8), Vector3(0.06, BOARD - FLOOR + 0.2, 3.6), blue, true)
		s.box(Vector3(sgn * 0.97, BOARD + 0.02, 0.8), Vector3(0.09, 0.05, 3.62), cream, true)
		for z: float in [-0.35, 0.8, 1.95]:
			s.box(Vector3(sgn * 1.0, mid, z), Vector3(0.04, 0.6, 0.09), deep)
		s.box(Vector3(sgn * 1.12, 0.86, AXLE), Vector3(0.3, 0.06, 1.0), cream, true)
		s.wheel(Vector3(sgn * 1.12, HUB_HEIGHT, AXLE), TYRE_RADIUS, 0.24, TYRE_SIDES, sgn, Models.fin(TYRE), cream, 0, false, 0.6)
		s.box(Vector3(sgn * 0.78, 0.72, 2.6), Vector3(0.22, 0.13, 0.05), Models.fin(LAMP))
	for z: float in [-0.97, 2.57]:
		s.box(Vector3(0, mid, z), Vector3(1.98, BOARD - FLOOR + 0.2, 0.06), blue, true)
		s.box(Vector3(0, BOARD + 0.02, z), Vector3(1.98, 0.05, 0.09), cream, true)
	# The word on the tailgate, which the pile leaves in sight.
	for r: Rect2i in Models._text_rects(WORD):
		var x0 := (r.position.x - PixelFont.width(WORD) * 0.5) * TAIL_PX
		var x1 := x0 + r.size.x * TAIL_PX
		var y0 := BOARD - 0.04 - r.position.y * TAIL_PX
		var y1 := y0 - r.size.y * TAIL_PX
		s.quad(Vector3(x0, y0, 2.608), Vector3(x1, y0, 2.608), Vector3(x1, y1, 2.608), Vector3(x0, y1, 2.608), Models.fin(LETTERS), Vector3.BACK)
