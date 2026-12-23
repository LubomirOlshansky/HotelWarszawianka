extends SceneTree
## The filmed cars (film_fleet.gd) in a turntable, close up, by day or by night, without a city run.
##
##   xvfb-run -a godot --path game --resolution 320x180 --script res://tools/film_fleet_sheet.gd --
##       --cars=rauta:roz,maluch [--views=nose,tail,...] [--night] [--wet] [--size=1000x640] [--out=PATH] [--blur=0.6] [--row]
##
## One PNG per car and view (PATH_<car>_<paint>_<view>.png); --row puts them all side by side in one picture.
## "outline" views are flat side, front and top, for laying over a drawing. Needs a renderer, never --headless.

const Fleet := preload("res://scripts/film_fleet.gd")

## name: [camera (x, y, z), looks at (x, y, z), vertical field of view; an orthographic height if negative].
const VIEWS := {
	"nose": [Vector3(3.1, 1.35, -5.2), Vector3(0.0, 0.55, -0.35), 32.0],
	"tail": [Vector3(-3.1, 1.45, 5.2), Vector3(0.0, 0.58, 0.35), 32.0],
	"side": [Vector3(-9.0, 0.7, 0.0), Vector3(0.0, 0.62, 0.0), -2.9],
	"right": [Vector3(9.0, 0.7, 0.0), Vector3(0.0, 0.62, 0.0), -2.9],
	"front": [Vector3(0.0, 0.8, -8.0), Vector3(0.0, 0.66, 0.0), 17.0],
	"back": [Vector3(0.0, 0.9, 8.0), Vector3(0.0, 0.66, 0.0), 17.0],
	"high": [Vector3(4.2, 5.0, -5.2), Vector3(0.0, 0.4, 0.0), 32.0],
	"lamp": [Vector3(1.5, 0.95, -3.7), Vector3(0.45, 0.55, -1.8), 26.0],
	"wheel": [Vector3(-2.6, 0.6, 2.2), Vector3(-0.8, 0.45, 1.1), 32.0],
	"far": [Vector3(18.0, 26.0, 18.0), Vector3(0.0, 0.0, 0.0), 12.0],
}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var opt := {"out": "res://../shots/film_fleet", "cars": "", "views": "nose,tail", "size": "1000x640", "blur": "0"}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		opt[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var xy := str(opt["size"]).split("x")
	var night := opt.has("night")
	var vp := SubViewport.new()
	vp.size = Vector2i(int(xy[0]), int(xy[1]))
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#0b0c1c") if night else Color("#a9c3dc")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#33378a") if night else Color("#b9c8e0")
	e.ambient_light_energy = 0.44 if night else 0.55
	we.environment = e
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, 145.0, 0.0)
	sun.light_energy = 0.12 if night else 1.05
	sun.light_color = Color("#fff1d8")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	vp.add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(90, 90)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color("#25272d") if night else Color("#5c5e63")
	gm.roughness = 0.9
	ground.material_override = gm
	vp.add_child(ground)
	var cam := Camera3D.new()
	cam.near = 0.05
	vp.add_child(cam)
	var names := str(opt["cars"]).split(",") if opt["cars"] != "" else Fleet.ids()
	var cars: Array[Node3D] = []
	for n in names:
		var part := n.split(":")
		var began := Time.get_ticks_msec()
		var car := Fleet.create(part[0], part[1] if part.size() > 1 else "")
		if car == null:
			quit(1)
			return
		vp.add_child(car)
		car.set_studio_light(1.0 if night else 0.0, 1.0 if opt.has("wet") else 0.0)
		car.pose_wheels(float(opt["blur"]), float(opt.get("steer", "0")))
		cars.append(car)
		print("film_fleet_sheet: %s in %d ms" % [car.name, Time.get_ticks_msec() - began])
	var row := opt.has("row")
	for i in cars.size():
		cars[i].position.x = (i - (cars.size() - 1) * 0.5) * 2.9 if row else 0.0
		cars[i].visible = row
	for i in (1 if row else cars.size()):
		if not row:
			cars[i].visible = true
		for view in str(opt["views"]).split(","):
			var v: Array = VIEWS[view]
			var far := 1.0 + 0.42 * (cars.size() - 1) if row else 1.0
			if float(v[2]) < 0.0:
				cam.set_orthogonal(-float(v[2]), 0.05, 100.0)
			else:
				cam.set_perspective(float(v[2]), 0.05, 200.0)
			cam.look_at_from_position((v[1] as Vector3) + ((v[0] as Vector3) - (v[1] as Vector3)) * far, v[1])
			for k in 2:
				await process_frame
			await RenderingServer.frame_post_draw
			var path := "%s_%s_%s.png" % [ProjectSettings.globalize_path(str(opt["out"])), "row" if row else str(cars[i].name).trim_prefix("Film_"), view]
			DirAccess.make_dir_recursive_absolute(path.get_base_dir())
			vp.get_texture().get_image().save_png(path)
			print("film_fleet_sheet: ", path)
		if not row:
			cars[i].visible = false
	quit(0)
