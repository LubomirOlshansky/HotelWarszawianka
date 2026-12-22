extends SceneTree
## The filmed Bolonez (film_car.gd) close up, alone at night under a row of street lamps: what a
## reel's camera sees, without a city run.
##
##   xvfb-run -a godot --path game --resolution 320x180 --script res://tools/film_car_sheet.gd --
##       [--out=PATH] [--views=tail,nose,...] [--size=1000x700] [--dry] [--blur=0.6] [--wipe=0.4]
##
## Writes one PNG per view (PATH_<view>.png). Needs a renderer, never --headless.

const FilmCar := preload("res://scripts/film_car.gd")

## name: [camera (x, y, z), looks at (x, y, z), vertical field of view].
const VIEWS := {
	"tail": [Vector3(-2.7, 1.25, 4.3), Vector3(-0.25, 0.66, 1.3), 36.0],
	"nose": [Vector3(2.6, 1.2, -5.4), Vector3(0.0, 0.62, -0.9), 34.0],
	"side": [Vector3(-7.5, 1.1, 0.0), Vector3(0.0, 0.68, 0.0), 30.0],
	"back": [Vector3(0.0, 1.5, 7.0), Vector3(0.0, 0.72, 0.0), 26.0],
	"front": [Vector3(0.0, 1.0, -7.0), Vector3(0.0, 0.72, 0.0), 26.0],
	"high": [Vector3(3.6, 5.2, 5.6), Vector3(0.0, 0.6, 0.1), 34.0],
	"wheel": [Vector3(-2.3, 0.55, 1.9), Vector3(-0.8, 0.45, 1.2), 34.0],
	"lamp": [Vector3(1.3, 0.95, -3.6), Vector3(0.5, 0.62, -2.0), 30.0],
	"cabin": [Vector3(-2.2, 1.35, -2.3), Vector3(-0.3, 1.05, -0.2), 30.0],
}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := "res://../shots/film_car"
	var names: PackedStringArray = PackedStringArray(VIEWS.keys())
	var size := Vector2i(1000, 700)
	var water := 1.0
	var blur := 0.0
	var wipe := 0.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--views="):
			names = a.trim_prefix("--views=").split(",")
		elif a.begins_with("--size="):
			var p := a.trim_prefix("--size=").split("x")
			size = Vector2i(int(p[0]), int(p[1]))
		elif a == "--dry":
			water = 0.0
		elif a.begins_with("--blur="):
			blur = float(a.trim_prefix("--blur="))
		elif a.begins_with("--wipe="):
			wipe = float(a.trim_prefix("--wipe="))
	var vp := SubViewport.new()
	vp.size = size
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#0b0c1c")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#33378a")
	e.ambient_light_energy = 0.44
	we.environment = e
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	sun.light_energy = 0.12
	sun.shadow_enabled = true
	vp.add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color("#25272d")
	gm.roughness = 0.9
	ground.material_override = gm
	vp.add_child(ground)
	var paint := Color("#b0201c")
	var car := FilmCar.make(paint)
	vp.add_child(car)
	car.set_studio(water)
	car.pose_wheels(blur, 0.0)
	if wipe > 0.0:
		car.show_wiping(wipe)
	var cam := Camera3D.new()
	cam.near = 0.05
	vp.add_child(cam)
	for n in names:
		var v: Array = VIEWS[n]
		cam.fov = float(v[2])
		cam.look_at_from_position(v[0], v[1])
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := ProjectSettings.globalize_path(out) + "_" + n + ".png"
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		vp.get_texture().get_image().save_png(path)
		print("film_car_sheet: ", path)
	quit(0)
