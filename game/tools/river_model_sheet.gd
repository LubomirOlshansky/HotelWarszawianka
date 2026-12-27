extends SceneTree
## Every model of Puchar Wisły on contact sheets, as the race sees them: from behind and a little above.
## With a display: godot --path game --quit-after 900 --script res://tools/river_model_sheet.gd -- --nosave --out=/tmp/river
## With --headless it only builds them and prints their triangles and sizes.

const Boats := preload("res://scripts/river/river_model_boats.gd")
const Toys := preload("res://scripts/river/river_model_toys.gd")
const Sets := preload("res://scripts/river/river_model_sets.gd")
const Fans := preload("res://scripts/river/river_model_fans.gd")
const Life := preload("res://scripts/river/river_life.gd")
const CELL := Vector2i(480, 330)
const ACROSS := 4


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	var sheets := {"boats": [], "lane": [], "afloat": [], "quay": [], "fans": []}
	for kind: String in ["player", "szymek", "kamil", "zdzisiek"]:
		sheets["boats"].append([kind, Boats.new().build(kind)])
	for row: Array in [["ramp", Toys.ramp(8.0, 12.0, 2.2)], ["sprat", Toys.sprat()], ["flamingo", Toys.flamingo()], ["duck", Toys.duck()],
			["sow", Toys.boar(false)], ["piglet", Toys.boar(true)], ["mouth", Toys.mouth()], ["gantry", Toys.gantry("START", 20.0)]]:
		sheets["lane"].append([row[0], _node(row[1])])
	for kind: String in Sets.AFLOAT:
		sheets["afloat"].append([kind, _node(Sets.afloat(kind))])
	for kind: String in Sets.QUAY:
		var play := Sets.new()
		play.quay(kind)
		sheets["quay"].append([kind, _node(play.finish())])
	for i in 7:
		sheets["fans"].append(["fans %d" % i, _node(Fans.craft(i))])
	var bad := 0
	for sheet: String in sheets:
		for row: Array in sheets[sheet]:
			var node: MeshInstance3D = row[1]
			var box := node.mesh.get_aabb()
			var triangles := node.mesh.get_faces().size() / 3
			print("%-8s %-10s %5d tris  %.1f x %.1f x %.1f m" % [sheet, row[0], triangles, box.size.x, box.size.y, box.size.z])
			bad += int(triangles == 0)
		if out != "" and DisplayServer.get_name() != "headless":
			await _picture(sheets[sheet], out.path_join("river-%s.png" % sheet))
		for row: Array in sheets[sheet]:
			(row[1] as Node).free()
	print("river_model_sheet: %s" % ("OK" if bad == 0 else "FAIL %d empty" % bad))
	quit(mini(bad, 1))


func _node(mesh: Mesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	return node


func _picture(rows: Array, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var down := ceili(rows.size() / float(ACROSS))
	var sheet := Image.create(CELL.x * ACROSS, CELL.y * down, false, Image.FORMAT_RGB8)
	var view := SubViewport.new()
	view.size = CELL
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color("#2a7f8c")
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color("#c8dcea")
	sky.environment.ambient_light_energy = 0.7
	view.add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 145, 0)
	view.add_child(sun)
	var camera := Camera3D.new()
	camera.fov = 34.0
	view.add_child(camera)
	Life.life().set_shader_parameter("heroes", Vector4(0, 0, 0, 0))
	for i in rows.size():
		var node: MeshInstance3D = rows[i][1]
		view.add_child(node)
		var box := node.mesh.get_aabb()
		var middle := box.get_center()
		var reach := box.size.length() * 1.55
		# Quay scenes look out over the river (+Z), everything else is met from behind (-Z).
		var side := 1.0 if path.contains("quay") else -1.0
		camera.position = middle + Vector3(0.45, 0.32, side).normalized() * reach
		camera.look_at(middle)
		Life.life().set_shader_parameter("clock", 0.35 + i * 0.21)
		for wait in 3:
			await process_frame
		var shot := view.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, CELL), Vector2i(i % ACROSS, i / ACROSS) * CELL)
		view.remove_child(node)
	sheet.save_png(path)
	view.queue_free()
