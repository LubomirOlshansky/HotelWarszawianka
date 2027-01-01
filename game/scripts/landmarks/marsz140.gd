extends "res://scripts/landmarks/shared.gd"
## The white house in the opening drive. The sandstone base takes the geometry budget
## where the camera can see into its shops. All the parts go into the shared building mesh.

## Outer contour of 11591–11594 and 11574, starting at the north corner and following
## Marszałkowska south. Keep the long east recesses so the blocks across the yard stay separate.
const M140_OUTLINE: Array[Vector2] = [
	Vector2(-1127.8, -422.9), Vector2(-1126.8, -420.1), Vector2(-1129.0, -419.2),
	Vector2(-1125.4, -409.1), Vector2(-1124.5, -409.4), Vector2(-1112.7, -377.3),
	Vector2(-1113.6, -377.0), Vector2(-1112.9, -375.0), Vector2(-1112.6, -374.1),
	Vector2(-1111.9, -372.2), Vector2(-1111.4, -371.0), Vector2(-1111.1, -370.2),
	Vector2(-1110.1, -367.5), Vector2(-1109.3, -367.8), Vector2(-1093.7, -324.9),
	Vector2(-1094.4, -324.6), Vector2(-1093.7, -322.4), Vector2(-1093.3, -321.4),
	Vector2(-1092.2, -318.3), Vector2(-1092.1, -317.9), Vector2(-1091.9, -317.4),
	Vector2(-1091.0, -314.9), Vector2(-1090.1, -315.2), Vector2(-1079.4, -285.6),
	Vector2(-1080.1, -285.3), Vector2(-1076.6, -275.7), Vector2(-1074.6, -276.4),
	Vector2(-1073.6, -273.7), Vector2(-1058.6, -279.2), Vector2(-1059.6, -282.1),
	Vector2(-1058.2, -282.6), Vector2(-1062.4, -294.5), Vector2(-1068.4, -292.5),
	Vector2(-1075.7, -312.5), Vector2(-1075.5, -312.6), Vector2(-1077.3, -317.5),
	Vector2(-1077.5, -317.4), Vector2(-1078.3, -319.6), Vector2(-1081.8, -329.2),
	Vector2(-1082.9, -332.0), Vector2(-1082.7, -332.1), Vector2(-1084.4, -336.9),
	Vector2(-1084.6, -336.8), Vector2(-1088.9, -348.7), Vector2(-1088.7, -348.8),
	Vector2(-1090.4, -353.4), Vector2(-1090.6, -353.3), Vector2(-1094.9, -365.3),
	Vector2(-1094.6, -365.3), Vector2(-1096.3, -369.6), Vector2(-1096.5, -369.5),
	Vector2(-1097.4, -372.0), Vector2(-1098.3, -374.7), Vector2(-1098.6, -375.5),
	Vector2(-1099.1, -376.8), Vector2(-1099.9, -378.8), Vector2(-1100.1, -379.6),
	Vector2(-1100.9, -381.6), Vector2(-1101.9, -384.6), Vector2(-1101.7, -384.7),
	Vector2(-1103.4, -389.4), Vector2(-1103.6, -389.3), Vector2(-1111.8, -412.7),
	Vector2(-1106.8, -414.7), Vector2(-1105.1, -415.4), Vector2(-1110.7, -427.1),
	Vector2(-1111.9, -426.6), Vector2(-1113.1, -429.3),
]
## Use straight bay lines across the two most finely surveyed portico faces.
const M140_WEST_CORNERS: Array[int] = [0, 1, 2, 3, 4, 5, 6, 12, 13, 14, 15, 21, 22, 23, 24, 25, 26, 27]
const M140_RUNS: Array[Vector3i] = [Vector3i(4, 5, 10), Vector3i(13, 14, 13), Vector3i(22, 23, 9)]
const M140_PORTICOS: Array[Vector2i] = [Vector2i(2, 3), Vector2i(6, 12), Vector2i(15, 21), Vector2i(24, 25)]
## Ground-floor axes from the former b11592 and b11593 photo fronts, by outline edge.
const M140_YARD_BAYS := {30: 4, 32: 6, 42: 4, 46: 4}
const M140_STONE := Color("#cdbf9f")
const M140_GRANITE := Color("#77736c")
const M140_RENDER := Color("#e9e6da")
const M140_TRIM := Color("#ddd8c9")
const M140_IRON := Color("#3b3d3a")
const M140_FRAME := Color("#f0ede2")
const M140_ROOF := Color("#6b6e6d")
const M140_BASE := 7.6
const M140_TERRACE := 20.8
const M140_TOP := 27.4
const M140_REVEAL := 0.25
const M140_BALCONIES := [0, 2]
const M140_COURSES := [1.40, 2.36, 3.32, 4.28, 5.24, 6.20, 7.16]
const M140_COLUMN_HALF_WIDTH := 0.45

## Each shop owns contiguous bays. The door is listed in the same row so the opening,
## glass and pavement checks all use the same layout. Widths stay with the building rhythm.
const M140_AMBER := M_PAVILION + 0.875
const M140_WARM := M_PAVILION + 0.90625
const M140_CLOSED := M_PAVILION + 0.96875
const M140_RESTAURANT := Color("#7d302d")
const M140_TRAVEL := Color("#294b76")
const M140_SHOPS: Array[Array] = [
	[
		{"bays": Vector2i(0, 1), "door": 1, "label": "BANK NA STYK", "fascia": Color("#205858"),
			"ink": M140_FRAME, "posters": [Color("#2cb4a3"), Color("#f0c753")], "display": 0, "trade": "kantor"},
		{"bays": Vector2i(2, 5), "door": 3, "label": "BOCHEN Z ROGU", "fascia": Color("#e9a52b"),
			"ink": Color("#402619"), "posters": [Color("#edb947"), Color("#bd392e")], "display": 4,
			"trade": "piekarnia", "awning": Color("#a83238"), "blade": "CHLEB"},
		{"bays": Vector2i(7, 9), "door": 9, "label": "SUKNIE WIECZOROWE", "fascia": Color("#453469"),
			"ink": M140_FRAME, "posters": [Color("#cf5e8e"), Color("#7362ae")], "display": 8, "trade": "moda"},
	],
	[
		{"bays": Vector2i(2, 5), "door": 2, "label": "UCIECZKA Z POKOJU", "fascia": Color("#f1e6d4"),
			"ink": Color("#41336a"), "posters": [Color("#8752ba"), Color("#df8734")], "film": true},
		{"bays": Vector2i(6, 7), "door": 7, "label": "ODZIEŻ NA WAGĘ", "fascia": Color("#f2d21f"),
			"ink": Color("#3c3517"), "posters": [Color("#f1c62b"), Color("#d64e2a")], "display": 6,
			"trade": "krawiec", "awning": Color("#d4a11c"), "blade": "CIUCH"},
		{"bays": Vector2i(8, 10), "door": 8, "label": "LAS RZECZY", "fascia": Color("#53273f"),
			"ink": Color("#ffb2d6"), "posters": [Color("#ce4269"), Color("#eb8c3e")], "display": 10, "trade": "antyki"},
	],
	[
		{"bays": Vector2i(0, 2), "door": 0, "label": "KAWA NA TRZY", "fascia": Color("#933b28"),
			"ink": M140_FRAME, "posters": [Color("#df6331"), Color("#eac24b")], "display": 2,
			"trade": "kawa", "awning": Color("#287870")},
		{"bays": Vector2i(3, 5), "door": 3, "label": "APTEKA POD KROPLĄ", "fascia": Color("#196144"),
			"ink": M140_FRAME, "posters": [Color("#37ab55"), Color("#90ca46")], "display": 4, "trade": "apteka",
			"blade": "LEKI"},
		{"bays": Vector2i(6, 8), "door": 6, "label": "PÓŁKA PRZY BRAMIE", "fascia": Color("#a22f3a"),
			"ink": M140_FRAME, "posters": [Color("#de4a52"), Color("#e59f2f")], "display": 8, "trade": "ksiazki"},
	],
]


func _find_marsz140() -> void:
	# The concave strip 11574 has a vertex average just outside its own wall.
	# Catch that replacement probe without changing the outline drawn or collided.
	var strip_centre := _circle(Vector2(-1102.092, -346.535), 0.04, 4)
	_add_site("marsz140", [PackedVector2Array(M140_OUTLINE), strip_centre])
	sites[-1]["replaces_block"] = "148466613"  # The old street-block mesh used 11594's outline.
	sites[-1]["replaces_photo_fronts"] = ["b11574", "b11591", "b11592", "b11593", "b11594"]
	sites[-1]["quiet"] = true


## The base follows the ground, the terrace and roof keep one level. The north yard
## flange belongs to the base alone, and the west line of the top uses 11594's setback.
func _build_marsz140(_site: Dictionary) -> void:
	var ring := PackedVector2Array(M140_OUTLINE)
	_g = _ground_under(ring)
	_mode = M_STONE
	_collide(ring)

	var front := PackedVector2Array()
	for i: int in M140_WEST_CORNERS:
		front.append(ring[i])
	var roof_y := _g + M140_TERRACE
	var body := front + ring.slice(28, 64) + ring.slice(66)
	var top := ring.slice(27, 64) + ring.slice(66) + PackedVector2Array([ring[0], ring[1], ring[26]])
	var flange := ring.slice(63, 67)
	_cap(flange, _g + M140_BASE, M140_ROOF)
	_cap(body, roof_y, M140_ROOF)
	_ring_slab(body, roof_y - 0.26, roof_y, 0.09, M140_TRIM)
	_prism(top, roof_y, _g + M140_TOP, M140_RENDER, M140_ROOF, M_STONE, M_STONE)

	for i: int in M140_WEST_CORNERS.size() - 1:
		var pair := Vector2i(M140_WEST_CORNERS[i], M140_WEST_CORNERS[i + 1])
		var w := kit_front(ring[pair.x], ring[pair.y])
		var portico := M140_PORTICOS.find(pair)
		if portico >= 0:
			_m140_portico_base(w, portico)
			_m140_loggias(w)
		else:
			var run := -1
			for j: int in M140_RUNS.size():
				var ends := M140_RUNS[j]
				if pair == Vector2i(ends.x, ends.y):
					run = j
					break
			if run >= 0:
				_m140_shop_run(w, run)
				_m140_flats(w, M140_RUNS[run].z)
			else:
				_m140_pier(0.0, w)
				kit_wall(0.0, w, _g + M140_BASE, roof_y - 0.26, M140_RENDER, 0.0)
		kit_ledge(0.0, w, _g + M140_BASE - 0.16, 0.16, M140_STONE.darkened(0.06), 0.08)
		if i >= 1 and i < M140_WEST_CORNERS.size() - 2:
			kit_face(-0.08)
			kit_railing(0.03, w - 0.03, roof_y, roof_y + 0.94, M140_IRON, 0.64, 0.041, true)

	_m140_returns(ring, body, top)


## Raked granite at the local pavement below the sandstone courses. Long blank walls
## are split for the foot at the call site so the terrain can dip between their ends.
func _m140_pier(left: float, right: float, joints := true) -> void:
	var a := _street_pavement(left)
	var b := _street_pavement(right)
	var granite := Vector2(a, b) + Vector2.ONE * 0.60
	var head := Vector2.ONE * (_g + M140_BASE)
	kit_wall_profile(left, right, Vector2(a, b) - Vector2.ONE * 0.55, granite, M140_GRANITE)
	kit_wall_profile(left, right, granite, head, M140_STONE)
	if joints:
		_m140_courses(left, right, maxf(granite.x, granite.y))


## Align the thin mortar courses across the piers and the stone above the openings.
func _m140_courses(left: float, right: float, low: float) -> void:
	for offset: float in M140_COURSES:
		var y := _g + offset
		if y >= low:
			_kquad(left + 0.02, right - 0.02, y, y + 0.045, 0.034, M140_STONE.darkened(0.14))


## Jambs and soffit are real surfaces. Keep the aperture clear of foreground wall
## quads, except for the granite plinth below a raised display window.
func _m140_reveal(u: float, hw: float, foot: float, sill: float, head: float, depth: float) -> void:
	var l := u - hw
	var r := u + hw
	kit_wall(l, r, head, _g + M140_BASE, M140_STONE, 0.0)
	_m140_courses(l, r, head)
	if sill > foot:
		kit_wall(l, r, foot - 0.55, sill, M140_GRANITE, 0.0)
	_wall(_w(l, 0.0), _w(l, -depth), sill, head, _a, M140_STONE.darkened(0.17))
	_wall(_w(r, -depth), _w(r, 0.0), sill, head, -_a, M140_STONE.darkened(0.11))
	var reveal := _rect(u, -depth * 0.5, hw, depth * 0.5)
	_cap(reveal, sill, M140_GRANITE)
	_soffit(reveal, head, M140_STONE.darkened(0.21))


static func m140_bay_width(i: int) -> float:
	return 2.3 if i % 2 == 0 else 1.2


## Keep the upper pane and transom over both the shop doors and the open-fronted cases.
func _m140_glass(u: float, hw: float, foot: float, sill: float, fascia: Color, glass: Color, mode: float,
		trade := "", seed := 0) -> void:
	var v := -M140_REVEAL
	var rail := foot + 3.2
	var l := u - hw + 0.08
	var r := u + hw - 0.08
	_kquad(u - hw, u + hw, rail, foot + 6.6, v, M140_IRON)
	if trade.is_empty():
		_kquad(u - hw, u + hw, sill, rail, v, M140_IRON)
		_kquad(l, r, sill + 0.08, rail, v + 0.034, glass, mode)
	else:
		_kquad(u - hw, u + hw, sill, sill + 0.08, v, M140_IRON)
		_kquad(u - hw, l, sill + 0.08, rail, v, M140_IRON)
		_kquad(r, u + hw, sill + 0.08, rail, v, M140_IRON)
		MeasuredGroundKit.on(self).kit_shop_display(l, r, sill + 0.08, rail, v + 0.034,
				trade, seed, mode, Color("#c59666"))
	_kquad(u - hw + 0.08, u + hw - 0.08, foot + 4.2, foot + 6.51, v + 0.034, glass.lightened(0.12), mode)
	_kquad(u - hw + 0.05, u + hw - 0.05, rail, foot + 4.2, v + 0.034, fascia)
	if hw > 0.8:
		_kquad(u - 0.027, u + 0.027, sill + 0.08, rail, v + 0.066, M140_IRON)


func _m140_shop_run(w: float, run: int) -> void:
	var count := M140_RUNS[run].z
	var pitch := w / count
	var left := 0.0
	for i: int in count:
		var u := pitch * (i + 0.5)
		var hw := m140_bay_width(i) * 0.5
		var shop: Dictionary = {}
		for row: Dictionary in M140_SHOPS[run]:
			if i >= row.bays.x and i <= row.bays.y:
				shop = row
				break
		var foot := _street_pavement(u)
		var door := i == int(shop.get("door", -1))
		var sill := foot if door else foot + 0.6
		_m140_pier(left, u - hw)
		_m140_reveal(u, hw, foot, sill, foot + 6.6, M140_REVEAL)
		if shop.is_empty():
			_m140_glass(u, hw, foot, sill, Color("#5c6263"), Color("#58646a"), M140_CLOSED)
		else:
			var film: bool = shop.get("film", false)
			var trade: String = shop.trade if i == int(shop.get("display", -1)) else ""
			var mode := M_CLUB_GLASS if film else M140_WARM if i % 2 == 0 else M140_AMBER
			var glass := Color("#576678") if film else Color("#917458")
			_m140_glass(u, hw, foot, sill, shop.fascia, glass, mode, trade, 10 + run * 13 + i)
			_m140_posters(u, hw, sill, foot + 3.2, shop.posters, door, i % 2 == 1)
			if film:
				_m140_film(u, hw, foot, i - int(shop.bays.x))
		left = u + hw
	_m140_pier(left, w)

	for shop: Dictionary in M140_SHOPS[run]:
		var lo := float(shop.bays.x) * pitch
		var hi := float(shop.bays.y + 1) * pitch
		var u := (lo + hi) * 0.5
		var inset := 0.06 if shop.bays.y - shop.bays.x == 1 else 0.16
		var fascia_floor := _street_pavement(u) + 3.21
		if shop.has("awning"):
			var hem := _street_pavement(u, 1.1) + 2.6
			_m140_awning(u, hem, shop.awning)
			# The cloth meets the wall 0.74 m above the hem. Leave a gap under the fascia.
			fascia_floor = maxf(fascia_floor, hem + 0.90)
		_m140_fascia(u, (hi - lo) * 0.5 - inset, shop.label, shop.fascia, shop.ink, fascia_floor)
		if shop.has("blade"):
			_m140_blade(lo + 0.22, shop.blade, shop.fascia, shop.ink)
	if run == 2:
		var u := pitch * 4.5
		var y := _street_pavement(u) + 5.1
		var green := Color("#49e277")
		_kquad(u - 0.53, u + 0.53, y - 0.17, y + 0.17, 0.09, green, M_LAMP)
		_kquad(u - 0.17, u + 0.17, y + 0.17, y + 0.52, 0.09, green, M_LAMP)
		_kquad(u - 0.17, u + 0.17, y - 0.52, y - 0.17, 0.09, green, M_LAMP)


## The one-metre fascia spans the shop's bays at the transoms.
func _m140_fascia(u: float, hw: float, label: String, bg: Color, ink: Color, floor_y := -INF) -> void:
	var bottom := maxf(_street_pavement(u) + 3.21, floor_y)
	_street_fascia(u, hw, bottom, label, bg, ink, Callable(), 1.0, 0.60)


## Stagger two solid colours on the lower panes. The high panels leave goods visible
## below them, and a door only gets small stickers beside its clear centre.
func _m140_posters(u: float, hw: float, sill: float, head: float, colours: Array, door: bool, flip: bool) -> void:
	var v := -M140_REVEAL + 0.106
	var side := -1.0 if flip else 1.0
	var a := u + side * hw * 0.43
	var b := u - side * hw * 0.57
	var wide := hw * (0.25 if door else 0.43)
	var short := hw * (0.22 if door else 0.30)
	var top := head - (0.87 if door else 0.34)
	_kquad(a - wide, a + wide, top - (0.38 if door else 0.94), top, v, colours[0])
	_kquad(b - short, b + short, sill + 0.21, sill + (0.48 if door else 0.75), v, colours[1])


## Hang the outer hem at its surveyed height above the pavement.
func _m140_awning(u: float, hem: float, cloth: Color) -> void:
	var hw := 2.3
	kit_shop_awning(u, hem + 0.79, hw, cloth)
	_kquad(u - hw, u + hw, hem, hem + 0.14, 1.1, cloth.darkened(0.13))


## The sign is square to the street. Draw the word and emblem upright on each face
## so the southbound driver sees the north face head-on.
func _m140_blade(u: float, word: String, paint: Color, ink: Color) -> void:
	var bottom := _street_pavement(u, 0.59) + 3.64
	_kbox(u - 0.035, u + 0.035, -0.03, 0.63, bottom + 0.89, bottom + 0.99, M140_IRON)
	_kbox(u - 0.047, u + 0.047, 0.14, 1.04, bottom, bottom + 0.90, paint)
	var origin := _o
	var along := _a
	var out := _b
	_o = _w(u, 0.0)
	for direction: float in [1.0, -1.0]:
		_a = out * direction
		_b = -along * direction
		kit_face(0.039)
		var mid := 0.59 * direction
		kit_letters(word, mid, bottom + 0.13, 0.19, ink)
		_m140_blade_emblem(word, mid, bottom + 0.53, ink)
	_o = origin
	_a = along
	_b = out
	kit_face(0.0)


## Loaf, clothes hanger, pharmacy cross and travel arrow.
func _m140_blade_emblem(word: String, u: float, y: float, ink: Color) -> void:
	var v := _face + 0.04
	match word:
		"CHLEB":
			_kquad(u - 0.25, u + 0.25, y - 0.09, y + 0.05, v, ink)
			_ktri(u - 0.25, y + 0.05, u + 0.25, y + 0.05, u, y + 0.20, v, ink)
		"CIUCH":
			_ktri(u - 0.25, y - 0.075, u + 0.25, y - 0.075, u, y + 0.13, v, ink)
			_kquad(u - 0.026, u + 0.026, y + 0.13, y + 0.23, v, ink)
		"LEKI":
			kit_letters("+", u, y - 0.15, 0.39, ink, M_STONE, true)
		"LOTY":
			kit_letters("→", u, y - 0.15, 0.47, ink, M_STONE, true)


## Four original black silhouettes on white film above the sign: keyhole, tall key,
## hourglass and open lock. Their large strokes survive the oblique driving view.
func _m140_film(u: float, hw: float, foot: float, motif: int) -> void:
	var v := -M140_REVEAL + 0.069
	var y := foot + 5.25
	var ink := Color("#292a2a")
	_kquad(u - hw + 0.1, u + hw - 0.1, foot + 4.36, foot + 6.48, v, Color("#e9e8df"))
	v += 0.028
	match motif:
		0:
			_kquad(u - 0.23, u + 0.23, y - 0.02, y + 0.44, v, ink)
			_ktri(u - 0.28, y - 0.52, u + 0.28, y - 0.52, u, y + 0.18, v + 0.026, ink)
		1:
			_kquad(u - 0.22, u + 0.22, y + 0.12, y + 0.53, v, ink)
			_kquad(u - 0.074, u + 0.074, y - 0.55, y + 0.12, v, ink)
			_kquad(u + 0.074, u + 0.25, y - 0.55, y - 0.39, v, ink)
		2:
			_ktri(u - 0.36, y + 0.51, u + 0.36, y + 0.51, u, y - 0.12, v, ink)
			_ktri(u - 0.36, y - 0.49, u + 0.36, y - 0.49, u, y + 0.14, v + 0.026, ink)
		3:
			_kquad(u - 0.34, u + 0.34, y - 0.48, y + 0.03, v, ink)
			_kquad(u - 0.26, u - 0.15, y + 0.03, y + 0.47, v, ink)
			_kquad(u - 0.15, u + 0.22, y + 0.36, y + 0.47, v, ink)


## The middle cut is the tall shop opening, the passage or the address entrance.
## Each side opening has a door below an upper square, separated by stone.
func _m140_portico_base(w: float, portico: int) -> void:
	var left := 0.0
	for k: int in 3:
		var u := w * (float(k) + 0.5) / 3.0
		var hw := 2.0 if k == 1 else 0.69
		var foot := _street_pavement(u)
		var head := foot + 6.6
		_m140_pier(left, u - hw)
		if k != 1:
			_m140_reveal(u, hw, foot, foot, head, M140_REVEAL)
			kit_face(-M140_REVEAL - 0.03)
			kit_display_window(u, foot, foot + 3.06, hw, M140_IRON, PAL_GLASS_DARK, false, true)
			kit_face(0.0)
			_kquad(u - hw, u + hw, foot + 3.06, foot + 4.98, -M140_REVEAL, M140_STONE)
			_kquad(u - hw, u + hw, foot + 4.98, head, -M140_REVEAL, M140_FRAME)
			kit_face(-M140_REVEAL)
			kit_night("flats_warm", M140_TOP)
			kit_paired_panes([u], [foot + 5.09], 1.13, 1.36, PAL_GLASS_DARK)
			kit_face(0.0)
		elif portico == 1:
			_m140_passage(u, foot)
		else:
			_m140_reveal(u, hw, foot, foot, head, M140_REVEAL)
			if portico == 0:
				# The broad restaurant uses the same lower door and display kit as no. 138.
				kit_face(-M140_REVEAL - 0.03)
				_street_shop(u, hw, "", M140_IRON, M140_FRAME)
				kit_face(0.0)
				_kquad(u - hw, u + hw, foot + 3.12, head, -M140_REVEAL, M140_IRON)
				_kquad(u - hw + 0.09, u + hw - 0.09, foot + 4.2, head - 0.09,
						-M140_REVEAL + 0.034, Color("#656c64"), M140_WARM)
				var posters := [Color("#c64632"), Color("#ebba44")]
				for side: float in [-1.0, 1.0]:
					_m140_posters(u + side * 1.38, 0.55, foot + 0.19, foot + 3.12, posters, false, side < 0.0)
			else:
				var colour := M140_TRAVEL if portico == 3 else M140_STONE
				_m140_glass(u, hw, foot, foot, colour, Color("#76776e"), M140_WARM)
				if portico == 3:
					_m140_posters(u, hw, foot, foot + 3.2, [Color("#2776b0"), Color("#edb328")], false, false)
		left = u + hw
	_m140_pier(left, w)
	var mid := w * 0.5
	match portico:
		0:
			_m140_fascia(mid, 3.27, "OBIAD U RADCY", M140_RESTAURANT, M140_FRAME)
			for u: float in [mid - 2.65, mid, mid + 2.65]:
				_m140_parasol(u)
		2:
			var y := _street_pavement(mid) + 3.48
			var u := mid + 2.32
			_kquad(u - 0.37, u + 0.37, y - 0.05, y + 0.34, 0.045, Color("#3c5c85"))
			kit_face(0.017)
			kit_letters("140", u, y, 0.28, M140_FRAME)
			kit_face(0.0)
		3:
			var ink := Color("#f6d56e")
			_m140_fascia(mid, 3.55, "TĘCZA PODRÓŻE", M140_TRAVEL, ink)
			_m140_blade(mid - 2.31, "LOTY", M140_TRAVEL, ink)


## The drive collider follows the outline. A three-metre visual recess stops short
## of the courtyard, with its own landing, warm ceiling strip and shaded back.
func _m140_passage(u: float, foot: float) -> void:
	var head := foot + 6.6
	_m140_reveal(u, 2.0, foot, foot, head, 3.0)
	_kquad(u - 2.0, u + 2.0, foot, head, -3.0, Color("#35312b"))
	_kquad(u - 1.92, u + 1.92, foot + 1.9, head - 0.07, -2.96, Color("#63513d"))
	_mode = M_LAMP
	_soffit(_rect(u, -2.05, 0.16, 0.47), head - 0.022, Color("#f9ce89"))
	_mode = M_STONE


func _m140_parasol(u: float) -> void:
	var p := _w(u, 1.66)
	var foot := float(map.terrain_height(p.x, p.y))
	var top := foot + 2.63
	var canvas := _circle(p, 1.13, 8)
	_pyramid(canvas, top, top + 0.38, Color("#f6f2e7"))
	_prism(canvas, top - 0.095, top, Color("#ebe5d6"), Color.TRANSPARENT, M_STONE)
	_soffit(canvas, top - 0.095, Color("#d5ceba"))
	_kbox(u - 0.038, u + 0.038, 1.622, 1.698, foot, top, M140_IRON)


## Shallow, three-tier loggias spend their depth on two square posts and three
## shadowed French windows per tier. The upper piers sit inside the map projection.
func _m140_loggias(w: float) -> void:
	var back := -0.91
	var head := _g + M140_TERRACE - 0.26
	var base := _g + M140_BASE
	var centres := kit_rhythm(0.0, w, [1, 1, 1])
	for u: float in [0.0, w - 0.43]:
		kit_wall(u, u + 0.43, base, head, M140_RENDER, -back)
	kit_face(back)
	kit_wall(0.43, w - 0.43, base, head, M140_RENDER.darkened(0.17), 0.0)
	kit_night("flats_warm", M140_TOP)
	for k: int in 3:
		var y := base + float(k) * 4.35
		kit_paired_panes(centres, [y + 0.28], 1.3, 2.68, PAL_GLASS_DARK)
	kit_face(0.0)
	for u: float in [w / 3.0, 2.0 * w / 3.0]:
		_prism(_rect(u, -0.19, M140_COLUMN_HALF_WIDTH, 0.19), base, head,
				M140_RENDER, Color.TRANSPARENT, M_STONE)
	var deck := _rect(w * 0.5, back * 0.5, w * 0.5 - 0.012, -back * 0.5)
	_soffit(deck, head, M140_TRIM.darkened(0.16))
	# At the first tier the sandstone base already makes the front of the deck.
	_cap(deck, base, M140_STONE)
	for k: int in 3:
		var y := base + float(k) * 4.35
		if k > 0:
			_prism(deck, y - 0.21, y, M140_TRIM, M140_TRIM, M_STONE)
			_soffit(deck, y - 0.21, M140_TRIM.darkened(0.14))
		kit_face(-0.11)
		kit_railing(0.49, w - 0.49, y, y + 0.95, M140_IRON, 0.27, 0.045, true)
	kit_face(0.0)


## From the lane the two rows of balcony silhouettes carry the upper rhythm.
## The other residential panes and the high French windows are flat kit pairs.
func _m140_flats(w: float, count: int) -> void:
	kit_wall(0.0, w, _g + M140_BASE, _g + M140_TERRACE - 0.26, M140_RENDER, 0.0)
	kit_night("flats_warm", M140_TOP)
	for k: int in count:
		var u := w / count * (k + 0.5)
		kit_flat(w / count)
		for row: int in 4:
			var y := _g + M140_BASE + float(row) * 3.23
			if k % 2 == 1 and row in M140_BALCONIES:
				kit_balcony_run(u - 0.97, u + 0.97, y + 0.18, Rail.PICKETS, M140_IRON, M140_TRIM, 0.45)
				kit_paired_panes([u], [y + 0.21], 1.3, 2.15, PAL_GLASS_DARK)
			elif row == 0:
				kit_casement(u, y + 0.81, 1.41, 0.65, M140_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
			else:
				kit_paired_panes([u], [y + 0.81], 1.3, 1.41, PAL_GLASS_DARK)


## Carry the sandstone and its openings round the two street ends. The yard's
## short steps get plain stone, while long walls get the same flat window pairs.
func _m140_returns(ring: PackedVector2Array, body: PackedVector2Array, top: PackedVector2Array) -> void:
	for i: int in range(27, ring.size()):
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		if i == 27 or i == ring.size() - 1:
			_m140_end(w, i == 27)
		elif M140_YARD_BAYS.has(i):
			_m140_yard_foot(w, M140_YARD_BAYS[i])
		else:
			_m140_plain_foot(w)
		if i < 63 or i > 65:
			_m140_yard_flats(w)
	# The upper wall inside the north ground-floor flange is its own return.
	var w := kit_front_out(ring[63], ring[66], _out(body, ring[63], ring[66]))
	_m140_yard_flats(w)
	for i: int in top.size():
		var a := top[i]
		var b := top[(i + 1) % top.size()]
		w = kit_front_out(a, b, _out(top, a, b))
		if w < 4.0:
			continue
		kit_night("flats_warm", M140_TOP)
		var cols := _spread(0.4, w - 0.4, maxi(1, roundi(w / 3.6)))
		kit_panes(cols, [_g + M140_TERRACE + 0.45], 1.22, 2.14, PAL_GLASS_DARK)
		kit_panes(cols, [_g + M140_TOP - 1.23], 0.67, 0.58, PAL_GLASS_DARK)


func _m140_plain_foot(w: float) -> void:
	var segments := ceili(w / 4.0)
	for k: int in segments:
		_m140_pier(w * float(k) / segments, w * float(k + 1) / segments, false)


## Paint the old yard bays directly into the stone plane.
func _m140_yard_foot(w: float, bays: int) -> void:
	var pitch := w / bays
	var previous := 0.0
	for k in bays:
		var left := pitch * (k + 0.20)
		var right := pitch * (k + 0.80)
		var pavement := Vector2(_street_pavement(left), _street_pavement(right))
		var sill := maxf(pavement.x, pavement.y) + 0.60
		var head := sill + 3.4
		_m140_pier(previous, left, false)
		kit_wall_profile(left, right, pavement - Vector2.ONE * 0.55, Vector2.ONE * sill, M140_GRANITE)
		_kquad(left, right, sill, head, 0.0, PAL_GLASS_DARK)
		kit_wall(left, right, head, _g + M140_BASE, M140_STONE, 0.0)
		previous = right
	_m140_pier(previous, w, false)


func _m140_yard_flats(w: float) -> void:
	kit_wall(0.0, w, _g + M140_BASE, _g + M140_TERRACE - 0.26, M140_RENDER, 0.0)
	if w > 4.0:
		kit_night("flats_warm", M140_TOP)
		var cols := _spread(0.4, w - 0.4, maxi(1, roundi(w / 3.5)))
		kit_panes(cols, [_g + 8.41, _g + 11.64, _g + 14.87, _g + 18.10],
				1.3, 1.41, PAL_GLASS_DARK)


func _m140_end(w: float, south: bool) -> void:
	var pitch := w / 5.0
	var left := 0.0
	for i: int in 5:
		var u := pitch * (i + 0.5)
		var hw := m140_bay_width(i) * 0.5
		var foot := _street_pavement(u)
		var door := south and i == 2
		var sill := foot if door else foot + 0.6
		_m140_pier(left, u - hw)
		_m140_reveal(u, hw, foot, sill, foot + 6.6, M140_REVEAL)
		_m140_glass(u, hw, foot, sill, Color("#8f8c80"), Color("#627075"), M140_CLOSED)
		if door:
			_m140_round_awning(u, foot + 3.0)
		left = u + hw
	_m140_pier(left, w)
	kit_ledge(0.0, w, _g + M140_BASE - 0.16, 0.16, M140_STONE.darkened(0.06), 0.08)


## A half-round cloth canopy with a curved valance and a closed underside.
func _m140_round_awning(u: float, y: float) -> void:
	var lower := PackedVector2Array()
	var upper := PackedVector2Array()
	for i: int in 9:
		var d := Vector2.from_angle(PI * i / 8.0)
		lower.append(_w(u + d.x * 1.22, d.y * 1.08))
		upper.append(_w(u + d.x * 0.81, d.y * 0.40))
	_frustum(lower, y + 0.10, upper, y + 0.88, Color("#762f3d"), Color("#762f3d"))
	_prism(lower, y, y + 0.10, Color("#62303a"), Color.TRANSPARENT, M_STONE)
	_soffit(lower, y, Color("#522a32"))
