extends Node3D
## Reel actor, in metres, looking along -Z at rest. Parent to FilmMuscle and place
## at STAND_AT to synchronize the driver door with pose("get_in", progress).

const STAND_AT := Vector3(-1.27, 0.0, 0.18)
const ROOF_WRIST := Vector3(0.56, 1.359, 0.039)
const BODY: Array[Vector4] = [
	# (height above hips, half width, half depth, depth offset)
	Vector4(0.086, 0.161, 0.105, 0.007), Vector4(0.127, 0.181, 0.120, 0.006),
	Vector4(0.173, 0.176, 0.120, 0.012), Vector4(0.257, 0.184, 0.127, 0.010),
	Vector4(0.352, 0.207, 0.138, 0.005), Vector4(0.427, 0.229, 0.135, 0.003),
	Vector4(0.477, 0.216, 0.117, 0.005), Vector4(0.511, 0.158, 0.095, 0.005),
	Vector4(0.538, 0.080, 0.074, 0.006),
]
const HEAD_PROFILE: Array[Vector4] = [
	Vector4(0.018, 0.026, 0.037, -0.021), Vector4(0.038, 0.052, 0.057, -0.024),
	Vector4(0.066, 0.067, 0.067, -0.021), Vector4(0.100, 0.074, 0.078, -0.012),
	Vector4(0.133, 0.080, 0.081, 0.000), Vector4(0.167, 0.079, 0.082, 0.006),
	Vector4(0.195, 0.078, 0.077, 0.004), Vector4(0.223, 0.071, 0.067, 0.005),
	Vector4(0.244, 0.056, 0.048, 0.007), Vector4(0.257, 0.001, 0.001, 0.009),
]
const HAIR_PROFILE: Array[Vector4] = [
	Vector4(0.079, 0.072, 0.082, -0.015), Vector4(0.106, 0.080, 0.084, -0.009),
	Vector4(0.143, 0.085, 0.085, 0.002), Vector4(0.176, 0.086, 0.089, 0.003),
	Vector4(0.209, 0.084, 0.089, 0.003), Vector4(0.236, 0.079, 0.073, 0.003),
	Vector4(0.254, 0.067, 0.058, 0.001), Vector4(0.267, 0.045, 0.040, -0.005),
	Vector4(0.275, 0.0, 0.0, -0.014),
]
const THIGH_LENGTH := 0.432
const SHIN_LENGTH := 0.424
const JEAN_LEG: Array[Vector4] = [
	Vector4(-0.077, 0.061, 0.067, 0.0), Vector4(-0.013, 0.099, 0.101, 0.002),
	Vector4(0.100, 0.094, 0.091, 0.003), Vector4(0.235, 0.080, 0.080, 0.004),
	Vector4(0.365, 0.071, 0.071, 0.001), Vector4(0.409, 0.069, 0.069, 0.0),
	Vector4(0.447, 0.067, 0.067, 0.0), Vector4(0.491, 0.067, 0.067, -0.003),
	Vector4(0.571, 0.068, 0.067, -0.005), Vector4(0.683, 0.064, 0.063, -0.003),
	Vector4(0.782, 0.063, 0.062, 0.0), Vector4(0.828, 0.064, 0.063, 0.0),
]

# Profile facing screen-left from behind. The silhouette carries the bristles,
# shovel snout, ears, cloven hooves and a lifted tail at reel distance.
const BOAR: Array[Vector2] = [
	Vector2(-0.174, 0.267), Vector2(-0.176, 0.296), Vector2(-0.144, 0.306),
	Vector2(-0.120, 0.327), Vector2(-0.100, 0.339), Vector2(-0.111, 0.397),
	Vector2(-0.077, 0.383), Vector2(-0.057, 0.352), Vector2(-0.040, 0.386),
	Vector2(-0.044, 0.360), Vector2(-0.018, 0.392), Vector2(-0.021, 0.367),
	Vector2(0.008, 0.388), Vector2(0.005, 0.365), Vector2(0.029, 0.383),
	Vector2(0.026, 0.361), Vector2(0.054, 0.372), Vector2(0.052, 0.354),
	Vector2(0.085, 0.353), Vector2(0.116, 0.339), Vector2(0.139, 0.317),
	Vector2(0.158, 0.339), Vector2(0.169, 0.342), Vector2(0.162, 0.324),
	Vector2(0.146, 0.297), Vector2(0.138, 0.267), Vector2(0.110, 0.240),
	Vector2(0.122, 0.217), Vector2(0.149, 0.178), Vector2(0.141, 0.170),
	Vector2(0.123, 0.175), Vector2(0.094, 0.211), Vector2(0.079, 0.239),
	Vector2(0.061, 0.229), Vector2(0.071, 0.194), Vector2(0.049, 0.188),
	Vector2(0.042, 0.176), Vector2(0.025, 0.181), Vector2(0.040, 0.214),
	Vector2(0.029, 0.235), Vector2(-0.019, 0.228), Vector2(-0.055, 0.242),
	Vector2(-0.069, 0.204), Vector2(-0.084, 0.173), Vector2(-0.109, 0.174),
	Vector2(-0.096, 0.195), Vector2(-0.091, 0.230), Vector2(-0.117, 0.207),
	Vector2(-0.132, 0.206), Vector2(-0.126, 0.222), Vector2(-0.106, 0.250),
	Vector2(-0.121, 0.258), Vector2(-0.151, 0.255),
]

const CLOTH_SHADER := """shader_type spatial;
uniform vec4 cloth : source_color;
uniform vec2 quilting = vec2(17.0, 7.0);
uniform float ribbing = 0.0;
void fragment() {
	vec2 q = UV * quilting;
	vec2 diamonds = abs(fract(vec2(q.x + q.y, q.x - q.y)) - 0.5) * 2.0;
	float edge = max(diamonds.x, diamonds.y);
	float tuck = smoothstep(0.78, 1.0, edge);
	float ribs = UV.x * quilting.x;
	float wave = 0.5 + 0.5 * cos(ribs * 6.2831853) * (1.0 - smoothstep(0.20, 0.55, fwidth(ribs)));
	float ripples = mix(tuck, wave, ribbing);
	float puff = mix(1.0 - tuck, wave, ribbing);
	float stitch = smoothstep(0.92, 0.99, edge) * step(0.34, fract(q.y * 7.0));
	float bump = puff * 0.00135;
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 grad_x = cross(dy, NORMAL);
	vec3 grad_y = cross(NORMAL, dx);
	float det = dot(dx, grad_x);
	vec3 gradient = (dFdx(bump) * grad_x + dFdy(bump) * grad_y) * sign(det) / max(abs(det), 1e-10);
	NORMAL = normalize(NORMAL - gradient * min(1.0, 0.45 / max(length(gradient), 0.0001)));
	ALBEDO = cloth.rgb * (1.0 - 0.12 * ripples + 0.05 * stitch * (1.0 - ribbing));
	ROUGHNESS = mix(0.35 + 0.16 * tuck, 0.82, ribbing);
	SPECULAR = mix(0.58, 0.26, ribbing);
}
"""

# Entry keys in standing-origin space. Pelvis and feet are independent so the
# actor can plant a boot, clear the sill and swivel into the seat.
const ENTRY_TIMES := [0.0, 0.17, 0.34, 0.49, 0.65, 0.81, 1.0]
const HIPS: Array[Vector3] = [
	Vector3(-0.039, 0.951, 0.015), Vector3(-0.047, 0.888, 0.032),
	Vector3(-0.220, 0.878, -0.057), Vector3(-0.130, 0.774, -0.19),
	Vector3(0.250, 0.593, -0.203), Vector3(0.699, 0.517, -0.134),
	Vector3(0.799, 0.512, -0.129),
]
# (pitch, heading, lean)
const BODY_POSE: Array[Vector3] = [
	Vector3(-0.034, 0.03, -0.053), Vector3(-0.19, -0.46, -0.24),
	Vector3(-0.23, -0.72, -0.18), Vector3(-0.51, -1.43, -0.13),
	Vector3(-0.94, -1.48, -0.08), Vector3(-0.51, -0.57, 0.09),
	Vector3(-0.30, 0.0, -0.02),
]
const LEFT_BOOT: Array[Vector3] = [
	Vector3(-0.15, 0.112, -0.06), Vector3(-0.15, 0.112, -0.06),
	Vector3(-0.37, 0.112, 0.024), Vector3(-0.36, 0.112, 0.014),
	Vector3(-0.207, 0.112, -0.07), Vector3(0.43, 0.507, -0.51),
	Vector3(0.706, 0.423, -0.776),
]
const RIGHT_BOOT: Array[Vector3] = [
	Vector3(0.17, 0.112, 0.117), Vector3(0.17, 0.112, 0.117),
	Vector3(0.17, 0.112, 0.117), Vector3(0.25, 0.465, -0.43),
	Vector3(0.641, 0.452, -0.653), Vector3(0.912, 0.426, -0.726),
	Vector3(0.946, 0.423, -0.783),
]
const LEFT_WRIST: Array[Vector3] = [
	Vector3(-0.280, 0.892, -0.07), Vector3(-0.28, 0.858, -0.09),
	Vector3(-0.46, 0.842, -0.20), Vector3(-0.32, 0.80, -0.28),
	Vector3(-0.02, 0.777, -0.48), Vector3(0.43, 0.721, -0.58),
	Vector3(0.705, 0.747, -0.735),
]
const RIGHT_WRIST: Array[Vector3] = [
	ROOF_WRIST, Vector3(0.290, 0.779, 0.207), Vector3(-0.324, 0.804, 0.039),
	Vector3(0.29, 1.003, -0.525), Vector3(0.59, 0.831, -0.554),
	Vector3(0.99, 0.726, -0.58), Vector3(0.947, 0.745, -0.697),
]

var _torso: Node3D
var _hips: Node3D
var _head: Node3D
var _upper_arms: Array[Node3D] = []
var _forearms: Array[Node3D] = []
var _hands: Array[Node3D] = []
var _thighs: Array[Node3D] = []
var _shins: Array[Node3D] = []
var _denim: Array[Skeleton3D] = []
var _boots: Array[Node3D] = []


static func make() -> Node3D:
	var driver := new()
	driver.name = "FilmDriver"
	driver._build()
	driver.pose("stand", 0.0)
	return driver


## Stand time is in seconds. Entry time is normalized and can be scrubbed in either direction.
func pose(name: String, t: float) -> void:
	var entering := name == "get_in"
	if not entering and name != "stand":
		return
	var f := clampf(t, 0.0, 1.0) if entering else 0.0
	var breath := 0.0 if entering else 0.5 * sin(t * TAU / 3.85)
	_torso.position = _sample(HIPS, f) + Vector3(-0.006, 0.008, 0.004) * breath
	var turn := _sample(BODY_POSE, f) + Vector3(0.014, 0.023, 0.012) * breath
	_torso.rotation = turn
	_hips.position = _torso.position
	_hips.rotation = Vector3(turn.x * 0.24, turn.y, turn.z * 0.55)
	_head.rotation = Vector3(-0.12 * smoothstep(0.35, 0.62, f) * (1.0 - smoothstep(0.75, 0.9, f)),
			-0.11 + 0.23 * smoothstep(0.22, 0.57, f), 0.037)
	var feet := [_sample(LEFT_BOOT, f), _sample(RIGHT_BOOT, f)]
	var wrists := [_sample(LEFT_WRIST, f), _sample(RIGHT_WRIST, f)]
	var car := get_parent() as Node3D
	if car != null and car.has_method("set_door"):
		car.set_door(door_amount(f))
		if car.has_method("door_handle"):
			var grip := smoothstep(0.085, 0.17, f) * (1.0 - smoothstep(0.25, 0.36, f))
			if grip > 0.0:
				var handle: Vector3 = car.door_handle()
				wrists[1] = (wrists[1] as Vector3).lerp(transform.affine_inverse() * handle, grip)
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var hip := _hips.transform * Vector3(side * 0.107, -0.024, 0.0)
		var knee_hint := _hips.basis * Vector3(side * 0.20, 0.51 * smoothstep(0.38, 0.94, f), -1.0)
		_boots[i].position = _limb(_thighs[i], _shins[i], hip, feet[i], THIGH_LENGTH, SHIN_LENGTH, knee_hint)
		var thigh := _thighs[i].transform
		var shin := thigh.affine_inverse() * _shins[i].transform
		_denim[i].set_bone_pose_position(0, thigh.origin)
		_denim[i].set_bone_pose_rotation(0, thigh.basis.get_rotation_quaternion())
		_denim[i].set_bone_pose_position(1, shin.origin)
		_denim[i].set_bone_pose_rotation(1, shin.basis.get_rotation_quaternion())
		_boots[i].rotation.y = lerpf(side * -0.13, turn.y, smoothstep(0.25, 0.75, f))
		if i == 1:
			_boots[i].rotation.y *= 1.0 - smoothstep(0.71, 1.0, f)
		var shoulder := _torso.transform * Vector3(side * 0.206, 0.444, 0.003)
		var elbow_hint := _torso.basis * Vector3(side * 0.37, -0.61, 0.44)
		var hand := _limb(_upper_arms[i], _forearms[i], shoulder, wrists[i], 0.314, 0.280, elbow_hint)
		var along := (hand - _forearms[i].position).normalized()
		if i == 1:
			var roof := 1.0 - smoothstep(0.015, 0.14, f)
			along = along.lerp(Vector3(1.0, -0.027, -0.05).normalized(), roof).normalized()
		var forearm := _forearms[i].basis
		var palm := Basis(Quaternion(forearm.y, along)) * forearm
		_hands[i].transform = Transform3D(palm, hand)


static func door_amount(t: float) -> float:
	return smoothstep(0.17, 0.43, t) * (1.0 - smoothstep(0.83, 1.0, t))


static func _sample(values: Array[Vector3], t: float) -> Vector3:
	var i := 0
	while i < ENTRY_TIMES.size() - 2 and t > ENTRY_TIMES[i + 1]:
		i += 1
	return values[i].lerp(values[i + 1], smoothstep(ENTRY_TIMES[i], ENTRY_TIMES[i + 1], t))


static func _along(y: Vector3, x: Vector3) -> Basis:
	return Basis(x, y, x.cross(y))


## Two-bone solve. The pole is a direction from the bend axis, so the same
## joint can be posed facing the car or facing forward in the seat.
static func _limb(upper: Node3D, lower: Node3D, at: Vector3, target: Vector3,
		a: float, b: float, pole: Vector3) -> Vector3:
	var axis := (target - at).normalized()
	var reach := clampf(at.distance_to(target), absf(a - b) + 0.001, a + b - 0.001)
	var line := (a * a + reach * reach - b * b) / (2.0 * reach)
	var out := (pole - axis * pole.dot(axis)).normalized()
	var across := out.cross(axis).normalized()
	var joint := at + axis * line + out * sqrt(maxf(0.0, a * a - line * line))
	var end := at + axis * reach
	upper.transform = Transform3D(_along((joint - at).normalized(), across), at)
	lower.transform = Transform3D(_along((end - joint).normalized(), across), joint)
	return end


static func _node(parent: Node3D, label: String) -> Node3D:
	var node := Node3D.new()
	node.name = label
	parent.add_child(node)
	return node


static func _mesh(parent: Node3D, label: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = label
	mi.mesh = mesh
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _mat(color: Color, rough: float, metal := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = rough
	mat.metallic = metal
	return mat


static func _cloth(color: Color, pattern: Vector2, ribs := false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = CLOTH_SHADER
	mat.set_shader_parameter("cloth", color)
	mat.set_shader_parameter("quilting", pattern)
	mat.set_shader_parameter("ribbing", float(ribs))
	return mat


static func _point(ring: Vector4, a: float) -> Vector3:
	return Vector3(cos(a) * ring.y, ring.x, sin(a) * ring.z + ring.w)


## Elliptic sections with shaped fore/aft offsets and a small fabric fold across
## the rings. UVs follow the sleeve or body around its seam.
static func _loft(profile: Array[Vector4], around: int, fold := 0.0, knee := -1.0) -> ArrayMesh:
	var points := PackedVector3Array()
	var norms := PackedVector3Array()
	var uv := PackedVector2Array()
	var ids := PackedInt32Array()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var width := around + 1
	for i in profile.size():
		var p := profile[i]
		var shin_weight := smoothstep(knee - 0.078, knee + 0.078, p.x)
		for j in width:
			var a := TAU * j / around
			var radial := Vector3(cos(a), 0.0, sin(a))
			var tangent := Vector3(-sin(a) * p.y, 0.0, cos(a) * p.z)
			var rise := _point(profile[mini(i + 1, profile.size() - 1)], a) - _point(profile[maxi(i - 1, 0)], a)
			var ripple := fold * sin(a * 5.0 + i * 2.4) * sin(a * 2.0 - i)
			points.append(_point(p, a) + radial * ripple * minf(1.0, minf(p.y, p.z) / 0.055))
			norms.append(rise.cross(tangent).normalized())
			uv.append(Vector2(float(j) / around, inverse_lerp(profile[0].x, profile[-1].x, p.x)))
			if knee >= 0.0:
				bones.append_array(PackedInt32Array([0, 1, 0, 0]))
				weights.append_array(PackedFloat32Array([1.0 - shin_weight, shin_weight, 0.0, 0.0]))
			if i < profile.size() - 1 and j < around:
				var k := i * width + j
				ids.append_array(PackedInt32Array([k, k + 1, k + width + 1, k, k + width + 1, k + width]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = ids
	if knee >= 0.0:
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func _oval(parent: Node3D, label: String, at: Vector3, radii: Vector3, mat: Material) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 16
	sphere.rings = 9
	sphere.height = 2.0
	sphere.radius = 1.0
	var mi := _mesh(parent, label, sphere, mat)
	mi.position = at
	mi.scale = radii
	return mi


func _build() -> void:
	_torso = _node(self, "JacketAndHead")
	_hips = _node(self, "DenimHips")
	var cream := Color("#e5dbc4")
	var satin := _cloth(cream, Vector2(19, 7))
	var sleeve := _cloth(cream.darkened(0.025), Vector2(8, 4))
	var ribbed := _cloth(Color("#111217"), Vector2(37, 1), true)
	var denim := _mat(Color("#192439"), 0.98)
	denim.metallic_specular = 0.19
	var leather := _mat(Color("#a1846d"), 0.78)
	var soles := _mat(Color("#473a35"), 0.94)
	var laces := _mat(Color("#695747"), 0.93)
	var gloves := _mat(Color("#1b1c21"), 0.51)
	_mesh(_torso, "QuiltedSatin", _loft(BODY, 40, 0.002), satin)
	_mesh(_torso, "RibbedHem", _loft([
		Vector4(0.025, 0.150, 0.099, 0.009), Vector4(0.035, 0.165, 0.107, 0.009),
		Vector4(0.081, 0.168, 0.110, 0.007), Vector4(0.095, 0.167, 0.108, 0.007)], 32), ribbed)
	var collar := _mesh(_torso, "BlackStandCollar", _loft([
		Vector4(-0.028, 0.110, 0.091, 0.003), Vector4(-0.010, 0.101, 0.086, 0.005),
		Vector4(0.031, 0.080, 0.075, 0.008), Vector4(0.044, 0.074, 0.068, 0.009),
		Vector4(0.045, 0.067, 0.061, 0.009), Vector4(0.031, 0.063, 0.058, 0.009)], 32), ribbed)
	collar.position.y = 0.550
	collar.rotation.x = -0.25
	_mesh(_hips, "JeansSeat", _loft([
		Vector4(-0.135, 0.049, 0.041, 0.005), Vector4(-0.104, 0.126, 0.091, 0.013),
		Vector4(-0.062, 0.163, 0.104, 0.013), Vector4(0.001, 0.169, 0.105, 0.011),
		Vector4(0.054, 0.155, 0.096, 0.009), Vector4(0.081, 0.141, 0.089, 0.007)], 24), denim)
	_build_head()
	_insignia()

	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var suffix := "Left" if i == 0 else "Right"
		var upper := _node(self, "UpperArm" + suffix)
		var lower := _node(self, "Forearm" + suffix)
		var hand := _node(self, "Glove" + suffix)
		_upper_arms.append(upper)
		_forearms.append(lower)
		_hands.append(hand)
		_mesh(upper, "RoundedSleeve", _loft([
			Vector4(-0.092, 0.002, 0.003, 0.0), Vector4(-0.068, 0.068, 0.069, 0.0),
			Vector4(-0.010, 0.092, 0.090, 0.003), Vector4(0.083, 0.080, 0.077, 0.001),
			Vector4(0.194, 0.062, 0.065, -0.003), Vector4(0.280, 0.057, 0.060, 0.001),
			Vector4(0.323, 0.052, 0.054, 0.0), Vector4(0.352, 0.023, 0.022, 0.0)], 20, 0.003), sleeve)
		_mesh(lower, "PuffedForearm", _loft([
			Vector4(-0.039, 0.023, 0.027, 0.0), Vector4(-0.005, 0.056, 0.054, 0.0),
			Vector4(0.066, 0.061, 0.059, 0.002), Vector4(0.144, 0.054, 0.052, 0.0),
			Vector4(0.213, 0.050, 0.047, 0.0), Vector4(0.239, 0.040, 0.039, 0.0)], 20, 0.003), sleeve)
		_mesh(lower, "RibbedCuff", _loft([
			Vector4(0.222, 0.048, 0.046, 0.0), Vector4(0.246, 0.043, 0.041, 0.0),
			Vector4(0.285, 0.031, 0.032, 0.0)], 20), ribbed)
		_oval(hand, "Palm", Vector3(0.0, 0.038, 0.0), Vector3(0.031, 0.056, 0.021), gloves)
		for j in 4:
			_oval(hand, "Finger", Vector3((j - 1.5) * 0.015, 0.079 - absf(j - 1.2) * 0.005, -0.006),
					Vector3(0.0095, 0.028, 0.012), gloves)
		_oval(hand, "Thumb", Vector3(side * 0.027, 0.043, -0.012),
				Vector3(0.013, 0.024, 0.014), gloves).rotation.z = -side * 0.52

		var thigh := _node(self, "Thigh" + suffix)
		var shin := _node(self, "Shin" + suffix)
		var boot := _node(self, "Boot" + suffix)
		_thighs.append(thigh)
		_shins.append(shin)
		_boots.append(boot)
		_build_jean_leg(suffix, denim)
		_build_boot(boot, leather, soles, laces)


func _build_jean_leg(suffix: String, denim: Material) -> void:
	var rig := Skeleton3D.new()
	rig.name = "Denim" + suffix
	add_child(rig)
	rig.add_bone("Thigh")
	rig.add_bone("Shin")
	rig.set_bone_parent(1, 0)
	rig.set_bone_rest(1, Transform3D(Basis.IDENTITY, Vector3.UP * THIGH_LENGTH))
	var leg := _mesh(rig, "StraightLeg", _loft(JEAN_LEG, 24, 0.002, THIGH_LENGTH), denim)
	leg.skeleton = NodePath("..")
	leg.skin = rig.create_skin_from_rest_transforms()
	_denim.append(rig)


func _build_boot(boot: Node3D, leather: Material, soles: Material, laces: Material) -> void:
	_mesh(boot, "TanLeather", _loft([
		Vector4(-0.092, 0.054, 0.111, -0.053), Vector4(-0.076, 0.061, 0.131, -0.067),
		Vector4(-0.050, 0.061, 0.126, -0.067), Vector4(-0.030, 0.056, 0.104, -0.051),
		Vector4(-0.007, 0.050, 0.081, -0.023), Vector4(0.033, 0.048, 0.063, -0.007),
		Vector4(0.069, 0.049, 0.056, 0.0)], 24), leather)
	_mesh(boot, "WeltAndSole", _loft([
		Vector4(-0.112, 0.053, 0.124, -0.062), Vector4(-0.106, 0.062, 0.135, -0.067),
		Vector4(-0.086, 0.063, 0.135, -0.067), Vector4(-0.079, 0.060, 0.131, -0.067)], 24), soles)
	var eye_rows := [Vector2(-0.031, -0.151), Vector2(-0.017, -0.124), Vector2(0.001, -0.100),
			Vector2(0.019, -0.084), Vector2(0.038, -0.073)]
	for side: float in [-1.0, 1.0]:
		for j in eye_rows.size():
			var q: Vector2 = eye_rows[j]
			var at := Vector3(side * 0.021, q.x, q.y)
			_oval(boot, "Eyelet", at + Vector3(0.0, 0.0, 0.004), Vector3(0.0045, 0.0045, 0.0045), soles)
			if j + 1 < eye_rows.size():
				var next: Vector2 = eye_rows[j + 1]
				var to := Vector3(-at.x, next.x, next.y)
				var lace := _oval(boot, "CrossLace", at.lerp(to, 0.5) + Vector3(0.0, 0.0, -0.004),
						Vector3(0.0035, at.distance_to(to) * 0.56, 0.0035), laces)
				lace.quaternion = Quaternion(Vector3.UP, (to - at).normalized())


func _build_head() -> void:
	var skin := _mat(Color("#b28b73"), 0.81)
	var ear_shadow := _mat(Color("#8d6250"), 0.92)
	var hair := _mat(Color("#664e39"), 0.89)
	hair.vertex_color_use_as_albedo = true
	_head = _node(_torso, "Head")
	_head.position = Vector3(0.0, 0.564, 0.009)
	_mesh(_head, "NeckAndNape", _loft([
		Vector4(-0.050, 0.058, 0.057, 0.010), Vector4(0.007, 0.047, 0.049, 0.012),
		Vector4(0.047, 0.049, 0.052, 0.014), Vector4(0.092, 0.057, 0.054, 0.009)], 28), skin)
	_mesh(_head, "JawCheeksAndBrow", _loft(HEAD_PROFILE, 36), skin)
	var nose := _oval(_head, "Nose", Vector3(0.0, 0.113, -0.079), Vector3(0.015, 0.026, 0.020), skin)
	nose.rotation.x = -0.28
	for side: float in [-1.0, 1.0]:
		var ear := _oval(_head, "Ear", Vector3(side * 0.080, 0.112, 0.006), Vector3(0.016, 0.031, 0.019), skin)
		ear.rotation.z = side * -0.13
		ear.rotation.y = side * -0.30
		_oval(_head, "EarConcha", Vector3(side * 0.093, 0.111, 0.002), Vector3(0.004, 0.017, 0.010), ear_shadow)
	_mesh(_head, "TaperedSidePart", _hair_mesh(), hair)


static func _profile_at(profile: Array[Vector4], y: float) -> Vector4:
	var i := 0
	while i < profile.size() - 2 and y > profile[i + 1].x:
		i += 1
	return profile[i].lerp(profile[i + 1], clampf(inverse_lerp(profile[i].x, profile[i + 1].x, y), 0.0, 1.0))


## The cut follows the scalp at the nape, rises above each ear and thickens
## into a swept crown above the part. Separate ear and neck contours stay visible.
static func _hair_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[PackedVector3Array] = []
	var shades: Array[PackedFloat32Array] = []
	for i in 21:
		var t := i / 20.0
		var row := PackedVector3Array()
		var shade := PackedFloat32Array()
		for j in 65:
			var a := TAU * (j % 64) / 64.0
			var fore := -sin(a)
			var over_ear := 0.051 * exp(-pow((fore - 0.02) / 0.35, 2.0))
			var sideburn := 0.038 * exp(-pow((fore - 0.37) / 0.13, 2.0))
			var temple := smoothstep(0.16, 0.72, fore)
			var hairline := 0.081 + over_ear - sideburn + 0.117 * temple + 0.011 * cos(a) * temple
			var y := lerpf(hairline, 0.275, t)
			var ring := _profile_at(HAIR_PROFILE, y)
			var scalp := _point(_profile_at(HEAD_PROFILE, y), a)
			var cap := _point(ring, a)
			var sweep := smoothstep(0.193, 0.267, y)
			var part := exp(-pow((cos(a) + 0.56) / 0.13, 2.0)) * smoothstep(0.05, 0.8, fore)
			var strand := sin(a * 19.0 + t * 16.0) * 0.0017 * sin(PI * t)
			cap.x += 0.019 * sweep + cos(a) * strand
			cap.z += sin(a) * strand
			cap.y -= 0.004 * part * sin(PI * t)
			row.append(scalp.lerp(cap, smoothstep(0.0, 0.20, t)))
			shade.append(0.69 + 0.21 * smoothstep(0.089, 0.258, y) + 0.07 * sin(a * 19.0 + t * 16.0) - 0.13 * part)
		rows.append(row)
		shades.append(shade)
	for i in rows.size() - 1:
		for j in 64:
			for k: Vector2i in [Vector2i(i, j), Vector2i(i, j + 1), Vector2i(i + 1, j + 1),
					Vector2i(i, j), Vector2i(i + 1, j + 1), Vector2i(i + 1, j)]:
				var value := shades[k.x][k.y]
				st.set_color(Color(value, value, value, 1.0))
				st.add_vertex(rows[k.x][k.y])
	st.index()
	st.generate_normals()
	return st.commit()


static func _back(p: Vector2, height: float) -> Vector3:
	var y := 0.280 + (p.y - 0.280) * 1.5
	var ring := _profile_at(BODY, y)
	var angle := p.x * 1.5 / (ring.y + 0.035)
	return Vector3((ring.y + height) * sin(angle), y, ring.w + (ring.z + height) * cos(angle))


func _insignia() -> void:
	var tusk := PackedVector2Array([
		Vector2(-0.109, 0.272), Vector2(-0.138, 0.263), Vector2(-0.163, 0.266),
		Vector2(-0.180, 0.278), Vector2(-0.189, 0.304), Vector2(-0.174, 0.291),
		Vector2(-0.155, 0.280), Vector2(-0.133, 0.283), Vector2(-0.123, 0.290)])
	var border := SurfaceTool.new()
	border.begin(Mesh.PRIMITIVE_TRIANGLES)
	for outline in Geometry2D.offset_polygon(PackedVector2Array(BOAR), 0.0053):
		_embroider(border, outline, Color("#774018"), 0.0040)
	for outline in Geometry2D.offset_polygon(tusk, 0.003):
		_embroider(border, outline, Color("#774018"), 0.0100)
	border.generate_normals()
	var thread := _mat(Color.WHITE, 0.65)
	thread.vertex_color_use_as_albedo = true
	_mesh(_torso, "BoarOutline", border.commit(), thread)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_embroider(st, PackedVector2Array(BOAR), Color("#c48320"), 0.0065)
	_embroider(st, PackedVector2Array([
		Vector2(-0.058, 0.332), Vector2(0.001, 0.353), Vector2(0.079, 0.338),
		Vector2(0.120, 0.307), Vector2(0.110, 0.288), Vector2(0.064, 0.318),
		Vector2(0.014, 0.321), Vector2(-0.023, 0.300), Vector2(-0.055, 0.283)]), Color("#e9a82e"), 0.008)
	_embroider(st, PackedVector2Array([
		Vector2(-0.040, 0.247), Vector2(-0.024, 0.268), Vector2(0.025, 0.253),
		Vector2(0.067, 0.268), Vector2(0.099, 0.294), Vector2(0.085, 0.250),
		Vector2(0.034, 0.234), Vector2(-0.016, 0.235)]), Color("#99541d"), 0.008)
	_embroider(st, PackedVector2Array([
		Vector2(-0.176, 0.271), Vector2(-0.174, 0.296), Vector2(-0.150, 0.302),
		Vector2(-0.145, 0.281), Vector2(-0.159, 0.273)]), Color("#92511c"), 0.0085)
	_embroider(st, PackedVector2Array([
		Vector2(-0.102, 0.271), Vector2(-0.120, 0.264), Vector2(-0.133, 0.269),
		Vector2(-0.145, 0.292), Vector2(-0.131, 0.281), Vector2(-0.110, 0.284)]), Color("#eab64b"), 0.0095)
	_embroider(st, tusk, Color("#ffd680"), 0.012)
	_embroider(st, PackedVector2Array([
		Vector2(-0.115, 0.316), Vector2(-0.101, 0.324),
		Vector2(-0.090, 0.321), Vector2(-0.104, 0.308)]), Color("#693811"), 0.009)
	_embroider(st, PackedVector2Array([
		Vector2(-0.097, 0.382), Vector2(-0.073, 0.364), Vector2(-0.088, 0.357)]), Color("#92511c"), 0.009)
	var gold := _mat(Color.WHITE, 0.62, 0.08)
	gold.vertex_color_use_as_albedo = true
	gold.emission_enabled = true
	gold.emission = Color("#c98724")
	gold.emission_energy_multiplier = 0.055
	st.generate_normals()
	_mesh(_torso, "GoldWildBoarEmbroidery", st.commit(), gold)


static func _embroider(st: SurfaceTool, contour: PackedVector2Array, color: Color, relief: float) -> void:
	var indices := Geometry2D.triangulate_polygon(contour)
	for i in range(0, indices.size(), 3):
		_stitch_triangle(st, contour[indices[i]], contour[indices[i + 1]], contour[indices[i + 2]], color, relief, 0)


static func _stitch_triangle(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2,
		color: Color, relief: float, depth: int) -> void:
	if depth < 6 and maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) > 0.020:
		var ab := a.lerp(b, 0.5)
		var bc := b.lerp(c, 0.5)
		var ca := c.lerp(a, 0.5)
		_stitch_triangle(st, a, ab, ca, color, relief, depth + 1)
		_stitch_triangle(st, ab, b, bc, color, relief, depth + 1)
		_stitch_triangle(st, ca, bc, c, color, relief, depth + 1)
		_stitch_triangle(st, ab, bc, ca, color, relief, depth + 1)
		return
	for p: Vector2 in [a, c, b]:
		st.set_color((color * (0.97 + 0.04 * sin(p.x * 970.0 + p.y * 600.0))).srgb_to_linear())
		st.add_vertex(_back(p, relief))
