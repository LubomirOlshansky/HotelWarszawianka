extends SceneTree
## Isolated Mobile-renderer checks for Santa's rig, including the 40 m gameplay framing.
## From game/: DISPLAY=:77 godot --path . --resolution 640x640 --script res://tools/sleigh_sheet.gd -- --out=DIR

const SLEIGH := preload("res://scripts/santa_sleigh.gd")
const FILES: Array[String] = ["front3q", "side", "back3q", "top", "game_iso", "dusk"]
# Yaw and pitch in degrees, followed by the orthographic frame height in metres.
const VIEWS: Array[Vector3] = [
	Vector3(51, 21, 10.7), Vector3(90, 5, 10.8), Vector3(135, 24, 10.2),
	Vector3(14, 90, 11.0), Vector3(53, 40, 40.0), Vector3(65, 24, 10.8),
]

var _out := "user://sleigh_sheet"
var _cam: Camera3D
var _env: Environment
var _sun: DirectionalLight3D


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	_capture.call_deferred()


## Wait for the actual render rather than capturing the previous camera from the viewport.
func _capture() -> void:
	var err := DirAccess.make_dir_recursive_absolute(_out)
	if err != OK:
		push_error("sleigh_sheet: cannot create %s (%s)" % [_out, error_string(err)])
		quit(1)
		return

	var world := Node3D.new()
	root.add_child(world)
	root.msaa_3d = Viewport.MSAA_4X
	var backdrop := WorldEnvironment.new()
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	backdrop.environment = _env
	world.add_child(backdrop)
	_sun = DirectionalLight3D.new()
	world.add_child(_sun)
	_sun.look_at_from_position(Vector3(3.5, 7, 5), Vector3.ZERO, Vector3.UP)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.near = 0.5
	_cam.far = 100.0
	world.add_child(_cam)
	_cam.current = true
	var rig := SLEIGH.build()
	var sleigh: Node3D = rig["root"]
	world.add_child(sleigh)
	SLEIGH.pose(rig, 0.018)

	var budget := _count(sleigh)
	print("sleigh_sheet: %d draw calls (surfaces), %d triangles" % [budget.x, budget.y])
	if budget.x > 4 or budget.y >= 6000:
		push_error("sleigh_sheet: render budget exceeded")
		quit(1)
		return

	for i in FILES.size():
		_place(i)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := _out.path_join("%02d_%s.png" % [i, FILES[i]])
		err = image.save_png(path)
		if err != OK:
			push_error("sleigh_sheet: cannot save %s (%s)" % [path, error_string(err)])
			quit(1)
			return
	print("sleigh_sheet: wrote %d PNGs to %s" % [FILES.size(), _out])
	quit()


func _place(i: int) -> void:
	var view := VIEWS[i]
	var yaw := deg_to_rad(view.x)
	var pitch := deg_to_rad(view.y)
	var heading := Vector3(sin(yaw), 0, cos(yaw))
	var eye := heading * cos(pitch) + Vector3.UP * sin(pitch)
	var focus := Vector3(0, 1.08, -0.05)
	var up := -heading if view.y == 90.0 else Vector3.UP
	_cam.size = view.z
	_cam.look_at_from_position(focus + eye * 60.0, focus, up)

	var dusk := i == FILES.size() - 1
	_env.background_color = Color("#283450") if dusk else Color("#8fa7bb")
	_env.ambient_light_color = Color("#91a4df") if dusk else Color("#dce7f5")
	_env.ambient_light_energy = 0.29 if dusk else 0.68
	_sun.light_energy = 0.17 if dusk else 1.10
	_sun.light_color = Color("#bbceff") if dusk else Color("#fff0dd")
	_env.glow_enabled = dusk
	_env.glow_intensity = 1.15
	_env.glow_hdr_threshold = 0.76


## Count each instanced surface once for draw calls, and every visible copy for triangle work.
func _count(node: Node) -> Vector2i:
	var mesh: Mesh
	var copies := 1
	if node is MeshInstance3D:
		mesh = (node as MeshInstance3D).mesh
	elif node is MultiMeshInstance3D:
		var instances := (node as MultiMeshInstance3D).multimesh
		mesh = instances.mesh
		copies = instances.visible_instance_count
		if copies < 0:
			copies = instances.instance_count
	var count := Vector2i.ZERO
	if mesh != null and copies > 0:
		for i in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(i)
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var corners := vertices.size() if indices.is_empty() else indices.size()
			count += Vector2i(1, floori(float(corners) / 3.0) * copies)
	for child in node.get_children():
		count += _count(child)
	return count
