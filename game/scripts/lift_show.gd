extends Node3D
## The camera-to-panorama reel (F 2026-12-26, after instagram.com/p/DZhznR2AMkh): one take through a film camera on
## Most Świętokrzyski. A wild sow runs up to the lens with her piglets behind, sniffs it and knocks the camera over,
## and the camera takes off into the skyline at sunset. Videos only (still_reel.gd "lift").

const BoarModels := preload("res://scripts/boar_models.gd")

const AXIS := Vector3(-0.815, 0.0, 0.579)  ## along the bridge, towards the centre
const SIDE := Vector3(0.579, 0.0, 0.815)  ## the bridge's south side
const PALACE := Vector3(-1214.0, 0.0, 247.0)
const END := Vector3(993.0, 58.0, -1020.0)  ## where the flight stops: pylon, river and every tower in a 9:16 frame
const SNIFF := 1.3  ## the sow reaches the lens
const KNOCK := 2.25  ## and takes it with her
const TAKEOFF := 2.65
const UP_THERE := 5.8  ## the panorama is reached
const EYE_H := 0.62  ## the lens above the deck: a boar's own height
const PIGLETS := 5

var spec: Dictionary = {}
var _map: Node = null
var _t := 0.0
var _done := false
var _env: Environment = null
var _foot := Vector3.ZERO
var _boar: MultiMesh = null


func setup(d: Dictionary, map: Node) -> void:
	spec = d
	_map = map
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
	var p: Array = spec.get("camera", [816.8, -945.7])
	_foot = Vector3(p[0], _ground(p[0], p[1]), p[1])
	_herd()


## The sow (instance 0) and her piglets.
func _herd() -> void:
	_boar = MultiMesh.new()
	_boar.transform_format = MultiMesh.TRANSFORM_3D
	_boar.use_custom_data = true
	_boar.mesh = BoarModels.mesh()
	_boar.instance_count = 1 + PIGLETS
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


## How far in front of the camera boar `i` is at second `t`, along the line to the Palace.
func _ahead(i: int, t: float) -> float:
	if i == 0:
		var run := clampf(t / SNIFF, 0.0, 1.0)
		var d := lerpf(5.4, 2.05, run * (2.0 - run) * 0.35 + run * 0.65)
		d -= 0.2 * smoothstep(SNIFF, KNOCK, t)
		d -= 0.5 * smoothstep(KNOCK - 0.1, KNOCK + 0.1, t)  # the shove
		return d - 1.7 * maxf(t - KNOCK - 0.1, 0.0)
	var k := i - 1
	var from: float = [4.4, 5.0, 6.2, 7.4, 8.8][k]
	var stop: float = [2.7, 2.9, 3.5, 3.9, 4.4][k]
	return maxf(from - 2.9 * t, stop) - 1.3 * maxf(t - TAKEOFF, 0.0)


func _move_herd(origin: Vector3, h: Vector3) -> void:
	var across := h.cross(Vector3.UP).normalized()
	for i in 1 + PIGLETS:
		var kind: int = BoarModels.SOW if i == 0 else BoarModels.PIGLET
		var scale := 0.95 if i == 0 else 0.72
		var off: float = 0.0 if i == 0 else [-0.8, 0.75, -0.45, 1.0, 0.2][i - 1]
		var d := _ahead(i, _t)
		var speed := maxf((_ahead(i, _t - 0.03) - _ahead(i, _t + 0.03)) / 0.06, 0.0)
		var at := origin + h * d + across * (off + sin(_t * 5.0 + i * 1.7) * 0.05 * minf(speed, 1.0))
		var yaw := 0.0
		if i == 0 and _t > SNIFF - 0.1 and _t < KNOCK:
			yaw = sin(_t * 9.0) * 0.13  # the nose works left and right
			at += h * sin(_t * 19.0) * 0.035
		at.y = _ground(at.x, at.z)
		var face := Basis.looking_at(-h, Vector3.UP).rotated(Vector3.UP, yaw)
		_boar.set_instance_transform(i, Transform3D(face.scaled(Vector3.ONE * scale), at))
		var gone := _ahead(i, 0.0) - d
		_boar.set_instance_custom_data(i, BoarModels.custom(kind, BoarModels.step(0.17 * i, gone, speed, scale, kind),
				BoarModels.gait(speed, scale, kind), 0.0, true, 0.4 + 0.05 * i))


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
	if cam == null or _boar == null:
		return
	var h := (PALACE - _foot) * Vector3(1, 0, 1)
	h = h.normalized()
	_move_herd(_foot, h)
	var right := h.cross(Vector3.UP).normalized()
	var lens := _foot + Vector3.UP * EYE_H
	# The knock: the picture rolls and looks up at the sky.
	var fall := smoothstep(KNOCK, TAKEOFF, _t)
	var jolt := exp(-(_t - KNOCK) * 6.0) if _t >= KNOCK else 0.0
	var shake := Vector3(sin(_t * 71.0), sin(_t * 93.0 + 1.0), sin(_t * 57.0)) * jolt
	var knocked := lens - h * 0.3 * fall + Vector3.UP * 0.15 * fall
	var level := h.rotated(right, deg_to_rad(7.0))
	var up_sky := h.rotated(right, deg_to_rad(7.0 + 38.0 * fall))
	var u := smoothstep(TAKEOFF, UP_THERE, _t)
	var drift := maxf(_t - UP_THERE, 0.0)
	var end := END + (PALACE - END).normalized() * (5.0 * drift)
	var eye := knocked if u <= 0.0 else _bezier(knocked, knocked + Vector3.UP * 24.0 + SIDE * 14.0 - h * 8.0, END + h * 30.0 + Vector3.UP * 4.0, end, u)
	# Up and over: first back down at the family it leaves, then out to the city.
	var to_herd := (_foot + h * 0.5 - eye).normalized()
	var to_city := (Vector3(PALACE.x, 70.0, PALACE.z) - eye).normalized()
	var dir := up_sky.slerp(to_herd, smoothstep(TAKEOFF, 3.4, _t)) if _t > TAKEOFF else (level if fall <= 0.0 else up_sky)
	dir = dir.slerp(to_city, smoothstep(3.7, 5.3, _t))
	var roll := deg_to_rad(34.0) * fall * (1.0 - smoothstep(TAKEOFF, 3.3, _t))
	cam.near = 0.04 if _t < 3.2 else 0.5
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = lerpf(50.0, 30.0, smoothstep(3.6, 5.4, _t))
	cam.far = 9000.0
	cam.look_at_from_position(eye + shake * 0.06, eye + dir * 100.0 + shake * 3.0, Vector3.UP)
	if roll != 0.0:
		cam.rotate_object_local(Vector3.BACK, roll)
