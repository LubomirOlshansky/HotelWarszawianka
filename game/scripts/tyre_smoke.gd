extends MultiMeshInstance3D
## White smoke for the view from behind the car: from the back wheels while the rally car slides, and out of the smoke
## machines under the start's arch (rally_scene.gd, rally.gd). A ring of puffs in one drawing; the oldest gives way.
## The city's own drift evening has the same smoke over its floor (drift_stadium.gd), tied to its place and its tiers.

const Tiers := preload("res://scripts/tiers.gd")
const Access := preload("res://scripts/access.gd")

## The ring; a weak phone uses its first ones only (tiers.gd "drift_smoke").
const CAP := 64
const LIFE := 0.95
## The daylight and the tone map lift them: at paper white they read as golf balls.
const LIGHT := Color("#b4b0a8")
const SHADE := Color("#85827d")
## A puff's size (m) when it leaves the wheel and when it is gone, and how far it rises.
const FROM := 0.35
const TO := 0.95
const RISE := 0.55
## Metres of the car's way between two puffs: near enough for them to run into one bank.
const EVERY := 0.3
## Nearer to the camera than this (m) a puff shrinks: one before the lens is a boulder.
const LENS_M := 4.5
const WHEEL := Vector3(0.78, 0.15, 1.3)

## A place whose show is its smoke (drift_drive.gd) lights it on a weak phone too, with that tier's few puffs.
var always := false
## The ring's length, before it is in the tree: more than CAP where two cars smoke at once (one drawing for both). Only a
## tier without a cap of its own gives them all; a weak phone keeps its few.
var room := CAP

var _age := PackedFloat32Array()
var _at := PackedVector3Array()
var _going := PackedVector3Array()
var _big := PackedFloat32Array()
var _next := 0
var _left := 0.0
## Each car's metres since its last puff, and which wheel is next.
var _way := PackedFloat32Array([0.0, 0.0])
var _side := PackedFloat32Array([1.0, 1.0])


func _ready() -> void:
	# Solid puffs that shrink away, not see-through ones: those look like glass balls when low-poly, and each layer costs a
	# phone the whole patch of screen again.
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	var ball := _puff_mesh()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = ball
	mm.instance_count = room
	mm.visible_instance_count = 0
	multimesh = mm
	material_override = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	custom_aabb = AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0)  # the puffs move every frame; none alive, nothing is drawn
	_age.resize(room)
	_age.fill(LIFE)
	_at.resize(room)
	_going.resize(room)
	_big.resize(room)


## A lumpy ball of 48 triangles, light on top and grey below: its light is in its colours.
static func _puff_mesh() -> ArrayMesh:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 6
	ball.rings = 3
	var arrays := ball.get_mesh_arrays()
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var order: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for i in range(0, order.size(), 3):
		var mid := (at[order[i]] + at[order[i + 1]] + at[order[i + 2]]) / 3.0
		for k in 3:
			st.set_color(SHADE.lerp(LIGHT, clampf(mid.y * 1.3 + 0.55 + mid.x * 0.25, 0.0, 1.0)))
			st.add_vertex(at[order[i + k]])
	return st.commit()


## The car slides at `v` (m/s) for `dt` s: a puff every EVERY m, from one back wheel and then the other. `who`: which of
## two cars.
func slide(car: Transform3D, v: float, dt: float, big := 1.0, who := 0) -> void:
	_way[who] += v * dt
	if _way[who] < EVERY:
		return
	_way[who] = fmod(_way[who], EVERY)
	_side[who] = -_side[who]
	puff(car * (WHEEL * Vector3(_side[who], 1.0, 1.0)), Vector3.UP * RISE * big, big)


## One puff at `at` that goes `going` m in its life, `big` times the wheels' size.
func puff(at: Vector3, going: Vector3, big: float) -> void:
	if Access.calm or (Tiers.level < Tiers.HIGH and not always):
		return  # a weaker phone has no room for it
	var cap := clampi(int(Tiers.value(Tiers.level, "drift_smoke", room)), 1, room)
	_next = (_next + 1) % cap
	_age[_next] = 0.0
	_at[_next] = at
	_going[_next] = going
	_big[_next] = big
	_left = LIFE
	multimesh.visible_instance_count = cap


func clear() -> void:
	_age.fill(LIFE)
	_left = 0.0
	multimesh.visible_instance_count = 0


func _process(dt: float) -> void:
	if _left <= 0.0:
		return
	_left -= dt
	if _left <= 0.0:
		clear()
		return
	var cam := get_viewport().get_camera_3d()
	var eye := cam.global_position if cam != null else Vector3.INF
	for i in room:
		_age[i] = minf(_age[i] + dt, LIFE)
		var k := _age[i] / LIFE
		# It swells fast and then melts from the outside in.
		var size := lerpf(FROM, TO, minf(k * 3.0, 1.0)) * (1.0 - smoothstep(0.35, 1.0, k)) * _big[i] * (0.7 + 0.15 * float(i % 5))
		var at := _at[i] + _going[i] * k
		size *= smoothstep(1.0, LENS_M, at.distance_to(eye))
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(size * 1.2, size * 0.55, size)).rotated(Vector3.UP, i * 1.3), at))
