extends Node3D
## The people watching a 3D padel match: F's athletes in watching poses, baked small
## (tools/bake_padel3d_crowd.py), dressed one by one, drawn with one call per pose.
##   var crowd := Crowd.new(); add_child(crowd)
##   crowd.seat(Vector3(x, seat_height, z), toward, rng); crowd.finish()

const MODELS := preload("res://art/padel3d/crowd.glb")
const SHADER := preload("res://shaders/padel3d_crowd.gdshader")
## How many sitting poses there are near the court: sit_a twice, so fewer people clap at once.
const SITTING: Array[String] = ["sit_a", "sit_b", "lean", "sit_a", "sit_b", "clap"]
const TOPS: Array[Color] = [Color("#d8d4ca"), Color("#b9b2a2"), Color("#2f5f7f"), Color("#a8432f"), Color("#c0912f"),
	Color("#2c2d35"), Color("#5e7f55"), Color("#93506f"), Color("#34467a"), Color("#742831"), Color("#3d726b"), Color("#7f8b98")]

var tops: Array[Color] = TOPS
## Whether the near people throw shadows (one more call per pose in the shadow pass).
var shadows := true
## How far these people sink into the shade of the stand (0 to 1).
var hush := 0.0
## Built pose -> accumulated instances, instance-weighted triangles, and main-pass batches.
var batches := {}
var _places := {}


## Someone sitting: `at` is on the seat, `toward` the point they watch.
## A seating band may supply a fixed pose instead of picking from the front-row poses.
func seat(at: Vector3, toward: Vector3, rng: RandomNumberGenerator, pose := "") -> void:
	_add(SITTING[rng.randi() % SITTING.size()] if pose.is_empty() else pose, at, toward, rng)


## Someone standing on the ground at `at`.
func stand(at: Vector3, toward: Vector3, rng: RandomNumberGenerator, cheering := false, far := false) -> void:
	_add("far_cheer" if far else ("cheer" if cheering else "stand"), at, toward, rng)


func count() -> int:
	var n := 0
	for built: Vector3i in batches.values():
		n += built.x
	for pose: String in _places:
		n += (_places[pose] as Array).size()
	return n


func _add(pose: String, at: Vector3, toward: Vector3, rng: RandomNumberGenerator) -> void:
	var way := toward - at
	var size := rng.randf_range(0.92, 1.05)
	var basis := Basis(Vector3.UP, atan2(way.x, way.z) + rng.randf_range(-0.22, 0.22)).scaled(Vector3(size * rng.randf_range(0.96, 1.1), size, size))
	if not _places.has(pose):
		_places[pose] = []
	(_places[pose] as Array).append([Transform3D(basis, at), tops[rng.randi() % tops.size()],
		Color(rng.randf(), rng.randf(), rng.randf(), rng.randf())])


## Draws everyone added so far.
func finish() -> void:
	var models := MODELS.instantiate()
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("hush", hush)
	for pose: String in _places:
		var people: Array = _places[pose]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = (models.find_child(pose, true, false) as MeshInstance3D).mesh
		mm.instance_count = people.size()
		for i in people.size():
			mm.set_instance_transform(i, people[i][0])
			mm.set_instance_color(i, (people[i][1] as Color).srgb_to_linear())
			mm.set_instance_custom_data(i, people[i][2])
		var triangles := 0
		for i in mm.mesh.get_surface_count():
			var arrays := mm.mesh.surface_get_arrays(i)
			var indices: Variant = arrays[Mesh.ARRAY_INDEX]
			triangles += (indices.size() if indices != null and not indices.is_empty() else arrays[Mesh.ARRAY_VERTEX].size()) / 3
		var built: Vector3i = batches.get(pose, Vector3i.ZERO)
		batches[pose] = built + Vector3i(mm.instance_count, triangles * mm.instance_count, mm.mesh.get_surface_count())
		var n := MultiMeshInstance3D.new()
		n.name = pose if not has_node(NodePath(pose)) else "%s_%d" % [pose, get_child_count()]
		n.multimesh = mm
		n.material_override = mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows and not pose.begins_with("far") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
	_places.clear()
	models.free()
