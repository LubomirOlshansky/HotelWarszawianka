extends "res://scripts/landmarks/shared.gd"
## The housing estate between Inflancka and Stawki, across the street from Gdański Business Center,
## and the beige triangle of flats and offices beside it. The map has only the estate's shared garage
## (one flat outline, 4.3 m) and gives the triangle's tower a plain glass box. The estate is laid out in
## its own square frame: u along Inflancka (east), v towards Stawki (south), metres from IE_ORIGIN.
## Sizes measured against the view from above. Spec: docs/landmarks/specs/inflancka_estate.md.

const IE_GARAGE_AT := Vector2(-2010.0, -2313.0)
const IE_ORIGIN := Vector2(-2090.0, -2322.0)
const IE_U := Vector2(0.8711, -0.4911)
const IE_WALL := Color("#dedad2")
const IE_WHITE := Color("#eeece7")
const IE_GLASS := Color("#3b4046")
const IE_BAND := Color("#33373c")
const IE_RIM := Color("#c9bdb4")
const IE_SEDUM := Color("#7d7060")
const IE_DECK := Color("#aaa69c")
const IE_LAWN := Color("#6f8f45")
const IE_PATH := Color("#a8705c")
const IE_PLAY := Color("#a9473f")
const IE_HEDGE := Color("#4f6a35")
const IE_FLOOR := 3.05
const IE_FOOT := 4.2
## Every house: [u0, v0, u1, v1, height, look]. "bays" upright windows, "bands" balcony ribbons with
## blank white ends, "row" ribbons to the street and windows to the garden.
const IE_HOUSES: Array = [
	[0.0, 0.0, 45.0, 14.0, 26.0, "bays"], [33.0, 14.0, 45.0, 20.0, 26.0, "bays"],
	[33.0, 20.0, 54.0, 33.0, 29.0, "bays"], [54.0, 20.5, 101.0, 33.0, 26.0, "bays"],
	[101.0, 20.0, 120.0, 33.0, 29.0, "bays"], [107.0, 14.0, 119.0, 20.0, 26.0, "bays"],
	[107.0, 0.0, 153.0, 14.0, 26.0, "bays"], [153.0, 0.0, 171.0, 18.0, 37.0, "bays"],
	[156.0, 18.0, 170.0, 67.0, 29.0, "bays"], [154.0, 67.0, 171.0, 86.0, 40.0, "bays"],
	[112.0, 74.0, 154.0, 86.0, 26.0, "row"], [78.0, 72.0, 112.0, 86.0, 26.0, "row"],
	[37.0, 70.0, 78.0, 86.0, 26.0, "row"], [-10.0, 64.0, 37.0, 86.0, 48.0, "bands"],
	[-9.0, 21.0, 6.0, 64.0, 26.0, "bays"],
]
## The garden on the garage's roof: lawns, brick paths, the red play squares, hedges ([u0, v0, u1, v1]).
const IE_LAWNS: Array = [[8.0, 36.0, 30.0, 49.0], [8.0, 52.0, 30.0, 62.0], [33.0, 36.0, 62.0, 43.0],
	[42.0, 52.0, 70.0, 66.0], [66.0, 36.0, 100.0, 43.0], [74.0, 52.0, 100.0, 66.0], [104.0, 36.0, 118.0, 48.0],
	[104.0, 52.0, 152.0, 60.0], [123.0, 18.0, 137.0, 48.0], [140.0, 18.0, 153.0, 48.0]]
const IE_PLAYS: Array = [[84.0, 45.0, 95.0, 50.5], [100.0, 45.0, 110.0, 50.5], [124.0, 62.0, 136.0, 71.0]]
const IE_HEDGES: Array = [[66.0, 37.5, 100.0, 39.0], [104.0, 40.0, 118.0, 41.5], [129.0, 20.0, 131.0, 46.0],
	[145.0, 20.0, 147.0, 46.0], [10.0, 42.0, 28.0, 43.2], [44.0, 58.0, 68.0, 59.2], [106.0, 55.0, 150.0, 56.2]]

## The triangle: the outline's middle, its height and its look.
const TR_PARTS: Array = [[Vector2(-1993.0, -2228.0), 64.0], [Vector2(-1942.0, -2209.0), 28.0],
	[Vector2(-1962.0, -2253.0), 15.0], [Vector2(-1933.0, -2251.0), 28.0], [Vector2(-1957.0, -2229.0), 15.0]]
const TR_WALL := Color("#cbb291")
const TR_DECK := Color("#8c8a78")


func _find_inflancka_estate() -> void:
	var garage := _outline_at(IE_GARAGE_AT)
	if garage.size() >= 3:
		var zone: Array = [garage]
		for house: Array in IE_HOUSES:
			zone.append(_ie_ring(house))
		_add_site("inflancka_estate", zone)
	var rings: Array = []
	for part: Array in TR_PARTS:
		rings.append(_outline_at(part[0]))
	if rings.all(func(r: PackedVector2Array) -> bool: return r.size() >= 3):
		var zone: Array = rings.duplicate()
		for r: PackedVector2Array in rings:
			if not Geometry2D.is_point_in_polygon(_centre(r), r):
				zone.append(_square(_centre(r), 0.6))
		_add_site("stawki_triangle", zone)
		sites[-1]["rings"] = rings


static func _ie_at(u: float, v: float) -> Vector2:
	return IE_ORIGIN + IE_U * u + Vector2(-IE_U.y, IE_U.x) * v


static func _ie_ring(r: Array) -> PackedVector2Array:
	return PackedVector2Array([_ie_at(r[0], r[1]), _ie_at(r[2], r[1]), _ie_at(r[2], r[3]), _ie_at(r[0], r[3])])


func _build_inflancka_estate(_site: Dictionary) -> void:
	kit_night("flats_rooms")
	var whole := _ie_ring([-10.0, 0.0, 171.0, 88.0])
	_g = _ground_under(whole)
	var rings: Array = []
	for house: Array in IE_HOUSES:
		rings.append([kit_ccw(_ie_ring(house)), float(house[4])])
	for i in IE_HOUSES.size():
		var look: String = IE_HOUSES[i][5]
		_ie_house(rings[i][0], rings[i][1], look, rings, IE_WHITE if look == "bands" else IE_WALL, IE_SEDUM, IE_GLASS)
	_ie_garden()
	_ie_gate()


func _build_stawki_triangle(site: Dictionary) -> void:
	kit_night("flats_rooms")
	var rings: Array = []
	_g = INF
	for i in TR_PARTS.size():
		var ring := kit_ccw(_simplify(site["rings"][i], 0.5))
		_g = minf(_g, _ground_under(ring))
		rings.append([ring, float(TR_PARTS[i][1])])
	for house: Array in rings:
		_ie_house(house[0], house[1], "bays", rings, TR_WALL, TR_DECK, IE_GLASS)


## One flat-roofed house: walls, the windows of every face that no neighbour hides, the roof.
func _ie_house(ring: PackedVector2Array, h: float, look: String, all: Array, wall: Color, deck: Color, glass: Color) -> void:
	_mode = M_STONE
	_prism(ring, _g - 0.6, _g + h, wall, Color.TRANSPARENT, M_STONE)
	var inner := _ring_out(ring, -0.45)
	_strip(inner, ring, _g + h, IE_RIM)
	for i in inner.size():   # the inside of the parapet
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, _g + h - 0.5, _g + h, -_out(inner, a, b), wall.darkened(0.12))
	_cap(inner, _g + h - 0.5, deck)
	_collide_tall(ring)
	var floors := floori((h - IE_FOOT - 0.9) / IE_FLOOR)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		if width < 2.5:
			continue
		var street := out.dot(Vector2(-IE_U.y, IE_U.x)) > 0.7
		var ribbon := (look == "bands" and absf(out.dot(IE_U)) < 0.7) or (look == "row" and street)
		if look == "bands" and not ribbon:
			continue   # the tall house's white ends
		var bay := 6.4 if ribbon else 3.1
		var bays := maxi(1, roundi((width - 0.8) / bay))
		var step := (width - 0.8) / bays
		# A bay starts over the roof of the neighbour it looks into; bays with the same start share a call.
		var starts: Dictionary = {}
		for k in bays:
			var u := 0.4 + step * (k + 0.5)
			var probe := _w(u, 0.8)
			var low := -1
			for other: Array in all:
				if other[0] != ring and Geometry2D.is_point_in_polygon(probe, other[0]):
					low = maxi(low, ceili((float(other[1]) + 0.6 - IE_FOOT) / IE_FLOOR))
			if not starts.has(low):
				starts[low] = []
			(starts[low] as Array).append(u)
		for low: int in starts:
			var rows: Array = []
			for f in range(maxi(low, 0), floors):
				rows.append(_g + IE_FOOT + 0.55 + IE_FLOOR * f)
			if not rows.is_empty():
				if ribbon:
					kit_panes(starts[low], rows, step - 0.12, 1.55, IE_BAND)
				else:
					kit_panes(starts[low], rows, minf(1.35, step * 0.45), 2.15, glass)
			if low < 0:
				kit_panes(starts[low], [_g + 0.35], step * 0.72, IE_FOOT - 1.0, glass)
	_ie_plant(ring, inner, _g + h - 0.5)


## Pale slabs, white air units and lift heads along the roof, no two houses alike.
func _ie_plant(ring: PackedVector2Array, inner: PackedVector2Array, y: float) -> void:
	var best := 0
	for i in ring.size():
		if ring[i].distance_to(ring[(i + 1) % ring.size()]) > ring[best].distance_to(ring[(best + 1) % ring.size()]):
			best = i
	var a := ring[best]
	var b := ring[(best + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	var count := maxi(2, roundi(width / 7.5))
	for k in count:
		var u := width * (k + 0.5) / count
		var luck := _hash01(_w(u, 0.0).x, _w(u, 0.0).y)
		var pad := Rect2(u - 2.6, -9.2, 5.2, 5.6)
		if not _ie_fits(pad, inner):
			pad = Rect2(u - 1.7, -6.4, 3.4, 3.6)
			if not _ie_fits(pad, inner):
				continue
		var c := pad.get_center()
		_lbox(c.x, c.y, pad.size.x * 0.5, pad.size.y * 0.5, y, y + 0.12, IE_DECK)
		if k % 3 == 1:
			_lbox(c.x, c.y, 1.5, 1.6, y + 0.12, y + 2.4, IE_WHITE, M_STONE, PAL_ROOF_GRAVEL)
			continue
		_lbox(c.x - 0.9, c.y - 0.6 + luck, 0.75, 1.0, y + 0.12, y + 1.0 + luck * 0.6, PAL_ROOF_PALE, M_STONE, PAL_ALUMINIUM)
		_lbox(c.x + 0.8, c.y + 0.7 - luck, 0.6, 0.6, y + 0.12, y + 1.3 - luck * 0.5, PAL_ALUMINIUM)


func _ie_fits(rect: Rect2, ring: PackedVector2Array) -> bool:
	for p: Vector2 in [rect.position, rect.end, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y)]:
		if not Geometry2D.is_point_in_polygon(_w(p.x, p.y), ring):
			return false
	return true


## The one way in between the houses, on the west side, has the estate's steel gate: residents only.
func _ie_gate() -> void:
	var a := _ie_at(0.0, 13.8)
	var b := _ie_at(0.0, 21.2)
	var foot := _ground_under(PackedVector2Array([a, b, a.lerp(b, 0.5)]))
	var width := kit_front_out(a, b, -IE_U)
	kit_railing(0.0, width, foot + 0.1, foot + 1.9, IE_BAND, 1.2, 0.06)
	_collide_low(_lrect(Rect2(0.0, -0.1, width, 0.2)), 1.9)


## The garden on the garage's deck, a hand over the ground: brick paths with lawns, red play squares
## and hedges laid on them, a clear step apart.
func _ie_garden() -> void:
	_mode = M_STONE
	for bed: Array in [[6.0, 33.0, 154.0, 64.0], [120.0, 14.0, 156.0, 33.0], [112.0, 64.0, 154.0, 74.0], [37.0, 64.0, 112.0, 70.0]]:
		_prism(kit_ccw(_ie_ring(bed)), _g - 0.6, _g + 0.35, IE_PATH.darkened(0.15), IE_PATH, M_STONE, M_STONE)
		_collide_span(kit_ccw(_ie_ring(bed)), _g - 1.5, _g + 0.47)  # knee-high where the ground falls
	for bed: Array in IE_LAWNS:
		_prism(kit_ccw(_ie_ring(bed)), _g + 0.3, _g + 0.47, IE_LAWN.darkened(0.2), IE_LAWN, M_STONE, M_STONE)
	for bed: Array in IE_PLAYS:
		_prism(kit_ccw(_ie_ring(bed)), _g + 0.3, _g + 0.43, IE_PLAY.darkened(0.2), IE_PLAY, M_STONE, M_STONE)
	for bed: Array in IE_HEDGES:
		_prism(kit_ccw(_ie_ring(bed)), _g + 0.4, _g + 1.5, IE_HEDGE, IE_HEDGE.lightened(0.08), M_STONE, M_STONE)
