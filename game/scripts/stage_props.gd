extends Node3D
## The hand props of the scenes beside the kerb (pavement_scenes.gd; docs/design/eventful-drives.md, step 3):
## the scooter and its rider at a police stop, the lizak in the officer's hand, the wheel clamp. One family
## mesh in one MultiMesh, so a scene costs one draw call while it stands and none otherwise. The scooter is
## city_life.gd's Kukuryźnik, box for box.

const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Models := preload("res://scripts/models.gd")

## The shapes: the rider on his scooter, the rider beside it with the phone at his ear, the clamp (its plate
## faces -x, its middle at the wheel's), the lizak (the hand at its origin, both faces along z).
enum { RIDING, STOPPED, CLAMP, LIZAK }
const CAP := 2

var _mm: MultiMesh
var _buf := PackedFloat32Array()


func _init() -> void:
	name = "StageProps"
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	InstanceBuffers.prepare(_mm)
	_mm.mesh = prop_mesh()
	_mm.instance_count = CAP
	_buf.resize(CAP * 16)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _mm
	mmi.material_override = Models.material()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	visible = false


## Prop `i` in `shape` at `at` facing `yaw`, in `paint` (the rider's hoodie). `send` draws what was put.
func put(i: int, shape: int, at: Vector3, yaw: float, paint := Color.WHITE) -> void:
	CityLife.put(_buf, i, at, yaw, Vector3.ONE, paint, shape)


## The same, turned by any `turn`.
func tilt(i: int, shape: int, at: Vector3, turn: Basis) -> void:
	put(i, shape, at, 0.0)
	for r in 3:
		_buf[i * 16 + r * 4] = turn.x[r]
		_buf[i * 16 + r * 4 + 1] = turn.y[r]
		_buf[i * 16 + r * 4 + 2] = turn.z[r]


func send() -> void:
	InstanceBuffers.send(_mm.get_rid(), _buf)
	var box := AABB(Vector3(_buf[3], _buf[7], _buf[11]), Vector3.ZERO)
	for i in range(1, CAP):
		var at := Vector3(_buf[i * 16 + 3], _buf[i * 16 + 7], _buf[i * 16 + 11])
		if at != Vector3.ZERO:
			box = box.expand(at)
	_mm.custom_aabb = box.grow(2.5)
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
