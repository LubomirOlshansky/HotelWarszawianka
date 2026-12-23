extends SceneTree

## The runners' and cyclists' sheet: the box figures the game keeps (left, "before") beside
## rider_models.gd's (right, "after"), so their shapes can be judged without the city. Needs a renderer
## (xvfb), not --headless:
##   godot --path game --resolution 2400x1200 --script res://tools/film_riders_sheet.gd -- --out=DIR
## Writes NAME_before.png and NAME_after.png for each figure close up (three views in one row), the
## game's driving view of all of them (drive_before.png, drive_after.png) and the strides (gait.png).

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const MotoModels := preload("res://scripts/moto_models.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const Props := preload("res://scripts/props.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")
const Packs := preload("res://scripts/packs.gd")
const CityLife := preload("res://scripts/city_life.gd")

const BIB := 1 << RiderModels.Run.BIB
const CORAL := Color("#ff6b4a")
const GOLD := Color("#e0b23a")
const FIGURES := ["runner", "roadie", "city", "roller", "moto", "thrown", "walker", "poses", "courier", "corn"]
const BLUE := Color("#3d6fa8")

var out := "user://film_riders_sheet"
var cam: Camera3D
var holder: Node3D
var walk_mat: ShaderMaterial
var shots: Array = []
## --only=NAME takes one figure's pictures.
var only := ""
var at := -1
var wait := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	DirAccess.make_dir_recursive_absolute(out)
	var world := Node3D.new()
	root.add_child(world)
	root.msaa_3d = Viewport.MSAA_4X
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#a9b8c4")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b8c4d0")
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.light_energy = 1.3
	sun.light_color = Color(1.0, 0.94, 0.84)
	world.add_child(sun)
	sun.look_at_from_position(Vector3(5, 8, 4), Vector3.ZERO, Vector3.UP)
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
	world.add_child(cam)
	walk_mat = Models.material().duplicate() as ShaderMaterial
	walk_mat.set_shader_parameter("walk", Packs.RUN_STRIDE)
	for name: String in FIGURES:
		shots.append([name, false])
		shots.append([name, true])
	shots.append_array([["drive", false], ["drive", true], ["gait", true]])


static func _mesh(name: String) -> ArrayMesh:
	match name:
		"runner": return RiderModels.runner_mesh()
		"roadie": return RiderModels.roadie_mesh()
		"city": return RiderModels.city_mesh()
		"walker": return PeopleModels.walker_mesh()
		"poses": return PeopleModels.poses_mesh()
		"courier": return PeopleModels.courier_poses_mesh()
		"corn": return PeopleModels.corn_scooter_mesh()
		"moto": return MotoModels.bike_mesh()
		"thrown": return MotoModels.rider_mesh()
	return RiderModels.roller_mesh()


## One figure: its mesh, material, place, heading (degrees), paint and alpha.
func _add(mesh: ArrayMesh, mat: Material, p: Vector3, yaw: float, paint: Color, a: float, row := 1, step := Vector3.ZERO) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = row
	for i in row:
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), p + step * i))
		mm.set_instance_custom_data(i, Color(paint.r, paint.g, paint.b, a))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	holder.add_child(mmi)


func _figure(name: String, after: bool, p: Vector3, yaw: float, k := 0) -> void:
	if name in ["walker", "poses", "courier", "corn"]:
		var colour: Color = [CORAL, BLUE, GOLD, Color("#6f7f5a")][k]
		var a := float(k)
		if name == "walker":
			a = [0.1, 1.0, 0.6, 0.3][k] + 16.0 * ([8 | 512, 1 | 64, 2 | 4 | 256, 16 | 32][k] as int) + (RiderModels.STILL if after else 0.0)
		var box: ArrayMesh = Models.walker_family() if name in ["walker", "poses"] else Props.pedzik_rider() if name == "courier" else CityLife.kukuryznik_mesh()
		_add(_mesh(name) if after else box, RiderModels.material() if after and name == "walker" else Models.material(), p, yaw, Color.WHITE if name == "courier" else colour, a)
		return
	if name == "moto" or name == "thrown":
		var lean: ArrayMesh = BikeRiders.bike_mesh() if name == "moto" else BikeRiders.rider_mesh()
		var paints: Array = [Color("#a8d8c8"), Color("#f2f2ee"), Color("#a6e22e"), Color("#5b2f33")]
		if name == "thrown":
			p.y += 0.95
			paints = BikeRiders.SUIT
		_add(_mesh(name) if after else lean, Models.material(), p, yaw, paints[k], float(k | [0, 16 << 6, 16 << 7, MotoModels.COAT_BIT | 16 << 6][k] if after else k))
		return
	var paint: Color = {"runner": CORAL, "roadie": GOLD, "city": BLUE, "roller": BLUE}[name]
	if after:
		var looks: Array = {"runner": [BIB, RiderModels.runner_look(3), RiderModels.runner_look(8), 6], "roadie": [2, 1, 6, 0],
				"city": [2 | 16 | 64, 4 | 32, 512 | 256 | 128, 2 | 8], "roller": [1 | 16 | 32, 2 | 64 | 128, 4, 8 | 256]}[name]
		var mesh: ArrayMesh = _mesh(name)
		_add(mesh, RiderModels.material(), p, yaw, paint, RiderModels.alpha(looks[k % 4], true))
	else:
		var mesh: ArrayMesh = Models.person_mesh() if name == "runner" else Packs.roadie_mesh() if name == "roadie" else CityLife.bike_mesh() if name == "city" else CityLife.scooter_mesh()
		var a: float = 0.1 if name == "runner" else float(k % 2) if name == "roadie" else [1.0, 2.0, 3.0, 1.0][k % 4] if name == "city" else float(k)
		_add(mesh, walk_mat if name == "runner" else Models.material(), p, yaw, paint, a)


func _process(_dt: float) -> bool:
	if wait > 0:
		wait -= 1
		if wait == 0:
			var s: Array = shots[at]
			var file := "%s_%s.png" % [s[0], "after" if s[1] else "before"]
			root.get_texture().get_image().save_png(out.path_join(file))
			print("film_riders_sheet: ", file)
		return false
	at += 1
	while at < shots.size() and only != "" and only != shots[at][0]:
		at += 1
	if at >= shots.size():
		for name: String in FIGURES:
			var m: ArrayMesh = _mesh(name)
			print("film_riders_sheet: %s %d triangles" % [name, m.surface_get_array_index_len(0) / 3])
		return true
	for c in holder.get_children():
		c.free()
	var name: String = shots[at][0]
	var after: bool = shots[at][1]
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 22.0
	if name == "drive":
		# The game's camera: orthographic, 40 m across, from the south-east at 35 degrees.
		for n in 3:
			for k in 8:
				_figure(["runner", "roadie", "city"][n], after, Vector3((k % 4) * 1.9 - 2.8, 0, n * 4.2 + (k / 4) * 2.0 - 5.0), -90.0 + 0.0, k)
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 11.0
		cam.look_at_from_position(Vector3(20, 22, 20), Vector3(0, 0.8, 0), Vector3.UP)
	elif name == "gait":
		# In one MultiMesh each instance is at its own moment (INSTANCE_ID turns the phase).
		_add(_mesh("runner"), RiderModels.material(), Vector3(-4.4, 0, 0), 90.0, CORAL, RiderModels.alpha(BIB, true), 7, Vector3(1.5, 0, 0))
		_add(_mesh("roadie"), RiderModels.material(), Vector3(-5.0, 0, 3.4), 90.0, GOLD, RiderModels.alpha(2, true), 6, Vector3(2.0, 0, 0))
		_add(_mesh("walker"), RiderModels.material(), Vector3(-4.4, 0, -2.6), 90.0, BLUE, 0.1 + RiderModels.STILL, 8, Vector3(1.25, 0, 0))
		cam.fov = 30.0
		cam.look_at_from_position(Vector3(0, 7.0, 14), Vector3(0, 0.6, 1.5), Vector3.UP)
	else:
		var gap := 1.35 if name == "runner" else 1.6 if name in ["thrown", "walker", "poses"] else 2.1
		for k in 4:
			_figure(name, after, Vector3((k - 1.5) * gap, 0, 0), ([90.0, 150.0, 35.0, -60.0] if name != "roller" else [120.0, 140.0, 110.0, 60.0])[k], k)
		cam.look_at_from_position(Vector3(0, 2.0, 7.5 if name == "runner" else 11.0), Vector3(0, 0.85, 0), Vector3.UP)
	wait = 4
	return false
