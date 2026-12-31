extends "res://scripts/landmarks/shared.gd"
## Al. Solidarności 117, its east wing and the Kino Femina entrance.

const FeminaVenues := preload("res://scripts/zaglebie.gd")
const FEMINA_STONE := Color("#cfc6b0")
const FEMINA_GREEN := Color("#24483c")
const FEMINA_RED := Color("#88453d")
const FEMINA_WING := Color("#8e9a8b")
const FEMINA_CINEMA := Color("#b5533c")
# First vertex and mapped height identify each polygon in either map's building list.
# The roof and two address shells repeat much of the same ground plan.
const FEMINA_PARTS := [
	Vector3(-2017.7, 30.7, -878.4), Vector3(-2017.3, 30.7, -877.7),
	Vector3(-2017.7, 27.4, -878.4), Vector3(-2017.7, 30.7, -878.4),
	Vector3(-2015.5, 24.1, -880.3), Vector3(-2017.1, 27.4, -879.4),
	Vector3(-2009.2, 4.3, -868.3), Vector3(-2017.7, 27.4, -878.4),
	Vector3(-2013.1, 5.9, -840.6),
	Vector3(-2015.5, 24.1, -880.3), Vector3(-2003.2, 4.3, -886.4),
	Vector3(-1984.0, 24.1, -889.6), Vector3(-1987.5, 7.6, -894.3),
]
const FEMINA_MIN_HEIGHTS := [26.4, 0.0, 3.3, 3.3, 0.0, 0.0, 0.0, 0.0, 0.0, 3.3, 0.0, 6.6, 0.0]
# Tenant points at the front, selected from the matching food and shop POIs, from the corner down
# the avenue. The chain store span is the measured span in chain_stores.json.
const FEMINA_WEST_SHOPS := [
	[Vector2(-2026.7, -871.4), "WACZEK", FEMINA_GREEN, "disc"],
	[Vector2(-2021.1, -860.3), "PIEROGI", Color("#944532"), "dumpling"],
	[Vector2(-2017.2, -853.3), "KEBAB", Color("#12838a"), "kebab"],
	[Vector2(-2014.15, -845.95), "", Color("#426339"), ""],
	[Vector2(-2007.7, -835.5), "KURCZAK", Color("#9c5d2c"), "cutlery"],
]


func _find_femina_corner() -> void:
	var by_position := {}
	for b: Dictionary in data.get("buildings", []):
		var flat: Array = b["p"]
		var at := Vector3(flat[0], b["h"], flat[1])
		if at in FEMINA_PARTS:
			by_position[Vector4(at.x, at.y, at.z, b["mh"])] = _pts(flat)
	var parts: Array[PackedVector2Array] = []
	for i in FEMINA_PARTS.size():
		var at: Vector3 = FEMINA_PARTS[i]
		var key := Vector4(at.x, at.y, at.z, FEMINA_MIN_HEIGHTS[i])
		if not by_position.has(key):
			return
		parts.append(by_position[key])
	_add_site("femina_corner", parts)
	sites[-1]["quiet"] = true


## The adjoining map pieces include wall skins and their backing. Join their plans before lofting
## the shell, and remove tiny kinks along the surveyed street line so each hire has one front.
func _femina_envelope(parts: Array, members: Array[int]) -> PackedVector2Array:
	var shell: PackedVector2Array = parts[members[0]]
	for member in members.slice(1):
		var joined := Geometry2D.merge_polygons(shell, parts[member])
		if joined.size() == 1:
			shell = joined[0]
	var i := shell.size() - 1
	while i >= 0 and shell.size() > 3:
		var a := shell[posmod(i - 1, shell.size())]
		var b := shell[(i + 1) % shell.size()]
		if shell[i].distance_to(Geometry2D.get_closest_point_to_segment(shell[i], a, b)) < 0.21:
			shell.remove_at(i)
		i -= 1
	return kit_ccw(shell)


func _build_femina_corner(site: Dictionary) -> void:
	var parts: Array = site["zone"]
	var corner := _femina_envelope(parts, [0, 1, 2, 3, 4, 5, 7])
	var wing := _femina_envelope(parts, [9, 10])
	var cinema := kit_ccw(parts[12])
	_mode = M_STONE
	_femina_block(corner, "corner", 25.0, FEMINA_STONE, [wing, parts[6]])
	_femina_block(wing, "wing", 24.1, FEMINA_WING, [corner, cinema, parts[6]])
	_femina_block(cinema, "cinema", 24.1, FEMINA_CINEMA, [wing])
	# Rear service pieces and the small black entrance return keep their own map outlines.
	for i: int in [6, 8]:
		var annexe := kit_ccw(parts[i])
		var foot := _ground_under(annexe)
		var top := foot + (4.3 if i == 6 else 5.9)
		_prism(annexe, foot - 0.35, top, PAL_DARK_STEEL, PAL_ROOF_DARK)
		_collide_span(annexe, foot - 0.35, top)


func _femina_grade(u: float, v := 0.0) -> float:
	var p := _w(u, v)
	return map.terrain_height(p.x, p.y)


func _femina_block(ring: PackedVector2Array, kind: String, height: float, wall: Color, neighbours: Array) -> void:
	_g = _ground_under(ring)
	var foot := _g - 0.55
	var top := _g + height
	var belt := _g + 4.64
	_prism(ring, belt, top, wall, PAL_ROOF_DARK)
	var roof_rail := _ring_out(ring, -0.22)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var span := kit_front_out(a, b, out)
		var west := out.dot(FeminaVenues.FEMINA_WEST_OUT) > 0.95
		var north := out.dot(FeminaVenues.FEMINA_OUT) > 0.95
		kit_night("retail_podium", height)
		if _femina_party_wall(_w(span * 0.5, 0.12), neighbours):
			continue
		if span < 3.25:
			kit_wall(0.0, span, foot, belt, wall.darkened(0.24), 0.0)
			_collide(PackedVector2Array([a, b]), false)
		elif kind == "corner" and west and span > 25.0:
			_femina_west(span, foot, belt)
		elif kind == "corner" and north and span > 9.0:
			_femina_corner_front(span, foot, belt)
		elif kind == "cinema" and north and span > 12.0:
			_femina_marquee(span, foot, belt)
		else:
			_femina_shopfront(0.25, span - 0.25, foot, belt, span * 0.5, wall.darkened(0.22), kind != "corner")
			for edge: Vector2 in [Vector2(0.0, 0.25), Vector2(span - 0.25, span)]:
				kit_wall(edge.x, edge.y, foot, belt, wall, 0.0)
		_femina_upper(span, top, kind, north, west, wall)
		if kind == "corner":
			var rail_span := kit_front_out(roof_rail[i], roof_rail[(i + 1) % ring.size()], out)
			kit_railing(0.0, rail_span, top, top + 0.98, PAL_IRON, 1.75, 0.065, true)
	if kind == "corner":
		var centre := _centre(ring)
		kit_front(centre, centre + Vector2.RIGHT)
		_lbox(0.0, 0.0, 1.75, 1.2, top, top + 2.32, FEMINA_STONE)
		for u: float in [-1.15, 0.86]:
			var at := _w(u, 0.42)
			var mast := Vector3(at.x, top + 2.32, at.y)
			_beam(mast, mast + Vector3.UP * 3.38, 0.085, PAL_DARK_STEEL)
			_beam(mast + Vector3(-0.9, 2.7, 0.0), mast + Vector3(0.9, 2.7, 0.0),
					0.07, PAL_DARK_STEEL)


## Party walls have no retail row. In particular, a display cannot run through the next house's sill.
func _femina_party_wall(at: Vector2, neighbours: Array) -> bool:
	for ring: PackedVector2Array in neighbours:
		if Geometry2D.is_point_in_polygon(at, ring):
			return true
	return false


func _femina_west(span: float, foot: float, belt: float) -> void:
	var bounds: Array[float] = [0.0, _local(Vector2(-2026.7, -865.15)).x,
		_local(Vector2(-2022.1, -856.4)).x, _local(Vector2(-2015.81, -849.03)).x,
		_local(Vector2(-2012.49, -842.87)).x, span]
	for i in FEMINA_WEST_SHOPS.size():
		var shop: Array = FEMINA_WEST_SHOPS[i]
		var left := bounds[i]
		var right := bounds[i + 1]
		var inset := 0.55 if i == 0 else 0.0
		var door := clampf(_local(shop[0]).x, left + inset + 1.03, right - 1.03)
		_femina_shopfront(left + inset, right, foot, belt, door, shop[2], false)
		if inset > 0.0:
			kit_wall(left, left + inset, foot, belt, FEMINA_STONE, 0.0)
		if i in [2, 3]:
			# Both measured chain fronts stand about 1.25 m ahead of this wall. Their shop
			# geometry stays visible under the new canopies, including the kebab's blade.
			var mid := (left + right) * 0.5
			var y := _femina_grade(mid, 1.25) + (4.38 if i == 2 else 4.96)
			if i == 2:
				kit_sloped_canopy(left + 0.24, right - 0.24, y, 1.83, shop[2], FEMINA_STONE)
			else:
				kit_canopy(mid, y, (right - left) * 0.5 - 0.24, 1.83, shop[2], FEMINA_STONE, true, false)
				var origin := _o
				_o = _w(0.0, 1.36)
				MeasuredGroundKit.on(self).kit_shop_blade(right - 0.62, y - 0.56, "disc", "",
						shop[2], PAL_CREAM_STONE, true)
				_o = origin
			continue
		if i == 0:
			var u := clampf(_local(FeminaVenues.WACZEK_FRONT).x, left + 2.1, right - 2.1)
			_femina_fascia(left, right, u)
		else:
			var mid := (left + right) * 0.5
			var grade := _femina_grade(mid)
			kit_sloped_canopy(left + 0.16, right - 0.16, grade + 3.12, 1.07, shop[2], FEMINA_STONE)
			kit_ledge(left + 0.16, right - 0.16, grade + 3.48, 0.69, shop[2], 0.13)
			kit_face(0.13)
			kit_letters(shop[1], mid, grade + 3.60, 0.43, PAL_CREAM_STONE, M_LAMP)
			kit_face(0.0)
		var blade := right - 0.55
		var y := _femina_grade(blade, 0.64) + 3.25
		MeasuredGroundKit.on(self).kit_shop_blade(blade, y, shop[3], shop[1], shop[2], PAL_CREAM_STONE, true)


func _femina_corner_front(span: float, foot: float, belt: float) -> void:
	_femina_shopfront(0.0, span, foot, belt, span - 2.0, FEMINA_GREEN, false)
	_femina_fascia(0.0, span, span * 0.49)


func _femina_fascia(left: float, right: float, u: float) -> void:
	var base := FeminaVenues.WACZEK_FRONT
	var y: float = map.terrain_height(base.x, base.y) + 3.6
	kit_ledge(left + 0.06, right - 0.06, y, 1.1, FEMINA_GREEN, 0.14)
	kit_face(0.14)
	kit_letters("WACZEK", u, y + 0.23, 0.63, FeminaVenues.WACZEK_TUBE, M_LAMP)
	kit_face(0.0)
	kit_canopy((left + right) * 0.5, y - 0.20, (right - left) * 0.5 - 0.05, 0.85,
			FEMINA_RED, FEMINA_STONE, true, false)
	for v: float in [0.20, 0.37, 0.54, 0.71]:
		_kbox(left + 0.06, right - 0.06, v, v + 0.065, y - 0.26, y - 0.20, FEMINA_RED.darkened(0.34))


## Measured shop openings share a fascia line while each pane and leaf gets its own grade.
func _femina_shopfront(left: float, right: float, foot: float, top: float, door: float, paint: Color, dark: bool) -> void:
	var units: Array[Dictionary] = []
	var levels: Array[float] = []
	var has_door := right - left >= 3.0
	if has_door:
		units.append({"k": "door", "at": door - left, "w": 1.45, "paint": paint, "glazed": true, "dark": dark})
		levels.append(_femina_grade(door))
	var sides: Array[Vector2] = [Vector2(left + 0.12, right - 0.12)]
	if has_door:
		sides = [Vector2(left + 0.12, door - 0.90), Vector2(door + 0.90, right - 0.12)]
	for side in sides:
		var width := side.y - side.x
		if width < 0.57:
			continue
		var n := maxi(1, ceili(width / 4.5))
		for i in n:
			var u := lerpf(side.x, side.y, (float(i) + 0.5) / n)
			units.append({"k": "shop", "at": u - left, "w": width / n - 0.055,
				"paint": paint, "dark": dark, "transom": true})
			levels.append(_femina_grade(u))
	_femina_ground_row(left, right, foot, top, units, levels, FEMINA_STONE if not dark else paint)


func _femina_ground_row(left: float, right: float, foot: float, top: float, units: Array[Dictionary],
		levels: Array[float], wall: Color) -> void:
	if units.is_empty():
		kit_wall(left, right, foot, top, wall, 0.0)
		_collide(PackedVector2Array([_w(left, 0.0), _w(right, 0.0)]), false)
		return
	_measured_shop_row(left, right, foot, top, levels,
			{"kit": "biuro", "stone": wall, "plinth": PAL_WARM_GRANITE, "units": units, "seed": 23})


func _femina_marquee(span: float, foot: float, belt: float) -> void:
	var mid := _local(FeminaVenues.FEMINA_ENTRANCE).x
	var units: Array[Dictionary] = []
	var levels: Array[float] = []
	for u: float in [-2.04, -0.68, 0.68, 2.04]:
		units.append({"k": "door", "at": mid + u, "w": 1.25, "paint": PAL_BRONZE, "glazed": true})
		levels.append(_femina_grade(mid + u))
	for u: float in [mid - 3.05, mid + 3.05]:
		units.append({"k": "shop", "at": u, "w": 0.68, "poster": PAL_CREAM_STONE, "paint": PAL_IRON})
		levels.append(_femina_grade(u))
	for u: float in [mid - 5.25, mid + 5.25]:
		units.append({"k": "shop", "at": u, "w": 2.6, "dark": true, "paint": PAL_IRON})
		levels.append(_femina_grade(u))
	_femina_ground_row(0.0, span, foot, belt, units, levels, FEMINA_CINEMA)
	var sign_at := FeminaVenues.facade_sign([], FeminaVenues.FEMINA_ID)
	var y := FeminaVenues.facade_sign_height(sign_at, map.terrain_height) - 0.33
	_kbox(mid - 3.5, mid + 3.5, -0.08, 1.8, y, y + 1.04, PAL_IRON)
	_kquad(mid - 3.36, mid + 3.36, y + 0.09, y + 0.97, 1.83, FEMINA_RED)
	kit_face(1.83)
	kit_letters("KINO FEMINA", mid, y + 0.33, 0.56, FeminaVenues.FEMINA_TUBE, M_LAMP)
	kit_face(0.0)
	for u: float in _spread(mid - 3.29, mid + 3.29, 19):
		_kquad(u - 0.048, u + 0.048, y + 0.083, y + 0.171, 1.86, PAL_CREAM_STONE, M_LAMP)
		_kquad(u - 0.048, u + 0.048, y + 0.89, y + 0.978, 1.86, PAL_CREAM_STONE, M_LAMP)
	# Bulbs down both returns give the depth a lit outline from along Solidarności.
	var bulb_ax := Vector3(_a.x, 0.0, _a.y)
	for side: float in [-1.0, 1.0]:
		for v: float in [0.25, 0.63, 1.01, 1.39, 1.70]:
			var p := _w(mid + side * 3.53, v)
			var q := _w(mid + side * 3.53, v + 0.08)
			var uv := Vector2(-1.0, -1.0)
			_mode = M_LAMP
			_quad(Vector3(p.x, y + 0.08, p.y), Vector3(q.x, y + 0.08, q.y),
					Vector3(q.x, y + 0.16, q.y), Vector3(p.x, y + 0.16, p.y), bulb_ax * side,
					PAL_CREAM_STONE, uv, uv, uv, uv)
			_mode = M_STONE


func _femina_upper(span: float, top: float, kind: String, north: bool, west: bool, wall: Color) -> void:
	if span < 2.2:
		return
	var count := maxi(1, roundi(span / (2.85 if kind == "corner" else 3.05)))
	var centres := _spread(0.0, span, count)
	var rows: Array = []
	kit_night("flats_warm", top - _g)
	kit_flat(5.6)
	match kind:
		"corner":
			kit_ribbon(0.13, span - 0.13, _g + 5.23, 1.54, 1.05, PAL_IRON)
			for i in 6:
				rows.append(_g + 8.18 + i * 2.78)
			kit_panes(centres, rows, 1.21, 1.48, PAL_GLASS_DARK)
			if north and span > 9.0 or west and span > 25.0:
				_femina_advert(span, west)
		"wing":
			for i in 6:
				rows.append(_g + 5.34 + i * 2.88)
			kit_panes(centres, rows, 1.28, 1.86, PAL_GLASS_DARK)
			if north:
				for y: float in rows:
					for u: float in centres:
						var half := minf(1.18, (span / count) * 0.4)
						kit_balcony_run(u - half, u + half, y - 0.13, Rail.PICKETS, PAL_IRON, wall, 0.93)
		"cinema":
			for i in 6:
				var y := _g + 5.32 + i * 2.87
				rows.append(y)
				kit_shade(0.07, span - 0.07, y - 0.17, 1.79, PAL_WHITE_STONE)
			kit_face(0.06)
			kit_panes(centres, rows, 1.18, 1.42, PAL_GLASS_DARK)
			kit_face(0.0)


## Two original adverts sit over the residential windows, with graphics made from the city mesh.
func _femina_advert(span: float, west: bool) -> void:
	var width := minf(span - 0.52, 23.5 if west else 16.0)
	var left := 0.26
	var right := left + width
	var y := _g + 7.35
	var col := Color("#6c385f") if west else Color("#224e65")
	var ink := Color("#ffe4a3") if west else Color("#cfebe1")
	_kbox(left, right, -0.035, 0.26, y, _g + 24.44, col)
	var mid := (left + right) * 0.5
	if west:
		_ktri(left + width * 0.08, y + 10.5, left + width * 0.52, y + 15.8,
				left + width * 0.79, y + 10.5, 0.29, Color("#f3985b"))
		_kquad(left + width * 0.15, left + width * 0.72, y + 7.77, y + 9.9, 0.29, Color("#e36a70"))
	else:
		_kquad(left + width * 0.21, left + width * 0.79, y + 10.8, y + 14.3, 0.29, Color("#76bfb1"))
		_ktri(left + width * 0.21, y + 10.8, left + width * 0.44, y + 10.8,
				left + width * 0.23, y + 8.75, 0.29, Color("#76bfb1"))
	kit_face(0.29)
	var h := minf(2.1, width / 8.0)
	kit_letters("BUŁKA" if west else "ODLEĆ", mid, y + 4.58, h, ink, M_LAMP)
	kit_letters("Z KOSMOSU" if west else "Z FALĄ", mid, y + 1.82, h, ink, M_LAMP)
	kit_face(0.0)
