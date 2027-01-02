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
const MUTED_PLASTERS := [
	Color("#c4ac8a"), Color("#ba995e"), Color("#b88c84"),
	Color("#a0aa94"), Color("#9daab5"), Color("#e6dfd0"),
]


class Section:
	var span: Vector2
	var fit: Vector2
	var style: float
	var paint: Color

	func _init(span_: Vector2, fit_: Vector2, style_: float, paint_: Color) -> void:
		span = span_
		fit = fit_
		style = style_
		paint = paint_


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


static func full(length: float, fit: Vector2, style: float, paint: Color) -> Section:
	return Section.new(Vector2(0.0, length), fit, style, paint)


## Snap plausible cuts to the existing piers, preferring a mapped boundary close to the
## target. Near the minimum frontage, a fresh boundary is preferable to a tiny end section.
static func minimum_stretch(style: float) -> float:
	return MIN_PANEL_STRETCH if HouseTypes.decode(HouseTypes.typed_style(style)) in [6, 7, 8, 9, 10] else MIN_STRETCH


static func boundaries(length: float, fit: Vector2, style: float, at: Vector2, hints: PackedFloat32Array,
		reserved: Array[Vector2] = []) -> PackedFloat32Array:
	var cuts := PackedFloat32Array([0.0])
	var grid := HouseTypes.facade_grid(style)
	if length <= minimum_stretch(style) or grid.z <= 0.0 or fit.y <= 0.0:
		cuts.append(length)
		return cuts
	if HouseTypes.decode(style) <= 5:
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
		# The side pier of a stairwell gives the paint a clean edge. Keep the same fit
		# and seed on both sides so doors and landings remain part of one block.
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
static func pieces(tri: Array[WallVertex], sections: Array[Section], base: Color, shop_band := -INF) -> Array[Array]:
	var out: Array[Array] = []
	var right := tri
	for i in sections.size():
		var section := sections[i]
		var left: Array[WallVertex] = []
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
		for j in range(1, left.size() - 1):
			if not _has_area(left[0], left[j], left[j + 1]):
				continue
			for corner: WallVertex in [left[0], left[j], left[j + 1]]:
				var shade := clampf(corner.col.v / maxf(base.v, 0.001), 0.0, 1.0)
				var tint := Color(section.paint.r * shade, section.paint.g * shade, section.paint.b * shade, corner.col.a)
				var u := section.fit.x + (corner.along - section.span.x) * section.fit.y
				out.append([corner.pos, corner.normal, tint, Vector2(u, corner.uv.y), Vector2(section.style, corner.uv2.y)])
	return out


static func _has_area(a: WallVertex, b: WallVertex, c: WallVertex) -> bool:
	return (b.pos - a.pos).cross(c.pos - a.pos).length_squared() > 0.0000000001


## Both sides reuse the intersection. Order the input edge by the cut coordinate
## so a reversed edge in the next triangle produces the same vertex.
static func _split(poly: Array[WallVertex], cut: float, vertical: bool, left: Array[WallVertex],
		right: Array[WallVertex]) -> void:
	for j in poly.size():
		var a := poly[j]
		var b := poly[(j + 1) % poly.size()]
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
