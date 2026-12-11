extends "res://scripts/landmarks/shared.gd"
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


# --- Dom Dziennikarza, Foksal 3/5 (docs/landmarks/specs/dom_dziennikarza.md) ---

const DZIENNIKARZA_ORIGIN := Vector2(-53.0, -8.2)
const DZIENNIKARZA_AXIS := Vector2(0.9397, -0.3421)
const DZIENNIKARZA_VERANDA := [
	Vector2(-52.0, -5.5), Vector2(-48.0, 5.1), Vector2(-52.0, 6.6), Vector2(-56.0, -4.2),
]
const DZIENNIKARZA_PAVILION := Rect2(-17.0, 2.0, 13.1, 15.2)
const DZIENNIKARZA_ROOF := Color("#777c86")
const DZIENNIKARZA_WALL := Color("#b88d80")
const DZIENNIKARZA_TRIM := Color("#e3d5be")
const DZIENNIKARZA_FRAME := Color("#f1eee7")
const DZIENNIKARZA_GLASS := Color("#56616c")


func _find_dom_dziennikarza() -> void:
	var outline := _landmark("Dom Dziennikarza")
	if outline.size() < 3:
		return
	# The veranda is its own OSM shell and LoD2 run, while the white pavilion has no shell.
	kit_front(DZIENNIKARZA_ORIGIN, DZIENNIKARZA_ORIGIN + DZIENNIKARZA_AXIS)
	var pavilion := _lrect(DZIENNIKARZA_PAVILION)
	_add_site("dom_dziennikarza", [outline, PackedVector2Array(DZIENNIKARZA_VERANDA), pavilion])


func _build_dom_dziennikarza(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(DZIENNIKARZA_ORIGIN, DZIENNIKARZA_ORIGIN + DZIENNIKARZA_AXIS)
	var eaves := _g + 16.6
	var upper := _g + 20.3
	_prism(outline, _g - 1.2, eaves, DZIENNIKARZA_WALL, DZIENNIKARZA_ROOF)
	_parapet(outline, eaves, 0.23, Color("#ada7a1"))
	var attic := _lrect(Rect2(3.8, 12.4, 12.4, 20.8))
	_prism(attic, eaves, upper, Color("#d5d4cb"), DZIENNIKARZA_ROOF)
	for v: float in [16.1, 21.1, 27.5]:
		_lbox(13.0, v, 1.7, 0.85, upper, upper + 0.75, Color("#999895"), M_STONE,
				DZIENNIKARZA_ROOF.darkened(0.15))
	for at: Vector2 in [Vector2(7.0, 16.0), Vector2(7.6, 22.4), Vector2(6.3, 25.7), Vector2(8.2, 27.0)]:
		_lbox(at.x, at.y, 0.53, 0.43, upper, upper + 0.48, Color("#b4b1a9"))
	_lbox(9.1, 9.5, 1.34, 0.64, eaves, eaves + 0.57, Color("#acaba6"))

	var veranda: PackedVector2Array = site["zone"][1]
	_prism(veranda, _g - 1.2, _g + 5.0, Color("#a49687"), Color("#666268"))
	var pavilion: PackedVector2Array = site["zone"][2]
	var pavilion_wall := Color("#cec9bf")
	_prism(pavilion, _g - 1.2, _g + 4.0, pavilion_wall, Color.TRANSPARENT)
	var plan := DZIENNIKARZA_PAVILION
	_gable(plan.position.x, plan.end.x, plan.get_center().y, plan.size.y * 0.5, _g + 4.0, 0.7,
			pavilion_wall, Color("#e6e1d5"))
	_collide(outline)
	_collide(veranda)
	_collide(pavilion)
	_dziennikarza_fronts(outline, attic, veranda, pavilion, pavilion_wall)


func _dziennikarza_fronts(ring: PackedVector2Array, attic: PackedVector2Array, veranda: PackedVector2Array,
		pavilion: PackedVector2Array, pavilion_wall: Color) -> void:
	# North entry, east returns, the south end, and the long garden face. Use each wall's own plane.
	var rows := [_g + 1.22, _g + 5.1, _g + 9.0, _g + 13.25]
	for face: Array in [
		[2, 1, [1, 1, 1.35, 1, 1]],
		[3, 2, [1, 1, 1, 1, -0.55]],
		[6, 4, [1, 1, 1, 1]],
		[7, 6, [1, 1, 1, 1]],
		[1, 7, [1, 1, 1, -0.7, 1, 1, 1, 1]],
	]:
		var a: Vector2 = ring[face[0]]
		var b: Vector2 = ring[face[1]]
		var width := kit_front(a, b)
		var bays := kit_rhythm(0.85, width - 0.85, face[2])
		kit_night("office_rows", 16.6)
		var dressed: bool = face[0] in [1, 2]
		kit_casements(bays, rows.slice(1), 2.04, 0.63, DZIENNIKARZA_FRAME, DZIENNIKARZA_GLASS,
				Bars.TEE if dressed else Bars.MULLION, false, DZIENNIKARZA_TRIM if dressed else Color.TRANSPARENT)
		kit_casements(bays, rows.slice(0, 1), 1.68, 0.59, DZIENNIKARZA_FRAME, DZIENNIKARZA_GLASS,
				Bars.MULLION, false, Color.TRANSPARENT, [Vector2i(2, 0)] if face[0] == 2 else [])
		kit_shade(0.12, width - 0.12, _g + 16.49, 0.25, DZIENNIKARZA_WALL)
		kit_ledge(0.14, width - 0.14, _g + 4.42, 0.17, DZIENNIKARZA_TRIM, 0.11)
		if face[0] == 2:
			var door := bays[2]
			kit_gateway(door, _g + 0.1, 3.45, 1.05, DZIENNIKARZA_TRIM, false)
			kit_lobby(door - 0.93, door + 0.93, 3.29, Color("#c9b9a0"))
			kit_canopy(door, _g + 4.38, 1.64, 1.20, DZIENNIKARZA_TRIM, DZIENNIKARZA_WALL)

	var width := kit_front(ring[4], ring[3])
	kit_night("office_rows", 16.6)
	kit_panes(kit_rhythm(0.52, width - 0.52, [1, -0.6, 1]), rows.slice(1), 1.05, 1.6, DZIENNIKARZA_GLASS)
	for i in attic.size():
		var a := attic[i]
		var b := attic[(i + 1) % attic.size()]
		width = kit_front_out(a, b, _out(attic, a, b))
		kit_night("office_rows", 20.3)
		var rhythm := [1, 1, -0.7, 1, 1, 1] if width > 15.0 else [1, 1, -0.5, 1]
		kit_casements(kit_rhythm(0.62, width - 0.62, rhythm), [_g + 17.47], 1.45, 0.58,
				DZIENNIKARZA_FRAME, DZIENNIKARZA_GLASS, Bars.MULLION, false)
	# Warm glazed panels in the garden room follow the kit's closing-lobby schedule.
	for i: int in [1, 2, 3]:
		var a := veranda[i]
		var b := veranda[(i + 1) % veranda.size()]
		width = kit_front_out(a, b, _out(veranda, a, b))
		var bays := kit_rhythm(0.34, width - 0.34, [1, 1.08, 1.08, 1] if width > 6.0 else [1, 1])
		var half := minf(width * 0.36 / bays.size(), (width - 0.68) / bays.size() * 0.5 - 0.34)
		kit_ledge(0.30, width - 0.30, _g + 3.44, 0.20, DZIENNIKARZA_TRIM, 0.12)
		for u: float in bays:
			kit_gateway(u, _g + 0.1, 3.11, half, DZIENNIKARZA_TRIM, false)
			kit_lobby(u - half + 0.04, u + half - 0.04, 3.05, Color("#897560"), true)
	# Five narrow seams divide the canvas walls below the pavilion eaves.
	for i: int in [0, 2, 3]:
		var a := pavilion[i]
		var b := pavilion[(i + 1) % pavilion.size()]
		width = kit_front_out(a, b, _out(pavilion, a, b))
		kit_lesenes(0.55, width - 0.55, _g + 0.12, _g + 3.32, 5, Color("#aaa195"), 0.12)
		kit_shade(0.08, width - 0.08, _g + 3.75, 0.29, pavilion_wall)


# --- Wybrzeże Kościuszkowskie blocks (docs/landmarks/specs/wk_blocks_a.md) -----------------------
# The three white balconied blocks and the rear courtyard block across Skwer Cubryny. Both are
# unnamed OSM rings, found by their first point (centrum.json and the index's site_parts).

const WK_RINGS := {
	"wk_blocks_a": Vector2(233.7, -850.0),
	"wk_blocks_b": Vector2(191.1, -789.9),
}
## The street front of wk_blocks_a: u runs from its south-east end to its north-west end, v out to the street.
const WK_A_FROM := Vector2(255.3, -822.6)
const WK_A_TO := Vector2(176.1, -925.3)
const WK_WHITE := Color("#dcdcd6")
const WK_SLAB := Color("#ecece8")
const WK_DARK := Color("#33383d")
const WK_ATTIC := Color("#464c53")
const WK_ROOF := Color("#6c7075")


func _find_wk_blocks() -> void:
	var rings := {}
	for building: Dictionary in data.get("buildings", []):
		var points: Array = building["p"]
		if points.size() < 6 or not str(building.get("name", "")).is_empty():
			continue
		var first := Vector2(points[0], points[1])
		if WK_RINGS.values().has(first):
			rings[first] = _pts(points)
	for key: String in WK_RINGS:
		if not rings.has(WK_RINGS[key]):
			continue
		var parts: Array[PackedVector2Array] = [rings[WK_RINGS[key]]]
		_add_site(key, parts.duplicate())
		sites[-1]["parts"] = parts


func _build_wk_blocks_a(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["parts"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_front(WK_A_FROM, WK_A_TO)
	# Three 6-level blocks (plinth, four balcony floors, a dark set-back top floor) with two
	# lower links, in front-local metres (u along the street, v out of it).
	var blocks: Array = [
		[[0.0, 0.0], [34.8, 0.0], [34.8, -21.8], [4.4, -21.7]],
		[[51.6, 0.0], [82.1, 0.0], [82.1, -22.0], [51.6, -22.4]],
		[[98.9, 0.0], [129.7, 0.0], [134.0, -23.7], [98.9, -23.2]],
	]
	var links: Array = [
		[[34.4, -0.5], [52.0, -0.5], [52.0, -13.3], [34.4, -13.2]],
		[[81.7, -1.2], [99.3, -1.2], [99.3, -16.2], [81.7, -16.0]],
	]
	var link_top := _g + 13.4
	for pts: Array in links:
		var poly := kit_ccw(_lpoly(pts))
		_prism(poly, _g - 0.9, link_top, WK_WHITE.darkened(0.04), Color("#74786f"))
	for pts: Array in blocks:
		var poly := kit_ccw(_lpoly(pts))
		_prism(poly, _g - 0.9, _g + 17.0, WK_WHITE, WK_SLAB)
		var inner := Geometry2D.offset_polygon(poly, -1.5)
		if not inner.is_empty():
			_prism(kit_ccw(inner[0]), _g + 17.0, _g + 20.3, WK_ATTIC, WK_ATTIC)
		_prism(poly, _g + 20.3, _g + 20.8, WK_SLAB, WK_ROOF)
	_collide(ring)
	_wk_a_fronts(blocks, links)


func _wk_a_fronts(blocks: Array, links: Array) -> void:
	var rail := Color("#9fb3bd")
	var floors: Array = []
	for k in 4:
		floors.append(_g + 3.8 + 3.3 * k)
	for pts: Array in blocks:
		kit_front(WK_A_FROM, WK_A_TO)
		var poly := kit_ccw(_lpoly(pts))
		var u0: float = pts[0][0]
		var u1: float = pts[1][0]
		# The street face: dark ribbons between white slabs, glass balustrades, a dark top floor.
		kit_front(WK_A_FROM, WK_A_TO)
		kit_night("flats_warm")
		kit_flat(6.0)
		kit_ribbon(u0 + 1.0, u1 - 1.0, _g + 0.6, 2.3, 3.4, WK_DARK)
		for y: float in floors:
			kit_ribbon(u0 + 0.8, u1 - 0.8, y + 0.3, 2.3, 3.2, WK_DARK)
			kit_balcony_run(u0 + 0.8, u1 - 0.8, y, Rail.GLASS, rail, WK_SLAB, 1.1, WK_WHITE)
		kit_face(-1.5)
		kit_ribbon(u0 + 2.0, u1 - 2.0, _g + 17.3, 2.5, 3.2, WK_DARK)
		kit_face(0.0)
		kit_ledge(u0, u1, _g + 16.85, 0.3, WK_SLAB, 0.25)
		# The gables and the garden face: punched windows, then bare panes.
		for i: int in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var out := _out(poly, a, b)
			var toward := out.dot(Vector2(0.7919, -0.6107))
			if toward > 0.9:
				continue
			var width := kit_front_out(a, b, out)
			kit_night("flats_warm")
			kit_flat(6.0)
			var n := maxi(1, roundi((width - 2.4) / 4.4))
			var cols := kit_rhythm(1.2, width - 1.2, _ones(n))
			var rows: Array = [_g + 1.0]
			for y: float in floors:
				rows.append(y + 0.9)
			if toward > -0.9:
				kit_casements(cols, rows, 1.7, 0.55, WK_DARK, PAL_GLASS_DARK, Bars.NONE, false)
				kit_face(-1.5)
				kit_casements(cols, [_g + 17.7], 1.7, 0.55, WK_DARK, PAL_GLASS_DARK, Bars.NONE, false)
				kit_face(0.0)
			else:
				kit_panes(cols, rows, 1.1, 1.7, PAL_GLASS_DARK, 0.04)
	for pts: Array in links:
		kit_front(WK_A_FROM, WK_A_TO)
		var poly := kit_ccw(_lpoly(pts))
		for i: int in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var width := kit_front_out(a, b, _out(poly, a, b))
			if width < 5.0:
				continue
			kit_night("flats_warm")
			kit_flat(6.0)
			var n := maxi(1, roundi((width - 1.6) / 3.4))
			var cols := kit_rhythm(0.8, width - 0.8, _ones(n))
			var rows: Array = [_g + 1.0]
			for k in 3:
				rows.append(_g + 4.4 + 3.2 * k)
			kit_casements(cols, rows, 1.8, 0.55, WK_DARK, PAL_GLASS_DARK, Bars.NONE, false)


func _ones(n: int) -> Array:
	var out: Array = []
	for i in n:
		out.append(1)
	return out


func _build_wk_blocks_b(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["parts"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var wall := Color("#c4beb0")
	var poly := kit_ccw(ring)
	var top := _g + 23.0
	_prism(poly, _g - 1.2, top, wall, WK_ROOF)
	_parapet(poly, top, 0.45, wall.lightened(0.12))
	_collide(ring)
	# Seven storeys of tall windows; the faces turned to the street and to the north-west take
	# casements, the rest bare panes.
	var street := Vector2(0.7919, -0.6107)
	var north_west := Vector2(-0.6107, -0.7919)
	var frame := Color("#3d3f43")
	var rows: Array = []
	for k in 7:
		rows.append(_g + 1.1 + 3.1 * k)
	for i: int in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var out := _out(poly, a, b)
		var width := kit_front_out(a, b, out)
		if width < 5.0:
			continue
		# Profile: flats_warm (housing default; no night photo, family default)
		kit_night("flats_warm")
		kit_flat(6.0)
		var n := maxi(1, roundi((width - 1.6) / 3.4))
		var cols := kit_rhythm(0.8, width - 0.8, _ones(n))
		if width >= 12.0 and (out.dot(street) > 0.5 or out.dot(north_west) > 0.5):
			kit_casements(cols, rows, 1.9, 0.6, frame, PAL_GLASS_DARK, Bars.NONE, false)
		else:
			kit_panes(cols, rows, 1.2, 1.8, PAL_GLASS_DARK, 0.04)


# --- The blocks behind the Wybrzeże blocks (docs/landmarks/specs/wk_back.md) -----------------------
# Plain mapped outlines in the Pawilon Tańca reel's background: the new slab beside the power
# station, the sand-coloured west wing of the courtyard block, and four Lipowa houses. L2, found by
# their first point like wk_blocks_*; `WKB` holds each one's dress.

const WKB := {
	"wk_back_a": {"at": [Vector2(186.5, -715.8)], "h": 20.8, "wall": "#cbc8c0", "slab": "#e2e0da",
			"frame": "#3a4047", "floors": 6, "pitch": 3.3, "style": "ribbon", "roof": ["flat"]},
	"wk_back_b": {"at": [Vector2(88.6, -866.6)], "h": 24.1, "wall": "#dbc78f", "slab": "#efe6d0",
			"frame": "#4a3d33", "floors": 8, "pitch": 2.95, "style": "casement", "roof": ["flat"]},
	"wk_back_c": {"at": [Vector2(13.5, -847.5)], "h": 17.5, "wall": "#e6e3da", "slab": "#f2f0ea",
			"frame": "#4a4f55", "floors": 5, "pitch": 3.2, "style": "casement", "roof": ["flat"]},
	"wk_back_d": {"at": [Vector2(65.1, -822.7)], "h": 20.8, "wall": "#e2dccb", "slab": "#f0ebde",
			"frame": "#4b4540", "floors": 6, "pitch": 3.2, "style": "casement", "roof": ["hip"]},
	"wk_back_e": {"at": [Vector2(77.1, -772.5), Vector2(91.3, -769.0)], "h": 20.8, "wall": "#dcd8cc",
			"slab": "#ece8dc", "frame": "#4b4540", "floors": 6, "pitch": 3.2, "style": "casement",
			"roof": ["flat", "hip"]},
}
const WKB_ROOF := Color("#6d7176")
const WKB_TILES := Color("#a34b3e")
## What the reel's camera sees: the direction from the scene to it (north-north-east).
const WKB_CAMERA := Vector2(0.249, -0.969)


func _find_wk_back() -> void:
	var rings := {}
	for building: Dictionary in data.get("buildings", []):
		var points: Array = building["p"]
		if points.size() < 6 or not str(building.get("name", "")).is_empty():
			continue
		rings[Vector2(points[0], points[1])] = _pts(points)
	for key: String in WKB:
		var parts: Array[PackedVector2Array] = []
		for first: Vector2 in WKB[key]["at"]:
			if rings.has(first):
				parts.append(rings[first])
		if parts.size() != (WKB[key]["at"] as Array).size():
			continue
		_add_site(key, parts.duplicate())
		sites[-1]["parts"] = parts


func _build_wk_back(site: Dictionary) -> void:
	var spec: Dictionary = WKB[str(site["key"])]
	_mode = M_STONE
	var wall := Color(str(spec["wall"]))
	var slab := Color(str(spec["slab"]))
	var part := 0
	for ring: PackedVector2Array in site["parts"]:
		_g = _ground_under(ring)
		var poly := kit_ccw(_simplify(ring, 0.8))
		var top := _g + float(spec["h"])
		_prism(poly, _g - 1.2, top, wall, WKB_ROOF)
		part += 1
		if spec["roof"][part - 1] == "hip":
			_wkb_hip(poly, top)
		else:
			_parapet(poly, top, 0.4, slab)
		_collide(ring)
		_wkb_faces(poly, spec, wall, slab)


## Two stepped courses of tiles over the eaves: a hipped roof for a ring a pyramid cannot cover.
func _wkb_hip(poly: PackedVector2Array, eave: float) -> void:
	var low := Geometry2D.offset_polygon(poly, -1.4)
	if low.size() != 1:
		return
	_prism(kit_ccw(low[0]), eave - 0.1, eave + 1.5, WKB_TILES, WKB_TILES.darkened(0.1))
	var high := Geometry2D.offset_polygon(low[0], -1.8)
	if high.size() == 1:
		_prism(kit_ccw(high[0]), eave + 1.5, eave + 2.9, WKB_TILES.lightened(0.04), WKB_TILES.darkened(0.12))


func _wkb_faces(poly: PackedVector2Array, spec: Dictionary, wall: Color, slab: Color) -> void:
	var frame := Color(str(spec["frame"]))
	var rows: Array = []
	for k in int(spec["floors"]):
		rows.append(_g + 1.0 + float(spec["pitch"]) * k)
	for i: int in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var out := _out(poly, a, b)
		var width := kit_front_out(a, b, out)
		if width < 4.0:
			continue
		# Profile: flats_warm (housing default; no night photo, family default)
		kit_night("flats_warm")
		kit_flat(6.0)
		var seen := out.dot(WKB_CAMERA) > -0.35
		if spec["style"] == "ribbon":
			if seen:
				for y: float in rows:
					kit_ribbon(0.9, width - 0.9, y + 0.2, 1.9, 3.2, frame)
			else:
				kit_panes(kit_rhythm(0.8, width - 0.8, _ones(maxi(1, roundi((width - 1.6) / 3.6)))), rows, 1.2, 1.8, PAL_GLASS_DARK, 0.04)
			continue
		var n := maxi(1, roundi((width - 1.6) / 3.3))
		var cols := kit_rhythm(0.8, width - 0.8, _ones(n))
		if seen:
			kit_casements(cols, rows, 1.75, 0.55, frame, PAL_GLASS_DARK, Bars.NONE, false)
			kit_ledge(0.0, width, _g + 3.3, 0.25, slab, 0.12)
		else:
			kit_panes(cols, rows, 1.1, 1.7, PAL_GLASS_DARK, 0.04)
