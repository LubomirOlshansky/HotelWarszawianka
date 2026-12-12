extends "res://scripts/landmarks/shared.gd"
## Whole-building models on Tamka, Kruczkowskiego and beneath the Poniatowski viaduct.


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


# --- Nordic Park (docs/landmarks/specs/nordic_park.md) ------------------------------------

const NORDIC_GRANITE := Color("#8a4c40")
const NORDIC_PIER := Color("#7c4238")
const NORDIC_STONE := Color("#b9b6ad")
const NORDIC_BACK := Color("#bcbdbb")
const NORDIC_GLASS := Color("#5f8fa8")
const NORDIC_CURVE := Color("#4d8278")
const NORDIC_MULLION := Color("#c9ccd0")
const NORDIC_DARK := Color("#2a2c30")
const NORDIC_ROOF := Color("#5f6063")
const NORDIC_ROOF_EDGE := Color("#d9dcdc")


func _find_nordic_park() -> void:
	# This named OSM outline is already in the sector index's landmarks, as well as centrum.json.
	var outline := _landmark("Nordic Park")
	if outline.size() != 41:
		return
	# The OSM vertex mean lands in the open L. The white tenement's centre is east
	# of the hull. Build and collide on the outline, with the hull for replacement.
	var hull := Geometry2D.convex_hull(outline)
	hull.resize(hull.size() - 1)
	_add_site("nordic_park", [outline, hull])
	var site := sites[-1]
	site["box"] = (site["box"] as Rect2).grow(2.0)
	site["replaces_photo_front"] = "b5418"


func _build_nordic_park(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	# OSM vertices around the garden, railway and curve. Two cuts split the office
	# volumes, and the last cut separates the stair shaft from the wing.
	var rear_cut := outline[0].lerp(outline[1], 0.35)
	var front_cut := outline[20].lerp(outline[19], 0.58)
	var tower_cut := outline[40].move_toward(outline[0], 2.1)
	var wing := PackedVector2Array([outline[0], rear_cut, front_cut])
	# The punched upper wall is straight over the small recesses in the mapped plinth.
	wing.append(outline[20])
	wing.append_array(outline.slice(33, 38))
	wing.append(tower_cut)
	var block := PackedVector2Array([rear_cut, outline[1], outline[16], outline[17],
			outline[18], outline[19], front_cut])
	var corner := PackedVector2Array()
	for i: int in [1, 2, 3, 4, 5, 7, 9, 11, 12, 13, 14, 15, 16]:
		corner.append(outline[i])
	var tower := outline.slice(37)
	tower.append(tower_cut)
	var wing_y: float = map.terrain_height(480.0, -63.0)
	var block_y: float = map.terrain_height(500.0, -47.0)
	var corner_y: float = map.terrain_height(504.0, -37.0)
	var tower_y: float = map.terrain_height(451.2, -60.3)
	var wing_top := wing_y + 25.0
	var block_eaves := block_y + 25.0
	# A small step between the central slab and the overlapping corner blade.
	var block_top := block_y + 29.64
	var corner_eaves := corner_y + 25.0
	var base_top := block_y + 4.65
	_mode = M_STONE
	_nordic_shell(wing, wing_y, wing_top, [1, wing.size() - 2], [0, wing.size() - 1], [2, 3], base_top)
	_nordic_shell(block, block_y, block_eaves, [1, block.size() - 1], [0], [5], base_top)
	_nordic_shell(corner, corner_y, corner_eaves, [corner.size() - 1], [0, 1, 2], [3], corner_y + 4.65)
	_nordic_shell(tower, tower_y, tower_y + 28.0, [], [], [], base_top)

	# The central slab steps along the garden wall. The viaduct slab follows the
	# mapped curve, standing 0.7 m past the lower facade with the glazing inset behind it.
	var block_roof := PackedVector2Array([Vector2(488.8, -65.0), Vector2(498.2, -54.7),
			Vector2(500.5, -56.7), Vector2(511.8, -43.4), Vector2(501.1, -38.3),
			Vector2(491.4, -47.7), Vector2(492.6, -48.8), Vector2(483.0, -59.7)])
	var corner_roof := PackedVector2Array([Vector2(494.8, -39.8), Vector2(523.3, -49.7),
			Vector2(529.3, -30.85)])
	corner_roof.append_array(_ring_out(corner, 0.70).slice(4, -1))
	_g = block_y
	_nordic_upper(block_roof, minf(wing_top, block_eaves), block_top, NORDIC_GLASS)
	_g = corner_y
	_nordic_upper(corner_roof, minf(corner_eaves, block_eaves), corner_y + 30.0, NORDIC_CURVE)
	_nordic_garden(outline, block_y, base_top, minf(wing_top, block_eaves))
	_nordic_logo_pier(block, block_y, block_eaves)
	_nordic_wing(wing, wing_y, base_top, wing_top)
	_nordic_corner(corner, corner_y, corner_eaves)
	_nordic_tower(tower, tower_y)
	_nordic_roof_plant(wing_top, block_top, corner_y + 30.0)

	# Keep a continuous car wall even where the ground-floor façade is recessed.
	_collide_span(outline, _ground_under(outline) - 1.0, maxf(block_eaves, corner_eaves))


## Caps and outside walls of the footprint pieces. The cuts meet inside the building.
func _nordic_shell(ring: PackedVector2Array, ground: float, top: float,
		joins: Array[int], rear: Array[int], recessed: Array[int], base_top: float) -> void:
	_g = ground
	var foot := _ground_under(ring) - 0.5
	for i in ring.size():
		if i in joins:
			continue
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		_wall(a, b, base_top if i in recessed else foot, top, out,
				NORDIC_BACK if i in rear else NORDIC_GRANITE)
		# The railway and court orbits show pale walls with square openings in a plain grid.
		if i in rear and a.distance_to(b) > 8.0:
			var width := kit_front_out(a, b, out)
			kit_night("office_rows")
			var rows: Array = []
			for r in 5:
				rows.append(ground + 5.0 + r * 3.65)
			kit_panes(_spread(0.8, width - 0.8, roundi(width / 2.65)), rows, 1.15, 1.3,
					NORDIC_GLASS.darkened(0.40))
	_cap(ring, top, NORDIC_ROOF)


func _nordic_upper(roof: PackedVector2Array, bottom: float, top: float, glass: Color) -> void:
	var walls := _ring_out(roof, -2.75)
	var underside := top - 0.30
	_prism(walls, bottom - 0.08, underside, NORDIC_DARK, Color.TRANSPARENT)
	for i in walls.size():
		var a := walls[i]
		var b := walls[(i + 1) % walls.size()]
		var width := kit_front_out(a, b, _out(walls, a, b))
		kit_night("office_rows")
		kit_ribbon(0.24, width - 0.24, bottom + 0.32, underside - bottom - 0.50,
				1.35, NORDIC_MULLION, glass.darkened(0.12))
	_prism(roof, underside, top, NORDIC_ROOF_EDGE, Color.TRANSPARENT)
	_cap(walls, top, NORDIC_ROOF)
	_strip(walls, roof, top, NORDIC_ROOF_EDGE)
	_strip(walls, roof, underside, NORDIC_ROOF_EDGE.darkened(0.23), true)


## Three broad curtain-wall bays overlook the garden. The lobby is recessed from the piers.
func _nordic_garden(outline: PackedVector2Array, ground: float, base_top: float, eaves: float) -> void:
	_g = ground
	var a := outline[19]
	var b := outline[20]
	var width := kit_front_out(a, b, _out(outline, a, b))
	kit_flat(0.0)  # Profile: office_rows (floor runs, shared rank by storey)
	kit_night("office_rows")
	var bay_width := (width - 0.5) / 3.0
	for i in 3:
		var left := 0.25 + bay_width * i
		kit_curtain(left + 0.22, left + bay_width - 0.22, base_top + 1.65, eaves - 0.21,
				1.20, 3.70, NORDIC_GLASS.darkened(0.22), NORDIC_GLASS, NORDIC_MULLION)
	for i in 4:
		var u := 0.27 + (width - 0.54) * i / 3.0
		_lbox(u, -0.17, 0.24, 0.31, base_top + 1.43, eaves - 0.08, NORDIC_STONE)
		_lbox(u, -0.34, 0.27, 0.29, ground - 0.6, base_top + 0.12, NORDIC_PIER)
	_kbox(0.0, width, -2.05, 0.17, base_top - 0.12, base_top + 0.95, NORDIC_STONE)
	_kquad(0.06, width - 0.06, base_top + 0.95, base_top + 1.65, 0.06, NORDIC_DARK)
	kit_shade(0.06, width - 0.06, base_top - 0.12, 0.27, NORDIC_STONE)

	kit_face(-2.04)
	_kbox(0.0, width, -2.42, -2.04, ground - 0.65, base_top - 0.17, NORDIC_PIER)
	var lobby_bays: Array[int] = []
	var n := 18
	lobby_bays.assign(range(3, 14))
	kit_curtain(0.14, width - 0.14, ground + 0.15, base_top - 0.23,
			(width - 0.28) / n, 4.3, Color("#857d65"), NORDIC_DARK, NORDIC_MULLION, lobby_bays)
	kit_face(-1.93)
	kit_canopy(width * 0.49, ground + 3.48, 2.25, 2.19, NORDIC_STONE, NORDIC_DARK)


## The garden wing's granite panel, with five punched bays and glazing beside the stair shaft.
func _nordic_wing(wing: PackedVector2Array, ground: float, base_top: float, top: float) -> void:
	_g = ground
	var a := wing[3]
	var b := wing[4]
	var wing_out := _out(wing, a, b)
	var width := kit_front_out(a, b, wing_out)
	kit_night("office_rows")
	kit_ribbon(0.26, width - 0.26, top - 3.6, 3.24, 1.2, NORDIC_MULLION, NORDIC_GLASS)
	kit_casements(kit_rhythm(0.5, width - 0.5, [1, 1, 1, 1, 1]),
			[base_top + 4.1, base_top + 8.2, base_top + 12.3], 1.24, 0.63,
			NORDIC_PIER.darkened(0.34), NORDIC_GLASS.darkened(0.27), Bars.NONE, false)
	_kbox(0.0, width, -2.08, 0.18, base_top - 0.14, base_top + 0.95, NORDIC_STONE)
	_kquad(0.09, width - 0.09, base_top + 0.95, base_top + 1.67, 0.06, NORDIC_DARK)
	# Two square supports and a barrier across the deep garage mouth.
	var garage := width * (0.29 if _o.is_equal_approx(b) else 0.71)
	for u in [garage - 3.34, garage + 3.34]:
		_lbox(u, -0.38, 0.34, 0.34, ground - 0.65, base_top - 0.09, NORDIC_PIER)
	_kbox(0.0, width, -2.42, -2.04, ground - 0.65, base_top, NORDIC_PIER)
	# Close the inside corner where the two recessed ground-floor fronts meet.
	var garden_out := _out(wing, wing[2], a)
	var foot := minf(ground, map.terrain_height(a.x, a.y)) - 0.65
	_wall(a - wing_out * 2.04, a - garden_out * 2.04, foot, base_top - 0.10,
			(wing_out + garden_out).normalized(), NORDIC_PIER)
	_kquad(garage - 3.0, garage + 3.0, ground, ground + 3.0, -2.00, NORDIC_DARK)
	kit_face(-2.04)
	var shop_u := width * (0.76 if garage < width * 0.5 else 0.24)
	kit_ribbon(shop_u - 2.1, shop_u + 2.1, ground + 0.2, 3.15, 1.12,
			NORDIC_MULLION, NORDIC_GLASS.darkened(0.5))
	_lbox(garage - 2.87, -0.10, 0.13, 0.13, ground - 0.45, ground + 1.10, NORDIC_PIER)
	_lbox(garage - 0.10, -0.10, 2.83, 0.055, ground + 0.92, ground + 1.05, NORDIC_ROOF_EDGE)
	for i in 4:
		_kquad(garage - 2.49 + i * 1.36, garage - 2.03 + i * 1.36,
				ground + 0.92, ground + 1.05, -0.015, NORDIC_PIER)
	var sign_u := garage - 3.05 if garage < width * 0.5 else garage + 3.05
	_lbox(sign_u, 0.45, 0.94, 0.27, ground - 0.55, ground + 1.14, NORDIC_STONE)
	kit_face(0.72)
	kit_letters("NORDIC PARK", sign_u, ground + 0.58, 0.17, NORDIC_PIER.darkened(0.32))

	# The glazed return wraps towards the tower beside the five-bay granite panel.
	a = wing[4]
	b = wing[5]
	width = kit_front_out(a, b, _out(wing, a, b))
	kit_night("office_rows")
	kit_curtain(0.18, width - 0.18, base_top + 1.62, top - 0.36, 1.30, 3.68,
			NORDIC_GLASS.darkened(0.16), NORDIC_GLASS, NORDIC_MULLION)


## The curve keeps its horizontal bands, turning into the short granite panel at the tenement.
func _nordic_corner(corner: PackedVector2Array, ground: float, eaves: float) -> void:
	_g = ground
	var glass_bottom := eaves - 18.5
	for i in range(4, corner.size() - 1):
		var a := corner[i]
		var b := corner[i + 1]
		var width := kit_front_out(a, b, _out(corner, a, b))
		kit_night("office_rows")
		kit_curtain(0.035, width - 0.035, glass_bottom, eaves - 0.16,
				1.08, 3.67, NORDIC_CURVE, NORDIC_STONE.lerp(NORDIC_CURVE, 0.46), NORDIC_MULLION)
		_kquad(0.02, width - 0.02, ground + 0.15, glass_bottom - 0.02, 0.03, NORDIC_MULLION.darkened(0.55))
		var bays := maxi(1, roundi(width / 1.15))
		kit_panes(_spread(0.0, width, bays), [ground + 0.19],
				width / bays - 0.12, glass_bottom - ground - 0.26, NORDIC_CURVE.darkened(0.60), 0.065, false)
		kit_ledge(0.015, width - 0.015, ground + 4.54, 0.95, NORDIC_STONE, 0.13)

	var a := corner[3]
	var b := corner[4]
	var width := kit_front_out(a, b, _out(corner, a, b))
	kit_night("office_rows")
	kit_curtain(0.035, width - 0.035, glass_bottom, eaves - 0.16,
			1.13, 3.67, NORDIC_CURVE, NORDIC_CURVE.darkened(0.25), NORDIC_MULLION)
	# The pale band rounds the corner over the recessed street-level shopfronts.
	_kbox(0.0, width, -1.04, 0.13, ground + 4.54, ground + 5.49, NORDIC_STONE)
	_kbox(0.0, width, -1.42, -1.03, ground - 0.65, ground + 4.63, NORDIC_DARK)
	for u: float in [0.6, width * 0.40, width * 0.69, width - 0.6]:
		_lbox(u, -0.27, 0.28, 0.28, ground - 0.65, ground + 4.58, NORDIC_PIER)
	kit_face(-1.03)
	kit_ribbon(0.18, width - 0.18, ground + 0.32, 3.75, 1.45, NORDIC_MULLION.darkened(0.38),
			NORDIC_CURVE.darkened(0.54))
	kit_face(0.0)
	var panel_start := width * 0.40
	var panel_end := width - 1.20
	_kbox(panel_start, panel_end, 0.10, 0.39, glass_bottom - 1.15, eaves - 4.0, NORDIC_GRANITE)
	kit_face(0.39)
	kit_casements(kit_rhythm(panel_start + 0.40, panel_end - 0.40, [1, 1, 1, 1, 1]),
			[glass_bottom + 0.65, glass_bottom + 4.72, glass_bottom + 8.80], 1.46, 0.65,
			NORDIC_PIER.darkened(0.36), NORDIC_CURVE.darkened(0.15), Bars.NONE, false)


## The granite pier at the garden end of the curve, with its high office lettering.
func _nordic_logo_pier(block: PackedVector2Array, ground: float, eaves: float) -> void:
	_g = ground
	var a := block[2]
	var b := block[3]
	var width := kit_front_out(a, b, _out(block, a, b))
	var u := width * 0.5
	_lbox(u, -0.38, 2.65, 0.55, ground - 0.65, eaves + 1.45, NORDIC_PIER)
	kit_face(0.17)
	kit_night("office_rows")
	kit_casements([u - 1.05], [ground + 6.6, ground + 10.2, ground + 13.8, ground + 17.4],
			1.15, 0.52, NORDIC_MULLION, NORDIC_GLASS.darkened(0.26), Bars.NONE, false)
	var q := _w(u - 1.05, 0.25)
	_disc(Vector3(q.x, ground + 22.0, q.y), Vector3(_b.x, 0.0, _b.y), 0.65, 12, NORDIC_DARK)
	var sign_light := Color("#f4f6ff")
	kit_edge_line(Vector2(u - 2.39, ground + 24.11), Vector2(u + 2.39, ground + 24.11), sign_light, 0.28)
	kit_face(0.23)
	kit_letters("NORDIC PARK", u, ground + 24.34, 0.60, sign_light, M_LAMP)


## Narrow dark glazing and the round opening sit side by side on the shaft above the rail arch.
func _nordic_tower(tower: PackedVector2Array, ground: float) -> void:
	_g = ground
	var a := tower[0]
	var b := tower[1]
	var width := kit_front_out(a, b, _out(tower, a, b))
	var slot_u := width * (0.82 if _o.is_equal_approx(b) else 0.18)
	kit_face(0.0)
	_kquad(slot_u - 0.59, slot_u + 0.59, ground + 0.65, ground + 25.5, 0.045, NORDIC_MULLION.darkened(0.28))
	_kquad(slot_u - 0.51, slot_u + 0.51, ground + 0.76, ground + 25.38, 0.08,
			NORDIC_GLASS.darkened(0.45), M_STONE)
	for row in 7:
		var y := ground + 2.8 + row * 3.55
		_kquad(slot_u - 0.52, slot_u + 0.52, y, y + 0.066, 0.11, NORDIC_MULLION.darkened(0.25))
	var oculus := width * (0.37 if slot_u > width * 0.5 else 0.63)
	var outer := Vector3(_b.x, 0.0, _b.y)
	var p := _w(oculus, 0.035)
	var centre := Vector3(p.x, ground + 23.65, p.y)
	_disc(centre, outer, 0.82, 16, NORDIC_STONE)
	_disc(centre + outer * 0.045, outer, 0.69, 16, NORDIC_DARK)
	_ring_slab(tower, ground + 27.68, ground + 28.16, 0.09, NORDIC_ROOF_EDGE.darkened(0.20))


func _nordic_roof_plant(wing_top: float, block_top: float, corner_top: float) -> void:
	kit_front(Vector2(477.5, -72.3), Vector2(478.2, -71.5))
	_lbox(0.0, 0.0, 1.55, 0.92, wing_top - 0.05, wing_top + 1.42, NORDIC_BACK)
	_lbox(3.30, 0.20, 0.92, 1.04, wing_top - 0.05, wing_top + 0.81, NORDIC_ROOF)
	kit_front(Vector2(498.6, -48.2), Vector2(499.3, -47.4))
	_lbox(0.0, 0.0, 1.20, 1.55, block_top - 0.05, block_top + 1.14, NORDIC_BACK)
	kit_front(Vector2(511.6, -36.4), Vector2(512.5, -36.7))
	_lbox(0.0, 0.0, 1.25, 0.70, corner_top - 0.05, corner_top + 1.05, NORDIC_BACK)
	_lbox(1.86, -1.1, 0.58, 0.49, corner_top - 0.05, corner_top + 0.72, NORDIC_ROOF)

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
## Pale grey stone panels (not white), cantilevered slabs, dark brown wood-look bands: the dress
## F's two Street View shots show on the corner block and its neighbours (refit 2026-12-11).
const WK_WHITE := Color("#bbbab2")
const WK_SLAB := Color("#dad9d2")
const WK_DARK := Color("#33383d")
const WK_BROWN := Color("#4a3832")
const WK_ATTIC := Color("#54423b")
const WK_RAIL := Color("#9db4ae")
## Balcony runs per floor as fractions of a block's width, and their depth: offset so the slabs
## step along the front like the photographed stacks (second block mirrored).
const WK_RUNS := [[0.0, 1.0, 1.7], [0.0, 0.72, 2.0], [0.24, 1.0, 2.0], [0.0, 0.8, 1.9]]
const WK_ROOF := Color("#6c7075")


## SYRENKA, the ice-cream café (F, 2026-12-11, v4 pin 4: "a little café and people queue for ice cream"),
## in the NW block's ground floor on the Wybrzeże front: its span along the front (u, the block's own),
## the serving hatch at shared.gd WK_LODY_U. A parody of a Warsaw mermaid's name; the pavement tables.
const WK_LODY_U0 := 104.6
const WK_LODY_U1 := 119.0
const WK_LODY_PINK := Color("#e8a0b4")
const WK_LODY_MINT := Color("#9ed6c0")
const WK_LODY_CREAM := Color("#f3e9dc")
const WK_LODY_BOARD := Color("#2c3a34")
## Table spots: u, v (the front's local metres, v out to the street).
const WK_LODY_TABLES := [[121.0, 2.5], [124.4, 2.9], [127.6, 2.4]]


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
		_parapet(poly, _g + 20.8, 0.3, WK_SLAB)
	for pts: Array in links:
		var lpoly := kit_ccw(_lpoly(pts))
		_parapet(lpoly, link_top, 0.3, WK_SLAB.darkened(0.05))
		var turf := Geometry2D.offset_polygon(lpoly, -1.3)
		if turf.size() == 1:
			_prism(kit_ccw(turf[0]), link_top - 0.05, link_top + 0.2, WK_SEDUM.darkened(0.14), WK_SEDUM)
	_wk_a_roofs(blocks)
	_collide(ring)
	_wk_a_fronts(blocks, links)


## The rooftop plant of each block as the top view shows it: a skylight strip down the middle with
## a lift overrun and a stair house at either side, a row of air-conditioning units towards the
## street, vent pipes, three pale plant boxes along the back. The second block is mirrored.
func _wk_a_roofs(blocks: Array) -> void:
	var y := _g + 20.8
	var block_i := 0
	for pts: Array in blocks:
		kit_front(WK_A_FROM, WK_A_TO)
		var u0: float = pts[0][0]
		var u1: float = pts[1][0]
		var depth: float = absf(float(pts[2][1])) - 1.0
		var span := u1 - u0
		var flip := block_i == 1
		var d := _a
		var put := func(fu: float, fv: float, kind: int) -> void:
			var uu := u0 + span * (1.0 - fu if flip else fu)
			_wk_thing(kind, _w(uu, -depth * fv), d, y)
		for fu: float in [0.26, 0.38, 0.50]:
			put.call(fu, 0.50, 2)
		put.call(0.80, 0.52, 4)
		put.call(0.12, 0.72, 4)
		for fu: float in [0.16, 0.32, 0.48, 0.64, 0.84]:
			put.call(fu, 0.20, 0)
		for fu: float in [0.22, 0.58, 0.90]:
			put.call(fu, 0.84, 1)
		put.call(0.70, 0.30, 3)
		put.call(0.07, 0.40, 3)
		put.call(0.62, 0.74, 5)
		block_i += 1


func _wk_a_fronts(blocks: Array, links: Array) -> void:
	var floors: Array = []
	for k in 4:
		floors.append(_g + 3.8 + 3.3 * k)
	var block_i := 0
	for pts: Array in blocks:
		kit_front(WK_A_FROM, WK_A_TO)
		var poly := kit_ccw(_lpoly(pts))
		var u0: float = pts[0][0]
		var u1: float = pts[1][0]
		var span := u1 - u0 - 1.6
		# The street face: pale grey stone panels with joints, dark brown bands, offset slabs
		# with glass balustrades, a brown set-back top floor behind a glass terrace rail.
		kit_front(WK_A_FROM, WK_A_TO)
		kit_night("flats_warm")
		kit_flat(6.0)
		if block_i == 2:
			# the ice-cream café (SYRENKA) takes the middle of the NW block's ground floor
			kit_ribbon(u0 + 1.0, WK_LODY_U0 - 0.3, _g + 0.6, 2.3, 3.4, WK_DARK)
			kit_ribbon(WK_LODY_U1 + 0.3, u1 - 1.0, _g + 0.6, 2.3, 3.4, WK_DARK)
		else:
			kit_ribbon(u0 + 1.0, u1 - 1.0, _g + 0.6, 2.3, 3.4, WK_DARK)
		for k: int in floors.size():
			var y: float = floors[k]
			var run: Array = WK_RUNS[k]
			var f0: float = run[0]
			var f1: float = run[1]
			if block_i == 1:
				var keep := f0
				f0 = 1.0 - f1
				f1 = 1.0 - keep
			kit_ribbon(u0 + 0.8, u1 - 0.8, y + 0.3, 2.3, 3.2, WK_BROWN)
			kit_balcony_run(u0 + 0.8 + span * f0, u0 + 0.8 + span * f1, y, Rail.GLASS, WK_RAIL, WK_SLAB, run[2], WK_WHITE)
		kit_balcony_run(u0 + 0.2, u1 - 0.2, _g + 17.0, Rail.GLASS, WK_RAIL, WK_SLAB, 0.25)
		kit_face(-1.5)
		kit_ribbon(u0 + 2.0, u1 - 2.0, _g + 17.3, 2.5, 3.2, WK_BROWN)
		kit_face(0.0)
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
				var corner := block_i == 2 and out.dot(Vector2(-0.6107, -0.7919)) > 0.5 and width > 8.0
				if corner:
					_wk_a_corner(_lpoly(pts)[1], a, width, floors)
					rows = rows.slice(1)
				kit_casements(cols, rows, 1.7, 0.55, WK_BROWN, PAL_GLASS_DARK, Bars.NONE, false)
				kit_face(-1.5)
				kit_casements(cols, [_g + 17.7], 1.7, 0.55, WK_BROWN, PAL_GLASS_DARK, Bars.NONE, false)
				kit_face(0.0)
			else:
				kit_panes(cols, rows, 1.1, 1.7, PAL_GLASS_DARK, 0.04)
		if block_i == 2:
			_wk_a_lodziarnia()
		block_i += 1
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


## The corner block's Lipowa gable (photo 1): a dark glazed shop floor with louvre panels, and the
## street balconies wrapping round the corner end at the second and fourth floors. `street_end`
## is the gable's vertex on the street line; `a` the vertex u runs from.
func _wk_a_corner(street_end: Vector2, a: Vector2, width: float, floors: Array) -> void:
	var from_street := a.distance_to(street_end) < 1.5
	var s0 := 0.0 if from_street else width * 0.55
	var s1 := width * 0.45 if from_street else width
	kit_shop_band(1.0, width - 4.2, _g + 0.5, _g + 3.1, 3.0, PAL_GLASS_DARK)
	kit_bands(width - 3.9, width - 1.0, _g + 0.6, _g + 2.9, 0.3, WK_DARK)
	for k: int in [0, 2]:
		kit_balcony_run(s0 + 0.3, s1 - 0.3, floors[k], Rail.GLASS, WK_RAIL, WK_SLAB, 1.7, WK_WHITE)


## The café's front on the NW block (kit frame of the street front, u along it, v out): glass with the
## shop light, a serving hatch with a shelf, a door, a pink fascia carrying the neon name, a striped
## awning 1.5 m out over the queue's place, a menu board on the pavement and three small tables with
## two chairs each, every one on its own ground sample (the embankment street slopes).
func _wk_a_lodziarnia() -> void:
	kit_front(WK_A_FROM, WK_A_TO)
	kit_face(0.0)
	_mode = M_STONE
	var y0 := _g + 0.5
	kit_shop_band(WK_LODY_U0 + 0.6, WK_LODY_U + -1.4, y0, _g + 2.9, 3.2, PAL_GLASS_DARK, 1.0)
	# the hatch: a lit opening with a shelf, a pink frame
	kit_shop_bay(WK_LODY_U, _g + 1.1, _g + 2.7, 1.0, WK_LODY_PINK, Color("#f2c88a"))
	_kbox(WK_LODY_U - 1.1, WK_LODY_U + 1.1, 0.0, 0.45, _g + 1.05, _g + 1.15, WK_LODY_CREAM)
	kit_door(WK_LODY_U + 2.3, y0, 2.3, 0.55, WK_LODY_PINK, WK_LODY_MINT.darkened(0.3))
	kit_shop_band(WK_LODY_U + 3.4, WK_LODY_U1 - 0.6, y0, _g + 2.9, 3.2, PAL_GLASS_DARK, 1.0)
	# the fascia and its neon name
	_kbox(WK_LODY_U0, WK_LODY_U1, 0.0, 0.3, _g + 3.0, _g + 3.55, WK_LODY_PINK)
	var sign_at := _w((WK_LODY_U0 + WK_LODY_U1) * 0.5, 0.36)
	signs.append(["SYRENKA", Vector3(sign_at.x, _g + 3.27, sign_at.y), Vector3(_b.x, 0.0, _b.y), 0.32, Color(1.0, 0.92, 0.95)])
	# the awning: a stripe every 0.9 m, pink and cream, sloping out and down, a valance on its edge
	var n := Vector3(_b.x * 0.5, 0.87, _b.y * 0.5)
	var stripes := roundi((WK_LODY_U1 - WK_LODY_U0) / 0.9)
	var sw := (WK_LODY_U1 - WK_LODY_U0) / float(stripes)
	for k in stripes:
		var ua := WK_LODY_U0 + sw * k
		var ub := ua + sw
		var col := WK_LODY_PINK if k % 2 == 0 else WK_LODY_CREAM
		var a := _w(ua, 0.3)
		var b := _w(ub, 0.3)
		var c := _w(ub, 1.5)
		var d := _w(ua, 1.5)
		_quad(Vector3(a.x, _g + 3.0, a.y), Vector3(b.x, _g + 3.0, b.y), Vector3(c.x, _g + 2.5, c.y), Vector3(d.x, _g + 2.5, d.y), n, col)
		_kquad(ua, ub, _g + 2.25, _g + 2.5, 1.5, col.darkened(0.06))
	# the menu board on the pavement (an A-frame's one face: dark board, three scoops, the word)
	var bu := WK_LODY_U1 + 0.9
	var bp := _w(bu, 1.5)
	var by: float = map.terrain_height(bp.x, bp.y)
	_kbox(bu - 0.4, bu + 0.4, 1.42, 1.58, by + 0.05, by + 1.05, WK_LODY_BOARD)
	_kbox(bu - 0.44, bu + 0.44, 1.38, 1.6, by, by + 0.05, WK_LODY_PINK.darkened(0.3))
	kit_face(1.58)
	kit_letters("LODY", bu, by + 0.7, 0.2, WK_LODY_CREAM)
	for k in 3:
		_kbox(bu - 0.24 + 0.24 * k, bu - 0.12 + 0.24 * k, 1.58, 1.64, by + 0.3, by + 0.42,
				[WK_LODY_PINK, WK_LODY_MINT, Color("#f2d27a")][k])
	kit_face(0.0)
	# the pavement tables: a round top on a post and two chairs facing it, each on its own ground
	for t: Array in WK_LODY_TABLES:
		var tp := _w(float(t[0]), float(t[1]))
		var ty: float = map.terrain_height(tp.x, tp.y)
		_prism(_circle(tp, 0.05, 4), ty, ty + 0.72, WK_DARK, Color(0, 0, 0, 0), M_STONE)
		_prism(_circle(tp, 0.46, 8), ty + 0.72, ty + 0.77, WK_LODY_CREAM, WK_LODY_CREAM, M_STONE, M_STONE)
		for side: float in [-1.0, 1.0]:
			var cp := tp + _a * side * 0.78
			var cy: float = map.terrain_height(cp.x, cp.y)
			var colour := WK_LODY_MINT if side < 0.0 else WK_LODY_PINK
			var seat := PackedVector2Array([cp - _a * 0.2 - _b * 0.2, cp + _a * 0.2 - _b * 0.2, cp + _a * 0.2 + _b * 0.2, cp - _a * 0.2 + _b * 0.2])
			_prism(seat, cy, cy + 0.45, colour.darkened(0.25), colour, M_STONE, M_STONE)
			var back := cp + _a * side * 0.2
			var bk := PackedVector2Array([back - _b * 0.2, back + _b * 0.2, back + _b * 0.2 + _a * side * 0.04, back - _b * 0.2 + _a * side * 0.04])
			_prism(kit_ccw(bk), cy + 0.45, cy + 0.9, colour, colour, M_STONE, M_STONE)


func _ones(n: int) -> Array:
	var out: Array = []
	for i in n:
		out.append(1)
	return out


## The comb block behind the white blocks (refit 2026-12-11 from the 3D Tiles NE and SE views and
## the Mapillary street photos in refs/wk_blocks_b/street): a cream-white stone courtyard block,
## eight storeys on the tines and the south-east spine, seven on the north-west end of the spine;
## the spine's NE face carries the same stepped glass balconies as the blocks in front, the tines
## floor-to-ceiling windows with a balcony run on every other floor, a dark glazed ground floor.
const WK_B_WALL := Color("#d4d0c4")
const WK_B_SLAB := Color("#e8e6de")
const WK_B_FRAME := Color("#454a50")
const WK_B_TOP := 24.1
const WK_B_LOW := 21.1
## Spine axis: the outer NE edge runs from WK_B_S along WK_B_D; WK_B_N points out to the Skwer.
const WK_B_S := Vector2(212.4, -800.8)
const WK_B_D := Vector2(-0.560, -0.829)
const WK_B_N := Vector2(0.829, -0.560)
## Along the spine from its SE end (m) where the north-west end drops one storey.
const WK_B_STEP := 62.0


func _build_wk_blocks_b(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["parts"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var poly := kit_ccw(ring)
	# The north-west end of the spine (its outer 23 m) is one storey lower than the rest.
	var low_box := PackedVector2Array([
		WK_B_S + WK_B_D * WK_B_STEP + WK_B_N * 6.0, WK_B_S + WK_B_D * 150.0 + WK_B_N * 6.0,
		WK_B_S + WK_B_D * 150.0 - WK_B_N * 23.0, WK_B_S + WK_B_D * WK_B_STEP - WK_B_N * 23.0])
	var tall: Array[PackedVector2Array] = []
	for piece: PackedVector2Array in Geometry2D.clip_polygons(poly, low_box):
		if not Geometry2D.is_polygon_clockwise(piece):
			tall.append(piece)
	_prism(poly, _g - 1.2, _g + WK_B_LOW, WK_B_WALL, WK_ROOF)
	_parapet(poly, _g + WK_B_LOW, 0.4, WK_B_SLAB)
	for piece: PackedVector2Array in tall:
		_prism(kit_ccw(piece), _g + WK_B_LOW, _g + WK_B_TOP, WK_B_WALL, WK_ROOF)
		_parapet(kit_ccw(piece), _g + WK_B_TOP, 0.4, WK_B_SLAB)
	for piece: PackedVector2Array in tall:
		_wk_scatter(piece, _g + WK_B_TOP, WK_B_D, 3, 7.0, 5.5)
	for piece: PackedVector2Array in Geometry2D.intersect_polygons(poly, low_box):
		if not Geometry2D.is_polygon_clockwise(piece):
			_wk_scatter(piece, _g + WK_B_LOW, WK_B_D, 8, 7.0, 5.5)
	_collide(ring)
	_wk_b_fronts(poly, low_box)


func _wk_b_fronts(poly: PackedVector2Array, low_box: PackedVector2Array) -> void:
	var floors: Array = []
	for k in 6:
		floors.append(_g + 3.4 + 2.95 * k)
	var edge := 0
	for i: int in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var out := _out(poly, a, b)
		var width := kit_front_out(a, b, out)
		if width < 5.0:
			continue
		edge += 1
		var toward := out.dot(WK_B_N)
		if toward > 0.75 and width < 12.0:
			continue
		# Profile: flats_warm (housing default; no night photo, family default)
		kit_night("flats_warm")
		kit_flat(6.0)
		# The upper (eighth) floor exists where this edge lies outside the lowered end.
		var mid := (a + b) * 0.5
		var upper := not Geometry2D.is_point_in_polygon(mid - out * 0.3, low_box)
		var rows: Array = []
		for y: float in floors:
			rows.append(y + 0.5)
		if upper:
			rows.append(_g + WK_B_LOW + 0.5)
		if toward > 0.75 and width >= 12.0:
			_wk_b_spine(width, floors, upper, edge)
			continue
		var n := maxi(1, roundi((width - 1.6) / 3.3))
		var cols := kit_rhythm(0.8, width - 0.8, _ones(n))
		if width >= 10.0 and absf(toward) > 0.75:
			kit_ribbon(0.8, width - 0.8, _g + 0.5, 2.1, 3.3, WK_B_FRAME)
			rows = rows.slice(1)
		if width >= 10.0 and out.dot(Vector2(0.249, -0.969)) > 0.0:
			kit_casements(cols, rows, 2.0, 0.55, WK_B_FRAME, PAL_GLASS_DARK, Bars.NONE, false)
			for k: int in [1, 3, 5]:
				kit_balcony_run(2.0 + 2.5 * ((edge + k) % 3), width - 2.0, floors[k], Rail.GLASS, WK_RAIL, WK_B_SLAB, 1.3, WK_B_WALL)
		else:
			kit_panes(cols, rows, 1.1, 1.8, PAL_GLASS_DARK, 0.04)


## The spine's Skwer face: a dark glazed ground floor, window bands with offset pale slabs and glass
## rails floor by floor (as the blocks in front), the eighth floor set back as a terrace floor.
func _wk_b_spine(width: float, floors: Array, upper: bool, edge: int) -> void:
	kit_ribbon(0.8, width - 0.8, _g + 0.5, 2.1, 3.3, WK_B_FRAME)
	for k: int in floors.size():
		var f0: float = [0.0, 0.15, 0.0, 0.3, 0.05, 0.2][(k + edge) % 6]
		var f1: float = [1.0, 0.8, 0.7, 1.0, 0.9, 0.75][(k + edge) % 6]
		kit_ribbon(0.8, width - 0.8, floors[k] + 0.3, 1.9, 3.3, WK_BROWN)
		kit_balcony_run(3.0 + (width - 6.0) * f0, 3.0 + (width - 6.0) * f1, floors[k], Rail.GLASS, WK_RAIL, WK_B_SLAB, 1.6, WK_B_WALL)
	if upper:
		kit_ribbon(2.0, width - 2.0, _g + WK_B_LOW + 0.3, 2.3, 3.3, WK_BROWN)


# --- Roof detail for the Wybrzeże blocks and the blocks behind (2026-12-11) -----------------------
# Read from the 3D Tiles top and orbit views (refs/wk_blocks_a, refs/wk_blocks_b, refs/pawilon_scene):
# grey membrane roofs under a pale coping, a central row of rooftop plant (skylight strips, lift and
# stair overruns in pale render, air-conditioning units, vent pipes, plant boxes) and the odd
# sedum patch. Cheap boxes in the site's own mesh: no new material, node or light.

const WK_PLANT := Color("#c3c7ca")
const WK_OVERRUN := Color("#cfccc4")
const WK_PLANT_BOX := Color("#b9b7b1")
const WK_PIPE := Color("#4a4e52")
const WK_SEDUM := Color("#788f55")
const WK_SKY := Color("#3e4d5a")


## A roof box centred at `c`, long axis `d`, half sizes `hu` (along d) and `hv`, standing on the roof at
## `y` (sunk 5 cm into it) and `h` tall; the top is the colour, the sides a shade darker.
func _wk_box(c: Vector2, d: Vector2, hu: float, hv: float, y: float, h: float, col: Color) -> void:
	_prism(_wk_rect(c, d, hu, hv), y - 0.05, y + h, col.darkened(0.14), col)


func _wk_rect(c: Vector2, d: Vector2, hu: float, hv: float) -> PackedVector2Array:
	var e := Vector2(-d.y, d.x)
	return kit_ccw(PackedVector2Array([c - d * hu - e * hv, c + d * hu - e * hv, c + d * hu + e * hv, c - d * hu + e * hv]))


## A skylight: glazed sloping sides to a flat glass top, 0.7 m high.
func _wk_sky(c: Vector2, d: Vector2, hu: float, hv: float, y: float) -> void:
	_frustum(_wk_rect(c, d, hu, hv), y - 0.05, _wk_rect(c, d, hu * 0.8, hv * 0.45), y + 0.7, WK_SKY.darkened(0.1), WK_SKY.lightened(0.18))


func _wk_rand(i: int, j: int, k: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(j) * 78.233 + float(k) * 37.719) * 43758.5453, 1.0)


## One roof thing by its kind: 0 AC unit, 1 plant box, 2 skylight, 3 vent pipe, 4 lift or stair
## overrun, 5 sedum patch. Returns the ring it covers (for the fit test).
func _wk_thing(kind: int, c: Vector2, d: Vector2, y: float) -> void:
	match kind:
		0:
			_wk_box(c, d, 0.9, 0.65, y, 1.0, WK_PLANT)
		1:
			_wk_box(c, d, 1.6, 0.9, y, 1.4, WK_PLANT_BOX)
		2:
			_wk_sky(c, d, 1.7, 1.1, y)
		3:
			_wk_box(c, d, 0.2, 0.2, y, 1.9, WK_PIPE)
		4:
			_wk_box(c, d, 1.8, 1.5, y, 2.7, WK_OVERRUN)
		_:
			_wk_box(c, d, 1.7, 1.3, y, 0.22, WK_SEDUM)


const WK_THING_REACH := [1.1, 1.85, 2.0, 0.3, 2.35, 2.1]


## Roof plant scattered over a flat roof `piece` at height `y` on a grid of `ds` x `dt` metres along
## the building's axis `d`: only where the whole thing fits inside the coping (1.8 m in).
func _wk_scatter(piece: PackedVector2Array, y: float, d: Vector2, seed: int, ds: float, dt: float) -> void:
	var inner := Geometry2D.offset_polygon(kit_ccw(piece), -1.8)
	if inner.is_empty():
		return
	var e := Vector2(-d.y, d.x)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p: Vector2 in piece:
		var l := Vector2(p.dot(d), p.dot(e))
		lo = lo.min(l)
		hi = hi.max(l)
	var i := 0
	var s := lo.x + ds * 0.5
	while s < hi.x:
		var j := 0
		var t := lo.y + dt * 0.5
		while t < hi.y:
			var r := _wk_rand(i, j, seed)
			var kind := 0
			if r < 0.30:
				kind = -1
			elif r < 0.52:
				kind = 0
			elif r < 0.62:
				kind = 1
			elif r < 0.72:
				kind = 2
			elif r < 0.80:
				kind = 3
			elif r < 0.88:
				kind = 4
			else:
				kind = 5
			if kind >= 0:
				var jit := Vector2(_wk_rand(i, j, seed + 1) - 0.5, _wk_rand(i, j, seed + 2) - 0.5) * 1.8
				var c := d * (s + jit.x) + e * (t + jit.y)
				var reach: float = WK_THING_REACH[kind]
				var fits := true
				for q: Vector2 in [c + d * reach + e * reach, c - d * reach + e * reach, c + d * reach - e * reach, c - d * reach - e * reach]:
					var inside := false
					for poly: PackedVector2Array in inner:
						if Geometry2D.is_point_in_polygon(q, poly):
							inside = true
					fits = fits and inside
				if fits:
					_wk_thing(kind, c, d, y)
			j += 1
			t += dt
		i += 1
		s += ds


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
			_wk_scatter(poly, top, _wk_long_axis(poly), 20 + part, 9.0, 7.0)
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
		# Two brick chimneys on the ridge cap, a pale coping each (the red roofs in the 3D view carry them).
		var axis := _wk_long_axis(high[0])
		var mid := _centre(high[0])
		for k in 2:
			var c := mid + axis * (float(k) * 4.0 - 2.0)
			if Geometry2D.is_point_in_polygon(c + axis * 0.5, high[0]) and Geometry2D.is_point_in_polygon(c - axis * 0.5, high[0]):
				_wk_box(c, axis, 0.45, 0.45, eave + 2.9, 2.0, PAL_RED_BRICK)
				_wk_box(c, axis, 0.6, 0.6, eave + 4.85, 0.2, PAL_PALE_CONCRETE)


## The unit direction of a ring's longest edge: the way its roof plant is laid out.
func _wk_long_axis(ring: PackedVector2Array) -> Vector2:
	var best := 0.0
	var d := Vector2(1.0, 0.0)
	for i: int in ring.size():
		var v := ring[(i + 1) % ring.size()] - ring[i]
		if v.length() > best:
			best = v.length()
			d = v / best
	return d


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
