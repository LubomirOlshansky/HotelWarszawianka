extends Node3D
## The camera-to-panorama reel (F 2026-12-26, after instagram.com/p/DZhznR2AMkh): a film camera on a tripod on Most
## Świętokrzyski with the game on its monitor, then the view lifts off from the car into the skyline at sunset.
## A sow and her piglets knock the camera over (F's pick, 2026-12-26). Videos only (still_reel.gd "lift"). Three takes:
## AW_LIFT=city (the view from above, rising to the panorama), AW_LIFT=tripod (the camera on the deck, the city take's
## pictures in AW_SCREEN on its monitor), then AW_LIFT=snout from second 9.8 (the fallen camera).

const BoarModels := preload("res://scripts/boar_models.gd")

const AXIS := Vector3(-0.815, 0.0, 0.579)  ## along the bridge, towards the centre
const SIDE := Vector3(0.579, 0.0, 0.815)  ## the bridge's south side
const PALACE := Vector3(-1214.0, 0.0, 247.0)
const PUSH := 2.95  ## the tripod take's length: a slow push, then a dive into the falling screen
const KNOCK := 2.7  ## when the sow takes the leg with her
const SNOUT_AT := 9.8  ## the reel second the last take starts at
const SCREEN_H := 0.50
const LENS_FOV := 50.0

var spec: Dictionary = {}
var _map: Node = null
var _t := 0.0
var _mode := "city"
var _dir := ""
var _first := 0
var _done := false
var _env: Environment = null
var _screen_tex: ImageTexture = null
var _foot := Vector3.ZERO
var _rig: Node3D = null
var _upright := Transform3D.IDENTITY
var _boar: MultiMesh = null
var _screen := Vector3.ZERO
var _mid := Vector3.ZERO


func setup(d: Dictionary, map: Node) -> void:
	spec = d
	_map = map
	_mode = OS.get_environment("AW_LIFT") if OS.has_environment("AW_LIFT") else "city"
	_dir = OS.get_environment("AW_SCREEN")
	_first = int(OS.get_environment("AW_SCREEN_FIRST")) if OS.has_environment("AW_SCREEN_FIRST") else 0
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = 100  # after the game's own camera


func pose(t: float) -> void:
	_t = t


func _ground(x: float, z: float) -> float:
	return float(_map.call("drive_height", x, z, 8.0))


func _build() -> void:
	for key: String in spec.get("far", []):
		var full := load("res://map/sectors/%s.scn" % key) as PackedScene
		if full == null:
			push_warning("lift: no sector " + key)
			continue
		if _map.find_children(key, "Node3D", false, false).is_empty():
			_map.add_child(full.instantiate())
		for g: Node in _map.find_children(key.replace("s_", "p_"), "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visible = false
	_sky()
	# The street lamps' halos are made for the view from above: in a lens they are white blots.
	for h: Node in _map.find_children("LampHalos", "Node3D", true, false):
		for g in h.get_children():
			var halo := (g as GeometryInstance3D).material_override as ShaderMaterial
			if halo != null:
				halo.set_shader_parameter(&"strength", 0.05)
	var p: Array = spec.get("tripod", [818.0, -944.0])
	_foot = Vector3(p[0], _ground(p[0], p[1]), p[1])
	print("lift: tripod at ", _foot, " mode ", _mode)
	_tripod()
	if _mode == "snout":
		_sow()


## The sow that comes to smell the fallen camera (the herd in the other takes is the reel file's cast).
func _sow() -> void:
	_boar = MultiMesh.new()
	_boar.transform_format = MultiMesh.TRANSFORM_3D
	_boar.use_custom_data = true
	_boar.mesh = BoarModels.mesh()
	_boar.instance_count = 1
	var g := MultiMeshInstance3D.new()
	g.multimesh = _boar
	g.material_override = BoarModels.material()
	add_child(g)


func _sky() -> void:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, shadows_disabled;
uniform vec3 sun;
varying vec3 dir;
void vertex() { dir = VERTEX; }
void fragment() {
	vec3 d = normalize(dir);
	float h = max(d.y, 0.0);
	float near_sun = max(dot(d, sun), 0.0);
	vec3 c = mix(vec3(1.0, 0.50, 0.20), vec3(0.97, 0.70, 0.45), smoothstep(0.0, 0.07, h));
	c = mix(c, vec3(0.62, 0.62, 0.70), smoothstep(0.07, 0.22, h));
	c = mix(c, vec3(0.20, 0.30, 0.52), smoothstep(0.22, 0.75, h));
	c += vec3(1.0, 0.55, 0.20) * (pow(near_sun, 40.0) * 0.45 + pow(near_sun, 600.0) * 0.5);
	c = mix(c, vec3(1.0, 0.93, 0.70), smoothstep(0.99988, 0.99993, near_sun));
	ALBEDO = pow(c, vec3(2.2));
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var to := (PALACE - Vector3(993.0, 0.0, -1020.0)).normalized().rotated(Vector3.UP, deg_to_rad(3.5))
	mat.set_shader_parameter(&"sun", Vector3(to.x, 0.035, to.z).normalized())
	var ball := SphereMesh.new()
	ball.radius = 4200.0
	ball.height = 8400.0
	var g := MeshInstance3D.new()
	g.mesh = ball
	g.material_override = mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)


func _paint(c: String, rough := 0.7) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c)
	m.roughness = rough
	return m


func _box(at: Vector3, size: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	var g := MeshInstance3D.new()
	g.mesh = b
	g.material_override = mat
	g.position = at
	parent.add_child(g)
	return g


func _rod(a: Vector3, b: Vector3, r: float, mat: Material, parent: Node3D) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = a.distance_to(b)
	c.radial_segments = 8
	var g := MeshInstance3D.new()
	g.mesh = c
	g.material_override = mat
	var y := (b - a).normalized()
	var x := y.cross(Vector3.BACK).normalized()
	g.transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5)
	parent.add_child(g)


## The rig stands at the deck's edge: +z of `root` looks at the lens (away from the city), -z at the city.
func _tripod() -> void:
	var root := Node3D.new()
	add_child(root)
	root.global_transform = Transform3D(Basis(AXIS.cross(Vector3.UP).normalized(), Vector3.UP, -AXIS), _foot)
	_rig = root
	_upright = root.global_transform
	var black := _paint("#17171a", 0.45)
	var grey := _paint("#3a3c42", 0.35)
	var orange := _paint("#e8622c")
	var top := Vector3(0, 0.98, -0.02)
	for leg in [Vector3(-0.42, 0, 0.22), Vector3(0.42, 0, 0.22), Vector3(0, 0, -0.45)]:
		_rod(leg, top, 0.016, black, root)
		_box(leg.lerp(top, 0.45), Vector3(0.05, 0.06, 0.05), orange, root)
		_box(leg + Vector3(0, 0.012, 0), Vector3(0.05, 0.025, 0.05), grey, root)
	_rod(top, Vector3(0, 1.17, -0.02), 0.022, grey, root)
	_box(Vector3(0, 1.19, -0.02), Vector3(0.11, 0.05, 0.11), black, root)  # the head
	_rod(Vector3(0.05, 1.18, 0.0), Vector3(0.3, 1.06, 0.2), 0.012, black, root)  # the pan handle
	_box(Vector3(0, 1.27, -0.02), Vector3(0.22, 0.13, 0.13), black, root)  # the camera
	_box(Vector3(-0.085, 1.35, -0.02), Vector3(0.06, 0.04, 0.09), grey, root)
	_rod(Vector3(0.02, 1.27, -0.08), Vector3(0.02, 1.27, -0.27), 0.05, black, root)  # the lens, to the city
	_rod(Vector3(0.02, 1.27, -0.25), Vector3(0.02, 1.27, -0.3), 0.06, grey, root)
	_box(Vector3(-0.055, 1.27, 0.047), Vector3(0.09, 0.075, 0.006), _paint("#2b4a66", 0.1), root)
	_box(Vector3(0.075, 1.29, 0.047), Vector3(0.02, 0.02, 0.008), _paint("#ff2417"), root)
	_rod(Vector3(0, 1.33, -0.02), Vector3(0, 1.38, -0.02), 0.012, grey, root)
	# The upright monitor, 9:16, with a cable down to the camera.
	var w := SCREEN_H * 9.0 / 16.0
	var mid := Vector3(0, 1.38 + SCREEN_H * 0.5 + 0.015, -0.02)
	_box(mid + Vector3(0, 0, -0.02), Vector3(w + 0.03, SCREEN_H + 0.03, 0.035), black, root)
	var last := Vector3(0.11, 1.27, 0.0)
	for i in 12:
		var u := (i + 1) / 12.0
		var at := Vector3(0.11, 1.27, 0.0).lerp(mid + Vector3(w * 0.5 + 0.015, -0.12, -0.02), u) + Vector3(sin(u * PI) * 0.09, 0, 0)
		_rod(last, at, 0.006, black, root)
		last = at
	var img := Image.create_empty(1080, 1920, false, Image.FORMAT_RGB8)
	img.fill(Color("#c88a52"))
	_screen_tex = ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = _screen_tex
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA  # after the post pass: the take's own colours
	mat.render_priority = 2
	if _mode != "tripod":
		mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	mat.disable_fog = true
	var quad := QuadMesh.new()
	quad.size = Vector2(w, SCREEN_H)
	var scr := MeshInstance3D.new()
	scr.mesh = quad
	scr.material_override = mat
	scr.position = mid
	root.add_child(scr)
	_screen = root.to_global(mid)
	_mid = mid
	# The low sun is behind the camera's subject: a soft warm fill so that the rig reads.
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.78, 0.6)
	fill.light_energy = 1.3
	fill.omni_range = 4.5
	fill.position = Vector3(0.9, 1.9, 1.2)
	root.add_child(fill)


func _bezier(a: Vector3, b: Vector3, c: Vector3, d: Vector3, u: float) -> Vector3:
	var v := 1.0 - u
	return a * v * v * v + b * 3.0 * v * v * u + c * 3.0 * v * u * u + d * u * u * u


func _process(_dt: float) -> void:
	if _map == null:
		return
	if not _done:
		_done = true
		_build()
	for n: Node in get_viewport().find_children("*", "MeshInstance3D", true, false) if Engine.get_process_frames() % 30 == 1 else []:
		var m := (n as MeshInstance3D).material_override as ShaderMaterial
		if m != null and m.shader != null and m.shader.resource_path.ends_with("/post.gdshader"):
			m.set_shader_parameter(&"stars", 0.0)
	if _env == null:
		for n: Node in get_viewport().find_children("*", "WorldEnvironment", true, false):
			_env = (n as WorldEnvironment).environment
	var env := _env
	if env != null:
		env.fog_enabled = true
		env.fog_mode = Environment.FOG_MODE_DEPTH
		env.fog_light_color = Color(0.86, 0.50, 0.33)
		env.fog_depth_begin = 500.0
		env.fog_depth_end = 4000.0
		env.fog_density = 0.8
		env.fog_sky_affect = 0.0
	var cam := get_viewport().get_camera_3d()
	if cam == null or _rig == null:
		return
	# The knock: over it goes, away from the sow, with one small bounce.
	var fall := clampf((_t - KNOCK) / 0.42, 0.0, 1.0)
	var angle := deg_to_rad(84.0) * fall * fall
	if _t > KNOCK + 0.42:
		angle = deg_to_rad(84.0 - 7.0 * maxf(sin((_t - KNOCK - 0.42) * 11.0), 0.0) * exp(-(_t - KNOCK - 0.42) * 6.0))
	if _mode == "snout":
		angle = deg_to_rad(84.0)
	_rig.global_transform = Transform3D(Basis(AXIS.normalized(), angle) * _upright.basis, _foot + Vector3.UP * 0.05 * fall)
	var jolt := exp(-(_t - KNOCK) * 7.0) if _t >= KNOCK else 0.0
	var shake := Vector3(sin(_t * 71.0), sin(_t * 93.0 + 1.0), sin(_t * 57.0)) * jolt
	var eye: Vector3
	var aim: Vector3
	var fov: float
	var roll := 0.0
	if _mode == "tripod":
		var fill := SCREEN_H * 0.5 / tan(deg_to_rad(LENS_FOV * 0.5))
		var slow := smoothstep(0.0, 1.0, clampf(_t / 2.55, 0.0, 1.0))
		var dive := smoothstep(2.55, PUSH, _t)
		var from := _screen - AXIS * 1.5 + Vector3.UP * 0.66 + SIDE * 0.14
		var near := _screen - AXIS * 1.05 + Vector3.UP * 0.42 + SIDE * 0.06
		# The dive follows the screen on its way down, straight out of its face.
		var now := _rig.to_global(_mid)
		var out := _rig.global_basis.z.normalized()
		eye = from.lerp(near, slow).lerp(now + out * fill, dive) + shake * 0.03
		aim = (_screen - Vector3.UP * 0.12).lerp(now, dive) + shake * 0.05
		fov = LENS_FOV
		cam.near = 0.04
		if _dir != "":
			var img := Image.load_from_file("%s/f%08d.png" % [_dir, _first + roundi(_t * 30.0)])
			if img != null:
				img.convert(Image.FORMAT_RGB8)
				if img.get_size() != Vector2i(1080, 1920):
					img.resize(1080, 1920, Image.INTERPOLATE_LANCZOS)
				_screen_tex.update(img)
	elif _mode == "snout":
		var u := smoothstep(0.0, 1.0, clampf((_t - SNOUT_AT) / 1.1, 0.0, 1.0))
		eye = _foot - SIDE * 2.1 + Vector3.UP * 0.55
		aim = eye + AXIS * 4.0 + Vector3.UP * 0.5
		var sniff := sin(_t * 17.0) * 0.025 * smoothstep(0.9, 1.1, _t - SNOUT_AT)
		var at := Vector3(eye.x, _foot.y, eye.z) + AXIS * (lerpf(4.2, 1.75, u) + sniff)
		var scale := 0.95
		_boar.set_instance_transform(0, Transform3D(Basis.looking_at(-AXIS, Vector3.UP).scaled(Vector3.ONE * scale), at))
		var speed := 2.2 * (1.0 - u)
		_boar.set_instance_custom_data(0, BoarModels.custom(BoarModels.SOW, BoarModels.step(0.2, 2.2 * u, speed, scale, BoarModels.SOW),
				BoarModels.gait(speed, scale, BoarModels.SOW), 0.0, true, 0.4))
		roll = deg_to_rad(9.0)
		fov = 52.0
		cam.near = 0.05
	else:
		# From above on the camera and the herd that is coming; then after the herd, and up into the skyline.
		var herd := _foot + AXIS * (-0.3 + 3.4 * maxf(_t - KNOCK, 0.0))
		var u := smoothstep(4.0, 8.0, _t)
		var drift := maxf(_t - 8.0, 0.0)
		var above := -AXIS * 7.2 + SIDE * 3.6 + Vector3.UP * 16.0
		var at_rise := _foot + AXIS * (-0.3 + 3.4 * (4.0 - KNOCK))
		var end := Vector3(993.0, 58.0, -1020.0) + (PALACE - Vector3(993.0, 0.0, -1020.0)).normalized() * (5.0 * drift)
		var via1 := at_rise - AXIS * 30.0 + SIDE * 18.0 + Vector3.UP * 40.0
		var via2 := end + AXIS * 30.0 + Vector3.UP * 4.0
		eye = herd + above if u <= 0.0 else _bezier(at_rise + above, via1, via2, end, u)
		eye += shake * 0.3
		var from_dir := (herd + AXIS * 0.6 - eye).normalized()
		var far_dir := (Vector3(PALACE.x, 70.0, PALACE.z) - eye).normalized()
		aim = eye + from_dir.slerp(far_dir, smoothstep(0.1, 0.85, u)) * 100.0 + shake * 1.5
		fov = lerpf(31.0, 30.0, u)
		cam.near = 0.5
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = fov
	cam.far = 9000.0
	cam.look_at_from_position(eye, aim, Vector3.UP)
	if roll != 0.0:
		cam.rotate_object_local(Vector3.BACK, roll)
