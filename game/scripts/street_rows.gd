extends RefCounted
## Surveyed ground floors use the wall that actually survived the city build.
## Loaded by MapBuilder before its runtime worker or the sector bake starts.

const GroundKit := preload("res://scripts/ground_kit.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const Sections := preload("res://scripts/facade_sections.gd")
const Meta := preload("res://scripts/street_row_meta.gd")

const PATH := "res://data/street_rows/"
const PROUD := 0.33
const LINE_REACH := 1.6
const FACING := 0.98
const BUMPER := 1.2
const MAX_BUMPER_REACH := 0.5
const WALL_SHARE := 0.65  # how much of a row's colour comes from the wall over it
const COURSES := {"kamienica": 0.56, "mdm": 0.62}  # m between two beds of stone
const SILLS := {"kamienica": 1.1, "interwar": 1.1, "mdm": 0.8, "blok": 1.25, "biuro": 0.45, "pawilon": 0.45}  # m over the pavement

class Row:
	var spec: Dictionary
	var a: Vector2
	var b: Vector2
	var out: Vector2
	var sector: Vector2i
	var host: Host
	var span: Vector2
	var score := INF
	var status := ""

class Host:
	var a: Vector2
	var axis: Vector2
	var out: Vector2
	var top: float
	var inset: float
	var kind: String
	var paints: Array  # [from, to, colour] along the wall, in this frame

var rows: Array[Row] = []
var _active: Array[Row] = []
var _cells: Dictionary[Vector2i, Array] = {}
var _kebab_booths := PackedVector2Array()


## One small index shared by the builder's sequential sector jobs. Each build resets its matches.
func read() -> void:
	var catalogue: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/chain_stores.json"))
	if catalogue is Dictionary:
		for store: Dictionary in catalogue.get("stores", []):
			if store.get("chain") == "kebab" and store.get("state") != "placed" and store.has("x") and store.has("z"):
				_kebab_booths.append(Vector2(store["x"], store["z"]))
	var stands: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/kebab_stands.json"))
	if stands is Dictionary:
		for at: Array in (stands.get("carts", {}) as Dictionary).values():
			_kebab_booths.append(point(at))
	for file: String in DirAccess.get_files_at(PATH):
		if file.get_extension() != "json":
			continue
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH + file))
		if not doc is Dictionary or not doc.get("walls") is Array:
			push_error("street_rows: invalid %s" % file)
			continue
		for spec: Dictionary in doc["walls"]:
			var row := Row.new()
			row.spec = spec
			row.a = point(spec["a"])
			row.b = point(spec["b"])
			var dir := (row.b - row.a).normalized()
			row.out = Vector2(-dir.y, dir.x)
			row.sector = Vector2i(((row.a + row.b) * 0.5 / (Chunked.TILE * Chunked.PER_SECTOR)).floor())
			rows.append(row)


## Include the neighbours' crossing rows so their generic trim is cleared in this sector too.
func begin(near: Rect2, chains: Array, sites: Array, roofs_only := false) -> void:
	_active.clear()
	_cells.clear()
	if roofs_only:
		return
	for row in rows:
		row.host = null
		row.score = INF
		row.status = ""
		var bounds := Rect2(row.a, Vector2.ZERO).expand(row.b).grow(LINE_REACH)
		if near.has_area() and not near.intersects(bounds):
			continue
		row.status = _priority(row, chains, sites)
		_active.append(row)
		for cell in _keys(bounds):
			(_cells.get_or_add(cell, []) as Array).append(row)


## A fitted chain or stand, or the inside of a hand-built site, keeps its surveyed frontage.
func _priority(row: Row, chains: Array, sites: Array) -> String:
	for chain: Dictionary in chains:
		var a := point(chain["a"])
		var b := point(chain["b"])
		var axis := (row.b - row.a).normalized()
		var ends := Vector2((a - row.a).dot(axis), (b - row.a).dot(axis))
		if maxf(ends.x, ends.y) <= 0.15 or minf(ends.x, ends.y) >= row.a.distance_to(row.b) - 0.15:
			continue
		var pair := Geometry2D.get_closest_points_between_segments(row.a, row.b, a, b)
		if pair[0].distance_to(pair[1]) <= LINE_REACH:
			return "chain or kebab"
	for at in _kebab_booths:
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, row.a, row.b)) < 2.8:
			return "kebab stand"
	var a := row.a.lerp(row.b, 0.025)
	var b := row.b.lerp(row.a, 0.025)
	var band := PackedVector2Array([a + row.out * 0.12, b + row.out * 0.12, b - row.out * 1.45, a - row.out * 1.45])
	var bounds := Rect2(a, Vector2.ZERO).expand(b).grow(1.5)
	for site: Dictionary in sites:
		if site.has("block") or site.has("fronts") or not bounds.intersects(site["box"]):
			continue  # ordinary modelled blocks and plain photo fronts are hosts
		for ring: PackedVector2Array in site["zone"]:
			if not Geometry2D.intersect_polygons(band, ring).is_empty():
				return "landmark %s" % site["key"]
	return ""


## Offered as `kind` by a front whose ground floor is already its own: no wall behind it takes the row either.
const KEPT := "kept"


## The offered endpoints may follow an outline's winding. Use the street's left-to-right frame.
## Only a 90% stretch qualifies. Rank the candidates by line distance, overlap, then coordinates.
func offer(a: Vector2, dir: Vector2, out: Vector2, width: float, top: float, inset: float,
		kind: String, covers: Array[Rect2] = [], paints: Array = []) -> void:
	if _cells.is_empty():
		return
	var b := a + dir * width
	var reversed := Vector2(-dir.y, dir.x).dot(out) < 0.0
	if reversed:
		a = b
		dir = -dir
		b = a + dir * width
	var seen := {}
	for key in _keys(Rect2(a, Vector2.ZERO).expand(b)):
		for row: Row in _cells.get(key, []):
			if seen.has(row) or not row.status.is_empty():
				continue
			seen[row] = true
			if out.dot(row.out) <= FACING:
				continue
			var sa := (row.a - a).dot(dir)
			var sb := (row.b - a).dot(dir)
			var span := Vector2(maxf(0.0, sa), minf(width, sb))
			var projected := sb - sa
			var overlap := span.y - span.x
			var gap := maxf(absf((row.a - a).dot(out)), absf((row.b - a).dot(out)))
			if overlap < projected * 0.9 or gap > LINE_REACH:
				continue
			var masked := false
			for cover in covers:
				var range_on_wall := Vector2(width - cover.end.x, width - cover.position.x) if reversed else Vector2(cover.position.x, cover.end.x)
				if cover.position.y < top and range_on_wall.x < span.y and range_on_wall.y > span.x:
					masked = true
					break
			if masked:
				continue
			if kind == KEPT:
				row.status = "a photo front's own ground floor"
				row.host = null
				continue
			var score := gap + (1.0 - overlap / projected) * 2.0
			if kind == "photo front":
				score -= 10.0  # its sheet hangs over the measured wall behind it, which would hide under it
			if score > row.score or (score == row.score and not a < row.host.a):
				continue
			var host := Host.new()
			host.a = a
			host.axis = dir
			host.out = out
			host.top = top
			host.inset = inset
			host.kind = kind
			host.paints = paints
			if reversed:
				host.paints = paints.map(func(p: Array) -> Array: return [width - p[1], width - p[0], p[2], p[3] if p.size() > 3 else 0.0])
				host.paints.reverse()
			host.top += _rise(host.paints, span)
			row.host = host
			row.span = span
			row.score = score


## How much higher than the front's lowest the first floor starts over all of this stretch.
static func _rise(paints: Array, span: Vector2) -> float:
	var rise := INF
	for p: Array in paints:
		if p.size() > 3 and minf(float(p[1]), span.y) - maxf(float(p[0]), span.x) > 0.001:
			rise = minf(rise, float(p[3]))
	return rise if rise < INF else 0.0


## Keep the row in the sector of its survey midpoint. Attach it only once, to a wall batch.
func emit(walls: Chunked, ground: Callable, root: Node3D, in_sector: bool, sector: Vector2i, audit: Dictionary,
		report_missing: bool) -> void:
	var counts := {}
	var auditing := audit.has(&"enabled")
	var venue_signs := {}
	for row in _active:
		var own := not in_sector or row.sector == sector
		var id: String = row.spec["id"]
		if row.host == null:
			if own and row.status.is_empty() and report_missing:
				print("street_rows: %s has no drawn wall" % id)
			if auditing and own and not row.status.is_empty():
				counts[id] = [row.status, 0]
			continue
		var host := row.host
		var start := host.a + host.axis * row.span.x
		var width := row.span.y - row.span.x
		var at := (row.a + row.b) * 0.5
		var fit := _mesh(row, start, width, ground)
		var vertices: PackedVector3Array = fit.arrays[Mesh.ARRAY_VERTEX]
		if vertices.is_empty():
			row.host = null
			if own and report_missing:
				print("street_rows: %s cannot fit under its first-floor line" % id)
			continue
		if not own:
			if auditing:
				(audit.get_or_add(&"foreign", {}) as Dictionary)[id] = fit
			continue
		if not walls.add_overlay(Chunked.tile_of(Vector3(at.x, 0.0, at.y)), fit.arrays):
			row.host = null
			if report_missing:
				print("street_rows: %s has no wall mesh in its sector" % id)
			continue
		if auditing:
			counts[id] = [host.kind, vertices.size() / 3]
			audit[id] = fit
		for rec: Dictionary in fit.records:
			if not rec.has("venue_sign"):
				continue
			var sign: Dictionary = rec.venue_sign
			var box: Rect2 = sign.box
			var centre := box.get_center()
			var p := start + host.axis * centre.x + host.out * PROUD
			var axis := Vector3(host.axis.x, 0.0, host.axis.y)
			var normal := Vector3(host.out.x, 0.0, host.out.y)
			venue_signs[sign.id] = Transform3D(
					Basis(axis * box.size.x, Vector3.UP * box.size.y, normal),
					Vector3(p.x, centre.y, p.y))
	if not counts.is_empty():
		root.set_meta(&"street_rows", counts)
	if not venue_signs.is_empty():
		root.set_meta(Meta.VENUE_SIGNS, venue_signs)


## What stops the car at a row that took a photo front: its face and the two returns, each two triangles. Such a front
## hangs 0.3 m before the house's own colliders and the row 0.33 m before that, so the bonnet went into the shop windows
## (Mokotowska 46 and 58, Wilcza 19, 2027-01-02). Other rows lie on the wall that is solid already.
func solid_faces(ground: Callable, in_sector: bool, sector: Vector2i) -> PackedVector3Array:
	var out := PackedVector3Array()
	for row in _active:
		if row.host == null or row.host.kind != "photo front" or (in_sector and row.sector != sector):
			continue
		var host := row.host
		var a := host.a + host.axis * row.span.x
		var b := host.a + host.axis * row.span.y
		var front := host.out * PROUD
		var foot: float = minf(ground.call(a.x, a.y), ground.call(b.x, b.y)) - 1.0
		var corners: Array[Vector2] = [a, a + front, b + front, b]
		for i in 3:
			var p := corners[i]
			var q := corners[i + 1]
			var low_p := Vector3(p.x, foot, p.y)
			var low_q := Vector3(q.x, foot, q.y)
			var top_p := Vector3(p.x, host.top, p.y)
			var top_q := Vector3(q.x, host.top, q.y)
			out.append_array([low_p, low_q, top_q, low_p, top_q, top_p])
	return out


## The measured unit centres, signs and awnings all use the same fit. Their thresholds use
## the pavement at each unit. Only the plinth is trimmed to the profile between them.
func _mesh(row: Row, start: Vector2, width: float, ground: Callable) -> Dictionary:
	var host := row.host
	var spec := row.spec.duplicate(true)
	var scale := width / row.a.distance_to(row.b)
	spec.street_row = true
	_dress(row, spec, width)
	for field: String in ["signs", "awnings"]:
		for detail: Dictionary in spec.get(field, []):
			for key: String in ["over", "span"]:
				if detail.has(key):
					detail[key] = [float(detail[key][0]) * scale, float(detail[key][1]) * scale]
			if detail.has("blade"):
				detail.blade = float(detail.blade) * scale
	var levels: Array[float] = []
	for unit: Dictionary in spec["units"]:
		unit.at = float(unit.at) * scale
		unit.w = float(unit.w) * scale
		if unit.has("venue_sign"):
			unit.venue_sign.w = float(unit.venue_sign.w) * scale
		var p := start + host.axis * float(unit.at) + host.out * PROUD
		levels.append(ground.call(p.x, p.y))
	var arrays := _empty_arrays()
	var parts := [[], [], [], [], []]
	var fit := {"arrays": arrays, "records": [], "start": start, "axis": host.axis, "out": host.out, "width": width, "top": host.top}
	var pavement := PackedFloat32Array()
	var steps := maxi(1, ceili(width * 2.0))
	var dx := width / steps
	var foot := INF
	var high := -INF
	for i in steps + 1:
		var p := start + host.axis * (i * dx) + host.out * PROUD
		var y: float = ground.call(p.x, p.y)
		pavement.append(y - 0.035)
		foot = minf(foot, y - 0.04)
		high = maxf(high, y)
	# Display glazing can fit under a lower slab. Keep the taller clearance
	# for rows with actual passage openings.
	var has_entry: bool = spec.units.any(func(unit: Dictionary) -> bool: return unit.k in ["door", "gate", "garage"])
	var clearance := 2.65 if has_entry else 2.50
	if levels.is_empty() or host.top - high < clearance:
		return fit
	var kit := GroundKit.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	kit.st = st
	kit._no_roof = true
	kit.kit_front_out(Vector2.ZERO, Vector2(width, 0.0), Vector2.DOWN)
	kit._g = foot
	kit._night_site = start
	kit.kit_night("flats_warm", host.top - foot)
	fit.records = kit.kit_ground_row(0.0, width, foot, host.top, levels, spec)
	# The kit caps its cornice; these returns close the space up to the original wall.
	kit._mode = kit.M_STONE
	var kit_vertices := (st.commit_to_arrays()[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var paint := Color(spec.get("base", spec.get("stone", "#c9b79c")))
	kit._gf_shelf(0.0, width, -PROUD - host.inset - 0.01, 0.0, host.top, 0.0, paint.lightened(0.14))
	for x: float in [0.0, width]:
		kit._gf_side(x, -PROUD - host.inset - 0.01, 0.0, foot, host.top, -1.0 if x == 0.0 else 1.0, paint)
	# A longer row can lie under houses with taller ground floors: plain wall closes up to each one's own first floor.
	var closed := host.top
	for p: Array in host.paints:
		var from := maxf(float(p[0]) - row.span.x, 0.0)
		var to := minf(float(p[1]) - row.span.x, width)
		var over := (float(p[3]) if p.size() > 3 else 0.0) - _rise(host.paints, row.span)
		if to - from < 0.05 or over < 0.04:
			continue
		var wall := _under(Color(row.spec.get("base", "#c9b79c")), p[2])
		kit._kquad(from, to, host.top, host.top + over, -0.02, wall)
		kit._gf_shelf(from, to, -PROUD - host.inset - 0.01, -0.02, host.top + over, 0.0, wall.lightened(0.14))
		for x: float in [from, to]:
			kit._gf_side(x, -PROUD - host.inset - 0.01, -0.02, host.top, host.top + over, -1.0 if x == from else 1.0, wall)
		closed = maxf(closed, host.top + over)
	fit.top = closed
	var raw := st.commit_to_arrays()
	var vertices: PackedVector3Array = raw[Mesh.ARRAY_VERTEX]
	for i in range(0, vertices.size(), 3):
		var tri: Array[Sections.WallVertex] = []
		for k in range(i, i + 3):
			var v := vertices[k]
			var z := v.z
			if i < kit_vertices:
				z = _depth(z)
				z = minf(z, MAX_BUMPER_REACH - PROUD - 0.005 + maxf(0.0, v.y - high - BUMPER) * 8.0)
			var p := start + host.axis * v.x + host.out * (PROUD + z)
			tri.append(Sections.WallVertex.new(Vector3(p.x, v.y, p.y), raw[Mesh.ARRAY_NORMAL][k],
					raw[Mesh.ARRAY_TEX_UV][k], raw[Mesh.ARRAY_TEX_UV2][k], raw[Mesh.ARRAY_COLOR][k], v.x))
		_trim(tri, pavement, dx, high, closed if i >= kit_vertices else host.top, width, parts)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(parts[0])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(parts[1])
	arrays[Mesh.ARRAY_COLOR] = PackedColorArray(parts[2])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(parts[3])
	arrays[Mesh.ARRAY_TEX_UV2] = PackedVector2Array(parts[4])
	return fit


## Each paint field follows the wall above it. The plinth runs continuously under the whole row.
func _dress(row: Row, spec: Dictionary, width: float) -> void:
	var kit := str(spec.get("kit", ""))
	if COURSES.has(kit) and not spec.has("courses"):
		spec.courses = COURSES[kit]
		spec.course_shade = 0.2  # finer than a surveyed front's: on a long wall the full lines shimmer far off
	for unit: Dictionary in spec["units"]:
		if unit.get("k") == "window" and not unit.has("trade") and not unit.has("sill"):
			unit.sill = SILLS.get(kit, 0.9)
	var base := Color(spec.get("base", "#c9b79c"))
	var plinth := Color(spec.get("plinth", "#877d73"))
	var paints: Array = []
	for p: Array in row.host.paints:
		var from := maxf(float(p[0]) - row.span.x, 0.0)
		var to := minf(float(p[1]) - row.span.x, width)
		if to <= from:
			continue
		var paint := _under(base, p[2])
		paints.append([from, to, paint])
		plinth = _cap_luminance(plinth, GroundKit._shop_luminance(paint))
	if not paints.is_empty():
		spec.base = paints[0][2]
	spec.plinth = plinth
	spec.wall_paints = paints


static func _under(base: Color, wall: Color) -> Color:
	wall.a = 1.0
	return _cap_luminance(base.lerp(wall, WALL_SHARE), GroundKit._shop_luminance(wall) * 0.90)


static func _cap_luminance(paint: Color, ceiling: float) -> Color:
	var luminance := GroundKit._shop_luminance(paint)
	if luminance <= ceiling:
		return paint
	return Color((paint.srgb_to_linear() * (ceiling / luminance)).linear_to_srgb(), paint.a)


## Keep the deeper display boxes and passage backs in front of the original wall.
## The projecting kit pieces retain their depth, including cloth above the bumper.
static func _depth(v: float) -> float:
	if v >= 0.0:
		return v
	if v >= -0.8:
		return v * 0.35
	return -0.28 + (v + 0.8) * 0.012


## Trim foundation triangles against a half-metre pavement profile and preserve the level fascia.
static func _trim(tri: Array[Sections.WallVertex], pavement: PackedFloat32Array, dx: float, high: float, top: float, width: float, arrays: Array) -> void:
	var poly := _clip(tri, func(v: Sections.WallVertex) -> float: return top - v.pos.y)
	poly = _clip(poly, func(v: Sections.WallVertex) -> float: return v.along)
	poly = _clip(poly, func(v: Sections.WallVertex) -> float: return width - v.along)
	if poly.size() < 3:
		return
	var lo := INF
	var hi := -INF
	var bottom := INF
	for v in poly:
		lo = minf(lo, v.along)
		hi = maxf(hi, v.along)
		bottom = minf(bottom, v.pos.y)
	if bottom >= high - 0.035:
		_append(poly, arrays)
		return
	var first := clampi(floori(lo / dx), 0, pavement.size() - 2)
	var last := clampi(ceili(hi / dx) - 1, first, pavement.size() - 2)
	for i in range(first, last + 1):
		var start := i * dx
		var piece := _clip(poly, func(v: Sections.WallVertex) -> float: return v.along - start) if i > first else poly
		if i < last:
			piece = _clip(piece, func(v: Sections.WallVertex) -> float: return start + dx - v.along)
		var y0 := pavement[i]
		var grade := (pavement[i + 1] - y0) / dx
		_append(_clip(piece, func(v: Sections.WallVertex) -> float: return v.pos.y - y0 - (v.along - start) * grade), arrays)


static func _clip(poly: Array[Sections.WallVertex], distance: Callable) -> Array[Sections.WallVertex]:
	var out: Array[Sections.WallVertex] = []
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var da: float = distance.call(a)
		var db: float = distance.call(b)
		if da >= 0.0:
			out.append(a)
		if (da < 0.0) != (db < 0.0):
			var t := da / (da - db)
			out.append(Sections.WallVertex.new(a.pos.lerp(b.pos, t), a.normal, a.uv.lerp(b.uv, t),
					a.uv2.lerp(b.uv2, t), a.col.lerp(b.col, t), lerpf(a.along, b.along, t)))
	return out


static func _append(poly: Array[Sections.WallVertex], arrays: Array) -> void:
	for i in range(1, poly.size() - 1):
		var a := poly[0]
		var b := poly[i]
		var c := poly[i + 1]
		var n := -(b.pos - a.pos).cross(c.pos - a.pos)
		if n.length_squared() <= 1.0e-12:
			continue
		n = n.normalized()
		for v: Sections.WallVertex in [a, b, c]:
			(arrays[0] as Array).append(v.pos)
			(arrays[1] as Array).append(n)
			(arrays[2] as Array).append(v.col)
			(arrays[3] as Array).append(v.uv)
			(arrays[4] as Array).append(v.uv2)


static func _empty_arrays() -> Array:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array()
	arrays[Mesh.ARRAY_COLOR] = PackedColorArray()
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	arrays[Mesh.ARRAY_TEX_UV2] = PackedVector2Array()
	return arrays


## Nearby trim, signs and seats use the same resolved span as the visible row.
func overlaps(a: Vector2, b: Vector2, facing: Vector2, reach: float, one_side := false) -> bool:
	for key in _keys(Rect2(a, Vector2.ZERO).expand(b).grow(reach)):
		for row: Row in _cells.get(key, []):
			var host := row.host
			if host == null or (facing != Vector2.ZERO and host.out.dot(facing) <= FACING):
				continue
			var u := (a - host.a).dot(host.axis)
			var v := (b - host.a).dot(host.axis)
			var d := ((a + b) * 0.5 - host.a).dot(host.out)
			if d >= (-0.1 if one_side else -reach) and d <= reach and maxf(u, v) >= row.span.x and minf(u, v) <= row.span.y:
				return true
	return false


func near_wall(a: Vector2, b: Vector2) -> bool:
	for key in _keys(Rect2(a, Vector2.ZERO).expand(b).grow(LINE_REACH)):
		if _cells.has(key):
			return true
	return false


## Project the resolved row spans onto an older painted front. Its canopy, step and
## belt may still reach the new face when their axes sit on a parallel plane behind it.
func replaced_spans(a: Vector2, dir: Vector2, length: float, facing: Vector2) -> Array[Vector2]:
	var spans: Array[Vector2] = []
	var seen := {}
	for key in _keys(Rect2(a, Vector2.ZERO).expand(a + dir * length).grow(LINE_REACH)):
		for row: Row in _cells.get(key, []):
			var host := row.host
			if seen.has(row) or host == null or host.out.dot(facing) <= FACING:
				continue
			seen[row] = true
			var left := host.a + host.axis * row.span.x - a
			var right := host.a + host.axis * row.span.y - a
			var p := left.dot(dir)
			var q := right.dot(dir)
			var lo := maxf(minf(p, q), 0.0)
			var hi := minf(maxf(p, q), length)
			if hi <= lo:
				continue
			var t := ((lo + hi) * 0.5 - p) / (q - p)
			if absf(left.lerp(right, t).dot(facing)) <= LINE_REACH:
				spans.append(Vector2(lo, hi))
	return spans


static func point(pair: Array) -> Vector2:
	return Vector2(float(pair[0]), float(pair[1]))


static func _keys(box: Rect2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in range(floori(box.position.x / 32.0), floori(box.end.x / 32.0) + 1):
		for z in range(floori(box.position.y / 32.0), floori(box.end.y / 32.0) + 1):
			out.append(Vector2i(x, z))
	return out


## Relief already plans its bays and stair strips around sign spans. Treat the row's
## full width as reserved up to its fascia, so upper floors can still have their relief.
func reserve_relief(index_sign: Callable) -> void:
	for row in _active:
		var host := row.host
		if host == null:
			continue
		var mid := host.a + host.axis * (row.span.x + row.span.y) * 0.5
		var along := Vector3(host.axis.x, 0.0, host.axis.y) * (row.span.y - row.span.x)
		var normal := Vector3(host.out.x, 0.0, host.out.y)
		index_sign.call(Transform3D(Basis(along, Vector3.UP * 0.01, normal), Vector3(mid.x, host.top, mid.y)))


## Seats end up in multimeshes, so clear them before placement and batching.
func clear_benches(benches: Array) -> Array:
	var out := []
	for i in range(0, benches.size() - 2, 3):
		var at := Vector2(benches[i], benches[i + 1])
		if not bench_at(at, benches[i + 2]):
			out.append_array(benches.slice(i, i + 3))
	return out


func bench_at(at: Vector2, yaw: float) -> bool:
	var half := Vector2(cos(yaw), -sin(yaw)) * 0.95
	return overlaps(at - half, at + half, Vector2.ZERO, 1.35, true)
