extends RefCounted
## Who plays in Kuba's story match, made from the club's two men by dyeing their clothes, hair and skin
## (padel3d_athlete.gdshader), with the colours of the same people in the pixel match: Kuba blond in
## orange, Prezes silver-haired and Pan Zbyszek in his white cap, both in cyan.

## Each dye is [painted colour, the colour to wear]; shades of the painted one keep their difference.
const PEOPLE := {
	"kuba": {"model": "leo", "dyes": [["e05732", "ff7a2a"], ["1d2434", "20283c"], ["1c1311", "c99a45"], ["915033", "e8b48e"]]},
	"prezes": {"model": "leo", "dyes": [["e05732", "1fb2cb"], ["1d2434", "16324a"], ["1c1311", "7d8187"], ["915033", "d9a07c"]]},
	"zbyszek": {"model": "alex", "dyes": [["f9f3e5", "27c4dc"], ["006c6e", "f2f2ec"], ["2c1e16", "5b5652"], ["e59e7a", "cf8e6c"]], "cap": true},
}
## Which paint each dye may touch: the shirt, its trim and the shorts are knit (0), then hair (2), skin (1).
const KINDS: Array[int] = [0, 0, 2, 1]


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
