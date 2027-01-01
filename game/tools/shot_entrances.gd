extends SceneTree
## Capture the ranked entrance survey from the pavement at pedestrian eye height.
##   godot --path game --resolution 1600x1000 --script res://tools/shot_entrances.gd --quit-after 36000 -- --nosave --report=FILE [--out=DIR] [--top=30]
## FILE is entrances.json. The default output is its sibling frames/ directory. Requires a renderer.

const Builder := preload("res://scripts/map_builder.gd")
const Streamer := preload("res://scripts/sector_streamer.gd")
const FrontKit := preload("res://scripts/front_kit.gd")
const Tod := preload("res://scripts/time_of_day.gd")
const Survey := preload("res://tools/check_entrances.gd")

var _map: Builder
var _camera: Camera3D
var _sectors: Dictionary[Vector2i, Node3D] = {}
var _keys: Dictionary[Vector2i, bool] = {}
var _runtime := false


func _initialize() -> void:
	_run.call_deferred()


## Load only sectors around the current frame, as the game does. For the special kino negative
## control, build those sectors again with the same omitted floors as the survey.
func _run() -> void:
	if DisplayServer.get_name() == "headless":
		_fail("requires a renderer")
		return
	var report := ""
	var output := ""
	var top := 30
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--report="):
			report = _absolute(arg.trim_prefix("--report="))
		elif arg.begins_with("--out="):
			output = _absolute(arg.trim_prefix("--out="))
		elif arg.begins_with("--top="):
			var count := arg.trim_prefix("--top=")
			if not count.is_valid_int() or int(count) < 1:
				_fail("--top must be a positive integer")
				return
			top = int(count)
	if report == "" or not FileAccess.file_exists(report):
		_fail("pass --report=FILE with an entrances.json report")
		return
	var doc := Survey._json(report)
	if int(doc.get("version", 0)) != 1 or not doc.get("findings") is Array:
		_fail("invalid entrance report")
		return
	var findings: Array = doc["findings"]
	if findings.is_empty():
		print("shot_entrances: no ranked deviations")
		quit(0)
		return
	var without := str(doc.get("without", ""))
	if not _open_city(without):
		return
	if output == "":
		output = report.get_base_dir().path_join("frames")
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		_fail("could not create the frame directory")
		return
	_light()
	_camera = Camera3D.new()
	_camera.near = 0.06
	_camera.far = 180.0
	root.add_child(_camera)
	_camera.make_current()
	for row: Dictionary in findings.slice(0, top):
		var limit := int(row.get("rank", 0))
		if limit < 1:
			_fail("invalid finding rank")
			return
		var at := Vector2(row["x"], row["z"])
		if not _show_near(at):
			return
		var prop := _place_prop(row.get("prop", {}))
		_frame(row)
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var file := "%03d.png" % limit
		if image == null or image.is_empty() or image.save_png(output.path_join(file)) != OK:
			_fail("could not write frame " + file)
			return
		if prop != null:
			prop.free()
		print("shot_entrances: %s %s" % [file, row["id"]])
	print("shot_entrances: %d frames" % mini(top, findings.size()))
	quit(0)


func _open_city(without: String) -> bool:
	if without == "km_":
		var index := Survey._json(Survey.INDEX)
		if index.is_empty() or not FileAccess.file_exists(Survey.TERRAIN):
			return _fail("missing split index or terrain for the Kino counterexample")
		_runtime = true
		_map = Builder.new()
		var building := ShaderMaterial.new()
		building.shader = preload("res://shaders/building.gdshader")
		var flat := ShaderMaterial.new()
		flat.shader = preload("res://shaders/ground.gdshader")
		_map.setup_streamed(index, building, flat)
		# Build the normal cinema itself separately. Omitting the floors from its builder input
		# would lift the doors with the pavement and erase the counterexample in the picture.
		# Keep the cinema's ground-height input while replacing the ground mesh in _show_near.
	elif without == "" and ResourceLoader.exists(Survey.PREBUILT_INDEX):
		var packed := ResourceLoader.load(Survey.PREBUILT_INDEX, "PackedScene") as PackedScene
		if packed == null:
			return _fail("could not open the prebuilt city index")
		_map = packed.instantiate() as Builder
	else:
		return _fail("missing prebuilt city index or unsupported report variant")
	root.add_child(_map)
	if not _runtime:
		Streamer.ready_prebuilt(_map)
	var keys: Array[Vector2i] = []
	for k: Array in _map.index_data["sectors"]["keys"]:
		var key := Vector2i(int(k[0]), int(k[1]))
		_keys[key] = true
		keys.append(key)
	_map.open_maps(keys, 9)
	return true


func _show_near(at: Vector2) -> bool:
	var centre := Builder.sector_of(at.x, at.y)
	var wanted: Array[Vector2i] = []
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var key := centre + Vector2i(dx, dz)
			if _keys.has(key):
				wanted.append(key)
	if not _keys.has(centre):
		return _fail("finding lies outside the baked sectors")
	for key: Vector2i in _sectors.keys():
		if key not in wanted:
			_map.city_maps.detach(key)
			_sectors[key].free()
			_sectors.erase(key)
	for key in wanted:
		if _sectors.has(key):
			continue
		var sector: Node3D
		if _runtime:
			if not FileAccess.file_exists(Survey.SECTORS + "%d_%d.json" % [key.x, key.y]):
				return _fail("missing runtime sector " + Builder.sector_name(key))
			sector = _map.build_sector(key, false, false)
			_replace_ground(sector, key)
		else:
			var path := Survey.SECTORS + Builder.sector_name(key) + ".scn"
			var packed := ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene if ResourceLoader.exists(path) else null
			if packed == null:
				return _fail("missing prebuilt sector " + Builder.sector_name(key))
			sector = packed.instantiate() as Node3D
		_map.add_child(sector)
		if sector.has_meta("map_slices"):
			_map.city_maps.attach(key, sector.get_meta("map_slices"))
			_map.city_maps.show(key)
		_sectors[key] = sector
	return true


## For a counterexample frame retain every original building, swap only the pavement batch.
func _replace_ground(sector: Node3D, key: Vector2i) -> void:
	var floors: Array[Dictionary] = _map._sunk.duplicate()
	Survey._drop_floors(_map, "km_")
	_map._fine_ready = false
	var old_ground := _map.build_sector(key, false, false)
	for child in sector.get_children():
		if child is MeshInstance3D and (child as MeshInstance3D).material_override == _map.flat_material:
			child.free()
	for child in old_ground.get_children():
		if child is MeshInstance3D and (child as MeshInstance3D).material_override == _map.flat_material:
			old_ground.remove_child(child)
			sector.add_child(child)
	old_ground.free()
	_map._sunk = floors
	_map._index_sunk()
	_map._fine_ready = false


func _light() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("#9ebbd2")
	root.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	root.add_child(sun)
	var post := ShaderMaterial.new()
	post.shader = preload("res://shaders/post.gdshader")
	var tod := Tod.new()
	root.add_child(tod)
	tod.setup(world.environment, sun, post, -50.0)
	tod.set_mode(Tod.DAY, true)


## Put the camera eye 1.6 m above a measured approach point. Frame the opening and the
## pavement on the same ray, even when the sill is under the drawn ground.
func _frame(row: Dictionary) -> void:
	var out := Survey._heading(row)
	var x := float(row["x"])
	var z := float(row["z"])
	var sill := float(row["sill_y"])
	var head_y := float(row["opening_head_y"])
	var strips: Array = row["ground_samples"]
	var near: Dictionary = (strips[strips.size() / 2] as Array)[0]
	var pavement := float(near["y"]) if near["y"] != null else sill
	var along := Vector2(out.y, -out.x)
	# Far enough back and high enough to show the house above ground that covers its ground floor.
	var at := Vector2(x, z) + out * 9.0 + along * 2.5
	_camera.position = Vector3(at.x, maxf(maxf(sill, pavement), _map.ground_height(at.x, at.y)) + 3.2, at.y)
	_camera.look_at(Vector3(x, (maxf(head_y, pavement) + minf(sill, pavement)) * 0.5 + 0.3, z))
	_camera.fov = 62.0
	# No see-through hole: the game's fade round the driver would dither the house away.
	var faded: Array = [_map.building_material, load("res://map/shared/building.res")]
	faded.append_array(_map.fade_materials)
	for m: Variant in faded:
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("fade_radius", 0.0)


## Dynamic kebab props are reused from FrontKit, with the exact transform saved by the survey.
func _place_prop(data: Dictionary) -> MeshInstance3D:
	if data.is_empty():
		return null
	var p: Array = data["at"]
	var node := MeshInstance3D.new()
	node.position = Vector3(p[0], p[1], p[2])
	node.rotation.y = float(data["yaw"])
	if data["kind"] == "cart":
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		FrontKit.add_kebab_cart(st, Transform3D.IDENTITY, str(data["name"]), str(data["look"]))
		node.mesh = st.commit()
	else:
		node.mesh = FrontKit.kebab_booth(str(data["name"]), str(data["look"]))
	node.material_override = _map.chain_front_material
	root.add_child(node)
	return node


static func _absolute(path: String) -> String:
	if path.is_empty():
		return ""
	var expanded := ProjectSettings.globalize_path(path)
	return expanded if expanded.is_absolute_path() else OS.get_environment("PWD").path_join(expanded)


func _fail(why: String) -> bool:
	print("shot_entrances: " + why)
	quit(1)
	return false
