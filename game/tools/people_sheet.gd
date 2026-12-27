extends SceneTree

## The people pilot's sheet (livelier-places A1): today's figure (Models.person_mesh) beside the
## pilot's simple and rich figures (Models.person_v2) in six poses, on paving beside a bench and a
## car-sized block, so F can judge the proportions before any walker changes. Needs a renderer
## (xvfb), not --headless:
##   godot --path game --resolution 2532x1170 --script res://tools/people_sheet.gd -- --out=DIR
## Writes close_day.png and close_back.png (near views from the front and behind), drive_day.png and drive_night.png (the
## game's orthographic camera at its pitch, sizes 40 and 80: what a player sees).

const Models := preload("res://scripts/models.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")

const POSES := ["walk", "wait", "phone", "shopper", "backpack", "sit"]
## Shirt colours per column (muted Warsaw evening clothes) and trousers 0..3.
const SHIRTS := [Color("#3d5a80"), Color("#8c2f39"), Color("#4f6d3a"), Color("#c9a227"), Color("#5c4b6b"), Color("#2f2f33")]
const ROW_Z := [-3.0, 0.0, 3.0, 6.0]
## Row 3: the game's own path, person_mesh with each look picked by the shader from the alpha.
const SHADER_LOOKS := [1, 2, 16, 4 | 8, 0, 1 | 4 | 8 | 16]
## The rich row also shows the looks only it has (a coat, long hair).
const RICH_LOOKS := [{"coat": true}, {"long_hair": true}, {}, {"long_hair": true}, {}, {"coat": true}]
const COL_X := 1.6

var out := "user://people_sheet"
var world: Node3D
var cam: Camera3D
var env: Environment
var sun: DirectionalLight3D
var shots := []
var frame := 0
var _old: ArrayMesh


## Today's figure before A2 (the old person_mesh's seven boxes), for the comparison row.
func _old_person() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		Models.box(st, Vector3(0.11 * side, 0.43, 0), Vector3(0.17, 0.86, 0.22), Color.WHITE, Models.TROUSERS, side)
	Models.box(st, Vector3(0, 1.15, 0), Vector3(0.46, 0.62, 0.28), Color.WHITE, Models.PAINT)
	for side: float in [-1.0, 1.0]:
		Models.box(st, Vector3(0.29 * side, 1.12, 0), Vector3(0.12, 0.56, 0.16), Color.WHITE, Models.PAINT)
	Models.box(st, Vector3(0, 1.58, 0), Vector3(0.26, 0.26, 0.26), Color("#e2b48c"))
	Models.box(st, Vector3(0, 1.72, 0.02), Vector3(0.28, 0.08, 0.3), Color("#4a3426"))
	return st.commit()


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	world = Node3D.new()
	root.add_child(world)
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	world.add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	world.add_child(sun)
	sun.look_at_from_position(Vector3(4, 7, 5), Vector3.ZERO, Vector3.UP)
	_floor()
	_rows()
	cam = Camera3D.new()
	world.add_child(cam)
	var mid := Vector3(COL_X * (POSES.size() - 1) * 0.5, 0.9, 1.5)
	shots = [["close_day", false, mid, 0.0], ["close_back", false, mid, -1.0], ["drive_day", false, mid, 40.0], ["drive_day_80", false, mid, 80.0],
			["drive_night", true, mid, 40.0]]
	_shot(0)


func _floor() -> void:
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 30)
	floor.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color("#7f7b73")
	floor.material_override = fm
	world.add_child(floor)
	# A bench under each "sit" figure and a car-sized block for scale (4.2 x 1.45 x 1.8 m).
	for z: float in ROW_Z:
		_block(Vector3(COL_X * 5, 0.22, z + 0.15), Vector3(1.2, 0.44, 0.45), Color("#5a4632"))
	_block(Vector3(COL_X * 6.6 + 1.2, 0.72, 0), Vector3(1.8, 1.45, 4.2), Color("#9a9fa6"))


func _block(at: Vector3, size: Vector3, colour: Color) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = colour
	mi.material_override = m
	mi.position = at
	world.add_child(mi)


## Row 0: the figure before A2 (sit = today's squash: the mesh lowered and flattened, as crowds do it);
## row 1: the pilot, simple; row 2: rich.
func _rows() -> void:
	_old = _old_person()
	for r in 4:
		for c in POSES.size():
			var pose: Dictionary = Models.PILOT_POSES[POSES[c]].duplicate()
			if r == 2:
				pose.merge(RICH_LOOKS[c])
			var mesh: ArrayMesh = Models.person_v2(r == 2, pose) if r == 1 or r == 2 else _old if r == 0 else Models.person_mesh()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = mesh
			mm.instance_count = 1
			var basis := Basis(Vector3.UP, deg_to_rad(145.0))
			if r == 0 and POSES[c] == "sit":
				basis = basis.scaled(Vector3(1, 0.6, 1))
			mm.set_instance_transform(0, Transform3D(basis, Vector3(COL_X * c, 0.0, ROW_Z[r])))
			var shirt: Color = SHIRTS[c]
			# Alpha: trousers (fract * 4) and 2+ = standing still (no leg swing in a still sheet).
			var look := float(SHADER_LOOKS[c]) if r == 3 else 0.0
			mm.set_instance_custom_data(0, Color(shirt.r, shirt.g, shirt.b, 2.0 + 0.125 + 0.25 * float(c % 4) + 16.0 * look))
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.material_override = Models.material()
			world.add_child(mmi)


func _shot(i: int) -> void:
	var s: Array = shots[i]
	var night: bool = s[1]
	var look: Vector3 = s[2]
	var size: float = s[3]
	# The night globals (lights_on, daylight) belong to time_of_day.gd alone (check_night_sync a), so
	# the night shot only dims the light here; the real night look is in tools/shots.sh night sets.
	env.background_color = Color("#1a2030") if night else Color("#9fb6c9")
	env.ambient_light_color = Color("#4a5468") if night else Color("#b8c4d0")
	env.ambient_light_energy = 0.5 if night else 0.6
	sun.light_energy = 0.15 if night else 1.3
	sun.light_color = Color(0.6, 0.7, 1.0) if night else Color(1.0, 0.92, 0.8)
	if size <= 0.0:
		# 0: from the front (the figures face the camera); -1: from behind (packs, long hair).
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = 30.0
		var back := size < 0.0
		cam.look_at_from_position(look + Vector3(-2.5, 5.5, 15.0) * Vector3(1, 1, -1 if back else 1) * (Vector3(-1, 1, 1) if back else Vector3.ONE), look, Vector3.UP)
	else:
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = size
		var pitch := deg_to_rad(FollowCamera.DEFAULT_PITCH)
		var yaw := deg_to_rad(-20.0)
		var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
		cam.look_at_from_position(look + dir * 60.0, look, Vector3.UP)


func _process(_dt: float) -> bool:
	frame += 1
	var i := frame / 5
	if frame % 5 == 4:
		var img := root.get_viewport().get_texture().get_image()
		if float(shots[i][3]) > 0.0:
			# The game camera's frame is mostly paving: crop to the figures, keep the pixel size
			# (each figure as big as on a phone at this zoom), then 3x nearest so F can see it.
			var lo := Vector2(INF, INF)
			var hi := -lo
			for corner: Vector3 in [Vector3(-0.8, 0, -4.5), Vector3(COL_X * 7.5 + 2.5, 0, -4.5), Vector3(-0.8, 2.0, 7.5), Vector3(COL_X * 7.5 + 2.5, 2.0, 7.5), Vector3(-0.8, 0, 7.5), Vector3(COL_X * 7.5 + 2.5, 0, 7.5)]:
				var q := cam.unproject_position(corner)
				lo = lo.min(q)
				hi = hi.max(q)
			var r := Rect2i(Vector2i(lo.floor()), Vector2i((hi - lo).ceil())).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
			img = img.get_region(r)
			img.resize(r.size.x * 3, r.size.y * 3, Image.INTERPOLATE_NEAREST)
		img.save_png("%s/%s.png" % [out, shots[i][0]])
		if i + 1 >= shots.size():
			print("people_sheet: OK")
			return true
		_shot(i + 1)
	return false
