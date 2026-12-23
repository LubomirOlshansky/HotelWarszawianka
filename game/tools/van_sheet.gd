extends SceneTree

## The courier vans' sheet (F 2026-12-23): every livery on the panel and box van through the game's
## own mesh and shader, near and at driving zoom. Needs a renderer (xvfb), not --headless:
##   godot --path game --resolution 2532x1170 --script res://tools/van_sheet.gd -- --out=DIR
## Writes near.png and drive.png. `--plain` paints them as ordinary vans.

const Models := preload("res://scripts/models.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")

const NAMES := ["zwykły / plain", "SKRYTKOMAT", "DEPESZA", "ŻÓŁTY BOX", "ADAGIO BOX", "GOŁĄB"]
const PITCH := 40.0

var out := "user://van_sheet"
var cam: Camera3D
var shots := [["near", 26.0], ["drive", 55.0]]
var frame := 0


func _initialize() -> void:
	var plain := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		plain = plain or a == "--plain"
	DirAccess.make_dir_recursive_absolute(out)
	var world := Node3D.new()
	root.add_child(world)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#8a857c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#c8d0e0")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	world.add_child(sun)
	sun.look_at_from_position(Vector3(-3, 8, 5), Vector3.ZERO, Vector3.UP)
	var floor_mesh := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120, 80)
	floor_mesh.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color("#6d6a66")
	floor_mesh.material_override = fm
	world.add_child(floor_mesh)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = Models.traffic_mesh(2, true)
	Models.InstanceBuffers.prepare(mm)
	mm.instance_count = NAMES.size() * 2
	var buf := PackedFloat32Array()
	for row in 2:
		for i in NAMES.size():
			var at := Vector3((i - (NAMES.size() - 1) * 0.5) * 6.4, 0, row * 8.0 - 4.0)
			var b := Basis(Vector3.UP, deg_to_rad(68.0))
			var look: Dictionary = Models.TRAFFIC[2][row]
			var paint := Color(look["paint"][0])
			if not plain and i > 0:
				paint = FleetLooks.pack_livery(i)
			buf.append_array([b.x.x, b.y.x, b.z.x, at.x, b.x.y, b.y.y, b.z.y, at.y, b.x.z, b.y.z, b.z.z, at.z,
					paint.r, paint.g, paint.b, float(row)])
			var label := Label3D.new()
			label.text = NAMES[0] if plain else NAMES[i]
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.pixel_size = 0.012
			label.font_size = 56
			label.outline_size = 14
			world.add_child(label)
			label.position = at + Vector3(0, 0.3, 3.4)
	Models.InstanceBuffers.send(mm.get_rid(), buf)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Models.material()
	mi.custom_aabb = AABB(Vector3(-40, -1, -20), Vector3(80, 8, 40))
	world.add_child(mi)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	world.add_child(cam)
	_aim(0)


func _aim(i: int) -> void:
	cam.size = shots[i][1] * 0.72 if i == 0 else shots[i][1]
	var dir := Vector3(0, sin(deg_to_rad(PITCH)), cos(deg_to_rad(PITCH)))
	cam.look_at_from_position(dir * 60.0 + Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3.UP)


func _process(_dt: float) -> bool:
	frame += 1
	var i := (frame - 1) / 8
	if frame % 8 == 0:
		root.get_texture().get_image().save_png("%s/%s.png" % [out, shots[i][0]])
		if i + 1 >= shots.size():
			return true
		_aim(i + 1)
	return false
