extends RefCounted
## Who plays: Kuba, and the five pairs of the cup (padel_pairs.gd), on the club's four rigs with their
## own dyes (padel3d_athlete.gdshader) and one thing on the head that names them from across the court,
## in the colours of the same people in the pixel match. Everything `on` a head is built into the
## athlete's own surface, so it costs no draw.

## Each dye is [painted colour, the colour to wear]; shades of the painted one keep their difference.
const PEOPLE := {
	"kuba": {"model": "leo", "dyes": [["e05732", "ff7a2a"], ["1d2434", "20283c"], ["1c1311", "c99a45"], ["915033", "e8b48e"]]},
	"prezes": {"model": "leo", "dyes": [["e05732", "1fb2cb"], ["1d2434", "16324a"], ["1c1311", "7d8187"], ["915033", "d9a07c"]]},
	"zbyszek": {"model": "alex", "dyes": [["f9f3e5", "27c4dc"], ["006c6e", "f2f2ec"], ["2c1e16", "5b5652"], ["e59e7a", "cf8e6c"]], "cap": true},
	"kasia": {"model": "mia", "dyes": [["0a8a86", "ff8fc0"], ["ffffeb", "ffffff"], ["36231b", "7a3f24"], ["bf7b53", "efbd98"]],
		"on": [["bun", "6b3620"]]},
	"tomek": {"model": "alex", "dyes": [["f9f3e5", "b9a4ea"], ["006c6e", "4a3f73"], ["2c1e16", "4a3324"], ["e59e7a", "eab892"]],
		"on": [["glasses", ""]]},
	"seba": {"model": "leo", "dyes": [["e05732", "3f4452"], ["1d2434", "e8e8ea"], ["1c1311", "2a201a"], ["915033", "dfa27c"]],
		"on": [["cap", "f0f0f0"]]},
	"mati": {"model": "leo", "dyes": [["e05732", "d8263c"], ["1d2434", "23262e"], ["1c1311", "8a5a2c"], ["915033", "e8b48e"]],
		"on": [["cap_back", "17191f"]]},
	"halina": {"model": "ines", "dyes": [["ff683d", "f7e7c4"], ["fff2de", "2fa894"], ["a35f2f", "c9c6cf"], ["efab86", "eab999"]],
		"on": [["bun", "c4c1ca"], ["visor", "ff8fb1"]]},
	"heniek": {"model": "alex", "dyes": [["f9f3e5", "e2c14a"], ["006c6e", "7a4a24"], ["2c1e16", "b9b6b0"], ["e59e7a", "d99873"]],
		"on": [["bucket", "f6f1dc"], ["moustache", "d5d2ca"]]},
	"oliwka": {"model": "ines", "dyes": [["ff683d", "39e0ff"], ["fff2de", "ff70c2"], ["a35f2f", "f0cf7a"], ["efab86", "e6a980"]],
		"on": [["band", "39e0ff"]]},
	"kamerzysta": {"model": "alex", "dyes": [["f9f3e5", "26262e"], ["006c6e", "ff3f9e"], ["2c1e16", "1b1614"], ["e59e7a", "c98a64"]],
		"on": [["band", "15161c"], ["camera", "15161c"]]},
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


## Add what the player wears on the head to the athlete's existing skinned surface.
static func shape(key: String, player: MeshInstance3D, bones: Skeleton3D) -> void:
	var on: Array = PEOPLE[key].get("on", []) if PEOPLE.has(key) else []
	if on.is_empty() and key != "kuba" and key != "prezes":
		return
	var head := bones.get_bone_global_rest(bones.find_bone("head")).origin
	var kit := MeshKit.new()
	if key == "kuba":
		# A swept blond quiff, with the rear of each lock sunk into the original hair.
		kit.place = Transform3D(Basis(Vector3.FORWARD, -0.32), head + Vector3(-0.026, 0.305, -0.053))
		kit.blob(Vector3.ZERO, Vector3(0.082, 0.062, 0.071), 8, 12, Color(0.19, 0.12, 0.08, 0.4), 0.02, 2)
		kit.place.origin = head + Vector3(0.029, 0.292, -0.060)
		kit.blob(Vector3.ZERO, Vector3(0.061, 0.046, 0.064), 8, 12, Color(0.15, 0.10, 0.07, 0.4), 0.02, 3)
	elif key == "prezes":
		_glasses(kit, head)
	var head_bind := -1
	for i in player.skin.get_bind_count():
		if player.skin.get_bind_name(i) == &"head":
			head_bind = i
			break
	if head_bind < 0:
		return
	# The rigs differ in size: the skin knows where the head really is, and the heads grow with the bodies.
	var at := player.skin.get_bind_pose(head_bind).affine_inverse().origin
	for thing: Array in on:
		kit.place = Transform3D(Basis.from_scale(Vector3.ONE * at.y / RIG_HEAD), at - Vector3(0.0, 0.057, 0.0))
		_wear(kit, str(thing[0]), str(thing[1]))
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


## One thing on a head, in its own space: the eyes are at 0.15 m, the crown at 0.29.
static func _wear(kit: MeshKit, what: String, colour: String) -> void:
	# Alpha is the shader's material number: 0.6 (leather) keeps the colour as it is given.
	var c := Color(Color(colour), 0.6) if colour != "" else Color.WHITE
	match what:
		"glasses":
			_glasses(kit, Vector3.ZERO)
		"cap", "cap_back":
			var front := -1.0 if what == "cap" else 1.0
			_ball(kit, Vector3(0.0, 0.226, 0.006), Vector3(0.120, 0.118, 0.142), 8, 14, c)
			_ball(kit, Vector3(0.0, 0.222, 0.162 * front), Vector3(0.088, 0.011, 0.082), 4, 12, c)
		"visor":
			_ball(kit, Vector3(0.0, 0.215, 0.004), Vector3(0.108, 0.024, 0.128), 5, 14, c)
			_ball(kit, Vector3(0.0, 0.212, -0.150), Vector3(0.090, 0.010, 0.084), 4, 12, c)
		"bucket":
			_ball(kit, Vector3(0.0, 0.236, 0.004), Vector3(0.114, 0.106, 0.134), 6, 12, c)
			kit.tube(Vector3(0.0, 0.198, 0.0), Vector3(0.0, 0.236, 0.0), 0.190, 0.120, 14, c, false)
			kit.tube(Vector3(0.0, 0.236, 0.0), Vector3(0.0, 0.198, 0.0), 0.118, 0.188, 14, c.darkened(0.25), false)
		"band":
			_ball(kit, Vector3(0.0, 0.213, 0.002), Vector3(0.106, 0.026, 0.127), 5, 14, c)
		"camera":
			kit.box(Vector3(-0.036, 0.206, -0.178), Vector3(0.036, 0.256, -0.112), c)
			kit.tube(Vector3(0.012, 0.231, -0.178), Vector3(0.012, 0.231, -0.190), 0.017, 0.017, 10, Color(0.45, 0.75, 0.9, 0.6))
			kit.box(Vector3(-0.030, 0.240, -0.182), Vector3(-0.018, 0.250, -0.176), Color(1.0, 0.12, 0.12, 0.6))
		"bun":
			_ball(kit, Vector3(0.0, 0.298, 0.058), Vector3(0.055, 0.050, 0.055), 6, 10, c)
		"moustache":
			for side: float in [-1.0, 1.0]:
				_ball(kit, Vector3(0.019 * side, 0.090, -0.127), Vector3(0.024, 0.011, 0.013), 5, 8, c)


## A round thing seen from outside: MeshKit's blob is wound the other way, so it is built mirrored.
static func _ball(kit: MeshKit, at: Vector3, size: Vector3, rings: int, sides: int, c: Color) -> void:
	var was := kit.place
	kit.place = was * Transform3D(Basis.from_scale(Vector3(-1.0, 1.0, 1.0)), Vector3.ZERO)
	kit.blob(Vector3(-at.x, at.y, at.z), size, rings, sides, c)
	kit.place = was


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
## How high the head bone is on the rig these things were measured on.
const RIG_HEAD := 1.66
const SET_BACK := 0.005
