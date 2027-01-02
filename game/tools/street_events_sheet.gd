extends SceneTree
## Every street event as the camera behind the car meets it (F 2027-01-01): each scene of crash_scenes.gd (the
## roadside ones, the pavement stage and the skits) on a plain test street, by day and at night, before its
## turn and after it. The game's own scenes, meshes, clock and lens, no city, about a minute. Needs a renderer:
##
##   xvfb-run -a godot --path game --fixed-fps 30 --resolution 1600x736 --script res://tools/street_events_sheet.gd -- --out=DIR
##       [--only=melons,dig,...] [--near=9] [--close] [--day]
##
## Writes KIND.png and KIND_night.png (the player's view, --near m before the scene); with --close also
## KIND_close.png, the same from a lens that fills the picture with it.

const Skits := preload("res://scripts/street_skits.gd")
const Crashes := preload("res://scripts/crash_scenes.gd")
const Pavement := preload("res://scripts/pavement_scenes.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const Fakes := preload("res://tools/fakes.gd")
const Models := preload("res://scripts/models.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const EyeView := preload("res://scripts/eye_view.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Police := preload("res://scripts/police.gd")

## The kerb of the test street's right lane (m), the pavement's depth, and where the scenes stand.
const KERB := 4.875
const PAVEMENT := 5.0
const AT := 400.0
const KINDS := ["crash", "taxi", "tow", "delivery", "sober", "minor_crash"]
## Frames before the picture: the loop runs in, then the surprise has been played.
const SETTLE := 20
const PLAYED := 110


## The shared flat map, with a shore: every point is 10 m inland.
class InlandMap extends Fakes.FlatMap:
	func shore_distance(_x: float, _z: float) -> float:
		return -10.0


var out := "user://street_events"
var only := PackedStringArray()
var near := 9.0
var close := false
var day_only := false
var cam := Camera3D.new()
var env := Environment.new()
var sun := DirectionalLight3D.new()
var tod := TimeOfDay.new()
var map := InlandMap.new()
var traffic := Traffic.new()
var crashes := Crashes.new()
var walkers := Pedestrians.new()
var player := [Vector3.ZERO, 20.0, false]
var hour := 12.0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--out="):
			out = v
		elif a.begins_with("--only="):
			only = v.split(",")
		elif a.begins_with("--near="):
			near = float(v)
		elif a == "--close":
			close = true
		elif a == "--day":
			day_only = true
	DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()


func _run() -> void:
	await _street()
	var all: Array = KINDS + Pavement.KINDS + Skits.catalog()["kinds"].keys()
	for night: bool in [false] if day_only else [false, true]:
		hour = 22.5 if night else 12.5
		tod.set_mode(TimeOfDay.NIGHT if night else TimeOfDay.DAY, true)
		env.glow_enabled = night
		for kind: String in all:
			if only.is_empty() or kind in only:
				await _event(kind, "_night" if night else "")
	quit(0)


func _street() -> void:
	var we := WorldEnvironment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	root.add_child(we)
	root.msaa_3d = Viewport.MSAA_4X
	sun.shadow_enabled = true
	root.add_child(sun)
	sun.look_at_from_position(Vector3(-5, 8, -4), Vector3.ZERO, Vector3.UP)
	# Asphalt, both pavements at the road's level as the flat map says, and a wall of plain houses behind.
	_slab(Vector3(AT, -0.06, KERB - 7.0), Vector3(900, 0.1, 14.0), Color("#4b4d52"))
	for side: float in [-1.0, 1.0]:
		var edge := KERB if side > 0.0 else KERB - 14.0
		_slab(Vector3(AT, -0.05, edge + side * PAVEMENT * 0.5), Vector3(900, 0.1, PAVEMENT), Color("#a39d92"))
		_slab(Vector3(AT, 6.0, edge + side * (PAVEMENT + 4.0)), Vector3(900, 12, 8), Color("#c9b99c"))
	for i in 60:
		_slab(Vector3(AT - 180.0 + i * 6.0, 0.0, 1.625), Vector3(3.0, 0.01, 0.14), Color("#d8d8d2"))
	root.add_child(map)
	# Two lanes this way, two back: every kind has its room.
	var graph := LaneGraph.new({"nodes": [0.0, 0.0, 1200.0, 0.0], "scc": [1, 1], "ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 1200.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.25, "o": 0.0, "v": 13.9, "s0": 1.0, "s1": 1199.0, "name": "Testowa"}]}, map)
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(cam)
	cam.make_current()
	FleetLooks.dress_material(Models.material())
	tod.setup(env, sun, ShaderMaterial.new(), -52.0)
	root.add_child(tod)
	tod.set_process(false)
	root.add_child(traffic)
	traffic.setup(graph, map, cam, {})
	traffic.spawning = false
	traffic.player_on_road = false
	root.add_child(walkers)
	await walkers.setup(map, cam, traffic, {"paths": [{"k": "foot", "w": 0.5, "p": [0.0, 8.4, 1200.0, 8.4]}]})
	var soft := SoftThings.new()
	root.add_child(soft)
	soft.set_physics_process(false)
	crashes.traffic = traffic
	crashes.graph = graph
	crashes.map = map
	crashes.walkers = walkers
	crashes.vehicle = func() -> Array: return player
	crashes.hour = func() -> float: return hour
	crashes.pavement.graph = graph
	crashes.pavement.map = map
	crashes.pavement.join(walkers, soft, null, traffic, null, func(_at: Vector3, _from: Vector3) -> bool: return true)
	root.add_child(crashes)
	crashes.setup(2012)
	await physics_frame


func _slab(at: Vector3, size: Vector3, colour: Color) -> void:
	var box := BoxMesh.new()
	box.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	var mi := MeshInstance3D.new()
	mi.mesh = box
	mi.material_override = mat
	mi.position = at
	root.add_child(mi)


func _event(kind: String, tag: String) -> void:
	_behind(AT, 45.0)
	crashes._heading = Vector2.RIGHT
	crashes.place(Vector2(AT - 41.0, 0), Vector2.RIGHT, true, Vector2(AT, KERB), kind)
	if crashes.scene.is_empty():
		print("street_events_sheet: no room for ", kind)
		return
	var mid: Vector2 = crashes.scene["mid"]
	_behind(mid.x, 30.0)
	await _wait(SETTLE)
	_behind(mid.x, near)
	await _shoot(kind + "_before" + tag)
	await _wait(PLAYED)
	await _shoot(kind + tag)
	if close:
		var at := Vector3(mid.x, 1.0, mid.y)
		cam.fov = 34.0
		cam.look_at_from_position(at + Vector3(-9.0, 4.0, -4.5), at, Vector3.UP)
		await _shoot(kind + "_close" + tag)
	crashes.clear()
	await process_frame


## follow_camera.gd VIEW_HIGH, the view F calls "behind": the car in the kerb lane, `before` m short of the scene.
func _behind(x: float, before: float) -> void:
	var car := Vector3(x - before, 0.0, 3.25)
	player[0] = car
	cam.fov = EyeView.HIGH_FOV
	cam.position = car + Vector3(-EyeView.HIGH_BACK, EyeView.HIGH_UP, 0.0)
	cam.rotation = Vector3(deg_to_rad(-EyeView.HIGH_DOWN), -PI * 0.5, 0)


func _shoot(label: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, label])


## Game time without drawing it (needs --fixed-fps; nothing here is a GPU particle).
func _wait(frames: int) -> void:
	RenderingServer.render_loop_enabled = false
	for i in frames:
		await process_frame
	RenderingServer.render_loop_enabled = true
