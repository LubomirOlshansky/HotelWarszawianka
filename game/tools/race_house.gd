extends SceneTree
## Pictures of a race street's houses alone, without the city: a few seconds instead of a minute, for the
## builder's own rounds (skill `race-street`). Each house square on and as the race's camera sees it.
##
##   xvfb-run -a godot --path game --resolution 1280x640 --script res://tools/race_house.gd -- FILE [--only=2,3] [--out=DIR] [--night]
##
## FILE: a name under data/street_level (koszyki_loop, koszyki_loop/poznanska). Prints each house's triangles.

const StreetLevel := preload("res://scripts/street_level.gd")
const Models := preload("res://scripts/models.gd")

var _out := "/tmp"
var _views: Array = []
var _cam: Camera3D
var _t := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var only: Array = []
	var night := "--night" in args
	for a in args:
		if a.begins_with("--only="):
			only = Array(a.trim_prefix("--only=").split(",")).map(func(s: String) -> int: return int(s))
		elif a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
	var rows: Array = StreetLevel.read(args[0]).get("houses", [])
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#0b1026") if night else Color("#a9cfe4")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#8fa3c8")
	env.environment.ambient_light_energy = 0.25 if night else 0.75
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.05 if night else 1.1
	sun.light_color = Color("#ffe9c4")
	world.add_child(sun)
	if night and RenderingServer.global_shader_parameter_get_list().has(&"night"):
		RenderingServer.global_shader_parameter_set(&"night", 1.0)
	_cam = Camera3D.new()
	world.add_child(_cam)
	var mat := Models.material()
	for i in rows.size():
		if not only.is_empty() and i not in only:
			continue
		var row: Dictionary = rows[i]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		StreetLevel.add_house(st, row, func(_x: float, _z: float) -> float: return 0.0)
		var mesh := MeshInstance3D.new()
		mesh.mesh = st.commit()
		mesh.material_override = mat
		mesh.visible = false
		world.add_child(mesh)
		print("%d  %6d triangles  %s" % [i, (mesh.mesh as ArrayMesh).surface_get_array_len(0) / 3, str(row.get("street", ""))])
		var a := Vector3(row["from"][0], 0, row["from"][1])
		var b := Vector3(row["to"][0], 0, row["to"][1])
		var right := (b - a).normalized()
		var out := Vector3(-right.z, 0, right.x)
		var long := a.distance_to(b)
		var h := float(row["h"])
		var mid := (a + b) * 0.5
		var far := maxf(long * 0.62, h * 1.25) + 3.0
		_views.append([mesh, sun, out, mid + Vector3.UP * h * 0.5 + out * far, mid + Vector3.UP * h * 0.48, 50.0, "%02d_front" % i])
		# Down the street with the house on the right, then on the left.
		_views.append([mesh, sun, out, a - right * 9.0 + out * 8.0 + Vector3.UP * 5.0, a + right * minf(long, 22.0) + Vector3.UP * 3.4, 55.0, "%02d_right" % i])
		_views.append([mesh, sun, out, b + right * 9.0 + out * 8.0 + Vector3.UP * 5.0, b - right * minf(long, 22.0) + Vector3.UP * 3.4, 55.0, "%02d_left" % i])


func _process(_dt: float) -> bool:
	if _t >= _views.size() * 3:
		return true
	var v: Array = _views[_t / 3]
	if _t % 3 == 0:
		(v[0] as MeshInstance3D).visible = true
		(v[1] as DirectionalLight3D).look_at_from_position(Vector3.ZERO, -(v[2] as Vector3) + Vector3(0.45, -0.9, 0.2))
		_cam.fov = v[5]
		_cam.look_at_from_position(v[3], v[4])
	elif _t % 3 == 2:
		root.get_texture().get_image().save_png("%s/%s.png" % [_out, v[6]])
		(v[0] as MeshInstance3D).visible = false
	_t += 1
	return false
