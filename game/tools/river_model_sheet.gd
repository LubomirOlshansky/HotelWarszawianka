extends SceneTree
## With a display:
## godot --path game --quit-after 600 --script res://tools/river_model_sheet.gd -- --nosave --out=shots/river --only=player --view=back
## With --headless this only builds and measures geometry, even if --out is passed.
const Models := preload("res://scripts/river/river_models.gd")
const Bank := preload("res://scripts/river/river_bank.gd")
const Actors := preload("res://scripts/models.gd")
const BOATS := ["player", "szymek", "kamil", "zdzisiek"]
const SPECTATORS := ["kayak", "yoga", "swan", "family", "punt", "rings", "sail", "patrol"]
const MODELS := BOATS + SPECTATORS + ["float_piece", "pennant", "pennant_red", "left", "right", "fork", "sprat", "jetty", "dredger", "water_tram", "pontoon", "start_pontoon", "sandbank"]
const VIEWS := ["back", "side", "front", "quarter"]
var _camera: Camera3D
var _vp: SubViewport
var _out := ""
var _view := "back"
var _only := ""
var _errors := 0


func _init() -> void:
	_run.call_deferred()


func _problem(message: String) -> void:
	push_error(message)
	_errors += 1


func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
		elif arg.begins_with("--only="):
			_only = arg.trim_prefix("--only=")
		elif arg.begins_with("--view="):
			_view = arg.trim_prefix("--view=")
	if not _view in VIEWS:
		_problem("Expected --view=back|side|front|quarter")
		quit(1)
		return
	if DisplayServer.get_name() != "headless" and not _out.is_empty():
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out)) != OK:
			_problem("Could not create output directory")
			quit(1)
			return
		_studio()
	print("name               peak tris  surfaces   size X × Y × Z (m)")
	var matches := 0
	for label: String in MODELS:
		if not _only.is_empty() and _only != label:
			continue
		var model := _make(label)
		await _inspect(model, false)
		model.free()
		matches += 1
	if _only in ["", "bank"] or _only.begins_with("quay_"):
		var packed := load("res://map/index.res") as PackedScene
		if packed:
			var map := packed.instantiate()
			map.hydrate_heights()
			var course := {}
			if FileAccess.file_exists("res://data/river_race.json"):
				course = JSON.parse_string(FileAccess.get_file_as_string("res://data/river_race.json"))
			var survey := Survey.new()
			var bank := survey._build(course, map.terrain_height(637, -787), map)
			for issue in survey.issues:
				_problem(issue)
			print("crowd by reach ", survey.counts, "  people ", survey._id, "  on steps ", survey.rows)
			map.free()
			for reach in bank.get_children():
				if _only in ["", "bank", str(reach.name)]:
					bank.remove_child(reach)
					await _inspect(reach, true)
					reach.free()
					matches += 1
			bank.free()
		else:
			_problem("Cannot check quay without the prebuilt map index")
	if matches == 0:
		_problem("Unknown --only value")
	quit(1 if _errors else 0)


func _make(label: String) -> Node3D:
	if label in BOATS:
		return Models.boat(label)
	if label in SPECTATORS or label in ["float_piece", "pennant", "pennant_red", "left", "right", "fork"]:
		var n := MeshInstance3D.new()
		n.name = label
		match label:
			"float_piece": n.mesh = Models.float_piece()
			"pennant": n.mesh = Models.pennant()
			"pennant_red": n.mesh = Models.pennant(1)
			"left", "right", "fork": n.mesh = Models.board(label)
			_: n.mesh = Models.spectator_boat(SPECTATORS.find(label))
		return n
	return Models.new().call(label)


func _inspect(model: Node3D, bank: bool) -> void:
	var label := str(model.name)
	var box := AABB()
	var tris := 0
	var peak := 0
	var surfaces := 0
	for part: MeshInstance3D in [model] + model.get_children():
		var m := part.mesh
		var xf := Transform3D.IDENTITY if part == model else part.transform
		var bounds := xf * m.get_aabb()
		box = box.merge(bounds) if surfaces > 0 else bounds
		if not bank or part.visible:
			surfaces += m.get_surface_count()
		if m.get_surface_count() != 1 or m.surface_get_material(0) != Actors.material():
			_problem(label+" needs one shared actor surface per part")
		var arrays := m.surface_get_arrays(0)
		var count := Actors.arrays_triangles(arrays)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for j in range(0, indices.size(), 3):
			var a := vertices[indices[j]]
			var ab := vertices[indices[j + 1]] - a
			var ac := vertices[indices[j + 2]] - a
			if ab.cross(ac).length_squared() < 1e-12:
				_problem(label+" collapsed triangle")
				break
		if bank and part != model:
			peak = maxi(peak, count)
		else:
			tris += count
		for uv: Vector2 in arrays[Mesh.ARRAY_TEX_UV]:
			if uv != Vector2(Actors.FIXED, 0):
				_problem(label+" has a non-fixed material tag")
				break
		for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			if not v.is_finite():
				_problem(label+" has a non-finite vertex")
				break
	tris += peak
	print("%-18s %8d %9d   %6.2f × %5.2f × %6.2f" % [label, tris, surfaces, box.size.x, box.size.y, box.size.z])
	if label in BOATS:
		if tris < 1500 or tris > 3000 or not model.has_node("driver") or not model.has_node("flag"):
			_problem(label+" triangle count or child nodes")
		if not is_equal_approx(box.position.y, -0.5):
			_problem(label+" draft")
	if bank and (tris > 14000 or not model.has_node("people_a") or not model.has_node("people_b")):
		_problem(label+" quay budget or crowd nodes")
	if label in SPECTATORS:
		if tris < 250 or tris > 600 or surfaces != 1:
			_problem(label+" spectator budget")
		if box.size.z < 2.5 or box.size.z > 7 or box.position.y >= 0 or box.end.y <= 0:
			_problem(label+" length or waterline")
	if label.begins_with("pennant") and not is_equal_approx(box.end.y, 2.2):
		_problem(label+" height")
	if label == "float_piece" and tris >= 60:
		_problem("Boom over budget")
	if _vp:
		_vp.add_child(model)
		_frame(label, box, bank)
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var pic := _vp.get_texture().get_image()
		if pic.save_png(_out.path_join(label+"_"+_view+".png")) != OK:
			_problem("Could not save "+label)
		_vp.remove_child(model)


func _studio() -> void:
	_vp = SubViewport.new()
	_vp.size = Vector2i(1170, 540)
	_vp.own_world_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vp.msaa_3d = Viewport.MSAA_4X
	root.add_child(_vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#b7dbee")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#d2e2ed")
	env.environment.ambient_light_energy = 0.62
	_vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-49, 38, 0)
	sun.light_color = Color("#fff2d9")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	_vp.add_child(sun)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(3800, 3800)
	var ground := MeshInstance3D.new()
	ground.mesh = floor_mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("#82bbd2")
	ground.material_override = paint
	_vp.add_child(ground)
	_camera = Camera3D.new()
	_camera.far = 240.0
	_vp.add_child(_camera)


func _frame(label: String, box: AABB, bank: bool) -> void:
	_camera.fov = 56
	var center := box.get_center()
	if bank:
		var n := Vector3(Bank.OUT.x, 0, Bank.OUT.y)
		var d := Vector3(Bank.ALONG.x, 0, Bank.ALONG.y)
		var eye := center + n * 28 - d * 38
		_camera.look_at_from_position(Vector3(eye.x, 3.6, eye.z), center, Vector3.UP)
	elif _view == "back":
		var eye := Vector3(0, 3.6, -8)
		if label not in BOATS and box.size.z > 8:
			eye.z = box.position.z - 8
		var sight := Vector3(0, -tan(deg_to_rad(10)), 1)
		_camera.look_at_from_position(eye, eye + sight, Vector3.UP)
	else:
		var direction: Vector3 = {"side": Vector3.RIGHT, "front": Vector3.BACK, "quarter": Vector3(0.72, 0, -1).normalized()}[_view]
		_camera.fov = 37
		center.y = maxf(center.y, box.end.y * 0.47)
		var radius := maxf(2.45, maxf(box.size.y * 1.94, maxf(box.size.z, box.size.x) * 1.11))
		_camera.look_at_from_position(center + direction * radius + Vector3.UP * radius * 0.316, center, Vector3.UP)


# Observe placement during the same build the sheet measures. Keep test data
# and the relatively expensive contact queries out of the game.
class Survey extends Bank:
	var issues: Array[String] = []
	var counts: Array[int] = []
	var rows := 0
	var hulls: Array[PackedVector2Array] = []

	func _exclude(c: Vector2, axis: Vector2, length: float, width: float) -> void:
		super(c, axis, length, width)
		var u := axis.normalized() * length
		var v := Vector2(-axis.y, axis.x).normalized() * width
		hulls.append(PackedVector2Array([c - u - v, c - u + v, c + u + v, c + u - v]))

	func _reach(i: int, start: int, end: int) -> Node3D:
		var before := _id
		var reach := super(i, start, end)
		counts.append(_id - before)
		for mesh in [_stone] + _figures:
			for point: Vector3 in mesh.pos:
				var delta := Vector2(point.x, point.z) - START
				var s := clampf(delta.dot(ALONG), 0, 860)
				if delta.dot(OUT) > minf(_edge[floori(s)], _edge[ceili(s)]):
					issues.append("quay crosses lane or mooring at %.2f" % s)
					return reach
		for point in _stone.pos:
			for hull in hulls:
				if Geometry2D.is_point_in_polygon(Vector2(point.x, point.z), hull):
					issues.append("quay inside hull at "+str(point))
					return reach
		return reach

	func _group(s: int, count: int, kind: String) -> void:
		var before := _id
		var seated := rows
		super(s, count, kind)
		if _id - before != count or count < 6 or count > 12:
			issues.append("missing group at %d" % s)
		if kind == "steps" and rows == seated:
			issues.append("missing step row at %d" % s)

	func _person(frame: Transform3D, action: String, seated := false, row := false) -> void:
		var first := PackedInt32Array()
		for pose in _figures:
			first.append(pose.pos.size())
		super(frame, action, seated, row)
		for i in _figures.size():
			var count := (_figures[i].pos.size() - first[i]) / 3
			if count < 90 or count > 130:
				issues.append("person %d has %d triangles" % [_id, count])
		if row:
			rows += 1
		for side: float in [-1, 1]:
			var p := frame * Vector3(side * 0.112, 0, 0)
			var xz := Vector2(p.x, p.z)
			if not _open(_distance(xz), 0.52):
				issues.append("spectator behind hull at "+str(p))
			if not _supported(p, row):
				issues.append("unsupported spectator at "+str(p))

	func _supported(p: Vector3, row: bool) -> bool:
		var xz := Vector2(p.x, p.z)
		if row:
			for sk: Dictionary in _map._sunk:
				if sk.get("style") != "seats" or not Geometry2D.is_point_in_polygon(xz, sk.ring):
					continue
				var run: Vector2 = sk.b - sk.a
				var k := floori((xz - sk.a).dot(run) * sk.rows / run.length_squared())
				if k >= 0 and k < sk.rows and absf(lerpf(sk.ha, sk.hb, float(k) / sk.rows) - _water - p.y) < 0.001:
					return true
			return false
		# Cast down onto the actual stage or coping triangles.
		for i in range(0, _stone.pos.size(), 3):
			if _stone.nrm[i].y < 0.9 or absf(_stone.pos[i].x - p.x) > 6:
				continue
			var hit = Geometry3D.ray_intersects_triangle(p + Y * 0.03, -Y, _stone.pos[i], _stone.pos[i + 1], _stone.pos[i + 2])
			if hit != null and absf(hit.y - p.y) < 0.03:
				return true
		return false
