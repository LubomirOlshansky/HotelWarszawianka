extends SceneTree
## Night-lamp portrait sheet for the coupe and driver. Each view is a 1080x1920 PNG.
## godot --path game --resolution 320x180 --quit-after 600 --script res://tools/film_muscle_sheet.gd -- --nosave --out=DIR
## godot --headless --path game --quit-after 120 --script res://tools/film_muscle_sheet.gd -- --nosave --check

const FilmMuscle := preload("res://scripts/film_muscle.gd")
const FilmDriver := preload("res://scripts/film_driver.gd")

# Eye, target, vertical field of view. The two driver cameras are 5 to 6 m
# behind the jacket, with the left side of the car in view.
const VIEWS := {
	"front": [Vector3(0, 1.53, -8.92), Vector3(0, 0.76, -0.63), 37.0],
	"front_34": [Vector3(6.9, 2.4, -7.9), Vector3(0, 0.73, -0.28), 53.0],
	"side": [Vector3(-12.65, 1.9, 0.0), Vector3(0, 0.73, 0.0), 51.0],
	"rear_34": [Vector3(-6.9, 2.2, 8.1), Vector3(0, 0.71, 0.47), 53.0],
	"rear": [Vector3(0.0, 1.66, 9.05), Vector3(0, 0.75, 0.42), 37.0],
	"driver_back": [Vector3(-1.48, 1.47, 5.98), Vector3(-0.32, 0.98, 0.63), 54.0],
	"driver_rear_34": [Vector3(-4.42, 1.94, 4.82), Vector3(-0.34, 0.96, 0.32), 59.0],
}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var check := "--check" in args
	if not check and DisplayServer.get_name() == "headless":
		push_error("film_muscle_sheet: use --check for a headless build")
		quit(1)
		return
	var out := "res://../shots/film_muscle"
	for arg in args:
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	if not check and out.is_empty():
		push_error("film_muscle_sheet: --out= requires a directory")
		quit(1)
		return
	if out.is_relative_path():
		out = "res://".path_join(out)
	out = ProjectSettings.globalize_path(out).simplify_path()

	var vp := SubViewport.new()
	vp.size = Vector2i(1080, 1920)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED if check else SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	_light_stage(vp)
	var car := FilmMuscle.make(FilmMuscle.PAINT)
	vp.add_child(car)
	car.set_studio(0.94)
	car.set_brake(0.24)
	car.set_tint(0.64)
	car.pose_wheels(0.0, 0.0)
	var driver := FilmDriver.make()
	car.add_child(driver)
	driver.position = FilmDriver.STAND_AT
	driver.pose("stand", 0.74)
	var cam := Camera3D.new()
	cam.near = 0.08
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	vp.add_child(cam)
	cam.make_current()

	if not check:
		var err := DirAccess.make_dir_recursive_absolute(out)
		if err != OK:
			push_error("film_muscle_sheet: cannot create %s (%s)" % [out, error_string(err)])
			quit(1)
			return
	for n: String in VIEWS:
		var view: Array = VIEWS[n]
		cam.fov = view[2]
		cam.look_at_from_position(view[0], view[1])
		driver.visible = n.begins_with("driver_")
		if check:
			continue
		for frame in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := out.path_join(n + ".png")
		var err := vp.get_texture().get_image().save_png(path)
		if err != OK:
			push_error("film_muscle_sheet: cannot write %s (%s)" % [path, error_string(err)])
			quit(1)
			return
		print("film_muscle_sheet: ", path)
	if check:
		driver.pose("get_in", 0.44)
		var door := car.get_node("DriverDoor") as Node3D
		if door.rotation.y > -1.0:
			push_error("film_muscle_sheet: driver door did not open")
			quit(1)
			return
		driver.pose("get_in", 1.0)
		if not is_zero_approx(door.rotation.y):
			push_error("film_muscle_sheet: driver door did not close")
			quit(1)
			return
		driver.pose("stand", 0.74)
		print("film_muscle_sheet: OK (coupe, driver, both poses, seven views)")
	quit(0)


func _light_stage(vp: SubViewport) -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#10172b")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9bafd5")
	env.ambient_light_energy = 0.36
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#1c294e")
	sky_mat.sky_horizon_color = Color("#8596ba")
	sky_mat.ground_horizon_color = Color("#303441")
	sky_mat.ground_bottom_color = Color("#151927")
	sky.sky_material = sky_mat
	env.sky = sky
	world.environment = env
	vp.add_child(world)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(70.0, 70.0)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#32343e")
	mat.roughness = 0.34
	ground.material_override = mat
	vp.add_child(ground)
	_lamp(vp, Vector3(-3.6, 4.4, 2.15), Vector3(-0.5, 0.7, 0.15), Color("#ffd4a0"), 5.4, 49.0)
	_lamp(vp, Vector3(2.9, 3.7, -4.4), Vector3(0.0, 0.65, -0.9), Color("#c4d6ff"), 5.0, 48.0)
	_lamp(vp, Vector3(3.8, 3.3, 4.95), Vector3(0.0, 0.7, 1.2), Color("#9eb8ff"), 4.2, 43.0)


func _lamp(vp: SubViewport, at: Vector3, target: Vector3, color: Color, energy: float, spread: float) -> void:
	var lamp := SpotLight3D.new()
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.spot_range = 13.0
	lamp.spot_angle = spread
	lamp.spot_attenuation = 0.62
	lamp.shadow_enabled = true
	vp.add_child(lamp)
	lamp.look_at_from_position(at, target)
