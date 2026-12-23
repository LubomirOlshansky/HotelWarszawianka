extends SceneTree

## The long-haul lorries' sheet (F 2026-12-23): every haulier through the game's own mesh and shader,
## straight and folded in a bend, near and at driving zoom. Needs a renderer (xvfb), not --headless:
##   godot --path game --resolution 2532x1170 --script res://tools/lorry_sheet.gd -- --out=DIR [--lean]
## Writes near.png, back.png and drive.png.

const Models := preload("res://scripts/models.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const Lorries := preload("res://scripts/lorries.gd")
const Traffic := preload("res://scripts/traffic.gd")

const SHOTS := [["near", 30.0, 25.0], ["back", 30.0, 205.0], ["drive", 60.0, 25.0]]
const PITCH := 38.0

var out := "user://lorry_sheet"
var cam: Camera3D
var frame := 0
var sun := DirectionalLight3D.new()
var env := Environment.new()


func _initialize() -> void:
	var rich := true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		rich = rich and a != "--lean"
	DirAccess.make_dir_recursive_absolute(out)
	var world := Node3D.new()
	root.add_child(world)
	var we := WorldEnvironment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#8a857c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#c8d0e0")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	world.add_child(we)
	sun.shadow_enabled = true
	world.add_child(sun)
	sun.look_at_from_position(Vector3(-3, 8, 5), Vector3.ZERO, Vector3.UP)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	ground.mesh = plane
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color("#6d6a66")
	ground.material_override = asphalt
	world.add_child(ground)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = Models.bus_mesh(rich)
	Models.InstanceBuffers.prepare(mm)
	var n := FleetLooks.LORRY_LIVERIES.size()
	mm.instance_count = n + 1
	var buf := PackedFloat32Array()
	buf.resize((n + 1) * 16)
	for i in n + 1:
		var d := Traffic.Driver.new()
		d.lorry = true
		d.shape = Models.BUS_LORRY
		Lorries.paint(d, i % n, i * 38)
		d.cab_yaw = 0.0 if i % 2 == 0 else -0.35
		d.trail_yaw = d.cab_yaw + (0.0 if i % 2 == 0 else 0.6)
		d.hitch = Vector2((i % 4) * 9.0 - 13.5, (i / 4) * 21.0 - 14.0)
		var b := i * 16
		buf[b + 5] = 1.0
		Lorries.write(d, buf, b)
		buf[b + 13] = d.upload_paint.g
		buf[b + 14] = d.upload_paint.b
		buf[b + 15] = float(d.shape)
	Models.InstanceBuffers.send(mm.get_rid(), buf)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Models.material()
	mi.custom_aabb = AABB(Vector3(-60, -1, -60), Vector3(120, 8, 120))
	world.add_child(mi)
	print("lorry_sheet: %d triangles in the bus family's mesh" % (Models.arrays_triangles(mm.mesh.surface_get_arrays(0))))
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	world.add_child(cam)
	_aim(0)


func _aim(i: int) -> void:
	cam.size = SHOTS[i][1]
	var turn := deg_to_rad(SHOTS[i][2])
	var dir := Vector3(sin(turn) * cos(deg_to_rad(PITCH)), sin(deg_to_rad(PITCH)), -cos(turn) * cos(deg_to_rad(PITCH)))
	cam.look_at_from_position(dir * 90.0, Vector3(0, 1, 0), Vector3.UP)


func _process(_dt: float) -> bool:
	frame += 1
	var i := (frame - 1) / 8
	if frame % 8 == 0:
		root.get_texture().get_image().save_png("%s/%s.png" % [out, SHOTS[i][0]])
		if i + 1 >= SHOTS.size():
			return true
		_aim(i + 1)
	return false
