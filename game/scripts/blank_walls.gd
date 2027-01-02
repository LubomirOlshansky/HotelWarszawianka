extends RefCounted
## Shallow party-wall scars, panel gables and service halls, poured into the existing wall tiles.
## The finder records an inset, backed rectangle once. Neither city path surveys walls while playing.

const Murals := preload("res://scripts/blank_wall_murals.gd")

const DATA := "res://data/blank_walls.json"
const KINDS := ["party", "block", "hall"]
const CITY_BUDGET := 30000
const SMALL_BUDGET := 120
const LARGE_BUDGET := 260
const MURAL_MOST := 140
## The negative height tags our own solids so the next census can read a dressed bake.
const UV := Vector2(-1.0, -1.0)
const STYLE := Vector2(0.5, -8.0)
const SCAR_DEPTH := 0.03
const STRIP_DEPTH := 0.06
const TRIM_DEPTH := 0.087
const RELIEF_DEPTH := 0.11  ## One centimetre for the survey plane fit on either side.
const STOREY := 2.8
const PANEL_BAY := 5.5
const PLINTH := 0.9
## Plinths and gates go this far under the surveyed pavement, which falls along the wall.
const FOOT := 0.5
const PLINTH_TONE := -0.22
const SCAR_TONE := Vector2(0.09, 0.14)
const WINDOW_SHARE := 0.60
const PANEL_JOINT := 0.07
const HALL_RIB := 0.50
const FLUE := 0.35
const GLASS := Color(0.24, 0.30, 0.38)
const BRICK := Color(0.53, 0.34, 0.26)
const LIP := 0.065

enum { PLACE, NORMAL, SPAN, BOTTOM, TOP, PLAIN, COLOURS, EXPOSURE, KIND, SEED, VIEW, LABEL, ACCESS, FINISH, ROW_SIZE }


static func point(row: Array) -> Vector2:
	var p: Array = row[PLACE]
	return Vector2(p[0], p[1])


static func normal(row: Array) -> Vector2:
	var n: Array = row[NORMAL]
	return Vector2(n[0], n[1]).normalized()


## Older rows stored just one rectangle. The current survey packs up to three in the same field.
static func plains(row: Array) -> Array[Rect2]:
	var raw: Array = row[PLAIN]
	var bounds: Array = raw if not raw.is_empty() and raw[0] is Array else [raw]
	var out: Array[Rect2] = []
	for r: Array in bounds:
		out.append(Rect2(r[0], r[1], float(r[2]) - float(r[0]), float(r[3]) - float(r[1])))
	return out


static func finish(row: Array) -> Dictionary:
	return row[FINISH] if row.size() > FINISH else {}


static func plank(values: Array) -> Rect2:
	return Rect2(values[0], values[1], float(values[2]) - float(values[0]), float(values[3]) - float(values[1]))


static func budget(row: Array) -> int:
	return SMALL_BUDGET if float(row[SPAN]) * (float(row[TOP]) - float(row[BOTTOM])) < 200.0 else LARGE_BUDGET


static func read_data(path := DATA) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and parsed.get("version") == 1 and parsed.get("walls") is Array and parsed.get("overrides") is Dictionary:
		return parsed
	push_error("blank_walls: invalid data in %s" % path)
	return {"walls": [], "overrides": {}}


## Geometry is first laid out in tangent/up coordinates. Paint follows the measured vertex-colour
## gradient, especially at the foot where a uniform overlay would look like a sticker.
class Drawing:
	var rect: Rect2
	var pavement: float
	var wall_top: float
	var band_top: float
	var base: Color
	var top: Color
	var positions := PackedVector3Array()
	var colours := PackedColorArray()

	func _init(row: Array) -> void:
		pavement = float(row[BOTTOM])
		wall_top = float(row[TOP])
		base = Color.html(str(row[COLOURS][0]))
		top = Color.html(str(row[COLOURS][1]))

	func tri(a: Vector3, b: Vector3, c: Vector3, tone: float, tint: Color, mix_in: float) -> void:
		for p: Vector3 in [a, b, c]:
			positions.append(p)
			var col := base.lerp(top, clampf(inverse_lerp(pavement, wall_top, p.y), 0.0, 1.0))
			var shift := 1.0 + tone
			col = Color(minf(col.r * shift, 1.0), minf(col.g * shift, 1.0), minf(col.b * shift, 1.0))
			colours.append(col.lerp(tint, mix_in))

	func face(poly: PackedVector2Array, depth: float, tone: float, tint := Color.WHITE, mix_in := 0.0) -> void:
		var indices := Geometry2D.triangulate_polygon(poly)
		for k in range(0, indices.size(), 3):
			var a := poly[indices[k]]
			var b := poly[indices[k + 1]]
			var c := poly[indices[k + 2]]
			## Step profiles can yield collinear ears. Cull them before rounding into world space.
			if absf((b - a).cross(c - a)) < 0.0003:
				continue
			tri(Vector3(a.x, a.y, depth), Vector3(b.x, b.y, depth), Vector3(c.x, c.y, depth), tone, tint, mix_in)

	func strip(x0: float, y0: float, x1: float, y1: float, depth: float, tone: float, tint := Color.WHITE, mix_in := 0.0) -> void:
		face(PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]), depth, tone, tint, mix_in)

	## A folded edge sits inside its measured patch, shading the upper and
	## side boundaries without rebuilding the backing wall.
	func lip(poly: PackedVector2Array, depth: float, tone: float, tint := Color.WHITE, mix_in := 0.0) -> void:
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var side := b - a
			if side.x > 0.003 or side.length() < LIP * 3.0:
				continue
			var dir := side.normalized()
			var inset := Vector2(-dir.y, dir.x) * LIP
			a += dir * LIP
			b -= dir * LIP
			var p := Vector3(a.x, a.y, depth + 0.003)
			var q := Vector3(b.x, b.y, p.z)
			var inner := Vector3(inset.x, inset.y, 0.018)
			tri(p, q, q + inner, tone, tint, mix_in)
			tri(p, q + inner, p + inner, tone, tint, mix_in)

	## Two broad bevels read as one rib or folded pipe even from along the street.
	func rib(x: float, y0: float, y1: float, half: float, tone: float) -> void:
		var a := Vector3(x - half, y0, TRIM_DEPTH)
		var b := Vector3(x, y0, RELIEF_DEPTH)
		var c := Vector3(x + half, y0, TRIM_DEPTH)
		var up := Vector3.UP * (y1 - y0)
		tri(a, b, b + up, tone, Color.WHITE, 0.0)
		tri(a, b + up, a + up, tone, Color.WHITE, 0.0)
		tri(b, c, c + up, tone - 0.10, Color.WHITE, 0.0)
		tri(b, c + up, b + up, tone - 0.10, Color.WHITE, 0.0)

	func opening(x: float, y: float, w: float, h: float, sill: bool, frame := 0.19) -> void:
		strip(x, y, x + w, y + h, STRIP_DEPTH, frame)
		var rim := minf(0.09, h * 0.17)
		var pane := PackedVector2Array([Vector2(x + rim, y + rim), Vector2(x + w - rim, y + rim),
				Vector2(x + w - rim, y + h - rim), Vector2(x + rim, y + h - rim)])
		face(pane, TRIM_DEPTH, -0.50, GLASS, 0.72)
		lip(pane, TRIM_DEPTH, -0.72, GLASS.darkened(0.35), 0.76)
		if sill:
			strip(x - 0.04, y - 0.09, x + w + 0.04, y + 0.015, RELIEF_DEPTH, 0.12)


## Series and placements are seeded per wall, so another sector or row can never change the look.
static func mesh_arrays(row: Array) -> Array:
	var drawing := Drawing.new(row)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(row[SEED])
	var patches := plains(row)
	var details := finish(row)
	var bases: Array = details.get("base", [])
	var motif := str(details.get("motif", ""))
	var painted := plank(details["paint"]) if not motif.is_empty() else Rect2()
	for entry: Array in bases:
		var band := plank(entry)
		drawing.strip(band.position.x, band.position.y - FOOT, band.end.x, band.end.y, STRIP_DEPTH, PLINTH_TONE)
	var band_top := drawing.pavement + PLINTH
	for entry: Array in bases:
		band_top = maxf(band_top, float(entry[3]))
	var left := budget(row) - drawing.positions.size() / 3
	for i in patches.size():
		var r := patches[i]
		drawing.rect = r
		var at_ground := r.position.y <= drawing.pavement + 0.45
		drawing.band_top = band_top
		var limit := left / (patches.size() - i)
		var before := drawing.positions.size() / 3
		if at_ground and not details.has("base"):
			drawing.band_top = r.position.y + PLINTH
			drawing.strip(r.position.x, r.position.y - FOOT, r.end.x, drawing.band_top, STRIP_DEPTH, PLINTH_TONE)
		if painted.has_area() and r.encloses(painted):
			_paint(drawing, painted, motif, int(row[SEED]))
			## The joints go on beside a mural that covers only a part of a long panel wall.
			for side: Rect2 in [Rect2(r.position, Vector2(painted.position.x - 0.4 - r.position.x, r.size.y)),
					Rect2(painted.end.x + 0.4, r.position.y, r.end.x - painted.end.x - 0.4, r.size.y)]:
				if row[KIND] != "party" and side.size.x >= PANEL_BAY:
					drawing.rect = side
					_rhythm(drawing, (limit - MURAL_MOST) / 2, int(row[SEED]), row[KIND] == "hall", false)
		elif row[KIND] == "party":
			_party(drawing, rng, i == 0, at_ground)
		else:
			var access := row.size() > ACCESS and bool(row[ACCESS]) and at_ground
			_rhythm(drawing, limit, int(row[SEED]), row[KIND] == "hall", access)
		left -= drawing.positions.size() / 3 - before

	var n := normal(row)
	var tangent := Vector2(-n.y, n.x)
	var origin := point(row)
	var pos := drawing.positions
	var normals := PackedVector3Array()
	normals.resize(pos.size())
	for i in pos.size():
		var p := pos[i]
		var q := origin + tangent * p.x + n * p.z
		pos[i] = Vector3(q.x, p.y, q.y)
	for i in range(0, pos.size(), 3):
		var face_n := (pos[i + 2] - pos[i]).cross(pos[i + 1] - pos[i]).normalized()
		for k in 3:
			normals[i + k] = face_n
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	uv.resize(pos.size())
	uv2.resize(pos.size())
	uv.fill(UV)
	uv2.fill(STYLE)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = drawing.colours
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	return arrays


## Layer the broken brick field over a broad, readable roofline. A downpipe runs the whole height.
static func _party(d: Drawing, rng: RandomNumberGenerator, main: bool, at_ground: bool) -> void:
	var r := d.rect
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	var a := x + w * 0.14
	var b := x + w * 0.77
	var foot := maxf(y, d.band_top if at_ground else y) + 0.03
	var eaves := lerpf(foot, r.end.y, rng.randf_range(0.49, 0.63))
	var ridge := minf(r.end.y - 0.08, eaves + maxf(0.45, (b - a) * 0.24))
	var tone := rng.randf_range(SCAR_TONE.x, SCAR_TONE.y)
	var dark := rng.randf() < 0.67 or d.base.get_luminance() > 0.80
	var profile := posmod(floori(absf(x) * 137.0) + int(rng.seed), 5)
	if at_ground and profile == 4 and d.base.get_luminance() <= 0.80:
		dark = false
	tone *= -1.0 if dark else 1.0
	var roof := PackedVector2Array([Vector2(a, foot), Vector2(b, foot), Vector2(b, eaves)])
	var stepped := rng.randf() < 0.32
	if stepped and (not at_ground or profile != 4):
		var step := (b - a) * 0.20
		roof.append_array(PackedVector2Array([Vector2(b - step, eaves), Vector2(b - step, ridge),
				Vector2(a + step, ridge), Vector2(a + step, eaves)]))
	else:
		var peak := 0.5 if stepped else rng.randf_range(0.35, 0.62)
		roof.append(Vector2(lerpf(a, b, peak), ridge))
	roof.append(Vector2(a, eaves))
	## A low wall has no room for a gable: its trace would read as stray rectangles.
	var tall := h >= 6.9
	if tall:
		d.face(roof, SCAR_DEPTH, tone)
		d.lip(roof, SCAR_DEPTH, tone - 0.17)
	## Derive this independently so changing the brick does not reroll the approved flues and windows.
	if at_ground and rng.randf() < 0.79:
		var brick_top := minf(d.pavement + rng.randf_range(3.2, 4.0), eaves)
		if profile != 4 and tall:
			_brick(d, a, b, foot, brick_top, profile)

	## A pipe comes down from the eaves: where the clear patch ends lower it would hang on the wall like a stick.
	if main and tall and d.wall_top - r.end.y < 1.5:
		var pipe := x + maxf(0.32, w * 0.055)
		d.rib(pipe, y - FOOT if at_ground else y + 0.02, r.end.y, 0.07, -0.44)
	if not tall:
		return
	## The pulled-down house's floors: thin lines across the scar. The flues stand on the upper one.
	var slab := INF
	for i in range(1, 6):
		var line := d.pavement + 0.55 + i * STOREY
		if line < foot + 0.6 or line > eaves - 0.25:
			continue
		slab = line
		d.strip(a, line - 0.07, b, line + 0.07, TRIM_DEPTH, -0.24)
	if slab == INF:
		slab = eaves
	## Flues go out over the top of the wall. Where the clear patch ends lower they would be stubs.
	var flue_top := r.end.y if d.wall_top - r.end.y < 1.5 else slab
	var flues := (3 if w > 12.0 else 2) if main else (1 if h > 7.0 else 0)
	for i in flues:
		var at := lerpf(a, b, 0.30 + i * 0.24)
		if flue_top > slab + 0.5:
			d.rib(at, slab, flue_top, FLUE * 0.5, -0.16)
	if main and w >= 7.4 and h >= 6.9 and rng.randf() < WINDOW_SHARE:
		var count := clampi(floori((h - 1.8) / STOREY), 2, 5)
		var window_x := minf(r.end.x - 1.02, x + w * 0.83)
		for i in count:
			d.opening(window_x + rng.randf_range(-0.07, 0.06), y + 2.0 + i * STOREY + rng.randf_range(-0.12, 0.15),
					0.9, 1.3, true)
		if w > 11.0 and rng.randf() < 0.33:
			var sealed := x + w * 0.23
			d.strip(sealed, y + 3.4, sealed + 0.97, y + 4.76, TRIM_DEPTH, 0.12)
			d.strip(sealed + 0.09, y + 3.5, sealed + 0.88, y + 4.66, RELIEF_DEPTH, -0.09, BRICK, 0.78)


static func _brick(d: Drawing, a: float, b: float, foot: float, top: float, profile: int) -> void:
	var short := maxf(foot + 0.15, top - 0.40)
	var profile_points := PackedVector2Array([Vector2(a, foot), Vector2(b, foot)])
	if profile < 2:
		var step := lerpf(a, b, 0.20 if profile == 0 else 0.72)
		profile_points.append_array(PackedVector2Array([Vector2(b, top), Vector2(step, top),
				Vector2(step, short), Vector2(a, short)]))
	else:
		for i in 3:
			var x0 := lerpf(a, b, float(3 - i) / 3.0)
			var x1 := lerpf(a, b, float(2 - i) / 3.0)
			var y := maxf(foot + 0.15, top - (2 - i if profile == 2 else i) * 0.23)
			profile_points.append(Vector2(x0, y))
			profile_points.append(Vector2(x1, y))
	d.face(profile_points, STRIP_DEPTH, -0.05, BRICK, 0.79)
	d.lip(profile_points, STRIP_DEPTH, -0.27, BRICK.darkened(0.25), 0.79)


## Tie the rows to the pavement datum. Every other bay takes a dark opening, including down
## long halls. Frames and ribs remain below the wall's own lightness on white plaster.
static func _rhythm(d: Drawing, limit: int, seed: int, hall: bool, access: bool) -> void:
	var r := d.rect
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var field_x := x if posmod(seed, 2) == 0 else r.end.x - w / 3.0
	## Joints and tone fields end on the plinth, or on the lowest level joint where the clear patch starts higher.
	var foot := y
	if not hall and y > d.band_top + 0.05:
		for i in 3:
			if d.pavement + 2.60 + i * STOREY > y:
				foot = d.pavement + 2.60 + i * STOREY
				break
	if not hall:
		d.strip(field_x, foot, field_x + w / 3.0, r.end.y, SCAR_DEPTH, -0.12)
		d.lip(PackedVector2Array([Vector2(field_x, foot), Vector2(field_x + w / 3.0, foot),
				Vector2(field_x + w / 3.0, r.end.y), Vector2(field_x, r.end.y)]), SCAR_DEPTH, -0.28)
	var band := 0.30 if hall else 0.08
	var floor_y := maxf(y, d.band_top + 0.02)
	if hall:
		d.strip(x, r.end.y - band, r.end.x, r.end.y, STRIP_DEPTH, -0.22)
		if y > d.band_top + 0.05:
			d.strip(x, y, r.end.x, y + band, STRIP_DEPTH, -0.22)
			floor_y = y + band + 0.02
	var bays := maxi(1, ceili(w / (PANEL_BAY + 0.5)))
	var pitch := w / bays
	var phase := posmod(seed, 2)
	if bays == 1:
		phase = 0
	for i in range(1, bays):
		var at := x + i * pitch
		if hall:
			d.rib(at, floor_y, r.end.y - band - 0.02, HALL_RIB * 0.5, -0.12)
		else:
			d.strip(at - PANEL_JOINT * 0.5, maxf(floor_y, foot), at + PANEL_JOINT * 0.5, r.end.y, STRIP_DEPTH, -0.25)
	var left := limit - (bays - 1) * (4 if hall else 2) - (6 if hall else 14)
	for i in 3:
		var storey := d.pavement + 3.0 + i * STOREY
		var h := 1.20 if hall else 1.30
		if not hall and storey - 0.40 > y and storey - 0.32 < r.end.y:
			d.strip(x, storey - 0.43, r.end.x, storey - 0.43 + PANEL_JOINT, TRIM_DEPTH, -0.22)
			left -= 2
		## At a clipped bay (a cornice or existing window), spend the upper row on a shorter vent.
		var sill := maxf(storey, y + 0.10)
		var head := minf(r.end.y - band - 0.06, storey + h)
		if head - sill < 0.53:
			continue
		for j in range(phase, bays, 2):
			var cost := 10 if hall else 14
			if left < cost:
				break
			var width := minf(pitch - 0.50, 1.70 if hall else 1.60)
			if width >= 0.70:
				var from := x + (j + 0.5) * pitch - width * 0.5
				d.opening(from, sill, width, head - sill, not hall, -0.15)
				left -= cost
				if not hall:
					d.strip(from + width * 0.5 - 0.04, sill + 0.08, from + width * 0.5 + 0.04, head - 0.08, RELIEF_DEPTH, -0.12)
	if hall and access and pitch >= 4.2 and r.size.y >= 4.0 and left >= 6 and posmod(seed, 7) < 6:
		var at := x + (posmod(seed, bays) + 0.5) * pitch - 1.5
		var gate_top := minf(y + 2.90, d.pavement + 2.96)
		d.strip(at, y - FOOT, at + 3.0, gate_top, TRIM_DEPTH, -0.39)
		for k in [1.0, 2.0]:
			d.strip(at + 0.06, y + k, at + 2.94, y + k + 0.065, RELIEF_DEPTH, -0.54)


static func _paint(d: Drawing, r: Rect2, motif: String, seed: int) -> void:
	for shape: Array in Murals.paint(motif, seed):
		var points: PackedVector2Array = shape[2]
		for i in points.size():
			points[i] = r.position + points[i] * r.size
		d.face(points, Murals.DEPTH[shape[0]], 0.0, shape[1], 1.0)
