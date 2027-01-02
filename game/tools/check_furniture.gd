extends SceneTree
## Checks the fixture surfaces at every tier and the city batches at a sector edge.
## Add --unit to skip reading the sector index.

const Builder := preload("res://scripts/map_builder.gd")
const Models := preload("res://scripts/furniture_models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Specimen := preload("res://tools/furniture_specimen.gd")
const Dressing := preload("res://scripts/furniture_dressing.gd")
const Places := preload("res://scripts/places.gd")
const Fakes := preload("res://tools/fakes.gd")
const FIXTURE_SHADER := preload("res://shaders/fixture.gdshader")
const SOCKET_TOLERANCE := 0.25
const FRONTS := {"+X": Vector3.RIGHT, "-X": Vector3.LEFT, "+Z": Vector3.BACK, "-Z": Vector3.FORWARD}

var _errors := PackedStringArray()


func _initialize() -> void:
	# A script that does not compile still preloads, and a call into it only aborts the check
	# that made it, so the empty error list would read as OK (2026-12-22, #1841's new `pour`).
	for script: GDScript in [Builder, Models, Specimen, Dressing, Places]:
		if not script.can_instantiate():
			_errors.append("%s does not compile" % script.resource_path)
	if not _errors.is_empty():
		_finish()
		return
	_errors = Models.validate_catalogue()
	if _errors.is_empty():
		var rows := {}
		for row: Dictionary in Models.catalogue()["kinds"]:
			var kind: String = row["id"]
			rows[kind] = row
			for quality in range(Tiers.LOW, Tiers.EXPERIMENTAL + 1):
				if row["family"] == "lamp":
					_check_mesh(row, Models.make(kind, quality), quality)
		_check_city_lamps(rows)
		_check_furniture_fallback()
		await process_frame
		_check_street_poles()
		_check_led_specimen()
		_check_sign_dressing(rows[Dressing.SIGN_KIND])
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_furniture: OK")
		quit(0)
	else:
		for error in _errors:
			print("check_furniture: FAIL " + error)
		quit(1)


## A single six-sided tram shaft keeps the footing and arm in the same wall surface.
func _check_street_poles() -> void:
	var map := Builder.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p := Vector2(-13.0, 6.0)
	var foot := 2.0
	var top := maxf(foot + Builder.TRAM_POLE_H, 10.2)
	map._tram_pole(st, p, foot, 9.0)
	map._tram_arm(st, p, p + Vector2.RIGHT, 9.55)
	var arrays := st.commit_to_arrays()
	var tags: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var rims: Array[Dictionary] = [{}, {}]
	var shaft_vertices := 0
	for i in pos.size():
		if not tags[i].is_zero_approx():
			_errors.append("tram geometry unexpectedly needs a wall shader tag")
			break
		if not colours[i].is_equal_approx(Builder.TRAM_POLE_COL):
			continue
		shaft_vertices += 1
		var vertex := pos[i]
		var lower := is_equal_approx(vertex.y, foot - 0.3)
		var radius := (Vector2(vertex.x, vertex.z) - p).length()
		if (not lower and not is_equal_approx(vertex.y, top)) or not is_equal_approx(radius, 0.13 if lower else 0.09):
			_errors.append("tram shaft must taper from 0.13 m to 0.09 m up to its original top")
			break
		rims[0 if lower else 1][vertex] = true
	if shaft_vertices != 48 or rims[0].size() != 6 or rims[1].size() != 6 or pos.size() != 48 + 72:
		_errors.append("tram needs one six-sided shaft with its footing and arm")

	map._out = map
	map.data = {"lamps": [620.0, 2.0], "roads": [{"name": "Nowy Świat", "p": [618.0, 2.0, 622.0, 2.0]}],
		"signals": [620.0, 3.0, 0.0]}
	map._build_street_furniture()
	var meshes: Dictionary[StringName, Mesh] = {&"lantern": map._shared["lantern"], &"signal": map._shared["signal"]}
	for kind: StringName in meshes:
		var found := 0
		for child: Node in map.get_children():
			var batch := child as MultiMeshInstance3D
			if batch != null and batch.multimesh.mesh == meshes[kind]:
				found += 1
				var material: Material = map._shared["metal" if kind == &"signal" else "fixture"]
				if batch.material_override != material or batch.multimesh.instance_count != 1:
					_errors.append("%s lost its shared material or original placement" % kind)
		if found != 1:
			_errors.append("%s should have a single city batch at the fixture" % kind)
	var signal_mesh := meshes[&"signal"] as ArrayMesh
	if signal_mesh.get_surface_count() != 1 or Builder._triangles_of(signal_mesh) > 100 \
			or not is_equal_approx(signal_mesh.get_aabb().position.y, 0.0) or not is_equal_approx(signal_mesh.get_aabb().end.y, 3.85):
		_errors.append("signal must keep its foot, height and one surface")
	_check_signal_lenses(signal_mesh)
	map.free()


func _check_signal_lenses(mesh: ArrayMesh) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var expected := {Color("#c8432f"): 3.65, Color("#d3a438"): 3.35, Color("#4f9a52"): 3.05}
	for colour: Color in expected:
		var lens := AABB()
		var found := false
		for i in pos.size():
			if colours[i].is_equal_approx(colour):
				lens = lens.expand(pos[i]) if found else AABB(pos[i], Vector3.ZERO)
				found = true
		if not lens.has_volume() or lens.get_center().distance_to(Vector3(0, expected[colour], 0.35)) > 0.002:
			_errors.append("street signal needs a coloured lens on socket %.2f" % expected[colour])


func _check_led_specimen() -> void:
	var kind := "lamp.led.single"
	var specimen := Specimen.build(kind, "lit")
	if specimen == null:
		_errors.append("the lit LED specimen is missing")
		return
	if not specimen.multimesh.use_custom_data:
		_errors.append("the lit LED specimen needs per-instance glow data")
	var halos := specimen.get_node_or_null("LampHalos") as MultiMeshInstance3D
	if halos == null or not halos.is_in_group("night_lights") or not halos.multimesh.use_colors \
			or halos.multimesh.instance_count != Models.head_sockets(kind).size():
		_errors.append("the lit LED specimen needs a night-only, coloured halo at each head")
	specimen.free()


func _check_mesh(row: Dictionary, mesh: ArrayMesh, quality: int) -> void:
	var kind: String = row["id"]
	if mesh == null or mesh.get_surface_count() != 1:
		_errors.append("%s tier %d must return one surface" % [kind, quality])
		return
	if mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES or mesh.surface_get_material(0) != null:
		_errors.append("%s tier %d must have one material-free triangle surface" % [kind, quality])
		return
	var count := mesh.surface_get_array_index_len(0)
	if count <= 0:
		count = mesh.surface_get_array_len(0)
	var cap: int = int(row["triangles"][0 if quality < Tiers.HIGH else 1])
	if count == 0 or count % 3 != 0 or count > cap * 3:
		_errors.append("%s tier %d has %d triangle vertices (ceiling %d triangles)" % [kind, quality, count, cap])
		return
	if absf(mesh.get_aabb().end.y - float(row["height_m"])) > 0.02:
		_errors.append("%s tier %d height differs from the catalogue" % [kind, quality])
	var faces := _emissive_faces(kind, mesh.surface_get_arrays(0), count)
	_check_regions(kind, row["front"], Models.head_sockets(kind), faces)
	if kind.begins_with("lamp.led.") and quality == Tiers.LOW:
		_check_arm_axes(kind, mesh.surface_get_arrays(0))


## Distant LED arms need an axis through each tube ring so the fixture shader can keep them connected.
func _check_arm_axes(kind: String, arrays: Array) -> void:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var axes: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var rings := {}
	var missing := 0
	var arm_start := 9.5 if kind == "lamp.led.double" else 9.1
	var heads := Models.head_sockets(kind)
	for i in vertices.size():
		var v := vertices[i]
		var arm := colours[i].is_equal_approx(Models.STEEL) and v.y > arm_start
		var in_head := heads.any(func(head: Vector3) -> bool: return v.distance_squared_to(head) < 0.06 * 0.06)
		if arm and (uv[i].y == -2.0) == in_head:
			missing += 1
		if uv[i].y != -2.0:
			continue
		var axis := Vector3(axes[i].x, axes[i].y, 0.0)
		var radius := axis.distance_to(v)
		if not colours[i].is_equal_approx(Models.STEEL) or uv[i].x != -1.0 or radius <= 0.0 or radius > 0.10:
			_errors.append("%s has a tube axis outside its steel ring" % kind)
			return
		rings[axes[i]] = true
	if missing > 0 or rings.size() < 3:
		_errors.append("%s: %d arm vertices marked incorrectly and %d marked rings" % [kind, missing, rings.size()])


func _emissive_faces(kind: String, arrays: Array, count: int) -> Array[PackedVector3Array]:
	var faces: Array[PackedVector3Array] = []
	if arrays[Mesh.ARRAY_TEX_UV] == null or arrays[Mesh.ARRAY_NORMAL] == null or arrays[Mesh.ARRAY_COLOR] == null:
		_errors.append("%s is missing fixture vertex attributes" % kind)
		return faces
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	if uv.size() != vertices.size() or normals.size() != vertices.size() or colours.size() != vertices.size():
		_errors.append("%s is missing fixture vertex attributes" % kind)
		return faces
	for i in vertices.size():
		var head := colours[i].is_equal_approx(Models.LAMP_HEAD)
		var expected := Vector2(-1, -1)
		if head:
			expected = Vector2.ONE
		elif kind == "lamp.kp" and (colours[i].is_equal_approx(Models.KP_GLASS) or colours[i].is_equal_approx(Models.KP_GOLD)):
			expected = Vector2(2, 1)
		elif kind.begins_with("lamp.led.") and uv[i].y == -2.0:
			expected.y = -2.0
		if uv[i] != expected:
			_errors.append("%s has incorrect fixture UV marking" % kind)
			return faces
		if head and kind.begins_with("lamp.led.") and normals[i].y > -0.98:
			_errors.append("%s marks a face outside the LED underside" % kind)
			return faces
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	for i in range(0, count, 3):
		var face := PackedVector3Array()
		for j in range(i, i + 3):
			var vertex := j if indices.is_empty() else indices[j]
			if uv[vertex].x == 1.0:
				face.append(vertices[vertex])
		if face.size() == 3:
			faces.append(face)
		elif not face.is_empty():
			_errors.append("%s has a partially marked emissive face" % kind)
	return faces


func _shares_edge(a: PackedVector3Array, b: PackedVector3Array) -> bool:
	var matches := 0
	for vertex in a:
		for other in b:
			if vertex.is_equal_approx(other):
				matches += 1
				break
	return matches >= 2


func _check_regions(kind: String, front: String, sockets: Array[Vector3], faces: Array[PackedVector3Array]) -> void:
	var visited := {}
	var centres := {}
	for i in faces.size():
		if visited.has(i):
			continue
		var region: Array[int] = [i]
		visited[i] = true
		var box := AABB(faces[i][0], Vector3.ZERO)
		while not region.is_empty():
			var face := faces[region.pop_back()]
			for vertex in face:
				box = box.expand(vertex)
			for j in faces.size():
				if not visited.has(j) and _shares_edge(face, faces[j]):
					visited[j] = true
					region.append(j)
		# A socket marks the centre of a lens, whose edges can extend beyond the tolerance.
		var centre := box.get_center()
		var matches: Array[int] = []
		for j in sockets.size():
			if centre.distance_to(sockets[j]) <= SOCKET_TOLERANCE:
				matches.append(j)
		if matches.size() != 1 or centres.has(matches[0]):
			_errors.append("%s has an emissive region at %s without a unique socket" % [kind, centre])
		else:
			centres[matches[0]] = centre
	if centres.size() != sockets.size():
		_errors.append("%s needs one emissive region per declared socket" % kind)
		return
	if front == "radial":
		var mean := Vector3.ZERO
		for centre: Vector3 in centres.values():
			mean += centre
		mean /= centres.size()
		if Vector2(mean.x, mean.z).length() > SOCKET_TOLERANCE or centres.size() == 2:
			_errors.append("%s emissive regions are not radial about the pole" % kind)
	else:
		var centre: Vector3 = centres[0]
		var offset := Vector3(centre.x, 0.0, centre.z).normalized()
		var expected: Vector3 = FRONTS.get(front, Vector3.ZERO)
		if offset.dot(expected) < 0.98:
			_errors.append("%s first emissive region does not face %s" % [kind, front])


func _check_city_lamps(rows: Dictionary) -> void:
	var map := Builder.new()
	map.note_solids = true  # Capture placed transforms even on the headless renderer.
	# The pilot socket and one pendant head cross z = 0. Replay the same inputs for both
	# sectors to exercise the ownership filters independently of their build order.
	map.data = {
		"lamps": [592.658, 1.184, 620.0, 2.0],
		"roads": [{"name": "Nowy Świat", "p": [618.0, 2.0, 622.0, 2.0]}],
		"lamp_fixtures": [580.0, 0.5, PI / 2.0, "double_pendant"],
		"furniture_kinds": {"ids": ["lamp.led.single"], "version": 1},
		"furniture": [592.658, 1.184, PI / 2.0, 0, 0, -1, 0],
		"furniture_heads": [592.658, -0.416, 9.64, 0, 0, 0],
		"furniture_suppressed": [592.658, 1.184],
	}
	map._in_sector = true
	var expected_batches := {"lamp": "lamp.led.single", "lantern": "lamp.lantern", "double_pendant": "lamp.double_pendant"}
	for z in [0, -1, -1, 0]:
		map._sector = Vector2i(1, z)
		map._sector_rect = Rect2(Vector2(map._sector) * Builder.SECTOR, Vector2.ONE * Builder.SECTOR)
		var sector := Node3D.new()
		map._out = sector
		map._build_street_furniture()
		var kind_by_mesh := {}
		for name: String in expected_batches:
			kind_by_mesh[map._shared.get(name)] = expected_batches[name]
		var seen := {}
		var expected_heads: Array[Vector3] = []
		for node in sector.get_children():
			var batch := node as MultiMeshInstance3D
			if batch == null or batch.multimesh.mesh in [map._shared.get("parked"), map._shared.get("bollard")]:
				continue  # the kerbside cars and the bollards come from their own lists, drawn in the same pass
			var material := batch.material_override as ShaderMaterial
			if batch.multimesh.instance_count != 1 or not batch.multimesh.use_custom_data \
					or not batch.is_in_group(Builder.SMALL_CASTERS) or material == null \
					or material != map._shared["fixture"] or material.shader != FIXTURE_SHADER:
				_errors.append("city lamp batch needs one fixture instance with glow data and small shadows")
			var kind: String = kind_by_mesh.get(batch.multimesh.mesh, "")
			if not rows.has(kind):
				_errors.append("unexpected city fixture batch")
				continue
			if seen.has(kind):
				_errors.append("city lamp batch %s is duplicated" % kind)
			seen[kind] = true
			_check_mesh(rows[kind], batch.multimesh.mesh as ArrayMesh, Tiers.LOW)
			var spots: Array[Transform3D] = batch.get_meta(&"r2_spots")
			if kind == "lamp.led.single":
				var origin := Vector3(592.658, 0, 1.184)
				var roof := Vector3(592.658, 9.64, -0.416)
				if spots.size() != 1 or spots[0].origin.distance_to(origin) > 0.001 or spots[0].basis.x.dot(Vector3.FORWARD) < 0.999:
					_errors.append("pilot support must replace the mapped copy and use the resolved yaw")
				expected_heads.append(roof)
			else:
				for socket in Models.head_sockets(kind):
					expected_heads.append(spots[0] * socket)
		if seen.size() != (expected_batches.size() if z == 0 else 0):
			_errors.append("incorrect lamp batch count in sector %s" % map._sector)
		_check_city_heads(sector, expected_heads, map._wet_lamps)
		sector.free()
	map.free()


func _check_city_heads(sector: Node3D, expected: Array[Vector3], wet: PackedFloat32Array) -> void:
	var halo_heads: Array[Vector3] = []
	var holder := sector.get_node_or_null("LampHalos")
	if holder == null or not holder.is_in_group("night_lights"):
		_errors.append("city lamp halos must be night-only")
		return
	for batch: MultiMeshInstance3D in holder.get_children():
		if not batch.multimesh.use_colors:
			_errors.append("city lamp halos need per-instance glow colours")
		for spot: Transform3D in batch.get_meta(&"r2_spots"):
			halo_heads.append(spot.origin)
	var wet_heads: Array[Vector3] = []
	for i in range(0, wet.size() - 6, 7):
		wet_heads.append(Vector3(wet[i], wet[i + 1], wet[i + 2]))
		if not Color(wet[i + 4], wet[i + 5], wet[i + 6], Builder.WARM_GLOW.a).is_equal_approx(Builder.WARM_GLOW):
			_errors.append("wet streak must use the fixture's glow colour")
	if wet.size() != expected.size() * 7 or not _match_heads(expected, wet_heads):
		_errors.append("wet streak records must be at the transformed sockets in the support sector")
	if not _match_heads(expected, halo_heads):
		_errors.append("halos must be at the transformed sockets in the support sector")


func _check_furniture_fallback() -> void:
	var map := Builder.new()
	var legacy := {"lamps": [592.658, 1.184], "bounds": [0., 0., 1024., 1024.]}
	var records := legacy.duplicate()
	records.merge({
		"furniture_kinds": {"ids": Builder.FURNITURE_KINDS, "version": 1},
		"furniture_signs": [],
		"furniture_payloads": [{"code": "D-6"}],
		"furniture": [592.658, 1.184, PI / 2.0, 0, 0, -1, 0],
		"furniture_heads": [592.658, -0.416, 9.64, 0, 0, 0],
		"furniture_suppressed": [592.658, 1.184],
	})
	var bad_socket := records.duplicate(true)
	bad_socket["furniture_heads"][0] += 1.
	map.data = bad_socket
	map._light_image = Image.create_empty(1, 1, false, Image.FORMAT_RG8)
	var print_errors := Engine.print_error_messages
	Engine.print_error_messages = false  # Both deliberately invalid inputs should push an error.
	map._check_furniture(false)
	Engine.print_error_messages = print_errors
	if map._resolved_furniture or map.data != legacy or map._light_image == null:
		_errors.append("bad furniture rows must restore legacy supports and keep the usable light grid")
	map.data = records
	map._light_image = null
	Engine.print_error_messages = false
	map._check_furniture(false)
	Engine.print_error_messages = print_errors
	if map._resolved_furniture or map.data != legacy:
		_errors.append("missing lights.bin must restore legacy supports")
	if FileAccess.file_exists("res://map/ao.bin") and FileAccess.file_exists("res://map/water.bin"):
		map._load_ao()
		map._load_water()
		var slices := map.map_slices(Vector2i(-2, 0))
		if slices.size() != 3 or not (slices[1] as Image).get_pixel(0, 0).is_equal_approx(Color.BLACK):
			_errors.append("missing lights.bin must keep AO and surface slices with an empty light slice")
	map.free()


## Check the same sign rows through the full layer and the phone-index contract.
## The real bake is optional in the mapless quick tier.
func _check_sign_dressing(row: Dictionary) -> void:
	if not is_equal_approx(float(Models.catalogue()["face_scale"]), Dressing.Props.SIGN_FACE_SCALE):
		_errors.append("pilot sign face scale differs from the catalogue")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Dressing.add_sign(st, Transform3D.IDENTITY)
	var mesh := st.commit()
	var bounds := mesh.get_aabb()
	if row["factory"] != Dressing.FACTORY or mesh.surface_get_array_len(0) != int(row["triangles"][0]) * 3 \
			or not is_equal_approx(bounds.size.y, float(row["height_m"])) \
			or not is_equal_approx(bounds.size.x, float(row["footprint_m"][0])) \
			or not is_equal_approx(bounds.size.z, float(row["footprint_m"][1])):
		_errors.append("the D-6 Place factory differs from its catalogue entry")
	var synthetic := {
		"furniture_kinds": {"ids": Builder.FURNITURE_KINDS, "version": 1},
		"furniture_signs": [511.5, 0.5, 0.0, 1, 0, -1, 0, 512.5, 0.5, PI / 2.0, 1, 0, -1, 0],
		"furniture_payloads": [{"code": "D-6"}],
	}
	_check_dressing_index(synthetic, Fakes.phone_map(synthetic))
	var invalid := synthetic.duplicate(true)
	invalid["furniture_payloads"] = [{"code": "D-17"}]
	if Builder.valid_furniture_signs(invalid):
		_errors.append("unknown sign payload accepted")
	invalid = synthetic.duplicate(true)
	invalid["furniture_signs"][3] = 0
	if Builder.valid_furniture_signs(invalid):
		_errors.append("lamp accepted in sign rows")
	if "--unit" in OS.get_cmdline_user_args() or not FileAccess.file_exists("res://map/centrum.json") \
			or not FileAccess.file_exists("res://map/index.json"):
		return
	var baked: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not Builder.valid_furniture_signs(baked) or not Builder._valid_furniture_supports(baked):
		_errors.append("invalid resolved pilot records in centrum.json (signs %s, supports %s)" % [
				Builder.valid_furniture_signs(baked), Builder._valid_furniture_supports(baked)])
		return
	var index: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	if not index is Dictionary or not index.has("furniture_signs"):
		_errors.append("sector split is missing the resolved pilot signs")
		return
	for key: String in ["furniture_signs", "furniture_payloads", "furniture_kinds"]:
		if baked[key] != index[key]:
			_errors.append("streamed sign input differs from the resolved layer: " + key)
	var map := Builder.new()
	map.data = index.duplicate()
	map._load_ao()
	map._load_lights()
	map._check_furniture(true)
	if not map._resolved_furniture:
		_errors.append("runtime index and tracked light grid must enable the pilot")
	map.free()
	baked["platforms"] = index["platforms"]
	_check_dressing_index(baked, Fakes.phone_map(baked))


func _check_dressing_index(full: Dictionary, phone: Node3D) -> void:
	var facts: Array[Dictionary] = []
	for data: Dictionary in [full, phone.index_data]:
		var map := Builder.new()
		map.data = data
		var dressing := Dressing.new()
		var hub := Places.new()
		dressing.map = map
		dressing.ctx = {"data": data}
		dressing.hub = hub
		dressing.build()
		hub._merge()
		var cells := {}
		var rows: Array = data["furniture_signs"]
		for i in range(0, rows.size(), 7):
			var cell := Vector2i(floori(float(rows[i]) / Places.CELL), floori(float(rows[i + 1]) / Places.CELL))
			cells["places_%d_%d_ns" % [cell.x, cell.y]] = true
		var bounds := {}
		for mesh: MeshInstance3D in hub.sector_meshes:
			if not cells.has(String(mesh.name)) or mesh.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				_errors.append("pilot signs must join the no-shadow sector dressing")
			bounds[String(mesh.name)] = mesh.mesh.get_aabb()
		if dressing.own_parts != 0 or dressing.count * 7 != rows.size() or bounds.size() != cells.size():
			_errors.append("pilot signs were lost or drawn as individual parts")
		facts.append({"bounds": bounds, "triangles": dressing.poured})
		dressing.free()
		hub.free()
		map.free()
	if facts[0] != facts[1]:
		_errors.append("pilot signs differ on the prebuilt index")
	phone.free()


func _match_heads(expected: Array[Vector3], actual: Array[Vector3]) -> bool:
	if actual.size() != expected.size():
		return false
	for head in expected:
		var matched := false
		for i in actual.size():
			if actual[i].is_equal_approx(head):
				actual.remove_at(i)
				matched = true
				break
		if not matched:
			return false
	return true
