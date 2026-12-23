extends SceneTree
## The reels' and the street's show cars (show_cars.gd) on one picture, first as small as a still reel shows
## them, then close up, with the game's own material and flat daylight:
##   godot --path game --resolution 320x180 --script res://tools/show_car_sheet.gd -- [--cars=rauta,maluch]
##       [--views=far,nose,tail,side,front,back,top] [--size=640x420] [--out=PATH]
## "far" is Karowa's camera and scale (1920 lines for 167.5 m), blown up four times without smoothing.
## Writes PATH.png, a row a car, and prints each car's triangles. "game:N" is a rival, to compare; "rauta:calm" is another paint.

const Models := preload("res://scripts/models.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const VIEWS := {"far": [150.0, 25.5], "nose": [35.0, 16.0], "tail": [215.0, 20.0], "side": [90.0, 5.0], "front": [0.0, 8.0], "back": [180.0, 10.0], "top": [180.0, 88.0], "wide": [325.0, 25.5]}
const LINES := 1920.0 / 167.5


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var cars := ShowCars.ids()
	var views := PackedStringArray(["far", "nose", "tail", "side"])
	var size := Vector2i(640, 420)
	var out := "res://../shots/show_cars"
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--cars="):
			cars = v.split(",")
		elif a.begins_with("--views="):
			views = v.split(",")
		elif a.begins_with("--size="):
			size = Vector2i(int(v.get_slice("x", 0)), int(v.get_slice("x", 1)))
		elif a.begins_with("--out="):
			out = v
	var vp := SubViewport.new()
	vp.size = size
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	root.add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#a9c3dc")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#b9c8e0")
	env.environment.ambient_light_energy = 0.55
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 150.0, 0.0)
	sun.light_color = Color("#fff0d8")
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	vp.add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	ground.mesh = plane
	var tar := StandardMaterial3D.new()
	tar.albedo_color = Color("#5b5c62")
	tar.roughness = 1.0
	ground.material_override = tar
	vp.add_child(ground)
	var cam := Camera3D.new()
	vp.add_child(cam)
	cam.far = 200.0
	var sheet := Image.create(size.x * views.size(), size.y * cars.size(), false, Image.FORMAT_RGBA8)
	for row in cars.size():
		var car := MeshInstance3D.new()
		car.mesh = Models.rival_mesh(int(cars[row].get_slice(":", 1)), true) if cars[row].begins_with("game:") else ShowCars.mesh(cars[row])
		if car.mesh == null:
			quit(1)
			return
		car.material_override = Models.material()
		vp.add_child(car)
		print("%s: %d triangles" % [cars[row], Models.arrays_triangles(car.mesh.surface_get_arrays(0))])
		var tall := car.get_aabb().end.y
		for col in views.size():
			var v: Array = VIEWS[views[col]]
			var far := views[col] in ["far", "wide"]
			vp.size = size / 4 if far else size
			vp.msaa_3d = Viewport.MSAA_4X
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL if far else Camera3D.PROJECTION_PERSPECTIVE
			cam.size = size.y / 4.0 / LINES
			cam.fov = 30.0
			var yaw := deg_to_rad(float(v[0]))
			var pitch := deg_to_rad(float(v[1]))
			var look := Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
			cam.look_at_from_position(Vector3(0, tall * 0.42, 0) + look * (60.0 if far else 9.0), Vector3(0, tall * 0.42, 0), Vector3(0, 0, -1) if float(v[1]) > 80.0 else Vector3.UP)
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			var img := vp.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			if far:
				img.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
			sheet.blit_rect(img, Rect2i(Vector2i.ZERO, size), Vector2i(col * size.x, row * size.y))
		car.queue_free()
	var path := ProjectSettings.globalize_path(out) if out.begins_with("res://") else out
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	sheet.save_png(path + ".png")
	print("show_car_sheet: ", path, ".png")
	quit(0)
