extends RefCounted
## CPU sampler for the city's drawn triangles. Only cells containing requested points are visited.
## Hits retain stacked levels, so a bridge deck cannot silently replace the pavement under it.

const CELL := 4.0
const EVEN_TOL := 0.23
const HEADROOM := 2.4
const RUNS: Array[float] = [0.18, 0.4, 0.65, 0.9, 1.15, 1.4, 1.65, 1.9, 2.15, 2.4, 2.7, 3.0, 3.5, 4.0, 5.0, 6.0]

class Sample:
	var at: Vector2
	var flight := false
	var bridge: PackedFloat32Array
	var heights := PackedFloat32Array()
	var grades := PackedFloat32Array()
	var kinds: Array[String] = []
	var ceiling := PackedFloat32Array()

	func _init(point: Vector2) -> void:
		at = point

	func add(y: float, grade: float, kind: String) -> void:
		for i in heights.size():
			if absf(heights[i] - y) < 0.04 and kinds[i] == kind:
				if y > heights[i]:
					heights[i] = y
					grades[i] = grade
				return
		heights.append(y)
		grades.append(grade)
		kinds.append(kind)


var _cells: Dictionary[Vector2i, Array] = {}
var _samples: Dictionary[Vector2i, Sample] = {}


## Shared across overlapping shop and facade strips. Millimetres also join the same seam's vertices.
func point(at: Vector2) -> Sample:
	var key := Vector2i((at * 1000.0).round())
	if _samples.has(key):
		return _samples[key]
	var sample := Sample.new(at)
	var cell := Vector2i((at / CELL).floor())
	if not _cells.has(cell):
		_cells[cell] = []
	_cells[cell].append(sample)
	_samples[key] = sample
	return sample


func points() -> Array[Sample]:
	return _samples.values()


## Read the triangle arrays with their instance transform. The ground material is the city's
## terrain/paving/road batch. In the building batch, only mapped flight and deck tops can become pavement.
## Downward building faces can provide evidence of shelter but never become pavement.
func mesh(mesh_data: Mesh, xf: Transform3D, pavement: bool) -> void:
	for surface in mesh_data.get_surface_count():
		if mesh_data is ArrayMesh and (mesh_data as ArrayMesh).surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arrays: Array = mesh_data.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		for i in vertices.size():
			vertices[i] = xf * vertices[i]
		if indices.is_empty():
			for i in range(0, vertices.size() - 2, 3):
				triangle(vertices[i], vertices[i + 1], vertices[i + 2], pavement)
		else:
			for i in range(0, indices.size() - 2, 3):
				triangle(vertices[indices[i]], vertices[indices[i + 1]], vertices[indices[i + 2]], pavement)


## Interpolate the actual face at X/Z, accepting both sides of a shared edge. Godot front faces are
## clockwise. The slope limit keeps retaining walls, kerb faces and stair risers out of the hits.
func triangle(a: Vector3, b: Vector3, c: Vector3, pavement: bool) -> void:
	var normal := (c - a).cross(b - a)
	if absf(normal.y) < 0.000001:
		return
	var grade := Vector2(normal.x, normal.z).length() / absf(normal.y)
	if grade > 0.8 or (pavement and normal.y < 0.0):
		return
	var lo := a.min(b).min(c)
	var hi := a.max(b).max(c)
	var p := Vector2(a.x, a.z)
	var ab := Vector2(b.x, b.z) - p
	var ac := Vector2(c.x, c.z) - p
	var area := ab.cross(ac)
	for x in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
		for z in range(floori(lo.z / CELL), floori(hi.z / CELL) + 1):
			for sample: Sample in _cells.get(Vector2i(x, z), []):
				var rel := sample.at - p
				var u := rel.cross(ac) / area
				var v := ab.cross(rel) / area
				if u < -0.00001 or v < -0.00001 or u + v > 1.00001:
					continue
				var y := a.y + u * (b.y - a.y) + v * (c.y - a.y)
				if normal.y < 0.0:
					sample.ceiling.append(y)
					continue
				var deck_top := false
				for deck in sample.bridge:
					# The flat mesh adds a drape bias. A structural walking deck must
					# be closer to the nominal level than the pavement on top of it.
					if absf(deck - y) < (0.55 if pavement else 0.25):
						deck_top = true
						break
				if deck_top:
					sample.add(y, grade, "bridge")
				elif pavement:
					sample.add(y, grade, "pavement")
				elif sample.flight and grade < 0.04:
					sample.add(y, grade, "tread")


## A continuity profile starts at the wall. Ordinarily the uppermost pavement wins. Under an
## independent deck, a lower level is eligible only when it meets the floor and has headroom.
## Ground a few centimetres over a tread wins, including when the flight itself is buried.
static func profile(points: Array, floor_y: float, head_y: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var previous := floor_y
	var lower_level := false
	for k in points.size():
		var sample: Sample = points[k]
		var top := -INF
		var top_index := -1
		var lower := -INF
		var lower_index := -1
		var overhead := false
		for i in sample.heights.size():
			var y := sample.heights[i]
			if sample.kinds[i] == "tread" and y > maxf(previous, floor_y) + 0.35:
				continue
			if y > top:
				top = y
				top_index = i
			if sample.kinds[i] == "bridge" and y >= head_y + 0.12:
				overhead = true
			if y < previous + 0.35 and y > lower:
				lower = y
				lower_index = i
		if overhead and lower_index >= 0 and top - lower >= HEADROOM and (
				(k == 0 and absf(lower - floor_y) <= EVEN_TOL) or (k > 0 and absf(lower - previous) <= 0.35)):
			top = lower
			top_index = lower_index
			lower_level = true
		elif lower_level and top > previous + 0.35:
			top_index = -1
		# Two drawn levels a storey apart, the lower one at the entrance's floor: the upper is a deck
		# or a roof slab over the walk, whether or not the map calls it a bridge.
		if top_index >= 0 and top - floor_y >= HEADROOM:
			for i in sample.heights.size():
				if absf(sample.heights[i] - floor_y) <= EVEN_TOL:
					top_index = i
					top = sample.heights[i]
					break
		var cover := false
		for y in sample.ceiling:
			if y >= head_y - 0.12 and y <= head_y + 3.0:
				cover = true
				break
		var levels: Array[float] = []
		for y in sample.heights:
			levels.append(y)
		levels.sort()
		result.append({"x": sample.at.x, "z": sample.at.y, "out_m": RUNS[k],
				"y": top if top_index >= 0 else null, "levels_y": levels,
				"grade": sample.grades[top_index] if top_index >= 0 else null,
				"surface": sample.kinds[top_index] if top_index >= 0 else "",
				"under_deck": overhead and top_index == lower_index and lower_level, "covered": cover})
		if top_index >= 0:
			previous = top
	return result


## Require a traced change of level on the approach. Stair evidence comes from drawn flat treads
## in an actual flight footprint. A ramp needs repeated sloping triangles and a consistent grade.
static func approach(samples: Array) -> String:
	var start: Dictionary = samples[0]
	if start["y"] == null:
		return ""
	var last := float(start["y"])
	var first := last
	var direction := 0.0
	var stairs := 0
	var ramps := 0
	for i in range(1, samples.size()):
		var sample: Dictionary = samples[i]
		if sample["y"] == null:
			break
		var y := float(sample["y"])
		var delta := y - last
		last = y
		if absf(delta) <= 0.035:
			continue
		if direction != 0.0 and signf(delta) != direction:
			break
		direction = signf(delta)
		var grade := absf(delta) / (RUNS[i] - RUNS[i - 1])
		if absf(delta) <= 0.28 and (sample["surface"] == "tread" or samples[i - 1]["surface"] == "tread"):
			stairs += 1
		elif grade <= 0.24 and float(sample["grade"]) >= 0.025 and float(sample["grade"]) <= 0.24:
			ramps += 1
		elif absf(delta) > 0.12:
			break
		if absf(y - first) >= 0.28:
			if stairs >= 2:
				return "stairs"
			if ramps >= 3:
				return "ramp"
	return ""


## Floor comparisons use the horizontal walking plane, while concealment uses the actual opening
## sill and head. An ordinary raised display sill is therefore not a floating shop.
static func judge(entry: Dictionary, profiles: Array, road_distance: float) -> Dictionary:
	var sill := float(entry["sill_y"])
	var head := float(entry["opening_head_y"])
	var floor_y := float(entry["floor_y"])
	var floor_top := float(entry["ground_floor_top_y"])
	var buried := 0.0
	var floating := 0.0
	var hidden := 0.0
	var visible_floor := floor_top - floor_y
	var found := 0
	var bridge := false
	var arcade := 0
	var named := ""
	for samples: Array in profiles:
		var near: Dictionary = samples[0]
		if near["y"] == null:
			continue
		var y := float(near["y"])
		var path := approach(samples)
		var outer_y: Variant = samples[1]["y"]
		var obstruction := y
		if path == "" and outer_y != null:
			obstruction = maxf(y, float(outer_y))
		# A storey above the floor at the wall but level with it 0.9 m out: a slab overhead, no mound.
		var further: Variant = samples[mini(4, samples.size() - 1)]["y"]
		if obstruction - floor_y >= HEADROOM and further != null and absf(float(further) - floor_y) <= EVEN_TOL:
			obstruction = float(further)
		found += 1
		buried = maxf(buried, obstruction - sill)
		floating = maxf(floating, floor_y - y)
		hidden += clampf((obstruction - sill) / maxf(0.1, head - sill), 0.0, 1.0)
		visible_floor = minf(visible_floor, clampf(floor_top - obstruction, 0.0, floor_top - floor_y))
		bridge = bridge or near["surface"] == "bridge" or near["under_deck"]
		if near["covered"] and samples[2]["covered"] and samples[4]["covered"]:
			arcade += 1
		if path != "" and (named == "" or path == "stairs"):
			named = path
	var classification := "unmeasured"
	var layout := ""
	var score := 0.0
	if found == profiles.size():
		if buried > EVEN_TOL:
			classification = "buried"
		elif floating > EVEN_TOL:
			# A pane high over the walk is as likely an upper floor as a shop left in the air:
			# only a door counts as floating (checked against pictures, 31 Dec 2026).
			classification = "floating" if str(entry.get("kind", "door")) == "door" else "unverified: high window"
		else:
			if named == "":
				if bridge:
					named = "bridge"
				elif bool(entry.get("half_basement", false)):
					named = "half-basement"
				elif bool(entry.get("arcade", false)) or arcade > profiles.size() / 2:
					named = "arcade"
				else:
					named = "level"
			classification = "legal: " + named
		if bridge:
			layout = "stacked deck / street" if profiles.any(func(strip: Array) -> bool: return strip[0]["under_deck"]) else "deck"
		elif bool(entry.get("split_level", false)):
			layout = "two street levels"
		if classification == "buried" or classification == "floating":
			var depth := maxf(buried, floating)
			score = (depth * 10.0 + hidden / found * 12.0) * (1.0 + 0.6 / (1.0 + road_distance / 12.0))
	return {"class": classification, "layout": layout, "score": snappedf(score, 0.001),
			"buried_m": buried if found > 0 else null, "floating_m": floating if found > 0 else null,
			"hidden_fraction": hidden / found if found > 0 else null,
			"visible_ground_floor_height": visible_floor if found > 0 else null, "ground_samples": profiles}
