extends Node3D
## The driver's place for the view from inside the car (eye_view.gd, an experiment, F 2026-12-22): the
## dashboard, the steering wheel (it turns with the car's), the windscreen's pillars, the roof's edge,
## the doors' tops, the mirror and the bonnet in the car's own paint, fitted to the car's own shape
## (models.gd `spec`). The car's body itself isn't drawn meanwhile (car.gd `hide_body`: it is closed
## under the windows). Two meshes in the actors' material, no shadows.

const Models := preload("res://scripts/models.gd")
## The driver sits left of the middle.
const SEAT_X := -0.36
const WHEEL_R := 0.185
## The wheel's turn at full lock, degrees.
const LOCK := 130.0

## The driver's eyes in the body's frame, for the car `fit` last.
var eye := Vector3(SEAT_X, 1.24, 0.35)
var _worn: Array = []
var _shell: MeshInstance3D
var _wheel: MeshInstance3D
var _tilt := Basis.IDENTITY


func _init() -> void:
	name = "Cabin"
	_shell = _part()
	_wheel = _part()


func _part() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.material_override = Models.material()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


## `steer`: -1 (right) to 1 (left), car.gd's `steer_now`.
func turn_wheel(steer: float) -> void:
	_wheel.basis = _tilt * Basis(Vector3.BACK, deg_to_rad(LOCK) * clampf(steer, -1.0, 1.0))


## The driver's frame checks the look without allocating a three-element array.
func fitted(model: String, paint: Color, stripe: Color) -> bool:
	return not _worn.is_empty() and _worn[0] == model and _worn[1] == paint and _worn[2] == stripe


## Builds the cabin of car `model` (car.gd's id) in its paint, once per car and paint.
func fit(model: String, paint: Color, stripe: Color) -> void:
	if fitted(model, paint, stripe):
		return
	_worn = [model, paint, stripe]
	var p := Models.spec(str(Models.PLAYER_BODIES.get(model, "player")))
	var cowl := Vector2(p["cowl_z"], p["cowl_y"])
	var roof := Vector2(p["roof_z0"], p["roof_y"])
	var low: float = p["gw0"]
	var top: float = p["gw1"]
	eye = Vector3(SEAT_X, roof.y - 0.22, maxf(cowl.x + 1.12, roof.x + 0.42))
	var dark := Models.fin(Color("#34353b"))
	var pad := Models.fin(Color("#5a554e"))
	var cloth := Models.fin(Color("#a39c8d"))
	var s := Models.Shape.new()
	_bonnet(s, p, Models.fin(paint, Models.HERO, 0.5), Models.fin(stripe, Models.HERO, 0.3), model in ["hatch", "tt"])
	# The dashboard, the hood over the dials and the dials, lit at night.
	var dash := Vector3(0.0, cowl.y - 0.2, cowl.x + 0.32)
	s.box(dash, Vector3(low * 2.0, 0.38, 0.5), pad)
	s.box(Vector3(SEAT_X, cowl.y + 0.028, dash.z + 0.1), Vector3(0.36, 0.03, 0.32), dark)
	for x: float in [-0.09, 0.09]:
		_dial(s, Vector3(SEAT_X + x, cowl.y - 0.035, dash.z + 0.262), 0.048)
	# The middle: the radio with its green window, and two vents.
	s.box(Vector3(0.0, cowl.y - 0.12, dash.z + 0.255), Vector3(0.26, 0.09, 0.02), dark)
	s.box(Vector3(0.0, cowl.y - 0.115, dash.z + 0.268), Vector3(0.12, 0.03, 0.01), Models.fin(Color("#7fd8a0"), Models.HERO, 1.4))
	for x: float in [-0.07, 0.07]:
		s.box(Vector3(x, cowl.y - 0.04, dash.z + 0.255), Vector3(0.11, 0.045, 0.02), dark)
	for side: float in [-1.0, 1.0]:
		# The windscreen's pillar, the roof's rail over the door, the door's top.
		_beam(s, Vector3(side * low, cowl.y - 0.05, cowl.x), Vector3(side * top, roof.y, roof.x), 0.045, cloth)
		_beam(s, Vector3(side * top, roof.y, roof.x), Vector3(side * top, roof.y, 1.4), 0.07, cloth)
		_beam(s, Vector3(side * low, cowl.y - 0.05, cowl.x), Vector3(side * low, cowl.y - 0.02, 1.4), 0.09, pad)
	# The roof's lining and the mirror under it.
	s.box(Vector3(0.0, roof.y, roof.x + 0.6), Vector3(top * 2.0, 0.05, 1.24), cloth, true)
	s.box(Vector3(0.0, roof.y - 0.08, roof.x - 0.02), Vector3(0.2, 0.06, 0.03), dark, true)
	s.box(Vector3(0.0, roof.y - 0.08, roof.x - 0.002), Vector3(0.18, 0.044, 0.004), Models.fin(Color("#8fa3b3")))
	_shell.mesh = s.mesh()

	var w := Models.Shape.new()
	var rim := Models.fin(Color("#1d1d21"))
	const N := 20
	for i in N:
		var a := TAU * float(i) / N
		var b := TAU * float(i + 1) / N
		_beam(w, Vector3(cos(a), sin(a), 0.0) * WHEEL_R, Vector3(cos(b), sin(b), 0.0) * WHEEL_R, 0.026, rim)
	w.box(Vector3.ZERO, Vector3(0.11, 0.08, 0.03), pad, true)
	for a: float in [0.0, PI, PI * 1.5]:
		_beam(w, Vector3.ZERO, Vector3(cos(a), sin(a), 0.0) * WHEEL_R, 0.028, rim)
	_wheel.mesh = w.mesh()
	_wheel.position = Vector3(SEAT_X, cowl.y - 0.07, eye.z - 0.5)
	_tilt = Basis(Vector3.RIGHT, deg_to_rad(-24.0))


## The bonnet from the windscreen's foot to the nose, a little higher along its middle.
static func _bonnet(s: Models.Shape, p: Dictionary, paint: Array, stripe: Array, striped: bool) -> void:
	var w: float = p["W"]
	var a := Vector2(float(p["cowl_z"]) + 0.08, p["cowl_y"])
	var b := Vector2(-float(p["L"]) * 0.5 + float(p["nose_in"]), p["nose"])
	var across: Array[float] = [-1.0, -0.85, -0.45, -0.12, 0.12, 0.45, 0.85, 1.0]
	var lift := func(x: float, z: float) -> float: return lerpf(b.y, a.y, inverse_lerp(b.x, a.x, z)) + 0.03 * (1.0 - x * x) - 0.05
	for k in 4:
		var z0 := lerpf(b.x, a.x, float(k) / 4.0)
		var z1 := lerpf(b.x, a.x, float(k + 1) / 4.0)
		for i in across.size() - 1:
			var x0 := across[i]
			var x1 := across[i + 1]
			s.quad_flat(Vector3(x0 * w, lift.call(x0, z0), z0), Vector3(x1 * w, lift.call(x1, z0), z0),
					Vector3(x1 * w, lift.call(x1, z1), z1), Vector3(x0 * w, lift.call(x0, z1), z1),
					stripe if striped and i in [2, 4] else paint, Vector3.UP)


## A dial facing the driver: a pale face that glows at night and a red hand.
static func _dial(s: Models.Shape, at: Vector3, r: float) -> void:
	var face := Models.fin(Color("#e9e2cf"), Models.HERO, 0.8)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var b := TAU * float(i + 1) / 12.0
		s.tri(at, at + Vector3(cos(a), sin(a), 0.0) * r, at + Vector3(cos(b), sin(b), 0.0) * r, face, Vector3.BACK)
	s.box(at + Vector3(-0.012, 0.014, 0.004), Vector3(0.05, 0.007, 0.004), Models.fin(Color("#c8321f"), Models.HERO, 1.2))


## A square bar from `a` to `b`, `thick` metres across.
static func _beam(s: Models.Shape, a: Vector3, b: Vector3, thick: float, f: Array) -> void:
	var way := (b - a).normalized()
	var u := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized() * thick * 0.5
	var v := way.cross(u).normalized() * thick * 0.5
	var ring: Array[Vector3] = [u + v, v - u, -u - v, u - v]
	for i in 4:
		var c := ring[i]
		var d := ring[(i + 1) % 4]
		s.quad(a + c, a + d, b + d, b + c, f, c + d)
