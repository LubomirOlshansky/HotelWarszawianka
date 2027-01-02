extends Node3D
## The props of the scenes beside the kerb (pavement_scenes.gd; docs/design/eventful-drives.md, steps 3, 4 and 6):
## the scooter and its rider at a police stop, the lizak in the officer's hand, the wheel clamp; the dog, the
## bag he runs off with, the two stalls; the small digger of a dig in the pavement, its arm in two pieces, and the
## hole with its heap and boards. The fourth family holds the works' round metalwork and finds.
## Each family uses one MultiMesh. Only the families used by a scene draw.

const CityLife := preload("res://scripts/city_life.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const KerbModels := preload("res://scripts/kerb_models.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const DigModels := preload("res://scripts/dig_models.gd")

## The shapes: the rider on his scooter, the rider beside it with the phone at his ear, the clamp (its plate
## faces -x, its middle at the wheel's), the lizak (the hand at its origin, both faces along z); the dog, the
## bag, a stall with its umbrella up and one with it down (they face -z, the seller stands behind); the digger
## without its arm, the boom and the stick with the bucket (each from its hinge along -z, BOOM and STICK m), the
## hole (its middle at the origin, the heap and the barrier along -z, the wall's side +x).
enum { RIDING, STOPPED, CLAMP, LIZAK, DOG, BAG, STALL_OPEN, STALL_SHUT, DIGGER, BOOM_ARM, STICK_ARM, HOLE,
		ROUND_METAL, BATH, BOOT, RAIL, OPEN_RING, CAST_LID, WORK_BOARD }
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

## The works use four shader shapes. Look bits select the round pieces and the rail within them.
const WORK_ALT := 16 << DigModels.ALT_LOOK
const WORK_ALPHA := [0, 1, 2, WORK_ALT, 2 + WORK_ALT, 1 + WORK_ALT, 3 + WORK_ALT]

static var _dig: ArrayMesh
static var _works: ArrayMesh

var _drawn: Array[MultiMeshInstance3D] = []
## What each family's draw holds, so that props which stand still are sent once.
var _sent: Array[PackedFloat32Array] = [[], [], [], []]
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
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		# Their shadows follow the quality level with the lamps' and signs' (main.gd _apply_extras).
		mmi.add_to_group(MapBuilder.SMALL_CASTERS)
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(Tiers.value(Tiers.level, "small_shadows", false)) \
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visible = false
		add_child(mmi)
		_drawn.append(mmi)
	visible = false


## Prop `i` in `shape` at `at` facing `yaw`, in `paint` (the rider's hoodie, the dog's coat,
## the umbrella). The round metalwork and finds can share a scene with the dig family.
func put(i: int, shape: int, at: Vector3, yaw: float, paint := Color.WHITE) -> void:
	if shape >= ROUND_METAL:
		_work_count = maxi(_work_count, i + 1)
		CityLife.put(_work_buf, i, at, yaw, Vector3.ONE, paint, WORK_ALPHA[shape - ROUND_METAL])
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
	if _sent[family] == buf and _drawn[family].multimesh.visible_instance_count == count:
		return
	_sent[family] = buf.duplicate()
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


## The police-stop and clamping props keep the stage's original shape order.
static func prop_mesh() -> ArrayMesh:
	return KerbModels.prop_mesh()


## The dog's chase and the queue share one batch.
static func yard_mesh() -> ArrayMesh:
	return KerbModels.yard_mesh()


## The four dig shapes share their original draw and keep the two animated hinge lengths.
static func dig_mesh() -> ArrayMesh:
	if _dig == null:
		var yard := Models.Shape.new()
		_dig_dressing(yard)
		_dig = DigModels.family([DigModels.digger(), DigModels.boom(BOOM), DigModels.stick(STICK), yard])
	return _dig


## The trench and its dressing stay on the ground at the original hole origin.
static func _dig_dressing(s: Models.Shape) -> void:
	var b := DigModels.Body.new()
	b.s = s
	DigModels.trench(b)
	DigModels.heap(b)
	DigModels.fence(b)
	DigModels.signs(b, SIGNAL_RED)
	DigModels.delineator(b, 0.44, false, SIGNAL_RED)
	DigModels.delineator(b, -1.98, true, SIGNAL_RED)


## The loose barrier uses the same unit box as its tumble and collision.
static func water_barrier(size: Vector3) -> ArrayMesh:
	return DigModels.water_barrier(size)


## Round stock, the open ring and lid; enamel and rail; the boot; the movable striped board.
static func works_mesh() -> ArrayMesh:
	if _works == null:
		var round_parts := DigModels.Body.new()
		DigModels.round_blank(round_parts)
		DigModels.tram_rail(round_parts)
		var enamel := DigModels.Body.new()
		DigModels.bath(enamel)
		DigModels.manhole_lid(enamel)
		var rubber := DigModels.Body.new()
		DigModels.boot(rubber)
		DigModels.manhole_ring(rubber)
		_works = DigModels.family([round_parts.s, enamel.s, rubber.s, DigModels.works_board(SIGNAL_RED, SIGNAL_WHITE)])
	return _works
