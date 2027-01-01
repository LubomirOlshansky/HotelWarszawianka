class_name HouseRelief
extends RefCounted
## First-floor geometry for joined street walls, drawn in the existing wall batches. All
## measurements are local to the facade and its fitted window axes, including sign clearance.

const FacadeSections := preload("res://scripts/facade_sections.gd")

const MIN_LENGTH := FacadeSections.MIN_DETAIL_LENGTH
const MIN_HEIGHT := FacadeSections.LOW_HEIGHT
const CLEARANCE := 2.9
const NEON_GAP := 0.10
const BAY_SHARE := 0.45
const BAY_DEPTH := 0.55
const BAY_PIER_MARGIN := 0.20
const BAY_AC_REACH_U := 0.72 ## Painted unit projects this far past the opening in house_facade().
const STRIP_DEPTH := 0.22
const STRIP_TONE := 0.22
const WIDE_BALCONY_FRONT := 12.0
const BLOCK_BALCONY_SHARE := 0.80
const BALCONY_DEPTH := 1.10
const RAIL_HEIGHT := 0.90
const PARAPET_HEIGHT := 0.75
const PARAPET_RAIL_H := 0.05
const HANDRAIL_H := 0.09
const BOTTOM_RAIL_H := 0.05
const BOTTOM_RAIL_Y := 0.02
const BAR_WIDTH := 0.055
const SLAB_H := 0.16
const END_MARGIN := 0.35
const PIPE_WIDTH := 0.10
const PIPE_DEPTH := 0.08
const LEAF_FRAME := Color("#ddddd6")
const LEAF_FRAME_WOOD := Color(0.36, 0.25, 0.18)
const LEAF_GLASS := Color("#515e6c")
const MAX_TIERS := 2
const EMBED := 0.30
const CORNER_GAP := 0.11
const SECTION_REACH := 11.0
const TRIS_PER_METRE := 4.5
const DETAIL_TRIANGLES_PER_METRE := 3.15
const SECTION_TRIANGLES_PER_METRE := 2.85
const CITY_LIMIT := 280000

const SOLID_UV := Vector2(-1.0, -1.0)
const SOLID_STYLE := Vector2(0.5, -1.0)
const RAIL := Color("#3d3936")
const PANEL_TONES := [Color("#a69a87"), Color("#83908a"), Color("#8b8991")]


## Coordinates and opening margins shared by all pieces of one stretch. The remaining
## triangle allowance is spent from street level upward, across the whole frontage first.
class Front:
	var frame: Transform3D
	var length: float
	var fit: Vector2
	var grid: Vector3
	var section: FacadeSections.Section
	var y_scale := 1.0
	var row: Array
	var style: float
	var top: float
	var foot: float
	var face: float
	var plaster: Color
	var jamb: Color
	var signs: Array[Vector3]
	var replaced: Array[Vector2]
	var first: int
	var last: int
	var pitch: float
	var opening: float
	var window_half: float
	var seed: float
	var house_seed: float
	var budget: int
	var ledge_savings := 0
	var joined_section: bool
	var sectioned: bool
	var section_cornice: bool
	var course_clear := 0.0
	var course_top := 0.0
	var out := {"pos": [], "nrm": [], "col": [], "uv": [], "uv2": [], "counts": Vector4i.ZERO}

	func axis(k: float) -> float:
		return (k * grid.z - fit.x) / fit.y

	func clear_at(span: Vector2) -> float:
		var y := foot
		for sign in signs:
			if span.x < sign.y and span.y > sign.x:
				y = maxf(y, sign.z + NEON_GAP)
		return y

	func triangles() -> int:
		return (out["pos"] as Array).size() / 3


	## Courses use tapered returns. Keep their previous charge so the saved
	## triangles pay for the balcony hardware instead of more upper trim.
	func spent() -> int:
		return triangles() + ledge_savings


static func supports(style: float, length: float) -> bool:
	var type := HouseTypes.decode(HouseTypes.typed_style(style))
	return style >= 0.0 and length >= MIN_LENGTH and (type in [1, 2, 3, 5] or type >= 6 and type <= 10)


## Signs are [left, right, top] in facade metres. Only pieces overlapping that span clear the sign.
## Replaced ground-floor spans also interrupt the first-floor belt where it meets a surveyed row.
static func wall(a: Vector2, dir: Vector2, length: float, n: Vector2, level: float, fit: Vector2,
		style: float, eave: float, plaster: Color, house_at: Vector2, ground: Callable,
		signs: Array[Vector3], replaced: Array[Vector2], face := 0.0, plain := false,
		sectioned := false, cornice := false, joined_section := false,
		section: FacadeSections.Section = null) -> Dictionary:
	var f := Front.new()
	f.top = eave - level - 0.04
	f.section = section if section != null and section.grid.x > 0.0 else null
	var low := FacadeSections.is_ordinary(style) and (eave - level <= MIN_HEIGHT or HouseTypes.decode(style) == HouseTypes.LOW_HOUSE)
	var low_course := low and length >= MIN_LENGTH and (f.section != null or cornice)
	if (not supports(style, length) and not low_course) or plaster.a < 0.75 or is_zero_approx(fit.y):
		return f.out
	if eave - level <= MIN_HEIGHT and not low_course:
		return f.out
	f.course_top = eave - level - (0.76 if cornice else 0.04)
	if f.section != null:
		f.top = minf(f.top, section.cap)
	plain = plain or style < 1.0
	f.sectioned = sectioned
	f.section_cornice = cornice
	f.joined_section = joined_section
	style = HouseTypes.typed_style(style)
	if fit.y < 0.0:
		a += dir * length
		dir = -dir
		fit = Vector2(fit.x + length * fit.y, -fit.y)
		for sign in signs:
			f.signs.append(Vector3(length - sign.y, length - sign.x, sign.z))
		for span in replaced:
			f.replaced.append(Vector2(length - span.y, length - span.x))
	else:
		f.signs = signs
		f.replaced = replaced
	f.frame = Transform3D(Basis(Vector3(dir.x, 0.0, dir.y), Vector3.UP, Vector3(n.x, 0.0, n.y)),
			Vector3(a.x, level, a.y))
	f.length = length
	f.fit = fit
	f.style = style
	f.grid = HouseTypes.facade_grid(style)
	if f.section != null:
		f.grid.x = section.first_floor()
		f.y_scale = section.scales.y
		f.grid.y *= f.y_scale
	f.row = HouseTypes.facade_row(style)
	f.face = face
	f.plaster = plaster
	f.jamb = window_frame(style, f.row)
	f.seed = HouseTypes.position_seed(a + dir * length * 0.5)
	f.house_seed = HouseTypes.position_seed(house_at)
	f.budget = maxi(40, floori(length * (SECTION_TRIANGLES_PER_METRE if sectioned else DETAIL_TRIANGLES_PER_METRE))) - (6 if cornice else 0)
	f.foot = CLEARANCE
	f.course_clear = 2.3
	var samples := ceili(length)
	for i in samples + 1:
		var at := a + dir * (length * i / samples)
		for depth: float in [0.0, 0.55, BALCONY_DEPTH]:
			var p := at + n * (face + depth)
			f.foot = maxf(f.foot, float(ground.call(p.x, p.y)) - level + CLEARANCE)
		if f.section != null:
			var p := at + n * (face + STRIP_DEPTH)
			f.course_clear = maxf(f.course_clear, float(ground.call(p.x, p.y)) - level + 2.3)
	if not low_course and f.top - f.foot < 0.35:
		return f.out
	f.first = ceili(fit.x / f.grid.z - 0.05)
	f.last = floori((fit.x + length * fit.y) / f.grid.z + 0.05)
	f.pitch = f.grid.z / fit.y
	f.window_half = opening_half(f.grid.z, f.row) / fit.y
	f.opening = f.window_half + maxf(float(f.row[7]), 0.15) / fit.y
	var counts := Vector4i.ZERO
	if low_course or plain:
		_plain_front(f)
	elif HouseTypes.decode(style) <= 5:
		counts = _historic_front(f)
	else:
		counts = _block_front(f)
	counts.w = f.triangles()
	f.out["counts"] = counts
	return f.out


## Divide at whole axes so long facades get a feature every few windows. The seed lets the
## stack slide within each section, including on rows that have several identical widths.
static func _sections(f: Front) -> Array[Vector2i]:
	var axes := f.last - f.first
	var count := clampi(roundi(f.length / SECTION_REACH), 1, maxi(1, axes))
	if f.sectioned and f.length <= FacadeSections.MAX_SECTION + 0.01:
		count = 1
	var sections: Array[Vector2i] = []
	for i in count:
		sections.append(Vector2i(f.first + roundi(float(i * axes) / count), f.first + roundi(float((i + 1) * axes) / count)))
	return sections


## Previously flat, untyped fronts gain a real first-floor shadow line. Keep the kit
## light here so the separately painted sections can carry the rest of the visual change.
static func _plain_front(f: Front) -> void:
	_course(f, true)


static func _historic_front(f: Front) -> Vector4i:
	var counts := Vector4i.ZERO
	var occupied: Array[Vector2] = []
	var stacks: Array[Vector2] = []
	var sections := _sections(f)
	# On shallow bends the smaller surveyed planes share one visual frontage.
	# Give their balconies priority over the secondary ledge pieces.
	var prioritize := f.joined_section and f.length >= 9.5
	if not prioritize:
		_course(f)
	for i in sections.size():
		var section := sections[i]
		# On a long frontage, a deep bay and an open balcony read as distinct sections.
		var bay_section := f.length <= 24.0 or posmod(i + floori(f.seed * 2.0), 2) == 0
		if f.house_seed < BAY_SHARE and bay_section:
			var bay := _bay(f, section)
			if bay != Vector2.ZERO:
				occupied.append(bay)
				counts.x += 1
				continue
		var balcony := _historic_stack(f, section)
		if balcony != Vector2.ZERO:
			stacks.append(balcony)
	counts.z = _stacks(f, stacks, false, 0, 1)
	if prioritize:
		_course(f)
	var treatment := fposmod(f.house_seed * 3.73 + 0.21, 1.0)
	# Alternate plaster relief and lintel detail by house, secondary to the first tier.
	if not f.section_cornice and treatment < 0.34:
		var piers: Array[int] = []
		for i in range(1, sections.size()):
			piers.append(sections[i].x)
		if piers.is_empty() and f.last - f.first >= 4:
			piers.append(f.first + 2)
		for pier in piers:
			var x := f.axis(pier)
			var span := Vector2(x - 0.275, x + 0.275)
			var bottom := maxf(f.grid.x + 0.30, f.clear_at(span))
			if f.pitch * 0.5 - f.opening >= 0.305 and not _overlaps(span, occupied) and f.top > bottom + 0.3 \
					and f.spent() + 10 <= f.budget:
				_solid(f, span, bottom, f.top, 0.12, f.plaster.darkened(0.12))
	elif not f.section_cornice and treatment < 0.68:
		_hoods(f, occupied)
	if not f.sectioned and not f.joined_section:
		counts.z += _stacks(f, stacks, false, 1, MAX_TIERS)
	if not f.section_cornice and float(f.row[3]) < 0.01 and f.top - 0.25 >= f.clear_at(Vector2(0.0, f.length)) and f.spent() + 6 <= f.budget:
		_wedge(f, Vector2(0.0, f.length), f.top - 0.25, f.top, 0.25, f.plaster.darkened(0.08))
	return counts


## The main band runs around shopfront height. An actual sign creates a gap only if it
## intersects that band. The remaining sections keep the band level.
static func _course(f: Front, plain := false) -> void:
	var start := CORNER_GAP
	var end := f.length - CORNER_GAP
	var base := f.grid.x if f.section != null else maxf(f.grid.x, f.foot)
	if f.section != null and base < f.course_clear:
		return
	if base + 0.30 > f.course_top:
		return
	var gaps: Array[Vector2] = f.replaced.duplicate()
	for sign in f.signs:
		if base < sign.z + NEON_GAP:
			gaps.append(Vector2(sign.x, sign.y))
	gaps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	for gap in gaps:
		if gap.y <= start or gap.x >= end:
			continue
		if gap.x - start > 0.2:
			_course_piece(f, Vector2(start, gap.x), base, plain)
		start = maxf(start, gap.y)
	if end - start > 0.2:
		_course_piece(f, Vector2(start, end), base, plain)
	elif f.section == null and f.replaced.is_empty() and gaps.size() > 0 and gaps[0].x <= CORNER_GAP and start >= end:
		# A sign spanning a very short front leaves the band above the sign.
		var y := f.clear_at(Vector2(CORNER_GAP, end))
		if y + 0.30 <= f.course_top:
			_course_piece(f, Vector2(CORNER_GAP, end), y, plain)


static func _course_piece(f: Front, span: Vector2, y: float, plain: bool) -> void:
	var remaining := _first_floor_cap(f) - f.spent()
	if remaining < 6:
		return
	if not plain and remaining >= 10:
		f.ledge_savings += 4
	_wedge(f, span, y, y + 0.30, 0.23, f.plaster.darkened(0.16 if plain else 0.12))


## Retain the measured wall's opaque piers at both ends and give the projecting front
## one fewer opening than the fitted wall. Dark side returns, taper and coping read obliquely.
static func _bay(f: Front, section: Vector2i) -> Vector2:
	# Only use whole piers inside the corner setbacks. A narrow section can
	# carry a two-axis bay where a third axis would run into its neighbour.
	var first := maxi(section.x, ceili((f.fit.x + CORNER_GAP * f.fit.y) / f.grid.z))
	var last := mini(section.y, floori((f.fit.x + (f.length - CORNER_GAP) * f.fit.y) / f.grid.z))
	var width := mini(3, last - first)
	if width < 2 or not _bay_pier_clear(f):
		return Vector2.ZERO
	var start := first + roundi((last - first - width) * (0.38 + f.seed * 0.30))
	var span := Vector2(f.axis(start), f.axis(start + width))
	# A sign or a high pavement lifts the bay by whole storeys: its foot never cuts a window.
	var foot := f.grid.x + maxf(0.0, ceilf((f.clear_at(span) - f.grid.x) / f.grid.y - 0.02)) * f.grid.y
	var top := f.top - maxf(0.22, float(f.row[3]) + 0.10)
	var upper := f.grid.x + floorf((top - f.grid.x) / f.grid.y) * f.grid.y
	if upper - foot >= f.grid.y + 0.4:
		top = upper - 0.13
	if top - foot < 2.45:
		return Vector2.ZERO
	var colour := f.plaster.darkened(0.095)
	if f.house_seed >= BAY_SHARE * 0.5 and f.plaster.v <= 0.91:
		colour = Color(f.plaster.r * 1.095, f.plaster.g * 1.095, f.plaster.b * 1.095, f.plaster.a)
	var uv_y := (f.section.grid.x if f.section != null else f.grid.x) + 0.33
	var rows := maxi(1, roundi((top - foot - 0.38) / f.grid.y))
	var uv_h := rows * f.grid.y / f.y_scale - 0.4
	_box(f.out, f.frame, Rect2(span.x, foot + 0.36, span.y - span.x, top - foot - 0.48), f.face, BAY_DEPTH, colour,
			Vector2(f.style, uv_y + uv_h + 1.3), Rect2((start + 31.0) * f.grid.z, uv_y, (width - 1) * f.grid.z, uv_h), 0.27)
	_wedge(f, span, foot, foot + 0.36, BAY_DEPTH, colour.darkened(0.19))
	_solid(f, span, top - 0.12, top, BAY_DEPTH + 0.06, colour.darkened(0.10))
	var sill := foot + 0.36 + (float(f.row[6]) - 0.33) * (top - foot - 0.48) / uv_h
	if f.seed < 0.35 and sill > foot + 0.49:
		# Keep the ledge below the bay pane, including its surround.
		var lip := sill - float(f.row[7]) * (top - foot - 0.48) / uv_h
		if lip > foot + 0.48 and f.spent() + 6 <= f.budget:
			_wedge(f, span, lip - 0.13, lip, BAY_DEPTH + 0.09, colour.darkened(0.16))
	return span


## The window's reveal is inside the opening. The surround and sill extend
## outside it, as can the painted air conditioner on the positive U side.
static func _bay_pier_clear(f: Front) -> bool:
	return f.pitch * 0.5 - f.opening >= BAY_PIER_MARGIN \
			and f.grid.z * 0.5 - f.window_half * f.fit.y >= BAY_AC_REACH_U + 0.01


## Use the opening's own lintel and surround height, including their seeded storey line.
static func _hoods(f: Front, occupied: Array[Vector2]) -> void:
	var under := f.grid.x + (float(f.row[6]) + float(f.row[5]) + float(f.row[7])) * f.y_scale + 0.045
	var height := minf(0.20, f.grid.x + f.grid.y + (float(f.row[6]) - float(f.row[7])) * f.y_scale - under - 0.03)
	if height < 0.08 or under + height > f.top:
		return
	var half := minf(f.pitch * 0.43, f.opening + 0.11)
	var step := 2 if f.house_seed < 0.52 else 1
	for axis in range(f.first + (floori(f.seed * 2.0) if step == 2 else 0), f.last, step):
		var x := f.axis(axis + 0.5)
		var span := Vector2(x - half, x + half)
		if _inside(f, span) and not _overlaps(span, occupied) and under >= f.clear_at(span) and f.spent() + 6 <= f.budget:
			_wedge(f, span, under, under + height, 0.19, f.plaster.darkened(0.16))


static func _block_front(f: Front) -> Vector4i:
	var counts := Vector4i.ZERO
	var doors: Array[int] = []
	var seed := HouseEntrances.axis_seed(f.style)
	for axis in range(f.first, f.last):
		if not HouseEntrances.is_door(axis, seed, f.row):
			continue
		doors.append(axis)
		var span := Vector2(maxf(CORNER_GAP, f.axis(axis)), minf(f.length - CORNER_GAP, f.axis(axis + 1)))
		var bottom := f.clear_at(span)
		if f.section != null:
			bottom = f.grid.x + maxf(0.0, ceilf((bottom - f.grid.x) / f.grid.y)) * f.grid.y
		if span.y - span.x < f.pitch * 0.65 or f.top - bottom < 0.55:
			continue
		var mid_u := (axis + 0.5) * f.grid.z
		var u := Vector2(mid_u, mid_u) + (span * f.fit.y + Vector2.ONE * (f.fit.x - mid_u)) * 1.12
		var v0 := f.section.uv_height(bottom) if f.section != null else bottom
		var v1 := f.section.uv_height(f.top) if f.section != null else f.top
		_box(f.out, f.frame, Rect2(span.x, bottom, span.y - span.x, f.top - bottom), f.face, STRIP_DEPTH,
				f.plaster.darkened(STRIP_TONE), Vector2(f.style, v1), Rect2(u.x, v0, u.y - u.x, v1 - v0))
		counts.y += 1
	var stacks: Array[Vector2] = []
	for section in _sections(f):
		var span := _stack_span(f, section, doors, true)
		var occupied := false
		for door in doors:
			if door >= section.x and door < section.y:
				occupied = true
				break
		if f.house_seed < BLOCK_BALCONY_SHARE and span != Vector2.ZERO:
			stacks.append(span)
		elif not occupied:
			var edge := Vector2(maxf(CORNER_GAP, f.axis(section.x)), minf(f.length - CORNER_GAP, f.axis(section.y)))
			var y := maxf(f.grid.x, f.clear_at(edge))
			if edge.y - edge.x > 0.4 and y + 0.62 < f.top:
				_solid(f, edge, y + 0.10, y + 0.58, 0.25, f.plaster.darkened(0.16))
	if f.house_seed < 0.28:
		var x := f.axis(f.first)
		var end := Vector2(maxf(CORNER_GAP, x), minf(f.length - CORNER_GAP, x + 0.55))
		var y := f.clear_at(end)
		if end.y - end.x > 0.22 and f.pitch * 0.5 - f.opening > 0.58 and y + 0.5 < f.top:
			_solid(f, end, y, f.top, 0.14, f.plaster.lerp(PANEL_TONES[1], 0.40))
	counts.z = _stacks(f, stacks, true, 0, 1)
	return counts


## Shader house_facade(): min(pb.x, pitch * 0.45), or a ribbon that fills the bay.
static func opening_half(pitch: float, row: Array) -> float:
	return lerpf(minf(float(row[4]), pitch * 0.45), pitch * 0.5, float(row[9]))


## house_facade uses the same seed to alternate white and timber casement bars.
static func window_frame(style: float, row: Array) -> Color:
	var wood := float(row[3]) >= 0.5 and fposmod(HouseTypes.facade_seed(style) * 9.7, 1.0) >= 0.72
	return LEAF_FRAME_WOOD if wood else LEAF_FRAME


## A slab contains one whole window or a pair with 35 cm at both outer edges.
## Return an empty span when the slab would enter the next window or stair bay.
static func balcony_span(center: float, pitch: float, half: float, count: int) -> Vector2:
	var reach := clampf(half + 0.20, 0.85, 1.0) if count == 1 else pitch * 0.5 + half + END_MARGIN
	var next := pitch * (count + 1) * 0.5 - half
	if reach + 0.001 < half or reach > next + 0.001 or (count == 2 and reach > pitch):
		return Vector2.ZERO
	return Vector2(center - reach, center + reach)


static func _historic_stack(f: Front, section: Vector2i) -> Vector2:
	return _stack_span(f, section, [], f.length >= WIDE_BALCONY_FRONT)


## The shader's opening is centered at axis + 0.5. Center a double slab
## between two adjacent openings and extend it beyond both frames.
static func _stack_span(f: Front, section: Vector2i, stairs: Array[int], prefer_pair := false) -> Vector2:
	var winner := Vector2.ZERO
	var best := INF
	var focus := lerpf(section.x, section.y, 0.27 + fposmod(f.seed + section.x * 0.29, 1.0) * 0.46)
	var seed := HouseEntrances.axis_seed(f.style)
	var half := f.window_half + float(f.row[7]) / f.fit.y
	for axis in range(section.x, section.y):
		if axis in stairs:
			continue
		for count in range(1, 3 if prefer_pair else 2):
			if axis + count > section.y or (count == 2 and axis + 1 in stairs):
				continue
			var center := axis + count * 0.5
			var span := balcony_span(f.axis(center), f.pitch, half, count)
			if span == Vector2.ZERO or span.x < f.axis(section.x) - 0.001 or span.y > f.axis(section.y) + 0.001 or not _inside(f, span):
				continue
			var door := HouseEntrances.is_door(axis, seed, f.row) or (count == 2 and HouseEntrances.is_door(axis + 1, seed, f.row))
			var score := absf(center - focus) + (0.0 if count == 2 else 2.5) \
					+ (0.0 if door else 0.6) + 6.0 * maxf(0.0, f.clear_at(span) - f.foot)
			if score < best:
				winner = span
				best = score
	return winner


## Place the slab below the true sill. A stair canopy or sign can lift it a
## little; stop before it would leave too little room for the glazed extension.
static func _stacks(f: Front, spans: Array[Vector2], block: bool, from := 0, to := MAX_TIERS) -> int:
	var made := 0
	var sill_first := f.grid.x + float(f.row[6]) * f.y_scale
	var first := maxf(f.grid.x + 0.39, sill_first - 0.50)
	var solid := block or f.house_seed < 0.50
	for tier in range(from, to):
		for i in spans.size():
			var span := spans[i]
			var clear := f.clear_at(span)
			var sill := sill_first + tier * f.grid.y
			var y := maxf(first + tier * f.grid.y, clear + SLAB_H)
			if y > sill - 0.08 or y + RAIL_HEIGHT > f.top - 0.10:
				continue
			var leaves := PackedFloat32Array()
			var start := floori((f.fit.x + span.x * f.fit.y) / f.grid.z)
			var end := floori((f.fit.x + span.y * f.fit.y) / f.grid.z)
			for axis in range(start, end + 1):
				var x := f.axis(axis + 0.5)
				if x - f.window_half >= span.x and x + f.window_half <= span.y:
					leaves.append(x)
			if leaves.is_empty() or leaves.size() > 2:
				continue
			var cost := _balcony_cost(solid, leaves.size())
			if f.spent() + cost > (_first_floor_cap(f) if tier == 0 else f.budget):
				continue
			_balcony(f, span, y, clear, solid, block, leaves, f.window_half, sill)
			made += 1
	return made


static func _first_floor_cap(f: Front) -> int:
	return maxi(48, floori(f.length * TRIS_PER_METRE) + 4)


static func _inside(f: Front, span: Vector2) -> bool:
	return span.x >= CORNER_GAP and span.y <= f.length - CORNER_GAP


static func _overlaps(span: Vector2, spans: Array[Vector2]) -> bool:
	for other in spans:
		if span.x < other.y and span.y > other.x:
			return true
	return false


static func _solid(f: Front, span: Vector2, bottom: float, top: float, depth: float, colour: Color) -> void:
	_box(f.out, f.frame, Rect2(span.x, bottom, span.y - span.x, top - bottom), f.face, depth, colour)


## A closed triangular profile. On corbels the bottom starts at the wall and the ledge
## reaches its full depth at the top. The same profile gives each hood small returned ends.
static func _wedge(f: Front, span: Vector2, bottom: float, top: float, depth: float, colour: Color, cap := true) -> void:
	var a := Vector3(span.x, top, f.face - EMBED)
	var b := Vector3(span.y, top, a.z)
	var c := Vector3(span.y, top, f.face + depth)
	var d := Vector3(span.x, top, c.z)
	var fall := Vector3.DOWN * (top - bottom)
	if cap:
		_quad(f.out, f.frame, a, b, c, d, Vector3.UP, colour.lightened(0.04))
	_quad(f.out, f.frame, a + fall, b + fall, c, d, Vector3.DOWN, colour)
	_tri(f.out, f.frame, a, d, a + fall, Vector3.LEFT, colour.darkened(0.12))
	_tri(f.out, f.frame, b, c, b + fall, Vector3.RIGHT, colour.darkened(0.12))


## Slab and brackets, the guard on three edges, and three quads per glazed leaf.
static func _balcony_cost(solid: bool, leaves: int) -> int:
	return (26 if solid else (42 if leaves == 1 else 46)) + leaves * 6


## The visible edge of the slab is pale stone. The same three-sided rail can
## carry a solid panel or bars, with each return supported down to the slab.
static func _balcony(f: Front, span: Vector2, y: float, clear: float, solid: bool, block: bool,
		leaves: PackedFloat32Array, half: float, sill: float) -> void:
	if leaves.is_empty() or leaves.size() > 2:
		return
	var depth := BALCONY_DEPTH if block else 1.02
	var a := Vector3(span.x, y, f.face + depth)
	var b := Vector3(span.y, y, a.z)
	var back := Vector3.FORWARD * (depth + EMBED)
	var foot := Vector3.DOWN * SLAB_H
	var light := Color(minf(f.plaster.r * 1.14, 1.0), minf(f.plaster.g * 1.14, 1.0), minf(f.plaster.b * 1.14, 1.0), f.plaster.a)
	var dark := f.plaster.darkened(0.30)
	_quad(f.out, f.frame, a, b, b + back, a + back, Vector3.UP, light)
	_quad(f.out, f.frame, a + foot, b + foot, b + back + foot, a + back + foot, Vector3.DOWN, dark)
	_quad(f.out, f.frame, a + foot, b + foot, b, a, Vector3.BACK, light)
	_quad(f.out, f.frame, a + back + foot, a + foot, a, a + back, Vector3.LEFT, light)
	_quad(f.out, f.frame, b + foot, b + back + foot, b + back, b, Vector3.RIGHT, light)
	var rear := Vector3.FORWARD * (depth - 0.04)
	var panel := Color(minf(f.plaster.r * 1.12, 1.0), minf(f.plaster.g * 1.12, 1.0), minf(f.plaster.b * 1.12, 1.0), f.plaster.a)
	if f.house_seed < 0.10:
		panel = Color("#59604e") if f.house_seed < 0.05 else Color("#68594d")
	# Leave the top of the added glazing visible below the original window sill.
	var panel_h := minf(PARAPET_HEIGHT, (sill - y) * 0.75) if solid else 0.0
	_guard(f, a, b, Vector3.BACK, panel, panel_h, 4 if leaves.size() == 1 else 6)
	_guard(f, a + rear, a, Vector3.LEFT, panel.darkened(0.09), panel_h, 2)
	_guard(f, b, b + rear, Vector3.RIGHT, panel.darkened(0.09), panel_h, 2)
	var low := maxf(y - 0.46, clear)
	if y - low > SLAB_H + 0.025:
		for offset: float in [0.15, 0.85]:
			var x := lerpf(span.x, span.y, offset)
			var p := Vector3(x, low, f.face - EMBED)
			var q := Vector3(x - 0.09, y - SLAB_H, f.face + depth * 0.62)
			var r := Vector3(x + 0.09, q.y, q.z)
			var back_top := Vector3(x, q.y, p.z)
			_tri(f.out, f.frame, p, q, back_top, Vector3.LEFT, dark)
			_tri(f.out, f.frame, p, r, back_top, Vector3.RIGHT, dark)
	for x in leaves:
		_door_leaf(f, x, half, y, sill)


static func _guard(f: Front, a: Vector3, b: Vector3, n: Vector3, panel: Color, panel_h: float, bars: int) -> void:
	if panel_h > 0.0:
		_guard_strip(f, a, b, panel_h, panel_h + minf(PARAPET_RAIL_H, panel_h * 0.2), n, RAIL)
		_guard_strip(f, a, b, 0.0, panel_h, n, panel)
		return
	_guard_strip(f, a, b, RAIL_HEIGHT - HANDRAIL_H, RAIL_HEIGHT, n, RAIL)
	_guard_strip(f, a, b, BOTTOM_RAIL_Y, BOTTOM_RAIL_Y + BOTTOM_RAIL_H, n, RAIL)
	var half := (b - a).normalized() * (BAR_WIDTH * 0.5)
	for i in bars:
		var p := a.lerp(b, float(i + 1) / (bars + 1))
		_guard_strip(f, p - half, p + half, BOTTOM_RAIL_Y + BOTTOM_RAIL_H, RAIL_HEIGHT - HANDRAIL_H, n, RAIL)


static func _guard_strip(f: Front, a: Vector3, b: Vector3, low: float, high: float, n: Vector3, tint: Color) -> void:
	var up := Vector3.UP * high
	var down := Vector3.UP * low
	_quad(f.out, f.frame, a + down, b + down, b + up, a + up, n, tint)


## Continue the existing pane down to the slab. Three flat quads put the glass
## and jambs 2 cm in front of the plaster without touching the drawn window.
static func _door_leaf(f: Front, x: float, half: float, y: float, sill: float) -> void:
	var a := Vector3(x - half, y, f.face + 0.02)
	var b := Vector3(x + half, y, a.z)
	var jamb := Vector3.RIGHT * 0.05
	var height := sill - y
	_guard_strip(f, a, a + jamb, 0.0, height, Vector3.BACK, f.jamb)
	_guard_strip(f, a + jamb, b - jamb, 0.0, height, Vector3.BACK, LEAF_GLASS)
	_guard_strip(f, b - jamb, b, 0.0, height, Vector3.BACK, f.jamb)


## Measured photo walls have their own physical pitch and sill, so pass those
## coordinates to the same rail and slab builder without re-fitting the facade.
static func measured_balcony(a: Vector2, dir: Vector2, n: Vector2, span: Vector2, y: float, clear: float,
		leaves: PackedFloat32Array, half: float, sill: float, paint: Color, house_seed: float, jamb := LEAF_FRAME) -> Dictionary:
	var f := Front.new()
	f.frame = Transform3D(Basis(Vector3(dir.x, 0.0, dir.y), Vector3.UP, Vector3(n.x, 0.0, n.y)),
			Vector3(a.x, 0.0, a.y))
	f.face = 0.30
	f.plaster = paint
	f.jamb = jamb
	f.house_seed = house_seed
	_balcony(f, span, y, clear, house_seed < 0.50, false, leaves, half, sill)
	return f.out


## A closed profile rises into the measured roof edge behind the street-facing lip.
## Vary the visible courses below that edge, inside the depth and height of the eave.
static func section_cornice(a: Vector2, dir: Vector2, n: Vector2, length: float, eave: float, face: float,
		paint: Color, variant: int, block: bool, bend: float, rise: Vector2, insets: Vector2) -> Dictionary:
	var out := {"pos": [], "nrm": [], "col": [], "uv": [], "uv2": []}
	var frame := Transform3D(Basis(Vector3(dir.x, 0.0, dir.y), Vector3.UP, Vector3(n.x, 0.0, n.y)),
			Vector3(a.x, 0.0, a.y))
	face -= bend * 0.5
	var back := face - bend * 0.5 - 0.025
	var profile := PackedVector2Array()
	var tint := paint.lerp(Color("#d9d2c0"), 0.38)
	if block:
		var drop := 0.035 + variant * 0.013
		profile.append_array([Vector2(back, -drop - 0.12), Vector2(face + 0.17, -drop - 0.12),
				Vector2(face + 0.17, -drop), Vector2(back, -0.01)])
	else:
		var depth: float = [0.28, 0.40, 0.53, 0.40][variant]
		depth = clampf(depth, 0.25 + bend * 0.5, 0.55 - bend * 0.5)
		var height: float = [0.34, 0.53, 0.75, 0.75][variant]
		var drop: float = [0.05, 0.18, 0.34, 0.43][variant]
		profile.append_array([Vector2(back, -height), Vector2(face + depth * 0.48, -height),
				Vector2(face + depth * 0.48, -height + 0.11)])
		if variant == 2:
			profile.append_array([Vector2(face + depth * 0.76, -height + 0.11),
					Vector2(face + depth * 0.76, -height + 0.22)])
		profile.append_array([Vector2(face + depth, -height + (0.22 if variant == 2 else 0.11)), Vector2(face + depth, -drop)])
		if variant == 3:
			# A low, recessed parapet behind the top course, capped at the roof edge.
			profile.append_array([Vector2(face + 0.09, -drop), Vector2(face + 0.09, -0.065)])
		profile.append(Vector2(back, -0.01))
	var start := insets.x
	var end := length - insets.y
	var y0 := eave + rise.x
	var y1 := eave + rise.y
	for i in profile.size():
		var p := profile[i]
		var q := profile[(i + 1) % profile.size()]
		var normal := Vector3(0.0, p.x - q.x, q.y - p.y).normalized()
		var colour := tint.darkened(0.20) if normal.y < -0.5 else tint
		_quad(out, frame, Vector3(start, y0 + p.y, p.x), Vector3(end, y1 + p.y, p.x),
				Vector3(end, y1 + q.y, q.x), Vector3(start, y0 + q.y, q.x), normal, colour)
	var cap := Geometry2D.triangulate_polygon(profile)
	for i in range(0, cap.size(), 3):
		var p := profile[cap[i]]
		var q := profile[cap[i + 1]]
		var r := profile[cap[i + 2]]
		_tri(out, frame, Vector3(start, y0 + p.y, p.x), Vector3(start, y0 + q.y, q.x),
				Vector3(start, y0 + r.y, r.x), Vector3.LEFT, tint.darkened(0.10))
		_tri(out, frame, Vector3(end, y1 + p.y, p.x), Vector3(end, y1 + q.y, q.x),
				Vector3(end, y1 + r.y, r.x), Vector3.RIGHT, tint.darkened(0.10))
	return out


## Use the lighter plaster as the value reference for the cool zinc finish.
static func joint(at: Vector2, dir: Vector2, n: Vector2, bottom: float, top: float, face: float,
		paint: Color, neighbour := Color.TRANSPARENT) -> Dictionary:
	var out := {"pos": [], "nrm": [], "uv": [], "uv2": [], "col": []}
	if top - bottom < 0.75:
		return out
	var value := 0.75 * maxf(paint.v, neighbour.v if neighbour.a > 0.0 else 0.0)
	var tint := Color(value * 0.94, value * 0.975, value)
	var frame := Transform3D(Basis(Vector3(dir.x, 0.0, dir.y), Vector3.UP, Vector3(n.x, 0.0, n.y)),
			Vector3(at.x, bottom, at.y))
	var a := Vector3(-PIPE_WIDTH * 0.5, 0.0, face + PIPE_DEPTH)
	var b := Vector3(PIPE_WIDTH * 0.5, 0.0, a.z)
	var back := Vector3.FORWARD * (PIPE_DEPTH + EMBED)
	var up := Vector3.UP * (top - bottom)
	_quad(out, frame, a, b, b + up, a + up, Vector3.BACK, tint)
	_quad(out, frame, a + back, a, a + up, a + up + back, Vector3.LEFT, tint.darkened(0.08))
	_quad(out, frame, b, b + back, b + up + back, b + up, Vector3.RIGHT, tint.darkened(0.08))
	return out


## Open-backed solid, with separate UVs for its forward face and plain dress on all returns.
static func _box(out: Dictionary, frame: Transform3D, rect: Rect2, face: float, depth: float, colour: Color,
		style := SOLID_STYLE, uv := Rect2(SOLID_UV, Vector2.ZERO), shade := 0.18) -> void:
	var a := Vector3(rect.position.x, rect.position.y, face + depth)
	var b := Vector3(rect.end.x, a.y, a.z)
	var c := Vector3(b.x, rect.end.y, a.z)
	var d := Vector3(a.x, c.y, a.z)
	var back := Vector3(0.0, 0.0, -depth - EMBED)
	_quad(out, frame, a, b, c, d, Vector3.BACK, colour, style, uv)
	_quad(out, frame, a + back, a, d, d + back, Vector3.LEFT, colour.darkened(shade))
	_quad(out, frame, b, b + back, c + back, c, Vector3.RIGHT, colour.darkened(shade))
	_quad(out, frame, d, c, c + back, d + back, Vector3.UP, colour.lightened(0.04))
	_quad(out, frame, a + back, b + back, b, a, Vector3.DOWN, colour.darkened(0.14))


static func _quad(out: Dictionary, frame: Transform3D, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3,
		colour: Color, style := SOLID_STYLE, uv := Rect2(SOLID_UV, Vector2.ZERO)) -> void:
	var uv_b := Vector2(uv.end.x, uv.position.y)
	var uv_d := Vector2(uv.position.x, uv.end.y)
	_tri(out, frame, a, b, c, normal, colour, style, uv.position, uv_b, uv.end)
	_tri(out, frame, a, c, d, normal, colour, style, uv.position, uv.end, uv_d)


## Godot culls counterclockwise faces. Keep UVs with their vertices when the frame flips winding.
static func _tri(out: Dictionary, frame: Transform3D, a: Vector3, b: Vector3, c: Vector3, outward: Vector3, colour: Color,
		style := SOLID_STYLE, ua := SOLID_UV, ub := SOLID_UV, uc := SOLID_UV) -> void:
	var p := frame * a
	var q := frame * b
	var r := frame * c
	var n := (r - p).cross(q - p).normalized()
	if n.dot(frame.basis * outward) < 0.0:
		(out["pos"] as Array).append_array([p, r, q])
		(out["uv"] as Array).append_array([ua, uc, ub])
		n = -n
	else:
		(out["pos"] as Array).append_array([p, q, r])
		(out["uv"] as Array).append_array([ua, ub, uc])
	(out["nrm"] as Array).append_array([n, n, n])
	(out["col"] as Array).append_array([colour, colour, colour])
	(out["uv2"] as Array).append_array([style, style, style])
