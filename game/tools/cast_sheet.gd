extends SceneTree
## The filmed cast's sheet (cast_models.gd): the police, the taxi driver and the night crowd, by day and
## from the front, the side and behind. Needs a renderer (xvfb), not --headless:
##   godot --path game --resolution 2400x1000 --script res://tools/cast_sheet.gd -- --out=DIR
## Writes police.png, crowd_1.png and crowd_2.png.

const CastModels := preload("res://scripts/cast_models.gd")

const PAGES := {
	"police": ["officer_scold", "taxi_driver", "officer_notes", "officer_guard", "passenger"],
	"crowd_1": ["umbrella_man", "umbrella_woman", "beer_teller", "beer_laugher", "beer_skirt", "dancer"],
	"crowd_2": ["smoker", "texter", "filmer", "hailer", "waiter"],
}

var out := "user://cast_sheet"
var holder: Node3D
var cam: Camera3D
var at := -1
var wait := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	root.msaa_3d = Viewport.MSAA_4X
	var world := Node3D.new()
	root.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#a9b8c4")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b8c4d0")
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.light_energy = 1.3
	sun.light_color = Color(1.0, 0.94, 0.84)
	world.add_child(sun)
	sun.look_at_from_position(Vector3(5, 8, 7), Vector3.ZERO, Vector3.UP)
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120, 120)
	floor.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color("#8b8780")
	floor.material_override = fm
	world.add_child(floor)
	holder = Node3D.new()
	world.add_child(holder)
	cam = Camera3D.new()
	cam.fov = 16.0
	world.add_child(cam)
	cam.look_at_from_position(Vector3(0.05, 2.6, 19.0), Vector3(0.05, 1.3, 0), Vector3.UP)


func _process(_dt: float) -> bool:
	var names: Array = PAGES.keys()
	if wait > 0:
		wait -= 1
		if wait == 0:
			root.get_texture().get_image().save_png(out.path_join("%s.png" % names[at]))
		return false
	at += 1
	if at >= names.size():
		for who: String in CastModels.CAST:
			print("cast_sheet: %s %d triangles" % [who, CastModels.mesh(who).surface_get_array_index_len(0) / 3])
		return true
	for c in holder.get_children():
		c.free()
	var row: Array = PAGES[names[at]]
	for i in row.size():
		# From the front three-quarter in the front row; from behind in the second.
		for back in 2:
			var mi := MeshInstance3D.new()
			mi.mesh = CastModels.mesh(row[i])
			mi.material_override = CastModels.material(CastModels.beat_of(row[i]))
			mi.position = Vector3((i - (row.size() - 1) * 0.5) * 2.0 + back * 0.85, 0, -back * 1.2)
			mi.rotation_degrees.y = 150.0 if back == 0 else -30.0
			holder.add_child(mi)
	wait = 4
	return false
