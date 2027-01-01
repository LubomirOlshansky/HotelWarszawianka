extends RefCounted
## Read the visible triangles the sector has already baked, including indexed surfaces and node
## transforms. Finder and guard use the same projection and backing test.

const Dress := preload("res://scripts/blank_walls.gd")
const SECTORS := "res://map/sectors/"
const SECTOR_SIZE := 512.0
const CELL := 16.0
const BACKING := 0.05
const FIT := 0.010
const EPS := 0.00015


class Grid:
	var cells: Dictionary[Vector2i, Array] = {}

	func insert(bounds: Rect2, item: Variant) -> void:
		var lo := cell(bounds.position)
		var hi := cell(bounds.end)
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				(cells.get_or_add(Vector2i(x, z), []) as Array).append(item)

	func query(bounds: Rect2) -> Array:
		var lo := cell(bounds.position)
		var hi := cell(bounds.end)
		var found := {}
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				for item: Variant in cells.get(Vector2i(x, z), []):
					found[item] = true
		return found.keys()

	static func cell(p: Vector2) -> Vector2i:
		return Vector2i((p / CELL).floor())


static func xz(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


static func plan(box: AABB) -> Rect2:
	return Rect2(xz(box.position), xz(box.size))


static func sector(p: Vector2) -> Vector2i:
	return Vector2i((p / SECTOR_SIZE).floor())


static func sector_file(key: Vector2i) -> String:
	return "s_%d_%d.scn" % [key.x, key.y]


static func files(excluded := PackedStringArray()) -> PackedStringArray:
	var out := PackedStringArray()
	for file: String in DirAccess.get_files_at(SECTORS):
		if file.begins_with("s_") and file.ends_with(".scn") and file.get_basename() not in excluded:
			out.append(file)
	return out


## +/- one sector supplies adjoining triangles and blockers across sector boundaries for the chase-camera fan.
static func neighbors(owners: PackedStringArray, available: PackedStringArray) -> PackedStringArray:
	var need := {}
	for file: String in owners:
		var p := file.get_basename().split("_")
		var key := Vector2i(int(p[1]), int(p[2]))
		for x in range(key.x - 1, key.x + 2):
			for z in range(key.y - 1, key.y + 2):
				need[sector_file(Vector2i(x, z))] = true
	var result := PackedStringArray()
	for file: String in available:
		if need.has(file):
			result.append(file)
	return result


static func read(file: String, visit: Callable, instances := Callable(), signs := Callable()) -> bool:
	var scene := ResourceLoader.load(SECTORS + file) as PackedScene
	if scene == null:
		return false
	var node := scene.instantiate()
	_walk(node, Transform3D.IDENTITY, visit, instances, signs, false)
	node.free()
	return true


static func _walk(node: Node, parent: Transform3D, visit: Callable, instances: Callable, signs: Callable, inherited_sign: bool) -> void:
	var world := parent * (node as Node3D).transform if node is Node3D else parent
	var tag := str(node.name).to_lower()
	var signed := inherited_sign or tag.begins_with("neon") or "sign" in tag or "wallmarks" in tag or "billboard" in tag
	if signs.is_valid() and node is Label3D:
		signs.call(AABB(world.origin - Vector3.ONE, Vector3.ONE * 2.0))
	if node is MeshInstance3D and node.mesh != null:
		var instance := node as MeshInstance3D
		var mesh := instance.mesh
		var bounds := world * mesh.get_aabb()
		for surface in mesh.get_surface_count():
			if mesh is ArrayMesh and mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var mat := instance.get_active_material(surface)
			var path := _shader(mat)
			if path.get_file().begins_with("ground"):
				continue
			if signs.is_valid() and (signed or _sign_shader(path)):
				signs.call(bounds)
			visit.call(mesh, surface, world, bounds, path.get_file().begins_with("building."))
	elif node is MultiMeshInstance3D and node.multimesh != null:
		var batch: MultiMesh = node.multimesh
		if batch.mesh != null and batch.transform_format == MultiMesh.TRANSFORM_3D:
			if instances.is_valid():
				instances.call(batch, world)
			if signs.is_valid() and (signed or _sign_shader(_shader(node.material_override))):
				var buffer := batch.buffer
				var stride := buffer.size() / maxi(1, batch.instance_count)
				if stride >= 12:
					var bounds := batch.mesh.get_aabb()
					for i in batch.instance_count:
						signs.call(world * instance_transform(buffer, i * stride) * bounds)
	for child: Node in node.get_children():
		_walk(child, world, visit, instances, signs, signed)


static func _sign_shader(path: String) -> bool:
	var name := path.get_file().to_lower()
	return "neon" in name or "sign" in name or "wall_mark" in name or "chain_front" in name



## The headless renderer returns zero transforms through get_instance_transform().
## A baked MultiMesh still serializes the actual three rows of its affine transform.
static func instance_transform(buf: PackedFloat32Array, o: int) -> Transform3D:
	return Transform3D(Vector3(buf[o], buf[o + 4], buf[o + 8]), Vector3(buf[o + 1], buf[o + 5], buf[o + 9]),
			Vector3(buf[o + 2], buf[o + 6], buf[o + 10]), Vector3(buf[o + 3], buf[o + 7], buf[o + 11]))


static func _shader(mat: Material) -> String:
	if mat is ShaderMaterial and mat.shader != null:
		return mat.shader.resource_path
	return ""


static func blank(uv: Vector2, style: Vector2, colour: Color) -> bool:
	if colour.a < 0.98 or is_dress(uv, style):
		return false
	## Plain M_STONE only. Its fractional modes include window grids and landmark-specific treatments.
	return absf(style.x - 3.0) < 0.004 or (uv.x < -0.5 and uv.y < -0.5 and (style.x < 2.0))


## A typed face can still be plain when the surveyed UVs occupy only a pier.
## Bound the whole triangle in shader metres and allow extra room for frames and
## the sill. A face that could show one pane stays a blocker in the road census.
static func blank_triangle(uv: PackedVector2Array, style: PackedVector2Array, colours: PackedColorArray,
		a: int, b: int, c: int) -> bool:
	if blank(uv[a], style[a], colours[a]) and blank(uv[b], style[b], colours[b]) and blank(uv[c], style[c], colours[c]):
		return true
	var mode := style[a].x
	if mode < 0.0 or mode >= 2.0 or not is_equal_approx(mode, style[b].x) or not is_equal_approx(mode, style[c].x) \
			or minf(colours[a].a, minf(colours[b].a, colours[c].a)) < 0.98 or is_dress(uv[a], style[a]):
		return false
	var typed := HouseTypes.typed_style(mode)
	var grid := HouseTypes.facade_grid(typed)
	var row := HouseTypes.facade_row(typed)
	var bottom := minf(uv[a].y, minf(uv[b].y, uv[c].y))
	var top := maxf(uv[a].y, maxf(uv[b].y, uv[c].y))
	# A door or shop can extend beyond the upper window. Only use the interval
	# proof on faces wholly in the upper storeys.
	if row.is_empty() or grid.z <= 0.0 or grid.y <= 0.0 or bottom <= grid.x:
		return false
	# Sills and frames extend past the pane. Stair or recessed balcony bands
	# can have a different schedule, so use the vertical proof only on tenements.
	var type := HouseTypes.decode(typed)
	if type in [1, 2, 3, 5] and float(row[11]) < 0.001:
		var low := bottom - grid.x
		var high := top - grid.x
		var row_bottom := float(row[6]) - maxf(float(row[7]), 0.18)
		var row_top := float(row[6]) + float(row[5]) + maxf(float(row[7]), 0.10)
		var first_pane := grid.y * ceilf((low - row_top) / grid.y) + row_bottom
		if high < first_pane:
			return true
	var left := minf(uv[a].x, minf(uv[b].x, uv[c].x))
	var right := maxf(uv[a].x, maxf(uv[b].x, uv[c].x))
	var half := lerpf(minf(float(row[4]), grid.z * 0.45), grid.z * 0.5, float(row[9]))
	var opening := maxf(half + maxf(float(row[7]), 0.15), 0.32)
	if float(row[11]) > 0.001:
		opening = maxf(opening, grid.z * 0.47)
	var margin := opening + 0.10
	var pier := roundf((left + right) / (2.0 * grid.z)) * grid.z
	return margin < grid.z * 0.5 and left >= pier - grid.z * 0.5 + margin and right <= pier + grid.z * 0.5 - margin


static func is_dress(uv: Vector2, style: Vector2) -> bool:
	return uv.is_equal_approx(Dress.UV) and style.is_equal_approx(Dress.STYLE)


static func local(p: Vector3, origin: Vector2, n: Vector2) -> Vector3:
	var relative := xz(p) - origin
	return Vector3(relative.dot(Vector2(-n.y, n.x)), p.y, relative.dot(n))


static func world(p: Vector2, depth: float, origin: Vector2, n: Vector2) -> Vector3:
	var q := origin + Vector2(-n.y, n.x) * p.x + n * depth
	return Vector3(q.x, p.y, q.y)


static func triangle_box(a: Vector3, b: Vector3, c: Vector3) -> AABB:
	return AABB(a, Vector3.ZERO).expand(b).expand(c)


## Clip the actual triangle to the front slab before projecting it. A wall returning around the
## corner only covers its intersection with that slab, even when its far end is many metres away.
static func front_box(a: Vector3, b: Vector3, c: Vector3, near: float, far: float) -> Rect2:
	var polygon := _depth_clip(PackedVector3Array([a, b, c]), near, 1.0)
	polygon = _depth_clip(polygon, far, -1.0)
	if polygon.is_empty():
		return Rect2()
	var bounds := Rect2(Vector2(polygon[0].x, polygon[0].y), Vector2.ZERO)
	for p: Vector3 in polygon:
		bounds = bounds.expand(Vector2(p.x, p.y))
	## Edge-on returns still interrupt the plain rectangle.
	return bounds.grow(EPS)


static func _depth_clip(poly: PackedVector3Array, depth: float, side: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	if poly.is_empty():
		return out
	var a := poly[-1]
	for b: Vector3 in poly:
		var da := (a.z - depth) * side
		var db := (b.z - depth) * side
		if (da >= 0.0) != (db >= 0.0):
			out.append(a.lerp(b, da / (da - db)))
		if db >= 0.0:
			out.append(b)
		a = b
	return out


## Prove the whole rectangle is backed, including its edges and any holes between sample points.
## Each triangle removes its intersection from the remaining convex pieces, one half-plane at a time.
static func backed(rect: Rect2, triangles: Array[PackedVector2Array]) -> bool:
	var pieces: Array[PackedVector2Array] = [PackedVector2Array([
			rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])]
	for tri: PackedVector2Array in triangles:
		var turn := (tri[1] - tri[0]).cross(tri[2] - tri[0])
		if absf(turn) < EPS:
			continue
		var remaining: Array[PackedVector2Array] = []
		for polygon: PackedVector2Array in pieces:
			var inside := polygon
			for k in 3:
				var a := tri[k]
				var edge := (tri[(k + 1) % 3] - a).normalized() * signf(turn)
				var outside := _half(inside, a, -edge, EPS)
				if outside.size() >= 3 and absf(_area(outside)) > EPS:
					remaining.append(outside)
				inside = _half(inside, a, edge, -EPS)
				if inside.size() < 3:
					break
		pieces = remaining
		if pieces.is_empty():
			return true
	return false


static func _half(poly: PackedVector2Array, start: Vector2, edge: Vector2, offset: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	if poly.is_empty():
		return out
	var a := poly[-1]
	for b: Vector2 in poly:
		var da := edge.cross(a - start) - offset
		var db := edge.cross(b - start) - offset
		if (da >= 0.0) != (db >= 0.0):
			out.append(a.lerp(b, da / (da - db)))
		if db >= 0.0:
			out.append(b)
		a = b
	return out


static func _area(poly: PackedVector2Array) -> float:
	var sum := 0.0
	for i in range(1, poly.size() - 1):
		sum += (poly[i] - poly[0]).cross(poly[i + 1] - poly[0])
	return sum * 0.5


static func support(a: Vector3, b: Vector3, c: Vector3, tolerance: float) -> PackedVector2Array:
	if maxf(absf(a.z), maxf(absf(b.z), absf(c.z))) > tolerance:
		return PackedVector2Array()
	## Godot's front faces are clockwise in world space, CCW in tangent/up space.
	if (b - a).cross(c - a).z <= EPS:
		return PackedVector2Array()
	return PackedVector2Array([Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y)])


## Use the same compact, atomic data write after the finder and the final dressing survey.
static func write_rows(output: String, rows: Array, overrides: Dictionary) -> bool:
	var temp := output + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_error("blank_wall_survey: cannot write " + temp)
		return false
	file.store_line("{")
	file.store_line('  "version": 1,')
	file.store_line('  "overrides": %s,' % JSON.stringify(overrides))
	file.store_line('  "walls": [')
	for i in rows.size():
		file.store_line("    " + JSON.stringify(rows[i]) + ("," if i + 1 < rows.size() else ""))
	file.store_line("  ]")
	file.store_line("}")
	file.close()
	if DirAccess.rename_absolute(temp, output) != OK:
		push_error("blank_wall_survey: cannot replace " + output)
		return false
	return true
