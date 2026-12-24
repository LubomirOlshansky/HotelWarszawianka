extends SceneTree
## The stage of the pixel scenes (skill `pixel-scene`): builds only the city sectors a picture needs, with the
## game's own materials, then draws scene scripts on demand, so a change to a scene is seen in seconds while the
## city (about 2 minutes) is built once. Started and fed by run.sh.
##   -- --nosave --here=<this folder> --work=DIR --near=X,Z,R;X,Z,R
## Each line of DIR/jobs is: scene script, part ("-" for none), out folder, test or full. The scene's
## `static func go(tree, stage)` draws; "quit" ends the stage.

const MapBuilder := preload("res://scripts/map_builder.gd")

## For the scenes: this folder, the part to draw, where to, and whether only every tenth picture is wanted.
var here := ""
var part := ""
var out := ""
var test := false
var map: Node3D
var sun: DirectionalLight3D
var mats: Array[ShaderMaterial] = []

var _work := ""
var _near: Array[Vector3] = []
var _done := 0
var _busy := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--here="):
			here = a.trim_prefix("--here=")
		elif a.begins_with("--work="):
			_work = a.trim_prefix("--work=")
		elif a.begins_with("--near="):
			for spot in a.trim_prefix("--near=").split(";"):
				var v := spot.split_floats(",")
				_near.append(Vector3(v[0], v[1], v[2]))
	root.disable_3d = true
	_light()
	_city()
	print("STAGE READY")


func _light() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#a8cde6")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b6c6db")
	env.ambient_light_energy = 0.7
	var world := WorldEnvironment.new()
	world.environment = env
	root.add_child(world)
	sun = DirectionalLight3D.new()
	sun.light_color = Color("#ffe8c8")
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 260.0
	sun.shadow_bias = 0.06
	root.add_child(sun)


func _city() -> void:
	for path: String in ["res://shaders/building.gdshader", "res://shaders/ground.gdshader"]:
		var m := ShaderMaterial.new()
		m.shader = load(path)
		mats.append(m)
	map = MapBuilder.new()
	map.season = "summer"
	root.add_child(map)
	map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json")), mats[0], mats[1])
	map.data = map.index_data
	for k: Array in map.index_data["sectors"]["keys"]:
		var key := Vector2i(int(k[0]), int(k[1]))
		var rect := Rect2(Vector2(key) * MapBuilder.SECTOR, Vector2.ONE * MapBuilder.SECTOR)
		for spot in _near:
			if rect.grow(spot.z).has_point(Vector2(spot.x, spot.y)):
				map.add_child(map.build_sector(key))
				break


func _process(_dt: float) -> bool:
	if _busy:
		return false
	var jobs := FileAccess.get_file_as_string(_work + "/jobs").split("\n", false)
	if jobs.size() <= _done:
		OS.delay_msec(100)
		return false
	var job := jobs[_done].split(" ")
	_done += 1
	if job[0] == "quit":
		return true
	part = job[1]
	out = job[2] + "/"
	test = job[3] == "test"
	DirAccess.make_dir_recursive_absolute(out)
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(job[0])
	if script.reload() != OK:
		print("JOB %d BAD" % _done)
	else:
		_busy = true
		_draw(script)
	return false


func _draw(script: GDScript) -> void:
	await script.go(self, self)
	print("JOB %d DONE" % _done)
	_busy = false
