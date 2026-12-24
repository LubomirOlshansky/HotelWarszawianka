extends Node3D
## The props of the scenes beside the kerb (pavement_scenes.gd; docs/design/eventful-drives.md, steps 3 and 4):
## the scooter and its rider at a police stop, the lizak in the officer's hand, the wheel clamp; the dog, the
## bag he runs off with, the two stalls. A family mesh holds four shapes, so there are two, each in its own
## MultiMesh. A scene uses one of them: one draw call while it stands and none otherwise. The scooter and the
## dog are city_life.gd's, box for box.

const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Models := preload("res://scripts/models.gd")

## The shapes: the rider on his scooter, the rider beside it with the phone at his ear, the clamp (its plate
## faces -x, its middle at the wheel's), the lizak (the hand at its origin, both faces along z); the dog, the
## bag, a stall with its umbrella up and one with it down (they face -z, the seller stands behind).
enum { RIDING, STOPPED, CLAMP, LIZAK, DOG, BAG, STALL_OPEN, STALL_SHUT }
const FAMILY := 4
const CAP := 2

var _drawn: Array[MultiMeshInstance3D] = []
## The family the scene on now draws from.
var _family := 0
var _buf := PackedFloat32Array()


func _init() -> void:
	name = "StageProps"
	_buf.resize(CAP * 16)
	for mesh: ArrayMesh in [prop_mesh(), yard_mesh()]:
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
