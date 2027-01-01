extends Node3D
## The props of the scenes beside the kerb (pavement_scenes.gd; docs/design/eventful-drives.md, steps 3, 4 and 6):
## the scooter and its rider at a police stop, the lizak in the officer's hand, the wheel clamp; the dog, the
## bag he runs off with, the two stalls; the small digger of a dig in the pavement, its arm in two pieces, and the
## hole with its heap and boards. The fourth family holds the works' round metalwork and finds.
## Each family uses one MultiMesh. Only the families used by a scene draw. The scooter and the
## dog are city_life.gd's, box for box.

const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Models := preload("res://scripts/models.gd")

## The shapes: the rider on his scooter, the rider beside it with the phone at his ear, the clamp (its plate
## faces -x, its middle at the wheel's), the lizak (the hand at its origin, both faces along z); the dog, the
## bag, a stall with its umbrella up and one with it down (they face -z, the seller stands behind); the digger
## without its arm, the boom and the stick with the bucket (each from its hinge along -z, BOOM and STICK m), the
## hole (its middle at the origin, the heap and the barrier along -z, the wall's side +x).
enum { RIDING, STOPPED, CLAMP, LIZAK, DOG, BAG, STALL_OPEN, STALL_SHUT, DIGGER, BOOM_ARM, STICK_ARM, HOLE,
		ROUND_METAL, BATH, BOOT, RAIL }
const FAMILY := 4
const CAP := 4
const WORK_CAP := 18
## The digger's boom and its stick with the bucket, from hinge to hinge (m), and what its bucket holds.
const BOOM := 1.75
const STICK := 1.45
const BUCKET_EMPTY := Color("#2f3033")
const BUCKET_FULL := Color("#7a5638")
const SIGNAL_RED := Color("#e52e27")
const SIGNAL_WHITE := Color("#fff8ec")

var _drawn: Array[MultiMeshInstance3D] = []
## The family the scene on now draws from.
var _family := -1
var _buf := PackedFloat32Array()
var _work_buf := PackedFloat32Array()
var _work_count := 0


func _init() -> void:
	name = "StageProps"
	_buf.resize(CAP * 16)
	_work_buf.resize(WORK_CAP * 16)
	for mesh: ArrayMesh in [prop_mesh(), yard_mesh(), dig_mesh(), works_mesh()]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = mesh
		mm.instance_count = WORK_CAP if _drawn.size() == 3 else CAP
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
## the umbrella). The round metalwork and finds can share a scene with the dig family.
func put(i: int, shape: int, at: Vector3, yaw: float, paint := Color.WHITE) -> void:
	if shape >= ROUND_METAL:
		_work_count = maxi(_work_count, i + 1)
		CityLife.put(_work_buf, i, at, yaw, Vector3.ONE, paint, shape % FAMILY)
	else:
		_family = shape / FAMILY
		CityLife.put(_buf, i, at, yaw, Vector3.ONE, paint, shape % FAMILY)


## The same, turned by any `turn`.
func tilt(i: int, shape: int, at: Vector3, turn: Basis, paint := Color.WHITE) -> void:
	put(i, shape, at, 0.0, paint)
	var buf := _work_buf if shape >= ROUND_METAL else _buf
	for r in 3:
		buf[i * 16 + r * 4] = turn.x[r]
		buf[i * 16 + r * 4 + 1] = turn.y[r]
		buf[i * 16 + r * 4 + 2] = turn.z[r]


func send() -> void:
	if _family >= 0:
		_send_family(_family, _buf, CAP)
	if _work_count > 0:
		_send_family(3, _work_buf, _work_count)
	for k in _drawn.size():
		_drawn[k].visible = k == _family or (k == 3 and _work_count > 0)
	visible = true


func _send_family(family: int, buf: PackedFloat32Array, count: int) -> void:
	var mm := _drawn[family].multimesh
	InstanceBuffers.send(mm.get_rid(), buf)
	mm.visible_instance_count = count
	var box := AABB(Vector3(buf[3], buf[7], buf[11]), Vector3.ZERO)
	for i in range(1, count):
		var at := Vector3(buf[i * 16 + 3], buf[i * 16 + 7], buf[i * 16 + 11])
		if at != Vector3.ZERO:
			box = box.expand(at)
	mm.custom_aabb = box.grow(2.5)


## Slots such as a worker's helmet can disappear between two drawings.
func reset_work() -> void:
	_work_buf.fill(0.0)
	_work_count = 0


func clear() -> void:
	_buf.fill(0.0)
	_family = -1
	reset_work()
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


## A dig in the pavement. Its sand heap rises above parked cars. The stick's paint is what lies in its bucket.
static func dig_mesh() -> ArrayMesh:
	var dark := Color("#2f3033")
	var digger := [
		[dark, Models.FIXED, Vector3(-0.42, 0.24, 0.0), Vector3(0.3, 0.48, 1.7)],
		[dark, Models.FIXED, Vector3(0.42, 0.24, 0.0), Vector3(0.3, 0.48, 1.7)],
		[Color.WHITE, Models.PAINT, Vector3(0.0, 0.62, 0.05), Vector3(1.08, 0.3, 1.5)],
		[Color.WHITE, Models.PAINT, Vector3(0.0, 0.95, 0.56), Vector3(1.08, 0.56, 0.5)],
		[dark, Models.FIXED, Vector3(0.0, 1.05, 0.29), Vector3(0.56, 0.5, 0.1)],
		[Color.WHITE, Models.PAINT, Vector3(0.0, 0.82, -0.66), Vector3(0.36, 0.44, 0.34)],
		[Color.WHITE, Models.PAINT, Vector3(0.0, 0.2, -1.0), Vector3(1.08, 0.36, 0.1)],
		[dark, Models.FIXED, Vector3(-0.46, 1.7, 0.72), Vector3(0.08, 1.0, 0.08)],
		[dark, Models.FIXED, Vector3(0.46, 1.7, 0.72), Vector3(0.08, 1.0, 0.08)],
		[dark, Models.FIXED, Vector3(0.0, 2.22, 0.72), Vector3(1.0, 0.08, 0.08)],
		[Color("#ffb21e"), Models.BLINK, Vector3(0.0, 2.36, 0.72), Vector3(0.24, 0.2, 0.2)]]
	var boom := [
		[Color.WHITE, Models.PAINT, Vector3(0.0, 0.0, -BOOM * 0.5), Vector3(0.26, 0.3, BOOM + 0.2)],
		[dark, Models.FIXED, Vector3(0.0, 0.22, -BOOM * 0.45), Vector3(0.12, 0.12, BOOM * 0.6)]]
	var stick := [
		[Color("#efb72f"), Models.FIXED, Vector3(0.0, 0.0, -STICK * 0.42), Vector3(0.22, 0.24, STICK * 0.84 + 0.2)],
		[dark, Models.FIXED, Vector3(0.0, 0.02, -STICK - 0.02), Vector3(0.62, 0.4, 0.4)],
		[Color.WHITE, Models.PAINT, Vector3(0.0, 0.25, -STICK - 0.02), Vector3(0.54, 0.2, 0.34)]]
	var hole := [
		[Color("#7a5638"), Models.FIXED, Vector3(0.0, -0.06, 0.0), Vector3(0.94, 0.24, 1.7)],
		[Color("#2a1f18"), Models.FIXED, Vector3(0.0, -0.04, 0.0), Vector3(0.62, 0.24, 1.36)]]
	var shapes := [Models.Shape.new(), Models.Shape.new(), Models.Shape.new(), Models.Shape.new()]
	var pieces := [digger, boom, stick, hole]
	for i in shapes.size():
		var s: Models.Shape = shapes[i]
		for own in pieces.size():
			s.keep_if(i == own, Vector3.ZERO)
			for row: Array in pieces[own]:
				s.box(row[2], row[3], Models.fin(row[0], row[1]), true)
		s.keep_if(i == 3, Vector3.ZERO)
		_dig_dressing(s)
	return Models.family(shapes)


## The pale heap, stacked slabs and rails, fence, and the tall panels that give the site its outline.
static func _dig_dressing(s: Models.Shape) -> void:
	var red := Models.fin(SIGNAL_RED)
	var white := Models.fin(SIGNAL_WHITE)
	var rubber := Models.fin(Color("#353239"))
	var steel := Models.fin(Color("#a1a6a7"))
	var concrete := Models.fin(Color("#bcb6a6"))
	var rust := Models.fin(Color("#97523b"))
	var sand := Color("#e6ce9c")
	var anchor := Vector3(-0.76, 0.0, -2.85)
	for k in 4:
		var wide := 1.32 - k * 0.27
		s.box(Vector3(0.16 + k * 0.05, 0.3 + k * 0.59, -2.55 + k * 0.1),
				Vector3(wide, 0.6, wide), Models.fin(sand.lightened(k * 0.035)))
	for k in 3:
		s.box(Vector3(0.41 - k * 0.08, 0.11 + k * 0.16, -1.3), Vector3(0.73, 0.15, 0.65), concrete)
	for k in 2:
		s.box(Vector3(0.35 + k * 0.14, 0.11, 0.25), Vector3(0.09, 0.2, 1.45), rust)
	for z: float in [-0.4, 1.55]:
		s.box(Vector3(0.88, 0.08, z), Vector3(0.31, 0.16, 0.32), concrete)
		s.box(Vector3(0.88, 0.75, z), Vector3(0.06, 1.5, 0.06), steel)
	for y: float in [0.3, 0.55, 0.8, 1.05, 1.3]:
		s.box(Vector3(0.88, y, 0.575), Vector3(0.035, 0.035, 1.92), steel)
	for k in 8:
		s.box(Vector3(0.88, 0.8, -0.25 + k * 0.225), Vector3(0.03, 1.08, 0.03), steel)
	# The circular restriction sign and its small plate share the tall post with the stepped chevron board.
	s.box(anchor + Vector3.UP * 1.04, Vector3(0.07, 2.08, 0.07), steel)
	s.box(anchor + Vector3.UP * 1.43, Vector3(0.06, 0.19, 0.43), white)
	s.xform = Transform3D(Basis(Vector3.FORWARD, PI * 0.5), anchor + Vector3.UP * 1.88)
	_disc(s, 0.34, 0.055, red)
	_disc(s, 0.255, 0.074, white)
	s.xform = Transform3D.IDENTITY
	var chevron := Vector3(0.02, 1.42, -3.09)
	s.box(chevron - Vector3.UP * 0.62, Vector3(0.07, 1.6, 0.07), steel)
	s.box(chevron, Vector3(0.77, 0.77, 0.07), white)
	for k in 5:
		s.box(chevron + Vector3(0.20 - 0.13 * absf(k - 2), (k - 2) * 0.14, 0.0), Vector3(0.21, 0.14, 0.1), red)
	# The third board is loose and leans on its rubber foot (pavement_scenes.gd).
	for z: float in [0.44, -1.98]:
		var p := Vector3(-0.76, 0.0, z)
		s.box(p + Vector3.UP * 0.06, Vector3(0.31, 0.12, 0.48), rubber)
		s.xform = Transform3D(Basis.IDENTITY, p)
		s.box(Vector3(0.0, 0.53, 0.0), Vector3(0.09, 0.96, 0.33), white)
		for k in 3:
			for h in 3:
				s.box(Vector3(0.0, 0.18 + k * 0.3 + h * 0.043, (h - 1) * 0.108), Vector3(0.10, 0.12, 0.108), red)
		s.xform = Transform3D.IDENTITY
	s.box(Vector3(-0.76, 1.13, -1.98), Vector3(0.24, 0.19, 0.23), Models.fin(Color("#ffb21e"), Models.BLINK))


## The loose plastic barrier: wide moulded foot, pinched waist and a narrow top with two end ribs.
static func water_barrier(size: Vector3) -> ArrayMesh:
	var s := Models.Shape.new()
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	s.xform = Transform3D(Basis.from_scale(Vector3.ONE / size), Vector3(0.0, -0.5, 0.0))
	s.box(Vector3(0.0, 0.09, 0.0), Vector3(size.x, 0.18, size.z), paint, true)
	s.box(Vector3(0.0, 0.28, 0.0), Vector3(0.38, 0.24, size.z), paint, true)
	s.box(Vector3(0.0, 0.53, 0.0), Vector3(0.30, 0.38, size.z), paint, true)
	s.box(Vector3(0.0, 0.81, 0.0), Vector3(0.26, 0.18, size.z - 0.08), paint, true)
	for z: float in [-0.49, 0.49]:
		s.box(Vector3(0.0, 0.49, z), Vector3(0.43, 0.68, 0.12), paint, true)
	return s.mesh()


## An octagonal disc, kept chunky enough to read as a lid, rim or hard hat from the car.
static func _disc(s: Models.Shape, radius: float, height: float, finish: Array) -> void:
	for i in 8:
		var a := Vector2.from_angle(TAU * (i + 0.5) / 8.0) * radius
		var b := Vector2.from_angle(TAU * (i + 1.5) / 8.0) * radius
		var low_a := Vector3(a.x, -height * 0.5, a.y)
		var low_b := Vector3(b.x, -height * 0.5, b.y)
		var up_a := low_a + Vector3.UP * height
		var up_b := low_b + Vector3.UP * height
		s.quad(low_a, low_b, up_b, up_a, finish, Vector3(a.x + b.x, 0.0, a.y + b.y))
		s.tri(Vector3.UP * height * 0.5, up_a, up_b, finish, Vector3.UP)
		s.tri(Vector3.DOWN * height * 0.5, low_a, low_b, finish, Vector3.DOWN)


## One family for the round pieces (also stacked and tipped for the foil kebab), tub, boot and rail.
static func works_mesh() -> ArrayMesh:
	var shapes := []
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	for i in FAMILY:
		var s := Models.Shape.new()
		s.keep_if(i == 0, Vector3.ZERO)
		_disc(s, 0.49, 0.17, paint)
		_disc(s, 0.39, 0.31, paint)
		s.keep_if(i == 1, Vector3.ZERO)
		s.box(Vector3.ZERO, Vector3(0.64, 0.13, 1.24), Models.fin(Color("#badada")), true)
		for side: float in [-1.0, 1.0]:
			s.box(Vector3(side * 0.32, 0.12, 0.0), Vector3(0.12, 0.32, 1.32), paint, true)
			s.box(Vector3(0.0, 0.12, side * 0.62), Vector3(0.64, 0.32, 0.12), paint, true)
		s.keep_if(i == 2, Vector3.ZERO)
		s.box(Vector3(0.0, -0.18, -0.13), Vector3(0.48, 0.12, 0.91), Models.fin(Color("#302629")), true)
		s.box(Vector3(0.0, -0.02, -0.23), Vector3(0.46, 0.25, 0.67), paint, true)
		s.box(Vector3(0.0, 0.17, 0.17), Vector3(0.45, 0.65, 0.36), paint, true)
		s.keep_if(i == 3, Vector3.ZERO)
		s.box(Vector3(0.0, -0.10, 0.0), Vector3(0.29, 0.08, 1.54), paint, true)
		s.box(Vector3.ZERO, Vector3(0.09, 0.16, 1.54), paint, true)
		s.box(Vector3(0.0, 0.10, 0.0), Vector3(0.21, 0.08, 1.54), paint, true)
		shapes.append(s)
	return Models.family(shapes)
