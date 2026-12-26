extends "res://scripts/landmarks/shared.gd"
## The houses of the west side of Plac Małachowskiego and Królewska that had no model of their own (square F6,
## 2026-12-26). One quiet site per house, shapes from the 3D view and the laser heights, fronts from
## street photos (docs/landmarks/specs/<key>.md). Heights are metres over the house's lowest ground.

const MK_K2: PackedVector2Array = [Vector2(-908.9, -492.7), Vector2(-903.0, -495.4), Vector2(-909.5, -510.3), Vector2(-900.2, -514.5),
		Vector2(-898.0, -512.8), Vector2(-872.4, -457.0), Vector2(-900.0, -446.4), Vector2(-901.8, -451.8),
		Vector2(-899.3, -452.7), Vector2(-900.2, -455.0), Vector2(-897.3, -456.1), Vector2(-898.0, -458.7),
		Vector2(-887.1, -463.2), Vector2(-891.9, -473.0), Vector2(-892.5, -472.8), Vector2(-898.9, -487.4),
		Vector2(-904.9, -484.3)]
const MK_K4: PackedVector2Array = [Vector2(-937.8, -476.9), Vector2(-938.8, -479.0), Vector2(-941.3, -478.0), Vector2(-948.2, -493.4),
		Vector2(-940.0, -496.8), Vector2(-938.1, -494.3), Vector2(-939.6, -493.2), Vector2(-934.9, -482.9),
		Vector2(-916.9, -491.0), Vector2(-916.2, -489.2), Vector2(-908.9, -492.7), Vector2(-904.9, -484.3),
		Vector2(-903.0, -480.4), Vector2(-918.5, -473.2), Vector2(-919.1, -471.7), Vector2(-924.0, -470.9),
		Vector2(-926.9, -469.9), Vector2(-929.0, -468.9), Vector2(-931.2, -467.5), Vector2(-929.8, -466.3),
		Vector2(-927.5, -463.5), Vector2(-925.1, -461.0), Vector2(-925.7, -460.7), Vector2(-925.1, -455.8),
		Vector2(-925.4, -455.0), Vector2(-925.7, -453.7), Vector2(-919.5, -455.7), Vector2(-914.7, -456.3),
		Vector2(-903.2, -460.6), Vector2(-900.1, -462.4), Vector2(-899.5, -462.5), Vector2(-898.0, -458.7),
		Vector2(-897.3, -456.1), Vector2(-900.2, -455.0), Vector2(-899.3, -452.7), Vector2(-901.8, -451.8),
		Vector2(-900.0, -446.4), Vector2(-923.6, -438.2), Vector2(-940.3, -475.7)]
const MK_K8: PackedVector2Array = [Vector2(-976.0, -431.2), Vector2(-967.8, -434.2), Vector2(-968.6, -436.2), Vector2(-958.1, -440.3),
		Vector2(-953.9, -428.4), Vector2(-983.6, -418.2), Vector2(-1002.2, -465.3), Vector2(-991.1, -469.7)]
const MK_REJ_HALL: PackedVector2Array = [Vector2(-885.8, -555.0), Vector2(-896.9, -549.7), Vector2(-900.1, -556.7), Vector2(-900.8, -556.3),
		Vector2(-911.8, -579.1), Vector2(-900.4, -584.6)]
const MK_K23: PackedVector2Array = [Vector2(-939.8, -572.9), Vector2(-935.9, -562.8), Vector2(-934.1, -563.5), Vector2(-932.4, -559.2),
		Vector2(-936.9, -558.0), Vector2(-932.5, -549.4), Vector2(-931.1, -549.9), Vector2(-928.4, -543.0),
		Vector2(-936.7, -538.7), Vector2(-938.7, -538.3), Vector2(-947.0, -554.5), Vector2(-947.9, -554.7),
		Vector2(-951.5, -560.5), Vector2(-953.2, -563.0), Vector2(-953.2, -563.7), Vector2(-952.0, -566.2),
		Vector2(-951.9, -565.8)]
const MK_K6: PackedVector2Array = [Vector2(-953.0, -504.2), Vector2(-948.2, -493.4), Vector2(-941.3, -478.0), Vector2(-940.3, -475.7),
		Vector2(-923.6, -438.2), Vector2(-953.9, -428.4), Vector2(-963.7, -456.7), Vector2(-956.6, -459.6),
		Vector2(-951.9, -446.1), Vector2(-952.2, -445.1), Vector2(-952.3, -443.0), Vector2(-947.0, -445.2),
		Vector2(-940.4, -447.3), Vector2(-940.3, -447.0), Vector2(-934.9, -449.0), Vector2(-936.4, -450.2),
		Vector2(-945.0, -469.1), Vector2(-945.8, -472.8), Vector2(-957.8, -469.8), Vector2(-961.0, -478.1),
		Vector2(-961.8, -480.0), Vector2(-952.0, -486.3), Vector2(-952.6, -486.2), Vector2(-957.6, -496.5),
		Vector2(-957.5, -497.1), Vector2(-962.1, -498.9), Vector2(-958.7, -507.5), Vector2(-955.1, -508.9)]
const MK_K6_RETURN: PackedVector2Array = [Vector2(-956.6, -459.6), Vector2(-963.2, -456.904), Vector2(-972.8, -478.8), Vector2(-971.6, -479.3),
		Vector2(-973.8, -484.3), Vector2(-968.5, -486.6)]
const MK_K6_GARAGES: PackedVector2Array = [Vector2(-968.3, -501.5), Vector2(-967.7, -501.3), Vector2(-962.1, -498.9), Vector2(-962.7, -497.2),
		Vector2(-976.2, -490.2), Vector2(-973.7, -485.2), Vector2(-990.2, -476.8), Vector2(-991.7, -479.3),
		Vector2(-1003.8, -473.0), Vector2(-1009.2, -483.4), Vector2(-997.1, -489.6), Vector2(-995.8, -487.2)]
const MK_K6_ANNEX: PackedVector2Array = [Vector2(-946.9, -507.0), Vector2(-941.9, -496.2), Vector2(-948.2, -493.4), Vector2(-953.0, -504.2)]
const MK_K6_SERVICE: PackedVector2Array = [Vector2(-959.8, -504.8), Vector2(-962.1, -498.9), Vector2(-967.7, -501.3), Vector2(-965.5, -506.9)]
const MK_REJ_BAR: PackedVector2Array = [Vector2(-938.6, -530.7), Vector2(-934.3, -521.1), Vector2(-917.6, -529.3), Vector2(-903.9, -536.0),
		Vector2(-879.0, -547.1), Vector2(-883.3, -556.7), Vector2(-885.8, -555.0), Vector2(-896.9, -549.7)]
const MK_REJ_OLD: PackedVector2Array = [Vector2(-917.6, -529.3), Vector2(-916.8, -525.5), Vector2(-911.7, -514.6), Vector2(-912.6, -514.2),
		Vector2(-910.5, -509.7), Vector2(-909.5, -510.3), Vector2(-900.2, -514.5), Vector2(-900.6, -515.2),
		Vector2(-894.3, -517.6), Vector2(-901.3, -532.6), Vector2(-902.1, -532.2), Vector2(-903.9, -536.0)]


const MK_HOUSE_GLASS := Color("#46545d")
const MK_WHITE := Color("#eeece3")
const MK_FELT := Color("#525961")
const MK_GREEN := Color("#66796a")
const MK_K2_WALL := Color("#cdb99c")
const MK_K2_ACCENT := Color("#88786a")
const MK_K4_WALL := Color("#dcc5b6")
const MK_K4_TRIM := Color("#e9e0ce")
const MK_K8_WALL := Color("#d6d3c8")
const MK_K8_PIER := Color("#a9a69c")


func _find_malachowskiego_houses() -> void:
	_mk_find("kredytowa_2", &"_build_kredytowa_2", [Vector2(-887.3, -482.4)], [MK_K2])
	_mk_find("kredytowa_4", &"_build_kredytowa_4", [Vector2(-912.0, -450.5)], [MK_K4])
	_mk_find("kredytowa_8", &"_build_kredytowa_8", [Vector2(-986.1, -440.8)], [MK_K8])
	_mk_find("plac_malachowskiego_1", &"_build_plac_malachowskiego_1", [Vector2(-912.0, -537.4), Vector2(-900.2, -568.6)],
			[MK_REJ_BAR, MK_REJ_OLD, MK_REJ_HALL])
	_mk_find("krolewska_23", &"_build_krolewska_23", [Vector2(-942.4, -555.2)], [MK_K23])
	_mk_find("kredytowa_6", &"_build_kredytowa_6",
			[Vector2(-941.9, -440.1), Vector2(-968.0, -474.1), Vector2(-986.0, -486.5), Vector2(-947.5, -500.2), Vector2(-963.8, -503.0)],
			[MK_K6, MK_K6_RETURN, MK_K6_GARAGES, MK_K6_ANNEX, MK_K6_SERVICE])


## A house takes the mapped outlines its `anchors` stand in; `rings` are its own plans, for bounding its geometry.
func _mk_find(key: String, make: StringName, anchors: Array, rings: Array, photo_fronts: Array = []) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		zones.append(ring)
		# The map drops its own house by its vertex mean and the measured roof by the middle of its
		# box; either can fall outside a bent outline.
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	_add_site(key, zones)
	sites[-1]["box"] = (sites[-1]["box"] as Rect2).merge(_box_of(rings)).grow(1.8)
	sites[-1]["make"] = make
	sites[-1]["quiet"] = true
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts


## The ground below each outline is kept open on the yard side of an L or U.
func _mk_shell(ring: PackedVector2Array, top: float, wall: Color, roof := Color.TRANSPARENT) -> void:
	_prism(ring, _g - 1.2, _g + top, wall, roof, M_STONE, M_STONE)
	_collide(ring)


func _mk_front(ring: PackedVector2Array, edge: int, profile := "flats_warm") -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile)
	if profile == "flats_warm":
		kit_flat(5.7)
	return width


func _mk_sills(first: float, step: float, floors: int) -> Array[float]:
	var rows: Array[float] = []
	for k in floors:
		rows.append(_g + first + step * k)
	return rows


## The exact edge and count are selected per wing. Plain glass and a narrow jamb suffice in a yard.
func _mk_yard(ring: PackedVector2Array, edges: Dictionary, rows: Array[float], glass_size: Vector2,
		profile := "flats_warm", surround := Color.TRANSPARENT) -> void:
	for edge: int in edges:
		var width := _mk_front(ring, edge, profile)
		var weights: Array = []
		weights.resize(edges[edge])
		weights.fill(1.0)
		var cols := kit_rhythm(0.35, width - 0.35, weights)
		var pane := minf(glass_size.x, (width - 0.7) / float(cols.size()) * 0.62)
		if surround.a > 0.0:
			for u: float in cols:
				for y: float in rows:
					_kquad(u - pane * 0.5 - 0.17, u + pane * 0.5 + 0.17, y - 0.17, y + glass_size.y + 0.17, 0.025, surround)
		kit_panes(cols, rows, pane, glass_size.y, MK_HOUSE_GLASS, 0.06)


## Raised service boxes share the finished deck's height and front axes.
func _mk_plant(deck: float, boxes: Array, colour: Color) -> void:
	for item: Array in boxes:
		var u: float = item[0]
		var v: float = item[1]
		var w: float = item[2]
		var d: float = item[3]
		var high: float = item[4]
		_kbox(u - w * 0.5, u + w * 0.5, v - d * 0.5, v + d * 0.5, _g + deck - 0.08, _g + deck + high, colour)


## Shallow ridges follow a section perpendicular to the street. Each interval clips to the
## footprint before emitting a plane, so the roof also follows the stair recesses and the yard.
func _mk_folded_roof(ring: PackedVector2Array, eave: float, section: PackedVector2Array, roof: Color, wall: Color) -> void:
	_mode = M_STONE
	var uv := Vector2(-1, -1)
	for i in range(section.size() - 1):
		var a := section[i]
		var b := section[i + 1]
		var strip := _lrect(Rect2(-120.0, -b.x, 240.0, b.x - a.x))
		var slope := (b.y - a.y) / (b.x - a.x)
		var normal := Vector3(_b.x * slope, 1.0, _b.y * slope).normalized()
		var at_height := func(p: Vector2) -> Vector3:
			return Vector3(p.x, _g + a.y + slope * (-(p - _o).dot(_b) - a.x), p.y)
		for part: PackedVector2Array in Geometry2D.intersect_polygons(ring, strip):
			var indices := Geometry2D.triangulate_polygon(part)
			for j in range(0, indices.size(), 3):
				var p: Vector3 = at_height.call(part[indices[j]])
				var q: Vector3 = at_height.call(part[indices[j + 1]])
				var r: Vector3 = at_height.call(part[indices[j + 2]])
				if (q - p).cross(r - p).length_squared() > 0.0000001:
					_tri(p, q, r, normal, roof, uv, uv, uv, -1.0)
		for j in ring.size():
			var p := ring[j]
			var q := ring[(j + 1) % ring.size()]
			var span0 := -(p - _o).dot(_b)
			var span1 := -(q - _o).dot(_b)
			if maxf(span0, span1) <= a.x or minf(span0, span1) >= b.x:
				continue
			var out := _out(ring, p, q)
			if absf(span1 - span0) > 0.0001:
				var clipped_p := p.lerp(q, (clampf(span0, a.x, b.x) - span0) / (span1 - span0))
				q = p.lerp(q, (clampf(span1, a.x, b.x) - span0) / (span1 - span0))
				p = clipped_p
			if p.distance_squared_to(q) < 0.00001:
				continue
			var pa: Vector3 = at_height.call(p)
			var pb: Vector3 = at_height.call(q)
			var bottom_a := Vector3(p.x, _g + eave, p.y)
			var bottom_b := Vector3(q.x, _g + eave, q.y)
			var n := Vector3(out.x, 0, out.y)
			if pa.y > bottom_a.y + 0.002:
				_tri(bottom_a, bottom_b, pa, n, wall, uv, uv, uv, -1.0)
			if pb.y > bottom_b.y + 0.002:
				_tri(pa, bottom_b, pb, n, wall, uv, uv, uv, -1.0)


## Kredytowa 2: sandstone panels and a long double rank of vents beside the rotunda.
func _build_kredytowa_2(_site: Dictionary) -> void:
	_g = _ground_under(MK_K2)
	var top := 26.4
	_mk_shell(MK_K2, top, MK_K2_WALL, MK_FELT)
	var long := _mk_front(MK_K2, 4)
	var cols := kit_rhythm(1.2, long - 1.2, [0.9, 1, 1, 1.1, 1.1, -0.4, 1.05, 1.05, 1, 1.25, 0.95, 0.95, -0.45, 1.16, 1.05, 0.98, 0.95, 0.9])
	# The street photo covers the near corner. The rest of the church return reads as plain rows.
	_mk_k2_street(long, cols, range(cols.size()), [0, 1, 2], -1, Color("#8b8f94"))
	for u: float in [4.5, 10.9, 16.6, 22.1, 27.4, 33.0, 39.1, 44.7, 50.2, 56.1]:
		kit_chimney(u, -4.4, _g + top - 0.05, 0.63, MK_FELT.lightened(0.25), 1.18)
	_mk_plant(top, [[5.6, -7.6, 3.2, 2.2, 1.20], [21.8, -8.5, 2.6, 2.1, 0.68],
		[40.8, -6.8, 2.8, 2.7, 0.60], [51.7, -7.3, 3.3, 2.1, 1.28]], MK_K2_WALL)
	# A second line of ducts and covered vents sits nearer the court.
	_mk_plant(top, [[11.8, -8.1, 2.4, 1.3, 0.55], [26.4, -8.7, 2.5, 1.2, 0.72],
		[32.1, -8.4, 2.15, 1.25, 0.57], [47.5, -9.1, 1.65, 1.5, 0.74]], MK_FELT.lightened(0.22))
	var south := _mk_front(MK_K2, 5)
	cols = kit_rhythm(0.9, south - 0.9, [1, 1.2, 1, -0.45, 1.15, 1, 1, 1.15, 0.95])
	_mk_k2_street(south, cols, [1, 4, 6], [0, 1, 2, 4, 5, 6], 4)
	_mk_plant(top, [[8.3, -5.0, 2.4, 1.3, 0.65], [16.5, -5.1, 2.9, 1.4, 0.58],
		[24.3, -6.4, 2.6, 2.2, 1.28]], MK_K2_ACCENT)
	for edge: int in [12, 14]:
		var court_width := _mk_front(MK_K2, edge)
		_kquad(0.09, court_width - 0.09, _g - 0.65, _g + top - 0.26, 0.028, Color("#b4937d"))
	_mk_yard(MK_K2, {1: 4, 12: 3, 14: 5, 15: 2}, _mk_sills(5.15, 3.55, 6), Vector2(1.48, 1.54))


func _mk_k2_street(width: float, cols: Array[float], balcony: Array, shops: Array, gate: int,
		parapet := MK_K2_ACCENT) -> void:
	var g := _g
	_kquad(0.08, width - 0.08, g - 0.65, g + 4.38, 0.064, MK_K2_ACCENT)
	kit_ledge(0.1, width - 0.1, g + 4.32, 0.23, MK_K2_WALL.lightened(0.18), 0.23)
	kit_ledge(0.1, width - 0.1, g + 25.85, 0.38, MK_K2_WALL.lightened(0.15), 0.3)
	kit_shade(0.12, width - 0.12, g + 25.85, 0.28, MK_K2_WALL)
	for floor in 6:
		var y := g + 4.5 + 3.49 * floor
		for j in cols.size():
			var u := cols[j]
			if j in balcony:
				if parapet != MK_K2_ACCENT:  # the church side is one dark grid of balconies
					_kquad(u - 1.36, u + 1.36, y + 0.3, y + 2.9, 0.035, Color("#3a4048"))
					kit_panes([u], [y + 0.6], 1.9, 1.75, MK_HOUSE_GLASS, 0.07)
				else:
					kit_casement(u, y + 0.24, 2.18, 0.87, MK_WHITE, MK_HOUSE_GLASS, Bars.THIRDS, false)
				kit_balcony_run(u - 1.15, u + 1.15, y + 0.18, Rail.SOLID, parapet, MK_K2_WALL.lightened(0.1), 0.8, MK_K2_WALL)
			else:
				kit_casement(u, y + 0.75, 1.56, 0.76, MK_WHITE, MK_HOUSE_GLASS, Bars.MULLION)
	kit_face(0.064)
	for j: int in shops:
		if j == gate:
			kit_gateway(cols[j], g - 0.12, 3.5, 1.05, MK_K2_WALL, false)
		else:
			var awning := Color("#85816b") if j % 3 == 1 else Color.TRANSPARENT
			kit_shopfront(cols[j], g + 0.05, g + 3.06, 1.13, PAL_DARK_STEEL, MK_HOUSE_GLASS, MK_K2_ACCENT.darkened(0.17), awning)
	kit_face(0.0)


## Kredytowa 4: two sheet ridges around the court, a pale rusticated front and a court pediment.
func _build_kredytowa_4(_site: Dictionary) -> void:
	_g = _ground_under(MK_K4)
	var eave := 23.5
	_mk_shell(MK_K4, eave, MK_K4_WALL)
	var width := _mk_front(MK_K4, 36)
	_mk_folded_roof(MK_K4, eave, [Vector2(-0.5, eave), Vector2(0.0, eave), Vector2(7.2, 27.25),
		Vector2(14.0, 24.3), Vector2(26.7, 24.3), Vector2(34.5, 27.2), Vector2(38.8, eave), Vector2(64.0, eave)], Color("#6b7074"), MK_K4_WALL)
	for u: float in [3.5, 10.8, 18.2, 22.4]:
		kit_chimney(u, -7.0, _g + 26.7, 1.40, Color("#b3a295"), 1.1, MK_FELT)
	for u: float in [0.8, 7.5, 14.9]:
		kit_chimney(u, -34.1, _g + 26.25, 1.32, Color("#b0a091"), 1.12, MK_FELT)
	var cols := kit_rhythm(0.72, width - 0.72, [1.00, 0.9, -0.23, 1.1, 1.06, 1.12, -0.23, 0.9, 1.0])
	_mk_k4_main(width, eave, cols)
	_mk_front(MK_K4, 37)
	for u: float in [7.3, 17.4, 29.2]:
		_kbox(u - 0.32, u + 0.32, -0.08, 0.29, _g + 21.6, _g + 25.1, MK_K4_TRIM)
	# The court turns its rounded corner to the camera: tall windows in white surrounds all the way round.
	var court_edges := {3: 2, 7: 5, 9: 2, 12: 5, 20: 1, 27: 3}
	for edge in range(13, 27):
		var wide := MK_K4[edge].distance_to(MK_K4[(edge + 1) % MK_K4.size()])
		if wide > 1.9 and not court_edges.has(edge):
			court_edges[edge] = maxi(1, roundi(wide / 3.0))
	_mk_yard(MK_K4, court_edges, _mk_sills(4.85, 3.45, 5), Vector2(1.16, 2.05), "flats_warm", MK_WHITE)
	var court := _mk_front(MK_K4, 12)
	kit_pediment(court * 0.58, 2.1, _g + eave - 0.04, 1.26, MK_K4_TRIM, MK_FELT, 0.2, Color("#9b6558"), 0.12)


func _mk_k4_main(width: float, eave: float, cols: Array[float]) -> void:
	var g := _g
	var base := Color("#9c9488")
	_kquad(0.05, width - 0.05, g - 0.55, g + 4.85, 0.025, base)
	kit_face(0.025)
	kit_bands(0.05, width - 0.05, g + 0.74, g + 4.62, 0.53, base)
	for k in cols.size():
		var u := cols[k]
		if k == 3:
			kit_face(0.065)
			kit_gateway(u, g - 0.04, 2.88, 1.18, MK_K4_TRIM)
			kit_face(0.025)
		else:
			kit_face(0.065)
			kit_shop_pane(u, g + 0.22, g + 3.98, 0.98, PAL_DARK_STEEL, MK_HOUSE_GLASS, Color("#dfbd88"))
			kit_face(0.025)
	kit_face(0.0)
	kit_ledge(0.12, width - 0.12, g + 4.8, 0.33, MK_K4_TRIM, 0.34)
	kit_ledge(0.12, width - 0.12, g + 8.53, 0.14, MK_K4_TRIM, 0.23)
	kit_ledge(0.15, width - 0.15, g + eave - 0.55, 0.45, MK_K4_TRIM, 0.68)
	kit_shade(0.15, width - 0.15, g + eave - 0.55, 0.42, MK_K4_WALL)
	kit_ledge(0.19, width - 0.19, g + eave - 0.065, 0.11, Color("#a88473"), 0.32)
	for u: float in [(cols[1] + cols[2]) * 0.5, (cols[4] + cols[5]) * 0.5]:
		_kquad(u - 0.16, u + 0.16, g + 8.90, g + eave - 1.1, 0.075, MK_K4_TRIM.darkened(0.10))
	for floor in 5:
		var y := g + 5.2 + 3.52 * floor
		for k in cols.size():
			var u := cols[k]
			var head := Head.LINTEL if floor in [0, 2] else Head.NONE
			if floor == 1:
				head = Head.GABLE if k in [0, 3, 6] else Head.HOOD
			kit_tenement_window(u, y + 0.28, 2.0 if floor < 4 else 1.64, 0.69, MK_WHITE, MK_K4_TRIM, head, MK_HOUSE_GLASS)
			if floor in [0, 2] and k in [0, 3, 6]:
				kit_balcony_run(u - 1.0, u + 1.0, y + 0.21, Rail.IRON, PAL_IRON, base, 0.65)


## Kredytowa 8: narrow pilasters between long balcony bands and glazed roof monitors.
func _build_kredytowa_8(_site: Dictionary) -> void:
	_g = _ground_under(MK_K8)
	var deck := 21.95
	_mk_shell(MK_K8, deck, MK_K8_WALL, MK_FELT)
	var west := _mk_front(MK_K8, 5)
	_mk_k8_street(west, [0.72, 1.2, 1.22, 1.1, -0.65, 1.18, 1.15, 1.12, -0.65, 1.18, 1.16, 1.18, 0.83],
			[0, 4, 8], [Vector2i(1, 3), Vector2i(5, 7), Vector2i(9, 10)], deck)
	var monitors := [[4.5, -4.8, 3.2, 4.1, 0.8], [24.0, -5.5, 4.5, 4.9, 0.9], [44.9, -5.6, 4.2, 4.3, 0.85]]
	_mk_plant(deck, monitors, Color("#919597"))
	for roof_box: Array in monitors:
		var u: float = roof_box[0]
		kit_face(float(roof_box[1]) + float(roof_box[3]) * 0.5)
		kit_panes(kit_rhythm(u - 1.3, u + 1.3, [1, 1, 1, 1, 1]), [_g + deck + 0.24], 0.37, 0.26, PAL_GLASS_DARK, 0.04, false)
	kit_face(0.0)
	_mk_plant(deck, [[8.7, -6.5, 0.78, 4.0, 0.53], [14.0, -5.5, 0.8, 4.8, 0.52],
		[18.8, -5.8, 0.8, 3.45, 0.61], [30.3, -5.55, 0.81, 3.3, 0.55],
		[35.2, -6.25, 0.74, 4.35, 0.63], [39.4, -5.4, 0.78, 3.3, 0.53]], Color("#757b80"))
	var south := _mk_front(MK_K8, 4)
	_mk_k8_street(south, [0.8, 1.1, 1.08, 0.9, -0.45, 1.0, 1.02, 0.92, 0.79],
			[2, 5], [Vector2i(0, 1), Vector2i(3, 4), Vector2i(6, 7)], deck)
	_mk_plant(deck, [[7.4, -6.5, 4.2, 3.0, 0.58], [15.0, -6.1, 4.3, 3.4, 0.74],
		[24.6, -5.9, 4.8, 2.9, 0.86]], Color("#757b80"))
	_mk_yard(MK_K8, {0: 2, 2: 2, 6: 2, 7: 12}, _mk_sills(1.15, 3.2, 6), Vector2(1.5, 1.45))


func _mk_k8_street(width: float, weights: Array, piers: Array, bands: Array, deck: float) -> void:
	var cols := kit_rhythm(1.1, width - 1.1, weights)
	var bay := width / float(weights.size())
	var g := _g
	_kquad(0.08, width - 0.08, g - 0.6, g + 4.65, 0.064, MK_K8_PIER)
	kit_ledge(0.1, width - 0.1, g + 4.58, 0.25, MK_K8_WALL, 0.65)
	kit_shade(0.1, width - 0.1, g + 4.58, 0.4, MK_K8_PIER, 0.09)
	kit_ledge(0.1, width - 0.1, g + deck - 0.55, 0.28, MK_K8_WALL.lightened(0.13), 0.36)
	kit_face(0.064)
	for k in cols.size():
		var u := cols[k]
		if k in piers:
			kit_gateway(u, g + 0.04, 3.67, minf(0.94, bay * 0.28), MK_K8_WALL, false)
		else:
			var awning := Color("#7e4842") if (width > 40.0 and k == cols.size() - 2) else Color.TRANSPARENT
			kit_shopfront(u, g + 0.02, g + 3.46, bay * 0.37, PAL_DARK_STEEL, MK_HOUSE_GLASS, MK_K8_PIER.darkened(0.18), awning)
	kit_face(0.0)
	for k in cols.size():
		var u := cols[k]
		if k in piers:
			_kquad(u - bay * 0.32, u + bay * 0.32, g + 4.84, g + deck - 0.72, 0.046, MK_K8_PIER.lightened(0.2))
		for level in 5:
			var y := g + 4.9 + 3.23 * level
			if k in piers:
				kit_face(0.046)
				kit_casement(u, y + 0.73, 1.52, 0.50, MK_WHITE, MK_HOUSE_GLASS, Bars.TEE, false)
				kit_face(0.0)
			else:
				kit_casement(u, y + 0.21, 2.08, bay * 0.30, MK_WHITE, MK_HOUSE_GLASS, Bars.THIRDS, false)
	for span: Vector2i in bands:
		var low := maxf(0.25, cols[span.x] - bay * 0.38)
		var high := minf(width - 0.25, cols[span.y] + bay * 0.38)
		for level in 5:
			var y := g + 5.03 + 3.23 * level
			kit_balcony_run(low, high, y, Rail.SCREEN, Color("#77796e"), MK_K8_PIER, 1.03, MK_K8_WALL)


## Plac Małachowskiego 1: the surviving tall school house, the yellow crossbar and the gym.
func _build_plac_malachowskiego_1(_site: Dictionary) -> void:
	_g = _ground_under(MK_REJ_BAR)
	var older := Color("#d3cdc4")
	var modern := Color("#d6cc9c")
	var metal := Color("#778388")
	var old_top := 24.4
	var bar_top := 14.05
	var gym_top := 8.25
	_mk_shell(MK_REJ_BAR, bar_top, modern, metal)
	_mk_shell(MK_REJ_OLD, old_top, older, metal.darkened(0.13))
	_mk_shell(MK_REJ_HALL, gym_top, Color("#b2b0a2"), MK_FELT)
	var width := _mk_front(MK_REJ_OLD, 8, "office_rows")
	var cols := kit_rhythm(0.45, width - 0.45, [1.12, 1, 0.88, 1.05])
	var lunette := width * 0.48
	for k in 6:
		var left := float(k) * PI / 6.0
		var right := float(k + 1) * PI / 6.0
		var spring := _g + 21.0
		_ktri(lunette, spring, lunette + cos(left) * 1.40, spring + sin(left) * 1.40,
				lunette + cos(right) * 1.40, spring + sin(right) * 1.40, 0.04, MK_WHITE)
		_ktri(lunette, spring, lunette + cos(left) * 1.18, spring + sin(left) * 1.18,
				lunette + cos(right) * 1.18, spring + sin(right) * 1.18, 0.085, Color("#a8a291"))
	kit_ledge(lunette - 1.55, lunette + 1.55, _g + 20.84, 0.16, MK_WHITE, 0.22)
	kit_ledge(0.12, width - 0.12, _g + old_top - 0.62, 0.34, older.lightened(0.20), 0.45)
	kit_shade(0.12, width - 0.12, _g + old_top - 0.62, 0.32, older)
	for level in 5:
		for bay in cols.size():
			var y := _g + 5.5 + 3.26 * level
			kit_casement(cols[bay], y, 1.9, 0.71, MK_WHITE, MK_HOUSE_GLASS, Bars.TEE, true, older.lightened(0.12))
	kit_gateway(cols[1], _g - 0.09, 3.18, 1.04, older.lightened(0.2))
	_mk_plant(old_top, [[4.1, -4.1, 2.6, 2.5, 0.75], [9.4, -5.7, 2.7, 2.8, 0.7],
		[12.3, -8.7, 2.1, 2.1, 0.55]], metal.darkened(0.22))
	_mk_yard(MK_REJ_OLD, {0: 1, 1: 3, 5: 3, 11: 4}, _mk_sills(1.55, 3.65, 6), Vector2(1.42, 2.0), "office_rows")
	var classroom_rows := _mk_sills(1.35, 3.18, 4)
	var classrooms := {0: 3, 1: 5, 3: 8, 4: 2, 7: 11}
	for edge: int in classrooms:
		width = _mk_front(MK_REJ_BAR, edge, "office_rows")
		var groups: Array = []
		groups.resize(classrooms[edge])
		groups.fill(1.0)
		var sash_width := minf(0.54, (width - 0.8) / float(groups.size()) * 0.22)
		for u: float in kit_rhythm(0.4, width - 0.4, groups):
			kit_panes([u - sash_width - 0.08, u, u + sash_width + 0.08], classroom_rows, sash_width, 1.56, MK_HOUSE_GLASS)
	_mk_front(MK_REJ_BAR, 7, "office_rows")
	_mk_plant(bar_top, [[4.5, -4.2, 2.8, 1.1, 0.48], [13.6, -4.4, 2.4, 1.0, 0.55],
		[22.5, -4.1, 2.8, 1.35, 0.42], [30.1, -4.2, 2.5, 1.15, 0.45],
		[39.6, -4.6, 2.2, 1.2, 0.5], [43.3, -4.3, 2.6, 1.2, 0.4]], metal)
	# The newer GUGiK orthophoto shows two banks of panels on the east classroom roof.
	_mk_front(MK_REJ_BAR, 3, "office_rows")
	kit_solar_rack(3.1, 24.5, -7.8, -5.1, _g + bar_top - 0.04, 10, Color("#4e6271"), metal, 0.9, 0.08)
	kit_solar_rack(3.1, 24.5, -4.7, -2.0, _g + bar_top - 0.04, 10, Color("#4e6271"), metal, 0.9, 0.08)
	_mk_yard(MK_REJ_HALL, {3: 6, 4: 2}, _mk_sills(3.35, 0.0, 1), Vector2(2.45, 2.55), "office_rows")
	width = _mk_front(MK_REJ_HALL, 5, "office_rows")
	_kquad(0.6, width - 0.6, _g + 3.0, _g + 6.3, 0.03, Color("#878a84"))
	kit_face(0.03)
	kit_panes(kit_rhythm(0.75, width - 0.75, [1, 1, 1, 1, 1, 1, 1]), [_g + 3.36], 3.33, 2.52, MK_HOUSE_GLASS)
	kit_face(0.0)
	_mk_plant(gym_top, [[5.0, -3.7, 1.6, 1.3, 0.38], [17.2, -6.1, 1.9, 1.1, 0.44]], MK_FELT.lightened(0.15))
	_mk_plant(gym_top, [[27.2, -4.0, 3.3, 0.82, 0.45], [27.2, -6.0, 3.3, 0.82, 0.45]], MK_WHITE.darkened(0.19))


## Królewska 23: a pair of projecting bays and a high, pale stair head against the roof felt.
func _build_krolewska_23(_site: Dictionary) -> void:
	_g = _ground_under(MK_K23)
	var wall := Color("#d8c7b4")
	var trim := Color("#ebe0d0")
	var frame := Color("#e9e5da")
	var deck := 29.25
	_mk_shell(MK_K23, deck, wall, MK_FELT)
	var width := _mk_front(MK_K23, 16)
	var g := _g
	var cols := kit_rhythm(0.75, width - 0.65, [1, 1, 0.94, -0.37, 1.03, 1])
	_mk_k23_trim(width, deck, wall, trim)
	_mk_k23_bays(cols, wall, trim, frame, [1], 5)
	kit_face(0.035)
	kit_gateway(cols[3], g - 0.08, 3.1, 0.9, trim)
	kit_face(0.0)
	_mk_plant(deck, [[7.1, -6.2, 3.1, 2.9, 1.3], [3.1, -5.1, 1.7, 1.35, 0.62],
		[4.7, -13.5, 2.3, 1.5, 0.62], [6.8, -18.9, 2.8, 2.0, 0.63],
		[10.3, -23.0, 2.65, 1.68, 0.68]], MK_FELT.lightened(0.16))
	_mk_plant(deck, [[10.6, -8.4, 2.8, 2.9, 2.66]], trim)
	_mk_plant(deck + 2.66, [[10.6, -8.4, 2.92, 3.02, 0.18]], MK_FELT)
	# The long west facade is lightly faceted on the map where the oriels spring.
	for frontage: Array in [[9, [1.00, 1.16, 1.00, 1.08], [2]], [11, [1.02, 1.04, 1.03], [1]], [12, [0.9], []]]:
		var edge: int = frontage[0]
		width = _mk_front(MK_K23, edge)
		cols = kit_rhythm(0.25, width - 0.25, frontage[1])
		_mk_k23_trim(width, deck, wall, trim)
		_mk_k23_bays(cols, wall, trim, frame, frontage[2], 5)
	# The northern east wall is blank; the recess beside it holds an open stack of balconies.
	_mk_yard(MK_K23, {6: 2, 7: 2}, _mk_sills(2.0, 4.05, 6), Vector2(1.04, 1.75))
	width = _mk_front(MK_K23, 4)
	for y: float in _mk_sills(5.6, 3.35, 7):
		_kquad(0.5, width - 0.5, y, y + 2.45, 0.03, Color("#3d4249"))
		kit_balcony_run(0.4, width - 0.4, y - 0.05, Rail.SOLID, wall.lightened(0.12), trim, 1.3, wall)


func _mk_k23_trim(width: float, deck: float, wall: Color, trim: Color) -> void:
	var g := _g
	_kquad(0.1, width - 0.1, g - 0.65, g + 4.25, 0.035, wall.darkened(0.17))
	kit_ledge(0.10, width - 0.10, g + 4.22, 0.24, trim, 0.28)
	kit_ledge(0.11, width - 0.11, g + 25.35, 0.28, trim, 0.35)
	kit_ledge(0.12, width - 0.12, g + deck - 0.46, 0.29, trim, 0.28)
	kit_shade(0.12, width - 0.12, g + deck - 0.46, 0.29, wall)


func _mk_k23_bays(cols: Array[float], wall: Color, trim: Color, frame: Color, oriels: Array, floors: int) -> void:
	for k in cols.size():
		var u := cols[k]
		if k in oriels:
			# The return bends back to the wall on both shoulders of the projecting bay.
			var projection := _lpoly([[u - 1.18, -0.06], [u + 1.18, -0.06], [u + 1.15, 0.51],
				[u + 0.69, 0.98], [u - 0.69, 0.98], [u - 1.15, 0.51]])
			_prism(projection, _g + 4.9, _g + 25.2, wall.lightened(0.08), trim, M_STONE, M_STONE)
			kit_face(0.98)
			kit_casements([u], _mk_sills(5.80, 4.0, floors), 2.10, 0.55, frame, MK_HOUSE_GLASS, Bars.TEE)
			kit_face(0.0)
		else:
			for floor in floors:
				var y := _g + 5.8 + 4.0 * floor
				var head := Head.LINTEL if floor in [0, 3] else Head.NONE
				kit_tenement_window(u, y, 2.14, 0.56, frame, trim, head, MK_HOUSE_GLASS)
		kit_casement(u, _g + 26.42, 1.53, 0.51, frame, MK_HOUSE_GLASS, Bars.MULLION)


## Kredytowa 6: wide triple sashes at the street, green roofs and open service courts behind.
func _build_kredytowa_6(_site: Dictionary) -> void:
	_g = _ground_under(MK_K6)
	var wall := Color("#c3b7a8")
	var yard := Color("#bfa68e")
	var eave := 20.5
	_mk_shell(MK_K6, eave, wall)
	var width := _mk_front(MK_K6, 4)
	_mk_folded_roof(MK_K6, eave, [Vector2(-0.3, eave), Vector2(0.1, eave), Vector2(6.9, 22.3),
		Vector2(13.5, 21.6), Vector2(29.0, 21.7), Vector2(45.5, 22.7), Vector2(55.0, 21.0),
		Vector2(78.0, 21.0)], MK_GREEN, wall)
	_mk_k6_main(width, eave, wall)
	_mk_plant(21.68, [[8.1, -10.2, 6.6, 2.6, 1.1], [20.7, -9.0, 3.0, 1.9, 0.67]], Color("#c6c3b1"))
	_mk_front(MK_K6, 18)
	_mk_plant(21.6, [[2.2, -3.7, 1.8, 1.3, 1.0]], MK_GREEN.darkened(0.22))
	_mk_plant(21.6, [[5.9, -5.0, 2.8, 2.3, 1.35]], Color("#c6c3b1"))
	_mk_plant(22.95, [[5.9, -5.0, 1.9, 1.6, 0.55]], MK_GREEN.darkened(0.11))
	_mk_yard(MK_K6, {0: 2, 6: 5, 7: 2, 10: 2, 11: 3, 13: 2, 15: 4, 17: 4, 21: 1, 22: 3, 26: 2},
			_mk_sills(1.35, 3.55, 5), Vector2(1.78, 1.57))
	_mk_k6_outbuildings(yard)


func _mk_k6_main(width: float, eave: float, wall: Color) -> void:
	var cols := kit_rhythm(0.7, width - 0.7, [1, 1, 1.14, 1.12, 1.03, 1, 0.93])
	var g := _g
	var plinth := Color("#47443e")
	_kquad(0.08, width - 0.08, g - 0.6, g + 4.12, 0.035, plinth)
	kit_face(0.035)
	for k in cols.size():
		if k == 3:
			kit_gateway(cols[k], g - 0.02, 3.55, 1.37, wall, false)
		else:
			kit_shopfront(cols[k], g + 0.04, g + 3.37, 1.48, plinth.lightened(0.24), MK_HOUSE_GLASS, plinth.lightened(0.12))
	kit_face(0.0)
	kit_ledge(0.14, width - 0.14, g + 4.10, 0.21, wall.lightened(0.11), 0.20)
	kit_ledge(0.14, width - 0.14, g + eave - 0.26, 0.24, wall.lightened(0.14), 0.27)
	for floor in 5:
		var y := g + 5.25 + 3.02 * floor
		for u: float in cols:
			kit_casement(u, y, 1.53, 1.11, MK_WHITE, MK_HOUSE_GLASS, Bars.THIRDS)
			_kquad(u - 1.13, u + 1.13, y - 0.62, y - 0.16, 0.065, wall.darkened(0.10))


func _mk_k6_outbuildings(wall: Color) -> void:
	var foot := _g
	_g = _ground_under(MK_K6_RETURN)
	_mk_shell(MK_K6_RETURN, 4.55, wall, Color("#6c7980"))
	_mk_yard(MK_K6_RETURN, {1: 6, 5: 7}, _mk_sills(1.44, 0.0, 1), Vector2(1.3, 1.35))
	_g = _ground_under(MK_K6_GARAGES)
	_mk_shell(MK_K6_GARAGES, 3.5, Color("#a29788"), Color("#5b5b5a"))
	_mk_yard(MK_K6_GARAGES, {4: 3, 7: 2, 11: 7}, _mk_sills(1.15, 0.0, 1), Vector2(1.28, 1.08), "public_dark")
	_g = _ground_under(MK_K6_ANNEX)
	_mk_shell(MK_K6_ANNEX, 3.8, wall.darkened(0.07), Color("#747778"))
	_mk_yard(MK_K6_ANNEX, {0: 3, 1: 2}, _mk_sills(1.25, 0.0, 1), Vector2(1.05, 1.21))
	_g = _ground_under(MK_K6_SERVICE)
	_mk_shell(MK_K6_SERVICE, 2.95, Color("#9e9186"), Color("#615a58"))
	var width := _mk_front(MK_K6_SERVICE, 2, "public_dark")
	kit_door(width * 0.52, _g - 0.03, 2.08, 0.8, PAL_GREY_STONE, PAL_DARK_STEEL)
	_g = foot
