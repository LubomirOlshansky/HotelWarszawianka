extends Node3D
## The props of the scenes beside the kerb (pavement_scenes.gd; docs/design/eventful-drives.md, steps 3, 4 and 6):
## the scooter and its rider at a police stop, the lizak in the officer's hand, the wheel clamp; the dog, the
## bag he runs off with, the two stalls; the small digger of a dig in the pavement, its arm in two pieces, and the
## hole with its heap and its barrier. A family mesh holds four shapes, so there are three, each in its own
## MultiMesh. A scene uses one of them: one draw call while it stands and none otherwise. The scooter and the
## dog are city_life.gd's, box for box.

const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Models := preload("res://scripts/models.gd")

## The shapes: the rider on his scooter, the rider beside it with the phone at his ear, the clamp (its plate
## faces -x, its middle at the wheel's), the lizak (the hand at its origin, both faces along z); the dog, the
## bag, a stall with its umbrella up and one with it down (they face -z, the seller stands behind); the digger
## without its arm, the boom and the stick with the bucket (each from its hinge along -z, BOOM and STICK m), the
## hole (its middle at the origin, the heap and the barrier along -z, the wall's side +x).
enum { RIDING, STOPPED, CLAMP, LIZAK, DOG, BAG, STALL_OPEN, STALL_SHUT, DIGGER, BOOM_ARM, STICK_ARM, HOLE }
const FAMILY := 4
const CAP := 4
## The digger's boom and its stick with the bucket, from hinge to hinge (m), and what its bucket holds.
const BOOM := 1.75
const STICK := 1.45
## The barrier, from the hole's middle (m).
const DIG_BARRIER := 2.75
const BUCKET_EMPTY := Color("#2f3033")
const BUCKET_FULL := Color("#7a5638")

var _drawn: Array[MultiMeshInstance3D] = []
## The family the scene on now draws from.
var _family := 0
var _buf := PackedFloat32Array()


func _init() -> void:
	name = "StageProps"
	_buf.resize(CAP * 16)
	for mesh: ArrayMesh in [prop_mesh(), yard_mesh(), dig_mesh()]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = mesh
		mm.instance_count = CAP
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = Models.material()
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		mmi.visible = false
		add_child(mmi)
		_drawn.append(mmi)
	visible = false


## Prop `i` in `shape` at `at` facing `yaw`, in `paint` (the rider's hoodie, the dog's coat,
## the umbrella). All of a scene's props are of one family. `send` draws what was put.
func put(i: int, shape: int, at: Vector3, yaw: float, paint := Color.WHITE) -> void:
	_family = shape / FAMILY
	CityLife.put(_buf, i, at, yaw, Vector3.ONE, paint, shape % FAMILY)


## The same, turned by any `turn`.
func tilt(i: int, shape: int, at: Vector3, turn: Basis, paint := Color.WHITE) -> void:
	put(i, shape, at, 0.0, paint)
	for r in 3:
		_buf[i * 16 + r * 4] = turn.x[r]
		_buf[i * 16 + r * 4 + 1] = turn.y[r]
		_buf[i * 16 + r * 4 + 2] = turn.z[r]


func send() -> void:
	var mm := _drawn[_family].multimesh
	InstanceBuffers.send(mm.get_rid(), _buf)
	var box := AABB(Vector3(_buf[3], _buf[7], _buf[11]), Vector3.ZERO)
	for i in range(1, CAP):
		var at := Vector3(_buf[i * 16 + 3], _buf[i * 16 + 7], _buf[i * 16 + 11])
		if at != Vector3.ZERO:
			box = box.expand(at)
	mm.custom_aabb = box.grow(2.5)
	for k in _drawn.size():
		_drawn[k].visible = k == _family
	visible = true


func clear() -> void:
	_buf.fill(0.0)
	visible = false


## The clamp and the lizak are bigger than life, to be read from 40 m up.
static func prop_mesh() -> ArrayMesh:
	var scooter := CityLife.kukuryznik_family()
	var parts: Array = scooter[0]
	var none := []
	for p: Array in parts:
		none.append([Vector3.ZERO, Vector3.ZERO])
	var yellow := [Color("#ffd21f"), Models.FIXED]
	var red := [Color("#e0261c"), Models.LIT_SIGN]
	var white := [Color("#fff6ea"), Models.LIT_SIGN]
	var grip := [Color("#f4f1ea"), Models.FIXED]
	# The plate over the hub, its lock, the arm over the tyre and the two jaws.
	var clamp_parts := [yellow, red, yellow, yellow, yellow]
	var clamp := [[Vector3(-0.1, 0.0, 0.0), Vector3(0.12, 0.62, 0.62)], [Vector3(-0.18, 0.0, 0.0), Vector3(0.08, 0.24, 0.24)],
			[Vector3(0.0, 0.42, 0.0), Vector3(0.42, 0.14, 0.24)], [Vector3(0.0, -0.1, -0.44), Vector3(0.4, 0.2, 0.16)],
			[Vector3(0.0, -0.1, 0.44), Vector3(0.4, 0.2, 0.16)]]
	# The disc from two crossed slabs, its white middle, the handle.
	var lizak_parts := [red, red, white, grip]
	var lizak := [[Vector3(0.0, 0.7, 0.0), Vector3(0.8, 0.46, 0.06)], [Vector3(0.0, 0.7, 0.0), Vector3(0.46, 0.8, 0.06)],
			[Vector3(0.0, 0.7, 0.0), Vector3(0.36, 0.36, 0.1)], [Vector3(0.0, 0.16, 0.0), Vector3(0.07, 0.4, 0.07)]]
	var no_clamp := []
	for p in clamp:
		no_clamp.append([Vector3.ZERO, Vector3.ZERO])
	var no_lizak := []
	for p in lizak:
		no_lizak.append([Vector3.ZERO, Vector3.ZERO])
	var shapes: Array = scooter[1]
	return CityLife.family_mesh(parts + clamp_parts + lizak_parts, [shapes[CityLife.SC_SOLO] + no_clamp + no_lizak,
			shapes[CityLife.SC_PHONE] + no_clamp + no_lizak, none + clamp + no_lizak, none + no_clamp + lizak])


## The dog (city_life.gd's fluffy one), a kebab bag, and the doughnut stall. The bag is bigger than life, and
## the stall's umbrella is what a driver reads: a square of colour that was not there a moment ago.
static func yard_mesh() -> ArrayMesh:
	var none := [Vector3.ZERO, Vector3.ZERO]
	var coat := [Color.WHITE, Models.PAINT]
	var nose := [Color("#241c18"), Models.FIXED]
	var paper := [Color("#fff6ea"), Models.FIXED]
	var red := [Color("#e0261c"), Models.FIXED]
	var wood := [Color("#b98a57"), Models.FIXED]
	var dough := [Color("#d08a3a"), Models.FIXED]
	var icing := [Color("#ff9ec7"), Models.FIXED]
	var pole := [Color("#f4f1ea"), Models.FIXED]
	var dog := CityLife.fluffy_dog()
	var bag := [[Vector3(0.0, 0.27, 0.0), Vector3(0.5, 0.54, 0.36)], [Vector3(0.0, 0.27, 0.0), Vector3(0.52, 0.18, 0.38)]]
	var counter := [[Vector3(0.0, 0.42, 0.0), Vector3(0.84, 0.84, 0.56)], [Vector3(-0.2, 0.9, 0.0), Vector3(0.34, 0.12, 0.44)],
			[Vector3(0.2, 0.9, 0.0), Vector3(0.34, 0.12, 0.44)], [Vector3(0.0, 1.2, 0.36), Vector3(0.07, 2.4, 0.07)]]
	var open := [[Vector3(0.0, 2.3, 0.36), Vector3(1.6, 0.14, 1.5)], [Vector3(0.0, 2.46, 0.36), Vector3(0.9, 0.2, 0.84)]]
	var shut := [[Vector3(0.0, 1.95, 0.36), Vector3(0.2, 0.9, 0.2)], none]
	var no_dog := []
	for p: Array in dog:
		no_dog.append(none)
	var no_bag := [none, none]
	var no_stall := [none, none, none, none, none, none]
	return CityLife.family_mesh([coat, coat, nose, coat, coat, coat, coat, coat, coat, coat, paper, red, wood, dough, icing, pole, coat, coat],
			[dog + no_bag + no_stall, no_dog + bag + no_stall, no_dog + no_bag + counter + open, no_dog + no_bag + counter + shut])


## A dig in the pavement. The digger is bigger than a real one of its class against the man in it, the barrier
## and the triangle are what a driver reads. The stick's paint is what lies in its bucket (BUCKET_*).
static func dig_mesh() -> ArrayMesh:
	var yellow := Color("#f7b718")
	var dark := Color("#2f3033")
	var red := Color("#d8262b")
	var white := Color("#f6f3ec")
	var sand := Color("#d8b77a")
	var digger := [
		[dark, Models.FIXED, Vector3(-0.42, 0.24, 0.0), Vector3(0.3, 0.48, 1.7)],
		[dark, Models.FIXED, Vector3(0.42, 0.24, 0.0), Vector3(0.3, 0.48, 1.7)],
		[yellow, Models.FIXED, Vector3(0.0, 0.62, 0.05), Vector3(1.08, 0.3, 1.5)],
		[yellow, Models.FIXED, Vector3(0.0, 0.95, 0.56), Vector3(1.08, 0.56, 0.5)],
		[dark, Models.FIXED, Vector3(0.0, 1.05, 0.29), Vector3(0.56, 0.5, 0.1)],
		[yellow, Models.FIXED, Vector3(0.0, 0.82, -0.66), Vector3(0.36, 0.44, 0.34)],
		[yellow, Models.FIXED, Vector3(0.0, 0.2, -1.0), Vector3(1.08, 0.36, 0.1)],
		[dark, Models.FIXED, Vector3(-0.46, 1.7, 0.72), Vector3(0.08, 1.0, 0.08)],
		[dark, Models.FIXED, Vector3(0.46, 1.7, 0.72), Vector3(0.08, 1.0, 0.08)],
		[dark, Models.FIXED, Vector3(0.0, 2.22, 0.72), Vector3(1.0, 0.08, 0.08)],
		[Color("#ffb21e"), Models.BLINK, Vector3(0.0, 2.36, 0.72), Vector3(0.24, 0.2, 0.2)]]
	var boom := [
		[yellow, Models.FIXED, Vector3(0.0, 0.0, -BOOM * 0.5), Vector3(0.26, 0.3, BOOM + 0.2)],
		[dark, Models.FIXED, Vector3(0.0, 0.22, -BOOM * 0.45), Vector3(0.12, 0.12, BOOM * 0.6)]]
	var stick := [
		[yellow, Models.FIXED, Vector3(0.0, 0.0, -STICK * 0.42), Vector3(0.22, 0.24, STICK * 0.84 + 0.2)],
		[dark, Models.FIXED, Vector3(0.0, 0.02, -STICK - 0.02), Vector3(0.62, 0.4, 0.4)],
		[Color.WHITE, Models.PAINT, Vector3(0.0, 0.25, -STICK - 0.02), Vector3(0.54, 0.2, 0.34)]]
	var hole := [
		[Color("#7a5638"), Models.FIXED, Vector3(0.0, -0.06, 0.0), Vector3(0.94, 0.24, 1.7)],
		[Color("#2a1f18"), Models.FIXED, Vector3(0.0, -0.04, 0.0), Vector3(0.62, 0.24, 1.36)],
		[sand, Models.FIXED, Vector3(0.0, 0.1, -1.5), Vector3(1.0, 0.44, 1.0)],
		[sand.darkened(0.08), Models.FIXED, Vector3(0.04, 0.42, -1.48), Vector3(0.58, 0.3, 0.6)]]
	# The barrier across the pavement: two boards in five blocks, its feet, its lamp.
	var at := -DIG_BARRIER
	for k in 5:
		var x := (k - 2) * 0.28
		hole.append([red if k % 2 == 0 else white, Models.FIXED, Vector3(x, 0.92, at), Vector3(0.28, 0.4, 0.12)])
	for x: float in [-0.6, 0.6]:
		hole.append([dark, Models.FIXED, Vector3(x, 0.4, at), Vector3(0.1, 0.96, 0.1)])
	hole.append([white, Models.FIXED, Vector3(0.0, 0.42, at), Vector3(1.3, 0.2, 0.1)])
	hole.append([Color("#ffb21e"), Models.BLINK, Vector3(-0.56, 1.24, at), Vector3(0.24, 0.24, 0.18)])
	# The roadworks triangle over it, in steps: a red one and a yellow one in it, a little thicker.
	hole.append([Color("#8c9096"), Models.FIXED, Vector3(0.3, 1.3, at), Vector3(0.08, 0.7, 0.08)])
	for k in 4:
		hole.append([red, Models.FIXED, Vector3(0.3, 1.66 + k * 0.22, at), Vector3(1.06 - k * 0.28, 0.22, 0.06)])
	for k in 2:
		hole.append([Color("#ffd21f"), Models.FIXED, Vector3(0.3, 1.74 + k * 0.22, at), Vector3(0.62 - k * 0.3, 0.22, 0.1)])
	var parts := []
	var shapes := [[], [], [], []]
	var pieces := [digger, boom, stick, hole]
	for own in pieces.size():
		for row: Array in pieces[own]:
			parts.append([row[0], row[1]])
			for k in shapes.size():
				shapes[k].append([row[2], row[3]] if k == own else [Vector3.ZERO, Vector3.ZERO])
	return CityLife.family_mesh(parts, shapes)
