extends "res://scripts/landmarks/shared.gd"
## Whole buildings for the Towarowa, Karowa, Solec, Żurawia and Kijowska sites.

## Exact first two vertices of the OSM rings in the sector index and the full map.
## The bake keeps these parts by their centres, since building array indices are not stable there.
const ROW_234_OUTLINES := {
	"m21": [Vector4(-2940.1, -52.5, -2933.2, -53.6), Vector4(-2907.5, -5.4, -2906.6, 1.3)],
	"m22": [Vector4(-197.9, -1190.4, -198.2, -1190.8), Vector4(-129.6, -1271.1, -118.3, -1281.2),
			Vector4(-171.0, -1196.0, -169.5, -1197.3), Vector4(-131.7, -1267.7, -124.9, -1260.2),
			Vector4(-146.3, -1255.9, -137.6, -1245.3)],
	"m23": [Vector4(477.4, -178.8, 465.2, -169.9), Vector4(437.8, -149.6, 440.3, -151.5),
			Vector4(464.1, -133.3, 455.0, -126.5)],
	"m24": [Vector4(-476.0, 619.6, -501.9, 627.3),
			Vector4(-608.8, 692.5, -582.7, 684.6), Vector4(-503.6, 670.7, -505.4, 671.2)],
	"m25": [Vector4(1297.0, -1791.3, 1305.5, -1799.1), Vector4(1315.5, -1807.5, 1324.4, -1798.3),
			Vector4(1265.5, -1772.2, 1263.8, -1758.6), Vector4(1343.4, -1811.6, 1343.8, -1810.7)],
}

const ROW_234_COURT_CUTS := {
	"m21": [Vector2(-2922.8, 17.4), Vector2(-2928.83, 6.99)],
	"m23": [Vector2(451.0, -153.6), Vector2(456.54, -157.04)],
	"m24": [Vector2(-541.9, 656.4)],
}


func _find_row_234() -> void:
	var outlines := {}
	for building: Dictionary in data.get("buildings", data.get("site_parts", [])):
		var points: Array = building["p"]
		if points.size() >= 6:
			outlines[Vector4(points[0], points[1], points[2], points[3])] = points
	for key: String in ROW_234_OUTLINES:
		var rings: Array[PackedVector2Array] = []
		for anchor: Vector4 in ROW_234_OUTLINES[key]:
			if outlines.has(anchor):
				rings.append(_pts(outlines[anchor]))
		if rings.size() != ROW_234_OUTLINES[key].size():
			continue
		var zone := rings.duplicate()
		# Bent OSM rings and their GUGiK runs can have different centres outside the walls.
		for centre: Vector2 in ROW_234_COURT_CUTS.get(key, []):
			zone.append(_square(centre, 0.6))
		_add_site(key, zone)
		sites[-1]["rings"] = rings


func _build_row_234(site: Dictionary) -> void:
	_g = _ground_under(site["rings"][0])
	_mode = M_STONE
	match site["key"]:
		"m21":
			_build_m21()
		"m22":
			_build_m22()
		"m23":
			_build_m23()
		"m24":
			_build_m24()
		"m25":
			_build_m25(site["rings"])


func _row234_shell(ring: PackedVector2Array, height: float, wall: Color, roof: Color) -> void:
	_prism(ring, _g - 1.2, _g + height, wall, roof)
	_collide(ring)


func _build_m21() -> void:
	var origin := Vector2(-2948.1, 1.7)
	kit_front(origin, origin + Vector2(0.985, -0.173))
	var axis := _a
	var wall := Color("#acaeae")
	var nose := _lpoly([[12.5, -37.5], [17.3, -52.0], [24.2, -51.9], [28.8, -37.5]])
	var wedge := _lpoly([[0.0, 0.0], [12.5, -37.5], [28.8, -37.5], [41.2, 0.0]])
	var bar := _lpoly([[0.0, 0.0], [41.2, 0.0], [41.0, 8.0], [0.1, 8.3]])
	var hall := _lpoly([[22.2, 8.15], [41.0, 8.0], [43.2, 42.3], [24.0, 43.3]])
	_row234_shell(nose, 6.5, wall, Color("#77797a"))
	_row234_shell(wedge, 7.4, wall, Color("#686b70"))
	_row234_shell(bar, 11.0, Color("#536471"), Color("#555b68"))
	_row234_shell(hall, 7.2, wall, Color("#433f42"))
	_lbox(20.6, -13.2, 5.25, 11.5, _g + 7.4, _g + 10.6, Color("#515661"), M_STONE, Color("#433f42"))
	_cap(_lrect(Rect2(25.0, 33.0, 8.2, 8.4)), _g + 7.24, Color("#6b4f50"))
	var coping := Color("#c4c7c4")
	_strip(_inset_ring(nose, 0.3), nose, _g + 6.54, coping)
	_strip(_inset_ring(wedge, 0.3), wedge, _g + 7.44, coping)
	_lbox(35.1, 12.65, 2.4, 2.2, _g + 7.2, _g + 8.15, wall, M_STONE, Color("#c4c5c7"))

	_dress_m21(origin, axis, wall)


func _build_m22() -> void:
	var origin := Vector2(-212.6, -1227.9)
	kit_front(origin, origin + Vector2(0.780, -0.625))
	var axis := _a
	var wall := Color("#e9e5d9")
	var tile := Color("#8f3b35")
	# Eaves share the same level. Each wing's ridge runs into the spine to form a valley.
	var spine := _lpoly([[82.3, 29.6], [98.8, 29.4], [98.8, 42.7], [114.9, 42.7],
			[114.9, 54.6], [98.8, 54.7], [98.8, 71.2], [115.8, 71.2], [115.8, 87.8],
			[104.2, 87.8], [104.2, 86.5], [82.3, 86.5]])
	_row234_shell(spine, 14.5, wall, Color.TRANSPARENT)
	_row234_shell(_lpoly([[88.0, 17.9], [106.9, 17.4], [107.7, 29.4], [88.6, 29.6]]),
			14.5, wall, Color.TRANSPARENT)
	_hip(90.55, 58.0, 8.25, 28.5, _g + 14.5, 5.7, tile)
	_hip(97.9, 24.3, 9.7, 6.9, _g + 14.5, 4.7, tile.darkened(0.03))
	_hip(103.7, 48.65, 11.2, 5.95, _g + 14.5, 4.7, tile)
	_hip(104.1, 79.3, 11.7, 8.2, _g + 14.5, 6.0, tile)
	_m22_gable(tile.darkened(0.03))
	_row234_shell(_lrect(Rect2(98.7, 29.3, 10.7, 13.5)), 13.8, Color("#829c9b"), Color("#bdb6ab"))
	_row234_shell(_lpoly([[1.0, 32.9], [64.3, 33.0], [64.3, 48.8], [12.5, 48.7],
			[12.5, 50.9], [1.0, 50.9]]), 15.8, wall, Color("#716c72"))
	_row234_shell(_lpoly([[64.3, 33.0], [72.4, 33.4], [72.4, 38.4], [82.3, 38.4],
			[82.3, 46.1], [70.1, 46.1], [70.1, 48.8], [64.3, 48.8]]),
			13.1, wall, Color("#7f8083"))
	_row234_shell(_lpoly([[-12.0, 38.0], [0.0, 37.9], [0.0, 0.0], [14.6, 0.0],
			[14.6, 32.9], [1.0, 32.9], [1.0, 50.9], [-8.6, 50.9], [-8.6, 48.6], [-12.0, 48.6]]),
			14.8, wall, Color("#aaa8a5"))
	_row234_shell(_lrect(Rect2(-8.4, 50.9, 22.9, 11.1)), 4.4, wall, Color("#9d9c96"))
	_row234_shell(_lpoly([[69.2, 19.6], [88.0, 19.5], [88.7, 29.6], [89.3, 38.4],
			[72.4, 38.4], [72.4, 33.4], [69.4, 33.3]]), 5.2, wall, Color("#4f5056"))
	_row234_shell(_lrect(Rect2(65.5, 19.6, 3.7, 13.6)), 4.2, wall, Color("#5b5d63"))
	_lbox(55.6, 42.4, 3.5, 4.3, _g + 15.8, _g + 17.5, wall, M_STONE, Color("#8b8685"))
	_lbox(44.7, 42.2, 2.85, 2.1, _g + 15.8, _g + 16.55, wall, M_STONE, Color("#827d83"))
	_lbox(59.2, 35.1, 1.1, 1.1, _g + 15.8, _g + 19.5, wall, M_STONE, Color("#c0bbb0"))

	# The lift tower by the old block's eaves, the set-back floor on the crosswing, and the plant on the
	# ward's roof: what tells this roof from above (3D view, 2026-12-24).
	_lbox(77.3, 42.3, 3.2, 3.5, _g + 13.1, _g + 20.2, wall, M_STONE, Color("#8b8f92"))
	_lbox(10.3, 16.6, 3.3, 13.7, _g + 14.8, _g + 17.4, Color("#d9d8d2"), M_STONE, Color("#aaa8a5"))
	for unit: Array in [[52.0, 37.2, 2.6, 1.5], [47.5, 45.4, 1.6, 2.2], [40.0, 38.6, 2.4, 1.3],
			[34.5, 44.6, 1.5, 1.5], [28.0, 37.4, 2.2, 1.4], [24.0, 45.0, 1.4, 2.0]]:
		_lbox(unit[0], unit[1], unit[2] * 0.5, unit[3] * 0.5, _g + 15.8, _g + 16.7, Color("#d3d5d4"), M_STONE, Color("#b9bdbd"))
	for at: Array in [[92.0, 33.0], [88.4, 52.0], [92.4, 66.0], [88.4, 79.0]]:
		_lbox(at[0], at[1], 0.55, 0.8, _g + 16.5, _g + 21.6, wall, M_STONE, Color("#8b8f92"))

	_dress_m22(origin, axis, wall)


## The white gable on the inland end of the north arm: a low arch of plaster in the hip (3D view of the
## reel's camera, 2026-12-24), its tiled top running back into the roof.
func _m22_gable(tile: Color) -> void:
	const FACE := 88.25   # the wall's plane, a hand's width before the hip's foot
	const ARCH := [[-4.4, 0.0], [-3.4, 1.35], [-1.9, 2.35], [0.0, 2.75], [1.9, 2.35], [3.4, 1.35], [4.4, 0.0]]
	var mid := 23.75
	var y := _g + 14.5
	var out := Vector3(-_a.x, 0.0, -_a.y)
	var foot := _w(FACE, mid)
	for i in ARCH.size() - 1:
		var a := _w(FACE, mid + float(ARCH[i][0]))
		var b := _w(FACE, mid + float(ARCH[i + 1][0]))
		var ya := y + float(ARCH[i][1])
		var yb := y + float(ARCH[i + 1][1])
		_tri(Vector3(foot.x, y, foot.y), Vector3(a.x, ya, a.y), Vector3(b.x, yb, b.y), out, Color("#e9e5d9"),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		# back to where the hip (4.7 m over 6.75 m) reaches the same height
		var ra := _w(FACE + 0.25 + float(ARCH[i][1]) * 1.44, mid + float(ARCH[i][0]))
		var rb := _w(FACE + 0.25 + float(ARCH[i + 1][1]) * 1.44, mid + float(ARCH[i + 1][0]))
		var p := Vector3(a.x, ya, a.y)
		var q := Vector3(b.x, yb, b.y)
		var n := (q - p).cross(Vector3(ra.x, ya, ra.y) - p + Vector3(rb.x, yb, rb.y) - q).normalized()
		_quad(p, q, Vector3(rb.x, yb, rb.y), Vector3(ra.x, ya, ra.y), n if n.y > 0.0 else -n, tile)


func _build_m23() -> void:
	var origin := Vector2(393.5, -133.2)
	kit_front(origin, origin + Vector2(0.804, -0.595))
	var axis := _a
	var wall := Color("#ada39a")
	var roof := Color("#55535a")
	var comb := _lpoly([[0.0, 0.0], [107.6, -0.1], [112.0, 13.1], [110.3, 13.6],
			[114.2, 25.4], [116.0, 24.9], [118.5, 32.1], [102.8, 32.8], [96.9, 16.0],
			[89.1, 17.0], [88.6, 14.7], [79.5, 13.2], [79.1, 16.3], [76.2, 16.4],
			[75.3, 13.3], [56.3, 13.4], [56.5, 20.7], [58.6, 21.8], [58.6, 26.3],
			[56.8, 26.3], [56.9, 34.8], [45.3, 35.1], [45.3, 28.9], [43.8, 21.6],
			[43.8, 16.9], [45.4, 15.2], [45.4, 13.2], [28.8, 13.1], [28.8, 15.6],
			[25.6, 16.3], [24.8, 13.2], [10.5, 13.1], [10.4, 27.6], [-1.0, 27.6], [-0.5, 12.9]])
	_row234_shell(comb, 16.6, wall, roof)
	_row234_shell(_lpoly([[45.3, 35.1], [56.9, 34.8], [56.8, 41.9], [45.4, 42.0]]),
			15.8, wall, roof)
	_row234_shell(_lpoly([[62.8, 13.3], [73.5, 13.3], [73.5, 20.5], [70.3, 22.7], [62.8, 21.6]]),
			5.8, wall.darkened(0.12), Color("#656769"))
	_lbox(51.7, 10.1, 4.8, 2.85, _g + 16.6, _g + 18.45, wall, M_STONE, roof.lightened(0.14))
	_lbox(83.1, 11.1, 3.35, 1.75, _g + 16.6, _g + 17.8, wall, M_STONE, roof.lightened(0.12))
	_lbox(109.0, 26.0, 3.35, 1.5, _g + 16.6, _g + 17.95, wall, M_STONE, roof.lightened(0.11))

	_dress_m23(origin, axis, wall)


func _build_m24() -> void:
	var origin := Vector2(-634.8, 653.6)
	kit_front(origin, origin + Vector2(0.958, -0.287))
	var axis := _a
	var wall := Color("#c5c1b6")
	var roof := Color("#9a9da0")
	var north := _lpoly([[0.0, -1.1], [54.8, -1.1], [54.8, -0.5], [59.5, -0.5],
			[59.5, -1.0], [116.0, -0.6], [120.7, -0.4], [122.5, -1.0], [162.3, -0.9],
			[161.9, 13.0], [112.2, 12.9], [112.2, 16.0], [63.6, 15.9], [63.6, 12.9],
			[14.1, 12.5], [13.7, 44.7], [0.2, 44.6]])
	var west := _lpoly([[0.2, 44.6], [13.7, 44.7], [54.0, 44.4], [54.0, 58.8], [0.2, 58.6]])
	var portico := _lrect(Rect2(54.0, 47.8, 67.7, 8.0))
	# M20 owns the Krucza corner and the east pavilion at the two joins.
	_row234_shell(north, 23.0, wall, roof)
	_row234_shell(west, 23.0, wall, roof)
	# The tall Wspólna colonnade is open above its two-storey base.
	_row234_shell(portico, 8.5, wall, roof)
	_prism(portico, _g + 20.2, _g + 22.2, wall, roof.lightened(0.12))
	_soffit(portico, _g + 20.2, wall)
	_lbox(55.2, 7.6, 4.2, 2.25, _g + 23.0, _g + 25.45, wall, M_STONE, roof.lightened(0.12))
	_lbox(124.0, 5.4, 4.1, 2.4, _g + 23.0, _g + 24.45, wall, M_STONE, roof.lightened(0.17))
	_lbox(24.0, 51.0, 3.8, 2.5, _g + 23.0, _g + 24.5, wall, M_STONE, roof)

	_dress_m24(origin, axis, wall)


func _build_m25(rings: Array) -> void:
	var pick_id := _id
	_id = 0
	var origin := Vector2(1284.0, -1768.2)
	kit_front(origin, origin + Vector2(0.759, -0.651))
	var axis := _a
	var wall := Color("#b3afa7")
	var roof := Color("#535761")
	var base := _largest(Geometry2D.merge_polygons(rings[0], rings[2]))
	var joined := _largest(Geometry2D.merge_polygons(base, rings[1]))
	var upper := _largest(Geometry2D.merge_polygons(joined, rings[3]))
	var east: PackedVector2Array = _simplify(rings[3], 0.24)
	var bridge: PackedVector2Array = _simplify(rings[1], 0.22)
	base = _simplify(base, 0.24)
	upper = _simplify(upper, 0.24)
	for ground_ring: PackedVector2Array in [base, east]:
		_prism(ground_ring, _g - 1.2, _g + 4.6, wall, Color.TRANSPARENT)
		_collide(ground_ring)
	_soffit(bridge, _g + 4.6, wall.darkened(0.18))
	_prism(upper, _g + 4.6, _g + 23.05, wall, roof.darkened(0.15))
	var deck := _largest(Geometry2D.offset_polygon(upper, -0.6, Geometry2D.JOIN_MITER))
	_prism(deck, _g + 23.05, _g + 23.3, wall.darkened(0.17), roof)
	_lbox(3.7, 0.05, 2.4, 1.25, _g + 23.3, _g + 24.45, wall.darkened(0.09), M_STONE, roof)
	_lbox(26.0, 1.8, 1.3, 0.9, _g + 23.3, _g + 24.35, wall, M_STONE, roof.lightened(0.23))
	_lbox(-16.4, -4.7, 1.2, 0.8, _g + 23.3, _g + 24.15, wall, M_STONE, roof.lightened(0.23))
	_dress_m25(origin, axis, upper, base, east)
	_id = pick_id
	if pick_id > 0:
		_pick_m25(upper, pick_id)


## The bent roof has broad triangle bounding boxes that reach the adjoining tower.
## Pick the office by the cells centred on its roof, including the passage's upper deck.
func _pick_m25(roof: PackedVector2Array, pick_id: int) -> void:
	var cell: float = map.ROOF_CELL
	var bounds := _box_of([roof])
	var i0 := maxi(0, floori((bounds.position.x - map._roof_x0) / cell))
	var i1 := mini(map._roof_nx - 1, floori((bounds.end.x - map._roof_x0) / cell))
	var j0 := maxi(0, floori((bounds.position.y - map._roof_z0) / cell))
	var j1 := mini(map._roof_nz - 1, floori((bounds.end.y - map._roof_z0) / cell))
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var at := Vector2(map._roof_x0 + (i + 0.5) * cell, map._roof_z0 + (j + 0.5) * cell)
			if Geometry2D.is_point_in_polygon(at, roof):
				_pick.encode_u16((j * map._roof_nx + i) * 2, pick_id)


func _row234_front(origin: Vector2, axis: Vector2, a: Vector2, b: Vector2, out: Vector2,
		profile: String, top: float) -> float:
	var side := Vector2(-axis.y, axis.x)
	var width := kit_front_out(origin + a.x * axis + a.y * side,
			origin + b.x * axis + b.y * side, out.x * axis + out.y * side)
	kit_night(profile, top)
	return width


func _row234_sashes(cols: Array, sills: Array, height: float, half_width: float, frame: Color,
		bars := Bars.MULLION, glass := PAL_GLASS_DARK) -> void:
	var rows: Array[float] = []
	for sill: float in sills:
		rows.append(_g + sill)
	kit_casements(cols, rows, height, half_width, frame, glass, bars, false)


func _row234_punches(cols: Array, sills: Array, h: float, hw: float, frame: Color, glass: Color) -> void:
	for sill: float in sills:
		var y := _g + sill
		for u: float in cols:
			_kquad(u - hw - 0.08, u + hw + 0.08, y - 0.08, y + h + 0.08, 0.03, frame)
			_kquad(u - hw, u + hw, y, y + h, 0.056, glass, _lit(u, y))


## Two shop panes on the closing-lobby schedule, with the entrance on the narrow side.
func _row234_showcase(u: float, h: float, hw: float, frame: Color, glass: Color, fascia: Color) -> void:
	_kquad(u - hw, u + hw, _g + 0.06, _g + h, _face + 0.03, frame)
	_kquad(u - hw, u + hw, _g + h, _g + h + 0.54, _face + 0.03, fascia)
	kit_lobby(u - hw + 0.10, u + hw * 0.39, h - 0.08, glass, true)
	kit_lobby(u + hw * 0.39 + 0.12, u + hw - 0.1, h - 0.08, glass, true)


func _dress_m21(origin: Vector2, axis: Vector2, wall: Color) -> void:
	const PROFILE := "retail_podium"
	var accent := Color("#536471")
	var frame := Color("#2b353a")
	var display := Color("#8e9493")
	var width := _row234_front(origin, axis, Vector2(28.8, -37.5), Vector2(41.2, 0),
			Vector2.RIGHT, PROFILE, 7.4)
	var bays := kit_rhythm(0.8, width - 0.8, [1.25, 1, -4.4, 1, 1])
	_kquad(0.05, width - 0.05, _g + 5.96, _g + 7.32, 0.032, accent)
	kit_shade(0.05, width - 0.05, _g + 5.96, 0.10, wall)
	# The lettering belongs to the broad blind panel between the narrow display bays.
	_kquad(width * 0.23, width * 0.73, _g + 3.29, _g + 5.86, 0.035, Color("#657279"))
	kit_face(0.033)
	kit_letters("KUCHNIA 33", width * 0.48, _g + 3.60, 1.92, Color("#fff0d8"), M_LAMP)
	kit_face(0.0)
	for u: float in bays:
		_row234_showcase(u, 2.65, 1.65, frame, display, accent)
	for u: float in kit_rhythm(width * 0.27, width * 0.71, [1, 1, 1.3, 1, 1]):
		_row234_showcase(u, 2.65, 1.54, frame, display, accent)
	width = _row234_front(origin, axis, Vector2(24.2, -51.9), Vector2(28.8, -37.5),
			Vector2.RIGHT, PROFILE, 6.5)
	kit_shade(0.05, width - 0.05, _g + 5.89, 0.65, wall)
	_kquad(0.05, width - 0.05, _g + 0.05, _g + 0.74, 0.025, frame)
	width = _row234_front(origin, axis, Vector2(41.2, 0), Vector2(41.0, 8.0),
			Vector2.RIGHT, PROFILE, 11.0)
	kit_curtain(0.6, width - 0.6, _g + 3.6, _g + 10.2, 2.0, 3.3, display, frame, wall)
	kit_lobby(1.0, width - 1.0, 3.4, Color("#c5ad8c"), true)
	width = _row234_front(origin, axis, Vector2(41.0, 8), Vector2(43.2, 42.3),
			Vector2.RIGHT, PROFILE, 7.2)
	for u: float in kit_rhythm(0.4, width - 0.4, [1.25, 1, 1, -0.7, 1, 1.25]):
		_row234_showcase(u, 3.2, 2.1, frame, display, accent)
	kit_shade(0.07, width - 0.07, _g + 6.81, 0.64, wall)
	width = _row234_front(origin, axis, Vector2(0, 0), Vector2(0.1, 8.3),
			Vector2.LEFT, PROFILE, 11.0)
	_row234_sashes(kit_rhythm(0.32, width - 0.32, [1, 1, 1, 1, 1]), [1.1, 4.25, 7.58], 1.22, 0.40, frame)
	for u: float in [15.35, 25.85]:
		width = _row234_front(origin, axis, Vector2(u, -24.7), Vector2(u, -1.7),
				Vector2.LEFT if u < 20.6 else Vector2.RIGHT, PROFILE, 10.6)
		kit_ribbon(0.8, width - 0.8, _g + 8.43, 1.18, (width - 1.6) / 10.0, frame, display.darkened(0.24))


func _dress_m22(origin: Vector2, axis: Vector2, wall: Color) -> void:
	const PROFILE := "glass_lantern"
	var accent := Color("#577072")
	var frame := Color("#f4f1e8")
	var glass := Color("#52666b")
	var ward_rows := [1.15, 4.55, 8.14, 11.65]
	# Stone wards read as distinct dark ranges around the lit river entrance.
	for face: Array in [
		[Vector2(88, 17.9), Vector2(106.9, 17.4), Vector2.UP, [1, 1, 1.3, 1, 1]],
		[Vector2(106.9, 17.4), Vector2(107.7, 29.4), Vector2.RIGHT, [1, 1, 1.2, 1]],
		[Vector2(114.9, 42.7), Vector2(114.9, 54.6), Vector2.RIGHT, [1, 1, 1, 1]],
		[Vector2(115.8, 71.2), Vector2(115.8, 87.8), Vector2.RIGHT, [1, 1, 1.2, 1, 1]],
		[Vector2(98.8, 54.7), Vector2(98.8, 71.2), Vector2.RIGHT, [1, 1, -0.65, 1, 1]],
		[Vector2(104.2, 87.8), Vector2(115.8, 87.8), Vector2.DOWN, [1, 1, 1]],
		[Vector2(114.9, 54.6), Vector2(98.8, 54.7), Vector2.DOWN, [1, 1, 1, 1, 1]],
		[Vector2(98.8, 71.2), Vector2(115.8, 71.2), Vector2.UP, [1, 1, 1, 1, 1]],
	]:
		var width := _row234_front(origin, axis, face[0], face[1], face[2], "public_dark", 14.5)
		_row234_sashes(kit_rhythm(0.55, width - 0.55, face[3]), ward_rows, 1.78, 0.66, frame, Bars.MULLION, glass)
		_kquad(0.04, width - 0.04, _g + 0.05, _g + 0.92, 0.023, wall.darkened(0.24))
		kit_shade(0.04, width - 0.04, _g + 14.19, 0.28, wall)
	var inland := [1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1]
	for face: Array in [
		[Vector2(1, 32.9), Vector2(64.3, 33), Vector2.UP, inland, 0.79],
		[Vector2(12.5, 48.7), Vector2(64.3, 48.8), Vector2.DOWN, [], 0.75],
		[Vector2(0, 0), Vector2(14.6, 0), Vector2.UP, [1, 1, -0.6, 1, 1], 0.7],
		[Vector2(14.6, 0), Vector2(14.6, 32.9), Vector2.RIGHT, [1, 1, 1, 1, -0.65, 1, 1, 1, 1], 0.73],
		[Vector2(0, 0), Vector2(0, 37.9), Vector2.LEFT, [], 0.7],
		[Vector2(82.3, 46.1), Vector2(82.3, 86.5), Vector2.LEFT, [], 0.66],
		[Vector2(-12, 38), Vector2(-12, 48.6), Vector2.LEFT, [1, 1, 1], 0.7],
		[Vector2(88, 17.9), Vector2(88.6, 29.6), Vector2.LEFT, [1, 1, 1], 0.66],
	]:
		var width := _row234_front(origin, axis, face[0], face[1], face[2], "public_dark", 15.8)
		var bays: Array = _spread(1.0, width - 1.0, maxi(3, roundi(width / 3.6))) if face[3].is_empty() \
				else kit_rhythm(0.6, width - 0.6, face[3])
		_row234_punches(bays, [0.95, 4.55, 8.25, 11.85], 2.15, float(face[4]) * 0.8, frame, glass)
		kit_shade(0.08, width - 0.08, _g + 3.52, 0.24, wall)
	var entry := _row234_front(origin, axis, Vector2(109.4, 29.3), Vector2(109.4, 42.7),
			Vector2.RIGHT, PROFILE, 13.8)
	kit_curtain(0.35, entry - 0.35, _g + 0.17, _g + 13.38, 1.56, 3.4, accent, accent.darkened(0.28), frame)
	kit_lobby(1.25, 5.45, 3.10, Color("#cdb589"))
	_kquad(1.3, entry - 2.7, _g + 10.05, _g + 10.64, 0.11, Color("#f0d6a5"), M_PAVILION)
	kit_face(0.11)
	kit_stair_strip(entry - 1.46, _g + 1.0, _g + 12.8, 0.54, frame, Color("#92a9ad"), 3.05)
	kit_edge_line(Vector2(entry - 1.65, _g + 2.7), Vector2(entry - 1.65, _g + 12.5), Color("#d5dbd6"), 0.11)


func _dress_m23(origin: Vector2, axis: Vector2, wall: Color) -> void:
	const PROFILE := "public_dark"
	var accent := Color("#6e6460")
	var frame := Color("#e8e6dd")
	var glass := Color("#515c60")
	var width := _row234_front(origin, axis, Vector2(0, 0), Vector2(107.6, -0.1),
			Vector2.UP, PROFILE, 16.6)
	# Facing out reverses the local axis on Czerwonego Krzyża.
	var rhythm := [1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
			-0.45, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1]
	rhythm.reverse()
	_kquad(0.05, width - 0.05, _g - 0.6, _g + 2.05, 0.028, accent)
	var bays := kit_rhythm(0.45, width - 0.45, rhythm)
	_row234_sashes(bays, [4.9, 8.62, 12.34], 1.74, 0.8, frame, Bars.MULLION, glass)
	var low_bays := bays.duplicate()
	low_bays.remove_at(2)
	low_bays.remove_at(0)
	for u: float in low_bays:
		_kquad(u - 0.87, u + 0.87, _g + 1.18, _g + 3.08, 0.055, frame)
	kit_panes(low_bays, [_g + 1.26], 1.60, 1.67, glass, 0.083, false)
	_row234_sashes([bays[0], bays[2]], [1.26], 1.74, 0.8, frame, Bars.MULLION, glass)
	for y: float in [3.95, 7.64, 11.35, 15.35]:
		kit_shade(0.05, width - 0.05, _g + y, 0.10, wall)
	# The short Solec end steps sideways under the warehouse-like entrance.
	for face: Array in [
		[Vector2(107.6, -0.1), Vector2(112, 13.1), [1.25, 1, 1, 1, 1, 1.25]],
		[Vector2(110.3, 13.6), Vector2(114.2, 25.4), [1.25, 1, 1, 1, 1, 1.25]],
		[Vector2(116, 24.9), Vector2(118.5, 32.1), [1, -0.5, 1, 1]],
	]:
		width = _row234_front(origin, axis, face[0], face[1], Vector2.RIGHT, PROFILE, 16.6)
		_row234_sashes(kit_rhythm(0.35, width - 0.35, face[2]), [6.58, 9.72, 12.85], 1.65, 0.61, frame, Bars.NONE, glass)
		_kquad(0.04, width - 0.04, _g - 0.6, _g + 2.05, 0.028, accent)
		if face[0].x < 110.0:
			var terra := Color("#ac765f")
			_kquad(0.52, width - 0.52, _g + 0.14, _g + 5.52, 0.055, terra)
			_kquad(1.28, width - 1.28, _g + 0.28, _g + 4.4, 0.083, frame.darkened(0.55))
			kit_panes(kit_rhythm(1.39, width - 1.39, [1, 1, 1, 1]), [_g + 0.32], 2.24, 3.94,
					glass, 0.109, false)
			kit_face(0.087)
			kit_shade(0.54, width - 0.54, _g + 4.81, 0.26, terra)
	# Blind rail gables and sparse bands inside the comb.
	for face: Array in [
		[Vector2(102.8, 32.8), Vector2(118.5, 32.1), Vector2.DOWN, 4],
		[Vector2(79.5, 13.2), Vector2(88.6, 14.7), Vector2.DOWN, 3],
		[Vector2(28.8, 13.1), Vector2(45.4, 13.2), Vector2.DOWN, 5],
		[Vector2(10.5, 13.1), Vector2(24.8, 13.2), Vector2.DOWN, 4],
		[Vector2(-1, 27.6), Vector2(-0.5, 12.9), Vector2.LEFT, 4],
		[Vector2(56.9, 34.8), Vector2(56.8, 41.9), Vector2.RIGHT, 2],
		[Vector2(45.3, 28.9), Vector2(45.3, 35.1), Vector2.LEFT, 2],
	]:
		width = _row234_front(origin, axis, face[0], face[1], face[2], PROFILE, 16.6)
		var court_bays := _spread(0.6, width - 0.6, face[3])
		_row234_sashes(court_bays, [5.1, 8.85, 12.48], 1.49, 0.66, frame, Bars.NONE, glass)
		kit_panes(court_bays, [_g + 1.25], 1.32, 1.49, glass, 0.052, false)


func _dress_m24(origin: Vector2, axis: Vector2, wall: Color) -> void:
	const PROFILE := "public_dark"
	var accent := Color("#7c7467")
	var frame := Color("#f3f0e7")
	var glass := Color("#565e63")
	var sills := [1.2, 4.9, 8.46, 12.06, 15.7, 19.33]
	# Żurawia's three main runs and its narrow recessed joints, followed by the street returns.
	for face: Array in [
		[Vector2(0, -1.1), Vector2(54.8, -1.1), Vector2.UP, [1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1]],
		[Vector2(59.5, -1), Vector2(116, -0.6), Vector2.UP, [1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1]],
		[Vector2(122.5, -1), Vector2(162.3, -0.9), Vector2.UP, [1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1]],
		[Vector2(0, -1.1), Vector2(0.2, 44.6), Vector2.LEFT, [1, 1, 1, 1, -0.5, 1, 1, 1, 1]],
		[Vector2(0.2, 58.6), Vector2(54, 58.8), Vector2.DOWN, [1, 1, 1, 1, 1, 1, 1]],
	]:
		var width := _row234_front(origin, axis, face[0], face[1], face[2], PROFILE, 23.0)
		_row234_punches(kit_rhythm(0.8, width - 0.8, face[3]), sills, 1.93, 0.75, frame, glass)
		_kquad(0.06, width - 0.06, _g - 0.75, _g + 0.73, 0.028, accent)
		kit_shade(0.05, width - 0.05, _g + 22.53, 0.31, wall)
		kit_shade(0.05, width - 0.05, _g + 8.0, 0.16, wall)
	for face: Array in [
		[Vector2(14.1, 12.5), Vector2(63.6, 12.9), Vector2.DOWN, 9],
		[Vector2(63.6, 15.9), Vector2(112.2, 16), Vector2.DOWN, 9],
		[Vector2(112.2, 12.9), Vector2(161.9, 13), Vector2.DOWN, 9],
		[Vector2(13.7, 44.7), Vector2(54, 44.4), Vector2.UP, 7],
		[Vector2(14.1, 12.5), Vector2(13.7, 44.7), Vector2.RIGHT, 6],
	]:
		var width := _row234_front(origin, axis, face[0], face[1], face[2], PROFILE, 23.0)
		for y: float in [4.94, 8.53, 12.18, 15.84, 19.5]:
			for u: float in _spread(0.8, width - 0.8, face[3]):
				_kquad(u - 0.74, u + 0.74, _g + y, _g + y + 1.74, 0.03, glass, _lit(u, _g + y))
	var portico := _row234_front(origin, axis, Vector2(54, 55.8), Vector2(121.7, 55.8),
			Vector2.DOWN, PROFILE, 22.2)
	var arches := _spread(0.35, portico - 0.35, 16)
	for u: float in arches:
		kit_gateway(u, _g + 0.26, 4.76, 1.49, wall.lightened(0.06))
	kit_panes(arches, [_g + 0.39], 2.38, 4.07, glass, 0.084, false)
	var door: float = arches[7]
	kit_lobby(door - 1.16, door - 0.05, 3.1, Color("#d2bc99"))
	kit_lobby(door + 0.05, door + 1.16, 3.1, Color("#d2bc99"))
	kit_shade(0.05, portico - 0.05, _g + 8.47, 0.3, wall)
	kit_shade(0.05, portico - 0.05, _g + 21.82, 0.3, wall)
	# Flood only the two rows of freestanding stone piers. The signed terrace stays open.
	kit_flood(FLOOD_CREAM)
	for u: float in _spread(0.35, portico - 0.35, 16):
		for v: float in [-0.47, -7.12]:
			kit_face(v)
			kit_wall(u - 0.56, u + 0.56, _g + 8.5, _g + 20.2, wall)
	_flood = false
	kit_front(origin, origin + axis)
	for u: float in [133.0, 142.0, 151.0, 155.7]:
		for v: float in [3.2, 6.5]:
			_cap(_lrect(Rect2(u, v, 3.4, 1.65)), _g + 23.055, Color("#454c53"))


func _dress_m25(origin: Vector2, axis: Vector2, upper: PackedVector2Array,
		base: PackedVector2Array, east: PackedVector2Array) -> void:
	const PROFILE := "office_rows"
	var accent := Color("#557c7b")
	var frame := Color("#3b4341")
	var glass := Color("#678e8e")
	var side := Vector2(-axis.y, axis.x)
	# Follow the simplified merged wall edges, including the clipped Kijowska corner.
	for i in upper.size():
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		var out := _out(upper, a, b)
		var c := (a + b) * 0.5 - origin
		var u := c.dot(axis)
		var v := c.dot(side)
		var on_kijowska := v < -8.0 and u > -10.0 and out.dot(-side) > 0.48
		var on_targowa := v < -14.0 and u < -10.0 and u > -25.0 and out.dot(axis) > 0.10
		var return_step := v < -41.5 and v > -42.3 and u > -20.0 and u < -15.0
		var width := kit_front_out(a, b, out)
		if width < 3.0:
			continue
		kit_night(PROFILE, 23.05)
		if on_kijowska or on_targowa or return_step:
			var rhythm: Array = [1, 1, 1]
			if on_targowa:
				rhythm = [1, 1, 1, 1, 1.5, 1, 1, 1, 1] if width >= 20.0 else [1.25, 1, 1, 1, 1.25]
			elif u > 10.0 and u < 25.0:
				# Read from the clipped corner towards the car park, opposite the outward frame.
				rhythm = [1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1.35, 1, 1, 1, -0.45, 1, 1, 1, 1]
				rhythm.reverse()
			elif u > 40.0 and u < 47.0:
				rhythm = [1.2, 1, 1, 1, -0.45, 1, 1, 1, 1.2]
			elif u > 55.0 and u < 65.0:
				rhythm = [1.2, 1, 1, 1, 1, 1.2]
			elif u < 0.0 and not return_step:
				rhythm = [1.25, 1, 1, 1.25]
			elif width < 7.0:
				rhythm = [1, 1]
			var bays := kit_rhythm(0.24, width - 0.24, rhythm)
			var pane_width := minf(1.22, (width - 0.48) / (1.15 * rhythm.size()) * 0.5)
			for y: float in [5.52, 9.03, 12.56, 16.06, 19.64]:
				_kquad(0.04, width - 0.04, _g + y - 0.40, _g + y + 2.30, 0.03, accent)
				kit_panes(bays, [_g + y], pane_width * 2.0, 1.98, glass.darkened(0.08), 0.058)
				kit_face(0.061)
				kit_shade(0.05, width - 0.05, _g + y + 2.08, 0.13, frame)
				kit_face(0.0)
		elif width >= 14.0:
			for y: float in [5.8, 9.32, 12.88, 16.40, 19.97]:
				kit_ribbon(0.35, width - 0.35, _g + y, 1.38, 5.6, frame, glass.darkened(0.15))

	# Dress only the solid ground rings. The drive-through belongs to neither ring.
	for ring: PackedVector2Array in [base, east]:
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			var c := (a + b) * 0.5 - origin
			var u := c.dot(axis)
			var v := c.dot(side)
			var on_kijowska := v < -8.0 and u > -10.0 and out.dot(-side) > 0.48
			var on_targowa := v < -14.0 and u < -10.0 and u > -25.0 and out.dot(axis) > 0.10
			var width := kit_front_out(a, b, out)
			if width < 5.0 or not (on_kijowska or on_targowa):
				continue
			kit_night("retail_podium", 4.6)
			_kquad(0.06, width - 0.06, _g + 0.05, _g + 4.55, 0.028, frame.darkened(0.18))
			kit_face(0.027)
			var shops := [1, 1, 1.35, -0.54, 1, 1.45, 1] if width >= 18.0 else [1.25, 1, 1.25]
			var bays := kit_rhythm(0.35, width - 0.35, shops)
			var half_shop := minf(2.12, (width - 0.7) / (2.55 * shops.size()))
			for at: float in bays:
				if on_kijowska and width > 24.0 and at == bays[2]:
					_kquad(at - half_shop, at + half_shop, _g + 0.08, _g + 4.42, 0.058, accent)
					kit_lobby(at - half_shop + 0.16, at + half_shop - 0.16, 3.72, Color("#bbad8e"))
					kit_face(0.151)
					kit_lesenes(at - half_shop, at + half_shop, _g + 0.13, _g + 4.38, 3, frame, 0.095)
					kit_face(0.027)
				else:
					_row234_showcase(at, 3.58, half_shop, frame, glass, accent)
