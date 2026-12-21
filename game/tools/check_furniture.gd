extends SceneTree
## Checks the fixture surfaces at every tier and the city batches at a sector edge.

const Builder := preload("res://scripts/map_builder.gd")
const Models := preload("res://scripts/furniture_models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Specimen := preload("res://tools/furniture_specimen.gd")
const FIXTURE_SHADER := preload("res://shaders/fixture.gdshader")
const SOCKET_TOLERANCE := 0.25
const FRONTS := {"+X": Vector3.RIGHT, "-X": Vector3.LEFT, "+Z": Vector3.BACK, "-Z": Vector3.FORWARD}

var _errors := PackedStringArray()


func _initialize() -> void:
	_errors = Models.validate_catalogue()
	if _errors.is_empty():
		var rows := {}
		for row: Dictionary in Models.catalogue()["kinds"]:
			var kind: String = row["id"]
			rows[kind] = row
			for quality in range(Tiers.LOW, Tiers.EXPERIMENTAL + 1):
				_check_mesh(row, Models.make(kind, quality), quality)
		_check_city_lamps(rows)
		_check_led_specimen()
	if _errors.is_empty():
		print("check_furniture: OK")
		quit(0)
	else:
		for error in _errors:
			print("check_furniture: FAIL " + error)
		quit(1)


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
	# The ordinary head and one pendant head cross z = 0. Replay the same inputs for both
	# sectors to exercise the ownership filters independently of their build order.
	map.data = {
		"lamps": [592.658, 1.184, 620.0, 2.0],
		"roads": [{"name": "Nowy Świat", "p": [618.0, 2.0, 622.0, 2.0]}],
		"lamp_fixtures": [580.0, 0.5, PI / 2.0, "double_pendant"],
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
			if batch == null:
				continue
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
