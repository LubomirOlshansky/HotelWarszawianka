extends SceneTree

const Sleigh := preload("res://scripts/santa_sleigh.gd")
## Santa's sleigh and its boar team alone from five sides on a plain sky, one PNG each, for a model
## check (the Santa-hat boar reel, F 2026-12-12: "show the model on its own, close up"). Reel branch
## only. Needs a renderer (xvfb), not --headless:
##   godot --path game --resolution 900x700 --script res://tools/sleigh_sheet.gd -- --out=DIR [--pairs=1|2|3] [--hats] [--lead] [--style=jolly|grandpa] [--sleigh=royal|folk]

var out := "user://sleigh_sheet"
var pairs := 1
var hats := false
var lead := false
var costume := "classic"
var sizes: Array = []
var santa := false
var rig: Dictionary
var cam: Camera3D
var frame := 0
var look := Vector3.ZERO
var reach := 8.0
## Santa model (jolly|grandpa) and sleigh model (royal|folk), see santa_sleigh.gd build().
var style := "jolly"
var sleigh := "royal"
var views := [["front3q", 40.0, 16.0], ["side", 90.0, 5.0], ["back3q", 215.0, 22.0], ["front", 0.0, 8.0],
	["top", 120.0, 55.0]]


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--pairs="):
			pairs = int(a.trim_prefix("--pairs="))
		elif a == "--hats":
			hats = true
		elif a == "--lead":
			lead = true
		elif a == "--santa":
			santa = true
		elif a.begins_with("--style="):
			style = a.trim_prefix("--style=")
		elif a.begins_with("--sleigh="):
			sleigh = a.trim_prefix("--sleigh=")
		elif a.begins_with("--costume="):
			costume = a.trim_prefix("--costume=")
		elif a.begins_with("--sizes="):
			for v in a.trim_prefix("--sizes=").split(","):
				sizes.append(float(v))
	DirAccess.make_dir_recursive_absolute(out)
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#91b4d0")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#c4cfda")
	e.ambient_light_energy = 0.65
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 1.3
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.shadow_enabled = true
	world.add_child(sun)
	sun.look_at_from_position(Vector3(4, 6, 5), Vector3.ZERO, Vector3.UP)
	rig = Sleigh.build(pairs, hats, lead, costume, sizes, style, sleigh)
	world.add_child(rig["root"])
	Sleigh.pose(rig, 0.07)
	# The whole length: the sleigh's back (z -4.8) to the lead pair's snouts.
	var team := Sleigh.team_of(pairs)
	var front: float = team[team.size() - 1].z + (3.4 if lead else 1.2)
	look = Vector3(0, 1.1, (-4.8 + front) * 0.5)
	reach = (front + 4.8) * 1.15 + 3.0
	if santa:
		# close on Santa's head and shoulders (the poll's portrait insets)
		look = Vector3(0, 1.95, -2.85)
		reach = 3.0
	cam = Camera3D.new()
	cam.fov = 30.0
	world.add_child(cam)
	_place(0)


func _place(i: int) -> void:
	var v: Array = views[i]
	var yaw := deg_to_rad(float(v[1]))
	var pitch := deg_to_rad(float(v[2]))
	var eye := look + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * reach * 1.3
	cam.look_at_from_position(eye, look, Vector3.UP)


func _process(_dt: float) -> bool:
	frame += 1
	var i := frame / 4
	if frame % 4 == 3:
		var img := root.get_viewport().get_texture().get_image()
		img.save_png("%s/%02d_%s.png" % [out, i, views[i][0]])
		if i + 1 >= views.size():
			print("sleigh_sheet: OK")
			return true
		_place(i + 1)
	return false
