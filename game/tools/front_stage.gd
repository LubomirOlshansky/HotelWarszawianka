extends SceneTree
## Houses of one street without the city and without a bake: the real builders, the real wall material, the game's clock.
## For correcting real fronts (skill real-fronts); the last look and the crooked check stay in the baked city.
##   xvfb-run -a godot --path game --resolution 1266x585 --script res://tools/front_stage.gd -- --nosave \
##       --sites=KEY,KEY "--spots=name:x,z,yaw;..." --out=DIR
## Needs a renderer (never --headless) and an imported project. Sites are landmark site keys. Spots are the car's
## places; the camera stands as Behind does (11.5 m back, 6.5 m up, 17 degrees down, 50 degrees wide).
## Not shown: chain signs (map_builder.gd draws them), ground height, pavement, lamps, trees, cars, people and
## houses that are not named. "Resources still in use" at exit comes from the quick quit.
const Fakes := preload("res://tools/fakes.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Models := preload("res://scripts/models.gd")

func _initialize() -> void:
	_run.call_deferred()

func _arg(key: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % key): return a.trim_prefix("--%s=" % key)
	return ""

static func prepare_output(out: String) -> Error:
	if out.strip_edges().is_empty():
		return ERR_INVALID_PARAMETER
	var err := DirAccess.make_dir_recursive_absolute(out)
	if err == OK and not DirAccess.dir_exists_absolute(out):
		return ERR_CANT_CREATE
	return err

static func write_picture(image: Image, path: String) -> Error:
	return image.save_png(path) if image != null else ERR_CANT_CREATE

func _run() -> void:
	var out := _arg("out")
	var err := prepare_output(out)
	if err != OK:
		push_error("front_stage: give a writable --out directory (got %s, %s)" % [out, error_string(err)])
		quit(1)
		return
	var t := Time.get_ticks_msec()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.BuilderMap.new()
	var b: Array = data["bounds"]
	map._roof_x0 = b[0]; map._roof_z0 = b[1]
	map._roof_nx = ceili((b[2] - b[0]) / map.ROOF_CELL); map._roof_nz = ceili((b[3] - b[1]) / map.ROOF_CELL)
	Landmarks.only_keys = _arg("sites").split(",")
	var marks = Landmarks.new(map, data)
	print("read ", Time.get_ticks_msec() - t, " ms"); t = Time.get_ticks_msec()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/building.gdshader")
	mat.set_shader_parameter("fade_radius", 0.001)
	var world := Node3D.new(); root.add_child(world)
	for key in _arg("sites").split(","):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		marks.build(st, Rect2(), key)
		var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = mat; world.add_child(mi)
		print(key, " ", mi.mesh.get_faces().size() / 3, " triangles")
	print("build ", Time.get_ticks_msec() - t, " ms"); t = Time.get_ticks_msec()
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(12000, 12000); g.mesh = pm
	var gm := StandardMaterial3D.new(); gm.albedo_color = Color("#8b8c8e"); g.material_override = gm; world.add_child(g)
	var env := Environment.new()
	var we := WorldEnvironment.new(); we.environment = env; world.add_child(we)
	var sun := DirectionalLight3D.new(); sun.shadow_enabled = true; world.add_child(sun)
	var clock := TimeOfDay.new()
	clock.setup(env, sun, ShaderMaterial.new(), -52.0)
	root.add_child(clock); clock.set_process(false)
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR  # as main.gd sets it; the clock only writes its colour
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var lamps := preload("res://scripts/map_builder.gd").new()  # only its lamp and shade maps, for the sectors round the spots
	lamps._load_ao(); lamps._load_lights(); lamps._load_water()
	var near: Array[Vector2i] = []
	for s in _arg("spots").split(";"):
		var at := s.split(":")[1].split_floats(",")
		for dx in [-40.0, 40.0]:
			for dz in [-40.0, 40.0]:
				var k := Vector2i(floori((at[0] + dx) / 512.0), floori((at[1] + dz) / 512.0))
				if not near.has(k): near.append(k)
	lamps.open_maps(near, near.size())
	for k in near: lamps.city_maps.attach(k, lamps.map_slices(k)); lamps.city_maps.show(k)
	print("lamps ", Time.get_ticks_msec() - t, " ms"); t = Time.get_ticks_msec()
	var cam := Camera3D.new(); cam.fov = 50.0; cam.far = 600.0; world.add_child(cam)
	for night in [false, true]:
		clock.set_mode(TimeOfDay.NIGHT if night else TimeOfDay.DAY, true)
		env.background_color = Color("#0b1026") if night else Color("#a9cfe4")
		for s in _arg("spots").split(";"):
			var p := s.split(":"); var v := p[1].split_floats(",")
			var ahead := -Vector3(sin(deg_to_rad(v[2])), 0, cos(deg_to_rad(v[2])))
			cam.position = Vector3(v[0], 6.5, v[1]) - ahead * 11.5
			cam.look_at(cam.position + ahead * 10.0 + Vector3.DOWN * 10.0 * tan(deg_to_rad(17.0)))
			for i in 2: await RenderingServer.frame_post_draw
			var path := out.path_join("%s-%s.png" % ["night" if night else "day", p[0]])
			err = write_picture(root.get_texture().get_image(), path)
			if err != OK:
				push_error("front_stage: could not save %s (%s)" % [path, error_string(err)])
				map.free()
				quit(1)
				return
	print("pictures ", Time.get_ticks_msec() - t, " ms")
	map.free(); quit()
