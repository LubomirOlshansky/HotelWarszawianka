extends Node3D
## Reel actor in metres facing -Z. Parent to FilmMuscle at STAND_AT.
const Surface := preload("res://tools/film_surface.gd")
const STAND_AT := Vector3(-1.27, 0.0, 0.18)
const ROOF_WRIST := Vector3(0.597, 1.363, 0.039)
const ARM := 0.316
const FOREARM := 0.274
const THIGH := 0.434
const SHIN := 0.423
const HIP := Vector3(0.088, -0.017, 0)
const SHOULDER := Vector3(0.182, 0.431, 0)
const EMBROIDERY := "res://tools/film_boar.png"

# UV is measured on the uncrumpled pattern in metres. The gold has its own
# relief and gloss, but uses the same normals and folds as the satin beneath.
const SATIN := """shader_type spatial;
uniform sampler2D silk : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform bool back_panel;
void fragment() {
	// Two bias seams per diamond. Filter the narrow groove in screen space.
	vec2 q = UV / vec2(0.096, 0.126);
	vec2 bias = vec2(q.x + q.y, q.x - q.y);
	vec2 d = abs(fract(bias + 0.5) - 0.5);
	float edge = min(d.x, d.y);
	vec2 pixel = fwidth(bias);
	float width = max(0.032, 0.65 * max(pixel.x, pixel.y));
	float tuck = (1.0 - smoothstep(0.0, width, edge)) * (0.032 / width);
	// Leave room for the snout at the right armhole.
	vec2 art = vec2((UV.x + 0.005) / 0.378 + 0.5, (0.520 - UV.y) / 0.475);
	vec4 thread = texture(silk, art);
	float mask = back_panel && abs(art.x - 0.5) < 0.5 ? thread.a : 0.0;
	vec2 loft = sin(d * 3.14159);
	float groove = 1.0 - smoothstep(0.0, 0.05, edge);
	float h = (0.002 * loft.x * loft.y - 0.00045 * groove) * (1.0 - 0.65 * mask) + 0.00085 * mask;
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 gx = cross(dy, NORMAL);
	vec3 gy = cross(NORMAL, dx);
	float det = dot(dx, gx);
	vec3 slope = (gx * dFdx(h) + gy * dFdy(h)) * sign(det) / max(abs(det), 1e-10);
	NORMAL = normalize(NORMAL - slope * min(1.0, 0.2 / max(length(slope), 0.001)));
	vec3 satin = vec3(0.65, 0.575, 0.445) * (1.0 - 0.36 * tuck);
	ALBEDO = mix(satin, thread.rgb * 0.82, mask);
	ROUGHNESS = mix(0.39 + 0.14 * tuck, 0.45, mask);
	SPECULAR = 0.48;
	METALLIC = 0.12 * mask;
}
"""

const KNIT := """shader_type spatial;
void fragment() {
	float w = UV.x * 268.0;
	float rib = cos(6.283185 * w) * (1.0 - smoothstep(0.15, 0.58, fwidth(w)));
	ALBEDO = vec3(0.009, 0.009, 0.012) * (1.0 + 0.44 * rib);
	ROUGHNESS = 0.86 - 0.06 * rib;
}
"""

# Entry keys in standing-origin space. Pelvis and feet are independent so the
# actor can plant a boot, clear the sill and swivel into the seat.
const ENTRY_TIMES := [0.0, 0.17, 0.263, 0.34, 0.49, 0.65, 0.81, 1.0]
const HIPS: Array[Vector3] = [
	Vector3(-0.106, 0.964, 0.015), Vector3(-0.047, 0.888, 0.236),
	Vector3(-0.184, 0.876, 0.726),
	Vector3(-0.253, 0.893, 0.492), Vector3(-0.159, 0.706, 0.056),
	Vector3(0.250, 0.593, -0.203), Vector3(0.699, 0.498, -0.134),
	Vector3(0.818, 0.490, -0.129),
]
# (pitch, heading, lean)
const BODY_POSE: Array[Vector3] = [
	Vector3(-0.034, 0.03, -0.053), Vector3(-0.19, -0.46, -0.24),
	Vector3(-0.258, -0.431, -0.088),
	Vector3(-0.23, -0.72, -0.18), Vector3(-0.703, -1.43, -0.13),
	Vector3(-0.94, -1.48, -0.08), Vector3(-0.51, -0.57, 0.09),
	Vector3(-0.30, 0.0, -0.02),
]
const LEFT_BOOT: Array[Vector3] = [
	Vector3(-0.243, 0.112, -0.06), Vector3(-0.296, 0.112, 0.561),
	Vector3(-0.296, 0.112, 0.561),
	Vector3(-0.369, 0.112, 0.32), Vector3(-0.36, 0.112, 0.014),
	Vector3(-0.207, 0.112, -0.07), Vector3(0.43, 0.507, -0.51),
	Vector3(0.706, 0.423, -0.776),
]
const RIGHT_BOOT: Array[Vector3] = [
	Vector3(0.045, 0.112, 0.089), Vector3(0.045, 0.112, 0.089),
	Vector3(-0.046, 0.112, 0.739), Vector3(-0.046, 0.112, 0.739), Vector3(0.25, 0.465, -0.43),
	Vector3(0.641, 0.452, -0.653), Vector3(0.912, 0.426, -0.726),
	Vector3(0.946, 0.423, -0.783),
]
const LEFT_WRIST: Array[Vector3] = [
	Vector3(-0.384, 0.857, -0.07), Vector3(-0.28, 0.858, -0.09),
	Vector3(-0.514, 0.841, 0.532), Vector3(-0.46, 0.842, 0.278), Vector3(-0.32, 0.80, -0.28),
	Vector3(-0.02, 0.777, -0.48), Vector3(0.43, 0.721, -0.58),
	Vector3(0.654, 0.818, -0.588),
]
const RIGHT_WRIST: Array[Vector3] = [
	ROOF_WRIST, Vector3(0.290, 0.779, 0.207), Vector3(-0.153, 0.862, 0.321), Vector3(-0.456, 0.819, 0.112),
	Vector3(0.29, 1.003, -0.525), Vector3(0.59, 0.831, -0.554),
	Vector3(0.99, 0.726, -0.58), Vector3(0.981, 0.818, -0.588),
]

var _torso: Node3D
var _head: Node3D
var _hands: Array[Node3D] = []
var _feet: Array[Node3D] = []
var _rig: Skeleton3D


static func make() -> Node3D:
	var driver := new()
	driver.name = "FilmDriver"
	driver._build()
	driver.pose("stand", 0)
	return driver


static func door_amount(t: float) -> float:
	return smoothstep(0.17, 0.43, t) * (1.0 - smoothstep(0.83, 1, t))


static func _sample(values: Array[Vector3], t: float) -> Vector3:
	var i := 0
	while i < ENTRY_TIMES.size() - 2 and t > ENTRY_TIMES[i + 1]:
		i += 1
	return values[i].lerp(values[i + 1], smoothstep(ENTRY_TIMES[i], ENTRY_TIMES[i + 1], t))


# Independent bones transform pattern space directly. Transport the frame
# through the bend to avoid spinning the sleeve or trouser seam at the joint.
static func _bend(start: Vector3, target: Vector3, pole: Vector3, a: float, b: float, frame: Basis) -> Array[Transform3D]:
	var axis := start.direction_to(target)
	var d := clampf(start.distance_to(target), absf(a - b) + 0.001, a + b - 0.0001)
	var m := (d * d + a * a - b * b) / (2 * d)
	var joint := start + axis * m + pole.slide(axis).normalized() * sqrt(maxf(0, a * a - m * m))
	var end := start + axis * d
	var upper := Basis(Quaternion(-frame.y, start.direction_to(joint))) * frame
	var lower := Basis(Quaternion(-upper.y, joint.direction_to(end))) * upper
	return [Transform3D(upper, start), Transform3D(lower, joint), Transform3D(lower, end)]


func _bone(index: int, world: Transform3D, rest := Transform3D.IDENTITY) -> void:
	_rig.set_bone_pose(index, world * rest.affine_inverse())


func pose(name: String, t: float) -> void:
	if name != "stand" and name != "get_in":
		return
	var f := clampf(t, 0, 1) if name == "get_in" else 0.0
	var breath := sin(TAU * t / 3.85) if name == "stand" else 0.0
	var turn := _sample(BODY_POSE, f) + breath * Vector3(0.007, 0.011, 0.006)
	var seat := Transform3D(Basis.from_euler(turn * Vector3(0.25, 1, 0.48)), _sample(HIPS, f))
	_torso.transform = Transform3D(Basis.from_euler(turn), seat.origin + Vector3(-0.003, 0.003, 0.002) * breath)
	_head.rotation = Vector3(-0.043 - 0.17 * smoothstep(0.36, 0.6, f) * (1 - smoothstep(0.72, 0.94, f)),
			-0.117 + 0.205 * smoothstep(0.22, 0.58, f), 0.035)
	_bone(0, _torso.transform)
	_bone(1, seat)
	var wrists := [_sample(LEFT_WRIST, f), _sample(RIGHT_WRIST, f)]
	# Withdraw the hand past the drip rail before lowering it to the latch.
	if f < 0.17:
		var clear := Vector3(0.205, 1.389, 0.113)
		if f < 0.068:
			wrists[1] = ROOF_WRIST.lerp(clear, smoothstep(0, 0.068, f))
		else:
			wrists[1] = clear.lerp(RIGHT_WRIST[1], smoothstep(0.068, 0.17, f))
	var car := get_parent() as Node3D
	if car and car.has_method("set_door"):
		car.set_door(door_amount(f))
		if car.has_method("door_handle"):
			var grip := smoothstep(0.111, 0.17, f) * (1 - smoothstep(0.25, 0.35, f))
			var latch: Vector3 = transform.affine_inverse() * car.door_handle()
			wrists[1] = (wrists[1] as Vector3).lerp(latch + Vector3(-0.045, 0.066, 0.01), grip)
	for i in 2:
		var side := i * 2.0 - 1.0
		var mirror := Vector3(side, 1, 1)
		var hip := HIP * mirror
		var knee := Vector3(side * 0.16, 0.49 * smoothstep(0.38, 0.9, f), -1)
		var foot := _sample(LEFT_BOOT if i == 0 else RIGHT_BOOT, f)
		if i == 0:
			foot.y += 0.087 * _bell((f - 0.09) / 0.031) + 0.059 * _bell((f - 0.39) / 0.043)
		else:
			foot.y += 0.093 * _bell((f - 0.217) / 0.024)
		var leg := _bend(seat * hip, foot, seat.basis * knee, THIGH, SHIN, seat.basis)
		var index := 2 + i * 4
		_bone(index, leg[0], Transform3D(Basis.IDENTITY, hip))
		_bone(index + 1, leg[1], Transform3D(Basis.IDENTITY, hip + Vector3.DOWN * THIGH))
		_feet[i].position = leg[2].origin
		_feet[i].rotation.y = lerpf(-side * 0.14, turn.y, smoothstep(0.25, 0.75, f))
		var pole := _torso.basis * Vector3(side * 0.34, -0.79, 0.37)
		var arm := _bend(_torso.transform * (SHOULDER * mirror), wrists[i], pole, ARM, FOREARM, _torso.basis)
		var bind := _sleeve_rest(side)
		_bone(index + 2, arm[0], bind)
		_bone(index + 3, arm[1], bind.translated_local(Vector3.DOWN * ARM))
		# Local +Y runs from wrist to fingertips. Palm faces inward at
		# rest and down when braced against the roof.
		var along := -arm[2].basis.y
		var dorsal := arm[2].basis.x * side
		if i == 1:
			var roof := 1 - smoothstep(0.039, 0.097, f)
			along = along.lerp(Vector3(1, 0.077, -0.05), roof).normalized()
			dorsal = dorsal.lerp(Vector3.UP, roof)
		var across := along.cross(dorsal).normalized()
		_hands[i].transform = Transform3D(Basis(across, along, across.cross(along)), arm[2].origin)


static func _sleeve_rest(side: float) -> Transform3D:
	# Cut the raised sleeve closer to horizontal than the relaxed one.
	var angle := 1.02 if side > 0 else -0.274
	return Transform3D(Basis(Vector3.BACK, angle), SHOULDER * Vector3(side, 1, 1))


static func _weight(mesh: Surface, a: int, b: int, t: float) -> void:
	mesh.bones.append_array([a, b, 0, 0])
	mesh.weights.append_array([1 - t, t, 0, 0])


func _skin(batch: Surface, label: String, mat: Material) -> void:
	var mi := batch.attach(_rig, label, mat)
	mi.skeleton = NodePath("..")
	mi.skin = _rig.create_skin_from_rest_transforms()


static func _node(parent: Node3D, label: String) -> Node3D:
	var part := Node3D.new()
	part.name = label
	parent.add_child(part)
	return part


# Cubic sections are ordered along the garment or anatomical axis.
# Each section holds height, half width, half depth and depth offset.
static func _section(profile: Array[Vector4], t: float) -> Vector4:
	var f := clampf(t, 0, 1) * (profile.size() - 1)
	var i := mini(floori(f), profile.size() - 2)
	var a := profile[maxi(i - 1, 0)]
	var b := profile[i]
	var c := profile[i + 1]
	var d := profile[mini(i + 2, profile.size() - 1)]
	var u := f - i
	return b + 0.5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a)))


static func _point(q: Vector4, a: float, power := 1.0) -> Vector3:
	return Vector3(q.y * Surface.spow(sin(a), power), q.x, q.w + q.z * Surface.spow(cos(a), power))


static func _profile(mesh: Surface, sections: Array[Vector4], exponent := 1.0, around := 48) -> void:
	mesh.patch(around, sections.size() * 4, func(u: float, v: float) -> Vector3:
		return _point(_section(sections, v), TAU * u, exponent), false, true)


func _build() -> void:
	_torso = _node(self, "Jacket")
	_head = _node(_torso, "Head")
	_head.position = Vector3(0, 0.567, -0.014)
	_rig = Skeleton3D.new()
	add_child(_rig)
	for label: String in ["Chest", "Seat", "LThigh", "LCalf", "LArm", "LForearm", "RThigh", "RCalf", "RArm", "RForearm"]:
		_rig.add_bone(label)
	# Keep the source PNG beside the other film-only tools. Build mipmaps
	# in memory so the headless rig works before the editor's first import.
	var image := Image.new()
	var err := image.load_png_from_buffer(FileAccess.get_file_as_bytes(EMBROIDERY))
	if err != OK:
		push_error("Cannot decode film embroidery (%s)" % error_string(err))
		image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
	image.fix_alpha_edges()
	image.generate_mipmaps()
	var satin := Surface.shader(SATIN)
	satin.set_shader_parameter("silk", ImageTexture.create_from_image(image))
	var knit := Surface.shader(KNIT)
	var skin := Surface.material(Color("#be8c6c"), 0.64)
	var denim := Surface.material(Color("#1c2636"), 0.94)
	denim.vertex_color_use_as_albedo = true
	denim.metallic_specular = 0.22
	_jacket(satin, knit)
	_haircut(skin)
	var sleeves := Surface.new()
	var cuffs := Surface.new()
	var trousers := Surface.new()
	for i in 2:
		var side := 2.0 * i - 1
		var label := "Left" if i == 0 else "Right"
		_hands.append(_node(self, label+"Hand"))
		_feet.append(_node(self, label+"Boot"))
		_hand(_hands[i], skin, side)
		_boot(_feet[i], side)
		_sleeve(sleeves, cuffs, side, 4 + i * 4)
		_leg(trousers, side, 2 + i * 4)
	_skin(sleeves, "SetInSleeves", satin)
	_skin(cuffs, "KnittedCuffs", knit)
	_skin(trousers, "Indigo", denim)


const ARMHOLE := 0.419
const ARM_RADIUS := 0.095


static func _bell(x: float) -> float:
	return exp(-x * x)


# The same armhole curve bounds both panels of the body and starts each sleeve.
static func _body(y: float, u: float, back: float) -> Vector3:
	var h := clampf((y - ARMHOLE) / ARM_RADIUS, -1, 1)
	var a := u * acos(0.68 * sqrt(maxf(0, 1 - h * h)))
	var rise := smoothstep(0.514, 0.55, y)
	var rx := 0.171 + 0.026 * smoothstep(0.049, 0.098, y) + 0.022 * smoothstep(0.15, 0.375, y)
	rx -= 0.033 * smoothstep(0.442, 0.515, y) + 0.107 * rise
	var rz := 0.113 + 0.021 * smoothstep(0.049, 0.098, y) + 0.011 * smoothstep(0.16, 0.36, y)
	rz -= 0.038 * smoothstep(0.438, 0.515, y) + 0.039 * rise
	var x := rx * Surface.spow(sin(a), 0.88)
	var z := rz * Surface.spow(cos(a), 0.91) * back
	return Vector3(x, y, z + 0.011 - 0.026 * smoothstep(0.3, 0.55, y))


static func _seam(side: float, a: float) -> Vector3:
	return _body(ARMHOLE + ARM_RADIUS * sin(a), side, 1.0 if cos(a) > 0 else -1.0)


static func _band(mesh: Surface, profile: Array[Vector4], circumference: float) -> void:
	var start := mesh.p.size()
	_profile(mesh, profile, 0.91, 88)
	for i in range(start, mesh.p.size()):
		mesh.uv[i].x *= circumference


static func _pressed(line: PackedVector3Array) -> PackedVector3Array:
	var result := line.duplicate()
	var radius := 6
	for i in line.size():
		var sum := Vector3.ZERO
		for j in range(-radius, radius + 1):
			sum += line[clampi(i + j, 0, line.size() - 1)] * (radius + 1 - absi(j))
		result[i] = sum / ((radius + 1) * (radius + 1))
	return result


func _jacket(satin: ShaderMaterial, knit: ShaderMaterial) -> void:
	var embroidered := satin.duplicate() as ShaderMaterial
	embroidered.set_shader_parameter("back_panel", true)
	var piping := Surface.new()
	var rib := Surface.new()
	var zipper := Surface.new()
	for face: float in [-1, 1]:
		var panel := Surface.new()
		var rows := []
		var coords := PackedVector2Array()
		for i in 118:
			var y := lerpf(0.047, ARMHOLE - ARM_RADIUS, i / 58.0)
			if i > 58:
				y = ARMHOLE - ARM_RADIUS * cos(PI * (i - 58) / 48)
			if i > 106:
				y = lerpf(0.514, 0.55, (i - 106) / 11.0)
			var row := PackedVector3Array()
			for j in 113:
				var u := j / 56.0 - 1
				var q := _body(y, u, face)
				row.append(q)
				# Keep the grain independent of the armhole cutout.
				coords.append(Vector2(q.x * (1 + 4.0 * q.x * q.x), y))
			rows.append(row)
		panel.grid(rows, face < 0)
		panel.uv = coords
		panel.attach(_torso, "BoarSatin" if face > 0 else "FrontSatin", embroidered if face > 0 else satin)
	for s: float in [-1, 1]:
		var hole := PackedVector3Array()
		var side := PackedVector3Array()
		var welt := PackedVector3Array()
		for i in 97:
			hole.append(_seam(s, TAU * i / 96))
			side.append(_body(lerpf(0.061, ARMHOLE - ARM_RADIUS, i / 96.0), s, 1))
			welt.append(_body(lerpf(0.113, 0.256, i / 96.0), s * (0.365 + i * 0.002), -1))
		piping.tube(hole, 0.008)
		piping.tube(side, 0.0035)
		piping.tube(_pressed(welt), 0.0055)
		var edge := PackedVector3Array()
		for pt in hole:
			edge.append(pt + Vector3(0.004 * s, 0, 0.007 * signf(pt.z)))
		zipper.tube(edge, 0.0015, 6)
	var front := PackedVector3Array()
	for i in 81:
		front.append(_body(0.05 + 0.49 * i / 80.0, 0, -1) - Vector3.BACK * 0.002)
	front = _pressed(front)
	piping.tube(front, 0.008)
	zipper.tube(front, 0.004)
	_band(rib, [Vector4(-0.008, 0.164, 0.11, 0.011), Vector4(-0.003, 0.18, 0.123, 0.011),
			Vector4(0.008, 0.181, 0.124, 0.011), Vector4(0.049, 0.181, 0.124, 0.011),
			Vector4(0.058, 0.18, 0.123, 0.011), Vector4(0.06, 0.167, 0.106, 0.011)], 0.97)
	_band(rib, [Vector4(0.513, 0.127, 0.105, -0.012), Vector4(0.533, 0.119, 0.099, -0.014),
			Vector4(0.587, 0.094, 0.085, -0.018), Vector4(0.601, 0.089, 0.081, -0.019),
			Vector4(0.604, 0.076, 0.068, -0.019), Vector4(0.592, 0.07, 0.061, -0.018)], 0.578)
	for idx in rib.p.size():
		var pt := rib.p[idx]
		if pt.y > 0.5:
			rib.p[idx].y += 0.017 * (pt.z + 0.015) / 0.08
	rib.attach(_torso, "WaistAndStandCollar", knit)
	piping.attach(_torso, "ArmholeStripeAndWelts", Surface.material(Color("#101015"), 0.62))
	zipper.attach(_torso, "StitchAndZip", Surface.material(Color("#cab991"), 0.42, 0.32))


func _sleeve(sleeves: Surface, cuffs: Surface, side: float, bone: int) -> void:
	var bind := _sleeve_rest(side)
	var rows := []
	var offset := sleeves.p.size()
	for i in 117:
		var d := lerpf(0.152, 0.551, (i - 24) / 92.0)
		var row := PackedVector3Array()
		for j in 97:
			var u := j / 96.0
			var a := TAU * u
			var x := sin(a)
			var z := cos(a)
			var r := 0.081 - 0.016 * smoothstep(0.152, ARM, d) + 0.005 * _bell((d - 0.385) / 0.06)
			r -= 0.008 * smoothstep(0.405, 0.505, d) + 0.014 * smoothstep(0.505, 0.55, d)
			var pt := bind * Vector3(side * x * r, -d, z * (r + 0.006))
			if i < 24:
				var start := _seam(side, a)
				var t := i / 24.0
				var end := bind * Vector3(side * x * 0.081, -0.152, z * 0.087)
				var cap := start + Vector3(side * (0.039 + 0.041 * x), -0.018 + 0.022 * x, z * 0.009)
				pt = start.bezier_interpolate(cap, end + bind.basis.y * 0.047, end, t)
				_weight(sleeves, 0, bone, smoothstep(0, 0.94, t))
			else:
				_weight(sleeves, bone, bone + 1, smoothstep(ARM - 0.078, ARM + 0.078, d))
			row.append(pt)
		rows.append(row)
	sleeves.grid(rows, side > 0, true)
	for i in range(offset, sleeves.p.size()):
		var uv := sleeves.uv[i]
		sleeves.uv[i] = Vector2(uv.x * 0.48, lerpf(0.048, 0.551, uv.y))
	var base := cuffs.p.size()
	_band(cuffs, [Vector4(-0.599, 0.029, 0.024, 0), Vector4(-0.596, 0.041, 0.043, 0),
			Vector4(-0.588, 0.043, 0.045, 0), Vector4(-0.551, 0.049, 0.054, 0),
			Vector4(-0.54, 0.051, 0.056, 0), Vector4(-0.536, 0.043, 0.045, 0)], 0.302)
	for i in range(base, cuffs.p.size()):
		cuffs.p[i] = bind * cuffs.p[i]
		cuffs.n[i] = bind.basis * cuffs.n[i]
		_weight(cuffs, bone + 1, bone + 1, 0)


# Each half of the seat is a half-loop. At the fork it becomes a complete
# trouser tube, sharing the centre seam with the opposite leg until then.
static func _jeans(side: float, u: float, d: float) -> Vector3:
	var a := TAU * u
	var seat := Vector3(side * 0.17 * Surface.spow(sin(PI * u), 0.92), -d,
			-0.11 * Surface.spow(cos(PI * u), 0.89) + 0.012)
	var width := 0.088 - 0.019 * smoothstep(0.1, 0.404, d) + 0.003 * _bell((d - 0.567) / 0.074)
	width -= 0.006 * smoothstep(0.622, 0.77, d)
	var v := d + 0.013 * sin(a * 2 + 8 * d) + 0.006 * cos(a * 5)
	width += 0.004 * sin(v * 122) * _bell((d - 0.45) / 0.085)
	width += (0.005 * sin(v * 141) + 0.003 * cos(197 * v)) * _bell((d - 0.794) / 0.066)
	width += 0.002 * cos(a * 6 + sin(13 * d))
	width -= 0.008 * smoothstep(0.827, 0.849, d)
	var dx := -cos(a)
	var dz := -sin(a)
	var leg := Vector3(side * (HIP.x + width * dx), -d, dz * (width + 0.009) + 0.006)
	leg.z += 0.011 * _bell((d - 0.562) / 0.096) - 0.009 * _bell((d - 0.431) / 0.055)
	leg.x += side * 0.003 * _bell((u - 0.5) / 0.012)
	leg.y += 0.008 * cos(a + 0.4) * smoothstep(0.739, 0.835, d)
	var split := smoothstep(-0.036, 0.133, d)
	leg.x *= 1 - _bell(minf(u, 1.0 - u) / 0.074) * (1 - smoothstep(0.128, 0.189, d))
	leg.z -= 0.006 * (1 - smoothstep(0.128, 0.189, d))
	return seat.lerp(leg, split)


func _leg(batch: Surface, side: float, bone: int) -> void:
	var rows := []
	for i in 137:
		var row := PackedVector3Array()
		var d := lerpf(-0.073, 0.852, i / 136.0)
		for j in 73:
			var u := j / 72.0
			var pt := _jeans(side, u, d)
			row.append(pt)
			var wear := 0.74 + 0.08 * sin(13 * u + 4 * d) + 0.21 * _bell((d - 0.43) / 0.104) + 0.23 * _bell((u - 0.5) / 0.01)
			var pocket := maxf(absf(u - 0.75) - 0.114, absf(d - 0.034 - 0.008 * cos((u - 0.75) * 26)) - 0.067)
			if absf(pocket) < 0.004:
				wear += 0.42
			batch.colors.append(Color(wear, wear, wear))
			if d < 0.24:
				# Keep the centre seam in pelvis space until the fork.
				var blend := smoothstep(0, 0.202, d)
				var free := smoothstep(0.132, 0.204, d)
				_weight(batch, 1, bone, lerpf(free, blend, smoothstep(0, 0.18, minf(u, 1 - u))))
			else:
				_weight(batch, bone, bone + 1, smoothstep(0.344, 0.55, d))
		rows.append(row)
	batch.grid(rows, side < 0)


func _boot(boot: Node3D, side: float) -> void:
	var suede := Surface.new()
	var welt := Surface.new()
	var sole := Surface.new()
	var laces := Surface.new()
	_profile(suede, [Vector4(-0.092, 0.052, 0.132, -0.069), Vector4(-0.079, 0.056, 0.137, -0.069),
			Vector4(-0.061, 0.055, 0.132, -0.066), Vector4(-0.048, 0.053, 0.119, -0.058),
			Vector4(-0.033, 0.052, 0.097, -0.038), Vector4(-0.011, 0.05, 0.078, -0.023),
			Vector4(0.022, 0.047, 0.061, -0.005), Vector4(0.065, 0.049, 0.056, 0),
			Vector4(0.095, 0.051, 0.057, 0)], 0.81)
	# Slightly asymmetric last with a broad, lifted toe and a narrow waist.
	for i in suede.p.size():
		var pt := suede.p[i]
		suede.p[i].x -= side * 0.007 * smoothstep(0.105, 0.2, -pt.z)
		suede.p[i].y += 0.012 * smoothstep(0.166, 0.204, -pt.z)
	_profile(sole, [Vector4(-0.107, 0.001, 0.002, -0.073), Vector4(-0.106, 0.049, 0.124, -0.073),
			Vector4(-0.102, 0.058, 0.138, -0.071), Vector4(-0.091, 0.058, 0.139, -0.071),
			Vector4(-0.087, 0.054, 0.136, -0.07)], 0.79)
	sole.cushion(Vector3(0, -0.101, 0.022), Vector3(0.052, 0.011, 0.048), 0.28)
	for i in sole.p.size():
		var pt := sole.p[i]
		sole.p[i].x -= side * 0.007 * smoothstep(0.105, 0.2, -pt.z)
		sole.p[i].y += 0.012 * smoothstep(0.166, 0.204, -pt.z) - 0.006 * _bell((pt.z + 0.148) / 0.038)
	var stitch := PackedVector3Array()
	for i in 81:
		var pt := _point(Vector4(-0.086, 0.058, 0.139, -0.071), TAU * i / 80, 0.79)
		pt.y += 0.012 * smoothstep(0.166, 0.204, -pt.z)
		pt.x -= side * 0.007 * smoothstep(0.105, 0.2, -pt.z)
		stitch.append(pt)
	welt.tube(stitch, 0.003)
	welt.tube([Vector3(0, -0.084, 0.064), Vector3(0, -0.045, 0.061), Vector3(0, 0.012, 0.055), Vector3(0, 0.084, 0.058)], 0.003)
	for s: float in [-1, 1]:
		var eye := [Vector2(-0.041, -0.158), Vector2(-0.03, -0.131), Vector2(-0.016, -0.106),
				Vector2(0.002, -0.086), Vector2(0.022, -0.064), Vector2(0.041, -0.057)]
		for i in eye.size() - 1:
			var start := Vector3(s * 0.017, eye[i].x, eye[i].y)
			var end := Vector3(-s * 0.017, eye[i + 1].x, eye[i + 1].y)
			laces.tube([start, (start + end) * 0.5 + Vector3(0, 0.003, -0.004), end], 0.0023, 8)
			welt.turn(start, Vector3(0, 0.6, -0.8), [Vector2(-0.002, 0.005), Vector2(0.002, 0.005), Vector2(0.002, 0)], 14)
	suede.attach(boot, "TanUpper", Surface.material(Color("#b58c60"), 0.72))
	sole.attach(boot, "HeelAndSole", Surface.material(Color("#452e21"), 0.85))
	welt.attach(boot, "Welt", Surface.material(Color("#8f643d"), 0.6))
	laces.attach(boot, "CottonLaces", Surface.material(Color("#d4b48a"), 0.82))


func _hand(hand: Node3D, skin: Material, side: float) -> void:
	var flesh := Surface.new()
	_profile(flesh, [Vector4(-0.032, 0.028, 0.022, 0), Vector4(0.0, 0.03, 0.021, 0),
			Vector4(0.019, 0.034, 0.02, 0), Vector4(0.045, 0.041, 0.022, -0.002),
			Vector4(0.072, 0.042, 0.018, -0.001), Vector4(0.088, 0.039, 0.014, -0.002),
			Vector4(0.097, 0.029, 0.008, -0.003), Vector4(0.099, 0.001, 0.001, -0.004)], 0.81)
	# Knuckles stagger along the palm. The last two phalanges roll in
	# progressively, with a shallower curl on the outstretched right hand.
	for i in 4:
		var length: float = [0.078, 0.087, 0.081, 0.065][i]
		var x := side * (i - 1.5) * 0.0196
		var y := 0.083 - 0.008 * maxf(i - 1, 0)
		var bend := (0.017 if side > 0 else 0.045) + i * 0.002
		var r := 0.0104 - 0.00058 * i
		flesh.patch(24, 28, func(u: float, t: float) -> Vector3:
			var knuckle := 1.0 + 0.084 * _bell((t - 0.42) / 0.068) + 0.064 * _bell((t - 0.728) / 0.06)
			var tip := sqrt(maxf(0, 1 - pow(maxf(t - 0.89, 0) / 0.11, 2)))
			var radius := r * (1.07 - 0.237 * t) * knuckle * tip
			var arc := Vector3(0, length, -2 * bend * t).normalized()
			var center := Vector3(x * (1 + 0.14 * t), y + length * t, -0.003 - bend * t * t)
			return center + radius * (Vector3.RIGHT * sin(TAU * u) + Vector3.RIGHT.cross(arc) * cos(TAU * u)), false, true)
	var thumb: Array[Vector4] = [Vector4(0.015, 0.009, 0.01, -0.006), Vector4(0.032, 0.018, 0.019, -0.009),
			Vector4(0.053, 0.016, 0.016, -0.019), Vector4(0.071, 0.013, 0.013, -0.03),
			Vector4(0.091, 0.012, 0.011, -0.04), Vector4(0.102, 0.009, 0.009, -0.043), Vector4(0.106, 0, 0, -0.043)]
	flesh.patch(28, 30, func(u: float, t: float) -> Vector3:
		var pt := _point(_section(thumb, t), TAU * u)
		pt.x -= side * (0.019 + 0.022 * sin(t * 2.39))
		if side > 0:
			pt.z *= 0.5
		return pt, false, true)
	flesh.attach(hand, "PalmAndDigits", skin)


# Continuous sections from trapezius through nape, mandible and occiput.
const HEAD: Array[Vector4] = [
	Vector4(-0.059, 0.086, 0.077, 0.006), Vector4(-0.029, 0.071, 0.067, 0.003),
	Vector4(0.006, 0.057, 0.06, 0.003), Vector4(0.034, 0.054, 0.06, 0.003),
	Vector4(0.054, 0.055, 0.064, -0.001), Vector4(0.061, 0.057, 0.077, -0.012),
	Vector4(0.072, 0.063, 0.085, -0.015), Vector4(0.093, 0.068, 0.088, -0.01),
	Vector4(0.117, 0.072, 0.091, -0.006), Vector4(0.137, 0.076, 0.093, -0.003),
	Vector4(0.158, 0.077, 0.094, 0.002), Vector4(0.178, 0.078, 0.094, 0.004),
	Vector4(0.199, 0.079, 0.091, 0.005), Vector4(0.218, 0.076, 0.085, 0.005),
	Vector4(0.235, 0.068, 0.076, 0.006), Vector4(0.249, 0.054, 0.062, 0.006),
	Vector4(0.26, 0.034, 0.041, 0.006), Vector4(0.265, 0.016, 0.02, 0.006), Vector4(0.267, 0, 0, 0.006)]


static func _skull(t: float, a: float) -> Vector3:
	var q := _section(HEAD, t)
	var pt := _point(q, a, 1 - 0.16 * _bell((q.x - 0.092) / 0.044))
	var f := maxf(0, -cos(a))
	var nose := _bell(pt.x / 0.014) * f
	pt.z -= nose * (0.022 * _bell((q.x - 0.12) / 0.012) + 0.012 * _bell((q.x - 0.136) / 0.025))
	pt.z -= 0.006 * f * _bell((q.x - 0.167) / 0.012)
	pt.z += 0.008 * f * _bell((q.x - 0.147) / 0.01) * _bell((absf(pt.x) - 0.032) / 0.022)
	pt.y -= 0.009 * pow(f, 5) * _bell((q.x - 0.064) / 0.02)
	pt.x *= 1.0 + 0.049 * _bell((q.x - 0.12) / 0.012) * f
	pt.z += 0.003 * cos(a * 5) * _bell((q.x - 0.034) / 0.035)
	return pt


func _haircut(skin: Material) -> void:
	var face := Surface.new()
	face.patch(112, 98, func(u: float, t: float) -> Vector3:
		return _skull(t, TAU * u), false, true)
	for s: float in [-1, 1]:
		# Lobule, raised helix and recessed concha on one cupped surface.
		face.patch(48, 28, func(u: float, t: float) -> Vector3:
			var a := TAU * u
			var h := t * sin(a)
			var z := t * cos(a) * (0.017 + 0.004 * h)
			var rim := 0.006 * _bell((t - 0.81) / 0.144) + 0.004 * _bell((t - 0.49) / 0.108)
			var x := 0.083 + rim - 0.016 * pow(t, 9) + 0.28 * z + 0.003 * h
			return Vector3(x * s, 0.13 + 0.034 * h, z + 0.007 * h + 0.002), s < 0, true)
	face.attach(_head, "NeckJawAndEars", skin)
	var hair := Surface.new()
	var rows := []
	for i in 81:
		var v := i / 80.0
		var row := PackedVector3Array()
		for j in 289:
			var a := TAU * j / 288
			var fore := -cos(a)
			var ear := _bell((fore + 0.035) / 0.262)
			var temple := smoothstep(0.12, 0.81, fore)
			var base := 0.335 + 0.245 * ear + 0.369 * temple - 0.093 * _bell((fore - 0.286) / 0.098)
			base += 0.023 * cos(a * 2.0) + 0.009 * sin(7 * a) + 0.005 * cos(39 * a)
			# Converge at constant-height rings over the crown.
			var t := lerpf(lerpf(base, 0.52, smoothstep(0.48, 0.9, v)), 1, v)
			var pt := _skull(t, a)
			var crown := smoothstep(0.622, 0.987, t)
			var sweep := a + 0.388 * t + 0.11 * sin(6 * t + 2 * a)
			var part := _bell((sin(a) + 0.51) / 0.095) * smoothstep(0.12, 0.82, fore)
			var lock := 0.51 * cos(26 * sweep) + 0.28 * sin(53 * sweep + 3 * v) + 0.21 * sin(99 * sweep)
			var tip := sin(PI * v) * (1 - smoothstep(0.72, 0.94, v))
			var bulk := smoothstep(0, 0.18, v) * (0.006 + 0.009 * crown + 0.004 * temple * tip)
			var normal := Vector3(sin(a), 0, cos(a)).lerp(Vector3.UP, crown).normalized()
			pt += normal * (0.0009 + bulk + (0.0027 * lock - 0.005 * part) * tip)
			pt.x += 0.012 * crown
			pt.z -= 0.014 * crown
			row.append(pt)
			var shade := 0.57 + 0.21 * smoothstep(0.06, 0.68, v) + 0.2 * lock - 0.27 * part + 0.063 * sin(91 * a + 34 * v)
			hair.colors.append(Color(shade, shade * 0.96, shade * 0.91))
		rows.append(row)
	hair.grid(rows, false, true)
	var chestnut := Surface.material(Color("#755037"), 0.56)
	chestnut.vertex_color_use_as_albedo = true
	hair.attach(_head, "SweptCrop", chestnut)
