extends SceneTree
## Warsaw street kit from the driving camera. With a renderer:
##   godot --path game --quit-after 300 --script res://tools/kit_sheet.gd -- --nosave --out=build/kit
## Add --headless for triangle budgets and bounds. --out is a directory, relative to the project.

const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Props := preload("res://scripts/props.gd")
const Furniture := preload("res://scripts/furniture_models.gd")
const Barriers := preload("res://scripts/city_barriers.gd")
const Builder := preload("res://scripts/map_builder.gd")
const Models := preload("res://scripts/models.gd")
const Storefronts := preload("res://scripts/storefronts.gd")

const CELL := Vector2i(540, 420)
const COLUMNS := 3


## Wait until the root can host a viewport or the fixture instances.
func _initialize() -> void:
	_run.call_deferred()


## Use the real factories for both the budgets and the pictures, including the city's shelter glow.
func _run() -> void:
	var fixture := Furniture.fixture_material()
	var actor := Models.material()
	var building := ShaderMaterial.new()
	building.shader = preload("res://shaders/building.gdshader")
	# The city fades walls close to the camera; a sheet wants the piece whole.
	building.set_shader_parameter("fade_radius", 0.001)
	var sw: Array = Storefronts.METRO_BUTTERFLIES["Świętokrzyska"]
	var pieces: Array[Array] = []
	for ref: String in ["1", "6", "3", "2"]:
		pieces.append(["butterfly " + ref, _metro("butterfly", sw[1][ref], sw[0]), 620, actor])
	pieces.append_array([
		["lift", _metro("lift"), 270, actor],
		["shelter", Furniture.shelter(Builder.SHELTER_POSTER), 540, fixture],
		["stop rail (one frame)", _rail(), 30, building],
		["bench", Furniture.street_bench(), 66, fixture],
		["ad column", Furniture.ad_column(), 200, fixture],
		["bollard", _bollard(), 30, actor],
	])
	var errors := 0
	for piece: Array in pieces:
		var mesh: ArrayMesh = piece[1]
		if mesh == null:
			printerr("  No mesh for ", piece[0])
			errors += 1
			continue
		var limit: int = piece[2]
		var faces := mesh.get_faces()
		var count := floori(faces.size() / 3.0)
		var bounds := mesh.get_aabb()
		print("%-22s %3d / %3d triangles   min %s   max %s" % [piece[0], count, limit, bounds.position, bounds.end])
		if count == 0 or count > limit or mesh.get_surface_count() != 1 or bounds.position.y < -0.001:
			printerr("  Invalid count, surface count or bounds for ", piece[0])
			errors += 1
		for i in range(0, faces.size(), 3):
			if (faces[i + 1] - faces[i]).cross(faces[i + 2] - faces[i]).length_squared() < 0.000000000001:
				printerr("  Degenerate triangle in ", piece[0])
				errors += 1
				break

	var out := ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	if errors == 0 and not out.is_empty() and DisplayServer.get_name() != "headless":
		if not out.is_absolute_path():
			out = ProjectSettings.globalize_path("res://" + out)
		var status := DirAccess.make_dir_recursive_absolute(out)
		if status != OK:
			printerr("kit_sheet: could not create output directory (", error_string(status), ")")
			errors += 1
		else:
			for night: bool in [false, true]:
				var file := "kit-night.png" if night else "kit-day.png"
				status = await _picture(pieces, out.path_join(file), night)
				if status != OK:
					printerr("kit_sheet: could not save ", file, " (", error_string(status), ")")
					errors += 1
	print("kit_sheet: ", "OK" if errors == 0 else "FAIL")
	quit(int(errors != 0))


## Route metro and bollard samples through the same batched entry points used on the street.
func _metro(form: String, size := Vector3.ZERO, colour := Color.TRANSPARENT) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.add_metro_entrance(st, Transform3D.IDENTITY, form, false, size, colour)
	return st.commit()


func _bollard() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.add_bollards(st, Transform3D.IDENTITY, 1)
	return st.commit()


## Feed one straight 2 m run to the real barrier builder, using a level base on the sheet.
func _rail() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var map := Builder.new()
	var barriers := Barriers.new(map)
	barriers.stop_rail_along(st, PackedVector2Array([Vector2(-1, 0), Vector2(1, 0)]), 1.12,
			Color("#222629"), false, &"rail", Callable(), 0.0, 0.0)
	map.free()
	return st.commit()


## Assemble one image per light setting. Each cell has the same camera and ground and draws
## the sample in isolation, so neighbours cannot mask a profile or cast shadows on it.
func _picture(pieces: Array[Array], path: String, night: bool) -> Error:
	var rows := ceili(pieces.size() / float(COLUMNS))
	var sheet := Image.create(CELL.x * COLUMNS, CELL.y * rows, false, Image.FORMAT_RGB8)
	sheet.fill(Color("#5e656b") if night else Color("#b6bbbe"))

	var view := SubViewport.new()
	view.size = CELL
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color("#313844") if night else Color("#bec7ce")
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color("#939db2") if night else Color("#dce6f0")
	sky.environment.ambient_light_energy = 0.32 if night else 0.69
	view.add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_color = Color("#b7c5e2") if night else Color("#fff4df")
	sun.light_energy = 0.18 if night else 0.85
	sun.shadow_enabled = true
	view.add_child(sun)
	# The game's own clock turns the shaders' lamps on (check_night_sync a: nobody else writes them);
	# it gets a light and a sky of its own, so the sheet keeps its plain studio light.
	var clock := TimeOfDay.new()
	var clock_sun := DirectionalLight3D.new()
	clock.setup(Environment.new(), clock_sun, ShaderMaterial.new(), -52.0)
	root.add_child(clock)
	clock.set_process(false)
	clock.set_mode(TimeOfDay.NIGHT if night else TimeOfDay.DAY, true)
	var camera := Camera3D.new()
	camera.fov = 42.0
	view.add_child(camera)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props.box(st, Vector3(0, -0.201, 0), Vector3(80, 0.4, 80), Color("#7f8284"))
	var ground := MeshInstance3D.new()
	ground.mesh = st.commit()
	ground.material_override = Models.material()
	view.add_child(ground)

	var offset := Vector3(0.48, 0, -0.88).normalized() * 14.0
	for i in pieces.size():
		var piece := pieces[i]
		var sample := _sample(piece)
		view.add_child(sample)
		var centre: Vector3 = (piece[1] as ArrayMesh).get_aabb().get_center()
		camera.position = Vector3(centre.x, 6.5, centre.z) + offset
		camera.look_at(camera.position - offset + Vector3.DOWN * (14.0 * tan(deg_to_rad(17.0))))
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var shot := view.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		var cell := Vector2i(i % COLUMNS, floori(i / float(COLUMNS)))
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, CELL), cell * CELL)
		sample.free()
	view.free()
	clock.free()
	clock_sun.free()
	return sheet.save_png(path)


## Use a MultiMesh for the shelter's existing poster glow input and the column's instance colour.
func _sample(piece: Array) -> GeometryInstance3D:
	if piece[0] in ["shelter", "ad column"]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = piece[0] == "shelter"
		mm.use_colors = piece[0] == "ad column"
		mm.mesh = piece[1]
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D.IDENTITY)
		if mm.use_custom_data:
			mm.set_instance_custom_data(0, Builder.SHELTER_GLOW)
		else:
			mm.set_instance_color(0, Color("#e4d9c6"))
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = piece[3]
		return node
	var node := MeshInstance3D.new()
	node.mesh = piece[1]
	node.material_override = piece[3]
	return node
