class_name FacadeSections
extends RefCounted
## Plans street sections in metres along a joined wall. Clips the existing mesh so a change
## of plaster or window rhythm costs no overlapping wall pixels.

const MIN_STRETCH := 22.0
const MIN_PANEL_STRETCH := 15.0
const MIN_PANEL_FIELD := 6.5
const PANEL_CONTRAST := 0.18
const PANEL_PLASTERS := [
	[Color("#e3ded0"), Color("#a18759"), Color("#bdafa0")],
	[Color("#d0d7c4"), Color("#818b8c"), Color("#a7b19a")],
	[Color("#e1cbb0"), Color("#9b6863"), Color("#b7a493")],
]
const MIN_SECTION := 11.0
const MAX_SECTION := 20.0
const LOW_HEIGHT := 8.0
const MIN_HEIGHT := 2.7
const MIN_DETAIL_LENGTH := 6.0
const MAX_DETAIL_BEND := 0.28
const MIN_PITCH_CHANGE := 0.12
## Reserved alpha on fitted upper walls with positive UV2.y. Ground-floor trade tags
## use negative UV2.y. The normal wall shader only uses this alpha as an opacity class.
const WINDOW_PREVIEW_ALPHA := 224.0 / 255.0
const WINDOW_PREVIEW_RADIUS := 145.0
const WINDOW_PREVIEW_STREETS := [Vector2(-448.2, 969.4), Vector2(814.9, -1935.0),
		Vector2(-261.0, 1700.0), Vector2(1523.9, -2292.9), Vector2(-2602.5, -990.1),
		Vector2(-868.0, 1113.0), Vector2(-623.1, 842.4), Vector2(-617.9, 1082.5)]
const MUTED_PLASTERS := [
	Color("#c4ac8a"), Color("#ba995e"), Color("#b88c84"),
	Color("#a0aa94"), Color("#9daab5"), Color("#e6dfd0"),
]


class Section:
	var span: Vector2
	var fit: Vector2
	var style: float
	var paint: Color
	var grid := Vector3.ZERO
	var scales := Vector2.ONE
	var origin := 0.0
	var cap := INF
	var eave := 0.0
	var backed_eave := true
	var window_preview := false

	func _init(span_: Vector2, fit_: Vector2, style_: float, paint_: Color) -> void:
		span = span_
		fit = fit_
		style = style_
		paint = paint_

	func first_floor() -> float:
		return origin + grid.x * scales.x

	## Pin the pavement at zero, and fit the upper floors independently of the ground floor.
	func uv_height(y: float) -> float:
		var floor_y := first_floor()
		return (y - origin) / scales.x if y <= floor_y else grid.x + (y - floor_y) / scales.y

	func wall_height(v: float) -> float:
		return origin + v * scales.x if v <= grid.x else first_floor() + (v - grid.x) * scales.y

	## Return the entrance mesh to this house's physical floor heights.
	func fit_mesh(out: Dictionary, level: float) -> void:
		var pos: Array = out["pos"]
		var normals: Array = out["nrm"]
		for i in range(0, pos.size(), 3):
			for k in range(i, i + 3):
				var p: Vector3 = pos[k]
				p.y = level + wall_height(p.y - level)
				pos[k] = p
			var a: Vector3 = pos[i]
			var b: Vector3 = pos[i + 1]
			var c: Vector3 = pos[i + 2]
			var n := (c - a).cross(b - a).normalized()
			for k in range(i, i + 3):
				normals[k] = n

	func fit_height(floor_y: float, eave_y: float, headroom: float, raised: bool) -> void:
		grid = HouseTypes.facade_grid(style)
		eave = eave_y
		if raised:
			# A wall over a podium begins in the plaster just above the ground-floor row.
			origin = floor_y - grid.x
		else:
			scales.x = floor_y / grid.x
			if eave_y < 1.7:
				# A low strip has room for a plinth only.
				scales.x = maxf(0.05, eave_y) / 0.60
				cap = eave_y
				return
		var room := maxf(0.0, eave_y - floor_y - headroom)
		var last_storey := grid.y + 0.10
		if HouseTypes.decode(style) == HouseTypes.LOW_HOUSE:
			# The low row has no loggias. End after the last full window when
			# a short upper floor fits under the eave.
			var row := HouseTypes.facade_row(style)
			last_storey = float(row[5]) + float(row[6]) + float(row[7]) + 0.13
		var rows := maxi(0, floori((room / 0.75 - last_storey) / grid.y) + 1)
		rows = mini(rows, maxi(1, roundi(room / grid.y)))
		if rows > 0:
			var end := (rows - 1) * grid.y + last_storey
			scales.y = minf(room / end, 1.27)
			cap = floor_y + end * scales.y
		else:
			cap = floor_y + minf(0.10, room)


static func is_block(style: float) -> bool:
	return HouseTypes.decode(HouseTypes.typed_style(style)) in [6, 7, 8, 9, 10]


static func is_ordinary(style: float) -> bool:
	return HouseTypes.decode(HouseTypes.typed_style(style)) in [1, 2, 3, 5, HouseTypes.LOW_HOUSE]


## The source type is evidence about this building. Other rows come from the zone's
## mix within the same era, and still need to fit the surveyed ground storey.
static func house_style(source: float, zone: int, height: float, floor_y: float, place: float, previous: float) -> float:
	if height < LOW_HEIGHT and is_ordinary(source):
		return HouseTypes.encode(HouseTypes.LOW_HOUSE, place)
	var base := HouseTypes.decode(HouseTypes.typed_style(source))
	var data := HouseTypes.data()
	var types: Dictionary = data["types"]
	var family: String = types[str(base)]["family"]
	var mix: Dictionary = data["default_mix"] if zone < 0 else data["zones"][zone]["mix"]
	var local_types := mix.keys()
	# Outside mapped zones, the plainer interwar and uninsulated panel rows
	# are compatible with the default pre-war plaster and refurbished blocks.
	if zone < 0 and base in [1, 3, 8, 9]:
		local_types.append("3" if family == "prewar" else "8")
	var candidates: Array[int] = [base]
	for key in local_types:
		var type := int(key)
		if type == base or not (type in [1, 2, 3, 5, 6, 7, 8, 9, 10]) or types[key]["family"] != family:
			continue
		var natural := HouseTypes.facade_grid(HouseTypes.encode(type, place)).x
		if floor_y >= natural * 0.78 and floor_y <= natural * 1.29:
			candidates.append(type)
	var last := HouseTypes.decode(previous)
	if candidates.size() > 1:
		candidates.erase(last)
	var type := candidates[mini(floori(place * candidates.size()), candidates.size() - 1)]
	var style := HouseTypes.encode(type, place)
	if is_equal_approx(style, previous):
		style = HouseTypes.encode(type, fposmod(place + 0.37, 1.0))
	return style


## Keep both edges between complete axes, even if the preferred pitch has to give.
static func whole_fit(length: float, bay: float, place: float, previous_pitch: float) -> Vector2:
	var count := maxi(1, roundi(length / bay))
	var pitch := length / count
	if absf(pitch - previous_pitch) < MIN_PITCH_CHANGE:
		var other := count + 1 if pitch >= previous_pitch or count == 1 else count - 1
		var alternate := length / other
		if absf(alternate - previous_pitch) >= MIN_PITCH_CHANGE and alternate >= bay * 0.67 and alternate <= bay * 1.39:
			count = other
		elif count > 1:
			other = 2 * count - other
			alternate = length / other
			if absf(alternate - previous_pitch) >= MIN_PITCH_CHANGE and alternate >= bay * 0.67 and alternate <= bay * 1.39:
				count = other
	return Vector2(float(floori(place * 101.0) + 1) * bay, count * bay / length)


class WallVertex:
	var pos: Vector3
	var normal: Vector3
	var uv: Vector2
	var uv2: Vector2
	var col: Color
	var along: float

	func _init(p: Vector3, n: Vector3, u: Vector2, u2: Vector2, paint: Color, s: float) -> void:
		pos = p
		normal = n
		uv = u
		uv2 = u2
		col = paint
		along = s


static func place_seed(at: Vector2) -> float:
	var key := Vector2i(roundi(at.x * 10.0), roundi(at.y * 10.0))
	return float(hash(key) & 0xffff) / 65536.0


## Enrol whole fitted sections so a preview boundary can never cut one window in half.
static func window_preview_at(style: float, at: Vector2) -> bool:
	if HouseTypes.decode(style) not in [1, 2, 5, 6, 7, 8, 9, 10]:
		return false
	for street: Vector2 in WINDOW_PREVIEW_STREETS:
		if at.distance_squared_to(street) <= WINDOW_PREVIEW_RADIUS * WINDOW_PREVIEW_RADIUS:
			return true
	return false


static func full(length: float, fit: Vector2, style: float, paint: Color) -> Section:
	return Section.new(Vector2(0.0, length), fit, style, paint)


static func fitted(span: Vector2, fit: Vector2, style: float, paint: Color, floor_y: float, eave: float, raised: bool) -> Section:
	var section := Section.new(span, fit, style, paint)
	section.fit_height(floor_y, eave, 0.24 if is_block(style) else 0.84, raised)
	return section


static func vertex(pos: Vector3, n: Vector3, uv: Vector2, uv2: Vector2, colour: Color, along: float) -> WallVertex:
	return WallVertex.new(pos, n, uv, uv2, colour, along)


## Snap plausible cuts to the existing piers, preferring a mapped boundary close to the
## target. Near the minimum frontage, a fresh boundary is preferable to a tiny end section.
static func minimum_stretch(style: float) -> float:
	return MIN_PANEL_STRETCH if is_block(style) else MIN_STRETCH


static func boundaries(length: float, fit: Vector2, style: float, at: Vector2, hints: PackedFloat32Array,
		reserved: Array[Vector2] = []) -> PackedFloat32Array:
	var cuts := PackedFloat32Array([0.0])
	var grid := HouseTypes.facade_grid(style)
	if length <= minimum_stretch(style) or grid.z <= 0.0 or fit.y <= 0.0:
		cuts.append(length)
		return cuts
	if not is_block(style):
		var count := clampi(roundi(length / 15.5), ceili(length / MAX_SECTION), floori(length / MIN_SECTION))
		for i in range(1, count):
			var lo := maxf(cuts[-1] + MIN_SECTION, length - (count - i) * MAX_SECTION)
			var hi := minf(cuts[-1] + MAX_SECTION, length - (count - i) * MIN_SECTION)
			var target := length * i / count + 4.6 * (place_seed(at + Vector2(i * 13.1, i * 8.5)) - 0.5)
			if lo <= hi:
				target = clampf(target, lo, hi)
			var picked := target if _cut_clear(target, reserved) else INF
			var best := INF
			for axis in range(ceili((fit.x + lo * fit.y) / grid.z), floori((fit.x + hi * fit.y) / grid.z) + 1):
				var x := (axis * grid.z - fit.x) / fit.y
				if not _cut_clear(x, reserved):
					continue
				var score := absf(x - target)
				for hint in hints:
					if absf(hint - target) <= 3.25 and absf(hint - x) <= 1.7:
						score = minf(score, absf(hint - x) - 2.0)
				if score < best:
					picked = x
					best = score
			if best == INF and not reserved.is_empty():
				# A placed shop may need a longer section. Search its nearby piers without
				# leaving a sliver at the next planned boundary.
				var safe_left := cuts[-1] + 7.0
				var safe_right := length * (i + 1) / count - 7.0
				picked = INF
				for axis in range(ceili((fit.x + safe_left * fit.y) / grid.z), floori((fit.x + safe_right * fit.y) / grid.z) + 1):
					var x := (axis * grid.z - fit.x) / fit.y
					if _cut_clear(x, reserved) and absf(x - target) < best:
						picked = x
						best = absf(x - target)
			if picked != INF and picked > cuts[-1] + 0.01:
				cuts.append(picked)
	else:
		# The original stairwell piers give us plausible positions for the new sections.
		var row := HouseTypes.facade_row(style)
		var door_seed := HouseEntrances.axis_seed(style)
		var first := ceili(fit.x / grid.z)
		var last := floori((fit.x + length * fit.y) / grid.z)
		for axis in range(first + 1, last):
			var x := (axis * grid.z - fit.x) / fit.y
			if x - cuts[-1] >= MIN_PANEL_FIELD and length - x >= MIN_PANEL_FIELD and HouseEntrances.is_door(axis, door_seed, row) \
					and _cut_clear(x, reserved):
				cuts.append(x)
		if cuts.size() == 1:
			var x := (roundf((fit.x + length * fit.y * 0.5) / grid.z) * grid.z - fit.x) / fit.y
			if x >= MIN_PANEL_FIELD and length - x >= MIN_PANEL_FIELD and _cut_clear(x, reserved):
				cuts.append(x)
	cuts.append(length)
	return cuts


static func _cut_clear(x: float, reserved: Array[Vector2]) -> bool:
	for span in reserved:
		if x > span.x and x < span.y:
			return false
	return true


## Cycle among muted plaster families. A mapped colour anchors the first section; the
## others stay within its value range, with a slight warm or cool shift where needed.
static func paint_for(style: float, base: Color, mapped: bool, i: int, place: float, previous: Color) -> Color:
	var type := HouseTypes.decode(style)
	if type in [6, 7, 8, 9, 10]:
		return panel_paint(base, mapped, i, place)
	if mapped:
		if i == 0:
			return base
		var light := previous.v < base.v - 0.0001
		var value := minf(base.v * (1.12 if light else 0.88), 1.0)
		var hue := fposmod(base.h + (0.055 if light else -0.055), 1.0)
		if base.s < 0.12:
			hue = base.h if light and base.s > 0.01 else (0.57 if light else 0.08)
		return Color.from_hsv(hue, clampf(base.s + (0.04 if light else -0.035), 0.07, 1.0), value, base.a)
	var palette := HouseTypes.wall(type, place)
	var start := floori(place * MUTED_PLASTERS.size())
	for offset in MUTED_PLASTERS.size():
		var family: Color = MUTED_PLASTERS[(start + offset) % MUTED_PLASTERS.size()]
		var candidate := family.lerp(palette if palette.a > 0.0 else base, 0.12)
		if distinct(candidate, previous):
			return candidate
	return MUTED_PLASTERS[-1] if previous.v < 0.75 else MUTED_PLASTERS[3]


## A block uses one two- or three-colour schedule. For a mapped paint, keep
## that colour and use a second muted hue chosen for contrast with it.
static func panel_paint(base: Color, mapped: bool, i: int, place: float) -> Color:
	var scheme: Array = PANEL_PLASTERS[floori(place * PANEL_PLASTERS.size())]
	if mapped:
		if i % 2 == 0:
			return base
		var accent: Color = scheme[1]
		var value := base.v * (1.0 - PANEL_CONTRAST)
		if base.v < 0.55:
			value = base.v + PANEL_CONTRAST
		return Color.from_hsv(accent.h, accent.s, value, base.a)
	var index := posmod(i + floori(place * 6.0), 2 if place < 0.65 else 3)
	return scheme[index]


static func distinct(a: Color, b: Color) -> bool:
	if b.a == 0.0 or absf(a.v - b.v) >= 0.13 * maxf(a.v, b.v) - 0.00001:
		return true
	var hue := absf(fposmod(a.h - b.h + 0.5, 1.0) - 0.5)
	return a.s >= 0.12 and b.s >= 0.12 and hue >= 0.09


## Split the two polygons at the same interpolated vertex. Order every edge from its low
## s endpoint before interpolation, even on the next triangle whose winding reverses it.
static func pieces(tri: Array, sections: Array, base: Color, shop_band := -INF) -> Array[Array]:
	var out: Array[Array] = []
	var right := tri
	for i in sections.size():
		var section: Section = sections[i]
		var left: Array = []
		if i + 1 == sections.size():
			left = right
		else:
			var rest: Array[WallVertex] = []
			_split(right, section.span.y, false, left, rest)
			right = rest
		if shop_band > 0.0:
			var base_polygon: Array[WallVertex] = []
			var above: Array[WallVertex] = []
			_split(left, shop_band, true, base_polygon, above)
			left = above
			for j in range(1, base_polygon.size() - 1):
				if not _has_area(base_polygon[0], base_polygon[j], base_polygon[j + 1]):
					continue
				for corner: WallVertex in [base_polygon[0], base_polygon[j], base_polygon[j + 1]]:
					out.append([corner.pos, corner.normal, corner.col, corner.uv, corner.uv2])
		if section.grid.x > 0.0:
			var ground: Array[WallVertex] = []
			var upper: Array[WallVertex] = []
			_split(left, section.first_floor(), true, ground, upper)
			_append_polygon(out, ground, section, base)
			var floors: Array[WallVertex] = []
			var attic: Array[WallVertex] = []
			_split(upper, section.cap, true, floors, attic)
			_append_polygon(out, floors, section, base, section.window_preview)
			_append_polygon(out, attic, section, base, section.window_preview)
		else:
			_append_polygon(out, left, section, base)
	return out


static func _append_polygon(out: Array[Array], poly: Array, section: Section, base: Color, window_preview := false) -> void:
	for j in range(1, poly.size() - 1):
		if not _has_area(poly[0], poly[j], poly[j + 1]):
			continue
		for corner: WallVertex in [poly[0], poly[j], poly[j + 1]]:
			var shade := clampf(corner.col.v / maxf(base.v, 0.001), 0.0, 1.0)
			var alpha := WINDOW_PREVIEW_ALPHA if window_preview else corner.col.a
			var tint := Color(section.paint.r * shade, section.paint.g * shade, section.paint.b * shade, alpha)
			var u := section.fit.x + (corner.along - section.span.x) * section.fit.y
			var v := corner.uv.y
			var top := corner.uv2.y
			if section.grid.x > 0.0:
				v = section.uv_height(minf(v, section.cap))
				top = section.uv_height(section.eave)
			out.append([corner.pos, corner.normal, tint, Vector2(u, v), Vector2(section.style, top)])


static func _has_area(a: WallVertex, b: WallVertex, c: WallVertex) -> bool:
	return (b.pos - a.pos).cross(c.pos - a.pos).length_squared() > 0.0000000001


## Both sides reuse the intersection. Order the input edge by the cut coordinate
## so a reversed edge in the next triangle produces the same vertex.
static func _split(poly: Array, cut: float, vertical: bool, left: Array, right: Array) -> void:
	for j in poly.size():
		var a: WallVertex = poly[j]
		var b: WallVertex = poly[(j + 1) % poly.size()]
		var start := a.uv.y if vertical else a.along
		var end := b.uv.y if vertical else b.along
		if start <= cut:
			left.append(a)
		if start >= cut:
			right.append(a)
		if start < cut and end > cut or start > cut and end < cut:
			var seam := _seam(a, b, cut, start, end, vertical) if start < end else _seam(b, a, cut, end, start, vertical)
			left.append(seam)
			right.append(seam)


static func _seam(a: WallVertex, b: WallVertex, cut: float, start: float, end: float, vertical: bool) -> WallVertex:
	var k := (cut - start) / (end - start)
	var uv := a.uv.lerp(b.uv, k)
	if vertical:
		uv.y = cut
	return WallVertex.new(a.pos.lerp(b.pos, k), a.normal.lerp(b.normal, k).normalized(), uv,
			a.uv2.lerp(b.uv2, k), a.col.lerp(b.col, k), lerpf(a.along, b.along, k) if vertical else cut)
