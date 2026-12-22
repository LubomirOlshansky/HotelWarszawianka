extends RefCounted
## Who plays in Kuba's story match, using the club's rigs with different silhouettes and dyes
## (padel3d_athlete.gdshader), with the colours of the same people in the pixel match: Kuba blond in
## orange, Prezes silver-haired and Pan Zbyszek in his white cap, both in cyan.

## Each dye is [painted colour, the colour to wear]; shades of the painted one keep their difference.
const PEOPLE := {
	"kuba": {"model": "leo", "dyes": [["e05732", "ff7a2a"], ["1d2434", "20283c"], ["1c1311", "c99a45"], ["915033", "e8b48e"]]},
	"prezes": {"model": "leo", "dyes": [["e05732", "1fb2cb"], ["1d2434", "16324a"], ["1c1311", "7d8187"], ["915033", "d9a07c"]]},
	"zbyszek": {"model": "alex", "dyes": [["f9f3e5", "27c4dc"], ["006c6e", "f2f2ec"], ["2c1e16", "5b5652"], ["e59e7a", "cf8e6c"]], "cap": true},
}
const MeshKit := preload("res://scripts/padel3d/mesh_kit.gd")


static func model(key: String) -> String:
	return str(PEOPLE[key]["model"]) if PEOPLE.has(key) else key


static func dress(key: String, mat: ShaderMaterial) -> void:
	if not PEOPLE.has(key):
		return
	var from := PackedVector3Array()
	var to := PackedVector3Array()
	for d: Array in PEOPLE[key]["dyes"]:
		for k in 2:
			var c := Color(str(d[k])).srgb_to_linear()
			(from if k == 0 else to).append(Vector3(c.r, c.g, c.b))
	mat.set_shader_parameter("dyed", true)
	mat.set_shader_parameter("dye_from", from)
	mat.set_shader_parameter("dye_to", to)


## Add the story head detail to the athlete's existing skinned surface.
static func shape(key: String, player: MeshInstance3D, bones: Skeleton3D) -> void:
	if key != "kuba" and key != "prezes":
		return
	var head := bones.get_bone_global_rest(bones.find_bone("head")).origin
	var kit := MeshKit.new()
	if key == "kuba":
		# A swept blond quiff, with the rear of each lock sunk into the original hair.
		kit.place = Transform3D(Basis(Vector3.FORWARD, -0.32), head + Vector3(-0.026, 0.305, -0.053))
		kit.blob(Vector3.ZERO, Vector3(0.082, 0.062, 0.071), 8, 12, Color(0.19, 0.12, 0.08, 0.4), 0.02, 2)
		kit.place.origin = head + Vector3(0.029, 0.292, -0.060)
		kit.blob(Vector3.ZERO, Vector3(0.061, 0.046, 0.064), 8, 12, Color(0.15, 0.10, 0.07, 0.4), 0.02, 3)
	else:
		_glasses(kit, head)
	var head_bind := -1
	for i in player.skin.get_bind_count():
		if player.skin.get_bind_name(i) == &"head":
			head_bind = i
			break
	if head_bind < 0:
		return
	var base: Array = player.mesh.surface_get_arrays(0)
	var detail: Array = kit.mesh().surface_get_arrays(0)
	var first := (base[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var count := (detail[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var uv := PackedVector2Array()
	uv.resize(count)
	uv.fill(base[Mesh.ARRAY_TEX_UV][0])
	var joints := PackedInt32Array()
	joints.resize(count * 4)
	var weights := PackedFloat32Array()
	weights.resize(count * 4)
	var tangents := PackedFloat32Array()
	tangents.resize(count * 4)
	var indices := PackedInt32Array()
	indices.resize(count)
	for i in count:
		joints[i * 4] = head_bind
		weights[i * 4] = 1.0
		var normal: Vector3 = detail[Mesh.ARRAY_NORMAL][i]
		var tangent := normal.cross(Vector3.UP if absf(normal.y) < 0.9 else Vector3.RIGHT).normalized()
		tangents[i * 4] = tangent.x
		tangents[i * 4 + 1] = tangent.y
		tangents[i * 4 + 2] = tangent.z
		tangents[i * 4 + 3] = 1.0
		indices[i] = first + i
	for attribute: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR]:
		base[attribute] += detail[attribute]
	if base[Mesh.ARRAY_TANGENT] != null:
		base[Mesh.ARRAY_TANGENT] += tangents
	base[Mesh.ARRAY_TEX_UV] += uv
	base[Mesh.ARRAY_BONES] += joints
	base[Mesh.ARRAY_WEIGHTS] += weights
	base[Mesh.ARRAY_INDEX] += indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, base)
	player.mesh = mesh


static func _glasses(kit: MeshKit, head: Vector3) -> void:
	var finish := Color(0.17, 0.22, 0.26, 0.6)
	var bridge := head + Vector3(0.0, 0.151, -0.126)
	for side: float in [-1.0, 1.0]:
		var center := bridge + Vector3(0.049 * side, -0.003, 0.0)
		var rim: Array[PackedVector3Array] = []
		for i in 16:
			var angle := TAU * i / 16.0
			var outward := Vector3(cos(angle), sin(angle), 0.0)
			var at := center + outward * Vector3(0.043, 0.025, 0.0)
			at.z += (at.x - head.x) * side * 0.24
			var section := PackedVector3Array()
			for j in 6:
				var roll := TAU * j / 6.0
				section.append(at + 0.0035 * (cos(roll) * outward + sin(roll) * Vector3.FORWARD))
			rim.append(section)
		for i in 16:
			var next := (i + 1) % 16
			for j in 6:
				var across := (j + 1) % 6
				kit.quad(rim[i][j], rim[next][j], rim[next][across], rim[i][across], finish)
		kit.tube(center + Vector3(0.043 * side, 0.003, 0.024),
			head + Vector3(0.101 * side, 0.153, 0.042), 0.0045, 0.003, 6, finish, false)
	kit.tube(bridge - Vector3(0.01, 0.0, 0.0), bridge + Vector3(0.01, 0.0, 0.0),
		0.004, 0.004, 6, finish, false)


## Pan Zbyszek's cap on the head bone: a crown, a button and a peak over the eyes.
static func hat(key: String, bones: Skeleton3D) -> void:
	if not PEOPLE.has(key) or not PEOPLE[key].has("cap"):
		return
	var head := bones.find_bone("head")
	if head < 0:
		return
	var st := SurfaceTool.new()
	var crown := SphereMesh.new()
	crown.is_hemisphere = true
	crown.radius = 0.112
	crown.height = 0.122
	crown.radial_segments = 20
	crown.rings = 6
	st.append_from(crown, 0, Transform3D(Basis.from_scale(Vector3(0.9, 0.95, 1.14)), Vector3.ZERO))
	var peak := CylinderMesh.new()
	peak.top_radius = 0.086
	peak.bottom_radius = 0.09
	peak.height = 0.009
	peak.radial_segments = 20
	st.append_from(peak, 0, Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0.0, 0.004, -0.128)))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#f4f4f0")
	mat.roughness = 0.85
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = mat
	var at := BoneAttachment3D.new()
	bones.add_child(at)
	at.bone_idx = head
	at.add_child(n)
	# The crown of the head in the pose the model was painted in, put in the bone's own frame.
	var top := bones.get_bone_global_rest(head)
	n.transform = top.affine_inverse() * Transform3D(Basis.IDENTITY, Vector3(top.origin.x, TOP, SET_BACK))


const TOP := 1.752
const SET_BACK := 0.005
