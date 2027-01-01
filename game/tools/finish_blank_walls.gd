extends SceneTree
## Refine the published chase-camera rows against their baked wall planes. The plinth has its own
## narrow survey so exclusions around upper windows never truncate its ends. Select paint only
## across an entire clear, unsigned patch on a locally screened site.
## --out=FILE previews the finished data without replacing the game file.

const Survey := preload("res://tools/blank_wall_survey.gd")
const Dress := preload("res://scripts/blank_walls.gd")
const Art := preload("res://scripts/blank_wall_murals.gd")
const COUNT := 16
const DISTANCE := 120.0
const CORNER := 0.035
const MIN_MURAL_WIDTH := 7.0
const ASPECT := 1.58
const FOOT_STEP := 0.20
const PROTECTED_MARGIN := 16.0

class Wall:
	var row: Array
	var p: Vector2
	var n: Vector2
	var box: AABB
	var supports: Array[PackedVector2Array] = []
	var feet: Array[Rect2] = []
	var signed := false
	var raised: Array[Rect2] = []

	func _init(record: Array) -> void:
		row = record
		p = Dress.point(row)
		n = Dress.normal(row)
		var half := float(row[Dress.SPAN]) * 0.5
		var a := Survey.world(Vector2(-half, row[Dress.BOTTOM]), 0.0, p, n)
		var b := Survey.world(Vector2(half, row[Dress.TOP]), 0.0, p, n)
		box = AABB(a, Vector3.ZERO).expand(b).grow(2.1)


var _grid := Survey.Grid.new()


func _initialize() -> void:
	quit(_run())


func _run() -> int:
	var out := Dress.DATA
	var source := Dress.DATA
	var avoided := {}
	var catalog_path := ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
		elif arg.begins_with("--data="):
			source = arg.trim_prefix("--data=")
		elif arg.begins_with("--catalog="):
			catalog_path = arg.trim_prefix("--catalog=")
		elif arg.begins_with("--avoid="):
			for key: String in arg.trim_prefix("--avoid=").split(";", false):
				avoided[key] = true
	var data := Dress.read_data(source)
	var reviewed := false
	for edit: Dictionary in data["overrides"].values():
		reviewed = reviewed or edit.has("mural")
	var walls: Array[Wall] = []
	var owners := PackedStringArray()
	var files := Survey.files()
	for row: Array in data["walls"]:
		var edit: Dictionary = data["overrides"].get(_key(Dress.point(row)), {})
		row[Dress.KIND] = edit.get("kind", row[Dress.KIND])
		var wall := Wall.new(row)
		var file := Survey.sector_file(Survey.sector(wall.p))
		if file not in owners:
			owners.append(file)
		_grid.insert(Survey.plan(wall.box), wall)
		walls.append(wall)
	for file: String in Survey.neighbors(owners, files):
		if not Survey.read(file, _scan, _instances, _sign):
			return 1

	var protection := _protection()
	var picks: Array[Vector2] = []
	var catalog: Array[Array] = []
	walls.sort_custom(func(a: Wall, b: Wall) -> bool:
		if a.row[Dress.EXPOSURE] != b.row[Dress.EXPOSURE]:
			return a.row[Dress.EXPOSURE] > b.row[Dress.EXPOSURE]
		return _key(a.p) < _key(b.p))
	var whole := 0
	var interrupted := 0
	var base_count := 0
	for wall: Wall in walls:
		var row := wall.row
		row.resize(Dress.ROW_SIZE)
		var detail := {}
		var bases := _bases(wall)
		if not bases.is_empty():
			detail["base"] = bases
			base_count += 1
			if bases.size() == 1 and float(bases[0][2]) - float(bases[0][0]) >= float(row[Dress.SPAN]) - 0.10:
				detail["base_full"] = true
				whole += 1
			else:
				interrupted += 1
		row[Dress.FINISH] = detail
		var edit: Dictionary = data["overrides"].get(_key(wall.p), {})
		var motif := str(edit.get("mural", ""))
		if avoided.has(_key(wall.p)) or wall.signed or edit.get("art_skip", false) or row[Dress.KIND] == "hall":
			continue
		if (reviewed and motif not in Art.MOTIFS) or (not reviewed and edit.get("include", false)):
			continue
		var paint := _paint_rect(wall, edit.get("paint", []))
		if not paint.has_area() or _near_protected(wall, protection):
			continue
		catalog.append([wall.p.x, wall.p.y, row[Dress.EXPOSURE], _coordinates(paint)])
		if not reviewed and picks.size() >= COUNT:
			continue
		var distant := true
		for p: Vector2 in picks:
			distant = distant and wall.p.distance_to(p) >= DISTANCE
		if not distant:
			continue
		detail["motif"] = motif if reviewed else Art.MOTIFS[picks.size() % Art.MOTIFS.size()]
		detail["paint"] = _coordinates(paint)
		picks.append(wall.p)
	if not catalog_path.is_empty():
		var catalog_file := FileAccess.open(catalog_path, FileAccess.WRITE)
		if catalog_file == null:
			return 1
		catalog_file.store_line(JSON.stringify(catalog))
		catalog_file.close()
	var cost := 0
	for row: Array in data["walls"]:
		var arrays := Dress.mesh_arrays(row)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var triangles := vertices.size() / 3
		if triangles > Dress.budget(row):
			push_error("finish_blank_walls: wall budget exceeded at %s (%d)" % [_key(Dress.point(row)), triangles])
			return 1
		cost += triangles
	if picks.size() < 14 or picks.size() > 18 or cost > Dress.CITY_BUDGET:
		push_error("finish_blank_walls: %d murals, %d triangles outside target" % [picks.size(), cost])
		return 1
	if not Survey.write_rows(out, data["walls"], data["overrides"]):
		return 1
	print("finish_blank_walls: OK, %d murals, %d triangles, %d verified plinths (%d full, %d clipped)" % [
			picks.size(), cost, base_count, whole, interrupted])
	return 0


## Known civic/sacred/heritage outlines are screened in addition to the finder's ordinary-house filter.
func _protection() -> Survey.Grid:
	var grid := Survey.Grid.new()
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	for item: Dictionary in map["landmarks"]:
		_add_protected(grid, item.get("p", []))
	for item: Dictionary in map["buildings"]:
		var kind := str(item["kind"]).to_lower()
		var label := str(item.get("name", "")).to_lower()
		var protected_kind := kind in ["church", "cathedral", "chapel", "religious", "synagogue", "palace", "castle",
				"monastery", "monument", "museum", "historic", "government", "convent", "ruins", "mosque", "hospital", "train_station"]
		var protected_name := "kamienica" in label or "pałac" in label or "kościo" in label or "kośció" in label
		if protected_kind or protected_name or item.get("heritage", false) or item.get("historic", false):
			_add_protected(grid, item.get("p", []))
	return grid


static func _add_protected(grid: Survey.Grid, p: Array) -> void:
	if p.size() < 6:
		return
	var box := Rect2(Vector2(p[0], p[1]), Vector2.ZERO)
	var outline := PackedVector2Array()
	for i in range(0, p.size() - 1, 2):
		var q := Vector2(p[i], p[i + 1])
		box = box.expand(q)
		outline.append(q)
	grid.insert(box.grow(PROTECTED_MARGIN), outline)


static func _near_protected(wall: Wall, grid: Survey.Grid) -> bool:
	var a := wall.p - Vector2(-wall.n.y, wall.n.x) * float(wall.row[Dress.SPAN]) * 0.5
	var b := 2.0 * wall.p - a
	for outline: PackedVector2Array in grid.query(Rect2(a, Vector2.ZERO).expand(b).grow(PROTECTED_MARGIN)):
		if Geometry2D.is_point_in_polygon(wall.p - wall.n, outline):
			return true
		for i in outline.size():
			var hit := Geometry2D.get_closest_points_between_segments(a, b, outline[i], outline[(i + 1) % outline.size()])
			if hit[0].distance_to(hit[1]) < PROTECTED_MARGIN:
				return true
	return false


static func _paint_rect(wall: Wall, reviewed: Array) -> Rect2:
	var row := wall.row
	var best := Rect2()
	var preferred := Dress.plank(reviewed) if reviewed.size() == 4 else Rect2()
	for patch: Rect2 in Dress.plains(row):
		var lo := maxf(float(row[Dress.BOTTOM]) + 2.5, patch.position.y + 0.25)
		var hi := minf(float(row[Dress.TOP]) - 1.0, patch.end.y - 0.25)
		## Keep an approved composition in the part of its patch that the chase camera could see.
		if not reviewed.is_empty():
			var wide_enough := preferred.size.x >= MIN_MURAL_WIDTH - 0.02
			var fits_height := preferred.size.y > 0.0 and preferred.position.y >= lo - Survey.EPS and preferred.end.y <= hi + Survey.EPS
			if wide_enough and fits_height and patch.grow(-0.24).encloses(preferred) and _paint_free(wall, preferred):
				return preferred
			continue
		var h := minf(hi - lo, minf(9.5, (patch.size.x - 0.50) / ASPECT))
		## A single box near an edge should leave room for a centered or offset composition.
		while h * ASPECT >= MIN_MURAL_WIDTH and h > best.size.y:
			var width := h * ASPECT
			var half := width * 0.5
			var left := patch.position.x + 0.25 + half
			var right := patch.end.x - 0.25 - half
			for f: float in [0.5, 0.25, 0.75, 0.0, 1.0]:
				var proposed := Rect2(lerpf(left, right, f) - half, lo, width, h)
				if _paint_free(wall, proposed):
					best = proposed
					break
			h -= 0.45
	return best


static func _paint_free(wall: Wall, target: Rect2) -> bool:
	for obstacle: Rect2 in wall.raised:
		if target.intersects(obstacle):
			return false
	return true


static func _bases(wall: Wall) -> Array:
	var half := float(wall.row[Dress.SPAN]) * 0.5
	var left := -half + CORNER
	var right := half - CORNER
	var ground := float(wall.row[Dress.BOTTOM])
	var parts: Array = []
	if wall.supports.is_empty():
		return parts
	## Prefer the ground datum. A shallow built-in footing may already occupy the first centimetres.
	for lift: float in [0.03, 0.12, 0.22, 0.36]:
		var y := ground + lift
		var whole := Rect2(left, y, right - left, Dress.PLINTH)
		if _base_clear(wall, whole):
			return [_coordinates(whole)]
	var y := ground + 0.08
	var steps := maxi(1, ceili((right - left) / FOOT_STEP))
	var start := INF
	for i in steps:
		var x0 := lerpf(left, right, float(i) / steps)
		var x1 := lerpf(left, right, float(i + 1) / steps)
		var free := _base_clear(wall, Rect2(x0, y, x1 - x0, Dress.PLINTH))
		if free and start == INF:
			start = x0
		if start < INF and (not free or i == steps - 1):
			var end := x1 if free else x0
			if end - start > 0.40:
				parts.append(_coordinates(Rect2(start, y, end - start, Dress.PLINTH)))
			start = INF
	return parts


static func _base_clear(wall: Wall, rect: Rect2) -> bool:
	for cover: Rect2 in wall.feet:
		if cover.intersects(rect):
			return false
	return Survey.backed(rect, wall.supports)


static func _coordinates(r: Rect2) -> Array:
	return [ceilf(r.position.x * 100.0) / 100.0, ceilf(r.position.y * 100.0) / 100.0,
			floorf(r.end.x * 100.0) / 100.0, floorf(r.end.y * 100.0) / 100.0]


static func _key(p: Vector2) -> String:
	return "%.2f,%.2f" % [p.x, p.y]


func _scan(mesh: Mesh, surface: int, world: Transform3D, box: AABB, buildings: bool) -> void:
	var has_walls := false
	for wall: Wall in _grid.query(Survey.plan(box)):
		has_walls = has_walls or wall.box.intersects(box)
	if not has_walls:
		return
	var arrays := mesh.surface_get_arrays(surface)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var style: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2] if arrays[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var indexed := not indices.is_empty()
	var tagged := buildings and not style.is_empty() and not uv.is_empty() and not colours.is_empty()
	for i in pos.size():
		pos[i] = world * pos[i]
	for i in range(0, indices.size() if indexed else pos.size(), 3):
		var k := indices[i] if indexed else i
		if tagged and Survey.is_dress(uv[k], style[k]):
			continue
		var a := pos[k]
		var b := pos[indices[i + 1] if indexed else i + 1]
		var c := pos[indices[i + 2] if indexed else i + 2]
		var tri := Survey.triangle_box(a, b, c).grow(Survey.EPS)
		var lo := Survey.Grid.cell(Survey.xz(tri.position))
		var hi := Survey.Grid.cell(Survey.xz(tri.end))
		var nearby: Array = _grid.cells.get(lo, []) if lo == hi else _grid.query(Survey.plan(tri))
		for wall: Wall in nearby:
			if not wall.box.intersects(tri):
				continue
			var pa := Survey.local(a, wall.p, wall.n)
			var pb := Survey.local(b, wall.p, wall.n)
			var pc := Survey.local(c, wall.p, wall.n)
			var max_depth := maxf(pa.z, maxf(pb.z, pc.z))
			if max_depth < -Survey.FIT:
				continue
			var bottom := float(wall.row[Dress.BOTTOM])
			var next := indices[i + 1] if indexed else i + 1
			var last := indices[i + 2] if indexed else i + 2
			var plain := tagged and Survey.blank_triangle(uv, style, colours, k, next, last)
			if plain:
				var projected := Survey.support(pa, pb, pc, Survey.FIT)
				if not projected.is_empty():
					wall.supports.append(projected)
					continue
			var vertical := absf((pb - pa).cross(pc - pa).normalized().z) > 0.60
			if vertical and not plain:
				var cover := Survey.front_box(pa, pb, pc, 0.01, 0.75)
				var half := float(wall.row[Dress.SPAN]) * 0.5
				var face := Rect2(-half, bottom + 1.25, half * 2.0, float(wall.row[Dress.TOP]) - bottom - 1.25)
				if cover.get_area() > 0.025 and cover.intersects(face):
					wall.raised.append(cover.grow(0.18))
			if max_depth >= 0.012 and tri.position.y < bottom + 1.30:
				var cover := Survey.front_box(pa, pb, pc, 0.012, 0.10)
				if cover.has_area():
					wall.feet.append(cover.grow(0.018))


func _instances(batch: MultiMesh, world: Transform3D) -> void:
	var bounds := batch.mesh.get_aabb()
	var buffer := batch.buffer
	var stride := buffer.size() / maxi(1, batch.instance_count)
	if stride < 12:
		return
	var count := batch.visible_instance_count if batch.visible_instance_count >= 0 else batch.instance_count
	for i in count:
		var t := world * Survey.instance_transform(buffer, i * stride)
		if not t.basis.x.is_zero_approx() or not t.basis.y.is_zero_approx() or not t.basis.z.is_zero_approx():
			_instance_bounds(t * bounds)


func _instance_bounds(box: AABB) -> void:
	for wall: Wall in _grid.query(Survey.plan(box)):
		if not wall.box.intersects(box):
			continue
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for i in 8:
			var p := Survey.local(box.get_endpoint(i), wall.p, wall.n)
			lo = lo.min(p)
			hi = hi.max(p)
		if lo.z < 0.10 and hi.z >= -0.012 and lo.y < float(wall.row[Dress.BOTTOM]) + 1.3:
			wall.feet.append(Rect2(Vector2(lo.x, lo.y), Vector2(hi.x - lo.x, hi.y - lo.y)).grow(0.02))


func _sign(box: AABB) -> void:
	for wall: Wall in _grid.query(Survey.plan(box)):
		if not wall.box.intersects(box):
			continue
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for i in 8:
			var p := Survey.local(box.get_endpoint(i), wall.p, wall.n)
			lo = lo.min(p)
			hi = hi.max(p)
		var half := float(wall.row[Dress.SPAN]) * 0.5
		if lo.z < 2.0 and hi.z >= -0.02 and absf(hi.x + lo.x) * 0.5 <= half + (hi.x - lo.x) * 0.5:
			wall.signed = true
