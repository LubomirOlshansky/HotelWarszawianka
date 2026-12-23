extends SceneTree
## The low-poly boar family (boar_models.gd) on a plain floor. Needs a renderer (xvfb), not --headless:
##   godot --path game --resolution 1280x720 --script res://tools/boar_family_sheet.gd -- --out=DIR
##   [--view=side|front|back|top|city] [--speed=1.0] [--frames=N] [--graze=0..1] [--old] [--lone]
## Saves DIR/VIEW_000.png and on, 30 frames a second of a sow, a tusked boar, piglets and an older young one
## walking at --speed. --old draws the boars of before (boar.gd) the way the reels drew them.

const BoarModels := preload("res://scripts/boar_models.gd")
const Boar := preload("res://scripts/boar.gd")
const VIEWS := {"side": [90.0, 8.0, 5.2], "front": [205.0, 14.0, 5.2], "back": [330.0, 22.0, 5.2], "top": [120.0, 60.0, 5.6], "city": [135.0, 38.0, 9.0]}
## [kind, x, z, scale, extra, tone]
const CAST := [[0, 0.0, -1.7, 1.0, false, 0.5], [0, 1.1, 0.35, 1.08, true, 0.2], [1, -0.55, 0.2, 1.0, true, 0.5],
		[1, 0.1, 0.75, 1.0, true, 0.8], [1, -0.5, 1.15, 1.0, true, 0.2], [1, 0.25, 1.65, 1.3, false, 0.5]]

var _out := "user://boar_family"
var _view := "side"
var _speed := 1.0
var _frames := 1
var _graze := 0.0
var _old := false
## Only the tusked boar and one piglet.
var _lone := false
var _mm: MultiMesh
var _rigs: Array = []
var _phases := PackedFloat32Array()
var _floor: MeshInstance3D
var _n := -4


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		match a.get_slice("=", 0):
			"--out": _out = v
			"--view": _view = v
			"--speed": _speed = float(v)
			"--frames": _frames = int(v)
			"--graze": _graze = float(v)
			"--old": _old = true
			"--lone": _lone = true
	DirAccess.make_dir_recursive_absolute(_out)
	RenderingServer.global_shader_parameter_set("lights_on", 0.0)
	RenderingServer.global_shader_parameter_set("daylight", 1.0)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#9fb6c9")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#aebccc")
	env.environment.ambient_light_energy = 0.55
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	root.add_child(sun)
	sun.look_at_from_position(Vector3(4, 6, -2), Vector3.ZERO)
	# Paving lines that go by with the ground: a hoof that slides shows against them.
	_floor = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	_floor.mesh = pm
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nvarying vec3 p;\nvoid vertex() { p = VERTEX; }\nvoid fragment() { vec2 g = step(0.96, fract(p.xz * 2.0)); ALBEDO = mix(vec3(0.36, 0.37, 0.33), vec3(0.24), max(g.x, g.y)); ROUGHNESS = 1.0; }"
	var fm := ShaderMaterial.new()
	fm.shader = sh
	_floor.material_override = fm
	root.add_child(_floor)
	_phases.resize(CAST.size())
	for i in CAST.size():
		_phases[i] = fposmod(i * 0.37, 1.0)
	if _old:
		for c: Array in CAST:
			var rig := Boar.build(Boar.Wings.NONE, c[0] == 1)
			var n: Node3D = rig["root"]
			n.rotation.y = PI
			n.scale = Vector3.ONE * float(c[3]) * (0.75 if c[0] == 1 else 1.0)
			n.position = Vector3(c[1], 0, c[2])
			root.add_child(n)
			_rigs.append(rig)
	else:
		_mm = MultiMesh.new()
		_mm.transform_format = MultiMesh.TRANSFORM_3D
		_mm.use_custom_data = true
		_mm.mesh = BoarModels.mesh()
		_mm.instance_count = CAST.size()
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = _mm
		mmi.material_override = BoarModels.material()
		root.add_child(mmi)
		print("boar_family_sheet: %d triangles" % (_mm.mesh.surface_get_array_index_len(0) / 3))
	var v: Array = VIEWS[_view]
	var cam := Camera3D.new()
	cam.fov = 32.0
	root.add_child(cam)
	var look := Vector3(0.1, 0.4, -0.1)
	var yaw := deg_to_rad(v[0])
	var up := deg_to_rad(v[1])
	cam.look_at_from_position(look + Vector3(sin(yaw) * cos(up), sin(up), cos(yaw) * cos(up)) * float(v[2]) * 1.35, look)
	_pose(0)


func _pose(f: int) -> void:
	var t := f / 30.0
	_floor.position.z = fposmod(_speed * t, 0.5)
	for i in CAST.size():
		var c: Array = CAST[i]
		if _lone and not i in [1, 2]:
			_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -5, 0)))
			continue
		if _old:
			Boar.pose_trot(_rigs[i], t + i * 0.13, 2.6)
			continue
		if f > 0:
			_phases[i] = BoarModels.idle(_phases[i], 1.0 / 30.0) if _speed <= 0.0 else BoarModels.step(_phases[i], _speed / 30.0, _speed, c[3], c[0])
		_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(c[3])), Vector3(c[1], 0, c[2])))
		_mm.set_instance_custom_data(i, BoarModels.custom(c[0], _phases[i], BoarModels.gait(_speed, c[3], c[0]), _graze, c[4], c[5]))


func _process(_dt: float) -> bool:
	if _n >= 0:
		root.get_texture().get_image().save_png("%s/%s_%03d.png" % [_out, _view, _n])
	_n += 1
	if _n >= _frames:
		print("boar_family_sheet: OK")
		return true
	_pose(maxi(_n, 0))
	return false
