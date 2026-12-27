extends Node3D
## The people watching a 3D padel match: small people of plain boxes (F 2026-12-25: square spectators, "why
## load the processor"), one mesh for all who sit and one for all who stand, so a band of rows costs one or
## two draws. They are dressed one by one by their instance data; the shader moves them: every head follows
## the ball, some clap, and after a good point the arms go up.
##   var crowd := Crowd.new(); add_child(crowd)
##   crowd.seat(Vector3(x, seat_height, z), toward, rng); crowd.finish()

const SHADER := preload("res://shaders/padel3d_crowd.gdshader")
## match3d.gd tells everyone here where the ball is.
const GROUP := &"padel3d_crowd"
const TOPS: Array[Color] = [Color("#d8d4ca"), Color("#b9b2a2"), Color("#2f5f7f"), Color("#a8432f"), Color("#c0912f"),
	Color("#2c2d35"), Color("#5e7f55"), Color("#93506f"), Color("#34467a"), Color("#742831"), Color("#3d726b"), Color("#7f8b98")]
## What a box is (padel3d_crowd.gdshader): it says the colour.
const SKIN := 0
const HAIR := 1
const TOP := 2
const TROUSERS := 3
const SHOES := 4
const SHIN := 5
const EYES := 6
## What moves a box: nothing, the neck, the left or the right shoulder.
const STILL := 0
const NECK := 1
const LEFT := 2
const RIGHT := 3
## The hips stand this high off the ground, or on the seat.
const STANDING := 0.80

static var _shapes: Dictionary[String, ArrayMesh] = {}

var tops: Array[Color] = TOPS
## Whether the near people throw shadows (one more call per mesh in the shadow pass).
var shadows := true
## How far these people sink into the shade of the stand (0 to 1).
var hush := 0.0
## Mesh name -> instances, their triangles together, and main-pass batches.
var batches := {}
var _places := {}
var _mat: ShaderMaterial


## Someone sitting: `at` is on the seat, `toward` the point they watch. `far` leaves the face out.
func seat(at: Vector3, toward: Vector3, rng: RandomNumberGenerator, far := false) -> void:
	_add("far_sit" if far else "sit", at, toward, rng)


## Someone standing on the ground at `at`.
func stand(at: Vector3, toward: Vector3, rng: RandomNumberGenerator, far := false) -> void:
	_add("far_stand" if far else "stand", at, toward, rng)


func count() -> int:
	var n := 0
	for built: Vector3i in batches.values():
		n += built.x
	for pose: String in _places:
		n += (_places[pose] as Array).size()
	return n


## Where the ball is, for the heads, and how good the last point was (0 to 1), for the arms.
func watch(ball: Vector3, joy: float) -> void:
	_mat.set_shader_parameter("ball", ball)
	_mat.set_shader_parameter("joy", joy)


func _add(pose: String, at: Vector3, toward: Vector3, rng: RandomNumberGenerator) -> void:
	var way := toward - at
	var size := rng.randf_range(0.92, 1.05)
	var turn := Basis(Vector3.UP, atan2(way.x, way.z) + rng.randf_range(-0.22, 0.22)).scaled(Vector3(size * rng.randf_range(0.96, 1.1), size, size))
	if not _places.has(pose):
		_places[pose] = []
	(_places[pose] as Array).append([Transform3D(turn, at), tops[rng.randi() % tops.size()],
		Color(rng.randf(), rng.randf(), rng.randf(), rng.randf())])


## Draws everyone added so far.
func finish() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter("hush", hush)
	add_to_group(GROUP)
	for pose: String in _places:
		var people: Array = _places[pose]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = _shape(pose)
		mm.instance_count = people.size()
		for i in people.size():
			mm.set_instance_transform(i, people[i][0])
			mm.set_instance_color(i, (people[i][1] as Color).srgb_to_linear())
			mm.set_instance_custom_data(i, people[i][2])
		batches[pose] = Vector3i(people.size(), mm.mesh.surface_get_array_len(0) / 3 * people.size(), 1)
		var n := MultiMeshInstance3D.new()
		n.name = pose
		n.multimesh = mm
		n.material_override = _mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows and not pose.begins_with("far") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
	_places.clear()


# --- the two people ---------------------------------------------------------------------------------

static func _shape(pose: String) -> ArrayMesh:
	if not _shapes.has(pose):
		_shapes[pose] = Builder.new().person(pose.ends_with("stand"), pose.begins_with("far"))
	return _shapes[pose]


## One person of boxes who looks along +z. The arms hang; the shader lifts them.
class Builder:
	var _v := PackedVector3Array()
	var _n := PackedVector3Array()
	var _uv := PackedVector2Array()
	var _uv2 := PackedVector2Array()
	var _hip := 0.0

	func person(standing: bool, far: bool) -> ArrayMesh:
		_hip = STANDING if standing else 0.0
		for side: float in [-1.0, 1.0]:
			if standing:
				_box(Vector3(0.09 * side, -0.24, 0.0), Vector3(0.15, 0.5, 0.17), TROUSERS)
				_box(Vector3(0.09 * side, -0.60, 0.0), Vector3(0.12, 0.26, 0.13), SHIN)
				_box(Vector3(0.09 * side, -0.76, 0.05), Vector3(0.14, 0.09, 0.26), SHOES)
			else:
				_box(Vector3(0.10 * side, 0.03, 0.22), Vector3(0.16, 0.16, 0.44), TROUSERS)
				_box(Vector3(0.10 * side, -0.20, 0.39), Vector3(0.12, 0.34, 0.12), SHIN)
				if not far:
					_box(Vector3(0.10 * side, -0.41, 0.44), Vector3(0.14, 0.09, 0.25), SHOES)
			var arm := LEFT if side < 0.0 else RIGHT
			_box(Vector3(0.255 * side, 0.36, 0.0), Vector3(0.12, 0.30, 0.14), TOP, 0.88, arm)
			_box(Vector3(0.255 * side, 0.11, 0.0), Vector3(0.10, 0.24, 0.11), SKIN, 1.0, arm)
		_box(Vector3(0.0, 0.24, 0.0), Vector3(0.38, 0.56, 0.24), TOP)
		_box(Vector3(0.0, 0.71, 0.0), Vector3(0.36, 0.34, 0.34), SKIN, 1.0, NECK)
		_box(Vector3(0.0, 0.885, -0.012), Vector3(0.40, 0.10, 0.38), HAIR, 1.0, NECK)
		_box(Vector3(0.0, 0.75, -0.17), Vector3(0.39, 0.24, 0.07), HAIR, 0.9, NECK)
		if not far:
			for side: float in [-1.0, 1.0]:
				_box(Vector3(0.085 * side, 0.73, 0.172), Vector3(0.05, 0.085, 0.012), EYES, 1.0, NECK)
			_box(Vector3(0.0, 0.62, 0.172), Vector3(0.11, 0.026, 0.012), EYES, 1.0, NECK)
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = _v
		a[Mesh.ARRAY_NORMAL] = _n
		a[Mesh.ARRAY_TEX_UV] = _uv
		a[Mesh.ARRAY_TEX_UV2] = _uv2
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		# The arms go up and the feet leave the ground after the box was measured.
		m.custom_aabb = AABB(Vector3(-0.6, -0.5, -0.6), Vector3(1.2, 2.7, 1.2))
		return m

	## `at` is measured from the hips. No box has a bottom: nobody sees it from the court's cameras.
	func _box(at: Vector3, size: Vector3, part: int, shade := 1.0, joint := STILL) -> void:
		var mid := at + Vector3(0.0, _hip, 0.0)
		for face: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.BACK, Vector3.FORWARD, Vector3.DOWN]:
			if face == Vector3.DOWN and joint != LEFT and joint != RIGHT:
				continue
			var u := Vector3(face.y, face.z, face.x).abs()
			var w := face.cross(u)
			var c: Array[Vector3] = []
			for k: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)]:
				c.append(mid + (face + u * k.x + w * k.y) * size * 0.5)
			for i: int in [0, 1, 2, 0, 2, 3]:
				_v.append(c[i])
				_n.append(face)
				_uv.append(Vector2(part / 8.0, shade))
				_uv2.append(Vector2(joint, _hip))
