extends "res://scripts/landmarks/powisle2.gd"
## Whole-building models on Tamka and beneath the Poniatowski viaduct.


# --- Motel One Warsaw-Chopin (docs/landmarks/specs/motel_one.md) -----------------------


func _build_motel_one(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-115.4, -294.6)
	kit_front(origin, origin + Vector2(0.962, -0.274))
	var wall := Color("#dbd7ce")
	var plinth := Color("#52585b")
	var low_roof := Color("#62666a")
	var high_roof := Color("#777a7b")
	var base_top := _g + 6.6
	var low_top := _g + 24.1

	# The light court cuts into the rear of the pale block above the shared plinth.
	var body := _lpoly([[0.0, 0.0], [48.4, 0.0], [49.5, -0.35], [50.1, -1.25],
		[50.1, -2.3], [48.9, -6.2], [49.0, -9.9], [59.0, -9.9],
		[60.4, -10.2], [61.3, -10.9], [62.2, -12.8], [64.4, -31.2],
		[42.1, -34.0], [40.9, -24.2], [29.6, -25.2], [29.7, -13.6],
		[18.5, -13.5], [18.4, -26.1], [4.9, -26.4], [4.6, -23.8],
		[3.5, -22.3], [0.4, -20.9]])
	var base := _lpoly([[0.25, -0.4], [48.4, -0.4], [49.4, -0.85], [49.7, -2.2],
		[48.5, -6.1], [48.5, -10.2], [59.0, -10.25], [60.8, -11.05],
		[61.9, -12.9], [64.4, -31.2], [42.1, -34.0], [40.9, -24.2],
		[4.8, -26.4], [4.7, -24.0], [3.4, -22.5], [0.4, -21.0]])
	_prism(base, _g - 1.0, base_top, plinth, low_roof)
	_prism(body, base_top, low_top, wall, low_roof)
	_soffit(body, base_top, plinth)
	_collide(base)

	# The higher park volume turns back into the hotel and meets the existing flats at the rear.
	var tower := _lpoly([[37.7, -24.4], [40.9, -24.2], [42.1, -34.0], [64.4, -31.2],
		[62.2, -12.8], [61.3, -10.9], [60.4, -10.2], [59.0, -9.9],
		[49.0, -9.9], [37.6, -10.0]])
	_prism(tower, low_top, _g + 40.6, wall, high_roof)
	_motel_one_fronts(body, base, tower, wall, plinth)


func _motel_one_fronts(body: PackedVector2Array, base: PackedVector2Array,
		tower: PackedVector2Array, wall: Color, plinth: Color) -> void:
	var frame := Color("#303b40")
	var glass := Color("#587389")
	var lobby := Color("#7d7770")
	var lettering := Color("#8ddcd9")
	var lower_rows: Array = []
	var park_rows: Array = []
	for i in 5:
		lower_rows.append(_g + 7.50 + 3.23 * i)
	for i in 11:
		park_rows.append(_g + 7.10 + 3.00 * i)

	var a := body[0]
	var b := body[1]
	var width := kit_front_out(a, b, _out(body, a, b))
	kit_night("hotel_grid")
	var tamka := kit_rhythm(0.40, width - 0.40,
			[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(tamka, lower_rows, 2.60, 0.69, frame, glass, Bars.NONE, false)
	kit_shade(0.22, width - 0.22, _g + 24.0, 0.29, wall)

	# Two narrow bays bend round the Tamka corner, then the window rhythm pauses at the neck.
	for i: int in [2, 4, 5]:
		a = body[i]
		b = body[i + 1]
		width = kit_front_out(a, b, _out(body, a, b))
		kit_night("hotel_grid")
		var rhythm: Array = [1] if i != 5 else [-0.8, 1]
		kit_casements(kit_rhythm(0.08, width - 0.08, rhythm), lower_rows, 2.45,
				minf(0.56, width * 0.27), frame, glass, Bars.NONE, false)

	# These two edges are continuous through the street-wing cornice, below and above the step.
	for edge: Array in [[body[10], body[11], [1, 1, 1, 1, -2, 1, 1, 1, 1, 1]],
			[body[6], body[7], [-2, 1, 1, 1]], [body[8], body[9], [1]]]:
		a = edge[0]
		b = edge[1]
		width = kit_front_out(a, b, _out(body, a, b))
		kit_night("hotel_grid")
		kit_casements(kit_rhythm(0.18, width - 0.18, edge[2]), park_rows, 2.50,
				minf(0.59, width * 0.28), frame, glass, Bars.NONE, false)
		kit_shade(0.15, width - 0.15, _g + 40.5, 0.25, wall)
	a = tower[8]
	b = tower[9]
	width = kit_front_out(a, b, _out(tower, a, b))
	kit_night("hotel_grid")
	kit_casements(kit_rhythm(0.45, width - 0.45, [1, 1, -1.8, 1, 1]),
			park_rows.slice(6), 2.50, 0.64, frame, glass, Bars.NONE, false)
	for i: int in [15, 16, 17, 18, 21]:
		a = body[i]
		b = body[(i + 1) % body.size()]
		width = kit_front_out(a, b, _out(body, a, b))
		kit_night("hotel_grid")
		kit_panes(_spread(0.45, width - 0.45, maxi(1, roundi(width / 2.55))),
				lower_rows, 0.96, 2.10, glass.darkened(0.13))

	# The west garage is dark and the tall entrance glass wraps round the downhill corner.
	a = base[0]
	b = base[1]
	width = kit_front_out(a, b, _out(base, a, b))
	kit_night("hotel_grid")
	var lobby_bays := kit_rhythm(1.0, width - 1.0, [-2.4, 1, 1, 1, 1, 1, 1, 1])
	for i in lobby_bays.size():
		var u: float = lobby_bays[i]
		if i in [1, 4]:
			kit_shopfront(u, _g + 0.10, _g + 5.18, 2.05, frame, glass, plinth)
		else:
			kit_lobby(u - 2.05, u + 2.05, 5.55, lobby)
	kit_gateway(5.55, _g + 0.22, 4.75, 3.55, frame, false)
	kit_shade(0.3, width - 0.3, _g + 6.5, 0.56, plinth)
	kit_letters("TAMKA ROOMS", 5.75, _g + 5.39, 0.47, lettering, M_LAMP)
	for i: int in [3, 4, 5, 6, 7, 8]:
		a = base[i]
		b = base[i + 1]
		width = kit_front_out(a, b, _out(base, a, b))
		var columns := kit_rhythm(0.22, width - 0.22, [1, 1, 1] if i == 6 else [1])
		var half := (width - 0.54) * 0.5 / columns.size()
		for u: float in columns:
			kit_lobby(u - half, u + half, 5.55, lobby)
	a = tower[7]
	b = tower[8]
	width = kit_front_out(a, b, _out(tower, a, b))
	kit_letters("TAMKA ROOMS", width * 0.5, _g + 39.62, 0.65, Color("#d5f7f5"), M_LAMP)


# --- Arkada, the retail enclosure under the viaduct (docs/landmarks/specs/arkada.md) -------

const ARKADA_WALL := Color("#476c63")
const ARKADA_CAP := Color("#4b5351")
const ARKADA_ACCENT := Color("#b55143")
const ARKADA_LETTERS := Color("#ff8248")
const ARKADA_FRAME := Color("#98aaa3")
const ARKADA_GLASS := Color("#435653")
const ARKADA_DEPTH := 23.2
# Pier axes from the western end of the retail outline, towards the Solec gate.
const ARKADA_PIERS := [0.0, 15.0, 33.0, 51.0, 69.0, 87.0, 105.0, 123.0, 141.0, 159.0]


func _build_arkada(_site: Dictionary) -> void:
	_mode = M_STONE
	var origin := Vector2(498.0, -5.45)
	var far_end := Vector2(649.0, -55.35)
	for i in ARKADA_PIERS.size() - 1:
		kit_front(origin, far_end)
		var start: float = ARKADA_PIERS[i] + 1.25
		var end: float = ARKADA_PIERS[i + 1] - 1.25
		_arkada_bay(start, end)
		var south_a := _w(start, ARKADA_DEPTH)
		var south_b := _w(end, ARKADA_DEPTH)
		var north_a := _w(end, 0.0)
		var north_b := _w(start, 0.0)
		_arkada_retail(north_a, north_b, [1, -0.75, 1], false)
		_arkada_retail(south_a, south_b, [1, 1, 1.4, 1], i == 4)


## The two shop faces rise behind the concrete rib. Each bay ends clear of the pier.
func _arkada_bay(start: float, end: float) -> void:
	const SEGMENTS := 6
	const SHOULDER := 5.85
	const RISE := 4.10
	var ring := _lrect(Rect2(start, 0.0, end - start, ARKADA_DEPTH))
	_g = _ground_under(ring)
	var bottom := _g - 0.65
	_wall(_w(start, 0.0), _w(start, ARKADA_DEPTH), bottom, _g + SHOULDER, -_a, ARKADA_WALL)
	_wall(_w(end, 0.0), _w(end, ARKADA_DEPTH), bottom, _g + SHOULDER, _a, ARKADA_WALL)
	var north := Vector3(-_b.x, 0.0, -_b.y)
	for j in SEGMENTS:
		var t0 := float(j) / SEGMENTS
		var t1 := float(j + 1) / SEGMENTS
		var u0 := lerpf(start, end, t0)
		var u1 := lerpf(start, end, t1)
		var h0 := SHOULDER + 4.0 * RISE * t0 * (1.0 - t0)
		var h1 := SHOULDER + 4.0 * RISE * t1 * (1.0 - t1)
		var pn0 := _w(u0, 0.0)
		var pn1 := _w(u1, 0.0)
		var ps0 := _w(u0, ARKADA_DEPTH)
		var ps1 := _w(u1, ARKADA_DEPTH)
		var n0 := Vector3(pn0.x, _g + h0, pn0.y)
		var n1 := Vector3(pn1.x, _g + h1, pn1.y)
		var s0 := Vector3(ps0.x, _g + h0, ps0.y)
		var s1 := Vector3(ps1.x, _g + h1, ps1.y)
		var low0 := Vector2(u0 - start, bottom - _g)
		var low1 := Vector2(u1 - start, bottom - _g)
		var high0 := Vector2(u0 - start, h0)
		var high1 := Vector2(u1 - start, h1)
		_quad(Vector3(pn0.x, bottom, pn0.y), Vector3(pn1.x, bottom, pn1.y), n1, n0, north, ARKADA_WALL,
				low0, low1, high1, high0, SHOULDER + RISE)
		_quad(Vector3(ps0.x, bottom, ps0.y), Vector3(ps1.x, bottom, ps1.y), s1, s0, -north, ARKADA_WALL,
				low0, low1, high1, high0, SHOULDER + RISE)
		var roof_normal := (s0 - n0).cross(n1 - n0).normalized()
		_quad(n0, n1, s1, s0, roof_normal, ARKADA_CAP)
	_collide(ring)


func _arkada_retail(a: Vector2, b: Vector2, rhythm: Array, portal: bool) -> void:
	var width := kit_front(a, b)
	# The busiest arch stays legible around the sign. Secondary shutters go dark earlier.
	kit_night("retail_podium" if portal else "industrial")
	var bays := kit_rhythm(0.56, width - 0.56, rhythm)
	for i in bays.size():
		var u := bays[i]
		if portal and i == 2:
			kit_lesenes(u - 1.88, u + 1.88, _g + 0.12, _g + 3.34, 3, ARKADA_FRAME, 0.16)
			kit_lobby(u - 1.79, u - 0.09, 3.26, Color("#b6a391"), true)
			kit_lobby(u + 0.09, u + 1.79, 3.26, Color("#b6a391"), true)
		else:
			var half := (width - 1.12) * (0.10 if bays.size() == 4 else 0.16)
			kit_shopfront(u, _g + 0.17, _g + 3.24, half, ARKADA_FRAME, ARKADA_GLASS, ARKADA_WALL)
	kit_night("public_dark")
	kit_curtain(width * 0.18, width * 0.82, _g + 4.88, _g + 6.56, width * 0.135, 1.68,
			ARKADA_GLASS.darkened(0.25), ARKADA_WALL, ARKADA_FRAME.darkened(0.30))
	kit_shade(0.3, width - 0.3, _g + 4.64, 0.20, ARKADA_WALL)
	if portal:
		var sign := bays[2]
		kit_ledge(sign - 4.18, sign + 4.18, _g + 3.55, 0.91, ARKADA_ACCENT.darkened(0.52), 0.17)
		kit_face(0.18)
		kit_letters("ARCADE MARKET", sign, _g + 3.66, 0.64, ARKADA_LETTERS, M_LAMP)
		kit_face(0.0)
		kit_crown_band(_g + 3.71, _g + 4.25, Color("#aaa18c"), sign + 4.38, sign + 5.08)
